--!nonstrict
-- Tracking (ServerStorage.Telemetry.Tracking, ModuleScript, SAME SOURCE in Lobby, Nights 1-4 and Story). u232, 22 Dec 2026, asked by
-- Brady: "tracks when players are leaving, and what mode they are playing most so we can see if the cutscene is working and if they
-- like story mode". Repo copy and how to read the numbers: systems/analytics/. Analytics only: nothing here changes the game.
--   NewPlayer        the new player's road, field 1 = the step they reached ("01 First join" ... "09 Story chapter 1 cleared"),
--                    field 2 = intro or control (the opening cutscene's A/B group)
--   CutsceneWatched  value = seconds on screen, field 1 = opening / story_intro, field 2 = finished / skipped / left / stopped, field 3 = 5 s band
--   ModeStarted      field 1 = classic / story, field 2 = which night
--   ModeTime         value = seconds in that mode on one visit, field 1 = classic / story / lobby, field 2 = which night
-- They are custom events because the 10 funnels an experience may have are already used up. NewPlayer and StoryPath are also sent as
-- Journey events, which draw the paths once a journey with the same name is set up on the Creator Dashboard.
local Players = game:GetService("Players")
local AS = game:GetService("AnalyticsService")
local NIGHT_STARTED = 5 -- the "first night started" step: only then is the lobby "back in the lobby"

return function(M: any)
	------------------------------------------------------------------------------------------------ paths
	function M.path(plr: Player, path: string, node: string, a: string?)
		M.event(plr, path, 1, node, a)
		pcall(function() AS:LogJourneyEvent(plr, path, node) end)
	end

	-- Only players who are new since the cutscene came in walk this road, so old players never look like new ones. It follows them from
	-- place to place in the session carry (np, nv, ns); each step counts once.
	function M.newStep(plr: Player, step: number, what: string)
		local s = M.session(plr)
		local bit = bit32.lshift(1, step)
		if not s.np or bit32.btest(s.ns, bit) then return end
		s.ns = bit32.bor(s.ns, bit)
		M.path(plr, "NewPlayer", string.format("%02d %s", step, what), s.nv)
	end
	function M.newPlayer(plr: Player, variant: string?)
		local s = M.session(plr)
		s.np, s.nv = true, s.nv or variant
		if plr:GetAttribute("FirstVisit") == true then M.newStep(plr, 1, "First join") end
		if variant == "control" then M.newStep(plr, 2, "No cutscene") end
	end

	------------------------------------------------------------------------------------------------ cutscenes
	local cuts: { [Player]: { id: string, t: number } } = {}
	local function band(secs: number): string
		if secs >= 100 then return "100s+" end
		local from = secs // 5 * 5
		return string.format("%02d-%02ds", from, from + 4)
	end
	M.onCutscene = nil -- (plr, id, how) the Story place listens
	function M.cutsceneStart(plr: Player, id: string)
		cuts[plr] = { id = id, t = os.clock() }
		if id == "opening" then M.newStep(plr, 2, "Cutscene started") end
		if M.onCutscene then M.onCutscene(plr, id, "started") end
	end
	function M.cutsceneEnd(plr: Player, how: string)
		local c = cuts[plr]
		if not c then return end
		cuts[plr] = nil
		local secs = math.clamp(math.floor(os.clock() - c.t), 0, 600)
		M.event(plr, "CutsceneWatched", secs, c.id, how, band(secs))
		if c.id == "opening" and how ~= "left" then M.newStep(plr, 3, how == "skipped" and "Cutscene skipped" or "Cutscene watched") end
		if M.onCutscene then M.onCutscene(plr, c.id, how) end
	end

	------------------------------------------------------------------------------------------------ modes
	local modes: { [Player]: { mode: string, detail: string?, t: number } } = {}
	function M.modeStart(plr: Player, mode: string, detail: string?)
		if not modes[plr] then modes[plr] = { mode = mode, detail = detail, t = os.clock() } end
		if mode ~= "lobby" then M.event(plr, "ModeStarted", 1, mode, detail) end
	end
	M.onRemoving(function(plr: Player, genuine: boolean)
		M.cutsceneEnd(plr, genuine and "left" or "stopped")
		local m = modes[plr]
		modes[plr] = nil
		if m then M.event(plr, "ModeTime", math.clamp(math.floor(os.clock() - m.t), 0, 86400), m.mode, m.detail) end
	end)

	-- where somebody is, for SessionEnded (the last thing they saw before quitting)
	M.whereNow = nil -- (plr) -> string?
	function M.where(plr: Player): string
		return cuts[plr] and "cutscene_" .. cuts[plr].id or M.whereNow and M.whereNow(plr) or M.placeLabel
	end

	------------------------------------------------------------------------------------------------ lobby and nights
	function M.trackLobby()
		local function join(plr: Player)
			local s = M.session(plr)
			M.modeStart(plr, "lobby")
			if s.np and bit32.btest(s.ns, bit32.lshift(1, NIGHT_STARTED)) then M.newStep(plr, 7, "Back in the lobby") end
			local function watch(name: string, fn: (any) -> ())
				plr:GetAttributeChangedSignal(name):Connect(function() fn(plr:GetAttribute(name)) end)
				if plr:GetAttribute(name) ~= nil then fn(plr:GetAttribute(name)) end
			end
			watch("FirstVisit", function(v) if v == true then M.newPlayer(plr) end end)
			watch("CompanyIntroSeen", function(v) if v == true then M.newPlayer(plr) end end) -- came back on another day
			watch("Queue", function(v) if v ~= nil then M.newStep(plr, 4, "Queued for Classic") end end)
			watch("QueueDeparting", function(v) if v ~= nil then M.newStep(plr, 4, "Queued for Classic") end end)
			watch("Truck", function(v) if v ~= nil then M.newStep(plr, 4, "Queued for Story") end end)
			-- a truck on its way to Story is not somebody quitting (before u232 it was counted as one)
			watch("TruckDeparting", function(v) M.setLeaving(plr, v == true) end)
		end
		Players.PlayerAdded:Connect(join)
		for _, p in Players:GetPlayers() do task.spawn(join, p) end
	end
	function M.nightStarted(plr: Player)
		M.modeStart(plr, "classic", M.placeLabel)
		M.newStep(plr, 5, "First night started")
	end
	function M.nightResult(plr: Player, won: boolean)
		M.newStep(plr, 6, won and "First night cleared" or "First night failed")
	end
end

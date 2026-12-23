--!nonstrict
-- Tracking (ServerStorage.Telemetry.Tracking, ModuleScript, SAME SOURCE in Lobby, Nights 1-4, ENDLESS and Story). u232, 22 Dec 2026, asked
-- by Brady: "tracks when players are leaving, and what mode they are playing most so we can see if the cutscene is working and if they
-- like story mode". u241, 23 Dec 2026, Brady: who leaves in the cutscene, in the lobby before their first night, what they do after their
-- first night, share and time per mode. Repo copy and how to read the numbers: systems/analytics/. Analytics only: changes no gameplay.
-- Custom events (Analytics > Explore):
--   LeftBeforeFirstNight value = seconds since they joined, field 1 = where (cutscene_opening / lobby / lobby_elevator ...), 2 = time band,
--                    3 = cutscene watched / skipped / during / none. Only players who have never played a night.
--   AfterFirstNight  field 1 = what a new player did after their first night: Night 1 again / Another night / Story / Endless / Left ...,
--                    field 2 = how that night went: cleared / failed / unfinished
--   NextAfterRun     the same for every run of every player: field 1 = the run before, 2 = the next one or "left", 3 = how the first one went
--   VisitModes       at the end of a visit: value = runs played, field 1 = the mix (none / classic / classic+story ...), 2 = new / returning
--   NewPlayer        the new player's road, field 1 = the step they reached ("01 First join" ...), field 2 = intro or control (A/B group)
--   CutsceneWatched  value = seconds on screen, field 1 = opening / story_intro, field 2 = finished / skipped / left / stopped, 3 = 5 s band
--   ModeStarted      field 1 = classic / story / endless, field 2 = which night, field 3 = crew size
--   ModeTime         value = seconds in that mode on one visit, field 1 = classic / story / endless / lobby, 2 = which night, 3 = crew size
--   KilledBy         field 1 = where, field 2 = what killed them (only where the place knows it)
--   ShopOpened       SHOP.EXE in the lobby, field 1 = before their first night / has played
--   PurchasePrompt   a Robux window that closed: field 1 = what for, field 2 = bought / closed, field 3 = where
-- Funnels (10 allowed): FirstVisit, StoryRun, EndlessRun and Shop took the places of LobbyOnboarding, Night1to2 and Night2to3 (RETIRED).
-- Journeys (Analytics > Journeys, made on the dashboard with these exact names): NewPlayer, StoryPath, Runs.
local Players = game:GetService("Players")
local AS = game:GetService("AnalyticsService")
local MPS = game:GetService("MarketplaceService")
local NIGHT_STARTED = 5 -- the "first night started" step: only then is the lobby "back in the lobby"
local RETIRED = { LobbyOnboarding = true, Night1to2 = true, Night2to3 = true }
local BIT = { classic = 1, story = 2, endless = 4 }

return function(M: any)
	local isStudio = game:GetService("RunService"):IsStudio()
	------------------------------------------------------------------------------------------------ funnels
	local sendFunnel = M.funnel or function(plr, funnel, sid, step, name, a)
		if M.PRINT then print(string.format("[Telemetry] funnel %s #%d %s [%s] (%s)", funnel, step, name, tostring(a), plr.Name)) end
		local ok, err = pcall(function()
			AS:LogFunnelStepEvent(plr, funnel, sid, step, name, a and { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = a } or nil)
		end)
		if not ok and not isStudio then warn("[Telemetry] " .. funnel .. " failed: " .. tostring(err)) end
	end
	function M.funnel(plr, funnel, sid, step, name, a)
		if not RETIRED[funnel] then sendFunnel(plr, funnel, sid, step, name, a) end
	end

	------------------------------------------------------------------------------------------------ what a visit remembers from place to place
	-- fr = has never played a night, fn = their first night (0 not yet, 1 started, 2 cleared, 3 failed, 9 counted), lm / lr = the last run and
	-- how it went, rn = runs this visit, md = modes played (bits), cs = the cutscene: watched / skipped. Rides in tele[userId].x.
	local more = {} -- [player] = that table
	local function num(v, hi) return type(v) == "number" and v == v and v >= 0 and v <= hi and math.floor(v) or 0 end
	local function str(v) return type(v) == "string" and #v > 0 and #v <= 24 and v or nil end
	local rawSession, rawCarry = M.session, M.carryMap
	function M.session(plr: Player)
		local s = rawSession(plr)
		if not more[plr] then
			local ok, jd = pcall(function() return plr:GetJoinData() end)
			local td = ok and type(jd) == "table" and jd.SourceGameId == game.GameId and jd.TeleportData
			local c = type(td) == "table" and type(td.tele) == "table" and td.tele[tostring(plr.UserId)]
			c = type(c) == "table" and c.sid == s.sid and type(c.x) == "table" and c.x or {}
			more[plr] = { fr = c.fr == true, fn = num(c.fn, 9), lm = str(c.lm), lr = str(c.lr), rn = num(c.rn, 99), md = num(c.md, 7), cs = str(c.cs) }
		end
		return s
	end
	M.resultNow = nil -- (plr) -> string: a place can say how the run is going before it is over (Story)
	local function lastResult(plr, x) return x.lr or M.resultNow and M.resultNow(plr) or "unfinished" end
	function M.carryMap(players: { Player })
		local map = rawCarry(players)
		for _, p in players do
			local x = more[p]
			local e = map[tostring(p.UserId)]
			if x and e then e.x = { fr = x.fr, fn = x.fn, lm = x.lm, lr = x.lm and lastResult(p, x) or nil, rn = x.rn, md = x.md, cs = x.cs } end
		end
		return map
	end

	------------------------------------------------------------------------------------------------ paths
	function M.path(plr: Player, path: string, node: string, a: string?)
		M.event(plr, path, 1, node, a)
		pcall(function() AS:LogJourneyEvent(plr, path, node) end)
	end
	local function runNode(plr: Player, node: string)
		local sid = M.session(plr).sid
		if M.PRINT then print(string.format("[Telemetry] journey Runs: %s (%s)", node, plr.Name)) end
		pcall(function() AS:LogJourneyEvent(plr, "Runs", node, sid) end)
	end

	-- Only players who are new since the cutscene came in walk this road, so old players never look like new ones. It follows them from
	-- place to place in the session carry (np, nv, ns); each step counts once.
	local FIRST_VISIT = { "First join", "Cutscene started", "Cutscene over", "Queued for a night", "First night started", "First night over", nil, "Started a second run" }
	local function did(s, step: number): boolean return bit32.btest(s.ns, bit32.lshift(1, step)) end
	function M.newStep(plr: Player, step: number, what: string)
		local s = M.session(plr)
		if not s.np or did(s, step) then return end
		s.ns = bit32.bor(s.ns, bit32.lshift(1, step))
		M.path(plr, "NewPlayer", string.format("%02d %s", step, what), s.nv)
		if FIRST_VISIT[step] and what ~= "No cutscene" then M.funnel(plr, "FirstVisit", "first", math.min(step, 7), FIRST_VISIT[step]) end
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
		if c.id == "opening" and how ~= "left" then
			M.session(plr)
			more[plr].cs = how == "skipped" and "skipped" or "watched"
			M.newStep(plr, 3, how == "skipped" and "Cutscene skipped" or "Cutscene watched")
		end
		if M.onCutscene then M.onCutscene(plr, c.id, how) end
	end

	------------------------------------------------------------------------------------------------ modes and runs
	local modes: { [Player]: { mode: string, detail: string?, crew: string?, t: number } } = {}
	local function crewNow(): string
		local n = 0
		for _, p in Players:GetPlayers() do if not p:GetAttribute("Watcher") then n += 1 end end
		return n <= 1 and "solo" or n == 2 and "2" or n <= 4 and "3-4" or "5+"
	end
	local RESULT = { [2] = "cleared", [3] = "failed" }
	-- a run begins: one night, one trip to Story, one Endless run
	local function runStart(plr: Player, mode: string, label: string)
		local s = M.session(plr)
		local x = more[plr]
		if x.lm then M.event(plr, "NextAfterRun", 1, x.lm, label, lastResult(plr, x)) end
		local what = mode == "story" and "Story" or mode == "endless" and "Endless" or label == "night1" and "Night 1 again" or "Another night"
		if x.fn >= 1 and x.fn <= 3 then
			M.event(plr, "AfterFirstNight", 1, what, RESULT[x.fn] or "unfinished")
			x.fn = 9
		elseif x.fn == 0 and x.fr and mode == "classic" then x.fn = 1 end
		if did(s, NIGHT_STARTED) then
			M.newStep(plr, 8, mode == "classic" and what or what .. " started")
		end
		x.rn += 1
		x.md = bit32.bor(x.md, BIT[mode] or 0)
		x.lm, x.lr = label, nil
		if x.rn <= 5 then runNode(plr, string.format("Run %d %s", x.rn, mode:sub(1, 1):upper() .. mode:sub(2))) end
	end
	function M.runEnd(plr: Player, result: string)
		M.session(plr)
		local x = more[plr]
		x.lr = result
		if x.fn == 1 then x.fn = result == "cleared" and 2 or 3 end
		x.fr = false
	end
	function M.modeStart(plr: Player, mode: string, detail: string?)
		local crew = mode ~= "lobby" and crewNow() or nil
		if not modes[plr] then modes[plr] = { mode = mode, detail = detail, crew = crew, t = os.clock() } end
		if mode == "lobby" then return end
		M.event(plr, "ModeStarted", 1, mode, detail, crew)
		runStart(plr, mode, detail or mode)
	end
	function M.killedBy(plr: Player, what: any)
		M.event(plr, "KilledBy", 1, M.placeLabel, type(what) == "string" and #what > 0 and what:lower():sub(1, 24) or "unknown")
	end
	-- the Nights: every animatronic tells ServerStorage.ScaredexHit whom it got. Counted when that player really goes down.
	local falling = setmetatable({}, { __mode = "k" })
	task.spawn(function()
		local hit = game:GetService("ServerStorage"):WaitForChild("ScaredexHit", 30)
		if not hit then return end
		(hit :: any).Event:Connect(function(plr, what)
			if M.placeLabel:sub(1, 5) ~= "night" or falling[plr] then return end
			falling[plr] = true
			local t0 = os.clock()
			while plr.Parent and not plr:GetAttribute("Spectating") and os.clock() - t0 < 8 do task.wait(0.1) end
			if plr.Parent and plr:GetAttribute("Spectating") then M.killedBy(plr, what) end
			falling[plr] = nil
		end)
	end)

	------------------------------------------------------------------------------------------------ leaving
	local function longBand(t: number): string
		return t < 10 and "0-9s" or t < 30 and "10-29s" or t < 60 and "30-59s" or t < 120 and "1-2m" or t < 300 and "2-5m" or "5m+"
	end
	local MIX = { [0] = "none", "classic", "story", "classic+story", "endless", "classic+endless", "story+endless", "all three" }
	M.onRemoving(function(plr: Player, genuine: boolean)
		local at, during = M.where(plr), cuts[plr] ~= nil
		M.cutsceneEnd(plr, genuine and "left" or "stopped")
		local m = modes[plr]
		modes[plr] = nil
		if m then M.event(plr, "ModeTime", math.clamp(math.floor(os.clock() - m.t), 0, 86400), m.mode, m.detail, m.crew) end
		local s, x = M.session(plr), more[plr]
		more[plr] = nil
		if not genuine or not x then return end
		if x.fr and x.fn == 0 then
			local secs = math.clamp(os.time() - s.t0, 0, 86400)
			M.event(plr, "LeftBeforeFirstNight", secs, at, longBand(secs), during and "during" or x.cs or "none")
		elseif x.fn >= 1 and x.fn <= 3 then
			local from = x.fn == 1 and "Left during it" or at:sub(1, 5) == "lobby" and "Left from the lobby" or "Left from the results"
			M.event(plr, "AfterFirstNight", 1, from, RESULT[x.fn] or "unfinished")
		end
		if x.lm then M.event(plr, "NextAfterRun", 1, x.lm, "left", lastResult(plr, x)) end
		M.event(plr, "VisitModes", x.rn, MIX[x.md], (s.np or x.fr) and "new" or "returning")
	end)

	-- where somebody is, for SessionEnded (the last thing they saw before quitting)
	M.whereNow = nil -- (plr) -> string?
	function M.where(plr: Player): string
		return cuts[plr] and "cutscene_" .. cuts[plr].id or M.whereNow and M.whereNow(plr) or M.placeLabel
	end

	------------------------------------------------------------------------------------------------ shop
	local names = {}
	local function nameOf(id: number, kind: any): string
		if not names[id] then
			local ok, info = pcall(function() return MPS:GetProductInfoAsync(id, kind) end)
			names[id] = ok and type(info) == "table" and type(info.Name) == "string" and info.Name:sub(1, 40) or "id " .. id
		end
		return names[id]
	end
	local shop = {} -- [player] = a funnel id, one per visit to this place
	function M.shopStep(plr: Player, step: number, name: string, a: string?)
		shop[plr] = shop[plr] or game:GetService("HttpService"):GenerateGUID(false)
		M.funnel(plr, "Shop", shop[plr], step, name, a)
	end
	local function prompted(plr: Player?, id: number, kind: any, bought: boolean)
		if not plr or plr.Parent ~= Players then return end
		local at = M.where(plr)
		local name = nameOf(id, kind)
		M.event(plr, "PurchasePrompt", 1, name, bought and "bought" or "closed", at)
		M.shopStep(plr, 2, "Saw a Robux price window", at)
		if bought then M.shopStep(plr, 3, "Bought it", at) end
	end
	MPS.PromptProductPurchaseFinished:Connect(function(userId, id, bought) prompted(Players:GetPlayerByUserId(userId), id, Enum.InfoType.Product, bought) end)
	MPS.PromptGamePassPurchaseFinished:Connect(function(plr, id, bought) prompted(plr, id, Enum.InfoType.GamePass, bought) end)
	Players.PlayerRemoving:Connect(function(p) shop[p] = nil end)

	------------------------------------------------------------------------------------------------ lobby and nights
	-- the client says when somebody opens SHOP.EXE (LobbyMenus.Shop). Only counted, at most once every 3 seconds.
	local function shopOpens()
		local folder = game:GetService("ReplicatedStorage"):WaitForChild("LobbyRemotes")
		local re = folder:FindFirstChild("ShopOpened") or Instance.new("RemoteEvent")
		re.Name = "ShopOpened" re.Parent = folder
		local last = setmetatable({}, { __mode = "k" })
		re.OnServerEvent:Connect(function(plr)
			if os.clock() - (last[plr] or -10) < 3 then return end
			last[plr] = os.clock()
			M.session(plr)
			M.event(plr, "ShopOpened", 1, more[plr].fr and "before their first night" or "has played")
			M.shopStep(plr, 1, "Opened the shop", "lobby")
		end)
	end
	function M.trackLobby()
		task.spawn(shopOpens)
		M.whereNow = function(plr)
			if plr:GetAttribute("Queue") ~= nil or plr:GetAttribute("QueueDeparting") ~= nil then return "lobby_elevator" end
			if plr:GetAttribute("Truck") ~= nil then return "lobby_truck" end
			if plr:GetAttribute("Endless") ~= nil then return "lobby_endless_door" end
			return nil
		end
		local function join(plr: Player)
			local s = M.session(plr)
			local x = more[plr]
			M.modeStart(plr, "lobby")
			if x.rn == 0 then runNode(plr, "Joined the lobby") end
			if s.np and did(s, NIGHT_STARTED) then M.newStep(plr, 7, "Back in the lobby") end
			local function watch(name: string, fn: (any) -> ())
				plr:GetAttributeChangedSignal(name):Connect(function() fn(plr:GetAttribute(name)) end)
				if plr:GetAttribute(name) ~= nil then fn(plr:GetAttribute(name)) end
			end
			-- somebody whose first night was on another day skips the steps up to it: they are "back in the lobby"
			local function past()
				if s.np and plr:GetAttribute("NewPlayer") == false and not did(s, NIGHT_STARTED) then
					s.ns = bit32.bor(s.ns, 126) -- steps 1 to 6
					M.newStep(plr, 7, "Back in the lobby")
				end
			end
			watch("NewPlayer", function(v)
				x.fr = v == true and x.fn == 0
				past()
			end)
			watch("FirstVisit", function(v) if v == true then M.newPlayer(plr) end end)
			watch("CompanyIntroSeen", function(v) if v == true then M.newPlayer(plr) past() end end) -- came back on another day
			watch("Queue", function(v) if v ~= nil then M.newStep(plr, 4, "Queued for Classic") end end)
			watch("QueueDeparting", function(v) if v ~= nil then M.newStep(plr, 4, "Queued for Classic") end end)
			watch("Truck", function(v) if v ~= nil then M.newStep(plr, 4, "Queued for Story") end end)
			-- a truck on its way to Story is not somebody quitting (before u232 it was counted as one); nor is the stairway to ENDLESS
			watch("TruckDeparting", function(v) M.setLeaving(plr, v == true) end)
			plr:GetAttributeChangedSignal("EndlessDeparting"):Connect(function()
				if plr:GetAttribute("EndlessDeparting") == nil then M.setLeaving(plr, false) end
			end)
		end
		Players.PlayerAdded:Connect(join)
		for _, p in Players:GetPlayers() do task.spawn(join, p) end
	end
	function M.nightStarted(plr: Player)
		if plr:GetAttribute("Watcher") then return end
		M.modeStart(plr, "classic", M.placeLabel)
		M.newStep(plr, NIGHT_STARTED, "First night started")
	end
	function M.nightResult(plr: Player, won: boolean)
		if plr:GetAttribute("Watcher") then return end
		local s = M.session(plr)
		if did(s, 8) then M.newStep(plr, 9, "Second night over") end
		M.newStep(plr, 6, won and "First night cleared" or "First night failed")
		M.runEnd(plr, won and "cleared" or "failed")
	end
end

--!strict
-- CompanyIntro server (ReplicatedStorage.CompanyIntro.Server, RunContext = Server).
-- Decides who sees the first-join cutscene, keeps the once-per-account flag and logs the funnel.
-- Switches are attributes on the CompanyIntro folder: Enabled, ABPercent (new players who see it; the rest are
-- the control group), RunWindowMinutes. In Studio set workspace attribute DevIntro = true to force it.
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local AnalyticsService = game:GetService("AnalyticsService")
local ServerStorage = game:GetService("ServerStorage")

local folder = script.Parent :: Instance
local remote = folder:WaitForChild("Signal") :: RemoteEvent
local studio = RunService:IsStudio()
local store: DataStore? = nil
pcall(function() store = DSS:GetDataStore("CompanyIntro_v1") end)

local Telemetry: any = nil
do
	local m = ServerStorage:FindFirstChild("Telemetry")
	if m and m:IsA("ModuleScript") then
		local ok, res = pcall(require, m)
		if ok then Telemetry = res end
	end
end

local function log(p: Player, name: string, value: number?, variant: string?, extra: string?)
	if Telemetry then
		Telemetry.event(p, name, value, variant, extra)
	elseif studio then
		print("[CompanyIntro]", name, value, variant, extra, p.Name)
	else
		pcall(function()
			AnalyticsService:LogCustomEvent(p, name, value or 1, { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = variant or "-" })
		end)
	end
end

type State = { joined: number, decided: boolean, variant: string?, playing: boolean, seenMark: boolean, done: boolean, ready: boolean }
local state: { [Player]: State } = {}

local function devForced(): boolean
	return studio and workspace:GetAttribute("DevIntro") == true
end

local function save(p: Player, value: string)
	local s = store
	if studio or not s then return end
	task.spawn(function() pcall(function() s:SetAsync(tostring(p.UserId), value) end) end)
end

-- "intro", "control" or nil (not a first-time player)
local function decide(p: Player): string?
	if devForced() then return "intro" end
	if folder:GetAttribute("Enabled") ~= true or not store then return nil end
	local ok, rec = pcall(function() return (store :: DataStore):GetAsync(tostring(p.UserId)) end)
	if not ok then return nil end
	if rec == "started" then return "intro" end -- crashed or left mid-scene: show it again
	if rec ~= nil then return nil end
	-- LobbyGuideFlag marks a player's first ever lobby visit
	local t = os.clock()
	while p.Parent and p:GetAttribute("FirstVisit") == nil and os.clock() - t < 6 do task.wait(0.1) end
	if p:GetAttribute("FirstVisit") ~= true then return nil end
	local pct = tonumber(folder:GetAttribute("ABPercent")) or 100
	local bucket = (p.UserId * 7919 + 13) % 100
	return if bucket < pct then "intro" else "control"
end

local function answer(p: Player, s: State)
	if not (s.decided and s.ready) then return end
	if s.variant == "intro" and not s.done then
		remote:FireClient(p, "play")
	else
		remote:FireClient(p, "none", s.variant ~= nil or (p:GetAttribute("CompanyIntroSeen") == true))
	end
end

local function join(p: Player)
	local s: State = { joined = os.clock(), decided = false, variant = nil, playing = false, seenMark = false, done = false, ready = false }
	state[p] = s
	if Telemetry then pcall(Telemetry.session, p) end
	local v = decide(p)
	s.variant, s.decided = v, true
	if v then
		log(p, "intro_cohort", 1, v)
		if v == "control" then save(p, "control") end
	end
	if not v and store and not studio then
		local ok, rec = pcall(function() return (store :: DataStore):GetAsync(tostring(p.UserId)) end)
		if ok and rec == "seen" then p:SetAttribute("CompanyIntroSeen", true) end
	end
	answer(p, s)
end

remote.OnServerEvent:Connect(function(p: Player, what: unknown, value: unknown)
	local s = state[p]
	if not s or type(what) ~= "string" then return end
	local secs = if type(value) == "number" and value == value then math.clamp(math.floor(value * 10) / 10, 0, 60) else 0
	if what == "ready" then
		s.ready = true
		answer(p, s)
		return
	end
	if s.variant ~= "intro" then return end
	if what == "started" and not s.playing and not s.done then
		s.playing = true
		save(p, "started")
		log(p, "cutscene_started", 1, s.variant)
	elseif (what == "skipped" or what == "completed") and s.playing and not s.done then
		s.done, s.playing = true, false
		save(p, "seen")
		p:SetAttribute("CompanyIntroSeen", true)
		log(p, "cutscene_" .. what, secs, s.variant)
	elseif what == "unsupported" and not s.done then
		s.done = true
		log(p, "cutscene_unsupported", 1, s.variant)
	elseif what == "replay" and s.done then
		log(p, "cutscene_replayed", 1, s.variant)
	end
end)

-- did this first-time player go on to a night? (teleports are not "genuine" departures)
local function departed(p: Player, genuine: boolean)
	local s = state[p]
	state[p] = nil
	if not s or not s.variant then return end
	local secs = math.floor(os.clock() - s.joined)
	local window = (tonumber(folder:GetAttribute("RunWindowMinutes")) or 10) * 60
	if not genuine then
		log(p, "cutscene_joined_run", secs, s.variant, if secs <= window then "in_window" else "late")
	else
		log(p, "cutscene_left_no_run", secs, s.variant, if s.playing then "during_scene" else "after")
	end
end

if Telemetry and Telemetry.onRemoving then
	Telemetry.onRemoving(departed)
else
	Players.PlayerRemoving:Connect(function(p) departed(p, true) end)
end

Players.PlayerAdded:Connect(join)
for _, p in Players:GetPlayers() do task.spawn(join, p) end

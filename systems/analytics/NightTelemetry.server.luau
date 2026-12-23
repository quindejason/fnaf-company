--!nonstrict
-- NightTelemetry (ServerScriptService, Nights 3 and 4 ONLY). u232, 22 Dec 2026, asked by Brady. These two nights still run the older
-- JourneyService and never had the Telemetry module of Nights 1 and 2, so this watches the round from outside and reports the same
-- event names: NightStarted, ModeStarted, ModeTime, LeftMidNight, SessionEnded. Changes no gameplay. Repo: systems/analytics/.
-- If a night is ever moved to the Telemetry of Nights 1 and 2, delete this script there, or everything is counted twice.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Tel = require(game:GetService("ServerStorage"):WaitForChild("Telemetry"))
local Config = require(RS:WaitForChild("PlaceConfig"))

local label = "night_other"
for n, id in pairs(Config.NIGHT_PLACES) do if id == game.PlaceId then label = "night" .. n end end
Tel.placeLabel = label

local function diff(): string
	local d = workspace:GetAttribute("Difficulty")
	return (d == "hard" or d == "nightmare") and d or "normal"
end
local function playing(): boolean return workspace:GetAttribute("RoundState") == "playing" end

local startedAt = {} -- [player] = when their current night began
local function begin(plr: Player)
	if startedAt[plr] or not playing() then return end
	startedAt[plr] = os.clock()
	Tel.session(plr).started += 1
	Tel.event(plr, "NightStarted", 1, label, diff())
	Tel.nightStarted(plr)
end
local function onPlayer(plr: Player)
	Tel.session(plr)
	begin(plr)
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do onPlayer(p) end

workspace:GetAttributeChangedSignal("RoundState"):Connect(function()
	local st = workspace:GetAttribute("RoundState")
	if st == "playing" then
		for _, p in Players:GetPlayers() do begin(p) end
	elseif st == "won" or st == "lost" then
		for _, p in Players:GetPlayers() do
			if startedAt[p] then
				startedAt[p] = nil
				if st == "won" then Tel.session(p).done += 1 end
				Tel.nightResult(p, st == "won")
			end
		end
	end
end)

-- going back to the lobby or on to the next night is not quitting
workspace:GetAttributeChangedSignal("Departing"):Connect(function()
	local on = workspace:GetAttribute("Departing") == true
	for _, p in Players:GetPlayers() do Tel.setLeaving(p, on) end
end)
task.spawn(function()
	local rem = RS:WaitForChild("NightResults", 30)
	if rem then rem.OnServerEvent:Connect(function(p, choice) if choice == "lobby" and not playing() then Tel.setLeaving(p, true) end end) end
end)

Tel.onRemoving(function(plr, genuine)
	local t = startedAt[plr]
	startedAt[plr] = nil
	if genuine and t then Tel.event(plr, "LeftMidNight", math.floor(os.clock() - t), label, diff()) end
end)

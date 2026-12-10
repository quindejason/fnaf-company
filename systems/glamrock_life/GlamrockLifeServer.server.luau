--!strict
-- GlamrockLifeServer (server Script, Lobby only). u98, 10 Dec 2026, Stark's Claude (Glamrock idle/talk thread).
-- Shared state for the lobby Glamrock Freddy so every player sees the same thing. The bones are animated on each client
-- (StarterPlayerScripts.GlamrockLife, pose numbers in ReplicatedStorage.GlamrockPoses); this script only sets attributes
-- on Workspace.Lobby.GlamrockShop.GlamrockFreddy:
--   Talkers  number   how many players have GLAMROCK.EXE open (> 0 = he talks)
--   TalkTo   number   UserId of the newest player with the menu open (he faces them), 0 = none
--   Focus    number   UserId he looks at: TalkTo, else the nearest player within 22 studs, 0 = none (he looks around)
--   WaveAt / WaveT    UserId + server time (workspace:GetServerTimeNow) of his last wave at someone walking up
-- CupcakeShopClient fires LobbyRemotes.GlamrockTalk(true) when the menu opens and (false) when it closes.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local remotes = RS:WaitForChild("LobbyRemotes")
local re = remotes:FindFirstChild("GlamrockTalk") :: RemoteEvent?
if not re then
	local r = Instance.new("RemoteEvent")
	r.Name = "GlamrockTalk"
	r.Parent = remotes
	re = r
end
local talkRE = re :: RemoteEvent

local freddy = workspace:WaitForChild("Lobby"):WaitForChild("GlamrockShop"):WaitForChild("GlamrockFreddy") :: Model

local OPEN_RANGE = 30     -- must be this close to open (the prompt is ~10)
local KEEP_RANGE = 26     -- menu counted as closed past this (the client closes it at 18)
local LOOK_RANGE = 22
local WAVE_RANGE = 14

local openSince: { [Player]: number } = {}
local wasNear: { [Player]: boolean } = {}
local lastWaveAt: { [Player]: number } = {}
local lastWave = -99

local function rootOf(p: Player): BasePart?
	local c = p.Character
	local h = c and c:FindFirstChild("HumanoidRootPart")
	return (h and h:IsA("BasePart")) and h or nil
end
local function dist(p: Player): number
	local h = rootOf(p)
	if not h then return math.huge end
	return (h.Position - freddy:GetPivot().Position).Magnitude
end

local function publish()
	local n, newest, t = 0, nil :: Player?, -1
	for p, since in pairs(openSince) do
		n += 1
		if since > t then t = since; newest = p end
	end
	freddy:SetAttribute("Talkers", n)
	freddy:SetAttribute("TalkTo", newest and newest.UserId or 0)
end

talkRE.OnServerEvent:Connect(function(plr: Player, isOpen: any)
	if type(isOpen) ~= "boolean" then return end
	if isOpen then
		if dist(plr) > OPEN_RANGE then return end
		openSince[plr] = os.clock()
	else
		openSince[plr] = nil
	end
	publish()
end)

Players.PlayerRemoving:Connect(function(p)
	openSince[p] = nil; wasNear[p] = nil; lastWaveAt[p] = nil
	publish()
end)

publish()
freddy:SetAttribute("Focus", 0)
freddy:SetAttribute("WaveAt", 0)
freddy:SetAttribute("WaveT", 0)

while true do
	task.wait(0.25)
	if not freddy.Parent then continue end
	-- a menu left open by someone who walked off or died stops counting
	local changed = false
	for p in pairs(openSince) do
		if p.Parent ~= Players or dist(p) > KEEP_RANGE then openSince[p] = nil; changed = true end
	end
	if changed then publish() end
	-- who he looks at
	local focus = freddy:GetAttribute("TalkTo") or 0
	if focus == 0 then
		local best = LOOK_RANGE
		for _, p in Players:GetPlayers() do
			local d = dist(p)
			if d < best then best = d; focus = p.UserId end
		end
	end
	if freddy:GetAttribute("Focus") ~= focus then freddy:SetAttribute("Focus", focus) end
	-- wave at someone who walks up (once per player per 25 s, at most one wave every 4 s), not mid-conversation
	local now = os.clock()
	for _, p in Players:GetPlayers() do
		local near = dist(p) < WAVE_RANGE
		if near and not wasNear[p] and (freddy:GetAttribute("Talkers") or 0) == 0
			and now - (lastWaveAt[p] or -99) > 25 and now - lastWave > 4 then
			lastWaveAt[p] = now; lastWave = now
			freddy:SetAttribute("WaveAt", p.UserId)
			freddy:SetAttribute("WaveT", workspace:GetServerTimeNow())
		end
		wasNear[p] = near
	end
end

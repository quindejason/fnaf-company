-- Watch (Story server). u241, 23 Dec 2026, Brady: "add to the dev menu the ability to join not just nights but peoples endless runs and
-- story mode games". A developer who came in with WATCH (ServerStorage.DevVisit) has the attribute Watcher and no character: nothing sees,
-- hears or counts them, and they can never be the host. This follows whoever they look at, so the map around that player is loaded.
-- Client: StarterPlayerScripts.StoryWatch. Remote: ReplicatedStorage.StoryWatchCommand ("look", userId / "lobby").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LOBBY = 105872289367070
local Watch = {}
local looking = {} -- [watcher] = user id

local re = Instance.new("RemoteEvent")
re.Name = "StoryWatchCommand"
re.Parent = ReplicatedStorage
re.OnServerEvent:Connect(function(player, cmd, id)
	if not player:GetAttribute("Watcher") then return end
	if cmd == "look" and type(id) == "number" then looking[player] = id
	elseif cmd == "lobby" and not game:GetService("RunService"):IsStudio() then
		pcall(function() game:GetService("TeleportService"):TeleportAsync(LOBBY, { player }) end)
	end
end)

function Watch.arrive(player)
	if looking[player] then return end
	looking[player] = 0
	print("[Story] a developer is watching")
	task.spawn(function()
		while player.Parent do
			local target = Players:GetPlayerByUserId(looking[player])
			local root = target and target.Character and target.Character.PrimaryPart
			if player.ReplicationFocus ~= root and (root or not target) then player.ReplicationFocus = root end
			task.wait(0.25)
		end
		looking[player] = nil
	end)
end
return Watch

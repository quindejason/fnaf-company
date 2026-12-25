-- N5Dev (server): Night 5 is a test for now. Only developers get in (group rank 254+, the same rule as the other places' DevTools),
-- and they get the test menu (N5DevMenu, F2). Set OPEN to true on the day Night 5 opens to players; the menu stays developers-only.
local OPEN = false
local LOBBY = 105872289367070
local Players, RS, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
local test = game.ServerStorage:WaitForChild("N5Test")

local function isDev(p)
	if Run:IsStudio() then return workspace:GetAttribute("TestGuest") ~= true end   -- Studio: TestGuest = true shows what a normal player gets
	if p.UserId == 288766284 or p.UserId == 89944401 then return true end            -- the two owners, same as u260 in the lobby: a private group role is invisible to the rank check
	if game.CreatorType == Enum.CreatorType.User then return p.UserId == game.CreatorId end
	for i = 1, 3 do local ok, rank = pcall(p.GetRankInGroupAsync, p, game.CreatorId); if ok then return rank >= 254 end; task.wait(i) end
	return false                                                          -- Roblox didn't answer: nobody gets in by accident
end
local function join(p)
	if isDev(p) then p:SetAttribute("IsDev", true) elseif not OPEN then p:Kick("NIGHT 5 ISN'T OPEN YET"); return end
	p:SetAttribute("In", true)                                              -- N5Loop spawns nobody without this
end
Players.PlayerAdded:Connect(join); for _, p in Players:GetPlayers() do task.spawn(join, p) end

local NAMES = { Ballora = true, Foxy = true, Baby = true, Freddy = true }
local CHECK = { go = function(v) return v == 1 or v == 2 or v == 3 or v == "out" end, left = function(v) return v == 10 or v == 420 end, catch = function(v) return NAMES[v] end, chaser = function(v) return NAMES[v] end }
local PLAIN = { fill = true, freddy = true, restart = true, safe = true, lobby = true }
local last = {}; Players.PlayerRemoving:Connect(function(p) last[p] = nil end)
local cmd = Instance.new("RemoteFunction"); cmd.Name = "DevCommand"
cmd.OnServerInvoke = function(p, k, v)
	if p:GetAttribute("IsDev") ~= true then return "NOT ALLOWED" end
	if os.clock() - (last[p] or 0) < .15 then return "SLOW DOWN" end; last[p] = os.clock()
	if type(k) ~= "string" or not (PLAIN[k] or CHECK[k] and CHECK[k](v)) then return "BAD COMMAND" end
	if k == "safe" then local on = not p:GetAttribute("Safe"); p:SetAttribute("Safe", on or nil); return on and "THEY CAN'T CATCH YOU" or "THEY CAN CATCH YOU" end
	if k == "lobby" then
		if Run:IsStudio() then return "NO TELEPORTS IN STUDIO" end
		local ok, err = pcall(function() game:GetService("TeleportService"):TeleportAsync(LOBBY, { p }) end); return ok and "GOING UP..." or "FAILED: " .. tostring(err)
	end
	return test:Invoke(k, v, p)
end
cmd.Parent = RS

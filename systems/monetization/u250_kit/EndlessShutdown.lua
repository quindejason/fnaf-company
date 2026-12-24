-- EndlessShutdown (server, ENDLESS). u250. The Shutdown Remote (KnockoutItems; saved on the account, ReviveBank kind "shutdown") as in the
-- Nights and Story: every hunter on the floor drops for K.SHUTDOWN.KO seconds, one per K.SHUTDOWN.COOLDOWN seconds per server.
-- It stands above the found items in the item list (StarterPlayerScripts.EndlessShutdownSlot).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local endless = game:GetService("ServerScriptService"):WaitForChild("Endless")
local Hunters, Hide = require(endless:WaitForChild("Hunters")), require(endless:WaitForChild("Hide"))
local Bank = require(game:GetService("ServerStorage"):WaitForChild("ReviveBank"))
local K = require(RS:WaitForChild("KnockoutItems"))
local Fx = RS:WaitForChild("EndlessRemotes"):WaitForChild("Fx")
local remote = RS:FindFirstChild("EndlessShutdown") or Instance.new("RemoteEvent")
remote.Name, remote.Parent = "EndlessShutdown", RS

local function now() return workspace:GetServerTimeNow() end
local function tell(p, text) Fx:FireClient(p, "toast", text, "bad") end
local function root(p)
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return h and h.Health > 0 and p:GetAttribute("Role") == nil and not Hide.inside[p] and not p:GetAttribute("Work") and c:FindFirstChild("HumanoidRootPart") or nil
end
local function awake()
	local out, t = {}, os.clock()
	for _, h in Hunters.list do if h.stun <= t and h.root.Parent then table.insert(out, h.model) end end
	return out
end
local busy = {}
remote.OnServerEvent:Connect(function(p)
	if busy[p] or not root(p) then return end
	busy[p] = true
	local ready = workspace:GetAttribute("ShutdownReadyAt") or 0
	if Bank.count(p, "shutdown") < 1 then       -- the slot is gone already
	elseif ready > now() then tell(p, "it is recharging. " .. math.ceil(ready - now()) .. " s")
	elseif #awake() == 0 then tell(p, "nothing to shut down right now")
	else
		workspace:SetAttribute("ShutdownReadyAt", now() + K.SHUTDOWN.COOLDOWN)
		local ok, took, giveBack = pcall(Bank.take, p, "shutdown")
		local r = root(p)
		local models = awake()
		if ok and took and r and #models > 0 then
			remote:FireAllClients(r.Position, models)
			Fx:FireAllClients("toast", p.DisplayName .. " shut them all down. run")
			task.wait(0.45)
			Hunters.shock(K.SHUTDOWN.KO)
		else
			if ok and took then giveBack() end
			workspace:SetAttribute("ShutdownReadyAt", nil)
		end
	end
	task.wait(0.4)
	busy[p] = nil
end)
Players.PlayerRemoving:Connect(function(p) busy[p] = nil end)

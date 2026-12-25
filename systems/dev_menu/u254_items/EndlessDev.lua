-- EndlessDev (server, ENDLESS). u254: the dev menu of this place (client: StarterPlayerScripts.EndlessDevPanel, F2). Developers only: the group
-- rank is asked here, and every press is checked again. Being an animatronic without dying first is Endless.Main's (Revives.api.be / normal).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local isDev = require(SS:WaitForChild("DevVisit")).isDev
local Items = require(SS:WaitForChild("DevItems"))
local Bank = require(SS:WaitForChild("ReviveBank"))
local Revives = require(game:GetService("ServerScriptService"):WaitForChild("Endless"):WaitForChild("Revives"))
local devs, last = {}, {}

local H = Items.hooks
function H.receipt(info) return Revives.receipt(info) end
function H.be(p, kind) return Revives.api.be(p, kind) end
function H.normal(p) return Revives.api.normal(p) end
function H.die(p) return Revives.api.die(p) end
function H.hunter(p) return Revives.api.hunter(p) end
function H.empty(p) return Bank.devClear(p), "your new items are gone" end

local function join(p)
	devs[p] = isDev(p) or nil
	if devs[p] and p.Parent then p:SetAttribute("IsDev", true) end
end
local rf = Instance.new("RemoteFunction")
rf.Name = "EndlessDevCommand"
rf.OnServerInvoke = function(p, what)
	if not devs[p] then return false, "not allowed" end
	if last[p] and os.clock() - last[p] < 0.25 then return false, "slow down" end
	last[p] = os.clock()
	if what == "passes" then
		local off = not p:GetAttribute("DevPassesOff")
		p:SetAttribute("DevPassesOff", off or nil)
		return true, off and "passes: only what you own" or "all passes on"
	end
	local verb, arg = string.match(tostring(what), "^run_(%l+):?(%w*)$")       -- the run itself
	if verb then
		if verb == "floor" then for _, q in Players:GetPlayers() do if not devs[q] then return false, "not while others are playing here" end end end
		local ok, good, msg = pcall(Revives.api.dev, p, verb, arg)
		if not ok then warn("[EndlessDev] " .. tostring(good)); return false, "error, see the output" end
		return good, msg
	end
	return Items.run(p, what)
end
rf.Parent = RS
Players.PlayerAdded:Connect(join)
for _, p in Players:GetPlayers() do task.spawn(join, p) end
Players.PlayerRemoving:Connect(function(p) devs[p], last[p] = nil, nil end)

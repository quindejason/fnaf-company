--!strict
-- PrankJumpscare (server, Lobby + Nights 1-3). u88 (9 Dec 2026, reesesbowls): two developer products that play a FAKE
-- Freddy jumpscare to everyone else in this server. Cosmetic only: no damage, no death, no state change.
--   PrankConfig.TEAM  "Fake Jumpscare Teammates" 25 R$ (bought in a night: the whole crew, dead/spectating players too)
--   PrankConfig.LOBBY "Jumpscare Lobby"          49 R$ (bought in the Lobby: everyone in the Lobby server)
-- This place's ONE ProcessReceipt (ShopService in the Lobby, NightProducts in nights) forwards product ids it doesn't own to
-- ServerStorage.PrankReceipt:Invoke(receipt) -> ProductPurchaseDecision. Either id is honoured in any place, so a receipt
-- Roblox retries after a teleport still does its job.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local C = require(RS:WaitForChild("PrankConfig")) :: any

local remote = RS:FindFirstChild("PrankJumpscare") :: RemoteEvent?
if not remote then
	local r = Instance.new("RemoteEvent")
	r.Name = "PrankJumpscare"
	r.Parent = RS
	remote = r
end
local re = remote :: RemoteEvent

local bf = SS:FindFirstChild("PrankReceipt") :: BindableFunction?
if not bf then
	local b = Instance.new("BindableFunction")
	b.Name = "PrankReceipt"
	b.Parent = SS
	bf = b
end

local handled: { [string]: boolean } = {}
local function scareEveryoneBut(buyer: Player): number
	local n = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= buyer then
			re:FireClient(p, "scare", buyer.DisplayName)
			n += 1
		end
	end
	re:FireClient(buyer, "sent", n)
	return n
end

(bf :: BindableFunction).OnInvoke = function(r: any)
	if type(r) ~= "table" or (r.ProductId ~= C.TEAM and r.ProductId ~= C.LOBBY) then
		return Enum.ProductPurchaseDecision.NotProcessedYet       -- not ours
	end
	local id = tostring(r.PurchaseId)
	if handled[id] then return Enum.ProductPurchaseDecision.PurchaseGranted end
	local buyer = Players:GetPlayerByUserId(r.PlayerId)
	if not buyer then return Enum.ProductPurchaseDecision.NotProcessedYet end
	handled[id] = true
	scareEveryoneBut(buyer)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

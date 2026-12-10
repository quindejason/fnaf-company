--!strict
-- FriendlyFigures (server Script, Lobby only). u97, 10 Dec 2026, Stark's Claude (Friendly Animatronic thread).
-- Loads every player's saved Glamrock Freddy action figures (FriendlyFigureStore, DataStore FriendlyFigures_v1) onto the
-- attribute FriendlyFigures, which GLAMROCK.EXE (CupcakeShopClient) shows on the Friendly Animatronic card, and grants a
-- figure for each Friendly Animatronic purchase: ShopService's one ProcessReceipt forwards unknown products to
-- ServerStorage.FriendlyReceipt (this script). The figures are used in a night (FriendlyFreddyService there).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Store = require(script.Parent:WaitForChild("FriendlyFigureStore")) :: any
Store.start()

local remotes = RS:WaitForChild("LobbyRemotes")
local toastRE = remotes:WaitForChild("LobbyToast") :: RemoteEvent

local bf = SS:FindFirstChild("FriendlyReceipt") :: BindableFunction?
if not bf then
	local b = Instance.new("BindableFunction")
	b.Name = "FriendlyReceipt"
	b.Parent = SS
	bf = b
end
(bf :: BindableFunction).OnInvoke = function(r: any)
	local res = Store.receipt(r)
	if res == nil then return Enum.ProductPurchaseDecision.NotProcessedYet end
	if res == Enum.ProductPurchaseDecision.PurchaseGranted then
		local plr = Players:GetPlayerByUserId(r.PlayerId)
		if plr then
			local n = Store.get(plr)
			toastRE:FireClient(plr, string.format("Friendly Freddy action figure added! You have %d. Set him down during a night.", n))
		end
	end
	return res
end

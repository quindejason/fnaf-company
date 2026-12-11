--!strict
-- PrankJumpscare (server, Lobby + Nights 1-3). u88 (9 Dec 2026, reesesbowls): two developer products that play a FAKE
-- Freddy jumpscare. Cosmetic only: no damage, no death, no state change.
--   PrankConfig.TEAM  "Jumpscare Teammates" 25 R$. u100 (10 Dec 2026, quindejason): bought at the van's SUPPLY.EXE
--                     terminal, it gives a FREDDY MASK (player attribute Tool_freddymask, saved in DataStore
--                     FreddyMasks_v1). Hold the mask and left click (CombatClient): it is used up and everyone else in
--                     the night (dead / spectating players too) gets the jumpscare. The old always-on-screen button is gone.
--   PrankConfig.LOBBY "Jumpscare Lobby" 49 R$: bought from the Lobby's FAZ-OS button, it scares the whole Lobby server
--                     straight away (unchanged).
-- This place's ONE ProcessReceipt (ShopService in the Lobby, NightProducts in nights) forwards product ids it doesn't own to
-- ServerStorage.PrankReceipt:Invoke(receipt) -> ProductPurchaseDecision. Either id is honoured in any place, so a receipt
-- Roblox retries after a teleport still does its job (a mask bought anywhere is saved and shows up in the next night).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local DSS = game:GetService("DataStoreService")
local STUDIO = game:GetService("RunService"):IsStudio()
local C = require(RS:WaitForChild("PrankConfig")) :: any

local IN_LOBBY = game.PlaceId == C.LOBBY_PLACE
local MAX_MASKS = 10
local USE_COOLDOWN = 4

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

------------------------------------------------------------------------------------------------- the scare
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

------------------------------------------------------------------------------------------------- u100: saved masks
-- key "u_<userId>" = { count = n, receipts = { purchaseId, ... (last 30) } }
local store: DataStore? = nil
pcall(function() store = DSS:GetDataStore("FreddyMasks_v1") end)
local loaded: { [Player]: boolean } = {}

local function setCount(plr: Player, n: number)
	if plr.Parent == Players then plr:SetAttribute("Tool_freddymask", math.clamp(n, 0, MAX_MASKS)) end
end

local function load(plr: Player)
	if not store then setCount(plr, (plr:GetAttribute("Tool_freddymask") :: number?) or 0); loaded[plr] = true; return end
	for attempt = 1, (STUDIO and 1 or 3) do
		local ok, data = pcall(function() return (store :: DataStore):GetAsync("u_" .. plr.UserId) end)
		if ok then
			local n = type(data) == "table" and tonumber(data.count) or 0
			setCount(plr, n or 0)
			loaded[plr] = true
			return
		end
		task.wait(attempt * 2)
	end
	-- the store is down: no masks shown this visit (nothing is lost, they are still saved)
	setCount(plr, (plr:GetAttribute("Tool_freddymask") :: number?) or 0)
end

-- add (delta > 0, with the receipt id so a retried receipt is counted once) or use up (delta < 0). Returns the new count,
-- or nil if the change could not be saved / is not allowed.
local function changeLocal(plr: Player, delta: number): number?
	local n = ((plr:GetAttribute("Tool_freddymask") :: number?) or 0) + delta
	if n < 0 then return nil end
	setCount(plr, n)
	return n
end
local function change(plr: Player, delta: number, receiptId: string?): number?
	if not store then return changeLocal(plr, delta) end
	local result: number? = nil
	local ok, err = pcall(function()
		(store :: DataStore):UpdateAsync("u_" .. plr.UserId, function(old: any)
			local d = type(old) == "table" and old or { count = 0, receipts = {} }
			d.count = tonumber(d.count) or 0
			d.receipts = type(d.receipts) == "table" and d.receipts or {}
			if receiptId and table.find(d.receipts, receiptId) then result = d.count; return nil end   -- already counted
			local n = d.count + delta
			if n < 0 then result = nil; return nil end
			d.count = math.min(n, MAX_MASKS)
			if receiptId then
				table.insert(d.receipts, receiptId)
				while #d.receipts > 30 do table.remove(d.receipts, 1) end
			end
			result = d.count
			return d
		end)
	end)
	if not ok then
		-- a Studio test without API access: keep it on the attribute so the item can still be tried
		if STUDIO then return changeLocal(plr, delta) end
		warn("[PrankJumpscare] mask save failed:", err); return nil
	end
	if result ~= nil then setCount(plr, result :: number) end
	return result
end

Players.PlayerAdded:Connect(function(p) task.spawn(load, p) end)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(load, p) end
Players.PlayerRemoving:Connect(function(p) loaded[p] = nil end)

------------------------------------------------------------------------------------------------- receipts
local handled: { [string]: boolean } = {}
;(bf :: BindableFunction).OnInvoke = function(r: any)
	if type(r) ~= "table" or (r.ProductId ~= C.TEAM and r.ProductId ~= C.LOBBY) then
		return Enum.ProductPurchaseDecision.NotProcessedYet       -- not ours
	end
	local id = tostring(r.PurchaseId)
	if handled[id] then return Enum.ProductPurchaseDecision.PurchaseGranted end
	local buyer = Players:GetPlayerByUserId(r.PlayerId)
	if not buyer then return Enum.ProductPurchaseDecision.NotProcessedYet end
	if r.ProductId == C.TEAM then
		-- u100: a Freddy mask, saved (granted only once it is saved, so Roblox retries if the store is down)
		local n = change(buyer, 1, id)
		if n == nil then return Enum.ProductPurchaseDecision.NotProcessedYet end
		handled[id] = true
		re:FireClient(buyer, "mask", n)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	handled[id] = true
	scareEveryoneBut(buyer)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

------------------------------------------------------------------------------------------------- u100: using a mask
local lastUse: { [Player]: number } = {}
re.OnServerEvent:Connect(function(plr: Player, cmd: any)
	if cmd ~= "use" or IN_LOBBY then return end
	if lastUse[plr] and os.clock() - lastUse[plr] < USE_COOLDOWN then return end
	if ((plr:GetAttribute("Tool_freddymask") :: number?) or 0) < 1 then return end
	if plr:GetAttribute("Spectating") or plr:GetAttribute("GoldenFreddy") or plr:GetAttribute("GF_Captive") then return end
	local ch = plr.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	lastUse[plr] = os.clock()
	-- used up right away on screen, then saved (the saved count is put back on the attribute when the save lands)
	local before = (plr:GetAttribute("Tool_freddymask") :: number?) or 0
	scareEveryoneBut(plr)
	if not store or not loaded[plr] then setCount(plr, before - 1); return end
	setCount(plr, before - 1)
	task.spawn(function()
		local n = nil
		local okS = pcall(function() n = (store :: DataStore):UpdateAsync("u_" .. plr.UserId, function(old: any)
			local d = type(old) == "table" and old or { count = 0, receipts = {} }
			d.count = math.max(0, (tonumber(d.count) or 0) - 1)
			return d
		end) end)
		if okS and type(n) == "table" then setCount(plr, tonumber((n :: any).count) or 0)
		elseif not okS then warn("[PrankJumpscare] could not save a used mask for", plr.Name) end
	end)
end)
Players.PlayerRemoving:Connect(function(p) lastUse[p] = nil end)

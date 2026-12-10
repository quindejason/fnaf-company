--!strict
-- FriendlyFigureStore (server ModuleScript in ServerScriptService; the SAME file in the Lobby and Nights 1-3).
-- u97, 10 Dec 2026, Stark's Claude (Friendly Animatronic thread).
-- The Friendly Animatronic (developer product Monetization.Products.friendly = 3742605118, 80 R$) gives ONE Glamrock Freddy
-- action figure. Figures are saved per player in DataStore FriendlyFigures_v1, key "u_<userId>":
--     { figures = n, receipts = { [PurchaseId] = os.time() } }   (the newest KEEP_RECEIPTS PurchaseIds are remembered)
-- A figure stays until its owner uses it: dying, a night ending or changing places never takes one away. Using one
-- (FriendlyFreddyService, nights only) spends it with UpdateAsync BEFORE Freddy appears; if that save fails nothing is
-- spent and he doesn't appear (refund() puts one back if he couldn't appear after all).
-- Every place mirrors the count on the player attribute FriendlyFigures (the Lobby's GLAMROCK.EXE card shows it; the
-- nights copy it to Tool_friendly for the inventory).
-- receipt() is idempotent per PurchaseId: Roblox retries receipts and may deliver one to whichever server the buyer is in
-- (Lobby: ShopService -> ServerStorage.FriendlyReceipt; nights: NightProducts -> ServerStorage.FriendlyReceipt), and the F2
-- dev menu sends made-up "DEV-..." receipts through the same path.
-- Studio: session only, nothing is read or written (like the cupcake). workspace attribute DevFriendlyFigures = n gives
-- everyone n figures to test with.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local M = require(RS:WaitForChild("Monetization")) :: any

local Store = {}
local KEEP_RECEIPTS = 60
local isStudio = RunService:IsStudio()
local ds: DataStore? = nil
pcall(function() ds = game:GetService("DataStoreService"):GetDataStore("FriendlyFigures_v1") end)

local counts: { [Player]: number } = {}
local loaded: { [Player]: boolean } = {}
local changed = Instance.new("BindableEvent")
Store.Changed = changed.Event   -- fires (player, count) whenever a count changes

local function set(plr: Player, n: number)
	counts[plr] = n
	if plr.Parent == Players then plr:SetAttribute("FriendlyFigures", n) end
	changed:Fire(plr, n)
end

function Store.productId(): number
	return (M.Products and tonumber(M.Products.friendly)) or 0
end
function Store.get(plr: Player): number return counts[plr] or 0 end
function Store.isLoaded(plr: Player): boolean return loaded[plr] == true end

local function key(userId: number): string return "u_" .. userId end

function Store.load(plr: Player)
	if isStudio then
		loaded[plr] = true
		set(plr, math.max(0, math.floor(tonumber(workspace:GetAttribute("DevFriendlyFigures")) or 0)))
		return
	end
	if not ds then return end
	for attempt = 1, 4 do
		local ok, d = pcall(function() return (ds :: DataStore):GetAsync(key(plr.UserId)) end)
		if ok then
			loaded[plr] = true
			set(plr, type(d) == "table" and math.max(0, math.floor(tonumber(d.figures) or 0)) or 0)
			return
		end
		task.wait(attempt * 2)
	end
	warn("[FriendlyFigureStore] couldn't load figures for ", plr.UserId, "; spending still checks the saved count")
end

local function trim(rec: { [string]: any })
	local list = {}
	for k, t in pairs(rec) do table.insert(list, { k = k, t = tonumber(t) or 0 }) end
	if #list <= KEEP_RECEIPTS then return end
	table.sort(list, function(a, b) return a.t > b.t end)
	for i = KEEP_RECEIPTS + 1, #list do rec[list[i].k] = nil end
end

-- A receipt for the Friendly Animatronic: grant one figure (once per PurchaseId). Returns the decision, or nil when the
-- receipt is for some other product (so the caller can keep looking).
function Store.receipt(r: any): Enum.ProductPurchaseDecision?
	local pid = Store.productId()
	if pid == 0 or type(r) ~= "table" or r.ProductId ~= pid then return nil end
	local plr = Players:GetPlayerByUserId(r.PlayerId)
	local purchase = tostring(r.PurchaseId)
	if isStudio then
		if not plr then return Enum.ProductPurchaseDecision.NotProcessedYet end
		set(plr, Store.get(plr) + 1)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	if not ds then return Enum.ProductPurchaseDecision.NotProcessedYet end
	local newN = -1
	local ok, err = pcall(function()
		(ds :: DataStore):UpdateAsync(key(r.PlayerId), function(old)
			local d = if type(old) == "table" then old else { figures = 0, receipts = {} }
			d.receipts = if type(d.receipts) == "table" then d.receipts else {}
			d.figures = math.max(0, math.floor(tonumber(d.figures) or 0))
			if d.receipts[purchase] then newN = d.figures; return nil end   -- already granted: change nothing
			d.figures += 1
			d.receipts[purchase] = os.time()
			trim(d.receipts)
			newN = d.figures
			return d
		end)
	end)
	if not ok then
		warn("[FriendlyFigureStore] grant failed (Roblox will retry): ", err)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if plr and newN >= 0 then loaded[plr] = true; set(plr, newN) end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

-- Spend one figure before Freddy appears. true = spent; false = none left, or the save failed (nothing spent).
function Store.spend(plr: Player): boolean
	if isStudio then
		if Store.get(plr) < 1 then return false end
		set(plr, Store.get(plr) - 1)
		return true
	end
	if not ds then return false end
	local left = -1
	local ok, err = pcall(function()
		(ds :: DataStore):UpdateAsync(key(plr.UserId), function(old)
			if type(old) ~= "table" then left = -1; return nil end
			local n = math.max(0, math.floor(tonumber(old.figures) or 0))
			if n < 1 then left = -1; return nil end
			old.figures = n - 1
			left = n - 1
			return old
		end)
	end)
	if not ok then warn("[FriendlyFigureStore] couldn't spend a figure: ", err); return false end
	if left < 0 then set(plr, 0); return false end
	loaded[plr] = true
	set(plr, left)
	return true
end

-- Put one back (Freddy couldn't appear after the figure was spent). Best effort, retried a few times.
function Store.refund(plr: Player)
	if isStudio then set(plr, Store.get(plr) + 1); return end
	if not ds then return end
	local userId = plr.UserId
	task.spawn(function()
		for attempt = 1, 5 do
			local newN = -1
			local ok = pcall(function()
				(ds :: DataStore):UpdateAsync(key(userId), function(old)
					local d = if type(old) == "table" then old else { figures = 0, receipts = {} }
					d.figures = math.max(0, math.floor(tonumber(d.figures) or 0)) + 1
					newN = d.figures
					return d
				end)
			end)
			if ok then
				if plr.Parent == Players and newN >= 0 then set(plr, newN) end
				return
			end
			task.wait(attempt * 3)
		end
		warn("[FriendlyFigureStore] refund failed for ", userId)
	end)
end

local started = false
function Store.start()
	if started then return end
	started = true
	Players.PlayerAdded:Connect(function(p) task.spawn(Store.load, p) end)
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(Store.load, p) end
	Players.PlayerRemoving:Connect(function(p) counts[p] = nil; loaded[p] = nil end)
	-- a figure that failed to load is retried in the background
	task.spawn(function()
		while true do
			task.wait(20)
			for _, p in ipairs(Players:GetPlayers()) do
				if not loaded[p] then task.spawn(Store.load, p) end
			end
		end
	end)
end

return Store

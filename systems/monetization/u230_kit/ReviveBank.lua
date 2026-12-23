--!strict
-- ReviveBank (server module, lobby and Nights). u230 (22 Dec 2026, Brady: "earn revives by joining the group ... and as daily
-- rewards"; VIP: "1 golden freddy revive every day and 3 normal revives every day"). Revives saved on the player's own account, used in
-- Classic and in Story. The record is Story's (StoryServer.StoryProducts): DataStore StoryRevives_v1, key u<userId>,
--   { n = { revive = 2, golden = 1, ... }, done = { last 60 receipts }, vip = { d = day, revive = used, golden = used } }
-- VIP's daily ones need no claim and don't pile up: every UTC day the owner may use 3 + 1, and they go before the saved ones.
-- Attributes for the UI: Saved_revive, Saved_golden (what can be used now, VIP included), VipRevives, VipGolden.
-- Studio uses its own store; with no DataStores at all the counts last for the session.
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local isStudio = game:GetService("RunService"):IsStudio()
local B = {}
B.VIP = { revive = 3, golden = 1 } :: { [string]: number }
local KINDS = { "revive", "golden" }
local store: DataStore? = nil
pcall(function() store = DSS:GetDataStore(isStudio and "StoryRevives_dev_v1" or "StoryRevives_v1") end)
local memory: { [number]: any } = {}   -- Studio without API access
local recs: { [Player]: any } = {}

local function today(): number return os.time() // 86400 end
local function clean(old: any): any
	old = type(old) == "table" and old or {}
	old.n = type(old.n) == "table" and old.n or {}
	old.done = type(old.done) == "table" and old.done or {}
	return old
end
local function vipLeft(plr: Player, rec: any, kind: string): number
	if plr:GetAttribute("Pass_vip") ~= true or not B.VIP[kind] then return 0 end
	local v = type(rec.vip) == "table" and rec.vip.d == today() and rec.vip or {}
	return math.max(0, B.VIP[kind] - (v[kind] or 0))
end
local function show(plr: Player)
	local rec = recs[plr]
	if not rec or not plr.Parent then return end
	for _, k in ipairs(KINDS) do plr:SetAttribute("Saved_" .. k, (rec.n[k] or 0) + vipLeft(plr, rec, k)) end
	plr:SetAttribute("VipRevives", vipLeft(plr, rec, "revive"))
	plr:SetAttribute("VipGolden", vipLeft(plr, rec, "golden"))
end
-- one safe write. fn(record) returns false to leave it alone. -> worked, what fn said
local function write(userId: number, fn: (any) -> boolean): (boolean, boolean)
	local said, now = false, nil
	local ok, err = pcall(function()
		now = (store :: DataStore):UpdateAsync("u" .. userId, function(old)
			local rec = clean(old)
			said = fn(rec)
			if not said then now = nil; return nil end
			return rec, { userId }
		end)
	end)
	if not ok and isStudio then
		local rec = clean(memory[userId])
		said = fn(rec); memory[userId] = rec; now = rec; ok = true
	end
	if not ok then warn("[ReviveBank] ", err); return false, false end
	local plr = Players:GetPlayerByUserId(userId)
	if plr and now then recs[plr] = clean(now); show(plr) end
	return true, said
end

function B.count(plr: Player, kind: string): number return (plr:GetAttribute("Saved_" .. kind) :: number?) or 0 end

-- add n. receipt = a name that can only ever pay once (a PurchaseId, "daily-rev-<day>"...). True when it is safely on the account
function B.grant(userId: number, kind: string, n: number, receipt: string): boolean
	if not B.VIP[kind] or n < 1 then return false end
	for i = 1, 3 do
		local ok = write(userId, function(rec)
			if table.find(rec.done, receipt) then return false end
			rec.n[kind] = (rec.n[kind] or 0) + n
			table.insert(rec.done, receipt)
			while #rec.done > 60 do table.remove(rec.done, 1) end
			return true
		end)
		if ok then return true end
		task.wait(i)
	end
	return false
end

-- take one (VIP's first). -> true and a function that gives it back if the revive then didn't happen
function B.take(plr: Player, kind: string): (boolean, (() -> ())?)
	if not B.VIP[kind] then return false, nil end
	local fromVip = false
	local ok, took = write(plr.UserId, function(rec)
		if vipLeft(plr, rec, kind) > 0 then
			if type(rec.vip) ~= "table" or rec.vip.d ~= today() then rec.vip = { d = today() } end
			rec.vip[kind] = (rec.vip[kind] or 0) + 1
			fromVip = true
			return true
		end
		fromVip = false
		if (rec.n[kind] or 0) < 1 then return false end
		rec.n[kind] -= 1
		return true
	end)
	if not (ok and took) then return false, nil end
	return true, function()
		write(plr.UserId, function(rec)
			if fromVip and type(rec.vip) == "table" then rec.vip[kind] = math.max(0, (rec.vip[kind] or 0) - 1)
			else rec.n[kind] = (rec.n[kind] or 0) + 1 end
			return true
		end)
	end
end

local function open(plr: Player)
	plr:GetAttributeChangedSignal("Pass_vip"):Connect(function() show(plr) end)
	local got: any = nil
	for i = 1, 3 do
		local ok, v = pcall(function() return (store :: DataStore):GetAsync("u" .. plr.UserId) end)
		if ok then got = v; break end
		if isStudio then got = memory[plr.UserId]; break end
		task.wait(i)
	end
	if recs[plr] == nil and plr.Parent then recs[plr] = clean(got) end   -- (a grant may have landed first)
	show(plr)
end
Players.PlayerAdded:Connect(open)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(open, p) end
Players.PlayerRemoving:Connect(function(p) recs[p] = nil end)
task.spawn(function()   -- a new day while you play: VIP's refill
	local d = today()
	while true do
		task.wait(30)
		if d ~= today() then d = today(); for _, p in ipairs(Players:GetPlayers()) do show(p) end end
	end
end)
return B

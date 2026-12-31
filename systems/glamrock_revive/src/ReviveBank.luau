--!strict
-- ReviveBank (ServerScriptService, Nights). u263. Paid revives that could not be used right away are saved on the player's account, so
-- nobody loses one by leaving, by a night ending, or by buying at a bad moment. Same record as u230 / u250's bank, so a revive saved
-- back then still works: DataStore StoryRevives_v1, key u<userId>, { n = { revive, golden, glamrock, ... }, done = { receipts }, ... }.
-- Everything else in the record is left alone. The death screen reads the player attributes Saved_<kind>.
-- Studio uses its own store; with no DataStore access at all the counts last for the session.
local Players = game:GetService("Players")
local isStudio = game:GetService("RunService"):IsStudio()
local B = {}
local KINDS = { revive = true, golden = true, glamrock = true }
local store: DataStore? = nil
pcall(function() store = game:GetService("DataStoreService"):GetDataStore(if isStudio then "StoryRevives_dev_v1" else "StoryRevives_v1") end)
local memory: { [number]: any } = {}
local recs: { [Player]: any } = {}

local function clean(old: any): any
	old = if type(old) == "table" then old else {}
	old.n = if type(old.n) == "table" then old.n else {}
	old.done = if type(old.done) == "table" then old.done else {}
	return old
end
local function show(plr: Player)
	local rec = recs[plr]
	if not rec or not plr.Parent then return end
	for k in pairs(KINDS) do plr:SetAttribute("Saved_" .. k, rec.n[k] or 0) end
end
-- one safe write; fn(record) returns false to leave it alone. -> written or left alone safely, what fn said
local function write(userId: number, fn: (any) -> boolean): (boolean, boolean)
	local said, now = false, nil
	local ok, err = pcall(function()
		now = (store :: DataStore):UpdateAsync("u" .. userId, function(old)
			local rec = clean(old)
			said = fn(rec)
			if not said then return nil end
			return rec, { userId }
		end)
	end)
	if not ok and isStudio then
		local rec = clean(memory[userId])
		said = fn(rec); memory[userId] = rec; now = rec; ok = true
	end
	if not ok then warn("[ReviveBank]", err); return false, false end
	local plr = Players:GetPlayerByUserId(userId)
	if plr and said and now then recs[plr] = clean(now); show(plr) end
	return true, said
end
local function mark(rec: any, receipt: string)
	table.insert(rec.done, receipt)
	while #rec.done > 60 do table.remove(rec.done, 1) end
end

function B.count(plr: Player, kind: string): number return (plr:GetAttribute("Saved_" .. kind) :: number?) or 0 end
-- a receipt this account was already paid for (known from joining; no extra request)
function B.seen(plr: Player, receipt: string): boolean
	local rec = recs[plr]
	return rec ~= nil and table.find(rec.done, receipt) ~= nil
end
-- remember a receipt that was used on the spot
function B.mark(userId: number, receipt: string)
	write(userId, function(rec)
		if table.find(rec.done, receipt) then return false end
		mark(rec, receipt)
		return true
	end)
end
-- add n. The same receipt only ever pays once. True when it is safely on the account
function B.grant(userId: number, kind: string, n: number, receipt: string): boolean
	if not KINDS[kind] or n < 1 then return false end
	for i = 1, 3 do
		if write(userId, function(rec)
			if table.find(rec.done, receipt) then return false end
			rec.n[kind] = (rec.n[kind] or 0) + n
			mark(rec, receipt)
			return true
		end) then return true end
		task.wait(i)
	end
	return false
end
-- take one. -> true and a function that gives it back if the revive then didn't happen
function B.take(plr: Player, kind: string): (boolean, (() -> ())?)
	if not KINDS[kind] then return false, nil end
	local ok, took = write(plr.UserId, function(rec)
		if (rec.n[kind] or 0) < 1 then return false end
		rec.n[kind] -= 1
		return true
	end)
	if not (ok and took) then return false, nil end
	local id = plr.UserId
	return true, function()
		for i = 1, 3 do
			if write(id, function(rec) rec.n[kind] = (rec.n[kind] or 0) + 1; return true end) then return end
			task.wait(i)
		end
	end
end

local function open(plr: Player)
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
return B

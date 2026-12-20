-- u135 FriendlyFigureStore (+ FriendlyFreddyService in nights) patch: Permanent Glamrock Freddy pass (Edit; idempotent)
local SSS = game.ServerScriptService
local st = SSS:FindFirstChild("FriendlyFigureStore")
if not st then return "no store here" end
local s = st.Source
local res = {}
local function mk(src) return function(old, new)
	local a, b = src.s:find(old, 1, true)
	assert(a, "anchor not found: " .. old:sub(1, 70))
	assert(not src.s:find(old, b + 1, true), "anchor not unique: " .. old:sub(1, 70))
	src.s = src.s:sub(1, a - 1) .. new .. src.s:sub(b + 1)
end end
if not s:find("u135", 1, true) then
	local S = { s = s }; local rep = mk(S)
	rep([[local function set(plr: Player, n: number)
	counts[plr] = n
	if plr.Parent == Players then plr:SetAttribute("FriendlyFigures", n) end
	changed:Fire(plr, n)
end]], [[-- u135 (20 Dec 2026, Hannah): Permanent Glamrock Freddy game pass (Monetization.Passes.glamrock_perm, 199 R$). Its owner
-- gets ONE free Glamrock Freddy per night run on top of any saved figures: no figure is spent for it. It is used first.
-- Tracked by UserId for the run (rejoining the same server doesn't refill it); a new run (RoundState back to "playing")
-- gives it again. Store.total(plr) = saved figures + the free one if it is still there; Changed fires with the total.
local freeUsed: { [number]: boolean } = {}
local lastSpendFree: { [Player]: boolean } = {}
function Store.free(plr: Player): boolean
	return M.owns(plr, "glamrock_perm") and not freeUsed[plr.UserId]
end
function Store.total(plr: Player): number
	return (counts[plr] or 0) + (if Store.free(plr) then 1 else 0)
end
local function set(plr: Player, n: number)
	counts[plr] = n
	if plr.Parent == Players then plr:SetAttribute("FriendlyFigures", n); plr:SetAttribute("FriendlyFree", Store.free(plr)) end
	changed:Fire(plr, Store.total(plr))
end
function Store.refreshFree(plr: Player) set(plr, counts[plr] or 0) end]])
	rep([[function Store.spend(plr: Player): boolean
]], [[function Store.spend(plr: Player): boolean
	if Store.free(plr) then   -- u135: the permanent pass's free Freddy for this run goes first, nothing saved
		freeUsed[plr.UserId] = true
		lastSpendFree[plr] = true
		set(plr, counts[plr] or 0)
		return true
	end
	lastSpendFree[plr] = nil
]])
	rep([[function Store.refund(plr: Player)
]], [[function Store.refund(plr: Player)
	if lastSpendFree[plr] then   -- u135: it was the free one: just give it back
		lastSpendFree[plr] = nil
		freeUsed[plr.UserId] = nil
		set(plr, counts[plr] or 0)
		return
	end
]])
	rep([[	Players.PlayerRemoving:Connect(function(p) counts[p] = nil; loaded[p] = nil end)]], [[	Players.PlayerRemoving:Connect(function(p) counts[p] = nil; loaded[p] = nil; lastSpendFree[p] = nil end)
	-- u135: the pass bought / given mid-session, and a new night run refilling the free Freddy
	local function watch(p: Player) p:GetAttributeChangedSignal("Pass_glamrock_perm"):Connect(function() Store.refreshFree(p) end) end
	Players.PlayerAdded:Connect(watch)
	for _, p in ipairs(Players:GetPlayers()) do watch(p) end
	local lastState = workspace:GetAttribute("RoundState")
	workspace:GetAttributeChangedSignal("RoundState"):Connect(function()
		local now = workspace:GetAttribute("RoundState")
		if now == "playing" and lastState ~= "playing" then
			table.clear(freeUsed)
			for _, p in ipairs(Players:GetPlayers()) do Store.refreshFree(p) end
		end
		lastState = now
	end)]])
	st.Source = S.s
	table.insert(res, "store patched")
else
	table.insert(res, "store already")
end
local ffs = SSS:FindFirstChild("FriendlyFreddyService")
if ffs and not ffs.Source:find("u135", 1, true) then
	local F = { s = ffs.Source }; local rep = mk(F)
	rep([[for _, p in ipairs(Players:GetPlayers()) do
	local n = Store.get(p)
	p:SetAttribute("Tool_friendly", if n > 0 then n else nil)
end]], [[for _, p in ipairs(Players:GetPlayers()) do
	local n = Store.total(p)   -- u135: saved figures + the permanent pass's free one
	p:SetAttribute("Tool_friendly", if n > 0 then n else nil)
end]])
	rep([[	if Store.get(plr) < 1 then return end
	if not playing() then]], [[	if Store.total(plr) < 1 then return end   -- u135: counts the permanent pass's free Freddy
	if not playing() then]])
	ffs.Source = F.s
	table.insert(res, "ffs patched")
end
return table.concat(res, ", ")

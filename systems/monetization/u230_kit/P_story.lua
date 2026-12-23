return {
{ at = "RS", name = "GoldenFreddyConfig", { "C.PRICE_FALLBACK = 149", "C.PRICE_FALLBACK = 99   -- u230: was 149" } },
{ at = "SS", name = "StoryServer.ItemService",
	{ "VIP gets one per visit", "VIP's is gone (u230, Brady: VIP is cosmetics only)" },
	{ [[Monetization.owns(p, "cupcake") or p:GetAttribute("Pass_vip") == true or nil]], [[Monetization.owns(p, "cupcake") or nil]] } },
{ at = "RS", name = "Story.Config",
	{ [[{ key = "lantern", sells = "n4_pack", name = "Haunted Lantern", price = 249, text = "Comes in the Night 4 Pack: Buddy, Plush, 500 CR too.",]], [[{ key = "lantern", name = "Haunted Lantern", price = 49, text = "A flickering lantern for a flashlight.",]] },
	{ [[name = "Night Guard Outfit", price = 99,]], [[name = "Night Guard Outfit", price = 59,]] },
	{ [[name = "Technician Outfit", price = 99,]], [[name = "Technician Outfit", price = 59,]] },
	{ [[name = "Manager Outfit", price = 99,]], [[name = "Manager Outfit", price = 59,]] },
	{ [[icon = "medkit" },
	{ key = "team_revive2",]], [[icon = "medkit" },
	{ key = "revive_pack", name = "Revive Pack x5", price = 99, text = "Five Second Shifts, saved. Works in the Nights too.", icon = "medkit" },
	{ key = "team_revive2",]] },
	{ [[name = "Golden Freddy", price = 149,]], [[name = "Golden Freddy", price = 99,]] } },
{ at = "SS", name = "StoryServer.StoryProducts",
	{ [[local function capOf(key)]], [[-- u230 (22 Dec 2026, Brady): the Revive Pack is five Second Shifts; VIP may use 3 Second Shifts and 1 Golden Freddy every UTC day
-- (record.vip = { d = day, revive = used, golden = used }, shared with the Nights' ServerStorage.ReviveBank). They go before saved ones
local AMOUNT = {}
if (Monetization.Products.revive_pack or 0) ~= 0 then live[Monetization.Products.revive_pack] = "revive" AMOUNT[Monetization.Products.revive_pack] = Monetization.RevivePackSize or 5 end
local VIP = { revive = 3, golden = 1 }
local function today() return os.time() // 86400 end
local function vipLeft(player, b, key)
	if not VIP[key] or player:GetAttribute("Pass_vip") ~= true then return 0 end
	return math.max(0, VIP[key] - (b.vip and b.vip.d == today() and b.vip[key] or 0))
end
local function capOf(key)]] },
	{ [[player:SetAttribute("Saved_" .. k, b.n[k] or 0) end]], [[player:SetAttribute("Saved_" .. k, (b.n[k] or 0) + vipLeft(player, b, k)) end]] },
	{ [[	local paid = table.clone(b.debt)
]], [[	local paid = table.clone(b.debt)
	local vipPaid = b.vipDebt
	b.vipDebt = {}
]] },
	{ [[			if fn then fn(old) end
			return old, { userId }]], [[			for _, v in vipPaid do -- v = { day, key }
				if type(old.vip) ~= "table" or (old.vip.d or 0) < v[1] then old.vip = { d = v[1] } end
				if old.vip.d == v[1] then old.vip[v[2] ] = (old.vip[v[2] ] or 0) + 1 end
			end
			if fn then fn(old) end
			return old, { userId }]] },
	{ [[		b.n = {}
		for _, k in KEYS do b.n[k] = math.max(0, (now.n[k] or 0) - (b.debt[k] or 0)) end
	end)]], [[		b.n = {}
		for _, k in KEYS do b.n[k] = math.max(0, (now.n[k] or 0) - (b.debt[k] or 0)) end
		b.vip = type(now.vip) == "table" and table.clone(now.vip) or nil
		for _, v in b.vipDebt do -- used while this was being written
			if not b.vip or b.vip.d ~= v[1] then b.vip = { d = v[1] } end
			b.vip[v[2] ] = (b.vip[v[2] ] or 0) + 1
		end
	end)
	if not ok then for _, v in vipPaid do table.insert(b.vipDebt, v) end end]] },
	{ [[if next(b.debt) == nil or write(userId, b) then return end]], [[if (next(b.debt) == nil and next(b.vipDebt) == nil) or write(userId, b) then return end]] },
	{ [[local b = { n = {}, debt = {}, busy = true }]], [[local b = { n = {}, debt = {}, vipDebt = {}, busy = true }]] },
	{ [[for _, k in KEYS do b.n[k] = rec.n[k] or 0 end end
	b.busy = false]], [[for _, k in KEYS do b.n[k] = rec.n[k] or 0 end end
	if ok and type(rec) == "table" and type(rec.vip) == "table" then b.vip = rec.vip end
	b.busy = false]] },
	{ [[local function saved(b, kind, down)]], [[local function saved(player, b, kind, down)]] },
	{ [[if kind ~= "team" then return (b.n[kind] or 0) > 0 and kind or nil end]], [[if kind ~= "team" then return (b.n[kind] or 0) + vipLeft(player, b, kind) > 0 and kind or nil end]] },
	{ [[local key = saved(b, kind,]], [[local key = saved(player, b, kind,]] },
	{ [[	if ok then
		b.n[key] -= 1
		b.debt[key] = (b.debt[key] or 0) + 1
]], [[	if ok then
		if vipLeft(player, b, key) > 0 then
			if not b.vip or b.vip.d ~= today() then b.vip = { d = today() } end
			b.vip[key] = (b.vip[key] or 0) + 1
			table.insert(b.vipDebt, { today(), key })
		else
			b.n[key] -= 1
			b.debt[key] = (b.debt[key] or 0) + 1
		end
]] },
	{ "function Products.grant(player, key, receipt)", "function Products.grant(player, key, receipt, amount)" },
	{ "		rec.n[key] = (rec.n[key] or 0) + 1\n		if receipt then", "		rec.n[key] = (rec.n[key] or 0) + (amount or 1)\n		if receipt then" },
	{ [[			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			local up =]], [[			if amount then Net.toast(player, amount .. " revives saved on your account.") return end -- the pack: used when you choose
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			local up =]] },
	{ "not Products.grant(player, key, info.PurchaseId) then", "not Products.grant(player, key, info.PurchaseId, AMOUNT[info.ProductId]) then" },
	{ "Players.PlayerAdded:Connect(open)\nfor _, p in Players:GetPlayers() do task.spawn(open, p) end", "local function join(p) p:GetAttributeChangedSignal(\"Pass_vip\"):Connect(function() show(p) end) open(p) end\nPlayers.PlayerAdded:Connect(join)\nfor _, p in Players:GetPlayers() do task.spawn(join, p) end\ntask.spawn(function() -- a new day while they play: VIP's refill\n	local d = today()\n	while true do task.wait(30) if d ~= today() then d = today() for p in books do show(p) end end end\nend)" } },
}

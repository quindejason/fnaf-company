return {
{ at = "RS", name = "GoldenFreddyConfig", { "C.PRICE_FALLBACK = 149", "C.PRICE_FALLBACK = 99   -- u230: was 149" } },
{ at = "RS", name = "N4Shop",
	{ 'price = 249, color = Color3.fromRGB(255, 196, 80), tag = "BEST",', 'price = 129, color = Color3.fromRGB(255, 196, 80), tag = "BEST",   -- u230: was 249; one by one 167' },
	{ '	{ key = "xmas_tree", kind = "pass",', '	{ key = "lantern", kind = "pass", name = "HAUNTED LANTERN SKIN", price = 49, color = Color3.fromRGB(255, 176, 90), tag = "NEW",   -- u230: sold alone too\n		desc = "A flickering lantern for a flashlight.", preview = "FlashlightTemplateLantern" },\n	{ key = "xmas_tree", kind = "pass",' } },
{ at = "SSS", name = "NightProducts",
	{ [[local toast = RS:WaitForChild("ScrapToast", 10) :: RemoteEvent?]], [[local toast = RS:WaitForChild("ScrapToast", 10) :: RemoteEvent?
local Bank = require(game:GetService("ServerStorage"):WaitForChild("ReviveBank")) :: any   -- u230: revives saved on the account]] },
	{ [[local function addToken(plr: Player)
]], [[-- u230: a revive that can't be used right now is saved on the buyer's account (any night, or Story) and REVIVE.EXE shows USE.
-- Only if that can't be written is it kept as this server's token, which fires by itself like before.
local function keep(plr: Player, kind: string, rid: string): boolean
	if not Bank.grant(plr.UserId, kind, 1, rid) then return false end
	if toast then toast:FireClient(plr, "Revive saved on your account. Use it any time you go down.") end
	return true
end
local function addToken(plr: Player, rid: string)
	if keep(plr, "revive", rid) then return end
]] },
	{ "local GRANT: { [number]: (Player) -> () } = {}", "local GRANT: { [number]: (Player, string) -> () } = {}" },
	{ "= function(plr)\n", "= function(plr, rid)\n", all = true },
	{ [[			addToken(plr)
		end]], [[			addToken(plr, rid)
		end]] },
	{ "else addToken(plr) end", "else addToken(plr, rid) end", all = true },
	{ "			if not (fn and fn:Invoke(plr)) then", "			if not (fn and fn:Invoke(plr)) and not keep(plr, \"golden\", rid) then" },
	{ "local handled: { [string]: boolean } = {}", [[-- u230: the Revive Pack goes straight to the account. An error here = not granted, so Roblox asks again
if (M.Products.revive_pack or 0) ~= 0 then
	GRANT[M.Products.revive_pack] = function(plr, rid)
		assert(Bank.grant(plr.UserId, "revive", M.RevivePackSize or 5, rid), "revive pack not saved")
		if toast then toast:FireClient(plr, (M.RevivePackSize or 5) .. " revives saved on your account.") end
	end
end
-- u230: using a saved one (REVIVE.EXE: USE). It leaves the account first, and goes back if the revive doesn't happen
do
	local rf = Instance.new("RemoteFunction"); rf.Name = "UseSavedRevive"; rf.Parent = RS
	local using: { [Player]: boolean } = {}
	rf.OnServerInvoke = function(plr: Player, kind: any): (boolean, string)
		if (kind ~= "revive" and kind ~= "golden") or using[plr] then return false, "" end
		if not plr:GetAttribute("Spectating") or not playing() then return false, "You can only use it while you are down." end
		if workspace:GetAttribute("Difficulty") == "nightmare" then return false, "No revives on NIGHTMARE." end
		if kind == "revive" and plr:GetAttribute("RevivedThisNight") then return false, "One Second Shift per night." end
		using[plr] = true
		local okC, ok, why = pcall(function(): (boolean, string)
			local took, giveBack = Bank.take(plr, kind)
			if not took then return false, "No saved revive left." end
			local done, reason = false, "You can't come back right now. It is still saved."
			if kind == "revive" then
				done = revive(plr)
				if done then plr:SetAttribute("RevivedThisNight", true); announce(plr.DisplayName .. " clocked in for a SECOND SHIFT!") end
			else
				local fn = game:GetService("ServerStorage"):FindFirstChild("GoldenFreddyRevive") :: BindableFunction?
				if fn then
					local okG, res, msg = pcall(function() return fn:Invoke(plr) end)
					done = okG and res == true
					if type(msg) == "string" and #msg > 6 then reason = msg end
				end
			end
			if not done then giveBack(); return false, reason end
			return true, ""
		end)
		using[plr] = nil
		if not okC then warn("[NightProducts] saved revive: ", ok); return false, "Something went wrong. Try again." end
		if not ok and toast and why ~= "" then toast:FireClient(plr, why) end
		return ok, why
	end
	Players.PlayerRemoving:Connect(function(p) using[p] = nil end)
end

local handled: { [string]: boolean } = {}]] },
	{ "pcall(grant, plr)", "pcall(grant, plr, tostring(r.PurchaseId))" } },
{ at = "SP", name = "ReviveWindow",
	{ "local function teamKey(down: number): string", [[-- u230: revives saved on your account (daily rewards, the group, VIP every day, the Revive Pack) are used before any Robux prompt
local function saved(kind: string): number return (player:GetAttribute("Saved_" .. kind) :: number?) or 0 end
local function chipText(kind: string, price: string): string return saved(kind) > 0 and ("USE (" .. saved(kind) .. ")") or price end
local asking = false
local function useOr(kind: string, buyIt: () -> ())
	if saved(kind) < 1 then buyIt(); return end
	local rf = RS:FindFirstChild("UseSavedRevive") :: RemoteFunction?
	if asking or not rf then return end
	asking = true
	task.spawn(function() pcall(function() (rf :: RemoteFunction):InvokeServer(kind) end); asking = false end)
end
local function teamKey(down: number): string]] },
	{ "if selfRow.ready then buy(M.Products.revive) end", "if selfRow.ready then useOr(\"revive\", function() buy(M.Products.revive) end) end" },
	{ "if gfRow.ready and GFC then buy(GFC.PRODUCT_ID) end", "if gfRow.ready and GFC then useOr(\"golden\", function() buy(GFC.PRODUCT_ID) end) end" },
	{ "if splashOn and selfCard.ready then buy(M.Products.revive); endSplash(true) end", "if splashOn and selfCard.ready then useOr(\"revive\", function() buy(M.Products.revive) end); endSplash(true) end" },
	{ "if splashOn and gfCard.ready and GFC then buy(GFC.PRODUCT_ID); endSplash(true) end", "if splashOn and gfCard.ready and GFC then useOr(\"golden\", function() buy(GFC.PRODUCT_ID) end); endSplash(true) end" },
	{ "paintCard(selfCard, true, priceText(M.Products.revive))", "paintCard(selfCard, true, chipText(\"revive\", priceText(M.Products.revive)))" },
	{ "paintCard(gfCard, hunt, hunt and priceText(GFC.PRODUCT_ID, GFC.PRICE_FALLBACK) or \"--\")", "paintCard(gfCard, hunt, hunt and chipText(\"golden\", priceText(GFC.PRODUCT_ID, GFC.PRICE_FALLBACK)) or \"--\")" },
	{ "paint(selfRow, true, priceText(M.Products.revive))", "paint(selfRow, true, chipText(\"revive\", priceText(M.Products.revive)))" },
	{ "paint(gfRow, hunt, hunt and priceText(GFC.PRODUCT_ID, GFC.PRICE_FALLBACK) or \"--\")", "paint(gfRow, hunt, hunt and chipText(\"golden\", priceText(GFC.PRODUCT_ID, GFC.PRICE_FALLBACK)) or \"--\")" },
	{ "\"tap a row to buy  ·  drag to look around\"", "\"tap a row  ·  drag to look around\"" } },
{ at = "SP", name = "SupplyTerminal",
	{ "Get back up. Bought while standing, it fires the next time you go down in this crew.", "Get back up. Bought while standing, it is saved on your account for when you go down." },
	{ [[string.format("BANKED: %d", (player:GetAttribute("ReviveTokens") :: number?) or 0)]], [[string.format("SAVED: %d", (player:GetAttribute("Saved_revive") :: number?) or 0)]] },
	{ [[				if player:GetAttribute("RevivedThisNight") then status.Text = "One Second Shift per night."
				else MPS:PromptProductPurchase(player, MON.Products.revive) end]], [[				MPS:PromptProductPurchase(player, MON.Products.revive)   -- u230: it is saved, so it can be bought any time]] },
	{ [[
			label = if player:GetAttribute("RevivedThisNight") then "USED TONIGHT" else nil } :: any)]], [[ } :: any)]] },
	{ [[or name == "ReviveTokens"]], [[or name == "Saved_revive"]] } },
{ at = "SSS", name = "CupcakeService",
	{ [[-- u135 (20 Dec 2026, Hannah): VIP gets ONE free cupcake use per night run, exactly like a 1,000 CR charge but never
-- saved: it is used before any paid charge, gone after one trip, and comes back at the start of the next run. Tracked by
-- UserId for the whole run, so leaving and rejoining the same server doesn't give a second one. A new run (RoundState
-- going back to "playing" after anything else, e.g. the auto-retry) gives it again. Cupcake Companion pass owners don't
-- need it (their cupcake is reusable), so VIP + pass = "pass" mode.
local vipUsed: { [number]: boolean } = {}
local function vipFree(plr: Player): boolean
	return plr:GetAttribute("Pass_vip") == true and not vipUsed[plr.UserId]
end
]], "-- (u230, 22 Dec 2026, Brady: VIP is cosmetics only: its free cupcake every run is gone. VIP gets daily revives instead, ReviveBank)\n" },
	{ "	if vipFree(plr) then return \"vip\" end\n", "" },
	{ "	plr:SetAttribute(\"CupcakeVipFree\", vipFree(plr))   -- u135\n", "" },
	{ "	plr:GetAttributeChangedSignal(\"Pass_vip\"):Connect(function() refresh(plr) end)   -- u135\n", "" },
	{ "	p:GetAttributeChangedSignal(\"Pass_vip\"):Connect(function() refresh(p) end)   -- u135\n", "" },
	{ "if (mode == \"charge\" or mode == \"vip\") and home and roundLive() then   -- u135: the VIP one is one-use too", "if mode == \"charge\" and home and roundLive() then" },
	{ "	if mode == \"vip\" then vipUsed[plr.UserId] = true end   -- u135: used up the moment it leaves the hand (no save needed)\n", "" },
	{ [[

-- u135: a new night run hands every VIP their free cupcake again (one per run, never stacked: it's a yes/no, not a count)
do
	local lastState = workspace:GetAttribute("RoundState")
	workspace:GetAttributeChangedSignal("RoundState"):Connect(function()
		local st = workspace:GetAttribute("RoundState")
		if st == "playing" and lastState ~= "playing" then
			table.clear(vipUsed)
			for _, p in ipairs(Players:GetPlayers()) do refresh(p) end
		end
		lastState = st
	end)
end]], "" } },
}

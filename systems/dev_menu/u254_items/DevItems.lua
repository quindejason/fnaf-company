--!nonstrict
-- DevItems (ServerStorage, every place). u254 (24 Dec 2026, Brady: "add to the dev menu a way to test them all"): what the dev menu's
-- "New items" buttons do. Who may press them is checked by whoever calls run() (DevTools; EndlessDev), for every press.
--   run(plr, "give:punchbox3")  exactly what buying it does here, without Robux    "be:shadow"  one right now, alive and alone too
--   "normal"  yourself again   "charge"  the remote is ready   "empty"  none of the new items left   "die"   "hunter" (ENDLESS)
-- hooks = { receipt(info), be(plr, kind), normal(plr), empty(plr), die(plr), hunter(plr) } are filled in per place.
local Http = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local K = require(RS:WaitForChild("KnockoutItems"))
local M = require(RS:WaitForChild("Monetization"))
local D = { hooks = {} }
local GIVE = {
	punchbox3 = { K.IDS.punchbox3, "3 Punch Boxes" }, shutdown = { K.IDS.shutdown, "Shutdown Remote" }, ko_kit = { K.IDS.ko_kit, "Knockout Kit" },
	monster_pack = { K.IDS.monster_pack, "Monster Pack" }, friendly = { M.Products.friendly, "Friendly Freddy" },
	glamrock = { K.IDS.glamrock, "Glamrock Freddy revive" }, shadow = { K.IDS.shadow, "Shadow Freddy revive" },
	-- the older ones, for Story and ENDLESS (the Nights and the lobby have a list of every product)
	revive = { M.Products.revive, "Second Shift" }, revive_pack = { M.Products.revive_pack, "Revive Pack" }, golden = { 3742256451, "Golden Freddy revive" },
	team2 = { M.Products.team_revive2, "Team Revive (2)" }, team3 = { M.Products.team_revive3, "Team Revive (3)" }, team = { M.Products.team_revive, "Team Revive (all)" },
	prank = { 3742291707, "Fake Jumpscare" },
}
local function try(name, ...)
	local fn = D.hooks[name]
	if not fn then return false, "not in this place" end
	local ok, good, msg = pcall(fn, ...)
	if not ok then warn("[DevItems] " .. name .. ": " .. tostring(good)) return false, "error, see the output" end
	return good, msg
end
function D.run(plr, what)
	if type(what) ~= "string" then return false, "bad item" end
	local verb, key = string.match(what, "^(%l+):?([%w_]*)$")
	if verb == "give" then
		local g = GIVE[key]
		if not g or (g[1] or 0) == 0 then return false, "no such item" end
		local res = try("receipt", { PlayerId = plr.UserId, ProductId = g[1], PurchaseId = "DEV-" .. Http:GenerateGUID(false), CurrencySpent = 0,
			CurrencyType = Enum.CurrencyType.Robux, PlaceIdWherePurchased = game.PlaceId })
		if res ~= Enum.ProductPurchaseDecision.PurchaseGranted then return false, g[2] .. " didn't work here" end
		return true, g[2] .. " added, free"
	elseif verb == "be" then
		if not K.KINDS[key] then return false, "no such animatronic" end
		local ok, msg = try("be", plr, key)
		return ok == true, ok == true and (msg or "you are " .. K.KINDS[key].name) or msg or "that didn't work"
	elseif verb == "charge" then
		workspace:SetAttribute("ShutdownReadyAt", nil)
		return true, "the remote is ready again"
	elseif verb == "normal" or verb == "empty" or verb == "die" or verb == "hunter" then
		local ok, msg = try(verb, plr)
		return ok == true, msg or (ok == true and "done" or "that didn't work")
	end
	return false, "unknown command"
end
return D

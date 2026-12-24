return {
{ at = "SSS", name = "ShopService",
	{ [[				elseif receipt.ProductId == 3742256451 then kind = "golden" end   -- GoldenFreddyConfig.PRODUCT_ID]],
	  [[				elseif receipt.ProductId == 3742256451 then kind = "golden"   -- GoldenFreddyConfig.PRODUCT_ID
				elseif receipt.ProductId == (require(RS:WaitForChild("KnockoutItems")) :: any).IDS.shutdown then kind = "shutdown" end   -- u250]] },
	{ [[if not Bank.grant(receipt.PlayerId, kind, n, tostring(receipt.PurchaseId)) then]], [[local saved = if n > 1 then Bank.grantAll(receipt.PlayerId, { revive = n, shutdown = 1 }, tostring(receipt.PurchaseId)) else Bank.grant(receipt.PlayerId, kind, n, tostring(receipt.PurchaseId))   -- u250: the Revive Pack also holds a Shutdown Remote
				if not saved then]] },
	{ [[if plr then toastRE:FireClient(plr, (n > 1 and (n .. " revives")]], [[if plr and kind == "shutdown" then toastRE:FireClient(plr, "Shutdown Remote saved. It waits in your next night.")
				elseif plr then toastRE:FireClient(plr, (n > 1 and (n .. " revives and a Shutdown Remote")]] },
},
{ at = "RS", name = "LobbyMenus.Shop",
	{ [[local GOLDEN = 3742256451
]], [[local GOLDEN = 3742256451
local K = require(RS:WaitForChild("KnockoutItems"))   -- u250
]] },
	{ [[line = "Crown, pet, beam colors and free revives daily.", tag = "BEST VALUE", art = { model = "FreddleBuddy", yaw = 20 },]], [[line = "Free revives and a Shutdown Remote, every day.", tag = "BEST VALUE", art = { models = { "FreddleBuddy", "ShutdownRemoteModel" } },]] },
	{ [[list = { "Gold crown and [VIP] chat tag", "Freddle Buddy pet", "Any flashlight beam color", "EVERY DAY: 3 revives + 1 Golden Freddy" } },]],
	  [[list = { "EVERY DAY: 3 revives + 1 Golden Freddy", "EVERY DAY: 1 Shutdown Remote", "Freddle Buddy + any beam color", "Gold crown and [VIP] chat tag" },
		daily = { "second_shift", "second_shift", "second_shift", "golden", "shutdown" } },   -- one day's gifts, bought one by one]] },
	{ [[line = "Buddy, Plush, a title and 500 CR.", art = { models = { "FreddleBuddy", "FredbearPlush" } }, parts = { "freddle_buddy", "fredbear_plush" } },]],
	  [[line = "3 revives, Golden Freddy, 2 Shutdowns, Buddy, Plush.", art = { models = { "FreddleBuddy", "ShutdownRemoteModel", "FredbearPlush" } },
		parts = { "freddle_buddy", "fredbear_plush", "second_shift", "second_shift", "second_shift", "golden", "shutdown", "shutdown" } },]] },
	{ [[name = "Revive Pack x5", color = rgb(255, 96, 84), line = "Five revives for the price of four.", parts = { "second_shift",]], [[name = "Revive Pack x5", color = rgb(255, 96, 84), line = "5 revives and a Shutdown Remote.", parts = { "shutdown", "second_shift",]] },
	{ [[list = { "5 revives, kept until you use them",]], [[list = { "5 revives, kept until you use them", "1 Shutdown Remote",]] },
	{ [[	jumpscare = { product = Prank.LOBBY,]], [[	shutdown = { product = K.IDS.shutdown, r = K.PRICE.shutdown, name = "Shutdown Remote", color = rgb(120, 220, 255), line = "Every animatronic drops for 8 seconds.", have = "Saved_shutdown", art = { model = "ShutdownRemoteModel", yaw = 200 } },   -- u250
	jumpscare = { product = Prank.LOBBY,]] },
	{ [[items = { "n4_pack", "revive_pack", "freddle_buddy", "fredbear_plush", "beam_switcher", "golden" } },]], [[items = { "n4_pack", "golden", "shutdown", "revive_pack", "freddle_buddy", "fredbear_plush" } },   -- u250: what changes a night first]] },
	{ [[id = "revives", text = "REVIVES", sprite = "heart", hero = "revive_pack", items = { "second_shift", "golden" }, free = true },]],
	  [[id = "revives", text = "SURVIVE", sprite = "heart", hero = "revive_pack", items = { "second_shift", "golden", "shutdown" }, free = true },]] },
	{ [[Look.model(cell, Look.template(name), { yaw = 30, spin = big })]], [[Look.model(cell, Look.template(name), { yaw = name == "ShutdownRemoteModel" and 200 or 30, zoom = name == "ShutdownRemoteModel" and 0.9 or nil, spin = big })]] },
	{ [[	for _, p in it.parts do sum += price(p) end
	local pc]], [[	for _, p in it.parts do if onSale(p) or STUDIO then sum += price(p) end end   -- u250: only what can really be bought alone
	local pc]] },
	{ [[Text = "Looks and revives. Nights stay free for all.", TextSize = 13, TextColor3 = E.PHOS_MID, TextWrapped = true }, f)]],
	  [[Text = (function() local s = 0; for _, p in it.daily do if onSale(p) or STUDIO then s += price(p) end end; return "One day's gifts alone: R$" .. s .. "." end)(),
				TextSize = 13, TextColor3 = E.PHOS_MID, TextWrapped = true }, f)]] },
},
{ at = "RS", name = "LobbyRework.Config",
	{ [[line = "Crown, beams, Buddy, daily revives" },]], [[line = "Daily revives, Shutdown Remote, crown" },]] },
	{ [[glyph = "star", line = "Buddy, Plush, a title, 500 CR" },]], [[glyph = "star", line = "Golden Freddy, 3 revives, Buddy, Plush" },]] },
	{ [[line = "5 saved revives, any mode" },]], [[line = "5 revives, Shutdown Remote" },]] },
	{ [[line = "5 revives, kept",]], [[line = "5 revives + a remote",]] },
	{ [[name = "Night 4 Pack", line = "Buddy, Plush, 500 CR",]], [[name = "Night 4 Pack", line = "Golden Freddy + more",]] },
},
}

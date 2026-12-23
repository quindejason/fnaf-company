return {
{ at = "RS", name = "GoldenFreddyConfig", optional = true, { "C.PRICE_FALLBACK = 149", "C.PRICE_FALLBACK = 99   -- u230: was 149" } },
{ at = "RS", name = "N4Shop",
	{ 'price = 249, color = Color3.fromRGB(255, 196, 80), tag = "BEST",', 'price = 129, color = Color3.fromRGB(255, 196, 80), tag = "BEST",   -- u230: was 249; one by one 167' },
	{ '	{ key = "xmas_tree", kind = "pass",', '	{ key = "lantern", kind = "pass", name = "HAUNTED LANTERN SKIN", price = 49, color = Color3.fromRGB(255, 176, 90), tag = "NEW",   -- u230: sold alone too\n		desc = "A flickering lantern for a flashlight.", preview = "FlashlightTemplateLantern" },\n	{ key = "xmas_tree", kind = "pass",' } },
{ at = "RS", name = "PlaceConfig",
	{ 'credits = 1100, robux = 99, name = "PAYCHECK", tag = "+10% BONUS"', 'credits = 1100, robux = 79, name = "PAYCHECK", tag = "+35% BONUS"' },
	{ 'credits = 3600, robux = 299, name = "OVERTIME", tag = "+20% BONUS"', 'credits = 3600, robux = 179, name = "OVERTIME", tag = "+94% BONUS"' } },
{ at = "RS", name = "RewardsConfig",
	{ "-- SKIPS (developer products).", [[-- u230 (22 Dec 2026, Brady): on top of the credits each day also gives a saved revive: days 3 and 7 a Golden Freddy one, every
-- other day a normal one (ReviveBank: used in any Night or in Story, kept until used).
R.DAILY_REVIVE = { "revive", "revive", "golden", "revive", "revive", "revive", "golden" }
R.GROUP_REVIVES = 3   -- once, for being in the group; members who joined before this get them too

-- SKIPS (developer products).]] } },
{ at = "RS", name = "ShopCatalog",
	{ "C.ROLE_REROLL_ROBUX = 199", "C.ROLE_REROLL_ROBUX = 19" },
	{ 'C.KINDS = { "roles", "costumes", "emotes" }\nC.ByKind = { roles = C.Roles, costumes = C.Costumes, emotes = C.Emotes }', [[-- u230 (22 Dec 2026, Brady: more cosmetics for credits): GEAR = flashlight skins, shoulder plushies and auras. The list is
-- ReplicatedStorage.GearCatalog; GearService wears them, in the lobby, the Nights and Story.
C.Gear = (require(script.Parent:WaitForChild("GearCatalog")) :: any).Items :: { Item }
C.KINDS = { "roles", "costumes", "emotes", "gear" }
C.ByKind = { roles = C.Roles, costumes = C.Costumes, emotes = C.Emotes, gear = C.Gear }]] } },
{ at = "SSS", name = "StoreService",
	{ "type Data = { roles: { string }, costumes: { string }, emotes: { string },", "type Data = { roles: { string }, costumes: { string }, emotes: { string }, gear: { string }," },
	{ "local d: Data = { roles = {}, costumes = {}, emotes = {},", "local d: Data = { roles = {}, costumes = {}, emotes = {}, gear = {}," },
	{ "			settleCostume(plr)\n		end\n	else\n		return false, \"Unknown item.\"", [[			settleCostume(plr)
		end
	elseif kind == "gear" then   -- u230: GearService wears and saves it (StoreOwned was published by the purchase just before)
		local it = Cat.Find("gear", id or "") :: any
		if not it or not owns(plr, kind, id) then return false, "You don't own that yet." end
		local wear = SS:FindFirstChild("GearEquip") :: BindableFunction?
		if not wear then return false, "Try again in a moment." end
		return wear:Invoke(plr, it.slot, id)
	else
		return false, "Unknown item."]] } },
{ at = "SSS", name = "ShopService",
	{ "		return Enum.ProductPurchaseDecision.NotProcessedYet\n	end\n	if not grant(receipt.PlayerId", [[		-- u230 (22 Dec 2026, Brady): revives bought in the lobby are saved on the account, for any Night or Story (ReviveBank)
		do
			local okM, Mon = pcall(function() return require(RS:WaitForChild("Monetization")) :: any end)
			local kind, n = nil :: string?, 1
			if okM then
				if receipt.ProductId == Mon.Products.revive then kind = "revive"
				elseif receipt.ProductId == Mon.Products.revive_pack then kind, n = "revive", Mon.RevivePackSize or 5
				elseif receipt.ProductId == 3742256451 then kind = "golden" end   -- GoldenFreddyConfig.PRODUCT_ID
			end
			if kind then
				local Bank = require(game:GetService("ServerStorage"):WaitForChild("ReviveBank")) :: any
				if not Bank.grant(receipt.PlayerId, kind, n, tostring(receipt.PurchaseId)) then return Enum.ProductPurchaseDecision.NotProcessedYet end
				local plr = Players:GetPlayerByUserId(receipt.PlayerId)
				if plr then toastRE:FireClient(plr, (n > 1 and (n .. " revives") or kind == "golden" and "Golden Freddy revive" or "Revive") .. " saved on your account. Use it when you go down.") end
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end
		end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if not grant(receipt.PlayerId]] },
	{ "local DAILY = require(RS:WaitForChild(\"RewardsConfig\")).DAILY\n", "local DAILY = require(RS:WaitForChild(\"RewardsConfig\")).DAILY\nlocal DAILY_REVIVE = (require(RS:WaitForChild(\"RewardsConfig\")) :: any).DAILY_REVIVE   -- u230\n" },
	{ "	-- quiet: claimed from REWARDS.EXE, which", [[	-- u230: the day's revive, on the account (one receipt per day, so a retry can't pay twice)
	local kind = DAILY_REVIVE[day]
	local revText = kind == "golden" and "1 Golden Freddy revive" or "1 revive"
	local Bank = require(game:GetService("ServerStorage"):WaitForChild("ReviveBank")) :: any
	if not Bank.grant(plr.UserId, kind, 1, "daily-rev-" .. today .. (isStudio and os.clock() or "")) then revText = "revive not saved, tell a dev" end
	-- quiet: claimed from REWARDS.EXE, which]] },
	{ [[return true, string.format("+%d CR%s", reward, titleName and ("  +  " .. titleName .. " title") or "")]], [[return true, string.format("+%d CR  +  %s%s", reward, revText, titleName and ("  +  " .. titleName .. " title") or "")]] } },
{ at = "SSS", name = "RewardsService",
	{ "--   GROUP     +GROUP_JOIN CR once for being in the group;", "--   GROUP     +GROUP_JOIN CR and GROUP_REVIVES saved revives once for being in the group (u230: `groupRev`, so members from before get the revives);" },
	{ "tickets: number, group: boolean, rc: { string } }", "tickets: number, group: boolean, groupRev: boolean, rc: { string } }" },
	{ "group = d.group == true, rc =", "group = d.group == true, groupRev = d.groupRev == true, rc =" },
	{ "skip = r.skip, group = r.group }", "skip = r.skip, group = r.group, groupRev = r.groupRev }" },
	{ "	if r and r.group then return false, \"Group bonus already claimed.", "	if r and r.group and r.groupRev then return false, \"Group bonus already claimed." },
	{ [[	local ok, why = mutate(plr, function(rr)
		if rr.group then return false, "Group bonus already claimed." end
		rr.group = true; return true
	end)
	if not ok then return false, why or "Couldn't claim that." end
	local okG, res = pcall(function() return creditGrant:Invoke(plr.UserId, "group-join", RC.GROUP_JOIN) end)
	if not (okG and res == true) then
		mutate(plr, function(rr) rr.group = false; return true end)
		return false, "Couldn't reach payroll. Try again in a moment."
	end
	return true, string.format("+%d CR. Thanks for joining! +%d CR every shift from now on.", RC.GROUP_JOIN, RC.GROUP_SHIFT)]], [[	local payCr, payRev = false, false
	local ok, why = mutate(plr, function(rr)
		if rr.group and rr.groupRev then return false, "Group bonus already claimed." end
		payCr, payRev = not rr.group, not rr.groupRev
		rr.group = true; rr.groupRev = true; return true
	end)
	if not ok then return false, why or "Couldn't claim that." end
	local okG, res = true, true
	if payCr then okG, res = pcall(function() return creditGrant:Invoke(plr.UserId, "group-join", RC.GROUP_JOIN) end) end
	local crOk = okG and res == true
	local revOk = not payRev or (require(SS:WaitForChild("ReviveBank")) :: any).grant(plr.UserId, "revive", RC.GROUP_REVIVES, "group-join" .. (isStudio and os.clock() or ""))
	if not (crOk and revOk) then
		mutate(plr, function(rr) if payCr and not crOk then rr.group = false end; if payRev and not revOk then rr.groupRev = false end; return true end)
		return false, "Couldn't reach payroll. Try again in a moment."
	end
	return true, string.format("%s%d revives. Thanks for joining! +%d CR every shift.", payCr and ("+" .. RC.GROUP_JOIN .. " CR and ") or "+", RC.GROUP_REVIVES, RC.GROUP_SHIFT)]] },
	{ "elseif cmd == \"group\" then r.group = false;", "elseif cmd == \"group\" then r.group = false; r.groupRev = false;" } },
{ at = "SP", name = "LobbyComputer",
	{ "Crown + [VIP] tag, Flashlight Color Switcher, Freddle Buddy, Xmas Tree skin and a free Chica's Cupcake every night.", "Crown + [VIP] tag, any beam color, Freddle Buddy, Xmas Tree and Haunted Lantern skins. Every day: 3 revives and 1 Golden Freddy revive." },
	{ [[				Text = "R$ " .. ((N4.ByKey.fredbear_plush and N4.ByKey.fredbear_plush.price or 39) + (N4.ByKey.freddle_buddy and N4.ByKey.freddle_buddy.price or 79))
					.. " of items bought alone, plus the pack-only lantern, a title and 500 CR. Optional: every night is free to play.",]], [[				Text = "R$ " .. (N4.ByKey.fredbear_plush.price + N4.ByKey.freddle_buddy.price + N4.ByKey.lantern.price)
					.. " if you buy the three alone. The title and 500 CR come on top. Optional: every night is free to play.",]] },
	{ [[	header("-- OUTFITTERS --")
]], [[	-- u230: revives can be bought ahead here; they are saved on the account (ReviveBank)
	header("-- REVIVES: SAVED UNTIL YOU NEED THEM --")
	productRow(M.Products.revive, 25, "SECOND SHIFT", "Get back up where the night needs you. Any Night or Story.", "heart")
	productRow(M.Products.revive_pack, 99, "REVIVE PACK x5", "Five Second Shifts for less than one by one.", "heart")
	productRow(3742256451, 99, "GOLDEN FREDDY REVIVE", "Come back as Golden Freddy and hunt the survivors.", "heart")
	header("-- OUTFITTERS --")
	rPrices.uniform_set = rPrices.uniform_set or 119
	passRow("uniform_set", "UNIFORM SET", "All three uniforms for less than one by one.", "pack")
]] },
	{ [[infoRow("SECOND SHIFT / TEAM REVIVE", "Get back up when you go down.",]], [[infoRow("TEAM REVIVE", "Bring the whole crew back at once.",]] },
	-- STYLE.EXE
	{ [[{ "emotes", "EMOTES" }, { "titles", "TITLES" } }
local cosSel]], [[{ "emotes", "EMOTES" }, { "titles", "TITLES" }, { "gear", "PALS+AURAS" } }
local cosSel]] },
	{ [[Position = UDim2.fromOffset((i - 1) * 113, 0), Size = UDim2.fromOffset(108, 26), Text = t[2], TextSize = 12, ZIndex = 34 }, cosTabRow)]], [[Position = UDim2.fromOffset((i - 1) * 97, 0), Size = UDim2.fromOffset(93, 26), Text = t[2], TextSize = 11, ZIndex = 34 }, cosTabRow)]] },
	{ [[equip = function() equipRE:FireServer("flash", e.k) end, shop = toShop })]], [[equip = function() equipRE:FireServer("flash", e.k) end, shop = (s.pass or ""):sub(1, 5) == "gear_" and toOutfitters("gear") or toShop })]] },
	{ [[	elseif tab == "titles" then
		local cur = player:GetAttribute("Title")]], [[	elseif tab == "gear" then   -- u230: shoulder plushies and auras (GearCatalog); clicking the one you wear takes it off
		local GC2 = require(RS:WaitForChild("GearCatalog")) :: any
		for _, it in ipairs(GC2.Items) do
			if it.slot ~= "flash" then
				local on = player:GetAttribute(GC2.ATTR[it.slot]) == it.id
				table.insert(out, { id = it.id, name = string.upper(it.name), color = it.color, owned = M.owns(player, "gear_" .. it.id), on = on, model = it.template,
					equip = function() task.spawn(function() pcall(function() (RS:WaitForChild("GearAction") :: RemoteFunction):InvokeServer(it.slot, not on and it.id or nil) end) end) end, shop = toOutfitters("gear") })
			end
		end
	elseif tab == "titles" then
		local cur = player:GetAttribute("Title")]] },
	{ [[	local src = e.model and RS:FindFirstChild(e.model)
]], [[	local pals = RS:FindFirstChild("GearPals")
	local src = e.model and (RS:FindFirstChild(e.model) or pals and pals:FindFirstChild(e.model))
]] },
	{ [[local m = src:Clone(); m:PivotTo(CFrame.Angles(0, math.rad(90), 0)); m.Parent = vf]], [[local m = src:Clone(); m:PivotTo(CFrame.Angles(0, math.rad(src.Parent == pals and 200 or 90), 0)); m.Parent = vf]] },
	{ "if e.on and cosSel ~= \"titles\" then return end", "if e.on and cosSel ~= \"titles\" and cosSel ~= \"gear\" then return end" },
	{ "Title = true, StoreOwned = true, TitlesOwned = true }", "Title = true, StoreOwned = true, TitlesOwned = true, Pal = true, Aura = true }" },
	-- REWARDS.EXE: the day's revive under the credits, and the group's revives
	{ "type DayTile = { box: Frame, stroke: UIStroke, icon: Frame, day: TextLabel, amt: TextLabel, tag: TextLabel, dim: Frame }", "type DayTile = { box: Frame, stroke: UIStroke, icon: Frame, day: TextLabel, amt: TextLabel, rev: TextLabel, tag: TextLabel, dim: Frame }" },
	{ [[amt = text({ Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 0, 24), Text = "", FontFace = MONO, TextSize = 19, TextXAlignment = CENTER, ZIndex = 35 }, box),
]], [[amt = text({ Position = UDim2.fromOffset(0, 64), Size = UDim2.new(1, 0, 0, 22), Text = "", FontFace = MONO, TextSize = 18, TextXAlignment = CENTER, ZIndex = 35 }, box),
		rev = text({ Position = UDim2.fromOffset(0, 86), Size = UDim2.new(1, 0, 0, 18), Text = (RC :: any).DAILY_REVIVE[i] == "golden" and "+1 GOLDEN" or "+1 REVIVE", FontFace = MONO, TextSize = 14,
			TextColor3 = (RC :: any).DAILY_REVIVE[i] == "golden" and GOLD_HI or Color3.fromRGB(255, 118, 96), TextXAlignment = CENTER, ZIndex = 35 }, box),
]] },
	{ [[tag = text({ Position = UDim2.fromOffset(0, 102),]], [[tag = text({ Position = UDim2.fromOffset(0, 108),]] },
	{ [[		t.amt.Text = "+" .. tbl[i]
]], [[		t.amt.Text = "+" .. tbl[i] .. " CR"
]] },
	{ [[(done and "CLAIMED" or (i == #tbl and "+ TITLE" or "CR"))]], [[(done and "CLAIMED" or (i == #tbl and "+ TITLE" or ""))]] },
	{ [[claimBtn.Text = string.format("[ CLAIM DAY %d: +%d CR ]", nextDay, tbl[nextDay])]], [[claimBtn.Text = string.format("[ CLAIM DAY %d ]", nextDay)]] },
	{ [["Paid for today. Day %d (+%d CR) opens in %s.", nextDay, tbl[nextDay], hm(untilReset()))]], [["Paid for today. Day %d (+%d CR and a %srevive) opens in %s.", nextDay, tbl[nextDay], (RC :: any).DAILY_REVIVE[nextDay] == "golden" and "Golden Freddy " or "", hm(untilReset()))]] },
	{ [[\n> Credits land at the start of your next shift.]], [[\n> Credits land at the start of your next shift. Revives stay on your account until you use them, in any Night or Story.]] },
	{ "	local got = d ~= nil and d.group == true\n", "	local got = d ~= nil and d.group == true and d.groupRev == true\n	local revOnly = d ~= nil and d.group == true and not got   -- u230: joined before the revives were added\n" },
	{ [[string.format("[ +%d CR ]", RC.GROUP_JOIN)]], [["[ CLAIM ]"]] },
	{ [[or string.format("Join the official group: +%d CR once, then +%d CR every shift you clock in for.", RC.GROUP_JOIN, RC.GROUP_SHIFT)]], [[or revOnly and string.format("New for members: %d free revives, saved on your account. Press CLAIM.", RC.GROUP_REVIVES)
		or string.format("Join the official group: +%d CR and %d free revives once, then +%d CR every shift you clock in for.", RC.GROUP_JOIN, RC.GROUP_REVIVES, RC.GROUP_SHIFT)]] } },
{ at = "RS", name = "LobbyRework.Config",
	{ [[line = "Crown, any beam colour, Buddy, free cupcake" },]], [[line = "Crown, beams, Buddy, 2 skins, daily revives" },]] },
	{ [[robux = 99,  kind = "product", id = 0, modes = ALL, glyph = "heart", line = "5 saved revives, any mode" },]], [[robux = 99,  kind = "product", id = 3750355755, modes = ALL, glyph = "heart", line = "5 saved revives, any mode" },
	second_shift   = { name = "Second Shift",   robux = 25,  kind = "product", id = 3738315005, modes = ALL, glyph = "heart", line = "Get back up. Saved until used" },
	golden_revive  = { name = "Golden Freddy",  robux = 99,  kind = "product", id = 3742256451, modes = ALL, glyph = "golden", line = "Come back as him. Hunt them" },]] },
	{ [[robux = 99,  kind = "pass", id = 0, modes = ALL, glyph = "hanger", line = "Guard + Technician + Manager" },]], [[robux = 119, kind = "pass", key = "uniform_set", modes = ALL, glyph = "hanger", line = "Guard + Technician + Manager" },
	uni_guard      = { name = "Night Guard",    robux = 59,  kind = "pass", key = "uni_guard", modes = ALL, glyph = "hanger", line = "Cap, badge, blue shirt" },
	uni_tech       = { name = "Technician",     robux = 59,  kind = "pass", key = "uni_tech", modes = ALL, glyph = "hanger", line = "Hard hat and vest" },
	uni_manager    = { name = "Manager",        robux = 59,  kind = "pass", key = "uni_manager", modes = ALL, glyph = "hanger", line = "Suit, shades, gold watch" },
	lantern        = { name = "Haunted Lantern", robux = 49, kind = "pass", key = "lantern", modes = ALL, glyph = "bulb", line = "Flickering lantern skin" },]] },
	{ [[robux = 249, kind = "pass", key = "n4_pack"]], [[robux = 129, kind = "pass", key = "n4_pack"]] },
	{ [["beam_switcher", "xmas_tree" } },
	{ id = "cosmetics", glyph = "hanger", items = { "uniform_set",]], [["beam_switcher", "xmas_tree", "lantern" } },
	{ id = "cosmetics", glyph = "hanger", items = { "uniform_set", "uni_guard", "uni_tech", "uni_manager",]] },
	{ [[items = { "revive_pack" } },]], [[items = { "revive_pack", "second_shift", "golden_revive" } },]] },
	{ [["beam_switcher", "xmas_tree", "n4_pack", "story_beam" } },]], [["beam_switcher", "xmas_tree", "lantern", "n4_pack", "story_beam" } },]] },
	{ [[robux = 149, products = { 3742256451 } },]], [[robux = 99, products = { 3742256451 } },]] },
	{ [[line = "Crown, Buddy and more", robux = 199]], [[line = "Looks and daily revives", robux = 199]] },
	{ [[robux = 249, shop = "n4_pack" },]], [[robux = 129, shop = "n4_pack" },]] } },
{ at = "RS", name = "LobbyRework.Client",
	{ [["beam_switcher", "xmas_tree" }) do
	player:GetAttributeChangedSignal("Pass_"]], [["beam_switcher", "xmas_tree", "lantern", "uniform_set", "uni_guard", "uni_tech", "uni_manager" }) do
	player:GetAttributeChangedSignal("Pass_"]] } },
{ at = "SP", name = "StoreClient",
	{ [[{ "titles", "TITLES", PHOS } }]], [[{ "titles", "TITLES", PHOS }, { "gear", "GEAR", PHOS } }]] },
	{ [[for i, t in ipairs(TABS) do put(tabBtns[t[1] ], x + (i - 1) * (w + 6), y, w, 44) end]], [[for i, t in ipairs(TABS) do put(tabBtns[t[1] ], x + (i - 1) * (w + 6), y, w, 44); faces[tabBtns[t[1] ] ].label.TextSize = w < 100 and 8 or 12 end]] },
	{ "placeTabs(336, 24, 230)", "placeTabs(336, 24, 171)" }, { "placeTabs(190, 0, 128)", "placeTabs(190, 0, 95)" }, { "placeTabs(0, 216, 110)", "placeTabs(0, 216, 81)" },
	{ "local set = { roles = {}, costumes = {}, emotes = {} }", "local set = { roles = {}, costumes = {}, emotes = {}, gear = {} }" },
	{ [[	return player:GetAttribute("Emote") == e.item.id
end]], [[	if e.kind == "gear" then return player:GetAttribute(GearCat.ATTR[e.item.slot]) == e.item.id end
	return player:GetAttribute("Emote") == e.item.id
end]] },
	{ [[local TC = require(RS:WaitForChild("TitleCatalog"))]], [[local TC = require(RS:WaitForChild("TitleCatalog"))
local GearCat = require(RS:WaitForChild("GearCatalog"))   -- u230: credit flashlights, shoulder plushies, auras]] },
	{ [[	-- the selected emote (EmoteLib), or Roblox's default idle]], [[	-- u230: gear on the copy. An aura is drawn over the bay (particles don't show in a ViewportFrame)
	bayAura = e and e.kind == "gear" and e.item.slot == "aura" and e.item or nil
	if e and e.kind == "gear" and e.item.slot == "pal" then GearCat.putPal(dummy, e.item.id)
	elseif e and e.kind == "gear" and e.item.slot == "flash" then
		local tpl, hand = RS:FindFirstChild(e.item.template), dummy:FindFirstChild("RightHand") or dummy:FindFirstChild("Right Arm")
		if tpl and hand then
			local m = tpl:Clone(); m:ScaleTo(1.3)
			m:PivotTo(hand.CFrame * CFrame.new(0, -hand.Size.Y / 2 + 0.12, -0.15))
			for _, p in ipairs(m:GetDescendants()) do
				if p:IsA("BasePart") then local w = Instance.new("WeldConstraint"); w.Part0 = hand; w.Part1 = p; w.Parent = p; p.Anchored = false; p.Massless = true end
			end
			m.Parent = dummy
		end
	end
	-- the selected emote (EmoteLib), or Roblox's default idle]] },
	{ [[local dummyTrack = nil
]], [[local dummyTrack = nil
local bayAura = nil
do   -- the aura in the bay: a few drifting pictures of its own particle, low around the feet
	local bits = {}
	for i = 1, 22 do bits[i] = new("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = i % 2 == 0 and 7 or 5 }, bay) end
	local rng, born = Random.new(), {}
	RunService.RenderStepped:Connect(function()
		if not gui.Enabled then return end
		local now = os.clock()
		for i, b in ipairs(bits) do
			local n = bayAura and #bayAura.fx or 0
			local on = n > 0 and i <= (n > 1 and 22 or bayAura.fx[1].Rate + 6)
			b.Visible = on
			if on then
				local fx = bayAura.fx[(i - 1) % n + 1]
				local q = born[i]
				if not q or q.a ~= bayAura or now - q.t > q.life then
					q = { a = bayAura, t = now - (q and q.a == bayAura and 0 or rng:NextNumber(0, 1)), life = rng:NextNumber(fx.Lifetime.Min, fx.Lifetime.Max), x = rng:NextNumber(-0.27, 0.27), v = rng:NextNumber(fx.Speed.Min, fx.Speed.Max), r = rng:NextNumber(0, 360) }
					born[i] = q
					b.Image = fx.Texture
					b.ImageRectSize = fx.sheet and Vector2.new(64, 64) or Vector2.zero
				end
				local k = math.clamp((now - q.t) / q.life, 0, 1)
				if fx.sheet then local f = math.floor((now * 16 + i * 5) % 16); b.ImageRectOffset = Vector2.new(f % 4 * 64, f // 4 * 64) end
				local s = 0
				for j = 1, #fx.Size.Keypoints - 1 do
					local a, z = fx.Size.Keypoints[j], fx.Size.Keypoints[j + 1]
					if k >= a.Time and k <= z.Time then s = a.Value + (z.Value - a.Value) * (k - a.Time) / math.max(1e-3, z.Time - a.Time) end
				end
				local px = bay.AbsoluteSize.Y / 8 / (app.scale.Scale)   -- about one stud
				b.Size = UDim2.fromOffset(s * px, s * px)
				local rise = q.v * (now - q.t) + (fx.Acceleration and fx.Acceleration.Y or 0) * (now - q.t) ^ 2 / 2
				b.Position = UDim2.new(0.5 + q.x, 0, 0.8, -rise * px + math.abs(q.x) * -20)
				b.Rotation = fx.Rotation and q.r + (now - q.t) * 60 or 0
				b.ImageColor3 = fx.Color.Keypoints[1].Value:Lerp(fx.Color.Keypoints[#fx.Color.Keypoints].Value, k)
				b.ImageTransparency = fx.LightEmission == 0 and 0.5 + 0.5 * math.abs(2 * k - 1) or math.max(0, k * 2 - 1)
			end
		end
	end)
end
]] },
	{ [[	if e.kind == "roles" then
		local b = new("Frame",]], [[	if e.kind == "gear" then
		if it.icon then new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(66, 66), BackgroundTransparency = 1, Image = it.icon, ZIndex = 9 }, holder); return end
		local pals = RS:FindFirstChild("GearPals")
		local tpl = it.template and (RS:FindFirstChild(it.template) or pals and pals:FindFirstChild(it.template))
		if tpl then
			local v = new("ViewportFrame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(140, 72), BackgroundTransparency = 1, Ambient = Color3.fromRGB(150, 156, 166),
				LightColor = Color3.fromRGB(255, 246, 230), LightDirection = Vector3.new(-0.5, -0.8, 0.9), ZIndex = 9 }, holder)
			local m = tpl:Clone(); m:PivotTo(CFrame.Angles(0, math.rad(it.slot == "pal" and 14 or 58), 0)); m.Parent = v
			local cf, size = m:GetBoundingBox()
			local r = math.max(size.X, size.Y, size.Z)
			v.CurrentCamera = new("Camera", { FieldOfView = 24, CFrame = CFrame.lookAt(cf.Position + Vector3.new(0, r * 0.5, -r * 2.75), cf.Position) }, v)
			return
		end
		-- an aura: a loose cluster of its particle
		local spots = { { 0, 0, 1 }, { -26, 10, 0.7 }, { 24, 12, 0.75 }, { -12, -20, 0.6 }, { 16, -18, 0.55 }, { -38, -10, 0.45 }, { 38, -8, 0.5 } }
		for i, s in ipairs(spots) do
			local fx = it.fx[(i - 1) % #it.fx + 1]
			local img = new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, s[1], 0.5, s[2]), Size = UDim2.fromOffset(30 * s[3], 30 * s[3]), BackgroundTransparency = 1, Image = fx.Texture,
				ImageColor3 = fx.Color.Keypoints[1].Value, Rotation = fx.Rotation and i * 50 or 0, ZIndex = 9 }, holder)
			if fx.sheet then img.ImageRectSize = Vector2.new(64, 64); img.ImageRectOffset = Vector2.new(i % 4 * 64, 64) end
			if fx.LightEmission == 0 then img.Size = UDim2.fromOffset(74 * s[3], 74 * s[3]); img.ImageTransparency = 0.35 end
		end
		return
	end
	if e.kind == "roles" then
		local b = new("Frame",]] },
	{ [[	else
		local c = it.costume and Cat.Find("costumes", it.costume)]], [[	elseif e.kind == "gear" then
		dPerk.Text = GearCat.SLOT_NAME[it.slot] .. ". Looks only. Stays on in the lobby, every Night and Story."
	else
		local c = it.costume and Cat.Find("costumes", it.costume)]] },
	{ [[	elseif e.kind == "titles" then
		ask("equip", "titles", it.id)]], [[	elseif e.kind == "gear" then
		local on = isOn(e)
		local ok, _, msg = pcall(function() return RS:WaitForChild("GearAction"):InvokeServer(it.slot, not on and it.id or nil) end)
		say(ok and tostring(msg or "") or "Try again.", 3)
		task.delay(0.2, paint)
	elseif e.kind == "titles" then
		ask("equip", "titles", it.id)]] },
	{ [[i.KeyCode == Enum.KeyCode.Three and not backMode then setTab("titles") end]], [[i.KeyCode == Enum.KeyCode.Three and not backMode then setTab("titles")
		elseif not gp and i.KeyCode == Enum.KeyCode.Four and not backMode then setTab("gear") end]] },
	{ "	tabBtns.titles.Visible = not backMode\n", "	tabBtns.titles.Visible = not backMode\n	tabBtns.gear.Visible = not backMode\n" },
	{ [["Title", "TitlesOwned" }) do
	player:GetAttributeChangedSignal(a)]], [["Title", "TitlesOwned", "Pal", "Aura", "FlashSkin" }) do
	player:GetAttributeChangedSignal(a)]] } },
}

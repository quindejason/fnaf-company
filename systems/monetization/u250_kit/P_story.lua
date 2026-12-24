-- P_story (u250): Story. The Golden Freddy parts are the Nights' own patches (P_night_server, P_night_gfclient) with Story's lines swapped in.
local kit = script.Parent
local function entry(list, name) for _, e in ipairs(list) do if e.name == name then return table.clone(e) end end error(name) end
local NS, NG, NU = require(kit.P_night_server), require(kit.P_night_gfclient), require(kit.P_night_ui)

-- the server module: StoryServer.GoldenFreddy
local gf = entry(NS, "GoldenFreddyService")
gf.at, gf.name = "SS", "StoryServer.GoldenFreddy"
gf[1] = { "local Net = require(script.Parent.Net)\n", (gf[1][2]:gsub("^[^\n]*\n", "local Net = require(script.Parent.Net)\n", 1):gsub("GoldenFreddyService, `kind`", "GoldenFreddy, `kind`")) .. "\n" }
gf[5] = { '	plr:SetAttribute("GoldenFreddy", nil)\n	if g.char.Parent then g.char:Destroy() end', '	plr:SetAttribute("GoldenFreddy", nil)\n	plr:SetAttribute("GF_Kind", nil)\n	if g.char.Parent then g.char:Destroy() end' }
gf[11] = { "local function start(plr: Player): (boolean, string?)", (gf[11][2]:gsub("dev: boolean%?, ", "", 1)) }
gf[17] = { '	plr:SetAttribute("GoldenFreddy", true)     -- before the swap', (gf[17][2]:gsub("	if kind == \"golden\" then plr:SetAttribute%(\"GoldenFreddyTokens\", nil%) end\n", "")) .. "     -- before the swap" }
gf[18] = { '	announce(plr.DisplayName .. " has come back as GOLDEN FREDDY...")', [[	announce(plr.DisplayName .. (if kind == "glamrock" then " is back as GLAMROCK FREDDY. He's on your side!" else " has come back as " .. info.title .. "..."))]] }
gf[19] = { "function GF.start(plr: Player): (boolean, string?)\n	local okCall, started, why = pcall(start, plr)", "function GF.start(plr: Player, kind: string?): (boolean, string?)\n	if kind == \"glamrock\" and workspace:GetAttribute(\"NoKnockout\") then return false, \"Nobody here he could punch out. He is saved.\" end\n	local okCall, started, why = pcall(start, plr, kind)" }
table.remove(gf, 22)   -- (Story has no KilledBy)
table.insert(gf, { "	for _, g in pairs(active) do\n		table.insert(out, { model = g.char, ai = {", '	for _, g in pairs(active) do\n		if g.kind == "glamrock" then continue end   -- u250: he is on the crew\'s side\n		table.insert(out, { model = g.char, ai = {' })

-- his player's screen
local gc = entry(NG, "GoldenFreddyClient")
gc[13] = { '	bigTitle.Text = "GOLDEN FREDDY"; bigSub.Text = "You came back wrong. Hunt your crew."',
	(gc[13][2]:gsub("bigSub%.Text = info%.sub", 'bigSub.Text = kindOf(char) == "golden" and "You came back wrong. Hunt your crew." or info.sub')) }
for i, e in ipairs(gc) do
	local s = e[2]
	s = s:gsub("Tasers, grenades and shovels stun you: you drop them%.", "Tasers and flares stun you: you drop them.")
	s = s:gsub("You can't carry scrap%. Keep the crew safe%.", "You can't pick things up. Keep the crew safe.")
	s = s:gsub("		for _, m in ipairs%(workspace:GetChildren%(%)%) do if m:IsA%(\"Model\"%) and m:GetAttribute%(\"RootX\"%) then table.insert%(ignoreList, m%) end end",
		function(l) return l .. "\n		local loc = workspace:FindFirstChild(\"Location\")   -- Story: they live in the location\n		for _, m in ipairs(loc and loc:GetChildren() or {}) do if m:IsA(\"Model\") and m:GetAttribute(\"RootX\") then table.insert(ignoreList, m) end end" end)
	gc[i] = { e[1], s, e[3] }
end

return { gf, gc, entry(NG, "FriendlyFreddyClient"), entry(NU, "HeldItemsWorld"),

{ at = "SS", name = "StoryServer.StoryProducts",
	{ [[local KEYS = { "revive", "team_revive2", "team_revive3", "team_revive", "golden", "prank" }]], [[-- u250: Shadow and Glamrock Freddy (used like golden), Punch Boxes and Shutdown Remotes (KnockoutGear takes them: Products.take)
local KO = require(ReplicatedStorage:WaitForChild("KnockoutItems"))
local KEYS = { "revive", "team_revive2", "team_revive3", "team_revive", "golden", "shadow", "glamrock", "punchbox", "shutdown", "prank" }]] },
	{ "local id = k == \"golden\" and Golden.PRODUCT_ID or k == \"prank\" and PRANK_ID or Monetization.Products[k]", "local id = k == \"golden\" and Golden.PRODUCT_ID or k == \"prank\" and PRANK_ID or (k == \"shadow\" or k == \"glamrock\") and KO.IDS[k] or Monetization.Products[k]" },
	{ [[local AMOUNT = {}
if (Monetization.Products.revive_pack or 0) ~= 0 then live[Monetization.Products.revive_pack] = "revive" AMOUNT[Monetization.Products.revive_pack] = Monetization.RevivePackSize or 5 end
local VIP = { revive = 3, golden = 1 }]], [=[-- u250: what goes on the account in one go, never used by itself: { items, what to say }. The same things as in the Nights (NightProducts)
local PACK = {}
if (Monetization.Products.revive_pack or 0) ~= 0 then
	local five = Monetization.RevivePackSize or 5
	PACK[Monetization.Products.revive_pack] = { { revive = five, shutdown = 1 }, five .. " revives and a Shutdown Remote saved on your account." }
end
for key, say in { punchbox = "Punch Box added. Hold it and use it to set it down.", punchbox3 = "3 Punch Boxes added.", shutdown = "Shutdown Remote added.",
	ko_kit = "Knockout Kit added.", monster_pack = "Monster Pack saved. Use one any time you go down." } do
	if (KO.IDS[key] or 0) ~= 0 then PACK[KO.IDS[key]] = { KO.GRANTS[key], say } end
end
local VIP = { revive = 3, golden = 1, shutdown = 1 }]=] },
	{ [[-- kind = "revive", "team" or "golden". Returns]], [[-- kind = "revive", "team", "golden", "shadow" or "glamrock". Returns]] },
	{ [[		elseif kind == "golden" then return Products.hooks.golden(player) end]], [[		elseif KO.KINDS[kind] then return Products.hooks.golden(player, kind) end]] },
	{ [[-- the fake jumpscare: everyone else]], [[-- u250: gear. take(player, key) = one less on the account (VIP's daily one first); back(userId, key, n) = given back, also to somebody who left
function Products.back(userId, key, n)
	local player = Players:GetPlayerByUserId(userId)
	local b = player and books[player] or { n = {}, debt = {}, vipDebt = {} }
	for i = 1, 4 do
		if write(userId, b, function(rec) rec.n[key] = (rec.n[key] or 0) + n end) then break end
		task.wait(2 * i)
	end
	if player then show(player) end
end
function Products.take(player, key)
	local b = books[player]
	if not b or key ~= "punchbox" and key ~= "shutdown" then return false end
	if vipLeft(player, b, key) > 0 then
		if not b.vip or b.vip.d ~= today() then b.vip = { d = today() } end
		b.vip[key] = (b.vip[key] or 0) + 1
		table.insert(b.vipDebt, { today(), key })
	elseif (b.n[key] or 0) > 0 then
		b.n[key] -= 1
		b.debt[key] = (b.debt[key] or 0) + 1
	else return false end
	show(player)
	task.spawn(settle, player.UserId, b)
	return true, function() Products.back(player.UserId, key, 1) end
end
-- several things from one receipt, all or nothing
function Products.grantPack(player, items, receipt, say)
	local b = open(player)
	local fresh = true
	if not write(player.UserId, b, function(rec)
		fresh = not (receipt and table.find(rec.done, receipt))
		if not fresh then return end
		for key, n in items do if key ~= "friendly" then rec.n[key] = (rec.n[key] or 0) + n end end
		if receipt then
			table.insert(rec.done, receipt)
			while #rec.done > 60 do table.remove(rec.done, 1) end
		end
	end) then return false end
	show(player)
	if items.friendly then -- the figure has its own record, and its own "seen this receipt"
		local bf = game:GetService("ServerStorage"):FindFirstChild("FriendlyReceipt")
		local got = bf and bf:Invoke({ PlayerId = player.UserId, ProductId = Monetization.Products.friendly, PurchaseId = tostring(receipt or os.clock()) .. "-fr", CurrencySpent = 0 })
		if got ~= Enum.ProductPurchaseDecision.PurchaseGranted then return false end
	end
	if fresh then Net.toast(player, say) end
	return true
end

-- the fake jumpscare: everyone else]] },
	{ [[function Products.grant(player, key, receipt, amount)]], [[function Products.grant(player, key, receipt)]] },
	{ [[		rec.n[key] = (rec.n[key] or 0) + (amount or 1)]], [[		rec.n[key] = (rec.n[key] or 0) + 1]] },
	{ [[			if amount then Net.toast(player, amount .. " revives saved on your account.") return end -- the pack: used when you choose
]], "" },
	{ [=[	local player, key = Players:GetPlayerByUserId(info.PlayerId), live[info.ProductId]]=], [=[	local pack = PACK[info.ProductId]
	if pack then -- u250
		local buyer = Players:GetPlayerByUserId(info.PlayerId)
		if buyer and Products.grantPack(buyer, pack[1], info.PurchaseId, pack[2]) then return Enum.ProductPurchaseDecision.PurchaseGranted end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local player, key = Players:GetPlayerByUserId(info.PlayerId), live[info.ProductId]]=] },
	{ [[Products.grant(player, key, info.PurchaseId, AMOUNT[info.ProductId])]], [[Products.grant(player, key, info.PurchaseId)]] },
},

{ at = "SSS", name = "StoryMain",
	{ [[(a == "revive" or a == "team" or a == "golden")]], [[(a == "revive" or a == "team" or a == "golden" or a == "shadow" or a == "glamrock")]] },
},

{ at = "RS", name = "Story.Config",
	{ [[text = "Crown, beam colors, Freddle Buddy, free revives every day."]], [[text = "Crown, beam colors, Buddy. Free revives and a remote every day."]] },
	{ [[text = "Five Second Shifts, saved. Work in the Nights and Endless too."]], [[text = "Five Second Shifts and a Shutdown Remote. Any mode."]] },
	{ [[Config.RobuxProducts = {]], [[-- u250: ReplicatedStorage.KnockoutItems (ids, prices). gear = its own shelf, KNOCK THEM OUT. Shown while Roblox has it on sale
local KO = require(game:GetService("ReplicatedStorage"):WaitForChild("KnockoutItems"))
Config.RobuxProducts = {]] },
	{ [[hunt your own crew.", model = "bobGolden" },]], [[hunt your own crew.", model = "bobGolden" },
	{ key = "glamrock", id = KO.IDS.glamrock, name = "Glamrock Freddy", price = KO.PRICE.glamrock, text = "Down? Come back as him and punch them out for your crew.", model = "friendly" },
	{ key = "shadow", id = KO.IDS.shadow, name = "Shadow Freddy", price = KO.PRICE.shadow, text = "Down? Come back as him, vanish, then hunt your crew.", model = "shadow" },
	{ key = "monster_pack", id = KO.IDS.monster_pack, name = "Monster Pack", price = KO.PRICE.monster_pack, text = "Golden, Shadow and Glamrock Freddy, once each. Any mode.", model = "monster_pack" },
	{ gear = true, key = "punchbox", id = KO.IDS.punchbox, name = "Punch Box", price = KO.PRICE.punchbox, text = "Set it down. Knocks out the first one near it. Not in ENDLESS.", model = "punchbox" },
	{ gear = true, key = "punchbox3", id = KO.IDS.punchbox3, name = "Punch Box x3", price = KO.PRICE.punchbox3, text = "Three of them. Not in ENDLESS.", model = "punchbox" },
	{ gear = true, key = "shutdown", id = KO.IDS.shutdown, name = "Shutdown Remote", price = KO.PRICE.shutdown, text = "They all drop for 8 seconds. Works in ENDLESS too.", model = "shutdown" },
	{ gear = true, key = "ko_kit", id = KO.IDS.ko_kit, name = "Knockout Kit", price = KO.PRICE.ko_kit, text = "Friendly Freddy, 3 Punch Boxes, 1 remote. ENDLESS: remote only.", model = "ko_kit" },]] },
},

{ at = "RS", name = "Story.ItemModels",
	{ [[function BUILD.friendly() return RS:WaitForChild("FriendlyFreddyFigure"):Clone() end
]], [[function BUILD.friendly() return RS:WaitForChild("FriendlyFreddyFigure"):Clone() end
-- u250: the knockout gear (KnockoutItems) and the shop's pictures of who you can come back as
local function gear(name, scale, skip)
	local m = RS:WaitForChild(name):Clone()
	for _, n in skip or {} do local p = m:FindFirstChild(n) if p then p:Destroy() end end
	m:ScaleTo(m:GetScale() * scale)
	m:PivotTo(CFrame.identity)
	m.PrimaryPart = nil
	return m
end
function BUILD.punchbox() return gear("PunchBoxModel", 0.4, { "Glove", "Spring" }) end
function BUILD.shutdown() return gear("ShutdownRemoteModel", 0.78) end
local function bust(kind, x, m) -- head and shoulders
	local r = RS:WaitForChild("RevivePreviews")[kind]:Clone()
	r:PivotTo(CFrame.new(x, 0, 0))
	local head = r:FindFirstChild("Head", true)
	for _, d in r:GetDescendants() do
		if d:IsA("BasePart") and d.Position.Y < head.Position.Y - head.Size.Y * 0.8 then d:Destroy() end
	end
	r.Parent = m
	return m
end
function BUILD.shadow() return bust("shadow", 0, Instance.new("Model")) end
function BUILD.monster_pack() return bust("golden", -1.7, bust("shadow", 1.7, Instance.new("Model"))) end
function BUILD.ko_kit()
	local m = Instance.new("Model")
	local a, b = BUILD.punchbox(), BUILD.shutdown()
	a:PivotTo(CFrame.new(0.35, 0, 0))
	b:PivotTo(CFrame.new(-0.55, 0.1, -0.2) * CFrame.Angles(0, math.pi, 0))
	a.Parent, b.Parent = m, m
	return m
end
]] },
	{ [[or id:sub(1, 3) == "bob" then]], [[or id == "punchbox" or id == "ko_kit" or id == "shadow" or id == "monster_pack" or id:sub(1, 3) == "bob" then]] },
},

{ at = "RS", name = "Story.Client.TerminalUI",
	{ [[local HELPS = { vip = true }]], [[-- u250: Shadow, Glamrock and the knockout gear show while Roblox has them on sale (or you own some)
local KO = require(ReplicatedStorage:WaitForChild("KnockoutItems"))
KO.fetch()
local function sold(p) return KO.IDS[p.key] == nil or KO.onSale(p.key) or (me:GetAttribute("Saved_" .. p.key) or 0) > 0 end
local HELPS = { vip = true }]] },
	{ [[	header("REVIVES AND PERKS - R$")
	for _, p in Config.RobuxProducts do if p.key ~= "prank" then product(p) end end]], [[	local first = true
	for _, p in Config.RobuxProducts do
		if p.gear and sold(p) then
			if first then first = false header("KNOCK THEM OUT - R$") end
			product(p)
		end
	end
	header("REVIVES AND PERKS - R$")
	for _, p in Config.RobuxProducts do if p.key ~= "prank" and not p.gear and sold(p) then product(p) end end]] },
},

{ at = "RS", name = "Story.Client.InventoryUI",
	{ [[local ITEMS = {
]], [[-- u250: KnockoutGear (server) does the rest: the box goes down in front of you, the remote drops them all
local function gear(id) return function()
	local r = ReplicatedStorage:FindFirstChild("KnockoutRemotes")
	if not r then return false end
	HeldItems.fired(id)
	r.Use:FireServer(id)
end end
local function remoteLeft() return math.max(0, (workspace:GetAttribute("ShutdownReadyAt") or 0) - workspace:GetServerTimeNow()) end
local ITEMS = {
]] },
	{ [[	{ id = "radar", name = "Motion Scanner",]], [[	{ id = "punchbox", name = "Punch Box", count = function() return tool("punchbox") end, use = gear("punchbox") },
	{ id = "shutdown", name = "Shutdown Remote", count = function() return tool("shutdown") end, use = gear("shutdown"),
		badge = function() local l, n = remoteLeft(), tool("shutdown") return l > 0 and math.ceil(l) .. "s" or n > 1 and "x" .. n or "" end },
	{ id = "radar", name = "Motion Scanner",]] },
	{ [[p.Character:GetAttribute("GFCharacter") and hit(p.Character)]], [[p.Character:GetAttribute("GFCharacter") and p.Character:GetAttribute("GF_Kind") ~= "glamrock" and hit(p.Character)]] },
	-- on phones a long list goes on in a second column instead of off the screen, like the Nights' (CombatClient)
	{ [[Enum.VerticalAlignment.Center, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, col)]], [[Enum.VerticalAlignment.Center, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Wraps = TouchLayout.touch }, col)]] },
	{ [[Text = TouchLayout.touch and "" or "[T] SWITCH   [CLICK] USE" }, col)]], [[Text = "[T] SWITCH   [CLICK] USE", Visible = not TouchLayout.touch }, col)]] },
	{ [[Name = it.id, Size = UDim2.fromOffset(280, 46),]], [[Name = it.id, Size = UDim2.fromOffset(TouchLayout.touch and 46 or 280, 46),]] },
	{ [[			col.Position = UDim2.fromOffset(14, TouchLayout.topInset() + 116)
]], [[			col.Position = UDim2.fromOffset(14, TouchLayout.topInset() + 116)
			col.Size = UDim2.fromOffset(280, math.max((v.Y - 88 - TouchLayout.topInset() - 116) / scale.Scale, 96))
]] },
	{ [[		for _, it in ITEMS do rows[it.id].row.Visible = it.count() > 0 end
]], [[		local shown = 0
		for _, it in ITEMS do rows[it.id].row.Visible = it.count() > 0 if it.count() > 0 then shown += 1 end end
		local oneColumn = not TouchLayout.touch or shown * 49 <= col.Size.Y.Offset
]] },
	{ [[			r.tag.Visible = on
]], [[			r.tag.Visible = on and oneColumn
]] },
	{ [[		hands.Visible = equipped == "none"
]], [[		hands.Visible = equipped == "none" and oneColumn
]] },
},

{ at = "RS", name = "Story.Client.HeldItems",
	{ [[	if equipped == "plush" then at = ]], [[	if equipped == "punchbox" then at = CFrame.new(-1.2, -1.35 + math.sin(os.clock() * 2) * 0.02 - k * k * 0.6 - kick * 0.2, -2.6 - kick * 0.5) * CFrame.Angles(math.rad(6), math.rad(155), 0) end -- u250
	if equipped == "shutdown" then at = CFrame.new(-1.05 + kick * 0.1, -1.05 + math.sin(os.clock() * 2) * 0.02 - k * k * 0.6 + kick * 0.18, -2.3) * CFrame.Angles(math.rad(-14 - kick * 9), math.rad(-12), 0) end
	if equipped == "plush" then at = ]] },
},

{ at = "RS", name = "Story.Client.DeathUI",
	{ [[local K = require(script.Parent.FazHud)
]], [[local K = require(script.Parent.FazHud)
local KO = require(ReplicatedStorage:WaitForChild("KnockoutItems")) -- u250: two more to come back as (SpectateUI shows them)
KO.fetch()
]] },
	{ [[golden = Golden.PRODUCT_ID }
]], [[golden = Golden.PRODUCT_ID, shadow = KO.IDS.shadow, glamrock = KO.IDS.glamrock }
]] },
	{ [[golden = Golden.PRICE_FALLBACK }]], [[golden = Golden.PRICE_FALLBACK, shadow = KO.PRICE.shadow, glamrock = KO.PRICE.glamrock }]] },
	{ [[local last = 0
local function get(kind)]], [[function Death.offered(kind) return (KO.IDS[kind] == nil or have(kind) > 0 or KO.onSale(kind)) and not (kind == "glamrock" and workspace:GetAttribute("NoKnockout")) end -- on sale or one is saved, and (Glamrock) somebody to punch
local last = 0
local function get(kind)]] },
},

{ at = "RS", name = "Story.Client.SpectateUI",
	{ [[local V2, CENTER = Vector2.new, Enum.TextXAlignment.Center]], [[local V2, CENTER = Vector2.new, Enum.TextXAlignment.Center
-- u250 (Brady: "ppl love revive as animatronic"): three to choose from, cheapest first, as in the Nights' ReviveWindow
local KO = require(ReplicatedStorage:WaitForChild("KnockoutItems"))
local previews = ReplicatedStorage:WaitForChild("RevivePreviews", 10)
local WAYS = { "glamrock", "golden", "shadow" }
local WAY_SUB = { glamrock = "Punch out the animatronics.", golden = "Hunt your crew.", shadow = "Vanish. Then hunt." }]] },
	{ [[local SPLASH_TIME, SW, SH = 5, 760, 330]], [[local SPLASH_TIME, SW, SH = 7, 984, 440
local CW, CH = 234, 262]] },
	{ [[Position = UDim2.fromOffset(0, 98), Size = UDim2.new(1, 0, 0, 150),]], [[Position = UDim2.fromOffset(0, 98), Size = UDim2.new(1, 0, 0, CH),]] },
	{ [[Padding = UDim.new(0, 20), SortOrder = Enum.SortOrder.LayoutOrder }, cards)]], [[Padding = UDim.new(0, 16), SortOrder = Enum.SortOrder.LayoutOrder }, cards)]] },
	{ [[Position = UDim2.new(0.5, 0, 0, 268),]], [[Position = UDim2.new(0.5, 0, 0, 378),]] },
	{ [[local stays = text(splash, 292,]], [[local stays = text(splash, 402,]] },
	{ [[row(2, "team", "TEAM REVIVE", "box_amber", C.PHOS), row(3, "golden", "GOLDEN FREDDY", "box_gold", C.GOLD_HI) }
local function card(order, kind, title, chipSkin, color)
	local b = pressable({ Name = kind, Size = UDim2.fromOffset(370, 150),]], [[row(2, "team", "TEAM REVIVE", "box_amber", C.PHOS) }
for i, k in WAYS do rows[2 + i] = row(2 + i, k, KO.KINDS[k].title, "box_gold", KO.KINDS[k].color) end
local function card(order, kind, title, chipSkin, color, preview)
	local b = pressable({ Name = kind, Size = UDim2.fromOffset(CW, CH),]] },
	{ [[	o.title = text(b, 18, 18, F.PIX, 16, color, 23)]], [[	-- who you come back as, head and shoulders (you, for Second Shift)
	local well = Faz.art(b, UDim2.new(0.5, 0, 0, 10), UDim2.fromOffset(CW - 20, 126), 23, "box_well", 2)
	well.AnchorPoint = V2(0.5, 0)
	if preview then
		local vf = new("ViewportFrame", { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, ZIndex = 24,
			Ambient = Color3.fromRGB(110, 104, 120), LightColor = Color3.fromRGB(255, 244, 225), LightDirection = Vector3.new(-0.5, -0.6, 1) }, well)
		local m = preview:Clone()
		m:PivotTo(CFrame.new())
		m.Parent = vf
		local h, eye = m:FindFirstChild("Head", true), m:FindFirstChild("RIG_Glamrock_Freddy_EmissiveEye", true) -- Glamrock is one mesh: no Head part
		local at = h and h:IsA("BasePart") and h.Position or eye and eye.Position or m:GetBoundingBox().Position
		local k = h and h:IsA("BasePart") and math.max(h.Size.X, h.Size.Y) or 3
		vf.CurrentCamera = new("Camera", { FieldOfView = 34, CFrame = CFrame.lookAt(at + Vector3.new(-k * 0.55, k * 0.02, -k * 2.75), at - Vector3.new(0, k * 0.18, 0)) }, vf)
	else
		new("ImageLabel", { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromOffset(114, 114), BackgroundTransparency = 1, ZIndex = 24,
			Image = "rbxthumb://type=AvatarBust&id=" .. math.max(player.UserId, 1) .. "&w=150&h=150" }, well)
	end
	o.title = text(b, 146, 14, F.PIX, 12, color, 23)]] },
	{ [[	o.sub = Faz.text({ Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 0, 38), Text = "", FontFace = F.MONO_R, TextSize = 15,]], [[	o.sub = Faz.text({ Position = UDim2.fromOffset(12, 167), Size = UDim2.new(1, -24, 0, 38), Text = "", FontFace = F.MONO_R, TextSize = 14,]] },
	{ [[local bigs = { card(1, "revive", "SECOND SHIFT", "box_amber", C.PHOS), card(2, "golden", "REVIVE AS ANIMATRONIC", "box_gold", C.GOLD_HI) }]], [[local bigs = { card(1, "revive", "SECOND SHIFT", "box_amber", C.PHOS) }
for i, k in WAYS do
	bigs[1 + i] = card(1 + i, k, KO.KINDS[k].title, "box_gold", KO.KINDS[k].color, k == "glamrock" and ReplicatedStorage:FindFirstChild("FriendlyFreddy") or previews and previews:FindFirstChild(k))
end]] },
	{ [[	return { revive = on, team = on and (workspace:GetAttribute("CrewDown") or 0) > 1, golden = on }]], [[	local hunt = (workspace:GetAttribute("GF_Survivors") or 0) > 0 -- nobody left: one greyed out, not three
	return { revive = on, team = on and (workspace:GetAttribute("CrewDown") or 0) > 1, golden = on,
		glamrock = on and hunt and Death.offered("glamrock"), shadow = on and hunt and Death.offered("shadow") }]] },
	{ [[	local hunt = o.kind ~= "golden" or (workspace]], [[	local hunt = not WAY_SUB[o.kind] or (workspace]] },
	{ [[	elseif isRow then o.sub.Text = hunt and "Come back as him. Hunt them." or "Nobody left alive to hunt"
	else o.sub.Text = hunt and "Come back as Golden Freddy and hunt the survivors." or "Nobody left alive to hunt." end]], [[	else o.sub.Text = hunt and WAY_SUB[o.kind] or "Nobody left standing." end]] },
	{ [["Get back up right where you fell, bag and all."]], [["Get up where you fell, bag and all."]] },
	{ [[	for _, o in bigs do paint(o) end
	ask.Text]], [[	local can = offers()
	for _, o in bigs do o.btn.Visible = can[o.kind] paint(o) end
	ask.Text]] },
	{ [[workspace.CurrentCamera.ViewportSize.Y >= 600]], [[workspace.CurrentCamera.ViewportSize.Y >= 800]] },
	{ [[else for _, o in bigs do paint(o) end end]], [[else for _, o in bigs do o.btn.Visible = can[o.kind] paint(o) end end]] },
},
}

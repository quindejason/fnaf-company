# u263 lobby patches; and the pass check that nights and lobby share
from patches_server import SSS,RS,SP
L=[]
def patch(name,*pairs): L.append((name,list(pairs),False))
CHECK=[("""	local ok, owns = pcall(MPS.UserOwnsGamePassAsync, MPS, plr.UserId, id)
	if ok and owns then plr:SetAttribute("Pass_" .. key, true) end
end
""","""	local ok, owns = pcall(MPS.UserOwnsGamePassAsync, MPS, plr.UserId, id)
	if ok and owns then plr:SetAttribute("Pass_" .. key, true); return end
	-- u263: Roblox didn't answer (or, right after buying, still says no): ask again, or a paid pass is missing for the whole session
	if ok and not bought then return end
	task.spawn(function()
		for i = 1, 6 do
			task.wait(i * 2)
			if plr.Parent ~= Players or plr:GetAttribute("Pass_" .. key) then return end
			local ok2, owns2 = pcall(MPS.UserOwnsGamePassAsync, MPS, plr.UserId, id)
			if ok2 and owns2 then
				plr:SetAttribute("Pass_" .. key, true)
				if (bought and key:sub(1, 5) == "beam_" or M.LegacyPasses and M.LegacyPasses[key]) and migrateLate then migrateLate(plr) end
				return
			end
			if ok2 and not bought then return end
		end
	end)
end
"""),
("local function checkPass(plr: Player, key: string)\n","local migrateLate: ((Player) -> ())? = nil\nlocal function checkPass(plr: Player, key: string, bought: boolean?)\n"),
("			checkPass(plr, key)\n			if M.owns(plr, key) then\n","""			checkPass(plr, key, true)
			local t0 = os.clock()
			while not M.owns(plr, key) and plr.Parent == Players and os.clock() - t0 < 45 do task.wait(0.5) end   -- u263
			if M.owns(plr, key) then
"""),
("local function applyUniform(plr: Player)\n","migrateLate = migrateBeams\nlocal function applyUniform(plr: Player)\n"),
]
# saved looks: a uniform / beam / flashlight whose pass arrives late goes back on, and a later save can't wipe it
CHECK+=[
("local pendingSave: { [Player]: boolean } = {}\n","local pendingSave: { [Player]: boolean } = {}\nlocal savedLook: { [Player]: { [string]: string? } } = {}   -- u263: what they last chose, also while its pass is still being checked\n"),
("""	local data = { beam = plr:GetAttribute("Beam"), uniform = plr:GetAttribute("Uniform"), flash = plr:GetAttribute("FlashSkin") }
""","""	local was = savedLook[plr] or {}
	local data = { beam = plr:GetAttribute("Beam") or was.beam, uniform = plr:GetAttribute("Uniform") or was.uniform, flash = plr:GetAttribute("FlashSkin") or was.flash }
"""),
("	if equip(plr, kind, key) then queueSave(plr) end\n","	if equip(plr, kind, key) then (savedLook[plr] or {} :: any)[kind] = key; queueSave(plr) end\n"),
("""		local ok, data = pcall(function() return (store :: DataStore):GetAsync("u" .. plr.UserId) end)
		if ok and type(data) == "table" then
""","""		local ok, data = false, nil :: any
		for i = 1, 3 do
			ok, data = pcall(function() return (store :: DataStore):GetAsync("u" .. plr.UserId) end)
			if ok then break end
			task.wait(i)
		end
		if ok and type(data) == "table" then
			local look = { beam = data.beam, uniform = data.uniform, flash = data.flash }
			savedLook[plr] = look
			plr.AttributeChanged:Connect(function(a)
				if a:sub(1, 5) ~= "Pass_" or not plr:GetAttribute(a) then return end
				if type(look.beam) == "string" and not plr:GetAttribute("Beam") then equip(plr, "beam", look.beam) end
				if type(look.uniform) == "string" and not plr:GetAttribute("Uniform") then equip(plr, "uniform", look.uniform) end
				if type(look.flash) == "string" and not plr:GetAttribute("FlashSkin") then equip(plr, "flash", look.flash) end
			end)
"""),
("	if pendingSave[plr] then pendingSave[plr] = nil; save(plr) end\n","	if pendingSave[plr] then pendingSave[plr] = nil; save(plr) end\n	savedLook[plr] = nil\n"),
]
patch(SSS+"MonetizationService",*CHECK)
patch(SSS+"PrankJumpscare",
("local MAX_MASKS = 10\n","local MAX_MASKS = 9999   -- u263: was 10, and an 11th mask was paid for and lost\n"),
("	lastUse[plr] = os.clock()\n","	if #Players:GetPlayers() < 2 then re:FireClient(plr, \"sent\", 0); return end   -- u263: nobody to scare, so the paid mask is kept\n	lastUse[plr] = os.clock()\n"),
)
patch(SSS+"StoreService",   # Ghost Sheet and Malfunction: same retry as every other pass
("				local ok, has = pcall(MPS.UserOwnsGamePassAsync, MPS, plr.UserId, it.passId)\n","""				local ok, has = pcall(MPS.UserOwnsGamePassAsync, MPS, plr.UserId, it.passId)
				for i = 1, 3 do   -- u263
					if ok or plr.Parent ~= Players then break end
					task.wait(i * 2)
					ok, has = pcall(MPS.UserOwnsGamePassAsync, MPS, plr.UserId, it.passId)
				end
"""),
("				checkPasses(plr)   -- never trust `purchased` alone\n","""				for i = 1, 6 do   -- never trust `purchased` alone; u263: Roblox can say "no" for a moment right after buying
					checkPasses(plr)
					if owns(plr, kind, it.id) or plr.Parent ~= Players then break end
					task.wait(i * 2)
				end
"""),
)
patch(RS+"Monetization",
("	uni_guard = 2108866295,","""	glamrock_revive_perm = 2135339653,   -- u263 (Brady): Permanent Glamrock Revive, 599 R$: come BACK as him, free, every time you go down. Not glamrock_perm (the companion)
	freddy_pack = 2135784441,            -- u263 (Brady): Freddy Pack, 1199 R$: golden_perm + glamrock_perm + glamrock_revive_perm (M.Bundles)
	uni_guard = 2108866295,"""),
("M.Bundles = { vip = { beam_switcher = true, freddle_buddy = true, xmas_tree = true } }","""M.Bundles = { vip = { beam_switcher = true, freddle_buddy = true, xmas_tree = true },
	freddy_pack = { golden_perm = true, glamrock_perm = true, glamrock_revive_perm = true } }   -- u263"""),
)
patch(RS+"GlamrockCatalog",
('key = "glamrock_perm", price = 199, title = "PERMANENT GLAMROCK FREDDY", sub = "Yours forever: a free Glamrock Freddy in every night you play. No figures used up." },\n		},\n	},\n',
'''key = "glamrock_perm", price = 349, title = "PERMANENT GLAMROCK FREDDY", sub = "Yours forever: a free Glamrock Freddy in every night you play. No figures used up." },
		},
	},
	{	-- u263 (Brady): not the companion: the player comes back AS him from the death screen (GoldenFreddyService, Nights)
		id = "glamrock_revive", name = "REVIVE AS GLAMROCK", color = Color3.fromRGB(255, 150, 60), tag = "NEW",
		desc = "Go down, and come back AS Glamrock Freddy. You wave, you punch, you protect your crew.",
		image = "rbxassetid://122329878126733",
		options = {
			{ kind = "pass", key = "glamrock_revive_perm", price = 599, title = "PERMANENT GLAMROCK REVIVE", sub = "Yours forever: free every time you go down. Needs a living teammate. Nights 1 to 4, not NIGHTMARE." },
		},
	},
'''),
)
patch(SP+"LobbyComputer",
("""				if isPass then MPS:PromptGamePassPurchase(player, id) else""","""				if id == PC.LOBBY and #Players:GetPlayers() < 2 then shop.status.Text = "Nobody else is here to scare."; return end   -- u263
				if isPass then MPS:PromptGamePassPurchase(player, id) else"""),
("""local function pressRow(r: RRow)
	if M.owns(player, r.key) then""","""-- u263 (Brady): the Freddy Pack next to what a player already owns: how many of its passes, and what the others cost one by one.
-- Owning even one makes the rest cheaper on their own, so then the pack isn't sold here.
local PACK = { "golden_perm", "glamrock_revive_perm", "glamrock_perm" }
rPrices.golden_perm, rPrices.glamrock_revive_perm, rPrices.glamrock_perm, rPrices.freddy_pack = 599, 599, 349, 1199   -- until the live prices arrive
local function packState(): (number, number)
	local n, rest = 0, 0
	for _, k in ipairs(PACK) do
		if M.owns(player, k) then n += 1 else rest += rPrices[k] or 0 end
	end
	return n, rest
end
local packNote: TextLabel? = nil
local offSale: { [string]: boolean } = {}   -- one of the two new passes while it is off sale on the dashboard: COMING SOON. Turning it on there is enough
-- the two new passes show the picture set on the dashboard, as soon as it isn't Roblox's default one
local passArt: { [string]: Frame } = {}
local function showPassIcon(key: string, id: any)
	local art = passArt[key]
	if not art or type(id) ~= "number" or id == 0 or id == 133448903949274 then return end
	local pic, ok = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxassetid://" .. id, ScaleType = Enum.ScaleType.Fit, ZIndex = 36 }), false
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ pic }, function(_, st) ok = st == Enum.AssetFetchStatus.Success end) end)
	if not ok then return end   -- it can't be drawn here: the old picture stays
	art:ClearAllChildren()
	pic.Parent = art
end

local function pressRow(r: RRow)
	if offSale[r.key] and not M.owns(player, r.key) then
		shop.status.Text = "Not on sale yet."
		task.delay(2, function() shop.status.Text = "Ready." end)
		return
	end
	if r.key == "freddy_pack" and packState() > 0 then
		if not M.owns(player, "freddy_pack") then shop.status.Text = "You own part of this pack. Buy the rest on its own." end
		task.delay(3, function() shop.status.Text = "Ready." end)
		return
	elseif r.key == "freddy_pack" and (M.Passes.freddy_pack or 0) ~= 0 then
		-- ask Roblox itself before selling it: Pass_ attributes can still be loading. No answer = no sale
		shop.status.Text = "Checking what you already own..."
		task.spawn(function()
			for _, k in ipairs({ "freddy_pack", table.unpack(PACK) }) do
				local ok, owns = pcall(MPS.UserOwnsGamePassAsync, MPS, player.UserId, M.Passes[k])
				if not ok or owns then
					shop.status.Text = ok and "You already own part of this pack. Buy the rest on its own." or "Couldn't check your passes. Try again."
					task.delay(4, function() shop.status.Text = "Ready." end)
					return
				end
			end
			shop.status.Text = "Contacting payment server..."
			MPS:PromptGamePassPurchase(player, M.Passes.freddy_pack)
			task.delay(2, function() shop.status.Text = "Ready." end)
		end)
		return
	end
	if M.owns(player, r.key) then"""),
("""	glyph(art)
	text({ Position = UDim2.fromOffset(66, math.floor(h / 2) - 20)""","""	glyph(art)
	passArt[key] = art   -- u263
	text({ Position = UDim2.fromOffset(66, math.floor(h / 2) - 20)"""),
("""		r.btn.Text = "[ " .. txt .. " ]"
		r.btn:SetAttribute("Color", col)""","""		if offSale[r.key] and not M.owns(player, r.key) then txt, col = "COMING SOON", PHOS_DIM end   -- u263
		if r.key == "freddy_pack" and offSale.freddy_pack and packState() < #PACK then
			if packNote then packNote.Text = "Not on sale yet." end
		elseif r.key == "freddy_pack" then
			local n, rest = packState()
			if n == #PACK then txt, col = "OWNED", PHOS_DIM elseif n > 0 then txt, col = "YOU OWN " .. n .. " OF 3", PHOS_DIM end
			if packNote then
				packNote.Text = if n == #PACK then "You own everything in it."
					elseif n > 0 then "You already own " .. n .. ". Buy the rest below: R$ " .. rest .. ", less than this pack."
					else "R$ " .. rest .. " bought one by one. The pack saves R$ " .. math.max(0, rest - (rPrices.freddy_pack or 1199)) .. "."
			end
		end
		r.btn.Text = "[ " .. txt .. " ]"
		r.btn:SetAttribute("Color", col)"""),
("""			local ok, info = pcall(MPS.GetProductInfo, MPS, id, Enum.InfoType.GamePass)
			if ok and info and info.PriceInRobux then rPrices[key] = info.PriceInRobux end
""","""			local ok, info = pcall(MPS.GetProductInfo, MPS, id, Enum.InfoType.GamePass)
			if ok and info and info.PriceInRobux then rPrices[key] = info.PriceInRobux end
			if ok and info and (key == "freddy_pack" or key == "glamrock_revive_perm") then   -- u263
				offSale[key] = info.IsForSale == false
				task.spawn(showPassIcon, key, info.IconImageAssetId)
			end
"""),
("""	-- u259 (26 Dec 2026, Brady): the Permanent Golden Freddy pass (used on the death screen of Nights 1 to 4)
	rPrices.golden_perm = rPrices.golden_perm or 599   -- shown until the live price arrives
	if (M.Passes.golden_perm or 0) ~= 0 then header("-- GOLDEN FREDDY --") end
	passRow("golden_perm", "PERMANENT GOLDEN FREDDY", "Go down, come back as him for free, every time. Nights 1 to 4, not NIGHTMARE.", "icon:104189881452075")
""","""	-- u259, u263 (Brady): the Freddy passes. Two are revives (used on the death screen of Nights 1 to 4), one is a companion; each
	-- row says which. The pack has all three.
	header("-- FREDDY --")
	if (M.Passes.freddy_pack or 0) ~= 0 or isStudio then
		local ban = new("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, -10, 0, 124), BackgroundColor3 = Color3.fromRGB(22, 15, 6),
			BorderSizePixel = 0, ZIndex = 34 }, sc)
		new("UIStroke", { Color = AMBER, Thickness = 2 }, ban)
		local art = new("Frame", { Position = UDim2.fromOffset(10, 11), Size = UDim2.fromOffset(102, 102), BackgroundTransparency = 1, ZIndex = 35 }, ban)
		passArt.freddy_pack = art
		local icon = M.Icons and M.Icons.freddy_pack
		if icon and icon ~= 0 then
			new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxassetid://" .. icon, ZIndex = 36 }, art)
		else
			for i, g in ipairs({ "icon:104189881452075", "icon:122329878126733", "FriendlyFreddyFigure" }) do
				local t = new("Frame", { Position = UDim2.fromOffset(i == 2 and 53 or i == 3 and 26 or 0, i == 3 and 53 or 0), Size = UDim2.fromOffset(49, 49),
					BackgroundColor3 = Color3.fromRGB(6, 8, 6), BorderSizePixel = 0, ZIndex = 35 }, art)
				modelGlyph(g)(t)
			end
		end
		text({ Position = UDim2.fromOffset(124, 10), Size = UDim2.new(1, -140, 0, 26), Text = "FREDDY PACK", TextColor3 = Color3.fromRGB(255, 214, 120),
			FontFace = MONO, TextSize = 21, ZIndex = 36 }, ban)
		text({ Position = UDim2.fromOffset(124, 38), Size = UDim2.new(1, -140, 0, 18), Text = "All 3 passes below: Golden revive, Glamrock revive, Glamrock companion.",
			TextColor3 = PHOS, TextSize = 13, ZIndex = 36 }, ban)
		packNote = text({ Position = UDim2.fromOffset(124, 62), Size = UDim2.new(1, -330, 0, 44), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
			Text = "", TextColor3 = PHOS_DIM, TextSize = 13, ZIndex = 36 }, ban)
		local bb = termButton({ AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(180, 40), Text = "[ ... ]", TextSize = 15, ZIndex = 37 }, ban)
		local r: RRow = { key = "freddy_pack", btn = bb, kind = "pass", value = nil, frame = Instance.new("TextButton") }
		table.insert(rRows, r)
		bb.Activated:Connect(function() pressRow(r) end)
		y += 134
	end
	passRow("golden_perm", "PERMANENT GOLDEN FREDDY", "A revive. Come back AS him, free every time, and hunt. Needs a living teammate. Nights 1 to 4, not NIGHTMARE.", "icon:104189881452075")
	passRow("glamrock_revive_perm", "PERMANENT GLAMROCK REVIVE", "A revive. Come back AS him, free every time, and protect. Needs a living teammate. Nights 1 to 4, not NIGHTMARE.", "icon:122329878126733")
	passRow("glamrock_perm", "PERMANENT GLAMROCK FREDDY", "A companion, not a revive. He follows you and punches animatronics, every night.", "FriendlyFreddyFigure")
"""),
("""			if o.kind == "pass" then passRow(o.key, it.name, it.desc, it.preview)
""","""			if o.kind == "pass" and (o.key == "glamrock_perm" or o.key == "glamrock_revive_perm") then continue   -- u263: under FREDDY
			elseif o.kind == "pass" then passRow(o.key, #it.options > 1 and o.title or it.name, it.desc, it.preview)
"""),
("""	infoRow("+1 / +3 TASER",""","""	infoRow("REVIVE AS FREDDY", "Golden hunts the crew. Glamrock protects it.", "OFFERED WHEN YOU GO DOWN", "icon:122329878126733")   -- u263
	infoRow("+1 / +3 TASER","""),
)
patch(SP+"DevPanel",('		{ "Perm. Glamrock", "glamrock_perm" },','		{ "Perm. Glamrock", "glamrock_perm" }, { "Perm. Golden", "golden_perm" }, { "Glamrock Revive", "glamrock_revive_perm" }, { "Freddy Pack", "freddy_pack" },'))
# GLAMROCK.EXE: the permanent Glamrock revive says COMING SOON while it is off sale on the dashboard
patch(SP+"CupcakeShopClient",
("""local livePrice: { [string]: number } = {}
""","""local livePrice: { [string]: number } = {}
local offSale: { [string]: boolean } = {}   -- u263: the Glamrock revive pass, while it is off sale on the dashboard
"""),
("""		if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
			livePrice[k] = info.PriceInRobux
			after()
		end
""","""		if ok and type(info) == "table" and opt.key == "glamrock_revive_perm" then   -- u263
			offSale[opt.key] = info.IsForSale == false
			local pic = info.IconImageAssetId   -- the pass's own picture, once it isn't Roblox's default one
			local seen = false   -- only if it can be drawn here
			if type(pic) == "number" and pic ~= 0 and pic ~= 133448903949274 then
				pcall(function() game:GetService("ContentProvider"):PreloadAsync({ new("ImageLabel", { Image = "rbxassetid://" .. pic }) }, function(_, st) seen = st == Enum.AssetFetchStatus.Success end) end)
			end
			if seen then
				for _, it in ipairs(Catalog.items) do if it.id == "glamrock_revive" then it.image = "rbxassetid://" .. pic end end
			end
			after()
		end
		if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
			livePrice[k] = info.PriceInRobux
			after()
		end
"""),
("""	if o.kind == "credit" then return commas(priceOf(o)) .. " CR", PHOS end
	return "R$ " .. priceOf(o), ROBUX
""","""	if o.kind == "credit" then return commas(priceOf(o)) .. " CR", PHOS end
	if offSale[o.key] then return "COMING SOON", PHOS_DIM end   -- u263
	return "R$ " .. priceOf(o), ROBUX
"""),
("""				paintBtn(r.btn, "[ OWNED ]", GOLD, false)
""","""				paintBtn(r.btn, "[ OWNED ]", GOLD, false)
			elseif offSale[o.key] then   -- u263
				paintBtn(r.btn, "[ COMING SOON ]", PHOS_DIM, false)
"""),
)

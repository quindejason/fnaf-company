local lc = game.StarterPlayer.StarterPlayerScripts.LobbyComputer
local s = lc.Source
if s:find("u135", 1, true) then return "already" end
local a = s:find("-- [4] BEAMS\n", 1, true)
local e1, e2 = s:find('	Text = "Click EQUIPPED again to go back to the standard beam." }, beamsPage)\n', 1, true)
assert(a and e1 and e2 > a, "beams block not found")
s = s:sub(1, a - 1) .. [==[-- [4] BEAMS (u135, 20 Dec 2026, Hannah): ONE pass, the Flashlight Color Switcher (49 R$), replaces the four colour passes and
-- All Beams. This page IS the colour picker: 12 swatches, a saturation/brightness square and a hue bar (mouse or touch,
-- drag or tap), a live beam preview and APPLY. Anyone can play with the colours; APPLY without the pass opens the purchase.
-- The pick is sent as "#rrggbb" to EquipCosmetic; the server (MonetizationService + Monetization.normBeam) checks the pass
-- (or VIP, or any old beam pass) and brightens a too-dark pick, then the torch takes the colour everywhere it is drawn.
text({ Size = UDim2.new(1, 0, 0, 20), Text = "C:\\FAZBEAR\\EQUIPMENT> torch --color", TextColor3 = PHOS_DIM, ZIndex = 34 }, beamsPage)
local function beamGlyph(cols: { Color3 })
	return function(a: Frame)
		dot(a, 0, 19, 14, 10, MID); dot(a, 12, 17, 4, 14, Color3.fromRGB(210, 210, 210))
		local n = #cols
		for k = 0, 5 do
			local spread = 3 + k * 2.6
			for i, c in ipairs(cols) do
				local band = (2 * spread) / n
				dot(a, 17 + k * 5, math.floor(24 - spread + (i - 1) * band), 5, math.max(1, math.ceil(band)), c)
			end
		end
	end
end
do
	local UIS = game:GetService("UserInputService")
	local GuiService = game:GetService("GuiService")
	local rainbow = {}
	for i = 0, 5 do table.insert(rainbow, Color3.fromHSV(i / 6, 0.85, 1)) end
	local swRow = itemRow(beamsPage, 28, 60, "beam_switcher", "FLASHLIGHT COLOR SWITCHER", "Any beam colour you like. Change it whenever you want. Your crew sees it. (Included in VIP.)",
		beamGlyph(rainbow), "switcher")
	swRow.btn.Visible = true
	local area = new("Frame", { Position = UDim2.fromOffset(0, 98), Size = UDim2.new(1, 0, 1, -98), BackgroundTransparency = 1, ZIndex = 34 }, beamsPage)
	local h, sv_s, sv_v = 0.0, 0.8, 1.0
	do   -- start from the colour you wear now
		local cur = M.Beams[(player:GetAttribute("Beam") :: string?) or ""]
		if cur then h, sv_s, sv_v = cur.color:ToHSV() end
	end
	-- saturation / brightness square: hue colour, white fade to the left, black fade to the bottom
	local SQ = 206
	local sq = new("TextButton", { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(SQ, SQ), BackgroundColor3 = Color3.fromHSV(h, 1, 1), AutoButtonColor = false,
		Text = "", BorderSizePixel = 0, ZIndex = 35 }, area)
	new("UIStroke", { Color = PHOS_DIM, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, sq)
	local wf = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 36 }, sq)
	new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, wf)
	local bf = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 37 }, sq)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, bf)
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, ZIndex = 39 }, sq)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }, knob)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
	-- hue bar
	local hb = new("TextButton", { Position = UDim2.fromOffset(SQ + 12, 0), Size = UDim2.fromOffset(28, SQ), BackgroundColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
		Text = "", BorderSizePixel = 0, ZIndex = 35 }, area)
	new("UIStroke", { Color = PHOS_DIM, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, hb)
	local keys = {}
	for i = 0, 6 do table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1))) end
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(keys) }, hb)
	local hk = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(1, 8, 0, 6), BackgroundTransparency = 1, ZIndex = 37 }, hb)
	new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }, hk)
	-- right side: swatches, preview, hex, buttons
	local RX = SQ + 56
	text({ Position = UDim2.fromOffset(RX, 0), Size = UDim2.fromOffset(300, 16), Text = "QUICK PICKS", TextColor3 = PHOS_DIM, TextSize = 12, ZIndex = 35 }, area)
	local preview = new("Frame", { Position = UDim2.fromOffset(RX, 104), Size = UDim2.fromOffset(150, 70), BackgroundColor3 = Color3.fromRGB(6, 8, 10), BorderSizePixel = 0, ZIndex = 35 }, area)
	new("UIStroke", { Color = PHOS_DIM, Thickness = 1 }, preview)
	local cone = new("Frame", { Position = UDim2.fromOffset(30, 6), Size = UDim2.fromOffset(116, 58), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 36 }, preview)
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 0.85) }) }, cone)
	dot(preview, 6, 26, 18, 18, MID); dot(preview, 22, 24, 6, 22, Color3.fromRGB(220, 220, 220))
	local hexLbl = text({ Position = UDim2.fromOffset(RX + 162, 104), Size = UDim2.fromOffset(160, 20), Text = "#FFFFFF", FontFace = MONO, TextSize = 16, ZIndex = 35 }, area)
	local curLbl = text({ Position = UDim2.fromOffset(RX + 162, 128), Size = UDim2.fromOffset(170, 40), Text = "", TextColor3 = PHOS_DIM, TextSize = 12, TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 35 }, area)
	local applyB = termButton({ Position = UDim2.fromOffset(RX, 188), Size = UDim2.fromOffset(180, 40), Text = "[ APPLY COLOR ]", TextSize = 15, ZIndex = 36 }, area)
	local stdB = termButton({ Position = UDim2.fromOffset(RX + 190, 188), Size = UDim2.fromOffset(150, 40), Text = "[ STANDARD ]", ZIndex = 36 }, area)
	local tip = text({ Position = UDim2.fromOffset(0, SQ + 10), Size = UDim2.new(1, 0, 0, 30), TextWrapped = true, TextSize = 12, TextColor3 = PHOS_DIM, ZIndex = 34,
		Text = "Drag on the square and the bar, or tap a quick pick. Very dark colours are brightened a little so your torch still lights the way." }, area)
	local function color(): Color3 return Color3.fromHSV(h, sv_s, sv_v) end
	local function paint()
		local c = color()
		sq.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		knob.Position = UDim2.fromScale(sv_s, 1 - sv_v)
		hk.Position = UDim2.fromScale(0.5, h)
		cone.BackgroundColor3 = c
		hexLbl.Text = "#" .. string.upper(c:ToHex()); hexLbl.TextColor3 = c
		local cur = player:GetAttribute("Beam") :: string?
		curLbl.Text = "Wearing: " .. (cur and (string.sub(cur, 1, 1) == "#" and string.upper(cur) or string.upper(cur)) or "STANDARD")
		local owns = M.owns(player, "beam_switcher")
		applyB.Text = owns and "[ APPLY COLOR ]" or "[ GET SWITCHER ]"
	end
	for i, hx in ipairs(M.BeamPresets or {}) do
		local c = Color3.fromHex(hx)
		local b = new("TextButton", { Position = UDim2.fromOffset(RX + ((i - 1) % 6) * 46, 22 + math.floor((i - 1) / 6) * 40), Size = UDim2.fromOffset(38, 32),
			BackgroundColor3 = c, AutoButtonColor = false, Text = "", BorderSizePixel = 0, ZIndex = 36 }, area)
		new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
		b.Activated:Connect(function() h, sv_s, sv_v = c:ToHSV(); paint() end)
	end
	-- dragging (mouse and touch). Input positions sit below the top bar; AbsolutePosition does too unless the ScreenGui
	-- ignores the inset, so add the inset back in that case.
	local gui = beamsPage:FindFirstAncestorOfClass("ScreenGui")
	local function local01(o: GuiObject, pos: Vector3): (number, number)
		local inset = (gui and gui.IgnoreGuiInset) and GuiService:GetGuiInset().Y or 0
		local x = (pos.X - o.AbsolutePosition.X) / math.max(1, o.AbsoluteSize.X)
		local y = (pos.Y + inset - o.AbsolutePosition.Y) / math.max(1, o.AbsoluteSize.Y)
		return math.clamp(x, 0, 1), math.clamp(y, 0, 1)
	end
	local drag: string? = nil
	local function feed(pos: Vector3)
		if drag == "sq" then local x, y = local01(sq, pos); sv_s, sv_v = x, 1 - y
		elseif drag == "hue" then local _, y = local01(hb, pos); h = math.min(y, 0.999) end
		paint()
	end
	local function isPress(i: InputObject) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
	sq.InputBegan:Connect(function(i) if isPress(i) then drag = "sq"; feed(i.Position) end end)
	hb.InputBegan:Connect(function(i) if isPress(i) then drag = "hue"; feed(i.Position) end end)
	UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then feed(i.Position) end
	end)
	UIS.InputEnded:Connect(function(i) if isPress(i) then drag = nil end end)
	local function buySwitcher()
		local id = M.Passes.beam_switcher
		if id and id ~= 0 then shop.status.Text = "Contacting payment server..."; MPS:PromptGamePassPurchase(player, id); task.delay(2, function() shop.status.Text = "Ready." end) end
	end
	applyB.Activated:Connect(function()
		if not M.owns(player, "beam_switcher") then buySwitcher(); return end
		equipRE:FireServer("beam", "#" .. color():ToHex())
		shop.status.Text = "Beam colour applied."
		task.delay(1.5, function() shop.status.Text = "Ready." end)
	end)
	stdB.Activated:Connect(function()
		equipRE:FireServer("beam", nil)
		shop.status.Text = "Back to the standard beam."
		task.delay(1.5, function() shop.status.Text = "Ready." end)
	end)
	player:GetAttributeChangedSignal("Beam"):Connect(paint)
	player:GetAttributeChangedSignal("Pass_beam_switcher"):Connect(paint)
	player:GetAttributeChangedSignal("Pass_vip"):Connect(paint)
	paint()
end
]==] .. s:sub(e2 + 1)
local function rep(old, new)
	local x, y = s:find(old, 1, true)
	assert(x, "anchor not found: " .. old:sub(1, 60))
	assert(not s:find(old, y + 1, true), "anchor not unique: " .. old:sub(1, 60))
	s = s:sub(1, x - 1) .. new .. s:sub(y + 1)
end
rep([[itemRow(perksPage, 104, 64, "vip", "VIP", "Animated gold crown tag, sparkles and a [VIP] chat tag.", function(a)]],
 [[itemRow(perksPage, 104, 64, "vip", "VIP BUNDLE", "Crown + [VIP] tag, Flashlight Color Switcher, Freddle Buddy, Xmas Tree skin and a free Chica's Cupcake every night.", function(a)   -- u135]])
rep([[		for _, b in ipairs({ "red", "green", "purple", "gold" }) do
			local c = M.Beams[b]
			table.insert(out, { id = b, name = string.upper(c.name) .. " BEAM", color = c.color, owned = M.owns(player, "beam_" .. b), on = cur == b,
				equip = function() equipRE:FireServer("beam", b) end, shop = function() cosWin.close(); shop.open(); showTab("beams") end })
		end]], [[		-- u135: one entry for the Flashlight Color Switcher; it opens the colour picker (SHOP.EXE > BEAMS)
		local cb = cur and M.Beams[cur]
		local function toPicker() cosWin.close(); shop.open(); showTab("beams") end
		table.insert(out, { id = "custom", name = cb and ("COLOR " .. (string.sub(cur, 1, 1) == "#" and string.upper(cur) or string.upper(cb.name))) or "PICK ANY COLOR",
			color = cb and cb.color or AMBER, owned = M.owns(player, "beam_switcher"), on = false, equip = toPicker, shop = toPicker })]])
-- the switcher row: OWNED shows as PICK COLOR (the picker is right under it)
rep([[		if M.owns(player, r.key) then
			if r.kind == "beam" or r.kind == "uniform" then]], [[		if M.owns(player, r.key) then
			if r.kind == "switcher" then   -- u135
				txt, col = "OWNED", AMBER
			elseif r.kind == "beam" or r.kind == "uniform" then]])
lc.Source = s
return "ok " .. #s

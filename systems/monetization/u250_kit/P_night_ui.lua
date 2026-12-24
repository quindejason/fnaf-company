return {
{ at = "SP", name = "ReviveWindow",
	{ [[local prices: { [number]: number } = {}]], [[-- u250 (Brady: "ppl love revive as animatronic"): three to choose from, cheapest first. ReplicatedStorage.KnockoutItems.
local K = require(RS:WaitForChild("KnockoutItems")) :: any
K.fetch()
local previews = RS:WaitForChild("RevivePreviews", 10)
type Way = { kind: string, sub: string, card: any, row: any }
local WAYS: { Way } = {
	{ kind = "glamrock", sub = "Punch out the animatronics.", card = nil, row = nil },
	{ kind = "golden", sub = "Hunt the survivors.", card = nil, row = nil },
	{ kind = "shadow", sub = "Vanish. Then hunt.", card = nil, row = nil },
}
local prices: { [number]: number } = {}]] },
	{ [[local asking = false
local function useOr(]], [[local function wayPrice(kind: string): string
	return chipText(kind, if kind == "golden" then priceText(GFC and GFC.PRODUCT_ID, GFC and GFC.PRICE_FALLBACK) else "R$" .. K.price(kind))
end
local function wayOpen(kind: string): boolean   -- offered: on sale, or one is saved
	if kind == "golden" then return GFC ~= nil and (GFC.PRODUCT_ID or 0) ~= 0 end
	return saved(kind) > 0 or K.onSale(kind)
end
local asking = false
local function useOr(]] },
	{ [[local gfRow = row(3, "GOLDEN FREDDY", "box_gold")
gfRow.title.TextColor3 = FC.GOLD_HI
]], [[for i, w in ipairs(WAYS) do
	w.row = row(2 + i, K.KINDS[w.kind].title, "box_gold")
	w.row.title.TextColor3 = K.KINDS[w.kind].color
end
]] },
	{ [[gfRow.btn.Activated:Connect(function() if gfRow.ready and GFC then useOr("golden", function() buy(GFC.PRODUCT_ID) end) end end)]],
	  [[local function buyWay(kind: string) useOr(kind, function() buy(if kind == "golden" then GFC.PRODUCT_ID else K.IDS[kind]) end) end
for _, w in ipairs(WAYS) do w.row.btn.Activated:Connect(function() if w.row.ready then buyWay(w.kind) end end) end]] },
	{ [[local SPLASH_TIME = 5
local SW, SH = 760, 330]], [[local SPLASH_TIME = 7   -- u250: was 5 for two choices, now there are four
local SW, SH = 984, 440
local CW, CH = 234, 262]] },
	{ [[Size = UDim2.new(1, 0, 0, 150), BackgroundTransparency = 1, ZIndex = 21 }, splash)]], [[Size = UDim2.new(1, 0, 0, CH), BackgroundTransparency = 1, ZIndex = 21 }, splash)]] },
	{ [[	Padding = UDim.new(0, 20), SortOrder = Enum.SortOrder.LayoutOrder }, cardsF)]], [[	Padding = UDim.new(0, 16), SortOrder = Enum.SortOrder.LayoutOrder }, cardsF)]] },
	{ [[local function card(order: number, title: string, sub: string, chipSkin: string, titleCol: Color3): Card
	local b = new("ImageButton", { Size = UDim2.fromOffset(370, 150),]], [[local function card(order: number, title: string, sub: string, chipSkin: string, titleCol: Color3, preview: Instance?): Card
	local b = new("ImageButton", { Size = UDim2.fromOffset(CW, CH),]] },
	{ [[	Faz.text({ Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 18), Text = title, FontFace = FF.PIX, TextSize = 16,
		TextColor3 = titleCol,]], [[	-- u250: who you come back as, head and shoulders (you, for Second Shift)
	local well = Faz.art(b, UDim2.new(0.5, 0, 0, 10), UDim2.fromOffset(CW - 20, 126), 23, "box_well", 2)
	well.AnchorPoint = Vector2.new(0.5, 0)
	if preview then
		local vf = new("ViewportFrame", { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, ZIndex = 24,
			Ambient = Color3.fromRGB(110, 104, 120), LightColor = Color3.fromRGB(255, 244, 225), LightDirection = Vector3.new(-0.5, -0.6, 1) }, well)
		local m = preview:Clone() :: Model
		m:PivotTo(CFrame.new()); m.Parent = vf
		local h, eye = m:FindFirstChild("Head", true), m:FindFirstChild("RIG_Glamrock_Freddy_EmissiveEye", true)   -- Glamrock is one mesh: no Head part
		local at = if h and h:IsA("BasePart") then h.Position elseif eye and eye:IsA("BasePart") then eye.Position else m:GetBoundingBox().Position
		local k = if h and h:IsA("BasePart") then math.max(h.Size.X, h.Size.Y) else 3
		vf.CurrentCamera = new("Camera", { FieldOfView = 34, CFrame = CFrame.lookAt(at + Vector3.new(-k * 0.55, k * 0.02, -k * 2.75), at - Vector3.new(0, k * 0.18, 0)) }, vf)
	else
		new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromOffset(114, 114), BackgroundTransparency = 1, ZIndex = 24,
			Image = "rbxthumb://type=AvatarBust&id=" .. math.max(player.UserId, 1) .. "&w=150&h=150" }, well)
	end
	Faz.text({ Position = UDim2.fromOffset(0, 146), Size = UDim2.new(1, 0, 0, 14), Text = title, FontFace = FF.PIX, TextSize = 12,
		TextColor3 = titleCol,]] },
	{ [[	local s = Faz.text({ Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 0, 38), Text = sub, FontFace = FF.MONO_R, TextSize = 15,]],
	  [[	local s = Faz.text({ Position = UDim2.fromOffset(12, 167), Size = UDim2.new(1, -24, 0, 38), Text = sub, FontFace = FF.MONO_R, TextSize = 14,]] },
	{ [[local gfCard = card(2, "REVIVE AS ANIMATRONIC", "Come back as Golden Freddy and hunt the survivors.", "box_gold", FC.GOLD_HI)]],
	  [[for i, w in ipairs(WAYS) do
	local src = if w.kind == "glamrock" then RS:FindFirstChild("FriendlyFreddy") else previews and previews:FindFirstChild(w.kind)
	w.card = card(1 + i, K.KINDS[w.kind].title, w.sub, "box_gold", K.KINDS[w.kind].color, src)
end]] },
	{ [[Position = UDim2.new(0.5, 0, 0, 268), Size = UDim2.fromOffset(560, 12),]], [[Position = UDim2.new(0.5, 0, 0, 378), Size = UDim2.fromOffset(560, 12),]] },
	{ [[Faz.text({ Position = UDim2.fromOffset(0, 292),]], [[Faz.text({ Position = UDim2.fromOffset(0, 402),]] },
	{ [[gfCard.btn.Activated:Connect(function() if splashOn and gfCard.ready and GFC then useOr("golden", function() buy(GFC.PRODUCT_ID) end); endSplash(true) end end)]],
	  [[for _, w in ipairs(WAYS) do w.card.btn.Activated:Connect(function() if splashOn and w.card.ready then buyWay(w.kind); endSplash(true) end end) end]] },
	{ [[local function endSplash(instant: boolean)
	if not splashOn then return end
	splashOn = false]], [[local under: { GuiObject } = {}   -- u250: the taller splash reaches SPECTATE.EXE, so that waits behind it
local function hideUnder(on: boolean)
	for _, o in ipairs(under) do o.Visible = true end
	table.clear(under)
	local sp = on and player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("SpectateUI")
	if not sp then return end
	for _, o in ipairs(sp:GetChildren()) do if o:IsA("GuiObject") and o.Visible then o.Visible = false; table.insert(under, o) end end
end
local function endSplash(instant: boolean)
	if not splashOn then return end
	splashOn = false
	hideUnder(false)]] },
	{ [[local function startSplash()
	splashOn = true]], [[local function startSplash()
	splashOn = true
	task.delay(0.2, function() if splashOn then hideUnder(true) end end)]] },
	{ [[	local canGF = base and GFC ~= nil and (GFC.PRODUCT_ID or 0) ~= 0]], [[	local nWays, hunt = 0, false
	if base then
		hunt = survivorsLeft() or (RunService:IsStudio() and workspace:GetAttribute("GF_StudioTest") == true)
		for _, w in ipairs(WAYS) do if wayOpen(w.kind) and (hunt or w.kind == "golden") then nWays += 1 end end
	end
	local canGF = nWays > 0]] },
	{ [[			gfCard.btn.Visible = canGF
]], "" },
	{ [[			if canGF then
				local hunt = survivorsLeft() or (RunService:IsStudio() and workspace:GetAttribute("GF_StudioTest") == true)
				gfCard.sub.Text = hunt and "Come back as Golden Freddy and hunt the survivors." or "Nobody left alive to hunt."
				paintCard(gfCard, hunt, hunt and chipText("golden", priceText(GFC.PRODUCT_ID, GFC.PRICE_FALLBACK)) or "--")
			end]], [[			for _, w in ipairs(WAYS) do
				w.card.btn.Visible = canGF and wayOpen(w.kind) and (hunt or w.kind == "golden")   -- nobody left: one greyed out, not three
				w.card.sub.Text = hunt and w.sub or "Nobody left alive."
				paintCard(w.card, hunt, hunt and wayPrice(w.kind) or "--")
			end]] },
	{ [[	gfRow.btn.Visible = canGF
	local nRows = (canSelf and 1 or 0) + (canTeam and 1 or 0) + (canGF and 1 or 0)]], [[	for _, w in ipairs(WAYS) do w.row.btn.Visible = canGF and wayOpen(w.kind) and (hunt or w.kind == "golden") end
	local nRows = (canSelf and 1 or 0) + (canTeam and 1 or 0) + nWays]] },
	{ [[			local hunt = survivorsLeft() or (RunService:IsStudio() and workspace:GetAttribute("GF_StudioTest") == true)
			gfRow.sub.Text = hunt and "Come back as him. Hunt them." or "Nobody left alive to hunt"
			paint(gfRow, hunt, hunt and chipText("golden", priceText(GFC.PRODUCT_ID, GFC.PRICE_FALLBACK)) or "--")
			local pulse = 0.5 + 0.5 * math.sin(os.clock() * 3)
			gfRow.title.TextColor3 = hunt and FC.GOLD:Lerp(FC.GOLD_HI, pulse) or FC.PHOS_DIM]], [[			for _, w in ipairs(WAYS) do
				w.row.sub.Text = hunt and w.sub or "Nobody left alive"
				paint(w.row, hunt, hunt and wayPrice(w.kind) or "--")
				w.row.title.TextColor3 = hunt and K.KINDS[w.kind].color or FC.PHOS_DIM
			end]] },
},
{ at = "SP", name = "CombatClient",
	{ [[count = function() return player:GetAttribute("Pass_motion_radar") and 1 or 0 end },
}]], [[count = function() return player:GetAttribute("Pass_motion_radar") and 1 or 0 end },
	-- u250 (24 Dec 2026, Brady): KnockoutGear. Click sets the Punch Box down / presses the Shutdown Remote.
	{ id = "punchbox", name = "Punch Box", tag = "BOX", col = Color3.fromRGB(255, 90, 80), count = function() return tool("punchbox") end },
	{ id = "shutdown", name = "Shutdown Remote", tag = "OFF", col = Color3.fromRGB(120, 220, 255), count = function() return tool("shutdown") end },
}
local MODEL_OF: { [string]: string } = { cupcake = "CupcakeCompanion", friendly = "FriendlyFreddyFigure", freddymask = "FreddyMask", plush = "FredbearPlush",
	radar = "MotionRadarModel", punchbox = "PunchBoxModel", shutdown = "ShutdownRemoteModel" }   -- items whose icon is their 3D model
local gearUseT = -10
local function shutdownLeft(): number return math.max(0, ((workspace:GetAttribute("ShutdownReadyAt") :: number?) or 0) - workspace:GetServerTimeNow()) end]] },
	-- u250: on a phone the list now wraps into columns, so a long one stays above the thumbstick (the USE button shows what you hold)
	{ [[		col.Position = UDim2.fromOffset(math.floor(18 * S), top)]], [[		col.Position = UDim2.fromOffset(math.floor(18 * S), top)
		col.Size = UDim2.fromOffset(280, math.max((v.Y - 88 - top) / invScale.Scale, 96))]] },
	{ [[Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, col)
type SlotUi]], [[Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Wraps = invTouch }, col)
type SlotUi]] },
	{ [[local row = new("Frame", { Size = UDim2.fromOffset(280, 46), BackgroundTransparency = 1, LayoutOrder = i, Visible = false }, col)]],
	  [[local row = new("Frame", { Size = UDim2.fromOffset(invTouch and 46 or 280, 46), BackgroundTransparency = 1, LayoutOrder = i, Visible = false }, col)]] },
	{ [[	local any = false
	local show = alive() and not player:GetAttribute("WatchingTape")]], [[	local any = false
	local nShown = 0
	for _, u in pairs(slotUi) do if u.row.Visible then nShown += 1 end end
	local oneColumn = not invTouch or nShown * 49 <= col.Size.Y.Offset
	local show = alive() and not player:GetAttribute("WatchingTape")]] },
	{ [[			u.tag.Visible = on
]], [[			u.tag.Visible = on and oneColumn
]] },
	{ [[	helpRow.Visible = any
	handsRow.Visible = any and equipped == "none"]], [[	helpRow.Visible = any and not invTouch
	handsRow.Visible = any and equipped == "none" and not invTouch]] },
	{ [[	elseif id == "plush" and not busy() then plushRelease()   -- u116]], [[	elseif (id == "punchbox" or id == "shutdown") and not busy() and os.clock() - gearUseT > 0.7 then   -- u250
		local r = RS:FindFirstChild("KnockoutRemotes")
		local ev = r and r:FindFirstChild("Use")
		if ev and ev:IsA("RemoteEvent") then gearUseT = os.clock(); ev:FireServer(id) end
	elseif id == "plush" and not busy() then plushRelease()   -- u116]] },
	{ [[local VM_SHAPES: { [string]: () -> () } = {]], [[local function vmClone(name: string, scale: number, turn: CFrame, skip: { [string]: boolean }?)   -- u250
	local src = RS:FindFirstChild(name)
	if not (src and src:IsA("Model")) then return end
	local m = src:Clone()
	m:ScaleTo(m:GetScale() * scale); m:PivotTo(turn)
	for _, p in ipairs(m:GetChildren()) do
		if p:IsA("BasePart") and not (skip and skip[p.Name]) then
			p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Parent = itemVm
		end
	end
	m:Destroy()
end
local VM_SHAPES: { [string]: () -> () } = {
	punchbox = function() vmClone("PunchBoxModel", 0.4, CFrame.new(0, -0.1, 0) * CFrame.Angles(math.rad(6), math.rad(155), 0), { Glove = true, Spring = true }) end,
	shutdown = function() vmClone("ShutdownRemoteModel", 0.78, CFrame.new(0, 0.1, 0) * CFrame.Angles(math.rad(-14), math.rad(-12), 0)) end,]] },
	{ [[		itemVm.PrimaryPart = first
		vmBuilt = id]], [[		itemVm.PrimaryPart = first
		if MODEL_OF[id] and (id == "punchbox" or id == "shutdown") then itemVm.PrimaryPart = nil; itemVm.WorldPivot = CFrame.new() end   -- u250
		vmBuilt = id]] },
	{ [[	if id == "plush" and #squishBase > 0 then
		local s = plushSquish()]], [[	if id == "punchbox" or id == "shutdown" then   -- u250: a push forward; the remote's button goes down with the thumb
		local f = (os.clock() - gearUseT) / 0.4
		if f < 1 then
			local w = math.sin(f * math.pi)
			held = held * (if id == "shutdown" then CFrame.new(0.15 * w, 0.22 * w, -0.25 * w) * CFrame.Angles(math.rad(-9) * w, 0, 0) else CFrame.new(0, -0.3 * w, -0.8 * w))
		end
		itemVm:PivotTo(cam.CFrame * held)
		local btn = itemVm:FindFirstChild("Button")
		if btn and btn:IsA("BasePart") and f < 1 then btn.CFrame += (cam.CFrame.LookVector * 0.05 * math.sin(math.min(f * 2, 1) * math.pi)) end
		return
	end
	if id == "plush" and #squishBase > 0 then
		local s = plushSquish()]] },
	{ [[local slotUi: { [string]: SlotUi } = {}]], [[local slotUi: { [string]: SlotUi } = {}
local slotView: { [string]: ViewportFrame } = {}   -- u250: the 3D icons, also shown on a phone's USE button]] },
	{ [[	if sl.id == "cupcake" or sl.id == "friendly" or sl.id == "freddymask" or sl.id == "plush" or sl.id == "radar" then]], [[	if MODEL_OF[sl.id] then]] },
	{ [[RS:FindFirstChild(if sl.id == "friendly" then "FriendlyFreddyFigure" elseif sl.id == "freddymask" then "FreddyMask" elseif sl.id == "plush" then "FredbearPlush" elseif sl.id == "radar" then "MotionRadarModel" else "CupcakeCompanion")]],
	  [[RS:FindFirstChild(MODEL_OF[sl.id])]] },
	{ [[			cam.Parent = vf; vf.CurrentCamera = cam
			vf.Parent = box]], [[			if sl.id == "punchbox" or sl.id == "shutdown" then   -- u250: seen a little from above and the side
				for _, n in ipairs({ "Glove", "Spring" }) do local g = m:FindFirstChild(n); if g then g:Destroy() end end
				local c, z = m:GetBoundingBox()
				local from = if sl.id == "punchbox" then Vector3.new(-0.55, 0.5, -1) else Vector3.new(0.35, 0.1, 1)
				cam.CFrame = CFrame.lookAt(c.Position + from.Unit * z.Magnitude * 1.75, c.Position)
			end
			cam.Parent = vf; vf.CurrentCamera = cam
			slotView[sl.id] = vf
			vf.Parent = box]] },
	{ [[u.n.Text = l > 0 and (math.ceil(l) .. "s") or "" end   -- u116]], [[u.n.Text = l > 0 and (math.ceil(l) .. "s") or "" end   -- u116
			if sl.id == "shutdown" and shutdownLeft() > 0 then u.n.Text = math.ceil(shutdownLeft()) .. "s" end   -- u250]] },
	{ [[	task.spawn(function()
		while true do
			local list = owned()
			use.Visible]], [[	local useView: ViewportFrame? = nil
	local useViewId = ""
	task.spawn(function()
		while true do
			local list = owned()
			use.Visible]] },
	{ [[			if cur then Icons.set(useIcon, cur.id) end]], [[			if cur then Icons.set(useIcon, cur.id) end
			local vid = if cur and slotView[cur.id] then cur.id else ""   -- u250: 3D items show themselves, not a question mark
			if vid ~= useViewId then
				useViewId = vid
				if useView then useView:Destroy(); useView = nil end
				if vid ~= "" then
					local v = slotView[vid]:Clone(); v.CurrentCamera = v:FindFirstChildOfClass("Camera"); v.ZIndex = use.ZIndex + 2
					v.Size = UDim2.fromScale(0.72, 0.72); v.Parent = use; useView = v
				end
			end
			if vid ~= "" then useIcon.Visible = false end]] },
},
{ at = "SP", name = "HeldItemsWorld",
	{ [[	grenade = function()
		local m = Instance.new("Model")]], [[	-- u250: the Punch Box (lid shut) and the Shutdown Remote
	punchbox = function()
		local m = fromTemplate("PunchBoxModel", 0.42)()
		if m then for _, n in ipairs({ "Glove", "Spring" }) do local g = m:FindFirstChild(n); if g then g:Destroy() end end end
		return m
	end,
	shutdown = fromTemplate("ShutdownRemoteModel", 0.75, CFrame.Angles(0, math.pi, 0)),
	grenade = function()
		local m = Instance.new("Model")]] },
},
{ at = "SP", name = "SupplyTerminal",
	{ [[-- u152: things that help you play only, Friendly Freddy first]], [[-- u250 (Brady): the things that knock animatronics out, and the packs. Prices from Roblox; an offer that isn't on sale is not listed
local K = require(RS:WaitForChild("KnockoutItems")) :: any
K.fetch()
local function koEntry(key: string, name: string, desc: string, state: string, preview: string, alt: string?): any
	return { key = "robux:" .. key, kind = "robux", id = "ko", ko = key, alt = alt, name = name, desc = desc, state = state, price = nil, robux = K.price(key), preview = preview }
end
local function nSaved(kind: string): number return (player:GetAttribute("Saved_" .. kind) :: number?) or 0 end
-- u152: things that help you play only, Friendly Freddy first]] },
	{ [[	local noRevives = workspace:GetAttribute("Difficulty") == "nightmare"   -- NIGHTMARE sells no revives
	if not noRevives]], [[	if K.onSale("ko_kit") then
		table.insert(out, koEntry("ko_kit", "KNOCKOUT KIT", "1 Friendly Freddy, 3 Punch Boxes, 1 Shutdown Remote. ENDLESS: remote only.",
			"ONE BY ONE R$" .. (friendlyPrice + K.price("punchbox3") + K.price("shutdown")), "FreddyStandModel"))
	end
	if K.onSale("punchbox") then
		table.insert(out, koEntry("punchbox", "PUNCH BOX", "Set it down. The first animatronic to come near gets knocked out. Not in ENDLESS.", "HELD: " .. nSaved("punchbox"),
			"PunchBoxModel", if K.onSale("punchbox3") then "punchbox3" else nil))
	end
	if K.onSale("shutdown") then
		table.insert(out, koEntry("shutdown", "SHUTDOWN REMOTE", string.format("Every animatronic drops for %d seconds. Works in ENDLESS too.", K.SHUTDOWN.KO), "HELD: " .. nSaved("shutdown"), "ShutdownRemoteModel"))
	end
	local noRevives = workspace:GetAttribute("Difficulty") == "nightmare"   -- NIGHTMARE sells no revives
	if not noRevives and K.onSale("monster_pack") then
		table.insert(out, koEntry("monster_pack", "MONSTER PACK", "Come back as Golden Freddy, Shadow Freddy and Glamrock Freddy, once each. Saved until you go down.",
			"ONE BY ONE R$" .. (K.price("shadow") + K.price("glamrock") + 149), "RevivePreviews"))
	end
	if not noRevives]] },
	{ [[			local m = src:Clone(); m:PivotTo(CFrame.new()); m.Parent = vf]], [[			if src:IsA("Folder") then src = src:FindFirstChild("shadow") or src end   -- u250: the Monster Pack shows Shadow Freddy
			local m = src:Clone(); m:PivotTo(CFrame.new()); m.Parent = vf
			for _, n in ipairs({ "Glove", "Spring" }) do local g = m:FindFirstChild(n); if g and (e :: any).ko then g:Destroy() end end
			if (e :: any).ko == "ko_kit" then   -- Freddy with a box and a remote beside him
				m:ClearAllChildren()
				local function put(name: string, scale: number, cf: CFrame)
					local t = RS:FindFirstChild(name)
					if not t then return end
					local c = t:Clone(); c:ScaleTo(c:GetScale() * scale); c:PivotTo(cf); c.Parent = m
					for _, n in ipairs({ "Glove", "Spring" }) do local g = c:FindFirstChild(n); if g then g:Destroy() end end
				end
				put("FriendlyFreddyFigure", 1.2, CFrame.new(0, 0, 0.3)); put("PunchBoxModel", 0.42, CFrame.new(0.75, 0, -0.5) * CFrame.Angles(0, -0.4, 0))
				put("ShutdownRemoteModel", 0.62, CFrame.new(-0.75, 0.45, -0.4) * CFrame.Angles(0, math.pi + 0.3, 0))
			end]] },
	{ [[			elseif (e :: any).preview then   -- u116: centre]], [[			elseif (e :: any).ko then   -- u250
				local h = m:FindFirstChild("Head", true)
				if h and h:IsA("BasePart") then
					local k = math.max(h.Size.X, h.Size.Y)
					vf.CurrentCamera.CFrame = CFrame.lookAt(h.Position + Vector3.new(-k * 0.5, 0, -k * 2.6), h.Position - Vector3.new(0, k * 0.12, 0))
				else
					local c, sz = m:GetBoundingBox()
					local from = if (e :: any).ko == "shutdown" then Vector3.new(0.4, 0.15, 1) elseif (e :: any).ko == "ko_kit" then Vector3.new(0, 0.18, -1) else Vector3.new(-0.55, 0.5, -1)
					vf.CurrentCamera.CFrame = CFrame.lookAt(c.Position + from.Unit * sz.Magnitude * 1.7, c.Position)
				end
			elseif (e :: any).preview then   -- u116: centre]] },
	{ [[		b.MouseEnter:Connect(function() Faz.skin(b, "box_amber_hover") end)
		b.MouseLeave:Connect(function() Faz.skin(b, "box_gold") end)]], [[		b.MouseEnter:Connect(function() Faz.skin(b, "box_amber_hover") end)
		b.MouseLeave:Connect(function() Faz.skin(b, "box_gold") end)
		local BH = 36
		if require(RS:WaitForChild("TouchLayout")).touch then   -- u250: this window is scaled to half on a phone, so its buttons were 20 px tall
			BH = 64; b.Size = UDim2.new(b.Size.X.Scale, b.Size.X.Offset, 0, BH)
			local big = b:FindFirstChildWhichIsA("TextLabel"); if big then big.TextSize = 16 end
		end
		local altKey = (e :: any).alt   -- u250: a second button, three at once
		if altKey then
			b.AnchorPoint = Vector2.new(0, 1); b.Position = UDim2.new(0, 8, 1, -8); b.Size = UDim2.new(0.5, -11, 0, BH)
			local lbl = b:FindFirstChildWhichIsA("TextLabel")
			if lbl then lbl.Text = "1  R$" .. e.robux end
			local b2 = b:Clone()
			b2.AnchorPoint = Vector2.new(1, 1); b2.Position = UDim2.new(1, -8, 1, -8)
			local l2 = b2:FindFirstChildWhichIsA("TextLabel")
			if l2 then l2.Text = "3  R$" .. K.price(altKey) end
			b2.Parent = card
			b2.MouseEnter:Connect(function() Faz.skin(b2, "box_amber_hover") end)
			b2.MouseLeave:Connect(function() Faz.skin(b2, "box_gold") end)
			b2.Activated:Connect(function() sfx("arm"); MPS:PromptProductPurchase(player, K.IDS[altKey]) end)
		end]] },
	{ [[			elseif e.id == "friendly" and FRIENDLY_ID then MPS:PromptProductPurchase(player, FRIENDLY_ID)   -- u108]], [[			elseif (e :: any).ko then MPS:PromptProductPurchase(player, K.IDS[(e :: any).ko])   -- u250
			elseif e.id == "friendly" and FRIENDLY_ID then MPS:PromptProductPurchase(player, FRIENDLY_ID)   -- u108]] },
},
}

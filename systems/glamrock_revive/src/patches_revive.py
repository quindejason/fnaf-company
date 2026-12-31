W="../places/dump/N1_v513/StarterPlayer.StarterPlayerScripts.ReviveWindow.luau"
S=open(W,encoding="utf8",newline="").read()
def between(a,b):
    i=S.index(a); j=S.index(b,i); return S[i:j]
advert=between('local gfCard = card(2,','-- the 5 s bar')
setad=between('-- u259: show or hide the advert;','local function endSplash(')
clicks=between('selfCard.btn.Activated:Connect(','local folded = false')
loop=S[S.index('	local canGF = base and GFC ~= nil'):S.index("		-- the night's clock, when everyone is down")]
REVIVE_REST=[
(advert,'''-- u259: a column holds each animatronic's card with its permanent pass's advert button under it
local AD_H = 74   -- how much taller the splash is while an advert shows
for i, a in ipairs(ANIM) do
	a.col = new("Frame", { Size = UDim2.fromOffset(300, 150), BackgroundTransparency = 1, LayoutOrder = 1 + i, ZIndex = 21 }, cardsF)
	a.card = card(1, a.name, a.desc, "box_gold", a.roleCol, a.icon, a.role)
	a.card.btn.Parent = a.col
	local b = new("ImageButton", { Name = "Permanent", Position = UDim2.fromOffset(0, 160), Size = UDim2.fromOffset(300, 56), BackgroundTransparency = 1,
		Image = Faz.ATLAS, ScaleType = Enum.ScaleType.Slice, SliceScale = 2, ResampleMode = Enum.ResamplerMode.Pixelated, AutoButtonColor = false,
		Visible = false, ZIndex = 22 }, a.col)
	Faz.text({ Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(180, 14), Text = "PERMANENT", FontFace = FF.PIX, TextSize = 12,
		TextColor3 = FC.GOLD_HI, ZIndex = 23 }, b)
	local s = Faz.text({ Position = UDim2.fromOffset(14, 29), Size = UDim2.fromOffset(180, 16), Text = "Free every time you go down",
		FontFace = FF.MONO_R, TextSize = 12, TextColor3 = FC.PHOS_MID, ZIndex = 23 }, b)
	local ch = Faz.art(b, UDim2.new(1, -10, 0.5, 0), UDim2.fromOffset(90, 32), 23, "box_gold", 2)
	ch.AnchorPoint = Vector2.new(1, 0.5)
	local ct = Faz.text({ Size = UDim2.fromScale(1, 1), Text = "R$", FontFace = FF.PIX, TextSize = 12, TextColor3 = FC.DARK,
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 24 }, ch)
	local c: Card = { btn = b, sub = s, chip = ch, chipT = ct, ready = true, hover = false, chipSkin = "box_gold" }
	b.MouseEnter:Connect(function() c.hover = true end)
	b.MouseLeave:Connect(function() c.hover = false end)
	a.ad = c
end
'''),
(setad,'''-- u259: the adverts; the bar and the footer move down to make room for them
local adOn = false
local function setAd(on: boolean)
	if adOn == on then return end
	adOn = on
	local extra = on and AD_H or 0
	splash.Size = UDim2.fromOffset(SW, SH + extra)
	drainBg.Position = UDim2.new(0.5, 0, 0, 268 + extra)
	splashFoot.Position = UDim2.fromOffset(0, 292 + extra)
	if splashOn then splashFit() end
end
'''),
(clicks,'''selfCard.btn.Activated:Connect(function() if splashOn and selfCard.ready then reviveSelf(); endSplash(true) end end)
for _, a in ipairs(ANIM) do
	a.card.btn.Activated:Connect(function() if splashOn and a.card.ready then reviveAs(a); endSplash(true) end end)
	a.ad.btn.Activated:Connect(function() if splashOn then buyPerm(a); endSplash(true) end end)   -- u259
end

'''),
('''	local canSelf = base and (M.Products.revive or 0) ~= 0 and not player:GetAttribute("RevivedThisNight")
''','''	local mySaved = saved("revive")   -- u263: a saved one works even after this night's own revive was used
	local canSelf = base and (M.Products.revive or 0) ~= 0 and (mySaved > 0 or not player:GetAttribute("RevivedThisNight"))
	local selfText = mySaved > 0 and "USE " .. mySaved or priceText(M.Products.revive)
'''),
(loop,'''	-- u108: the REVIVE? splash when you go down, kept up to date while it shows
	local wait = freeWait()
	local hunt = survivorsLeft() or (RunService:IsStudio() and workspace:GetAttribute("GF_StudioTest") == true)
	local anyAnim, anyPerm = false, false
	for _, a in ipairs(ANIM) do
		local mine = owns(a)
		a.can = base and a.id ~= 0 and (mine or saved(a.kind) > 0 or a.onSale)
		a.canPerm = a.can and a.permOnSale and not mine
		a.col.Visible = a.can
		a.ad.btn.Visible = a.canPerm
		anyAnim = anyAnim or a.can
		anyPerm = anyPerm or a.canPerm
	end
	-- what the button says: nobody left / the wait after a run / FREE (pass) / USE n (saved) / the price
	local function animState(a: Anim): (boolean, string)
		if not hunt then return false, "--" end
		if owns(a) then return wait == 0, wait > 0 and wait .. "s" or "FREE" end
		local n = saved(a.kind)
		return true, n > 0 and "USE " .. n or priceText(a.id, a.fallback)
	end
	setAd(anyPerm)
	if dead and not wasDead and (canSelf or anyAnim) then startSplash() end
	wasDead = dead
	if splashOn then
		if not (canSelf or anyAnim) then
			endSplash(true)
		else
			selfCard.btn.Visible = canSelf
			if canSelf then paintCard(selfCard, true, selfText) end
			for _, a in ipairs(ANIM) do
				if a.can then
					a.card.sub.Text = hunt and a.desc or "Nobody left alive."
					paintCard(a.card, animState(a))
				end
				if a.canPerm then paintCard(a.ad, true, priceText(M.Passes[a.passKey], KR.PERM_FALLBACK)) end
			end
		end
	end
	selfRow.btn.Visible = canSelf
	teamRow.btn.Visible = canTeam
	local nRows = (canSelf and 1 or 0) + (canTeam and 1 or 0)
	for _, a in ipairs(ANIM) do
		a.row.btn.Visible = a.can
		local showPerm = a.canPerm and not TL.touch   -- a phone has no room for them; the splash already showed the passes
		a.perm.btn.Visible = showPerm
		nRows += (a.can and 1 or 0) + (showPerm and 1 or 0)
	end
	local show = nRows > 0
	if splashOn then show = false end   -- u108: the splash carries the offers for its 5 s; REVIVE.EXE powers on after it
	if show and not open then Faz.powerOn(win) end
	open = show
	root.Visible = show
	if show then
		-- rows
		if canSelf then
			selfRow.sub.Text = mySaved > 0 and "Saved on your account" or "Get back up yourself"
			paint(selfRow, true, selfText)
		end
		if canTeam then
			teamDown = othersDown + 1
			teamRow.sub.Text = string.format("Bring back all %d who are down", teamDown)
			paint(teamRow, true, priceText(M.Products[teamKey(teamDown)]))
		end
		for _, a in ipairs(ANIM) do
			if a.can then
				a.row.sub.Text = (not hunt and "Nobody left alive") or (not owns(a) and saved(a.kind) > 0 and "Saved on your account") or a.sub
				paint(a.row, animState(a))
				a.row.title.TextColor3 = hunt and a.roleCol or FC.PHOS_DIM
			end
			if a.canPerm then paint(a.perm, true, priceText(M.Passes[a.passKey], KR.PERM_FALLBACK)) end
		end
'''),
("""	splashOn = false
	if splashConn then splashConn:Disconnect(); splashConn = nil end
""","""	splashOn = false
	if splashConn then splashConn:Disconnect(); splashConn = nil end
	specWindow(true)
"""),
("""local function endSplash(instant: boolean)
""","""local function specWindow(on: boolean)   -- u263: SPECTATE.EXE slid in behind the bottom of the splash; it waits until the splash is gone
	local pg = player:FindFirstChild("PlayerGui")
	local sg = pg and pg:FindFirstChild("SpectateUI")
	for _, w in ipairs(sg and sg:GetChildren() or {}) do
		if w:IsA("GuiObject") and w.AnchorPoint == Vector2.new(0.5, 1) then w.Visible = on end
	end
end
local function endSplash(instant: boolean)
"""),
("""		if f <= 0 then endSplash(false) end
""","""		specWindow(false)
		if f <= 0 then endSplash(false) end
"""),
]

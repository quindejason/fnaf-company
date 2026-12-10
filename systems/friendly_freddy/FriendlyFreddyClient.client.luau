--!strict
-- FriendlyFreddyClient (LocalScript, StarterPlayerScripts; the SAME file in Nights 1-3). u97, 10 Dec 2026, Stark's Claude
-- (Friendly Animatronic thread). Draws every Friendly Freddy; all gameplay is in ServerScriptService.FriendlyFreddyService.
--   * The server's ReplicatedStorage.FriendlyFreddies.<userId> holds only attributes (P feet position, H heading, V velocity,
--     State, ActAt server time the state began, Style punch style, Look point, Spawn, Target ObjectValue). Here each one
--     gets a local copy of the full-size Glamrock rig (ReplicatedStorage.FriendlyFreddy), smoothed between updates and
--     animated by ReplicatedStorage.FriendlyFreddyAnimator (planted-feet walk / jog / run, head look, wind-up, punch with
--     the fist driven onto the enemy's head as THIS screen draws it, cheer, wave). Nothing is solid.
--   * Setting him down (State "grow", 3 s): the action figure is tossed from the owner's hand onto the floor, glows and
--     sparkles, grows to full size with a springy overshoot, a flash, then powers on and waves "hi".
--   * Punch (FriendlyRemotes.Fx "hit"): yellow sparks, a flash and a "POW!" on the enemy's head, the hit sounds, and a small
--     camera shake for anyone close; as it hits the floor a boxing bell rings "ding-ding-ding" for about a second (Stark,
--     10 Dec 2026: keep the hit sound, add victory bells). The knockout itself (fall, dizzy stars, get up) is drawn by each
--     animatronic's own renderer through ReplicatedStorage.KnockoutPose.
--   * His team sees him through walls (Stark, 10 Dec 2026): a gold Highlight (AlwaysOnTop) and a "Glamrock Freddy" tag over
--     his head, shown to every survivor; Golden Freddy's player (attribute GoldenFreddy) sees neither. The tag is a 2D label
--     in PlayerGui.FreddyTags placed over his head every frame (an AlwaysOnTop BillboardGui does not show in this game).
--   * Speech bubbles: hello, after a knockout, goodbye. Footsteps on every footfall.
--   * In hand: while the local attribute HeldItem is "friendly" (CombatClient), a small figure
--     (ReplicatedStorage.FriendlyFreddyFigure) shows low on the left of the view, like the other held items.
--   * State "bye" (night over / owner left): a wave, then he shrinks away in a puff of sparkles.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local Anim = require(RS:WaitForChild("FriendlyFreddyAnimator")) :: any
local template = RS:WaitForChild("FriendlyFreddy") :: Model
local folder = RS:WaitForChild("FriendlyFreddies")
local remotes = RS:WaitForChild("FriendlyRemotes")
local fxRE = remotes:WaitForChild("Fx") :: RemoteEvent

local FULL_H = (template:GetAttribute("Height") :: number?) or 10.17
local FIG_H = 1.2                        -- the action figure (without its stand)
local FIG_K = FIG_H / FULL_H
local GROW = { toss = 0.45, glow = 1.05, grow = 2.35, done = 3.0 }
local SND = {
	step = "rbxassetid://9118242144",     -- the animatronics' footstep
	hit = "rbxassetid://82235785832022",  -- CombatSounds.FreddyHit
	clang = "rbxassetid://9119072660",    -- CombatSounds.Clang
	swing = "rbxassetid://9120972444",    -- CombatSounds.Swing
	whoosh = "rbxassetid://118114948474571", -- HubSounds.WarpWhoosh
	arrive = "rbxassetid://130845581077634", -- HubSounds.WarpArrive
	zap = "rbxassetid://9114237705",      -- HubSounds.ArcZap
	servo = "rbxassetid://9118941971",    -- servo whirr (FoxyView)
	bell = "rbxassetid://6810760581",     -- boxing bell, three strikes at 0.03 / 0.30 / 0.53 s (Creator Store, free)
}
task.spawn(function()   -- load the bell now, so the first knockout rings on time
	local s = Instance.new("Sound"); s.SoundId = SND.bell
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ s }) end)
end)
local GOLD = Color3.fromRGB(255, 200, 80)
local LINES_HI = { "Hi, superstar! I've got your back!", "Freddy's here! Stay close, superstar!", "Let's get through this night together!" }
local LINES_KO = { "Lights out!", "Not on my watch!", "Leave my friends alone!", "Stay down!", "Back off!", "Gotcha!" }
local LINES_BYE = { "Goodnight, superstar!", "Great job tonight, superstar!" }

local function serverNow(): number return workspace:GetServerTimeNow() end
local function flat(v: Vector3): Vector3 return Vector3.new(v.X, 0, v.Z) end
local function angDiff(a: number, b: number): number return (a - b + math.pi) % (2 * math.pi) - math.pi end
local function damp(k: number, dt: number): number return 1 - math.exp(-k * dt) end
local function ease(t: number): number t = math.clamp(t, 0, 1); return t * t * (3 - 2 * t) end
local function backOut(t: number): number   -- springy overshoot (about 9 %) then settles
	t = math.clamp(t, 0, 1)
	local c1 = 1.45
	return 1 + (c1 + 1) * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end

-- a local-only container in the world
local holder = Instance.new("Folder")
holder.Name = "FriendlyFreddyLocal"
holder.Parent = workspace

------------------------------------------------------------------------------------------------ little helpers
local function sfx(id: string, pos: Vector3 | Instance, vol: number, speed: number?, life: number?)
	local parent: Instance
	if typeof(pos) == "Vector3" then
		local a = Instance.new("Attachment"); a.WorldPosition = pos :: Vector3; a.Parent = workspace.Terrain
		Debris:AddItem(a, life or 3)
		parent = a
	else
		parent = pos :: Instance
	end
	local s = Instance.new("Sound")
	s.SoundId = id; s.Volume = vol; s.PlaybackSpeed = speed or 1
	s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = 10; s.RollOffMaxDistance = 90
	s.Parent = parent
	s:Play()
	Debris:AddItem(s, life or 3)
end

local function emitAt(pos: Vector3, props: { [string]: any }, n: number, life: number?)
	local a = Instance.new("Attachment"); a.WorldPosition = pos; a.Parent = workspace.Terrain
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	for k, v in pairs(props) do (e :: any)[k] = v end
	e.Parent = a
	e:Emit(n)
	Debris:AddItem(a, life or 2)
	return a
end

local function flashLight(pos: Vector3, color: Color3, bright: number, range: number, dur: number)
	local a = Instance.new("Attachment"); a.WorldPosition = pos; a.Parent = workspace.Terrain
	local l = Instance.new("PointLight"); l.Color = color; l.Brightness = bright; l.Range = range; l.Shadows = false; l.Parent = a
	local t0 = os.clock()
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function()
		local u = (os.clock() - t0) / dur
		if u >= 1 or not a.Parent then conn:Disconnect(); a:Destroy(); return end
		l.Brightness = bright * (1 - u) * (1 - u)
	end)
end

-- a short comic pop-up word ("POW!") at a point
local function popWord(pos: Vector3, word: string, color: Color3)
	local a = Instance.new("Attachment"); a.WorldPosition = pos; a.Parent = workspace.Terrain
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromScale(3.2, 1.6); g.LightInfluence = 0; g.AlwaysOnTop = true; g.MaxDistance = 120; g.Adornee = a
	g.StudsOffsetWorldSpace = Vector3.new(0, 0.6, 0)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(1, 1); l.AnchorPoint = Vector2.new(0.5, 0.5); l.Position = UDim2.fromScale(0.5, 0.5)
	l.Text = word; l.TextScaled = true; l.Font = Enum.Font.LuckiestGuy; l.TextColor3 = color
	l.TextStrokeTransparency = 0; l.TextStrokeColor3 = Color3.fromRGB(70, 20, 0); l.Rotation = math.random(-14, 14)
	l.Parent = g
	g.Parent = a
	local t0 = os.clock()
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t > 0.75 or not a.Parent then conn:Disconnect(); a:Destroy(); return end
		local s = if t < 0.1 then 0.4 + 0.75 * (t / 0.1) else 1.15 - 0.15 * ease((t - 0.1) / 0.15)
		l.Size = UDim2.fromScale(s, s)
		l.TextTransparency = math.clamp((t - 0.45) / 0.3, 0, 1)
		l.TextStrokeTransparency = l.TextTransparency
		g.StudsOffsetWorldSpace = Vector3.new(0, 0.6 + t * 1.2, 0)
	end)
end

-- camera shake for this player (added after the camera scripts each frame, so it never fights them)
local shakeUntil, shakeAmp = 0, 0
local function shake(amp: number, dur: number)
	if amp <= shakeAmp * math.clamp((shakeUntil - os.clock()) / 0.3, 0, 1) then return end
	shakeAmp = amp
	shakeUntil = os.clock() + dur
end
RunService:BindToRenderStep("FriendlyFreddyShake", Enum.RenderPriority.Camera.Value + 5, function()
	local left = shakeUntil - os.clock()
	if left <= 0 then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local a = shakeAmp * math.clamp(left / 0.3, 0, 1)
	local t = os.clock() * 55
	cam.CFrame = cam.CFrame * CFrame.Angles(math.rad(math.sin(t) * a), math.rad(math.cos(t * 1.3) * a), math.rad(math.sin(t * 0.7) * a * 0.5))
end)

----------------------------------------------------------------------------------- enemy heads, as drawn here
type HeadInfo = { parts: { BasePart }, r: number }
local headCache: { [Instance]: HeadInfo } = {}
local function headInfo(m: Instance): HeadInfo?
	local c = headCache[m]
	if c and #c.parts > 0 and c.parts[1].Parent then return c end
	local parts: { BasePart } = {}
	local hum = m:FindFirstChildOfClass("Humanoid")
	local head = if hum then m:FindFirstChild("Head") else m:FindFirstChild("Head", true)
	if head and head:IsA("BasePart") then
		table.insert(parts, head)
	else
		-- Balloon Boy: no Head part, its head pieces carry Seg = "Head"
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and d:GetAttribute("Seg") == "Head" then table.insert(parts, d) end
		end
	end
	if #parts == 0 then return nil end
	local r = 0.6
	if #parts == 1 then
		local s = parts[1].Size
		r = math.clamp(math.min(s.X, s.Y, s.Z) * 0.42, 0.35, 1.1)
	else
		local mn, mx = parts[1].Position, parts[1].Position
		for _, p in ipairs(parts) do mn = mn:Min(p.Position); mx = mx:Max(p.Position) end
		r = math.clamp((mx - mn).Magnitude * 0.35 + 0.3, 0.35, 1.1)
	end
	local info = { parts = parts, r = r }
	headCache[m] = info
	return info
end
-- centre of the enemy's head this frame, and the point on its face toward `from`
local function headPoint(m: Instance, from: Vector3?): (Vector3?, Vector3?)
	local info = headInfo(m)
	if not info then return nil, nil end
	local sum = Vector3.zero
	for _, p in ipairs(info.parts) do sum += p.Position end
	local c = sum / #info.parts
	if not from then return c, c end
	local d = flat(c - from)
	if d.Magnitude < 0.1 then return c, c end
	return c, c - d.Unit * info.r
end

----------------------------------------------------------------------------------------------- speech bubbles
local function say(v: any, text: string, dur: number?)
	local head = v.anim and v.anim.b and v.anim.b.Head_jnt
	if not head then return end
	if v.bubble then v.bubble:Destroy() end
	local g = Instance.new("BillboardGui")
	g.Name = "FreddyBubble"; g.Adornee = head; g.Size = UDim2.fromOffset(250, 56); g.StudsOffsetWorldSpace = Vector3.new(0, 3.1, 0)
	g.LightInfluence = 0; g.MaxDistance = 70; g.AlwaysOnTop = false
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 1); f.Position = UDim2.fromScale(0.5, 1); f.Size = UDim2.fromOffset(0, 34)
	f.AutomaticSize = Enum.AutomaticSize.X; f.BackgroundColor3 = Color3.fromRGB(255, 246, 225); f.BackgroundTransparency = 0.05
	local uc = Instance.new("UICorner"); uc.CornerRadius = UDim.new(0, 12); uc.Parent = f
	local us = Instance.new("UIStroke"); us.Color = Color3.fromRGB(210, 140, 40); us.Thickness = 2; us.Parent = f
	local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 12); pad.PaddingRight = UDim.new(0, 12); pad.Parent = f
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(0, 1); l.AutomaticSize = Enum.AutomaticSize.X
	l.Font = Enum.Font.FredokaOne; l.TextSize = 18; l.TextColor3 = Color3.fromRGB(70, 40, 20); l.Text = text
	l.Parent = f
	f.Parent = g
	local sc = Instance.new("UIScale"); sc.Scale = 0.2; sc.Parent = f
	g.Parent = v.rig
	v.bubble = g
	local t0, life = os.clock(), dur or 2.4
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if not g.Parent or t > life then conn:Disconnect(); g:Destroy(); return end
		sc.Scale = if t < 0.15 then 0.2 + 0.9 * (t / 0.15) elseif t < 0.25 then 1.1 - 0.1 * ((t - 0.15) / 0.1) else 1
		local fade = math.clamp((t - (life - 0.3)) / 0.3, 0, 1)
		f.BackgroundTransparency = 0.05 + 0.95 * fade; l.TextTransparency = fade; us.Transparency = fade
	end)
end

--------------------------------------------------------------------------------------------------- companions
type Vis = {
	m: Model, rig: Model, anim: any, root: BasePart, owner: Player?,
	pos: Vector3, heading: number, speed: number, turn: number,
	netP: Vector3, netV: Vector3, netAt: number,
	k: number, stand: { BasePart }?, glow: Attachment?, tag: Frame?, bubble: BillboardGui?, hl: Highlight?,
	steps: { Sound }, stepI: number, said: { [string]: boolean }, lastState: string, lastActAt: number,
	flashed: boolean, landed: boolean, grew: boolean, hiAt: number, byeDone: boolean, conns: { RBXScriptConnection },
}
local vis: { [Model]: Vis } = {}

local function setScale(v: Vis, k: number)
	k = math.max(k, 0.02)
	if math.abs(k - v.k) < 1e-4 then return end
	v.k = k
	v.rig:ScaleTo(v.anim.fullScale * k)
end

local function makeStand(): { BasePart }
	local function disc(d: number, h: number, col: Color3, mat: Enum.Material): BasePart
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder; p.Size = Vector3.new(h, d, d); p.Color = col; p.Material = mat
		p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
		p.Parent = holder
		return p
	end
	return { disc(0.9, 0.07, Color3.fromRGB(28, 36, 92), Enum.Material.SmoothPlastic), disc(0.95, 0.04, Color3.fromRGB(232, 182, 64), Enum.Material.Metal) }
end
local function placeStand(v: Vis, at: CFrame, alpha: number)
	local s = v.stand
	if not s then return end
	s[1].CFrame = at * CFrame.new(0, 0.035, 0) * CFrame.Angles(0, 0, math.rad(90))
	s[2].CFrame = at * CFrame.new(0, 0.02, 0) * CFrame.Angles(0, 0, math.rad(90))
	for _, p in ipairs(s) do p.Transparency = 1 - alpha end
end

-- the "Glamrock Freddy" tag: a 2D label over his head (seen through walls), positioned every frame in the loop below
local tagGui = Instance.new("ScreenGui")
tagGui.Name = "FreddyTags"; tagGui.ResetOnSpawn = false; tagGui.IgnoreGuiInset = true; tagGui.DisplayOrder = 3
tagGui.Parent = player:WaitForChild("PlayerGui")
local function nameTag(v: Vis)
	if v.tag then return end
	local f = Instance.new("Frame")
	f.Name = "FreddyTag"; f.AnchorPoint = Vector2.new(0.5, 1); f.Size = UDim2.fromOffset(170, 32)
	f.BackgroundTransparency = 1; f.Visible = false
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(1, 0.6); l.Font = Enum.Font.FredokaOne; l.TextScaled = true
	l.TextColor3 = GOLD; l.TextStrokeTransparency = 0.3; l.TextStrokeColor3 = Color3.fromRGB(60, 30, 0); l.Text = "Glamrock Freddy"
	l.Parent = f
	local o = Instance.new("TextLabel")
	o.BackgroundTransparency = 1; o.Position = UDim2.fromScale(0, 0.6); o.Size = UDim2.fromScale(1, 0.4); o.Font = Enum.Font.GothamBold
	o.TextScaled = true; o.TextColor3 = Color3.fromRGB(255, 240, 210); o.TextStrokeTransparency = 0.4
	local on = v.m:GetAttribute("OwnerName")
	o.Text = if v.owner == player then "your buddy" elseif type(on) == "string" then on .. "'s buddy" else ""
	o.Parent = f
	f.Parent = tagGui
	v.tag = f
	-- the gold outline through walls (same moment as the tag: once he's full size)
	if not v.hl then
		local hl = Instance.new("Highlight")
		hl.Name = "FreddyHighlight"; hl.Adornee = v.rig; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillColor = GOLD; hl.FillTransparency = 0.82
		hl.OutlineColor = Color3.fromRGB(255, 226, 140); hl.OutlineTransparency = 0
		hl.Enabled = false
		hl.Parent = v.rig
		v.hl = hl
	end
end

-- the boxing bell: ding-ding-ding (its three strikes are in the first 0.55 s), then it fades out by 1.8 s
local function bell(pos: Vector3)
	local a = Instance.new("Attachment"); a.WorldPosition = pos; a.Parent = workspace.Terrain
	Debris:AddItem(a, 2.5)
	local s = Instance.new("Sound")
	s.SoundId = SND.bell; s.Volume = 0.8
	s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = 20; s.RollOffMaxDistance = 160
	s.Parent = a
	s:Play()
	TweenService:Create(s, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.1), { Volume = 0 }):Play()
end

local function poof(pos: Vector3, n: number)
	emitAt(pos, {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(GOLD, Color3.fromRGB(255, 150, 60)),
		LightEmission = 1, Size = NumberSequence.new(0.5, 0), Lifetime = NumberRange.new(0.4, 0.9),
		Speed = NumberRange.new(4, 10), SpreadAngle = Vector2.new(180, 180), Drag = 3,
	}, n, 1.5)
end

local function newVis(m: Model): Vis?
	local p = m:GetAttribute("P")
	if typeof(p) ~= "Vector3" then return nil end
	local rig = template:Clone()
	rig.Name = "FriendlyFreddy_" .. m.Name
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false end
	end
	local h = (m:GetAttribute("H") :: number?) or 0
	rig:PivotTo(CFrame.new(p) * CFrame.Angles(0, h, 0))
	rig.Parent = holder
	local anim = Anim.new(rig)
	local ownerId = m:GetAttribute("OwnerId")
	local v: Vis = {
		m = m, rig = rig, anim = anim, root = anim.root, owner = if type(ownerId) == "number" then Players:GetPlayerByUserId(ownerId) else nil,
		pos = p, heading = h, speed = 0, turn = 0,
		netP = p, netV = Vector3.zero, netAt = os.clock(),
		k = 1, stand = nil, glow = nil, tag = nil, bubble = nil, hl = nil,
		steps = {}, stepI = 1, said = {}, lastState = "", lastActAt = 0,
		flashed = false, landed = false, grew = false, hiAt = 0, byeDone = false, conns = {},
	}
	for i = 1, 2 do
		local s = Instance.new("Sound")
		s.SoundId = SND.step; s.Volume = 0.5; s.RollOffMode = Enum.RollOffMode.InverseTapered
		s.RollOffMinDistance = 8; s.RollOffMaxDistance = 70; s.Parent = v.root
		v.steps[i] = s
	end
	local function net()
		local np = m:GetAttribute("P")
		if typeof(np) == "Vector3" then v.netP = np end
		local nv = m:GetAttribute("V")
		v.netV = if typeof(nv) == "Vector3" then nv else Vector3.zero
		v.netAt = os.clock()
	end
	table.insert(v.conns, m:GetAttributeChangedSignal("P"):Connect(net))
	table.insert(v.conns, m:GetAttributeChangedSignal("V"):Connect(net))
	net()
	-- arriving mid-growth (or after it): start at the right size
	local st = m:GetAttribute("State")
	local tg = serverNow() - ((m:GetAttribute("ActAt") :: number?) or 0)
	if st == "grow" and tg < GROW.grow then
		setScale(v, FIG_K)
		v.stand = makeStand()
	else
		v.landed, v.grew, v.flashed = true, true, true
		nameTag(v)
	end
	return v
end

local function removeVis(m: Model, instant: boolean?)
	local v = vis[m]
	if not v then return end
	vis[m] = nil
	for _, c in ipairs(v.conns) do c:Disconnect() end
	if not instant and not v.byeDone then poof(v.root.Position + Vector3.new(0, 4 * v.k, 0), 30) end
	if v.stand then for _, p in ipairs(v.stand) do p:Destroy() end end
	if v.glow then v.glow:Destroy() end
	if v.tag then v.tag:Destroy() end
	v.rig:Destroy()
end

-- the owner's left hand (where the figure is thrown from)
local function ownerHand(v: Vis): Vector3?
	local ch = v.owner and v.owner.Character
	if not ch then return nil end
	if v.owner == player then
		local cam = workspace.CurrentCamera
		local head = ch:FindFirstChild("Head") :: BasePart?
		if cam and head and (cam.CFrame.Position - head.Position).Magnitude < 2 then
			return (cam.CFrame * CFrame.new(-1.3, -1.2, -2.4)).Position
		end
	end
	local hand = ch:FindFirstChild("LeftHand") or ch:FindFirstChild("Left Arm")
	return if hand and hand:IsA("BasePart") then hand.Position else nil
end

-- the growth (state "grow"): toss, glow, grow, flash, power on
local function growStep(v: Vis, tg: number, spotCF: CFrame): CFrame
	if tg < GROW.toss then
		-- thrown from the hand onto the spot, flipping once
		local from = ownerHand(v) or (spotCF.Position + Vector3.new(0, 2.5, 0))
		if not v.glow then v.glow = Instance.new("Attachment") end
		local u = math.clamp(tg / GROW.toss, 0, 1)
		local p = from:Lerp(spotCF.Position, u) + Vector3.new(0, 4 * 1.6 * u * (1 - u), 0)
		local cf = CFrame.new(p) * spotCF.Rotation * CFrame.Angles(-math.pi * 2 * ease(u), 0, 0)
		placeStand(v, cf, 1)
		return cf
	end
	if not v.landed then
		v.landed = true
		sfx(SND.clang, spotCF.Position, 0.35, 2.2)
		emitAt(spotCF.Position, { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(170, 160, 150)),
			Transparency = NumberSequence.new(0.6, 1), Size = NumberSequence.new(0.3, 0.9), Lifetime = NumberRange.new(0.4, 0.6),
			Speed = NumberRange.new(1, 2), SpreadAngle = Vector2.new(90, 5) }, 6)
	end
	-- the glow: gold light and sparkles swirl round the figure; it trembles more and more
	local g = v.glow :: Attachment
	if g and not g.Parent then
		g.Parent = workspace.Terrain
		local l = Instance.new("PointLight"); l.Name = "L"; l.Color = GOLD; l.Range = 10; l.Brightness = 0; l.Shadows = false; l.Parent = g
		local e = Instance.new("ParticleEmitter"); e.Name = "S"
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(GOLD, Color3.fromRGB(255, 240, 200))
		e.LightEmission = 1; e.Size = NumberSequence.new(0.35, 0); e.Lifetime = NumberRange.new(0.5, 0.9)
		e.Speed = NumberRange.new(1.5, 3.5); e.SpreadAngle = Vector2.new(180, 180); e.Rate = 30; e.Parent = g
		sfx(SND.zap, spotCF.Position, 0.5, 1.4)
		sfx(SND.servo, spotCF.Position, 0.7, 0.8)
	end
	local trem = 0
	if tg < GROW.glow then
		local u = (tg - GROW.toss) / (GROW.glow - GROW.toss)
		trem = 0.04 * u
		if g then
			g.WorldPosition = spotCF.Position + Vector3.new(0, FIG_H * 0.6, 0)
			local l = g:FindFirstChild("L") :: PointLight?; if l then l.Brightness = 3 * u end
			local e = g:FindFirstChild("S") :: ParticleEmitter?; if e then e.Rate = 20 + 60 * u end
		end
		placeStand(v, spotCF, 1)
		return spotCF * CFrame.new((math.random() - 0.5) * trem, 0, (math.random() - 0.5) * trem)
	end
	if tg < GROW.grow then
		-- grows to full size, springing a little past it
		local u = (tg - GROW.glow) / (GROW.grow - GROW.glow)
		if not v.grew then
			v.grew = true
			sfx(SND.whoosh, spotCF.Position, 0.9, 0.85)
			sfx(SND.servo, spotCF.Position, 0.9, 0.6)
		end
		setScale(v, FIG_K + (1 - FIG_K) * backOut(u))
		if g then
			g.WorldPosition = spotCF.Position + Vector3.new(0, FULL_H * v.k * 0.55, 0)
			local l = g:FindFirstChild("L") :: PointLight?; if l then l.Brightness = 3 + 3 * u; l.Range = 10 + 14 * u end
			local e = g:FindFirstChild("S") :: ParticleEmitter?
			if e then e.Rate = 80; e.Speed = NumberRange.new(2 + 6 * u, 5 + 9 * u); e.Size = NumberSequence.new(0.35 + 0.5 * u, 0) end
		end
		placeStand(v, spotCF, 1 - u)
		return spotCF
	end
	-- the flash: he's here
	if not v.flashed then
		v.flashed = true
		setScale(v, 1)
		if g then g:Destroy(); v.glow = nil end
		if v.stand then for _, p in ipairs(v.stand) do p:Destroy() end; v.stand = nil end
		local c = spotCF.Position + Vector3.new(0, FULL_H * 0.5, 0)
		sfx(SND.arrive, c, 1, 1)
		flashLight(c, Color3.fromRGB(255, 225, 150), 8, 30, 0.6)
		poof(c, 40)
		emitAt(spotCF.Position + Vector3.new(0, 0.3, 0), { Texture = "rbxasset://textures/particles/smoke_main.dds",
			Color = ColorSequence.new(Color3.fromRGB(190, 180, 170)), Transparency = NumberSequence.new(0.55, 1),
			Size = NumberSequence.new(1.5, 4), Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(6, 10),
			SpreadAngle = Vector2.new(90, 3), Drag = 4 }, 24)
		local ring = Instance.new("Part")
		ring.Shape = Enum.PartType.Ball; ring.Material = Enum.Material.Neon; ring.Color = Color3.fromRGB(255, 220, 140)
		ring.Anchored = true; ring.CanCollide = false; ring.CanQuery = false; ring.CanTouch = false; ring.CastShadow = false
		ring.Size = Vector3.one * 3; ring.CFrame = CFrame.new(c); ring.Transparency = 0.2; ring.Parent = holder
		local t0 = os.clock()
		local conn: RBXScriptConnection
		conn = RunService.RenderStepped:Connect(function()
			local u = (os.clock() - t0) / 0.35
			if u >= 1 then conn:Disconnect(); ring:Destroy(); return end
			ring.Size = Vector3.one * (3 + 13 * ease(u)); ring.Transparency = 0.2 + 0.8 * u
		end)
		nameTag(v)
	end
	return spotCF
end

--------------------------------------------------------------------------------------------------- each frame
RunService.RenderStepped:Connect(function(dt)
	dt = math.min(dt, 0.1)
	local now = serverNow()
	local ally = not player:GetAttribute("GoldenFreddy")   -- Golden Freddy's player doesn't get to see him through walls
	for m, v in pairs(vis) do
		if not m.Parent then removeVis(m); continue end
		local shown = ally and not v.byeDone and v.k > 0.8
		if v.hl and v.hl.Enabled ~= shown then v.hl.Enabled = shown end
		local tag = v.tag
		if tag then
			local headB = v.anim.b.Head_jnt
			local cam = workspace.CurrentCamera
			local vp, onScreen = Vector3.zero, false
			if shown and headB and cam then
				local at = headB.WorldPosition + Vector3.new(0, 2.6 * v.k, 0)
				local p3, on = cam:WorldToViewportPoint(at)
				vp, onScreen = p3, on and p3.Z > 0 and (cam.CFrame.Position - at).Magnitude < 300
			end
			tag.Visible = shown and onScreen
			if tag.Visible then tag.Position = UDim2.fromOffset(vp.X, vp.Y) end
		end
		local st = (m:GetAttribute("State") :: string?) or "idle"
		local actAt = (m:GetAttribute("ActAt") :: number?) or now
		local tAct = math.max(0, now - actAt)
		if st ~= v.lastState or actAt ~= v.lastActAt then
			-- a new state: its one-off reactions
			if st == "bye" then say(v, LINES_BYE[math.random(#LINES_BYE)], 2)
			elseif st == "strike" then sfx(SND.swing, v.root.Position + Vector3.new(0, 7, 0), 0.8, 0.8)
			elseif st == "windup" then sfx(SND.servo, v.root.Position + Vector3.new(0, 7, 0), 0.6, 1.25)
			end
			v.lastState, v.lastActAt = st, actAt
		end

		-- where he is: the server's position, carried forward by his velocity and eased
		local age = math.min(os.clock() - v.netAt, 0.2)
		local goal = v.netP + v.netV * age
		local prev = v.pos
		if (goal - v.pos).Magnitude > 30 then v.pos = goal else v.pos = v.pos:Lerp(goal, damp(13, dt)) end
		local h = (m:GetAttribute("H") :: number?) or v.heading
		local dh = angDiff(h, v.heading) * damp(11, dt)
		v.heading += dh
		v.turn += (dh / dt - v.turn) * damp(8, dt)
		v.speed += (flat(v.pos - prev).Magnitude / dt - v.speed) * damp(10, dt)
		local cf = CFrame.new(v.pos) * CFrame.Angles(0, v.heading, 0)

		-- what he's doing
		local params: any = { speed = v.speed, turn = v.turn }
		local target = m:FindFirstChild("Target") :: ObjectValue?
		local enemy = target and target.Value
		local style = (m:GetAttribute("Style") :: string?) or "jab"
		local eyes = v.pos + Vector3.new(0, 8.6, 0)
		if enemy and enemy.Parent and (st == "charge" or st == "windup" or st == "strike") then
			local c, face = headPoint(enemy, eyes)
			if c then
				params.look = c
				params.target = face
			end
		else
			local lk = m:GetAttribute("Look")
			if typeof(lk) == "Vector3" then params.look = lk end
		end
		if st == "windup" or st == "strike" or st == "recover" or st == "cheer" then
			params.action, params.actionT, params.style = st, tAct, style
			if st == "strike" and not params.target then
				-- the target vanished on this screen: aim where the server says its head was
				local fwd = cf.LookVector
				params.target = v.pos + Vector3.new(0, 7.6, 0) + fwd * 4
			end
		elseif st == "bye" then
			params.action, params.actionT = "bye", tAct
		elseif st == "grow" then
			if tAct >= GROW.grow then params.action, params.actionT = "power", tAct - GROW.grow end
		elseif v.hiAt > 0 and os.clock() - v.hiAt < 2.3 and v.speed < 2 then
			params.action, params.actionT = "wave", os.clock() - v.hiAt
		end

		if st == "grow" then
			local sp = m:GetAttribute("Spawn")
			local spot = if typeof(sp) == "Vector3" then sp else v.netP
			cf = growStep(v, tAct, CFrame.new(spot) * CFrame.Angles(0, h, 0))
			v.pos, v.heading, v.speed, v.turn = spot, h, 0, 0
			params.speed, params.turn = 0, 0
		elseif v.k < 1 and st ~= "bye" then
			-- joined late, or the growth got cut short: finish it now
			if not v.flashed then growStep(v, GROW.grow + 0.01, cf) end
			setScale(v, 1)
		end
		-- he finished growing: say hi (once)
		if not v.said.hi and (st ~= "grow" or tAct >= GROW.grow + 0.2) and v.flashed and v.grew then
			v.said.hi = true
			v.hiAt = os.clock() + 0.6
			task.delay(0.5, function() if vis[m] == v then say(v, LINES_HI[math.random(#LINES_HI)], 2.6) end end)
		end
		if st == "bye" then
			-- wave, then shrink away
			if tAct > 1.35 then
				local u = math.clamp((tAct - 1.35) / 0.55, 0, 1)
				setScale(v, math.max(0.03, 1 - u * u))
				if u >= 1 and not v.byeDone then
					v.byeDone = true
					poof(v.pos + Vector3.new(0, 1, 0), 36)
					sfx(SND.whoosh, v.pos, 0.6, 1.3)
					v.rig:PivotTo(CFrame.new(0, -1e4, 0))
				end
			end
		end
		if not v.byeDone then
			v.rig:PivotTo(cf)
			v.anim:update(dt, params)
			local s = v.anim.stepped
			if s and v.k > 0.8 then
				local snd = v.steps[v.stepI]
				v.stepI = v.stepI % #v.steps + 1
				snd.PlaybackSpeed = 1.1 + math.random() * 0.12 - (if v.speed > 14 then 0.08 else 0)
				snd.Volume = if v.speed > 14 then 0.65 else 0.45
				snd:Play()
			end
		end
	end
end)

--------------------------------------------------------------------------------------------------- the punch
fxRE.OnClientEvent:Connect(function(kind: string, fm: Instance?, em: Instance?, head: Vector3?, dir: Vector3?)
	if kind ~= "hit" then return end
	local v = if fm then vis[fm :: Model] else nil
	local from = if v then v.pos + Vector3.new(0, 8.6, 0) else nil
	local p: Vector3? = nil
	if em then
		local _, face = headPoint(em, from)
		p = face
	end
	p = p or head
	if not p then return end
	local d = dir or Vector3.new(0, 0, -1)
	-- sparks bursting off the head, away from Freddy
	local a = Instance.new("Attachment")
	a.WorldCFrame = CFrame.lookAt(p, p + d + Vector3.new(0, 0.3, 0))
	a.Parent = workspace.Terrain
	Debris:AddItem(a, 2)
	local sp = Instance.new("ParticleEmitter")
	sp.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sp.Color = ColorSequence.new(Color3.fromRGB(255, 250, 200), Color3.fromRGB(255, 160, 40))
	sp.LightEmission = 1; sp.LightInfluence = 0; sp.Size = NumberSequence.new(0.55, 0); sp.Lifetime = NumberRange.new(0.25, 0.5)
	sp.Speed = NumberRange.new(16, 30); sp.SpreadAngle = Vector2.new(70, 70); sp.Drag = 5; sp.Acceleration = Vector3.new(0, -30, 0)
	sp.EmissionDirection = Enum.NormalId.Front; sp.Rate = 0; sp.Parent = a
	sp:Emit(34)
	local fl = Instance.new("ParticleEmitter")
	fl.Texture = "rbxasset://textures/particles/sparkles_main.dds"; fl.Color = ColorSequence.new(Color3.fromRGB(255, 255, 230))
	fl.LightEmission = 1; fl.LightInfluence = 0; fl.Size = NumberSequence.new(5, 0); fl.Lifetime = NumberRange.new(0.12, 0.12)
	fl.Speed = NumberRange.new(0, 0); fl.Rate = 0; fl.Parent = a
	fl:Emit(1)
	flashLight(p, Color3.fromRGB(255, 220, 140), 7, 16, 0.3)
	popWord(p + Vector3.new(0, 0.8, 0), "POW!", Color3.fromRGB(255, 214, 60))
	sfx(SND.hit, p, 1.4, 0.95)
	sfx(SND.clang, p, 0.8, 1.15)
	local bellAt = p
	task.delay(0.42, function() bell(bellAt) end)   -- as it hits the floor (KnockoutPose lands it at 0.42 s)
	-- a little shake for anyone close (and a bigger one if it's your own Freddy)
	local cam = workspace.CurrentCamera
	if cam then
		local dist = (cam.CFrame.Position - p).Magnitude
		if dist < 34 then shake((if v and v.owner == player then 1.1 else 0.8) * (1 - dist / 34), 0.3) end
	end
	if v then task.delay(0.55, function() if vis[fm :: Model] == v then say(v, LINES_KO[math.random(#LINES_KO)], 1.6) end end) end
end)

------------------------------------------------------------------------------------------------ the folder
local function added(m: Instance)
	if not m:IsA("Model") or vis[m] then return end
	-- wait a moment for its attributes (they arrive with it, but be safe)
	local t0 = os.clock()
	while typeof(m:GetAttribute("P")) ~= "Vector3" and os.clock() - t0 < 3 and m.Parent do task.wait() end
	if not m.Parent or vis[m] then return end
	local ok, v = pcall(newVis, m)
	if ok and v then vis[m] = v elseif not ok then warn("[FriendlyFreddyClient] ", v) end
end
folder.ChildAdded:Connect(function(m) task.spawn(added, m) end)
folder.ChildRemoved:Connect(function(m) if m:IsA("Model") then removeVis(m) end end)
for _, m in ipairs(folder:GetChildren()) do task.spawn(added, m) end

------------------------------------------------------------------------------------------------ in your hand
local figT = RS:WaitForChild("FriendlyFreddyFigure", 10) :: Model?
local held: Model? = nil
local heldSince = 0
local function firstPerson(): boolean
	local ch = player.Character
	local head = ch and ch:FindFirstChild("Head") :: BasePart?
	local cam = workspace.CurrentCamera
	if not (head and cam) then return false end
	return player.CameraMode == Enum.CameraMode.LockFirstPerson or head.LocalTransparencyModifier > 0.9
		or (cam.CFrame.Position - head.Position).Magnitude < 1.6
end
local function filming(): boolean
	return player:GetAttribute("CineCam") ~= nil or player:GetAttribute("HideHeld") == true or player:GetAttribute("Hiding") ~= nil
		or player:GetAttribute("WatchingTape") ~= nil
end
local function myFreddyJustThrown(): boolean
	local m = folder:FindFirstChild(tostring(player.UserId))
	return m ~= nil and m:GetAttribute("State") == "grow" and serverNow() - ((m:GetAttribute("ActAt") :: number?) or 0) < GROW.done
end
RunService:BindToRenderStep("FriendlyFreddyHeld", Enum.RenderPriority.Camera.Value + 3, function()
	local cam = workspace.CurrentCamera
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local want = figT ~= nil and cam ~= nil and player:GetAttribute("HeldItem") == "friendly" and hum ~= nil and hum.Health > 0
		and not filming() and not myFreddyJustThrown() and firstPerson()
	if not want then
		if held then held:Destroy(); held = nil end
		return
	end
	if not held then
		local f = (figT :: Model):Clone()
		for _, d in ipairs(f:GetDescendants()) do
			if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false; d.CastShadow = false end
		end
		local _, size = f:GetBoundingBox()
		f:ScaleTo(f:GetScale() * 0.78 / math.max(size.Y, 0.1))
		f.Parent = cam
		held = f
		heldSince = os.clock()
	end
	local k = math.clamp((os.clock() - heldSince) / 0.25, 0, 1)
	local lift = (1 - k) * (1 - k) * -0.6
	local bob = math.sin(os.clock() * 2) * 0.02
	;(held :: Model):PivotTo((cam :: Camera).CFrame * CFrame.new(-1.3, -1.55 + bob + lift, -2.6) * CFrame.Angles(math.rad(-4), math.rad(160), math.rad(6)))
end)

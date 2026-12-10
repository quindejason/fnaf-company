--!strict
-- KnockoutPose (ReplicatedStorage ModuleScript; the SAME file in Nights 1-3). u97, 10 Dec 2026, Stark's Claude
-- (Friendly Animatronic thread).
-- Friendly Freddy (ServerScriptService.FriendlyFreddyService) punches an animatronic on the head. The server sets on its
-- model: KnockedAt (workspace:GetServerTimeNow() of the hit), KnockedUntil (= KnockedAt + KO_TIME, 5 s since Stark's
-- change on 10 Dec 2026; it was 2.5) and KnockDir (flat unit Vector3, the way the punch sends it), and fires its Brain's
-- control event ("knockout", KO_TIME): the brain freezes for exactly that long and publishes State "knocked". Everything
-- here follows the length in those attributes (fall 0.42 s, stars while down, get-up in the last 0.6 s).
-- Every client renderer that poses an animatronic calls ONE line after it has placed every part for the frame:
--     KO.post(model, parts, feet, opts?)   -- parts: the BaseParts it moved this frame; feet: the floor point under it
--     KO.apply(model, cfs, feet, opts?)    -- the same for a renderer that BulkMoveTo's a CFrame list (MangleAnimator)
-- and this module turns the whole posed body as one piece about its heels: the head snaps back from the hit, it topples
-- over backwards (along KnockDir), lands with a clank and a little bounce, lies there with dizzy stars over its head, and
-- heaves itself back up during the last 0.6 s, standing again exactly when the brain lets it go. Renderers re-pose every
-- part from scratch each frame, so nothing accumulates. Model attribute KOStyle = "flip" (Mangle, a crawler): rolled onto
-- its back with a hop instead. Golden Freddy (a Humanoid rig) uses KO.transform + KO.fx from GoldenFreddyAnimator.
local Debris = game:GetService("Debris")

local KO = {}

local TILT = math.rad(84)     -- lying angle (not quite flat: limbs and the head keep it propped a little)
local FALL_T = 0.42           -- seconds from the hit to the floor
local UP_DUR = 0.6            -- seconds it takes to get back up (inside the knockout time)
local FALL_SOUND = "rbxassetid://9113480915"   -- CombatSounds.BodyFall
local CLANG_SOUND = "rbxassetid://9119072660"  -- CombatSounds.Clang

local function ease(x: number): number x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end

-- the body's tilt (radians) t seconds after the hit, for a knockout len seconds long
function KO.curve(t: number, len: number): number
	if t < 0 or t >= len then return 0 end
	local up = math.min(UP_DUR, len * 0.3)
	local upStart = len - up
	if t < 0.09 then
		return math.rad(14) * ease(t / 0.09)                                  -- the hit snaps it back
	elseif t < FALL_T then
		local u = (t - 0.09) / (FALL_T - 0.09)
		return math.rad(14) + (TILT - math.rad(14)) * u * u                    -- toppling, faster and faster
	elseif t < upStart then
		local tb = t - FALL_T
		return TILT - math.abs(math.sin(tb * 20)) * math.exp(-8 * tb) * math.rad(9)   -- lands: a small bounce
	end
	local u = (t - upStart) / up
	return TILT * (1 - ease(u)) - math.sin(math.clamp(u, 0, 1) * math.pi) * math.rad(5) * u   -- heaves up, a touch past upright
end

-- knocked right now? -> seconds since the hit, the knockout's length, the push direction (nil when not knocked)
function KO.state(model: Instance): (number?, number, Vector3)
	local at = model:GetAttribute("KnockedAt")
	local untilT = model:GetAttribute("KnockedUntil")
	if type(at) ~= "number" or type(untilT) ~= "number" then return nil, 0, Vector3.zero end
	local now = workspace:GetServerTimeNow()
	if now < at - 0.5 or now >= untilT then return nil, 0, Vector3.zero end
	local d = model:GetAttribute("KnockDir")
	local dir = Vector3.new(0, 0, 1)
	if typeof(d) == "Vector3" and Vector3.new(d.X, 0, d.Z).Magnitude > 0.01 then dir = Vector3.new(d.X, 0, d.Z).Unit end
	return math.max(0, now - at), untilT - at, dir
end

-- the rigid turn for the whole body this frame, or nil when it is standing normally.
-- feet: floor point under it. opts.back: how far behind the feet it pivots (heels / back, default 0.7);
-- opts.h: body-centre height for KOStyle "flip"; opts.style overrides the model's KOStyle.
function KO.transform(model: Instance, feet: Vector3, opts: { [string]: any }?): CFrame?
	local t, len, dir = KO.state(model)
	if not t then return nil end
	local style = (opts and opts.style) or model:GetAttribute("KOStyle") or "tip"
	local axis = Vector3.yAxis:Cross(dir)            -- turning about this tips its top toward dir
	if style == "flip" then
		-- a crawler: flipped onto its back with a hop, legs in the air, then rolled back over
		local a = KO.curve(t, len) / TILT
		local h = (opts and opts.h) or 1.2
		local hop = math.sin(math.clamp(a, 0, 1) * math.pi) * 1.3
		local pivot = feet + Vector3.new(0, h, 0)
		return CFrame.new(pivot + Vector3.new(0, hop, 0)) * CFrame.fromAxisAngle(axis, math.pi * 0.96 * math.clamp(a, -0.1, 1.05)) * CFrame.new(-pivot)
	end
	local ang = KO.curve(t, len)
	if math.abs(ang) < 1e-4 then return nil end
	local pivot = feet + dir * ((opts and opts.back) or 0.7)
	return CFrame.new(pivot) * CFrame.fromAxisAngle(axis, ang) * CFrame.new(-pivot)
end

------------------------------------------------------------------------------------------- dizzy stars + landing clank
type Fx = { at: number, top: number, gui: { BillboardGui }, anchor: Part, landed: boolean }
local fxs: { [Instance]: Fx } = {}

local function sfx(id: string, pos: Vector3, vol: number, speed: number)
	local a = Instance.new("Attachment"); a.WorldPosition = pos; a.Parent = workspace.Terrain
	local s = Instance.new("Sound"); s.SoundId = id; s.Volume = vol; s.PlaybackSpeed = speed
	s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = 8; s.RollOffMaxDistance = 80
	s.Parent = a; s:Play()
	Debris:AddItem(a, 3)
end

local function dust(pos: Vector3)
	local a = Instance.new("Attachment"); a.WorldPosition = pos; a.Parent = workspace.Terrain
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(Color3.fromRGB(150, 140, 130))
	e.Transparency = NumberSequence.new(0.55, 1); e.Size = NumberSequence.new(1.2, 3.2); e.Lifetime = NumberRange.new(0.6, 1)
	e.Speed = NumberRange.new(3, 6); e.SpreadAngle = Vector2.new(80, 10); e.Rate = 0; e.EmissionDirection = Enum.NormalId.Top
	e.Parent = a; e:Emit(14)
	Debris:AddItem(a, 1.5)
end

local function clearFx(model: Instance)
	local f = fxs[model]
	if not f then return end
	fxs[model] = nil
	f.anchor:Destroy()
end

local function newFx(model: Instance, top: number, at: number): Fx
	local anchor = Instance.new("Part")
	anchor.Name = "KO_Stars"; anchor.Anchored = true; anchor.CanCollide = false; anchor.CanQuery = false; anchor.CanTouch = false
	anchor.Transparency = 1; anchor.Size = Vector3.new(0.2, 0.2, 0.2); anchor.CFrame = CFrame.new(0, -1e4, 0)
	anchor.Parent = workspace.Terrain
	local guis = {}
	for i = 1, 3 do
		local g = Instance.new("BillboardGui")
		g.Size = UDim2.fromScale(0.9, 0.9); g.LightInfluence = 0; g.MaxDistance = 120; g.Adornee = anchor
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(1, 1); l.Text = "\u{2605}"; l.TextScaled = true
		l.TextColor3 = Color3.fromRGB(255, 214, 70); l.TextStrokeTransparency = 0.2; l.TextStrokeColor3 = Color3.fromRGB(90, 50, 0)
		l.Font = Enum.Font.GothamBlack; l.Parent = g
		g.Parent = anchor
		guis[i] = g
	end
	local f: Fx = { at = at, top = top, gui = guis, anchor = anchor, landed = false }
	fxs[model] = f
	return f
end

-- the dizzy stars and the landing clank; call every frame with the body's current KO transform (nil = not knocked).
-- top: the body's height above its feet (measured once per knockout from the upright pose if not given)
function KO.fx(model: Instance, K: CFrame?, feet: Vector3, top: number?)
	local t, len = KO.state(model)
	if not (t and K) then clearFx(model); return end
	local at = model:GetAttribute("KnockedAt") :: number
	local f = fxs[model]
	if f and f.at ~= at then clearFx(model); f = nil end
	if not f then f = newFx(model, top or 6, at) end
	-- a flipped crawler's feet are its highest point; anything else: where its head lies
	local head = if model:GetAttribute("KOStyle") == "flip" then K * feet else K * (feet + Vector3.new(0, f.top * 0.88, 0))
	if not f.landed and t >= FALL_T - 0.03 then
		f.landed = true
		sfx(FALL_SOUND, head, 1, 0.9)
		sfx(CLANG_SOUND, head, 0.55, 0.75)
		dust(K * (feet + Vector3.new(0, f.top * 0.5, 0)))
	end
	-- three stars circle over its head while it's down, fading in after the fall and out as it gets up
	local upStart = len - math.min(UP_DUR, len * 0.3)
	local show = math.clamp((t - FALL_T) / 0.2, 0, 1) * math.clamp((upStart + 0.25 - t) / 0.25, 0, 1)
	f.anchor.CFrame = CFrame.new(head + Vector3.new(0, 0.9, 0))
	local w = os.clock() * 5
	for i, g in ipairs(f.gui) do
		local a = w + (i - 1) * (2 * math.pi / 3)
		g.StudsOffsetWorldSpace = Vector3.new(math.cos(a) * 1.1, math.sin(a * 2) * 0.12, math.sin(a) * 1.1)
		g.Enabled = show > 0.02
		local l = g:FindFirstChildOfClass("TextLabel")
		if l then l.TextTransparency = 1 - show; l.TextStrokeTransparency = 1 - show * 0.8 end
	end
end

local function topOfParts(parts: { BasePart }, feet: Vector3): number
	local top = 0
	for _, p in ipairs(parts) do
		local y = p.Position.Y + p.Size.Y * 0.5 - feet.Y
		if y > top then top = y end
	end
	return math.clamp(top, 2, 14)
end

-- renderers that set part CFrames: turn the parts they placed this frame
function KO.post(model: Instance, parts: { BasePart }, feet: Vector3, opts: { [string]: any }?)
	local K = KO.transform(model, feet, opts)
	if not K then clearFx(model); return end
	local f = fxs[model]
	local top = (opts and opts.top) or (f and f.at == model:GetAttribute("KnockedAt") and f.top) or topOfParts(parts, feet)
	for _, p in ipairs(parts) do p.CFrame = K * p.CFrame end
	KO.fx(model, K, feet, top)
end

-- renderers that BulkMoveTo a CFrame list: turn the list in place before it is applied
function KO.apply(model: Instance, cfs: { CFrame }, feet: Vector3, opts: { [string]: any }?)
	local K = KO.transform(model, feet, opts)
	if not K then clearFx(model); return end
	local f = fxs[model]
	local top = (opts and opts.top) or (f and f.at == model:GetAttribute("KnockedAt") and f.top) or nil
	if not top then
		top = 2
		for i = 1, #cfs do top = math.max(top, cfs[i].Position.Y - feet.Y) end
		top = math.clamp(top, 2, 14)
	end
	for i = 1, #cfs do cfs[i] = K * cfs[i] end
	KO.fx(model, K, feet, top)
end

return KO

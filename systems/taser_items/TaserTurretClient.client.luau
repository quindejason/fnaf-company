--!strict
-- TaserTurretClient (StarterPlayerScripts, Nights 1-3). u95 (10 Dec 2026, Stark's Claude): animates every van taser turret
-- (CollectionService tag "TaserTurret", built by TaserTurretService) on this client and draws its shots.
--   idle : slow scanning sweep, soft breathing blue glow
--   lock : snaps round to the target (attribute AimAt), glow charges up fast with crackles at the muzzle
--   cool : glow drops and refills until ReadyAt
--   shot : (TaserTurretRemotes.Fire) recoil, muzzle flash ring, a thick crackling electric-blue bolt into the target, sparks
-- Parts carry their rest pose (attribute Rest, relative to the base's bottom centre); the turret's mount is attribute Home.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local fxRE = RS:WaitForChild("TaserTurretRemotes"):WaitForChild("Fire") :: RemoteEvent
local AXLE = 2.3
local MUZZLE = CFrame.new(0, 0, -3.3)          -- from the axle, along the barrel
local COIL = CFrame.new(0, 0.62, -2.42)
local BOLT_CORE = Color3.fromRGB(225, 245, 255)
local BOLT_GLOW = Color3.fromRGB(60, 150, 255)
local NEON_ON = Color3.fromRGB(30, 115, 255)
local NEON_HOT = Color3.fromRGB(150, 215, 255)
local NEON_LOW = Color3.fromRGB(10, 40, 110)

local fxFolder = Instance.new("Folder")
fxFolder.Name = "TaserTurretFx"
fxFolder.Parent = workspace

type Entry = { part: BasePart, rest: CFrame, group: string }
type Turret = { model: Model, parts: { Entry }, yaw: number, pitch: number, seed: number, fired: number,
	gunLight: PointLight?, baseLight: PointLight?, gunNeon: BasePart?, baseNeon: BasePart?, nextCrackle: number }
local turrets: { [Model]: Turret } = {}

local function register(m: Model)
	if turrets[m] or not m:IsA("Model") then return end
	local t: Turret = { model = m, parts = {}, yaw = 0, pitch = -0.1, seed = math.random() * 10, fired = -10,
		gunLight = nil, baseLight = nil, gunNeon = nil, baseNeon = nil, nextCrackle = 0 }
	turrets[m] = t
	local function add(p: Instance)
		if not p:IsA("BasePart") then return end
		local rest = p:GetAttribute("Rest")
		if typeof(rest) ~= "CFrame" then return end
		table.insert(t.parts, { part = p, rest = rest, group = (p.Name:match("^(%a+)_") or "Base") })
		if p.Name == "Gun_Neon" then t.gunNeon = p; t.gunLight = p:FindFirstChildOfClass("PointLight") end
		if p.Name == "Base_Neon" then t.baseNeon = p; t.baseLight = p:FindFirstChildOfClass("PointLight") end
	end
	for _, c in ipairs(m:GetChildren()) do add(c) end
	m.ChildAdded:Connect(add)   -- streaming can deliver the parts one by one
end
CollectionService:GetInstanceAddedSignal("TaserTurret"):Connect(function(m) register(m :: Model) end)
CollectionService:GetInstanceRemovedSignal("TaserTurret"):Connect(function(m) turrets[m :: Model] = nil end)
for _, m in ipairs(CollectionService:GetTagged("TaserTurret")) do register(m :: Model) end

-- where the turret's base is right now: on the van's live pivot when the van is being driven by a cutscene
local function homeOf(m: Model): CFrame?
	local rel = m:GetAttribute("VanRel")
	local van = m.Parent
	if typeof(rel) == "CFrame" and van and van:IsA("Model") then return van:GetPivot() * rel end
	local h = m:GetAttribute("Home")
	return if typeof(h) == "CFrame" then h else nil
end

local function aimAngles(home: CFrame, at: Vector3): (number, number)
	local rel = (home * CFrame.new(0, AXLE, 0)):PointToObjectSpace(at)
	local yaw = math.atan2(-rel.X, -rel.Z)
	local pitch = math.atan2(rel.Y, math.sqrt(rel.X * rel.X + rel.Z * rel.Z))
	return yaw, math.clamp(pitch, -0.7, 0.55)
end
local function wrap(a: number): number
	return (a + math.pi) % (2 * math.pi) - math.pi
end
local function gunFrame(t: Turret, home: CFrame): CFrame
	local kick = math.max(0, 1 - (os.clock() - t.fired) / 0.3)
	return home * CFrame.Angles(0, t.yaw, 0) * CFrame.new(0, AXLE, 0) * CFrame.Angles(t.pitch + kick * 0.12, 0, 0) * CFrame.new(0, 0, kick * 0.3)
end

------------------------------------------------------------------ effects
local function bolt(a: Vector3, b: Vector3, width: number, segments: number, jitter: number, life: number, color: Color3?, transparency: number?)
	local pts = { a }
	local dir = b - a
	for i = 1, segments - 1 do
		local f = i / segments
		local off = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2 * jitter * math.sin(f * math.pi)
		table.insert(pts, a + dir * f + off)
	end
	table.insert(pts, b)
	for i = 1, #pts - 1 do
		local p0, p1 = pts[i], pts[i + 1]
		local len = (p1 - p0).Magnitude
		if len > 0.01 then
			local s = Instance.new("Part")
			s.Anchored = true; s.CanCollide = false; s.CanQuery = false; s.CanTouch = false; s.CastShadow = false
			s.Material = Enum.Material.Neon; s.Color = color or BOLT_CORE; s.Transparency = transparency or 0
			s.Size = Vector3.new(width, width, len)
			s.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
			s.Parent = fxFolder
			Debris:AddItem(s, life)
		end
	end
end
local function flashLight(at: Vector3, brightness: number, range: number, life: number)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1; p.Size = Vector3.one * 0.2
	p.Position = at; p.Parent = fxFolder
	local l = Instance.new("PointLight"); l.Color = BOLT_GLOW; l.Brightness = brightness; l.Range = range; l.Shadows = false; l.Parent = p
	TweenService:Create(l, TweenInfo.new(life), { Brightness = 0 }):Play()
	Debris:AddItem(p, life + 0.1)
end
local function sparks(at: Vector3, n: number)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1; p.Size = Vector3.one * 0.2
	p.Position = at; p.Parent = fxFolder
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(BOLT_CORE, BOLT_GLOW); e.LightEmission = 1; e.LightInfluence = 0
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0) })
	e.Lifetime = NumberRange.new(0.2, 0.55); e.Speed = NumberRange.new(10, 24); e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = Vector3.new(0, -40, 0); e.Drag = 2; e.Rate = 0; e.Parent = p
	e:Emit(n)
	Debris:AddItem(p, 1)
end
local function ring(cf: CFrame)
	local r = Instance.new("Part")
	r.Shape = Enum.PartType.Cylinder; r.Anchored = true; r.CanCollide = false; r.CanQuery = false; r.CanTouch = false; r.CastShadow = false
	r.Material = Enum.Material.Neon; r.Color = NEON_HOT; r.Size = Vector3.new(0.08, 0.5, 0.5)
	r.CFrame = cf * CFrame.Angles(0, math.rad(90), 0)   -- the disc faces along the barrel
	r.Parent = fxFolder
	TweenService:Create(r, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(0.04, 2.6, 2.6), Transparency = 1 }):Play()
	Debris:AddItem(r, 0.3)
end

fxRE.OnClientEvent:Connect(function(m: Model, at: Vector3, _target: Model?)
	local t = turrets[m]
	if not t then register(m); t = turrets[m] end
	if not t then return end
	local home = homeOf(m)
	if not home then return end
	t.yaw, t.pitch = aimAngles(home :: CFrame, at)    -- the shot always leaves along the barrel
	t.fired = os.clock()
	local function muzzles(): (Vector3, Vector3)
		local g = gunFrame(t, home :: CFrame)
		return (g * MUZZLE).Position, (g * COIL).Position
	end
	local mz = muzzles()
	ring(gunFrame(t, home :: CFrame) * MUZZLE)
	flashLight(mz, 10, 18, 0.5)
	flashLight(at, 14, 28, 0.9)
	sparks(at, 55)
	sparks(mz, 14)
	local t0 = os.clock()
	task.spawn(function()
		while os.clock() - t0 < 0.55 do
			local a, coil = muzzles()
			local len = (at - a).Magnitude
			local segs = math.clamp(math.floor(len / 1.4), 5, 22)
			bolt(a, at, 0.16, segs, 0.7, 0.05)
			bolt(a, at, 0.38, segs, 0.7, 0.05, BOLT_GLOW, 0.6)
			bolt(a, at, 0.07, segs, 1.5, 0.05, BOLT_GLOW)
			if math.random() < 0.6 then bolt(coil, at, 0.06, segs, 1.2, 0.05, BOLT_GLOW, 0.2) end
			task.wait(0.04)
		end
	end)
end)

------------------------------------------------------------------ every frame
local partsBuf: { BasePart } = {}
local cfBuf: { CFrame } = {}
RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	local now = os.clock()
	for m, t in pairs(turrets) do
		if not m.Parent then turrets[m] = nil; continue end
		local home = homeOf(m)
		if not home or #t.parts == 0 then continue end
		if cam and (cam.CFrame.Position - home.Position).Magnitude > 300 then continue end
		local state = m:GetAttribute("State")
		local aim = m:GetAttribute("AimAt")
		local yawT, pitchT, k
		if (state == "lock" or now - t.fired < 0.8) and typeof(aim) == "Vector3" then
			yawT, pitchT = aimAngles(home, aim)
			k = 10
		elseif now - t.fired < 0.8 then
			yawT, pitchT, k = t.yaw, t.pitch, 0
		else
			yawT = math.sin(now * 0.45 + t.seed) * 0.85      -- scanning sweep, about 50 degrees either side of the road
			pitchT = -0.1 + math.sin(now * 0.31 + t.seed) * 0.06
			k = 1.6
		end
		local a = 1 - math.exp(-k * dt)
		t.yaw = t.yaw + wrap(yawT - t.yaw) * a
		t.pitch = t.pitch + (pitchT - t.pitch) * a

		table.clear(partsBuf); table.clear(cfBuf)
		local yawCF = home * CFrame.Angles(0, t.yaw, 0)
		local gunCF = gunFrame(t, home) * CFrame.new(0, -AXLE, 0)
		for _, e in ipairs(t.parts) do
			if e.part.Parent then
				local base = if e.group == "Gun" then gunCF elseif e.group == "Yaw" then yawCF else home
				table.insert(partsBuf, e.part); table.insert(cfBuf, base * e.rest)
			end
		end
		workspace:BulkMoveTo(partsBuf, cfBuf, Enum.BulkMoveMode.FireCFrameChanged)

		-- glow: idle breathing, charging when locked, drained then refilling while cooling
		local glow, col
		if state == "lock" then
			glow = 2.5 + math.random() * 3
			col = NEON_HOT
			if now >= t.nextCrackle then
				t.nextCrackle = now + 0.08
				local g = gunFrame(t, home)
				local mz = (g * MUZZLE).Position
				local off = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 1.2
				bolt(mz, mz + off, 0.05, 3, 0.25, 0.06, BOLT_GLOW)
			end
		elseif state == "cool" then
			local ready = m:GetAttribute("ReadyAt") :: number?
			local left = ready and math.max(0, ready - workspace:GetServerTimeNow()) or 0
			local f = 1 - math.clamp(left / 9, 0, 1)
			glow = 0.2 + f * 0.9
			col = NEON_LOW:Lerp(NEON_ON, f)
		else
			glow = 1 + 0.25 * math.sin(now * 2.2 + t.seed)
			col = NEON_ON
		end
		if t.gunNeon then t.gunNeon.Color = col end
		if t.gunLight then t.gunLight.Brightness = glow end
		if t.baseNeon then t.baseNeon.Color = (state == "cool") and col or NEON_ON end
		if t.baseLight then t.baseLight.Brightness = 0.6 + 0.2 * math.sin(now * 1.5 + t.seed) end
	end
end)

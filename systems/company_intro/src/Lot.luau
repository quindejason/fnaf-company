--!strict
-- CompanyIntro.Lot: everything outside the office window. Our real salvage truck (CompanyIntro.Van, a trimmed copy of the
-- lobby's), the brick front of the building, rain, night, and the truck's own two headlights.
-- Set space: the window is in the wall at z = -10, the truck stands nose-in at VAN.
local Lighting = game:GetService("Lighting")
local Lot = {}

local VAN = Vector3.new(14, 0, -33)
local AIM = Vector3.new(0.4, 0, 0) -- the floor spot the truck is pointed at: through the window, at the two of them
local LENS = { Vector3.new(-4.3, 5, 1.2), Vector3.new(4.7, 5, 1.2) }
local WARM = Color3.fromRGB(255, 233, 196)
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local function make(class: string, props: { [string]: any }, parent: Instance): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	i.Parent = parent
	return i
end

function Lot.build(stage: Instance, set: Instance, origin: CFrame, undo: { () -> () }): any
	local root = make("Folder", { Name = "Lot" }, stage)
	local function box(name: string, size: Vector3, at: CFrame | Vector3, color: Color3, material: Enum.Material?, props: { [string]: any }?): any
		local cf = if typeof(at) == "Vector3" then CFrame.new(at) else at :: CFrame
		local p = make("Part", { Name = name, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Size = size, CFrame = origin * cf,
			Color = color, Material = material or Enum.Material.SmoothPlastic, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth }, root)
		if props then for k, v in props do p[k] = v end end
		return p
	end
	-- the painted van, sky and lamp that used to stand in
	for _, n in { "Outside", "NightSky", "LotLamp", "Light_Lot", "Light_Window" } do
		local o = set:FindFirstChild(n)
		if o then o:Destroy() end
	end

	---------------------------------------------------------------- the building, seen from the lot
	local brick, trim = rgb(74, 54, 50), rgb(38, 36, 42)
	local B = Enum.Material.Brick
	box("WallL", Vector3.new(41.7, 22, 0.5), Vector3.new(-19.15, 11, -10.9), brick, B)
	box("WallR", Vector3.new(34.7, 22, 0.5), Vector3.new(27.65, 11, -10.9), brick, B)
	box("WallT", Vector3.new(8.6, 12.35, 0.5), Vector3.new(6, 15.82, -10.9), brick, B)
	box("WallB", Vector3.new(8.6, 3.55, 0.5), Vector3.new(6, 1.78, -10.9), brick, B)
	box("Sill", Vector3.new(9.4, 0.3, 0.9), Vector3.new(6, 3.4, -11.25), rgb(92, 90, 94), Enum.Material.Concrete)
	box("Lintel", Vector3.new(9.6, 0.6, 0.6), Vector3.new(6, 9.95, -11.1), rgb(92, 90, 94), Enum.Material.Concrete)
	box("Pipe", Vector3.new(0.45, 22, 0.45), Vector3.new(20.5, 11, -11.4), trim, Enum.Material.Metal)
	local sign = box("Sign", Vector3.new(15, 2.5, 0.35), Vector3.new(8, 12.7, -11.4), rgb(26, 24, 30), Enum.Material.Metal)
	local face = make("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50, LightInfluence = 0.75 }, sign)
	make("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "FAZBEAR SALVAGE CO.", TextColor3 = rgb(236, 190, 96),
		TextScaled = true, Font = Enum.Font.Bangers }, face)
	make("UIPadding", { PaddingTop = UDim.new(0.14, 0), PaddingBottom = UDim.new(0.14, 0) }, face)
	for _, x in { 3.5, 12.5 } do
		local l = box("SignLamp", Vector3.new(0.8, 0.35, 0.8), CFrame.new(x, 15, -13) * CFrame.Angles(math.rad(-35), 0, 0), trim, Enum.Material.Metal)
		box("SignArm", Vector3.new(0.12, 0.12, 2), Vector3.new(x, 15.2, -12), trim, Enum.Material.Metal)
		make("SpotLight", { Face = Enum.NormalId.Bottom, Color = rgb(255, 196, 120), Brightness = 2.2, Range = 13, Angle = 95 }, l)
	end

	---------------------------------------------------------------- the lot
	box("Asphalt", Vector3.new(130, 0.4, 90), Vector3.new(6, -0.22, -56), rgb(36, 37, 43), Enum.Material.Asphalt, { Reflectance = 0.04 })
	for i, p in { { 6, -22, 9 }, { 22, -30, 7 }, { 13, -26.5, 5 }, { -4, -30, 8 }, { 24, -20, 6 }, { 3, -38, 6 } } do
		box("Puddle", Vector3.new(0.02, p[3], p[3] * 0.62), CFrame.new(p[1], 0.0 + i * 0.002, p[2]) * CFrame.Angles(0, i, math.pi / 2), rgb(20, 23, 32), Enum.Material.SmoothPlastic,
			{ Shape = Enum.PartType.Cylinder, Reflectance = 0.25, CastShadow = false })
	end
	for x = -34, 62, 8 do box("Post", Vector3.new(0.35, 8, 0.35), Vector3.new(x, 4, -74), rgb(60, 62, 70), Enum.Material.Metal, { CastShadow = false }) end
	for _, y in { 0.8, 3, 5.2, 7.6 } do box("Rail", Vector3.new(98, 0.12, 0.12), Vector3.new(14, y, -74), rgb(60, 62, 70), Enum.Material.Metal, { CastShadow = false }) end
	-- pines against the sky: flat black triangles are all anyone sees at night
	local rng = Random.new(7)
	for i = 0, 19 do
		local x, z, h = -40 + i * 5.6 + rng:NextNumber(-1.5, 1.5), -80 - rng:NextNumber(0, 6), rng:NextNumber(20, 34)
		for tier = 0, 2 do
			local w, th = (h * 0.24) * (1 - tier * 0.26), h * 0.46
			local y = h * (0.12 + tier * 0.25) + th / 2
			for _, s in { -1, 1 } do
				make("WedgePart", { Name = "Pine", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Size = Vector3.new(0.4, th, w),
					Color = rgb(9, 13, 15), Material = Enum.Material.SmoothPlastic, CFrame = origin * CFrame.new(x + s * w / 2, y, z) * CFrame.Angles(0, -s * math.pi / 2, 0) }, root)
			end
		end
	end
	local sky = box("Sky", Vector3.new(220, 90, 1), Vector3.new(6, 40, -96), rgb(20, 27, 44), Enum.Material.Neon, { CastShadow = false })

	---------------------------------------------------------------- the truck
	local lamps: { any } = {}
	local source = (script.Parent :: Instance):FindFirstChild("Van")
	local at = CFrame.lookAt(VAN, Vector3.new(AIM.X, 0, AIM.Z))
	if source and source:IsA("Model") then
		local van = source:Clone()
		van:PivotTo(origin * at)
		van.Parent = root
		for _, d in van:GetDescendants() do
			if d.Name == "HeadlightLens" and d:IsA("BasePart") then
				d.Material, d.Color, d.CastShadow = Enum.Material.Glass, rgb(70, 72, 78), false
				table.insert(lamps, { lens = d })
			end
		end
	end
	for i, l in LENS do
		local lamp = lamps[i] or {}
		lamps[i] = lamp
		local cf = at * CFrame.new(l + Vector3.new(0, 0, -0.35)) * CFrame.Angles(math.rad(-0.6), 0, 0)
		local holder = box("Headlight", Vector3.one * 0.2, cf, WARM, nil, { Transparency = 1, CastShadow = false })
		lamp.light = make("SpotLight", { Face = Enum.NormalId.Front, Color = WARM, Brightness = 0, Range = 60, Angle = 46, Shadows = true }, holder)
		-- the visible shaft: three soft ribbons inside each other, widest is faintest
		local a0 = make("Attachment", {}, holder)
		local a1 = make("Attachment", { Position = Vector3.new(0, -0.5, -21) }, holder)
		lamp.beams = {}
		for k = 1, 4 do
			local fade = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.35, 0.945), NumberSequenceKeypoint.new(1, 1) })
			table.insert(lamp.beams, make("Beam", { Attachment0 = a0, Attachment1 = a1, FaceCamera = true, Segments = 8, LightEmission = 1, LightInfluence = 0,
				Color = ColorSequence.new(WARM), Width0 = 0.18 * k, Width1 = 1.7 * k, Transparency = fade, Enabled = false }, holder))
		end
		-- drops that catch the light
		local wet = box("Wet", Vector3.new(4.5, 3.4, 16), cf * CFrame.new(0, 0.2, -9.5), WARM, nil, { Transparency = 1, CastShadow = false })
		lamp.drops = make("ParticleEmitter", { Enabled = false, Texture = SMOKE, Rate = 130, Lifetime = NumberRange.new(0.12, 0.2), Speed = NumberRange.new(20, 24),
			EmissionDirection = Enum.NormalId.Bottom, Size = NumberSequence.new(0.09), Squash = NumberSequence.new(2.2), Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
			LightEmission = 1, LightInfluence = 0, Transparency = NumberSequence.new(0.25), Color = ColorSequence.new(WARM),
			Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume }, wet)
		-- glare
		local bb = make("BillboardGui", { Size = UDim2.fromScale(7, 7), LightInfluence = 0, Enabled = false, StudsOffset = Vector3.new(0, 0, 0.6), Brightness = 1.6 }, holder)
		for k = 1, 9 do
			local s = (k / 9) ^ 1.7
			local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(s, s), BorderSizePixel = 0,
				BackgroundColor3 = if k < 3 then rgb(255, 250, 236) else WARM, BackgroundTransparency = 0.55 + 0.4 * (k / 9) ^ 0.45, ZIndex = 10 - k }, bb)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
		end
		lamp.glare = bb
	end

	---------------------------------------------------------------- night light: a sodium lamp behind the truck, a cold one in front
	local function spot(pos: Vector3, look: Vector3, color: Color3, bright: number, range: number, angle: number, shadows: boolean)
		local p = box("Lamp", Vector3.one * 0.2, CFrame.lookAt(pos, look), color, nil, { Transparency = 1, CastShadow = false })
		return make("SpotLight", { Face = Enum.NormalId.Front, Color = color, Brightness = bright, Range = range, Angle = angle, Shadows = shadows }, p)
	end
	local rim = spot(Vector3.new(34, 24, -62), Vector3.new(16, 3, -36), rgb(255, 168, 92), 3.4, 52, 75, false)
	local moon = spot(Vector3.new(27, 17, -16), Vector3.new(16, 5, -36), rgb(118, 152, 236), 2.6, 42, 70, false)

	---------------------------------------------------------------- rain
	local function rain(size: Vector3, pos: Vector3, rate: number, life: number, thick: number): ParticleEmitter
		local p = box("Rain", size, pos, WARM, nil, { Transparency = 1, CastShadow = false })
		local e = make("ParticleEmitter", { Texture = SMOKE, Rate = rate, Lifetime = NumberRange.new(life, life * 1.1), Speed = NumberRange.new(34, 40), EmissionDirection = Enum.NormalId.Bottom,
			Size = NumberSequence.new(thick), Squash = NumberSequence.new(3), Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, Transparency = NumberSequence.new(0.55),
			LightEmission = 0.3, LightInfluence = 0.35, Color = ColorSequence.new(rgb(176, 198, 244)) }, p)
		e:Emit(math.floor(rate * life))
		return e
	end
	rain(Vector3.new(34, 0.2, 18), Vector3.new(16, 19, -24), 420, 0.48, 0.13)
	rain(Vector3.new(8.6, 0.2, 1), Vector3.new(6, 12, -12), 90, 0.32, 0.12)

	---------------------------------------------------------------- make it night in here, whatever the lobby is doing
	local keep: { [string]: any } = {}
	local NIGHT: { [string]: any } = { ClockTime = 0, Brightness = 0, OutdoorAmbient = rgb(26, 30, 44), Ambient = rgb(46, 41, 48), EnvironmentDiffuseScale = 0.15, EnvironmentSpecularScale = 0.35, ExposureCompensation = 0 }
	for k in NIGHT do keep[k] = (Lighting :: any)[k] end
	table.insert(undo, function()
		for k, v in keep do (Lighting :: any)[k] = v end
	end)

	local api: any = {}
	function api.night()
		for k, v in NIGHT do
			if (Lighting :: any)[k] ~= v then (Lighting :: any)[k] = v end
		end
	end
	-- level 0..1
	function api.headlights(level: number)
		local on = level > 0.02
		for _, l in lamps do
			if l.lens then
				l.lens.Material = if on then Enum.Material.Neon else Enum.Material.Glass
				l.lens.Color = if on then rgb(110, 100, 84):Lerp(rgb(255, 246, 226), level) else rgb(70, 72, 78)
			end
			l.light.Brightness = 13 * level
			l.glare.Enabled = on
			l.glare.Size = UDim2.fromScale(3 + 4 * level, 3 + 4 * level)
			l.drops.Enabled = level > 0.5
			for _, b in l.beams do b.Enabled = on end
		end
	end
	api.sky, api.rim, api.moon = sky, rim, moon
	api.van = origin * at
	api.night()
	api.headlights(0)
	return api
end

return Lot

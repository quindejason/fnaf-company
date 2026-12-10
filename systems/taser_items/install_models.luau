-- u95 (10 Dec 2026, Stark's Claude): builds ReplicatedStorage.TaserTurretModel and ReplicatedStorage.InfiniteTaserModel
-- from the two Blender meshes (Open Cloud models 124539564292939 turret, 84180656020173 taser, group 965559933).
-- Run once per place in the Studio command bar / MCP execute_luau (Edit). Idempotent: replaces the two models.
local InsertService = game:GetService("InsertService")
local RS = game:GetService("ReplicatedStorage")

local LOOK = {
	White = { Color3.fromRGB(226, 229, 234), Enum.Material.SmoothPlastic },
	Dark = { Color3.fromRGB(58, 62, 70), Enum.Material.Metal },
	Black = { Color3.fromRGB(20, 20, 24), Enum.Material.SmoothPlastic },
	Neon = { Color3.fromRGB(30, 115, 255), Enum.Material.Neon },
	Electrodes = { Color3.fromRGB(110, 190, 255), Enum.Material.Neon },
}

local function load(id: number): Model
	local ok, res = pcall(function() return InsertService:LoadAsset(id) end)
	if ok and res then
		local inner = res:FindFirstChildWhichIsA("Model")
		if inner then inner.Parent = nil; res:Destroy(); return inner end
		return res :: any
	end
	local existing = game:GetService("ServerStorage"):FindFirstChild(id == 124539564292939 and "U95_TurretImport" or "U95_InfTaserImport")
	assert(existing, "LoadAsset failed and no import found: " .. tostring(res))
	return existing:Clone()
end

-- the model's own frame, worked out from the meshes (the importer may turn the model): `base` sits at the origin
-- (its bottom centre for the turret), `front` lies forward of it. Returns a CFrame whose LookVector points forward.
local function frameFrom(src: Model, baseName: string, frontName: string, bottom: boolean): CFrame
	local base = src:FindFirstChild(baseName, true) :: BasePart
	local front = src:FindFirstChild(frontName, true) :: BasePart
	local cf = base.CFrame
	if bottom then cf = cf * CFrame.new(0, -base.Size.Y / 2, 0) end
	local rel = cf:PointToObjectSpace(front.Position)
	if rel.Z > 0 then cf = cf * CFrame.Angles(0, math.pi, 0) end
	return cf
end

-- every imported MeshPart, re-parented flat into `out`, with its colour, its pose relative to `origin` stored as `Rest`
local function flatten(src: Model, out: Model, origin: CFrame, prefix: string)
	for _, d in ipairs(src:GetDescendants()) do
		if d:IsA("MeshPart") then
			local key = d.Name:gsub("^" .. prefix, "")                 -- "TT_Gun_White" -> "Gun_White"
			local look = LOOK[key:match("([^_]+)$")] or LOOK.Dark
			d.Color = look[1]; d.Material = look[2]
			d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
			d.CastShadow = look[2] ~= Enum.Material.Neon
			d.DoubleSided = false
			d.Name = key
			d:SetAttribute("Rest", origin:ToObjectSpace(d.CFrame))
			d.Parent = out
		end
	end
end

local function rootPart(name: string, size: Vector3, cf: CFrame): Part
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.CFrame = cf; p.Transparency = 1
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	return p
end

------------------------------------------------------------------ turret
do
	local src = load(124539564292939)
	-- origin: the base's bottom centre, barrel along LookVector (-Z), like every other Roblox model
	local origin = frameFrom(src, "TT_Base_Dark", "TT_Gun_Black", true)
	local m = Instance.new("Model"); m.Name = "TaserTurretModel"
	local root = rootPart("Root", Vector3.new(3.2, 0.2, 3.2), origin * CFrame.new(0, 0.1, 0))
	root:SetAttribute("Rest", CFrame.new(0, 0.1, 0))
	root.PivotOffset = CFrame.new(0, -0.1, 0)   -- the model's pivot is the base's bottom centre
	root.Parent = m
	flatten(src, m, origin, "TT_")
	src:Destroy()
	-- muzzle (end of the main barrel) and the pitch axle, in the turret's own space; TaserTurretService reads them
	m:SetAttribute("Axle", Vector3.new(0, 2.3, 0))
	m:SetAttribute("Muzzle", Vector3.new(0, 2.3, -3.3))
	m:SetAttribute("CoilMuzzle", Vector3.new(0, 2.92, -2.42))
	local glow = Instance.new("PointLight"); glow.Name = "Glow"; glow.Color = Color3.fromRGB(60, 140, 255); glow.Range = 8; glow.Brightness = 1.2; glow.Shadows = false
	glow.Parent = m:FindFirstChild("Gun_Neon")
	local baseGlow = Instance.new("PointLight"); baseGlow.Name = "Glow"; baseGlow.Color = Color3.fromRGB(60, 140, 255); baseGlow.Range = 6; baseGlow.Brightness = 0.8; baseGlow.Shadows = false
	baseGlow.Parent = m:FindFirstChild("Base_Neon")
	m.PrimaryPart = root
	m:PivotTo(CFrame.new())
	local old = RS:FindFirstChild("TaserTurretModel"); if old then old:Destroy() end
	m.Parent = RS
end

------------------------------------------------------------------ infinite taser (hand viewmodel; same layout as TaserModel)
do
	local src = load(84180656020173)
	-- origin: the Blender origin (centre of the slide), nose along LookVector (-Z), like TaserModel
	local origin = frameFrom(src, "IT_White", "IT_Electrodes", false)   -- the white body's bounding-box centre
	local m = Instance.new("Model"); m.Name = "InfiniteTaserModel"
	-- Body: invisible root at the slide's centre, the part CombatClient pivots (TaserModel has the same)
	local body = rootPart("Body", Vector3.new(0.3, 0.34, 0.84), origin)
	body:SetAttribute("Rest", CFrame.new())
	body.Parent = m
	flatten(src, m, origin, "IT_")
	src:Destroy()
	m.PrimaryPart = body
	m:PivotTo(CFrame.new())
	for _, p in ipairs(m:GetChildren()) do
		if p:IsA("BasePart") and p ~= body then
			local w = Instance.new("WeldConstraint"); w.Part0 = body; w.Part1 = p; w.Parent = p
		end
	end
	m:ScaleTo(0.7)   -- the meshes are 1.5 studs long; 0.7 sits in the hand like the old 1-stud taser
	local old = RS:FindFirstChild("InfiniteTaserModel"); if old then old:Destroy() end
	m.Parent = RS
end
return "ok"

-- N5Map (edit time only): builds the Night 5 grey-box from the uploaded rigs and room kit. require(clone)() in Edit.
-- Three levels under one lift shaft, lift door faces +Z. Blender (x left, -y front, z up) -> Roblox (-x, z, y).
local D = require(script.Parent.N5Data)
local V, C = Vector3.new, CFrame.new
local RGB = Color3.fromRGB
local M = Enum.Material
local function B2R(v) return V(-v[1], v[3], v[2]) end

local function fit(src, want)                                            -- undo whatever the importer did to scale, axes and position
	local parts, names = {}, {}
	for _, d in src:GetDescendants() do if d:IsA("MeshPart") and want[d.Name] and not parts[d.Name] then parts[d.Name] = d; table.insert(names, d.Name) end end
	for n in want do assert(parts[n], "missing part " .. n) end
	local P, Q, pc, qc = {}, {}, Vector3.zero, Vector3.zero
	for i, n in names do P[i] = parts[n].Position; Q[i] = B2R(want[n].center); pc += P[i]; qc += Q[i] end
	pc /= #names; qc /= #names
	local ax6 = { Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis }
	local best, bestErr = nil, math.huge
	for _, ax in ax6 do for _, ay in ax6 do
		if math.abs(ax:Dot(ay)) < 0.5 then
			local R = CFrame.fromMatrix(Vector3.zero, ax, ay); local num, den = 0, 0
			for i in names do local r = R:VectorToWorldSpace(Q[i] - qc); num += r:Dot(P[i] - pc); den += r:Dot(r) end
			local s = num / den
			if s > 0 then
				local e = 0
				for i in names do e += (R:VectorToWorldSpace(Q[i] - qc) * s - (P[i] - pc)).Magnitude end
				if e < bestErr then bestErr, best = e, { R = R, s = s } end
			end
		end
	end end
	local Ri = best.R:Inverse()
	for _, p in parts do
		local pos = Ri:VectorToWorldSpace(p.Position - pc) / best.s + qc
		p.Size /= best.s; p.CFrame = C(pos) * (Ri * p.CFrame.Rotation)
		p.Anchored, p.CanCollide, p.CanTouch, p.Massless, p.DoubleSided, p.PivotOffset = true, false, false, true, true, CFrame.identity
	end
	return parts, bestErr / #names / best.s
end
local PARENT = { Torso = "Pelvis", Head = "Torso", Jaw = "Head", UpperArmL = "Torso", LowerArmL = "UpperArmL", HandL = "LowerArmL", UpperArmR = "Torso", LowerArmR = "UpperArmR",
	HandR = "LowerArmR", ThighL = "Pelvis", ShinL = "ThighL", FootL = "ShinL", ThighR = "Pelvis", ShinR = "ThighR", FootR = "ShinR" }
local load = function(id) return game:GetService("InsertService"):LoadAsset(id) end

local B = {}
function B.rigs()
	local out = {}
	local old = workspace:FindFirstChild("Animatronics"); if old then old:Destroy() end
	local folder = Instance.new("Folder"); folder.Name = "Animatronics"; folder.Parent = workspace
	for name, r in D.rigs do
		local src = load(r.asset); local parts, err = fit(src, r.parts)
		local rig = Instance.new("Model"); rig.Name = name; rig.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		for _, p in parts do
			p.Material = M.SmoothPlastic; p.TextureID = ""
			for _, c in p:GetChildren() do c:Destroy() end
			local sa = Instance.new("SurfaceAppearance"); sa.ColorMap = "rbxassetid://" .. r.texture; sa.Parent = p
			p.Parent = rig
		end
		for n, pn in PARENT do
			local j = C(B2R(r.joints[n])); local m = Instance.new("Motor6D"); m.Name = n; m.Part0, m.Part1 = parts[pn], parts[n]
			m.C0, m.C1 = parts[pn].CFrame:Inverse() * j, parts[n].CFrame:Inverse() * j; m.Parent = parts[n]
		end
		rig.PrimaryPart = parts.Pelvis; rig.WorldPivot = CFrame.identity
		rig:SetAttribute("Height", r.height); rig.Parent = folder; src:Destroy()
		table.insert(out, string.format("%s err %.3f", name, err))
	end
	return table.concat(out, ", ")
end

function B.kit()
	local src = load(D.kit.asset); local parts, err = fit(src, D.kit.parts)
	local old = game.ReplicatedStorage:FindFirstChild("N5Kit"); if old then old:Destroy() end
	local lib = Instance.new("Folder"); lib.Name = "N5Kit"
	for full, p in parts do
		local prop, part = full:match("^(.-)__(.+)$"); local m = lib:FindFirstChild(prop)
		if not m then m = Instance.new("Model"); m.Name = prop; m.WorldPivot = C(B2R(D.kit.origin[prop])); m.Parent = lib end
		local d = D.kit.parts[full]; p.Name = part; p.Color = RGB(table.unpack(d.color)); p.Material = M[d.material]; p.TextureID = ""
		for _, c in p:GetChildren() do c:Destroy() end
		if d.material == "Glass" then p.Transparency = 0.45 end
		p.Parent = m
	end
	for _, m in lib:GetChildren() do m:PivotTo(CFrame.identity) end
	lib.Parent = game.ReplicatedStorage; src:Destroy()
	return string.format("kit %d props err %.3f", #lib:GetChildren(), err)
end

local Kit
local function part(parent, name, size, cf, col, mat, props)
	local p = Instance.new("Part"); p.Name = name; p.Size = size; p.CFrame = typeof(cf) == "Vector3" and C(cf) or cf; p.Anchored = true
	p.Color = col or RGB(60, 60, 62); p.Material = mat or M.Concrete; p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in props or {} do p[k] = v end
	p.Parent = parent; return p
end
local function solid(parent, size, cf) return part(parent, "Collider", size, cf, nil, nil, { Transparency = 1, CastShadow = false }) end
local function prop(parent, name, cf, scale)
	local m = Kit[name]:Clone(); if scale then m:ScaleTo(scale) end; m:PivotTo(cf); m.Parent = parent; return m
end
local function marker(parent, name, pos) local p = part(parent, name, V(1, 1, 1), pos, nil, nil, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }); return p end
local function prompt(p, action, object, hold, dist, name)
	local q = Instance.new("ProximityPrompt"); q.Name = name or action; q.ActionText = action; q.ObjectText = object or ""; q.HoldDuration = hold or 0; q.MaxActivationDistance = dist or 9
	q.RequiresLineOfSight = false; q.Parent = p; return q
end
local ANG = CFrame.Angles
local YAW = function(d) return ANG(0, math.rad(d), 0) end

local function shell(f, y, h, floorCol, floorMat, wallCol, wallMat)       -- 120 wide, z 10..120, a powered side vault on the right
	part(f, "Floor", V(120, 1, 110), V(0, y - .5, 65), floorCol, floorMat); part(f, "Ceiling", V(146, 1, 110), V(13, y + h + .5, 65), RGB(26, 24, 28), M.Metal)
	part(f, "WallL", V(1, h, 110), V(-60.5, y + h / 2, 65), wallCol, wallMat); part(f, "WallBack", V(122, h, 1), V(0, y + h / 2, 120.5), wallCol, wallMat)
	for _, s in { -1, 1 } do part(f, "WallFront", V(54.5, h, 1), V(s * 33.25, y + h / 2, 10), wallCol, wallMat) end
	part(f, "WallFrontTop", V(12, h - 11.5, 1), V(0, y + 11.5 + (h - 11.5) / 2, 10), wallCol, wallMat)
	part(f, "Sill", V(12.4, 1, 2.65), V(0, y - .42, 8.73), RGB(212, 160, 34), M.DiamondPlate); for _, s in { -1, 1 } do part(f, "SillSide", V(.6, 12, 2.7), V(s * 6.2, y + 6, 8.75), RGB(48, 46, 46), M.Metal) end
	-- right wall with the vault door at z 65
	part(f, "WallR", V(1, h, 48.6), V(60.5, y + h / 2, 34.3), wallCol, wallMat); part(f, "WallR", V(1, h, 48.6), V(60.5, y + h / 2, 95.7), wallCol, wallMat)
	part(f, "WallR", V(1, h - 13.8, 12.8), V(60.5, y + 13.8 + (h - 13.8) / 2, 65), wallCol, wallMat)
	part(f, "VaultFloor", V(25, 1, 32), V(73.5, y - .5, 65), RGB(70, 72, 74), M.DiamondPlate)
	part(f, "VaultWall", V(1, h, 32), V(86, y + h / 2, 65), RGB(80, 82, 80), M.Metal); for _, s in { -1, 1 } do part(f, "VaultWall", V(25, h, 1), V(73.5, y + h / 2, 65 + s * 16), RGB(80, 82, 80), M.Metal) end
	local bh = prop(f, "Bulkhead", C(60, y, 65) * YAW(90)); bh.Name = "VaultDoor"; bh:SetAttribute("Pivot", bh:GetPivot())
	local g = solid(f, V(1.2, 12, 10), V(60, y + 6, 65)); g.Name = "VaultGate"
	local sb = prop(f, "Switchboard", C(15, y, 11.6) * YAW(180)); solid(f, V(6, 8, 2), V(15, y + 4, 11.4))
	for i, n in { "Lights", "Doors", "Belts" } do
		local a = part(f, "Power" .. i, V(1, 1, 1), sb:GetPivot() * C(1.7 - 1.7 * (i - 1), 4, -2.4), nil, nil, { Transparency = 1, CanCollide = false }); a:SetAttribute("Power", n)
		local q = prompt(a, n, "Switchboard", 0.3, 7); q.UIOffset = Vector2.new((i - 2) * -150, 0); q.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow; q.KeyboardKeyCode = ({ Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C })[i]
	end
end
local function belt(f, y, z, x0, n, dir)                                 -- n rollers sections along x
	local len = n * 16; for i = 1, n do prop(f, "Conveyor", C(x0 + (i - .5) * 16, y, z) * YAW(90)) end
	local b = part(f, "Belt", V(len, .25, 5.6), V(x0 + len / 2, y + 1.55, z), RGB(26, 26, 28), M.Fabric); b:SetAttribute("Dir", dir)
	for _, s in { -1, 1 } do solid(f, V(len, 1.5, .5), V(x0 + len / 2, y + .75, z + s * 3.2)) end
	for i = 0, len / 4 - 1 do part(f, "BeltMark", V(.3, .05, 5), V(x0 + 2 + i * 4, y + 1.7, z), RGB(212, 160, 34), M.SmoothPlastic, { CanCollide = false }) end
end
local function lamp(f, pos, col, range, bright, kind)
	local p = part(f, "Lamp", V(2.4, .3, 2.4), pos, col, M.Neon, { CanCollide = false }); local l = Instance.new(kind or "PointLight"); l.Color = col; bright *= 2.4; l.Range = math.min(60, range * 1.5); l.Brightness = bright; l.Shadows = kind == "SpotLight"
	if kind == "SpotLight" then l.Angle = 70; l.Face = Enum.NormalId.Bottom end; l.Parent = p; p:SetAttribute("B", bright); return p
end
local function scrapSpots(f, y, list) local g = Instance.new("Folder"); g.Name = "ScrapSpots"; g.Parent = f; for i, q in list do marker(g, "S" .. i, V(q[1], y + (q[3] or .1), q[2])) end end

function B.map()
	Kit = game.ReplicatedStorage.N5Kit
	local old = workspace:FindFirstChild("Map"); if old then old:Destroy() end
	local map = Instance.new("Folder"); map.Name = "Map"
	local function level(i, name) local f = Instance.new("Model"); f.Name = "L" .. i; f:SetAttribute("Title", name); f.Parent = map; return f end
	-- L1 Ballora Gallery
	local f, y = level(1, "BALLORA GALLERY"), 0
	shell(f, y, 18, RGB(44, 30, 38), M.WoodPlanks, RGB(54, 36, 66), M.Fabric)
	for ix = -5, 5 do for iz = 0, 9 do if (ix + iz) % 2 == 0 then part(f, "Tile", V(11, .06, 11), V(ix * 11, y + .03, 15.5 + iz * 11), RGB(74, 56, 70), M.WoodPlanks, { CanCollide = false, CastShadow = false }) end end end
	prop(f, "MusicStage", C(0, y, 70)); part(f, "StageCollider", V(2.25, 17, 17), C(0, y + 1.12, 70) * ANG(0, 0, math.rad(90)), nil, nil, { Shape = Enum.PartType.Cylinder, Transparency = 1 })
	for i = -3, 3 do prop(f, "Curtain", C(i * 14.6, y, 118.6)) end
	for i = 0, 4 do prop(f, "Curtain", C(-58.8, y, 28 + i * 18) * YAW(-90)) end
	for _, q in { { -30, 55 }, { 30, 55 }, { -30, 85 }, { 30, 85 } } do part(f, "Column", V(3.4, 18, 3.4), V(q[1], y + 9, q[2]), RGB(120, 96, 60), M.Marble); part(f, "ColumnBase", V(4.4, 1.4, 4.4), V(q[1], y + .7, q[2]), RGB(92, 72, 44), M.Marble) end
	belt(f, y, 38, -48, 6, 1); belt(f, y, 103, -48, 6, -1)
	for i = 0, 2 do prop(f, "Duct", C(-50, y, 52 + i * 15) , 1.25) end; for _, s in { -1, 1 } do solid(f, V(.5, 7, 45), V(-50 + s * 3.5, y + 3.5, 67)) end; solid(f, V(7, .5, 45), V(-50, y + 7, 67))
	prop(f, "Truss", C(0, y + 15.5, 70), 1.4); prop(f, "Truss", C(-32, y + 15.8, 30)); prop(f, "Truss", C(32, y + 15.8, 100))
	lamp(f, V(0, y + 12.4, 70), RGB(150, 120, 255), 46, 3, "SpotLight"); for _, q in { { -36, 28 }, { 36, 28 }, { -36, 96 }, { 36, 96 } } do lamp(f, V(q[1], y + 17.4, q[2]), RGB(170, 130, 235), 34, 1.1) end
	scrapSpots(f, y, { { -40, 24 }, { 38, 26 }, { -50, 60, .8 }, { -50, 78, .8 }, { -14, 52 }, { 16, 88 }, { 0, 66, 2.3 }, { 42, 60 }, { 48, 84 }, { -40, 112 }, { 0, 112 }, { 40, 112 }, { -36, 90 }, { 74, 60 }, { 78, 70 }, { 70, 76 }, { 20, 46 } })
	marker(f, "Home", V(0, y + 2.25, 70)); f:SetAttribute("Height", 18)
	-- L2 Funtime Auditorium
	f, y = level(2, "FUNTIME AUDITORIUM"), -60
	shell(f, y, 20, RGB(48, 20, 34), M.Fabric, RGB(70, 26, 50), M.Fabric)
	part(f, "Stage", V(120, 3, 20), V(0, y + 1.5, 110), RGB(92, 62, 40), M.WoodPlanks); part(f, "StageLip", V(120, .5, .6), V(0, y + 2.9, 99.8), RGB(255, 200, 120), M.Neon)
	for i = -4, 3 do prop(f, "Curtain", C(i * 14.6 + 7.3, y + 3, 113)) end
	for _, x in { -21, 21 } do for i = 0, 3 do part(f, "LaneWall", V(2, 6, 13), V(x, y + 3, 24 + i * 20), RGB(60, 58, 64), M.Metal); part(f, "LaneTrim", V(2.2, .4, 13.2), V(x, y + 6.1, 24 + i * 20), RGB(230, 60, 150), M.Neon) end end
	for li, x in { -40, 0, 40 } do for i = 0, 8 do part(f, "LaneLight" .. li, V(1.2, .12, 5), V(x, y + .07, 20 + i * 9), RGB(70, 30, 50), M.SmoothPlastic, { CanCollide = false }) end end
	belt(f, y, 92, -48, 6, 1)
	for i, x in { -40, 0, 40 } do prop(f, "Truss", C(x, y + 17.2, 60), 1.2); lamp(f, V(x, y + 15, 60), RGB(255, 120, 200), 44, 2.4, "SpotLight"); lamp(f, V(x, y + 19.4, 28), RGB(235, 120, 190), 32, .9) end
	lamp(f, V(0, y + 19, 104), RGB(255, 210, 150), 36, 1.6)
	local post = part(f, "ResetPost", V(1.6, 3.4, 1.6), V(12, y + 1.7, 97), RGB(44, 44, 48), M.Metal); local btn = part(f, "ResetButton", V(1.2, .5, 1.2), V(12, y + 3.6, 97), RGB(230, 40, 40), M.Neon); prompt(btn, "Reset", "Stage timer", 3, 8)
	local clock = part(f, "StageClock", V(20, 5, .6), V(0, y + 16.6, 99), RGB(14, 10, 14), M.Metal); local sg = Instance.new("SurfaceGui"); sg.Name = "Gui"; sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 40; sg.LightInfluence = 0; sg.Parent = clock
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.TextScaled = true; t.FontFace = Font.new("rbxasset://fonts/families/PressStart2P.json"); t.TextColor3 = RGB(255, 80, 170); t.Text = "SHOWTIME"; t.Parent = sg
	scrapSpots(f, y, { { -44, 22 }, { -36, 48 }, { -44, 74 }, { 0, 34 }, { 5, 58 }, { -5, 78 }, { 44, 22 }, { 36, 48 }, { 44, 74 }, { -48, 104, 3.1 }, { 48, 104, 3.1 }, { 24, 106, 3.1 }, { -24, 106, 3.1 }, { 74, 60 }, { 78, 70 }, { 70, 76 }, { 30, 84 } })
	marker(f, "Home", V(0, y + 3, 116)); f:SetAttribute("Height", 20)
	-- L3 Scooping Room
	f, y = level(3, "SCOOPING ROOM"), -120
	shell(f, y, 29, RGB(66, 68, 70), M.DiamondPlate, RGB(78, 74, 68), M.Metal)
	local sr = prop(f, "ScoopRoom", C(0, y + .1, 84)); sr:SetAttribute("Pivot", sr:GetPivot())
	for i = 0, 27 do local a = math.rad(i / 28 * 360); local p = V(math.sin(a) * 24.4, 0, -math.cos(a) * 24.4); if not (p.Z < -12 and math.abs(p.X) < 21) then solid(f, V(5.8, 27, .8), C(V(0, y + 13.5, 84) + p) * ANG(0, -a, 0)) end end
	belt(f, y, 46, -48, 6, -1)
	for _, x in { -42, 42 } do for i = 0, 2 do part(f, "Crate", V(7, 6, 7), V(x + (i % 2) * 4, y + 3, 72 + i * 15), RGB(82, 74, 58), M.Metal) end end
	for _, q in { { -40, 26 }, { 40, 26 }, { 0, 26 }, { -46, 80 }, { 46, 80 }, { 0, 114 } } do lamp(f, V(q[1], y + 16, q[2]), RGB(255, 190, 130), 34, 1.0) end
	lamp(f, V(0, y + 25, 80), RGB(255, 70, 50), 40, 2.2, "SpotLight"); lamp(f, V(0, y + 24.6, 70), RGB(255, 214, 170), 22, .7)
	scrapSpots(f, y, { { -44, 24 }, { 42, 24 }, { -30, 60 }, { 30, 60 }, { -52, 78 }, { 52, 82 }, { -8, 80, .2 }, { 8, 88, .2 }, { -4, 94, .2 }, { 6, 76, .2 }, { -40, 112 }, { 40, 112 }, { 0, 115 }, { 74, 60 }, { 78, 70 }, { 70, 76 }, { -12, 70, .2 } })
	marker(f, "Home", V(-14, y + .1, 92)); f:SetAttribute("Height", 29)
	-- shaft
	local s = Instance.new("Model"); s.Name = "Shaft"; s.Parent = map; local top, bot = 122, -190; local h, mid = top - bot, (top + bot) / 2
	for _, x in { -11.5, 11.5 } do part(s, "Wall", V(1, h, 20), V(x, mid, 0), RGB(48, 46, 46), M.Concrete); part(s, "Rail", V(.5, h, .8), V(x * .93, mid, 0), RGB(130, 130, 134), M.Metal, { CanCollide = false }) end
	part(s, "Wall", V(24, h, 1), V(0, mid, -10.2), RGB(48, 46, 46), M.Concrete); part(s, "Top", V(24, 1, 21), V(0, top, 0), RGB(30, 30, 32), M.Metal); part(s, "Pit", V(24, 1, 21), V(0, bot, 0), RGB(24, 24, 26), M.Metal)
	for _, g in { { 122, 19 }, { -1, -40 }, { -61, -91 }, { -121, -190 } } do part(s, "Front", V(24, g[1] - g[2], 1), V(0, (g[1] + g[2]) / 2, 9.8), RGB(48, 46, 46), M.Concrete) end
	for i = 0, 22 do local sx = i % 2 == 0 and -1 or 1; local q = part(s, "ShaftLamp", V(.3, .7, .5), V(sx * 10.9, 102 - i * 12.5, -6), RGB(255, 160, 90), M.Neon, { CanCollide = false }); local l = Instance.new("PointLight"); l.Color, l.Range, l.Brightness, l.Shadows = RGB(255, 140, 80), 17, 1.1, false; l.Parent = q end   -- whoever is climbing shows up as they pass
	for i = 0, 26 do local yy = 105 - i * 11; part(s, "Mark", V(8, .4, .2), V(0, yy, -9.6), RGB(200, 40, 30), M.Neon, { CanCollide = false }) end
	-- lift cab: one physics assembly on a rail so players ride it
	local lift = Instance.new("Model"); lift.Name = "Lift"; lift.Parent = map
	local rail = part(s, "RailAnchor", V(1, 1, 1), V(0, 30, 0), nil, nil, { Transparency = 1, CanCollide = false }); local fl = part(lift, "CabFloor", V(19.4, .9, 14.4), V(0, -.2, -.4), nil, nil, { Transparency = 1, CastShadow = false }); lift.PrimaryPart = fl; fl.Anchored = false; fl.CustomPhysicalProperties = PhysicalProperties.new(4, .9, 0)
	local function w(p) p.Anchored = false; p.Massless = p ~= fl; if p ~= fl then local c = Instance.new("WeldConstraint"); c.Part0, c.Part1 = fl, p; c.Parent = p end end
	local function wall(size, pos) local q = solid(lift, size, pos); q.Name = "CabWall"; w(q) end
	wall(V(.6, 11, 13), V(-9.4, 5.5, -.8)); wall(V(.6, 11, 13), V(9.4, 5.5, -.8)); wall(V(18, 11, .6), V(0, 5.5, -7.6)); wall(V(19, .6, 15), V(0, 11.6, -.3)); wall(V(3.6, 11, .5), V(-7.5, 5.5, 6.9)); wall(V(3.6, 11, .5), V(7.5, 5.5, 6.9))
	local cab = prop(lift, "Elevator", C(0, 0, 0)); cab.Name = "Cab"
	for _, p in cab:GetChildren() do if p:IsA("BasePart") then p.Anchored = false; if p.Name:sub(1, 4) == "Door" then local wl = Instance.new("Weld"); wl.Name = "Slide"; wl.Part0, wl.Part1 = fl, p; wl.C0 = fl.CFrame:Inverse() * p.CFrame; wl:SetAttribute("Rest", wl.C0); wl.Parent = p else w(p) end end end
	cab.Cab_008.Transparency = 1                                          -- the floor is ours: plates round a grate, so the shaft below shows
	for _, q in { { 19.4, 5.1, 0, -5.05 }, { 19.4, 1.8, 0, 5.9 }, { 5.7, 7.5, -6.85, 1.25 }, { 5.7, 7.5, 6.85, 1.25 } } do w(part(lift, "FloorPlate", V(q[1], .3, q[2]), V(q[3], .1, q[4]), RGB(58, 56, 58), M.DiamondPlate, { CanCollide = false })) end
	for i = 0, 7 do w(part(lift, "Grate", V(.1, .3, 7.5), V(-3.5 + i, .08, 1.25), RGB(40, 40, 42), M.Metal, { CanCollide = false })) end; for i = 0, 2 do w(part(lift, "Grate", V(8, .24, .1), V(0, .08, -.6 + i * 1.9), RGB(40, 40, 42), M.Metal, { CanCollide = false })) end
	for _, s in { -1, 1 } do w(part(lift, "GrateRim", V(.4, .34, 7.9), V(s * 4, .1, 1.25), RGB(212, 160, 34), M.Metal, { CanCollide = false })); w(part(lift, "GrateRim", V(8.4, .34, .4), V(0, .1, 1.25 + s * 3.75), RGB(212, 160, 34), M.Metal, { CanCollide = false })) end
	local gate = solid(lift, V(11, 11, .5), V(0, 5.5, 6.9)); gate.Name = "CabGate"; w(gate)
	local lm = lamp(lift, V(0, 11, -1), RGB(255, 226, 180), 22, 1.6); lm.Name = "CabLamp"; w(lm)
	local hop = part(lift, "Load", V(4, .4, 3), V(0, .3, -5.4), RGB(212, 160, 34), M.DiamondPlate); w(hop); prompt(hop, "Load", "Lift", 0, 10)
	local lev = prop(lift, "Crank", C(7.2, 0, -2.6) * YAW(90), .8); lev.Name = "Crank"; for _, p in lev:GetChildren() do p.Anchored = false; w(p); if p.Name == "Wheel" then p.Color, p.Material = RGB(128, 34, 26), M.Metal end end
	local lp = part(lift, "Go", V(1, 1, 1), V(6, 3, -2.6), nil, nil, { Transparency = 1, CanCollide = false }); w(lp); prompt(lp, "Down", "Lift", .6, 7)
	local lu = part(lift, "GoUp", V(1, 1, 1), V(6, 3, -2.6), nil, nil, { Transparency = 1, CanCollide = false }); w(lu); local uq = prompt(lu, "Up", "Lift", .6, 7); uq.KeyboardKeyCode = Enum.KeyCode.Q; uq.GamepadKeyCode = Enum.KeyCode.ButtonY; uq.UIOffset = Vector2.new(0, -76)
	for _, q in { { "ScreenBack", V(.5, 3.9, 2.9), 8.35, RGB(66, 62, 58) }, { "ShaftScreen", V(.1, 3.5, 2.5), 8.07, RGB(4, 10, 6) } } do local m = part(lift, q[1], q[2], V(0, 0, 0), q[4], M.Metal, { CanCollide = false }); m.CFrame = C(q[3], 6.9, -2.6) * ANG(0, 0, math.rad(-8)); w(m) end -- CRT over the crank: the lift, and whoever is under it
	for _, y0 in { 3 } do local sp = part(lift, "Spawn", V(1, 1, 1), V(0, y0, -1), nil, nil, { Transparency = 1, CanCollide = false }); w(sp) end
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment"); a0.Parent = rail; a1.Parent = fl; a0.WorldCFrame = C(0, -.2, -.4) * ANG(0, 0, math.rad(90)); a1.WorldCFrame = a0.WorldCFrame
	local pr = Instance.new("PrismaticConstraint"); pr.Name = "Hoist"; pr.Attachment0, pr.Attachment1 = a0, a1; pr.ActuatorType = Enum.ActuatorType.Servo; pr.ServoMaxForce = 1e8; pr.Speed = 9; pr.LinearResponsiveness = 40; pr.Parent = fl
	for _, p in lift:GetChildren() do if p.Name == "Grate" then p.CastShadow = false end end -- its bars striped whoever is under it
	local PS = game:GetService("PhysicsService"); for _, g in { "N5Lift", "N5Building" } do if not PS:IsCollisionGroupRegistered(g) then PS:RegisterCollisionGroup(g) end end; PS:CollisionGroupSetCollidable("N5Lift", "N5Building", false) -- the lift can never wedge against the building
	for _, p in map:GetDescendants() do if p:IsA("BasePart") then p.CollisionGroup = p:IsDescendantOf(lift) and "N5Lift" or "N5Building" end end
	map.Parent = workspace
	return "map " .. #map:GetDescendants()
end

function B.light()
	local L = game.Lighting; L:ClearAllChildren()
	L.Ambient, L.OutdoorAmbient, L.Brightness, L.ClockTime, L.ExposureCompensation = RGB(96, 92, 110), RGB(60, 60, 70), 0, 0, .15
	pcall(function() L.LightingStyle = Enum.LightingStyle.Realistic end)
	local a = Instance.new("Atmosphere"); a.Density = .2; a.Haze = 1.6; a.Color = RGB(20, 16, 26); a.Decay = RGB(10, 8, 14); a.Parent = L
	local c = Instance.new("ColorCorrectionEffect"); c.Contrast = .1; c.TintColor = RGB(236, 230, 246); c.Parent = L; local b = Instance.new("BloomEffect"); b.Intensity = .5; b.Size = 20; b.Threshold = 1.9; b.Parent = L
	game.Players.CharacterAutoLoads = false; game.StarterPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	local bp = workspace:FindFirstChild("Baseplate"); if bp then bp:Destroy() end
	return "light"
end
return B

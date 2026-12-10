-- Builds ReplicatedStorage.FlashlightTemplateTemu (Temu Flashlight gamepass viewmodel/third-person model), pure Studio parts.
-- Run once per place from the Studio MCP execute_luau (Edit mode). Re-running replaces the old model. 10 Dec 2026, Stark's Claude.
-- Space: Body at the origin, front (lens) toward -Z, up +Y. Flashlight / OtherFlashlights clone it and keep every extra part at its
-- offset from Body; Lens and Led are placed by their "Z" attribute (like the default torch). Model attributes: Muzzle (Z of the
-- light source), Cell1..Cell5 are battery bars the Flashlight script colours by charge.
local RS = game:GetService("ReplicatedStorage")
local old = RS:FindFirstChild("FlashlightTemplateTemu"); if old then old:Destroy() end
local m = Instance.new("Model"); m.Name = "FlashlightTemplateTemu"
local function C(r, g, b) return Color3.fromRGB(r, g, b) end
local BLACK, DARK, GREY, CHROME, GOLD, RED = C(22, 23, 27), C(44, 46, 52), C(78, 80, 88), C(206, 210, 216), C(220, 172, 62), C(214, 30, 30)
local function part(name, size, cf, color, mat, cyl)
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.CFrame = cf; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic
	if cyl then p.Shape = Enum.PartType.Cylinder end
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = m
	return p
end
local ZAX = CFrame.Angles(0, math.pi / 2, 0)           -- cylinders: local X (their axis) -> world Z
local function cyl(name, len, dia, pos, color, mat) return part(name, Vector3.new(len, dia, dia), CFrame.new(pos) * ZAX, color, mat, true) end
local B = part("Body", Vector3.new(0.64, 0.50, 1.00), CFrame.new(0, 0, 0), BLACK, Enum.Material.Metal)
m.PrimaryPart = B
-- bumpers along the bottom and top edges, side plates, rear cap
part("BumperL", Vector3.new(0.05, 0.40, 1.04), CFrame.new(-0.335, 0, 0), DARK)
part("BumperR", Vector3.new(0.05, 0.40, 1.04), CFrame.new(0.335, 0, 0), DARK)
part("BumperBottom", Vector3.new(0.60, 0.05, 1.06), CFrame.new(0, -0.27, 0), DARK)
part("PlateL", Vector3.new(0.02, 0.26, 0.56), CFrame.new(-0.36, 0.02, 0.1), GREY, Enum.Material.Metal)
part("PlateR", Vector3.new(0.02, 0.26, 0.56), CFrame.new(0.36, 0.02, 0.1), GREY, Enum.Material.Metal)
for i = 1, 4 do                                                    -- vent slats on both side plates
	part("VentL" .. i, Vector3.new(0.025, 0.16, 0.03), CFrame.new(-0.372, 0.02, -0.08 + i * 0.1), BLACK)
	part("VentR" .. i, Vector3.new(0.025, 0.16, 0.03), CFrame.new(0.372, 0.02, -0.08 + i * 0.1), BLACK)
end
part("RearCap", Vector3.new(0.58, 0.44, 0.06), CFrame.new(0, 0, 0.53), GREY, Enum.Material.Metal)
part("RearLatch", Vector3.new(0.20, 0.08, 0.04), CFrame.new(0, -0.12, 0.58), DARK)
-- lens barrel at the front: housing, chrome bezel, silver reflector, glass (Lens) and a bright centre bulb (Led)
cyl("Barrel", 0.28, 0.62, Vector3.new(0, 0, -0.64), BLACK, Enum.Material.Metal)
cyl("BarrelRing", 0.05, 0.70, Vector3.new(0, 0, -0.60), DARK)
cyl("Bezel", 0.06, 0.66, Vector3.new(0, 0, -0.77), CHROME, Enum.Material.Metal)
cyl("Reflector", 0.02, 0.56, Vector3.new(0, 0, -0.75), C(236, 238, 242), Enum.Material.Metal)
local lens = part("Lens", Vector3.new(0.02, 0.56, 0.56), CFrame.new(0, 0, -0.80) * ZAX, C(255, 246, 220), Enum.Material.Glass, true)
lens:SetAttribute("Z", -0.80); lens.Transparency = 0.2
local led = part("Led", Vector3.new(0.02, 0.22, 0.22), CFrame.new(0, 0, -0.78) * ZAX, C(255, 252, 240), Enum.Material.Neon, true)
led:SetAttribute("Z", -0.78)
-- gold front housing above the lens with four small lights (2 x 2)
part("GoldHousing", Vector3.new(0.50, 0.24, 0.46), CFrame.new(0, 0.37, -0.30), GOLD, Enum.Material.Metal)
part("GoldTrim", Vector3.new(0.54, 0.04, 0.50), CFrame.new(0, 0.50, -0.30), C(170, 128, 40), Enum.Material.Metal)
for ix = -1, 1, 2 do for iy = -1, 1, 2 do
	cyl("SmallLight" .. ix .. iy, 0.03, 0.13, Vector3.new(ix * 0.11, 0.37 + iy * 0.055, -0.535), C(255, 250, 225), Enum.Material.Neon)
	cyl("SmallRing" .. ix .. iy, 0.02, 0.16, Vector3.new(ix * 0.11, 0.37 + iy * 0.055, -0.525), C(120, 92, 30), Enum.Material.Metal)
end end
-- carry handle on top with three red buttons
part("PostFront", Vector3.new(0.09, 0.22, 0.09), CFrame.new(0, 0.36, 0.02), DARK)
part("PostRear", Vector3.new(0.09, 0.22, 0.09), CFrame.new(0, 0.36, 0.44), DARK)
part("HandleBar", Vector3.new(0.13, 0.08, 0.60), CFrame.new(0, 0.50, 0.23), BLACK)
part("HandleGrip", Vector3.new(0.15, 0.05, 0.36), CFrame.new(0, 0.50, 0.23), GREY)
for i = 0, 2 do
	local b = cyl("RedButton" .. i, 0.035, 0.07, Vector3.new(0, 0.55, 0.06 + i * 0.17), RED, Enum.Material.SmoothPlastic)
	b.CFrame = CFrame.new(0, 0.55, 0.06 + i * 0.17) * CFrame.Angles(0, 0, math.pi / 2)
end
part("RedLampA", Vector3.new(0.06, 0.03, 0.06), CFrame.new(-0.18, 0.255, 0.30), RED, Enum.Material.Neon)
part("RedLampB", Vector3.new(0.06, 0.03, 0.06), CFrame.new(0.18, 0.255, 0.30), RED, Enum.Material.Neon)
-- battery bars on the top rear of the body (the Flashlight script lights them by charge)
for i = 1, 5 do
	local c = part("Cell" .. i, Vector3.new(0.05, 0.025, 0.07), CFrame.new(-0.12 + (i - 1) * 0.06, 0.262, 0.18), C(60, 255, 120), Enum.Material.Neon)
end
m:SetAttribute("Muzzle", -0.90)
m.Parent = RS
return "built " .. #m:GetChildren() .. " parts"

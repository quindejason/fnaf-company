-- Builds ReplicatedStorage.CupcakeCompanion + ReplicatedStorage.CupcakeAnimator in the open place.
-- Run from the Studio command bar / MCP in Edit mode. Safe to re-run (replaces both).
local IS = game:GetService("InsertService")
local RS = game:GetService("ReplicatedStorage")
local PARTS_ASSET, MODULE_ASSET = 120050967668592, 94004309365624
local EYE_TEX, CANDLE_TEX = "rbxassetid://99265945849952", "rbxassetid://140296011385183"

local pkg = IS:LoadAsset(MODULE_ASSET)
local mod = pkg:FindFirstChild("CupcakeAnimator", true)
local oldMod = RS:FindFirstChild("CupcakeAnimator"); if oldMod then oldMod:Destroy() end
mod.Parent = RS; pkg:Destroy()

local srcRoot = IS:LoadAsset(PARTS_ASSET)
local src = srcRoot:FindFirstChild("CupcakeCompanion_Parts", true)
local P = {}
for _, p in src:GetChildren() do P[p.Name] = p end
local old = RS:FindFirstChild("CupcakeCompanion"); if old then old:Destroy() end
local model = Instance.new("Model"); model.Name = "CupcakeCompanion"
local bodyM = Instance.new("Model", model); bodyM.Name = "Body"
local faceM = Instance.new("Model", model); faceM.Name = "Face"
local GROUND = -0.553
local root = Instance.new("Part")
root.Name = "Root"; root.Size = Vector3.new(0.6, 0.1, 0.6); root.Transparency = 1
root.CanCollide = false; root.CanTouch = false; root.CanQuery = false
root.CFrame = CFrame.new(0, GROUND, 0); root.Parent = model
local spec = {
	{ "CC_Base", "CupcakeBase", bodyM, Color3.fromRGB(246, 236, 222), Enum.Material.SmoothPlastic },
	{ "CC_Frosting", "Frosting", bodyM, Color3.fromRGB(255, 118, 172), Enum.Material.SmoothPlastic },
	{ "CC_Candle", "Candle", bodyM, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, CANDLE_TEX },
	{ "CC_Flame", "Flame", bodyM, Color3.fromRGB(255, 105, 25), Enum.Material.Neon },
	{ "CC_LEye", "LeftEye", faceM, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, EYE_TEX },
	{ "CC_REye", "RightEye", faceM, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, EYE_TEX },
	{ "CC_LLid", "LeftLid", faceM, Color3.fromRGB(22, 16, 22), Enum.Material.SmoothPlastic },
	{ "CC_RLid", "RightLid", faceM, Color3.fromRGB(22, 16, 22), Enum.Material.SmoothPlastic },
	{ "CC_Mouth", "Mouth", faceM, Color3.fromRGB(250, 244, 228), Enum.Material.SmoothPlastic },
}
local parts = {}
for _, s in spec do
	local p = P[s[1]]:Clone()
	p.Name = s[2]; p.Color = s[4]; p.Material = s[5]; p.TextureID = s[6] or ""
	p.Anchored = false; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.Massless = true
	p.CastShadow = (s[2] ~= "Flame")
	p.Parent = s[3]; parts[s[2]] = p
end
local function joint(name, p0, p1, pivot)
	local m = Instance.new("Motor6D"); m.Name = name; m.Part0 = p0; m.Part1 = p1
	m.C0 = p0.CFrame:Inverse() * pivot; m.C1 = p1.CFrame:Inverse() * pivot
	m.Parent = p0
end
joint("BodyJoint", root, parts.CupcakeBase, CFrame.new(0, GROUND, 0))
joint("FrostingJoint", parts.CupcakeBase, parts.Frosting, CFrame.new(0, 0.12, 0))
local c = parts.Candle
joint("CandleJoint", parts.Frosting, c, CFrame.new(c.Position.X, c.Position.Y - c.Size.Y / 2, c.Position.Z))
local f = parts.Flame
joint("FlameJoint", c, f, CFrame.new(f.Position.X, f.Position.Y - f.Size.Y / 2 + 0.03, f.Position.Z))
local mo = parts.Mouth
joint("MouthJoint", parts.Frosting, mo, CFrame.new(mo.Position.X, mo.Position.Y + mo.Size.Y / 2, mo.Position.Z))
for _, side in { "Left", "Right" } do
	local eye = parts[side .. "Eye"]
	joint(side .. "EyeJoint", parts.Frosting, eye, CFrame.new(eye.Position))
	joint(side .. "LidJoint", parts.Frosting, parts[side .. "Lid"], CFrame.new(eye.Position))
end
root.Anchored = true
local light = Instance.new("PointLight"); light.Name = "CandleLight"; light.Color = Color3.fromRGB(255, 170, 90)
light.Brightness = 0.8; light.Range = 5; light.Shadows = false; light.Parent = f
model.PrimaryPart = root
srcRoot:Destroy()
model:ScaleTo(0.85) -- bigger (Stark, 10 Dec 2026); was 0.55
model.Parent = RS
local ok, A = pcall(require, mod)
return "installed; module ok=" .. tostring(ok) .. " clips=" .. tostring(ok and #A.Clips) .. " size=" .. tostring(model:GetExtentsSize())

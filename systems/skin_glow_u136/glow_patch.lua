-- u136 (20 Dec 2026, Hannah): the Haunted Lantern's inner light and the Christmas tree's star take the flashlight beam
-- colour, and go dark when the flashlight is off. Run in each place (Edit). Idempotent.
local RS = game:GetService("ReplicatedStorage")
local SP = game:GetService("StarterPlayer").StarterPlayerScripts
local SS = game:GetService("ServerStorage")
local out = {}
-- backup
local bk = SS:FindFirstChild("Backup_u136_SkinGlow") or Instance.new("Folder")
bk.Name = "Backup_u136_SkinGlow"; bk.Parent = SS
for _, n in ipairs({ "Flashlight", "OtherFlashlights" }) do
	local s = SP:FindFirstChild(n)
	if s and not bk:FindFirstChild(n) then local c = s:Clone(); c.Disabled = true; c.Parent = bk end
end
for _, n in ipairs({ "FlashlightTemplateLantern", "FlashlightTemplateXmas" }) do
	local t = RS:FindFirstChild(n)
	if t and not bk:FindFirstChild(n) then t:Clone().Parent = bk end
end
-- module
local mod = RS:FindFirstChild("SkinGlow") or Instance.new("ModuleScript")
mod.Name = "SkinGlow"
mod.Source = [==[
-- SkinGlow (u136, 20 Dec 2026, Hannah: "make the lantern internal light the same color as the flashlight light, and make
-- the star on the tip of the christmas tree flashlight also the same color as your flashlight beam ... turn off when the
-- flashlight is off and on when its on"). Parts of a flashlight skin template with attribute BeamGlow = true glow in the
-- beam colour while the torch is on. Off: colour OffColor, material OffMaterial (default SmoothPlastic), transparency OffT.
-- Used by Flashlight (your own torch) and OtherFlashlights (teammates' torches).
local M = {}
local BLACK = Color3.new(0, 0, 0)
function M.collect(parts)
	local g = {}
	for _, p in ipairs(parts) do if p:IsA("BasePart") and p:GetAttribute("BeamGlow") then table.insert(g, p) end end
	return g
end
function M.apply(parts, on: boolean, color: Color3, k: number?)
	local dim = math.clamp(1 - (k or 1), 0, 1) * 0.5
	for _, p in ipairs(parts) do
		if on then
			local c = color:Lerp(BLACK, dim)
			if p.Color ~= c then p.Color = c end
			if p.Material ~= Enum.Material.Neon then p.Material = Enum.Material.Neon end
			local t = p:GetAttribute("OnT")
			if t and p.Transparency ~= t then p.Transparency = t end
		else
			local c = p:GetAttribute("OffColor") or Color3.fromRGB(60, 55, 48)
			if p.Color ~= c then p.Color = c end
			local m = Enum.Material[p:GetAttribute("OffMaterial") or "SmoothPlastic"]
			if p.Material ~= m then p.Material = m end
			local t = p:GetAttribute("OffT")
			if t and p.Transparency ~= t then p.Transparency = t end
		end
	end
end
return M
]==]
mod.Parent = RS
-- template parts
local function mark(tn, pn, offC, offM, onT, offT)
	local t = RS:FindFirstChild(tn); local p = t and t:FindFirstChild(pn)
	if not p then table.insert(out, "missing " .. tn .. "." .. pn); return end
	p:SetAttribute("BeamGlow", true); p:SetAttribute("OffColor", offC); p:SetAttribute("OffMaterial", offM)
	if onT then p:SetAttribute("OnT", onT) end; if offT then p:SetAttribute("OffT", offT) end
end
mark("FlashlightTemplateLantern", "Glass", Color3.fromRGB(78, 70, 62), "Glass", 0.25, 0.35)
mark("FlashlightTemplateLantern", "Glow", Color3.fromRGB(58, 50, 42), "SmoothPlastic")
mark("FlashlightTemplateLantern", "Runes", Color3.fromRGB(70, 58, 44), "SmoothPlastic")
mark("FlashlightTemplateXmas", "Star", Color3.fromRGB(196, 150, 40), "SmoothPlastic")
mark("FlashlightTemplateXmas", "StarCore", Color3.fromRGB(150, 128, 70), "SmoothPlastic")
-- Flashlight (own torch)
local function patch(s, old, new, tag)
	if s.Source:find(new, 1, true) then table.insert(out, tag .. " already"); return end
	local a, b = s.Source:find(old, 1, true)
	if not a then table.insert(out, tag .. " NOT FOUND"); return end
	s.Source = s.Source:sub(1, a - 1) .. new .. s.Source:sub(b + 1)
	table.insert(out, tag .. " ok")
end
local F = SP:FindFirstChild("Flashlight")
if F then
	patch(F, "local function buildModel(skin)", "local SkinGlow = require(RS:WaitForChild(\"SkinGlow\"))   -- u136: lantern / tree star glow in the beam colour\nlocal glows = {}\nlocal function buildModel(skin)", "F1")
	patch(F, "\tlocal tpl = if tname then RS:FindFirstChild(tname) else template\n\tif not tpl then warn(", "\tglows = {}   -- u136\n\tlocal tpl = if tname then RS:FindFirstChild(tname) else template\n\tif not tpl then warn(", "F2")
	patch(F, "\tif temu then\n\t\tmuzzleZ =", "\tglows = SkinGlow.collect(folder:GetChildren())   -- u136\n\tif temu then\n\t\tmuzzleZ =", "F3")
	patch(F, "\t\tlens.Transparency = on and (LENS_ON + (1 - k) * 0.3) or LENS_OFF\n\tend\nend)", "\t\tlens.Transparency = on and (LENS_ON + (1 - k) * 0.3) or LENS_OFF\n\tend\n\tSkinGlow.apply(glows, on and not stowed and not film and k > 0.05, spot.Color, k)   -- u136\nend)", "F4")
else table.insert(out, "no Flashlight") end
local O = SP:FindFirstChild("OtherFlashlights")
if O then
	patch(O, "local root = Instance.new(\"Folder\")", "local SkinGlow = require(RS:WaitForChild(\"SkinGlow\"))   -- u136\nlocal root = Instance.new(\"Folder\")", "O1")
	patch(O, "extras = extras, model = m,", "extras = extras, glows = SkinGlow.collect(m:GetChildren()), model = m,", "O2")
	patch(O, "\t\t\t\tr.source.CFrame = grip * CFrame.new(0, 0, r.muzzle)", "\t\t\t\tSkinGlow.apply(r.glows, on, bc, dim)   -- u136\n\t\t\t\tr.source.CFrame = grip * CFrame.new(0, 0, r.muzzle)", "O3")
else table.insert(out, "no OtherFlashlights") end
return table.concat(out, "\n")

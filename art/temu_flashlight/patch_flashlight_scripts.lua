-- Patches Nights 1-3's StarterPlayerScripts.Flashlight and OtherFlashlights for the Temu Flashlight gamepass (10 Dec 2026, Stark's Claude).
-- Run per place from the Studio MCP execute_luau (Edit mode) AFTER build_temu_flashlight.lua. Each edit is a plain-text find that must
-- match exactly once, so it fails loudly (and changes nothing in that script) if another thread changed the script since.
-- Temu owners: ReplicatedStorage.FlashlightTemplateTemu in hand, brighter, wider, farther, battery x TEMU_BATTERY. Non-owners unchanged.
local RS = game:GetService("ReplicatedStorage")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local report = {}
local function patch(script, edits, tag)
	if script.Source:find(tag, 1, true) then table.insert(report, script.Name .. ": already patched"); return end
	local src = script.Source
	for i, e in ipairs(edits) do
		local s, f = src:find(e[1], 1, true)
		assert(s, script.Name .. ": edit " .. i .. " anchor not found: " .. e[1]:sub(1, 60))
		assert(not src:find(e[1], f + 1, true), script.Name .. ": edit " .. i .. " anchor not unique")
		src = src:sub(1, s - 1) .. e[2] .. src:sub(f + 1)
	end
	script.Source = src
	table.insert(report, script.Name .. ": patched " .. #edits .. " edits")
end

local fl = SPS:FindFirstChild("Flashlight")
local startMark = 'local template = RS:WaitForChild("FlashlightTemplate", 15)'
local endMark = "local pieces = {}"
local fsrc = fl.Source
local a = fsrc:find(startMark, 1, true); local b = fsrc:find(endMark, 1, true)
assert(a and b and a < b, "Flashlight: model block markers not found")
local oldBlock = fsrc:sub(a, b - 1)
local newBlock = [[
-- TEMU (u95, Stark's Claude, 10 Dec 2026): owners of the "temu_flashlight" pass hold ReplicatedStorage.FlashlightTemplateTemu instead
-- (big black lantern torch: gold light housing, red buttons, battery bars) with a brighter, wider, farther beam and ~2.5x battery.
-- Ownership only through Monetization.owns (the Pass_temu_flashlight attribute), so devs who are given every pass get it too.
local Mon = require(RS:WaitForChild("Monetization"))
local TEMU_BRIGHT, TEMU_RANGE, TEMU_RANGE_CAP, TEMU_ANGLE, TEMU_FILL, TEMU_BATTERY = 1.5, 1.5, 120, 1.3, 1.6, 2.5
local TEMU_VM = 0.5   -- the model is drawn at this scale in first person (still ~2x the default torch's width) so it never fills the screen
local TEMU_GRIP = CFrame.new(0.14, -0.07, -0.15)   -- nudge from the default grip
local template = RS:WaitForChild("FlashlightTemplate", 15)
local templateTemu = RS:FindFirstChild("FlashlightTemplateTemu")
local body, lens, led
local extras, cells = {}, {}
local curTemu, muzzleZ = false, -0.42
local function isTemu() return templateTemu ~= nil and Mon.owns(player, "temu_flashlight") end
local function buildModel(temu)
	curTemu = temu
	for _, c in ipairs(folder:GetChildren()) do c:Destroy() end
	body, lens, led, extras, cells, muzzleZ = nil, nil, nil, {}, {}, -0.42
	local tpl = temu and templateTemu or template
	if not tpl then warn("FlashlightTemplate missing: the beam still works, but there is no model in your hand"); return end
	local clone = tpl:Clone()
	body, lens, led = clone:WaitForChild("Body"), clone:WaitForChild("Lens"), clone:WaitForChild("Led")
	local bcf = body.CFrame
	local sc = temu and TEMU_VM or 1
	for _, p in ipairs(clone:GetChildren()) do
		if p:IsA("BasePart") then
			local rel = bcf:ToObjectSpace(p.CFrame)
			if temu then p.Size *= sc end
			p.Parent = folder
			if p ~= body and p ~= lens and p ~= led then
				table.insert(extras, { part = p, rel = CFrame.new(rel.Position * sc) * (rel - rel.Position), small = p.Name:sub(1, 5) == "Small" and p.Name:sub(1, 9) ~= "SmallRing" })
				if p.Name:sub(1, 4) == "Cell" then cells[tonumber(p.Name:sub(5))] = p end
			end
		end
	end
	if temu then
		muzzleZ = (clone:GetAttribute("Muzzle") or -0.9) * sc
		lens:SetAttribute("Z", (lens:GetAttribute("Z") or -0.8) * sc); led:SetAttribute("Z", (led:GetAttribute("Z") or -0.78) * sc)
	end
end
buildModel(isTemu())

]]
-- Night 1/2/3 differ in a few lines: pick the variant that is present (found when applying on 10 Dec 2026)
local function has(x) return fsrc:find(x, 1, true) ~= nil end
local pctLine = has("	local pct = robbed and 0 or math.floor(battery * 100 + 0.5) / 100\n") and "	local pct = robbed and 0 or math.floor(battery * 100 + 0.5) / 100\n" or "	local pct = math.floor(battery * 100 + 0.5) / 100\n"   -- Night 2 has "robbed"
local rangeOld = has("spot.Range = math.min(70, BASE_RANGE") and 70 or 80                        -- Night 2 caps at 70
local fedits = {
	{ "return BASE_CAPACITY * (1 + 0.25 * tier) * (1 + 0.04 * lvl)", "return BASE_CAPACITY * (1 + 0.25 * tier) * (1 + 0.04 * lvl) * (curTemu and TEMU_BATTERY or 1)" },
	{ "	dt = math.min(dt, 0.1)\n", "	dt = math.min(dt, 0.1)\n	local wantTemu = isTemu(); if wantTemu ~= curTemu then buildModel(wantTemu) end   -- pass arrived / changed\n" },
	{ "CFrame.new(0.66, -0.52, -1.75)).Position", "CFrame.new(0.66, -0.52, curTemu and -2.1 or -1.75)).Position" },
	{ "local base = cam.CFrame * sway * grip0\n", "local base = cam.CFrame * sway * grip0 * (curTemu and TEMU_GRIP or CFrame.identity)\n" },
	{ "	for _, g in ipairs(pieces) do", "	if body then for _, e in ipairs(extras) do e.part.CFrame = base * e.rel end end\n	for _, g in ipairs(pieces) do" },
	{ "local muzzle = (base * CFrame.new(0, 0, -0.42)).Position", "local muzzle = (base * CFrame.new(0, 0, muzzleZ)).Position" },
	{ pctLine, pctLine .. [[
	if curTemu then   -- Temu: five battery bars on top of the body
		local litN, low = math.ceil(battery * 5 - 0.001), battery < 0.25
		for i, c in pairs(cells) do
			local lit = i <= litN
			c.Color = lit and (low and Color3.fromRGB(255, 70, 50) or Color3.fromRGB(60, 255, 120)) or Color3.fromRGB(28, 38, 32)
			c.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
		end
		for _, e in ipairs(extras) do
			if e.small then
				e.part.Color = (on and not stowed) and Color3.fromRGB(255, 250, 225) or Color3.fromRGB(70, 66, 60)
				e.part.Material = (on and not stowed and k > 0.4) and Enum.Material.Neon or Enum.Material.SmoothPlastic
			end
		end
	end
]] },
	{ "spot.Brightness = BASE_BRIGHTNESS * k * (tier >= 1 and 1.45 or 1) * beam", "spot.Brightness = BASE_BRIGHTNESS * k * (tier >= 1 and 1.45 or 1) * beam * (curTemu and TEMU_BRIGHT or 1)" },
	{ "spot.Range = math.min(" .. rangeOld .. ", BASE_RANGE * (tier >= 1 and 1.3 or 1) * beam)", "spot.Range = math.min(curTemu and TEMU_RANGE_CAP or " .. rangeOld .. ", BASE_RANGE * (tier >= 1 and 1.3 or 1) * beam * (curTemu and TEMU_RANGE or 1))" },
	{ "spot.Angle = math.min(120, BASE_ANGLE * WIDE * (tier >= 1 and 1.25 or 1))", "spot.Angle = math.min(120, BASE_ANGLE * WIDE * (tier >= 1 and 1.25 or 1) * (curTemu and TEMU_ANGLE or 1))" },
}
if has("fill.Brightness = FILL * k\n") then   -- Night 3
	table.insert(fedits, { "fill.Brightness = FILL * k\n", "fill.Brightness = FILL * k * (curTemu and TEMU_FILL or 1)\n	fill.Range = curTemu and 34 or 24\n" })
elseif has("fill.Brightness = (0.18 + 1.1 * ventK) * k\n") then   -- Night 2 (vent boost)
	table.insert(fedits, { "fill.Brightness = (0.18 + 1.1 * ventK) * k\n", "fill.Brightness = (0.18 + 1.1 * ventK) * k * (curTemu and TEMU_FILL * 2 or 1)\n" })
	table.insert(fedits, { "fill.Range = 16 - 4 * ventK\n", "fill.Range = (16 - 4 * ventK) + (curTemu and 14 or 0)\n" })
else   -- Night 1
	table.insert(fedits, { "fill.Brightness = 0.18 * k\n", "fill.Brightness = 0.18 * k * (curTemu and TEMU_FILL * 2 or 1)\n	fill.Range = curTemu and 30 or 16\n" })
end
-- first edit: replace the model block itself
table.insert(fedits, 1, { oldBlock, newBlock })
patch(fl, fedits, "TEMU (u95")

local of = SPS:FindFirstChild("OtherFlashlights")
local osrc = of.Source
local rngOld = osrc:find("r.spot.Range = math.min(70,", 1, true) and 70 or 60      -- Night 2 caps at 70 and uses a 1.9 angle factor
local angOld = osrc:find("BASE_A * 1.9 *", 1, true) and "1.9" or "1.5"
local oedits = {
	{ "local SCALE = 2.1 ", "local TEMU_SCALE, TEMU_B, TEMU_R, TEMU_A = 1.1, 1.5, 1.5, 1.3   -- TEMU (u95): Temu Flashlight owners, seen by teammates\nlocal Mon = require(RS:WaitForChild(\"Monetization\"))\nlocal templateTemu = RS:FindFirstChild(\"FlashlightTemplateTemu\")\nlocal SCALE = 2.1 " },
	{ "local function build(plr)\n", "local function build(plr, temu)\n" },
	{ [[	if template then
		local c = template:Clone()
		body, lens, led = c:FindFirstChild("Body"), c:FindFirstChild("Lens"), c:FindFirstChild("Led")
		for _, p in ipairs({ body, lens, led }) do
			if p then p.Size *= SCALE; quiet(p); p.Parent = m end
		end
	end
]], [[	local tpl = temu and templateTemu or template
	local scale = temu and TEMU_SCALE or SCALE
	local extras = {}
	if tpl then
		local c = tpl:Clone()
		body, lens, led = c:FindFirstChild("Body"), c:FindFirstChild("Lens"), c:FindFirstChild("Led")
		for _, p in ipairs(temu and c:GetChildren() or { body, lens, led }) do
			if p and p:IsA("BasePart") then
				p.Size *= scale; quiet(p); p.Parent = m
				if temu and p ~= body and p ~= lens and p ~= led then
					local rel = body.CFrame:ToObjectSpace(p.CFrame)
					table.insert(extras, { part = p, rel = CFrame.new(rel.Position * scale) * (rel - rel.Position) })
				end
			end
		end
	end
]] },
	{ "	m.Parent = root\n	rigs[plr] = { model = m,", "	if temu then a1.Position = Vector3.new(0, 0, -24); cone.Width1 = 16; fill.Range = 14; fill.Brightness = 0.5 end\n	m.Parent = root\n	rigs[plr] = { temu = temu, scale = scale, muzzle = temu and ((tpl and tpl:GetAttribute(\"Muzzle\") or -0.9) - 0.05) * scale or -0.85, extras = extras, model = m," },
	{ "				if not rigs[plr] then build(plr) end\n", "				local wantTemu = templateTemu ~= nil and Mon.owns(plr, \"temu_flashlight\")\n				if rigs[plr] and rigs[plr].temu ~= wantTemu then drop(plr) end\n				if not rigs[plr] then build(plr, wantTemu) end\n" },
	{ "local grip = CFrame.new(hand.Position) * aim * CFrame.new(0, -0.1, -0.35)", "local grip = CFrame.new(hand.Position) * aim * (r.temu and CFrame.new(0, -0.1, -0.6) or CFrame.new(0, -0.1, -0.35))" },
	{ "(r.lens:GetAttribute(\"Z\") or -0.372) * SCALE)", "(r.lens:GetAttribute(\"Z\") or -0.372) * r.scale)" },
	{ "(r.led:GetAttribute(\"Z\") or -0.131) * SCALE)", "(r.led:GetAttribute(\"Z\") or -0.131) * r.scale)" },
	{ "				r.source.CFrame = grip * CFrame.new(0, 0, -0.85)\n", "				for _, e in ipairs(r.extras) do e.part.CFrame = grip * e.rel; if e.part.Name:sub(1, 5) == \"Small\" and e.part.Name:sub(1, 9) ~= \"SmallRing\" then e.part.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic end end\n				r.source.CFrame = grip * CFrame.new(0, 0, r.muzzle)\n" },
	{ "r.spot.Brightness = BASE_B * dim * (tier >= 1 and 1.45 or 1) * lvl", "r.spot.Brightness = BASE_B * dim * (tier >= 1 and 1.45 or 1) * lvl * (r.temu and TEMU_B or 1)" },
	{ "r.spot.Range = math.min(" .. rngOld .. ", BASE_R * (tier >= 1 and 1.3 or 1) * lvl)", "r.spot.Range = math.min(r.temu and 90 or " .. rngOld .. ", BASE_R * (tier >= 1 and 1.3 or 1) * lvl * (r.temu and TEMU_R or 1))" },
	{ "r.spot.Angle = math.min(120, BASE_A * " .. angOld .. " * (tier >= 1 and 1.25 or 1))", "r.spot.Angle = math.min(120, BASE_A * " .. angOld .. " * (tier >= 1 and 1.25 or 1) * (r.temu and TEMU_A or 1))" },
}
patch(of, oedits, "TEMU (u95")

local M = RS:FindFirstChild("Monetization")
local msrc = M.Source
if msrc:find("temu_flashlight", 1, true) then table.insert(report, "Monetization: already has temu_flashlight")
else
	local s = msrc:find("}\nM.Products", 1, true)
	assert(s, "Monetization: anchor not found")
	M.Source = msrc:sub(1, s - 1) .. "\ttemu_flashlight = 2118421132,   -- u95 (10 Dec 2026, Stark's Claude): Temu Flashlight, 89 R$: big bright torch, wider/farther beam, 2.5x battery (Flashlight / OtherFlashlights)\n" .. msrc:sub(s)
	table.insert(report, "Monetization: pass added")
end
return table.concat(report, "\n")

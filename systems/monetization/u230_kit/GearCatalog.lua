-- GearCatalog (shared, every place). u230 (22 Dec 2026, Brady: "a good amount of cosmetics that ppl actually want that u can buy
-- for credits"). Looks only, paid in credits at FAZBEAR OUTFITTERS (ShopCatalog kind "gear"), worn in the lobby, the Nights and Story.
--   slot "flash"  a flashlight skin. template = ReplicatedStorage model. Joins Monetization.FlashSkins, so the Flashlight scripts,
--                 STYLE.EXE and EquipCosmetic treat it like any other skin (ownership attribute Pass_gear_<id>).
--   slot "pal"    a plushie on your shoulder. template = model in ReplicatedStorage.GearPals.
--   slot "aura"   particles at your feet. fx = ParticleEmitter properties.
-- GearService (server) owns ownership, saving and wearing. Never add anything here that helps you win.
local G = {}
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function num(...) -- time, value, time, value...
	local k, t = {}, { ... }
	for i = 1, #t, 2 do table.insert(k, NumberSequenceKeypoint.new(t[i], t[i + 1])) end
	return NumberSequence.new(k)
end
local DOT, STATIC, CONFETTI = "rbxassetid://115472765532096", "rbxassetid://90225642463378", "rbxassetid://85997537159319"
local SHEET = { FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookStartRandom = true }
local function confetti(c)
	return { Texture = CONFETTI, sheet = SHEET, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookFramerate = NumberRange.new(14, 22), Color = ColorSequence.new(c),
		Size = num(0, 0.17, 1, 0.14), Transparency = num(0, 0, 0.8, 0, 1, 1), Lifetime = NumberRange.new(1, 1.5), Rate = 2.5, Speed = NumberRange.new(3, 4.4),
		SpreadAngle = Vector2.new(22, 22), Acceleration = Vector3.new(0, -5.5, 0), Drag = 0.6, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120), LightInfluence = 0.6 }
end

G.Items = {
	{ id = "g_pizza", slot = "flash", name = "Pizza Slice", price = 500, template = "FlashlightTemplatePizza", color = rgb(247, 196, 76), desc = "A cold slice with a torch taped under it. Still good." },
	{ id = "g_exit", slot = "flash", name = "Exit Sign", price = 600, template = "FlashlightTemplateExit", color = rgb(90, 255, 130), desc = "Ripped off the wall. It has never once shown the way out." },
	{ id = "g_mic", slot = "flash", name = "Freddy's Microphone", price = 750, template = "FlashlightTemplateMic", color = rgb(255, 206, 86), desc = "He is going to want this back." },
	{ id = "g_hook", slot = "flash", name = "Foxy's Hook", price = 900, template = "FlashlightTemplateHook", color = rgb(214, 84, 60), desc = "A little lantern swings from the tip. Yarr." },
	{ id = "g_musicbox", slot = "flash", name = "Music Box", price = 1000, template = "FlashlightTemplateMusicBox", color = rgb(170, 110, 240), desc = "Keep it wound. You know why." },
	{ id = "g_endohand", slot = "flash", name = "Endo Hand", price = 1200, template = "FlashlightTemplateEndoHand", color = rgb(190, 200, 214), desc = "It holds the light for you. Sometimes it squeezes." },

	{ id = "p_bear", slot = "pal", name = "Bear Plushie", price = 700, template = "PalBear", color = rgb(196, 148, 96), desc = "Sits on your shoulder. Top hat sewn on tight." },
	{ id = "p_chick", slot = "pal", name = "Chick Plushie", price = 700, template = "PalChick", color = rgb(250, 212, 90), desc = "Sits on your shoulder. Smells like pizza." },
	{ id = "p_bunny", slot = "pal", name = "Bunny Plushie", price = 800, template = "PalBunny", color = rgb(150, 160, 236), desc = "Sits on your shoulder. One ear never stayed up." },
	{ id = "p_fox", slot = "pal", name = "Fox Plushie", price = 900, template = "PalFox", color = rgb(230, 100, 70), desc = "Sits on your shoulder. The hook is real metal." },
	{ id = "p_puppet", slot = "pal", name = "Puppet Plushie", price = 1200, template = "PalPuppet", color = rgb(232, 226, 240), desc = "Sits on your shoulder. It was not there a second ago." },
	{ id = "p_shadow", slot = "pal", name = "Shadow Plushie", price = 1500, template = "PalShadow", color = rgb(150, 110, 220), desc = "Sits on your shoulder. Nobody remembers sewing this one." },

	{ id = "a_firefly", slot = "aura", name = "Fireflies", price = 400, color = rgb(214, 255, 120), desc = "They follow you in from the parking lot.", fx = {
		{ Texture = DOT, Color = ColorSequence.new(rgb(214, 255, 120)), Size = num(0, 0, 0.2, 0.26, 0.5, 0.1, 0.75, 0.26, 1, 0), Transparency = num(0, 0.1, 1, 0.1), Lifetime = NumberRange.new(2, 3.2), Rate = 4,
			Speed = NumberRange.new(0.3, 0.9), SpreadAngle = Vector2.new(60, 60), LightEmission = 1, LightInfluence = 0 } } },
	{ id = "a_confetti", slot = "aura", name = "Party Confetti", price = 500, color = rgb(255, 110, 170), desc = "The party never ended. It should have.", fx = {
		confetti(rgb(240, 70, 80)), confetti(rgb(255, 206, 70)), confetti(rgb(70, 200, 220)), confetti(rgb(170, 100, 240)) } },
	{ id = "a_embers", slot = "aura", name = "Embers", price = 650, color = rgb(255, 140, 50), desc = "What was left after the fire.", fx = {
		{ Texture = DOT, Color = ColorSequence.new(rgb(255, 190, 90), rgb(255, 70, 20)), Size = num(0, 0.2, 0.6, 0.13, 1, 0), Transparency = num(0, 0, 1, 0.3), Lifetime = NumberRange.new(0.9, 1.5), Rate = 13,
			Speed = NumberRange.new(1.2, 2.2), SpreadAngle = Vector2.new(24, 24), Drag = 0.4, LightEmission = 1, LightInfluence = 0 } } },
	{ id = "a_static", slot = "aura", name = "TV Static", price = 750, color = rgb(214, 220, 226), desc = "Camera 5 lost the signal. Then it started walking.", fx = {
		{ Texture = STATIC, sheet = SHEET, FlipbookMode = Enum.ParticleFlipbookMode.Random, FlipbookFramerate = NumberRange.new(20, 24), Color = ColorSequence.new(rgb(230, 236, 240)), Size = num(0, 0.34, 1, 0.34), Transparency = num(0, 0.25, 1, 0.45),
			Lifetime = NumberRange.new(0.25, 0.55), Rate = 16, Speed = NumberRange.new(0.6, 1.6), SpreadAngle = Vector2.new(10, 10), LightEmission = 0.5, LightInfluence = 0.2 } } },
	{ id = "a_shadow", slot = "aura", name = "Shadow Mist", price = 900, color = rgb(130, 90, 200), desc = "Cold around the ankles. It was here before you.", fx = {
		{ Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(70, 40, 110), rgb(20, 10, 34)), Size = num(0, 0.7, 1, 1.9), Transparency = num(0, 1, 0.25, 0.55, 1, 1), Lifetime = NumberRange.new(1.4, 2.2),
			Rate = 9, Speed = NumberRange.new(0.2, 0.7), SpreadAngle = Vector2.new(70, 70), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-25, 25), LightEmission = 0, LightInfluence = 0.5 } } },
}
-- auras are paused until after the release (Brady, 23 Dec 2026): not sold, not listed, not worn. true brings them back everywhere
G.AURAS_OUT = false
if not G.AURAS_OUT then
	for i = #G.Items, 1, -1 do if G.Items[i].slot == "aura" then table.remove(G.Items, i) end end
end
G.ById = {}
for i, it in ipairs(G.Items) do it.order = i; G.ById[it.id] = it end
-- 23 Dec 2026 (Brady: anything sold for credits is never a Robux item, "keep what people already bought"): looks that used to be Robux
-- passes. pass = the old Monetization key: whoever has that pass (or VIP / Night 4 Pack where it includes it) owns the look, and
-- buying it with credits sets the same Pass_<key> attribute, so every script that asks M.owns keeps working.
-- (not in G.Items: Monetization reads that list to add NEW flashlight skins, and these two are already there)
G.PassItems = {
	{ id = "xmas", slot = "flash", pass = "xmas_tree", name = "Xmas Tree", price = 850, template = "FlashlightTemplateXmas", color = rgb(90, 210, 120), desc = "Light the halls. With a tree." },
	{ id = "lantern", slot = "flash", pass = "lantern", name = "Haunted Lantern", price = 1100, template = "FlashlightTemplateLantern", color = rgb(255, 176, 90), desc = "A flickering lantern instead of a torch. Older than the building." },
	{ id = "uni_guard", slot = "uniform", pass = "uni_guard", wear = "guard", name = "Night Guard", price = 900, color = rgb(90, 124, 220), desc = "Peaked cap, radio and belt torch." },
	{ id = "uni_tech", slot = "uniform", pass = "uni_tech", wear = "tech", name = "Technician", price = 1000, color = rgb(236, 130, 50), desc = "Hard hat, headlamp and tool pouch." },
	{ id = "uni_manager", slot = "uniform", pass = "uni_manager", wear = "manager", name = "Manager", price = 1400, color = rgb(190, 60, 70), desc = "Suit, shades and a gold watch." },
}
for i, it in ipairs(G.PassItems) do it.order = 50 + i; G.ById[it.id] = it end
-- everything FAZBEAR OUTFITTERS sells as "gear": flashlights first
G.Sold = {}
for _, flash in ipairs({ true, false }) do
	for _, list in ipairs({ G.Items, G.PassItems }) do
		for _, it in ipairs(list) do if (it.slot == "flash") == flash then table.insert(G.Sold, it) end end
	end
end
G.SLOT_NAME = { uniform = "UNIFORM", flash = "FLASHLIGHT", pal = "SHOULDER PLUSHIE", aura = "AURA" }
G.ATTR = { uniform = "Uniform", flash = "FlashSkin", pal = "Pal", aura = "Aura" }   -- the player attribute that says what is worn

-- the plushie on the shoulder of any character model, live or a shop preview (the free side: the flashlight is in the right hand)
function G.putPal(char, id)
	local old = char:FindFirstChild("GearPal"); if old then old:Destroy() end
	local it = G.ById[id or ""]
	local folder = game:GetService("ReplicatedStorage"):FindFirstChild("GearPals")
	local tpl = it and folder and folder:FindFirstChild(it.template or "")
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not (tpl and torso) then return nil end
	local m = tpl:Clone(); m.Name = "GearPal"
	local s = torso.Size
	local k = math.clamp(s.Y / 1.7, 0.7, 1.25)
	m:ScaleTo(k)
	m:PivotTo(torso.CFrame * CFrame.new(-(s.X / 2 + 0.22 * k), s.Y / 2 - 0.02, 0.02) * CFrame.Angles(0, math.rad(-8), 0))
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") then
			local w = Instance.new("WeldConstraint"); w.Part0 = torso; w.Part1 = p; w.Parent = p
			p.Anchored = false; p.Massless = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false
		end
	end
	m.Parent = char
	return m
end
-- the aura at the feet
function G.putAura(char, id)
	local old = char:FindFirstChild("GearAura"); if old then old:Destroy() end
	local it = G.ById[id or ""]
	local hrp, hum = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
	if not (it and it.fx and hrp) then return nil end
	local down = hrp.Size.Y / 2 + ((hum and hum.RigType == Enum.HumanoidRigType.R15) and hum.HipHeight or 2)
	local p = Instance.new("Part"); p.Name = "GearAura"; p.Size = Vector3.new(2.6, 0.2, 2.6); p.Transparency = 1
	p.Massless = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
	p.CFrame = hrp.CFrame * CFrame.new(0, -down + 0.15, 0)
	local w = Instance.new("WeldConstraint"); w.Part0 = hrp; w.Part1 = p; w.Parent = p
	for _, props in ipairs(it.fx) do
		local e = Instance.new("ParticleEmitter")
		for _, set in ipairs({ props.sheet or {}, props }) do for k, v in pairs(set) do if k ~= "sheet" then (e :: any)[k] = v end end end
		e.EmissionDirection = Enum.NormalId.Top
		e.Parent = p
	end
	p.Parent = char
	return p
end
return G

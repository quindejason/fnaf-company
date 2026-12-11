--!nonstrict
-- GoldenFreddyClient (client, nights; u90, reworked u100). Everything Golden Freddy looks and sounds like on this screen:
--   1. every Golden Freddy in the world: procedural animation (GoldenFreddyAnimator), quiet 3D footsteps, servo
--      whirrs, a faint hum, stun sparks, glowing eyes once he has powered on, no name tag over him
--   2. (the death-screen offer moved to ReviveWindow in u100: one REVIVE.EXE window for every revive)
--   3. playing him: u100 (10 Dec 2026, quindejason: "it doesnt lock ur mouse and its very glitchy and you can't look
--      around properly, also the controls arent very clear"). His camera is now his own: Scriptable, yaw and pitch kept
--      here from the mouse / right stick / touch drag, the mouse locked to the centre (hold ALT for a cursor), and the
--      bob and shake laid on top without feeding back into where you look. Survivor items (torch, taser, shovel, held
--      item and their lights) are hidden and switched off. The controls are a FAZ-OS window (GOLDEN.EXE) with a key
--      chip per action that lights up when it can be used, a big prompt under the crosshair, and a HUNT.EXE help card
--      for the first seconds (H shows it again).
--   4. being caught: no movement, a "you've been caught" card, the jumpscare from his face, then the normal spectate.
--      u100: the scream is as loud as the AI Freddy's (2D, 0.5, cut at 2.55 s).
-- The server (GoldenFreddyService) decides everything; this script only asks through GoldenFreddyRemote.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local PPS = game:GetService("ProximityPromptService")
local SoundService = game:GetService("SoundService")

local C = require(RS:WaitForChild("GoldenFreddyConfig"))
local Animator = require(RS:WaitForChild("GoldenFreddyAnimator"))
local Faz = require(RS:WaitForChild("FazOS"))
local FC, FF = Faz.C, Faz.F
local remote = RS:WaitForChild(C.REMOTE) :: RemoteEvent
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() camera = workspace.CurrentCamera end)

local GOLD = Color3.fromRGB(255, 196, 64)
local INK = Color3.fromRGB(10, 8, 6)
local BONE = Color3.fromRGB(232, 220, 196)
local DROP_KEY = C.DROP_KEY or Enum.KeyCode.G

local function now() return workspace:GetServerTimeNow() end
local function sound(parent: Instance, key: string, looped: boolean?): Sound
	local d = C.SOUNDS[key]
	local s = Instance.new("Sound")
	s.Name = "GF_" .. key
	s.SoundId = d.id
	s.Volume = d.volume
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = d.min
	s.RollOffMaxDistance = d.max
	s.Looped = looped == true
	s.Parent = parent
	return s
end
-- u100: the jumpscare scream heard "in your head" (victim, and him): 2D like Audio's, same volume, same cut
local function scream2D(delay: number)
	local d = C.SOUNDS.jumpscare
	local s = Instance.new("Sound")
	s.Name = "GF_Scream2D"; s.SoundId = d.id; s.Volume = d.volume
	s.Parent = SoundService
	task.delay(delay, function() s:Play() end)
	task.delay(delay + (C.JUMPSCARE_CUT or 2.55), function() s:Stop(); s:Destroy() end)
end

--------------------------------------------------------------------------------------------------- 1. every GF
local rigs = {}

local function hideTags(char: Model)
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BillboardGui") then d.Enabled = false end
	end
end

local function setEyes(char: Model, on: boolean)
	for _, n in ipairs({ "EyeGlowL", "EyeGlowR" }) do
		local e = char:FindFirstChild(n) :: BasePart?
		if e then
			if on then
				e.Transparency = 0
				if not e:FindFirstChild("Glow") then
					local l = Instance.new("PointLight"); l.Name = "Glow"; l.Range = 3; l.Brightness = 0.6
					l.Color = Color3.fromRGB(255, 236, 190); l.Shadows = false; l.Parent = e
				end
			else
				e.Transparency = 1
				local l = e:FindFirstChild("Glow"); if l then l:Destroy() end
			end
		end
	end
end

local function addRig(char: Model)
	if rigs[char] then return end
	local hrp = char:WaitForChild("HumanoidRootPart", 10)
	local head = char:WaitForChild("Head", 10)
	if not (hrp and head) or not char.Parent then return end
	local r = {
		anim = Animator.new(char), char = char,
		step = sound(hrp, "step"), servo = sound(head, "servo"), buzz = sound(hrp, "buzz", true),
		stunS = sound(hrp, "stun", true), grabS = sound(hrp, "grab"), scareS = sound(head, "jumpscare"),
		sparks = nil, lastPhase = 0, lastState = nil, lastServo = 0, eyesOn = false, lastLook = 0,
	}
	r.buzz:Play()
	local torso = char:FindFirstChild("UpperTorso")
	if torso then
		local a = Instance.new("Attachment"); a.Name = "GF_SparkAt"; a.Parent = torso
		local p = Instance.new("ParticleEmitter")
		p.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		p.Color = ColorSequence.new(Color3.fromRGB(160, 220, 255))
		p.LightEmission = 1; p.Size = NumberSequence.new(0.25, 0); p.Lifetime = NumberRange.new(0.15, 0.35)
		p.Speed = NumberRange.new(6, 12); p.SpreadAngle = Vector2.new(180, 180); p.Rate = 0; p.Enabled = true
		p.Parent = a
		r.sparks = p
	end
	hideTags(char)
	char.DescendantAdded:Connect(function(d) if d:IsA("BillboardGui") then d.Enabled = false end end)
	rigs[char] = r
end
local function removeRig(char: Model)
	local r = rigs[char]
	if not r then return end
	rigs[char] = nil
	r.anim:destroy()
end
CollectionService:GetInstanceAddedSignal("GoldenFreddyChar"):Connect(function(c) task.spawn(addRig, c) end)
CollectionService:GetInstanceRemovedSignal("GoldenFreddyChar"):Connect(removeRig)
for _, c in ipairs(CollectionService:GetTagged("GoldenFreddyChar")) do task.spawn(addRig, c) end

-- per-frame sounds / effects for every GF (cheap: at most a few of them)
RunService.Heartbeat:Connect(function()
	for char, r in pairs(rigs) do
		if not char.Parent then removeRig(char) continue end
		local state = char:GetAttribute("GF_State")
		local stunned = ((char:GetAttribute("StunnedUntil") :: number?) or 0) > now()
		-- footsteps: a soft metal clunk each time a foot lands (the gait phase crosses 0 or pi)
		local ph = r.anim.phase or 0
		local moving = (r.anim.speedS or 0) > 1.5
		if moving and state ~= "stun" then
			local crossed = (r.lastPhase < math.pi and ph >= math.pi) or (ph < r.lastPhase)
			if crossed then
				local sprint = char:GetAttribute("GF_Sprint") == true
				r.step.Volume = C.SOUNDS.step.volume * (sprint and 1.9 or 1) * (0.85 + math.random() * 0.3)
				r.step.PlaybackSpeed = 0.8 + math.random() * 0.12
				r.step.TimePosition = 0
				r.step:Play()
			end
		end
		r.lastPhase = ph
		-- servo whirr on a head turn or a glance (never constant)
		local turning = math.abs(r.anim.yawLag or 0) > 0.12 or math.abs((r.anim.lookYaw or 0) - (r.lastLook or 0)) > 1.2
		r.lastLook = r.anim.lookYaw
		if turning and os.clock() - r.lastServo > 1.1 then
			r.lastServo = os.clock()
			r.servo.PlaybackSpeed = 0.9 + math.random() * 0.25
			r.servo:Play()
		end
		-- stun: sparks + buzz
		if r.sparks then r.sparks.Rate = stunned and 40 or 0 end
		if stunned and not r.stunS.IsPlaying then r.stunS:Play() elseif not stunned and r.stunS.IsPlaying then r.stunS:Stop() end
		-- one-shot state sounds
		if state ~= r.lastState then
			if state == "grab" then task.delay(0.45 * C.GRAB_TIME / 1.3, function() if char.Parent then r.grabS:Play() end end)
			elseif state == "finish" then
				local victimId = char:GetAttribute("GF_Carrying")
				if char == player.Character then
					scream2D(0.4)                       -- u100: he hears it as loud as the victim does, not louder
				elseif victimId ~= player.UserId then   -- (the victim hears it from section 4)
					task.delay(0.4, function() if char.Parent then r.scareS:Play() end end)
					task.delay(0.4 + (C.JUMPSCARE_CUT or 2.55), function() r.scareS:Stop() end)
				end
			end
			r.lastState = state
		end
		-- eyes light up at the end of the power-on
		local on = state ~= "activate" or (now() - ((char:GetAttribute("GF_StateT") :: number?) or 0)) > 2.2
		if on ~= r.eyesOn then r.eyesOn = on; setEyes(char, on) end
	end
end)

--------------------------------------------------------------------------------------------------- shared UI
local gui = Instance.new("ScreenGui")
gui.Name = "GoldenFreddyHUD"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 60
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")
local new = Faz.new
local function label(parent: Instance, text: string, size: number, col: Color3, font: Enum.Font?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1; l.Text = text; l.TextSize = size; l.TextColor3 = col; l.Font = font or Enum.Font.SpecialElite
	l.TextWrapped = true; l.Parent = parent
	return l
end
-- u101: phones are told apart the same way as the rest of the night HUD (TouchLayout; DevTouchUI forces it in Studio)
local TL = require(RS:WaitForChild("TouchLayout"))
local touchOnly = TL.touch
local function keyName(k: Enum.KeyCode): string
	local n = UIS:GetStringForKeyCode(k)
	return (n ~= nil and n ~= "") and string.upper(n) or k.Name
end
local DROP_TXT = keyName(DROP_KEY)

--------------------------------------------------------------------------------------------------- 3. playing him: HUD
local hud = new("Frame", { Name = "GFPlayHUD", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, gui)
-- u101: each piece scales round its own anchor (a UIScale on this full-screen frame shrank everything into the top left)
local hudS = 1
local scaled: { UIScale } = {}
local function rescale()
	local v = camera.ViewportSize
	hudS = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.62, 1.25)
	for _, u in ipairs(scaled) do u.Scale = hudS end
end

-- crosshair: a small gold dot (the survivor HUD's white dot is hidden with the rest of their HUD)
local dot = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6),
	BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 5 }, hud)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
new("UIStroke", { Color = INK, Thickness = 1, Transparency = 0.3 }, dot)

-- GOLDEN.EXE: stamina + one key chip per action, bottom centre
local W, H = 600, 108
if touchOnly then W, H = 380, 74 end   -- u101: phones get the stamina bar and the hint; the actions are buttons
local win = Faz.window(hud, "GOLDEN.EXE", UDim2.fromOffset(W, H), 2, "star", 1)
win.root.AnchorPoint = Vector2.new(0.5, 1)
win.root.Position = UDim2.new(0.5, 0, 1, -14)
table.insert(scaled, win.scale)
local glass = win.glass
local stamL = Faz.text({ Position = UDim2.fromOffset(10, 7), Size = UDim2.fromOffset(80, 12), Text = "STAMINA", FontFace = FF.PIX, TextSize = 8,
	TextColor3 = FC.GOLD, ZIndex = 6 }, glass)
local SEG = 24
local segs = {}
local segRow = new("Frame", { Position = UDim2.fromOffset(84, 6), Size = UDim2.fromOffset(SEG * 11, 12), BackgroundTransparency = 1, ZIndex = 6 }, glass)
for i = 1, SEG do
	segs[i] = new("Frame", { Position = UDim2.fromOffset((i - 1) * 11, 0), Size = UDim2.fromOffset(9, 12), BorderSizePixel = 0,
		BackgroundColor3 = FC.GOLD, ZIndex = 6 }, segRow)
end
local stamState = Faz.text({ Position = UDim2.fromOffset(84 + SEG * 11 + 10, 7), Size = UDim2.new(1, -(84 + SEG * 11 + 16), 0, 12), Text = "",
	FontFace = FF.PIX, TextSize = 8, TextColor3 = FC.PHOS, ZIndex = 6 }, glass)
if touchOnly then   -- u101: narrower bar on phones, its state on the hint line instead
	for i = 1, SEG do segs[i].Size = UDim2.fromOffset(7, 12); segs[i].Position = UDim2.fromOffset((i - 1) * 9, 0) end
	segRow.Size = UDim2.fromOffset(SEG * 9, 12)
	stamState.Visible = false
end
local chipRow = new("Frame", { Position = UDim2.fromOffset(8, 28), Size = UDim2.new(1, -16, 0, 26), BackgroundTransparency = 1, ZIndex = 6 }, glass)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder }, chipRow)
type Chip = { box: ImageLabel, cap: ImageLabel, capT: TextLabel, txt: TextLabel, state: string }
local chips: { [string]: Chip } = {}
local function chip(id: string, key: string, action: string, order: number)
	local box = Faz.art(chipRow, UDim2.new(), UDim2.fromOffset(0, 24), 6, "box_card", 1)
	box.AutomaticSize = Enum.AutomaticSize.X; box.LayoutOrder = order
	new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 7) }, box)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder }, box)
	local cap = Faz.art(box, UDim2.new(), UDim2.fromOffset(0, 18), 7, "box_gold", 1)
	cap.AutomaticSize = Enum.AutomaticSize.X; cap.LayoutOrder = 1
	new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, cap)
	local capT = Faz.text({ Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, Text = key, FontFace = FF.PIX, TextSize = 9,
		TextColor3 = FC.DARK, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 }, cap)
	local txt = Faz.text({ Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, Text = action, FontFace = FF.PIX, TextSize = 9,
		TextColor3 = FC.PHOS, ZIndex = 8, LayoutOrder = 2 }, box)
	chips[id] = { box = box, cap = cap, capT = capT, txt = txt, state = "" }
end
chip("move", "WASD", "MOVE", 1)
chip("sprint", "SHIFT", "SPRINT", 2)
chip("grab", "E", "GRAB", 3)
chip("finish", "F", "FINISH", 4)
chip("drop", DROP_TXT, "DROP", 5)
chip("help", "H", "HELP", 6)
-- "ready" = can be done right now (amber), "on" = usable (normal), "off" = not now (dead grey)
local function setChip(id: string, st: string)
	local c = chips[id]
	if c.state == st then return end
	c.state = st
	Faz.skin(c.box, st == "ready" and "box_amber" or (st == "off" and "box_dead" or "box_card"))
	c.txt.TextColor3 = st == "ready" and FC.DARK or (st == "off" and FC.PHOS_DIM or FC.PHOS)
	c.cap.ImageTransparency = st == "off" and 0.5 or 0
end
local hint = Faz.text({ Position = UDim2.fromOffset(10, 62), Size = UDim2.new(1, -20, 0, 14), Text = "", FontFace = FF.MONO_R, TextSize = 12,
	TextColor3 = FC.PHOS_MID, ZIndex = 6 }, glass)
if touchOnly then
	chipRow.Visible = false
	hint.Position = UDim2.fromOffset(10, 26); hint.TextWrapped = true; hint.Size = UDim2.new(1, -20, 0, 14)
	-- top centre under Roblox's top bar: the bottom of a phone belongs to the move stick and the action buttons
	win.root.AnchorPoint = Vector2.new(0.5, 0)
	win.root.Position = UDim2.new(0.5, 0, 0, TL.topInset() + 4)
end

-- the big prompt under the crosshair: what you can do right now, with its key
local promptBox = Faz.art(hud, UDim2.new(0.5, 0, 0.5, 46), UDim2.fromOffset(0, 40), 10, "box_amber", 2)
promptBox.AnchorPoint = Vector2.new(0.5, 0); promptBox.AutomaticSize = Enum.AutomaticSize.X; promptBox.Visible = false
new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 14) }, promptBox)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder }, promptBox)
local promptScale = new("UIScale", {}, promptBox)
table.insert(scaled, promptScale)
local pCap = Faz.art(promptBox, UDim2.new(), UDim2.fromOffset(0, 28), 11, "box_gold", 2)
pCap.AutomaticSize = Enum.AutomaticSize.X; pCap.LayoutOrder = 1
new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, pCap)
local pKey = Faz.text({ Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, Text = "E", FontFace = FF.PIX, TextSize = 14,
	TextColor3 = FC.DARK, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 12 }, pCap)
local pText = Faz.text({ Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, Text = "", FontFace = FF.PIX, TextSize = 14,
	TextColor3 = FC.DARK, ZIndex = 12, LayoutOrder = 2 }, promptBox)
local lastPrompt = ""
local function setPrompt(key: string?, text: string?)
	local id = (key or "") .. "|" .. (text or "")
	if id == lastPrompt then return end
	lastPrompt = id
	promptBox.Visible = key ~= nil
	if key then
		pCap.Visible = not touchOnly   -- u101: on a phone the matching button lights up instead of a key cap
		pKey.Text = key; pText.Text = text or ""
		promptScale.Scale = hudS * 1.15
		TweenService:Create(promptScale, TweenInfo.new(0.18, Enum.EasingStyle.Back), { Scale = hudS }):Play()
	end
end

-- status line at the top: HOLDING / STUNNED / KNOCKED OUT / POWERING ON
local statusBox = Faz.art(hud, UDim2.new(0.5, 0, 0, 64), UDim2.fromOffset(0, 30), 10, "box_card", 2)
statusBox.AnchorPoint = Vector2.new(0.5, 0); statusBox.AutomaticSize = Enum.AutomaticSize.X; statusBox.Visible = false
table.insert(scaled, new("UIScale", {}, statusBox))
if touchOnly then statusBox.Position = UDim2.new(0.5, 0, 0, TL.topInset() + 58) end   -- u101: under GOLDEN.EXE
new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, statusBox)
local statusT = Faz.text({ Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, Text = "", FontFace = FF.PIX, TextSize = 11,
	TextColor3 = FC.GOLD_HI, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 11 }, statusBox)
local function setStatus(text: string, col: Color3?)
	statusBox.Visible = text ~= ""
	statusT.Text = text
	statusT.TextColor3 = col or FC.GOLD_HI
end

-- HUNT.EXE: how to play him, for the first seconds (and on H)
local helpGroup = new("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 104), Size = UDim2.fromOffset(420, 168),
	BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, ZIndex = 20 }, hud)
local helpWin = Faz.window(helpGroup, "HUNT.EXE", UDim2.fromScale(1, 1), 20, "play", 1)
table.insert(scaled, new("UIScale", {}, helpGroup))
if touchOnly then helpGroup.Position = UDim2.new(0.5, 0, 0, TL.topInset() + 92) end   -- u101
rescale(); camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
local HELP_LINES = touchOnly and {   -- u101: phones name the buttons, not keys
	{ "1", "Find a survivor. SPRINT runs (the bar refills)." },
	{ "2", "Tap GRAB when it lights up near them." },
	{ "3", "Tap FINISH: jumpscare. They die and spectate." },
	{ "4", "Tap DROP to put the body down." },
	{ "!", "Tasers, grenades and shovels stun you: you drop them." },
} or {
	{ "1", "Find a survivor. Shift sprints (the bar refills)." },
	{ "E", "GRAB them when the gold prompt shows." },
	{ "F", "FINISH: jumpscare. They die and spectate." },
	{ DROP_TXT, "DROP the body (or let someone go)." },
	{ "!", "Tasers, grenades and shovels stun you: you drop them." },
}
for i, ln in ipairs(HELP_LINES) do
	local y = 10 + (i - 1) * 26
	local cap = Faz.art(helpWin.glass, UDim2.fromOffset(12, y), UDim2.fromOffset(28, 20), 25, ln[1] == "!" and "box_red" or "box_gold", 1)
	Faz.text({ Size = UDim2.fromScale(1, 1), Text = ln[1], FontFace = FF.PIX, TextSize = 8, TextColor3 = FC.DARK,
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 26 }, cap)
	Faz.text({ Position = UDim2.fromOffset(48, y + 2), Size = UDim2.new(1, -58, 0, 16), Text = ln[2], FontFace = FF.MONO, TextSize = 13,
		TextColor3 = i == 5 and FC.AMBER or FC.PHOS, ZIndex = 25 }, helpWin.glass)
end
local helpUntil = 0
local function showHelp(seconds: number)
	helpUntil = os.clock() + seconds
	helpGroup.Visible = true
	TweenService:Create(helpGroup, TweenInfo.new(0.25), { GroupTransparency = 0 }):Play()
	Faz.powerOn(helpWin, FC.GOLD)
end

-- transformation title
local flash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
	ZIndex = 40 }, gui)
local bigTitle = label(gui, "", 44, GOLD, Enum.Font.SpecialElite)
bigTitle.AnchorPoint = Vector2.new(0.5, 0.5); bigTitle.Position = UDim2.fromScale(0.5, 0.42); bigTitle.Size = UDim2.fromOffset(800, 60)
bigTitle.ZIndex = 41; bigTitle.TextTransparency = 1
local bigSub = label(gui, "", 18, BONE, Enum.Font.SpecialElite)
bigSub.AnchorPoint = Vector2.new(0.5, 0.5); bigSub.Position = UDim2.fromScale(0.5, 0.5); bigSub.Size = UDim2.fromOffset(700, 26)
bigSub.ZIndex = 41; bigSub.TextTransparency = 1
local tint = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(120, 200, 255), BackgroundTransparency = 1,
	ZIndex = 0 }, hud)

-- touch buttons: FAZ-OS keys, one per action, placed by TouchLayout in the same arc round the jump button as the
-- survivor buttons (u101: there was no HELP, and the old fixed spots sat on top of the jump button on small phones)
local touchBtns = {}
local touchState: { [ImageButton]: string } = {}
local function touchButton(text: string, slot: string): ImageButton
	local b = new("ImageButton", { Size = UDim2.fromOffset(84, 84), BackgroundTransparency = 1,
		Image = Faz.ATLAS, ScaleType = Enum.ScaleType.Slice, SliceScale = 2, ResampleMode = Enum.ResamplerMode.Pixelated, AutoButtonColor = false,
		Visible = false, ZIndex = 30 }, gui)
	Faz.skin(b, "box_card")
	local l = Faz.text({ Name = "L", Size = UDim2.fromScale(1, 1), Text = text, FontFace = FF.PIX, TextSize = 9, TextColor3 = FC.PHOS,
		TextXAlignment = Enum.TextXAlignment.Center, TextScaled = true, ZIndex = 31 }, b)
	new("UITextSizeConstraint", { MaxTextSize = 11, MinTextSize = 6 }, l)
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, b)
	TL.place(b, slot)
	table.insert(touchBtns, b)
	return b
end
-- "ready" = do it now (amber), "on" = usable, "off" = not now (grey, still shown so the player learns where it is)
local function touchSkin(b: ImageButton, st: string)
	if touchState[b] == st then return end
	touchState[b] = st
	Faz.skin(b, st == "ready" and "box_amber" or (st == "down" and "box_amber_down" or (st == "off" and "box_dead" or "box_card")))
	local l = b:FindFirstChild("L") :: TextLabel?
	if l then l.TextColor3 = (st == "ready" or st == "down") and FC.DARK or (st == "off" and FC.PHOS_DIM or FC.PHOS) end
end
local tSprint = touchButton("SPRINT", "sprint")
local tGrab = touchButton("GRAB", "use")
local tFinish = touchButton("FINISH", "flashlight")
local tDrop = touchButton("DROP", "switch")
local tHelp = touchButton("HELP", "crouch")

-- hiding the survivor HUD while he is played (put back exactly as it was afterwards)
-- u101: TouchGui is Roblox's own move stick and jump button: hiding it left him unable to move on a phone
local KEEP = { GoldenFreddyHUD = true, Chat = true, BubbleChat = true, ScrapToast = true, NightEvents = true, OldCamera = true,
	PrankJumpscareGui = true, TouchGui = true }
local hiddenGuis = {}
local function survivorHud(show: boolean)
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if not pg then return end
	if show then
		for g, was in pairs(hiddenGuis) do if g.Parent then g.Enabled = was end end
		table.clear(hiddenGuis)
	else
		for _, g in ipairs(pg:GetChildren()) do
			-- also catches survivor GUIs that their own scripts create or switch back on after he spawned
			if g:IsA("ScreenGui") and not KEEP[g.Name] and not g.Name:find("Toast") then
				if hiddenGuis[g] == nil then hiddenGuis[g] = g.Enabled end
				if g.Enabled then g.Enabled = false end
			end
		end
	end
end

local controls
local function getControls()
	if controls then return controls end
	local ok, pm = pcall(function() return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")) end)
	if ok and pm then controls = pm:GetControls() end
	return controls
end

--------------------------------------------------------------------------------------------------- 3. playing him: input
local sprintHeld, touchSprintOn = false, false
local bobT, bobAmt, shake = 0, 0, 0
local lastLookSend, lastLookSent = 0, Vector2.zero
local wasGF = false
local lastHudSweep = 0
local fovBase = 70
local grabTarget: Player? = nil
local yaw, pitch = 0, 0          -- u100: the camera's own look direction (radians)
local stick = Vector2.zero       -- right thumbstick
local lookTouch: InputObject? = nil
local UGS = UserSettings():GetService("UserGameSettings")

local function isMeGF(): boolean
	local ch = player.Character
	return player:GetAttribute("GoldenFreddy") == true and ch ~= nil and ch:GetAttribute("GFCharacter") == true
end
local function altHeld(): boolean
	return UIS:IsKeyDown(Enum.KeyCode.LeftAlt) or UIS:IsKeyDown(Enum.KeyCode.RightAlt)
end

local function sendSprint(on: boolean) remote:FireServer("sprint", on) end
local function doGrab() if grabTarget then remote:FireServer("grab", grabTarget) end end
local function doFinish() remote:FireServer("finish") end
local function doDrop() remote:FireServer("drop") end
UIS.InputBegan:Connect(function(input, processed)
	if not isMeGF() then return end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonL3 then
		sprintHeld = true; sendSprint(true)
	end
	if input.UserInputType == Enum.UserInputType.Touch and not processed then
		-- a drag on the right side of the screen turns the view (the left side is the move stick)
		if input.Position.X > camera.ViewportSize.X * 0.45 and not lookTouch then lookTouch = input end
	end
	if processed then return end
	if input.KeyCode == Enum.KeyCode.E or input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
		doGrab()
	elseif input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonY then
		doFinish()
	elseif input.KeyCode == DROP_KEY or input.KeyCode == Enum.KeyCode.ButtonB then
		doDrop()
	elseif input.KeyCode == Enum.KeyCode.H then
		if helpGroup.Visible and helpUntil > os.clock() then helpUntil = 0 else showHelp(12) end
	end
end)
UIS.InputChanged:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.Thumbstick2 then
		stick = Vector2.new(input.Position.X, input.Position.Y)
	elseif input == lookTouch and isMeGF() then
		yaw -= input.Delta.X * math.rad(0.6)
		pitch = math.clamp(pitch - input.Delta.Y * math.rad(0.45), math.rad(-80), math.rad(80))
	end
end)
UIS.InputEnded:Connect(function(input)
	if input == lookTouch then lookTouch = nil end
	if input.KeyCode == Enum.KeyCode.Thumbstick2 then stick = Vector2.zero end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonL3 then
		sprintHeld = false
		if isMeGF() then sendSprint(touchSprintOn) end
	end
end)
tSprint.Activated:Connect(function() touchSprintOn = not touchSprintOn; sendSprint(touchSprintOn or sprintHeld) end)
tGrab.Activated:Connect(doGrab)
tFinish.Activated:Connect(doFinish)
tDrop.Activated:Connect(doDrop)
tHelp.Activated:Connect(function() if helpGroup.Visible and helpUntil > os.clock() then helpUntil = 0 else showHelp(12) end end)

-- the nearest survivor he could grab right now (the server checks again)
local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude
sightParams.RespectCanCollide = true
local function findTarget(char: Model): Player?
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then return nil end
	local look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
	local best, bestD = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and not p:GetAttribute("Spectating") and not p:GetAttribute("GoldenFreddy") and not p:GetAttribute("Hiding")
			and not p:GetAttribute("GF_Captive") and not p:GetAttribute("DevInvisible") then
			local ch = p.Character
			local h = ch and ch:FindFirstChildOfClass("Humanoid")
			local r = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
			if h and r and h.Health > 0 and not ch:GetAttribute("Ragdolled") then
				local d = r.Position - hrp.Position
				local f = Vector3.new(d.X, 0, d.Z)
				if f.Magnitude <= C.GRAB_RANGE and math.abs(d.Y) < 6 and (f.Magnitude < 2 or f.Unit:Dot(look) >= C.GRAB_CONE) then
					sightParams.FilterDescendantsInstances = { char, ch }
					local eye = hrp.Position + Vector3.new(0, 2, 0)
					if not workspace:Raycast(eye, r.Position - eye, sightParams) and f.Magnitude < bestD then
						best, bestD = p, f.Magnitude
					end
				end
			end
		end
	end
	return best
end

local function yawOf(cf: CFrame): number
	local l = cf.LookVector
	return math.atan2(-l.X, -l.Z)
end

-- u100: his eyes see a little in the dark (the survivors have torches; he had nothing). A dim warm light that exists only
-- on his own screen (parented under the camera, so it never replicates and nobody else is lit by it).
local seeLight = Instance.new("PointLight")
seeLight.Name = "GF_SeeLight"; seeLight.Range = 22; seeLight.Brightness = 0.55; seeLight.Color = Color3.fromRGB(255, 214, 150)
seeLight.Shadows = false; seeLight.Enabled = false
local seeAnchor = Instance.new("Part")
seeAnchor.Name = "GF_SeeAnchor"; seeAnchor.Size = Vector3.new(0.1, 0.1, 0.1); seeAnchor.Transparency = 1; seeAnchor.Anchored = true
seeAnchor.CanCollide = false; seeAnchor.CanQuery = false; seeAnchor.CanTouch = false; seeAnchor.CastShadow = false
seeLight.Parent = seeAnchor

-- survivor viewmodels and their lights (torch, taser, shovel, held item...) all hang off the camera: hidden and dark
-- while he is played, put back afterwards
local vmHidden: { [Instance]: any } = {}
local function hideViewmodels(on: boolean)
	if on then
		for _, m in ipairs(camera:GetChildren()) do
			if (m:IsA("Model") or m:IsA("BasePart") or m:IsA("Folder")) and m ~= seeAnchor then   -- (the torch viewmodel is a Folder)
				for _, d in ipairs(m:GetDescendants()) do
					if d:IsA("BasePart") then
						if vmHidden[d] == nil then vmHidden[d] = true end
						d.LocalTransparencyModifier = 1
					elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("SurfaceGui") then
						if vmHidden[d] == nil then vmHidden[d] = (d :: any).Enabled end
						(d :: any).Enabled = false
					end
				end
				if m:IsA("BasePart") then m.LocalTransparencyModifier = 1 end
			end
		end
	elseif next(vmHidden) then
		for d, was in pairs(vmHidden) do
			if d.Parent then
				if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 else (d :: any).Enabled = was end
			end
		end
		table.clear(vmHidden)
	end
end

local function enterGF(char: Model)
	survivorHud(false)
	hud.Visible = true
	PPS.Enabled = false
	for _, b in ipairs(touchBtns) do b.Visible = false end
	fovBase = 70
	-- u100: the camera is his own from now on (see the render step below)
	local look = camera.CFrame.LookVector
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	yaw = hrp and yawOf(hrp.CFrame) or math.atan2(-look.X, -look.Z)
	pitch = 0
	camera.CameraType = Enum.CameraType.Scriptable
	pcall(function() player.CameraMode = Enum.CameraMode.LockFirstPerson end)
	camera.FieldOfView = fovBase
	seeAnchor.Parent = camera; seeLight.Enabled = true
	lastPrompt = "?"
	for id in pairs(chips) do chips[id].state = "?" end
	-- transformation: black, the title burns in, then his eyes open from inside the head
	flash.BackgroundTransparency = 0
	bigTitle.Text = "GOLDEN FREDDY"; bigSub.Text = "You came back wrong. Hunt the survivors."
	bigTitle.TextTransparency = 1; bigSub.TextTransparency = 1
	TweenService:Create(bigTitle, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
	TweenService:Create(bigSub, TweenInfo.new(0.8), { TextTransparency = 0 }):Play()
	task.delay(1.2, function()
		TweenService:Create(flash, TweenInfo.new(1.4, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(bigTitle, TweenInfo.new(1.4), { TextTransparency = 1 }):Play()
		TweenService:Create(bigSub, TweenInfo.new(1.4), { TextTransparency = 1 }):Play()
	end)
	task.delay(1.6, function() if wasGF then showHelp(C.ACTIVATE_TIME + 9) end end)
	local s = sound(SoundService, "activate"); s.Volume = 0.6; s:Play()
	game:GetService("Debris"):AddItem(s, 4)
end

local function leaveGF()
	hud.Visible = false
	helpGroup.Visible = false; helpUntil = 0
	for _, b in ipairs(touchBtns) do b.Visible = false end
	survivorHud(true)
	hideViewmodels(false)
	seeLight.Enabled = false; seeAnchor.Parent = nil
	PPS.Enabled = not player:GetAttribute("Spectating")
	camera.FieldOfView = fovBase
	sprintHeld, touchSprintOn = false, false
	flash.BackgroundTransparency = 1
	-- hand the camera back (Spectate takes it from here while you are dead)
	camera.CameraType = Enum.CameraType.Custom
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then camera.CameraSubject = hum end
	UIS.MouseBehavior = Enum.MouseBehavior.Default
	UIS.MouseIconEnabled = true
end

-- parts of his own body hidden on his own screen (camera sits just in front of the eyes)
local HIDE_OWN = { Head = true, Jaw = true, EyeGlowL = true, EyeGlowR = true }

-- u100: the mouse stays locked to the centre while he is played (after every other script's cursor rule this frame);
-- ALT frees it, like the rest of the game. A menu that needs the mouse (dev panel) still gets it while ALT is held.
RunService:BindToRenderStep("GoldenFreddyMouse", Enum.RenderPriority.Last.Value + 60, function()
	if not wasGF then return end
	if altHeld() then
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		UIS.MouseIconEnabled = true
	else
		UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
		UIS.MouseIconEnabled = false
	end
	hideViewmodels(true)
end)

RunService:BindToRenderStep("GoldenFreddyCamera", Enum.RenderPriority.Camera.Value + 2, function(dt)
	dt = math.min(dt, 0.1)
	local me = isMeGF()
	if me and not wasGF then wasGF = true; enterGF(player.Character :: Model) elseif not me and wasGF then wasGF = false; leaveGF() end
	if not me then return end
	local char = player.Character :: Model
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local head = char:FindFirstChild("Head") :: BasePart?
	local camAtt = head and head:FindFirstChild("FirstPersonCamera") :: Attachment?
	if not (hrp and head) then return end
	local state = char:GetAttribute("GF_State") or "idle"
	local st0 = (char:GetAttribute("GF_StateT") :: number?) or now()
	local t = now() - st0
	local stunned = ((char:GetAttribute("StunnedUntil") :: number?) or 0) > now()
	PPS.Enabled = false
	if camera.CameraType ~= Enum.CameraType.Scriptable then camera.CameraType = Enum.CameraType.Scriptable end
	if os.clock() - lastHudSweep > 0.5 then lastHudSweep = os.clock(); survivorHud(false) end

	-- visibility: own head hidden, the rest of the body visible (Roblox hides the whole body in first person)
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") then d.LocalTransparencyModifier = HIDE_OWN[d.Name] and 1 or 0 end
	end

	-- look input: mouse (locked), right stick, touch drag (in InputChanged)
	if UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then
		local md = UIS:GetMouseDelta()
		local k = math.rad(0.5) * (UGS.MouseSensitivity or 1)
		yaw -= md.X * k
		pitch -= md.Y * k * 0.77
	end
	if stick.Magnitude > 0.15 then
		yaw -= stick.X * math.rad(260) * dt
		pitch += stick.Y * math.rad(190) * dt
	end
	pitch = math.clamp(pitch, math.rad(-80), math.rad(80))
	yaw = yaw % (2 * math.pi)

	local view = CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
	if state == "activate" or state == "knockout" then   -- [u97:ko-cam] u97: knocked out by Friendly Freddy, the view falls with his head
		-- powering on (or knocked down): the view is his head's own; the look follows it so nothing snaps afterwards
		view = (head.CFrame * (camAtt and camAtt.CFrame or CFrame.identity)).Rotation
		yaw = yawOf(view)
		pitch = 0
	end

	-- body turns toward where the camera looks, at the server's capped rate (AlignOrientation)
	local align = hrp:FindFirstChild("GF_Turn") :: AlignOrientation?
	if align then align.CFrame = CFrame.Angles(0, yaw, 0) end
	-- head follows the camera relative to the body (for his own animator, and sent to everyone else ~6x a second)
	local bodyYaw = yawOf(hrp.CFrame)
	local rel = math.deg((yaw - bodyYaw + math.pi) % (2 * math.pi) - math.pi)
	local look = Vector2.new(math.clamp(rel, -70, 70), math.clamp(math.deg(pitch) * 0.6, -45, 35))
	local rig = rigs[char]
	if rig then rig.anim.lookOverride = look end
	if os.clock() - lastLookSend > 0.16 and (look - lastLookSent).Magnitude > 2 then
		lastLookSend = os.clock(); lastLookSent = look
		remote:FireServer("look", look)
	end

	-- camera: at the eyes, never inside the head; bob with his heavy steps, more when sprinting, shake when stunned. All of
	-- it is added on top of the look direction and never read back, so it can't drift or fight the mouse.
	local v = hrp.AssemblyLinearVelocity
	local speed = Vector3.new(v.X, 0, v.Z).Magnitude
	local sprint = char:GetAttribute("GF_Sprint") == true
	bobAmt += ((math.clamp(speed / 10, 0, 1) * (sprint and 1.5 or 1)) - bobAmt) * math.min(1, dt * 6)
	bobT += dt * (sprint and 10 or 6) * math.clamp(speed / 8, 0.3, 1.4)
	local bobY = -math.abs(math.sin(bobT)) * 0.12 * bobAmt
	local bobX = math.sin(bobT * 0.5) * 0.05 * bobAmt
	local roll = math.sin(bobT * 0.5) * math.rad(0.5) * bobAmt
	shake = math.max(shake - dt * 2, stunned and 0.6 or 0)
	local sh = shake > 0 and CFrame.Angles((math.random() - 0.5) * 0.04 * shake, (math.random() - 0.5) * 0.04 * shake, 0) or CFrame.identity
	local pos = camAtt and camAtt.WorldPosition or (head.Position + head.CFrame.LookVector * 0.6)
	if state == "finish" then
		-- jumpscare from his side: push in on the victim with a hard shake
		local k = math.clamp((t - 0.4) / 0.15, 0, 1) * (1 - math.clamp((t - 0.9) / 0.3, 0, 1))
		sh = sh * CFrame.Angles((math.random() - 0.5) * 0.06 * k, (math.random() - 0.5) * 0.06 * k, 0)
		pos += view.LookVector * 0.6 * k
	end
	camera.CFrame = CFrame.new(pos) * view * CFrame.new(bobX, bobY, 0) * CFrame.Angles(0, 0, roll) * sh
	camera.Focus = CFrame.new(pos + view.LookVector * 4)
	seeAnchor.CFrame = CFrame.new(pos + view.LookVector * 2.5 + Vector3.new(0, 0.5, 0))
	local wantFov = fovBase + (sprint and 6 or 0) + (state == "finish" and -8 or 0)
	camera.FieldOfView += (wantFov - camera.FieldOfView) * math.min(1, dt * 5)

	-- HUD
	local stamina = (char:GetAttribute("GF_Stamina") :: number?) or C.STAMINA_MAX
	local frac = stamina / C.STAMINA_MAX
	local low = stamina < C.SPRINT_MIN_START
	for i = 1, SEG do
		local lit = frac >= (i - 0.5) / SEG
		segs[i].BackgroundColor3 = lit and (low and FC.RED or (sprint and FC.GOLD_HI or FC.GOLD)) or FC.LINE
	end
	local carrying = char:GetAttribute("GF_Carrying")
	local body = char:GetAttribute("GF_Body") == true
	local free = state == "idle" and not stunned
	if carrying then stamState.Text = "HANDS FULL: NO SPRINT"; stamState.TextColor3 = FC.PHOS_DIM
	elseif sprint then stamState.Text = "SPRINTING"; stamState.TextColor3 = FC.GOLD_HI
	elseif low then stamState.Text = "WINDED"; stamState.TextColor3 = FC.RED
	else stamState.Text = "SPRINT READY"; stamState.TextColor3 = FC.PHOS end
	tint.BackgroundTransparency = stunned and 0.82 or 1
	grabTarget = nil
	local vp = carrying and Players:GetPlayerByUserId(carrying)
	local vname = vp and string.upper(vp.DisplayName) or "THEM"
	if stunned then
		setStatus("STUNNED", Color3.fromRGB(140, 210, 255)); setPrompt(nil)
	elseif state == "knockout" then   -- u97 [u97:ko-hud]
		setStatus("KNOCKED OUT!", FC.AMBER); setPrompt(nil)
	elseif state == "activate" then
		setStatus("POWERING ON...", FC.GOLD); setPrompt(nil)
	elseif state == "finish" then
		setStatus("", nil); setPrompt(nil)
	elseif state == "grab" then
		setStatus("GRABBING...", FC.GOLD_HI); setPrompt(nil)
	elseif body then
		setStatus("HOLDING " .. vname .. "'S BODY", FC.GOLD_HI)
		setPrompt(DROP_TXT, "DROP THE BODY")
	elseif carrying then
		setStatus("HOLDING " .. vname, FC.GOLD_HI)
		setPrompt("F", "FINISH " .. vname)
	else
		setStatus("", nil)
		if state == "idle" then grabTarget = findTarget(char) end
		if grabTarget then setPrompt("E", "GRAB " .. string.upper(grabTarget.DisplayName)) else setPrompt(nil) end
	end
	setChip("move", "on")
	setChip("sprint", (free and not carrying and not low) and (sprint and "ready" or "on") or "off")
	setChip("grab", grabTarget and "ready" or ((free and not carrying) and "on" or "off"))
	setChip("finish", (free and carrying and not body) and "ready" or "off")
	setChip("drop", (free and carrying) and (body and "ready" or "on") or "off")
	setChip("help", helpGroup.Visible and "ready" or "on")
	hint.Text = body and ("Your hands are full: press " .. DROP_TXT .. " to drop the body before you can grab again.")
		or (carrying and ("Press F to finish them, or " .. DROP_TXT .. " to let them go. A taser makes you drop them."))
		or (grabTarget and "Press E (or click) to grab them now!")
		or "Hunt the survivors. Hold ALT for a cursor."
	-- help card fades after its time
	if helpGroup.Visible and os.clock() > helpUntil and helpGroup.GroupTransparency < 0.01 then
		TweenService:Create(helpGroup, TweenInfo.new(0.6), { GroupTransparency = 1 }):Play()
		task.delay(0.65, function() if os.clock() > helpUntil then helpGroup.Visible = false end end)
	end
	if touchOnly then
		-- u101: every action always has its button on a phone; it lights up amber when it can be done right now
		for _, b in ipairs(touchBtns) do b.Visible = true end
		touchSkin(tSprint, touchSprintOn and "down" or ((free and not carrying and not low) and "on" or "off"))
		touchSkin(tGrab, grabTarget and "ready" or ((free and not carrying) and "on" or "off"))
		touchSkin(tFinish, (free and carrying and not body) and "ready" or "off")
		touchSkin(tDrop, (free and carrying) and (body and "ready" or "on") or "off")
		touchSkin(tHelp, helpGroup.Visible and "ready" or "on")
		hint.Text = body and "Tap DROP to put the body down." or (carrying and "Tap FINISH, or DROP to let them go.")
			or (grabTarget and "Tap GRAB now!") or ("Drag right side to look. " .. (low and "Winded." or (sprint and "Sprinting." or "Sprint ready.")))
	end
end)

--------------------------------------------------------------------------------------------------- 4. caught
local caught = Faz.window(gui, "TRAPPED.EXE", UDim2.fromOffset(430, 92), 50, "lock", 1)
caught.root.AnchorPoint = Vector2.new(0.5, 0); caught.root.Position = UDim2.new(0.5, 0, 0, 64); caught.root.Visible = false
Faz.text({ Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 0, 18), Text = "GOLDEN FREDDY HAS YOU", FontFace = FF.PIX, TextSize = 12,
	TextColor3 = FC.GOLD_HI, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 56 }, caught.glass)
Faz.text({ Position = UDim2.fromOffset(10, 32), Size = UDim2.new(1, -20, 0, 28), Text = "You can't get away. Your crew can taser him to make him drop you.",
	FontFace = FF.MONO_R, TextSize = 12, TextColor3 = FC.PHOS_MID, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 56 }, caught.glass)
local static = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(20, 20, 20), BackgroundTransparency = 1, ZIndex = 60 }, gui)
local staticNoise = new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageTransparency = 1,
	Image = "rbxassetid://129554375612576", ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(256, 256), ZIndex = 61 }, gui)

local wasCaught = false
local scareActive = false
local function captorChar(): Model?
	local id = player:GetAttribute("GF_Captive")
	local p = id and Players:GetPlayerByUserId(id)
	local ch = p and p.Character
	if ch and ch:GetAttribute("GFCharacter") then return ch end
	return nil
end
RunService:BindToRenderStep("GoldenFreddyCaptive", Enum.RenderPriority.Camera.Value + 3, function()
	local isCaught = player:GetAttribute("GF_Captive") ~= nil
	if isCaught ~= wasCaught then
		wasCaught = isCaught
		local ctl = getControls()
		if ctl then if isCaught then ctl:Disable() else ctl:Enable() end end
		caught.root.Visible = isCaught
		if isCaught then Faz.powerOn(caught, FC.GOLD) end
		if not isCaught and scareActive then
			-- the jumpscare ends in static, then Spectate takes over (or, if he was tasered mid-scare, you're free)
			scareActive = false
			camera.CameraType = Enum.CameraType.Custom
			camera.FieldOfView = 70
		end
	end
	if not isCaught then return end
	local gfc = captorChar()
	if not gfc then return end
	local head = gfc:FindFirstChild("Head") :: BasePart?
	local state = gfc:GetAttribute("GF_State")
	local t = now() - ((gfc:GetAttribute("GF_StateT") :: number?) or now())
	if state == "finish" and head then
		if not scareActive then
			scareActive = true
			caught.root.Visible = false
			scream2D(0.38)   -- u100: the AI Freddy's volume and cut (was 0.9 and never cut)
			task.delay(C.FINISH_KILL_AT + 0.05, function()
				-- cut to static on the kill, like the AI jumpscare
				static.BackgroundTransparency = 0; staticNoise.ImageTransparency = 0.1
				task.delay(0.9, function()
					TweenService:Create(static, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
					TweenService:Create(staticNoise, TweenInfo.new(0.6), { ImageTransparency = 1 }):Play()
				end)
			end)
		end
		camera.CameraType = Enum.CameraType.Scriptable
		-- his face fills the screen: a slow drift in during the wind-up, then the lunge
		local face = head.CFrame * CFrame.new(0, -0.2, -1.6 + math.clamp((t - 0.42) / 0.12, 0, 1) * 0.8)
		local shakeK = t > 0.42 and 0.05 or 0.01
		camera.CFrame = CFrame.lookAt(face.Position, head.Position + Vector3.new(0, -0.3, 0))
			* CFrame.Angles((math.random() - 0.5) * shakeK, (math.random() - 0.5) * shakeK, (math.random() - 0.5) * shakeK)
		camera.FieldOfView = 62
	end
end)

-- JobHands (client): your hands on a machine (server: StoryServer.Jobs), after Jason's EndlessWork. The camera leans in, you do it
-- yourself, and you can look over your shoulder. Also: holding your breath while one of them stands at your locker ("breath").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local PromptService = game:GetService("ProximityPromptService")
local TweenService = game:GetService("TweenService")
local Faz = require(ReplicatedStorage:WaitForChild("FazOS"))
local K = require(script.Parent:WaitForChild("FazHud"))
local Menus = require(ReplicatedStorage:WaitForChild("FazMenus"))
local E, F = Faz.E, Faz.F
local player = Players.LocalPlayer
local request = ReplicatedStorage.Story:WaitForChild("Remotes"):WaitForChild("Request")
local Hands = {}

local WINDOW = 0.13 -- spin: how far from the top the handle may be, in turns
local GREEN = { 0.68, 0.9 } -- wind: let go between these
local work, breath, knock, glance = nil, nil, 0, 0
local rng = Random.new()

-- the words at the bottom, and the ring for your breath ------------------------------------------------------------------
local gui = Faz.new("ScreenGui", { Name = "StoryJob", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 41, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
local card = K.card(gui, "Say", UDim2.new(0.5, 0, 1, -26), UDim2.fromOffset(560, 58), 2, "box_well")
card.AnchorPoint = Vector2.new(0.5, 1)
local scale = Faz.new("UIScale", {}, card)
local C = Enum.TextXAlignment.Center
local sayA = Faz.line({ Position = UDim2.fromOffset(0, 7), Size = UDim2.new(1, 0, 0, 22), FontFace = F.MONO, TextSize = 18, TextColor3 = E.CREAM, TextXAlignment = C, ZIndex = 5 }, card)
local sayB = Faz.line({ Position = UDim2.fromOffset(0, 31), Size = UDim2.new(1, 0, 0, 18), FontFace = F.MONO, TextSize = 14, TextColor3 = E.PHOS_MID, TextXAlignment = C, ZIndex = 5 }, card)
local ring = Faz.new("Frame", { Name = "Breath", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(190, 190), BackgroundTransparency = 1, Visible = false }, gui)
local ringScale = Faz.new("UIScale", {}, ring)
local ticks = {}
for i = 0, 59 do -- a ring of small bars: green where you may breathe
	local a = i / 60 * math.pi * 2
	ticks[i] = Faz.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + math.sin(a) * 0.46, 0.5 - math.cos(a) * 0.46), Size = UDim2.fromOffset(4, 12), Rotation = math.deg(a), BorderSizePixel = 0, BackgroundColor3 = E.LINE }, ring)
end
local hand = Faz.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, ring)
Faz.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, -0.01), Size = UDim2.fromOffset(7, 26), BackgroundColor3 = E.CREAM, BorderSizePixel = 0 }, hand)
K.onScale(function(s) scale.Scale, ringScale.Scale = math.clamp(s, 0.62, 1), math.clamp(s, 0.7, 1) end)

local touch = UserInputService.TouchEnabled or workspace:GetAttribute("DevTouchUI") == true
local pushBtn, leaveBtn, backBtn
local peek = false
local function device() local p = UserInputService.PreferredInput return p == Enum.PreferredInput.Touch and 3 or p == Enum.PreferredInput.Gamepad and 2 or 1 end
local function say()
	if breath then
		sayA.Text = ({ "[CLICK]", "[A]", "PUSH" })[device()] .. " in the green to keep quiet"
		sayB.Text = "He is right outside"
		return
	end
	if not work then return end
	local push = ({ "[CLICK]", "[A]", "PUSH" })[device()]
	sayA.Text = work.done and "" or work.kind == "wind" and "Hold " .. push .. ", let go in the green" or work.spin and push .. " when the handle is in the green" or push .. " to pull it over"
	sayB.Text = ({ "Hold [SHIFT] to look behind you    [E] Let go", "Hold [LB] to look behind you    [B] Let go", "Hold BEHIND to look behind you" })[device()]
end

-- sound: from the machine, everybody hears it ---------------------------------------------------------------------------
local SFX = { hit = { 9118242144, 1.3 }, metal = { 9116669675, 0.5 }, bad = { 9125434858, 1.6 }, thud = { 9114036511, 1.4 }, tick = { 9120102763, 0.35 }, on = { 9116710439, 1.1 } }
local function play(id, at, speed, k)
	local d = SFX[id]
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed, s.RollOffMinDistance, s.RollOffMaxDistance = "rbxassetid://" .. d[1], d[2] * (k or 1), speed or 1, 10, 160
	s.Parent = at
	s:Play()
	game:GetService("Debris"):AddItem(s, 6)
end
local function hubOf(m) return m:FindFirstChild("JobHub") or m:FindFirstChildWhichIsA("BasePart", true) end
local function sparks(m, n)
	local a = Instance.new("Attachment")
	a.WorldPosition, a.Parent = (m:GetPivot() * (m:GetAttribute("Axle") or CFrame.new())).Position, workspace.Terrain
	local e = Faz.new("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 0, Lifetime = NumberRange.new(0.25, 0.7), Speed = NumberRange.new(4, 13), SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0, -34, 0), LightEmission = 1, Brightness = 5, Color = ColorSequence.new(Color3.fromRGB(255, 244, 214), Color3.fromRGB(255, 136, 40)), Size = NumberSequence.new(0.14, 0.01) }, a)
	e:Emit(n)
	game:GetService("Debris"):AddItem(a, 1.5)
end

-- the handle ----------------------------------------------------------------------------------------------------------------
local function axle(m) return m:GetPivot() * m:GetAttribute("Axle") end
local function turn(m, a) local c = m:FindFirstChild("Crank") if c then c:PivotTo(axle(m) * CFrame.Angles(0, 0, a * math.pi * 2)) end end
local function marks(m, good)
	for _, p in m:GetChildren() do if p.Name == "Mark" then p.Color = good and Color3.fromRGB(214, 255, 226) or Color3.fromRGB(56, 196, 84) end end
end
local function needle(m, k) local n = m:FindFirstChild("Needle") if n and m:GetAttribute("NeedleAt") then n:PivotTo(m:GetPivot() * m:GetAttribute("NeedleAt") * CFrame.Angles(0, 0, -1.1 + 2.2 * math.clamp(k, 0, 1))) end end

local function spinStep(dt)
	local w, m = work, work.model
	if w.back then -- it hit back
		local u = (os.clock() - w.back[1]) / 0.6
		if u < 1 then turn(m, w.back[2] - 0.4 * math.sin(math.min(1, u * 1.4) * math.pi / 2) * (1 - u) ^ 0.4) return end
		w.back, w.spun, w.top = nil, 0, 0
	end
	if not w.spin then turn(m, math.sin(os.clock() * 2) * 0.02) return end
	local was, nextTop = w.spun, w.top + 1
	w.spun += dt / w.period * (1 - 0.34 * math.cos(w.spun * math.pi * 2)) -- heavy over the top, light on the way down
	if was < nextTop - 0.24 and w.spun >= nextTop - 0.24 then play("tick", hubOf(m), 1.5) end -- you hear it coming
	local good = math.abs(w.spun - nextTop) < WINDOW
	if good ~= w.good then w.good = good marks(m, good) end
	if w.spun > nextTop + WINDOW then -- let it go by: it only slows down
		w.top, w.misses, w.period = nextTop, w.misses + 1, math.min(1.45, w.period + 0.12)
		if w.misses >= 2 then w.spin, w.misses, w.spun, w.top = false, 0, 0, 0 say() end
	end
	turn(m, w.spun)
end
local function spinPush()
	local w = work
	if w.back or glance > 0.5 then return end
	if not w.spin then
		w.spin, w.spun, w.top, w.misses = true, 0, 0, 0
		knock = 0.25
		play("tick", hubOf(w.model), 0.7, 2)
		say()
		return
	end
	local nextTop = w.top + 1
	if math.abs(w.spun - nextTop) <= WINDOW then
		w.top, w.misses, w.period = nextTop, 0, math.max(0.82, w.period - 0.07)
		request:FireServer("job", "hit")
	elseif w.spun - w.top > 0.3 then
		w.back, w.spin = { os.clock(), w.spun % 1 }, false
		request:FireServer("job", "bad")
		say()
	end
end
local function windStep(dt)
	local w, m = work, work.model
	if w.snap then
		local u = (os.clock() - w.snap[1]) / 0.45
		if u < 1 then turn(m, w.turned + w.snap[2] * (1 - u) ^ 2) needle(m, w.snap[2] * (1 - u) ^ 2) return end
		w.snap, w.t = nil, 0
	end
	if w.down and glance < 0.5 then
		w.t += dt / w.period * (0.7 + 0.6 * w.t)
		if math.floor(w.t * 9) ~= w.notch then w.notch = math.floor(w.t * 9) play("tick", hubOf(m), 1 + w.t * 0.8) end
		if w.t >= 1 then
			w.snap, w.down, w.good = { os.clock(), 1 }, false, false
			marks(m, false)
			request:FireServer("job", "bad")
			return
		end
	elseif w.t > 0 then -- the spring creeps back
		w.t = math.max(0, w.t - dt * 1.6)
	end
	local good = w.t > GREEN[1] and w.t < GREEN[2]
	if good ~= w.good then w.good = good marks(m, good) end
	turn(m, w.turned + w.t)
	needle(m, w.t)
end
local function windPush(down)
	local w = work
	if down then if not w.snap then w.down, w.t, w.notch = true, 0, 0 end return end
	if not w.down then return end
	w.down = false
	if w.t > GREEN[1] and w.t < GREEN[2] then
		w.turned, w.t, w.period = w.turned + w.t, 0, math.max(0.75, w.period - 0.06)
		request:FireServer("job", "hit")
	end
end

-- your eyes ------------------------------------------------------------------------------------------------------------------
local yaw, pitch, leaving = 0, 0, nil
local function bodyVisible(v)
	for _, p in player.Character and player.Character:GetDescendants() or {} do if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = v and 0 or 1 end end
end
local function look(dt)
	local cam = workspace.CurrentCamera
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	local d = UserInputService:GetMouseDelta()
	yaw, pitch = math.clamp(yaw - d.X * 0.0022, -0.6, 0.6), math.clamp(pitch - d.Y * 0.0022, -0.35, 0.35)
	local back = peek or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonL1)
	glance += ((back and 1 or 0) - glance) * (1 - math.exp(-dt * 12))
	knock = math.max(0, knock - dt * 2.4 * math.max(knock, 0.3))
	local base = work.model:GetPivot() * work.model:GetAttribute("Eye")
	local bx, by = base:ToOrientation()
	local rot = CFrame.fromOrientation(bx * (1 - glance) + pitch, by + glance * 2.75 + yaw, 0)
	local pos = base.Position + Vector3.new(0, math.sin(os.clock() * 1.7) * 0.02, 0)
	local j = player:GetAttribute("ReduceFlash") ~= "Off" and 0 or knock * knock * 0.045
	local want = CFrame.new(pos) * rot * CFrame.Angles(rng:NextNumber(-j, j), rng:NextNumber(-j, j), 0) * CFrame.new(0, 0, knock * 0.3)
	local u = math.min(1, (os.clock() - work.t0) / 0.4)
	cam.CFrame = u < 1 and work.from:Lerp(want, u * u * (3 - 2 * u)) or want
end

-- hands on, hands off -------------------------------------------------------------------------------------------------------
local PUSH = { spin = function(down) if down then spinPush() end end, wind = windPush }
local STEP = { spin = spinStep, wind = windStep }
local breathPush
local function onPush(_, state)
	local down = state == Enum.UserInputState.Begin
	if breath then if down then breathPush() end
	elseif work and not work.done then PUSH[work.kind](down) end
	return Enum.ContextActionResult.Sink
end
local function off()
	if not work then return end
	RunService:UnbindFromRenderStep("StoryJob")
	ContextActionService:UnbindAction("StoryJobPush")
	ContextActionService:UnbindAction("StoryJobLeave")
	marks(work.model, false)
	turn(work.model, 0)
	needle(work.model, 0)
	work, gui.Enabled, glance, knock, peek = nil, false, 0, 0, false
	local cam = workspace.CurrentCamera
	if cam.CameraType == Enum.CameraType.Scriptable and not player:GetAttribute("Hiding") then cam.CameraType = Enum.CameraType.Custom end
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	bodyVisible(true)
	player:SetAttribute("HideHeld", nil)
	Menus.block("job", false)
	for _, b in { pushBtn or false, leaveBtn or false, backBtn or false } do if b then b.root.Visible = false end end
	task.delay(0.3, function() if not work then PromptService.Enabled = true end end)
end
local function button(name, text, pos)
	local b = Faz.button(gui, name, pos, UDim2.fromOffset(120, 84), "box_card", { text = text })
	b.root.AnchorPoint = Vector2.new(1, 1)
	return b
end
local function on(d)
	off()
	if not d.model or not d.model.Parent then request:FireServer("job", "off") return end
	Menus.closeAll()
	Menus.block("job", true)
	local cam = workspace.CurrentCamera
	work = { model = d.model, kind = d.kind, t0 = os.clock(), from = cam.CFrame, spun = 0, top = 0, misses = 0, period = d.kind == "wind" and 1.25 or 1.35, t = 0, turned = 0 }
	yaw, pitch = 0, 0
	cam.CameraType = Enum.CameraType.Scriptable
	PromptService.Enabled = false
	player:SetAttribute("HideHeld", true)
	bodyVisible(false)
	gui.Enabled, card.Visible, ring.Visible = true, true, false
	RunService:BindToRenderStep("StoryJob", Enum.RenderPriority.Camera.Value + 2, function(dt)
		if not work.model.Parent then off() return end
		dt = math.min(dt, 0.1)
		look(dt)
		if not work.done then STEP[work.kind](dt) end
	end)
	ContextActionService:BindActionAtPriority("StoryJobPush", onPush, false, 3000, Enum.UserInputType.MouseButton1, Enum.KeyCode.Space, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonR2)
	ContextActionService:BindActionAtPriority("StoryJobLeave", function(_, s)
		if s == Enum.UserInputState.Begin and work and os.clock() - work.t0 > 0.35 then request:FireServer("job", "off") off() end
		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode.E, Enum.KeyCode.ButtonB)
	if touch and not pushBtn then
		pushBtn, leaveBtn, backBtn = button("Push", "PUSH", UDim2.new(1, -20, 1, -100)), button("LetGo", "LET GO", UDim2.new(1, -20, 1, -200)), button("Behind", "BEHIND", UDim2.new(1, -150, 1, -100))
		pushBtn.root.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then onPush(nil, Enum.UserInputState.Begin) end end)
		pushBtn.root.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then onPush(nil, Enum.UserInputState.End) end end)
		leaveBtn.root.Activated:Connect(function() request:FireServer("job", "off") off() end)
		backBtn.root.InputBegan:Connect(function() peek = true end)
		backBtn.root.InputEnded:Connect(function() peek = false end)
	end
	for _, b in { pushBtn or false, leaveBtn or false, backBtn or false } do if b then b.root.Visible = true end end
	say()
end
local function fx(d)
	local m = d.model
	if not m or not m.Parent then return end
	local mine = work and work.model == m
	if d.what == "hit" then
		play("hit", hubOf(m), 0.75 + (d.n or 1) * 0.05)
		play("metal", hubOf(m), 0.9 + (d.n or 1) * 0.04)
		if mine then knock = 0.3 end
	elseif d.what == "bad" then
		play("bad", hubOf(m), 0.8)
		play("thud", hubOf(m), 1.2)
		sparks(m, 26)
		if mine then knock = 1 end
	elseif d.what == "done" then
		play("on", hubOf(m), 0.8)
		if mine then work.done = true knock = 0.7 say() end
	end
	if not mine and d.what ~= "done" then -- somebody else is at the handle
		task.spawn(function()
			local t0 = os.clock()
			while m.Parent and os.clock() - t0 < 0.7 do local u = (os.clock() - t0) / 0.7 turn(m, d.what == "bad" and -0.35 * math.sin(u * math.pi) or 1 - (1 - u) ^ 2) RunService.RenderStepped:Wait() end
		end)
	end
end

-- your breath: he stands outside. Three good ones and he moves on, two bad ones and he has heard you ---------------------------
local function paintRing()
	for i, t in ticks do
		local d = math.abs((i / 60 - breath.zone + 0.5) % 1 - 0.5)
		t.BackgroundColor3 = d <= breath.half and E.PHOS or E.LINE
	end
end
local function breathOff()
	if not breath then return end
	breath, ring.Visible, gui.Enabled = nil, false, work ~= nil
	RunService:UnbindFromRenderStep("StoryBreath")
	ContextActionService:UnbindAction("StoryJobPush")
	if pushBtn then pushBtn.root.Visible = false end
end
function breathPush()
	local b = breath
	if os.clock() - b.last < 0.25 then return end
	b.last = os.clock()
	local good = math.abs((b.a - b.zone + 0.5) % 1 - 0.5) <= b.half + 0.012
	request:FireServer("breath", good)
	hand:FindFirstChildOfClass("Frame").BackgroundColor3 = good and E.PHOS or E.RED
	b.zone, b.passed = (b.a + 0.4 + math.random() * 0.35) % 1, 0
	paintRing()
	task.delay(0.2, function() hand:FindFirstChildOfClass("Frame").BackgroundColor3 = E.CREAM end)
end
local function breathOn()
	if breath then return end
	breath = { a = 0, zone = 0.55, half = 0.075, last = 0, passed = 0 }
	gui.Enabled, ring.Visible, card.Visible = true, true, true
	paintRing()
	say()
	ContextActionService:BindActionAtPriority("StoryJobPush", onPush, false, 3000, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonR2)
	if touch then
		if not pushBtn then
			pushBtn = button("Push", "PUSH", UDim2.new(1, -20, 1, -100))
			pushBtn.root.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then onPush(nil, Enum.UserInputState.Begin) end end)
		end
		pushBtn.root.Visible = true
	end
	RunService:BindToRenderStep("StoryBreath", Enum.RenderPriority.Last.Value, function(dt)
		local b = breath
		if not player:GetAttribute("Hiding") then breathOff() return end
		local step = math.min(dt, 0.1) / 1.45
		local before = (b.a - b.zone - b.half) % 1
		b.a = (b.a + step) % 1
		if before > 0.9 and (b.a - b.zone - b.half) % 1 < 0.1 then -- it went past the green and you did nothing
			request:FireServer("breath", false)
			b.zone = (b.a + 0.45 + math.random() * 0.25) % 1
			paintRing()
		end
		hand.Rotation = b.a * 360
	end)
end

-- power and tape (Chapter 1's office), music (Chapter 2's box): up to two bars, top centre under TASK.EXE ----------------------------
local bars = Faz.new("ScreenGui", { Name = "StoryBars", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 29, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
local holder = Faz.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 116), Size = UDim2.fromOffset(420, 40), BackgroundTransparency = 1 }, bars)
local barScale = Faz.new("UIScale", {}, holder)
K.onScale(function(s) barScale.Scale = math.clamp(s, 0.7, 0.95) holder.Position = UDim2.new(0.5, 0, 0, 22 + 100 * barScale.Scale) end)
local rows = {}
local function row(i)
	if rows[i] then return rows[i] end
	local c = K.card(holder, "Bar" .. i, UDim2.fromOffset(0, 0), UDim2.fromOffset(204, 32), 2, "box_well")
	local name = Faz.line({ Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(64, 31), FontFace = F.PIX, TextSize = 10, TextColor3 = E.PHOS_MID, ZIndex = 4 }, c)
	local cells = {}
	for q = 1, 10 do cells[q] = Faz.new("Frame", { Position = UDim2.fromOffset(74 + (q - 1) * 12, 9), Size = UDim2.fromOffset(9, 14), BackgroundColor3 = E.LINE, BorderSizePixel = 0, ZIndex = 4 }, c) end
	rows[i] = { card = c, name = name, cells = cells }
	return rows[i]
end
function Hands.bars(list) -- { { name, 0..1, danger = true when low is bad } }
	list = list or {}
	for i = 1, 2 do
		local d, r = list[i], (list[i] or rows[i]) and row(i)
		if r then
			r.card.Visible = d ~= nil
			if d then
				r.card.Position = UDim2.fromOffset(#list == 1 and 108 or (i - 1) * 216, 0)
				r.name.Text = d[1]
				local color = d.danger and (d[2] < 0.2 and E.RED or d[2] < 0.45 and E.AMBER) or E.PHOS
				for q, cell in r.cells do cell.BackgroundColor3 = d[2] * 10 > q - 0.95 and color or E.LINE end
			end
		end
	end
end

function Hands.on(d)
	if d.k == "on" then on(d) elseif d.k == "off" then off() elseif d.k == "fx" then fx(d)
	elseif d.k == "breath" then if d.on then breathOn() else breathOff() end
	elseif d.k == "bars" then Hands.bars(d.list) end
end
function Hands.setVisible(v) bars.Enabled = v end
function Hands.init()
	gui.Parent, bars.Parent = player:WaitForChild("PlayerGui"), player.PlayerGui
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(say)
	player.CharacterAdded:Connect(function() off() breathOff() end)
end
return Hands

--!strict
-- CompanyIntro client (ReplicatedStorage.CompanyIntro.Client, RunContext = Client).
-- Plays "The Boss's Office": a private copy of the set, the player's own avatar in the guest chair, Kessler posed
-- from AnimData (authored in Blender), scripted camera, typed text. Skippable from 2 s; tap advances a finished line.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local StarterGui = game:GetService("StarterGui")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local PPS = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer :: Player
local folder = script.Parent :: Instance
local remote = folder:WaitForChild("Signal") :: RemoteEvent
local Anim = require(folder:WaitForChild("AnimData")) :: any
local ORIGIN = CFrame.new(0, 600, -3000)
local END = 14.0
local SKIP_AT = 2.0

local GOLD = Color3.fromRGB(214, 168, 82)
local CREAM = Color3.fromRGB(240, 230, 208)
local INK = Color3.fromRGB(10, 9, 12)

-- beat: { start, text }
local LINES = {
	{ 1.0, "You're the new hire? You're late." },
	{ 3.5, "The old Freddy's places get demolished Friday." },
	{ 6.0, "Anything worth money comes out first. Every scrap." },
	{ 8.5, "Van. Flashlight. And a taser, in case anything goes wrong..." },
	{ 11.0, "...not that it will." },
	{ 12.5, "Hit your quota. Or don't come back." },
}
-- shot: { start, camera from, camera to, look at, vertical fov, handheld sway }
local SHOTS = {
	{ 0.0, Vector3.new(3.8, 7.1, 9.0), Vector3.new(3.2, 6.8, 7.8), Vector3.new(-0.8, 4.2, -4), 58, 0.12 },
	{ 3.5, Vector3.new(4.0, 7.3, 5.2), Vector3.new(3.0, 7.1, 3.6), Vector3.new(-3.2, 5.6, -8), 50, 0 },
	{ 6.0, Vector3.new(-1.6, 5.6, 0.2), Vector3.new(-1.0, 5.4, -0.6), Vector3.new(0.1, 4.9, -5.2), 45, 0 },
	{ 8.5, Vector3.new(0.6, 8.0, 2.4), Vector3.new(0.4, 7.4, 1.6), Vector3.new(0.2, 3.2, -1.3), 46, 0 },
	{ 11.0, Vector3.new(0.9, 5.5, 0.6), Vector3.new(0.5, 5.4, -0.6), Vector3.new(0, 5.2, -5.3), 42, 0 },
	{ 12.5, Vector3.new(3.4, 6.9, 8.4), Vector3.new(3.8, 7.2, 9.2), Vector3.new(-0.8, 4.2, -4), 58, 0.12 },
}

local playing = false

local function sound(id: number, volume: number, speed: number?, looped: boolean?): Sound
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://" .. id
	s.Volume = volume
	s.PlaybackSpeed = speed or 1
	s.Looped = looped == true
	s.Parent = SoundService
	s:Play()
	if not looped then
		s.Ended:Once(function() s:Destroy() end)
		task.delay(6, function() s:Destroy() end)
	end
	return s
end

local function new(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	i.Parent = parent
	return i
end

local function corner(p: Instance, r: number)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, p)
end

---------------------------------------------------------------- set dressing
-- clone one of the game's own tools and lay it on the desk
local function toolProp(name: string, pos: Vector3, yaw: number, length: number, parent: Instance): Model?
	local src = game:GetService("ReplicatedStorage"):FindFirstChild(name)
	if not src or not src:IsA("Model") then return nil end
	local m = src:Clone()
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
		elseif d:IsA("LuaSourceContainer") or d:IsA("Sound") then
			d:Destroy()
		end
	end
	local _, size = m:GetBoundingBox()
	m:ScaleTo(m:GetScale() * length / math.max(size.X, size.Y, size.Z))
	m:PivotTo(ORIGIN * CFrame.new(pos) * CFrame.Angles(0, yaw, 0))
	local cf, sz = m:GetBoundingBox()
	m:PivotTo(m:GetPivot() + Vector3.new(0, (ORIGIN.Position.Y + 3.2 + sz.Y / 2) - cf.Position.Y, 0))
	m.Parent = parent
	return m
end

local function show(m: Instance?, visible: boolean)
	if not m then return end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then d.LocalTransparencyModifier = if visible then 0 else 1 end
	end
end

-- the player's own avatar, sitting in the cheap chair
local function seatAvatar(parent: Instance)
	local char = player.Character or player.CharacterAdded:Wait()
	local t = os.clock()
	while not player:HasAppearanceLoaded() and os.clock() - t < 3 do task.wait(0.1) end
	if not char:WaitForChild("HumanoidRootPart", 6) then return end
	char:WaitForChild("LowerTorso", 2)
	local was = char.Archivable
	char.Archivable = true
	local c = char:Clone()
	char.Archivable = was
	for _, d in c:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Animator") or d:IsA("ForceField") or d:IsA("Sound") or d:IsA("BillboardGui") then
			d:Destroy()
		end
	end
	local hum = c:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	local root = c:FindFirstChild("HumanoidRootPart") :: BasePart
	root.Anchored = true
	for _, d in c:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			if d ~= root then d.Anchored = false end
		end
	end
	local bend = {
		RightHip = math.rad(88), LeftHip = math.rad(88), RightKnee = math.rad(-84), LeftKnee = math.rad(-84),
		RightShoulder = math.rad(22), LeftShoulder = math.rad(22), RightElbow = math.rad(55), LeftElbow = math.rad(55),
		["Right Hip"] = 0, ["Left Hip"] = 0,
	}
	root.CFrame = ORIGIN * CFrame.new(0, 3.4, 3.0)
	c.Parent = parent
	for _, d in c:GetDescendants() do
		local a = bend[d.Name]
		if a and d:IsA("Motor6D") then
			d.C0 = d.C0 * CFrame.Angles(a, 0, 0)
			d.Transform = CFrame.identity
		elseif a and d:IsA("AnimationConstraint") then
			d.Transform = CFrame.Angles(a, 0, 0)
		end
	end
	task.wait()
	local seat = c:FindFirstChild("LowerTorso") or c:FindFirstChild("Torso")
	if seat and seat:IsA("BasePart") then
		local lift = (ORIGIN.Position.Y + 2.05) - (seat.Position.Y - seat.Size.Y / 2)
		root.CFrame += Vector3.new(0, lift, 0)
	end
end

---------------------------------------------------------------- Kessler
local function smooth(a: number): number
	return a * a * (3 - 2 * a)
end

-- overlap: the head leads a turn, forearms drag behind the upper arms
local LAG = { Root = 0, Torso = 0.03, Head = -0.04, UpperL = 0.06, UpperR = 0.06, LowerL = 0.11, LowerR = 0.11 }
local function easeBack(a: number): number
	local c, b = 1.4, a - 1
	return 1 + (c + 1) * b * b * b + c * b * b
end

local function makeRig(set: Model)
	-- the boss is a Roblox avatar: every part (and the chair) says which joint it rides
	local parts = {}
	for _, p in set:GetDescendants() do
		local j = p:IsA("BasePart") and (p:GetAttribute("Joint") or (p.Name == "BossChair" and "Root"))
		if j then
			local part = p :: BasePart
			local rel = ORIGIN:ToObjectSpace(part.CFrame)
			table.insert(parts, { part = part, joint = j, offset = CFrame.new(-Anim.Pivot[j]) * rel })
		end
	end
	return function(t: number)
		local keys = Anim.Keys
		local J: { [string]: CFrame } = {}
		for _, j in Anim.Order do
			local jt = t - (LAG :: any)[j]
			local a, b = keys[1], keys[1]
			for i = 1, #keys do
				if keys[i].t <= jt then a, b = keys[i], keys[i + 1] or keys[i] end
			end
			local x = if b.t > a.t then math.clamp((jt - a.t) / (b.t - a.t), 0, 1) else 0
			local f = if b.back then easeBack(x) else smooth(x)
			local qa, qb = a[j], b[j]
			local rot = CFrame.new(0, 0, 0, qa[1], qa[2], qa[3], qa[4]):Lerp(CFrame.new(0, 0, 0, qb[1], qb[2], qb[3], qb[4]), f)
			local parent = Anim.Parent[j]
			local base = if parent then J[parent] * CFrame.new(Anim.Pivot[j] - Anim.Pivot[parent]) else CFrame.new(Anim.Pivot[j])
			J[j] = base * rot
		end
		-- slow breathing so he is never a statue
		J.Torso *= CFrame.new(0, math.sin(t * 2.4) * 0.015, 0)
		J.Head *= CFrame.new(0, math.sin(t * 2.4) * 0.015, 0)
		for _, e in parts do
			e.part.CFrame = ORIGIN * J[e.joint] * e.offset
		end
	end
end

---------------------------------------------------------------- UI
local function buildGui()
	local gui = new("ScreenGui", { Name = "FirstShiftIntro", DisplayOrder = 1000, IgnoreGuiInset = true, ResetOnSpawn = false }, player:WaitForChild("PlayerGui"))
	local black = new("Frame", { Name = "Black", BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ZIndex = 5 }, gui)
	local caption = new("TextLabel", { Name = "Caption", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.14), Font = Enum.Font.SpecialElite, TextColor3 = CREAM, TextScaled = true, Text = "", ZIndex = 6 }, gui)
	new("UITextSizeConstraint", { MaxTextSize = 30 }, caption)
	local box = new("Frame", { Name = "Box", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.new(0.82, 0, 0, 96), BackgroundColor3 = INK, BackgroundTransparency = 0.18, Visible = false, ZIndex = 2 }, gui)
	new("UISizeConstraint", { MaxSize = Vector2.new(760, 120) }, box)
	corner(box, 8)
	new("UIStroke", { Color = GOLD, Thickness = 2 }, box)
	local tag = new("TextLabel", { BackgroundColor3 = GOLD, Position = UDim2.new(0, 14, 0, -13), Size = UDim2.fromOffset(112, 26), Font = Enum.Font.RobotoMono, TextColor3 = INK, TextSize = 18, Text = "KESSLER", ZIndex = 3 }, box)
	corner(tag, 4)
	local line = new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0, 18), Size = UDim2.new(1, -36, 1, -28), Font = Enum.Font.SpecialElite, TextColor3 = CREAM, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Text = "", ZIndex = 3 }, box)
	new("UITextSizeConstraint", { MaxTextSize = 28 }, line)
	local skip = new("TextButton", { Name = "Skip", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 54), Size = UDim2.fromOffset(96, 44), BackgroundColor3 = INK, BackgroundTransparency = 0.25, Font = Enum.Font.RobotoMono, TextColor3 = CREAM, TextSize = 22, Text = "▶▶|", Visible = false, ZIndex = 8 }, gui)
	corner(skip, 8)
	new("UIStroke", { Color = GOLD, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, skip)
	return gui, black, caption, box, line, skip
end

-- first objective, symbols first: points new players at Night 1 until they queue
local function objective()
	local gui = new("ScreenGui", { Name = "CompanyObjective", DisplayOrder = 20, ResetOnSpawn = false }, player:WaitForChild("PlayerGui"))
	local chip = new("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(190, 42), BackgroundColor3 = INK, BackgroundTransparency = 0.15, Font = Enum.Font.RobotoMono, TextColor3 = CREAM, TextSize = 22, Text = "🌙 1  ➜  💰" }, gui)
	corner(chip, 8)
	new("UIStroke", { Color = GOLD, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, chip)
	local scale = new("UIScale", {}, chip)
	TweenService:Create(scale, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true), { Scale = 1.12 }):Play()
	task.spawn(function()
		local t = os.clock()
		while os.clock() - t < 120 and type(player:GetAttribute("Queue")) ~= "number" do task.wait(0.5) end
		gui:Destroy()
	end)
end

---------------------------------------------------------------- the scene
-- Everything taken from the player is pushed onto `undo`, so an error or a stall can never leave them on black.
local function scene(replay: boolean, undo: { () -> () })
	local source = folder:FindFirstChild("Set") :: Instance
	local gui, black, caption, box, line, skip = buildGui()
	table.insert(undo, function() gui:Destroy() end)
	local hum = sound(104588137862268, 0.3, 1, true)
	local wind = sound(81404060588532, 0.12, 1, true)
	table.insert(undo, function()
		hum:Destroy()
		wind:Destroy()
		for _, c in SoundService:GetChildren() do
			if c:IsA("Sound") and c.SoundId == "rbxassetid://236387093" then c:Destroy() end
		end
	end)

	-- take over the screen, remembering what to give back
	local camera = workspace.CurrentCamera
	local hidden: { ScreenGui } = {}
	local pg = player:WaitForChild("PlayerGui")
	local function hide(c: Instance)
		if c:IsA("ScreenGui") and c ~= gui and c.Enabled then
			c.Enabled = false
			table.insert(hidden, c)
		end
	end
	for _, c in pg:GetChildren() do hide(c) end
	local added = pg.ChildAdded:Connect(function(c) task.defer(hide, c) end)
	local core = {}
	for _, t in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Chat, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.Health } do
		core[t] = StarterGui:GetCoreGuiEnabled(t)
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, false)
	end
	local prompts = PPS.Enabled
	PPS.Enabled = false
	table.insert(undo, function()
		added:Disconnect()
		for _, g in hidden do
			if g.Parent then g.Enabled = true end
		end
		for k, v in core do pcall(StarterGui.SetCoreGuiEnabled, StarterGui, k, v) end
		PPS.Enabled = prompts
	end)
	-- hold the avatar still (this place has no PlayerModule to disable)
	local frozen: BasePart? = nil
	local function freeze()
		local r = player.Character and (player.Character :: Model):FindFirstChild("HumanoidRootPart")
		if r and r:IsA("BasePart") and not r.Anchored then
			r.Anchored, frozen = true, r
		end
	end
	table.insert(undo, function()
		if frozen then frozen.Anchored = false end
	end)

	local stage = new("Folder", { Name = "CompanyIntroStage" }, workspace)
	table.insert(undo, function() stage:Destroy() end)
	local set = source:Clone() :: Model
	set:PivotTo(ORIGIN * set:GetPivot())
	set.Parent = stage
	local S = set :: any

	local loaded = false
	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync({ set }) end)
		loaded = true
	end)
	task.spawn(seatAvatar, stage)

	local pose = makeRig(set)
	pose(0)
	local flash = toolProp("FlashlightTemplateTemu", Vector3.new(-0.45, 3.2, -1.55), math.rad(70), 1.15, stage)
	local taser = toolProp("InfiniteTaserModel", Vector3.new(-1.75, 3.2, -1.85), math.rad(40), 0.95, stage)
	show(flash, false)
	show(taser, false)
	local keys = S.Keys :: BasePart
	local keysRest = keys.CFrame
	local boxParts = { S.KitBox :: BasePart, S.KitLabel :: BasePart }
	local boxRest = { boxParts[1].CFrame, boxParts[2].CFrame }
	local pins = { S.Pin1, S.Pin2, S.Pin3, S.Pin4 } :: { BasePart }
	local ceil = S.Light_Ceil.PointLight :: PointLight
	local tube = S.Tube :: BasePart
	local ceilBase, tubeColor = ceil.Brightness, tube.Color

	local oldType, oldFov = camera.CameraType, camera.FieldOfView
	local cc = new("ColorCorrectionEffect", { Name = "CompanyIntroCC", Contrast = 0.02, Saturation = -0.15, Brightness = 0 }, Lighting)
	-- the lobby's outdoor look (snow, fog, blur, grade) stays outside
	for _, e in Lighting:GetChildren() do
		if e ~= cc and (e:IsA("ColorCorrectionEffect") or e:IsA("DepthOfFieldEffect") or e:IsA("BloomEffect")) and e.Enabled then
			e.Enabled = false
			table.insert(undo, function() e.Enabled = true end)
		elseif e:IsA("Atmosphere") then
			local d = e.Density
			e.Density = 0
			table.insert(undo, function() e.Density = d end)
		end
	end
	local cloud = workspace:FindFirstChild("SnowCloud")
	for _, e in if cloud then cloud:GetDescendants() else {} do
		if e:IsA("ParticleEmitter") and e.Enabled then
			e.Enabled = false
			e:Clear()
			table.insert(undo, function() e.Enabled = true end)
		end
	end
	table.insert(undo, function()
		cc:Destroy()
		camera.CameraType = if oldType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else oldType
		camera.FieldOfView = oldFov
		local h = player.Character and (player.Character :: Model):FindFirstChildOfClass("Humanoid")
		if h then camera.CameraSubject = h end
	end)

	-- point the camera at the office while the screen is still black, so it is lit before the reveal,
	-- and lift the ambient light so low graphics settings can never show a black room
	local ambient = Lighting.Ambient
	Lighting.Ambient = Color3.fromRGB(78, 68, 62)
	table.insert(undo, function() Lighting.Ambient = ambient end)
	local coveredAt = os.clock()
	local cover = RunService.RenderStepped:Connect(function()
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = SHOTS[1][5] :: number
		camera.CFrame = CFrame.lookAt(ORIGIN * (SHOTS[1][2] :: Vector3), ORIGIN * (SHOTS[1][4] :: Vector3))
		camera.Focus = CFrame.new(ORIGIN * (SHOTS[1][4] :: Vector3))
		freeze()
	end)
	table.insert(undo, function() cover:Disconnect() end)

	-- caption on black while the set streams in (4 s cap)
	local head = "FAZBEAR ASSET RECOVERY  ·  11:58 PM"
	for i = 1, #head do
		caption.Text = string.sub(head, 1, i)
		if i % 2 == 0 then sound(9113145647, 0.12, 1.7 + math.random() * 0.3) end
		task.wait(0.025)
	end
	local w = os.clock()
	while not loaded and os.clock() - w < 4 do task.wait(0.1) end
	task.wait(0.35)
	while os.clock() - coveredAt < 2.4 do task.wait(0.1) end
	cover:Disconnect()

	local t, done, skipped = 0, false, false
	local lineAt, typed = 0, 0
	local fired: { [string]: boolean } = {}
	local function once(key: string, at: number, fn: () -> ())
		if not fired[key] and t >= at then
			fired[key] = true
			fn()
		end
	end
	local function doSkip()
		if not done and t >= SKIP_AT then
			done, skipped = true, true
		end
	end
	local function advance()
		if done or lineAt == 0 or typed < #LINES[lineAt][2] then return end
		local nextStart = if LINES[lineAt + 1] then LINES[lineAt + 1][1] else END
		if nextStart - t > 0.15 then t = nextStart - 0.05 end
	end
	skip.Activated:Connect(doSkip)
	local input = UIS.InputBegan:Connect(function(o, processed)
		if o.KeyCode == Enum.KeyCode.ButtonB or o.KeyCode == Enum.KeyCode.Backspace then
			doSkip()
		elseif not processed and (o.UserInputType == Enum.UserInputType.MouseButton1 or o.UserInputType == Enum.UserInputType.Touch
			or o.KeyCode == Enum.KeyCode.Space or o.KeyCode == Enum.KeyCode.ButtonA) then
			advance()
		end
	end)
	table.insert(undo, function() input:Disconnect() end)

	remote:FireServer(if replay then "replay" else "started")
	TweenService:Create(black, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(caption, TweenInfo.new(0.9), { TextTransparency = 1 }):Play()
	sound(74069346042848, 0.35, 0.8)
	local started = os.clock()

	while not done do
		local dt = RunService.RenderStepped:Wait()
		freeze()
		t += math.min(dt, 0.1)
		if t >= END then break end

		local shot = 1
		for i = 1, #SHOTS do
			if t >= SHOTS[i][1] then shot = i end
		end
		local s = SHOTS[shot]
		local untilT = if SHOTS[shot + 1] then SHOTS[shot + 1][1] else END
		local f = smooth(math.clamp((t - s[1]) / (untilT - s[1]), 0, 1))
		local from = (s[2] :: Vector3):Lerp(s[3] :: Vector3, f)
		local sway = Vector3.new(math.sin(t * 1.7), math.sin(t * 2.3), 0) * (s[6] :: number)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = s[5] :: number
		camera.CFrame = CFrame.lookAt(ORIGIN * (from + sway), ORIGIN * (s[4] :: Vector3))
		camera.Focus = CFrame.new(ORIGIN * (s[4] :: Vector3)) -- or the engine keeps lighting the lobby, not the office

		pose(t)

		-- dialogue
		local n = 0
		for i = 1, #LINES do
			if t >= LINES[i][1] then n = i end
		end
		if n ~= lineAt then
			lineAt, typed = n, 0
			box.Visible = true
			line.Text = LINES[n][2]
			line.MaxVisibleGraphemes = 0
		end
		if lineAt > 0 then
			local want = math.min(#LINES[lineAt][2], math.floor((t - LINES[lineAt][1]) * 38))
			if want > typed then
				if want // 3 > typed // 3 then sound(9113145647, 0.14, 0.85 + math.random() * 0.25) end
				typed = want
				line.MaxVisibleGraphemes = typed
			end
		end
		skip.Visible = t >= SKIP_AT

		-- beats
		once("creak", 2.0, function() sound(125931088047252, 0.5) end)
		for i = 1, 4 do
			once("pin" .. i, 3.9 + i * 0.4, function()
				local p = pins[i]
				p.Material = Enum.Material.Neon
				p.Color = Color3.fromRGB(255, 60, 45)
				new("PointLight", { Color = p.Color, Range = 3.5, Brightness = 2 }, p)
				sound(9113145647, 0.6, 0.6 + i * 0.08)
			end)
		end
		once("lean", 6.1, function() sound(122991961380915, 0.35, 0.8) end)
		once("slide", 8.6, function() sound(75708083345125, 0.45, 1.4) end)
		local slide = smooth(math.clamp((t - 8.6) / 0.8, 0, 1))
		for i, p in boxParts do p.CFrame = boxRest[i] + Vector3.new(0, 0, slide * 0.55) end
		local out = smooth(math.clamp((t - 9.0) / 0.45, 0, 1))
		keys.CFrame = (keysRest + Vector3.new(0, 0, slide * 0.55)):Lerp(keysRest + Vector3.new(-2.2, -0.11, 0.2), out)
			+ Vector3.new(0, math.sin(out * math.pi) * 0.7, 0)
		local function label(key: string, target: Instance?, text: string, at: number, id: number, speed: number)
			once(key, at, function()
				show(target, true)
				sound(id, 0.4, speed)
				local adornee = if target and target:IsA("Model") then target:FindFirstChildWhichIsA("BasePart", true) else target
				if not adornee then return end
				local bb = new("BillboardGui", { Name = key, Adornee = adornee, Size = UDim2.fromOffset(92, 30), StudsOffsetWorldSpace = Vector3.new(0, 0.75, 0), AlwaysOnTop = true }, adornee)
				local tl = new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = GOLD, Font = Enum.Font.RobotoMono, TextColor3 = INK, TextSize = 18, Text = text }, bb)
				corner(tl, 5)
				task.delay(10.9 - at, function() bb:Destroy() end)
			end)
		end
		label("van", keys, "🔑 VAN", 9.2, 9121189379, 1.6)
		label("light", flash, "🔦 LIGHT", 9.7, 9113145647, 0.9)
		label("zap", taser, "⚡ TASER", 10.3, 236387093, 2.2)
		-- the lights give up for a second
		local flicker = t >= 11.5 and t < 12.2 and math.noise(t * 23, 0.5) > -0.05
		ceil.Brightness = if flicker then 0.05 else ceilBase
		tube.Color = if flicker then Color3.fromRGB(60, 66, 80) else tubeColor
		once("buzz", 11.5, function()
			local b = sound(127823945232031, 0.55)
			task.delay(0.9, function() b:Destroy() end)
		end)
		once("dial", 12.7, function() sound(82593634625537, 0.2, 0.5) end)
		-- never leave a crackle looping
		once("zapstop", 10.9, function()
			for _, c in SoundService:GetChildren() do
				if c:IsA("Sound") and c.SoundId == "rbxassetid://236387093" then c:Destroy() end
			end
		end)
	end

	-- smash to black, title, hand control back
	input:Disconnect()
	skip.Visible, box.Visible = false, false
	black.BackgroundTransparency = 0
	for _, c in gui:GetChildren() do
		if c:IsA("BillboardGui") then c:Destroy() end
	end
	hum:Destroy()
	for _, c in SoundService:GetChildren() do
		if c:IsA("Sound") and c.SoundId == "rbxassetid://236387093" then c:Destroy() end
	end
	if not replay then remote:FireServer(if skipped then "skipped" else "completed", os.clock() - started) end
	if not skipped then
		sound(99895453377463, 0.5).TimePosition = 0
		caption.Text, caption.TextTransparency, caption.TextColor3 = "FNAF COMPANY", 0, GOLD
		caption.Font = Enum.Font.LuckiestGuy
		caption:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = 64
		task.wait(1.4)
		for _, c in SoundService:GetChildren() do
			if c:IsA("Sound") and c.SoundId == "rbxassetid://99895453377463" and c.Parent == SoundService then
				TweenService:Create(c, TweenInfo.new(0.6), { Volume = 0 }):Play()
			end
		end
	end

	-- hand the world back (all but the screen cover), then fade in
	while #undo > 1 do pcall(table.remove(undo) :: () -> ()) end
	TweenService:Create(caption, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
	TweenService:Create(black, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
	task.wait(0.65)
end

local function play(replay: boolean)
	if playing then return end
	if not folder:FindFirstChild("Set") then
		remote:FireServer("unsupported")
		return
	end
	playing = true
	local undo: { () -> () } = {}
	local function restore()
		while #undo > 0 do pcall(table.remove(undo) :: () -> ()) end
		playing = false
	end
	local watchdog = task.delay(35, restore)
	local ok, err = pcall(scene, replay, undo)
	if not ok then warn("[CompanyIntro] " .. tostring(err)) end
	pcall(task.cancel, watchdog)
	restore()
	if not replay then objective() end
end

-- small replay button, only for players who have already seen it
local function replayButton()
	local pg = player:WaitForChild("PlayerGui")
	if pg:FindFirstChild("CompanyReplay") then return end
	local gui = new("ScreenGui", { Name = "CompanyReplay", ResetOnSpawn = false, DisplayOrder = 2 }, pg)
	local b = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.42, 0), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = INK, BackgroundTransparency = 0.3, Font = Enum.Font.RobotoMono, TextSize = 24, TextColor3 = CREAM, Text = "🎬" }, gui)
	corner(b, 8)
	new("UIStroke", { Color = GOLD, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	b.Activated:Connect(function()
		if not playing and type(player:GetAttribute("Queue")) ~= "number" then
			play(true)
		end
	end)
end

remote.OnClientEvent:Connect(function(what: string, seen: boolean?)
	if what == "play" then
		play(false)
		replayButton()
	elseif what == "none" and seen then
		replayButton()
	end
end)

if not game:IsLoaded() then game.Loaded:Wait() end
remote:FireServer("ready")

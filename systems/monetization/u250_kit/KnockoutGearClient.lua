--!nonstrict
-- KnockoutGearClient (client, Nights and Story). u250. Draws the Punch Boxes (workspace.PunchBoxes, set by KnockoutGear), shows
-- where the box in your hand would stand, and plays the Shutdown Remote's pulse. Models: art/knockout_items (Blender).
--   box: dropped in with a bounce, three ticks while it winds, then the lid hops now and then. Something comes near: the lid
--   snaps open, the glove shoots out to its head on the spring, overshoots, wobbles limp, and the box folds away.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local K = require(RS:WaitForChild("KnockoutItems"))
local fxRE = RS:WaitForChild("KnockoutRemotes"):WaitForChild("Fx")
local folder = workspace:WaitForChild("PunchBoxes")
local template = RS:WaitForChild("PunchBoxModel")
local GOLD, RED, CYAN = Color3.fromRGB(255, 200, 80), Color3.fromRGB(255, 80, 60), Color3.fromRGB(120, 220, 255)
local SND = { click = "rbxassetid://9119072660", whoosh = "rbxassetid://118114948474571", swing = "rbxassetid://9120972444",
	zap = "rbxassetid://9114237705", servo = "rbxassetid://9118941971", thud = "rbxassetid://9118242144" }
local TOP = 1.0          -- the glove comes from this high in the box
local LID = math.rad(118)

local holder = Instance.new("Folder"); holder.Name = "KnockoutGearLocal"; holder.Parent = workspace
local function now() return workspace:GetServerTimeNow() end
local function backOut(t) t = math.clamp(t, 0, 1); return 1 + 2.7 * (t - 1) ^ 3 + 1.7 * (t - 1) ^ 2 end
local function sfx(id, at, vol, speed)
	local a = Instance.new("Attachment"); a.WorldPosition = at; a.Parent = workspace.Terrain
	local s = Instance.new("Sound"); s.SoundId = id; s.Volume = vol; s.PlaybackSpeed = speed or 1
	s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = 8; s.RollOffMaxDistance = 80; s.Parent = a; s:Play()
	Debris:AddItem(a, 4)
end
local function sparks(at, color, n, speed)
	local a = Instance.new("Attachment"); a.WorldPosition = at; a.Parent = workspace.Terrain
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	e.LightEmission = 1; e.LightInfluence = 0; e.Size = NumberSequence.new(0.45, 0); e.Lifetime = NumberRange.new(0.25, 0.55); e.Rate = 0
	e.Speed = NumberRange.new(speed * 0.5, speed); e.SpreadAngle = Vector2.new(180, 180); e.Drag = 4; e.Parent = a; e:Emit(n)
	Debris:AddItem(a, 1.5)
end
local function ghostly(m)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false end
	end
end

local boxes = {}
local function add(m)
	if not m:IsA("Model") or boxes[m] then return end
	local cf = m:GetAttribute("At")
	local t0 = os.clock()
	while typeof(cf) ~= "CFrame" and os.clock() - t0 < 3 and m.Parent do task.wait(); cf = m:GetAttribute("At") end
	if typeof(cf) ~= "CFrame" or boxes[m] then return end
	local vis = template:Clone()
	ghostly(vis)
	vis.Parent = holder
	local b = { model = m, vis = vis, cf = cf, base = vis:GetScale(), scale = 0, ticks = 0, hop = os.clock() + 2, hopT = -10, armed = false, fired = false,
		lid = vis.Lid, glove = vis.Glove, spring = vis.Spring, len = vis.Spring.Size.Z, body = {} }
	b.lidRel = vis:GetPivot():ToObjectSpace(vis.Lid:GetPivot())
	b.springXY = Vector2.new(vis.Spring.Size.X, vis.Spring.Size.Y)
	local l = Instance.new("PointLight"); l.Color = GOLD; l.Range = 7; l.Brightness = 0; l.Shadows = false; l.Parent = vis.Box
	b.light = l
	if m:GetAttribute("OwnerId") == player.UserId then
		local h = Instance.new("Highlight"); h.Adornee = vis; h.DepthMode = Enum.HighlightDepthMode.Occluded; h.FillTransparency = 1
		h.OutlineColor = GOLD; h.OutlineTransparency = 0.35; h.Parent = vis
	end
	boxes[m] = b
	sfx(SND.thud, cf.Position, 0.8, 1.5)
end
local function remove(m)
	local b = boxes[m]
	if not b then return end
	boxes[m] = nil
	sparks(b.cf.Position + Vector3.new(0, 1, 0), GOLD, 18, 12)
	sfx(SND.whoosh, b.cf.Position, 0.4, 1.5)
	b.vis:Destroy()
end
folder.ChildAdded:Connect(function(m) task.spawn(add, m) end)
folder.ChildRemoved:Connect(remove)
for _, m in ipairs(folder:GetChildren()) do task.spawn(add, m) end

local function setGlove(b, from, to, reach, show)   -- glove `reach` studs along from -> to, the spring behind it
	b.glove.Transparency, b.spring.Transparency = show and 0 or 1, show and 0 or 1
	if not show then return end
	local dir = to - from
	dir = dir.Magnitude > 0.05 and dir.Unit or Vector3.yAxis
	local up = math.abs(dir.Y) > 0.98 and Vector3.xAxis or Vector3.yAxis
	local at = CFrame.lookAlong(from, dir, up)
	b.glove:PivotTo(at * CFrame.new(0, 0, -reach))
	local len = math.max(reach, 0.15)
	b.spring.Size = Vector3.new(b.springXY.X, b.springXY.Y, len)
	b.spring.CFrame = at * CFrame.new(0, 0, -len / 2)
end

RunService:BindToRenderStep("KnockoutBoxes", Enum.RenderPriority.Camera.Value + 3, function()
	local t = now()
	for m, b in pairs(boxes) do
		local age = t - (m:GetAttribute("SetAt") or t)
		local firedAt = m:GetAttribute("FiredAt")
		local armAt = m:GetAttribute("ArmedAt") or t
		local s = backOut(age / 0.32)
		local lid, shake, squash = 0, 0, 0
		if not firedAt then
			local k = math.floor(math.clamp((age - 0.35) / 0.25, 0, 3))
			if k > b.ticks then b.ticks = k; sfx(SND.click, b.cf.Position, 0.35, 1.9 + k * 0.2) end
			if t < armAt then
				shake = math.sin(age * 60) * 0.015
			else
				if not b.armed then b.armed = true; sparks(b.cf.Position + Vector3.new(0, 2, 0), GOLD, 8, 7) end
				if os.clock() > b.hop then b.hop = os.clock() + 2 + math.random() * 1.5; b.hopT = os.clock(); sfx(SND.click, b.cf.Position, 0.12, 2.4) end
				local h = (os.clock() - b.hopT) / 0.3
				if h < 1 then lid = math.abs(math.sin(h * math.pi * 2)) * (1 - h) * 0.32; shake = math.sin(h * 40) * 0.02 * (1 - h) end
				b.light.Brightness = 0.5 + 0.35 * math.sin(os.clock() * 4)
			end
			setGlove(b, Vector3.zero, Vector3.zero, 0, false)
		else
			local f = t - firedAt
			if not b.fired then
				b.fired = true
				sfx(SND.swing, b.cf.Position, 1, 0.9); sfx(SND.servo, b.cf.Position, 0.5, 1.8)
				b.light.Brightness = 2
			end
			b.light.Brightness = math.max(0, 2 - f * 4)
			lid = LID * backOut(f / 0.12)
			local from = b.cf * Vector3.new(0, TOP, 0)
			local hit = m:GetAttribute("HitAt") or from + Vector3.new(0, 5, 0)
			local full = math.max((hit - from).Magnitude - 0.9, 1.2)
			local reach
			if f < K.BOX.HIT_DELAY then reach = 0.3 + (full * 1.1 - 0.3) * (f / K.BOX.HIT_DELAY) ^ 1.6     -- out, past the head
			elseif f < 0.42 then local u = (f - K.BOX.HIT_DELAY) / (0.42 - K.BOX.HIT_DELAY); reach = full * (1.1 - 0.1 * u + 0.05 * math.sin(u * 20) * (1 - u))
			else
				local u = math.clamp((f - 0.42) / 0.5, 0, 1)
				reach = full + (1.5 - full) * (u * u * (3 - 2 * u))                                      -- limp, and back
			end
			-- it sags and swings once it's spent
			local w = math.clamp((f - 0.42) / 0.5, 0, 1)
			local swing = math.exp(-math.max(f - 0.9, 0) * 1.6) * math.sin(f * 11) * 0.5 * w
			local dir = (hit - from).Unit
			local rest = (Vector3.yAxis + b.cf.LookVector * 0.25 + b.cf.RightVector * swing).Unit
			setGlove(b, from, from + dir:Lerp(rest, w), reach, true)
			shake = math.sin(f * 50) * 0.05 * math.exp(-f * 6)
			squash = 0.18 * math.exp(-f * 9) * math.cos(f * 30)
			if f > K.BOX.LINGER - 0.35 then s = math.max(0.03, 1 - ((f - K.BOX.LINGER + 0.35) / 0.35) ^ 2) end
		end
		s = math.max(s, 0.03)
		local at = b.cf * CFrame.new(0, -squash * 0.4, 0) * CFrame.Angles(shake, 0, shake * 0.7)
		local moving = math.abs(s - b.scale) > 1e-3
		if moving and not firedAt then b.scale = s; b.vis:ScaleTo(b.base * s) end
		for _, n in ipairs({ "Box", "Metal" }) do b.vis[n]:PivotTo(at) end
		b.lid:PivotTo(at * CFrame.new(b.lidRel.Position * (firedAt and 1 or s)) * b.lidRel.Rotation * CFrame.Angles(lid, 0, 0))
		if firedAt and s < 0.999 then   -- the end: everything fades instead of shrinking apart
			for _, d in ipairs(b.vis:GetChildren()) do if d:IsA("BasePart") then d.Transparency = 1 - s end end
		end
	end
end)

---------------------------------------------------------------------------------------------- the box in your hand: where it will stand
local ghost, ghostHl = nil, nil
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.03 then return end
	acc = 0
	local ch = player.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local want = player:GetAttribute("HeldItem") == "punchbox" and hrp and hum and hum.Health > 0 and not player:GetAttribute("Spectating")
		and not player:GetAttribute("Hiding") and not player:GetAttribute("CineCam") and (workspace:GetAttribute("RoundState") == "playing" or workspace:GetAttribute("GearOn") == true)
	if not want then if ghost then ghost.Parent = nil end return end
	if not ghost then
		ghost = template:Clone(); ghostly(ghost)
		ghost.Name = "PunchBoxGhost"; ghost.Glove:Destroy(); ghost.Spring:Destroy()
		for _, d in ipairs(ghost:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 0.65; d.CastShadow = false end end
		ghostHl = Instance.new("Highlight"); ghostHl.FillTransparency = 0.8; ghostHl.DepthMode = Enum.HighlightDepthMode.Occluded; ghostHl.Parent = ghost
	end
	local list = { holder, folder, ghost }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
	rp.FilterDescendantsInstances = list
	local at, look = K.spot(hrp, rp)
	if not at then ghost.Parent = nil; return end
	local ok = true
	for _, b in pairs(boxes) do if (b.cf.Position - at).Magnitude < 3 then ok = false end end
	ghostHl.OutlineColor = ok and GOLD or RED; ghostHl.FillColor = ghostHl.OutlineColor
	ghost:PivotTo(CFrame.lookAt(at, at + look))
	ghost.Parent = holder
end)

---------------------------------------------------------------------------------------------- the Shutdown Remote
fxRE.OnClientEvent:Connect(function(kind, from, _uid, models)
	if kind ~= "shutdown" or typeof(from) ~= "Vector3" then return end
	sfx(SND.click, from, 1, 1.3)
	sfx(SND.servo, from, 0.9, 0.7)
	task.wait(0.4)
	-- a shell of light rolling out through the walls, then the room dips to grey as everything loses power
	local ball = Instance.new("Part")
	ball.Shape = Enum.PartType.Ball; ball.Size = Vector3.one * 4; ball.Position = from; ball.Anchored = true; ball.CanCollide = false; ball.CanQuery = false
	ball.CanTouch = false; ball.CastShadow = false; ball.Material = Enum.Material.ForceField; ball.Color = CYAN; ball.Transparency = -0.5; ball.Parent = holder
	TweenService:Create(ball, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.one * 170, Transparency = 1 }):Play()
	Debris:AddItem(ball, 0.8)
	local cc = Instance.new("ColorCorrectionEffect"); cc.Name = "ShutdownFlash"; cc.Parent = Lighting
	cc.Brightness, cc.Saturation, cc.TintColor = 0.12, -0.55, Color3.fromRGB(205, 240, 255)
	TweenService:Create(cc, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }):Play()
	Debris:AddItem(cc, 1.2)
	sfx(SND.whoosh, from, 1, 0.6)
	local cam = workspace.CurrentCamera
	if cam then sfx(SND.zap, cam.CFrame.Position + cam.CFrame.LookVector * 4, 0.8, 0.8) end
	for _, m in ipairs(type(models) == "table" and models or {}) do
		if typeof(m) == "Instance" and m:IsA("Model") and m.Parent then
			local head = m:FindFirstChild("Head", true)
			local at = head and head:IsA("BasePart") and head.Position or m:GetBoundingBox().Position
			sparks(at, CYAN, 26, 20); sfx(SND.zap, at, 0.9, 1.1)
		end
	end
end)

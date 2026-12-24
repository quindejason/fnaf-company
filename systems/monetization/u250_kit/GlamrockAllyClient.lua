--!nonstrict
-- GlamrockAllyClient (client, Nights). u250. Draws every player who came back as Glamrock Freddy (tag GlamrockAllyChar).
-- The character itself is Golden Freddy's rig, invisible (GoldenFreddyService): it walks, collides and is the camera's anchor.
-- Here the real Glamrock (ReplicatedStorage.FriendlyFreddy) stands over it, moved by FriendlyFreddyAnimator, so his walk, run,
-- wave and punches are the Friendly Freddy's the players know. The fist is aimed at the enemy's head as this screen draws it,
-- and the body steps in to meet it. The crew sees a gold outline and his player's name; his own screen gets a marker on the
-- nearest animatronic.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local player = Players.LocalPlayer
local Anim = require(RS:WaitForChild("FriendlyFreddyAnimator"))
local Faz = require(RS:WaitForChild("FazOS"))
local K = require(RS:WaitForChild("KnockoutItems"))
local template = RS:WaitForChild("FriendlyFreddy")
local GOLD = Color3.fromRGB(255, 200, 80)

local holder = Instance.new("Folder"); holder.Name = "GlamrockAllyLocal"; holder.Parent = workspace
local gui = Instance.new("ScreenGui")
gui.Name = "GlamrockTagsToast"   -- ("Toast": GoldenFreddyClient leaves it on while you are him)
gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 61; gui.Parent = player:WaitForChild("PlayerGui")

local function now() return workspace:GetServerTimeNow() end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function ease(t) t = math.clamp(t, 0, 1); return t * t * (3 - 2 * t) end
local function backOut(t) t = math.clamp(t, 0, 1); return 1 + 2.45 * (t - 1) ^ 3 + 1.45 * (t - 1) ^ 2 end
local function snd(parent, id, vol, speed)
	local s = Instance.new("Sound"); s.SoundId = id; s.Volume = vol; s.PlaybackSpeed = speed or 1
	s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = 10; s.RollOffMaxDistance = 90
	s.Parent = parent
	return s
end
local function burst(parent, n)
	local a = Instance.new("Attachment"); a.Position = Vector3.new(0, 5, 0); a.Parent = parent
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(GOLD, Color3.fromRGB(255, 240, 200))
	e.LightEmission = 1; e.Size = NumberSequence.new(0.8, 0); e.Lifetime = NumberRange.new(0.5, 1); e.Rate = 0
	e.Speed = NumberRange.new(8, 16); e.SpreadAngle = Vector2.new(180, 180); e.Drag = 3; e.Parent = a; e:Emit(n)
	local l = Instance.new("PointLight"); l.Color = GOLD; l.Range = 24; l.Brightness = 4; l.Shadows = false; l.Parent = a
	game:GetService("TweenService"):Create(l, TweenInfo.new(0.8), { Brightness = 0 }):Play()
	Debris:AddItem(a, 1.6)
end

-- the enemy's head, as drawn here, and the side of it that faces him
local function face(m, from)
	local parts = {}
	local h = m:FindFirstChild("Head", true)
	if h and h:IsA("BasePart") then parts[1] = h
	else for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and d:GetAttribute("Seg") == "Head" then table.insert(parts, d) end end end
	if #parts == 0 then return nil end
	local sum = Vector3.zero
	for _, p in ipairs(parts) do sum += p.Position end
	local c = sum / #parts
	local s = parts[1].Size
	local r = #parts == 1 and math.clamp(math.min(s.X, s.Y, s.Z) * 0.42, 0.35, 1.1) or 0.8
	local d = flat(c - from)
	return d.Magnitude > 0.1 and c - d.Unit * r or c
end

local function tag(text, color)
	local l = Faz.text({ AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X, Text = text,
		FontFace = Faz.F.PIX, TextSize = 10, TextColor3 = color, TextStrokeTransparency = 0.2, TextXAlignment = Enum.TextXAlignment.Center, Visible = false }, gui)
	return l
end

local vis = {}
-- your own torch follows the camera, which is behind him, and burned his back white: while you are him its lights sit in front of his chest
local torch, lent = Instance.new("Part"), {}
torch.Name = "GlamrockTorch"; torch.Size = Vector3.one * 0.2; torch.Transparency = 1; torch.Anchored = true; torch.CanCollide = false; torch.CanQuery = false; torch.CanTouch = false
local fill = torch:Clone(); fill.Name = "GlamrockFill"   -- and a soft one behind him, so his colours show
do local l = Instance.new("PointLight"); l.Range = 13; l.Brightness = 1.1; l.Color = Color3.fromRGB(255, 240, 228); l.Shadows = false; l.Parent = fill end
local function borrow(on)
	fill.Parent = on and holder or nil
	local own = workspace:FindFirstChild("LocalFlashlight")
	if on then
		if #lent > 0 or not own then return end
		torch.Parent = holder
		for _, l in ipairs(own:GetChildren()) do if l:IsA("Light") then table.insert(lent, l); l.Parent = torch end end
	else
		for _, l in ipairs(lent) do if own then l.Parent = own end end
		table.clear(lent)
	end
end
local function add(char)
	if vis[char] then return end
	local hrp = char:WaitForChild("HumanoidRootPart", 10)
	local hum = char:WaitForChild("Humanoid", 10)
	if not (hrp and hum) or vis[char] then return end
	local rig = template:Clone()
	rig.Name = "GlamrockAlly"
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false end
	end
	rig.Parent = holder
	local anim = Anim.new(rig)
	local owner = Players:GetPlayerFromCharacter(char)
	local mine = char == player.Character or (owner == player)
	local v = { char = char, hrp = hrp, hum = hum, rig = rig, anim = anim, mine = mine, scale = 1, step = Vector3.zero, yaw = nil, turn = 0,
		steps = { snd(anim.root, "rbxassetid://9118242144", 0.5), snd(anim.root, "rbxassetid://9118242144", 0.5) }, i = 1,
		swing = snd(anim.root, "rbxassetid://9120972444", 0.8, 0.8), last = "", tag = nil, hl = nil, popped = false }
	if mine then
		v.tag = tag("", Faz.C.AMBER)
	else
		v.tag = tag("FREDDY  " .. (owner and owner.DisplayName or ""), GOLD)
		local hl = Instance.new("Highlight")
		hl.Adornee = rig; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.FillColor = GOLD; hl.FillTransparency = 0.85
		hl.OutlineColor = Color3.fromRGB(255, 226, 140); hl.Parent = rig
		v.hl = hl
	end
	vis[char] = v
end
local function remove(char)
	local v = vis[char]
	if not v then return end
	vis[char] = nil
	if v.mine then borrow(false) end
	v.tag:Destroy(); v.rig:Destroy()
end
CollectionService:GetInstanceAddedSignal("GlamrockAllyChar"):Connect(function(c) task.spawn(add, c) end)
CollectionService:GetInstanceRemovedSignal("GlamrockAllyChar"):Connect(remove)
for _, c in ipairs(CollectionService:GetTagged("GlamrockAllyChar")) do task.spawn(add, c) end

-- a label over a world point; clamp = keep it on the screen's edge when the point is off it
local function place(l, cam, at, clamp)
	local p, on = cam:WorldToViewportPoint(at)
	local vs = cam.ViewportSize
	local x, y = p.X, p.Y
	if not on then
		if not clamp then l.Visible = false; return end
		if p.Z < 0 then x, y = vs.X - x, vs.Y - y end
		local dx, dy = x - vs.X / 2, y - vs.Y / 2
		local k = math.min((vs.X / 2 - 90) / math.max(math.abs(dx), 1), (vs.Y / 2 - 120) / math.max(math.abs(dy), 1))
		x, y = vs.X / 2 + dx * k, vs.Y / 2 + dy * k
	end
	l.Position = UDim2.fromOffset(math.clamp(x, 90, vs.X - 90), math.clamp(y, 110, vs.Y - 110))
	l.Visible = true
end

RunService:BindToRenderStep("GlamrockAlly", Enum.RenderPriority.Camera.Value + 4, function(dt)
	dt = math.min(dt, 0.1)
	local cam = workspace.CurrentCamera
	for char, v in pairs(vis) do
		if not char.Parent or not v.hrp.Parent then remove(char); continue end
		local state = char:GetAttribute("GF_State") or "idle"
		local t = now() - ((char:GetAttribute("GF_StateT") :: number?) or now())
		local look = v.hrp.CFrame.LookVector
		local yaw = math.atan2(-look.X, -look.Z)
		if v.yaw then
			local d = (yaw - v.yaw + math.pi) % (2 * math.pi) - math.pi
			v.turn += (d / math.max(dt, 1e-3) - v.turn) * math.min(1, dt * 8)
		end
		v.yaw = yaw
		local feet = v.hrp.Position - Vector3.new(0, v.hum.HipHeight + v.hrp.Size.Y / 2, 0)
		local speed = flat(v.hrp.AssemblyLinearVelocity).Magnitude
		local params = { speed = speed, turn = v.turn }
		local scale = 1
		if state ~= v.last then
			v.last = state
			if state == "strike" then v.swing:Play() elseif state == "windup" then v.aimed = nil end
		end
		if state == "activate" then
			scale = 0.12 + 0.88 * backOut((t - 0.25) / 0.9)
			if t > 1.1 then
				if not v.popped then v.popped = true; burst(v.anim.root, 40); local s = snd(v.anim.root, "rbxassetid://130845581077634", 1); s:Play() end
				params.action, params.actionT = "power", t - 1.1
			end
		elseif state == "windup" then
			params.action, params.actionT, params.style = "windup", t * 0.42 / K.PUNCH.WIND, char:GetAttribute("GF_Style")
		elseif state == "strike" then
			params.action, params.actionT, params.style = "strike", t, char:GetAttribute("GF_Style")
		elseif state == "wave" then
			params.action, params.actionT = "wave", t
		elseif not v.mine then
			local cp = cam.CFrame.Position
			if (cp - feet).Magnitude < 30 then params.look = cp end
		end
		-- aim: at the head this screen draws; the body steps in so the glove always lands
		local want = Vector3.zero
		local tv = char:FindFirstChild("GF_Target")
		local enemy = tv and tv.Value
		if enemy and enemy.Parent and (state == "windup" or state == "strike") then
			-- once it is hit its head flies off with the fall, so he keeps aiming at where it was
			if not (state == "strike" and t > K.PUNCH.HIT_DELAY and v.aimed) then v.aimed = face(enemy, feet) end
			local at = v.aimed
			if at then
				params.target = at
				local d = flat(at - feet)
				if d.Magnitude > 3.6 then
					local k = state == "windup" and 0.35 * ease(t / K.PUNCH.WIND) or (1 - ease((t - 0.42) / 0.36))
					want = d.Unit * math.min(d.Magnitude - 3.6, 9) * k
				end
				if d.Magnitude > 0.5 then yaw = math.atan2(-d.X, -d.Z) end
			end
		elseif state == "strike" then
			params.target = feet + Vector3.new(0, 7.6, 0) + CFrame.Angles(0, yaw, 0).LookVector * 6
		end
		v.step += (want - v.step) * math.min(1, dt * (state == "strike" and 26 or 12))
		if math.abs(scale - v.scale) > 1e-3 then v.scale = scale; v.rig:ScaleTo(v.anim.fullScale * math.max(scale, 0.05)) end
		v.rig:PivotTo(CFrame.new(feet + v.step) * CFrame.Angles(0, yaw, 0))
		if v.mine then borrow(true); torch.CFrame = CFrame.new(feet + v.step + Vector3.new(0, 7, 0) + cam.CFrame.LookVector * 3.2) * cam.CFrame.Rotation; fill.CFrame = CFrame.new(feet + v.step + Vector3.new(0, 9, 0) - cam.CFrame.LookVector * 6) end
		v.anim:update(dt, params)
		if v.anim.stepped then
			local s = v.steps[v.i]; v.i = v.i % 2 + 1
			s.PlaybackSpeed = 1.05 + math.random() * 0.12; s.Volume = (speed > 12 and 0.65 or 0.45) * (v.mine and 0.6 or 1); s:Play()
		end
		-- labels
		if v.mine then
			local np, nn = char:GetAttribute("GF_NearPos"), char:GetAttribute("GF_NearName")
			if typeof(np) == "Vector3" and nn and state ~= "activate" and char:GetAttribute("GF_CanPunch") ~= true then
				v.tag.Text = string.format("%s  %dm", string.upper(nn), math.floor((np - v.hrp.Position).Magnitude * 0.28))
				place(v.tag, cam, np + Vector3.new(0, 2, 0), true)
			else v.tag.Visible = false end
		elseif player:GetAttribute("CineCam") or player:GetAttribute("HideHeld") or player:GetAttribute("GoldenFreddy") then
			v.tag.Visible = false; v.hl.Enabled = false
		else
			v.hl.Enabled = true
			place(v.tag, cam, feet + Vector3.new(0, 11.4, 0), false)
		end
	end
end)

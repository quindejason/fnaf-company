--!nonstrict
-- GlamrockPlayerClient (client, Nights). u263 (built on u250's GlamrockAllyClient). Draws every player who came back as Glamrock Freddy
-- (tag GlamrockAllyChar). The character itself is Golden Freddy's rig, invisible (GoldenFreddyService): it walks and collides. The item's
-- own Glamrock (ReplicatedStorage.FriendlyFreddy + FriendlyFreddyAnimator) stands over it, so his walk, wave and punch are the item's.
-- The crew sees a gold outline and the player's name. The player sees it from inside: GoldenFreddyClient puts the camera at his eyes,
-- and here his head is tucked behind it and his gloves are held up where the camera sees them (firstPersonArms). A label points at the nearest animatronic.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local player = Players.LocalPlayer
local Anim = require(RS:WaitForChild("FriendlyFreddyAnimator"))
local Faz = require(RS:WaitForChild("FazOS"))
local K = require(RS:WaitForChild("GlamrockReviveConfig"))
local template = RS:WaitForChild("FriendlyFreddy")
local GOLD = Color3.fromRGB(255, 200, 80)
local HEAD_BACK = CFrame.new(0, -0.6, 2.6)      -- own screen: the head goes behind the camera
local BODY_BACK = 0.55                          -- own screen: the body stands this far behind the eyes

local holder = Instance.new("Folder"); holder.Name = "GlamrockPlayers"; holder.Parent = workspace
local gui = Instance.new("ScreenGui")
gui.Name = "GlamrockTagsToast"   -- ("Toast": GoldenFreddyClient leaves it on while you are him)
gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 58; gui.Parent = player:WaitForChild("PlayerGui")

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
	Debris:AddItem(a, 1.6)
end
-- the enemy's head, as drawn on this screen, and the side of it that faces him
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
local function tag(text, color, size)
	return Faz.text({ AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, Text = text,
		FontFace = Faz.F.PIX, TextSize = size or 10, TextColor3 = color, TextStrokeTransparency = 0.2, TextXAlignment = Enum.TextXAlignment.Center, Visible = false }, gui)
end

-- his own screen: both gloves, in the camera's space (x right, y up, z back). at = seconds since the state began
local V = Vector3.new
local WIND = { jab = V(1.5, -0.75, -0.9), hammer = V(0.95, 0.95, -1.5), uppercut = V(1.05, -1.75, -1.2) }
local LAND = { jab = V(0.12, -0.12, -3.1), hammer = V(0.15, -0.55, -3), uppercut = V(0.15, 0.35, -2.9) }
local REST_R, REST_L = V(1.2, -1.22, -2.05), V(-1.2, -1.22, -2.05)
local function firstPersonArms(v, cam, state, at, style, speed, dt, cheer)
	local land = LAND[style] or LAND.jab
	if v.aimed then   -- at the head it hits, as far as the arm goes
		local d = cam.CFrame:PointToObjectSpace(v.aimed)
		if d.Z < -0.5 then land = V(math.clamp(d.X / -d.Z, -0.7, 0.7), math.clamp(d.Y / -d.Z, -0.45, 0.4), -1).Unit * 3.1 end
	end
	v.walk = (v.walk or 0) + dt * speed * 0.62
	local k = math.clamp(speed / 14, 0, 1)
	local breathe = math.sin(os.clock() * 1.7) * 0.03
	local R = REST_R + V(math.sin(v.walk) * 0.06 * k, breathe + math.abs(math.cos(v.walk)) * 0.12 * k, math.sin(v.walk) * 0.3 * k)
	local L = REST_L + V(math.sin(v.walk) * 0.06 * k, breathe + math.abs(math.sin(v.walk)) * 0.12 * k, -math.sin(v.walk) * 0.3 * k)
	local fast = 9
	if state == "activate" then
		local u = ease((at - 1.4) / 0.9)   -- they come up as he powers on
		R += V(0, -1.4 * (1 - u), 0.6 * (1 - u)); L += V(0, -1.4 * (1 - u), 0.6 * (1 - u))
	elseif state == "wave" then
		local u = ease(at / 0.3) * (1 - ease((at - 1.9) / 0.35))
		R = R:Lerp(V(1.05 + 0.42 * math.sin(at * 9), 0.3, -2.25), u); fast = 22
	elseif state == "windup" then
		local u = ease(at / (K.PUNCH.WIND * 0.8))
		R = R:Lerp(WIND[style] or WIND.jab, u); L = L:Lerp(V(-0.75, -0.8, -2.1), u); fast = 20
	elseif state == "strike" then
		local u = math.clamp(at / 0.15, 0, 1); u *= u
		local back = ease((at - 0.36) / 0.45)
		R = (WIND[style] or WIND.jab):Lerp(land, u):Lerp(R, back)
		L = V(-0.75, -0.8, -2.1):Lerp(V(-1.1, -1.1, -1.7), u):Lerp(L, back); fast = 60
	elseif cheer < 1.1 then
		local u = ease(cheer / 0.2) * (1 - ease((cheer - 0.75) / 0.3))
		local pump = math.abs(math.sin(cheer * 9)) * 0.3
		R = R:Lerp(V(0.95, -0.1 + pump, -2.2), u); L = L:Lerp(V(-0.95, -0.1 + pump, -2.2), u); fast = 18
	end
	local a = 1 - math.exp(-fast * dt)
	v.armR = (v.armR or R):Lerp(R, a); v.armL = (v.armL or L):Lerp(L, a)
	local cf = cam.CFrame
	v.anim:armIK("R", cf * v.armR, cf.RightVector * 0.7 - cf.UpVector, 1)
	v.anim:armIK("L", cf * v.armL, -cf.RightVector * 0.7 - cf.UpVector, 1)
	if state ~= "windup" and state ~= "strike" then
		local open = state == "wave" and 0.05 or cheer < 1 and 0.9 or 0.45
		v.anim:curl("R", open); v.anim:curl("L", state == "wave" and 0.45 or open)
	end
end

-- own character: the animatronics walk through a player, and one stood inside the camera hides everything. He is as big as they are, so
-- they shoulder him aside instead (never through a wall)
local ray = RaycastParams.new(); ray.FilterType = Enum.RaycastFilterType.Exclude; ray.RespectCanCollide = true
local ROOM = 5.5
local function keepRoom(v, dt)
	local p = v.hrp.Position
	for _, m in ipairs(workspace:GetChildren()) do
		local x, z = m:GetAttribute("RootX"), m:GetAttribute("RootZ")
		if not (type(x) == "number" and type(z) == "number") or m == v.char or m:GetAttribute("Active") == false then continue end
		if ((m:GetAttribute("KnockedUntil") :: number?) or 0) > now() or math.abs((m:GetAttribute("RootY") or 0) - (p.Y - 4)) > 8 then continue end
		local d = V(p.X - x, 0, p.Z - z)
		if d.Magnitude < ROOM and d.Magnitude > 0.05 then
			local step = d.Unit * math.min((ROOM - d.Magnitude) * 8, 12) * dt
			ray.FilterDescendantsInstances = { v.char, holder, m }
			if not workspace:Raycast(p, d.Unit * (step.Magnitude + 2), ray) then v.hrp.CFrame += step end
		end
	end
end

local vis = {}
local function add(char)
	if vis[char] then return end
	local hrp = char:WaitForChild("HumanoidRootPart", 10)
	local hum = char:WaitForChild("Humanoid", 10)
	if not (hrp and hum) or vis[char] then return end
	local owner = Players:GetPlayerByUserId(char:GetAttribute("GF_UserId") or 0)
	local mine = owner == player
	local rig = template:Clone()
	rig.Name = "GlamrockPlayer"
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
			if mine then d.CastShadow = false; if d.Name:find("EmissiveEye") then d.Transparency = 1 end end
		end
	end
	rig.Parent = holder
	local anim = Anim.new(rig)
	local v = { char = char, hrp = hrp, hum = hum, rig = rig, anim = anim, mine = mine, scale = 1, step = Vector3.zero, turn = 0, i = 1,
		steps = { snd(anim.root, "rbxassetid://9118242144", 0.5), snd(anim.root, "rbxassetid://9118242144", 0.5) },
		swing = snd(anim.root, "rbxassetid://9120972444", 0.8, 0.8), last = "", popped = false, cheerAt = -10 }
	if mine then
		v.tag = tag("", Faz.C.AMBER, 13)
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

RunService:BindToRenderStep("GlamrockPlayers", Enum.RenderPriority.Camera.Value + 4, function(dt)
	dt = math.min(dt, 0.1)
	local cam = workspace.CurrentCamera
	local iHunt = player:GetAttribute("GoldenFreddy") and player:GetAttribute("GF_Kind") ~= "glamrock"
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
			if v.last == "strike" and char:GetAttribute("GF_Hit") then v.cheerAt = os.clock() end
			v.last = state
			if state == "strike" then v.swing:Play() elseif state == "windup" then v.aimed = nil end
		end
		if state == "activate" then
			if not v.mine then
				scale = 0.12 + 0.88 * backOut((t - 0.25) / 0.9)
				if t > 1.1 then params.action, params.actionT = "power", t - 1.1 end
			end
			if t > 1.1 and not v.popped then
				v.popped = true; burst(v.anim.root, 40)
				snd(v.anim.root, "rbxassetid://130845581077634", 1):Play()
			end
		elseif state == "windup" then
			params.action, params.actionT, params.style = "windup", t * 0.42 / K.PUNCH.WIND, char:GetAttribute("GF_Style")
		elseif state == "strike" then
			params.action, params.actionT, params.style = "strike", t, char:GetAttribute("GF_Style")
		elseif state == "wave" then
			params.action, params.actionT = "wave", t
		elseif not v.mine then
			local c = os.clock() - v.cheerAt
			if c < 1.2 then params.action, params.actionT = "cheer", c end   -- the item cheers after a knockout too
			local cp = cam.CFrame.Position
			if (cp - feet).Magnitude < 30 then params.look = cp end
		end
		-- aim: at the head this screen draws; the body steps in so the glove always lands
		local want = Vector3.zero
		local tv = char:FindFirstChild("GF_Target")
		local enemy = tv and tv.Value
		if enemy and enemy.Parent and (state == "windup" or state == "strike") then
			-- once it is hit its head goes down with the fall, so he keeps aiming at where it was
			if not (state == "strike" and t > K.PUNCH.HIT_DELAY and v.aimed) then v.aimed = face(enemy, feet) end
			local at = v.aimed
			if at then
				params.target = at
				local d = flat(at - feet)
				if d.Magnitude > 3.6 then
					local k = state == "windup" and 0.35 * ease(t / K.PUNCH.WIND) or (1 - ease((t - 0.42) / 0.36))
					want = d.Unit * math.min(d.Magnitude - 3.6, 9) * k
				end
				if d.Magnitude > 0.5 and not v.mine then yaw = math.atan2(-d.X, -d.Z) end
			end
		elseif state == "strike" then
			params.target = feet + Vector3.new(0, 7.6, 0) + CFrame.Angles(0, yaw, 0).LookVector * 6
		end
		v.step += (want - v.step) * math.min(1, dt * (state == "strike" and 26 or 12))
		if math.abs(scale - v.scale) > 1e-3 then v.scale = scale; v.rig:ScaleTo(v.anim.fullScale * math.max(scale, 0.05)) end
		local base = CFrame.new(feet) * CFrame.Angles(0, yaw, 0)
		if v.mine then
			if state ~= "activate" then keepRoom(v, dt) end
			-- his own screen: the body stays under the eyes (the punch reaches out from there)
			v.rig:PivotTo(base * CFrame.new(0, 0, BODY_BACK))
			params.target = nil; params.action = (state == "windup" or state == "strike") and params.action or nil
		else
			v.rig:PivotTo(base + v.step)
		end
		v.anim:update(dt, params)
		if v.mine then
			local head = v.anim.b.Head_jnt
			if head then v.anim:set("Head_jnt", CFrame.identity, HEAD_BACK.Position) end
			firstPersonArms(v, cam, state, t, char:GetAttribute("GF_Style"), speed, dt, os.clock() - v.cheerAt)
		end
		if v.anim.stepped then
			local s = v.steps[v.i]; v.i = v.i % 2 + 1
			s.PlaybackSpeed = 1.05 + math.random() * 0.12; s.Volume = (speed > 12 and 0.65 or 0.45) * (v.mine and 0.5 or 1); s:Play()
		end
		-- labels
		if v.mine then
			local np, nn = char:GetAttribute("GF_NearPos"), char:GetAttribute("GF_NearName")
			if typeof(np) == "Vector3" and nn and state ~= "activate" and char:GetAttribute("GF_CanPunch") ~= true then
				v.tag.Text = string.format("%s  %dm", string.upper(nn), math.floor((np - v.hrp.Position).Magnitude * 0.28))
				place(v.tag, cam, np + Vector3.new(0, 2, 0), true)
			else v.tag.Visible = false end
		elseif iHunt or player:GetAttribute("CineCam") or player:GetAttribute("HideHeld") then
			v.tag.Visible = false; v.hl.Enabled = false
		else
			v.hl.Enabled = true
			place(v.tag, cam, feet + Vector3.new(0, 11.4, 0), false)
		end
	end
end)

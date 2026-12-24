-- EndlessGlamrock (client, ENDLESS). u250. Draws everybody who came back as Glamrock Freddy (tag GlamrockAllyChar, ServerScriptService.Endless.Golden).
-- The character is an invisible body that walks and collides. Here the real Freddy (ReplicatedStorage.FriendlyFreddy, FriendlyFreddyAnimator, the ones
-- from the Nights) stands over it, a little smaller so he fits the rooms. His own screen gets a sign on the nearest animatronic.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Anim = require(RS:WaitForChild("FriendlyFreddyAnimator"))
local Snd = require(RS:WaitForChild("EndlessSound"))
local K = require(RS:WaitForChild("KnockoutItems"))
local C = require(RS:WaitForChild("EndlessConfig")).GOLDEN
local src = RS:WaitForChild("FriendlyFreddy")
while not _G.EndlessUi do task.wait() end
local ui = _G.EndlessUi
local new, label = ui.new, ui.label
local me = Players.LocalPlayer
local V, V2, RGB = Vector3.new, Vector2.new, Color3.fromRGB
local ORANGE, RED = RGB(255, 170, 100), RGB(232, 84, 62)
local SIZE = C.HEIGHT / 10.17       -- he is 10.17 studs tall
local holder = new("Folder", workspace, { Name = "GlamrockLocal" })
local gui = new("ScreenGui", me:WaitForChild("PlayerGui"), { Name = "EndlessGlamrock", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 5, ScreenInsets = Enum.ScreenInsets.None })
local function flat(v) return V(v.X, 0, v.Z) end
local function ease(t) t = math.clamp(t, 0, 1); return t * t * (3 - 2 * t) end

local vis = {}
local function remove(c)
	local v = vis[c]
	if not v then return end
	vis[c] = nil
	v.tag:Destroy(); v.rig:Destroy()
end
local function add(c)
	if vis[c] then return end
	local root = c:WaitForChild("HumanoidRootPart", 10)
	if not root or not c.Parent or vis[c] then return end
	local rig = src:Clone()
	rig.Name = "Glamrock"
	for _, d in rig:GetDescendants() do if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false end end
	rig.Parent = holder
	local anim = Anim.new(rig)       -- measures him at his full size
	rig:ScaleTo(rig:GetScale() * SIZE)
	local owner = Players:GetPlayerByUserId(c:GetAttribute("Owner") or 0)
	local mine = owner == me
	local v = { char = c, root = root, rig = rig, anim = anim, mine = mine, step = Vector3.zero, turn = 0, last = "" }
	v.tag = label(gui, { AnchorPoint = V2(0.5, 1), Size = UDim2.fromOffset(300, 24), TextSize = 19, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4,
		TextColor3 = mine and RED or ORANGE, Text = mine and "" or "Freddy  (" .. (owner and owner.DisplayName or "?") .. ")", Visible = false })
	if not mine then new("Highlight", rig, { Adornee = rig, DepthMode = Enum.HighlightDepthMode.Occluded, FillTransparency = 1, OutlineColor = ORANGE, OutlineTransparency = 0.25 }) end
	vis[c] = v
end
CollectionService:GetInstanceAddedSignal("GlamrockAllyChar"):Connect(function(c) task.spawn(add, c) end)
CollectionService:GetInstanceRemovedSignal("GlamrockAllyChar"):Connect(remove)
for _, c in CollectionService:GetTagged("GlamrockAllyChar") do task.spawn(add, c) end

local function head(m, from)       -- the side of its head that faces him
	local h = m:FindFirstChild("Head")
	if not h then return nil end
	local d = flat(h.Position - from)
	return d.Magnitude > 0.1 and h.Position - d.Unit * math.clamp(math.min(h.Size.X, h.Size.Y, h.Size.Z) * 0.42, 0.3, 1.1) or h.Position
end
local function place(l, cam, at, edge)       -- edge = stays on the screen when the point isn't
	local p, on = cam:WorldToViewportPoint(at)
	local s, x, y = cam.ViewportSize, p.X, p.Y
	if not on then
		if not edge then l.Visible = false; return end
		if p.Z < 0 then x, y = s.X - x, s.Y - y end
		local dx, dy = x - s.X / 2, y - s.Y / 2
		local k = math.min((s.X / 2 - 90) / math.max(math.abs(dx), 1), (s.Y / 2 - 110) / math.max(math.abs(dy), 1))
		x, y = s.X / 2 + dx * k, s.Y / 2 + dy * k
	end
	l.Position, l.Visible = UDim2.fromOffset(math.clamp(x, 90, s.X - 90), math.clamp(y, 100, s.Y - 60)), true
end
RunService:BindToRenderStep("EndlessGlamrock", Enum.RenderPriority.Camera.Value + 4, function(dt)
	dt = math.min(dt, 0.1)
	local cam = workspace.CurrentCamera
	for c, v in vis do
		if not c.Parent or not v.root.Parent then remove(c); continue end
		local st = c:GetAttribute("GF_State") or "idle"
		local t = workspace:GetServerTimeNow() - (c:GetAttribute("GF_StateT") or 0)
		local l = v.root.CFrame.LookVector
		local yaw = math.atan2(-l.X, -l.Z)
		if v.yaw then v.turn += (((yaw - v.yaw + math.pi) % (2 * math.pi) - math.pi) / math.max(dt, 1e-3) - v.turn) * math.min(1, dt * 8) end
		v.yaw = yaw
		local feet = v.root.Position - V(0, 3.5, 0)
		local speed = flat(v.root.AssemblyLinearVelocity).Magnitude
		local o = { speed = speed, turn = v.turn }
		if st ~= v.last then
			v.last = st
			if st == "strike" then Snd.at("gust", v.root, { vol = 0.6, range = 60, speed = 2 }) elseif st == "windup" then v.aim = nil; Snd.at("servo", v.root, { vol = 0.6, range = 60, speed = 1.3 }) end
		end
		if st == "windup" then o.action, o.actionT, o.style = "windup", t * 0.42 / K.PUNCH.WIND, c:GetAttribute("GF_Style")
		elseif st == "strike" then o.action, o.actionT, o.style = "strike", t, c:GetAttribute("GF_Style")
		elseif st == "wave" then o.action, o.actionT = "wave", t
		elseif not v.mine and (cam.CFrame.Position - feet).Magnitude < 30 then o.look = cam.CFrame.Position end
		-- the fist goes to the head this screen draws, and the body steps in so that it lands
		local want = Vector3.zero
		local tv = c:FindFirstChild("GF_Target")
		local foe = tv and tv.Value
		if st == "windup" or st == "strike" then
			if foe and foe.Parent then
				if not (st == "strike" and t > K.PUNCH.HIT_DELAY and v.aim) then v.aim = head(foe, feet) end       -- once it is hit it falls: he keeps to where it was
				if v.aim then
					o.target = v.aim
					local d = flat(v.aim - feet)
					if d.Magnitude > 3.2 then want = d.Unit * math.min(d.Magnitude - 3.2, 9) * (st == "windup" and 0.35 * ease(t / K.PUNCH.WIND) or 1 - ease((t - 0.42) / 0.36)) end
					if d.Magnitude > 0.5 then yaw = math.atan2(-d.X, -d.Z) end
				end
			elseif st == "strike" then o.target = feet + V(0, 6.4, 0) + CFrame.Angles(0, yaw, 0).LookVector * 5 end
		end
		v.step += (want - v.step) * math.min(1, dt * (st == "strike" and 26 or 12))
		v.rig:PivotTo(CFrame.new(feet + v.step) * CFrame.Angles(0, yaw, 0))
		v.anim:update(dt, o)
		if v.anim.stepped then Snd.at("stomp", feet, { vol = v.mine and 0.35 or 0.7, range = 55, speed = 1 }) end
		-- too close to the camera (a corner behind him): don't look out of the inside of his head
		for _, p in v.rig:GetChildren() do if p:IsA("MeshPart") then p.LocalTransparencyModifier = v.mine and (cam.CFrame.Position - v.root.Position).Magnitude < 5.2 and 0.75 or 0 end end
		if v.mine then
			local at, name = c:GetAttribute("GF_NearPos"), c:GetAttribute("GF_NearName")
			if at and name and not c:GetAttribute("GF_CanPunch") then
				v.tag.Text = name .. "  " .. math.floor((at - v.root.Position).Magnitude / 3 + 0.5) .. " m"
				place(v.tag, cam, at + V(0, 2.5, 0), true)
			else v.tag.Visible = false end
		elseif me:GetAttribute("EndlessQuiet") or me:GetAttribute("Role") == "golden" or (cam.CFrame.Position - feet).Magnitude < 16 then v.tag.Visible = false
		else place(v.tag, cam, feet + V(0, C.HEIGHT + 0.8, 0), false) end
	end
end)

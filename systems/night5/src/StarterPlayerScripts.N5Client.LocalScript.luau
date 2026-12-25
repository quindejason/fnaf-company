-- N5Client: poses the animatronics every frame (Night 4's gait on the Night 5 rigs), plays the Blender-keyed moving parts, flashlight, HUD. The jumpscare itself is FreddyJumpscare, the other nights' script.
local Players, RS, Run, UIS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService")
local me = Players.LocalPlayer; local W = workspace
local Clips = require(RS:WaitForChild("N5Clips")); local Gait = require(RS:WaitForChild("N4Gait")); local Style = require(RS:WaitForChild("SpringtrapStyle")); local Faz = require(RS:WaitForChild("FazOS"))
local remote = RS:WaitForChild("N5"); local map = W:WaitForChild("Map"); local lift = map:WaitForChild("Lift")
local V, C, A, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local ORDER = { "Torso", "Head", "Jaw", "UpperArmL", "LowerArmL", "HandL", "UpperArmR", "LowerArmR", "HandR", "ThighL", "ShinL", "FootL", "ThighR", "ShinR", "FootR" }
local function damp(c, t, r, dt) return c + (t - c) * (1 - math.exp(-r * dt)) end
local function att(k, d) local v = W:GetAttribute(k); if v == nil then return d end; return v end
-- one audio file holds every sound (tools/sheet_audio.py); N5Clips.snd has where each one sits in it. { volume, speed, loop }
local SND = { load = { .8, 1.15, r = "steal" }, door = { .8, 1 }, lever = { .7, 1.3, r = "crank" }, tick = { .35, 2.2, r = "crank" }, screech = { 1, 1, r = "showtime" }, found = { .7, .7, r = "burn" }, reset = { .5, 1.5, r = "alarm" }, steal = { .9, 1 }, warn = { .8, 1, r = "alarm" },
	slam = { 1, 1 }, scoop = { 1, 1 }, crank = { .8, 1 }, burn = { .8, 1 }, scare = { 1.2, 1 }, ding = { 1, 1 }, ambience = { .35, 1 }, ride = { .5, 1 }, climb = { 1, 1 }, musicbox = { .8, 1 } }
local function sound(k, parent, loop) local d, r = SND[k], Clips.snd.regions[SND[k].r or k]; local s = Instance.new("Sound"); s.Name = k; s.SoundId, s.Volume, s.PlaybackSpeed = "rbxassetid://" .. Clips.snd.id, d[1], d[2]
	s.PlaybackRegionsEnabled = true; s.PlaybackRegion = NumberRange.new(r[1], r[2]); if loop then s.Looped = true; s.LoopRegion = s.PlaybackRegion end; s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMaxDistance = 140; s.RollOffMinDistance = 12; s.Parent = parent; return s end
local function spot3(pos) local h = Instance.new("Part"); h.Name = "Snd"; h.Anchored, h.CanCollide, h.CanQuery, h.CanTouch, h.Transparency, h.Size, h.Position = true, false, false, false, 1, V(.2, .2, .2), pos; h.Parent = W; return h end
local function sfx(k, pos) if not SND[k] then return end; local host = pos and spot3(pos); local s = sound(k, host or game:GetService("SoundService")); s:Play(); game:GetService("Debris"):AddItem(host or s, 5) end
-- loops: volume glides to its target, so nothing cuts in or out hard
local loops = {}; local function loop(k, pos, far) local host = pos and spot3(pos) or game:GetService("SoundService"); local s = sound(k, host, true); if far then s.RollOffMaxDistance = far end; s.Volume = 0; s:Play(); loops[k] = { s = s, h = pos and host, v = SND[k][1], k = 0 }; return loops[k] end
loop("ambience"); loop("ride"); loop("climb", V(0, -190, 0), 90); loop("musicbox", V(0, 5, 70), 95)

-- bodies -----------------------------------------------------------------------------------------------------------------
local function bottom(p) local cf, s = p.CFrame, p.Size; return cf.Position.Y - (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2 end
local bodies, scaring = {}, false                                          -- scaring: FreddyJumpscare has the camera (it sets LocalScare on whoever caught you)
local wallY, wallSpd = nil, 0                                            -- whoever is running up the shaft wall while you leave
local function body(m)
	local parts, mot = { Pelvis = m:WaitForChild("Pelvis") }, {}; for _, n in ORDER do parts[n] = m:WaitForChild(n); mot[n] = parts[n]:WaitForChild(n) end
	local pel = parts.Pelvis; local base = pel.CFrame; local rot0 = base.Rotation
	local function seg(a, b) return ((a.Part0.CFrame * a.C0).Position - (b.Part0.CFrame * b.C0).Position).Magnitude end
	local th, sh = seg(mot.ThighL, mot.ShinL), seg(mot.ShinL, mot.FootL); local gait, style = Gait.new(th + sh, th, sh), Style.new(th + sh)
	local x, y, z, h, spd, yaw, pit, lift_, shown, jawK = 0, 0, 0, 0, 0, 0, 0, 0, true, 0
	return function(dt)
		local s = m:GetAttribute("LocalScare") == true; local on = m:GetAttribute("Active") == true or s
		if on ~= shown then shown = on; for _, p in parts do p.LocalTransparencyModifier = on and 0 or 1; if not on then p.CFrame += V(0, -900, 0) end end end
		if not on then return end
		local tx, ty, tz, th_ = m:GetAttribute("RootX") or 0, m:GetAttribute("RootY") or 0, m:GetAttribute("RootZ") or 0, m:GetAttribute("Heading") or 0
		local vx, vz = m:GetAttribute("VelX") or 0, m:GetAttribute("VelZ") or 0; local x0, z0 = x, z
		if (tx - x) ^ 2 + (tz - z) ^ 2 > 150 or math.abs(ty - y) > 12 then x, y, z, h, x0, z0 = tx, ty, tz, th_, tx, tz else
			x += vx * dt; z += vz * dt; x = damp(x, tx, 10, dt); z = damp(z, tz, 10, dt); y = damp(y, ty, 10, dt); h += ((th_ - h + math.pi) % (2 * math.pi) - math.pi) * (1 - math.exp(-9 * dt)) end
		spd = damp(spd, math.sqrt(vx * vx + vz * vz), 10, dt); local st = m:GetAttribute("State"); local mv = m:GetAttribute("Moving") or 0
		local wall = att("Phase", "") == "climb" and att("Chaser", "") == m.Name and st ~= "catch"; local frame, dist = C(x, y, z) * A(0, h, 0), math.min(math.sqrt((x - x0) ^ 2 + (z - z0) ^ 2), 3)
		if wall then -- the same run, feet on the shaft wall and face up at you
			local want = att("ClimbY", -200); local y0 = wallY or want; wallY = math.abs(want - y0) > 20 and want or damp(y0, want, 12, dt); wallSpd = damp(wallSpd, st == "stunned" and 0 or math.abs(wallY - y0) / math.max(dt, .001), 8, dt); spd = wallSpd; mv = st == "stunned" and 0 or 1.8; dist = st == "stunned" and 0 or math.min(math.abs(wallY - y0), 3)
			frame = CFrame.fromMatrix(V(-9.9, wallY - 4.5, 1.2), V(0, 0, -1), V(1, 0, 0)) end
		if st == "catch" then mv, spd = 0, 0 end
		local pose, root = gait:update(dt, 0, { moving = mv, frozen = 0, speed = spd, state = st, dist = dist })
		root = style:apply(dt, pose, root, { moving = mv, frozen = 0, state = st, phase = gait.phase, scare = s })
		pel.CFrame = frame * C(base.Position * V(0, 1, 0) + root.Position) * root.Rotation * rot0
		local cam = W.CurrentCamera.CFrame.Position; local look = s or wall or m:GetAttribute("LookUid") == me.UserId; jawK = damp(jawK, (st == "catch" or st == "stunned") and 1 or 0, 14, dt)
		for _, n in ORDER do local j = mot[n]; local T = pose[n]
			if n == "Head" then local J = j.Part0.CFrame * j.C0; local d = J:PointToObjectSpace(cam); local ay = look and math.clamp(math.atan2(-d.X, -d.Z), -1.3, 1.3) or 0; local ap = look and math.clamp(math.atan2(d.Y - 1, math.sqrt(d.X ^ 2 + d.Z ^ 2)), -.6, .6) or 0
				yaw, pit = damp(yaw, ay, 7, dt), damp(pit, ap, 7, dt); T = T:Lerp(A(0, yaw, 0) * A(pit, 0, rad(3)), look and .95 or 0)
				if jawK > .01 then local c = os.clock(); T *= A(rad(5 * math.sin(c * 47)), rad(16 * math.sin(c * 31)), rad(9 * math.sin(c * 39))):Lerp(C(), 1 - jawK) end   -- FreddyView's thrash and jaw snap
			elseif n == "Jaw" and jawK > .01 then T = T:Lerp(A(rad(-20 - 14 * math.abs(math.sin(os.clock() * 38))), 0, 0), jawK) end
			parts[n].CFrame = j.Part0.CFrame * j.C0 * T * j.C1:Inverse()
		end
		if wall then lift_ = 0 else local need = y - math.min(bottom(parts.FootL), bottom(parts.FootR)); lift_ = damp(lift_, need, 18, dt); if math.abs(lift_) > .001 then local u = V(0, lift_, 0); for _, p in parts do p.CFrame += u end end end
	end
end
task.spawn(function() for _, n in { "Ballora", "Foxy", "Baby", "Freddy" } do table.insert(bodies, body(W:WaitForChild("Animatronics"):WaitForChild(n))) end end)

-- the grate loses bars every time something comes through it
local slats = {}; for _, p in lift:GetChildren() do if p.Name == "Grate" then table.insert(slats, p) end end; table.sort(slats, function(a, b) return a.Position.X < b.Position.X end); local lastHits = -1
local function grate() local h = scaring and att("Phase", "") == "climb" and 9 or att("Hits", 0); if h ~= lastHits then lastHits = h; for i, p in slats do p.LocalTransparencyModifier = (i * 3) % 11 < h * 2.4 and 1 or 0 end end end

-- moving parts keyed in Blender ------------------------------------------------------------------------------------------
local function sample(c, t) local i = math.clamp(t * Clips.fps + 1, 1, #c); local a = math.floor(i); return c[a] + ((c[a + 1] or c[a]) - c[a]) * (i - a) end
local function rest(m) local r = {}; for _, p in m:GetDescendants() do if p:IsA("BasePart") then r[p] = p.CFrame end end; return r end
local vaults, boards = {}, {}
for i = 1, 3 do local L = map:WaitForChild("L" .. i); local vd = L:WaitForChild("VaultDoor"); local v = { m = vd, r = rest(vd), piv = vd:GetPivot(), k = 0 }; table.insert(vaults, v)
	local sb = L:WaitForChild("Switchboard"); table.insert(boards, { m = sb, r = rest(sb), piv = sb:GetPivot(), a = { -38, -38, -38 } }) end
local scoop = map:WaitForChild("L3"):WaitForChild("ScoopRoom"); local sr, sp = rest(scoop), scoop:GetPivot()
local CH = { "Arm0", "Arm1", "Arm2", "Scoop" }
local wheel, wheelRest, wheelA = lift:WaitForChild("Crank"):WaitForChild("Wheel"), nil, 0
local belts = {}; for i = 1, 3 do for _, d in map["L" .. i]:GetChildren() do if d.Name == "BeltMark" then local b = nil; for _, q in map["L" .. i]:GetChildren() do if q.Name == "Belt" and math.abs(q.Position.Z - d.Position.Z) < 1 then b = q end end; table.insert(belts, { p = d, b = b, x = d.Position.X, l = i }) end end end
local run_ = 0
local function props(dt)
	local lv = att("Level", 1); local on = { att("P_Lights", false), att("P_Doors", false), att("P_Belts", false) }
	for i, v in vaults do local want = v.m:GetAttribute("Open") and 1 or 0; v.k = math.clamp(v.k + (want > v.k and 1 or -1) * dt / .73, 0, 1); local o = sample(Clips.clips.bulkhead.open, v.k * 22 / 30)
		for n, s in { LeafL = -1, LeafR = 1 } do for p, cf in v.r do if p.Name == n then p.CFrame = v.piv * C(s * 4.7 * o, 0, 0) * v.piv:Inverse() * cf end end end end
	local b = boards[lv]; if b then for i = 1, 3 do b.a[i] = damp(b.a[i], on[i] and 38 or -38, 14, dt); local pv = b.piv * C(1.7 - 1.7 * (i - 1), 3.6, -1.1); for p, cf in b.r do if p.Name == "Lever" .. i then p.CFrame = pv * A(rad(b.a[i]), 0, 0) * pv:Inverse() * cf elseif p.Name == "Lamp" .. i then p.Material = on[i] and Enum.Material.Neon or Enum.Material.SmoothPlastic end end end end
	if on[3] then run_ += dt * 13 end; for _, q in belts do if q.l == lv and q.b then local len = q.b.Size.X; local o = (q.x - q.b.Position.X + len / 2 + run_ * q.b:GetAttribute("Dir")) % len; q.p.CFrame = C(q.b.Position.X - len / 2 + o, q.p.Position.Y, q.p.Position.Z) end end
	if lv == 3 then local t = W:GetServerTimeNow() - att("Scoop", 0); local acc = CFrame.identity
		for _, n in CH do local j = Clips.joints[n]; local a = (t > 0 and t < 80 / 30) and sample(Clips.clips.scoop[n], t) or 0; local pv = sp * C(V(-j[1], j[3], j[2])); acc = acc * (pv * A(rad(-a), 0, 0) * pv:Inverse()); for p, cf in sr do if p.Name == n then p.CFrame = acc * cf end end end end
	local lane = att("Lane", 999); if lv == 2 then for _, x in { -40, 0, 40 } do local hot = x == lane and os.clock() % .3 < .18; for _, d in map.L2:GetChildren() do if d.Name == "LaneLight" .. x then d.Material = hot and Enum.Material.Neon or Enum.Material.SmoothPlastic; d.Color = hot and Color3.fromRGB(255, 40, 60) or Color3.fromRGB(70, 30, 50) end end end end
end

-- flashlight: F or the button. Pointed down the shaft it holds the thing below ------------------------------------------
local torch = Instance.new("Part"); torch.Anchored, torch.CanCollide, torch.CanQuery, torch.CanTouch, torch.Transparency, torch.Size = true, false, false, false, 1, V(.2, .2, .2); torch.Parent = W
local spot = Instance.new("SpotLight"); spot.Range, spot.Angle, spot.Brightness, spot.Shadows, spot.Color = 60, 54, 3.4, true, Color3.fromRGB(255, 240, 214); spot.Parent = torch
local bounce = Instance.new("PointLight"); bounce.Range, bounce.Brightness, bounce.Shadows, bounce.Color = 15, .7, false, spot.Color; bounce.Parent = torch   -- low graphics (phones) barely draws a spot light; this keeps the flashlight worth having there
local lit = true; local function toggle() lit = not lit; spot.Enabled = lit; sfx("tick") end
UIS.InputBegan:Connect(function(i, g) if g then return end; if i.KeyCode == Enum.KeyCode.F then toggle() elseif i.KeyCode == Enum.KeyCode.G then remote:FireServer("drop") end end)

-- HUD, in the FazOS look -------------------------------------------------------------------------------------------------
local gui = Instance.new("ScreenGui"); gui.Name = "N5HUD"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets; gui.Parent = me:WaitForChild("PlayerGui")
local win = Faz.window(gui, "NIGHT5.EXE", UDim2.fromOffset(300, 92), 5); win.root.AnchorPoint = Vector2.new(.5, 0); win.root.Position = UDim2.new(.5, 0, 0, 10)
local top = Faz.text({ Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -16, 0, 16), TextSize = 13, ZIndex = 10 }, win.glass); local time_ = Faz.text({ Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -16, 0, 16), TextSize = 13, ZIndex = 10, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Faz.C.AMBER }, win.glass)
local track = Faz.new("Frame", { Position = UDim2.fromOffset(8, 25), Size = UDim2.new(1, -16, 0, 10), BackgroundColor3 = Faz.C.LINE, BorderSizePixel = 0, ZIndex = 9 }, win.glass); local fill = Faz.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Faz.C.PHOS, BorderSizePixel = 0, ZIndex = 10 }, track)
local low = Faz.text({ Position = UDim2.fromOffset(8, 39), Size = UDim2.new(1, -16, 0, 16), TextSize = 13, ZIndex = 10, TextColor3 = Faz.C.PHOS_MID }, win.glass)
local toast = Faz.text({ AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 112), Size = UDim2.fromOffset(520, 24), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = Faz.C.AMBER, TextStrokeTransparency = .4, ZIndex = 10 }, gui)
-- short screens (phones): a smaller box, so it does not cover the shaft screen over the crank
local function fit() local short = W.CurrentCamera.ViewportSize.Y < 500; win.scale.Scale = short and .8 or 1; win.root.Position = UDim2.new(.5, 0, 0, short and 3 or 10); toast.Position = UDim2.new(.5, 0, 0, short and 80 or 112) end
fit(); W.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
local big = Faz.text({ AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .38), Size = UDim2.new(1, 0, 0, 50), FontFace = Faz.F.PIX, TextSize = 26, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = Faz.C.CREAM, TextStrokeTransparency = .2, ZIndex = 10 }, gui)
if UIS.TouchEnabled then for i, q in { { "LIGHT", toggle }, { "DROP", function() remote:FireServer("drop") end } } do local b = Faz.new("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -150 - i * 62), Size = UDim2.fromOffset(76, 52), Text = q[1], FontFace = Faz.F.MONO, TextSize = 14, TextColor3 = Faz.C.PHOS, BackgroundColor3 = Color3.fromRGB(12, 24, 14), BorderSizePixel = 0, ZIndex = 10 }, gui); b.Activated:Connect(q[2]) end end
-- the CRT over the crank: the shaft, the lift, and whoever is coming up while you are too busy winding to look down
local crt = {}; task.spawn(function() local p = lift:WaitForChild("ShaftScreen"); local g = Faz.new("SurfaceGui", { Name = "CRT", ResetOnSpawn = false, Face = Enum.NormalId.Left, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 70, LightInfluence = 0, Brightness = 1.4, Adornee = p }, me.PlayerGui)
	local bg = Faz.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(4, 14, 7), BorderSizePixel = 0 }, g); crt.t = Faz.text({ Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0, 22), TextSize = 19, TextXAlignment = Enum.TextXAlignment.Center }, bg)
	local col = Faz.new("Frame", { Position = UDim2.new(.5, -22, 0, 34), Size = UDim2.new(0, 44, 1, -46), BackgroundColor3 = Faz.C.LINE, BackgroundTransparency = .4, BorderSizePixel = 0, ZIndex = 2 }, bg)
	for i, n in { "UP", "1", "2", "3" } do local k = ({ 0, 100, 160, 220 })[i] / 220 * .84; Faz.new("Frame", { Position = UDim2.new(0, -14, k, 7), Size = UDim2.new(1, 28, 0, 2), BackgroundColor3 = Faz.C.PHOS_DIM, BorderSizePixel = 0, ZIndex = 3 }, col); Faz.text({ Position = UDim2.new(0, -40, k, -3), Size = UDim2.fromOffset(24, 20), Text = n, TextSize = 17, TextColor3 = Faz.C.PHOS_DIM, ZIndex = 3 }, col) end
	crt.cab = Faz.new("Frame", { Size = UDim2.new(1, -10, 0, 15), Position = UDim2.new(0, 5, 0, 0), BackgroundColor3 = Faz.C.PHOS, BorderSizePixel = 0, ZIndex = 4 }, col); crt.him = Faz.new("Frame", { Size = UDim2.new(1, -20, 0, 11), Position = UDim2.new(0, 10, 0, 0), BackgroundColor3 = Faz.C.RED, BorderSizePixel = 0, ZIndex = 5 }, col); crt.bg = bg end)
local function crtStep() if not crt.him then return end; local y, on = lift.CabFloor.Position.Y, att("Phase", "") == "climb"; local function at(v) return math.clamp((100 - v) / 220, 0, 1.14) * .84 end
	local d = att("Below", 0); local near = on and d < 20; crt.cab.Position = UDim2.new(0, 5, at(y), 0); crt.him.Visible = on and (not near or os.clock() % .3 < .2); crt.him.Position = UDim2.new(0, 10, at(y - math.max(d, 0)), 9)
	crt.t.Text = on and d .. " BELOW" or y > 20 and "UP" or "FLOOR " .. (y > -30 and 1 or y > -90 and 2 or 3); crt.t.TextColor3 = near and Faz.C.RED or Faz.C.PHOS; crt.bg.BackgroundColor3 = near and os.clock() % .3 < .2 and Color3.fromRGB(40, 6, 4) or Color3.fromRGB(4, 14, 7) end
local tT, bT = 0, 0
local black = Faz.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 50 }, gui)
remote.OnClientEvent:Connect(function(k, a, b)
	if k == "black" then black.BackgroundTransparency = 0; task.delay(a, function() game:GetService("TweenService"):Create(black, TweenInfo.new(.6), { BackgroundTransparency = 1 }):Play() end)
	elseif k == "sfx" then sfx(a, b) elseif k == "toast" then toast.Text = a; tT = os.clock() + 3.2 elseif k == "title" then big.Text = a; bT = os.clock() + 2.8
	end
end)
local function clear(p) if p:IsA("BasePart") then p.CastShadow = false end end   -- my own arms must not block my flashlight
local function face(c) for _, p in c:GetDescendants() do clear(p) end; c.DescendantAdded:Connect(clear); c:WaitForChild("HumanoidRootPart"); task.wait(.15); local cam = W.CurrentCamera; cam.CFrame = CFrame.lookAt(cam.CFrame.Position, cam.CFrame.Position + V(0, -.05, 1)) end
me.CharacterAdded:Connect(face); if me.Character then task.spawn(face, me.Character) end
local cabY, vy = nil, 0
local function hum(dt) -- where each loop should be right now
	local ph, lv, gone = att("Phase", ""), att("Level", 1), scaring; local y = lift.CabFloor.Position.Y; vy = damp(vy, math.min(math.abs(y - (cabY or y)) / math.max(dt, .001), 12), 6, dt); cabY = y; local inside = math.abs(W.CurrentCamera.CFrame.X) < 12 and math.abs(W.CurrentCamera.CFrame.Z) < 10
	loops.ambience.k = gone and 0 or ph == "climb" and .5 or 1; loops.ride.k = (vy > .6 and inside and not gone) and math.clamp(vy / 9, .35, 1) or 0; loops.ride.s.PlaybackSpeed = .75 + math.clamp(vy / 9, 0, 1) * .3
	local h = loops.climb; local fr = W.Animatronics:FindFirstChild("Freddy"); if wallY and ph == "climb" and not gone then h.k = 1; h.h.Position = V(0, wallY + 14, 0); h.s.PlaybackSpeed = att("Lit", false) and .55 or 1.1
	elseif fr and fr:GetAttribute("Active") and ph ~= "climb" and not gone and (fr:GetAttribute("Moving") or 0) > .1 then h.k = .55; h.h.Position = V(fr:GetAttribute("RootX"), (fr:GetAttribute("RootY") or 0) + 4, fr:GetAttribute("RootZ")); h.s.PlaybackSpeed = .7 else h.k = 0 end
	local b = W.Animatronics:FindFirstChild("Ballora"); local m = loops.musicbox; m.k = (b and lv == 1 and b:GetAttribute("Active") and b:GetAttribute("State") ~= "chase" and not gone) and 1 or 0; if b then m.h.Position = V(b:GetAttribute("RootX") or 0, 6, b:GetAttribute("RootZ") or 70) end
	for _, l in loops do l.s.Volume = damp(l.s.Volume, l.v * l.k, l.k == 0 and gone and 30 or 4, dt) end
end
local lastTick, shineT = -1, 0
local function hud()
	local ph, b, q = att("Phase", ""), att("Banked", 0), math.max(1, att("Quota", 1)); local t = math.max(0, att("TimeLeft", 0)); time_.Text = string.format("%d:%02d", t // 60, t % 60); time_.TextColor3 = t < 60 and Faz.C.RED or Faz.C.AMBER
	if ph == "climb" then local y = lift.CabFloor.Position.Y; top.Text = "LEAVING"; fill.Size = UDim2.fromScale(math.clamp(y / 100, 0, 1), 1); local d = att("Below", 0); low.Text = string.format("BELOW %d   LIGHT %d%%", d, att("Light", 100)); low.TextColor3 = d < 20 and Faz.C.RED or Faz.C.PHOS_MID
	else top.Text = string.format("QUOTA %d/%d  $%d / $%d", att("QuotaN", 1), att("Quotas", 3), b, q); fill.Size = UDim2.fromScale(math.clamp(b / q, 0, 1), 1); fill.BackgroundColor3 = ph == "leave" and Faz.C.GOLD or Faz.C.PHOS; local n = me:GetAttribute("Pieces") or 0; low.TextColor3 = Faz.C.PHOS_MID; low.Text = ph == "leave" and "GET TO THE LIFT" or string.format("BAG %d/3  $%d", n, me:GetAttribute("Carry") or 0) end
	toast.Visible, big.Visible = os.clock() < tT, os.clock() < bT
	local s = att("Stage", -1); if s ~= lastTick then lastTick = s; if att("Level", 1) == 2 then map.L2.StageClock.Gui.T.Text = s > 0 and string.format("0:%02d", s) or "SHOWTIME"; if s > 0 then sfx("tick", V(0, -45, 100)); if s <= 5 then task.delay(.5, sfx, "tick", V(0, -45, 100)) end end end end
end
Run:BindToRenderStep("N5", Enum.RenderPriority.Camera.Value + 1, function(dt)
	dt = math.min(dt, .1); scaring = false; for _, m in W.Animatronics:GetChildren() do if m:GetAttribute("LocalScare") then scaring = true end end
	for _, f in bodies do f(dt) end; if att("Phase", "") ~= "climb" then wallY = nil end; grate(); props(dt); hud(); crtStep(); hum(dt)
	if scaring and me.Character then for _, p in me.Character:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end end end
	local cam = W.CurrentCamera
	if not scaring then cam.FieldOfView = 70 end
	local spent = att("Phase", "") == "climb" and att("Tired", false); spot.Enabled = lit and not scaring and not (spent and os.clock() % .9 < .12); bounce.Enabled = spot.Enabled
	local deep = att("Phase", "") == "climb" and math.clamp(att("Below", 0) / 52, 0, 1) or 0; spot.Brightness = 3 + 9 * deep ^ 1.5; if spent then spot.Brightness = .9 end; spot.Angle = deep > 0 and 44 or 54; torch.CFrame = cam.CFrame * C(.6, -.45, -1.1)
	if os.clock() - shineT > .2 then shineT = os.clock(); remote:FireServer("aim", lit and not scaring and cam.CFrame.LookVector or nil) end
end)

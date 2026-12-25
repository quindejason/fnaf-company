-- N5Loop (server): Night 5, same run as the other nights. Go in, get scrap, meet the quotas, leave. The lift is this night's van:
-- load scrap in it, ride it to any of the three floors (deeper pays more), and wind it out once the last quota is met.
local Players, RS, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
local PFS, Debris = game:GetService("PathfindingService"), game:GetService("Debris")
local Clips = require(RS:WaitForChild("N5Clips"))
local Kit = RS:WaitForChild("N5Kit")
local map = workspace:WaitForChild("Map"); local lift = map:WaitForChild("Lift"); local floor = lift:WaitForChild("CabFloor")
local anim = workspace:WaitForChild("Animatronics")
local V, C = Vector3.new, CFrame.new
local LEVELS, FLOOR, TOP = 3, { 0, -60, -120 }, 100
local BASE, GROW, QUOTAS, ROUND, DAWN = 260, .45, 3, 420, 120            -- the other nights: +30% a quota, 3 quotas, 420 s, 120 s to get out
local RICH, SPOTS = { 1, 1.3, 1.6 }, 13                                  -- what a floor's scrap is worth, and how many of its 17 spots are filled
local W = workspace
local remote = Instance.new("RemoteEvent"); remote.Name = "N5"; remote.Parent = RS
local JUMP = Instance.new("RemoteEvent"); JUMP.Name = "FreddyJumpscare"; JUMP.Parent = RS   -- the other nights' jumpscare event and client script
local function say(kind, ...) remote:FireAllClients(kind, ...) end
local function set(k, v) if W:GetAttribute(k) ~= v then W:SetAttribute(k, v) end end
local level, phase, loaded, onFloor, power = 1, "wait", {}, {}, {}
local quotaN, left, total, want, ready, aim = 1, 0, 0, nil, false, {}
local SPEED = W:GetAttribute("Difficulty") == "hard" and 1.25 or 1

local function root(p) local c = p.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); if h and h.Health > 0 then return c:FindFirstChild("HumanoidRootPart"), h end end
local function flat(a, b) return ((a - b) * V(1, 0, 1)).Magnitude end
local function living() local t = {}; for _, p in Players:GetPlayers() do local r = root(p); if r and not p:GetAttribute("Down") then table.insert(t, { p = p, r = r, pos = r.Position }) end end; return t end
local function inCab(pos) local q = floor.CFrame:PointToObjectSpace(pos); return math.abs(q.X) < 9.6 and math.abs(q.Z) < 7.6 and q.Y > -2 and q.Y < 13 end

-- scrap ------------------------------------------------------------------------------------------------------------------
local KINDS = { { "ScrapServo", 18, 1 }, { "ScrapArm", 26, 1 }, { "ScrapSpeaker", 34, 1.1 }, { "ScrapFace", 45, 1.1 } }
local rng = Random.new()
local function newScrap(kind, cf, value)
	local m = Kit[kind[1]]:Clone(); m:ScaleTo(1.35); m.Name = "Scrap"
	local box, size = m:GetBoundingBox(); local h = Instance.new("Part"); h.Name = "Handle"; h.Size = size; h.CFrame = box; h.Transparency = 1; h.CanCollide = false; h.Massless = true; h.Anchored = true; h.Parent = m
	for _, p in m:GetChildren() do if p:IsA("BasePart") and p ~= h then p.Anchored = false; local w = Instance.new("WeldConstraint"); w.Part0, w.Part1 = h, p; w.Parent = p end end
	m.PrimaryPart = h; m:SetAttribute("Value", value or (kind[2] + rng:NextInteger(-3, 5))); m:PivotTo(cf); return m
end
local held = {}                                                          -- player -> { scrap }
local function count(p) local v = 0; for _, s in held[p] or {} do v += s:GetAttribute("Value") end; p:SetAttribute("Carry", v); p:SetAttribute("Pieces", #(held[p] or {})) end
local place
local function own() if floor.Parent and not floor.Anchored then floor:SetNetworkOwner(nil) end end   -- welding or removing scrap hands the lift back to whoever stands in it, who could then throw it out of the shaft
-- scrap on screen is never moved: it is swapped for a fresh copy already in its new place, already welded there. Moving the same piece sends "new place" and "weld" apart, and with real internet delay
-- the weld can land first: the lift (or whoever carries it) then flies to where the scrap was lying and everyone in it drops down the shaft. Hold keeps its offset written down (a Weld, never a WeldConstraint, which each client works out again)
local function copy(m, cf)
	if not m.Parent then m:PivotTo(cf); return m end
	local n = m:Clone(); local h = n.PrimaryPart; local w, q = h:FindFirstChild("Hold"), h:FindFirstChildOfClass("ProximityPrompt"); if w then w:Destroy() end; if q then q:Destroy() end
	h.Anchored = true; n:PivotTo(cf); local l = m.Parent == lift; m:Destroy(); if l then own() end; return n
end
local function attach(m, part, cf, parent)
	m = copy(m, part.CFrame * cf); local h = m.PrimaryPart; h.Anchored = false
	local w = Instance.new("Weld"); w.Name = "Hold"; w.Part0, w.Part1, w.C0 = part, h, cf * h.PivotOffset:Inverse(); w.Parent = h; m.Parent = parent; if part == floor then own() end; return m
end
local function grab(p, m)
	local r = root(p); if not r or p:GetAttribute("Down") or not onFloor[m] then return end
	held[p] = held[p] or {}; if #held[p] >= 3 then remote:FireClient(p, "toast", "HANDS FULL"); return end
	onFloor[m] = nil; m.PrimaryPart.Glint.Enabled = false
	table.insert(held[p], attach(m, p.Character:FindFirstChild("UpperTorso") or r, C(0, .15 + #held[p] * .75, 1.25), p.Character)); count(p)
end
place = function(m, cf)
	m = copy(m, cf); m.Parent = W.Loose; onFloor[m] = true
	local q = Instance.new("ProximityPrompt"); q.ActionText = "Grab"; q.ObjectText = "$" .. m:GetAttribute("Value"); q.HoldDuration = .25; q.MaxActivationDistance = 8; q.RequiresLineOfSight = false; q.Parent = m.PrimaryPart
	if not m.PrimaryPart:FindFirstChild("Glint") then local e = Instance.new("ParticleEmitter"); e.Name = "Glint"; e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Rate = 2; e.Lifetime = NumberRange.new(.6, 1); e.Speed = NumberRange.new(.3); e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.4, .45), NumberSequenceKeypoint.new(1, 0) }); e.Color = ColorSequence.new(Color3.fromRGB(255, 214, 120)); e.LightEmission = 1; e.LightInfluence = 0; e.Parent = m.PrimaryPart end
	m.PrimaryPart.Glint.Enabled = true
	q.Triggered:Connect(function(p) grab(p, m) end)
end
local ray = RaycastParams.new(); ray.FilterType = Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances = { map }
local function ground(pos) local h = W:Raycast(pos + V(0, 2, 0), V(0, -14, 0), ray); return h and h.Position or pos end
local function dropAll(p, pos) for i, m in held[p] or {} do place(m, C(ground(pos + V(i * 1.6 - 3, 0, 0)) + V(0, .1, 0))) end; held[p] = {}; count(p) end
local function bank() local v = 0; for _, m in loaded do v += m:GetAttribute("Value") end; set("Banked", v); return v end
local function slot(i) return C(((i - 1) % 6) * 2.5 - 6.5, .75 + math.floor((i - 1) / 12) * 1.5, -6 + math.floor(((i - 1) % 12) / 6) * 1.9) end
local function load(p)
	if (phase ~= "shift" and phase ~= "leave") or #(held[p] or {}) == 0 then return end
	for _, m in held[p] do table.insert(loaded, attach(m, floor, slot(#loaded + 1), lift)) end
	held[p] = {}; count(p); say("sfx", "load"); bank()
end
local function unload() for _, m in loaded do m:Destroy() end; loaded = {}; own(); bank() end
local function restack() for i, m in loaded do loaded[i] = attach(m, floor, slot(i), lift) end end

-- lift -------------------------------------------------------------------------------------------------------------------
local hoist, gate, cab = floor.Hoist, lift.CabGate, lift.Cab
own()
local function doors(open)
	local c = Clips.clips.door.open; gate.CanCollide = true; say("sfx", "door")
	for i = 1, #c do
		local k = open and c[i] or c[#c - i + 1]
		for _, n in { "DoorL", "DoorR" } do local w = cab[n].Slide; w.C0 = w:GetAttribute("Rest") * C((cab[n].Slide:GetAttribute("Rest").X > 0 and 1 or -1) * 4.9 * k, 0, 0) end
		task.wait(1 / 30)
	end
	gate.CanCollide = not open
end
local function ride(y, speed) hoist.Speed = speed; hoist.TargetPosition = y; local t0 = os.clock(); while math.abs(floor.Position.Y + .2 - y) > .15 and os.clock() - t0 < 60 do task.wait() end end

-- power: three circuits, two at a time -----------------------------------------------------------------------------------
local order = {}
local function applyPower()
	local on = {}; for _, n in order do on[n] = true end; power = on
	for _, n in { "Lights", "Doors", "Belts" } do set("P_" .. n, on[n] == true) end
	for i = 1, LEVELS do
		local L = map["L" .. i]; local here = i == level
		for _, d in L:GetDescendants() do
			if d.Name == "Lamp" then local l = d:FindFirstChildOfClass("PointLight") or d:FindFirstChildOfClass("SpotLight"); l.Enabled = here; l.Brightness = d:GetAttribute("B") * (on.Lights and 1 or .16); d.Material = on.Lights and here and Enum.Material.Neon or Enum.Material.SmoothPlastic
			elseif d.Name == "Belt" then d.AssemblyLinearVelocity = V((on.Belts and here) and d:GetAttribute("Dir") * 13 or 0, 0, 0) end
		end
		local vd, open = L.VaultDoor, on.Doors and here
		if vd:GetAttribute("Open") ~= open then vd:SetAttribute("Open", open); L.VaultGate.CanCollide = not open; vd.Sign.Color = open and Color3.fromRGB(60, 220, 110) or Color3.fromRGB(210, 40, 30) end
	end
end
for i = 1, LEVELS do for k = 1, 3 do local a = map["L" .. i]["Power" .. k]; local n = a:GetAttribute("Power"); a:FindFirstChildOfClass("ProximityPrompt").Triggered:Connect(function()
	if phase ~= "shift" and phase ~= "leave" then return end
	local at = table.find(order, n); if at then table.remove(order, at) else table.insert(order, n); if #order > 2 then table.remove(order, 1) end end
	say("sfx", "lever"); applyPower()
end) end end

local crumbs = {}                                                        -- player -> { { pos, t } }, the trail Ballora walks
-- animatronic state: attributes only, every client poses the body --------------------------------------------------------
local function new(name, y) local m = anim[name]; local s = { m = m, x = 0, y = y or 0, z = -400, h = 0, v = V(0, 0, 0), hold = 0 }
	function s.put(pos, h) s.x, s.y, s.z = pos.X, pos.Y, pos.Z; s.h = h or s.h; s.v = V(0, 0, 0) end
	function s.pos() return V(s.x, s.y, s.z) end
	function s.step(to, sp, dt) local d = (to - s.pos()) * V(1, 0, 1); local L = d.Magnitude; if L < .05 then s.v = V(0, 0, 0); return true end
		local u = d / L; local g = math.min(sp * dt, L); s.x += u.X * g; s.z += u.Z * g; s.v = u * sp; local want = math.atan2(-u.X, -u.Z); s.h += ((want - s.h + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 9); return L <= sp * dt + .05 end
	function s.push(state, look) m:SetAttribute("RootX", s.x); m:SetAttribute("RootY", s.y); m:SetAttribute("RootZ", s.z); m:SetAttribute("Heading", s.h); m:SetAttribute("VelX", s.v.X); m:SetAttribute("VelZ", s.v.Z)
		m:SetAttribute("Moving", math.clamp(s.v.Magnitude / 8, 0, 2.2)); m:SetAttribute("State", state); m:SetAttribute("LookUid", look and look.UserId or 0) end
	function s.show(on) m:SetAttribute("Active", on) end
	return s end
local ballora, foxy, baby, freddy = new("Ballora"), new("Foxy"), new("Baby"), new("Freddy")
local function spawnIn(p) while p.Parent and not p:GetAttribute("In") do task.wait(.05) end; if not p.Parent then return end; p:LoadCharacterAsync(); local c = p.Character; if c then task.wait(); c:PivotTo((lift.Spawn.CFrame + V(rng:NextNumber(-4, 4), 1, rng:NextNumber(-2, 2))) * CFrame.Angles(0, math.pi, 0)) end; crumbs[p] = nil; p:SetAttribute("Down", nil) end -- stays Down until the new body is in the lift
local function face(s, pos) local d = pos - s.pos(); s.h = math.atan2(-d.X, -d.Z); s.v = V(0, 0, 0) end
local function catch(s, p, force)                                          -- a normal catch: he stands over you, FreddyJumpscare runs on your screen, then static
	if p:GetAttribute("Down") or (p:GetAttribute("Safe") and not force) then return end   -- Safe: a developer who switched catches off
	p:SetAttribute("Down", true); local r = root(p); if r then dropAll(p, r.Position); r.Anchored = true end
	if s then if r then face(s, r.Position) end; s.hold, s.prey = 2.2, p; s.push("catch", p); JUMP:FireClient(p, s.m.Name) else remote:FireClient(p, "black", 2.2) end
	left = math.max(0, left - 45); say("toast", string.upper(p.DisplayName) .. " DOWN  -45s")
	task.delay(1.5, function() if p.Parent then spawnIn(p) end end)   -- behind the static
end
local function touch(s, reach) for _, q in living() do if not q.p:GetAttribute("Safe") and flat(q.pos, s.pos()) < reach and math.abs(q.pos.Y - s.y) < 9 and not inCab(q.pos) then catch(s, q.p); return true end end end

-- Ballora: walks your exact path. Belts leave no trail; a fresher trail across yours takes her with it.
local function onBelt(pos) return power.Belts and (math.abs(pos.Z - 38) < 3.4 or math.abs(pos.Z - 103) < 3.4) and math.abs(pos.X) < 48 end
local B = { mode = "dance", t = 0, who = nil, i = 1, sp = 10 }
local function crumbTick() for _, q in living() do local l = crumbs[q.p] or {}; crumbs[q.p] = l; if not inCab(q.pos) and not onBelt(q.pos) then local last = l[#l]; if not last or flat(last.pos, q.pos) > 1.6 then table.insert(l, { pos = q.pos, t = os.clock() }) end end end end
local function nearest(pos, r, after, skip) local b, bp, bi; for p, l in crumbs do if p.Parent and p ~= skip then for i = #l, 1, -1 do local c = l[i]; if c.t < after then break end; local d = flat(c.pos, pos); if d < r then r, b, bp, bi = d, c, p, i end end end end; return b, bp, bi end
local LOOP = { V(-22, 0, 46), V(-42, 0, 70), V(-22, 0, 94), V(22, 0, 94), V(42, 0, 70), V(22, 0, 46) }
local function balloraTick(dt)
	local s = ballora; B.t += dt; crumbTick(); local now = os.clock()
	if B.mode == "dance" then s.h += dt * 1.6; s.v = V(0, 0, 0); if B.t > 14 then B.mode, B.k = "wander", 1; s.y = 0; s.x, s.z = 0, 59; say("toast", "SHE IS MOVING. LISTEN FOR HER MUSIC.") end
	elseif B.mode == "wander" then
		if s.step(LOOP[B.k], 8 * SPEED, dt) then B.k = B.k % #LOOP + 1 end
		local c, p, i = nearest(s.pos(), 7, now - 40); if c then B.mode, B.who, B.i, B.sp = "trail", p, i, 10; say("sfx", "found", s.pos()); say("toast", "THE MUSIC STOPPED") end
	elseif B.mode == "trail" then
		local l = crumbs[B.who]; local c = l and l[B.i]; B.sp = math.min(B.sp + dt * .35, 15.2)
		if not c then B.mode, B.t = "lost", 0
		else
			local d = flat(c.pos, s.pos())
			if d > 10 then B.mode, B.t = "lost", 0
			elseif s.step(c.pos, B.sp * SPEED, dt) then
				B.i += 1; local _, p2, i2 = nearest(s.pos(), 3, c.t + 1, B.who); if p2 then B.who, B.i = p2, i2; say("toast", "BALLORA CHANGED TRAIL") end
				if not l[B.i] then local r = root(B.who); if not r or flat(r.Position, s.pos()) > 9 then B.mode, B.t = "lost", 0 else B.i -= 1 end end
			end
		end
	else s.v = V(0, 0, 0); s.h += dt * 4; if B.t > 4 then for _, l in crumbs do table.clear(l) end; B.mode, B.k = "wander", 1; local bd = 1e9; for k, q in LOOP do if flat(q, s.pos()) < bd then bd, B.k = flat(q, s.pos()), k end end end end
	s.push(B.mode == "trail" and "chase" or "patrol", B.mode == "trail" and B.who or nil); if B.mode ~= "dance" and touch(s, 4.6) then B.mode, B.t = "lost", 0 end
end

-- Funtime Foxy: the stage timer runs out, one lane lights up, she bolts down it.
local F = { mode = "count", t = 22, len = 22, lane = 0 }
local function foxyTick(dt)
	local s, y = foxy, FLOOR[2]; F.t -= dt
	if F.mode == "count" then
		s.put(V(0, y + 3, 116), 0); set("Stage", math.ceil(F.t))
		if F.t <= 0 then
			local n = { [-40] = 0, [0] = 0, [40] = 0 }; for _, q in living() do if q.pos.Z > 11 and q.pos.Z < 100 and not inCab(q.pos) then local x = q.pos.X < -21 and -40 or q.pos.X > 21 and 40 or 0; n[x] += 1 + q.r.AssemblyLinearVelocity.Magnitude / 16 end end
			F.lane = ({ -40, 0, 40 })[rng:NextInteger(1, 3)]; for x, v in n do if v > n[F.lane] then F.lane = x end end
			F.mode, F.t = "warn", 1.3; set("Lane", F.lane); set("Stage", 0); s.put(V(F.lane, y + 3, 108), 0); say("sfx", "screech", V(F.lane, y + 6, 100))
		end
	elseif F.mode == "warn" then if F.t <= 0 then F.mode = "bolt"; s.y = y end
	elseif F.mode == "bolt" then if s.step(V(F.lane, y, 14), 52 * SPEED, dt) then F.mode = "back" end; touch(s, 6)
	elseif s.step(V(F.lane, y, 100), 26 * SPEED, dt) then F.len = math.max(12, F.len - 1.5); F.mode, F.t = "count", F.len; set("Lane", 999) else touch(s, 5) end
	s.push(F.mode == "bolt" and "chase" or F.mode == "back" and "patrol" or "idle")
end
map.L2.ResetButton:FindFirstChildOfClass("ProximityPrompt").Triggered:Connect(function() if level == 2 and F.mode == "count" then F.t = F.len; say("sfx", "reset"); say("toast", "TIMER RESET") end end)

-- Circus Baby: steals from the lift when nobody guards it, faster with every piece. Loose junk distracts her.
local Y = { mode = "home", t = 0, n = 0, path = nil, i = 1, item = nil }
local function goto_(n, s, to, sp, dt)                                   -- walk a path; a new one is worked out in the background when the goal moves
	if not n.busy and (not n.path or flat(n.to, to) > 4) then n.busy = true; n.to = to; task.spawn(function()
		local path = PFS:CreatePath({ AgentRadius = 2.4, AgentHeight = 8, AgentCanJump = false }); local ok = pcall(path.ComputeAsync, path, s.pos() + V(0, 1, 0), to + V(0, 1, 0))
		n.path = ok and path.Status == Enum.PathStatus.Success and path:GetWaypoints() or { { Position = to } }; n.i = #n.path > 1 and 2 or 1; n.busy = false end) end
	local w = n.path and n.path[n.i]; if not w then if not n.busy then n.path = nil end; s.v = V(0, 0, 0); return flat(s.pos(), to) < 4 end
	if s.step(w.Position, sp, dt) then n.i += 1 end; return flat(s.pos(), to) < 2.5
end
local DOOR = V(0, FLOOR[3], 13)
local function babyTick(dt)
	local s = baby; Y.t += dt; local sp = math.min(10 + Y.n * 1.3, 21) * SPEED; s.y = FLOOR[3]
	local guard, prey, pd = false, nil, 13; for _, q in living() do if inCab(q.pos) or flat(q.pos, DOOR) < 16 then guard = true end; local d = flat(q.pos, s.pos()); if d < pd and not inCab(q.pos) then prey, pd = q, d end end
	local home = map.L3.Home.Position
	if Y.mode == "home" then s.v = V(0, 0, 0)
		if Y.t > 7 then
			local junk, jd = nil, 45; for m in onFloor do if m:GetAttribute("Junk") and math.abs(m:GetPivot().Position.Y - s.y) < 20 then local d = flat(m:GetPivot().Position, s.pos()); if d < jd then junk, jd = m, d end end end
			if junk then Y.mode, Y.item, Y.path = "junk", junk, nil elseif #loaded > 0 and not guard then Y.mode, Y.path = "steal", nil; say("toast", "SHE IS COMING FOR THE LIFT") elseif prey then Y.mode, Y.t, Y.path = "hunt", 0, nil end
		end
	elseif Y.mode == "steal" then
		if guard and flat(s.pos(), DOOR) < 34 then Y.mode, Y.t, Y.path = prey and "hunt" or "leave", 0, nil
		elseif goto_(Y, s, DOOR, sp, dt) then local m = table.remove(loaded); if m then bank(); restack(); m = copy(m, m:GetPivot()); m.Parent = W.Loose; Y.item = m; Y.n += 1; say("toast", "BABY TOOK $" .. m:GetAttribute("Value")); say("sfx", "steal", s.pos()) end; Y.mode, Y.path = "leave", nil end
	elseif Y.mode == "junk" then if not onFloor[Y.item] then Y.mode, Y.path = "leave", nil; Y.item = nil elseif goto_(Y, s, Y.item:GetPivot().Position, sp, dt) then onFloor[Y.item] = nil; local q = Y.item.PrimaryPart:FindFirstChildOfClass("ProximityPrompt"); if q then q:Destroy() end; Y.item:SetAttribute("Junk", nil); Y.mode, Y.path = "leave", nil end
	elseif Y.mode == "hunt" then if not prey or Y.t > 6 then Y.mode, Y.path = "leave", nil else s.step(prey.pos, sp + 2, dt) end
	elseif goto_(Y, s, home, sp, dt) then if Y.item then place(Y.item, C(home + V(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3)))); Y.item = nil end; Y.mode, Y.t, s.h = "home", 0, 0 end
	if Y.item and Y.mode == "leave" then Y.item:PivotTo(C(s.x, s.y + 4.2, s.z) * CFrame.Angles(0, s.h, 0) * C(0, 0, -2)) end
	s.push(Y.mode == "hunt" and "chase" or "patrol", prey and prey.p); if Y.mode ~= "home" then touch(s, 4) end
end
-- Funtime Freddy: turns up on a different floor every quota and walks after whoever carries the most. Your light stops him; hold it on him and he leaves.
local R = { mode = "away", t = 20, floor = 1, lit = 0, runs = 0, idle = 0 }
local function litBy(s)
	local body = V(s.x, s.y + 5.5, s.z)
	for _, q in living() do local a = aim[q.p]; if a and os.clock() - a.t < .6 then local d = body - (q.pos + V(0, 1.5, 0)); local L = d.Magnitude
		if L < 40 and d.Unit:Dot(a.v) > (L < 12 and .8 or .95) and not W:Raycast(q.pos + V(0, 1.5, 0), d, ray) then return true end end end
end
local function farSpot(from) local best, bd = nil, -1; for _, m in map["L" .. level].ScrapSpots:GetChildren() do local p = m.Position; if p.Y - FLOOR[level] < 1 and p.X < 60 then local d = 1e9; for _, q in from do d = math.min(d, flat(q, p)) end; if d > bd then best, bd = p, d end end end; return best * V(1, 0, 1) + V(0, FLOOR[level], 0) end
local function spots() local t = { V(0, 0, 0) }; for _, q in living() do table.insert(t, q.pos) end; return t end
local function freddyTick(dt)
	local s = freddy; R.t -= dt
	if R.mode == "away" then
		if R.t > 0 or (R.floor ~= level and quotaN < QUOTAS) then return end
		s.y = FLOOR[level]; s.put(farSpot(spots()), 0); s.show(true); R.mode, R.lit, R.path, R.idle = "stalk", 0, nil, 0; say("sfx", "found", s.pos() + V(0, 5, 0)); say("toast", "FREDDY IS HERE. KEEP A LIGHT ON HIM.")
	elseif R.mode == "flee" then if goto_(R, s, R.goal, 21, dt) or R.t <= 0 then R.mode, R.t = "away", math.max(9, 24 - 3 * R.runs); s.v = V(0, 0, 0); s.push("idle"); s.show(false); return end; s.push("patrol")
	else
		local prey, pv = nil, -1; for _, q in living() do if not inCab(q.pos) then local v = (q.p:GetAttribute("Carry") or 0) + 1 - flat(q.pos, s.pos()) / 500; if v > pv then prey, pv = q, v end end end
		if litBy(s) then R.lit += dt; s.v = V(0, 0, 0); s.push("stunned"); if not R.snd then R.snd = true; say("sfx", "burn", s.pos() + V(0, 5, 0)) end
			if R.lit > 1.5 then R.mode, R.t, R.path, R.goal, R.snd = "flee", 5, nil, farSpot(spots()), nil; R.runs += 1 end; return end
		R.snd = nil; R.lit = math.max(0, R.lit - dt * .6)
		if not prey then R.idle += dt; s.v = V(0, 0, 0); s.push("idle"); if R.idle > 6 then R.mode, R.t, R.path, R.goal = "flee", 5, nil, farSpot(spots()) end; return end
		R.idle = 0; local d, sp = flat(prey.pos, s.pos()), math.min(8.5 + quotaN + R.runs * .6, 14.5) * SPEED
		if d < 14 and not W:Raycast(s.pos() + V(0, 4, 0), (prey.pos - s.pos()) * V(1, 0, 1), ray) then s.step(prey.pos, sp, dt); R.path = nil else goto_(R, s, V(prey.pos.X, s.y, prey.pos.Z), sp, dt) end
		s.push(d < 30 and "chase" or "patrol", prey.p); if touch(s, 4.4) then R.mode, R.t = "away", 20; task.delay(2.2, s.show, false) end
	end
end
-- the scooper swings on its own clock: warning lamp, wind-up, slam
local scoopT = 0
local function scoopTick(dt)
	scoopT += dt; if scoopT > 13 then scoopT = 0; set("Scoop", W:GetServerTimeNow() + 1.2); say("sfx", "warn", V(0, FLOOR[3] + 8, 84))
		task.delay(1.2 + 36 / 30 - .24, function() if level ~= 3 or (phase ~= "shift" and phase ~= "leave") then return end; say("sfx", "scoop", V(0, FLOOR[3] + 2, 82)); task.wait(.24); for _, q in living() do if flat(q.pos, V(0, 0, 81)) < 7.5 then catch(nil, q.p) end end end) end
end

-- leaving: wind the lift up by hand. One of the four, a different one each run, comes up the shaft wall after it and hates light. Clients pose it from Chaser, ClimbY and Lit.
local K = { y = -200, hits = 0, ch = 1, tired = false, busy = false, rang = false, far = 0, held = 0 }
local go, up = lift.Go:FindFirstChildOfClass("ProximityPrompt"), lift.GoUp:FindFirstChildOfClass("ProximityPrompt")
local target = 0
local function crank(n) target = math.min(target + 1.6 * n, floor.Position.Y + 6.4, TOP); hoist.TargetPosition = target end -- taps can't be stored up
-- his light counts only through the grate in the floor: looking at the crank from close by points down too, and used to hold the climber off while you wound
local function lighting(p, pos) local a = aim[p]; if not a or os.clock() - a.t > .6 or a.v.Y > -.6 or not inCab(pos) then return false end
	local o = floor.CFrame:PointToObjectSpace(pos + V(0, 1.5, 0)); local h = o + a.v * (o.Y / -a.v.Y); return math.abs(h.X) < 4.6 and math.abs(h.Z - 1.65) < 4.4 end
local asked = -99
local function ask(to)                                                   -- the lift waits for everyone; a second pull goes anyway and takes stragglers along
	if want then return end
	local n, all = 0, living(); for _, q in all do if inCab(q.pos) then n += 1 end end
	if n < #all and os.clock() - asked > 10 then asked = os.clock(); say("toast", n .. "/" .. #all .. " ABOARD. PULL AGAIN TO GO."); return end
	want = to
end
go.Triggered:Connect(function(p)                                         -- one job at a time: wind or light
	if phase == "climb" and not K.busy then local r = root(p); if r and not lighting(p, r.Position) then crank(1); say("sfx", "crank") end elseif phase == "shift" then ask(math.min(level + 1, LEVELS)) elseif phase == "leave" then ask("out") end
end)
up.Triggered:Connect(function() if phase == "shift" then ask(math.max(level - 1, 1)) end end)
remote.OnServerEvent:Connect(function(p, kind, v)
	if kind == "aim" then aim[p] = typeof(v) == "Vector3" and v.Magnitude > .9 and v.Magnitude < 1.1 and { v = v, t = os.clock() } or nil   -- where a lit flashlight points
	elseif kind == "drop" then local r = root(p); local l = held[p]; if r and l and #l > 0 and not p:GetAttribute("Down") then local m = table.remove(l); m:SetAttribute("Junk", true); place(m, C(ground(r.Position + r.CFrame.LookVector * 9) + V(0, .1, 0))); count(p) end end
end)
local cl = lift.CabLamp:FindFirstChildOfClass("PointLight"); local cl0 = cl.Brightness
local function cabLight(alarm) cl.Color = alarm and Color3.fromRGB(255, 158, 96) or Color3.fromRGB(255, 226, 180); cl.Brightness = alarm and cl0 * .65 or cl0; lift.CabLamp.Color = cl.Color end
local function grab()                                                    -- it reaches the cab: the normal jumpscare on every screen, then the lift slips
	K.busy = true; go.Enabled = false; target = floor.Position.Y; hoist.TargetPosition = target; local s = K.s; s.x, s.y, s.z = 0, floor.Position.Y + .45, 1.2; local near = living()[1]; if near then face(s, near.pos) end
	K.hits += 1; s.push("catch", near and near.p); JUMP:FireAllClients(s.m.Name); task.wait(1)
	target = math.max(target - 10, 0); hoist.Speed = 34; hoist.TargetPosition = target; say("sfx", "slam", floor.Position); task.wait(1.6)
	set("Hits", K.hits); hoist.Speed = 4; K.y = floor.Position.Y - 46; K.rang = false; K.ch, K.tired = 1, false; if K.hits < 3 then say("toast", "PULLED DOWN  " .. K.hits .. "/3") end; go.Enabled = K.hits < 3; K.busy = false
end
local function climbTick(dt)
	if K.busy then return end
	local cabY = floor.Position.Y; local lit = false; for _, q in living() do if lighting(q.p, q.pos) then lit = true end end
	if lit and not K.tired then K.ch -= dt / 2.75; if K.ch <= 0 then K.ch, K.tired = 0, true; say("sfx", "tick") end else lit = false; K.ch = math.min(1, K.ch + dt / 3.8); if K.ch > .6 then K.tired = false end end
	set("Light", math.floor(K.ch * 20) * 5); set("Tired", K.tired)
	-- numbers come from tools/climb_sim.py: he sprints when far and creeps when close. A crew can wind and light at once, so he is stronger against two or more
	local crewed = #living() > 1; K.held = lit and K.held + dt or 0; local bit = K.held > .4 -- the light only slows him for the first .4 s, so last-second flicks fail
	local up = (6.6 + 6.4 * math.clamp((cabY - K.y) / 52, 0, 1) + 2 * math.clamp(cabY / TOP, 0, 1)) * SPEED * (crewed and 1.5 or 1) * (lit and .45 or 1)
	K.y = math.max(K.y + (bit and (crewed and -12.3 or -19) or up) * dt, cabY - 52); set("ClimbY", math.floor(K.y * 20) / 20); set("Lit", bit); set("Below", math.floor(cabY - K.y))
	local gap = cabY - K.y; K.far = lit and gap > 46 and K.far + dt or 0; if K.far > 1.2 then K.far = -8; say("toast", "FAR ENOUGH. CRANK.") end
	if gap < 13 and not K.rang then K.rang = true; say("sfx", "ding", V(0, K.y, 0)) elseif gap > 20 then K.rang = false end
	K.s.push(bit and "stunned" or "chase"); if K.y > cabY - 1 then task.spawn(grab) end
end

-- the night --------------------------------------------------------------------------------------------------------------
lift.Load:FindFirstChildOfClass("ProximityPrompt").Triggered:Connect(load)
local function body(p) return function(c) held[p] = {}; count(p); local h = c:WaitForChild("Humanoid", 5); if h then h.Died:Once(function() dropAll(p, c:GetPivot().Position); task.wait(2); if ready and p.Parent and p.Character == c then spawnIn(p) end end) end end end   -- fell or reset: back in the lift
Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(body(p)); if ready then spawnIn(p) end end); Players.PlayerRemoving:Connect(function(p) held[p] = nil; crumbs[p] = nil; aim[p] = nil end)
Instance.new("Folder", W).Name = "Loose"
for _, p in Players:GetPlayers() do p.CharacterAdded:Connect(body(p)) end
local function crew() local n = math.max(1, #Players:GetPlayers()); return n == 1 and .8 or .6 + .2 * n end
local function stock()                                                   -- every quota brings fresh scrap to all three floors, in different spots
	for m in onFloor do m:Destroy() end; table.clear(onFloor); W.Loose:ClearAllChildren(); if Y.item then Y.item = nil; Y.mode, Y.path = "leave", nil end
	for i = 1, LEVELS do local list = map["L" .. i].ScrapSpots:GetChildren(); for k = #list, 2, -1 do local j = rng:NextInteger(1, k); list[k], list[j] = list[j], list[k] end
		for k = 1, SPOTS do local s = list[k]; local kind = KINDS[s.Position.X > 62 and 4 or rng:NextInteger(1, 3)]; place(newScrap(kind, C(), math.floor((kind[2] + rng:NextInteger(-3, 5)) * RICH[i])), C(s.Position) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)) end end
end
local function startQuota(n)
	quotaN = n; set("QuotaN", n); set("Quota", math.floor(BASE * (1 + GROW * (n - 1)) * crew() / 5) * 5); left = math.max(240, ROUND - 20 * (n - 1)); stock(); R.floor = rng:NextInteger(1, LEVELS); if R.mode == "away" then R.t = rng:NextNumber(16, 30) end
	say("title", "QUOTA " .. n .. "/" .. QUOTAS)
end
local function prompts() local on = phase == "shift"; go.Enabled = phase == "leave" or phase == "climb" or (on and level < LEVELS); go.ActionText = phase == "climb" and "Crank" or phase == "leave" and "Leave" or "Down"; go.HoldDuration = phase == "climb" and 0 or .6; up.Enabled = on and level > 1 end
local function arrive(i)
	level = i; set("Level", i); set("Title", map["L" .. i]:GetAttribute("Title")); for _, l in crumbs do table.clear(l) end; ballora.show(i == 1); foxy.show(i == 2); baby.show(i == 3); freddy.show(false)
	B.mode, B.t = "dance", 0; ballora.put(V(0, 2.25, 70), math.pi); F.mode, F.len, F.t = "count", 22, 22; set("Lane", 999); set("Stage", i == 2 and 22 or -1); if Y.item then place(Y.item, C(map.L3.Home.Position)); Y.item = nil end; Y.mode, Y.t, Y.n, Y.path = "home", 0, 0, nil; baby.put(map.L3.Home.Position, 0)
	scoopT = 0; R.mode, R.t, R.runs = "away", rng:NextNumber(14, 26), 0; for _, s in { ballora, foxy, baby, freddy } do s.hold = 0; s.push("idle") end; applyPower()
end
local function shut() local t0 = os.clock(); while os.clock() - t0 < 3 do local d = false; for _, p in Players:GetPlayers() do d = d or p:GetAttribute("Down") == true end; if not d then break end; task.wait() end   -- never leave with someone pinned mid-jumpscare
	for _, q in living() do if not inCab(q.pos) then q.r.Parent:PivotTo(lift.Spawn.CFrame) end end; doors(false) end
local function open(ph) doors(true); phase = ph; prompts(); say("title", W:GetAttribute("Title")) end
local lost = 0
Run.Heartbeat:Connect(function(dt)
	if phase == "shift" or phase == "leave" then
		local function tick_(s, f) if s.hold > 0 then s.hold -= dt; s.push("catch", s.prey) else f(dt) end end
		if level == 1 then tick_(ballora, balloraTick) elseif level == 2 then tick_(foxy, foxyTick) else tick_(baby, babyTick); scoopTick(dt) end; tick_(freddy, freddyTick)
	elseif phase == "climb" then climbTick(dt) end
	if phase == "shift" or phase == "leave" or phase == "ride" or phase == "climb" then left -= dt; set("TimeLeft", math.max(0, math.ceil(left))) end
	if phase == "ride" or phase == "climb" then lost += dt; if lost > .5 then lost = 0; for _, q in living() do if not inCab(q.pos) then q.r.Parent:PivotTo(lift.Spawn.CFrame) end end end end   -- nobody is left in the shaft
	set("Phase", phase)
end)
local function home(y)                                                   -- every run starts with an empty lift put back at the top, whatever happened to it last time
	say("black", 2.8); task.wait(.3); ready = false; for _, p in Players:GetPlayers() do dropAll(p, V(0, 0, 0)); if p.Character then p.Character:Destroy(); p.Character = nil end end
	hoist.TargetPosition = y; floor.CFrame = C(0, y - .2, -.4); floor.AssemblyLinearVelocity, floor.AssemblyAngularVelocity = V(0, 0, 0), V(0, 0, 0); task.wait(.2)
	ready = true; for _, p in Players:GetPlayers() do task.spawn(spawnIn, p) end; task.wait(.6)
end
local quit = false                                                       -- a developer asked for a fresh run
local function run()
	quit = false
	local from = Run:IsStudio() and W:GetAttribute("TestFrom") or 1; local skip = from > LEVELS   -- Studio only: TestFrom 1-3 picks the first floor, 4 goes straight to the way out
	total, want, K.hits = 0, nil, 0; set("Hits", 0); set("Quotas", QUOTAS); unload(); phase = "wait"; order = { "Lights", "Belts" }
	home(skip and 0 or TOP); startQuota(skip and QUOTAS or 1); arrive(skip and 1 or from)
	if not skip then phase = "ride"; ride(FLOOR[from], 15); open("shift") end
	while not skip do
		task.wait(.1); if quit then return false end
		if phase == "shift" and W:GetAttribute("Banked") >= W:GetAttribute("Quota") then
			total += W:GetAttribute("Banked"); say("sfx", "ding"); unload()
			if quotaN < QUOTAS then startQuota(quotaN + 1) else phase, left = "leave", DAWN; prompts(); say("title", "GET TO THE LIFT"); say("toast", "ALL QUOTAS MET. LEAVE.") end
		end
		if left <= 0 then
			if phase ~= "leave" then return false end
			local n = 0; for _, q in living() do if inCab(q.pos) then n += 1 end end; if n == 0 then return false end; want = "out"   -- out of time: it goes with whoever made it
		end
		if want then local to = want; want = nil
			if to == "out" then phase = "ride"; prompts(); shut(); ride(0, 24); break
			elseif to ~= level then local back = phase; phase = "ride"; prompts(); shut(); ride(FLOOR[to], 14); arrive(to); open(back) end
		end
	end
	ballora.show(false); foxy.show(false); baby.show(false); freddy.show(false); order = {}; applyPower(); set("Stage", -1); set("Lane", 999)
	K.s = ({ ballora, foxy, baby, freddy })[rng:NextInteger(1, 4)]; K.s.show(true); set("Chaser", K.s.m.Name); target, K.y, K.ch, K.tired, K.rang, K.busy, hoist.Speed = 0, -50, 1, false, false, false, 4; phase = "climb"; cabLight(true); prompts(); left = 180; say("toast", "WIND IT UP. LIGHT IT DOWN.")
	while floor.Position.Y < TOP - 1.2 do task.wait(.1); if ((K.hits >= 3 or quit) and not K.busy) or left <= 0 then return false end end
	return true
end
-- jumps for testing: the developers' menu (N5Dev checks who asks) and Studio. ServerStorage.N5Test:Invoke(kind, value, player) answers with a line of text
local WHO = { Ballora = ballora, Foxy = foxy, Baby = baby, Freddy = freddy }
local test = Instance.new("BindableFunction"); test.Name = "N5Test"
test.OnInvoke = function(k, v, p)
	local on, climb = phase == "shift" or phase == "leave", phase == "climb" and not K.busy; p = p or Players:GetPlayers()[1]
	if k == "restart" then quit = true; return "RESTARTING" elseif k == "left" and (on or climb) then left = v; return "TIME SET" end
	if k == "fill" and phase == "shift" then
		for pass = 1, 2 do for m in table.clone(onFloor) do                   -- this floor's scrap first, then the others'
			if bank() >= W:GetAttribute("Quota") then break end; if pass == 1 and math.abs(m:GetPivot().Position.Y - FLOOR[level]) > 20 then continue end
			onFloor[m] = nil; m.PrimaryPart.Glint.Enabled = false; table.insert(loaded, attach(m, floor, slot(#loaded + 1), lift)) end end
		return "QUOTA FILLED"
	elseif k == "go" and on then if v == level then return "ALREADY HERE" end; want = v; return v == "out" and "LEAVING" or "GOING TO FLOOR " .. v
	elseif k == "freddy" and on then R.floor, R.mode, R.t = level, "away", 0; return "FREDDY IS COMING"
	elseif k == "catch" and on then
		local s, q = WHO[v], root(p); if not q or p:GetAttribute("Down") then return "WAIT A SECOND" end
		s.show(true); s.put(q.Position * V(1, 0, 1) + V(0, FLOOR[level], 0) + q.CFrame.LookVector * V(1, 0, 1) * 5); catch(s, p, true)
		local here = (s == ballora and level == 1) or (s == foxy and level == 2) or (s == baby and level == 3); if not here then task.delay(2.3, s.show, false) end; return string.upper(v)
	elseif k == "chaser" and climb then K.s.show(false); K.s = WHO[v]; K.s.show(true); set("Chaser", v); return string.upper(v)
	elseif k == "crank" and climb then crank(v or 1); return "CRANK" elseif k == "near" and climb then K.y = floor.Position.Y - (v or 2); return "NEAR" end
	return (k == "chaser") and "ONLY ON THE WAY OUT" or "NOT NOW"
end
test.Parent = game.ServerStorage
repeat task.wait(.5) until #Players:GetPlayers() > 0
while true do
	local ok = run(); phase = ok and "clear" or "fail"; set("Phase", phase); K.busy = false; prompts(); cabLight(false); if K.s then K.s.show(false) end
	say("title", ok and "SHIFT DONE" or "SHIFT FAILED"); say("toast", "$" .. total .. " BANKED"); task.wait(6)
end

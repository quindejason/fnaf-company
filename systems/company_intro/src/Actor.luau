--!strict
-- CompanyIntro.Actor: turns AnimData's controls (what he looks at, where each wrist is, how far he leans) into a pose.
-- Same maths as blender/actor.py, so what was approved in Blender is what plays. All in the set's own space.
local Data = require(script.Parent:WaitForChild("AnimData")) :: any
local P: { [string]: Vector3 } = Data.Pivot
local K = Data.Keys
local Actor = {}
Actor.End = Data.End

local rad = math.rad
local function ease(k: string, x: number): number
	if k == "l" then return x end
	if k == "i" then return x * x * x end
	if k == "o" then return 1 - (1 - x) ^ 3 end
	if k == "b" then
		local y = x - 1
		return 1 + 2.5 * y * y * y + 1.5 * y * y
	end
	return x * x * x * (x * (6 * x - 15) + 10)
end
local function span(keys: { any }, t: number): (any, any, number)
	local a, b = keys[1], keys[1]
	for i = 1, #keys do
		if keys[i][1] <= t then a, b = keys[i], keys[i + 1] or keys[i] else break end
	end
	local x = if b[1] <= a[1] then 0 else math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1)
	local e = b[#b]
	return a, b, ease(if type(e) == "string" then e else "s", x)
end
local function num(ch: string, t: number): number
	local a, b, f = span(K[ch], t)
	return a[2] + (b[2] - a[2]) * f
end
local function vec(ch: string, t: number): Vector3
	local a, b, f = span(K[ch], t)
	return a[2] + (b[2] - a[2]) * f
end
local function basis(a: Vector3, n: Vector3): CFrame
	a = a.Unit
	n = (n - a * n:Dot(a)).Unit
	return CFrame.fromMatrix(Vector3.zero, a, n, a:Cross(n))
end

-- t = acting time, life = a clock that never stops (breathing), talk = -1..1 while a line is being said
function Actor.solve(t: number, life: number, talk: number): { [string]: CFrame }
	local J: { [string]: CFrame } = {}
	local breath = math.sin(life * 1.9)
	J.Root = CFrame.new(P.Root) * CFrame.Angles(0, rad(num("yaw", t) + math.sin(life * 0.43) * 0.7), 0)
	J.Torso = J.Root * CFrame.new(P.Torso - P.Root + Vector3.new(0, breath * 0.012, 0)) * CFrame.Angles(0, rad(num("twist", t)), 0)
		* CFrame.Angles(rad(num("lean", t) + breath * 0.5), 0, 0) * CFrame.Angles(0, 0, rad(num("side", t)))
	local neck = J.Torso * CFrame.new(P.Head - P.Torso)
	local d = neck:VectorToObjectSpace(vec("look", t) - neck.Position - Vector3.new(0, 0.6, 0))
	local yaw = math.clamp(math.deg(math.atan2(d.X, d.Z)), -78, 78)
	local pitch = math.clamp(-math.deg(math.atan2(d.Y, math.sqrt(d.X * d.X + d.Z * d.Z))), -28, 30)
	J.Head = neck * CFrame.Angles(0, rad(yaw + math.sin(life * 0.61) * 0.8), 0)
		* CFrame.Angles(rad(pitch + num("nod", t) + talk * 2.6 - breath * 0.4), 0, 0) * CFrame.Angles(0, 0, rad(num("tilt", t) + talk * 0.9))

	for _, s in { "L", "R" } do
		local up, lo, ha = P["Upper" .. s], P["Lower" .. s], P["Hand" .. s]
		local u0, l0 = lo - up, ha - lo
		local n0 = u0:Cross(l0)
		local S = (J.Torso * CFrame.new(up - P.Torso)).Position
		local function at(k: any): (Vector3, Vector3)
			local p = if k[2] == "World" then k[3] else J[k[2]] * k[3]
			return p, J.Torso:VectorToWorldSpace(k[4])
		end
		local a, b, f = span(K["hand" .. s], t)
		local pa, ea = at(a)
		local pb, eb = at(b)
		local g = math.clamp(f, 0, 1)
		local lift = if type(b[5]) == "number" then b[5] * math.sin(math.pi * g) else 0
		local W = pa + (pb - pa) * f + Vector3.new(0, lift, 0)
		local pole = ea:Lerp(eb, g)
		local A, L = u0.Magnitude, l0.Magnitude
		local D = math.clamp((W - S).Magnitude, math.abs(A - L) + 0.12, A + L - 0.01)
		local dir = (W - S).Unit
		W = S + dir * D
		local c = (A * A + D * D - L * L) / (2 * A * D)
		local p = (pole - dir * pole:Dot(dir)).Unit
		local E = S + dir * (A * c) + p * (A * math.sqrt(math.max(0, 1 - c * c)))
		local n = (E - S):Cross(W - E)
		if n.Magnitude < 1e-4 then n = p:Cross(dir) end
		local Rl = basis(W - E, n) * basis(l0, n0):Inverse()
		J["Upper" .. s] = CFrame.new(S) * basis(E - S, n) * basis(u0, n0):Inverse()
		J["Lower" .. s] = CFrame.new(E) * Rl
		J["Hand" .. s] = CFrame.new(W) * Rl
	end

	local function phone(k: any): CFrame
		if k[2] == "hand" then return J.HandL * Data.Grip end
		if k[2] == "ear" then return J.Head * CFrame.new(-P.Head) * Data.Ear end
		return Data.Cradle
	end
	local a, b, f = span(K.phone, t)
	J.Phone = phone(a):Lerp(phone(b), f)
	return J
end

---------------------------------------------------------------- the avatar in the set
local HANDS = { LeftHand = "HandL", RightHand = "HandR" }

local function part(props: { [string]: any }, parent: Instance): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in props do (p :: any)[k] = v end
	p.Parent = parent
	return p
end

-- a proper handset: rounded handle, two cups, a cord down to the phone, and his fingers closed round it
local function handset(set: Instance, add: (BasePart, string, CFrame) -> ()): (BasePart, BasePart)
	local black, pad = Color3.fromRGB(24, 23, 27), Color3.fromRGB(58, 58, 66)
	local turn = CFrame.Angles(0, 0, math.pi / 2)
	local function piece(size: Vector3, at: CFrame, color: Color3, shape: Enum.PartType?): Part
		local p = part({ Name = "Handset", Size = size, Color = color, Material = Enum.Material.SmoothPlastic, Reflectance = 0.04, Shape = shape or Enum.PartType.Block }, set)
		add(p, "Phone", at)
		return p
	end
	local bar = piece(Vector3.new(0.86, 0.17, 0.22), CFrame.new(0, 0.1, 0), black)
	for _, s in { -1, 1 } do
		piece(Vector3.new(0.17, 0.22, 0.22), CFrame.new(s * 0.44, 0.06, 0) * CFrame.Angles(0, 0, s * -0.6), black)
		piece(Vector3.new(0.22, 0.42, 0.42), CFrame.new(s * 0.47, -0.04, 0) * turn, black, Enum.PartType.Cylinder)
		piece(Vector3.new(0.06, 0.32, 0.32), CFrame.new(s * 0.47, -0.17, 0) * turn, pad, Enum.PartType.Cylinder)
	end
	local plug = piece(Vector3.new(0.12, 0.09, 0.09), CFrame.new(-0.62, 0.02, 0) * CFrame.Angles(0, 0, 0.5), black)
	return bar, plug
end

function Actor.bind(set: Model, origin: CFrame): (number, number, number) -> { [string]: CFrame }
	local parts: { { part: BasePart, joint: string, offset: CFrame } } = {}
	local function add(p: BasePart, joint: string, offset: CFrame)
		table.insert(parts, { part = p, joint = joint, offset = offset })
	end
	for _, d in set:GetDescendants() do
		if d:IsA("BasePart") then
			local j = d:GetAttribute("Joint") or (d.Name == "BossChair" and "Root")
			if j then
				if string.sub(d.Name, 1, 5) == "Phone" then
					d:Destroy() -- the old receiver, which rode his forearm
				else
					local joint = HANDS[d.Name] or j :: string
					add(d, joint, CFrame.new(-P[joint]) * origin:ToObjectSpace(d.CFrame))
				end
			end
		end
	end
	local _, plug = handset(set, add)
	local skin = (set:FindFirstChild("LeftHand", true) :: BasePart).Color
	local fingers = {}
	for i = 0, 2 do
		local p = part({ Name = "Finger", Size = Vector3.new(0.17, 0.3, 0.32), Color = skin, Material = Enum.Material.SmoothPlastic }, set)
		add(p, "Phone", CFrame.new(-0.2 + i * 0.19, 0.09, 0.02))
		table.insert(fingers, p)
	end
	-- the cord: a rope that hangs by itself
	local base = set:FindFirstChild("Phone") :: BasePart
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Parent, a1.Parent = plug, base
	a1.WorldPosition = origin * Vector3.new(2.62, 3.3, -3.2)
	local cord = Instance.new("RopeConstraint")
	cord.Attachment0, cord.Attachment1 = a0, a1
	cord.Length, cord.Thickness, cord.Visible = 3.4, 0.06, true
	cord.Color = BrickColor.new("Really black")
	cord.Parent = base

	return function(t: number, life: number, talk: number)
		local J = Actor.solve(t, life, talk)
		for _, e in parts do
			e.part.CFrame = origin * J[e.joint] * e.offset
		end
		local held = t < 8.2
		for _, p in fingers do p.LocalTransparencyModifier = if held then 0 else 1 end
		cord.Length = if held then 3.4 else 1.2
		return J
	end
end

return Actor

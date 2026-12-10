--!strict
-- FriendlyFreddyAnimator (ReplicatedStorage ModuleScript; the SAME file in Nights 1-3). u97, 10 Dec 2026, Stark's Claude
-- (Friendly Animatronic thread).
-- Procedural animation for the Friendly Freddy companion: the Glamrock Freddy rig in ReplicatedStorage.FriendlyFreddy
-- (one skinned MeshPart + bones under RootPart; faces -Z; pivot at his feet; 10.17 studs tall). FriendlyFreddyClient
-- makes one per companion and calls :update every frame. Only Bone.Transform is written (client side, nothing replicates).
--
-- Rotations are written in HIS model axes at the bone's rest pose (X = his right, Y = up, -Z = forward), and a child turns
-- with its parent (Transform = rest^-1 * R * rest):
--     X rot + : legs / arms swing forward, torso / head tip BACK.  Y rot + : turn to his left.  Z rot + : roll to his left
--     (so a hanging RIGHT arm goes out sideways with Z +, the left arm with Z -).
-- Legs: two-bone IK in the side plane, so the feet plant and step at the speed he really moves, and crouches bend the knees.
-- Punch: a two-bone IK drives his right fist (R_MiddleA knuckle) onto the target point (the enemy's head as THIS client
-- draws it) at the impact frame; if it is a little out of reach he lunges the extra distance, so the fist always connects.
-- Standing still (Stark, 10 Dec 2026: "the idle animations from the lobby glamrock freddy"): the Lobby's idle life
-- (StarterPlayerScripts.GlamrockLife + ReplicatedStorage.GlamrockPoses there, u98) on top of his stance: arm sway, a slow
-- weight shift, in 60 % of 11 s slots one gesture 3.2 s long (looks at his claws, stretch, ta-da, looks back, shrug),
-- glances around, blinks (upper eyelids) and ear flicks. Same numbers and timing as the Lobby, all from
-- workspace:GetServerTimeNow(), so every screen sees the same moves. The Lobby's angles are radians about his own
-- (side, forward, up) axes; G3() turns them into this file's model-space rotations (side = X, forward = -Z, up = Y).
local Anim = {}
Anim.__index = Anim

local rad, sin, cos, clamp, abs, exp, sqrt = math.rad, math.sin, math.cos, math.clamp, math.abs, math.exp, math.sqrt
local TAU = math.pi * 2
local function A(x: number, y: number, z: number): CFrame return CFrame.Angles(rad(x), rad(y), rad(z)) end
local function ease(t: number): number t = clamp(t, 0, 1); return t * t * (3 - 2 * t) end
local function easeOut(t: number): number t = clamp(t, 0, 1); return 1 - (1 - t) * (1 - t) end
local function damp(c: number, t: number, k: number, dt: number): number return c + (t - c) * (1 - exp(-k * dt)) end
local function rotTo(a: Vector3, b: Vector3): CFrame
	local c, d = a:Cross(b), a:Dot(b)
	if c.Magnitude < 1e-6 then
		if d > 0 then return CFrame.identity end
		local p = if abs(a.X) < 0.9 then Vector3.xAxis else Vector3.yAxis
		return CFrame.fromAxisAngle(a:Cross(p).Unit, math.pi)
	end
	return CFrame.fromAxisAngle(c.Unit, math.atan2(c.Magnitude, d))
end

-- the Lobby's GlamrockPoses angles (radians; side +: arm forward-up / head up / lean back, fwd +: left arm out, up +: turn
-- left), composed in the same order (up, side, forward), as a model-space rotation for :set
local function G3(side: number, fwd: number, up: number): CFrame
	return CFrame.Angles(0, up, 0) * CFrame.Angles(side, 0, 0) * CFrame.Angles(0, 0, -fwd)
end
local function hash(n: number): number
	local x = sin(n * 12.9898 + 78.233) * 43758.5453
	return x - math.floor(x)
end
-- 0 -> 1 -> 0 over dur seconds, easing in and out over `fade`
local function env(t: number, dur: number, fade: number): number
	if t <= 0 or t >= dur then return 0 end
	return ease(math.min(t / fade, (dur - t) / fade))
end
-- the Lobby Glamrock's idle gestures (GlamrockPoses.idleGestures, in its idleOrder so the same slot picks the same one)
local IDLE_SLOT = 11
local IDLE_GESTURES: { { [string]: number } } = {
	{ lShFwd = 0.2, lShOut = 0.05, lEl = 1.35, lElOut = -0.7, headPitch = -0.55, headYaw = 0.35, spineYaw = 0.08 },  -- looks at his claws
	{ rShOut = 0.55, lShOut = 0.55, rEl = 0.35, lEl = 0.35, spinePitch = 0.1, headPitch = 0.25, jaw = 0.18 },         -- stretch
	{ rShFwd = 0.55, rShOut = 0.45, rEl = 1.2, headRoll = 0.12, headYaw = -0.2, jaw = 0.1 },                           -- ta-da
	{ spineYaw = 0.3, headYaw = 0.75, neckYaw = 0.15, lShOut = 0.08 },                                                 -- looks back
	{ rShOut = 0.2, lShOut = 0.2, rEl = 0.9, lEl = 0.9, rShFwd = 0.15, lShFwd = 0.15, headRoll = -0.15 },             -- shrug
}

export type Params = {
	speed: number,          -- studs/s he is really moving
	turn: number,           -- his yaw rate, rad/s (turning on the spot shuffles the feet)
	look: Vector3?,         -- world point his head turns to
	action: string?,        -- "windup" | "strike" | "recover" | "wave" | "power" | "bye" | "cheer"
	actionT: number?,       -- seconds into that action
	style: string?,         -- punch style: "jab" | "hammer" | "uppercut"
	target: Vector3?,       -- punch: world point the fist lands on
}

type Pose = { [string]: CFrame }

function Anim.new(model: Model)
	local self = setmetatable({}, Anim) :: any
	self.model = model
	self.root = model.PrimaryPart or model:FindFirstChild("RootPart") :: BasePart
	self.b = {} :: { [string]: Bone }
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Bone") then self.b[d.Name] = d; d.Transform = CFrame.identity end
	end
	-- rest data, measured now (the rig must be at its full size and rest pose when this is called)
	local piv = self.root.CFrame
	self.rest = {} :: { [string]: CFrame }
	self.restPos = {} :: { [string]: Vector3 }
	for n, b in pairs(self.b) do
		local m = piv:ToObjectSpace(b.WorldCFrame)
		self.rest[n] = m.Rotation
		self.restPos[n] = m.Position
	end
	self.fullScale = model:GetScale()
	local function len(child: string): number local b = self.b[child]; return b and b.CFrame.Position.Magnitude or 2 end
	self.thigh0, self.shin0 = len("L_Knee_jnt"), len("L_Ankle_jnt")
	self.hipY0 = (self.restPos.L_UpperLeg_jnt or Vector3.new(0, 4.98, 0)).Y
	self.ankleY0 = (self.restPos.L_Ankle_jnt or Vector3.new(0, 0.74, 0)).Y
	-- finger curl axes (the knuckle line, pinky -> index) in model space
	self.curlAxis = {}
	for _, side in ipairs({ "L", "R" }) do
		local p, i = self.restPos[side .. "_PinkyA_jnt"], self.restPos[side .. "_IndexA_jnt"]
		self.curlAxis[side] = if p and i then (i - p).Unit else Vector3.zAxis
	end
	self.phase, self.walkK, self.runK = 0, 0, 0
	self.lookYaw, self.lookPitch = 0, 0
	self.idleK = 0                 -- 0..1: standing still with nothing to do (the Lobby idle layer)
	self.lastStepL, self.lastStepR = false, false
	self.stepped = nil :: string?   -- "L" / "R" on the frame a foot lands (the client plays the footstep)
	self.t = 0
	self.actW = 0
	self.lastAct = nil :: Pose?
	self.ikW = 0
	return self
end

function Anim:reset()
	for _, b in pairs(self.b) do b.Transform = CFrame.identity end
end

-- world CFrame of a bone with the Transforms currently set on it and its parents
function Anim:world(b: Instance): CFrame
	local chain = {}
	local x: Instance? = b
	while x and x:IsA("Bone") do table.insert(chain, x); x = x.Parent end
	local cf = if x and x:IsA("BasePart") then x.CFrame else self.root.CFrame
	for i = #chain, 1, -1 do local bb = chain[i] :: Bone; cf = cf * bb.CFrame * bb.Transform end
	return cf
end

-- the rest-aligned model rotation R (plus a model-space offset for Root_jnt) as the bone's Transform
function Anim:set(name: string, R: CFrame, off: Vector3?)
	local b = self.b[name]
	local r = self.rest[name]
	if not (b and r) then return end
	if off then
		b.Transform = r:Inverse() * (CFrame.new(off) * R.Rotation) * r
	else
		b.Transform = r:Inverse() * R.Rotation * r
	end
end

-- two-bone leg IK in the side plane: f = foot forward of the hip, h = hip height above the ankle (both in studs)
local function legAngles(f: number, h: number, l1: number, l2: number): (number, number)
	local D = clamp(sqrt(f * f + h * h), 0.3, l1 + l2 - 1e-3)
	local knee = math.pi - math.acos(clamp((l1 * l1 + l2 * l2 - D * D) / (2 * l1 * l2), -1, 1))
	local thigh = math.atan2(f, h) + math.acos(clamp((l1 * l1 + D * D - l2 * l2) / (2 * l1 * D), -1, 1))
	return thigh, knee
end

-- right (or left) fist onto a world point: shoulder + elbow transforms from a two-bone IK, blended in by k.
-- pole: world direction the elbow points to.
function Anim:armIK(side: string, target: Vector3, pole: Vector3, k: number)
	if k <= 0.001 then return end
	local sh, el = self.b[side .. "_Shoulder_jnt"], self.b[side .. "_Elbow_jnt"]
	local wr, kn = self.b[side .. "_Wrist_jnt"], self.b[side .. "_MiddleA_jnt"]
	if not (sh and el and wr and kn) then return end
	local Q = self:world(sh.Parent :: Instance) * sh.CFrame      -- the shoulder's frame with no Transform
	local S = Q.Position
	local eL = el.CFrame.Position                                 -- elbow, in the shoulder's frame
	local kL = (wr.CFrame * kn.CFrame).Position                   -- knuckle, in the elbow's frame
	local a, c = eL.Magnitude, kL.Magnitude
	local d = target - S
	if d.Magnitude < 1e-3 then return end
	local L = clamp(d.Magnitude, abs(a - c) + 0.05, a + c - 0.02)
	local dn = d.Unit
	local cosA = clamp((a * a + L * L - c * c) / (2 * a * L), -1, 1)
	local sinA = sqrt(1 - cosA * cosA)
	local pp = pole - dn * pole:Dot(dn)
	if pp.Magnitude < 1e-3 then pp = Vector3.yAxis:Cross(dn) end
	pp = pp.Unit
	local u = dn * cosA + pp * sinA                               -- upper arm direction
	local E = S + u * a
	local f = ((S + dn * L) - E).Unit                             -- forearm (to the knuckle)
	local TS = rotTo(eL.Unit, Q:VectorToObjectSpace(u))
	local Qe = Q * TS * el.CFrame
	local TE = rotTo(kL.Unit, Qe:VectorToObjectSpace(f))
	sh.Transform = sh.Transform:Lerp(TS, k)
	el.Transform = el.Transform:Lerp(TE, k)
end

-- how far the shoulder is from a world point now (for the lunge)
function Anim:reachGap(side: string, target: Vector3): number
	local sh, el = self.b[side .. "_Shoulder_jnt"], self.b[side .. "_Elbow_jnt"]
	local wr, kn = self.b[side .. "_Wrist_jnt"], self.b[side .. "_MiddleA_jnt"]
	if not (sh and el and wr and kn) then return 0 end
	local S = (self:world(sh.Parent :: Instance) * sh.CFrame).Position
	local reach = el.CFrame.Position.Magnitude + (wr.CFrame * kn.CFrame).Position.Magnitude - 0.08
	return (target - S).Magnitude - reach
end

-- curl a hand's fingers into a fist (k 0..1)
function Anim:curl(side: string, k: number)
	local ax = self.curlAxis[side]
	local sgn = if side == "R" then 1 else -1
	for _, f in ipairs({ "Index", "Middle", "Pinky" }) do
		local a, b = side .. "_" .. f .. "A_jnt", side .. "_" .. f .. "B_jnt"
		if self.b[a] then self:set(a, CFrame.fromAxisAngle(ax, rad(78) * k * sgn)) end
		if self.b[b] then self:set(b, CFrame.fromAxisAngle(ax, rad(95) * k * sgn)) end
	end
	local th = side .. "_ThumbA_jnt"
	if self.b[th] then self:set(th, CFrame.fromAxisAngle(ax, rad(35) * k * sgn) * CFrame.Angles(0, rad(25) * k * sgn, 0)) end
end

local function blendPose(a: Pose, b: Pose, k: number): Pose
	if k <= 0.001 then return a end
	local out: Pose = {}
	for n, cf in pairs(a) do out[n] = cf end
	for n, cf in pairs(b) do out[n] = (a[n] or CFrame.identity):Lerp(cf, k) end
	return out
end

---------------------------------------------------------------------------------------------------------- actions
-- every action pose is a full table of rest-aligned rotations; "Root" carries the hip offset (studs, full size) and
-- "FootL"/"FootR" (as CFrame.new(forward, lift, 0)) the feet; the legs are solved from those.
local function windupPose(style: string, k: number): Pose
	local P: Pose = {}
	if style == "hammer" then
		P.Root = CFrame.new(0, -0.25 * k, 0.25 * k)
		P.Spine_jnt = A(10 * k, -8 * k, 0); P.Spine1_jnt = A(6 * k, -6 * k, 0)
		P.R_Shoulder_jnt = A(150 * k, 0, 25 * k); P.R_Elbow_jnt = A(50 * k, 0, 0)
		P.L_Shoulder_jnt = A(45 * k, 0, -12 * k); P.L_Elbow_jnt = A(60 * k, 0, 0)
		P.FootL = CFrame.new(0.9 * k, 0, 0); P.FootR = CFrame.new(-0.7 * k, 0, 0)
	elseif style == "uppercut" then
		P.Root = CFrame.new(0, -1.15 * k, 0.15 * k)
		P.Spine_jnt = A(-14 * k, -22 * k, 0); P.Spine1_jnt = A(-6 * k, -10 * k, 0)
		P.R_Shoulder_jnt = A(-28 * k, 0, 18 * k); P.R_Elbow_jnt = A(85 * k, 0, 0)
		P.L_Shoulder_jnt = A(55 * k, 10 * k, -10 * k); P.L_Elbow_jnt = A(80 * k, 0, 0)
		P.FootL = CFrame.new(1.0 * k, 0, 0); P.FootR = CFrame.new(-0.9 * k, 0, 0)
	else -- jab / hook
		P.Root = CFrame.new(0, -0.4 * k, 0.2 * k)
		P.Spine_jnt = A(4 * k, -16 * k, 0); P.Spine1_jnt = A(2 * k, -12 * k, 0)
		P.R_Shoulder_jnt = A(-42 * k, 0, 28 * k); P.R_Elbow_jnt = A(118 * k, 0, 0)
		P.L_Shoulder_jnt = A(62 * k, 14 * k, -10 * k); P.L_Elbow_jnt = A(78 * k, 0, 0)
		P.FootL = CFrame.new(1.1 * k, 0, 0); P.FootR = CFrame.new(-0.9 * k, 0, 0)
	end
	P.Neck_jnt = A(-6 * k, 0, 0); P.Jaw_jnt = A(0, 0, 0)
	return P
end

local function strikePose(style: string): Pose
	local P: Pose = {}
	if style == "hammer" then
		P.Root = CFrame.new(0, -1.25, -0.45)
		P.Spine_jnt = A(-30, 8, 0); P.Spine1_jnt = A(-14, 4, 0)
		P.L_Shoulder_jnt = A(30, 0, -18); P.L_Elbow_jnt = A(70, 0, 0)
		P.FootL = CFrame.new(1.7, 0, 0); P.FootR = CFrame.new(-1.3, 0, 0)
	elseif style == "uppercut" then
		P.Root = CFrame.new(0, 1.15, -0.35)
		P.Spine_jnt = A(10, 20, 0); P.Spine1_jnt = A(6, 10, 0)
		P.L_Shoulder_jnt = A(20, 0, -25); P.L_Elbow_jnt = A(60, 0, 0)
		P.FootL = CFrame.new(0.5, 0.5, 0); P.FootR = CFrame.new(-0.4, 0.3, 0)
	else
		P.Root = CFrame.new(0, -0.5, -0.55)
		P.Spine_jnt = A(-8, 22, 0); P.Spine1_jnt = A(-4, 12, 0)
		P.L_Shoulder_jnt = A(28, 0, -14); P.L_Elbow_jnt = A(100, 0, 0)
		P.FootL = CFrame.new(1.55, 0, 0); P.FootR = CFrame.new(-1.05, 0, 0)
	end
	P.Neck_jnt = A(-4, 0, 0)
	P.Jaw_jnt = A(0, 0, 0)
	return P
end

-- arms up, a friendly wave with the right hand (t seconds in)
local function wavePose(t: number, k: number): Pose
	local w = sin(t * 9)
	return {
		R_Shoulder_jnt = A(18 * k, 0, 150 * k), R_Elbow_jnt = A(10 * k, 0, (30 + 28 * w) * k),
		L_Shoulder_jnt = A(6 * k, 0, -6 * k), Spine1_jnt = A(-2 * k, 6 * k, -4 * k),
		Head_jnt = A(4 * k, 6 * k, 10 * k * (0.6 + 0.4 * sin(t * 4.5))),
		Root = CFrame.new(0, -0.08 * k, 0),
	}
end

-- powering on at the end of the growth: slumped, the head comes up, a little happy bounce
local function powerPose(t: number): Pose
	local u = ease(t / 0.55)
	local bounce = if t > 0.5 then sin(clamp((t - 0.5) / 0.4, 0, 1) * math.pi) else 0
	return {
		Spine_jnt = A(-22 * (1 - u), 0, 0), Spine1_jnt = A(-10 * (1 - u), 0, 0),
		Neck_jnt = A(-26 * (1 - u), 0, 0), Head_jnt = A(-10 * (1 - u) + 6 * bounce, 0, 0),
		L_Shoulder_jnt = A(8 * (1 - u) + 20 * bounce, 0, -14 * bounce), R_Shoulder_jnt = A(8 * (1 - u) + 20 * bounce, 0, 14 * bounce),
		L_Elbow_jnt = A(40 * bounce, 0, 0), R_Elbow_jnt = A(40 * bounce, 0, 0),
		Root = CFrame.new(0, -0.45 * (1 - u) + 0.35 * bounce, 0),
		Jaw_jnt = A(-12 * bounce, 0, 0),
	}
end

-- both arms up: a cheer (after a knockout)
local function cheerPose(t: number, k: number): Pose
	local pump = sin(t * 10) * 0.5 + 0.5
	return {
		R_Shoulder_jnt = A(30 * k, 0, (120 + 25 * pump) * k), R_Elbow_jnt = A(0, 0, 40 * k),
		L_Shoulder_jnt = A(30 * k, 0, -(120 + 25 * pump) * k), L_Elbow_jnt = A(0, 0, -40 * k),
		Spine_jnt = A(6 * k, 0, 0), Head_jnt = A(10 * k, 0, 0), Jaw_jnt = A(-14 * k, 0, 0),
		Root = CFrame.new(0, 0.25 * pump * k, 0),
	}
end

---------------------------------------------------------------------------------------------------------- update
function Anim:update(dt: number, p: Params)
	dt = math.min(dt, 0.1)
	self.t += dt
	local s = self.model:GetScale() / self.fullScale             -- he grows from an action figure
	local t = self.t
	local speed = p.speed or 0
	local moveSpeed = math.max(speed, abs(p.turn or 0) * 2.4)   -- turning on the spot shuffles the feet
	self.walkK = damp(self.walkK, clamp(moveSpeed / (3 * s), 0, 1), 7, dt)
	self.runK = damp(self.runK, clamp((speed / s - 10) / 7, 0, 1), 4, dt)
	local walkK, runK = self.walkK, self.runK
	local cycleLen = (6.4 + 4.0 * runK) * s
	local duty = 0.6 - 0.2 * runK
	if moveSpeed > 0.15 then self.phase = (self.phase + dt * moveSpeed / cycleLen) % 1 end
	local ph = self.phase

	------------------------------------------------------------------ locomotion
	local P: Pose = {}
	local stride = duty * (6.4 + 4.0 * runK) * walkK              -- full-size studs
	local lift = (0.5 + 0.55 * runK) * walkK
	local T = workspace:GetServerTimeNow()                       -- idle timing: the same on every screen
	local breathe = sin(T * 1.7)
	local c2 = cos(ph * TAU)
	local bob = walkK * (0.08 + 0.12 * runK) * (0.5 + 0.5 * cos(ph * 2 * TAU))
	P.Root = CFrame.new(0, -(0.1 + 0.28 * walkK + 0.22 * runK) - bob + breathe * 0.015, 0)
		* A(0, sin(ph * TAU) * 3 * walkK, sin(ph * TAU) * 2.2 * walkK)
	P.Spine_jnt = A(-(2 + 10 * runK) * walkK + breathe * 0.6, -sin(ph * TAU) * 4 * walkK, 0)
	P.Spine1_jnt = A(breathe * 0.9 - 3 * runK * walkK, -sin(ph * TAU) * 3 * walkK, 0)
	local arm = (13 + 24 * runK) * walkK
	P.R_Shoulder_jnt = A(arm * c2 + 3, 0, 3 + breathe * 0.5)
	P.L_Shoulder_jnt = A(-arm * c2 + 3, 0, -3 - breathe * 0.5)
	P.R_Elbow_jnt = A(10 + 55 * runK * walkK + math.max(0, c2) * 16 * walkK, 0, 0)
	P.L_Elbow_jnt = A(10 + 55 * runK * walkK + math.max(0, -c2) * 16 * walkK, 0, 0)
	P.Neck_jnt = A((3 + 6 * runK) * walkK, 0, 0)
	P.Jaw_jnt = CFrame.identity                                   -- (always written, so nothing is left half open)
	-- feet: planted during the stance (sliding back at his real speed), an arc through the swing
	local function foot(u: number): (number, number)
		if u < duty then return stride * (0.5 - u / duty), 0 end
		local w = (u - duty) / (1 - duty)
		return stride * (-0.5 + ease(w)), lift * sin(w * math.pi)
	end
	local fL, yL = foot(ph)
	local fR, yR = foot((ph + 0.5) % 1)
	P.FootL = CFrame.new(fL, yL, 0)
	P.FootR = CFrame.new(fR, yR, 0)
	-- footsteps: a foot lands
	local downL, downR = ph < duty, ((ph + 0.5) % 1) < duty
	self.stepped = nil
	if walkK > 0.25 then
		if downL and not self.lastStepL then self.stepped = "L" end
		if downR and not self.lastStepR then self.stepped = "R" end
	end
	self.lastStepL, self.lastStepR = downL, downR
	-- ears bounce on the steps (and flick now and then: the idle layer below)
	P.L_Ear_jnt = A(0, 0, -(sin(ph * 2 * TAU) * 4 * walkK))
	P.R_Ear_jnt = A(0, 0, sin(ph * 2 * TAU) * 4 * walkK)

	------------------------------------------------------------------ standing still: the Lobby Glamrock's idle life
	local idleGoal = if p.action == nil and moveSpeed < 0.6 and s > 0.95 then 1 else 0
	self.idleK = damp(self.idleK, idleGoal, if idleGoal > self.idleK then 2.5 else 8, dt)
	local iK = self.idleK
	local q: { [string]: number } = {}
	local function add(k: string, v: number) q[k] = (q[k] or 0) + v end
	local gestureW = 0
	if iK > 0.002 then
		-- arm sway and a slow weight shift (GlamrockLife; its breathing is the `breathe` above)
		add("rShFwd", sin(T * 0.9) * 0.035 * iK); add("lShFwd", sin(T * 0.9 + 1.7) * 0.035 * iK)
		add("rEl", sin(T * 0.7) * 0.05 * iK); add("lEl", sin(T * 0.7 + 2) * 0.05 * iK)
		local ws = sin(T * TAU / 9)
		add("rootRoll", ws * 0.035 * iK); add("spineRoll", -ws * 0.02 * iK); add("headRoll", ws * 0.03 * iK)
		-- a gesture: each 11 s slot has a 60 % chance of one, 3.2 s long, starting 3 s into the slot
		local slot = math.floor(T / IDLE_SLOT)
		if hash(slot) < 0.6 then
			local g = IDLE_GESTURES[1 + math.floor(hash(slot + 0.5) * #IDLE_GESTURES)]
			gestureW = env(T - slot * IDLE_SLOT - 3, 3.2, 0.6) * iK
			if gestureW > 0 then for k, v in pairs(g) do add(k, v * gestureW) end end
		end
	end
	-- blinks (about every 3.3 s) and ear flicks (about every 6.5 s), standing or walking
	local bs = math.floor(T / 3.3)
	local bt = T - bs * 3.3 - hash(bs + 606) * 2.8
	local blink = if bt > 0 and bt < 0.16 then sin(math.pi * bt / 0.16) else 0
	local es = math.floor(T / 6.5)
	local et = T - es * 6.5 - hash(es + 707) * 4
	if et > 0 and et < 0.35 then
		local fl = sin(math.pi * et / 0.35) * 0.25
		if hash(es + 808) < 0.5 then add("earL", fl) else add("earR", fl) end
	end

	------------------------------------------------------------------ action overlay
	local act, at, style = p.action, p.actionT or 0, p.style or "jab"
	local ACT: Pose? = nil
	local actK = 0
	local ik = 0
	local fist = 0
	local lunge = 0
	if act == "windup" then
		local k = easeOut(at / 0.42)
		ACT = windupPose(style, 1)
		actK = k
		fist = k
		-- a tiny tremble at the top of the wind-up
		if at > 0.35 then ACT.Spine1_jnt = (ACT.Spine1_jnt or CFrame.identity) * A(sin(t * 60) * 0.8, 0, 0) end
	elseif act == "strike" then
		-- 0-0.18 s: the blow, speeding up into the head (the server's hit lands at 0.18); 0.18-0.36 on the head;
		-- 0.36-0.9 back to normal. (Seen from another player the strike arrives a little late, so the start is skipped.)
		local u = clamp(at / 0.18, 0, 1)
		local hit = u * u
		local back = ease((at - 0.36) / 0.54)
		ACT = blendPose(windupPose(style, 1), strikePose(style), hit)
		actK = 1 - back
		ik = hit * (1 - ease((at - 0.34) / 0.3))
		fist = 1 - back
		lunge = 1 - back
	elseif act == "recover" then
		-- a wind-up called off (it got away): the arm comes back down
		ACT = windupPose(style, 1)
		actK = 1 - ease(at / 0.4)
		fist = actK
	elseif act == "wave" or act == "bye" then
		ACT = wavePose(at, 1)
		actK = ease(at / 0.3) * (1 - ease((at - 1.9) / 0.35))
	elseif act == "cheer" then
		ACT = cheerPose(at, 1)
		actK = ease(at / 0.2) * (1 - ease((at - 0.9) / 0.3))
	elseif act == "power" then
		ACT = powerPose(at)
		actK = 1 - ease((at - 0.9) / 0.3)
	end
	if ACT then P = blendPose(P, ACT, actK) end

	------------------------------------------------------------------ head: look at something
	local look = p.look
	local root = self.root
	-- glancing around (the Lobby's look-around: 3.7 s slots, 65 % of them a glance). Standing idle he also takes his eyes
	-- off his player for some of them (about 3 in 10), scanning for trouble.
	local ls = math.floor(T / 3.7)
	local glance = hash(ls + 101) < 0.65
	if look and iK > 0.5 and not act and glance and hash(ls + 909) < 0.45 then look = nil end
	local wantYaw, wantPitch = 0, 0
	if look then
		-- direction from his eyes, in his own (pivot) frame
		local frame = root.CFrame
		local d = frame:VectorToObjectSpace(look - (frame * Vector3.new(0, 8.8 * s, 0)))
		if d.Magnitude > 0.5 then
			d = d.Unit
			wantYaw = math.deg(math.atan2(-d.X, -d.Z))
			wantPitch = math.deg(math.atan2(d.Y, sqrt(d.X * d.X + d.Z * d.Z)))
		end
	elseif glance then
		wantYaw = math.deg((hash(ls + 202) * 2 - 1) * 0.9)
		wantPitch = math.deg((hash(ls + 303) * 2 - 1) * 0.15)
	end
	wantYaw = clamp(wantYaw, -75, 75); wantPitch = clamp(wantPitch, -40, 35)
	if not act then wantYaw *= (1 - gestureW); wantPitch *= (1 - gestureW) end   -- a gesture takes the head (Lobby)
	local lookRate = if look then 6 else 4
	self.lookYaw = damp(self.lookYaw, wantYaw, lookRate, dt)
	self.lookPitch = damp(self.lookPitch, wantPitch, lookRate, dt)
	local headW = 1 - 0.6 * actK * ((act == "windup" or act == "strike") and 0 or 1)
	P.Neck_jnt = (P.Neck_jnt or CFrame.identity) * A(self.lookPitch * 0.35 * headW, self.lookYaw * 0.4 * headW, 0)
	P.Head_jnt = (P.Head_jnt or CFrame.identity) * A(self.lookPitch * 0.65 * headW, self.lookYaw * 0.6 * headW, 0)

	-- the idle layer onto the bones (GlamrockPoses.apply's mapping: spine split in halves, neck 0.35 / 0.4, head 0.65 / 0.6,
	-- spine1 counters the root roll, the torso turns 18 % of his look)
	if iK > 0.002 then add("spineYaw", rad(self.lookYaw) * 0.18 * iK) end
	P.L_UpperEyelid_jnt = G3(-0.75 * blink, 0, 0)                 -- (always written, so the lids open fully again)
	P.R_UpperEyelid_jnt = G3(-0.75 * blink, 0, 0)
	if next(q) ~= nil then
		local function g(k: string): number return q[k] or 0 end
		local function mul(n: string, R: CFrame) P[n] = (P[n] or CFrame.identity) * R end
		mul("Root", G3(0, g("rootRoll"), 0))
		mul("Spine_jnt", G3(g("spinePitch") * 0.5, g("spineRoll") * 0.5, g("spineYaw") * 0.5))
		mul("Spine1_jnt", G3(g("spinePitch") * 0.5, g("spineRoll") * 0.5 - g("rootRoll") * 0.6, g("spineYaw") * 0.5))
		mul("Neck_jnt", G3(g("headPitch") * 0.35, 0, g("neckYaw") + g("headYaw") * 0.4))
		mul("Head_jnt", G3(g("headPitch") * 0.65, g("headRoll"), g("headYaw") * 0.6))
		mul("Jaw_jnt", G3(-math.max(0, g("jaw")), 0, 0))
		mul("L_Ear_jnt", G3(0, g("earL"), 0))
		mul("R_Ear_jnt", G3(0, -g("earR"), 0))
		mul("R_Shoulder_jnt", G3(g("rShFwd"), -g("rShOut"), 0))
		mul("R_Elbow_jnt", G3(g("rEl"), -g("rElOut"), 0))
		mul("L_Shoulder_jnt", G3(g("lShFwd"), g("lShOut"), 0))
		mul("L_Elbow_jnt", G3(g("lEl"), g("lElOut"), 0))
	end

	------------------------------------------------------------------ apply: body, legs (IK), arms (IK for the punch)
	local rootOff = (P.Root or CFrame.identity).Position
	local rootRot = (P.Root or CFrame.identity).Rotation
	-- lunge: reach a target a little too far away by stepping the whole body in
	if lunge > 0 and p.target then
		self:set("Root_jnt", rootRot, rootOff * s)
		for _, n in ipairs({ "Spine_jnt", "Spine1_jnt" }) do if P[n] then self:set(n, P[n]) end end
		local gap = self:reachGap("R", p.target)
		if gap > 0 then
			local fwd = root.CFrame:VectorToObjectSpace(p.target - root.Position)
			fwd = Vector3.new(fwd.X, 0, fwd.Z)
			if fwd.Magnitude > 0.01 then rootOff += fwd.Unit * math.min(gap + 0.05, 1.8) * lunge / s end
		end
	end
	self:set("Root_jnt", rootRot, rootOff * s)
	for n, R in pairs(P) do
		if n ~= "Root" and n ~= "FootL" and n ~= "FootR" then self:set(n, R) end
	end
	-- legs: hip height from the root offset; feet on the floor (forward offset and lift in P.FootL / P.FootR)
	local l1, l2 = self.thigh0, self.shin0                   -- full-size lengths (the IK works in full-size units)
	for _, side in ipairs({ "L", "R" }) do
		local fcf = P["Foot" .. side] or CFrame.identity     -- X = how far forward of the pivot the foot is, Y = its lift
		local f = fcf.Position.X + rootOff.Z                  -- forward of the HIP (the hip moved by rootOff; forward is -Z)
		local h = (self.hipY0 + rootOff.Y) - (self.ankleY0 + fcf.Position.Y)
		local thigh, knee = legAngles(f, math.max(h, 0.3), l1, l2)
		self:set(side .. "_UpperLeg_jnt", A(math.deg(thigh), 0, 0))
		self:set(side .. "_Knee_jnt", A(-math.deg(knee), 0, 0))
		-- the sole stays level; a little toe-off in the swing
		local toe = if fcf.Position.Y > 0.05 then -12 * clamp(fcf.Position.Y / 0.6, 0, 1) else 0
		self:set(side .. "_Ankle_jnt", A(math.deg(knee - thigh) + toe, 0, 0))
	end
	-- the punch: right fist on the target
	if ik > 0.001 and p.target then
		local rv = root.CFrame.RightVector
		local pole = if style == "hammer" then (rv + Vector3.new(0, 0.35, 0) + root.CFrame.LookVector * -0.3)
			elseif style == "uppercut" then (rv * 0.6 + Vector3.new(0, -1, 0))
			else (rv + Vector3.new(0, -0.7, 0) + root.CFrame.LookVector * -0.2)
		self:armIK("R", p.target, pole, ik)
	end
	self:curl("R", fist)
	self:curl("L", fist * 0.6)
end

return Anim

--!nonstrict
-- ReplicatedStorage.GoldenFreddyAnimator (u90)
-- Procedural animation for the Golden Freddy player rig. Every client runs one of these per
-- Golden Freddy character, so everyone sees the same motion without sending animation data.
-- It writes Motor6D.Transform (local only) from the server-set attributes on the character:
--   GF_State  "activate" | "idle" | "stun" | "grab" | "carry" | "finish" | "release"
--   GF_Sprint bool, GF_StateT (workspace time the state began, for synced one-shot moves)
-- Axis conventions (rig built with world-aligned joints, facing -Z):
--   X rot +  : legs/arms swing forward, head/torso tip back. Jaw open = negative.
--   Y rot +  : turn to the character's left.   Z rot + : roll toward the character's left.
local RunService = game:GetService("RunService")

local Animator = {}
Animator.__index = Animator

local rad, sin, cos, clamp, abs = math.rad, math.sin, math.cos, math.clamp, math.abs
local function A(x, y, z) return CFrame.Angles(rad(x or 0), rad(y or 0), rad(z or 0)) end
local function ease(t) t = clamp(t, 0, 1); return t * t * (3 - 2 * t) end
local function spring(cur, target, k, dt) return cur + (target - cur) * (1 - math.exp(-k * dt)) end

local JOINTS = {
	"Root", "Waist", "Neck", "Jaw",
	"LeftShoulder", "LeftElbow", "LeftWrist", "LeftThumbJoint", "LeftFingersJoint",
	"RightShoulder", "RightElbow", "RightWrist", "RightThumbJoint", "RightFingersJoint",
	"LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle",
}

function Animator.new(character: Model)
	local self = setmetatable({}, Animator)
	self.char = character
	self.root = character:WaitForChild("HumanoidRootPart", 10)
	self.m = {}
	for _, n in JOINTS do
		for _, d in character:GetDescendants() do
			if d:IsA("Motor6D") and d.Name == n then self.m[n] = d break end
		end
	end
	self.phase = 0          -- gait phase (radians)
	self.speedS = 0         -- smoothed planar speed
	self.blendSprint = 0
	self.blendCarry = 0
	self.yawLag = 0         -- head leads the body when turning
	self.lastYaw = nil
	self.lookYaw, self.lookPitch = 0, 0 -- head look target (idle glances / remote aim)
	self.nextGlance = os.clock() + 3
	self.glanceUntil = 0
	self.twitch = 0
	self.jawNoise = 0
	self.alive = true
	self.conn = RunService.PreSimulation:Connect(function(dt) self:step(dt) end)
	character.Destroying:Connect(function() self:destroy() end)
	return self
end

function Animator:destroy()
	self.alive = false
	if self.conn then self.conn:Disconnect() self.conn = nil end
end

-- pose table: name -> CFrame; missing = identity
function Animator:apply(p)
	for n, m in self.m do
		m.Transform = p[n] or CFrame.identity
	end
end

function Animator:step(dt)
	if not self.alive or not self.root or not self.root.Parent then return end
	local c = self.char
	local now = workspace:GetServerTimeNow()
	local state = c:GetAttribute("GF_State") or "idle"
	local st0 = c:GetAttribute("GF_StateT") or now
	local t = now - st0
	local sprint = c:GetAttribute("GF_Sprint") == true
	local carrying = c:GetAttribute("GF_Carrying") ~= nil

	local v = self.root.AssemblyLinearVelocity
	local planar = Vector3.new(v.X, 0, v.Z).Magnitude
	self.speedS = spring(self.speedS, planar, 8, dt)
	self.blendSprint = spring(self.blendSprint, (sprint and planar > 6) and 1 or 0, 5, dt)
	self.blendCarry = spring(self.blendCarry, carrying and 1 or 0, 4, dt)

	-- turning: head leads, torso follows
	local look = self.root.CFrame.LookVector
	local yaw = math.atan2(-look.X, -look.Z)
	if self.lastYaw then
		local dy = (yaw - self.lastYaw + math.pi) % (2 * math.pi) - math.pi
		self.yawLag = spring(self.yawLag, clamp(dy / math.max(dt, 1e-3) * 0.12, -0.6, 0.6), 6, dt)
	end
	self.lastYaw = yaw

	local moving = clamp(self.speedS / 6, 0, 1)
	local stride = 1.6 + self.blendSprint * 1.4        -- cycles per second
	self.phase = (self.phase + dt * stride * (0.35 + moving) * math.pi * 2) % (math.pi * 2)
	local ph = self.phase
	local s1, c1 = sin(ph), cos(ph)
	local step = abs(sin(ph))                         -- 0 at contact, 1 mid-swing

	-- idle life: rare glances, small twitches, jaw settle
	local clock = os.clock()
	if clock > self.nextGlance then
		self.nextGlance = clock + 2.5 + math.random() * 5
		self.glanceUntil = clock + 0.9 + math.random() * 1.6
		self.glanceYaw = (math.random() * 2 - 1) * 38
		self.glancePitch = (math.random() * 2 - 1) * 10
		self.glanceRoll = (math.random() < 0.3) and (math.random() * 2 - 1) * 14 or 0
		if math.random() < 0.22 then self.twitch = 1 end -- small unnatural head snap
	end
	-- where the player is looking (the local camera for his own screen, GF_Look from the server for everyone else)
	-- wins over the idle glances; with no look data he glances around by himself
	local look2 = self.lookOverride or c:GetAttribute("GF_Look")
	local glancing = clock < self.glanceUntil and moving < 0.4
	if typeof(look2) == "Vector2" then
		self.lookYaw = spring(self.lookYaw, clamp(look2.X, -70, 70), 7, dt)
		self.lookPitch = spring(self.lookPitch, clamp(look2.Y, -45, 35), 7, dt)
		glancing = false
	else
		self.lookYaw = spring(self.lookYaw, glancing and (self.glanceYaw or 0) or 0, glancing and 3 or 2, dt)
		self.lookPitch = spring(self.lookPitch, glancing and (self.glancePitch or 0) or 0, 3, dt)
	end
	self.lookRoll = spring(self.lookRoll or 0, glancing and (self.glanceRoll or 0) or 0, 2.5, dt)
	self.twitch = spring(self.twitch, 0, 14, dt)
	self.jawNoise = spring(self.jawNoise, (math.random() < 0.004) and -9 or 0, 10, dt)

	local breathe = sin(clock * 1.3) * 0.6
	local P = {}

	-- ======== locomotion (walk / sprint) ========
	local legAmp = (24 + self.blendSprint * 20) * moving
	local armAmp = (14 + self.blendSprint * 26) * moving
	local bob = (step * 0.12 + self.blendSprint * step * 0.1) * moving
	local lean = -(4 + self.blendSprint * 12) * moving
	P.Root = CFrame.new(0, -bob, 0) * A(lean * 0.4, 0, s1 * 2.5 * moving)
	P.Waist = A(lean * 0.6 + breathe * 0.3, -s1 * (5 + self.blendSprint * 6) * moving - self.yawLag * 12, 0)
	P.LeftHip = A(-s1 * legAmp, 0, 0)
	P.RightHip = A(s1 * legAmp, 0, 0)
	P.LeftKnee = A(-math.max(0, -c1) * (28 + self.blendSprint * 30) * moving, 0, 0)
	P.RightKnee = A(-math.max(0, c1) * (28 + self.blendSprint * 30) * moving, 0, 0)
	P.LeftAnkle = A(math.max(0, s1) * 10 * moving, 0, 0)
	P.RightAnkle = A(math.max(0, -s1) * 10 * moving, 0, 0)
	-- arms hang a little forward (heavy animatronic posture), which also keeps his hands in his own first-person view
	P.LeftShoulder = A(20 + s1 * armAmp + self.blendSprint * 10, 0, -4)
	P.RightShoulder = A(20 - s1 * armAmp + self.blendSprint * 10, 0, 4)
	P.LeftElbow = A(18 + self.blendSprint * 40 + math.max(0, s1) * 10 * moving, 0, 0)
	P.RightElbow = A(18 + self.blendSprint * 40 + math.max(0, -s1) * 10 * moving, 0, 0)
	P.LeftFingersJoint = A(0, 0, 18 + self.blendSprint * 30)
	P.RightFingersJoint = A(0, 0, -(18 + self.blendSprint * 30))
	-- head: stabilised against the body sway, leads turns, plus idle glances
	P.Neck = A(-lean * 0.5 + self.lookPitch + breathe * 0.5, self.yawLag * 22 + self.lookYaw + self.twitch * 9,
		self.lookRoll + self.twitch * -6 - s1 * 2 * moving)
	P.Jaw = A(self.jawNoise + (self.blendSprint * -6), 0, 0)

	-- ======== carrying: right arm raised holding the victim, body compensates ========
	if self.blendCarry > 0.01 then
		local k = self.blendCarry
		P.RightShoulder = P.RightShoulder:Lerp(A(78, -8, 10), k)
		P.RightElbow = P.RightElbow:Lerp(A(28, 0, 0), k)
		P.RightWrist = A(-10 * k, 0, 0)
		P.RightFingersJoint = P.RightFingersJoint:Lerp(A(0, 0, -55), k)
		P.RightThumbJoint = A(0, 0, 25 * k)
		P.Waist = P.Waist * A(6 * k, 0, -5 * k) -- lean back against the weight
		P.Neck = P.Neck * A(-6 * k, 6 * k, 0)
	end

	-- ======== one-shot states (synced by GF_StateT) ========
	if state == "activate" then
		-- slumped, then the head slowly rises and the jaw settles (transformation)
		local u = ease(t / 2.4)
		P.Waist = A(-28 * (1 - u), 0, 0)
		P.Neck = A(-38 * (1 - u) + (t > 2.3 and t < 2.6 and -4 or 0), 0, 8 * (1 - u))
		P.LeftShoulder = A(6 * (1 - u), 0, -6 * (1 - u))
		P.RightShoulder = A(6 * (1 - u), 0, 6 * (1 - u))
		P.Jaw = A(-14 * (1 - u) + (t > 2.4 and -10 * math.max(0, 1 - (t - 2.4) * 4) or 0), 0, 0)
		P.LeftKnee = A(-10 * (1 - u), 0, 0); P.RightKnee = A(-10 * (1 - u), 0, 0)
		P.Root = CFrame.new(0, -0.35 * (1 - u), 0)
	elseif state == "stun" then
		-- seized up: twitching joints, head lolled, arms dropped
		local j = sin(clock * 41) * 2.5
		P.Root = A(0, 0, sin(clock * 23) * 1.5)
		P.Waist = A(-14 + j, 0, 6)
		P.Neck = A(-30 + j * 2, 18, 22 + j)
		P.Jaw = A(-18 + sin(clock * 30) * 8, 0, 0)
		P.LeftShoulder = A(-4, 0, -8 + j); P.RightShoulder = A(10 + j, 0, 12)
		P.LeftElbow = A(6, 0, 0); P.RightElbow = A(30, 0, 0)
		P.LeftHip, P.RightHip, P.LeftKnee, P.RightKnee = A(4, 0, 0), A(-4, 0, 0), A(-12, 0, 0), A(-8, 0, 0)
	elseif state == "grab" then
		-- reach (0-0.45 s), close the hand (0.45-0.7), lift to the carry pose (0.7-1.3)
		local reach = ease(t / 0.45)
		local close = ease((t - 0.45) / 0.25)
		local lift = ease((t - 0.7) / 0.6)
		local sh = 30 + 50 * reach + (78 - 80) * lift
		P.Waist = A(-14 * reach * (1 - lift) + 6 * lift, 0, -5 * lift)
		P.Neck = A(-16 * reach * (1 - lift), 0, 0)
		P.RightShoulder = A(sh, -8 * lift, 10 * lift)
		P.RightElbow = A(10 + 18 * lift, 0, 0)
		P.RightWrist = A(-10 * lift, 0, 0)
		P.LeftShoulder = A(40 * reach * (1 - lift), 0, -6)
		P.LeftElbow = A(20 * reach * (1 - lift), 0, 0)
		P.RightFingersJoint = A(0, 0, -55 * close)
		P.RightThumbJoint = A(0, 0, 25 * close)
		P.Root = CFrame.new(0, -0.25 * reach * (1 - lift), 0)
	elseif state == "finish" then
		-- jumpscare: tiny pull back (anticipation), then a lunge with the head and a fast jaw
		local pull = ease(t / 0.35) * (1 - ease((t - 0.35) / 0.12))
		local lunge = ease((t - 0.42) / 0.12)
		local chatter = t > 0.42 and sin(t * 55) * 0.5 + 0.5 or 0
		P.Root = CFrame.new(0, -0.1 * pull, 0.3 * pull - 0.5 * lunge)
		P.Waist = A(8 * pull - 16 * lunge, 0, 0)
		P.Neck = A(10 * pull - 22 * lunge, 0, sin(t * 31) * 4 * lunge)
		P.Jaw = A(-(6 * pull + 30 * lunge * (0.4 + 0.6 * chatter)), 0, 0)
		P.LeftShoulder = A(20 * pull + 85 * lunge, 0, -24 * lunge)
		P.LeftElbow = A(30 * lunge, 0, 0)
		P.LeftFingersJoint = A(0, 0, -20 * lunge)
		P.RightShoulder = A(78 + 14 * lunge, -8, 10)
		P.RightElbow = A(28 - 18 * lunge, 0, 0)
		P.RightFingersJoint = A(0, 0, -55)
	end

	self:apply(P)
end

return Animator

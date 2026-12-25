--!strict
-- SpringtrapStyle (client, 8 Dec 2026): a state layer applied on top of SpringtrapGait (his own locomotion), Springtrap only
-- (Freddy and Bonnie never see it). He is a rotted, broken animatronic, so on top of the shared walk he gets:
--   idle    : a deep hunch, head lolling to one side, dead-weight arms that sway, a slack creaking jaw
--   stalk   : a limp on the damaged RIGHT leg (body drops and rolls onto it, the foot barely lifts), heavy lagging arms
--   search  : (state "investigate") a slow head sweep, overridden by the eye lock when you are close
--   chase   : a lurching hunched sprint, arms reaching out in front of him, claws open, jaw hanging
--   catch   : a fast wind-up and a swipe-lunge that lands with the server's strike (which fires on entering "catch"),
--             then he looms over the spot with heaving shoulders
--   stunned : the knees buckle under the existing seizure
--   always  : servo glitches -- a joint snaps a few degrees and settles, every couple of seconds (never mid catch/stun)
-- Rig axes (Motor6D Transform): X- pitches forward / opens the jaw; thigh X+ and arm X+ swing forward; UpperArm Z hangs the arm.
-- LowerArm/Hand bend about Y (L Y-, R Y+); their X runs along the forearm and only twists (flips) the hand.
local A = CFrame.Angles
local rad = math.rad
local PI = math.pi

local Style = {}
Style.__index = Style

local function ease(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function ramp(t: number, a: number, b: number): number return ease((t - a) / (b - a)) end
local function damp(c: number, t: number, r: number, dt: number): number return c + (t - c) * (1 - math.exp(-r * dt)) end
local function hash(n: number): number
	local s = math.sin(n * 127.1 + 311.7) * 43758.5453
	return s - math.floor(s)
end

-- tunables
local HAND_FIX = CFrame.new()   -- flipped 180 from the old +90 (user: hands were still backwards)
local HUNCH = 9            -- extra forward lean of the torso, degrees
local LIMP_DIP = 0.07      -- body drop (x leg length) when the bad right leg takes weight
local LIMP_ROLL = 5        -- roll onto the bad leg, degrees
local BAD_KNEE = 0.5       -- the right knee folds only this much of a healthy swing: the foot drags
local PLUMB = 30           -- forward arm offset that cancels the hunch (arms hang straight down)
local GLITCH_MIN, GLITCH_MAX = 1.4, 4.0   -- seconds between servo glitches
local GLITCH_JOINTS = { "Head", "Head", "Head", "UpperArmL", "UpperArmR", "Jaw", "Torso" }

function Style.new(legLength: number)
	return setmetatable({
		L = legLength, t = 0,
		inv = 0, stun = 0, catchT = -1, chase = 0, scare = 0,
		gNext = 1.5, gJoint = "Head", gAt = -10, gAx = 0, gAy = 0, gAz = 0,
	}, Style)
end

-- mutates `pose` (joint name -> Transform CFrame) and returns the new root offset
function Style.apply(self: any, dt: number, pose: { [string]: CFrame }, root: CFrame, info: any): CFrame
	self.t += dt
	local t = self.t
	local mv, fz, st, p = info.moving or 0, info.frozen or 0, info.state, info.phase or 0
	local amp = math.min(mv, 1)
	local run = math.clamp((mv - 1) / 1.2, 0, 1)
	local idle = 1 - amp
	self.inv = damp(self.inv, st == "investigate" and 1 or 0, 3, dt)
	self.stun = damp(self.stun, st == "stunned" and 1 or 0, 10, dt)
	self.chase = damp(self.chase, st == "chase" and 1 or 0, 4, dt)
	if st == "catch" then
		self.catchT = (self.catchT < 0) and 0 or self.catchT + dt
	elseif self.catchT >= 0 then
		self.catchT = -1
	end
	local L = self.L
	local rootAdd = CFrame.new()

	-- (carriage, limp and arm swing now live in SpringtrapGait; this layer only adds states and glitches)

	-- 4. investigating: a slow head sweep (the eye lock replaces it once you are close)
	if self.inv > 0.01 then
		pose.Head = pose.Head * A(rad(-6 * self.inv), rad(38 * self.inv * math.sin(t * 0.85)), rad(9 * self.inv * math.sin(t * 0.42)))
	end

	-- 5. catch: wind-up, swipe-lunge, follow through, loom (steps aside for the kill jumpscare on the victim's screen)
	self.scare = damp(self.scare, info.scare and 1 or 0, 30, dt)
	if self.catchT >= 0 then
		local c = self.catchT
		local off = 1 - self.scare
		local wind = ramp(c, 0, 0.11) * (1 - ramp(c, 0.11, 0.24)) * off
		local slash = ramp(c, 0.09, 0.24) * (1 - ramp(c, 0.95, 1.7)) * off
		local loom = ramp(c, 1.2, 1.9) * off
		local sl = slash
		pose.Torso = pose.Torso * A(rad(12 * wind - 26 * sl - 14 * loom + 2.5 * loom * math.sin(c * 3.4)), rad(-20 * wind + 26 * sl), rad(-4 * sl))
		pose.UpperArmR = pose.UpperArmR:Lerp(A(rad(178), rad(-10), rad(-40)), wind)               -- cocked high overhead
		pose.UpperArmR = pose.UpperArmR:Lerp(A(rad(100), 0, rad(-104)), sl)                          -- swiped down ACROSS his front
		pose.UpperArmR = pose.UpperArmR:Lerp(A(rad(78), 0, rad(-60)), (1 - sl) * loom)              -- then both claws up over you
		pose.LowerArmR = pose.LowerArmR * A(0, rad(55 * wind - 10 * sl), 0)
		pose.HandR = pose.HandR * A(0, rad(35 * wind + 20 * sl + 30 * loom), 0)
		pose.LowerArmR = pose.LowerArmR * A(0, rad(25 * loom), 0)
		pose.UpperArmL = pose.UpperArmL:Lerp(A(rad(100), 0, rad(72)), sl)
		pose.UpperArmL = pose.UpperArmL:Lerp(A(rad(78), 0, rad(60)), (1 - sl) * loom)
		pose.LowerArmL = pose.LowerArmL * A(0, rad(-30 * sl - 25 * loom), 0)
		pose.HandL = pose.HandL * A(0, rad(-35 * (sl + loom)), 0)
		pose.ThighL = pose.ThighL * A(rad(28 * sl), 0, 0)
		pose.ShinL = pose.ShinL * A(rad(-32 * sl), 0, 0)
		pose.ThighR = pose.ThighR * A(rad(-14 * sl + 8 * loom), 0, 0)
		pose.ShinR = pose.ShinR * A(rad(-12 * sl - 10 * loom), 0, 0)
		pose.Head = pose.Head * A(rad(8 * wind - 6 * sl), rad(-12 * wind), 0)
		rootAdd = rootAdd * CFrame.new(0, -0.09 * L * sl - 0.05 * L * loom, -1.3 * sl + 0.3 * wind)
	end

	-- 5b. the kill jumpscare (only on the victim's screen): both claws thrust at the lens, torso driven forward,
	-- shoulders hunched up around the head, every joint shuddering -- this replaces the swipe for that one player
	if self.scare > 0.01 then
		local k = self.scare
		local sh = math.sin(t * 43)
		-- both claws reach AT the lens from the lower corners of the frame, hands nearer the camera than the elbows
		-- (picked by a search against the jumpscare camera's frustum)
		pose.UpperArmL = pose.UpperArmL:Lerp(A(rad(148 + 6 * sh), 0, rad(88)), k)
		pose.UpperArmR = pose.UpperArmR:Lerp(A(rad(148 - 6 * sh), 0, rad(-88)), k)
		pose.LowerArmL = pose.LowerArmL:Lerp(A(0, rad(-15 - 8 * sh), 0), k)
		pose.LowerArmR = pose.LowerArmR:Lerp(A(0, rad(15 - 8 * sh), 0), k)
		pose.HandL = pose.HandL:Lerp(A(0, rad(-50), rad(14 * sh)), k)
		pose.HandR = pose.HandR:Lerp(A(0, rad(50), rad(-14 * sh)), k)
		pose.Torso = pose.Torso * A(rad(-14 * k + 3 * sh * k), rad(5 * math.sin(t * 31) * k), 0)
		pose.Jaw = pose.Jaw * A(rad(-12 * k), 0, 0)
		rootAdd = rootAdd * CFrame.new(0, -0.05 * L * k, -0.7 * k)
	end

	-- 6. stunned: the knees go under the seizure
	if self.stun > 0.01 then
		local k = self.stun
		pose.ThighL = pose.ThighL * A(rad(22 * k), 0, 0)
		pose.ThighR = pose.ThighR * A(rad(16 * k), 0, 0)
		pose.ShinL = pose.ShinL * A(rad(-40 * k), 0, 0)
		pose.ShinR = pose.ShinR * A(rad(-32 * k), 0, 0)
		pose.Torso = pose.Torso * A(rad(-14 * k), 0, rad(6 * k))
		pose.Head = pose.Head * A(rad(-18 * k), 0, rad(12 * k))
		rootAdd = rootAdd * CFrame.new(0, -0.12 * L * k, 0)
	end

	-- 7. servo glitches: a joint snaps off-true and grinds back
	if t >= self.gNext then
		local n = math.floor(t * 7.3)
		self.gAt = t
		self.gNext = t + GLITCH_MIN + (GLITCH_MAX - GLITCH_MIN) * hash(n)
		self.gJoint = GLITCH_JOINTS[1 + math.floor(hash(n + 3) * #GLITCH_JOINTS) % #GLITCH_JOINTS]
		local big = (self.gJoint == "Head" or self.gJoint == "Jaw") and 26 or 14
		self.gAx = rad((hash(n + 5) - 0.5) * big)
		self.gAy = rad((hash(n + 7) - 0.5) * big * 1.4)
		self.gAz = rad((hash(n + 9) - 0.5) * big)
	end
	local ge = t - self.gAt
	if ge < 0.6 and self.catchT < 0 and self.stun < 0.2 and self.scare < 0.2 then
		local env = (ge < 0.04) and (ge / 0.04) or math.exp(-(ge - 0.04) * 9) * (1 + 0.25 * math.sin(ge * 60))   -- snap, then grind back with a shudder
		local j = self.gJoint
		if j == "Jaw" then
			pose.Jaw = pose.Jaw * A(-math.abs(self.gAx) * env, 0, 0)
		else
			pose[j] = pose[j] * A(self.gAx * env, self.gAy * env, self.gAz * env)
		end
	end

	-- the hand meshes are modelled thumb-DOWN in the T-pose, which with the arm hanging turned every thumb into his leg
	-- and the palm backwards. A quarter turn about the forearm (X runs along it) puts the thumbs forward. Applied last so
	-- it holds through every pose, swipe and jumpscare included.
	pose.HandL = pose.HandL * HAND_FIX
	pose.HandR = pose.HandR * HAND_FIX
	return rootAdd * root
end

return Style

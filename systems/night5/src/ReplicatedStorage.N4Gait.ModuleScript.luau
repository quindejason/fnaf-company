--!strict
-- N4Gait: symmetric version of SpringtrapGait for the Night 4 nightmares (16 Dec 2026). Original header follows.
-- SpringtrapGait (client, 8 Dec 2026): Springtrap's OWN locomotion -- he no longer borrows Freddy's FreddyStalk cycle.
-- A rotted suit on a broken frame: the RIGHT leg is damaged, so every gait is asymmetric.
--   idle : weight hung on the good left leg, bad right knee bent, hip dropped, slow uneven heave, head lolling
--   walk : step-DRAG limp. The good leg takes a long stride; the bad leg takes a short, stiff, quick one (its knee barely
--          folds, so the toe scuffs through the swing) and buckles a little when it takes weight -- the body drops and rolls
--          onto it. Left arm swings, right arm hangs nearly dead.
--   run  : a lurching, forward-thrown gallop: deep lean, long strides with the bad leg still stuttering, both arms
--          pumping forward with claws open, jaw hanging.
-- No foot sliding: the cadence comes from his REAL ground speed (the client passes it in), and each leg's stance time is
-- set so its planted foot moves under the body at exactly that speed, even though the two legs have different strides.
-- Body height comes from the legs themselves: the longer stance leg touches the floor every frame.
-- Rig axes (Motor6D Transform): thigh X+ = forward, shin X- = knee fold, Torso X- = lean forward, arm X+ = forward,
-- UpperArm Z hangs the arm (L +, R -), Head/Jaw X- = down/open. Root: model space, forward = -Z, his right = +X.
local Gait = {}
Gait.__index = Gait
local A = CFrame.Angles
local rad, PI = math.rad, math.pi

local function clamp01(x: number): number return math.clamp(x, 0, 1) end
local function ease(x: number): number x = clamp01(x); return x * x * (3 - 2 * x) end
local function damp(c: number, t: number, r: number, dt: number): number return c + (t - c) * (1 - math.exp(-r * dt)) end
local function lerp(a: number, b: number, t: number): number return a + (b - a) * t end
local function hump(u: number, a: number, b: number): number    -- 0 -> 1 -> 0 across [a, b)
	if u < a or u >= b then return 0 end
	return math.sin(PI * (u - a) / (b - a))
end

-- one leg's thigh swing over its own cycle u (0..1): stance [0, c) sweeps +1 -> -1 at constant rate (constant foot speed
-- under the body); swing [c, 1) returns -1 -> +1 on a Hermite curve whose end slopes match the stance (no pop at contact)
local function sweep(u: number, c: number): number
	if u < c then return 1 - 2 * u / c end
	local v = (u - c) / (1 - c)
	local m = -2 / c * (1 - c)
	local v2, v3 = v * v, v * v * v
	return -(2 * v3 - 3 * v2 + 1) + m * (v3 - 2 * v2 + v) + (-2 * v3 + 3 * v2) + m * (v3 - v2)
end

-- tunables: walk and run (blended by run weight)
local WALK = { cL = 0.64, cR = 0.64, dbl = 0.08, AL = 24, kneeL = 52, kneeR = 52, standL = -7, standR = -7, lean = 14, arm = 11 }
local RUN  = { cL = 0.42, cR = 0.42, dbl = -0.06, AL = 36, kneeL = 88, kneeR = 88, standL = -18, standR = -18, lean = 34, arm = 30 }
local HIP_SIGN = -1
local SKIM = 0.3                   -- studs a swinging leg may reach below the planted one before it starts holding him up               -- direction of the hip counter-rotation (set by measurement on this rig)
local HUNCH = 9                   -- standing stoop in every state: shoulders rolled over, head hung forward
local RUN_FROM, RUN_FULL = 5.8, 7.8          -- studs/s: below RUN_FROM he walks, above RUN_FULL he runs

function Gait.new(legLength: number, thigh: number?, shin: number?)
	local T, S = thigh or legLength * 0.508, shin or legLength * 0.492
	return setmetatable({ T = T, S = S, H0 = T + S, p = 0, phase = 0, t = 0, mv = 0, run = 0, spd = 0, prev = nil :: any }, Gait)
end

-- vertical reach of a leg (hip to ankle) for a thigh angle and knee fold (degrees)
local function legH(self: any, th: number, kn: number): number
	return self.T * math.cos(rad(th)) + self.S * math.cos(rad(th + kn))
end

function Gait.update(self: any, dt: number, _lookYaw: number?, ext: any?): ({ [string]: CFrame }, CFrame, number)
	ext = ext or {}
	self.t += dt
	local t = self.t
	local speed = math.max(ext.speed or 0, 0)
	self.spd = damp(self.spd, speed, 8, dt)
	local spd = self.spd
	local mv = clamp01(spd / 2.2)                                   -- 0 = standing, 1 = fully into the gait
	self.mv = damp(self.mv, mv, 6, dt)
	self.run = damp(self.run, ease((spd - RUN_FROM) / (RUN_FULL - RUN_FROM)), 4, dt)
	local m, r = self.mv, self.run
	local idle = 1 - m
	local frozen = clamp01(ext.frozen or 0)

	-- blended gait parameters
	local cL, cR = lerp(WALK.cL, RUN.cL, r), lerp(WALK.cR, RUN.cR, r)
	local AL = lerp(WALK.AL, RUN.AL, r) * math.max(m, 0.15)
	local AR = math.deg(math.asin(math.clamp(math.sin(rad(AL)) * cR / cL, -1, 1)))   -- shorter step, same foot speed
	local dbl = lerp(WALK.dbl, RUN.dbl, r)
	-- cadence from real speed: stance foot covers 2*H0*sin(A) in cL of a cycle
	local perStud = cL / (2 * self.H0 * math.max(math.sin(rad(AL)), 0.05))   -- cycles per stud travelled
	local f
	if ext.dist then
		-- 9 Dec 2026 (quindejason: "line up the walk with his speed"): the phase advances by the distance his body REALLY
		-- moved on screen this frame, not by a smoothed speed, so a planted foot stays planted even while the networked
		-- position wobbles or he speeds up and slows down
		local adv = math.min(ext.dist * perStud, 0.25)
		if spd < 0.05 and ext.dist < 0.002 then adv = 0 end
		f = dt > 0 and adv / dt or 0
		self.p = (self.p + adv) % 1
	else
		f = spd * perStud
		f = math.min(f, 2.6)
		if spd < 0.05 then f = 0 end
		self.p = (self.p + f * dt) % 1
	end
	self.phase = self.p * 2 * PI                                    -- for layers that want a phase angle
	local uR = self.p
	local uL = (self.p - 0.5) % 1
	-- foot events, for sound: a phase that wraps is a heel strike; the bad leg leaving the floor starts its drag
	local pR, pL = self.uR or uR, self.uL or uL
	self.strikeR = f > 0 and uR < pR
	self.strikeL = f > 0 and uL < pL
	self.liftR = f > 0 and pR < cR and uR >= cR
	self.swingTimeR = f > 0 and (1 - cR) / f or 0
	self.uR, self.uL = uR, uL

	-- legs
	local cvL, cvR = sweep(uL, cL), sweep(uR, cR)
	local swL, swR = hump(uL, cL, 1), hump(uR, cR, 1)              -- 0..1 through each swing
	local ldL, ldR = hump(uL, 0, cL), hump(uR, 0, cR)              -- 0..1 through each stance (weight)
	local thL = AL * cvL
	local thR = AR * cvR
	local knL = lerp(WALK.standL, RUN.standL, r) * ldL * m - lerp(WALK.kneeL, RUN.kneeL, r) * swL * m
	local buckle = 0                    -- the bad knee gives a little under load
	local knR = (lerp(WALK.standR, RUN.standR, r) * ldR - buckle) * m - lerp(WALK.kneeR, RUN.kneeR, r) * swR * m
	-- idle stance: weight on the left leg, the bad right knee eased and the foot turned out
	
	local ftL = -(thL + knL) + 14 * swL * m * (1 - 0.3 * r)        -- toe lifts through the good leg's swing
	local ftR = -(thR + knR) + 14 * swR * m * (1 - 0.3 * r)            -- the bad foot drags its toe

	-- body: the longer PLANTED leg is on the floor (a swinging leg never holds him up; if the stiff bad leg's swing
	-- would dip below the floor, the animator's floor clamp lifts him and the toe scrapes -- that's the drag)
	local hL, hR = legH(self, thL, knL), legH(self, thR, knR)
	local y = math.max(hL - SKIM * swL * m, hR - SKIM * swR * m) - self.H0
	local heave = math.sin(t * 1.3) + 0.4 * math.sin(t * 3.1 + 1)  -- uneven, mechanical breathing
	local sway = 0.03 * (ldR - ldL) * self.H0 * m   -- over the loaded leg; idle: over the left
	local roll = rad(2 * (ldR - ldL) * m * (1 - 0.3 * r))
	local twist = rad(2.5 * m * (cvL - cvR) * 0.5)
	local root = CFrame.new(sway, y, 0) * A(0, twist, roll)

	local lean = lerp(WALK.lean, RUN.lean, r) * m + 13 * idle + HUNCH
	local out: { [string]: CFrame } = {}
	-- the body's sideways sway and roll would drag the planted feet with them: counter-rotate both hips so the soles stay put
	local plant = HIP_SIGN * (roll + sway / self.H0)
	out.ThighL = A(rad(thL), 0, plant)
	out.ThighR = A(rad(thR), 0, plant)   -- the bad leg swings out round (hip hike)
	out.ShinL = A(rad(knL), 0, 0)
	out.ShinR = A(rad(knR), 0, 0)
	out.FootL = A(rad(ftL), 0, 0)
	out.FootR = A(rad(ftR), 0, 0)
	out.Torso = A(rad(-lean + 1.8 * heave * idle), rad(-0.6 * math.deg(twist)), rad(-0.5 * math.deg(roll)))

	-- head: kept roughly level against the lean (eyes forward), lags the body's bob, lolls when he stops
	local bob = 0.25 * math.cos(4 * PI * self.p - 0.9) * m
	local loll = idle * (8 + 4 * math.sin(t * 0.37))
	out.Head = A(rad(lean * 0.55 - 10 - 1.2 * heave * idle + 4 * frozen), rad(5 * idle * math.sin(t * 0.29)), rad(loll))
	out.Jaw = A(rad(-9 - 3 * idle * math.max(0, math.sin(t * 0.8)) - 14 * r - 2 * m), 0, rad(2))

	-- arms. Walk: the left arm swings against the left leg and trails it; the right arm hangs nearly dead and only swings
	-- as a pendulum off the body. Both are pushed forward by the lean so they hang plumb. Run: both pump forward, reaching.
	local lagL, lagR = sweep((uL - 0.09) % 1, cL), sweep((uR - 0.12) % 1, cR)
	local plumb = lean * 0.95
	local wxL = plumb + 4 - WALK.arm * lagL * m + 2.5 * idle * math.sin(t * 1.05)
	local wxR = plumb + 4 - WALK.arm * lagR * m + 2.5 * idle * math.sin(t * 1.05 + 1.3)
	local rxL = 32 - RUN.arm * lagL
	local rxR = 32 - RUN.arm * lagR
	-- 9 Dec 2026 (quindejason: "make his arms move better"): the arms are no longer driven straight off the leg cycle.
	-- Each shoulder and elbow is a damped spring chasing that target, so the heavy arms lag the body, overshoot a little
	-- at each end of the swing and settle -- loose, heavy, swinging metal instead of a metronome. The forearm is a softer
	-- spring than the shoulder and is thrown by the shoulder's speed, so it whips through and trails behind.
	local fwdL, fwdR = clamp01(-lagL), clamp01(-lagR)
	local tSL, tSR = lerp(wxL, rxL, r), lerp(wxR, rxR, r)
	local tEL = lerp(12 + 14 * fwdL * m, 22 + 34 * fwdL, r) + 3 * heave * idle
	local tER = lerp(12 + 14 * fwdR * m, 22 + 34 * fwdR, r)
	local s = self.arms
	if not s then
		s = { sL = tSL, vL = 0, sR = tSR, vR = 0, eL = tEL, evL = 0, eR = tER, evR = 0 }
		self.arms = s
	end
	local n = math.max(1, math.ceil(dt / (1 / 240)))
	local h = dt / n
	for _ = 1, n do
		s.vL += (110 * (tSL - s.sL) - 13 * s.vL) * h; s.sL += s.vL * h
		s.vR += (95 * (tSR - s.sR) - 11 * s.vR) * h; s.sR += s.vR * h     -- the bad side is heavier and looser
		-- forearm: chases its bend, and is flung open by a fast forward swing / folded by a fast back swing
		s.evL += (60 * (tEL - 0.05 * s.vL - s.eL) - 7 * s.evL) * h; s.eL += s.evL * h
		s.evR += (55 * (tER - 0.05 * s.vR - s.eR) - 6 * s.evR) * h; s.eR += s.evR * h
	end
	out.UpperArmL = A(rad(s.sL), 0, rad(lerp(76, 68 + 7 * lagL, r) + 0.012 * s.vL * r))
	out.UpperArmR = A(rad(s.sR), 0, rad(-lerp(76, 68 + 7 * lagR, r) - 0.012 * s.vR * r))
	-- elbow and wrist bend about Y on this rig (X runs along the forearm, so X only twists it and flips the hand):
	-- left flexes with Y-, right with Y+. The wrist trails the forearm's motion.
	out.LowerArmL = A(0, rad(-math.max(s.eL, 2)), 0)
	out.LowerArmR = A(0, rad(math.max(s.eR, 2)), 0)
	out.HandL = A(0, rad(-lerp(12, 18, r) - math.clamp(0.06 * s.evL, -18, 18)), rad(4))
	out.HandR = A(0, rad(lerp(12, 18, r) + math.clamp(0.06 * s.evR, -18, 18)), rad(-4))

	-- short low-pass on every joint (~30 ms): no micro-pops when speed or state changes
	local prev = self.prev
	if not prev then prev = {}; self.prev = prev end
	local k = 1 - math.exp(-32 * dt)
	for name, cf in pairs(out) do
		local pv = prev[name]
		if pv then cf = pv:Lerp(cf, k) end
		prev[name] = cf
		out[name] = cf
	end
	return out, root, spd
end

return Gait

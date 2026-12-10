--!strict
--[[
	CupcakeAnimator  (FNAF Company, cupcake companion visuals)
	Lives at ReplicatedStorage.CupcakeAnimator. Drives ReplicatedStorage.CupcakeCompanion clones.
	Visual only: no gameplay, networking, inventory or loot logic. Run it on every client.

	local Anim = require(ReplicatedStorage.CupcakeAnimator)
	local ctrl = Anim.attach(model)                 -- model = a clone of CupcakeCompanion
	ctrl:Play("Cupcake_Excited", opts?) -> duration -- in-place clips (names listed in Anim.Clips)
	ctrl:HopTo(groundPos, {kind="short"|"long"|"return", seed=n}) -> duration   (moves Root)
	ctrl:TravelTo(groundPos, {seed=n, returning=bool}) -> duration (a lively chain of hops + pauses)
	ctrl:ReleaseTo(groundPos, {seed=n, faceToward=pos}) -> duration  (from the hand to the floor)
	ctrl:FinalJumpTo(handCFrame | () -> CFrame, {seed=n}) -> duration (jump back into the hand + reattach)
	ctrl:LookAt(worldPos | BasePart | nil)          -- eyes (and a little body) track a point
	ctrl:SetHeld(bool)                              -- calmer idle while in a hand
	ctrl:Connect(fn(eventName, info))               -- "Takeoff","Land","Chomp","Gulp","Reattach","Excited","Startled"
	ctrl:Stop()  ctrl:Destroy()  ctrl:Step(dt) (manual stepping, for tests)

	Root motion (HopTo/TravelTo/ReleaseTo/FinalJumpTo) only moves the Root when Root.Anchored is true.
	Every random variation comes from opts.seed, so clients given the same seed see the same hops.
]]

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Anim = {}
Anim.__index = Anim
-- tuning knobs (Stark asked for a bigger, faster cupcake on 10 Dec 2026)
Anim.TIME_SCALE = 0.78       -- multiplies hop wind-up, air time and settle (lower = faster)
Anim.HOP_LENGTH_SCALE = 1.3  -- multiplies the length of each hop in TravelTo (fewer, longer hops)

------------------------------------------------------------------ easing
local E = {}
E.linear = function(x: number) return x end
E.inQuad = function(x: number) return x * x end
E.outQuad = function(x: number) return 1 - (1 - x) * (1 - x) end
E.inOutQuad = function(x: number) return if x < 0.5 then 2 * x * x else 1 - (-2 * x + 2) ^ 2 / 2 end
E.inCubic = function(x: number) return x * x * x end
E.outCubic = function(x: number) return 1 - (1 - x) ^ 3 end
E.inOutSine = function(x: number) return -(math.cos(math.pi * x) - 1) / 2 end
E.outBack = function(x: number) local c1, c3 = 1.70158, 2.70158; return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2 end
E.outBackSoft = function(x: number) local c1 = 0.9; local c3 = c1 + 1; return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2 end
-- "servo": fast move, tiny overshoot, hard stop: the animatronic flavour
E.servo = function(x: number) local c1 = 1.2; local c3 = c1 + 1; local y = 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2; return y end

------------------------------------------------------------------ channels
local DEF = {
	bx = 0, by = 0, bz = 0, pitch = 0, yaw = 0, roll = 0, s = 1,
	gazeYaw = 0, gazePitch = 0, lid = 0, lidTilt = 0, lidAsym = 0, mouth = 0,
	frostPitch = 0, frostRoll = 0,
}
local CHANNELS = {}
for k in DEF do table.insert(CHANNELS, k) end

-- keyframes: track = { {t, v}, {t, v, "ease"}, ... } (ease shapes the segment ending at that key)
local function sample(track, t: number): number
	local n = #track
	if t <= track[1][1] then return track[1][2] end
	for i = 2, n do
		local k1 = track[i]
		if t <= k1[1] then
			local k0 = track[i - 1]
			local span = k1[1] - k0[1]
			local x = if span > 0 then (t - k0[1]) / span else 1
			local f = E[k1[3] or "inOutQuad"] or E.inOutQuad
			return k0[2] + (k1[2] - k0[2]) * f(x)
		end
	end
	return track[n][2]
end

local function lerp(a: number, b: number, x: number) return a + (b - a) * x end
local function clamp(x: number, a: number, b: number) return math.max(a, math.min(b, x)) end
local function wrapAngle(a: number) return (a + math.pi) % (2 * math.pi) - math.pi end
local function yawOf(cf: CFrame) local lv = cf.LookVector; return math.atan2(-lv.X, -lv.Z) end
local function flatYawTo(from: Vector3, to: Vector3, fallback: number)
	local d = to - from
	if Vector3.new(d.X, 0, d.Z).Magnitude < 0.05 then return fallback end
	return math.atan2(-d.X, -d.Z)
end

------------------------------------------------------------------ spring
local Spring = {}
Spring.__index = Spring
function Spring.new(freq: number, damp: number)
	return setmetatable({ x = 0, v = 0, target = 0, w = freq * 2 * math.pi, z = damp }, Spring)
end
function Spring:step(dt: number)
	local steps = math.max(1, math.ceil(dt / (1 / 120)))
	local h = dt / steps
	for _ = 1, steps do
		local a = -self.w * self.w * (self.x - self.target) - 2 * self.z * self.w * self.v
		self.v += a * h
		self.x += self.v * h
	end
	return self.x
end
function Spring:kick(v: number) self.v += v end

------------------------------------------------------------------ attach
local LID_CLOSE = 0.68 -- radians (~39 deg): the lid is a socket shell; turning its front down this far closes the eye. Negative lid (wide) is clamped to -0.2 because past ~8 deg up the socket shows its lower rim

function Anim.attach(model: Model)
	local self = setmetatable({}, Anim) :: any
	self.model = model
	self.root = model:WaitForChild("Root") :: BasePart
	local function find(n: string) return model:FindFirstChild(n, true) end
	self.parts = {}
	for _, n in { "CupcakeBase", "Frosting", "Candle", "Flame", "LeftEye", "RightEye", "LeftLid", "RightLid", "Mouth" } do
		local p = find(n) :: BasePart
		assert(p, "CupcakeAnimator: missing part " .. n)
		self.parts[n] = { part = p, size = p.Size }
	end
	self.joints = {}
	for _, n in { "BodyJoint", "FrostingJoint", "CandleJoint", "FlameJoint", "MouthJoint", "LeftEyeJoint", "RightEyeJoint", "LeftLidJoint", "RightLidJoint" } do
		local j = find(n) :: Motor6D
		assert(j, "CupcakeAnimator: missing joint " .. n)
		self.joints[n] = { j = j, c0 = j.C0, c1 = j.C1 }
	end
	self.k = self.parts.Frosting.size.X / 1.378 -- rig scale (1 = the size it was built at)
	self.light = self.parts.Flame.part:FindFirstChildOfClass("PointLight")
	self.lightBase = self.light and self.light.Brightness or 0

	self.held = false
	self.t = 0
	self.clip = nil
	self.queue = {}
	self.snap = table.clone(DEF)
	self.last = table.clone(DEF)
	self.fade = 0
	self.fadeDur = 0.12
	self.listeners = {}
	self.ignore = { model }

	-- secondary motion springs
	self.sFrostP = Spring.new(3.2, 0.32)
	self.sFrostR = Spring.new(3.2, 0.32)
	self.sFrostY = Spring.new(4.5, 0.28)
	self.sCandleP = Spring.new(2.6, 0.18)
	self.sCandleR = Spring.new(2.6, 0.18)
	self.sFlameP = Spring.new(3.5, 0.25)
	self.sFlameR = Spring.new(3.5, 0.25)
	self.sSquash = Spring.new(5.5, 0.45); self.sSquash.x = 1; self.sSquash.target = 1
	self.prevPos = nil
	self.prevVel = Vector3.zero
	self.prevPitch = 0
	self.prevRoll = 0

	-- idle state
	self.idleRng = Random.new()
	self.idleAct = nil
	self.idleNext = 1.2
	self.blinkAt = 1.5
	self.blinkT = -1
	self.blinkDouble = false
	self.saccadeAt = 0.8
	self.saccade = { yaw = 0, pitch = 0, fromYaw = 0, fromPitch = 0, t0 = 0 }
	self.look = nil
	self.lookW = 0
	self.lastWrittenS = -1

	self.conn = if RunService:IsClient()
		then RunService.RenderStepped:Connect(function(dt) self:Step(dt) end)
		else RunService.Heartbeat:Connect(function(dt) self:Step(dt) end)
	model.Destroying:Connect(function() self:Destroy() end)
	return self
end

function Anim:Destroy()
	if self.conn then self.conn:Disconnect(); self.conn = nil end
	self.queue = {}
	self.clip = nil
end

function Anim:Connect(fn) table.insert(self.listeners, fn); return { Disconnect = function() table.remove(self.listeners, table.find(self.listeners, fn) or 0) end } end
function Anim:_fire(name: string, info: any?)
	for _, fn in self.listeners do task.spawn(fn, name, info) end
end

function Anim:SetHeld(on: boolean)
	self.held = on
	if on then self.follow = nil end
end

function Anim:LookAt(target: any)
	self.look = target
end

function Anim:Stop()
	self.queue = {}
	self:_start(nil)
	self.follow = nil
end

------------------------------------------------------------------ clip plumbing
function Anim:_start(clip, fade: number?)
	self.snap = table.clone(self.last)
	self.fade = 0
	self.fadeDur = fade or (clip and clip.fade) or 0.12
	self.clip = clip
	if clip then
		clip.t = 0
		clip.fired = {}
		if clip.begin then clip.begin(self, clip) end
	end
end

-- push a list of step builders; each returns a clip when it is its turn
function Anim:_run(steps)
	self.queue = {}
	for i = 2, #steps do table.insert(self.queue, steps[i]) end
	self.follow = nil
	self:_start(steps[1](self))
end

function Anim:_advance()
	local nextStep = table.remove(self.queue, 1)
	if nextStep then
		self:_start(nextStep(self), 0.06)
	else
		local c = self.clip
		self:_start(nil, 0.2)
		if c and c.after then c.after(self) end
	end
end

function Anim:_groundAt(pos: Vector3): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = self.ignore
	params.IgnoreWater = true
	local hit = workspace:Raycast(pos + Vector3.new(0, 3, 0), Vector3.new(0, -10, 0), params)
	return if hit then hit.Position else pos
end

------------------------------------------------------------------ idle layer
local function idleActions(self, rng: Random, held: boolean)
	local amp = if held then 0.55 else 1
	local list = {
		-- curious tilt
		function()
			local side = if rng:NextNumber() < 0.5 then -1 else 1
			local r = side * rng:NextNumber(0.12, 0.2) * amp
			local d = rng:NextNumber(1.2, 1.8)
			return { dur = d, tracks = {
				roll = { { 0, 0 }, { 0.35, r, "outBackSoft" }, { d - 0.35, r * 0.9 }, { d, 0, "inOutSine" } },
				gazePitch = { { 0, 0 }, { 0.3, 0.12 }, { d - 0.3, 0.12 }, { d, 0 } },
				lidAsym = { { 0, 0 }, { 0.3, 0.15 * side }, { d - 0.3, 0.15 * side }, { d, 0 } },
			} }
		end,
		-- glance around
		function()
			local a = rng:NextNumber(0.35, 0.55) * (if rng:NextNumber() < 0.5 then -1 else 1)
			return { dur = 1.6, tracks = {
				gazeYaw = { { 0, 0 }, { 0.12, a, "servo" }, { 0.7, a }, { 0.8, -a * 0.8, "servo" }, { 1.35, -a * 0.8 }, { 1.6, 0, "servo" } },
				yaw = { { 0, 0 }, { 0.3, a * 0.25 * amp }, { 0.85, a * 0.25 * amp }, { 1.1, -a * 0.2 * amp }, { 1.6, 0 } },
			} }
		end,
		-- look up
		function()
			return { dur = 1.3, tracks = {
				gazePitch = { { 0, 0 }, { 0.15, 0.32, "servo" }, { 1.0, 0.32 }, { 1.3, 0 } },
				pitch = { { 0, 0 }, { 0.3, -0.1 * amp }, { 1.0, -0.1 * amp }, { 1.3, 0 } },
				lid = { { 0, 0 }, { 0.15, -0.15 }, { 1.0, -0.15 }, { 1.3, 0 } },
			} }
		end,
		-- brief squint (a little mischievous)
		function()
			return { dur = 1.0, tracks = {
				lid = { { 0, 0 }, { 0.12, 0.42, "outQuad" }, { 0.75, 0.42 }, { 1.0, 0 } },
				lidTilt = { { 0, 0 }, { 0.12, 0.2 }, { 0.75, 0.2 }, { 1.0, 0 } },
				mouth = { { 0, 0 }, { 0.2, 0.25 }, { 0.75, 0.25 }, { 1.0, 0 } },
			} }
		end,
		-- servo tick: a tiny mechanical head adjustment
		function()
			local y = rng:NextNumber(-0.06, 0.06)
			local r = rng:NextNumber(-0.04, 0.04)
			return { dur = 0.9, tracks = {
				yaw = { { 0, 0 }, { 0.06, y, "servo" }, { 0.6, y }, { 0.68, 0, "servo" } },
				roll = { { 0, 0 }, { 0.06, r, "servo" }, { 0.6, r }, { 0.68, 0, "servo" } },
			} }
		end,
	}
	if not held or rng:NextNumber() < 0.3 then
		-- tiny excited bounce (crouch first!)
		table.insert(list, function()
			local h = rng:NextNumber(0.1, 0.16) * amp
			return { dur = 0.75, tracks = {
				s = { { 0, 1 }, { 0.12, 0.88, "outQuad" }, { 0.2, 1.1, "outQuad" }, { 0.42, 1.0 }, { 0.5, 0.9, "inQuad" }, { 0.62, 1.04 }, { 0.75, 1 } },
				by = { { 0, 0 }, { 0.12, 0 }, { 0.3, h, "outQuad" }, { 0.5, 0, "inQuad" } },
				mouth = { { 0, 0 }, { 0.2, 0.35 }, { 0.6, 0.35 }, { 0.75, 0 } },
				lid = { { 0, 0 }, { 0.1, 0.25 }, { 0.2, -0.1 }, { 0.6, -0.1 }, { 0.75, 0 } },
			} }
		end)
		-- look around sequence
		table.insert(list, function()
			return { dur = 2.2, tracks = {
				gazeYaw = { { 0, 0 }, { 0.1, 0.45, "servo" }, { 0.55, 0.45 }, { 0.65, -0.45, "servo" }, { 1.15, -0.45 }, { 1.25, 0.15, "servo" }, { 1.9, 0.15 }, { 2.2, 0 } },
				gazePitch = { { 0, 0 }, { 1.15, 0 }, { 1.25, 0.2 }, { 1.9, 0.2 }, { 2.2, 0 } },
				yaw = { { 0, 0 }, { 0.3, 0.12 * amp }, { 0.6, 0.12 * amp }, { 0.9, -0.12 * amp }, { 1.3, -0.1 * amp }, { 2.2, 0 } },
			} }
		end)
	end
	return list[rng:NextInteger(1, #list)]()
end

function Anim:_idle(dt: number)
	local t = self.t
	local rng = self.idleRng
	local amp = if self.held then 0.55 else 1
	local out = table.clone(DEF)
	-- breathing: two slow sines that never quite line up
	out.by = (0.018 * math.sin(t * 2 * math.pi / 1.7) + 0.006 * math.sin(t * 2 * math.pi / 0.83)) * amp
	out.s = 1 + 0.018 * math.sin(t * 2 * math.pi / 1.7 + 0.9) * amp
	out.roll = 0.015 * math.sin(t * 2 * math.pi / 3.1) * amp
	out.frostRoll = 0.02 * math.sin(t * 2 * math.pi / 2.3) * amp
	-- eye saccades (small servo-like eye jumps)
	if t >= self.saccadeAt then
		local sc = self.saccade
		sc.fromYaw, sc.fromPitch = sc.yaw, sc.pitch
		sc.yaw = rng:NextNumber(-0.14, 0.14)
		sc.pitch = rng:NextNumber(-0.05, 0.08)
		sc.t0 = t
		self.saccadeAt = t + rng:NextNumber(0.7, 2.2)
	end
	local sc = self.saccade
	local u = E.servo(clamp((t - sc.t0) / 0.07, 0, 1))
	out.gazeYaw = lerp(sc.fromYaw, sc.yaw, u)
	out.gazePitch = lerp(sc.fromPitch, sc.pitch, u)
	-- occasional personality moments, irregular spacing
	if not self.idleAct and t >= self.idleNext then
		self.idleAct = idleActions(self, rng, self.held)
		self.idleAct.t0 = t
	end
	local act = self.idleAct
	if act then
		local at = t - act.t0
		for ch, tr in act.tracks do
			if ch == "s" then out.s *= sample(tr, at) else out[ch] += sample(tr, at) end
		end
		if at >= act.dur then
			self.idleAct = nil
			self.idleNext = t + rng:NextNumber(1.6, 4.5) * (if self.held then 1.5 else 1)
		end
	end
	return out
end

function Anim:_blink(t: number): number
	local rng = self.idleRng
	if self.blinkT < 0 and t >= self.blinkAt then
		self.blinkT = t
		self.blinkDouble = rng:NextNumber() < 0.18
		self.blinkAt = t + rng:NextNumber(2.2, 5.5)
	end
	if self.blinkT >= 0 then
		local bt = t - self.blinkT
		local function one(x: number)
			if x < 0 then return 0 end
			if x < 0.05 then return E.inQuad(x / 0.05) end
			if x < 0.07 then return 1 end
			if x < 0.16 then return 1 - E.outQuad((x - 0.07) / 0.09) end
			return 0
		end
		local v = one(bt)
		if self.blinkDouble then v = math.max(v, one(bt - 0.2)) end
		if bt > (if self.blinkDouble then 0.4 else 0.2) then self.blinkT = -1 end
		return v
	end
	return 0
end

------------------------------------------------------------------ per frame
function Anim:Step(dt: number)
	dt = math.min(dt, 1 / 20)
	self.t += dt
	local idle = self:_idle(dt)
	local clip = self.clip
	local pose = idle
	if clip then
		clip.t += dt
		local ct = clip.t
		local cp = table.clone(idle)
		for ch, tr in clip.tracks do
			local v = sample(tr, ct)
			if clip.additive and clip.additive[ch] then cp[ch] = idle[ch] + v else cp[ch] = v end
		end
		if clip.events then
			for i, ev in clip.events do
				if not clip.fired[i] and ct >= ev[1] then
					clip.fired[i] = true
					if ev[3] then ev[3](self, clip) end
					if ev[2] then self:_fire(ev[2], ev[4]) end
				end
			end
		end
		if clip.root and self.root.Anchored then
			self.root.CFrame = clip.root(ct, self)
		end
		pose = cp
		if ct >= clip.dur then
			if clip.loop then clip.t = 0; clip.fired = {} else self:_advance() end
		end
	elseif self.follow and self.root.Anchored then
		local ok, cf = pcall(self.follow)
		if ok and cf then self.root.CFrame = cf end
	end
	-- crossfade from the pose at the moment of switching (no snapping)
	if self.fade < 1 then
		self.fade = math.min(1, self.fade + dt / math.max(self.fadeDur, 1e-3))
		local a = E.inOutSine(self.fade)
		local mixed = {}
		for _, ch in CHANNELS do mixed[ch] = lerp(self.snap[ch], pose[ch], a) end
		pose = mixed
	end
	self.last = pose

	-- gaze target
	local lookCh = 0
	if self.look then
		local p: Vector3? = nil
		if typeof(self.look) == "Vector3" then p = self.look
		elseif typeof(self.look) == "Instance" and self.look:IsA("BasePart") then p = self.look.Position
		elseif typeof(self.look) == "Instance" and self.look:IsA("Model") then p = self.look:GetPivot().Position end
		if p then
			local head = self.parts.Frosting.part.CFrame
			local rel = head:PointToObjectSpace(p)
			local yaw = math.atan2(-rel.X, -rel.Z)
			local pitch = math.atan2(rel.Y, Vector2.new(rel.X, rel.Z).Magnitude)
			self.lookYaw = clamp(yaw, -0.6, 0.6)
			self.lookPitch = clamp(pitch, -0.35, 0.45)
			lookCh = 1
		end
	end
	self.lookW += (lookCh - self.lookW) * math.min(1, dt * 10)
	local gazeYaw = pose.gazeYaw
	local gazePitch = pose.gazePitch
	local bodyYaw = pose.yaw
	if self.lookW > 0.001 then
		gazeYaw = lerp(gazeYaw, (self.lookYaw or 0) * 0.75 + pose.gazeYaw * 0.25, self.lookW)
		gazePitch = lerp(gazePitch, (self.lookPitch or 0) * 0.75 + pose.gazePitch * 0.25, self.lookW)
		bodyYaw += (self.lookYaw or 0) * 0.3 * self.lookW
	end

	-- secondary motion from how the body actually moved in the world
	local base = self.parts.CupcakeBase.part.CFrame
	local pos = base.Position
	local vel = if self.prevPos then (pos - self.prevPos) / dt else Vector3.zero
	local acc = (vel - self.prevVel) / dt
	self.prevPos, self.prevVel = pos, vel
	local accL = base:VectorToObjectSpace(acc)
	local k = self.k
	local pitchVel = (pose.pitch - self.prevPitch) / dt
	local rollVel = (pose.roll - self.prevRoll) / dt
	self.prevPitch, self.prevRoll = pose.pitch, pose.roll
	-- frosting lags the body: tilts against acceleration and rotation
	self.sFrostP.target = pose.frostPitch + clamp(accL.Z * 0.0022 / k, -0.16, 0.16) - clamp(pitchVel * 0.02, -0.12, 0.12)
	self.sFrostR.target = pose.frostRoll + clamp(accL.X * 0.0022 / k, -0.16, 0.16) - clamp(rollVel * 0.02, -0.12, 0.12)
	self.sFrostY.target = clamp(-accL.Y * 0.0004 / k, -0.06, 0.06)
	local fp = self.sFrostP:step(dt)
	local fr = self.sFrostR:step(dt)
	local fy = self.sFrostY:step(dt)
	-- candle lags the frosting a bit more, then the flame lags the candle
	self.sCandleP.target = fp * 1.4 + clamp(accL.Z * 0.003 / k, -0.25, 0.25) - clamp(pitchVel * 0.03, -0.2, 0.2)
	self.sCandleR.target = fr * 1.4 + clamp(accL.X * 0.003 / k, -0.25, 0.25) - clamp(rollVel * 0.03, -0.2, 0.2)
	local cpitch = self.sCandleP:step(dt)
	local croll = self.sCandleR:step(dt)
	self.sFlameP.target = cpitch * 1.6 + clamp(accL.Z * 0.004 / k, -0.4, 0.4)
	self.sFlameR.target = croll * 1.6 + clamp(accL.X * 0.004 / k, -0.4, 0.4)
	local flp = self.sFlameP:step(dt)
	local flr = self.sFlameR:step(dt)
	-- squash eases with a little jiggle
	self.sSquash.target = pose.s
	local s = clamp(self.sSquash:step(dt), 0.62, 1.38)

	-- write the rig
	local sy, sxz = s, 1 / math.sqrt(s)
	local function sc(cf: CFrame) return CFrame.new(cf.X * sxz, cf.Y * sy, cf.Z * sxz) * cf.Rotation end
	local writeSize = math.abs(s - self.lastWrittenS) > 0.0005
	for name, j in self.joints do
		if writeSize then j.j.C0 = sc(j.c0); j.j.C1 = sc(j.c1) end
	end
	local flick = 1 + 0.08 * math.sin(self.t * 31) + 0.05 * math.sin(self.t * 17.3)
	for name, p in self.parts do
		if name == "Flame" then
			p.part.Size = p.size * Vector3.new(sxz * (2 - flick), sy * flick, sxz * (2 - flick))
		elseif writeSize then
			p.part.Size = p.size * Vector3.new(sxz, sy, sxz)
		end
	end
	if self.light then self.light.Brightness = self.lightBase * (0.85 + 0.15 * flick) end
	self.lastWrittenS = s

	local J = self.joints
	J.BodyJoint.j.Transform = CFrame.new(pose.bx * k, pose.by * k, pose.bz * k) * CFrame.fromEulerAnglesYXZ(-pose.pitch, bodyYaw, pose.roll)
	J.FrostingJoint.j.Transform = CFrame.new(0, fy * k, 0) * CFrame.Angles(-fp, 0, fr)
	J.CandleJoint.j.Transform = CFrame.Angles(-cpitch, 0, croll)
	J.FlameJoint.j.Transform = CFrame.Angles(-(flp - cpitch), 0, flr - croll)
	local eye = CFrame.fromEulerAnglesYXZ(clamp(gazePitch, -0.5, 0.55), clamp(gazeYaw, -0.75, 0.75), 0)
	J.LeftEyeJoint.j.Transform = eye
	J.RightEyeJoint.j.Transform = eye
	local blink = self:_blink(self.t)
	if self.clip and self.clip.noBlink then blink = 0 end
	local lidL = clamp(math.max(pose.lid + pose.lidAsym, blink), -0.2, 1)
	local lidR = clamp(math.max(pose.lid - pose.lidAsym, blink), -0.2, 1)
	J.LeftLidJoint.j.Transform = CFrame.Angles(-lidL * LID_CLOSE, 0, -pose.lidTilt)
	J.RightLidJoint.j.Transform = CFrame.Angles(-lidR * LID_CLOSE, 0, pose.lidTilt)
	J.MouthJoint.j.Transform = CFrame.new(0, -math.max(pose.mouth, 0) * 0.05 * k, -math.max(pose.mouth, 0) * 0.02 * k) * CFrame.Angles(pose.mouth * 0.3, 0, 0)
end

------------------------------------------------------------------ hop maths
-- params: a (anticipation), T (air), h (height), settle, kind, plus rng-chosen flavour
local function hopParams(rng: Random, kind: string, dist: number, k: number)
	local p = { kind = kind }
	if kind == "long" then
		p.a = rng:NextNumber(0.32, 0.42); p.T = clamp(0.42 + dist * 0.035 / k * 0.55, 0.45, 0.7)
		p.h = rng:NextNumber(1.7, 2.2) * k / 0.55 * 0.55 * 1.6
		p.crouch = rng:NextNumber(0.68, 0.74); p.stretch = rng:NextNumber(1.2, 1.26)
		p.lean = rng:NextNumber(0.28, 0.36); p.settle = 0.3
		p.glance = if rng:NextNumber() < 0.5 then -0.4 else 0.4
		p.spin = rng:NextNumber(-0.25, 0.25); p.wiggle = rng:NextNumber(0.08, 0.14)
		p.land = rng:NextNumber(0.7, 0.75)
	elseif kind == "return" then
		p.a = rng:NextNumber(0.1, 0.15); p.T = clamp(0.3 + dist * 0.03 / k * 0.55, 0.3, 0.5)
		p.h = rng:NextNumber(0.9, 1.3) * k
		p.crouch = rng:NextNumber(0.76, 0.82); p.stretch = rng:NextNumber(1.18, 1.24)
		p.lean = rng:NextNumber(0.3, 0.42); p.settle = rng:NextNumber(0.14, 0.2)
		p.spin = if rng:NextNumber() < 0.22 then (if rng:NextNumber() < 0.5 then -1 else 1) * 2 * math.pi else rng:NextNumber(-0.3, 0.3)
		p.wiggle = rng:NextNumber(0.06, 0.14)
		p.land = rng:NextNumber(0.74, 0.8)
	else -- short
		p.a = rng:NextNumber(0.13, 0.19); p.T = clamp(0.3 + dist * 0.03 / k * 0.55, 0.3, 0.48)
		p.h = rng:NextNumber(0.7, 1.05) * k
		p.crouch = rng:NextNumber(0.78, 0.84); p.stretch = rng:NextNumber(1.12, 1.18)
		p.lean = rng:NextNumber(0.16, 0.26); p.settle = rng:NextNumber(0.18, 0.26)
		p.spin = rng:NextNumber(-0.15, 0.15); p.wiggle = rng:NextNumber(0.03, 0.08)
		p.land = rng:NextNumber(0.76, 0.82)
	end
	p.rollSide = if rng:NextNumber() < 0.5 then -1 else 1
	-- speed pass (Stark, 10 Dec): quicker hops; the wind-up stays, just snappier
	p.a = math.max(0.09, p.a * Anim.TIME_SCALE); p.T *= Anim.TIME_SCALE; p.settle *= Anim.TIME_SCALE
	p.dur = p.a + p.T + p.settle
	return p
end

-- in-place body tracks for a hop with anticipation, takeoff stretch, air, landing squash, rebound
local function hopTracks(p)
	local a, T, st = p.a, p.T, p.settle
	local L = a + T
	local tracks = {
		s = { { 0, 1 }, { a * 0.7, p.crouch, "outQuad" }, { a, p.crouch * 0.99 }, { a + 0.06, p.stretch, "outQuad" },
			{ a + T * 0.45, 1.03, "inOutSine" }, { L - 0.05, 1.07 }, { L, p.land, "inQuad" },
			{ L + st * 0.4, 1.06, "outQuad" }, { L + st * 0.75, 0.98 }, { L + st, 1 } },
		pitch = { { 0, 0 }, { a, p.lean * 0.7, "outQuad" }, { a + 0.07, p.lean, "outQuad" }, { a + T * 0.6, p.lean * 0.45 },
			{ L, -0.08, "inQuad" }, { L + st * 0.5, 0.06 }, { L + st, 0 } },
		roll = { { 0, 0 }, { a, 0 }, { a + T * 0.5, p.wiggle * p.rollSide }, { L, -p.wiggle * 0.3 * p.rollSide }, { L + st, 0 } },
		lid = { { 0, 0 }, { a * 0.6, 0.3, "outQuad" }, { a + 0.05, -0.1 }, { L, 0.05 }, { L + 0.05, 0.35, "outQuad" }, { L + st, 0 } },
		lidTilt = { { 0, 0 }, { a * 0.6, 0.18 }, { a + T * 0.5, 0.05 }, { L + st, 0 } },
		gazePitch = { { 0, 0 }, { a * 0.6, -0.1 }, { a + T * 0.5, 0.05 }, { L, -0.05 }, { L + st, 0 } },
		mouth = { { 0, 0 }, { a + 0.04, 0 }, { a + 0.12, 0.35 }, { L - 0.03, 0.2 }, { L + 0.05, 0 } },
	}
	if p.kind == "long" then
		-- the extra beat: tiny crouch, head tilt, quick glance, THEN the big jump
		local g = p.glance
		tracks.gazeYaw = { { 0, 0 }, { a * 0.2, g, "servo" }, { a * 0.5, g }, { a * 0.62, 0, "servo" }, { L + st, 0 } }
		tracks.roll = { { 0, 0 }, { a * 0.3, 0.14 * p.rollSide, "outBackSoft" }, { a * 0.7, 0.1 * p.rollSide }, { a, 0 },
			{ a + T * 0.5, p.wiggle * p.rollSide }, { L, -p.wiggle * 0.3 * p.rollSide }, { L + st, 0 } }
	end
	return tracks
end

-- Root motion for a hop from cf0 to ground point p1 (body faces the hop direction first)
local function hopRoot(cf0: CFrame, p1: Vector3, p)
	local p0 = cf0.Position
	local yaw0 = yawOf(cf0)
	local yaw1 = flatYawTo(p0, p1, yaw0)
	local dy = wrapAngle(yaw1 - yaw0)
	return function(t: number)
		local turn = E.outBackSoft(clamp(t / math.max(p.a * 0.85, 0.05), 0, 1))
		local yaw = yaw0 + dy * turn
		if t < p.a then
			return CFrame.new(p0) * CFrame.Angles(0, yaw, 0)
		end
		local u = clamp((t - p.a) / p.T, 0, 1)
		local pos = p0:Lerp(p1, u) + Vector3.new(0, 4 * p.h * u * (1 - u), 0)
		local spin = p.spin * E.inOutQuad(u)
		if u >= 1 then spin = p.spin end
		return CFrame.new(pos) * CFrame.Angles(0, yaw + spin, 0)
	end, yaw1
end

function Anim:_hopClip(p1: Vector3, p)
	local cf0 = self.root.CFrame
	local root, yaw1 = hopRoot(cf0, p1, p)
	local L = p.a + p.T
	local finalCF = CFrame.new(p1) * CFrame.Angles(0, yaw1 + p.spin, 0)
	return {
		dur = p.dur, tracks = hopTracks(p),
		root = function(t) if t >= L then return finalCF end return root(t) end,
		events = {
			{ p.a, "Takeoff", nil, { kind = p.kind } },
			{ L, "Land", nil, { kind = p.kind, intensity = 1 - p.land } },
		},
	}
end

------------------------------------------------------------------ public: travel
function Anim:HopTo(target: Vector3, opts: any?)
	opts = opts or {}
	local rng = Random.new(opts.seed or math.random(1, 1e9))
	local p1 = self:_groundAt(target)
	local dist = (Vector3.new(p1.X, 0, p1.Z) - Vector3.new(self.root.Position.X, 0, self.root.Position.Z)).Magnitude
	local p = hopParams(rng, opts.kind or (if dist > 3 * self.k / 0.55 then "long" else "short"), dist, self.k)
	self:_run({ function(s) return s:_hopClip(p1, p) end })
	return p.dur
end

-- Plans a purposeful but unpredictable chain of hops to a ground point and runs it.
function Anim:TravelTo(target: Vector3, opts: any?)
	opts = opts or {}
	local rng = Random.new(opts.seed or math.random(1, 1e9))
	local returning = opts.returning == true
	local k = self.k
	local from = self.root.Position
	local goal = self:_groundAt(target)
	local flatD = Vector3.new(goal.X - from.X, 0, goal.Z - from.Z)
	local D = flatD.Magnitude
	local dir = if D > 1e-3 then flatD.Unit else Vector3.zero
	local steps, total = {}, 0
	local done = 0
	local shortLen = function() return rng:NextNumber(2.0, 2.9) * k * Anim.HOP_LENGTH_SCALE end
	local longLen = function() return rng:NextNumber(4.6, 6.2) * k * Anim.HOP_LENGTH_SCALE end
	local guard = 0
	while D - done > 0.15 * k and guard < 200 do
		guard += 1
		local left = D - done
		local roll = rng:NextNumber()
		local kind, len
		if returning then
			kind = "return"; len = if roll < 0.3 and left > 5 * k then longLen() * 0.8 else shortLen() * 1.15
		elseif roll < 0.22 and left > 5 * k then
			kind = "long"; len = longLen()
		else
			kind = "short"; len = shortLen()
		end
		len = math.min(len, left)
		if left - len < 0.9 * k then len = left end -- don't leave a silly tiny last hop
		done += len
		local isLast = D - done <= 0.15 * k
		local pt = if isLast then goal else from + dir * done
		local p = hopParams(rng, kind, len, k)
		local double = (not returning) and kind == "short" and rng:NextNumber() < 0.25
		if double then -- two quick little hops in succession
			p.settle = 0.08
			p.dur = p.a + p.T + p.settle
		end
		local ptCopy, pCopy = pt, p
		table.insert(steps, function(s)
			local g = if isLast then ptCopy else s:_groundAt(ptCopy)
			return s:_hopClip(g, pCopy)
		end)
		total += p.dur
		-- occasional pause to look around (not after the last hop)
		if not isLast then
			local pauseChance = if returning then 0.06 else 0.14
			local r2 = rng:NextNumber()
			if r2 < pauseChance then
				local c = self:_buildClip(if returning then "Cupcake_PlayfulShake" else "Cupcake_Search", { seed = rng:NextInteger(1, 1e9) })
				table.insert(steps, function() return c end)
				total += c.dur
			end
		end
	end
	if #steps == 0 then return 0 end
	self:_run(steps)
	return total
end

-- From the hand (Root anchored at its current hand CFrame) down to the floor.
function Anim:ReleaseTo(target: Vector3, opts: any?)
	opts = opts or {}
	local rng = Random.new(opts.seed or math.random(1, 1e9))
	local k = self.k
	local cf0 = self.root.CFrame
	local p0 = cf0.Position
	local p1 = self:_groundAt(target)
	local yaw0 = yawOf(cf0)
	local yawJump = flatYawTo(p0, p1, yaw0)
	local yawEnd = if opts.faceToward then flatYawTo(p1, opts.faceToward, yawJump) else yawJump + rng:NextNumber(-0.6, 0.6)
	local A, T = 0.42, 0.46
	local L = A + T
	local spin = rng:NextNumber(0.35, 0.6) * (if rng:NextNumber() < 0.5 then -1 else 1)
	local apex = math.max(p0.Y, p1.Y) + 0.8 * k
	local side = if rng:NextNumber() < 0.5 then -1 else 1
	local look1, look2 = 0.5 * side, -0.5 * side
	local dur = L + 1.45
	local function rootAt(t: number)
		if t < A then
			local yaw = yaw0 + wrapAngle(yawJump - yaw0) * E.outQuad(clamp((t - 0.2) / 0.2, 0, 1))
			return CFrame.new(p0) * CFrame.Angles(0, yaw, 0)
		elseif t < L then
			local u = (t - A) / T
			-- arc through an apex above the start (it hops up and out, not just falls)
			local y = (1 - u) ^ 2 * p0.Y + 2 * (1 - u) * u * (2 * apex - (p0.Y + p1.Y) / 2) + u * u * p1.Y
			local xz = p0:Lerp(p1, u)
			return CFrame.new(xz.X, y, xz.Z) * CFrame.Angles(0, yawJump + spin * E.inOutQuad(u), 0)
		else
			local turn = E.outBackSoft(clamp((t - (L + 1.1)) / 0.3, 0, 1))
			return CFrame.new(p1) * CFrame.Angles(0, yawJump + spin + wrapAngle(yawEnd - yawJump - spin) * turn, 0)
		end
	end
	local clip = {
		dur = dur, root = rootAt,
		tracks = {
			-- 1 anticipation: compress, lean in, focus, a tiny preparatory wiggle
			s = { { 0, 1 }, { 0.18, 0.86, "outQuad" }, { 0.3, 0.84 }, { A - 0.02, 0.8, "inQuad" }, { A + 0.07, 1.2, "outQuad" },
				{ A + T * 0.5, 1.03 }, { L - 0.04, 1.08 }, { L, 0.72, "inQuad" }, { L + 0.1, 1.07, "outQuad" }, { L + 0.2, 0.97 }, { L + 0.3, 1 },
				-- 4 activation: an excited little bounce
				{ L + 0.72, 1 }, { L + 0.8, 0.86, "outQuad" }, { L + 0.88, 1.12, "outQuad" }, { L + 1.02, 1.0 }, { L + 1.08, 0.9, "inQuad" }, { L + 1.18, 1.03 }, { L + 1.3, 1 } },
			by = { { 0, 0 }, { L + 0.86, 0 }, { L + 0.96, 0.18, "outQuad" }, { L + 1.08, 0, "inQuad" } },
			pitch = { { 0, 0 }, { 0.2, 0.15, "outQuad" }, { A, 0.24 }, { A + 0.1, 0.32, "outQuad" }, { A + T * 0.6, 0.12 }, { L, -0.08, "inQuad" }, { L + 0.15, 0.06 }, { L + 0.3, 0 } },
			roll = { { 0, 0 }, { 0.1, 0.06, "servo" }, { 0.2, -0.06, "servo" }, { 0.3, 0 }, { A + T * 0.5, 0.1 * side }, { L, 0 }, { L + 0.3, 0 }, { L + 0.75, 0.0 }, { L + 0.9, -0.12 * side, "outBackSoft" }, { L + 1.1, 0 } },
			lid = { { 0, 0 }, { 0.15, 0.32, "outQuad" }, { A, 0.32 }, { A + 0.05, -0.1 }, { L, 0.05 }, { L + 0.05, 0.38, "outQuad" }, { L + 0.25, 0 },
				{ L + 0.3, -0.2, "servo" }, { L + 0.75, -0.2 }, { L + 0.85, 0.15 }, { L + 1.1, 0 } },
			lidTilt = { { 0, 0 }, { 0.15, 0.22 }, { A, 0.22 }, { A + 0.1, 0 }, { L + 0.7, 0 }, { L + 0.85, 0.2 }, { L + 1.2, 0.08 }, { dur, 0 } },
			gazeYaw = { { 0, 0 }, { L + 0.28, 0 }, { L + 0.34, look1, "servo" }, { L + 0.52, look1 }, { L + 0.58, look2, "servo" }, { L + 0.72, look2 }, { L + 0.78, 0, "servo" }, { L + 1.1, 0 },
				{ L + 1.16, wrapAngle(yawEnd - yawJump - spin) > 0 and 0.4 or -0.4, "servo" }, { L + 1.35, 0 } },
			gazePitch = { { 0, 0 }, { 0.15, -0.12 }, { A, -0.12 }, { A + 0.1, 0 }, { L + 0.3, 0.1 }, { L + 0.8, 0.1 }, { L + 1.0, 0 } },
			mouth = { { 0, 0 }, { A + 0.06, 0 }, { A + 0.14, 0.45 }, { L, 0.2 }, { L + 0.1, 0 }, { L + 0.8, 0 }, { L + 0.9, 0.5 }, { L + 1.2, 0.3 }, { dur, 0 } },
		},
		events = { { A, "Takeoff", nil, { kind = "release" } }, { L, "Land", nil, { kind = "release", intensity = 0.28 } }, { L + 0.85, "Excited" } },
	}
	self.held = false
	self:_run({ function() return clip end })
	return dur
end

-- Final big jump up into the hand. hand = CFrame or function returning the hand CFrame each frame.
function Anim:FinalJumpTo(hand: any, opts: any?)
	opts = opts or {}
	local rng = Random.new(opts.seed or math.random(1, 1e9))
	local k = self.k
	local getHand: () -> CFrame = if typeof(hand) == "function" then hand else function() return hand end
	local cf0 = self.root.CFrame
	local p0 = cf0.Position
	local yaw0 = yawOf(cf0)
	local A, T = 0.5, 0.55
	local L = A + T
	local settle = 0.55
	local dur = L + settle
	local side = if rng:NextNumber() < 0.5 then -1 else 1
	local function rootAt(t: number)
		local hcf = getHand()
		local hp = hcf.Position
		local yawH = flatYawTo(p0, hp, yaw0)
		if t < A then
			local yaw = yaw0 + wrapAngle(yawH - yaw0) * E.outBackSoft(clamp(t / 0.25, 0, 1))
			return CFrame.new(p0) * CFrame.Angles(0, yaw, 0)
		elseif t < L then
			local u = clamp((t - A) / T, 0, 1)
			local apex = math.max(p0.Y, hp.Y) + 1.1 * k
			local y = (1 - u) ^ 2 * p0.Y + 2 * (1 - u) * u * (2 * apex - (p0.Y + hp.Y) / 2) + u * u * hp.Y
			local xz = p0:Lerp(hp, E.inOutSine(u) * 0.5 + u * 0.5)
			local flatStart = CFrame.new(xz.X, y, xz.Z) * CFrame.Angles(0, yawH, 0)
			-- rotate toward the hand's orientation over the last half of the flight
			local w = E.inOutQuad(clamp((u - 0.4) / 0.6, 0, 1))
			return flatStart.Rotation:Lerp(hcf.Rotation, w) + Vector3.new(xz.X, y, xz.Z)
		end
		return hcf
	end
	local clip = {
		dur = dur, root = rootAt,
		tracks = {
			s = { { 0, 1 }, { 0.12, 0.9, "outQuad" }, { 0.22, 1.0 }, { A - 0.02, 0.66, "inQuad" }, { A + 0.08, 1.26, "outQuad" }, { A + T * 0.5, 1.05 }, { L - 0.03, 1.05 },
				{ L, 0.8, "inQuad" }, { L + 0.12, 1.08, "outQuad" }, { L + 0.25, 0.96 }, { L + 0.4, 1.02 }, { dur, 1 } },
			-- looks up at the hand, leans back as it flies up
			pitch = { { 0, 0 }, { 0.15, -0.08 }, { A - 0.05, 0.1 }, { A + 0.08, -0.22, "outQuad" }, { A + T * 0.7, -0.3 }, { L, -0.05 }, { L + 0.15, 0.08 }, { L + 0.35, 0 } },
			roll = { { 0, 0 }, { 0.12, 0.12 * side, "outBackSoft" }, { 0.3, 0.1 * side }, { A - 0.05, 0 }, { A + T * 0.5, -0.08 * side }, { L, 0 }, { L + 0.15, 0.05 * side }, { dur, 0 } },
			gazePitch = { { 0, 0 }, { 0.08, 0.4, "servo" }, { A + T * 0.6, 0.35 }, { L, 0 }, { dur, 0 } },
			gazeYaw = { { 0, 0 }, { 0.2, 0 }, { 0.26, 0.25 * side, "servo" }, { 0.36, 0.25 * side }, { 0.42, 0, "servo" }, { dur, 0 } },
			lid = { { 0, 0 }, { 0.1, -0.2 }, { A - 0.1, 0.3 }, { A + 0.05, -0.15 }, { L, 0 }, { L + 0.08, 0.5 }, { L + 0.45, 0.45 }, { dur, 0 } },
			lidTilt = { { 0, 0 }, { A - 0.15, 0.18 }, { A + 0.1, 0 }, { dur, 0 } },
			mouth = { { 0, 0 }, { A + 0.05, 0 }, { A + 0.15, 0.5 }, { L, 0.3 }, { L + 0.15, 0.1 }, { L + 0.3, 0.35 }, { dur, 0 } },
		},
		noBlink = false,
		events = { { A, "Takeoff", nil, { kind = "final" } }, { L, "Reattach" } },
		after = function(s) s.follow = getHand; s.held = true end,
	}
	self:_run({ function() return clip end })
	return dur
end

------------------------------------------------------------------ in-place clips
local function itemVisualGulp(self, item: Instance?)
	if not item or not item.Parent then return end
	local mouth = self.parts.Mouth.part
	local vis: Instance
	if item:IsA("BasePart") then vis = item:Clone()
	elseif item:IsA("Model") then vis = item:Clone() else return end
	for _, d in vis:GetDescendants() do
		if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then d:Destroy() end
	end
	local parts = {}
	if vis:IsA("BasePart") then table.insert(parts, vis) end
	for _, d in vis:GetDescendants() do if d:IsA("BasePart") then table.insert(parts, d) end end
	for _, p in parts do p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false end
	local hidden = {}
	local orig = {}
	if item:IsA("BasePart") then table.insert(orig, item) end
	for _, d in item:GetDescendants() do if d:IsA("BasePart") then table.insert(orig, d) end end
	for _, p in orig do hidden[p] = p.LocalTransparencyModifier; p.LocalTransparencyModifier = 1 end
	vis.Parent = workspace
	local startCF = if vis:IsA("Model") then vis:GetPivot() else (vis :: BasePart).CFrame
	local startScale = if vis:IsA("Model") then vis:GetScale() else 1
	local startSize = if vis:IsA("BasePart") then vis.Size else Vector3.one
	local t0 = os.clock()
	local c
	c = RunService.Heartbeat:Connect(function()
		local u = clamp((os.clock() - t0) / 0.28, 0, 1)
		local e = E.inQuad(u)
		local target = mouth.CFrame * CFrame.new(0, 0, -0.05)
		local cf = startCF:Lerp(target, e) * CFrame.Angles(0, e * 3, 0)
		local sc = math.max(0.02, 1 - e * 0.98)
		if vis:IsA("Model") then
			vis:ScaleTo(math.max(0.01, startScale * sc)); vis:PivotTo(cf)
		else
			(vis :: BasePart).Size = startSize * sc; (vis :: BasePart).CFrame = cf
		end
		if u >= 1 then c:Disconnect(); vis:Destroy() end
	end)
	-- gameplay removes or moves the real item; give it back its visibility shortly after in case it stays
	task.delay(2.5, function() for p, v in hidden do if p.Parent then p.LocalTransparencyModifier = v end end end)
end

local BUILDERS = {}

BUILDERS.Cupcake_Idle = function() return nil end

BUILDERS.Cupcake_Idle_LookAround = function(rng)
	local s = if rng:NextNumber() < 0.5 then 1 else -1
	return { dur = 2.0, tracks = {
		s = { { 0, 1 }, { 0.12, 0.94 }, { 0.25, 1 } }, -- tiny dip before it starts
		gazeYaw = { { 0, 0 }, { 0.2, 0.5 * s, "servo" }, { 0.6, 0.5 * s }, { 0.7, -0.5 * s, "servo" }, { 1.15, -0.5 * s }, { 1.25, 0.2 * s, "servo" }, { 1.75, 0.2 * s }, { 2.0, 0 } },
		gazePitch = { { 0, 0 }, { 1.2, 0 }, { 1.3, 0.22 }, { 1.75, 0.22 }, { 2.0, 0 } },
		yaw = { { 0, 0 }, { 0.35, 0.2 * s }, { 0.65, 0.2 * s }, { 0.95, -0.18 * s }, { 1.3, -0.12 * s }, { 2.0, 0 } },
		roll = { { 0, 0 }, { 0.35, -0.05 * s }, { 0.95, 0.05 * s }, { 2.0, 0 } },
	} }
end

BUILDERS.Cupcake_Idle_CuriousTilt = function(rng)
	local s = if rng:NextNumber() < 0.5 then 1 else -1
	local r = rng:NextNumber(0.22, 0.3) * s
	return { dur = 1.9, tracks = {
		gazePitch = { { 0, 0 }, { 0.12, 0.1, "servo" }, { 1.5, 0.12 }, { 1.9, 0 } },
		roll = { { 0, 0 }, { 0.1, -0.03 * s }, { 0.6, r, "inOutSine" }, { 1.3, r * 0.92 }, { 1.75, 0, "inOutSine" }, { 1.9, 0 } },
		pitch = { { 0, 0 }, { 0.6, 0.08 }, { 1.3, 0.08 }, { 1.75, 0 } },
		lidAsym = { { 0, 0 }, { 0.6, 0.22 * s }, { 1.3, 0.22 * s }, { 1.7, 0 } },
		mouth = { { 0, 0 }, { 0.6, 0.15 }, { 1.3, 0.15 }, { 1.7, 0 } },
	} }
end

-- in-place takeoff (for gameplay that owns its own arc): crouch, glance, stretch upward
BUILDERS.Cupcake_Takeoff = function(rng)
	local g = if rng:NextNumber() < 0.5 then 0.3 else -0.3
	return { dur = 0.42, tracks = {
		s = { { 0, 1 }, { 0.2, 0.78, "outQuad" }, { 0.3, 0.76 }, { 0.36, 1.2, "outQuad" }, { 0.42, 1.12 } },
		pitch = { { 0, 0 }, { 0.3, 0.22, "outQuad" }, { 0.42, 0.28 } },
		gazeYaw = { { 0, 0 }, { 0.06, g, "servo" }, { 0.14, g }, { 0.2, 0, "servo" } },
		lid = { { 0, 0 }, { 0.15, 0.32 }, { 0.36, -0.1 } },
		lidTilt = { { 0, 0 }, { 0.15, 0.2 }, { 0.42, 0.05 } },
		mouth = { { 0, 0 }, { 0.34, 0 }, { 0.42, 0.35 } },
	}, events = { { 0.33, "Takeoff" } } }
end

BUILDERS.Cupcake_Landing = function(rng, opts)
	local i = opts.intensity or 1
	return { dur = 0.38, tracks = {
		s = { { 0, 1.06 }, { 0.05, 1 - 0.26 * i, "inQuad" }, { 0.15, 1 + 0.07 * i, "outQuad" }, { 0.26, 0.98 }, { 0.38, 1 } },
		pitch = { { 0, 0.1 }, { 0.05, -0.08 }, { 0.18, 0.05 }, { 0.38, 0 } },
		lid = { { 0, 0 }, { 0.05, 0.4, "outQuad" }, { 0.25, 0 } },
		mouth = { { 0, 0.2 }, { 0.08, 0 } },
	}, events = { { 0.04, "Land", nil, { intensity = 0.26 * i } } } }
end

local function hopInPlace(kind)
	return function(rng, opts)
		local p = hopParams(rng, kind, 0, 1)
		p.h = if kind == "long" then 0.9 else 0.45
		local tr = hopTracks(p)
		local a, T = p.a, p.T
		tr.by = { { 0, 0 }, { a, 0 } }
		for i = 1, 8 do
			local u = i / 8
			table.insert(tr.by, { a + T * u, 4 * p.h * u * (1 - u), "linear" })
		end
		return { dur = p.dur, tracks = tr, events = { { a, "Takeoff" }, { a + T, "Land", nil, { intensity = 1 - p.land } } } }
	end
end
BUILDERS.Cupcake_Hop_Short = hopInPlace("short")
BUILDERS.Cupcake_Hop_Long = hopInPlace("long")
BUILDERS.Cupcake_Return = hopInPlace("return")

BUILDERS.Cupcake_Search = function(rng)
	-- pause, quick glances, a head tilt, then a little bounce to resume
	local o = { { 0.5, 0.15 }, { -0.5, 0.1 }, { 0.1, 0.35 } }
	for i = #o, 2, -1 do local j = rng:NextInteger(1, i); o[i], o[j] = o[j], o[i] end
	local tilt = if rng:NextNumber() < 0.5 then 0.2 else -0.2
	return { dur = 1.75, tracks = {
		s = { { 0, 1 }, { 0.08, 0.92 }, { 0.2, 1.0 }, { 1.4, 1 }, { 1.48, 0.86, "outQuad" }, { 1.58, 1.08, "outQuad" }, { 1.75, 1 } },
		by = { { 0, 0 }, { 1.5, 0 }, { 1.6, 0.12, "outQuad" }, { 1.72, 0, "inQuad" } },
		gazeYaw = { { 0, 0 }, { 0.15, o[1][1], "servo" }, { 0.45, o[1][1] }, { 0.52, o[2][1], "servo" }, { 0.82, o[2][1] }, { 0.89, o[3][1], "servo" }, { 1.25, o[3][1] }, { 1.35, 0, "servo" } },
		gazePitch = { { 0, 0 }, { 0.15, o[1][2] }, { 0.52, o[2][2] }, { 0.89, o[3][2] }, { 1.35, 0 } },
		yaw = { { 0, 0 }, { 0.3, o[1][1] * 0.25 }, { 0.65, o[2][1] * 0.25 }, { 1.0, o[3][1] * 0.25 }, { 1.4, 0 } },
		roll = { { 0, 0 }, { 0.9, 0 }, { 1.1, tilt, "outBackSoft" }, { 1.35, 0 } },
		lid = { { 0, 0 }, { 0.9, 0 }, { 1.0, 0.35 }, { 1.3, 0.35 }, { 1.4, -0.1 }, { 1.75, 0 } },
		lidAsym = { { 0, 0 }, { 1.0, tilt * 0.8 }, { 1.3, tilt * 0.8 }, { 1.4, 0 } },
		mouth = { { 0, 0 }, { 1.45, 0 }, { 1.55, 0.35 }, { 1.75, 0 } },
	} }
end

BUILDERS.Cupcake_Discovery = function(rng, opts)
	-- 1 recognition (sudden stop, eyes lock on) 2 excitement (two quick hops)
	return { dur = 1.45, noBlink = true, begin = function(self) if opts.target then self:LookAt(opts.target) end end, tracks = {
		s = { { 0, 1 }, { 0.05, 0.88, "outQuad" }, { 0.14, 1.04 }, { 0.22, 1 }, { 0.55, 1 },
			{ 0.62, 0.82, "outQuad" }, { 0.68, 1.16, "outQuad" }, { 0.84, 1.02 }, { 0.88, 0.8, "inQuad" }, { 0.93, 1.14, "outQuad" }, { 1.08, 1.0 }, { 1.12, 0.8, "inQuad" }, { 1.25, 1.05 }, { 1.45, 1 } },
		by = { { 0, 0 }, { 0.66, 0 }, { 0.77, 0.3, "outQuad" }, { 0.88, 0, "inQuad" }, { 1.0, 0.24, "outQuad" }, { 1.12, 0, "inQuad" } },
		pitch = { { 0, 0 }, { 0.06, 0.22, "servo" }, { 0.5, 0.2 }, { 0.62, 0.1 }, { 0.8, -0.05 }, { 1.0, 0.1 }, { 1.2, 0 } },
		yaw = { { 0, 0 }, { 0.66, 0 }, { 0.8, 0.25 }, { 1.0, -0.25 }, { 1.2, 0 } },
		lid = { { 0, 0 }, { 0.05, -0.3, "servo" }, { 0.55, -0.3 }, { 0.62, 0.3 }, { 0.7, -0.2 }, { 1.45, 0 } },
		mouth = { { 0, 0 }, { 0.5, 0.1 }, { 0.66, 0.6 }, { 1.3, 0.5 }, { 1.45, 0.2 } },
	}, events = { { 0.04, "Discover" }, { 0.66, "Excited" } } }
end

BUILDERS.Cupcake_Collect = function(rng, opts)
	-- crouch toward it, mouth opens, CHOMP, gulp, chew
	return { dur = 1.15, tracks = {
		s = { { 0, 1 }, { 0.15, 0.9, "outQuad" }, { 0.32, 0.86 }, { 0.38, 1.06, "outQuad" }, { 0.46, 0.9 }, { 0.62, 1.04 }, { 0.75, 0.94 }, { 0.88, 1.03 }, { 1.15, 1 } },
		pitch = { { 0, 0 }, { 0.12, -0.08 }, { 0.32, 0.5, "inQuad" }, { 0.4, 0.42 }, { 0.6, 0.05, "outQuad" }, { 1.15, 0 } },
		bz = { { 0, 0 }, { 0.32, -0.12, "inQuad" }, { 0.6, 0 } },
		mouth = { { 0, 0 }, { 0.12, 0.3 }, { 0.3, 1.0, "outQuad" }, { 0.36, -0.1, "servo" }, { 0.56, 0.0 }, { 0.64, 0.4 }, { 0.72, 0 }, { 0.82, 0.35 }, { 0.9, 0 } },
		lid = { { 0, 0 }, { 0.2, 0.3 }, { 0.36, 0.6 }, { 0.6, 0.55 }, { 0.9, 0.4 }, { 1.15, 0.1 } },
		lidTilt = { { 0, 0 }, { 0.25, 0.22 }, { 0.6, 0.1 }, { 1.15, 0 } },
		gazePitch = { { 0, 0 }, { 0.12, -0.3, "servo" }, { 0.36, -0.3 }, { 0.5, 0 } },
	}, events = {
		{ 0.3, "Chomp", function(self) itemVisualGulp(self, opts.item) end },
		{ 0.6, "Gulp" },
	} }
end

BUILDERS.Cupcake_Excited = function(rng)
	local s = if rng:NextNumber() < 0.5 then 1 else -1
	return { dur = 0.95, tracks = {
		s = { { 0, 1 }, { 0.1, 0.84, "outQuad" }, { 0.16, 1.16, "outQuad" }, { 0.36, 1.02 }, { 0.42, 0.82, "inQuad" }, { 0.48, 1.12, "outQuad" }, { 0.66, 1 }, { 0.72, 0.84, "inQuad" }, { 0.82, 1.04 }, { 0.95, 1 } },
		by = { { 0, 0 }, { 0.14, 0 }, { 0.27, 0.32, "outQuad" }, { 0.42, 0, "inQuad" }, { 0.56, 0.24, "outQuad" }, { 0.72, 0, "inQuad" } },
		yaw = { { 0, 0 }, { 0.14, 0 }, { 0.4, 0.45 * s, "outQuad" }, { 0.7, -0.3 * s }, { 0.95, 0 } },
		roll = { { 0, 0 }, { 0.27, 0.1 * s }, { 0.56, -0.1 * s }, { 0.85, 0 } },
		lid = { { 0, 0 }, { 0.1, 0.3 }, { 0.18, -0.25 }, { 0.8, -0.2 }, { 0.95, 0 } },
		mouth = { { 0, 0 }, { 0.16, 0.6 }, { 0.8, 0.5 }, { 0.95, 0.1 } },
	}, events = { { 0.15, "Excited" } } }
end

BUILDERS.Cupcake_PlayfulShake = function(rng)
	local s = if rng:NextNumber() < 0.5 then 1 else -1
	return { dur = 0.85, tracks = {
		s = { { 0, 1 }, { 0.1, 0.92 }, { 0.2, 1.02 }, { 0.85, 1 } },
		roll = { { 0, 0 }, { 0.1, -0.05 * s }, { 0.22, 0.2 * s, "servo" }, { 0.34, -0.2 * s, "servo" }, { 0.46, 0.17 * s, "servo" }, { 0.58, -0.12 * s, "servo" }, { 0.7, 0.05 * s }, { 0.85, 0 } },
		yaw = { { 0, 0 }, { 0.22, 0.1 * s }, { 0.34, -0.1 * s }, { 0.46, 0.08 * s }, { 0.6, 0 } },
		lid = { { 0, 0 }, { 0.15, 0.5 }, { 0.7, 0.45 }, { 0.85, 0 } },
		mouth = { { 0, 0 }, { 0.2, 0.5 }, { 0.7, 0.4 }, { 0.85, 0 } },
	} }
end

BUILDERS.Cupcake_Satisfied = function(rng, opts)
	local s = if rng:NextNumber() < 0.5 then 1 else -1
	return { dur = 1.4, tracks = {
		s = { { 0, 1 }, { 0.1, 0.88, "outQuad" }, { 0.2, 1.1, "outQuad" }, { 0.36, 1.0 }, { 0.42, 0.92 }, { 0.55, 1.02 }, { 1.4, 1 } },
		by = { { 0, 0 }, { 0.12, 0 }, { 0.25, 0.16, "outQuad" }, { 0.4, 0, "inQuad" } },
		roll = { { 0, 0 }, { 0.5, 0 }, { 0.8, 0.1 * s, "inOutSine" }, { 1.1, 0.06 * s }, { 1.4, 0 } },
		pitch = { { 0, 0 }, { 0.5, -0.06 }, { 1.2, -0.06 }, { 1.4, 0 } },
		lid = { { 0, 0 }, { 0.15, -0.1 }, { 0.45, 0.52, "inOutSine" }, { 1.2, 0.5 }, { 1.4, 0 } },
		lidTilt = { { 0, 0 }, { 0.45, -0.12 }, { 1.2, -0.12 }, { 1.4, 0 } },
		mouth = { { 0, 0 }, { 0.2, 0.45 }, { 0.45, 0.25 }, { 1.2, 0.25 }, { 1.4, 0 } },
	} }
end

BUILDERS.Cupcake_Startled = function(rng)
	local s = if rng:NextNumber() < 0.5 then 1 else -1
	return { dur = 2.1, noBlink = true, tracks = {
		s = { { 0, 1 }, { 0.04, 0.9 }, { 0.1, 1.25, "outQuad" }, { 0.26, 1.08 }, { 0.32, 0.76, "inQuad" }, { 0.42, 1.05 }, { 0.52, 1 } },
		by = { { 0, 0 }, { 0.05, 0 }, { 0.17, 0.42, "outQuad" }, { 0.32, 0, "inQuad" } },
		pitch = { { 0, 0 }, { 0.12, -0.25, "servo" }, { 0.32, 0.05 }, { 0.5, -0.06 }, { 1.0, -0.04 }, { 2.1, 0 } },
		lid = { { 0, 0 }, { 0.06, -0.35, "servo" }, { 0.9, -0.3 }, { 1.0, 0.35 }, { 1.85, 0.35 }, { 2.1, 0 } },
		lidTilt = { { 0, 0 }, { 0.06, -0.2 }, { 0.9, -0.2 }, { 1.0, 0.1 }, { 2.1, 0 } },
		mouth = { { 0, 0 }, { 0.06, 0.8, "servo" }, { 0.6, 0.6 }, { 0.9, 0.1 }, { 2.1, 0 } },
		-- frozen pause, then cautious slow looks
		gazeYaw = { { 0, 0 }, { 0.95, 0 }, { 1.3, 0.45 * s, "inOutSine" }, { 1.5, 0.45 * s }, { 1.85, -0.35 * s, "inOutSine" }, { 2.1, 0 } },
		yaw = { { 0, 0 }, { 0.95, 0 }, { 1.3, 0.1 * s }, { 1.85, -0.08 * s }, { 2.1, 0 } },
	}, events = { { 0.04, "Startled" } } }
end

BUILDERS.Cupcake_Reattach = function(rng)
	return { dur = 0.7, tracks = {
		s = { { 0, 0.82 }, { 0.12, 1.08, "outQuad" }, { 0.26, 0.95 }, { 0.4, 1.02 }, { 0.7, 1 } },
		pitch = { { 0, -0.05 }, { 0.15, 0.08 }, { 0.35, -0.02 }, { 0.7, 0 } },
		lid = { { 0, 0.5 }, { 0.3, 0.45 }, { 0.7, 0 } },
		mouth = { { 0, 0.3 }, { 0.3, 0.3 }, { 0.7, 0 } },
	}, events = { { 0, "Reattach" } } }
end

Anim.Clips = {
	"Cupcake_Idle", "Cupcake_Idle_LookAround", "Cupcake_Idle_CuriousTilt", "Cupcake_Release", "Cupcake_Takeoff",
	"Cupcake_Hop_Short", "Cupcake_Hop_Long", "Cupcake_Landing", "Cupcake_Search", "Cupcake_Discovery", "Cupcake_Excited",
	"Cupcake_Collect", "Cupcake_Return", "Cupcake_Return_FinalJump", "Cupcake_Reattach", "Cupcake_Startled",
	"Cupcake_Satisfied", "Cupcake_PlayfulShake",
}

function Anim:_buildClip(name: string, opts: any?)
	opts = opts or {}
	local b = BUILDERS[name]
	assert(b, "CupcakeAnimator: unknown clip " .. tostring(name))
	return b(Random.new(opts.seed or math.random(1, 1e9)), opts)
end

-- Play a clip. Hop/Release/FinalJump names with opts.to / opts.hand use root motion.
function Anim:Play(name: string, opts: any?): number
	opts = opts or {}
	if name == "Cupcake_Release" then
		return self:ReleaseTo(opts.to or (self.root.Position + self.root.CFrame.LookVector * 3 * self.k), opts)
	elseif name == "Cupcake_Return_FinalJump" then
		assert(opts.hand, "Cupcake_Return_FinalJump needs opts.hand (CFrame or function)")
		return self:FinalJumpTo(opts.hand, opts)
	elseif opts.to and (name == "Cupcake_Hop_Short" or name == "Cupcake_Hop_Long" or name == "Cupcake_Return") then
		local kind = if name == "Cupcake_Hop_Long" then "long" elseif name == "Cupcake_Return" then "return" else "short"
		return self:HopTo(opts.to, { kind = kind, seed = opts.seed })
	end
	if name == "Cupcake_Idle" then self:Stop(); return 0 end
	local clip = self:_buildClip(name, opts)
	self:_run({ function() return clip end })
	return clip.dur
end

return Anim

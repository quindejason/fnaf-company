--!nocheck
-- N4Wander (ServerScriptService, ModuleScript). u138, 20 Dec 2026, Hannah's Claude.
-- Hannah: "fredbear and chica both need to wander more ... they need to wander faster too like faster walking and no
-- running into objects, they need to navigate the map better and wander further and faster, cover more ground type so the
-- player doesnt know where they will be ... look towards sound they hear and pursue it pretty fast like 1.5x their
-- wandering speed, and if they aggro on a player by seeing them, they should pursue at 1.75x ... their head should only
-- follow you if they actually know ur there".
--
-- One object per brain (FreddyBrain = Fredbear, SpringtrapBrain = Chica), kept in their HF table (both brains are at
-- Luau's 200-local limit). It does three jobs:
--  1. WANDER GOALS. At startup it samples open floor every SAMPLE studs over every house floor slab, keeps the points
--     where the whole body fits (nothing solid within BODY_R at body height), groups them into CELL x CELL stud cells per
--     floor. A pick: a reachable point on the animatronic's floor, 22+ studs away, in a cell it hasn't been to in its last
--     N4WanderMemory picks, weighted toward far cells with a random factor (so the route is never the same twice). With
--     chance N4WanderHuntBias it picks the cell of a sound it heard in the last 25 s instead. Each pick is checked with
--     PathfindingService (agent r 2.25, h 8.75, no jumping, every waypoint on the same floor) before it is used.
--     On arrival it may stop and look round (N4WanderPauseChance, 0.8 to 2.2 s), otherwise it walks straight on.
--     Stuck: no 1-stud progress toward the goal for N4WanderStuckTime s -> that point is banned for 60 s, a new goal is
--     picked (counted in the model attribute WanderStuck).
--  2. SPEEDS in studs/s: walk W = model attribute WanderSpeed (Chica 8, Fredbear 9); investigate a sound N4InvestMult x W
--     (1.5); chase after seeing someone N4ChaseMult x W (1.75); chase while only tracking by ear N4InvestMult x W.
--     All scaled by Difficulty.speed() in the brain, like before.
--  3. HEAD / EYES. The server owns where the head looks (relative to the body): attribute HeadYaw (rad, + = left),
--     HeadPitch (rad), LookUid (UserId of the player it actually SEES, else 0), LookMode ('see' | 'track' | 'hear' |
--     'scan'). The brain's sight cone is centred on heading + HeadYaw, so the vision really comes from the eyes.
--     FreddyView (client) aims the head at your camera only when LookUid is you; otherwise it turns the head by
--     HeadYaw/HeadPitch, so a head never follows a player the animatronic doesn't know about.
local Players = game:GetService('Players')
local PathfindingService = game:GetService('PathfindingService')
local HomeFloor = require(script.Parent:WaitForChild('HomeFloor'))
local N4Chase = require(script.Parent:WaitForChild('N4Chase'))

local M = {}
M.__index = M

local DEFAULTS = {
	N4InvestMult = 1.5, N4ChaseMult = 1.75, N4WanderMemory = 5, N4WanderHuntBias = 0.25, N4WanderPauseChance = 0.4,
	N4WanderStuckTime = 4, N4WanderMinDist = 22, N4UnseenBoost = 1, N4TurnPatrol = 2.8, N4HeadHearHold = 4,
	N4HeadRate = 4.5, N4HeadMaxDeg = 75,
}
function M.get(name: string): number
	local v = workspace:GetAttribute(name)
	if type(v) == 'number' then return v end
	return DEFAULTS[name] or 0
end
local function flat(v: Vector3): Vector3 return Vector3.new(v.X, 0, v.Z) end
local function wrap(a: number): number return (a + math.pi) % (2 * math.pi) - math.pi end

-------------------------------------------------------------------------------------------------- the point grid (shared)
local SAMPLE, CELL, BODY_R = 5, 24, 2.6
local grid = nil :: any
local function buildGrid(FLOOR: number)
	if grid then return grid end
	local F = workspace:WaitForChild('Facility')
	local floors = F:WaitForChild('Walls'):WaitForChild('Floors')
	-- solids = every collidable part in the house except floor slabs and anything marked FreddyPass (they walk through it)
	local solids = {}
	for _, d in ipairs(F:GetDescendants()) do
		if d:IsA('BasePart') and d.CanCollide and not d:IsDescendantOf(floors) and not d:GetAttribute('FreddyPass') then
			table.insert(solids, d)
		end
	end
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include; op.RespectCanCollide = true
	op.FilterDescendantsInstances = solids
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.RespectCanCollide = true
	rp.FilterDescendantsInstances = { F }
	local g = { [1] = {}, [2] = {}, cells = { [1] = {}, [2] = {} } }
	local seen = {}
	for _, s in ipairs(floors:GetChildren()) do
		if s:IsA('BasePart') and s.Size.Y <= 3.1 and s.Size.X > 6 and s.Size.Z > 6 then
			local top = s.Position.Y + s.Size.Y / 2
			local x0, x1 = s.Position.X - s.Size.X / 2 + 2.5, s.Position.X + s.Size.X / 2 - 2.5
			local z0, z1 = s.Position.Z - s.Size.Z / 2 + 2.5, s.Position.Z + s.Size.Z / 2 - 2.5
			for x = math.ceil(x0 / SAMPLE) * SAMPLE, x1, SAMPLE do
				for z = math.ceil(z0 / SAMPLE) * SAMPLE, z1, SAMPLE do
					local key = x .. ',' .. z .. ',' .. math.floor(top / 10)
					if not seen[key] then
						seen[key] = true
						-- the walkable surface here really is this slab (nothing standing on it, not under another floor)
						local hit = workspace:Raycast(Vector3.new(x, top + 9, z), Vector3.new(0, -10, 0), rp)
						if hit and math.abs(hit.Position.Y - top) < 0.6 and hit.Instance:IsDescendantOf(floors) then
							local fl = HomeFloor.floorOf(top + 0.5)
							local p = Vector3.new(x, top, z)
							if N4Chase.inHouse(p) and #workspace:GetPartBoundsInRadius(p + Vector3.new(0, 1.25 + BODY_R + 0.3, 0), BODY_R, op) == 0
								and #workspace:GetPartBoundsInRadius(p + Vector3.new(0, 6.5, 0), BODY_R, op) == 0 then
								local c = math.floor(x / CELL) .. ':' .. math.floor(z / CELL)
								table.insert(g[fl], { p = p, c = c })
								g.cells[fl][c] = (g.cells[fl][c] or 0) + 1
							end
						end
					end
				end
			end
		end
	end
	grid = g
	return g
end
function M.grid(FLOOR: number) return buildGrid(FLOOR) end

local pathCheck = PathfindingService:CreatePath({ AgentRadius = 2.25, AgentHeight = 8.75, AgentCanJump = false, WaypointSpacing = 6 })

-------------------------------------------------------------------------------------------------- per-brain object
function M.new(model: Model, FLOOR: number, defaultWalk: number)
	if model:GetAttribute('WanderSpeed') == nil then model:SetAttribute('WanderSpeed', defaultWalk) end
	local self = setmetatable({
		model = model, FLOOR = FLOOR,
		goal = nil :: Vector3?, goalCell = nil :: string?, bestD = math.huge, bestT = 0,
		pauseUntil = 0, picking = false, recent = {}, bad = {},
		mvCache = {},
		-- head
		headYaw = 0, headPitch = 0, glanceYaw = 0, glanceUntil = 0, nextGlance = 0, seed = math.random() * 100,
		pubT = 0, lookUid = 0, lookMode = 'scan',
		-- coverage stats (debug attributes on the model)
		visits = {}, statT = 0, lastP = nil :: Vector3?, dist = 0, stuck = 0, walkT = 0,
	}, M)
	task.spawn(function() buildGrid(FLOOR) end)
	return self
end

function M:walk(): number return (self.model:GetAttribute('WanderSpeed') :: number?) or 8 end
function M:investSpeed(): number return self:walk() * M.get('N4InvestMult') end
function M:chaseSpeed(seen: boolean): number return self:walk() * (seen and M.get('N4ChaseMult') or M.get('N4InvestMult')) end
-- gait factor for a ground speed (studs/s): bisection on the brain's own Gait.speedFor (cached per 0.25 studs/s)
function M:mvFor(want: number, speedFor: (number) -> number): number
	local k = math.floor(want * 4 + 0.5)
	local c = self.mvCache[k]
	if c then return c end
	local lo, hi = 0, 8
	for _ = 1, 26 do local m = (lo + hi) / 2; if speedFor(m) < want then lo = m else hi = m end end
	c = (lo + hi) / 2
	self.mvCache[k] = c
	return c
end

-- a reachable wander point on `floor` (yields: pathfinding). hint = a heard sound to bias toward, or nil
function M:pick(here: Vector3, floor: number, hint: Vector3?)
	local g = buildGrid(self.FLOOR)
	local pts = g[floor]
	if not pts or #pts == 0 then return nil end
	local now = os.clock()
	local recent = {}
	for _, c in ipairs(self.recent) do recent[c] = true end
	local myCell = math.floor(here.X / CELL) .. ':' .. math.floor(here.Z / CELL)
	recent[myCell] = true
	local minD = M.get('N4WanderMinDist')
	local cand = {}
	local useHint = hint and HomeFloor.floorOf(hint.Y + 0.5) == floor and math.random() < M.get('N4WanderHuntBias')
	for _, q in ipairs(pts) do
		local d = flat(q.p - here).Magnitude
		local banned = self.bad[q] and self.bad[q] > now
		if not banned and d >= minD then
			local w
			if useHint then
				w = 1 / (1 + flat(q.p - hint).Magnitude)            -- closest to the sound wins
			elseif not recent[q.c] then
				w = (d ^ 0.8) * (0.35 + math.random() * 1.3)         -- far cells preferred, but randomly
			end
			if w then table.insert(cand, { q = q, w = w }) end
		end
	end
	if #cand == 0 then   -- everything nearby is "recent": forget the memory and allow any far point
		table.clear(self.recent)
		for _, q in ipairs(pts) do
			if flat(q.p - here).Magnitude >= minD * 0.6 and not (self.bad[q] and self.bad[q] > now) then
				table.insert(cand, { q = q, w = math.random() })
			end
		end
	end
	table.sort(cand, function(a, b) return a.w > b.w end)
	local from = here + Vector3.new(0, 1, 0)
	for i = 1, math.min(5, #cand) do
		local q = cand[i].q
		local ok = pcall(function() pathCheck:ComputeAsync(from, q.p + Vector3.new(0, 1, 0)) end)
		if ok and pathCheck.Status == Enum.PathStatus.Success then
			local same = true
			for _, w in ipairs(pathCheck:GetWaypoints()) do
				if HomeFloor.floorOf(w.Position.Y + 0.5) ~= floor then same = false; break end
			end
			if same then return q end
		end
		self.bad[q] = now + 60
	end
	return nil
end

-- call every frame while wandering (patrol, not homing). Returns the goal to walk to, or nil to stand and look round.
function M:wander(here: Vector3, floor: number, now: number, hint: Vector3?): Vector3?
	if now - (self.lastCall or 0) > 0.5 then self.bestD, self.bestT, self.anchor = math.huge, now, nil end   -- back from a chase/search: fresh progress clock
	self.lastCall = now
	if now < self.pauseUntil then return nil end
	if self.goal then
		local d = flat(self.goal - here).Magnitude
		if d < 3.5 then
			table.insert(self.recent, self.goalCell); while #self.recent > M.get('N4WanderMemory') do table.remove(self.recent, 1) end
			self.goal = nil
			if math.random() < M.get('N4WanderPauseChance') then self.pauseUntil = now + 0.8 + math.random() * 1.4; return nil end
		elseif not self.anchor or flat(here - self.anchor).Magnitude > 2.5 or d < self.bestD - 1 then
			-- progress = really moving (2.5+ studs from where it was) or getting closer. A route that first leads away
			-- from the goal (round a wall to a doorway) is not "stuck"
			self.anchor, self.bestD, self.bestT = here, math.min(d, self.bestD), now
		elseif now - self.bestT > M.get('N4WanderStuckTime') then
			-- no real progress: ban this point for a minute and go somewhere else
			if self.goalQ then self.bad[self.goalQ] = now + 60 end
			self.goal = nil
			self.stuck += 1
			self.model:SetAttribute('WanderStuck', self.stuck)
		end
	end
	if not self.goal and not self.picking then
		self.picking = true
		task.spawn(function()
			local q = self:pick(here, floor, hint)
			self.picking = false
			if q then
				self.goal, self.goalQ, self.goalCell, self.bestD, self.bestT = q.p, q, q.c, math.huge, os.clock()
			end
		end)
	end
	return self.goal
end
function M:clear() self.goal, self.goalQ = nil, nil; self.pauseUntil = 0 end
function M:pausing(now: number): boolean return now < self.pauseUntil end

-------------------------------------------------------------------------------------------------- head and eyes
-- look: { at = Vector3? (world point it believes the player/sound is at), uid = number? (a player it SEES), mode = string }
-- Returns the head yaw (relative to the body) the sight cone should use this frame.
function M:head(dt: number, now: number, heading: number, eye: Vector3, look: any, moving: boolean): number
	local maxYaw = math.rad(M.get('N4HeadMaxDeg'))
	local wantYaw, wantPitch, rate = 0, 0, M.get('N4HeadRate')
	if look and look.at then
		local to = look.at - eye
		local f = flat(to)
		if f.Magnitude > 0.5 then
			wantYaw = wrap(math.atan2(-f.X, -f.Z) - heading)
			wantPitch = math.atan2(to.Y, f.Magnitude)
		end
		rate = look.uid and 7 or 5
	else
		-- nothing known: a natural idle scan. Slow drifting look left and right, now and then a quick glance to one side
		local t = now + self.seed
		local amp = moving and 0.55 or 1
		wantYaw = (0.5 * math.sin(t * 0.43) + 0.22 * math.sin(t * 1.21 + 1.7)) * amp
		wantPitch = -0.08 + 0.06 * math.sin(t * 0.31)
		if now > self.nextGlance then
			self.nextGlance = now + 3 + math.random() * 4
			self.glanceUntil = now + 0.6 + math.random() * 0.7
			self.glanceYaw = (math.random() < 0.5 and -1 or 1) * math.rad(35 + math.random() * 35)
		end
		if now < self.glanceUntil then wantYaw = self.glanceYaw; rate = 6 else rate = 2.2 end
	end
	wantYaw = math.clamp(wantYaw, -maxYaw, maxYaw)
	wantPitch = math.clamp(wantPitch, -math.rad(35), math.rad(35))
	local k = 1 - math.exp(-rate * dt)
	self.headYaw += (wantYaw - self.headYaw) * k
	self.headPitch += (wantPitch - self.headPitch) * k
	self.lookUid = (look and look.uid) or 0
	self.lookMode = (look and look.mode) or 'scan'
	return self.headYaw
end
-- forward direction of the eyes (sight cone axis)
function M:eyeDir(heading: number): Vector3
	local a = heading + self.headYaw
	return Vector3.new(-math.sin(a), 0, -math.cos(a))
end

-------------------------------------------------------------------------------------------------- publish + stats
function M:tick(dt: number, now: number, here: Vector3, floor: number, walking: boolean)
	-- coverage: distinct cells visited in the last 60 s, total distance walked, time spent walking while wandering
	if self.lastP then
		local step = flat(here - self.lastP).Magnitude
		if step < 5 then self.dist += step end
	end
	self.lastP = here
	if walking then self.walkT += dt end
	self.pubT += dt
	if self.pubT >= 1 / 30 then
		self.pubT = 0
		local m = self.model
		m:SetAttribute('HeadYaw', math.floor(self.headYaw * 1000) / 1000)
		m:SetAttribute('HeadPitch', math.floor(self.headPitch * 1000) / 1000)
		if m:GetAttribute('LookUid') ~= self.lookUid then m:SetAttribute('LookUid', self.lookUid) end
		if m:GetAttribute('LookMode') ~= self.lookMode then m:SetAttribute('LookMode', self.lookMode) end
	end
	if now > self.statT then
		self.statT = now + 0.5
		local c = floor .. '/' .. math.floor(here.X / CELL) .. ':' .. math.floor(here.Z / CELL)
		self.visits[c] = now
		local n = 0
		for k, t in pairs(self.visits) do if now - t < 60 then n += 1 else self.visits[k] = nil end end
		local m = self.model
		m:SetAttribute('WanderCells60', n)
		m:SetAttribute('WanderDist', math.floor(self.dist))
		m:SetAttribute('WanderGoal', self.goal)
	end
end

return M

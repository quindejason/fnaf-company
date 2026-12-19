-- u126 Freddle Buddy AI (Night 4 place 111983232059145, saved v181, 19 Dec 2026).
-- This is the block of StarterPlayer.StarterPlayerScripts.N4ItemsClient from the u126 comment down to (not including)
-- `local function watchBuddy`, copied out of Studio for reference. It replaced the old u116/u117 "spot around the owner"
-- follower (KEEP / b.ang / b.rad / b.nextPick / hide-behind-owner). The live copy is in Studio; read it there first.
-- Other u126 edits in the same script (not in this file):
--   * dangerNear(p) now returns (distance, position) of the nearest animatronic/Freddle
--   * type Buddy gained `gy: number` (its own floor height) and `ai: any` (the BA state below)
--   * syncBuddy initialises gy = start.Y - 3 and ai = { mode="idle", act="watch", reset=true, ... }
--   * setHeld(false) sets b.ai.reset = true (it lands on the floor where you set it down, then wanders back to the ring)
--   * the header comment of the script
-- Lines 1-12 of the script and everything above `type Buddy` (pose, rig, seatCF, sit, holdArm, ease, rp) are unchanged.

-- u126 (19 Dec 2026, Hannah: "freddle buddy has his own pathing separate from the player, so he only tries to stay within a
-- radius of the player ... avoid a radius of areas TOO close to the player so its like a donut of area he stays in and
-- kinda does his own thing ... when the player jumps freddle shouldnt jump"). The Buddy is no longer pinned to an offset
-- from its owner. It keeps its OWN position and its OWN floor height (a ray under ITS feet, never the owner's height), and
-- uses the owner for one thing only: the ring ("donut") between INNER and OUTER studs around the owner's feet.
--   * in the ring it does its own thing: walks (PathfindingService, its own small agent, so never through walls or over
--     furniture) to a random floor spot or to something interesting in the ring (a scrap spot, a locker, furniture), then
--     sits on the floor, looks around, sniffs at the thing, watches its owner or waves at them
--   * too close (inside INNER, e.g. the owner walks at it): it trots back out to the ring, same side, by path; KEEP is the
--     old u117 hard floor that still applies frame by frame if there is room behind it
--   * too far, or on another floor: it runs back by path (stairs included) to the near side of the ring
--   * very far (SNAP: respawn, rift, a hide spot), or stuck (4 failed paths) while you can't see it: it pops to an unseen
--     ring spot behind the owner
--   * an animatronic or a Freddle within 18 studs: it runs to the ring spot furthest from it and cowers there
-- Tunables: number attributes on ReplicatedStorage.FreddleBuddy named Buddy<KEY> (BuddyINNER, BuddyOUTER, BuddyKEEP,
-- BuddyWALK, BuddyBRISK, BuddyRUN, BuddySNAP); missing = the defaults below. Everything lives in the BA table because this
-- script is close to Luau's 200 top-level locals.
local BA: any = { INNER = 8, OUTER = 24, KEEP = 4.5, WALK = 7, BRISK = 12, RUN = 19, SNAP = 70, interest = {}, interestT = -100 }
BA.PFS = game:GetService("PathfindingService")
BA.agent = { AgentRadius = 1.5, AgentHeight = 4, AgentCanJump = false, AgentCanClimb = false, WaypointSpacing = 3 }
BA.op = OverlapParams.new(); BA.op.FilterType = Enum.RaycastFilterType.Exclude; BA.op.RespectCanCollide = true
function BA.cfg(k: string): number
	local src = RS:FindFirstChild("FreddleBuddy")
	local v = src and src:GetAttribute("Buddy" .. k)
	return if type(v) == "number" then v else BA[k]
end
-- floor height under p (ray from p+up down to p-down), walkable surfaces only
function BA.ground(p: Vector3, up: number, down: number): number?
	local hit = workspace:Raycast(p + Vector3.new(0, up, 0), Vector3.new(0, -(up + down), 0), rp)
	return if hit and hit.Normal.Y > 0.6 then hit.Position.Y else nil
end
-- a clear floor spot at (x, z) on the floor at about refY (not a table top, not inside a wall or furniture), or nil
function BA.floor(x: number, z: number, refY: number): Vector3?
	local hit = workspace:Raycast(Vector3.new(x, refY + 3.5, z), Vector3.new(0, -7, 0), rp)
	if not hit or hit.Normal.Y < 0.8 or math.abs(hit.Position.Y - refY) > 2.5 then return nil end
	if #workspace:GetPartBoundsInBox(CFrame.new(hit.Position + Vector3.new(0, 2.4, 0)), Vector3.new(3, 3.6, 3), BA.op) > 0 then return nil end
	return hit.Position
end
-- can I (this client) see a Buddy standing at p?
function BA.seen(p: Vector3): boolean
	local cam = workspace.CurrentCamera
	local q = p + Vector3.new(0, 1.8, 0)
	local v, on = cam:WorldToViewportPoint(q)
	if not on or v.Z <= 0 then return false end
	return workspace:Raycast(cam.CFrame.Position, q - cam.CFrame.Position, rp) == nil
end
-- things worth a look: scrap spots, lockers, and furniture-sized pieces of each room
function BA.gather()
	local list = {}
	local F = workspace:FindFirstChild("Facility")
	local function add(c: Instance)
		local cf, sz
		if c:IsA("Model") then cf, sz = c:GetBoundingBox() elseif c:IsA("BasePart") then cf, sz = c.CFrame, c.Size else return end
		if math.max(sz.X, sz.Z) < 11 and sz.Y < 10 then table.insert(list, { p = cf.Position, r = math.max(sz.X, sz.Z) / 2 }) end
	end
	if F then
		for _, n in ipairs({ "ScrapSpots", "HideSpots" }) do
			local fo = F:FindFirstChild(n)
			if fo then for _, c in ipairs(fo:GetChildren()) do add(c) end end
		end
		local so = F:FindFirstChild("Solids")
		if so then for _, room in ipairs(so:GetChildren()) do for _, c in ipairs(room:GetChildren()) do add(c) end end end
	end
	BA.interest = list
end
-- a ring spot around O (the owner's feet), lo..hi studs out. prefer: a flat unit direction to stay near; avoid: a point to
-- get away from; interest: try a prop first. Returns the floor spot and, for a prop, the point to look at there.
function BA.point(O: Vector3, lo: number, hi: number, prefer: Vector3?, avoid: Vector3?, interest: boolean, from: Vector3): (Vector3?, Vector3?)
	if interest and #BA.interest > 0 then
		for _ = 1, 6 do
			local it = BA.interest[math.random(1, #BA.interest)]
			local d = Vector3.new(it.p.X - O.X, 0, it.p.Z - O.Z).Magnitude
			if d > lo - it.r and d < hi + it.r and math.abs(it.p.Y - O.Y) < 9 then
				local side = Vector3.new(from.X - it.p.X, 0, from.Z - it.p.Z)
				side = if side.Magnitude > 0.1 then side.Unit else Vector3.xAxis
				side = CFrame.Angles(0, math.rad(math.random(-50, 50)), 0):VectorToWorldSpace(side)
				local q = it.p + side * (it.r + 2)
				local dq = Vector3.new(q.X - O.X, 0, q.Z - O.Z).Magnitude
				if dq > lo and dq < hi and (q - from).Magnitude > 4 then
					local f = BA.floor(q.X, q.Z, O.Y)
					if f then return f, it.p end
				end
			end
		end
	end
	local best, bestS = nil, -math.huge
	for _ = 1, 8 do
		local a = math.random() * 2 * math.pi
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		if prefer then
			dir = prefer + dir * 0.9
			dir = if dir.Magnitude > 0.05 then dir.Unit else prefer
		end
		local q = O + dir * (lo + math.random() * (hi - lo))
		local f = BA.floor(q.X, q.Z, O.Y)
		if f then
			if not avoid and not prefer then
				if (f - from).Magnitude > 5 then return f, nil end   -- a real walk, not a shuffle on the spot
				continue
			end
			local s = if avoid then (f - avoid).Magnitude else -(f - from).Magnitude
			if s > bestS then best, bestS = f, s end
		end
	end
	return best, nil
end
-- path from where it stands to goal, in the background; on success it starts walking it in `mode`
function BA.path(b: any, goal: Vector3, mode: string, maxLen: number, lookAt: Vector3?)
	local ai = b.ai
	if ai.busy then return end
	ai.busy = true
	local from = b.pos
	task.spawn(function()
		local path = BA.PFS:CreatePath(BA.agent)
		local ok = pcall(function() path:ComputeAsync(from + Vector3.new(0, 1, 0), goal + Vector3.new(0, 1, 0)) end)
		ai.busy = false
		if not b.r.m.Parent then return end
		if ok and path.Status == Enum.PathStatus.Success then
			local pts, len, last = {}, 0, from
			for i, w in ipairs(path:GetWaypoints()) do
				if i > 1 then table.insert(pts, w.Position); len += (w.Position - last).Magnitude; last = w.Position end
			end
			if #pts > 0 and len <= maxLen then
				ai.way, ai.wi, ai.tgt, ai.mode, ai.lookAt, ai.fails = pts, 1, goal, mode, lookAt, 0
				ai.prog, ai.progP, ai.act = os.clock(), b.pos, "walk"
				return
			end
		end
		ai.fails += 1
	end)
end
-- what it does when it gets somewhere (or gets bored standing)
function BA.activity(b: any, now: number, lookAt: Vector3?)
	local ai = b.ai
	local r = math.random()
	ai.mode, ai.lookAt = "idle", nil
	if lookAt then ai.act, ai.actT, ai.lookAt = "inspect", now + 2.5 + math.random() * 2.5, lookAt
	elseif r < 0.3 then ai.act, ai.actT = "look", now + 3 + math.random() * 3
	elseif r < 0.42 and now - ai.waved > 25 then ai.act, ai.actT, ai.waved = "wave", now + 2.2, now
	elseif r < 0.62 then ai.act, ai.actT = "sit", now + 5 + math.random() * 5
	else ai.act, ai.actT = "watch", now + 1.5 + math.random() * 2.5 end
	ai.actS = now
end
RunService.RenderStepped:Connect(function(dt)
	dt = math.min(dt, 0.1)
	local skip = {}
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(skip, p.Character) end end
	for _, b in pairs(buddies) do table.insert(skip, b.r.m) end
	rp.FilterDescendantsInstances = skip
	BA.op.FilterDescendantsInstances = skip
	local now = os.clock()
	if now - BA.interestT > 20 then BA.interestT = now; BA.gather() end
	for plr, b in pairs(buddies) do
		local ch = plr.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hidden = plr:GetAttribute("Hiding") or plr:GetAttribute("Spectating")
		if not root or hidden then b.h = 0; b.r.m:PivotTo(CFrame.new(0, -500, 0)); b.ai.way = nil; continue end
		-- the light flickers now and then, like a tired tube
		if b.light then
			if now > b.flick then b.flick = now + 2 + math.random() * 6 end
			local f = b.flick - now
			local full = 0.9 - 0.45 * b.h   -- half as bright beside its carrier's face
			b.light.Brightness = if f < 0.18 then full * (0.35 + 0.65 * math.abs(math.sin(f * 90))) else full
		end
		local fear, dangerP = dangerNear(b.pos)
		local scared = math.clamp((40 - fear) / 25, 0, 1)        -- shivers from 40 studs, fully scared at 15
		-- held: in first person yours sits low on the left of your view (your lantern is on the right); from outside, and for
		-- everyone else, it sits on the carrier's left arm. u119: it is scooped up and set down over LIFT_TIME, not swapped
		local heldNow = if plr == me then b.held else plr:GetAttribute("BuddyHeld") == true
		if heldNow and b.h == 0 then b.waveT = now + LIFT_TIME end   -- waves once it is up
		b.h = math.clamp(b.h + (if heldNow then dt else -dt) / LIFT_TIME, 0, 1)
		local e = ease(b.h)
		local head = (ch :: Model):FindFirstChild("Head") :: BasePart?
		local cam = workspace.CurrentCamera
		local first = plr == me and head ~= nil and (cam.CFrame.Position - head.Position).Magnitude < 1.5
		local up = if first then VIEW_SCALE else HELD_SCALE * carrierSize(ch :: Model)
		rescale(b, BUDDY_SCALE + (up - BUDDY_SCALE) * e)
		b.tag.Enabled = not heldNow
		local seat = CFrame.identity
		local arc = Vector3.new(0, math.sin(e * math.pi) * 0.5, 0)
		local wave = if now > b.waveT then math.clamp(1.8 - (now - b.waveT), 0, 1) * math.clamp((now - b.waveT) * 5, 0, 1) else 0
		if b.h > 0 then
			seat = if first
				then cam.CFrame * CFrame.new(-1.35, -1.5 + math.sin(now * 2.2) * 0.03, -2.6) * CFrame.Angles(0.1, math.rad(150), -0.05)
				else seatCF(plr, ch :: Model, root, now)
		end
		if heldNow then
			b.r.m:PivotTo(if e < 1 then b.g:Lerp(seat, e) + arc else seat)
			b.pos = root.Position; b.vel = Vector3.zero; b.ai.way = nil; b.ai.reset = true
			pose(b.r, 0, 0, scared, 0, 0)
			sit(b.r, e, now, b.wob, wave, scared)
			continue
		end
		---------------------------------------------------------------- u126: its own life inside the ring
		local ai = b.ai
		local INNER, OUTER, KEEP = BA.cfg("INNER"), BA.cfg("OUTER"), BA.cfg("KEEP")
		local og = BA.ground(root.Position, 0, 7) or (root.Position.Y - 3)   -- the owner's floor (a jump lifts nothing here)
		local O = Vector3.new(root.Position.X, og, root.Position.Z)
		if ai.reset then   -- just spawned, or just set down
			ai.reset = false
			b.gy = BA.ground(b.pos, 3, 8) or og
			b.pos = Vector3.new(b.pos.X, b.gy, b.pos.Z)
			ai.way = nil; BA.activity(b, now, nil); ai.act, ai.actT = "watch", now + 1.2
		end
		local ov = root.AssemblyLinearVelocity
		local ownerSp = Vector3.new(ov.X, 0, ov.Z).Magnitude
		local fl = Vector3.new(b.pos.X - O.X, 0, b.pos.Z - O.Z)
		local dh = fl.Magnitude
		local dv = math.abs(b.gy - og)
		local eff = dh + (if dv > 4 then dv * 2 else 0)   -- another floor counts as far
		local lv = root.CFrame.LookVector
		local back = Vector3.new(-lv.X, 0, -lv.Z)
		back = if back.Magnitude > 0.05 then back.Unit else Vector3.xAxis
		local outDir = if dh > 0.1 then fl / dh else back
		-- where the owner will be in half a second: it gets out of the way of someone walking at it before they arrive
		local dhPred = Vector3.new(b.pos.X - (O.X + ov.X * 0.5), 0, b.pos.Z - (O.Z + ov.Z * 0.5)).Magnitude
		-- the way to give room: straight out, but if the owner is walking AT it, mostly sideways out of their line (u117:
		-- "it steps aside, not ahead"), so it never gets herded into a corner
		local awayDir = outDir
		if ownerSp > 2 then
			local ou = Vector3.new(ov.X, 0, ov.Z).Unit
			if ou:Dot(-outDir) > 0.3 then
				local side = Vector3.yAxis:Cross(ou)
				if side:Dot(outDir) < 0 then side = -side end
				awayDir = (outDir + side * 1.6).Unit
			end
		end
		-- pop back: very far, or stuck where you can't see it
		local SNAP = BA.cfg("SNAP")
		local farGone = eff > SNAP and (eff > SNAP * 1.6 or not BA.seen(b.pos))   -- very far: pop back (not in plain view unless it is miles off)
		if farGone or (ai.fails >= 4 and eff > OUTER + 4 and not BA.seen(b.pos)) then
			local p = BA.point(O, INNER + 1, math.min(OUTER - 2, INNER + 8), back, nil, false, O + back * INNER)
			if p and (eff > SNAP * 1.6 or not BA.seen(p)) then
				b.pos, b.gy, b.vel = p, p.Y, Vector3.zero
				ai.way, ai.fails = nil, 0
				BA.activity(b, now, nil); ai.act, ai.actT = "watch", now + 1
				fl = Vector3.new(b.pos.X - O.X, 0, b.pos.Z - O.Z); dh = fl.Magnitude; dv = math.abs(b.gy - og); eff = dh
				outDir = if dh > 0.1 then fl / dh else back
			elseif ai.fails >= 4 then ai.fails = 2 end
		end
		-- decide (a few times a second)
		if now > ai.thinkT and not ai.busy then
			ai.thinkT = now + 0.3
			local mid = (INNER + OUTER) / 2
			local td = if ai.tgt then Vector3.new(ai.tgt.X - O.X, 0, ai.tgt.Z - O.Z).Magnitude else 0
			local tgtOff = ai.tgt == nil or td < INNER - 1 or td > OUTER + 1 or math.abs(ai.tgt.Y - og) > 4
			if fear < 18 and dangerP then
				if ai.mode ~= "flee" or (not ai.way and now > ai.actT) then
					local p = BA.point(O, INNER, OUTER, nil, dangerP, false, b.pos)
					if p and (p - dangerP).Magnitude > (b.pos - dangerP).Magnitude + 2 then BA.path(b, p, "flee", 120, nil)
					else ai.mode, ai.way, ai.act, ai.actT = "flee", nil, "cower", now + 2 end
				end
			elseif eff > OUTER then
				if ai.mode ~= "return" or not ai.way or (tgtOff and now > ai.repathT) then
					ai.repathT = now + 1.2
					local p = BA.point(O, INNER + 1.5, math.max(INNER + 3, mid - 2), outDir, nil, false, b.pos)
					-- no ring spot (the owner is on the stairs, or a tight spot): head for the owner's feet; it stops once it
					-- is back in the ring (see "walk its path")
					BA.path(b, p or O, "return", 160, nil)
				end
			elseif math.min(dh, dhPred) < INNER - (if ai.mode == "wander" and ai.way then 2 else 0.5) and dv < 4 then
				if ai.mode ~= "space" or not ai.way or tgtOff then
					local p = BA.point(O, INNER + 2, math.min(OUTER - 2, INNER + 7), awayDir, nil, false, b.pos)
					if p then BA.path(b, p, "space", 40, nil) end
				end
			elseif ai.way then
				if tgtOff then ai.way = nil; BA.activity(b, now, nil); ai.act, ai.actT = "look", now + 0.8 end
			elseif now > ai.actT then
				if math.random() < 0.65 then
					local p, la = BA.point(O, INNER + 0.5, OUTER - 1, nil, nil, math.random() < 0.5, b.pos)
					if p then BA.path(b, p, "wander", math.min(OUTER * 2, (p - b.pos).Magnitude * 2.2 + 8), la) end
					ai.actT = now + 0.6   -- if that spot had no path it just thinks again
				else BA.activity(b, now, nil) end
			end
		end
		do   -- QA: the model's AI attribute says what it is up to (mode/activity), e.g. "wander/walk", "idle/sit"
			local tagS = ai.mode .. "/" .. ai.act
			if ai.dbg ~= tagS then ai.dbg = tagS; b.r.m:SetAttribute("AI", tagS) end
		end
		-- walk its path
		local sp = if ai.mode == "return" then math.max(BA.cfg("RUN"), ownerSp * 1.15)
			elseif ai.mode == "flee" then BA.cfg("RUN") * 1.15
			elseif ai.mode == "space" then math.max(BA.cfg("BRISK"), ownerSp * 1.1)
			else BA.cfg("WALK")
		local want = Vector3.zero
		if ai.way and ai.mode == "return" and dh < INNER + 3 and dh > INNER - 1 and dv < 3 then
			ai.way = nil; BA.activity(b, now, nil); ai.act, ai.actT = "watch", now + 1.5   -- back in the ring: done
		end
		if ai.way then
			local wp = ai.way[ai.wi]
			local d = Vector3.new(wp.X - b.pos.X, 0, wp.Z - b.pos.Z)
			local last = ai.wi >= #ai.way
			if d.Magnitude < (if last then 0.7 else 1.4) then
				ai.wi += 1
				if ai.wi > #ai.way then
					ai.way = nil
					if ai.mode == "flee" then ai.act, ai.actT = "cower", now + 3
					else BA.activity(b, now, ai.lookAt) end
				end
			else
				want = d.Unit * (if last then math.min(sp, d.Magnitude * 2.5 + 1.5) else sp)
			end
			if ai.way and now - ai.prog > 1.6 then   -- stuck: drop the path, think again
				if (b.pos - ai.progP).Magnitude < 0.8 then ai.way = nil; ai.fails += 1; ai.actT = now end
				ai.prog, ai.progP = now, b.pos
			end
		elseif dh < INNER - 0.5 and dv < 4 and fear >= 18 then
			-- crowded and no path yet (it is still being worked out): back off at once, straight away from the owner
			-- (the wall check below stops it at a wall); it also gets up if it was sitting
			want = awayDir * math.max(BA.cfg("BRISK"), ownerSp * 1.1)
			if ai.act == "sit" then ai.act = "watch" end
		end
		b.vel = b.vel:Lerp(want, 1 - math.exp(-dt * 7))
		local step = Vector3.new(b.vel.X, 0, b.vel.Z) * dt
		if step.Magnitude > 1e-4 then   -- smoothing must never carry it into a wall
			local hit = workspace:Raycast(Vector3.new(b.pos.X, b.gy + 1.7, b.pos.Z), step.Unit * (step.Magnitude + 0.9), rp)
			if hit and hit.Normal.Y < 0.5 then   -- slide along the wall if it can, else stop
				local n = Vector3.new(hit.Normal.X, 0, hit.Normal.Z)
				local slide = if n.Magnitude > 0.01 then step - n.Unit * step:Dot(n.Unit) else Vector3.zero
				if slide.Magnitude > 1e-4 and not workspace:Raycast(Vector3.new(b.pos.X, b.gy + 1.7, b.pos.Z), slide.Unit * (slide.Magnitude + 0.9), rp) then
					step = slide
				else
					step = Vector3.zero; b.vel *= 0.3
				end
			end
		end
		local np = b.pos + step
		do   -- u117 hard floor: never closer than KEEP, if there is room to step back
			local off = Vector3.new(np.X - O.X, 0, np.Z - O.Z)
			if off.Magnitude < KEEP and dv < 4 then
				local u = if off.Magnitude > 0.05 then off.Unit else outDir
				local pushTo = Vector3.new(O.X + u.X * KEEP, np.Y, O.Z + u.Z * KEEP)
				local pv = pushTo - np
				if pv.Magnitude > 1e-3 and not workspace:Raycast(Vector3.new(np.X, b.gy + 1.7, np.Z), pv.Unit * (pv.Magnitude + 0.9), rp) then np = pushTo end
			end
		end
		local g = BA.ground(np, 2.2, 5)   -- ITS floor: stairs up and down, never the owner's height
		if g then b.gy += (g - b.gy) * (1 - math.exp(-dt * 16)) end
		b.pos = Vector3.new(np.X, b.gy, np.Z)
		-- face where it goes, or what it is doing
		local speed = Vector3.new(b.vel.X, 0, b.vel.Z).Magnitude
		local toOwner = Vector3.new(O.X - b.pos.X, 0, O.Z - b.pos.Z)
		local yawT: number? = nil
		if speed > 0.8 then yawT = math.atan2(-b.vel.X, -b.vel.Z)
		elseif (ai.act == "watch" or ai.act == "wave" or ai.act == "sit") and toOwner.Magnitude > 0.5 then yawT = math.atan2(-toOwner.X, -toOwner.Z)
		elseif ai.act == "inspect" and ai.lookAt then yawT = math.atan2(-(ai.lookAt.X - b.pos.X), -(ai.lookAt.Z - b.pos.Z))
		elseif ai.act == "cower" and dangerP then yawT = math.atan2(-(dangerP.X - b.pos.X), -(dangerP.Z - b.pos.Z))
		elseif ai.act == "look" then
			if now > ai.headT then ai.headT = now + 0.9 + math.random() * 1.4; ai.lookYaw = b.yaw + math.rad(math.random(-110, 110)) end
			yawT = ai.lookYaw
		end
		if yawT then
			local dy = (yawT - b.yaw + math.pi) % (2 * math.pi) - math.pi
			b.yaw += dy * (1 - math.exp(-dt * (if speed > 0.8 then 8 else 4)))
		end
		local walk = math.clamp(speed / 9, 0, 1)
		b.phase += dt * (4 + speed * 0.75) * (if walk > 0.05 then 1 else 0)
		local hop = math.abs(math.sin(b.phase)) * 0.4 * walk
		local shake = if scared > 0 then Vector3.new((math.random() - 0.5), 0, (math.random() - 0.5)) * 0.12 * scared else Vector3.zero
		local crouch = if ai.act == "cower" and speed < 0.8 then 0.6 else 0
		-- sitting eases down and back up
		local sitting = ai.act == "sit" and speed < 0.8 and now < ai.actT
		ai.sitE = math.clamp(ai.sitE + (if sitting then dt else -dt) / 0.45, 0, 1)
		local se = ease(ai.sitE)
		local drop = 0.47 * b.scale * se
		b.g = CFrame.new(Vector3.new(b.pos.X, b.gy + b.r.foot + hop - crouch - drop, b.pos.Z) + shake) * CFrame.Angles(0, b.yaw, 0)
		b.r.m:PivotTo(if e > 0 then b.g:Lerp(seat, e) + arc else b.g)
		local wv = if ai.act == "wave" then math.clamp((now - ai.actS) * 4, 0, 1) * math.clamp((ai.actT - now) * 3, 0, 1) else 0
		local jaw = if ai.act == "inspect" then 0.25 + 0.2 * math.abs(math.sin(now * 7)) else 0
		pose(b.r, walk, b.phase, scared, jaw, wv)
		local mo = b.r.motors
		if se > 0 then   -- sat on the floor, legs out in front
			for n, z in pairs({ ThighL = -0.18, ThighR = 0.18 }) do
				local j = mo[n]; if j then j.Transform = j.Transform:Lerp(A(1.45, 0, z), se) end
			end
			for _, n in ipairs({ "ShinL", "ShinR" }) do
				local j = mo[n]; if j then j.Transform = j.Transform:Lerp(A(-0.05, 0, 0), se) end
			end
		end
		if ai.act == "inspect" and speed < 0.8 and mo.Head then   -- head down, sniffing at it
			mo.Head.Transform = mo.Head.Transform * A(-0.28 + 0.07 * math.sin(now * 9), 0, 0.15 * math.sin(now * 1.3))
		end
		if e > 0 then sit(b.r, e, now, b.wob, 0, scared) end
	end
end)

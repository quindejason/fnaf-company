-- u128 (19 Dec 2026, Hannah's Claude): Night 4 Nightmare Foxy, changed parts only.
-- Live scripts: ServerScriptService.FoxyBrain and StarterPlayer.StarterPlayerScripts.TutorialTape (Night 4 place
-- 111983232059145, saved v191/v192, not published). Originals: ServerStorage.Backup_u128_Foxy (FoxyBrain, TutorialTape,
-- N4FoxyCorners, all Disabled copies). Full notes: systems/night4_nightmares/README.md "u128".

------------------------------------------------------------------ FoxyBrain: spot validation (after insideSince)
local BODY_W, BODY_H = 5, 11.3     -- Foxy is 12.5 tall; arms down ~5 wide (T-pose bbox 12.3 x 12.5 x 3.8)
local bodyOP = OverlapParams.new()
bodyOP.FilterType = Enum.RaycastFilterType.Exclude
-- excludes: model (Foxy), Facility.Walls.Floors, Freddy, Springtrap, FreddleSwarm, Terrain
local function bodyFits(c: Vector3): boolean
	local box = CFrame.new(c.X, c.Y + 0.7 + BODY_H / 2, c.Z)
	for _, p in ipairs(workspace:GetPartBoundsInBox(box, Vector3.new(BODY_W, BODY_H, BODY_W), bodyOP)) do
		-- solid parts, or visible non-solid props (curtains, soffits); big non-solid shells (BedroomMap2.Room 77x25x120)
		-- are skipped because GetPartBoundsInBox tests bounding boxes and would reject every spot inside them
		if p.CanCollide or (p.Transparency < 0.9 and p.Size.Magnitude > 1.5 and p.Size.Magnitude < 40) then
			local ch = p:FindFirstAncestorOfClass("Model")
			if not (ch and Players:GetPlayerFromCharacter(ch)) then return false end
		end
	end
	return true
end
-- a clipping spot is nudged 1.5 or 3 studs (8 directions) onto the same floor before it is dropped
local function settle(c: Vector3): Vector3?
	if bodyFits(c) then return c end
	for _, r in ipairs({ 1.5, 3 }) do
		for k = 0, 7 do
			local a = k * math.pi / 4
			local q = c + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			if wellInside(q) and bodyFits(q) then return q end
		end
	end
	return nil
end
-- Both corner sources (N4FoxyCorners and the MapReachable wall-hugging cells) now go through settle(); attributes on
-- workspace.Foxy: SpawnSpots (kept), SpawnRejected, SpawnNudged. 19 Dec: 399 kept (254 nudged), 184 rejected. Before u128
-- the same search kept 583 spots, of which 438 had his body inside a wall, baseboard, wardrobe or bed.

------------------------------------------------------------------ FoxyBrain: scoring + final pick in trySpawnInner
-- side score (was (1 - look.dir)/2: dead behind = best):
local ang = if dir.Magnitude > 0.01 then math.deg(math.acos(math.clamp(look:Dot(dir.Unit), -1, 1))) else 90
local side = if ang < 60 then ang / 60 elseif ang <= 130 then 1 else 1 - 0.45 * (ang - 130) / 50
-- every candidate is scored into `scored`, sorted high to low, then:
for i, e in ipairs(scored) do
	if i > 6 then break end
	if bodyFits(e.c) then   -- re-checked live
		local ok = pcall(function() spawnPath:ComputeAsync(e.c + Vector3.new(0, 0.5, 0), mh.Position) end)
		if ok and spawnPath.Status == Enum.PathStatus.Success then c, bestScore = e.c, e.s break end
	end
end
-- trySpawn() wraps trySpawnInner() with a `spawning` flag (ComputeAsync yields inside Heartbeat).

------------------------------------------------------------------ FoxyBrain: charge() with no path
-- `direct = not (waypoints and waypoints[wpI])`; before stepping:
if direct then
	local from = Vector3.new(px, FLOOR + py + 3, pz)
	if workspace:Spherecast(from, 1.6, Vector3.new(ux * (step + 0.5), 0, uz * (step + 0.5)), solids) then
		velX, velZ = 0, 0
		stuckT += dt
		if stuckT > 2 then flickerAway() end
		return
	end
end
stuckT = 0

------------------------------------------------------------------ TutorialTape (client): Night 4 scene spots
-- u124 mapped the house x' = 1.25x - 9.65, z' = 1.25z - 49.07 but only rewrote plain Vector3 literals, so botPlace(),
-- guyPlace(Vector3.new(x, FY, z)) and Vector3.new(x, FY + n, z) targets stayed at the old spots. Remapped:
-- CAM 01 Fredbear (-6,90)->(-17.15,63.43); stand-in (-6,79.6)->(-21,55) and its run now goes WEST (-29,47.5)->(-41,46.5)
--        ->(-45,48.5) because the old run (z 46-47 eastward) is inside the u124 under-stairs closet; camera target
--        (-20-12*pan, FY+3, 58-5*pan); Fredbear patrol look (-4.15, FY+6, 63.43-4 sin)
-- CAM 05 Chica (18,150)->(12.85,138.43); stand-in (-6,147)->(-17.15,134.68); cam target (-0.9+0.375t, FY+3, 135.93);
--        Chica chases to (g.X+8.75, 135.93)
-- CAM 06 Foxy (-70,160)->(-97.15,150.93) and stand-in (-55,181)->(-78.4,177.18): BOTH in the garage now (before, Foxy was
--        in the garage and the stand-in in the living room, so he walked through the garage wall); cam target
--        (-87.15, FY+3, 163.43); Foxy creeps to (g.X-7.5, g.Z-11.25)
-- CAM 07 stand-in (4,166)->(-4.65,158.43); cam target (-5.9, FY+2, 165.93); beam (-4.65, FY+1, g.Z-5 or 163.43)
-- CAM 04 Fredbear (27,148)->(24.1,135.93); stand-in (10,149)->(2.85,137.18); cam target (-8.4, FY+3, 132.8); looks
--        (-12.15, FY+6, 132.18) +/- (7.5 sin, 6.25 cos)

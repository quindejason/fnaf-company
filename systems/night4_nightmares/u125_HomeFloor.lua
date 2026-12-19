--!strict
-- Reference copy of ServerScriptService.HomeFloor (ModuleScript) in Night 4 (place 111983232059145), as saved in v177.
-- The place is the source of truth; keep this copy in step if you change the module.
--
-- u125 (fix 4, Hannah 19 Dec 2026): "home floor" for the Night 4 animatronics.
--   Chica (workspace.Springtrap, SpringtrapBrain)  HomeFloor = 2: wanders the upper floor only; follows a fleeing player
--     down the stairs; once she loses them she walks (no teleport) back up and wanders the upper floor again.
--   Fredbear (workspace.Freddy, FreddyBrain)        HomeFloor = 1: same rules, mirrored (ground floor home).
--   Foxy / Freddles: no HomeFloor attribute = whole map, unchanged.
-- Everything here is read live, so it can be tuned in Studio / at runtime:
--   model attr  HomeFloor        number  1 or 2; 0 or missing = no restriction
--   model attr  OffFloorSearch   number  seconds he may search (investigate) off his floor after losing a chase (default 8)
--   model attr  ReaggroDist      number  off his floor, a player on the SAME floor closer than this (flat studs) still
--                                        re-aggros him (default 14). Farther players / other floor are ignored.
--   model attr  HomeStuckTime    number  seconds without progress on the way home before he re-plans (default 8);
--                                        at 2.5x this and while nobody watches, he is placed on his landing (fallback).
--   workspace attr N4FloorSplitY number  world Y that splits ground / upper floor (default: halfway between the
--                                        ground floor top and Floor_UpperHallW top, so it follows a map rescale).
-- Debug (read only, written by the brains): model attr  Floor (1/2), Homing (true while walking home).
local M = {}

local cachedSplit: number? = nil
local function topOf(p: BasePart): number return p.Position.Y + p.Size.Y / 2 end

function M.splitY(): number
	local a = workspace:GetAttribute('N4FloorSplitY')
	if type(a) == 'number' then return a end
	if cachedSplit then return cachedSplit end
	local up = workspace:FindFirstChild('Floor_UpperHallW', true)
	local upTop = (up and up:IsA('BasePart')) and topOf(up) or 26.3
	-- ground floor top: the highest Floor_* part well below the upper floor (4 after u124)
	local groundTop = 4
	local floors = workspace:FindFirstChild('Facility') and workspace.Facility:FindFirstChild('Walls')
	floors = floors and floors:FindFirstChild('Floors')
	if floors then
		local best = -math.huge
		for _, d in floors:GetDescendants() do
			if d:IsA('BasePart') and d.Name:sub(1, 6) == 'Floor_' then
				local t = topOf(d)
				if t < upTop - 8 and t > best then best = t end
			end
		end
		if best > -math.huge then groundTop = best end
	end
	cachedSplit = (groundTop + upTop) / 2
	return cachedSplit :: number
end

-- 1 = ground floor, 2 = upper floor (by world Y of the FEET / floor point)
function M.floorOf(y: number): number return y > M.splitY() and 2 or 1 end

function M.home(model: Instance): number?
	local h = model:GetAttribute('HomeFloor')
	if type(h) == 'number' and (h == 1 or h == 2) then return h end
	return nil
end

local function num(model: Instance, name: string, default: number): number
	local v = model:GetAttribute(name)
	return type(v) == 'number' and v or default
end
function M.searchTime(model: Instance): number return num(model, 'OffFloorSearch', 8) end
function M.reaggroDist(model: Instance): number return num(model, 'ReaggroDist', 14) end
function M.stuckTime(model: Instance): number return num(model, 'HomeStuckTime', 8) end

-- spots (route / lurk lists) on one floor; a spot's Y is world Y (the Night 4 lists use 0 downstairs, 26.35 upstairs)
function M.filter(list: { Vector3 }, floor: number): { Vector3 }
	local r = {}
	for _, p in ipairs(list) do if M.floorOf(p.Y) == floor then table.insert(r, p) end end
	return r
end

-- the y argument for a brain's groundAt(x, z, y) so a teleport / start onto an upstairs spot lands on the upper floor
-- (groundAt rays down from FLOOR + y + STEP; 0 keeps the old ground-floor behaviour)
function M.seatY(p: Vector3, FLOOR: number): number
	if M.floorOf(p.Y) == 2 then return math.max(0, p.Y - FLOOR + 2) end
	return 0
end

-- where to head when walking home: a clear spot just past the stair end on that floor (from the StairRamp collider,
-- so it follows the stairs if they move or rescale)
function M.landing(floor: number): Vector3?
	local ramp = workspace:FindFirstChild('StairRamp', true)
	if not (ramp and ramp:IsA('BasePart')) then return nil end
	local cf, half = ramp.CFrame, ramp.Size.X / 2
	local a, b = cf.Position + cf.RightVector * half, cf.Position - cf.RightVector * half
	local top, bottom = a, b
	if b.Y > a.Y then top, bottom = b, a end
	local dir = Vector3.new(top.X - bottom.X, 0, top.Z - bottom.Z).Unit
	if floor == 2 then return top + dir * 6 + Vector3.new(0, 0.5, 0) end
	return bottom - dir * 5 + Vector3.new(0, 0.5, 0)
end

-- true when p (any world point, e.g. a player's root) is over the stair flight (StairRamp footprint + 2 studs)
function M.onStairs(p: Vector3): boolean
	local ramp = workspace:FindFirstChild('StairRamp', true)
	if not (ramp and ramp:IsA('BasePart')) then return false end
	local o = ramp.CFrame:PointToObjectSpace(p)
	return math.abs(o.X) < ramp.Size.X / 2 + 2 and math.abs(o.Z) < ramp.Size.Z / 2 + 2
end

-- progress tracker for the walk home (stuck detection)
export type Tracker = { best: number, since: number }
function M.newTracker(): Tracker return { best = math.huge, since = 0 } end
-- returns seconds since the last real progress (dist shrank by 1+ stud)
function M.progress(tr: Tracker, dist: number, now: number): number
	if dist < tr.best - 1 then tr.best, tr.since = dist, now end
	if tr.since == 0 then tr.since = now end
	return now - tr.since
end
function M.reset(tr: Tracker) tr.best, tr.since = math.huge, 0 end

return M

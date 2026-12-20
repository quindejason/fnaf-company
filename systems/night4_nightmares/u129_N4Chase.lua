--!strict
-- Reference copy of ServerScriptService.N4Chase (Night 4, u129, 20 Dec 2026). The live copy in Studio is the source of truth.
-- N4Chase (u129, 20 Dec 2026, Hannah's Claude). Night 4 rules for animatronics chasing outside the house, and for
-- hearing. Used by SpringtrapBrain (Chica) and FreddyBrain (Fredbear). Hannah: "if they have aggro on a player they can
-- leave the building to chase them, but they should prefer being inside ... if they lose aggro they turn around and go
-- back to their preferred roaming area."
-- "Inside the house" = over one of the Facility.Walls.Floors.Floor_* slabs (same test as FoxyBrain), looked at from
-- above, so it covers both storeys. The porch, yard and street are outside.
-- Tunables are workspace attributes, read live (set to the default on first use):
--   N4OutChaseMax  30   s a chase may run with the animatronic outside before it gives up and walks back in
--   N4OutLoseTime  3.5  s out of sight (and out of earshot) while outside before it gives up (inside: the brain's LOSE_TIME)
--   N4OutCooldown  10   s after giving up outside, people outside don't set it off again unless within N4OutNear
--   N4OutNear      10   studs: that "right next to it" distance
--   N4OutStartDist 16   studs: a NEW chase on someone outside only starts this close (e.g. just out of the front door)
--   N4OutDoorHear  14   studs: from inside, noise from outside only counts this close (a doorway)
--   N4ChicaCheckCool 12 s: after Chica checks a noise maker and sees they carry 0-1 scrap, she ignores their noise
--                         for this long (unless they pick up more)
-- Per animatronic (model attributes): HearMult (range multiplier), HearOcclude (range factor through walls).
local M = {}

local DEFAULTS = {
	N4OutChaseMax = 30, N4OutLoseTime = 3.5, N4OutCooldown = 10, N4OutNear = 10, N4OutStartDist = 16,
	N4OutDoorHear = 14, N4ChicaCheckCool = 12,
}
function M.get(name: string, def: number?): number
	local v = workspace:GetAttribute(name)
	if type(v) == 'number' then return v end
	local d = def or DEFAULTS[name] or 0
	workspace:SetAttribute(name, d)
	return d
end
for k, v in pairs(DEFAULTS) do M.get(k, v) end

function M.modelNum(model: Instance, name: string, def: number): number
	local v = model:GetAttribute(name)
	if type(v) == 'number' then return v end
	model:SetAttribute(name, def)
	return def
end

local rects: { { cf: CFrame, hx: number, hz: number } }? = nil
local function build()
	local r = {}
	local F = workspace:FindFirstChild('Facility')
	local W = F and F:FindFirstChild('Walls')
	local fl = W and W:FindFirstChild('Floors')
	if fl then
		for _, p in ipairs(fl:GetDescendants()) do
			if p:IsA('BasePart') and p.Name:sub(1, 6) == 'Floor_' then
				table.insert(r, { cf = p.CFrame, hx = p.Size.X / 2 + 0.25, hz = p.Size.Z / 2 + 0.25 })
			end
		end
	end
	rects = r
end

function M.inHouse(p: Vector3): boolean
	if not rects then build() end
	for _, r in ipairs(rects :: any) do
		local l = r.cf:PointToObjectSpace(Vector3.new(p.X, r.cf.Position.Y, p.Z))
		if math.abs(l.X) <= r.hx and math.abs(l.Z) <= r.hz then return true end
	end
	return false
end

local function flatD(a: Vector3, b: Vector3): number return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude end

-- noise from src is muffled for an animatronic at me (inside the house, src outside, further than a doorway)
function M.muffled(src: Vector3, me: Vector3, d: number): boolean
	return d > M.get('N4OutDoorHear') and M.inHouse(me) and not M.inHouse(src)
end

-- a noise outside the house never sends a calm animatronic out to look (it leaves only mid-chase)
function M.ignoreNoise(src: Vector3, me: Vector3, cooling: boolean): boolean
	if M.inHouse(src) then return false end
	local d = flatD(src, me)
	if M.inHouse(me) then return d > M.get('N4OutDoorHear') end
	return cooling or d > M.get('N4OutNear')
end

-- may a calm animatronic at me start a chase on a player at tp? (false = no)
function M.mayStart(tp: Vector3, me: Vector3, cooling: boolean): boolean
	if M.inHouse(tp) then return true end
	local d = flatD(tp, me)
	if cooling then return d < M.get('N4OutNear') end
	return d < M.get('N4OutStartDist')
end

return M

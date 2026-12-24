--!nonstrict
-- KnockoutKit (ServerStorage, STORY version). u250. The one way to find and knock out an animatronic, for Glamrock Freddy's punch
-- (StoryServer.GoldenFreddy), Punch Boxes and the Shutdown Remote (KnockoutGear). Same functions as the Nights' KnockoutKit, but Story's
-- animatronics are objects, not BindableEvents: ItemService.friendlyArena() / arena() give { model, ai, fearless }, ai.stun(sec) says whether
-- it worked. The fearless one (Springtrap) can't be knocked out by anything, so nothing is spent on him.
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local Items = require(SS:WaitForChild("StoryServer"):WaitForChild("ItemService"))
local Kit = {}
local function now() return workspace:GetServerTimeNow() end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end

function Kit.all()   -- everything that walks, the fearless one too
	local a = Items.friendlyArena and Items.friendlyArena()
	if not a then return {} end
	local out, has = table.clone(a.actors), {}
	for _, x in out do has[x.model] = true end
	local more = Items.arena()   -- Balloon Boy is only in the taser's list
	for _, x in more and more.actors or {} do if not has[x.model] then table.insert(out, x) end end
	return out
end
function Kit.list()
	local out = {}
	for _, a in Kit.all() do if not a.fearless and a.ai and a.ai.stun then table.insert(out, a) end end
	return out
end

local upCache = {}
local function headUp(m)
	if upCache[m] then return upCache[m] end
	local v, head = 7.5, m:FindFirstChild("Head", true)
	if head and head:IsA("BasePart") then
		local cf, size = m:GetBoundingBox()
		v = math.clamp(head.Position.Y - (cf.Position.Y - size.Y / 2), 2, 13)
	end
	upCache[m] = v
	return v
end
-- its head and the floor under it (server estimate; clients aim at the head they draw)
function Kit.points(a)
	local m = a.model
	if not (m and m.Parent) then return nil, nil end
	if m:GetAttribute("GFCharacter") then
		local head, hrp, hum = m:FindFirstChild("Head"), m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
		if not (head and hrp) then return nil, nil end
		return head.Position, hrp.Position - Vector3.new(0, (hum and hum.HipHeight or 2) + hrp.Size.Y / 2, 0)
	end
	local x, z, y = m:GetAttribute("RootX"), m:GetAttribute("RootZ"), m:GetAttribute("RootY") or 0
	if type(x) ~= "number" or type(z) ~= "number" or y < -50 then return nil, nil end
	local feet = Vector3.new(x, y, z)
	return feet + Vector3.new(0, m.Name == "BalloonBoy" and 3.5 or headUp(m), 0), feet
end

local SKIP = { caged = true, hidden = true, dormant = true, catch = true, knocked = true, stunned = true, stun = true, ["return"] = true, flee = true,
	stagger = true, air = true, home = true, sleep = true }
-- can it be knocked out right now? (only yes when ai.stun would say yes, so a box or a remote is never spent on nothing)
function Kit.ready(a, exceptUserId)
	local m = a.model
	if a.fearless or not (m and m.Parent) or not (a.ai and a.ai.stun) then return false end
	if (m:GetAttribute("KnockedUntil") or 0) > now() - 0.6 or (m:GetAttribute("StunnedUntil") or 0) > now() then return false end
	if m:GetAttribute("GFCharacter") then
		if exceptUserId and m:GetAttribute("GF_UserId") == exceptUserId then return false end
		local gs = m:GetAttribute("GF_State")
		return gs == "idle" or gs == "grab"
	end
	local st = m:GetAttribute("State")
	if type(st) == "string" and SKIP[st] then return false end
	if m.Name == "Foxy" then return st == "run" or st == "search" end   -- at his gate nothing reaches him
	return a.ai.awake ~= false
end

local names = nil
function Kit.nameOf(a)
	local dn = a.model:GetAttribute("DisplayName")
	if type(dn) == "string" and dn ~= "" then return dn end
	if a.model:GetAttribute("GFCharacter") then return "Golden Freddy" end
	if not names then
		names = {}
		for _, h in require(RS.Story.Hunters) do names[h.id] = h.name end
	end
	return names[a.model.Name] or a.model.Name
end

-- nearest one that can be knocked out. look + cone: only those roughly in front
function Kit.nearest(from, range, look, cone, except)
	local best, bestHead, bestD = nil, nil, range
	for _, a in Kit.list() do
		if Kit.ready(a, except) then
			local head, feet = Kit.points(a)
			if head and feet then
				local d = flat(feet - from)
				local ok = d.Magnitude <= bestD and math.abs(feet.Y - from.Y) < 9   -- not through a floor
				if ok and look and d.Magnitude > 3 then ok = d.Unit:Dot(look) >= (cone or 0) end
				if ok then best, bestHead, bestD = a, head, d.Magnitude end
			end
		end
	end
	return best, bestHead, bestD
end

function Kit.knock(a, seconds, from, by, quiet)   -- quiet: no punch effects. true = it went down
	local m = a.model
	if not m.Parent or not a.ai.stun(seconds) then return false end
	local head = Kit.points(a) or from
	local dir = flat(head - from)
	dir = dir.Magnitude > 0.05 and dir.Unit or Vector3.new(0, 0, -1)
	local t = now()
	m:SetAttribute("KnockDir", dir)
	m:SetAttribute("KnockedAt", t)
	m:SetAttribute("KnockedUntil", t + seconds)
	local rem = RS:FindFirstChild("FriendlyRemotes")
	local fx = rem and rem:FindFirstChild("Fx")
	if not quiet and fx then fx:FireAllClients("hit", by, m, head, dir) end   -- sparks, POW!, the bell
	return true
end
return Kit

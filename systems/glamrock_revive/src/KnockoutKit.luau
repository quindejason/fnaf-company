--!strict
-- KnockoutKit (ServerStorage, Nights). u250, back in u263. Finds and knocks out an animatronic for the Glamrock Freddy player's punch
-- (GoldenFreddyService). Same rules and the same effects as the Glamrock Freddy item (FriendlyFreddyService, u97).
local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")
local Kit = {}
export type Enemy = { model: Model, control: string, name: string }
local function now(): number return workspace:GetServerTimeNow() end
local function flat(v: Vector3): Vector3 return Vector3.new(v.X, 0, v.Z) end

function Kit.list(): { Enemy }
	local fn = SS:FindFirstChild("AnimatronicList") :: BindableFunction?
	if not fn then return {} end
	local ok, list = pcall(function() return (fn :: BindableFunction):Invoke() end)
	local out: { Enemy } = if ok and type(list) == "table" then list else {}
	-- Night 4: Nightmare Foxy is not in the taser list, but he does listen to "stun", so he stops like the rest while he is about
	local foxy = workspace:FindFirstChild("Foxy")
	if foxy and foxy:IsA("Model") and foxy:GetAttribute("Active") and SS:FindFirstChild("FoxyControl") then
		local has = false
		for _, a in ipairs(out) do if a.model == foxy then has = true end end
		if not has then table.insert(out, { name = "Foxy", control = "FoxyControl", model = foxy }) end
	end
	return out
end

local upCache: { [Instance]: number } = {}
local function headUp(m: Model): number
	local c = upCache[m]
	if c then return c end
	local v, head = 7.5, m:FindFirstChild("Head", true)
	if head and head:IsA("BasePart") then
		local cf, size = m:GetBoundingBox()
		v = math.clamp(head.Position.Y - (cf.Position.Y - size.Y / 2), 2, 13)
	end
	upCache[m] = v
	return v
end
-- its head and the floor under it (server estimate; clients aim at the head they draw)
function Kit.points(a: Enemy): (Vector3?, Vector3?)
	local m = a.model
	if not (m and m.Parent) then return nil, nil end
	if m:GetAttribute("GFCharacter") then
		local head = m:FindFirstChild("Head") :: BasePart?
		local hrp = m:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = m:FindFirstChildOfClass("Humanoid")
		if not (head and hrp) then return nil, nil end
		return head.Position, hrp.Position - Vector3.new(0, (if hum then hum.HipHeight else 2) + hrp.Size.Y / 2, 0)
	end
	local x, z, y = m:GetAttribute("RootX"), m:GetAttribute("RootZ"), m:GetAttribute("RootY")
	if type(x) ~= "number" or type(z) ~= "number" then return nil, nil end
	local yy = if type(y) == "number" then y else 0
	if yy < -50 then return nil, nil end
	if m.Name == "Mangle" then
		local body = Vector3.new(x, yy + 5, z)
		if m:GetAttribute("MS") == "C" then return body - Vector3.new(0, 0.5, 0), Vector3.new(x, body.Y - 9, z) end
		return body + Vector3.new(0, 0.8, 0), Vector3.new(x, body.Y - 1.3, z)
	elseif m.Name == "BalloonBoy" then
		local feet = Vector3.new(x, yy + 2, z)
		return feet + Vector3.new(0, 3.5, 0), feet
	end
	local feet = Vector3.new(x, yy, z)
	return feet + Vector3.new(0, headUp(m), 0), feet
end

local SKIP = { caged = true, hidden = true, dormant = true, catch = true, knocked = true, stunned = true, air = true, home = true }
-- can it be knocked out right now?
function Kit.ready(a: Enemy, exceptUserId: number?): boolean
	local m = a.model
	if not (m and m.Parent) then return false end
	if ((m:GetAttribute("KnockedUntil") :: number?) or 0) > now() - 1 then return false end
	if ((m:GetAttribute("StunnedUntil") :: number?) or 0) > now() then return false end
	local st = m:GetAttribute("State")
	if type(st) ~= "string" then st = m:GetAttribute("MState") end
	if type(st) == "string" and SKIP[st] then return false end
	if m:GetAttribute("GFCharacter") then
		if exceptUserId and m:GetAttribute("GF_UserId") == exceptUserId then return false end
		local gs = m:GetAttribute("GF_State")
		if gs == "finish" or gs == "activate" or gs == "knockout" then return false end
	end
	return true
end

function Kit.nameOf(a: Enemy): string
	local dn = a.model:GetAttribute("DisplayName")
	if type(dn) == "string" and dn ~= "" then return dn end
	if a.model.Name == "BalloonBoy" then return "Balloon Boy" end
	if game:GetService("ServerScriptService"):FindFirstChild("ChicaRules") then   -- Night 4 reuses the old model names
		if a.model.Name == "Freddy" then return "Fredbear" elseif a.model.Name == "Springtrap" then return "Chica" end
	end
	if a.model.Name == "Bonnie" and game.PlaceId == 123299741456715 then return "Toy Bonnie" end
	return a.name or a.model.Name
end

-- nearest one that can be knocked out. look + cone: only those roughly in front
function Kit.nearest(from: Vector3, range: number, look: Vector3?, cone: number?, except: number?): (Enemy?, Vector3?, number)
	local best: Enemy?, bestHead: Vector3?, bestD = nil, nil, range
	for _, a in ipairs(Kit.list()) do
		if Kit.ready(a, except) then
			local head, feet = Kit.points(a)
			if head and feet then
				local d = flat(feet - from)
				local ok = d.Magnitude <= bestD and math.abs(feet.Y - from.Y) < 12
				if ok and look and d.Magnitude > 3 then ok = d.Unit:Dot(look) >= (cone or 0) end
				if ok then best, bestHead, bestD = a, head, d.Magnitude end
			end
		end
	end
	return best, bestHead, bestD
end

function Kit.knock(a: Enemy, seconds: number, from: Vector3, by: Instance?, quiet: boolean?)   -- quiet: no punch effects
	local m = a.model
	if not m.Parent then return end
	local head = Kit.points(a) or from
	local dir = flat(head - from)
	dir = if dir.Magnitude > 0.05 then dir.Unit else Vector3.new(0, 0, -1)
	local t = now()
	m:SetAttribute("KnockDir", dir)
	m:SetAttribute("KnockedAt", t)
	m:SetAttribute("KnockedUntil", t + seconds)
	local ctl = SS:FindFirstChild(a.control)
	if ctl and ctl:IsA("BindableEvent") then ctl:Fire(if m:GetAttribute("KO_OK") then "knockout" else "stun", seconds) end
	local rem = RS:FindFirstChild("FriendlyRemotes")
	local fx = rem and rem:FindFirstChild("Fx")
	if not quiet and fx and fx:IsA("RemoteEvent") then fx:FireAllClients("hit", by, m, head, dir) end   -- sparks, POW!, the bell
end
return Kit

--!strict
-- TaserTurretService (server, Nights 1-3). u95 (10 Dec 2026, Stark's Claude): the Taser Turret game pass (149 R$,
-- Monetization.Passes.taser_turret, id 2117467137).
-- While anyone in the server owns the pass, a sci-fi taser turret (ReplicatedStorage.TaserTurretModel) sits on the van roof
-- at the top-left corner of the cargo opening, as seen from outside looking in. It locks on to the nearest animatronic it
-- can see within RANGE, tracks it for LOCK seconds (charging), then fires a blue lightning bolt that stuns it with the same
-- ("stun", secs) message the hand taser sends, Golden Freddy players included (CombatService's AnimatronicList).
-- No stun-lock: COOLDOWN seconds between shots, and an animatronic it stunned is ignored for IMMUNE seconds after the shot.
-- The server only decides. TaserTurretClient turns the head smoothly, idles, charges and draws the bolt on every client.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local M = require(RS:WaitForChild("Monetization"))
local VanZone = require(RS:WaitForChild("VanZone"))

local CFG = {
	RANGE = 34,      -- studs (flat) from the turret where it engages
	STUN = 4,        -- seconds stunned (the hand taser gives 6)
	COOLDOWN = 9,    -- seconds between shots
	IMMUNE = 14,     -- seconds the same animatronic is ignored after a turret stun (4 stunned + 10 free)
	LOCK = 0.6,      -- seconds it tracks its target, charging, before it fires
	INSET = 1.9,     -- studs the turret's centre sits in from the bay's inner corner
}
local PASS = "taser_turret"

local remotes = RS:FindFirstChild("TaserTurretRemotes") or Instance.new("Folder")
remotes.Name = "TaserTurretRemotes"; remotes.Parent = RS
local fxRE = remotes:FindFirstChild("Fire") :: RemoteEvent? or Instance.new("RemoteEvent")
fxRE.Name = "Fire"; fxRE.Parent = remotes
local sounds = RS:FindFirstChild("CombatSounds")

local function anyOwner(): boolean
	for _, p in ipairs(Players:GetPlayers()) do
		if M.owns(p, PASS) then return true end
	end
	return false
end

------------------------------------------------------------------ where it goes
-- the bay's inner box comes from VanZone (every night has one); the opening is the face toward VanZone.REAR
local function mountCFrame(ignore: { Instance }): (CFrame?, Instance?)
	local mn, mx, c, rear = VanZone.MIN, VanZone.MAX, VanZone.CENTER, VanZone.REAR
	local d = Vector3.new(rear.X - c.X, 0, rear.Z - c.Z)
	local out: Vector3 = if math.abs(d.X) >= math.abs(d.Z) then Vector3.new(math.sign(d.X), 0, 0) else Vector3.new(0, 0, math.sign(d.Z))
	local look = -out                                  -- someone outside, looking into the van
	local right = look:Cross(Vector3.yAxis)
	local left = -right
	local function pick(axis: Vector3, dir: Vector3): number   -- the bay's coordinate on `axis` at the `dir` side
		local hi = dir:Dot(axis) > 0
		return if axis.X ~= 0 then (if hi then mx.X else mn.X) else (if hi then mx.Z else mn.Z)
	end
	local outAxis = Vector3.new(math.abs(out.X), 0, math.abs(out.Z))
	local sideAxis = Vector3.new(math.abs(left.X), 0, math.abs(left.Z))
	local faceC = pick(outAxis, out)
	local sideC = pick(sideAxis, left)
	local corner = Vector3.new(
		outAxis.X ~= 0 and faceC or sideC, 0,
		outAxis.Z ~= 0 and faceC or sideC)
	local at = corner + look * CFG.INSET + right * CFG.INSET
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(Vector3.new(at.X, mx.Y + 40, at.Z), Vector3.new(0, -80, 0), params)
	if not hit or hit.Position.Y < mn.Y + 4 then return nil, nil end
	local pos = Vector3.new(at.X, hit.Position.Y, at.Z)
	-- the van model the roof belongs to: the turret is parented into it, so it goes wherever the van goes
	local van: Instance? = hit.Instance
	while van and van.Parent ~= workspace and not (van:IsA("Model") and van.Name:lower():find("van")) do van = van.Parent end
	return CFrame.lookAt(pos, pos + out), van
end

local turret: Model? = nil
local function ignoreList(): { Instance }
	local list: { Instance } = {}
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
	if turret then table.insert(list, turret) end
	return list
end

local failUntil = 0
local function build()
	if turret and turret.Parent then return end
	if os.clock() < failUntil then return end
	failUntil = os.clock() + 10   -- a failed mount is retried every 10 s, not every tick
	local src = RS:FindFirstChild("TaserTurretModel") :: Model?
	if not src then warn("[TaserTurret] ReplicatedStorage.TaserTurretModel missing"); return end
	local cf, van = mountCFrame(ignoreList())
	if not cf then warn("[TaserTurret] could not find the van roof"); return end
	local t = src:Clone()
	t.Name = "TaserTurret"
	t:PivotTo(cf)
	t:SetAttribute("Home", cf)
	t:SetAttribute("State", "idle")
	t.Parent = (van and van ~= workspace and van) or workspace
	-- the van's own cutscenes (ArrivalCine, VanDriveOff) move it on each client with PivotTo: the client keeps the
	-- turret on the roof by working from the van's live pivot and this offset
	if van and van ~= workspace and van:IsA("Model") then t:SetAttribute("VanRel", van:GetPivot():ToObjectSpace(cf)) end
	CollectionService:AddTag(t, "TaserTurret")
	turret = t
end
local function remove()
	if turret then turret:Destroy(); turret = nil end
end

------------------------------------------------------------------ targets
local function animatronics(): { any }
	local fn = SS:FindFirstChild("AnimatronicList") :: BindableFunction?
	if not fn then return {} end
	local ok, list = pcall(function() return (fn :: BindableFunction):Invoke() end)
	if not (ok and type(list) == "table") then return {} end
	-- u127 (19 Dec 2026): skip an animatronic that is not in play (Foxy waiting to spawn has Active == false and sits at
	-- the world origin), so a turret never zaps an empty spot at the back of the house
	local live = {}
	for _, a in ipairs(list) do
		if not (a.model and a.model:GetAttribute("Active") == false) then table.insert(live, a) end
	end
	return live
end
local function chestOf(m: Model): Vector3?
	local x, z = m:GetAttribute("RootX") :: number?, m:GetAttribute("RootZ") :: number?
	if not (x and z) then return nil end
	return Vector3.new(x, ((m:GetAttribute("RootY") :: number?) or 0) + 4.5, z)
end

local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude
sight.RespectCanCollide = true
local function canSee(from: Vector3, to: Vector3, list: { any }): boolean
	local ignore = ignoreList()
	for _, a in ipairs(list) do table.insert(ignore, a.model) end
	local van = turret and turret.Parent
	if van and van ~= workspace then table.insert(ignore, van) end
	local scrap = workspace:FindFirstChild("Scrap"); if scrap then table.insert(ignore, scrap) end
	sight.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(from, to - from, sight)
	return not hit or hit.Distance > (to - from).Magnitude - 2.5
end

local immune: { [Model]: number } = {}
local function stunnedNow(m: Model): boolean
	local u = m:GetAttribute("StunnedUntil") :: number?
	return u ~= nil and workspace:GetServerTimeNow() < u
end

-- the nearest animatronic in range, in sight, not already stunned and not immune
local function pickTarget(eye: Vector3): (any, Vector3?)
	local list = animatronics()
	local best, bestAt, bestD = nil, nil, math.huge
	local now = os.clock()
	for _, a in ipairs(list) do
		local m = a.model :: Model
		local at = m and m.Parent and chestOf(m)
		if at and not stunnedNow(m) and (immune[m] or 0) < now then
			local dFlat = Vector3.new(at.X - eye.X, 0, at.Z - eye.Z).Magnitude
			if dFlat <= CFG.RANGE and dFlat < bestD and canSee(eye, at, list) then
				best, bestAt, bestD = a, at, dFlat
			end
		end
	end
	return best, bestAt
end

local function play(name: string, at: Instance?)
	local s = sounds and sounds:FindFirstChild(name)
	if not (s and at) then return end
	local c = (s :: Sound):Clone(); c.Parent = at; c:Play(); Debris:AddItem(c, 4)
end

------------------------------------------------------------------ the loop
local nextShot = 0
local lockT: any = nil       -- the target being locked on to
local lockStart = 0
task.spawn(function()
	while true do
		task.wait(0.15)
		if anyOwner() then build() else remove() end
		local t = turret
		if not (t and t.Parent) then continue end
		local home = t:GetAttribute("Home") :: CFrame
		local eye = (home * CFrame.new(0, 2.3, 0)).Position
		local now = os.clock()
		if now < nextShot then
			t:SetAttribute("State", "cool")
			continue
		end
		local target, at = pickTarget(eye)
		if not (target and at) then
			lockT = nil
			t:SetAttribute("State", "idle"); t:SetAttribute("AimAt", nil)
			continue
		end
		if not lockT or lockT.model ~= target.model then
			lockT = target; lockStart = now
		end
		t:SetAttribute("State", "lock"); t:SetAttribute("AimAt", at)
		if now - lockStart >= CFG.LOCK then
			-- FIRE
			lockT = nil
			nextShot = now + CFG.COOLDOWN
			immune[target.model] = now + CFG.IMMUNE
			t:SetAttribute("State", "cool")
			t:SetAttribute("ReadyAt", workspace:GetServerTimeNow() + CFG.COOLDOWN)
			fxRE:FireAllClients(t, at, target.model)
			play("TaserFire", t:FindFirstChild("Root"))
			local ctl = SS:FindFirstChild(target.control) :: BindableEvent?
			if ctl then ctl:Fire("stun", CFG.STUN) end
			local speaker = (target.speaker and workspace:FindFirstChild(target.speaker)) or target.model:FindFirstChild("HumanoidRootPart")
			play("TaserHit", speaker)
		end
	end
end)
-- forget models that are gone
task.spawn(function()
	while true do
		task.wait(10)
		for m in pairs(immune) do if not m.Parent then immune[m] = nil end end
	end
end)

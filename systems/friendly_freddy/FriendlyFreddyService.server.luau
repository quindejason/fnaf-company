--!strict
-- FriendlyFreddyService (server Script, ServerScriptService; the SAME file in Nights 1-3). u97, 10 Dec 2026, Stark's Claude
-- (Friendly Animatronic thread). The Friendly Animatronic (80 R$ developer product Monetization.Products.friendly =
-- 3742605118): one Glamrock Freddy action figure per purchase (saved by FriendlyFigureStore), used up when set down.
--
--   * Figures: FriendlyFigureStore loads each player's saved count; it is mirrored on Tool_friendly so the inventory
--     (CombatClient) shows the figure. Buying one during a night: NightProducts -> ServerStorage.FriendlyReceipt (here).
--   * Use: hold the figure and click (CombatClient fires FriendlyRemotes.Deploy). The server checks the night is on, the
--     player is free (alive, not hiding / carrying / knocked down / Golden Freddy), outside the van, there is room, and no
--     Freddy of theirs is out yet; spends ONE figure (saved first: no save, no Freddy) and sets him down in front of them.
--   * Freddy has no parts on the server: ReplicatedStorage.FriendlyFreddies.<userId> is a Model of attributes (P, H, V, Spd,
--     State, ActAt, Style, Look, Target ObjectValue) and every client (FriendlyFreddyClient + FriendlyFreddyAnimator) draws,
--     grows and animates the full-size Glamrock rig from them. Nothing solid: he can never block anyone.
--   * Following: FOLLOW_BACK studs behind his player, a little to one side; stands still inside a comfortable band instead
--     of shuffling; steps out of the way if the player walks at him; walks, jogs or runs to keep up, round walls by
--     pathfinding. Never teleports. If his player dies he looks after the nearest survivor.
--   * The van: never inside (cargo box + ramp = no-go zone). While his player is in it he waits beside the foot of the
--     ramp, facing out, and keeps guarding.
--   * Interception: every animatronic in CombatService's ServerStorage.AnimatronicList (Golden Freddy players included)
--     that he can SEE within DETECT studs. The most urgent goes first (nearest a survivor, hunting, or carrying someone).
--     He charges, winds up WIND s, then punches it on the head (jab; a hammer blow for short ones; a jumping uppercut for
--     tall ones): the model gets KnockedAt / KnockedUntil / KnockDir and its brain ("knockout", KO_TIME) - out for exactly
--     KO_TIME s, it topples over (ReplicatedStorage.KnockoutPose on every client), gets up and carries on. COOLDOWN s
--     between punches. A brain without the "knockout" command (no KO_OK attribute) gets ("stun", KO_TIME) instead.
--   * One Glamrock Freddy per server at a time (Stark, 10 Dec 2026): while any is out (or one is being set down), nobody
--     else can set theirs down; their figure is kept.
--   * He waves goodbye and shrinks away when the night ends or his player leaves.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local PFS = game:GetService("PathfindingService")

local Store = require(script.Parent:WaitForChild("FriendlyFigureStore")) :: any
local VanZone = require(RS:WaitForChild("VanZone")) :: any
Store.start()

local CFG = {
	DETECT = 44,          -- studs (flat): how far he notices an animatronic (with line of sight)
	LEASH = 56,           -- he won't go after one further than this from the player he protects
	KO_TIME = 5,          -- seconds an animatronic stays knocked out (Stark, 10 Dec 2026: 5 s, was 2.5)
	COOLDOWN = 10,        -- seconds from one punch to the next one (Stark, 10 Dec 2026: 10 s, was 7)
	WIND = 0.5,           -- the wind-up
	HIT_DELAY = 0.18,     -- from the swing to the impact (FriendlyFreddyAnimator's strike lands its fist at 0.18 s)
	STRIKE_LEN = 0.9,     -- the whole swing, hold and recovery
	CHEER = 1.0,          -- a happy fist pump after a knockout
	REACH = 6.4,          -- flat distance (centre to centre) at which the wind-up starts
	HIT_REACH = 7.6,      -- still this close when the wind-up ends = the punch lands
	MAX_HEAD = 13.6,      -- a head higher than this above his feet is out of reach (even with the jumping uppercut)
	FOLLOW_BACK = 7,
	FOLLOW_SIDE = 2.6,
	BAND_MIN = 5.5,       -- comfortable distance band from his player: he stands still inside it
	BAND_MAX = 11.5,
	WALK = 9, JOG = 15, RUN = 20.5, CHARGE = 19.5,
	GROW = 3.0,           -- the action figure growing to full size
	BYE = 2.3,
	LOSE_SIGHT = 2.5,     -- seconds without line of sight before he gives up on a target
}
local STANDOFF = { jab = 3.7, hammer = 3.3, uppercut = 3.2 }

local function now(): number return workspace:GetServerTimeNow() end
local function playing(): boolean return workspace:GetAttribute("RoundState") == "playing" end
local function flat(v: Vector3): Vector3 return Vector3.new(v.X, 0, v.Z) end
local function angDiff(a: number, b: number): number return (a - b + math.pi) % (2 * math.pi) - math.pi end
local function approach(c: number, t: number, rate: number, dt: number): number
	if c < t then return math.min(t, c + rate * dt) end
	return math.max(t, c - rate * dt)
end

local toast = RS:WaitForChild("ScrapToast", 10) :: RemoteEvent?
local function tell(plr: Player, msg: string) if toast and plr.Parent == Players then toast:FireClient(plr, msg) end end

------------------------------------------------------------------------------------------- figures (inventory + purchase)
Store.Changed:Connect(function(plr: Player, n: number)
	if plr.Parent == Players then plr:SetAttribute("Tool_friendly", if n > 0 then n else nil) end
end)
for _, p in ipairs(Players:GetPlayers()) do
	local n = Store.get(p)
	p:SetAttribute("Tool_friendly", if n > 0 then n else nil)
end

do
	local bf = SS:FindFirstChild("FriendlyReceipt") :: BindableFunction?
	if not bf then
		local b = Instance.new("BindableFunction"); b.Name = "FriendlyReceipt"; b.Parent = SS; bf = b
	end
	(bf :: BindableFunction).OnInvoke = function(r: any)
		local res = Store.receipt(r)
		if res == nil then return Enum.ProductPurchaseDecision.NotProcessedYet end
		if res == Enum.ProductPurchaseDecision.PurchaseGranted then
			local plr = Players:GetPlayerByUserId(r.PlayerId)
			if plr then
				tell(plr, string.format("Glamrock Freddy action figure added! You have %d. Hold it and click to set him down.", Store.get(plr)))
			end
		end
		return res
	end
end

------------------------------------------------------------------------------------------- remotes + the folder
local remotes = RS:FindFirstChild("FriendlyRemotes") or Instance.new("Folder")
remotes.Name = "FriendlyRemotes"; remotes.Parent = RS
local function remote(name: string): RemoteEvent
	local r = remotes:FindFirstChild(name) :: RemoteEvent?
	if not r then local e = Instance.new("RemoteEvent"); e.Name = name; e.Parent = remotes; r = e end
	return r :: RemoteEvent
end
local deployRE, fxRE = remote("Deploy"), remote("Fx")
local folder = RS:FindFirstChild("FriendlyFreddies") or Instance.new("Folder")
folder.Name = "FriendlyFreddies"; folder.Parent = RS

------------------------------------------------------------------------------------------- the van (no-go zone)
local vanOut = flat(VanZone.REAR - VanZone.CENTER)
vanOut = if vanOut.Magnitude > 0.1 then vanOut.Unit else Vector3.new(0, 0, -1)
local vanSide = Vector3.new(-vanOut.Z, 0, vanOut.X)
local rampLen = flat(VanZone.REAR - VanZone.CENTER).Magnitude
local function inNoGo(p: Vector3): boolean
	local mn, mx = VanZone.MIN, VanZone.MAX
	if p.X > mn.X - 2.4 and p.X < mx.X + 2.4 and p.Z > mn.Z - 2.4 and p.Z < mx.Z + 2.4 and p.Y < mx.Y + 4 then return true end
	local rel = flat(p - VanZone.CENTER)
	local along, across = rel:Dot(vanOut), math.abs(rel:Dot(vanSide))
	return along > 0 and along < rampLen + 1.8 and across < 5.4
end
-- a goal inside the zone is moved out past the foot of the ramp / off its side
local function outOfVan(p: Vector3): Vector3
	if not inNoGo(p) then return p end
	local rel = flat(p - VanZone.CENTER)
	local across = rel:Dot(vanSide)
	local side = if across >= 0 then 1 else -1
	for i = 1, 16 do
		local q = p + vanSide * side * i
		if not inNoGo(q) then return q end
	end
	return VanZone.REAR + vanOut * 4
end

------------------------------------------------------------------------------------------- world queries
local worldRP = RaycastParams.new()
worldRP.FilterType = Enum.RaycastFilterType.Exclude
worldRP.RespectCanCollide = true
local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Exclude
overlap.RespectCanCollide = true

local function animatronics(): { any }
	local fn = SS:FindFirstChild("AnimatronicList") :: BindableFunction?
	if not fn then return {} end
	local ok, list = pcall(function() return (fn :: BindableFunction):Invoke() end)
	return if ok and type(list) == "table" then list else {}
end

local ignoreAt = 0
local function refreshIgnore(force: boolean?)
	if not force and os.clock() - ignoreAt < 0.5 then return end
	ignoreAt = os.clock()
	local list: { Instance } = { folder }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
	for _, a in ipairs(animatronics()) do if a.model then table.insert(list, a.model) end end
	for _, n in ipairs({ "Scrap", "Lures", "HorrorSetup", "_TutorialTape", "Bodies", "Ragdolls" }) do
		local f = workspace:FindFirstChild(n); if f then table.insert(list, f) end
	end
	worldRP.FilterDescendantsInstances = list
	overlap.FilterDescendantsInstances = list
end

local function groundAt(p: Vector3, fromY: number): number?
	local hit = workspace:Raycast(Vector3.new(p.X, fromY + 3.4, p.Z), Vector3.new(0, -9, 0), worldRP)
	return hit and hit.Position.Y or nil
end
-- clear for his body (a sphere at hip height) from a to b?
local function clearLine(a: Vector3, b: Vector3): boolean
	local o = a + Vector3.new(0, 2.7, 0)
	local d = flat(b - a)
	if d.Magnitude < 0.05 then return true end
	return workspace:Spherecast(o, 1.25, d, worldRP) == nil
end
local function seesPoint(from: Vector3, to: Vector3): boolean
	local hit = workspace:Raycast(from, to - from, worldRP)
	return hit == nil or hit.Distance > (to - from).Magnitude - 1.2
end
local function roomAt(g: Vector3): boolean
	if workspace:Raycast(g + Vector3.new(0, 0.4, 0), Vector3.new(0, 9.6, 0), worldRP) then return false end   -- headroom
	local parts = workspace:GetPartBoundsInBox(CFrame.new(g + Vector3.new(0, 5.2, 0)), Vector3.new(2.6, 8.6, 2.6), overlap)
	return #parts == 0
end

-- closed swing doors in his way get a push (the same request the animatronic brains send; locked ones stay shut)
local function pushDoors(pos: Vector3, heading: number)
	local F = workspace:FindFirstChild("Facility")
	local hs = F and F:FindFirstChild("HideSpots")
	if not hs then return end
	local fwd = Vector3.new(-math.sin(heading), 0, -math.cos(heading))
	for _, d in ipairs(hs:GetChildren()) do
		if d:GetAttribute("SwingDoor") and d:GetAttribute("Closed") ~= false and not d:GetAttribute("Locked") then
			local col = d:FindFirstChild("Collider")
			if col and col:IsA("BasePart") then
				local to = flat(col.Position - pos)
				if to.Magnitude < 5 and (to.Magnitude < 2.5 or to.Unit:Dot(fwd) > 0.6) then d:SetAttribute("PushReq", os.clock()) end
			end
		end
	end
end

------------------------------------------------------------------------------------------- players
local function charOf(p: Player): (Model?, Humanoid?, BasePart?)
	local ch = p.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	if ch and hum and hrp and hum.Health > 0 then return ch, hum, hrp end
	return nil, nil, nil
end
local function survivor(p: Player): boolean
	if p:GetAttribute("Spectating") or p:GetAttribute("GoldenFreddy") or p:GetAttribute("DevInvisible") then return false end
	return charOf(p) ~= nil
end

------------------------------------------------------------------------------------------- the animatronics
local headUpCache: { [Instance]: number } = {}
local function headUp(m: Model): number
	local c = headUpCache[m]
	if c then return c end
	local v = 7.5
	local head = m:FindFirstChild("Head", true)
	if head and head:IsA("BasePart") then
		-- the server's copy of a client-posed rig stays in its rest pose: head height above its lowest point
		local cf, size = m:GetBoundingBox()
		v = math.clamp(head.Position.Y - (cf.Position.Y - size.Y / 2), 2, 13)
	end
	headUpCache[m] = v
	return v
end
-- server estimate of an animatronic's head and the floor point under it (the clients aim at the head they draw)
local function enemyPoints(a: any): (Vector3?, Vector3?)
	local m = a.model :: Model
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
	if yy < -50 then return nil, nil end                           -- parked under the map (Balloon Boy between visits)
	if m.Name == "Mangle" then
		local body = Vector3.new(x, yy + 5, z)                       -- MangleBrain: RootY + 5 = its body
		if m:GetAttribute("MS") == "C" then return body - Vector3.new(0, 0.5, 0), Vector3.new(x, body.Y - 9, z) end
		return body + Vector3.new(0, 0.8, 0), Vector3.new(x, body.Y - 1.3, z)
	elseif m.Name == "BalloonBoy" then
		local feet = Vector3.new(x, yy + 2, z)                       -- BBBrain: RootY = -2 while he's out
		return feet + Vector3.new(0, 3.5, 0), feet
	end
	local feet = Vector3.new(x, yy, z)
	return feet + Vector3.new(0, headUp(m), 0), feet
end

local SKIP_STATE = { caged = true, hidden = true, dormant = true, catch = true, knocked = true, stunned = true,
	["return"] = true, flee = true, stagger = true, air = true, home = true }
local HUNTING = { chase = true, run = true, approach = true, stalk = true, strike = true, steal = true, hunt = true, outside = true }
local function stateOf(m: Model): string?
	local s = m:GetAttribute("State")
	if type(s) ~= "string" then s = m:GetAttribute("MState") end
	return if type(s) == "string" then s else nil
end
local function targetable(ownerId: number, a: any): boolean
	local m = a.model :: Model
	if not (m and m.Parent) then return false end
	local t = now()
	if ((m:GetAttribute("KnockedUntil") :: number?) or 0) > t - 1 then return false end   -- down, or only just back up
	if ((m:GetAttribute("StunnedUntil") :: number?) or 0) > t then return false end      -- a taser already has it
	local st = stateOf(m)
	if st and SKIP_STATE[st] then return false end
	if m:GetAttribute("GFCharacter") then
		if m:GetAttribute("GF_UserId") == ownerId then return false end                    -- his own player, as Golden Freddy
		local gs = m:GetAttribute("GF_State")
		if gs ~= "idle" and gs ~= "grab" then return false end                             -- powering on, stunned, down, finishing
	end
	return true
end

------------------------------------------------------------------------------------------- companions
type Comp = {
	owner: Player, uid: number, model: Model, tval: ObjectValue,
	pos: Vector3, heading: number, speed: number, vel: Vector3,
	state: string, stateT: number, actAt: number,
	path: Path, pathN: Path, wps: { Vector3 }?, wpI: number, pathGoal: Vector3?, pathAt: number, computing: boolean,
	target: any?, seenAt: number, nextPunch: number, style: string, hitDone: boolean, lastHead: Vector3?,
	sideSign: number, thinkAcc: number, pubAcc: number, lookAt: Vector3?, waitSpot: Vector3?, doorAcc: number,
	pub: { [string]: any },
}
local comps: { [Player]: Comp } = {}
local lastDeploy: { [Player]: number } = {}
local pending: { [Player]: boolean } = {}

local function setState(c: Comp, s: string)
	if c.state == s then return end
	c.state = s
	c.stateT = 0
	c.actAt = now()
	c.model:SetAttribute("State", s)
	c.model:SetAttribute("ActAt", c.actAt)
end

local function newPath(radius: number, spacing: number): Path
	return PFS:CreatePath({ AgentRadius = radius, AgentHeight = 8.75, AgentCanJump = false, AgentCanClimb = false,
		WaypointSpacing = spacing, Costs = { Furniture = 30, MapDoor = 1 } })
end

local function requestPath(c: Comp, goal: Vector3)
	if c.computing then return end
	c.computing = true
	c.pathAt = os.clock()
	c.pathGoal = goal
	local from = c.pos + Vector3.new(0, 1, 0)
	task.spawn(function()
		local wps: { Vector3 }? = nil
		for _, P in ipairs({ c.path, c.pathN }) do
			local ok = pcall(function() P:ComputeAsync(from, goal + Vector3.new(0, 1, 0)) end)
			if ok and (P.Status == Enum.PathStatus.Success or P.Status == Enum.PathStatus.ClosestNoPath) then
				local list = {}
				for _, w in ipairs(P:GetWaypoints()) do table.insert(list, w.Position) end
				wps = list
				if P.Status == Enum.PathStatus.Success then break end
			end
		end
		c.wps = wps
		c.wpI = if wps and #wps >= 2 then 2 else 1
		c.computing = false
	end)
end

-- where to head next on the way to goal: straight there if his body fits, else along the path
local function nextPoint(c: Comp, goal: Vector3): Vector3
	if clearLine(c.pos, goal) and math.abs(goal.Y - c.pos.Y) < 2.5 then
		c.wps = nil
		return goal
	end
	if not c.pathGoal or flat(goal - c.pathGoal).Magnitude > 4 or os.clock() - c.pathAt > 1.4 then requestPath(c, goal) end
	local wps = c.wps
	if wps and #wps > 0 then
		while c.wpI < #wps and flat(wps[c.wpI] - c.pos).Magnitude < 2.2 do c.wpI += 1 end
		for j = math.min(#wps, c.wpI + 3), c.wpI + 1, -1 do                   -- cut corners he can see past
			if clearLine(c.pos, wps[j]) then c.wpI = j; break end
		end
		return wps[c.wpI]
	end
	return goal
end

-- move by step (studs) this frame: slide along walls and furniture, never into the van, stay on the floor
local function slideStep(c: Comp, step: Vector3, dt: number)
	-- walls and furniture: slide along whatever he walks into
	local o = c.pos + Vector3.new(0, 2.7, 0)
	local hit = workspace:Spherecast(o, 1.25, step, worldRP)
	if hit then
		local n = flat(hit.Normal)
		n = if n.Magnitude > 0.01 then n.Unit else -step.Unit
		local slide = step - n * step:Dot(n)
		step = if slide.Magnitude > 0.005 and not workspace:Spherecast(o, 1.25, slide, worldRP) then slide else Vector3.zero
	end
	local np = c.pos + step
	if inNoGo(np) and not inNoGo(c.pos) then np = c.pos end                         -- never into the van
	local gy = groundAt(np, c.pos.Y)
	if gy and math.abs(gy - c.pos.Y) < 2.2 then np = Vector3.new(np.X, gy, np.Z)
	elseif not gy then np = c.pos end                                                -- no floor there: don't step off
	c.vel = (np - c.pos) / math.max(dt, 1e-3)
	c.pos = np
	c.doorAcc += dt
	if c.doorAcc > 0.2 then c.doorAcc = 0; pushDoors(c.pos, c.heading) end
end

-- one movement step toward goal: turn (heavy but quick), accelerate, collide with walls, keep out of the van, stay on the floor.
-- quick: getting out of his player's way (snappier turn and start, no slow-down in the turn)
local function moveTo(c: Comp, goal: Vector3, maxSpeed: number, dt: number, faceAt: Vector3?, quick: boolean?)
	goal = outOfVan(goal)
	local wp = nextPoint(c, goal)
	local to = flat(wp - c.pos)
	local dist = to.Magnitude
	local finalD = flat(goal - c.pos).Magnitude
	local want = maxSpeed
	if finalD < 3.2 then want *= math.clamp(finalD / 3.2, 0, 1) end
	local face = faceAt and flat(faceAt - c.pos) or to
	if face.Magnitude > 0.05 then
		local h = math.atan2(-face.X, -face.Z)
		local dh = angDiff(h, c.heading)
		local rate = if quick or c.state == "charge" or c.state == "windup" or c.state == "strike" then 9 else 6
		c.heading += math.clamp(dh, -rate * dt, rate * dt)
		if not faceAt and not quick then want *= math.clamp(1 - (math.abs(dh) - 0.6) / 1.3, 0.2, 1) end   -- slows down in a hard turn
	end
	c.speed = approach(c.speed, want, if want > c.speed then (if quick then 42 else 15) else 26, dt)
	if dist < 0.03 or c.speed < 0.02 then c.vel = Vector3.zero; return end
	slideStep(c, to.Unit * math.min(c.speed * dt, dist), dt)
end

local function faceToward(c: Comp, p: Vector3, dt: number, rate: number)
	local f = flat(p - c.pos)
	if f.Magnitude < 0.05 then return end
	local dh = angDiff(math.atan2(-f.X, -f.Z), c.heading)
	c.heading += math.clamp(dh, -rate * dt, rate * dt)
end

local function stand(c: Comp, dt: number)
	c.speed = approach(c.speed, 0, 26, dt)
	c.vel = Vector3.zero
end

-- coming to a stop: eases out of his walk over a few tenths of a second (about 2 studs) instead of halting dead
local function settle(c: Comp, dt: number)
	local v = flat(c.vel)
	if c.speed < 0.5 or v.Magnitude < 0.5 then stand(c, dt); return end
	c.speed = approach(c.speed, 0, 30, dt)
	slideStep(c, v.Unit * c.speed * dt, dt)
end

-- who he looks after: his player while they're alive in the night, else the nearest survivor
local function leaderOf(c: Comp): (Player?, BasePart?)
	local _, _, hrp = charOf(c.owner)
	if hrp and not c.owner:GetAttribute("Spectating") and not c.owner:GetAttribute("GoldenFreddy") then return c.owner, hrp end
	local best, bestHrp, bd = nil, nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if survivor(p) then
			local _, _, h = charOf(p)
			if h then
				local d = flat(h.Position - c.pos).Magnitude
				if d < bd then best, bestHrp, bd = p, h, d end
			end
		end
	end
	return best, bestHrp
end

local function waitSpotOf(c: Comp): Vector3
	if c.waitSpot then return c.waitSpot :: Vector3 end
	local spot = VanZone.REAR + vanOut * 6
	for _, sgn in ipairs({ c.sideSign, -c.sideSign }) do
		local p = VanZone.REAR + vanSide * 8.6 * sgn + vanOut * 1.5
		local g = groundAt(p, VanZone.REAR.Y + 2)
		if g then
			local q = Vector3.new(p.X, g, p.Z)
			if not inNoGo(q) and roomAt(q) then spot = q; break end
		end
	end
	c.waitSpot = spot
	return spot
end

-- the most urgent animatronic he can see (nil = none)
local function pickTarget(c: Comp, anchor: Vector3): (any, Vector3?, Vector3?)
	local list = animatronics()
	local eye = c.pos + Vector3.new(0, 8.6, 0)
	local surv: { { p: Player, pos: Vector3 } } = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if survivor(p) then
			local _, _, h = charOf(p)
			if h then table.insert(surv, { p = p, pos = h.Position }) end
		end
	end
	local best, bestHead, bestFeet, bestScore = nil, nil, nil, math.huge
	for _, a in ipairs(list) do
		if targetable(c.uid, a) then
			local head, feet = enemyPoints(a)
			if head and feet then
				local dF = flat(feet - c.pos).Magnitude
				local up = head.Y - c.pos.Y
				if dF <= CFG.DETECT and flat(feet - anchor).Magnitude <= CFG.LEASH and up <= CFG.MAX_HEAD and up > 0.6
					and not inNoGo(feet) then
					local chest = feet:Lerp(head, 0.7)
					if seesPoint(eye, chest) or seesPoint(eye, head) then
						local dS, mine = math.huge, false
						for _, s in ipairs(surv) do
							local d = flat(s.pos - feet).Magnitude
							if d < dS then dS, mine = d, s.p == c.owner end
						end
						local m = a.model :: Model
						local score = math.min(dS, 60) + dF * 0.35
						local st = stateOf(m)
						if st and HUNTING[st] then score -= 12 end
						if m:GetAttribute("GF_Carrying") then score -= 25 end                -- someone is in Golden Freddy's hand
						if mine then score -= 4 end
						if score < bestScore then best, bestHead, bestFeet, bestScore = a, head, feet, score end
					end
				end
			end
		end
	end
	return best, bestHead, bestFeet
end

local function styleFor(c: Comp, head: Vector3): string
	local up = head.Y - c.pos.Y
	if up < 4.8 then return "hammer" end
	if up > 9.6 then return "uppercut" end
	return "jab"
end

local function displayName(a: any): string
	local m = a.model :: Model
	local dn = m:GetAttribute("DisplayName")
	if type(dn) == "string" and dn ~= "" then return dn end
	if m:GetAttribute("GFCharacter") then return "Golden Freddy" end
	if m.Name == "BalloonBoy" then return "Balloon Boy" end
	if m.Name == "Bonnie" and game.PlaceId == 123299741456715 then return "Toy Bonnie" end   -- Night 2's "Bonnie" model
	return a.name or m.Name
end

local function knockOut(c: Comp, a: any, head: Vector3)
	local m = a.model :: Model
	if not m.Parent then return end
	local t = now()
	local dir = flat(head - c.pos)
	dir = if dir.Magnitude > 0.05 then dir.Unit else Vector3.new(-math.sin(c.heading), 0, -math.cos(c.heading))
	m:SetAttribute("KnockDir", dir)
	m:SetAttribute("KnockedAt", t)
	m:SetAttribute("KnockedUntil", t + CFG.KO_TIME)
	local ctl = SS:FindFirstChild(a.control)
	if ctl and ctl:IsA("BindableEvent") then
		if m:GetAttribute("KO_OK") then ctl:Fire("knockout", CFG.KO_TIME) else ctl:Fire("stun", CFG.KO_TIME) end
	end
	fxRE:FireAllClients("hit", c.model, m, head, dir)
	tell(c.owner, "POW! Glamrock Freddy knocked out " .. displayName(a) .. "!")
end

local function publish(c: Comp, force: boolean?)
	local m, pub = c.model, c.pub
	local function put(k: string, v: any, eps: number?)
		local old = pub[k]
		if not force and old ~= nil and v ~= nil then
			if typeof(v) == "Vector3" and (v - old).Magnitude < (eps or 0.02) then return end
			if type(v) == "number" and math.abs(v - old) < (eps or 0.005) then return end
		end
		if old == v and not force then return end
		pub[k] = v
		m:SetAttribute(k, v)
	end
	put("P", c.pos, 0.02)
	put("H", c.heading, 0.004)
	put("V", Vector3.new(c.vel.X, 0, c.vel.Z), 0.15)
	put("Spd", math.floor(flat(c.vel).Magnitude * 10 + 0.5) / 10, 0.05)
	put("Look", c.lookAt, 0.3)
end

local function removeComp(plr: Player)
	local c = comps[plr]
	if not c then return end
	comps[plr] = nil
	if c.model.Parent then c.model:Destroy() end
end

local function sayBye(c: Comp)
	if c.state == "bye" then return end
	c.tval.Value = nil
	c.model:SetAttribute("Style", nil)
	setState(c, "bye")
	task.delay(CFG.BYE + 0.2, function()
		if comps[c.owner] == c then removeComp(c.owner) elseif c.model.Parent then c.model:Destroy() end
	end)
end

------------------------------------------------------------------------------------------- deploying
local function placement(hrp: BasePart): (Vector3?, number?)
	local look = flat(hrp.CFrame.LookVector)
	look = if look.Magnitude > 0.1 then look.Unit else Vector3.new(0, 0, -1)
	local eye = hrp.Position + Vector3.new(0, 1, 0)
	local floorY = hrp.Position.Y - 3
	for _, dist in ipairs({ 4.6, 3.6, 2.8 }) do
		for _, ang in ipairs({ 0, 30, -30, 65, -65, 110, -110 }) do
			local dir = CFrame.Angles(0, math.rad(ang), 0):VectorToWorldSpace(look)
			if not workspace:Raycast(eye, dir * (dist + 1.3), worldRP) then
				local p = eye + dir * dist
				local hit = workspace:Raycast(p, Vector3.new(0, -7, 0), worldRP)
				if hit and math.abs(hit.Position.Y - floorY) < 2.6 then
					local g = hit.Position
					if not inNoGo(g) and roomAt(g) then return g, math.atan2(dir.X, dir.Z) end   -- facing back at the player
				end
			end
		end
	end
	return nil, nil
end

local function spawnComp(plr: Player, spot: Vector3, heading: number)
	local m = Instance.new("Model")
	m.Name = tostring(plr.UserId)
	m:SetAttribute("OwnerId", plr.UserId)
	m:SetAttribute("OwnerName", plr.DisplayName)
	local tv = Instance.new("ObjectValue"); tv.Name = "Target"; tv.Parent = m
	local c: Comp = {
		owner = plr, uid = plr.UserId, model = m, tval = tv,
		pos = spot, heading = heading, speed = 0, vel = Vector3.zero,
		state = "", stateT = 0, actAt = now(),
		path = newPath(2.0, 4), pathN = newPath(1.2, 3), wps = nil, wpI = 1, pathGoal = nil, pathAt = 0, computing = false,
		target = nil, seenAt = 0, nextPunch = 0, style = "jab", hitDone = false, lastHead = nil,
		sideSign = if math.random() < 0.5 then 1 else -1, thinkAcc = 0, pubAcc = 0, lookAt = nil, waitSpot = nil, doorAcc = 0,
		pub = {},
	}
	m:SetAttribute("Spawn", spot)
	publish(c, true)
	setState(c, "grow")
	m.Parent = folder
	comps[plr] = c
	tell(plr, "Glamrock Freddy is on your side! He'll follow you and knock out animatronics that come for you.")
end

deployRE.OnServerEvent:Connect(function(plr: Player)
	if os.clock() - (lastDeploy[plr] or 0) < 1.2 or pending[plr] then return end
	lastDeploy[plr] = os.clock()
	if comps[plr] then tell(plr, "Your Glamrock Freddy is already here!"); return end
	if Store.get(plr) < 1 then return end
	if not playing() then tell(plr, "Set Glamrock Freddy down during a night."); return end
	-- one Glamrock Freddy per server at a time (Stark, 10 Dec 2026): someone else's is out, or being set down right now
	local other = next(comps)
	if other ~= nil or next(pending) ~= nil then
		local who = if other then (other :: Player).DisplayName else nil
		tell(plr, if who then "Only one Glamrock Freddy at a time! " .. who .. "'s is already here." else "Only one Glamrock Freddy at a time!")
		return
	end
	local ch, _, hrp = charOf(plr)
	if not (ch and hrp) or plr:GetAttribute("Spectating") then return end
	if plr:GetAttribute("Hiding") or plr:GetAttribute("CarryingBody") or ch:GetAttribute("Ragdolled")
		or plr:GetAttribute("GoldenFreddy") or plr:GetAttribute("GF_Captive") then
		tell(plr, "You can't set Freddy down right now.")
		return
	end
	refreshIgnore(true)
	if inNoGo(hrp.Position) then tell(plr, "Freddy is too big for the van! Set him down outside."); return end
	local spot, heading = placement(hrp)
	if not (spot and heading) then tell(plr, "Not enough room here for Freddy. Try a more open spot."); return end
	pending[plr] = true
	local ok = Store.spend(plr)
	pending[plr] = nil
	if not ok then tell(plr, "Couldn't use the figure right now. Try again in a moment."); return end
	if not playing() or plr.Parent ~= Players or next(comps) ~= nil then Store.refund(plr); return end
	spawnComp(plr, spot, heading)
end)

------------------------------------------------------------------------------------------- the brain
local function follow(c: Comp, dt: number)
	local leader, lhrp = leaderOf(c)
	if not (leader and lhrp) then
		if c.state ~= "idle" then setState(c, "idle") end
		c.lookAt = nil
		stand(c, dt)
		return
	end
	local lp = lhrp.Position
	local lfeet = lp - Vector3.new(0, 3, 0)
	-- his player is in the van: wait beside the foot of the ramp, facing out
	if inNoGo(lp) or VanZone.contains(lp) then
		local spot = waitSpotOf(c)
		if flat(spot - c.pos).Magnitude > 1.2 then
			if c.state ~= "follow" then setState(c, "follow") end
			local d = flat(spot - c.pos).Magnitude
			moveTo(c, spot, if d > 24 then CFG.RUN elseif d > 12 then CFG.JOG else CFG.WALK, dt)
		else
			if c.state ~= "wait" then setState(c, "wait") end
			settle(c, dt)
			faceToward(c, c.pos + vanOut * 10, dt, 3)
		end
		c.lookAt = nil
		return
	end
	c.waitSpot = nil
	local lv = flat(lhrp.AssemblyLinearVelocity)
	local moving = lv.Magnitude > 3
	local dir = if moving then lv.Unit else flat(lhrp.CFrame.LookVector)
	dir = if dir.Magnitude > 0.05 then dir.Unit else Vector3.new(0, 0, -1)
	local right = Vector3.new(-dir.Z, 0, dir.X)
	local rel = flat(c.pos - lp)
	local dist = rel.Magnitude
	-- keep to the side he is already on (only swap when he's well behind)
	if dist > 3 and math.abs(rel.Unit:Dot(right)) > 0.35 then c.sideSign = if rel:Dot(right) >= 0 then 1 else -1 end
	local goal = lfeet - dir * CFG.FOLLOW_BACK + right * CFG.FOLLOW_SIDE * c.sideSign
	-- a goal inside a wall: pull it back toward the player
	local probe = workspace:Raycast(lp, flat(goal - lp), worldRP)
	if probe then goal = lp + flat(goal - lp).Unit * math.max(1.5, probe.Distance - 1.6) - Vector3.new(0, 3, 0) end
	local inFront = dist < 9 and dist > 0.1 and rel.Unit:Dot(dir) > 0.5
	-- in his player's way: they're walking at him (he's in the lane ahead of them, within about a second of reaching him)
	local ahead, lateral = rel:Dot(dir), rel:Dot(right)
	local inWay = moving and ahead > 0.5 and ahead < 2.5 + lv.Magnitude * 0.85 and math.abs(lateral) < 3.4
	if inWay then
		-- step out of the lane, to the side he's already on (the other side if there's a wall)
		local away = if lateral >= 0 then right else -right
		if workspace:Raycast(c.pos + Vector3.new(0, 2.7, 0), away * 5, worldRP) then away = -away end
		goal = lfeet + dir * math.max(ahead, 0) + away * 4.8 - dir * 1.5
	elseif dist < 4 then
		goal = c.pos + (if dist > 0.1 then rel.Unit else -dir) * 3             -- too close: back off a little
	end
	local toGoal = flat(goal - c.pos).Magnitude
	-- idle (standing in the comfortable band) <-> follow; while his player is on the move he keeps walking with them
	if c.state == "idle" then
		if dist > CFG.BAND_MAX or dist < 4 or inWay or (moving and dist > CFG.BAND_MIN) then setState(c, "follow") end
	elseif c.state == "follow" then
		if not moving and not inWay and (toGoal < 1.5 or (dist >= CFG.BAND_MIN and dist <= CFG.BAND_MAX - 1.5 and not inFront)) then setState(c, "idle") end
	else
		setState(c, "follow")
	end
	if c.state == "follow" then
		-- the player's own speed, plus a catch-up that grows with how far behind he has fallen (walk .. run)
		local want = math.clamp(lv.Magnitude * 1.05 + math.max(0, dist - CFG.FOLLOW_BACK - 1) * 1.1, CFG.WALK, CFG.RUN)
		if inWay then want = math.max(want, CFG.JOG) end
		moveTo(c, goal, want, dt, nil, inWay)
	else
		settle(c, dt)
		faceToward(c, lp, dt, 2.5)
	end
	-- he glances at his player now and then; otherwise looks where he's going
	c.lookAt = if dist < 16 and (c.state == "idle" or math.floor(os.clock() / 3) % 3 == 0) then lp + Vector3.new(0, 1.4, 0) else nil
end

local function tick(c: Comp, dt: number)
	c.stateT += dt
	local s = c.state
	if s == "bye" then stand(c, dt); return end
	if s == "grow" then
		stand(c, dt)
		if c.stateT >= CFG.GROW then setState(c, "idle") end
		return
	end
	-- the protected spot (for the leash): his player, or the van's foot while they're inside it
	local leader, lhrp = leaderOf(c)
	local anchor = if lhrp then lhrp.Position else c.pos
	if lhrp and (inNoGo(lhrp.Position) or VanZone.contains(lhrp.Position)) then anchor = waitSpotOf(c) end
	local _ = leader
	local tNow = os.clock()

	if s == "charge" or s == "windup" or s == "strike" or s == "recover" or s == "cheer" then
		local a = c.target
		local head, feet = nil, nil
		if a then head, feet = enemyPoints(a) end
		if s == "strike" then
			-- the punch: impact once, then hold and recover
			stand(c, dt)
			if c.lastHead then faceToward(c, c.lastHead, dt, 10) end
			if not c.hitDone and c.stateT >= CFG.HIT_DELAY then
				c.hitDone = true
				if a and head then knockOut(c, a, head) end
			end
			if c.stateT >= CFG.STRIKE_LEN then
				c.target = nil; c.tval.Value = nil
				setState(c, "cheer")
			end
			return
		elseif s == "recover" then
			stand(c, dt)
			if c.stateT >= 0.45 then setState(c, "follow") end
			return
		elseif s == "cheer" then
			stand(c, dt)
			if c.stateT >= CFG.CHEER then setState(c, "follow") end
			return
		end
		-- charge / windup: is it still a fair target?
		local ok = a ~= nil and head ~= nil and feet ~= nil and targetable(c.uid, a)
			and flat((feet :: Vector3) - anchor).Magnitude <= CFG.LEASH + 6 and ((head :: Vector3).Y - c.pos.Y) <= CFG.MAX_HEAD
		if ok then
			local eye = c.pos + Vector3.new(0, 8.6, 0)
			if seesPoint(eye, (feet :: Vector3):Lerp(head :: Vector3, 0.7)) or seesPoint(eye, head :: Vector3) then c.seenAt = tNow end
			if tNow - c.seenAt > CFG.LOSE_SIGHT then ok = false end
		end
		if not ok then
			c.target = nil; c.tval.Value = nil
			if s == "windup" then setState(c, "recover") else setState(c, "follow") end
			return
		end
		local hd, ft = head :: Vector3, feet :: Vector3
		c.lastHead = hd
		c.lookAt = hd
		c.style = styleFor(c, hd)
		c.model:SetAttribute("Style", c.style)
		local m = (a :: any).model :: Model
		local ev = Vector3.new((m:GetAttribute("VelX") :: number?) or 0, 0, (m:GetAttribute("VelZ") :: number?) or 0)
		local aim = ft + ev * 0.3                                              -- meet it where it's going
		local toE = flat(aim - c.pos)
		local dE = flat(ft - c.pos).Magnitude
		local stand0 = STANDOFF[c.style] or 3.6
		local spot = aim - (if toE.Magnitude > 0.1 then toE.Unit else Vector3.new(0, 0, -1)) * stand0
		if s == "charge" then
			moveTo(c, spot, CFG.CHARGE, dt, if dE < 9 then hd else nil)
			local facing = math.abs(angDiff(math.atan2(-toE.X, -toE.Z), c.heading)) < math.rad(40)
			if dE <= CFG.REACH and facing then
				setState(c, "windup")
			end
		else -- windup
			moveTo(c, spot, 10, dt, hd)
			if c.stateT >= CFG.WIND then
				if dE <= CFG.HIT_REACH then
					c.hitDone = false
					c.nextPunch = tNow + CFG.COOLDOWN
					setState(c, "strike")
				else
					c.target = nil; c.tval.Value = nil
					c.nextPunch = tNow + 0.8
					setState(c, "recover")
				end
			end
		end
		return
	end

	-- following / idle / waiting: look for trouble a few times a second
	c.thinkAcc += dt
	if c.thinkAcc >= 0.2 then
		c.thinkAcc = 0
		if tNow >= c.nextPunch then
			local a, head = pickTarget(c, anchor)
			if a and head then
				c.target = a
				c.seenAt = tNow
				c.lastHead = head
				c.style = styleFor(c, head)
				c.model:SetAttribute("Style", c.style)
				c.tval.Value = (a :: any).model
				setState(c, "charge")
				return
			end
		end
	end
	follow(c, dt)
end

RunService.Heartbeat:Connect(function(dt)
	dt = math.min(dt, 0.1)
	if next(comps) == nil then return end
	refreshIgnore()
	for plr, c in pairs(comps) do
		if not c.model.Parent then comps[plr] = nil; continue end
		local ok, err = pcall(tick, c, dt)
		if not ok then warn("[FriendlyFreddy] tick error: ", err) end
		c.pubAcc += dt
		if c.pubAcc >= 0.05 then c.pubAcc = 0; publish(c) end
	end
end)

------------------------------------------------------------------------------------------- night end, leaving
workspace:GetAttributeChangedSignal("RoundState"):Connect(function()
	if playing() then return end
	for _, c in pairs(comps) do sayBye(c) end
end)
Players.PlayerRemoving:Connect(function(plr)
	local c = comps[plr]
	if c then sayBye(c) end
	lastDeploy[plr] = nil
	pending[plr] = nil
end)

print("[FriendlyFreddy] service ready (product", Store.productId(), ")")

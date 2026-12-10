--!strict
-- GoldenFreddyService (server, nights; u90, reesesbowls 9 Dec 2026). The 149 R$ "Revive as Golden Freddy" class.
-- A dead player who buys it comes back into the CURRENT night as Golden Freddy: a slow, quiet, player-controlled
-- animatronic who hunts the survivors, picks one up, carries them, and decides when to finish them (jumpscare + death).
--
-- The server owns every decision: who may revive, the transformation, stamina and speed, catching, the carry, the
-- jumpscare and the death, stuns, and clean-up. Clients only ask (GoldenFreddyRemote: "sprint", "grab", "finish") and
-- draw it (GoldenFreddyClient + GoldenFreddyAnimator). Numbers live in ReplicatedStorage.GoldenFreddyConfig.
--
-- How it plugs into the existing night:
--   * purchase: NightProducts (the one ProcessReceipt) calls ServerStorage.GoldenFreddyRevive:Invoke(plr). True = he
--     is coming back; false = not eligible right now, so a token is banked (GoldenFreddyTokens) and used the next time
--     this player goes down in this server (same rule as a Second Shift bought while alive).
--   * u92 (10 Dec 2026): the same product also works while ALIVE (the "Become animatronic" button): the survivor's body
--     is removed and he appears where they stood. Still needs someone else alive to hunt (else a token is banked).
--   * the Player is never replaced: plr.Character is set to a clone of ServerStorage.GoldenFreddyRig (R15 Humanoid,
--     20 Motor6D joints), so proximity voice, text chat and the player's identity carry on as before.
--   * he counts as an animatronic: CombatService lists him (ServerStorage.GFControl_<userId> gets "stun"), the AI
--     brains ignore him (player attribute GoldenFreddy), and GameLoop counts him as not-a-survivor.
--   * attributes: player GoldenFreddy = true; character GFCharacter, GF_State, GF_StateT, GF_Sprint, GF_Stamina,
--     GF_Carrying (victim userId), StunnedUntil, RootX/RootY/RootZ (for CombatService); victim player GF_Captive.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local C = require(RS:WaitForChild("GoldenFreddyConfig"))
local VanZone: any = require(RS:WaitForChild("VanZone"))
local toast = RS:WaitForChild("ScrapToast", 10) :: RemoteEvent?

local remote = RS:FindFirstChild(C.REMOTE) :: RemoteEvent?
if not remote then
	local r = Instance.new("RemoteEvent"); r.Name = C.REMOTE; r.Parent = RS; remote = r
end
local reviveFn = SS:FindFirstChild("GoldenFreddyRevive") :: BindableFunction?
if not reviveFn then
	local f = Instance.new("BindableFunction"); f.Name = "GoldenFreddyRevive"; f.Parent = SS; reviveFn = f
end

local function now(): number return workspace:GetServerTimeNow() end
local function playing(): boolean return workspace:GetAttribute("RoundState") == "playing" end
local function flat(v: Vector3): Vector3 return Vector3.new(v.X, 0, v.Z) end
local function announce(msg: string) if toast then toast:FireAllClients(msg) end end

type GF = {
	plr: Player, char: Model, hum: Humanoid, hrp: BasePart,
	state: string, token: number,
	stamina: number, sprintWant: boolean, sprinting: boolean, lastSprint: number,
	victim: Player?, hold: Motor6D?, grabFrom: CFrame?, grabTo: CFrame?, grabStart: number, carryStart: number,
	lastGrab: number, stunUntil: number, control: BindableEvent, conns: { RBXScriptConnection },
	fastFor: number,
}
local active: { [Player]: GF } = {}
local reviving: { [Player]: boolean } = {}
local captor: { [Player]: Player } = {}            -- victim -> Golden Freddy player
type Saved = { cc: { [BasePart]: boolean }, ml: { [BasePart]: boolean } }
local saved: { [Player]: Saved } = {}

local function setState(g: GF, s: string)
	g.state = s
	g.token += 1
	g.char:SetAttribute("GF_State", s)
	g.char:SetAttribute("GF_StateT", now())
end

local function aliveChar(plr: Player): (Model?, Humanoid?, BasePart?)
	local ch = plr.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	if ch and hum and hrp and hum.Health > 0 then return ch, hum, hrp end
	return nil, nil, nil
end

-- a survivor: alive, in the night, not an animatronic, not a watching dev
local function isSurvivor(p: Player): boolean
	if p:GetAttribute("GoldenFreddy") or p:GetAttribute("Spectating") or p:GetAttribute("DevInvisible") then return false end
	return aliveChar(p) ~= nil
end
local function anySurvivor(except: Player?): boolean
	for _, p in ipairs(Players:GetPlayers()) do if p ~= except and isSurvivor(p) then return true end end
	return false
end

local function eligible(plr: Player): (boolean, string?)
	if plr.Parent ~= Players then return false, "gone" end
	if not playing() then return false, "The night is over." end
	if active[plr] or reviving[plr] then return false, "Already Golden Freddy." end
	-- u92 (10 Dec 2026, reesesbowls): alive players may buy it too (the "Become animatronic" button). Not while hidden in
	-- a locker, knocked down, or already in his hand.
	if not plr:GetAttribute("Spectating") then
		local ch = aliveChar(plr)
		if not ch then return false, "Not in the night." end
		if plr:GetAttribute("Hiding") or plr:GetAttribute("GF_Captive") or ch:GetAttribute("Ragdolled") then
			return false, "Not right now."
		end
	end
	-- (Studio only: workspace attribute GF_StudioTest lets a solo playtest skip this check)
	if not anySurvivor(plr) and not (RunService:IsStudio() and workspace:GetAttribute("GF_StudioTest")) then
		return false, "Nobody is left alive to hunt."
	end
	return true, nil
end

------------------------------------------------------------------------------------------------- pose maths
-- Where a rig part is when the joints hold a given pose (the same CFrame.Angles the client animator uses), relative to
-- the root. Used to put the victim exactly in the carry hand without the server running the animation.
local function A(x: number, y: number, z: number): CFrame return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z)) end
local CARRY_POSE: { [string]: CFrame } = {
	RightShoulder = A(78, -8, 10), RightElbow = A(28, 0, 0), RightWrist = A(-10, 0, 0),
}
local function motorOf(char: Model, name: string): Motor6D?
	for _, d in ipairs(char:GetDescendants()) do if d:IsA("Motor6D") and d.Name == name then return d end end
	return nil
end
local function handInRoot(char: Model, pose: { [string]: CFrame }): CFrame
	local cf = CFrame.identity -- HumanoidRootPart
	for _, j in ipairs({ "Root", "Waist", "RightShoulder", "RightElbow", "RightWrist" }) do
		local m = motorOf(char, j)
		if m then cf = cf * m.C0 * (pose[j] or CFrame.identity) * m.C1:Inverse() end
	end
	return cf
end

------------------------------------------------------------------------------------------------- the victim
local function freeVictim(g: GF, placeSafely: boolean)
	local v = g.victim
	g.victim = nil
	g.char:SetAttribute("GF_Carrying", nil)
	if g.hold then g.hold:Destroy(); g.hold = nil end
	if not v then return end
	captor[v] = nil
	v:SetAttribute("GF_Captive", nil)
	local ch, hum, hrp = aliveChar(v)
	local s = saved[v]
	saved[v] = nil
	if ch and s then
		for p, on in pairs(s.cc) do if p.Parent then p.CanCollide = on end end
		for p, on in pairs(s.ml) do if p.Parent then p.Massless = on end end
	end
	if hum then hum.PlatformStand = false; hum.AutoRotate = true end
	if hrp then
		hrp.RootPriority = 0
		if placeSafely and g.hrp.Parent then
			-- set them down on the floor in front of him, facing him
			local front = g.hrp.Position + flat(g.hrp.CFrame.LookVector) * 3.2
			local hit = workspace:Raycast(front + Vector3.new(0, 4, 0), Vector3.new(0, -14, 0), (function()
				local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.FilterDescendantsInstances = { g.char, ch :: Instance }; return rp end)())
			local y = hit and hit.Position.Y + 3 or front.Y
			local at = Vector3.new(front.X, y, front.Z)
			hrp.CFrame = CFrame.lookAt(at, Vector3.new(g.hrp.Position.X, y, g.hrp.Position.Z))
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
		pcall(function() hrp:SetNetworkOwner(v) end)
	end
end

local function holdVictim(g: GF, v: Player)
	local ch, hum, hrp = aliveChar(v)
	if not (ch and hum and hrp) then return end
	local s: Saved = { cc = {}, ml = {} }
	for _, d in ipairs(ch:GetDescendants()) do
		if d:IsA("BasePart") then
			s.cc[d] = d.CanCollide; s.ml[d] = d.Massless
			d.CanCollide = false; d.Massless = true
		end
	end
	saved[v] = s
	hum.PlatformStand = true
	hum.AutoRotate = false
	hrp.RootPriority = -10
	g.hrp.RootPriority = 20
	g.victim = v
	captor[v] = g.plr
	v:SetAttribute("GF_Captive", g.plr.UserId)
	g.char:SetAttribute("GF_Carrying", v.UserId)
	-- the victim slides from where they stood into his hand while he reaches, grabs and lifts (root space first,
	-- then re-parented to the hand once the carry pose is reached, so nothing jumps)
	local m = Instance.new("Motor6D")
	m.Name = "GF_Hold"
	m.Part0 = g.hrp
	m.Part1 = hrp
	m.C0 = g.hrp.CFrame:ToObjectSpace(hrp.CFrame)
	m.C1 = CFrame.identity
	g.grabFrom = m.C0
	local hand = handInRoot(g.char, CARRY_POSE)
	local grip = (g.char:FindFirstChild("RightHand") :: BasePart):FindFirstChild("CarryGrip") :: Attachment?
	local gripInRoot = hand * (grip and grip.CFrame or CFrame.identity)
	-- held up in front of his face, facing him, torso in the palm
	g.grabTo = CFrame.new(gripInRoot.Position + Vector3.new(0.5, -0.9, -0.7)) * CFrame.Angles(0, math.pi, 0)
	m.Parent = g.hrp
	g.hold = m
	g.grabStart = os.clock()
	pcall(function() hrp:SetNetworkOwner(g.plr) end)
end

local function reparentToHand(g: GF)
	local m = g.hold
	if not (m and g.grabTo) then return end
	local handPart = g.char:FindFirstChild("RightHand") :: BasePart?
	if not handPart then return end
	local hand = handInRoot(g.char, CARRY_POSE)
	local victimInRoot = g.grabTo :: CFrame
	m.Part0 = handPart
	m.C0 = hand:Inverse() * victimInRoot
end

------------------------------------------------------------------------------------------------- end / clean-up
local function endGF(plr: Player, why: string)
	local g = active[plr]
	if not g then return end
	active[plr] = nil
	freeVictim(g, true)
	for _, c in ipairs(g.conns) do c:Disconnect() end
	g.control:Destroy()
	plr:SetAttribute("GoldenFreddy", nil)
	if plr.Parent == Players then
		-- back to being a dead survivor: the night's normal rules take it from here (GameLoop respawns at the next night)
		plr:SetAttribute("Spectating", true)
	end
	if g.char.Parent then g.char:Destroy() end
	if why ~= "" then print("[GoldenFreddy] ended for", plr.Name, "-", why) end
end

------------------------------------------------------------------------------------------------- stun
local function stun(g: GF, seconds: number)
	if active[g.plr] ~= g or g.state == "finish" then return end
	g.stunUntil = os.clock() + seconds
	g.char:SetAttribute("StunnedUntil", now() + seconds)
	if g.victim and C.STUN_DROPS_VICTIM then
		local v = g.victim
		freeVictim(g, true)
		if v and v.Parent then announce(v.DisplayName .. " broke free while Golden Freddy was stunned!") end
	end
	setState(g, "stun")
	local tok = g.token
	task.delay(seconds, function()
		if active[g.plr] == g and g.token == tok then setState(g, "idle") end
	end)
end

------------------------------------------------------------------------------------------------- spawn point
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function standable(p: Vector3, ignore: { Instance }): Vector3?
	rayParams.FilterDescendantsInstances = ignore
	local down = workspace:Raycast(p + Vector3.new(0, 3, 0), Vector3.new(0, -20, 0), rayParams)
	if not down then return nil end
	local floor = down.Position
	-- he is 8 studs tall: need headroom (a death in a vent or under a table can't be his spawn)
	local up = workspace:Raycast(floor + Vector3.new(0, 0.5, 0), Vector3.new(0, 8.6, 0), rayParams)
	if up then return nil end
	return floor
end
local function pickSpawn(plr: Player): CFrame
	local ignore: { Instance } = {}
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ignore, p.Character) end end
	local old = plr.Character
	local oldRoot = old and old:FindFirstChild("HumanoidRootPart") :: BasePart?
	local tries: { Vector3 } = {}
	if oldRoot and not VanZone.contains(oldRoot.Position) then
		local o = oldRoot.Position
		table.insert(tries, o)
		for i = 0, 7 do
			local a = i * math.pi / 4
			table.insert(tries, o + Vector3.new(math.cos(a) * 4, 0, math.sin(a) * 4))
		end
	end
	if VanZone.DOOR_INSIDE then table.insert(tries, VanZone.DOOR_INSIDE) end
	if VanZone.DOOR2_INSIDE then table.insert(tries, VanZone.DOOR2_INSIDE) end
	for _, t in ipairs(tries) do
		local f = standable(t, ignore)
		if f then
			local yaw = math.random() * math.pi * 2
			return CFrame.new(f) * CFrame.Angles(0, yaw, 0)
		end
	end
	return CFrame.new((VanZone.DOOR_INSIDE or Vector3.new(0, 5, 0)))
end

------------------------------------------------------------------------------------------------- start
local function start(plr: Player): boolean
	local ok = eligible(plr)
	if not ok then return false end
	local template = SS:FindFirstChild("GoldenFreddyRig") :: Model?
	if not template then warn("[GoldenFreddy] ServerStorage.GoldenFreddyRig is missing") return false end
	reviving[plr] = true
	local wasAlive = not plr:GetAttribute("Spectating")   -- u92: bought while alive (the anytime button)
	local oldChar = plr.Character
	local spawnCF = pickSpawn(plr)
	local char = template:Clone()
	char.Name = plr.Name
	char:SetAttribute("GFCharacter", true)
	char:SetAttribute("GF_UserId", plr.UserId)
	char:SetAttribute("GF_Stamina", C.STAMINA_MAX)
	char:SetAttribute("GF_Sprint", false)
	local hum = char:FindFirstChildOfClass("Humanoid") :: Humanoid
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart
	hum.DisplayName = "Golden Freddy"
	hum.WalkSpeed = 0
	hum.AutoRotate = false
	hum.MaxHealth = 100; hum.Health = 100
	hum.RequiresNeck = false
	-- heavy turning: the client sets this attachment's target to the camera yaw; it turns at a capped rate
	local att = Instance.new("Attachment"); att.Name = "GF_TurnAtt"; att.Parent = hrp
	local align = Instance.new("AlignOrientation")
	align.Name = "GF_Turn"; align.Mode = Enum.OrientationAlignmentMode.OneAttachment; align.Attachment0 = att
	align.MaxTorque = 1e7; align.MaxAngularVelocity = math.rad(C.TURN_RATE); align.Responsiveness = 30
	align.CFrame = spawnCF.Rotation
	align.Parent = hrp
	CollectionService:AddTag(char, "GoldenFreddyChar")
	-- the rig is built standing on Y = 0, so the root's height there is how far above the floor it belongs
	char:PivotTo(spawnCF + Vector3.new(0, hrp.Position.Y + 0.1, 0))

	local control = Instance.new("BindableEvent")
	control.Name = "GFControl_" .. plr.UserId
	control.Parent = SS
	local g: GF = {
		plr = plr, char = char, hum = hum, hrp = hrp, state = "activate", token = 0,
		stamina = C.STAMINA_MAX, sprintWant = false, sprinting = false, lastSprint = 0,
		victim = nil, hold = nil, grabFrom = nil, grabTo = nil, grabStart = 0, carryStart = 0,
		lastGrab = 0, stunUntil = 0, control = control, conns = {}, fastFor = 0,
	}
	table.insert(g.conns, control.Event:Connect(function(cmd: any, arg: any)
		if cmd == "stun" and type(arg) == "number" and arg > 0 and arg < 30 then stun(g, arg) end
	end))

	plr:SetAttribute("GoldenFreddyTokens", nil)
	plr:SetAttribute("GoldenFreddy", true)     -- before the swap, so every CharacterAdded listener already sees it
	char.Parent = workspace
	plr.Character = char
	plr:SetAttribute("Spectating", nil)
	-- u92: an alive survivor's old body just disappears (Destroy fires no Died: no ragdoll, no sellable body, no
	-- Spectating). A carried body is dropped by CombatService; scrap slots clear on CharacterAdded, same as a death.
	if wasAlive and oldChar and oldChar ~= char then oldChar:Destroy() end
	pcall(function() hrp:SetNetworkOwner(plr) end)
	active[plr] = g
	reviving[plr] = nil
	setState(g, "activate")
	table.insert(g.conns, hum.Died:Connect(function() task.defer(endGF, plr, "humanoid died") end))
	table.insert(g.conns, char.AncestryChanged:Connect(function()
		if not char:IsDescendantOf(workspace) then task.defer(endGF, plr, "character removed") end
	end))
	announce(plr.DisplayName .. (wasAlive and " has turned into GOLDEN FREDDY..." or " has come back as GOLDEN FREDDY..."))
	local tok = g.token
	task.delay(C.ACTIVATE_TIME, function()
		if active[plr] == g and g.token == tok then setState(g, "idle") end
	end)
	return true
end

(reviveFn :: BindableFunction).OnInvoke = function(plr: Player): boolean
	local okCall, started = pcall(start, plr)
	if not okCall then warn("[GoldenFreddy] start failed:", started); reviving[plr] = nil; return false end
	return started == true
end

------------------------------------------------------------------------------------------------- client requests
local lastMsg: { [Player]: number } = {}
local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude
sightParams.RespectCanCollide = true

local function tryGrab(g: GF, target: Player)
	if g.state ~= "idle" or g.victim or os.clock() - g.lastGrab < C.GRAB_COOLDOWN then return end
	if not isSurvivor(target) or target:GetAttribute("Hiding") or captor[target] then return end
	local tch, _, thrp = aliveChar(target)
	if not (tch and thrp) or tch:GetAttribute("Ragdolled") then return end
	local d = thrp.Position - g.hrp.Position
	local fd = flat(d)
	if fd.Magnitude > C.GRAB_RANGE + 1.5 or math.abs(d.Y) > 6 then return end    -- a little slack for latency
	if fd.Magnitude > 2 and fd.Unit:Dot(flat(g.hrp.CFrame.LookVector).Unit) < C.GRAB_CONE - 0.2 then return end
	sightParams.FilterDescendantsInstances = { g.char, tch }
	local eye = g.hrp.Position + Vector3.new(0, 2, 0)
	local hit = workspace:Raycast(eye, thrp.Position - eye, sightParams)
	if hit then return end                                                           -- a wall between them
	g.lastGrab = os.clock()
	holdVictim(g, target)
	setState(g, "grab")
	local tok = g.token
	announce(string.format("Golden Freddy caught %s!", target.DisplayName))
	task.delay(C.GRAB_TIME, function()
		if active[g.plr] ~= g or g.token ~= tok then return end
		if g.victim == target then
			reparentToHand(g)
			g.carryStart = os.clock()
			setState(g, "idle")
		end
	end)
end

local function tryFinish(g: GF)
	if g.state ~= "idle" or not g.victim or not g.hold or g.hold.Part0 == g.hrp then return end
	local v = g.victim :: Player
	setState(g, "finish")
	local tok = g.token
	task.delay(C.FINISH_KILL_AT, function()
		if active[g.plr] ~= g or g.token ~= tok or g.victim ~= v then return end
		local _, hum = aliveChar(v)
		freeVictim(g, false)
		if hum then
			v:SetAttribute("KilledBy", "Golden Freddy")
			hum.Health = 0
		end
	end)
	task.delay(C.FINISH_TIME, function()
		if active[g.plr] == g and g.token == tok then setState(g, "idle") end
	end)
end

;(remote :: RemoteEvent).OnServerEvent:Connect(function(plr: Player, cmd: any, arg: any)
	local g = active[plr]
	if not g or type(cmd) ~= "string" then return end
	local t = os.clock()
	if cmd == "sprint" then
		g.sprintWant = arg == true
		return
	elseif cmd == "look" then
		-- head direction for everyone else's screen (degrees relative to his body); cosmetic, clamped
		if typeof(arg) == "Vector2" and arg.X == arg.X and arg.Y == arg.Y then
			g.char:SetAttribute("GF_Look", Vector2.new(math.clamp(arg.X, -70, 70), math.clamp(arg.Y, -45, 35)))
		end
		return
	end
	if lastMsg[plr] and t - lastMsg[plr] < 0.2 then return end
	lastMsg[plr] = t
	if cmd == "grab" and typeof(arg) == "Instance" and arg:IsA("Player") and arg ~= plr then
		tryGrab(g, arg)
	elseif cmd == "finish" then
		tryFinish(g)
	end
end)

------------------------------------------------------------------------------------------------- the loop
local function ease(x: number): number x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
-- u92: how many survivors are alive, for the clients' offer cards (a far-away character may not be streamed in on
-- their screen, so they can't count it themselves). workspace attribute GF_Survivors.
local lastCount = 0
RunService.Heartbeat:Connect(function()
	if os.clock() - lastCount < 0.25 then return end
	lastCount = os.clock()
	local n = 0
	for _, p in ipairs(Players:GetPlayers()) do if isSurvivor(p) then n += 1 end end
	if workspace:GetAttribute("GF_Survivors") ~= n then workspace:SetAttribute("GF_Survivors", n) end
end)
RunService.Heartbeat:Connect(function(dt)
	for plr, g in pairs(active) do
		if not g.char.Parent or not g.hrp.Parent then continue end
		local p = g.hrp.Position
		-- CombatService reads these to aim tasers / grenades at him (RootY + 5 = chest height, like the AI ones)
		g.char:SetAttribute("RootX", p.X)
		g.char:SetAttribute("RootY", p.Y - g.hum.HipHeight - g.hrp.Size.Y / 2)
		g.char:SetAttribute("RootZ", p.Z)

		local v = g.hrp.AssemblyLinearVelocity
		local speed = flat(v).Magnitude
		local moving = g.hum.MoveDirection.Magnitude > 0.1
		local free = g.state == "idle"
		-- stamina
		local canSprint = free and not g.victim and moving
		if g.sprinting then
			if not (g.sprintWant and canSprint) or g.stamina <= 0 then g.sprinting = false end
		elseif g.sprintWant and canSprint and g.stamina >= C.SPRINT_MIN_START then
			g.sprinting = true
		end
		if g.sprinting then
			g.stamina = math.max(0, g.stamina - C.SPRINT_DRAIN * dt)
			g.lastSprint = os.clock()
		elseif os.clock() - g.lastSprint > C.REGEN_DELAY then
			g.stamina = math.min(C.STAMINA_MAX, g.stamina + (moving and C.REGEN_WALK or C.REGEN_STILL) * dt)
		end
		local st = math.floor(g.stamina + 0.5)
		if g.char:GetAttribute("GF_Stamina") ~= st then g.char:SetAttribute("GF_Stamina", st) end
		if g.char:GetAttribute("GF_Sprint") ~= g.sprinting then g.char:SetAttribute("GF_Sprint", g.sprinting) end
		-- speed by state
		local ws = 0
		if free then ws = g.victim and C.CARRY_WALK_SPEED or (g.sprinting and C.SPRINT_SPEED or C.WALK_SPEED) end
		if g.hum.WalkSpeed ~= ws then g.hum.WalkSpeed = ws end
		local align = g.hrp:FindFirstChild("GF_Turn") :: AlignOrientation?
		if align then
			align.MaxAngularVelocity = math.rad((free and (g.sprinting and C.TURN_RATE_SPRINT or C.TURN_RATE)) or 0)
		end
		-- movement sanity: a client can't make him faster than his sprint for long
		if speed > C.SPRINT_SPEED * 1.5 and g.hum.FloorMaterial ~= Enum.Material.Air then
			g.fastFor += dt
			if g.fastFor > 0.75 then
				g.hrp.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
				g.fastFor = 0
			end
		else
			g.fastFor = 0
		end
		-- the grab: slide the victim into his hand
		if g.state == "grab" and g.hold and g.hold.Part0 == g.hrp and g.grabFrom and g.grabTo then
			local a = ease((os.clock() - g.grabStart) / C.GRAB_TIME)
			-- a little lift arc on the way up
			local arc = CFrame.new(0, math.sin(a * math.pi) * 0.6, 0)
			g.hold.C0 = (g.grabFrom :: CFrame):Lerp(g.grabTo :: CFrame, a) * arc
		end
		-- the victim must still be there and alive
		if g.victim then
			local vv = g.victim
			if vv.Parent ~= Players or not aliveChar(vv) or captor[vv] ~= plr then
				freeVictim(g, false)
				if g.state == "grab" then setState(g, "idle") end
			elseif g.carryStart > 0 and g.state == "idle" and os.clock() - g.carryStart > C.MAX_CARRY_TIME then
				freeVictim(g, true)
				announce("Golden Freddy's grip gave out.")
			end
		end
	end
end)

------------------------------------------------------------------------------------------------- tokens, round end, leaving
local function watchPlayer(plr: Player)
	plr:GetAttributeChangedSignal("Spectating"):Connect(function()
		if not plr:GetAttribute("Spectating") then return end
		task.delay(5, function()
			local t = (plr:GetAttribute("GoldenFreddyTokens") :: number?) or 0
			if t > 0 and eligible(plr) and start(plr) then
				plr:SetAttribute("GoldenFreddyTokens", math.max(0, t - 1))
			end
		end)
	end)
end
Players.PlayerAdded:Connect(watchPlayer)
for _, p in ipairs(Players:GetPlayers()) do watchPlayer(p) end

workspace:GetAttributeChangedSignal("RoundState"):Connect(function()
	if playing() then return end
	for plr in pairs(active) do endGF(plr, "round ended") end
	for _, p in ipairs(Players:GetPlayers()) do p:SetAttribute("GF_Captive", nil) end
end)
workspace:GetAttributeChangedSignal("Night"):Connect(function()
	for _, p in ipairs(Players:GetPlayers()) do p:SetAttribute("GoldenFreddyTokens", nil) end
end)

Players.PlayerRemoving:Connect(function(plr)
	lastMsg[plr] = nil
	if active[plr] then endGF(plr, "left the game") end
	reviving[plr] = nil
	local cp = captor[plr]
	local g = cp and active[cp]
	if g and g.victim == plr then
		freeVictim(g, false)
		if g.state == "grab" or g.state == "finish" then setState(g, "idle") end
	end
	captor[plr] = nil
	saved[plr] = nil
end)

-- a survivor's own death by something else while held (shouldn't happen: the AI ignores captives) is caught by the loop.
print("[GoldenFreddy] service ready (product", C.PRODUCT_ID, ")")

-- u133 (20 Dec 2026, Hannah's Claude): reference copy of the Night 4 garage door scripts.
-- The live versions are in Studio (Night 4, place 111983232059145, saved v211). If they differ, Studio wins.
-- Three scripts:
--   ReplicatedStorage.GarageDoorTrack                  (ModuleScript)  shared track + motion maths
--   ServerScriptService.GarageDoorService              (Script)        state, prompt, sound, noise, lure, safety eye
--   StarterPlayer.StarterPlayerScripts.GarageDoorClient (LocalScript)  per-frame animation on every client
-- Plus the u133 edits in FreddyBrain (canSee cone), FreddyBrain/SpringtrapBrain (FreddyPass outdoor parts) and
-- N4AnimatronicAudio (deeper growl), described in systems/night4_nightmares/README.md section u133.

--[[ ===== ReplicatedStorage.GarageDoorTrack (ModuleScript) ===== ]]
--!strict
-- How the door moves (like a real sectional door): 6 panels ride a track. The track runs straight up the inside face of the
-- garage wall from the floor (Y0) to YC, bends through a quarter circle of radius R, then runs flat under the ceiling into
-- the garage (-Z). Each panel spans two track points H apart (its bottom and top rollers), so neighbours share a hinge line,
-- never gap or overlap, and a panel on the bend is a chord inside the curve (never swings out toward the wall or header).
local T = {}
T.X0 = -84.96          -- door centre X (opening between jambs x -98.06 .. -71.86)
T.Z0 = 193.6           -- panel centre plane when closed: 0.79 inside the interior wall face (194.39), clear of the inside casing (194.02)
T.Y0 = 4.0             -- garage floor top (Floor_Garage)
T.N = 6                -- panels
T.H = 14.75 / 6        -- panel height: door 4.0 .. 18.75 (opening top 18.53, so it laps 0.22 behind the header)
T.W = 26.6             -- panel width: laps 0.2 behind each jamb, 0.1 clear of the inside side casings
T.D = 0.4              -- panel thickness
T.YC = 18.8            -- straight track ends here (above the closed door's top, so the closed door is flat)
T.R = 3.6              -- bend radius: open door hangs at y YC + R = 22.4 (ceiling underside 23.8)
T.L1 = T.YC - T.Y0
T.L2 = math.pi * T.R / 2
T.TRAVEL = T.L1 + T.L2 + 0.05   -- open: the bottom panel's lower roller just past the bend
T.DUR = 2.5            -- seconds for a full open or close (Hannah)
T.RAMP = 0.16          -- fraction of the move spent speeding up / slowing down (soft start and stop, steady middle)

function T.point(s: number): (number, number)
	if s <= T.L1 then return T.Y0 + s, T.Z0 end
	if s <= T.L1 + T.L2 then
		local a = (s - T.L1) / T.R
		return T.YC + T.R * math.sin(a), T.Z0 - T.R * (1 - math.cos(a))
	end
	return T.YC + T.R, T.Z0 - T.R - (s - T.L1 - T.L2)
end

function T.panelCF(i: number, u: number): CFrame
	local s = (i - 1) * T.H + u * T.TRAVEL
	local ya, za = T.point(s)
	local yb, zb = T.point(s + T.H)
	local up = Vector3.new(0, yb - ya, zb - za).Unit
	return CFrame.fromMatrix(Vector3.new(T.X0, (ya + yb) / 2, (za + zb) / 2), Vector3.xAxis, up)
end

function T.ease(t: number): number
	t = math.clamp(t, 0, 1)
	local r = T.RAMP
	local v = 1 / (1 - r)
	if t < r then return 0.5 * v * t * t / r end
	if t > 1 - r then return 1 - 0.5 * v * (1 - t) * (1 - t) / r end
	return v * (t - r / 2)
end

function T.openness(door: Instance, now: number): (number, boolean)
	local from = (door:GetAttribute("GDFrom") :: number?) or 0
	local to = (door:GetAttribute("GDTo") :: number?) or 0
	local t0 = (door:GetAttribute("GDT0") :: number?) or 0
	local dur = (door:GetAttribute("GDDur") :: number?) or T.DUR
	local k = dur > 0 and (now - t0) / dur or 1
	if k >= 1 then return to, false end
	if k <= 0 then return from, true end
	return from + (to - from) * T.ease(k), true
end

return T

--[[ ===== ServerScriptService.GarageDoorService (Script), main parts ===== ]]
-- (header comment in Studio explains replication, collision, safety eye, noise and tunables; see README u133)
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local T = require(RS:WaitForChild("GarageDoorTrack"))
local door = workspace:WaitForChild("Facility"):WaitForChild("Solids"):WaitForChild("Porch"):WaitForChild("GarageDoor")
local anchor = door:WaitForChild("PromptAnchor")
local prompt = anchor:WaitForChild("ProximityPrompt") :: ProximityPrompt
local lamp = door:FindFirstChild("Track") and door.Track:FindFirstChild("OpenerLamp")
local light = lamp and lamp:FindFirstChildOfClass("PointLight")
local NoiseBus = (function() local m = SS:FindFirstChild("NoiseBus"); return m and require(m) or nil end)()

local function wnum(k: string, d: number): number local v = workspace:GetAttribute(k); return typeof(v) == "number" and v or d end
for k, v in pairs({ N4GarageLureRange = 140, N4GarageLureTime = 30, N4GarageNoise = 1, N4GarageCooldown = 1 }) do
	if workspace:GetAttribute(k) == nil then workspace:SetAttribute(k, v) end
end

local parts: { BasePart } = {}
for _, d in ipairs(door:GetDescendants()) do
	if d:IsA("BasePart") and d:GetAttribute("GDPanel") then table.insert(parts, d) end
end
local function place(u: number)
	local cfs = table.create(#parts)
	for i, p in ipairs(parts) do cfs[i] = T.panelCF(p:GetAttribute("GDPanel"), u) * (p:GetAttribute("GDOff") :: CFrame) end
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

local function mkSound(name: string, id: string): Sound
	local s = anchor:FindFirstChild(name) :: Sound?
	if not s then
		s = Instance.new("Sound"); (s :: Sound).Name = name; (s :: Sound).Parent = anchor
	end
	local snd = s :: Sound
	snd.SoundId = id
	snd.RollOffMode = Enum.RollOffMode.InverseTapered
	snd.RollOffMinDistance = 40; snd.RollOffMaxDistance = 320
	return snd
end
-- "Garage Door Opening 3" / "Garage Door Opening 1" (Zelgraz, free Creator Store audio, checked to load in this place)
local openSnd = mkSound("GarageOpen", "rbxassetid://117109460511300")
local closeSnd = mkSound("GarageClose", "rbxassetid://99869250332861")
for _, s in ipairs({ openSnd, closeSnd }) do s.PlaybackSpeed = 1.25 end

local busy = false
local moveId = 0

local function fredbear(): Model? return workspace:FindFirstChild("Freddy") :: Model? end
local function lure()
	local f = fredbear()
	local lures = workspace:FindFirstChild("Lures")
	if not (f and lures) then return end
	local fx, fz = f:GetAttribute("RootX"), f:GetAttribute("RootZ")
	if typeof(fx) ~= "number" or typeof(fz) ~= "number" then return end
	local spot = Vector3.new(T.X0, T.Y0 + 0.5, T.Z0 - 7)   -- just inside the garage, in front of the door
	if (Vector3.new(fx, 0, fz) - Vector3.new(spot.X, 0, spot.Z)).Magnitude > wnum("N4GarageLureRange", 140) then return end
	local l = lures:FindFirstChild("GarageDoorLure") :: BasePart?
	if not l then
		local p = Instance.new("Part")
		p.Name = "GarageDoorLure"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
		p.Transparency = 1; p.Size = Vector3.one; p.Parent = lures
		l = p
	end
	(l :: BasePart).CFrame = CFrame.new(spot)
	;(l :: BasePart):SetAttribute("Expires", workspace:GetServerTimeNow() + wnum("N4GarageLureTime", 30))
	local lp = l :: BasePart
	task.spawn(function()
		while lp.Parent and (lp:GetAttribute("Expires") or 0) > workspace:GetServerTimeNow() do
			local x, z = f:GetAttribute("RootX"), f:GetAttribute("RootZ")
			if typeof(x) == "number" and typeof(z) == "number" and (Vector3.new(x, 0, z) - Vector3.new(spot.X, 0, spot.Z)).Magnitude < 6 then
				lp:SetAttribute("Expires", math.min(lp:GetAttribute("Expires"), workspace:GetServerTimeNow() + wnum("N4GarageLureLook", 3.5)))
				f:SetAttribute("GarageLured", (f:GetAttribute("GarageLured") or 0) + 1)
				return
			end
			task.wait(0.25)
		end
	end)
end

local function inDoorway(p: Vector3, pad: number): boolean
	return math.abs(p.X - T.X0) < T.W / 2 + pad and math.abs(p.Z - T.Z0) < 2.4 + pad and p.Y > T.Y0 - 3 and p.Y < T.Y0 + 12
end
local function blocked(): boolean
	for _, pl in ipairs(Players:GetPlayers()) do
		local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if hrp and inDoorway(hrp.Position, 1.2) then return true end
	end
	for _, m in ipairs(workspace:GetChildren()) do
		local x, y, z = m:GetAttribute("RootX"), m:GetAttribute("RootY"), m:GetAttribute("RootZ")
		if m:IsA("Model") and typeof(x) == "number" and typeof(z) == "number" then
			if inDoorway(Vector3.new(x, (typeof(y) == "number" and y or 0) + 1, z), 2.6) then return true end
		end
	end
	return false
end

local function setPrompt()
	local open = (door:GetAttribute("GDTo") or 0) > 0.5
	prompt.ActionText = open and "Close" or "Open"
end

local function move(to: number, from: number?)
	moveId += 1
	local id = moveId
	local now = workspace:GetServerTimeNow()
	local cur = from or T.openness(door, now)
	local dur = T.DUR * math.abs(to - cur)
	if dur < 0.05 then return end
	busy = true
	prompt.Enabled = false
	door:SetAttribute("GDFrom", cur); door:SetAttribute("GDTo", to); door:SetAttribute("GDDur", dur); door:SetAttribute("GDT0", now)
	door:SetAttribute("GDState", to > cur and "opening" or "closing")
	local snd = to > cur and openSnd or closeSnd
	openSnd:Stop(); closeSnd:Stop()
	snd.Volume = wnum("GDVolume", 3); snd.TimePosition = 0; snd:Play()
	if light then light.Enabled = true end
	lure()
	task.spawn(function()
		local t = 0
		while id == moveId and t < dur + 0.05 do
			if NoiseBus then NoiseBus.emit(Vector3.new(T.X0, T.Y0 + 2, T.Z0 - 2), wnum("N4GarageNoise", 1)) end
			if to < cur and T.openness(door, workspace:GetServerTimeNow()) > 0.1 and blocked() then
				if id == moveId then move(1) end
				return
			end
			local step = 0.25
			task.wait(step); t += step
		end
		if id ~= moveId then return end
		place(to)
		door:SetAttribute("GDState", to > 0.5 and "open" or "closed")
		task.delay(0.6, function() if id == moveId and light then light.Enabled = false end end)
		task.wait(wnum("N4GarageCooldown", 1))
		if id == moveId then busy = false; setPrompt(); prompt.Enabled = true end
	end)
end

prompt.Triggered:Connect(function(pl: Player)
	if busy then return end
	local ch = pl.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	local open = (door:GetAttribute("GDTo") or 0) > 0.5
	door:SetAttribute("GDLastBy", pl.UserId)
	move(open and 0 or 1)
end)

place(0)
door:SetAttribute("GDFrom", 0); door:SetAttribute("GDTo", 0); door:SetAttribute("GDT0", 0); door:SetAttribute("GDDur", T.DUR)
door:SetAttribute("GDState", "closed")
setPrompt()

local function reset()   -- new shift / night: snap closed, no sound, no lure
	moveId += 1
	place(0)
	door:SetAttribute("GDFrom", 0); door:SetAttribute("GDTo", 0); door:SetAttribute("GDT0", 0); door:SetAttribute("GDDur", T.DUR)
	door:SetAttribute("GDState", "closed")
	openSnd:Stop(); closeSnd:Stop()
	if light then light.Enabled = false end
	busy = false; setPrompt(); prompt.Enabled = true
end
workspace:GetAttributeChangedSignal("Shift"):Connect(reset)
workspace:GetAttributeChangedSignal("Night"):Connect(reset)

-- test hook (also used by the u134 F2 admin panel): ServerStorage.GarageDoorControl:Fire("open" | "close")
local ctl = SS:FindFirstChild("GarageDoorControl") or Instance.new("BindableEvent")
ctl.Name = "GarageDoorControl"; ctl.Parent = SS
;(ctl :: BindableEvent).Event:Connect(function(cmd)
	if busy then return end
	if cmd == "open" then move(1) elseif cmd == "close" then move(0) end
end)

--[[ ===== StarterPlayer.StarterPlayerScripts.GarageDoorClient (LocalScript) ===== ]]
local RunService = game:GetService("RunService")
local T = require(game:GetService("ReplicatedStorage"):WaitForChild("GarageDoorTrack"))
local door = workspace:WaitForChild("Facility"):WaitForChild("Solids"):WaitForChild("Porch"):WaitForChild("GarageDoor", 60)
if not door then return end
local parts: { BasePart } = {}
local function collect()
	table.clear(parts)
	for _, d in ipairs(door:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("GDPanel") then table.insert(parts, d) end
	end
end
collect()
door.DescendantAdded:Connect(function(d) if d:IsA("BasePart") then task.defer(collect) end end)
local lastU = -1
local function draw(u: number)
	if math.abs(u - lastU) < 1e-4 then return end
	lastU = u
	local cfs = table.create(#parts)
	for i, p in ipairs(parts) do cfs[i] = T.panelCF(p:GetAttribute("GDPanel"), u) * (p:GetAttribute("GDOff") :: CFrame) end
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end
local settleUntil = 0
RunService:BindToRenderStep("GarageDoor", Enum.RenderPriority.First.Value, function()
	local now = workspace:GetServerTimeNow()
	local u, moving = T.openness(door, now)
	if moving or now < settleUntil then
		draw(u)
		if moving then settleUntil = now + 0.5 end
	end
end)
door:GetAttributeChangedSignal("GDT0"):Connect(function() lastU = -1; settleUntil = workspace:GetServerTimeNow() + T.DUR + 1 end)
draw((T.openness(door, workspace:GetServerTimeNow())))

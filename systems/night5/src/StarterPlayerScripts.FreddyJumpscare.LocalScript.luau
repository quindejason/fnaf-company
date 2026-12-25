-- FreddyJumpscare (client), FNAF 1 style: he is suddenly IN your face, filling the screen, thrashing and screaming for a
-- little under a second, then the picture cuts to TV static. The server kills the character at 1.3 s. (FreddyView makes
-- his head thrash and his jaw snap while the server state is "catch"; Audio plays the scream on the same event.)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local jump = RS:WaitForChild("FreddyJumpscare")
-- Night 5: copied from Night 4 unchanged except the lookups below. Which of the existing scares each one uses:
local USES = { Freddy = "Freddy", Foxy = "Foxy", Ballora = "Springtrap", Baby = "Night1" }   -- slow loom, pounce, lunge, Night 1's face-to-face
local WHITE = 0.22                                                                             -- these suits are white, Night 4's are nearly black: the same lamp would burn the face out
local rigs = workspace:WaitForChild("Animatronics")
local function snd(id, vol) local s = Instance.new("Sound"); s.SoundId = "rbxassetid://" .. id; s.Volume = vol; s.Parent = game:GetService("SoundService"); return s end
local scream, lungeScream = snd(602163388, 0.5), snd(100829029229367, 2)                       -- the same two screams as the Audio script

local SCARE_TIME, STATIC_TIME = 0.95, 1.6
local GRAIN = "rbxassetid://129554375612576"

local gui = Instance.new("ScreenGui")
gui.Name = "FreddyJumpscareGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")
local static = Instance.new("Frame")
static.Size = UDim2.fromScale(1, 1)
static.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
static.BorderSizePixel = 0
static.Visible = false
static.Parent = gui
local noise = Instance.new("ImageLabel")
noise.BackgroundTransparency = 1
noise.Image = GRAIN
noise.ScaleType = Enum.ScaleType.Tile
noise.TileSize = UDim2.fromOffset(768, 768)
noise.ResampleMode = Enum.ResamplerMode.Pixelated
noise.Size = UDim2.new(1, 800, 1, 800)
noise.Parent = static

-- a hard light on his face so the scare reads even in a pitch-black room
local lamp = Instance.new("Part")
lamp.Name = "JumpscareLight"
lamp.Size = Vector3.new(0.2, 0.2, 0.2)
lamp.Transparency = 1
lamp.Anchored = true
lamp.CanCollide = false
lamp.CanQuery = false
lamp.Parent = workspace
local light = Instance.new("PointLight")
light.Brightness = 0
light.Range = 22
light.Color = Color3.fromRGB(255, 244, 225)
light.Shadows = false
light.Parent = lamp

-- keep the shot clear: if a wall, a locker side or a door would sit between the lens and his face, move the camera in
-- front of it (toward his face) instead of filming the back of the wall
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local MIN_DIST = 1.7
-- how far from his face the line toward `want` stays clear. Cast BOTH ways: a ray that starts inside a part (his head
-- poking into a swung-open locker door) never reports that part, but the ray coming back from the lens does.
local function clearReach(from: Vector3, want: Vector3): number
	local v = want - from
	local reach = math.huge
	local out = workspace:Raycast(from, v, rayParams)
	if out then reach = (out.Position - from).Magnitude end
	local back = workspace:Raycast(want, -v, rayParams)
	if back then reach = math.min(reach, (back.Position - from).Magnitude) end
	return reach
end
local function clearShot(model: Instance, from: Vector3, want: Vector3): Vector3
	rayParams.FilterDescendantsInstances = { model, player.Character, workspace.CurrentCamera, lamp }
	local v = want - from
	local reach = clearReach(from, want)
	if reach == math.huge then return want end
	local d = math.max(reach - 0.35, MIN_DIST)
	return from + v.Unit * math.min(d, v.Magnitude)
end

-- pick the side to film him from: the side you were on if the shot is clear there (including the side-to-side shake),
-- otherwise the nearest angle around him that is (e.g. torn out of a locker with him standing beside its wall)
local function bestDir(model: Instance, hp: Vector3, dir: Vector3, arc: number?): Vector3
	rayParams.FilterDescendantsInstances = { model, player.Character, workspace.CurrentCamera, lamp }
	local bestD, bestReach = dir, -1
	for _, deg in ipairs({ 0, 20, -20, 40, -40, 65, -65, 90, -90, 125, -125, 180 }) do
		if arc and math.abs(deg) > arc then continue end   -- e.g. never film the back of his head
		local d = CFrame.Angles(0, math.rad(deg), 0):VectorToWorldSpace(dir)
		local right = d:Cross(Vector3.yAxis).Unit
		local reach = math.huge
		for _, side in ipairs({ 0, 0.6, -0.6 }) do
			local want = hp + d * 3.6 + right * side + Vector3.new(0, -0.4, 0)
			reach = math.min(reach, clearReach(hp, want))
		end
		if reach == math.huge then return d end          -- fully clear: take it
		if reach > bestReach then bestD, bestReach = d, reach end
	end
	return bestD
end

local busy = false
jump.OnClientEvent:Connect(function(who)
	if busy then return end
	local cam = workspace.CurrentCamera
	-- whichever animatronic caught you (the brain sends its model name; Freddy if missing)
	local model = rigs:FindFirstChild(type(who) == "string" and who or "Freddy")
	local head = model and model:FindFirstChild("Head")
	if not head then return end
	busy = true
	local variant = USES[model.Name] or "Night1"    -- Night 4: Freddy = Nightmare Fredbear (slow loom), Springtrap = Nightmare Chica (lunge), Foxy (pounce)
	local lunge = variant == "Springtrap" or variant == "Foxy"     -- FNAF 3 style: he LUNGES into the lens instead of starting there
	if variant == "Springtrap" then lungeScream.TimePosition = 0.76; lungeScream:Play() else scream.TimePosition = 0; scream:Play(); task.delay(2.55, function() scream:Stop() end) end
	model:SetAttribute("LocalScare", true)       -- client-only flag, read by SpringtrapStyle (claws thrust at the camera)
	-- the side he attacks from: from his head toward where you were standing
	local flat = (cam.CFrame.Position - head.Position) * Vector3.new(1, 0, 1)
	local dir = flat.Magnitude > 0.1 and flat.Unit or Vector3.new(0, 0, -1)
	do   -- Night 5: from the front for all four, because in the shaft he jumps into the lift the moment he scares you
		-- his face is on his FRONT: film from where he is facing (he faces his victim on a catch), never from behind;
		-- if the front is cluttered, clearShot pulls the lens in toward his face instead of walking round the back
		local pelvis = model:FindFirstChild("Pelvis")
		local f = pelvis and (CFrame.Angles(0, model:GetAttribute("Heading") or 0, 0).LookVector)   -- Night 4 rigs face along their pelvis look vector
		if f and f.Magnitude > 0.1 then dir = f.Unit end
		dir = bestDir(model, head.Position, dir, 40)
	end
	cam.CameraType = Enum.CameraType.Scriptable
	gui.Enabled = true
	static.Visible = false
	-- nothing of yours in the shot: every held-item viewmodel (flashlight, taser, shovel, ...) and the whole HUD go away,
	-- and come back exactly as they were when it ends
	local hiddenParts, hiddenGuis = {}, {}
	local function showTorch(v)
		if v then
			for p in pairs(hiddenParts) do if p.Parent then p.LocalTransparencyModifier = 0 end end
			for g in pairs(hiddenGuis) do if g.Parent then g.Enabled = true end end
			table.clear(hiddenParts); table.clear(hiddenGuis)
			return
		end
		for _, vm in ipairs(cam:GetChildren()) do
			for _, p in ipairs(vm:GetDescendants()) do
				if p:IsA("BasePart") and p.LocalTransparencyModifier < 1 then hiddenParts[p] = true; p.LocalTransparencyModifier = 1 end
			end
		end
		for _, g in ipairs(player.PlayerGui:GetChildren()) do
			if g:IsA("ScreenGui") and g ~= gui and g.Enabled then hiddenGuis[g] = true; g.Enabled = false end
		end
	end
	showTorch(false)
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t > SCARE_TIME + STATIC_TIME then
			conn:Disconnect()
			gui.Enabled = false
			light.Brightness = 0
			light.Color = Color3.fromRGB(255, 244, 225)
			cam.CameraType = Enum.CameraType.Custom
			cam.FieldOfView = 70
			model:SetAttribute("LocalScare", nil)
			showTorch(true)
			busy = false
			return
		end
		for p in pairs(hiddenParts) do p.LocalTransparencyModifier = 1 end
		if t < SCARE_TIME then
			-- face fills the frame; the whole picture jerks side to side like the original
			local hp = head.Position
			local jerk = cam.CFrame.RightVector * (math.sin(t * 52) * 0.55) + Vector3.new(0, math.sin(t * 37) * 0.22, 0)
			if variant == "Foxy" then
				-- Nightmare Foxy: he POUNCES from the dark at floor level: the camera is thrown in from 12 studs, low and rolled,
				-- FOV blown wide, jaws wide open, red-tinged light
				local k = math.clamp(t / 0.22, 0, 1)
				local ek = 1 - (1 - k) ^ 3
				local dist = 12 - 9.4 * ek
				local pos = clearShot(model, hp, hp + dir * dist + Vector3.new(0, -1.6 * (1 - ek) - 0.9, 0))
				local roll = CFrame.Angles(0, 0, math.rad(24 * (1 - ek) + 9 * math.sin(t * 33) * ek))
				cam.CFrame = CFrame.lookAt(pos + jerk * ek * 1.4, hp + Vector3.new(0, -0.2, 0) - jerk * 0.5 * ek) * roll
				cam.FieldOfView = 105 - 30 * ek + 8 * math.sin(t * 40) * ek
				lamp.Position = pos + Vector3.new(0, 1.2, 0)
				light.Color = Color3.fromRGB(255, 170, 140)
				light.Brightness = ((math.random() < 0.2) and 3 or 11) * WHITE
			elseif variant == "Freddy" then
				-- Nightmare Fredbear: no lunge. He is simply THERE, rearing over you out of the black, jaws gaping, slowly closing in
				local k = math.clamp(t / 0.6, 0, 1)
				local ek = k * k * (3 - 2 * k)
				local dist = 7.5 - 3.9 * ek
				local pos = clearShot(model, hp, hp + dir * dist + Vector3.new(0, -1.4 + 0.9 * ek, 0))
				cam.CFrame = CFrame.lookAt(pos + jerk * 0.6 * ek, hp + Vector3.new(0, -0.6, 0) - jerk * 0.3)
				cam.FieldOfView = 58 + 20 * ek
				lamp.Position = pos + Vector3.new(0, 1.8, 0)
				light.Color = Color3.fromRGB(255, 200, 150)
				light.Brightness = (3 + 7 * ek) * WHITE
			elseif lunge then
				-- the lunge: he covers the last few studs in ~0.13 s and overshoots into the lens, then thrashes there;
				-- the FOV punches wide on impact and settles, the frame rolls, and the light stutters like a dying bulb
				local k = math.clamp(t / 0.13, 0, 1)
				local over = 1 + 2.2 * (k - 1) ^ 3 + 1.2 * (k - 1) ^ 2                       -- ease-out-back: overshoot then settle
				local dist = 3.4 - 1.1 * over        -- starts right in your face (no pull-back that read as a delay), slams in
				local pos = clearShot(model, hp, hp + dir * dist + Vector3.new(0, -0.55, 0))
				local roll = CFrame.Angles(0, 0, math.rad(7 * math.sin(t * 29) * k))
				cam.CFrame = CFrame.lookAt(pos + jerk * k, hp + Vector3.new(0, -0.45, 0) - jerk * 0.5 * k) * roll
				cam.FieldOfView = 70 + 22 * math.exp(-((t - 0.13) / 0.12) ^ 2) + 6 * k
				lamp.Position = pos + Vector3.new(0, 1.3, 0)
				light.Brightness = ((math.random() < 0.15) and 2 or 10) * WHITE
			else
				local pos = clearShot(model, hp, hp + dir * 3.6 + Vector3.new(0, -0.4, 0))   -- closer: Freddy is 60% size in the new map
				cam.CFrame = CFrame.lookAt(pos + jerk, hp + Vector3.new(0, -0.3, 0) - jerk * 0.5)
				cam.FieldOfView = 78
				lamp.Position = pos + Vector3.new(0, 1.5, 0)
				light.Brightness = 9 * WHITE
			end
		else
			static.Visible = true
			light.Brightness = 0
			static.BackgroundColor3 = Color3.fromRGB(60, 60, 60):Lerp(Color3.fromRGB(110, 110, 110), math.random())
			noise.Position = UDim2.fromOffset(-math.random(0, 700), -math.random(0, 700))
		end
	end)
end)

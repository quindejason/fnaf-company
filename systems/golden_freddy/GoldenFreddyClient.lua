--!nonstrict
-- GoldenFreddyClient (client, nights; u90). Everything the Golden Freddy revive looks and sounds like on this screen:
--   1. every Golden Freddy in the world: procedural animation (GoldenFreddyAnimator), quiet 3D footsteps, servo
--      whirrs, a faint hum, stun sparks, glowing eyes once he has powered on, no name tag over him
--   2. the death-screen offer: REVIVE AS GOLDEN FREDDY (149 R$), under the SECOND SHIFT card, on every death in a live
--      night (u92: greyed out when nobody is left to hunt), plus the u92 "Become animatronic" button while alive
--   3. playing him: first person from inside his head (his own head hidden, arms/body visible when you look down),
--      footstep bob, heavier sprint shake, capped body turning, stamina HUD, [E] GRAB, [F] FINISH, survivor HUD hidden
--   4. being caught: no movement, a "you've been caught" card, the jumpscare from his face, then the normal spectate
-- The server (GoldenFreddyService) decides everything; this script only asks through GoldenFreddyRemote.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local MPS = game:GetService("MarketplaceService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local PPS = game:GetService("ProximityPromptService")

local C = require(RS:WaitForChild("GoldenFreddyConfig"))
local Animator = require(RS:WaitForChild("GoldenFreddyAnimator"))
local remote = RS:WaitForChild(C.REMOTE) :: RemoteEvent
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local GOLD = Color3.fromRGB(255, 196, 64)
local GOLD_DIM = Color3.fromRGB(150, 108, 30)
local INK = Color3.fromRGB(10, 8, 6)
local BONE = Color3.fromRGB(232, 220, 196)

local function now() return workspace:GetServerTimeNow() end
local function sound(parent: Instance, key: string, looped: boolean?): Sound
	local d = C.SOUNDS[key]
	local s = Instance.new("Sound")
	s.Name = "GF_" .. key
	s.SoundId = d.id
	s.Volume = d.volume
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = d.min
	s.RollOffMaxDistance = d.max
	s.Looped = looped == true
	s.Parent = parent
	return s
end

--------------------------------------------------------------------------------------------------- 1. every GF
local rigs = {}

local function hideTags(char: Model)
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BillboardGui") then d.Enabled = false end
	end
end

local function setEyes(char: Model, on: boolean)
	for _, n in ipairs({ "EyeGlowL", "EyeGlowR" }) do
		local e = char:FindFirstChild(n) :: BasePart?
		if e then
			if on then
				e.Transparency = 0
				if not e:FindFirstChild("Glow") then
					local l = Instance.new("PointLight"); l.Name = "Glow"; l.Range = 3; l.Brightness = 0.6
					l.Color = Color3.fromRGB(255, 236, 190); l.Shadows = false; l.Parent = e
				end
			else
				e.Transparency = 1
				local l = e:FindFirstChild("Glow"); if l then l:Destroy() end
			end
		end
	end
end

local function addRig(char: Model)
	if rigs[char] then return end
	local hrp = char:WaitForChild("HumanoidRootPart", 10)
	local head = char:WaitForChild("Head", 10)
	if not (hrp and head) or not char.Parent then return end
	local r = {
		anim = Animator.new(char), char = char,
		step = sound(hrp, "step"), servo = sound(head, "servo"), buzz = sound(hrp, "buzz", true),
		stunS = sound(hrp, "stun", true), grabS = sound(hrp, "grab"), scareS = sound(head, "jumpscare"),
		sparks = nil, lastPhase = 0, lastState = nil, lastServo = 0, eyesOn = false, lastLook = 0,
	}
	r.buzz:Play()
	local torso = char:FindFirstChild("UpperTorso")
	if torso then
		local a = Instance.new("Attachment"); a.Name = "GF_SparkAt"; a.Parent = torso
		local p = Instance.new("ParticleEmitter")
		p.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		p.Color = ColorSequence.new(Color3.fromRGB(160, 220, 255))
		p.LightEmission = 1; p.Size = NumberSequence.new(0.25, 0); p.Lifetime = NumberRange.new(0.15, 0.35)
		p.Speed = NumberRange.new(6, 12); p.SpreadAngle = Vector2.new(180, 180); p.Rate = 0; p.Enabled = true
		p.Parent = a
		r.sparks = p
	end
	hideTags(char)
	char.DescendantAdded:Connect(function(d) if d:IsA("BillboardGui") then d.Enabled = false end end)
	rigs[char] = r
end
local function removeRig(char: Model)
	local r = rigs[char]
	if not r then return end
	rigs[char] = nil
	r.anim:destroy()
end
CollectionService:GetInstanceAddedSignal("GoldenFreddyChar"):Connect(function(c) task.spawn(addRig, c) end)
CollectionService:GetInstanceRemovedSignal("GoldenFreddyChar"):Connect(removeRig)
for _, c in ipairs(CollectionService:GetTagged("GoldenFreddyChar")) do task.spawn(addRig, c) end

-- per-frame sounds / effects for every GF (cheap: at most a few of them)
RunService.Heartbeat:Connect(function()
	for char, r in pairs(rigs) do
		if not char.Parent then removeRig(char) continue end
		local state = char:GetAttribute("GF_State")
		local stunned = ((char:GetAttribute("StunnedUntil") :: number?) or 0) > now()
		-- footsteps: a soft metal clunk each time a foot lands (the gait phase crosses 0 or pi)
		local ph = r.anim.phase or 0
		local moving = (r.anim.speedS or 0) > 1.5
		if moving and state ~= "stun" then
			local crossed = (r.lastPhase < math.pi and ph >= math.pi) or (ph < r.lastPhase)
			if crossed then
				local sprint = char:GetAttribute("GF_Sprint") == true
				r.step.Volume = C.SOUNDS.step.volume * (sprint and 1.9 or 1) * (0.85 + math.random() * 0.3)
				r.step.PlaybackSpeed = 0.8 + math.random() * 0.12
				r.step.TimePosition = 0
				r.step:Play()
			end
		end
		r.lastPhase = ph
		-- servo whirr on a head turn or a glance (never constant)
		local turning = math.abs(r.anim.yawLag or 0) > 0.12 or math.abs((r.anim.lookYaw or 0) - (r.lastLook or 0)) > 1.2
		r.lastLook = r.anim.lookYaw
		if turning and os.clock() - r.lastServo > 1.1 then
			r.lastServo = os.clock()
			r.servo.PlaybackSpeed = 0.9 + math.random() * 0.25
			r.servo:Play()
		end
		-- stun: sparks + buzz
		if r.sparks then r.sparks.Rate = stunned and 40 or 0 end
		if stunned and not r.stunS.IsPlaying then r.stunS:Play() elseif not stunned and r.stunS.IsPlaying then r.stunS:Stop() end
		-- one-shot state sounds
		if state ~= r.lastState then
			if state == "grab" then task.delay(0.45, function() if char.Parent then r.grabS:Play() end end)
			elseif state == "finish" then
				local victimId = char:GetAttribute("GF_Carrying")
				if victimId ~= player.UserId then task.delay(0.4, function() if char.Parent then r.scareS:Play() end end) end
			end
			r.lastState = state
		end
		-- eyes light up at the end of the power-on
		local on = state ~= "activate" or (now() - ((char:GetAttribute("GF_StateT") :: number?) or 0)) > 2.2
		if on ~= r.eyesOn then r.eyesOn = on; setEyes(char, on) end
	end
end)

--------------------------------------------------------------------------------------------------- shared UI bits
local gui = Instance.new("ScreenGui")
gui.Name = "GoldenFreddyHUD"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 60
gui.Parent = player:WaitForChild("PlayerGui")
local function corner(o: GuiObject, r: number) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = o end
local function stroke(o: GuiObject, col: Color3, t: number) local s = Instance.new("UIStroke"); s.Color = col; s.Thickness = t; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = o; return s end
local function label(parent: Instance, text: string, size: number, col: Color3, font: Enum.Font?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1; l.Text = text; l.TextSize = size; l.TextColor3 = col; l.Font = font or Enum.Font.SpecialElite
	l.TextWrapped = true; l.Parent = parent
	return l
end

--------------------------------------------------------------------------------------------------- 2. the offer
local price = C.PRICE_FALLBACK
task.spawn(function()
	local ok, info = pcall(MPS.GetProductInfo, MPS, C.PRODUCT_ID, Enum.InfoType.Product)
	if ok and info and info.PriceInRobux then price = info.PriceInRobux end
end)
local offer = Instance.new("Frame")
offer.Name = "GoldenFreddyOffer"; offer.AnchorPoint = Vector2.new(0.5, 0)
offer.Position = UDim2.new(0.5, 0, 0, 252); offer.Size = UDim2.fromOffset(330, 132)
offer.BackgroundColor3 = INK; offer.BackgroundTransparency = 0.05; offer.Visible = false; offer.Parent = gui
corner(offer, 12)
local offerStroke = stroke(offer, GOLD, 2)
local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new(Color3.fromRGB(46, 34, 10), Color3.fromRGB(8, 6, 4)); grad.Rotation = 90; grad.Parent = offer
local portrait = Instance.new("ImageLabel")
portrait.Name = "Portrait"; portrait.BackgroundTransparency = 1; portrait.Size = UDim2.fromOffset(104, 120)
portrait.Position = UDim2.fromOffset(6, 6); portrait.ScaleType = Enum.ScaleType.Crop
portrait.Image = C.PORTRAIT or ""; portrait.Parent = offer
corner(portrait, 8)
local oTitle = label(offer, "REVIVE AS GOLDEN FREDDY", 19, GOLD)
oTitle.Position = UDim2.fromOffset(116, 8); oTitle.Size = UDim2.fromOffset(206, 42); oTitle.TextXAlignment = Enum.TextXAlignment.Left
local oDesc = label(offer, "Return as an animatronic. Hunt the survivors.", 14, BONE)
oDesc.Position = UDim2.fromOffset(116, 50); oDesc.Size = UDim2.fromOffset(206, 34); oDesc.TextXAlignment = Enum.TextXAlignment.Left
local oBuy = Instance.new("TextButton")
oBuy.Name = "Buy"; oBuy.Position = UDim2.fromOffset(116, 88); oBuy.Size = UDim2.fromOffset(204, 34)
oBuy.BackgroundColor3 = GOLD; oBuy.TextColor3 = INK; oBuy.Font = Enum.Font.GothamBlack; oBuy.TextSize = 16
oBuy.Text = "R$" .. price; oBuy.AutoButtonColor = true; oBuy.Parent = offer
corner(oBuy, 8)
local oClose = Instance.new("TextButton")
oClose.Text = "X"; oClose.TextSize = 16; oClose.Font = Enum.Font.GothamBold; oClose.TextColor3 = BONE; oClose.BackgroundTransparency = 1
oClose.Size = UDim2.fromOffset(24, 24); oClose.Position = UDim2.new(1, -26, 0, 2); oClose.ZIndex = 3; oClose.Parent = offer
local offerDismissed = false
oClose.Activated:Connect(function() offerDismissed = true end)
local huntReady = false   -- u92: someone is left to hunt (set by the offer loop); the buttons only prompt then
oBuy.Activated:Connect(function() if huntReady then MPS:PromptProductPurchase(player, C.PRODUCT_ID) end end)
-- small pill to bring the offer back after closing it
local offerPill = Instance.new("TextButton")
offerPill.Name = "GoldenFreddyPill"; offerPill.AnchorPoint = Vector2.new(0.5, 0); offerPill.Position = UDim2.new(0.5, 0, 0, 252)
offerPill.Size = UDim2.fromOffset(240, 30); offerPill.BackgroundColor3 = INK; offerPill.TextColor3 = GOLD
offerPill.Font = Enum.Font.SpecialElite; offerPill.TextSize = 14; offerPill.Visible = false; offerPill.Parent = gui
corner(offerPill, 8); stroke(offerPill, GOLD, 1.5)
offerPill.Activated:Connect(function() offerDismissed = false end)
player:GetAttributeChangedSignal("Spectating"):Connect(function() if not player:GetAttribute("Spectating") then offerDismissed = false end end)

local function survivorsLeft(): boolean
	-- u92: the server counts the survivors (workspace GF_Survivors); a far-away teammate may not be streamed in here
	local n = workspace:GetAttribute("GF_Survivors")
	if type(n) == "number" then
		local myHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local meCounted = not player:GetAttribute("Spectating") and not player:GetAttribute("GoldenFreddy")
			and not player:GetAttribute("DevInvisible") and myHum ~= nil and myHum.Health > 0
		return n - (meCounted and 1 or 0) > 0
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and not p:GetAttribute("Spectating") and not p:GetAttribute("GoldenFreddy") and not p:GetAttribute("DevInvisible") then
			local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 then return true end
		end
	end
	return false
end

-- u92 (10 Dec 2026, reesesbowls): "Become animatronic" - the same 149 R$ product, any time while alive in a night.
-- Right edge, just above the fake-jumpscare button. In first person the mouse is locked: hold ALT to click (as the HUD).
local anyBtn = Instance.new("TextButton")
anyBtn.Name = "BecomeGoldenFreddy"; anyBtn.AnchorPoint = Vector2.new(1, 0.5)
do
	local pc = RS:FindFirstChild("PrankConfig")
	local okP, P = pcall(function() return pc and require(pc) end)
	local y = (okP and type(P) == "table" and P.BUTTON_Y) or 0
	anyBtn.Position = UDim2.new(1, -10, 0.5, y - 54)
end
anyBtn.Size = UDim2.fromOffset(180, 46); anyBtn.AutoButtonColor = false; anyBtn.Text = ""
anyBtn.BackgroundColor3 = INK; anyBtn.BackgroundTransparency = 0.12; anyBtn.Visible = false; anyBtn.Parent = gui
corner(anyBtn, 8)
local anyStroke = stroke(anyBtn, GOLD, 2)
local anyTitle = label(anyBtn, "Become animatronic", 14, GOLD, Enum.Font.GothamBlack)   -- label named by reesesbowls
anyTitle.Position = UDim2.fromOffset(10, 5); anyTitle.Size = UDim2.new(1, -16, 0, 16); anyTitle.TextXAlignment = Enum.TextXAlignment.Left
anyTitle.TextWrapped = false
local anySub = label(anyBtn, "", 13, BONE, Enum.Font.GothamBold)
anySub.Position = UDim2.fromOffset(10, 23); anySub.Size = UDim2.new(1, -16, 0, 16); anySub.TextXAlignment = Enum.TextXAlignment.Left
anySub.TextWrapped = false
local anyHover = false
anyBtn.MouseEnter:Connect(function() anyHover = true end)
anyBtn.MouseLeave:Connect(function() anyHover = false end)
local anyReady = false
anyBtn.Activated:Connect(function() if anyReady then MPS:PromptProductPurchase(player, C.PRODUCT_ID) end end)

-- u92: while the death card is up, free the mouse so it can be clicked (NightShop only does this for its own card,
-- which is gone after a Second Shift has been used this night)
RunService:BindToRenderStep("GFOfferCursor", Enum.RenderPriority.Last.Value + 51, function()
	if (offer.Visible or offerPill.Visible) and player:GetAttribute("Spectating") == true
		and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		UIS.MouseIconEnabled = true
	end
end)

--------------------------------------------------------------------------------------------------- 3. playing him
local hud = Instance.new("Frame")
hud.Name = "GFPlayHUD"; hud.BackgroundTransparency = 1; hud.Size = UDim2.fromScale(1, 1); hud.Visible = false; hud.Parent = gui
local barBack = Instance.new("Frame")
barBack.AnchorPoint = Vector2.new(0.5, 1); barBack.Position = UDim2.new(0.5, 0, 1, -38); barBack.Size = UDim2.fromOffset(260, 8)
barBack.BackgroundColor3 = Color3.fromRGB(30, 24, 12); barBack.BackgroundTransparency = 0.25; barBack.Parent = hud
corner(barBack, 4)
local barFill = Instance.new("Frame")
barFill.Size = UDim2.fromScale(1, 1); barFill.BackgroundColor3 = GOLD; barFill.Parent = barBack
corner(barFill, 4)
local barText = label(hud, "", 13, GOLD_DIM, Enum.Font.GothamBold)
barText.AnchorPoint = Vector2.new(0.5, 1); barText.Position = UDim2.new(0.5, 0, 1, -50); barText.Size = UDim2.fromOffset(300, 16)
local prompt = label(hud, "", 20, GOLD, Enum.Font.GothamBlack)
prompt.AnchorPoint = Vector2.new(0.5, 0.5); prompt.Position = UDim2.new(0.5, 0, 0.62, 0); prompt.Size = UDim2.fromOffset(420, 28)
local promptStroke = Instance.new("UIStroke"); promptStroke.Color = INK; promptStroke.Thickness = 2; promptStroke.Parent = prompt
local status = label(hud, "", 15, BONE, Enum.Font.GothamBold)
status.AnchorPoint = Vector2.new(0.5, 0); status.Position = UDim2.new(0.5, 0, 0, 70); status.Size = UDim2.fromOffset(500, 20)
local keys = label(hud, "WASD walk   SHIFT sprint (short)   E / click grab   F finish", 12, Color3.fromRGB(170, 150, 110), Enum.Font.Gotham)
keys.AnchorPoint = Vector2.new(0.5, 1); keys.Position = UDim2.new(0.5, 0, 1, -14); keys.Size = UDim2.fromOffset(520, 16)
local tint = Instance.new("Frame")
tint.Size = UDim2.fromScale(1, 1); tint.BackgroundColor3 = Color3.fromRGB(255, 190, 60); tint.BackgroundTransparency = 1
tint.ZIndex = 0; tint.Parent = hud
local flash = Instance.new("Frame")
flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = Color3.new(0, 0, 0); flash.BackgroundTransparency = 1
flash.ZIndex = 20; flash.Parent = gui
local bigTitle = label(gui, "", 44, GOLD, Enum.Font.SpecialElite)
bigTitle.AnchorPoint = Vector2.new(0.5, 0.5); bigTitle.Position = UDim2.fromScale(0.5, 0.42); bigTitle.Size = UDim2.fromOffset(800, 60)
bigTitle.ZIndex = 21; bigTitle.TextTransparency = 1
local bigSub = label(gui, "", 18, BONE, Enum.Font.SpecialElite)
bigSub.AnchorPoint = Vector2.new(0.5, 0.5); bigSub.Position = UDim2.fromScale(0.5, 0.5); bigSub.Size = UDim2.fromOffset(700, 26)
bigSub.ZIndex = 21; bigSub.TextTransparency = 1

-- touch buttons
local touchBtns = {}
local function touchButton(text: string, pos: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Text = text; b.Font = Enum.Font.GothamBlack; b.TextSize = 13; b.TextColor3 = INK; b.BackgroundColor3 = GOLD
	b.Size = UDim2.fromOffset(78, 78); b.AnchorPoint = Vector2.new(1, 1); b.Position = pos; b.Visible = false; b.Parent = hud
	corner(b, 39)
	table.insert(touchBtns, b)
	return b
end
local tSprint = touchButton("SPRINT", UDim2.new(1, -130, 1, -40))
local tGrab = touchButton("GRAB", UDim2.new(1, -40, 1, -130))
local tFinish = touchButton("FINISH", UDim2.new(1, -130, 1, -130))

-- hiding the survivor HUD while he is played (put back exactly as it was afterwards)
local KEEP = { GoldenFreddyHUD = true, Chat = true, BubbleChat = true, ScrapToast = true, NightEvents = true, OldCamera = true }
local hiddenGuis = {}
local function survivorHud(show: boolean)
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if not pg then return end
	if show then
		for g, was in pairs(hiddenGuis) do if g.Parent then g.Enabled = was end end
		table.clear(hiddenGuis)
	else
		for _, g in ipairs(pg:GetChildren()) do
			-- also catches survivor GUIs that their own scripts create or switch back on after he spawned
			if g:IsA("ScreenGui") and not KEEP[g.Name] and not g.Name:find("Toast") then
				if hiddenGuis[g] == nil then hiddenGuis[g] = g.Enabled end
				if g.Enabled then g.Enabled = false end
			end
		end
	end
end

local controls
local function getControls()
	if controls then return controls end
	local ok, pm = pcall(function() return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")) end)
	if ok and pm then controls = pm:GetControls() end
	return controls
end

local sprintHeld, touchSprintOn = false, false
local bobT, bobAmt, shake = 0, 0, 0
local lastLookSend, lastLookSent = 0, Vector2.zero
local wasGF = false
local lastHudSweep = 0
local fovBase = 70
local grabTarget: Player? = nil

local function isMeGF(): boolean
	local ch = player.Character
	return player:GetAttribute("GoldenFreddy") == true and ch ~= nil and ch:GetAttribute("GFCharacter") == true
end

local function sendSprint(on: boolean)
	remote:FireServer("sprint", on)
end
UIS.InputBegan:Connect(function(input, processed)
	if not isMeGF() then return end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonL3 then
		sprintHeld = true; sendSprint(true)
	end
	if processed then return end
	if input.KeyCode == Enum.KeyCode.E or input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
		if grabTarget then remote:FireServer("grab", grabTarget) end
	elseif input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonY then
		remote:FireServer("finish")
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonL3 then
		sprintHeld = false
		if isMeGF() then sendSprint(touchSprintOn) end
	end
end)
tSprint.Activated:Connect(function() touchSprintOn = not touchSprintOn; sendSprint(touchSprintOn or sprintHeld) end)
tGrab.Activated:Connect(function() if grabTarget then remote:FireServer("grab", grabTarget) end end)
tFinish.Activated:Connect(function() remote:FireServer("finish") end)

-- the nearest survivor he could grab right now (the server checks again)
local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude
sightParams.RespectCanCollide = true
local function findTarget(char: Model): Player?
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then return nil end
	local look = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
	if look.Magnitude < 0.1 then return nil end
	look = look.Unit
	local best, bestD = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and not p:GetAttribute("Spectating") and not p:GetAttribute("GoldenFreddy") and not p:GetAttribute("Hiding")
			and not p:GetAttribute("GF_Captive") and not p:GetAttribute("DevInvisible") then
			local ch = p.Character
			local h = ch and ch:FindFirstChildOfClass("Humanoid")
			local r = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
			if h and r and h.Health > 0 then
				local d = r.Position - hrp.Position
				local f = Vector3.new(d.X, 0, d.Z)
				if f.Magnitude <= C.GRAB_RANGE and math.abs(d.Y) < 6 and (f.Magnitude < 2 or f.Unit:Dot(look) >= C.GRAB_CONE) then
					sightParams.FilterDescendantsInstances = { char, ch }
					local eye = hrp.Position + Vector3.new(0, 2, 0)
					if not workspace:Raycast(eye, r.Position - eye, sightParams) and f.Magnitude < bestD then
						best, bestD = p, f.Magnitude
					end
				end
			end
		end
	end
	return best
end

local function yawOf(cf: CFrame): number
	local l = cf.LookVector
	return math.atan2(-l.X, -l.Z)
end

local function enterGF(char: Model)
	survivorHud(false)
	hud.Visible = true
	PPS.Enabled = false
	local touch = UIS.TouchEnabled and not UIS.KeyboardEnabled
	for _, b in ipairs(touchBtns) do b.Visible = touch end
	keys.Visible = not touch
	fovBase = camera.FieldOfView
	-- transformation: black, the title burns in, then his eyes open from inside the head
	flash.BackgroundTransparency = 0
	bigTitle.Text = "GOLDEN FREDDY"; bigSub.Text = "You came back wrong. Hunt the survivors."
	bigTitle.TextTransparency = 1; bigSub.TextTransparency = 1
	TweenService:Create(bigTitle, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
	TweenService:Create(bigSub, TweenInfo.new(0.8), { TextTransparency = 0 }):Play()
	task.delay(1.2, function()
		TweenService:Create(flash, TweenInfo.new(1.4, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(bigTitle, TweenInfo.new(1.4), { TextTransparency = 1 }):Play()
		TweenService:Create(bigSub, TweenInfo.new(1.4), { TextTransparency = 1 }):Play()
	end)
	local s = sound(camera, "activate"); s.Volume = 0.6; s:Play()
	game:GetService("Debris"):AddItem(s, 4)
end

local function leaveGF()
	hud.Visible = false
	survivorHud(true)
	PPS.Enabled = not player:GetAttribute("Spectating")
	camera.FieldOfView = fovBase
	sprintHeld, touchSprintOn = false, false
	flash.BackgroundTransparency = 1
end

-- parts of his own body hidden on his own screen (camera sits just in front of the eyes)
local HIDE_OWN = { Head = true, Jaw = true, EyeGlowL = true, EyeGlowR = true }

RunService:BindToRenderStep("GoldenFreddyCamera", Enum.RenderPriority.Camera.Value + 2, function(dt)
	dt = math.min(dt, 0.1)
	local me = isMeGF()
	if me and not wasGF then enterGF(player.Character :: Model) elseif not me and wasGF then leaveGF() end
	wasGF = me
	if not me then return end
	local char = player.Character :: Model
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local head = char:FindFirstChild("Head") :: BasePart?
	local camAtt = head and head:FindFirstChild("FirstPersonCamera") :: Attachment?
	if not (hrp and head and camAtt) then return end
	local state = char:GetAttribute("GF_State") or "idle"
	local st0 = (char:GetAttribute("GF_StateT") :: number?) or now()
	local t = now() - st0
	local stunned = ((char:GetAttribute("StunnedUntil") :: number?) or 0) > now()
	PPS.Enabled = false
	if os.clock() - lastHudSweep > 0.5 then lastHudSweep = os.clock(); survivorHud(false) end

	-- visibility: own head hidden, the rest of the body visible (Roblox hides the whole body in first person)
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") then d.LocalTransparencyModifier = HIDE_OWN[d.Name] and 1 or 0 end
	end

	-- body turns toward where the camera looks, at the server's capped rate (AlignOrientation)
	local camYaw = yawOf(camera.CFrame)
	local align = hrp:FindFirstChild("GF_Turn") :: AlignOrientation?
	if align then align.CFrame = CFrame.Angles(0, camYaw, 0) end
	-- head follows the camera relative to the body (for his own animator, and sent to everyone else ~6x a second)
	local bodyYaw = yawOf(hrp.CFrame)
	local rel = math.deg((camYaw - bodyYaw + math.pi) % (2 * math.pi) - math.pi)
	local pitch = math.deg(math.asin(math.clamp(camera.CFrame.LookVector.Y, -1, 1)))
	local look = Vector2.new(math.clamp(rel, -70, 70), math.clamp(pitch * 0.6, -45, 35))
	local rig = rigs[char]
	if rig then rig.anim.lookOverride = look end
	if os.clock() - lastLookSend > 0.16 and (look - lastLookSent).Magnitude > 2 then
		lastLookSend = os.clock(); lastLookSent = look
		remote:FireServer("look", look)
	end

	-- camera: at the eyes, never inside the head; bob with his heavy steps, more when sprinting, shake when stunned
	local v = hrp.AssemblyLinearVelocity
	local speed = Vector3.new(v.X, 0, v.Z).Magnitude
	local sprint = char:GetAttribute("GF_Sprint") == true
	bobAmt += ((math.clamp(speed / 8, 0, 1) * (sprint and 1.8 or 1)) - bobAmt) * math.min(1, dt * 6)
	bobT += dt * (sprint and 9.5 or 5.2) * math.clamp(speed / 6, 0.3, 1.4)
	local bobY = -math.abs(math.sin(bobT)) * 0.16 * bobAmt
	local bobX = math.sin(bobT * 0.5) * 0.07 * bobAmt
	local roll = math.sin(bobT * 0.5) * math.rad(0.8) * bobAmt
	shake = math.max(shake - dt * 2, stunned and 0.6 or 0)
	local sh = shake > 0 and CFrame.Angles((math.random() - 0.5) * 0.05 * shake, (math.random() - 0.5) * 0.05 * shake, 0) or CFrame.identity
	local rot = camera.CFrame.Rotation
	local pos = camAtt.WorldPosition
	if state == "activate" then
		-- powering on: the view is his head's own, slumped and slowly rising
		rot = (head.CFrame * camAtt.CFrame).Rotation
	elseif state == "finish" then
		-- jumpscare from his side: push in on the victim with a hard shake
		local k = math.clamp((t - 0.4) / 0.15, 0, 1) * (1 - math.clamp((t - 0.9) / 0.3, 0, 1))
		sh = sh * CFrame.Angles((math.random() - 0.5) * 0.06 * k, (math.random() - 0.5) * 0.06 * k, 0)
		pos += camera.CFrame.LookVector * 0.6 * k
	end
	camera.CFrame = CFrame.new(pos) * rot * CFrame.new(bobX, bobY, 0) * CFrame.Angles(0, 0, roll) * sh
	local wantFov = fovBase + (sprint and 6 or 0) + (state == "finish" and -8 or 0)
	camera.FieldOfView += (wantFov - camera.FieldOfView) * math.min(1, dt * 5)

	-- HUD
	local stamina = (char:GetAttribute("GF_Stamina") :: number?) or C.STAMINA_MAX
	local frac = stamina / C.STAMINA_MAX
	barFill.Size = UDim2.fromScale(frac, 1)
	barFill.BackgroundColor3 = frac < C.SPRINT_MIN_START / C.STAMINA_MAX and Color3.fromRGB(170, 60, 30) or GOLD
	local carrying = char:GetAttribute("GF_Carrying")
	if carrying then barText.Text = "CARRYING: NO SPRINT"
	elseif sprint then barText.Text = "SPRINTING"
	elseif stamina < C.SPRINT_MIN_START then barText.Text = "WINDED"
	else barText.Text = "SPRINT READY [SHIFT]" end
	tint.BackgroundTransparency = stunned and 0.82 or 1
	tint.BackgroundColor3 = stunned and Color3.fromRGB(120, 200, 255) or GOLD
	grabTarget = nil
	if stunned then
		status.Text = "STUNNED"; status.TextColor3 = Color3.fromRGB(140, 210, 255)
		prompt.Text = ""
	elseif state == "activate" then
		status.Text = "POWERING ON..."; status.TextColor3 = GOLD_DIM; prompt.Text = ""
	elseif carrying then
		local vp = Players:GetPlayerByUserId(carrying)
		status.Text = vp and ("HOLDING " .. string.upper(vp.DisplayName)) or ""; status.TextColor3 = GOLD
		prompt.Text = state == "idle" and "[F]  FINISH" or ""
	else
		status.Text = ""
		if state == "idle" then grabTarget = findTarget(char) end
		prompt.Text = grabTarget and ("[E]  GRAB  " .. string.upper(grabTarget.DisplayName)) or ""
	end
	if UIS.TouchEnabled and not UIS.KeyboardEnabled then
		tGrab.Visible = grabTarget ~= nil
		tFinish.Visible = carrying ~= nil and state == "idle"
		tSprint.BackgroundColor3 = touchSprintOn and Color3.fromRGB(255, 230, 150) or GOLD
	end
end)

-- survivor viewmodels (shovel, taser, torch, held item, scrap...) hang off the camera: hidden while he is played
local vmHidden = {}
RunService:BindToRenderStep("GoldenFreddyHideViewmodels", Enum.RenderPriority.Last.Value, function()
	if wasGF then
		for _, m in ipairs(camera:GetChildren()) do
			if m.Name:find("Viewmodel") then
				for _, d in ipairs(m:GetDescendants()) do
					if d:IsA("BasePart") then d.LocalTransparencyModifier = 1; vmHidden[d] = true end
				end
			end
		end
	elseif next(vmHidden) then
		for d in pairs(vmHidden) do if d.Parent then d.LocalTransparencyModifier = 0 end end
		table.clear(vmHidden)
	end
end)

--------------------------------------------------------------------------------------------------- 4. caught
local caughtCard = Instance.new("Frame")
caughtCard.AnchorPoint = Vector2.new(0.5, 0); caughtCard.Position = UDim2.new(0.5, 0, 0, 70)
caughtCard.Size = UDim2.fromOffset(420, 70); caughtCard.BackgroundColor3 = INK; caughtCard.BackgroundTransparency = 0.15
caughtCard.Visible = false; caughtCard.Parent = gui
corner(caughtCard, 10); stroke(caughtCard, GOLD, 2)
local cTitle = label(caughtCard, "GOLDEN FREDDY HAS YOU", 22, GOLD)
cTitle.Size = UDim2.new(1, 0, 0, 34); cTitle.Position = UDim2.fromOffset(0, 4)
local cSub = label(caughtCard, "You can't get away. Your crew can taser him to make him drop you.", 13, BONE, Enum.Font.Gotham)
cSub.Size = UDim2.new(1, -20, 0, 28); cSub.Position = UDim2.fromOffset(10, 38)
local static = Instance.new("Frame")
static.Size = UDim2.fromScale(1, 1); static.BackgroundColor3 = Color3.fromRGB(20, 20, 20); static.BackgroundTransparency = 1
static.ZIndex = 30; static.Parent = gui
local staticNoise = Instance.new("ImageLabel")
staticNoise.Size = UDim2.fromScale(1, 1); staticNoise.BackgroundTransparency = 1; staticNoise.ImageTransparency = 1
staticNoise.Image = "rbxassetid://129554375612576"; staticNoise.ScaleType = Enum.ScaleType.Tile; staticNoise.TileSize = UDim2.fromOffset(256, 256)
staticNoise.ZIndex = 31; staticNoise.Parent = gui

local wasCaught = false
local scareActive = false
local function captorChar(): Model?
	local id = player:GetAttribute("GF_Captive")
	local p = id and Players:GetPlayerByUserId(id)
	local ch = p and p.Character
	if ch and ch:GetAttribute("GFCharacter") then return ch end
	return nil
end
RunService:BindToRenderStep("GoldenFreddyCaptive", Enum.RenderPriority.Camera.Value + 3, function()
	local caught = player:GetAttribute("GF_Captive") ~= nil
	if caught ~= wasCaught then
		wasCaught = caught
		local ctl = getControls()
		if ctl then if caught then ctl:Disable() else ctl:Enable() end end
		caughtCard.Visible = caught
		if not caught and scareActive then
			-- the jumpscare ends in static, then Spectate takes over (or, if he was tasered mid-scare, you're free)
			scareActive = false
			camera.CameraType = Enum.CameraType.Custom
		end
	end
	if not caught then return end
	local gfc = captorChar()
	if not gfc then return end
	local head = gfc:FindFirstChild("Head") :: BasePart?
	local state = gfc:GetAttribute("GF_State")
	local t = now() - ((gfc:GetAttribute("GF_StateT") :: number?) or now())
	if state == "finish" and head then
		if not scareActive then
			scareActive = true
			caughtCard.Visible = false
			local s = sound(camera, "jumpscare"); s.Volume = 0.9; s.RollOffMode = Enum.RollOffMode.Linear
			task.delay(0.38, function() s:Play() end)
			game:GetService("Debris"):AddItem(s, 6)
			task.delay(C.FINISH_KILL_AT + 0.05, function()
				-- cut to static on the kill, like the AI jumpscare
				static.BackgroundTransparency = 0; staticNoise.ImageTransparency = 0.1
				task.delay(0.9, function()
					TweenService:Create(static, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
					TweenService:Create(staticNoise, TweenInfo.new(0.6), { ImageTransparency = 1 }):Play()
				end)
			end)
		end
		camera.CameraType = Enum.CameraType.Scriptable
		-- his face fills the screen: a slow drift in during the wind-up, then the lunge
		local face = head.CFrame * CFrame.new(0, -0.2, -1.6 + math.clamp((t - 0.42) / 0.12, 0, 1) * 0.8)
		local shakeK = t > 0.42 and 0.05 or 0.01
		camera.CFrame = CFrame.lookAt(face.Position, head.Position + Vector3.new(0, -0.3, 0))
			* CFrame.Angles((math.random() - 0.5) * shakeK, (math.random() - 0.5) * shakeK, (math.random() - 0.5) * shakeK)
		camera.FieldOfView = 62
	end
end)

--------------------------------------------------------------------------------------------------- offer loop
while true do
	task.wait(0.25)
	local dead = player:GetAttribute("Spectating") == true
	local playingNow = workspace:GetAttribute("RoundState") == "playing"
	local noRevives = workspace:GetAttribute("Difficulty") == "nightmare"
	-- u92: the card now shows on EVERY death in a live night (it used to stay hidden when nobody else was alive, so a
	-- solo player never saw it). With nobody left to hunt it shows greyed out with the reason instead of taking Robux.
	local isGF = player:GetAttribute("GoldenFreddy") == true
	local studioTest = RunService:IsStudio() and workspace:GetAttribute("GF_StudioTest") == true
	huntReady = survivorsLeft() or studioTest
	local can = dead and playingNow and not noRevives and not isGF
	offer.Visible = can and not offerDismissed
	offerPill.Visible = can and offerDismissed
	oBuy.Text = huntReady and ("R$" .. price) or "NOBODY LEFT TO HUNT"
	oBuy.BackgroundColor3 = huntReady and GOLD or Color3.fromRGB(70, 60, 42)
	oBuy.TextColor3 = huntReady and INK or BONE
	oBuy.AutoButtonColor = huntReady
	oDesc.Text = huntReady and "Return as an animatronic. Hunt the survivors." or "Needs a teammate still alive to hunt."
	offerPill.Text = "GOLDEN FREDDY   R$" .. price
	local pulse = 0.5 + 0.5 * math.sin(os.clock() * 3)
	offerStroke.Color = GOLD:Lerp(Color3.fromRGB(255, 240, 180), pulse * 0.6)
	-- u92: the anytime button (alive only; the death card covers the dead)
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local alive = playingNow and not dead and not isGF and hum ~= nil and hum.Health > 0
		and not player:GetAttribute("GF_Captive") and C.PRODUCT_ID ~= 0
	anyBtn.Visible = alive
	if alive then
		local blocked = player:GetAttribute("Hiding") or (ch and ch:GetAttribute("Ragdolled"))
		anyReady = huntReady and not blocked
		if not huntReady then anySub.Text = "Needs a teammate alive"
		elseif blocked then anySub.Text = "Not right now"
		else anySub.Text = "Golden Freddy  \u{E002}" .. price end
		anyBtn.BackgroundColor3 = (not anyReady and Color3.fromRGB(30, 28, 26)) or (anyHover and Color3.fromRGB(52, 38, 12)) or INK
		anyStroke.Color = anyReady and GOLD:Lerp(Color3.fromRGB(255, 240, 180), pulse * 0.5) or Color3.fromRGB(95, 85, 70)
		anyTitle.TextColor3 = anyReady and GOLD or Color3.fromRGB(150, 135, 110)
	else
		anyReady = false
	end
end

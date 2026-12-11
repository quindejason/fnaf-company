-- PrankJumpscareClient (client, Lobby + Nights 1-3). u88 (9 Dec 2026, reesesbowls), u100 (10 Dec 2026, quindejason).
-- 1) Lobby only: a FAZ-OS button on the right edge, "JUMPSCARE LOBBY" (49 R$): pay and everyone in the Lobby is scared.
--    u100: nights have no button any more. "Jumpscare Teammates" is sold at the van's SUPPLY.EXE terminal and gives a
--    Freddy mask; holding it and left clicking (CombatClient) scares the whole night.
-- 2) The fake scare itself when someone else buys / uses one: Freddy's face fills the screen, thrashing, with the FNAF 1
--    scream, then TV static (same timing, grain and sound as FreddyJumpscare), then "<name> pranked you!". Purely visual:
--    it never touches the camera or the character, so it also works while dead/spectating. Freddy comes from
--    ReplicatedStorage.PrankFreddy (an anchored copy of Night 1's Freddy meshes) drawn in a ViewportFrame.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MPS = game:GetService("MarketplaceService")
local player = Players.LocalPlayer
local pgui = player:WaitForChild("PlayerGui")
local C = require(RS:WaitForChild("PrankConfig"))
local remote = RS:WaitForChild("PrankJumpscare")
local rig = RS:WaitForChild("PrankFreddy")

local IN_LOBBY = game.PlaceId == C.LOBBY_PLACE
local SCARE_TIME, STATIC_TIME, CAPTION_TIME = 0.95, 1.6, 2.6
local GRAIN = "rbxassetid://129554375612576"
local SCREAM = "rbxassetid://602163388"

local Faz = nil
do
	local m = RS:FindFirstChild("FazOS")
	if m then local ok, mod = pcall(require, m); if ok then Faz = mod end end
end

local hud = Instance.new("ScreenGui")
hud.Name = "PrankJumpscareHud"
hud.ResetOnSpawn = false
hud.DisplayOrder = 5
hud.Parent = pgui

-- Freddy's head in a little viewport (button icon)
local function headIcon(parent: Instance, size: number): ViewportFrame
	local icon = Instance.new("ViewportFrame")
	icon.BackgroundTransparency = 1
	icon.Size = UDim2.fromOffset(size, size)
	icon.Ambient = Color3.fromRGB(220, 205, 190)
	icon.LightColor = Color3.fromRGB(255, 240, 220)
	icon.Parent = parent
	local head = rig:WaitForChild("Head"):Clone()
	head.Parent = icon
	local jaw = rig:FindFirstChild("Jaw")
	if jaw then jaw:Clone().Parent = icon end
	local cam = Instance.new("Camera")
	cam.FieldOfView = 40
	cam.CFrame = CFrame.lookAt(head.Position + head.CFrame.LookVector * 7 + Vector3.new(0, -0.5, 0), head.Position + Vector3.new(0, -0.6, 0))
	cam.Parent = icon
	icon.CurrentCamera = cam
	return icon
end

-- ---------------------------------------------------------------- the Lobby button (FAZ-OS)
local function alone() return #Players:GetPlayers() < 2 end
if IN_LOBBY and C.LOBBY and C.LOBBY ~= 0 then
	local price = C.LOBBY_PRICE
	task.spawn(function()
		local ok, info = pcall(MPS.GetProductInfo, MPS, C.LOBBY, Enum.InfoType.Product)
		if ok and info and info.PriceInRobux then price = info.PriceInRobux end
	end)
	local btn: GuiButton
	local title: TextLabel
	local sub: TextLabel
	local hover = false
	if Faz then
		local FC, FF = Faz.C, Faz.F
		btn = Faz.new("ImageButton", { Name = "Buy", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, C.BUTTON_Y or 0),
			Size = UDim2.fromOffset(212, 58), BackgroundTransparency = 1, Image = Faz.ATLAS, ScaleType = Enum.ScaleType.Slice, SliceScale = 2,
			ResampleMode = Enum.ResamplerMode.Pixelated, AutoButtonColor = false }, hud)
		Faz.skin(btn, "box_card")
		local well = Faz.art(btn, UDim2.fromOffset(6, 6), UDim2.fromOffset(46, 46), 2, "box_well", 2)
		local ic = headIcon(well, 40); ic.AnchorPoint = Vector2.new(0.5, 0.5); ic.Position = UDim2.fromScale(0.5, 0.5); ic.ZIndex = 3
		title = Faz.text({ Position = UDim2.fromOffset(60, 10), Size = UDim2.new(1, -66, 0, 14), Text = "JUMPSCARE LOBBY", FontFace = FF.PIX,
			TextSize = 9, TextColor3 = FC.RED, ZIndex = 3 }, btn)
		sub = Faz.text({ Position = UDim2.fromOffset(60, 30), Size = UDim2.new(1, -66, 0, 16), Text = "", FontFace = FF.MONO, TextSize = 12,
			TextColor3 = FC.CREAM, ZIndex = 3 }, btn)
		local function refresh()
			local off = alone()
			Faz.skin(btn, off and "box_dead" or (hover and "box_hover" or "box_card"))
			title.TextColor3 = off and FC.PHOS_DIM or FC.RED
			sub.Text = off and "Nobody to scare" or ("Scare everyone  R$" .. tostring(price))
			sub.TextColor3 = off and FC.PHOS_DIM or FC.CREAM
		end
		btn.MouseEnter:Connect(function() hover = true; refresh() end)
		btn.MouseLeave:Connect(function() hover = false; refresh() end)
		Players.PlayerAdded:Connect(refresh)
		Players.PlayerRemoving:Connect(function() task.defer(refresh) end)
		task.spawn(function() while btn.Parent do refresh(); task.wait(2) end end)
	else
		-- (no FazOS module in this place: a plain dark button)
		local b = Instance.new("TextButton")
		b.Name = "Buy"; b.AnchorPoint = Vector2.new(1, 0.5); b.Position = UDim2.new(1, -10, 0.5, C.BUTTON_Y or 0)
		b.Size = UDim2.fromOffset(200, 46); b.BackgroundColor3 = Color3.fromRGB(22, 14, 14); b.TextColor3 = Color3.fromRGB(255, 70, 60)
		b.Font = Enum.Font.GothamBlack; b.TextSize = 14; b.Text = "JUMPSCARE LOBBY  R$" .. tostring(price); b.Parent = hud
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
		btn = b
	end
	btn.Activated:Connect(function()
		if alone() then return end
		MPS:PromptProductPurchase(player, C.LOBBY)
	end)
end

-- small toast for the buyer / user (under the Lobby button, or high in the middle of the screen in a night)
local toast = Instance.new("TextLabel")
toast.AnchorPoint = IN_LOBBY and Vector2.new(1, 0) or Vector2.new(0.5, 0)
toast.Position = IN_LOBBY and UDim2.new(1, -12, 0.5, (C.BUTTON_Y or 0) + 34) or UDim2.new(0.5, 0, 0, 118)
toast.Size = UDim2.fromOffset(IN_LOBBY and 260 or 520, 22)
toast.BackgroundTransparency = 1
toast.Font = Enum.Font.GothamBold
toast.TextSize = 15
toast.TextColor3 = Color3.fromRGB(255, 220, 120)
toast.TextStrokeTransparency = 0.4
toast.TextXAlignment = IN_LOBBY and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center
toast.Text = ""
toast.Parent = hud
if Faz then toast.FontFace = Faz.F.MONO end
local toastId = 0
local function showToast(text)
	toastId += 1
	local my = toastId
	toast.Text = text
	task.delay(4, function() if toastId == my then toast.Text = "" end end)
end

-- ---------------------------------------------------------------- the scare
local gui = Instance.new("ScreenGui")
gui.Name = "PrankJumpscareGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 101         -- above everything, like the real jumpscare (100)
gui.Enabled = false
gui.Parent = pgui

local view = Instance.new("ViewportFrame")
view.Size = UDim2.fromScale(1, 1)
view.BackgroundColor3 = Color3.fromRGB(6, 5, 5)
view.BorderSizePixel = 0
view.Ambient = Color3.fromRGB(150, 140, 130)
view.LightColor = Color3.fromRGB(255, 244, 225)
view.Parent = gui
local vcam = Instance.new("Camera")
vcam.FieldOfView = 78
vcam.Parent = view
view.CurrentCamera = vcam
local freddy = rig:Clone()
for _, n in ipairs({ "UpperArmL", "UpperArmR", "LowerArmL", "LowerArmR", "HandL", "HandR" }) do   -- his T-pose arms look silly this close
	local a = freddy:FindFirstChild(n)
	if a then a:Destroy() end
end
freddy.Parent = view
local fHead = freddy:WaitForChild("Head")
local fJaw = freddy:FindFirstChild("Jaw")
local jawRest = fJaw and fHead.CFrame:ToObjectSpace(fJaw.CFrame)

local static = Instance.new("Frame")
static.Size = UDim2.fromScale(1, 1)
static.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
static.BorderSizePixel = 0
static.Visible = false
static.ClipsDescendants = true
static.Parent = gui
local noise = Instance.new("ImageLabel")
noise.BackgroundTransparency = 1
noise.Image = GRAIN
noise.ScaleType = Enum.ScaleType.Tile
noise.TileSize = UDim2.fromOffset(768, 768)
noise.ResampleMode = Enum.ResamplerMode.Pixelated
noise.Size = UDim2.new(1, 800, 1, 800)
noise.Parent = static

local caption = Instance.new("TextLabel")
caption.AnchorPoint = Vector2.new(0.5, 0)
caption.Position = UDim2.new(0.5, 0, 0, 90)
caption.Size = UDim2.new(0.8, 0, 0, 40)
caption.BackgroundTransparency = 1
caption.Font = Enum.Font.GothamBlack
caption.TextScaled = true
caption.TextColor3 = Color3.fromRGB(255, 220, 120)
caption.TextStrokeTransparency = 0.2
caption.Text = ""
caption.Visible = false
caption.Parent = hud
Instance.new("UITextSizeConstraint", caption).MaxTextSize = 30

local scream = Instance.new("Sound")
scream.SoundId = SCREAM
scream.Volume = 0.5
scream.Parent = gui

local busy = false
local function playScare(fromName)
	if busy then return end
	busy = true
	-- never on top of a real jumpscare: wait for it to finish
	local real = pgui:FindFirstChild("FreddyJumpscareGui")
	local waited = 0
	while real and real.Enabled and waited < 5 do waited += task.wait(0.1) end
	gui.Enabled = true
	view.Visible = true
	static.Visible = false
	scream.TimePosition = 0
	scream:Play()
	local hp = fHead.Position
	local look = fHead.CFrame.LookVector
	view.LightDirection = (-look + Vector3.new(0, -0.7, 0)).Unit   -- lit from the viewer's side, a little from above
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t > SCARE_TIME + STATIC_TIME then
			conn:Disconnect()
			scream:Stop()
			gui.Enabled = false
			caption.Text = tostring(fromName or "Someone") .. " pranked you! It was a FAKE jumpscare."
			caption.Visible = true
			task.delay(CAPTION_TIME, function() caption.Visible = false; busy = false end)
			return
		end
		if t < SCARE_TIME then
			local right = look:Cross(Vector3.yAxis).Unit
			local jerk = right * (math.sin(t * 52) * 0.55) + Vector3.new(0, math.sin(t * 37) * 0.22, 0)
			local pos = hp + look * 2.1 + Vector3.new(0, -0.5, 0)
			vcam.CFrame = CFrame.lookAt(pos + jerk, hp + Vector3.new(0, -0.45, 0) - jerk * 0.5)
			if fJaw and jawRest then   -- jaw snapping open and shut
				local open = (math.sin(t * 40) + 1) * 0.5
				fJaw.CFrame = fHead.CFrame * jawRest * CFrame.new(0, -0.35 * open, -0.1 * open) * CFrame.Angles(math.rad(18 * open), 0, 0)
			end
		else
			view.Visible = false
			static.Visible = true
			static.BackgroundColor3 = Color3.fromRGB(60, 60, 60):Lerp(Color3.fromRGB(110, 110, 110), math.random())
			noise.Position = UDim2.fromOffset(-math.random(0, 700), -math.random(0, 700))
		end
	end)
end

remote.OnClientEvent:Connect(function(kind, arg)
	if kind == "scare" then
		playScare(arg)
	elseif kind == "sent" then
		if type(arg) == "number" and arg > 0 then
			showToast(string.format("Freddy scared %d player%s!", arg, arg == 1 and "" or "s"))
		else
			showToast("No one else is here to scare.")
		end
	elseif kind == "mask" then   -- u100: a Freddy mask bought at the terminal
		showToast(string.format("FREDDY MASK added (%d). Hold it and left click to scare everyone.", tonumber(arg) or 1))
	end
end)

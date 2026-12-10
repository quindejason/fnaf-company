-- PrankJumpscareClient (client, Lobby + Nights 1-3). u88 (9 Dec 2026, reesesbowls).
-- 1) An always-visible buy button: in the Lobby "Jumpscare Lobby" (49 R$), in a night "Fake Jumpscare Teammates" (25 R$).
-- 2) The fake scare itself when someone else buys one: Freddy's face fills the screen, thrashing, with the FNAF 1 scream,
--    then TV static (same timing, grain and sound as FreddyJumpscare), then "<name> pranked you!". Purely visual: it never
--    touches the camera or the character, so it also works while dead/spectating. Freddy comes from ReplicatedStorage.PrankFreddy
--    (an anchored copy of Night 1's Freddy meshes) drawn in a ViewportFrame, so walls and darkness can't spoil the shot.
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
local PRODUCT = IN_LOBBY and C.LOBBY or C.TEAM
local SCARE_TIME, STATIC_TIME, CAPTION_TIME = 0.95, 1.6, 2.6
local GRAIN = "rbxassetid://129554375612576"
local SCREAM = "rbxassetid://602163388"

-- ---------------------------------------------------------------- buy button
local hud = Instance.new("ScreenGui")
hud.Name = "PrankJumpscareHud"
hud.ResetOnSpawn = false
hud.DisplayOrder = 5
hud.Parent = pgui

local btn = Instance.new("TextButton")
btn.Name = "Buy"
btn.AnchorPoint = Vector2.new(1, 0.5)   -- right edge: the left side holds the lobby dock and the night item bar
btn.Position = UDim2.new(1, -10, 0.5, C.BUTTON_Y or 0)
btn.Size = UDim2.fromOffset(180, 46)
btn.AutoButtonColor = false
btn.BackgroundColor3 = Color3.fromRGB(22, 14, 14)
btn.BackgroundTransparency = 0.15
btn.Text = ""
btn.Parent = hud
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(200, 40, 40)
stroke.Thickness = 2
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = btn

-- Freddy's head as the icon
local icon = Instance.new("ViewportFrame")
icon.BackgroundTransparency = 1
icon.Size = UDim2.fromOffset(42, 42)
icon.Position = UDim2.fromOffset(3, 2)
icon.Ambient = Color3.fromRGB(220, 205, 190)
icon.LightColor = Color3.fromRGB(255, 240, 220)
icon.Parent = btn
do
	local head = rig:WaitForChild("Head"):Clone()
	head.Parent = icon
	local jaw = rig:FindFirstChild("Jaw")
	if jaw then jaw:Clone().Parent = icon end
	local cam = Instance.new("Camera")
	cam.FieldOfView = 40
	cam.CFrame = CFrame.lookAt(head.Position + head.CFrame.LookVector * 7 + Vector3.new(0, -0.5, 0), head.Position + Vector3.new(0, -0.6, 0))
	cam.Parent = icon
	icon.CurrentCamera = cam
end

local function label(text, y, size, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromOffset(48, y)
	l.Size = UDim2.new(1, -52, 0, size + 2)
	l.Font = Enum.Font.GothamBlack
	l.TextSize = size
	l.TextColor3 = color
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = text
	l.Parent = btn
	return l
end
label("FAKE JUMPSCARE", 6, 13, Color3.fromRGB(255, 70, 60))
local sub = label((IN_LOBBY and "Whole lobby" or "Teammates") .. "  \u{E002}" .. (IN_LOBBY and C.LOBBY_PRICE or C.TEAM_PRICE), 24, 13, Color3.fromRGB(235, 225, 210))
sub.Font = Enum.Font.GothamBold

local SUB_TEXT = sub.Text
-- alone in the server there is nobody to scare: grey the button out instead of taking Robux for nothing
local function alone() return #Players:GetPlayers() < 2 end
local hover = false
local function refresh()
	local off = alone()
	btn.BackgroundColor3 = off and Color3.fromRGB(30, 28, 28) or (hover and Color3.fromRGB(48, 18, 18) or Color3.fromRGB(22, 14, 14))
	stroke.Color = off and Color3.fromRGB(90, 85, 85) or Color3.fromRGB(200, 40, 40)
	sub.Text = off and "Nobody to scare" or SUB_TEXT
end
btn.MouseEnter:Connect(function() hover = true; refresh() end)
btn.MouseLeave:Connect(function() hover = false; refresh() end)
Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(function() task.defer(refresh) end)
refresh()
btn.Activated:Connect(function()
	if alone() then return end
	if PRODUCT and PRODUCT ~= 0 then MPS:PromptProductPurchase(player, PRODUCT) end
end)

-- small toast under the button for the buyer
local toast = Instance.new("TextLabel")
toast.AnchorPoint = Vector2.new(1, 0)
toast.Position = UDim2.new(1, -10, 0.5, (C.BUTTON_Y or 0) + 28)
toast.Size = UDim2.fromOffset(240, 22)
toast.BackgroundTransparency = 1
toast.Font = Enum.Font.GothamBold
toast.TextSize = 14
toast.TextColor3 = Color3.fromRGB(255, 220, 120)
toast.TextStrokeTransparency = 0.4
toast.TextXAlignment = Enum.TextXAlignment.Right
toast.Text = ""
toast.Parent = hud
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
	end
end)

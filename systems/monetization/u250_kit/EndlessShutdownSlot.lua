-- EndlessShutdownSlot (client, ENDLESS). u250. The Shutdown Remotes on your account, as one more row on top of the found items (a round button on phones):
-- key X, L1 on a controller, a tap on a phone. Shows while you have one. After your last one it stays for the rest of the visit with the
-- price on it (only while the product is on sale). Also draws the pulse for everybody.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local me = Players.LocalPlayer
local remote = RS:WaitForChild("EndlessShutdown")
local src = RS:WaitForChild("ShutdownRemoteModel")
while not _G.EndlessUi do task.wait() end
local ui = _G.EndlessUi
local new, label = ui.new, ui.label
local bar = ui.hud:WaitForChild("Items")
local TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local RGB, V = Color3.fromRGB, Vector3.new
local CYAN, AMBER = RGB(120, 220, 255), RGB(240, 196, 84)
local MONO = Enum.Font.RobotoMono
local K = require(RS:WaitForChild("KnockoutItems"))
K.fetch()
local had = false       -- you had one on this visit

-- the key: a context of its own, like the plush
local inputs = RS:WaitForChild("Inputs")
local ctx = Instance.new("InputContext"); ctx.Name = "EndlessShutdown"
local use = Instance.new("InputAction"); use.Name = "Use"; use.Type = Enum.InputActionType.Bool; use.Parent = ctx
for _, k in { Enum.KeyCode.X, Enum.KeyCode.ButtonL1 } do local b = Instance.new("InputBinding"); b.Name = k.Name; b.KeyCode = k; b.Parent = use end
ctx.Parent = inputs

local b = new("TextButton", bar, { Name = "Shutdown", LayoutOrder = 0, Size = UDim2.fromOffset(286, 44), BackgroundColor3 = RGB(10, 20, 26), BackgroundTransparency = 0.35, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false })
new("UICorner", b, { CornerRadius = UDim.new(0, 6) })
local key = label(b, { Text = "X", Font = MONO, TextSize = 20, Size = UDim2.new(0, 34, 1, 0), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = CYAN })
local name = label(b, { Text = "shutdown", TextSize = 21, Position = UDim2.fromOffset(84, 0), Size = UDim2.new(1, -132, 1, 0) })
local left = label(b, { Font = MONO, TextSize = 18, Position = UDim2.new(1, -52, 0, 0), Size = UDim2.new(0, 44, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextTransparency = 0.1, TextColor3 = CYAN })
local pic = new("ViewportFrame", b, { Position = UDim2.fromOffset(34, 1), Size = UDim2.fromOffset(44, 42), BackgroundTransparency = 1, Ambient = RGB(170, 170, 176), LightColor = RGB(255, 244, 226), LightDirection = V(-0.5, -0.8, -1) })
do
	local m = src:Clone(); m.Parent = pic
	local at, size = m:GetBoundingBox()
	local eye = new("Camera", pic, { FieldOfView = 24 })
	eye.CFrame = CFrame.lookAt(at.Position + V(0.35, 0.3, 1).Unit * math.max(size.X, size.Y) * 2.6, at.Position)       -- its front looks to +Z
	pic.CurrentCamera = eye
end

if TOUCH then       -- a round button over SNEAK: the row would lie where the left thumb walks
	b.Parent, b.AnchorPoint, b.Position, b.Size = ui.hud, Vector2.new(1, 1), UDim2.new(1, -182, 1, -196), UDim2.fromOffset(62, 62)
	b.UICorner.CornerRadius = UDim.new(1, 0)
	key.Visible, name.Visible = false, false
	pic.AnchorPoint, pic.Position, pic.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 4), UDim2.fromOffset(40, 38)
	left.Position, left.Size, left.TextSize, left.TextXAlignment = UDim2.new(0, 0, 1, -22), UDim2.new(1, 0, 0, 18), 15, Enum.TextXAlignment.Center
end

local function count() return me:GetAttribute("Saved_shutdown") or 0 end
local function free()
	local h = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	return h and h.Health > 0 and me:GetAttribute("Role") == nil and ui.hud.Visible and not me:GetAttribute("Hiding") and not me:GetAttribute("Work")
end
local last = 0
local function press()
	if not b.Visible or not free() or os.clock() - last < 0.5 then return end
	last = os.clock()
	if count() < 1 then game:GetService("MarketplaceService"):PromptProductPurchase(me, K.IDS.shutdown); return end
	remote:FireServer()
end
use.Pressed:Connect(press)
b.Activated:Connect(press)

local told = false
RunService.Heartbeat:Connect(function()
	local n = count()
	had = had or n > 0
	b.Visible = (n > 0 or had and K.onSale("shutdown")) and me:GetAttribute("Role") == nil
	if not b.Visible then return end
	local wait_ = (workspace:GetAttribute("ShutdownReadyAt") or 0) - workspace:GetServerTimeNow()
	left.Text = n < 1 and utf8.char(0xE002) .. K.price("shutdown") or wait_ > 0 and math.ceil(wait_) .. "s" or "x" .. n
	left.TextColor3 = wait_ > 0 and AMBER or CYAN
	key.Text = TOUCH and "" or UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and "L1" or "X"
	b.BackgroundTransparency = wait_ > 0 and 0.6 or 0.35
	if not told and free() then
		told = true
		task.delay(12, function() if count() > 0 and free() then ui.toast(TOUCH and "SHUTDOWN REMOTE: tap it, they all drop" or "[X] shutdown remote. they all drop") end end)
	end
end)

-------------------------------------------------------------------------------------------------- the pulse
local function sfx(id, at, vol, speed)
	local p = Instance.new("Part"); p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.Position = true, false, false, false, 1, Vector3.one * 0.2, at
	local s = Instance.new("Sound"); s.SoundId, s.Volume, s.PlaybackSpeed, s.RollOffMaxDistance, s.Parent = id, vol, speed or 1, 160, p
	p.Parent = workspace; s:Play(); Debris:AddItem(p, 5)
end
remote.OnClientEvent:Connect(function(from, models)
	if typeof(from) ~= "Vector3" then return end
	sfx("rbxassetid://9119072660", from, 1, 1.3)
	sfx("rbxassetid://9118941971", from, 0.9, 0.7)
	task.wait(0.4)
	local ball = Instance.new("Part")
	ball.Shape, ball.Size, ball.Position, ball.Material, ball.Color, ball.Transparency = Enum.PartType.Ball, Vector3.one * 4, from, Enum.Material.ForceField, CYAN, -0.5
	ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch, ball.CastShadow, ball.Parent = true, false, false, false, false, workspace
	TweenService:Create(ball, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.one * 170, Transparency = 1 }):Play()
	Debris:AddItem(ball, 0.8)
	local cc = Instance.new("ColorCorrectionEffect"); cc.Name = "ShutdownFlash"
	cc.Brightness, cc.Saturation, cc.TintColor, cc.Parent = 0.12, -0.55, RGB(205, 240, 255), Lighting
	TweenService:Create(cc, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }):Play()
	Debris:AddItem(cc, 1.2)
	sfx("rbxassetid://118114948474571", from, 1, 0.6)
	if ui.glitch then ui.glitch(0.12) end
	for _, m in typeof(models) == "table" and models or {} do
		if typeof(m) == "Instance" and m:IsA("Model") and m.Parent then sfx("rbxassetid://9114237705", m:GetPivot().Position, 0.9, 1.1) end
	end
end)

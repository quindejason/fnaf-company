--!strict
-- InfiniteTaserClient (StarterPlayerScripts, Nights 1-3). u95 (10 Dec 2026, Stark's Claude): the Infinite Taser pass, client side.
--   * cooldown indicator: a small panel above the taser prompt ("INFINITE TASER  ∞", a blue bar that refills over 7 s,
--     "READY" / seconds left). Shows while the taser is drawn. Reads the server's InfTaserReadyAt (server time).
--   * the sci-fi taser's glow strips drain when you fire and refill as it recharges, then pulse when ready
--   * every Infinite Taser shot (anyone's) gets a thicker, brighter electric-blue bolt on top of the normal one
-- The viewmodel swap itself (InfiniteTaserModel instead of TaserModel) is in CombatClient (marked u95).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local CD = 7
local BLUE = Color3.fromRGB(40, 140, 255)
local NEON_ON = Color3.fromRGB(30, 115, 255)
local NEON_LOW = Color3.fromRGB(10, 35, 95)
local BOLT_CORE = Color3.fromRGB(230, 248, 255)
local BOLT_GLOW = Color3.fromRGB(70, 160, 255)

local function owns(): boolean return player:GetAttribute("Pass_inf_taser") == true end
local function readyAt(): number return (player:GetAttribute("InfTaserReadyAt") :: number?) or 0 end
local function viewmodel(): Model?
	local cam = workspace.CurrentCamera
	local vm = cam and cam:FindFirstChild("TaserViewmodel")
	if vm and vm:IsA("Model") and vm:FindFirstChild("Neon") then return vm end   -- only the sci-fi model has a "Neon" part
	return nil
end
local function drawn(vm: Model?): boolean
	return vm ~= nil and vm.PrimaryPart ~= nil and vm:GetPivot().Position.Y > -5000
end

------------------------------------------------------------------ UI
local gui = Instance.new("ScreenGui")
gui.Name = "InfiniteTaserHUD"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 15; gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 1); panel.Position = UDim2.new(0.5, 0, 1, -172); panel.Size = UDim2.fromOffset(236, 42)
panel.BackgroundColor3 = Color3.fromRGB(10, 14, 22); panel.BackgroundTransparency = 0.2; panel.Parent = gui
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 7); corner.Parent = panel
local stroke = Instance.new("UIStroke"); stroke.Color = BLUE; stroke.Thickness = 1.5; stroke.Transparency = 0.2; stroke.Parent = panel
local icon = Instance.new("TextLabel")
icon.BackgroundTransparency = 1; icon.Position = UDim2.fromOffset(6, 0); icon.Size = UDim2.fromOffset(28, 42)
icon.Font = Enum.Font.GothamBlack; icon.Text = "⚡"; icon.TextSize = 22; icon.TextColor3 = BLUE; icon.Parent = panel
local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1; title.Position = UDim2.fromOffset(36, 4); title.Size = UDim2.new(1, -100, 0, 16)
title.Font = Enum.Font.GothamBold; title.Text = "INFINITE TASER  ∞"; title.TextSize = 12; title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(220, 232, 255); title.Parent = panel
local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1; status.AnchorPoint = Vector2.new(1, 0); status.Position = UDim2.new(1, -10, 0, 3); status.Size = UDim2.fromOffset(70, 18)
status.Font = Enum.Font.GothamBlack; status.Text = "READY"; status.TextSize = 13; status.TextXAlignment = Enum.TextXAlignment.Right
status.TextColor3 = BLUE; status.Parent = panel
local barBg = Instance.new("Frame")
barBg.Position = UDim2.fromOffset(36, 25); barBg.Size = UDim2.new(1, -46, 0, 8); barBg.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
barBg.BorderSizePixel = 0; barBg.Parent = panel
local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = barBg
local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(1, 1); fill.BackgroundColor3 = BLUE; fill.BorderSizePixel = 0; fill.Parent = barBg
local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill
local fg = Instance.new("UIGradient")
fg.Color = ColorSequence.new(Color3.fromRGB(30, 90, 230), Color3.fromRGB(140, 210, 255)); fg.Parent = fill

local wasCooling = false
RunService.RenderStepped:Connect(function()
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local vm = viewmodel()
	local left = math.max(0, readyAt() - workspace:GetServerTimeNow())
	local cooling = left > 0
	local show = owns() and hum ~= nil and hum.Health > 0 and player:GetAttribute("GoldenFreddy") == nil and drawn(vm)
	gui.Enabled = show
	local f = 1 - math.clamp(left / CD, 0, 1)
	if show then
		fill.Size = UDim2.fromScale(f, 1)
		if cooling then
			status.Text = string.format("%.1fs", left)
			status.TextColor3 = Color3.fromRGB(150, 165, 190)
			stroke.Transparency = 0.6
		else
			status.Text = "READY"
			status.TextColor3 = BLUE
			stroke.Transparency = 0.15 + 0.2 * math.sin(os.clock() * 4)
		end
	end
	if wasCooling and not cooling and show then
		-- recharged: a quick flash of the frame
		stroke.Thickness = 4
		TweenService:Create(stroke, TweenInfo.new(0.35), { Thickness = 1.5 }):Play()
	end
	wasCooling = cooling
	-- the gun's own glow strips show the charge
	if vm then
		for _, n in ipairs({ "Neon", "Electrodes" }) do
			local p = vm:FindFirstChild(n) :: BasePart?
			if p then
				if cooling then
					p.Color = NEON_LOW:Lerp(NEON_ON, f)
				else
					p.Color = NEON_ON:Lerp(Color3.fromRGB(120, 200, 255), 0.5 + 0.5 * math.sin(os.clock() * 5))
				end
			end
		end
	end
end)

------------------------------------------------------------------ a bigger bolt for every Infinite Taser shot
local fxFolder = Instance.new("Folder"); fxFolder.Name = "InfiniteTaserFx"; fxFolder.Parent = workspace
local function bolt(a: Vector3, b: Vector3, width: number, segments: number, jitter: number, life: number, color: Color3?, transparency: number?)
	local pts = { a }
	local dir = b - a
	for i = 1, segments - 1 do
		local t = i / segments
		local off = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2 * jitter * math.sin(t * math.pi)
		table.insert(pts, a + dir * t + off)
	end
	table.insert(pts, b)
	for i = 1, #pts - 1 do
		local p0, p1 = pts[i], pts[i + 1]
		local len = (p1 - p0).Magnitude
		if len > 0.01 then
			local s = Instance.new("Part")
			s.Anchored = true; s.CanCollide = false; s.CanQuery = false; s.CanTouch = false; s.CastShadow = false
			s.Material = Enum.Material.Neon; s.Color = color or BOLT_CORE; s.Transparency = transparency or 0
			s.Size = Vector3.new(width, width, len)
			s.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
			s.Parent = fxFolder
			Debris:AddItem(s, life)
		end
	end
end
local combat = RS:WaitForChild("CombatRemotes")
local taserFx = combat:WaitForChild("TaserFx") :: RemoteEvent
taserFx.OnClientEvent:Connect(function(shooter: Player, target: Vector3)
	if not (shooter and shooter:GetAttribute("Pass_inf_taser")) then return end
	local function origin(): Vector3
		if shooter == player then
			local vm = viewmodel()
			local e = vm and vm:FindFirstChild("Electrodes") :: BasePart?
			if e then return e.Position end
			local cam = workspace.CurrentCamera
			return (cam.CFrame * CFrame.new(-0.6, -0.6, -2.4)).Position
		end
		local c = shooter.Character
		local hand = c and (c:FindFirstChild("RightHand") or c:FindFirstChild("HumanoidRootPart")) :: BasePart?
		return hand and hand.Position or target
	end
	local t0 = os.clock()
	task.spawn(function()
		while os.clock() - t0 < 0.6 do
			local a = origin()
			local segs = math.clamp(math.floor((target - a).Magnitude / 1.2), 4, 18)
			bolt(a, target, 0.3, segs, 0.6, 0.05, BOLT_GLOW, 0.55)
			bolt(a, target, 0.09, segs, 1.3, 0.05, BOLT_CORE)
			if math.random() < 0.5 then
				local mid = a:Lerp(target, math.random())
				bolt(mid, mid + Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 3, 0.05, 4, 0.5, 0.06, BOLT_GLOW)
			end
			task.wait(0.04)
		end
	end)
end)

--!nonstrict
-- FreddyOffer (client, Nights). u250 (Brady: Friendly Freddy "advertised well enough that players actually know it's an option",
-- "without being overbearing"). When you hold no Freddy, his place in your item list stays there, dimmed, with his price:
-- hold R (or tap it) to buy him. No pop-ups. Once a night, the first time an animatronic hurts you or a crewmate goes down,
-- the slot lights up for a few seconds. The van's shelf (FreddyStand) and SUPPLY.EXE are the other two places.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local MPS = game:GetService("MarketplaceService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local M = require(RS:WaitForChild("Monetization"))
local Faz = require(RS:WaitForChild("FazOS"))
local TL = require(RS:WaitForChild("TouchLayout"))
local FC, FF = Faz.C, Faz.F
local ID = M.Products.friendly
if not ID or ID == 0 then return end
local HOLD, LIT = 0.45, 9
local price = 59
local forSale = RunService:IsStudio()
task.spawn(function()
	local ok, info = pcall(MPS.GetProductInfo, MPS, ID, Enum.InfoType.Product)
	if ok and info then price = info.PriceInRobux or price; forSale = forSale or info.IsForSale == true end
end)

local col = player:WaitForChild("PlayerGui"):WaitForChild("Inventory"):WaitForChild("Frame")
local touch = TL.touch
local SZ = touch and 48 or 46
local row = Faz.new("ImageButton", { Name = "FreddyOffer", Size = UDim2.fromOffset(280, SZ), BackgroundTransparency = 1, ImageTransparency = 1, AutoButtonColor = false,
	LayoutOrder = 500, Visible = false }, col)
if touch then   -- not in the list: that is where the left thumb starts to walk. Above the flashlight button instead, its tag to the left
	local own = Faz.new("ScreenGui", { Name = "FreddyOfferUI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9 }, player.PlayerGui)
	row.Parent = own; row.AnchorPoint = Vector2.new(0.5, 1); row.Size = UDim2.fromOffset(SZ, SZ)
	local function put()
		local c, d = TL.rect("flashlight", own.AbsoluteSize)
		row.Position = UDim2.fromOffset(c.X, c.Y - d / 2 - 27)
	end
	own:GetPropertyChangedSignal("AbsoluteSize"):Connect(put)
	TL.onLayout(put)
end
local box = Faz.art(row, UDim2.new(), UDim2.fromOffset(SZ, SZ), 2, "box_well", 2)
local vf = Faz.new("ViewportFrame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(SZ - 6, SZ - 6), ZIndex = 3, Ambient = Color3.fromRGB(200, 190, 200), LightColor = Color3.new(1, 1, 1), ImageTransparency = 0.5 }, box)
do
	local m = RS:WaitForChild("FriendlyFreddyFigure"):Clone(); m:PivotTo(CFrame.new()); m.Parent = vf
	local _, size = m:GetBoundingBox()
	vf.CurrentCamera = Faz.new("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(Vector3.new(0, size.Y * 0.55, -size.Y * 3.4), Vector3.new(0, size.Y * 0.45, 0)) }, vf)
end
local fill = Faz.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 3, 1, -3), Size = UDim2.fromOffset(0, 4), BackgroundColor3 = FC.AMBER, BorderSizePixel = 0, ZIndex = 5 }, box)
local tag = Faz.art(row, if touch then UDim2.new(0, -8, 0.5, 0) else UDim2.new(0, SZ + 8, 0.5, 0), UDim2.fromOffset(0, 32), 2, "box_card", 2)
tag.AnchorPoint = Vector2.new(touch and 1 or 0, 0.5); tag.AutomaticSize = Enum.AutomaticSize.X
Faz.new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, tag)
local txt = Faz.text({ Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.fromOffset(0, 1), FontFace = FF.PIX, TextSize = 10,
	TextColor3 = FC.GOLD_HI, ZIndex = 3 }, tag)
local small = Faz.text({ Position = UDim2.new(0, SZ + 8, 0.5, -8), Size = UDim2.fromOffset(180, 16), FontFace = FF.MONO, TextSize = 12, TextColor3 = FC.PHOS_MID,
	TextStrokeTransparency = 0.4, ZIndex = 2 }, row)
if touch then small.AnchorPoint = Vector2.new(0.5, 0); small.Position = UDim2.new(0.5, 0, 1, 1); small.TextXAlignment = Enum.TextXAlignment.Center end

local litUntil, usedFor = 0, nil
local function light()   -- once a night
	local night = tostring(workspace:GetAttribute("Night")) .. "|" .. tostring(workspace:GetAttribute("RoundStartedAt"))
	if usedFor == night or not row.Visible then return end
	usedFor = night
	litUntil = os.clock() + LIT
end
workspace:GetAttributeChangedSignal("RoundState"):Connect(function() if workspace:GetAttribute("RoundState") ~= "playing" then usedFor = nil end end)
local function hurtWatch(ch)
	local hum = ch:WaitForChild("Humanoid", 10)
	if not hum then return end
	local last = hum.Health
	hum.HealthChanged:Connect(function(h) if h > 0 and last - h >= 12 then light() end last = h end)
end
player.CharacterAdded:Connect(hurtWatch)
if player.Character then task.spawn(hurtWatch, player.Character) end
local function crew(p)
	if p ~= player then p:GetAttributeChangedSignal("Spectating"):Connect(function() if p:GetAttribute("Spectating") then light() end end) end
end
Players.PlayerAdded:Connect(crew)
for _, p in ipairs(Players:GetPlayers()) do crew(p) end

local asked = 0
local function buy()
	if os.clock() - asked < 1.5 then return end
	asked = os.clock(); litUntil = 0
	MPS:PromptProductPurchase(player, ID)
end
row.Activated:Connect(buy)
local downT = nil
UIS.InputBegan:Connect(function(i, processed) if not processed and i.KeyCode == Enum.KeyCode.R and row.Visible then downT = os.clock() end end)
UIS.InputEnded:Connect(function(i) if i.KeyCode == Enum.KeyCode.R then downT = nil end end)
RunService.RenderStepped:Connect(function()
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	row.Visible = forSale and hum ~= nil and hum.Health > 0 and workspace:GetAttribute("RoundState") == "playing" and ((player:GetAttribute("Tool_friendly") or 0) == 0)
		and not player:GetAttribute("Spectating") and not player:GetAttribute("GoldenFreddy") and not player:GetAttribute("WatchingTape") and not player:GetAttribute("CineCam")
	if not row.Visible then downT = nil; return end
	local lit = os.clock() < litUntil
	local h = downT and math.clamp((os.clock() - downT) / HOLD, 0, 1) or 0
	fill.Size = UDim2.fromOffset((SZ - 6) * h, 4)
	if h >= 1 then downT = nil; buy() end
	vf.ImageTransparency = (lit or h > 0) and 0 or 0.5
	Faz.skin(box, lit and (os.clock() % 0.8 < 0.4) and "box_gold" or "box_well")
	tag.Visible, small.Visible = lit, not lit
	txt.Text = (touch and "TAP" or "HOLD R") .. "  FREDDY  R$" .. price
	small.Text = (touch and "" or "[R]  FREDDY  ") .. "R$" .. price
end)

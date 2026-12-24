--!strict
-- FreddyStand (server, Nights). u250. Friendly Freddy's figure on a lit shelf in the van, where every night starts and ends.
-- Hold E opens Roblox's purchase; the receipt gives the figure (NightProducts -> FriendlyReceipt). Place: attribute At on this script.
local RS = game:GetService("ReplicatedStorage")
local MPS = game:GetService("MarketplaceService")
local M = require(RS:WaitForChild("Monetization")) :: any
local id = M.Products.friendly
if not id or id == 0 then return end
local at = script:GetAttribute("At") :: CFrame
local stand = (RS:WaitForChild("FreddyStandModel") :: Model):Clone()
stand.Name = "FreddyStand"
stand:PivotTo(at)
local fig = (RS:WaitForChild("FriendlyFreddyFigure") :: Model):Clone()
local _, size = fig:GetBoundingBox()
fig:ScaleTo(fig:GetScale() * 1.75 / size.Y)
local cf, s2 = fig:GetBoundingBox()
fig:PivotTo(at * CFrame.new(0, s2.Y / 2, 0) * cf:ToObjectSpace(fig:GetPivot()))
fig.Parent = stand
for _, d in ipairs(stand:GetDescendants()) do
	if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanTouch = false; d.CanQuery = false end
end
local body = stand:FindFirstChild("Body") :: BasePart
local l = Instance.new("PointLight"); l.Color = Color3.fromRGB(255, 214, 150); l.Range = 7; l.Brightness = 0.45; l.Shadows = false; l.Parent = stand:FindFirstChild("Bulbs")
local spot = Instance.new("Attachment"); spot.Parent = body; spot.WorldCFrame = at * CFrame.new(0, 0.7, -1.1)
local p = Instance.new("ProximityPrompt")
p.ObjectText = "FRIENDLY FREDDY"; p.ActionText = "Buy"; p.HoldDuration = 0.35; p.MaxActivationDistance = script:GetAttribute("Reach") or 6; p.RequiresLineOfSight = false; p.Parent = spot
task.spawn(function()
	local ok, info = pcall(function() return MPS:GetProductInfo(id, Enum.InfoType.Product) end)
	if ok and info and info.PriceInRobux then p.ActionText = "Buy R$" .. info.PriceInRobux end
end)
p.Triggered:Connect(function(plr) MPS:PromptProductPurchase(plr, id) end)
stand.Parent = workspace

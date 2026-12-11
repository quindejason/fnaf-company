--!strict
-- ReviveWindow (client, nights). u100 (10 Dec 2026, quindejason: "touch up the whole screen and the buttons to put them in
-- Faz OS style, and make sure they are clearly on the screen but unobtrusive and don't take up a ridiculous amount of
-- room so the player can still spectate their friends").
-- One small FAZ-OS window, REVIVE.EXE, on the right edge while you are dead in a live night. It replaces the big SECOND
-- SHIFT card (NightShop) and the REVIVE AS GOLDEN FREDDY card (GoldenFreddyClient), which used to sit in the middle of
-- the screen on top of the friend you were watching. One row per offer:
--   SECOND SHIFT   revive yourself (once a night)                 Monetization.Products.revive
--   TEAM REVIVE    everyone who is down, priced by how many       Monetization.TeamReviveTiers / team_revive
--   GOLDEN FREDDY  come back as him and hunt the survivors        GoldenFreddyConfig.PRODUCT_ID
-- Buying only opens Roblox's purchase prompt; the server grants it from the receipt (NightProducts). The title bar's
-- [-] folds the window to its title bar; while it is open the cursor is free (hold the right mouse button to look).
local Players = game:GetService("Players")
local MPS = game:GetService("MarketplaceService")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local M = require(RS:WaitForChild("Monetization")) :: any
local TL = require(RS:WaitForChild("TouchLayout")) :: any   -- u101: phones
local Faz = require(RS:WaitForChild("FazOS")) :: any
local FC, FF = Faz.C, Faz.F
local new = Faz.new
local player = Players.LocalPlayer
local GFC: any = nil
do
	local m = RS:FindFirstChild("GoldenFreddyConfig")
	if m then pcall(function() GFC = require(m) end) end
end

-------------------------------------------------------------------------------------------------- prices
local prices: { [number]: number } = {}
local function fetch(id: number?)
	if not id or id == 0 or prices[id] then return end
	local ok, info = pcall(MPS.GetProductInfo, MPS, id, Enum.InfoType.Product)
	if ok and info and info.PriceInRobux then prices[id] = info.PriceInRobux end
end
task.spawn(function()
	for _, id in pairs(M.Products) do fetch(id) end
	if GFC then fetch(GFC.PRODUCT_ID) end
end)
local function priceText(id: number?, fallback: number?): string
	local p = id and prices[id] or fallback
	return p and ("R$" .. p) or "R$"
end
local function teamKey(down: number): string
	local key = M.TeamReviveTiers and M.TeamReviveTiers[down]
	if key and (M.Products[key] or 0) ~= 0 then return key end
	return "team_revive"
end

-------------------------------------------------------------------------------------------------- window
local gui = new("ScreenGui", { Name = "ReviveWindow", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 52, Enabled = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
local W = 300
local BAR = 15
local win = Faz.window(gui, "REVIVE.EXE", UDim2.fromOffset(W, 220), 2, "plus", 1)
local root = win.root
root.AnchorPoint = Vector2.new(1, 0.5)
root.Position = UDim2.new(1, -16, 0.5, -30)
root.Visible = false
local function rescale()
	local v = workspace.CurrentCamera.ViewportSize
	if TL.touch then
		-- u101: on a phone it sits in the top right corner under Roblox's top bar, clear of SPECTATE.EXE at the bottom
		win.scale.Scale = math.clamp(math.min(v.X / 1000, v.Y / 480), 0.6, 1)   -- rows big enough to tap
		root.AnchorPoint = Vector2.new(1, 0)
		root.Position = UDim2.new(1, -12, 0, TL.topInset() + 6)
	else
		win.scale.Scale = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.75, 1.2)
	end
end
rescale(); workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)

-- fold / unfold knob on the title bar
local knob = new("ImageButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -3, 0.5, 0), Size = UDim2.fromOffset(13, 13),
	BackgroundTransparency = 1, Image = Faz.ATLAS, ScaleType = Enum.ScaleType.Slice, SliceScale = 1, ResampleMode = Enum.ResamplerMode.Pixelated,
	AutoButtonColor = false, ZIndex = 8 }, win.bar)
Faz.skin(knob, "box_gold")
local knobIcon = Faz.icon(knob, "minus", Faz.ROW.INK, UDim2.fromScale(0.5, 0.5), 1, 9, Vector2.new(0.5, 0.5))

local glass = win.glass
local head = Faz.text({ Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(150, 14), Text = "YOU DIED", FontFace = FF.PIX, TextSize = 10,
	TextColor3 = FC.RED, ZIndex = 6 }, glass)
local clock = Faz.text({ Position = UDim2.new(1, -150, 0, 9), Size = UDim2.fromOffset(140, 12), Text = "", FontFace = FF.MONO, TextSize = 11,
	TextColor3 = FC.AMBER, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6 }, glass)
local rowsF = new("Frame", { Position = UDim2.fromOffset(8, 28), Size = UDim2.new(1, -16, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1, ZIndex = 6 }, glass)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, rowsF)
local foot = Faz.text({ Position = UDim2.new(0, 10, 1, -16), Size = UDim2.new(1, -20, 0, 12), Text = "", FontFace = FF.MONO_R, TextSize = 10,
	TextColor3 = FC.PHOS_DIM, ZIndex = 6 }, glass)

type Row = { btn: ImageButton, title: TextLabel, sub: TextLabel, chip: ImageLabel, chipT: TextLabel, ready: boolean, hover: boolean,
	chipSkin: string }
local function row(order: number, title: string, chipSkin: string): Row
	local b = new("ImageButton", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Image = Faz.ATLAS, ScaleType = Enum.ScaleType.Slice,
		SliceScale = 1, ResampleMode = Enum.ResamplerMode.Pixelated, AutoButtonColor = false, LayoutOrder = order, ZIndex = 7 }, rowsF)
	Faz.skin(b, "box_card")
	local t = Faz.text({ Position = UDim2.fromOffset(10, 7), Size = UDim2.new(1, -96, 0, 12), Text = title, FontFace = FF.PIX, TextSize = 9,
		TextColor3 = FC.PHOS, ZIndex = 8 }, b)
	local s = Faz.text({ Position = UDim2.fromOffset(10, 23), Size = UDim2.new(1, -96, 0, 14), Text = "", FontFace = FF.MONO_R, TextSize = 11,
		TextColor3 = FC.PHOS_MID, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8 }, b)
	local chip = Faz.art(b, UDim2.new(1, -8, 0.5, 0), UDim2.fromOffset(78, 28), 8, chipSkin, 1)
	chip.AnchorPoint = Vector2.new(1, 0.5)
	local ct = Faz.text({ Size = UDim2.fromScale(1, 1), Text = "R$", FontFace = FF.PIX, TextSize = 9, TextColor3 = FC.DARK,
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 9 }, chip)
	local r: Row = { btn = b, title = t, sub = s, chip = chip, chipT = ct, ready = true, hover = false, chipSkin = chipSkin }
	b.MouseEnter:Connect(function() r.hover = true end)
	b.MouseLeave:Connect(function() r.hover = false end)
	return r
end
local selfRow = row(1, "SECOND SHIFT", "box_amber")
local teamRow = row(2, "TEAM REVIVE", "box_amber")
local gfRow = row(3, "GOLDEN FREDDY", "box_gold")
gfRow.title.TextColor3 = FC.GOLD_HI

local function paint(r: Row, ready: boolean, chipText: string)
	r.ready = ready
	Faz.skin(r.btn, (not ready and "box_dead") or (r.hover and "box_hover") or "box_card")
	Faz.skin(r.chip, ready and r.chipSkin or "box_dead")
	r.chipT.Text = chipText
	r.chipT.TextColor3 = ready and FC.DARK or FC.PHOS_DIM
end

local function buy(id: number?)
	if id and id ~= 0 then MPS:PromptProductPurchase(player, id) end
end
local teamDown = 0
selfRow.btn.Activated:Connect(function() if selfRow.ready then buy(M.Products.revive) end end)
teamRow.btn.Activated:Connect(function() if teamRow.ready then buy(M.Products[teamKey(teamDown)]) end end)
gfRow.btn.Activated:Connect(function() if gfRow.ready and GFC then buy(GFC.PRODUCT_ID) end end)

local folded = false
knob.Activated:Connect(function() folded = not folded end)
player:GetAttributeChangedSignal("Spectating"):Connect(function() if not player:GetAttribute("Spectating") then folded = false end end)

-- while the window is open the cursor is free so its buttons can be clicked (right mouse held = look around, as before)
local open = false
RunService:BindToRenderStep("ReviveWindowCursor", Enum.RenderPriority.Last.Value + 50, function()
	if open and not folded and player:GetAttribute("Spectating") == true and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		UIS.MouseIconEnabled = true
	end
end)

-------------------------------------------------------------------------------------------------- the loop
local function survivorsLeft(): boolean
	-- GoldenFreddyService publishes how many survivors are alive (a far-away teammate may not be streamed in here)
	local n = workspace:GetAttribute("GF_Survivors")
	if type(n) == "number" then return n > 0 end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and not p:GetAttribute("Spectating") and not p:GetAttribute("GoldenFreddy") and not p:GetAttribute("DevInvisible") then
			local ch = p.Character
			local h = ch and ch:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 then return true end
		end
	end
	return false
end

while true do
	task.wait(0.2)
	local dead = player:GetAttribute("Spectating") == true
	local playingNow = workspace:GetAttribute("RoundState") == "playing"
	local noRevives = workspace:GetAttribute("Difficulty") == "nightmare"   -- NIGHTMARE sells no revives
	local isGF = player:GetAttribute("GoldenFreddy") == true
	local base = dead and playingNow and not noRevives and not isGF
	local othersDown = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p:GetAttribute("Spectating") then othersDown += 1 end
	end
	local canSelf = base and (M.Products.revive or 0) ~= 0 and not player:GetAttribute("RevivedThisNight")
	local canTeam = base and othersDown > 0 and (M.Products.team_revive or 0) ~= 0
	local canGF = base and GFC ~= nil and (GFC.PRODUCT_ID or 0) ~= 0
	selfRow.btn.Visible = canSelf
	teamRow.btn.Visible = canTeam
	gfRow.btn.Visible = canGF
	local nRows = (canSelf and 1 or 0) + (canTeam and 1 or 0) + (canGF and 1 or 0)
	local show = nRows > 0
	if show and not open then Faz.powerOn(win) end
	open = show
	root.Visible = show
	if show then
		-- rows
		if canSelf then
			selfRow.sub.Text = "Get back up yourself"
			paint(selfRow, true, priceText(M.Products.revive))
		end
		if canTeam then
			teamDown = othersDown + 1
			teamRow.sub.Text = string.format("Bring back all %d who are down", teamDown)
			paint(teamRow, true, priceText(M.Products[teamKey(teamDown)]))
		end
		if canGF then
			local hunt = survivorsLeft() or (RunService:IsStudio() and workspace:GetAttribute("GF_StudioTest") == true)
			gfRow.sub.Text = hunt and "Come back as him. Hunt them." or "Nobody left alive to hunt"
			paint(gfRow, hunt, hunt and priceText(GFC.PRODUCT_ID, GFC.PRICE_FALLBACK) or "--")
			local pulse = 0.5 + 0.5 * math.sin(os.clock() * 3)
			gfRow.title.TextColor3 = hunt and FC.GOLD:Lerp(FC.GOLD_HI, pulse) or FC.PHOS_DIM
		end
		-- the night's clock, when everyone is down
		local at = workspace:GetAttribute("AllDeadAt") :: number?
		if at and M.ReviveGrace then
			local left = math.max(0, math.ceil(M.ReviveGrace - (workspace:GetServerTimeNow() - at)))
			clock.Text = "NIGHT ENDS IN " .. left
			clock.TextColor3 = (left % 2 == 0) and FC.RED or FC.AMBER
		else
			clock.Text = "THE NIGHT GOES ON"
			clock.TextColor3 = FC.PHOS_DIM
		end
		foot.Text = TL.touch and "tap a row to buy  ·  drag to look around" or "hold right mouse to look around"
		-- size: title bar + status line + rows + footer, or just the title bar when folded
		local h = 5 + BAR + 2 + 2 + 28 + nRows * 50 + 22 + 5
		root.Size = UDim2.fromOffset(W, folded and (BAR + 10) or h)
		win.screen.Visible = not folded
		Faz.skin(knob, "box_gold")
		knobIcon.ImageRectOffset = Vector2.new(122 + (folded and 6 or 5) * 8, 122 + Faz.ROW.INK * 8)
	end
end

-- install_prank.luau: u88 fake jumpscare products. Run in Edit (Studio MCP execute_luau) in the Lobby and Nights 1-3.
-- Builds ReplicatedStorage.PrankFreddy (anchored copy of Night 1's Freddy meshes) and writes the three scripts.
-- Does NOT touch ProcessReceipt: the one-line forwards into ShopService / NightProducts are added by hand.
local HS = game:GetService("HttpService")
local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local data = HS:JSONDecode([===[[{"tr":0,"s":[2.3306174278259279,0.9304795265197754,1.7897491455078126],"mat":"Plastic","ch":0,"tx":"rbxassetid://88805458874286","m":"rbxassetid://131583127479485","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[0.004312500357627869,-4.851301193237305,0.06952500343322754,1,0,0,0,1,0,0,0,1],"n":"Pelvis"},{"tr":0,"s":[3.1157612800598146,2.472114086151123,2.5732433795928957],"mat":"Plastic","ch":1,"tx":"rbxassetid://123151928773192","m":"rbxassetid://108007025730004","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[0,0,0,1,0,0,0,1,0,0,0,1],"n":"Head"},{"tr":0,"s":[1.5761178731918336,1.0117003917694092,1.0118420124053956],"mat":"Plastic","ch":1,"tx":"rbxassetid://78352459015293","m":"rbxassetid://122710610058920","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[-1.9510124921798707,-1.9874629974365235,0.21251250803470612,1,0,0,0,1,0,0,0,1],"n":"UpperArmL"},{"tr":0,"s":[1.513999342918396,0.6532931327819824,1.2260844707489014],"mat":"Plastic","ch":1,"tx":"rbxassetid://86870080737639","m":"rbxassetid://73326240408548","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[-4.76722526550293,-2.043151378631592,-0.02651248872280121,1,0,0,0,1,0,0,0,1],"n":"HandL"},{"tr":0,"s":[1.4013725519180298,0.9604912996292114,0.9556479454040527],"mat":"Plastic","ch":1,"tx":"rbxassetid://101063831024366","m":"rbxassetid://74432380607641","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[3.3655874729156496,-1.967663288116455,0.21078750491142274,1,0,0,0,1,0,0,0,1],"n":"LowerArmR"},{"tr":0,"s":[1.169393539428711,2.552305221557617,1.2073943614959717],"mat":"Plastic","ch":1,"tx":"rbxassetid://128098887227391","m":"rbxassetid://125776937117344","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[-0.6211500763893127,-5.607938289642334,0.17624999582767487,1,0,0,0,1,0,0,0,1],"n":"ThighL"},{"tr":0,"s":[1.9109880924224854,0.7716138362884522,1.9630554914474488],"mat":"Plastic","ch":1,"tx":"rbxassetid://109931450760085","m":"rbxassetid://84463474468256","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[-0.5692874789237976,-8.545125961303711,-0.27633750438690188,1,0,0,0,1,0,0,0,1],"n":"FootL"},{"tr":0,"s":[1.102767825126648,2.362236499786377,1.1091501712799073],"mat":"Plastic","ch":1,"tx":"rbxassetid://138776896778876","m":"rbxassetid://86620190867366","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[0.5859000086784363,-7.586700916290283,0.14797499775886537,1,0,0,0,1,0,0,0,1],"n":"ShinR"},{"tr":0,"s":[2.7130606174468996,2.9548656940460207,2.5542192459106447],"mat":"Plastic","ch":1,"tx":"rbxassetid://91505770344283","m":"rbxassetid://134483228547952","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[-0.0000374913215637207,-2.9341135025024416,-0.12753751873970033,1,0,0,0,1,0,0,0,1],"n":"Torso"},{"tr":0,"s":[1.7182002067565919,0.9683113098144531,1.3214293718338013],"mat":"Plastic","ch":1,"tx":"rbxassetid://74621068366689","m":"rbxassetid://107400843593817","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[-0.009749993681907654,-1.3597888946533204,-0.38778746128082278,1,0,0,0,1,0,0,0,1],"n":"Jaw"},{"tr":0,"s":[1.3895297050476075,0.9560674428939819,0.9557305574417114],"mat":"Plastic","ch":1,"tx":"rbxassetid://85353944173807","m":"rbxassetid://90260311975208","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[-3.3730499744415285,-1.9705514907836915,0.19694998860359193,1,0,0,0,1,0,0,0,1],"n":"LowerArmL"},{"tr":0,"s":[1.5788302421569825,1.0127595663070679,1.0118062496185303],"mat":"Plastic","ch":1,"tx":"rbxassetid://83699099005308","m":"rbxassetid://91091547758018","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[1.9344375133514405,-1.9977383613586426,0.2047874927520752,1,0,0,0,1,0,0,0,1],"n":"UpperArmR"},{"tr":0,"s":[1.544917345046997,0.6610704064369202,1.878680944442749],"mat":"Plastic","ch":1,"tx":"rbxassetid://80851840612611","m":"rbxassetid://124038925279887","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[4.770787239074707,-2.0394392013549806,-0.3128250241279602,1,0,0,0,1,0,0,0,1],"n":"HandR"},{"tr":0,"s":[1.1018513441085816,2.3629326820373537,1.1073215007781983],"mat":"Plastic","ch":1,"tx":"rbxassetid://107020643853181","m":"rbxassetid://138588318448986","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[-0.5912625193595886,-7.5876383781433109,0.140174999833107,1,0,0,0,1,0,0,0,1],"n":"ShinL"},{"tr":0,"s":[1.1708791255950928,2.5494258403778078,1.2077900171279908],"mat":"Plastic","ch":1,"tx":"rbxassetid://98347592612740","m":"rbxassetid://111045735831651","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[0.6368998885154724,-5.608125686645508,0.1910250037908554,1,0,0,0,1,0,0,0,1],"n":"ThighR"},{"tr":0,"s":[1.9109880924224854,0.7716139554977417,1.96305513381958],"mat":"Plastic","ch":1,"tx":"rbxassetid://126671146341780","m":"rbxassetid://107890146897259","c":[0.6745098233222961,0.6352941393852234,0.6039215922355652],"cf":[0.5718375444412231,-8.545125961303711,-0.27633750438690188,1,0,0,0,1,0,0,0,1],"n":"FootR"}]]===])
local m = Instance.new("Model")
m.Name = "PrankFreddy"
for _, d in ipairs(data) do
	local p = AS:CreateMeshPartAsync(Content.fromUri(d.m))
	p.Name = d.n
	p.Size = Vector3.new(d.s[1], d.s[2], d.s[3])
	p.CFrame = CFrame.new(table.unpack(d.cf))
	p.TextureID = d.tx
	p.Color = Color3.new(d.c[1], d.c[2], d.c[3])
	p.Material = Enum.Material.Plastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = m
end
m.PrimaryPart = m:FindFirstChild("Head")
local old = RS:FindFirstChild("PrankFreddy")
if old then old:Destroy() end
m.Parent = RS
local function put(parent, name, class, src)
	local s = parent:FindFirstChild(name)
	if s and s.ClassName ~= class then s:Destroy(); s = nil end
	if not s then s = Instance.new(class); s.Name = name end
	s.Source = src
	s.Parent = parent
end
put(RS, "PrankConfig", "ModuleScript", [===[--!strict
-- PrankConfig (shared, Lobby + Nights 1-3). u88 (9 Dec 2026, reesesbowls): the fake jumpscare developer products.
-- Cosmetic only: the buyer's purchase plays Freddy's jumpscare to everyone else in the server; nobody is hurt.
return {
	TEAM = 3742291707, TEAM_PRICE = 25,     -- "Fake Jumpscare Teammates": sold in Nights 1-3 (the whole crew, dead/spectating too)
	LOBBY = 3742291736, LOBBY_PRICE = 49,   -- "Jumpscare Lobby": sold in the Lobby (everyone in that Lobby server)
	LOBBY_PLACE = 105872289367070,          -- PlaceId that shows the Lobby product; every other place shows TEAM
	BUTTON_Y = 0,                           -- buy button: right edge, this many px below the screen's vertical centre
}
]===])
put(SSS, "PrankJumpscare", "Script", [===[--!strict
-- PrankJumpscare (server, Lobby + Nights 1-3). u88 (9 Dec 2026, reesesbowls): two developer products that play a FAKE
-- Freddy jumpscare to everyone else in this server. Cosmetic only: no damage, no death, no state change.
--   PrankConfig.TEAM  "Fake Jumpscare Teammates" 25 R$ (bought in a night: the whole crew, dead/spectating players too)
--   PrankConfig.LOBBY "Jumpscare Lobby"          49 R$ (bought in the Lobby: everyone in the Lobby server)
-- This place's ONE ProcessReceipt (ShopService in the Lobby, NightProducts in nights) forwards product ids it doesn't own to
-- ServerStorage.PrankReceipt:Invoke(receipt) -> ProductPurchaseDecision. Either id is honoured in any place, so a receipt
-- Roblox retries after a teleport still does its job.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local C = require(RS:WaitForChild("PrankConfig")) :: any

local remote = RS:FindFirstChild("PrankJumpscare") :: RemoteEvent?
if not remote then
	local r = Instance.new("RemoteEvent")
	r.Name = "PrankJumpscare"
	r.Parent = RS
	remote = r
end
local re = remote :: RemoteEvent

local bf = SS:FindFirstChild("PrankReceipt") :: BindableFunction?
if not bf then
	local b = Instance.new("BindableFunction")
	b.Name = "PrankReceipt"
	b.Parent = SS
	bf = b
end

local handled: { [string]: boolean } = {}
local function scareEveryoneBut(buyer: Player): number
	local n = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= buyer then
			re:FireClient(p, "scare", buyer.DisplayName)
			n += 1
		end
	end
	re:FireClient(buyer, "sent", n)
	return n
end

(bf :: BindableFunction).OnInvoke = function(r: any)
	if type(r) ~= "table" or (r.ProductId ~= C.TEAM and r.ProductId ~= C.LOBBY) then
		return Enum.ProductPurchaseDecision.NotProcessedYet       -- not ours
	end
	local id = tostring(r.PurchaseId)
	if handled[id] then return Enum.ProductPurchaseDecision.PurchaseGranted end
	local buyer = Players:GetPlayerByUserId(r.PlayerId)
	if not buyer then return Enum.ProductPurchaseDecision.NotProcessedYet end
	handled[id] = true
	scareEveryoneBut(buyer)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
]===])
put(SPS, "PrankJumpscareClient", "LocalScript", [===[-- PrankJumpscareClient (client, Lobby + Nights 1-3). u88 (9 Dec 2026, reesesbowls).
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
]===])
return "installed PrankFreddy (" .. #m:GetChildren() .. " parts) + 3 scripts in place " .. game.PlaceId

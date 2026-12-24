-- StoryWatch (client, Story). u241: a developer who came in with WATCH from the lobby's dev menu. The camera stands behind one player of the
-- crew (drag to turn, wheel to zoom), Q and E or the buttons change who. Films and Sam's lines still play, the game's own HUD is put away.
-- Everybody else leaves this script at once. Server: StoryServer.Watch.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local me = Players.LocalPlayer
local t0 = os.clock()
while not me:GetAttribute("Watcher") do
	if me.Character or os.clock() - t0 > 60 then return end
	task.wait(0.25)
end
local re = ReplicatedStorage:WaitForChild("StoryWatchCommand")
local UI = require(ReplicatedStorage:WaitForChild("DevUI"))
local client = ReplicatedStorage:WaitForChild("Story"):WaitForChild("Client")
local Cutscenes = require(client:WaitForChild("CutscenePlayer"))
local make = UI.make
local touch = UIS.TouchEnabled

local gui = make("ScreenGui", { Name = "StoryWatch", ResetOnSpawn = false, DisplayOrder = 70 }, me:WaitForChild("PlayerGui"))
local bar = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.fromOffset(touch and 480 or 520, 52), BackgroundColor3 = UI.INK, BackgroundTransparency = 0.08, BorderSizePixel = 0 }, gui)
make("UICorner", { CornerRadius = UDim.new(0, 12) }, bar)
make("UIStroke", { Color = UI.CYAN, Thickness = 1.5, Transparency = 0.3 }, bar)
make("TextLabel", { Position = UDim2.fromOffset(16, 7), Size = UDim2.new(1, -240, 0, 14), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = UI.CYAN, TextXAlignment = Enum.TextXAlignment.Left, Text = "WATCHING, NOBODY SEES YOU" }, bar)
local name = make("TextLabel", { Position = UDim2.fromOffset(16, 23), Size = UDim2.new(1, -240, 0, 20), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = UI.WHITE, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "" }, bar)
local function button(x, w, text, fn)
	local b = make("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(w, touch and 40 or 32), BackgroundColor3 = UI.PANEL, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = UI.WHITE, Text = text }, bar)
	make("UICorner", { CornerRadius = UDim.new(0, 7) }, b)
	b.Activated:Connect(fn)
end

local at = nil -- the player we look at
local function crew()
	local list = {}
	for _, p in Players:GetPlayers() do if p ~= me and not p:GetAttribute("Watcher") then table.insert(list, p) end end
	table.sort(list, function(a, b) return a.UserId < b.UserId end)
	return list
end
local function look(p)
	at = p
	re:FireServer("look", p and p.UserId or 0)
end
local function step(by)
	local list = crew()
	if #list == 0 then look(nil) return end
	look(list[((table.find(list, at) or 0) + by - 1) % #list + 1])
end
button(-12, 70, "LOBBY", function() re:FireServer("lobby") end)
button(-90, 60, touch and ">" or "E  >", function() step(1) end)
button(-158, 60, touch and "<" or "<  Q", function() step(-1) end)
UIS.InputBegan:Connect(function(input, typed)
	if typed then return end
	if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonR1 then step(1)
	elseif input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonL1 then step(-1) end
end)

-- no hands, no torch: these scripts draw what somebody with a body holds
for _, n in { "Flashlight", "ViewmodelHands" } do
	local s = me:WaitForChild("PlayerScripts"):FindFirstChild(n)
	if s and s:IsA("LocalScript") then s.Enabled = false end
end
task.wait()
for _, n in { "FlashlightViewmodel", "u123Hands" } do
	local x = workspace.CurrentCamera:FindFirstChild(n)
	if x then x:Destroy() end
end
for _, n in { "LocalFlashlight", "FlashlightHandLight" } do
	for _, l in workspace:FindFirstChild(n) and workspace[n]:GetDescendants() or {} do if l:IsA("Light") then l.Enabled = false end end
end

-- the game's own HUD belongs to somebody who plays
local huds = {}
for _, n in { "StoryHud", "ChapterHud", "InventoryUI", "JobHands", "NotebookUI" } do
	local ok, m = pcall(function() return require(client:WaitForChild(n)) end)
	if ok and type(m) == "table" and m.setVisible then table.insert(huds, m) end
end
RunService:BindToRenderStep("StoryWatch", Enum.RenderPriority.Camera.Value - 1, function()
	local cam = workspace.CurrentCamera
	gui.Enabled = not Cutscenes.active
	if Cutscenes.active then return end
	me.CameraMode, me.CameraMinZoomDistance, me.CameraMaxZoomDistance = Enum.CameraMode.Classic, 4, 14
	local hum = at and at.Character and at.Character:FindFirstChildOfClass("Humanoid")
	if hum and cam.CameraSubject ~= hum then cam.CameraSubject = hum end
	if cam.CameraType ~= Enum.CameraType.Custom then cam.CameraType = Enum.CameraType.Custom end
	UIS.MouseIconEnabled = true
end)
local Death = require(client:WaitForChild("DeathUI")) -- a chapter that starts over goes black for everybody; a new body lifts it, and we never get one
local deathGui, lifted = nil, false
while true do
	if not at or at.Parent ~= Players then step(1) end
	local hum = at and at.Character and at.Character:FindFirstChildOfClass("Humanoid")
	deathGui = deathGui or me.PlayerGui:FindFirstChild("StoryDeath")
	if not (deathGui and deathGui.Enabled) then lifted = false
	elseif not lifted and hum and hum.Health > 0 then lifted = true Death.close() end
	name.Text = not at and "everybody has left" or at.DisplayName .. (hum and hum.Health <= 0 and "  (down)" or "")
	if not Cutscenes.active then for _, m in huds do pcall(m.setVisible, false) end end
	task.wait(0.4)
end

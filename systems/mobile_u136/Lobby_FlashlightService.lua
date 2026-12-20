--!strict
-- MIRROR of Lobby ServerScriptService.FlashlightService after u136 (Lobby v532, 20 Dec 2026). Studio is the source of truth.
-- FlashlightService (server, lobby). Every player gets the torch (ServerStorage.FlashlightTool) and holds it out on spawn.
-- Toggling goes through the server so everyone sees each other's beams: the client only ASKS (F key or click);
-- the server checks the torch is really in that player's hand and rate-limits before flipping it.
-- The light takes the player's equipped beam colour (the server-written Beam attribute, see MonetizationService).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local M = require(RS:WaitForChild("Monetization"))

local TEMPLATE = SS:WaitForChild("FlashlightTool") :: Tool
local remotes = RS:FindFirstChild("LobbyRemotes") or Instance.new("Folder")
remotes.Name = "LobbyRemotes"; remotes.Parent = RS
local toggleRE: RemoteEvent = (remotes:FindFirstChild("ToggleFlashlight") :: RemoteEvent?) or Instance.new("RemoteEvent")
toggleRE.Name = "ToggleFlashlight"
toggleRE.Parent = remotes

local COOLDOWN = 0.2
local lastToggle: { [Player]: number } = {}

-- paints a light with the beam colour, or back to the colour it was built with
local function tint(light: Light, color: Color3?)
	local base = light:GetAttribute("Base") :: Color3?
	if not base then base = light.Color; light:SetAttribute("Base", base) end
	light.Color = color or base :: Color3
end

-- u136 (20 Dec 2026, Hannah: "make sure that flashlight skins show in the lobby"). The Lobby torch was always the basic
-- one. Now the equipped skin (player attribute FlashSkin, M.FlashSkins[key].template in ReplicatedStorage) is welded onto
-- the tool on the SERVER, so you and everyone else see it; the basic torch parts go invisible (its lights stay, so the beam
-- still comes out of the hand). Template parts with BeamGlow = true (Lantern: Glass, Glow, Runes; Xmas: Star, StarCore)
-- glow Neon in the beam colour while the torch is on and take their OffColor / OffMaterial / OffT look when off, the same
-- rule as ReplicatedStorage.SkinGlow in the nights (u136 skin glow). Grip: the template's own Handle part if it has one
-- (the Lantern hangs from its ring), otherwise its Body (PrimaryPart).
local BASIC_PARTS = { "Handle", "Lens", "Led" }
local function skinKey(player: Player): string?
	local k = player:GetAttribute("FlashSkin") :: string?
	local s = k and M.FlashSkins and M.FlashSkins[k]
	return if s and s.template and RS:FindFirstChild(s.template) then k else nil
end
local function buildSkin(tool: Tool, player: Player)
	local want = skinKey(player)
	if (tool:GetAttribute("SkinKey") :: string?) == want then return end
	tool:SetAttribute("SkinKey", want)
	local old = tool:FindFirstChild("Skin")
	if old then old:Destroy() end
	for _, n in ipairs(BASIC_PARTS) do
		local p = tool:FindFirstChild(n) :: BasePart?
		if p then
			if p:GetAttribute("BaseT") == nil then p:SetAttribute("BaseT", p.Transparency) end
			p.Transparency = if want then 1 else p:GetAttribute("BaseT") :: number
		end
	end
	local handle = tool:FindFirstChild("Handle") :: BasePart?
	if not (want and handle) then return end
	local src = RS:FindFirstChild(M.FlashSkins[want].template) :: Model
	local m = src:Clone()
	m.Name = "Skin"
	local grip = (m:FindFirstChild("Handle") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")) :: BasePart
	-- same orientation as the basic torch (front = -Z), grip point on the torch's centre
	local pivotToGrip = m:GetPivot():ToObjectSpace(CFrame.new(grip.Position) * m:GetPivot().Rotation)
	m:PivotTo(handle.CFrame * pivotToGrip:Inverse())
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = false; d.CanCollide = false; d.CanTouch = false; d.CanQuery = false; d.Massless = true
			local w = Instance.new("WeldConstraint"); w.Part0 = handle; w.Part1 = d; w.Parent = d
		elseif d:IsA("Script") or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	m.Parent = tool
end
local function skinGlow(tool: Tool, on: boolean, color: Color3)
	local m = tool:FindFirstChild("Skin")
	if not m then return end
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p:GetAttribute("BeamGlow") then
			if on then
				p.Material = Enum.Material.Neon; p.Color = color; p.Transparency = (p:GetAttribute("OnT") :: number?) or 0
			else
				local om = p:GetAttribute("OffMaterial")
				local ok, mat = pcall(function() return if typeof(om) == "EnumItem" then om else (Enum.Material :: any)[om or "SmoothPlastic"] end)
				p.Material = if ok and mat then mat else Enum.Material.SmoothPlastic
				p.Color = (p:GetAttribute("OffColor") :: Color3?) or Color3.fromRGB(60, 54, 46)
				p.Transparency = (p:GetAttribute("OffT") :: number?) or 0
			end
		end
	end
end

local function apply(tool: Tool, player: Player)
	local key = player:GetAttribute("Beam") :: string?
	local cosmetic = key and M.Beams[key]
	local color = cosmetic and cosmetic.color or nil
	local on = tool:GetAttribute("On") == true
	local handle = tool:FindFirstChild("Handle")
	local lens = tool:FindFirstChild("Lens") :: BasePart?
	local led = tool:FindFirstChild("Led") :: BasePart?
	buildSkin(tool, player)   -- u136
	local skinned = tool:FindFirstChild("Skin") ~= nil
	local beamColor: Color3 = Color3.fromRGB(255, 244, 214)
	if handle then
		local beam = handle:FindFirstChild("Beam", true) :: SpotLight?   -- under Handle.BeamAim (tilted down)
		if beam then beam.Enabled = on; tint(beam, color); beamColor = beam.Color end
	end
	skinGlow(tool, on, beamColor)   -- u136
	if lens then
		lens.Transparency = if skinned then 1 elseif on then 0.15 else 0.7
		lens.Material = on and Enum.Material.Neon or Enum.Material.Glass
		local glow = lens:FindFirstChild("Glow") :: PointLight?
		if glow then glow.Enabled = on; tint(glow, color) end
	end
	if led and not skinned then
		led.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
		led.Color = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(70, 66, 60)
	end
end

local function give(player: Player, char: Model)
	local backpack = player:WaitForChild("Backpack", 10)
	if not backpack or backpack:FindFirstChild("Flashlight") or char:FindFirstChild("Flashlight") then return end
	local tool = TEMPLATE:Clone()
	tool.Name = "Flashlight"
	apply(tool, player)
	tool.Parent = backpack
	local hum = char:WaitForChild("Humanoid", 10) :: Humanoid?
	if hum then
		task.wait(0.5)                              -- let the Animate script start so the hold pose plays
		if tool.Parent == backpack then hum:EquipTool(tool) end
	end
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function(char) give(player, char) end)
	if player.Character then task.spawn(give, player, player.Character) end
	player:GetAttributeChangedSignal("Beam"):Connect(function()   -- equipped another beam: recolour the torch, held or not
		local char = player.Character
		local backpack = player:FindFirstChild("Backpack")
		local tool = (char and char:FindFirstChild("Flashlight")) or (backpack and backpack:FindFirstChild("Flashlight"))
		if tool and tool:IsA("Tool") then apply(tool, player) end
	end)
	player:GetAttributeChangedSignal("FlashSkin"):Connect(function()   -- u136: equipped another skin: swap the model, held or not
		local char = player.Character
		local backpack = player:FindFirstChild("Backpack")
		local tool = (char and char:FindFirstChild("Flashlight")) or (backpack and backpack:FindFirstChild("Flashlight"))
		if tool and tool:IsA("Tool") then apply(tool, player) end
	end)
end
for _, p in ipairs(Players:GetPlayers()) do onPlayer(p) end
Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(function(p) lastToggle[p] = nil end)

toggleRE.OnServerEvent:Connect(function(player)
	local now = os.clock()
	if now - (lastToggle[player] or 0) < COOLDOWN then return end
	lastToggle[player] = now
	local char = player.Character
	local tool = char and char:FindFirstChild("Flashlight")   -- must be held, not just in the backpack
	if not (tool and tool:IsA("Tool")) then return end
	tool:SetAttribute("On", not (tool:GetAttribute("On") == true))
	apply(tool, player)
end)

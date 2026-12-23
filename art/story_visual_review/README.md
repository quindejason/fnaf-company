# Story visual changes, S26

Studio is authoritative. These are reference copies for review. See systems/story_mode/S26-visual-review.md for tests and rollback locations. The excerpts depend on surrounding locals.

## Story.Client.ScareOverlay

```lua
-- Hide only the game-owned overlays during the close-up. Touch scripts keep their state.
local gui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local depth, masks, columns = 0, {}, {}
return function(seconds)
	depth += 1
	if depth == 1 then
		for _, name in {"StoryInventory", "SprintButton", "BuddyTouch"} do
			local panel = gui:FindFirstChild(name)
			if panel then
				for _, item in panel:GetChildren() do
					if item:IsA("GuiObject") then
						if item:FindFirstChildOfClass("UIScale") then
							columns[item] = item.Visible
							item.Visible = false
						else
							local scale = Instance.new("UIScale")
							scale.Name, scale.Scale, scale.Parent = "ScareMask", 0, item
							table.insert(masks, scale)
						end
					end
				end
			end
		end
	end
	task.delay(seconds, function()
		depth -= 1
		if depth > 0 then return end
		for _, scale in masks do scale:Destroy() end
		for item, visible in columns do if item.Parent then item.Visible = visible end end
		table.clear(masks)
		table.clear(columns)
	end)
end
```

## ChapterHud excerpt

```lua
-- A narrow dark rim, warm inner falloff and softer top and bottom. Keep the centre clear.
local rim = ColorSequence.new(Color3.fromRGB(61, 4, 12), Color3.fromRGB(167, 27, 15))
local key = NumberSequenceKeypoint.new
for i, e in {
	{ 0, 0, 0.19, 1, 0 }, { 0.81, 0, 0.19, 1, 180 },
	{ 0, 0, 1, 0.115, 90 }, { 0, 0.885, 1, 0.115, 270 },
} do
	local fr = make("Frame", { Position = UDim2.fromScale(e[1], e[2]), Size = UDim2.fromScale(e[3], e[4]), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 0, BackgroundTransparency = 1 }, edge)
	local weight = i <= 2 and 1 or 0.48
	make("UIGradient", { Rotation = e[5], Color = rim, Transparency = NumberSequence.new({
		key(0, 1 - weight), key(0.22, 1 - weight * 0.72), key(0.6, 1 - weight * 0.19), key(1, 1)
	}) }, fr)
	edges[i] = fr
end
```

## StoryJumpscare excerpt

```lua
-- Rigs disagree on forward. Use the pupil midpoint where available.
	local forward = cam.CFrame.Position - head.Position
	local eyes = if model.Name == "Freddy" then loc:FindFirstChild("HorrorSetup") else model
	local left = eyes and eyes:FindFirstChild("PupilL")
	local right = eyes and eyes:FindFirstChild("PupilR")
	if left and right and left:IsA("BasePart") and right:IsA("BasePart") then
		local offset = (left.Position + right.Position) * 0.5 - head.Position
		if offset.Magnitude < 3 and Vector3.new(offset.X, 0, offset.Z).Magnitude > 0.12 then forward = offset end
	end
	local flat = forward * Vector3.new(1, 0, 1)
	local dir = flat.Magnitude > 0.1 and flat.Unit or Vector3.new(0, 0, -1)
	dir = bestDir(model, head.Position, dir)
	cam.CameraType = Enum.CameraType.Scriptable
	gui.Enabled = true
	static.Visible = false
	-- Keep the scare clear of first-person gear and the objective panels.
	require(RS.Story.Client.ScareOverlay)(SCARE_TIME)
	local hidden: {ScreenGui} = {}
	local parts: {[BasePart]: number} = {}
	for _, name in {"StoryChapterHud", "StoryNotebookButton"} do
		local ui = player.PlayerGui:FindFirstChild(name)
		if ui and ui:IsA("ScreenGui") and ui.Enabled then
			table.insert(hidden, ui)
			ui.Enabled = false
		end
	end
	for _, name in {"FlashlightViewmodel", "TaserViewmodel"} do
		local vm = cam:FindFirstChild(name)
		if vm then
			for _, part in vm:GetDescendants() do
				if part:IsA("BasePart") then parts[part] = part.LocalTransparencyModifier end
			end
		end
	end
	local function mask()

		for part in parts do part.LocalTransparencyModifier = 1 end
		for _, ui in hidden do ui.Enabled = false end
	end
	mask()
	RunService:BindToRenderStep("StoryScareMask", Enum.RenderPriority.Last.Value, mask)
	local restored = false
	local function restore()
		if restored then return end
		restored = true

		RunService:UnbindFromRenderStep("StoryScareMask")
		for part, value in parts do if part.Parent then part.LocalTransparencyModifier = value end end
		for _, ui in hidden do if ui.Parent then ui.Enabled = true end end
	end
	task.delay(SCARE_TIME, restore) -- static covers the transition before respawn
```

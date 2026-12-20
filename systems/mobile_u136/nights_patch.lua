-- u136 nights patch (20 Dec 2026, Hannah's mobile pass). Run in Edit in Night 1, 2, 3 or 4. Idempotent: skips what is done.
-- 1) ReplicatedStorage.TouchLayout: new "buddy" slot.  2) N4ItemsClient: Freddle Buddy phone button instead of the prompt.
-- 3) HUD: on touch the CARRY slot row ends left of WHISTLE (it sat under CROUCH / WHISTLE on 667x375 and 844x390 phones).
-- Night 3 was patched by hand first (v229); this file is the same change as plain find/replace.
local RS = game:GetService("ReplicatedStorage")
local SP = game:GetService("StarterPlayer").StarterPlayerScripts
local SS = game:GetService("ServerStorage")
local out = {}
local bk = SS:FindFirstChild("Backup_u136_Mobile") or Instance.new("Folder")
bk.Name = "Backup_u136_Mobile"; bk.Parent = SS
local function backup(s: Instance)
	if not bk:FindFirstChild(s.Name) then local c = s:Clone(); if c:IsA("BaseScript") then c.Disabled = true end; c.Parent = bk end
end
local function rep(s: LuaSourceContainer, old: string, new: string, tag: string)
	local src = (s :: any).Source
	if src:find(tag, 1, true) then table.insert(out, s.Name .. ": already (" .. tag .. ")"); return end
	local a, b = src:find(old, 1, true)
	if not a then table.insert(out, s.Name .. ": MISSING anchor for " .. tag); return end
	if src:find(old, b + 1, true) then table.insert(out, s.Name .. ": anchor not unique for " .. tag); return end
	(s :: any).Source = src:sub(1, a - 1) .. new .. src:sub(b + 1)
	table.insert(out, s.Name .. ": ok " .. tag)
end

-- 1) TouchLayout
local TL = RS:FindFirstChild("TouchLayout")
if TL then
	backup(TL)
	rep(TL, [[	whistle = { x = -6.3, y = 0.75, d = 1.2 },   -- u115: left of CROUCH (DROP SCRAP shares "drop": it hides while a body is carried)
]], [[	whistle = { x = -6.3, y = 0.75, d = 1.2 },   -- u115: left of CROUCH (DROP SCRAP shares "drop": it hides while a body is carried)
	buddy = { x = -4.3, y = -3.3, d = 1.4 },   -- u136: Freddle Buddy PICK UP / PUT DOWN (N4ItemsClient), above SWITCH, up-left of USE
]], "buddy = {")
end

-- 2) N4ItemsClient
local N4 = SP:FindFirstChild("N4ItemsClient")
if N4 then
	backup(N4)
	rep(N4, "local setHeld: (boolean) -> ()\nlocal function syncBuddy(plr: Player)", [[local setHeld: (boolean) -> ()
-- u136 (20 Dec 2026, Hannah: "pick up of freddle on mobile ... gets in the middle of ur screen and even after clicking it the
-- button stays in the middle of ur screen"). On a phone a ProximityPrompt is a tap target drawn ON the Buddy, and while you
-- held it the prompt stayed on as "Put down" on a Buddy that sits right in front of your first-person camera, so it was
-- stuck in the middle of the screen. Touch-only players now get no prompt at all: a round PICK UP / PUT DOWN button in the
-- "buddy" slot of ReplicatedStorage.TouchLayout (right thumb, above SWITCH), shown only when your Buddy is within reach or
-- in your arm. Keyboard and gamepad keep the B / d-pad-down prompt.
local buddyTouch = (function()
	local tl = RS:FindFirstChild("TouchLayout")
	if tl then return (require(tl) :: any).touch == true end
	local u = game:GetService("UserInputService")
	return (u.TouchEnabled and not u.KeyboardEnabled) or workspace:GetAttribute("DevTouchUI") == true
end)()
-- the Buddy keeps to a ring 8-24 studs out (u126), so the phone button works from anywhere in that ring (it scoops up into your arm)
local BUDDY_REACH = 26
local function syncBuddy(plr: Player)]], "local buddyTouch =")
	rep(N4, "\t\tpp.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow; pp.MaxActivationDistance = 8; pp.Parent = body\n",
		"\t\tpp.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow; pp.MaxActivationDistance = 12; pp.Parent = body   -- u136: 8 was inside the Buddy's 8-stud no-go ring, so it trotted off first\n\t\tpp.Enabled = not buddyTouch   -- u136: phones use the BuddyTouch button instead\n",
		"pp.Enabled = not buddyTouch")
	rep(N4, "\t-- on touch screens the prompt stays up while held, as \"Put down\"; with a mouse, left click sets it down\n\tif b.prompt then\n\t\tb.prompt.Enabled = not on or UIS.TouchEnabled\n",
		"\t-- u136: with a mouse, left click sets it down (the prompt hides while held); phones use the BuddyTouch button\n\tif b.prompt then\n\t\tb.prompt.Enabled = not on and not buddyTouch\n",
		"b.prompt.Enabled = not on and not buddyTouch")
	rep(N4, "me:GetAttributeChangedSignal(\"Hiding\"):Connect(function() if me:GetAttribute(\"Hiding\") then setHeld(false) end end)", [[me:GetAttributeChangedSignal("Hiding"):Connect(function() if me:GetAttribute("Hiding") then setHeld(false) end end)
-- u136: the phone button (see buddyTouch above). Same look as CombatClient's USE / SWITCH buttons.
if buddyTouch then task.spawn(function()
	local tlm = RS:FindFirstChild("TouchLayout")
	local okTL, TL = false, nil
	if tlm then okTL, TL = pcall(require, tlm) end
	local sg = Instance.new("ScreenGui")
	sg.Name = "BuddyTouch"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 4
	sg.Parent = me:WaitForChild("PlayerGui")
	local bt = Instance.new("TextButton")
	bt.Name = "BuddyButton"; bt.Visible = false; bt.AutoButtonColor = true
	bt.BackgroundColor3 = Color3.fromRGB(11, 13, 17); bt.BackgroundTransparency = 0.25
	bt.Font = Enum.Font.GothamBold; bt.TextSize = 10; bt.TextWrapped = true; bt.TextColor3 = Color3.fromRGB(255, 232, 190)
	bt.Text = "PICK UP\nBUDDY"
	local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(1, 0); cr.Parent = bt
	local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(255, 232, 190); st.Transparency = 0.55
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.Parent = bt
	bt.Parent = sg
	if okTL and TL and TL.place and pcall(TL.rect, "buddy") then
		TL.place(bt, "buddy")
	else
		bt.AnchorPoint = Vector2.new(0.5, 0.5); bt.Size = UDim2.fromOffset(52, 52); bt.Position = UDim2.new(1, -170, 1, -170)
	end
	bt.Activated:Connect(function()
		local b = buddies[me]
		if b then setHeld(not b.held) end
	end)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt; if acc < 0.1 then return end; acc = 0
		local b = buddies[me]
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		local show = false
		if b and root and hum and hum.Health > 0 and not me:GetAttribute("Spectating") then
			show = b.held or (not me:GetAttribute("Hiding") and (b.pos - root.Position).Magnitude <= BUDDY_REACH)
		end
		bt.Visible = show
		if show then bt.Text = if b and b.held then "PUT\nDOWN" else "PICK UP\nBUDDY" end
	end)
end) end]], "-- u136: the phone button")
end

-- 3) HUD carry slots
local HUD = SP:FindFirstChild("HUD")
if HUD then
	backup(HUD)
	rep(HUD, "local hints, VIT_H -- set below; relayout positions the hint column above the vitals panel\n",
		"local hints, VIT_H -- set below; relayout positions the hint column above the vitals panel\nlocal fitCarry: (() -> ())? = nil   -- u136: phones, set below\n",
		"local fitCarry:")
	rep(HUD, "\tif hints then hints.Position = UDim2.new(0, 0, 1, -math.floor((VIT_H + 12) * S)) end\nend",
		"\tif hints then hints.Position = UDim2.new(0, 0, 1, -math.floor((VIT_H + 12) * S)) end\n\tif fitCarry then fitCarry() end\nend",
		"\tif fitCarry then fitCarry() end\nend")
	rep(HUD, "\tfb.Parent = gui\n\tTouchLayout.place(fb, \"flashlight\")\nend\n", [[	fb.Parent = gui
	TouchLayout.place(fb, "flashlight")
	-- u136 (20 Dec 2026, Hannah: "full check of mobile UI"): on a 667x375 or 844x390 phone the centred CARRY slots sat
	-- under the CROUCH and WHISTLE buttons. On touch the slot row now ends 10 px left of WHISTLE and starts no further left
	-- than 27% of the screen (the thumbstick's corner), shrinking (never below 0.55) to fit between the two.
	local carryScale = carry:FindFirstChildOfClass("UIScale")
	fitCarry = function()
		if not carryScale then return end
		local area = gui.AbsoluteSize
		if area.X < 10 then return end
		local wc, wr = TouchLayout.rect("whistle", area)
		local right = wc.X - wr / 2 - 10
		local left = area.X * 0.27
		local k = math.clamp((right - left) / 352, 0.55, S)
		carryScale.Scale = k
		carry.AnchorPoint = Vector2.new(1, 1)
		-- the 400-wide carry frame centres a 352-wide slot row, so its right edge is 24 px (scaled) past the last slot
		carry.Position = UDim2.new(0, math.floor(right + 24 * k - root.AbsolutePosition.X - pad.PaddingLeft.Offset), 1, 0)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if fitCarry then fitCarry() end end)
	task.defer(function() if fitCarry then fitCarry() end end)
end
]], "fitCarry = function()")
end
return table.concat(out, "\n")

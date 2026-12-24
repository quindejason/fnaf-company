return {
{ at = "SP", name = "GoldenFreddyClient",
	{ [[local Animator = require(RS:WaitForChild("GoldenFreddyAnimator"))]], [[local Animator = require(RS:WaitForChild("GoldenFreddyAnimator"))
-- u250 (Brady): he can also be Shadow Freddy (Q: vanish) or Glamrock Freddy (on the crew's side: seen from behind, E: punch).
-- GlamrockAllyClient draws Glamrock; this script is the player's camera, buttons and HUD for all three.
local K = require(RS:WaitForChild("KnockoutItems"))
local function kindOf(char: Instance?): string return (char and char:GetAttribute("GF_Kind")) or "golden" end]] },
	-- the vanish: only the eyes stay
	{ [[		-- stun: sparks + buzz
		if r.sparks]], [[		-- u250: Shadow Freddy vanished: the body fades out, the eyes stay, his steps go quiet
		local left = ((char:GetAttribute("GF_VanishUntil") :: number?) or 0) - now()
		local want = left > 0 and 1 or 0
		r.gone = (r.gone or 0) + (want - (r.gone or 0)) * (1 - math.exp(-(want == 1 and 7 or 12) * dt))
		if want ~= (r.goneWant or 0) then
			r.goneWant = want
			vanishPuff(hrpOf(char), want == 1)
		end
		if r.gone > 0.01 or r.faded then
			r.faded = r.gone > 0.01
			local mine = char == player.Character
			local v = r.faded and r.gone * (mine and 0.7 or 0.985) or 0
			for _, d in ipairs(char:GetChildren()) do
				if d:IsA("BasePart") and d.Name ~= "EyeGlowL" and d.Name ~= "EyeGlowR" and not (mine and HIDE_OWN[d.Name]) then d.LocalTransparencyModifier = v end
			end
			r.step.Volume = r.step.Volume * (1 - 0.6 * r.gone)
			r.servo.Volume = r.servo.Volume * (1 - 0.8 * r.gone)
		end
		-- stun: sparks + buzz
		if r.sparks]] },
	{ [[-- per-frame sounds / effects for every GF]], [[local HIDE_OWN = { Head = true, Jaw = true, EyeGlowL = true, EyeGlowR = true }   -- his own head, on his own screen
local function hrpOf(char: Instance): BasePart? return char:FindFirstChild("HumanoidRootPart") :: BasePart? end
local function vanishPuff(hrp: BasePart?, going: boolean)   -- u250: a sheet of dark smoke sucked in (going) or thrown off (back)
	if not hrp then return end
	local a = Instance.new("Attachment"); a.Parent = hrp
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Color = ColorSequence.new(Color3.fromRGB(96, 40, 160), Color3.fromRGB(14, 6, 26))
	e.LightInfluence = 0.2; e.Rate = 0; e.Lifetime = NumberRange.new(0.5, 0.9)
	e.Size = NumberSequence.new(going and 5 or 2.5, going and 0.5 or 7)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	e.Speed = going and NumberRange.new(1, 2) or NumberRange.new(9, 14); e.SpreadAngle = Vector2.new(180, 180); e.Drag = 5
	e.RotSpeed = NumberRange.new(-60, 60); e.Rotation = NumberRange.new(0, 360)
	e.Parent = a; e:Emit(going and 9 or 14)
	local s = Instance.new("Sound"); s.SoundId = "rbxassetid://118114948474571"; s.Volume = 0.8; s.PlaybackSpeed = going and 0.55 or 0.75
	s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = 10; s.RollOffMaxDistance = 80; s.Parent = a; s:Play()
	game:GetService("Debris"):AddItem(a, 2.5)
end

-- per-frame sounds / effects for every GF]] },
	{ [[-- parts of his own body hidden on his own screen (camera sits just in front of the eyes)
local HIDE_OWN = { Head = true, Jaw = true, EyeGlowL = true, EyeGlowR = true }
]], "" },
	{ [[chip("help", "H", "HELP", 6)]], [[chip("vanish", "Q", "VANISH", 2)   -- u250: Shadow Freddy
chip("help", "H", "HELP", 6)]] },
	{ [[for i, ln in ipairs(HELP_LINES) do]], [[-- u250: Shadow's and Glamrock's cards (the same five rows)
local HELP_KIND = {
	golden = HELP_LINES,
	shadow = {
		{ "1", "Find a survivor. You are faster than they are." },
		{ "Q", touchOnly and "Tap VANISH: only your eyes show for 5 s." or "VANISH: only your eyes show for 5 s." },
		{ "E", touchOnly and "Tap GRAB when you are back." or "GRAB them once you are back." },
		{ "F", touchOnly and "Tap FINISH: jumpscare. They die and spectate." or "FINISH: jumpscare. They die and spectate." },
		{ "!", "Tasers, grenades and shovels stun you: you drop them." },
	},
	glamrock = {
		{ "1", "Follow the marker to the nearest animatronic." },
		{ "E", touchOnly and "Tap PUNCH: it's out for 5 s." or "PUNCH: it's out for 5 s." },
		{ "2", "They can't hurt you. They can hurt your crew." },
		{ "F", touchOnly and "Tap WAVE to say hi." or "WAVE to say hi." },
		{ "!", "You can't carry scrap. Keep the crew safe." },
	},
}
local helpRows = {}
for i, ln in ipairs(HELP_LINES) do]] },
	{ [[	Faz.text({ Size = UDim2.fromScale(1, 1), Text = ln[1], FontFace = FF.PIX, TextSize = 8, TextColor3 = FC.DARK,
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 26 }, cap)
	Faz.text({]], [[	local capL = Faz.text({ Size = UDim2.fromScale(1, 1), Text = ln[1], FontFace = FF.PIX, TextSize = 8, TextColor3 = FC.DARK,
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 26 }, cap)
	helpRows[i] = { cap = capL }
	helpRows[i].txt = Faz.text({]] },
	{ [[local helpUntil = 0
]], [[local helpUntil = 0
local function setKindUI(kind: string)   -- u250: names, keys and help for the one he is
	win.title.Text = K.KINDS[kind].exe
	helpWin.title.Text = kind == "glamrock" and "PROTECT.EXE" or "HUNT.EXE"
	for i, ln in ipairs(HELP_KIND[kind] or HELP_LINES) do helpRows[i].cap.Text = ln[1]; helpRows[i].txt.Text = ln[2] end
	local ally = kind == "glamrock"
	chips.vanish.box.Visible = kind == "shadow"
	chips.drop.box.Visible = not ally
	chips.grab.txt.Text = ally and "PUNCH" or "GRAB"
	chips.finish.txt.Text = ally and "WAVE" or "FINISH"
end
]] },
	{ [[local tHelp = touchButton("HELP", "crouch")]], [[local tHelp = touchButton("HELP", "crouch")
local tVanish = touchButton("VANISH", "sprint")   -- u250: Shadow Freddy's, on the thumb spot]] },
	{ [[local function doGrab() if grabTarget then remote:FireServer("grab", grabTarget) end end
local function doFinish() remote:FireServer("finish") end]], [[local function doGrab()
	if kindOf(player.Character) == "glamrock" then remote:FireServer("punch"); return end   -- u250
	if grabTarget then remote:FireServer("grab", grabTarget) end
end
local function doFinish() remote:FireServer(kindOf(player.Character) == "glamrock" and "wave" or "finish") end
local function doVanish() if kindOf(player.Character) == "shadow" then remote:FireServer("vanish") end end]] },
	{ [[	elseif input.KeyCode == DROP_KEY or input.KeyCode == Enum.KeyCode.ButtonB then
		doDrop()]], [[	elseif input.KeyCode == DROP_KEY or input.KeyCode == Enum.KeyCode.ButtonB then
		doDrop()
	elseif input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonX then
		doVanish()]] },
	{ [[tDrop.Activated:Connect(doDrop)]], [[tDrop.Activated:Connect(doDrop)
tVanish.Activated:Connect(doVanish)]] },
	{ [[	bigTitle.Text = "GOLDEN FREDDY"; bigSub.Text = "You came back wrong. Hunt the survivors."]], [[	local info = K.KINDS[kindOf(char)]
	setKindUI(kindOf(char))
	bigTitle.Text = info.title; bigSub.Text = info.sub; bigTitle.TextColor3 = info.color
	seeLight.Color = kindOf(char) == "shadow" and Color3.fromRGB(190, 160, 255) or kindOf(char) == "glamrock" and Color3.fromRGB(255, 236, 226) or Color3.fromRGB(255, 214, 150)]] },
	{ [[	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") then d.LocalTransparencyModifier = HIDE_OWN[d.Name] and 1 or 0 end
	end]], [[	local kind = kindOf(char)
	local ally = kind == "glamrock"
	local fading = rigs[char] and rigs[char].faded   -- u250: vanished (the Heartbeat loop above fades him)
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") and (HIDE_OWN[d.Name] or not fading) then d.LocalTransparencyModifier = HIDE_OWN[d.Name] and 1 or 0 end
	end]] },
	{ [[	if state == "activate" or state == "knockout" then]], [[	if (state == "activate" or state == "knockout") and not ally then]] },
	{ [[	camera.CFrame = CFrame.new(pos) * view * CFrame.new(bobX, bobY, 0) * CFrame.Angles(0, 0, roll) * sh
	camera.Focus = CFrame.new(pos + view.LookVector * 4)]], [[	if ally then   -- u250: Glamrock is seen from behind, over his right shoulder, so you watch the punch land
		local top = hrp.Position + Vector3.new(0, 4.2, 0)
		allyRay.FilterDescendantsInstances = allyIgnore(char)
		local side = view.RightVector * 2.6
		local sideHit = workspace:Spherecast(top, 0.5, side, allyRay)
		local from = top + side * (sideHit and math.max(sideHit.Distance / side.Magnitude - 0.1, 0) or 1)
		local back = -view.LookVector * 11.5 + Vector3.new(0, 0.6, 0)
		local hit = workspace:Spherecast(from, 0.5, back, allyRay)
		local want = hit and math.max(hit.Distance - 0.2, 1.5) or back.Magnitude
		allyDist = want < allyDist and want or allyDist + (want - allyDist) * math.min(1, dt * 5)
		pos = from + back.Unit * allyDist
		camera.CFrame = CFrame.new(pos) * view * sh
		camera.Focus = CFrame.new(from)
	else
		camera.CFrame = CFrame.new(pos) * view * CFrame.new(bobX, bobY, 0) * CFrame.Angles(0, 0, roll) * sh
		camera.Focus = CFrame.new(pos + view.LookVector * 4)
	end]] },
	{ [[RunService:BindToRenderStep("GoldenFreddyCamera",]], [[local allyDist = 11
local allyRay = RaycastParams.new()   -- u250: what Glamrock's camera stops at: solid things only
allyRay.FilterType = Enum.RaycastFilterType.Exclude
allyRay.RespectCanCollide = true
local ignoreList, ignoreT = {}, -1
local function allyIgnore(char: Model)
	if os.clock() - ignoreT > 1 then
		ignoreT = os.clock()
		ignoreList = { char }
		for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ignoreList, p.Character) end end
		for _, m in ipairs(workspace:GetChildren()) do if m:IsA("Model") and m:GetAttribute("RootX") then table.insert(ignoreList, m) end end
	end
	return ignoreList
end
RunService:BindToRenderStep("GoldenFreddyCamera",]] },
	{ [[	seeAnchor.CFrame = CFrame.new(pos + view.LookVector * 2.5 + Vector3.new(0, 0.5, 0))]], [[	seeAnchor.CFrame = CFrame.new(ally and hrp.Position + Vector3.new(0, 3, 0) + view.LookVector * 9 or pos + view.LookVector * 2.5 + Vector3.new(0, 0.5, 0))]] },
	{ [[	-- HUD
	local carrying = char:GetAttribute("GF_Carrying")]], [[	-- HUD
	if ally then   -- u250
		local wait = math.ceil(((char:GetAttribute("GF_PunchReady") :: number?) or 0) - now())
		local can = state == "idle" and char:GetAttribute("GF_CanPunch") == true
		tint.BackgroundTransparency = 1
		dot.Visible = false
		if state == "activate" then setStatus("POWERING ON...", FC.GOLD); setPrompt(nil)
		elseif wait > 1 then setStatus("PUNCH " .. wait .. "s", FC.GOLD_HI); setPrompt(nil)
		else
			setStatus("", nil)
			if can then setPrompt("E", "PUNCH " .. string.upper(tostring(char:GetAttribute("GF_NearName") or ""))) else setPrompt(nil) end
		end
		setChip("move", "on")
		setChip("grab", (can and wait < 1) and "ready" or (wait < 1 and "on" or "off"))
		setChip("finish", state == "idle" and "on" or "off")
		setChip("help", helpGroup.Visible and "ready" or "on")
		hint.Text = touchOnly and "Drag the right side to look. Protect the crew." or "Protect the crew. Hold ALT for a cursor."
		if helpGroup.Visible and os.clock() > helpUntil and helpGroup.GroupTransparency < 0.01 then
			TweenService:Create(helpGroup, TweenInfo.new(0.6), { GroupTransparency = 1 }):Play()
			task.delay(0.65, function() if os.clock() > helpUntil then helpGroup.Visible = false end end)
		end
		if touchOnly then
			for _, b in ipairs(touchBtns) do b.Visible = b ~= tDrop and b ~= tVanish end
			tGrab.L.Text = wait > 1 and tostring(wait) or "PUNCH"; tFinish.L.Text = "WAVE"
			touchSkin(tGrab, (can and wait < 1) and "ready" or (wait < 1 and "on" or "off"))
			touchSkin(tFinish, state == "idle" and "on" or "off")
			touchSkin(tHelp, helpGroup.Visible and "ready" or "on")
		end
		return
	end
	dot.Visible = true
	local vLeft = ((char:GetAttribute("GF_VanishUntil") :: number?) or 0) - now()
	local vWait = math.ceil(((char:GetAttribute("GF_VanishReady") :: number?) or 0) - now())
	local carrying = char:GetAttribute("GF_Carrying")]] },
	{ [[	else
		setStatus("", nil)
		if state == "idle" then grabTarget = findTarget(char) end]], [[	elseif vLeft > 0 then   -- u250: Shadow Freddy, vanished
		setStatus(string.format("VANISHED %.1f", vLeft), K.KINDS.shadow.color); setPrompt(nil)
	else
		setStatus("", nil)
		if state == "idle" then grabTarget = findTarget(char) end]] },
	{ [[	setChip("move", "on")
	setChip("grab", grabTarget and]], [[	setChip("move", "on")
	local vState = (vLeft > 0 and "ready") or ((free and not carrying and vWait <= 0) and "on") or "off"
	if kind == "shadow" then
		setChip("vanish", vState)
		chips.vanish.txt.Text = (vLeft > 0 and "SHOW") or (vWait > 0 and ("VANISH " .. vWait)) or "VANISH"
	end
	setChip("grab", grabTarget and]] },
	{ [[		for _, b in ipairs(touchBtns) do b.Visible = true end
		touchSkin(tGrab,]], [[		for _, b in ipairs(touchBtns) do b.Visible = b ~= tVanish or kind == "shadow" end
		tGrab.L.Text = "GRAB"; tFinish.L.Text = "FINISH"
		tVanish.L.Text = (vLeft > 0 and "SHOW") or (vWait > 0 and tostring(vWait)) or "VANISH"
		touchSkin(tVanish, vState)
		touchSkin(tGrab,]] },
	{ [[Faz.text({ Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 0, 18), Text = "GOLDEN FREDDY HAS YOU",]], [[local hasYou = Faz.text({ Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 0, 18), Text = "GOLDEN FREDDY HAS YOU",]] },
	{ [[		if isCaught then Faz.powerOn(caught, FC.GOLD) end]], [[		if isCaught then
			local gc = captorChar()
			hasYou.Text = K.KINDS[kindOf(gc)].title .. " HAS YOU"
			Faz.powerOn(caught, FC.GOLD)
		end]] },
},
{ at = "SP", name = "OldCamera",
	{ [[	k += (want - k) * (1 - math.exp(-6 * dt))]], [[	if player:GetAttribute("GF_Kind") == "glamrock" then want = 0 end   -- u250: he works next to them all night: no static on his picture (like u239)
	k += (want - k) * (1 - math.exp(-6 * dt))]] },
},
{ at = "SP", name = "FriendlyFreddyClient",
	-- u250: Glamrock Freddy the player punches too: the sparks come from him, his own screen shakes the most
	{ [[	local from = if v then v.pos + Vector3.new(0, 8.6, 0) else nil]], [[	local from = if v then v.pos + Vector3.new(0, 8.6, 0) elseif fm and fm:IsA("Model") then fm:GetPivot().Position + Vector3.new(0, 4, 0) else nil]] },
	{ [[(if v and v.owner == player then 1.1 else 0.8)]], [[(if (v and v.owner == player) or (fm ~= nil and fm == player.Character) then 1.3 else 0.8)]] },
},
}

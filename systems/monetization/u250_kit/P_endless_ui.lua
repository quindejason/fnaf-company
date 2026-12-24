return {   -- ENDLESS, on the screen: five ways back, and being Shadow or Glamrock Freddy
{ at = "SP", name = "EndlessRevive",
	{ [[local W, ROW = 432, 72
local HEAD, FOOT = 76, 44]], [[local W, ROW = 432, 72
local HEAD, FOOT = 76, 44
-- u250: the animatronics are cards side by side under the two rows, with a line that says it is for the rest of the run
local K = require(RS:WaitForChild("KnockoutItems"))
K.fetch()
local SUIT, STRIP, CARD = { golden = "hunt them", shadow = "hunt unseen", glamrock = "fight for them" }, 46, 126
local VIOLET, ORANGE = RGB(186, 134, 255), RGB(255, 150, 74)]] },
	{ [[UDim2.fromOffset(W, HEAD + 3 * (ROW + 8) + FOOT), BackgroundColor3 = INK, BackgroundTransparency = 0.16, BorderSizePixel = 0, Visible = false }))]],
	  [[UDim2.fromOffset(W, HEAD + 2 * (ROW + 8) + STRIP + CARD + FOOT), BackgroundColor3 = INK, BackgroundTransparency = 0.16, BorderSizePixel = 0, Visible = false }), TOUCH and 0.78 or nil)]] },
	{ [[	{ id = "golden", name = "Golden Freddy", col = GOLD },
}]], [[	{ id = "golden", name = "Golden", col = GOLD },
	{ id = "shadow", name = "Shadow", col = VIOLET },
	{ id = "glamrock", name = "Glamrock", col = ORANGE },
}
do
	local y = HEAD + 2 * (ROW + 8)
	label(panel, { Position = UDim2.fromOffset(18, y + 2), Size = UDim2.new(1, -36, 0, 20), TextSize = 17, TextColor3 = CREAM, Text = "or come back as an animatronic Freddy" })
	label(panel, { Position = UDim2.fromOffset(18, y + 21), Size = UDim2.new(1, -36, 0, 18), TextSize = 14, TextColor3 = RED, Text = "for the rest of the run. no respawning as a person" })
end]] },
	{ [[	r.price = label(r.pill, { Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = INK, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1), Text = "" })]],
	  [[	r.price = label(r.pill, { Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = INK, TextXAlignment = CENTER, Size = UDim2.fromScale(1, 1), Text = "" })
	if SUIT[w.id] then       -- u250: a card
		r.card = true
		b.BackgroundColor3 = w.id == "golden" and RGB(38, 28, 8) or w.id == "shadow" and RGB(26, 16, 40) or RGB(42, 22, 10)
		pic.Position, pic.Size = UDim2.new(0.5, 0, 0, 27), UDim2.fromOffset(38, 38)
		r.name.Position, r.name.TextSize, r.name.TextXAlignment = UDim2.fromOffset(4, 48), 19, CENTER
		r.sub.Position, r.sub.TextSize, r.sub.TextXAlignment = UDim2.fromOffset(4, 67), 13, CENTER
		r.pill.AnchorPoint, r.pill.Position, r.pill.Size = V2(0.5, 1), UDim2.new(0.5, 0, 1, -7), UDim2.fromOffset(86, 30)
	end]] },
	{ [[local foot = new("TextButton", panel,]], [[local shown = 0
local function lay(d)       -- u250: which cards there are. Shadow and Glamrock only while they are for sale, or while you have one
	local l = {}
	for _, r in rows do if r.card then
		local x = d[r.way.id]
		r.button.Visible = x ~= nil and (r.way.id == "golden" or (x.have or 0) > 0 or K.onSale(r.way.id))
		if r.button.Visible then table.insert(l, r) end
	end end
	if #l == shown then return end
	shown = #l
	local w = (W - 28 - 8 * (#l - 1)) / #l
	for i, r in l do
		r.button.Position, r.button.Size = UDim2.fromOffset(14 + (i - 1) * (w + 8), HEAD + 2 * (ROW + 8) + STRIP - 4), UDim2.fromOffset(w, CARD)
	end
end
local foot = new("TextButton", panel,]] },
	{ [[ROBUX .. " " .. tostring(price[d.kind] or "?") end]], [[ROBUX .. " " .. tostring(price[d.kind] or K.PRICE[d.kind] and K.price(d.kind) or "?") end]] },
	{ [[	local any = d and (d.self.ok or d.team.ok or d.golden.ok)]], [[	local any = d and (d.self.ok or d.team.ok or d.golden.ok)
	if d then lay(d) end]] },
	{ [[names(x.names) or ((x.have or 0) > 0 and x.have .. " saved. " or "") .. "go hunt them"]], [[names(x.names) or ((x.have or 0) > 1 and x.have .. " saved. " or "") .. SUIT[r.way.id] ]] },
	{ [[			r.name.Size, r.sub.Size = UDim2.new(1, x.ok and -168 or -82, 0, 24), UDim2.new(1, x.ok and -164 or -82, 0, 20)]], [[			if r.card then r.name.Size, r.sub.Size = UDim2.new(1, -8, 0, 20), UDim2.new(1, -8, 0, 18); if not x.ok then r.sub.Text = r.sub.Text:gsub(" to %a+$", "") end
			else r.name.Size, r.sub.Size = UDim2.new(1, x.ok and -168 or -82, 0, 24), UDim2.new(1, x.ok and -164 or -82, 0, 20) end]] },
	{ [[me:GetAttribute("Role") == "golden" then ui.toast("nobody is left.]], [[(me:GetAttribute("Role") == "golden" or me:GetAttribute("Role") == "glamrock") then ui.toast("nobody is left.]] },
},
{ at = "SP", name = "EndlessGolden",
	{ [[local C = Config.GOLDEN
]], [[local C = Config.GOLDEN
-- u250: the same script for all three. suit.kind = "golden", "shadow" (key Q: he vanishes) or "glamrock" (seen from behind; he punches. EndlessGlamrock draws him)
local K = require(RS:WaitForChild("KnockoutItems"))
]] },
	-- the words
	{ [[TextTransparency = 1, Text = "you came back wrong. hunt the others" })]], [[TextTransparency = 1, Text = "you came back wrong. hunt the others" })
local wordC = label(words, { Position = UDim2.fromOffset(0, 118), Size = UDim2.new(1, 0, 0, 26), TextSize = 20, TextXAlignment = CENTER, TextColor3 = RGB(222, 96, 80), TextTransparency = 1, Text = "you stay him until the run ends" })]] },
	{ [[local hs = new("UIStroke", help,]], [[local LOOK = {
	golden = { col = GOLD, name = "Golden Freddy", big = "GOLDEN FREDDY", sub = "you came back wrong. hunt the others", tone = RGB(255, 236, 196), lamp = RGB(255, 214, 150),
		help = { "get close, look at them, and throw yourself at them", "a door they shut breaks after " .. C.DOOR .. " blows. you can't open new ones", "listen at the wardrobes. it only finds the ones who breathe", "you hear them from far away: watch for the rings", "a camera flash blinds you. a mask fools you", "you stay him until the run ends, on every floor" } },
	shadow = { col = RGB(186, 134, 255), name = "Shadow Freddy", big = "SHADOW FREDDY", sub = "they won't see you coming", tone = RGB(226, 208, 255), lamp = RGB(206, 170, 255),
		help = { "get close, look at them, and throw yourself at them", "vanish for " .. K.VANISH.TIME .. " seconds: faster, and they only see your eyes", "you can't grab while you are gone. show yourself first", "listen at the wardrobes, and watch for the rings", "a camera flash blinds you and brings you back", "you stay him until the run ends, on every floor" } },
	glamrock = { col = RGB(255, 150, 74), name = "Glamrock Freddy", big = "GLAMROCK FREDDY", sub = "you are on their side. knock the others out", tone = RGB(255, 246, 236), lamp = RGB(255, 236, 214),
		help = { "get close to one of them and punch it out for " .. K.PUNCH.KO .. " seconds", "after a hit your fist needs " .. K.PUNCH.COOLDOWN .. " seconds", "they don't hunt you. stand between them and your friends", "you can open a door that was shut, but no new ones", "the sign on your screen shows where the nearest one is", "you stay him until the run ends, on every floor" } },
}
local lines, tint = {}, {}       -- help lines, and everything that has his colour
local hs = new("UIStroke", help,]] },
	{ [[	new("Frame", help, { Position = UDim2.fromOffset(16, 22 + (i - 1) * 36), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = GOLD, BorderSizePixel = 0, Rotation = 45 })
	label(help,]], [[	table.insert(tint, { new("Frame", help, { Position = UDim2.fromOffset(16, 22 + (i - 1) * 36), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = GOLD, BorderSizePixel = 0, Rotation = 45 }), "BackgroundColor3" })
	lines[i] = label(help,]] },
	{ [[label(top, { Size = UDim2.new(1, 0, 0, 24), TextSize = 21, TextXAlignment = CENTER, TextColor3 = GOLD, TextStrokeTransparency = 0.6, Text = "Golden Freddy" })]], [[local topL = label(top, { Size = UDim2.new(1, 0, 0, 24), TextSize = 21, TextXAlignment = CENTER, TextColor3 = GOLD, TextStrokeTransparency = 0.6, Text = "Golden Freddy" })]] },
	{ [[	Icons.draw(pic, "grab", GOLD, 3)]], [[	grabI = { grab = Icons.draw(pic, "grab", GOLD, 3), fist = Icons.draw(pic, "fist", GOLD, 3) }]] },
	{ [[local grabB
if TOUCH then]], [[local grabB, grabI
-- u250: the second thing he can do. Shadow vanishes, Glamrock waves
local Skill = new("InputAction", Inputs, { Name = "Skill", Type = Enum.InputActionType.Bool })
for _, k in { Enum.KeyCode.Q, Enum.KeyCode.ButtonY } do new("InputBinding", Skill, { Name = k.Name, KeyCode = k }) end
local skillB, skillL
if TOUCH then
	skillB = fit(new("TextButton", hud, { Name = "Skill", AnchorPoint = V2(1, 1), Position = UDim2.new(1, -148, 1, -48), Size = UDim2.fromOffset(78, 78), BackgroundColor3 = INK, BackgroundTransparency = 0.3, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false }))
	new("UICorner", skillB, { CornerRadius = UDim.new(1, 0) })
	new("UIStroke", skillB, { Name = "Edge", Color = GOLD, Thickness = 2, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	skillL = label(skillB, { Size = UDim2.fromScale(1, 1), TextSize = 17, TextXAlignment = CENTER, TextYAlignment = Enum.TextYAlignment.Center, TextColor3 = GOLD, Text = "" })
	new("InputBinding", Skill, { Name = "Touch" }).UIButton = skillB
else
	local f = fit(new("Frame", hud, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -22), Size = UDim2.fromOffset(360, 26), BackgroundTransparency = 1 }))
	skillL = label(f, { Size = UDim2.fromScale(1, 1), TextSize = 21, TextXAlignment = CENTER, TextColor3 = GOLD, TextStrokeTransparency = 0.6, Text = "" })
end
if TOUCH then]] },
	{ [[Inputs.Help.Pressed:Connect(function() help.Visible = not help.Visible end)]], [[Inputs.Help.Pressed:Connect(function() help.Visible = not help.Visible end)
Skill.Pressed:Connect(function() if Inputs.Enabled then Act:FireServer("gold", "skill") end end)
local L = LOOK.golden
local function paint(kind)       -- his name, his colour, how he works
	L = LOOK[kind] or LOOK.golden
	for _, x in tint do x[1][x[2] ] = L.col end
	for _, o in { dot, coolF, line } do o.BackgroundColor3 = L.col end
	for _, o in { topL, wordA, skillL } do o.TextColor3 = L.col end
	hs.Color = L.col
	topL.Text, wordA.Text, wordB.Text = L.name, L.big, L.sub
	for i, l in lines do l.Text = L.help[i] end
	for _, f in rim do f.Visible = kind ~= "glamrock"; f.BackgroundColor3 = kind == "shadow" and RGB(12, 6, 22) or RGB(20, 13, 2) end
	dot.Visible = kind ~= "glamrock"
	if grabB then
		grabB.Edge.Color, skillB.Edge.Color = L.col, L.col
		skillB.Visible = kind ~= "golden"
		for name, i in grabI do Icons.paint(i, L.col); for _, p in i do p.Visible = (name == "fist") == (kind == "glamrock") end end
	end
	skillL.Text = ""
end]] },
	{ [[local run, knows = 0, false]], [[local run, knows = 0, {}
local goneTill, skillAt = 0, 0]] },
	{ [[	_G.EndlessMood = on and RGB(72, 61, 40) or nil
	if not on then return end]], [[	_G.EndlessMood = on and RGB(72, 61, 40) or nil
	if not on then return end
	local friend = suit and suit.kind == "glamrock"]] },
	{ [[Saturation = -0.22, Contrast = 0.14, TintColor = RGB(255, 236, 196) })]], [[Saturation = friend and 0 or -0.22, Contrast = friend and 0.05 or 0.14, TintColor = L.tone })]] },
	{ [[{ Color = RGB(255, 214, 150), Brightness = 0.9,]], [[{ Color = L.lamp, Brightness = 0.9,]] },
	{ [[{ Color = RGB(255, 206, 140), Brightness = 0.3,]], [[{ Color = L.lamp, Brightness = 0.3,]] },
	{ [[	suit = { model = m, root = root, hum = hum, head = m.Head }]], [[	local kind = m:GetAttribute("Kind") or "golden"
	suit = { model = m, root = root, hum = hum, head = m.Head, kind = kind }
	goneTill, skillAt = 0, 0
	paint(kind)]] },
	{ [[	Snd.flat("roarB", { vol = 0.6, speed = 0.45 }); Snd.flat("servo", { vol = 0.7, speed = 0.5 }); Snd.flat("giggle", { vol = 0.5, speed = 0.55 })
	if not calm() then]], [[	if kind == "glamrock" then Snd.flat("servo", { vol = 0.8, speed = 1.1 }); Snd.flat("triangle", { vol = 0.4, speed = 0.8 })
	else Snd.flat("roarB", { vol = 0.6, speed = 0.45 }); Snd.flat("servo", { vol = 0.7, speed = 0.5 }); Snd.flat("giggle", { vol = 0.5, speed = 0.55 }) end
	if kind ~= "glamrock" and not calm() then]] },
	{ [[		wordA.TextTransparency, wordB.TextTransparency = 1, 1]], [[		wordA.TextTransparency, wordB.TextTransparency, wordC.TextTransparency = 1, 1, 1]] },
	{ [[		tween(wordA, 0.8, { TextTransparency = 0 }); task.wait(0.9); tween(wordB, 0.8, { TextTransparency = 0.05 }); task.wait(2.6)
		tween(wordA, 1, { TextTransparency = 1 }); tween(wordB, 1, { TextTransparency = 1 })]], [[		tween(wordA, 0.8, { TextTransparency = 0 }); task.wait(0.9); tween(wordB, 0.8, { TextTransparency = 0.05 }); task.wait(0.8); tween(wordC, 0.6, { TextTransparency = 0.05 }); task.wait(2.8)
		for _, w in { wordA, wordB, wordC } do tween(w, 1, { TextTransparency = 1 }) end]] },
	{ [[	if run == id and not knows then knows = true;]], [[	if run == id and not knows[kind] then knows[kind] = true;]] },
	{ [[	local pos, dir = suit.root.Position, cam.CFrame.LookVector * V(1, 0, 1)
	dir = dir.Magnitude > 0.01 and dir.Unit or suit.root.CFrame.LookVector]], [[	local pos, dir = suit.root.Position, cam.CFrame.LookVector * V(1, 0, 1)
	dir = dir.Magnitude > 0.01 and dir.Unit or suit.root.CFrame.LookVector
	local friend = suit.kind == "glamrock"
	if friend and suit.model:GetAttribute("GF_CanPunch") then return "punch", suit.model:GetAttribute("GF_NearName") end]] },
	{ [[		local c = p ~= me and p:GetAttribute("Role") == nil and p.Character]], [[		local c = not friend and p ~= me and p:GetAttribute("Role") == nil and p.Character]] },
	{ [[	for _, h in r and r:GetDescendants() or {} do]], [[	for _, h in r and not friend and r:GetDescendants() or {} do]] },
	{ [[	Act:FireServer("gold", "grab")
	kick = 1]], [[	Act:FireServer("gold", "grab")
	if suit.kind == "glamrock" or os.clock() < goneTill then return end       -- u250: no lunge
	kick = 1]] },
	{ [[	clean = cam.CFrame.Rotation
	cam.CFrame = CF(]], [[	clean = cam.CFrame.Rotation
	if s.kind == "glamrock" then       -- u250: from behind, over his shoulder, and never through a wall
		local from = s.root.Position + V(0, 4.4, 0)
		local way = clean * V(1.7, 0.7, 9)
		back.FilterDescendantsInstances = { s.model, cam }
		local hit = workspace:Spherecast(from, 0.45, way, back)
		local d = hit and math.max(1.5, hit.Distance - 0.2) or way.Magnitude
		s.far = s.far and (d < s.far and d or s.far + (d - s.far) * (1 - math.exp(-dt * 5))) or d
		cam.CFrame = CF(from + way.Unit * s.far) * clean
	else cam.CFrame = CF(]] },
	{ [[(st == "stun" and math.sin(t * 2) * 0.12 or 0))
]], [[(st == "stun" and math.sin(t * 2) * 0.12 or 0)) end
]] },
	{ [[local ray = RaycastParams.new()]], [[local back = RaycastParams.new()
back.RespectCanCollide = true
local ray = RaycastParams.new()]] },
	{ [[	local a, b, col = "", "", GOLD
	if st == "stun"]], [[	local a, b, col = "", "", L.col
	local gone, wait_ = goneTill - t, skillAt - t
	if s.kind ~= "golden" then       -- u250: the second key
		local q = k == Enum.PreferredInput.Gamepad and "(Y)  " or TOUCH and "" or "[Q]  "
		skillL.Text = s.kind == "glamrock" and q .. "wave" or gone > 0 and q .. "show yourself" or wait_ > 0 and (TOUCH and "" or "vanish in ") .. math.ceil(wait_) or q .. "vanish"
		if TOUCH and gone > 0 then skillL.Text = "show" end
		skillL.TextTransparency = wait_ > 0 and gone <= 0 and 0.45 or 0
	end
	if gone > 0 then a, b = "nobody sees you", string.format("%.1f", gone)
	elseif st == "stun"]] },
	{ [[	elseif now_ == "door" then a, b = key .. "break the door", ""]], [[	elseif now_ == "punch" then a, b = key .. "punch", who
	elseif now_ == "door" then a, b = key .. (s.kind == "glamrock" and "open the door" or "break the door"), ""]] },
	{ [[(n == 0 and "nobody left" or n == 1 and "one of them is left" or n .. " of them are left") .. (got > 0 and "   -   you got " .. got or "")]],
	  [[s.kind == "glamrock" and ((n == 0 and "nobody left" or n == 1 and "one friend is alive" or n .. " friends are alive") .. (got > 0 and "   -   you knocked out " .. got or ""))
		or (n == 0 and "nobody left" or n == 1 and "one of them is left" or n .. " of them are left") .. (got > 0 and "   -   you got " .. got or "")]] },
	{ [[if suit and (me:GetAttribute("Role") ~= "golden" or not suit.root.Parent) then stop() end end)]], [[if suit and (me:GetAttribute("Role") ~= "golden" and me:GetAttribute("Role") ~= "glamrock" or not suit.root.Parent) then stop() end end)]] },
	{ [[function gold.cool(t)]], [[function gold.vanish(t, again)       -- u250
	goneTill, skillAt = os.clock() + t, os.clock() + (again or 0)
	Snd.flat(t > 0 and "gust" or "breath", { vol = t > 0 and 0.5 or 0.4, speed = t > 0 and 1.4 or 0.6 })
end
function gold.hit(name, n) got = n; task.delay(0.3, function() say("you knocked out " .. name, 2.4) end) end
function gold.cool(t)]] },
	{ [[function on.golden(name, first)]], [[function on.knocked(pos, by, name)       -- u250: Glamrock Freddy hit one of them
	Snd.at("hitMetal", pos, { vol = 1.3, range = 110, speed = 0.8 }); Snd.at("bust", pos, { vol = 0.6, range = 90, speed = 1.3 })
	local p = new("Part", workspace.Terrain, { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1, Position = pos })
	local e = new("ParticleEmitter", p, { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(RGB(255, 226, 150), RGB(255, 120, 40)), LightEmission = 1, Rate = 0,
		Size = NS({ NK(0, 0.9), NK(1, 0) }), Lifetime = NumberRange.new(0.25, 0.6), Speed = NumberRange.new(14, 30), SpreadAngle = V2(180, 180), Drag = 5 })
	e:Emit(32)
	local l = new("PointLight", p, { Color = RGB(255, 190, 110), Range = 22, Brightness = 5, Shadows = false }); tween(l, 0.4, { Brightness = 0 })
	task.delay(1.2, function() p:Destroy() end)
	if me:GetAttribute("Role") ~= "glamrock" then toast(by .. " knocked out " .. name) end
end
function on.golden(name, first, kind)
	if kind == "glamrock" then
		Snd.flat("triangle", { vol = 0.7, speed = 0.8 }); Snd.flat("servo", { vol = 0.6, speed = 1.1 })
		toast(first and name .. " is back as Glamrock Freddy. he fights for you" or "Glamrock Freddy came down with you", "cash", 5)
		return
	end]] },
	{ [[" came back wrong. Golden Freddy is on this floor" or "Golden Freddy followed you down", "bad", 5)]], [[" came back wrong. " .. LOOK[kind or "golden"].name .. " is on this floor" or LOOK[kind or "golden"].name .. " followed you down", "bad", 5)]] },
},
}

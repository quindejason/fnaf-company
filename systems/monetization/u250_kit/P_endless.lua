return {   -- ENDLESS: the Shutdown Remote's receipt, and Shadow and Glamrock Freddy as two more ways to come back
{ at = "SSS", name = "Endless.Revives",
	{ [[local BANK = { self = "revive", golden = "golden" }       -- what the account calls them]], [[local BANK = { self = "revive", golden = "golden", shadow = "shadow", glamrock = "glamrock" }       -- what the account calls them
local WAYS = { "self", "team", "golden", "shadow", "glamrock" }       -- u250: Shadow and Glamrock Freddy. Bought ones go onto the account first (ReviveBank), like in the Nights
local Knock = require(RS:WaitForChild("KnockoutItems"))
local SUIT = { [Knock.IDS.shadow] = "shadow", [Knock.IDS.glamrock] = "glamrock" }]] },
	{ [[	if what ~= "self" and what ~= "team" and what ~= "golden" then return end]], [[	if not table.find(WAYS, what) then return end]] },
	{ [[MarketplaceService:PromptProductPurchase(p, C.PRODUCTS[what == "team" and tier(n or 1) or what].id) end)]], [[MarketplaceService:PromptProductPurchase(p, C.PRODUCTS[what] == nil and Knock.IDS[what] or C.PRODUCTS[what == "team" and tier(n or 1) or what].id) end)]] },
	{ [[	if bought and KIND[productId] then paid[p] = os.clock() end]], [[	if bought and (KIND[productId] or SUIT[productId]) then paid[p] = os.clock() end]] },
	{ [[local function receipt(info)
	local kind, p = KIND[info.ProductId], Players:GetPlayerByUserId(info.PlayerId)]], [[local counted = {}       -- receipts this server has seen
local function receipt(info)
	local id, yes, later = tostring(info.PurchaseId), Enum.ProductPurchaseDecision.PurchaseGranted, Enum.ProductPurchaseDecision.NotProcessedYet
	if info.ProductId == Knock.IDS.shutdown then return Bank.grantAll(info.PlayerId, Knock.GRANTS.shutdown, id) and yes or later end       -- u250
	local what = SUIT[info.ProductId]
	if what or info.ProductId == Knock.IDS.monster_pack then
		if not Bank.grantAll(info.PlayerId, Knock.GRANTS[what or "monster_pack"], id) then return later end
		local p = Players:GetPlayerByUserId(info.PlayerId)
		if p and not counted[id] then
			counted[id] = true
			task.spawn(function()
				if what and R.api.can(p, what) then spend(p, what); return end
				paid[p] = nil
				R.api.one(p, "toast", what and "too late for this one. it is saved for the next time" or "monster pack saved. one of each", "cash")
			end)
		end
		return yes
	end
	local kind, p = KIND[info.ProductId], Players:GetPlayerByUserId(info.PlayerId)]] },
	{ [[		for _, what in { "self", "team", "golden" } do]], [[		for _, what in WAYS do]] },
},
{ at = "SSS", name = "Endless.Main",
	{ [[		if q ~= p and not (t and t.golden) then Fx:FireClient(q, "toast", p.DisplayName .. " is gone.]], [[		if q ~= p and (not (t and t.golden) or t.golden == "glamrock") then Fx:FireClient(q, "toast", p.DisplayName .. " is gone.]] },
	{ [[	if not dead then return false, s.golden and "you are one of them now" or "you are not dead" end]], [[	if not dead then return false, s.golden and "you stay an animatronic until the run ends" or "you are not dead" end       -- u250: for the rest of the run, the stairs don't change it either]] },
	{ [[	if what == "golden" and #alive() == 0 then return false, "nobody left to hunt" end]], [[	if (what == "golden" or what == "shadow") and #alive() == 0 then return false, "nobody left to hunt" end
	if what == "glamrock" and #alive() == 0 then return false, "nobody left to help" end]] },
	{ [[	if what == "golden" then
		r.dead[p.UserId] = true
		Golden.join(p)]], [[	if what == "golden" or what == "shadow" or what == "glamrock" then
		r.dead[p.UserId] = true
		Golden.join(p, what, failed)]] },
	{ [[local function newRun()
	Golden.leave()]], [[local function newRun()
	for p in state do Golden.refund(p) end       -- u250: paid for, but the run ended before he was in
	Golden.leave()]] },
},
{ at = "SSS", name = "Endless.Golden",
	{ [[local C = Config.GOLDEN
]], [[local C = Config.GOLDEN
-- u250 (Brady): state[p].golden says which one: "golden", "shadow" (the same hunter, who can vanish) or "glamrock" (on the players' side: he
-- can't grab anybody, he knocks the others out; he is NOT in Hunters.list and not tagged Animatronic, so nothing treats him as one of them.
-- His body here is Golden's, invisible; StarterPlayerScripts.EndlessGlamrock draws him). Numbers: ReplicatedStorage.KnockoutItems
local K = require(RS:WaitForChild("KnockoutItems"))
local TweenService = game:GetService("TweenService")
]] },
	{ [[local function cool(h, t) h.cool = os.clock() + t; G.api.one(h.player, "gold", "cool", t) end
]], [[local function cool(h, t) h.cool = os.clock() + t; G.api.one(h.player, "gold", "cool", t) end
---------------------------------------------------------------------------------------------------- u250: Shadow Freddy vanishes
local function fade(h, to)
	h.model:SetAttribute("Gone", to == 1 or nil)
	for _, d in h.model:GetChildren() do
		if d:IsA("BasePart") and d ~= h.root and d.Name ~= "Eye" and d.Name ~= "Pupil" then TweenService:Create(d, TweenInfo.new(0.3), { Transparency = to }):Play() end       -- his eyes stay
	end
end
local function appear(h)
	if not h.gone then return end
	h.gone, h.vanishAt = nil, os.clock() + K.VANISH.COOLDOWN
	fade(h, 0)
	cool(h, K.VANISH.SETTLE)       -- seen for a moment before he can grab
	G.api.one(h.player, "gold", "vanish", 0, K.VANISH.COOLDOWN)
end
local function vanish(h)
	local now = os.clock()
	if h.gone then appear(h); return end
	if now < h.vanishAt or now < h.stun or h.lunge or h.search then return end
	h.gone = now + K.VANISH.TIME
	h.state = "wander"
	fade(h, 1)
	G.api.one(h.player, "gold", "vanish", K.VANISH.TIME)
end
---------------------------------------------------------------------------------------------------- u250: Glamrock Freddy punches
local function pose(h, s) h.act = s; h.model:SetAttribute("GF_State", s); h.model:SetAttribute("GF_StateT", workspace:GetServerTimeNow()) end
local function nameOf(x)
	if x.player then return x.kind == "shadow" and "shadow freddy" or "golden freddy" end
	return (Config.NAMES[x.name] or x.name):lower()
end
-- the nearest one that is awake. far, cone = who a punch would land on; without them: the nearest at all
local function foe(h, far, cone)
	local now, best, bd = os.clock(), nil, nil
	local skip = { h.model }       -- friends in between don't stop his fist
	for _, v in G.api.alive() do table.insert(skip, v.Character) end
	for _, x in Hunters.list do
		if x.root.Parent and now > x.stun and not x.gone then
			local to = x.root.Position - h.root.Position
			local dir = flat(to)
			local d = dir.Magnitude
			if (not bd or d < bd) and (not far or d < far and math.abs(to.Y) < 7 and (d < 2.5 or dir.Unit:Dot(flat(h.root.CFrame.LookVector).Unit) > cone)
				and Hunters.clearLine(h.root.Position + V(0, 1, 0), x.root.Position, { x.model, table.unpack(skip) })) then best, bd = x, d end
		end
	end
	return best, bd
end
local function knock(h, x)
	local now = os.clock()
	if not x.root.Parent or now < x.stun and x.stunAs == "kill" then return false end
	x.stun, x.stunAs, x.state = now + K.PUNCH.KO, "stun", "wander"
	x.way, x.target, x.visit, x.door = nil, nil, nil, nil
	if x.gone then appear(x) end
	if not x.player then
		x.hum:MoveTo(x.root.Position)
		local d = flat(x.root.Position - h.root.Position)
		if d.Magnitude > 0.1 then x.root.AssemblyLinearVelocity = d.Unit * 26 + V(0, 8, 0) end
	end
	G.api.all("knocked", x.root.Position + V(0, (x.def.height or 7) * 0.32, 0), h.player.DisplayName, nameOf(x))
	return true
end
local function punch(h)
	local P = K.PUNCH
	local x = foe(h, P.RANGE, 0.1)
	cool(h, P.WHIFF)
	h.model:SetAttribute("GF_Style", x and (x.def.height or 8) < 5 and "hammer" or "jab")
	h.target.Value = x and x.model or nil
	pose(h, "windup")
	task.wait(P.WIND)
	if on[h.player] ~= h then return end
	pose(h, "strike")
	task.wait(P.HIT_DELAY)
	if on[h.player] ~= h then return end
	if x and x.root.Parent and flat(x.root.Position - h.root.Position).Magnitude < P.HIT_RANGE and knock(h, x) then
		h.got += 1
		cool(h, P.COOLDOWN)
		G.api.one(h.player, "gold", "hit", nameOf(x), h.got)
	end
	task.wait(P.STRIKE - P.HIT_DELAY)
	if on[h.player] == h then pose(h, "idle") end
end
local function ally(h)       -- what he does all the time: walk, and know where the nearest one is
	local now, W = os.clock(), K.KINDS.glamrock.walk
	h.hum.WalkSpeed = h.act == "windup" and 14 or h.act == "strike" and 3 or h.act == "wave" and 9 or W
	if now < h.sense then return end
	h.sense = now + 0.2
	local x = foe(h)
	h.model:SetAttribute("GF_NearName", x and nameOf(x) or nil)
	h.model:SetAttribute("GF_NearPos", x and x.root.Position + V(0, 3, 0) or nil)
	h.model:SetAttribute("GF_CanPunch", foe(h, K.PUNCH.RANGE, 0.1) ~= nil)
end
]] },
	{ [[	for _, x in Hide.near(G.api.floor().folder, pos, 6.5) do]], [[	for _, x in h.kind == "glamrock" and {} or Hide.near(G.api.floor().folder, pos, 6.5) do]] },
	{ [[	h.hits += 1; h.hitAt = now
	h.model:SetAttribute("State", "grab"); h.show = now + 0.4]], [[	h.hits += 1; h.hitAt = now
	if h.kind == "glamrock" then       -- u250: he opens it like the players do, it can be shut again
		cool(h, 0.7)
		G.api.floor():force(d, d.cf:PointToObjectSpace(h.root.Position).Z < 0 and -1 or 1, false)
		return
	end
	h.model:SetAttribute("State", "grab"); h.show = now + 0.4]] },
	{ [[	if not h or what ~= "grab" or G.api.busy() then return end
	local now = os.clock()]], [[	if not h or G.api.busy() then return end
	local now = os.clock()
	if what == "skill" then       -- u250: Shadow vanishes, Glamrock waves
		if h.kind == "shadow" then vanish(h)
		elseif h.kind == "glamrock" and h.act == "idle" then
			pose(h, "wave")
			task.delay(1.9, function() if on[p] == h and h.act == "wave" then pose(h, "idle") end end)
		end
		return
	end
	if what ~= "grab" then return end
	if h.kind == "glamrock" then
		if now < h.cool or h.act ~= "idle" and h.act ~= "wave" then return end
		local kind, x
		if not foe(h, K.PUNCH.RANGE, 0.1) then kind, x = before(h) end
		if kind == "door" then strike(h, x)
		elseif kind == "locked" then cool(h, 0.8); G.api.one(p, "gold", "say", "only they can open a new door. wait for them")
		else task.spawn(punch, h) end
		return
	end
	if h.gone then appear(h); return end]] },
	{ [[	local m, hum = h.model, h.hum
	if now < h.stun then
		h.lunge, h.search = nil, nil]], [[	local m, hum = h.model, h.hum
	if h.kind == "glamrock" then ally(h); return end
	if h.gone then       -- u250: nobody sees him, and he can't touch anybody
		if now > h.gone or now < h.stun then appear(h)
		else hum.WalkSpeed = K.VANISH.WALK; m:SetAttribute("State", "wander"); return end
	end
	if now < h.stun then
		h.lunge, h.search = nil, nil]] },
	{ [[	for p, h in on do
		local d = (pos - h.root.Position).Magnitude]], [[	for p, h in on do
		if h.kind == "glamrock" then continue end
		local d = (pos - h.root.Position).Magnitude]] },
	{ [[	local m, hum, root = Cast.rig("goldenfreddy", C.HEIGHT, Color3.fromRGB(255, 236, 200))
	m:SetAttribute("Hunter", "goldenfreddy"); ]], [[	local kind = G.api.state[p].golden
	local friend, shadow = kind == "glamrock", kind == "shadow"
	local m, hum, root = Cast.rig("goldenfreddy", C.HEIGHT, shadow and Color3.fromRGB(236, 226, 255) or Color3.fromRGB(255, 236, 200))
	local who = shadow and "shadowfreddy" or "goldenfreddy"
	if kind ~= "golden" then
		for _, d in m:GetChildren() do
			if d:IsA("BasePart") and d ~= root then
				if friend then d.Transparency, d.CastShadow = 1, false
				elseif d.Name ~= "Eye" and d.Name ~= "Pupil" then       -- without its textures, one dark violet: tinting them came out brown
					local s = d:FindFirstChildOfClass("SurfaceAppearance"); if s then s:Destroy() end
					if d:IsA("MeshPart") then d.TextureID = "" end
					d.Color, d.Material = Color3.fromRGB(56, 34, 90), Enum.Material.SmoothPlastic
				end
			end
		end
	end
	m:SetAttribute("Kind", kind)
	m:SetAttribute("Hunter", who); ]] },
	{ [[	p:SetAttribute("Role", "golden")
	p.Character = m]], [[	p:SetAttribute("Role", friend and "glamrock" or "golden")
	p.Character = m]] },
	{ [[	CollectionService:AddTag(m, "Animatronic")
	local now = os.clock()
	local h = { name = "goldenfreddy", def]], [[	if not friend then CollectionService:AddTag(m, "Animatronic") end
	local now = os.clock()
	local h = { kind = kind, vanishAt = 0, act = "idle", name = who, def]] },
	{ [[	on[p] = h
	table.insert(Hunters.list, h)
	G.api.one(p, "gold", "in", first)
	for _, v in G.api.alive() do G.api.one(v, "golden", p.DisplayName, first) end]], [[	on[p] = h
	if friend then
		h.sense = 0
		h.target = Instance.new("ObjectValue"); h.target.Name = "GF_Target"; h.target.Parent = m
		pose(h, "idle")
		CollectionService:AddTag(m, "GlamrockAllyChar")
	else table.insert(Hunters.list, h) end
	G.api.state[p].unpaid = nil       -- he is in: this one is used
	G.api.one(p, "gold", "in", first)
	for _, v in G.api.alive() do G.api.one(v, "golden", p.DisplayName, first, kind) end]] },
	{ [[			local list = Hunters.unseen(C.FAR[w < 15 and 1 or w < 35 and 2 or 3])
			if #list == 0 and w > 20 then]], [[			local friend = s.golden == "glamrock"       -- u250: he may come in close by, and soon
			local list = Hunters.unseen(friend and 14 or C.FAR[w < 15 and 1 or w < 35 and 2 or 3])
			if #list == 0 and friend and w > 4 then
				list = Hunters.anywhere(8, w > 8)
				if #list == 0 and w > 5 then for _, v in G.api.alive() do       -- no door is open yet: into the room with them
					local at = rootOf(v)
					local room = at and Hunters.roomAt(at.Position) or G.api.floor().rooms[1]
					for _, q in room and room.walk or {} do if (q - at.Position).Magnitude > 6 then table.insert(list, q) end end
				end end
			elseif #list == 0 and w > 20 then]] },
	{ [[function G.join(p)
	G.api.state[p].golden = true
	task.spawn(come, p, true)
end]], [[function G.join(p, kind, failed)
	local s = G.api.state[p]
	s.golden, s.unpaid = kind or "golden", failed
	p:SetAttribute("Suit", s.golden)
	task.spawn(come, p, true)
end
function G.refund(p)       -- u250: the run ended (or they left) before he ever was in: it is still theirs
	local s = G.api.state[p]
	local back = s and s.unpaid
	if not back then return end
	s.unpaid = nil
	task.spawn(back)
	if p.Parent then G.api.one(p, "toast", "you never got in. it is saved for the next time", "cash") end
end]] },
	{ [[function G.forget(p) drop(p); p:SetAttribute("Golden", nil) end]], [[function G.forget(p) G.refund(p); drop(p); p:SetAttribute("Golden", nil) end]] },
},
-- "shadowfreddy" = Golden Freddy with another name, so the report and the jumpscare are right
{ at = "RS", name = "EndlessConfig",
	{ [[goldenfreddy = "GOLDEN FREDDY" }]], [[goldenfreddy = "GOLDEN FREDDY", shadowfreddy = "SHADOW FREDDY" }]] },
	{ [[		goldenfreddy = { 602163388, 0, 1.1, 0.82 },]], [[		shadowfreddy = { 602163388, 0, 1.1, 0.7 },
		goldenfreddy = { 602163388, 0, 1.1, 0.82 },]] },
},
{ at = "RS", name = "EndlessMoves",
	{ [[function M.get(name)]], [[M.shadowfreddy = M.goldenfreddy       -- u250
function M.get(name)]] },
},
{ at = "RS", name = "EndlessScare",
	{ [[S.SCENES = SCENES]], [[SCENES.shadowfreddy = table.clone(SCENES.goldenfreddy); SCENES.shadowfreddy.color = RGB(196, 150, 255)       -- u250
S.SCENES = SCENES]] },
},
{ at = "RS", name = "EndlessFaz",
	{ [[goldenfreddy = 0, bonnie = 1]], [[goldenfreddy = 0, shadowfreddy = 0, bonnie = 1]] },
	{ [[local TINT = { goldenfreddy]], [[local TINT = { shadowfreddy = RGB(176, 110, 255), goldenfreddy]] },
},
{ at = "RS", name = "EndlessReport",
	{ [[	goldenfreddy = "that was one of your friends.]], [[	shadowfreddy = "that was one of your friends. look for two white eyes: that is all you see of him when he vanishes",
	goldenfreddy = "that was one of your friends.]] },
},
{ at = "SP", name = "EndlessWorld",
	{ [[local hunters = tagged("Animatronic", function(m)]], [[VOICE.shadowfreddy = VOICE.goldenfreddy       -- u250
local hunters = tagged("Animatronic", function(m)]] },
	{ [[h.rig.eyesOn ~= false and st ~= "stun", CALM:Lerp(MAD, h.mad)]], [[h.rig.eyesOn ~= false and st ~= "stun", (h.name == "shadowfreddy" and RGB(236, 226, 255) or CALM):Lerp(MAD, h.mad)]] },
	{ [[(mine and 0.45 or 1), range = v.range]], [[(mine and 0.45 or 1) * (m:GetAttribute("Gone") and 0.3 or 1), range = v.range]] },
},
{ at = "SP", name = "EndlessGhost",
	{ [[	if gold then topL.Text, topS.Text = "Golden Freddy", #any > 0 and "you come in as soon as nobody is looking" .. ("."):rep(math.floor(now * 2) % 4) or "nobody left to hunt"]],
	  [[	if gold then       -- u250: which of the three
		local suit = me:GetAttribute("Suit")
		topL.Text = suit == "shadow" and "Shadow Freddy" or suit == "glamrock" and "Glamrock Freddy" or "Golden Freddy"
		topS.Text = #any > 0 and "you come in as soon as nobody is looking" .. ("."):rep(math.floor(now * 2) % 4) or suit == "glamrock" and "nobody left to help" or "nobody left to hunt"]] },
},
{ at = "RS", name = "EndlessIcons",
	{ [[	grab = { { 0.22,]], [[	-- u250
	shadow = { ring(0.5, 0.6, 0.27), ring(0.22, 0.38, 0.09), ring(0.78, 0.38, 0.09), { 0.32, 0.29, 0.68, 0.29 }, { 0.4, 0.29, 0.4, 0.08, 0.6, 0.08, 0.6, 0.29 }, ring(0.39, 0.56, 0.07), ring(0.61, 0.56, 0.07), ring(0.39, 0.56, 0.02), ring(0.61, 0.56, 0.02) },
	glamrock = { ring(0.5, 0.6, 0.27), ring(0.22, 0.38, 0.09), ring(0.78, 0.38, 0.09), { 0.32, 0.29, 0.68, 0.29 }, { 0.4, 0.29, 0.4, 0.08, 0.6, 0.08, 0.6, 0.29 }, ring(0.41, 0.54, 0.03), ring(0.59, 0.54, 0.03), { 0.36, 0.68, 0.43, 0.76, 0.5, 0.78, 0.57, 0.76, 0.64, 0.68, soft = true }, { 0.46, 0.64, 0.54, 0.64 } },
	fist = { { 0.22, 0.4, 0.26, 0.3, 0.7, 0.3, 0.78, 0.4, 0.78, 0.62, 0.66, 0.78, 0.36, 0.78, 0.22, 0.64, 0.22, 0.4 }, { 0.37, 0.3, 0.37, 0.5 }, { 0.5, 0.3, 0.5, 0.5 }, { 0.63, 0.3, 0.63, 0.5 }, { 0.22, 0.56, 0.5, 0.56, 0.56, 0.62, 0.5, 0.68, 0.38, 0.68 }, { 0.5, 0.06, 0.5, 0.18 }, { 0.2, 0.1, 0.27, 0.2 }, { 0.8, 0.1, 0.73, 0.2 } },
	vanish = { ring(0.34, 0.5, 0.1), ring(0.66, 0.5, 0.1), { 0.2, 0.2, 0.32, 0.12 }, { 0.44, 0.08, 0.56, 0.08 }, { 0.68, 0.12, 0.8, 0.2 }, { 0.9, 0.36, 0.92, 0.5 }, { 0.88, 0.66, 0.8, 0.78 }, { 0.68, 0.88, 0.56, 0.92 }, { 0.44, 0.92, 0.32, 0.88 }, { 0.2, 0.78, 0.12, 0.66 }, { 0.08, 0.5, 0.1, 0.36 } },
	grab = { { 0.22,]] },
},
}

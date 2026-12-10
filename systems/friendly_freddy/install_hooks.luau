-- u97 (10 Dec 2026, Stark's Claude): installs the Friendly Freddy hooks into a NIGHT place's existing scripts.
-- Run from the Studio command bar / MCP execute_luau (Edit). Idempotent: every inserted block carries a [u97:...] marker
-- and is skipped when the marker is already there. Every anchor must match exactly once, else that one edit is reported
-- as MISSING and nothing in that script is changed. Backups first: ServerStorage.Backup_u97_FriendlyNight.
-- Night differences: N1 has FreddyBrain + BonnieBrain (Freddy and Bonnie), N2 BonnieBrain (Toy Bonnie) + FoxyBrain +
-- MangleBrain + BBBrain, N3 SpringtrapBrain (+ others); a script that isn't in the place is skipped.
local DRY = (_G :: any).U97_DRY == true   -- set _G.U97_DRY = true first for a dry run: reports anchors, writes nothing
local SES = game:GetService("ScriptEditorService")
local SS = game:GetService("ServerStorage")
local out = {}

local function find1(src: string, anchor: string): (number?, number?)
	local i, j = src:find(anchor, 1, true)
	if not i then return nil, nil end
	if src:find(anchor, (j :: number) + 1, true) then return nil, -1 end
	return i, j
end

type Edit = { kind: string, anchor: string, text: string, marker: string }
local function apply(inst: Instance?, edits: { Edit })
	if not inst then return end
	if inst:IsA("BaseScript") and not inst.Enabled then   -- e.g. Night 3's switched-off FreddyBrain / BonnieBrain
		table.insert(out, inst.Name .. ": disabled, skipped")
		return
	end
	local s = inst :: LuaSourceContainer
	local src = (s :: any).Source :: string
	local changed = false
	for _, e in ipairs(edits) do
		if src:find(e.marker, 1, true) then
			table.insert(out, s.Name .. ": " .. e.marker .. " already in")
			continue
		end
		local i, j = find1(src, e.anchor)
		if not i then
			table.insert(out, s.Name .. ": " .. (j == -1 and "ANCHOR NOT UNIQUE" or "ANCHOR MISSING") .. " for " .. e.marker .. " -> script left unchanged")
			if DRY then continue end   -- a dry run lists every missing anchor
			return
		end
		if e.kind == "after" then
			src = src:sub(1, j) .. e.text .. src:sub(j + 1)
		elseif e.kind == "afterLine" then
			local nl = src:find("\n", j, true) or #src
			src = src:sub(1, nl) .. e.text .. src:sub(nl + 1)
		elseif e.kind == "before" then
			src = src:sub(1, i - 1) .. e.text .. src:sub(i)
		elseif e.kind == "replace" then
			src = src:sub(1, i - 1) .. e.text .. src:sub(j + 1)
		end
		changed = true
		table.insert(out, s.Name .. ": " .. e.marker .. " added")
	end
	if changed then
		local f, err = loadstring(src)
		if not f then table.insert(out, s.Name .. ": COMPILE ERROR, not written: " .. tostring(err)); return end
		if DRY then table.insert(out, s.Name .. ": (dry run, compiles, not written)") else SES:UpdateSourceAsync(s, function() return src end) end
	end
end

local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local SPS = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")

-- backups of every script this touches (disabled copies), once
do
	local bk = SS:FindFirstChild("Backup_u97_FriendlyNight")
	if not bk and not DRY then
		bk = Instance.new("Folder"); bk.Name = "Backup_u97_FriendlyNight"
		-- (a name list, not a list of FindFirstChild results: a nil in the middle would end ipairs early)
		local names = { { SSS, "NightProducts" }, { RS, "Monetization" }, { SPS, "CombatClient" }, { SSS, "FreddyBrain" },
			{ SSS, "BonnieBrain" }, { SSS, "FoxyBrain" }, { SSS, "MangleBrain" }, { SSS, "BBBrain" }, { SSS, "SpringtrapBrain" },
			{ SPS, "FreddyView" }, { SPS, "FoxyView" }, { RS, "BBAnimator" }, { RS, "MangleAnimator" }, { SSS, "GoldenFreddyService" },
			{ RS, "GoldenFreddyAnimator" }, { SPS, "GoldenFreddyClient" } }
		for _, pair in ipairs(names) do
			local s = (pair[1] :: Instance):FindFirstChild(pair[2])
			if s then
				local c = s:Clone()
				if c:IsA("BaseScript") then c.Disabled = true end
				c.Name = s.Parent.Name .. "_" .. s.Name
				c.Parent = bk
			end
		end
		bk.Parent = SS
		table.insert(out, "backup: ServerStorage.Backup_u97_FriendlyNight (" .. #bk:GetChildren() .. " scripts)")
	end
end

local KO_LOAD = [==[
-- u97 [u97:ko-load] (10 Dec 2026, Stark's Claude): Friendly Freddy's knockout pose (ReplicatedStorage.KnockoutPose)
local KO: any = nil
task.spawn(function()
	local m = game:GetService("ReplicatedStorage"):WaitForChild("KnockoutPose", 30)
	if m then local ok, r = pcall(require, m); if ok then KO = r end end
end)
]==]

------------------------------------------------------------------------------------------- products, inventory
apply(SSS:FindFirstChild("NightProducts"), {
	{ kind = "afterLine", marker = "[u97:friendly-receipt]",
		anchor = "if okP and resP == Enum.ProductPurchaseDecision.PurchaseGranted then handled[r.PurchaseId] = true; return resP end",
		text = [==[
		-- u97 [u97:friendly-receipt] (10 Dec 2026, Stark's Claude): Friendly Animatronic figures (FriendlyFreddyService, ServerStorage.FriendlyReceipt)
		local fr = game:GetService("ServerStorage"):FindFirstChild("FriendlyReceipt") :: BindableFunction?
		local okF, resF = pcall(function() return fr and fr:Invoke(r) end)
		if okF and resF == Enum.ProductPurchaseDecision.PurchaseGranted then handled[r.PurchaseId] = true; return resF end
]==] },
})
apply(RS:FindFirstChild("Monetization"), {
	{ kind = "before", marker = "M.Products.friendly", anchor = "M.TeamReviveTiers =",
		text = "M.Products.friendly = 3742605118   -- u97 (10 Dec 2026, Stark's Claude): Friendly Animatronic, 80 R$: one Glamrock Freddy action figure per purchase (FriendlyFigureStore)\n" },
})
apply(SPS:FindFirstChild("CombatClient"), {
	{ kind = "afterLine", marker = "[u97:slot]", anchor = "{ id = \"cupcake\", name = \"Chica's Cupcake\"",
		text = [==[
	-- u97 [u97:slot] (10 Dec 2026, Stark's Claude): Friendly Freddy action figures (FriendlyFreddyService). Click sets him down.
	{ id = "friendly", name = "Glamrock Freddy", tag = "FRD", col = Color3.fromRGB(255, 190, 80), count = function() return tool("friendly") end },
]==] },
	{ kind = "afterLine", marker = "[u97:use]", anchor = "if rel and rel:IsA(\"RemoteEvent\") then rel:FireServer() end",
		text = [==[
	elseif id == "friendly" and not busy() then   -- u97 [u97:use]: set Friendly Freddy down; FriendlyFreddyService checks everything
		local r = RS:FindFirstChild("FriendlyRemotes")
		local dep = r and r:FindFirstChild("Deploy")
		if dep and dep:IsA("RemoteEvent") then dep:FireServer() end
]==] },
	{ kind = "replace", marker = "[u97:icon]", anchor = "if sl.id == \"cupcake\" then   -- u87:",
		text = "if sl.id == \"cupcake\" or sl.id == \"friendly\" then   -- [u97:icon] u97: Friendly Freddy's action figure (ReplicatedStorage.FriendlyFreddyFigure) the same way. u87:" },
	{ kind = "replace", marker = "\"FriendlyFreddyFigure\" else \"CupcakeCompanion\"", anchor = "local src = RS:FindFirstChild(\"CupcakeCompanion\")",
		text = "local src = RS:FindFirstChild(if sl.id == \"friendly\" then \"FriendlyFreddyFigure\" else \"CupcakeCompanion\")" },
})

------------------------------------------------------------------------------------------- brains: the "knockout" command
-- Toy Bonnie (N2) / Bonnie (N1): BonnieBrain. Freddy (N1): FreddyBrain. Springtrap (N3): SpringtrapBrain (same template).
-- Single-quoted source.
local function bonnieLike(name: string)
	apply(SSS:FindFirstChild(name), {
		{ kind = "afterLine", marker = "[u97:ko-vars]", anchor = "local stunUntil = 0",
			text = "local koUntil, koWasOn = 0, false                -- u97 [u97:ko-vars] (10 Dec 2026, Stark's Claude): knocked out by Friendly Freddy until (os.clock())\n" },
		{ kind = "afterLine", marker = "[u97:ko-cmd]", anchor = "model:SetAttribute('StunnedUntil', workspace:GetServerTimeNow() + arg)",
			text = [==[
	elseif cmd == 'knockout' and type(arg) == 'number' then
		-- u97 [u97:ko-cmd] (10 Dec 2026, Stark's Claude): Friendly Freddy punched him on the head: down for exactly arg
		-- seconds (State 'knocked'; ReplicatedStorage.KnockoutPose draws the fall, dizzy stars and get-up on every screen)
		koUntil = os.clock() + arg
]==] },
		{ kind = "before", marker = "[u97:ko-ok]", anchor = "-- main loop -",
			text = "model:SetAttribute('KO_OK', true)   -- u97 [u97:ko-ok]: FriendlyFreddyService sends 'knockout' (not the taser's 'stun') to a brain that has this\n\n" },
		{ kind = "before", marker = "[u97:ko-tick]", anchor = "\t-- tasered: frozen in place",
			text = [==[
	-- u97 [u97:ko-tick]: knocked out by Friendly Freddy: lies still (no moving, seeing or catching) for exactly the knockout,
	-- then gets up and patrols on, like after a taser hit
	if now < koUntil then
		koWasOn = true
		mv = damp(mv, 0, 14, dt); fz = damp(fz, 1, 14, dt)
		velX, velZ = 0, 0
		model:SetAttribute('Moving', mv); model:SetAttribute('Frozen', fz); model:SetAttribute('Speed', 0)
		model:SetAttribute('VelX', 0); model:SetAttribute('VelZ', 0); model:SetAttribute('State', 'knocked')
		return
	elseif koWasOn then
		koWasOn = false
		if state ~= 'catch' or swipedAt then
			state, target, stateT, tpatrol, swipedAt = 'patrol', nil, 0, 0, nil
			routeI = nearestRoute(); resetPath()
		end
	end
]==] },
	})
end
bonnieLike("BonnieBrain")
bonnieLike("FreddyBrain")
bonnieLike("SpringtrapBrain")   -- Night 3: Springtrap's brain is the same template (single quotes, same anchors)

apply(SSS:FindFirstChild("FoxyBrain"), {
	{ kind = "before", marker = "[u97:ko-vars]", anchor = "-- dev / control hooks (server-only): ServerStorage.FoxyControl",
		text = "local koLen, koResume, koPrevT = 2.5, \"run\", 0   -- u97 [u97:ko-vars] (10 Dec 2026, Stark's Claude): Friendly Freddy's knockout\n" },
	{ kind = "afterLine", marker = "[u97:ko-cmd]", anchor = "if state == \"run\" then target = arg end",
		text = [==[
	elseif cmd == "knockout" and type(arg) == "number" then
		-- u97 [u97:ko-cmd]: Friendly Freddy punched him on the head: down for exactly arg seconds, then he carries on
		if state == "run" or state == "return" or state == "stagger" then
			koLen, koResume, koPrevT = arg, (if state == "run" then "run" else "return"), stateT
			speed, vel = 0, Vector3.zero
			table.clear(flashes)
			setState("knocked")
		end
]==] },
	{ kind = "before", marker = "[u97:ko-ok]", anchor = "local pubAcc = 0\n",
		text = "model:SetAttribute(\"KO_OK\", true)   -- u97 [u97:ko-ok]: FriendlyFreddyService sends \"knockout\" (not the taser's \"stun\")\n" },
	{ kind = "replace", marker = "state == \"stagger\" or state == \"knocked\") and 1 or 0", anchor = "(state == \"caged\" or state == \"stagger\") and 1 or 0",
		text = "(state == \"caged\" or state == \"stagger\" or state == \"knocked\") and 1 or 0" },
	{ kind = "before", marker = "[u97:ko-tick]", anchor = "\telseif state == \"stagger\" then\n\t\tvel = Vector3.zero\n",
		text = [==[
	elseif state == "knocked" then
		-- u97 [u97:ko-tick]: knocked out by Friendly Freddy: lies still, then back on the run (same target) or home
		vel = Vector3.zero
		if stateT >= koLen then
			if koResume == "run" and target then
				waypoints, wpI = {}, 1
				speed = 0
				setState("run")
				stateT = math.max(koPrevT, 0.3)
			else
				goHome()
			end
		end
]==] },
})

apply(SSS:FindFirstChild("MangleBrain"), {
	{ kind = "afterLine", marker = "[u97:ko-vars]", anchor = "local stunUntil = 0\n",
		text = "local koUntil = 0                      -- u97 [u97:ko-vars] (10 Dec 2026, Stark's Claude): Friendly Freddy's knockout (os.clock())\n" },
	{ kind = "afterLine", marker = "[u97:ko-cmd]", anchor = "if surf == \"C\" then startAir(\"F\", \"stunned\", STUN_FALL) else setState(\"stunned\") end",
		text = [==[
	elseif cmd == "knockout" and type(arg) == "number" then
		-- u97 [u97:ko-cmd]: Friendly Freddy punched it on the head: down for exactly arg seconds (dropped off the ceiling
		-- first, like the taser); every screen flips it onto its back (KnockoutPose, KOStyle "flip")
		koUntil = os.clock() + arg
		path = nil
		if surf == "C" then startAir("F", "knocked", STUN_FALL) else setState("knocked") end
]==] },
	{ kind = "before", marker = "[u97:ko-ok]", anchor = "-- every night: back above the stage, asleep until",
		text = "model:SetAttribute(\"KO_OK\", true); model:SetAttribute(\"KOStyle\", \"flip\")   -- u97 [u97:ko-ok]: Friendly Freddy knocks it out with \"knockout\"\n\n" },
	{ kind = "replace", marker = "stunUntil = 0; koUntil = 0", anchor = "wakeAt = math.huge; stunUntil = 0\n",
		text = "wakeAt = math.huge; stunUntil = 0; koUntil = 0   -- u97\n" },
	{ kind = "replace", marker = "state ~= \"stunned\" and state ~= \"knocked\" and state ~= \"air\" and state ~= \"outside\"",
		anchor = "state ~= \"stunned\" and state ~= \"air\" and state ~= \"outside\"",
		text = "state ~= \"stunned\" and state ~= \"knocked\" and state ~= \"air\" and state ~= \"outside\"" },
	{ kind = "replace", marker = "state ~= \"stunned\" and state ~= \"knocked\" and state ~= \"dormant\" and state ~= \"route\"",
		anchor = "state ~= \"stunned\" and state ~= \"dormant\" and state ~= \"route\"",
		text = "state ~= \"stunned\" and state ~= \"knocked\" and state ~= \"dormant\" and state ~= \"route\"" },
	{ kind = "before", marker = "[u97:ko-tick]", anchor = "\telseif state == \"strike\" then\n\t\tspeed = 0\n",
		text = [==[
	elseif state == "knocked" then
		-- u97 [u97:ko-tick]: knocked out by Friendly Freddy: on its back until koUntil, then it scurries off (as after a stun)
		speed = 0
		if now >= koUntil then
			setState("lurk"); lurkUntil = now + 2
			fleeFrom = Vector3.new(px, 0, pz)
		end
]==] },
})

apply(SSS:FindFirstChild("BBBrain"), {
	{ kind = "before", marker = "[u97:ko-vars]", anchor = "-- CombatService: \"stun\" (taser) -> he squeals and is gone",
		text = "local koUntil, koResume = 0, \"approach\"   -- u97 [u97:ko-vars] (10 Dec 2026, Stark's Claude): Friendly Freddy's knockout\n" },
	{ kind = "replace", marker = "[u97:ko-cmd]",
		anchor = "(control :: BindableEvent).Event:Connect(function(cmd: string)\n\tif (cmd == \"stun\" or cmd == \"bonk\") and state ~= \"hidden\" then\n\t\tbbfx:FireAllClients(\"zapped\", Vector3.new(pos.X, 2, pos.Z))\n\t\tvanish()\n\tend\nend)\n",
		text = [==[
(control :: BindableEvent).Event:Connect(function(cmd: string, arg: any)
	if (cmd == "stun" or cmd == "bonk") and state ~= "hidden" then
		bbfx:FireAllClients("zapped", Vector3.new(pos.X, 2, pos.Z))
		vanish()
	elseif cmd == "knockout" and type(arg) == "number" and state ~= "hidden" then
		-- u97 [u97:ko-cmd]: Friendly Freddy punched him on the head: down for exactly arg seconds (KnockoutPose on every
		-- screen), then he carries on (or runs off with what he stole)
		koUntil = os.clock() + arg
		koResume = if state == "flee" or state == "steal" then "flee" else "approach"
		setState("knocked")
	end
end)
model:SetAttribute("KO_OK", true)   -- u97: FriendlyFreddyService sends "knockout" (not "stun", which makes him vanish)
]==] },
	{ kind = "before", marker = "[u97:ko-tick]", anchor = "\telseif state == \"steal\" then\n\t\tif stateT > 0.7 then setState(\"flee\") end",
		text = [==[
	elseif state == "knocked" then
		-- u97 [u97:ko-tick]: knocked out by Friendly Freddy
		if now >= koUntil then setState(koResume) end
]==] },
})

------------------------------------------------------------------------------------------- renderers: the fall
apply(SPS:FindFirstChild("FreddyView"), {
	{ kind = "afterLine", marker = "[u97:ko-load]", anchor = "local RS = game:GetService(\"ReplicatedStorage\")", text = KO_LOAD },
	{ kind = "afterLine", marker = "[u97:ko-parts]", anchor = "local seedBase = #model.Name * 1.3",
		text = "\tlocal koParts: { BasePart }? = nil   -- u97 [u97:ko-parts]\n" },
	{ kind = "after", marker = "[u97:ko-post]", anchor = "\t\t\tp.CFrame = head.CFrame * rel\n\t\tend\n",
		text = [==[
		-- u97 [u97:ko-post]: knocked out by Friendly Freddy: the whole posed body topples over (KnockoutPose)
		if KO and model:GetAttribute("KnockedUntil") then
			if not koParts then
				local list = { pelvis }
				for _, n in ipairs(ORDER) do table.insert(list, parts[n]) end
				for p in pairs(pupils) do table.insert(list, p) end
				koParts = list
			end
			KO.post(model, koParts :: { BasePart }, Vector3.new(xc, FLOOR_Y + yc, zc))
		end
]==] },
})
apply(SPS:FindFirstChild("FoxyView"), {
	{ kind = "afterLine", marker = "[u97:ko-load]", anchor = "local RS = game:GetService(\"ReplicatedStorage\")",
		text = KO_LOAD .. "local koParts: { BasePart }? = nil\n" },
	{ kind = "afterLine", marker = "[u97:ko-post]", anchor = "\teyeBall.CFrame = head.CFrame * EYE_OFFSET",
		text = [==[
	-- u97 [u97:ko-post]: knocked out by Friendly Freddy: the whole posed body topples over (KnockoutPose)
	if KO and model:GetAttribute("KnockedUntil") then
		if not koParts then
			local list = { pelvis, eyeBall }
			for _, n in ipairs(ORDER) do table.insert(list, parts[n]) end
			koParts = list
		end
		KO.post(model, koParts :: { BasePart }, Vector3.new(xc, FLOOR_Y + yc, zc))
	end
]==] },
})
apply(RS:FindFirstChild("BBAnimator"), {
	{ kind = "afterLine", marker = "[u97:ko-load]", anchor = "local RS = game:GetService(\"ReplicatedStorage\")", text = KO_LOAD },
	{ kind = "afterLine", marker = "[u97:ko-parts]", anchor = "local HIDE = CFrame.new(0, -200, 0)",
		text = "\tlocal koParts: { BasePart }? = nil   -- u97 [u97:ko-parts]\n" },
	{ kind = "after", marker = "[u97:ko-post]", anchor = "\t\t\tp.part.CFrame = root * (segCF[p.seg] or hip) * p.rest\n\t\tend\n",
		text = [==[
		-- u97 [u97:ko-post]: knocked out by Friendly Freddy: topples over (KnockoutPose)
		if KO and model:GetAttribute("KnockedUntil") then
			if not koParts then
				local list = {}
				for _, p in ipairs(pieces) do table.insert(list, p.part) end
				koParts = list
			end
			KO.post(model, koParts :: { BasePart }, Vector3.new(x, ground, z))
		end
]==] },
})
apply(RS:FindFirstChild("MangleAnimator"), {
	{ kind = "afterLine", marker = "[u97:ko-load]", anchor = "local RS = game:GetService(\"ReplicatedStorage\")", text = KO_LOAD },
	{ kind = "before", marker = "[u97:ko-post]", anchor = "\t\tworkspace:BulkMoveTo(partList, cfs, Enum.BulkMoveMode.FireCFrameChanged)",
		text = [==[
		-- u97 [u97:ko-post] (10 Dec 2026, Stark's Claude): knocked out by Friendly Freddy: flipped onto its back
		-- (KnockoutPose "flip") once it has dropped off the ceiling
		if KO and model:GetAttribute("KnockedUntil") and ((model:GetAttribute("MAir") :: number?) or -1) < 0 then
			KO.apply(model, cfs, base, { style = "flip", h = BODY_H })
		end
]==] },
})

------------------------------------------------------------------------------------------- Golden Freddy
apply(SSS:FindFirstChild("GoldenFreddyService"), {
	{ kind = "before", marker = "[u97:ko-fn]", anchor = "------------------------------------------------------------------------------------------------- spawn point",
		text = [==[
------------------------------------------------------------------------------------------------- knockout
-- u97 [u97:ko-fn] (10 Dec 2026, Stark's Claude): a Friendly Freddy (FriendlyFreddyService) punched him on the head: he
-- drops whoever he is holding and lies flat (GoldenFreddyAnimator "knockout" + ReplicatedStorage.KnockoutPose), anchored
-- so his collidable torso and head can't fight the floor, and is back up exactly `seconds` later
local function knockout(g: GF, seconds: number)
	if active[g.plr] ~= g or g.state == "finish" then return end
	g.stunUntil = os.clock() + seconds
	if g.victim then
		local v = g.victim
		freeVictim(g, true)
		if v and v.Parent then announce(v.DisplayName .. " was rescued by a Friendly Freddy!") end
	end
	setState(g, "knockout")
	g.hrp.AssemblyLinearVelocity = Vector3.zero
	g.hrp.Anchored = true
	local tok = g.token
	task.delay(seconds, function()
		if g.hrp.Parent then
			g.hrp.Anchored = false
			pcall(function() g.hrp:SetNetworkOwner(g.plr) end)
		end
		if active[g.plr] == g and g.token == tok then setState(g, "idle") end
	end)
end

]==] },
	{ kind = "replace", marker = "[u97:ko-ctl]", anchor = "if cmd == \"stun\" and type(arg) == \"number\" and arg > 0 and arg < 30 then stun(g, arg) end",
		text = "if cmd == \"stun\" and type(arg) == \"number\" and arg > 0 and arg < 30 then stun(g, arg)\n\t\telseif cmd == \"knockout\" and type(arg) == \"number\" and arg > 0 and arg < 30 then knockout(g, arg) end   -- [u97:ko-ctl] Friendly Freddy" },
	{ kind = "afterLine", marker = "[u97:ko-ok]", anchor = "char:SetAttribute(\"GF_UserId\", plr.UserId)",
		text = "\tchar:SetAttribute(\"KO_OK\", true)   -- u97 [u97:ko-ok]: FriendlyFreddyService knocks him out with \"knockout\"\n" },
})
apply(RS:FindFirstChild("GoldenFreddyAnimator"), {
	{ kind = "afterLine", marker = "[u97:ko-load]", anchor = "local RunService = game:GetService(\"RunService\")", text = KO_LOAD },
	{ kind = "replace", marker = "[u97:ko-pose]", anchor = "\t\tP.RightFingersJoint = A(0, 0, -55)\n\tend\n",
		text = [==[
		P.RightFingersJoint = A(0, 0, -55)
	elseif state == "knockout" then
		-- u97 [u97:ko-pose] (10 Dec 2026, Stark's Claude): punched out by Friendly Freddy: limp, arms flung out, head lolled,
		-- as much as the fall (below) has tipped him over
		local k = 1
		if KO then
			local kt, klen = KO.state(c)
			k = kt and clamp(KO.curve(kt, klen) / rad(84), 0, 1) or 0
		end
		local function L(n, cf) P[n] = (P[n] or CFrame.identity):Lerp(cf, k) end
		L("Waist", A(-8, 0, 5)); L("Neck", A(-20 + sin(clock * 3) * 2, 14, 16)); L("Jaw", A(-24, 0, 0))
		L("LeftShoulder", A(-10, 0, -45)); L("RightShoulder", A(-10, 0, 45))
		L("LeftElbow", A(14, 0, 0)); L("RightElbow", A(14, 0, 0))
		L("LeftHip", A(16, 0, -6)); L("RightHip", A(8, 0, 6))
		L("LeftKnee", A(-12, 0, 0)); L("RightKnee", A(-20, 0, 0))
		L("LeftFingersJoint", A(0, 0, 30)); L("RightFingersJoint", A(0, 0, -30))
	end
]==] },
	{ kind = "before", marker = "[u97:ko-fall]", anchor = "\tself:apply(P)\nend\n\nreturn Animator",
		text = [==[
	-- u97 [u97:ko-fall]: knocked out: the whole posed body turns over about his heels (KnockoutPose; the server anchors him
	-- meanwhile), with the dizzy stars and the landing clank
	if KO and c:GetAttribute("KnockedUntil") then
		local hum = c:FindFirstChildOfClass("Humanoid")
		local rootM = self.m.Root
		if hum and rootM and rootM.Part0 then
			local hrp = self.root
			local feet = hrp.Position - Vector3.new(0, hum.HipHeight + hrp.Size.Y / 2, 0)
			local K = KO.transform(c, feet)
			if K then
				local base = rootM.Part0.CFrame * rootM.C0
				P.Root = base:Inverse() * K * base * (P.Root or CFrame.identity)
			end
			KO.fx(c, K, feet, 10.5)
		end
	end
]==] },
})
apply(SPS:FindFirstChild("GoldenFreddyClient"), {
	{ kind = "replace", marker = "[u97:ko-cam]", anchor = "\tif state == \"activate\" then\n\t\t-- powering on: the view is his head's own",
		text = "\tif state == \"activate\" or state == \"knockout\" then   -- [u97:ko-cam] u97: knocked out by Friendly Freddy, the view falls with his head\n\t\t-- powering on: the view is his head's own" },
	{ kind = "before", marker = "[u97:ko-hud]", anchor = "\telseif state == \"activate\" then\n\t\tstatus.Text = \"POWERING ON...\"",
		text = "\telseif state == \"knockout\" then   -- u97 [u97:ko-hud]\n\t\tstatus.Text = \"KNOCKED OUT!\"; status.TextColor3 = Color3.fromRGB(255, 214, 70); prompt.Text = \"\"\n" },
})

return table.concat(out, "\n")

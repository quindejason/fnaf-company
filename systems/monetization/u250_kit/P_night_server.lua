return {
{ at = "SSS", name = "NightProducts",
	{ "local handled: { [string]: boolean } = {}", [[-- u250: the KnockoutItems products. Shadow / Glamrock Freddy come back at once when they can (else saved); the rest goes to the account
do
	local K = require(RS:WaitForChild("KnockoutItems")) :: any
	local SSv = game:GetService("ServerStorage")
	local SAY = { punchbox = "Punch Box added. Hold it and use it to set it down.", punchbox3 = "3 Punch Boxes added.",
		shutdown = "Shutdown Remote added.", ko_kit = "Knockout Kit added.", monster_pack = "Monster Pack saved. Use one any time you go down." }
	for key, id in pairs(K.IDS) do
		if id ~= 0 then
			GRANT[id] = function(plr, rid)
				if key == "glamrock" or key == "shadow" then
					local fn = SSv:FindFirstChild("GoldenFreddyRevive") :: BindableFunction?
					if fn and fn:Invoke(plr, { kind = key }) then return end
					assert(keep(plr, key, rid), key .. " not saved")
					return
				end
				local items = K.GRANTS[key]
				assert(Bank.grantAll(plr.UserId, items, rid), key .. " not saved")
				if items.friendly then
					local fr = SSv:FindFirstChild("FriendlyReceipt") :: BindableFunction?
					assert(fr and fr:Invoke({ PlayerId = plr.UserId, ProductId = M.Products.friendly, PurchaseId = rid .. "-fr", CurrencySpent = 0 })
						== Enum.ProductPurchaseDecision.PurchaseGranted, "figure not saved")
				end
				if toast then toast:FireClient(plr, SAY[key]) end
			end
		end
	end
end

local handled: { [string]: boolean } = {}]] },
	{ [[assert(Bank.grant(plr.UserId, "revive", M.RevivePackSize or 5, rid), "revive pack not saved")]], [[assert(Bank.grantAll(plr.UserId, { revive = M.RevivePackSize or 5, shutdown = 1 }, rid), "revive pack not saved")   -- u250: and a Shutdown Remote]] },
	{ [[" revives saved on your account."]], [[" revives and a Shutdown Remote saved on your account."]] },
	{ [[if (kind ~= "revive" and kind ~= "golden") or using[plr] then]], [[if (kind ~= "revive" and kind ~= "golden" and kind ~= "shadow" and kind ~= "glamrock") or using[plr] then]] },
	{ "pcall(function() return fn:Invoke(plr) end)", "pcall(function() return fn:Invoke(plr, { kind = kind }) end)" },
},
{ at = "SSS", name = "FoxyBrain", opt = true,   -- Night 4: he could kill a player who came back as Golden Freddy; Fredbear and Chica never could
	{ [[	return h ~= nil and h.Health > 0
end
-- u114: no stacking.]], [[	return h ~= nil and h.Health > 0 and not pl:GetAttribute("GoldenFreddy") and not pl:GetAttribute("GF_Captive")   -- u250
end
-- u114: no stacking.]] },
},
{ at = "SSS", name = "CombatService",
	{ [[{ name = "Golden Freddy", control]], [[{ name = m:GetAttribute("DisplayName") or "Golden Freddy", control]] },
},
{ at = "SSS", name = "GoldenFreddyService",
	{ [[local VanZone: any = require(RS:WaitForChild("VanZone"))]], [[local VanZone: any = require(RS:WaitForChild("VanZone"))
-- u250 (Brady): three animatronics to come back as. kind = "golden" (the original), "shadow" (the same hunter, who can vanish) or
-- "glamrock" (on the crew's side: he can't grab, he punches the other animatronics out). Numbers: ReplicatedStorage.KnockoutItems.
-- Glamrock's rig is Golden's, invisible, and he is NOT in the GoldenFreddyChar tag, so nothing of the crew's treats him as an enemy;
-- GlamrockAllyClient draws the real Freddy over it. Player attribute GF_Kind, character attribute GF_Kind.
local K: any = require(RS:WaitForChild("KnockoutItems"))
local Kit: any = require(SS:WaitForChild("KnockoutKit"))]] },
	{ "	fastFor: number,\n", "	fastFor: number,\n	kind: string, info: any, nextPunch: number, vanishUntil: number, nextVanish: number, nearAcc: number, target: ObjectValue?,   -- u250\n" },
	{ [[return false, "Already Golden Freddy." end]], [[return false, "Already an animatronic." end]] },
	{ [[return false, "Nobody is left alive to hunt."]], [[return false, "Nobody is left alive."]] },
	{ [[	plr:SetAttribute("GoldenFreddy", nil)
	if plr.Parent == Players then]], [[	plr:SetAttribute("GoldenFreddy", nil)
	plr:SetAttribute("GF_Kind", nil)
	if plr.Parent == Players then]] },
	{ [[announce(v.DisplayName .. " broke free while Golden Freddy was stunned!")]], [[announce(v.DisplayName .. " broke free while " .. g.info.name .. " was stunned!")]] },
	{ [[	g.stunUntil = os.clock() + seconds
	g.char:SetAttribute("StunnedUntil", now() + seconds)]], [[	g.stunUntil = os.clock() + seconds
	endVanish(g)
	g.char:SetAttribute("StunnedUntil", now() + seconds)]] },
	{ [[local function stun(g: GF, seconds: number)]], [[local function endVanish(g: GF)   -- u250
	if g.vanishUntil <= os.clock() then return end
	g.vanishUntil = 0
	g.nextVanish = os.clock() + K.VANISH.COOLDOWN
	g.lastGrab = os.clock() - C.GRAB_COOLDOWN + K.VANISH.SETTLE   -- seen for a moment before he can grab
	g.char:SetAttribute("GF_VanishUntil", now())
	g.char:SetAttribute("GF_VanishReady", now() + K.VANISH.COOLDOWN)
end
local function stun(g: GF, seconds: number)]] },
	{ [[announce(v.DisplayName .. " was rescued by a Friendly Freddy!")]], [[announce(v.DisplayName .. " was rescued!")]] },
	{ [[	g.stunUntil = os.clock() + seconds
	if g.victim then]], [[	g.stunUntil = os.clock() + seconds
	endVanish(g)
	if g.victim then]] },
	{ [[local function start(plr: Player, dev: boolean?): (boolean, string?)]], [[local function start(plr: Player, dev: boolean?, kindIn: string?): (boolean, string?)
	local kind = if kindIn and K.KINDS[kindIn] then kindIn else "golden"
	local info = K.KINDS[kind] ]] },
	{ [[	local template = SS:FindFirstChild("GoldenFreddyRig") :: Model?]], [[	local template = ((if kind == "shadow" then SS:FindFirstChild("ShadowFreddyRig") else nil) or SS:FindFirstChild("GoldenFreddyRig")) :: Model?]] },
	{ [[	char:SetAttribute("KO_OK", true)   -- u97]], [[	char:SetAttribute("GF_Kind", kind); plr:SetAttribute("GF_Kind", kind)   -- u250
	char:SetAttribute("DisplayName", info.name)
	if kind == "glamrock" then
		for _, d in ipairs(char:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 1; d.CastShadow = false end end
	end
	char:SetAttribute("KO_OK", true)   -- u97]] },
	{ [[	hum.DisplayName = "Golden Freddy"]], [[	hum.DisplayName = info.name]] },
	{ [[	CollectionService:AddTag(char, "GoldenFreddyChar")]], [[	CollectionService:AddTag(char, if kind == "glamrock" then "GlamrockAllyChar" else "GoldenFreddyChar")]] },
	{ [[lastGrab = 0, stunUntil = 0, control = control, conns = {}, fastFor = 0,]], [[lastGrab = 0, stunUntil = 0, control = control, conns = {}, fastFor = 0,
		kind = kind, info = info, nextPunch = 0, vanishUntil = 0, nextVanish = 0, nearAcc = 0, target = nil,]] },
	{ [[	plr:SetAttribute("GoldenFreddyTokens", nil)
	plr:SetAttribute("GoldenFreddy", true)]], [[	if kind == "glamrock" then
		local t = Instance.new("ObjectValue"); t.Name = "GF_Target"; t.Parent = char; g.target = t
	end
	if kind == "golden" then plr:SetAttribute("GoldenFreddyTokens", nil) end
	plr:SetAttribute("GoldenFreddy", true)]] },
	{ [[	announce(plr.DisplayName .. (wasAlive and " has turned into GOLDEN FREDDY..." or " has come back as GOLDEN FREDDY..."))]],
	  [[	announce(plr.DisplayName .. (if kind == "glamrock" then " is back as GLAMROCK FREDDY. He's on your side!"
		else (if wasAlive then " has turned into " else " has come back as ") .. info.title .. "..."))]] },
	{ [[pcall(start, plr, dev)]], [[pcall(start, plr, dev, type(opts) == "table" and opts.kind or nil)]] },
	{ [[	if g.state ~= "idle" or g.victim or g.body or os.clock() - g.lastGrab < C.GRAB_COOLDOWN then return end]],
	  [[	if g.kind == "glamrock" or g.vanishUntil > os.clock() then return end   -- u250
	if g.state ~= "idle" or g.victim or g.body or os.clock() - g.lastGrab < C.GRAB_COOLDOWN then return end]] },
	{ [[announce(string.format("Golden Freddy caught %s!", target.DisplayName))]], [[announce(string.format("%s caught %s!", g.info.name, target.DisplayName))]] },
	{ [[v:SetAttribute("KilledBy", "Golden Freddy")]], [[v:SetAttribute("KilledBy", g.info.name)]] },
	{ [[;(remote :: RemoteEvent).OnServerEvent:Connect(]], [[-- u250: Glamrock Freddy's punch. The server picks who it lands on; swinging at nothing costs only a moment
local function tryPunch(g: GF)
	local P = K.PUNCH
	if g.kind ~= "glamrock" or g.state ~= "idle" or os.clock() < g.nextPunch then return end
	local look = flat(g.hrp.CFrame.LookVector).Unit
	local a, head = Kit.nearest(g.hrp.Position, P.RANGE, look, 0.1, g.plr.UserId)
	local cd = if a then P.COOLDOWN else P.WHIFF
	g.nextPunch = os.clock() + cd
	g.char:SetAttribute("GF_PunchReady", now() + cd)
	local style = "jab"
	if a and head then
		local up = head.Y - (g.hrp.Position.Y - g.hum.HipHeight - g.hrp.Size.Y / 2)
		style = if up < 4.8 then "hammer" elseif up > 9.6 then "uppercut" else "jab"
	end
	g.char:SetAttribute("GF_Style", style)
	if g.target then g.target.Value = a and a.model or nil end
	setState(g, "windup")
	local tok = g.token
	task.delay(P.WIND, function()
		if active[g.plr] ~= g or g.token ~= tok then return end
		setState(g, "strike")
		local tok2, hit = g.token, false
		task.delay(P.HIT_DELAY, function()
			if active[g.plr] ~= g or not a or not Kit.ready(a, g.plr.UserId) then return end
			local at = Kit.points(a)
			if not at or flat(at - g.hrp.Position).Magnitude > P.HIT_RANGE then return end
			hit = true
			Kit.knock(a, P.KO, g.hrp.Position, g.char)
			g.plr:SetAttribute("GFSaves", ((g.plr:GetAttribute("GFSaves") :: number?) or 0) + 1)
			announce(g.plr.DisplayName .. " knocked out " .. Kit.nameOf(a) .. "!")
		end)
		task.delay(P.STRIKE, function()
			if active[g.plr] ~= g or g.token ~= tok2 then return end
			if a and not hit then g.nextPunch = os.clock() + P.WHIFF; g.char:SetAttribute("GF_PunchReady", now() + P.WHIFF) end
			setState(g, "idle")
		end)
	end)
end
local function tryVanish(g: GF)
	if g.kind ~= "shadow" or g.state ~= "idle" or g.victim or g.body then return end
	if g.vanishUntil > os.clock() then endVanish(g); return end
	if os.clock() < g.nextVanish then return end
	local t = os.clock() + K.VANISH.TIME
	g.vanishUntil = t
	g.nextVanish = t
	g.char:SetAttribute("GF_VanishUntil", now() + K.VANISH.TIME)
	task.delay(K.VANISH.TIME - 0.05, function() if active[g.plr] == g and g.vanishUntil == t then endVanish(g) end end)
end

;(remote :: RemoteEvent).OnServerEvent:Connect(]] },
	{ [[	elseif cmd == "finish" then
		tryFinish(g)]], [[	elseif cmd == "punch" then tryPunch(g)   -- u250
	elseif cmd == "vanish" then tryVanish(g)
	elseif cmd == "wave" and g.kind == "glamrock" then
		if g.state ~= "idle" then return end
		setState(g, "wave")
		local tok = g.token
		task.delay(1.6, function() if active[g.plr] == g and g.token == tok then setState(g, "idle") end end)
	elseif cmd == "finish" then
		tryFinish(g)]] },
	{ [[		if free then ws = (g.victim or g.body) and C.CARRY_WALK_SPEED or C.WALK_SPEED end]], [[		if free then ws = (g.victim or g.body) and C.CARRY_WALK_SPEED or g.info.walk end
		if g.vanishUntil > os.clock() then ws = K.VANISH.WALK end   -- u250
		if g.kind == "glamrock" then
			if g.state == "windup" then ws = 14 elseif g.state == "wave" then ws = 9 elseif g.state == "strike" then ws = 3 end
			free = free or g.state == "windup" or g.state == "wave"   -- he still turns while he swings
			g.nearAcc += dt
			if g.nearAcc > 0.2 then   -- who is close enough to punch, and where the nearest one is (his HUD)
				g.nearAcc = 0
				local a, head, d = Kit.nearest(p, 220, nil, nil, plr.UserId)
				g.char:SetAttribute("GF_NearName", a and Kit.nameOf(a) or nil)
				g.char:SetAttribute("GF_NearPos", head)
				g.char:SetAttribute("GF_CanPunch", a ~= nil and d <= K.PUNCH.RANGE and Kit.nearest(p, K.PUNCH.RANGE, flat(g.hrp.CFrame.LookVector).Unit, 0.1, plr.UserId) ~= nil)
			end
		end]] },
	{ [[if speed > C.WALK_SPEED * 1.6 and]], [[if speed > math.max(ws, C.WALK_SPEED) * 1.6 and]] },
	{ [[				announce("Golden Freddy's grip gave out.")]], [[				announce(g.info.name .. "'s grip gave out.")]] },
},
}

# u263 patches for the scripts already in Nights 1 to 4. (script, [(old, new), ...]); every old text must fit exactly once.
SSS="ServerScriptService."; RS="ReplicatedStorage."; SP="StarterPlayer.StarterPlayerScripts."
P=[]
def patch(name,*pairs,opt=False): P.append((name,list(pairs),opt))

patch(SSS+"GoldenFreddyService",
("""local VanZone: any = require(RS:WaitForChild("VanZone"))
""","""local VanZone: any = require(RS:WaitForChild("VanZone"))
-- u263 (Brady): two animatronics to come back as. kind "golden" is the hunter this file was written for. "glamrock" is on the crew's
-- side: he can't grab, he punches the other animatronics out and waves, both on the player's own button. His rig is Golden's, invisible,
-- tagged GlamrockAllyChar instead of GoldenFreddyChar and with no RootX, so tasers, turrets, radars and the companion don't take him for
-- an enemy; GlamrockPlayerClient draws the real one over it. Player and character attribute GF_Kind. Numbers: GlamrockReviveConfig.
local K: any = require(RS:WaitForChild("GlamrockReviveConfig"))
local Kit: any = require(SS:WaitForChild("KnockoutKit"))
"""),
("	fastFor: number,\n","	fastFor: number,\n	kind: string, info: any, nextPunch: number, nearAcc: number, target: ObjectValue?,   -- u263\n"),
('return false, "Already Golden Freddy." end','return false, "Already an animatronic." end'),
('return false, "Nobody is left alive to hunt."','return false, "Nobody is left alive."'),
("""	plr:SetAttribute("GoldenFreddy", nil)
	plr:SetAttribute("GF_FreeAt\"""","""	plr:SetAttribute("GoldenFreddy", nil)
	plr:SetAttribute("GF_Kind", nil)   -- u263
	plr:SetAttribute("GF_FreeAt\""""),
("local function start(plr: Player, dev: boolean?): (boolean, string?)\n","""local function start(plr: Player, dev: boolean?, kindIn: string?): (boolean, string?)
	local kind = if kindIn and K.KINDS[kindIn] then kindIn else "golden"   -- u263
	local info = K.KINDS[kind]
"""),
("""	char:SetAttribute("KO_OK", true)   -- u97""","""	char:SetAttribute("GF_Kind", kind); plr:SetAttribute("GF_Kind", kind)   -- u263
	char:SetAttribute("DisplayName", info.name)
	if kind == "glamrock" then
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then d.Transparency = 1; d.CastShadow = false elseif d:IsA("Decal") then d.Transparency = 1 end
		end
	end
	char:SetAttribute("KO_OK", true)   -- u97"""),
('	hum.DisplayName = "Golden Freddy"','	hum.DisplayName = info.name'),
('	CollectionService:AddTag(char, "GoldenFreddyChar")','	CollectionService:AddTag(char, if kind == "glamrock" then "GlamrockAllyChar" else "GoldenFreddyChar")   -- u263'),
("lastGrab = 0, stunUntil = 0, control = control, conns = {}, fastFor = 0,","lastGrab = 0, stunUntil = 0, control = control, conns = {}, fastFor = 0,\n		kind = kind, info = info, nextPunch = 0, nearAcc = 0, target = nil,"),
("""	plr:SetAttribute("GoldenFreddyTokens", nil)
	plr:SetAttribute("GoldenFreddy", true)""","""	if kind == "glamrock" then
		local t = Instance.new("ObjectValue"); t.Name = "GF_Target"; t.Parent = char; g.target = t
	end
	plr:SetAttribute("GoldenFreddy", true)"""),
("""	announce(plr.DisplayName .. (wasAlive and " has turned into GOLDEN FREDDY..." or " has come back as GOLDEN FREDDY..."))""",
"""	announce(plr.DisplayName .. (if kind == "glamrock" then " is back as GLAMROCK FREDDY. He's on your side!"
		elseif wasAlive then " has turned into GOLDEN FREDDY..." else " has come back as GOLDEN FREDDY..."))"""),
("pcall(start, plr, dev)",'pcall(start, plr, dev, type(opts) == "table" and opts.kind or nil)'),
('return false, "You aren\'t Golden Freddy." end','return false, "You aren\'t an animatronic." end'),
# the free revive: both passes, no tokens any more
("local function passRevive(plr: Player)","local function passRevive(plr: Player, kindIn: any)\n	local kind = if kindIn == \"glamrock\" then \"glamrock\" else \"golden\"   -- u263: each pass brings back its own"),
('	if not Mon.owns(plr, "golden_perm") or','	if not Mon.owns(plr, K.KINDS[kind].pass) or'),
("""	local tokens = plr:GetAttribute("GoldenFreddyTokens")
	local okCall, started, why = pcall(start, plr)""","""	local okCall, started, why = pcall(start, plr, false, kind)"""),
("""	elseif started then
		plr:SetAttribute("GoldenFreddyTokens", tokens)
	elseif why and toast then""","""	elseif not started and why and toast then"""),
("""		local id = Mon.Passes.golden_perm or 0
		if not purchased or id == 0 or passId ~= id then return end
""","""		local key: string? = nil   -- u263: either permanent revive, or the pack with both
		for _, k in ipairs({ "golden_perm", "glamrock_revive_perm", "freddy_pack" }) do
			if (Mon.Passes[k] or 0) ~= 0 and Mon.Passes[k] == passId then key = k end
		end
		if not purchased or not key then return end
		local id = passId
"""),
('			if plr.Parent ~= Players or Mon.owns(plr, "golden_perm") then return end','			if plr.Parent ~= Players or Mon.owns(plr, key) then return end'),
('if ok and owns then plr:SetAttribute("Pass_golden_perm", true); return end','if ok and owns then plr:SetAttribute("Pass_" .. key, true); return end'),
# grabbing
("	if g.state ~= \"idle\" or g.victim or g.body or os.clock() - g.lastGrab < C.GRAB_COOLDOWN then return end","	if g.kind == \"glamrock\" then return end   -- u263: never the crew\n	if g.state ~= \"idle\" or g.victim or g.body or os.clock() - g.lastGrab < C.GRAB_COOLDOWN then return end"),
(""";(remote :: RemoteEvent).OnServerEvent:Connect(""","""-- u263: Glamrock's punch, on his player's button. The server picks who it lands on. It is the item's punch: same wind-up, same knockout,
-- same wait. A swing at nothing, or at something that got away, costs only a moment.
local function tryPunch(g: GF)
	local P = K.PUNCH
	if g.kind ~= "glamrock" or (g.state ~= "idle" and g.state ~= "wave") or os.clock() < g.nextPunch then return end
	local look = flat(g.hrp.CFrame.LookVector).Unit
	local a, head = Kit.nearest(g.hrp.Position, P.RANGE, look, P.CONE, g.plr.UserId)
	local style = "jab"
	if a and head then
		local up = head.Y - (g.hrp.Position.Y - g.hum.HipHeight - g.hrp.Size.Y / 2)
		style = if up < 4.8 then "hammer" elseif up > 9.6 then "uppercut" else "jab"
	end
	g.char:SetAttribute("GF_Style", style)
	g.char:SetAttribute("GF_Hit", nil)
	if g.target then g.target.Value = a and a.model or nil end
	g.nextPunch = os.clock() + P.WIND + P.STRIKE
	setState(g, "windup")
	local tok = g.token
	task.delay(P.WIND, function()
		if active[g.plr] ~= g or g.token ~= tok then return end
		setState(g, "strike")
		local tok2, hit = g.token, false
		task.delay(P.HIT_DELAY, function()
			if active[g.plr] ~= g or g.token ~= tok2 or not a or not Kit.ready(a, g.plr.UserId) then return end
			local _, foot = Kit.points(a)
			if not foot or flat(foot - g.hrp.Position).Magnitude > P.HIT_RANGE or math.abs(foot.Y - g.hrp.Position.Y) > 12 then return end
			hit = true
			g.char:SetAttribute("GF_Hit", true)
			g.nextPunch = os.clock() + P.COOLDOWN
			g.char:SetAttribute("GF_PunchReady", now() + P.COOLDOWN)
			Kit.knock(a, P.KO, g.hrp.Position, g.char)
			announce(g.plr.DisplayName .. " knocked out " .. Kit.nameOf(a) .. "!")
		end)
		task.delay(P.STRIKE, function()
			if active[g.plr] ~= g or g.token ~= tok2 then return end
			if not hit then g.nextPunch = os.clock() + P.WHIFF; g.char:SetAttribute("GF_PunchReady", now() + P.WHIFF) end
			setState(g, "idle")
		end)
	end)
end
local function tryWave(g: GF)
	if g.kind ~= "glamrock" or g.state ~= "idle" then return end
	setState(g, "wave")
	local tok = g.token
	task.delay(K.WAVE, function() if active[g.plr] == g and g.token == tok then setState(g, "idle") end end)
end

;(remote :: RemoteEvent).OnServerEvent:Connect("""),
('	if cmd == "passrevive" then passRevive(plr); return end   -- u259','	if cmd == "passrevive" then passRevive(plr, arg); return end   -- u259, u263'),
("""	elseif cmd == "finish" then
		tryFinish(g)""","""	elseif cmd == "punch" then tryPunch(g)   -- u263
	elseif cmd == "wave" then tryWave(g)
	elseif cmd == "finish" then
		tryFinish(g)"""),
("""		g.char:SetAttribute("RootX", p.X)
		g.char:SetAttribute("RootY", p.Y - g.hum.HipHeight - g.hrp.Size.Y / 2)
		g.char:SetAttribute("RootZ", p.Z)
""","""		if g.kind ~= "glamrock" then   -- u263: RootX is how everything finds an enemy; he isn't one
			g.char:SetAttribute("RootX", p.X)
			g.char:SetAttribute("RootY", p.Y - g.hum.HipHeight - g.hrp.Size.Y / 2)
			g.char:SetAttribute("RootZ", p.Z)
		end
"""),
("""		if free then ws = (g.victim or g.body) and C.CARRY_WALK_SPEED or C.WALK_SPEED end
""","""		if free then ws = (g.victim or g.body) and C.CARRY_WALK_SPEED or C.WALK_SPEED end
		if g.kind == "glamrock" then   -- u263
			if g.state == "idle" then ws = g.info.walk elseif g.state == "windup" then ws = 14 elseif g.state == "wave" then ws = 9
			elseif g.state == "strike" then ws = 4 end
			free = g.state ~= "activate"   -- he still turns while he swings
			g.nearAcc += dt
			if g.nearAcc > 0.2 then   -- his HUD: the nearest one, and whether a punch would reach it
				g.nearAcc = 0
				local a, head, d = Kit.nearest(p, 500, nil, nil, plr.UserId)
				g.char:SetAttribute("GF_NearName", a and Kit.nameOf(a) or nil)
				g.char:SetAttribute("GF_NearPos", head)
				g.char:SetAttribute("GF_CanPunch", a ~= nil and d <= K.PUNCH.RANGE
					and Kit.nearest(p, K.PUNCH.RANGE, flat(g.hrp.CFrame.LookVector).Unit, K.PUNCH.CONE, plr.UserId) ~= nil)
			end
		end
"""),
("		if speed > C.WALK_SPEED * 1.6 and","		if speed > math.max(ws, C.WALK_SPEED) * 1.6 and"),
# paid revives that wait are on the account now (ReviveBank), used from the death screen
("""local function watchPlayer(plr: Player)
	plr:GetAttributeChangedSignal("Spectating"):Connect(function()
		if not plr:GetAttribute("Spectating") then return end
		task.delay(5, function()
			local t = (plr:GetAttribute("GoldenFreddyTokens") :: number?) or 0
			if t > 0 and eligible(plr) and start(plr) then
				plr:SetAttribute("GoldenFreddyTokens", math.max(0, t - 1))
			end
		end)
	end)
end
Players.PlayerAdded:Connect(watchPlayer)
for _, p in ipairs(Players:GetPlayers()) do watchPlayer(p) end
""","-- u263: a paid revive that has to wait is saved on the account (ReviveBank, NightProducts), not in a per-server token\n"),
("""workspace:GetAttributeChangedSignal("Night"):Connect(function()
	for _, p in ipairs(Players:GetPlayers()) do p:SetAttribute("GoldenFreddyTokens", nil) end
end)
""",""),
)

patch(SSS+"NightProducts",
("""local function revive(plr: Player): boolean
	if not plr:GetAttribute("Spectating") or not playing() or plr.Parent ~= Players then return false end
	plr:SetAttribute("Spectating", nil)
	task.spawn(function() pcall(function() plr:LoadCharacter() end) end)
	return true
end

local function addToken(plr: Player)
	plr:SetAttribute("ReviveTokens", ((plr:GetAttribute("ReviveTokens") :: number?) or 0) + 1)
end

local GRANT: { [number]: (Player) -> () } = {}""","""-- u263: a revive that can't be used right now is saved on the player's account (ReviveBank) and offered free on the death screen. It
-- used to be a token in this server, lost on leaving. A receipt is only confirmed once the player has the thing or it is saved.
local Bank: any = require(script.Parent:WaitForChild("ReviveBank"))
local KR: any = require(RS:WaitForChild("GlamrockReviveConfig"))
local function tell(plr: Player, msg: string) if toast then toast:FireClient(plr, msg) end end
local backId = 0
local function revive(plr: Player): boolean
	if not plr:GetAttribute("Spectating") or not playing() or plr.Parent ~= Players then return false end
	plr:SetAttribute("Spectating", nil)
	task.spawn(function()
		local up = false
		local c = plr.CharacterAdded:Connect(function() up = true end)
		for _ = 1, 3 do
			pcall(function() plr:LoadCharacter() end)
			if up or plr.Parent ~= Players then break end
			task.wait(1)
		end
		c:Disconnect()
		if not up then   -- Roblox never gave them a body: they keep the revive
			backId += 1
			if plr.Parent == Players then plr:SetAttribute("Spectating", true) end
			Bank.grant(plr.UserId, "revive", 1, "back-" .. game.JobId .. "-" .. backId)
		end
	end)
	return true
end
local function keep(plr: Player, kind: string, n: number, rid: string)
	assert(Bank.grant(plr.UserId, kind, n, rid), kind .. " revive not saved")
	tell(plr, (if n == 1 then "Revive saved" else n .. " revives saved") .. ". Use it free next time you go down.")
end

local GRANT: { [number]: (Player, string) -> () } = {}"""),
("""	GRANT[M.Products.revive] = function(plr)
		if revive(plr) then""","""	GRANT[M.Products.revive] = function(plr, rid)
		if revive(plr) then"""),
("""		else
			addToken(plr)
		end
	end
end""","""		else
			keep(plr, "revive", 1, rid)
		end
	end
end"""),
("	GRANT[M.Products.team_revive] = function(plr)","	GRANT[M.Products.team_revive] = function(plr, rid)"),
("""plr.DisplayName, n)) else addToken(plr) end
	end
end
-- Team""","""plr.DisplayName, n)) else keep(plr, "revive", 3, rid) end   -- u263: 75 R$ = three Second Shifts
	end
end
-- Team"""),
("		GRANT[id] = function(plr)\n","		GRANT[id] = function(plr, rid)\n"),
("""			if n > 0 then announce(string.format("%s brought the crew back! (%d revived)", plr.DisplayName, n)) else addToken(plr) end""",
"""			if n < cap then keep(plr, "revive", cap - n, rid) end   -- u263: paid for more than were still down: the rest is saved
			if n > 0 then announce(string.format("%s brought the crew back! (%d revived)", plr.DisplayName, n)) end"""),
("""		plr:SetAttribute("Tool_taser", math.min(M.TaserMax, held + 1))""","""		plr:SetAttribute("Tool_taser", held + 1)   -- u263: a bought charge always counts, even past the free limit"""),
("""		plr:SetAttribute("Tool_taser", math.min(M.TaserMax, held + 3))""","""		plr:SetAttribute("Tool_taser", held + 3)"""),
("""-- u90 Revive as Golden Freddy (149 R$): GoldenFreddyService does the work. Not possible right now (alive, night over,
-- nobody left to hunt) = a GoldenFreddyTokens token, used by GoldenFreddyService the next time this player goes down.
""","""-- u90 Revive as Golden Freddy, u263 Revive as Glamrock Freddy (149 R$ each): GoldenFreddyService does the work. Not possible right now
-- (night over, nobody left alive) = saved on the account.
"""),
("""	if gfId ~= 0 then
		GRANT[gfId] = function(plr)
			local fn = game:GetService("ServerStorage"):WaitForChild("GoldenFreddyRevive", 10) :: BindableFunction?
			if not (fn and fn:Invoke(plr)) then
				plr:SetAttribute("GoldenFreddyTokens", ((plr:GetAttribute("GoldenFreddyTokens") :: number?) or 0) + 1)
			end
		end
	end
end
""","""	for kind, id in pairs({ golden = gfId, glamrock = KR.PRODUCT_ID }) do
		if id ~= 0 then
			GRANT[id] = function(plr, rid)
				local fn = game:GetService("ServerStorage"):WaitForChild("GoldenFreddyRevive", 10) :: BindableFunction?
				if not (fn and fn:Invoke(plr, { kind = kind })) then keep(plr, kind, 1, rid) end
			end
		end
	end
end
-- u263: a saved revive, used from the death screen
do
	local re = Instance.new("RemoteEvent"); re.Name = "UseSavedRevive"; re.Parent = RS
	local using: { [Player]: boolean } = {}
	re.OnServerEvent:Connect(function(plr, kind)
		if (kind ~= "revive" and kind ~= "golden" and kind ~= "glamrock") or using[plr] then return end
		if not playing() or not plr:GetAttribute("Spectating") or workspace:GetAttribute("Difficulty") == "nightmare" or Bank.count(plr, kind) < 1 then return end
		using[plr] = true
		local took, giveBack = Bank.take(plr, kind)
		if took and giveBack then
			local ok, did, why = pcall(function(): (boolean, string?)
				if kind == "revive" then return revive(plr), nil end
				return (game:GetService("ServerStorage"):WaitForChild("GoldenFreddyRevive", 10) :: BindableFunction):Invoke(plr, { kind = kind })
			end)
			if not (ok and did) then
				giveBack()
				tell(plr, (if ok and why then why .. " " else "") .. "Your revive is still saved.")
			elseif kind == "revive" then
				announce(plr.DisplayName .. " clocked in for a SECOND SHIFT!")
			end
		end
		using[plr] = nil
	end)
	Players.PlayerRemoving:Connect(function(plr) using[plr] = nil end)
end
"""),
("""local handled: { [string]: boolean } = {}
local function processReceipt(r: any): Enum.ProductPurchaseDecision
	if handled[r.PurchaseId] then return Enum.ProductPurchaseDecision.PurchaseGranted end
	local plr = Players:GetPlayerByUserId(r.PlayerId)
""","""local handled: { [string]: boolean } = {}
local busy: { [string]: boolean } = {}   -- u263: the same receipt sent again while the first is still being saved
local function grantReceipt(r: any): Enum.ProductPurchaseDecision
	if handled[r.PurchaseId] then return Enum.ProductPurchaseDecision.PurchaseGranted end
	local plr = Players:GetPlayerByUserId(r.PlayerId)
	if plr and Bank.seen(plr, r.PurchaseId) then handled[r.PurchaseId] = true; return Enum.ProductPurchaseDecision.PurchaseGranted end   -- paid out in another server
"""),
("	local ok, err = pcall(grant, plr)\n","	local ok, err = pcall(grant, plr, r.PurchaseId)\n"),
("""	handled[r.PurchaseId] = true
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
MPS.ProcessReceipt = processReceipt""","""	handled[r.PurchaseId] = true
	task.spawn(Bank.mark, plr.UserId, r.PurchaseId)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
local function processReceipt(r: any): Enum.ProductPurchaseDecision
	if busy[r.PurchaseId] then return Enum.ProductPurchaseDecision.NotProcessedYet end
	busy[r.PurchaseId] = true
	local ok, res = pcall(grantReceipt, r)
	busy[r.PurchaseId] = nil
	return if ok then res else Enum.ProductPurchaseDecision.NotProcessedYet
end
MPS.ProcessReceipt = processReceipt"""),
("""-- a banked revive token fires by itself a few seconds after you go down (after the jumpscare)
local function watch(plr: Player)
	plr:GetAttributeChangedSignal("Spectating"):Connect(function()
		if not plr:GetAttribute("Spectating") or ((plr:GetAttribute("ReviveTokens") :: number?) or 0) < 1 then return end
		task.delay(4, function()
			local t = (plr:GetAttribute("ReviveTokens") :: number?) or 0
			if t > 0 and revive(plr) then
				plr:SetAttribute("ReviveTokens", t - 1)
				announce(plr.DisplayName .. " clocked in for a SECOND SHIFT!")
			end
		end)
	end)
end
Players.PlayerAdded:Connect(watch)
for _, p in ipairs(Players:GetPlayers()) do watch(p) end

""",""),
)

patch(SSS+"CombatService",
('{ name = "Golden Freddy", control','{ name = m:GetAttribute("DisplayName") or "Golden Freddy", control'))

patch(SSS+"FoxyBrain",   # Night 4 only: he could kill a player who came back as an animatronic; the others never could
("""	return h ~= nil and h.Health > 0
end
-- u114: no stacking.""","""	return h ~= nil and h.Health > 0 and not pl:GetAttribute("GoldenFreddy") and not pl:GetAttribute("GF_Captive")   -- u263
end
-- u114: no stacking."""),opt=True)

patch(SSS+"DevTools",
('	elseif cmd == "gf_become" or cmd == "gf_stop" then','	elseif cmd == "gf_become" or cmd == "glam_become" or cmd == "gf_stop" then   -- u263'),
('		if cmd == "gf_become" then\n','		if cmd ~= "gf_stop" then\n			local kind = if cmd == "glam_become" then "glamrock" else "golden"\n'),
('fn:Invoke(plr, { dev = true })','fn:Invoke(plr, { dev = true, kind = kind })'),
('return true, "you are Golden Freddy" end','return true, "you are " .. (if kind == "glamrock" then "Glamrock" else "Golden") .. " Freddy" end'),
)
patch(SP+"DevPanel",
('button(rb, "Stop Golden Freddy", function() server("gf_stop") end)','button(rb, "Become Glamrock Freddy", function() server("glam_become") end)   -- u263\nbutton(rb, "Stop being an animatronic", function() server("gf_stop") end)'))

patch(RS+"Monetization",
("	uni_guard = 2108866295,","""	glamrock_revive_perm = 2135339653,   -- u263 (Brady): Permanent Glamrock Revive, 599 R$: come BACK as him, free, every time you go down. Not glamrock_perm (the companion)
	freddy_pack = 2135784441,            -- u263 (Brady): Freddy Pack, 1199 R$: golden_perm + glamrock_perm + glamrock_revive_perm (M.Bundles)
	uni_guard = 2108866295,"""),
("M.Bundles = { vip = { beam_switcher = true, freddle_buddy = true, xmas_tree = true } }","""M.Bundles = { vip = { beam_switcher = true, freddle_buddy = true, xmas_tree = true },
	freddy_pack = { golden_perm = true, glamrock_perm = true, glamrock_revive_perm = true } }   -- u263"""),
)

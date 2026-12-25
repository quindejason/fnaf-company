-- Install (u254). run("night" | "night4" | "story" | "endless" | "lobby", then "story2" | "endless2", dry). Exact-text patches; all of them have to fit or nothing is written.
-- Backups: ServerStorage.Backup_u254_DevItems.
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local SSS, SPS = game:GetService("ServerScriptService"), game:GetService("StarterPlayer").StarterPlayerScripts
local here = script.Parent
local I = {}
local BANK = { [[local function open(plr: Player)]], [[-- u254: the dev menu's "Empty my new items": none of u250's left, today's VIP remote used up as well
function B.devClear(plr: Player): boolean
	local ok = write(plr.UserId, function(rec)
		for _, k in ipairs({ "shadow", "glamrock", "punchbox", "shutdown" }) do rec.n[k] = 0 end
		if type(rec.vip) ~= "table" or rec.vip.d ~= today() then rec.vip = { d = today() } end
		rec.vip.shutdown = B.VIP.shutdown
		return true
	end)
	return ok
end

local function open(plr: Player)]] }
local NIGHT_SERVER = {
	{ [[local last = {}
rf.OnServerInvoke = function(plr, cmd, arg)]], [[-- u254 (24 Dec 2026, Brady: "add to the dev menu a way to test them all"): the new Robux items, ServerStorage.DevItems
local DevItems = require(SS:WaitForChild("DevItems"))
do
	local H = DevItems.hooks
	function H.receipt(info) return SS:WaitForChild("DevReceipt", 5):Invoke(info) end
	function H.be(plr, kind) return SS:WaitForChild("GoldenFreddyRevive", 5):Invoke(plr, { dev = true, kind = kind }) end
	function H.normal(plr)
		local ok, why = SS:WaitForChild("GoldenFreddyRevive", 5):Invoke(plr, { stop = true })
		if not ok then return false, why end
		task.delay(0.5, devRevive, plr)
		return true, "back to normal"
	end
	function H.die(plr)
		local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if not h or h.Health <= 0 then return false, "you are dead already" end
		h.Health = 0
		return true, "ouch"
	end
	function H.empty(plr) return require(SS:WaitForChild("ReviveBank")).devClear(plr), "your new items are gone" end
end

local last = {}
rf.OnServerInvoke = function(plr, cmd, arg)]] },
	{ [[	-- u96 dev purchases
	if cmd == "dev_passes" then]], [[	if cmd == "item" then return DevItems.run(plr, arg) end   -- u254
	-- u96 dev purchases
	if cmd == "dev_passes" then]] },
}
local NIGHT_CLIENT = { { [[-- teleports
]], [[-- u254: the new Robux items (ReplicatedStorage.DevItemsUI)
require(RS:WaitForChild("DevItemsUI"))({ mode = "night", section = section, button = button, call = function(what) server("item", what) end })
-- teleports
]] } }
local VISIT = { [[function M.watching(plr): boolean]], [[M.isDev = isDev   -- u254
function M.watching(plr): boolean]] }

I.PATCH = {
	night = {
		{ SSS, "DevTools", NIGHT_SERVER }, { SPS, "DevPanel", NIGHT_CLIENT }, { SS, "ReviveBank", { BANK } },
	},
	lobby = {
		{ SS, "ReviveBank", { BANK } },
		{ SSS, "DevTools", {
			{ [[local remote = rf :: RemoteFunction
]], [[-- u254 (24 Dec 2026, Brady: "add to the dev menu a way to test them all"): the new Robux items, saved for every mode. The lobby itself only
-- sells the remote, so here they go straight onto the account instead of through a receipt
local DevItems: any = require(SS:WaitForChild("DevItems"))
do
	local K: any = require(RS:WaitForChild("KnockoutItems"))
	local Bank: any = require(SS:WaitForChild("ReviveBank"))
	function DevItems.hooks.receipt(info: any)
		for key, id in K.IDS do
			if id == info.ProductId and Bank.grantAll(info.PlayerId, K.GRANTS[key], info.PurchaseId) then return Enum.ProductPurchaseDecision.PurchaseGranted end
		end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	function DevItems.hooks.empty(plr: Player) return Bank.devClear(plr), "your new items are gone" end
end

local remote = rf :: RemoteFunction
]] },
			{ [[	-- u96 dev purchases
	if cmd == "dev_passes" then]], [[	if cmd == "item" then return DevItems.run(plr, arg) end   -- u254
	-- u96 dev purchases
	if cmd == "dev_passes" then]] },
		} },
		{ SPS, "DevPanel", { { [[	paint()
	local pr = ui.section("ROBUX", "Products: press one to get it free", 1)]], [[	paint()
	-- u254: the new items. In a Night, Story or ENDLESS, F2 has the rest (be one right now, recharge, die)
	require(RS:WaitForChild("DevItemsUI"))({ mode = "lobby", section = function(t) return ui.section("ROBUX", t) end, button = ui.button, call = function(what) server("item", what) end })
	local pr = ui.section("ROBUX", "Products: press one to get it free", 1)]] } } },
	},
	story = {
		{ SS, "DevVisit", { VISIT } },
		{ SPS, "StoryDevPanel", {
			{ [[local ui = DevUI.new("STORY", { "CHAPTER", "SAVE", "ME" })]], [[local ui = DevUI.new("STORY", { "CHAPTER", "ITEMS", "SAVE", "ME" })]] },
			{ [[-- SAVE
]], [[-- ITEMS (u254: the new Robux items, ReplicatedStorage.DevItemsUI)
require(RS:WaitForChild("DevItemsUI"))({ mode = "story", section = function(t) return ui.section("ITEMS", t) end, button = ui.button, call = function(what) call("item", what) end })

-- SAVE
]] },
		} },
		{ function() return SS.StoryServer end, "DevTools", {
			{ [[local TEST_ONLY = {]], [[-- u254 (24 Dec 2026, Brady: "add to the dev menu a way to test them all"): the new Robux items, ServerStorage.DevItems
local DevItems = require(game:GetService("ServerStorage"):WaitForChild("DevItems"))
do
	local GoldenFreddy, Products = require(server.GoldenFreddy), require(server.StoryProducts)
	local H = DevItems.hooks
	H.receipt = Products.receipt
	function H.be(player, kind)
		if not inChapter() then return false, "go to a chapter first" end
		return GoldenFreddy.start(player, kind, true)
	end
	function H.normal(player)
		if not GoldenFreddy.stop(player) then return false, "you are not one right now" end
		return true, "back to normal, at the van"
	end
	H.die = cmds.die
	function H.empty(player) return Products.devClear(player), "your new items are gone" end
end
function cmds.item(player, what) return DevItems.run(player, what) end
local TEST_ONLY = {]] },
		} },
		{ function() return SS.StoryServer end, "GoldenFreddy", {
			{ [[local function eligible(plr: Player): (boolean, string?)]], [[local function eligible(plr: Player, dev: boolean?): (boolean, string?)]] },
			{ [[	if not GF.isDown(plr) then return false, "Only after you die." end]], [[	if dev then   -- u254: the dev menu (StoryServer.DevTools checks who presses): alive or alone is fine
		if plr:GetAttribute("Hiding") or plr:GetAttribute("GF_Captive") then return false, "Step out first." end
		return true, nil
	end
	if not GF.isDown(plr) then return false, "Only after you die." end]] },
			{ [[local function start(plr: Player, kindIn: string?): (boolean, string?)]], [[local function start(plr: Player, kindIn: string?, dev: boolean?): (boolean, string?)]] },
			{ [[	local ok, why = eligible(plr)]], [[	local ok, why = eligible(plr, dev)]] },
			{ [[function GF.start(plr: Player, kind: string?): (boolean, string?)]], [[function GF.stop(plr: Player): boolean   -- u254: the dev menu
	if not active[plr] then return false end
	endGF(plr, "dev menu")
	return true
end
function GF.start(plr: Player, kind: string?, dev: boolean?): (boolean, string?)]] },
			{ [[pcall(start, plr, kind)]], [[pcall(start, plr, kind, dev)]] },
			{ [[	active[plr] = g
	reviving[plr] = nil]], [[	active[plr] = g
	;(g :: any).dev = dev   -- u254
	reviving[plr] = nil]] },
			{ [[for plr in pairs(table.clone(active)) do endGF(plr, "nobody left to hunt") end]], [[for plr, g in pairs(table.clone(active)) do if not (g :: any).dev then endGF(plr, "nobody left to hunt") end end]] },
		} },
		{ function() return SS.StoryServer end, "StoryProducts", {
			{ [[MarketplaceService.ProcessReceipt = function(info)]], [[function Products.devClear(player) -- u254: the dev menu's "Empty my new items"
	local ok = write(player.UserId, open(player), function(rec)
		for _, k in { "shadow", "glamrock", "punchbox", "shutdown" } do rec.n[k] = 0 end
		if type(rec.vip) ~= "table" or rec.vip.d ~= today() then rec.vip = { d = today() } end
		rec.vip.shutdown = VIP.shutdown
	end)
	show(player)
	return ok
end
function Products.receipt(info)]] },
			{ [[local function join(p) p:GetAttributeChangedSignal("Pass_vip")]], [[MarketplaceService.ProcessReceipt = Products.receipt -- u254: the dev menu uses it too
local function join(p) p:GetAttributeChangedSignal("Pass_vip")]] },
		} },
	},
	endless = {
		{ SS, "DevVisit", { VISIT } }, { SS, "ReviveBank", { BANK } },
		{ function() return SSS.Endless end, "Golden", {
			{ [[if w > 1.5 and not G.api.busy() and #G.api.alive() > 0 then]], [[if w > 1.5 and not G.api.busy() and (#G.api.alive() > 0 or s.dev) then       -- (u254: s.dev = from the dev menu, alone is fine)]] },
			{ [[			if #list > 0 then
				local near = {}]], [[			if #list == 0 and s.dev and w > 2 then for _, q in gen.rooms[1].walk or {} do table.insert(list, q) end end       -- u254
			if #list > 0 then
				local near = {}]] },
		} },
		{ function() return SSS.Endless end, "Main", {
			{ [[local function lost() return]], [[local function lost()
	for _, s in state do if s.dev then return false end end       -- u254: a developer alone as an animatronic: the run goes on
	return]] },
			{ [[not next(run.coming) end       -- nobody left, and nobody on their way]], [[not next(run.coming)
end       -- nobody left, and nobody on their way]] },
			{ [[local function enter(p)       -- puts a player into the run]], [[-- u254 (24 Dec 2026, Brady: "add to the dev menu a way to test them all"). Only ServerScriptService.EndlessDev calls these, for developers
function Revives.api.be(p, kind)
	local s = state[p]
	if not s or s.watcher or s.dying or not run or run.over or run.moving or run.coming[p] then return false, "not right now" end
	if s.golden then return false, "press Me again first" end
	s.dev = true
	if not run.dead[p.UserId] then
		Hide.leave(p, true); Work.stop(p); Extras.dropOf(p)
		s.floor, s.diedAt, s.diedRooms = run.floor, os.clock(), run.rooms
		run.dead[p.UserId] = true
		linger(p)
	end
	Golden.join(p, kind)
	sync(p)
	return true, "in a few seconds"
end
function Revives.api.normal(p)
	local s = state[p]
	if not s or not s.golden or not run or run.over or run.moving then return false, "you are not one right now" end
	run.coming[p] = true
	Golden.refund(p); Golden.forget(p)
	s.golden, s.coming, s.dev = nil, nil, nil
	p:SetAttribute("Suit", nil)
	task.spawn(revive, { p }, p.DisplayName, "self")
	return true, "back to normal"
end
function Revives.api.die(p)
	if not state[p] or not run or run.over or run.moving or not living(p) then return false, "you are dead already" end
	game_.kill(p, nil)
	return true, "ouch"
end
function Revives.api.hunter(p)
	if not run or run.over or run.moving then return false, "not right now" end
	local name = Hunters.arrive(run.floor, run.gen.folder)
	local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if not name and r then       -- nowhere dark for one yet: the far end of the room you are in
		local pool, best, far = {}, nil, 12
		for n, d in Config.HUNTERS do if d.min <= run.floor and (d.count or 1) == 1 and require(script.Parent.Cast).folder:FindFirstChild(n) then table.insert(pool, n) end end
		for _, q in (Hunters.roomAt(r.Position) or run.gen.rooms[1]).walk or {} do
			local far2 = (q - r.Position).Magnitude
			if far2 > far then best, far = q, far2 end
		end
		if best and #pool > 0 then name = pool[math.random(#pool)]; Hunters.spawn(name, best, run.gen.folder) end
	end
	return name ~= nil, name and name .. " is here" or "no room for one"
end
local function enter(p)       -- puts a player into the run]] },
		} },
	},
}
-- Night 4's panel has another line there
I.PATCH.night4 = {
	I.PATCH.night[1], I.PATCH.night[3],
	{ SPS, "DevPanel", { { "-- teleports. u134", (NIGHT_CLIENT[1][2]:gsub("%-%- teleports\n$", "")) .. "-- teleports. u134" } } },
}

-- Second step, on top of "endless" / "story" (Brady, same evening: "when the dev menu has a way to test everything"): the older Robux items in
-- both, and ENDLESS's RUN tab. Marker u254b. A developer who used RUN or became an animatronic leaves no record in that server (Records.skip).
I.PATCH.story2 = {}
I.PATCH.endless2 = {
	{ function() return SSS.Endless end, "Records", {
		{ ([[function R.floor(p, n)       -- reached a floor
	local m = mem[p.UserId] ]]):sub(1, -2), ([[local off = {}       -- u254b: [userId] = true: a developer who tested with the dev menu here, no records from this server
function R.skip(p) off[p.UserId] = true end
function R.floor(p, n)       -- reached a floor
	local m = not off[p.UserId] and mem[p.UserId] ]]):sub(1, -2) },
		{ [[, credits }
	local m = mem[p.UserId]
]], [[, credits }
	local m = not off[p.UserId] and mem[p.UserId]
]] },
	} },
	{ function() return SSS.Endless end, "Main", {
		{ [[(state[p].shield or 0) > os.clock() end]], [[(state[p].unseen or (state[p].shield or 0) > os.clock()) end]] },
		{ [[	s.dev = true
	if not run.dead]], [[	s.dev = true
	Records.skip(p)
	if not run.dead]] },
		{ [[local function newRun()]], [[local function newRun(floor)]] },
		{ [[local first = RunService:IsStudio()]], [[local first = floor or RunService:IsStudio()]] },
		{ [[_G.EndlessRestart = function()
	Fx:FireAllClients("restart")
	newRun()]], [[-- u254b: the dev menu's RUN tab
function Revives.api.dev(p, what, arg)
	local s = state[p]
	if not s or s.watcher or not run or run.over or run.moving then return false, "not right now" end
	if what == "floor" then
		local n = math.clamp(math.floor(tonumber(arg) or 1), 1, 30)
		for _, q in Players:GetPlayers() do Records.skip(q) end
		task.spawn(_G.EndlessRestart, n)
		return true, "starting over on B" .. n
	elseif what == "item" then
		if not Config.ITEMS[arg] then return false, "no such item" end
		if not living(p) then return false, "not while you are dead" end
		if not Things.onItem(p, arg) then return false, "your hands are full" end
		return true, Config.ITEMS[arg].name .. " added"
	elseif what == "cash" then
		s.credits += 100
		Records.skip(p)
		sync(p)
		return true, s.credits .. " credits"
	elseif what == "unseen" then
		s.unseen = not s.unseen or nil
		Records.skip(p)
		return true, s.unseen and "they can't see you" or "they can see you again"
	end
	return false, "unknown command"
end
_G.EndlessRestart = function(floor)
	Fx:FireAllClients("restart")
	newRun(floor)]] },
	} },
}
I.MARK = { story2 = "u254b", endless2 = "u254b" }

I.NEW = {
	story2 = { { "DevItems", SS, "ModuleScript" }, { "DevItemsUI", RS, "ModuleScript" } },
	endless2 = { { "DevItems", SS, "ModuleScript" }, { "DevItemsUI", RS, "ModuleScript" }, { "EndlessDev", SSS, "Script" }, { "EndlessDevPanel", SPS, "LocalScript" } },
	night4 = { { "DevItems", SS, "ModuleScript" }, { "DevItemsUI", RS, "ModuleScript" } },
	night = { { "DevItems", SS, "ModuleScript" }, { "DevItemsUI", RS, "ModuleScript" } },
	story = { { "DevItems", SS, "ModuleScript" }, { "DevItemsUI", RS, "ModuleScript" } },
	lobby = { { "DevItems", SS, "ModuleScript" }, { "DevItemsUI", RS, "ModuleScript" } },
	endless = { { "DevItems", SS, "ModuleScript" }, { "DevItemsUI", RS, "ModuleScript" }, { "EndlessDev", SSS, "Script" }, { "EndlessDevPanel", SPS, "LocalScript" } },
}
local function swap(src, old, new)
	local a, b = src:find(old, 1, true)
	if not a then return nil, "not found" end
	if src:find(old, b + 1, true) then return nil, "found twice" end
	return src:sub(1, a - 1) .. new .. src:sub(b + 1)
end
function I.run(place, dry)
	local log, todo, bad = {}, {}, false
	for _, p in I.PATCH[place] do
		local root = type(p[1]) == "function" and p[1]() or p[1]
		local s = root:FindFirstChild(p[2])
		if not s then bad = true table.insert(log, "MISSING " .. p[2]) continue end
		local src = s.Source:gsub("\r\n", "\n")
		if src:find(I.MARK[place] or "u254", 1, true) then table.insert(log, "has it already: " .. p[2]) continue end
		for i, e in p[3] do
			local out, why = swap(src, e[1], e[2])
			if out then src = out else bad = true table.insert(log, ("%s #%d %s"):format(p[2], i, why)) end
		end
		table.insert(todo, { s, src })
	end
	if bad or dry then table.insert(log, 1, bad and "NOTHING WRITTEN" or "dry run fine, " .. #todo .. " scripts") return table.concat(log, "\n") end
	local bf = SS:FindFirstChild("Backup_u254_DevItems") or Instance.new("Folder")
	bf.Name, bf.Parent = "Backup_u254_DevItems", SS
	for _, t in todo do
		if not bf:FindFirstChild(t[1].Name) then
			local c = t[1]:Clone()
			if c:IsA("BaseScript") then c.Enabled = false end
			c.Parent = bf
		end
		t[1].Source = t[2]
		table.insert(log, "patched " .. t[1].Name)
	end
	for _, n in I.NEW[place] do
		local old = n[2]:FindFirstChild(n[1])
		if old then old:Destroy() end
		local s = Instance.new(n[3])
		s.Name, s.Source, s.Parent = n[1], here[n[1]].Source, n[2]
		table.insert(log, "new " .. n[1])
	end
	return table.concat(log, "\n")
end
return I

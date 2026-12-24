--!strict
-- KnockoutGear (server, Nights). u250. Two held items bought with Robux and saved on the account (ReviveBank kinds):
--   punchbox  a jack-in-the-box: set it down; the first animatronic within reach gets the glove. Never used = given back.
--   shutdown  a remote: every animatronic drops for K.SHUTDOWN.KO seconds. One per K.SHUTDOWN.COOLDOWN seconds per server.
-- Tool_<id> mirrors what is saved, for the hotbar (CombatClient). KnockoutGearClient draws everything.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local HttpService = game:GetService("HttpService")
local K = require(RS:WaitForChild("KnockoutItems")) :: any
local Kit = require(SS:WaitForChild("KnockoutKit")) :: any
local Bank = require(SS:WaitForChild("ReviveBank")) :: any
local VanZone = require(RS:WaitForChild("VanZone")) :: any
local toast = RS:WaitForChild("ScrapToast") :: RemoteEvent

local remotes = RS:FindFirstChild("KnockoutRemotes") or Instance.new("Folder")
remotes.Name = "KnockoutRemotes"; remotes.Parent = RS
local function remote(n: string): RemoteEvent
	local r = remotes:FindFirstChild(n) :: RemoteEvent?
	if not r then local e = Instance.new("RemoteEvent"); e.Name = n; e.Parent = remotes; r = e end
	return r :: RemoteEvent
end
local useRE, fxRE = remote("Use"), remote("Fx")
local folder = workspace:FindFirstChild("PunchBoxes") or Instance.new("Folder")
folder.Name = "PunchBoxes"; folder.Parent = workspace

local function now(): number return workspace:GetServerTimeNow() end
local function flat(v: Vector3): Vector3 return Vector3.new(v.X, 0, v.Z) end
local function playing(): boolean return workspace:GetAttribute("RoundState") == "playing" end
local function tell(p: Player, msg: string) if p.Parent then toast:FireClient(p, msg) end end

local function mirror(plr: Player)
	for _, id in ipairs({ "punchbox", "shutdown" }) do
		local function set()
			local n = (plr:GetAttribute("Saved_" .. id) :: number?) or 0
			plr:SetAttribute("Tool_" .. id, if n > 0 then n else nil)
		end
		plr:GetAttributeChangedSignal("Saved_" .. id):Connect(set)
		set()
	end
end
Players.PlayerAdded:Connect(mirror)
for _, p in ipairs(Players:GetPlayers()) do mirror(p) end

type Box = { model: Model, owner: number, at: Vector3, armed: number, fired: boolean }
local boxes: { Box } = {}
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.RespectCanCollide = true
local function ignore(): { Instance }
	local list: { Instance } = { folder }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
	for _, a in ipairs(Kit.list()) do table.insert(list, a.model) end
	return list
end

local busy: { [Player]: boolean } = {}
local function placeBox(plr: Player, hrp: BasePart)
	local mine = 0
	for _, b in ipairs(boxes) do if b.owner == plr.UserId and not b.fired then mine += 1 end end
	if mine >= K.BOX.PER_PLAYER then tell(plr, K.BOX.PER_PLAYER .. " Punch Boxes at a time."); return end
	if #boxes >= K.BOX.PER_SERVER then tell(plr, "Too many Punch Boxes out already."); return end
	if VanZone.contains(hrp.Position) then tell(plr, "Not inside the van."); return end
	rp.FilterDescendantsInstances = ignore()
	local at, look = K.spot(hrp, rp)
	if not (at and look) then tell(plr, "No room here."); return end
	for _, b in ipairs(boxes) do if (b.at - at).Magnitude < 3 then tell(plr, "Too close to another box."); return end end
	local took, giveBack = Bank.take(plr, "punchbox")
	if not took then return end
	if not playing() then giveBack(); return end
	local m = Instance.new("Model")
	m.Name = "PunchBox"
	m:SetAttribute("At", CFrame.lookAt(at, at + look))
	m:SetAttribute("OwnerId", plr.UserId)
	m:SetAttribute("SetAt", now())
	m:SetAttribute("ArmedAt", now() + K.BOX.ARM)
	table.insert(boxes, { model = m, owner = plr.UserId, at = at, armed = os.clock() + K.BOX.ARM, fired = false })
	m.Parent = folder
end

local function fire(b: Box, a: any, head: Vector3)
	b.fired = true
	local v = Instance.new("ObjectValue"); v.Name = "Target"; v.Value = a.model; v.Parent = b.model
	b.model:SetAttribute("HitAt", head)
	b.model:SetAttribute("FiredAt", now())
	task.delay(K.BOX.HIT_DELAY, function()
		if Kit.ready(a) then
			Kit.knock(a, K.BOX.KO, b.at)
			local p = Players:GetPlayerByUserId(b.owner)
			if p then tell(p, "Your Punch Box got " .. Kit.nameOf(a) .. "!") end
		end
	end)
	task.delay(K.BOX.LINGER, function()
		local i = table.find(boxes, b)
		if i then table.remove(boxes, i) end
		b.model:Destroy()
	end)
end

local function shutdown(plr: Player)
	local ready = (workspace:GetAttribute("ShutdownReadyAt") :: number?) or 0
	if ready > now() then tell(plr, string.format("Recharging. %d s.", math.ceil(ready - now()))); return end
	local targets = {}
	for _, a in ipairs(Kit.list()) do if Kit.ready(a) then table.insert(targets, a) end end
	if #targets == 0 then tell(plr, "Nothing to shut down right now."); return end
	workspace:SetAttribute("ShutdownReadyAt", now() + K.SHUTDOWN.COOLDOWN)
	local took, giveBack = Bank.take(plr, "shutdown")
	if not took then workspace:SetAttribute("ShutdownReadyAt", nil); return end
	if not playing() then giveBack(); workspace:SetAttribute("ShutdownReadyAt", nil); return end
	local ch = plr.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	local from = if root then root.Position else Vector3.zero
	local models = {}
	for _, a in ipairs(targets) do table.insert(models, a.model) end
	fxRE:FireAllClients("shutdown", from, plr.UserId, models)
	toast:FireAllClients(plr.DisplayName .. " shut them all down!")
	task.wait(0.45)
	for _, a in ipairs(targets) do
		if Kit.ready(a) then Kit.knock(a, K.SHUTDOWN.KO, from, nil, true) end
	end
end

useRE.OnServerEvent:Connect(function(plr: Player, id: any)
	if (id ~= "punchbox" and id ~= "shutdown") or busy[plr] then return end
	local ch = plr.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (ch and hum and hrp) or hum.Health <= 0 or plr:GetAttribute("Spectating") then return end
	if plr:GetAttribute("GoldenFreddy") or plr:GetAttribute("GF_Captive") or plr:GetAttribute("Hiding") or plr:GetAttribute("CarryingBody")
		or ch:GetAttribute("Ragdolled") then return end
	if not playing() then tell(plr, "Use it during a night."); return end
	busy[plr] = true
	local ok, err = pcall(function() if id == "punchbox" then placeBox(plr, hrp) else shutdown(plr) end end)
	if not ok then warn("[KnockoutGear] ", err) end
	task.wait(0.4)
	busy[plr] = nil
end)

task.spawn(function()
	while true do
		task.wait(0.1)
		if #boxes == 0 then continue end
		rp.FilterDescendantsInstances = ignore()
		for _, b in ipairs(table.clone(boxes)) do
			if not b.fired and os.clock() >= b.armed then
				local a, head = Kit.nearest(b.at, K.BOX.RANGE)
				if a and head then
					local eye = b.at + Vector3.new(0, 1.6, 0)
					local hit = workspace:Raycast(eye, head - eye, rp)
					if not hit or hit.Distance > (head - eye).Magnitude - 1.5 then fire(b, a, head) end
				end
			end
		end
	end
end)

-- night over: unused boxes go back to their owners
workspace:GetAttributeChangedSignal("RoundState"):Connect(function()
	if playing() then return end
	workspace:SetAttribute("ShutdownReadyAt", nil)
	local left: { [number]: number } = {}
	for _, b in ipairs(boxes) do if not b.fired then left[b.owner] = (left[b.owner] or 0) + 1 end b.model:Destroy() end
	table.clear(boxes)
	for uid, n in pairs(left) do task.spawn(function() Bank.grant(uid, "punchbox", n, "box-back-" .. HttpService:GenerateGUID(false)) end) end
end)
Players.PlayerRemoving:Connect(function(p) busy[p] = nil end)

-- what a pass gives once (K.PASS_ONCE): the first time its owner is in a Night (or the lobby: PassGifts there)
local function gift(plr: Player)
	for pass, items in pairs(K.PASS_ONCE) do
		if plr:GetAttribute("Pass_" .. pass) then Bank.once(plr.UserId, pass, items) end
	end
end
local function watch(plr: Player)
	for pass in pairs(K.PASS_ONCE) do plr:GetAttributeChangedSignal("Pass_" .. pass):Connect(function() gift(plr) end) end
	gift(plr)
end
Players.PlayerAdded:Connect(watch)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(watch, p) end

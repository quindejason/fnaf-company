-- u252 installer for the Nights (run in Edit). Nobody pays for a revive and gets nothing.
local SS, SSS, SP = game:GetService("ServerStorage"), game:GetService("ServerScriptService"), game:GetService("StarterPlayer").StarterPlayerScripts
local np, gf, bank, loop, win = SSS.NightProducts, SSS.GoldenFreddyService, SS.ReviveBank, SSS.GameLoop, SP.ReviveWindow
if np.Source:find("u252", 1, true) then return "already installed" end
local bk = SS:FindFirstChild("Backup_u252_Revives") or Instance.new("Folder")
bk.Name = "Backup_u252_Revives"; bk.Parent = SS
for _, s in { np, gf, bank, loop, win } do
	if not bk:FindFirstChild(s.Name) then
		local c = s:Clone()
		if c:IsA("BaseScript") then c.Enabled = false end
		c.Parent = bk
	end
end
local out = {}
local function patch(s, edits)
	local src = s.Source
	for i, e in edits do
		local a, b = src:find(e[1], 1, true)
		assert(a, s.Name .. " edit " .. i .. " not found")
		assert(e.many or not src:find(e[1], b + 1, true), s.Name .. " edit " .. i .. " found twice")
		src = src:sub(1, a - 1) .. e[2] .. src:sub(b + 1)
	end
	assert(loadstring(src), s.Name .. " does not compile")
	return function() s.Source = src; out[#out + 1] = s.Name .. " ok" end
end
local write = {}
write[1] = patch(np, {
	{ [[local function revive(plr: Player): boolean
	if not plr:GetAttribute("Spectating") or not playing() or plr.Parent ~= Players then return false end
	plr:SetAttribute("Spectating", nil)
	task.spawn(function() pcall(function() plr:LoadCharacter() end) end)
	return true
end]], [[-- u252: true only when a living body really stands in the night. Otherwise he is down again and the caller saves the revive.
-- With this little left on the clock it is saved too, not spent on a night that is over.
local CLOSING = 15
local function late(): boolean return ((workspace:GetAttribute("TimeLeft") :: number?) or 999) < CLOSING end
local function revive(plr: Player): boolean
	if not plr:GetAttribute("Spectating") or not playing() or late() or plr.Parent ~= Players then return false end
	plr:SetAttribute("Spectating", nil)
	local old = plr.Character
	task.spawn(function()
		for _ = 1, 3 do
			if pcall(function() plr:LoadCharacter() end) or plr.Parent ~= Players then return end
			task.wait(0.5)
		end
	end)
	local t0 = os.clock()
	while os.clock() - t0 < 10 and plr.Parent == Players do
		local ch = plr.Character
		local hum = ch and ch ~= old and ch:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 and (ch :: Model):IsDescendantOf(workspace) then return true end
		task.wait(0.1)
	end
	if plr.Parent == Players then plr:SetAttribute("Spectating", true) end
	return false
end]] },
	{ [[-- Only if that can't be written is it kept as this server's token, which fires by itself like before.
local function keep(plr: Player, kind: string, rid: string): boolean
	if not Bank.grant(plr.UserId, kind, 1, rid) then return false end
	if toast then toast:FireClient(plr, "Revive saved on your account. Use it any time you go down.") end
	return true
end
local function addToken(plr: Player, rid: string)
	if keep(plr, "revive", rid) then return end
	plr:SetAttribute("ReviveTokens", ((plr:GetAttribute("ReviveTokens") :: number?) or 0) + 1)
end]], [[-- u252: if that can't be written the purchase is not confirmed, and Roblox hands it to us again later (no more session tokens).
local function keep(plr: Player, kind: string, rid: string, n: number?): boolean
	local many = n or 1
	if not Bank.grant(plr.UserId, kind, many, rid) then return false end
	if toast then toast:FireClient(plr, (if many > 1 then many .. " revives" else "Revive") .. " saved on your account. Use it any time you go down.") end
	return true
end
local function addToken(plr: Player, rid: string) assert(keep(plr, "revive", rid), "revive not saved") end
-- u252: a Team Revive is worth `paid` people. Who can't be brought back any more is saved for the buyer, one revive each.
local function team(plr: Player, rid: string, paid: number, cap: number, say: string)
	local list = {}
	if plr:GetAttribute("Spectating") then table.insert(list, plr) end
	for _, p in ipairs(Players:GetPlayers()) do if p ~= plr and p:GetAttribute("Spectating") and #list < cap then table.insert(list, p) end end
	local n, left = 0, #list
	for _, p in ipairs(list) do
		task.spawn(function()
			local ok, up = pcall(revive, p)
			if ok and up then n += 1 end
			left -= 1
		end)
	end
	while left > 0 do task.wait() end
	if n == 0 then assert(keep(plr, "revive", rid, paid), "team revive not saved"); return end
	announce(string.format(say, plr.DisplayName, n))
	if n < paid then task.spawn(keep, plr, "revive", rid, paid - n) end
end]] },
	{ [[		local n = 0
		for _, p in ipairs(Players:GetPlayers()) do if revive(p) then n += 1 end end
		if n > 0 then announce(string.format("%s brought the whole crew back! (%d revived)", plr.DisplayName, n)) else addToken(plr, rid) end]],
		[[		team(plr, rid, 4, 99, "%s brought the whole crew back! (%d revived)")   -- u252: this one is only offered for 4 or more]] },
	{ [[			local n = 0
			if revive(plr) then n += 1 end
			for _, p in ipairs(Players:GetPlayers()) do
				if n >= cap then break end
				if p ~= plr and revive(p) then n += 1 end
			end
			if n > 0 then announce(string.format("%s brought the crew back! (%d revived)", plr.DisplayName, n)) else addToken(plr, rid) end]],
		[[			team(plr, rid, cap, cap, "%s brought the crew back! (%d revived)")]] },
	{ [[math.min(M.TaserMax, held + 1)]], [[held + 1]] },
	{ [[math.min(M.TaserMax, held + 3)]], [[held + 3]] },
	{ [[			if not (fn and fn:Invoke(plr)) and not keep(plr, "golden", rid) then
				plr:SetAttribute("GoldenFreddyTokens", ((plr:GetAttribute("GoldenFreddyTokens") :: number?) or 0) + 1)
			end]], [[			if not (fn and fn:Invoke(plr)) then assert(keep(plr, "golden", rid), "golden revive not saved") end   -- u252]] },
	{ [[local handled: { [string]: boolean } = {}
local function processReceipt(r: any): Enum.ProductPurchaseDecision
]], [[-- u252: while Roblox's window is open for the last player down, the night waits for them (at most 25 s after each death; GameLoop)
do
	local HOLD = 25
	local ends: { [Player]: number } = {}
	local re = Instance.new("RemoteEvent"); re.Name = "ReviveHold"; re.Parent = RS
	re.OnServerEvent:Connect(function(plr: Player, on: any)
		if on == true and plr:GetAttribute("Spectating") and playing() then
			ends[plr] = ends[plr] or workspace:GetServerTimeNow() + HOLD
			plr:SetAttribute("ReviveHoldUntil", ends[plr])
		elseif on == false then plr:SetAttribute("ReviveHoldUntil", nil) end
	end)
	local function hook(plr: Player)
		plr:GetAttributeChangedSignal("Spectating"):Connect(function() ends[plr] = nil; plr:SetAttribute("ReviveHoldUntil", nil) end)
	end
	Players.PlayerAdded:Connect(hook)
	for _, p in ipairs(Players:GetPlayers()) do hook(p) end
	Players.PlayerRemoving:Connect(function(p) ends[p] = nil end)
end

local handled: { [string]: boolean } = {}
local grantReceipt: (any) -> Enum.ProductPurchaseDecision
local inHand: { [string]: boolean } = {}
local function processReceipt(r: any): Enum.ProductPurchaseDecision   -- u252: the same receipt twice at once: the second waits for the first
	local id = tostring(r.PurchaseId)
	while inHand[id] do task.wait() end
	inHand[id] = true
	local ok, res = pcall(grantReceipt, r)
	inHand[id] = nil
	if not ok then warn("[NightProducts] receipt failed:", res); return Enum.ProductPurchaseDecision.NotProcessedYet end
	return res
end
function grantReceipt(r: any): Enum.ProductPurchaseDecision
]] },
})
write[2] = patch(gf, {
	{ [[	if not playing() then return false, "The night is over." end
]], [[	if not playing() then return false, "The night is over." end
	if not dev and ((workspace:GetAttribute("TimeLeft") :: number?) or 999) < 15 then return false, "The night is almost over. It is still saved." end   -- u252
]] },
	{ [[	active[plr] = nil
	freeVictim(g, true)]], [[	active[plr] = nil
	-- u252: gone again within seconds and not by his own doing (fell out of the map, body removed): the revive goes back on the account
	local gx: any = g
	if gx.paid and os.clock() - gx.born < 10 and playing() and plr.Parent == Players and (why == "humanoid died" or why == "character removed") then
		task.spawn(function()
			local kind = gx.kind or "golden"
			local Bank: any = require(SS:WaitForChild("ReviveBank"))
			local ok = Bank.grant(plr.UserId, kind, 1, "back-" .. game:GetService("HttpService"):GenerateGUID(false))
			if ok and toast then toast:FireClient(plr, "That revive went wrong. It is saved on your account again.") end
		end)
	end
	freeVictim(g, true)]] },
	{ [[	active[plr] = g
	reviving[plr] = nil]], [[	local gx: any = g; gx.born = os.clock(); gx.paid = not dev   -- u252
	active[plr] = g
	reviving[plr] = nil]] },
})
write[3] = patch(bank, {
	{ [[	return true, function()
		write(plr.UserId, function(rec)
			if fromVip and type(rec.vip) == "table" then rec.vip[kind] = math.max(0, (rec.vip[kind] or 0) - 1)
			else rec.n[kind] = (rec.n[kind] or 0) + 1 end
			return true
		end)
	end]], [[	return true, function()
		for i = 1, 5 do   -- u252: until it is written
			if write(plr.UserId, function(rec)
				if fromVip and type(rec.vip) == "table" then rec.vip[kind] = math.max(0, (rec.vip[kind] or 0) - 1)
				else rec.n[kind] = (rec.n[kind] or 0) + 1 end
				return true
			end) then return end
			task.wait(i * 2)
		end
	end]] },
	{ [[	local got: any = nil
	for i = 1, 3 do
		local ok, v = pcall(function() return (store :: DataStore):GetAsync("u" .. plr.UserId) end)
		if ok then got = v; break end
		if isStudio then got = memory[plr.UserId]; break end
		task.wait(i)
	end]], [[	local got: any = nil
	local tries = 0
	while plr.Parent and recs[plr] == nil do   -- u252: until it is read, or somebody pays for a revive they already have
		local ok, v = pcall(function() return (store :: DataStore):GetAsync("u" .. plr.UserId) end)
		if ok then got = v; break end
		if isStudio then got = memory[plr.UserId]; break end
		tries += 1
		task.wait(math.min(tries * 2, 20))
	end]] },
})
write[4] = patch(loop, {
	{ [[			local over = allDeadAt ~= nil and os.clock() - allDeadAt >= REVIVE_GRACE]], [[			-- u252: somebody has Roblox's purchase window open for a revive (NightProducts ReviveHold): the clocks stand still
			if allDeadAt then
				for _, plr in ipairs(list) do
					if ((plr:GetAttribute("ReviveHoldUntil") :: number?) or 0) > workspace:GetServerTimeNow() then
						allDeadAt += 0.25; timeLeft += 0.25
						workspace:SetAttribute("AllDeadAt", workspace:GetServerTimeNow() - (os.clock() - allDeadAt))
						break
					end
				end
			end
			local over = allDeadAt ~= nil and os.clock() - allDeadAt >= REVIVE_GRACE]] },
})
write[5] = patch(win, {
	{ [[local function buy(id: number?)
	if id and id ~= 0 then MPS:PromptProductPurchase(player, id) end
end]], [[local function hold(on: boolean)   -- u252: the night waits while Roblox's window is open
	local re = RS:FindFirstChild("ReviveHold") :: RemoteEvent?
	if re then re:FireServer(on) end
end
local function buy(id: number?)
	if id and id ~= 0 then hold(true); MPS:PromptProductPurchase(player, id) end
end
MPS.PromptProductPurchaseFinished:Connect(function(userId, _, bought)
	if userId == player.UserId and not bought then hold(false) end   -- bought: it waits for the delivery
end)]] },
})
for _, f in write do f() end
return table.concat(out, ", ")

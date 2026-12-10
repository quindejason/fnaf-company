-- u96 installer (Nights 1-3): dev menu Robux tools. Exact-text patches; dry run first, nothing changes unless every patch matches once.
local SES = game:GetService("ScriptEditorService")
local SS = game:GetService("ServerStorage")
local function at(path) local o = game for part in path:gmatch("[^%.]+") do o = o:FindFirstChild(part) if not o then return nil end end return o end
local report = {}
local plan = {}
plan[#plan+1] = { path = "ServerScriptService.GoldenFreddyService", hunks = {
{ [[local function eligible(plr: Player): (boolean, string?)]], [[local function eligible(plr: Player, dev: boolean?): (boolean, string?)]] },
{ [[	if not anySurvivor(plr) and not (RunService:IsStudio() and workspace:GetAttribute("GF_StudioTest")) then]], [[	-- u96 (10 Dec 2026, Stark): the F2 dev menu (DevTools, dev-checked on the server) may turn a dev into him solo
	if not dev and not anySurvivor(plr) and not (RunService:IsStudio() and workspace:GetAttribute("GF_StudioTest")) then]] },
{ [[local function start(plr: Player): boolean
	local ok = eligible(plr)
	if not ok then return false end]], [[local function start(plr: Player, dev: boolean?): (boolean, string?)
	local ok, why = eligible(plr, dev)
	if not ok then return false, why end]] },
{ [[(reviveFn :: BindableFunction).OnInvoke = function(plr: Player): boolean
	local okCall, started = pcall(start, plr)
	if not okCall then warn("[GoldenFreddy] start failed:", started); reviving[plr] = nil; return false end
	return started == true
end]], [[-- u96 (10 Dec 2026, Stark): opts is server-only (a BindableFunction). DevTools passes { dev = true } (no survivor needed)
-- or { stop = true } (end his run now; the player is left Spectating, DevTools revives them). Purchases pass nothing.
(reviveFn :: BindableFunction).OnInvoke = function(plr: Player, opts: any): (boolean, string?)
	if type(opts) == "table" and opts.stop then
		if not active[plr] then return false, "You aren't Golden Freddy." end
		endGF(plr, "dev menu")
		return true, nil
	end
	local dev = type(opts) == "table" and opts.dev == true
	local okCall, started, why = pcall(start, plr, dev)
	if not okCall then warn("[GoldenFreddy] start failed:", started); reviving[plr] = nil; return false, "error" end
	return started == true, why
end]] },
} }
plan[#plan+1] = { path = "ServerScriptService.NightProducts", hunks = {
{ [[local handled: { [string]: boolean } = {}
MPS.ProcessReceipt = function(r)]], [[local handled: { [string]: boolean } = {}
local function processReceipt(r: any): Enum.ProductPurchaseDecision]] },
{ [[	handled[r.PurchaseId] = true
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
]], [[	handled[r.PurchaseId] = true
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
MPS.ProcessReceipt = processReceipt
-- u96 (10 Dec 2026, Stark): the F2 dev menu gives any developer product free. DevTools (dev-checked on the server) invokes
-- ServerStorage.DevReceipt with a made-up receipt (PurchaseId "DEV-...", CurrencySpent 0), so the grant runs exactly the
-- same code as a real purchase, forwards included. Server-only: clients can't reach a BindableFunction.
do
	local SSd = game:GetService("ServerStorage")
	local dr = SSd:FindFirstChild("DevReceipt") :: BindableFunction?
	if not dr then local b = Instance.new("BindableFunction"); b.Name = "DevReceipt"; b.Parent = SSd; dr = b end
	(dr :: BindableFunction).OnInvoke = processReceipt
end
]] },
} }
plan[#plan+1] = { path = "ServerScriptService.MonetizationService", hunks = {
{ [[local function added(plr: Player)
	plr.CharacterAppearanceLoaded:Connect(function() applyUniform(plr); vipTag(plr) end)
	-- u75 (8 Dec 2026, reesesbowls): passes given from the lobby dev panel (DevTools GIVE) live in AdminPasses_v1
	-- { passes = { key = true } }; switch them on before the saved beam / uniform below is re-equipped. Studio: none.
	if not game:GetService("RunService"):IsStudio() then
		local okA, v = pcall(function() return game:GetService("DataStoreService"):GetDataStore("AdminPasses_v1"):GetAsync("u" .. plr.UserId) end)
		if okA and type(v) == "table" and type(v.passes) == "table" then
			for key, on in pairs(v.passes) do
				if on == true and type(key) == "string" and M.Passes[key] then plr:SetAttribute("Pass_" .. key, true) end
			end
		end
	end
	for key in pairs(M.Passes) do checkPass(plr, key) end]], [[-- u75 (8 Dec 2026, reesesbowls): passes given from the lobby dev panel (DevTools GIVE) live in AdminPasses_v1
-- { passes = { key = true } }; switch them on before the saved beam / uniform below is re-equipped. Studio: none.
local function adminPasses(plr: Player)
	if game:GetService("RunService"):IsStudio() then return end
	local okA, v = pcall(function() return game:GetService("DataStoreService"):GetDataStore("AdminPasses_v1"):GetAsync("u" .. plr.UserId) end)
	if okA and type(v) == "table" and type(v.passes) == "table" then
		for key, on in pairs(v.passes) do
			if on == true and type(key) == "string" and M.Passes[key] then plr:SetAttribute("Pass_" .. key, true) end
		end
	end
end

-- u96 (10 Dec 2026, Stark: "make sure all devs have every gamepass unlocked"): a dev (player attribute IsDev, set by
-- this place's DevTools from its isDev rule) gets Pass_<key> = true for EVERY key in Monetization.Passes, so a new pass
-- only needs its key + id added there. The F2 panel's "All gamepasses" toggle (DevTools sets DevPassesOff) takes the
-- ones given this way back off, to test as a normal player; real ownership and AdminPasses_v1 are then checked again.
local devGiven: { [Player]: { [string]: boolean } } = {}
local function syncDevPasses(plr: Player)
	if plr.Parent ~= Players then return end
	local given = devGiven[plr] or {}
	devGiven[plr] = given
	if plr:GetAttribute("IsDev") == true and plr:GetAttribute("DevPassesOff") ~= true then
		for key, id in pairs(M.Passes) do
			if id ~= 0 and not plr:GetAttribute("Pass_" .. key) then plr:SetAttribute("Pass_" .. key, true); given[key] = true end
		end
		vipTag(plr)
	else
		if next(given) == nil then return end
		for key in pairs(given) do plr:SetAttribute("Pass_" .. key, nil) end
		table.clear(given)
		adminPasses(plr)
		for key in pairs(M.Passes) do checkPass(plr, key) end
		-- take off what they no longer own
		local beam = plr:GetAttribute("Beam") :: string?
		if beam and not M.owns(plr, "beam_" .. beam) then plr:SetAttribute("Beam", nil) end
		local uni = plr:GetAttribute("Uniform") :: string?
		if uni and not M.owns(plr, "uni_" .. uni) then equip(plr, "uniform", nil) end
		if not plr:GetAttribute("Pass_vip") then
			local head = plr.Character and plr.Character:FindFirstChild("Head")
			local tag = head and head:FindFirstChild("VipTag")
			if tag then tag:Destroy() end
			local sp = head and head:FindFirstChild("VipSparkles")
			if sp then sp:Destroy() end
		end
	end
end

local function added(plr: Player)
	plr.CharacterAppearanceLoaded:Connect(function() applyUniform(plr); vipTag(plr) end)
	plr:GetAttributeChangedSignal("IsDev"):Connect(function() syncDevPasses(plr) end)
	plr:GetAttributeChangedSignal("DevPassesOff"):Connect(function() syncDevPasses(plr) end)
	syncDevPasses(plr)
	adminPasses(plr)
	for key in pairs(M.Passes) do checkPass(plr, key) end]] },
{ [[	if pendingSave[plr] then pendingSave[plr] = nil; save(plr) end
	lastEquip[plr] = nil]], [[	if pendingSave[plr] then pendingSave[plr] = nil; save(plr) end
	lastEquip[plr] = nil
	devGiven[plr] = nil]] },
} }
plan[#plan+1] = { path = "ServerScriptService.DevTools", hunks = {
{ [[local function devTarget(arg) return typeof(arg) == "number" and Players:GetPlayerByUserId(arg) or nil end
]], [[local function devTarget(arg) return typeof(arg) == "number" and Players:GetPlayerByUserId(arg) or nil end

-- u96 (10 Dec 2026, Stark: "make sure all devs have every gamepass unlocked, and give us a button in the f2 dev menu
-- that lets us turn into golden freddy in whatever game were in, and also lets us give ourselves any dev product"):
--   * passes: MonetizationService gives a dev every Monetization.Passes key; "dev_passes" toggles DevPassesOff.
--   * "gf_become" / "gf_stop": ServerStorage.GoldenFreddyRevive (GoldenFreddyService) with { dev = true } / { stop = true }.
--   * "products": every developer product of the experience (MarketplaceService:GetDeveloperProductsAsync, so new
--     ones appear by themselves), cached 60 s. "give_product" id: a made-up receipt (CurrencySpent 0) through this
--     place's own ProcessReceipt via ServerStorage.DevReceipt (NightProducts / Lobby ShopService). No Robux is charged.
local MPS = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local productCache, productAt = nil, 0
local function devProducts()
	if productCache and os.clock() - productAt < 60 then return productCache end
	local list = {}
	local ok = pcall(function()
		local pages = MPS:GetDeveloperProductsAsync()
		while true do
			for _, it in ipairs(pages:GetCurrentPage()) do
				if typeof(it.ProductId) == "number" then
					table.insert(list, { id = it.ProductId, name = tostring(it.Name or it.ProductId), price = tonumber(it.PriceInRobux) or 0 })
				end
			end
			if pages.IsFinished then break end
			pages:AdvanceToNextPageAsync()
		end
	end)
	if not ok and productCache then return productCache end
	table.sort(list, function(a, b) return a.name < b.name end)
	productCache, productAt = list, os.clock()
	return list
end
local function devGive(plr, id)
	local entry
	for _, p in ipairs(devProducts()) do if p.id == id then entry = p break end end
	if not entry then return false, "unknown product" end
	local dr = SS:FindFirstChild("DevReceipt")
	if not dr then return false, "this place has no receipt hook" end
	local receipt = { PlayerId = plr.UserId, ProductId = id, PurchaseId = "DEV-" .. HttpService:GenerateGUID(false),
		CurrencySpent = 0, CurrencyType = Enum.CurrencyType.Robux, PlaceIdWherePurchased = game.PlaceId }
	local ok, res = pcall(function() return dr:Invoke(receipt) end)
	if ok and res == Enum.ProductPurchaseDecision.PurchaseGranted then return true, "given free: " .. entry.name end
	if not ok then warn("[DevTools] give_product failed:", res) return false, entry.name .. ": error (see output)" end
	return false, entry.name .. " isn't used in this place"
end
]] },
{ [=[	if cmd == "tp" then
		local cf = typeof(arg) == "string" and SPOTS[arg]]=], [=[	-- u96 dev purchases
	if cmd == "dev_passes" then
		local off = not plr:GetAttribute("DevPassesOff"); plr:SetAttribute("DevPassesOff", off or nil)
		return true, off and "All gamepasses OFF: only what you really own" or "All gamepasses ON"
	elseif cmd == "products" then
		return true, devProducts()
	elseif cmd == "give_product" then
		if typeof(arg) ~= "number" then return false, "bad product" end
		return devGive(plr, arg)
	elseif cmd == "gf_become" or cmd == "gf_stop" then
		local fn = SS:FindFirstChild("GoldenFreddyRevive")
		if not fn then return false, "no Golden Freddy in this place" end
		if cmd == "gf_become" then
			local ok, started, why = pcall(function() return fn:Invoke(plr, { dev = true }) end)
			if ok and started then return true, "you are Golden Freddy" end
			return false, (ok and why) or "couldn't start"
		end
		local ok, stopped, why = pcall(function() return fn:Invoke(plr, { stop = true }) end)
		if not (ok and stopped) then return false, (ok and why) or "couldn't stop" end
		task.delay(0.5, function() devRevive(plr) end)
		return true, "back to normal"
	end

	if cmd == "tp" then
		local cf = typeof(arg) == "string" and SPOTS[arg]]=] },
} }
plan[#plan+1] = { path = "StarterPlayer.StarterPlayerScripts.DevPanel", hunks = {
{ [[button(pl, "Revive everyone", function() server("revive_all") end)
]], [[button(pl, "Revive everyone", function() server("revive_all") end)

-- u96 (10 Dec 2026, Stark): Robux items free for devs. Every action is checked on the server (DevTools isDev).
local rb = section("Robux items (free for devs)")
local loadProducts
local pb, pst = button(rb, "All gamepasses", function(b, st)
	server("dev_passes")
	task.delay(0.3, function() setOn(b, st, player:GetAttribute("DevPassesOff") ~= true) end)
end)
setOn(pb, pst, player:GetAttribute("DevPassesOff") ~= true)
button(rb, "Become Golden Freddy", function() server("gf_become") end)
button(rb, "Stop Golden Freddy", function() server("gf_stop") end)
button(rb, "Reload product list", function() loadProducts() end)
local prods = section("Dev products: click = get it free")
prods:FindFirstChildOfClass("UIGridLayout").CellSize = UDim2.new(1, 0, 0, 26)   -- one per row: names are long
loadProducts = function()
	for _, c in ipairs(prods:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	local ok, good, list = pcall(function() return rf:InvokeServer("products") end)
	if not (ok and good and type(list) == "table") then
		button(prods, "Couldn't load: retry", function() loadProducts() end)
		return
	end
	for _, p in ipairs(list) do
		local b = button(prods, string.format("%s  R$%d", tostring(p.name), tonumber(p.price) or 0), function() server("give_product", p.id) end)
		b.TextTruncate = Enum.TextTruncate.AtEnd; b.TextSize = 12
	end
	if #list == 0 then button(prods, "No products found", function() loadProducts() end) end
end
task.spawn(loadProducts)
]] },
} }
local results = {}
for _, p in ipairs(plan) do
  local s = at(p.path)
  if not s then error("missing " .. p.path) end
  local src = s.Source
  if src:find("u96 (10 Dec 2026, Stark", 1, true) then table.insert(report, p.path .. ": already has u96, skipped") continue end
  for i, h in ipairs(p.hunks) do
    local a = src:find(h[1], 1, true)
    if not a then error(p.path .. " patch " .. i .. " not found") end
    if src:find(h[1], a + 1, true) then error(p.path .. " patch " .. i .. " not unique") end
    src = src:sub(1, a - 1) .. h[2] .. src:sub(a + #h[1])
  end
  results[#results + 1] = { s = s, src = src }
end
local folder = SS:FindFirstChild("Backup_u96_DevMenu") or Instance.new("Folder"); folder.Name = "Backup_u96_DevMenu"; folder.Parent = SS
for _, r in ipairs(results) do
  if not folder:FindFirstChild(r.s.Name) then local c = r.s:Clone(); if c:IsA("BaseScript") then c.Enabled = false end; c.Parent = folder end
  SES:UpdateSourceAsync(r.s, function() return r.src end)
  table.insert(report, r.s:GetFullName() .. ": patched")
end
return table.concat(report, "\n")

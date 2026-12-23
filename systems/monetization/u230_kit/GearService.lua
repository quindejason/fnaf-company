--!strict
-- GearService (server, every place). u230 (22 Dec 2026, Brady): the credit cosmetics in ReplicatedStorage.GearCatalog.
--   * Owned: StoreOwned_v1 "u_<userId>".gear (written by StoreService when bought in the lobby). In the lobby (script attribute
--     Lobby) it follows the StoreOwned player attribute, so a purchase counts at once. Owning <id> = attribute Pass_gear_<id>.
--   * Worn: flashlights are ordinary FlashSkins (Cosmetics_v1, MonetizationService); the plushie and the aura are saved here,
--     GearEquip_v1 "u<userId>" { pal, aura }, and shown as the player attributes Pal and Aura.
--   * Client: ReplicatedStorage.GearAction:InvokeServer(slot, id or nil) -> ok, message. Server scripts: ServerStorage.GearEquip.
-- Studio: worn choices last for the session only. Set workspace attribute GearTest to own everything in a Studio test.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local DSS = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local isStudio = game:GetService("RunService"):IsStudio()
local G = require(RS:WaitForChild("GearCatalog")) :: any
local M = require(RS:WaitForChild("Monetization")) :: any
local inLobby = script:GetAttribute("Lobby") == true
if inLobby then task.defer(function() require(SS:WaitForChild("ReviveBank")) end) end   -- so saved revives are read on join, not at the first purchase

local function ds(name: string): DataStore?
	local ok, s = pcall(function() return DSS:GetDataStore(name) end)
	return ok and s or nil
end
local ownedStore, wornStore, looksStore = ds("StoreOwned_v1"), ds("GearEquip_v1"), ds("Cosmetics_v1")
local function get(s: DataStore?, key: string): (boolean, any)
	if not s then return false, nil end
	for i = 1, 3 do
		local ok, v = pcall(function() return (s :: DataStore):GetAsync(key) end)
		if ok then return true, v end
		task.wait(i)
	end
	return false, nil
end

local rf = Instance.new("RemoteFunction"); rf.Name = "GearAction"; rf.Parent = RS
local bf = Instance.new("BindableFunction"); bf.Name = "GearEquip"; bf.Parent = SS

local loaded: { [Player]: boolean } = {}
local dirty: { [Player]: boolean } = {}
-- a look that used to be a Robux pass (GearCatalog.PassItems) counts as owned with the pass too
local function owns(plr: Player, id: string): boolean
	local it = G.ById[id]
	if it and it.pass then return M.owns(plr, it.pass) end
	return plr:GetAttribute("Pass_gear_" .. id) == true
end
local function give(plr: Player, id: string) plr:SetAttribute("Pass_" .. (G.ById[id].pass or "gear_" .. id), true) end
local function setOwned(plr: Player, list: any)
	if type(list) ~= "table" then return end
	for _, id in ipairs(list) do if type(id) == "string" and G.ById[id] and not owns(plr, id) then give(plr, id) end end
end
local function fromLobby(plr: Player)
	local raw = plr:GetAttribute("StoreOwned")
	if type(raw) ~= "string" then return end
	local ok, t = pcall(function() return HttpService:JSONDecode(raw) end)
	if ok and type(t) == "table" then setOwned(plr, t.gear) end
end

local function show(plr: Player)
	local ch = plr.Character
	if not ch or not ch.Parent then return end
	local hidden = plr:GetAttribute("GoldenFreddy") or plr:GetAttribute("DevInvisible")
	G.putPal(ch, not hidden and plr:GetAttribute("Pal") or nil)
	G.putAura(ch, not hidden and plr:GetAttribute("Aura") or nil)
end

local function save(plr: Player)
	if isStudio or not wornStore or not loaded[plr] then return end   -- (never save over a record that failed to load)
	local rec = { pal = plr:GetAttribute("Pal"), aura = plr:GetAttribute("Aura") }
	local ok, err = pcall(function() (wornStore :: DataStore):SetAsync("u" .. plr.UserId, rec, { plr.UserId }) end)
	if not ok then warn("[GearService] save failed: ", err) end
end
local function saveSoon(plr: Player)
	if dirty[plr] then return end
	dirty[plr] = true
	task.delay(5, function() if dirty[plr] then dirty[plr] = nil; save(plr) end end)
end

local function wear(plr: Player, slot: any, id: any): (boolean, string)
	local attr = type(slot) == "string" and G.ATTR[slot]
	if not attr then return false, "Unknown item." end
	local it = nil
	if id ~= nil then
		it = type(id) == "string" and G.ById[id] or nil
		if not it or it.slot ~= slot then return false, "Unknown item." end
		if inLobby then fromLobby(plr) end   -- bought a moment ago: StoreOwned is written before this is asked
		if not owns(plr, id) then return false, "You don't own that yet." end
	end
	if slot == "uniform" then   -- MonetizationService dresses and saves it (lobby only: in a Night it is put on by EquipCosmetic)
		local eq = SS:FindFirstChild("EquipCosmeticServer") :: BindableFunction?
		if not eq then return false, "Change it in the lobby." end
		if not eq:Invoke(plr, "uniform", it and it.wear or nil) then return false, "Couldn't put that on." end
	elseif slot == "flash" then
		local eq = SS:FindFirstChild("EquipCosmeticServer") :: BindableFunction?   -- lobby: saved by MonetizationService
		if eq then eq:Invoke(plr, "flash", id) else plr:SetAttribute("FlashSkin", id) end
	else
		plr:SetAttribute(attr, id)
		show(plr)
		saveSoon(plr)
	end
	return true, it and ("Wearing: " .. it.name) or "Taken off."
end
bf.OnInvoke = wear
local last: { [Player]: number } = {}
rf.OnServerInvoke = function(plr, slot, id)
	if os.clock() - (last[plr] or 0) < 0.3 then return false, "Slow down a little." end
	last[plr] = os.clock()
	return wear(plr, slot, id)
end

local function added(plr: Player)
	plr.CharacterAppearanceLoaded:Connect(function() task.defer(show, plr) end)
	for _, a in ipairs({ "GoldenFreddy", "DevInvisible" }) do plr:GetAttributeChangedSignal(a):Connect(function() show(plr) end) end
	if inLobby then
		plr:GetAttributeChangedSignal("StoreOwned"):Connect(function() fromLobby(plr) end)
		fromLobby(plr)
		local t0 = os.clock()
		while plr.Parent and plr:GetAttribute("StoreReady") ~= true and os.clock() - t0 < 30 do task.wait(0.25) end
	else
		local ok, v = get(ownedStore, "u_" .. plr.UserId)
		if ok and type(v) == "table" then setOwned(plr, v.gear) end
	end
	if isStudio and workspace:GetAttribute("GearTest") then for id in pairs(G.ById) do give(plr, id) end end
	local ok, w = get(wornStore, "u" .. plr.UserId)
	if plr.Parent ~= Players then return end
	loaded[plr] = ok
	if type(w) == "table" then
		for _, slot in ipairs({ "pal", "aura" }) do
			local id = w[slot]
			if type(id) == "string" and owns(plr, id) and plr:GetAttribute(G.ATTR[slot]) == nil then plr:SetAttribute(G.ATTR[slot], id) end
		end
	end
	-- the saved flashlight: MonetizationService may have looked before we knew it was owned
	local _, look = nil, nil
	if plr:GetAttribute("FlashSkin") == nil or plr:GetAttribute("Uniform") == nil then _, look = get(looksStore, "u" .. plr.UserId) end
	-- the same for a uniform bought with credits
	local uni = type(look) == "table" and look.uniform
	if type(uni) == "string" and G.ById["uni_" .. uni] and owns(plr, "uni_" .. uni) and plr.Parent and plr:GetAttribute("Uniform") == nil and plr:GetAttribute("Costume") == nil then
		local eq = SS:FindFirstChild("EquipCosmeticServer") :: BindableFunction?
		if eq then eq:Invoke(plr, "uniform", uni)
		else
			plr:SetAttribute("Uniform", uni)   -- MonetizationService puts it on every new character
			if plr.Character then (require(RS:WaitForChild("UniformGear")) :: any).dress(plr.Character, uni) end
		end
	end
	if plr:GetAttribute("FlashSkin") == nil then
		local id = type(look) == "table" and look.flash
		if type(id) == "string" and G.ById[id] and owns(plr, id) and plr.Parent and plr:GetAttribute("FlashSkin") == nil then
			plr:SetAttribute("FlashSkin", id)
			if plr:GetAttribute("KeptFlashSkin") == id then plr:SetAttribute("KeptFlashSkin", nil) end
		end
	end
	show(plr)
end
Players.PlayerAdded:Connect(added)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(added, p) end
Players.PlayerRemoving:Connect(function(plr)
	if dirty[plr] then dirty[plr] = nil; save(plr) end
	loaded[plr], last[plr] = nil, nil
end)

local R = {}
do local ok, r = pcall(function()
local SS = game.ServerStorage
local f = SS:FindFirstChild("Backup_u135_Shop") or Instance.new("Folder")
f.Name = "Backup_u135_Shop"; f.Parent = SS
local names = { "Monetization", "N4Shop", "GlamrockCatalog", "MonetizationService", "CupcakeService", "FriendlyFigureStore",
	"FriendlyFreddyService", "ShopService", "LobbyComputer", "CupcakeShopClient", "DevPanel", "N4LaunchPopup", "SupplyTerminal", "CodeList", "FlashlightService" }
local done = {}
for _, n in ipairs(names) do
	if not f:FindFirstChild(n) then
		for _, root in ipairs({ game.ReplicatedStorage, game.ServerScriptService, game.StarterPlayer.StarterPlayerScripts, SS }) do
			local x = root:FindFirstChild(n)
			if x and x ~= f and x:IsA("LuaSourceContainer") then
				local c = x:Clone(); if c:IsA("Script") or c:IsA("LocalScript") then c.Disabled = true end
				c.Parent = f; table.insert(done, n); break
			end
		end
	end
end
return "backed up: " .. table.concat(done, ",")
end); table.insert(R, "backup: " .. tostring(r)) end
do local ok, r = pcall(function()
-- u135 Monetization patch (run in Edit; idempotent: skips if already patched)
local mod = game.ReplicatedStorage.Monetization
local s = mod.Source
if s:find("beam_switcher", 1, true) then return "already patched" end
local function rep(old, new)
	local a, b = s:find(old, 1, true)
	assert(a, "anchor not found: " .. old:sub(1, 60))
	assert(not s:find(old, b + 1, true), "anchor not unique: " .. old:sub(1, 60))
	s = s:sub(1, a - 1) .. new .. s:sub(b + 1)
end
rep([[	beam_red = 2108716328, beam_green = 2103970999, beam_purple = 2107624565, beam_gold = 2108074474, beam_all = 2105740951,
]], [[	-- u135 (20 Dec 2026, Hannah): the five per-colour beam passes are retired (off sale, see M.LegacyPasses). One pass now
	-- lets you pick ANY beam colour and change it whenever you like. Owners of any old beam pass get it free (MonetizationService).
	beam_switcher = 2132008739,   -- Flashlight Color Switcher, 49 R$
	glamrock_perm = 2130226617,   -- u135: Permanent Glamrock Freddy, 199 R$: a free Glamrock Freddy every night run (FriendlyFigureStore)
]])
rep([[M.Beams = {]], [[-- u135: retired passes that are still CHECKED (never sold): owning any of them grants beam_switcher (MonetizationService
-- also saves that grant in DataStore BeamSwitcherGrant_v1, so it sticks even if a later ownership check fails).
M.LegacyPasses = { beam_red = 2108716328, beam_green = 2103970999, beam_purple = 2107624565, beam_gold = 2108074474, beam_all = 2105740951 }
-- u135 bundles: owning the bundle pass counts as owning each item in it (M.owns; MonetizationService also mirrors them onto
-- Pass_<item> attributes so scripts that read the attribute directly work too). VIP (199 R$) = crown + chat tag + these;
-- its free Chica's Cupcake every night run is in CupcakeService (mode "vip"), not a pass.
M.Bundles = { vip = { beam_switcher = true, freddle_buddy = true, xmas_tree = true } }
-- u135: beam colour presets shown as swatches in the picker (BeamPicker). Any other colour is stored as "#rrggbb".
M.BeamPresets = { "ff463c", "ff8c1e", "ffcd5a", "f5ff64", "5aff78", "28dcaa", "46e6ff", "3c8cff", "6450ff", "b964ff", "ff5ac8", "ffffff" }
M.Beams = {]])
rep([[function M.owns(plr: Player, key: string): boolean
	if plr:GetAttribute("Pass_" .. key) then return true end
	if M.PackContents[key] and plr:GetAttribute("Pass_n4_pack") then return true end   -- u116
	return key:sub(1, 5) == "beam_" and plr:GetAttribute("Pass_beam_all") == true
end]], [[-- u135: a custom beam colour is the string "#rrggbb". M.Beams["#rrggbb"] answers { name = "Custom", color = ... } (a
-- metatable), so every script that does Beams[player:GetAttribute("Beam")] keeps working. Presets keep their keys.
local MIN_V = 0.45   -- a beam must still light the way: darker picks are brightened to this value
function M.normBeam(v: any): string?
	if type(v) ~= "string" then return nil end
	if rawget(M.Beams, v) then return v end
	local hex = v:match("^#?(%x%x%x%x%x%x)$")
	if not hex then return nil end
	local c = Color3.fromHex(hex)
	local h, sat, val = c:ToHSV()
	if val < MIN_V then c = Color3.fromHSV(h, sat, MIN_V) end
	return "#" .. string.lower(c:ToHex())
end
setmetatable(M.Beams, { __index = function(_, k)
	if type(k) ~= "string" then return nil end
	local hex = k:match("^#(%x%x%x%x%x%x)$")
	if not hex then return nil end
	return { name = "Custom", color = Color3.fromHex(hex), order = 99 }
end })
function M.owns(plr: Player, key: string): boolean
	if key:sub(1, 5) == "beam_" then key = "beam_switcher" end   -- u135: every beam colour comes from the one pass
	if plr:GetAttribute("Pass_" .. key) then return true end
	if M.PackContents[key] and plr:GetAttribute("Pass_n4_pack") then return true end   -- u116
	for bundle, set in pairs(M.Bundles) do
		if set[key] and plr:GetAttribute("Pass_" .. bundle) then return true end
	end
	if key == "beam_switcher" then
		for k in pairs(M.LegacyPasses) do if plr:GetAttribute("Pass_" .. k) then return true end end
	end
	return false
end]])
if s:find("M.Icons = {", 1, true) then rep([[M.Icons = {]], [[M.Icons = {
	beam_switcher = 0, glamrock_perm = 0,   -- u135: icons not uploaded yet (PNGs on Hannah's PC: RobloxGames/n4_robux/icons)]]) end
mod.Source = s
return "patched " .. #s
end); table.insert(R, "mon_patch: " .. tostring(r)) end
do local ok, r = pcall(function()
-- u135 MonetizationService patch (Edit; idempotent)
local scr = game.ServerScriptService.MonetizationService
local s = scr.Source
if s:find("u135", 1, true) then return "already patched" end
local function rep(old, new, all)
	local a, b = s:find(old, 1, true)
	assert(a, "anchor not found: " .. old:sub(1, 70))
	if all then
		local n = 0
		local out, i = {}, 1
		while true do
			local x, y = s:find(old, i, true)
			if not x then break end
			table.insert(out, s:sub(i, x - 1)); table.insert(out, new); i = y + 1; n += 1
		end
		table.insert(out, s:sub(i)); s = table.concat(out); return n
	end
	assert(not s:find(old, b + 1, true), "anchor not unique: " .. old:sub(1, 70))
	s = s:sub(1, a - 1) .. new .. s:sub(b + 1)
	return 1
end
rep([[	local id = M.Passes[key]
	if not id or id == 0 or plr:GetAttribute("Pass_" .. key) then return end]], [[	local id = M.Passes[key] or (M.LegacyPasses and M.LegacyPasses[key])   -- u135: retired beam passes are still checked
	if not id or id == 0 or plr:GetAttribute("Pass_" .. key) then return end]])
-- after checkPass: the u135 bundle + legacy-beam migration helpers
rep([[	if ok and owns then plr:SetAttribute("Pass_" .. key, true) end
end
]], [[	if ok and owns then plr:SetAttribute("Pass_" .. key, true) end
end

-- u135 (20 Dec 2026, Hannah): Flashlight Color Switcher migration + VIP bundle. All server-side.
--  * migrateBeams: anyone who owns ANY retired beam pass (M.LegacyPasses: red, green, purple, gold, all beams) gets
--    Pass_beam_switcher. The grant is also saved in DataStore BeamSwitcherGrant_v1 ("u_<userId>" = os.time()), read on
--    join, so it sticks even when Roblox's ownership check fails that day.
--  * applyBundles: owning a bundle pass (M.Bundles, e.g. vip) sets Pass_<item> for every item in it, so scripts that read
--    the attribute directly (not only Monetization.owns) see it. Items given this way are tracked and taken back if the
--    bundle goes away (dev toggle), then real ownership is checked again.
local switchStore: DataStore? = nil
pcall(function() switchStore = game:GetService("DataStoreService"):GetDataStore("BeamSwitcherGrant_v1") end)
local bundleGiven: { [Player]: { [string]: boolean } } = {}
local function applyBundles(plr: Player)
	if plr.Parent ~= Players then return end
	local given = bundleGiven[plr] or {}
	bundleGiven[plr] = given
	local want: { [string]: boolean } = {}
	for bundle, set in pairs(M.Bundles or {}) do
		if plr:GetAttribute("Pass_" .. bundle) then for item in pairs(set) do want[item] = true end end
	end
	for item in pairs(given) do
		if not want[item] then given[item] = nil; plr:SetAttribute("Pass_" .. item, nil); checkPass(plr, item) end
	end
	for item in pairs(want) do
		if not plr:GetAttribute("Pass_" .. item) then plr:SetAttribute("Pass_" .. item, true); given[item] = true end
	end
end
local function migrateBeams(plr: Player)
	if plr.Parent ~= Players then return end
	for key in pairs(M.LegacyPasses or {}) do checkPass(plr, key) end
	if plr:GetAttribute("Pass_beam_switcher") then applyBundles(plr); return end
	local legacy = false
	for key in pairs(M.LegacyPasses or {}) do if plr:GetAttribute("Pass_" .. key) then legacy = true end end
	if legacy then
		plr:SetAttribute("Pass_beam_switcher", true)
		plr:SetAttribute("BeamSwitcherFromLegacy", true)
		if switchStore and not game:GetService("RunService"):IsStudio() then
			task.spawn(function()
				pcall(function() (switchStore :: DataStore):UpdateAsync("u_" .. plr.UserId, function(old) return old or os.time() end) end)
			end)
		end
	elseif switchStore and not game:GetService("RunService"):IsStudio() then
		local ok, v = pcall(function() return (switchStore :: DataStore):GetAsync("u_" .. plr.UserId) end)
		if ok and v then plr:SetAttribute("Pass_beam_switcher", true); plr:SetAttribute("BeamSwitcherFromLegacy", true) end
	end
	applyBundles(plr)
end
]])
-- every full re-check also runs the migration + bundles
local n = rep([[for key in pairs(M.Passes) do checkPass(plr, key) end]], [[for key in pairs(M.Passes) do checkPass(plr, key) end; migrateBeams(plr)]], true)
assert(n >= 1, "no checkPass loops")
-- beam equip: any colour ("#rrggbb", brightened if too dark) or a preset, if you own the switcher (or VIP / an old beam pass)
rep([[if key ~= nil and not (M.Beams[key] and M.owns(plr, "beam_" .. key)) then return false end]],
	[[if key ~= nil then   -- u135: a preset key or any "#rrggbb" colour, with the Flashlight Color Switcher (or VIP / an old beam pass)
			local k = M.normBeam(key)
			if not (k and M.owns(plr, "beam_switcher")) then return false end
			key = k
		end]])
s = s .. [[

-- u135: bundles follow the bundle pass live (a purchase in this server, the dev menu's VIP toggle, admin passes).
local function watchBundles(plr: Player)
	for bundle in pairs(M.Bundles or {}) do
		plr:GetAttributeChangedSignal("Pass_" .. bundle):Connect(function() applyBundles(plr) end)
	end
end
Players.PlayerAdded:Connect(watchBundles)
for _, p in ipairs(Players:GetPlayers()) do watchBundles(p); task.spawn(applyBundles, p) end
Players.PlayerRemoving:Connect(function(p) bundleGiven[p] = nil end)
]]
scr.Source = s
return "patched " .. #s .. " loops " .. n
end); table.insert(R, "ms_patch: " .. tostring(r)) end
do local ok, r = pcall(function()
-- u135 CupcakeService patch (Edit; idempotent): VIP gets ONE free one-use cupcake per night run.
local scr = game.ServerScriptService.CupcakeService
local s = scr.Source
if s:find("u135", 1, true) then return "already patched" end
local function rep(old, new)
	local a, b = s:find(old, 1, true)
	assert(a, "anchor not found: " .. old:sub(1, 70))
	assert(not s:find(old, b + 1, true), "anchor not unique: " .. old:sub(1, 70))
	s = s:sub(1, a - 1) .. new .. s:sub(b + 1)
end
rep([[local function modeOf(plr: Player): string?
	if M.owns(plr, "cupcake") then return "pass" end
	if (charges[plr] or 0) > 0 then return "charge" end]], [[-- u135 (20 Dec 2026, Hannah): VIP gets ONE free cupcake use per night run, exactly like a 1,000 CR charge but never
-- saved: it is used before any paid charge, gone after one trip, and comes back at the start of the next run. Tracked by
-- UserId for the whole run, so leaving and rejoining the same server doesn't give a second one. A new run (RoundState
-- going back to "playing" after anything else, e.g. the auto-retry) gives it again. Cupcake Companion pass owners don't
-- need it (their cupcake is reusable), so VIP + pass = "pass" mode.
local vipUsed: { [number]: boolean } = {}
local function vipFree(plr: Player): boolean
	return plr:GetAttribute("Pass_vip") == true and not vipUsed[plr.UserId]
end
local function modeOf(plr: Player): string?
	if M.owns(plr, "cupcake") then return "pass" end
	if vipFree(plr) then return "vip" end
	if (charges[plr] or 0) > 0 then return "charge" end]])
rep([[	plr:SetAttribute("CupcakeCharges", charges[plr] or 0)
	if not out[plr] then]], [[	plr:SetAttribute("CupcakeCharges", charges[plr] or 0)
	plr:SetAttribute("CupcakeVipFree", vipFree(plr))   -- u135
	if not out[plr] then]])
rep([[Players.PlayerAdded:Connect(function(plr)
	plr:GetAttributeChangedSignal("Pass_cupcake"):Connect(function() refresh(plr) end)]], [[Players.PlayerAdded:Connect(function(plr)
	plr:GetAttributeChangedSignal("Pass_cupcake"):Connect(function() refresh(plr) end)
	plr:GetAttributeChangedSignal("Pass_vip"):Connect(function() refresh(plr) end)   -- u135]])
rep([[	p:GetAttributeChangedSignal("Pass_cupcake"):Connect(function() refresh(p) end)]], [[	p:GetAttributeChangedSignal("Pass_cupcake"):Connect(function() refresh(p) end)
	p:GetAttributeChangedSignal("Pass_vip"):Connect(function() refresh(p) end)   -- u135]])
rep([[	if mode == "charge" and home and roundLive() then]], [[	if (mode == "charge" or mode == "vip") and home and roundLive() then   -- u135: the VIP one is one-use too]])
rep([[	if mode == "charge" and not spend(plr) then]], [[	if mode == "vip" then vipUsed[plr.UserId] = true end   -- u135: used up the moment it leaves the hand (no save needed)
	if mode == "charge" and not spend(plr) then]])
s = s .. [[

-- u135: a new night run hands every VIP their free cupcake again (one per run, never stacked: it's a yes/no, not a count)
do
	local lastState = workspace:GetAttribute("RoundState")
	workspace:GetAttributeChangedSignal("RoundState"):Connect(function()
		local st = workspace:GetAttribute("RoundState")
		if st == "playing" and lastState ~= "playing" then
			table.clear(vipUsed)
			for _, p in ipairs(Players:GetPlayers()) do refresh(p) end
		end
		lastState = st
	end)
end
]]
scr.Source = s
return "patched " .. #s
end); table.insert(R, "cc_patch: " .. tostring(r)) end
do local ok, r = pcall(function()
-- u135 FriendlyFigureStore (+ FriendlyFreddyService in nights) patch: Permanent Glamrock Freddy pass (Edit; idempotent)
local SSS = game.ServerScriptService
local st = SSS:FindFirstChild("FriendlyFigureStore")
if not st then return "no store here" end
local s = st.Source
local res = {}
local function mk(src) return function(old, new)
	local a, b = src.s:find(old, 1, true)
	assert(a, "anchor not found: " .. old:sub(1, 70))
	assert(not src.s:find(old, b + 1, true), "anchor not unique: " .. old:sub(1, 70))
	src.s = src.s:sub(1, a - 1) .. new .. src.s:sub(b + 1)
end end
if not s:find("u135", 1, true) then
	local S = { s = s }; local rep = mk(S)
	rep([[local function set(plr: Player, n: number)
	counts[plr] = n
	if plr.Parent == Players then plr:SetAttribute("FriendlyFigures", n) end
	changed:Fire(plr, n)
end]], [[-- u135 (20 Dec 2026, Hannah): Permanent Glamrock Freddy game pass (Monetization.Passes.glamrock_perm, 199 R$). Its owner
-- gets ONE free Glamrock Freddy per night run on top of any saved figures: no figure is spent for it. It is used first.
-- Tracked by UserId for the run (rejoining the same server doesn't refill it); a new run (RoundState back to "playing")
-- gives it again. Store.total(plr) = saved figures + the free one if it is still there; Changed fires with the total.
local freeUsed: { [number]: boolean } = {}
local lastSpendFree: { [Player]: boolean } = {}
function Store.free(plr: Player): boolean
	return M.owns(plr, "glamrock_perm") and not freeUsed[plr.UserId]
end
function Store.total(plr: Player): number
	return (counts[plr] or 0) + (if Store.free(plr) then 1 else 0)
end
local function set(plr: Player, n: number)
	counts[plr] = n
	if plr.Parent == Players then plr:SetAttribute("FriendlyFigures", n); plr:SetAttribute("FriendlyFree", Store.free(plr)) end
	changed:Fire(plr, Store.total(plr))
end
function Store.refreshFree(plr: Player) set(plr, counts[plr] or 0) end]])
	rep([[function Store.spend(plr: Player): boolean
]], [[function Store.spend(plr: Player): boolean
	if Store.free(plr) then   -- u135: the permanent pass's free Freddy for this run goes first, nothing saved
		freeUsed[plr.UserId] = true
		lastSpendFree[plr] = true
		set(plr, counts[plr] or 0)
		return true
	end
	lastSpendFree[plr] = nil
]])
	rep([[function Store.refund(plr: Player)
]], [[function Store.refund(plr: Player)
	if lastSpendFree[plr] then   -- u135: it was the free one: just give it back
		lastSpendFree[plr] = nil
		freeUsed[plr.UserId] = nil
		set(plr, counts[plr] or 0)
		return
	end
]])
	rep([[	Players.PlayerRemoving:Connect(function(p) counts[p] = nil; loaded[p] = nil end)]], [[	Players.PlayerRemoving:Connect(function(p) counts[p] = nil; loaded[p] = nil; lastSpendFree[p] = nil end)
	-- u135: the pass bought / given mid-session, and a new night run refilling the free Freddy
	local function watch(p: Player) p:GetAttributeChangedSignal("Pass_glamrock_perm"):Connect(function() Store.refreshFree(p) end) end
	Players.PlayerAdded:Connect(watch)
	for _, p in ipairs(Players:GetPlayers()) do watch(p) end
	local lastState = workspace:GetAttribute("RoundState")
	workspace:GetAttributeChangedSignal("RoundState"):Connect(function()
		local now = workspace:GetAttribute("RoundState")
		if now == "playing" and lastState ~= "playing" then
			table.clear(freeUsed)
			for _, p in ipairs(Players:GetPlayers()) do Store.refreshFree(p) end
		end
		lastState = now
	end)]])
	st.Source = S.s
	table.insert(res, "store patched")
else
	table.insert(res, "store already")
end
local ffs = SSS:FindFirstChild("FriendlyFreddyService")
if ffs and not ffs.Source:find("u135", 1, true) then
	local F = { s = ffs.Source }; local rep = mk(F)
	rep([[for _, p in ipairs(Players:GetPlayers()) do
	local n = Store.get(p)
	p:SetAttribute("Tool_friendly", if n > 0 then n else nil)
end]], [[for _, p in ipairs(Players:GetPlayers()) do
	local n = Store.total(p)   -- u135: saved figures + the permanent pass's free one
	p:SetAttribute("Tool_friendly", if n > 0 then n else nil)
end]])
	rep([[	if Store.get(plr) < 1 then return end
	if not playing() then]], [[	if Store.total(plr) < 1 then return end   -- u135: counts the permanent pass's free Freddy
	if not playing() then]])
	ffs.Source = F.s
	table.insert(res, "ffs patched")
end
return table.concat(res, ", ")
end); table.insert(R, "ff_patch: " .. tostring(r)) end
return table.concat(R, "\n")

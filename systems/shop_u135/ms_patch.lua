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

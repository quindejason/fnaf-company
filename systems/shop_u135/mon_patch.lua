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

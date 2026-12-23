-- u230 installer. require(this).run(kind, dry): kind = "night" | "lobby" | "story". Finds every text exactly once, or changes nothing in that script.
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SP = game:GetService("StarterPlayer").StarterPlayerScripts
local P = {}
local log
local function find(root, path) local o = root for name in path:gmatch("[^%.]+") do o = o and o:FindFirstChild(name) end return o end
local function backup(s)
	local f = SS:FindFirstChild("Backup_u230_Monetization")
	if not f then f = Instance.new("Folder"); f.Name = "Backup_u230_Monetization"; f.Parent = SS end
	if not f:FindFirstChild(s.Name) then local c = s:Clone(); if c:IsA("BaseScript") then c.Disabled = true end c.Parent = f end
end
local function edit(s, list, dry)
	if not s then table.insert(log, "MISSING SCRIPT " .. tostring(list.name)); return end
	local src, bad = (s.Source:gsub("\r\n", "\n")), false
	for i, e0 in ipairs(list) do
		local e = { (e0[1]:gsub("%] %]", "]]")), (e0[2]:gsub("%] %]", "]]")), all = e0.all }   -- "] ]" keeps long strings closed in the patch files
		local a, b = src:find(e[1], 1, true)
		local again = a and src:find(e[1], b + 1, true)
		if e.all and a then
			local out, pos = {}, 1
			while true do local x, y = src:find(e[1], pos, true); if not x then break end table.insert(out, src:sub(pos, x - 1)); table.insert(out, e[2]); pos = y + 1 end
			table.insert(out, src:sub(pos)); src = table.concat(out)
		elseif not a or again then bad = true; table.insert(log, ("%s #%d %s: %s"):format(s.Name, i, a and "TWICE" or "NOT FOUND", e[1]:sub(1, 70)))
		else src = src:sub(1, a - 1) .. e[2] .. src:sub(b + 1) end
	end
	if bad then table.insert(log, "SKIPPED " .. s.Name); return end
	local okC, err = loadstring and loadstring(src) or true, nil
	if loadstring then okC, err = loadstring(src); if not okC then table.insert(log, s.Name .. " DOES NOT COMPILE: " .. tostring(err)); return end end
	if not dry then
		backup(s)
		local ok, e2 = pcall(function() game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return src end) end)
		if not ok then s.Source = src; table.insert(log, "direct write " .. s.Name .. " " .. tostring(e2)) end
	end
	table.insert(log, "ok " .. s.Name)
end
local function put(class, name, parent, src, attrs)
	local s = parent:FindFirstChild(name)
	if not s then s = Instance.new(class); s.Name = name; s.Source = src; for k, v in pairs(attrs or {}) do s:SetAttribute(k, v) end s.Parent = parent
	else s.Source = src end
	table.insert(log, "put " .. s:GetFullName())
end

local MON = {
	{ "	n4_pack = 2130470753,", "	-- u230 (22 Dec 2026, Brady: every product on its own): the Haunted Lantern alone, and all three uniforms in one\n	lantern = 2130828933,          -- Haunted Lantern flashlight skin, 49 R$\n	uniform_set = 2129031529,      -- Uniform Set, 119 R$ (one by one 3 x 59)\n	n4_pack = 2130470753," },
	{ "Night 4 Supporter Pack, 249 R$", "Night 4 Supporter Pack, 129 R$" },
	{ "M.Products.friendly = 3742605118", "M.Products.revive_pack = 3750355755   -- u230: five Second Shifts for 99 R$, saved on the account (ReviveBank / StoryProducts)\nM.RevivePackSize = 5\nM.Products.friendly = 3742605118" },
	{ "M.Bundles = { vip = { beam_switcher = true, freddle_buddy = true, xmas_tree = true } }", "-- u230 (Brady): VIP is cosmetics only (no free cupcake any more) plus 3 Second Shifts and 1 Golden Freddy revive every day (ReviveBank)\nM.Bundles = { vip = { beam_switcher = true, freddle_buddy = true, xmas_tree = true, lantern = true },\n	uniform_set = { uni_guard = true, uni_tech = true, uni_manager = true } }" },
}
local function mon(dry)
	local m = RS.Monetization
	local list = table.clone(MON)
	local src = m.Source:gsub("\r\n", "\n")
	local tail = src:match("\nreturn M%s*$")
	table.insert(list, { "	return false\nend" .. tail, "	return false\nend\n-- u230: the credit flashlights (GearCatalog) are ordinary skins; owning one = attribute Pass_gear_<id>, set by GearService\ndo\n	local g = script.Parent:FindFirstChild(\"GearCatalog\")\n	if g then\n		for _, it in ipairs((require(g) :: any).Items) do\n			if it.slot == \"flash\" then (M.FlashSkins :: any)[it.id] = { name = it.name, pass = \"gear_\" .. it.id, template = it.template, order = 100 + it.order } end\n		end\n	end\nend\nreturn M\n" })
	edit(m, list, dry)
end

function P.run(kind, dry)
	log = {}
	local K = script.Parent
	local function src(n) return K:FindFirstChild(n).Source end
	if not dry then
		put("ModuleScript", "GearCatalog", RS, src("GearCatalog"))
		put("Script", "GearService", SSS, src("GearService"), { Lobby = kind == "lobby" or nil })
		put("LocalScript", "GearClient", SP, src("GearClient"))
		if kind ~= "story" then put("ModuleScript", "ReviveBank", SS, src("ReviveBank")) end
		-- the models: one asset with the templates, placed and coloured (built by art/credit_gear)
		local a = game:GetService("InsertService"):LoadAsset(130860966443157)
		local pack = a:FindFirstChild("GearPack", true) or a:FindFirstChildWhichIsA("Model")
		for _, c in ipairs(pack:GetChildren()) do local old = RS:FindFirstChild(c.Name); if old then old:Destroy() end c.Parent = RS end
		a:Destroy()
	end
	mon(dry)
	local list = require(K:FindFirstChild("P_" .. kind))
	for _, l in ipairs(list) do
		local root = l.at == "SP" and SP or l.at == "SSS" and SSS or l.at == "SS" and SS or RS
		edit(find(root, l.name), l, dry)
	end
	return table.concat(log, "\n")
end
return P

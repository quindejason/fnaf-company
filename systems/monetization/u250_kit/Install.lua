-- Install (u250). require(kit.Install).run("night" | "lobby" | "endless" | "story", dry) in Edit. Backs up what it changes to ServerStorage.Backup_u250_Shop, then puts the
-- new scripts and models in and applies the P_ files (every text must be found exactly once, or that script is left alone).
local RS, SS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local SES = game:GetService("ScriptEditorService")
local P, log = {}, {}
local ROOT = { SP = SPS, SSS = SSS, SS = SS, RS = RS }
local function find(root, path) local o = root for n in path:gmatch("[^%.]+") do o = o and o:FindFirstChild(n) end return o end
local function bfolder()
	local f = SS:FindFirstChild("Backup_u250_Shop")
	if not f then f = Instance.new("Folder"); f.Name = "Backup_u250_Shop"; f.Parent = SS end
	return f
end
local function backup(s)
	local f = bfolder()
	if f:FindFirstChild(s.Name) then return end
	local c = s:Clone(); if c:IsA("BaseScript") then c.Disabled = true end; c.Parent = f
end
local function write(s, src) local ok = pcall(function() SES:UpdateSourceAsync(s, function() return src end) end); if not ok or s.Source ~= src then s.Source = src end end
local function edit(s, l, dry)
	if not s and l.opt then return end   -- only some Nights have it
	if not s then table.insert(log, "MISSING " .. l.name); return end
	-- always from the backup when there is one, so the installer can be run again after a fix
	local b = SS:FindFirstChild("Backup_u250_Shop") and SS.Backup_u250_Shop:FindFirstChild(s.Name)
	local wrote = b and b:GetAttribute("Wrote")
	if wrote and wrote ~= #(s.Source:gsub("\r\n", "\n")) then table.insert(log, l.name .. " WAS EDITED BY SOMEONE SINCE, left alone (merge by hand, or clear Wrote on its backup)"); return end
	local src, bad = ((b or s).Source:gsub("\r\n", "\n")), false
	for i, e in ipairs(l) do
		local x, y = src:find(e[1], 1, true)
		if not x and e[3] then x, y = src:find(e[3], 1, true) end   -- the same line as an older place has it
		if not x then bad = true; table.insert(log, ("%s #%d NOT FOUND: %s"):format(l.name, i, e[1]:sub(1, 80)))
		elseif src:find(e[1], y + 1, true) then bad = true; table.insert(log, ("%s #%d TWICE: %s"):format(l.name, i, e[1]:sub(1, 80)))
		else src = src:sub(1, x - 1) .. e[2] .. src:sub(y + 1) end
	end
	if bad then return end
	local f, err = loadstring(src)
	if not f then table.insert(log, l.name .. " DOES NOT COMPILE " .. tostring(err)); return end
	if not dry then backup(s); write(s, src); SS.Backup_u250_Shop[s.Name]:SetAttribute("Wrote", #src) end
	table.insert(log, "ok " .. l.name)
end
local function put(class, name, parent, src, attrs, dry)
	local f, err = loadstring(src)
	if not f then table.insert(log, name .. " DOES NOT COMPILE " .. tostring(err)); return end
	if dry then return end
	local s = parent:FindFirstChild(name)
	if not s then s = Instance.new(class); s.Name = name; s.Source = src; for k, v in pairs(attrs or {}) do s:SetAttribute(k, v) end; s.Parent = parent
	else for k, v in pairs(attrs or {}) do s:SetAttribute(k, v) end; write(s, src) end
	table.insert(log, "put " .. name)
end
-- Shadow Freddy: Golden Freddy's rig without its textures (tinting them came out brown), one dark violet, with white eyes
local function shadowRig()
	local g = SS:FindFirstChild("GoldenFreddyRig")
	if not g then return end
	local r = g:Clone(); r.Name = "ShadowFreddyRig"
	for _, d in ipairs(r:GetDescendants()) do
		if d:IsA("MeshPart") and d.TextureID ~= "" then
			d.TextureID = ""; d.Color = Color3.fromRGB(56, 34, 90); d.Material = Enum.Material.SmoothPlastic
		elseif d:IsA("BasePart") and d.Name:find("EyeGlow") then d.Color = Color3.fromRGB(236, 226, 255)
		elseif d:IsA("Light") then d.Color = Color3.fromRGB(190, 120, 255) end
	end
	local old = SS:FindFirstChild("ShadowFreddyRig"); if old then old:Destroy() end
	r.Parent = SS
	local pf = RS:FindFirstChild("RevivePreviews"); if pf then pf:Destroy() end
	pf = Instance.new("Folder"); pf.Name = "RevivePreviews"
	for name, src in pairs({ golden = g, shadow = r }) do
		local m = src:Clone(); m.Name = name
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
			elseif not (d:IsA("SurfaceAppearance") or d:IsA("Model")) then d:Destroy() end
		end
		local hrp = m:FindFirstChild("HumanoidRootPart"); if hrp then hrp:Destroy() end
		m.Parent = pf
	end
	pf.Parent = RS
end
function P.run(kind, dry, opts)
	log = {}
	local kit = script.Parent
	local function src(n) return kit:FindFirstChild(n).Source end
	put("ModuleScript", "KnockoutItems", RS, src("KnockoutItems"), nil, dry)
	if kind == "night" then
		put("ModuleScript", "KnockoutKit", SS, src("KnockoutKit"), nil, dry)
		put("Script", "KnockoutGear", SSS, src("KnockoutGear"), nil, dry)
		put("LocalScript", "KnockoutGearClient", SPS, src("KnockoutGearClient"), nil, dry)
		put("LocalScript", "GlamrockAllyClient", SPS, src("GlamrockAllyClient"), nil, dry)
		put("LocalScript", "FreddyOffer", SPS, src("FreddyOffer"), nil, dry)
		put("Script", "FreddyStand", SSS, src("FreddyStand"), { At = opts and opts.stand or CFrame.lookAt(Vector3.new(40.2, 9.6, 299.25), Vector3.new(40.2, 9.6, 290)), Reach = opts and opts.reach }, dry)
		if not dry then shadowRig() end
	end
	if kind == "story" then
		put("ModuleScript", "KnockoutKit", SS, src("StoryKnockoutKit"), nil, dry)
		put("Script", "KnockoutGear", SSS, src("KnockoutGear"), nil, dry)
		put("LocalScript", "KnockoutGearClient", SPS, src("KnockoutGearClient"), nil, dry)
		put("LocalScript", "GlamrockAllyClient", SPS, src("GlamrockAllyClient"), nil, dry)
		if not dry then shadowRig() end
	end
	if kind == "endless" then
		put("Script", "EndlessShutdown", SSS, src("EndlessShutdown"), nil, dry)
		put("LocalScript", "EndlessShutdownSlot", SPS, src("EndlessShutdownSlot"), nil, dry)
		put("LocalScript", "EndlessGlamrock", SPS, src("EndlessGlamrock"), nil, dry)
		-- needs FriendlyFreddy and FriendlyFreddyAnimator in ReplicatedStorage (copies from a Night). ENDLESS only: he idles at 0.85 of his size too
		local fa = RS:FindFirstChild("FriendlyFreddyAnimator")
		if not fa or not RS:FindFirstChild("FriendlyFreddy") then table.insert(log, "MISSING FriendlyFreddy or FriendlyFreddyAnimator, copy them from a Night")
		elseif not dry then write(fa, (fa.Source:gsub("moveSpeed < 0.6 and s > 0.95", "moveSpeed < 0.6 and s > 0.7"))) end
	end
	if not dry then
		for _, m in ipairs(kit.KnockoutModels:GetChildren()) do
			if kind == "night" or kind == "story" or m.Name == "ShutdownRemoteModel" then   -- the Lobby and ENDLESS only sell the remote
				local old = RS:FindFirstChild(m.Name); if old then old:Destroy() end
				m:Clone().Parent = RS
			end
		end
	end
	for _, l in ipairs(kit:GetChildren()) do
		if (l.Name == "P_bank" and kind ~= "story") or (l.Name == "P_packs" and kind ~= "endless" and kind ~= "story") or l.Name:find("^P_" .. kind) then
			local ok, list = pcall(require, l)
			if not ok then table.insert(log, l.Name .. " BAD: " .. tostring(list))
			else for _, e in ipairs(list) do edit(find(ROOT[e.at], e.name), e, dry) end end
		end
	end
	return table.concat(log, "\n")
end
return P

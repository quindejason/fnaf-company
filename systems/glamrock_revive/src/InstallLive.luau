-- u263 install, in Edit: require(this).run(). Every old script must be byte for byte the one this update was built on, or nothing is written.
-- Backups: ServerStorage.Backup_u263_GlamrockRevive (new scripts are listed there in the attribute New).
local M = {
--[[MANIFEST]]
}
local I = {}
local function hash(s) local x = 0 for i = 1, #s do x = (x * 31 + s:byte(i)) % 4294967296 if i % 400000 == 0 then task.wait() end end return x end
local function find(path) local o = game for w in path:gmatch("[^.]+") do o = if o == game then game:GetService(w) else o:FindFirstChild(w) if not o then return nil end end return o end
local function same(o, len, h) return #o.Source == len and hash(o.Source) == h end
function I.check(after)
	local bad = {}
	for _, r in M[game.PlaceId] do
		local o = find(r[1])
		if after then if not o or not same(o, r[3], r[4]) then table.insert(bad, r[1]) end
		elseif r[5] == false then if o then table.insert(bad, r[1] .. " exists already") end
		elseif not o or not same(o, r[5], r[6]) then table.insert(bad, r[1] .. " is not the version I built on") end
	end
	return #bad == 0, table.concat(bad, ", ")
end
function I.run()
	local SS = game:GetService("ServerStorage")
	if SS:FindFirstChild("Backup_u263_GlamrockRevive") then return "already in" end
	local ok, why = I.check(false)
	if not ok then return "STOPPED, nothing written: " .. why end
	for _, r in M[game.PlaceId] do if not same(script.Parent["S" .. r[2]], r[3], r[4]) then return "STOPPED, package damaged: " .. r[1] end end
	local keep, new = Instance.new("Folder"), {}
	keep.Name = "Backup_u263_GlamrockRevive"
	for _, r in M[game.PlaceId] do
		local o = find(r[1])
		if o then
			local c = o:Clone() c:ClearAllChildren() c.Name = r[1]
			if c:IsA("BaseScript") then c.Enabled = false end
			c.Parent = keep
		else table.insert(new, r[1]) end
	end
	keep:SetAttribute("New", table.concat(new, ", "))
	keep.Parent = SS
	for _, r in M[game.PlaceId] do
		local o = find(r[1])
		if o then o.Source = script.Parent["S" .. r[2]].Source
		else
			local p, n = r[1]:match("^(.*)%.([^.]+)$")
			o = Instance.new(r[6]) o.Name = n o.Source = script.Parent["S" .. r[2]].Source o.Parent = find(p)
		end
	end
	local fine, what = I.check(true)
	return fine and ("in: " .. #M[game.PlaceId] .. " scripts, new: " .. keep:GetAttribute("New")) or "WRITTEN BUT WRONG: " .. what
end
return I

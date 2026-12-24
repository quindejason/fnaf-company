return {
{ at = "SS", name = "ReviveBank",
	{ [[B.VIP = { revive = 3, golden = 1 } :: { [string]: number }
local KINDS = { "revive", "golden" }]], [[B.VIP = { revive = 3, golden = 1, shutdown = 1 } :: { [string]: number }   -- u250: and one Shutdown Remote a day
-- u250: Shadow and Glamrock Freddy revives, Punch Boxes and Shutdown Remotes are kept here too (KnockoutItems)
local KINDS = { "revive", "golden", "shadow", "glamrock", "punchbox", "shutdown" }]] },
	{ "	if not B.VIP[kind] or n < 1 then return false end\n	for i = 1, 3 do", "	if not table.find(KINDS, kind) or n < 1 then return false end\n	for i = 1, 3 do" },
	{ "-- take one (VIP's first).", [[-- u250: several kinds at once, all or nothing (packs)
function B.grantAll(userId: number, items: { [string]: number }, receipt: string): boolean
	for i = 1, 3 do
		local ok = write(userId, function(rec)
			if table.find(rec.done, receipt) then return false end
			for kind, n in pairs(items) do if table.find(KINDS, kind) then rec.n[kind] = (rec.n[kind] or 0) + n end end
			table.insert(rec.done, receipt)
			while #rec.done > 60 do table.remove(rec.done, 1) end
			return true
		end)
		if ok then return true end
		task.wait(i)
	end
	return false
end
-- u250: what a pass gives one time only, whichever place its owner joins first
function B.once(userId: number, pack: string, items: { [string]: number }): boolean
	local ok, gave = write(userId, function(rec)
		rec.packs = type(rec.packs) == "table" and rec.packs or {}
		if rec.packs[pack] then return false end
		for kind, n in pairs(items) do rec.n[kind] = (rec.n[kind] or 0) + n end
		rec.packs[pack] = os.time()
		return true
	end)
	return ok and gave
end

-- take one (VIP's first).]] },
	{ "	if not B.VIP[kind] then return false, nil end\n	local fromVip", "	if not table.find(KINDS, kind) then return false, nil end\n	local fromVip" },
},
}

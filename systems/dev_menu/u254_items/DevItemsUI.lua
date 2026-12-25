-- DevItemsUI (ReplicatedStorage, client, every place). u254: the dev menu's buttons for the new Robux items. ServerStorage.DevItems does the work.
--   DevItemsUI({ mode = "night" | "story" | "endless" | "lobby", section = fn(title) -> grid, button = fn(grid, text, fn) -> button, call = fn(what) })
return function(o)
	local function row(title, list)
		local g = o.section(title)
		for _, x in list do o.button(g, x[1], function() o.call(x[2]) end) end
		return g
	end
	local remote, monster = { "Shutdown Remote", "give:shutdown" }, { "Monster Pack", "give:monster_pack" }
	local glam, shade = { "Glamrock revive", "give:glamrock" }, { "Shadow revive", "give:shadow" }
	if o.mode == "night" or o.mode == "story" then
		row("New items, free (same as buying)", { { "3 Punch Boxes", "give:punchbox3" }, remote, { "Knockout Kit", "give:ko_kit" }, monster, { "Friendly Freddy", "give:friendly" }, glam, shade })
	elseif o.mode == "lobby" then
		row("New items, free (saved for every mode)", { { "3 Punch Boxes", "give:punchbox3" }, remote, monster, glam, shade })
	else row("New items, free (same as buying)", { remote, monster, glam, shade }) end
	if o.mode == "story" or o.mode == "endless" then
		local old = { { "Second Shift", "give:revive" }, { "Golden revive", "give:golden" }, { "Team Revive (2)", "give:team2" }, { "Team Revive (3)", "give:team3" }, { "Team Revive (all)", "give:team" } }
		if o.mode == "story" then table.insert(old, { "Revive Pack", "give:revive_pack" }) table.insert(old, { "Fake Jumpscare", "give:prank" }) end
		row("Older Robux items, free", old)
	end
	local help = {}
	if o.mode ~= "lobby" then
		row("Be one right now (alive or alone is fine)", { { "Glamrock Freddy", "be:glamrock" }, { "Shadow Freddy", "be:shadow" }, { "Golden Freddy", "be:golden" }, { "Me again", "normal" } })
		help = { { "Recharge remote", "charge" }, { "Die (revive screen)", "die" } }
		if o.mode == "endless" then table.insert(help, { "Send a hunter", "hunter" }) end
	end
	local g = row("Test help", help)
	local armed = 0
	local b
	b = o.button(g, "Empty my new items", function()       -- to see the prices again. The first press only asks
		if os.clock() - armed < 4 then armed = 0; b.Text = "Empty my new items"; o.call("empty") return end
		armed = os.clock()
		b.Text = "SURE? Press again"
		task.delay(4, function() if b.Parent then b.Text = "Empty my new items" end end)
	end)
end

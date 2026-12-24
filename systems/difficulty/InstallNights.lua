-- u251 (24 Dec 2026): a smooth ramp over Nights 1 to 4. Run in Edit in each Night place. Originals: ServerStorage.Backup_u251_Difficulty.
local SS, SSS = game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local tapeScript = game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("TutorialTape")
local loop = SSS.GameLoop
if loop.Source:find("u251", 1, true) then return "already installed" end
local night = ({ [139034145196316] = 1, [123299741456715] = 2, [133237505331886] = 3, [111983232059145] = 4 })[game.PlaceId]
assert(night, "not a Night place")
local out, write, touched = {}, {}, {}
local function patch(s, edits)
	local src = s.Source
	for i, e in edits do
		local a, b = src:find(e[1], 1, true)
		assert(a, s.Name .. " edit " .. i .. " not found")
		assert(not src:find(e[1], b + 1, true), s.Name .. " edit " .. i .. " found twice")
		src = src:sub(1, a - 1) .. e[2] .. src:sub(b + 1)
	end
	local f, err = loadstring(src)
	assert(f, s.Name .. " does not compile: " .. tostring(err))
	table.insert(touched, s)
	table.insert(write, function() s.Source = src; table.insert(out, s.Name .. " ok") end)
end
local OLD = { "local QUOTA, ROUND_TIME, INTERMISSION = 160, 420, 8", "local QUOTA, ROUND_TIME, INTERMISSION = 500, 420, 8",
	"local QUOTA, ROUND_TIME, INTERMISSION = 220, 420, 8", "local QUOTA, ROUND_TIME, INTERMISSION = 220, 420, 8" }
local NEW = { "160, 420, 8", "340, 480, 8", "220, 420, 8", "200, 420, 8" }
local QOLD = { "local QUOTAS_BY_NIGHT = { 2, 4 }", "local QUOTAS_BY_NIGHT = { 3, 1 }", "local QUOTAS_BY_NIGHT = { 3, 4, 3 }", "local QUOTAS_BY_NIGHT = { 3, 4, 3, 3 }" }
local STEP = { "0.3", "0.3", "0.25", "0.2" }
local DIFF = [[-- u251 (Brady, 24 Dec 2026: "more smooth from easy on night 1 to decently hard on night 4"): NORMAL steps up night by night.
-- HARD and NIGHTMARE stay as they were. Order: speed, sense, lose.
local RAMP = ({
	[139034145196316] = { 0.76, 0.85, 0.8 },    -- Night 1 (a rookie night is easier still: M.ROOKIE)
	[123299741456715] = { 0.79, 0.9, 0.85 },    -- Night 2
	[133237505331886] = { 0.82, 0.95, 0.92 },   -- Night 3
	[111983232059145] = { 0.85, 1, 1 },         -- Night 4: what every night was before
} :: { [number]: { number } })[game.PlaceId]
if RAMP then M.SPEED.normal, M.SENSE.normal, M.LOSE.normal = RAMP[1], RAMP[2], RAMP[3] end
]]
local edits = {
	{ OLD[night], "-- u251: the ramp over the four Nights, for two players: $160, then $340 (Night 2's scrap is worth 1.4x), then $220 + $280 (Night 3 is small and quick to loot), then $200 + $240 + $280.\n"
		.. "local QUOTA, ROUND_TIME, INTERMISSION = " .. NEW[night] },
	{ QOLD[night], "local QUOTA_STEP = " .. STEP[night] .. "   -- u251: how much more every later quota asks\nlocal QUOTAS_BY_NIGHT = { 1, 1, 2, 3 }   -- u251 (Brady, 24 Dec 2026: smoother, from easy on Night 1 to decently hard on Night 4). Before:" },
	{ "local want = base * (0.6 + 0.2 * n)", "-- u251: alone 65% (was 80%: one pair of hands did most of the work of two). HARD and NIGHTMARE ask a quarter more.\n\tlocal want = base * (if n == 1 then 0.65 else 0.6 + 0.2 * n) * Difficulty.pick(1, 1.25)" },
	{ "crewQuota(BASE_QUOTA * (1 + 0.3 * (shift - 1)))", "crewQuota(BASE_QUOTA * (1 + QUOTA_STEP * (shift - 1)))" },
}
if night == 1 then
	table.insert(edits, { [[			announce("shift", string.format("QUOTA 1/%d", quotaTotal()), string.format("Bring $%d of scrap to the van. Meet every quota, then drive away.", QUOTA), 6)]],
		[[			announce("shift", quotaTotal() == 1 and "TONIGHT'S QUOTA" or string.format("QUOTA 1/%d", quotaTotal()),
				string.format(quotaTotal() == 1 and "Bring $%d of scrap to the van, then drive away." or "Bring $%d of scrap to the van. Meet every quota, then drive away.", QUOTA), 6)]] })
	table.insert(edits, { [[publish("ALL QUOTAS MET! Everyone alive into the van.")]], [[publish(quotaTotal() == 1 and "QUOTA MET! Everyone alive into the van." or "ALL QUOTAS MET! Everyone alive into the van.")]] })
	table.insert(edits, { [[string.format("All %d quotas met. Everyone alive must be in the van before dawn.", quotaTotal())]],
		[[(quotaTotal() == 1 and "Quota met. " or string.format("All %d quotas met. ", quotaTotal())) .. "Everyone alive must be in the van before dawn."]] })
	patch(tapeScript, {
		{ "for _, z in ipairs({ 293.8, 296.2 }) do", "for _, z in ipairs({ 295 }) do" },   -- one lamp: Night 1 has one quota now
		{ "for _, z in ipairs({ 294.3, 295.7 }) do", "for _, z in ipairs({ 295 }) do" },
		{ "if (k - 1) % 2 + 1 == i then", "if i == 1 then" },
		{ "for i = 1, 2 do task.delay(0.35 + 0.25 * i", "for i = 1, 1 do task.delay(0.35 + 0.25 * i" },
	})
elseif night == 2 then
	-- on NORMAL they join one after another instead of all four within 10 seconds. HARD and NIGHTMARE as before.
	patch(SSS.BonnieBrain, { { "then holdUntil = now + 3; break end", "then holdUntil = now + Difficulty.pick(12, 3); break end   -- u251" } })
	patch(SSS.BBBrain, { { "then awakeAt = now + WAKE_DELAY; nextVisit = awakeAt; break end", "then awakeAt = now + Difficulty.pick(45, WAKE_DELAY); nextVisit = awakeAt; break end   -- u251" } })
	patch(SSS.MangleBrain, { { "then wakeAt = now + WAKE_DELAY; break end", "then wakeAt = now + Difficulty.pick(75, WAKE_DELAY); break end   -- u251" } })
	patch(SSS.FoxyBrain, { { "wakeAt = now + WAKE_DELAY; wokeAt = wakeAt;", "wakeAt = now + Difficulty.pick(120, WAKE_DELAY); wokeAt = wakeAt;   --[[u251]]" } })
end
patch(loop, edits)
patch(game:GetService("ReplicatedStorage").Difficulty, { { "M.PAY = {", DIFF .. "M.PAY = {" } })
local bk = SS:FindFirstChild("Backup_u251_Difficulty") or Instance.new("Folder")
bk.Name = "Backup_u251_Difficulty"; bk.Parent = SS
for _, s in touched do
	if not bk:FindFirstChild(s.Name) then
		local c = s:Clone()
		if c:IsA("BaseScript") then c.Enabled = false end
		c.Parent = bk
	end
end
for _, f in write do f() end
return "Night " .. night .. ": " .. table.concat(out, ", ")

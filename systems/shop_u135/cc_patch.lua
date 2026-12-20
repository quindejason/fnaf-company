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

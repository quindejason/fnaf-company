--!nonstrict
-- u260 (29 Dec 2026, Brady: "it doesnt work for owner of the group either so fix the menu pls"). Lets the game's two
-- owners into the dev menu by their Roblox user id, next to the group rank check that was there before.
-- Same exact-text patch for ServerScriptService.DevTools in the Lobby and Nights 1 to 4. The text has to be there exactly
-- once, or nothing changes. Every command still goes through isDev on the server, so nobody else gets in.
local M = {}

M.OLD = [[	if RunService:IsStudio() then return true end
	if game.CreatorType == Enum.CreatorType.User then return plr.UserId == game.CreatorId end]]

M.NEW = [[	if RunService:IsStudio() then return true end
	-- u260: the two owners' own Roblox accounts. Not by group rank: the game asks for a rank in
	-- its own group, and that group has no public role of rank 254 or more, so nobody passed, not even its owner.
	if plr.UserId == 288766284 or plr.UserId == 89944401 then return true end
	if game.CreatorType == Enum.CreatorType.User then return plr.UserId == game.CreatorId end]]

-- returns the new source, or nil and the reason
function M.apply(source: string): (string?, string?)
	if string.find(source, "u260", 1, true) then return nil, "already has u260" end
	local a, b = string.find(source, M.OLD, 1, true)
	if not a then return nil, "the text to replace isn't there" end
	if string.find(source, M.OLD, b + 1, true) then return nil, "the text to replace is there more than once" end
	return string.sub(source, 1, a - 1) .. M.NEW .. string.sub(source, b + 1), nil
end

return M

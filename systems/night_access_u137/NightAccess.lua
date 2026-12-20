--!strict
-- NightAccess (shared). One rule, used by the server (QueueService) and the menus (LobbyHUD, NIGHTS.EXE).
-- u137 (20 Dec 2026, Hannah: "remove the master keycard gamepass permanently, since all nights are unlocked always now"
-- and "fix any reference to nights being locked"): EVERY released night (one with a place in PlaceConfig.NIGHT_PLACES)
-- is open to everyone, from the very first join, forever. There is no locked state, no play-in-order rule and no pass.
-- A night without a place yet is "soon" (shown as COMING SOON). A party rides along with its host (QueueService).
-- Inputs: the server-written player attributes NightsCleared (best night cleared, for the CLEARED stamp) and HardClears.
local Config = require(script.Parent:WaitForChild("PlaceConfig"))

local M = {}

-- Kept only so an older script that still reads it gets the right answer. Always true; never set it false.
M.ALL_OPEN = true

function M.released(night: number): boolean
	return Config.NIGHT_PLACES[night] ~= nil
end

function M.state(plr: Player, night: number): string   -- "cleared" | "open" | "soon"
	if not M.released(night) then return "soon" end
	local best = (plr:GetAttribute("NightsCleared") :: number?) or 0
	if night <= best then return "cleared" end
	return "open"
end

-- Every released night can be picked by anyone.
function M.canPick(_plr: Player, night: number): boolean
	return M.released(night)
end

-- NIGHTMARE (a difficulty, not a night) for a night is earned by clearing that night on HARD
-- (HardClears: bitmask, bit n-1 = night n). Unchanged by u137.
function M.canNightmare(plr: Player, night: number): boolean
	local hm = (plr:GetAttribute("HardClears") :: number?) or 0
	return M.released(night) and night >= 1 and bit32.btest(hm, bit32.lshift(1, night - 1))
end

return M

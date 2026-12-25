--!nonstrict
-- DevVisit (ServerStorage.DevVisit, ModuleScript, SAME SOURCE in ENDLESS and Story). u241, 23 Dec 2026, Brady: "add to the dev menu the
-- ability to join not just nights but peoples endless runs and story mode games". Two things:
--   DevVisit.list(kind, where, host)   this server lists itself in MemoryStore LiveRuns_v1 for the lobby's dev menu (F2 > NIGHTS), as the
--                                      Nights do in LiveNights_v1. where() = "B4" / "Chapter 1" / "in the van", host() = the host's user id
--   DevVisit.watching(plr)             true for a developer who came in with WATCH. Yields the first time (asks for the group rank).
-- The lobby's word is not enough: whoever says "watch" without being a developer is an ordinary player here. A watcher has the attribute
-- Watcher; each place decides what that means (nobody sees them, nothing counts them). Studio: workspace attribute DevWatch = a player's name.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local studio = RunService:IsStudio()
local M = {}

local function data(plr)
	local ok, jd = pcall(function() return plr:GetJoinData() end)
	return ok and type(jd) == "table" and jd.SourceGameId == game.GameId and type(jd.TeleportData) == "table" and jd.TeleportData or {}
end
local function isDev(plr): boolean
	if studio then return true end
	if game.CreatorType == Enum.CreatorType.User then return plr.UserId == game.CreatorId end
	for try = 1, 3 do
		local ok, rank = pcall(function() return plr:GetRankInGroup(game.CreatorId) end)
		if ok then return rank >= 254 end
		task.wait(try)
	end
	return false
end
function M.watching(plr): boolean
	if plr:GetAttribute("Watcher") then return true end
	local asked = data(plr).watch == true or studio and workspace:GetAttribute("DevWatch") == plr.Name
	if not asked or not isDev(plr) then return false end
	plr:SetAttribute("Watcher", true)
	return true
end

function M.list(kind: string, where: () -> string?, host: (() -> number?)?)
	local id = nil
	local function learn(plr)
		local v = data(plr).rsid
		if not id and type(v) == "string" and #v >= 8 and #v <= 64 then id = v end
	end
	Players.PlayerAdded:Connect(learn)
	for _, p in Players:GetPlayers() do learn(p) end
	local function value()
		local crew = {}
		for _, p in Players:GetPlayers() do if not p:GetAttribute("Watcher") then table.insert(crew, p.DisplayName) end end
		return #crew > 0 and { place = game.PlaceId, kind = kind, crew = crew, at = where(), host = host and host() or nil } or nil
	end
	M.value = value
	if studio then return end -- Studio is never listed
	local map = game:GetService("MemoryStoreService"):GetSortedMap("LiveRuns_v1")
	local listed = false
	local function drop() if listed and id then listed = false pcall(function() map:RemoveAsync(id) end) end end
	task.spawn(function()
		while true do
			task.wait(listed and 25 or 6)
			if not id and game.PrivateServerId ~= "" then id = game.PrivateServerId end
			local v = id and value()
			if v then listed = pcall(function() map:SetAsync(id, v, 90) end) or listed else drop() end
		end
	end)
	game:BindToClose(drop)
end
M.isDev = isDev       -- u254: EndlessDev and the Story dev menu ask here
return M

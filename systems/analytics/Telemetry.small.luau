--!nonstrict
-- Telemetry (ServerStorage.Telemetry, Story and Nights 3-4). u232, 22 Dec 2026. A small cut of the Lobby and Nights 1-2 module: the same event,
-- session and carry functions, without their lobby and night funnels. Tracking (child) is the same source as in every other place.
-- Server only. Roblox drops events sent from Studio, so in Studio every call is also printed as "[Telemetry] ...". Repo: systems/analytics/.
local Players = game:GetService("Players")
local AS = game:GetService("AnalyticsService")
local HttpService = game:GetService("HttpService")
local isStudio = game:GetService("RunService"):IsStudio()

local M = { PRINT = isStudio, placeLabel = "story" }
local K = Enum.AnalyticsCustomFieldKeys

function M.bucket(n: number): string return n <= 0 and "0" or n == 1 and "1" or n == 2 and "2" or "3+" end

function M.event(plr: Player, name: string, value: number?, a: string?, b: string?, c: string?)
	local v = value or 1
	if M.PRINT then print(string.format("[Telemetry] event %s = %s [%s|%s|%s] (%s)", name, tostring(v), tostring(a), tostring(b), tostring(c), plr.Name)) end
	local fields = { [K.CustomField01.Name] = a, [K.CustomField02.Name] = b, [K.CustomField03.Name] = c }
	local ok, err = pcall(function() AS:LogCustomEvent(plr, name, v, next(fields) and fields or nil) end)
	if not ok and not isStudio then warn("[Telemetry] " .. name .. " failed: " .. tostring(err)) end
end

-- The session that started in the lobby goes on here: teleport data tele[userId] (see the Lobby's Telemetry). It passes through the
-- client, so it is type-checked, and only analytics uses it.
local sess = {}
local function num(v, lo: number, hi: number): number?
	return type(v) == "number" and v == v and v >= lo and v <= hi and math.floor(v) or nil
end
local function str(v): string? return type(v) == "string" and #v > 0 and #v <= 40 and v or nil end
function M.session(plr: Player)
	local s = sess[plr]
	if s then return s end
	local ok, jd = pcall(function() return plr:GetJoinData() end)
	local td = ok and type(jd) == "table" and jd.SourceGameId == game.GameId and jd.TeleportData
	local map = type(td) == "table" and td.tele
	local c = type(map) == "table" and map[tostring(plr.UserId)]
	if type(c) ~= "table" then c = {} end
	local now = os.time()
	local t0 = num(c.t0, now - 6 * 3600, now)
	if not t0 then c = {} end
	s = { sid = str(c.sid) or HttpService:GenerateGUID(false), t0 = t0 or now, started = num(c.st, 0, 99) or 0, done = num(c.dn, 0, 99) or 0,
		np = c.np == true, nv = str(c.nv), ns = num(c.ns, 0, 65535) or 0, leaving = false }
	sess[plr] = s
	return s
end
-- for a teleport out of Story: tele = carryMap(players) in its teleport data, so the lobby knows them and nobody counts as having quit
function M.carryMap(players: { Player }): { [string]: any }
	local map = {}
	for _, p in players do
		local s = M.session(p)
		s.leaving = true
		map[tostring(p.UserId)] = { sid = s.sid, t0 = s.t0, st = s.started, dn = s.done, np = s.np, nv = s.nv, ns = s.ns }
	end
	return map
end
function M.setLeaving(plr: Player, leaving: boolean) M.session(plr).leaving = leaving end

local removingHooks = {}
function M.onRemoving(fn: (Player, boolean) -> ()) table.insert(removingHooks, fn) end
Players.PlayerRemoving:Connect(function(plr)
	local s = sess[plr]
	if not s then return end
	local at = M.where(plr)
	for _, fn in removingHooks do pcall(fn, plr, not s.leaving) end
	if not s.leaving then
		M.event(plr, "SessionEnded", math.clamp(os.time() - s.t0, 0, 86400), at, M.bucket(s.done), M.bucket(s.started))
	end
	sess[plr] = nil
end)

require(script:WaitForChild("Tracking"))(M)
return M

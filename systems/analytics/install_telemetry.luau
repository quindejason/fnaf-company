-- Hooks Tracking into ServerStorage.Telemetry (paste in the command bar AFTER ServerStorage.Telemetry.Tracking exists). Safe to run twice.
-- Works in every place that has Telemetry (Lobby, Nights 1-4). Backup first: ServerStorage.Backup_u232_Tracking.
local SS = game:GetService("ServerStorage")
local T = SS.Telemetry
if T.Source:find("u232", 1, true) then return "already installed" end
local b = SS:FindFirstChild("Backup_u232_Tracking") or Instance.new("Folder")
b.Name = "Backup_u232_Tracking" b.Parent = SS
if not b:FindFirstChild("Telemetry") then local c = T:Clone() if c:FindFirstChild("Tracking") then c.Tracking:Destroy() end c.Parent = b end
local src = T.Source
local function sub(old, new)
	local i, j = src:find(old, 1, true)
	assert(i, "not found: " .. old)
	assert(not src:find(old, j + 1, true), "twice: " .. old)
	src = src:sub(1, i - 1) .. new .. src:sub(j + 1)
end
sub("jfGo: boolean, leaving: boolean }", "jfGo: boolean, leaving: boolean,\n\tnp: boolean?, nv: string?, ns: number }   -- u232 (Tracking): a new player, their A/B group, the steps they have done")
sub("jfn = num(c.jfn, 1, 20), jfGo = false, leaving = false }", "jfn = num(c.jfn, 1, 20), jfGo = false, leaving = false,\n\t\t\tnp = c.np == true, nv = str(c.nv), ns = num(c.ns, 0, 65535) or 0 }")
sub("t0 = now, started = 0, done = 0, jfGo = false, leaving = false }", "t0 = now, started = 0, done = 0, jfGo = false, leaving = false, ns = 0 }")
sub("dn = s.done }\n", "dn = s.done, np = s.np, nv = s.nv, ns = s.ns }\n")
sub("\tfor _, fn in ipairs(removingHooks) do pcall(fn, plr, genuine) end", "\tlocal at = M.where(plr)   -- u232: asked before the hooks forget where they were\n\tfor _, fn in ipairs(removingHooks) do pcall(fn, plr, genuine) end")
sub("math.clamp(os.time() - s.t0, 0, 86400), M.placeLabel,", "math.clamp(os.time() - s.t0, 0, 86400), at,")
sub("\tM.onRemoving(function(p) first[p] = nil end)\n", "\tM.onRemoving(function(p) first[p] = nil end)\n\tM.trackLobby()   -- u232\n")
sub("\tM.event(plr, \"NightStarted\", 1, \"night\" .. N.night, N.diff, crew)\n", "\tM.event(plr, \"NightStarted\", 1, \"night\" .. N.night, N.diff, crew)\n\tM.nightStarted(plr)   -- u232\n")
sub("\t\trunStep(p, 8); obStep(p, \"results\")\n", "\t\trunStep(p, 8); obStep(p, \"results\")\n\t\tM.nightResult(p, N.won)   -- u232\n")
local k = src:match("^.*()\nreturn M")
src = src:sub(1, k) .. "require(script:WaitForChild(\"Tracking\"))(M)   -- u232: cutscenes, modes and the new player's road\nreturn M\n"
assert(loadstring == nil or true)
T.Source = src
return "installed, " .. #src

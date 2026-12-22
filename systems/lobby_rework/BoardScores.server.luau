--!strict
-- BoardScores (server, every night place). Writes the scores behind the lobby's new boards. Changes nothing else in the
-- night: it only listens to workspace.RoundState (GameLoop) and to the player attribute GFKills (GoldenFreddyService).
--   NightsSurvived_v1     +1 for everyone who is alive when the van gets away
--   FastestClear_N<n>     seconds from the start of the night to the van leaving, best kept. Pure runs only: nobody bought a
--                         revive, no dev command was used, and it was not a rookie night (that one has a single quota)
--   Feared_W<week>        +1 for each player caught as Golden Freddy; a new store every Monday 00:00 UTC
-- Never writes from Studio.
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local ServerStorage = game:GetService("ServerStorage")
local isStudio = game:GetService("RunService"):IsStudio()
local NIGHTS: { [number]: number } = { [139034145196316] = 1, [123299741456715] = 2, [133237505331886] = 3, [111983232059145] = 4 }
local NIGHT = NIGHTS[game.PlaceId]
if not NIGHT then return end

local function update(storeName: string, plr: Player, change: (number?) -> number?)
	if isStudio then print("[BoardScores] Studio, not saved:", storeName, plr.Name, change(nil)) return end
	task.spawn(function()
		local ok, err = pcall(function()
			DSS:GetOrderedDataStore(storeName):UpdateAsync(tostring(plr.UserId), function(old) return change(tonumber(old)) end)
		end)
		if not ok then warn("[BoardScores] " .. storeName .. ": " .. tostring(err)) end
	end)
end

local startedAt: number? = nil
local leftAt: number? = nil
local pure = true
local function survivors(): { Player }
	local out = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 and not plr:GetAttribute("Spectating") and not plr:GetAttribute("GoldenFreddy") and not plr:GetAttribute("DevInvisible") then table.insert(out, plr) end
	end
	return out
end
local function onState()
	local s = workspace:GetAttribute("RoundState")
	if s == "playing" then
		if not startedAt or leftAt then startedAt, leftAt, pure = os.clock(), nil, true end
	elseif s == "departing" then
		leftAt = os.clock()
	elseif s == "won" and startedAt then
		local secs = math.floor((leftAt or os.clock()) - startedAt)
		local alive = survivors()
		for _, plr in ipairs(Players:GetPlayers()) do if plr:GetAttribute("RevivedThisNight") then pure = false end end
		for _, plr in ipairs(alive) do
			update("NightsSurvived_v1", plr, function(old) return (old or 0) + 1 end)
			if pure and secs >= 60 and workspace:GetAttribute("RookieNight") ~= true then
				update("FastestClear_N" .. NIGHT, plr, function(old) if old and old <= secs then return nil end return secs end)
			end
		end
		startedAt, leftAt = nil, nil
	elseif s == "lost" then
		startedAt, leftAt = nil, nil
	end
end
workspace:GetAttributeChangedSignal("RoundState"):Connect(onState)
onState()
task.spawn(function()   -- a dev command (skip, win, extra time) means the time does not count
	local control = ServerStorage:WaitForChild("GameControl", 60)
	if control and control:IsA("BindableEvent") then control.Event:Connect(function(cmd) if cmd ~= "restart" then pure = false end end) end
end)

local function watch(plr: Player)
	local last = (plr:GetAttribute("GFKills") :: number?) or 0
	plr:GetAttributeChangedSignal("GFKills"):Connect(function()
		local now = (plr:GetAttribute("GFKills") :: number?) or 0
		local gained = now - last
		last = now
		if gained > 0 then update("Feared_W" .. math.floor((os.time() - 345600) / 604800), plr, function(old) return (old or 0) + gained end) end
	end)
end
Players.PlayerAdded:Connect(watch)
for _, plr in ipairs(Players:GetPlayers()) do watch(plr) end

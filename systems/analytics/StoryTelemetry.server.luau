--!nonstrict
-- StoryTelemetry (ServerScriptService, Story place). u232, 22 Dec 2026, asked by Brady. Watches the crew's state from outside and reports
-- it through ServerStorage.Telemetry: who opens Story, how far they get and where they stop. Changes no gameplay. Repo: systems/analytics/.
--   StoryPath            field 1 = the step reached: 01 Opened Story, 02 Intro started, 03 Intro watched / skipped, 04 Chapter 1 started,
--                        05 Chapter 1 cleared, 06 Chapter 2 started, 07 Chapter 2 cleared ... (chapter n: 2n+2 and 2n+3)
--   StoryChapterStarted  field 1 = chapter1.., field 2 = first / replay
--   StoryChapterEnded    value = seconds there, field 1 = chapter1.., field 2 = cleared / drove_off / quit / host_left / replay, field 3 = deaths
-- The dev menu's test save is never counted.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local server = ServerStorage:WaitForChild("StoryServer")
local Tel = require(ServerStorage:WaitForChild("Telemetry"))
local StoryService = require(server.StoryService)
local SaveService = require(server.SaveService)
local SlotService = require(server.SlotService)
local Config = require(ReplicatedStorage.Story.Config)

Tel.placeLabel = "story"
local chapterAt = {} -- location id -> { id, chapter }
for _, d in Config.Districts do if d.location then chapterAt[d.location] = { id = d.id, n = d.chapter } end end

local opened = {} -- [player] = "real" or "test" once their crew's save is there
local here = nil -- the chapter the crew is at: { id, n, data, done (before this trip), left }
local runs = {} -- [player] = { t, deaths }

local function cleared(): boolean return here ~= nil and not here.done and here.data ~= nil and here.data.flags["done_" .. here.id] == true end
local function begin(plr)
	if not here or here.left or runs[plr] or opened[plr] ~= "real" then return end
	runs[plr] = { t = os.clock(), deaths = 0 }
	Tel.event(plr, "StoryChapterStarted", 1, "chapter" .. here.n, here.done and "replay" or "first")
	if not here.done then Tel.path(plr, "StoryPath", string.format("%02d Chapter %d started", here.n * 2 + 2, here.n)) end
end
local function finish(plr, how)
	local r = runs[plr]
	runs[plr] = nil
	if not r or not here then return end
	if cleared() then
		how = "cleared"
		Tel.path(plr, "StoryPath", string.format("%02d Chapter %d cleared", here.n * 2 + 3, here.n))
		if here.n == 1 then Tel.newStep(plr, 9, "Story chapter 1 cleared") end
	elseif here.done and how == "drove_off" then how = "replay" end
	Tel.event(plr, "StoryChapterEnded", math.clamp(math.floor(os.clock() - r.t), 0, 86400), "chapter" .. here.n, how, Tel.bucket(r.deaths))
end

StoryService.StateChanged.Event:Connect(function(state, location)
	if state == "LOCATION" then
		local c, data = chapterAt[location or ""], SaveService.data()
		if not c or not data then return end
		here = { id = c.id, n = c.n, data = data, done = data.flags["done_" .. c.id] == true, left = false }
		for _, p in Players:GetPlayers() do begin(p) end
	elseif here and state == "TRAVEL" then here.left = true -- the van drives off
	elseif here then
		local how = here.left and "drove_off" or "host_left"
		for _, p in Players:GetPlayers() do finish(p, how) end
		here = nil
	end
end)

Tel.whereNow = function(plr)
	if not opened[plr] then return "story_loading" end
	if here and not here.left then return "story_chapter" .. here.n end
	return StoryService.state == "TRAVEL" and "story_drive" or "story_van"
end
Tel.onCutscene = function(plr, id, how)
	if id ~= "story_intro" or opened[plr] ~= "real" then return end
	if how == "started" then Tel.path(plr, "StoryPath", "02 Intro started")
	elseif how == "finished" or how == "skipped" then Tel.path(plr, "StoryPath", how == "skipped" and "03 Intro skipped" or "03 Intro watched") end
end
Tel.onRemoving(function(plr)
	finish(plr, "quit")
	opened[plr] = nil
end)

local function onPlayer(plr)
	Tel.session(plr)
	local function onCharacter(char)
		local hum = char:WaitForChild("Humanoid", 10)
		if hum and not char:GetAttribute("GFCharacter") then
			hum.Died:Connect(function() if runs[plr] then runs[plr].deaths += 1 end end)
		end
	end
	plr.CharacterAdded:Connect(onCharacter)
	if plr.Character then task.spawn(onCharacter, plr.Character) end
	while plr.Parent and not (SaveService.data() and plr.Character) do task.wait(0.1) end
	if not plr.Parent then return end
	local test = SaveService.slot() == SlotService.TEST or SaveService.data().flags.devTouched == true
	opened[plr] = test and "test" or "real"
	if test then return end
	Tel.modeStart(plr, "story")
	Tel.path(plr, "StoryPath", "01 Opened Story")
	Tel.newStep(plr, 8, "Story started")
	begin(plr)
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do task.spawn(onPlayer, p) end

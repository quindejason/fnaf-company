--!nonstrict
-- StoryTelemetry (ServerScriptService, Story place). u232, 22 Dec 2026, asked by Brady. Watches the crew's state from outside and reports
-- it through ServerStorage.Telemetry: who opens Story, how far they get and where they stop. Changes no gameplay. Repo: systems/analytics/.
--   StoryPath            field 1 = the step reached: 01 Opened Story, 02 Intro started, 03 Intro watched / skipped, 04 Chapter 1 started,
--                        05 Chapter 1 cleared, 06 Chapter 2 started, 07 Chapter 2 cleared ... (chapter n: 2n+2 and 2n+3)
--   StoryChapterStarted  field 1 = chapter1.., field 2 = first / replay
--   StoryChapterEnded    value = seconds there, field 1 = chapter1.., field 2 = cleared / drove_off / quit / host_left / replay, field 3 = deaths
--   Funnel StoryRun      (u241) 1 Arrived, 2 In the van, 3 Chapter started, 4 Found a clue, 5 Cleared a chapter, 6 Started another chapter
--   ChapterRestarted     (u241) seconds since the chapter started, field 1 = chapter1.., field 2 = deaths so far
--   KilledBy             (u241) field 1 = chapter1.., field 2 = the animatronic that stood closest
-- The dev menu's test save and developers who only watch are never counted.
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
local trip = {} -- [player] = { id, chapters, clue, cleared }: one visit to Story, for the funnel
local function step(plr, n, name)
	if trip[plr] then Tel.funnel(plr, "StoryRun", trip[plr].id, n, name) end
end

local function cleared(): boolean return here ~= nil and not here.done and here.data ~= nil and here.data.flags["done_" .. here.id] == true end
local function begin(plr)
	if not here or here.left or runs[plr] or opened[plr] ~= "real" then return end
	runs[plr] = { t = os.clock(), deaths = 0 }
	local v = trip[plr]
	if v then
		v.chapters += 1
		if v.chapters == 1 then step(plr, 3, "Chapter started") elseif v.cleared then step(plr, 6, "Started another chapter") end
	end
	Tel.event(plr, "StoryChapterStarted", 1, "chapter" .. here.n, here.done and "replay" or "first")
	if not here.done then Tel.path(plr, "StoryPath", string.format("%02d Chapter %d started", here.n * 2 + 2, here.n)) end
end
local function finish(plr, how)
	local r = runs[plr]
	runs[plr] = nil
	if not r or not here then return end
	if cleared() then
		how = "cleared"
		if trip[plr] then trip[plr].cleared = true end
		step(plr, 5, "Cleared a chapter")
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

-- the whole crew went down and the chapter starts over (u242: the state stays LOCATION, only the map is new)
workspace.ChildAdded:Connect(function(m)
	if m.Name ~= "Location" or not here or here.left or StoryService.state ~= "LOCATION" then return end
	for p, r in runs do Tel.event(p, "ChapterRestarted", math.clamp(math.floor(os.clock() - r.t), 0, 86400), "chapter" .. here.n, Tel.bucket(r.deaths)) end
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
Tel.resultNow = function(plr) return trip[plr] and trip[plr].cleared and "cleared" or "unfinished" end
Tel.onRemoving(function(plr)
	finish(plr, "quit")
	opened[plr], trip[plr] = nil, nil
end)

-- the first clue of a visit, for everybody who is there with them
task.spawn(function()
	while true do
		task.wait(2)
		local t = StoryService.tonight
		if here and not here.left and t and #t.list > 0 then
			for p in runs do if trip[p] and not trip[p].clue then trip[p].clue = true step(p, 4, "Found a clue") end end
		end
	end
end)
local function closest(pos: Vector3): string
	local best, bd = "unknown", 30
	for _, m in workspace:FindFirstChild("Location") and workspace.Location:GetChildren() or {} do
		local x, z = m:GetAttribute("RootX"), m:GetAttribute("RootZ")
		local d = m:IsA("Model") and x and z and (Vector3.new(x, 0, z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
		if d and d < bd then best, bd = m.Name, d end
	end
	return best
end

local function onPlayer(plr)
	if require(ServerStorage:WaitForChild("DevVisit")).watching(plr) then return end
	Tel.session(plr)
	trip[plr] = { id = game:GetService("HttpService"):GenerateGUID(false), chapters = 0 }
	step(plr, 1, "Arrived")
	local function onCharacter(char)
		local hum = char:WaitForChild("Humanoid", 10)
		if hum and not char:GetAttribute("GFCharacter") then
			hum.Died:Connect(function()
				if not runs[plr] or not here then return end
				runs[plr].deaths += 1
				local root = char:FindFirstChild("HumanoidRootPart")
				Tel.event(plr, "KilledBy", 1, "chapter" .. here.n, root and closest(root.Position):lower() or "unknown")
			end)
		end
	end
	plr.CharacterAdded:Connect(onCharacter)
	if plr.Character then task.spawn(onCharacter, plr.Character) end
	while plr.Parent and not (SaveService.data() and plr.Character) do task.wait(0.1) end
	if not plr.Parent then return end
	local test = SaveService.slot() == SlotService.TEST or SaveService.data().flags.devTouched == true
	opened[plr] = test and "test" or "real"
	if test then trip[plr] = nil return end
	step(plr, 2, "In the van")
	Tel.modeStart(plr, "story")
	Tel.path(plr, "StoryPath", "01 Opened Story")
	Tel.newStep(plr, 8, "Story started")
	begin(plr)
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do task.spawn(onPlayer, p) end

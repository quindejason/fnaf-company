-- EndlessDevPanel (client, ENDLESS). u254: F2, or DEV in the top bar on a phone. Only for players the server marked IsDev (EndlessDev).
-- Same window as the lobby's and Story's: ReplicatedStorage.DevUI (the same module in all three places).
local RS = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer
local t0 = os.clock()
while not player:GetAttribute("IsDev") do if os.clock() - t0 > 60 then return end task.wait(0.25) end
local DevUI = require(RS:WaitForChild("DevUI"))
local rf = RS:WaitForChild("EndlessDevCommand", 60)
if not rf then return end
local ui = DevUI.new("ENDLESS", { "ITEMS", "ME" })
local function call(what)
	local ok, good, msg = pcall(function() return rf:InvokeServer(what) end)
	if ok then ui.say(msg, not good) else ui.say("the server didn't answer", true) end
end
require(RS:WaitForChild("DevItemsUI"))({ mode = "endless", section = function(t) return ui.section("ITEMS", t) end, button = ui.button, call = call })
DevUI.view(ui, "ME")
local me = ui.section("ME", "Passes", 1)
local b, st = ui.button(me, "All passes", function() call("passes") end)
local function paint() ui.on(b, st, player:GetAttribute("DevPassesOff") ~= true) end
player:GetAttributeChangedSignal("DevPassesOff"):Connect(paint)
paint()

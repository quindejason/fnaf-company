-- u236 (23 Dec 2026): a player who leaves a Night while carrying scrap drops it where they stood.
-- Run once per Night in Edit (command bar or execute_luau). Backs up GameLoop, changes nothing if a text is not found exactly once.
local s=game.ServerScriptService.GameLoop local bf=game.ServerStorage:FindFirstChild("Backup_u236_DropOnLeave") or Instance.new("Folder") bf.Name="Backup_u236_DropOnLeave" bf.Parent=game.ServerStorage if not bf:FindFirstChild("GameLoop") then local c=s:Clone() c.Enabled=false c.Parent=bf end
local src=s.Source:gsub("\r\n","\n") assert(not src:find("u236",1,true),"already in")
local function rep(a,b) local i,j=src:find(a,1,true) assert(i,"missing "..a) assert(not src:find(a,j+1,true),"twice "..a) src=src:sub(1,i-1)..b..src:sub(j+1) end
rep("local function dropHeld(plr: Player)\n","local function dropHeld(plr: Player, left: CFrame?)   -- u236: left = where somebody who left the game last stood\n")
rep("	if not (hrp and hum and hum.Health > 0) then return end\n	local names = string.split((plr:GetAttribute(\"CarryItems\")","	if not left and not (hrp and hum and hum.Health > 0) then return end\n	local here: CFrame = left or (hrp :: BasePart).CFrame\n	local names = string.split((plr:GetAttribute(\"CarryItems\")")
rep("	dropParams.FilterDescendantsInstances = { char, folder }\n	local fwd = hrp.CFrame.LookVector","	dropParams.FilterDescendantsInstances = if char then { char, folder } else { folder }\n	local fwd = here.LookVector")
rep("	local from = hrp.Position + Vector3.new(0, 1, 0)\n	local reach = 2.8","	local from = here.Position + Vector3.new(0, 1, 0)\n	local reach = 2.8")
rep("	local y = if down then down.Position.Y else hrp.Position.Y - 3\n	local srcM = MODELS:FindFirstChild(it.model)","	local y = if down then down.Position.Y else here.Position.Y - 3\n	local srcM = MODELS:FindFirstChild(it.model)")
rep("Players.PlayerRemoving:Connect(function(plr) lastHand[plr] = nil end)",[[
-- u236 (23 Dec 2026): somebody who leaves with their hands full leaves the scrap where they stood, so the crew can still make quota.
-- The character is already gone when PlayerRemoving runs, so remember where everybody with scrap stands
local lastStood: { [Player]: CFrame } = {}
task.spawn(function()
	while true do
		task.wait(0.5)
		for _, plr in ipairs(Players:GetPlayers()) do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			lastStood[plr] = if root and hum and hum.Health > 0 and ((plr:GetAttribute("CarryCount") :: number?) or 0) > 0 then root.CFrame else nil :: any
		end
	end
end)
Players.PlayerRemoving:Connect(function(plr)
	local at = lastStood[plr]
	lastStood[plr] = nil
	if at then pcall(function()
		for _ = 1, 12 do
			local n = (plr:GetAttribute("CarryCount") :: number?) or 0
			if n <= 0 or plr:GetAttribute("CarryingBody") then break end
			plr:SetAttribute("HeldSlot", n)
			dropHeld(plr, at * CFrame.Angles(0, n * 1.3, 0))   -- each piece to another side
			if ((plr:GetAttribute("CarryCount") :: number?) or 0) >= n then break end
		end
	end) end
	lastHand[plr] = nil
end)]])
assert(loadstring(src)) game:GetService("ScriptEditorService"):UpdateSourceAsync(s,function() return src end)
return "ok"

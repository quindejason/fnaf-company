--!strict
-- InfiniteTaserService (server, Nights 1-3). u95 (10 Dec 2026, Stark's Claude): the Infinite Taser game pass (99 R$,
-- Monetization.Passes.inf_taser, id 2116507116). Owners never run out: their Tool_taser count is kept at 1 or more, so the
-- normal taser (T to draw, click to fire) always works. The shot itself, its 7 s cooldown and the stun are in CombatService's
-- taser handler (marked u95); the cooldown is kept per UserId there, so respawning, re-equipping or switching items can't skip it.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local M = require(RS:WaitForChild("Monetization"))

local function topUp(p: Player)
	if M.owns(p, "inf_taser") and ((p:GetAttribute("Tool_taser") :: number?) or 0) < 1 then
		p:SetAttribute("Tool_taser", 1)
	end
end
local function added(p: Player)
	p:GetAttributeChangedSignal("Tool_taser"):Connect(function() topUp(p) end)
	p:GetAttributeChangedSignal("Pass_inf_taser"):Connect(function() topUp(p) end)
	p.CharacterAdded:Connect(function() task.defer(topUp, p) end)
	topUp(p)
end
Players.PlayerAdded:Connect(added)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(added, p) end

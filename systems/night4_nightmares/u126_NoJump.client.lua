--!strict
-- NoJump (client). u126 (19 Dec 2026, Hannah: "speaking of jumping remove jumping completely its a horror game").
-- Lives at StarterPlayer.StarterPlayerScripts.NoJump in the Night 4 place (111983232059145, saved v181). Copied from Studio.
-- Nobody jumps in Night 4: StarterPlayer.CharacterJumpHeight / CharacterJumpPower are 0 (so every spawn starts with no
-- jump), and this script keeps it that way on every character you get (respawn, Golden Freddy, anything that swaps your
-- rig): the Jumping state is switched off (the client owns its character, so this is what actually stops Space, gamepad A
-- and the touch button) and JumpHeight/JumpPower are put back to 0 if anything raises them.
-- Phones: Roblox's own touch jump button (PlayerModule TouchJump) hides itself when the humanoid can't jump, so it is gone;
-- the SPRINT button now sits in its old spot (ReplicatedStorage.TouchLayout).
-- Falling and dropping still work (Freefall/Landing states are untouched), so stairs and ledges are unaffected.
local Players = game:GetService("Players")
local me = Players.LocalPlayer

local function lock(hum: Humanoid)
	local function zero()
		if hum.JumpHeight ~= 0 then hum.JumpHeight = 0 end
		if hum.JumpPower ~= 0 then hum.JumpPower = 0 end
	end
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	zero()
	hum:GetPropertyChangedSignal("JumpHeight"):Connect(zero)
	hum:GetPropertyChangedSignal("JumpPower"):Connect(zero)
	-- belt and braces: a jump request that still gets through is cancelled the same frame
	hum:GetPropertyChangedSignal("Jump"):Connect(function() if hum.Jump then hum.Jump = false end end)
end

local function onCharacter(ch: Model)
	local hum = ch:FindFirstChildOfClass("Humanoid") or ch:WaitForChild("Humanoid", 10)
	if hum and hum:IsA("Humanoid") then lock(hum) end
	ch.ChildAdded:Connect(function(c) if c:IsA("Humanoid") then lock(c) end end)
end
me.CharacterAdded:Connect(onCharacter)
if me.Character then task.spawn(onCharacter, me.Character) end

-- GearClient (client, every place). u230: auras are particles, so films that hide the real characters (CineCam, HideHeld) would
-- leave them floating: switch them off for this player until the film ends. The plushies hide with the character's other parts.
local Players = game:GetService("Players")
local me = Players.LocalPlayer
local function film() return me:GetAttribute("CineCam") or me:GetAttribute("HideHeld") end
local function apply(p)
	local a = p.Character and p.Character:FindFirstChild("GearAura")
	if not a then return end
	local on = not film()
	for _, e in a:GetChildren() do if e:IsA("ParticleEmitter") then e.Enabled = on if not on then e:Clear() end end end
end
local function all() for _, p in Players:GetPlayers() do apply(p) end end
me:GetAttributeChangedSignal("CineCam"):Connect(all)
me:GetAttributeChangedSignal("HideHeld"):Connect(all)
local function watch(p) p:GetAttributeChangedSignal("Aura"):Connect(function() task.delay(0.3, apply, p) end) end
Players.PlayerAdded:Connect(watch)
for _, p in Players:GetPlayers() do watch(p) end

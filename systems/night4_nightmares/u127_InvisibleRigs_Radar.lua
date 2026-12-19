-- u127 (19 Dec 2026, Hannah's Claude): the code changed in the Night 4 place (111983232059145, saved v183+).
-- Only the changed parts are here; the full scripts live in the place. See README.md "u127".

------------------------------------------------------------------------------------------------------------------------
-- 0) Not code: a property on three models in the Night 4 place
--    workspace.Freddy (Nightmare Fredbear), workspace.Springtrap (Nightmare Chica), workspace.Foxy (Nightmare Foxy):
--    ModelStreamingMode  Default -> Persistent
------------------------------------------------------------------------------------------------------------------------

------------------------------------------------------------------------------------------------------------------------
-- 1) StarterPlayer.StarterPlayerScripts.FreddyView, inside addN4() (replaces `animators[#animators + 1] = newAnimator(m, opts)`)
------------------------------------------------------------------------------------------------------------------------
		local step = newAnimator(m, opts)
		local pel = m:FindFirstChild("Pelvis")
		local rebuilding = false
		animators[#animators + 1] = function(dt)
			if rebuilding then return end
			local now = m:FindFirstChild("Pelvis")
			if now ~= pel then
				-- a body part was replaced (streamed back in, rebuilt): build a new animator on the real parts
				rebuilding = true
				task.spawn(function()
					step = newAnimator(m, opts)
					pel = m:FindFirstChild("Pelvis")
					rebuilding = false
				end)
				return
			end
			step(dt)
		end

------------------------------------------------------------------------------------------------------------------------
-- 2) FreddyView, newAnimator's hideInactive block (Foxy only), right after the LocalTransparencyModifier loop
------------------------------------------------------------------------------------------------------------------------
				if not act then
					-- park the never-posed (T-pose) body far under the map on this screen; Highlights ignore
					-- LocalTransparencyModifier, so hiding alone was not enough
					local off = Vector3.new(0, -2000, 0) - pelvis.Position
					for _, d in ipairs(model:GetDescendants()) do
						if d:IsA("BasePart") then d.CFrame += off end
					end
				end

------------------------------------------------------------------------------------------------------------------------
-- 3) StarterPlayer.StarterPlayerScripts.MotionRadarClient, animatronics(): the filter line
------------------------------------------------------------------------------------------------------------------------
		if m:IsA("Model") and type(m:GetAttribute("RootX")) == "number" and m:GetAttribute("Active") ~= false
			and not Players:GetPlayerFromCharacter(m) then table.insert(out, m) end

------------------------------------------------------------------------------------------------------------------------
-- 4) ServerScriptService.TaserTurretService, animatronics(): same filter (full file: systems/taser_items/TaserTurretService.server.luau)
------------------------------------------------------------------------------------------------------------------------

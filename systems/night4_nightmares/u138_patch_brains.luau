-- u138 patch for FreddyBrain (Fredbear) and SpringtrapBrain (Chica). Plain-text replacements, each must match exactly once.
local SSS = game:GetService('ServerScriptService')
local report = {}
local function patch(scr, walk, isChica)
	local s = scr.Source
	local function rep(old, new, label)
		local a, b = string.find(s, old, 1, true)
		assert(a, scr.Name .. ': not found: ' .. label)
		assert(not string.find(s, old, b + 1, true), scr.Name .. ': not unique: ' .. label)
		s = string.sub(s, 1, a - 1) .. new .. string.sub(s, b + 1)
	end
	local function repRange(startTxt, endTxt, new, label)
		local a = string.find(s, startTxt, 1, true); assert(a, label .. ' start')
		assert(not string.find(s, startTxt, a + 1, true), label .. ' start not unique')
		local _, b = string.find(s, endTxt, a, true); assert(b, label .. ' end')
		s = string.sub(s, 1, a - 1) .. new .. string.sub(s, b + 1)
	end
	-- 1. helpers on HF (no new top-level locals: the script is at Luau's 200-local limit)
	rep("-- turn toward a point at most rate rad/s\n",
		"-- u138 (Hannah 20 Dec 2026): wander goals, speeds as multiples of the wander speed, head/eyes (ServerScriptService.N4Wander)\n"
		.. "HF.W = require(game:GetService('ServerScriptService'):WaitForChild('N4Wander')).new(model, FLOOR, " .. walk .. ")\n"
		.. "HF.sawAt, HF.seenAny, HF.lookT, HF.seeCheckT = -math.huge, nil, 0, 0\n"
		.. "-- gait factor for a ground speed in studs/s (Difficulty.speed() is applied where mv is damped, as before)\n"
		.. "function HF.spd(want: number): number local d = Difficulty.speed(); return HF.W:mvFor(want * d, function(m) return Gait.speedFor(SPEED_LEG, m) end) / d end\n"
		.. "-- turn toward a point at most rate rad/s\n", 'HF helpers')
	-- 2. the hearing tell: shorter stop before going to the sound
	rep("HF.alertUntil, HF.alertAt = now + 0.75, p", "HF.alertUntil, HF.alertAt = now + (workspace:GetAttribute('N4HearStopTime') or 0.45), p   -- u138: was 0.75", 'alert')
	-- 3. sight cone from the eyes (heading + HeadYaw)
	if isChica then
		rep([[	if dist > SEE_DIST * Difficulty.sense() then return false end
	if dist > CLOSE_SENSE then
		local f = flat(to)
		if f.Magnitude > 0.01 then
			local face = Vector3.new(-math.sin(heading), 0, -math.cos(heading))
			if math.acos(math.clamp(face:Dot(f.Unit), -1, 1)) > SEE_HALF_FOV then return false end
		end
	end]], [[	-- u138 (Hannah 20 Dec 2026: "chica since shes not blind, she should lowk see the player more often ... harder to sneak
	-- behind her"): longer sight (N4ChicaSeeDist 70, was 48), a wide cone from where her EYES face (heading + HeadYaw):
	-- full range within N4ChicaSeeCoreDeg (60) of it, out to N4ChicaSeeHalfDeg (90) for anyone within N4ChicaSeePeriph (40)
	-- studs, and all round within N4ChicaSeeBehind (12, was 7). Line of sight is still required (below).
	local W = workspace
	if dist > (W:GetAttribute('N4ChicaSeeDist') or 70) * Difficulty.sense() then return false end
	if dist > (W:GetAttribute('N4ChicaSeeBehind') or 12) then
		local f = flat(to)
		if f.Magnitude > 0.01 then
			local a = heading + (model:GetAttribute('HeadYaw') or 0)
			local ang = math.acos(math.clamp(Vector3.new(-math.sin(a), 0, -math.cos(a)):Dot(f.Unit), -1, 1))
			if ang > math.rad(W:GetAttribute('N4ChicaSeeHalfDeg') or 90) then return false end
			if ang > math.rad(W:GetAttribute('N4ChicaSeeCoreDeg') or 60) and dist > (W:GetAttribute('N4ChicaSeePeriph') or 40) then return false end
		end
	end]], 'chica canSee')
		rep("if NOTICE > 0 and best and state ~= 'chase' and bestD >= 9 then\n\t\tnoticeT[best] = (noticeT[best] or 0) + dt\n\t\tif noticeT[best] < NOTICE then",
			"if NOTICE > 0 and best and state ~= 'chase' and bestD >= 9 then\n\t\tnoticeT[best] = (noticeT[best] or 0) + dt\n\t\tif noticeT[best] < (workspace:GetAttribute('N4ChicaNotice') or 0.15) then   -- u138: was NOTICE 0.3", 'chica notice')
	else
		rep("local face = Vector3.new(-math.sin(heading), 0, -math.cos(heading))\n\t\tif face:Dot(f.Unit) < math.cos(math.rad(workspace:GetAttribute('N4FredSeeHalfDeg') or 35)) then return false end",
			"local hh = heading + (model:GetAttribute('HeadYaw') or 0)   -- u138: the cone points where his EYES face (body heading + head turn)\n\t\tlocal face = Vector3.new(-math.sin(hh), 0, -math.cos(hh))\n\t\tif face:Dot(f.Unit) < math.cos(math.rad(workspace:GetAttribute('N4FredSeeHalfDeg') or 35)) then return false end", 'fred canSee')
	end
	-- 4. remember when it really SAW its target (chase pace)
	rep("\t-- u109 (11 Dec 2026, quindejason: \"if you hide in the van",
		"\t-- u138: when it last really SAW its target: chase at 1.75 x WanderSpeed for 2 s after that, 1.5 x while only tracking by ear\n"
		.. "\tif best and (state ~= 'chase' or best == target) then HF.sawAt = now end\n"
		.. "\t-- u109 (11 Dec 2026, quindejason: \"if you hide in the van", 'sawAt')
	-- 5. patrol = steady walk to far, varied wander points
	repRange("\telseif state == 'patrol' then\n\t\ttmv, tfz = Gait.targets(tpatrol)", "aim = steerTarget(goal, 4)\n",
		"\telseif state == 'patrol' then\n"
		.. "\t\t-- u138 (Hannah 20 Dec 2026: \"wander further and faster, cover more ground ... so the player doesnt know where they will be\"):\n"
		.. "\t\t-- no more stop-go stalk cycle (Gait.targets walked only ~45% of the time at ~2.9 studs/s). A steady walk at\n"
		.. "\t\t-- WanderSpeed to far, varied, path-checked points on its own floor (N4Wander), a short look round on some arrivals.\n"
		.. "\t\tlocal goal = homing and HF.goal or HF.W:wander(Vector3.new(px, FLOOR + py, pz), HF.mine(), now, (lastHeardAt and now - lastHeardT < 25) and lastHeardAt or nil)\n"
		.. "\t\thuntAt = goal\n"
		.. "\t\tif goal then tmv = HF.spd(HF.W:walk()); aim = steerTarget(goal, 4) else tmv, tfz = 0, 0.5 end\n", 'patrol')
	-- 6. speeds
	rep("tmv = INVESTIGATE * math.clamp(0.75 + investigateN * 0.75, 1, 1.5)", "tmv = HF.spd(HF.W:investSpeed())   -- u138: 1.5 x WanderSpeed (N4InvestMult)", 'investigate speed')
	rep("if d < 5 then tmv, tfz = 0, 1 else tmv = INVESTIGATE; aim = steerTarget(lure.Position, 1) end",
		"if d < 5 then tmv, tfz = 0, 1 else tmv = HF.spd(HF.W:investSpeed()); aim = steerTarget(lure.Position, 1) end   -- u138", 'lure speed')
	rep("\t\ttmv = INVESTIGATE\n\t\tlocal goal = VanZone.DOOR_INSIDE", "\t\ttmv = HF.spd(HF.W:walk())   -- u138\n\t\tlocal goal = VanZone.DOOR_INSIDE", 'return speed')
	rep(isChica and "tmv = chaseMv()   -- u116: steady 0.4x Foxy, no sprint bursts" or "\t\ttmv = chaseMv()\n",
		isChica and "tmv = HF.spd(HF.W:chaseSpeed(now - HF.sawAt < 2))   -- u138: 1.75 x WanderSpeed after seeing them, 1.5 x tracking by ear (was 0.4x Foxy)"
			or "\t\ttmv = HF.spd(HF.W:chaseSpeed(now - HF.sawAt < 2))   -- u138: 1.75 x WanderSpeed after seeing them, 1.5 x tracking by ear\n", 'chase speed')
	rep("if (state == 'patrol' or state == 'investigate') and not observed then speed *= UNSEEN_BOOST end",
		"if (state == 'patrol' or state == 'investigate') and not observed then speed *= HF.W.get('N4UnseenBoost') end   -- u138: 1 (was UNSEEN_BOOST ~2.1: fast unseen, crawling when watched)", 'unseen')
	rep("local rate = state == 'chase' and TURN_CHASE or TURN_PATROL", "local rate = state == 'chase' and TURN_CHASE or HF.W.get('N4TurnPatrol')   -- u138: was 1.8", 'turn')
	-- 7. upstairs counts as "on the floor" for wall push and the last-clear-spot breadcrumb (was ground floor only)
	rep("if speed > 0.3 and py < 0.5 then", "if speed > 0.3 and (py < 0.5 or (py > 25.3 and py < 26.9)) then   -- u138: upstairs too", 'wallpush')
	rep("if not inFurniture(px, pz) and py < 0.5 then lastFree = here end", "if not inFurniture(px, pz) and (py < 0.5 or (py > 25.3 and py < 26.9)) then lastFree = here end   -- u138: upstairs too (Chica was sent back to her start spot)", 'lastFree')
	-- 8. head and eyes, every frame, before the detour/move code
	rep("\t-- stepping out of a dead end: walk into the most open direction",
		[[	-- u138 head and eyes (Hannah 20 Dec 2026: "their head should only follow you if they actually know ur there"):
	-- it looks at a player only while it really SEES them (LookUid = that player), otherwise at where it THINKS someone is
	-- (last seen spot in a chase, the sound it is checking, a sound heard in the last N4HeadHearHold s), otherwise an idle scan.
	-- The sight cone follows the head (canSee uses HeadYaw).
	do
		if now > HF.seeCheckT then
			HF.seeCheckT = now + 0.2
			local bestP, bd = nil, math.huge
			for _, pl in ipairs(Players:GetPlayers()) do
				local h = hrpOf(pl)
				local hu = pl.Character and pl.Character:FindFirstChildOfClass('Humanoid')
				if h and hu and hu.Health > 0 and not hidden(pl) and pl:GetAttribute('DevGod') ~= true and canSee(h) then
					local dd = flat(h.Position - Vector3.new(px, 0, pz)).Magnitude
					if dd < bd then bestP, bd = pl, dd end
				end
			end
			if bestP then HF.seenAny, HF.lookT = bestP, now + 0.45 end
		end
		local look
		local th = target and hrpOf(target)
		local sh = HF.seenAny and now < HF.lookT and hrpOf(HF.seenAny)
		local ih = HF.inspect and now < HF.inspect.t + 0.6 and hrpOf(HF.inspect.pl)
		if (state == 'chase' or state == 'catch') and th and (best == target or now - HF.sawAt < 0.3) then
			look = { at = th.Position + Vector3.new(0, 1.5, 0), uid = target.UserId, mode = 'see' }
		elseif state == 'chase' and lastKnown then
			look = { at = Vector3.new(lastKnown.X, lastKnown.Y + 1.5, lastKnown.Z), mode = 'track' }
		elseif ih then
			look = { at = ih.Position + Vector3.new(0, 1.5, 0), uid = HF.inspect.pl.UserId, mode = 'see' }
		elseif sh then
			look = { at = sh.Position + Vector3.new(0, 1.5, 0), uid = HF.seenAny.UserId, mode = 'see' }
		elseif state == 'investigate' and HF.alertAt and now < HF.alertUntil + 0.5 then
			look = { at = HF.alertAt + Vector3.new(0, 1.5, 0), mode = 'hear' }
		elseif state == 'investigate' and investigateAt and flat(investigateAt - Vector3.new(px, 0, pz)).Magnitude >= 4 then
			look = { at = investigateAt + Vector3.new(0, 1.5, 0), mode = 'hear' }
		elseif lastHeardAt and now - lastHeardT < HF.W.get('N4HeadHearHold') then
			look = { at = lastHeardAt + Vector3.new(0, 1.5, 0), mode = 'hear' }
		end
		HF.W:head(dt, now, heading, eyePos(), look, mv > 0.1)
		HF.W:tick(dt, now, Vector3.new(px, FLOOR + py, pz), HF.mine(), state == 'patrol' and mv > 0.1)
	end
	-- stepping out of a dead end: walk into the most open direction]], 'head')
	local fn, err = loadstring(s)
	assert(fn, scr.Name .. ' compile: ' .. tostring(err))
	scr.Source = s
	table.insert(report, scr.Name .. ' ok, ' .. #s .. ' chars')
end
patch(SSS.FreddyBrain, 9, false)
patch(SSS.SpringtrapBrain, 8, true)
return table.concat(report, '\n')

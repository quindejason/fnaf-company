--!strict
-- GlamrockLife (client, Lobby). u98, 10 Dec 2026, Stark's Claude (Glamrock idle/talk thread).
-- Brings the lobby Glamrock Freddy (Workspace.Lobby.GlamrockShop.GlamrockFreddy) to life with Bone.Transform offsets on
-- top of his rest pose (no animation assets). Pose numbers -> bones: ReplicatedStorage.GlamrockPoses.
-- Everyone sees the same Freddy: every timed choice (idle gestures, look-around, blinks, talk gestures) is picked from
-- workspace:GetServerTimeNow(), and who he looks at / talks to / waves at comes from attributes that
-- ServerScriptService.GlamrockLifeServer sets (Talkers, TalkTo, Focus, WaveAt, WaveT).
-- Idle: breathing, arm sway, weight shifts, blinks, ear flicks, looks at the nearest player or looks around, and every
--   ~11 s maybe one gesture (looks at his claws, stretch, ta-da, looks back, shrug). Waves at players walking up.
-- Talking (anyone has GLAMROCK.EXE open): jaw in phrases, nods, hand gestures that blend every ~2.8 s, faces the newest
--   customer. Back to idle when every menu is closed.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local P = require(RS:WaitForChild("GlamrockPoses")) :: any

local CULL = 150          -- studs from the camera; farther away he is not updated
local IDLE_SLOT = 11      -- seconds per idle-gesture slot
local TALK_SLOT = 2.8     -- seconds per talk gesture

local function hash(n: number): number
	local x = math.sin(n * 12.9898 + 78.233) * 43758.5453
	return x - math.floor(x)
end
local function smooth(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
-- 0 -> 1 -> 0 over dur seconds with fade-in/out of `fade`
local function env(t: number, dur: number, fade: number): number
	if t <= 0 or t >= dur then return 0 end
	return smooth(math.min(t / fade, (dur - t) / fade))
end
local function add(p: { [string]: number }, src: { [string]: number }, w: number)
	if w <= 0 then return end
	for k, v in pairs(src) do p[k] = (p[k] or 0) + v * w end
end

local freddy: Model? = nil
local B: any = nil
local function acquire(): boolean
	if freddy and freddy.Parent then return true end
	freddy, B = nil, nil
	local lobby = workspace:FindFirstChild("Lobby")
	local shop = lobby and lobby:FindFirstChild("GlamrockShop")
	local f = shop and shop:FindFirstChild("GlamrockFreddy")
	if not (f and f:IsA("Model")) then return false end
	local root = f:FindFirstChild("RootPart")
	if not (root and root:FindFirstChild("C_World_jnt")) then return false end
	freddy = f
	B = P.bones(f)
	return B.head ~= nil
end

local lookYaw, lookPitch, talkW, last = 0, 0, 0, os.clock()

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	local dt = math.min(now - last, 0.1)
	last = now
	if not acquire() then return end
	local fr = freddy :: Model
	local piv = fr:GetPivot()
	local cam = workspace.CurrentCamera
	if not cam or (cam.CFrame.Position - piv.Position).Magnitude > CULL then return end
	local T = workspace:GetServerTimeNow()
	local p: { [string]: number } = {}

	-- talking blend (eased so he settles into / out of conversation)
	local talking = (fr:GetAttribute("Talkers") or 0) > 0
	talkW += ((talking and 1 or 0) - talkW) * (1 - math.exp(-dt * 5))
	local idleW = 1 - talkW

	-- breathing, arm sway, weight shift
	local br = math.sin(T * 1.7)
	p.spinePitch = br * 0.018 - talkW * 0.05
	p.rShOut = 0.03 + br * 0.012
	p.lShOut = 0.03 + br * 0.012
	p.rShFwd = math.sin(T * 0.9) * 0.035
	p.lShFwd = math.sin(T * 0.9 + 1.7) * 0.035
	p.rEl = 0.12 + math.sin(T * 0.7) * 0.05
	p.lEl = 0.12 + math.sin(T * 0.7 + 2) * 0.05
	local ws = math.sin(T * 2 * math.pi / 9)
	p.rootRoll = ws * 0.035 * idleW
	p.spineRoll = -ws * 0.02
	p.headRoll = ws * 0.03

	-- idle gesture: each slot has a 60% chance of one, 3.2 s long, starting 3 s into the slot
	local gestureW = 0
	local slot = math.floor(T / IDLE_SLOT)
	if hash(slot) < 0.6 then
		local name = P.idleOrder[1 + math.floor(hash(slot + 0.5) * #P.idleOrder)]
		gestureW = env(T - slot * IDLE_SLOT - 3, 3.2, 0.6) * idleW
		add(p, P.idleGestures[name], gestureW)
	end

	-- who he looks at
	local ty, tp = 0, 0
	local focusId = fr:GetAttribute("Focus") or 0
	local fp = focusId ~= 0 and Players:GetPlayerByUserId(focusId) or nil
	local head = fp and fp.Character and fp.Character:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		local rel = piv:PointToObjectSpace(head.Position)
		local headY = B.head.WorldCFrame.Position.Y
		ty = math.clamp(math.atan2(-rel.X, -rel.Z), -1.1, 1.1)
		tp = math.clamp(math.atan2(head.Position.Y - headY, math.sqrt(rel.X * rel.X + rel.Z * rel.Z)), -0.5, 0.3)
	else
		-- nobody near: glance around now and then
		local ls = math.floor(T / 3.7)
		if hash(ls + 101) < 0.65 then
			ty = (hash(ls + 202) * 2 - 1) * 0.9
			tp = (hash(ls + 303) * 2 - 1) * 0.15
		end
	end
	ty *= (1 - gestureW); tp *= (1 - gestureW)
	local k = 1 - math.exp(-dt * 4)
	lookYaw += (ty - lookYaw) * k
	lookPitch += (tp - lookPitch) * k
	p.headYaw = (p.headYaw or 0) + lookYaw
	p.headPitch = (p.headPitch or 0) + lookPitch
	p.spineYaw = (p.spineYaw or 0) + lookYaw * 0.18

	-- talking: phrases of syllables, nods, blended hand gestures
	if talkW > 0.01 then
		local ps = math.floor(T / 2.6)
		local speak = (T - ps * 2.6) < (1.8 + hash(ps + 404) * 0.6)
		local gate = speak and 1 or 0
		local syl = math.abs(math.sin(T * 9.5)) * (0.6 + 0.4 * math.sin(T * 3.1))
		p.jaw = (p.jaw or 0) + talkW * gate * (0.06 + 0.3 * syl)
		local G = P.talkGestures
		local gs = math.floor(T / TALK_SLOT)
		local g0 = G[1 + math.floor(hash(gs - 1 + 505) * #G)]
		local g1 = G[1 + math.floor(hash(gs + 505) * #G)]
		local f = smooth((T - gs * TALK_SLOT) / 0.6)
		add(p, g0, talkW * (1 - f))
		add(p, g1, talkW * f)
		p.rEl += syl * 0.1 * talkW * gate
		p.lEl += syl * 0.06 * talkW * gate
		p.headPitch += math.sin(T * 4.2) * 0.05 * gate * talkW
		p.headRoll += math.sin(T * 1.3) * 0.06 * talkW
		p.earL = (p.earL or 0) + 0.1 * talkW
		p.earR = (p.earR or 0) + 0.1 * talkW
	end

	-- wave at someone who just walked up (server picks who and when)
	local w = T - (fr:GetAttribute("WaveT") or -99)
	if w > 0 and w < 2.6 then
		local a = env(w, 2.6, 0.45) * idleW
		local wave = { rShOut = 2.2, rShFwd = 0.25, rEl = 0, rElOut = 0.5 + math.sin(w * 11) * 0.35, jaw = 0.15 }
		for key, v in pairs(wave) do p[key] = (p[key] or 0) * (1 - a) + v * a end
	end

	-- blinks and ear flicks
	local bs = math.floor(T / 3.3)
	local bt = T - bs * 3.3 - hash(bs + 606) * 2.8
	if bt > 0 and bt < 0.16 then p.blink = math.sin(math.pi * bt / 0.16) end
	local es = math.floor(T / 6.5)
	local et = T - es * 6.5 - hash(es + 707) * 4
	if et > 0 and et < 0.35 then
		local fl = math.sin(math.pi * et / 0.35) * 0.25
		if hash(es + 808) < 0.5 then p.earL = (p.earL or 0) + fl else p.earR = (p.earR or 0) + fl end
	end

	P.apply(B, piv, p)
end)

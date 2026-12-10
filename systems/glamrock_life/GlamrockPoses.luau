--!strict
-- GlamrockPoses (ReplicatedStorage, Lobby). u98, 10 Dec 2026, Stark's Claude (Glamrock idle/talk thread).
-- Turns a table of named pose numbers (radians) into Bone.Transform offsets on the lobby Glamrock Freddy's skinned rig
-- (Workspace.Lobby.GlamrockShop.GlamrockFreddy, bones under RootPart.C_World_jnt). Used by StarterPlayerScripts.GlamrockLife.
-- Signs measured in Studio on this rig (rotations are about Freddy's own world axes, converted into each bone's rest frame):
--   side axis (his right):  +  = arm/forearm swings forward-up, head pitches up, spine leans back
--                           jaw OPENS with a negative angle, upper eyelids CLOSE with a negative angle
--   forward axis:           +  = left arm out to his left;  right arm out to his right is negative
--   up axis:                +  = head/spine turn to his left
-- Everything is an offset on top of the saved rest pose (arms down). Params not given are 0.
local P = {}

export type Bones = { [string]: Bone }

local NAMES = {
	root = "Root_jnt", spine = "Spine_jnt", spine1 = "Spine1_jnt", neck = "Neck_jnt", head = "Head_jnt", jaw = "Jaw_jnt",
	earL = "L_Ear_jnt", earR = "R_Ear_jnt", lidL = "L_UpperEyelid_jnt", lidR = "R_UpperEyelid_jnt",
	shL = "L_Shoulder_jnt", elL = "L_Elbow_jnt", wrL = "L_Wrist_jnt", shR = "R_Shoulder_jnt", elR = "R_Elbow_jnt", wrR = "R_Wrist_jnt",
}

function P.bones(freddy: Model): Bones
	local B = {}
	for k, n in pairs(NAMES) do
		local b = freddy:FindFirstChild(n, true)
		if b and b:IsA("Bone") then B[k] = b end
	end
	return B
end

-- rest-frame rotation caches (bone-local versions of his world axes), rebuilt if he is moved
local cacheKey: CFrame? = nil
local axes: { [Bone]: { side: Vector3, fwd: Vector3, up: Vector3 } } = {}
local function axesFor(b: Bone, piv: CFrame)
	if cacheKey ~= piv then table.clear(axes); cacheKey = piv end
	local a = axes[b]
	if not a then
		local r = (b.WorldCFrame - b.WorldCFrame.Position):Inverse()
		local fwd = piv.LookVector
		local side = fwd:Cross(Vector3.yAxis)
		a = { side = (r * side).Unit, fwd = (r * fwd).Unit, up = (r * Vector3.yAxis).Unit }
		axes[b] = a
	end
	return a
end

-- rotation for one bone from (side, fwd, up) angles
local function rot(b: Bone?, piv: CFrame, s: number, f: number, u: number): CFrame
	if not b then return CFrame.identity end
	local a = axesFor(b, piv)
	local c = CFrame.identity
	if u ~= 0 then c = c * CFrame.fromAxisAngle(a.up, u) end
	if s ~= 0 then c = c * CFrame.fromAxisAngle(a.side, s) end
	if f ~= 0 then c = c * CFrame.fromAxisAngle(a.fwd, f) end
	return c
end

-- p: pose numbers. Keys (all optional, radians unless noted):
--   rootRoll, spinePitch, spineYaw, spineRoll, neckYaw, headYaw, headPitch, headRoll, jaw (>= 0 opens), blink (0..1),
--   earL, earR, rShFwd, rShOut, rEl, rElOut, rWr, lShFwd, lShOut, lEl, lElOut, lWr
function P.apply(B: Bones, piv: CFrame, p: { [string]: number })
	local function g(k: string): number return p[k] or 0 end
	if B.root then B.root.Transform = rot(B.root, piv, 0, g("rootRoll"), 0) end
	if B.spine then B.spine.Transform = rot(B.spine, piv, g("spinePitch") * 0.5, g("spineRoll") * 0.5, g("spineYaw") * 0.5) end
	if B.spine1 then B.spine1.Transform = rot(B.spine1, piv, g("spinePitch") * 0.5, g("spineRoll") * 0.5 - g("rootRoll") * 0.6, g("spineYaw") * 0.5) end
	if B.neck then B.neck.Transform = rot(B.neck, piv, g("headPitch") * 0.35, 0, g("neckYaw") + g("headYaw") * 0.4) end
	if B.head then B.head.Transform = rot(B.head, piv, g("headPitch") * 0.65, g("headRoll"), g("headYaw") * 0.6) end
	if B.jaw then B.jaw.Transform = rot(B.jaw, piv, -math.max(0, g("jaw")), 0, 0) end
	local bl = -0.75 * math.clamp(g("blink"), 0, 1)
	if B.lidL then B.lidL.Transform = rot(B.lidL, piv, bl, 0, 0) end
	if B.lidR then B.lidR.Transform = rot(B.lidR, piv, bl, 0, 0) end
	if B.earL then B.earL.Transform = rot(B.earL, piv, 0, g("earL"), 0) end
	if B.earR then B.earR.Transform = rot(B.earR, piv, 0, -g("earR"), 0) end
	if B.shR then B.shR.Transform = rot(B.shR, piv, g("rShFwd"), -g("rShOut"), 0) end
	if B.elR then B.elR.Transform = rot(B.elR, piv, g("rEl"), -g("rElOut"), 0) end
	if B.wrR then B.wrR.Transform = rot(B.wrR, piv, g("rWr"), 0, 0) end
	if B.shL then B.shL.Transform = rot(B.shL, piv, g("lShFwd"), g("lShOut"), 0) end
	if B.elL then B.elL.Transform = rot(B.elL, piv, g("lEl"), g("lElOut"), 0) end
	if B.wrL then B.wrL.Transform = rot(B.wrL, piv, g("lWr"), 0, 0) end
end

function P.reset(B: Bones)
	for _, b in pairs(B) do b.Transform = CFrame.identity end
end

-- named gesture poses (blended in by GlamrockLife)
P.idleGestures = {
	lookHand = { lShFwd = 0.2, lShOut = 0.05, lEl = 1.35, lElOut = -0.7, headPitch = -0.55, headYaw = 0.35, spineYaw = 0.08 }, -- checks his claws
	stretch = { rShOut = 0.55, lShOut = 0.55, rEl = 0.35, lEl = 0.35, spinePitch = 0.1, headPitch = 0.25, jaw = 0.18 },
	taDa = { rShFwd = 0.55, rShOut = 0.45, rEl = 1.2, headRoll = 0.12, headYaw = -0.2, jaw = 0.1 },
	lookBack = { spineYaw = 0.3, headYaw = 0.75, neckYaw = 0.15, lShOut = 0.08 },
	shrug = { rShOut = 0.2, lShOut = 0.2, rEl = 0.9, lEl = 0.9, rShFwd = 0.15, lShFwd = 0.15, headRoll = -0.15 },
}
P.idleOrder = { "lookHand", "stretch", "taDa", "lookBack", "shrug" }

P.talkGestures = {
	{ rShFwd = 0.45, rEl = 1.15, lShFwd = 0.12, lEl = 0.35 },                         -- explain (right)
	{ rShOut = 0.4, lShOut = 0.4, rShFwd = 0.3, lShFwd = 0.3, rEl = 0.75, lEl = 0.75 }, -- open arms
	{ rShFwd = 1.2, rEl = 0.15, headRoll = 0.08 },                                     -- point at you
	{ lShFwd = 0.45, lEl = 1.15, rShFwd = 0.12, rEl = 0.35 },                         -- explain (left)
	{ rShFwd = 0.25, rEl = 1.4, rElOut = -0.8, headPitch = 0.12 },                    -- hand on chest
	{ rShFwd = 0.2, lShFwd = 0.2, rEl = 0.5, lEl = 0.5 },                               -- relaxed
}

return P

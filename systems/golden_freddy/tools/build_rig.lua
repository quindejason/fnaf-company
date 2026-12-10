-- Builds ServerStorage.GoldenFreddyRig: an R15 Humanoid character from the uploaded
-- Golden Freddy parts (asset 96355390192466). Run in Edit, once per place.
local InsertService = game:GetService("InsertService")
local ServerStorage = game:GetService("ServerStorage")

local ASSET = 96355390192466
local TEX = {
	Head = "rbxassetid://123685741818285", Torso = "rbxassetid://137630280623645",
	Arms = "rbxassetid://109886792351611", Legs = "rbxassetid://79909448184272",
}
local HEIGHT = 8 -- studs, feet to hat
local NATIVE_K = 0.2 -- studs per Blender unit in the uploaded model
local NATIVE_MINZ, NATIVE_MAXZ = -1.292, 128.364 -- Blender units

-- joint pivots, Blender units (x right of viewer = character left, y back, z up)
local J = {Pelvis = Vector3.new(-0.000, 0.000, 47.742), Spine = Vector3.new(0.000, 0.000, 55.042), Control_Head = Vector3.new(-0.000, 0.000, 95.192), Control_Jaw = Vector3.new(0.000, -1.460, 98.112), Control_L_Eye = Vector3.new(3.969, -7.183, 107.463), Control_R_Eye = Vector3.new(-3.969, -7.183, 107.463), L_UpperArm = Vector3.new(15.330, -0.000, 85.702), L_Forearm = Vector3.new(21.669, 0.000, 66.193), L_Hand = Vector3.new(26.699, 0.000, 50.711), L_Finger0 = Vector3.new(27.967, -4.183, 46.808), L_Finger2 = Vector3.new(29.486, -0.000, 42.135), L_Thigh = Vector3.new(8.322, -0.000, 51.392), L_Calf = Vector3.new(8.318, -3.942, 29.104), L_Foot = Vector3.new(8.391, -3.942, 8.030), R_UpperArm = Vector3.new(-15.330, -0.000, 85.702), R_Forearm = Vector3.new(-21.669, 0.000, 66.193), R_Hand = Vector3.new(-26.699, 0.000, 50.711), R_Finger0 = Vector3.new(-27.967, -4.183, 46.808), R_Finger2 = Vector3.new(-29.486, 0.000, 42.135), R_Thigh = Vector3.new(-8.322, -0.000, 51.392), R_Calf = Vector3.new(-8.318, -3.942, 29.104), R_Foot = Vector3.new(-8.391, -3.942, 8.030)}

local S = HEIGHT / ((NATIVE_MAXZ - NATIVE_MINZ) * NATIVE_K)
local LIFT = -NATIVE_MINZ * NATIVE_K * S
local function toWorld(b: Vector3): Vector3 -- Blender -> final Roblox studs
	return Vector3.new(-b.X, b.Z, b.Y) * NATIVE_K * S + Vector3.new(0, LIFT, 0)
end

local old = ServerStorage:FindFirstChild("GoldenFreddyRig")
if old then old:Destroy() end

local box = InsertService:LoadAsset(ASSET)
local src = box:FindFirstChildWhichIsA("Model")
local rig = Instance.new("Model")
rig.Name = "GoldenFreddyRig"

local GROUP = {Head = "Head", Jaw = "Head", UpperTorso = "Torso", LowerTorso = "Torso"}
for _, p in src:GetChildren() do
	if p:IsA("MeshPart") then
		local cf = p.CFrame
		p.Size = p.Size * S
		p.CFrame = CFrame.new(cf.Position * S + Vector3.new(0, LIFT, 0))
		local g = GROUP[p.Name] or (p.Name:find("Leg") or p.Name:find("Foot")) and "Legs" or "Arms"
		p.TextureID = TEX[g]
		p.Anchored = false
		p.Massless = true
		p.CanCollide = false
		p.CanQuery = true
		p.CanTouch = true
		p.CastShadow = true
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = rig
	end
end
box:Destroy()

-- root part sits on the pelvis
local pelvis = toWorld(J.Pelvis)
local hrp = Instance.new("Part")
hrp.Name = "HumanoidRootPart"
hrp.Size = Vector3.new(2.6, 2.6, 1.4)
hrp.CFrame = CFrame.new(pelvis)
hrp.Transparency = 1
hrp.CanCollide = false
hrp.Parent = rig
rig.PrimaryPart = hrp

-- physical collision: torso + head boxes (limbs pass through, like default R15 limbs)
for _, n in {"UpperTorso", "LowerTorso", "Head"} do
	local p = rig[n]
	p.CanCollide = true
	pcall(function() p.CollisionFidelity = Enum.CollisionFidelity.Box end)
end

local function motor(name, p0, p1, pivotB)
	local w = toWorld(pivotB)
	local m = Instance.new("Motor6D")
	m.Name = name
	m.Part0, m.Part1 = p0, p1
	m.C0 = p0.CFrame:Inverse() * CFrame.new(w)
	m.C1 = p1.CFrame:Inverse() * CFrame.new(w)
	m.Parent = p1
	-- R15-style attachments so Humanoid scaling/accessories logic finds them
	local a0 = Instance.new("Attachment"); a0.Name = name .. "RigAttachment"; a0.CFrame = m.C0; a0.Parent = p0
	local a1 = Instance.new("Attachment"); a1.Name = name .. "RigAttachment"; a1.CFrame = m.C1; a1.Parent = p1
	return m
end

local R = rig
motor("Root", hrp, R.LowerTorso, J.Pelvis)
motor("Waist", R.LowerTorso, R.UpperTorso, J.Spine)
motor("Neck", R.UpperTorso, R.Head, J.Control_Head)
motor("Jaw", R.Head, R.Jaw, J.Control_Jaw)
for side, s in {Left = "L", Right = "R"} do
	motor(side .. "Shoulder", R.UpperTorso, R[side .. "UpperArm"], J[s .. "_UpperArm"])
	motor(side .. "Elbow", R[side .. "UpperArm"], R[side .. "LowerArm"], J[s .. "_Forearm"])
	motor(side .. "Wrist", R[side .. "LowerArm"], R[side .. "Hand"], J[s .. "_Hand"])
	motor(side .. "ThumbJoint", R[side .. "Hand"], R[side .. "Thumb"], J[s .. "_Finger0"])
	motor(side .. "FingersJoint", R[side .. "Hand"], R[side .. "Fingers"], J[s .. "_Finger2"])
	motor(side .. "Hip", R.LowerTorso, R[side .. "UpperLeg"], J[s .. "_Thigh"])
	motor(side .. "Knee", R[side .. "UpperLeg"], R[side .. "LowerLeg"], J[s .. "_Calf"])
	motor(side .. "Ankle", R[side .. "LowerLeg"], R[side .. "Foot"], J[s .. "_Foot"])
end

-- glowing pinprick eyes (off until the activation sequence)
for side, key in {L = "Control_L_Eye", R = "Control_R_Eye"} do
	local e = Instance.new("Part")
	e.Name = "EyeGlow" .. side
	e.Shape = Enum.PartType.Ball
	e.Size = Vector3.new(0.12, 0.12, 0.12)
	e.Material = Enum.Material.Neon
	e.Color = Color3.fromRGB(255, 244, 214)
	e.Transparency = 1
	e.CanCollide, e.CanQuery, e.CanTouch, e.Massless, e.CastShadow = false, false, false, true, false
	e.CFrame = CFrame.new(toWorld(J[key]) + Vector3.new(0, 0, -0.05))
	e.Parent = rig
	local w = Instance.new("WeldConstraint"); w.Part0 = R.Head; w.Part1 = e; w.Parent = e
end

-- camera mount: just in front of the eyes so first person never sees the inside of the head
local camAtt = Instance.new("Attachment")
camAtt.Name = "FirstPersonCamera"
camAtt.Parent = R.Head -- parent first: WorldPosition on an unparented attachment is taken as a local offset
-- just behind the eye line (the head is hidden on his own screen), low enough that his belly and hands show when looking down
camAtt.WorldPosition = Vector3.new(0, 6.45, -0.5)
camAtt.Parent = R.Head
-- carry point in the right hand (the victim is held here)
local carry = Instance.new("Attachment")
carry.Name = "CarryGrip"
carry.Parent = R.RightHand
carry.WorldPosition = toWorld(J.R_Finger2) + Vector3.new(0, 0.2, -0.6)
carry.Parent = R.RightHand

local hum = Instance.new("Humanoid")
hum.RigType = Enum.HumanoidRigType.R15
hum.HipHeight = pelvis.Y - hrp.Size.Y / 2
hum.WalkSpeed = 7
hum.JumpPower = 0
hum.UseJumpPower = true
hum.AutomaticScalingEnabled = false
hum.BreakJointsOnDeath = false
hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
local animator = Instance.new("Animator"); animator.Parent = hum
hum.Parent = rig

rig:SetAttribute("Height", HEIGHT)
rig:SetAttribute("Built", "u90 GoldenFreddy, asset " .. ASSET)
rig.Parent = ServerStorage

local joints = 0
for _, d in rig:GetDescendants() do if d:IsA("Motor6D") then joints += 1 end end
return ("rig built: %d parts, %d Motor6D, HipHeight %.2f, scale %.4f"):format(#rig:GetChildren(), joints, hum.HipHeight, S)

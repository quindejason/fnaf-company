--!strict
-- ReplicatedStorage.GoldenFreddyConfig (u90). Every number the Golden Freddy revive uses, in one place.
-- Server (GoldenFreddyService) and client (GoldenFreddyClient) both read this; the server is the one that enforces it.
local C = {}

-- the developer product (149 R$, created 10 Dec 2026 on universe 10775635031). The price shown in game is read live
-- from Roblox (GetProductInfo), so changing the price on the Creator Dashboard needs no code change.
C.PRODUCT_ID = 3742256451
C.PRICE_FALLBACK = 149

-- movement (studs/s). Survivors walk 11 and sprint 17 (Movement). He is slow on purpose; his sprint is a short burst.
C.WALK_SPEED = 7
C.SPRINT_SPEED = 19
C.CARRY_WALK_SPEED = 6        -- holding someone: a little slower, and no sprint
C.TURN_RATE = 200              -- degrees/s the body turns toward the camera (heavy turning); sprinting 300
C.TURN_RATE_SPRINT = 300

-- stamina (0..MAX). Sprinting drains it fast; it comes back after a short pause, faster when standing still.
C.STAMINA_MAX = 100
C.SPRINT_DRAIN = 36            -- per second: a full bar is about 2.8 s of sprint
C.SPRINT_MIN_START = 25        -- need at least this much to start a sprint
C.REGEN_DELAY = 1.6            -- seconds after a sprint before it refills
C.REGEN_WALK = 14              -- per second while moving
C.REGEN_STILL = 30             -- per second while standing still

-- catching
C.GRAB_RANGE = 6.5             -- flat studs from his root to the survivor's root
C.GRAB_CONE = 0.35             -- dot product: the survivor must be roughly in front
C.GRAB_COOLDOWN = 1.5
C.GRAB_TIME = 1.3              -- reach, close the hand, lift (the victim slides into the hand over this time)
C.FINISH_TIME = 1.25           -- jumpscare length; the victim dies at FINISH_KILL_AT
C.FINISH_KILL_AT = 0.62
C.MAX_CARRY_TIME = 90          -- safety valve: after this long the victim is dropped (unhurt) so a round can't stall

-- stun: the same taser / stun grenade as the AI animatronics (CombatService decides the duration). Stunning him while
-- he holds someone makes him drop them: the crew's way to rescue a friend.
C.STUN_DROPS_VICTIM = true

-- the transformation (purchase -> control)
C.ACTIVATE_TIME = 2.8

-- sound (3D, from his body). Kept quiet on purpose.
C.SOUNDS = {
	step = { id = "rbxassetid://9118242144", volume = 0.22, min = 6, max = 38 },     -- robot metal clunks, very soft
	servo = { id = "rbxassetid://9118941971", volume = 0.12, min = 4, max = 26 },    -- head / joint servo
	buzz = { id = "rbxassetid://104588137862268", volume = 0.08, min = 4, max = 22 },  -- faint powered-on hum
	stun = { id = "rbxassetid://5509750509", volume = 0.35, min = 6, max = 40 },
	grab = { id = "rbxassetid://9119072660", volume = 0.5, min = 6, max = 45 },      -- metal clang as the hand closes
	jumpscare = { id = "rbxassetid://602163388", volume = 0.6, min = 10, max = 80 },
	activate = { id = "rbxassetid://9118941971", volume = 0.5, min = 6, max = 50 },
}

C.REMOTE = "GoldenFreddyRemote"
return C

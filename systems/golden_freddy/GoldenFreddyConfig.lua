--!strict
-- ReplicatedStorage.GoldenFreddyConfig (u90). Every number the Golden Freddy revive uses, in one place.
-- Server (GoldenFreddyService) and client (GoldenFreddyClient) both read this; the server is the one that enforces it.
-- u100 (10 Dec 2026, quindejason): revive only (no more "become him while alive"), faster with a much longer sprint, a
-- quicker and cleaner grab, a body he keeps holding after the kill until he drops it (G), jumpscare as loud as Freddy's.
local C = {}

-- the developer product (149 R$, created 10 Dec 2026 on universe 10775635031). The price shown in game is read live
-- from Roblox (GetProductInfo), so changing the price on the Creator Dashboard needs no code change.
C.PRODUCT_ID = 3742256451
C.PRICE_FALLBACK = 149

-- movement (studs/s). Survivors walk 11 and sprint 17 (Movement). u100: he walks as fast as they do and his sprint is
-- faster than theirs and lasts about 6.5 s, so a chase he commits to can end in a catch (was 7 / 19 for 2.8 s).
C.WALK_SPEED = 11
C.SPRINT_SPEED = 22
C.CARRY_WALK_SPEED = 10       -- holding someone (alive or the body): a little slower, and no sprint
C.TURN_RATE = 360             -- degrees/s the body turns toward the camera; sprinting 420 (was 200 / 300: felt stuck)
C.TURN_RATE_SPRINT = 420

-- stamina (0..MAX). Sprinting drains it fast; it comes back after a short pause, faster when standing still.
C.STAMINA_MAX = 100
C.SPRINT_DRAIN = 15            -- per second: a full bar is about 6.5 s of sprint (was 36: 2.8 s)
C.SPRINT_MIN_START = 20        -- need at least this much to start a sprint
C.REGEN_DELAY = 1.0            -- seconds after a sprint before it refills
C.REGEN_WALK = 18              -- per second while moving
C.REGEN_STILL = 34             -- per second while standing still

-- catching
C.GRAB_RANGE = 7.5             -- flat studs from his root to the survivor's root (was 6.5)
C.GRAB_CONE = 0.2              -- dot product: the survivor must be roughly in front (was 0.35)
C.GRAB_COOLDOWN = 1.0
C.GRAB_TIME = 0.8              -- reach, close the hand, lift (the victim slides into the hand over this time; was 1.3)
C.FINISH_TIME = 1.25           -- jumpscare length; the victim dies at FINISH_KILL_AT
C.FINISH_KILL_AT = 0.62
C.MAX_CARRY_TIME = 90          -- safety valve: after this long a LIVING victim is set down (unhurt) so a round can't stall
C.DROP_KEY = Enum.KeyCode.G    -- u100: put down whoever he holds (the body after a kill, or a living victim, unhurt)

-- stun: the same taser / stun grenade as the AI animatronics (CombatService decides the duration). Stunning him while
-- he holds someone makes him drop them: the crew's way to rescue a friend.
C.STUN_DROPS_VICTIM = true

-- the transformation (purchase -> control)
C.ACTIVATE_TIME = 2.8

-- sound (3D, from his body). Kept quiet on purpose, except the jumpscare: u100 it is as loud as Freddy's own (Audio
-- plays "jumpscare" 2D at 0.5 for the victim and stops it at 2.55 s; the victim hears exactly that here too).
C.SOUNDS = {
	step = { id = "rbxassetid://9118242144", volume = 0.22, min = 6, max = 38 },     -- robot metal clunks, very soft
	servo = { id = "rbxassetid://9118941971", volume = 0.12, min = 4, max = 26 },    -- head / joint servo
	buzz = { id = "rbxassetid://104588137862268", volume = 0.08, min = 4, max = 22 },  -- faint powered-on hum
	stun = { id = "rbxassetid://5509750509", volume = 0.35, min = 6, max = 40 },
	grab = { id = "rbxassetid://9119072660", volume = 0.5, min = 6, max = 45 },      -- metal clang as the hand closes
	jumpscare = { id = "rbxassetid://602163388", volume = 0.5, min = 10, max = 80 },
	activate = { id = "rbxassetid://9118941971", volume = 0.5, min = 6, max = 50 },
	drop = { id = "rbxassetid://9119072660", volume = 0.35, min = 6, max = 40 },
}
C.JUMPSCARE_CUT = 2.55         -- seconds: the scream stops here, like the AI Freddy's (Audio)

C.REMOTE = "GoldenFreddyRemote"
return C

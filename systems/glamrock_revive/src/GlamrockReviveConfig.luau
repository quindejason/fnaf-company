--!strict
-- GlamrockReviveConfig (ReplicatedStorage, Nights). u263. "Revive as Glamrock Freddy": the second animatronic a dead player can come
-- back as. Golden Freddy hunts the crew; Glamrock protects it. Both run on GoldenFreddyService; KINDS says how they differ.
-- PUNCH uses the Glamrock Freddy item's own numbers (FriendlyFreddyService CFG): same wind-up, same 5 s knockout, same 10 s wait.
-- The ranges are a little longer because a player's position reaches the server late.
local C = {}
C.PRODUCT_ID = 3751268976      -- "Revive as Glamrock Freddy" (from u250). The price on screen is read live from Roblox
C.PRICE_FALLBACK = 149
C.PERM_FALLBACK = 599
C.KINDS = {
	golden = { name = "Golden Freddy", title = "GOLDEN FREDDY", exe = "GOLDEN.EXE", sub = "You came back wrong. Hunt the survivors.",
		color = Color3.fromRGB(255, 196, 64), pass = "golden_perm", walk = 16 },
	glamrock = { name = "Glamrock Freddy", title = "GLAMROCK FREDDY", exe = "GLAMROCK.EXE", sub = "Protect your crew.",
		color = Color3.fromRGB(255, 150, 60), pass = "glamrock_revive_perm", walk = 18 },
}
C.PUNCH = { RANGE = 8.5, HIT_RANGE = 10, CONE = 0.2, WIND = 0.5, HIT_DELAY = 0.18, STRIKE = 0.9, KO = 5, COOLDOWN = 10, WHIFF = 0.8 }
C.WAVE = 2.25
C.EYE = 8.8                    -- his eyes above his feet, in studs at the item's size
return C

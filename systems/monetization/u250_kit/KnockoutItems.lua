--!strict
-- KnockoutItems (ReplicatedStorage, every place). u250 (24 Dec 2026, Brady: "we need more gameplay effecting Robux items ...
-- something fun like hunting their friends or seeing the enemies getting knocked out"). Products, prices and numbers for:
--   GLAMROCK FREDDY / SHADOW FREDDY  two more ways to come back as an animatronic (GoldenFreddyService, `kind`)
--   PUNCH BOX                        set it down, the first animatronic to come near is knocked out (KnockoutGear)
--   SHUTDOWN REMOTE                  every animatronic drops at once (KnockoutGear)
--   KNOCKOUT KIT / MONSTER PACK      bundles of those
-- Everything bought is saved on the account (ReviveBank kinds; Friendly Freddy in FriendlyFigureStore).
local MPS = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local K = {}

-- created OFF SALE on universe 10775635031 (24 Dec 2026). An offer shows in a live game only while its product is on sale.
K.IDS = { glamrock = 3751268976, shadow = 3751268981, punchbox = 3751268984, punchbox3 = 3751268987, shutdown = 3751268990,
	ko_kit = 3751268993, monster_pack = 3751269000 } :: { [string]: number }
K.PRICE = { glamrock = 99, shadow = 179, punchbox = 25, punchbox3 = 59, shutdown = 49, ko_kit = 99, monster_pack = 299 } :: { [string]: number }
-- what one purchase puts on the account ("friendly" = a Glamrock Freddy figure)
K.GRANTS = {
	glamrock = { glamrock = 1 }, shadow = { shadow = 1 },
	punchbox = { punchbox = 1 }, punchbox3 = { punchbox = 3 }, shutdown = { shutdown = 1 },
	ko_kit = { friendly = 1, punchbox = 3, shutdown = 1 },
	monster_pack = { golden = 1, shadow = 1, glamrock = 1 },
} :: { [string]: { [string]: number } }
-- what a pass puts on the account once (old owners too, the next time they join)
K.PASS_ONCE = { n4_pack = { revive = 3, golden = 1, shutdown = 2 } } :: { [string]: { [string]: number } }

-- coming back as an animatronic
K.KINDS = {
	golden = { name = "Golden Freddy", title = "GOLDEN FREDDY", exe = "GOLDEN.EXE", sub = "You came back wrong. Hunt the survivors.",
		color = Color3.fromRGB(255, 196, 64), walk = 16, carry = 10 },
	shadow = { name = "Shadow Freddy", title = "SHADOW FREDDY", exe = "SHADOW.EXE", sub = "They won't see you coming.",
		color = Color3.fromRGB(176, 110, 255), walk = 16, carry = 10 },
	glamrock = { name = "Glamrock Freddy", title = "GLAMROCK FREDDY", exe = "FREDDY.EXE", sub = "Protect your crew.",
		color = Color3.fromRGB(255, 176, 72), walk = 19, carry = 19 },
} :: { [string]: any }
K.PUNCH = { RANGE = 10, HIT_RANGE = 13, WIND = 0.24, HIT_DELAY = 0.18, STRIKE = 0.8, KO = 5, COOLDOWN = 8, WHIFF = 1.4 }
K.VANISH = { TIME = 5, COOLDOWN = 20, WALK = 20, SETTLE = 0.5 }
-- the gear
K.BOX = { RANGE = 7.5, ARM = 1.1, KO = 5, PER_PLAYER = 2, PER_SERVER = 6, HIT_DELAY = 0.12, LINGER = 3.2 }
K.SHUTDOWN = { KO = 8, COOLDOWN = 90 }

local live: { [string]: { price: number, sale: boolean } } = {}
local asked = false
function K.fetch()
	if asked then return end
	asked = true
	for key, id in pairs(K.IDS) do
		if id ~= 0 then
			task.spawn(function()
				for _ = 1, 3 do
					local ok, info = pcall(MPS.GetProductInfo, MPS, id, Enum.InfoType.Product)
					if ok and info then
						live[key] = { price = info.PriceInRobux or K.PRICE[key], sale = info.IsForSale == true }
						return
					end
					task.wait(4)
				end
			end)
		end
	end
end
function K.price(key: string): number return if live[key] then live[key].price else K.PRICE[key] end
function K.onSale(key: string): boolean
	if K.IDS[key] == 0 and not RunService:IsStudio() then return false end
	return RunService:IsStudio() or (live[key] ~= nil and live[key].sale)
end

-- where a Punch Box would stand in front of this character (the owner's ghost and the server use the same rule)
function K.spot(hrp: BasePart, rp: RaycastParams): (Vector3?, Vector3?)
	local l = hrp.CFrame.LookVector
	local look = Vector3.new(l.X, 0, l.Z)
	look = if look.Magnitude > 0.1 then look.Unit else Vector3.new(0, 0, -1)
	local eye = hrp.Position + Vector3.new(0, 0.6, 0)
	for _, dist in ipairs({ 4.5, 3.4, 2.4 }) do
		if not workspace:Raycast(eye, look * (dist + 0.9), rp) then
			local hit = workspace:Raycast(eye + look * dist, Vector3.new(0, -7, 0), rp)
			if hit and hit.Normal.Y > 0.8 and math.abs(hit.Position.Y - (hrp.Position.Y - 3)) < 2.6 then return hit.Position, look end
		end
	end
	return nil, nil
end
return K

# u250: Robux items that change play, fuller packs (Brady, asked 23 Dec 2026)

Status (24 Dec 2026, 19:32 ET): **live in all seven places, all seven products on sale** at the prices below (Brady, 18:56 ET). They still have Roblox's default icon until Brady sends the sheet (`art/shop_icons_u250/README.md`). Versions and rollback: `systems/PUBLISH-DAY.md`.

## Why these
- Players love reviving as an animatronic, and Friendly Freddy was catching on (Brady).
- `plan/12`, `plan/14`: Golden Freddy earns the most, the plain revive sells the most often.
- Roblox's own guidance: products that can be bought again earn more than passes; show them where they are needed; no pressure.

## New products (on sale since 24 Dec 2026, 19:32 ET)
| Key | Name in game | Robux | What it does | Where |
|---|---|---|---|---|
| `glamrock` | GLAMROCK FREDDY | 99 | Come back as Glamrock Freddy and punch animatronics out for the crew. Third person | Nights, Story (not where only Springtrap is about), ENDLESS |
| `shadow` | SHADOW FREDDY | 179 | Come back as a hunter who can vanish for a few seconds | Nights, Story, ENDLESS |
| `punchbox`, `punchbox3` | PUNCH BOX | 25 / 59 | Set it down. The first animatronic to come near gets knocked out | Nights, Story |
| `shutdown` | SHUTDOWN REMOTE | 49 | Every animatronic drops at once for 8 s | Nights, Story, ENDLESS |
| `ko_kit` | KNOCKOUT KIT | 99 | 1 Friendly Freddy, 3 Punch Boxes, 1 Shutdown Remote (one by one 167) | Nights, Story |
| `monster_pack` | MONSTER PACK | 299 | One revive each as Golden, Shadow and Glamrock Freddy (one by one 427) | Nights, Story, ENDLESS (sold in the Nights and Story) |

## Rules kept
- Revive only: a living player can't become an animatronic (quindejason, u100). Needs a living survivor, counts as down, no revives on NIGHTMARE.
- Glamrock Freddy can't hurt anyone and can't carry loot. One punch every 8 s, 5 s knockout.
- Shutdown Remote: 90 s between two uses per server. Punch Box: 2 standing per player, 6 per server.
- The lobby sells only what works in all three modes, so none of the Night items are sold there.
- Text short, FazOS, one amber button per window. No timers, no "last chance".
- **ENDLESS:** who comes back as an animatronic stays one until the run ends, on every floor, and the revive screen says so. Every other revive is refused then. He waits until a door is open (Glamrock Freddy does not have to).
- **Story:** a player is a person again when the van leaves and when a chapter restarts. Glamrock Freddy is hidden and refused while only animatronics that nothing stops are about (workspace attribute `NoKnockout`, set by `KnockoutGear`).

## Packs
- VIP adds, every day: 1 Shutdown Remote (works in all three modes). Cards say what one day is worth, bought one by one.
- Night 4 Pack adds, once, for old owners too: 3 Second Shifts, 1 Golden Freddy, 2 Shutdown Remotes.
- Revive Pack x5 (99, on sale already) adds 1 Shutdown Remote.

## Data
`ReviveBank` (DataStore `StoryRevives_v1`) gets the kinds `shadow`, `glamrock`, `punchbox`, `shutdown` in `n`, and `packs = { n4 = true }`
for one-time pack grants. Friendly Freddy stays in `FriendlyFigureStore`.

## Installing
`u250_kit/Install.lua`: `run("night" | "lobby" | "endless" | "story", dry, { stand = CFrame, reach = number })`. It patches from the originals in `ServerStorage.Backup_u250_Shop`, so it can run again, and leaves a script alone when somebody edited it since (attribute `Wrote`). The kit for the Nights is group model 101843138264329 (`InsertService:LoadAsset`); it does not have the Story parts, take those from this folder. 75245162944380 is out of date. The Blender models are group model 73422579896303 (`KnockoutModels`): swap them into the kit after loading it, it still holds the stand-ins.

| Place | First version with it | Notes |
|---|---|---|
| Lobby | v670 | VIP, Night 4 Pack, Revive Pack and Shutdown Remote cards; tab SURVIVE |
| Night 1 | v494 | |
| Night 2 | v401 | Friendly Freddy stand in the van |
| Night 3 | v271 | |
| Night 4 | v275 | Foxy leaves players alone who came back as an animatronic (`FoxyBrain`) |
| ENDLESS | v198 | Shadow and Glamrock Freddy on the revive screen. Shutdown Remote: a row over the found items (X, L1), a round button on phones. After your last one it shows the price |
| Story | v361 | Van shop, revive cards, item list (second column on phones) |

## Where Friendly Freddy is shown now (Nights)
A stand in the van you walk past, a row in SUPPLY.EXE, and one small button with his price that lights up once after you were hurt. Nothing pops up over the game.

## At the release
Done 24 Dec, 19:32 ET: the seven products are on, the Revive Pack's Roblox description (3750355755) names the remote. Open: the icons (`art/shop_icons_u250/README.md`). Sale state and price: `PATCH /developer-products/v2/universes/10775635031/developer-products/{id}`, multipart `isForSale`, `price`.

## Not tested
A real phone, a gamepad, a real purchase, buying at the van stand. ENDLESS: the camera flash on Shadow Freddy, Glamrock Freddy at a shut door. Story: Glamrock Freddy punching Shadow Freddy, the Punch Box on others than Freddy. Night 4: Punch Boxes given back at the end (tested in Night 3, same code).

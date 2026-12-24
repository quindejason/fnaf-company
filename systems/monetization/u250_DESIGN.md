# u250: Robux items that change play, fuller packs (Brady, asked 23 Dec 2026)

Status (24 Dec 2026, 11:25 ET): built and tested in Studio with one player, **saved, not published** in the Lobby, Nights 1, 3 and 4 and ENDLESS. Night 2 and Story still to do. All seven products are off sale. Prices marked (new) are proposals; Brady decides them and what goes on sale.

## Why these
- Players love reviving as an animatronic, and Friendly Freddy was catching on (Brady).
- `plan/12`, `plan/14`: Golden Freddy earns the most, the plain revive sells the most often.
- Roblox's own guidance: products that can be bought again earn more than passes; show them where they are needed; no pressure.

## New products (created OFF SALE)
| Key | Name in game | Robux (new) | What it does | Where |
|---|---|---|---|---|
| `glamrock` | GLAMROCK FREDDY | 99 | Come back as Glamrock Freddy and punch animatronics out for the crew. Third person | Nights, Story |
| `shadow` | SHADOW FREDDY | 179 | Come back as a hunter who can vanish for a few seconds | Nights, Story |
| `punchbox`, `punchbox3` | PUNCH BOX | 25 / 59 | Set it down. The first animatronic to come near gets knocked out | Nights, Story |
| `shutdown` | SHUTDOWN REMOTE | 49 | Every animatronic drops at once for 8 s | Nights, Story, ENDLESS |
| `ko_kit` | KNOCKOUT KIT | 99 | 1 Friendly Freddy, 3 Punch Boxes, 1 Shutdown Remote (one by one 167) | Nights, Story |
| `monster_pack` | MONSTER PACK | 299 | One revive each as Golden, Shadow and Glamrock Freddy (one by one 427) | Nights, Story |

## Rules kept
- Revive only: a living player can't become an animatronic (quindejason, u100). Needs a living survivor, counts as down, no revives on NIGHTMARE.
- Glamrock Freddy can't hurt anyone and can't carry loot. One punch every 8 s, 5 s knockout.
- Shutdown Remote: 90 s between two uses per server. Punch Box: 2 standing per player, 6 per server.
- The lobby sells only what works in all three modes, so none of the Night items are sold there.
- Text short, FazOS, one amber button per window. No timers, no "last chance".

## Packs
- VIP adds, every day: 1 Shutdown Remote (works in all three modes). Cards say what one day is worth, bought one by one.
- Night 4 Pack adds, once, for old owners too: 3 Second Shifts, 1 Golden Freddy, 2 Shutdown Remotes.
- Revive Pack x5 (99, on sale already) adds 1 Shutdown Remote.

## Data
`ReviveBank` (DataStore `StoryRevives_v1`) gets the kinds `shadow`, `glamrock`, `punchbox`, `shutdown` in `n`, and `packs = { n4 = true }`
for one-time pack grants. Friendly Freddy stays in `FriendlyFigureStore`.

## Installing
`u250_kit/Install.lua`: `run("night" | "lobby" | "endless", dry)`. It patches from the originals in `ServerStorage.Backup_u250_Shop`, so it can run again, and leaves a script alone when somebody edited it since (attribute `Wrote`). The whole kit is group model 75245162944380 (`InsertService:LoadAsset`).

| Place | Version saved | Notes |
|---|---|---|
| Lobby | v662 | VIP, Night 4 Pack, Revive Pack and Shutdown Remote cards; tab SURVIVE |
| Night 1 | v479 | |
| Night 3 | v258 | |
| Night 4 | v258 | Foxy leaves players alone who came back as an animatronic (`FoxyBrain`) |
| ENDLESS | v184 | Shutdown Remote only: a row over the found items (X, L1), a round button on phones. After your last one it shows the price |
| Night 2, Story | not started | wait until u247 and u248 are published |

## Where Friendly Freddy is shown now (Nights)
A stand in the van you walk past, a row in SUPPLY.EXE, and one small button with his price that lights up once after you were hurt. Nothing pops up over the game.

## At the release
Turn the seven products on, put their icons on (`art/shop_icons_u250/README.md`), add the remote to the Revive Pack's Roblox description (3750355755).

## Not tested
Two real players (how Shadow Freddy looks to the others, punching for a crew), a real phone, a real purchase, buying at the van stand, Punch Boxes given back when a night ends.

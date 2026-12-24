# u250: Robux items that change play, fuller packs (Brady, asked 23 Dec 2026)

Status: being built. Nothing published. Prices marked (new) are proposals; Brady decides them and what goes on sale.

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

## Data
`ReviveBank` (DataStore `StoryRevives_v1`) gets the kinds `shadow`, `glamrock`, `punchbox`, `shutdown` in `n`, and `packs = { n4 = true }`
for one-time pack grants. Friendly Freddy stays in `FriendlyFigureStore`.

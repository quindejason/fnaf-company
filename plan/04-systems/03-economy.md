# Story economy (draft numbers)

> Proposal, 20 Dec 2026. Brady: spend "kind of frugally", money buys "certain upgrades... not everything". Target: a crew that plays Act 1 once, without farming, can afford **about half** of the permanent upgrades. Farming old locations closes the gap slowly. Tune after playtests (`../05-technical.md` s9 events).

## s1 Currency (Brady, 20 Dec 2026)
- **Story cash ($)** (Brady calls it Story credits; shown as green $ so it never looks like the lobby's CR). **Every new save starts at $0.** Earned only by selling valuables in Story. Cash, upgrades and every item bought in Story live in the **save file**, shared by everyone playing that save at that moment. They never carry to another save, to a friend's game (a guest uses the host's save and cash) or to the lobby, and Story cash is never sold for Robux.
- **Lobby credits (CR)** are separate: Story pays CR only as chapter rewards (s5). How the three modes' money and the Robux items fit together: `04-currencies-and-robux.md`.

## s2 Valuables
**Kinds and values** (each location spawns from its own list; values random within the range):
| Valuable | Value | Notes |
|---|---|---|
| Loose cash (till, tip jar, wallet) | $5 to $20 | common |
| Prize-counter toy | $10 to $25 | common |
| Faz token jar | $15 to $30 | common |
| Old Freddy plush | $25 to $40 | uncommon |
| Arcade circuit board | $40 to $60 | uncommon, two-handed |
| Animatronic part (eye, voice box) | $50 to $80 | uncommon, heavy (slower walk) |
| Antique music box | $90 to $130 | rare, 0 to 1 per visit |
| Ch-unique antique (e.g. a Fredbear's Family Diner sign, a Fazbear's Fright ticket booth bell) | $150 | one per location, once |
| **Golden Fredbear plush** (Ch5 Safe Room) | $800 | once per save |

**Budget per location** (solo, first visit, all valuables found):
| Location | First-visit value | Restock cap |
|---|---|---|
| Ch1 Pizzeria | $180 | $110 |
| Ch2 New and Improved | $260 | $155 |
| Ch3 Night 3 map | $340 | $205 |
| Ch4 Night 4 map | $420 | $250 |
| Ch5 Safe Room visit | $250 + $800 plush | (uses Ch1's restock after) |
| Ch6 Wrecked | $120 | none (map locked after Ch6, returns to normal Night 2 dressing on revisits) |
| Ch7 Where It Sleeps (workshop layer) | $200 (antique endoskeleton parts, an old costume head, show memorabilia) | none for the workshop (sealed after C14); the pizzeria itself uses Ch1's restock |
| **Act 1 total, no farming** | **about $2,570** | |
- **Restock:** a location refills 15% of its first-visit value per 10 minutes of crew play time anywhere in the save, up to 60% (the cap column). So farming one place repeatedly yields less and less, and revisits stay worth it without being the best plan.
- **Player count:** valuables spawned x (1 + 0.25 (n-1)) (`02-save-and-scaling.md` s5).

## s3 Shop (SHOP.EXE in the van)
**Supplies (bought into the van's supply shelf, saved in the save file; anyone in the crew takes them):**
| Item | Price | Effect |
|---|---|---|
| Spare Battery | $30 | refills flashlight (exists in Classic) |
| Noise Maker | $45 | throw to lure animatronics (exists) |
| Flare | $60 | scares the nearest animatronic away for 8 s (exists) |
| Medkit | $75 | heals 50 (the live game has health) |
- **Medkit note (Q19):** the live game has health, so it heals. A "Second Wind" crew revive is an option if Brady wants a teamwork item.
- **Robux items already in the game** all work in Story and stack with Story upgrades (Brady, 20 Dec 2026): pass-by-pass table in `04-currencies-and-robux.md` s3.

**Permanent upgrades (shared by the save):**
| Upgrade | Price | Effect |
|---|---|---|
| Van Horn | $200 | once per trip, honk from the van: animatronics walk toward the lot for 10 s (helps sneak-outs) |
| Lockpicks | $250 | opens 2 locked side rooms per location (bonus valuables, +20% location value) |
| Brighter Flashlight | $300 | +40% beam range, stuns Foxy 30% faster |
| Bigger Bag | $350 | +2 carry slots for everyone |
| Walkie Scanner | $450 | Toby's frequency: crackles when a clue is within 30 studs (great for younger kids) |
| Quiet Shoes | $500 | -25% noise for everyone |
| Van Radar | $600 | the parked van's screen points to the nearest animatronic; location cards show which animatronics are inside |
| Better Prices | $700 | +15% sell value on all valuables |
| **Total** | **$3,350** | |
- A solo first playthrough earns about $2,570 and spends about $300 to $500 on supplies, leaving about $2,100, which buys a bit more than half the upgrades (for example Lockpicks, Bigger Bag, Walkie Scanner, Quiet Shoes). Lockpicks and Better Prices pay for themselves over time, which gives smart crews a reason to plan. **Why half, and what it means for replaying:** s7.
- **A crew of 4** earns about 1.75x ($4,500) but buys consumables for 4, so it lands in the same place: frugal.

## s4 Money sinks that are fun, not taxing
- No death fee (losing carried loot is already the cost).
- Optional cosmetic van stickers and dashboard bobbleheads in SHOP.EXE ($100 to $250, story cash) for crews with spare money late in the act.

## s5 Rewards that cross modes (account-wide)
| Earned in Story | Reward |
|---|---|
| First clear of each chapter (host and every guest present) | 150 CR (lobby credits, through the ledger) + rank XP (same rank system as Classic) |
| Act 1 complete (C14) | +500 CR |
| Act 1 complete (C14) | badge "Missing: Act 1", a "Faz-Talkie" back accessory cosmetic usable in all modes, Toby's red cap (hat cosmetic) |
| Ch7 escaped with no catches | badge "Hide and Seek Champion" |
| Every Act 1 walkie message marked right (Walkie log) | hidden badge "Big Brother Ears" (`../03-story/08-saga.md` s8) |
| Fazbear Archive 10 / 20 / 30 / 40 | flashlight skin, nametag title "Archivist", lobby poster, a Golden Fredbear plush cosmetic |
| Chase escaped with no bumps | badge "Not Even Close" |
See `../01-modes-and-lobby.md` s3 for the whole cross-mode table.

## s6 Money across acts (saga, 20 Dec 2026)
- **The save carries on:** Act 2 continues the same save slot, so that save's cash, upgrades and notebook carry over (still never to another save). Later acts add new upgrades (about $3,000 to $4,000 per act) and new valuables, keeping the same frugal ratio (a first playthrough of an act buys about half of its new upgrades).
- **Starting a later act fresh:** a new slot can start at any released act with a starter kit ($600 and the Act 1 upgrades that the act's design needs, for example Lockpicks). Default; Q34.

## s7 "A first playthrough buys about half the upgrades": what it means (Brady asked, 20 Dec 2026)
- **What the number is:** if a crew plays each Act 1 chapter once, picks up every valuable on the way and never goes back, it earns about $2,570, spends about $400 on supplies and can afford about $2,100 of the $3,350 of permanent upgrades: a bit more than half.
- **Is it meant to push replaying for money? Yes, gently, and as a choice, not a grind.** The story never needs a single upgrade: every chapter is beatable with none. Upgrades make it easier, safer and more fun. A crew that wants all of them **goes back to earlier maps to loot** (Lethal Company's loop, which is why players already like Classic), and that is designed to be worth it:
  - **Valuables respawn.** Each location refills 15% of its first-visit value per 10 minutes of crew play anywhere in the save, up to 60% (s2). The GPS card shows "Loot: Full / Some / Picked clean" and the bubble shows a "$" when it has restocked.
  - **More players, more loot.** Valuables scale with crew size (x1.25 per extra player) and so does danger (`02-save-and-scaling.md` s5).
  - **Revisits are not dull.** Revisited maps keep their animatronics, and Archive collectibles give a second reason to go back.
  - **About how long:** a full-restock revisit of the Night 3 or Night 4 map pays about $200 to $250 solo in 8 to 12 minutes, so buying every Act 1 upgrade takes about 5 or 6 extra revisits (roughly an hour) on top of the 1.5 to 2 hour story.
- **Why not let one playthrough buy everything:** Brady wanted spending "kind of frugally" so choices matter; with half, crews argue about Lockpicks vs Quiet Shoes, which is fun, and replay looting gives the maps a second life between chapter releases.
- **Tuning:** if analytics show most crews stuck under a third of the upgrades at Act 1's end, raise restock to 20% per 10 minutes; if they all finish with everything, lower it (`../05-technical.md` s9).

> **Moved from the private plan (21 Dec 2026).** Links to `03-story/`, `07-art...`, `08-lore...`, `09`-`10`, `12`-`18`, `OPEN-QUESTIONS.md` and `04-systems/03-04` point to files held back in the private repo `bradyf81/the-awakening` (`games/fnaf-company/plan/`) because this repo is public (story, art, prices). Brady can open them; story twists here are generalised.

# (B) Harry's mode: Backrooms survival (outline only)

> Outline by Brady's Claude, 20 Dec 2026, from Brady's description. **Harry (`reesesbowls`) owns this mode and fleshes it out**; anything here is a starting point, not a decision. Harry: answer s4, then write the full design in `plan/mode2/` (same format as Story).

## s0 Rules known so far (placeholder ledger, updated 20 Dec 2026)
Harry has written no notes in either repo (checked 20 Dec 2026), so this ledger lists only what **Brady** has decided. Do not invent more; Harry decides the rest.
| Rule | Source |
|---|---|
| Procedural backrooms, waves of animatronics, scrap and base defence (`s1` below) | Brady's description |
| Money and everything else **reset every run**; only cosmetics, passes and Robux items persist | Brady, 20 Dec 2026 |
| Long survival pays **lobby CR** (rate: Harry; suggestion in `04-systems/04-currencies-and-robux.md` s2) | Brady, 20 Dec 2026 |
| Every Robux pass and product must do something meaningful in Backstage (suggestions in `04-systems/04-currencies-and-robux.md` s3) | Brady, 20 Dec 2026 |
| **Robux revives and Golden Freddy revive exist here, limited to 3 per player per run**; counter, UI and anti-cheese: `14-story-and-backstage-monetization.md` s5 (proposal, Harry may change details but not the cap) | Brady, 20 Dec 2026 |
| Same look as Classic and Story, R15 only, same teleport module, same shared account data | plan |
**Open for Harry:** everything not in this table, plus the new questions Q-H12 to Q-H16 in s4.

## s1 What Brady described
- Procedurally generated backrooms (endless yellow halls).
- Waves of animatronics attack; they get more powerful over time.
- Between waves, players go out to farm scrap and bring it back to a scrapper or base.
- Spend scrap to buy turrets and craft new defences; take out all the animatronics as they attack.
- Very different from Classic: base defence and survival.

## s2 Suggested shape (for Harry to keep or change)
- **Loop:** prep phase (90 s: build and repair) > wave (animatronics come from the halls toward the base) > scavenge phase (2 to 3 min: go out into the halls for scrap, risk getting lost or caught by stragglers) > next wave, stronger. A run ends when the base's core (the Scrapper machine) is destroyed or the crew wipes.
- **Base:** one room that generates around the Scrapper; turret sockets, door frames to barricade, wires to run.
- **Defences ideas:** flash turret (stuns, Foxy-style), noise speaker (lures), shock floor plate, barricade, music box (slows a puppet-type enemy), repair drone.
- **Wave growth:** more animatronics, then faster ones, then elites with a trait (armoured Freddy, vent-crawling Toy Bonnie, Balloon Boy that switches off turrets), then a boss wave every 10.
- **Between runs (Brady, 20 Dec 2026): money and everything else reset every run.** Only cosmetics, game passes and Robux items persist. Long survival pays **lobby credits (CR)** (suggested rate in `04-systems/04-currencies-and-robux.md` s2), so a good run still moves the player forward in the lobby and Classic. Harry owns the details (for example a "best time" board in BOARDS.EXE and badges for survival milestones).

## s3 Integration points (what Backstage must share with the rest of the game)
| Point | What to agree on |
|---|---|
| Lobby entrance | the side service door (`01-modes-and-lobby.md` s1); party size; Join friend support |
| Place and teleport | its own place, reserved servers, same teleport module as Story (`05-technical.md` s3) |
| Animatronic AI | reuse the shared AI modules and models; Backstage needs a "wave attacker" profile (path to base, attack structures) |
| Player tools | flashlight, battery, noise maker, flare behave the same in every mode |
| Account data | CR payout by survival time, rank XP, badges, cosmetics, daily streak use the shared `Account_v1` data (`05-technical.md` s4); nothing else carries out of a run |
| Robux items | every pass and product must do something in Backstage too (suggestions: `04-systems/04-currencies-and-robux.md` s3) |
| Fazbear Archive | 3 to 5 collectibles hidden in rare generated rooms |
| Analytics | same event names pattern (`mode_start`, `mode_end`, `wave_reached`) |
| R15 only | as every place (`../GAME_GUIDE.md` s5) |
| Art | same realistic, muted horror look as Classic and Story |

## s4 Questions for Harry (with suggested defaults)
1. Name of the mode? (Default: "Backstage".)
2. Run length target? (Default: 20 to 40 min, waves of 2 to 3 min.)
3. Party size? (Default: 1 to 4, same as Story.)
4. How is the generation built: room tiles snapped on a grid with a seed, or hand-made chunks shuffled? (Suggest seeded grid of 20 x 20 stud tiles, 8 to 12 tile types, so a run can be replayed from a seed for bug reports.)
5. Scrap: same scrap items as Classic, or new? (Persistence is decided by Brady, 20 Dec 2026: everything resets each run; only cosmetics and Robux items persist.)
6. Which animatronics first, and do they attack the base, the players or both?
7. How many CR for survival time, and at what milestones? (Brady: long survival earns lobby credits; suggestion 15 CR per minute after 5 minutes, max 600 per run.)
8. Is there a win condition (survive wave 30) or endless with a leaderboard? (Suggest endless plus a "best wave" board in BOARDS.EXE.)
9. Death: spectate until the next prep phase, or respawn at base for a scrap cost?
10. Mobile building controls: tap a socket, pick a turret from a radial menu?
11. Does it share any of the Story world (a Story secret, Toby's drawings)? See s5.
12. (Q-H12, added 20 Dec 2026) Free in-run revives from your own design: do they count toward the 3? (Default: no, only Robux revives count.)
13. (Q-H13) Golden Freddy revive in Backstage: a hunter between waves (default, same as other modes) or an ally defender?
14. (Q-H14) Is there a boss wave where Team Revive is disabled? (Default: yes, every 10th wave.)
15. (Q-H15) Does time survived while revived count for CR? (Default: yes.)
16. (Q-H16) Do paid revives stop once the Core is destroyed? (Default: yes.)

## s5 Story tie-in (optional, a later act or a Case)
Toby's drawings in Story show yellow hallways and "the place behind the walls". A later act (Act 3 wing) or a post-ending Case (`03-story/08-saga.md` s6) can tie Backstage to the Story (details held in the private plan).

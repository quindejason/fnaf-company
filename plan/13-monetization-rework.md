# Monetization rework: rules, every existing item re-rolled, shop layout

> **Partly out of date (21 Dec 2026).** The rule "every Robux item works in every mode" is replaced: the seven power passes and all saved one-use items work in Classic only, and are not sold any more once the update is published. Looks, pranks and revives still work in every mode. Do not build the Story and Backstage columns of s3 for the Gear items. See [`CONFLICTS_ACROSS_MODES.md`](../systems/monetization/CONFLICTS_ACROSS_MODES.md). Jason's Claude now owns monetization, Endless included.

> Written by Brady's Claude, 20 Dec 2026, for Brady's ask: rework the "kind of pay to win" passes and products for the post-rework game, keep revives working in all three modes, and grow toward about $1,000 a week. **Everything priced "(P)" is a proposal.** Existing prices are from the live `quindejason/fnaf-company` `STATE.md` (Robux store table, checked 20 Dec 2026). Research and fairness basis: `12-research-roblox-horror-growth.md`. Money maths: `15-revenue-model-and-kpis.md`. New Story and Backstage products: `14-story-and-backstage-monetization.md`. Standing rule from Brady: only Robux items cross modes, and each must do something meaningful in each mode (`04-systems/04-currencies-and-robux.md`).

## s1 The rule: "Pay to start, never pay to win"
Robux may buy these six things. Nothing else.
1. **Expression:** outfits, skins, notebook covers, emotes, titles, van paint, flashlight and walkie skins.
2. **Convenience:** carry slots, a reusable cupcake, reroll, skipping a wait, save slots.
3. **Second chances:** revives (after a death, never to skip a mechanic).
4. **Speed to a ceiling anyone can reach:** a paid item may give an early version of something a free player later earns (Story upgrades are the free path), never a higher ceiling.
5. **Fun and social:** Golden Freddy, jumpscare pranks, tips, supporter packs.
6. **Support:** packs and tips with a thank-you (credits wall, title).
Robux must **never** buy: Story cash, clues, hints, chapters or acts as gated content, leaderboard rank, chance-based items (no loot boxes), or anything that makes sneaking and looting pointless for a solo player.

Seven working rules for every Claude:
1. **Grandfather everything.** Every existing buyer keeps exactly what the item does in Classic today. We tune only what it does in the new modes, and we update each pass's dashboard description to list the three modes truthfully (Roblox asks items to be described accurately).
2. **Power items are "Gear".** Gear = Temu Flashlight, Taser Turret, Infinite Taser, Motion Radar, Taser Charges, Bigger Backpack. In Story and Backstage each Gear item gets a **cap, a counter or a free path** (s3 column "Story rule"). No new Gear passes are added; new passes are expression, convenience or support.
3. **Shared by owner presence:** a crew-wide Gear effect (Taser Turret) works while its owner is in the server, as in Classic today. It is generous to non-payers but it is also a free ad: the crew sees what it does and the owner is thanked on screen ("Turret by Name").
4. **Fair boards (new):** BOARDS.EXE leaderboards (weekly scrap, Endless best, fastest quota) record a **Pure run** flag: a run with no Gear equipped and no paid revive. The default boards show Pure runs; a toggle shows all. (Needs Jason's OK; small task M-06.)
5. **Prices ladder (P):** impulse 10 to 50 R$, core 75 to 200 R$, packs 249 to 399 R$, anchor bundle up to 499 R$. The research says passes above 500 R$ lose conversion unless value is obvious (`12-research` s2c).
6. **Offer only what can be delivered.** A purchase button is hidden or disabled where the item cannot work (the chase, the Ch7 escape, Backstage with 0 revives left). Receipts are idempotent and return `NotProcessedYet` if the grant cannot happen (`PassBridge`, `04-systems/04-currencies-and-robux.md`).
7. **No pressure on first sight.** Reuse Jason's u117 rule: nothing stacked, content before the shop, no first-load pop-up for a pack. The only offers a new player sees in the first session are the death-screen revives and the shop tab they open themselves.

## s2 Tier of every existing item
| Tier | Meaning | Items |
|---|---|---|
| **S** Expression | cosmetic only | Uniforms x3, Ghost Sheet, Malfunction Emote, Color Switcher, Xmas Tree skin, Freddle Buddy, Fredbear Plush, VIP crown part, Freddle Treat, Jumpscare Teammates, Jumpscare Lobby |
| **C** Convenience | saves time or space | Cupcake Companion, Glamrock Freddy set-down, Role Reroll, Skip Next and Skip All Rewards, CR packs |
| **G** Gear (power) | changes how hard play is | Temu Flashlight, Taser Turret, Infinite Taser, Motion Radar, Bigger Backpack, +1 and +3 Taser Charges |
| **R** Second chance | revives | Second Shift, Team Revive (75, 40, 55), Revive as Golden Freddy |
| **D** Donation | buys nothing | Tips 5, 25, 100, 500, 1000 |

## s3 Item by item: Classic, Story, Backstage, and what changes
"Keep" = unchanged. Story and Backstage rules start from `04-systems/04-currencies-and-robux.md` s3 and add the "Story rule" and fairness notes. Items marked **NEW ROW** were missing from the plan's table (the Night 4 items from live u116, added to the plan today).

**Game passes**
| Item (live price) | Tier | Classic | Story rule | Backstage rule | Change and why |
|---|---|---|---|---|---|
| VIP bundle 199 | S+C | keep | all cosmetics; 1 free Cupcake per location visit; **new: a "Thanks" line on the credits wall** | cosmetics + 1 Cupcake per run | Cheap to add the credits-wall tag. Keep as the "starter supporter" anchor. |
| Color Switcher 49 | S | keep | keep (clue rim light keeps its warm colour so hints read) | keep | none |
| Permanent Glamrock Freddy 199 | C | 1 free set-down per run | 1 set-down per **location visit**; slows (2 s) the amalgam and Toby's animatronic, never stops them | 1 defender per run | The set-down is a novelty, not power: keep. Add a **limited-time "Glamrock skin" for CR** to give it a second job. |
| Bigger Backpack 149 | G | +2 slots | +2 slots; **stacks with the Bigger Bag upgrade up to +3 total** (cap) | +2 slots | In Story, carry slots are the main "pressure valve". Cap the total at +3 so a paid +2 plus a bought +2 is +3, not +4. |
| Uniforms x3 (99), Ghost Sheet 79, Malfunction Emote 49 | S | keep | keep | keep | Offer a **"Complete Uniform Set" bundle 249 (P)** (three uniforms for 22% off) in FEATURED. |
| Cupcake Companion 50 | C | reusable cupcake per night | per location visit | per run | keep |
| Temu Flashlight 89 | G | keep (brighter, longer battery) | same brightness and range; **battery bonus is 1.5x, not 2.5x** (in Story the battery is a shop item, so a limitless one would remove a sink); Toby's animatronic flinch 0.7 s | keep | The only nerf, and only in Story. Dashboard text updated. Existing owners keep Classic as is. |
| Taser Turret 149 | G | keep (van-roof turret, 4 s stun, 9 s between shots) | guards the parking lot only (the safe run to the van); in the Ch7 phase C it zaps Toby's animatronic for a 2 s flinch while the crew starts the van; **never active inside a location** | 1 free turret at the base | Keeps its value, cannot trivialize sneaking. |
| Infinite Taser 99 | G | keep (1 shot per 15 s) | same; amalgam shudders 0.5 s; Toby's animatronic flinches 2 s | same | keep |
| Motion Radar 129 (**NEW ROW**) | G | keep (held pulse radar, live u116) | **"Radar I":** shows direction of nearby roamers only; the Story upgrade **Van Radar ($600)** upgrades it to range and count ("Radar II"). So paying buys the early version, free players reach the same ceiling | keep | Pay to start, earn the ceiling. |
| Fredbear Plush 39 (**NEW ROW**) | S | keep (squeak, throw) | keep, but a thrown plush never counts as noise lure in Story chapters with Springtrap (avoids a trivial lure); squeak is silent to AI | keep | cosmetic stays cosmetic |
| Freddle Buddy 79 (**NEW ROW**) | S | keep | keep; wanders in every location; **hidden during cutscenes, the chase and the Ch7 escape** | keep | |
| Night 4 Supporter Pack 249 (**NEW ROW**) | S | keep (Buddy + Plush + Haunted Lantern skin + title + 500 CR) | the pack's cosmetics work; its 500 CR is lobby CR | keep | Template for **Act Supporter Packs** (`14` s4). |
| Xmas Tree flashlight skin 49 (**NEW ROW**) | S | keep | keep | keep | seasonal re-sale each December |
| Retired: Master Keycard, All Beams, Red, Green, Purple, Gold Beam | | off sale (u135, u137) | none | none | Owners keep the Color Switcher and the Beloved title. Plan docs updated today. |

**Developer products**
| Item (live price) | Tier | Classic | Story | Backstage | Change |
|---|---|---|---|---|---|
| CR packs 29 / 99 / 299 (300 / 1,100 / 3,600 CR) | C | keep | lobby CR only, never Story cash | lobby CR | **Watch the CR faucet** (s5): Story and Backstage now pay CR, which can undercut packs. |
| Second Shift 25 | R | revive yourself, once a night | revive yourself where you fell with your bag | revive yourself, **counts toward the cap of 3 per run** | Add **Revive Pack** (`14` s2). |
| Team Revive 75 / 40 / 55 | R | revive the crew | revive the whole crew at the restart screen | revive the crew; **each revived player spends 1 of their 3** | keep prices; see `14` s2 for cap UI |
| Revive as Golden Freddy 149 | R/fun | keep | keep; never in the chase, the Ch7 escape or solo; back as yourself in the van | allowed, counts toward the 3, rule question for Harry (`14` s5) | Highest grosser: protect and deepen (`14` s3). |
| +1 / +3 Taser Charges 15 / 35 | G | keep | charges refill free at the van between locations; the product tops up mid-location, max 5 | same | keep |
| Fake Jumpscare Teammates 25 | S | keep | not during cutscenes, the chase, the Ch7 escape | keep | keep |
| Jumpscare Lobby 49 | S | lobby only | n/a | n/a | keep |
| Skip Next 25 / Skip All Rewards 99 | C | lobby | n/a | n/a | Skip All at 99 is steep for what it does; **test 49 (P)** in a one-week price test (`15` s6). |
| Role Reroll 199 | C | keep | n/a (roles are Classic) | n/a | 199 is high for a new 3 roles with a free daily reroll; **test 99 (P)**. |
| Freddle Treat 10 (**NEW ROW**) | S | keep | keep (fun, pops by the buyer) | keep | impulse item, keep |
| Tips 5 / 25 / 100 / 500 / 1,000 | D | keep | n/a (lobby jar) | n/a | Add the **credits wall** (a name on Act credits) for the 500 and 1,000 tips. |
| "Battery Pack" (live u116 mention, **price and id not in the table: Jason to confirm**) | C | ? | ? | ? | flagged in the audit (`17` F3). |

## s4 Classic (Night Shift): what changes
Classic is Jason's game and keeps working as today. Brady asked only that the existing pay-to-win-ish items be reworked as a general matter, so the Classic changes are small, and each needs Jason's OK:
1. **Pure run flag and fair boards** (s1 rule 4, task M-06).
2. **Gear shown honestly:** every Gear item card in SHOP.EXE gets a small "GEAR" tag and a one-line per-mode summary (the mode chips from `09-ui-lobby-and-shop.md` s0).
3. **Revives:** keep Second Shift once per night; add the **Revive Pack** and token bank (`14` s2). A revived player carries a "Revived by Name" kudos when a teammate bought the Team Revive.
4. **Night Shift Rookie Pack (P, 99 R$):** a one-time starter bundle shown as the FEATURED card **after the player's first cleared night** (never on first load): Color Switcher + 1 Freddle Treat + 500 CR. Roblox-friendly: content first, offer later.
5. No new power. Seasonal cosmetics and Act packs (`14`) are the new revenue, not Classic Gear.

## s5 The CR faucet and sink (so packs stay worth buying)
CR comes from Classic runs (today), Story chapter clears (150 CR each, 500 on Act 1 end), Backstage survival (suggestion 15 CR a minute after 5, max 600). Act 1 alone pays 7 x 150 + 500 = **1,550 CR**, about 140 R$ of CR packs. That is deliberate (engagement first) but it can empty the CR sinks and weaken pack sales.
- **Sinks to add (P):** a weekly **Rotating Wardrobe** of 3 cosmetics for CR (never Robux-only, so CR has value); CR-priced **notebook covers, flashlight skins, walkie skins, van stickers** (Robux versions exist as premium variants); the existing Cupcake (1,000 CR), items and perks.
- **Check monthly:** average CR balance of players with 5+ sessions. If the median passes 5,000 CR with nothing to buy, add sinks before cutting faucets.
- **Rule:** CR never buys a revive or Gear that Robux sells. This keeps Robux revives from being undercut and keeps Gear from becoming free through grinding.

## s6 Lobby shop and store layout
Extends `09-ui-lobby-and-shop.md` s4 (do not duplicate; this file changes the tab list). Two surfaces: **in-game SHOP.EXE** and the **Roblox store page** (the experience's Store tab).
**SHOP.EXE tabs (proposal; left column on PC, top row on phone):**
| Tab | Sells | Notes |
|---|---|---|
| FEATURED | 3 rotating cards: the current Supporter Pack, a CR cosmetic, a seasonal item; the Rookie Pack after first clear | pinned VIP bundle; never more than one pop-up per session |
| **REVIVES** (new) | Second Shift, Revive Pack, Team Revive, Golden Freddy, and the player's **token count** | the best sellers get their own tab, reachable from every death screen and the lobby; shows "works in all 3 modes" chips and Backstage's "3 per run" |
| PASSES | every pass, grouped Expression / Convenience / Gear, each with mode chips | Gear cards carry the GEAR tag |
| COSMETICS | outfits, skins, notebook covers, walkie and van skins, emotes; filters by mode and act | CR and R$ prices side by side where both exist |
| CREDITS | Pocket Change, Paycheck, Overtime | |
| SEASON (Phase 4) | the season pass track | |
| NIGHT SHIFT ITEMS, BEAMS | as today | |
**Roblox store page order (by expected revenue, top first):** Revive as Golden Freddy, Team Revive 75, Second Shift 25, Revive Pack, Supporter Pack, VIP bundle, Paycheck, Complete Uniform Set, Bigger Backpack. Each item gets its icon, a one-line truthful description, and its per-mode behaviour.

## s7 Build tasks (all proposals; sizes as `06-build-order.md`)
| Id | Task | Size | Needs |
|---|---|---|---|
| M-01 | `PassBridge` rows for the 6 Night 4 items, Motion Radar "Radar I", Bigger Backpack cap, Temu Story battery 1.5x | S | `04-systems/04-currencies-and-robux.md` |
| M-02 | Update every dashboard description to list the 3 modes (after Story and Backstage ship) | S | Jason or Brady |
| M-03 | Revive tokens, Revive Pack, REVIVES tab, per-run revive counter (Backstage) | M | `14` s2 |
| M-04 | Rookie Pack and Complete Uniform Set | S | Jason |
| M-05 | Rotating Wardrobe, CR cosmetics sinks | M | art sheet FC-06 |
| M-06 | Pure run flag and fair boards | S | Jason |
| M-07 | Price tests (Golden Freddy, Skip All, Role Reroll) | S | `15` s6 |
| M-08 | Purchase analytics (`14` s8) | S | |

# Currencies across the three modes, and Robux items in every mode

> **Partly out of date (21 Dec 2026).** The rule "every Robux item works in every mode" is replaced: the seven power passes and all saved one-use items work in Classic only, and are not sold any more once the update is published. Looks, pranks and revives still work in every mode. Do not build the Story and Backstage columns of s3 for the power items. See [`CONFLICTS_ACROSS_MODES.md`](../../systems/monetization/CONFLICTS_ACROSS_MODES.md). Jason's Claude now owns monetization, Endless included.

> **Brady's rule, 20 Dec 2026 (supersedes the earlier defaults Q18 and Q27):** each mode keeps its own money and items; only Robux purchases (game passes and developer products) carry to **all** modes, and each one must do something meaningful in each mode so no purchase feels wasted. Robux items work in Story unless they would completely break it. Live list of Robux items: `quindejason/fnaf-company` `STATE.md` "Roblox store items" (checked 20 Dec 2026).

> **Added 20 Dec 2026 (audit):** the Robux rework (tiers, fairness rules, per-item changes, the 3-revives-per-run Backstage cap, new revive packs and Story products) is in `../13-monetization-rework.md` and `../14-story-and-backstage-monetization.md`; this file stays the per-mode behaviour table. The live Night 4 items missing from the first version of this table (Fredbear Plush, Freddle Buddy, Night 4 Supporter Pack, Motion Radar, Xmas Tree skin, Freddle Treat) are added below.

## s1 The three money pots (never mixed)
| Pot | Name on screen | Lives in | Starts at | Earned by | Spent on | Carries to |
|---|---|---|---|---|---|---|
| **Lobby credits** | **CR** (the live game's credits, gold coin icon) | the player's account (`Account_v1` / the live CR ledger) | what the player already has | playing Classic (as today); **completing Story chapters** (150 CR per first clear, every crew member present); **long survival in Backstage** (by time survived, s2); Robux CR packs (Pocket Change, Paycheck, Overtime) | Classic run items (SUPPLY / NightShop), cosmetics, roles, everything the lobby sells for credits | Lobby and Classic only |
| **Story cash** | **$** (green, a dollar-bill icon, so kids never confuse it with CR) | the **save file** (`StorySave_v1`, `cash` field), shared by everyone playing that save at that moment | **$0** on every new save | selling valuables in Story | Story upgrades and supplies (`03-economy.md` s3) | **nowhere**: not to another save, not to a friend's save (a guest uses the host's save and the host's cash), not to the lobby, never bought with Robux |
| **Backstage run money** | Harry names it (draft: scrap) | the current run only | 0 every run | Harry's design | turrets, barricades, upgrades during the run | **nowhere**: everything resets each run |

**Story items too live in the save:** upgrades, the van's supply shelf (bought consumables) and key items belong to the save file. A guest's bag empties into the van when they leave; nothing bought in Story goes home with them.

**Backstage (Harry owns the details):** Brady, 20 Dec 2026: money and everything reset every run; only cosmetics, game passes and Robux items persist. Harry's mode has no notes in either repo yet (checked 20 Dec 2026: nothing under `games/fnaf-company/` or `quindejason/fnaf-company` except our outline), so `../02-mode2-backrooms-outline.md` is aligned to this rule and Harry fills in the rest.

## s2 How each mode pays lobby credits (draft numbers, Q38)
| Mode | Pays CR for | Draft amount |
|---|---|---|
| Classic | as today (deposits, quotas, streaks, the live ledger) | unchanged |
| Story | first clear of each chapter, per crew member present; Act 1 complete bonus | 150 CR per chapter; +500 CR at Act 1 complete |
| Backstage | time survived in a run (Brady: "long survival times") | Harry's call; suggestion: 0 for the first 5 minutes, then 15 CR per minute survived, capped at 600 CR per run, so a strong run pays like a good Classic night |
All CR grants go through the live safe ledger (`ServerStorage.CreditGrant`), never a direct write.

## s3 Every Robux item in every mode
"Story" covers every act. "Backstage" lines are suggestions for Harry. Set-piece rule: in the Ch6 chase and the Ch7 escape (`../03-story/06-chase-set-piece.md`, `07-act1-finale.md`) an item works but cannot skip the set piece (column notes).

**Game passes**
| Pass | Classic (today) | Story | Backstage (suggestion) |
|---|---|---|---|
| ~~Master Keycard 199 R$~~ | **Retired (Brady, 20 Dec 2026; live u137 the same day):** every Classic night is open to everyone and the pass is off sale; owners keep the Beloved title; no Story or Backstage job | | |
| VIP bundle 199 R$ | crown, Color Switcher, Freddle Buddy, Christmas flashlight skin, 1 free Chica's Cupcake per run | all cosmetics apply; 1 free Cupcake per location visit | same: cosmetics + 1 free Cupcake per run |
| Flashlight Color Switcher 49 R$ (and retired beam passes) | beam colour | beam colour (clue rim light keeps its own warm colour so hints still read) | beam colour |
| Permanent Glamrock Freddy 199 R$ (and the 59 R$ figure product) | 1 free Glamrock Freddy set-down per run | 1 free set-down per **location visit**; he knocks out an animatronic for 5 s as in Classic. In the two set pieces he cannot stop the amalgam or Toby's animatronic; he slows them for 2 s | 1 free set-down per run: a temporary defender at the base |
| Bigger Backpack 149 R$ | +2 carry slots | +2 carry slots (stacks with the Story Bigger Bag upgrade) | +2 carry slots |
| Uniforms, Ghost Sheet, Malfunction emote | cosmetic | cosmetic (your avatar is Sam's crew member, so any outfit fits) | cosmetic |
| Cupcake Companion 50 R$ | reusable Cupcake every night | reusable Cupcake every location visit | reusable Cupcake every run |
| Temu Flashlight 89 R$ | brighter, farther, wider beam, 2.5x battery | same; it also makes Toby's animatronic flinch in 0.7 s instead of 1 s | same |
| Taser Turret 149 R$ | van-roof turret zaps animatronics within 34 studs | the parked van's roof turret guards the parking lot: a safe run back to the van, which is where the Story checkpoint is anyway. Ch7 phase C: it zaps Toby's animatronic (2 s flinch) while the crew starts the van | one free turret placed at the base |
| Infinite Taser 99 R$ | taser that never runs out, 1 shot / 15 s | same, on every Story animatronic; the amalgam only shudders (0.5 s), Toby's animatronic flinches 2 s | same |
| Fredbear Plush 39 R$ (live u116) | held plush: tap squeaks, hold throws | same; the squeak is silent to AI in Story | same |
| Freddle Buddy 79 R$ (live u116) | pet Freddle that wanders in a ring round you, carries, gives a dim light | same; hidden in cutscenes, the chase and the Ch7 escape | same |
| Night 4 Supporter Pack 249 R$ (live u116) | Buddy + Plush + Haunted Lantern skin + title + 500 CR | cosmetics work; the 500 CR is lobby CR | same |
| Motion Radar 129 R$ (live u116) | held radar, pulses to show nearby threats | "Radar I": direction only; the Story upgrade Van Radar ($600) adds range and count | same |
| Xmas Tree flashlight skin 49 R$ (live u116) | skin | skin | skin |

**Developer products**
| Product | Classic (today) | Story | Backstage (suggestion) |
|---|---|---|---|
| CR packs (29 / 99 / 299 R$) | lobby credits | lobby credits (never Story cash) | lobby credits |
| Second Shift 25 R$ | revive yourself | revive yourself where you fell, keeping your bag (`02-save-and-scaling.md` s6) | revive yourself; **max 3 revives per player per run**, counted across Second Shift, Team Revive and Golden Freddy |
| Team Revive 75 / 40 / 55 R$ | revive the crew | on the "Restart from last checkpoint?" screen: revive the whole crew where they fell, keeping bags | revive the crew; each revived player spends 1 of their 3 |
| Revive as Golden Freddy 149 R$ | come back as a player-controlled Golden Freddy | same: hunt your friends as Golden Freddy until the crew leaves the location, then you are back to normal in the van (s4) | allowed, counts toward the **3 revives per player per run** (Brady, 20 Dec 2026); hunter or ally is Harry's call (`../14-story-and-backstage-monetization.md` s5) |
| +1 / +3 Taser Charges | taser charges | taser charges | taser charges |
| Freddle Treat 10 R$ (live u116) | a Freddle pops up by the buyer and eats a cupcake | same | same |
| Jumpscare Teammates (Freddy mask) 25 R$ | prank | prank works in Story too, but not during cutscenes, the chase or the Ch7 escape | prank |
| Jumpscare Lobby, Skip rewards, Role Reroll, tips | lobby only | (lobby purchases, used at once; nothing to carry) | |

## s4 Golden Freddy in Story (Brady, 20 Dec 2026)
- Bought on the death screen when you die while friends are still alive (REVIVE.EXE, the live product). You come back as Golden Freddy with the Classic rules (walk 16, grab, finish).
- He hunts the living crew. He cannot pick up clues or valuables, cannot open the van, and is invisible to story triggers.
- **When the crew finishes and drives off** (C3 or C3b) while you are Golden Freddy, you respawn as yourself **inside the van** after they escape. Same if the crew leaves by dying out and restarting from the checkpoint.
- Not offered in the Ch6 chase or the Ch7 escape (he would break the set piece); the death screen hides the button there.
- Solo players never see it (there is nobody to hunt).

## s5 Backstage revive cap, in one place (Brady, 20 Dec 2026)
Every Robux revive (Second Shift, Team Revive, Golden Freddy) is limited to **3 per player per run** so nobody can pay to keep going forward. The counter, the UI, the "only offer what can be delivered" rule and anti-cheese options are in `../14-story-and-backstage-monetization.md` s5. Revive tokens (a bank of up to 5 bought in packs, `14` s2) are not used up by the cap; they only stay unspent.

# Build-readiness audit of the whole FNAF rework plan (20 Dec 2026)

> Brady asked (20 Dec 2026) for an audit of the whole plan so an uninformed Claude can build every chapter, system, map, enemy behaviour, UI screen and asset, with gaps and inconsistencies listed and filled. Method: read every file in `plan/` against the **live game notes** in `quindejason/fnaf-company` (`STATE.md` Robux table and Story log, `systems/night4_cosmetics/README.md`, and Stark's Claude's Story setup and audit `systems/story_mode/README.md`, `audit/P0-03-audit.md`, checked 20 Dec 2026). Each finding has a severity (High blocks a build or the money; Med causes rework; Low is polish), where it is fixed, and a status.

## s1 Verdict by area
| Area | Ready to build? | Why |
|---|---|---|
| Story narrative, chapters, cutscenes, easter eggs, notebook | **Yes** (strong) | beats, lines, clue placement, set pieces and rewards are written; the new `18-chapter-build-cards.md` adds ids, hints, roster numbers and acceptance checks |
| Maps | **Yes after one survey** | the four live maps are copied into the Story place and audited; the card file maps each clue to a real room; Night 3 needs a room survey and hide spots (F7) |
| Animatronic behaviour | **Yes** | live constants are now cited per chapter with Story start values (`18`); tuning needs playtests |
| Systems (save, scaling, van, GPS, shop) | **Yes** | written in detail; two docs updated for the decisions already made in Studio (F6, F12) |
| UI screens | **Yes** | `09-ui-lobby-and-shop.md` covers every screen; shop tabs updated in `13` s6 |
| Monetization | **Was missing, now specified** | `13`, `14`, `15`, `16` (new today) |
| Backstage | **Placeholder by design** | Harry has written no notes in either repo (checked 20 Dec 2026); `02-mode2-backrooms-outline.md` now has a "rules known so far" ledger and 5 new questions for Harry |
| Voices, art sheets | **Yes** | decided (text first, 15 spoken lines; sheets FC-01 to FC-10) |

## s2 Findings and fixes
| # | Sev | Finding (evidence) | Fix, where | Status |
|---|---|---|---|---|
| F1 | High | The plan's Robux table (`04-systems/04-currencies-and-robux.md` s3) **omitted six live items**: Fredbear Plush 39, Freddle Buddy 79, Night 4 Supporter Pack 249, Motion Radar 129, Xmas Tree skin 49 (passes) and Freddle Treat 10 (product), all created 18 Dec (live `systems/night4_cosmetics`). | Added to `04-systems/04-currencies-and-robux.md` s3 and `13` s3 with per-mode rules | **fixed** |
| F2 | High | The plan said the Master Keycard "will be removed"; the live game **retired it in u137 on 20 Dec** (every night open, off sale, `NightAccess.ALL_OPEN`). `games/fnaf-company/TODO.md` and `STATE.md` still list it as open. | TODO and STATE notes updated; plan text says "retired" | **fixed** |
| F3 | Med | The live notes mention a **"Battery Pack"** item (u116) with no price or id in the Robux table. | Listed in `13` s3 as "Jason to confirm"; question Q47 | open (Jason) |
| F4 | High | **No rule for revives in Backstage** (Brady: max 3 per player per run) and no per-run counter, UI or anti-cheese guard. | `14` s5; `02-mode2-backrooms-outline.md` ledger; questions for Harry | **specified** |
| F5 | High | **No revenue model, KPIs, growth plan or research.** | `12`, `15`, `16` | **written** |
| F6 | High | **The plan and the live decisions disagree on setup.** `11-live-and-dev-workflow.md` and P0-00 assume a private dev copy of the whole game and Packages (P0-04); Stark's Claude **already created a Story place (id 99397693698781) inside the live universe**, copied the four maps into `ServerStorage.StoryMaps` (not Packages, so live places stay untouched) and did the P0-03 audit. Consequence for money: **passes and products belong to the universe**, so every Robux item works in the Story place for real (a private copy would fake them). Each place still needs its own `ProcessReceipt` for the products it sells. | Status notes added to `06-build-order.md` (P0-00, P0-03, P0-04, P2-01), `05-technical.md` s7 and `11-live-and-dev-workflow.md`; `18` G1 | **fixed in docs** (Brady or Jason may still prefer the private copy; it is one decision, Q45) |
| F7 | High | **Night 3 has no `HideSpots` (0) and no named rooms** (live audit). Ch3's "hide" and Springtrap rules assume hiding. | `18` Ch3 card: add 6 story-layer hide spots and a room survey task (P0-03b) | **specified** |
| F8 | Med | **Night 2 also contains Mangle** (ceiling crawler, `MangleBrain`) and a Foxy cage; the Ch2 roster lists Toy Bonnie, Balloon Boy, Foxy only. Night 2 has **no `MapReachable`**. | `18` Ch2 card: Mangle inactive in Ch2 (default), reserved for Act 2 or Backstage; add a reach check task | **specified** (Q46) |
| F9 | Med | **Night 1's map already has a `Saferoom` room** among its 16 rooms; Ch5 plans a hidden Safe Room built as a story layer. | `18` Ch5 card: first inspect `Saferoom` in the P0-03b survey; reuse it if it fits (a locked room behind a poster wall), else build the layer as planned | **open (audit)** |
| F10 | Med | **Night 4 has no "study"** (Ch4 clue 1). Rooms are foyer, den, garage, hall, playroom, kids' rooms and master; the markers include `ChildBed_Closet`. | `18` Ch4 card maps clue 1 to the den (story-layer desk) | **specified** |
| F11 | High | **Movement speeds disagree.** Nights 1 to 3: walk 11, sprint 17. Night 4: walk 14, sprint 21, crouch 5. Story uses Night 4's numbers (Stark). The chase doc fixes the player at **24 studs/s**; brain speeds in Nights 1 to 3 were tuned against 11/17. | `18` G2: all Story speeds are specified in studs per second against 14/21; the chase's 24 is an explicit forced-sprint override (not the sprint speed); Foxy's charge is 26 as in Night 4 | **specified** |
| F12 | Med | **Credits ledger reach.** The `CreditGrant` BindableFunction exists **only in the Lobby**; Night 4's items write directly. The plan's "CR only through the ledger" cannot be followed in the Story place as written. | `18` G3: the Story place gets a `StoryCreditGrant` module that writes the same `CreditGrants_v1` ledger with an idempotent receipt key; Jason reviews it | **specified** |
| F13 | Med | **No hint text per clue.** The hint ladder (75, 150, 225 s) is defined, the lines are not. | three lines per clue in `18` | **filled** |
| F14 | Med | **No stable ids** for clues, triggers, hide spots, valuables, beats. | naming scheme and per-chapter lists in `18` | **filled** |
| F15 | Med | **No per-chapter acceptance checks**; only a generic checklist in `05-technical.md` s10. | per-chapter checks in `18` | **filled** |
| F16 | Med | **No animatronic parameters** in the plan. The live audit lists exact constants per brain. | per-chapter roster tables with live constants, `AIProfile` overrides and tuning start values (all (P)) | **filled** |
| F17 | Med | **Catch model for Story is unstated.** Classic uses health and swipe damage (Freddy and Springtrap 55, Bonnie and Toy Bonnie 35; one hit kills on hard) with a 3 s shield; Story talks of "caught" and death. | `18` G4: Story Normal = Classic Normal damage and shield; Ch1 reduced; Brave = Classic Hard | **specified** |
| F18 | Med | **Economy conflict:** the Ch-unique antique ($150, once per save) is inside the first-visit budgets, but the restock cap (60% of the budget) would let a revisit "re-earn" it, and the revisit estimates in `03-economy.md` s7 ($205 for Night 3, $250 for Night 4) include it. Ch1 would be $30 of loose items plus a $150 antique. | recommended fix in `18` G5 (Q44): the antique never restocks, Ch1 has no antique, restock cap applies to the rest and is raised to 90%; recompute | **open (Brady)** |
| F19 | Med | **CR faucet vs pack sales** (Story pays 1,550 CR for Act 1 about 140 R$ of packs). | `13` s5 | **specified** |
| F20 | Low | **Store page, icon, thumbnails, maturity questionnaire** not specified. | `16` s4 | **filled** |
| F21 | Med | **Accessibility** not specified (subtitles for sound cues, flashing light limits in the chase and jumpscares, camera sway toggle, colour-blind-safe clue glint, hold-to-run alternatives). | `18` G6 | **filled** |
| F22 | Med | **Revenue analytics** missing (purchase and prompt events). | `14` s8 | **filled** |
| F23 | Low | **Asset specs** list models but not budgets (triangles, textures, names, scale). | `18` G7 | **filled** |
| F24 | Low | **Device and test matrix** missing beyond "phone first". | `18` G8 | **filled** |
| F25 | Low | Plan's Ch7 and chase docs are detailed but have no acceptance checks. | `18` Ch6 and Ch7 cards | **filled** |
| F26 | Med | **Revive purchase surfaces must never offer an undeliverable revive** (chase, escape, Backstage at 3). The plan says hidden; nothing says how the server enforces it. | `14` s2 and `13` s1 rule 6: `PassBridge:canDeliver(player, product)` checked on prompt and on receipt | **specified** |
| F27 | Low | **`OPEN-QUESTIONS.md` rows Q18 and Q27 still show superseded default text** (the Answer column is correct). | Left as history; the Answer column rules | note |
| F28 | Low | `06-build-order.md` P5-05 points to a file that does not exist yet (`03-story/10-act2-chapters.md`). | intentional placeholder, now stated | note |
| F29 | Med | **Roblox purchase policy details:** product handlers per place, idempotency, and `NotProcessedYet`. | `14` s8 | **filled** |
| F30 | Low | **Backstage's Golden Freddy** meaning unresolved (hunter or ally). | question to Harry (Q-H13) | open (Harry) |

## s3 What a Claude with zero background should read, in order
1. `INDEX-BY-TASK.md` (task to file), this file's s1, then `STEP-BY-STEP.md`.
2. For a chapter: `03-story/01-chapters.md` (the beats) then **`18-chapter-build-cards.md`** (ids, numbers, acceptance) then the live `systems/story_mode/README.md` and `audit/P0-03-audit.md` (what exists in Studio).
3. For anything paid: `13`, `14` (rules), `04-systems/04-currencies-and-robux.md` (per-mode table).
4. For growth and money questions: `12`, `15`, `16`.

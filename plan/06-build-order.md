> **Moved from the private plan (21 Dec 2026).** Links to `03-story/`, `07-art...`, `08-lore...`, `09`-`10`, `12`-`18`, `OPEN-QUESTIONS.md` and `04-systems/03-04` point to files held back in the private repo `bradyf81/the-awakening` (`games/fnaf-company/plan/`) because this repo is public (story, art, prices). Brady can open them; story twists here are generalised.

# Build order (phases, task ids, sizes)

> Proposal, 20 Dec 2026. Sizes: **S** = under one Claude Studio session, **M** = 1 to 2 sessions, **L** = 3 to 5, **XL** = 6+. Claim each task in `../CLAIMS.md` before starting (repo `CLAUDE.md`, Don't overlap). Ship in releases so the game gets better every week, instead of one huge drop.

> **Status notes, 20 Dec 2026 (audit `17-build-readiness-audit.md` F6):** Stark's Claude already did **P0-03** (live `systems/story_mode/audit/P0-03-audit.md`) and created the **Story place** (id 99397693698781, inside the live universe, not published), so P2-01's place exists; the four maps are copied into `ServerStorage.StoryMaps` instead of **Packages**, so **P0-04 is replaced by "port live map fixes to the Story copies by hand"**. P0-00 (a private dev copy of the whole game) is **optional**; the Story place already keeps unfinished work away from live. Passes and products work in the Story place for real (same universe). Keep P0-03b (a short per-chapter room survey, `18-chapter-build-cards.md`).

## Phase 0: decisions and audit (before any building)
| Id | Task | Size | Notes |
|---|---|---|---|
| P0-01 | Brady answers the questions in `OPEN-QUESTIONS.md` | S | **done 20 Dec 2026** (all but Q40) |
| P0-02 | Jason (owner) reads and OKs the plan | S | message in `../MESSAGES.md` |
| P0-00 | **Set up the private dev copy of the game** (backups, dev experience, place ids per copy, Packages, flags) so live updates continue | M | `11-live-and-dev-workflow.md` s2; Jason's OK first |
| P0-03 | **Studio audit** of Night 1 to 4: rooms, animatronic rosters, existing scripts (AI, terminal, ledger, crouch, health, van), screenshots into `../art/maps/`; write `../GAME_GUIDE.md` s3 and s4 | M | fixes the s0 table in `03-story/01-chapters.md` |
| P0-04 | Turn each Night map into a Package | S | `05-technical.md` s7 |
| P0-05 | `AIProfile` layer in the existing AI scripts | M | `05-technical.md` s6 |

## Phase 1: first 10 seconds and the lobby (release R1, ship first)
The fastest win for the numbers Brady named. Can ship before Story exists: Sam's van sits in the lobby with "MISSING" and "Coming soon", which also builds curiosity and notification opt-ins.
| Id | Task | Size |
|---|---|---|
| P1-01 | Opening hook set and `HookController`, C0 | M |
| P1-02 | Dark walkie loading screen in ReplicatedFirst | S |
| P1-03 | `ModeSelect`: three entrances, party zones, Play menu, last-played card | M |
| P1-06 | Onboarding funnel events | S |
| P1-07 | UI rework part 1: top bar, PLAY.EXE, zone cards, SHOP.EXE tabs with mode chips (`09-ui-lobby-and-shop.md` UI-01 to UI-03) | M |
| P1-08 | Currency split in the lobby: CR display rules; Backstage CR-by-survival hook for Harry (`04-systems/04-currencies-and-robux.md`) | S |
Until Story ships, the hook's lobby card says "Play Night Shift" and "Story: coming soon (get notified)".

## Phase 2: Story core and Chapter 1 (release R2, Story beta with Ch1)
| Id | Task | Size |
|---|---|---|
| P2-01 | Story place, reserved servers, teleport with van loading GUI, Join friend (MemoryStore) | M |
| P2-02 | `SaveService` with ProfileStore: Account_v1 fields + StorySave_v1, slots screen in lobby | M |
| P2-03 | Van hub driving set, scenery loop (forest road first), radio, cork board | M |
| P2-04 | Terminal: SHOP.EXE and SELL.EXE on the existing terminal UI; shop list | S |
| P2-05 | `GPSMapUI` and location cards, GO vote | M |
| P2-06 | `CutsceneService` + C1, C2, C3, C3b, C4, C10 | M |
| P2-07 | `TravelService` + `LocationLoader` (package + story layers) | L |
| P2-08 | `MonologueUI`, `PromptUI` | M |
| P2-09 | `NotebookUI` (Now, Toby, Clues, Tapes, People) | M |
| P2-10 | `ClueService` + `HintDirector` | M |
| P2-11 | `LootService` (valuables, restock, sell, banking) + `ScalingService` | M |
| P2-12 | Death and checkpoint rules with the restart screen and Robux revives, Golden Freddy in Story (`04-systems/02-save-and-scaling.md` s6, `04-systems/04-currencies-and-robux.md` s4) | M |
| P2-15 | Every Robux pass and product wired into Story (`04-systems/04-currencies-and-robux.md` s3) | M |
| P2-16 | UI rework part 2: MISSING.EXE 3 slots, Story HUD, VAN-OS, results screens (`09-ui-lobby-and-shop.md` UI-04 to UI-10) | L |
| P2-17 | `VoiceService` with blips and text-to-speech placeholders (`10-voices.md` s4) | S |
| P2-13 | **Ch1 content**: story layer, clues, lines, Freddy tutorial behaviour, easter eggs E1 | M |
| P2-14 | Playtest Ch1 with kids-level testers; tune hints and Freddy | S |

## Phase 3: Chapters 2 to 4 (releases R3 to R5, one chapter per release)
| Id | Task | Size |
|---|---|---|
| P3-01 | Ch2 content + Balloon Boy alarm + Parts and Service with the withered four + E2 | M |
| P3-02 | Ch3 content + Springtrap silent-proof scene + walkie lure + E3 | M |
| P3-03 | Ch4 content + wardrobe clue + key + lights-out sneak-out + E4 | M |
| P3-04 | Scenery sets 2 and 3 (town street, bridge) | S |
| P3-05 | Upgrades that change play (Lockpicks rooms, Walkie Scanner, Van Radar, Van Horn) | M |
Releasing chapters one at a time gives players a reason to come back each week ("Chapter 3 is out" notification).

## Phase 4: revisits, the chase and the Act 1 finale (releases R6 and R6b, Act 1 complete)
| Id | Task | Size |
|---|---|---|
| P4-01 | Ch5 Safe Room layer, broken-open wall and dust mark, Golden Fredbear plush, E5 | M |
| P4-02 | Ch6 Wrecked layer, broken toy props, E6 | M |
| P4-03 | **The Understudy** amalgam: Blender model from existing animatronic parts, rig, crawl, roar, lunge, stuck-in-door animations | L |
| P4-04 | Chase corridor build + `ChaseService` (path, hazards, bumps, retries) | L |
| P4-05 | C5, C6, C7, C8, C9 | M |
| P4-06 | Act 1 rewards (badges, Faz-Talkie cosmetic, a finale cosmetic, CR through the ledger) | S |
| P4-07 | Ch7 story layers: the lit-up pizzeria ("Showtime" dressing: lights, streamers, crayon arrows, show bill), the Safe Room hatch, the **workshop** below (about 120 x 60 studs) and the service lift | M |
| P4-08 | **the finale animatronic:** concept sheet FC-10, Blender model (kid-sized endoskeleton, clothes, copied face), rig and animations (idle sway, walk, burst run, crawl, flinch, bow, wave, catch) | L |
| P4-09 | `FinaleBotBrain` + `FinaleService`: hunt by sound, bursts, opens hide spots, crawls vents, flashlight flinch, voice callouts; 3 phases with checkpoints (fuses and lift, pizzeria with Freddy and Bonnie, parking lot ignition hold) | L |
| P4-10 | C11, C12, C13, C14 (Act 1 end, county zoom-out on the GPS); optional: swap in the self-recorded Toby lines (`10-voices.md` s5) | M |
| P4-11 | Saga seeds: "over" on the real walkie lines, the Walkie log page, the E8 seed props (`03-story/03-easter-eggs.md` E8), `act` field in the save | S |

## Phase 5: polish and cross-mode (release R7)
| Id | Task | Size |
|---|---|---|
| P5-01 | Fazbear Archive collection screen in the lobby; collectibles in Classic | M |
| P5-02 | "Wrecked" night variant for Classic | M |
| P5-03 | Brave difficulty | S |
| P5-04 | Economy and scaling tuning from analytics | S |
| P5-05 | Act 2 "Remnant" chapter file (`03-story/10-act2-chapters.md`), written from `03-story/08-saga.md` s3 and the Act 1 analytics, then its own phases | M |

## Harry's track (parallel, from Phase 1)
| Id | Task | Size |
|---|---|---|
| H-01 | Answer `02-mode2-backrooms-outline.md` s4 and write `plan/mode2/` | S |
| H-02 | Backstage place, generation prototype | L |
| H-03 | Waves, base, turrets | XL |
| H-04 | Shared account data, CR ledger, lobby door hook-up | S |

## Rough size of Act 1
About 35 to 45 Claude Studio sessions for Phases 0 to 4 (not counting Harry's mode), plus Brady's time for ChatGPT art sheets and playtests.


## Money and growth tasks (added 20 Dec 2026: `13` to `16`)
| Id | Task | Size | Phase | Needs |
|---|---|---|---|---|
| G-01 | Create the 7 Roblox badges and wire `BadgeIds` (blocked since 3 Dec) | S | now | Jason |
| G-02 | Set up the update notification and the in-game opt-in | S | now | Jason |
| G-03 | List each release as an Experience Event | S | every release | publisher |
| G-04 | Send Creator Dashboard numbers (28 days) to Brady's Claude | S | now | Brady or Jason |
| G-05 | Group perk, Discord, share links, ID-verification check | S | now | Jason |
| G-06 | Icon and thumbnail set, trailer | M | before R1 | Brady, art sheets |
| M-01 | `PassBridge` rows for all live items incl. the six Night 4 items; Radar I; Backpack cap; Temu Story battery | S | with P2-15 | `13` s3 |
| M-02 | Update every dashboard description to list the 3 modes | S | at each mode launch | Jason or Brady |
| M-03 | Revive tokens, Revive Pack, REVIVES tab, per-run revive counter | M | R1 (tokens, tab), Backstage launch (counter) | `14` s2, s5 |
| M-04 | Rookie Pack, Complete Uniform Set | S | R1 or R2 | Jason |
| M-05 | Rotating Wardrobe and CR cosmetic sinks | M | R2 | art FC-06 |
| M-06 | Pure run flag and fair boards | S | R1 | Jason |
| M-07 | Price tests (Golden Freddy 99/149/199, Skip All, Role Reroll) | S | after R1 | `15` s6 |
| M-08 | Purchase analytics events and weekly review page | S | R1 | `14` s8 |
| M-09 | Story products: outfits, notebook covers, walkie skins, van paint, Act Supporter Pack | M | per act | `14` s4 |
| M-10 | Season pass "Case Files" (needs quests, tracks, 20-tier Season 1) | L | after Act 1 (R6) | `14` s6, Q48 |
| M-11 | Invite reward, party finder, crew titles, photo mode | M | R3 to R6 | `16` s5 |

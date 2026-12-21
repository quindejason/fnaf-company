# Plan progress and handoff

## Where it stands (20 Dec 2026, 03:45 ET; revision 2 below)
- Plan v1 written by Brady's Claude from Brady's spoken spec (thread "Plan FNAF Company story mode and rework"). Nothing built in Studio.
- Self-review done against Brady's spec (see below). Open items are in `OPEN-QUESTIONS.md`.
- **Next:** Brady answers Q1 to Q8; Jason answers Q25; Harry answers his 11 questions; then Phase 0 (`06-build-order.md`), starting with the Studio audit P0-03 (it fills in what Night 3 and Night 4 really are).

## Self-review against Brady's spec (20 Dec 2026)
| Brady asked for | Where | Verdict |
|---|---|---|
| Lobby and mode integration, cross-feed | `01-modes-and-lobby.md` | acceptable |
| Harry's mode outlined, questions, integration | `02-mode2-backrooms-outline.md` | acceptable (Harry fleshes out) |
| Story outline nights 1 to 4 plus revisits | `03-story/01-chapters.md` | revised after reading the live repo (real Night 3 and 4); room details need the Studio audit P0-03 |
| Protagonist, missing kid, antagonist pacing | `03-story/00-story-bible.md` | needs Brady (Q1 to Q6) |
| Clue chain per location, notebook, monologue | `01-chapters.md`, `02-notebook-and-monologue.md` | acceptable |
| Van, GPS map, travel cutscenes | `04-systems/01-van-and-gps.md`, `05-cutscenes.md` | acceptable |
| Host save, shared money, scaling | `04-systems/02-save-and-scaling.md` | acceptable |
| Economy numbers | `04-systems/03-economy.md` | acceptable as a draft, tune after playtests |
| Chase set piece | `03-story/06-chase-set-piece.md` | revised: segment lengths fixed to match timing (880 studs, about 37 s); stumble rule needs Brady (Q10) |
| First-join hook 15 to 20 s | `03-story/04-opening-hook.md` | acceptable |
| Technical plan, reuse of maps and AI | `05-technical.md` | acceptable; needs the audit to confirm script names |
| Build order with sizes | `06-build-order.md` | acceptable |
| Art and ChatGPT sheets | `07-art-and-chatgpt-sheets.md` | acceptable |
| FNAF lore research and nods | `08-lore-research.md`, `03-easter-eggs.md` | acceptable |
| Questions with defaults | `OPEN-QUESTIONS.md` | acceptable |

## Follow-up the same night (Brady, 20 Dec 2026, 03:14 ET)
- Found Jason's live repo `quindejason/fnaf-company` and corrected the plan to the real maps: Night 3 = Jason's FNAF 3 map with Springtrap (Ch3 Fazbear's Fright), Night 4 = FNAF 4 house with Fredbear, Chica, Foxy (Ch4 the old house); the year is left vague; Ch5's Safe Room is found broken open; Circus Baby's moves to Season 2.
- Copied Jason's MapAudit (clipping, z-fighting, misplaced props) to `tools/map-qa/` and both game folders; made it required before any build or placement (CLAUDE.md, README, START-HERE, KNOWLEDGE-INDEX, skills, lessons, Awakening OS 05 and 07).
- Added `STEP-BY-STEP.md` and linked the plan from CLAUDE.md, README, START-HERE, this folder's README and STATE.

## Revision 2: the saga and Toby's animatronic (Brady, 20 Dec 2026, 03:45 ET)
- Brady: Nights 1 to 4 plus the giant chase are only **Act 1** of a 3 or 4 act story; later acts add later FNAF maps; the Act 1 final animatronic is **Toby himself** turned into an animatronic, and the story continues after it.
- New: `03-story/07-act1-finale.md` (Ch7 "Where It Sleeps": the lit-up pizzeria, the workshop under the Safe Room, the curtain reveal, the 3-phase escape, the wave, the Act 1 end C14) and `03-story/08-saga.md` (Acts 2 Remnant, 3 Showtime, 4 Curtain Call, then Cases; the Understudy's arc; 15 seeds with payoffs; the Walkie log; the "over" tell).
- Updated: story bible (saga pitch, Toby, the Understudy copies voices, faces, minds; reveal ladder to C14), chapters (Ch7 row, "Cool Freddy" joke, "over" lines, s7 now points to the saga), notebook (Now lines, People card "Toby?", Walkie log), easter eggs (E8 saga seeds), hook ("over" on real lines), cutscenes (C9 now the lure; C11 to C14), economy (Ch7 $200, Act 1 total $2,570, Act 1 rewards, money across acts), GPS (county map), save (Ch7 phase checkpoints, `act` field), build order P4-07 to P4-11 and P5-05, STEP-BY-STEP, art (Toby's animatronic model, FC-10 prompt), technical (FinaleService, TobyBotBrain, WalkieLog), lore (canon per act), OPEN-QUESTIONS (Q2 and Q5 rewritten, new Q28 to Q35), summary and indexes. "Season" renamed "Act" everywhere.
- Self-review: Ch6 amalgam and Ch7 Toby are two different feelings (huge and run vs small, everywhere, family) and the amalgam is explained as a distraction; kid-safe (copied rubber face, no skin, no gore; Toby's body asleep and unhurt); every Act 1 walkie line checked for the "over" rule (hook 2 real + 1 fake, Ch3 fake, Ch5 real, C9 fake, C14 real); totals recomputed. Verdict: acceptable; Q28 (skin vs copied face) and Q30 (3 or 4 acts) need Brady.

## Revision 3: Brady's answers and new asks (20 Dec 2026, 04:30 ET)
- Currencies rewritten: three pots (lobby CR, Story cash per save from $0, Backstage per run), only Robux items cross modes and every one is useful in every mode: new `04-systems/04-currencies-and-robux.md`; economy, modes, Backstage outline and save file aligned. Harry has written nothing for Backstage yet (checked both repos), so the outline only states Brady's rule.
- Story: real FNAF setting after the games, with the Fazbear Legacy Tour explaining why the old places stand (Q36 default); real names everywhere, later acts at the real places; no upgrade vote; 3 slots; restart-from-checkpoint screen with Robux self and crew revives; Golden Freddy in Story; Blender, reuse existing assets.
- New: `03-story/09-reference-catalog.md` (about 70 references by source), `09-ui-lobby-and-shop.md` (full UI, lobby and shop plan, UI-01 to UI-10), `10-voices.md` (recommendation: Sam blips, Toby recorded once and the Understudy made from it, text-to-speech placeholders), economy s7 (why half the upgrades: replay looting is intended and viable).
- Build order: P1-07, P1-08, P2-15 to P2-17; P2-12 and P4-10 extended. OPEN-QUESTIONS: 9 rows marked answered, Q36 to Q40 added.
- Self-review: every Robux item in the live STATE (passes and products, 20 Dec 2026) has a row for Classic, Story and Backstage; replay numbers checked (Night 3 and 4 restock caps $205 and $250 match the "about $200 to $250 per revisit" claim; 5 or 6 revisits cover the $1,250 gap); FAZBEAR STAFFING now sits on the west strip, so the lobby plan says to place the new entrances beside it after the audit. Verdict: acceptable; Q36 to Q40 need Brady.

## Revision 4 (20 Dec 2026, 04:47 ET)
- Brady accepted every remaining default (all Brady rows in OPEN-QUESTIONS now decided, except Q40) and dropped the Classic quick wins (01-modes s4, P1-04, P1-05 removed).
- New `11-live-and-dev-workflow.md`: private dev copy of the game, Packages for shared parts, repo branches (main = live, rework = dev copy), flags with a live kill switch, weekly live updates, cutover-day steps with undo. Build step P0-00.
- Voices: no kid actor, so Story is mostly text; 15 spoken lines; Roblox text-to-speech at launch; a self-recorded, pitch-and-formant-shifted upgrade as a last-minute task; AI child voices not recommended (ElevenLabs bars child-like voices in its library).
- Master Keycard explained, with a simpler option B (shortcut door back to the van); Q40 open.

## Revision 5: audit, research, monetization and growth (Brady, 20 Dec 2026, evening)
- Brady asked for research on successful Roblox horror and co-op games, an audit of the whole plan, a monetization rework of the pay-to-win-ish passes, Story-specific monetization, Backstage revive rules (max 3 per player), a lobby shop layout, a revenue model for about $1,000 a week and a growth plan.
- New files: `12` research (sources inside), `13` rules and per-item rework, `14` Story and Backstage products, `15` revenue model, `16` growth plan, `17` audit (30 findings), `18` chapter build cards. Updated: `04-systems/04-currencies-and-robux.md` (six missing Night 4 items, Keycard retired, Backstage cap), `02-mode2-backrooms-outline.md` (known-rules ledger, Q-H12 to Q-H16), `06-build-order.md` (status notes, G and M tasks), `05-technical.md` s7, `11-live-and-dev-workflow.md`, `00-summary.md`, indexes, `OPEN-QUESTIONS.md` (Q41 to Q51), `../TODO.md`, `../STATE.md`.
- **Headline findings:** (1) Roblox ranks first-3-minute bounce, 28-day retention and co-play, so the hook, weekly releases and party features are growth work; (2) single events add about +7% CCU, a steady release stack matters more; (3) revives are the proven horror product, deepen with packs and recognition; (4) $1,000 a week needs about 600 to 1,000 peak CCU at ARPDAU 3 to 5 versus about 33 today, so staged milestones and retention gates; (5) paid ads do not pay back yet; (6) the plan missed six live Night 4 items, the live Keycard retirement and the live Story place and map-copy decision; (7) Night 3 has no hide spots and Night 2 has Mangle.
- **Self-review:** compared against Brady's asks (research, audit, monetization across all modes, Story-specific, Backstage cap of 3, revenue model, growth), the research and the existing plan; ten items found and fixed (see `17`); Brady's questions are Q41 to Q51.

## Decisions log (newest at the bottom)
- 20 Dec 2026, Brady (follow-up): copy the clipping fix to every game and require it before building; make the story plan easy to find and step by step.
- 20 Dec 2026, Brady (thread spec): three modes; Harry owns the Backrooms mode; Story uses the existing 4 maps and animatronics; van hub with terminal, notebook and GPS map; shared money per host save; more players = harder; frugal economy; valuables not scrap; clues via sticky notes, letters, cassette tapes; bottom-screen inner monologue; Night 1 = Freddy-only sneaking tutorial; van saves, death returns you to the van and loses unbanked loot; revisits with new keys and changed maps; amalgamation chase; 15 to 20 s first-join hook then the lobby.
- 20 Dec 2026, Brady (revision 2): Story is a multi-act saga (3 or 4 acts, default 4); Act 1 = Nights 1 to 4 + the giant chase + a finale where the last animatronic is Toby himself; the story continues after; later acts use later FNAF maps. Claude defaults: amalgam chase in Ch6, Toby finale in Ch7 under the first Freddy's; copied face, not skin (Q28); Toby's mind in the machine, body asleep in the Cradle (Q29).
- 20 Dec 2026, Brady (answers): currencies isolated per mode (lobby CR; Story cash in the save from 0; Backstage resets each run); Robux items in every mode and meaningful in each (supersedes Q18/Q27 defaults); setting = real FNAF, after the games, real names and many references; Understudy approved; no upgrade vote; 3 slots; restart-from-checkpoint with self and crew revives, revive as an animatronic, back to normal in the van when the crew escapes; Blender, reuse existing maps and animatronics. Asked for the UI, lobby and shop plan, a voices plan and the replay-economy answer.
- 20 Dec 2026, Brady: accepted all remaining defaults; dropped Classic quick wins; asked for a live/dev workflow (written); no kid voice actor: minimum voice, text first; asked what the Master Keycard does (Q40 open, options A/B).
- 20 Dec 2026, Brady: remove the Master Keycard pass entirely (all Classic nights will be unlocked); the Story keycard room and shortcut ideas are dropped (Q40). Removal task in `../TODO.md`.
- 20 Dec 2026, Brady (monetization ask): rework the pay-to-win-ish passes and products for the post-rework game; goal about $1,000 a week; monetize Story specifically and all modes; Revive as Golden Freddy (top grosser) and Revive (second, most purchases) must work in all three modes; **in Backstage revives are limited to 3 per player** so nobody cheeses progress. Claude defaults pending Brady: Q41 to Q51.

## Real status, 21 Dec 2026 (read first: the sections above say "nothing built", which is out of date)
- Source of truth for what is built: live repo `quindejason/fnaf-company`, `systems/story_mode/HANDOFF.md` and `README.md`. Stark's Claude (Stark = `reesesbowls`) built the **Story place 99397693698781** (inside the live universe, never published, last save v42, solo Studio tests only): van hub in the Classic truck, GPS map, travel cutscenes, 3-slot saves, walkie new-save intro, and **Chapter 1 playable start to finish** with Brady's FC-02-04 art in. Paused and **unclaimed since 21 Dec 02:10 ET**.
- Not built: Ch2 to Ch7, the amalgam chase, Toby's animatronic, the boss's-office first-join intro (`systems/company_intro/README.md`, planned), the new lobby (Story trucks on the right, Backstage on the left, Coming Soon barricade), monetization wiring, voices, Backstage (no notes from Harry).
- Biggest risk: 2+ players never tested. Hub MapAudit not at zero (about 21 small overlaps); Nights 1, 2, 4 map copies not audited.
- Stark's 21 Dec rules that beat this plan: no roles in Story; one run = one location visit; Friendly Freddy Robux only (39 R$); Motion Radar kept (credits in nights/Backstage, Story cash in Story; permanent Story upgrades expensive); ship the boss intro asap (needs Jason's OK to publish); release idea: Ch1 and Ch2 plus new lobby, then a chapter every couple of days (recommended: build Ch3 and Ch4 before launch).
- Blockers: Jason must OK every publish; PC sessions cannot push to Jason's repo unless given access; Q21, Q25 (Jason), Q41 to Q51 (Brady, defaults in use), Harry's Backstage notes.
- Starter prompt and task order for the PC sessions: `MORNING-STARTER-PROMPT.md`.

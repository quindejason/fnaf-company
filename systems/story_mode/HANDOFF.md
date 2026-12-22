# Story Mode "Missing": handoff for the next Claude

> **Update 21 Dec 2026, 23:20 ET:** start at `S10-prepublish-qa.md` instead. It has the current state (Story v103), what is tested, what is not built and the launch checklist.

> **Update 21 Dec 2026, 04:55 ET:** Brady's PC session continued from this handoff: Chapter 1 polish (Story v46, `S4-chapter1-polish.md`) and Chapter 2 playable (v54, `S5-chapter2.md`). The next steps below are partly done; start from `S5-chapter2.md` "Not done" and "Not tested".

Written 21 Dec 2026, 02:10 ET, by Stark's Claude (the thread that built Story so far). Stark (reesesbowls) asked at 01:51 ET to **stop all game work** and hand Story over. Nothing has been changed in Studio since Story place **v42**. My claim in `CLAIMS.md` is released, so Story is free to claim.

Read this page first, then `README.md` (the full dated log) and the milestone logs it links. This page is the summary; the milestone logs have every script name, value and test.

---

## 1. Where things are

| What | Where |
|---|---|
| Story place | **99397693698781**, in the live universe 10775635031 (group Animatronic Co). Not the start place. **Never published**: Team Create saves only, last save **v42**. |
| Live places (read-only for Story) | Lobby 105872289367070, Night1 139034145196316, Night2 123299741456715, Night3 133237505331886, Night4 111983232059145. Story work has never edited or saved any of them. |
| Build log (newest at the bottom) | `systems/story_mode/README.md` |
| Milestone logs | `setup.md` (place, gate), `audit/P0-03-audit.md` (Nights 1-4 audit), `maps.md` (map copies), `S1-travel-loop.md`, `S2-chapter1.md`, `S2b-touchups.md`, `S3-intro-and-art.md` |
| Art prompt still to generate | `art/ch1-art-sheet-2-prompt.md` (wall papers + valuables icons) |
| First-join boss intro plan | `systems/company_intro/README.md` (also the Lobby and tutorial changes and the unlock rules) |
| Whole-rework index and decisions | `systems/REWORK_MASTER_PLAN.md` (merged, PR #8) and `systems/monetization/MONETIZATION_PLAN.md` (merged, PR #7) |
| The Story design (story, chapters, systems) | `bradyf81/the-awakening`, `games/fnaf-company/plan/` (**private**). Start at `INDEX-BY-TASK.md`. Chapters: `03-story/01-chapters.md`. Van hub, saves, Story economy: `04-systems/`. |
| Stark's art sheet (20 cells) | Private plan repo `games/fnaf-company/art/story/FC-02-04/`. Already cut and uploaded: image ids in `S2b-touchups.md`. |
| Blender sources, screenshots | Stark's PC, `RobloxModels/story_mode/` (`models/`, `audit/`, `s2/shots`, `s3/shots`) |

**Privacy rule:** the-awakening plan and art are private. Link them by path; never paste their text, story lines or art into this public repo.

## 2. How work was done (access)
- All Studio and Blender work ran on Stark's PC through a Remote Control session, using the **Roblox Studio MCP** and **Blender MCP**, in Stark's approved folder `RobloxModels`. The session was stopped on 21 Dec when Stark said stop; start a new one to continue.
- Studio uploads local files only from `RobloxModels\story_mode\models` (Stark added it under Studio's Assistant Settings > MCP Permissions > Local file access).
- The Remote Control session can't push to GitHub; a cloud thread commits its logs here.
- Open the place in Studio by its id (`roblox-studio:` link or Studio's Asset Manager). Several threads share Stark's Studio windows: don't close a window someone else is using.
- Stark's rules: research the genre and compare the work against Stark's prompts, reference images and that research, then revise before reporting; screenshots of what you made; stop when 5-hour usage reaches 90%; Sonnet for design and simpler code, Opus for medium-hard code, effort medium unless the task is hard.

## 3. What is built (Story v42, all inside the Story place)

| Milestone | Status | Log |
|---|---|---|
| Place + dev gate | Done. `ReplicatedStorage.StoryFlags` (`STORY_OPEN=false`, `DEV_RANK=254`, `DEV_USER_IDS={}`), `ServerScriptService.StoryGate` kicks non-devs while closed (never in Studio). Avatar type R15 Only (DevEx 18+ rule). StreamingEnabled on. | `setup.md` |
| Night maps | All four copied into `ServerStorage.StoryMaps.Night1..Night4` with `Deps/` and an `Attributes` note. Night 3's copy cleaned (z-fights 175 to 0). Nights 1, 2, 4 copies not audited yet. | `maps.md` |
| S1 travel loop | Van hub, GPS map, travel and arrival cutscenes, location loading, Leave vote, saves. | `S1-travel-loop.md` |
| S2 Chapter 1 "Freddy Fazbear's Pizza" (Old Town, Night 1 map) | Playable start to finish: 3 clues, Freddy hunts by sound, hiding, noise meter, timed hints, Sam's monologue, notebook [N], loot and selling, sneak-out, drive-off, Ridgeway unlocked. | `S2-chapter1.md` |
| S2b touch-ups (Stark's playtest notes) | One van everywhere (the Classic truck with the plan's interior), real crouch, hide under all 15 tables/desks, bigger loot, bag window [V], Classic item list on the left, "Click to continue", dimmer lights, open doorways, props on surfaces, Stark's art in, cosmetics carry over. | `S2b-touchups.md` |
| S3 | New-save walkie intro (about 17-21 s), map unlock flip + ping, 3-slot save picker. | `S3-intro-and-art.md` |

Main scripts: server modules in `ServerStorage.StoryServer` (StoryMain, SaveService, SlotService, StoryService, Votes, CutsceneService, LocationLoader, TravelService, VanHub, ChapterService, LootService, HideSpots, IntroService), shared `ReplicatedStorage.Story` (Config, Chapters.oldtown, Shots, Kit, LootModels, ArtImages, FreddyBrain), client `Story.Client` (GPSMapUI, StoryHud, CutscenePlayer, HubScenery, BagUI, InventoryUI, ClueArt, ChapterHud, MonologueUI, IntroPlayer, SlotUI). Exact lists per milestone in the logs.

Data: ProfileStore (loleris). Save store `StorySave_dev_v1`, key `<hostUserId>_<slot>` (slots 1-3). Account store `StoryAccount_v1`, key `u<userId>`, field `introSeen`. Story cash starts at $0 and never leaves the save; CR only through the existing ledger (none granted yet). Before launch, switch to the non-dev store name (`StorySave_v1`).

Test commands (server, in Play): `game.ServerStorage.StoryDev:Fire(cmd, player, arg)` with `reset`, `intro`, `unlock <ridgeway|fairground|sycamore>`, `dump`, plus Chapter 1's `collect`, `hunt`, `age` (`S2-chapter1.md`).

Backups in the place (never delete): `Backup_Story_s1_N3MapQA`, `Backup_MapQA`, `Backup_s2b_Van`, `Backup_s2b_Scripts`, `Backup_s3_Scripts`.

## 4. Current state: tested, not tested, known issues
**Tested, solo, in Studio only:** the whole loop from the save picker through the intro, hub, travel, Chapter 1 and drive-off; phone layout in a phone-sized Studio frame; skip, erase-save and continue paths. No script errors except the two below.

**Not tested at all:**
- **2+ players**: votes, shared clues, loot scaling, the Leave vote, joining during the intro, the "Waiting for the host's save..." screen, the host leaving. This is the biggest risk.
- A real phone, gamepad, slots 2 and 3 after real trips, "last location" on the save card.
- A live server: `StoryGate`, analytics events (`intro_start`, `intro_reached_van`, `intro_title`), DataStores on a real server. These need a publish, which needs quindejason's OK.

**Known issues:**
- Hub MapAudit not at zero (about 21 small overlaps inside the truck, none visible in play). Chapter 1's chapter layer never had a full MapAudit.
- Chat tags, costumes and the Fredbear plush in Story not checked.
- Two archived Roblox asset ids inside the live truck model print console errors (harmless).
- Voices are subtitles plus walkie blips; no recorded voices.
- Art sheet 2 not generated yet (MISSING poster, newspaper, posters, signs, 12 valuables icons; prompt in `art/`). Stand-ins are used until then.
- Dialogue lines cover the WHISTLE and CROUCH buttons on phone while they show.

## 5. Stark's decisions from 21 Dec that change Story or the lobby
Quoted from Stark's message of 21 Dec, 01:51 ET (Brady was typing on Harry's account; treat it as Stark/Brady's decision):
- **Ship the boss intro as soon as possible.** It is planned in `systems/company_intro/README.md`; it goes into the live Lobby, so it needs quindejason's OK to publish. It can ship before Story.
- **Release:** Stark asked whether to finish all of Act 1 first or "roll out first two chapters and the new lobby and story mode and roll out a new chapter every couple days". Still to settle with Stark. My recommendation: launch with Chapters 1 and 2 plus the new lobby, but have Chapters 3 and 4 built and tested before launch day, so the "new chapter every couple of days" schedule has a buffer and never slips.
- **No roles in Story.**
- **One run = one Story location visit** (also one Classic night, one Backstage run).
- **Friendly Freddy:** Robux only, 39 R$, one run in any mode (one night, one Story visit, one Backstage run). No paid free path; a free one can be found somewhere in the Story, and the existing code still gives one.
- **Motion radar:** bought for credits in a night and in Backstage, and for Story cash in Story. **Any permanent Story item or upgrade should be pretty expensive.**
- **Items in Story** work like Classic (left-side list); cosmetics carry over (already built, `S2b-touchups.md` items 10-11).
- Two of these differ from the master plan (PR #8): its C8 gives Friendly Freddy a credits path, and its C14 retires Motion Radar. Stark's newer words win; the master plan needs that update.

## 6. The new lobby (Stark, 21 Dec) and how Story plugs in
- **Middle:** fewer Classic elevators than today, kept in the centre.
- **Right side: Story.** Instead of elevators, **4-5 of the Story trucks parked in a line**, rear doors open, ramps down. **Walking up the ramp into a truck works like walking into an elevator**, but it makes you the host of a Story run: the host picks a **save slot** (the 3-slot picker from S3, moved to the Lobby) and the usual hosting options, then the crew teleports to the Story place. Use the same truck model as the Story van (`Story.Kit.VanExterior`) so it matches.
- **Left side: Backstage (endless backrooms mode, Harry's).** Same setup, not trucks; Harry decides what it looks like and its name.
- **If Story launches before Backstage,** the left area is **barricaded with construction gear and a COMING SOON sign**, with a few backrooms teasers. Story must be able to launch without Backstage.
- **Glamrock Freddy** can hold the whole Robux shop in the lobby (also still reachable from the UI).
- **Lobby update card:** change the "Night 4 update" card to the Story Mode update and advertise the new items. Keep selling the old Night 4 Supporter Pack.
- **Leaderboards** get reworked to show what matters now (a longest-run board once Backstage exists).
- Build plan: build the lobby pieces as self-contained models **inside the Story place** first, then move them into the Lobby on launch day with quindejason's OK. The Lobby side of the hookup (teleport to place 99397693698781 with the slot and crew, `STORY_OPEN` flag, unlock check: Story after 1 Classic night) is in `systems/company_intro/README.md` s6-s8 and `REWORK_MASTER_PLAN.md` s4-s5.

## 7. Next steps, in order
1. **Claim Story** in `CLAIMS.md` and push before touching the place.
2. **2-player test** in Studio (Test > local server, 2 clients) of the whole loop: picker waiting text, intro with 2 players, Ready votes, shared clues, loot scaling, the Leave vote, host leaving. Fix what breaks. Then 3-4 players.
3. **Chapter 2** "Freddy Fazbear's Pizza, New and Improved" (Ridgeway, `StoryMaps.Night2`): spec in the private plan `03-story/01-chapters.md` (Ch2) and its chapter build card. In short: Toy Bonnie roams, Balloon Boy alerts it, Foxy joins at 3+ players; three clues; the sneak-out has Balloon Boy blocking the exit; finishing unlocks Fairground. Check whether Night 2 needs a ground plane like Night 1 (`LocationLoader`). MapAudit the Night 2 copy first.
4. **Finish Chapter 1 QA:** hub MapAudit to zero, full MapAudit of the Chapter 1 layer, check chat tags, costumes and the Fredbear plush.
5. **Art sheet 2:** Stark generates it from `art/ch1-art-sheet-2-prompt.md`; slice and upload it the same way as sheet 1 (`S2b-touchups.md`).
6. **Story shop and run items in the van terminal**, following the final monetization plan (PR #7/#8 plus section 5 above): Story supplies for Story cash, Motion radar for cash, expensive permanent upgrades, the Van Turret upgrade, the Robux section for run items (Friendly Freddy 39 R$, run Cupcake). Each item is one row in `InventoryUI.ITEMS`. Verify a test purchase works inside the Story place.
7. **More chapters** (Act 1 order and specs in the plan), with the buffer from section 5.
8. **New lobby pieces inside the Story place** (section 6): truck line with ramps, host + save-slot screen, Backstage COMING SOON barricade, update card.
9. **Company intro** (boss office, 14 s): build it as a model in the Story place or a copy, then into the Lobby when quindejason OKs. Can go before Story.
10. **Recorded voices** for Toby and Sam (later), real phone and gamepad tests.
11. **Launch day (quindejason's OK only):** switch to `StorySave_v1`, publish the Story place, then the Lobby, set `STORY_OPEN=true`, test `StoryGate` and analytics on a live server. Launch order: `REWORK_MASTER_PLAN.md` s5.

## 8. Open questions for Stark
- Launch with Chapters 1-2, or all of Act 1? (Section 5 has my recommendation.)
- Backstage unlock rule (the master plan's default: 2 Classic nights or Story Chapter 1).
- The defaults in `systems/company_intro/README.md` s8.
- What the Backstage hosting spot looks like (Harry).

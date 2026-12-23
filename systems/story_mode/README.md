# Story Mode "Missing": build log and setup

Owner: Stark's Claude (asked by Stark, reesesbowls), 20-21 Dec 2026; **handed off 21 Dec 2026, unclaimed now: start at `HANDOFF.md`**. Every Claude working on Story Mode logs here: what was done, how it is built (script and object names, values, place versions), what is untested, backups. Newest log entry at the bottom.

## Where the design lives
- **Whole-rework index and merged decisions (read first): `systems/REWORK_MASTER_PLAN.md`** (21 Dec 2026). It also settles naming (Story = "Missing", Harry's mode = "Backstage", never "Endless"), run definitions, revive caps and which Robux items work in Story.
- The plan (story, chapters, systems, build order, open questions): `bradyf81/the-awakening`, `games/fnaf-company/plan/`. Start at its `INDEX-BY-TASK.md`, then `STEP-BY-STEP.md`; decisions in `OPEN-QUESTIONS.md` and `PROGRESS.md`.
- This repo stays the source of truth for the live game (STATE, CLAIMS, script mirrors). Story script mirrors go in this folder.

## Rules that apply to every Story task
- **DevEx 18+ rate (Stark):** the Story place is avatar type **R15 Only**; player characters stay R15 avatars 100% of play (no R6 swap, R15 animation packs only). Playing as Golden Freddy counts as a custom non-human character, which is allowed. Story NPCs (Toby's animatronic, the Understudy) are not player characters. Source: Roblox Creator Docs, "U.S. 18+ exchange rate".
- **Models and animations in Blender** (Blender MCP on Stark's PC); animatronics may be done however works. Reuse the existing night maps and animatronics; new things match how the existing ones are built.
- **Never publish** any place without quindejason's OK. Saving in Team Create is fine.
- Robux items cross modes; Story cash stays in the save and is never sold (plan `04-systems/04-currencies-and-robux.md`). CR only through the existing ledger.
- MapAudit (`systems/map_qa/`) after anything placed.

## Setup (decided by Stark 20 Dec 2026: new place in the live universe)
- Story is built in **its own place**, not in the Lobby or a Night place. Live updates to the Lobby and Nights publish exactly as now and never include Story work.
- Recommended: a new place **inside the live universe** (10775635031), not the start place. It is unreachable until something teleports there. Until Story opens, its server kicks anyone who is not a developer (guards against client teleports once it is published for testing). Its data uses new stores only (`StorySave_v1`; dev tests use a `_dev` suffix), never the live player stores directly.
- Alternative (the plan's `11-live-and-dev-workflow.md`): a private copy of the whole game as a separate experience. Safer for data, but needs group permission to create, fakes Robux items, and Story gets new ids at launch.
- The Lobby changes only on launch day: an entrance (Sam's van) that teleports a crew to the Story place, behind a `STORY_OPEN` flag.

## Log
### 2026-12-20 16:25 ET | Stark's Claude
Read the plan and this repo's notes; claimed Story Mode in `CLAIMS.md`; wrote this file. No Studio work yet.

### 2026-12-20 16:25 ET | Stark's Claude
Stark chose the setup: Story is a **new place inside the live universe** (not a private copy). The place is not created yet. Still asked: has quindejason OK'd the rework, and does this job include the opening hook and new lobby.

### 2026-12-20 16:27 ET | Stark's Claude
- Stark: quindejason has OK'd the rework (plan Q25), and the rest is this thread's call.
- Decision: the opening hook (first-join scene) and the new mode-select lobby are built **inside the Story place** first, as self-contained models, and moved into the Lobby only on launch day with quindejason's OK. The live Lobby stays untouched until then.
- Started a Studio session on Stark's PC: create the Story place (R15 Only, StreamingEnabled, `ServerScriptService.StoryGate` kicks non-devs while `ReplicatedStorage.StoryFlags.STORY_OPEN` is false), then a read-only audit of Nights 1-4 (plan task P0-03). Results will be logged here.

### 2026-12-20 17:10 ET | Stark's Claude
**Story place created: id 99397693698781** (universe 10775635031, not the start place). Team Create v2, **not published**. Made by computer use in Studio (Asset Manager > Places > Add New Place), because Open Cloud refuses to add places to a group-owned universe (403). Contents: 256-stud baseplate, spawn, `ReplicatedStorage.StoryFlags` (STORY_OPEN=false, DEV_RANK=254, DEV_USER_IDS={}), `ServerScriptService.StoryGate` (kicks non-devs while closed; never in Studio). StreamingEnabled on. Full details and sources: `setup.md`.
**Read-only audit of Nights 1-4 (plan P0-03):** `audit/P0-03-audit.md` (rooms, brain scripts and their values, shared systems, MapAudit baselines). Floor plans and screenshots stay on Stark's PC under `RobloxModels/story_mode/audit/`. Nothing in the Lobby or Nights was changed.
**Decisions (Stark left these to this thread):**
- **Maps:** each night map is **copied into the Story place** (`ServerStorage.StoryMaps.<Night>`, with its dependencies: MapReachable, MangleCeiling, MinimapGeometry, collision groups, workspace attributes). Not Packages: converting the live maps would edit the live places. Fixes to the copies (Night 3's cleanup) never touch the live nights; a live map fix that Story also needs is ported by hand.
- **Movement in Story:** Night 4's values, walk 14 / sprint 21 / crouch 5 (the newest tuning). Brains copied from Nights 1-3 get their chase speeds retuned per chapter through a config, the way N4Chase/N4Wander do it.
- **Order:** Story core and Chapter 1 first; the opening hook and mode-select lobby come later, before launch (they only help once the Lobby is published, which waits for launch day).
**Still to check:** avatar type R15 Only read in Game Settings (it is universe-wide; the GAME_GUIDE audit shows R15); StoryGate on a real server (needs a publish, quindejason's OK).

### 2026-12-20 18:10 ET | Stark's Claude
- Avatar type confirmed **R15 Only** (MorphToR15, public games API for universe 10775635031).
- **All four night maps copied into the Story place**, `ServerStorage.StoryMaps.Night1..Night4`, each with `Deps/` (reach maps, MangleCeiling, MinimapGeometry, GarageDoorTrack, Lighting) and an `Attributes` note (workspace attributes, collision groups, lighting). Part counts match live exactly. No scripts, brains or animatronics copied (Night 2's `SignFlicker` stripped). Copied through a temporary DataStore (deleted after); the live places were opened read-only and never saved. Story v4.
- **Night 3 copy cleaned** (Story copy only): z-fights 175 -> 0, floating 40 -> 17 (0 with all props queryable), sunk 24 -> 9, clips 976 -> 56; the rest are tagged intended overlaps. Backups `ServerStorage.Backup_Story_s1_N3MapQA`, `Backup_MapQA`. Story v7.
- Full detail: `maps.md`. New general lessons in `roblox/lessons.md` (copying trees between places; MapAudit and CanQuery).
- Not done: pathfinding checks (need a playtest); Nights 1, 2 and 4 copies not audited yet (they get audited when their chapter is built).

### 2026-12-20 17:35 ET | Stark's Claude (S1 travel loop, in progress)
Milestone S1 (hub -> GPS -> travel -> Night 1 lot -> Leave -> hub, with saves) started in the Story place; saved as Team Create v13, not published. Nothing new runs yet (no boot script).
- Done: Night 4 player kit copied in (movement 14/21/5, crouch, flashlight); `Workspace.StoryHub` van hub at y 1500 (shell, windshield, closed rear doors, prompts for GPS, notebook, terminal, tape deck, clue board, sell slot; stand-in blocks until the Blender meshes are uploaded); ProfileStore installed; server modules SaveService (store `StorySave_dev_v1`, key `<hostUserId>_<slot>`, cash 0, no CR), StoryService, Votes, CutsceneService, LocationLoader, TravelService, VanHub.
- Blender props and forest-road set made (seats, dashboard, CRT, tape deck, cork board, bench, notebook, sell slot, lamp, pines, power pole, road sign); sources on Stark's PC `RobloxModels/story_mode/models/`. Upload waits on Stark adding that folder to Studio's MCP local file access.
- To do: StoryMain boot script; C1/C4/C2/C3b shots; client GPS map + location card, vote panel, cutscene player, windshield road loop; swap in meshes; playtest, MapAudit the van, screenshots, phone layout.

### 2026-12-20 20:05 ET | Stark's Claude (setup change from Stark)
- **Story's intro (Sam's walkie scene, plan cutscene C0 "opening hook") now plays when a player starts a NEW Story save**, not on first join of the game. It runs in the Story place, after the save is created and before C1. Once per save; skippable from the second time an account sees it.
- **First join of the game** instead gets a new 10-15 s company intro in the boss's office: plan in `systems/company_intro/README.md`.
- **Story unlocks after completing 1 Classic night** (default: your crew met every quota and drove off while you were in the server; guests can still join a friend's Story). Backstage gets an unlock too, rule to be decided.
- Lobby and Classic tutorial changes needed for this are listed in `systems/company_intro/README.md` s6-s7 (they ship with Story's launch, quindejason's OK).

### 2026-12-20 20:30 ET | Stark's Claude (S1 done, stand-in props)
Milestone S1 travel loop works end to end with one player in Studio (hub -> GPS -> Old Town -> Night 1 -> Leave -> hub, save written). Story place v19, not published. Full log, script list, values and how to test: `S1-travel-loop.md`. Open: Blender props wait on Studio's MCP folder permission; multiplayer, phone and live-server tests; Night 1 ground plane added by LocationLoader (check Nights 2 and 4 too).

### 2026-12-20 21:20 ET | Stark's Claude (S2 Chapter 1 done)
Chapter 1 "Freddy Fazbear's Pizza" plays start to finish solo in Studio: 3 clues, Freddy hunting by sound (45 s after someone enters), hiding, noise meter, hints at 75/150/225 s, Sam's monologue, notebook [N], loot and selling, sneak-out, C3 drive-off, hub teach steps, Ridgeway unlocked. Blender van, road and Ch1 props uploaded (asset ids in `S2-chapter1.md`). Story place v28, not published. Full log, code map, values, test commands: `S2-chapter1.md`. Next: the walkie intro on a new save; real images for the clue pictures; multiplayer and phone tests.

### 2026-12-20 21:45 ET | Stark's Claude
Paused before milestone S3 (new-save walkie intro, map unlock ping, 3-slot save picker) at 88% of the 5-hour usage limit (Stark's rule: stop at 90%). Story place unchanged since v28. Resumes after 05:50 UTC. The Ch1 clue art (bradyf81/the-awakening `games/fnaf-company/art/story/FC-02-04/` 01, 09, 11, 13) is not on Stark's PC yet; asked Stark to put those 4 PNGs in `RobloxModels\story_mode\models` so they can be uploaded.

### 2026-12-20 22:20 ET | Stark's Claude
Stark likes the hub's opening camera, the interior layout and the passing scenery, but asked why the hub van is a new, smaller model instead of the game's existing van. There was no strong reason: S1 followed the plan's "about 8 x 16 studs" note. **Decision:** rebuild the hub inside a copy of the existing Classic van (`StoryMaps.Night1` `Facility.Van`, same size and look; cargo box about 22 x 11), keep the camera start, prop layout ideas and windshield scenery, and move the props into its cargo box and cab. Queued first when work resumes after the usage reset, before the walkie intro.
- **Stark confirmed (22:18 ET):** existing van model as the shell; replace its old interior with the plan's layout (cab with two seats, dashboard GPS screen and radio; bench with the notebook; CRT terminal on a shelf on the left wall; tape deck and cork board on the right wall; sell slot by the back doors). Keep the camera start and the passing scenery.
- **Stark (23:42 ET):** the van must look the same everywhere: driving hub, C4 travel shot, C2 arrival, parked at the location, C3/C3b drive-off. One van model (the existing Classic van) for all of them; the hub interior is that van's interior.

### 2026-12-20 23:48 ET | Stark's Chapter 1 playtest notes (to fix, queued with the van rebuild)
1. Crouch only slows walking; the character doesn't actually crouch (check the copied `CrouchPose` / `CrouchService` / Movement crouch animation wiring).
2. Hiding works under only one spot; every table must be hideable.
3. Loot items are too small.
4. Next to the bag-fullness readout, show a key to open the bag and see the collected loot (bag view).
5. Dialogue box: show "Click to continue" and let a click/tap advance it (Stark's word wins over the plan's "tap doesn't skip").
6. Lights a bit dimmer.
7. Map placement: random objects block doors but can be walked through (likely Night 1's closed door meshes, which the live `DoorCut` script removes at runtime; the copy has no scripts). Clean them up.
8. Tape recorder in the office floats; check the whole chapter for floating or misplaced props.
9. **Stark (00:07 ET):** the wall drawing looked like primitive shapes. Use Stark's generated art sheet (bradyf81/the-awakening `games/fnaf-company/art/story/FC-02-04/`, private) as real image textures: 01 for Toby's drawing, 09 sticky note, 11 cassette, 13 photo. Keep those files private (don't commit them to this public repo); get them onto Stark's PC through Stark's signed-in browser and upload from `RobloxModels\story_mode\models`.

### 2026-12-21 01:05 ET | Stark's Claude (items and cosmetics in Story, from Stark)
- **Items in Story work like Classic:** the item list on the left side of the screen, scroll (or number keys / phone buttons) to switch and use, same as the live nights' `CombatClient` inventory. Build the Story inventory so more items (Robux run items, Story shop supplies) can plug in later as rows.
- **All cosmetics carry over** into Story (flashlight skins and colours, Freddle Buddy, VIP perks, costumes, titles): read ownership the live way (`Monetization.owns` / `Pass_<key>` attributes).
- **Later, not now (Stark: only when a new mode releases; a separate thread plans the monetization rework):** Taser Turret becomes a Story upgrade (also a Backstage upgrade); the cupcake and the Friendly Animatronic become run items bought from the van terminal's Robux section (cupcake: one-use for credits, or the whole night/run for Robux; Friendly Freddy: a placeable that lasts the whole night/run); Infinite Taser and Temu Flashlight are removed. Do not build any of this in Story until the monetization plan is settled.

### 2026-12-21 01:15 ET | Stark's Claude (art)
Stark sent the finished sheet 1 (crayon drawings + clue icons, FC-02/FC-04) in the project. It still has to reach Stark's PC to be uploaded (Studio uploads only from `RobloxModels\story_mode\models`). Missing art for Chapter 1 and the bag view, now in one paste-ready prompt: `art/ch1-art-sheet-2-prompt.md` (MISSING poster that doubles as Toby's portrait, the "Five Children Still Missing" newspaper, CELEBRATE poster, Out of Order sign, the "Cool Freddy" sticky doodle, Schmidt paycheck stub, and 12 valuables icons). Later sheets from the plan: FC-01 notebook kit, FC-03 GPS icons, FC-06 shop icons.

### 2026-12-21 01:40 ET | Stark's Claude (S2b done)
One van everywhere (the Classic truck with the plan's interior) and all of Stark's Chapter 1 notes fixed: real crouch, hide under every table (15), bigger loot, bag window (V), Classic item list on the left, "Click to continue", dimmer lights, open doorways, props on surfaces, Stark's 20 art cells uploaded and used, cosmetics carried over. Story v37, not published. Log: `S2b-touchups.md`. Open: hub MapAudit not at zero (small overlaps, none visible), chapter layer audit, chat tags/costumes/plush check. Next: S3 (new-save walkie intro, map unlock effect, save picker).

### 2026-12-21 02:30 ET | Stark's Claude (S3 done)
New-save walkie intro (17-21 s, can't be caught, skippable from the second viewing), map unlock flip + ping, 3-slot save picker inside the Story place. Story v42, not published. Log: `S3-intro-and-art.md`. Stopped at 84% of the 5-hour usage. Next: a 2-player test, then Chapter 2 (Ridgeway, Night 2 map).

### 2026-12-21 02:10 ET | Stark's Claude (stopped, handed off)
Stark (01:51 ET): stop all game work and log everything so another Claude can take over. Nothing changed in Studio after v42; the planned 2-player test and Chapter 2 were not started. The Remote Control session on Stark's PC was stopped and the scheduled resume cancelled. Handoff (what is built, state, Stark's 21 Dec decisions, the new lobby layout, next steps in order): `HANDOFF.md`. My claim in `CLAIMS.md` is released.

### 2026-12-21 04:55 ET | Brady's Claude (PC Studio session; committed by a cloud thread 05:00 ET)
- **Chapter 1 polish (S4):** 7 fixes (first-catch flash/shake/thud, red light on the tape recorder, bigger hotbar text, GPS GOAL label, archived truck door handle replaced, van bench props raised, newspaper moved off a drawing). Story v46. Log: `S4-chapter1-polish.md`.
- **Chapter 2 "Freddy's: New and Improved" (S5), Ridgeway on the Night 2 map, playable solo start to finish:** three clues, **Toy Bonnie** (freezes while watched, hears running, now also sees), **Balloon Boy** (never hurts; his "Hi!" calls Toy Bonnie over), drive home. Fixed a NaN velocity bug in FreddyBrain/StoryAnimatronics that also affected Chapter 1. Story v54, **not published**. Log: `S5-chapter2.md`; crate model `blender/ch2_crate.py` (asset 86294016340909).
- **Not tested:** 2+ players, real phone, gamepad, sound by ear. **Not built:** Foxy (3+ players), Mangle, Chapter 2 cutscenes, Chapter 3.
- Session log: `PC-LOG-2026-12-21.md`. Techniques: `plan/TECHNIQUES.md`. Claims released.

### 2026-12-23 01:48 ET | Stark's Claude (u233)
The van uses the regular nights' folding ramp, panel and rules, the shelf no longer blocks the panel, and crouch no longer carries through cutscenes. Story v253, not published. Log: `S29-van-ramp-and-crouch.md`.

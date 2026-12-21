> **Moved from the private plan (21 Dec 2026).** Links to `03-story/`, `07-art...`, `08-lore...`, `09`-`10`, `12`-`18`, `OPEN-QUESTIONS.md` and `04-systems/03-04` point to files held back in the private repo `bradyf81/the-awakening` (`games/fnaf-company/plan/`) because this repo is public (story, art, prices). Brady can open them; story twists here are generalised.

# Step-by-step build guide (follow in order)

> For any Claude building the FNAF Company rework with zero background. Each task id matches `06-build-order.md`. Every task follows the **standard loop** below, then its own steps. If a step says "default", check `OPEN-QUESTIONS.md` first in case the owners answered.

## The standard loop (every task)
1. `git pull` in `bradyf81/the-awakening`; read this plan's `PROGRESS.md` (newest decisions) and the row for your task in `INDEX-BY-TASK.md`.
2. Read the live game: clone or pull **`quindejason/fnaf-company`**, read its `STATE.md` (newest section first), `CLAIMS.md`, and the `systems/` folder you will touch. Its rules (`CLAUDE.md` there) apply in Studio: back up to `ServerStorage.Backup_u<n>_<what>`, never publish without quindejason's permission.
3. Claim the exact items (scripts, models, map areas) in the live repo's `CLAIMS.md` and in `games/fnaf-company/CLAIMS.md` here; push before touching Studio.
4. Build.
5. **Map QA (required for anything placed):** run MapAudit (`../../../tools/map-qa/README.md`) on the roots you touched, fix to zero, screenshot the worst offenders.
6. **Self-review** (Brady's standard): screenshot every deliverable (UI states, map areas from player height, cutscene key frames), compare with this plan and the references, sort each into acceptable / needs owner input / revise; fix the clear ones and re-check.
7. Log: the live repo's `STATE.md` + `CHANGELOG.md` (what, where, how, backups, untested), this plan's `PROGRESS.md` (task done, decisions), release claims, commit, push.

## Phase 0
**P0-00 Dev copy first.** Follow `11-live-and-dev-workflow.md` s2 steps 1 to 7 with Jason's OK. From then on every rework task in this file happens in the dev copy, never in the live places.

**P0-01 Owner answers.** Post the "Answer first" table of `OPEN-QUESTIONS.md` to Brady (and Q25 to Jason). Record answers in the table and in `PROGRESS.md`. Do not wait: build with defaults.

**P0-03 Studio audit (do this before any content).**
1. In each Night place, list `workspace.Facility` children (Walls, Solids rooms, HideSpots, ScrapSpots), Night 3 `Night3Map`, Night 4 `BedroomMap2`, and every room name.
2. For each chapter clue in `03-story/01-chapters.md`, find the matching room type (stage, office, kitchen, back hallway, Parts and Service, vents, bedroom, wardrobe, study, attic or garage). Write a table "clue id > room > position" into `PROGRESS.md`. Mark rooms that do not exist (they become story-layer rooms).
3. Screenshot each map from above and from player height at each clue room; save in the live repo's `progress/story/`.
4. Write down the animatronic brain script names and the knobs each exposes (speed, hearing, sight) for P0-05.
5. Run MapAudit once per night in its current state and record the counts (baseline; do not fix Classic maps unless the owner asks).

**P0-04 Packages.** Convert each night map's top folder into a Package (right click > Convert to Package), owned by the group. Note the package ids in the live `STATE.md`.

**P0-05 AIProfile.** Add a ModuleScript `ReplicatedStorage.AIProfile` with `get(name)` returning `{speedMul=1, hearingMul=1, giveUpTime=8, canLeaveBuilding=true, active=true}`. In each brain, multiply its speed and hearing by the profile values. Default values must leave Classic exactly as it is (test one Classic night end to end).

## Phase 1 (release R1)
**P1-01 Opening hook.**
1. Build the hook set (`03-story/04-opening-hook.md` s4): parking-lot slice, pizzeria facade, the van with open doors, 60 studs apart, in `ReplicatedStorage.Hook.Set`. MapAudit it.
2. Write `HookController` (`05-technical.md` s2): beat sheet times exactly as s2 of the hook file, using tweens, `Sound` objects and a client-side Freddy silhouette on a path.
3. Server: `Account_v1.seenHook`; set true on `hook_title`. Lobby settings: "Replay intro".
4. Test on PC, phone (Device Simulator) and gamepad: a player who only holds forward reaches the van; the title shows at about 15 to 18 s.
5. Record the time-stamped key frames (0 s, 4 s, 8 s, 12 s, 15 s) as screenshots for the self-review.

**P1-02 Loading screen.** `ReplicatedFirst` script: `RemoveDefaultLoadingScreen()`, black frame + walkie static, preload hook assets with a 4 s cap.

**P1-03 ModeSelect.**
1. West strip (`Lobby.ShopSlots`, x about -66): place Sam's van and the service door (`01-modes-and-lobby.md` s1). MapAudit.
2. Entrance zones reuse the elevator-queue logic (party, countdown, 4 max). Until Story/Backstage exist, the cards say "Coming soon" with a notify button.
3. PLAY menu: three cards + Join friend; last-played card first.

(P1-04 and P1-05, the Classic quick wins, were dropped by Brady on 20 Dec 2026.)

**P1-06 Funnel events** (`05-technical.md` s9), then compare day-1 retention before and after R1.

**P1-07 UI part 1** (`09-ui-lobby-and-shop.md` s1 to s4): (1) read the live FAZ-OS dock, top bar and SHOP.EXE scripts; (2) top bar shows CR only in the lobby; add MISSING and ARCHIVE dock icons; (3) PLAY.EXE and zone cards; (4) SHOP.EXE tabs; every Robux card gets the NIGHT SHIFT / MISSING / BACKSTAGE chips and an info line per mode from `04-systems/04-currencies-and-robux.md` s3; (5) screenshot phone (844 x 390) and PC, self-review, fix. **P1-08** CR display rules and the Backstage CR-by-survival hook (agree the numbers with Harry, Q38).

## Phase 2 (release R2: Story beta with Ch1)
**P2-01 Story place.** New place in the universe, R15 only, `PlaceConfig` entry, reserved-server teleport with `SetTeleportGui` (van driving image), MemoryStore `ActiveStory` map and Join friend (`05-technical.md` s3). Test: party of 2 from the lobby; a third joins later.

**P2-02 SaveService.** Add ProfileStore. Stores `Account_v1` (reuse the live account data where it already exists; do not duplicate CR, which stays in the ledger) and `StorySave_v1` (fields `04-systems/02-save-and-scaling.md` s2). Slots screen in the lobby (2 slots). Test: save, leave, rejoin, cash and flags match; open the same save from two servers (second must refuse).

**P2-03 Van hub.** Build the interior (8 x 16 studs) and the forest-road scenery loop (4 tiles of 400 studs at 45 studs/s, client-side). MapAudit the interior. Screenshot from the bench and the cab.

**P2-04 Terminal.** Reuse the live terminal UI; add SHOP.EXE and SELL.EXE with the price list in `04-systems/03-economy.md` s3. Purchases print to chat; upgrades over $300 need a vote.

**P2-05 GPS map.** `GPSMapUI` with the bubble states and location card (`04-systems/01-van-and-gps.md` s4). Icons: sheet FC-03 (ask Brady to run it; placeholder circles until then, never ship them).

**P2-06 Cutscenes.** `CutsceneService` reading a folder of camera parts + an event list; implement C1, C2, C3 (reuse `VanDriveOff`), C3b, C4, C10. Skip vote after first viewing.

**P2-07 Travel.** `TravelService` + `LocationLoader`: unload the old location, clone the package + active story layers during C4, place players at the van doors. Test all four maps load without hitches over 0.3 s.

**P2-08 Monologue and prompts.** `MonologueUI` rules (`03-story/02-notebook-and-monologue.md` s1, s2): queue, personal vs story lines, triggers by tag (`MonoZone`, `Noticeable`).

**P2-09 Notebook.** Pages Now, Toby, Clues, Tapes, People; art sheet FC-01.

**P2-10 Clues and hints.** `ClueService` (carried vs saved, shared), `HintDirector` (75/150/225 s ladder). Clue look: warm rim light.

**P2-11 Loot and scaling.** Valuable spawns per location budget, restock rule, sell slot, banking; `ScalingService` table (s5 of the save file doc).

**P2-12 Death rules.** Table in `04-systems/02-save-and-scaling.md` s6. Test: solo death resets the location; one of two dies and the other banks the carried clue.

**P2-13 Ch1 content.**
1. Story layer `StoryLayers/Pizzeria/Base`: the 3 clue spots, `Noticeable` tags, monologue zones, valuables spawn points, the painted-over Safe Room wall (locked until Ch5), easter eggs E1.
2. Freddy tutorial profile; Bonnie switched off on stage.
3. Lines from `01-chapters.md` Ch1, including the first van hub visit.
4. MapAudit the layer with the map; re-check every spot is reachable (`MapReachable`).
5. Play it start to finish solo and with 2 players.

**P2-14 Kid test.** Watch a new tester (ideally a younger player) with hints On: every clue found in under 5 minutes, nobody stuck in the van hub. Tune lines and hint timers.

**P2-15 Robux items in Story:** one `PassBridge` module answers per mode (`05-technical.md` s5); wire every row of `04-systems/04-currencies-and-robux.md` s3 (Golden Freddy rules s4; revives on the restart screen). Test each pass with the dev menu's "own every pass" switch, solo and with 2 players.

**P2-16 UI part 2** (`09-ui-lobby-and-shop.md` s5 to s9): MISSING.EXE (3 slots, guest banner, hold-to-delete), Story HUD, VAN-OS, notebook, GPS, death and restart screens, results. Phone first; self-review screenshots.

**P2-17 Voices:** `VoiceService` with Sam's blips and text-to-speech placeholders for Toby, the Understudy and tapes through the walkie and tape effects (`10-voices.md` s3, s4). Subtitles on by default.

## Phase 3 (one chapter per release)
For **each** of Ch2, Ch3, Ch4: (1) story layer with clue spots and lines from `01-chapters.md`; (2) the chapter's new behaviour (Ch2 Balloon Boy alarm, Ch3 Springtrap silent-proof scene and walkie lure, Ch4 lights-out sneak-out); (3) easter eggs E2/E3/E4; (4) MapAudit; (5) solo + 4-player test; (6) release with a "Chapter N is out" notification. P3-04 scenery sets; P3-05 the play-changing upgrades.

## Phase 4 (Act 1 complete)
**P4-01 Ch5 Safe Room:** open the painted wall with the key; the room, dust mark, balloons, tape, Golden Fredbear plush; Bonnie sneak-out. MapAudit.

**P4-02 Ch6 Wrecked layer:** broken toys, flipped tables, empty Parts and Service; no roamers; sound design. MapAudit.

**P4-03 The Understudy:** concept sheet FC-09 from Brady, then the Blender model (`07-art-and-chatgpt-sheets.md` s2): crawl loop 1.2 s, roar, lunge, stuck-in-door. Self-review key frames.

**P4-04 Chase:** corridor per `03-story/06-chase-set-piece.md` s2 (880 studs, 6 segments, about 14 hazards, spacing rule), `ChaseService` (path, rubber band, bumps, stumble, retries, fail-safe). MapAudit with `float` and `pinch` on. Test on phone first.

**P4-05 Cutscenes C5 to C9. P4-06 rewards** through the CR ledger only.

**P4-07 Ch7 layers** (`03-story/07-act1-finale.md` s2, s4): (1) on the Night 1 map, a story layer "Showtime": every light on, streamers, crayon arrows to the Safe Room, the show bill on its door, Freddy and Bonnie posed in the entrance hall (AIProfile `active=false`); (2) a hatch in the Safe Room floor; (3) the workshop under the map: benches of endoskeleton parts, wig stands with blank faces (one missing), the walkie wall (positional whisper loop), Toby's drawings, the tiny stage with a curtain and chair; two fuse boxes with warm light; the service lift up to the back hallway; (4) MapAudit the workshop and the changed pizzeria (pinch and unreach on, agent radius for a kid-size chaser too), fix to clean.

**P4-08 the finale animatronic:** give Brady FC-10 (`07-art-and-chatgpt-sheets.md`), then Blender model 4.5 studs tall, R15-compatible rig if the live AI needs it; animations listed in `06-build-order.md` P4-08. Self-review key frames (the turn in C12, the burst run, the wave) against FC-10; kid-safe check: no gore, face reads as rubber costume, not skin.

**P4-09 Escape:** `FinaleBotBrain` from the live small-agent movement (`BBBrain` sphere sweep for size, `FoxyBrain` bursts); speeds 18 / 26 burst for 2 s every 6 s (5 s at 3+ players); flashlight 1 s = 2 s flinch + 5 s immunity; opens hide spots, uses vents; positional callouts. `FinaleService`: phase A fuses + lift, phase B Freddy and Bonnie switched on (+10% at 3+), phase C ignition hold 3 s; death = restart current phase; 3 fails = slower burst (hidden). Test solo and 4 players, on phone first.

**P4-10 Cutscenes C11 to C14** (`03-story/05-cutscenes.md`), including the GPS county zoom-out and the Act 1 title cards. **P4-11 Saga seeds** (`03-story/08-saga.md` s7, s8): the "over" lines, the Walkie log page, E8 props, the `act` save field.

## Phase 5
Archive collection screen, Wrecked Classic variant, Brave difficulty, tuning from analytics, the Act 2 chapter file (`06-build-order.md` P5-05, from `03-story/08-saga.md` s3).

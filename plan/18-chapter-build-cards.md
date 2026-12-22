# Chapter build cards: ids, hints, animatronic numbers, acceptance checks

> **Brady, 22 Dec 2026:** from Chapter 3 on chapters run in stages, each with a new rule, and dying costs the clues of that night. Ids like `cp..` checkpoints apply only to the Ch6 chase and the Ch7 phases. See `systems/story_mode/S18-longer-chapters.md`.

> Written by Brady's Claude, 20 Dec 2026, to close the audit findings F7 to F17, F21 to F25 in `17-build-readiness-audit.md`. The **beats and lines** stay in `03-story/01-chapters.md` (read it first); the set pieces in `03-story/06-chase-set-piece.md` and `07-act1-finale.md`. This file adds what a builder needs and the plan lacked: **stable ids, free hint lines, the live animatronic constants with Story start values, edge cases, valuables lists and acceptance checks.** All "start values" are **(P) proposals** to tune in playtests. Room coordinates come from the live DevTools spots in Stark's Claude's audit (`quindejason/fnaf-company` `systems/story_mode/audit/P0-03-audit.md`, x and z in studs); **verify in task P0-03b** (a short per-chapter room survey with screenshots) before placing a clue.

## G Global specs (apply to every chapter)
**G1 Where things live now.** The Story place (id 99397693698781, inside the live universe, not published) holds copies of the four maps in `ServerStorage.StoryMaps.Night1..Night4` with their dependencies (live `systems/story_mode/maps.md`). Story layers (`StoryLayers/<Location>/Base`, `SafeRoom`, `Wrecked`) go beside a map, never inside it. Brains are **copies** with a small config table per chapter (the Night 4 `N4Chase`/`N4Wander` pattern), not shared modules.
**G2 Player and monster speed (audit F11).** Story movement is Night 4's: **walk 14, sprint 21, crouch 5 studs/s**. Brains from Nights 1 to 3 were tuned for 11/17, so every Story speed below is written as **studs per second** and applied through `AIProfile.speedMul` over the Classic constant: Classic chase speeds are about Freddy 13.5, Bonnie 15.6, Toy Bonnie 15.7, Springtrap 15.6, Fredbear 13.5 (live audit). A player sprinting at 21 outruns all of them; stamina and the crouch noise rule are what make them dangerous. **Foxy's charge is 26 studs/s as in Night 4** (so it still beats a 21 sprint). The Ch6 chase deliberately overrides the player to **24 studs/s forced sprint** (`06-chase-set-piece.md`).
**G3 CR ledger (F12).** The `CreditGrant` function exists only in the Lobby. Story and Backstage places write rewards through a small `StoryCreditGrant` module that appends to the same `CreditGrants_v1` ledger with an idempotent key `story:<userId>:<chapter>:<slot>` (first clear only), reviewed by Jason before any publish.
**G4 Catch model (F17).** Story **Normal** uses the Classic Normal combat rules: a swipe does damage and gives a 3 s shield (Freddy and Springtrap 55, Bonnie and Toy Bonnie 35, Fredbear 55, Chica 55); health is 100 so two big swipes kill; Foxy's charge is a one-hit catch (as live). **Brave** = Classic Hard (one hit kills). Ch1 Freddy swipe is **30** so a first mistake teaches instead of ending. Death follows `04-systems/02-save-and-scaling.md` s6.
**G5 Valuables budget rule (F18).** Each location lists its valuables below **without** the Ch-unique antique. The antique is a separate once-only prop (Ch2 Fredbear's Family Diner sign, Ch3 ticket booth bell, Ch4 the Fredbear's Family photo frame, none in Ch1) and **never restocks** (default, Q44). `LootService` asserts at load that the rolled values sum to the chapter's number in `04-systems/03-economy.md` s2 within 10%.
**G6 Accessibility (F21).** Subtitles for every speech line and a text tag for every important sound cue ("[dragging metal, far]", "[footsteps, close]"), on by default for cutscenes; a **Reduce flashing** setting (default on for new accounts) caps flashes to 3 per second and replaces strobe in the chase and the jumpscare with a single dim pulse; **Camera sway** slider (off to 100%); the clue glint is a **shape and a sound ping**, not only a colour; hold actions have a toggle; text is at least 14 px; every colour-coded UI element has an icon.
**G7 Asset specs (F23).** Match the existing models' scale (the maps run `MapScaleK 1.25`; N4 was scaled 1.25 in u124). Budgets: clue and valuable props 300 to 1,500 triangles; room dressing 2,000 to 6,000; each animatronic 8,000 to 20,000 over at most 3 MeshParts (Roblox's 20,000 triangle limit per mesh); textures 1024 x 1024 maximum, hand-painted look, one `SurfaceAppearance` per material; naming `FC_<Ch>_<Thing>` (for example `FC_C3_ReelDeck`); every part `CanQuery` true for clue props so MapAudit sees them; run **MapAudit** (`tools/map-qa/README.md`) after each layer and keep the counts in `PROGRESS.md`.
**G8 Device and test matrix (F24).** Test each chapter on: PC mouse and keyboard; a phone in landscape (Studio Device Simulator, then a real mid-range Android if available); a tablet; a gamepad. Solo, 2 and 4 players; one guest joining mid-chapter; the host leaving; a disconnect while carrying a clue; save and reload in the hub.
**G9 Id scheme (F14).** Clue `c<ch>_<slug>`; notice trigger `n<ch>_<slug>`; monologue line `m<ch>_<slug>`; hint `h<ch>_<clue>_<1-3>`; valuable spawn `v<ch>_<nn>`; story hide spot `hs<ch>_<nn>`; sneak-out beat `b<ch>`; cutscene `C<n>` as in `03-story/05-cutscenes.md`. Analytics use the same ids (`clue_found(ch, id, seconds)`).
**G10 Hint ladder (every clue).** After 75 s without progress hint level 1 (a feeling), 150 s level 2 (the place), 225 s level 3 (a glint plus a sound ping on the clue). Setting Hints: On (default), More (timers halved), Off. Lines are 12 words or fewer, spoken as the Sam monologue.

## Ch1 Freddy Fazbear's Pizza (Night 1 map, tutorial)
**Map:** `StoryMaps.Night1` (`PizzeriaMap`, 16 rooms: Saferoom, Restrooms, Backstage, PirateCove, DiningArea, Office, EastHall, ShowStage, WHallCorner, WestHall, Kitchen, Lamps, EHallCorner, SupplyCloset, FloorBars, Entrance; size x -78..75, z -78..194). Van at about (10..66, 278..312), exit door z 186. MapAudit baseline (live): zfight 14, clip 16, float 0, sunk 0 (small door-frame issues; props inside merged `*_Node` meshes are skipped, so check props by eye).
**Anchors (x, z):** Entrance (9.4, 169.4), StageFront (0, 141.2), Dining (0, 96.2), PirateCove (24.4, 88.8), Backstage (45, 116.9), Restrooms (-50.6, 101.9), SupplyCloset (30, 30.6), WestHall (11.2, 11.9), EastHall (-11.2, 11.9), Office (0, -52.5).
| Id | Clue and place | Notice trigger | Hints 1 / 2 / 3 |
|---|---|---|---|
| `c1_curtain` | Toby's sticky note on the stage curtain, "Cool Freddy" doodle (ShowStage, near (0,141)) | `n1_curtain`: look within 20 studs for 0.5 s | "Toby loved stages." / "Check the curtain on the show stage." / glint |
| `c1_drawing` | crayon drawing under the "Celebrate!" poster (WestHall) | `n1_drawing` | "Posters hide things kids pin up." / "Look under the poster in the west hall." / glint |
| `c1_tape` | cassette in the old recorder (Office) | `n1_tape` | "Somebody left a tape." / "The security office has a recorder." / glint |
Monologue ids: `m1_arrive`, `m1_van_note`, `m1_hide_taught`, `m1_curtain`, `m1_drawing`, `m1_tape`, `m1_all`, `m1_sneakout`. **Teach prompts (once each):** crouch (when first within 40 studs of Freddy), flashlight, pick up, hide, sell.
**Roster (all values P, over the live Classic constants):**
| Animatronic | Live constants (Night 1) | Story Ch1 start values |
|---|---|---|
| Freddy (`FreddyBrain`) | SIZE 0.75, sight 30 studs / 50 deg, close sense 7, notice 0.9 s, HEAR_MULT 2.5, LOSE_TIME 6, CATCH_DIST 5.6, CHASE 2.25 (about 13.5), SWIPE_DMG 55, HOME (-1.2, 0, 155) | `speedMul` 0.7 (chase about 9.5), `hearingMul` 0.6 (HEAR_MULT 1.5), `giveUpTime` 4 s, SWIPE_DMG 30, `canLeaveBuilding` false, **tutorial gate:** he moves only while no player is within 25 studs; the Classic blink-teleport is off |
| Bonnie | seated on the stage as a prop | `active` false (not spawned as a brain); returns in Ch5 |
**Sneak-out beat `b1`:** at 3/3 clues the stage lights go dark; Freddy steps down and walks the hall between the Office and the Entrance at the tutorial pace and stops at (9, 150), blocking nothing: players pass by hiding in `hs1_*` or crouching. Fail: if Freddy catches a crouching player in the hall, normal swipe 30, then he resets to the stage after 6 s.
**Valuables (G5):** cash x4, prize toy x2, token jar x1, Freddy plush x1, arcade board x1, about $190 (budget $180). Antique: none. Hide spots: use the live 8 (`Locker1-6`, `KitchenDoor`, `BackstageDoor`).
**Edge cases:** all players die before 3/3: restart screen; clues saved on pickup in Ch1 only (Q9), so they stay. Guest joins after clue 1: gets the notebook pages already found. Freddy cannot leave the building in Ch1 (no yard chase).
**Acceptance checks:** (1) a new tester finds all 3 clues without hints in under 6 minutes (average of 3 testers); (2) no tester dies more than once; (3) the van tutorial prompts appear exactly once each and in order; (4) the hint ladder fires at 75/150/225 s with the stated lines; (5) selling at the van banks cash and `restock` is saved; (6) MapAudit zfight and clip counts do not exceed the baseline after the layer; (7) subtitles and sound tags show; (8) first clear grants 150 CR once per account per chapter through `StoryCreditGrant`.

## Ch2 New and Improved (Night 2 map)
**Map:** `StoryMaps.Night2` (`Night2Map`, 4 mesh chunks, vents, x -144..68, z -89..118; walls x -132..76). **Night 2 has no `MapReachable`**: add task P0-03b-N2: build a reach map or hand-check every clue and valuable reach with PathfindingService. **Anchors:** Office (0, -52.5), MainHall (2.3, 0), UpperHall (-20, 42), GameRoom (-80, 25), Stage (-82, 60), StageNook (-82, -16), BackRooms (-21, 75), BackRooms2 (-2, 80), RightRooms (32, 55), Foxy cage (26.5, 61).
| Id | Clue and place | Hints 1 / 2 / 3 |
|---|---|---|
| `c2_cutout` | Toby's sticky note on a Balloon Boy cutout (prize counter: **GameRoom**) | "Balloon Boy would be in the game room." / "Check the prize counter cutout." / glint |
| `c2_label` | the shipping label on the crate between the four old animatronics (**Parts and Service** = BackRooms2; build it as a story-layer room if the survey finds none) | "Where do old robots go?" / "Find the room full of broken animatronics." / glint |
| `c2_tape` | the tape signed "H." (Office) | "The office again, like before." / "Another tape in the security office." / glint |
**Roster:**
| Animatronic | Live constants (Night 2) | Story Ch2 start values |
|---|---|---|
| Toy Bonnie (`BonnieBrain`) | sight 70 / 75 deg / close 10, LOSE 6, CATCH 5.6, CHASE 2.75 (about 15.7), SWIPE 35, INVESTIGATE 1.8, UNSEEN 2.6, HEAR_MULT 0.5, lurk gap 25 to 45 s, HOME (-77.5, 0, 62); freezes while watched or lit | `speedMul` 0.85 (about 13.4), `giveUpTime` 6 s, rest as live |
| Balloon Boy (`BBBrain`, a thief in Classic) | wake 10, gap 40 to 70 s, walk 13, steal distance 3.4, max chase 24 | **Story "alarm" mode:** never steals; when he sees a player within 30 studs he says "Hi!" (existing voice line) and the nearest roamer gets that position; `speedMul` 1.0 |
| Foxy (`FoxyBrain`) | cage (26.5, 61), wake 8, rest 18 to 34 s early, RUN 21, CATCH 4.3, held light 5 flashes in 2.4 s to stop | active at **3+ players only**; RUN set to **26**; keep hold-to-stun |
| Mangle (`MangleBrain`) | ceiling crawler, many constants | **inactive in Ch2** (default, Q46); reserved for Act 2 or Backstage |
**Sneak-out `b2`:** Balloon Boy stands in the exit hall facing the door; the kitchen vent and the side door (live `SideDoor_u15`) bypass him. If he sees a player in the hall: "Hi!" and Toy Bonnie arrives within 6 s.
**Valuables:** cash x4, prize toy x2, token jar x1, about $108 (budget 260 with antique 150 once). Antique: `FC_C2_FredbearDinerSign` in the Stage (once).
**Edge cases:** the vent crouch ceiling is 3.2 studs (`VentService`): nobody can carry a two-handed valuable through a vent. Carrying a clue does not slow movement. 
**Acceptance:** (1) all clues reachable on foot and the vent route for BB; (2) Balloon Boy never steals; (3) Foxy absent at 1 and 2 players, present at 3, charge at 26; (4) the Parts and Service room contains the four old animatronics on the wall, switched off, within 6 studs of the label; (5) the sneak-out can be solved by vent, side door or by waiting; (6) MapAudit baseline for Night 2 was zfight 85, clip 890 (visible-into-visible only about 2): not worse after the layer.

## Ch3 Fazbear's Fright (Night 3 map)
**Map:** `StoryMaps.Night3` (`Night3Map`, 4,288 parts, x -99..133, z -4..192, basement y -53, 14 vent ducts). **Live problems (audit F7):** **0 `HideSpots`, no named rooms**; the Story copy was cleaned (zfight 175 to 0, floating 40 to 17, sunk 24 to 9, clips 976 to 56). **Task P0-03b-N3:** survey the map from above and from player height, name 6 areas (office, arcade, entrance hall, party tables, stage, basement) and write them into `PROGRESS.md`; **add 6 story-layer hide spots** `hs3_01..06` (costume crate, ticket booth, locker, under-table tarp, arcade cabinet gap, basement shelf) using the live `HideSpots` model pattern; the Classic vent system (`VentCrawl`, crouch-only) stays. `ScrapSpots`: 49 (reuse as valuables). Springtrap HOME (37.5, 0, 131.2).
| Id | Clue and place | Hints |
|---|---|---|
| `c3_deck` | reel-to-reel deck playing the glitching voice (the office area) | "Something is playing a recording." / "A reel-to-reel in the office." / glint |
| `c3_proof` | the scripted proof: walkie on a table in view of Springtrap standing still ("I'm right here, kiddo") | scripted, no hint; spawns when the crew first sees him at 40+ studs through a window or gap |
| `c3_cap` | Toby's red cap and crate stamped "Return to: the house on Sycamore Road" (storage behind the arcade) | "Toby lost something red." / "Storage behind the arcade." / glint |
**Roster:**
| Springtrap (`SpringtrapBrain`) | sight 48 / 55 deg / close 7, notice 0.5, HEAR_MULT 1.6, stalk near 30 / follow 24 / lose 42 / max 35, ambush 8, sprint burst 3.2 for 2.5 s then 6 s cooldown, LOSE 6, CATCH 5.6, CHASE 2.6 (about 15.6), SWIPE 55, lurks, no door scare |
|---|---|
| Story Ch3 start values | `speedMul` 0.9, `hearingMul` 1.0, burst unchanged, `giveUpTime` 6 s; **lure:** a `Lure` event (the walkie at beat `b3`, or a thrown noise maker) sets his target for 6 s; he never leaves the building |
**Sneak-out `b3`:** the office walkie calls "Sam? Come back, Sam" in Toby's voice; Springtrap turns toward it. Players use that window to leave; if he sees them he chases normally.
**Valuables:** cash x4, token jar x2, plush x1, arcade board x1, toy x1, about $195 (budget 340 with antique 150 once: `FC_C3_TicketBoothBell`).
**Acceptance:** (1) 6 named areas written down and 6 hide spots reachable (check with `MapReachable`); (2) the proof scene triggers only once per save and only when Springtrap is truly in view and silent; (3) he never deals damage while the walkie lure is active and the player is hiding; (4) the basement stairs and vents do not trap a crouching player (pinch 0); (5) Night 3 map copy still at or below the cleaned MapAudit numbers.

## Ch4 The old house on Sycamore Road (Night 4 map)
**Map:** `StoryMaps.Night4` (`House` + `BedroomMap2`, two floors, x -108..40, z 37..197, y 0..49; cleanest map: dup 0, zfight 0, clip 0, float 0, sunk 0). Markers: `PlayerSpawn` x6 on the porch, `EnemySpawn` (Garage, UnderStair, Den, UHall_North, ChildBed_Closet, Master). Live hide spots 8 (`Locker_UpperHall3`, `Foyer8`, `Garage2`, `Foyer4`, `Den1`, `Playroom6`, `Kid27`, `Kid25`).
| Id | Clue and place | Hints |
|---|---|---|
| `c4_blueprint` | PROJECT: UNDERSTUDY blueprint (**the den** has no "study": add a story-layer desk to the Den) | "Somebody planned this." / "A desk with blueprints, downstairs." / glint |
| `c4_wrapper` | Toby's note on a granola wrapper inside the kid's closet (`ChildBed_Closet`, crawl or crouch in) | "Toby fits where monsters can't." / "A kid's closet upstairs." / glint |
| `c4_keys` | ring of keys and the "Seal the room" letter (**garage** (or attic if the survey finds one)) | "Keys hang in the garage." / "Check the garage walls." / glint |
**Roster (live constants):**
| Animatronic | Live | Story Ch4 start values |
|---|---|---|
| Nightmare Fredbear (`workspace.Freddy`, FreddyBrain v3) | SIZE 0.75, sight 30/50 deg, notice 0.9, HEAR_MULT 3.2, LOSE 6, CATCH 5.6, CHASE 2.25, SWIPE 55, HOME (-33.15, 0, 140.8), HomeFloor 1 | as live; `giveUpTime` 6; garage door service lure kept |
| Nightmare Chica (`workspace.Springtrap`, SpringtrapBrain + ChicaRules) | sight 48/55, notice 0.15, HEAR_MULT 1.6, CHASE 2.6, sprint 3.2 for 2.5 s, HOME (-47.15, 26.35, 182.92), HomeFloor 2; **targets only players carrying 2+ scrap** | **valuables count as "scrap" for Chica**; clues never do; as live otherwise |
| Nightmare Foxy | unseen until a dark corner 28 to 60 studs away; charges after 10 s of line of sight; windup 0.7; charge 26; flash 1.5 s makes him vanish; first spawn 30 s | active at **3+ players only** |
The Freddle swarm (archived in the live game) is not used.
**Sneak-out `b4`:** all house lights die except one hallway lamp; Fredbear and Chica `speedMul` +15% for the beat; each lamp-lit hallway tile is a safe lit lane for 10 s (flashlight on Foxy still works).
**Valuables:** cash x5, toy x3, token jar x2, plush x2, arcade board x1, about $275 (budget 420 with antique 150 once: `FC_C4_FamilyPhotoFrame`).
**Acceptance:** (1) the desk, closet and key spots are reachable by crouch (the closet) and on foot; (2) Chica ignores a crew that carries only clues; (3) the outside chase cap (`N4OutChaseMax 30`, give-up 3.5 s) still holds so nobody is chased to the street forever; (4) lights-out beat never leaves a fully dark room without the lamp lane; (5) 4-player run has Foxy and 3 roamers without frame drops under 45 fps on a mid-range phone.

## Ch5 The Safe Room (Night 1 map, revisit)
**First task (F9):** inspect the live `Saferoom` room in `PizzeriaMap` during P0-03b. If it can hide behind a painted-over wall section, reuse it as the Safe Room; if not, build `StoryLayers/Pizza1/SafeRoom` as written in `05-technical.md` s7. Wall prompt "Use Safe Room Key" at the back hallway poster; the key is `keyItems.safeRoomKey` in the save.
| Id | Clue and place | Hints |
|---|---|---|
| `c5_tape` | Afton's last tape on the shelf | "The room has a shelf." / "A tape on the Safe Room shelf." / glint |
| `c5_plush` | Golden Fredbear plush ($800, once per save) | "Something shiny at the back." / "A gold plush by the balloons." / glint |
| `c5_walkie` | the crackling walkie at the charger | scripted by proximity, no hint |
**Roster:** Freddy at Classic Normal with `speedMul` 0.9, `hearingMul` 0.9; Bonnie at Classic with Story `speedMul` 0.9, freezes under a flashlight beam or a working lamp; both `canLeaveBuilding` false. **Sneak-out `b5`:** Bonnie waits in the back hallway by the exit; only moves when unwatched; keep a light on her (blink meter applies: a player's blink can let her reposition, as live).
**Valuables:** cash x3, token jar x2, plush x1, arcade board x1, animatronic part x1, toy x1, about $248 (budget 250) plus the Golden plush $800.
**Acceptance:** the Safe Room is closed in Classic play (the wall prompt exists only in Story); the plush cannot be sold twice (`flags.goldenPlushSold`); Bonnie never spawns inside the Safe Room.

## Ch6 Wrecked (Night 2 map, revisit, the chase)
Design in `03-story/06-chase-set-piece.md`. **Ids:** `c6_sketchbook` (the only clue), cutscenes C5 to C9, hazards `hz6_01..14` by segment, checkpoints `cp6_seg1..6`.
**Speeds (audit F11):** the player is forced to 24 studs/s (jump and duck buttons only); the Understudy rubber-bands to start 30 studs behind, speeds up if the lead player is over 45 ahead, slows under 15. **No roaming animatronics** in the wrecked map.
**Hint:** `h6_sketchbook_1..3`: "Something dropped a book." / "Check the office desk." / glint.
**Valuables:** cash x3, toy x2, token jar x2, about $118 (budget 120).
**Acceptance:** (1) first-attempt fail rate under 30% in each segment over 10 testers (`chase_*` analytics); (2) at 4 players, all can jump and duck at once without input loss; (3) the hazard spacing rule (at least 1.4 s, 34 studs, between two hazards) holds on the built track (measure with a script that walks the path at 24 studs/s); (4) every hazard is lit and visible 3 s ahead; (5) paid revives return to the start of the current segment; Golden Freddy is hidden; (6) reduce-flashing setting replaces the strobe; (7) retry restores the sketchbook state.

## Ch7 Where It Sleeps (finale)
Design in `03-story/07-act1-finale.md`. **Ids:** `c7_showbill`, `c7_drawing`, `c7_curtain` (objective), phase checkpoints `cp7_a`, `cp7_b`, `cp7_c`, fuses `fz7_1`, `fz7_2`, lift `lift7`, cutscenes C11 to C14.
**Toby's animatronic start values (P):** hunts by sound within 40 studs, walk 12, burst run 24 for 2 s every 8 s, opens hide spots (spends 2 s), crawls through vents, flinches 1 s under a flashlight beam (0.7 with the Temu torch), never leaves the pizzeria until phase C. Freddy and Bonnie wake in phase B with Ch5 values. **Phase C:** he crawls at 18 across the asphalt; the ignition hold is 3 s by any player in the cab while others hold beams on him.
**Hints:** `h7_showbill_1..3`: "The Safe Room door has something taped." / "A bill on the Safe Room door." / glint; `h7_drawing`: "The workshop has a crumpled page." / "Look near the benches." / glint.
**Valuables (workshop layer):** antique endoskeleton parts x2, one old costume head (arcade-board value), toy x1, about $198 (budget 200).
**Acceptance:** (1) each phase restarts at its own checkpoint after a full-crew death; (2) no softlock if the fuse carrier dies; (3) paid revives never put a player next to Toby's animatronic; (4) the Temu Flashlight flinch (0.7 s) and Taser effects (2 s) are as `04-systems/04-currencies-and-robux.md`; (5) rewards (Act 1 badge, 500 CR, "Faz-Talkie", Toby's cap) fire once per account; (6) all kid-safety rules in the finale file s1 hold (no gore, copied face).

## Van hub and travel (applies to every chapter)
**Acceptance:** (1) the van saves cash and clues when a living player reaches it with them; (2) C3 and C3b leave the hub with the save written; (3) GPS bubbles unlock with a sound and a "!" only after the chapter's unlock event; (4) a guest joining the hub sees the host's slot banner; (5) travel to a location loads the map during C4 with no hitch above 200 ms; (6) a revive purchase can never be prompted in the hub (nothing to revive).

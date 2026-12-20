# Night 4 nightmares (haunted house, place 111983232059145)

**Status 17 Dec 2026, 21:00 ET (u118, Night 4 place v142): playable solo in Studio with all four threats; u117 AI, map and exterior fixes in. NOT published; never had a real 2-player run.** Publishing needs quindejason's OK. Brady's target: publishable by **Sat 19 Dec 2026**.

Source: Brady's handoff "Night 4 and cosmetics handoff" (17 Dec 2026), written up here by Brady's Claude on 18 Dec 2026. **The live state is in Studio (Team Create), not here: open the place and read the scripts there before changing anything.** Robux items for Night 4 (u116) are in [`../night4_cosmetics/README.md`](../night4_cosmetics/README.md).

## Places and versions (17 Dec 2026 after u118, all saved, none published)
| Place | Place id | Saved version |
|---|---|---|
| Lobby | 105872289367070 | v503 |
| Night 1 | 139034145196316 | v396 |
| Night 2 | 123299741456715 | v333 |
| Night 3 | 133237505331886 | v208 |
| Night 4 (haunted house) | 111983232059145 | v142 (v170 after u124) |

Universe 10775635031, group 965559933. Update tag: **u116** (controls were u115).

## Map
- House from the old Night 4 place, shifted (0, +4, +151), about **1.8x normal scale**, and since u124 rooms are a further **1.25x** wider/longer and 1.1x taller (see u124 below). Van parked on the street at its Night 3 coordinates, so ArrivalCine, VanRamp and VanZone are unchanged.
- All house doors removed except the hiding wardrobes.
- **37 scrap spots**, **8 wardrobes**, a van zone. Loot is sparse near the door and richer deeper in, measured by walking distance from `VanZone.DOOR_INSIDE`. Pieces worth 60+ get a gold highlight.
- About 70 floating or clutter props moved to `ServerStorage.Backup_u116_MapCleanup`.
- `N4SpawnGuard` pulls anyone outside VanZone back to `SafeSpawn` before `ArrivalDone`.
- `ServerStorage.MapReachable` regenerated for the house (1.875 grid, 3,346 cells).
- Other fixes: 29 wall lights have shadows off; the van rear doors' `ClosedCF` corrected; a stray SpawnLocation disabled; the flashlight re-arms after films and teleports.

## Scale
- Players are **1.3x** (`ServerScriptService.PlayerScale`).
- Fredbear and Foxy are 12.5 studs tall, Chica 12, so they fit the doorways (15.3 tall before u124; ~16 tall x 11.2 wide since u124). Freddles are 1.4x. Brain eye heights were scaled to match.

## Threats
Animatronics: 16 rigid MeshParts + Motor6Ds each, built by `ServerStorage.N4Builder` from `ServerStorage.N4_Animatronics` (Brady's supplied models, converted from Sketchfab, uploaded by Studio import under group 965559933). Animated procedurally on the client: `ReplicatedStorage.N4Gait` (symmetric copy of SpringtrapGait) + SpringtrapStyle, run by `FreddyView.addN4`. **Claude does not author animations or jumpscare scenes for these characters.**

| Threat | Workspace model / script | Behaviour (u116 values) |
|---|---|---|
| Nightmare Fredbear | `workspace.Freddy` / `FreddyBrain` | Hunts by sound only. Chase speed 12.6 x difficulty. **u125:** home floor = ground floor; follows a fleeing player up the stairs, walks back down after losing them (see "u125 home floors"). |
| Nightmare Chica | `workspace.Springtrap` / `SpringtrapBrain` + `ChicaRules` | Only targets players carrying 2+ scrap (`CarryCount`). **u117:** detects by a line-of-sight ray from her eyes to the player's head or chest; chases anyone she sees carrying 2+ scrap (starts in 0.3-0.4 s) at 8.4 x difficulty, and stops within 0.1 s once they carry 1 or fewer, or after the usual lose-interest time out of sight/reach. Freezes while observed. 0.9 s grace before her first strike. Players with 2+ who see her drop everything (`ServerStorage.N4DropScrap`). **u125:** home floor = upper floor; follows a fleeing carrier down the stairs, walks back up after losing them (see "u125 home floors"). |
| Nightmare Foxy | `workspace.Foxy` / `FoxyBrain` + `ServerStorage.N4FoxyCorners` | **u117:** spawn spots are scored (dimmest, player in his line of sight, beside or behind the player, not in the beam), at least 20 studs away; none near the entrance or in the first 45 s. Sits still (hidden while `Active=false`). 1.5 s of flashlight makes him flicker away (same flicker as the tutorial). 10 s of line of sight makes him charge at 21 x difficulty. Relocates after 40 s unseen. |
| ~~Freddle swarm~~ **archived u132** | was `FreddleService` (server) + `FreddleView` / `FreddleCue` (client), `N4FreddleTemplate` | **Not in Night 4 since u132 (19 Dec 2026, Hannah).** Code and model kept in `ServerStorage.Archive_u132_N4Freddles`; how to restore: `archive/night4_freddles/README.md`. Old behaviour: inside the house only, fills in 50 s, flashlight clears in 0.4 s, gnaws for 2-5 dps instead of killing. |

u117 values replace the u116 ones (Foxy 4.5 s stare / 2 s flashlight); these replace the older ones in this file (Foxy 8 s / 20-35 s cooldown, Freddles 25 s / ~1 s).

Jumpscares: FreddyJumpscare variants (Fredbear slow loom, Chica lunge, Foxy pounce); Freddles in FreddleView. Audio cues: `FoxyCue`, `FreddleCue`.

## u117 fixes (17 Dec 2026, evening)
- **Stairs:** all animatronics path up and down (two starter steps added at the bottom, rail moved so it no longer clips); every stairs path test passed.
- **Tutorial tape:** puppets no longer sink into the floor (feet within 0.02-0.26 studs over a full run; Fredbear was 2.3 under).
- **Rooms:** the "thing stacked on the couch" was a floating blanket slab (moved to backup); 6 backwards props turned round (sofa, china cabinet, Den TV, wardrobe, bed headboard, playroom bookshelf); backyard stoops reach the ground (no air gap).
- **Outside:** the big white object was two giant unused flashlight-skin showcase models (lantern, Xmas tree) floating over the backyard, moved to backup. Players can walk all the way round the house (gate in the back fence); hedges, invisible walls and ROAD CLOSED barricades stop the street (max jump 3.9 studs, can't clear the hedge). Van arrival film still works.
- Backups: `ServerStorage.Backup_u117_*` in each place. Full report with 45 before/after shots on Brady's PC: `RobloxGames/night4_models/u117_report.md` and `qa_u117/`.

## u118 fixes (17 Dec 2026, late evening)
- **Taser card over films (all 4 nights):** the van film hid the HUD once at its start, but the INFINITE TASER card re-enabled itself every frame. It now stays hidden during any film; the drive-off film now hides the HUD too and restores it after.
- **Controls list (all 4 nights):** the bottom-left list was already in Night 4 (fades after 60 s, ALT shows it); the drop line only showed while carrying scrap. Every night now always shows "HOLD G  Drop everything"; hold G / hold X on a pad drops all scrap, phones get DROP ALL. Nights 1-3 had no drop-everything before (Night 2 test: 3 of 3 dropped).
- **Kids' closet:** both buttons removed (backup); press E on the door (same short hold as hiding), from the room or inside. All 8 hide lockers re-tested. No other doors had buttons.
- Report and screenshots on Brady's PC: `RobloxGames/night4_models/u118_report.md`, `qa_u118/`.

## u120 fixes (18 Dec 2026, reesesbowls' playtest; these replace the older values above)
- **Freddles:** the beam check runs on the client against the Freddles it draws (`FreddleView` -> RemoteEvent `FreddleLit`); `FreddleService` times it (0.4 s). Don't go back to a server aim check: the server doesn't know where the drawn swarm is.
- **Foxy:** "in the house" = the union of `Facility.Walls.Floors.Floor_*`. If you add a room, name its floor `Floor_<room>`, or he won't go in it. The porch slab is `PorchFoundation` and must not start with `Floor_`. Players need 8 s inside before he can pick them.
- **TV static** (`OldCamera`): same floor only (fades over 7-12 studs of height).
- **Chase roar** (`N4AnimatronicAudio`): the clip is a reversed scream that stops dead at about 5.3 s, so it is faded out over 3.2-5.2 s of the file and is not restarted while playing. The jumpscare scream (`Audio`) is deliberately left as it was.
- **Z-fighting:** nudged parts keep their old size and position in the attributes `u120_Size` / `u120_CF`. When adding trim, overlap it or leave at least 0.03 studs; don't line faces up exactly.

## u124 map scale 1.25x (19 Dec 2026, Hannah's Claude; these replace older sizes above)
Asked by Hannah: "Scale up the map 1.25x ... rooms wider, longer, slightly taller, door frames a good size for animatronics, stairs more comfortably usable, bigger with more space in front. Also all loot has a light outer outline." Night 4 only (no other place uses this map). Saved as Night 4 v170, not published. Workspace attributes `U124Scaled`, `U124Doors`.

**Backup:** `ServerStorage.Backup_u124_MapScale` holds clones of `GameplayMarkers`, `BedroomMap2`, `House`, `Facility` (minus the Van), `MapReachable_before`, `N4FoxyCorners_before` and a `Scripts` folder with every script edited (FreddyBrain, SpringtrapBrain, FoxyBrain, FreddleService, DoorScare, GameLoop, ChicaRules, N4SpawnGuard, HideSpots, ClosetDoorServer, VanZone, ClosetDoorRig, HouseAmbientAudio, OldCamera, TutorialTape, FrightFrontFx, ScrapHighlight, FreddleView). To undo: delete the live folders and move the clones back (and the scripts' Source).

### The mapping (`ServerStorage.N4ScaleTool`, ModuleScript, comments explain it)
- Anchored at the front/east of the house so the porch, front door, street and van stay put. Continuous piecewise-linear map:
  - x in [-77.6, 38.6] -> 38.6 + 1.25 (x - 38.6); west of -77.6 shifted -29.05 (the rooms past the old west wall keep their size and slide out).
  - z in [69.4, 196.3] -> 196.3 + 1.25 (z - 196.3); north of 69.4 shifted -31.725.
  - y: ground floor top y = 4 is fixed. 4..22 x1.1 (ground storey 18 -> 19.8), 22..24.5 shifted (floor slab keeps its thickness), 24.5..43 x1.1, above 43 shifted +3.65. Upper floor top 24.5 -> **26.30**. Ceiling 22 -> 23.80, 43 -> 46.65.
- So rooms are 1.25x wider and longer and 1.1x taller. The whole house footprint grew west and north (back). The front wall, porch, street, van, ArrivalCine are unchanged.
- **STRUCT parts** (walls, floors, ceilings, trims, roof, fence, hedges, bounds, door leaves, bedroom shell meshes): every dimension of 1.05+ studs is mapped end to end (corners stay joined); thin dimensions (wall thickness, trim depth) keep their size and move with their wall. Rotated parts are re-orthogonalised. 2,824 parts.
- **RIGID units** (furniture, lamps, props, wardrobes, landscaping, neighbours' houses, gameplay markers): keep their size, move by one offset. Props sitting on another prop ride with it; props within 1.5 studs of a wall snap to the same wall; others take the mapped centre. Ceiling-mounted ones stay on the ceiling. Rugs scale 1.25 in X/Z. 467 units (62 riding on furniture, 25 bedroom mesh clusters).
- **Not touched:** Van, TimeHub, HorrorSetup, Baseplate, animatronic rigs, Plush Freddy, spawns, the street/road band, the houses across the street.

### Doors and door frames
- All **17 interior doorways** (models named `Wall` in `GroundWalls`/`UpperWalls`) were widened 1.25 studs each side after the scale: clear opening about **11.2 wide x ~16 tall** (was 7.2 x 14.5 before u124). Fredbear (12.5 tall, ~4.5 wide) and Foxy clear them with room to spare. Exterior doors (`ExtWall`/`Siding`) not widened.
- The linen closet and the kid 2 closet openings were put back to their scaled width (~9.6) so the existing door leaves still fill them.
- `House.Doors` leaves were mapped as STRUCT and their `Hinge` attribute + WorldPivot remapped, so `HouseDoorServer` still swings them correctly. `UnderStairDoor` moved into the new under-stair wall (x -9.8..-1.87), `Locked=false`.
- **Pre-existing bug fixed:** `BedroomMap2.ClosetDoor` (bifold) kept its hinge attributes `H`/`F0` from before the +151 z house shift, so it swung around a point ~150 studs away. Re-derived (old x, floor, z+151), then mapped. Rest1/Rest2, L1/L2 x1.25, CY 9.13. Rig.pose closed error 0.000. Attr `U124=true`.

### Stairs (`Facility.Walls.Stairs`, attr `U124Stairs`, `U124Pitch` 25.9)
- Rebuilt as one straight flight along the north wall: 20 risers of 1.115 studs, going 2.3, **pitch 25.9 deg (was 32)**, width **11.4 studs (was 9)**, from x 27.6 (bottom, y 4) to x -16.1 (top, y 26.3), z 40.16..51.55.
- Treads, runners, nosings and risers are non-colliding visuals; one invisible `StairRamp` collider runs through the tread nose line, so players and pathfinding get a smooth slope.
- About 10 studs of clear floor in front of the bottom step (to the east wall at x ~37.6) and a full-width landing at the top (the upper floor opening was cut back: `Floor_UpperHallW` and `UpperSlab` split, attr `U124Opening`).
- Handrail at z 51.3 with one baluster per tread, newel post at the bottom, gallery guard/rail extended to the new opening edge. Stringers stop 0.3 studs past the bottom riser (no poking onto the floor). Under-stair closet wall with the door hole.
- Kept from before: `GalleryGuard`, `GalleryPost` (moved to x -15.35), `GalleryRail`, `GalleryShoe`, `StairwellFascia`, gallery balusters (+6 new).

### Scripts and data remapped (attr `U124Mapped` on each script)
- Only Vector3 literals inside the old house box (x -80..40, z 66..200) were mapped: `TutorialTape` 26, `FreddyBrain` 29, `SpringtrapBrain` 31 (route Y 24.55 -> **26.35** upstairs, y 0 kept downstairs), `FrightFrontFx` 1, `VanZone` 2 (`DOOR_INSIDE/OUTSIDE`), `DoorScare` 1, `FreddleService` 2 (`HOUSE_MIN/MAX`).
- **Pre-existing bug fixed:** `HouseAmbientAudio` HOUSE/NOTCH/HARD/CARPET boxes were still in the pre-shift coordinates, so indoor detection never matched. Converted (x, y+4, z+151) and then mapped.
- `N4FoxyCorners` 81 -> 70 (3 were on the old stairs, 8 had no floor or no body clearance after the move).
- `ServerStorage.MapReachable` regenerated: 5,081 cells (1.875 grid, both floors).
- **Scrap spots:** each of the 37 `Facility.ScrapSpots` re-seated on the same furniture part it sat on before (matched through the backup clone), then every spot checked by raycast. Some spots were already floating before u124 (chairs/sofa/recliner were moved in u116 without their spots): sofa and recliner spots now sit on the cushions, coffee table spots on the coffee table; the Master and Kitchen "Chair" spots had no chair any more and now sit on the floor. All 37 now within 0.15 studs of their surface (attr `U124Fixed` on the folder).
- Spot names say `Room_Furniture_n`, but furniture names repeat (two `Nightstand`s, five `Chair`s), so don't match spots to furniture by name.

### Loot outline (`StarterPlayerScripts.ScrapHighlight`, `-- u124`)
- Every piece of scrap (anything with attribute `Scrap` in `workspace.Scrap`, so spawned and dropped loot alike) wears a thin soft-white **outer** outline: `Highlight` FillTransparency 1, OutlineColor (255,245,225), DepthMode Occluded (never through walls).
- OutlineTransparency ~0.72 from across a room, 0.4 within 16 studs or when the camera points within ~10 deg of it ("looking right at it"), 0.25 with the pick-up prompt up, 0.1 while holding E. Fades out between 60 and 70 studs. A slow tiny pulse.
- Top-tier (`ValueOutline` from `GameLoop.dressScrap`, value >= TOP_VALUE) and "Golden" event loot keep a gold outline.
- One Highlight per item, ~24 items per night: under Roblox's 31-Highlight limit, but adding many more always-on Highlights in Night 4 could push other Highlights (radar, Glamrock Freddy) out.
- Before u124 it was gold, ~0.97-0.67 and invisible past 24 studs (u50 request by reesesbowls to make it faint). If it feels too strong, raise the 0.72 / 0.4 numbers at the top of the render loop.

### Pathfinding check (Edit mode, 18 room centres, all 153 pairs incl. up/down stairs)
- AgentRadius 2.25, height 8.75 (Fredbear/Springtrap/Chica brains): **153/153**. Radius 1.75, height 11 (Foxy): **153/153**.
- Radius 2.25 with height 12.5 (true rig height): 121/153; the upper hall and child bedroom fail because of the low `BedroomMap2` mesh ceilings. The brains use 8.75, so this does not block them; left as is.
- Before widening the doors, radius 2.25 split the house into two parts (Foyer/Living/Study/Porch vs the rest) at a 9-stud doorway near z 124.7.

### Playtest (solo, Studio)
- Night starts, loot spawns on furniture, Chica and Fredbear hunted and killed the test player (brains run, no new errors). Console only shows old warnings (archived sound asset 7194767686, `FrontSignFlicker` waiting for `ParkingLot.Facade`).
- **Not tested:** walking the stairs by hand in play mode, 2 players, phone. The tutorial tape path was remapped but not watched end to end.

### Known leftovers / for the clipping thread
- `u120_CF` / `u120_Size` attributes (~850 parts) are now stale (pre-scale values). Don't use them to undo.
- `OldCamera` storey-gap comment says 20.5; it is now 22.3 (`FLOOR_SAME` 7 / `GONE` 12 still work).
- The west end of the front sidewalk now runs ~29 studs past the road end, outside the bounds (cosmetic).
- Not checked for clipping: every small prop that snapped to a wall next to a widened doorway.

## u125 home floors: Chica upstairs, Fredbear downstairs (19 Dec 2026, Hannah's Claude)
Asked by Hannah (fix 4 of her list): "Chica wanders the second floor only, but will follow the player down the stairs if they try to flee; if Chica loses interest and isn't actively aggroed onto any player she makes her way back to the second floor, so she prefers it. Any time she isn't actively chasing a player she should be wandering second floor or trying to make her way back. Foxy should be a threat across the entire map, and Fredbear should wander first floor and prioritize it, but also be able to chase the player up the stairs following the same rules as Chica. Freddles are a threat across the whole map but we may scrap them completely."

Night 4 only. Saved as Night 4 **v177** (v173 was an intermediate save of the same work; the map-clipping fix saved in between), not published. Scripts carry attr `U125HomeFloor=true`. Foxy (`FoxyBrain`) and Freddles (`FreddleService`) are **not touched**: whole map, as before. No map geometry or props were changed by u125.

**Backup:** `ServerStorage.Backup_u125_HomeFloor` holds disabled copies of `SpringtrapBrain` and `FreddyBrain` exactly as they were in v170 (before u125). To undo: paste their Source back into `ServerScriptService.SpringtrapBrain` / `FreddyBrain` and delete `ServerScriptService.HomeFloor`. (Or just set the model attribute `HomeFloor` to 0 on `workspace.Springtrap` / `workspace.Freddy` at runtime to switch the rule off without undoing anything.)

### How it works
- New ModuleScript **`ServerScriptService.HomeFloor`** (reference copy in this folder: `u125_HomeFloor.lua`). It decides which floor a point is on, filters spot lists by floor, finds the stair landings and tracks progress on the walk home. All tunables are attributes, read live:

| Attribute | On | Default | Meaning |
|---|---|---|---|
| `HomeFloor` | model (`workspace.Springtrap` = Chica, `workspace.Freddy` = Fredbear) | Chica 2, Fredbear 1 (set by the brain at startup if missing) | 1 ground, 2 upper; 0 = no rule (old behaviour) |
| `OffFloorSearch` | model | 8 s | after losing a chase off her floor, how long she searches there (time counted only while she is actually off her floor and in `investigate`) |
| `ReaggroDist` | model | 14 studs (flat) | while walking home, a player on her current floor this close still sets her off again |
| `HomeStuckTime` | model | 8 s | no progress for this long on the walk home: re-plan the path; 2.5x this (20 s) **and nobody watching**: placed on the home landing (last resort, counted in `HomeFallbacks`) |
| `N4FloorSplitY` | workspace | computed: (ground floor top 4.0 + `Floor_UpperHallW` top 26.3) / 2 = **15.165** | world Y splitting the floors. Computed from the parts, so it follows another rescale |

Debug attributes written every frame on the model: `Floor` (1/2, from her feet), `Homing` (true while walking home), `HomeFallbacks` (count of stuck teleports; 0/missing in every test).

- **Floor of a point:** feet / floor points by world Y against the split. Players: `HumanoidRootPart.Y - 2.5`. The brains' feet are `FLOOR + py` (`FLOOR` is the Baseplate top, -0.05).
- **Stair landings:** `HomeFloor.landing(f)` reads `Facility.Walls.Stairs.StairRamp` (the invisible collider): top end + 6 studs on the upper floor = (-23.47, 26.35, 45.9) on `Floor_UpperHallW`; bottom end - 5 studs = (33.53, 4.05, 45.9) on `Floor_StairHall`. Pathfinding (r 2.25 h 8.75, the brains' agent) succeeds landing to landing both ways, Den -> upper landing, Playroom -> lower landing.

### Changes in `SpringtrapBrain` (Chica) and `FreddyBrain` (Fredbear), all marked `u125`
Both brains got the same edits (Fredbear has no `stalk` state, so that part is Chica only).
1. `require` of `HomeFloor` and the default `HomeFloor` attribute, just before `local VanZone = require(...)`.
2. Helpers in **one table `HF`** just before `-- validate lurk spots`. Why a table: **SpringtrapBrain is at Luau's 200-locals limit at the top level**; adding plain `local function`s broke it ("Out of local registers when trying to allocate pickStart"). Add new top-level state to `HF`, not as new locals. `HF.home()`, `HF.mine()` (her floor), `HF.off()`, `HF.on(point)`, `HF.list(spots)` (only home-floor spots; falls back to all if none), `HF.seat(spot)` (feet height for a teleport onto that spot), `HF.eligible(hrp)`.
3. **Who she can start chasing (`HF.eligible`, in the sight loop):** while chasing/stalking, anyone (the chase is never cut by floors). Otherwise only players on her home floor. Off her floor: while she is still searching for them (`investigate`) anyone she sees on that floor; while walking home only someone on the same floor within `ReaggroDist`. Players on the other floor never start a chase (Fredbear no longer hears/lunges at people walking right above him; Chica no longer notices carriers below the gallery).
4. **Hearing:** a noise (player or `NoiseBus` plush) that isn't on her home floor is dropped unless she is chasing (`HEAR_IN_CHASE` still tracks a fleeing target by ear across floors).
5. **Roaming goals:** `Hunt.huntGoal`, `Hunt.flank` and the door-scare blink (`DoorScare.pickSpot`) and the sneaky lurk jump (`tryLurk`) only use home-floor spots. `tryLurk` is off while she is off her floor (she walks home, she does not sneak-teleport home). Lures (`workspace.Lures`) on the other floor are ignored.
6. **Following up/down the stairs (the chase branch):** when she has lost sight of her target for 0.6 s and the target is on the other floor, **or on the stair flight (`HomeFloor.onStairs`, ramp footprint + 2 studs) more than 3 studs above/below her**, her `lastKnown` becomes the landing on the floor they went to (`HF.chasedTo`), once per chase leg. She keeps chasing there; if she still can't see them she drops to the normal search (`investigate`) at that landing. Without this she lost every player on the stairs (the ramp breaks line of sight within a second, and she then "reached the last-seen spot" at the stair foot and gave up). The on-stairs check is why a player standing on furniture doesn't send her to the other floor.
7. **Walking home (just before `-- movement goal`):** off her floor and in `investigate` for more than `OffFloorSearch` s -> `patrol`. In `patrol` off her floor she is `Homing`: leg 1 = the landing on the floor she is on (the stair foot/top), leg 2 = the landing on her home floor; patrol's goal is that leg's point (`local goal = (homing and HF.goal) or huntAt`). Progress is measured per leg (flat distance to that leg's point), so walking away from home to reach the stairs doesn't count as stuck (the first single-leg version timed out and teleported her). Stuck: see `HomeStuckTime`.
8. **Starts and teleports land on the right floor:** night start / hold loop / door-scare blink / lurk / the "back inside" fallback of the outside rule now use `HomeFloor.seatY` so an upstairs spot puts her on the upper floor. Before, `groundAt(px, pz, 0 or 4)` dropped any upstairs spot onto the ground floor under it (pre-existing bug for Chica's upstairs lurk spots). Chica's lurk-spot validation now checks upstairs spots at upstairs height.
9. **Chica's start:** first shift `BACK_START` = Kid2 upstairs (-94.03, 26.35, 157.18), was the Garage; later shifts a random home-floor lurk spot (the old `BACK_SPOTS` were Night 1-3 pizzeria coordinates). Fredbear keeps the Study start and `Hunt.pickStart` (now from ground-floor spots).
10. **Dev tool fix (Fredbear):** `FreddyControl` `teleport` used `groundAt(px, pz, 0)`, which put him on the Baseplate under the house when sent upstairs; now uses the point's height like Chica's u117 fix.

### Playtest (solo Studio, server-side checks; place v177)
- **Idle, 45 s from night start:** Chica 45/45 s on floor 2, Fredbear 24 s floor 1 + 21 s in his start hold (never floor 2). Full night with all four threats on, 90 s: Chica not chasing 90/90 s on floor 2, Fredbear 90/90 s on floor 1, no errors.
- **Carrier downstairs, Chica upstairs (10 s):** she stays upstairs and doesn't chase. **Noisy player walking right above Fredbear (12 s):** he stays downstairs, no chase.
- **Walk home (teleported to the wrong floor, nobody near):** Chica Den -> upper floor in 83 s (walks the ground hall east to the stair foot, then climbs; patrol pace); Fredbear Master -> ground floor in 43 s; **0 stuck fallbacks**; both then stayed on their floor for the next 30 s.
- **Chase down (Chica):** carrier (3 scrap) fled from the upper hall down the stairs and west along the ground hall: she chased to the top, followed down (state `investigate`, floor 1 at the stair foot), searched, then walked back up (home 7 s after contact was broken). **Chase up (Fredbear):** player fled up the stairs and into Kid2: he followed to the top landing (floor 2), searched, walked back down (home 6 s later). Foxy/Freddles/the other brain were disabled for these two runs so nothing else killed the test player.
- Test players were moved by script (`PivotTo` steps at ~12 studs/s), so they made no footstep noise; with real running Fredbear also tracks by ear during the chase.

### Known limits / ideas
- At the landing she only finds a player she can see (Chica 48 studs / Fredbear 30, FOV as before). A player who is already far down the hall when she arrives gets away; raise `OffFloorSearch` if that's too easy.
- Mid-flight the floor flips at Y 15.17 (about halfway up the stairs): "home" counts from there and she finishes the climb as normal patrol.
- Freddles: left as they are (Hannah may scrap them).

## u126: no jumping in Night 4, Freddle Buddy roams on its own (19 Dec 2026, Hannah)
Night 4 place saved **v181** (not published). Backup: `ServerStorage.Backup_u126_BuddyNoJump` (old `N4ItemsClient`, old `TouchLayout`, and the old StarterPlayer jump values as folder attributes: JumpPower 50, JumpHeight 7.2, UseJumpPower false).

### Jumping removed (Night 4 only)
Hannah: "remove jumping completely its a horror game, lmk if u think this is a bad idea". Verdict: good call (see "Why" below).
- `StarterPlayer.CharacterJumpHeight = 0` and `CharacterJumpPower = 0` (UseJumpPower stays false).
- New `StarterPlayerScripts.NoJump` (copy: [`u126_NoJump.client.lua`](u126_NoJump.client.lua)): on every character it disables `HumanoidStateType.Jumping`, forces JumpHeight/JumpPower back to 0 if anything raises them, and cancels `Humanoid.Jump`. Watches `ChildAdded` so a swapped Humanoid (Golden Freddy etc.) is covered too.
- **Phones:** Roblox's `PlayerModule.ControlModule.TouchJump` (in this place it lives at `StarterPlayer.PlayerModule`) only shows the jump button when `JumpHeight > 0` and the Jumping state is enabled, so the button is gone (checked in its source in a playtest; not seen on a real phone). `ReplicatedStorage.TouchLayout` still uses the jump button's spot as the anchor for every phone button; **SPRINT moved onto that spot** (`sprint = { x = 0, y = 0, d = 1.9 }`, was `x = -2.35, y = 0.25, d = 1.6`), so the best thumb spot isn't left empty. Golden Freddy's buttons use `use/flashlight/switch/crouch`, unaffected.
- Gamepad A / keyboard Space: do nothing. Playtest: 103 `JumpRequest`s fired while holding and tapping Space, root height change 0.01 studs, no Jumping state.
- **Nothing in Night 4 needs a jump** (tested on the server with `PathfindingService`, agent radius 1.6 / height 5.5, `AgentCanJump = false`, from the street behind the van): all 37 scrap spots and all 8 wardrobes have a floor spot reachable without jumping (the only "jump-only" hit was a false positive: the test point landed on top of the garage lawnmower). Upstairs is reachable by the stairs. The van: walked down the ramp onto the street and back up into the cargo bay with `Humanoid:MoveTo` only (pathfinding can't solve the van ramp even with jumping, but a player walks it fine). The Lobby hedge/barricade note in u117 ("max jump 3.9 studs") now just has more margin.
- Left alone: `Footsteps` still thumps on landing from a drop; `MuteCharacterSounds` still lists `Jumping`; `TouchLayout` comments still say "around the jump button" (it is the anchor).
- **Why it's a good horror call:** no bunny-hopping to dodge animatronics or juke Foxy's charge, no hopping onto furniture to skip their paths, steadier first-person camera (no bob of a jump), and Brady's stairs/props never needed a jump. Downsides found: (1) players lose a "fidget" verb, so the Buddy, flashlight and whistle carry that instead; (2) only Night 4 has it: **Nights 1-3 and the Lobby still jump** (same `StarterPlayer` values there). If Hannah wants it game-wide, copy `NoJump` + the StarterPlayer values + the TouchLayout sprint slot to the other 4 places. (3) If a future map adds a ledge taller than ~2 studs on a player route, players will be stuck: run the no-jump reachability check above after map changes.

### Freddle Buddy: its own life in a ring round you
Hannah: "freddle buddy has his own pathing separate from the player, so he only tries to stay within a radius of the player ... he should also avoid a radius of areas TOO close to the player so its like a donut ... when the player jumps freddle shouldnt jump". Full write-up in [`../night4_cosmetics/README.md`](../night4_cosmetics/README.md#u126-the-buddy-lives-its-own-life-in-a-ring-night-4) and code in [`../night4_cosmetics/u126_FreddleBuddyAI.lua`](../night4_cosmetics/u126_FreddleBuddyAI.lua). **Only the Night 4 copy of `N4ItemsClient` has this; the Lobby and Nights 1-3 still run the u119 follower.**

## u127: invisible Nightmare Fredbear, Foxy T-posing on the radar (19 Dec 2026, Hannah's Claude)
Hannah's list items 6 and 7.

**6. "Nightmare Fredbear was invisible in a playtest."** Root cause: streaming. The server never moves the Night 4 rigs. `workspace.Freddy` (Fredbear), `workspace.Springtrap` (Chica) and `workspace.Foxy` stay in their rest T-pose at the world origin on the server. `FreddyView` poses them on each client at `RootX/RootY/RootZ`. With `StreamingEnabled` on and the rigs left at `ModelStreamingMode.Default`, Roblox decided whether to send their parts from the origin spot, not from where the client draws them. When the client's stream radius shrinks (a low-memory device, memory pressure, or any phone), the origin falls outside it, so the rigs stream out or never stream in. The brain keeps hunting and catching you with no body on screen. The bug hit all three Night 4 animatronics, not just Fredbear.
- Reproduced: `workspace.StreamingTargetRadius = 64` (the floor Roblox drops to under memory pressure), then a playtest: all three rigs had **0 parts** on the client while their brains ran. In an earlier normal playtest Chica's parts were present but sat T-posed at the origin, unanimated (a stale-part race with streaming).
- Fix: the three rigs are now `ModelStreamingMode.Persistent`, so they are always on every client. As a second guard, `FreddyView.addN4` rebuilds a rig's animator if its `Pelvis` instance is ever replaced, so it never keeps posing detached parts.
- Tested at radius 64 (the worst case): all three rigs have their 18 parts, Fredbear and Chica pose at their published roots, and there's a screenshot of Fredbear roaming the ground floor. The radius is back to 1024.
- Rule for later: any model the client animates while the server leaves it parked must be `Persistent` (or `Atomic` with a server-side position that follows it).

**7. "When I use the radar scanner I see one of the animatronics T-posing at the back of the house."** It was **Nightmare Foxy** waiting to spawn. While `Active == false`, `FoxyBrain` publishes `RootX/Z = 0,0`, and `FreddyView` returns early for him, so his body stays in its rest T-pose at the world origin (the back of the house). It was hidden only by `LocalTransparencyModifier = 1`. `MotionRadarClient.animatronics()` took every workspace model with a numeric `RootX` and added a `Highlight` (AlwaysOnTop) to it. Highlights ignore `LocalTransparencyModifier`, so the scanner drew his T-posed outline.
- Fix: `MotionRadarClient` skips models with `Active == false`. On each client, `FreddyView` moves inactive Foxy's whole body to y -2000 (the next active frame poses every part again from the pelvis). `TaserTurretService.animatronics()` also skips `Active == false`, so a turret can't target the empty origin spot. The scanner still marks the active animatronics.
- Tested: a pulse fired while Foxy was inactive marked Fredbear and Chica (`RadarMark` Highlight added) and not Foxy. Foxy's client pelvis sat at (0,-2000,0).

Code copy: `u127_InvisibleRigs_Radar.lua` (changed parts only) and `systems/taser_items/TaserTurretService.server.luau`. Backup: `ServerStorage.Backup_u127_InvisibleRigs_Radar` (FreddyView and MotionRadarClient before the change, disabled). Saved v183, not published. Nights 1-3 untouched: their rigs are server-moved Humanoid-less models from older systems, so check them before copying this.

## u128: Foxy phasing through walls in the tape, Foxy spawning inside walls (19 Dec 2026, Hannah's Claude)
Hannah: "The foxy part in the tutorial is glitched as he phases through the walls" and "Fix the fact that foxy can spawn behind a player in the walls". Night 4 only (Nights 1-3 have their own Foxy/tape and were not reported). Saved as Night 4 **v191 / v192**, not published. Backup: `ServerStorage.Backup_u128_Foxy` (FoxyBrain, TutorialTape, N4FoxyCorners). Code copy of the changed parts: `u128_Foxy_Walls.lua`.

**Tape (CAM 06, the garage).** Root cause: the u124 1.25x scale (x' = 1.25x - 9.65, z' = 1.25z - 49.07) only rewrote plain `Vector3.new(number, number, number)` literals in `TutorialTape`. `botPlace(foxy, -70, 160)`, `guyPlace(guy, Vector3.new(-55, FY, 181))` and every `Vector3.new(x, FY + n, z)` camera/look target kept the old numbers. After the scale, Foxy stood in the garage and the stand-in in the living room, and `botGo` walks a straight line, so he walked through the garage wall. The same bug had every scene slightly off. Fix: all 5 Night 4 scenes remapped (table in `u128_Foxy_Walls.lua`). CAM 01's run was also re-routed west, because the old route is now inside the u124 under-stairs closet (`Walls.Stairs.ClosetWall`). Every scripted walk was checked with a body-height ray sweep (9 rays per path, radius = the actor's): all clear. The CAM 06 shot was staged in Edit and screenshotted from the tape camera: Foxy and the stand-in in the garage, nothing between them.

**Spawns inside walls.** Root cause: `FoxyBrain` spot search only checked that the floor under a spot was a `Floor_*` rectangle (those run under the interior walls) and that walls were close (3+ of 8 rays). It never checked whether his body fits there. Of the 583 spots it kept, 438 had his body inside a wall, baseboard, curtain, wardrobe or bed. The u117 score also gave the most points for spots dead behind the player. Fix:
- `bodyFits(c)`: a 5 x 11.3 x 5 box from 0.7 above the floor must touch no solid part and no visible part (except big non-solid shells such as `BedroomMap2.Room`, because the test uses bounding boxes).
- `settle(c)`: a clipping spot is nudged 1.5 or 3 studs out (8 directions) before it is dropped. Result: **399 spots (254 nudged), 184 dropped**. Attributes on `workspace.Foxy`: `SpawnSpots`, `SpawnRejected`, `SpawnNudged`.
- At spawn time the top 6 scored spots are re-checked with `bodyFits` and need a navmesh path (radius 1.75, height 11) to the mark. So no sealed pockets or wall cavities.
- Facing score: the edge of the player's view (60-130 degrees off their facing) is best (1.0). Directly behind is 0.55 and dead ahead is 0. He still turns up where you aren't looking, but turning your head catches him, and the 10 s stare / 1.5 s flashlight timing is unchanged.
- Charge: when a repath fails he used to run straight at you, through walls. Now a straight step is taken only when a 1.6-radius spherecast is clear. Otherwise he waits for the next repath, and after 2 s stuck he flickers away.

**Tested (Studio playtest, solo, other brains off):** 8 stand points across both floors: 7 spawns (the first came before the start cooldown ended), all 7 with a clear body box, 20-27 studs away, each lit away by a held beam. A full charge across the garage: 11 s from spawn to catch, 30 moves, 0 wall crossings. MapAudit (`systems/map_qa`): dup/zfight/clip/float/sunk/pinch/unreach/nojump all 0. `outside` 213 is the yard fence and porch, as before, and no geometry was changed.
**Not tested:** a charge that has to path through a doorway, 2 players, a phone, the tape played end to end in a client (scene 3 was staged in Edit only), Nights 1-3 tapes.

**u128b follow-up (20 Dec 2026, Hannah: "double check that his entire model renders correctly when in the level, and u verified he can't spawn inside walls yeah? And only in spots the player can actually find him?").** Night 4 **v194**, not published.
- Spot audit (playtest server, exact collision shape with `GetPartsInPart`, 5 x 11.3 x 5 box): of the 399 spots, **0 clipped the map**. 6 overlapped a loot item lying there (Bear Plushie, Toy Car, Freddy Mask and similar), and the spawn-time `bodyFits` check already refuses those. **26 were in sealed pockets**: 12 under the stairs inside the closet, 12 in the void past the upstairs east wall (x 30-35, y 25.8), 1 in the linen cupboard and 1 at the Kid2 edge. Neither players nor Foxy could reach them.
- Fix: at load, every spot needs a navmesh path for his body (radius 1.75, height 11) from the foyer floor (`Floor_Foyer`). Failing spots are dropped (`SpawnSealed` = 26, `SpawnSpots` = **373**). The final list is in attribute `workspace.Foxy.SpawnList` ("x,y,z;..."), for audits. If over half fail, which would mean the navmesh isn't ready, the list is kept and a warning is printed.
- Fix: at spawn his **body** must be in plain view of his mark. Two rays go from the mark's head, one to his chest (+6) and one to his head (+10). Invisible colliders are ignored, and furniture or walls block (`bodyInView` / `clearSight`). Before, only his eye-to-player line counted. Up to 10 top-scored spots are tried.
- Note: `ServerStorage.MapReachable` (player cells) is stale for parts of the upstairs (Playroom A/B, the east end of UpperHallE). A player path does reach them. Don't use it alone to decide where players can go.
- Render check (client, playtest): at a garage spawn, all **18/18** parts were present and visible (`LocalTransparencyModifier` 0, `Persistent` streaming). He stood on the floor (parts y 4.3-15.1) within 4.8 studs of his root. A screenshot from the player's eye showed his whole body clear of the shelf and walls. Through a full charge (108 frames, spawn to catch in 11.8 s), 18/18 parts were visible every frame, with **0 frames** of any part inside a visible solid wall part.
- Not re-checked in a client: the tutorial garage shot (u128 checked it staged in Edit).

## u129: outdoor chase and sound hunting (20 Dec 2026, Hannah's Claude)
Asked by Hannah (20 Dec, 19:07-19:19 ET): "Allow animatronics to be able to roam outside so they can catch the player. Also make them responsive to sound." Clarified: *"when it says roam outside, it's just if they have aggro on a player they can leave the building to chase them, but they should prefer being inside like I've said previously. So if they lose aggro they turn around and go back to their preferred roaming area."* And: *"have Chica, when it hears sound from nearby, but it doesn't have direct LOS of a player, hunt down the sound to get LOS of the player, and then once it can see the player, if they have less than 2 scrap, then it doesn't attack them. But if it has 2 or more scrap, it does attack them. But it should still try and find players based on the sound they make, to see if they have scrap."* And: *"make Fredbear more responsive to sound so we can hear it from a further distance away."*

Night 4 only. Saved as Night 4 **v196**, not published. Foxy (`FoxyBrain`) and Freddles were not touched (Foxy stays inside-only by design, u120/u128). Scripts carry `u129` comments.

**Backup:** `ServerStorage.Backup_u129_Chase` holds disabled copies of `SpringtrapBrain` and `FreddyBrain` as they were before u129 (v192). To undo: paste their Source back, delete `ServerScriptService.N4Chase` and `Facility.Solids.Porch.PorchRampNav`.

### What was wrong before
1. **Front porch steps broke their pathfinding.** The 1.2-stud porch risers count as a jump for `PathfindingService` with `AgentCanJump = false`, so every route from the house to the street went out the BACK door and round the whole house (porch to street: 468 studs instead of 16). A brain chasing someone out of the front door either lost them at the door or turned round and ran through the house.
2. **Outdoor props were not solid to them.** `rebuildSolids()` only collected `workspace.Facility` parts, so trees, hedges, streetlights, mailboxes and road barricades (`workspace.House.Exterior`) would have been walked through.
3. **"Outside" only meant the street** (`VanZone.isOutside` = z > 197). The yard and porch counted as inside, so a noise in the yard could draw a calm animatronic out, and nothing limited a yard chase.
4. **Chica was deaf to anyone carrying 0-1 scrap.** `hear()` skipped `shielded(pl)`, which includes `chicaIgnores` (0-1 scrap), so she never went to check a sound unless it came from a carrier, the opposite of what Hannah asked.

### What changed
- **New ModuleScript `ServerScriptService.N4Chase`** (reference copy: `u129_N4Chase.lua`). `inHouse(p)` = over a `Facility.Walls.Floors.Floor_*` slab seen from above (porch, yard, street = outside). Rules `muffled`, `ignoreNoise`, `mayStart`. All tunables are **workspace attributes read live**:

| Attribute | Default | Meaning |
|---|---|---|
| `N4OutChaseMax` | 30 s | a chase may run this long with the animatronic outside before it gives up |
| `N4OutLoseTime` | 3.5 s | out of sight and earshot this long while outside: gives up (inside it is still the brain's LOSE_TIME 6 s) |
| `N4OutCooldown` | 10 s | after giving up outside, players outside don't set it off again unless within `N4OutNear` |
| `N4OutNear` | 10 studs | "right next to it" |
| `N4OutStartDist` | 16 studs | a calm animatronic only STARTS a chase on someone outside this close (just out of the door) |
| `N4OutDoorHear` | 14 studs | from inside, noise from outside only counts this close (unchanged value from u53) |
| `N4ChicaCheckCool` | 12 s | after Chica has seen a noise maker carrying 0-1 scrap she ignores their noise this long, unless they pick up more |
| model `HearMult` | Chica 1.6, Fredbear **3.2** (was 2.5) | hearing range multiplier |
| model `HearOcclude` | Chica 0.4, Fredbear **0.5** (was 0.4) | range factor when a wall is in the way |

- **`Facility.Solids.Porch.PorchRampNav`**: invisible (Transparency 1, CanCollide true, CanTouch false, no shadow) WedgePart 13.6 x 3.6 x 6.9 over the three porch steps, from the porch floor edge (z 196.3, y 3.6) to the path (z 203.2, y 0). Attributes `FreddyPass = true` (the brains ignore it for collision and ground, so they step the real steps) and `U129`; tags `MapQA_Ignore`, `MapQA_NoMove`. The navmesh now walks the front steps: porch to path 16 studs, Living to street 150 (was 468). Players walk the ramp line over the step nosings.
- **Both brains** (`SpringtrapBrain` = Chica, `FreddyBrain` = Fredbear), same edits:
  1. The `HF` helper table (u125) now sits just above `hear()` (both scripts are at Luau's 200-local limit; still add state to `HF`, never new top-level locals). New fields `C` (= N4Chase), `outT`, `outCool`, `alertUntil`, `alertAt`, and functions `HF.face`, `HF.alert`, `HF.giveUpOutside`.
  2. `hear()`: range uses `HearMult` / `HearOcclude`; the wall-muffle line is `state ~= 'chase' and HF.C.muffled(...)` (house walls, not just the street line; **never muffled mid-chase**, so they keep tracking a target who ran out of the door).
  3. A noise outside the house is dropped unless chasing (`HF.C.ignoreNoise`): a calm animatronic never walks out to look. Right by a doorway (14 studs) it still counts.
  4. `HF.eligible`: a calm animatronic only starts a chase on someone outside within `N4OutStartDist` (or `N4OutNear` during the cooldown).
  5. **Outdoor leash** (block just above "u125 home floor"): while chasing with its own position outside the house, `outT` counts up; past `N4OutChaseMax`, or `N4OutLoseTime` s since it last saw/heard the target, `HF.giveUpOutside`: state `investigate` on the spot (stands and looks round 3.5 s, the visible "turns around" moment), cooldown starts, then `patrol`, and the u125 homing walks it back in to its home floor (Chica up the stairs, Fredbear to his ground-floor rounds). Debug attributes on the model: `OutT`, `OutGiveUps`.
  6. Outdoor props in `workspace.House.Exterior` (not the Roof) are added to the collision lists in `rebuildSolids()` by height (short/low/tall), and `House.Exterior.Hardscape` (path slabs) to the ground ray.
  7. **The hearing tell:** going from patrol to investigate on a noise, `HF.alert` makes it stop dead for 0.75 s and turn to the sound (5 rad/s) before walking to it. Attribute `HeardAt` (server time) on the model, for a future client cue.
- **Chica only:**
  - `hear()` uses `HF.deafTo(pl)` instead of `shielded(pl)`: she hears everyone (except the usual ShieldUntil / DevGod / Golden Freddy shields) because she can't know who carries scrap until she sees them.
  - **The scrap check:** while investigating a noise (or patrolling, within 22 studs), if she sees a player carrying 0-1 scrap she stops, stares at them for 1.6 s (turning to follow them), records them in `HF.checked` for `N4ChicaCheckCool` s, then scans 0.8 s and goes back to roaming. Their noise is ignored for that time unless their `CarryCount` goes up. Attribute `Inspected` = player name. 2+ scrap (or a body) = the normal u117 chase. If someone picks up a second piece while she stares at them, she chases at once.
- **Fredbear:** `HEAR_MULT` 3.2 (was 2.5), occlusion 0.5 (was 0.4). Walking (noise ~0.54 at 11 studs/s): about 51 studs in the open (was ~40), 26 through walls (was ~16). Sprinting: ~125 open / ~62 through walls. The u125 floor rule still applies (he ignores noise from the other floor unless chasing).

### Tested (Studio playtest, solo, the other brains and Foxy/Freddles disabled per test)
- **Chica, 0 scrap, out of sight 16 studs behind her, walking:** heard (HeardAt), stopped and turned to the sound (heading 3.52 -> 1.40 rad, toward the player), saw them 0.5 s later, `Inspected`, then went back to patrol and left them alone.
- **Same, then given 2 scrap while she stared:** chase started 0.43 s later.
- **Chica outdoor chase:** 3-scrap carrier fled from the back hall out of the back door into the SW yard; she followed down the back steps into the yard (12 s outside), lost them when they slipped round the west side, gave up 3.5 s later (`OutGiveUps` 1), looked round, then walked back in through the back door and along the ground hall toward the stairs (`Homing` true). 454 position samples along her route: no overlap with any collidable part at body height (no phasing).
- **Fredbear outdoor chase:** noisy player ran out of the FRONT door; he followed through the doorway, across the porch, down the steps (y 3.7 -> 2.5 -> 0) and onto the street to (42, 214), 7 s outside. There he was stunned (state `stunned`, most likely the van's taser turret; nobody fired a taser), and after it he walked back across the street, up the porch steps and in through the front door with no stuck fallback.
- **Fredbear hearing:** a walking player 56 studs away in the kitchen was heard at 44 studs; a player 36 studs away behind walls was not (26-stud occluded range).
- Console: no errors. MapAudit (`systems/map_qa`): dup/zfight/clip/float/sunk/pinch/unreach/nojump all 0, outside 213 (same as before; the ramp is tagged `MapQA_Ignore`).

### Not tested / open
- Two players (who Chica checks first, two brains outside at once: the old `OutsideRule` cap still lets only one onto the street, z > 197).
- `N4OutChaseMax` (30 s) timing out a chase where the player keeps running and stays audible: the code path is the same as the lose-sight one, but no run lasted 30 s.
- A real client run with real footsteps (test players were moved with server `Humanoid:MoveTo`, about 11 studs/s; noise scales with speed, so if walk speed is raised, every hearing range grows with it).
- Screenshots: none of the AI moments were captured on screen (the tells are behaviour; checked by state and heading logs).
- Hannah's "so we can hear it from a further distance away" was read as *Fredbear hears players from further away*. His own footsteps already carry 150 studs (`stepSound.RollOffMaxDistance`); say if you meant his sounds should carry further.

### Lessons (also in roblox/lessons.md)
- Studio MCP `multi_edit` with `replace_all: true` reported success but did not change the script, twice. Edits without `replace_all` applied. Verify every edit by reading `Source` back, and do repeated replacements with `execute_luau` + `string.gsub` + `loadstring` compile check.
- Several cloud threads share one Studio. `start_stop_play` stops another thread's playtest; check `list_threads` / ask before stopping a play you didn't start.

## u130: player feel (first blink, walk speed, no hands, death camera on the house, deeper Golden Freddy) (19 Dec 2026 21:15 ET, Hannah's Claude)

Asked by Hannah (19 Dec, ~19:07 ET): *"The first blink the player encounters at the start of the night is too long try shortening it. ... I feel like players walk too slow. Get rid of player hands. Fix the spectator/death screen/grade screen to be displaying the main house instead of a distant part of the town. MAKE golden freddys growl scream a lower pitched so it sound deep."* Night 4 saved as **v200**; hands and Golden Freddy's scream also in Night 1 **v407**, Night 2 **v344**, Night 3 **v220**. Not published. Backups: `ServerStorage.Backup_u130_PlayerFeel` in each place (disabled copies of every script changed, as it was before). Scripts carry `u130` comments.

### 1. First blink (the door-scare blink at night start)
- What it is: the first time you look at an animatronic by the door, `DoorScare.fire` (server) sends `DoorScare` to your client; `StarterPlayerScripts.DoorScareFx` shuts your eyes (`ReplicatedStorage.Eyelids.hold("doorscare")`) and keeps them shut until it has seen the animatronic move away; the brain moves it `DoorScare.BLINK_SHUT` seconds after the scare.
- Measured before (from the code; same Eyelids timing): close 0.13 s + held at least `MIN_SHUT` 0.5 s, up to `MAX_WAIT` 1.4 s while waiting for the move + open 0.28 s = **~0.9 s normally, up to ~1.8 s** with lag or when the second animatronic's move never arrived.
- Now: `DoorScareFx` `MIN_SHUT, MAX_WAIT = 0.22, 0.6` (was 0.5, 1.4); `DoorScare.BLINK_SHUT = 0.14` (was 0.3; lids are fully shut at 0.13 s). The hide failsafe (model hidden on your screen until its move lands, cap 4 s) is unchanged, so you still never see it standing there when the eyes open.
- Measured in a playtest (client, from the `Eyelids.Upper` frame): **0.50 s** for a normal scare (fire + Fredbear teleport at 0.14 s), **0.87 s** worst case (the move never arrives). The sting still plays in full, so it still reads as a scare, just not a long blackout.

### 2. Walk speed and the hearing / chase re-tune
- `StarterPlayerScripts.Movement` (Night 4 only): `WALK, SPRINT, CROUCH = 14, 21, 5` (was 11, 17, 5). Crouch stays below the 5.6 silent speed. Weight, Cardio, shop stats, Adrenaline still apply on top.
- **Noise:** player noise is `clamp(speed / NOISE_FULL, 0, 1) ^ 1.4` with `NOISE_FULL = 21` (was `/ 17`) in `Movement` (HUD meter) and in `FreddyBrain` / `SpringtrapBrain` `noiseOf` (server, what they hear). A walk now makes 0.57 (was 0.54), a sprint 1.0 (same), so every hearing range is effectively unchanged: Fredbear hears a walker ~56 studs in the open (was ~53), 28 through walls. Without this, faster players would have been heard ~1.5x further.
- **Chase speeds x1.24** so who outruns whom is unchanged: Fredbear `CHASE_SPEED = 21 * 0.6 * 1.24` (15.6 x Difficulty.speed: normal 13.3 vs walk 14, hard 19.5 vs sprint 21), Chica `21 * 0.4 * 1.24` (10.4; normal 8.9, slower than a walker, as before; her threat is sight + scrap weight), Foxy `CHARGE = 26` (was 21; still beats a sprint). Patrol/unseen speeds and the outdoor leash (u129) untouched.
- **Freddle Buddy** keeps up: attributes on `ReplicatedStorage.FreddleBuddy` `BuddyBRISK = 15`, `BuddyRUN = 23` (defaults 12 / 19; its return mode already uses max(RUN, owner speed x 1.15)).
- Map at the new speed: walk x1.27 against the u124 1.25x house, so by the numbers a room takes about as long to cross as before the scale-up (not timed in play). Nights 1-3 were NOT changed (their maps are normal size and their balance is tuned to 11 / 17); say if you want them faster too.

### 3. Player hands removed (Nights 1-4)
- `StarterPlayerScripts.ViewmodelHands` (u123) is **disabled** (`Enabled = false`, attribute `u130` says why). Re-enable it to bring the hands back; nothing else depends on it (Cupcake/FriendlyFreddy only tag their models for it).
- Items now sit on their own at their viewmodel spots (taser lower left, lantern lower right, as in the screenshot shot during the test), the usual Roblox horror look. Third-person held items (`HeldItemsWorld`, others see them in your character's hand) are unchanged.

### 4. Death / spectate / grade screen camera shows the house
- Cause: with nobody left alive, `Spectate.startOrbit` circled the van on the street (z ~295), which faced across the road at the neighbours' houses, and the SHIFT FAILED / results screen sits over that same camera.
- Now `Spectate` has `houseOrbit`: if `workspace` has attribute `SpecHouseCenter` (only Night 4 sets it), the camera does a slow establishing swing across the front of the house instead (sine swing, ~70 s per side to side, looks at the centre, big blocking parts pull it in; the house models `Facility`, `BedroomMap2`, `House` never block). Read live every frame, so they can be tuned in a playtest. Night 4 values (workspace attributes): `SpecHouseCenter = (-20, 14, 125)`, `SpecHouseRadius = 180`, `SpecHouseHeight = 38`, `SpecHouseYaw = 20` (degrees, toward the porch side, +X), `SpecHouseSweep = 35` (degrees each side). Spectating a living teammate still follows them as before. Fullbright while spectating is unchanged.
- Checked with screenshots: whole house, roof, porch and front yard in frame at both ends of the swing and in the middle, with the SPECTATE.EXE bar and the F stamp under it, and the SHIFT FAILED screen over it. A higher camera (height 40+) shows an open-topped box over the middle of the house (the upstairs bedroom scene has no roof over it), so keep the height under ~40.

### 5. Deeper Golden Freddy scream, and Fredbear's growl/roar
- **Golden Freddy (player revive, Nights 1-4):** `ReplicatedStorage.GoldenFreddyConfig.SCREAM_DEEP = { SPEED = 0.82, OCTAVE = 0.8, LOW = 7, MID = 0, HIGH = -8 }`. `GoldenFreddyClient.deepen(sound)` sets PlaybackSpeed 0.82 and adds a `PitchShiftSoundEffect` (Octave 0.8) and an `EqualizerSoundEffect` (low +7, high -8 dB): about 0.66x pitch (~7 semitones lower), bass up, hiss down. Applied to the 2D scream (victim / him) and the 3D scream (everyone else). The cut is now `JUMPSCARE_CUT / SPEED` real seconds (3.1 s), so the same part of the clip plays.
- **Nightmare Fredbear (Night 4; he is the golden one players may call "golden Freddy"):** `StarterPlayerScripts.N4AnimatronicAudio`: growl loop PlaybackSpeed 0.52 (was 0.62), chase roar 0.66 (was 0.85) + PitchShift 0.85 (about 0.56x = 10 semitones under the clip), volume 0.8 (was 0.7, low sounds read quieter), both with EQ low +6 / high -7. The u120 roar fade works on clip time, so it still ends smoothly (~1.3x longer). His jumpscare scream (`Audio`) is unchanged.
- I could not listen from here (no audio in the cloud). Values are standard "deep monster" settings; if it's too muddy, raise `SPEED`/`OCTAVE` toward 0.9.

### Tested (Studio, solo) / not tested
- Tested: first blink timing (above); client WalkSpeed 14 walking; no hands with taser + lantern drawn (screenshot); death -> house swing + F stamp + SHIFT FAILED over the house (screenshots); MapAudit all checks 0 (only the usual `outside` yard fence/porch entries); no console errors from the changed scripts.
- Not tested: listening to the new sounds; a real Golden Freddy revive; a real chase at the new speeds end to end; 2 players (spectating a living friend); phones; Nights 1-3 in play (only the two edits, applied by exact text match and saved).

## Hide spots
Same `HideSpots`, `HideClient` and `DoorSfx` as Night 2: hold E for 0.25 s on the Hide prompt. The 8 `Locker_*` were restyled as wooden wardrobes with louvred doors. `HideClient` `EYE_UP` = 6.3 for 1.3x players. Backup: `ServerStorage.Backup_u116_HideSpots`.

## Controls (u115, all four nights)
Controller: L3 sprint, R3 crouch, d-pad up whistle, L1 blink, X drop scrap. Phone: WHISTLE and DROP buttons. Holding G for 0.45 s drops all scrap. **None of this was tested on a real device.**

## Testing tips
- Wait for `workspace:GetAttribute("RoundState") == "playing"` (about 56 s) before moving the player.
- The `DevGod` attribute stops Foxy. Each brain toggles with `Script.Enabled`.
- A dev-owned `Pass_temu_flashlight` makes the flashlight far too bright: set the `Pass_*` attributes false to judge darkness.
- The intro film holds a Scriptable camera for a while: wait for `CameraType` Custom before testing first person.

## How to work on it (Brady's PC)
Build work runs on Brady's PC over Remote Control with the Roblox Studio MCP and Blender 5.3. That PC has no GitHub, so repo notes are pushed from a cloud thread.
- **Opening places:** call `list_roblox_studios` first (often takes two calls; ids change after every close and open). One place per Studio. If `open_place` times out, list again and retry. Save with `save_place`, then close. **Never publish.**
- **Editing scripts:** `execute_luau` with `ScriptEditorService:UpdateSourceAsync`, exact find/replace with a check that each match is unique (`multi_edit` also works). For a change to all five places, run the same patch in each and verify a marker string.
- **Screenshots in Play:** `screen_capture` camera params are unreliable. On the client, `BindToRenderStep` a camera at `Last+1` and disable the PlayerGui ScreenGuis before capturing.
- **Image uploads:** `python -m http.server` on 127.0.0.1 in the asset folder, then the Studio MCP `upload_image` with the http URL. Open Cloud from the MCP fails ("x-api-key too long").
- **Mesh uploads:** Studio's 3D Importer. FBX in Blender units arrives 100x larger. Upload from the approved `RobloxModels` folder, not `RobloxGames`.
- **Folders on that PC:** `RobloxGames/night4_models` (STATUS.md, tools, renders, repo_notes); `RobloxModels/N4` (fredbear, chica, foxy, freddle rigs, plush, skins, freddle_buddy); `RobloxGames/n4_robux` (patch scripts, Blender skin builder, shots); `RobloxGames/screens_n4_buddy`, `screens_n4_hidespots` (screenshots sent to Brady).
- Standing rules: keep in-game text short; no full-screen takeover of Brady's PC; screenshot results and compare with the ask before reporting.

## Still to do before publishing
1. ~~Lobby Night 4 entry~~ (u117: NIGHT4.EXE's PLAY NIGHT 4 walks you into an elevator with Night 4 picked, tested). Confirm `PlaceConfig.NIGHT_PLACES[4]` in Nights 1-3.
2. Night 4 badge (needs quindejason). ~~Scaredex~~ done u117 (lobby).
2b. ~~INFINITE TASER card over the van film~~ fixed u118.
3. A real 2-player run (Studio local server with 2 players at minimum), including the Freddle Buddy.
4. u115 controller and phone controls on a real device; phone layout check in Night 4.
5. Balance pass (loot spread, threat speeds, Freddle fill time).
6. quindejason: pass/product ids (see `../night4_cosmetics/README.md`) and the publish OK.
7. Before saving for publish: `DevTouchUI` off; `DevPassesOff` set or confirm `syncStudio` only grants to devs.

## Backups (each place, ServerStorage)
`Backup_u116_PlushArc`, `Backup_u116_Skins`, `Backup_u116_HideSpots`, `Backup_u116_MapCleanup` and others named `Backup_u116_*`.

## u131 (19 Dec 2026, 21:25 ET): Night 4 in the Lobby, every night open from the first join

Hannah: Night 4 selectable "just like the rest of the nights", every menu updated for the new night and animatronics, and "not locked by needing to do the other 3 nights first"; then "Make all nights accessible without having to do earlier nights first." Lobby v522, Night 3 v221, Night 4 v201, saved, not published. Backup `ServerStorage.Backup_u131_N4Lobby` (Lobby).

### How night access works (read before touching unlocks)
> **Superseded by u137 (20 Dec 2026):** the keycard and the locked state are deleted for good; `NightAccess` no longer has an in-order rule and `ALL_OPEN = false` does nothing. Read `../night_access_u137/README.md`.
- One rule for UI and server: `ReplicatedStorage.NightAccess` (Lobby). `state(plr, n)` returns `cleared` / `open` / `locked` / `soon`; `canPick` = cleared or open; `canNightmare` also needs bit n-1 of `HardClears`.
- `NightAccess.ALL_OPEN = true` (since u78, quindejason 9 Dec) makes every **released** night (`PlaceConfig.NIGHT_PLACES[n]` set) `open` for everyone. The server check is in `QueueService` (ShiftConfig handler: `playable(night) and NightAccess.canPick(plr, night)`), so a hacked client can't pick an unreleased night, and nothing else gates a night.
- Verified 19 Dec on the server with a fresh player (NightsCleared 0, NightsTried 0, AllNights false): Nights 1-4 open, Night 5 soon.
- To bring back in-order unlocks: set `ALL_OPEN = false`. Then the keycard goes back on sale and NIGHTS.EXE shows the old footer and GET MASTER KEYCARD button by themselves (all three read `ALL_OPEN`).

### What changed
| Where | Before | Now |
|---|---|---|
| NIGHTS.EXE footer + button (`LobbyComputer`) | "Nights unlock in order..." + GET MASTER KEYCARD | "Every released night is open to everyone from your very first visit..."; button hidden while `ALL_OPEN` |
| SHOP.EXE > KEYCARD (`LobbyComputer` `refresh()`; `ShopService` buy "pass") | 199 R$ buy button for a pass that did nothing | [ NOT NEEDED ] + note; server refuses the prompt while `ALL_OPEN`; owners see [ OWNED ] |
| REWARDS.EXE > MILESTONES (`MILES`) | "Night 2 opens", "Night 3 opens" | first night = CLEARED stamp; new "Clear Night 4: The Haunted House" (`NightsCleared >= 4`) |
| First-visit shift toast (`QueueService`) | "...Walk out to stay in the lobby." | "...Every night is open: pick another in the menu, or walk out to stay." (u92 auto Night 1 kept: it's the onboarding funnel fix; the host can switch to Night 4 during the 8 s) |
| SCAREDEX.EXE (`LobbyComputer` `DEX`, `DEX_SETS`; server `ScaredexService.NIGHT_SETS[4]`) | N4 = Fredbear, Chica, Foxy, FREDDLES (4/4) | Freddles card removed (they're no longer N4 enemies); N4 set 3/3, 700 CR. `ScaredexModels.freddles` left in place, unused |
| ELEVATOR.EXE card (`PlaceConfig.NIGHTS[4].blurb`) | "Four nightmares share the dark..." | "A quiet two-storey house. Fredbear prowls downstairs, Chica hunts scrap carriers upstairs, Foxy waits in the dark." Also in the N3 and N4 copies (Lobby is the only reader; N1/N2 copies still have the old text, harmless) |
| NIGHT4.EXE (`N4LaunchPopup` `HOOKS`, `NOTES`) | "Four nightmares", "...Foxy and the Freddles" | "Three nightmares"; notes list: open to everyone, Fredbear/Chica/Foxy, floors, outdoor chase (u129), bigger house (u124), loot outline, then the item lines |
| NEW: NIGHT 4 chip (`N4LaunchPopup`) | not shown on a first visit | shown on a first visit too (still no auto pop-up then) |
| Records board (`LobbyExtras`, `LeaderboardService`) | Night 1 only; boards for N1/N2 | cycles Nights 1-4 (`RECORD_NIGHTS`), footer names the night; `LeaderboardService.NIGHTS = {1,2,3,4}` |

### Checked
- Studio playtest, solo: picked Night 4 in Elevator A (key 4), card shows the haunted-house banner, NEW chip, Fredbear + Chica portraits and the new blurb; START gives the NIGHT 4 card and `[QueueService] (Studio) ELEVATOR A: NIGHT 4, public, would teleport 1 player(s) to place 111983232059145`. NIGHTS.EXE, SCAREDEX.EXE (CLAIM N4 +700 CR at 3/3) and WHAT'S NEW checked by screenshot. No console errors.
- Night 3 `PlaceConfig.NIGHT_PLACES[4]` is set, so Night 3's NEXT NIGHT goes to Night 4.

### Not done / open
- Real teleport and a 2-player party (Studio can't teleport). Same code path as Nights 1-3.
- Hall of Fame pedestals (`Lobby.HallOfFame.Spots`) are still Night 1/2 endless and fastest only; adding N3/N4 stands means new physical pedestals.
- Night 4 badge (needs quindejason), then the milestone reward text can name it.
- Only two portrait slots on the night card: Foxy is named in the blurb, not pictured.
- Testing tip: MCP mouse clicks land in viewport pixels (Studio viewport was 1433x643 while screenshots are 1920 wide); the elevator keys 1-5 and `user_keyboard_input` are more reliable. `workspace.DevUpdatePopup = true` forces NIGHT4.EXE on join (remove after).

## u132 (19 Dec 2026, 21:50 ET): Freddle swarm removed from Night 4 and its tutorial, archived

Hannah: "remove the frettles from the tutorial and from the night 4, but leave them in the code and archive them because we'll add them back later ... Keep the buddy, just remove them as an enemy animatronic in night 4." Night 4 v202, saved, not published.

- **Night 4 now has three threats:** Fredbear, Chica, Foxy. The Freddle Buddy and Freddle Treat are untouched.
- **Archived, not deleted:** `FreddleService`, `FreddleView`, `FreddleCue`, `N4FreddleTemplate` moved to `ServerStorage.Archive_u132_N4Freddles` (scripts disabled, attribute `ArchivedFrom` on each), plus `TutorialTape_before`. Full list, what was left in place on purpose and restore steps: `archive/night4_freddles/README.md`.
- **Tutorial tape** (`TutorialTape`): 4 cameras (CAM 01 Fredbear, CAM 05 Chica, CAM 06 Foxy, CAM 04 locker); the CAM 07 Freddle scene is kept in the script as `archivedFreddleScene`, not played.
- Nothing else read the swarm's remotes (`FreddleJumpscare`, `FreddlesCleared`, `FreddleLit`); those are created by FreddleService at runtime, so they no longer exist. The remaining `FreddleSwarm` / `Freddles` mentions in FoxyBrain, MotionRadarClient, N4ItemsClient, N4Items and TutorialTape are `FindFirstChild` ray excludes, harmless when absent. No Freddle spawn points, markers or workspace attributes existed.
- **Menus:** the Lobby side (Scaredex card, night blurb, NIGHT4.EXE) was done in u131. No text in the Night 4 place mentioned the Freddles as enemies.

### Checked
- Studio playtest, solo: the tape played CAM 01 -> CAM 05 -> CAM 06 -> CAM 04 with only Fredbear/Chica/Foxy/locker captions; then 60 s of the night: `Freddy`, `Springtrap`, `Foxy` present, no `FreddleSwarm`, no `FreddleMeter`/`FreddleGnaw` on the player, health 100, no Freddle remotes. Console: no errors (only the old `FrontSignFlicker` "Facade" infinite-yield warning, unrelated).
- MapQA audit (`ServerStorage.MapQA`, Night4Config): 3,727 parts, 507 units, dup/zfight/clip/float/sunk/pinch/unreach/nojump all 0; 213 `outside` (yard fences, information only). No geometry was changed.


## u133 (20 Dec 2026, 00:40 ET): openable garage door that lures Fredbear, Fredbear's 8-stud vision cone, deeper growl (Hannah's Claude)

Asked by Hannah (19 Dec, 21:52 ET): *"Make the growl even lower pitched, additionally make the garage door openable, so if a player clicks E on it, an animation plays over the course of 2.5s, and it's very loud and has a garage door sound, so that means it lures Le Fredbear. Also make it so fredbear can see players but only very close up, so he still tracks on sound like he did before, but he has super shitty vision and can only see players within a small radius of him, and if they are in front of him, so basically he has a LOS like chica but it does not go far at all, like just within maybe 8 studs long cone in front of him he can see. ... just make sure garage door animation is clean"*. Night 4 only, saved as **v211**, not published. Backup `ServerStorage.Backup_u133_Garage` (disabled copies of `FreddyBrain`, `SpringtrapBrain`, `N4AnimatronicAudio` as they were, the old `GarageDoor` model, the uncut porch foundation lip `Foundation_GarageLip_original`, and the two dining chairs `Chair_before_u133`). Reference code: `u133_GarageDoor.lua`.

### 1. The garage door (`Workspace.Facility.Solids.Porch.GarageDoor`)
**What players get:** walk up to the garage door from inside or outside, press **E** ("Open" / "Close", no hold, 10 studs, no line of sight needed). The door rolls up like a real sectional garage door in **2.5 s**: soft start, steady middle, soft stop. The six panels travel up the wall, round a curved track and slide flat under the ceiling. A loud motor-and-rattle sound plays (heard across the map), the opener's lamp on the ceiling lights up while it moves, and Fredbear comes to check. E again closes it the same way. If anyone (player or animatronic) is under it while it closes, it reverses back up, like a real opener's safety eye. Every new shift/night starts with it shut.

**Why it can be closed again:** it makes the garage a choice: open it as a lure (pull Fredbear to the garage while you loot elsewhere) or as an escape route to the driveway, then close it behind you (also loud, also a lure).

**How it's built (numbers are world studs):**
- Geometry: the old door sat inside the wall thickness and was 0.34 wider than the opening (it clipped both jambs and the header jamb). It is now mounted like a real one, just inside the garage wall: panel centre plane z 193.6 (interior wall face 194.39, inside casing 194.02). 6 panels `Panel1..6` (bottom to top), each 26.6 x 2.458 x 0.4 (laps 0.2 behind each jamb, 0.1 clear of the inside side casings), door 4.0 to 18.75 high (opening top 18.53). Each inset and the handle carries attributes `GDPanel` (panel index) and `GDOff` (CFrame offset from its panel; insets sit flush on the outer face at +0.235, the handle is now a flat 0.1-thick grip at +0.25 so nothing sticks out toward the header).
- Track (`ReplicatedStorage.GarageDoorTrack`): straight up from y 4.0 to `YC` 18.8, a quarter circle of radius `R` 3.6, then flat at y 22.4 into the garage (ceiling underside 23.8). Each panel spans two track points 2.458 apart (bottom and top roller), so neighbours always share their hinge line and a panel on the bend is a chord inside the curve. Fully open, the bottom panel's lower edge is at y ~22.2 and the top panel reaches z 175.2. `TRAVEL` 20.5 studs.
- Motion profile `T.ease`: constant acceleration for the first 16 %, steady speed, constant deceleration for the last 16 %.
- Visual hardware (`GarageDoor.Track`, all CanCollide/CanQuery/CanTouch off): side rails (C-channel 0.12 x 0.55, 1 straight + 8 bend + 1 flat segment per side at x -98.42 / -71.50), 3 ceiling hangers and 3 wall brackets per side, a ceiling opener rail, the opener motor box at z 172.2 and its lamp `OpenerLamp` with `PointLight` `OpenerLight` (on while moving, off 0.6 s after).
- Threshold and driveway: the garage floor (y 4.0) used to end at a 3.7-stud drop onto the driveway (y 0.3), with a 0.44 foundation lip in the doorway, so nobody could walk in or out there (players can't jump in Night 4). New `Facility.Solids.Porch.GarageThreshold` (z 195.39 to 196.55, top 3.95) and `House.Exterior.Hardscape.GarageApron` (WedgePart 26.2 x 3.65 x 9, from y 3.95 at z 196.55 down to the driveway at z 205.55, slope ~22 deg). The porch `Foundation` lip was split in two around the doorway (x -98.06 to -71.86). The apron has `FreddyPass = true`: in `FreddyBrain` and `SpringtrapBrain` the outdoor-solids loop (u129) now skips `FreddyPass` parts, so the apron is ground they walk on, never a wall. Pathfinding: street to garage and garage to the lure spot both solve (9 and 5 waypoints).
- `PromptAnchor`: invisible, non-colliding 1-stud part at (-84.96, 7.2, 194.9), in the middle of the opening, holding the `ProximityPrompt` and the two sounds. It never moves.
- The model is `ModelStreamingMode = Persistent` so every client always has all its parts.

**Replication and collision (why it looks smooth for everyone):** `ServerScriptService.GarageDoorService` only writes the model attributes `GDFrom`, `GDTo`, `GDT0` (server time), `GDDur`, `GDState` ("closed"/"opening"/"open"/"closing"), `GDLastBy` (UserId), and the panels' final CFrames when a move ends. `StarterPlayerScripts.GarageDoorClient` draws every frame from those attributes (`BindToRenderStep`, `workspace:BulkMoveTo`), so each client animates at its own frame rate with no network stutter, and late joiners compute where it is. A player's own physics collides with the panels as their client draws them. Animatronics use the server copy, which jumps at the end of a move: an opening door blocks them for its 2.5 s, a closing one only when it's down (and the safety eye reverses it if one stands in the doorway). Pressing E mid-move is ignored (`busy`, prompt disabled until the move ends + `N4GarageCooldown` 1 s).

**Sound:** `PromptAnchor.GarageOpen` = asset **117109460511300** ("Garage Door Opening 3", Zelgraz, free Creator Store), `GarageClose` = **99869250332861** ("Garage Door Opening 1", same creator). Both checked to load in this place (4.44 s and 5.02 s long). Their loudness profile was measured with an `AudioAnalyzer` (RMS every 0.25 s): a start clunk, a steady motor/rattle from 0.25 to 3.5 s, then a short tail, so they play at **PlaybackSpeed 1.25** to fit the 2.5 s move. Volume **3** (workspace attribute `GDVolume`), InverseTapered roll-off, full volume to 40 studs, audible to 320 studs. Played on the server, so every player hears it in 3D. (Other candidates that load: 98761099805810, 5618190428 at 12.5 s, 6724991156, 105726030995683.)

**Luring Fredbear:** while it moves, `ServerStorage.NoiseBus.emit` at full loudness every 0.25 s just inside the door (his normal hearing: within ~125 studs in the open / ~62 through walls he stops, turns and investigates). On top, because the garage is far from most of his rounds, a `workspace.Lures.GarageDoorLure` part (the brains' existing lure system, `activeLure()`; the `Lures` folder did not exist in Night 4 before, so lures never worked here) at (-84.96, 4.5, 186.6), if he is within `N4GarageLureRange` (140) studs flat. He walks to it (it only works in patrol/investigate and on his floor: a chase is never interrupted, and Chica upstairs ignores it by the u125 floor rule; Foxy has no lures). When he gets within 6 studs the lure is cut to `N4GarageLureLook` (3.5 s), so he stands and looks round at the door, then goes back to his rounds (the u129 outdoor rules still stop a calm Fredbear from walking outside). Debug attribute on `workspace.Freddy`: `GarageLured` (count of arrivals).
- **Dining room fix found by this test:** his route from the Study to the garage runs past the dining table, where the north-east chair left a 1.65-stud gap at the table end. He wedged there every time (then his watchdog put him back at the Study). The two north chairs of `Facility.Solids.Dining` (z 109.4) moved along the table: x -35.9 -> **-41.4** and -50.9 -> **-49.4** (attribute `U133` on each). He now walks Study -> garage in ~24 s. (A `PathfindingModifier` volume did not change the route; moving the chair did.)

**Tunables (workspace attributes, read live):** `N4GarageLureRange` 140, `N4GarageLureTime` 30 (max s he keeps walking to it), `N4GarageLureLook` 3.5, `N4GarageNoise` 1 (NoiseBus loudness 0..1), `N4GarageCooldown` 1, `GDVolume` 3. Geometry and timing constants are in `GarageDoorTrack` (`DUR` 2.5, `RAMP` 0.16, `YC`, `R`).

**Test hook:** `ServerStorage.GarageDoorControl:Fire("open" | "close")` (the u134 F2 admin panel uses it).

### 2. Fredbear's close-range vision (`FreddyBrain` `canSee`)
- Before: blind (only "touch", anyone within 3.5 studs flat in any direction), finding players by sound.
- Now: touch is kept (`N4FredTouch` 3.5, any direction) and he also sees a player inside a short **forward cone**: flat distance <= **`N4FredSeeDist` 8**, within **`N4FredSeeHalfDeg` 35** degrees of his facing (a 70-degree cone), on his floor (player root no more than **`N4FredSeeUp` 9** studs above/below his feet), with a clear line from his eyes. Instant notice (the old 0.9 s notice delay only applies past 9 studs). Not scaled by difficulty, so it's always the 8 studs players learn. Hearing is unchanged (`HEAR_MULT` 3.2, occlusion 0.5).
- Why 35 degrees: wide enough that walking right in front of him gets you seen, narrow enough that slipping past his shoulder works; Chica's cone is wider and much longer, so his reads as "nearly blind".
- Still no new top-level locals (the script is at Luau's 200-local limit); the values are read inside `canSee` from workspace attributes.
- Measured in a playtest (solo, player dropped next to him relative to his `Heading` attribute): 6 studs behind: not seen; 6 studs at 60 degrees: not seen; 11 studs in front: not seen; 9 in front: seen after ~0.3 s (he walked into range); 6 in front: seen at once (chase, then catch); 7 studs at 25 degrees: seen; 3 studs behind: touch catch.

### 3. Deeper growl (`StarterPlayerScripts.N4AnimatronicAudio`)
- Growl loop (asset 9113126313): PlaybackSpeed 0.52 -> **0.46** plus a new **PitchShift 0.8** = 0.368x the clip (**-17.3 semitones**; u130 was 0.52x = -11.3), so about **6 semitones deeper** than u130 without slowing the loop much more (slowing smears it). Volume 0.45/0.9 -> 0.55/1.0 (calm/hunting), roll-off max 45 -> 50.
- Chase roar (2306402770): speed 0.66 -> **0.6**, PitchShift 0.85 -> **0.75** = 0.45x (**-13.8 semitones**, u130 0.561x = -10), volume 0.8 -> 0.9.
- EQ on both, for clarity rather than mud: low **+7**, mid **-3** (the boxy low-mids that pile up when pitching down), high **-3** (u130's -7 left no edge once the pitch dropped).
- Tunable without code: workspace attributes `N4FredGrowlSpeed` 0.46, `N4FredGrowlShift` 0.8, `N4FredRoarSpeed` 0.6, `N4FredRoarShift` 0.75 (read when the client script starts). If it sounds muddy or grainy, raise the Shift values toward 0.9 first; PitchShift below ~0.7 gets grainy.

### Tested (Studio playtest, solo) / not tested
- Clip sweep in Edit: every panel part, inset and the handle at 201 positions from closed to open, `GetPartsInPart` against the whole map: **0 hits**. Track parts: 0 hits. Screenshots (Edit, lights up temporarily): closed from the street, half open from inside and outside, fully open from inside. MapAudit (`systems/map_qa`): dup/zfight/clip/float/sunk/pinch/unreach/nojump **all 0** (`outside` 214: the yard and porch as before, plus the new threshold).
- Client animation, measured on the client from a real E press (`ProximityPrompt:InputHoldBegin`): 200 frames over 3.3 s, never moving backwards, biggest per-frame step 0.19 studs, settled 2.25 s after the attribute arrived, final position identical to the server's. Sound playing and loaded on the client at volume 3.
- Fredbear lure: from the Study he walked to the garage door in ~24 s and stood looking round (after the chair fix). Closing with the player under the door: reversed to open. New shift: door snapped shut.
- Vision cone: the table in section 2.
- No errors from the new or changed scripts in the output.
- **Not tested:** listening to the sound or the deeper growl (no audio here; values are measured and conservative); 2 players at once (the logic is server-authoritative and attribute-driven, so it should behave the same); phones (the prompt is a standard ProximityPrompt, so tap works); Chica hearing it while she chases someone downstairs.

## u138 (20 Dec 2026, 15:30 ET): wandering, senses, chase speeds, head tracking, TASE IT across floors (Hannah's Claude)

Asked by Hannah (20 Dec, 03:50 ET), full words: *"it says TASE IT, when the animatronic is above you and not necessarily near u but just near u on the upper floor. Also chica doesnt aggro fast enough, and fredbear and chica both need to wander more. Like fredbear was lowk standing in one place and i think maybe he was stuck in between a chair and the table, but once i drew his aggro he came. Also, i noticed their heads follow u, but they dont see u if ur not right in front of them. Their head should only follow you if they actually know ur there. Like fredbear should turn his head to wherever HE THINKS the player is based off sound, and if they come into his 8 stud cone of view which should extend from wherever his eyes are facing, he should follow them with his eyes then, but only if he can see or track their sound. Chica is same, she should only look at the player if she actually sees them, and needs more wandering. They need to wander faster too like faster walking and no running into objects, they need to navigate the map better and wander further and faster, cover more ground type so the player doesnt know where they will be ... Also chica since shes not blind, she should lowk see the player more often. Like it should be harder to sneak behind her, and both her and fredbear should look towards sound they hear and pursue it pretty fast like 1.5x their wandering speed, and if they aggro on a player by seeing them, they should pursue at 1.75x their wandering speed."*

Night 4 only. Saved as **Night 4 v223**, not published. Every change is marked `u138` in the scripts.
**Backup:** `ServerStorage.Backup_u138_Wander` (disabled copies of `FreddyBrain`, `SpringtrapBrain`, `CombatClient`, `HomeFloor`, `N4Chase` as they were at v211+). `FreddyView` was not backed up there: its previous version is in `ServerStorage.Backup_u127_InvisibleRigs_Radar.FreddyView` plus the four u138 edits listed below. To undo the AI: paste the backup Sources back and delete `ServerScriptService.N4Wander`.

### What was wrong (measured before changing anything)
1. **Patrol was a stop-go stalk cycle at a crawl.** `Gait.targets(tpatrol)` (ReplicatedStorage `FreddyStalk`) walks 3.6 s, freezes 1.6 s, creeps 1.8 s at half pace, pauses 1 s: moving at full pace ~45% of the time, and full pace `Gait.speedFor(5.7, 1)` is only **2.9 studs/s** (x2.1-2.2 `UNSEEN_BOOST` when nobody looks, so they crawled exactly when you watched them).
2. **Roaming goals were the old pizzeria hunt planner** (`HuntPlanner.huntGoal` over ~10 room-centre spots per floor, re-picked every 14-22 s), so they hung round the same few spots.
3. **The house floor is 4 studs above the baseplate**, but the brains still measured "on the floor" and furniture heights from the baseplate (Night 1-3 pizzeria). Results: (a) every house prop counted as "tall" (like a wall), so Fredbear could squeeze his core radius between the dining table legs and the chairs and wedge himself there (Hannah's "stuck between a chair and the table"); (b) the wall-push and the "last clear spot" breadcrumb (`lastFree`, used by the stuck watchdog) never ran in the house (`py < 0.5` is never true at py 4.05 / 26.35), so the watchdog sent them back to their start spot.
4. **Heads locked on your camera** within 40 studs, or whenever the state was chase/investigate (even when investigating someone else): `FreddyView` `LOCK_IN` / `lockStates`. The server sight cone used the body heading, unrelated to the head.
5. **TASE IT** checked flat (X/Z) distance only, so an animatronic on the other floor right above/below you lit it.

### What changed
- **New ModuleScript `ServerScriptService.N4Wander`** (reference copy `u138_N4Wander.lua`, header explains everything). One object per brain in `HF.W` (both brains are at Luau's 200-local limit; new state lives on `HF`).
  - **Wander points:** at startup it samples open floor every 5 studs over every `Facility.Walls.Floors` slab, keeps points where the whole body fits (no solid within 2.6 studs at 3.8 and 6.5 studs up), groups them into 24x24-stud cells per floor (Night 4: 441 points / 44 cells downstairs, 908 / 54 upstairs). A pick = a point on its own floor 22+ studs away, in a cell not among its last `N4WanderMemory` (5) picks, weighted toward far cells times a random 0.35-1.65 factor; with chance `N4WanderHuntBias` (0.25) the cell nearest a sound it heard in the last 25 s. Each pick is checked with `PathfindingService` (r 2.25, h 8.75, no jump, every waypoint on the same floor) before use; failed points are banned 60 s.
  - **On arrival:** 40% chance (`N4WanderPauseChance`) to stop 0.8-2.2 s and look round, else straight on to the next point.
  - **Stuck:** no 2.5-stud movement and no 1-stud gain on the goal for `N4WanderStuckTime` (4) s: the point is banned 60 s and a new one is picked (model attr `WanderStuck` counts them).
  - **Speeds** (studs/s, then x `Difficulty.speed()` as before; NORMAL is 0.85): walk W = model attr `WanderSpeed` (**Chica 8, Fredbear 9**); investigating a sound or walking to a lure `N4InvestMult` x W (**1.5**); chasing someone it SAW in the last 2 s `N4ChaseMult` x W (**1.75**); chasing only by ear 1.5 x W. `HF.spd(want)` turns a ground speed into the gait factor (bisection on `Gait.speedFor`, cached). Measured on NORMAL: Fredbear walk 7.65, investigate 11.5; Chica walk 6.8, chase 11.9 (player walk 14 / sprint 21). Fredbear's seen-chase is 13.4, the same as before (15.6 x 0.85); Chica's is faster than before (was 8.85).
  - **Head and eyes:** `HF.W:head(...)` every frame. It looks at a player only while it really SEES them (chase target in sight, Chica's 0-1 scrap stare, or any player `canSee` passes, checked every 0.2 s): `LookUid` = that player's UserId, `LookMode` = `see`. Otherwise at where it THINKS someone is: the last-known spot in a chase (`track`), the sound it stopped for / is walking to, or a sound heard in the last `N4HeadHearHold` (4) s (`hear`). Otherwise an idle scan (slow left-right drift up to ~40 deg, a quick 35-70 deg glance every 3-7 s; `scan`). Published as model attrs `HeadYaw` (rad, relative to the body, clamped `N4HeadMaxDeg` 75), `HeadPitch`, `LookUid`, `LookMode`. **The sight cone uses heading + HeadYaw** in both brains, so vision really comes from where the eyes point (Fredbear's 8-stud cone included).
  - Debug attrs on each model: `WanderGoal`, `WanderCells60` (distinct cells in the last 60 s), `WanderDist`, `WanderStuck`.
- **Both brains (`FreddyBrain` = Fredbear, `SpringtrapBrain` = Chica):** patrol = steady walk to `HF.W:wander(...)` goals (homing to the home floor still wins); investigate/lure/return/chase speeds as above; `UNSEEN_BOOST` replaced by workspace `N4UnseenBoost` (1); patrol turn rate `N4TurnPatrol` 2.8 rad/s (was 1.8); the hearing stop-and-turn is `N4HearStopTime` 0.45 s (was 0.75); `HF.sawAt` = when it last really saw its target; furniture heights in `rebuildSolids()` measured from the floor the part stands on (ground 4.05 / upstairs 26.35 above the baseplate), so tables, chairs, beds are "low" (full body width, never squeezed between); wall push and `lastFree` work on both house floors (`py` ~4.05 or ~26.35).
- **Chica's sight** (`canSee`, workspace attrs): `N4ChicaSeeDist` 70 (was 48) x Difficulty.sense(); full range within `N4ChicaSeeCoreDeg` 60 of her eye direction; out to `N4ChicaSeeHalfDeg` 90 for anyone within `N4ChicaSeePeriph` 40; all round within `N4ChicaSeeBehind` 12 (was 7); still needs line of sight (eyes to chest or head). Notice time `NOTICE` 0.15 s (was 0.3; reading it from an attribute in the main loop broke the compile, see lessons). The 2-scrap attack rule and the 0-1 scrap stare are unchanged.
- **Fredbear's sight:** same 8-stud / 35-deg cone (u133), now centred on heading + HeadYaw. When he hears you his head snaps to the sound first, so the cone points there.
- **`StarterPlayerScripts.FreddyView`** (client): Fredbear and Chica get `senseHead = true`. The head aims at your camera only while `LookUid` is your UserId (pupils swell only then); otherwise it turns by `HeadYaw`/`HeadPitch`. Foxy and the tape puppets are unchanged.
- **`StarterPlayerScripts.CombatClient` TASE IT prompt:** shows only if the animatronic's feet are within `TasePromptDY` (6) studs of yours, the 3D distance to its chest is under 15, and the same shot line CombatService uses (from your root + 1.5 to its chest, a hit within 2.5 studs of it counts) is clear. The server taser rules are unchanged.
- **`ReplicatedStorage.PlaceConfig`:** `SHOP.ALL_NIGHTS_PASS` (Master Keycard) line replaced by the u137 retirement comment, for the u137 thread (nothing in Night 4 read it).

### Tunables (all live)
| Attribute | On | Default | Meaning |
|---|---|---|---|
| `WanderSpeed` | model | Chica 8, Fredbear 9 | walk speed W, studs/s before difficulty |
| `N4InvestMult` | workspace | 1.5 | sound / lure / ear-only chase speed = x W |
| `N4ChaseMult` | workspace | 1.75 | chase speed after seeing the target = x W |
| `N4WanderMemory` | workspace | 5 | recent cells it avoids |
| `N4WanderHuntBias` | workspace | 0.25 | chance a pick goes to the cell of a sound heard in the last 25 s |
| `N4WanderPauseChance` | workspace | 0.4 | chance to stop and look round on arrival |
| `N4WanderStuckTime` | workspace | 4 | s without progress before a new goal |
| `N4WanderMinDist` | workspace | 22 | minimum distance to the next goal |
| `N4UnseenBoost` | workspace | 1 | speed x while nobody looks (old behaviour ~2.1) |
| `N4TurnPatrol` | workspace | 2.8 | rad/s body turn while walking |
| `N4HearStopTime` | workspace | 0.45 | s it stops and turns to a sound before going |
| `N4HeadHearHold` | workspace | 4 | s the head keeps looking at a sound heard while walking |
| `N4HeadRate`, `N4HeadMaxDeg` | workspace | 4.5, 75 | head turn rate, max head yaw |
| `N4ChicaSeeDist`, `N4ChicaSeeCoreDeg`, `N4ChicaSeeHalfDeg`, `N4ChicaSeePeriph`, `N4ChicaSeeBehind` | workspace | 70, 60, 90, 40, 12 | Chica's sight (see above) |
| `N4FredSeeDist`, `N4FredSeeHalfDeg` | workspace | 8, 35 | Fredbear's cone (u133) |
| `TasePromptDY` | workspace | 6 | max feet height gap for TASE IT |

### Tested (Studio playtest, solo, Foxy frozen, the test player parked or moved by script)
- **Coverage, 115 s each, nobody near (v223 scripts):** Fredbear walked **820 studs** (avg 7.1/s), moving 99% of samples, **19** distinct 24-stud areas, **0 stuck**, never left the ground floor. Chica **719 studs** (6.3/s), moving 96%, **12** areas, **0 stuck**, never left the upper floor. Before: ~2.9 studs/s for ~45% of the time (Hannah's "barely walk"). An earlier run (before the furniture-height fix) had Fredbear stuck 6-9 times in 100 s at the dining table (-52,106), (-50,96); after it 0 in two runs.
- **Chica sight (0 scrap, she only looks):** 9 studs behind = seen; 16 behind = not; 80 deg to the side at 25 = seen; 80 deg at 48 (no LOS) = not; 100 deg at 20 = not. In front at 20 = `LookUid` on her within 0.25 s; 20 studs behind and silent = `scan` the whole time.
- **Chica chase (2 scrap, 28 studs in front):** chase started 0.22 s after appearing, head `see` on the player, speed rose to **11.9 = 1.75 x 8 x 0.85**.
- **Fredbear hearing (player whistles 30 studs behind him):** within 0.35 s state `investigate`, head swung to 15 deg off the sound while his body was still 68 deg off, then he went to it at **11.5 = 1.5 x 9 x 0.85**.
- **Client head vs server:** head direction within 2-12 deg of heading + HeadYaw (up to 35 during a quick glance, smoothing).
- **TASE IT:** Fredbear 9 studs away on your floor with a clear line = shown; Fredbear directly under you on the upper floor = hidden.
- MapAudit (`Night4Config`, Edit): dup/zfight/clip/float/sunk/pinch/unreach/nojump all 0, outside 214 (yard props, intended). No map parts were moved by u138.
- Console: no errors from the changed scripts.

### Not tested / open
- Two players (who Chica stares at, two animatronics reacting to one sound).
- A real hand playtest with real footsteps (tests moved the player by script; walking noise is unchanged from u130).
- Screenshots: the first-person camera wouldn't turn by script, so head behaviour was checked by numbers, not pictures.
- Hard / Nightmare speeds (they scale with `Difficulty.speed()` as before).
- Chica's chase (11.9 on NORMAL) is faster than before (8.85) but still slower than a player's walk (14). If she should be scarier, raise her `WanderSpeed` (every speed follows).

## u139: Fredbear follows players outside (20 Dec 2026, Hannah's Claude)
**Ask (Hannah):** "if it hears the player running out the door he should also run out of the door and continue pursing a sound until he doesnt hear it anymore and doesnt see anyone, and then he go back inside when he loses aggro."

**Why he didn't before:** u129 made outside noise muffled for an animatronic inside the house beyond 14 studs (`N4Chase.muffled`), ignored (`N4Chase.ignoreNoise`), and a calm Fredbear could only start a chase on someone outside within 16 studs (`N4Chase.mayStart`). Once a player stepped through the door he went deaf to them. In a chase he gave up 3.5 s after last contact (`N4OutLoseTime`), and his sight is only an 8-stud cone, so he nearly always gave up at the porch. Hearing only kept the chase alive when the heard spot was within 14 studs of the target.

**What changed (`FreddyBrain` only, all state in the `HF` table because the script is at the 200-local limit):**
- `HF.trackPl / HF.trackUntil`, `HF.tracking(pl)`, `HF.track(pl, now)`: after `hear()`, a heard player (or the chase target he sees) becomes tracked for `N4FredTrackTime` s. Every sense refreshes it.
- `hear()`: a tracked player is not muffled by `N4Chase.muffled`, and the hearing range for them is multiplied by `N4FredTrackHearMult`.
- The main loop's `ignoreNoise` check and `HF.eligible`'s `mayStart` check are skipped for the tracked player.
- Chase-by-ear: `heardPl == target` also counts (not only heard spot within 14 studs of them), so `lastSeen` stays fresh while he can hear them.
- Outdoor give-up uses `N4FredOutLoseTime` / `N4FredOutChaseMax`. `HF.giveUpOutside` also clears tracking.
- When he reaches the last heard spot outside and hears nothing, investigate ends after its 3.5 s look round, then patrol picks a floor-1 wander point (inside the house) or OutsideRule's `return` walks him to `VanZone.DOOR_INSIDE` past the street line (z > 197).

**Tunables (workspace attributes):**
| Attribute | Default | Meaning |
|---|---|---|
| N4FredTrackTime | 5 | s a heard/seen player stays "tracked" after the last sense |
| N4FredTrackHearMult | 1.35 | hearing range multiplier for the tracked player |
| N4FredOutLoseTime | 5 | s outside with no sight and no sound before he gives up |
| N4FredOutChaseMax | 90 | s outside in one chase, safety cap |
Chica still uses the shared `N4OutLoseTime` (3.5) / `N4OutChaseMax` (30).

**Test harness used:** start a playtest, wait for `workspace.Night`, freeze Chica/Foxy (`Stalk=false`), `ServerStorage.FreddyControl:Fire('teleport', Vector3.new(10,4,118))`, then drive the player on the Server with `Humanoid:MoveTo` through (25.35,4,168) -> (25,3,193) (porch ramp) -> (25,1,210) -> (50,1,215) -> (80,1,215) -> (80,1,240). Fredbear's position = model attributes `RootX/RootY/RootZ` (the rig parts don't move on the server). Note the porch is raised: (25,184) is still on the porch; leave by the ramp at z~195. `DevGod` hides the player from his senses, so don't set it for hearing tests. Taser turrets near the street can stun him mid-test (state `stunned`).

**Results:** see CHANGELOG u139. Untested: 2 players, hand playtest, true sprint noise.

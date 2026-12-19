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
| Nightmare Fredbear | `workspace.Freddy` / `FreddyBrain` | Hunts by sound only, stays downstairs. Chase speed 12.6 x difficulty. |
| Nightmare Chica | `workspace.Springtrap` / `SpringtrapBrain` + `ChicaRules` | Only targets players carrying 2+ scrap (`CarryCount`). **u117:** detects by a line-of-sight ray from her eyes to the player's head or chest; chases anyone she sees carrying 2+ scrap (starts in 0.3-0.4 s) at 8.4 x difficulty, and stops within 0.1 s once they carry 1 or fewer, or after the usual lose-interest time out of sight/reach. Freezes while observed. 0.9 s grace before her first strike. Players with 2+ who see her drop everything (`ServerStorage.N4DropScrap`). |
| Nightmare Foxy | `workspace.Foxy` / `FoxyBrain` + `ServerStorage.N4FoxyCorners` | **u117:** spawn spots are scored (dimmest, player in his line of sight, beside or behind the player, not in the beam), at least 20 studs away; none near the entrance or in the first 45 s. Sits still (hidden while `Active=false`). 1.5 s of flashlight makes him flicker away (same flicker as the tutorial). 10 s of line of sight makes him charge at 21 x difficulty. Relocates after 40 s unseen. |
| Freddle swarm | `FreddleService` (server) + `FreddleView` (client), `ReplicatedStorage.N4FreddleTemplate` | Inside the house only. Fills in 50 s. Flashlight clears them in 0.4 s. They gnaw for 2-5 dps instead of killing. |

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

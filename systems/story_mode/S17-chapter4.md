# S17: Chapter 4, the house on Sycamore Road (Brady's Claude, 22 Dec 2026)

Closed to players (`Config.OPEN_CHAPTERS` = 2). To test in Studio: workspace attributes `DevOpenChapters` = 4 and
`DevStorySlot` = 3, cleared again before saving. Backup of every changed script: `ServerStorage.Backup_s17_Ch4`.

**State 22 Dec, 03:45 ET: written and checked against the map in Edit. Not played yet, and not saved to Roblox yet (the cutscene thread had the Play window).**

**Update 22 Dec:** Chapter 4 now runs in stages, see `S18-longer-chapters.md`.

## What is where
| Thing | Where |
|---|---|
| Chapter data (clues, lines, routes, loot, extras) | `ReplicatedStorage.Story.Chapters.sycamore` |
| Travel, van spot, light level | `Story.Config` Districts and Locations `sycamore` (cutscene fields belong to the cutscene thread, none yet) |
| Rigs | `StoryServer.Ch4Kit` (Nightmare Fredbear, Chica; Foxy is there but not used yet) |
| Props (Toby's nest in the closet, blueprint rolls) | `StoryServer.Ch4Layer` |
| Map card picture | `Story.Client.SycamoreScene`, drawn from rectangles, no image upload |
| Once-only antique | `LootKinds.frame`, model `Story.Kit.Ch1Props.PhotoFrame` |

## Two floors, two hunters
`FreddyBrain` has optional settings; a chapter that doesn't set them behaves exactly as before.
- `floors = { 4, 26.3 }`: furniture height is measured from its own floor, and a player right above or below is not "close".
- `homeFloor = 1 or 2`: he wanders, listens and looks on that floor only. A chase may use the stairs; when he loses you he
  searches up to 9 s, then walks home. Off his floor he only notices players within 14 studs.
- `solids = { "House", "BedroomMap2" }`: extra map folders to bump into. `sneakBoost = 1.15`: faster after the last clue.
- `wantsLoot = 2` (Chica): she ignores anyone with fewer than 2 valuables in the bag. Clues never count. Dropping loot ends her chase.
`ChapterService` runs the second hunter from `roamer2` (`run.brain2`). `brains(fn)` calls something on both.

## Other new chapter settings
- `insideBoxes`: list of `{ x1, x2, z1, z2 }` for a house that isn't one square. Outside them nobody is hunted.
- `lightsOut = { keep, natural }`: after the third clue the lights flicker and die, except near the `keep` points.
- `hideZones`: crouching in Toby's closet hides you.
- A clue can have `sfx`, a sound from `Config.Sounds`.
- `LootService.floorAt` also knows `BedroomMap2`, the upstairs bedroom's own floor.
- Flares no longer scare something on another floor.

## Map changes (`StoryMaps.Night4`)
The van got `StoryInterior` (copied from Night 3). Three closet doors stand open (`UnderStairDoor`, `LinenDoor`,
`Kid2ClosetDoor`; the old pivot is in attribute `S17_was`), because the live night's door script doesn't run in Story.

## Test commands (Studio, server)
`ServerStorage.StoryDev:Fire(cmd, player, arg)`: `hunt` Fredbear, `hunt2` Chica, `freddyTo` / `secondTo` (Vector3 with the
floor's height), `collect` `c4_blueprint` / `c4_wrapper` / `c4_keys`, `wake`, `leave`.

## Not built
Nightmare Foxy at 3+ players, arrival and ending cutscenes.

## Chapter 5 survey and plan (nothing built)
Measured in Edit, not looked at on screen yet.
- The Night 1 map already has a sealed safe room, `PizzeriaMap.Saferoom`: walkable x -62..-48, z 126..134, open to the west
  as far as x -77, floor y 0, no lights of its own. Workbenches with spare parts stand along the south side.
- **Its own steel door is already there**: `Saferoom__Grey15`, `Saferoom__Shadeless14`, knob `Saferoom__Grey14`, at x -57..-50.5,
  z 123.7. It closes the south end of the restroom corridor (x -56..-48, z 68..122). Behind it is only invisible collision:
  the `Facility.Walls` parts around z 123.2 to 124.6 and three small `Solids` at x -55. So the key can really open that door.
- First step: look at the corridor's end in Studio. If the wall mesh `Saferoom__Walls15` has a doorway there, hide the
  door and open the collision. If it is a closed wall, fall back to a "squeeze through" with a short fade. The wall meshes
  can't be cut in Studio (non-manifold) and can't be read by script (no permission for the asset).
- The poster and "Use Safe Room Key" go on that door, story layer only, so Classic never sees them.
- Hunters: Freddy (`roamer`) and Bonnie (`roamer2`, `freezeWatched = true`, already in `FreddyBrain`) on the normal `roamer`
  path. They need a `Ch5Kit` with copies of both `N1Kit` rigs marked `Stalker`; Freddy's pupils live in `HorrorSetup`.
- Map card: its own district entry and location on `Night1`; `sycamore.nextDistrict` still says `oldtown` and must point to it.
- The $800 plush fits the existing `loot.unique` (sold once per save); picking it up should also count as clue 2.

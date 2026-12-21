# Story Mode S2: Chapter 1 "Freddy Fazbear's Pizza"

Date: 2026-12-21 (UTC), Stark's Claude. Place: Story (99397693698781), saved as version 28, NOT published. Lobby and Nights untouched.
Status: Chapter 1 plays start to finish solo in Studio. Not yet played by a person, and not with 2+ players.

## What a player does
1. Van hub, map [M], drive to Old Town. Arrival, 2-3 lines from Sam, objective "Find Toby's things (0/3)".
2. Explore Night 1's building in the dark. Tips appear once each: crouch, flashlight, grab loot, hide, sell.
3. Freddy leaves the stage 45 s after somebody walks in. He hunts by sound.
4. Three clues: sticky note by the stage, drawing in the east hall, tape recorder on the office desk.
5. At 3/3: stage lights go out, Freddy walks the halls, objective "Get back to the van", yellow VAN arrow.
6. Drive-off cutscene C3: van pulls out, the building's lights flicker on, a tall figure stands in the doorway.
7. Hub: notebook glows, then the map, then the terminal. Ridgeway "Freddy's: New and Improved" is unlocked on the map (its map is Chapter 2, not built).

## Where the code lives
`ServerStorage.StoryServer`
- **ChapterService**: the chapter template (clues, hints, teach tips, sneak-out, finish, hub steps, death). A new chapter is a new data module.
- **LootService**: loot spawn, carrying, selling, dropped pile, restock.
- **FreddyBrain**: Night 1's Freddy AI as a module with chapter settings.
- **HideSpots**: Night 1 lockers and doors + 4 tables to hide under.
- **N1Kit**: Freddy, Bonnie, stage lights and scrap models copied read-only from Night 1.
- Changed: TravelService, VanHub, StoryService (snapshot), SaveService (new field `loot`), StoryMain (drop, hints, hubDid).

`ReplicatedStorage.Story`
- **Chapters.oldtown**: ALL text, clue spots, Freddy numbers and loot numbers for Chapter 1. Edit here.
- Client: MonologueUI, ChapterHud, NotebookUI, ClueArt; CutscenePlayer got stage C3. `Shots.C3` = camera keys.
- `Kit.Ch1Props`: the Blender props. Config: LootKinds, CARRY_SLOTS, C3_DOOR, sounds.

`StarterPlayerScripts`: StoryHide, StoryJumpscare, StoryAnimatronics, StoryDoorSfx (Night 1 ports), StoryClient (wiring).

## Values
- Hints: 75 s gentle line, 150 s line about the nearest clue, 225 s soft glint. Setting in the notebook: On / More (half the wait) / Off.
- Notice: looking at a clue within 20 studs for 0.5 s (extras 9 studs).
- Monologue: 45 chars/s, stays 3.5 s + 0.06 s per char, fade 0.3 s; Enter or the arrow skips. Same line dropped within 30 s; one personal line per 6 s.
- Loot: about $180 solo, x(1 + 0.25 per extra player), restock 15% per 10 min of play, cap 60%. Fredbear's Family Diner sign $150, once per save, on top.
- Bag: 4 slots, one two-handed item, weight slows you.
- Freddy: does not patrol while a player who is not hiding is within 25 studs. First catch hurts, the next one kills. Never catches someone crouching or hiding.
- Keys: N notebook, G drop, Enter skip line.

## Blender models (all group-owned)
| Asset | Id | Contents |
|---|---|---|
| StoryVanHubProps | 128834681175123 | seats, dashboard, terminal, bench, notebook, cork board, tape deck, sell slot, lamp |
| StoryRoadSet | 125378597316724 | 2 pines, pole, road sign |
| StoryCh1Props | 106283685259428 | tape recorder, loot sack, cash, arcade board, diner sign, doorway figure (3,960 triangles) |

Sources on Stark's PC, `RobloxModels/story_mode/models/`: `build_s1_props.py`, `build_s2_props.py` (runs headless), `s1_props.blend`, `s2_props.blend`.
The upload works since Stark shared the models folder with Studio's MCP (Local file access). The old van stand-ins are in `ServerStorage.Backup_s2_HubStandins`.

## Tested in Studio (solo; teleported between spots instead of walking the whole map)
- Trip, arrival, all 3 clues (the tape picked up with E, the other two through a test command), sneak-out, leave, C3, hub steps, Ridgeway unlock, save.
- Freddy: wakes, patrols, chases, catches. Death: the second catch kills, bag drops as a sack, back at the van with a tip, sack picked up again.
- Hiding under a table with E: Freddy searched for 12 s and gave up, no damage.
- Hints: gentle line seen at its real time; later stages by moving the clock forward (the glint landed on the right clue).
- Selling at the parked van: $59 and $150 paid out.
- Phone: HUD and notebook laid out inside an 844x390 frame, nothing cut off, tabs 44 px. Not tried on a real phone.
- MapAudit: van hub 0 in every category (navigation checks not run). Chapter layer (37 parts): 0 overlaps, clips or sunk parts; 7 "floats" are items hung on walls, on the desk, or the invisible sell point; 21 "z-fights" are parts of the same small prop touching (box-based check), none visible in screenshots.
- Screenshots on Stark's PC: `RobloxModels/story_mode/s2/shots`.

## Bugs found and fixed
- Loot models lay on their side or half in the floor (mesh pivot); clue drawing sat behind a TV; tape recorder floated; "Out of order" sign floated in the room.
- Freddy would have stood staring at a hidden player forever; hidden players no longer hold him in place.
- S1 bug: a trip that failed early could leave the map loaded behind the hub.
- Clicking the notebook's paper closed it. Now only a click beside the page, X or N closes it.

## Not tested / open
- 2+ players: shared clues, loot scaling, leave vote with a full crew.
- Playing the tape from the notebook, clue pictures full size, the Clues tab with clues in it.
- Not seen on screen yet: the jumpscare, the stage lights going dark, the wall sign and newspaper after they were moved.
- Walking past Freddy while crouched (the rule is in the code, not played).
- Lockers and the supply closet as hiding places, G to drop, second visit with restock, SELL.EXE with loot left in the van.
- Full 10-14 min walk by a person: length, difficulty, how scary it is.
- Clue pictures are drawn with UI shapes. Real images wanted for: Toby's drawing, the sticky note, Toby's portrait, the smudged photo, the newspaper. Put the image id in `ClueArt` IMAGES.
- Tapes have hiss and text, no voice.
- Two Night 1 assets (7194767686, 5153728829) are archived by Roblox and fail to load; they come with the Night 1 map.
- The sound for a map bubble unlocking is missing.
- The walkie intro on a NEW save is not built (next).

## How to test
Play the Story place in Studio, press M, Old Town, GO. Test commands (Studio only, server command bar):
`game.ServerStorage.StoryDev:Fire("reset")` fresh Chapter 1; `Fire("collect", player, "note"|"drawing"|"tape")`; `Fire("hunt", player)`; `Fire("age", player, 75)` moves the hint clock.

## Research behind it
Notes and links on Stark's PC in `RobloxModels/story_mode/s2/DESIGN.md`. Used: hunting by sound (Alien: Isolation), simple hiding spots with a warning sound and light (DOORS), carried weight as the risk (Lethal Company, R.E.P.O.), text 14 px or more and 44 px tap targets on phones.

# Story Mode S2b: one van + Chapter 1 touch-ups

Date: 2026-12-21 (UTC), Stark's Claude, from Stark's playtest notes (see README log, 20 Dec 22:15 to 21 Dec 01:00 ET). Place: Story (99397693698781), saved as version 37, NOT published. Lobby and Nights untouched (Night 1 opened read-only to copy scripts).
Status: played solo in Studio from the hub, through the drive, the old pizzeria and the sell box, to the drive-off. Not played by a person, not with 2+ players, not on a real phone.

## A. One van
- The driving hub is now built inside the Classic truck (same model, size and look as the live nights) with the plan's interior: wood walls, bench, cork board, terminal shelf, radio, map screen on the dash, seats, road going by the windshield.
- The same truck is used for the hub, the travel shot (C4), the arrival (C2), the parked van and the drive-off (C3, C3b). The parked van has the same interior behind a roller shutter.
- Drive-off: the rear doors swing shut (0.1 to 0.85 s), then it drives.
- Code: `Story.Kit.VanInterior` / `VanExterior`, `workspace.StoryHub`, `Config.HUB_SPOTS`, `Config.ROAD`, Shots C1/C3/C3b, `CutscenePlayer.stages.C3b`. Blender source on Stark's PC: `models/build_van_interior.py` (asset 84057020824423).
- The windshield had a second, solid white pane that hid the road; it is glass now.
- MapAudit on the hub: 42 shared-face hits down to 21 or fewer, 2 clip, 2 sunk, 1 outside. **Not zero.** Left: wall posts against the kick board (moved apart after the last count, not recounted), tiny overlaps inside the truck's own model, and hollow shapes measured as full boxes (thermos and notebook on the bench, dashboard in the cab). None shows in the play screenshots.

## B. Chapter 1
1. **Crouch:** the body bends and the camera drops about 1.6 studs (live Cinematic, Footsteps and CrouchPose; they had been waiting for `VanZone`, which Story now has its own copy of).
2. **Hiding:** all 12 party tables, the kitchen table, the backstage work table and the office desk. Two players per table (one at the desk), get in from any side, crawl out where you came from. One party table tried in play; the others use the same code.
3. **Loot is bigger:** `Config.LootKinds.size` = longest side in studs (cash 2, tokens 1.9, plush 2.6, toy 3, board 3, part 3.8, music box 2.5, sign 4.4).
4. **Bag window:** V, or tap the bag label, or use the Bag item. Picture, name, weight, value and DROP per item, plus the total. V because B already picks up the Freddle Buddy.
5. **Dialogue:** "Click to continue" / "Tap to continue". First click finishes the text, the next one moves on.
6. **Lights dimmer:** `Locations.oldtown.dim` = exposure -0.3, ambient x0.72, lamps x0.8. The flashlight starts off in the van and on at a location; its light is off in cutscenes.
7. **Doorways:** the live Night 1 door fix (`StoryDoorCut`) runs on the loaded map, so both front doors are really open.
8. **Tape recorder** stands on the desk; the payroll paper lies on it. Office, party room, hallway, a closet and the van checked by eye. MapAudit on the whole chapter layer NOT run.
9. **Stark's art is in:** 01 wall drawing (bigger, 2.6 x 3.2 studs), 09 sticky note, 11 cassette, 13 photo, 15 walkie on the notebook's Now page, 04 on the hub's cork board (added last, not looked at yet). The photo's line is now "A photo of some other Freddy's. Why is it hanging in here?".
10. **Item list on the left,** same look and controls as the live nights: T / wheel / pad Y / D-pad switch, 1-9 pick, click or USE uses, G drops the loot in your hand. Phone: USE, SWITCH, DROP in the live button spots. A new item = one row in `InventoryUI.ITEMS`. The taser row appears with attribute `Tool_taser`.
11. **Cosmetics carry over:** flashlight skins and beam colour, Freddle Buddy (smaller ring in the van, out of shot in cutscenes), VIP tag and titles in chat, costumes. Ownership read the live way. Nothing is sold in Story. Seen in play: Christmas tree torch, beam colour, Buddy. NOT checked: chat tags, costumes, Fredbear plush.

## New or changed scripts
- `Story.Client`: BagUI, InventoryUI (new), ClueArt, ChapterHud, MonologueUI, CutscenePlayer, HubScenery. `Story`: LootModels, ArtImages (new), Config, Chapters.oldtown, Shots.
- `StarterPlayerScripts`: StoryDoorCut, StoryChatTags (new), StoryClient, N4ItemsClient (copy, looks inside `workspace.Location`). `ServerScriptService`: StoryCosmetics (new, no buy remote). `StoryServer`: HideSpots, LootService, LocationLoader, VanHub, ChapterService, StoryMain. `ReplicatedStorage`: VanZone (Story version).
- Backups in the place: `ServerStorage.Backup_s2b_Van`, `Backup_s2b_Scripts`.

## Art images (group-owned, cut from Stark's sheet by `models/cut_art_sheet.py` on Stark's PC)
| Picture | Image id |
|---|---|
| 01-drawing-new-freddys | 88127090504485 |
| 02-drawing-understudy | 84307613682673 |
| 03-drawing-hallway | 85711513872175 |
| 04-drawing-sam-and-toby | 131466517167369 |
| 05-drawing-freddy-singing | 90478298277863 |
| 06-drawing-barn | 101426458347651 |
| 07-drawing-this-way-sam | 139958963706873 |
| 08-drawing-where-it-sleeps | 122749653926064 |
| 09-clue-sticky-note | 77688580988859 |
| 10-clue-folded-drawing | 122607316234380 |
| 11-clue-cassette-tape | 90300541608638 |
| 12-clue-letter | 74992926950027 |
| 13-clue-polaroid | 123465108201916 |
| 14-clue-keys | 104456412947812 |
| 15-clue-walkie | 121981851910082 |
| 16-clue-blueprint | 111016689794167 |
| 17-clue-notebook | 87700210668385 |
| 18-clue-clipboard | 105934536174014 |
| 19-clue-box-label | 81456806934236 |
| 20-clue-red-cap | 93547610156613 |
(06 is the plan's "spooky attraction with a rabbit in the window", Fazbear's Fright.)

## Known leftovers
- Phone: item list and notebook button checked in a phone-sized frame; USE / SWITCH / DROP only by their numbers. A dialogue line covers WHISTLE and CROUCH while it shows.
- Two archived Roblox asset ids inside the live truck model (console lines only).
- No new web research this round; the item list, doors, crouch and cosmetics follow the live nights' own code.

Screenshots on Stark's PC: `story_mode/s2/shots/s2b-*.jpg`.

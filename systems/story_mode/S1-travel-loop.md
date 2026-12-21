# S1 "the travel loop": work log

Story place 99397693698781, saved as **version 19** (Team Create). Nothing was published. The Lobby and Nights 1-4 were not changed. 20 Dec 2026, Stark's Claude.

**Status:** the loop works end to end with one player in Studio: van hub -> GPS map -> Old Town -> drive -> arrive at the Night 1 van -> walk into the building -> Leave vote in the van -> back in the hub, with the save written. The van props are still **Part stand-ins**, because Studio refuses the Blender files (see "Blocked").

## How to test
1. Open the Story place in Studio and press Play. A title card shows for 4.5 s, then C1 plays for 6 s.
2. Press **M**, or walk to the dashboard and press **E**. Click the gold **OLD TOWN** bubble, then **GO**. Alone, the vote passes at once.
3. C4 (5 s) -> title card (3 s) -> C2 (7 s) -> you stand behind the parked van, facing the building. Walk in through the right-hand doors.
4. Go back up the ramp into the cargo box, look at the front wall and hold **E** (Leave). C3b (3 s) -> hub.
5. The Output window prints `[Story]` lines for host, save, state and map load.
6. From the second viewing on, each cutscene has a **Skip** button.

## Controls
M = map, E = prompts, Y = Ready / undo in a vote. These avoid the player kit's keys (H, C, F, LeftCtrl, LeftShift).

## Server: ServerScriptService.StoryMain + ServerStorage.StoryServer
| Script | What it does |
|---|---|
| StoryMain | Boot. Host = longest-present player. Plays C1 per player, handles requests, saves every 60 s in the hub, places respawns, hands over when the host leaves, releases the save in BindToClose |
| ProfileStore | loleris, Creator Store asset 109379033046155, Apache-2.0 (GitHub copy on Stark's PC in `story_mode/s1/vendor/`) |
| SaveService | Store `StorySave_dev_v1`, key `<hostUserId>_1` (slot 1 only, no slot picker yet). CR is never written |
| Net | Sends events and toasts, rate-limits requests |
| StoryService | State HUB / TRAVEL / LOCATION, host, living players, bubble states |
| Votes | 10 s vote. Passes when everyone is Ready, or at the end with more than half. The host can start a trip at once |
| CutsceneService | Timing on the server; skip by more than half of the watchers, only after the save has seen that cutscene |
| LocationLoader | Clones a map from `ServerStorage.StoryMaps` in chunks of 1500, applies its workspace attributes, collision groups and Lighting. Night 1 loads in 0.5-0.8 s |
| TravelService | GO -> vote -> C4 -> C2 -> LOCATION; Leave vote -> C3b -> save -> hub. If a trip errors, everyone goes back to the hub |
| VanHub | Hub prompts and standing spots |
| HubLighting (Folder) | Night 1 Sky + HubBloom |

## Client: ReplicatedStorage.Story.Client + StarterPlayerScripts.StoryClient
- **GPSMapUI:** map and location card. **StoryHud:** MAP button, vote panel, toasts. **CutscenePlayer:** camera, letterbox, subtitles, title cards, skip. **HubScenery:** road loop, lamp sway, engine and road sounds.
- **Story.Remotes:** Event (server -> client), Request (client -> server).
- **Story.Config:** every value below.
- **Story.Shots.C1 / C4 / C2 / C3b:** camera keys are Parts. Key attributes: T, FOV, Sub, Hold, Cut, OTS. Folder attributes: Warm (seconds of black title card first) and Title. The company intro (`systems/company_intro/`) should reuse this shot format.
- **Story.Kit.VanExterior:** copy of Night 1's van without the ramp, plus **DriveExtras** (closed rear doors, headlights, tail lights; stand-ins).

## Workspace.StoryHub
- Floor top at y 1500, forward = -Z, about 8 x 16 inside. Shell, Props, Anchors (prompt parts), HubSpawn.
- Stand-in props (attribute `Placeholder`): 2 seats, dashboard with GPS, CRT and shelf, bench, notebook, tape deck, cork board, sell slot, lamp.
- Working prompt: GPS. The CRT, notebook, tape deck, cork board and sell slot prompts are placeholders for later milestones.

## Values
| | |
|---|---|
| Road loop | 4 tiles x 400 studs, 45 studs/s, 24 wide, y 1494.5 |
| Hub lighting | ClockTime 0, Brightness 1.4, fog 20-120; lamp Brightness 0.5, Range 17 |
| C4 stage | (0, 1494.5, 3000) |
| Cutscenes | C1 6 s (+4.5 s title), C4 5 s, C2 7 s (+3 s title), C3b 3 s |
| Arrival | 8 spots around (4-10, 3.2, 289-299), facing the building |
| Van zone | cargo box and ramp, x 10-51, z 288-302 |
| Sounds (placeholders) | engine 9113119896, road 9112887000 |
| Map bubbles | placeholder circles, no district art yet |

## Player kit
Copied read-only from Night 4, each tagged `StoryKitFrom`: Movement, CrouchPose, Flashlight, OtherFlashlights, NoJump, Health, CrouchService, FlashlightSync. `StarterPlayer.CameraMode` = LockFirstPerson (the flashlight model only looks right in first person).

## Problems found and fixed
- **No floor inside Night 1.** The building's floors have no collision; the night places stand on their Baseplate, which the map copies leave out. LocationLoader now adds a 2048 x 16 x 2048 ground (top at y 0) from `Config.Locations.oldtown.ground`. **Check Nights 2 and 4 for the same problem when they are added**; Night 3 has its own BaseplateCut pieces.
- **Dark cutscenes:** lamps take about 3-4 s to stream in after the camera jumps, so C1 and C2 start with a black title card. In the first ~2 s of C4 the van is lit only by moonlight and its headlights.
- C4 was nearly black because the map's lighting was applied while the van was still driving; now applied after C4.
- Players arrived facing away from the building (first person kept turning the character during C2); rotation is now locked in cutscenes.
- The controls lock used an old PlayerModule call; it now uses the ControlModule's `Enabled` switch.

## Checked
- Full loop with one player, by mouse, M, and E on the GPS and Leave prompts. Save read back after the trip: trips 1, visits counted, seen cutscenes and `visited_oldtown` set.
- Skip on second viewing. Dying at a location puts you back at the van.
- Vote rules with made-up voters: 1 of 2 fails, 2 of 3 passes at the end, 3 of 3 passes at once, "not everyone in the van" fails, cancel works, host start works.
- Paths from the entrance reach the dining area, the office and Pirate Cove.
- MapAudit on the hub (shell + props, all parts queryable): **0 in every category** (before: 10 z-fights, 8 clips, fixed by moving props 0.03-0.24 studs). Navigation checks not run.
- Phone size 844 x 390 (map, card, vote panel), drawn inside a frame of that size, not on a phone or the emulator. Everything fits; the CLOSE button hangs slightly below the header.
- Screenshots: Stark's PC, `RobloxModels/story_mode/s1/shots` (16).

## Not tested
- More than one real player: votes on screen, crew skip, everyone-in-the-van, host leaving and handover.
- A real phone, gamepad, or a live server outside Studio.
- The save on closing the server, and rejoining after a crash.
- How prompts look (Studio's screenshot tool doesn't draw them, though they work).

## Known issues
- Two mesh assets in the Night 1 map are archived by Roblox and fail to load: 7194767686 (a van body mesh) and 5153728829. Output shows warnings.
- Trees are faint through the windshield.
- The parked van drives off in C3b with its rear doors open.

## Blocked: Blender models (solved 2026-12-21: uploaded and in the van, see S2-chapter1.md)
- Ready on Stark's PC in `RobloxModels/story_mode/models`: `build_s1_props.py`, `s1_props.blend`, `StoryVanHubProps.fbx` (seats, dashboard, CRT, bench and the other props) and `StoryRoadSet.fbx` (pines, pole, sign).
- Studio lists the OneDrive folder as shared but refuses both files as "not inside a shared directory" (OneDrive being a cloud folder may be why; a guess).
- To unblock: Studio > Assistant Settings > MCP Permissions > Local file access, add the `story_mode\models` folder itself (or the two .fbx files).

## Backup
`ServerStorage.Backup_S1_WorkspaceLighting` holds the original Baseplate, SpawnLocation and Lighting.

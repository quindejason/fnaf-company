# Night 4 nightmares (haunted house, place 111983232059145)

**Status 17 Dec 2026 (u116, Night 4 place v124): playable solo in Studio with all four threats. NOT published; never had a real 2-player run.** Publishing needs quindejason's OK. Brady's target: publishable by **Sat 19 Dec 2026**.

Source: Brady's handoff "Night 4 and cosmetics handoff" (17 Dec 2026), written up here by Brady's Claude on 18 Dec 2026. **The live state is in Studio (Team Create), not here: open the place and read the scripts there before changing anything.** Robux items for Night 4 (u116) are in [`../night4_cosmetics/README.md`](../night4_cosmetics/README.md).

## Places and versions (17 Dec 2026, all saved, none published)
| Place | Place id | Saved version |
|---|---|---|
| Lobby | 105872289367070 | v491 |
| Night 1 | 139034145196316 | v393 |
| Night 2 | 123299741456715 | v331 |
| Night 3 | 133237505331886 | v206 |
| Night 4 (haunted house) | 111983232059145 | v124 |

Universe 10775635031, group 965559933. Update tag: **u116** (controls were u115).

## Map
- House from the old Night 4 place, shifted (0, +4, +151), about **1.8x normal scale**. Van parked on the street at its Night 3 coordinates, so ArrivalCine, VanRamp and VanZone are unchanged.
- All house doors removed except the hiding wardrobes.
- **37 scrap spots**, **8 wardrobes**, a van zone. Loot is sparse near the door and richer deeper in, measured by walking distance from `VanZone.DOOR_INSIDE`. Pieces worth 60+ get a gold highlight.
- About 70 floating or clutter props moved to `ServerStorage.Backup_u116_MapCleanup`.
- `N4SpawnGuard` pulls anyone outside VanZone back to `SafeSpawn` before `ArrivalDone`.
- `ServerStorage.MapReachable` regenerated for the house (1.875 grid, 3,346 cells).
- Other fixes: 29 wall lights have shadows off; the van rear doors' `ClosedCF` corrected; a stray SpawnLocation disabled; the flashlight re-arms after films and teleports.

## Scale
- Players are **1.3x** (`ServerScriptService.PlayerScale`).
- Fredbear and Foxy are 12.5 studs tall, Chica 12, so they fit the 15.3-stud doorways. Freddles are 1.4x. Brain eye heights were scaled to match.

## Threats
Animatronics: 16 rigid MeshParts + Motor6Ds each, built by `ServerStorage.N4Builder` from `ServerStorage.N4_Animatronics` (Brady's supplied models, converted from Sketchfab, uploaded by Studio import under group 965559933). Animated procedurally on the client: `ReplicatedStorage.N4Gait` (symmetric copy of SpringtrapGait) + SpringtrapStyle, run by `FreddyView.addN4`. **Claude does not author animations or jumpscare scenes for these characters.**

| Threat | Workspace model / script | Behaviour (u116 values) |
|---|---|---|
| Nightmare Fredbear | `workspace.Freddy` / `FreddyBrain` | Hunts by sound only, stays downstairs. Chase speed 12.6 x difficulty. |
| Nightmare Chica | `workspace.Springtrap` / `SpringtrapBrain` + `ChicaRules` | Only targets players carrying 2+ scrap (`CarryCount`). Chases on sight at 8.4 x difficulty. Freezes while observed. 0.9 s grace before her first strike. Players with 2+ who see her drop everything (`ServerStorage.N4DropScrap`). |
| Nightmare Foxy | `workspace.Foxy` / `FoxyBrain` + `ServerStorage.N4FoxyCorners` | Spawns in a dark corner; none near the entrance or in the first 45 s. Sits still (hidden while `Active=false`). 2 s of flashlight makes him vanish. 4.5 s of line of sight makes him charge at 21 x difficulty. Relocates after 40 s unseen. |
| Freddle swarm | `FreddleService` (server) + `FreddleView` (client), `ReplicatedStorage.N4FreddleTemplate` | Inside the house only. Fills in 50 s. Flashlight clears them in 0.4 s. They gnaw for 2-5 dps instead of killing. |

These values replace the older ones in this file (Foxy 8 s / 20-35 s cooldown, Freddles 25 s / ~1 s).

Jumpscares: FreddyJumpscare variants (Fredbear slow loom, Chica lunge, Foxy pounce); Freddles in FreddleView. Audio cues: `FoxyCue`, `FreddleCue`.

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
1. Lobby `NIGHTS[4]` card and `PlaceConfig.NIGHT_PLACES[4]` in the Lobby and Nights 1-3.
2. Night 4 badge; Scaredex models for the four threats.
3. A real 2-player run (Studio local server with 2 players at minimum), including the Freddle Buddy.
4. u115 controller and phone controls on a real device; phone layout check in Night 4.
5. Balance pass (loot spread, threat speeds, Freddle fill time).
6. quindejason: pass/product ids (see `../night4_cosmetics/README.md`) and the publish OK.
7. Before saving for publish: `DevTouchUI` off; `DevPassesOff` set or confirm `syncStudio` only grants to devs.

## Backups (each place, ServerStorage)
`Backup_u116_PlushArc`, `Backup_u116_Skins`, `Backup_u116_HideSpots`, `Backup_u116_MapCleanup` and others named `Backup_u116_*`.

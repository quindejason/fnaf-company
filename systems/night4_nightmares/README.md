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
| Night 4 (haunted house) | 111983232059145 | v142 |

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

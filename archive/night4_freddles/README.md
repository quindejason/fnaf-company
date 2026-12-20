# Archived: the Night 4 Freddle swarm (enemy)

**Archived 19 Dec 2026, 21:50 ET (u132), asked by Hannah:** "remove the frettles from the tutorial and from the night 4, but leave them in the code and archive them because we'll add them back later ... Keep the buddy, just remove them as an enemy animatronic in night 4."

The Freddle **swarm enemy** is out of Night 4 and out of the Night 4 tutorial tape. Nothing was deleted. The **Freddle Buddy** companion (Robux item) and the **Freddle Treat** are not affected and still work.

## Where everything is now

### In Studio: Night 4 (place 111983232059145), folder `ServerStorage.Archive_u132_N4Freddles`
Every moved instance carries the attribute `ArchivedFrom` (its old parent). Scripts are `Disabled = true`. The folder has a `README` StringValue with these same notes.

| Instance | Class | Was in | What it does |
|---|---|---|---|
| `FreddleService` | Script | `ServerScriptService` | Per-player hidden meter (`FreddleMeter` 0..1, fills in 50 s inside the house only, 70 s grace at the start, paused while hiding, in the van or while Fredbear/Chica chase you within 45 studs). Swarm anchor (`FreddleAnchor`) trails 4.5 studs behind you. Flashlight on the swarm for 0.4 s (`CLEAR_NEED`) clears it, then 18-34 s rest. At 0.8+ it gnaws for 2-5 dps (`FreddleGnaw`) instead of killing. Creates RemoteEvents `FreddleJumpscare`, `FreddlesCleared`, `FreddleLit` in ReplicatedStorage at runtime. Fires `ScaredexHit(pl, "Freddles")` on a gnaw death. |
| `FreddleView` | LocalScript | `StarterPlayer.StarterPlayerScripts` | Draws your own swarm (`workspace.FreddleSwarm`, client-only) from `N4FreddleTemplate`, grows with your meter, bursts on clear. Beam check against the Freddles on screen -> `FreddleLit` (u120 fix: the server can't know where the drawn swarm is). Freddle jumpscare. |
| `FreddleCue` | LocalScript | `StarterPlayer.StarterPlayerScripts` | Scurry loop at the anchor, giggles that speed up as the meter fills, scatter sound on clear, gnaw bites (sound ids 8015092041, 105364494590246, 9117343916) and a red edge pulse (`FreddleGnawPulse` ScreenGui). |
| `N4FreddleTemplate` | Model | `ReplicatedStorage` | The small dark swarm Freddle (1.4x). Only FreddleView and the tutorial's archived CAM 07 scene used it. The Buddy uses its own model, `ReplicatedStorage.FreddleBuddy`. |
| `TutorialTape_before` | LocalScript (disabled) | copy of `StarterPlayer.StarterPlayerScripts.TutorialTape` | The tape exactly as it was before u132: five cameras including CAM 07 (Freddles). |
| `README` | StringValue | | Restore notes. |

Older copies also exist: `ServerStorage.Backup_u120_Playtest`, `Backup_u124_MapScale.Scripts`, `Backup_u114_n4_qualitypass`, `Backup_u116_FreddleArms`, `Backup_u116_Scale` (older versions; use the u132 archive, it is the newest).

### Left in place on purpose (harmless while there are no Freddles)
- `ServerStorage.N4_Animatronics.Freddle`: the source model `N4Builder` built the template from.
- `ScaredexService.NAMES.Freddles = "freddles"` (Night 4) and Lobby `ScaredexModels.freddles`: no `Freddles` model exists, so nothing is ever discovered.
- Ray-exclusion lists that skip `workspace.FreddleSwarm` / `workspace.Freddles` with `FindFirstChild` (FoxyBrain lines ~75 and ~330, TutorialTape, MotionRadarClient, N4ItemsClient `dangerNear`, N4Items cleanup list) and the comment in `HomeFloor`. They do nothing when the folder is absent and are ready for the return.
- The tutorial's CAM 07 scene code is still inside `TutorialTape` as `archivedFreddleScene` (not played), with the `newFreddle` helper.

### Tutorial tape (Night 4 `StarterPlayer.StarterPlayerScripts.TutorialTape`)
Was 5 cameras: CAM 01 Fredbear, CAM 05 Chica, CAM 06 Foxy, **CAM 07 Freddles** ("freddles pile up behind you." / "turn round. light them up."), CAM 04 locker. Now 4: CAM 01, CAM 05, CAM 06, CAM 04 (about 4.8 + 1 s shorter).
Edits: `SCENES = { 6.0, 5.5, 5.0, 4.6 }`, `SWITCHES` 4 entries, `SHOTS` without `(-4.65, 8.4, 170.93)`, the two Freddle captions commented out and the locker captions renumbered 5 -> 4, `scenes[4]` (Freddles) renamed `local archivedFreddleScene`, the locker scene `scenes[5]` -> `scenes[4]`. A `u132` comment above `SCENES` says how to undo it.

### Lobby (done in u131, same day)
SCAREDEX.EXE lost the FREDDLES card (N4 set 3/3, 700 CR), the ELEVATOR.EXE blurb and NIGHT4.EXE pop-up say three nightmares. See `systems/night4_nightmares/README.md`, section u131.

## How to bring the Freddles back
1. Night 4: move `FreddleService` back to `ServerScriptService`, `FreddleView` and `FreddleCue` to `StarterPlayer.StarterPlayerScripts`, `N4FreddleTemplate` to `ReplicatedStorage` (each's `ArchivedFrom`), set `Disabled = false`.
2. Tutorial: put `4.8` back as `SCENES[4]`, a fourth `1.0` in `SWITCHES` (five total), `Vector3.new(-4.65, 8.4, 170.93)` back as `SHOTS[4]`; uncomment the two Freddle captions as scene 4 and set the locker captions back to 5; rename `archivedFreddleScene` to `scenes[4]` and the locker `scenes[4]` back to `scenes[5]`. Or just swap in `TutorialTape_before` if nothing else changed in the tape since.
3. Lobby: add the FREDDLES card back to `LobbyComputer` `DEX` / `DEX_SETS[4]` and `ScaredexService.NIGHT_SETS[4]`, and the menu text (`PlaceConfig.NIGHTS[4].blurb`, `N4LaunchPopup` `HOOKS`/`NOTES`). Re-price the N4 set reward if wanted.
4. Re-check `HomeFloor` (Freddles have no HomeFloor = whole map), Foxy/Chica ray excludes (they still list `FreddleSwarm`), and the Buddy's danger check (`N4ItemsClient` `dangerNear` looks in `workspace.Freddles`; the swarm folder is `FreddleSwarm`, so add it there if the Buddy should flee the swarm).
5. Playtest solo: meter fills only inside the house, the beam clears in ~0.45 s, gnaw damage, sounds, no swarm left after leaving the house (u120 test list in `systems/night4_nightmares/README.md`).

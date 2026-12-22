# S20: Chapter 3's extra stage and Chapter 6 "Wrecked" (22 Dec 2026, Brady's Claude)

Saved in Story v153 (still in v163), NOT published. Players can't reach either: `Config.OPEN_CHAPTERS` = 2. Rules for all stages: `S18-longer-chapters.md`.

## Chapter 3: the ventilation (`StoryServer.Stages.fairground`)
A while after the office tape the ventilation fails. Red light and a siren; he can't hear anybody, nobody can hear him, and he no longer stops when looked at. Reset it at the panel in the generator room (on foot or through the crawl vent). The reset is loud and he comes to look; the vent is the way out. "All found" waits for the reset. Panel prop: `Layer.VentPanel`. Originals: `ServerStorage.Backup_s21_Ch3`.

## Chapter 6: where things are
| What | Where (Story place) |
|---|---|
| Words, clue, loot, hiding places | `ReplicatedStorage.Story.Chapters.wrecked` |
| Stages and the run (server) | `ServerStorage.StoryServer.Stages.wrecked` |
| The run's path and obstacles | `ReplicatedStorage.Story.ChaseTrack` (server, client and the built corridor all use it) |
| The big one: body | `ReplicatedStorage.Story.Understudy` |
| The big one: movement, sounds, camera | `ReplicatedStorage.Story.Client.UnderstudyFX` |
| Props and the run's corridor | `StoryServer.Ch6Layer` (corridor in `Run`, far south of the building) |
| Originals | `ServerStorage.Backup_s22_Ch6` |

## Stages
1. `gate`: the office is behind a shutter, the crank is gone. Now and then the big one crawls over the ceiling above somebody. Whoever moves while it listens is hit.
2. `crank`: found in Parts and Service. Opening the shutter is loud, so it comes at once.
3. `office`: the clue. Taking it brings the big one down.
4. `chase`: a run of about 50 seconds along a corridor of its own. Duck under beams, dodge blocked halves, pick the open door (random each try). **No jumping:** nobody can jump in Story (Hannah's rule), so the plan's jumps became ducks.
5. `out`: it is stuck in the front door, get to the van.

Nobody dies in the run: whoever is caught waits, one who makes it is enough, and when nobody is left it starts again from the start of the run. After 3 tries it starts further behind. Everything before the run is lost on death as usual.

## Rebuilding
Change a number in `ChaseTrack` and the corridor in `Ch6Layer.Run` no longer fits. Change both. `s` is studs along the path, `side` is studs to the right of its middle.

## Tested in Play (one player)
Chapter 3's stage from failure to reset. Chapter 6: reveal, failed ducks, getting caught, restart, dying during the run, a clean run, escape, drive-off, a first replay. No script errors.
Not tested: replay passes after the last change, a revive during the run, sliding with the real C key, the kinder start, 2+ players, sound, phone, gamepad.
No cutscenes of its own yet (the plan's C5 to C9): short in-game shots stand in.

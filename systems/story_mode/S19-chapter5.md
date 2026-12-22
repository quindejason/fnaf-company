# S19: Chapter 5 "The Safe Room" (22 Dec 2026, Brady's Claude)

Saved in Story v139, NOT published. Held back from players by `Config.OPEN_CHAPTERS` = 2. Same rules as `S18-longer-chapters.md`: new stages instead of more clues, dying costs the night, a revive keeps it.

## Where things are
| What | Where (Story place) |
|---|---|
| Words, clues, hunters, loot | `ReplicatedStorage.Story.Chapters.saferoom` (reuses Chapter 1's tables, hiding places and loot spots) |
| Stages | `ServerStorage.StoryServer.Stages.saferoom` |
| Props | `StoryServer.Ch5Layer` (door, poster, crate and plush, lamp, boxes, stage lights, walkie charger) |
| Hunters | `StoryServer.Ch5Kit` (Freddy and Bonnie from N1Kit, attribute `Stalker`) |
| Map pin | `Config.Districts` id `saferoom`, `replaces = "oldtown"`: it takes over the Old Town pin once unlocked |
| Originals | `ServerStorage.Backup_s20_Ch5` |

## Stages
1. `wall`: find the crooked poster at the end of the restroom hallway, hold to use the key. Loud: Freddy comes.
2. `room`: go in. The gold plush is the bait.
3. `trap`: taking it slams the door. Bonnie moves only while nobody looks and the wind-up lamp (12 s) is off. The tape is in one of three boxes, random. Then force the door.
4. `show`: the band plays 15 s (steps can't be heard), stops for 8 s (steps carry further). Cross to the charger backstage.
5. `out`: Bonnie stands in the hallway by the exit. Look at him while you pass.

The door is a prop on a closed wall with a short fade, so hunters never follow through it. `self.minds` in the stage makes players inside and outside the room invisible to the hunter on the other side.

## New parts other chapters can use
- `FreddyBrain`: `park(pos, heading)`, `track(player)`, `pace`, `opts.pinned`.
- Clue fields: `worth` (paid once when the van drives off), `quiet` (tape is not played on pickup). Lines can be `{ text, who }`.
- Stage API: `collect`, `fade(player, lookAt)`, `hush`, `personal`, `rootOf`. Optional stage functions: `minds`, `pinned`, `onLost`. `run.loud` multiplies step noise.
- Chapter field `horror = true` brings back the Night 1 lamps.

## Lessons
- No path leads down from the show stage: get a hunter off it with a patrol route first, then `visit`.
- Two prompts on both sides of a wall need a short range, or the wrong one fires through the wall.
- Never let a player step through a fade into a waiting hunter: the door says "He's right outside" and stays shut.

## Tested in Play (one player, Studio)
Every stage, Bonnie freezing when watched and under the lamp, a hit, dying in the trap and starting over (0 of 3, everything back in place), reviving during the show with both clues kept, finishing, $800 paid once, notebook pages, a replay with the room open. No script errors.

Some clues were collected with the Studio test hook in the second and third run.

Not tested: 2+ players (one inside, one outside), sound by ear, phone, gamepad, the whole chapter in one go without test shortcuts, the plush being gone on a replay (fixed after the last replay test).

# Dying costs the night, and longer chapters (22 Dec 2026, Brady)

**State 22 Dec, 04:15 ET: played in Studio with one player, saved in Story v132, not published.** Backups there: `ServerStorage.Backup_s18_Night`
(before the death rule) and `Backup_s19_Stages` (before the stages).

Brady asked for two things: dying loses the clues of that night, so a revive is worth something; and from Chapter 3 on the
chapters get longer, but not by packing in more of the same. Chapters 1 and 2 keep their length.

## 1. The death rule (all chapters)
| What happens | Clues found tonight | Bag | Building |
|---|---|---|---|
| You die and press START OVER (free) | the ones **you** found go back where they were | stays where you fell | if nobody else is standing: animatronics home and asleep, lights on, stages back to the first one still missing a clue |
| You are revived (Second Shift, Team, Golden Freddy's end) | kept | Second Shift and Team: kept | carries on |
| The van drives off | saved for good, also 1 or 2 of 3 | banked | |
| The host quits mid-night | lost | as before | |

Cash already sold stays. Loot does not come back on a restart (no farming). Used items stay used. Checkpoints are gone.
Code: `ChapterService` (`run.got`, `run.by`, `loseClues`, `newNight`, `startOver`), `FreddyBrain.reset`, `BBAlarm.reset`,
`StoryService.tonight`, `DeathUI` (says what you lose and what a revive keeps).

## 2. Longer chapters: stages
The rule: **three clues stay three clues. Each stage changes one rule of the game**, and the place itself changes with it.

What other games do, and what we took from it:
- Left 4 Dead's director runs in build-up, peak and relax, and stops sending enemies after a peak
  ([Valve, GDC 2009](https://cdn.fastly.steamstatic.com/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf),
  [modl.ai](https://modl.ai/?p=1984)). Ours: a quiet stretch after every loud beat.
- Doors puts one-off rooms and chases between its normal rooms, such as Figure's library at 50, where you play by sound
  ([overview](https://sites.google.com/view/doors-the-guide/important-rooms)). Ours: one set piece per chapter that happens nowhere else.
- Horror stops working when it only goes on longer: critics fault Alien Isolation for its length and fetch quests
  ([PCGamesN](https://www.pcgamesn.com/alien-isolation/runtime)), and horror can't keep escalating like an action game
  ([Game Developer](https://www.gamedeveloper.com/design/the-back-half-problems-of-horror-design)). Ours: 5 or 6 short stages, no filler errands.
- Losing progress makes the risk real ([in defense](https://gamedeveloper.com/design/in-defense-of-major-setbacks)) but replaying the
  same thing only annoys ([against](https://www.gamedeveloper.com/design/how-punishment-systems-hurt-gameplay)). Ours: the second try is
  faster because you know the house, long tape recordings don't play twice, and chases retry from the chase.
These are mostly articles, not measurements. Tune with real playtests.

### How to build one
A module `StoryServer.Stages.<chapter id>` returns `function(S)`; `ChapterService.stageApi()` lists what `S` offers. It must give
`objective`, `hint`, `onClue`, `finale`, `openAll` (replay), `reset`, `destroy`, `go` (test hook). The words live in
`Story.Chapters.<id>.stages`. Chapters without a module work as before. Test: `StoryDev:Fire("stage", player, "dark")`.
`reset` must work out the stage from the clues the crew has: people come back with one or two saved.

### Chapter 4, built (`Stages.sycamore`)
| Stage | What opens or changes | New rule |
|---|---|---|
| search | only the ground floor; iron gate on the stairs, shutter on the garage | Fredbear listens |
| phone | blueprint found: the kitchen phone rings and Fredbear walks to it, looks, and leaves | get to a spot he is drawn to |
| upstairs | the voice on the phone opens the gate; Chica wakes | she wants loot (2 or more in the bag) |
| visit | Toby's note found: Fredbear climbs the stairs and stands outside the closet for 9 s | crouch in Toby's closet and don't move |
| dark | the power dies; breaker box under the stairs, hold 2.5 s | flashlight on = seen from 1.8x as far, off = 0.4x |
| garage | power back, shutter rolls up, loud | the garage joins Fredbear's round |
| out | keys found | long sneak to the front door, or the garage door: 7 s, loud, both come |

Props in `Ch4Layer`: Phone, StairGate + GateBlock, GarageShutter + ShutterBlock, Breaker, GarageButton. Flood test: with the
blocks in, 0 cells upstairs and 0 in the garage can be reached; open, 3544 and 536.
`FreddyBrain` got `visit`, `goHome`, `setRoute`, `held` and `opts.glare`.

### Plan for the others (written before they were built)
**Built since, all four:** Chapter 3 and 6 in `S20-chapter6.md`, Chapter 5 in `S19-chapter5.md`, Chapter 7 in `S21-chapter7.md`. Those files are right where this list differs.
- **Chapter 3, light touch.** Keep the clues. After the office tape the ventilation fails: red alarm light, everything sounds
  dull, Springtrap no longer slows down. Reset it at the panel at the far end, through the crawl vents. Then the wrong-voice moment in the quiet
  after it, then the cap, then the sneak-out with the calling walkie. One new rule, one new place to reach.
- **Chapter 5, the first Freddy's again.** (1) Freddy's is awake and knows you: the known building, Freddy only. (2) The key opens the
  Safe Room; Bonnie moves when nobody looks. (3) The door shuts behind you: a crew has to split, one keeps a light on Bonnie, one searches;
  alone, a lamp you place does the holding. (4) The show starts by itself: stage lights and music cover your steps while it plays, silence
  when it stops, so move in the loud parts. (5) Out through the back hallway with Bonnie at the exit.
- **Chapter 6, the chase.** Quiet, wrecked, nobody there (no hunters at all), the sketchbook, then the chase.
- **Chapter 7, the finale.** Walk-in, workshop, reveal, three escape phases, as in `plan/03-story/07-act1-finale.md`.
- **Exception to the death rule (told to Brady 22 Dec, he can change it):** the Chapter 6 chase and each Chapter 7 escape phase retry from their own start.
  A full night before each try at a chase would be the tedium he wants to avoid. Everything before the chase is lost as usual.

## 3. Tested in Play (one player, stages reached partly with the test hooks and teleports)
Pass: dying with 1, 2 and 3 clues in Chapter 1 to 4 (clues back, hunters home, stages back, right text on the restart screen); a granted
revive keeps them; driving off with 2 of 3 saves them and coming back starts from there; dying then loses nothing saved; the tape does not play twice;
every Chapter 4 stage; the garage door way out; the replay.
Fixed on the way:
- Papers on the Chapter 4 desks were invisible: eye height is about 8.6 and those desk tops are 9.5 to 12. They now hang on the front
  edge (`hung()` in `Story.Chapters.sycamore`). Do the same for anything on tall furniture.
- Lines from before a restart, or from the building once you drove off, kept playing. The server sends `hush`, the client clears the queue.
- Fredbear now walks straight home when he is on the wrong floor (he used to dawdle where the player hides).
- The garage door motor was looked up in the wrong place, so the door never opened. The replay reset left the shutter closed.
- The van marker stays clear of the hotbar and the bag card.
Not tested: 2+ players (one dies, others stand; two in the closet), dying in each single stage, sound, phone, gamepad, a person playing it through.

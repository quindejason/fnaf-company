# Apply this to every chapter and every night (read before building or releasing one)

23 Dec 2026, Brady's Claude (u239). Asked by Brady: *"since u didnt apply the same fixes u made ot chapters one and two across all chapters, make note of it in the github somehwere so any claude working knows that those need to be applied to all nights."*

**Status (u245, 23 Dec 2026, 21:55 ET):** done and tested in the Story intro, Chapters 1 and 2. **Chapters 3 to 7 do NOT have these unless the "Shared" column says yes.** A chapter is not ready to release until every row below is true in it and it has been played from start to end, alone and with two players.

Next chapter = Chapter 3 (`fairground`, Fazbear's Fright, `S6-chapter3.md`). Brady promises players a new chapter **every other day**, so it is the next job.

## Checklist per chapter
| # | Rule | How Chapters 1 and 2 do it | Shared already? |
|---|---|---|---|
| 1 | A sign on a shutter rolls up with the shutter, never floats | `Stages.oldtown` line ~75 and `Stages.ridgeway` ~78: sign and screws are moved with the slats | No, each stage script |
| 2 | Working on a machine (generator, fuse box, winding, cranks) is silent. Only the **finished** job makes noise, then the animatronic comes after a moment to get away | `Stages.oldtown` ~175 and ~244, `Stages.ridgeway` ~218 and ~253 | Partly: Chapters 3 and 4 (cage, breaker) call him 4 s after the job now, not played. Check every other job |
| 3 | Hearing 15 to 20% lower than before 23 Dec | `Chapters.oldtown` `hearMult` 3.2 to 2.65. Do the same to each hunter's `hearMult` and test that walking near him still matters | Yes: every hunter in all seven chapters is 17 to 18% lower (u245). Only Chapters 1 and 2 are played with it |
| 4 | Animatronics treat shut doors as real: they go around or shove them open, never walk through | `HideSpots` (doors in the path planner), `Doors`, `FoxyRunner` pushes doors | Yes, but check every door in the new map |
| 5 | A noise from a place he can't stand on sends him to the nearest free floor in the same room, and he tries another way before giving up | `FreddyBrain` ~156 and ~692 | Yes for hunters that use `FreddyBrain` |
| 6 | (Since u242 the whole chapter is rebuilt, see row 23.) After everybody died and started over, the animatronic is active again within about 12 s of someone going inside (it used to be 80 s) | `Stages.oldtown` ~507 | No |
| 7 | After **every** `task.wait` in a stage, `if gen ~= my then return end` before showing meters, parking an animatronic or playing a sound. Otherwise a finished try leaks into the van | everywhere in both stage scripts | No |
| 8 | A dead body inside must not start the clock of the next try | `ChapterService` ~787 | Yes |
| 9 | At a machine your body turns with your eyes, so anything that checks "is somebody looking" works while you work | `JobHands` ~187 | Yes |
| 10 | Messages sit under the meters, not on top | `JobHands` ~370 | Yes |
| 11 | Music: almost none. No lobby songs. A very quiet creepy track once in a while, loud music only when one of them is really after you | `Story.Config` `Ambience` (volumes are set by measured loudness) and `StoryAmbience` | Yes. New chapters add their own row and set `Heat` only for real danger |
| 12 | Only animatronics that belong in the chapter are there. Chapter 1 is Freddy only | `Chapters.<name>` | No |
| 13 | The first time you see each animatronic move, your character says one short line about how to survive it | `ChapterService` ~105, `S.meet(...)` | Partly: give the new one its line |
| 14 | A job already done on an earlier visit still works on a replay, and gives nothing twice | `Stages.oldtown` ~500 | No |
| 15 | Two prompts never share a key at the same spot (hide under the desk against rewind the tape) | `Stages.oldtown` ~191 | No |
| 16 | Cutscenes short, few words, the player does the big moment (grab the lever yourself). Hands and models animated in Blender | `IntroPlayer`, `IntroArm`, `art/story/intro_lever/` | No |
| 17 | The first thing to take is impossible to miss: in sight of the door, big, glowing edge, on a dark board. Walk past it and a line plus an arrow send you back | `Chapters.oldtown` `first`, and `rim` / `board` on the clue; `ChapterService` `nudge` | Shared code, each chapter fills in its own `first` |
| 18 | On touch every timing job is a tap (or hold) anywhere on the screen, never a small button. No dark box over the screen while hiding | `JobHands` (`StoryTap`), `StoryHide` | Yes |
| 19 | An animatronic that comes close to your hiding spot starts the breath check: quiet = he leaves, fail = he drags you out | `FreddyBrain` (`CLOSE`, `inspect`), `FoxyRunner` `quiz`, `ChapterService` `askBreath` / `rip` | Yes for `FreddyBrain` and `FoxyRunner`. Other hunters: check |
| 20 | Two hits kill: 50 per hit, the second one is the jumpscare | `swipe = 50` | Numbers are set in all seven, only Chapters 1 and 2 are played |
| 21 | After the first hit you limp and he comes straight back. The taser ends the limp and gives a head start, without it getting away is hard | `StoryServer.Hurt`, `FreddyBrain` (`RAGE`), `InventoryUI` | Yes for `FreddyBrain` and `FoxyRunner` |
| 22 | No "hold the office doors" part. Brady scrapped it: press Play, hear the tape, Toby cuts in | `Stages.oldtown` `play` | No |
| 23 | Whole crew dead = the whole chapter restarts: map, clues, loot (same pieces, same spots), jobs, power, taser. Somebody still standing = nothing restarts, the dead player watches (row 24). Keep nothing outside the map or `run`, and do not count on progress surviving a wipe | `ChapterService` `wiped` / `startAgain`, `TravelService.again`, `LootService.layout` | Yes, but play a wipe in every new chapter |
| 24 | Down while somebody still stands = you stay down and watch them, like Classic: REVIVE? in the middle for 5 seconds, then REVIVE.EXE at the side. Back by a revive, when the van leaves, or when the whole crew is down (row 23). Hide new HUD pieces while the player attribute `Spectating` is set, and never count on a dead player coming back by themselves | `ChapterService` `settle`, `StoryServer.Spectate`, `Story.Client.SpectateUI` | Yes, but check new HUD pieces |
| 25 | The current task is always on screen as a small check box (u246): three rows at most, the oldest fades out, no window. It says WHAT, never where or how (Brady: "it shouldn't baby the player"). An event (power cut, the run, robbed) turns the current row red. Only after 90 s at the same task an arrow points there | `Chapters.<name>` `tasks` (id, text), `at` / `done` / `goal` / `event` in the stage script, `ChapterService` `tasks` / `guide`, `ChapterHud` `paintList` | Shared code. Chapters 3 to 7 only show the one line from `objective()` until they get their own `tasks` |
| 26 | The last task says how to leave: "Get back to the van", and inside it "Drive away (1 of 2 in the van)" with an arrow to Leave | `ChapterService` `boarding` | Yes, unless the chapter has its own ending (`backObjective`) |
| 27 | Foxy hunts all chapter long, not once: awake a while after you walk in, then again and again. The flashlight stops him. He also listens at your locker, also when you hide right after his first hit | `Chapters.ridgeway` `foxy`, `FoxyRunner` (`sniff`) | Shared code, needs a `foxy` row |
| 28 | Balloon Boy takes your batteries: no light for 7 s. A taser on him or a spare battery brings it back at once | `BBAlarm`, `Chapters.ridgeway`, player attribute `FlashStolenUntil`, `Flashlight` | Shared code |

## Golden Freddy (149 R$, the best seller): test in every new night and chapter
Two players. All five problems below were real bugs until 23 Dec.
1. He spawns on real floor, not in a wall or under the map.
2. Spawn guards and stuck checks skip a character with the `GFCharacter` attribute. Night 4's guard used to pull him back.
3. His own body doesn't trigger the "animatronic near" static and shake on his own screen (`OldCamera`).
4. Grab reach is scaled to his rig (`GoldenFreddyConfig.GRAB_RANGE`).
5. When he finishes someone, their view snaps to his face (`GoldenFreddyClient`).
6. A saved revive says "USE (1)" and is not charged again. With nobody left to hunt he is refused and the revive is kept.
7. In Story his turn ends when the van leaves. In ENDLESS he becomes a waiting ghost when the crew takes the stairs.

## The Nights and Endless (u244, 23 Dec 2026)
| Rule | Nights 1, 2, 4 | Night 3 | ENDLESS |
|---|---|---|---|
| Breath check when one comes close to your hiding spot (row 19) | Yes: `BreathCheck`, `BreathClient`. Night 2 Balloon Boy and Night 4 Foxy still give up when you hide | No hiding places | Yes: `Endless.Breath`, `EndlessBreath`, also for a friend playing Golden Freddy. The old hold-Space breath is gone |
| Tap anywhere on phones (row 18) | Yes | Nothing to time | Yes (`EndlessTap`), the safe keeps its own button |
| No flashlight or meters while you spectate (row 24) | Yes | Yes | Yes |
| Doors are real (row 4) and the Golden Freddy list | Yes | Yes | Golden Freddy list only |
| Two hits to die (rows 20, 21) | **No, on purpose:** Brady wanted instant kills in classic mode (u234). Asked again 23 Dec, no answer yet | same | same |
| Silent work and lower hearing (rows 2, 3), task list (row 25) | Not done: Brady asked for them in Story | same | same |

## From the Chapter 2 playtest (u247, 24 Dec 2026)
1. A sudden runner (Foxy) gives you a fair moment: within 34 studs of his cage he rattles 1.5 s longer, and your light already counts then, also through the cage. Test it standing right in front of him.
2. After a hit he stands over you, never inside your camera (`FreddyBrain` and `FoxyRunner`: he stops within reach until you can be hit again).
3. The flashlight battery does not drain while your hands are on a machine.
4. No pure white cloth or paper: it burns out in the flashlight. Tone the colour down until the pattern shows.
5. Use Roblox's own sounds. An uploaded one can be taken down later, as the old wind was (81404060588532; now 9113286969).

## Releasing a chapter
1. Play it alone and with two players against this list. Save and publish the Story place.
2. In the live lobby: F2 > LAUNCH, chapters +1, press twice. No Lobby publish needed; every server follows within a minute.
3. The words "next chapter very soon" and "new chapter every other day" on the update card, the case window and the end of the last chapter follow the number by themselves.
4. If something is wrong: set the number back with the same button.

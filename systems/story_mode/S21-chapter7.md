# S21: Chapter 7, the end of Act 1 (22 Dec 2026, Brady's Claude)

Saved in Story v163, NOT published. Players can't reach it: `Config.OPEN_CHAPTERS` = 2. With it all seven chapters of Act 1 can be played from start to end.

## Where things are
| What | Where (Story place) |
|---|---|
| Words, clues, routes, hiding places | `ReplicatedStorage.Story.Chapters.finale` |
| Stages (server) | `ServerStorage.StoryServer.Stages.finale` (the header lists every stage) |
| Toby's copy: body | `ReplicatedStorage.Story.TobyBot` (kid-sized rig, parts named `T_...`) |
| Toby's copy: poses, shots, countdown, title card | `ReplicatedStorage.Story.Client.TobyFX` |
| Props | `StoryServer.Ch7Layer`. The workshop is built beside the map around x 600; the hatch and the lift are fades |
| Hunters | `StoryServer.Ch7Kit` (Freddy, Bonnie and an empty model "Toby" that `FreddyBrain` drives) |
| Map pin | `Config.Districts` id `finale`, takes over the Old Town pin |
| Originals | `ServerStorage.Backup_s23_Ch7` |

## Stages
1. `walk`: the building is lit and decorated, Freddy and Bonnie stand in the entrance and never move. Arrows lead to the Safe Room hatch.
2. `shop`: look around the workshop, then the curtain.
3. `reveal`: a 15 second shot, then lights out.
4. `seek`: he counts (hears nothing), then looks: he goes from bench to bench and pulls out whoever is under the one he stops at. Two fuses from beside the stage into the lift panel, one at a time; then hold out until the lift is down. A flashlight held on him for 0.8 s stops him, then not again for 8 s.
5. `power`: the band is so loud that steps don't count; the front doors are locked. Pull the lever in the office. After 15 s he is upstairs too.
6. `dark`: power off, doors open, everyone loose and listening. Leave by the front door.
7. `engine`: five holds on the ignition while he crawls across the lot. Light pushes him back, but he gets used to it.
8. `won`: a last shot, the third clue, the van leaves by itself. In the van: a short radio scene, once per save, then the Act 1 title card.

**Dying from the reveal on costs no clues:** the crew restarts the part it was in (`CHECK`). After 3 deaths in a part he is slower and the van needs 4 holds. A second visit is loot only, hatch shut, Freddy and Bonnie awake.

## New parts other chapters can use
- Stage API: `S.toby` (third hunter), `S.caught(player, name)`, `S.leave()`, `run.kit`. Optional stage functions: `onCatch` (own catch shot), `back` (text on the death screen, which then says "TRY AGAIN?").
- Chapter fields: `kit`, `hubScene`, `ending`.
- Tip `lighton` ("Turn on your flashlight", goes away once it is on).
- The notebook's "What I have to do" now shows the current objective in every chapter.

## Lessons
- Layer parts with the attribute `Solid` move to `Facility.Solids` when the map loads. Never reach them as `layer.X.Part` in stage code.
- Never start a hunter where the player must walk: the first version put him at the front door, and walking out meant two hits at once. He now starts inside and can't hit before he moves.
- `visit` can stop up to 8 studs from the spot. "He looks under the bench" needs range 9.5 plus "he stands still".
- Judge the lighting in Play. In Edit the lamps look dark.

## Tested in Play (one player, PC)
Every stage: clues, curtain, reveal, hiding and being pulled out, fuses by hand, lift, shutters, lever, front door on foot, the lot with hits and light, death in `seek`, `dark` and `engine`, the ending, radio scene, title card, notebook, a second visit. No script errors in the last run. The parts were reached partly with the test hook `StoryDev "stage"`.

Not tested: 2+ players, sound by ear, phone, gamepad, a person playing it through, a bought revive in the middle of a part, the slower mode for long.

## Open
- Rewards (badge, CR, cap, walkie) are not built: they need quindejason's side and the Lobby ledger.
- Cutscenes of the plan (C11 to C14) are not built: in-game shots stand in.

# S6: Chapter 3, Chapter 2 extra threat, Roblox-avatar people (21 Dec 2026, Brady's Claude)

Asked by Brady: "Is just having Bonnie and balloon boy enough? Also can you work on chapter 3 now. Also make him a
Roblox character, the boss. Like one of the classic recognizable Roblox avatars. All people in our game like npcs
in story mode and stuff should be Roblox avatars."

Story place 99397693698781 and Lobby saved in Studio (Team Create). **Nothing published.** Originals:
Story `ServerStorage.Backup_s6` and `ServerStorage.Backup_u_ch3`, Lobby `ServerStorage.Backup_BossAvatar`.

## 1. Chapter 2: two threats were too thin solo
Added **Foxy** for every crew size as a third rule (keep your light on him). The plan had him at 3+ players only;
at 1-2 players he is gentler (first comes after a clue, 50-75 s rest, a hit instead of a kill). He rattles his
gate, charges, stops while lit, and goes back. Module `StoryServer.FoxyRunner`, data in `Chapters.ridgeway.foxy`.
(Replaced 22 Dec 2026: no checkpoints any more, dying costs the clues of that night. See `S18-longer-chapters.md`.)
Also added checkpoints: dying puts you back where you were just before the encounter, not at the van.
Mangle stays off (a fourth rule would be too much).

## 2. People are classic Roblox avatars
- Lobby company intro: the boss is now a seated classic avatar (yellow skin, Classic ROBLOX Fedora, pinstripe suit,
  red tie, grumpy classic face) with the same five animations re-posed for avatar joints.
  The old Kessler mesh assets listed in `systems/company_intro/ROLLOUT.md` are out of date.
- Story: avatar rigs for Toby, Uncle Ray, William Afton and Henry (`ReplicatedStorage.Story.Kit.Cast`), shown as 3D
  head-and-shoulders portraits in the notebook, the intro and a MISSING poster in the van.
- The other Lobby NPCs were already Roblox avatars. Clothing art: `systems/story_mode/art/cast/`.

## 3. Chapter 3 "Fazbear's Fright" (district `fairground`, Night 3 map)
| Piece | What it is |
|---|---|
| Hunter | Springtrap (`StoryServer.Ch3Kit`, scaled 0.8). Wakes after 45 s inside, hears you (1.6x), sees 48 studs, chase about 14 studs/s, never leaves the building. |
| Clue 1 | Reel-to-reel in the office: something practising "Sam... it's me." |
| Clue 2 | Scripted: look at the rabbit from 28+ studs and a walkie says "I'm right here, kiddo." If it never fires, the walkie on the milk crate (party room) can be picked up once it is the only clue left and 90 s have passed. |
| Clue 3 | Toby's red cap on a return crate (Sycamore Road address) plus his crayon drawing "the UNDERSTUDY". |
| Sneak-out | The office walkie calls "Sam? Come back, Sam." in Toby's voice and Springtrap goes to it. |
| Hiding | Costume crate, ticket booth, locker, under the tarp (2 slots), behind the arcade cabinets, basement shelf. |
| Vents | Crouching players fit through the vent gates; he does not. |
| Loot | $340 budget, antique ticket booth bell ($150, once), a few pieces in the basement. |
| Unlocks | `sycamore` ("The old house") on the GPS. |

Props: `blender/ch3_props.py` (desk with reel deck and lamp, milk crate walkie, return crate, red cap, costume
crate, two arcade cabinets, ticket booth, bell, tarp), uploaded as one model (asset 94972082356258).
Code touched: `ChapterService` (kit, layer solids, scripted clue, first-sight line, sneak call, vent groups),
`LocationLoader` (ground in slabs, so the basement stairwell stays open), `HideSpots` (custom hide labels),
`ClueArt` (reel and cap pictures), `NotebookUI`, `Config`.

## Tested (solo, Studio)
- Chapter 3 loads from the van GPS, loot places, no script errors.
- Springtrap wakes, patrols, chases, swipes. Walkie clue fires. All three clues lead to the sneak-out and walkie call.
- All six hide spots: get in, get out. Vent collision groups switch with crouching.
- Chapter 2 Foxy: charge, hit, return; flashlight stop now works (stunned, then walks back). Checkpoint respawn.

## Not tested
- **Anything visual in Studio**: the Studio window was minimized, so screenshots failed and client animation
  (RenderStepped) did not run. Props, poses, the boss, portraits and Springtrap's walk need a human look.
- The full boss cutscene from start to end.
- 2+ players, phone, gamepad, sound by ear, death by Springtrap on a full run, leaving by van to finish Chapter 3.
- Chapter 3 now has an arrival and an ending cutscene (22 Dec 2026, saved v144; `S13-cutscene-quality.md`). Chapter 2 has an arrival (C2R); its ending still uses the plain drive-off.

## Needs Brady
1. Open Studio with the window showing and walk Chapter 3 once (the test save already has the fairground unlocked).
2. Watch the boss intro once; say if you want a different classic look (for example Bacon Hair).

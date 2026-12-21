# S3: walkie intro, map unlock effect, save picker (21 Dec 2026)

Stark's Claude. Story place 99397693698781, saved as v42. Not published. Lobby and Nights 1-4 not changed.
Backup of the scripts from before S3: `ServerStorage.Backup_s3_Scripts`. The art itself was done in S2b (`S2b-touchups.md`, module `Story.ArtImages`).

## 1. Walkie intro (plays at a NEW save, Stark's change of 20 Dec)
Plays once per save, before C1. A save counts as new when it has no `introDone` flag, no trips, no clues, Chapter 1 not done and under 60 s of play time.

Scripts: `ServerStorage.StoryServer.IntroService` (when it plays, map load, flags, analytics), `Story.Client.IntroPlayer` (everything you see and hear), model `Story.Kit.IntroFreddy` (the Night 1 Freddy, near-black, no scripts). `StoryMain` calls it before C1.

| Seconds | What happens |
|---|---|
| 0-1.7 | Black, walkie hiss. TOBY: "Sam? It's really dark in here. Over." |
| 1.7 | Fades in at the pizzeria's lot in the rain, first person, facing the van. SAM: "Toby? TOBY!" You can walk (speed 6). Prompt: [W] RUN, or a pulsing arrow above the move stick on phone |
| 3.0 | TOBY: "The bear is singing to me... over." Music box line of our own (9 notes), front lights stutter |
| 4.9 | A deep voice, no name: "It's me." |
| 5.7 | Every light in the lot goes out except the van's |
| 6.3 | Bang behind you, heavy steps, heartbeat. Black Freddy shape with glowing eyes comes out of the front doors. Speed goes to 21; one tap of W or the stick keeps you running |
| 10.6 | Anyone who has not made it is run to the van; by 12.4 s everybody is inside |
| van +0 | Inside, facing the back. Doors slam at 0.45 s |
| van +1.5 | BANG, handprint on the left back window, sounds fade out |
| van +3 | TOBY, slow: "Sam... come find me." (no "over": the Understudy copying him) |
| van +6.3 | Black. MISSING, then "Find Toby." Then C1 |

- Real length about 21 s standing still, 17-19 s running (plan: about 18 s), plus 2-5 s of black first while the save and map load.
- The figure stays at least 17 studs behind you; it can never catch you.
- Skip (button or Enter) shows from the second time an account sees the intro, remembered in DataStore `StoryAccount_v1`, key `u<userId>`, field `introSeen`.
- Analytics custom events: `intro_start`, `intro_reached_van`, `intro_title`.
- Sprint, crouch, whistle and buddy buttons hidden during it.
- Voices: subtitles plus walkie blips; no recorded voice yet.
- `Movement` reads a new player attribute `IntroSpeed`, which wins over walk and sprint speed while set.
- `CutscenePlayer.rearDoors` is shared by the drive-off cutscene and the intro.

## 2. Map unlock effect
When you open the map after a new place unlocked, its "?" flips to the building icon with a two-note ping and a small pop. Several unlocks play one after another. Places already open when you joined do not flip again. If you leave before opening the map, that flip is not shown later. Script: `Story.Client.GPSMapUI`.

## 3. Save picker (3 slots)
- The host sees CHOOSE YOUR STORY with 3 cards: chapter, last location, cash, play time.
- CONTINUE loads it. New story on a used slot turns red and asks "Erase this save?"; it needs a second click within 4 s. Then the old save is gone.
- A host with no saves skips the picker and goes straight into the intro on slot 1.
- Other players see "Waiting for the host's save..." on black.
- If a slot can't be read it is retried, never shown as empty by mistake.
- Scripts: `StoryServer.SlotService`, `Story.Client.SlotUI`, `SaveService.peek`, `SaveService.startOver`. Save keys unchanged (`<userId>_<slot>`), so old saves are slot 1.
- This is the in-Story picker for development; the Lobby's MISSING.EXE slot screen comes at launch.

## Tested (solo, Studio)
- New save starts the intro by itself, then C1, then the van; speeds, lighting and camera back to normal after.
- Standing still you still end up in the van; holding W works too.
- Skip with Enter works.
- The three analytics events fire in Studio's log.
- Phone layout with touch buttons on in Studio.
- Map flip: pings and animation measured, picture taken.
- Picker: erase question, starting over (save really empty, intro played), Continue (no intro).
- No script errors (only the two archived images inside the live truck model, as before).

## Fixed on the way
- Camera stayed at the previous cutscene's position when the intro began.
- The black figure was invisible at first; it now has a cold light behind it and its parts are placed by the script each frame.
- Handprint floated on the door; now on the window.
- Van inside too bright for the scare; dimmed.
- Save card showed the wrong building for a save that had not travelled yet.

## Not tested
- 2+ players: joining during the intro, the waiting text, host leaving during the intro or the picker.
- A real phone, gamepad, slots 2 and 3 being loaded.
- "Last location" on a card after a real trip.
- One tap on a real stick after the boost.
- The analytics dashboard (fills only from a published game).
- No new web research for S3.

## Test commands
`ServerStorage.StoryDev:Fire(cmd, player, arg)` on the server in Play: `reset` (empty save, next join plays the intro), `intro` (play it now), `unlock` with a district id (`ridgeway`, `fairground`, `sycamore`), `dump`.

## Pictures (Stark's PC, `story_mode/s3/shots`)
s3-intro-00s, 04s, 04s-phone-before, 08s-phone, 08s-look-back, 12s-before-dimming, 16s-handprint, 20s-title, s3-map-unlocked, s3-save-picker.

## Next
2-player test, Chapter 2 Ridgeway, recorded voices for Toby and Sam.

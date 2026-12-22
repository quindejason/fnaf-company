# S11: handoff to the cutscene thread (21 Dec 2026, 23:25 ET, Brady's Claude)

Brady asked (23:22 ET) for every cutscene, the boss intro and the Story intro first, to look studio quality, with the
Story intro scary. The thread "Make the cutscenes studio quality" owns **all** cutscene scripts from now on. The
pre-publish thread no longer edits them.

**Owned by the cutscene thread:** Lobby `CompanyIntro`; Story `Client.CutscenePlayer`, `IntroPlayer`, `Shots`,
`Config.Cutscenes` and the `cutIn` / `cutOut` / `cutWin` / `cutFirst` fields. The pre-publish thread keeps everything else.

## Sharing Studio
One Roblox account can have a place open only once, so both threads use the same Story window. Playtest only when
Studio is in Edit, never stop a playtest you did not start, and re-read a script right before writing it.

## How a Story cutscene works
- Camera keys are Parts named 1, 2, 3... in `ReplicatedStorage.Story.Shots.<name>`. Attributes: `T` (seconds from the
  previous key), `Sub` (subtitle from this key), `FOV`, `Cut` (jump instead of move), `OTS` (over the player's shoulder),
  `Hold` (last key). On the folder: `Title` (title card) and `Warm` (seconds of black so the lighting can load; use 3.5).
- Acting and effects: `stages.<name>()` in `CutscenePlayer`, returns `step(dt, t)` and a cleanup.
- Register the name in `Config.Cutscenes`, then point the location at it: `cutFirst` (first visit), `cutWin` (chapter
  finished), `cutOut` (every other exit). `CutscenePlayer.finish` keeps the screen black after `C4`, `C3b` and `C3`: a new
  ending cutscene must be added to that `follow` list or the player sees a frame of the old camera.
- Flicker must respect the `ReduceFlash` player attribute.

## Boss intro: what I found, nothing fixed yet
- Emoji in the skip button, item labels, "!" alert, objective chip and replay button. Pixel icons are ready in the Lobby's
  `FazOS.Icons` (skip, moon, coin, clapper, sweat, key, bulb, bolt, alert). u145 also lists these labels: check CLAIMS.
- Its boxes are rounded and gold, not FazOS.
- At 5.7 to 6.8 s the boss's phone arm covers his face.
- The desk item called LIGHT is a chunky lantern.
- Punchlines need about half a second of silence before them and a quick reaction shot after.

## Chapter 3 has no arrival or ending cutscene (not built, shots scouted only)
Night 3 map, map coordinates. The front doors are at x -32.6, z 187 (left door stands open). The entrance hall runs from
z 186 to 145, x -37.2 to -28, ceiling y 14. The van is at (40, 5.85, 295).

| Shot | Camera | Looks at | What it gives |
|---|---|---|---|
| Wide | (-8, 6, 240) | (-32, 12, 188) | Lit "FAZBEAR'S FRIGHT" sign, wrecked car, ticket booth, crossed-out GRAND OPENING |
| Doors | (-32.6, 5, 206) | (-32.6, 5, 170) | Straight through the open door into the dark hall, sign bulbs above. The best frame |
| Hall | (-32, 4, 183) | (-28, 5, 150) | Long checkered hall with a low vent at the far end |

- Arrival idea: headlights cross the sign, push in on the open door, a shape stands at the end of the hall, the light
  drops out, and it is gone. Never explain it.
- Ending idea: the van leaves, the rabbit stands still in the doorway, and Toby's voice comes from the dark **behind** it.
  The rabbit's head turns towards the voice. That repeats the chapter's twist: the voice is not the rabbit.
- Springtrap's model is only on the server (`ServerStorage.StoryServer.Ch3Kit.Springtrap`) and players start 110 studs
  away with streaming on, so a client cutscene needs its own copy in `ReplicatedStorage.Story.Kit`.
- Posing him: for each part in `ORDER` (see `StoryAnimatronics`), `part.CFrame = motor.Part0.CFrame * motor.C0 * T *
  motor.C1:Inverse()`. He faces -Z. `T` for the upper arms is about 70 degrees on Z, or he stands in a T-pose.
- To test it: set workspace attributes `DevStorySlot` = 3 and `DevOpenChapters` = 3 in Edit, play, press M, pick the
  fairground. Clear every `Dev*` attribute before saving.

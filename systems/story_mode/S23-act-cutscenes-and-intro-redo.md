# S23: Chapter 6 and 7 cutscenes, then the intro redo (cutscene thread)

Brady's Claude. Story place 99397693698781, Team Create. Not published.

## 1. Chapter 6 and 7 cutscenes (built 22 Dec, in the place)

Scenes C5, C6, C6b, C7, C8, C11, C11b, C12, C12b, C13, C14 and the parked-van walkie call (C9).

| Piece | Where |
|---|---|
| All the scene scripts | `Story.Client.ActCine` (new), registered by `CutscenePlayer` |
| Camera keys and grades | `Story.Shots.C5` to `C14`, `Config.Cutscenes`, and `again.cutFirst / cutWin / cutIn` on the stages |
| What plays them | `Stages.wrecked` (C6, C6b, C7), `Stages.finale` (C12, C12b, C13 as `cutWin`), `ChapterService.hubArrive` (C14, then C9), the `act` handler in `StoryClient` |
| Backup of what was there | `ServerStorage.Backup_s24_Cutscenes` |

**Lighting:** the place moved to Realistic lighting. Outdoor night films need far more exposure and ambient than under Soft
(`MOON`, `MOONLIT`, `ROAD`, `DEAD` tables in `ActCine` and `CutscenePlayer`), and the map's own `HorrorCC` grade is held off
during a film.

**Watched in Play (PC size):** C5, C6, C6b, C7, C8, C11, C11b, C12, C13, C14.
**Fixed after watching, not yet watched again:** C12 (was overexposed), C13 (Toby's close-up too bright, a post crossing the
mirror shot), C14 (error when the county map opened, so the map never showed; the walkie close-up in shot 5 and 6 starts
dark and flat, check it), C7 after the run's own black frame is cleared (`FX.settle`).
**Not watched:** C9. **Not checked:** any of these on a phone.

## 2. Intro redo (Brady's playtest, 22 Dec; in progress)

Brady's words, in short: too much dialogue and boring; no invisible barrier; the chase is good.

1. Start in or just outside the van as Toby's walkie comes to life.
2. Talk to him while walking up to the pizzeria entrance. Nothing stops you on the way.
3. At the entrance the lights cut out, a pair of glowing eyes in the dark doorway, one heavy metal footstep.
4. You turn and run, fast heavy metal footsteps right behind.
5. You only look back once the van door has shut. Nobody at the door window.
6. A realistic dent that grows with each bang. No handprint, no long hand close-up, no dialogue there.
7. Mouse locked to the centre in cutscenes and the chase.
8. Dialogue only for plot lines; no narrating what we can already see.
9. The chaser is the Understudy: pure black silhouette, glowing eyes.
10. The walkie on screen is the new bear walkie (`Story.Kit.BearWalkie`, made by the walkie run).

And for every other cutscene: **studio quality means tighter, not longer.** The lights-on scene should be about 8 seconds
with no narration text at the bottom.

## 3. Testing

Set `DevStorySlot` (and `DevOpenChapters` = 7 for Act 1) as workspace attributes in Edit, press Play; clear them before
saving. Intro: `DevStorySlot` = 2 and `DevStoryNew` = a new number. Server: `ServerStorage.StoryDev:Fire("intro", player)`.
Only one thread runs Play at a time; say when you start and stop.

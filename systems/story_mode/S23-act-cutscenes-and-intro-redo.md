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
mirror shot), C14 (error when the county map opened; the walkie close-up cameras were inside a van part, now moved), C7
after the run's own black frame is cleared (`FX.settle`).
**Not watched:** C9. **Not checked:** any of these on a phone.

## 2. Intro redo (Brady's playtest, 22 Dec)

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

### What was built (`Story.Client.IntroPlayer`, `IntroProps`, `StoryServer.IntroService`)

Backup of the old version: `ServerStorage.Backup_s27_IntroRedo` (also holds the old `Story.Shots`).

Card (who you are) -> outside the van, walkie up -> three radio lines while you walk (W) to the doors -> "It's me",
lamps burst in under a second -> quiet -> two eyes wake one after the other -> one iron step with a brief backlight on
the black shape -> you whip round and run, clanks behind you closing in -> into the van, doors slam -> then you turn:
rain on the windows, nobody -> three blows, the door dented inward and deeper each time, lamp swinging ->
steps going away -> "Sam... come find me." -> MISSING. If the player stands still the game walks them to the doors, and it
finishes the run for them (nobody can die in the intro).

- The dent is `IntroProps.dent(session, centre, color)`, `:hit(n, now)`, `:step(now, jolt)`. No handprint. See "The dent".
- Mouse lock is `FazHud.mouseLock(name, on)`; the skip button is no longer `Modal` (that freed the mouse). PC skips with
  Enter, gamepad with Y, phones tap the button.
- The walkie's fake hand is gone.
- The walkie is the toy bear: the intro holds it with `Story.BearWalkie.held` (`lift = 0.1` while cinema bars are on);
  `ActCine` C14 and the parked-van call light the one standing on the tape deck (`StoryGadgets.toby(seconds)`) and
  build none of their own.
- After the first playthrough: the van's own lamps go out for the door scene, the figure is matte, and the chase camera
  looks down the clear way first and up the ramp as you close on the van.

### The dent (third version; the first two read as a patch of wedges)

Three meshes, one per blow, in `Story.Kit.IntroDent` (`Stage1` to `Stage3`; assets 111191687162553, 123330084355072,
122189171055460, owned by the group). Each is the whole left rear door below its window with the dent pressed into it, so
there is no patch edge. When the doors slam, `IntroPlayer` cuts the door so that this panel **is** the lower door (flat
until the first blow); both doors are set to SmoothPlastic so they match. A blow swaps the mesh and punches its depth in
from where the last one left it. They were generated in Studio with `EditableMesh` (bowl, inner knuckle, shallow gutter,
straight creases, uneven outline) and published with `CreatePlatformContentAsync`.

**Gotcha:** meshes published that way are not recentred. Their origin is the point of impact, so each part is placed AT
that point (not at the panel's middle), and `Size.X` scales about it. Picture: `progress/story_mode_intro/`.

Fixed with it: `DENT_AT.X` is now the door's real inner face (28.58); the window seals and bar added at the slam had been
floating 0.17 studs off the door.

### The other cutscenes, shortened

| Film | Was | Now | Lines kept |
|---|---|---|---|
| C1 road | 10 s | 7.5 s | "Hurricane, Utah. 11:52 PM." |
| C2 first arrival | 10.5 s | 8 s | "Stay close. The van is the only way home." |
| C2F Fright arrival | 21 s | 13.4 s | "The label said Fazbear's Fright. This is it." |
| C2R Ridgeway arrival | 30 s | 15 s | the place, and Toby's drawing |
| C3 lights coming on | 64 s | 8 s | none |
| C3F rabbit ending | 22 s | 14 s | the voice calling Sam, "The rabbit never said a word." |
| C14 drive home | 25 s | 19 s | Toby's "Over." line and what it means |

Where a stage script times its own events in seconds, `CutscenePlayer.retimed(newCuts, oldCuts)` maps the new clock back
onto the old one, so only the two cut lists need changing if a film is retimed again.

## 3. Research: short horror intros (22 Dec)

What it changed in the build:

- Give control early and keep it: tension builds while the player walks, not while they watch.
- Silence before the hit. The second of nothing after the lamps go is what makes the eyes work.
- Show little. Eyes and one sound are stronger than a model in full view; in a chase you hear what you cannot see.
- In a chase the footsteps must stay audible over music and heartbeat, and get closer.
- An impact is layered: low thud, metal ring, creak, debris, camera shake, a swinging light. One sound reads as cheap.
- Short bursts after a slow build; do not hold any beat once the player has understood it.

Sources: meta.com/blog "Sinking the hook into horror games", gamedeveloper.com "The balancing act of tension in horror
game design" and the Outlast 2 chase article, gamedev.net on pacing, "The Art of Fear" (sound design, on Medium).

## 4. Testing

Set `DevStorySlot` (and `DevOpenChapters` = 7 for Act 1) as workspace attributes in Edit, press Play; clear them before
saving. Intro: `DevStorySlot` = 2 and `DevStoryNew` = a new number. Server: `ServerStorage.StoryDev:Fire("intro", player)`.
Only one thread runs Play at a time; say when you start and stop.

**Saved:** Story v202, 22 Dec 14:40 ET (Team Create), not published.

**Watched in Play (PC size, one player):** the whole intro, with a last run for the dent.
**Not checked:** sound (nobody has heard it), a phone, gamepad, 2+ players. Not watched since they were shortened or
changed: C1, C2, C2F, C2R, C3, C3F, C14 and the C9 call. C7, C12, C13 and C14 also still carry the unwatched fixes from
section 1.

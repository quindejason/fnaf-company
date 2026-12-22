# S13: studio-quality cutscenes (Brady's Claude, cutscene thread)

**Status: IN PROGRESS** (last updated 22 Dec 2026, about 00:15 ET). Saved place: not yet saved by this thread. Not published.

## What Brady asked for
1. Make every cutscene (boss intro, Story intro, the rest) studio quality, "as if it was made with a million dollar
   budget". Super engaging, and the Story intro scary.
2. Do **not** change the plot or how a cutscene works. Quality only.
3. "Studio quality" means big game studio (AAA), not indie: "we wanna look like a real studio".

## Where the code is (Story place 99397693698781, edited live in Studio)
| Script | What it is |
|---|---|
| `Story.Client.IntroPlayer` | The walkie intro. Same beats, lines and server calls as before; new look |
| `Story.Client.CutscenePlayer` | All shot cutscenes (C1, C4, C2, C3b, C3, C2R): new camera spline, per-shot grade, rain, effects, title card |
| `Story.Client.CineKit` (new) | Shared tools: grade, fog, lightning, rain, mist, sparks, dust, light shafts, handheld, impact shake, vignette. A session puts everything back on destroy |
| `Story.Client.IntroMonster` (new) | The blacked-out Freddy's acting |
| `Story.Client.IntroProps` (new) | Walkie-talkie, hand dent, van door details, hanging lamp |

- Originals: `ServerStorage.Backup_s13_Cutscenes`. `ServerStorage.CutsceneStaging` is this thread's temporary copy
  folder (older than the live scripts): delete it once the pass is verified.
- `Story.Config` was not edited (the pre-publish thread changed it in v116).

## Verified so far (one player, PC viewport in Studio)
- Intro ran start to finish twice with no script errors (the first polish round). C1 ran after it.
- Watched on video: moonlit lot, monster waking and charging through the doorway, run to the van, face at the window,
  hand pushing through the door, MISSING card.

## Changed after that and NOT yet watched
Lamp post moved out of the sign; puddles turned into wet sheen; rain streaks upright; ground mist; lens vignette;
bigger captions and title card with rules and a low hit; walkie and hand detail, smaller on screen; the window face is
now the real Freddy head in a ViewportFrame with a head tilt; night sky and running rain on the van glass; blue
moonlight through the windows; flatter dent in the door with a raking lamp; MISSING printed on a paper poster; C1
windshield rain with two working wipers. All compile (checked with loadstring).

## Still to do
1. Play the intro again, fix what looks weak, then test skip (Enter and the SKIP button), death/respawn, camera
   restore and a phone-sized screen.
2. Watch C4, C2, C3b, C3 and C2R and polish them.
3. Boss intro (Lobby `ReplicatedStorage.CompanyIntro`): wait until Brady says the Lobby is closed on their other
   device. Read the live script first (Stark's Claude changes labels there, u145). Known problems are listed in
   `S11-cutscene-handoff.md`. Backup as `Backup_u150_Cutscenes`.
4. Delete `CutsceneStaging`, clear `Dev*` workspace attributes, save (never publish), release the claim.

## How to test
Set workspace attributes `DevStorySlot` = 2 and `DevStoryNew` = a new number in Edit, press Play: the intro starts by
itself and C1 follows. **This erases Studio's save slot 2.** Clear both attributes before saving.
The sounds were chosen but nobody has listened to them: Claude cannot hear audio.

## Lessons from this pass
- Never run a long-yielding `execute_luau` in the Client during a cutscene: Studio Assistant resets the camera to Custom.
- `ParticleOrientation.VelocityParallel` lays `Squash` sideways: rain made that way reads as horizontal dashes.
  Use `FacingCameraWorldUp` for rain.
- Dark Glass puddle parts read as holes in the ground at night.
- Cutscene code that another playtest may be using: write it to a staging folder first, then swap.

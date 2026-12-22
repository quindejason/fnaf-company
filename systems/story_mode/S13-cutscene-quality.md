# S13: studio-quality cutscenes (Brady's Claude, cutscene thread)

**Status: rebuilt, Chapter 3 scenes added; a few checks left** (22 Dec 2026, 04:52 ET). Boss intro saved in Lobby v580. Story changes are saved in
Story v144. Nothing published.

## What Brady asked for
1. Make every cutscene (boss intro, Story intro, the rest) studio quality, "as if it was made with a million dollar
   budget". Super engaging, and the Story intro scary.
2. Do **not** change the plot or how a cutscene works. Quality only.
3. "Studio quality" means big game studio (AAA), not indie: "we wanna look like a real studio".

## Boss intro (Lobby 105872289367070, saved v580)
`ReplicatedStorage.CompanyIntro`: `Client` (beats, lines and server calls behave as before), new `Cinema` (the look).
`Server` and `AnimData` untouched. Original: `ServerStorage.Backup_u150_Cutscenes`.
**The intro is still switched off** (`Enabled` = false, as before): players do not see it until it is turned on.

- Letterbox with the line and speaker in FazOS fonts; pixel icons replace emoji, rounded boxes and gold strokes.
- Shots retimed, each with its own grade and depth of field; a new reaction shot on the new hire (18.35 s).
- Side key light and cold rim on Kessler, dust, mug steam, rain on the window.
- Window ending: a dark Freddy (the game's `PrankFreddy` head and shoulders) stands behind the van and looks in.
- Fixes: he lowers the phone while pointing at the map (his arm hid his face), the hat no longer sinks into his head,
  and the camera could be left `Fixed` after the scene on a first join.

Seen in Studio, one player, PC and iPhone 14 landscape: two full runs, skip by button and Backspace, replay, death
during a replay. No script errors.

## Story cutscenes (Story 99397693698781)
| Script | What it is |
|---|---|
| `Story.Client.IntroPlayer` | The walkie intro. Same beats, lines and server calls; new look |
| `Story.Client.CutscenePlayer` | All shot cutscenes (C1, C4, C2, C3b, C3, C2R): camera spline, per-shot grade and moonlight, rain, effects, title card |
| `Story.Client.CineKit` (new) | Grade, fog, lightning, rain, mist, sparks, dust, light shafts, handheld, shake, vignette, `hold` (lighting that survives server writes) |
| `Story.Client.IntroMonster` (new) | The blacked-out Freddy's acting |
| `Story.Client.IntroProps` (new) | Walkie-talkie, hand dent, van door details, hanging lamp |

- Originals: `ServerStorage.Backup_s13_Cutscenes`. The temporary `CutsceneStaging` folder is removed.
  `Story.Config` was not edited.
- One added beat, plot unchanged: in the van, before the first hit on the door, the bear's face rises at the rear
  window (the doors get a real window hole on that client only, put back afterwards). Remove `windowFace` in
  `IntroPlayer` if Brady does not want it.
- Latest fixes (22 Dec, 04:20-04:33 ET):
  - C3 "...Wait." parking lot shot was almost black: moonlight fill lights on the front, dimmed when the power returns.
  - C3 wrote Lighting on top of `fx:hold` and could leave the night lighting wrong after the scene; it no longer writes it.
  - Notched phones: the black now reaches the screen edges, the SKIP button stays inside the corner, and the thumbstick
    and the Sprint, Crouch, Whistle and Pick Up Buddy buttons are hidden during a cutscene and restored after.

Seen on screen, one player, no errors from cutscene code: the intro (PC), C1, C4, C2, C3b, C3, C2R. C2 also on
iPhone 14 landscape, with the SKIP button showing. Death during C2 and an early end of C3 restored camera, lighting
and controls.

## Not checked
- **Sound.** Claude cannot hear; nobody has listened to the chosen sounds in these scenes.
- A real phone, a gamepad, portrait, low graphics settings, two or more players.
- Story: a real skip vote through the server (the button shows and the client clean-up works), and these last tweaks:
  C4 after it was brightened, the intro's window face (15% bigger) and door distance, and the intro on a phone.
- When last tried (04:31 ET) Story Play failed on the client: `NotebookUI` line 19 wanted
  `Story.Chapters.saferoom`, which was not there yet (most likely the Chapter 5 work in progress in another run).

## Chapter 3 arrival and ending (22 Dec 2026, 04:52 ET, saved in Story v144)
New scenes, built from `plan/03-story/05-cutscenes.md` and the Chapter 3 sneak-out in `01-chapters.md`.
Chapter 3 is not open to players yet (`OPEN_CHAPTERS` = 2), so nobody sees them until it is.

| Id | When | What happens | Length |
|---|---|---|---|
| `C2F` | first visit (`cutFirst`) | headlights climb to the sign, a poster, eyes blink in a boarded window, then from behind the player's shoulder | 24.7 s with title card |
| `C3F` | chapter won (`cutWin`) | the van leaves; the rabbit stands in the door; Toby's voice calls from inside; it turns and walks back in; the sign dies | 22 s |

- Leaving without finishing uses `C3b` (`cutOut`).
- Parts: `Story.Shots.C2F` / `C3F` (camera keys and lines), `stages.C2F` / `C3F` in `CutscenePlayer`,
  `Story.CineRigs.Springtrap` (client copy of `ServerStorage.StoryServer.Ch3Kit.Springtrap`: update both if the
  model changes), two lines in `Config.Cutscenes` and one in `Config.Locations.fairground`.
- C2F hides the caution tape and string lights for two shots on that client only, and puts them back.
- A key's `Sub` shows while the camera travels **from that key to the next**. A key just before a `Cut` key shows
  its line for one frame, so put the line on the key that starts the shot you want it on.
- Watched in Studio, one player, PC and iPhone 14 landscape, played through `CutsceneService.play`. After C2F the
  camera, lighting, tape and walk speed were back; after C3F the sign lights were back. No script errors.
- Not checked: sound (the walkie voice is a subtitle and a buzz), a real chapter win or first drive there through
  `TravelService`, a skip vote, 2+ players, a real phone, gamepad.
- To play one: load `fairground` with `LocationLoader`, move the character to `Config.Locations.fairground.arrival[1]`,
  wait, then `CutsceneService.play("C2F", players)`.

## How to test
- **Boss intro:** workspace attribute `DevIntro` = true in Edit, press Play. `IntroHold` = seconds freezes it at that
  moment (set it in Edit before Play, change it on the Server while playing). Clear both afterwards.
- **Phone size from code:** `StudioDeviceSimulatorService:SetDeviceAsync("iphone_14")` in Edit, then
  `StopSimulationAsync()`.
- **Story intro:** `DevStorySlot` = 2 and `DevStoryNew` = a new number in Edit, press Play; C1 follows (about 2.5
  minutes). **This overwrites story save slot 2 of the Studio account, in the real datastore.** Clear both afterwards.
- **One Story shot cutscene:** `DevStorySlot` = 2 only, press Play, then on the server load the location with
  `LocationLoader.load("oldtown")` and `applyLighting()`, move the character next to the van (38, 11, 295), wait, then
  `CutsceneService.play("C2", players)`. **The character must be at the location**, or it does not stream in and every
  shot is black.
- **Client only** (works even if `StoryClient` fails): in the Client, `require` `CutscenePlayer`, call `init()`,
  `play({id=99, name="C2", canSkip=true})`, later `finish({id=99, name="C2", skipped=true})`.
- A cutscene started from the command bar is never skippable: that `require` is a separate copy with no save data.
- Do not run C3b or C3 twice in one session: the drive-off leaves the van far away until the town unloads (the
  original behaves the same), and the next shot frames itself on the van.
- Never run a long-yielding `execute_luau` in the Client during a cutscene: Studio Assistant resets the camera.

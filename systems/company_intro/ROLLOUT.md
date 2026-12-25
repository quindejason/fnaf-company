# Company intro ("The Boss's Office"): rollout

> **25 Dec 2026, 04:29 ET (Brady's Claude, u257) | newest: this scene is LIVE in the 22 Dec lobby, Lobby v683, `Enabled`=true, `ABPercent`=100.** Taken unchanged from Lobby v675 (u218/u234). Backup of what it replaced: `ServerStorage.Backup_u257_OpeningCutscene`. Differences from v675: no replay button for returning players (nothing new on the old lobby's screen); the lobby's keys and controller buttons do nothing while the scene plays (before, P put the player in an elevator behind the scene, controller Y skipped AND pressed PLAY, controller B skipped and opened the emote list). **Take that key block (`CompanyIntroKeys` in `Client`) along when Story comes back; v675 still has the fault.** One line outside the folder: `LobbyComputer` holds its notices until the scene is over. To switch the scene off: folder attribute `Enabled`=false, publish the Lobby.
>
> **Tested in Studio:** new player on PC (whole scene; skip by Enter and controller Y), iPhone 14 size both ways up (Skip by tap), returning player (no scene, no button), van and hat missing (still ends in the lobby). Afterwards camera, controls, menus, music, lighting, guide arrows and PLAY work. Not tested: a real phone, two or more players, a real first join in the live game.

> **22 Dec 2026, 21:21 ET (Brady's Claude, u218) | newest, replaces the versions below. Lobby v608, saved, NOT published, `Enabled`=false.** Backup `ServerStorage.Backup_u218_OpeningCutscene`. Pictures: `shots/u218_a.png`, `shots/u218_b.png`.
>
> **Scripts (the live ones are in Studio; `src/` is older except `AnimData.lua`):** `Client` (lines, shots, beats, sound), `Actor` (solves Kessler's arms and fingers from hand targets), `Lot` (van, headlights, rain, lot, night light), `Cinema` (captions, bars, grades), `AnimData` (made by `blender/run.py` from `blender/performance.py`), `Van` (trimmed copy of the lobby's real truck).
>
> **Beats (36.3 s, was about 21):** lot at night with our truck and the one lit window; 2.4 Kessler on the phone "Nobody made it back?"; 5.6 "You're hired.", slams the phone; 9.2 map "Freddy's gets torn down Friday."; 12.65 thumb at the van "Fill the van with anything worth money."; 15.9 van keys, flashlight, taser dealt one by one; 20.65 "The taser's for emergencies." "Not that we have any."; 24.75 DAYS WITHOUT INCIDENT 0; 26.1 poster falls; 27.25 "Bring back the van." "And you, I guess."; 32.15 relay clunk, the headlights catch, flicker (2 flashes) and stay on; they hit Kessler's face; the empty van stares in; title.
>
> **Rules for edits:** one idea per line, on screen at least 1 s + 0.3 s a word; no line changes on a cut; the thing named is in the picture; no speed-up while he talks; outdoor shots need the raised ambient in `Lot.night(true)` or low graphics shows black.
>
> **Test:** workspace `DevIntro`=true, then Play. Studio only: `IntroHold`=seconds freezes a moment, `IntroCam`="x,y,z,lookX,lookY,lookZ,fov" looks from anywhere. Set all three to nil before saving.
>
> **Checked:** whole scene recorded in real time and stepped through (60 fps on this PC), phone hold from the front and both sides, low and high graphics, iPhone 14 simulator sideways and upright, skip, lobby light, camera and controls given back, all sounds start on time (they were 0.1 to 0.25 s late; now one of each waits loaded). **Not checked:** the mix by ear, real phones, gamepad, 2+ players, a live server.

> **22 Dec 2026 | ChatGPT (Codex) | Lobby u217** Saved to Studio, unpublished. Enabled remains false. Backup_u217_CompanyIntro_ChatGPT in ServerStorage contains Client and Cinema. See art/company_intro_u217/README.md for exact edits against that backup. Earlier descriptions and src snapshots predate this revision.
>
> NIGHT SHIFT slate, 1.45 s minimum with existing loading guard. Kessler asks who made it back, turns and hires you when he hears nobody did. Shorter copy, larger desktop captions, lower hum and wind. Removed the visitor clone, eyes, rim light and scare sound. Framed the van lower through the blinds and timed one light click to the van line. Scene ends at 25.25 s plus slate and title. No server, rollout, avatar animation data or gameplay edits.
>
> Native video review with audio in solo Play. Original desktop clip showed the cameo at 26.5–27 s. Revised desktop clip showed the hiring pause at 4.1–5.6, van at 25.1, lamp by 25.75 and Lobby by 28.25. iPhone 13 simulator clip showed the line at 5.45, van at 26, title at 27 and Lobby by 29. Times relative to capture. Skip, replay, physical devices and multiplayer untested this pass. DevIntro was true on arrival and cleared after testing per instructions below. Restored default simulator.

> **21 Dec 2026:** the boss is now a classic Roblox avatar built directly in the Lobby `CompanyIntro.Set` (scripts and poses updated in `src/` and `blender/anim.py`). The Kessler mesh asset ids below are out of date; re-export the set from the Lobby before any rollout to another place.

> **22 Dec 2026, 09:35 ET (Brady's Claude, u150):** same beats and lines, new look (`CompanyIntro.Cinema`): letterbox, FazOS lettering and pixel icons, per-shot grade, lights, rain, a reaction shot at 18.35 s, a Freddy behind the van at the end. Saved Lobby v580, not published, still `Enabled`=false. Details: `../story_mode/S13-cutscene-quality.md`.

> **21 Dec 2026, 17:52 ET (Brady's Claude):** the scene was rewritten to about 26 s on Brady's ask (not rushed, not dragging, funny, makes you want to play). Beats: Kessler on the phone with his back turned, spins round ("You're late"), jabs the four map pins, leans in on "Every. Last. Scrap.", the van keys, flashlight and taser come out with labels, a DAYS WITHOUT INCIDENT: 0 cut, the old poster drops and the new hire jumps, a deadpan "come back, I need that van", then the van headlamp wakes and two eyes look in before the FNAF COMPANY card. Lines and timing are tables at the top of `Client` (`LINES`, `SHOTS`, `WARP` = scene time to AnimData time). In Studio only, the workspace attribute `IntroHold` (set on the client) freezes the scene at that second for screenshots. The ScreenGui is now named `CompanyIntro` (the new lobby's story pop-up waits on that name). Lobby music is silenced during the scene and restored; the old version left it muted afterwards. Backup of the earlier version: `ServerStorage.Backup_u140_BossCutscene`.

A first-join cutscene in the Lobby. Kessler sends the new hire to the old pizzerias; text only; skip button from 2 s; tap advances a finished line; a small replay button appears afterwards.

## Where it is
One folder: `ReplicatedStorage.CompanyIntro` in the Lobby place (saved in Studio, **not published**).
`Server` (RunContext Server), `Client` (RunContext Client), `AnimData`, `Signal` (the only remote), `Set` (the office and Kessler).
No existing script was changed. Delete the folder to remove the feature.

## Test in Studio
1. `workspace:SetAttribute("DevIntro", true)` (command bar), then Play.
2. Output shows `[Telemetry] event cutscene_started`, then `cutscene_skipped` or `cutscene_completed`.
3. Set `DevIntro` back to nil.

## To turn it on (Jason)
1. On the `CompanyIntro` folder set attribute `Enabled` = true (it ships false).
2. Optional A/B test: `ABPercent` = 50 shows it to half of new players; the rest are logged as `control`.
3. Publish the Lobby.
Turn it off again with `Enabled` = false and a publish.

## What gets logged (Creator Dashboard > Analytics > Custom events; field 1 = intro or control)
- `intro_cohort`: every first-time player.
- `cutscene_started`, `cutscene_skipped` (value = seconds), `cutscene_completed` (value = seconds).
- `cutscene_joined_run` (value = seconds since joining; field 2 = in_window or late, window = `RunWindowMinutes`, default 10).
- `cutscene_left_no_run` (value = seconds; field 2 = during_scene or after): the bounce number.
- `cutscene_replayed`, `cutscene_unsupported`.
Compare joined_run / intro_cohort between `intro` and `control`.

## Who sees it
First-ever Lobby visit (the `FirstVisit` attribute from `LobbyGuideFlag`) and no record in DataStore `CompanyIntro_v1`. A player who leaves mid-scene sees it again.

## Assets
Uploaded to the game's group: model 117911897951088 (office + Kessler), model 82920900968638 (script package, only used to copy the scripts in).

## Untested
Sound mix (not heard), real phone and gamepad, 2+ players, a live server (DataStore flag, analytics, teleport detection for `cutscene_joined_run`), low-end graphics.

## Differences from the plan (`README.md` s3)
Lines shortened for reading time; the objective chip after the scene is symbols only; the player can tap ahead.

## Rebuild
`blender/build_set.py` (models), `blender/anim.py` (Kessler's poses to `src/AnimData.lua`), `export/pack.sh` (scripts).

## 22 Dec 2026 follow-up | ChatGPT (Codex) | Supersedes u217 timing

Saved to Roblox, not published. Backup_u220_Kessler_ChatGPT in ServerStorage. See art/company_intro_u217/shorter-cut.md. Removed the second scrap briefing shot, accelerated selected beats, trimmed title hold. Authored clock still uses the earlier times and skips 7.7 to 10.6. About 20.8 s action plus loading slate and title. Adjusted forearm rotation while the phone is raised. Sampled head-space receiver bounds at 30 Hz over 14 s of authored poses, minimum separating gap about 0.12 studs. Desktop video with audio showed clear phone at 4.13–5.13 s, kit by 8.18, title at 21.67 and Lobby by 23.33. First angle dark in this run. Final timing tested on desktop only. Enabled remains false, DevIntro cleared.

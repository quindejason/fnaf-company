# Story mode: visuals, cutscenes, dialogue (21 Dec 2026). Start here if you have no context.

Story place 99397693698781. Never publish. Work is in Studio (Edit, Team Create), not published. Backup of everything changed: ServerStorage.Backup_s7_Visuals. A sibling Claude thread does AI/system/code fixes (Freddy tuning, sell terminal, van lever, clue glow, Ch2 van, loot) in the same place: re-read a script before editing it.

## Done
- Walkie intro rewritten (Story.Client.IntroPlayer, IntroService): slow lines, blacked-out Freddy walking on the normal rig, run into the van (game takes over so you cannot die), door slam, hand dent (Story.Kit.DoorDent, mesh 115133049558485). Playtested by screenshot: black card, door, silhouette, dent all good.
- Ch1 ending C3 (CutscenePlayer, Story.Shots.C3): wide shot, lights flicker about a minute, all on, no silhouette person.
- Ch1 clues: note, drawing and props moved onto surfaces; tape recorder now plays click-through lines, static "signal lost", then Toby's message (Chapters.oldtown, ChapterService, MonologueUI).
- Ch2: new arrival cutscene C2R (Config cutFirst, TravelService), balloons on sign, doors and a red trail (ServerStorage.StoryServer.Ch2Layer.BalloonTrail, bobbed by StarterPlayerScripts.StoryBalloons), Balloon Boy starts hidden in a corner behind gift boxes (Ch2Layer.BBNook, Chapters.ridgeway home), guidance lines for Toy Bonnie. C2R checked by screenshot.
- Save slots restyled as a FAZ-OS window, MISSING.EXE (Story.Client.SlotUI). Checked in play.
- audio-list.md (repo root): ambience and SFX ids for the code side to wire; not listened to.

## Done later on 21 Dec (evening)
- Ch1 ending C3 checked on screen and fixed: it was black for most of its length and the doorways were solid yellow sheets. There is now moonlight on the building during the blackout and a soft doorway glow. The end frame (all lights on) is good.
- Lobby boss intro (ReplicatedStorage.CompanyIntro) rewritten, about 26 s, checked shot by shot and run start to finish with no errors. Details and test hooks: systems/company_intro/ROLLOUT.md. Still Enabled=false.
- Dialogue and prompt sweep of Story: everything ties to the story or teaches a rule, except an OUT OF ORDER sign whose prompt was removed (the sign stays; ChapterService now skips the prompt for an extra with no line).

## Left / untested
- Intro title card of the Story walkie scene, and its post-fix run (van outline removed; not re-run). Ch2 door balloons nudged outward after the check.
- Tape recorder lines, Balloon Boy walking out of the corner, clue directions: not played through.
- Boss intro: sound mix not heard, tap-to-advance and skip not re-tested on the new version, phone not checked.
- 2+ players, phone, gamepad, sound: untested everywhere.
- Ch2 van repair, loot, Freddy tuning, lever and terminal belong to the systems thread's notes.

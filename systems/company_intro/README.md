# First-join company intro: "The Boss's Office" (plan)

> **Read first:** `systems/REWORK_MASTER_PLAN.md` (21 Dec 2026) has the merged decisions for the whole rework. It changes one thing here: the STAFFING role shop is retired on launch day (roles become a pick at the start of each night, master plan s4b), so s6.1's "free first role after the first night" is replaced by: first-ever night as Guard with no pick, and a +250 CR "First paycheck" on the first completed night (master plan C17, question 18).

Status: **plan only, nothing built** (20 Dec 2026, Stark's Claude, asked by Stark). Build it on top of this file; log what you build at the bottom.

## Why it changed (Stark, 20 Dec 2026)
- The Story intro (Sam's walkie scene, the "opening hook" in the rework plan, cutscene C0) **no longer plays on a player's first join.** It now plays **when a player starts a new Story save** (see `systems/story_mode/README.md`).
- Instead, **first-time players of FNAF Company** get a **10-15 s cutscene** that sets up the company backstory: the player's character sits in their boss's office; the boss says the old Fazbear pizzeria locations are about to be demolished, there are valuables inside that he needs, and hands over a company van, a flashlight, and a taser "in case anything goes wrong... not that it should." He is a rude, bullying boss. Text dialogue only; the player's character never speaks. Voice audio can come later.
- **Unlocks:** Story Mode unlocks after the player completes **1 night of Classic**. Harry's Backstage (infinite backrooms) mode will also need an unlock; **what it is, is still to be decided.**
- The Lobby and the Classic tutorial must change to fit (s6, s7).

## s1 Goals (what the scene must do)
1. **Hook in the first 3 seconds** and be over in **15 s at most**. Roblox's onboarding guidance: players decide within minutes, skip text prompts, and learn best from visuals and just-in-time teaching, not front-loaded explanation ([Roblox: Onboarding](https://create.roblox.com/docs/production/game-design/onboarding), [Onboarding techniques](https://create.roblox.com/docs/en-us/production/game-design/onboarding-techniques)). So: 6 short lines, each readable in under 2 s, with the props doing most of the explaining.
2. **Teach the loop without a tutorial:** "go to the old pizzerias, take the valuables (scrap) to the van, hit the quota, things in there move." Every Classic tool is shown once on the desk (van keys, flashlight, taser).
3. **Set the tone:** a funny-awful corporate boss (the joke Lethal Company's "The Company" made famous: you are underpaid, the job is dangerous, management does not care). Players should laugh once and feel uneasy once.
4. **Make it personal:** the player's own R15 avatar sits in the chair in every wide shot (also keeps the DevEx 18+ rule: the player character is the player's R15 avatar all the time).
5. **End pointing at the first action:** "Hit your quota" becomes the first objective in the Lobby, with the arrow to the Night 1 elevator.

## s2 The world (ties Classic to Story)
- **Fazbear Asset Recovery** is the contractor Fazbear Entertainment hires to strip old locations before demolition. The player is its newest night-shift recovery tech. (Fits the Story plan's backstory: Fazbear rebuilt its old restaurants for a "Fazbear Legacy Tour" that closed before it opened; now they are being torn down. Story plan `03-story/00-story-bible.md` s3, Q36.)
- **The boss: Mr. D. Kessler, Regional Recovery Manager.** Late 50s, loosened tie, coffee-stained shirt, reading glasses on a chain, always half on the phone. Bullies by talking over you, never looks you in the eye for long, says "company property" about everything, including you. Never swears (Roblox rules, and it's funnier when he's polite-cruel). Name is a default; easy to change.
- **His office (the set):** small, 24 x 20 studs. Desk with paper stacks and a "WORLD'S OKAYEST BOSS" mug, a desk lamp as the key light, fluorescent tube flickering overhead, rain on a window with the parking lot and the company van below, a wall map of Hurricane with four red pins (the four night locations, labelled 1-4 by the pins' tags), a framed old Freddy Fazbear poster hung crooked, a paper shredder, a whiteboard "DAYS WITHOUT INCIDENT: 0" with the 0 rewritten many times, a cardboard box marked "NEW HIRE KIT". All models in Blender, smooth stylized low-poly, matching the existing maps.

## s3 Beat sheet (target 14 s; hard cap 15 s)
Text appears in a dialogue box at the bottom (FAZ-OS style, boss name tag "KESSLER"). Each line auto-advances; tapping or clicking advances early. The player's character never talks.

| Time | Shot | Dialogue (KESSLER) | Sound |
|---|---|---|---|
| 0.0-1.0 s | Black. Caption types on: "FAZBEAR ASSET RECOVERY. Regional Office. 11:58 PM." | | fluorescent hum, rain, a phone slammed down |
| 1.0-3.5 s | Wide from the door: the player's avatar in a cheap plastic chair; Kessler behind the desk, back turned, phone to ear. He spins round. | "You're the new hire? You're late." | chair creak |
| 3.5-6.0 s | Over the player's shoulder: he jabs the wall map; the four pins light red one by one. | "The old Freddy's places get demolished on Friday." | pin taps, one per pin |
| 6.0-8.5 s | Close on him leaning over the desk. | "Anything in there worth money comes out first. Every scrap. Company property." | |
| 8.5-11.0 s | Top-down on the desk: he slides the NEW HIRE KIT across; van keys, flashlight, taser slide into view in that order (each gets a soft glint and a one-word label: VAN, LIGHT, TASER). | "Company van. Company flashlight. And a taser, in case anything goes wrong..." | box scrape, keys jingle, taser crackle |
| 11.0-12.5 s | Close on him, a beat too long; the lights flicker once. | "...not that it will." | lights buzz and flicker |
| 12.5-14.0 s | Wide again; he's back on the phone, waving the player out without looking. | "Hit your quota. Or don't come back." | phone dial tone |
| 14.0 s | Smash cut to black, title **FNAF COMPANY**, then the Lobby fades in (s6). | | sting |

Total spoken text: about 45 words. Every line is under 12 words.

## s4 Rules
- **Plays once per account,** on first join, before the Lobby's own first-visit guide. Saved flag `seenCompanyIntro` (new key in an existing per-player store if one fits, else DataStore `CompanyIntro_v1`). Set it at the 12.5 s line, not at the start, so a crash replays it.
- **Skip button** in the corner from 2 s (returning players never see it, but some new players are in a hurry; skipping still sets the flag and still gives the Lobby objective). A **"Replay intro"** button in Lobby settings.
- **No loading screen in front:** it runs in the Lobby place itself on a hidden set (client-side clone from `ReplicatedStorage`, far from the lobby), so there is no teleport. While the set loads (preload with a 4 s cap), show black with the rain and hum sounds.
- **Phone first:** dialogue box readable at 844 x 390; the tap-to-advance area is the whole screen except the Skip button.
- **Kid-safe:** no swearing, no violence in the scene; the boss is mean in words only.
- **Analytics** (funnel events): `intro_start`, `intro_line_<n>`, `intro_skip(at_s)`, `intro_end`, `first_objective_shown`, `first_night_queued`. Target: 85%+ reach `intro_end` or skip, and more new players queue Night 1 within 2 minutes than before.

## s5 Build notes
- **Set:** Blender office kit (desk, chair, lamp, shelves, map, poster, shredder, whiteboard, window, box, the three kit props). The van keys, flashlight and taser should reuse the existing Classic flashlight and taser models so players recognise them in-game.
- **Kessler:** a Blender-made character (smooth stylized low-poly, matching the game's animatronic and NPC style), rigged, with 5 short animations: phone idle, spin round, map jab, box slide, wave-off. He is an NPC, not a player character.
- **Player in the chair:** clone the player's own R15 character into the chair with a seated pose (R15 animation); hide the real character until the scene ends.
- **Camera:** scripted camera, 6 keyframe shots as in s3, FOV 60, slight handheld sway (0.15 studs) only in the wide shots. Letterbox bars off (it's short and should feel like part of the game).
- **Script:** `IntroController` (LocalScript, Lobby) + a small server check for the flag; reuse the Story `CutsceneService` shot format if it is ready, so one cutscene system serves both.
- **Voice (later):** the lines are written to be recorded; until then each line plays a low "mumble" blip pattern under the text.

## s6 Lobby changes needed (with Story's launch, quindejason's OK)
1. **First join:** company intro (this file), then the Lobby. The existing first-visit guide arrows (`LobbyGuide` / `LobbyGuideFlag`) start **after** the intro and point to the Night 1 elevator first; ~~the free first role and its STAFFING arrows come after the first night~~ (superseded 21 Dec: STAFFING is retired on launch day and roles become a start-of-night pick; the guide points to the Night 1 elevator, then to Sam's van after a completed night; see `systems/REWORK_MASTER_PLAN.md` C17).
2. **(Removed 22 Dec 2026, Brady: "take it out completely")** **First objective chip:** "Hit your first quota: play Night 1" until the player completes a night.
3. **Story entrance (Sam's van):** locked until the player has completed one Classic night. Locked look: van dark, sign "MISSING: finish 1 night shift to unlock", progress "0/1 nights". On unlock: a FAZ-OS notice "Story unlocked: MISSING", the van's lights come on, a one-time arrow to it.
4. **Backstage door:** locked with "Coming soon" until Harry's mode exists; its unlock rule is **to be decided** (placeholder field in the unlock table).
5. **PLAY menu / mode cards:** each card shows locked or unlocked and the reason; the plan's "Continue the story" card after the old opening hook is removed (the hook no longer runs on first join).
6. **Unlock table** (one module, e.g. `ReplicatedStorage.ModeUnlocks`, server-checked): `story = {nightsCompleted = 1}`, `backstage = {TBD}`.

## s7 Tutorial changes needed
1. **Night 1 tutorial tape** (`TutorialTape`, DataStore `TutorialSeen_v1`) should feel like it comes from the same company: open with a one-line Kessler caption ("Training tape. Watch it. I'm not saying it twice.") and end on "Quota. Van. Go." Keep the tape wordless otherwise, as built.
2. **Night results screen** after a player's first completed night: "STORY UNLOCKED: MISSING" banner with a button that takes them back to the Lobby facing Sam's van.
3. The Story mode's own intro (Sam's walkie scene, C0) moves to **new Story save start** (s1 of this file; details in `systems/story_mode/README.md`).

## s8 Defaults to confirm (build with these until Stark says otherwise)
| Question | Default |
|---|---|
| What counts as "completing 1 night"? | Your crew met every quota and drove off while you were in the server, whether you survived or not (kids who die still progress). |
| Which night counts? | Any Classic night (all nights are open from the first join, u137). |
| Can a player who hasn't unlocked Story join a friend's Story? | **Yes, as a guest** (friends bringing friends helps growth); they can't start their own save until they unlock it. |
| Do existing players need to replay a night? | No: anyone with any completed night on record (check the existing per-player night stats, e.g. `JourneyService` / `NightResults` / badges, before adding a new counter) is unlocked at once. |
| Boss name | Mr. D. Kessler, Regional Recovery Manager. |
| Company name | Fazbear Asset Recovery (a Fazbear Entertainment contractor). |

## Log
### 2026-12-20 20:05 ET | Stark's Claude
Plan written from Stark's brief. Nothing built.

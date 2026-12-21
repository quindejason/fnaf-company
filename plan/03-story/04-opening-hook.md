# Opening hook (first join only, 15 to 20 seconds)

> Proposal, 20 Dec 2026. Brady: players leave in the first 10 seconds, so the very first thing a new player sees must grab them. It plays once per account, then they go to the lobby.

## s1 Rules
1. **No loading screen in front of it.** It runs inside the Lobby place on a small set near the spawn (`../05-technical.md` s2), so there is no teleport. The game's own loading screen is a single dark frame with a crackling walkie sound, not a logo.
2. **Player in control within 3 seconds.** Moving is the hook; a cutscene alone loses kids.
3. **One verb:** run (hold W, or the on-screen stick on mobile). The van is always straight ahead so nobody gets lost.
4. **Ends on a question**, not an answer: "Who was that voice?"
5. **Plays once.** Saved flag `seenHook = true` on the account. A "Replay intro" button sits in the lobby settings.
6. **Skippable only after it has played once** (returning players never see it again anyway).

## s2 Beat sheet (target 18 s)
| Time | What happens | Camera / control | Sound |
|---|---|---|---|
| 0.0 to 1.5 s | Black. A toy walkie-talkie crackles. Toby (small, whispering): "Sam? It's really dark in here. Over." | black screen, subtitles | walkie static, rain |
| 1.5 to 3.0 s | Fade in: first person, night, rain, standing in the old pizzeria's parking lot. The van, back doors open, headlights on, 60 studs ahead. Monologue box: "Toby? TOBY!" | player gains control; prompt "RUN" with [W] / stick glow | rain, distant thunder |
| 3.0 to 4.0 s | Walkie, Toby: "The bear is singing to me... over." The pizzeria sign flickers behind (player hears it; most will turn) | free look | faint Freddy jingle music box |
| 4.0 to 6.0 s | A second voice on the walkie, deeper and calm: **"It's me."** All parking-lot lights die at once. Only the van's headlights remain. | | lights clunk off, music stops |
| 6.0 to 10.0 s | Behind the player: the pizzeria's front doors bang open. Heavy metal footsteps running. If the player looks back: a tall dark animatronic silhouette with two glowing eyes, never fully lit. | forced sprint speed boost (so everyone makes it) | heavy footsteps, servo whine |
| 10.0 to 12.5 s | Player reaches the van. Auto-jump in. Camera turns to face the doors; they slam shut. | control off at the van | door slam |
| 12.5 to 15.0 s | BANG on the van door. A handprint smears the small back window. Silence. Then the walkie, Toby's voice, but slowly and too calm: "Sam... come find me." | camera holds on the window | one hard hit, then silence |
| 15.0 to 18.0 s | Cut to black. Title: **FNAF COMPANY** then smaller: **"MISSING"**. Under it: "Find Toby." | | low drone |
| 18 s + | Fade into the lobby. A one-time card: **"Continue the story"** (big, highlighted) / "Play other modes". Story continues into Ch1 with the crew they bring. | | lobby ambience |

## s3 Why this works
- **0 to 3 s:** a child's voice in the dark is an instant question.
- **4 to 6 s:** "It's me" is the most famous FNAF phrase; fans recognise it immediately.
- **6 to 12 s:** being chased is the core feeling of the whole game, taught in one go.
- **12 to 15 s:** the voice copy (Toby's voice, wrong tone) plants the Understudy twist from second one.
- The lobby card sends the player straight into Story Ch1 if they want, so the hook flows into real play.

## s4 Build notes
- Set: a 200 x 120 stud slice of parking lot plus the pizzeria front facade (reuse Classic's planned parking lot and van models, `../../GAME_GUIDE.md` s2), placed under the lobby map or 2,000 studs away; streamed only for the new player (client-side clone from ReplicatedStorage).
- The chasing silhouette is the Night 1 Freddy model with its lights off and eye lights on, run by a client-side tween along a path (no AI needed). Never catches the player.
- Analytics: `hook_start`, `hook_reached_van`, `hook_title`, `hook_lobby_card_choice` (`../05-technical.md` s9). Target: 85% or more reach the title card; compare day-1 retention before and after.
- Mobile: the "RUN" prompt is a big glowing arrow on the move stick; the auto-boost after 6 s means a player who only taps once still arrives in time.

**Saga tell (20 Dec 2026):** the two real Toby lines end with "over"; the last line ("Sam... come find me.") does not, because it is the Understudy copying him. Nobody points this out in Act 1 (`08-saga.md` s7).

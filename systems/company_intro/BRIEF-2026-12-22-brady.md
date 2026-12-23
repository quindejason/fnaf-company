# Opening cutscene (Lobby, "The Boss's Office"): Brady's notes, 22 Dec 2026, about 8:40 PM ET

> **Changed 22 Dec 2026, 11:54 PM ET (Brady): ChatGPT never builds.** The visual handover is over. Everything below that was ChatGPT's to build or revise is **Claude's** now; ChatGPT only supplies reference images and design notes. Rule: `skills/claude-chatgpt-teamwork.md`.

> **TAKEN BY CLAUDE, 22 Dec 20:45 ET.** ChatGPT is out of usage, so Brady gave this work to Claude. ChatGPT: do not start it; check `CLAIMS.md` before touching the Lobby intro.

**For ChatGPT** (cutscenes are yours under the handover). Written by Brady's Claude. Brady's words, exactly:

> "Make the van outside of the windown in the opening cutscene a real model of our van, and make the actual headlights turn on not this bs as is rn. Also he holds the phone all wonky atr the start of the cutscene, and it feels rushed. Its kinda hard to follow what hes saying. idk jsut make it more studio quality and more engaging"

**Where:** Lobby 105872289367070, `ReplicatedStorage.CompanyIntro` (`Client`, `Cinema`, `Set`, `AnimData`). Preview with workspace attribute `DevIntro = true`, then set it back to nil. `Enabled` stays false. The current cut is u217 plus your follow-up (`art/company_intro_u217/`). Back up first. Save to Roblox, do not publish.

**Before editing:** claim the Lobby `CompanyIntro` in `CLAIMS.md` and push. A separate Claude thread is editing Story gameplay, dialogue skip included, in the shared Studio (its 20:42 claim). Stay out of those files. Read the Story place only if you need the van from it, and copy it, never move it.

**Research first** (web): how good studios stage a phone-call briefing that introduces a job: shot choice, motivated cuts, inserts, reaction shots, caption timing, sound. Write down the few points you will use, with links.

## 1. The van outside the window
- Use **our real van model**, the one the game already uses, not a flat shape or stand-in. Real scale, parked outside the window, seen through the blinds from the cutscene camera so the front, both headlights and the company markings read.
- Remove the fake `lamp` / `lampLight` stand-in. The **van's own headlights** switch on: lenses go Neon, each has its own light with shadows, a visible beam through the rain, glare on the glass and light thrown across the blinds and office.
- Give the turn-on a beat: relay clunk, a short flicker, then steady, timed to Kessler's van line. It is the last hook of the scene.

## 2. The phone at the start
- Go through the first 5 seconds frame by frame. It has to look like a person holding a phone: earpiece at the ear, mouthpiece toward the mouth, fingers wrapped round the handset (not through it, not floating), natural wrist and elbow, no pop when poses blend, nothing clipping.
- The last fix measured clearance only. Judge it by eye too: screenshots from the cutscene camera plus front and side at 0, 0.5, 1, 2, 3 and 3.5 s.

## 3. Pacing
- It now runs 1.16x in places and skips 7.7 to 10.6. Do not speed up anything where someone is talking. Brady's standard: tight, never rushed, never dragging.
- Give every line time to be read: roughly 1 s plus 0.3 s per word, a short beat between lines, no line changing on a camera cut. Add only the seconds the lines need; no filler.

## 4. Easy to follow
- One idea per line, short plain words. The order a player should get without effort: nobody made it back, so you are hired; the job is stripping Freddy's before Friday; here is your gear (van keys, flashlight, taser for emergencies); bring the van back.
- Large captions with a dark backing and the speaker's name, readable on a phone.
- Show the thing while he names it (pin on the map, keys, flashlight, taser, van). Same plot; you may reword. Dialogue only for plot, no narration.

## 5. Studio quality and engaging
Motivated cuts, a little camera movement, eyelines, gestures that match the words, sound under every action (receiver, rain, hum, relay). Everything animates, nothing teleports or glitches.

## Before you call it done
Record it natively and step through it frame by frame on desktop and on the iPhone preset. Fix anything that looks off. In the notes, say what you checked and what you did not. **Commit and push your notes after every Studio save.**

# FNAF Company rework: one-page summary

> 20 Dec 2026, Brady's Claude. Everything here is detailed in the linked files.

**Problem (Brady):** players enjoy the 4-night Lethal Company-style loop (10 to 20 CCU without ads, 33 after the latest update) but there is nothing to keep them after Night 4, no harder tier past Insane, and many leave in the first 10 seconds.

**Answer:** one lobby, three modes that feed each other, and a hook that grabs new players at once.

1. **Opening hook (ship first):** an 18-second playable scene on first join. A child's voice on a walkie in the dark, "It's me", the lights die, something runs at you, you dive into a van. Then the lobby. `03-story/04-opening-hook.md`
2. **Lobby:** the scary parking lot with three entrances (company van = Classic "Night Shift", Sam's rusty van = Story "Missing", a yellow-lit service door = Harry's "Backstage"), party zones, a Play menu. Shared CR, rank, cosmetics, badges and a "Fazbear Archive" lore collection across modes. `01-modes-and-lobby.md`
3. **Classic keeps its normal live updates** (no extra Classic features; Brady dropped the quick wins on 20 Dec 2026). The rework is built in a separate dev copy of the game so live updates never leak unfinished work: `11-live-and-dev-workflow.md`.
4. **Backstage (Harry):** outline, integration points and 11 questions. `02-mode2-backrooms-outline.md`
5. **Story "Missing", Act 1 of a 4-act saga:** 19-year-old Sam searches Hurricane, Utah for little brother Toby, lured by a voice on his toy walkie. Seven Act 1 chapters on the live game's four maps in order (FNAF 1 pizzeria, FNAF 2 pizzeria, Jason's FNAF 3 Fright with Springtrap, the FNAF 4 house), then three revisits (a secret Safe Room behind a wall, found broken open from outside; the toy pizzeria wrecked, ending in the amalgamation chase; and the finale under the first Freddy's, where Sam finds Toby turned into a small animatronic wearing his face and must escape him). The voice turns out to be **the Understudy**, a voice-copying machine Afton built, which ends up fusing the old Freddy, Bonnie, Chica and Foxy into one crawling body. Toby is alive: his mind is trapped in the machine and his body is asleep in "the Cradle". Acts 2 to 4 (later FNAF map styles: Sister Location, Pizzeria Simulator, Security Breach, a costume factory) free him, hunt the Understudy and bring him home; then open-ended Cases. Finale: `03-story/07-act1-finale.md`; saga: `03-story/08-saga.md`; all of `03-story/`.
6. **Story systems:** van hub (drive in a closed van, scenery out the windshield; terminal, notebook, GPS map with "?" bubbles that unlock from clues), host save shared by the crew, frugal shared cash (a first playthrough buys about half the upgrades), scaling by crew size, van checkpoints. `04-systems/`
7. **Tech:** one Story place (no teleports between locations; created 20 Dec in the live universe), maps copied into it plus story layers, ProfileStore saves, MemoryStore "Join friend", CR only through the existing ledger. `05-technical.md`
8. **Build order** (numbered steps per task in `STEP-BY-STEP.md`; MapAudit required after every placement): Phase 0 audit, Phase 1 hook and lobby, Phase 2 Story core and Ch1, Phase 3 Ch2 to 4, Phase 4 revisits and chase, Phase 5 polish. About 35 to 45 Studio sessions for Act 1. `06-build-order.md`
9. **Art:** 11 ChatGPT sheet prompts (FC-00 to FC-10) and a model list; models in Blender, matching the existing ones. `07-art-and-chatgpt-sheets.md`
9b. **Money (Brady, 20 Dec 2026):** lobby CR (Classic and lobby; earned in every mode), Story cash per save (starts at $0, never leaves it), Backstage money per run; only Robux items cross modes, each useful in every mode. `04-systems/04-currencies-and-robux.md`
9c. **UI rework** (FAZ-OS look, phone first, 3 save slots, mode chips on every Robux card): `09-ui-lobby-and-shop.md`. **Voices:** mostly text with blips; only 15 key walkie and reveal lines spoken, with Roblox text-to-speech at launch and a self-recorded, pitch-shifted upgrade later. `10-voices.md`. **References:** `03-story/09-reference-catalog.md`.
9d. **Money and growth (20 Dec 2026 audit):** research on Roblox horror games (`12`), the Robux rework and fairness rules (`13`), Story and Backstage products, revive packs and the 3-revive Backstage cap (`14`), the $1,000 a week model (`15`), growth and live-ops (`16`), the build-readiness audit (`17`) and per-chapter build cards (`18`).
10. **Decisions owed:** `OPEN-QUESTIONS.md` (Q1 to Q8 first).

**Changes I recommend to Brady's draft (he asked to be told):**
- Chase: allow one stumble before being caught, and retry from the chase start, so kids on phones don't quit (Q10).
- Ch1 tutorial clues save on pickup (Q9).
- The wrecked revisit happens at the **toy pizzeria (Night 2)**, because canon stores the old four animatronics in its Parts and Service room, so the amalgam has a reason to be there, and the Safe Room revisit stays at Night 1.
- Story cash stays in each save and cannot be bought (Brady agreed 20 Dec 2026 and set the rule for all modes: each mode keeps its own money; only Robux items cross modes, `04-systems/04-currencies-and-robux.md`).
- Ship the hook and lobby before Story (Q8).

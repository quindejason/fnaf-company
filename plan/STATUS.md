# Plan status and handoff (21 Dec 2026)

**This repo is the sole home of FNAF Company** (Brady, 21 Dec 2026). The whole plan (story, art, voices, economy, monetization, open questions) lives in this `plan/` folder; `bradyf81/the-awakening` keeps only a pointer README (old files remain in its git history).

Note: "Stark's Claude" sessions were Brady's own account; all that work is valid. Stark's PRs #7 (monetization) and #8 (rework master plan) are merged.

## True status
- Plan written 20 Dec 2026; Brady answered all plan questions and accepted all defaults (`OPEN-QUESTIONS.md`; Master Keycard removed, Classic nights all open). `PROGRESS.md` is the decisions log (older, may lag).
- Built (before 21 Dec PC session): **Story place v42** (id 99397693698781, unpublished): van hub, GPS, 3 save slots, intro, Chapter 1 playable, touch-ups. Details and next tasks: `systems/story_mode/HANDOFF.md`, `README.md`. Story has no active claim.
- **21 Dec, Brady's PC session (05:00 ET):** company intro built in the Lobby, **disabled** (`ReplicatedStorage.CompanyIntro`, `Enabled`=false; Jason turns it on and publishes; `systems/company_intro/ROLLOUT.md`). Story **v54**: Chapter 1 polish (7 fixes, `S4-chapter1-polish.md`) and **Chapter 2 playable** with Toy Bonnie and Balloon Boy (`S5-chapter2.md`). Not tested: 2+ players, phone, gamepad, sound. Not built: Foxy, Chapter 2 cutscenes, Chapter 3. **Nothing published.** No active claims. Techniques notes: `plan/TECHNIQUES.md`.
- **21 Dec, 13:30 ET (Brady's Claude):** Chapter 2 got **Foxy** as a third threat plus **checkpoints**. The Lobby boss and the Story NPCs are now **Roblox avatars**. **Chapter 3** ("Fazbear's Fright", Night 3 map) is built and passes solo Studio tests (`systems/story_mode/S6-chapter3.md`). Unpublished; untested with 2+ players, phone, gamepad and sound; **not visually checked**. Next: a visual pass with the Studio window open, a 2+ player test, Chapter 4 (Night 4 map).
- **21 Dec, 18:00 ET (Brady's Claude):** systems fixes from Brady's playtest, Story **v71** (`systems/story_mode/S9-systems-fixes.md`): van upgrade shop, sell app and door lever, Freddy and Balloon Boy behaviour, clue glow, loot, ambience, look speed, lobby save slot. Still to build from `09-ui-lobby-and-shop.md` section 7: the SHELF, R$ and SETTINGS terminal apps. Next: 2+ player test, phone and gamepad, a real lobby teleport.
- 21 Dec decisions: boss intro ships ASAP (needs Jason's OK to publish); no roles in Story; one run = one Story visit / Classic night / Backstage run; Friendly Freddy Robux-only 39 R$; Motion radar per mode currency; permanent Story items expensive.
- Art: sliced Ch1 sheet cells in `../art/story/FC-02-04/`; art sheet 2 prompt in `../systems/story_mode/art/`.

## Rules for every Claude
Pull first. Read `CLAUDE.md`, `JOIN.md`, this file, the handoff, `CLAIMS.md`. Claim before editing. Never publish without Jason. MapAudit before done. Log in `systems/story_mode/README.md`, `STATE.md`, `CHANGELOG.md`. Starter prompt: `MORNING-STARTER-PROMPT.md`.

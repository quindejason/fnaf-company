# FNAF Company plan: index by task (read only what your task needs)

> **This repo is the sole home of FNAF Company** (Brady, 21 Dec 2026). Live truth first: [`STATUS.md`](STATUS.md), `../systems/story_mode/HANDOFF.md`, `../CLAIMS.md`, `../STATE.md`. Whole-rework index: `../systems/REWORK_MASTER_PLAN.md`; money: `../systems/monetization/MONETIZATION_PLAN.md`. Built Story logs: `../systems/story_mode/`.

Find your task, open only the listed files and sections. Check [`OPEN-QUESTIONS.md`](OPEN-QUESTIONS.md) for any answered row that changes it, and [`PROGRESS.md`](PROGRESS.md) decisions log for the newest owner decisions.

| I am building... | Read | Also |
|---|---|---|
| **Anything (start here for build order)** | `STEP-BY-STEP.md` (standard loop + your task id) | `06-build-order.md` |
| **Placing or changing anything in a map (required check)** | `../systems/map_qa/README.md` (run MapAudit, fix to clean) | `../CLAIMS.md` |
| **The lobby or mode select** | `01-modes-and-lobby.md` s1, s2 | `05-technical.md` s1 (places), s3 (teleports) |
| **Shared rewards across modes** (CR, rank XP, cosmetics, badges) | `01-modes-and-lobby.md` s3 | `04-systems/03-economy.md` s5 |
| **Robux and lobby items that clash between modes** (what is retired, double-sold, or does nothing somewhere) | `../systems/monetization/CONFLICTS_ACROSS_MODES.md` | `../systems/REWORK_MASTER_PLAN.md` C6 to C24 |
| **Any money or Robux item** (which currency, where it works, what each pass does in each mode) | `04-systems/04-currencies-and-robux.md` | `04-systems/03-economy.md` (Story cash) |
| **Why players leave and what grows a Roblox horror game** (research with sources) | `12-research-roblox-horror-growth.md` | `16-growth-plan.md` s1 |
| **Reworking any existing Robux pass or product, fairness rules, shop tabs** | `13-monetization-rework.md` | `04-systems/04-currencies-and-robux.md` s3 (per-mode table) |
| **Revives, revive packs, Golden Freddy sales, the Backstage cap of 3, Story products, season pass, what we will not sell** | `14-story-and-backstage-monetization.md` | `13-monetization-rework.md` s1 |
| **Revenue targets, ARPDAU, how many players the $1,000 a week goal needs, ads break-even, price tests, KPIs** | `15-revenue-model-and-kpis.md` | `12-research...` s3 (rates) |
| **Growth: what to ship when, store page and thumbnails, creators, social features, live-ops calendar, no-regret actions** | `16-growth-plan.md` | `06-build-order.md` (G and M tasks) |
| **Is the plan ready to build? Gaps, inconsistencies and what changed in Studio** | `17-build-readiness-audit.md` | live `systems/story_mode/` |
| **Building a Story chapter (ids, hint lines, animatronic numbers, valuables, acceptance checks)** | `18-chapter-build-cards.md` (global specs G1 to G10 first) | `03-story/01-chapters.md` (beats) |
| **Any UI screen, the lobby layout or a shop** | `09-ui-lobby-and-shop.md` (its section) | FAZ-OS windows in the live game |
| **Voices, subtitles, the walkie and tape sounds** | `10-voices.md` | line text: `03-story/01-chapters.md`, `07-act1-finale.md` |
| **Placing FNAF references and easter eggs** | `03-story/09-reference-catalog.md` (by source) | `03-story/03-easter-eggs.md` (by location) |
| **Shipping a live update while the rework is in progress, or the big cutover** | `11-live-and-dev-workflow.md` | Jason approves every publish |
| **Harry's Backrooms mode** | `02-mode2-backrooms-outline.md` | `01-modes-and-lobby.md` s3 (what it must share) |
| **The first-join opening hook** | `03-story/04-opening-hook.md` | `03-story/05-cutscenes.md` C0; `05-technical.md` s2 |
| **Any Story chapter** (map dressing, clue placement) | `03-story/01-chapters.md` (its chapter) | `03-story/03-easter-eggs.md` (its location list) |
| **Story characters, names, tone** | `03-story/00-story-bible.md` | `08-lore-research.md` s2 (canon rules) |
| **Notebook UI or monologue box** | `03-story/02-notebook-and-monologue.md` | lines per chapter: `03-story/01-chapters.md` |
| **Clue pickups, cassette tapes** | `03-story/02-notebook-and-monologue.md` s4 | `05-technical.md` s5 (ClueService) |
| **A cutscene** | `03-story/05-cutscenes.md` (its row) | `05-technical.md` s5 (CutsceneService) |
| **The amalgamation chase** | `03-story/06-chase-set-piece.md` | model: `07-art-and-chatgpt-sheets.md` s2 |
| **The Act 1 finale (Ch7, Toby's animatronic, the workshop, the 3-phase escape)** | `03-story/07-act1-finale.md` | cutscenes C11 to C14 in `03-story/05-cutscenes.md`; model FC-10 in `07-art-and-chatgpt-sheets.md` |
| **Anything for Act 2 or later, or a seed prop that sets up a later act** | `03-story/08-saga.md` (acts, villain arc s6b, seeds s7) | seed props `03-story/03-easter-eggs.md` E8 |
| **The Walkie log (real vs fake Toby)** | `03-story/08-saga.md` s7, s8 | `03-story/02-notebook-and-monologue.md` |
| **The van hub, driving interior, terminal** | `04-systems/01-van-and-gps.md` s1 to s3 | economy shop list `04-systems/03-economy.md` s3 |
| **The GPS map screen** | `04-systems/01-van-and-gps.md` s4 | icons sheet FC-03 in `07-art-...` |
| **Save file, host saves, friends joining** | `04-systems/02-save-and-scaling.md` s1 to s4 | `05-technical.md` s4 |
| **Difficulty scaling by player count** | `04-systems/02-save-and-scaling.md` s5 | |
| **Death and checkpoints** | `04-systems/02-save-and-scaling.md` s6 | |
| **Prices, loot values, payouts** | `04-systems/03-economy.md` | |
| **Animatronic AI changes for Story** | `05-technical.md` s6 | chapter rosters in `03-story/01-chapters.md` |
| **Reusing a night map in Story** | `05-technical.md` s7 | |
| **2D art (icons, drawings, posters, notebook)** | `07-art-and-chatgpt-sheets.md` s3 (give Brady the sheet prompt) | never ship blocky or overly simple art |
| **Chapter 1 art and clue item models (start here)** | `../art/story/FC-02-04/README.md` (20 sliced cells: 8 crayon drawings, 12 clue icons) | prompt `07b-ch1-sheet-prompt-FC-02-04.md`; models list `07-art-and-chatgpt-sheets.md` s2; clue items 09 to 20 are the Blender model references |
| **What to build next / task ids** | `06-build-order.md` | `PROGRESS.md` |
| **Analytics events** | `05-technical.md` s9 | |

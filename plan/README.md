# FNAF Company rework plan (index)

> **Need one part? Start at [`INDEX-BY-TASK.md`](INDEX-BY-TASK.md):** find your task type, open only the file and section it names.
>
> **What this is:** the plan for the big FNAF Company rework, written 20 Dec 2026 by Brady's Claude at Brady's request: three modes (Classic, Harry's Backrooms mode, a new Story Mode), how they fit in one lobby, and a detailed Story Mode design. Brady: *"write a really detailed plan for this, same way you did with the Awakening."* Any Claude can build from it with zero background.
>
> **Authority:** the owners' newest words (Brady, Jason `quindejason`, Harry `reesesbowls` for his mode) > answered rows in [`OPEN-QUESTIONS.md`](OPEN-QUESTIONS.md) > this plan > older FNAF Company docs (`../STATE.md`, `../GAME_GUIDE.md`). Classic-mode rules already decided in `../GAME_GUIDE.md` (van, quotas, return rule, R15 only) still stand.
>
> **Status (20 Dec 2026):** plan only, nothing built. Many numbers and names are proposals; each one Brady must confirm is in `OPEN-QUESTIONS.md` with a recommended default. Build with the default until he answers.

## Reading order for a new Claude
1. [`00-summary.md`](00-summary.md): the whole plan on one page.
2. [`OPEN-QUESTIONS.md`](OPEN-QUESTIONS.md): what is still undecided and the defaults to use.
3. [`06-build-order.md`](06-build-order.md): phases and task ids, then [`STEP-BY-STEP.md`](STEP-BY-STEP.md): the numbered steps for each task. Start work here.

> **Live game:** FNAF Company's own repo is `quindejason/fnaf-company` (Jason's notes, `STATE.md`, `systems/` script mirrors). Read it before Studio work. **Map QA is required** after any placement: `../systems/map_qa/README.md`.
4. The file for your task (index below).

## Contents
| # | File | What it covers |
|---|---|---|
| 00 | [`00-summary.md`](00-summary.md) | One-page summary of the rework |
| 01 | [`01-modes-and-lobby.md`](01-modes-and-lobby.md) | (A) Lobby and mode select, how the three modes share currency, cosmetics, rank and retention hooks; quick fixes for Classic's endgame and the first-10-seconds drop-off |
| 02 | [`02-mode2-backrooms-outline.md`](02-mode2-backrooms-outline.md) | (B) Harry's Backrooms wave mode: outline, integration points, questions for Harry |
| 03 | [`03-story/`](03-story/README.md) | (C) Story Mode: story bible, Act 1 chapter beats and clue chains, notebook and monologue, easter eggs, opening hook, cutscenes, the chase, the Act 1 finale (Toby's animatronic, `07-act1-finale.md`) and the 4-act saga outline (`08-saga.md`) |
| 04 | [`04-systems/`](04-systems/README.md) | Story systems: van hub and GPS map, save file and player scaling, economy numbers |
| 05 | [`05-technical.md`](05-technical.md) | Roblox build: places, teleports, DataStore, reusing night maps and animatronic AI, new scripts list |
| 06 | [`06-build-order.md`](06-build-order.md) | Phased build order with task ids and sizes |
| 07 | [`07-art-and-chatgpt-sheets.md`](07-art-and-chatgpt-sheets.md) | Art list, models, and ready-to-paste ChatGPT image sheet prompts |
| 08 | [`08-lore-research.md`](08-lore-research.md) | FNAF canon timeline we build around, with sources, and the rules for using it |
| 09 | [`09-ui-lobby-and-shop.md`](09-ui-lobby-and-shop.md) | UI, lobby and shop rework for three modes: lobby layout, top bar, Play menu, shop tabs, save slots, Story HUD, van screens, death and results screens |
| 10 | [`10-voices.md`](10-voices.md) | Voices for Story: options (blips, Roblox text-to-speech, AI, actors), Roblox audio rules, the recommendation |
| 11 | [`11-live-and-dev-workflow.md`](11-live-and-dev-workflow.md) | Keep updating the live game while the rework is built: private dev copy, Packages, branches, flags, releases, cutover day and undo |
| 12 | [`12-research-roblox-horror-growth.md`](12-research-roblox-horror-growth.md) | Research with sources: Roblox discovery signals, what DOORS, Pressure, Forsaken, 99 Nights, Dead Rails do, benchmarks, payouts, fairness |
| 13 | [`13-monetization-rework.md`](13-monetization-rework.md) | "Pay to start, never pay to win": rules, every live item re-rolled by tier and mode, CR faucet, shop tabs, tasks |
| 14 | [`14-story-and-backstage-monetization.md`](14-story-and-backstage-monetization.md) | Revives (tokens, packs), Golden Freddy, Story products, Backstage revive cap, season pass, what not to sell |
| 15 | [`15-revenue-model-and-kpis.md`](15-revenue-model-and-kpis.md) | The $1,000 a week model, milestones, ads break-even, price tests, KPIs |
| 16 | [`16-growth-plan.md`](16-growth-plan.md) | Diagnosis, no-regret actions, release cadence, store page, social, creators, ads, gates, live-ops calendar |
| 17 | [`17-build-readiness-audit.md`](17-build-readiness-audit.md) | Audit of the whole plan: 30 findings and fixes |
| 18 | [`18-chapter-build-cards.md`](18-chapter-build-cards.md) | Per-chapter ids, hints, animatronic numbers, valuables, acceptance checks; global specs |
| ?? | [`OPEN-QUESTIONS.md`](OPEN-QUESTIONS.md)(OPEN-QUESTIONS.md) | Numbered questions for Brady, Harry and Jason, each with a recommended default |
| SB | [`STEP-BY-STEP.md`](STEP-BY-STEP.md) | Numbered build steps per task id, with the standard loop (pull, read live repo, claim, build, MapAudit, self-review, log) |
| PR | [`PROGRESS.md`](PROGRESS.md) | Handoff: where the plan stands, decisions log (newest at the bottom) |

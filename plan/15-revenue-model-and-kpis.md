# Revenue model: what it takes to earn about $1,000 a week

> Written by Brady's Claude, 20 Dec 2026. **This is a planning model, not a forecast.** Every input below is an assumption (labelled A) except the Roblox rates (sourced in `12-research-roblox-horror-growth.md` s3). It is built so Brady can overwrite the assumptions with real Creator Dashboard numbers and re-run it: the arithmetic is in s7 and the script is described there. Where we are unsure we say so.

## s1 Definitions
- **Target (Brady, 20 Dec 2026): about $1,000 per week.** We read it as **cash paid out via DevEx after Roblox's cut**. If Brady means gross Robux spent valued at the DevEx rate (before Roblox's 30%), divide every "players needed" number below by 0.7 (about 30% fewer players needed). **Ask Brady which** (new Q41).
- **Net dollars per Robux a player spends = 0.70 x $0.0038 = $0.00266** (A: DevEx rate $0.0038 per Robux earned; one source says $0.0035; the 42% US-adult bonus is ignored, upside only).
- **$1,000 a week = 375,940 R$ spent by players per week = 53,706 R$ per day.** At $0.0035 DevEx it is 408,163 R$ per week.
- **ARPDAU** = Robux spent per daily active user per day. **DAU** = daily active users. **Peak CCU** = the highest concurrent players that day.
- **DAU per peak CCU = 18** (A). Across Roblox games this ratio moves between about 12 (very long sessions) and 25 (short sessions); we use 18 for 15 to 25 minute sessions with about 1.3 sessions a day. Brady's dashboard gives the true ratio.

## s2 Where we are, estimated (A, not measured)
33 peak CCU x 18 = **about 600 DAU**. At ARPDAU 2, 3 and 5 that is **about $22, $33 and $55 a week**. Even the high case is 5% of the goal. The honest message: the $1,000 target needs **both far more players and better monetization per player**. Players alone (30x) is not a plan; ARPDAU alone cannot do it either. The plan below needs about 10 to 20x players and about 1.5 to 2x ARPDAU.
**Real numbers that replace these guesses (ask Brady, new Q41):** Creator Dashboard, last 28 days: Robux revenue split into passes and products; paying users and DAU; average session length; D1, D7, D28 retention; Premium Payouts; top 5 items by revenue and count.

## s3 What it takes: players needed for each weekly goal
Peak CCU needed (DAU / 18). Weekly goal after DevEx, by ARPDAU case:
| Weekly goal | R$ spent per day | ARPDAU 2 (weak): DAU / peak CCU | ARPDAU 3 (base) | ARPDAU 5 (strong) |
|---|---|---|---|---|
| $100 | 5,371 | 2,685 / 149 | 1,790 / 99 | 1,074 / 60 |
| $250 | 13,426 | 6,713 / 373 | 4,475 / 249 | 2,685 / 149 |
| $500 | 26,853 | 13,426 / 746 | 8,951 / 497 | 5,371 / 298 |
| **$1,000** | **53,706** | 26,853 / 1,492 | **17,902 / 995** | **10,741 / 597** |
Reading: at base we need about **1,000 peak CCU**; with strong monetization and 20+ minute sessions about **600**. DOORS-size numbers are not needed. Pressure sits around 1,000 players in a mid-day sample (tracker), which is the right order of magnitude: a mid-size Roblox horror game.

## s4 Weekly dollars by milestone (the staged plan)
Peak CCU to weekly payout, DAU = CCU x 18:
| Milestone | Peak CCU | DAU | $/week at ARPDAU 2 | at 3 | at 5 | What ships by then |
|---|---|---|---|---|---|---|
| Today (est) | 33 | 594 | 22 | 33 | 55 | Classic Nights 1 to 4 |
| M1 | 60 | 1,080 | 40 | 60 | 101 | R1: hook, lobby, mode entrances, store clean-up |
| M2 | 120 | 2,160 | 80 | 121 | 201 | Story Ch1 to Ch4 weekly, revive packs, cosmetics |
| M3 | 250 | 4,500 | 168 | 251 | 419 | Act 1 complete, season 1, Backstage launch |
| M4 | 450 | 8,100 | 302 | 452 | 754 | Act 2 (4+ chapters), creators, two seasons |
| M5 | 800 | 14,400 | 536 | 804 | 1,341 | Act 3, events cadence, social features |
| M6 | 1,000 | 18,000 | 670 | **1,005** | 1,676 | steady state |
These are **targets, not promises**. Each milestone is a gate: do not start the next growth spend until retention at the current one is healthy (s5 rules, `16-growth-plan.md` s8). A realistic time frame for M3 is the middle of 2027 if releases stay weekly; M6 depends on a creator or algorithm break (see risk, s8).

## s5 The monetization side: how ARPDAU gets from today's unknown level to 3 and then 5
Bottom-up base case for the **full stack** (everything in `13` and `14` live), per 1,000 DAU per day. Every buyer count is an assumption (A) to be replaced by the first real week of data:
| Product | Buyers per 1,000 DAU per day (A) | Price R$ | R$ per 1,000 DAU |
|---|---|---|---|
| Second Shift and tokens | 9 | 25 | 225 |
| Team Revive (avg) | 3 | 58 | 174 |
| Revive Pack | 1.5 | 99 | 149 |
| Golden Freddy revive | 4 | 149 | 596 |
| Golden Freddy x3 | 0.3 | 349 | 105 |
| CR packs (avg) | 5 | 90 | 450 |
| Cosmetics (outfits, skins, covers) | 7 | 70 | 490 |
| Act Supporter Pack | 1 | 249 | 249 |
| Season pass (an 8-week season; about 0.6 new buyers per 1,000 DAU per day) | 0.6 | 399 | 239 |
| Gear and convenience passes (avg) | 1.5 | 120 | 180 |
| Fun items (Treat, jumpscares) | 4 | 30 | 120 |
| Tips | 0.5 | 100 | 50 |
| **Total** | | | **3,027 = ARPDAU 3.0** |
- **That is a 3.0% to 3.5% daily payer rate at about 90 R$ each**, roughly in line with typical Roblox games (A, no source in hand; the GameAnalytics report gives spend per paying user, not conversion).
- **ARPDAU rises with session length:** the benchmark report shows spend per payer rising sharply above 19 minutes per session (`12-research` s2d). Story chapters (10 to 20 min) and Backstage runs (20 to 40 min) are the engine for the strong case (ARPDAU 5).
- **Revives are about 40% of this model.** That is the current reality (they lead today) but it concentrates risk: if a change makes the game easier, revive revenue falls. The cosmetic, pack and season lines are the hedge (about 40%).
- **Not in the table (unknown, ask Brady):** Premium Payouts (Roblox pays by Premium subscribers' time; the Dashboard shows it; add it on top) and **Creator Rewards** (5 R$ per Active Spender who plays 10+ minutes as one of their first 3 games that day; 35% of the first $100 a new user spends on Roblox if they come through our link or name search and the game keeps 100+ DAU). At 600 DAU and 5% Active Spenders the daily reward is about 150 earned R$ (about $0.57 a day at the DevEx rate), small but free.

### Ads: when do they pay back? (rule of thumb)
Value of a new player over 30 days (earned R$ to the developer) = ARPDAU x active days in 30 x 0.70. Using D1 25%, D7 8%, D30 3% (A, the thresholds trackers suggest before running ads: D1 of 25 to 30% and about 1,000 DAU) the new player is active about **3.2 days** in 30. So:
| ARPDAU | Spent by one new player in 30 days | Earned by us (x0.7) | Reported ad price per click (tracker, verify in Ads Manager) |
|---|---|---|---|
| 3 | 9.6 R$ | **6.7 R$** | 30 to 150+ R$ |
| 5 | 16.0 R$ | **11.2 R$** | 30 to 150+ R$ |
**Ads do not pay back at these values.** They would only break even at an ARPDAU above about 15 to 20. Decision rule for `16-growth-plan.md` s7: spend nothing until D1 is at least 25% and DAU at least 1,000; then run **one capped test** (at most 5% of the prior week's earned Robux for 2 weeks), read the real cost per new player in Ads Manager, and continue only if cost per player is below the earned value in the table.

## s6 Tests that raise ARPDAU without hurting players (one at a time, one week each)
| Test | Method | Decide by |
|---|---|---|
| Golden Freddy price 99 vs 149 vs 199 | same traffic, rotate weekly; revenue per `revive_prompt_shown` | break-even volume: 99 needs +51% more buyers than 149 (149/99-1); 199 can lose up to 25% of buyers (1-149/199) and still tie |
| Revive Pack 99 vs 79 | revenue per shop view of the REVIVES tab | share of players who ever buy |
| Skip All Rewards 99 vs 49, Role Reroll 199 vs 99 | revenue per tab view | per `13` s3 |
| Rookie Pack shown after first clear vs after second | purchase rate of players with no prior purchase | first-purchase rate |
| Icon and thumbnail variants (`16-growth-plan.md` s4) | Roblox's thumbnail test tools if present in the Creator Dashboard (verify), else compare week to week | impressions to play-through rate |
Never run two price tests at once; never test on prices after a weekend event (traffic differs). Always compare revenue per impression, never purchase counts alone.

## s7 How to re-run the model (so Brady or any Claude can update it)
1. Pick the target weekly dollars T and the DevEx rate d (0.0038) and the 70% share.
2. R$ per day needed = T / (d x 0.7) / 7.
3. DAU needed = R$ per day / ARPDAU; peak CCU needed = DAU / ratio (18 until measured).
4. ARPDAU = sum over products of (buyers per 1,000 DAU x price) / 1,000 (the table in s5), or (payer rate x R$ per payer per day).
5. Replace each (A) with the Dashboard's value, then compare to the s4 milestones. A throwaway Python script with these five lines produced every table here (the numbers reproduce exactly from the formulas; no script is checked in because it is five lines).

## s8 Where this is most uncertain
1. **Our true ARPDAU and DAU/CCU ratio** (we have not seen the Dashboard). Biggest error source: could shift the milestones by 2x either way.
2. **Conversion for a kid-heavy audience:** many players are under 13 with limited Robux; pass-heavy catalogues convert less than product-heavy ones. The model leans on cheap products for that reason.
3. **Whether CCU responds to the rework.** The research shows steady releases help and single events add about 7% (`12-research` s2b); a 10x jump needs a creator or Roblox Home break that we cannot schedule. The plan therefore stages money against **retention first** (what Roblox ranks), then reach.
4. **Roblox rate changes.** DevEx and revenue-share changes happen (the 2025 raise, the 2026 18+ bonus); treat $0.00266 as a moving number.
5. **Revive dependence:** revives may fall as Story adds forgiving checkpoints (the free restart screen); the Backstage cap also limits revenue per run. The cosmetic and season layers must grow to compensate.
6. **IP:** the game uses FNAF names and likenesses. Brady accepted this (Q23, 20 Dec 2026), but a takedown would end all revenue; keep the assets and text original where possible and keep a reserve plan (new brand skin) in mind. Not a number, but the biggest single risk to the model.

## s9 KPIs and review cadence
| KPI | Source | Target by M2 | Target by M3 |
|---|---|---|---|
| First-play bounce under 60 s | Creator Analytics > Acquisition | lower than today by 20% relative | |
| D1 / D7 / D28 retention | Analytics | D1 25% / D7 8% / D28 3% (the ad gate) | D1 30% / D7 10% |
| Avg session | Analytics | 20 min | 25 min |
| Sessions per DAU | Analytics | 1.3 | 1.5 |
| Co-play share (sessions with 2+ players) | custom event `session_party_size` | 50% | 60% |
| ARPDAU | Monetization tab | 2.5 | 3.5 |
| Payer rate (daily) | Monetization tab | 2.5% | 3.5% |
| Share of revenue from products | Monetization tab | 40%+ | 40%+ |
Review weekly on the same weekday; one page of 8 numbers, appended to `PROGRESS.md` or the live `STATE.md` (Jason's repo owns the live numbers).

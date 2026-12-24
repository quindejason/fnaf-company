# Monetization for Story ("Missing"), Backstage, revives and new products

> **Partly out of date (21 Dec 2026).** The rule "every Robux item works in every mode" is replaced: the seven power passes and all saved one-use items work in Classic only, and are not sold any more once the update is published. Looks, pranks and revives still work in every mode. The revive rules here (3 per player per run) still stand. See [`CONFLICTS_ACROSS_MODES.md`](../systems/monetization/CONFLICTS_ACROSS_MODES.md). Jason's Claude now owns monetization, Endless included.

> Written by Brady's Claude, 20 Dec 2026. Rules and the item-by-item rework of today's items: `13-monetization-rework.md`. Research: `12-research-roblox-horror-growth.md`. Money maths: `15-revenue-model-and-kpis.md`. Every price marked (P) is a proposal to test, not a decision. Brady's anchors: Golden Freddy revive is the top seller, plain revive is second (most purchases); both must work in all three modes; in Backstage each player gets **at most 3 revives per run** so nobody can buy their way forward.

## s1 Principles for Story
1. **The story is free and complete.** Every chapter, clue, hint and ending is reachable with zero Robux. Story cash never comes from Robux (Brady, 20 Dec 2026).
2. **Sell what players already want to show or share:** how they look, how the van and notebook look, a second chance when a run goes wrong, and support for the team.
3. **Make the shared things the best advertising.** The van, the walkie and the crew are on screen in every session and every clip, so van paint, walkie skins and crew cosmetics are visible to everyone and drive purchases (the same reason the live VIP crown and Freddle Buddy exist).
4. **Never gate by time.** No "early access chapter for supporters" (it splits crews and reads as pay to win); the supporter reward is cosmetics and a name on the credits.

## s2 Revives, the best seller: tokens, packs and the exact rules
### s2a Products (existing and proposed)
| Product | Price | What it does | Status |
|---|---|---|---|
| **Second Shift** | 25 R$ | revive yourself where you fell, bag kept | live |
| **Team Revive** | 75 / 40 / 55 R$ (4+ down / 2 down / 3 down; live ids) | revive the whole crew where they fell | live |
| **Revive Pack** | 99 R$ (P) | **5 Second Shift tokens** (about 20 R$ each, 21% off) | NEW |
| **Revive as Golden Freddy** | 149 R$ | come back as Golden Freddy (`04-systems/04-currencies-and-robux.md` s4) | live |
| **Golden Freddy x3** | 349 R$ (P) | 3 Golden Freddy revives (about 116 R$ each) | NEW |
- **Token bank:** tokens live in the account (DataStore `Account_v1.reviveTokens`, max **5** held, so packs cannot be hoarded into a stockpile for a whole raid) and are used automatically when the player taps REVIVE ME (R$ shows "uses 1 token, 4 left"). A token bought while alive stays banked (today's rule). The existing 25 R$ single purchase still works when the bank is empty. Tokens are **per player**; they never transfer, so a pack is a personal convenience, not a crew advantage.
- **Why packs:** the research shows products capture the top 5 to 10% of spenders and raise spend per visit (`12-research` s2c), and revives bought in a panic are impulse buys while a pack is a planned buy, which adds spend days.
- **Never offered when undeliverable:** hidden in the Ch6 chase and the Ch7 escape for Golden Freddy (the paid revives return you to the start of the current segment, `04-systems/02-save-and-scaling.md` s6); disabled with "No revives left" in Backstage at 3.
- **Social recognition (cheap and strong):** when Team Revive is used, everyone sees "Name saved the crew" with a heart, and the buyer gets a **"Lifesaver"** title after 5 uses (a free title, earned by paying: allowed because it is a cosmetic). This turns a private payment into a visible, thanked act.

### s2b Story revive flow (restates and extends `02-save-and-scaling.md` s6; check there for the full table)
- Death with the crew alive: **Respawn at van** (free, 10 s, loot drops as a pile) | **REVIVE ME** (token, else 25 R$) | **Golden Freddy** (149). 
- Whole crew down: **RESTART FROM LAST CHECKPOINT** (free, default, big) | **REVIVE ME** | **REVIVE CREW**. 20 s bar. Default selection is Restart, never a paid button.
- **Fairness guard:** a paid revive never refunds lost cash, never skips a cutscene, and in the chase and the Ch7 escape returns the player to the start of the current segment, so it cannot be used to skip a set piece.
- **Solo players** see only REVIVE ME and Restart (no Golden Freddy, no Team Revive).

## s3 Golden Freddy: protect the best seller and deepen it
Why it sells: it is a fun, visible, social act (you become the monster), not progress. Keep it that way.
1. **Price test (P), one week each, same traffic:** 149 (today) vs 99 vs 199 on the product. Measure **revenue per death-screen impression**, not purchases (analytics `revive_prompt_shown` and `revive_purchased`, s8). Keep whichever earns most per impression, and only if the Golden Freddy player count stays sane (a flood of Golden Freddies hurts survivors; cap one at a time per crew, default).
2. **Cosmetic variants (CR or R$):** Withered Golden Freddy, Shadow Golden Freddy, "Party Hat Golden Freddy" (seasonal). Cosmetic only; shown to the crew while hunting.
3. **Moments for clips:** a short "You were revived as Golden Freddy" stinger (4 s) and a **scare counter** ("Scared 3 friends") on the results screen; a weekly "Most Feared" board (BOARDS.EXE tab). Social bragging raises returns.
4. **Golden Freddy x3 pack** (s2a).
5. **Story rules:** hunts the living crew; cannot take clues or valuables; in the Ch6 chase, Ch7 escape and when solo it is hidden; when the crew drives off you wake in the van (`04-systems/04-currencies-and-robux.md` s4).
6. **Backstage:** see s5 (question for Harry).

## s4 Story-specific products (all proposals)
| Group | Items | Price (P) | Pays with | Why it works |
|---|---|---|---|---|
| **Crew outfits** (your own avatar wears them) | "Night Salvager" coveralls (Act 1), "Uncle Ray's Jacket", "Showtime Usher" (Act 3), seasonal sets | 99 to 149 R$ per set; sets also in the Wardrobe for CR (some) | R$ / CR | Visible in every clip |
| **Free earned cosmetics** (not sold) | Toby's red cap, "Faz-Talkie" back accessory, "Big Brother Ears" badge hat (already in `03-economy.md` s5) | free | story | Keeps non-payers happy; sells the paid sets by contrast |
| **Notebook covers** (your own notebook) | Crayon, Leather, "MISSING poster", Fazbear Archive, Seasonal | 25 to 49 R$ (some for CR) | R$ / CR | Used every session; impulse price |
| **Flashlight skins** | Lantern, Xmas Tree (live), "Faz-Torch", Act themes | 49 R$ (existing price point) | R$ / CR | Existing player habit |
| **Walkie skins** | Faz-Talkie colourways, a "Toby sticker" | 39 R$ | R$ / CR | Appears at every walkie message (big on screen) |
| **Van paint and decals** (the **host's** pick is shown to the whole crew) | Rust, Night Blue, "Ward Salvage" decals, dashboard bobbleheads (Robux versions of the $100 to $250 story-cash items) | 99 R$ van paint set | R$ | The van is on screen every hub visit; host pays, everyone sees |
| **Dashboard radio packs** | extra tracks for the van radio | 49 R$ | R$ | Atmosphere, replayable |
| **Act Supporter Pack** (one per act, available forever) | the act's outfit set, a notebook cover, a walkie skin, a title, 500 CR, a credits-wall name | **249 R$ (P)** (the N4 Supporter Pack is the template, 249 live) | R$ | A pack per release is a reason to buy at every update; bought items are cosmetics only |
| **Extra save slots** | slots 4 to 6 | 49 R$ pass (P) | R$ | Safe convenience; low volume; Phase 5 |
| **Credits wall** | tip or pack buyers listed on the Act credits scroll | 500 and 1,000 R$ tips (live) | R$ | Recognition, no power |
Art needed for all of the above: new sheet prompts for the shop icons (FC-06 extension) and outfit concept sheets, per the standing no-blocky-art rule; give Brady ready ChatGPT prompts (`07-art-and-chatgpt-sheets.md` s3).

## s5 Backstage rules (Harry's mode; placeholder rules known so far)
**Known from Brady (20 Dec 2026):** everything (money and items) resets every run; only cosmetics, passes and Robux items persist; every Robux item must do something in Backstage; **revives are limited to 3 per player per run**; Golden Freddy revive and plain revive should exist there too.
**Proposed implementation of the cap (P), for Harry to accept or change:**
| Rule | Detail |
|---|---|
| What counts | Any Robux revive that brings a player back: Second Shift (1 token), Team Revive (1 per revived player), Golden Freddy (1). Free in-run revives from Harry's own design do **not** count unless Harry says so. |
| Counter | Server-side per player per run id (`RunState.revives[userId]`), shown on the HUD as three pips and on the death screen ("Revives left 2 of 3"). The cap is the same for everyone, including pass owners; no pass or pack raises it. |
| At 0 | The paid buttons are hidden, no Robux prompt can open (rule: only offer what can be delivered). Tokens are not spent; they stay in the bank. |
| Team Revive | Price is for the players **who are eligible** (at least 1 revive left). Players at the cap stay down and the card says "2 can be revived". |
| Anti-cheese extras (P) | a **45 s cooldown** between revives for the same player; a revived player returns at the base with 50% health; no paid revive after the Core is destroyed; boss waves may disable Team Revive (Harry decides). |
| Golden Freddy in Backstage | Option A (default, consistent with the other modes): the revived player is Golden Freddy who hunts the living crew, **between waves only** and never inside the base, so he cannot wipe the crew mid-wave. Option B: he becomes an ally defender. Harry chooses; counts toward the 3 either way. |
| Why a cap, in numbers | Without it a rich player can buy 20 revives in a 40-minute run and reach wave 40 on paying alone; the cap keeps the leaderboard about skill and caps a single run's revive spend at 3 x 149 = 447 R$ per player at the very most (usually far less), so the cap costs little revenue (most revive buyers buy 1 or 2 a run). |
**Open questions for Harry** (add to his 11 in `02-mode2-backrooms-outline.md` s4): Q-H12 free in-run revives? Q-H13 Golden Freddy option A or B? Q-H14 does a run have a boss wave where Team Revive is off? Q-H15 does survival time pay CR for revived time? Q-H16 does the Core's death end paid revives?

## s6 Season pass: "Case Files" (Phase 4, after Story Act 1)
- **What:** an 8-week season with 40 tiers, a **free track** and a **premium track (399 R$, P)**. XP comes from **any mode** (Brady: Robux items and rewards cross modes), through 3 daily quests and 5 weekly quests. Quests are short and mode-flexible: "Clear a Story chapter", "Survive 10 minutes in Backstage", "Deposit $300 of scrap in Night Shift", "Revive a friend", "Find 2 Archive pieces".
- **Free track:** CR, a title, one flashlight skin, one notebook cover, 3 Revive tokens (spread). **Premium track:** outfit pieces, van decals, walkie skin, a seasonal Golden Freddy variant, a final outfit at tier 40, and more CR. **Never** Gear, Story cash or story content.
- **Why:** Roblox's discovery signals reward play days across 28 days and spend days, and the season gives a reason to return daily for 8 weeks (`12-research` s2a). It also fits Roblox's own recommended free plus premium track.
- **Fairness rules:** catch-up XP in the last 2 weeks (double XP) so late buyers can finish; tier-skip purchases are not sold in v1 (kids); the pass is a **gamepass** (permanent per season id), the season id sells new each season.
- **Cost:** a season is about 25 to 30 cosmetic items per season, which needs art. A staged start: Season 1 with 20 tiers and re-used items.

## s7 Smaller additions (each independent)
1. **Rookie Pack** after first cleared night (`13` s4).
2. **Complete Uniform Set** bundle (`13` s3).
3. **Rotating Wardrobe** for CR, weekly (`13` s5).
4. **Group perk:** join the "Animatronic Co." group for 200 CR once and a badge (Pressure uses a 10% group discount; ours is a one-time reward). Cheap community base.
5. **Codes:** keep the code system (GUITAR, BETA, FRIENDLY, MISSING) and issue **a code per creator video or milestone**, 100 to 300 CR each, one use per player, so every promoted video can be measured (`16-growth-plan.md` s6).
6. **Friend bonus:** keep the +10% credits when playing with friends; extend it to Story (+10% CR on chapter clears with a friend present).

## s8 Purchase safety and analytics (build with the first paid feature)
- Every grant goes through one `ProcessReceipt` path per place (live pattern: the lobby `ShopService` forwards to Rewards, then Store, then PrankReceipt; nights use `NightProducts`). Each Story or Backstage product adds a handler in `PassBridge`, is **idempotent** on `PurchaseId`, and returns `NotProcessedYet` if the player left or the grant cannot be made.
- **Analytics events (custom events):** `revive_prompt_shown(mode, kind, price)`, `revive_purchased(mode, kind, tokenUsed)`, `revive_declined`, `shop_open(tab, mode)`, `shop_view(item)`, `purchase(item, price, mode)`, `pack_view`, `season_xp(source)`, `golden_freddy_scare_count`. Dashboard weekly review: revenue per `revive_prompt_shown`, conversion shop_view to purchase, purchases by mode, share of revenue from products vs passes (research rule: aim for products at 40%+ of revenue when mature).
- **Guardrails:** no purchase prompt opens without an explicit button press by the player; at most one paid prompt per 20 s; none during cutscenes.

## s9 Not now, with reasons
| Idea | Verdict |
|---|---|
| Paid hints or hint packs | **No.** Hints are a free accessibility ladder (`03-story/01-chapters.md` s0c). Paywalling help in a kids' story hurts reviews. |
| Paid early access to chapters or acts | **No** (s1 rule 4). |
| Paid chapter skips | **No.** The story is the product. |
| Loot boxes or random crates | **No.** Kids, Roblox policy, trust. |
| Roblox in-experience subscription "Staff Club" (P: 199 R$ a month: cosmetic of the month, 3 revive tokens, 1,000 CR) | **Later (Phase 5)**, once D7 retention is healthy; check the creator share and recurring-charge wording in Creator Hub first. |
| Paid private "Crew Servers" | **Later, low priority.** Party queues and reserved Story and Backstage servers already give private play; revisit for Roblox Plus payouts (`12-research` s3). |
| Premium side stories ("Cases") for Robux | **Ask Brady** (new Q43): free Cases build the audience; a paid Case could follow later. |

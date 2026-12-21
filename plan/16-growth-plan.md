# Growth plan: how FNAF Company gets from 33 CCU toward 1,000

> Written by Brady's Claude, 20 Dec 2026. Basis: `12-research-roblox-horror-growth.md` (what Roblox ranks and what successful horror games do) and `15-revenue-model-and-kpis.md` (what each milestone is worth). The rework (lobby, Story, Backstage) is the product plan; this file says **what to ship when, what to do besides building, and what to measure**. Dates and numbers marked (P) are proposals.

## s1 Diagnosis: why we sit at 10 to 33 CCU (hypotheses to test, from Brady's facts)
| Hypothesis | Evidence | Fix in this plan |
|---|---|---|
| **Players leave in the first 10 seconds** (Brady) | first-play bounce is Roblox's top signal | the 18-second opening hook, dark walkie loading screen, one big card (`03-story/04-opening-hook.md`) |
| **No reason to return after Night 4** (Brady) | Roblox ranks play days over 28 days | weekly Story chapters, daily streak, daily quests, season (`14` s6), Backstage runs, Act cadence |
| **Repetition: same four maps, same loop** (Brady) | sustaining games ship weekly content | Story revisits with changed maps, new animatronic behaviours, Backstage endless variety |
| **Few friends joining** | co-play days are a ranking signal; the friend +10% bonus exists | party zones, Join friend, party finder, crew rewards (s5) |
| **Store page and icon do not sell the horror** | thumbnails matter for click-through, and must show real gameplay | icon and thumbnail refresh (s4) |
| **No community or creators** | tracker data: horror games that sustain have a group, Discord, creators | s6 |
| **Updates are not visible** | Roblox shows Events on the game page and notifies opted-in players | list every release as an Event; unblock notifications (s2) |
**First action: get the real numbers** (Q41): D1/D7/D28, session length, first-play bounce, where players drop (funnel), top revenue items. Our hypotheses are Brady's description plus research, not measurement.

## s2 No-regret actions for the next 2 weeks (cheap, before the rework ships)
These raise reach with work that is not in the build plan, and some are **blocked on Jason right now** (live `TODO.md` lists them as waiting on quindejason):
1. **Create the 7 Roblox badges** and put their ids in `ReplicatedStorage.BadgeIds` (the badge code already exists; blocked since 3 Dec). Badges feed discovery (achievement surfaces) and give players goals. Owner: Jason (Creator Dashboard). Task G-01.
2. **Set up the update notification** ("Night 4 is out") in the Creator Dashboard and add the opt-in prompt that already exists. Owner: Jason. G-02.
3. **List the next release as an Experience Event** with up to 5 thumbnails (Creator Hub). Owner: whoever publishes. G-03.
4. **Read the Dashboard numbers and send them to Brady's Claude** (Q41). G-04.
5. **Join-the-group reward and Discord:** a group perk (200 CR, badge, `14` s7), a public Discord with a #update-night channel. Owner: Jason. G-05.
6. **Share links:** Creator Rewards pay 35% of a new user's first $100 of Roblox spend when they join through a **Share Link** (and play 10+ minutes), so every video and post uses a share link, and the in-game invite button uses `SocialService:PromptGameInvite`. Check that the owner account is ID-verified (Creator Dashboard shows eligibility). G-06.
7. **Keep R15 only** (done, live `STATE.md`) for the US 18+ DevEx boost.

## s3 Release cadence: a steady stack, not one drop
Roblox ranks 28-day retention and rewards a visible "last updated" date; tracker data says sustaining games ship weekly or bi-weekly and that single events lift CCU only about 7% on average (`12` s2b). So:
- **Every week:** one visible thing. Even in a build gap the **weekly rhythm** is: Friday evening US time, a new **Rotating Wardrobe** (3 CR items), a new **"Mode of the week"** (1.5x CR in one mode), a **Most Feared** board reset, and one code. Small, scripted, near-zero art cost.
- **Every 2 weeks:** a chapter or a feature (`06-build-order.md` releases R2 to R6).
- **Every quarter:** a calendar-anchored **big event** (s9).
- **"Update Night" (P):** the day before a release, 45 minutes in a sandbox or a private server with the community and a few creators, bug hunting and giveaways of CR codes (99 Nights' "Update Party", DevForum spotlight). Builds a community and catches bugs.
- **Release time (P):** Friday 4 to 6 pm US Eastern, so the first weekend carries the launch. Avoid the first two weeks of the school year (a tracker finds the same weekly rhythm did worse in September than in summer).

### s3a Release plan mapped to `06-build-order.md` (P)
| Release | Contents | Growth hooks | What we measure |
|---|---|---|---|
| **R0 (now)** | No-regret actions (s2), Dashboard numbers, icon and thumbnail test | badges, notification, Event | baseline D1, D7, bounce |
| **R1** | Opening hook, new lobby with mode entrances ("Story: coming soon"), PLAY.EXE, shop tabs and mode chips, REVIVES tab, Rookie Pack, Pure-run boards | "Get notified" for Story, trailer, Event | first-play bounce, D1, join to first start, revive conversion |
| **R2** | Story beta: Ch1 and the van hub, 3 save slots, Join friend | "Missing" key art, creator preview | Ch1 completion, D1, co-play share |
| **R3, R4, R5** (2 weeks apart) | Ch2, Ch3, Ch4, each with a supporter cosmetic drop and a Wardrobe | each chapter an Event; creator code per video | D7, chapter funnel, ARPDAU |
| **R6, R6b** | Ch5 to Ch7, Act 1 finale, rewards, **Season 1** and Act 1 Supporter Pack | the biggest clip moments (chase, reveal); a big Event; creator push | retention at D28, season buyers |
| **R7+** | Backstage (Harry) launch, Wrecked night, Act 2 | cross-mode quests | share of players in 2+ modes |
Always hold back one release in the bank before announcing the next (tracker advice: top studios ready 2 to 3 months of content before pushing visibility).

## s4 Store page, icon and thumbnails
Roblox needs a custom thumbnail for Home eligibility and the images must show the actual game (Creator Hub). Our page should sell **three modes, one fear**:
- **Icon:** one face, high contrast: a Freddy-style face in a flashlight beam against black, no text (text is unreadable at icon size). Make 3 variants (Freddy, Golden Freddy, Toby's animatronic silhouette) and compare (below).
- **Thumbnails (up to 10):** 1. a chase frame; 2. the Golden Freddy ambush; 3. the van at night with the crew; 4. the lobby with three doors; 5 to 7. one per mode with its colour; 8. a cutscene still. No fake UI, no Robux or giveaway claims.
- **Trailer (30 to 45 s):** the 18-second hook as the first beat, then a chase and a Golden Freddy jump scare, then the three-mode card. Doubles as the TikTok clip.
- **Title and description:** lead with the game and the verbs players search for (co-op, horror, scavenge), no giveaway words; one line each for Night Shift, Missing, Backstage; credit "Animatronic Co." Semantic search handles natural queries, so write plain sentences.
- **Maturity and age questionnaire:** re-answer after Story launches (violence, scary content, a missing child, a copied face). Keep the copied-face and "no gore" rules (`03-story/07-act1-finale.md` s1) so ratings stay kid-friendly.
- **Test method:** Roblox's Creator Dashboard offers thumbnail and icon testing tools in some accounts (**verify the exact feature name in Creator Hub**); otherwise swap one image per week and compare impressions to play-through rate on the Acquisition tab. One change at a time.

## s5 Social and friend-play features (co-play is a ranking signal and a revenue lever)
| Feature | What | Cost | When |
|---|---|---|---|
| Party zones, Join friend, 4-player parties | in the plan (`01`, `09`) | in plan | R1, R2 |
| **Friend bonus** | +10% CR with a friend today; extend to Story and Backstage | S | R2 |
| **Invite reward** | the invite button grants a **both-sides reward** when the friend clears Ch1 or Night 1 (capped at 5 per account, only for new or returning users; no alt-account abuse; Creator Rewards prohibit encouraging alts) | M | R3 |
| **Party finder** | a board in the lobby listing open parties by mode, a "Looking for crew" toggle that creates a public party for random matching (needs a basic chat-safety review and a report button) | M | R5 |
| **Crew titles** | "Lifesaver", "Last One Out", "Big Brother Ears" (badges become titles) | S | R3 |
| **Photo mode and share** | a camera button (hides HUD) and a "Share" prompt after a big moment (chase end, reveal) | M | R6 |
| **Group wall and leaderboards** | Hall of Fame boards per mode (BOARDS.EXE) | S | R5 |
| **Crew perks** | when 3 or 4 friends are in a party, the party shares small bonuses (+5% valuables) | S | R3 |
Roblox safety: no voice or text promoted to under-13s outside Roblox's own filters; use Roblox chat and the existing reporting; no off-platform contact prompts.

## s6 Creator kit and community
- **Why:** the strongest growth stories (Dead Rails) came from creator and platform amplification, not ads (`12` s2b). We cannot buy that, but we can make it easy.
- **Kit (one page in the repo and a Google Drive folder):** logo and key art, 10 screenshots, the 30-second trailer, a plain-language description of the three modes, Golden Freddy and chase moments listed with timestamps, a private server code for pre-release play, a "creator code" for each (a 100 to 300 CR in-game code, one use per player, so each video's effect is measurable) and a share link per creator.
- **Who:** start with mid-size Roblox horror and FNAF creators (1,000 to 100,000 subscribers) who actually play with friends; they convert better than one big name and cost nothing but access. Do not pay for fake reviews; follow Roblox's rules on sponsored content and disclose gifts.
- **When:** give creators the private build **the day of Update Night**, so their video lands within a week of release.
- **Measure:** per-code redemptions and per-share-link new users (Analytics > Share Links); judge a campaign over weeks (the tracker lesson).
- **Discord and group:** a small server with #update-night, #bugs, #fan-art, a weekly poll; the developer posts the weekly rhythm (s3). Read bug reports into `TODO.md`.
- **Creator Rewards setup:** make sure Jason's account is ID-verified so the 35% new-user share and the spender daily reward can pay.

## s7 Paid ads: not yet
Rule and break-even in `15-revenue-model-and-kpis.md` s5. In short: **zero spend** until D1 is at least 25% and DAU at least 1,000, then **one capped test** (at most 5% of the prior week's earned Robux for 2 weeks) and continue only if the cost per new player is below the earned value (about 7 to 11 earned R$ over 30 days at ARPDAU 3 to 5). Never advertise a feature the game does not have yet (thumbnails must match).

## s8 Gates between milestones
| Milestone (`15` s4) | Gate to start the next growth spend |
|---|---|
| M1, 60 CCU | D1 is above today's by 20% relative; first-play bounce falls |
| M2, 120 CCU | D7 at least 6%; co-play share 50%; at least one creator video per release |
| M3, 250 CCU | D1 25%, D7 8%, D28 3%; season 1 live; ARPDAU at least 2.5 |
| M4+ | one capped ads test (s7); a second creator wave; Backstage live |
If a gate is missed, **do not add reach**: fix retention (more content per week, a clearer first 3 minutes, fewer deaths in Ch1) first.

## s9 Live-ops calendar (P), anchored events
| When | Event | Content |
|---|---|---|
| Dec 2026 | Winter Night (small) | Xmas Tree skin and Act-adjacent seasonal items for CR and R$; a "Santa Freddy" Golden variant |
| Jan 2027 | R1 launch month | hook, lobby, "Story: coming soon" |
| Feb to Mar | Story chapter releases | Ch1 to Ch4 weekly |
| Apr | Act 1 finale and Season 1 | biggest clip moments; Act 1 Supporter Pack |
| Summer | Backstage launch, school-out event | longer sessions, party-heavy |
| 8 Aug | "Fazbear Day" (anniversary of the original FNAF's release, 8 Aug 2014) | a themed event, free commemorative cosmetic |
| Oct | Halloween (peak) | a spooky season, Wrecked Night variant, Season 2 |
| Dec | Winter Night | repeat with new items |
Never stack two events on the same dates; give each a start and end shown in the Experience Event. Avoid scheduling a major event in the first two weeks of the school year.

## s10 Risks and how this plan handles them
| Risk | Mitigation |
|---|---|
| **IP takedown** (FNAF names and likenesses; Brady accepted the risk, Q23) | keep text, tapes, music and art ours; keep a brand-neutral reserve plan; do not rely on one name in the store listing |
| **Rework fatigue**: months of building with nothing live | ship in releases (R1 first, then a chapter every 2 weeks) and keep the live game updating through the dev copy workflow (`11-live-and-dev-workflow.md`) |
| **Retention fails** after the first Story chapters | the 28-day signals tell us in the first two releases; the gate stops us spending |
| **Pay-to-win perception** | fairness rules in `13` s1 and the Pure-run boards |
| **Revive revenue drops** because Story is forgiving | cosmetic, pack and season lines (`14`) |
| **Moderation** (a missing child story, a copied face) | no gore, no real skin, kid-safe wording, reviewed questionnaire |
| **Harry's mode timing unknown** | all cross-mode work (season quests, shared shop) must work without Backstage and add it when ready |
| **Jason's approval needed** for anything live | each task lists the owner; `11-live-and-dev-workflow.md` keeps shipping safe |

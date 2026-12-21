# FNAF Company rework: master plan (start here)

Written 21 Dec 2026 (ET) by Stark's Claude (rework master plan thread), asked by Stark (reesesbowls). **Docs only: nothing in Studio or the live game was changed.**

This is the one page that ties the rework together. It links every sub-plan, states the single agreed decision for each topic, gives the release order and who owns what, settles the places where the plans disagree, lists the gaps, and holds the open questions in one numbered list (s9). If a sub-plan disagrees with this file, this file wins until Stark or quindejason says otherwise; then update this file the same session.

**Authority order:** quindejason (owner, approves every publish and every price) and Stark's newest words in the project > this file > the sub-plans below > older notes (`STATE.md`, `GAME_GUIDE.md`). Brady's answers in his plan still stand wherever this file does not override them (s4 lists every override and why).

---

## s0 The rework in one paragraph
FNAF Company keeps its Classic game (the four nights, called **Night Shift** in the new lobby) and adds two modes: **Story ("Missing")**, a co-op detective-horror campaign in four acts built in its own place, and **Backstage**, Harry's endless backrooms survival mode (not designed yet). New players get a 14 s **company intro** in their boss's office, then a lobby that points them at Night 1. Finishing one Classic night unlocks Story. On the day the first new mode launches, the lobby is rebuilt for three modes and the **shop is reworked**: cosmetics, revives and prank items stay everywhere; power items leave the store (owners keep them in Classic); the cupcake and Friendly Freddy become **run items** bought at the van terminal; the role shop goes and **every player picks 1 of 3 random roles at the start of each night and each Backstage run** (reroll 19 R$). Until that launch day the live game stays exactly as it is.

## s1 Where everything lives (the sub-plans)
| Topic | File | Repo | Status |
|---|---|---|---|
| **This index, decisions, conflicts, gaps, questions** | `systems/REWORK_MASTER_PLAN.md` (this file) | quindejason/fnaf-company | draft, PR #8 |
| Story Mode build log, setup, rules | `systems/story_mode/README.md`, `setup.md`, `maps.md`, `S1-travel-loop.md`, `S2-chapter1.md`, `audit/P0-03-audit.md`, `art/` | fnaf-company | building (Ch1 playable in Studio, v28) |
| First-join company intro (boss's office), lobby and tutorial changes, unlock table | `systems/company_intro/README.md` | fnaf-company | plan, defaults in its s8 |
| Monetization rework (keep / retire / new items, carry-over classes, Endless/Backstage contract, release checklist) | `systems/monetization/MONETIZATION_PLAN.md` | fnaf-company, **open PR #7** (branch `claude/project-thread-u9oudj`) | plan, 16 questions (merged into s9 here) |
| Story design: story bible, chapters, notebook, cutscenes, chase, finale, saga | `games/fnaf-company/plan/03-story/` | bradyf81/the-awakening (**private**) | decided by Brady 20 Dec |
| Story systems: van hub and GPS, save and scaling, Story economy, currencies across modes | `games/fnaf-company/plan/04-systems/` | the-awakening (private) | decided by Brady 20 Dec; currencies table partly overridden (s4) |
| Lobby and modes, UI/menus/shop layout | `plan/01-modes-and-lobby.md`, `plan/09-ui-lobby-and-shop.md` | the-awakening (private) | proposal; first-join flow and shop list overridden (s4) |
| Backstage outline and Harry's questions | `plan/02-mode2-backrooms-outline.md` | the-awakening (private) | outline only |
| Research (Roblox discovery, horror games), monetization rules, Story products, revenue model, growth plan, audit, chapter build cards | `plan/12` to `plan/18` | the-awakening (private) | research and proposals |
| Build order, step-by-step, technical | `plan/05-technical.md`, `06-build-order.md`, `STEP-BY-STEP.md` | the-awakening (private) | Phase 1 order overridden (s5) |
| Open questions and decisions log (Brady's) | `plan/OPEN-QUESTIONS.md`, `plan/PROGRESS.md` (+ open PR #55 with Stark's 20 Dec changes) | the-awakening (private) | Brady's rows decided |

**Privacy rule:** the-awakening plan is private. Link to it by path; never paste its text, story spoilers or art into this public repo. Summaries here are written fresh.

## s2 Who owns what
| Who | Owns | Needed for |
|---|---|---|
| **quindejason (Jason)** | The game. Approves the rework (given, plan Q25), every publish, every price, every Classic change. Holds the Creator Dashboard numbers, badges, notifications. | Launch day, prices (T-14 in PR #7 s11), Dashboard data (s9 Q30) |
| **Stark (reesesbowls)** | Rework lead in this project: Story, lobby, intro, unlocks and monetization decisions (with Jason's OK to publish). | The questions in s9 |
| **Brady (bradyf81) and his Claude** | Wrote the Story plan and the research. Story canon and chapter questions are his, already answered. | Told about the overrides in s4 (s9 Q1) |
| **Harry** | Designs Backstage: name, rules, run money, unlock, how run items and revives plug in. The the-awakening repo lists the `reesesbowls` account as Harry (s9 Q2). | Backstage questions (s9 Q2) |
| **Story Mode thread** (Stark's Claude) | Story place 99397693698781: build, log, art. Probably also builds the company intro and new lobby inside the Story place first. | — |
| **Monetization plan thread** (Stark's Claude) | `MONETIZATION_PLAN.md` (PR #7). Should apply the merged decisions in s4 once Stark answers s9. | — |
| **Classic live updates** (Jason's and Hannah's Claudes) | Lobby and Nights 1-4 as today. Must not add new power passes before launch (they would be retired on day one). | Heads-up in `MESSAGES.md` |

## s3 Glossary: one name for each thing (use these in every doc and in game text)
| Use | Not | Meaning |
|---|---|---|
| **Night Shift** (player-facing), **Classic** (docs) | "main game", "normal mode" | Today's four nights. Elevators read NIGHT SHIFT in the new lobby. |
| **Missing** (player-facing), **Story** (docs) | "story credits mode" | The Story mode. |
| **Backstage** (working name; Stark calls it "Endless", final name is s9 Q2) | "Infinite Backrooms", "Backrooms mode" | Harry's mode. If the final name is **Endless**, retire the old Classic "Endless Shift" wording and boards (`EndlessBest_N1/N2`, empty since 8 Dec) first, so the word means one thing. |
| **Company intro** | "opening hook", "first-join hook" | The 14 s boss's-office scene on first join (`systems/company_intro/`). |
| **Story intro (C0)** | "opening hook" | Sam's walkie scene, played when a player starts a new Story save. |
| **CR** (credits, gold coin) | "credits" for Story money | Account currency: Lobby and Classic. |
| **Story cash ($)**, green | "Story credits" | Money inside one Story save. Never bought, never leaves the save. |
| **Run money** | | Backstage's per-run money (Harry names it). |
| **Run** | "session", "round" | Classic: one night. Story: one location visit, drive out to drive off (s4 C6). Backstage: one run. |
| **Run item** | "consumable pass" | Bought for one run, ends with it: run Cupcake, run Friendly Freddy, Run Kit. |
| **Friendly Freddy** (item) / **Glamrock Freddy** (the lobby NPC) | "Friendly Animatronic", "Permanent Glamrock", "figure" | The placeable helper; old products keep their dashboard names. |
| **Second Shift** = revive (self); **Team Revive**; **Golden Freddy revive** = revive as animatronic | "revive normal" | The three revive products. |
| **Van terminal** | "SUPPLY.EXE red panel", "VAN-OS", "CRT" | The terminal in the van. Classic: SUPPLY.EXE's red ROBUX SHOP panel. Story: the hub van's CRT (VAN-OS look). Both sell run items in their R$ section. |
| **Role pick** | "role shop", "STAFFING", "hire" | The start-of-run card: 3 random roles, pick 1, reroll the 3 for 19 R$ (s4b). |
| **Pure run** | "assisted", "unassisted" | A run with no Robux run item, no paid revive and no legacy power pass. Boards show Pure runs by default (s4 C10). |
| **Legacy item** | "removed", "deleted" | An item taken off sale on launch day. Owners keep it in Classic. Never deleted. |

## s4 The agreed decisions, and how each conflict was settled
Where two plans disagreed, the newer owner decision wins, and where nobody decided, this file picks the option that is fairer, simpler to build and better for retention. Each row says which source loses and why. Rows marked **(Q n)** still need Stark (s9); build with the stated default until he answers.

### Modes, intro, unlocks, release
| # | Topic | Decision | Sources and how settled |
|---|---|---|---|
| C1 | Names | s3 glossary. | Plan Q20 chose Night Shift / Missing / Backstage; PR #7 says "Endless/Backstage". "Endless" collides with Classic's Endless Shift, so Backstage it is until Harry names it (Q2). |
| C2 | First join | **Company intro (14 s, skippable from 2 s) → Lobby → objective "Hit your first quota: play Night 1".** No "Continue the story" card. | Stark 20 Dec (company intro README) overrides the plan's first-join hook and its lobby card (`plan/01` s2, `plan/03-story/04-opening-hook.md`, already noted in PR #55). |
| C3 | Story intro | Sam's walkie scene plays on **new Story save**, in the Story place, before the first drive. | Stark 20 Dec. |
| C4 | Story unlock | **After 1 completed Classic night** (crew met every quota and drove off while you were in the server, dead or alive). Existing players with any completed night are unlocked at once. Locked players can join a friend's Story as a guest. | Stark 20 Dec + company intro s8 defaults (Q23 confirms the defaults). |
| C5 | Backstage unlock | **Default: complete 2 Classic nights or Story Chapter 1, whichever comes first; guests can always join.** Door shows "Coming soon" until the mode exists. | Was TBD. Two routes so neither mode becomes a wall; guests never locked out (co-play is a Roblox ranking signal). (Q22) |
| C5b | Release order | **Launch day (L) = first new mode opens + lobby rework + monetization rework, all together.** Optional early update: the company intro alone, before L (Q3). | Stark 21 Dec ("game stays as is until then") overrides the plan's R1 (hook + lobby + store clean-up shipped before Story, `plan/06` Phase 1, `plan/16` s3a). The intro alone touches no shop and fixes the first-10-seconds drop, so it can go early if Stark wants. |
| C5c | Where it is built | Story in its own place in the live universe (99397693698781), dev-gated by `StoryGate`; maps copied, not Packages. New lobby and company intro built as self-contained models inside the Story place, moved into the Lobby on L. | Stark 20 Dec overrides the plan's private dev copy (`plan/11`); plan Q45 is answered by this. |

### Monetization (base: Stark's 21 Dec decisions in PR #7 s1)
| # | Topic | Decision | Sources and how settled |
|---|---|---|---|
| C6 | Power items in new modes | **Retired on L (off sale, never deleted). Owners keep them in Classic only:** Temu Flashlight, Infinite Taser, Taser Turret pass, Cupcake Companion, Permanent Glamrock Freddy, Bigger Backpack, Motion Radar, the whole GLAMROCK.EXE shop, and the STAFFING role shop (roles themselves stay as a start-of-run pick, s4b). **Plus, recommended:** each legacy power-pass owner gets a **cosmetic "Founder" version in the new modes** (Temu flashlight *skin*, turret *paint* for the Story turret upgrade, a Glamrock Freddy plush or nametag), and a Founder title. | **Conflict:** Brady 20 Dec (plan Q27, `plan/04-systems/04` s3, `plan/13` s3) said every Robux item works in every mode with caps. Stark 21 Dec said power items are Classic only. **Stark's is newer and matches "pay to start, never pay to win" better** (pay-to-win is the top player complaint in the research, `plan/12` s2c). The Founder cosmetics keep Brady's other rule ("no purchase should feel wasted") without selling power. (Q1, Q16) |
| C7 | Cupcake | **Run Cupcake 15 R$** (whole Classic night / Story visit / Backstage run). **Free path per mode:** one-use cupcake for **CR in Classic (250 CR, was 1,000)**, for **Story cash in Story ($35)**, for run money in Backstage (Harry). VIP keeps **1 free cupcake use per run in every mode**. | Stark's model + PR #7 s3c. **Conflict:** PR #7 prices the free path in CR everywhere; Brady's money rule says CR is only spent in Lobby and Classic. Using each mode's own money keeps both rules. 1,000 CR vs 15 R$ is upside down (PR #7 s7.1). (Q6, Q15) |
| C8 | Friendly Freddy | **Run Friendly Freddy 39 R$** (place once per run, stays the run, one per server). **Free path:** one-use (one Classic night segment / one Story visit) for **600 CR / $80**. | Stark: Robux whole-run; PR #7 adds the credits one-use. A free path keeps it a helper, not a paywall. (Q6) |
| C9 | Where run items are sold | **Only the van terminal's R$ section** (Classic SUPPLY.EXE red panel; Story hub CRT), never the lobby. The lobby SHOP.EXE sells passes, cosmetics, packs, CR packs and revive tokens. | Stark 21 Dec overrides the plan's VAN-OS "R$ tab only links to lobby cards" (`plan/09` s4/s7). |
| C10 | Boards | **One "Pure run" flag** set by any Robux run item, any paid revive or any legacy power pass. Boards show Pure runs by default, toggle for all. | Merges Brady's "Pure run" (`plan/13` rule 4) and PR #7's "assisted" (s5, s8.6): same idea, one flag. (Q17) |
| C11 | Revives | Keep **Second Shift 25, Team Revive 75/40/55, Golden Freddy revive 149** in every mode. **One cap rule for the new modes: 3 paid revives per player per run in Story and Backstage** (Team Revive spends 1 per revived player); Classic unchanged. **Revive tokens:** the **Revive Pack (5 for 99 R$)** banks up to 5 per account, usable in any mode. Golden Freddy is hidden in the Story chase, the Ch7 escape and solo play. Story always offers the free respawn-at-van / restart-from-checkpoint. | Brady 20 Dec: Backstage 3 per player (his rule); PR #7 suggested 2 self + 1 team for Story. One number for both new modes is simpler to explain and build (`RunState.revives[userId]`). (Q10, Q11) |
| C12 | Run definition | Classic = one night. Story = **one location visit**: starts on arrival, ends on drive-off or leaving to the lobby; a restart from checkpoint does **not** end it. Backstage = one run. **Disconnect and rejoin the same server within the run keeps the item.** No refunds when a run ends (say so on the button). | PR #7 Q3 default + the restart and rejoin edge cases nobody covered. (Q9) |
| C13 | Taser Turret | Becomes a **Story upgrade "Van Turret" ($450 Story cash)** that guards the parked van and the lot only, never inside a location (Brady's Story rule for the turret), and a Backstage upgrade if Harry wants it. Classic: owners only. | Stark 21 Dec + Brady's lot-only rule. The plan's Story upgrade list (`plan/04-systems/03` s3) has no turret yet: add it there. (Q14) |
| C14 | Taser charges, radar, backpack, battery | Retire **+1/+3 Taser Charge**, **Bigger Backpack**, **Motion Radar** (and Battery Pack if it is a Robux item). Taser charges become a supply: CR in Classic SUPPLY.EXE, **$40 Story cash** on the VAN-OS shelf. The Story **Van Radar** and **Bigger Bag** upgrades are the free versions. | Stark's "all others go" + PR #7 Q5. Brady's caps (Backpack +3, Radar I) are no longer needed because the passes leave the new modes. (Q13) |
| C15 | Credit packs | **Keep** Pocket Change 29 / Paycheck 99 / Overtime 299. | Brady and PR #7 both recommend keeping; Stark's list did not name them. CR only buys cosmetics and helpers with a free path, so packs are not power. (Q5) |
| C16 | Skip timers, role shop, reroll | **Retire** Skip Next / Skip All and the STAFFING shop on L. **Roles stay as a start-of-run pick** with a **19 R$ reroll** (s4b); the Role Reroll product (3741838509) is repriced 199 → 19 and moved to the pick card. | Stark 21 Dec 06:18 UTC (roles pop up at the start of each night and run, reroll for 19 R$) replaces his earlier "role selection removed" and Brady's Role Reroll price test (`plan/13` s3, M-07). |
| C17 | Onboarding without the role shop | The free first hire goes (there is nothing to hire). A player's **first-ever night skips the pick and starts as Guard** (the free role), with a line "Pick your own role from your next shift", so a new player gets the tutorial tape, not a menu. The **+250 CR onboarding bonus** moves to the **first completed night** ("First paycheck" on the results screen, next to "STORY UNLOCKED"). `LobbyGuide` leads to the Night 1 elevator, then (after a night) to Sam's van. | The company intro README s6.1 mentioned "free first role after the first night" and PR #7 s7.11 flagged the onboarding dependency; both settled here. (Q18) |
| C18 | Banked one-uses | Saved Friendly figures, `CupcakeCharges_v1` charges, banked taser charges and revive tokens **each work once, in any mode** (a cupcake charge or figure becomes one run's item). | PR #7 class E default, answers Stark's "only one use across modes" idea. (Q12) |
| C19 | Codes | `FRIENDLY` → one Friendly Freddy run ticket; `GLAMROCK` → one cupcake ticket; `NIGHT4` and others unchanged. New per-creator codes give 100-300 CR. | PR #7 Q15 + `plan/14` s7. (Q21) |
| C20 | GLAMROCK booth, tip jar, lobby jumpscare | Glamrock Freddy stays as a **lobby mascot without a shop** (he greets, points new players to Night 1 and later to Sam's van). Tip jar and the lobby jumpscare button stay. | PR #7 Q11, Q13. (Q19) |
| C21 | New paid items at L | **Run Kit 49 R$** (run Cupcake + run Friendly Freddy, saves 5), **Role Reroll 19 R$** (repriced, s4b), **Revive Pack 99**, **Act 1 Supporter Pack 249** (cosmetics, title, 500 CR, like the Night 4 pack), **Complete Uniform Set 249**, a first batch of Story cosmetics (van paint set 99, walkie skins 39, notebook covers 25-49, flashlight skins 49). **Later:** Rookie Pack 99 (shown only after a first cleared night), Golden Freddy x3 349, season pass "Case Files" 399 after Act 1, extra save slots. **Not now:** Double Pay, private servers, subscription. | Merges PR #7 s3c and s6 with Brady's `plan/13` s4/s6 and `plan/14` s2-s6. Double Pay only if credit packs go. (Q8, Q11, Q26, Q27) |
| C22 | Never sold | Story cash, clues, hints, chapter access, skips, leaderboard rank, random boxes, anything inside the Story chase or Ch7 escape that skips them. | Both plans agree. |
| C23 | Purchase rules | No Robux prompt in a player's first session except the death-screen revives and shops the player opens; at most one prompt per 20 s; none in cutscenes or chases; only offer what can be delivered (`canDeliver` on prompt and receipt); idempotent receipts; retired products keep their `ProcessReceipt` handler 60+ days; retired passes get "Classic nights only, no longer on sale" descriptions. **The role reroll is a paid random item** (s4b): odds shown before buying, `PolicyService` check. | Both plans agree (PR #7 s7, `plan/13` s1, `plan/14` s8). |
| C24 | Selling inside the Story place | Allowed: Roblox's 29 May 2026 change stopped selling passes/products **from other games**; the Story place is in the same universe (10775635031), so it is the same game. **Verify once with a test purchase in the Story place before L.** | PR #7 Q16 answered by research (s7 sources). |

### Items and cosmetics across modes
| # | Topic | Decision |
|---|---|---|
| C25 | Cosmetics | Every cosmetic pass works in every mode, forever (flashlight colours and skins, Freddle Buddy, plush, uniforms, titles, emotes, VIP crown). New modes read ownership the live way (`Monetization.owns`, `Pass_<key>` attributes); no second list. |
| C26 | Money pots | Three pots, never mixed: CR (Lobby/Classic), Story cash (one save), run money (one Backstage run). Robux items are the only purchases that cross modes. Story pays CR only as rewards (150 CR per first chapter clear, +500 at Act 1 end) through the CR ledger. (Brady's rule, unchanged.) |
| C27 | Item list in Story | **Items show in the left-side scroll list, like the live nights** (`CombatClient` inventory). Run items, Story supplies and banked tickets plug in as rows; the cupcake shows as a status chip. | Stark 21 Dec overrides the plan's bottom-right bag row (`plan/09` s6). |
| C28 | Story items | Story supplies and upgrades live in the save; a guest's bag empties into the host's van when they leave. Nothing bought in Story leaves the save. |

## s4b Roles: a start-of-run pick instead of a shop (Stark, 21 Dec 2026)
**Stark's decision (21 Dec, 01:18 ET):** no role shop. When a night starts, every player gets a card with **3 random roles** and picks one for that night; anyone can **reroll their 3 choices for about 19 R$**. The same happens at the start of every run in Harry's mode. Everyone gets their own random 3.

**What exists today (live notes, `STATE.md` 5-7 Dec, `CHANGELOG.md` 6 Dec):** 11 roles in `ReplicatedStorage.ShopCatalog.Roles`: guard (free); mechanic, janitor, electrician, runner (common); medic, scavenger, technician (rare); manager, chief (epic); veteran (legendary). Rarity weights 10 / 5 / 2 / 0.6. Each player gets 3 from `RoleStock(slot, userId, rerolls)`, 1 free reroll a UTC day, then the Role Reroll product (199 R$, id 3741838509). Roles are bought with CR at FAZBEAR STAFFING and shown on the FAZ-OS name tag. **The perks are text only: no night applies them yet.** So the pick needs real perks built into Nights 1-4 (a Classic gameplay change: claim it, and Jason's OK).

**Default design (build with these until Stark answers Q18):**
| Rule | Default | Why |
|---|---|---|
| When | The pick card shows **while the van arrival film plays** (about 10-15 s), so it adds no waiting. 20 s limit; no choice = a random one of your 3. Rerolls only inside that window. | Nobody holds the crew; matches how draft picks work in co-op roguelikes. |
| First-ever night | No card: you start as **Guard**; the card appears from your second night. | The first night already has the tutorial tape (C17). |
| Free reroll | **1 free reroll per player per day** (today's rule), then 19 R$ each, **at most 3 paid rerolls per pick**. | Keeps a free path; caps how much a kid can spend chasing a role. |
| Late receipt | A reroll bought as the window closes becomes a **banked reroll** used on your next pick (receipts never lost; idempotent). | Roblox can deliver a receipt late. |
| Duplicates | Allowed in v1 (two medics is fine). | Simpler; revisit if crews ask for variety. |
| Power | Roles are **sidegrades**: each perk has a matching small cost (e.g. faster but louder). **Rarity changes the look and how unusual the perk is, not how strong it is.** | Paying to reroll toward a stronger role would be pay-to-win (and a paid gamble); the repo's own design rule says rarity gives looks, not raw power (`roblox/design-principles.md`). |
| Pure run | A paid reroll does **not** break the Pure flag (C10), as long as roles stay sidegrades. | |
| Name tag | Your picked role shows on your FAZ-OS name tag for the run (existing `FazNameTags` colours). | Teammates see the crew's mix at once. |
| Legacy owned roles | Anyone who bought a role with CR gets **that CR refunded on L** plus the role's badge as a **title** (Q32). | Roles are no longer owned, so a refund is the honest fix. |
| Roblox rules | **The reroll is a paid random item.** Roblox's policy covers paid rerolls and shop refreshes. So: an **Odds** button on the card lists all 11 roles with exact percentages for *this* draw (they change as roles are drawn), summing to 100%; call `PolicyService:GetPolicyInfoForPlayerAsync()` and, where `ArePaidRandomItemsRestricted` is true, hide the paid reroll (the free daily reroll stays). Today's 199 R$ Role Reroll already needs this. | Policy: https://create.roblox.com/docs/production/monetization/paid-random-items. PR #7 s7.5 said "no paid random items"; this is now the one exception and must follow the policy. |
| Price | 19 R$ (Stark). About 13 earned R$ per reroll (70%), roughly $0.05-0.07. Revenue comes from volume: every night start is a chance to buy. | |

**Story: recommended no role pick at launch (Q31).** Reasons: a Story visit starts with a cutscene and the hub van, so a pick card would interrupt the story beat; Story's save-wide upgrades (Quiet Shoes, Bigger Bag, Walkie Scanner, Van Radar) already do what several role perks do, so the two would stack or clash; a crew revisits locations often, so picking every visit gets repetitive; guests and hosts change between sessions. Later option, after Act 1: free "crew jobs" chosen once per session in the van hub, no reroll.

**Backstage (Harry's mode, for Harry to accept or change):** roles fit a wave-survival run well (pick once at the run start, like class picks in co-op roguelikes). Suggested contract: the same pick card, same 3-from-the-pool draw, same 19 R$ reroll product (products are universe-wide, so one product serves every mode), same free daily reroll counter (shared across modes, so it stays 1 a day); rerolls only before wave 1; Harry writes Backstage-specific perks (builder, medic, scavenger fit naturally) in a per-mode perk table `RoleKit[mode][roleId]`, so one role id means one thing per mode; the role shows on the run's results and on Backstage boards. Questions for Harry: which roles exist in Backstage, and can a role change between runs inside one session (yes, every run is a new pick).

**PR #7 changes this causes** (sent to the monetization thread): s3b no longer retires Role Reroll (it is repriced 19 and moves to the pick card); s3a/s5 gain a role-pick row per mode; s7.5 gets the paid-random-item exception; s7.11's onboarding answer is C17 here; legacy owned roles get a CR refund (class D/E note).

## s5 Release order and dependencies
```
NOW (Phase 0)                     STORY BUILD (dev-gated)                LAUNCH DAY (L)                 AFTER L
 decisions (s9) ──┐                Story S3: walkie intro, 3 slots ──┐    Story place opens (STORY_OPEN)   weekly/biweekly chapters
 Jason signs off ─┤                Ch1 fixes, Ch2..Chn ──────────────┤    Lobby rework published           Story cosmetics, Wardrobe
 art sheets ──────┤                Story inventory (left list) ──────┤    unlock table live                Rookie Pack, price tuning
                  ├─► [optional]   RunItems table, mode guard, ──────┼──► monetization flip (retire/new)   Act 1 done → season pass
                  │   company      revive cap, Pure flag              │    codes remapped                   Backstage launch + unlock
                  │   intro early  van terminal R$ section            │    Act 1 Supporter Pack             private servers / sub (later)
                  │   (Q3)         new lobby + PLAY.EXE in Story place┘
                  └──────────────► company intro built (Kessler, office set)
```
**Order on launch day** (from PR #7 s11, kept): publish Story place → Lobby → Nights; flip `STORY_OPEN`; set retired items off sale through Open Cloud and re-read each; remap codes; list the Supporter Pack; announce as a Roblox Event.

**Gates before L (all must be true):** Story's launch chapters pass a two-player and a phone test; the company intro and unlock flow pass a fresh-account test; the van terminal R$ section and the run-end expiry are tested with Studio purchase prompts; a real purchase works in the Story place (C24); role perks work in Nights 1-4 and the role pick card passes a phone test with the odds view; MapAudit clean for everything placed; Jason has OK'd prices and the publish.

**Launch scope (Q4):** the trigger "first new mode releases" needs a definition. Default: **Story launches with Chapters 1 and 2** (about 30-40 minutes of story, enough for a second session), then a chapter every 1-2 weeks.

## s6 What each area needs (one line each, with the file that has the detail)
| Area | What ships | Detail |
|---|---|---|
| **Story Mode** | Act 1 of 4: seven chapters on the four live maps plus revisits, a chase and a finale; van hub with GPS, notebook, VAN-OS terminal; 3 save slots; host save shared by the crew; scaling 1-4 players; checkpoints. | `systems/story_mode/`; plan `03-story/`, `04-systems/`, `18-chapter-build-cards.md` |
| **New lobby** | Classic elevators renamed NIGHT SHIFT; Sam's van (MISSING) and the Backstage door on the **west strip, using the space STAFFING frees**; Glamrock Freddy as mascot where his booth stood; PLAY board by spawn; floor glow per mode; locked looks with reasons. | plan `01-modes-and-lobby.md` s1, `09-ui` s1; company intro s6 |
| **Menus and UI** | FAZ-OS look throughout, phone first (844 x 390). Top bar (rank, CR, streak); dock adds MISSING and ARCHIVE, **drops GLAMROCK**; PLAY.EXE (3 mode cards, continue, join friend); zone cards; SHOP.EXE tabs FEATURED / PASSES / COSMETICS / REVIVES / CREDITS / BEAMS, every Robux card with NIGHT SHIFT · MISSING · BACKSTAGE chips (legacy items: only NIGHT SHIFT lit); MISSING.EXE slots; Story HUD; results screens with AGAIN / LOBBY and cross-promo. | plan `09-ui-lobby-and-shop.md`, `13` s6 (minus GLAMROCK, STAFFING, NIGHT SHIFT ITEMS keeps Classic CR items) |
| **Company intro** | Kessler's office, 6 lines, the player's own R15 avatar in the chair, ends on the Night 1 objective; once per account (`seenCompanyIntro`), replay in settings. | `systems/company_intro/README.md` |
| **Unlocks** | `ReplicatedStorage.ModeUnlocks` server-checked: story = 1 night; backstage = 2 nights or Story Ch1 (Q22). Results screen "STORY UNLOCKED" banner + First paycheck. | company intro s6-s7 |
| **Tutorial** | Night 1 tape gets the Kessler caption lines; nothing else changes. | company intro s7 |
| **Van terminal shop** | R$ section lists only items the mode allows from one `ReplicatedStorage.RunItems` table: Run Kit, run Cupcake, run Friendly Freddy, Second Shift, Team Revive, Jumpscare Teammates; the free one-use versions in the mode's own money next to them; Story VAN-OS also sells supplies and upgrades for $. | PR #7 s4, s8; plan `09-ui` s7 |
| **Monetization** | s4 C6-C24; full tables and checklist in PR #7. | `systems/monetization/MONETIZATION_PLAN.md` |
| **Role pick** | Start-of-night (and Backstage run) card: 3 random roles, pick 1, 1 free reroll a day, 19 R$ rerolls with odds shown; real perks coded in Nights 1-4 (claimed Classic task); STAFFING booth removed. | s4b |
| **Carry-over** | s4 C18, C25-C28; PR #7 s4 classes A-E. | PR #7 s4 |

## s7 Gaps nobody has covered yet (and the default fix)
1. **Save data has no single home.** The plan assumes an `Account_v1` ProfileStore, but the live game uses many small DataStores (`StoreOwned_v1`, `Titles_v1`, `TutorialSeen_v1`, `LobbyGuideSeen_v1`, `CupcakeCharges_v1`...). **Default:** don't migrate live stores. Add one new store `Account_v1` (ProfileStore, readable from Lobby, Nights and Story) for the new keys only: `seenCompanyIntro`, `nightsCompleted` (seeded from existing night stats), `modeUnlocks`, `reviveTokens` (max 5), `founderGranted`, `firstPaycheckPaid`. Story saves stay `StorySave_v1` (dev: `StorySave_dev_v1`). Run items are **not saved**; they live on the server keyed by `runId`.
2. **CR ledger in the Story place.** `CreditGrant` exists only in the Lobby (plan audit F12). The Story place needs a `StoryCreditGrant` that writes the same `CreditGrants_v1` receipts.
3. **Roles have no working perks yet.** The new pick (s4b) only matters once Nights 1-4 apply perks, so a perk pass (one `RoleKit` table, sidegrade perks, tested per night including Night 4's different kit) is a real Classic build task before L. Also check what reads `StoreOwned_v1.freeRole`, the `FreeRole` attribute and owned roles, and the MILESTONES/tips text in `LobbyComputer` that mentions STAFFING.
4. **GLAMROCK.EXE removal side effects.** The dock icon, the `LobbyComputer` hook (u105), `GlamrockCatalog`, `CupcakeShop` remotes and the u104-u107 pedestal/disco set. Keep the scripts that grant owners in Classic; remove only the shop UI and catalog listing.
5. **Analytics are split across three lists** (company intro s4, plan `05-technical` s9 and `14` s8, PR #7 s12). **One list to build** (names final): onboarding `intro_start`, `intro_skip(at_s)`, `intro_end`, `first_objective_shown`, `first_night_queued`, `first_night_completed`, `story_unlocked`; modes `mode_start(mode, partySize)`, `mode_end(mode, minutes, result)`; Story `story_start(slot,new)`, `chapter_start/end`, `clue_found`, `hint_shown`, `death`; money `shop_open(tab,mode)`, `shop_view(item)`, `prompt_shown(item,mode,price)`, `purchase(item,mode,price)`, `revive_prompt_shown(mode,kind)`, `revive_purchased(mode,kind,tokenUsed)`, `run_item_expired(item,mode,used)`. Review weekly.
6. **Retention loop at L is thin.** Story chapters are the main return reason, but Classic players who never try Story get nothing new. **Default:** at L ship the daily streak across all modes (it exists), "Mode of the week" (1.5x CR, rotating) and a weekly Rotating Wardrobe for CR; season pass after Act 1. All are small scripts (plan `16` s3).
7. **Legacy owners need to see their items.** LOCKER.EXE shows legacy passes as "OWNED · Night Shift only" so nobody thinks they lost them, plus the Founder cosmetic (C6).
8. **Taser in Story.** Story copies Night 4's player kit; confirm the taser is in it and that Story sells charges ($40, C14). Sam is not a company employee, so the taser needs a small story reason (for example, it was already in the van).
9. **Phone layout of the van terminal R$ section** and the item list with extra rows (u136 mobile rules).
10. **Accessibility outside Story.** The plan's Story rules (subtitles, reduce flashing, camera sway, colour-plus-icon) should also cover the company intro, Classic jumpscares and the shop (price buttons readable without colour).
11. **Maturity questionnaire** must be re-answered when Story launches (missing child, a copied face, scary scenes).
12. **Night 1 bounce after the intro.** The intro ends on "play Night 1", but a solo new player may sit in an empty elevator. **Default:** the Night 1 elevator starts solo after 10 s if nobody joins (check what `QueueService` does today).
13. **Classic live updates before L** should not add new power passes or products (they would be retired on day one). One line in `MESSAGES.md`.
14. **Founder grant timing:** grant Founder cosmetics and title on L to anyone who owned a retired power pass before L (checked once per player on join), not to later buyers (they can't buy anyway).
15. **Dashboard numbers are still missing** (plan Q41, PR #7 Q4): CR earned per Classic night, revenue by item, D1/D7, session length. Credit prices in C7/C8 are guesses until then.

## s8 How this compares with successful Roblox horror and co-op games
Research sources: the plan's `12-research` (DOORS, Pressure, Forsaken, 99 Nights, Dead Rails, Roblox discovery docs, GameAnalytics benchmarks) and PR #7 s9, plus the Roblox cross-game sales change (s10).
| What the best games do | Where we stand | Change made or recommended |
|---|---|---|
| A **pre-run shop** with soft currency, and a run boost or helper for Robux (DOORS) | Van terminal with run items and free one-uses | Matches. Price the free path so it is really used (C7, C8). |
| **Revives are the main gameplay product**, bundled or tokenised (DOORS bundles, Pressure tokens) | Revives are our top sellers | Revive Pack tokens + one clear cap (C11), "Name saved the crew" recognition (plan `14` s2). |
| **No pay-to-win**; newest content earned (Forsaken); aggressive passes early linked to collapse | Many power passes today | Power retired from sale, Founder cosmetics for owners (C6), no first-session prompts (C23). |
| **Weekly or bi-weekly updates**, a pre-release "update party" (99 Nights) | Story built chapter by chapter | Launch with Ch1-2, then a chapter every 1-2 weeks; weekly small rhythm (s7.6). |
| **First 3 minutes decide the bounce** (Roblox's own signal) | Players leave in 10 s today | 14 s company intro, then one clear objective; consider shipping it early (Q3). |
| **Co-play and friends** drive ranking and spend | Party queues exist | Guests can join locked modes (C4, C5); Join friend; invite reward later. |
| **Clip moments** for creators (Dead Rails) | Golden Freddy, chase, reveal | Keep Golden Freddy fun and visible (price test after L, plan `14` s3). |
| **Draft picks at run start** (class or perk picks in co-op roguelikes) give each run a different feel and give friends something to plan together | Roles exist but do nothing in the nights | Start-of-run role pick (s4b) with sidegrade perks; the paid reroll follows Roblox's paid-random-item rules. |
| **Cosmetic depth and packs per release** | Night 4 Supporter Pack exists | One Supporter Pack per act, van/walkie/notebook cosmetics (C21). |

## s9 Questions for Stark (decisions only you can make)
Merged and de-duplicated with PR #7 s12 (its Q1-Q16) and the still-open rows of Brady's plan (Q41-Q51). Each has a recommendation; "yes to all recommendations" is a valid answer. Answers go in the Answer column with the date.

| # | Question | Recommendation | Merges | Answer |
|---|---|---|---|---|
| 1 | Your 21 Dec rule (power items Classic only) contradicts Brady's 20 Dec answer (every Robux item works in every mode, with caps). Does yours win, and may I add a note to Brady's plan saying so? | **Yes, yours wins; add the note.** | plan Q27, Q42 | |
| 2 | The other repo lists your GitHub account as "Harry". Are you the one designing Backstage? And is its name "Endless" (you keep calling it that) or Backstage? | If you are, I put its questions on one sheet next. If the name is Endless, retire Classic's old "Endless Shift" boards first. | plan Q20, Harry's 16 | |
| 3 | Ship the company intro as its own update before Story launches (it only touches first join), or hold it for launch day? | **Ship it early**: it fixes the first-10-seconds drop now. | plan Q8 (changed) | |
| 4 | What counts as "the first new mode releases" (the trigger for the lobby and shop rework)? | **Story with Chapters 1 and 2**, then a chapter every 1-2 weeks. | — | |
| 5 | Keep the credit packs (29 / 99 / 299)? | **Keep.** | PR7 Q1 | |
| 6 | Free paths for run items: one-use cupcake 250 CR in Classic / $35 in Story; one-use Friendly Freddy 600 CR / $80. OK, including paying in Story cash inside Story? | **Yes** (prices tuned once we have CR-per-night data). | PR7 Q4 | |
| 7 | Should Friendly Freddy have a free path at all (you only named the 39 R$ version)? | **Yes**, so it is a helper, not a paywall. | PR7 s3c | |
| 8 | Run Kit bundle (Cupcake + Friendly Freddy, 49 R$)? Double Pay boost? | **Run Kit yes; Double Pay no** while credit packs stay. | PR7 Q12, s3c | |
| 9 | Run = one night / one Story location visit / one Backstage run; a Story restart doesn't end it; rejoining the same server keeps it. OK? | **Yes.** | PR7 Q3 | |
| 10 | Revive cap in the new modes: 3 paid revives per player per run in Story and Backstage (Team Revive uses 1 per revived player); Classic unchanged. OK? | **Yes** (one number everywhere). | PR7 Q6, plan Backstage cap | |
| 11 | Revive Pack (5 tokens, 99 R$, bank max 5) at launch; Golden Freddy x3 (349) and a Golden Freddy price test after the first month? | **Revive Pack at launch; the other two later.** | plan Q49 | |
| 12 | Banked one-uses (saved figures, cupcake charges, taser charges, revive tokens): work once in any mode? | **Yes.** | PR7 Q2 | |
| 13 | Retire Bigger Backpack, Motion Radar, taser charge products (and Battery Pack if it's Robux) with the others? Taser charges become a $40 / CR supply. | **Yes.** | PR7 Q5, plan Q47 | |
| 14 | Taser Turret as a Story upgrade "Van Turret" for $450 that guards the van and lot only; Classic stays owners-only. OK? | **Yes.** | PR7 Q10 | |
| 15 | Keep VIP's free cupcake use per run, in every mode? | **Keep.** | PR7 Q9 | |
| 16 | Thank legacy power-pass owners with a Founder title, a cosmetic version in the new modes, and some CR? | **Yes** (title + cosmetic + 500 CR). | PR7 Q8 | |
| 17 | One "Pure run" flag (any Robux run item, paid revive or legacy power pass) and boards show Pure runs by default? | **Yes.** | PR7 Q7, plan Q50 part | |
| 18 | Role pick details: pick during the arrival film (20 s, random if no choice); first-ever night is Guard with no card; 1 free reroll a day then 19 R$, at most 3 paid per pick; duplicates allowed; roles are sidegrades (rarity = look, not strength); odds button and PolicyService check; +250 CR "First paycheck" after the first night. OK? | **Yes to all.** | your 21 Dec roles message, PR7 s7.11 | |
| 19 | Keep Glamrock Freddy as a lobby mascot with no shop, the tip jar, and the lobby jumpscare button? | **Keep all three.** | PR7 Q11, Q13 | |
| 20 | Lobby layout: Sam's van and the Backstage door where STAFFING stood (west strip), Glamrock mascot where his booth was. OK? | **Yes.** | — | |
| 21 | Codes: FRIENDLY → Friendly Freddy ticket, GLAMROCK → cupcake ticket, new 100-300 CR codes per creator video? | **Yes.** | PR7 Q15 | |
| 22 | Backstage unlock: 2 Classic nights or Story Chapter 1, whichever first; guests can always join? | **Yes.** | company intro s6.4 | |
| 23 | Confirm the company intro defaults: a "night" counts if your crew met every quota and drove off (dead or alive); any night counts; guests can join Story before unlocking; existing players are unlocked at once; boss Mr. D. Kessler; company Fazbear Asset Recovery. | **Yes to all.** | company intro s8 | |
| 24 | If a new player is alone in the Night 1 elevator, start solo after 10 s? | **Yes.** | gap s7.12 | |
| 25 | At launch also ship "Mode of the week" (1.5x CR), a weekly Rotating Wardrobe for CR, and the daily streak across modes? | **Yes** (small scripts, big retention value). | plan `16` s3 | |
| 26 | Launch items: Act 1 Supporter Pack 249, Complete Uniform Set 249, a few Story cosmetics (van paint, walkie skins, notebook covers); Rookie Pack 99 after first cleared night a few weeks later? | **Yes** (I'll write the art sheet prompt for the icons). | PR7 s6, plan Q50 part | |
| 27 | Season pass "Case Files" (399) after Act 1 is complete; private servers and a subscription wait? | **Yes.** | PR7 Q14, plan Q48, Q51 | |
| 28 | Paid side stories ("Cases") after the saga, or always free? | **Free for now**, decide after Act 1. | plan Q43 | |
| 29 | Who sends Jason the plan and prices for his OK (needed 14 days before launch)? | **I write a one-page summary; you send it.** | PR7 s11, plan Q50 | |
| 30 | Can you or Jason get the Creator Dashboard numbers (CR earned per night, revenue by item, D1/D7, session length)? Credit prices depend on them. | **Ask Jason this week.** | plan Q41, PR7 Q4 | |

| 31 | Roles in Story too, or only nights and Backstage? | **Not in Story at launch** (s4b: clashes with upgrades and cutscenes); maybe free "crew jobs" after Act 1. | — | |
| 32 | Players who bought roles with CR: refund the CR on launch day and give the role as a title? | **Yes.** | — | |

## s10 Sources checked for this file
- Roblox cross-game sales change (passes/products sold only in their own game from 29 May 2026): https://piunikaweb.com/2026/05/05/roblox-disable-gamepasses-sales-players-furious/ (news report; verify with a test purchase, C24).
- Roblox paid random items policy (paid rerolls and shop refreshes count; odds and PolicyService required): https://create.roblox.com/docs/production/monetization/paid-random-items
- Everything else: the repos listed in s1 (read 21 Dec 2026: fnaf-company main at 12f10df + PR #7; the-awakening main at 277ae3c + PR #55).

## Log
### 2026-12-21 | Stark's Claude (rework master plan thread)
First version: read fnaf-company (main, PR #7, `systems/story_mode/`, `systems/company_intro/`, STATE, CLAIMS, MESSAGES, CHANGELOG) and the-awakening `games/fnaf-company/plan/` (all files, PR #54 merged, PR #55 open). Wrote the index, glossary, 28 decision rows with the conflicts settled, release order, 15 gaps, the comparison and 30 questions. Nothing built.

### 2026-12-21 01:40 ET | Stark's Claude (rework master plan thread)
Stark changed roles: no shop; 3 random roles to pick from at the start of every night and Backstage run, reroll for 19 R$. New s4b (current roles, default pick design, Roblox paid-random-item rules, Story recommendation, Backstage contract, PR #7 changes); C6, C16, C17, C21, C23, glossary, s6, gap 3, s8 updated; Q2 and Q18 rewritten, Q31-Q32 added. Nothing built.

# FNAF Company rework: master plan (start here)

Written 21 Dec 2026 (ET) by Stark's Claude (rework master plan thread), asked by Stark (reesesbowls). **Docs only: nothing in Studio or the live game was changed.**

This is the one page that ties the rework together. It links every sub-plan, states the single agreed decision for each topic, gives the release order and who owns what, settles the places where the plans disagree, lists the gaps, and holds the open questions in one numbered list (s9). If a sub-plan disagrees with this file, this file wins until Stark or quindejason says otherwise; then update this file the same session.

**Authority order:** quindejason (owner, approves every publish and every price) and Stark's newest words in the project > this file > the sub-plans below > older notes (`STATE.md`, `GAME_GUIDE.md`). Brady's answers in his plan still stand wherever this file does not override them (s4 lists every override and why).

---

## s0 The rework in one paragraph
FNAF Company keeps its Classic game (the four nights, called **Night Shift** in the new lobby) and adds two modes: **Story ("Missing")**, a co-op detective-horror campaign in four acts built in its own place, and **Backstage**, Harry's endless backrooms survival mode (not designed yet). New players get a 14 s **company intro** in their boss's office, then a lobby that points them at Night 1. Finishing one Classic night unlocks Story. On the day the first new mode launches, the lobby is rebuilt for three modes and the **shop is reworked**: cosmetics, revives and prank items stay everywhere; power items leave the store (owners keep them in Classic); the cupcake and Friendly Freddy become **run items** bought at the van terminal; Glamrock Freddy becomes the walk-up Robux shop; the role shop goes and **every player picks 1 of 3 random roles at the start of each night and each Backstage run** (reroll 19 R$). Until that launch day the live game stays exactly as it is.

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
| **Stark** (the project's display name on the `reesesbowls` account) | Rework lead in this project: Story, lobby, intro, unlocks and monetization decisions (with Jason's OK to publish). **On 21 Dec the person typing was Brady, on Harry's account**, so treat that day's decisions as Brady's. | s9c |
| **Brady (bradyf81) and his Claude** | Wrote the Story plan and the research; made the 21 Dec decisions in this file (via Harry's account). Story canon and chapter questions are his. | — |
| **Harry** (`reesesbowls`) | Designs Backstage (the backrooms mode): name, look of its lobby host area, rules, run money, how run items, roles and revives plug in (s4b, PR #7 s8, plan `02`). | His mode's questions |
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
| C5 | Backstage unlock | **2 Classic nights or Story Chapter 1, whichever comes first; guests can always join.** Until the mode exists its lobby area is barricaded (C29). | Answered yes 21 Dec. |
| C5b | Release order | **Company intro ships ASAP** as its own update (Stark, 21 Dec). **Story launch = Chapters 1 and 2 + the new lobby + the monetization rework, together** (Stark's own proposal, 21 Dec); then a new chapter as each one is ready (target: every few days if chapters are built ahead, never longer than 2 weeks). **Story launches without Backstage**; the Backstage area is barricaded (C29). | Stark 21 Dec overrides the plan's R1 (hook + lobby shipped before Story). Why not wait for all of Act 1: about 35-45 Studio sessions of work (plan `06`), and players reward a steady release stack (`plan/12` s2b). **Keep one finished chapter in the bank** before launch so the cadence holds. |
| C5c | Where it is built | Story in its own place in the live universe (99397693698781), dev-gated by `StoryGate`; maps copied, not Packages. New lobby and company intro built as self-contained models inside the Story place, moved into the Lobby on L. | Stark 20 Dec overrides the plan's private dev copy (`plan/11`); plan Q45 is answered by this. |

### Monetization (base: Stark's 21 Dec decisions in PR #7 s1)
| # | Topic | Decision | Sources and how settled |
|---|---|---|---|
| C6 | Power items in new modes | **Retired on L (off sale, never deleted). Owners keep them in Classic only:** Temu Flashlight, Infinite Taser, Taser Turret pass, Cupcake Companion, Permanent Glamrock Freddy, Bigger Backpack, Motion Radar, the whole GLAMROCK.EXE shop, and the STAFFING role shop (roles themselves stay as a start-of-run pick, s4b). **Plus, recommended:** each legacy power-pass owner gets a **cosmetic "Founder" version in the new modes** (Temu flashlight *skin*, turret *paint* for the Story turret upgrade, a Glamrock Freddy plush or nametag), and a Founder title. | **Conflict:** Brady 20 Dec (plan Q27, `plan/04-systems/04` s3, `plan/13` s3) said every Robux item works in every mode with caps. Stark 21 Dec said power items are Classic only. **Stark's is newer and matches "pay to start, never pay to win" better** (pay-to-win is the top player complaint in the research, `plan/12` s2c). The Founder cosmetics keep Brady's other rule ("no purchase should feel wasted") without selling power. (Q1, Q16) |
| C7 | Cupcake | **Run Cupcake 15 R$** (whole Classic night / Story visit / Backstage run). **Free path:** one-use cupcake for **250 CR in Classic** (was 1,000) and **$35 Story cash in Story**; Backstage per Harry. VIP keeps **1 free cupcake use per run in every mode**. | Stark's model; answered 21 Dec ("yes to everything else"). 1,000 CR vs 15 R$ was upside down (PR #7 s7.1). |
| C8 | Friendly Freddy | **Robux only: 39 R$ for one run in any mode** (one Classic night, one Story visit, one Backstage run); place once, stays the run, one per server. **No credit or cash version.** Free ways to get one: the existing `FRIENDLY` code, and **a free Friendly Freddy found somewhere in Story** (a hidden pickup, once per save, placement for the Story thread to choose). | Stark 21 Dec, overrides PR #7's credits one-use. |
| C9 | Where things are sold | **Run items (cupcake, Friendly Freddy) only at the van terminal's R$ section** (Classic SUPPLY.EXE red panel; Story hub CRT): they belong to a run, so they can't be bought in the lobby. **Everything else Robux** (passes, cosmetics, packs, CR packs, Revive Pack) is in the lobby: in the FAZ-OS SHOP.EXE **and at Glamrock Freddy, who becomes the walk-up Robux shop** (C20). | Stark 21 Dec (run items at the van terminal; Glamrock holds the whole Robux shop). |
| C10 | Boards | **Leaderboards get reworked to show what matters now** (Stark, 21 Dec; default board list in s4c). One **"Pure run" flag** (any Robux run item, paid revive or legacy power pass) on run boards; boards show Pure runs by default, toggle for all. | Merges Brady's "Pure run" (`plan/13` rule 4) and PR #7's "assisted"; answered yes 21 Dec. |
| C11 | Revives | Keep **Second Shift 25, Team Revive 75/40/55, Golden Freddy revive 149** in every mode. **One cap rule for the new modes: 3 paid revives per player per run in Story and Backstage** (Team Revive spends 1 per revived player); Classic unchanged. **Revive tokens:** the **Revive Pack (5 for 99 R$)** banks up to 5 per account, usable in any mode. Golden Freddy is hidden in the Story chase, the Ch7 escape and solo play. Story always offers the free respawn-at-van / restart-from-checkpoint. | Brady 20 Dec: Backstage 3 per player (his rule); PR #7 suggested 2 self + 1 team for Story. One number for both new modes is simpler to explain and build (`RunState.revives[userId]`). (Q10, Q11) |
| C12 | Run definition | Classic = one night. Story = **one location visit**: starts on arrival, ends on drive-off or leaving to the lobby; a restart from checkpoint does **not** end it. Backstage = one run. **Disconnect and rejoin the same server within the run keeps the item.** No refunds when a run ends (say so on the button). | PR #7 Q3 default + the restart and rejoin edge cases nobody covered. (Q9) |
| C13 | Taser Turret | Becomes a **Story upgrade "Van Turret" ($450 Story cash)** that guards the parked van and the lot only, never inside a location (Brady's Story rule for the turret), and a Backstage upgrade if Harry wants it. Classic: owners only. | Stark 21 Dec + Brady's lot-only rule. The plan's Story upgrade list (`plan/04-systems/03` s3) has no turret yet: add it there. (Q14) |
| C14 | Taser charges, radar, backpack, battery | **Taser charges work like ammo** (Stark, 21 Dec): the taser **never recharges by itself** in Classic or Story; it only fires while it has charges. **Each Classic run (night) starts with 1 free charge;** more are bought in the run for **CR in Classic** (150 CR each, max 5 held; confirmed 21 Dec) and for **Story cash in Story** ($40 each; confirmed). In Story, charges are items in the save: whatever is left carries to the next visit, nothing refills between visits (a new save starts with 1; confirmed). The **+1/+3 Taser Charge Robux products are retired.** Playtime rewards that give a taser charge stay. **Backstage may have no taser at all** (Harry is thinking guns): his call. **Infinite Taser** owners keep it in Classic only (C6), where it ignores charges as today. **Bigger Backpack retired** (owners keep it in Classic). **Motion Radar** becomes an **in-run item: CR in Classic nights and Backstage, Story cash in Story**; pass owners keep their permanent radar in Classic. Battery Pack: check if it is a Robux item. **All permanent Story items and upgrades are priced high** (about 1.5x the plan's list as a start, tuned in playtests); Van Radar stays the permanent Story radar. | Stark 21 Dec. |
| C15 | Credit packs | **Keep** Pocket Change 29 / Paycheck 99 / Overtime 299. **CR is spent only in Classic and on lobby cosmetics** (plus the CR in-run items above). | Stark 21 Dec. |
| C16 | Skip timers, role shop, reroll | **Retire** Skip Next / Skip All and the STAFFING shop on L. **Roles stay as a start-of-run pick** with a **19 R$ reroll** (s4b); the Role Reroll product (3741838509) is repriced 199 → 19 and moved to the pick card. | Stark 21 Dec 06:18 UTC (roles pop up at the start of each night and run, reroll for 19 R$) replaces his earlier "role selection removed" and Brady's Role Reroll price test (`plan/13` s3, M-07). |
| C17 | Onboarding without the role shop | The free first hire goes (there is nothing to hire). A player's **first-ever night skips the pick and starts as Guard** (the free role), with a line "Pick your own role from your next shift", so a new player gets the tutorial tape, not a menu. The **+250 CR onboarding bonus** moves to the **first completed night** ("First paycheck" on the results screen, next to "STORY UNLOCKED"). `LobbyGuide` leads to the Night 1 elevator, then (after a night) to Sam's van. | The company intro README s6.1 mentioned "free first role after the first night" and PR #7 s7.11 flagged the onboarding dependency; both settled here. (Q18) |
| C18 | Banked one-uses and everything owned today | **Anything a player owns or has saved today works in Classic only** (Stark, 21 Dec): saved Friendly figures, `CupcakeCharges_v1` charges, banked taser charges, revive tokens bought before L, and every retired pass (Infinite Taser, Temu Flashlight, Taser Turret, Cupcake Companion, Permanent Glamrock, Bigger Backpack, Motion Radar pass). Owners keep them for good; they just can't be bought any more. **Exception:** cosmetics (C25) work everywhere, and revive tokens from the new Revive Pack (bought after L) work in any mode. | Stark 21 Dec overrides PR #7's "once in any mode". |
| C19 | Codes | `FRIENDLY` → one Friendly Freddy run ticket; `GLAMROCK` → one cupcake ticket; `MISSING` (was NIGHT4, u241) and others unchanged. New per-creator codes give 100-300 CR. | PR #7 Q15 + `plan/14` s7. (Q21) |
| C20 | Glamrock Freddy, tip jar, lobby jumpscare | **Glamrock Freddy becomes the walk-up Robux shop**: talk to him and the whole lobby Robux shop opens (same catalogue as SHOP.EXE; one list, two doors). The old GLAMROCK.EXE animatronic catalogue (Permanent Glamrock, Friendly figure) is still retired. Tip jar and the lobby jumpscare button stay. | Stark 21 Dec overrides "mascot without a shop". |
| C21 | New paid items at L | **Run Kit 49 R$** (run cupcake + run Friendly Freddy, yes), **Revive Pack 99**, **Role Reroll 19** (s4b), **Act 1 Supporter Pack 99** and **Complete Uniform Set 99** (Stark: both 99; contents in s9b; the three single uniforms go off sale, owners keep them), **VIP stays 199**, a first batch of Story cosmetics (van paint set 99, walkie skins 39, notebook covers 25-49, flashlight skins 49). **VIP must be clearly the best pack** (Stark): at 99 the two packs stay small (see s9b), VIP keeps crown + Color Switcher + Freddle Buddy + Xmas skin + a free cupcake every run, and gets the new Story-update perks first (e.g. an exclusive van paint and walkie skin). **Keep the Night 4 Supporter Pack.** **The lobby FEATURED card / launch pop-up switches from the Night 4 update to the Story update** and advertises Revive Pack, Act 1 Supporter Pack, VIP, run items at the van and Story cosmetics. **Later:** Rookie Pack, Golden Freddy x3, season pass (talk later). **Not now:** Mode of the week (cancelled), Double Pay, private servers, subscription, paid side stories. | Stark 21 Dec. |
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
| C29 | Lobby layout (Stark, 21 Dec) | **Middle:** Classic (Night Shift), **fewer elevators** than today, kept in the middle. **Right side:** the Story host area: **4-5 of the company trucks (the same van model used in Story) parked in a line with rear doors open and ramps down**, like the elevator row. Walking up a ramp works like walking into an elevator: you become the host (or join that truck's crew), the host picks a save slot (MISSING.EXE slot picker) and the usual party countdown runs. **Left side:** the Backstage host area, same idea, **not trucks** (Harry decides the look). **If Story launches first,** the left area is fenced off with construction barriers and tape, a **COMING SOON** sign and a few backrooms teasers (yellow light through a gap, a hum, a drawing). Story must be able to launch without Backstage. |
| C30 | CR cosmetics vs Robux cosmetics (Stark, 21 Dec) | **No overlap, ever:** an item sold for CR is never also sold for Robux, and the reverse. **CR cosmetics are clearly lesser**: plain colourways and simple shapes, no particles, glow, animation or sound; Robux cosmetics get the effects, special materials and animated parts. The **weekly wardrobe** (3 CR cosmetics every Friday) draws only from the CR pool. Check the existing catalogues (`ShopCatalog`, OUTFITTERS, beams) for any item sold both ways and move it to one side before L. |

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

## s4c Leaderboards rework (Stark, 21 Dec: "show off things that are important")
Today's boards (live `STATE.md`): `FastestQuota_N1` / `_N2` (first quota only, Nights 1-2 only), `EndlessBest_N1` / `_N2` (empty since Endless Shift stopped, 8 Dec), weekly scrap `WeeklyScrap_W<week>`, `TimePlayed`, the records board in `LobbyExtras` and the Hall of Fame pedestals (the #1 of each board as a dancing avatar). Several no longer match the game (no Night 3-4, dead Endless boards).
**Default new set** (each a BOARDS.EXE tab; the Hall of Fame shows each tab's #1; run boards show Pure runs by default, C10):
| Board | Mode | Resets | Why |
|---|---|---|---|
| Fastest full clear, per night (N1-N4) and difficulty | Classic | never (seasonal reset optional) | Replaces the first-quota-only boards; covers all four nights |
| Weekly scrap | Classic | weekly | Keep: the weekly reason to come back |
| Nights survived (career) | Classic | never | Rewards regulars, not just speedrunners |
| Most Feared (scares as Golden Freddy) | all | weekly | Shows off the top revive product; clip-friendly |
| Story: Archive pieces found / Act 1 completed (count of players, plus fastest Act 1 completion) | Story | never | Story is a narrative, so collection and completion matter more than speed |
| Longest run | Backstage | never + weekly | Stark: added when Backstage ships |
| Rank / XP | all | never | Shows progression across modes |
Retire from display (never delete the stores): `EndlessBest_N1/N2`, `FastestQuota_N1/N2`. `TimePlayed` keeps feeding daily rewards; no board needed. (Q33 confirms the list.)

## s5 Release order and dependencies
```
RELEASE 1: ASAP                    STORY BUILD (dev-gated, Story place)        STORY LAUNCH DAY (L)              AFTER L
 Company intro (boss's office)     Ch2 (next), Ch3 banked before L ───┐        Story place opens (STORY_OPEN)    a chapter as each is ready
  + first objective "play Night 1"  2-player + phone tests ───────────┤        new lobby (C29) published         (every few days if banked,
  Jason's OK to publish             RunItems table, mode guard, ──────┤        unlock table live                  max 2 weeks apart)
                                    revive cap, Pure flag              ├──────► monetization flip (retire/new)    Story cosmetics, Wardrobe
 Decisions left: s9c               van terminal R$ section            │        roles pick + perks in Nights      Act 1 done -> season pass?
 Jason signs off the plan (T-14)   role perks in Nights 1-4 (Classic) │        leaderboards reworked (s4c)       Backstage launch (Harry),
                                    new lobby built in Story place ────┘        FEATURED card = Story update       its area un-barricaded
```
**Order on launch day** (from PR #7 s11, kept): publish Story place → Lobby → Nights; flip `STORY_OPEN`; set retired items off sale through Open Cloud and re-read each; remap codes; list the Supporter Pack; announce as a Roblox Event.

**Gates before L (all must be true):** Story's launch chapters pass a two-player and a phone test; the company intro and unlock flow pass a fresh-account test; the van terminal R$ section and the run-end expiry are tested with Studio purchase prompts; a real purchase works in the Story place (C24); role perks work in Nights 1-4 and the role pick card passes a phone test with the odds view; MapAudit clean for everything placed; Jason has OK'd prices and the publish.

**Launch scope (decided 21 Dec):** the company intro ships ASAP on its own. **Story launch = Chapters 1 and 2 + new lobby + monetization rework**; Chapter 3 should be finished (banked) before launch, then a chapter as each is ready (every few days if built ahead, at most 2 weeks apart). Backstage launches later; its lobby area stays barricaded until then.

## s6 What each area needs (one line each, with the file that has the detail)
| Area | What ships | Detail |
|---|---|---|
| **Story Mode** | Act 1 of 4: seven chapters on the four live maps plus revisits, a chase and a finale; van hub with GPS, notebook, VAN-OS terminal; 3 save slots; host save shared by the crew; scaling 1-4 players; checkpoints. | `systems/story_mode/`; plan `03-story/`, `04-systems/`, `18-chapter-build-cards.md` |
| **New lobby** | Stark's layout, 21 Dec (C29): Classic elevators fewer and in the middle; Story trucks on the right; Backstage host area on the left (barricaded with COMING SOON until it ships); Glamrock Freddy as the walk-up Robux shop; PLAY board by spawn; FEATURED card switched to the Story update. | C29 here; plan `01` s1 and `09` s1 are superseded for layout |
| **Menus and UI** | FAZ-OS look throughout, phone first (844 x 390). Top bar (rank, CR, streak); dock adds MISSING and ARCHIVE, drops the GLAMROCK.EXE app (Glamrock Freddy himself now opens the Robux shop, C20); PLAY.EXE (3 mode cards, continue, join friend); zone cards; SHOP.EXE tabs FEATURED / PASSES / COSMETICS / REVIVES / CREDITS / BEAMS, every Robux card with NIGHT SHIFT · MISSING · BACKSTAGE chips (legacy items: only NIGHT SHIFT lit); MISSING.EXE slots; Story HUD; results screens with AGAIN / LOBBY and cross-promo. | plan `09-ui-lobby-and-shop.md`, `13` s6 (minus GLAMROCK, STAFFING, NIGHT SHIFT ITEMS keeps Classic CR items) |
| **Company intro** | Kessler's office, 6 lines, the player's own R15 avatar in the chair, ends on the Night 1 objective; once per account (`seenCompanyIntro`), replay in settings. | `systems/company_intro/README.md` |
| **Unlocks** | `ReplicatedStorage.ModeUnlocks` server-checked: story = 1 night; backstage = 2 nights or Story Ch1 (Q22). Results screen "STORY UNLOCKED" banner + First paycheck. | company intro s6-s7 |
| **Tutorial** | Night 1 tape gets the Kessler caption lines; nothing else changes. | company intro s7 |
| **Van terminal shop** | R$ section lists only items the mode allows from one `ReplicatedStorage.RunItems` table: run Cupcake, run Friendly Freddy (Robux only), Run Kit (if Q8 yes), Second Shift, Team Revive, Jumpscare Teammates; next to them the free one-use cupcake in the mode's own money and in-run items (Motion Radar, taser charges) for CR in Classic / $ in Story; Story VAN-OS also sells supplies and upgrades for $. | PR #7 s4, s8; plan `09-ui` s7; C7-C9, C14 |
| **Monetization** | s4 C6-C24; full tables and checklist in PR #7. | `systems/monetization/MONETIZATION_PLAN.md` |
| **Role pick** | Start-of-night (and Backstage run) card: 3 random roles, pick 1, 1 free reroll a day, 19 R$ rerolls with odds shown; real perks coded in Nights 1-4 (claimed Classic task); STAFFING booth removed. | s4b |
| **Carry-over** | s4 C18, C25-C28; PR #7 s4 classes A-E. | PR #7 s4 |

## s7 Gaps nobody has covered yet (and the default fix)
1. **Save data has no single home.** The plan assumes an `Account_v1` ProfileStore, but the live game uses many small DataStores (`StoreOwned_v1`, `Titles_v1`, `TutorialSeen_v1`, `LobbyGuideSeen_v1`, `CupcakeCharges_v1`...). **Default:** don't migrate live stores. Add one new store `Account_v1` (ProfileStore, readable from Lobby, Nights and Story) for the new keys only: `seenCompanyIntro`, `nightsCompleted` (seeded from existing night stats), `modeUnlocks`, `reviveTokens` (max 5), `founderGranted`, `firstPaycheckPaid`. Story saves stay `StorySave_v1` (dev: `StorySave_dev_v1`). Run items are **not saved**; they live on the server keyed by `runId`.
2. **CR ledger in the Story place.** `CreditGrant` exists only in the Lobby (plan audit F12). The Story place needs a `StoryCreditGrant` that writes the same `CreditGrants_v1` receipts.
3. **Roles have no working perks yet.** The new pick (s4b) only matters once Nights 1-4 apply perks, so a perk pass (one `RoleKit` table, sidegrade perks, tested per night including Night 4's different kit) is a real Classic build task before L. Also check what reads `StoreOwned_v1.freeRole`, the `FreeRole` attribute and owned roles, and the MILESTONES/tips text in `LobbyComputer` that mentions STAFFING.
4. **GLAMROCK.EXE removal side effects.** The dock icon, the `LobbyComputer` hook (u105), `GlamrockCatalog`, `CupcakeShop` remotes and the u104-u107 pedestal/disco set. Keep the scripts that grant owners in Classic; remove only the shop UI and catalog listing.
5. **Analytics are split across three lists** (company intro s4, plan `05-technical` s9 and `14` s8, PR #7 s12). **One list to build** (names final): onboarding `intro_start`, `intro_skip(at_s)`, `intro_end`, `first_objective_shown`, `first_night_queued`, `first_night_completed`, `story_unlocked`; modes `mode_start(mode, partySize)`, `mode_end(mode, minutes, result)`; Story `story_start(slot,new)`, `chapter_start/end`, `clue_found`, `hint_shown`, `death`; money `shop_open(tab,mode)`, `shop_view(item)`, `prompt_shown(item,mode,price)`, `purchase(item,mode,price)`, `revive_prompt_shown(mode,kind)`, `revive_purchased(mode,kind,tokenUsed)`, `run_item_expired(item,mode,used)`. Review weekly.
6. **Retention loop at L is thin.** Story chapters are the main return reason, but Classic players who never try Story get nothing new. **Decided 21 Dec:** ship the daily streak counting any mode (it exists) and the weekly wardrobe for CR (C30) at L. Mode of the week is **cancelled**. Season pass: talk later.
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

## s9 Questions for Stark: answers (21 Dec 2026)
Stark answered on 21 Dec at 01:51 ET in the FNAF project thread. **Note: that day Brady was using Harry's (`reesesbowls`) account** ("I am brady on harrys account rn"), so the 21 Dec "Stark" decisions are Brady's own and supersede his 20 Dec plan answers where they differ. "Yes to everything else" accepted every recommendation he did not comment on.

| # | Question (short) | Answer (21 Dec) |
|---|---|---|
| 1 | Power items Classic only beats the 20 Dec "every item in every mode"? | **Settled**: both came from Brady; the 21 Dec rule stands. Add a note to the private plan when it is next edited. |
| 2 | Who designs Backstage, and its name? | **Harry designs it; name later** ("dont worry about the name"). |
| 3 | Ship the company intro early? | **Yes, ASAP.** |
| 4 | Launch trigger? | **Story Ch1 + Ch2 + new lobby + monetization rework, then a chapter as each is ready** (C5b; s9b explains the options). |
| 5 | Keep credit packs? | **Yes**; CR only for Classic and lobby cosmetics. |
| 6 | Free one-use cupcake / Friendly Freddy? | **Cupcake yes (250 CR / $35). Friendly Freddy: no free version**; a free Story find and the `FRIENDLY` code instead (C8). |
| 7 | Friendly Freddy free path? | **No** (C8). |
| 8 | Run Kit bundle? | **Yes** (49 R$). |
| 9 | Run definition? | **Yes.** |
| 10 | 3 paid revives per player per run in Story and Backstage? | **Yes.** |
| 11 | Revive Pack at launch, x3 Golden Freddy later? | **Yes** ("I like that revive pack"). |
| 12 | Banked one-uses? | **Classic only**, like every item owned today; owners keep them (C18). |
| 13 | Retire Backpack, Radar, taser charges? | **Backpack retired. Radar becomes an in-run item (CR in nights/Backstage, $ in Story). Taser charges are ammo: no auto-recharge, bought in Classic (CR) and Story ($), 1 free per Classic night; Robux charge products retired; Backstage taser up to Harry** (C14). |
| 14 | Taser Turret as a Story upgrade? | **Yes**, priced high like every permanent Story upgrade (C14). |
| 15 | VIP free cupcake in every mode? | **Yes.** |
| 16 | Founder thank-you for legacy owners? | **Yes.** |
| 17 | Pure run flag? | **Yes**, and **rework the leaderboards** (s4c). |
| 18 | Role pick defaults? | **Yes** (Stark asked what the "free first role" was; s9b; moot now). |
| 19 | Glamrock, tip jar, lobby jumpscare? | **Glamrock becomes the walk-up Robux shop** (C20); tip jar and jumpscare stay. |
| 20 | Lobby layout? | **Stark's own layout** (C29). |
| 21 | Codes remap? | **Yes.** |
| 22 | Backstage unlock 2 nights or Story Ch1? | **Yes.** |
| 23 | Company intro defaults? | **Yes.** |
| 24 | Solo start in the Night 1 elevator after 10 s? | **Yes.** |
| 25 | Mode of the week, weekly wardrobe, daily streak? | **Mode of the week: no (cancelled). Weekly wardrobe: yes, with the CR/Robux rule (C30). Daily streak: yes.** |
| 26 | Act 1 Supporter Pack, Uniform Set? | **Both 99 R$; VIP must be clearly the best pack** (C21). Keep the Night 4 pack; FEATURED card switches to the Story update. |
| 27 | Season pass after Act 1? | **Talk later.** |
| 28 | Paid side stories? | **Later.** Nothing is being added now. |
| 29 | Who sends Jason the plan? | **Yes**: Claude writes a one-pager, Stark sends it. |
| 30 | Dashboard numbers? | **Yes**: ask Jason. |
| 31 | Roles in Story? | **No roles in Story.** |
| 32 | Refund CR for bought roles + title? | **Yes.** |

### s9b Plain-language answers to Stark's "what do you mean" questions
- **Launch trigger (Q4).** The money rework only goes live "when the first new mode launches", so we needed to say what "launches" means. Options: **(a) wait for all of Act 1** (7 chapters, about 35-45 build sessions): one big drop, but months with nothing new, and players drift away. **(b) your idea: Ch1-2 + new lobby + the money rework, then a new chapter every few days.** (b) is better: players come back for each chapter, and each one is a reason to post an update. One caution: "every few days" only works if chapters are built ahead, so finish Ch3 before launching and always keep one chapter in the bank. If the bank runs dry, go weekly rather than skip.
- **Run Kit (Q8).** One button at the van terminal that buys both run helpers together: the run cupcake (15) and the run Friendly Freddy (39) for **49 R$ instead of 54**. Fewer taps, a small saving. Optional; say yes or no.
- **Banked one-uses (Q12).** Things players already bought or saved for later that have uses left: up to 20 cupcake charges (`CupcakeCharges_v1`), saved Friendly Freddy figures, spare taser charges and revive tokens bought while alive. The question: when the new modes launch, can each saved use be spent **once in any mode** (Story or Backstage too), or only in Classic? Recommendation: any mode, once each.
- **Taser charge products (Q13).** Two Robux products sold today: **+1 Taser Charge (15 R$)** and **+3 Taser Charges (35 R$)**, extra zaps for your taser. Recommendation: stop selling them for Robux; let players buy charges in the run for CR (Classic) or $ (Story), like the radar.
- **"First free role" (Q18).** Today a brand-new player gets one free role hire at the STAFFING booth and the lobby arrows lead there. With the role shop gone it doesn't exist any more; the plan just says a player's very first night starts as Guard with no pick card (they are busy with the tutorial), and the pick starts from their second night. No roles in Story.
- **Q24.** After the boss intro tells a new player "play Night 1", they walk into an elevator. If they are alone, does the elevator wait for others or start? Recommendation: start on their own after 10 seconds so a new player is never stuck waiting.
- **Weekly wardrobe, daily streak (Q25; Mode of the week was cancelled 21 Dec).** **Weekly wardrobe:** every Friday 3 cosmetics go on sale for CR in the lobby, swapped weekly, so CR always has something new to buy. **Daily streak:** you already have it (REWARDS.EXE, 7-day streak); it just needs to count a day played in any mode.
- **Act 1 Supporter Pack and Complete Uniform Set (Q26, both 99 R$ per Stark).** **Act 1 Supporter Pack (99 R$):** the "Night Salvager" outfit, an "Act 1 Supporter" title and 200 CR (kept small so VIP stays the best pack). **Complete Uniform Set (99 R$):** the three existing uniforms (Night Guard, Technician, Manager, 99 each). Both cosmetic only. **VIP (199 R$ today)** keeps far more: crown, Color Switcher, Freddle Buddy, Xmas skin, a free cupcake every run, plus the Story-update extras.
- **"One free hire".** Today, when a new player first visits the role shop (STAFFING), one role is free to hire. With the shop gone this disappears; instead the first night is Guard and the role pick starts on night two (decided).
- **Season pass (Q27).** An 8-week "season" with about 40 reward tiers you climb by playing any mode (daily and weekly quests like "clear a Story chapter", "deposit $300 of scrap"). A **free track** gives everyone rewards (CR, a skin, a title); a **premium track** (about 399 R$) adds more cosmetics. Then a new season starts. Roblox recommends this shape, and it gives players a reason to play every day. It needs about 20-30 new cosmetic items per season, so it fits **after Act 1 is out**, not at launch.
- **Paid side stories (Q28).** After the 4-act story, the plan has optional extra stories ("Cases"). The question was whether those could ever cost Robux to start. "Free for now" meant: nothing is being added now; decide years down the line. Not part of this rework.

### s9c Answered 21 Dec, 02:09 ET
1. **VIP stays 199 R$.**
2. **Single uniforms go off sale on launch day** (owners keep them); the Complete Uniform Set (99 R$) is the only way to buy them.
3. **Taser charge prices:** 150 CR in Classic, $40 Story cash, max 5 held, a new Story save starts with 1. No Robux charge pack.
4. **Leaderboard list (s4c):** sent to Stark as a short list; waiting for his OK.
5. Season pass: talk later.

## s11 Handoff: where everything stands and what to do next (21 Dec 2026, 01:58 ET)
**Stark/Brady, 21 Dec:** stop game work for now; log everything so another Claude can take over. So this section is the pick-up point. Nothing in the live game has changed for the rework.

**State of each piece**
| Piece | State | Where the detail is |
|---|---|---|
| Story place 99397693698781 | Team Create **v42, not published**, dev-gated. Done: S1 travel loop (van hub, GPS, travel cutscenes, ProfileStore saves `StorySave_dev_v1`), S2 Chapter 1 (clues, Freddy AI, hiding, loot/selling, notebook, hints), S2b (one Classic truck everywhere, Stark's Ch1 playtest notes fixed, left-side item list, cosmetics carried over, art uploaded), S3 (new-save walkie intro, map unlock flip, 3-slot save picker). Not done: 2-player test, phone test, hub MapAudit to zero, Chapter 2+. | `systems/story_mode/README.md` log, `S1-travel-loop.md`, `S2-chapter1.md`, `S2b-touchups.md`, `S3-intro-and-art.md`, `maps.md`, `setup.md` |
| Company intro | Plan only (beat sheet, set, rules, analytics). Decided: ship ASAP as its own update. | `systems/company_intro/README.md` |
| Monetization | Plan in open **PR #7** (`systems/monetization/MONETIZATION_PLAN.md`); not yet updated with the 21 Dec answers (this file's s4, s4b, s9 win where they differ). Nothing created on Roblox. | PR #7; this file |
| Lobby, menus, leaderboards | Decisions in this file (C29, s4c, s6). Nothing built. Plan detail for screens: the-awakening `plan/09-ui-lobby-and-shop.md` (layout parts superseded by C29). | this file |
| Roles | Decided (s4b): start-of-night pick, 19 R$ reroll, not in Story. Perks not coded anywhere yet. | s4b |
| Backstage | Not designed (Harry). Barricaded lobby area at Story launch. Contracts for run items, revives, roles: PR #7 s8, s4b here. | the-awakening `plan/02-mode2-backrooms-outline.md` |
| Open PRs | fnaf-company **#7** (monetization plan), **#8** (this file); the-awakening **#55** (Stark's 20 Dec plan changes). All docs only, need a human to merge. | GitHub |

**Next steps, in order** (claim each in `CLAIMS.md` first; never publish without quindejason's OK)
1. **Stark answers s9c** (9 short questions). Update s9 and the rows they touch.
2. **Monetization thread updates PR #7** to match s4/s4b/s9 (Friendly Freddy Robux-only 39, Glamrock walk-up shop, Motion Radar in-run item, Backpack retired, role pick and its paid-random-item rules, credits only for Classic and lobby cosmetics, Night 4 pack kept, FEATURED card).
3. **Write the one-page summary for Jason** (prices and launch plan) for Stark to send (Q29); ask Jason for the Dashboard numbers (Q30).
4. **Release 1: company intro** in the Lobby place (Blender office set + Kessler, `IntroController`, `seenCompanyIntro` flag, analytics). This is the rework's first live Lobby change: backup `ServerStorage.Backup_u<n>_CompanyIntro`, Jason's OK to publish. Includes the Night 1 tape caption lines (company intro s7.1).
5. **Story:** 2-player and phone test of Ch1, then Chapter 2 (Night 2 map), then Chapter 3 (banked before launch). Add the free Friendly Freddy find (C8) and the raised permanent upgrade prices (C14) to the Story economy.
6. **Shared item system (behind a flag):** `ReplicatedStorage.RunItems`, `Monetization.mode` guard and legacy keys, revive cap counter, Pure flag, van terminal R$ section in Classic and Story.
7. **Classic role perks** (`RoleKit`) in Nights 1-4 and the role pick card with odds view and `PolicyService` (s4b); retire STAFFING.
8. **New lobby** (C29) built inside the Story place first: fewer central elevators, the Story truck row, the barricaded Backstage area, Glamrock walk-up shop, PLAY board, SHOP.EXE tabs, BOARDS.EXE rework (s4c), FEATURED card switched to the Story update.
9. **Whole-game scan** (implementation rule below), then the **launch-day checklist** (PR #7 s11 + s5 gates here).

**Implementation rule (Stark, 21 Dec): when the rework is built, scan the whole game and update everything that no longer fits it** (all five places plus the Story place): tutorial tapes and tips, LobbyGuide arrows, NIGHTS.EXE / MILESTONES / What's New text, the launch pop-up and FEATURED card, leaderboards and the Hall of Fame, badges and their descriptions, every shop (SHOP.EXE, OUTFITTERS, SUPPLY.EXE, REWARDS.EXE, the old GLAMROCK.EXE and STAFFING), pass and product descriptions on the dashboard, codes, the dev menu, Scaredex, and any text that mentions removed items, roles as a shop, auto-recharging tasers or the old modes. Keep a checklist of what was found and changed in the launch log; nothing out of date ships on launch day.

**Rules a new Claude must keep:** read `CLAUDE.md` and `JOIN.md`; R15 only everywhere (DevEx 18+ rate); models in Blender; MapAudit after any placement; the-awakening plan is private (link, don't paste); never publish or spend Robux without quindejason's OK; stop at 90% of the 5-hour usage (Stark's rule); log in the repo the same session.

## s10 Sources checked for this file
- Roblox cross-game sales change (passes/products sold only in their own game from 29 May 2026): https://piunikaweb.com/2026/05/05/roblox-disable-gamepasses-sales-players-furious/ (news report; verify with a test purchase, C24).
- Roblox paid random items policy (paid rerolls and shop refreshes count; odds and PolicyService required): https://create.roblox.com/docs/production/monetization/paid-random-items
- Everything else: the repos listed in s1 (read 21 Dec 2026: fnaf-company main at 12f10df + PR #7; the-awakening main at 277ae3c + PR #55).

## Log
### 2026-12-21 | Stark's Claude (rework master plan thread)
First version: read fnaf-company (main, PR #7, `systems/story_mode/`, `systems/company_intro/`, STATE, CLAIMS, MESSAGES, CHANGELOG) and the-awakening `games/fnaf-company/plan/` (all files, PR #54 merged, PR #55 open). Wrote the index, glossary, 28 decision rows with the conflicts settled, release order, 15 gaps, the comparison and 30 questions. Nothing built.

### 2026-12-21 01:40 ET | Stark's Claude (rework master plan thread)
Stark changed roles: no shop; 3 random roles to pick from at the start of every night and Backstage run, reroll for 19 R$. New s4b (current roles, default pick design, Roblox paid-random-item rules, Story recommendation, Backstage contract, PR #7 changes); C6, C16, C17, C21, C23, glossary, s6, gap 3, s8 updated; Q2 and Q18 rewritten, Q31-Q32 added. Nothing built.

### 2026-12-21 01:58 ET | Stark's Claude (rework master plan thread)
Stark (Brady on Harry's account) answered s9. Filled the answers; new s4c (leaderboards), C29 (lobby layout: fewer central elevators, Story truck row on the right, barricaded Backstage area on the left), C5b/C7/C8/C9/C10/C14/C15/C20/C21 rewritten (intro ASAP, Story launch = Ch1-2 + lobby + money rework, Friendly Freddy Robux-only with a free Story find, Glamrock walk-up Robux shop, Motion Radar in-run item, Backpack retired, permanent Story upgrades priced high, Night 4 pack kept, FEATURED card to the Story update); s9b plain-language answers; s9c 9 still-open questions; s11 handoff. Nothing built.

### 2026-12-21 02:06 ET | Stark's Claude (rework master plan thread)
Stark's final answers: Run Kit yes; everything owned or banked today is Classic only (C18); taser charges are ammo with no auto-recharge, bought in Classic (CR) and Story ($), 1 free charge per Classic night, Robux charge products retired, Backstage taser up to Harry (C14); first night Guard, role pick from night 2; solo elevator start yes; Mode of the week cancelled; weekly wardrobe yes with no CR/Robux overlap and lesser CR cosmetics (new C30); daily streak yes; Act 1 Supporter Pack and Uniform Set 99 R$, VIP clearly best (C21); season pass and paid side stories later. Added the whole-game scan rule to s11. 4 small questions left (s9c).

### 2026-12-21 02:10 ET | Stark's Claude (rework master plan thread)
Stark: VIP stays 199; single uniforms off sale on launch day (set only); taser charge prices confirmed. Leaderboard list sent for his OK. Only open item: the s4c board list.

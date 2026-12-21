> **Moved from the private plan (21 Dec 2026).** Links to `03-story/`, `07-art...`, `08-lore...`, `09`-`10`, `12`-`18`, `OPEN-QUESTIONS.md` and `04-systems/03-04` point to files held back in the private repo `bradyf81/the-awakening` (`games/fnaf-company/plan/`) because this repo is public (story, art, prices). Brady can open them; story twists here are generalised.

# (A) Three modes, one lobby: how they fit together

> Proposal, 20 Dec 2026. Goal from Brady: players have nothing keeping them around after Night 4 and many leave in the first 10 seconds. Two new modes plus a lobby that sends every player somewhere fun fast, and rewards that carry between modes.

## s0 The three modes
| Mode | Working name | Who leads | Session | Hook for the player |
|---|---|---|---|---|
| Classic (today's game) | **Night Shift** | Jason (owner) | 10 to 20 min a night | Scavenge with friends, meet the quota, survive 4 nights (FNAF 1 to 4 maps); Endless Shift |
| Harry's mode | **Backstage** (placeholder, Harry names it) | Harry | 20 to 40 min a run | Build a base in endless backrooms, survive waves, get stronger |
| Story | **Missing** | Brady | 10 to 20 min a chapter | Find Toby; clues, chases, FNAF lore |
Names are suggestions (Q20).

## s1 The lobby
**What exists (live repo `quindejason/fnaf-company`, `GAME_GUIDE.md` s3 and `STATE.md`):** a parking-lot lobby with the restaurant and the **elevator queues** for the nights at the north end, open spawn ground in the middle, FAZBEAR OUTFITTERS on the east strip, the **west strip (`Lobby.ShopSlots`, x about -66)**, which since 7 Dec also holds **FAZBEAR STAFFING** (the role shop, `Lobby.Staffing`; live `STATE.md`), so place the entrances beside it and check the space in the Studio audit (P0-03), leaderboards along the south end, a PLAY button, the FAZ-OS computer dock (SHOP.EXE, GLAMROCK.EXE, REWARDS.EXE, LOCKER.EXE, STYLE.EXE, BOARDS.EXE, Scaredex) and first-visit guide arrows (`LobbyGuideFlag`).

**Change (proposal):**
- **Classic stays where it is:** the elevator queues at the north end, renamed on their signs "NIGHT SHIFT".
- **The west strip (beside FAZBEAR STAFFING) gets the two new mode entrances**, lit so a new player sees them from spawn:
  | Entrance | Look | Mode |
  |---|---|---|
  | Sam's van, "WARD SALVAGE", Toby's MISSING poster on the side, a walkie crackling on the bumper | rusty, one headlight on | Missing (Story) |
  | A service door in a brick wall, yellow fluorescent light spilling out, a hum | the backrooms feel | Backstage (Harry) |
- **Standing in an entrance zone** opens a small card (mode name, one line, party slots, "Start" for the party leader). Friends who walk into the same zone join that party (up to 4), the same way the elevator queues already work. A 15-second countdown starts when the leader presses Start or the party is full.
- **The PLAY button** opens a menu with three big mode cards plus "Join friend", for players who do not want to walk.
- **Returning players:** the PLAY menu's first card is the mode they played last, with progress ("Missing: Chapter 3, $340"). Story players get "Continue" straight to their slot.
- **FAZ-OS:** add a MISSING.EXE app (save slots, notebook preview, Archive collection) and a mode filter on BOARDS.EXE. Full UI, lobby and shop rework with layouts: `09-ui-lobby-and-shop.md`.

## s2 First-session flow (fix for the first-10-seconds drop)
1. Join, a one-frame dark loading screen, then the **opening hook** at once (`03-story/04-opening-hook.md`), 18 s, no menus first.
2. The hook ends in the lobby with one card: **"Continue the story"** (big) or "Play other modes".
3. "Continue" puts them in Story Ch1 within about 10 s (teleport with the custom van loading screen, C1). "Other modes" closes the card and the three entrances glow for 5 s.
4. Second session onward: no hook, the lobby, and the last-played card.
Watch these funnel steps (`05-technical.md` s9) against today's numbers: join to first input, join to first mode start, day-1 return.

## s3 What the modes share (account-wide)
> **Brady, 20 Dec 2026:** each mode keeps its own money and items; only Robux items carry to every mode, and each must be useful in each mode. Full rules and the pass-by-pass table: `04-systems/04-currencies-and-robux.md`.

| Thing | Classic | Backstage | Story | Notes |
|---|---|---|---|---|
| **Lobby credits, CR** (the existing account currency, Robux packs exist) | earn and spend (today) | earn by long survival (rate set by Harry) | earn only as chapter-clear rewards (150 CR) | spent only in the lobby and Classic |
| **Robux items** (game passes, developer products) | yes | yes | yes | the only purchases that cross modes; each one does something in every mode |
| **Rank XP** (Trainee to Security Chief) | yes | yes | yes | add ranks above Security Chief so rank has room to grow (Q21) |
| **Cosmetics and titles** | yes | yes | yes | one wardrobe, worn in every mode; each mode adds a few rewards |
| **Daily streak** | yes | yes | yes | any mode counts for the day |
| **Badges** | yes | yes | yes | |
| **Fazbear Archive** (lore collectibles) | a few hidden in Classic maps | a few in Backstage | most | one collection screen in the lobby |
| **Items** (battery, noise maker, flare) | Classic bag | per run | the save's van shelf | never carried between modes |
| **Story cash ($)** | no | no | yes | per save file, starts at $0, never leaves the save |
| **Backstage run money** | no | yes | no | resets every run |

**Cross-feeds that pull players between modes:**
- Story Act 1 complete unlocks a **"Wrecked" night variant** for Classic (Night 2 map with the Ch6 dressing and a slower, roaming Understudy). New content for Classic made from Story work.
- Toby's drawings in Story show **yellow hallways**; a Backstage poster in the lobby shows the same drawing. Backstage can later hold one Story secret (a later act or Case, `02-mode2-backrooms-outline.md` s5).
- Archive collectibles hidden in Classic and Backstage send Story fans into the other modes.
- One weekly **"Mode of the week"**: 1.5x CR in one mode, rotating.

## s4 Classic updates during the rework
**Dropped (Brady, 20 Dec 2026):** no early Classic feature updates (the Endless, Nightmare tier and prestige ideas are removed). Classic keeps getting Jason's normal live updates while the rework is built in a separate dev copy: `11-live-and-dev-workflow.md`.

## s5 Ownership note
FNAF Company is owned by **quindejason** (Jason) per `../../../START-HERE.md`. Brady and Harry are co-developing this rework. Jason should see this plan; a message is in `../MESSAGES.md`. Never publish without the owner's permission.

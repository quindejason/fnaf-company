# UI, lobby and shop rework for three modes

> Brady, 20 Dec 2026: a full UI, lobby and shop plan that fits the three modes. Written by Brady's Claude from the live game (`quindejason/fnaf-company` `STATE.md`, checked 20 Dec 2026). **Keep the game's existing look: FAZ-OS**, the retro computer OS the live lobby already uses (window titles like SHOP.EXE, a dock of app icons pinned under the top bar, CRT scanlines, chunky pixel-style headers, the live `ItemIcons` sheet). Every new screen below is a FAZ-OS window or a FAZ-OS-styled HUD element, so the three modes feel like one game. Brady's standing rules: never blocky or overly simple art (sheet prompts in `07-art-and-chatgpt-sheets.md`); symbols first, few words; phone first (the live `ReplicatedStorage.TouchLayout`).

## s0 Rules for every screen
1. **Phone first.** Lay out at 844 x 390 (a phone held sideways) first, then scale up. Buttons at least 44 px. Nothing important in the top 40 px on iPhones (notch) or under the Roblox menu button (top left).
2. **One money pot on screen at a time,** in the mode's own colour, so nobody confuses them (`04-systems/04-currencies-and-robux.md`): lobby and Classic **CR, gold coin**; Story **$, green bill**; Backstage **Harry's run money, Harry's colour** (suggest yellow-white). Robux is always the Roblox Robux symbol and always says "R$".
3. **Robux items are always visible and always say where they work:** every Robux card carries three small chips, **NIGHT SHIFT · MISSING · BACKSTAGE**, lit for each mode it works in (Brady: no purchase should feel wasted). A card's info button opens one line per mode ("In Missing: +2 carry slots").
4. **Kid-readable:** icon plus 1 to 3 words per button; numbers big; no paragraphs. Sub-text 14 px minimum.
5. **Same sounds:** the live `LobbySfx` (cha-ching on buy), the FAZ-OS click and window open sounds.
6. **Self-review:** screenshot every screen on phone and PC sizes, compare with this file and the live FAZ-OS windows (`games/the-awakening/awakening-os/07-review-standard.md` method), before reporting.

## s1 The lobby (world layout)
Top-down, the existing parking lot (live `GAME_GUIDE.md` s3, `STATE.md`):
```
                 N
   [ restaurant + NIGHT SHIFT elevator queues ]
 W                                              E
 [FAZBEAR STAFFING]      spawn        [FAZBEAR OUTFITTERS]
 [Sam's van: MISSING]   (PLAY board)  [GLAMROCK booth]
 [Service door: BACKSTAGE]
   [ leaderboards / Hall of Fame / Legacy Tour billboard ]
                 S
```
- **North:** Classic stays where it is; the elevator signs read **NIGHT SHIFT**.
- **West strip:** the live FAZBEAR STAFFING role shop is already here, so the two new entrances go beside it (check the space in the Studio audit P0-03, then MapAudit after placing): **Sam's rusty van** (MISSING, one headlight on, Toby's MISSING poster, a walkie crackling on the bumper) and a **service door** in a brick wall with yellow light spilling out (BACKSTAGE).
- **In the middle by spawn:** a **PLAY board** (a big lit arcade-style sign) that opens the Play menu (s3) for players who do not walk.
- **Entrance zones:** standing in one opens a small zone card (s3b). Floor decals glow in the mode colour so a new player sees three choices from spawn.
- **Lobby dressing for Story:** a Fazbear Legacy Tour billboard ("COMING SOON" pasted over with "CLOSED"), MISSING posters of Toby on lamp posts.

## s2 The top bar (lobby)
Left to right across the top, in a thin FAZ-OS strip (the live one, extended):
| Spot | Shows |
|---|---|
| Left (after the Roblox button) | rank badge + rank name + XP bar (existing) |
| Centre | **CR** balance (gold coin), and a **+** that opens SHOP.EXE > CREDITS |
| Right | daily streak flame, rewards gift (REWARDS.EXE), settings cog |
| Under the top bar | the FAZ-OS dock (existing): SHOP, GLAMROCK, REWARDS, LOCKER, STYLE, BOARDS, SCAREDEX, plus new **MISSING** (s5) and **ARCHIVE** (Fazbear Archive collection) icons. On phones the dock is the small top-right row it already is. |
Story cash is **not** shown in the lobby (it lives in saves); MISSING.EXE shows each save's cash.

## s3 Play menu and mode select
**s3a PLAY menu** (FAZ-OS window PLAY.EXE, opened from the PLAY board, the dock or [P]):
```
 PLAY.EXE ----------------------------------------- [x]
 [ CONTINUE: Missing, Ch 3, $340 ]   (last mode, wide)
 [ NIGHT SHIFT ] [   MISSING   ] [  BACKSTAGE  ]
   van icon        walkie icon     yellow door icon
   "Nights 1-4"    "Find Toby"     "Survive"
 [ JOIN FRIEND ]   party: (o)(o)( )( )   [INVITE]
```
- Three equal mode cards: a picture (FC-08 sheet), the mode name, a 2-word line, and the player's progress chip (Classic: best night; Missing: chapter; Backstage: best time).
- A card press starts the same party flow as walking into the zone.
- **Join friend** lists friends in any mode with a JOIN button (live MemoryStore lookup, `05-technical.md` s3).

**s3b Zone card** (when standing in an entrance zone): mode name, party slots (up to 4 faces), the leader's START (Story: opens the slot picker first), a 15-second countdown bar once started. Same look as the existing elevator queue card.

## s4 Shop rework (SHOP.EXE and the other shops)
The live game sells through several places: SHOP.EXE (dock), GLAMROCK.EXE (Glamrock booth), OUTFITTERS.EXE, STAFFING.EXE, REWARDS.EXE, the night SUPPLY.EXE. Keep them all (players know them) and fix two things: clear tabs, and the mode chips on every Robux card.
**SHOP.EXE tabs (left column on PC, top row on phone):**
| Tab | Sells | Paid with |
|---|---|---|
| FEATURED | rotating 3 cards (one Robux pass, one CR cosmetic, one bundle), the VIP bundle pinned | mixed |
| PASSES | every game pass still on sale (**not** the seven retired power passes, see `../systems/monetization/CONFLICTS_ACROSS_MODES.md` s2), each with its NIGHT SHIFT / MISSING / BACKSTAGE chips | R$ |
| CREDITS | Pocket Change, Paycheck, Overtime | R$ for CR |
| NIGHT SHIFT ITEMS | Classic run items and perks for CR (what the lobby sells for Classic today) | CR |
| BEAMS | flashlight skins and the Color Switcher (existing tab) | CR / R$ |
| COSMETICS | links to OUTFITTERS and STYLE for costumes, emotes, titles | CR / R$ |
- **Card layout:** icon (live `ItemIcons` or a new FC sheet), name, price button (gold for CR, green Robux button for R$), the 3 mode chips (R$ cards only), an "i" button.
- **In Story** the van has its own **VAN-OS** shop (s6) for Story cash; Robux passes are not sold there, but a small red **R$** tab in VAN-OS links to the same Robux cards (the live game already puts a red ROBUX SHOP panel in SUPPLY.EXE; same idea).
- **In Backstage** Harry decides; keep the same card and chip layout.

## s5 MISSING.EXE and the save-slot picker
Opened from the dock, the van zone START, or PLAY > MISSING. **3 slots** (Brady, 20 Dec 2026).
```
 MISSING.EXE --------------------------------------- [x]
 [ SLOT 1 ]            [ SLOT 2 ]          [ SLOT 3 ]
  picture of last place  picture             "+ NEW STORY"
  Act 1 · Ch 3           Act 1 · Ch 6
  $340 · 1h 12m          $1,020 · 2h 40m
  last crew: (o)(o)      last crew: (o)
  [CONTINUE]             [CONTINUE]
  [...] rename / delete (hold 3 s)
 Notebook preview of the selected slot  |  ARCHIVE 12/40
```
- **Host picks.** Guests who join a host see a banner instead: "Playing on Name's story" with that save's chapter and cash; they never touch their own slots.
- **Delete** needs a 3-second hold and a second "Are you sure?" tap (kids tap fast).
- **New story** asks for an optional save name ("Our Story").

## s6 Story HUD (in a location)
```
 [Now: Find the Safe Room]          [$340]      [walkie]
 [Clues 1/3]                                     [(o)(o)(o)] crew
                                              
                    + (crosshair)
                                              
 [stamina]  [health]                    [bag: 1 2 3 4 (+2)]
            [ Sam: "Toby's writing. He was here." ]   <- monologue box
 [notebook] [map]                                [E] prompt
```
- **Top left:** the Now line (one short sentence) and Clues x/3; turns gold when all clues are found ("Back to the van" with an edge arrow).
- **Top right:** the save's cash ($, green) and carried value in grey ("+$85 carried"), the walkie icon (flashes on a new walkie message; tap to open the Walkie log), crew faces (grey when down).
- **Bottom centre:** the monologue box (`03-story/02-notebook-and-monologue.md` s1), above the live game's existing stamina, health and bag rows (keep their positions so Classic players feel at home).
- **Bottom left:** notebook and map buttons (also [N] and [M]). Phones: these sit by the left thumb; sprint, crouch and interact keep their live `TouchLayout` spots.
- **During cutscenes** everything hides except subtitles and the skip-vote chip.

## s7 The van hub screens
- **VAN-OS terminal** (the van's CRT, same look as the live SUPPLY TERMINAL): apps **SELL** (drag or tap valuables; a big "+$" counter), **SHOP** (supplies and upgrades for Story cash; any player buys at once, no vote; purchases print in chat), **SHELF** (the van's saved supplies; take one), **R$** (links to Robux cards), **SETTINGS** (host: hints level, "only host buys upgrades").
- **Notebook** (full screen, paper look, sheet FC-01): tabs down the right edge as coloured paper tabs with icons: **Now**, **Clues**, **Tapes**, **People**, **Walkie log**, **Map sketch**. Each page is a two-page spread on PC and one page on phone with swipe.
- **GPS map** (dashboard screen, green-on-black car navigation look, sheet FC-03): bubbles, location cards, GO vote for travel (the only vote left in Story: so nobody gets driven off without warning). Details: `04-systems/01-van-and-gps.md` s4.
- **Hub prompts:** the terminal, the notebook on the bench, the GPS screen, the tape deck, the cork board each get an [E] prompt with an icon.

## s8 Death and revive screens (all modes share one look)
Reuse the live REVIVE.EXE and SPECTATE.EXE windows (`systems/death_screen` in the live repo).
- **You died, crew alive:** SPECTATE.EXE at the bottom, REVIVE.EXE on the right: **Respawn at van (10 s, free)** · **Second Shift (R$)** · **Golden Freddy (R$)** (hidden in the chase and the Ch7 escape and when solo).
- **Whole crew down:** one centred FAZ-OS window **"RESTART FROM LAST CHECKPOINT?"** with **RESTART** (free, big), **REVIVE ME (R$)** and **REVIVE CREW (R$, priced by how many are down)**, a 20-second bar. Rules: `04-systems/02-save-and-scaling.md` s6.
- **As Golden Freddy:** the live GOLDEN.EXE controls; a banner "The crew is leaving..." when they drive off, then a fade to the van.

## s9 Results screens (end of a run, chapter or night)
| Mode | Shows |
|---|---|
| Night Shift | as today, plus "+CR" and the next-night card |
| Missing | chapter complete stamp, clues found, $ banked this trip (save cash), **+150 CR first clear** (lobby credits, gold, separate line), Archive pieces found, badges |
| Backstage | time survived, waves, **+CR for survival time**, best-time board (Harry) |
Every results screen ends with two buttons: **AGAIN** and **LOBBY**, plus "Try MISSING" or "Try BACKSTAGE" cross-promo cards for a mode the player has not tried.

## s10 Build tasks
| Id | Task | Size | Phase |
|---|---|---|---|
| UI-01 | Top bar CR display rules, MISSING and ARCHIVE dock icons | S | 1 |
| UI-02 | PLAY.EXE, zone cards, Join friend list | M | 1 |
| UI-03 | SHOP.EXE tabs and mode chips on every Robux card (all existing passes) | M | 1 |
| UI-04 | MISSING.EXE with 3 slots, guest banner | M | 2 |
| UI-05 | Story HUD (Now, Clues, cash, walkie, crew), phone layout | M | 2 |
| UI-06 | VAN-OS terminal apps | M | 2 |
| UI-07 | Notebook (6 tabs) | L | 2 |
| UI-08 | GPS map screen | M | 2 |
| UI-09 | Story death and restart screens on REVIVE.EXE | S | 2 |
| UI-10 | Results screens with cross-promo | S | 2 |
Art needed: FC-01 notebook, FC-03 GPS icons, FC-06 shop icons, FC-08 lobby mode cards (`07-art-and-chatgpt-sheets.md`).

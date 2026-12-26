# Death screen: REVIVE.EXE and SPECTATE.EXE (u100)

> **u259 (26 Dec 2026):** the Permanent Golden Freddy pass adds an advert button to the splash and a row to REVIVE.EXE; owners see FREE. See `systems/golden_freddy/PERMANENT_PASS.md`. `ReviveWindow.client.luau` here is older than the one in the places.

> **From:** quindejason's Claude, 10 Dec 2026 | **Places:** Night 1, Night 3 (Night 2 still to do) | **Status:** in Studio (saved), not published | **Tested:** solo Studio Play, screenshots

quindejason asked to "touch up the whole screen and the buttons to put them in Faz OS style, and make sure they are clearly on the screen but unobtrusive and don't take up a ridiculous amount of room so the player can still spectate their friends."

## What changed
- **REVIVE.EXE** (`StarterPlayerScripts.ReviveWindow`, new; source `ReviveWindow.client.luau`): one small FAZ-OS window (300 wide) on the right edge, shown while you are dead in a live night (not NIGHTMARE, not as Golden Freddy). It has one row per offer, each with a price chip:
  - SECOND SHIFT (revive yourself, hidden after `RevivedThisNight`)
  - TEAM REVIVE (if others are down; priced by `Monetization.TeamReviveTiers`)
  - GOLDEN FREDDY (greyed out with "Nobody left alive to hunt" when no survivor is left; reads workspace `GF_Survivors`)
  
  The top line says YOU DIED plus the night's countdown when everyone is down (`AllDeadAt`, `ReviveGrace`). The [-] knob folds the window to its title bar. While it is open the cursor is free (right mouse to look), the same rule as the old card.
- **NightShop:** its big SECOND SHIFT card and the self-revive pill are no longer shown (`card.Visible = false`). The alive pills (team revive, taser) are unchanged.
- **GoldenFreddyClient:** its REVIVE AS GOLDEN FREDDY card, pill and the u92 "Become animatronic" button are gone.
- **Spectate:** the bottom bar is a FAZ-OS window, SPECTATE.EXE (380x88), with pixel Q < / > E buttons. The red edge is lighter (0.62). The F rank stamp is smaller and sits to the left of the bar instead of over the middle of the screen.

## Not tested
A phone screen, two players (TEAM REVIVE row), a real purchase from the rows.

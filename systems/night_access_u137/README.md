# u137: Master Keycard removed for good, no locked nights anywhere (20 Dec 2026)

**Asked by Hannah (20 Dec 2026, 04:50 ET):** "remove the master keycard gamepass permanently, since all nights are unlocked always now" and "fix any reference to nights being locked."
Saved in Studio Team Create, **not published**: Lobby **v533**, Night 1 **v413**, Night 2 **v351**, Night 3 **v230**, Night 4 **v224**.
Backups: `ServerStorage.Backup_u137_Keycard` in the Lobby, Night 1, Night 2 and Night 3 (copies of every script changed, disabled).

## The rule now
- Every night that has a place in `PlaceConfig.NIGHT_PLACES` is open to everyone from the first join. There is no locked state, no "play the night before" rule, no pass.
- A night with no place yet (Night 5 today) shows **COMING SOON**. That is the only "closed" state, and it is correct because Night 5 is not built.
- **NIGHTMARE difficulty is unchanged:** it is still earned per night by clearing that night on HARD (`HardClears` bitmask). That is a difficulty unlock, not a night lock, so its "Clear HARD to unlock Nightmare" wording was kept on purpose. Ask Hannah if she wants Nightmare open too.
- One module decides it: `ReplicatedStorage.NightAccess` (Lobby). Full source mirrored here: `NightAccess.lua`.
  - `state(plr, n)` returns only `cleared` / `open` / `soon` (no `locked`).
  - `canPick(plr, n)` = `released(n)`. The server check in `QueueService` (ShiftConfig handler: `playable(night) and NightAccess.canPick(plr, night)`) still stops a hacked client from picking an unreleased night.
  - `ALL_OPEN = true` is kept only so any old reader gets the right answer. Nothing in the Lobby reads it any more. Never set it false: the code that used it is gone.

## Master Keycard pass (2105531096)
- **Creator Dashboard:** Sales > "Item for sale" switched **off** and saved ("Pass updated successfully"), description changed to "RETIRED: every night in FNAF Company is now open to everyone for free, so this pass is no longer sold. Thank you to everyone who bought it!" Roblox has no delete for game passes (the pass menu only offers "Copy Asset ID"), so **off sale is the final state**. Name and icon left as they were.
- **People who already own it** lose nothing: every night is open anyway, and they keep the **Beloved** title (`TitleService` still lists 2105531096 among the passes that grant it).
- **Where the id still appears:** only `TitleService` (Beloved list) and comments in `PlaceConfig`. `PlaceConfig.SHOP.ALL_NIGHTS_PASS` is deleted in every place done.

## What changed, script by script (Lobby)
| Script | Before | Now |
|---|---|---|
| `ReplicatedStorage.NightAccess` | `cleared/open/locked/soon`, keycard (`AllNights`) and `NightsTried` rules behind `ALL_OPEN` | rewritten (see above) |
| `ReplicatedStorage.PlaceConfig` | `SHOP.ALL_NIGHTS_PASS = { 2105531096, 199, "MASTER KEYCARD" }`; comment "the rest show as LOCKED" | pass entry deleted (comment says retired); comment says released nights are open, others COMING SOON |
| `StarterPlayerScripts.LobbyComputer` (SHOP.EXE) | tabs [1] CREDITS [2] KEYCARD [3] PERKS [4] BEAMS [5] ITEMS; keycard page with card art, buy button, note | KEYCARD tab and page deleted; tabs are **[1] CREDITS [2] PERKS [3] BEAMS [4] ITEMS**, each 176 px wide at 182 px spacing so the four fill the row; `showTab` sends any unknown tab (old "pass" links) to ITEMS |
| `LobbyComputer` (NIGHTS.EXE) | rows `[ UNLOCKED ]` / `[ LOCKED ]`; footer with the in-order rule; `[ GET MASTER KEYCARD ]` button | rows `[ OPEN ]` (amber) / `[ CLEARED ]` / `[ COMING SOON ]`; footer "Every night is open to everyone, always. Walk into an elevator and pick any night you like, Night 4 included."; button deleted; `refresh()` no longer touches the pass or listens to `AllNights` / `NightsTried`; header comments updated |
| `StarterPlayerScripts.LobbyHUD` (elevator shift menu) | red night number + padlock icon + red LOCKED chip on locked nights; "Clear NIGHT n first, or get the MASTER KEYCARD (SHOP.EXE)." | padlock icon no longer created on the rows, no red/dimmed locked style, no LOCKED chip (NEW or CLEARED only), the refusal message deleted |
| `ServerScriptService.ShopService` | `ownsPass`, `AllNights` attribute, `PromptGamePassPurchaseFinished` handler for the keycard, `buy "pass"` branch | all deleted; a `"pass"` request from an old client now does nothing; header comment says retired |
| `ServerScriptService.DevTools` | `keycard` pass kind (AdminPass_keycard + AllNights), in "ALL passes" and dev auto-grant | deleted; a saved `AdminPasses_v1` "keycard" entry is ignored |
| `StarterPlayerScripts.DevPanel` (F2) | "Master Keycard" give-pass button | deleted |
| `QueueService`, `MonetizationService`, `TitleService` | comments mentioning the keycard | reworded |
| `N4LaunchPopup` | "Open to everyone, no unlock needed" | "Open to everyone, like every night" |

## Night places (Night 1, 2, 3)
Comment-only or dead-data edits (nothing in a night place used the pass): `PlaceConfig` (same as the Lobby), `TitleService` comment, `GameLoop` comment ("lobby's unlocks" to "records, milestones, Scaredex"), `JourneyService` header ("that alone opens the next night" to "kept for stats and tips only"). `NightProgress_v1.tried` is still written; nothing gates on it.

## Night 4 (v224)
The u138 Chica/Fredbear thread replaced `SHOP.ALL_NIGHTS_PASS` in `PlaceConfig` with the u137 comment (v223). Then this thread made the same comment edits as Nights 1-3 (`PlaceConfig` header, `TitleService`, `GameLoop`, `JourneyService`), backup `ServerStorage.Backup_u137_Keycard`, saved v224. Grep clean.

## Left on purpose
- `ServerStorage.OldScripts.LobbyHUD_v1` / `LobbyHUD_v2` (disabled old copies) still say LOCKED / MASTER KEYCARD. They never run; originals are not deleted (repo rule).
- "gold keycard" in the Manager uniform description is a costume prop, not the pass.
- REWARDS.EXE "unlock" wording is about playtime rewards; Scaredex "locked" is about un-logged animatronic cards. Neither is about nights.

## Checked
- Grep of every script in the Lobby and Nights 1-3 for `keycard`, `KEYCARD`, `AllNights`, `ALL_NIGHTS`, `ALL_OPEN`, `NightAccess`, `LOCKED`, `"locked"`, `unlock`, `open the next`, `Clear Night n first`, and every TextLabel/TextButton in the place for lock/keycard text. Only the items under "Left on purpose" remain.
- Lobby playtest in Studio, brand-new player (server set `NightsCleared`, `NightsTried`, `HardClears` to 0; `AllNights` and `AdminPass_keycard` absent): `NightAccess` gives Nights 1-4 `open` + `canPick true`, Night 5 `soon` + `false`. Client GUI scan: NIGHTS.EXE rows `[ OPEN ]` x4 + `[ COMING SOON ]`, new footer; SHOP.EXE tabs [1]-[4]; no keycard/lock text anywhere in PlayerGui. Screenshots looked at for NIGHTS.EXE and SHOP.EXE. No console errors.

## Not tested
- The elevator shift menu by walking in and pressing 1-4 (code path read: the only gate left is `r.open`, i.e. released); real teleport; two players; phone layout of the 4-tab row (u136's `fitWindows` scaling applies to the window, the tabs are offsets as before).


**u227 (22 Dec 2026, Brady):** one exception: a player who has never played a run can only pick Night 1. See `../lobby_rework/NEW-PLAYER-AND-RELEASE.md`.

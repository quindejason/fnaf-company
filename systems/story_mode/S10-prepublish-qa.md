# Story S10/S11: pre-publish QA and menu rebuild (21 Dec 2026, Brady's Claude)

**Start here to pick up Story Mode.** Story place 99397693698781 is at **v103, saved, NOT published**. Backups: `ServerStorage.Backup_s10_QA` (before QA), `Backup_s11_UI` (before the menu rebuild).

Brady asked for: a last check that Chapters 1-2 are ready, everything in the plan present, no stray prompts or lines, and (21 Dec, 22:40 ET) every menu opening the same way: opening one closes the others, nothing overlaps, the rest of the screen stays, all in FazOS.

## Menus (S11)
- **`ReplicatedStorage.FazMenus`**: one menu at a time. How to use it: `systems/fazos/README.md`, "One menu at a time". It knows nothing about Story, so the Lobby can use the same file.
- **`Story.Client.FazHud`** (`K`): HUD pieces in FazOS style. `K.reserve` = pixels at the top used by TASK.EXE and its meters, `K.vote` = bottom of VOTE.EXE while a vote runs, `K.top()` = where a window may start. Every window sets `app.top = K.top()` right before `app.show()`.
- Windows: BAG.EXE [V, L1], NOTEBOOK.EXE [N, R1], NAV.EXE [M, van only], VAN-OS.EXE (terminal), VOTE.EXE [Y, L2], and three the player can't dismiss: SHIFT.EXE (after dying), MISSING.EXE (case picker) and cutscenes (`Menus.block("cutscene", true)`).
- Messages and Sam's lines that arrive while a menu is open wait, and show after it closes.
- `StarterPlayerScripts.ChatAside` is gone: FazMenus does its job.

## Shop and gear (S10)
- VAN-OS has five apps: SHOP (supplies, van, crew, style), SELL, SHELF, R$, SETTINGS. 16 upgrades.
- Players start with a taser. The flashlight is always out and has no slot; what you hold is in the left hand, as in Classic. Loot goes to the bag, never to the item list.

## Checked in Studio, one player
| What | Result |
|---|---|
| Chapter 1 and Chapter 2 start to finish | pass |
| Cutscenes C1 to C4, walkie intro, skip buttons | pass |
| Case picker, continue, start over (wipes only that case) | pass |
| Every menu opened from every other one that can be open at the time | one window each time, HUD stays |
| Close with X, same key, click beside the window, gamepad B | pass |
| Dying or a cutscene with a menu open | menu closes, all comes back afterwards |
| Drop, sell all, notebook tabs, locker prompt, vote with a window open | pass |
| Phone size (854x402 window): map, notebook, terminal, bag, HUD, intro | fits |

## Not checked
- Two or more players (votes, shared clues, loot scaling, host leaving).
- A real phone and a real gamepad. D-pad movement inside the windows was not tried, only R1 and B.
- Sound by ear, a real teleport from the Lobby, frame rate on weak devices.
- SHIFT.EXE and VOTE.EXE at phone size.

## In the plan, not built
Playing as Golden Freddy after death; Brave difficulty; keeping the save when the host leaves; captions for sound cues; Archive collectibles; Uncle Ray's notes; radio news; walkie log tab; close-up card on pickup; Friendly Freddy; the 150 CR reward (`StoryCreditGrant`, needs quindejason). The Taser Turret and Glamrock passes do nothing in Story. Lockpicks open strongboxes, not rooms.

Changed from the plan with Brady's OK: Foxy in Chapter 2 at every crew size, Freddy's speeds, no roles, Motion Scanner $600, dear permanent items, gold outline on clues.

## Before publishing (needs quindejason's OK)
1. `SAVE_STORE` from `StorySave_dev_v1` to `StorySave_v1`, in Story `Story.Config` **and** the Lobby's `LobbyRework.Config`.
2. `StoryFlags.STORY_OPEN` true. Lobby: `StoryOpen` on and the `LobbyRework` attribute `Enabled` true.
3. Clear the workspace attributes `DevLobby` and `DevStoryCard` (Lobby), `DevStorySlot` and `DevTouchUI` (Story; clear since v103).
4. Robux product ids and the grant code: quindejason. Items with no id stay hidden.
5. Take the retired power items out of the old CR shop **and out of Story's own R$ page** (`Config.RobuxPasses` still sells five of them with real ids), and switch off their effects in Story. Do not paste product ids into Story before the revive tokens move out of the host's save. Details: `../monetization/CONFLICTS_ACROSS_MODES.md` rows 1 to 8.
6. Publish Lobby, Story **and Nights 1-4** together: the nights carry the new `ServerScriptService.BoardScores` for the leaderboards (N1 v422, N2 v357, N3 v235, N4 v231).
7. Chapter 3 stays closed with `OPEN_CHAPTERS` = 2 (Story) and `OpenChapters` = 2 (Lobby).

## Test helpers
- Workspace attributes, set in Edit and cleared before saving: `DevStorySlot` = 1-3 skips the case picker, `DevStoryHost`, `DevStoryNew`, `DevTouchUI` = true shows touch controls.
- `ServerStorage.StoryDev:Fire(cmd, player, arg)`: reset, unlock, intro, cash, dump, collect, wake, hunt, freddyTo, foxy, age, grant.
- HUD: on the server, `Story.Remotes.Event:FireClient(player, "toast", text)`, or `"vote"` with the fields from `Votes.payload` (all of them, or `StoryHud` errors every frame).

## Traps
- `require()` of a UI module from the Studio MCP makes a **second copy** of it. A second FazMenus takes over the gamepad B button. Restart Play afterwards.
- A ScreenGui that was never enabled reports 800x600 for one frame. Size windows after enabling it, and cancel a running open tween when the window refits.
- `GetGuiInset` is 58 px here: a gui with `IgnoreGuiInset` and one without differ by that much. VOTE.EXE ignores it, the toast does not.
- After a camera shot from the MCP the camera stays Scriptable until you reset it.
- Prompts only fire while shown: stand close and look at them.
- Shrink the Studio window for phone tests and maximize it again after. Screen captures don't show Roblox's own chat and player list.
- One Roblox account can be in one Studio session of a place. Opening it elsewhere throws the first one out.

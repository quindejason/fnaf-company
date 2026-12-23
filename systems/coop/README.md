# Several players at once (release pass, 23 Dec 2026, for Brady)
Brady: "handle any edge cases with multiple players, like two people cant work on the same puzzle thing like generator at the same time". Saved, **not published**.

## Nights 1-4 (u236)
Someone who leaves the game while carrying scrap drops every piece where they stood; it used to vanish. `GameLoop`: `dropHeld(plr, left)`, `lastStood` (position every 0.5 s) and `PlayerRemoving`. The position has to be remembered because the character is already gone when `PlayerRemoving` runs. Patch: `u236_drop_on_leave.lua` (run once per Night in Edit). Backup: `ServerStorage.Backup_u236_DropOnLeave`. Passed in Nights 1, 3 and 4; installed but not tried in Night 2.

## Story, checked with real Studio test clients
| Case | Result |
|---|---|
| Two players, one locker or one generator | one at a time, the prompt is off for the others |
| The worker dies or leaves | the generator is free again |
| Host leaves in the middle of a chapter | crew back to the van, the next player is host, their save loads |
| Someone joins late | lands beside the crew with the right goal |
| Clues | one pickup counts for everyone |
| One player down | wakes at the van, the crew keeps its progress |
| Everyone down | the chapter restarts, the generator can be used again |

Not tested: two presses in the very same frame, a teammate buying a revive, live servers.

## How to run a two-player test
About 8 GB of memory must be free. `StudioTestService:ExecuteMultiplayerTestAsync`, then `AddPlayers(1)`, `LeaveTest`, `EndTest` from the test server.

# Lobby rework for the Story update (progress doc)

Written 21 Dec 2026 by Brady's Claude (lobby thread). A new chat can continue from this file alone.
Plan: `systems/REWORK_MASTER_PLAN.md` (C6, C9, C16, C20, C29, s4c, s6). Lobby place 105872289367070.

## State
Built and saved in Studio. **Not published. Switched off**: with the switch off the live lobby plays exactly as before (play tested).

- **Switch:** `ReplicatedStorage.LobbyRework` attribute `Enabled`. Studio only test: workspace attribute `DevLobby = true` (add `DevStoryCard = true` to see the pop-up again). Turn both off after testing.
- **Code:** `ServerScriptService.LobbyReworkServer` (+ child `Layout`), `ReplicatedStorage.LobbyRework.Client`, `ReplicatedStorage.LobbyRework.Config` (prices, ids, flags).
- **Models:** `ServerStorage.LobbyRework.World` (Trucks, Backstage, Boarded, PlayBoard), `Kit.StoryTruck` (copied from the Story van).
- **Two small edits to live scripts** (no effect while off): `QueueService` skips queues with attribute `Closed`; `HallOfFameService` knows the `rank` board and `Sealed` pedestals.
- **Backups:** `ServerStorage.Backup_u138_LobbyRework` (both scripts and a copy of `workspace.Lobby`). The Lobby copy can be removed before publishing if Jason wants a smaller place.
- **How it applies:** at server start `Layout.apply()` moves things that must make room far under the map (never deletes or reparents them) and clones `World` into `workspace.Lobby.Rework`.

## What changes when on
- Story truck row (4 trucks, ramps) on the right. Walk in, pick 1 of 3 save cases (read from the Story save store), crew size, anyone or friends, DRIVE. Host needs 1 cleared night; guests do not.
- Elevators A and F boarded up. STAFFING booth gone (role shop retired), Outfitters moved to its spot.
- Backstage: sealed brick annex on the left with barricade, light through the door, hum, a child's drawing, COMING SOON.
- PLAY board by spawn and a PLAY.EXE with three mode cards.
- SHOP.EXE with tabs; Glamrock Freddy opens the same shop; "CR ITEMS" opens the old shop.
- MISSING.EXE dock button replaces GLAMROCK.EXE. New Story update pop-up replaces the Night 4 one.
- Boards: Top Rank is live; Nights Survived, Fastest Clear and Act 1 Solved are shown as not yet open.
- First-time players get a trail to the nearest open elevator (replaces LobbyGuide).

## Launch day checklist (needs Jason)
1. Create the products and passes that have id 0 in `Config` (Act 1 Pack, Revive Pack x5, Uniform Set, Van Paint, Walkie Skin, Notebook Cover, Lantern Beam) **and write the code that grants them** (not built).
2. Take retired power items off sale (C6/C14). The old shop's ITEMS tab still sells them until then.
3. Set `Config.SaveStore` to the store the live Story place writes (`StorySave_v1`), `Config.StoryOpen = true`, `Enabled = true`.
4. Publish Lobby and Story together.

## Still to do
- **Story place must read the lobby's TeleportData** (`storySlot`, `hostUserId`, `partySize`). Today it shows its own slot picker again, which works but asks twice.
- Career "nights survived", fastest clear and Act 1 times need the night and Story places to write their stores (names in `Config.Boards`).
- The boss intro (`ReplicatedStorage.CompanyIntro`) is owned by the cutscene thread and was not touched. The pop-up waits for it to finish.
- Archive (clue) app from the plan s6 is not built.

## Decisions (Brady or Jason can overrule)
- Built in the Lobby place behind a switch instead of inside the Story place first (other sessions were working in the Story place).
- Things are moved under the map rather than removed, so other scripts keep working and one switch undoes it.
- Kept the playtime board (not in the plan's list, not retired either); "Most Feared" is not shown yet.
- Credit packs are shown in the new shop with their existing product ids; placeholders show SOON and never prompt.

## Not tested
Two or more players (friends-only, host hand-over, full truck), a real teleport, a phone, a gamepad, sound by ear, a real purchase.

## Map check
MapAudit on the lobby: everything it flags in the new pieces is inside the copied Story van model (540 overlaps of its own trim), nothing else after the last fix. The lobby's older findings are unchanged.

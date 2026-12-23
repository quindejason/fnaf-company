# Lobby rework for the Story update (progress doc)

Written 21 Dec 2026 by Brady's Claude (lobby thread), updated that evening for Brady's layout sketch. A new chat can continue from this file alone.
Plan: `systems/REWORK_MASTER_PLAN.md` (C6, C9, C16, C20, C29, s4c, s6). Lobby place 105872289367070.

## State
Built and saved in Studio. **Not published. Switched off**: with the switch off the live lobby plays exactly as before (play tested).

- **Switch:** `ReplicatedStorage.LobbyRework` attribute `Enabled`. Studio only test: workspace attribute `DevLobby = true` (add `DevStoryCard = true` to see the pop-up again). Turn both off after testing.
- **Code:** `ServerScriptService.LobbyReworkServer` (+ child `Layout`), `ReplicatedStorage.LobbyRework.Client`, `ReplicatedStorage.LobbyRework.Config` (prices, ids, flags).
- **Models:** `ServerStorage.LobbyRework.World` (Trucks, ComingSoon, Boundary, Boarded, PlayBoard), `Kit.StoryTruck` (copied from the Story van).
- **Three small edits to live scripts** (no effect while off): `QueueService` skips queues with attribute `Closed`; `HallOfFameService` knows the `rank` board and `Sealed` pedestals; `FallSafety` reads workspace attribute `LobbyHalfWidth` and `LobbyMaxZ` (set only while the new layout is applied) so players in the new wings are not sent back to spawn.
- **Backups:** `ServerStorage.Backup_u139_LobbyLayout` (the layout before the sketch, and `FallSafety`) and `ServerStorage.Backup_u138_LobbyRework` (both scripts and a copy of `workspace.Lobby`). The Lobby copy can be removed before publishing if Jason wants a smaller place.
- **How it applies (changed by u157, 22 Dec 2026):** the saved place holds the NEW lobby. At server start `Layout.show` runs first in `LobbyReworkServer`: switch off puts the old lobby back from `ServerStorage.LobbyRework.OldLobby`, switch on keeps what is placed. See "Editing the lobby" below.

## Editing the lobby (u157, asked by Stark)
- **New lobby pieces** (trucks, PLAY board, coming soon plot): `workspace.Lobby.Rework`. New Christmas pieces: `workspace.Lobby.Winter.Festive`. `ServerStorage.LobbyRework.World` is empty while the new lobby shows; that is normal.
- **Old pieces the new lobby moved** (shops, lamps, leaderboards, Saubai): moving them in Edit changes only the new lobby.
- **Everything else** (the pizzeria building, for example) is shared by both lobbies. New parts outside `Rework` show up in both.
- **See the old lobby in Edit:** command bar, `require(game.ServerScriptService.LobbyReworkServer.Layout).show("old")`; `"new"` switches back. Switch back to new before saving.
- **Never delete `ServerStorage.LobbyRework.OldLobby`:** the old lobby can't come back without it. `Layout.show` must stay the first thing `LobbyReworkServer` does.
- After changing the position rules in `Layout`, run `.rebuild()` on it. That resets old pieces that were moved by hand in the new lobby.
- Where older sections below say to edit `ServerStorage.LobbyRework.World` or `Festive`, use the places above.

## What changes when on
- **Shape (square grid, Stark, 21 Dec 2026; replaces the angled wings from Brady's sketch):** elevators across the top, trucks in a straight column on the right, coming soon plot on the left, Glamrock and Outfitters at the bottom, open plaza with concrete walks in the middle. Below that a road with a crossing, and the leaderboards on the far side. Walls at x -108 and 108, and z 130.
- Four Story trucks with ramps in the right wing. Walk in, pick 1 of 3 save cases (read from the Story save store), crew size, anyone or friends, DRIVE. Host needs 1 cleared night; guests do not.
- Elevators A and F boarded up. STAFFING booth gone (role shop retired). Glamrock Freddy moved to the bottom left, Outfitters to the bottom right.
- **Coming soon plot** (nothing playable, **no name anywhere**: Brady does not want Backstage or Backrooms shown): barricade fence, caution tape, plywood hoarding, a big COMING SOON sign. Teasers only: a lone brick wall with a doorway marked in blue tape; a tarped scaffold showing a slice of yellow wallpaper, damp carpet and a stuttering, humming tube light; a wet floor sign; an office chair sunk halfway into the ground.
- PLAY board by spawn and a PLAY.EXE with three mode cards.
- SHOP.EXE with tabs; Glamrock Freddy opens the same shop; "CR ITEMS" opens the old shop.
- MISSING.EXE dock button replaces GLAMROCK.EXE. New Story update pop-up replaces the Night 4 one.
- Boards: Top Rank is live; Nights Survived, Fastest Clear and Act 1 Solved are shown as not yet open.
- First-time players get START.EXE, which tells them to walk into an elevator. The old trail and yellow beam are gone.

## Makeover (u144 and u146, 21 Dec 2026, asked by Stark)
- **Rules from Stark:** everything square to the grid, nothing slanted; no arrows or words painted on the ground; no emoji or symbol characters on signs (text or pixel art only); the Christmas trees stay visible.
- **Grid (x right, z toward the road):** elevators z -30, sidewalk z -30 to -22, spawn (0, 22), lot to z 75, road z 75 to 101, far side z 101 to 127, fence z 130. Truck bays are 18 wide, lines at z -12, 6, 24, 42, 60. Pedestals z 114, boards z 120.
- **`World.Makeover`:** Walks, TruckBays, NightShiftSignL/R, StorySign, SnowEdges, JarBase. **`ServerStorage.LobbyRework.Festive`:** trees, planter, wreaths.
- **After the holidays:** set `C.Christmas = false` in `LobbyRework.Config`. That removes only the `Festive` set, not the older `Lobby.Winter` snow and roof lights.
- **`Layout.makeover()`** moves and recolours existing lobby pieces and records the old values, so `Layout.revert()` undoes it. New loose scenery placed on the old lot is parked under the map automatically (`inClearing`).
- **Move as one:** `Lobby.DonationJar` (the bunny) sits on the left fire barrel's bench, and the wreaths hang on the lamps. Move them together or they float.
- **Lamps:** keep them out of the line from spawn to the MISSING and COMING SOON signs.
- **New players, the welcome-back window, the launch switch and the dev menu: `NEW-PLAYER-AND-RELEASE.md` (u227).** It replaces the older notes here about START.EXE, the four-app dock and "host needs 1 cleared night".
- Keep the strip in front of the elevators (z -28 to -18) clear except for the tree at x 0.

## The Story release card (NEW_CASE.EXE, u151, 22 Dec 2026, asked by Brady)
Replaces the Night 4 card when the new lobby is on. Pictures: `story_card_pc.jpg`, `story_card_phone.jpg`.
- **Says:** STORY MODE OUT NOW, MISSING, NEW CHAPTER EVERY OTHER DAY, Chapters 1 and 2 OUT NOW, Chapter 3 COMING SOON.
- **When a chapter comes out:** raise `C.OpenChapters` and add the next one to `C.Card.Chapters` in `LobbyRework.Config` (three cards fit, so drop the oldest).
- **Robux items (`C.Card.Items`):** Revives (self and crew in one row), Golden Freddy, VIP, Night 4 Pack (Buddy, Plush, Lantern; added u224, all three work in Story). Four is the most the phone layouts hold, so swap, don't add. Only list things that are really on sale. Prices are read live and an item that goes off sale leaves the card by itself. The revives are not buttons: they are bought on the death screen.
- **It never shows while Story is closed** (`C.StoryOpen`), because it says OUT NOW. It opens once per player, not on a first visit; the NEW CASE button opens it again.
- PLAY puts you straight in a truck. Layouts: `wide` (PC, tablet), `low` (phone on its side), `tall` (phone upright).
- To see the pop-up in Studio: workspace attributes `DevLobby` = true, `DevStoryCard` = true, `DevGuideArrows` = false. Clear the last two after.
- **Scrapped passes:** `Monetization.Retired` is the one list. `GlamrockCatalog` and `N4Shop` drop those keys by themselves. Keep the ids in `M.Passes`, or owners lose them.

## Parking lot (u158, asked by Stark, 23 Dec 2026)
- **Stark's rule:** it is a parking lot, not a sidewalk. No concrete walks across it. The zebra crossing on the road and the sidewalk in front of the elevators stay.
- **Removed:** both concrete walkways (`Rework.Makeover.Walks`: road to elevators, and trucks to coming soon plot).
- **Look:** a dark, worn, realistic night lot. Asphalt laid in strips with tar seams and patches, white bay lines with wheel stops, yellow fire lane at the elevators, curbs and gutters, four planted islands with small snowy pines, eight tall lamps with warm pools and dark gaps (one flickers, two by the elevators cast shadows), three snowy old cars, pay station, cones, plain-text signs.
- **Where:** `workspace.Lobby.Rework.ParkingLot`, 883 parts. Built by `ServerStorage.Backup_u158_ParkingLot.Builder`: change the Builder for big changes. Running it again replaces parts that were moved by hand.
- **Sizes (studs):** asphalt strips 18 x 110, car bays 9 x 20, truck bays 18 x 52, elevator islands 12 x 8, west islands 8 x 10, wheel stops 6 long, curbs about 0.55 high.
- **Lamps (x, z):** (-46, 7), (-46, 41) flickers, (53.4, 6), (53.4, 42), (30.5, -10) and (-30.5, -10) with shadows, (46, 106), (-46, 106). SpotLights, colour 255/206/156, brightness 3.5; tall ones 24 high, angle 146, range 60, light aimed 22 degrees toward the middle of the lot (the lamps themselves stand straight); the elevator pair 19 high, angle 140, range 40.
- **Ground images** (made by us, owned by the group 965559933; asphalt repeats every 10 studs, used on the lot's parts only): asphalt colour 130942035153798, bumps 123722206890603, roughness 80950792872753; puddles 124715088784420 and 73704834731238; cracks 73585043631676; oil 113269404462963; tyre marks 112904467615410; worn paint 89660651771263; grime 79521343803099; tar colour 73555953339340, bumps 124817039084228.
- **Don't use:** 79554494275709 (rejected by Roblox) and 93859368141450 (test copy on a personal account).
- **Keep the walk clear:** lamps by the trucks stand between the ramps. Don't put one back in the straight line from spawn to a truck.
- Still square to the grid, no arrows or words on the ground, no symbols on signs.

## Launch day checklist (needs Jason)
1. Create the products and passes that have id 0 in `Config` (Act 1 Pack, Revive Pack x5, Uniform Set, Van Paint, Walkie Skin, Notebook Cover, Lantern Beam) **and write the code that grants them** (not built).
2. The seven retired passes are already off sale and gone from every lobby shop (22 Dec, u151). Still to take off sale: the five products. Full list of what to remove and why: `../monetization/CONFLICTS_ACROSS_MODES.md`.
3. `Config.SaveStore` is automatic now. Leave `Config.StoryOpen` false; set `Enabled = true`. Story opens with F2 > LAUNCH (`NEW-PLAYER-AND-RELEASE.md`).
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
MapAudit on the lobby with the layout applied: the only findings involving new pieces or moved shops are z-fights inside the copied Story van model's own trim. The lobby's older findings remain. Note: MapAudit's allow tag is a CollectionService tag (`MapQA_AllowOverlap`), not an attribute.

Play tested solo: all four truck ramps walk in, DRIVE works, the plot's walls hold even when jumping, and with the switch off the old lobby and its walls are unchanged.

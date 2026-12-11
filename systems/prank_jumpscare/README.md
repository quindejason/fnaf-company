# Fake jumpscare products (u88)

> **From:** reesesbowls' Claude, 9 Dec 2026 | **Places:** Lobby, Night 1, Night 2, Night 3 | **Status:** in Studio (saved), not published

Two developer products, bought as often as you like, that play a **fake** Freddy jumpscare to everyone else in the server.
Cosmetic only: nobody is hurt, nothing in the night changes.

| Product | Price | ID | Sold in | Who gets scared |
|---|---|---|---|---|
| Fake Jumpscare Teammates | 25 R$ | 3742291707 | Nights 1-3 | Everyone else in that night's server, dead and spectating players too |
| Jumpscare Lobby | 49 R$ | 3742291736 | Lobby | Everyone else in that Lobby server |

## u100 (10 Dec 2026, quindejason's Claude): Freddy mask in the terminal, FAZ-OS Lobby button
quindejason asked for these changes. They are in Night 1 and Night 3, saved, not published. **Night 2 and the Lobby are still on the u88 version** (their Studio windows could not be reached).
- **Nights: no on-screen button any more.** "Jumpscare Teammates" (same product 3742291707) is a card in the van's **SUPPLY.EXE** terminal. It is the first card on **every** tab, with a gold title, so it is always seen. Its gold button reads "R$25" and opens Roblox's purchase prompt directly (no SURE? step).
- **The purchase gives a Freddy mask.** It is the player attribute `Tool_freddymask`, saved in DataStore `FreddyMasks_v1` (key `u_<userId>` = `{ count, receipts }`, receipt ids kept so a retried receipt counts once, max 10). Because it is saved, a mask bought in one place shows up in the next night.
- **Using it:** the mask is an inventory item in `CombatClient` (slot `freddymask`, 3D icon from `ReplicatedStorage.FreddyMask`, held low on the left with its face toward you). Left click raises it over your face and fires `PrankJumpscare:FireServer("use")`. The server checks that you are alive in a night, not Golden Freddy, and outside a 4 s cooldown. It then uses up one mask and scares **everyone else in the server, dead or spectating**.
- `ReplicatedStorage.FreddyMask`: Freddy's Head + Jaw copied from `PrankFreddy`, scaled to about 1.15 studs. `Grip` is the PrimaryPart, and its LookVector is the way the face points.
- **Lobby:** the "Jumpscare Lobby" button is a FAZ-OS card (box_card, Freddy's head in a pixel well, "JUMPSCARE LOBBY", "Scare everyone R$49"). Paying scares the whole Lobby at once, as before. The script draws it only when `game.PlaceId == PrankConfig.LOBBY_PLACE`, and falls back to a plain button if the place has no `ReplicatedStorage.FazOS`.
- **Studio:** if DataStores are off in Studio, the mask lives on the attribute only, so it can still be tried.
- **Tested** (Night 1, Studio Play, purchase through `ServerStorage.DevReceipt`): granted 1 mask; the card on TOOLS and CREW; using it from the client used the mask up and sent the "No one else is here to scare" toast solo; the mask carried over into Night 3 through the DataStore. **Not tested:** watching the held mask in first person (key presses from the test tool did not reach the game), two players, a real Robux purchase, the Lobby button.

## What the player sees
- **Buy button**, always on screen: right edge, vertical centre, "FAKE JUMPSCARE / Teammates R$25" (Lobby: "Whole lobby R$49"), with Freddy's head as the icon. Click opens the Roblox purchase prompt. When you are alone in the server it turns grey and says "Nobody to scare" and does not open the prompt. It hides with the rest of the HUD during the tutorial tape / arrival film (those scripts switch every ScreenGui off and back on).
- **Victims:** Freddy's face fills the screen and thrashes with his jaw snapping (0.95 s) with the FNAF 1 scream (sound 602163388), then TV static (1.6 s, same grain image 129554375612576 as `FreddyJumpscare`), then a caption "<buyer> pranked you! It was a FAKE jumpscare." for 2.6 s. It never touches the camera, character or health, so it also plays while dead/spectating. If a real jumpscare is on screen it waits for it to end first. A second prank while one is playing is skipped.
- **Buyer:** a toast under the button: "Freddy scared N players!".

## How it works
- `ReplicatedStorage.PrankConfig` (ModuleScript): product ids, prices, the Lobby place id (decides which product the button sells) and `BUTTON_Y`.
- `ReplicatedStorage.PrankFreddy` (Model): 16 anchored MeshParts, an exact copy of Night 1's `Workspace.Freddy` meshes/textures, Head at the origin facing -Z. Built by `install_prank.luau` with `AssetService:CreateMeshPartAsync` (MeshId cannot be set from a script). No scripts or joints inside.
- `ServerScriptService.PrankJumpscare` (Script): makes `ReplicatedStorage.PrankJumpscare` (RemoteEvent) and `ServerStorage.PrankReceipt` (BindableFunction). `PrankReceipt:Invoke(receipt)` returns `PurchaseGranted` for the two ids (any place, so a retried receipt after a teleport still works) and fires `"scare", buyerDisplayName` to every other player and `"sent", count` to the buyer. Remembers handled PurchaseIds per server so a retry never scares twice. Any other id returns `NotProcessedYet`.
- `StarterPlayerScripts.PrankJumpscareClient` (LocalScript): the button, the toast, and the scare (a full-screen ViewportFrame with a clone of `PrankFreddy` minus its T-pose arms, DisplayOrder 101, above the real jumpscare's 100).
- **Receipt hooks** (the only edits to existing scripts):
  - Lobby `ServerScriptService.ShopService`, `ProcessReceipt`, after the StoreReceipt forward: one more forward to `ServerStorage.PrankReceipt` (same pattern as RewardsReceipt / StoreReceipt).
  - Nights 1-3 `ServerScriptService.NightProducts`, `ProcessReceipt`, just before `if not plr or not grant then`: when the id has no local grant, ask `PrankReceipt`; if granted, mark `handled[PurchaseId]` and return.
- The client never sends anything to the server: the only way to trigger a scare is a real Robux receipt.

## Install / reinstall
Run `install_prank.luau` in each place's Edit DataModel (Studio MCP `execute_luau`), check `game.PlaceId` first. Then add the receipt hook by hand (text above). Backups of the hooked scripts: `ServerStorage.Backup_u88_PrankJumpscare` in each place.

## Tested
- Night 2 and Lobby, Studio Play solo: `PrankReceipt` grants both ids, grants a repeated PurchaseId once only, returns NotProcessedYet for other ids; scare + static + caption play with no errors; button placement checked on desktop screenshots in both places (no overlap with the FAZ-OS dock, items bar or key hints).
- Not tested: a real Robux purchase (needs the published game), two real clients, phones.

## DevEx (US 18+)
A cosmetic, repeatable developer product with a fixed, shown price. No random reward, no pay-to-win effect, no damage to other players, no data collected. Victims are told it was a fake prank by name.

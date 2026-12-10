# Dev menu (F2): Robux items free for devs (u96)

Asked by Stark (10 Dec 2026): "make sure all devs have every gamepass unlocked, and give us a button in the f2 dev menu that lets us turn into golden freddy in whatever game were in, and also lets us give ourselves any dev product".

Who counts as a dev: each place's `ServerScriptService.DevTools` `isDev()` (place creator / group rank 254+; everyone while testing in Studio). It sets the player attribute `IsDev`. Every command below is checked again on the server.

## 1. Devs own every gamepass (data-driven)
- `ServerScriptService.MonetizationService` (all four places): `syncDevPasses(plr)` sets `Pass_<key> = true` for every key in `ReplicatedStorage.Monetization.Passes` (id not 0) when `IsDev` is true. It runs on join and whenever `IsDev` or `DevPassesOff` changes.
- **A new gamepass needs nothing extra**: add its key + id to `Monetization.Passes` and check ownership with `M.owns(plr, key)` or the `Pass_<key>` attribute (never `UserOwnsGamePassAsync` directly). Taser Turret (`taser_turret`) and Infinite Taser (`inf_taser`) are covered this way.
- Lobby only: `DevTools.devAllPasses` also gives the Master Keycard (`AdminPass_keycard` + `AllNights`) and every Robux OUTFITTERS costume / emote (`AdminPass_<id>`, refreshed through `StoreGrant`), from the existing `allPassKeys()` (u74). Session only: nothing is saved to `AdminPasses_v1`.
- F2 "All gamepasses" toggle (`dev_passes`, attribute `DevPassesOff`): takes back only the passes given this way, re-checks real ownership (and `AdminPasses_v1` in nights), and unequips a beam / uniform / VIP tag the dev no longer owns. Lobby: Robux costumes / emotes stay unlocked until you rejoin.

## 2. Become Golden Freddy (Nights 1-3)
- F2 "Become Golden Freddy" -> DevTools `gf_become` -> `ServerStorage.GoldenFreddyRevive:Invoke(plr, { dev = true })`. `GoldenFreddyService.eligible(plr, dev)` skips only the "nobody left to hunt" check for devs, so it works solo. It still needs a playing round and not hiding / knocked down. Works alive or dead (same transform as the u92 button).
- F2 "Stop Golden Freddy" -> `gf_stop` -> `Invoke(plr, { stop = true })` -> `endGF(plr, "dev menu")`, then DevTools revives the dev as a survivor.
- Purchases still call `Invoke(plr)` with no options; nothing changed for them. The BindableFunction is server-only, so a client can't pass `dev = true`.
- Lobby: no Golden Freddy there (he only exists in a night), so the lobby panel has no such button.

## 3. Give yourself any developer product, free
- F2 section "Dev products: click = get it free": one button per developer product of the experience, read live with `MarketplaceService:GetDeveloperProductsAsync()` (cached 60 s, field `ProductId` = the id ProcessReceipt sees). New products (e.g. Friendly Animatronic) appear by themselves; "Reload product list" refreshes.
- Click -> DevTools `give_product <id>` -> builds a receipt `{ PlayerId, ProductId, PurchaseId = "DEV-<guid>", CurrencySpent = 0, ... }` and calls `ServerStorage.DevReceipt:Invoke(receipt)`.
- `DevReceipt` is the place's one ProcessReceipt function itself: `NightProducts` (nights) and `ShopService` (Lobby) now define `local function processReceipt(r)`, set `MarketplaceService.ProcessReceipt = processReceipt`, and bind `DevReceipt.OnInvoke = processReceipt`. So the free grant runs exactly the code a real purchase runs, including the forwards (PrankReceipt, RewardsReceipt, StoreReceipt). A product this place doesn't handle answers "isn't used in this place" (e.g. Second Shift in the Lobby, Pocket Change in a night).
- **A new developer product needs nothing extra** as long as its grant is reached from the place's ProcessReceipt (a GRANT entry in `NightProducts`, or a ServerStorage BindableFunction that ProcessReceipt forwards to).
- Real effects: CR packs and tips are recorded like real purchases (CR goes to the dev's saved balance).

## Files changed (backups `ServerStorage.Backup_u96_DevMenu` in each place)
- Nights 1-3: `DevTools`, `DevPanel`, `MonetizationService`, `NightProducts`, `GoldenFreddyService`. Applied with `install_u96_nights.luau` (exact-text patches, dry run first, skips a script that already has u96).
- Lobby: `DevTools`, `DevPanel`, `MonetizationService`, `ShopService`.

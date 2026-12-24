# u135: Flashlight Color Switcher, VIP bundle, Glamrock Freddy prices, codes

20 Dec 2026, asked by Hannah (relayed by the coordinator), built by Hannah's Claude. Saved in Team Create in all five places, **not published** (needs quindejason). Versions: **Lobby v528, Night 1 v409, Night 2 v346, Night 3 v223, Night 4 v212.** Each place has `ServerStorage.Backup_u135_Shop` with the pre-change scripts (disabled).

## What Hannah asked for (final version, after her own edit)
1. Remove every flashlight colour pass. Replace them with one **Flashlight Color Switcher** pass (49 R$): pick any colour, switch any time. Anyone who owns any old colour pass gets it.
2. **Glamrock Freddy:** keep the Friendly Animatronic developer product but at **59 R$**. Add a permanent **Glamrock Freddy** pass at **199 R$**. He is **not** in VIP.
3. **VIP = 199 R$ bundle:** everything VIP already gave, plus Color Switcher, Freddle Buddy (permanent), Christmas tree flashlight skin, and **one Chica's Cupcake use per night run** (as if bought with credits). The cupcake is not a pass grant.
4. Codes: **FRIENDLY** = one Glamrock Freddy figure; **MISSING** = one saved revive (u241; it replaced NIGHT4 = 400 credits). One use per player.
5. Verify that a credit-bought cupcake disappears after one use.

## Roblox site (Open Cloud, 20 Dec)
| Item | Id | Price | State |
|---|---|---|---|
| Flashlight Color Switcher (pass) | 2132008739 | 49 R$ | New, on sale, **default icon**: upload `icon_beam_switcher.png` in Creator Dashboard |
| Permanent Glamrock Freddy (pass) | 2130226617 | 199 R$ | New, on sale, **default icon**: upload `icon_glamrock_perm.png` |
| VIP (pass) | 2107282959 | 199 R$ (was 149) | Description rewritten as the bundle (checked) |
| Friendly Animatronic (product) | 3742605118 | 59 R$ (was 80) | PATCH returned 204 (price not re-read) |
| All Beams / Red / Green / Purple / Gold | 2105740951 / 2108716328 / 2103970999 / 2107624565 / 2108074474 | n/a | `isForSale=false` (checked). Not deleted: owners keep them and get the switcher |
Icons could not be uploaded through the Studio MCP (`open_cloud_invoke` file upload refused the OneDrive path: "not a file or inside a directory shared with the Assistant"). PNGs are here and on the PC in `RobloxGames/n4_robux/icons`.

## How it works (scripts patched in all five places unless noted)
### `ReplicatedStorage.Monetization` (`mon_patch.lua`)
- `M.Passes`: the `beam_*` keys are gone; added `beam_switcher = 2132008739`, `glamrock_perm = 2130226617`.
- `M.LegacyPasses = { beam_red, beam_green, beam_purple, beam_gold, beam_all }` with the old ids (ownership still checked so owners are migrated).
- `M.Bundles = { vip = { "beam_switcher", "freddle_buddy", "xmas_tree" } }`.
- `M.BeamPresets`: 12 hex swatches for the picker.
- `M.normBeam(hex)`: validates `"#rrggbb"`, brightens to HSV value >= 0.45 (so nobody picks an invisible black beam). Returns nil for junk.
- `M.Beams` has a metatable: `M.Beams["#rrggbb"]` returns `{ name = "Custom", color = Color3 }`. So every existing consumer (Lobby `FlashlightService`, night `Flashlight`, `OtherFlashlights`) handles custom colours with no change.
- `M.owns(plr, key)`: any `beam_*` key maps to `beam_switcher`; then checks `Pass_<key>` attribute, the N4 pack, bundles, legacy passes.
### `ServerScriptService.MonetizationService` (`ms_patch.lua`)
- `checkPass` also checks `M.LegacyPasses` ids (`UserOwnsGamePassAsync`).
- `applyBundles(plr)`: when `Pass_vip` is true, sets `Pass_beam_switcher`, `Pass_freddle_buddy`, `Pass_xmas_tree` to true and remembers which it set (`BundleGave_<item>`), so turning VIP off only takes back what the bundle gave. `watchBundles` reruns on `Pass_<bundle>` change.
- `migrateBeams(plr)`: if any legacy beam pass is owned, grants `Pass_beam_switcher` and writes `BeamSwitcherGrant_v1["u_<userId>"] = true` (not written in Studio). Runs after the pass loop on join.
- Equip beam: `normBeam` + `owns("beam_switcher")`; the stored `Beam` attribute is the hex string. "standard" is always allowed.
### `ServerScriptService.CupcakeService` (nights only, `cc_patch.lua`)
- New mode `vip`. `modeOf`: pass, then vip (if `Pass_vip` and not `vipUsed[UserId]`), then charge.
- On release with mode `vip`: `vipUsed[UserId] = true`; at trip end it vanishes (same as `charge`).
- `RoundState` changing to `playing` from another state clears `vipUsed`, so each run gives exactly one (boolean, no stacking). Attribute `CupcakeVipFree`.
### `FriendlyFigureStore` / `FriendlyFreddyService` (`ff_patch.lua`; Lobby has only the store)
- `Store.free(plr)`: true if `Pass_glamrock_perm` and the free one isn't used this run. `Store.total` = saved figures + free. Attribute `FriendlyFree`.
- `spend` uses the free one first; `refund` gives it back. Reset on `RoundState` -> `playing`.
- `FriendlyFreddyService` uses `Store.total` for `Tool_friendly` and the deploy check.
### Lobby only
- `ServerStorage.CodeList`: `FRIENDLY = { friendly = true }`, `MISSING = { revive = true }` (u241, was NIGHT4).
- `ShopService.redeem`: new `entry.friendly` branch -> `grantFriendly` invokes `ServerStorage.FriendlyReceipt` with a fake receipt (`PurchaseId "code-FRIENDLY-<userId>"`, `ProductId = M.Products.friendly`), so the figure goes through the normal idempotent save. If it fails live, the code is un-marked so they can retry.
- `ReplicatedStorage.GlamrockCatalog`: Friendly item 59 R$ + second option `{ kind = "pass", key = "glamrock_perm", price = 199, title = "PERMANENT GLAMROCK FREDDY" }`.
- `StarterPlayerScripts.LobbyComputer` (`beams_page.lua`, `lc_patch.lua`): SHOP.EXE [4] BEAMS is now one Color Switcher row plus a picker (206 px saturation/value square, hue bar, 12 swatches, preview cone, hex label, "Wearing:", `[ APPLY COLOR ]` which prompts the purchase if not owned, `[ STANDARD ]`). Mouse and touch drag. PERKS row renamed VIP BUNDLE with the new text. STYLE.EXE beam tab shows one "PICK ANY COLOR" entry that opens the picker.
- `DevPanel` give list: Color Switcher and Perm. Glamrock instead of the beam passes.
- `N4LaunchPopup` What's New: 4 lines (Color Switcher; VIP bundle; Glamrock 59 R$ / forever pass; codes MISSING, FRIENDLY).

## Gotcha found
`InputObject.Position` is already in the same space as `GuiObject.AbsolutePosition` (even with `IgnoreGuiInset = true`), so the picker uses `pos - AbsolutePosition` with no inset maths. `UserInputService:GetMouseLocation()` is the one that includes the 58 px inset.

## Tests (Studio, solo)
- Lobby: VIP on/off mirrors the three bundle attributes and takes them back; equip `#102030` -> brightened `#264d73`; equip "lol" refused; a legacy `Pass_beam_red` makes `owns(beam_switcher)` true; FRIENDLY 0 -> 1 figure, second use "You already used that code."; NIGHT4 +400 CR, second use refused; picker drag picked green, `Beam = #1de617`, server SpotLight (0.11, 0.90, 0.09); screenshots of picker and PERKS checked.
- Night 1: VIP gives `mode=vip, Tool_cupcake=1`; release near scrap -> trip ~15 s -> `mode=nil, tool=0, vipfree=false`; toggling VIP mid-run does not refill; `RoundState` results -> playing gives it back (1, not 2). Permanent Glamrock: deploy with `FriendlyFree=true` spent the free one and Freddy spawned. Night client flashlight resolves hex colours.
- Note: the test account owns the new passes (creator), so `DevPassesOff` doesn't turn them off; clear the attributes by hand when testing.

## Not tested
- Nights 2-4 playtest (same patch, same results on apply), two players, a real phone (touch drag), live purchases, the DataStore migration on a live server, credit cupcake live (code read only: `spend()` UpdateAsync before the trip, `charge` vanishes at trip end), the What's New pop-up height with 16 lines.
- Cupcake Companion pass (2116830417, 50 R$) is unchanged and not part of VIP.

## Files here
`mon_patch.lua`, `ms_patch.lua`, `cc_patch.lua`, `ff_patch.lua` (run via `night_all.lua` in each night), `backup.lua`, `beams_page.lua` + `lc_patch.lua` (Lobby UI), icons.

## 20 Dec 01:45 ET follow-up (Hannah: "make the necessary changes in Creator Dashboard", "make sure the descriptions are updated")
- Icons uploaded through Creator Dashboard in Chrome: Color Switcher (icon asset 139268477428231), Permanent Glamrock Freddy (126837553050486). Both still go through Roblox moderation.
- Descriptions updated (Open Cloud PATCH, all 204): VIP (now says "one free Chica's Cupcake use in every night you play"), Freddle Buddy and Christmas Tree skin ("Also included in the VIP bundle"), Infinite Taser (7 s -> 15 s, the real cooldown since u102/u103), Friendly Animatronic product (points to the permanent pass), Skip Next / Skip All Rewards (were empty), the 5 retired beam passes ("Retired. Owners automatically get the Flashlight Color Switcher for free.").
- How the icons were uploaded (no file-upload tool in Claude in Chrome): the JPEG's base64 was passed into the page with the javascript tool in 4 KB chunks, each checked with a char-code sum against the local file (retyping long base64 drops characters), then put on the page's `input[type=file]` with a `DataTransfer` and a `change` event, then Save.

# Robux and lobby items: conflicts across the modes

Written 21 Dec 2026 (ET) by Brady's Claude. **Jason's Claude (quindejason) owns monetization from here, Endless included** (Brady, 21 Dec 23:45 ET). This file does not design products or prices. It only lists where today's passes, products, codes and lobby items clash between modes, and the smallest fix for each.

Checked: `STATE.md` item tables, the plan docs, and the scripts in the open Story place (read only, 21 Dec about 23:45 ET, unpublished). **The Lobby and Night places were not open**, so their rows come from the notes: read those scripts live before editing. No script, pass or product was changed.

Names: "Classic" is Nights 1-4 (Night Shift). "Endless" is Harry's mode, called Backstage in older docs (never show either name in the game yet).

## 1. The rule every item has to fit
| Group | Classic | Story | Endless |
|---|---|---|---|
| Looks and pranks | works | works | works |
| Robux revives | works, as today | max 3 per player per run | max 3 per player per run |
| Old power passes and saved one-use items (owners only) | works, as today | off | off |
| Credits (CR) | spent here and in the lobby | never | Jason and Harry decide |
| Story cash | never | spent here only | never |

This is `systems/REWORK_MASTER_PLAN.md` C6, C11, C15 and C18, plus Brady on 21 Dec: scrap the cupcake pass and every pay-to-win pass sold in the lobby. It replaces the 20 Dec rule "every Robux item works in every mode".

## 2. The passes to retire
Take them off sale, never delete them. Owners keep them in Classic for good.

| Pass | Price | Key | Why it clashes |
|---|---|---|---|
| Cupcake Companion | 50 | `cupcake` | A free helper every run. Also double-sells with the credit cupcake and VIP's free one |
| Taser Turret | 149 | `taser_turret` | Free base defence in a base-defence mode. Does nothing in Story |
| Infinite Taser | 99 | `inf_taser` | Makes taser charges pointless. Endless may have no taser at all |
| Temu Flashlight | 89 | `temu_flashlight` | Better light and battery than anyone can earn |
| Permanent Glamrock Freddy | 199 | `glamrock_perm` | A free defender every run. Does nothing in Story |
| Bigger Backpack | 149 | `backpack` | Extra carrying in modes built on hauling. Double-sells with Story's $350 Bigger Bag |
| Motion Radar | 129 | `motion_radar` | Double-sells with Story's $600 Motion Scanner |

Products that go with them: +1 Taser (15), +3 Taser (35), Friendly Animatronic (59), Skip Next (25), Skip All (99). Already decided in the master plan (C8, C14, C16).

## 3. Conflicts
**Fix before publish** means a player could pay for something wrong.

### Fix before publish
| # | What clashes | Where | Smallest fix |
|---|---|---|---|
| 1 | **Story's van terminal sells five of the retired passes** (Backpack, Radar, Infinite Taser, Temu, Cupcake Companion) under the heading "PASSES - YOURS FOREVER, EVERY MODE". Their ids are real, so the buttons work the moment Story is published | Story `Story.Config.RobuxPasses`, `Client.TerminalUI` line 138 | Remove those five rows. Change the heading so it doesn't promise every mode |
| 2 | **Retired passes still give their power in Story** | See the list in section 4 | Ignore the seven keys outside Classic, in one place (section 4) |
| 3 | **The old lobby shop still sells the power items.** The new lobby's "CR ITEMS" button opens it, and Glamrock Freddy's old catalogue lists them too | Lobby `LobbyComputer` (SHOP.EXE ITEMS), `GlamrockCatalog`, `CupcakeShop(Client)`, `ShopCatalog`, Night 4 pop-up | Remove those entries on publish day, together with taking the passes off sale on the dashboard **DONE in the Lobby, 22 Dec (u151, saved, not published). The Night places were not touched: their SUPPLY.EXE copy of `N4Shop` may still list Motion Radar** |
| 4 | **Revive tokens bought in Story are kept in the host's save file.** A guest who buys the 99 R$ pack loses it when they leave, and "start over" deletes it. A pack bought in the lobby would not reach Story at all | Story `StoryProducts` (`data.tokens`) | Keep tokens on the player's own account, read by every place, before any id is filled in |
| 5 | **The record of handled purchases is in the host's save too**, and the purchase is confirmed without checking that the save worked | Story `StoryProducts` (`data.purchases`) | Record it per buyer; confirm only after a good save |
| 6 | **The limits are not enforced in Story.** `TOKENS_MAX` = 5 is written down but nothing reads it, and nothing counts 3 revives per run | Story `StoryProducts`, `ChapterService` 617-627 | Hide the buy button at the limit. Never swallow a purchase that was already paid |
| 7 | **Team Revive can give less than it costs in Story.** If nobody is down when the payment lands, 75 R$ turns into one 25 R$ token | Story `StoryProducts.GRANT.teamRevive` | Offer it only when it can work, and give fair value if it lands late |
| 8 | **Taser charges can be paid for and lost.** At 5 charges the extra ones are cut off, and the purchase still counts as delivered. Infinite Taser owners can buy them too, for no effect | Story `Config.RobuxProducts` `taser1`, `taser3` | Remove both rows; the products are being retired anyway |

Rows 4 to 8 can't hurt anyone yet: every product id in Story is still 0. Fix them **before** pasting ids in.

### Sold in the lobby, but does nothing in a mode
| # | Item | Gap | Smallest fix |
|---|---|---|---|
| 9 | Fredbear Plush (39), also in the Night 4 Pack (249) | Can't be held or used in Story: no inventory slot. The Classic script comment says its squeak lures animatronics, but the plan calls it looks only | Add it to Story's item list, or say "Night Shift and lobby" on the card. Check the squeak in Classic; it must not lure in Story or Endless **Lobby card DONE (u151): the Plush shows the Night Shift mark only** **DONE in Story (S27): held, squeaks, lures nobody** |
| 10 | Ghost Sheet (79) and Malfunction Emote (49) | Story has no costume or emote scripts. The notes also say the nights never got them (not checked live) | Say "Lobby" on the card until they are ported **Lobby label DONE (u151): "Wear it in the lobby"** |
| 11 | Revive as Golden Freddy (149, the top seller) | Not built in Story | Don't advertise it for Story. Endless needs a decision, section 5 **DONE (u239, 23 Dec 2026): works in Story and in ENDLESS, tested with two players. May be advertised for every mode** |
| 12 | Jumpscare Teammates (25), Freddle Treat (10) | Not built in Story | Don't show them there; say where they work **Lobby label DONE (u151): Jumpscare Teammates says "Night Shift only"** |
| 13 | Permanent Glamrock Freddy, Taser Turret | Do nothing in Story | Solved by retiring them; the locker should say "Night Shift only" |

VIP, Color Switcher, Freddle Buddy, Xmas Tree skin, Haunted Lantern skin and the three uniforms are wired up in Story.

### Sold twice, or priced against itself
| # | Items | Problem | Smallest fix |
|---|---|---|---|
| 14 | Chica's Cupcake | One use costs 1,000 CR in the lobby, more than the 300 CR you get for 29 R$, while the pass gives it forever for 50 R$. VIP and the code GLAMROCK also give one | Retire the pass. The agreed price is 250 CR (C7). Mark the lobby one "Night Shift only" **Pass retired (u151). The 1,000 CR price and VIP's free cupcake are left for Jason** |
| 15 | VIP (199) and Night 4 Pack (249) | Both contain Freddle Buddy. The three VIP cosmetics are also sold alone | Show OWNED on the single items, and warn on the pack if the buyer already has the Buddy **DONE in the new lobby (u151): an item a bundle gave shows OWNED, and VIP and the pack say so if the Buddy is already owned** |
| 16 | Three uniforms (99 each) and the planned Uniform Set (99) | One uniform costs the same as all three | Take the singles off sale at the same moment the set goes on |
| 17 | Role Reroll (199) | The plan says 19 on the new role card, and the new lobby no longer has the role booth | Don't sell it until the role card exists |
| 18 | Taser start in Story | The plan says 1 charge and no refill (C14). The script gives 2 and refills between visits, commented "Brady, 21 Dec" | The script is newer, so the plan is wrong. Same for the Story cupcake: $50 in the script, $35 in the plan |

### Codes and free rewards
| # | Item | Problem | Smallest fix |
|---|---|---|---|
| 19 | Codes FRIENDLY and GLAMROCK, and Saubai's join reward (one cupcake, one Glamrock Freddy) | They fill the old saved counts, which are Classic only. A new player who came for Story gets something that does nothing there | Say "Night Shift only" in the reward text, or let the monetization plan decide what replaces them **Reward texts DONE (u151): they say "Use it in the Night Shift". What the codes give is unchanged. u152 (22 Dec): FRIENDLY now works in Story too (one shared use) and its text says so; only the cupcake is still Night Shift only** |
| 20 | Unfinished purchases | All places share the same products. If a player leaves before a purchase is delivered, Roblox retries it in the next place they join, which may be another mode | Every place must deliver a product fairly or answer "not processed yet". Keep the handlers of retired products running |

### Leaderboards
| # | Item | Problem | Smallest fix |
|---|---|---|---|
| 21 | Fastest Clear board | The new night script `BoardScores` leaves out runs with a revive or a dev command, but still counts runs helped by a power pass. The plan says those are not fair runs (C10) | Also leave out runs where an owner used one of the seven passes |

## 4. Where the power passes are read in Story
One gate is safer than many edits. In Story, `MonetizationService` is the only script I found that sets `Pass_<key>` (`checkPass`, `applyBundles`, `adminPasses`, `syncDevPasses`). If it skips the seven keys outside the Lobby and Nights, everything below switches off by itself. Set a separate "owned" mark for them so the locker can still say OWNED.

- Cupcake: `ItemService` lines 104 and 114, `CupcakeService.release`. **Keep the VIP check** on line 104.
- Infinite Taser: `ItemService` 136, `InventoryUI` 36-37, `HeldItems` 89, 187 and 200, `HeldItemsWorld` 45, `InfiniteTaserClient`.
- Motion Radar: `ItemService` 180, `InventoryUI` 45.
- Backpack: `LootService.slots` line 38, `ShopService` 138.
- Temu: `Flashlight` 34, `OtherFlashlights` 36 and 131.

Endless should start from the same gate, so none of these passes ever work there.

## 5. For Jason's Claude to decide
1. **When they go off sale.** Recommended: the minute the update is published, not today. Today only Classic is live, and there they still work as sold.
2. **Notice to buyers.** Roblox's rules say you can't sell a feature and then take it away without proper notice. Classic keeps working, so nothing is taken away, but put "Night Shift only" in each pass description before publish.
3. **What owners get**, if anything. The master plan suggests a Founder title and looks-only versions (C6).
4. **VIP's free cupcake.** It is the only gameplay perk left in a lobby pass. Fine in Classic and Story; is it on in Endless?
5. **Golden Freddy in Endless.** A player who hunts the crew can end a survival run. Ally, or off? **Built (23 Dec 2026): he hunts the crew on that floor and becomes a waiting ghost when they take the stairs, so he can't end a run forever.**
6. **Anything else sold in Endless.** Brady's only fixed points: no pay to win, and at most 3 paid revives per player per run.

## 6. Jobs for Jason on the Roblox dashboard
**Update, 22 Dec 2026: Brady asked for it early, so the seven passes are OFF SALE now.** Only "Item for sale" was switched; owners keep them and the prices are kept, so switching it on again restores them.

| Pass | Id | Price before |
|---|---|---|
| Cupcake Companion | 2116830417 | 50 |
| Taser Turret | 2117467137 | 149 |
| Infinite Taser | 2116507116 | 99 |
| Temu Flashlight | 2118421132 | 89 |
| Permanent Glamrock Freddy | 2130226617 | 199 |
| Bigger Backpack | 2108254432 | 149 |
| Motion Radar | 2129592740 | 129 |

The five products in section 2 are still on sale. Everything else waits for publish day, except descriptions.
- Rewrite the seven pass descriptions ("Night Shift only").
- On publish day take off sale: the five products in section 2 (the seven passes are already off, see above). Uniform singles only once the set is ready.
- Do not delete any pass or product.
- Products bought for one run or one death should not be listed on the game's store page, where people can buy them outside the game.

## Sources
- Roblox Community Standards, Roblox Economy (selling a feature and removing it without notice): https://about.roblox.com/en-au/community-standards
- Developer products, listed products bought outside the game: https://create.roblox.com/docs/production/monetization/developer-products

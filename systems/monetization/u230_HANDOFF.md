# u230 monetization update: handoff (Brady, 22 Dec 2026)

**23 Dec 2026 12:56 ET: published, and every price and sale state is live (`systems/PUBLISH-DAY.md`).** The states below are history.

**State, 23 Dec 2026 03:50 ET (replaces "written, not installed" and the steps below):** nothing is published. u230 plus the credits or Robux split (u237) is in every place:
Lobby v645, Night 1 v447, Night 2 v367, Night 3 v244, Night 4 v242, Story v270.

**Rule (Brady, 23 Dec):** *"anything sold for creidts in outfitters should never be a robux item ... only things that should sell for robux are things u CANT get for credits"*. Credits: all outfits, emotes, titles, flashlight skins, the six shoulder plushies. Robux only: VIP, Night 4 Pack, Beam Colors, Fredbear Plush, Freddle Buddy, revives, Friendly and Golden Freddy, credit packs, Jumpscare Lobby, Freddle Treat, tips.

Install: `InsertService:LoadAsset(114373032124761)` in Edit, find `kit`, `require(kit.Patch).run("night"|"lobby"|"story", true)` for a dry run, then `false`. The repo's `GearService` is newer by one line (`ReviveBank` starts when a player joins the Lobby); only the Lobby needs it.

## What Brady asked for
Every product also sold alone, packs only as bulk discounts, nothing too pricey. VIP 199 R$ is the top item: cosmetics only (no free cupcake), plus 3 normal revives and 1 Golden Freddy revive every day. Daily rewards: days 3 and 7 give 1 Golden Freddy revive, every other day 1 normal revive, on top of the credits. Revives for joining the group. Plenty of cosmetics for credits. Icons and art come from ChatGPT, models from Blender.
Likes: no Roblox API shows who liked, and rewarding likes is reportedly against the rules, so only the group gives revives. Brady has not been told yet.

## Already done
- Created OFF SALE: Haunted Lantern pass 2130828933 (49), Uniform Set pass 2129031529 (119), Revive Pack x5 product 3750355755 (99). Default icons.
- Gear model pack uploaded: asset 130860966443157 (6 flashlight templates + `GearPals`). Night 1 already has them in ReplicatedStorage (saved, version 436, not published).
- Placeholder particle images 90225642463378, 85997537159319, 115472765532096 are drawn by script: replace with ChatGPT sheet FC-21.
- Brady has two ChatGPT prompts (`art/shop_icons_FC-20/README.md`); no pictures back yet.

## The kit (`u230_kit/`)
`GearCatalog`, `GearService`, `GearClient`, `ReviveBank` are new scripts. `Patch` + `P_night` / `P_lobby` / `P_story` are exact text replacements: `require(Patch).run("night"|"lobby"|"story", dry)`. It backs up to `ServerStorage.Backup_u230_Monetization`, skips a script if any text is not found exactly once, and compiles each result first. "] ]" in the patch files means "]]".
Getting it into Studio: pack the .lua files as ModuleScripts in one Model in a .rbxlx, open it with `open_place`, upload the Model with `AssetService:CreateAssetAsync` (group 965559933), then `InsertService:LoadAsset` it in each place and run it. Opening the .rbxlx in Studio timed out once; whether it can open was not established. Pasting the sources in with `execute_luau` also works.

## Left to do
1. `run(kind, true)` (dry) in each place, fix misses, then run it: Night 1, Lobby, Nights 2-4 (compare their copies with Night 1 first), Story. Check claims and that nobody is in Play there.
2. Test in Studio: buying gear with credits, wearing it, rejoining; daily, group and VIP revives; using them in a Night and in Story; receipts; phone and PC screenshots.
3. Save, do not publish. Update STATE and CHANGELOG, release the claim.
4. ChatGPT pictures: slice, upload, set icons and aura textures.
5. The live Friendly Animatronic description mentions a retired pass: safe to fix now.

## Publish day (hold until then: the live game still shows the old shop)
**Out of date since 23 Dec 2026: use the table in `systems/PUBLISH-DAY.md`.** Golden Freddy stays 149, Role Reroll goes off sale, reward skips and Jumpscare Lobby got cheaper.

| Item | Id | Now | New |
|---|---|---|---|
| VIP | 2107282959 | 199 | 199, new description: crown, VIP chat tag, Freddle Buddy, any beam color, 3 revives and 1 Golden Freddy revive every day. No cupcake, no skins |
| Night 4 Pack | 2130470753 | 249 | **99**, new description: Freddle Buddy, Fredbear Plush, a title, 500 CR (Buddy and Plush alone are 118) |
| Revive Pack x5 | 3750355755 | off sale | 99 (125 one by one) |
| Golden Freddy | 3742256451 | 149 | 99 |
| 1,100 CR / 3,600 CR | 3738392677 / 3738392696 | 99 / 299 | 79 / 179 |
| Role Reroll | 3741838509 | 199 | 19 |
| Uniforms guard / tech / manager | 2108866295 / 2108566372 / 2107564549 | on sale | **take off sale**, now 900 / 1,000 / 1,400 CR |
| Xmas Tree | 2131682752 | on sale | **take off sale**, now 850 CR |
| Ghost Sheet / Malfunction | 2115097406 / 2113929297 | on sale | **take off sale**, now 1,600 / 1,000 CR |
| Haunted Lantern / Uniform Set | 2130828933 / 2129031529 | off sale | **never put on sale** (lantern is 1,100 CR) |

Whoever bought one of these passes keeps the item. VIP and Night 4 Pack owners also keep the Lantern (and VIP the Xmas Tree), but the shop no longer advertises it.
Everything else keeps its price. The 500 and 1000 R$ tips cost more than VIP; left alone as donations. Say in the update notes that VIP's cupcake was replaced by daily revives.

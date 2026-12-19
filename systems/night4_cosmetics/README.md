# Night 4 cosmetics and Robux items (u116)

**Status 17 Dec 2026: coded and saved in all five places (Lobby v491, N1 v393, N2 v331, N3 v206, N4 v124). NOT published. Passes and product created 18 Dec 2026 (approved by quindejason, via Hannah) and their ids are wired into all five places (Lobby v504, N1 v397, N2 v334, N3 v209, N4 v143).**

Source: Brady's handoff (17 Dec 2026), written up by Brady's Claude on 18 Dec 2026. Night 4 itself: [`../night4_nightmares/README.md`](../night4_nightmares/README.md).

## Items
| Item | Kind, key | R$ | What it does |
|---|---|---|---|
| Fredbear Plush | pass, `fredbear_plush` id 2132114656 | 39 | Held plush. Tap to squeak (instant, spammable); hold to throw along a server-traced arc. Lands upright and can be picked up again. |
| Freddle Buddy | pass, `freddle_buddy` id 2132306666 | 79 | Pet Freddle that wanders near you, can be picked up, gives off a dim light (below). |
| Night 4 Supporter Pack | pass, `n4_pack` id 2130470753 | 249 | Bundle; also grants the Freddle Buddy. |
| Motion Radar | pass, `motion_radar` id 2129592740 | 129 | Held radar that pulses to show nearby threats (`MotionRadar` script). |
| Xmas Tree flashlight skin | pass, `xmas_tree` id 2131682752 | 49 | Flashlight skin. |
| Freddle Treat | product, `freddle_treat` id 3747588415 | 10 | A Freddle pops up by the buyer, eats a cupcake, waves and vanishes. |

**Launch pop-up (u117):** a FAZ-OS window, NIGHT4.EXE. Night 4 first: live CAM feed of Fredbear and Chica, three one-line hooks, a big PLAY NIGHT 4 button (walks you into an elevator with Night 4 picked). The pack is a smaller card; VIEW PACK opens SHOP.EXE > ITEMS (no direct Robux prompt, no countdown). Waits until nothing else is on screen; closes with X, CLOSE, Esc/B or a tap outside; phone buttons are 45 px+; afterwards a NEW · NIGHT 4 chip top right reopens it. Based on Roblox's contextual-purchase guidance (don't stack modals, lead with the content, no starter-pack prompt on first load).

**Lobby shop (u118):** SHOP.EXE > ITEMS is the single Robux list. It opens with a FEATURED Night 4 Supporter Pack banner (pack icon, contents, "R$ 118 of items bought alone + pack-only lantern, title, 500 CR", buy button); the Night 4 rows below use the new icons. **Icons:** 6 x 512 px PNGs rendered from the in-game models (Brady's PC `RobloxGames/n4_robux/icons`), uploaded to Roblox. Dashboard: each item has its icon and a short description (pack = Freddle Buddy + Fredbear Plush + pack-only Haunted Lantern skin + title + 500 CR). Managed pricing off on the 5 passes (like the other passes), on for Freddle Treat. Old Monetization: `ServerStorage.Backup_u118_Ids`.

Also in u116: Lantern and Xmas flashlight skins, Battery Pack, STYLE.EXE, a launch pop-up, and a Night 4 tutorial tape.

## Where the code is
- **Ids:** `ReplicatedStorage.Monetization`. **Item list:** `ReplicatedStorage.N4Shop`.
- **Server:** `ServerScriptService.N4Items`: purchases (`N4Remotes.Buy`), plush (`N4Remotes.Plush`), client effects (`N4Remotes.Fx`), Buddy (`N4Remotes.Buddy`). In Studio, `syncStudio` gives every unreleased pass to players with `IsDev`, unless `DevPassesOff` is set.
- **Client visuals:** `StarterPlayerScripts.N4ItemsClient`: plush in hand, in flight and on the floor, squeak squish, the Buddy, the Treat.
- **Own plush hidden in first person (u121):** `N4ItemsClient` copies your left arm's `LocalTransparencyModifier` onto your hand plush every frame (after the camera update). Don't go back to a camera-to-head distance check: head bob and jumps push it past 1.5 studs and the plush flashes in. `CosmeticFx` does the same for your own hard hat and title tag.
- **Held items in hand (u122/u123, Nights 1-4):** plush and Treat show only while selected. `HeldItemsWorld` grips every selected item in a hand for other players (left hand with raised arm; torch right hand; shovel on back/shoulder); `ViewmodelHands` adds a first-person hand + sleeve. Backups `Backup_u122_PlushSelected`, `Backup_u123_Grips`.
- **First-person:** `StarterPlayerScripts.CombatClient`: held-item viewmodels and plush input (tap squeak, hold throw).
- **Shop placement:** passes are sold **only in the lobby shop**. Each `SupplyTerminal` filters out `kind == "pass"` (Brady: no game passes in SUPPLY.EXE).
- **Skins:** Lantern and Xmas built in Blender (`RobloxGames/n4_robux/blender/build_skins.py`, output `RobloxModels/N4/skins` on Brady's PC). Templates `FlashlightTemplateLantern` (VmScale 0.56) and `FlashlightTemplateXmas` (VmScale 0.54), attribute `BlenderBuilt`. Old skins: `ServerStorage.Backup_u116_Skins`.
- **Reusable patch scripts** (Brady's PC, `RobloxGames/n4_robux`): `supplypatch.luau`, `merge3.luau`, `brainpatch.luau`, `monpatch.luau`, `skin_templates.luau`.

## Freddle Buddy
A **2.5x light-brown Freddle** that wanders 5-9 studs from its owner, can be picked up and carried, and gives off a dim warm light. This look replaced three rounds Brady rejected (mint, outlined, flat tan with floor discs).
- **Code:** the Buddy section of `N4ItemsClient` (from `type Buddy =` to `local function watchBuddy`), identical in all five places. Template `ReplicatedStorage.FreddleBuddy`: 16 MeshParts + Motor6Ds, facing -Z, poses written to `Motor6D.Transform` by `pose()`.
- **Who sees it:** every client renders every owner's Buddy as `FreddleBuddy_<UserId>`. Owning = `Pass_freddle_buddy` or `Pass_n4_pack`.
- **Texture:** SurfaceAppearances use `rbxassetid://97849623850870` with Color (235,205,175): the Freddle atlas lightened to warm brown (source `RobloxModels/N4/freddle_buddy/buddy_Color.png`). ColorMap can only be set in edit mode (client scripts lack Plugin capability), so it is set on the template. The pink "eyes" were a Bow part inside the head: deleted from the template, and the code destroys it too.
- **Light:** PointLight on the Torso, colour (255,238,200), range 11, brightness 0.9, short random flicker every 2-8 s.
- **Movement:** ignores camera and facing. Keeps a remembered walking direction (`b.fwd`), updated only while the owner moves. Every few seconds picks a spot around the owner (30% ahead, 35% beside, 35% behind; any angle when idle), steers there with smoothed velocity, stops short of walls. Shivers near an animatronic; within 18 studs of one it tucks behind its owner.
- **Distance (u117):** never closer than 4.5 studs to its owner; it walks around you instead of into your legs.
- **Pick up:** owner-only ProximityPrompt (range 12). u117: in the nights the key is B / d-pad down, because on E it hid the scrap "Pick up" prompts (Lobby: E). Held (u119), it is scooped up over 0.38 s and waves; in first person it is 1x and sits low on the left of the view. Left click (or the prompt on touch) sets it down 3.5 studs ahead.
- **Held state:** local attribute `BuddyInHand` makes CombatClient empty your hands and block item switching. `N4Remotes.Buddy` sets server attribute `BuddyHeld`, so others see it sitting on your left forearm with your arm holding it (u119: `seatCF`, `sit`, `holdArm`; 1.35x times the carrier's size; on the left shoulder while the guitar is out). Hiding or respawning drops it.
- **Tested (Night 4, solo):** spinning the camera doesn't move it; visible ahead in first person; pick up and put down work. **Not tested:** two players, phone input.

## Still to do
1. ~~Create passes/product and wire ids~~ done 18 Dec. After publishing: test-buy each item in a live server; icons await Roblox moderation.
2. Set `DevPassesOff` (or confirm `syncStudio` is Studio/dev-only) before the publish save.
3. Two-player and phone test of the plush throw, Buddy (seen by others, carried, dropped on hide/respawn) and the Treat.
4. Real purchase test once ids exist (Studio test purchases).

# Friendly Animatronic (u97): Glamrock Freddy companion

By Stark's Claude (reesesbowls), Friendly Animatronic thread, 10 Dec 2026. Saved in Team Create, **not published**.

## What it is
- **Product:** developer product 3742605118, 80 R$, `Monetization.Products.friendly`. Sold as "Friendly Animatronic" in the Lobby's GLAMROCK.EXE (`GlamrockCatalog`).
- **What a purchase gives:** one Glamrock Freddy action figure.
  - Figures are saved in DataStore `FriendlyFigures_v1` by `FriendlyFigureStore`, and kept until used.
  - Used one per set-down, in Nights 1-3.
- **Granting:**
  - Lobby: `ShopService` ProcessReceipt forwards unknown products to `ServerStorage.FriendlyReceipt` (script `FriendlyFigures`).
  - Nights: `NightProducts` forwards to the same BindableFunction, which `FriendlyFreddyService` provides there.

## Files here (the same source is in every place listed)
| File | Studio location | Places |
|---|---|---|
| `FriendlyFigureStore.luau` | ServerScriptService (ModuleScript) | Lobby, N1-3 |
| `FriendlyFigures.lobby.server.luau` | ServerScriptService (Script) | Lobby |
| `FriendlyFreddyService.server.luau` | ServerScriptService (Script) | N1-3 |
| `FriendlyFreddyClient.client.luau` | StarterPlayerScripts (LocalScript) | N1-3 |
| `FriendlyFreddyAnimator.luau` | ReplicatedStorage (ModuleScript) | N1-3 |
| `KnockoutPose.luau` | ReplicatedStorage (ModuleScript) | N1-3 |
| `install_hooks.luau` | run in Edit via execute_luau | N1-3 |

`install_hooks.luau` adds small `[u97:...]`-marked hooks to existing scripts:
- `NightProducts`, `Monetization`, `CombatClient`.
- The brains (Freddy, Bonnie, Springtrap, Foxy, Mangle, BB) and their views.
- Golden Freddy's service, animator and client.

Set `_G.U97_DRY = true` for a dry run. It backs up the originals to `ServerStorage.Backup_u97_FriendlyNight` first.

Also in each night:
- `ReplicatedStorage.FriendlyFreddy`, the full-size rig (recipe below).
- `ReplicatedStorage.FriendlyFreddyFigure`, the 1.3-stud action figure on a stand.

## How it works
- **Server (no parts):**
  - `ReplicatedStorage.FriendlyFreddies.<userId>` is a Model of attributes: P, H, V, State, ActAt, Style, Look, Target.
  - Every client draws the rig from those attributes. Nothing is solid.
- **Set down (hold the figure, click):** these checks run in order.
  1. A night is on.
  2. The player is free: not hiding, not carrying, not ragdolled, not Golden Freddy.
  3. Not in the van.
  4. **Only one Glamrock Freddy per server**: another player's is out, or one is being set down. That player keeps their figure.
  5. There is room.
  6. One figure is spent (saved first), then he grows from the figure in 3 s.
- **Follow:**
  - He stays about 7 studs behind and 2.6 to the side, and stands still inside a 5.5-11.5 stud band.
  - **In your way:** you're walking at him and he's in your lane within about a second. He steps out sideways, with a quick turn (accel 42, at least jog speed). If there's a wall on that side, he goes to the other side.
  - Eases to a stop (`settle`, decel 30) instead of halting dead.
  - Never enters the van: while you're inside, he waits by the foot of the ramp.
- **Interception:**
  - Targets any animatronic from `ServerStorage.AnimatronicList` (Golden Freddy included) within 44 studs, with line of sight.
  - Charges, winds up for 0.5 s, then punches the head: a jab; a hammer blow for short enemies; an uppercut for tall ones.
  - The enemy model gets KnockedAt / KnockedUntil / KnockDir, and its brain gets `("knockout", KO_TIME)`.
  - **KO_TIME = 5 s** and **COOLDOWN = 10 s** (Stark, 10 Dec 2026; they were 2.5 s and 7 s). Tested: knocked 5.01 s and 5.03 s; punches 11.4 s and 10.9 s apart.
- **Client effects:**
  - On the hit: sparks, "POW!", the hit and clang sounds.
  - 0.42 s later, as the enemy lands, a **boxing bell** (asset 6810760581, three strikes in the first 0.55 s) plays, fading out by 1.8 s. It is preloaded at start.
  - Everyone renders the fall, dizzy stars and get-up from the attributes, via `KnockoutPose`.
- **His team sees him through walls (survivors only; Golden Freddy's player sees neither):**
  - A gold `Highlight` (AlwaysOnTop, fill 0.82, solid outline).
  - A "Glamrock Freddy" tag with "your buddy" / "<name>'s buddy" under it. The tag is a 2D Frame in `PlayerGui.FreddyTags`, projected over his head every frame: an AlwaysOnTop BillboardGui did not render in this game.
- **Idle:** the Lobby Glamrock's idle life is ported into `FriendlyFreddyAnimator`, with the same numbers and server-clock timing as `systems/glamrock_life`:
  - arm sway and a 9 s weight shift;
  - a gesture in 60 % of 11 s slots (looks at claws, stretch, ta-da, looks back, shrug);
  - glances around; while standing, about 3 in 10 glances also look away from his player;
  - blinks (upper eyelids) and ear flicks.
  - `G3(side, fwd, up)` converts GlamrockPoses angles to the animator's model axes (side = X, forward = -Z, up = Y).

## Rig recipe (ReplicatedStorage.FriendlyFreddy)
1. `InsertService:LoadAsset(83503701169530)`, model "GlamrockFreddyShopNPC".
2. Destroy `InitialPoses`.
3. `ScaleTo(0.01753906)` (10.17 studs tall).
4. Set the 4 arm bones from the Lobby figure (arms down).
5. Add Lobby SurfaceAppearances.
6. Make every part anchored and non-colliding.

Keep the Motor6Ds: skinning needs them. The rig faces -Z, with its pivot at the feet. The figure is the rig scaled ×1.3/10.17 with a navy and gold stand.

## Saved versions (not published)
- Night 1 v346 (hooks + scripts), v349-350 (10 Dec evening changes).
- Night 2 v298, v301-303.
- Night 3 v169, v172-174.
- Lobby v443-445.

## Not yet tested
- Two players at once: the one-per-server refusal was code-reviewed; a second player could not be simulated in solo Play.
- Night 2 animatronics (Toy Bonnie, Foxy, Mangle, BB) and Night 3 Springtrap in Play.
- Golden Freddy as a target.
- The goodbye at the end of the round.
- In Night 2, Studio MCP Play got stuck once (Assistant plugin failed to load in Play), so Night 2 was set up in Edit only.

## u135 (20 Dec 2026): 59 R$, permanent pass, code FRIENDLY
Product 3742605118 is now 59 R$. New pass **Permanent Glamrock Freddy** 2130226617 (199 R$): one free set-down every night run (`Store.free`/`Store.total`, attribute `FriendlyFree`, spent before saved figures, reset on `RoundState` -> playing). Code FRIENDLY grants one saved figure through `ServerStorage.FriendlyReceipt`. Not in VIP. Details: `systems/shop_u135/README.md`.

## u152 (22 Dec 2026): Story support and shop placement (Brady; saved, NOT published)
- **One saved figure, any mode.** `FriendlyFigures_v1` is universe wide, so a figure (bought or from the code `FRIENDLY`) is one use, spent in whichever mode it is set down in: a Night Shift night or Story.
- **Story:** new `ReplicatedStorage.FriendlyFreddy`, `FriendlyFreddyFigure`, `FriendlyFreddyAnimator`, `StarterPlayerScripts.FriendlyFreddyClient`, `StoryServer.FriendlyFigureStore`, `ServerScriptService.FriendlyFreddyService` (Story version of the night script: hunters and the van come from `ItemService.friendlyArena()`, messages go through `Net.send "line"`). Hooks: `ChapterService` (friendlyArena), `StoryProducts` (receipt forward to `ServerStorage.FriendlyReceipt`), `Story.Client` `InventoryUI`, `HeldItems`, `TerminalUI`, `ReplicatedStorage.Story.ItemModels`. Backup `ServerStorage.Backup_u152_Friendly`.
- **Story terminal:** pay-to-win items are in SHOP > SUPPLIES (Friendly Freddy first, then supplies, then revives and perks). The R$ tab holds looks and the fake jumpscare only.
- **Night SUPPLY.EXE (Nights 1-4):** red Robux panel is Friendly Animatronic (with the figure picture), Second Shift, Team Revive (only buyable when someone is down, priced by how many), Jumpscare Teammates. No revives on Nightmare. The TITLES tab and the Freddle Treat tip are no longer in the terminal (titles are still sold in the lobby's OUTFITTERS). Backup `ServerStorage.Backup_u152_Shop`.
- **Night 4** already had the Friendly Freddy service (the "Nights 1-3" note above is out of date).
- **Lobby:** code reward text now says the figure works in Night Shift or Missing (backup `Backup_u152_FriendlyText`).
- **Tested (Studio, solo, no real purchases):** code redeem in the lobby; set-down on Nights 1-3; set-down and knockout of Freddy in Story Chapter 1; Story terminal and Night shop at PC and phone size. **Not tested:** two players, live purchases, Story chapters 2-7, walking with him through Story building doors.
- **Live game (from the version history, not tried live):** the published Lobby (v571) and Night 1 (v415) are newer than u135, so the code already works in Classic. Story support and the new shops need publishing.

# Dev menu (F2): Robux items free for devs (u96)

Asked by Stark (10 Dec 2026): "make sure all devs have every gamepass unlocked, and give us a button in the f2 dev menu that lets us turn into golden freddy in whatever game were in, and also lets us give ourselves any dev product".

Who counts as a dev: each place's `ServerScriptService.DevTools` `isDev()` (place creator / group rank 254+; everyone while testing in Studio). It sets the player attribute `IsDev`. Every command below is checked again on the server.

## 1. Devs own every gamepass (data-driven)
- `ServerScriptService.MonetizationService` (all four places): `syncDevPasses(plr)` sets `Pass_<key> = true` for every key in `ReplicatedStorage.Monetization.Passes` (id not 0) when `IsDev` is true. It runs on join and whenever `IsDev` or `DevPassesOff` changes.
- **A new gamepass needs nothing extra**: add its key + id to `Monetization.Passes` and check ownership with `M.owns(plr, key)` or the `Pass_<key>` attribute (never `UserOwnsGamePassAsync` directly). Taser Turret (`taser_turret`) and Infinite Taser (`inf_taser`) are covered this way.
- Lobby only: `DevTools.devAllPasses` also gives (u137, 20 Dec 2026: the Master Keycard grant and F2 button are gone, the pass is retired) every Robux OUTFITTERS costume / emote (`AdminPass_<id>`, refreshed through `StoreGrant`), from the existing `allPassKeys()` (u74). Session only: nothing is saved to `AdminPasses_v1`.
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


## 4. Night 4 admin menu (u134, 20 Dec 2026)
Asked by Hannah (20 Dec 2026, 22:00 ET on the 19th): "update the admin menu so that it allows for admins to do everything regarding night 4 that it previously allowed for nights 1-3". Night 4 place 111983232059145, saved **v210**; Lobby **v525**. Not published. Backups: `ServerStorage.Backup_u134_AdminN4` in Night 4 (DevTools, DevPanel, FoxyBrain, HideSpots, SpringtrapBrain, all disabled) and in the Lobby (DevTools, DevPanel).

### What was wrong
Night 4's `ServerScriptService.DevTools` and `StarterPlayerScripts.DevPanel` were byte-identical copies of Night 1's (Night 3's too: same hash). So in Night 4 the F2 panel listed **Freddy and Bonnie**, teleported to **pizzeria rooms** (Office, Pirate Cove...) that are empty space next to the house, had no Foxy control (Night 4's `FoxyBrain` had no `FoxyControl`), and **Show colliders** errored (Night 4's `Facility.Walls` holds Models, so the loop set `Transparency` on a Model) and would have hidden every visible floor when switched off. Golden Freddy, dev products, passes, round, events, player tools, revive and invisibility already worked, because they go through shared services that exist in Night 4.

### Inventory: Nights 1-3 panel vs Night 4 panel now
| Section | Nights 1-3 (Night 1 copy) | Night 4 (u134) |
|---|---|---|
| Teleport | 11 pizzeria spots, hard-coded CFrames | every room, by floor ("1F Kitchen", "2F Master"...), built live from `Facility.Walls.Floors` `Floor_*` parts (biggest part per name, first clear 3x5.5x3 spot within 12 studs of its middle, inside the room) + "Yard (spawn)" (SafeSpawn) + "Scrap terminal". 25 buttons today. Server command `spots` returns the ordered list; the panel builds the buttons from it, so new or renamed rooms appear by themselves |
| Player | God, Heal, +500 CR, Invisible, Infinite stamina, Infinite taser, Revive me / everyone, Fly, Noclip | same (all checked in Night 4) |
| Robux items | All gamepasses, Become / Stop Golden Freddy, product list | same |
| Other players | Go to / Revive per player | same |
| Animatronics | Freeze all, Recharge taser; Freddy and Bonnie: Freeze, Send to stage, Bring behind me, Hunt me, Stun 6 s, Track | Freeze all, **Send all home**, Recharge taser; **Fredbear** (ground floor), **Chica** (upstairs), **Foxy**: Freeze, Send home (Foxy: Make him vanish), Bring behind me, Hunt me (Foxy: Charge me), Stun 6 s, Track; Foxy also **Appear (watching me)**. Freddles are archived (u132) and not listed |
| Round / Events & modes / Testing | Restart, Win, +2 min; Double pay, Golden scrap, Power surge, Meet quota, Endless, HARD; +250 XP, Kill me | same (all checked in Night 4) |
| View | Fullbright, Show colliders, X-ray scrap | same, Show colliders fixed (below) |
| **Night 4 house** (new) | - | **Garage door open / close** (u133 door, loud, lures Fredbear), **Leave wardrobe**, **X-ray wardrobes** (Highlight on the 8 `Facility.HideSpots`) |

Server checks are unchanged: every command still goes through `ReplicatedStorage.DevCommand` and DevTools' `isDev` (Studio, place creator, or group rank 254+), with the same 0.15 s rate limit. The panel still only builds for players the server marked `IsDev`.

### How each Night 4 command works (DevTools, Night 4 copy)
- `ANIMS = { fredbear = Freddy/FreddyControl, chica = Springtrap/SpringtrapControl, foxy = Foxy/FoxyControl }` (rig names are the old ones: `workspace.Freddy` is Fredbear, `workspace.Springtrap` is Chica). Commands are `<key>_<verb>`.
- **Freeze**: model attribute `Stalk = false` (FreddyBrain / SpringtrapBrain already skip their whole Heartbeat on it; FoxyBrain now does too). DevTools also sets `Moving`/`Speed` to 0 so clients stop the walk cycle. `all_freeze` toggles all three.
- **Send home**: `ctl:Fire("home")`. Fredbear: Study (ground floor). Chica: Playroom (upstairs). Foxy: flickers away, normal cooldown.
- **Bring behind me**: `ctl:Fire("teleport", position 12 studs behind you, you)` (the brains ignore the 3rd argument; Foxy uses it as his mark).
- **Hunt me**: `ctl:Fire("hunt", you)`. Foxy charges only inside the house, as in play.
- **Stun**: `ctl:Fire("stun", 6)`.
- **Foxy Appear**: `FoxyControl:Fire("appear", you)`; DevTools waits up to 2 s for `Foxy.Active` or `Foxy.DevNote` (the reason he could not, e.g. you are outside or every corner is lit).
- **garage**: `ServerStorage.GarageDoorControl:Fire("open"|"close")` (made by u133 `GarageDoorService`), picked from the door's `GDTo` attribute. A press while the door is still moving is ignored by the door (busy): press again after 2.5 s.
- **unhide**: `ServerStorage.HideControl:Fire("leave", you)` (new verb in `HideSpots`, calls `release(plr, true)`: out through the door like the leave key).
- **Foxy startup**: `FoxyControl` is created after FoxyBrain's corner scan, ~10-20 s after Play. Before that, Foxy buttons answer "still starting up: try again".

### Brain changes (small, marked u134)
- `FoxyBrain`: `ServerStorage.FoxyControl` (BindableEvent) with `appear` / `teleport` / `hunt` / `home` / `stun`; `trySpawnInner(force)` and `trySpawn(force)` take an optional forced mark (dev only; normal play passes nothing); Heartbeat skips while `Stalk == false` (and stops a charge) or while dev-stunned; **a charge that reaches a player with `DevGod` flickers away instead of killing** (before u134 God mode did not protect from Foxy's catch, unlike Fredbear and Chica).
- `SpringtrapBrain` (Chica) `home` handler: `groundAt(px, pz, 4)` put her on the ground floor UNDER her upstairs home (HOME.Y 26.35). Now `groundAt(px, pz, math.max(4, HOME.Y - FLOOR + 2))`, like the teleport handler. Checked: after Send home she reports `Floor = 2`, RootY 26.3.
- `HideSpots`: `HideControl` accepts `"leave"`.
- Not touched: `FreddyBrain`, `GarageDoorService`, `GarageDoorClient` (u133 thread).

### DevPanel (Night 4 copy)
- Window now starts 30% down the screen (under MAP.EXE) with height 68% of the screen, `UISizeConstraint` 330 x 220..560, so the status line is never cut off on a small window (it was at y 120 with a fixed 560 height and ran off a 643 px viewport).
- Show colliders: walks `Facility.Walls`/`Solids` descendants, tints only parts with `Transparency >= 0.95` and `CanCollide` (151 in Night 4: walls red, solids cyan, 0.7), remembers each one's own colour and transparency and puts them back.

### Lobby (u134)
- SCAREDEX.EXE preview "Log all five" logged only Nights 1-2 animatronics. Now "Log all (N1-4)" logs all 9 ids (`freddy, bonnie, toybonnie, mangle, foxy, springtrap, nfredbear, nchica, nfoxy`, same as `ScaredexService` NIGHT_SETS); "Log one more" picks from the same 9. Everything else in the Lobby panel already covered Night 4: passes are data-driven (`Monetization.Passes` includes the 5 Night 4 passes), dev products are read live, and "Watch a night" lists whatever night `LiveNightBeacon` reports (Night 4 has one).

### Tested (Studio, solo, 20 Dec 2026)
Every server command above was called from the client and its result checked: teleports (2F Master y 29.5, 1F Kitchen y 7.2), Fredbear/Chica here, freeze (did not move while hunted), unfreeze, stun (`StunnedUntil` set), home (Chica upstairs after the fix), Foxy appear / vanish / behind me / freeze / stun / charge, Foxy charge with God mode (no kill after the fix), garage open then close (`GDTo` 1 then 0), unhide refusal, infinite stamina / invisible / infinite taser toggles, taser refill, heal, +500 CR, +250 XP, double / golden / surge events, +2 min, Endless, HARD, freeze all, send all home, passes toggle, product list (22 products), Become / Stop Golden Freddy, Kill me + Revive me. Panel screenshots: animatronics section, Foxy section, collider view (on and off restores). Lobby: "Log all (N1-4)" logged all 9.
**Not tested:** a real (non-Studio) admin check in a live server, two players (Other players section, Foxy charging someone else), Leave wardrobe while actually hiding (only the "not hiding" refusal), Fly/Noclip/Fullbright/X-ray buttons by click in Night 4 (unchanged code), phones.

### Still the Night 1 panel in Nights 2 and 3
Nights 2 and 3 run the same Night 1 copy (Freddy + Bonnie only, pizzeria spots). Night 2's Toy Bonnie / Mangle / Foxy and Night 3's Springtrap have no animatronic buttons there. Not part of this ask; the u134 Night 4 version is a good template (data-driven ANIMS + `spots`).


## 5. Lobby and Story menus rebuilt (u227, 22 Dec 2026)
Tabs instead of one list, both on `ReplicatedStorage.DevUI`. Lobby tabs, Story jump, launch switch and new-player reset: `../lobby_rework/NEW-PLAYER-AND-RELEASE.md`. Nights 1-4 and Endless keep the old panel.

## 5. Join or watch live Endless and Story games (u241, 23 Dec 2026)
Asked by Brady: *"add to the dev menu the ability to join not just nights but peoples endless runs and story mode games"*.
- Lobby F2 > NIGHTS lists live Nights, Endless runs and Story games with who is in them and where they are. **JOIN** = you play along. **WATCH** = nobody sees you: Endless as a hidden ghost, Story as a camera behind a player (Q / E change who, LOBBY goes back).
- `ServerStorage.DevVisit` (same source in ENDLESS and Story, copy here) lists the server in MemoryStore `LiveRuns_v1` and decides who is a watcher. The server checks the group rank (254+) itself, so "watch" from anybody else makes them an ordinary player. The lobby sends the server id as `rsid` in the teleport data; a server that never got one is not listed.
- A watcher has the player attribute `Watcher`: no character in Story, never host, no vote, not counted as crew, not tracked. **New crew code should skip players with `Watcher`.**
- Story: `StoryServer.Watch` and `StarterPlayerScripts.StoryWatch` (copies here). To test in Studio set the workspace attribute `DevWatch` to a player's name, and remove it afterwards.
- Not testable in Studio: the teleport itself. The hidden visitor may still show in Roblox's own player list.

## 6. Test every Robux item, and a menu for ENDLESS (u254, 24 Dec 2026)
Asked by Brady: *"add to the dev menu a way to test them all"*, then *"when the dev menu has a way to test everything"*. Live since 24 Dec, 19:31 ET. Files: `u254_items/`.
- **Nights, F2:** "Robux items (free for devs)": give each new item, empty (press twice), recharge the remote, be Glamrock / Shadow / Golden Freddy or yourself again, also alive or alone. The list of all products under it was there before.
- **Story, F2 > ITEMS:** the same, plus the older revives, the Revive Pack and Fake Jumpscare, and Die (shows the revive screen).
- **ENDLESS, F2 (new, `EndlessDevPanel`):** ITEMS as above; RUN: start over on B1 to B20, any found item (three at a time), +100 credits, unseen; ME: be one, back to normal, die, send a hunter.
- **Lobby, F2 > ROBUX:** gives the new items for free.
- "Free" goes the same way as a purchase (`ReviveBank`, `FriendlyFigureStore`), so it is saved on the developer's account. No Robux, no receipt.
- Only developers (`DevVisit.isDev`, group rank 254+), checked on the server on every command.
- ENDLESS records: a developer who used RUN (credits, unseen, floor) or became an animatronic leaves no record in that server (`Records.skip`). A floor jump skips everyone's records and is refused while other players are in.
- `Install.lua`: `run("night" | "night4" | "story" | "endless" | "lobby")`, then `run("story2" | "endless2")`. Package: group model 74388055487095. Originals in `ServerStorage.Backup_u254_DevItems`.
- **Not tested:** the menu on a live server, Night 2's Die button and the two presses on Empty.

## 7. The menu opened for nobody in the live game (u260, 29 Dec 2026)
Brady: *"it doesnt work for owner of the group either so fix the menu pls"*. **Status: published 30 Dec 2026 with u263 (Lobby v698, Night 1 v516, Night 2 v418, Night 3 v288, Night 4 v297; see `../glamrock_revive/README.md`). First saved 29 Dec 2026, 23:57 ET:** Lobby v689, Night 1 v511, Night 2 v414, Night 3 v284, Night 4 v292.
- **29 Dec, 23:21 ET: the group's Admin role is public again** (rank 254, 4 members; both owners' accounts show it on Roblox). That proves the hidden role was at least part of it. The live check should pass again after a rejoin, without a publish; not seen in a live server yet. The patch stays planned, so that a role change can't lock the owners out again.
- **Cause:** `isDev` in `DevTools` asks for rank 254+ in the group that owns the game (Animatronic Co., 965559933). Roblox's public role list of that group shows only Guest (0) and Member (1) on 29 Dec, and the owner is listed as Member there too. So the check says no to everybody, the server never sets `IsDev`, and `DevPanel` quits after 10 seconds without building its window. F2 then has nothing to open. In Studio everybody passes, so it doesn't show up there. The rank inside a live server wasn't read directly.
- It worked on 23 Dec, so the role was changed, removed or set to private after that. Roblox doesn't show private roles to games.
- **Not the cause:** the key (only the dev menu uses F2), or the menu's scripts (same check in the lobby and all four nights). By its notes, u259 didn't touch `DevTools` or `DevPanel`.
- **Fix:** `u260_access/Patch.luau`: two Roblox user ids are let in first, the rank check stays behind it. One place in `DevTools`, same text in the Lobby and Nights 1 to 4. `DevPanel` doesn't change. Every command is still checked on the server.
- **Tested outside Studio** on the saved copies of 25 Dec (Lobby v675 and its two older backups, all four nights): applies once, compiles, lets the two accounts in even when Roblox's rank lookup fails, refuses rank 1, rank 253 and a failed lookup. Then applied to the newest saves in Studio, where the result was read back. **Not tested:** a live server.
- **In the places:** each newest save was the live version (688, 510, 413, 283, 291), so these saves are live plus `DevTools` and its backup `ServerStorage.Backup_u260_DevAccess`, nothing else. The Night 5 dev menu test (u258) isn't in them.
- **Undo:** go back to the live versions just named, or copy the backup over `DevTools`.
- **Publish:** Lobby and Nights 1 to 4. Story and ENDLESS have the same rank check (`DevVisit`, `StoryGate`): give them the same ids before they come back.

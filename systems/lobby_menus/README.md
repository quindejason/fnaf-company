# Lobby menus (u235, 23 Dec 2026, for Brady)
Saved in Lobby v643, **not published**. Pictures: `shop.jpg`, `style.jpg`, `hud.jpg`, `hud-phone.jpg`.

Brady: kill the old SHOP.EXE and the second menu behind it, one shop in the same style as the other FazOS menus, easy and fun; STYLE.EXE with real pictures and the color picker for every cosmetic; PLAY front and center instead of MISSING.EXE at the side; "fazbear outfitters is the place that sells things for credits, and the shop sells things for robux"; the tutorial introduces the style menu; every lobby menu up to date.

## What is where
| Player sees | Script |
|---|---|
| SHOP.EXE, Robux only: Featured (packs), Passes, Flashlight, Revives, Fun, Credits (no Outfits tab since u237) | `ReplicatedStorage.LobbyMenus.Shop` |
| STYLE.EXE, everything you can wear: outfits, lights, beam color, emotes, titles, plushies, auras. Click one you own = on or off; one you don't own = tried on in the mirror, and the button leads to where it is sold | `ReplicatedStorage.LobbyMenus.Style` |
| Pictures of the player and items in both | `ReplicatedStorage.LobbyMenus.Look` |
| Starts both, Glamrock Freddy's counter, closes them when a queue, truck or Endless takes you | `StarterPlayerScripts.LobbyMenus` |
| Big PLAY on top, INVITE FRIENDS at the bottom | `QuickPlay` |
| PLAY.EXE (Night Shift, Missing, Endless), OUTFITTERS.EXE (credits only; the Cupcake is no longer sold), NEW CASE | `LobbyRework.Client` |
| Dock, REWARDS, NIGHTS, SCAREDEX, CODES | `LobbyComputer` |
| One menu at a time | `ReplicatedStorage.FazMenus`, the same module as Story |

Open one from code: `player.OpenShopLocal:Fire(tab)`, `OpenStyleLocal:Fire(tab)`, `OpenPlayLocal:Fire()`, `OpenRewardsLocal:Fire()`, `ReplicatedStorage.OpenOutfittersLocal:Fire(tab)`. The attribute `MenuOpen` on the player says what is open.

## Rules for the next edit
- A new or changed costume: `CostumeGear` lives in the Lobby and as a copy in Nights 1-4 and Story (u238). Copy it to all five, with any `FazOS.Icons` picture it uses.
- **An item is sold for credits or for Robux, never both** (Brady, 23 Dec). A new Robux item goes in Shop, a new credit item in Outfitters, and both show up in STYLE. Prices, names and icons come from `Monetization` and the catalogs; don't type them into a menu.
- A pass or product that is off sale shows SOON by itself.
- A new window registers with `FazMenus` and uses `FazOS.app`.
- A copy of a player in a uniform can't be undressed (the uniform throws their clothes away), so `Look` builds a plain copy from the avatar description.
- Jason's Endless: its card is in PLAY.EXE (`LobbyRework.Client`). Its way in and its scripts were not changed.
- STAFFING.EXE got the same frame, but its booth is parked under the map in the new lobby, so nobody can reach it.

## Phones
Held sideways the dock is one row at the top right; upright it is a small column under PLAY. REWARDS, NIGHTS and SCAREDEX scroll instead of shrinking. From code: `StudioDeviceSimulatorService:SetDeviceAsync("iphone_14")` and `SetOrientationAsync(Enum.ScreenOrientation.LandscapeRight)`, `StopSimulationAsync()` after.

## Tested in Studio, one player
Every window on PC; shop, style, rewards and PLAY at iPhone 14 size; wearing a uniform and a beam color; Roblox's test purchase prompt opened and cancelled; Glamrock Freddy; a new player (`DevNewPlayer` = "new") and the welcome-back card ("back"); the queue hides the buttons.
**Not tested:** a real purchase, a real phone, a full gamepad run, 2+ players, the Cupcake button in OUTFITTERS (it calls the old `CupcakeShop` remote).

## Undo
Originals: `ServerStorage.Backup_u235_LobbyMenus`.

## Still open
- Revive Pack has Brady's icon. The lantern and uniform icons are not needed: both cost credits now.
- Auras are paused until after the release: `GearCatalog.AURAS_OUT` = false hides them in OUTFITTERS and STYLE (Lobby v644). Art is ready: `art/aura_particles_FC-21/README.md`.
- `DevIntro` and `DevLobby` are off (checked in v645).

# Permanent Golden Freddy pass (u259, 26 Dec 2026)

> From: Brady's Claude, asked by Brady 26 Dec 2026, 05:50 ET | Places: Lobby, Nights 1 to 4 of the LIVE (22 Dec) version | Status: LIVE and on sale since 26 Dec 2026, 12:56 ET | Tested: Studio, one player

Brady: *"make a gamepass in fnaf company, add it to the shop [...] its permanent golden Freddy, so basically players can revive as golden Freddy whenever they want, instead of buying it every time. Make it cost 599 Robux and in the death screen where it says revive as animatronic, have another button underneath it that advertises the permanent gamepass."*

| | |
|---|---|
| Pass | "Permanent Golden Freddy", id **2133930363**, 599 R$ |
| On sale | yes, since 26 Dec 2026, 12:56 ET |
| One-time revive | product 3742256451, 149 R$, unchanged |

## What it does
- **Owners:** the Golden Freddy button on the death screen says FREE. No advert, no purchase window.
- **Everybody else:** the 149 R$ button as before, with the advert PERMANENT PASS (599) under it, in the big REVIVE? screen and as a row in REVIVE.EXE. On a phone with TEAM REVIVE showing, only the big screen has it (three rows is what fits).
- **Bought while dead:** works in the same death.
- **Shop:** SHOP.EXE > ITEMS, own section GOLDEN FREDDY under the pack banner. Not in the van's terminal (Brady's rule: no gamepasses there).
- **Rules:** same as the paid revive (down, night running, a survivor left to hunt), never on NIGHTMARE. No limit per night, but **15 seconds** between two free revives (counted from the moment his last run ends; chosen by Claude, `FREE_COOLDOWN` in `GoldenFreddyService`), so resetting can't spam it. Paid tokens that are still banked stay banked.
- The server checks ownership. A request from a player without the pass does nothing.
- **Not in Story or ENDLESS.** If those come back, their own scripts need the same change, and the shop text ("Nights 1 to 4") with it.

## Where it is
Lobby: `Monetization` (`Passes.golden_perm`), `LobbyComputer` (one section). Nights: `Monetization`, `GoldenFreddyService` (`passRevive`), `ReviveWindow`. All marked `u259`; the three night scripts are identical in all four nights. Originals: `ServerStorage.Backup_u259_GoldenPass` in each place.
If the pass is taken off sale on the dashboard, the death screen advert disappears by itself in new servers; owners keep their revive. The shop row stays.

## Versions
| Place | Live before (go back to this) | Live with the pass |
|---|---|---|
| Night 1 | v504 | v510 |
| Night 2 | v411 | v413 |
| Night 3 | v281 | v283 |
| Night 4 | v281 | v291 |
| Lobby | v683 | v688 |

Undo: Version history, restore the "live before" version of each place and publish, nights first, Lobby last; take the pass off sale.

## Tested (Studio, one player, 26 Dec)
- All four nights: the button comes up on a real death, a free revive makes you Golden Freddy, a request without the pass is refused (Nights 1, 2, 4), getting the pass while dead works in the same death (Nights 1, 2, 4).
- Night 4 also: click on FREE, the 15 s wait with 50 requests during it, NIGHTMARE, nobody left to hunt, the one-time revive and Second Shift with made-up receipts, phone size (iPhone 7).
- Lobby: price, click, OWNED, phone size.
- **Not tested:** the real purchase window (the test account counts as owner of every pass), two or more players, a real phone, the live game itself (not joined after publishing).

## Icon
The pass and the buttons use the existing Golden Freddy picture (`art/robux_icons/out/golden_freddy.png`, image 104189881452075). To make one that looks permanent, Brady attaches `art/shop_icons_FC-20/fazos_icons_reference.png` in ChatGPT and pastes:

```
Use the attached image as the exact style reference. It shows the icons my game already has. Create ONE new square icon that looks like it was drawn by the same artist for the same set.

Canvas: 1024 x 1024, one icon filling the whole canvas.

Style, copied from the reference: retro pixel art on a chunky 24 x 24 pixel grid, every pixel a perfect hard-edged square of the same size, thick near-black outline, flat colours with one lighter tone on the top left and one darker tone on the bottom right. No gradients, no blur, no glow, no soft shadows, no 3D look, no texture. Use only the colours in the reference.

Subject: the head of a golden robot bear with a small black top hat, a black bow tie and dark empty eye sockets with one tiny white pixel of light in each. Behind the head, a thick gold ring made of two curved arrows chasing each other in a circle, meaning "again and again, forever".

Flat dark green background, the same green as the reference background. The subject fills about 75 percent and is centred, so nothing important is lost if it is cropped to a circle.

No words, no letters, no numbers, no watermark, no border.
```

Screenshots: `u259_screenshots/`.

# FazOS style guide (required for every UI in FNAF Company)

**Rule (Stark, 21 Dec 2026): any UI made from now on follows FazOS.** The reference is the lobby's ELEVATOR.EXE window. Before you call a UI done, put a screenshot of it next to ELEVATOR.EXE. A gold frame around rounded cards is not FazOS.

Written by Stark's Claude (u143).

## Where the code is
- **Kit:** `ReplicatedStorage.FazOS` in the Lobby. Build new windows from it, don't redraw the parts. The Night places have an older copy without the full-window parts: copy the Lobby one over when a night needs them.
- **Reference window:** ELEVATOR.EXE in `StarterPlayerScripts.LobbyHUD`. It has its own copy of the same parts.
- **Examples of the kit:** PLAY.EXE and MISSING.EXE in `ReplicatedStorage.LobbyRework.Client`.
- **Art:** one atlas, `rbxassetid://103142628370725`, painted by `art/elevator_ui/`.

## The look
- Everything sits on a **3 px grid** and is drawn with `ResampleMode.Pixelated`. Corners are square or notched, never round.
- Gold riveted frame, gold title bar with a dark pixel icon and `NAME.EXE`, small gold close box that turns red under the pointer.
- Black-green CRT screen with scanlines and a vignette, 18 px of padding, the lobby dimmed behind it.
- Sections: small green caption on top, controls under it, a dotted rule between groups.
- Scenes are 160x40 pixel art shown at x3, with something small that moves (a sign that flickers, a face that blinks).

| Colour | RGB | Used for |
|---|---|---|
| PHOS | 110, 255, 140 | titles, normal button text |
| PHOS_MID | 150, 205, 160 | captions, descriptions |
| PHOS_DIM | 112, 160, 120 | hints, idle timers |
| AMBER | 255, 186, 82 | numbers, host mark, rewards |
| RED | 255, 104, 88 | leave, erase, last seconds |
| VIOLET | 176, 140, 255 | nightmare only |
| CREAM | 236, 228, 210 | plain text |
| INK | 10, 9, 8 | text on green, amber or gold |

**Fonts:** Press Start 2P for titles, captions and buttons (12, or 14 to 16 for the main one). RobotoMono for sentences (13 to 16).

## Parts (`FazOS.` in the kit)
| Part | What it is |
|---|---|
| `app` | the full window: open animation, drag, close, and the layout that draws the text biggest |
| `cap`, `line`, `rule` | caption, text, dotted rule |
| `button` | 9-slice button with hover, press and gamepad focus |
| `segments`, `stepper` | pick one of a few; minus, number, plus |
| `chip` | status box: NEW amber, CLEARED or SOLVED green |
| `portrait`, `banner`, `scene` | animatronic face, scene, pixel art from rows of letters |
| `link` | quiet red text button (LEAVE) |
| `sfx` | open, tick and go sounds |
| `sprite`, `Icons` | hand-drawn pixel icons: `FazOS.sprite(parent, name, pixelSize, position, anchor, zIndex)`. Add new ones to `Icons` |
| `aside` | hides Roblox's player list while a window is open (u153) |
| `shield` | stops clicks on empty window space from closing the window (u153) |

**Button skins:** `box_card` normal, `box_green` chosen, `box_red` hard or erase, `box_violet` nightmare, `box_dead` not available, `box_amber` the one main action of the window.

## Don't
- **Never use emoji or symbol characters anywhere in any UI (Stark, 21 Dec 2026). Always draw pixel art.** Use the atlas icons (star, check, lock, play, close, minus, plus, elevator) or a small pixel sprite.
- No `UICorner`, `UIStroke`, gradients or flat coloured cards.
- No more than one amber button in a window.
- No `TextScaled`. Set the size and let `app` scale the whole window.

## Check before you finish
- Touch targets are at least 44 px before scaling.
- It works with mouse, touch and a gamepad, on a wide screen and a tall one (give `app.layouts` both).
- Every button and message the old window had is still there.
- Hide Roblox's player list (`Enum.CoreGuiType.PlayerList`) while a full-size window is open and restore it on close. It covers the top right corner and swallows clicks on the X even when it looks empty. `hideDock` in `LobbyRework.Client` does this.
- `FazOS.app` refits itself when its ScreenGui changes size. Don't rely on the camera's `ViewportSize` signal alone: it fires before the ScreenGui's `AbsoluteSize` updates.

## One menu at a time (`FazMenus`)
**Rule (Brady, 21 Dec 2026): opening a menu closes the one that was open. Nothing overlaps, and the rest of the screen stays up.** Built for Story by Brady's Claude; the Lobby gets the same module next (see `CLAIMS.md`).

Code: `ReplicatedStorage.FazMenus` in the Story place (99397693698781). It does not depend on Story: copy the module as it is.

1. Once: `Menus.register("bag", { close = Bag.close, root = app.root, first = function() return firstButton end })`
2. When opening: `if not Menus.open("bag") then return end`. This closes the open menu. `false` means not now (cutscene or a window that can't be dismissed).
3. When closing: `Menus.closed("bag")`.

| Field or call | Use |
|---|---|
| `locked = true` | the player can't dismiss it and nothing replaces it |
| `full = true` | the window covers the whole screen, so chat and player list always step aside |
| `back` | returns true when it closed a page inside the window (B goes back one step first) |
| `Menus.block(key, on)` | cutscenes: closes the menu and keeps menus shut |
| `Menus.closeAll()`, `isOpen(id)`, `changed(fn)` | also the player attribute `MenuOpen` |

It draws one shade **under** the HUD, frees the mouse, closes on X, gamepad B or a click beside the window, moves gamepad focus into the window, and pauses world prompts. Roblox's chat and player list step aside only when the window would lie on them, because they swallow clicks even while they look empty.

**Look:** every window opens with `app.show()`, sits in the centre under whatever is at the top of the screen (`app.top`, in pixels), and closes the same way.

**Fixed in the Lobby's kit (u153, 22 Dec 2026):** a window could open at the wrong size because the resize set the right size but the opening tween overwrote it. `FazOS.app` now cancels that tween in `fit`. Any older copy of the kit still has the bug.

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

**Button skins:** `box_card` normal, `box_green` chosen, `box_red` hard or erase, `box_violet` nightmare, `box_dead` not available, `box_amber` the one main action of the window.

## Don't
- No emoji. Use the atlas icons (star, check, lock, play, close, minus, plus, elevator) or a small pixel sprite.
- No `UICorner`, `UIStroke`, gradients or flat coloured cards.
- No more than one amber button in a window.
- No `TextScaled`. Set the size and let `app` scale the whole window.

## Check before you finish
- Touch targets are at least 44 px before scaling.
- It works with mouse, touch and a gamepad, on a wide screen and a tall one (give `app.layouts` both).
- Every button and message the old window had is still there.
- Hide Roblox's player list (`Enum.CoreGuiType.PlayerList`) while a full-size window is open and restore it on close. It covers the top right corner and swallows clicks on the X even when it looks empty. `hideDock` in `LobbyRework.Client` does this.
- `FazOS.app` refits itself when its ScreenGui changes size. Don't rely on the camera's `ViewportSize` signal alone: it fires before the ScreenGui's `AbsoluteSize` updates.

# ELEVATOR.EXE pixel art (FNAF Company lobby)

The art for the lobby's elevator window, painted by code. Started by quindejason's Claude on 5 Dec 2026 and finished (wired into `LobbyHUD`) the same day.

- `make_elevator_ui.py` paints every sprite into `out/`: animatronic heads with a blink frame, night banners with a flicker frame, 9-slice boxes, the gold frame and title bar, icons and scanlines. `out/preview.png` shows them all.
- `pack_atlas.py` packs `out/*.png` into `out/atlas.png` plus `out/atlas.json` (each sprite's rect).
- The atlas is uploaded as Roblox image **103142628370725**. `LobbyHUD` reads it with `ImageRectOffset`/`ImageRectSize` at x3, `ResampleMode = Pixelated`. Its rect table (`SPR`) must match `atlas.json`.
- **To change the art:** edit and run `make_elevator_ui.py`, then `pack_atlas.py`. Upload the new `atlas.png`, then put the new id in `LobbyHUD` (`ATLAS`). If the packing changed, also update `SPR`.

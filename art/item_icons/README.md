# Item icons

`make_item_icons.py` paints the game's 32x32 pixel item icons and the parts of the blink eye into one sheet.

- Run: `python make_item_icons.py`. It writes `out/icons.png` (the sheet), `out/icons.json` (where each icon sits) and `out/preview.png` (all icons enlarged).
- In Roblox the sheet is image asset `106427868352307`. `ReplicatedStorage.ItemIcons` holds the same rectangles as `icons.json`. If you add an icon, re-run the script, upload the new sheet as an Image, then update `SHEET` and `RECT` in that module.
- Use in a script: `Icons.new("shovel", 1.5, parent)` makes a 48x48 icon; `Icons.set(imageLabel, "taser")` shows one on an existing ImageLabel.

#!/usr/bin/env python3
"""Pack ./out/*.png (from make_elevator_ui.py) into one sprite sheet, out/atlas.png, plus out/atlas.json with each
sprite's rect. One upload and one texture for the whole ELEVATOR.EXE window; Roblox shows parts of it with
ImageRectOffset / ImageRectSize (9-slice SliceCenter is relative to that rect). Run after make_elevator_ui.py."""
import json
import os

from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")
BOXES = ["box_card", "box_hover", "box_dead", "box_well", "box_green", "box_red", "box_violet", "box_amber",
         "box_amber_hover", "box_amber_down", "box_gold", "box_red_btn"]

place = {"banners": (0, 0), "portraits": (0, 122), "icons": (122, 122)}
for i, k in enumerate(BOXES):
    place[k] = (i * 16, 172)
place["frame"] = (192, 172)
place["titlebar"] = (210, 172)
place["scan"] = (228, 172)

atlas = Image.new("RGBA", (320, 188), (0, 0, 0, 0))
rects = {}
for name, (x, y) in place.items():
    im = Image.open(os.path.join(OUT, name + ".png")).convert("RGBA")
    atlas.paste(im, (x, y))
    rects[name] = [x, y, im.width, im.height]
atlas.save(os.path.join(OUT, "atlas.png"))
with open(os.path.join(OUT, "atlas.json"), "w") as f:
    json.dump(rects, f, indent=1)
print("atlas 320x188,", len(rects), "sprites")

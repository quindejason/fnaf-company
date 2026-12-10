#!/usr/bin/env python3
"""Temu Flashlight gamepass icon (u95-ish, Stark's Claude, 10 Dec 2026). 64x64 pixel art scaled x8 to 512x512.
Same style as art/robux_icons/make_robux_icons.py. Run: python make_temu_icon.py -> out/temu_flashlight.png"""
import os
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, "out"); os.makedirs(OUT, exist_ok=True)
INK = (22, 15, 12, 255)
im = Image.new("RGBA", (64, 64), (0, 0, 0, 255)); d = ImageDraw.Draw(im)
for y in range(64):                                   # night background
    t = y / 63; d.line([(0, y), (63, y)], fill=(int(14 + 10 * t), int(18 + 12 * t), int(40 + 14 * t), 255))
for sx, sy in [(5,6),(12,14),(20,5),(8,50),(16,58),(26,11),(3,30),(58,58),(46,8)]: d.point((sx, sy), fill=(120, 130, 170, 255))
# beam (drawn first, behind the torch): wide cone from the lens to the right edge
beam = Image.new("RGBA", (64, 64), (0, 0, 0, 0)); bd = ImageDraw.Draw(beam)
bd.polygon([(48, 28), (48, 48), (63, 63), (63, 6)], fill=(255, 240, 170, 120))
bd.polygon([(48, 31), (48, 45), (63, 54), (63, 16)], fill=(255, 250, 215, 150))
im = Image.alpha_composite(im, beam); d = ImageDraw.Draw(im)
def rect(box, fill):
    x0, y0, x1, y1 = box; d.rectangle((x0-1, y0-1, x1+1, y1+1), fill=INK); d.rectangle(box, fill=fill)
# body: chunky black box, carry handle on top with red buttons, gold housing with 4 small lights, big lens at the front
rect((6, 26, 40, 48), (34, 36, 42, 255)); d.rectangle((6, 26, 40, 28), (62, 66, 76, 255)[:3] + (255,))
rect((8, 44, 38, 47), (52, 54, 62, 255))                                         # bumper
for gx in (12, 15, 18): d.line([(gx, 31), (gx, 41)], fill=(16, 17, 20, 255))     # side vents
d.rectangle((9, 16, 11, 25), fill=INK); d.rectangle((26, 16, 28, 25), fill=INK)  # handle posts
rect((8, 12, 29, 16), (44, 46, 54, 255))                                         # handle bar
for bx in (11, 17, 23): rect((bx, 9, bx + 2, 11), (226, 36, 36, 255)); d.point((bx, 9), fill=(255, 170, 170, 255))
rect((29, 12, 43, 27), (222, 174, 64, 255)); d.rectangle((29, 12, 43, 14), fill=(255, 226, 130, 255))   # gold housing
for lx, ly in [(31, 16), (37, 16), (31, 22), (37, 22)]:
    d.rectangle((lx, ly, lx + 3, ly + 3), fill=(255, 252, 220, 255), outline=(130, 92, 24, 255))
d.ellipse((35, 24, 49, 52), fill=INK); d.ellipse((36, 25, 48, 51), fill=(206, 210, 216, 255)); d.ellipse((38, 28, 46, 48), fill=(255, 246, 190, 255)); d.ellipse((40, 33, 44, 43), fill=(255, 255, 245, 255))
im.convert("RGB").resize((512, 512), Image.NEAREST).save(os.path.join(OUT, "temu_flashlight.png"))

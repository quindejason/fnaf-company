#!/usr/bin/env python3
"""u101 (10 Dec 2026, quindejason's Claude): the five Robux items that still had Roblox's default icon.
Same style as make_robux_icons.py (64x64 cartoon pixel art, scaled x8 to 512x512). Run -> out/*.png
  infinite_taser.png  (game pass 2116507116)    taser_turret.png  (game pass 2117467137)
  friendly_animatronic.png (product 3742605118) skip_next_reward.png (3740945581)  skip_all_rewards.png (3740945674)"""
import os, math
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
# reuse the helpers without re-painting the old icons: exec only the helper part
src = open(os.path.join(HERE, "make_robux_icons.py")).read().split("# 1 cupcake")[0]
g = {"__file__": os.path.join(HERE, "make_robux_icons.py")}; exec(src, g)
new, bgfill, ell, rect, bear, save, INK = g["new"], g["bgfill"], g["ell"], g["rect"], g["bear"], g["save"], g["INK"]
W = (255, 255, 255, 255)
BLUE = (90, 200, 255, 255); BLUE2 = (170, 235, 255, 255); BLUE_D = (30, 110, 200, 255)

def bolt(d, pts, col=BLUE, glow=BLUE2):
    for i in range(len(pts) - 1):
        d.line([pts[i], pts[i + 1]], fill=INK, width=4)
    for i in range(len(pts) - 1):
        d.line([pts[i], pts[i + 1]], fill=col, width=2)
    for p in pts: d.point(p, fill=glow)

def sparks(d, pts):
    for x, y in pts:
        d.point((x, y), fill=BLUE2); d.point((x + 1, y), fill=BLUE); d.point((x, y + 1), fill=BLUE)

# 1 Infinite Taser: white sci-fi taser, blue glow strips, infinity sign, bolt from the emitter
im, d = new((0, 0, 0, 255)); bgfill(d, (14, 34, 70), (6, 10, 24))
for i in range(0, 64, 8): d.line([(48, 22), (i, 63)], fill=(20, 46, 90, 255))
rect(d, (8, 20, 40, 32), (236, 240, 245, 255))          # body
rect(d, (38, 18, 50, 34), (70, 78, 90, 255))            # emitter block
rect(d, (12, 30, 22, 50), (236, 240, 245, 255))         # grip
rect(d, (22, 32, 28, 38), (70, 78, 90, 255))            # trigger guard
d.rectangle((10, 23, 38, 24), fill=BLUE); d.rectangle((14, 34, 15, 47), fill=BLUE)   # glow strips
for y in (20, 24, 28, 32): d.point((51, y), fill=BLUE2)
bolt(d, [(51, 26), (55, 21), (54, 26), (60, 18)])
sparks(d, [(58, 24), (61, 28), (56, 14)])
# infinity sign
cx, cy = 34, 50
for a in range(0, 360, 4):
    t = math.radians(a); s = 1 + math.sin(t) ** 2
    x = cx + 13 * math.cos(t) / s; y = cy + 13 * math.sin(t) * math.cos(t) / s
    d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=INK)
for a in range(0, 360, 3):
    t = math.radians(a); s = 1 + math.sin(t) ** 2
    x = cx + 13 * math.cos(t) / s; y = cy + 13 * math.sin(t) * math.cos(t) / s
    d.point((round(x), round(y)), fill=(255, 220, 90, 255)); d.point((round(x), round(y) + 1), fill=(255, 220, 90, 255))
save(im, "infinite_taser.png")

# 2 Taser Turret: turret on a van roof, bolt to a stunned animatronic silhouette
im, d = new((0, 0, 0, 255)); bgfill(d, (20, 26, 52), (8, 8, 18))
for sx, sy in [(6, 6), (20, 10), (44, 5), (58, 12), (30, 3)]: d.point((sx, sy), fill=(200, 210, 255, 255))
rect(d, (0, 50, 40, 63), (236, 232, 222, 255))          # van roof / box
d.rectangle((0, 56, 40, 57), fill=(200, 40, 40, 255))
rect(d, (10, 44, 26, 50), (70, 78, 90, 255))            # mount
ell(d, (8, 30, 28, 46), (236, 240, 245, 255))           # dome
rect(d, (24, 34, 40, 40), (70, 78, 90, 255))            # barrel
d.rectangle((12, 36, 22, 37), fill=BLUE); ell(d, (14, 32, 20, 38), BLUE)
bolt(d, [(41, 37), (46, 31), (45, 36), (52, 28)])
# animatronic head silhouette with stars (stunned)
ell(d, (46, 14, 62, 30), (110, 70, 40, 255)); ell(d, (44, 11, 50, 17), (110, 70, 40, 255)); ell(d, (58, 11, 64, 17), (110, 70, 40, 255))
d.line([(50, 19), (52, 21)], fill=INK); d.line([(52, 19), (50, 21)], fill=INK)
d.line([(56, 19), (58, 21)], fill=INK); d.line([(58, 19), (56, 21)], fill=INK)
for sx, sy in [(46, 8), (54, 6), (62, 9)]:
    d.point((sx, sy), fill=(255, 230, 60, 255)); d.point((sx - 1, sy), fill=(255, 230, 60, 255)); d.point((sx + 1, sy), fill=(255, 230, 60, 255)); d.point((sx, sy - 1), fill=(255, 230, 60, 255)); d.point((sx, sy + 1), fill=(255, 230, 60, 255))
sparks(d, [(48, 32), (52, 34), (44, 26)])
save(im, "taser_turret.png")

# 3 Friendly Animatronic: a friendly Glamrock-style bear with a star badge, thumbs-up glow, warm stage light
im, d = new((0, 0, 0, 255)); bgfill(d, (120, 40, 140), (30, 10, 50))
for i in range(0, 64, 6): d.line([(32, 0), (i, 63)], fill=(140, 60, 160, 255))
bear(d, 32, 30, 19, (150, 92, 50, 255), (186, 130, 80, 255), (232, 200, 150, 255), hat=(40, 40, 46, 255), bow=(40, 40, 46, 255))
d.arc((24, 32, 40, 44), 20, 160, fill=INK, width=2)     # big smile
for x0 in (21, 36):                                      # glam eye shadow
    d.rectangle((x0, 21, x0 + 6, 22), fill=(60, 180, 255, 255))
# lightning-bolt badge on the chest (Glamrock style)
d.polygon([(30, 52), (35, 52), (32, 57), (36, 57), (29, 63), (31, 58), (27, 58)], fill=(255, 220, 60, 255), outline=INK)
# little stars
for sx, sy in [(8, 10), (56, 8), (6, 46), (58, 44)]:
    for dx, dy in [(0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)]: d.point((sx + dx, sy + dy), fill=(255, 230, 90, 255))
save(im, "friendly_animatronic.png")

def gift(d, x, y, w, h, box, rib):
    rect(d, (x, y, x + w, y + h), box)
    d.rectangle((x + w // 2 - 1, y, x + w // 2 + 1, y + h), fill=rib)
    d.rectangle((x, y + h // 3, x + w, y + h // 3 + 2), fill=rib)
    for sx in (-1, 1): d.polygon([(x + w // 2, y), (x + w // 2 + sx * 7, y - 6), (x + w // 2 + sx * 7, y + 1)], fill=rib, outline=INK)

def arrows(d, x, y, n, col):
    for i in range(n):
        ax = x + i * 9
        d.polygon([(ax, y - 7), (ax + 8, y), (ax, y + 7)], fill=INK)
        d.polygon([(ax + 1, y - 5), (ax + 6, y), (ax + 1, y + 5)], fill=col)

# 4 Skip Next Reward: one gift + one fast-forward arrow
im, d = new((0, 0, 0, 255)); bgfill(d, (20, 80, 50), (6, 24, 14))
for i in range(0, 64, 8): d.line([(20, 34), (i, 0)], fill=(26, 98, 62, 255))
gift(d, 6, 26, 26, 24, (230, 60, 70, 255), (255, 220, 80, 255))
arrows(d, 38, 38, 2, (120, 255, 150, 255))
d.rectangle((52, 30, 55, 46), fill=INK); d.rectangle((53, 31, 54, 45), fill=(120, 255, 150, 255))   # |>> skip bar
save(im, "skip_next_reward.png")

# 5 Skip All Rewards: a stack of gifts + triple arrows
im, d = new((0, 0, 0, 255)); bgfill(d, (110, 80, 10), (30, 20, 4))
for i in range(0, 64, 8): d.line([(22, 36), (i, 0)], fill=(130, 96, 20, 255))
gift(d, 4, 40, 18, 16, (60, 140, 240, 255), (255, 220, 80, 255))
gift(d, 22, 40, 18, 16, (230, 60, 70, 255), (255, 220, 80, 255))
gift(d, 13, 22, 18, 16, (150, 80, 220, 255), (255, 220, 80, 255))
arrows(d, 40, 14, 2, (255, 230, 90, 255))
d.rectangle((58, 6, 61, 22), fill=INK); d.rectangle((59, 7, 60, 21), fill=(255, 230, 90, 255))
save(im, "skip_all_rewards.png")
print("ok")

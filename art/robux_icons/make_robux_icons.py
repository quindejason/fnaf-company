#!/usr/bin/env python3
"""Robux item icons (cupcake pass, Golden Freddy revive, two jumpscare products). Cartoon pixel art, 64x64 grid
scaled x8 to 512x512 (Roblox product icon size). Run: python make_robux_icons.py -> out/*.png"""
import os
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, "out"); os.makedirs(OUT, exist_ok=True)
INK = (22, 15, 12, 255)
def new(bg):
    im = Image.new("RGBA", (64, 64), bg); return im, ImageDraw.Draw(im)
def bgfill(d, top, bot):
    for y in range(64):
        t = y / 63; d.line([(0, y), (63, y)], fill=tuple(int(top[i] + (bot[i] - top[i]) * t) for i in range(3)) + (255,))
def ell(d, box, fill): 
    x0,y0,x1,y1 = box; d.ellipse((x0-1,y0-1,x1+1,y1+1), fill=INK); d.ellipse(box, fill=fill)
def rect(d, box, fill):
    x0,y0,x1,y1 = box; d.rectangle((x0-1,y0-1,x1+1,y1+1), fill=INK); d.rectangle(box, fill=fill)
def bear(d, cx, cy, r, fur, fur2, muzzle, eye_open=True, mouth=False, hat=None, bow=None):
    ell(d, (cx-r-r//3, cy-r-r//4, cx-r+r//3, cy-r//3+r//4), fur)   # ears
    ell(d, (cx+r-r//3, cy-r-r//4, cx+r+r//3, cy-r//3+r//4), fur)
    ell(d, (cx-r+1, cy-r+1, cx-r+r//2, cy-r+r//2), fur2); ell(d, (cx+r-r//2, cy-r+1, cx+r-1, cy-r+r//2), fur2)
    ell(d, (cx-r, cy-r, cx+r, cy+r), fur)
    ell(d, (cx-r//2-1, cy+1, cx+r//2+1, cy+r-1), muzzle)
    ey = cy - r//3
    for ex in (cx - r//2, cx + r//2):
        ell(d, (ex-4, ey-4, ex+4, ey+4), (255,255,255,255))
        d.ellipse((ex-2, ey-2, ex+2, ey+2), fill=(30,120,230,255) if eye_open else INK)
        d.point((ex-1, ey-1), fill=(255,255,255,255))
    d.ellipse((cx-3, cy+2, cx+3, cy+6), fill=INK)
    if mouth:
        d.rectangle((cx-r//2+1, cy+r//2, cx+r//2-1, cy+r-3), fill=(110,20,20,255))
        for tx in range(cx-r//2+2, cx+r//2-1, 4): d.rectangle((tx, cy+r//2, tx+1, cy+r//2+2), fill=(255,255,255,255))
    if hat:
        rect(d, (cx-r//2, cy-r-9, cx+r//2, cy-r+2), hat); rect(d, (cx-r//2-3, cy-r, cx+r//2+3, cy-r+3), hat)
    if bow:
        for sx in (-1, 1): d.polygon([(cx, cy+r+2), (cx+sx*8, cy+r-2), (cx+sx*8, cy+r+6)], fill=bow, outline=INK)
        ell(d, (cx-2, cy+r, cx+2, cy+r+4), bow)
def save(im, name): im.convert("RGB").resize((512,512), Image.NEAREST).save(os.path.join(OUT, name))

# 1 cupcake
im, d = new((0,0,0,255)); bgfill(d, (255,196,214), (255,236,196))
pts = [(14,36),(50,36),(45,58),(19,58)]; d.polygon([(p[0]-1,p[1]-1) for p in pts] , fill=INK)
d.polygon(pts, fill=(222,150,72,255), outline=INK)
for x in range(22, 46, 5): d.line([(x,38),(x-1,57)], fill=(176,106,46,255))
ell(d, (10,28,54,42), (255,150,190,255)); ell(d, (14,20,50,34), (255,180,210,255)); ell(d, (20,12,44,26), (255,210,228,255)); ell(d, (26,6,38,16), (255,236,244,255))
ell(d, (28,0,36,8), (230,30,50,255)); d.point((31,2), fill=(255,255,255,255))
for sx, sy in [(18,30),(30,24),(40,30),(24,22),(34,17)]: d.rectangle((sx,sy,sx+2,sy+1), fill=((90,200,255,255) if (sx+sy)%2 else (255,240,90,255)))
save(im, "cupcake.png")
# 2 Golden Freddy
im, d = new((0,0,0,255)); bgfill(d, (60,40,90), (20,10,30))
for i in range(0,64,8): d.line([(32,32),(i,0)], fill=(80,56,110,255))
bear(d, 32, 34, 20, (240,200,60,255), (255,236,130,255), (255,226,120,255), hat=(60,48,20,255), bow=(60,48,20,255))
d.rectangle((26,30,30,34), fill=INK); d.rectangle((34,30,38,34), fill=INK)  # hollow eye sockets
save(im, "golden_freddy.png")
# 3 fake jumpscare teammates (Freddy yelling, burst)
im, d = new((0,0,0,255)); bgfill(d, (90,10,10), (20,0,0))
for a in range(0,64,6): d.polygon([(32,32),(a,0),(a+3,0)], fill=(150,20,20,255)); d.polygon([(32,32),(a,63),(a+3,63)], fill=(150,20,20,255))
bear(d, 32, 33, 21, (140,86,44,255), (176,120,70,255), (214,176,120,255), mouth=True, hat=(30,30,34,255), bow=(30,30,34,255))
d.rectangle((50,6,53,16), fill=(255,230,60,255)); d.rectangle((50,19,53,22), fill=(255,230,60,255))
save(im, "fake_jumpscare_teammates.png")
# 4 jumpscare lobby (bigger scare + crowd)
im, d = new((0,0,0,255)); bgfill(d, (30,10,60), (10,0,20))
for x in (6,22,38,54): 
    ell(d, (x-5,44,x+5,54), (190,190,205,255)); rect(d, (x-6,55,x+6,63), (90,110,180,255))
bear(d, 32, 22, 17, (140,86,44,255), (176,120,70,255), (214,176,120,255), mouth=True, hat=(30,30,34,255))
for x in (6,22,38,54): d.rectangle((x-1,46,x+1,48), fill=INK); d.rectangle((x-3,46,x-2,47), fill=INK)
d.rectangle((58,4,61,14), fill=(255,230,60,255)); d.rectangle((58,17,61,20), fill=(255,230,60,255)); d.rectangle((2,4,5,14), fill=(255,230,60,255)); d.rectangle((2,17,5,20), fill=(255,230,60,255))
save(im, "jumpscare_lobby.png")

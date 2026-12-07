#!/usr/bin/env python3
"""FNAF Company item icons, painted by code (quindejason's Claude, 5 Dec 2026).

Every item, upgrade, training stat and title gets a 32x32 pixel-art icon in the lobby's style (chunky dark outline,
three-tone shading, muted colours). The blink meter's eye is here too (sclera, iris in three colours, eyelid frames).
Everything goes into ONE sheet, out/icons.png, plus out/icons.json with each sprite's rect, so Roblox needs one upload.
Shown in game at whole-number scales with ResampleMode Pixelated.

Run:  python make_item_icons.py      (needs Pillow)   ->  out/icons.png, out/icons.json, out/preview.png
"""
import json
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
os.makedirs(OUT, exist_ok=True)
S = 32
INK = (22, 15, 12, 255)

# palette: (shadow, base, light, highlight)
METAL = [(62, 66, 74), (112, 118, 128), (168, 174, 184), (226, 230, 236)]
WOOD = [(84, 50, 28), (128, 82, 44), (174, 120, 66), (210, 160, 100)]
RED = [(110, 22, 22), (180, 40, 34), (228, 82, 66), (255, 150, 130)]
CREAM = [(170, 158, 136), (214, 204, 182), (238, 230, 212), (255, 252, 240)]
GREENN = [(40, 120, 56), (90, 220, 110), (160, 255, 170), (230, 255, 236)]
BLUE = [(34, 70, 128), (70, 132, 210), (130, 190, 250), (210, 240, 255)]
YELLOW = [(150, 100, 20), (220, 168, 40), (250, 214, 90), (255, 244, 180)]
PURPLE = [(62, 34, 108), (112, 66, 182), (166, 120, 236), (220, 196, 255)]
OLIVE = [(56, 62, 34), (92, 100, 54), (130, 138, 76), (170, 176, 110)]
DARK = [(26, 28, 32), (46, 50, 56), (72, 78, 86), (110, 116, 126)]
PINK = [(140, 50, 70), (210, 96, 120), (244, 150, 168), (255, 210, 220)]
CARD = [(120, 84, 48), (168, 124, 76), (204, 162, 106), (232, 200, 150)]
GOLD = [(140, 96, 30), (214, 168, 82), (255, 222, 150), (255, 246, 210)]


def c(p, i, a=255):
    return tuple(p[i]) + (a,)


def canvas():
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def outline(im, col=INK):
    """Dark 1px outline around every fully opaque pixel (8-neighbour for the chunky lobby look)."""
    px = im.load()
    w, h = im.size
    solid = [[px[x, y][3] == 255 for y in range(h)] for x in range(w)]
    for x in range(w):
        for y in range(h):
            if solid[x][y]:
                continue
            near = False
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and solid[nx][ny]:
                    near = True
                    break
            if near:
                px[x, y] = col
    return im


def glow(im, col, radius=2, strength=90):
    """Soft pixel glow behind everything (only on empty pixels)."""
    px = im.load()
    w, h = im.size
    src = [(x, y) for x in range(w) for y in range(h) if px[x, y][3] == 255 and px[x, y][:3] != INK[:3]]
    add = {}
    for (x, y) in src:
        for dx in range(-radius, radius + 1):
            for dy in range(-radius, radius + 1):
                d = abs(dx) + abs(dy)
                if d == 0 or d > radius:
                    continue
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] == 0:
                    a = int(strength * (1 - (d - 1) / radius))
                    add[(nx, ny)] = max(add.get((nx, ny), 0), a)
    for (x, y), a in add.items():
        px[x, y] = tuple(col) + (a,)
    return im


def P(d, xy, col):
    d.point(xy, fill=col)


def line(d, pts, col, w=1):
    d.line(pts, fill=col, width=w)


ICONS = {}


def icon(name):
    def deco(fn):
        ICONS[name] = fn
        return fn
    return deco


# ------------------------------------------------------------------------------------------------ tools
@icon("shovel")
def _():
    im, d = canvas()
    # handle: diagonal wood shaft top-right to centre
    for i in range(14):
        x, y = 24 - i, 5 + i
        P(d, (x, y), c(WOOD, 1)); P(d, (x + 1, y), c(WOOD, 2)); P(d, (x, y + 1), c(WOOD, 0))
        P(d, (x - 1, y + 1), c(WOOD, 0)); P(d, (x + 1, y - 1), c(WOOD, 3))
    # D grip
    d.rectangle((23, 2, 28, 3), fill=c(WOOD, 2)); d.rectangle((23, 4, 24, 6), fill=c(WOOD, 1)); d.rectangle((27, 4, 28, 6), fill=c(WOOD, 1))
    P(d, (24, 2), c(WOOD, 3)); P(d, (25, 2), c(WOOD, 3))
    # metal collar
    d.polygon([(10, 17), (13, 14), (15, 16), (12, 19)], fill=c(METAL, 1)); P(d, (12, 15), c(METAL, 3))
    # blade (spade)
    d.polygon([(3, 22), (9, 16), (16, 23), (12, 27), (6, 29), (3, 28)], fill=c(METAL, 1))
    d.polygon([(4, 22), (9, 17), (12, 20), (6, 26), (4, 26)], fill=c(METAL, 2))
    line(d, [(5, 22), (9, 18)], c(METAL, 3))
    line(d, [(8, 27), (14, 23)], c(METAL, 0))
    P(d, (4, 28), c(METAL, 0)); P(d, (5, 28), c(METAL, 0))
    # dirt on the tip
    P(d, (5, 27), c(WOOD, 0)); P(d, (7, 27), c(WOOD, 0)); P(d, (4, 26), c(WOOD, 1))
    return outline(im)


@icon("taser")
def _():
    im, d = canvas()
    # body
    d.rectangle((6, 11, 23, 18), fill=c(YELLOW, 1))
    d.rectangle((6, 11, 23, 12), fill=c(YELLOW, 2)); line(d, [(7, 11), (14, 11)], c(YELLOW, 3))
    d.rectangle((6, 17, 23, 18), fill=c(YELLOW, 0))
    # black nose
    d.rectangle((22, 10, 26, 19), fill=c(DARK, 1)); line(d, [(23, 10), (26, 10)], c(DARK, 3))
    # grip
    d.polygon([(8, 18), (14, 18), (13, 27), (7, 27)], fill=c(DARK, 1))
    line(d, [(9, 19), (8, 26)], c(DARK, 3))
    for y in (21, 23, 25):
        line(d, [(9, y), (12, y)], c(DARK, 0))
    # trigger
    d.rectangle((15, 19, 16, 22), fill=c(DARK, 2))
    # warning stripes
    for x in (9, 13, 17):
        line(d, [(x, 13), (x + 2, 15)], c(DARK, 1))
    # prongs + spark
    d.rectangle((27, 11, 28, 12), fill=c(METAL, 2)); d.rectangle((27, 17, 28, 18), fill=c(METAL, 2))
    outline(im)
    sp = [(29, 12), (30, 13), (29, 14), (30, 15), (29, 16), (30, 17)]
    for p in sp:
        P(d, p, c(BLUE, 3))
    P(d, (31, 14), c(BLUE, 2)); P(d, (28, 14), c(BLUE, 2)); P(d, (31, 16), c(BLUE, 1))
    return im


@icon("grenade")
def _():
    im, d = canvas()
    d.rounded_rectangle((8, 10, 23, 28), radius=4, fill=c(OLIVE, 1))
    d.rectangle((9, 11, 11, 26), fill=c(OLIVE, 2)); line(d, [(10, 12), (10, 18)], c(OLIVE, 3))
    d.rectangle((20, 11, 22, 27), fill=c(OLIVE, 0))
    # blue band
    d.rectangle((8, 17, 23, 20), fill=c(BLUE, 1)); line(d, [(9, 17), (22, 17)], c(BLUE, 2)); P(d, (10, 18), c(BLUE, 3))
    line(d, [(8, 20), (23, 20)], c(BLUE, 0))
    # cap + lever
    d.rectangle((12, 6, 19, 10), fill=c(METAL, 1)); line(d, [(13, 6), (18, 6)], c(METAL, 3))
    d.polygon([(19, 6), (25, 9), (25, 17), (23, 17), (23, 10), (19, 8)], fill=c(METAL, 2))
    line(d, [(20, 6), (24, 8)], c(METAL, 3))
    outline(im)
    # pin ring (thin, after outline so it stays delicate)
    d.ellipse((5, 2, 11, 8), outline=c(METAL, 3))
    P(d, (11, 6), c(METAL, 2)); P(d, (12, 7), c(METAL, 2))
    return im


@icon("glowstick")
def _():
    im, d = canvas()
    for i in range(18):
        x, y = 7 + i, 24 - i
        P(d, (x, y), c(GREENN, 1)); P(d, (x + 1, y), c(GREENN, 2)); P(d, (x, y - 1), c(GREENN, 2)); P(d, (x + 1, y - 1), c(GREENN, 3))
        P(d, (x, y + 1), c(GREENN, 0))
    # caps
    d.rectangle((5, 24, 8, 27), fill=c(DARK, 2)); d.rectangle((24, 4, 27, 7), fill=c(DARK, 2))
    P(d, (6, 24), c(DARK, 3)); P(d, (25, 4), c(DARK, 3))
    outline(im)
    glow(im, GREENN[2], radius=3, strength=110)
    return im


@icon("medkit")
def _():
    im, d = canvas()
    # handle
    d.rectangle((12, 5, 19, 6), fill=c(DARK, 2)); d.rectangle((12, 5, 13, 9), fill=c(DARK, 2)); d.rectangle((18, 5, 19, 9), fill=c(DARK, 2))
    # case
    d.rectangle((4, 9, 27, 27), fill=c(CREAM, 1))
    d.rectangle((4, 9, 27, 11), fill=c(CREAM, 2)); line(d, [(5, 9), (26, 9)], c(CREAM, 3))
    d.rectangle((4, 25, 27, 27), fill=c(CREAM, 0)); line(d, [(27, 10), (27, 27)], c(CREAM, 0))
    line(d, [(4, 13), (27, 13)], c(CREAM, 0))   # lid seam
    # cross
    d.rectangle((13, 15, 18, 25), fill=c(RED, 1)); d.rectangle((10, 18, 21, 22), fill=c(RED, 1))
    line(d, [(13, 15), (18, 15)], c(RED, 2)); line(d, [(10, 18), (12, 18)], c(RED, 2)); line(d, [(19, 18), (21, 18)], c(RED, 2))
    P(d, (14, 16), c(RED, 3))
    line(d, [(13, 25), (18, 25)], c(RED, 0)); line(d, [(10, 22), (21, 22)], c(RED, 0))
    # latches
    P(d, (7, 13), c(METAL, 2)); P(d, (24, 13), c(METAL, 2))
    return outline(im)


@icon("battery")
def _():
    im, d = canvas()
    d.rectangle((14, 3, 17, 5), fill=c(METAL, 2)); P(d, (15, 3), c(METAL, 3))
    d.rectangle((9, 6, 22, 28), fill=c(DARK, 1))
    d.rectangle((10, 6, 12, 28), fill=c(DARK, 2)); line(d, [(11, 7), (11, 26)], c(DARK, 3))
    d.rectangle((20, 6, 22, 28), fill=c(DARK, 0))
    # gold band
    d.rectangle((9, 6, 22, 12), fill=c(YELLOW, 1)); d.rectangle((10, 6, 12, 12), fill=c(YELLOW, 2)); line(d, [(11, 7), (11, 11)], c(YELLOW, 3))
    d.rectangle((20, 6, 22, 12), fill=c(YELLOW, 0))
    # plus sign
    line(d, [(15, 17), (15, 21)], c(YELLOW, 2)); line(d, [(13, 19), (17, 19)], c(YELLOW, 2))
    # charge pips
    for y in (24, 26):
        line(d, [(13, y), (18, y)], c(GREENN, 1))
    return outline(im)


@icon("adrenaline")
def _():
    im, d = canvas()
    # syringe diagonal from bottom-left (plunger) to top-right (needle)
    def diag(x0, y0, n, w, pal, lit=True):
        for i in range(n):
            for k in range(w):
                x, y = x0 + i + k, y0 - i + k
                P(d, (x, y), c(pal, 1 if 0 < k < w - 1 else (2 if k == 0 else 0)))
    diag(9, 21, 11, 4, CREAM)                 # glass barrel
    diag(10, 21, 7, 2, RED)                    # red liquid inside
    for i in range(7):
        P(d, (10 + i, 21 - i), c(RED, 2))
    # finger flange
    line(d, [(5, 21), (9, 25)], c(METAL, 2), 2)
    # plunger rod + thumb pad
    line(d, [(3, 28), (8, 23)], c(METAL, 1), 2)
    line(d, [(1, 27), (4, 30)], c(METAL, 3), 2)
    # needle hub + needle
    d.rectangle((20, 9, 22, 11), fill=c(METAL, 2))
    outline(im)
    line(d, [(23, 8), (29, 2)], c(METAL, 3))
    P(d, (30, 1), c(METAL, 2))
    # highlight on the glass
    for i in range(1, 9):
        P(d, (9 + i, 21 - i), c(CREAM, 3))
    return im


@icon("guitar")
def _():
    im, d = canvas()
    # body (offset double cutaway), lower left
    d.ellipse((3, 15, 16, 28), fill=c(PURPLE, 1))
    d.ellipse((8, 12, 18, 22), fill=c(PURPLE, 1))
    d.ellipse((4, 16, 10, 22), fill=c(PURPLE, 2)); P(d, (6, 17), c(PURPLE, 3)); P(d, (5, 18), c(PURPLE, 3))
    d.ellipse((10, 22, 16, 28), fill=c(PURPLE, 0))
    # pickguard + pickups
    d.polygon([(8, 19), (12, 16), (15, 19), (11, 24)], fill=c(DARK, 1))
    line(d, [(9, 21), (12, 18)], c(METAL, 3)); line(d, [(11, 23), (14, 20)], c(METAL, 3))
    # neck
    for i in range(12):
        x, y = 15 + i, 16 - i
        P(d, (x, y), c(WOOD, 1)); P(d, (x + 1, y), c(WOOD, 2)); P(d, (x, y - 1), c(WOOD, 2))
        if i % 3 == 1:
            P(d, (x + 1, y - 1), c(PURPLE, 3))
    # bunny-ear headstock
    d.polygon([(25, 5), (27, 3), (30, 4), (29, 7), (27, 7)], fill=c(PURPLE, 1))
    line(d, [(27, 3), (26, 0)], c(PURPLE, 2), 2); line(d, [(29, 4), (31, 1)], c(PURPLE, 2), 2)
    outline(im)
    P(d, (28, 5), c(RED, 3))
    return im


# ------------------------------------------------------------------------------------------------ gear
@icon("backpack")
def _():
    im, d = canvas()
    d.rounded_rectangle((7, 6, 24, 28), radius=5, fill=c(OLIVE, 1))
    d.rectangle((8, 9, 10, 26), fill=c(OLIVE, 2)); line(d, [(9, 9), (9, 18)], c(OLIVE, 3))
    d.rectangle((21, 9, 23, 26), fill=c(OLIVE, 0))
    # top handle
    d.rectangle((13, 3, 18, 4), fill=c(OLIVE, 0)); P(d, (13, 5), c(OLIVE, 0)); P(d, (18, 5), c(OLIVE, 0))
    # flap
    d.rounded_rectangle((7, 6, 24, 14), radius=4, fill=c(OLIVE, 2)); line(d, [(10, 7), (21, 7)], c(OLIVE, 3))
    line(d, [(8, 14), (23, 14)], c(OLIVE, 0))
    # straps + buckles
    for x in (11, 19):
        d.rectangle((x, 13, x + 1, 19), fill=c(WOOD, 1)); d.rectangle((x - 1, 18, x + 2, 20), fill=c(METAL, 2))
    # front pocket
    d.rounded_rectangle((10, 20, 21, 27), radius=2, fill=c(OLIVE, 0)); line(d, [(11, 21), (20, 21)], c(OLIVE, 2))
    return outline(im)


@icon("stamina")   # Cardio Training: heart with a pulse line
def _():
    im, d = canvas()
    d.ellipse((4, 6, 16, 18), fill=c(RED, 1)); d.ellipse((15, 6, 27, 18), fill=c(RED, 1))
    d.polygon([(4, 13), (27, 13), (16, 27)], fill=c(RED, 1))
    d.ellipse((6, 8, 11, 13), fill=c(RED, 2)); P(d, (7, 9), c(RED, 3)); P(d, (8, 9), c(RED, 3)); P(d, (7, 10), c(RED, 3))
    d.polygon([(18, 20), (24, 14), (25, 15), (17, 23)], fill=c(RED, 0))
    outline(im)
    pts = [(1, 16), (8, 16), (10, 12), (13, 21), (16, 8), (19, 18), (21, 15), (30, 15)]
    line(d, pts, c(CREAM, 3))
    return im


@icon("flashlight")
def _():
    im, d = canvas()
    # body pointing right
    d.rectangle((3, 13, 16, 19), fill=c(DARK, 1)); line(d, [(4, 13), (15, 13)], c(DARK, 3)); line(d, [(3, 19), (16, 19)], c(DARK, 0))
    for x in (5, 7, 9):
        line(d, [(x, 15), (x, 18)], c(DARK, 0))
    d.rectangle((11, 14, 12, 15), fill=c(RED, 1))  # switch
    # head
    d.polygon([(16, 12), (21, 9), (21, 23), (16, 20)], fill=c(METAL, 1))
    line(d, [(17, 11), (20, 9)], c(METAL, 3))
    d.rectangle((21, 9, 22, 23), fill=c(METAL, 2))
    outline(im)
    # lens + beam
    line(d, [(23, 10), (23, 22)], c(YELLOW, 3))
    px = im.load()
    for x in range(24, 32):
        spread = (x - 23) * 0.6
        for y in range(int(16 - 6 - spread), int(16 + 6 + spread) + 1):
            if 0 <= y < S and px[x, y][3] == 0:
                a = int(150 - (x - 24) * 15)
                px[x, y] = YELLOW[3] + (max(a, 20),)
    return im


@icon("scanner")
def _():
    im, d = canvas()
    d.rounded_rectangle((6, 3, 25, 29), radius=3, fill=c(DARK, 1))
    line(d, [(8, 3), (23, 3)], c(DARK, 3)); line(d, [(6, 5), (6, 27)], c(DARK, 2))
    d.rectangle((9, 6, 22, 19), fill=(10, 30, 16, 255))
    # radar rings
    d.ellipse((10, 7, 21, 18), outline=c(GREENN, 0)); d.ellipse((13, 10, 18, 15), outline=c(GREENN, 0))
    line(d, [(15, 12), (20, 8)], c(GREENN, 2))
    P(d, (18, 15), c(GREENN, 3)); P(d, (12, 9), c(GREENN, 2))
    # buttons
    d.rectangle((10, 22, 13, 24), fill=c(RED, 1)); d.rectangle((18, 22, 21, 24), fill=c(GREENN, 0))
    line(d, [(10, 26), (21, 26)], c(DARK, 0))
    # antenna
    d.rectangle((21, 0, 22, 3), fill=c(METAL, 2))
    return outline(im)


# ------------------------------------------------------------------------------------------------ crew perks
@icon("hazard")   # Hazard Pay: money bag with a hazard stripe
def _():
    im, d = canvas()
    d.ellipse((5, 11, 26, 30), fill=c(CARD, 1))
    d.polygon([(11, 5), (20, 5), (18, 12), (13, 12)], fill=c(CARD, 1))
    d.ellipse((7, 14, 14, 22), fill=c(CARD, 2)); P(d, (9, 15), c(CARD, 3))
    d.ellipse((18, 20, 25, 29), fill=c(CARD, 0))
    line(d, [(12, 12), (19, 12)], c(WOOD, 0), 2)   # tie
    # hazard stripe
    d.rectangle((6, 22, 25, 25), fill=c(YELLOW, 1))
    for x in range(6, 26, 4):
        line(d, [(x, 25), (x + 3, 22)], c(DARK, 1))
    # $ sign, 2px strokes so it reads at x2
    dol = ["..XX..",
           ".XXXXX",
           "XX....",
           ".XXXX.",
           "....XX",
           "XXXXX.",
           "..XX.."]
    for j, row in enumerate(dol):
        for i, ch in enumerate(row):
            if ch == "X":
                P(d, (13 + i, 13 + j), c(GREENN, 0))
    outline(im)
    return im


@icon("snacks")   # Crew Snack Box: pizza box with a slice on top
def _():
    im, d = canvas()
    d.polygon([(3, 18), (16, 13), (29, 18), (16, 23)], fill=c(CARD, 2))
    d.polygon([(3, 18), (16, 23), (16, 29), (3, 24)], fill=c(CARD, 1))
    d.polygon([(16, 23), (29, 18), (29, 24), (16, 29)], fill=c(CARD, 0))
    line(d, [(5, 18), (16, 14)], c(CARD, 3))
    # red logo stripe on the side
    line(d, [(5, 22), (13, 25)], c(RED, 1))
    # pizza slice on the lid
    d.polygon([(10, 6), (24, 9), (15, 19)], fill=c(YELLOW, 2))
    d.polygon([(10, 6), (24, 9), (23, 11), (11, 8)], fill=c(CARD, 1))  # crust
    line(d, [(10, 6), (24, 9)], c(CARD, 2))
    for p in [(15, 11), (19, 12), (16, 15)]:
        d.rectangle((p[0], p[1], p[0] + 1, p[1] + 1), fill=c(RED, 1))
        P(d, p, c(RED, 2))
    return outline(im)


# ------------------------------------------------------------------------------------------------ training stats
def shoe(d, pal, x=0, y=0):
    d.polygon([(4 + x, 14 + y), (10 + x, 14 + y), (12 + x, 18 + y), (22 + x, 20 + y), (27 + x, 23 + y), (27 + x, 26 + y), (4 + x, 26 + y)], fill=c(pal, 1))
    d.polygon([(5 + x, 15 + y), (9 + x, 15 + y), (11 + x, 19 + y), (5 + x, 19 + y)], fill=c(pal, 2))
    d.rectangle((4 + x, 25 + y, 27 + x, 27 + y), fill=c(CREAM, 2))
    line(d, [(4 + x, 27 + y), (27 + x, 27 + y)], c(CREAM, 0))
    for i in range(3):
        line(d, [(13 + 3 * i + x, 19 + y), (14 + 3 * i + x, 21 + y)], c(CREAM, 3))


@icon("stat_walk")
def _():
    im, d = canvas()
    # sturdy work boot
    d.rectangle((6, 6, 15, 18), fill=c(WOOD, 1)); d.rectangle((6, 6, 8, 18), fill=c(WOOD, 2)); line(d, [(7, 7), (7, 16)], c(WOOD, 3))
    d.rectangle((5, 4, 16, 6), fill=c(WOOD, 0))
    shoe(d, WOOD)
    for y in (9, 12, 15):
        line(d, [(10, y), (14, y)], c(CREAM, 2))
    return outline(im)


@icon("stat_run")
def _():
    im, d = canvas()
    shoe(d, BLUE, x=2, y=-2)
    d.rectangle((8, 8, 14, 13), fill=c(BLUE, 1)); P(d, (9, 9), c(BLUE, 3))
    outline(im)
    for y, w in ((9, 5), (14, 6), (19, 4)):
        line(d, [(0, y), (w, y)], c(CREAM, 3))
    return im


@icon("stat_stamina")   # total stamina: a tall gauge, full
def _():
    im, d = canvas()
    d.rounded_rectangle((9, 3, 22, 29), radius=3, fill=c(DARK, 1))
    line(d, [(10, 4), (10, 27)], c(DARK, 3))
    segs = [(25, GREENN), (21, GREENN), (17, GREENN), (13, YELLOW), (9, YELLOW)]
    for y, pal in segs:
        d.rectangle((12, y - 2, 19, y), fill=c(pal, 1)); line(d, [(12, y - 2), (19, y - 2)], c(pal, 3))
    d.rectangle((13, 1, 18, 3), fill=c(METAL, 2))
    return outline(im)


@icon("stat_recovery")   # stamina recovery: lightning bolt inside a refresh arrow
def _():
    im, d = canvas()
    d.arc((3, 3, 28, 28), 200, 520, fill=c(GREENN, 1), width=3)
    d.polygon([(24, 2), (29, 9), (21, 10)], fill=c(GREENN, 1))
    d.polygon([(17, 5), (9, 17), (15, 17), (12, 27), (22, 13), (16, 13), (19, 5)], fill=c(YELLOW, 2))
    line(d, [(17, 6), (11, 15)], c(YELLOW, 3))
    line(d, [(13, 25), (20, 14)], c(YELLOW, 0))
    return outline(im)


@icon("stat_flashlight")   # a bright bulb
def _():
    im, d = canvas()
    d.ellipse((7, 3, 24, 20), fill=c(YELLOW, 2))
    d.ellipse((9, 5, 15, 11), fill=c(YELLOW, 3))
    d.ellipse((16, 12, 23, 19), fill=c(YELLOW, 1))
    d.rectangle((11, 18, 20, 21), fill=c(YELLOW, 1))
    # filament
    line(d, [(13, 15), (15, 11), (16, 15), (18, 11)], c(RED, 2))
    # screw base
    d.rectangle((11, 22, 20, 27), fill=c(METAL, 1))
    for y in (23, 25):
        line(d, [(11, y), (20, y)], c(METAL, 3))
    d.rectangle((14, 28, 17, 29), fill=c(DARK, 1))
    outline(im)
    glow(im, YELLOW[3], radius=2, strength=80)
    return im


@icon("title")   # name-tag badge with a star
def _():
    im, d = canvas()
    d.rounded_rectangle((3, 9, 28, 25), radius=3, fill=c(GOLD, 1))
    d.rectangle((4, 10, 27, 12), fill=c(GOLD, 2)); line(d, [(5, 10), (26, 10)], c(GOLD, 3))
    d.rectangle((4, 22, 27, 24), fill=c(GOLD, 0))
    d.rectangle((14, 5, 17, 9), fill=c(METAL, 2))
    d.polygon([(9, 13), (10, 16), (13, 16), (11, 18), (12, 21), (9, 19), (6, 21), (7, 18), (5, 16), (8, 16)], fill=c(RED, 1))
    for y in (15, 18):
        line(d, [(15, y), (25, y)], c(WOOD, 0))
    return outline(im)


@icon("unknown")
def _():
    im, d = canvas()
    d.rounded_rectangle((6, 6, 25, 25), radius=4, fill=c(DARK, 2))
    for p in [(13, 10), (14, 9), (17, 9), (18, 10), (18, 12), (17, 13), (16, 14), (16, 16), (16, 20)]:
        P(d, p, c(CREAM, 2))
    line(d, [(14, 9), (17, 9)], c(CREAM, 2))
    return outline(im)


# ------------------------------------------------------------------------------------------------ the eye (blink meter)
# sclera 30x16 almond; iris 10x10 in three colours; eyelid overlay frames 0 (open) .. 6 (shut), 30x16, opaque outside the
# almond so a moving iris never shows past the eye's edge.
EW, EH = 30, 16
SKIN = (28, 22, 20)        # matches the HUD panel tone
LID = [(54, 40, 36), (82, 62, 54), (112, 88, 76)]


def almond(y_half_open):
    """set of pixels inside the eye opening; y_half_open = half height of the opening at the centre."""
    inside = set()
    for x in range(EW):
        t = (x - (EW - 1) / 2) / ((EW - 1) / 2)
        hh = y_half_open * (1 - t * t) ** 0.8
        for y in range(EH):
            if abs(y - (EH - 1) / 2) <= hh:
                inside.add((x, y))
    return inside


def sclera():
    im = Image.new("RGBA", (EW, EH), (0, 0, 0, 0))
    px = im.load()
    full = almond(7.6)
    for (x, y) in full:
        shade = 236 - int(abs(y - 7.5) * 5) - (16 if x < 4 or x > EW - 5 else 0)
        px[x, y] = (shade, shade - 8, shade - 22, 255)
    # a few veins at the corners
    for p in [(3, 8), (4, 7), (5, 7), (26, 8), (25, 9), (24, 9)]:
        if p in full:
            px[p] = (200, 120, 110, 255)
    return im


def iris(pal):
    im = Image.new("RGBA", (10, 10), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((0, 0, 9, 9), fill=c(pal, 0))
    d.ellipse((1, 1, 8, 8), fill=c(pal, 1))
    d.ellipse((2, 4, 8, 8), fill=c(pal, 2))
    d.ellipse((3, 3, 6, 6), fill=(12, 8, 8, 255))   # pupil
    d.point((3, 2), fill=(255, 255, 255, 255)); d.point((2, 3), fill=(255, 255, 255, 230))
    return im


def lids(frame):
    """opaque everywhere except the current opening. frame 0 = wide open, 6 = shut."""
    im = Image.new("RGBA", (EW, EH), SKIN + (255,))
    px = im.load()
    opening = almond(7.6 * (1 - frame / 6) ** 1.1) if frame < 6 else set()
    full = almond(7.6)
    for (x, y) in opening:
        px[x, y] = (0, 0, 0, 0)
    # lid skin over the closed part of the eye, with a lash line on the edge
    for (x, y) in full - opening:
        px[x, y] = LID[1] + (255,) if y < EH / 2 else LID[0] + (255,)
    for x in range(EW):
        col = [y for y in range(EH) if (x, y) in opening]
        if col:
            px[x, min(col) - 1 if min(col) > 0 else 0] = INK
            if max(col) + 1 < EH:
                px[x, max(col) + 1] = LID[2] + (255,)
        elif frame == 6 and (x, 7) in full:
            px[x, 7] = INK
            px[x, 8] = INK
    return im


# ------------------------------------------------------------------------------------------------ pack
def main():
    names = list(ICONS.keys())
    cols = 8
    rows = (len(names) + cols - 1) // cols
    sheet_w = cols * (S + 2)
    eye_y = rows * (S + 2)
    sheet_h = eye_y + (EH + 2) * 2 + 12
    sheet = Image.new("RGBA", (sheet_w, sheet_h), (0, 0, 0, 0))
    rects = {}
    for i, n in enumerate(names):
        x, y = (i % cols) * (S + 2), (i // cols) * (S + 2)
        sheet.paste(ICONS[n](), (x, y))
        rects[n] = [x, y, S, S]
    # eye: sclera, 7 lid frames on one row; irises below
    x = 0
    sheet.paste(sclera(), (x, eye_y)); rects["eye_sclera"] = [x, eye_y, EW, EH]
    for f in range(7):
        x = (f + 1) * (EW + 2)
        if x + EW > sheet_w:
            break
    lid_y = eye_y + EH + 2
    for f in range(7):
        lx = f * (EW + 2)
        sheet.paste(lids(f), (lx, lid_y)); rects["eye_lid%d" % f] = [lx, lid_y, EW, EH]
    iy = lid_y + EH + 2
    for k, (nm, pal) in enumerate((("cream", CREAM), ("amber", YELLOW), ("red", RED))):
        ix = (EW + 2) + k * 12
        sheet.paste(iris(pal), (ix, eye_y)); rects["eye_iris_" + nm] = [ix, eye_y, 10, 10]
    sheet = sheet.crop((0, 0, sheet_w, max(iy, eye_y + EH + 2)))
    sheet.save(os.path.join(OUT, "icons.png"))
    with open(os.path.join(OUT, "icons.json"), "w") as f:
        json.dump(rects, f, indent=1)
    # preview at x4 on a dark panel
    pv = Image.new("RGBA", (sheet.width * 4 + 16, sheet.height * 4 + 16), (16, 18, 22, 255))
    big = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
    pv.alpha_composite(big, (8, 8))
    pv.save(os.path.join(OUT, "preview.png"))
    print("sheet", sheet.size, len(rects), "sprites")


if __name__ == "__main__":
    main()

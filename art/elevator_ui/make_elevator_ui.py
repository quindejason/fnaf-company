#!/usr/bin/env python3
"""
ELEVATOR.EXE pixel art for the FNAF Company lobby (quindejason, 5 Dec 2026: "super super high quality ... look like a
1 million dollar game").

Everything is painted here, procedurally, at its true pixel size; Roblox shows it scaled x3 with ResampleMode.Pixelated,
so every art pixel is a crisp 3x3 block and every image shares one pixel scale.

  portraits.png   5 animatronic heads (freddy, bonnie, foxy, mangle, unknown), 24x24 each, 2 frames (open / blink):
                  shaded like little 3D heads (light from the top left), quantised to hand-picked hue-shifted ramps,
                  selective dark outline, a cold CRT rim light on the right.
  banners.png     the night card scenes, 160x40 each, 2 frames each (sign on / one letter dead, stars twinkle):
                  night 1 brick pizzeria 1993, night 2 the New Location 1987, and a CLASSIFIED static screen.
  box_*.png       14x14 9-slice buttons and panels (glow ring, black outline, notched corners, chunky bevel).
  frame.png       the riveted gold window frame (15x15 9-slice), titlebar.png the gold title bar (16x10).
  icons.png       8x8 icons (star, check, lock, play, close, minus, plus, elevator) in a few colourways.
  scan.png        2x2 scanline tile for the CRT screen.
  preview.png     everything laid out at x4, to look at.

Run:  python make_elevator_ui.py      (needs Pillow and numpy; writes to ./out)
"""
import math
import os

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
os.makedirs(OUT, exist_ok=True)

BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
INK = (12, 9, 14)


def hexramp(*cs):
    return [tuple(c) for c in cs]


def mix(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def pick(ramp, t, x, y, soft=0.35):
    """t in [0,1] -> a ramp colour; ordered dither only in a narrow band around each step (no noisy faces)."""
    t = min(max(t, 0.0), 1.0)
    f = t * (len(ramp) - 1)
    i = int(math.floor(f))
    if i >= len(ramp) - 1:
        return ramp[-1]
    fr = f - i
    lo, hi = 0.5 - soft / 2, 0.5 + soft / 2
    if fr <= lo:
        return ramp[i]
    if fr >= hi:
        return ramp[i + 1]
    return ramp[i + 1] if (fr - lo) / (hi - lo) > BAYER[y % 4, x % 4] else ramp[i]


# ----------------------------------------------------------------------------------------------- ramps (dark -> light)
R = {
    "brown": hexramp((44, 22, 30), (82, 44, 38), (124, 76, 50), (166, 112, 66), (206, 156, 96)),
    "brown_d": hexramp((30, 14, 22), (56, 30, 30), (86, 52, 40), (116, 76, 52)),
    "tan": hexramp((112, 74, 60), (164, 118, 84), (208, 166, 120), (236, 204, 158), (250, 232, 196)),
    "hat": hexramp((10, 8, 14), (22, 18, 28), (40, 34, 50), (66, 60, 82), (104, 98, 126)),
    "purple": hexramp((30, 22, 66), (52, 44, 114), (82, 76, 172), (118, 116, 212), (164, 168, 240)),
    "lilac": hexramp((104, 90, 156), (150, 138, 202), (194, 186, 234), (228, 224, 250)),
    "red": hexramp((56, 16, 26), (104, 28, 30), (154, 46, 34), (200, 78, 50), (232, 126, 82)),
    "ftan": hexramp((122, 78, 60), (178, 124, 88), (218, 172, 126), (242, 212, 168)),
    "white": hexramp((112, 102, 126), (162, 156, 176), (208, 204, 218), (236, 234, 244), (255, 255, 255)),
    "pink": hexramp((140, 52, 92), (204, 94, 136), (246, 146, 178), (255, 196, 214)),
    "lip": hexramp((90, 10, 30), (170, 22, 46), (226, 46, 64), (255, 110, 120)),
    "shadow": hexramp((8, 8, 12), (18, 17, 24), (30, 28, 38), (46, 44, 56)),
    "bow_r": hexramp((60, 10, 20), (130, 20, 34), (196, 40, 50), (240, 92, 90)),
    "bow_k": hexramp((8, 8, 12), (20, 18, 26), (38, 34, 46), (64, 58, 76)),
    "bow_p": hexramp((110, 40, 80), (190, 80, 130), (240, 130, 170), (255, 190, 210)),
    "sclera": hexramp((150, 150, 170), (210, 210, 224), (250, 250, 255)),
    "endo": hexramp((40, 40, 48), (80, 80, 92), (130, 130, 144)),
}
LIGHT = np.array([-0.55, -0.7, 0.45])
LIGHT = LIGHT / np.linalg.norm(LIGHT)
RIM = (96, 210, 176)                              # cold CRT bounce light on the right edge


# ----------------------------------------------------------------------------------------------- portrait painter
class Face:
    """Paints shaded primitives in a 32-unit design space, sampled at `size` pixels."""

    def __init__(self, size=24):
        self.n = size
        self.k = 32.0 / size
        self.col = [[None] * size for _ in range(size)]   # RGBA tuples
        self.part = [[-1] * size for _ in range(size)]    # which primitive owns the pixel
        self.dark = {}                                    # part id -> outline colour
        self.inline = set()                               # parts that get a selective inner line
        self.ramps = {}
        self.pid = 0
        self.nx = [[0.0] * size for _ in range(size)]

    def _pix(self):
        for y in range(self.n):
            for x in range(self.n):
                yield x, y, (x + 0.5) * self.k, (y + 0.5) * self.k

    def _new(self, ramp, inline):
        self.pid += 1
        self.ramps[self.pid] = ramp
        self.dark[self.pid] = mix(ramp[0], INK, 0.55)
        if inline:
            self.inline.add(self.pid)
        return self.pid

    def ell(self, cx, cy, rx, ry, ramp, inline=False, flat=False, lift=0.0):
        p = self._new(ramp, inline)
        for x, y, u, v in self._pix():
            dx, dy = (u - cx) / rx, (v - cy) / ry
            d2 = dx * dx + dy * dy
            if d2 <= 1.0:
                if flat:
                    t = 0.55 + lift
                    nxv = 0.0
                else:
                    nz = math.sqrt(max(0.0, 1.0 - d2))
                    nrm = np.array([dx, dy, nz * 1.1])
                    nrm = nrm / np.linalg.norm(nrm)
                    t = 0.12 + 0.88 * max(0.0, float(nrm @ LIGHT)) + lift
                    nxv = dx
                self.col[y][x] = pick(ramp, t, x, y)
                self.part[y][x] = p
                self.nx[y][x] = nxv
        return p

    def rect(self, x0, y0, x1, y1, ramp, inline=False, cyl=True, lift=0.0):
        p = self._new(ramp, inline)
        for x, y, u, v in self._pix():
            if x0 <= u <= x1 and y0 <= v <= y1:
                if cyl:
                    s = (u - x0) / max(0.01, x1 - x0) * 2 - 1           # -1 left .. 1 right
                    t = 0.2 + 0.8 * max(0.0, 1 - (s + 0.35) ** 2) + lift
                else:
                    t = 0.5 + lift
                self.col[y][x] = pick(ramp, t, x, y)
                self.part[y][x] = p
                self.nx[y][x] = (u - (x0 + x1) / 2) / max(0.01, (x1 - x0) / 2)
        return p

    def tri(self, pts, ramp, inline=False, lift=0.0, shade_dir=(-0.6, -0.8)):
        p = self._new(ramp, inline)
        (ax, ay), (bx, by), (cx, cy) = pts

        def side(px, py, x1, y1, x2, y2):
            return (px - x2) * (y1 - y2) - (x1 - x2) * (py - y2)

        mx, my = (ax + bx + cx) / 3, (ay + by + cy) / 3
        for x, y, u, v in self._pix():
            d1, d2, d3 = side(u, v, ax, ay, bx, by), side(u, v, bx, by, cx, cy), side(u, v, cx, cy, ax, ay)
            neg = d1 < 0 or d2 < 0 or d3 < 0
            pos = d1 > 0 or d2 > 0 or d3 > 0
            if not (neg and pos):
                t = 0.5 + 0.08 * ((u - mx) * shade_dir[0] + (v - my) * shade_dir[1]) + lift
                self.col[y][x] = pick(ramp, t, x, y)
                self.part[y][x] = p
                self.nx[y][x] = (u - mx) / 6
        return p

    def dots(self, pts, c):
        """Single design-space points painted as exact pixels (eyes glints, teeth, wires)."""
        for (u, v) in pts:
            x, y = int(u / self.k), int(v / self.k)
            if 0 <= x < self.n and 0 <= y < self.n:
                self.col[y][x] = c
                self.part[y][x] = self.part[y][x] if self.part[y][x] >= 0 else 0

    def line(self, u0, v0, u1, v1, c):
        steps = int(max(abs(u1 - u0), abs(v1 - v0)) / self.k * 2) + 1
        for i in range(steps + 1):
            t = i / steps
            self.dots([(u0 + (u1 - u0) * t, v0 + (v1 - v0) * t)], c)

    def finish(self):
        n = self.n
        img = [[None] * n for _ in range(n)]
        for y in range(n):
            for x in range(n):
                c = self.col[y][x]
                img[y][x] = None if c is None else c
        # selective inner line: bottom/right edges of 'inline' parts darken where they meet another part
        for y in range(n):
            for x in range(n):
                p = self.part[y][x]
                if p in self.inline:
                    for dx, dy in ((1, 0), (0, 1)):
                        xx, yy = x + dx, y + dy
                        if 0 <= xx < n and 0 <= yy < n and self.part[yy][xx] not in (p, -1):
                            img[yy][xx] = mix(self.ramps[p][0], INK, 0.3)
        # cold rim light on the right of the silhouette
        for y in range(n):
            for x in range(n):
                if img[y][x] is not None and (x + 1 >= n or self.col[y][x + 1] is None) and self.nx[y][x] > 0.25:
                    img[y][x] = mix(img[y][x], RIM, 0.45)
        # outer outline: transparent pixels touching the head get the neighbour's darkest colour
        out = [[None] * n for _ in range(n)]
        for y in range(n):
            for x in range(n):
                if img[y][x] is not None:
                    out[y][x] = img[y][x] + (255,)
                    continue
                best = None
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < n and 0 <= yy < n and self.part[yy][xx] > 0:
                        best = self.dark.get(self.part[yy][xx], INK)
                        break
                if best:
                    out[y][x] = best + (255,)
        im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
        for y in range(n):
            for x in range(n):
                if out[y][x]:
                    im.putpixel((x, y), out[y][x])
        return im


def eyes(f, at, iris, blink, base_ramp, glint=(255, 255, 255)):
    for (cx, cy) in at:
        if blink:
            f.ell(cx, cy, 2.6, 2.1, base_ramp, flat=True, lift=0.1)
            f.line(cx - 2.3, cy + 0.6, cx + 2.3, cy + 0.6, mix(base_ramp[0], INK, 0.4))
        else:
            f.ell(cx, cy, 2.6, 2.2, R["sclera"], flat=True, lift=0.2)
            f.ell(cx + 0.5, cy + 0.4, 1.4, 1.7, iris, flat=True)
            f.dots([(cx + 0.1, cy - 0.5)], glint)


def bowtie(f, ramp, y=30.2):
    f.tri([(9.5, y - 2.2), (15.2, y), (9.5, y + 2.4)], ramp)
    f.tri([(22.5, y - 2.2), (16.8, y), (22.5, y + 2.4)], ramp)
    f.ell(16, y, 1.6, 1.6, ramp)


def freddy(blink):
    f = Face()
    f.ell(7.5, 9.5, 4.3, 4.3, R["brown"])
    f.ell(7.6, 10, 2.2, 2.2, R["brown_d"], flat=True)
    f.ell(24.5, 9.5, 4.3, 4.3, R["brown"])
    f.ell(24.4, 10, 2.2, 2.2, R["brown_d"], flat=True)
    f.ell(16, 18.5, 11.2, 10.2, R["brown"], inline=True)
    f.rect(11.2, -1, 20.8, 7, R["hat"])
    f.rect(8.8, 6.2, 23.2, 8.4, R["hat"], lift=-0.1)
    f.line(10.5, 12.6, 14, 12.0, R["hat"][0])
    f.line(18, 12.0, 21.5, 12.6, R["hat"][0])
    eyes(f, [(12.2, 15.6), (19.8, 15.6)], hexramp((20, 60, 140), (60, 150, 240), (150, 220, 255)), blink, R["brown"])
    f.ell(16, 23.4, 6.8, 4.8, R["tan"], inline=True)
    f.ell(16, 20.6, 2.5, 1.5, R["hat"], lift=0.1)
    f.dots([(15, 20)], (180, 180, 200))
    f.rect(11.6, 24.6, 20.4, 26.2, R["shadow"], cyl=False)
    f.dots([(12.9, 25.0), (14.9, 25.0), (16.9, 25.0), (18.9, 25.0)], (236, 230, 214))
    bowtie(f, R["bow_k"])
    return f.finish()


def bonnie(blink):
    f = Face()
    f.ell(10.5, 5, 3.2, 8.6, R["purple"])
    f.ell(10.6, 5.6, 1.4, 6.2, R["pink"], flat=True, lift=-0.1)
    f.ell(21.8, 4.2, 3.2, 8.6, R["purple"])
    f.ell(21.7, 4.8, 1.4, 6.2, R["pink"], flat=True, lift=-0.1)
    f.ell(16, 20, 11.2, 9.8, R["purple"], inline=True)
    eyes(f, [(12, 17), (20, 17)], hexramp((90, 0, 40), (210, 30, 90), (255, 120, 160)), blink, R["purple"])
    f.ell(8.6, 22, 2.2, 1.5, R["pink"], flat=True, lift=0.1)
    f.ell(23.4, 22, 2.2, 1.5, R["pink"], flat=True, lift=0.1)
    f.ell(16, 24.6, 6.6, 4.2, R["lilac"], inline=True)
    f.ell(16, 21.4, 2.1, 1.3, R["bow_r"], lift=0.1)
    f.rect(12.4, 25.6, 19.6, 26.6, R["shadow"], cyl=False)
    f.dots([(15.2, 26.4), (16.6, 26.4), (15.2, 27.4), (16.6, 27.4)], (240, 236, 228))
    bowtie(f, R["bow_r"])
    return f.finish()


def foxy(blink):
    f = Face()
    f.tri([(4, 0.5), (13, 8), (4.5, 13)], R["red"])
    f.tri([(6, 4), (10.5, 8.4), (6.2, 10.6)], R["ftan"], lift=-0.1)
    f.tri([(28, 0.5), (19, 8), (27.5, 13)], R["red"])
    f.tri([(26, 4), (21.5, 8.4), (25.8, 10.6)], R["ftan"], lift=-0.1)
    f.ell(16, 18, 11.4, 10.4, R["red"], inline=True)
    f.line(7, 11.5, 25, 9.5, R["hat"][0])
    f.ell(11.2, 15.4, 3.6, 3.2, R["hat"], lift=0.15)
    if blink:
        f.ell(20.6, 15.6, 2.4, 2.0, R["red"], flat=True, lift=0.1)
        f.line(18.4, 16.2, 22.8, 16.2, R["red"][0])
    else:
        f.ell(20.6, 15.6, 2.5, 2.2, hexramp((150, 110, 10), (255, 206, 40), (255, 240, 150)), flat=True)
        f.line(20.8, 14.2, 20.8, 17.0, INK)
        f.dots([(19.8, 14.6)], (255, 255, 255))
    f.ell(16, 24, 7.6, 5.4, R["ftan"], inline=True)
    f.ell(16, 20.4, 2.4, 1.5, R["hat"], lift=0.1)
    f.rect(10.4, 25, 21.6, 27.6, R["shadow"], cyl=False)
    f.dots([(11.4, 25.2), (13.4, 25.2), (15.4, 25.2), (17.4, 25.2), (19.4, 25.2), (12.4, 27.4), (14.4, 27.4), (16.4, 27.4), (18.4, 27.4), (20.4, 27.2)], (240, 232, 214))
    f.dots([(25.6, 21.2), (26.6, 21.2), (25.6, 22.2)], R["endo"][1])
    return f.finish()


def mangle(blink):
    f = Face()
    f.ell(9, 7.5, 3.2, 4.8, R["white"])
    f.ell(9, 8, 1.6, 3, R["pink"], flat=True)
    f.ell(24, 9, 3.0, 2.8, R["white"])
    f.line(25.5, 7, 28, 3.5, (60, 60, 70))
    f.line(26.4, 7.4, 29.4, 5.4, (180, 40, 50))
    f.ell(16, 18, 10.8, 9.8, R["white"], inline=True)
    if blink:
        f.ell(11.6, 15.4, 2.6, 2.0, R["white"], flat=True, lift=0.1)
        f.line(9.4, 16, 13.8, 16, R["white"][0])
    else:
        f.ell(11.6, 15.4, 2.6, 2.2, R["sclera"], flat=True, lift=0.2)
        f.ell(12, 15.8, 1.4, 1.7, hexramp((140, 100, 10), (250, 200, 40), (255, 236, 150)), flat=True)
        f.line(9, 12.6, 14, 12.2, INK)
        f.dots([(11.4, 15.0)], (255, 255, 255))
    f.ell(20.6, 15.4, 2.4, 2.2, R["shadow"], flat=True, lift=-0.2)
    f.dots([(21, 15.6)], (255, 50, 60))
    f.ell(8.6, 21.2, 2.2, 1.5, R["pink"], flat=True, lift=0.1)
    f.ell(23.4, 21.2, 2.2, 1.5, R["pink"], flat=True, lift=0.1)
    f.ell(16, 23.6, 6.4, 4.6, R["white"], inline=True, lift=0.1)
    f.ell(16, 20.8, 2.0, 1.3, R["pink"], lift=0.1)
    f.ell(16, 26.2, 4.2, 1.5, R["lip"], flat=True)
    f.line(12.6, 26.2, 19.4, 26.2, mix(R["lip"][0], INK, 0.5))
    bowtie(f, R["bow_p"])
    return f.finish()


def unknown(blink):
    f = Face()
    f.ell(8, 9, 4, 4, R["shadow"])
    f.ell(24, 9, 4, 4, R["shadow"])
    f.ell(16, 18.5, 11.2, 10.2, R["shadow"], inline=True)
    glow = (250, 250, 240) if not blink else (120, 120, 110)
    f.dots([(12, 16), (12.8, 16), (20, 16), (20.8, 16)], glow)
    if not blink:
        f.dots([(12, 15), (20.8, 15)], (180, 180, 170))
    f.rect(12, 24, 20, 25, R["shadow"], cyl=False, lift=-0.3)
    return f.finish()


# ----------------------------------------------------------------------------------------------- tiny 3x5 sign font
GLYPHS = {
    "A": ["010", "101", "111", "101", "101"], "C": ["011", "100", "100", "100", "011"], "D": ["110", "101", "101", "101", "110"],
    "E": ["111", "100", "110", "100", "111"], "F": ["111", "100", "110", "100", "100"], "I": ["111", "010", "010", "010", "111"],
    "L": ["100", "100", "100", "100", "111"], "P": ["110", "101", "110", "100", "100"], "R": ["110", "101", "110", "101", "101"],
    "S": ["011", "100", "010", "001", "110"], "Y": ["101", "101", "010", "010", "010"], "Z": ["111", "001", "010", "100", "111"],
    "'": ["1", "1", "0", "0", "0"], " ": ["0", "0", "0", "0", "0"],
}


def text_px(s):
    pts, x = [], 0
    for ch in s:
        g = GLYPHS[ch]
        for gy, row in enumerate(g):
            for gx, b in enumerate(row):
                if b == "1":
                    pts.append((x + gx, gy))
        x += len(g[0]) + 1
    return pts, x - 1


# ----------------------------------------------------------------------------------------------- scene painter
class Scene:
    def __init__(self, w=160, h=40):
        self.w, self.h = w, h
        self.a = np.zeros((h, w, 3), dtype=float)

    def put(self, x, y, c, alpha=1.0):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.a[y, x] = self.a[y, x] * (1 - alpha) + np.array(c) * alpha

    def fill(self, x0, y0, x1, y1, c, alpha=1.0):
        for y in range(max(0, y0), min(self.h, y1 + 1)):
            for x in range(max(0, x0), min(self.w, x1 + 1)):
                self.put(x, y, c, alpha)

    def sky(self, stops):
        for y in range(self.h):
            t = y / (self.h - 1)
            for x in range(self.w):
                # find the band, dither between its two colours
                for i in range(len(stops) - 1):
                    t0, c0 = stops[i]
                    t1, c1 = stops[i + 1]
                    if t0 <= t <= t1:
                        f = (t - t0) / max(1e-6, t1 - t0)
                        self.put(x, y, c1 if f > BAYER[y % 4, x % 4] else c0)
                        break

    def glow(self, cx, cy, r, c, strength):
        for y in range(int(cy - r), int(cy + r) + 1):
            for x in range(int(cx - r), int(cx + r) + 1):
                d = math.hypot(x - cx, (y - cy) * 1.3) / r
                if d < 1:
                    a = (1 - d) ** 2 * strength
                    if a > BAYER[y % 4, x % 4] * 0.5:            # dithered falloff: reads as light, stays pixel art
                        self.put(x, y, c, min(1.0, a + 0.15))

    def image(self):
        return Image.fromarray(np.clip(self.a, 0, 255).astype(np.uint8), "RGB").convert("RGBA")


def stars(s, seed, n, ymax, twinkle):
    rng = np.random.default_rng(seed)
    for i in range(n):
        x, y = int(rng.integers(0, s.w)), int(rng.integers(0, ymax))
        b = rng.random()
        if twinkle and i % 5 == 0:
            b = 1 - b
        c = (255, 250, 230) if b > 0.85 else (150, 150, 190) if b > 0.5 else (80, 80, 120)
        s.put(x, y, c)
        if b > 0.93:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                s.put(x + dx, y + dy, (120, 120, 160), 0.6)


def moon(s, cx, cy, r):
    for y in range(cy - r - 1, cy + r + 2):
        for x in range(cx - r - 1, cx + r + 2):
            d = math.hypot(x - cx, y - cy)
            d2 = math.hypot(x - cx - 2.4, y - cy + 1.2)
            if d <= r and d2 > r - 0.6:
                c = (236, 232, 206) if d < r - 1.2 else (190, 186, 170)
                s.put(x, y, c)
    s.glow(cx, cy, r + 6, (120, 120, 170), 0.35)


def neon(s, txt, x, y, col, dead=None):
    pts, w = text_px(txt)
    # find glyph spans so one letter can be dead
    spans, cx = [], 0
    for ch in txt:
        gw = len(GLYPHS[ch][0])
        spans.append((cx, cx + gw - 1))
        cx += gw + 1
    for (px, py) in pts:
        on = True
        if dead is not None:
            a, b = spans[dead]
            on = not (a <= px <= b)
        if on:
            s.glow(x + px, y + py, 3.2, col, 0.18)
    for (px, py) in pts:
        on = True
        if dead is not None:
            a, b = spans[dead]
            on = not (a <= px <= b)
        s.put(x + px, y + py, mix(col, (255, 255, 255), 0.55) if on else mix(col, (20, 10, 10), 0.75))
    return w


def ground(s, y0, base, line):
    for y in range(y0, s.h):
        t = (y - y0) / max(1, s.h - y0)
        for x in range(s.w):
            c = mix(base, mix(base, (0, 0, 0), 0.5), t)
            if (x * 7 + y * 13) % 29 == 0:
                c = mix(c, (70, 70, 76), 0.6)                         # grit
            s.put(x, y, c)
    for i in range(6):                                                 # faded parking lines, in perspective
        x = 8 + i * 26
        for y in range(y0 + 1, s.h):
            s.put(x + (y - y0) // 2, y, line, 0.55)


def fog(s, y0, y1, c, strength):
    for y in range(y0, y1 + 1):
        t = 1 - abs((y - (y0 + y1) / 2) / ((y1 - y0) / 2 + 0.01))
        for x in range(s.w):
            a = t * strength * (0.7 + 0.3 * math.sin(x * 0.21 + y * 0.7))
            if a > BAYER[y % 4, x % 4] * 0.6:
                s.put(x, y, c, 0.35)


def lamp(s, x, ytop, ybase, warm, lit=True):
    s.fill(x, ytop, x, ybase, (22, 20, 26))
    s.fill(x, ytop, x + 4, ytop, (22, 20, 26))
    s.fill(x + 3, ytop + 1, x + 5, ytop + 1, (40, 36, 40))
    if lit:
        s.put(x + 4, ytop + 2, (255, 236, 170))
        s.glow(x + 4, ytop + 3, 7, warm, 0.5)
        for y in range(ytop + 3, ybase + 1):                       # dithered light cone
            spread = (y - ytop) * 0.45
            for xx in range(int(x + 4 - spread), int(x + 4 + spread) + 1):
                a = 0.28 * (1 - abs(xx - (x + 4)) / (spread + 1))
                if a > BAYER[y % 4, xx % 4] * 0.5:
                    s.put(xx, y, warm, 0.22)
        s.glow(x + 4, ybase + 1, 9, warm, 0.45)


def car(s, x, y, body, tail=True):
    s.fill(x + 4, y, x + 16, y + 2, body)
    s.fill(x, y + 3, x + 22, y + 6, body)
    s.fill(x + 6, y + 1, x + 9, y + 2, (40, 52, 70))
    s.fill(x + 11, y + 1, x + 14, y + 2, (40, 52, 70))
    s.fill(x + 3, y + 7, x + 6, y + 8, (8, 8, 10))
    s.fill(x + 16, y + 7, x + 19, y + 8, (8, 8, 10))
    s.put(x + 4, y + 7, (60, 60, 66))
    s.put(x + 17, y + 7, (60, 60, 66))
    s.fill(x + 1, y + 3, x + 21, y + 3, mix(body, (255, 255, 255), 0.15))
    if tail:
        s.put(x, y + 4, (255, 60, 50))
        s.glow(x, y + 4, 3, (255, 60, 50), 0.3)


def night1(frame):
    s = Scene()
    s.sky([(0, (6, 6, 18)), (0.35, (14, 12, 36)), (0.62, (34, 22, 54)), (0.8, (58, 34, 60)), (1, (58, 34, 60))])
    stars(s, 11, 60, 26, frame == 1)
    moon(s, 18, 8, 5)
    # far trees
    rng = np.random.default_rng(3)
    for x in range(s.w):
        top = 25 + int(2.4 * math.sin(x * 0.19) + 1.6 * math.sin(x * 0.53) + rng.integers(0, 2))
        s.fill(x, top, x, 31, (10, 12, 18))
    # building: brick, flat roof, parapet
    bx0, bx1, by0, by1 = 66, 138, 15, 32
    for y in range(by0, by1 + 1):
        for x in range(bx0, bx1 + 1):
            row = (y - by0) // 2
            mortar = (y - by0) % 2 == 1 or ((x + (row % 2) * 2) % 4 == 0)
            c = (70, 30, 28) if not mortar else (44, 22, 24)
            shade = (x - bx0) / (bx1 - bx0)
            c = mix(c, (24, 12, 20), shade * 0.45)
            s.put(x, y, c)
    s.fill(bx0 - 1, by0 - 2, bx1 + 1, by0 - 1, (30, 22, 26))
    s.fill(bx0 - 1, by0 - 2, bx1 + 1, by0 - 2, (58, 46, 46))
    # sign board on the roof
    w = text_px("FREDDY'S")[1]
    sx = (bx0 + bx1) // 2 - w // 2
    s.fill(sx - 3, 4, sx + w + 2, 11, (16, 10, 14))
    s.fill(sx - 3, 4, sx + w + 2, 4, (40, 30, 34))
    s.fill(sx, 12, sx, by0 - 3, (30, 24, 28))
    s.fill(sx + w - 1, 12, sx + w - 1, by0 - 3, (30, 24, 28))
    neon(s, "FREDDY'S", sx, 5, (255, 70, 60), dead=4 if frame == 1 else None)
    s.put(sx + w + 1, 10, (60, 30, 30))                             # rust drip
    s.put(sx + w + 1, 11, (60, 30, 30))
    # awning + doors
    dx = (bx0 + bx1) // 2
    for x in range(dx - 9, dx + 10):
        s.put(x, by0 + 5, (200, 40, 40) if (x // 2) % 2 == 0 else (230, 220, 210))
        s.put(x, by0 + 6, (150, 30, 30) if (x // 2) % 2 == 0 else (170, 160, 150))
    s.fill(dx - 6, by0 + 7, dx + 5, by1, (30, 26, 30))
    s.fill(dx - 5, by0 + 8, dx - 1, by1, (220, 180, 110))
    s.fill(dx + 0, by0 + 8, dx + 4, by1, (200, 160, 96))
    s.fill(dx - 4, by0 + 9, dx - 2, by0 + 11, (255, 226, 160))
    s.glow(dx, by1 + 1, 12, (255, 190, 110), 0.55)
    # windows: two lit, one dead, one flickering
    for i, wx in enumerate((bx0 + 5, bx0 + 17, bx1 - 26, bx1 - 14)):
        lit = (i != 2) and not (i == 3 and frame == 1)
        s.fill(wx - 1, by0 + 6, wx + 8, by0 + 13, (24, 18, 22))
        s.fill(wx, by0 + 7, wx + 7, by0 + 12, (255, 196, 110) if lit else (20, 24, 34))
        if lit:
            s.fill(wx, by0 + 7, wx + 7, by0 + 7, (255, 232, 170))
            s.put(wx + 2, by0 + 10, (120, 70, 40))                     # a chair back in the window
            s.put(wx + 2, by0 + 11, (120, 70, 40))
            s.glow(wx + 3, by0 + 10, 7, (255, 180, 90), 0.25)
        s.fill(wx + 3, by0 + 7, wx + 4, by0 + 12, (24, 18, 22))
    ground(s, 33, (24, 24, 30), (120, 116, 96))
    s.glow(dx, 34, 14, (255, 190, 110), 0.35)
    lamp(s, 44, 9, 33, (255, 196, 110), lit=True)
    car(s, 8, 27, (54, 60, 74))
    car(s, 142, 28, (70, 30, 28), tail=False)
    fog(s, 26, 36, (120, 118, 150), 0.55)
    return s.image()


def night2(frame):
    s = Scene()
    s.sky([(0, (4, 10, 22)), (0.4, (10, 26, 48)), (0.7, (22, 46, 70)), (1, (30, 56, 76))])
    stars(s, 21, 45, 22, frame == 1)
    # rain streaks
    rng = np.random.default_rng(7 + frame)
    for i in range(70):
        x, y = int(rng.integers(0, s.w)), int(rng.integers(0, 34))
        s.put(x, y, (120, 150, 190), 0.35)
        s.put(x - 1, y + 1, (120, 150, 190), 0.2)
    # big modern building, pastel panels
    bx0, bx1, by0, by1 = 52, 150, 12, 32
    for y in range(by0, by1 + 1):
        for x in range(bx0, bx1 + 1):
            panel = ((x - bx0) // 12) % 2 == 0
            c = (58, 70, 104) if panel else (50, 60, 92)
            c = mix(c, (16, 20, 34), (x - bx0) / (bx1 - bx0) * 0.5)
            if (y - by0) % 5 == 0:
                c = mix(c, (20, 24, 40), 0.5)
            s.put(x, y, c)
    s.fill(bx0, by0 - 1, bx1, by0 - 1, (90, 110, 150))
    # PIZZA neon sign, pink + cyan frame
    w = text_px("PIZZA")[1]
    sx = (bx0 + bx1) // 2 - w // 2
    s.fill(sx - 4, 3, sx + w + 3, 10, (12, 10, 22))
    for x in range(sx - 4, sx + w + 4):
        s.put(x, 3, (80, 230, 255))
        s.put(x, 10, (80, 230, 255))
    s.glow((sx + sx + w) / 2, 6, w * 0.8, (80, 230, 255), 0.12)
    neon(s, "PIZZA", sx, 4, (255, 110, 200), dead=3 if frame == 1 else None)
    # round window + big glass front
    cx = (bx0 + bx1) // 2
    s.fill(cx - 12, by0 + 9, cx + 11, by1, (40, 34, 50))
    s.fill(cx - 11, by0 + 10, cx + 10, by1, (240, 200, 150))
    for x in range(cx - 11, cx + 11, 5):
        s.fill(x, by0 + 10, x, by1, (40, 34, 50))
    s.glow(cx, by1 + 1, 16, (255, 200, 150), 0.5)
    for i, wx in enumerate((bx0 + 8, bx1 - 18)):
        for y in range(by0 + 4, by0 + 11):
            for x in range(wx, wx + 8):
                if math.hypot(x - wx - 3.5, y - by0 - 7) < 3.6:
                    s.put(x, y, (255, 214, 150) if not (i == 1 and frame == 1) else (40, 50, 70))
    # balloons
    for (bxp, col) in ((cx - 15, (230, 50, 60)), (cx - 18, (60, 120, 240)), (cx + 14, (240, 200, 40)), (cx + 17, (230, 50, 60))):
        s.fill(bxp - 1, by0 + 6, bxp + 1, by0 + 9, col)
        s.put(bxp, by0 + 5, col)
        s.put(bxp - 1, by0 + 6, mix(col, (255, 255, 255), 0.5))
        s.fill(bxp, by0 + 10, bxp, by0 + 14, (180, 180, 190))
    # wet ground with reflections
    for y in range(33, s.h):
        for x in range(s.w):
            s.put(x, y, mix((20, 26, 36), (8, 10, 16), (y - 33) / 7))
    for (px, col) in ((cx, (255, 200, 150)), (sx + w // 2, (255, 110, 200))):
        for y in range(34, s.h):
            for x in range(px - 8, px + 9):
                if (x + y) % 3 == 0 and abs(x - px) < 8 - (y - 34):
                    s.put(x, y, col, 0.35)
    lamp(s, 24, 10, 33, (170, 220, 255), lit=frame == 0)
    car(s, 2, 27, (110, 40, 60))
    fog(s, 28, 36, (110, 140, 170), 0.4)
    return s.image()


def classified(frame):
    s = Scene()
    rng = np.random.default_rng(100 + frame)
    for y in range(s.h):
        band = 0.25 if (y + frame * 7) % 11 < 2 else 0.0
        for x in range(s.w):
            v = rng.random() * 0.6 + band
            c = int(14 + v * 46)
            s.put(x, y, (c, c + 2, c + 4))
    # stamp: CLASSIFIED in red, framed
    pts, w = text_px("CLASSIFIED")
    sc = 2
    tw = w * sc
    x0, y0 = (s.w - tw) // 2, (s.h - 5 * sc) // 2
    s.fill(x0 - 5, y0 - 4, x0 + tw + 4, y0 + 5 * sc + 3, (30, 8, 10), 0.85)
    for x in range(x0 - 5, x0 + tw + 5):
        s.put(x, y0 - 4, (220, 50, 50))
        s.put(x, y0 + 5 * sc + 3, (220, 50, 50))
    for y in range(y0 - 4, y0 + 5 * sc + 4):
        s.put(x0 - 5, y, (220, 50, 50))
        s.put(x0 + tw + 4, y, (220, 50, 50))
    for (px, py) in pts:
        s.fill(x0 + px * sc, y0 + py * sc, x0 + px * sc + sc - 1, y0 + py * sc + sc - 1, (255, 80, 70))
    return s.image()


# ----------------------------------------------------------------------------------------------- 9-slice boxes
BOX = {
    "green": hexramp((10, 34, 18), (36, 140, 72), (96, 228, 126), (176, 255, 196), (236, 255, 242)),
    "red": hexramp((44, 8, 10), (150, 40, 34), (240, 94, 78), (255, 164, 144), (255, 228, 218)),
    "violet": hexramp((24, 12, 48), (94, 66, 172), (166, 130, 250), (210, 192, 255), (246, 238, 255)),
    "amber": hexramp((52, 26, 4), (178, 104, 30), (255, 180, 72), (255, 224, 150), (255, 248, 224)),
    "gold": hexramp((44, 26, 8), (150, 100, 40), (222, 172, 86), (255, 224, 152), (255, 246, 216)),
    "card": hexramp((4, 7, 5), (9, 17, 12), (17, 31, 21), (38, 64, 45), (58, 94, 66)),
    "hover": hexramp((4, 7, 5), (14, 26, 18), (25, 45, 31), (56, 94, 64), (90, 136, 100)),
    "well": hexramp((2, 3, 2), (3, 6, 4), (6, 12, 9), (20, 36, 26), (30, 50, 36)),
    "dead": hexramp((3, 5, 4), (7, 12, 9), (9, 16, 12), (14, 24, 18), (18, 30, 22)),
}


def box(ramp, kind="raised", glow=None):
    """14x14: ring 0 glow, ring 1 black outline with notched corners, then a chunky bevel. SliceCenter (5,5,9,9)."""
    n = 14
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    ink = INK + (255,)
    dark, shadow, base, light, spec = ramp
    for y in range(n):
        for x in range(n):
            # notch: the outermost corners are cut so the outline steps around them
            cx = min(x, n - 1 - x)
            cy = min(y, n - 1 - y)
            if cx + cy < 2:                                 # corner of the glow ring
                if glow and cx + cy == 1:
                    im.putpixel((x, y), glow + (70,))
                continue
            if cx == 0 or cy == 0:
                if glow:
                    im.putpixel((x, y), glow + (110,))
                continue
            if cx + cy == 2 or cx == 1 or cy == 1:          # outline ring (also fills the notch step)
                im.putpixel((x, y), ink)
                continue
            c = base
            top, left = y == 2, x == 2
            bot2, right = y >= n - 4, x == n - 3
            if kind == "raised":
                if top or left:
                    c = light
                if bot2 or right:
                    c = shadow
                if y == n - 3:
                    c = dark                                # thick base: reads as a key you can press
                if x == 3 and y == 3:
                    c = spec
            elif kind == "pressed":
                if top or left or y == 3:
                    c = shadow
                if y == n - 3 or right:
                    c = light
            elif kind == "sunken":
                if top or left:
                    c = dark
                if y == 3 and x > 2:
                    c = shadow
                if y == n - 3 or right:
                    c = light
            im.putpixel((x, y), c + (255,))
    return im


def frame_img():
    """Riveted gold window frame. 15x15, SliceCenter (6,6,9,9). Inside (6..8) is the window ink."""
    n = 15
    g = BOX["gold"]
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    win = (24, 22, 28)
    for y in range(n):
        for x in range(n):
            cx, cy = min(x, n - 1 - x), min(y, n - 1 - y)
            if cx + cy < 1:
                continue
            ring = min(cx, cy)
            if ring == 0 or cx + cy == 1:
                c = INK
            elif ring == 1:
                c = g[3] if (y < n / 2 and cy == 1) or (x < n / 2 and cx == 1) else g[1]
            elif ring == 2:
                c = g[2]
            elif ring == 3:
                c = g[1] if (y < n / 2 and cy == 3) or (x < n / 2 and cx == 3) else g[3]
            elif ring == 4:
                c = INK
            else:
                c = win
            im.putpixel((x, y), c + (255,))
    for (rx, ry) in ((2, 2), (n - 3, 2), (2, n - 3), (n - 3, n - 3)):    # rivets in the four corners
        im.putpixel((rx, ry), g[4] + (255,))
        im.putpixel((rx + 1 if rx < n / 2 else rx - 1, ry + 1 if ry < n / 2 else ry - 1), g[0] + (255,))
    return im


def titlebar_img():
    """16x10, slice horizontally only: SliceCenter (4,0,12,10). Solid rows (stretch-safe)."""
    w, h = 16, 10
    rows = [INK, (255, 240, 200), (252, 220, 150), (246, 206, 130), (238, 192, 112), (228, 176, 96), (214, 160, 80), (196, 140, 64), (140, 92, 36), INK]
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    for y in range(h):
        for x in range(w):
            cx = min(x, w - 1 - x)
            cy = min(y, h - 1 - y)
            if cx + cy < 1:
                continue
            c = rows[y]
            if cx == 0 or (cx + cy == 1):
                c = INK
            elif cx == 1 and 0 < y < h - 1:
                c = rows[1] if x < w / 2 else rows[8]
            im.putpixel((x, y), c + (255,))
    return im


# ----------------------------------------------------------------------------------------------- icons (8x8)
ICONS = {
    "star": ["...A....", "...A....", "..ABA...", "AABBBAA.", ".ABBBA..", ".ABAB...", "AB...BA.", "........"],
    "check": [".......A", "......AB", ".....AB.", "A...AB..", "BA.AB...", ".BAB....", "..B.....", "........"],
    "lock": ["..AAA...", ".A...A..", ".A...A..", "BBBBBBB.", "BCCCCCB.", "BCCDCCB.", "BCCDCCB.", "BBBBBBB."],
    "play": ["A.......", "AA......", "ABA.....", "ABBA....", "ABA.....", "AA......", "A.......", "........"],
    "close": ["A.....A.", ".A...A..", "..A.A...", "...A....", "..A.A...", ".A...A..", "A.....A.", "........"],
    "minus": ["........", "........", "........", "AAAAAA..", "AAAAAA..", "........", "........", "........"],
    "plus": ["..AA....", "..AA....", "AAAAAA..", "AAAAAA..", "..AA....", "..AA....", "........", "........"],
    "elevator": ["...AA...", "..AAAA..", "........", "AAAAAAAA", "ABBAABBA", "ABBAABBA", "ABBAABBA", "AAAAAAAA"],
}
ICON_ORDER = ["star", "check", "lock", "play", "close", "minus", "plus", "elevator"]
ICON_ROWS = [  # colourways, one row each
    {"A": (255, 200, 90), "B": (255, 236, 170), "C": (200, 60, 50), "D": (40, 10, 10)},      # 0 gold / amber
    {"A": (110, 255, 140), "B": (40, 150, 70), "C": (110, 255, 140), "D": (20, 60, 30)},     # 1 phosphor green
    {"A": INK, "B": (90, 60, 30), "C": (40, 30, 20), "D": (200, 160, 80)},                   # 2 ink (on gold)
    {"A": (240, 230, 208), "B": (180, 170, 150), "C": (220, 60, 50), "D": (60, 10, 10)},     # 3 cream
    {"A": (46, 74, 54), "B": (30, 50, 36), "C": (46, 74, 54), "D": (20, 30, 24)},            # 4 dim green (disabled)
    {"A": (210, 210, 220), "B": (90, 90, 100), "C": (230, 70, 60), "D": (70, 10, 10)},       # 5 lock: steel + red
]


def icons_img():
    im = Image.new("RGBA", (8 * len(ICON_ORDER), 8 * len(ICON_ROWS)), (0, 0, 0, 0))
    for r, pal in enumerate(ICON_ROWS):
        for i, name in enumerate(ICON_ORDER):
            for y, row in enumerate(ICONS[name]):
                for x, ch in enumerate(row):
                    if ch in pal:
                        im.putpixel((i * 8 + x, r * 8 + y), pal[ch] + (255,))
    return im


def scan_img():
    im = Image.new("RGBA", (2, 2), (0, 0, 0, 0))
    im.putpixel((0, 1), (0, 0, 0, 70))
    im.putpixel((1, 1), (0, 0, 0, 70))
    return im


# ----------------------------------------------------------------------------------------------- build
def main():
    faces = [freddy, bonnie, foxy, mangle, unknown]
    port = Image.new("RGBA", (24 * len(faces), 48), (0, 0, 0, 0))
    for i, fn in enumerate(faces):
        port.paste(fn(False), (i * 24, 0))
        port.paste(fn(True), (i * 24, 24))
    port.save(os.path.join(OUT, "portraits.png"))

    scenes = [night1, night2, classified]
    ban = Image.new("RGBA", (160 * 2, 40 * len(scenes)), (0, 0, 0, 255))
    for i, fn in enumerate(scenes):
        ban.paste(fn(0), (0, i * 40))
        ban.paste(fn(1), (160, i * 40))
    ban.save(os.path.join(OUT, "banners.png"))

    boxes = {
        "box_card": box(BOX["card"]),
        "box_hover": box(BOX["hover"]),
        "box_dead": box(BOX["dead"]),
        "box_well": box(BOX["well"], "sunken"),
        "box_green": box(BOX["green"], glow=(110, 255, 140)),
        "box_red": box(BOX["red"], glow=(255, 104, 88)),
        "box_violet": box(BOX["violet"], glow=(176, 140, 255)),
        "box_amber": box(BOX["amber"]),
        "box_amber_hover": box(hexramp((60, 30, 6), (196, 120, 40), (255, 204, 110), (255, 236, 186), (255, 252, 236))),
        "box_amber_down": box(BOX["amber"], "pressed"),
        "box_gold": box(BOX["gold"]),
        "box_red_btn": box(BOX["red"]),
    }
    for k, im in boxes.items():
        im.save(os.path.join(OUT, k + ".png"))
    frame_img().save(os.path.join(OUT, "frame.png"))
    titlebar_img().save(os.path.join(OUT, "titlebar.png"))
    icons_img().save(os.path.join(OUT, "icons.png"))
    scan_img().save(os.path.join(OUT, "scan.png"))

    # preview sheet at x4
    sheet = Image.new("RGBA", (700, 560), (20, 18, 24, 255))
    def put(im, x, y, s=4):
        sheet.alpha_composite(im.resize((im.width * s, im.height * s), Image.NEAREST), (x, y))
    put(port, 8, 8)
    put(ban.crop((0, 0, 160, 120)), 8, 210, 2)
    put(ban.crop((160, 0, 320, 120)), 340, 210, 2)
    x = 8
    for k, im in boxes.items():
        put(im, x, 460, 3)
        x += 46
    put(frame_img(), 8, 510, 3)
    put(titlebar_img(), 60, 510, 3)
    put(icons_img(), 120, 452 + 60, 2)
    sheet.save(os.path.join(OUT, "preview.png"))
    print("wrote", sorted(os.listdir(OUT)))


if __name__ == "__main__":
    main()

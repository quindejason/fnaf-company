"""Toby's bear walkie-talkie as maths (signed distances). One unit = 100 px of the enlarged notebook picture.
x = right seen from the front, y = depth (front is -y), z = up, 0 = its foot. Sizes were measured off the picture."""
import numpy as np

SLOTS = [(-0.24, 3.86, 2.40), (-0.29, 3.21, 2.92), (-0.33, 2.55, 2.86), (-0.38, 1.89, 2.24)]  # x, z, length
SLOT_R = 0.155
PANEL = (-0.28, 2.90, 1.98, 1.70, 0.85)      # x, z, half width, half height, corner
BUTTON = (2.17, 2.67, 0.72, 0.80)            # x, z, radius, radius of its hole
EYES = (1.22, 7.70)
EAR = (2.95, 0.12, 9.02, 1.36, 0.83)         # x, y, z, radius, radius of the dish
DEPTH_BODY, DEPTH_HEAD = 1.40, 1.56

def smin(a, b, k):
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25
def smax(a, b, k):
    return -smin(-a, -b, k)
def rrect(x, z, cx, cz, hw, hh, rt, rb=None):
    rb = rt if rb is None else rb
    r = np.where(z > cz, rt, rb)
    qx, qz = np.abs(x - cx) - hw + r, np.abs(z - cz) - hh + r
    return np.minimum(np.maximum(qx, qz), 0) + np.sqrt(np.maximum(qx, 0) ** 2 + np.maximum(qz, 0) ** 2) - r
def slab(d2, y, half, er):
    a, b = d2 + er, np.abs(y) - half + er
    return np.minimum(np.maximum(a, b), 0) + np.sqrt(np.maximum(a, 0) ** 2 + np.maximum(b, 0) ** 2) - er
def ellipsoid(x, y, z, rx, ry, rz):
    k0 = np.sqrt((x / rx) ** 2 + (y / ry) ** 2 + (z / rz) ** 2)
    k1 = np.sqrt((x / rx ** 2) ** 2 + (y / ry ** 2) ** 2 + (z / rz ** 2) ** 2)
    return k0 * (k0 - 1) / np.maximum(k1, 1e-6)
def capsule2(x, z, ax, az, bx, bz, r):
    dx, dz = bx - ax, bz - az
    t = np.clip(((x - ax) * dx + (z - az) * dz) / max(dx * dx + dz * dz, 1e-9), 0, 1)
    return np.sqrt((x - ax - t * dx) ** 2 + (z - az - t * dz) ** 2) - r
def slots2(x, z):
    d = None
    for cx, cz, L in SLOTS:
        c = capsule2(x, z, cx - L / 2 + SLOT_R, cz, cx + L / 2 - SLOT_R, cz, SLOT_R)
        d = c if d is None else np.minimum(d, c)
    return d
def panel2(x, z):
    return rrect(x, z, *PANEL)

# ---------------------------------------------------------------- stroke letters (raised name on the back, Toby's tape)
L = {
    "F": [(0, 0, 0, 1), (0, 1, .6, 1), (0, .55, .5, .55)], "A": [(0, 0, .33, 1), (.33, 1, .66, 0), (.13, .36, .53, .36)],
    "Z": [(0, 1, .6, 1), (.6, 1, 0, 0), (0, 0, .6, 0)], "-": [(.05, .5, .4, .5)], "T": [(0, 1, .66, 1), (.33, 1, .33, 0)],
    "L": [(0, 1, 0, 0), (0, 0, .52, 0)], "K": [(0, 0, 0, 1), (.56, 1, 0, .42), (.17, .57, .6, 0)], "I": [(.05, 0, .05, 1)],
    "E": [(0, 0, 0, 1), (0, 1, .56, 1), (0, .52, .46, .52), (0, 0, .56, 0)],
    "Y": [(0, 1, .33, .48), (.66, 1, .33, .48), (.33, .48, .33, 0)],
    "B": [(0, 0, 0, 1), (0, 1, .4, .95), (.4, .95, .46, .74), (.46, .74, .36, .55), (.36, .55, 0, .53), (.36, .55, .56, .36), (.56, .36, .5, .08), (.5, .08, 0, 0)],
    "O": [(.33, 1, .08, .8), (.08, .8, .02, .4), (.02, .4, .2, .03), (.2, .03, .46, .02), (.46, .02, .66, .4), (.66, .4, .58, .8), (.58, .8, .33, 1)],
}
ADV = {"-": .62, "I": .32, "L": .74, "E": .8, "F": .8}
def text2(x, z, s, cx, cz, h, r, jit=0, rot=0.0, gap=0.0):
    w = sum(ADV.get(c, .88) + gap for c in s) * h
    c, sn = np.cos(rot), np.sin(rot)
    px, pz = x - cx, z - cz
    x, z = px * c + pz * sn, -px * sn + pz * c
    rng = np.random.default_rng(7)
    ox, d = -w / 2, np.full(np.shape(x), 9.0, np.float32)
    near = (np.abs(x) < w / 2 + 1) & (np.abs(z) < h)
    xn, zn, dn = x[near], z[near], d[near]
    for ch in s:
        jx, jz, k = rng.uniform(-jit, jit), rng.uniform(-jit, jit), 1 + rng.uniform(-jit, jit) * 1.5
        for a in L[ch]:
            dn = np.minimum(dn, capsule2(xn, zn, ox + jx + a[0] * h * k, (a[1] - .5) * h * k + jz, ox + jx + a[2] * h * k, (a[3] - .5) * h * k + jz, r))
        ox += (ADV.get(ch, .88) + gap) * h
    d[near] = dn
    return d
TAPE = (0.0, 7.75, 1.75, 0.62, 0.06)          # x, z, half width, half height, turn (radians)
def tape2(x, z):
    cx, cz, hw, hh, rot = TAPE
    c, s = np.cos(rot), np.sin(rot)
    px, pz = x - cx, z - cz
    return np.maximum(np.abs(px * c + pz * s) - hw, np.abs(-px * s + pz * c) - hh)
SCREWS = [(-2.45, 1.0), (2.45, 1.0), (-2.35, 6.75), (2.35, 6.75)]
DOOR = (0.0, 2.15, 1.75, 1.5, 0.3)            # battery door on the back

def parts(x, y, z):
    """name -> distance. 'shell' already has its slots, hole, grooves and dishes cut out."""
    # body: a tapered, soft-edged slab, a little fuller in the middle of its front
    w = 3.46 - 0.034 * np.clip(z, 0, 6)
    px = x * 3.46 / w
    crown = 0.10 * np.clip(1 - (x / 3.4) ** 2, 0, 1) * np.clip(1 - ((z - 2.7) / 3.2) ** 2, 0, 1)
    body = slab(rrect(px, z, 0, 2.90, 3.44, 2.90, 1.0, 1.55), y, DEPTH_BODY + crown, 0.62)
    # head: a fat dome that pinches in at the neck
    crown = 0.16 * np.clip(1 - (x / 3.5) ** 2, 0, 1) * np.clip(1 - ((z - 7.2) / 2.5) ** 2, 0, 1)
    zd = z + 0.042 * x ** 2 * np.clip((z - 6.8) / 2.2, 0, 1)      # the brow curves down to the ears
    head = slab(rrect(x, zd, 0, 7.32, 3.46, 2.32, 2.30, 1.30), y, DEPTH_HEAD + crown, 1.0)
    shell = smin(body, head, 0.12)
    # ears
    ex, ey, ez, er, dish = EAR
    ax = np.abs(x) - ex
    rad = np.sqrt(ax ** 2 + (z - ez) ** 2)
    ear = slab(rad - er, y - ey, 0.56, 0.40)
    ear = smax(ear, -np.maximum(rad - dish, (y - ey) + 0.56 - 0.30 + 0.10 * (rad / dish) ** 2), 0.10)
    shell = smin(shell, ear, 0.14)
    front = y < 0
    # grille panel line, speaker slots, button hole
    d = np.abs(panel2(x, z))
    d = np.where(front, d, 9)
    hole = np.sqrt((x - BUTTON[0]) ** 2 + (z - BUTTON[1]) ** 2) - BUTTON[3]
    shell = smax(shell, 0.052 - np.sqrt(d ** 2 + shell ** 2), 0.03)
    shell = smax(shell, -np.maximum(slots2(x, z), y + 0.92), 0.05)
    shell = smax(shell, -np.maximum(hole, y + 1.02), 0.05)
    # back: battery door line, raised name, screw holes
    bd = np.where(front, 9, np.abs(rrect(x, z, *DOOR)))
    shell = smax(shell, 0.045 - np.sqrt(bd ** 2 + shell ** 2), 0.03)
    if np.size(x) > 0:
        t = np.where(front, 9, text2(-x, z, "FAZ-TALKIE", 0.0, 6.42, 0.46, 0.05, gap=.06))
        shell = smin(shell, np.maximum(shell - 0.06, t), 0.05)
    sc, scs = np.full(np.shape(x), 9.0, np.float32), None
    for sx, sz in SCREWS:
        r2 = np.sqrt((x - sx) ** 2 + (z - sz) ** 2)
        shell = smax(shell, -np.where(front, 9, np.maximum(r2 - 0.27, -(shell + 0.16))), 0.04)
        slot = np.minimum(np.maximum(np.abs(x - sx) - .035, np.abs(z - sz) - .15), np.maximum(np.abs(z - sz) - .035, np.abs(x - sx) - .15))
        yb = DEPTH_BODY if sz < 5 else DEPTH_HEAD
        cap = smax(r2 - 0.22, np.abs(y - (yb - 0.12)) - 0.10, 0.05)
        sc = np.minimum(sc, smax(cap, -np.maximum(slot, (yb - 0.09) - y), 0.02))
    # muzzle: two soft lobes with a line between them, the nose on top
    m = smin(ellipsoid(x - 0.55, y + 1.42, z - 6.05, 1.40, 0.92, 1.20), ellipsoid(x + 0.55, y + 1.42, z - 6.05, 1.40, 0.92, 1.20), 0.25)
    line = np.sqrt(x ** 2 + np.maximum(z - 6.45, 0) ** 2)
    m = smax(m, 0.06 - np.sqrt(line ** 2 + (m * 0.8) ** 2), 0.05)
    nz = (z - 6.83) / 0.42
    nose = ellipsoid(x / np.clip(1 + 0.26 * nz, .5, 1.5), y + 2.16, z - 6.83, 0.68, 0.40, 0.43) * 0.8
    eye = ellipsoid(np.abs(x) - EYES[0], y + 1.64, z - EYES[1], 0.47, 0.30, 0.61)
    # belt clip
    bar = slab(rrect(x, z, 0, 3.55, 0.78 , 1.75, 0.35, 0.6), y - 1.98 + 0.03 * (z - 3.55), 0.13, 0.10)
    foot = slab(rrect(x, z, 0, 4.72, 0.62, 0.42, 0.2), y - 1.65, 0.42, 0.10)
    clip = smin(bar, foot, 0.15)
    return dict(shell=shell, muzzle=m, nose=nose, eye=eye, screw=sc, clip=clip)
ORDER = ["shell", "muzzle", "nose", "eye", "screw", "clip"]
def scene(x, y, z):
    p = parts(x, y, z)
    d = p["shell"]
    for k in ORDER[1:]:
        if k != "clip": d = np.minimum(d, p[k])            # the clip is its own clean mesh
    return d
def ids(x, y, z):
    p = parts(x, y, z)
    return np.argmin(np.stack([p[k] for k in ORDER]), axis=0)

# lathe outlines (radius, height), the axis is up unless said
ANTENNA = dict(at=(1.15, 0.16, 9.22), lean=0.03, prof=[(0, 0), (.70, 0), (.70, .42), (.655, .50), (.60, .53), (.585, .60), (.60, .66), (.575, 2.2), (.545, 3.40), (.50, 3.44), (.50, 3.50), (.565, 3.54), (.585, 3.62), (.58, 3.84), (.50, 4.02), (.34, 4.13), (.16, 4.17), (0, 4.18)])
KNOB = dict(at=(-0.28, 0.12, 9.40), sx=0.78, sy=0.52, prof=[(0, 0), (1.0, 0), (1.0, .28), (.96, .37), (.86, .42), (.55, .44), (0, .44)])
TALK = dict(at=(BUTTON[0], -1.0, BUTTON[1]), prof=[(0, 0), (BUTTON[2], 0), (BUTTON[2], .52), (.70, .60), (.64, .65), (.55, .655), (.48, .635), (.25, .61), (0, .605)])
LAMP = dict(at=(-0.28, 0.12, 9.82), prof=[(0, 0), (.20, 0), (.20, .05), (.17, .10), (.10, .14), (0, .15)])

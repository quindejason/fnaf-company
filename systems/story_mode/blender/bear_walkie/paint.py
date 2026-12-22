"""blender -b --python paint.py -- <workdir> <size>   baked maps + the maths of the shape -> color/normal/rough/metal .png
Every texel knows where it sits on the toy, so scuffs are placed in the toy's own space and never break at a UV seam."""
import bpy, sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import walkie_sdf as S
a = sys.argv[sys.argv.index("--") + 1:]; OUT, N = a[0], int(a[1]); t0 = time.time()
def log(*k): print("[%.0fs]" % (time.time() - t0), *k, flush=True)
load = lambda k: np.load(os.path.join(OUT, k + ".npy"))
P, NW, TN, AO = load("pos"), load("nrm"), load("tan"), load("ao")
mask = (np.abs(NW[..., :3]).sum(-1) > .5)
iy, ix = np.nonzero(mask)
p = P[iy, ix, :3].astype(np.float32); nw = NW[iy, ix, :3]; tn = TN[iy, ix, :3] * 2 - 1
ao = AO[(iy * AO.shape[0]) // N, (ix * AO.shape[0]) // N, 0]
x, y, z = p.T
log("texels", len(p))
sm = lambda e0, e1, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - e0) / (e1 - e0), 0, 1))
def mix(a, b, t): return a + (b - a) * (t[:, None] if np.ndim(t) else t)
C = lambda *c: np.array(c, np.float32) / 255

# ---------------------------------------------------------------- noise in the toy's space
def noise(q, seed=0):
    i = np.floor(q).astype(np.int32); f = q - i; u = f * f * f * (f * (f * 6 - 15) + 10)
    def h(o):
        k = (i[:, 0] + o[0]).astype(np.uint32) * np.uint32(374761393) + (i[:, 1] + o[1]).astype(np.uint32) * np.uint32(668265263) + (i[:, 2] + o[2]).astype(np.uint32) * np.uint32(2147483647 - 58) + np.uint32(seed * 1013 + 7)
        k = (k ^ (k >> np.uint32(13))) * np.uint32(1274126177); k ^= k >> np.uint32(16)
        return (k & np.uint32(0xffff)).astype(np.float32) / 65535
    l = lambda a, b, t: a + (b - a) * t
    c = [[l(h((0, b, e)), h((1, b, e)), u[:, 0]) for e in (0, 1)] for b in (0, 1)]
    return l(l(c[0][0], c[1][0], u[:, 1]), l(c[0][1], c[1][1], u[:, 1]), u[:, 2])
R3 = np.linalg.qr(np.random.default_rng(3).normal(size=(3, 3)))[0].astype(np.float32)   # turned, so no grid shows
def fbm(s, oct=4, seed=0, q=p):
    v, a, t = 0, 1, 0; q = q @ R3 * s
    for o in range(oct): v = v + noise(q + o * 17.3, seed + o) * a; t += a; a *= .5; q = q * 2.03
    return v / t

# ---------------------------------------------------------------- how much solid is near: edges stick out, creases sink in
D = np.load(os.path.join(OUT, "grid.npy")); lo = np.array([-4.55, -2.75, -0.15]); H = (4.55 * 2) / (D.shape[0] - 1) if False else None
H = round(9.1 / (D.shape[0] - 1), 3)
solid = np.clip(.5 - D / H, 0, 1).astype(np.float32)
def blur(v, r):
    k = max(int(round(r / H)), 1)
    for ax in range(3):
        c = np.cumsum(np.pad(v, [(k + 1, k) if i == ax else (0, 0) for i in range(3)], mode="edge"), axis=ax, dtype=np.float64)
        n = c.shape[ax]; v = ((np.take(c, range(2 * k + 1, n), ax) - np.take(c, range(0, n - 2 * k - 1), ax)) / (2 * k + 1)).astype(np.float32)
    return v
def at(v):
    q = np.clip((p - lo) / H, 0, np.array(v.shape) - 1.001); i = q.astype(int); f = (q - i).astype(np.float32); o = 0
    for a_ in (0, 1):
        for b in (0, 1):
            for c in (0, 1):
                w = (f[:, 0] if a_ else 1 - f[:, 0]) * (f[:, 1] if b else 1 - f[:, 1]) * (f[:, 2] if c else 1 - f[:, 2])
                o = o + w * v[i[:, 0] + a_, i[:, 1] + b, i[:, 2] + c]
    return o
s1 = blur(blur(solid, .06), .06); c1 = .5 - at(s1); s2 = blur(blur(solid, .18), .18); c2 = .5 - at(s2); s3 = blur(blur(solid, .45), .45); c3 = .5 - at(s3)
del s1, s2, s3, solid
log("curvature", [np.percentile(c, (2, 50, 98)).round(3).tolist() for c in (c1, c2, c3)])

# which piece each texel belongs to (lathes sit outside the big shape)
prt = S.parts(x, y, z); pid = np.argmin(np.stack([prt[k] for k in S.ORDER]), 0); near = np.min(np.stack([prt[k] for k in S.ORDER]), 0)
r_ant = np.hypot(x - S.ANTENNA["at"][0] - (z - 9.22) * .03, y - S.ANTENNA["at"][1]); ant = (r_ant < .74) & (z > 9.22) & (near > .012)
knob = (np.abs(x + .28) < .85) & (np.abs(y - .12) < .6) & (z > 9.3) & ~ant & (near > .012)
rb = np.hypot(x - S.BUTTON[0], z - S.BUTTON[1]); talk = (rb < S.BUTTON[2] + .02) & (y < -1.0) & (near > .012) & ~ant
pid[ant] = 6; pid[knob] = 7; pid[talk] = 8
shell = pid == 0
front, back = nw[:, 1] < -.15, nw[:, 1] > .25
tape_d = np.where((y > 0) & shell, S.tape2(-x, z), 9); tape = tape_d + (fbm(5, 3, 40) - .5) * .06 < 0

def pic(px, py, side=False):
    """a spot in the enlarged picture -> where it is on the toy"""
    a_ = ((px - 520) * .985 + (py - 770) * .174) / 100 - .85; b = (px - 520) * .174 - (py - 770) * .985
    zz = (b + 505) / 100
    return np.array([3.42, np.clip((a_ - 3.42 * .94) / .342, -1.1, 1.2), zz] if side else [(a_ + .51) / .94, -1.5, zz], np.float32)
def seg(A, B, r=.4, use=(0, 1, 2)):
    """distance to a line on the surface, only worked out near it; use = the axes that count (a front line ignores depth)"""
    use = list(use); A, B = np.asarray(A, np.float32)[use], np.asarray(B, np.float32)[use]; m = (A + B) / 2; L_ = np.linalg.norm(B - A)
    pu = p[:, use]; ok = ((pu - m) ** 2).sum(1) < (L_ / 2 + r) ** 2
    if len(use) == 2: ok &= (nw[:, 1] < -.1) if use == [0, 2] and SIGN < 0 else (nw[:, 1] > .1) if use == [0, 2] else (x * SIGN > 2.6)
    k = np.nonzero(ok)[0]; d = B - A
    t = np.clip(((pu[k] - A) @ d) / max(d @ d, 1e-9), 0, 1)
    return k, np.linalg.norm(pu[k] - A - t[:, None] * d, axis=1), t
SIGN = -1
rng = np.random.default_rng(22)

n_big, n_mid, n_fine, n_grain = fbm(.55, 4, 1), fbm(1.7, 4, 9), fbm(6, 4, 17), fbm(26, 2, 25)
log("noise")
col = np.zeros_like(p); rough = np.full(len(p), .5, np.float32); metal = np.zeros(len(p), np.float32); h = np.zeros(len(p), np.float32)

# ---------------------------------------------------------------- orange plastic
base = mix(C(190, 105, 15), C(213, 127, 23), sm(.35, .65, n_big))
base = mix(base, C(160, 84, 20), sm(.52, .74, n_mid) * .45)
base = mix(base, C(150, 78, 20), (1 - sm(0, 4.2, z)) * .35)                       # darker to the foot, lighter to the brow
base = mix(base, C(226, 146, 44), sm(6.5, 9.6, z) * .28)
base *= (1 + (n_fine - .5) * .20 + (n_grain - .5) * .10)[:, None]
h += (n_grain - .5) * .006 + (n_fine - .5) * .012
rough = .50 + (n_fine - .5) * .22
# handled edges: polished paler, broken up so it never looks like an outline
cut = np.minimum(S.slots2(x, z), np.hypot(x - S.BUTTON[0], z - S.BUTTON[1]) - S.BUTTON[3]); calm = np.where(y < -.7, sm(.02, .5, cut), 1)      # keep the grille bars clean
edge = calm * sm(.028, .10, c2) * sm(.36, .60, n_fine * .55 + n_mid * .45) 
base = mix(base, C(246, 186, 98), edge * .62); rough -= edge * .10
fine_edge = (.25 + .75 * calm) * sm(.05, .16, c1) * sm(.30, .55, n_fine)
base = mix(base, C(252, 204, 126), fine_edge * .40)
# the painted light line where the front turns to the side, strongest up and left like the picture
turn = np.exp(-((-nw[:, 1] - .78) / np.where(z > 5.5, .05, .08)) ** 2) * (y < 0) * np.clip(.35 + .75 * nw[:, 2] - .45 * nw[:, 0], 0, 1) * (S.slots2(x, z) > .1) * (S.panel2(x, z) > .1) * (np.hypot(x - S.BUTTON[0], z - S.BUTTON[1]) > .95)
base = mix(base, C(250, 192, 104), turn * sm(.36, .60, n_fine * .7 + n_grain * .3) * .85)
# paint rubbed through: on the parts that stick out, heavier on the ears' rims, corners and right side
ears = sm(8.3, 8.9, z) * sm(2.0, 2.7, np.abs(x))
expo = (sm(.02, .13, c2) * .42 + sm(.03, .16, c3) * .34) * calm + ears * -.13 + sm(2.2, .4, z) * .08 + sm(2.6, 3.4, x) * .05
field = expo + (fbm(3.1, 5, 31) - .5) * 1.35 + (fbm(12, 3, 37) - .5) * .85
def wear(field, k, chip=C(98, 66, 54), lip=C(242, 178, 88)):
    global base, h, rough
    core, rim = sm(k - .02, k + .13, field), sm(k - .12, k - .02, field) * (1 - sm(k - .02, k + .04, field))
    core = core * (.55 + .45 * sm(.34, .58, n_grain * .4 + n_fine * .6))
    tone = mix(chip, C(66, 44, 40), sm(.4, .7, n_fine))
    base = mix(base, lip, rim * .30); base = mix(base, tone, core * .86)
    h -= core * .022; rough += core * .25
    return core
chips = wear(field, .74)
# the marks the drawing has, in the same places: (picture x, y, size, side?)
for px, py, s_, side in [(495, 370, .17, 0), (627, 372, .13, 0), (745, 402, .13, 0), (800, 448, .16, 0), (355, 480, .15, 0), (300, 600, .20, 0), (315, 645, .16, 0), (598, 488, .06, 0), (805, 615, .06, 0),
        (850, 668, .20, 0), (828, 680, .10, 0), (872, 715, .13, 0), (820, 830, .20, 0), (785, 828, .10, 0), (210, 1052, .20, 0), (225, 1117, .17, 0), (262, 1165, .13, 0), (314, 1155, .15, 0), (438, 1216, .06, 0),
        (533, 1216, .15, 0), (585, 1240, .14, 0), (712, 1220, .11, 0), (750, 1190, .15, 0), (790, 1250, .14, 0), (375, 1120, .05, 0), (675, 1010, .07, 0), (320, 755, .10, 0),
        (882, 900, .22, 1), (862, 985, .20, 1), (850, 1065, .16, 1), (878, 870, .13, 1), (900, 760, .16, 1), (925, 700, .14, 1)]:
    c = pic(px, py, side); use = [1, 2] if side else [0, 2]; q = p[:, use] - c[use]; q[:, 1] *= .8 if side else 1.2
    r_ = np.hypot(*q.T); k = np.nonzero((r_ < s_ * 3) & shell & ((x > 2.6) if side else (nw[:, 1] < -.1)))[0]
    f = np.zeros(len(p), np.float32) - 9; f[k] = 1.02 - r_[k] / s_ * .40 + (field[k] - expo[k]) * .95
    wear(f, .72)
# dents and dings, scratches from being carried about
def line(A, B, w, dark, light, depth=.02, fade=True, only=shell, use=(0, 2), sign=-1):
    global base, h, SIGN
    SIGN = sign; k, d, t = seg(A, B, w * 6, use); k_ = only[k]; k, d, t = k[k_], d[k_], t[k_]
    w_ = w * (np.sin(np.clip(t, .02, .98) * np.pi) ** .5 if fade else 1) * (.65 + n_fine[k] * .8)
    core, halo = 1 - sm(w_ * .55, w_ * 1.1, d), (1 - sm(w_ * 1.1, w_ * 2.6, d))
    if light is not None: base[k] = mix(base[k], light, halo * .35)
    if dark is not None: base[k] = mix(base[k], dark, core * .85)
    h[k] -= core * depth
for _ in range(74):
    side = rng.random() < .35; L_ = rng.uniform(.12, .62); an = rng.normal(.5, .6)
    if side: s_ = rng.choice((-1, 1)); A = np.array([3.44 * s_, rng.uniform(-1, 1), rng.uniform(.8, 7.5)]); dv = np.array([0, np.sin(an) * .5, np.cos(an)])
    else: s_ = rng.choice((-1.5, 1.5)); A = np.array([rng.uniform(-3, 3), s_, rng.uniform(.4, 9.2)]); dv = np.array([np.sin(an), 0, np.cos(an) * .7])
    pale = rng.random() < .6
    line(A, A + dv * L_, rng.uniform(.010, .022), None if pale else C(112, 62, 24), C(250, 206, 136) if pale else C(236, 164, 74), .008, use=(1, 2) if side else (0, 2), sign=s_)
def crack(pts, w=.026, side=False):
    q = [pic(*t, side) for t in pts]; out = [q[0]]
    for A, B in zip(q, q[1:]):
        for k in (1, 2, 3): out.append(A + (B - A) * k / 3 + (rng.uniform(-.045, .045, 3) if k < 3 else 0) * np.array([1, 0, 1]))
    for A, B in zip(out, out[1:]): line(A, B, w, C(70, 36, 18), C(244, 176, 88), .05, fade=False, use=(1, 2) if side else (0, 2), sign=1 if side else -1)
crack([(632, 362), (622, 392), (616, 420), (610, 450)], .017)
crack([(322, 1140), (304, 1172), (302, 1208), (322, 1240)], .017); crack([(655, 1105), (640, 1140), (600, 1186), (588, 1225), (580, 1262)], .017); crack([(588, 1225), (610, 1290)], .013)
crack([(500, 372), (484, 356)], .013); crack([(796, 440), (812, 470)], .013)
# grime sits where a cloth can't reach
cav = sm(.02, .16, -c1) * .55 + sm(.015, .14, -c2) * .45
grime = np.clip(cav + (1 - sm(.35, .92, ao)) * .75, 0, 1) * (.65 + n_mid * .6)
base = mix(base, C(84, 42, 14), np.clip(grime, 0, 1) * .85); rough += np.clip(grime, 0, 1) * .25
seam = (1 - sm(.012, .03, np.abs(y - .12))) * (np.abs(nw[:, 1]) < .5)                  # where the toy's two halves meet
base = mix(base, C(104, 56, 18), seam * .7); h -= seam * .02
hollow = np.maximum(1 - sm(-.03, .02, S.slots2(x, z)), 1 - sm(-.03, .015, rb - S.BUTTON[3])) * (y < -.6) * (y > -1.75) * sm(-1.50, -1.36, y)
base = mix(base, C(76, 46, 30), hollow * .93); rough = np.where(hollow > .5, .85, rough)
# ear dishes: soft brown, like leatherette
ex, ey, ez, er, dish = S.EAR; er2 = np.hypot(np.abs(x) - ex, z - ez); inear = sm(dish + .03, dish - .03, er2) * (y < ey) * (y > ey - .56) * (prt["shell"] < .05) * (nw[:, 1] < -.2)
lea = np.abs(fbm(3.4, 3, 51) - .5) * 2; brown = mix(C(150, 88, 48), C(112, 62, 34), sm(.35, .75, n_mid)); brown = mix(brown, C(82, 44, 26), (1 - sm(.02, .14, lea)) * .6)
brown = mix(brown, C(70, 38, 22), sm(dish * .55, dish, er2) * .55) * (1 + (n_fine - .5) * .3)[:, None]
base = mix(base, brown, inear); rough = rough + (.78 - rough) * inear; h -= inear * (1 - sm(.02, .14, lea)) * .02
col[:] = base
# raised name on the back: rubbed paler on top
nm = np.where(back & shell, S.text2(-x, z, "FAZ-TALKIE", 0, 6.42, .46, .05, gap=.06), 9)
col = mix(col, C(244, 184, 96), (1 - sm(-.03, .02, nm)) * .55); col = mix(col, C(96, 50, 18), sm(-.01, .03, nm) * (1 - sm(.03, .12, nm)) * .55)
# Toby's name on masking tape, in marker
tp = tape & back
paper = mix(C(224, 208, 164), C(196, 172, 122), sm(.4, .7, n_mid)) * (1 + (n_fine - .5) * .16)[:, None]
paper = mix(paper, C(150, 116, 72), sm(-.12, 0, tape_d) * .55)
ink = S.text2(-x, z, "TOBY", TAPEX := 0.0, S.TAPE[1] - .01, .74, .062, jit=.05, rot=S.TAPE[4] + .02, gap=.10)
paper = mix(paper, C(38, 44, 112), (1 - sm(-.012, .014, ink + (n_fine - .5) * .03)) * .92)
col[tp] = paper[tp]; rough[tp] = .85; h[tp] += .03
log("shell")

# ---------------------------------------------------------------- the other pieces
own = (n_fine - .5) * .010 + (n_grain - .5) * .004
def put(k, c, r, m=0.0):
    h[k] = own[k]
    col[k] = c[k] if np.ndim(c) == 2 else c; rough[k] = r[k] if np.ndim(r) else r; metal[k] = m
k = pid == 1                                                                       # muzzle: warm cream, felt-like
cream = mix(C(232, 188, 128), C(206, 156, 98), sm(.35, .7, n_mid)); cream = mix(cream, C(176, 120, 72), sm(6.0, 4.9, z) * .55)
cream *= (1 + (n_fine - .5) * .14 + (n_grain - .5) * .22)[:, None]; cream = mix(cream, C(98, 58, 32), np.clip(cav * 1.1 + (1 - sm(.3, .85, ao)) * .8, 0, 1) * .8)
put(k, cream, .8 - (n_fine - .5) * .1); h[k] += (n_grain[k] - .5) * .016
for px, py in [(440, 597), (428, 632), (400, 663), (411, 686), (650, 739), (683, 730), (638, 747), (668, 655), (672, 700)]:
    a_ = ((px - 520) * .985 + (py - 770) * .174) / 100 - .85; b = ((px - 520) * .174 - (py - 770) * .985 + 505) / 100
    d = np.hypot(x * .94 + y * .342 - a_, z - b); f = (1 - sm(.028, .052, d)) * k; col = mix(col, C(74, 44, 30), f * .85); h -= f * .03
ink_c = C(58, 48, 48)
k = (pid == 2) | (pid == 3)                                                        # nose and eyes: shiny, with a soft painted sheen
top = np.where(pid == 2, sm(6.85, 7.15, z), sm(7.85, 8.2, z) * sm(.4, -.3, (np.abs(x) - S.EYES[0]) * np.sign(x)))
dark = mix(np.tile(ink_c, (len(p), 1)), C(104, 92, 92), top * .55) * (1 + (n_fine - .5) * .25)[:, None]; dark = mix(dark, C(26, 20, 20), np.clip(cav, 0, 1) * .7)
put(k, dark, .26 + (n_fine - .5) * .16)
k = np.isin(pid, (5, 6, 7))                                                        # antenna, cap, clip: dark rubber
rub = mix(C(68, 58, 64), C(56, 48, 53), sm(.35, .7, n_mid)) * (1 + (n_fine - .5) * .3 + (n_grain - .5) * .12)[:, None]
g = np.abs(z - 12.70); eg = np.where(ant, np.maximum.reduce([1 - sm(.02, .09, np.abs(z - e)) for e in (9.66, 12.60, 12.82)]), np.where(knob, 1 - sm(.0, .10, np.abs(z - 9.76)), (1 - sm(.01, .11, np.abs(S.rrect(x, z, 0, 3.55, .78, 1.75, .45)))) * .9))
rub = mix(rub, C(148, 126, 118), np.clip(eg, 0, 1) * sm(.38, .62, n_fine) * .6); rub = mix(rub, C(24, 20, 22), np.where(ant, (1 - sm(.0, .07, g)) + (1 - sm(9.3, 9.75, z)) * .6, (1 - sm(.35, .9, ao)) * .7).clip(0, 1) * .8)
put(k, rub, .52 + (n_fine - .5) * .25)
k = pid == 4                                                                       # screws
put(k, mix(C(176, 166, 150), C(104, 70, 48), sm(.42, .66, n_fine)) * (.55 + .45 * sm(.3, .9, ao))[:, None], .42 + n_fine * .25, .9)
k = pid == 8                                                                       # the red talk button
red = mix(C(206, 48, 52), C(176, 34, 42), sm(.35, .7, n_mid)); red = mix(red, C(238, 108, 98), (1 - sm(.02, .07, np.abs(rb - .60))) * (.45 + .4 * sm(2.5, 3.2, z)))
red = mix(red, C(112, 18, 26), sm(-1.52, -1.25, y) * .75); red = mix(red, C(226, 74, 72), (1 - sm(0, .48, np.hypot(x - S.BUTTON[0] + .15, z - S.BUTTON[1] - .15))) * .3)
red *= (1 + (n_fine - .5) * .16)[:, None]; put(k, red, .34 + (n_fine - .5) * .25)
# shade that is part of the paint: gentle, so it still reads under a torch
occ = sm(.15, .95, ao); col *= (.52 + .48 * occ)[:, None]
col = np.clip(col, .012, .97); rough = np.clip(rough, .18, .95)
log("painted")

# ---------------------------------------------------------------- small relief into the normal map
G = np.zeros((N, N), np.float32); G[iy, ix] = h; PW = np.zeros((N, N, 3), np.float32); PW[iy, ix] = p
def grad(ax_):
    f, b = np.roll(G, -1, ax_), np.roll(G, 1, ax_); pf, pb = np.roll(PW, -1, ax_), np.roll(PW, 1, ax_)
    L_ = np.linalg.norm(pf - pb, axis=2); ok = np.roll(mask, -1, ax_) & np.roll(mask, 1, ax_) & (L_ > 1e-5) & (L_ < .2)
    return (np.where(ok, (f - b) / np.maximum(L_, 1e-5), 0))[iy, ix]
gu, gv = np.clip(grad(1), -1, 1), np.clip(grad(0), -1, 1)
tz = np.maximum(tn[:, 2], .2); t = np.stack([tn[:, 0] / tz - gu, tn[:, 1] / tz - gv, np.ones(len(p))], 1); t /= np.linalg.norm(t, axis=1)[:, None]

def save(name, v, fill):
    im = np.zeros((N, N, 3), np.float32); im[iy, ix] = v if v.ndim == 2 else v[:, None]; m = mask.copy()
    for _ in range(max(N // 128, 6)):                                              # bleed past the islands so edges don't show when small
        s_ = np.zeros_like(im); c = np.zeros((N, N), np.float32)
        for dy, dx in ((0, 1), (1, 0), (0, -1), (-1, 0)):
            mm = np.roll(m, (dy, dx), (0, 1)); s_ += np.roll(im, (dy, dx), (0, 1)) * mm[..., None]; c += mm
        n_ = ~m & (c > 0); im[n_] = s_[n_] / c[n_][:, None]; m |= n_
    im[~m] = fill; o = np.ones((N, N, 4), np.float32); o[..., :3] = im
    b = bpy.data.images.new(name, N, N, alpha=False); b.colorspace_settings.name = "Non-Color" if False else b.colorspace_settings.name
    b.pixels.foreach_set(o.ravel()); b.filepath_raw = os.path.join(OUT, name + ".png"); b.file_format = "PNG"; b.save()
save("color", col, C(120, 72, 26)); save("normal", t * .5 + .5, (.5, .5, 1)); save("rough", rough, .6); save("metal", metal, 0)
log("saved")

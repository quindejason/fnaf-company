# Boss's office set + Mr. Kessler for the first-join company intro.
# SPEC: cramped 24x20x12 night-shift manager's office. Silhouettes: high-back swivel chair, gooseneck lamp,
# cork map with 4 pins, blinds window with the company van outside. Hand-painted stylised semi-realistic low-poly:
# bevelled edges, vertex-colour paint (tint jitter, floor AO, top dust). Palette: tobacco wood, sick mustard-green
# walls, oxblood leather, cold blue night, warm lamp. Details: coffee rings, crooked poster, loose tie, glasses chain.
# Kessler: late 50s, heavy, receding grey hair, bushy brows, loosened tie, coffee-stained shirt.
# Coordinates: Blender Z-up, +Y = back wall (Roblox -Z). 1 unit = 1 stud. One object = one MeshPart.
import bpy, bmesh, math, random, os
from mathutils import Vector, Matrix, Euler

OUT = os.path.join(os.environ.get("FNAF_REPO", os.path.join(os.path.expanduser("~"), "Documents", "RobloxPC", "fnaf-company")), "systems", "company_intro", "export")  # set FNAF_REPO to your clone
random.seed(7)

def rgb(h):
    return tuple(int(h[i:i+2], 16) / 255 for i in (0, 2, 4))

WOOD, WOOD_D, WOOD_L = rgb("6b452b"), rgb("46301f"), rgb("8a5c38")
WALL, WAIN, TRIM = rgb("8d8558"), rgb("55432f"), rgb("3a2b1d")
METAL, METAL_D, BRASS = rgb("7b8288"), rgb("3c4147"), rgb("b08d46")
LEATHER, PAPER, CARD = rgb("5c241f"), rgb("e4dcc4"), rgb("a67c4e")
SKIN, SKIN_D, HAIR = rgb("d29a7c"), rgb("a96f58"), rgb("9b978f")
SHIRT, TIE, TROUSER, SHOE = rgb("cfd0c4"), rgb("7c2b25"), rgb("2f3440"), rgb("241a14")
NIGHT, BLACK = rgb("14203a"), rgb("17151a")

def reset():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for coll in (bpy.data.meshes, bpy.data.materials, bpy.data.lights, bpy.data.cameras, bpy.data.actions):
        for d in list(coll):
            if d.users == 0:
                coll.remove(d)

GROUPS = {}   # name -> list of (verts, faces, colors per face)

def add(group, bm, color, smooth=False, jitter=0.045):
    bm.normal_update()
    bm.verts.ensure_lookup_table()
    bm.verts.index_update()
    verts = [v.co.copy() for v in bm.verts]
    faces, cols = [], []
    tint = 1 + random.uniform(-jitter, jitter)
    for f in bm.faces:
        faces.append(([v.index for v in f.verts], smooth))
        j = tint * (1 + random.uniform(-jitter, jitter) * 0.5)
        cols.append((color, j, f.normal.z))
    GROUPS.setdefault(group, []).append((verts, faces, cols))
    bm.free()

def M(loc, rot=(0, 0, 0)):
    return Matrix.Translation(loc) @ Euler(rot, "XYZ").to_matrix().to_4x4()

def box(group, size, loc, color, rot=(0, 0, 0), bevel=0.06, seg=1, taper=1.0, **kw):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts:
        v.co.x *= size[0]; v.co.y *= size[1]; v.co.z *= size[2]
        if taper != 1.0 and v.co.z > 0:
            v.co.x *= taper; v.co.y *= taper
    b = min(bevel, min(size) * 0.45)
    if b > 0.005:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=b, segments=seg, profile=0.5, affect="EDGES")
    bmesh.ops.transform(bm, matrix=M(loc, rot), verts=bm.verts)
    add(group, bm, color, **kw)

def cyl(group, r, h, loc, color, rot=(0, 0, 0), seg=14, r2=None, bevel=0.03, caps=True, smooth=True):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=caps, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h)
    if bevel and caps:
        es = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > 1.0]
        if es:
            bmesh.ops.bevel(bm, geom=es, offset=min(bevel, r * 0.4, h * 0.4), segments=1, profile=0.5, affect="EDGES")
    bmesh.ops.transform(bm, matrix=M(loc, rot), verts=bm.verts)
    add(group, bm, color, smooth=smooth, jitter=0.03)

def ball(group, radii, loc, color, rot=(0, 0, 0), sub=2):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
    for v in bm.verts:
        v.co.x *= radii[0]; v.co.y *= radii[1]; v.co.z *= radii[2]
    bmesh.ops.transform(bm, matrix=M(loc, rot), verts=bm.verts)
    add(group, bm, color, smooth=True, jitter=0.012)

def limb(group, a, b, r1, r2, color, seg=12):
    a, b = Vector(a), Vector(b)
    d = b - a
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=False, segments=seg, radius1=r1, radius2=r2, depth=d.length)
    rot = Vector((0, 0, 1)).rotation_difference(d.normalized()).to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation((a + b) / 2) @ rot, verts=bm.verts)
    add(group, bm, color, smooth=True, jitter=0.012)
    ball(group, (r1, r1, r1), a, color)
    ball(group, (r2, r2, r2), b, color)

def tube(group, pts, r, color, seg=8):
    for a, b in zip(pts, pts[1:]):
        limb(group, a, b, r, r, color, seg)

# ------------------------------------------------------------------ room
def room():
    for i in range(12):
        x = -11 + i * 2
        cut = random.uniform(-6, 6)
        for y0, y1 in ((-10, cut), (cut, 10)):
            box("Floor", (1.96, y1 - y0 - 0.04, 0.4), (x, (y0 + y1) / 2, -0.2), random.choice((WOOD, WOOD_D, WOOD)), bevel=0.03, jitter=0.09)
    def wall(size, loc):
        box("Walls", size, loc, WALL, bevel=0.0, jitter=0.02)
    # back wall with window hole x 2..10, z 3.8..9.4
    wall((14, 0.6, 12), (-5, 10.3, 6)); wall((2, 0.6, 12), (11, 10.3, 6))
    wall((8, 0.6, 3.8), (6, 10.3, 1.9)); wall((8, 0.6, 2.6), (6, 10.3, 10.7))
    wall((0.6, 20, 12), (-12.3, 0, 6)); wall((0.6, 20, 12), (12.3, 0, 6)); wall((24, 0.6, 12), (0, -10.3, 6))
    box("Ceiling", (25, 21, 0.4), (0, 0, 12.2), rgb("8c887a"), bevel=0.0)
    for i in range(-2, 3):
        box("Ceiling", (0.12, 20, 0.08), (i * 4.8, 0, 11.97), METAL, bevel=0.02)
        box("Ceiling", (24, 0.12, 0.08), (0, i * 4, 11.97), METAL, bevel=0.02)
    # wainscot panels, chair rail, skirting
    def run(axis, fixed, lo, hi, inward):
        n = int((hi - lo) / 2)
        for i in range(n):
            c = lo + (i + 0.5) * (hi - lo) / n
            w = (hi - lo) / n - 0.16
            for dz, sz, col, th in ((1.75, 3.1, WAIN, 0.14), (1.75, 2.3, rgb("604c35"), 0.22)):
                sw = w if sz > 3 else w - 0.5
                if axis == "x":
                    box("Trim", (sw, th, sz), (c, fixed + inward * th / 2, dz), col, bevel=0.07)
                else:
                    box("Trim", (th, sw, sz), (fixed + inward * th / 2, c, dz), col, bevel=0.07)
        mid, ln = (lo + hi) / 2, hi - lo
        for z, hgt, th in ((3.5, 0.28, 0.38), (0.25, 0.5, 0.34), (11.7, 0.45, 0.4)):
            if axis == "x":
                box("Trim", (ln, th, hgt), (mid, fixed + inward * th / 2, z), TRIM, bevel=0.08)
            else:
                box("Trim", (th, ln, hgt), (fixed + inward * th / 2, mid, z), TRIM, bevel=0.08)
    run("x", 10, -12, 12, -1); run("y", -12, -10, 10, 1); run("y", 12, -10, 10, -1); run("x", -10, -12, 12, 1)
    # door on the front wall
    box("Door", (4.6, 0.35, 8.8), (-6, -9.75, 4.4), WOOD, bevel=0.1)
    for z in (2.3, 6.2):
        box("Door", (3.4, 0.2, 3.0), (-6, -9.52, z), WOOD_L, bevel=0.1)
    ball("Door", (0.22, 0.22, 0.22), (-4.2, -9.4, 4.2), BRASS)
    for x in (-8.5, -3.5):
        box("Door", (0.4, 0.5, 9.2), (x, -9.8, 4.6), TRIM)
    box("Door", (5.4, 0.5, 0.45), (-6, -9.8, 9.2), TRIM)
    # water stains
    for _ in range(9):
        x = random.uniform(-11, 1)
        ball("Walls", (random.uniform(.25, .8), 0.012, random.uniform(.2, .6)), (x, 9.99, random.uniform(9.8, 11.4)), rgb("7a6f45"), sub=1)

def window():
    cx, cz = 6, 6.6
    for x in (2, 10):
        box("WindowFrame", (0.45, 0.8, 6.0), (x, 10.05, cz), TRIM)
    for z in (3.75, 9.45):
        box("WindowFrame", (8.6, 0.9, 0.42), (cx, 10.0, z), TRIM)
    box("WindowFrame", (0.16, 0.2, 5.4), (cx, 10.35, cz), TRIM)
    for i in range(9):   # blinds, sagging on one side
        z = 9.1 - i * 0.3
        box("Blinds", (7.6, 0.34, 0.05), (cx, 9.95, z - (0.12 if i == 8 else 0)), rgb("b9b29a"), rot=(0.5, 0.02 if i < 8 else 0.11, 0), bevel=0)
    for x in (3.4, 8.6):
        box("Blinds", (0.05, 0.05, 2.8), (x, 9.82, 7.9), PAPER, bevel=0)
    # outside: night sky, lot, the company van, a street lamp
    box("NightSky", (14, 0.2, 9), (cx, 13.2, 6.6), NIGHT, bevel=0, jitter=0.01)
    box("Outside", (12, 3, 0.2), (cx, 11.9, 2.9), rgb("22262e"), bevel=0)
    van = rgb("c9c5b4")
    box("Outside", (3.6, 1.2, 1.7), (5.0, 12.2, 5.0), van, bevel=0.25, seg=2)
    box("Outside", (1.3, 1.2, 1.25), (7.4, 12.2, 4.75), van, bevel=0.35, seg=2)
    box("Outside", (0.75, 0.1, 0.55), (7.6, 11.58, 5.0), rgb("3a5575"), bevel=0.05)
    box("Outside", (3.4, 0.08, 0.22), (5.0, 11.57, 4.7), TIE, bevel=0.02)
    for x in (3.9, 7.1):
        cyl("Outside", 0.48, 0.35, (x, 11.75, 4.05), BLACK, rot=(math.pi / 2, 0, 0))
        cyl("Outside", 0.2, 0.4, (x, 11.72, 4.05), METAL, rot=(math.pi / 2, 0, 0))
    cyl("Outside", 0.09, 5, (9.0, 12.5, 5.4), METAL_D)
    box("Outside", (0.9, 0.4, 0.22), (8.65, 12.5, 7.9), METAL_D)
    ball("LotLamp", (0.28, 0.16, 0.14), (8.45, 12.45, 7.74), rgb("ffd98a"))

# ------------------------------------------------------------------ furniture
def desk():
    box("Desk", (9.6, 3.8, 0.34), (0, 2, 3.03), WOOD, bevel=0.12, seg=2)
    box("Desk", (9.2, 3.45, 0.14), (0, 2, 2.8), WOOD_D)
    for s in (-1, 1):
        box("Desk", (2.3, 3.2, 2.7), (s * 3.25, 2, 1.38), WOOD_D, bevel=0.09)
        for i in range(3):   # drawers face the boss
            z = 2.25 - i * 0.85
            box("Desk", (1.95, 0.14, 0.72), (s * 3.25, 3.66, z), WOOD_L)
            box("Desk", (0.7, 0.1, 0.12), (s * 3.25, 3.76, z), BRASS, bevel=0.04)
    box("Desk", (4.2, 0.2, 2.1), (0, 0.55, 1.6), WOOD_D)
    box("Desk", (3.6, 0.1, 1.5), (0, 0.43, 1.6), WOOD)
    for x, y in ((-1.7, 1.2), (2.7, 2.7), (2.4, 2.9)):   # coffee rings
        for i in range(14):
            a = i / 14 * math.tau
            box("Desk", (0.14, 0.05, 0.012), (x + math.cos(a) * 0.32, y + math.sin(a) * 0.32, 3.207), rgb("4a2d17"), rot=(0, 0, a + math.pi / 2), bevel=0)

def desk_props():
    # gooseneck lamp
    cyl("Lamp", 0.55, 0.2, (-3.7, 2.7, 3.3), rgb("2f4a3c"), seg=18, bevel=0.07)
    tube("Lamp", [(-3.7, 2.7, 3.35), (-3.9, 2.8, 4.3), (-3.5, 2.55, 5.0), (-3.0, 2.2, 5.05)], 0.085, BRASS)
    cyl("Lamp", 0.72, 0.75, (-2.75, 2.0, 4.82), rgb("2f4a3c"), rot=(-0.3, 0.45, 0), r2=0.28, seg=18, caps=False)
    ball("LampBulb", (0.27, 0.27, 0.2), (-2.63, 1.93, 4.58), rgb("ffe3a3"))
    # mug
    cyl("Mug", 0.34, 0.78, (3.0, 0.9, 3.6), rgb("d8d4c6"), seg=18, bevel=0.07)
    cyl("Mug", 0.27, 0.03, (3.0, 0.9, 3.99), rgb("3b2213"), seg=18, bevel=0)
    tube("Mug", [(3.3, 0.9, 3.85), (3.58, 0.9, 3.78), (3.6, 0.9, 3.45), (3.3, 0.9, 3.36)], 0.075, rgb("d8d4c6"))
    box("MugLabel", (0.46, 0.04, 0.34), (3.0, 0.555, 3.6), PAPER, bevel=0.01)
    # paper stacks + folders
    for x, y, n in ((-2.3, 3.0, 16), (4.25, 2.75, 22), (-4.1, 1.2, 7)):
        for i in range(n):
            col = rgb("b99b5f") if i % 7 == 3 else PAPER
            box("Papers", (1.15, 1.45, 0.045), (x + random.uniform(-.07, .07), y + random.uniform(-.07, .07), 3.22 + i * 0.046), col, rot=(0, 0, random.uniform(-.13, .13)), bevel=0)
    # desk phone base (handset is in the boss's hand)
    box("Phone", (1.3, 1.0, 0.32), (2.2, 2.9, 3.36), BLACK, bevel=0.14, seg=2, taper=0.86)
    for i in range(3):
        for j in range(4):
            box("Phone", (0.16, 0.13, 0.07), (1.98 + i * 0.23, 2.62 + j * 0.19, 3.53), PAPER, bevel=0.02)
    # nameplate
    box("NamePlate", (2.3, 0.3, 0.55), (-3.0, 0.5, 3.47), METAL_D, rot=(-0.2, 0, 0), bevel=0.06)
    box("NamePlateFace", (2.05, 0.05, 0.38), (-3.0, 0.32, 3.47), BRASS, rot=(-0.2, 0, 0), bevel=0.01)
    # NEW HIRE KIT box, open
    bx, by = 1.3, 0.95
    box("KitBox", (2.3, 1.5, 0.1), (bx, by, 3.25), CARD, bevel=0.02)
    for sx, sy, ox, oy in ((2.3, 0.1, 0, 0.72), (2.3, 0.1, 0, -0.72), (0.1, 1.5, 1.12, 0), (0.1, 1.5, -1.12, 0)):
        box("KitBox", (sx, sy, 0.55), (bx + ox, by + oy, 3.52), CARD, bevel=0.02)
    box("KitBox", (2.3, 0.75, 0.07), (bx, by + 1.0, 3.92), CARD, rot=(0.55, 0, 0), bevel=0.02)
    for s in (-1, 1):
        box("KitBox", (0.6, 1.5, 0.07), (bx + s * 1.34, by, 3.88), CARD, rot=(0, -s * 0.5, 0), bevel=0.02)
    box("KitLabel", (1.7, 0.03, 0.34), (bx, by - 0.785, 3.52), PAPER, bevel=0.005)
    # van keys
    kx, ky, kz = 0.75, 0.9, 3.38
    pts = [(kx + math.cos(i / 12 * math.tau) * 0.17, ky + math.sin(i / 12 * math.tau) * 0.17, kz) for i in range(13)]
    tube("Keys", pts, 0.028, METAL, seg=6)
    for ang, col in ((-0.5, METAL), (0.35, BRASS)):
        d = Vector((math.sin(ang), -math.cos(ang), 0))
        c = Vector((kx, ky, kz))
        box("Keys", (0.2, 0.2, 0.07), c + d * 0.27, BLACK, rot=(0, 0, ang), bevel=0.05)
        box("Keys", (0.07, 0.45, 0.05), c + d * 0.58, col, rot=(0, 0, ang), bevel=0.012)
        for t in (0.66, 0.76):
            box("Keys", (0.08, 0.05, 0.04), c + d * t + Vector((math.cos(ang) * 0.06, math.sin(ang) * 0.06, 0)), col, rot=(0, 0, ang), bevel=0)
    box("Keys", (0.3, 0.42, 0.14), (kx - 0.32, ky + 0.14, kz), TIE, rot=(0, 0, 1.1), bevel=0.06)

def chairs():
    # boss swivel chair, centred on (0, 5.2); spins with him
    y = 5.35
    for i in range(5):
        a = i / 5 * math.tau + 0.3
        limb("BossChair", (0, y, 0.55), (math.cos(a) * 1.5, y + math.sin(a) * 1.5, 0.32), 0.17, 0.11, METAL_D)
        ball("BossChair", (0.2, 0.2, 0.2), (math.cos(a) * 1.5, y + math.sin(a) * 1.5, 0.2), BLACK)
    cyl("BossChair", 0.2, 1.3, (0, y, 1.2), METAL)
    box("BossChair", (2.9, 2.6, 0.5), (0, y, 2.0), LEATHER, bevel=0.22, seg=3)
    box("BossChair", (2.7, 0.55, 3.9), (0, y + 1.35, 4.25), LEATHER, rot=(-0.1, 0, 0), bevel=0.26, seg=3, taper=0.88)
    for z in (3.5, 4.6, 5.5):
        for x in (-0.65, 0.65):
            ball("BossChair", (0.09, 0.06, 0.09), (x, y + 1.02 + (z - 3.5) * 0.1, z), rgb("3d1512"), sub=1)
    for s in (-1, 1):
        box("BossChair", (0.5, 2.1, 0.3), (s * 1.6, y + 0.15, 3.05), LEATHER, bevel=0.14, seg=2)
        box("BossChair", (0.2, 0.2, 1.0), (s * 1.6, y + 0.5, 2.5), METAL_D)
    box("BossChair", (0.55, 0.05, 0.14), (0.4, y - 1.31, 2.05), rgb("c59a6a"), rot=(0, 0.5, 0), bevel=0)  # split leather
    # cheap moulded guest chair
    gy, col = -3.0, rgb("b4632c")
    box("GuestChair", (2.2, 2.0, 0.24), (0, gy, 1.9), col, bevel=0.1, seg=2)
    box("GuestChair", (2.1, 0.22, 1.7), (0, gy - 1.08, 3.15), col, rot=(0.14, 0, 0), bevel=0.1, seg=2, taper=0.85)
    for s in (-1, 1):
        tube("GuestChair", [(s * 1.0, gy + 0.95, 0.05), (s * 0.9, gy + 0.8, 1.8)], 0.09, METAL)
        tube("GuestChair", [(s * 1.0, gy - 1.05, 0.05), (s * 0.85, gy - 0.9, 1.8), (s * 0.75, gy - 1.05, 2.6)], 0.09, METAL)

def furniture():
    # filing cabinet, one drawer ajar, boxes on top
    box("Cabinet", (2.4, 2.2, 5.6), (-10.4, 8.6, 2.8), rgb("6d7468"), bevel=0.1)
    for i in range(4):
        pull = 0.55 if i == 2 else 0.0
        z = 0.85 + i * 1.3
        box("Cabinet", (2.1, 0.16, 1.15), (-10.4, 7.45 - pull, z), rgb("7c8476"), bevel=0.05)
        box("Cabinet", (0.75, 0.12, 0.14), (-10.4, 7.33 - pull, z + 0.2), METAL, bevel=0.04)
        box("Cabinet", (0.55, 0.03, 0.26), (-10.4, 7.35 - pull, z - 0.12), PAPER, bevel=0)
    for dx, z, s in ((-0.2, 6.15, 1.1), (0.35, 7.0, 0.65)):
        box("Cabinet", (1.7 * s, 1.5 * s, 1.1 * s), (-10.4 + dx, 8.6, z), CARD, rot=(0, 0, dx), bevel=0.05)
    # shredder with strips
    box("Shredder", (1.7, 1.2, 2.0), (-7.0, 3.6, 1.0), BLACK, bevel=0.16, seg=2)
    box("Shredder", (1.85, 1.35, 0.45), (-7.0, 3.6, 2.2), METAL_D, bevel=0.12)
    box("Shredder", (1.2, 0.12, 0.04), (-7.0, 3.6, 2.43), BLACK, bevel=0)
    for i in range(14):
        box("Shredder", (0.07, 0.025, random.uniform(.5, 1.2)), (-7.5 + i * 0.075, 2.95, 1.5), PAPER, rot=(0, random.uniform(-.25, .25), 0), bevel=0)
    # bin + crumpled paper, floor papers, coat stand with a jacket
    cyl("Bin", 0.75, 1.5, (6.2, 3.0, 0.75), METAL_D, r2=0.95, caps=False, seg=16)
    for _ in range(9):
        r = random.uniform(.2, .34)
        inside = random.random() < 0.55
        p = (6.2 + random.uniform(-.4, .4), 3 + random.uniform(-.4, .4), 1.5 + random.uniform(-.1, .25)) if inside else (6.2 + random.uniform(-1.9, 1.9), 3 + random.uniform(-1.9, 1.2), r * .8)
        ball("Bin", (r, r * .9, r * .8), p, PAPER, rot=(random.random(), random.random(), 0), sub=1)
    for _ in range(12):
        box("FloorPapers", (0.9, 1.15, 0.015), (random.uniform(-10, 10), random.uniform(-7, 8), 0.02 + random.random() * 0.02), PAPER, rot=(0, 0, random.uniform(0, 3.1)), bevel=0)
    cyl("CoatStand", 0.13, 7.2, (10.6, -7.5, 3.6), WOOD_D)
    cyl("CoatStand", 0.95, 0.2, (10.6, -7.5, 0.1), WOOD_D, seg=18)
    for i in range(4):
        a = i * math.pi / 2
        tube("CoatStand", [(10.6, -7.5, 6.8), (10.6 + math.cos(a) * .6, -7.5 + math.sin(a) * .6, 7.15)], 0.08, WOOD_D)
    box("CoatStand", (0.7, 1.7, 3.3), (10.15, -7.5, 5.0), rgb("4b4a39"), bevel=0.3, seg=2, taper=0.45)

def wall_decor():
    # cork map of the town on the back wall
    box("MapBoard", (7.4, 0.18, 5.6), (-5.5, 9.82, 6.9), WOOD_D, bevel=0.07)
    box("MapBoard", (6.8, 0.1, 5.0), (-5.5, 9.72, 6.9), CARD, bevel=0.02)
    box("MapBoard", (6.1, 0.04, 4.4), (-5.5, 9.65, 6.9), rgb("d8ccA6".lower()), bevel=0)
    for pts in ([(-8.4, 5.6), (-6.8, 6.2), (-5.2, 6.0), (-2.7, 7.0)], [(-7.6, 9.0), (-6.8, 7.6), (-6.8, 6.2), (-6.1, 4.8)], [(-8.5, 8.0), (-6.0, 8.3), (-4.4, 8.9), (-2.6, 8.6)], [(-4.4, 8.9), (-4.0, 7.0), (-4.3, 4.8)]):
        tube("MapBoard", [(x, 9.62, z) for x, z in pts], 0.045, rgb("8b7355"), seg=5)
    tube("MapBoard", [(-8.5, 9.61, 4.9), (-7.3, 9.61, 5.3), (-5.6, 9.61, 4.9), (-2.6, 9.61, 5.6)], 0.11, rgb("6d93a8"), seg=6)
    for i, (x, z) in enumerate(((-7.5, 8.3), (-5.2, 6.0), (-4.2, 7.9), (-3.3, 5.6))):
        g = "Pin%d" % (i + 1)
        cyl(g, 0.035, 0.3, (x, 9.5, z), METAL, rot=(math.pi / 2, 0, 0), bevel=0)
        ball(g, (0.22, 0.22, 0.22), (x, 9.3, z), rgb("b8322a"))
    # crooked poster (left wall), whiteboard (right wall)
    box("Poster", (0.14, 3.9, 5.2), (-11.82, 1.0, 6.8), TRIM, rot=(0.075, 0, 0), bevel=0.05)
    box("PosterFace", (0.05, 3.4, 4.7), (-11.72, 1.0, 6.8), rgb("c9a86a"), rot=(0.075, 0, 0), bevel=0)
    box("Whiteboard", (0.16, 6.4, 4.2), (11.82, 2.0, 6.7), METAL, bevel=0.06)
    box("WhiteboardFace", (0.05, 6.0, 3.8), (11.71, 2.0, 6.7), rgb("e9ece8"), bevel=0)
    box("Whiteboard", (0.4, 3.0, 0.12), (11.65, 2.0, 4.55), METAL, bevel=0.03)
    for i, col in enumerate((TIE, NIGHT, BLACK)):
        cyl("Whiteboard", 0.07, 0.6, (11.6, 1.1 + i * 0.8, 4.68), col, rot=(math.pi / 2, 0, 0))
    # wall clock reading 11:58
    cyl("Clock", 0.95, 0.22, (0.1, 9.85, 9.6), BLACK, rot=(math.pi / 2, 0, 0), seg=24, bevel=0.05)
    cyl("Clock", 0.8, 0.05, (0.1, 9.72, 9.6), PAPER, rot=(math.pi / 2, 0, 0), seg=24, bevel=0)
    for ang, ln, w in ((math.radians(-1), 0.45, 0.08), (math.radians(-12), 0.68, 0.05)):
        box("Clock", (w, 0.03, ln), (0.1 + math.sin(ang) * ln / 2, 9.68, 9.6 + math.cos(ang) * ln / 2), BLACK, rot=(0, ang, 0), bevel=0)
    # ceiling fluorescent + wall vent + cable
    box("Fixture", (5.4, 1.5, 0.35), (0, 3.5, 11.8), METAL, bevel=0.1)
    for dy in (-0.35, 0.35):
        cyl("Tube", 0.17, 4.9, (0, 3.5 + dy, 11.58), rgb("e8f4ff"), rot=(0, math.pi / 2, 0), bevel=0)
    box("Vent", (0.14, 2.4, 1.4), (11.9, 8.0, 10.2), METAL_D, bevel=0.04)
    for i in range(6):
        box("Vent", (0.12, 2.1, 0.07), (11.8, 8.0, 9.75 + i * 0.18), METAL, rot=(0, 0.5, 0), bevel=0)

# ------------------------------------------------------------------ Mr. Kessler (sits at y=5.2, faces -Y)
PIVOT = {"K_Root": (0, 5.35, 2.0), "K_Torso": (0, 5.4, 2.75), "K_Head": (0, 5.25, 5.0),
         "K_UpperL": (1.25, 5.3, 4.55), "K_UpperR": (-1.25, 5.3, 4.55),
         "K_LowerL": (1.75, 5.1, 3.4), "K_LowerR": (-1.75, 5.1, 3.4)}

def kessler():
    for s in (-1, 1):
        limb("K_Legs", (s * 0.55, 5.4, 2.55), (s * 0.75, 3.75, 2.6), 0.52, 0.4, TROUSER)
        limb("K_Legs", (s * 0.75, 3.75, 2.6), (s * 0.8, 3.7, 0.55), 0.38, 0.27, TROUSER)
        box("K_Legs", (0.62, 1.15, 0.42), (s * 0.8, 3.45, 0.27), SHOE, bevel=0.18, seg=2)
    ball("K_Legs", (1.02, 0.8, 0.6), (0, 5.4, 2.55), TROUSER)
    g = "K_Torso"
    ball(g, (1.12, 0.92, 0.95), (0, 5.25, 3.15), SHIRT)          # belly
    ball(g, (1.3, 0.82, 1.05), (0, 5.38, 4.05), SHIRT)           # chest
    limb(g, (-1.05, 5.38, 4.52), (1.05, 5.38, 4.52), 0.42, 0.42, SHIRT)
    ball(g, (1.14, 0.95, 0.2), (0, 5.27, 2.75), BLACK)           # belt
    box(g, (0.3, 0.1, 0.2), (0, 4.31, 2.77), BRASS, bevel=0.03)
    for s in (-1, 1):
        box(g, (0.62, 0.14, 0.3), (s * 0.34, 4.7, 4.93), SHIRT, rot=(0.35, s * 0.5, 0), bevel=0.05)  # collar
        tube(g, [(s * 0.72, 4.36, 2.85), (s * 0.76, 4.42, 3.8), (s * 0.72, 4.75, 4.65)], 0.065, rgb("3a3f4a"))
    box(g, (0.26, 0.16, 0.24), (0.06, 4.55, 4.62), TIE, rot=(0, 0.15, 0), bevel=0.06)   # loose knot
    box(g, (0.34, 0.09, 0.95), (0.1, 4.47, 4.02), TIE, rot=(-0.04, -0.05, 0), bevel=0.04)
    box(g, (0.44, 0.09, 0.85), (0.16, 4.33, 3.22), TIE, rot=(-0.2, -0.08, 0), bevel=0.04, taper=1.0)
    ball(g, (0.24, 0.03, 0.3), (-0.55, 4.43, 3.7), rgb("9a7448"), sub=1)   # coffee stain
    ball(g, (0.09, 0.03, 0.12), (-0.36, 4.37, 3.35), rgb("9a7448"), sub=1)
    cyl(g, 0.4, 0.5, (0, 5.3, 4.98), SKIN, bevel=0)
    h = "K_Head"
    ball(h, (0.86, 0.82, 0.95), (0, 5.25, 5.85), SKIN, sub=3)
    ball(h, (0.74, 0.62, 0.5), (0, 5.06, 5.45), SKIN, sub=3)      # jowls / chin
    for s in (-1, 1):
        ball(h, (0.14, 0.2, 0.27), (s * 0.86, 5.3, 5.78), SKIN_D)             # ears
        ball(h, (0.3, 0.42, 0.42), (s * 0.66, 5.55, 5.95), HAIR)             # side hair
        ball(h, (0.15, 0.07, 0.11), (s * 0.3, 4.49, 5.95), rgb("efe9df"))    # eyes
        ball(h, (0.062, 0.04, 0.062), (s * 0.28, 4.425, 5.93), BLACK, sub=1)
        ball(h, (0.19, 0.1, 0.07), (s * 0.3, 4.46, 6.05), rgb("c58c70"))            # heavy lids
        box(h, (0.44, 0.14, 0.12), (s * 0.32, 4.45, 6.18), rgb("6d6a63"), rot=(0, s * -0.28, 0), bevel=0.05)  # angry brows
    ball(h, (0.82, 0.62, 0.55), (0, 5.62, 6.02), HAIR)                        # back hair
    for z in (6.38, 6.52):
        tube(h, [(-0.34, 4.54 + (z - 6.38) * 0.9, z), (0, 4.5 + (z - 6.38) * 0.9, z + 0.03), (0.34, 4.54 + (z - 6.38) * 0.9, z)], 0.012, rgb("bd8468"), seg=5)   # creases
    ball(h, (0.62, 0.5, 0.34), (0, 4.98, 5.34), rgb("ab8474"), sub=3)         # stubble
    for s in (-1, 1):
        ball(h, (0.2, 0.24, 0.34), (s * 0.78, 5.12, 5.92), HAIR)              # sideburns
    for i in range(5):
        tube(h, [(-0.4 + i * 0.2, 4.85, 6.62), (-0.3 + i * 0.2, 5.4, 6.8)], 0.022, HAIR, seg=5)   # comb-over
    limb(h, (0, 4.5, 5.98), (0, 4.26, 5.64), 0.09, 0.17, rgb("c98e72"))              # nose
    for s in (-1, 1):
        ball(h, (0.22, 0.12, 0.09), (s * 0.18, 4.38, 5.43), HAIR)             # moustache
        tube(h, [(0, 4.43, 5.27), (s * 0.24, 4.47, 5.19)], 0.038, rgb("7d3d35"), seg=6)    # frown
    for s in (-1, 1):   # reading glasses low on the nose + chain
        pts = [(s * 0.3 + math.cos(i / 10 * math.tau) * 0.2, 4.27, 5.76 + math.sin(i / 10 * math.tau) * 0.11) for i in range(11)]
        tube(h, pts, 0.022, BLACK, seg=5)
        tube(h, [(s * 0.5, 4.28, 5.76), (s * 0.9, 5.2, 5.86)], 0.018, BLACK, seg=5)
        tube(h, [(s * 0.9, 5.2, 5.84), (s * 0.85, 4.95, 4.95), (s * 0.45, 4.6, 4.7)], 0.016, BRASS, seg=5)
    tube(h, [(-0.11, 4.27, 5.8), (0.11, 4.27, 5.8)], 0.022, BLACK, seg=5)
    for s, side in ((1, "L"), (-1, "R")):
        sh, el = PIVOT["K_Upper" + side], PIVOT["K_Lower" + side]
        limb("K_Upper" + side, sh, el, 0.43, 0.31, SHIRT)
        wr = Vector((s * 1.45, 3.95, 3.45))
        lg = "K_Lower" + side
        limb(lg, el, Vector(el).lerp(wr, 0.45), 0.33, 0.3, SHIRT)          # rolled sleeve
        limb(lg, Vector(el).lerp(wr, 0.45), wr, 0.23, 0.17, SKIN)
        ball(lg, (0.24, 0.3, 0.13), wr + Vector((0, -0.22, 0)), SKIN)
        for f in range(4):
            x = wr.x - 0.17 + f * 0.115
            limb(lg, (x, wr.y - 0.42, wr.z), (x, wr.y - 0.68, wr.z - 0.06), 0.062, 0.05, SKIN, seg=8)
        limb(lg, (wr.x - s * 0.19, wr.y - 0.18, wr.z), (wr.x - s * 0.3, wr.y - 0.42, wr.z - 0.04), 0.075, 0.055, SKIN, seg=8)
        if s == -1:
            cyl(lg, 0.2, 0.14, wr + Vector((0, 0.12, 0)), BRASS, rot=(math.pi / 2, 0, 0))   # watch
        else:
            box(lg, (0.3, 1.0, 0.24), wr + Vector((0, -0.3, 0.2)), BLACK, bevel=0.1, seg=2)   # handset
            for dy in (-0.72, 0.12):
                ball(lg, (0.22, 0.2, 0.22), wr + Vector((0, dy, 0.14)), BLACK)

# ------------------------------------------------------------------ build + paint + export
def finish():
    mat = bpy.data.materials.new("Paint")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    attr = nt.nodes.new("ShaderNodeVertexColor"); attr.layer_name = "Col"
    nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.8
    def lin(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    tris = {}
    for name, chunks in GROUPS.items():
        verts, faces, fcols, smooth = [], [], [], []
        for vs, fs, cs in chunks:
            base = len(verts)
            verts += vs
            for (idx, sm), c in zip(fs, cs):
                faces.append([base + i for i in idx]); smooth.append(sm); fcols.append(c)
        piv = Vector(PIVOT.get(name, (0, 0, 0)))
        me = bpy.data.meshes.new(name)
        me.from_pydata([v - piv for v in verts], [], faces)
        me.polygons.foreach_set("use_smooth", smooth)
        me.use_auto_smooth = True; me.auto_smooth_angle = math.radians(50)
        col = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
        data = []
        for p, (c, j, nz) in zip(me.polygons, fcols):
            for li in p.loop_indices:
                v = me.vertices[me.loops[li].vertex_index].co + piv
                k = j
                if v.z < 2.2: k *= 0.74 + 0.26 * max(v.z, 0) / 2.2          # floor AO
                if v.z > 9.0 and name in ("Walls", "Trim"): k *= 1 - (v.z - 9) * 0.08
                if nz > 0.9 and name not in ("Floor",) and not name.startswith("K_"): k *= 1.07   # dust on tops
                data += [lin(min(1, c[0] * k)), lin(min(1, c[1] * k)), lin(min(1, c[2] * k)), 1.0]
        col.data.foreach_set("color", data)
        me.materials.append(mat)
        ob = bpy.data.objects.new(name, me)
        ob.location = piv
        bpy.context.collection.objects.link(ob)
        tris[name] = sum(len(f) - 2 for f in faces)
    return tris

def build():
    reset(); GROUPS.clear(); random.seed(7)
    room(); window(); desk(); desk_props(); chairs(); furniture(); wall_decor(); kessler()
    return finish()

def export():
    os.makedirs(OUT, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in bpy.data.objects:
        if o.type == "MESH":
            o.select_set(True)
    path = os.path.join(OUT, "company_office.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_animations=False)
    return path, os.path.getsize(path)

tris = build()
print("objects", len(tris), "tris", sum(tris.values()), "max", max(tris.items(), key=lambda t: t[1]))

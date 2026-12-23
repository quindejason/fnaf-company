"""blender -b --python build.py -- <outdir>
Credit gear for FNAF Company: 6 flashlight skins and 6 shoulder plushies. 1 Blender unit = 1 stud. +Y is forward (Roblox -Z).
Every object is named <model>__<part>; colours and materials are set in Roblox from the part name (install.luau)."""
import bpy, bmesh, math, sys, os
from mathutils import Vector, Matrix
out = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
COL = {}
MODEL = ""

def mat(name, rgb, emit=0.0, rough=0.7, metal=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    c = [((v / 255) ** 2.2) for v in rgb] + [1]
    b.inputs["Base Color"].default_value = c
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit: b.inputs["Emission"].default_value = c; b.inputs["Emission Strength"].default_value = emit
    return m

def add(bm, part, smooth=35, sub=0):
    me = bpy.data.meshes.new("m"); bm.normal_update(); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new("tmp", me); bpy.context.scene.collection.objects.link(o)
    o["part"] = part; o["model"] = MODEL
    if sub:
        s = o.modifiers.new("s", "SUBSURF"); s.levels = sub; s.render_levels = sub
    for p in me.polygons: p.use_smooth = True
    me.use_auto_smooth = True; me.auto_smooth_angle = math.radians(smooth)
    return o

def T(loc=(0, 0, 0), rot=(0, 0, 0), sc=(1, 1, 1)):
    R = Matrix.Rotation(math.radians(rot[2]), 4, "Z") @ Matrix.Rotation(math.radians(rot[1]), 4, "Y") @ Matrix.Rotation(math.radians(rot[0]), 4, "X")
    return Matrix.Translation(loc) @ R @ Matrix.Diagonal((*sc, 1))

def bevel(bm, w, seg=2):
    if w: bmesh.ops.bevel(bm, geom=[e for e in bm.edges if e.calc_face_angle(0) > 0.6], offset=w, segments=seg, affect="EDGES", profile=0.5)

def box(part, size, loc=(0, 0, 0), rot=(0, 0, 0), bev=0.02, seg=2):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    bm.transform(Matrix.Diagonal((*size, 1))); bevel(bm, bev, seg); bm.transform(T(loc, rot)); return add(bm, part)

def ball(part, r, loc=(0, 0, 0), sc=(1, 1, 1), rot=(0, 0, 0), u=20, v=12):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=u, v_segments=v, radius=r)
    bm.transform(T(loc, rot, sc)); return add(bm, part, 80)

def lathe(part, prof, loc=(0, 0, 0), rot=(0, 0, 0), n=20, smooth=40):
    """prof: (radius, height) pairs, spun about local Z; ends are closed"""
    bm = bmesh.new(); rings = []
    for r, h in prof:
        rings.append([bm.verts.new((r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n), h)) for i in range(n)])
    for a, b in zip(rings, rings[1:]):
        for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])
    bm.transform(T(loc, rot)); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return add(bm, part, smooth)

def tube(part, pts, rad, n=10, loc=(0, 0, 0), rot=(0, 0, 0), smooth=60, closed=False):
    """rad: a number or one per point"""
    pts = [Vector(p) for p in pts]; k = len(pts)
    rs = rad if isinstance(rad, (list, tuple)) else [rad] * k
    bm = bmesh.new(); rings = []; up = None
    for i, p in enumerate(pts):
        a = pts[(i - 1) % k] if closed or i > 0 else p; b = pts[(i + 1) % k] if closed or i < k - 1 else p
        t = (b - a).normalized()
        if up is None: up = t.orthogonal().normalized()
        up = (up - t * up.dot(t)).normalized(); s = t.cross(up)
        rings.append([bm.verts.new(p + (up * math.cos(2 * math.pi * j / n) + s * math.sin(2 * math.pi * j / n)) * rs[i]) for j in range(n)])
    pairs = list(zip(rings, rings[1:])) + ([(rings[-1], rings[0])] if closed else [])
    for a, b in pairs:
        for j in range(n): bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
    if not closed: bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])
    bm.transform(T(loc, rot)); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return add(bm, part, smooth)

def ring(part, R, r, loc=(0, 0, 0), rot=(0, 0, 0), n=24, m=8):
    return tube(part, [(R * math.cos(2 * math.pi * i / n), R * math.sin(2 * math.pi * i / n), 0) for i in range(n)], r, m, loc, rot, closed=True)

def plate(part, poly, th, loc=(0, 0, 0), rot=(0, 0, 0), bev=0.015, seg=2):
    bm = bmesh.new(); f = bm.faces.new([bm.verts.new((x, y, -th / 2)) for x, y in poly])
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    bmesh.ops.translate(bm, verts=[v for v in r["geom"] if isinstance(v, bmesh.types.BMVert)], vec=(0, 0, th))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bevel(bm, bev, seg); bm.transform(T(loc, rot)); return add(bm, part)

def star(r1, r2, n=5): return [((r1 if i % 2 == 0 else r2) * math.sin(math.pi * i / n), (r1 if i % 2 == 0 else r2) * math.cos(math.pi * i / n)) for i in range(2 * n)]

FWD = (-90, 0, 0)   # local +Z -> +Y (forward)

# ------------------------------------------------------------------------------------------------ flashlights
def pizza():
    L, W = 1.02, 0.36
    pts = [(0, 0.86)] + [(W * math.sin(a), 0.86 - L * math.cos(a) * 1.0) for a in [math.radians(x) for x in (-62, -40, -20, 0, 20, 40, 62)]]
    base = [(0.03, 0.84), (-0.03, 0.84), (-0.36, -0.06), (-0.2, -0.13), (0, -0.155), (0.2, -0.13), (0.36, -0.06)]
    plate("Dough", base, 0.07, bev=0.02)
    cheese = [(0.025, 0.8), (-0.025, 0.8), (-0.12, 0.52), (-0.155, 0.50), (-0.2, 0.3), (-0.25, 0.27), (-0.32, -0.02), (0, -0.1), (0.32, -0.02), (0.26, 0.2), (0.215, 0.23), (0.16, 0.42), (0.115, 0.44)]
    plate("Cheese", cheese, 0.045, (0, 0, 0.045), bev=0.018, seg=3)
    for x, y, z, r in ((-0.10, 0.44, -0.02, 0.022), (0.2, 0.22, -0.03, 0.026), (-0.25, 0.12, -0.03, 0.024)):   # drips
        ball("Cheese", r, (x * 1.12, y, z), (1, 1, 2.2), u=10, v=8)
    tube("Crust", [(-0.375, -0.07, 0.015), (-0.3, -0.125, 0.02), (-0.16, -0.17, 0.028), (0, -0.185, 0.032), (0.16, -0.17, 0.028), (0.3, -0.125, 0.02), (0.375, -0.07, 0.015)],
         [0.045, 0.075, 0.088, 0.093, 0.086, 0.076, 0.045], 12)
    for x, y, r in ((-0.15, 0.07, 0.088), (0.13, 0.12, 0.085), (-0.02, 0.3, 0.082), (0.03, 0.53, 0.062)):
        lathe("Pepperoni", [(r * 0.9, 0), (r, 0.008), (r, 0.022), (r * 0.86, 0.028), (r * 0.75, 0.02), (0.002, 0.018)], (x, y, 0.062), n=18)
    for i, (x, y) in enumerate(((-0.27, 0.02), (0.02, 0.0), (0.24, 0.0), (-0.12, 0.22), (0.1, 0.32), (0.0, 0.42), (0.0, 0.68), (0.17, -0.03))):
        box("Basil", (0.05, 0.02, 0.012), (x, y, 0.073), (0, 0, 47 * i), 0.004, 1)
    lathe("Torch", [(0.05, -0.02), (0.062, 0), (0.062, 0.42), (0.085, 0.5), (0.085, 0.58), (0.07, 0.585)], (0, 0.24, -0.085), FWD, 18)
    lathe("TorchRing", [(0.088, 0.52), (0.092, 0.53), (0.092, 0.55), (0.088, 0.56)], (0, 0.24, -0.085), FWD, 18)

def mic():
    lathe("Grip", [(0.05, -0.42), (0.062, -0.4), (0.07, -0.1), (0.092, 0.25), (0.1, 0.3), (0.1, 0.33)], (0, 0, 0), FWD, 24)
    for y in (-0.3, -0.24, -0.18): ring("Trim", 0.066 + 0.012 * (y + 0.42), 0.007, (0, y, 0), FWD, 24, 6)
    lathe("Trim", [(0.1, 0.33), (0.135, 0.36), (0.14, 0.40), (0.125, 0.42)], (0, 0, 0), FWD, 24)
    ring("Glow", 0.132, 0.017, (0, 0.445, 0), FWD, 28, 8)
    ball("Head", 0.165, (0, 0.55, 0), (1, 1, 1), u=20, v=12)
    for i in range(6): ring("Mesh", 0.168, 0.0055, (0, 0.55, 0), (0, 90, 30 * i + 15) if False else (90, 0, 30 * i), 28, 5)
    for z in (-0.11, -0.055, 0, 0.055, 0.11): ring("Mesh", math.sqrt(0.168 ** 2 - z * z), 0.0055, (0, 0.55 + z, 0), FWD, 28, 5)
    ring("Trim", 0.169, 0.013, (0, 0.55, 0), FWD, 28, 8)
    box("Switch", (0.035, 0.09, 0.02), (0, 0.13, 0.088), (4, 0, 0), 0.007)
    plate("Trim", star(0.036, 0.016), 0.012, (0, 0.02, 0.082), (4, 0, 180), 0.003, 1)
    lathe("Grip", [(0.03, -0.5), (0.034, -0.49), (0.034, -0.42)], (0, 0, 0), FWD, 14)
    # Freddy's little top hat on the head
    lathe("Hat", [(0.1, 0), (0.105, 0.006), (0.105, 0.014), (0.066, 0.02), (0.062, 0.1), (0.066, 0.115), (0.06, 0.12)], (0, 0.52, 0.155), (-6, 0, 0), 20)
    lathe("HatBand", [(0.068, 0.02), (0.0685, 0.024), (0.067, 0.042), (0.066, 0.045)], (0, 0.52, 0.155), (-6, 0, 0), 20)

def text_mesh(part, s, size, th, loc, rot):
    cu = bpy.data.curves.new("t", "FONT"); cu.body = s; cu.size = size; cu.extrude = th / 2; cu.align_x = "CENTER"; cu.align_y = "CENTER"; cu.resolution_u = 3
    cu.offset = 0.008
    o = bpy.data.objects.new("t", cu); bpy.context.scene.collection.objects.link(o)
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005); bm.transform(T(loc, rot)); return add(bm, part, 30)

def exitsign():
    c = (0, 0.12, 0.2)
    box("Case", (0.86, 0.15, 0.4), c, bev=0.03, seg=3)
    for s in (-1, 1):
        box("Face", (0.76, 0.012, 0.3), (0, 0.12 + s * 0.077, 0.2), bev=0.004, seg=1)
    text_mesh("Glow", "EXIT", 0.3, 0.02, (-0.045, 0.033, 0.2), (90, 0, 0))
    text_mesh("Glow", "EXIT", 0.3, 0.02, (0.045, 0.207, 0.2), (90, 0, 180))
    arrow = [(0.05, 0), (-0.02, 0.065), (-0.02, 0.025), (-0.05, 0.025), (-0.05, -0.025), (-0.02, -0.025), (-0.02, -0.065)]
    plate("Glow", arrow, 0.02, (0.325, 0.033, 0.2), (90, 0, 0), 0)
    plate("Glow", arrow, 0.02, (-0.325, 0.207, 0.2), (90, 0, 180), 0)
    for x in (-0.38, 0.38):
        for z in (0.045, 0.355):
            lathe("Metal", [(0.016, 0), (0.016, 0.006), (0.01, 0.012)], (x, 0.045, z), (90, 0, 0), 10)
    lathe("Metal", [(0.05, 0), (0.05, 0.03), (0.032, 0.05), (0.032, 0.12)], (0, 0.12, -0.12), (0, 0, 0), 16)
    lathe("Grip", [(0.045, -0.46), (0.056, -0.445), (0.05, -0.38), (0.054, -0.32), (0.05, -0.26), (0.054, -0.2), (0.05, -0.14), (0.056, -0.11), (0.045, -0.1)], (0, 0.12, 0), (0, 0, 0), 18)
    for x, a in ((-0.2, 14), (0.2, -14)):   # twin emergency lamps on top
        lathe("Metal", [(0.02, 0), (0.02, 0.05)], (x, 0.12, 0.395), (0, 0, 0), 10)
        lathe("Case", [(0.045, -0.07), (0.07, -0.03), (0.08, 0.05), (0.075, 0.055)], (x, 0.12, 0.475), (-90, 0, a), 18)
        lathe("Lamp", [(0.068, 0), (0.06, 0.012), (0.002, 0.02)], (x - math.sin(math.radians(a)) * 0.05, 0.12 + 0.05, 0.475), (-90, 0, a), 18)
    tube("Wire", [(0.3, 0.12, 0.0), (0.33, 0.1, -0.08), (0.22, 0.08, -0.2), (0.08, 0.07, -0.22), (0.05, 0.09, -0.16)], 0.012, 8)

def hook():
    lathe("Cuff", [(0.125, -0.32), (0.14, -0.3), (0.13, -0.05), (0.15, 0.06), (0.158, 0.1), (0.14, 0.11)], (0, 0, 0), FWD, 24)
    for y in (-0.27, 0.05): ring("Brass", 0.138 if y < 0 else 0.153, 0.013, (0, y, 0), FWD, 28, 8)
    lathe("Brass", [(0.11, 0.1), (0.12, 0.11), (0.09, 0.15), (0.05, 0.17), (0.045, 0.22), (0.052, 0.23), (0.052, 0.26), (0.04, 0.27)], (0, 0, 0), FWD, 20)
    p, r = [], []
    p += [(0, 0.24, 0), (0, 0.34, 0), (0, 0.42, 0)]; r += [0.036, 0.036, 0.036]
    for i in range(1, 15):
        a = math.radians(-90 + i * 17.5)
        p.append((0, 0.42 + 0.19 * math.cos(a) * 1.0 + 0.0, 0.19 + 0.19 * math.sin(a))); r.append(0.036 * (1 - (i / 14) ** 2 * 0.93))
    tube("Steel", p, r, 12)
    for i in range(8):
        a = 2 * math.pi * i / 8; ball("Brass", 0.012, (0.137 * math.cos(a), -0.16, 0.137 * math.sin(a)), u=8, v=6)
    # patches of fur stitching and the tiny lantern on the hook's inside
    y, z = 0.6, 0.02
    ring("Brass", 0.028, 0.006, (0, y, z - 0.012), (0, 90, 0), 16, 6)
    lathe("Lantern", [(0.012, 0), (0.05, -0.02), (0.062, -0.04), (0.055, -0.045)], (0, y, z - 0.035), n=14)
    lathe("Glow", [(0.045, -0.045), (0.052, -0.08), (0.052, -0.13), (0.045, -0.16)], (0, y, z - 0.035), n=14)
    lathe("Lantern", [(0.05, -0.16), (0.062, -0.165), (0.062, -0.185), (0.04, -0.195)], (0, y, z - 0.035), n=14)
    for i in range(4):
        a = math.pi / 4 + math.pi / 2 * i; tube("Lantern", [(0.056 * math.cos(a), y + 0.056 * math.sin(a), z - 0.075), (0.056 * math.cos(a), y + 0.056 * math.sin(a), z - 0.2)], 0.006, 6)

def musicbox():
    box("Box", (0.5, 0.46, 0.36), (0, 0.05, 0.02), bev=0.018)
    for x in (-0.1875, -0.0625, 0.0625, 0.1875):
        if x in (-0.1875, 0.0625): box("Stripe", (0.115, 0.476, 0.3), (x, 0.05, 0.02), bev=0.004, seg=1)
    for z in (-0.15, 0.19): box("Trim", (0.54, 0.5, 0.045), (0, 0.05, z), bev=0.014)
    for x in (-0.255, 0.255):
        for y in (-0.185, 0.285): box("Trim", (0.05, 0.05, 0.33), (x, y, 0.02), bev=0.014)
    box("Box", (0.52, 0.035, 0.44), (0, -0.23, 0.4), (14, 0, 0), 0.014)      # open lid (hinged at the back, toward the player)
    box("Trim", (0.56, 0.028, 0.48), (0, -0.248, 0.402), (14, 0, 0), 0.012)
    plate("Star", star(0.12, 0.052), 0.02, (0, -0.268, 0.40), (104, 0, 0), 0.005, 1)
    lathe("Star", [(0.012, 0), (0.012, 0.13)], (0.27, 0.05, 0.05), (0, 90, 0), 10)      # crank
    tube("Star", [(0.39, 0.05, 0.05), (0.39, 0.05, -0.09)], 0.012, 8)
    lathe("Knob", [(0.02, 0), (0.028, 0.01), (0.028, 0.07), (0.018, 0.08)], (0.39, 0.05, -0.09), (0, 90, 0), 12)
    pts = [(0.13 * math.cos(t) * (1 - 0.15 * t / 18), 0.05 + 0.13 * math.sin(t) * (1 - 0.15 * t / 18), 0.215 + t * 0.0125) for t in [i * 0.45 for i in range(41)]]
    tube("Spring", pts, 0.013, 6)
    # the puppet's head on the spring
    ball("Mask", 0.135, (0, 0.05, 0.54), (1, 0.86, 1.06))
    for s in (-1, 1):
        ball("Dark", 0.034, (s * 0.05, -0.055, 0.565), (1, 0.45, 1.25), u=12, v=8)
        ball("Glow", 0.011, (s * 0.05, -0.071, 0.565), u=8, v=6)
        box("Stripe", (0.016, 0.012, 0.075), (s * 0.052, -0.066, 0.49), (-14, 0, 0), 0.004, 1)
        ball("Cheek", 0.023, (s * 0.092, -0.035, 0.515), (1, 0.4, 1), (0, 0, s * 38), 10, 6)
    tube("Dark", [(-0.052, -0.052, 0.492), (-0.025, -0.063, 0.474), (0, -0.066, 0.468), (0.025, -0.063, 0.474), (0.052, -0.052, 0.492)], 0.007, 6)
    lathe("Trim", [(0.115, 0.265), (0.12, 0.27), (0.12, 0.295), (0.1, 0.3)], (0, 0, 0), FWD, 24)
    lathe("Grip", [(0.045, -0.42), (0.055, -0.405), (0.05, -0.33), (0.055, -0.25), (0.05, -0.2)], (0, 0.03, 0.03), (0, 0, 0), 16)

def endohand():
    lathe("Steel", [(0.07, -0.42), (0.085, -0.4), (0.085, -0.34), (0.07, -0.32)], (0, 0, 0), FWD, 20)
    for x in (-0.042, 0.042): tube("Rod", [(x, -0.33, 0), (x, 0.02, 0)], 0.022, 10)
    tube("Piston", [(0, -0.33, 0.045), (0, -0.14, 0.045)], 0.026, 10); tube("Rod", [(0, -0.15, 0.045), (0, 0.03, 0.03)], 0.013, 8)
    for k, x in enumerate((-0.07, 0.075)):
        tube("WireA" if k == 0 else "WireB", [(x, -0.34, 0.02), (x * 1.3, -0.22, 0.05), (x * 0.8, -0.1, 0.055), (x * 0.9, 0.03, 0.03)], 0.011, 8)
    lathe("Steel", [(0.05, -0.02), (0.075, 0), (0.075, 0.035), (0.05, 0.055)], (0, 0.0, 0), FWD, 18)
    box("Steel", (0.25, 0.2, 0.075), (0, 0.15, 0), bev=0.028, seg=3)
    box("Dark", (0.15, 0.1, 0.02), (0, 0.15, 0.036), bev=0.006)
    for x in (-0.045, 0, 0.045): lathe("Rod", [(0.011, 0), (0.011, 0.01), (0.006, 0.014)], (x, 0.15, 0.044), n=8)
    def finger(base, side, curl, ln, r=0.03):
        p = Vector(base); a = math.radians(6); yaw = math.radians(side)
        for i, l in enumerate(ln):
            d = Vector((math.sin(yaw) * math.cos(a), math.cos(yaw) * math.cos(a), math.sin(a)))
            ball("Rod", r * 1.06, p, u=12, v=8)
            q = p + d * l; tube("Steel", [p + d * r * 0.7, p + d * l * 0.5, q - d * r * 0.55], [r * 0.72, r * 0.95, r * 0.7], 10); p = q; a += math.radians(curl); r *= 0.9
        ball("Steel", r * 1.0, p, u=12, v=8)
    for x, s in ((-0.095, 16), (0, 0), (0.095, -16)): finger((x, 0.25, 0.0), -s, 26, (0.14, 0.13, 0.1))
    finger((-0.135, 0.12, 0.0), -52, 30, (0.13, 0.11), 0.032)
    ball("Glow", 0.1, (0, 0.42, 0.13), u=18, v=12)
    lathe("Rod", [(0.05, -0.035), (0.055, -0.03), (0.055, 0.0), (0.045, 0.01)], (0, 0.36, 0.055), (-40, 0, 0), 16)
    tube("WireB", [(0, 0.34, 0.03), (0.02, 0.28, 0.07), (0, 0.2, 0.05)], 0.01, 8)

# ------------------------------------------------------------------------------------------------ shoulder plushies (sit at z = 0, face +Y)
def seam(pts, r=0.0055): tube("Stitch", pts, r, 5)
def plush_base(ear=None, tummy=True, limb=1.0):
    ball("Fur", 0.2, (0, 0, 0.2), (1.0, 0.9, 1.08))
    if tummy: ball("Light", 0.15, (0, 0.062, 0.195), (0.95, 0.9, 1.08))
    ball("Fur", 0.215, (0, 0.02, 0.53), (1.08, 0.95, 0.95))
    for s in (-1, 1):
        ball("Fur", 0.082, (s * 0.13, 0.17, 0.082), (0.95, 1.75 * limb, 0.95), (0, 0, -s * 16))
        ball("Light", 0.07, (s * 0.168, 0.30 * limb, 0.09), (0.95, 0.42, 1), (0, 0, -s * 16), 14, 8)
        ball("Fur", 0.064, (s * 0.205, 0.045, 0.26), (0.95, 1.0, 1.95), (24, -s * 34, 0), 14, 10)
    seam([(0, 0.02 + 0.2 * math.cos(a) * 1.015, 0.53 + 0.2045 * math.sin(a) * 1.0) for a in [math.radians(x) for x in range(35, 150, 12)]])
def eyes(col="Eye", x=0.082, z=0.575, y=0.205, r=0.03, shine=True):
    for s in (-1, 1):
        ball(col, r, (s * x, y, z), (1, 0.6, 1.15), (0, 0, -s * 14), 14, 10)
        if shine: ball("Shine", r * 0.3, (s * x + 0.008, y + r * 0.56, z + 0.012), u=8, v=6)
def bow(y, z, w=0.11):
    for s in (-1, 1): plate("Bow", [(0, 0.02), (s * w, 0.055), (s * w * 1.05, 0), (s * w, -0.055), (0, -0.02)], 0.05, (0, y, z), (90, 0, 0), 0.016)
    ball("Bow", 0.03, (0, y + 0.012, z), (1, 0.9, 1), u=12, v=8)
def round_ears():
    for s in (-1, 1):
        ball("Fur", 0.076, (s * 0.18, 0.0, 0.705), (1, 0.55, 1), (0, s * 34, 0), 16, 10)
        ball("Light", 0.05, (s * 0.185, 0.026, 0.71), (1, 0.45, 1), (0, s * 34, 0), 14, 8)
def muzzle(sc=(1.2, 0.85, 0.85), nose="Nose"):
    ball("Light", 0.1, (0, 0.19, 0.485), sc)
    ball(nose, 0.034, (0, 0.268, 0.525), (1.25, 0.75, 0.85), u=14, v=8)
    seam([(0, 0.274, 0.497), (0, 0.277, 0.475), (0, 0.268, 0.45)], 0.006)
    seam([(-0.055, 0.25, 0.462), (-0.03, 0.264, 0.448), (0, 0.268, 0.45), (0.03, 0.264, 0.448), (0.055, 0.25, 0.462)], 0.006)
def tophat(z=0.715, r=0.072):
    lathe("Hat", [(r * 1.65, 0), (r * 1.72, 0.008), (r * 1.68, 0.018), (r * 1.02, 0.024), (r * 0.95, 0.15), (r * 1.05, 0.165), (r * 0.98, 0.172)], (0.0, 0.0, z), (4, 0, 0), 22)
    lathe("Band", [(r * 1.05, 0.024), (r * 1.07, 0.03), (r * 1.05, 0.052), (r * 1.0, 0.056)], (0, 0, z), (4, 0, 0), 22)

def pal_bear(): plush_base(); eyes(); round_ears(); muzzle(); tophat(); bow(0.185, 0.36); [ball("Eye", 0.013, (0, 0.196, z), (1, 0.6, 1), u=8, v=6) for z in (0.24, 0.17)]
def pal_shadow(): 
    plush_base(); eyes("Glow", r=0.027, shine=False); round_ears(); tophat(); bow(0.185, 0.36)
    ball("Light", 0.1, (0, 0.19, 0.485), (1.25, 0.85, 0.85)); ball("Nose", 0.03, (0, 0.27, 0.53), (1.25, 0.75, 0.85), u=12, v=8)
    for i in range(-3, 4): box("Glow", (0.021, 0.014, 0.03), (i * 0.026, 0.272 - abs(i) * 0.0065, 0.462 + abs(i) * 0.005), (0, 0, -i * 6), 0.005, 1)
def pal_bunny():
    plush_base(); eyes(); muzzle((1.15, 0.8, 0.8))
    for s in (-1, 1):
        top = [(s * 0.075, 0, 0.7), (s * 0.095, 0, 0.8), (s * 0.115, 0, 0.92), (s * 0.13, 0, 1.03)] if s < 0 else [(0.075, 0, 0.7), (0.1, 0, 0.8), (0.14, 0.01, 0.9), (0.2, 0.04, 0.935), (0.265, 0.075, 0.885)]
        tube("Fur", top, [0.042, 0.06, 0.062, 0.03] if s < 0 else [0.042, 0.058, 0.058, 0.055, 0.028], 12)
        tube("Light", [(p[0], p[1] + 0.036, p[2] + (0.012 if s > 0 and i > 2 else 0)) for i, p in enumerate(top[:-1])], [0.022, 0.034, 0.034] if s < 0 else [0.022, 0.032, 0.032, 0.026], 10)
    for s in (-1, 1): box("Shine", (0.026, 0.014, 0.036), (s * 0.0145, 0.258, 0.428), (0, 0, 0), 0.005, 1)
    bow(0.185, 0.36, 0.12)
def pal_chick():
    plush_base(tummy=False); eyes(z=0.59)
    lathe("Beak", [(0.075, 0), (0.07, 0.03), (0.04, 0.085), (0.008, 0.115)], (0, 0.195, 0.505), (-84, 0, 0), 16)
    lathe("Beak", [(0.06, 0), (0.05, 0.03), (0.02, 0.07), (0.006, 0.08)], (0, 0.19, 0.468), (-102, 0, 0), 14)
    plate("Bib", [(-0.15, 0.1), (0.15, 0.1), (0.145, 0.0), (0.09, -0.09), (0, -0.125), (-0.09, -0.09), (-0.145, 0.0)], 0.02, (0, 0.196, 0.265), (82, 0, 0), 0.006)
    for i, c in enumerate(((-0.075, "BibA"), (0, "BibB"), (0.075, "BibA"))): ball(c[1], 0.02, (c[0], 0.212, 0.31 - (0.012 if i == 1 else 0)), (1, 0.35, 1), u=10, v=6)
    text_mesh("Nose", "YUM!", 0.082, 0.012, (0, 0.208, 0.24), (82, 0, 180))
    for a, l in ((-26, 0.12), (0, 0.16), (26, 0.12)): 
        t = math.radians(a); tube("Fur", [(0, 0, 0.7), (math.sin(t) * l * 0.55, -0.01, 0.7 + math.cos(t) * l * 0.55), (math.sin(t) * l * 1.2, -0.035, 0.7 + math.cos(t) * l)], [0.03, 0.026, 0.008], 10)
def pal_fox():
    plush_base(); 
    ball("Eye", 0.03, (-0.082, 0.205, 0.585), (1, 0.6, 1.15), (0, 0, 14), 14, 10); ball("Shine", 0.009, (-0.076, 0.223, 0.597), u=8, v=6)
    ball("Patch", 0.052, (0.082, 0.193, 0.585), (1, 0.5, 1.05), (0, 0, -16), 14, 10)
    tube("Patch", [(0.23 * math.sin(a) * 1.02, 0.02 + 0.203 * math.cos(a) * 1.02, 0.6 + 0.075 * math.cos(a - 0.4) ) for a in [math.radians(x) for x in range(0, 360, 24)]], 0.008, 6, closed=True)
    tube("Light", [(0, 0.14, 0.485), (0, 0.24, 0.48), (0, 0.33, 0.475), (0, 0.365, 0.475)], [0.095, 0.082, 0.05, 0.02], 16)
    ball("Nose", 0.03, (0, 0.362, 0.497), (1.2, 0.9, 0.85), u=12, v=8)
    seam([(-0.055, 0.29, 0.445), (0, 0.35, 0.437), (0.055, 0.29, 0.445)], 0.006)
    for s in (-1, 1):
        lathe("Fur", [(0.075, 0), (0.07, 0.03), (0.045, 0.11), (0.008, 0.185)], (s * 0.125, 0, 0.675), (0, s * 20, 0), 14)
        lathe("Light", [(0.045, 0), (0.042, 0.03), (0.025, 0.085), (0.005, 0.13)], (s * 0.13, 0.035, 0.69), (0, s * 20, 0), 12)
    lathe("Steel", [(0.045, 0), (0.05, 0.01), (0.05, 0.04), (0.03, 0.05)], (0.268, 0.13, 0.165), (110, 0, -20), 14)
    p = [(0.272, 0.17, 0.155)] + [(0.275, 0.215 + 0.045 * math.cos(math.radians(a)), 0.19 + 0.045 * math.sin(math.radians(a))) for a in range(-110, 130, 24)]
    tube("Steel", p, [0.013] * (len(p) - 1) + [0.004], 8)
    tube("Fur", [(0, -0.15, 0.08), (0.06, -0.26, 0.1), (0.16, -0.32, 0.18), (0.2, -0.3, 0.27)], [0.04, 0.07, 0.075, 0.045], 12)
    ball("Light", 0.05, (0.21, -0.292, 0.3), (0.85, 0.85, 1.25), (0, 20, 0), 12, 8)
def pal_puppet():
    ball("Fur", 0.13, (0, 0, 0.22), (0.95, 0.8, 1.75))
    ball("Mask", 0.2, (0, 0.02, 0.57), (1.02, 0.88, 1.06))
    for s in (-1, 1):
        ball("Fur", 0.056, (s * 0.075, 0.186, 0.6), (0.95, 0.4, 1.2), (0, 0, -s * 14), 16, 10); ball("Glow", 0.014, (s * 0.078, 0.207, 0.6), u=10, v=6)
        box("Tear", (0.026, 0.014, 0.12), (s * 0.077, 0.183, 0.47), (12, 0, -s * 16), 0.006, 1)
        ball("Cheek", 0.034, (s * 0.142, 0.14, 0.52), (1, 0.35, 1), (0, 0, -s * 44), 12, 8)
        tube("Fur", [(s * 0.1, 0.0, 0.38), (s * 0.23, 0.03, 0.27), (s * 0.24, 0.13, 0.1), (s * 0.19, 0.2, 0.05)], [0.036, 0.034, 0.032, 0.036], 10)
        tube("Fur", [(s * 0.07, 0.0, 0.07), (s * 0.12, 0.17, 0.1), (s * 0.13, 0.29, 0.06)], [0.05, 0.045, 0.04], 10)
        ball("Mask", 0.048, (s * 0.132, 0.33, 0.066), (0.95, 0.8, 1.25), u=12, v=8)
        for k in range(3): ring("Mask", 0.0355, 0.006, (s * (0.236 + 0.003 * k), 0.07 + 0.03 * k, 0.2 - 0.05 * k), (28, 0, 0), 14, 5)
    tube("Fur", [(-0.075, 0.18, 0.465), (-0.04, 0.198, 0.442), (0, 0.203, 0.435), (0.04, 0.198, 0.442), (0.075, 0.18, 0.465)], [0.004, 0.012, 0.016, 0.012, 0.004], 8)
    for z in (0.33, 0.26, 0.19): ball("Mask", 0.022, (0, 0.102 if z > 0.2 else 0.106, z), (1, 0.55, 1), u=12, v=8)

MODELS = dict(pizza=pizza, mic=mic, exit=exitsign, hook=hook, musicbox=musicbox, endohand=endohand,
              bear=pal_bear, bunny=pal_bunny, chick=pal_chick, fox=pal_fox, puppet=pal_puppet, shadow=pal_shadow)
C = dict(
    pizza=dict(Dough=(214,164,96), Cheese=(247,196,76), Crust=(178,112,52), Pepperoni=(232,58,36), Basil=(66,120,52), Torch=(34,34,38), TorchRing=(200,150,60)),
    mic=dict(Grip=(26,26,30), Trim=(214,166,66), Glow=(255,226,160), Head=(70,72,78), Mesh=(190,194,200), Switch=(190,40,36), Hat=(20,20,24), HatBand=(170,34,34)),
    exit=dict(Case=(58,62,60), Face=(18,24,20), Glow=(90,255,130), Metal=(130,134,136), Grip=(30,30,34), Lamp=(255,244,214), Wire=(150,30,30)),
    hook=dict(Cuff=(134,38,30), Brass=(204,156,66), Steel=(178,184,192), Lantern=(54,46,40), Glow=(255,196,96)),
    musicbox=dict(Box=(92,58,140), Stripe=(232,226,240), Trim=(56,34,86), Star=(230,184,70), Knob=(190,44,60), Spring=(170,174,182), Mask=(240,238,232), Dark=(18,16,20), Cheek=(206,60,66), Glow=(255,240,200), Grip=(40,30,48)),
    endohand=dict(Steel=(150,154,160), Rod=(92,96,104), Piston=(196,154,70), WireA=(190,44,38), WireB=(52,110,190), Dark=(34,36,40), Glow=(255,214,140)),
    bear=dict(Fur=(126,78,42), Light=(196,148,96), Stitch=(60,36,20), Eye=(16,14,14), Shine=(255,255,255), Nose=(20,16,16), Hat=(22,22,26), Band=(120,26,30), Bow=(24,24,28)),
    bunny=dict(Fur=(94,104,178), Light=(178,184,226), Stitch=(48,52,98), Eye=(16,14,14), Shine=(255,255,255), Nose=(24,20,28), Bow=(188,36,44)),
    chick=dict(Fur=(240,198,60), Light=(250,222,120), Stitch=(150,112,24), Eye=(16,14,14), Shine=(255,255,255), Beak=(232,122,36), Bib=(246,242,234), BibA=(196,52,120), BibB=(70,140,200), Nose=(150,60,170)),
    fox=dict(Fur=(172,54,36), Light=(236,204,166), Stitch=(86,24,18), Eye=(16,14,14), Shine=(255,255,255), Nose=(20,16,16), Patch=(20,18,20), Steel=(180,184,192)),
    puppet=dict(Fur=(24,22,26), Mask=(240,238,232), Glow=(255,255,255), Tear=(124,72,190), Cheek=(208,56,62)),
    shadow=dict(Fur=(34,24,48), Light=(58,42,80), Stitch=(14,10,22), Glow=(255,255,255), Nose=(12,10,16), Hat=(16,12,22), Band=(92,60,140), Bow=(92,60,140)))
stats = []
allobj = []
for name, fn in MODELS.items():
    MODEL = name; fn()
    parts = {}
    for o in [o for o in bpy.context.scene.objects if o.get("model") == name and o.name.startswith("tmp")]: parts.setdefault(o["part"], []).append(o)
    n = 0
    for part, obs in parts.items():
        bpy.ops.object.select_all(action="DESELECT")
        for o in obs: o.select_set(True)
        bpy.context.view_layer.objects.active = obs[0]
        if len(obs) > 1: bpy.ops.object.join()
        o = obs[0]; o.name = f"{name}__{part}"; o.data.name = o.name
        tm = o.modifiers.new("t", "TRIANGULATE"); bpy.ops.object.modifier_apply(modifier="t")
        glow = part in ("Glow", "Lamp") or (name == "pizza" and part == "Pepperoni")
        o.data.materials.clear(); o.data.materials.append(mat(o.name, C[name][part], 2.2 if glow else 0, 0.35 if part in ("Steel", "Rod", "Brass", "Mesh", "Trim", "Piston") else 0.8, 0.8 if part in ("Steel", "Rod", "Brass", "Mesh", "Piston") else 0))
        bpy.ops.object.origin_set(type="ORIGIN_GEOMETRY", center="BOUNDS")
        n += len(o.data.polygons); allobj.append(o)
    stats.append((name, n, sorted(parts)))
for s in stats: print("STAT", s)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, "credit_gear.blend"))
bpy.ops.object.select_all(action="DESELECT")
for o in allobj: o.select_set(True)
bpy.ops.export_scene.fbx(filepath=os.path.join(out, "credit_gear.fbx"), use_selection=True, global_scale=0.01, axis_forward="-Z", axis_up="Y", mesh_smooth_type="FACE", use_mesh_modifiers=True, add_leaf_bones=False, bake_anim=False)
# preview sheets
sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 24; sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = 1500, 700
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.06, 0.065, 0.08, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 1
def light(loc, e, s, c=(1, 1, 1)):
    l = bpy.data.lights.new("l", "AREA"); l.energy = e; l.size = s; l.color = c; o = bpy.data.objects.new("l", l); sc.collection.objects.link(o); o.location = loc; o.rotation_euler = (Vector((0, 0, 0.3)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
light((3, -5, 5), 420, 3, (1, .95, .88)); light((-5, -3, 3), 160, 4, (.7, .8, 1)); light((0, 5, 4), 160, 3)
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 60
def sheet(names, rotz, file, gap=1.15, tilt=0):
    for o in allobj:
        nm = o.name.split("__")[0]; o.hide_render = nm not in names
    home = {o: o.matrix_world.copy() for o in allobj}
    for i, nm in enumerate(names):
        M = Matrix.Translation(((i - (len(names) - 1) / 2) * gap, 0, 0)) @ Matrix.Rotation(math.radians(rotz), 4, "Z") @ Matrix.Rotation(math.radians(tilt), 4, "X")
        for o in allobj:
            if o.name.startswith(nm + "__"): o.matrix_world = M @ home[o]
    cam.location = (0, -11.5, 2.6); cam.rotation_euler = (Vector((0, 0, 0.32)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(out, file); bpy.ops.render.render(write_still=True)
    for o in allobj: o.matrix_world = home[o]
f6 = ["pizza", "mic", "exit", "hook", "musicbox", "endohand"]; p6 = ["bear", "bunny", "chick", "fox", "puppet", "shadow"]
sheet(f6, -35, "flash_back.png", tilt=12); sheet(f6, -90, "flash_side.png"); sheet(p6, 205, "pals.png", 1.05)
# the file Roblox gets (1 unit = 1 stud)
for o in allobj: o.hide_render = False
bpy.ops.object.select_all(action="DESELECT")
for o in allobj: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(out, "credit_gear.glb"), use_selection=True, export_apply=True)

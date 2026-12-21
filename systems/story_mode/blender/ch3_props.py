# Chapter 3 "Fazbear's Fright" props. Hand-painted stylised low poly: bevelled, per-piece tint, grime near the floor,
# dust on tops, slightly crooked knobs and boards. Z-up, front = -Y, 1 unit = 1 stud. One MeshPart per prop.
# Run in Blender: exec(open(path).read()); build_all() ; exports GLBs to ../export/
import bpy, bmesh, math, random, os
from mathutils import Vector, Matrix, Euler

OUT = os.path.join(os.environ.get("FNAF_REPO", os.path.join(os.path.expanduser("~"), "Documents", "RobloxPC", "fnaf-company")), "systems", "story_mode", "export")  # set FNAF_REPO to your clone

def rgb(h):
    return tuple(int(h[i:i+2], 16) / 255 for i in (0, 2, 4))

WOOD = [rgb("7a4f2c"), rgb("6d4526"), rgb("855a33")]
WOOD_D, WOOD_L = rgb("47301c"), rgb("9c7045")
METAL, METAL_D, CHROME = rgb("7d848c"), rgb("3c4046"), rgb("b9c0c8")
BLACK, IVORY, PAPER = rgb("1d1e22"), rgb("d9d0b6"), rgb("e8e0c8")
RED, RED_D, BRASS, BRASS_L = rgb("b5302a"), rgb("7e1f1c"), rgb("b8892f"), rgb("e3bd5e")
OLIVE, OLIVE_D = rgb("5a6140"), rgb("3f452c")
PURPLE, PURPLE_D, TEAL, ORANGE = rgb("4d2c6e"), rgb("2f1a46"), rgb("1f7e7a"), rgb("d4762a")
CLOTH, CLOTH_D = rgb("586347"), rgb("414a34")
FUR, FUR_D, BLUEFUR, YELLOWFUR = rgb("7a4a2a"), rgb("5b341d"), rgb("47538f"), rgb("c99a35")

parts = []  # (verts, faces, color, tint)

def add(bm, color, smooth=False, jitter=0.06):
    bm.normal_update(); bm.verts.index_update()
    verts = [v.co.copy() for v in bm.verts]
    faces = [([v.index for v in f.verts], smooth, f.normal.z) for f in bm.faces]
    parts.append((verts, faces, color, 1 + random.uniform(-jitter, jitter)))
    bm.free()

def M(loc, rot=(0, 0, 0)):
    return Matrix.Translation(loc) @ Euler(rot, "XYZ").to_matrix().to_4x4()

def box(size, loc, color, rot=(0, 0, 0), bevel=0.04, jitter=0.06, base=None):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts:
        v.co.x *= size[0]; v.co.y *= size[1]; v.co.z *= size[2]
    b = min(bevel, min(size) * 0.4)
    if b > 0.004:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=b, segments=1, profile=0.5, affect="EDGES")
    m = M(loc, rot)
    if base is not None:
        m = base @ m
    bmesh.ops.transform(bm, matrix=m, verts=bm.verts)
    add(bm, color, jitter=jitter)

def rod(a, b, r1, r2, color, seg=10, caps=True, smooth=True, base=None):
    a, b = Vector(a), Vector(b)
    if base is not None:
        a, b = base @ a, base @ b
    d = b - a
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=caps, segments=seg, radius1=r1, radius2=r2, depth=d.length)
    rot = Vector((0, 0, 1)).rotation_difference(d.normalized()).to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation((a + b) / 2) @ rot, verts=bm.verts)
    add(bm, color, smooth=smooth, jitter=0.03)

def ball(radii, loc, color, sub=2, rot=(0, 0, 0), base=None):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
    for v in bm.verts:
        v.co.x *= radii[0]; v.co.y *= radii[1]; v.co.z *= radii[2]
    m = M(loc, rot)
    if base is not None:
        m = base @ m
    bmesh.ops.transform(bm, matrix=m, verts=bm.verts)
    add(bm, color, smooth=True, jitter=0.03)

def ring(center, r, tube, color, axis="Y", seg=20):
    pts = []
    for i in range(seg + 1):
        a = i / seg * math.tau
        c, s = math.cos(a) * r, math.sin(a) * r
        off = (c, 0, s) if axis == "Y" else ((c, s, 0) if axis == "Z" else (0, c, s))
        pts.append(Vector(center) + Vector(off))
    for i in range(seg):
        rod(pts[i], pts[i + 1], tube, tube, color, seg=6, caps=False)

def lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

def finish(name, grime=True):
    for o in list(bpy.data.objects):
        if o.name == name:
            bpy.data.objects.remove(o, do_unlink=True)
    verts, faces, smooth, info = [], [], [], []
    for vs, fs, color, tint in parts:
        base = len(verts)
        verts += vs
        for idx, sm, nz in fs:
            faces.append([base + i for i in idx]); smooth.append(sm); info.append((color, tint, nz))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.polygons.foreach_set("use_smooth", smooth)
    if hasattr(me, "use_auto_smooth"):
        me.use_auto_smooth = True; me.auto_smooth_angle = math.radians(45)
    zmin = min(v.z for v in verts)
    col = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    data = []
    for p, (c, j, nz) in zip(me.polygons, info):
        for li in p.loop_indices:
            v = me.vertices[me.loops[li].vertex_index].co
            k = j
            h = v.z - zmin
            if grime and h < 1.2: k *= 0.68 + 0.32 * h / 1.2
            if nz > 0.9: k *= 1.09
            elif nz < -0.5: k *= 0.82
            data += [lin(min(1, c[0] * k)), lin(min(1, c[1] * k)), lin(min(1, c[2] * k)), 1.0]
    col.data.foreach_set("color", data)
    mat = bpy.data.materials.new(name + "Paint")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    attr = nt.nodes.new("ShaderNodeVertexColor"); attr.layer_name = "Col"
    nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.75
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    return ob

def start(seed):
    parts.clear(); random.seed(seed)

# ---------------------------------------------------------------- walkie (shared by desk and crate)
def walkie(at, rz=0.0, s=1.0, lean=0.0):
    b = M(at, (lean, 0, rz))
    def bx(size, loc, color, **kw):
        box(tuple(x * s for x in size), tuple(x * s for x in loc), color, base=b, **kw)
    bx((0.62, 0.34, 1.05), (0, 0, 0.525), OLIVE, bevel=0.08)
    bx((0.66, 0.38, 0.16), (0, 0, 0.1), OLIVE_D, bevel=0.05)
    bx((0.5, 0.03, 0.42), (0, -0.175, 0.36), BLACK, bevel=0.02)
    for i in range(5):
        bx((0.4, 0.03, 0.03), (0, -0.195, 0.2 + i * 0.08), METAL, bevel=0.008)
    bx((0.34, 0.03, 0.16), (-0.03, -0.175, 0.76), METAL_D, bevel=0.01)        # little screen
    bx((0.06, 0.05, 0.06), (0.22, -0.175, 0.76), RED, bevel=0.012)             # call light
    rod((-0.19 * s, 0, 1.05 * s), (-0.19 * s, 0, 1.85 * s), 0.05 * s, 0.035 * s, BLACK, seg=8, base=b)
    ball((0.06 * s,) * 3, (-0.19 * s, 0, 1.86 * s), BLACK, sub=1, base=b)
    rod((0.15 * s, 0, 1.05 * s), (0.15 * s, 0, 1.19 * s), 0.09 * s, 0.085 * s, METAL_D, seg=10, base=b)
    bx((0.09, 0.2, 0.34), (-0.35, 0, 0.62), METAL_D, bevel=0.02)               # push to talk
    bx((0.1, 0.1, 0.5), (0.34, 0.06, 0.55), BLACK, bevel=0.02)                 # belt clip

# ---------------------------------------------------------------- office desk with the reel-to-reel
def office_desk():
    start(31)
    W, D, H = 7.0, 3.2, 3.0
    for i in range(3):
        box((W, D / 3 - 0.02, 0.22), (0, -D / 3 + i * D / 3, H), WOOD[i], bevel=0.05)
    box((W + 0.06, 0.1, 0.26), (0, -D / 2 - 0.02, H), METAL_D, bevel=0.03)     # edge strip
    for sx in (-1, 1):
        for sy in (-1, 1):
            rod((sx * (W / 2 - 0.28), sy * (D / 2 - 0.28), 0), (sx * (W / 2 - 0.28), sy * (D / 2 - 0.28), H - 0.1), 0.12, 0.14, METAL_D, seg=8, smooth=False)
            box((0.34, 0.34, 0.08), (sx * (W / 2 - 0.28), sy * (D / 2 - 0.28), 0.04), BLACK, bevel=0.02)
    box((W - 0.7, 0.1, 1.5), (0, D / 2 - 0.3, H - 0.95), METAL_D, bevel=0.02)   # modesty panel
    for i in range(3):                                                           # drawers on the right
        z = 0.75 + i * 0.72
        box((1.9, D - 0.5, 0.68), (W / 2 - 1.3, 0.02, z), WOOD[(i + 1) % 3], bevel=0.04)
        box((0.6, 0.09, 0.1), (W / 2 - 1.3, -D / 2 + 0.2, z + 0.06), BRASS, rot=(0, random.uniform(-.05, .05), 0), bevel=0.025)
    T = H + 0.11
    # reel-to-reel deck (the clue): case, two spoked reels, tape path, meters, keys
    cx, cy = -1.0, 0.35
    box((3.2, 0.9, 2.2), (cx, cy, T + 1.1), rgb("23262c"), bevel=0.1)
    box((3.0, 0.08, 2.0), (cx, cy - 0.47, T + 1.12), CHROME, bevel=0.03)
    for sx in (-1, 1):
        c = Vector((cx + sx * 0.77, cy - 0.56, T + 1.45))
        rod(c, c + Vector((0, -0.04, 0)), 0.66, 0.66, rgb("4a2e22"), seg=28, smooth=False)   # tape wound
        ring(c + Vector((0, -0.09, 0)), 0.7, 0.05, METAL, seg=28)
        rod(c + Vector((0, -0.06, 0)), c + Vector((0, -0.16, 0)), 0.2, 0.18, CHROME, seg=12)
        for k in range(3):
            a = k * math.tau / 3 + (0.4 if sx < 0 else 1.3)
            tip = c + Vector((math.cos(a) * 0.68, -0.1, math.sin(a) * 0.68))
            rod(c + Vector((0, -0.1, 0)), tip, 0.075, 0.075, CHROME, seg=6)
        rod(c + Vector((0, -0.15, 0)), c + Vector((0, -0.22, 0)), 0.07, 0.05, BLACK, seg=8)
    for x in (-0.42, 0.0, 0.42):
        rod((cx + x, cy - 0.5, T + 0.72), (cx + x, cy - 0.68, T + 0.72), 0.09, 0.09, METAL, seg=10)
    box((0.5, 0.14, 0.18), (cx, cy - 0.55, T + 0.6), METAL_D, bevel=0.03)        # head block
    for a, b in (((-1.45, 1.45), (-0.42, 0.66)), ((-0.42, 0.64), (0.42, 0.64)), ((0.42, 0.66), (1.45, 1.45))):
        rod((cx + a[0], cy - 0.66, T + a[1]), (cx + b[0], cy - 0.66, T + b[1]), 0.018, 0.018, rgb("4a2e22"), seg=5)
    for sx in (-1, 1):                                                           # VU meters
        x = cx + sx * 0.95
        box((0.62, 0.08, 0.36), (x, cy - 0.52, T + 0.36), IVORY, bevel=0.03)
        rod((x - 0.02, cy - 0.57, T + 0.22), (x + sx * 0.16, cy - 0.57, T + 0.46), 0.014, 0.008, RED_D, seg=4)
    for i in range(5):                                                           # piano keys, one stuck down
        box((0.2, 0.26, 0.14), (cx - 0.46 + i * 0.23, cy - 0.56, T + 0.2 - (0.05 if i == 3 else 0)), RED if i == 4 else IVORY, rot=(0.12, 0, 0), bevel=0.03)
    # desk lamp (bulb is a Neon part added in Studio at (2.5,-0.25,T+1.55))
    box((0.9, 0.7, 0.14), (2.7, 0.4, T + 0.07), OLIVE_D, bevel=0.05)
    pts = [(2.7, 0.4, T + 0.1), (2.95, 0.5, T + 0.9), (2.85, 0.3, T + 1.55), (2.55, -0.1, T + 1.85)]
    for a, b in zip(pts, pts[1:]):
        rod(a, b, 0.065, 0.065, METAL, seg=8)
        ball((0.09,) * 3, b, METAL_D, sub=1)
    rod((2.55, -0.1, T + 1.93), (2.44, -0.33, T + 1.5), 0.16, 0.52, OLIVE, seg=14, caps=False)
    # walkie, mug, papers, spare reel, headphones
    walkie((1.35, -0.6, T), rz=-0.35, s=0.95)
    rod((-2.95, -0.7, T), (-2.95, -0.7, T + 0.55), 0.24, 0.27, RED, seg=14)
    rod((-2.95, -0.7, T + 0.53), (-2.95, -0.7, T + 0.56), 0.22, 0.22, rgb("2b1a10"), seg=14)
    ring((-3.24, -0.7, T + 0.3), 0.14, 0.04, RED, seg=10)
    for i in range(4):
        box((1.0, 0.75, 0.015), (0.35 + random.uniform(-.08, .08), -0.85 + random.uniform(-.06, .06), T + 0.012 + i * 0.016), PAPER, rot=(0, 0, random.uniform(-0.35, 0.35)), bevel=0)
    c = Vector((-2.7, 0.45, T + 0.06))
    ring(c, 0.5, 0.05, METAL, axis="Z", seg=22)
    rod(c - Vector((0, 0, 0.05)), c + Vector((0, 0, 0.03)), 0.4, 0.4, rgb("4a2e22"), seg=22, smooth=False)
    rod(c, c + Vector((0, 0, 0.1)), 0.11, 0.11, CHROME, seg=10)
    for dx in (-0.4, 0.4):
        rod((2.2 + dx, -0.95, T + 0.12), (2.2 + dx, -0.72, T + 0.12), 0.24, 0.24, BLACK, seg=14)
        ring((2.2 + dx, -0.96, T + 0.12), 0.18, 0.06, METAL_D, seg=12)
    for i in range(10):
        a0, a1 = i / 10 * math.pi, (i + 1) / 10 * math.pi
        rod((2.2 - math.cos(a0) * 0.4, -0.84 + math.sin(a0) * 0.45, T + 0.12), (2.2 - math.cos(a1) * 0.4, -0.84 + math.sin(a1) * 0.45, T + 0.12), 0.045, 0.045, METAL_D, seg=6)
    return finish("Ch3Desk")

# ---------------------------------------------------------------- milk crate with the second walkie
def walkie_stand():
    start(32)
    S, H = 1.9, 1.9
    col = RED_D
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.22, 0.22, H), (sx * (S / 2 - 0.11), sy * (S / 2 - 0.11), H / 2), col, bevel=0.06)
    for z in (0.12, 0.72, 1.32, H - 0.1):
        for s in (-1, 1):
            box((S - 0.3, 0.13, 0.2), (0, s * (S / 2 - 0.08), z), col, bevel=0.04)
            box((0.13, S - 0.3, 0.2), (s * (S / 2 - 0.08), 0, z), col, bevel=0.04)
    for i in range(3):
        box((S - 0.06, S / 3 - 0.05, 0.14), (0, -S / 3 + i * S / 3, H + 0.03), WOOD[i], rot=(0, 0, random.uniform(-.03, .03)), bevel=0.035)
    walkie((0.05, 0.0, H + 0.1), rz=0.25, s=1.15)
    box((0.9, 0.7, 0.012), (-0.45, -0.45, H + 0.11), PAPER, rot=(0, 0, 0.5), bevel=0)
    return finish("Ch3WalkieStand")

# ---------------------------------------------------------------- return crate (cap sits on top), and the cap
def return_crate():
    start(33)
    W, D, H = 3.6, 2.6, 2.6
    for r in range(4):
        z = 0.12 + r * (H - 0.2) / 4 + (H - 0.2) / 8
        ph = (H - 0.2) / 4 - 0.06
        for sy in (-1, 1):
            box((W - 0.1, 0.13, ph), (0, sy * (D / 2 - 0.1), z), random.choice(WOOD), rot=(0, random.uniform(-.008, .008), 0))
        for sx in (-1, 1):
            box((0.13, D - 0.3, ph), (sx * (W / 2 - 0.1), 0, z), random.choice(WOOD))
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.3, 0.3, H), (sx * (W / 2 - 0.1), sy * (D / 2 - 0.1), H / 2), WOOD_D, bevel=0.06)
    for i in range(5):
        box((W / 5 - 0.04, D + 0.02, 0.16), (-W / 2 + W / 10 + i * W / 5, 0, H + 0.04), random.choice(WOOD), bevel=0.035)
    for sy in (-1, 1):
        for z in (0.16, H - 0.16):
            box((W - 0.34, 0.12, 0.24), (0, sy * (D / 2 - 0.02), z), WOOD_D, bevel=0.03)
            for x in (-W / 2 + 0.34, W / 2 - 0.34):
                rod((x, sy * (D / 2 + 0.03), z), (x, sy * (D / 2 + 0.08), z), 0.055, 0.04, METAL_D, seg=6)
    box((2.3, 0.03, 1.15), (0.1, -D / 2 - 0.01, 1.35), rgb("cdb98a"), rot=(0, 0.025, 0), bevel=0)    # stamp label
    return finish("Ch3ReturnCrate")

def toy_cap():
    start(34)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -0.02], context="VERTS")
    for v in bm.verts:
        v.co.x *= 0.62; v.co.y *= 0.66; v.co.z *= 0.5
    add(bm, RED, smooth=True, jitter=0)
    ring((0, 0, 0.02), 0.62, 0.035, RED_D, axis="Z", seg=22)
    bm = bmesh.new()                                                              # brim
    n = 12
    top, bot = [], []
    for i in range(n + 1):
        a = math.pi + i / n * math.pi
        inner = Vector((math.cos(a) * 0.55, math.sin(a) * 0.6, 0.05))
        outer = Vector((math.cos(a) * 0.6, math.sin(a) * 1.12, -0.04))
        top.append((bm.verts.new(inner), bm.verts.new(outer)))
        bot.append((bm.verts.new(inner - Vector((0, 0, 0.07))), bm.verts.new(outer - Vector((0, 0, 0.07)))))
    for i in range(n):
        bm.faces.new((top[i][0], top[i][1], top[i + 1][1], top[i + 1][0]))
        bm.faces.new((bot[i][0], bot[i + 1][0], bot[i + 1][1], bot[i][1]))
        bm.faces.new((top[i][1], bot[i][1], bot[i + 1][1], top[i + 1][1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    add(bm, RED_D, jitter=0)
    ball((0.09, 0.09, 0.06), (0, 0, 0.5), RED_D, sub=1)
    for a in (0.6, math.pi - 0.6, -math.pi / 2, math.pi / 2):                     # seams
        pts = [Vector((math.cos(a) * 0.62 * math.cos(t), math.sin(a) * 0.66 * math.cos(t), 0.5 * math.sin(t))) for t in [i / 8 * math.pi / 2 for i in range(9)]]
        for p, q in zip(pts, pts[1:]):
            rod(p * 1.01, q * 1.01, 0.012, 0.012, RED_D, seg=4, caps=False)
    ball((0.17, 0.04, 0.14), (0, -0.66, 0.22), PAPER, sub=2, rot=(-0.45, 0, 0))   # front patch
    return finish("Ch3Cap", grime=False)

# ---------------------------------------------------------------- costume crate hide spot
def costume_crate():
    start(35)
    W, D, H = 5.4, 3.4, 4.2
    for i in range(7):                                                            # back and sides, front half open
        x = -W / 2 + W / 14 + i * W / 7
        box((W / 7 - 0.07, 0.16, H + random.uniform(-.15, .05)), (x, D / 2 - 0.1, H / 2), random.choice(WOOD), bevel=0.035)
    for sx in (-1, 1):
        for i in range(4):
            y = -D / 2 + D / 8 + i * D / 4
            box((0.16, D / 4 - 0.07, H + random.uniform(-.2, 0)), (sx * (W / 2 - 0.08), y, H / 2), random.choice(WOOD), bevel=0.035)
        for z in (0.3, H - 0.3):
            box((0.12, D + 0.06, 0.34), (sx * (W / 2 + 0.01), 0, z), WOOD_D, bevel=0.03)
    for x in (-W / 2 + 0.55, W / 2 - 0.55):                                       # front planks, gap in the middle to see out
        box((0.95, 0.16, H - 0.1), (x, -D / 2 + 0.08, H / 2), random.choice(WOOD), bevel=0.035)
    box((W - 0.1, 0.14, 0.55), (0, -D / 2 + 0.02, 0.32), WOOD_D, bevel=0.04)
    box((W - 0.1, 0.14, 0.34), (0, -D / 2 + 0.02, H - 0.25), WOOD_D, bevel=0.04)
    lid = M((0.5, D / 2 + 0.75, 1.75), (math.radians(76), 0, math.radians(3)))   # propped against the back
    for i in range(5):
        box((W / 5 - 0.05, D, 0.16), (-W / 2 + W / 10 + i * W / 5, 0, 0), random.choice(WOOD), base=lid)
    for y in (-D / 2 + 0.4, D / 2 - 0.4):
        box((W + 0.05, 0.3, 0.12), (0, y, 0.13), WOOD_D, base=lid)
    # old costume heads peeking over the rim and an arm flopped outside
    def head(x, z, fur, tilt, y=0.3):
        b = M((x, y, z), (0.1, tilt, 0))
        ball((0.78, 0.7, 0.7), (0, 0, 0), fur, base=b)
        for s in (-1, 1):
            ball((0.27, 0.14, 0.3), (s * 0.55, 0, 0.66), fur, base=b)
            ball((0.15, 0.08, 0.17), (s * 0.55, -0.09, 0.66), IVORY, base=b)
            ball((0.19, 0.1, 0.19), (s * 0.28, -0.63, 0.14), BLACK, base=b)
            ball((0.045,) * 3, (s * 0.25, -0.73, 0.18), IVORY, sub=1, base=b)
        ball((0.4, 0.34, 0.27), (0, -0.62, -0.2), IVORY, base=b)
        ball((0.13, 0.1, 0.09), (0, -0.94, -0.07), BLACK, sub=1, base=b)
    head(-1.4, H + 0.12, FUR, -0.25, y=0.05)
    head(1.45, H - 0.12, BLUEFUR, 0.35, y=0.15)
    a, b2 = Vector((W / 2 - 0.3, -0.4, H + 0.05)), Vector((W / 2 + 0.34, -0.9, H - 1.2))
    rod(a, b2, 0.3, 0.24, YELLOWFUR, seg=10)
    ball((0.3, 0.24, 0.34), b2 + Vector((0.03, -0.05, -0.2)), YELLOWFUR)
    for dx in (-0.16, 0.02, 0.19):
        rod(b2 + Vector((dx, -0.08, -0.38)), b2 + Vector((dx * 1.3, -0.12, -0.66)), 0.09, 0.07, YELLOWFUR, seg=7)
    box((1.6, 0.03, 0.55), (0, -D / 2 - 0.06, H - 0.27), rgb("cdb98a"), rot=(0, -0.04, 0), bevel=0)   # COSTUMES label
    return finish("Ch3CostumeCrate")

# ---------------------------------------------------------------- arcade cabinet
def arcade(name, body, trim, seed):
    start(seed)
    W, D = 3.0, 2.8
    for sx in (-1, 1):                                                            # side panels with the classic profile
        prof = [(-1.25, 0), (1.4, 0), (1.4, 6.8), (-0.75, 6.8), (-0.95, 5.9), (-0.45, 5.6), (-0.45, 3.9), (-1.45, 3.35), (-1.45, 2.7), (-1.25, 2.6)]
        bm = bmesh.new()
        a = [bm.verts.new((sx * W / 2, y, z)) for y, z in prof]
        b = [bm.verts.new((sx * (W / 2 - 0.16), y, z)) for y, z in prof]
        bm.faces.new(a); bm.faces.new(b[::-1])
        for i in range(len(prof)):
            j = (i + 1) % len(prof)
            bm.faces.new((a[j], a[i], b[i], b[j]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        add(bm, body, jitter=0.02)
        for i in range(len(prof)):                                                # T-moulding
            j = (i + 1) % len(prof)
            if i != 0:
                rod((sx * (W / 2 - 0.08), *prof[i]), (sx * (W / 2 - 0.08), *prof[j]), 0.1, 0.1, trim, seg=6)
        for k, z in enumerate((1.5, 2.0)):                                        # side art stripes
            box((0.03, 2.3, 0.18), (sx * (W / 2 + 0.01), 0.05, z + k * 0.02), trim if k == 0 else IVORY, rot=(0.35, 0, 0), bevel=0)
    iw = W - 0.3
    box((iw, 0.14, 6.7), (0, 1.3, 3.35), body, bevel=0.02)
    box((iw, 2.3, 2.5), (0, 0.05, 1.3), body, bevel=0.05)
    box((1.3, 0.1, 1.5), (0, -1.14, 1.25), METAL_D, bevel=0.04)                    # coin door
    for x in (-0.3, 0.3):
        box((0.32, 0.08, 0.42), (x, -1.2, 1.55), CHROME, bevel=0.04)
        box((0.05, 0.05, 0.26), (x, -1.25, 1.57), BLACK, bevel=0)
    box((0.26, 0.08, 0.18), (0, -1.2, 0.85), RED, bevel=0.03)
    box((iw, 1.3, 0.2), (0, -0.8, 3.02), METAL_D, rot=(0.3, 0, 0), bevel=0.05)      # control deck
    rod((-0.6, -1.0, 3.04), (-0.66, -1.06, 3.55), 0.05, 0.05, CHROME, seg=8)
    ball((0.16,) * 3, (-0.66, -1.06, 3.62), RED)
    for i, c in enumerate((RED, YELLOWFUR, TEAL)):
        x = 0.2 + i * 0.36
        z = 3.04 + (0.02 if i == 1 else 0)
        rod((x, -0.95, z), (x, -0.99, z + 0.2), 0.13, 0.12, c, seg=12)
    box((iw, 0.14, 2.2), (0, -0.12, 4.65), BLACK, rot=(-0.14, 0, 0), bevel=0.02)    # screen bezel; Studio adds the glass
    box((iw - 0.45, 0.06, 1.7), (0, -0.22, 4.66), rgb("10241f"), rot=(-0.14, 0, 0), bevel=0.02)
    box((iw, 0.9, 0.85), (0, -0.35, 6.3), trim, bevel=0.08)                          # marquee box
    box((iw - 0.3, 0.06, 0.55), (0, -0.82, 6.3), IVORY, bevel=0.02)
    box((iw + 0.3, 2.3, 0.14), (0, 0.3, 6.83), body, bevel=0.05)
    for i in range(5):
        box((0.9, 0.03, 0.07), (0, -1.17, 0.28 + i * 0.1), BLACK, bevel=0)
    return finish(name)

# ---------------------------------------------------------------- inside ticket booth + the antique bell
def booth():
    start(37)
    W, D = 6.0, 3.6
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.4, 0.4, 7.4), (sx * (W / 2 - 0.2), sy * (D / 2 - 0.2), 3.7), PURPLE_D, bevel=0.08)
            ball((0.3, 0.3, 0.3), (sx * (W / 2 - 0.2), sy * (D / 2 - 0.2), 7.55), BRASS)
    n = 8
    for i in range(n):                                                            # striped lower front and sides
        x = -W / 2 + 0.4 + (i + 0.5) * (W - 0.8) / n
        box(((W - 0.8) / n - 0.03, 0.18, 2.9), (x, -D / 2 + 0.2, 1.55), PURPLE if i % 2 else ORANGE, bevel=0.03)
    for sx in (-1, 1):
        box((0.18, D - 0.7, 2.9), (sx * (W / 2 - 0.2), 0, 1.55), PURPLE, bevel=0.03)
        box((0.1, D - 0.6, 0.2), (sx * (W / 2 - 0.1), 0, 3.0), BRASS, bevel=0.03)
    box((W - 0.5, 0.18, 6.2), (0, D / 2 - 0.2, 3.1), PURPLE_D, bevel=0.02)          # back wall
    box((W + 0.3, 1.5, 0.24), (0, -D / 2 + 0.25, 3.15), WOOD[0], bevel=0.07)        # counter
    box((W + 0.34, 0.1, 0.16), (0, -D / 2 - 0.5, 3.15), BRASS, bevel=0.03)
    for i in range(6):                                                            # window bars
        x = -1.9 + i * 0.76
        rod((x, -D / 2 + 0.22, 3.3), (x, -D / 2 + 0.22, 6.0), 0.05, 0.05, BRASS, seg=8)
    box((W - 0.5, 0.22, 0.3), (0, -D / 2 + 0.22, 6.1), BRASS, bevel=0.05)
    box((W - 0.4, 0.3, 0.9), (0, -D / 2 + 0.1, 6.75), IVORY, bevel=0.06)             # sign board (text in Studio)
    for i in range(10):
        ball((0.09,) * 3, (-2.5 + i * 0.555, -D / 2 - 0.08, 7.14), YELLOWFUR if i != 6 else METAL_D, sub=1)
    for i in range(10):                                                           # scalloped striped roof
        x = -W / 2 - 0.3 + (i + 0.5) * (W + 0.6) / 10
        c = RED if i % 2 else IVORY
        box(((W + 0.6) / 10 - 0.01, D + 0.9, 0.2), (x, 0, 7.72), c, rot=(0.09, 0, 0), bevel=0.02)
        ball(((W + 0.6) / 20, 0.09, 0.32), (x, -D / 2 - 0.46, 7.48), c)
    box((1.0, 0.7, 0.05), (1.6, -D / 2 - 0.05, 3.3), PAPER, rot=(0, 0, 0.3), bevel=0)   # torn tickets
    for i in range(6):
        box((0.42, 0.2, 0.012), (1.2 + random.uniform(-.5, .5), -D / 2 + random.uniform(-.2, .4), 3.29 + i * 0.006), ORANGE, rot=(0, 0, random.uniform(0, 3)), bevel=0)
    rod((-2.2, -D / 2 + 0.2, 3.27), (-2.2, -D / 2 + 0.2, 3.75), 0.3, 0.34, TEAL, seg=14)   # ticket jar
    return finish("Ch3Booth")

def bell():
    start(38)
    rod((0, 0, 0), (0, 0, 0.14), 0.72, 0.66, WOOD_D, seg=20, smooth=False)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -0.02], context="VERTS")
    for v in bm.verts:
        v.co.x *= 0.56; v.co.y *= 0.56; v.co.z *= 0.54; v.co.z += 0.2
    add(bm, BRASS, smooth=True, jitter=0)
    ring((0, 0, 0.21), 0.57, 0.05, BRASS_L, axis="Z", seg=22)
    ring((0, 0, 0.45), 0.485, 0.02, BRASS_L, axis="Z", seg=22)
    rod((0, 0, 0.72), (0, 0, 0.93), 0.06, 0.06, CHROME, seg=8)
    ball((0.16, 0.16, 0.08), (0, 0, 0.96), BRASS_L)
    ball((0.07, 0.04, 0.05), (-0.25, -0.42, 0.55), IVORY, sub=1)                      # painted glint
    return finish("Ch3Bell", grime=False)

# ---------------------------------------------------------------- tarp thrown over a party table (13 x 7 top at z 4.5)
def tarp():
    start(39)
    W, D, H = 13.4, 7.4, 4.62
    nx, ny = 36, 26
    hx, hy = W / 2 + 1.6, D / 2 + 1.6
    bm = bmesh.new()
    grid = []
    for j in range(ny + 1):
        row = []
        for i in range(nx + 1):
            u, v = -hx + 2 * hx * i / nx, -hy + 2 * hy * j / ny
            ox, oy = max(0, abs(u) - W / 2), max(0, abs(v) - D / 2)
            out = math.hypot(ox, oy)
            x = math.copysign(min(abs(u), W / 2 + 0.25 * min(1, ox)), u)
            y = math.copysign(min(abs(v), D / 2 + 0.25 * min(1, oy)), v)
            z = H + 0.06 * math.sin(u * 1.7) * math.sin(v * 2.3) + random.uniform(-.015, .015)
            if out > 0:
                drop = 3.6 if (v > 0 or abs(u) > W / 2) else (1.0 if abs(u) < 3.2 else 3.6)   # lifted flap at the front = way in
                z = H - min(1, out / 1.6) * drop
                fold = math.sin((u if oy > ox else v) * 2.6) * 0.28 * min(1, out / 0.9)
                if oy >= ox: y += math.copysign(fold, v)
                else: x += math.copysign(fold, u)
            row.append(bm.verts.new((x, y, z)))
        grid.append(row)
    for j in range(ny):
        for i in range(nx):
            bm.faces.new((grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    under = bmesh.ops.duplicate(bm, geom=list(bm.faces))                             # back faces so it reads from inside
    dup = [g for g in under["geom"] if isinstance(g, bmesh.types.BMFace)]
    bmesh.ops.reverse_faces(bm, faces=dup)
    for g in under["geom"]:
        if isinstance(g, bmesh.types.BMVert):
            g.co.z -= 0.04
    add(bm, CLOTH, smooth=True, jitter=0)
    for k in range(5):                                                              # stitched patches
        box((random.uniform(.9, 1.7), random.uniform(.8, 1.4), 0.04), (random.uniform(-5, 5), random.uniform(-2.3, 2.3), H + 0.09),
            CLOTH_D if k % 2 else rgb("6f7856"), rot=(0, 0, random.uniform(-.6, .6)), bevel=0.01)
    return finish("Ch3Tarp")

def export(ob):
    os.makedirs(OUT, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    path = os.path.join(OUT, ob.name.lower() + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_animations=False)
    return path, os.path.getsize(path)

def build_all():
    obs = [office_desk(), walkie_stand(), return_crate(), toy_cap(), costume_crate(),
           arcade("Ch3Arcade", rgb("2a2450"), rgb("d43b6a"), 36), arcade("Ch3ArcadeB", rgb("123f46"), rgb("e8a32c"), 40), booth(), bell(), tarp()]
    out = []
    for ob in obs:
        ob.location = (0, 0, 0)
        path, size = export(ob)
        d = ob.dimensions
        out.append((ob.name, len(ob.data.polygons), round(d.x, 2), round(d.y, 2), round(d.z, 2), size // 1024))
    for i, ob in enumerate(obs):   # lay them out for looking
        ob.location = ((i % 5) * 16 - 32, (i // 5) * 16, 0)
    return out

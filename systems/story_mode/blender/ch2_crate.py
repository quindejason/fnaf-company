# Chapter 2 spare-parts crate (clue c2_label sits on its front face).
# SPEC: low open shipping crate 3.5 x 2.5 x 2.2 studs. Silhouette: chunky frame, lid slid off at an angle,
# a worn bear forearm hanging over the front-left edge (says "spare suit parts" without words), straw inside.
# Hand-painted stylised low poly: bevelled planks with gaps, per-plank tint, darker near the floor, dust on tops.
# Coordinates: Z-up, front = -Y. 1 unit = 1 stud. Exported as one MeshPart.
import bpy, bmesh, math, random, os
from mathutils import Vector, Matrix, Euler

OUT = os.path.join(os.environ.get("FNAF_REPO", os.path.join(os.path.expanduser("~"), "Documents", "RobloxPC", "fnaf-company")), "systems", "story_mode", "export")  # set FNAF_REPO to your clone

def rgb(h):
    return tuple(int(h[i:i+2], 16) / 255 for i in (0, 2, 4))

PLANK = [rgb("9a6b3f"), rgb("8a5c34"), rgb("a87748")]
FRAME, NAIL, STRAW = rgb("5e3d24"), rgb("3a3d42"), [rgb("c9a557"), rgb("b08c42"), rgb("dcc174")]
FUR, FUR_D, METAL = rgb("7a4a2a"), rgb("5b341d"), rgb("8b9096")

parts = []  # (verts, faces[(idx, smooth)], color, tint)

def add(bm, color, smooth=False, jitter=0.07):
    bm.normal_update(); bm.verts.index_update()
    verts = [v.co.copy() for v in bm.verts]
    faces = [([v.index for v in f.verts], smooth, f.normal.z) for f in bm.faces]
    parts.append((verts, faces, color, 1 + random.uniform(-jitter, jitter)))
    bm.free()

def M(loc, rot=(0, 0, 0)):
    return Matrix.Translation(loc) @ Euler(rot, "XYZ").to_matrix().to_4x4()

def box(size, loc, color, rot=(0, 0, 0), bevel=0.04, jitter=0.07, base=None):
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

def rod(a, b, r1, r2, color, seg=10, caps=True):
    a, b = Vector(a), Vector(b)
    d = b - a
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=caps, segments=seg, radius1=r1, radius2=r2, depth=d.length)
    rot = Vector((0, 0, 1)).rotation_difference(d.normalized()).to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation((a + b) / 2) @ rot, verts=bm.verts)
    add(bm, color, smooth=True, jitter=0.02)

def ball(radii, loc, color, sub=2):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
    for v in bm.verts:
        v.co.x *= radii[0]; v.co.y *= radii[1]; v.co.z *= radii[2]
    bmesh.ops.transform(bm, matrix=Matrix.Translation(loc), verts=bm.verts)
    add(bm, color, smooth=True, jitter=0.02)

def build():
    parts.clear(); random.seed(11)
    W, D, H = 3.5, 2.5, 2.2
    # bottom
    for i in range(5):
        box((W / 5 - 0.04, D - 0.1, 0.14), (-W / 2 + W / 10 + i * W / 5, 0, 0.07), random.choice(PLANK))
    # side planks, four rows with small gaps
    rows = 4
    ph = (H - 0.14) / rows
    for r in range(rows):
        z = 0.14 + ph * r + ph / 2
        for sy in (-1, 1):
            box((W - 0.12, 0.13, ph - 0.05), (0, sy * (D / 2 - 0.12), z), random.choice(PLANK), rot=(0, random.uniform(-0.008, 0.008), 0))
        for sx in (-1, 1):
            box((0.13, D - 0.3, ph - 0.05), (sx * (W / 2 - 0.12), 0, z), random.choice(PLANK), rot=(random.uniform(-0.01, 0.01), 0, 0))
    # corner posts
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.3, 0.3, H + 0.04), (sx * (W / 2 - 0.1), sy * (D / 2 - 0.1), H / 2 + 0.02), FRAME, bevel=0.06)
    # top and bottom frame boards, nails
    for z in (0.17, H - 0.13):
        for sy in (-1, 1):
            box((W - 0.34, 0.14, 0.26), (0, sy * (D / 2 - 0.02), z), FRAME, bevel=0.035)
            for x in (-W / 2 + 0.36, W / 2 - 0.36):
                rod((x, sy * (D / 2 + 0.04), z), (x, sy * (D / 2 + 0.085), z), 0.055, 0.04, NAIL, seg=6)
        for sx in (-1, 1):
            box((0.14, D - 0.34, 0.26), (sx * (W / 2 - 0.02), 0, z), FRAME, bevel=0.035)
    # diagonal brace on the two short sides
    span_y, span_z = D - 0.5, H - 0.6
    ang = math.atan2(span_z, span_y)
    for sx in (-1, 1):
        box((0.1, math.hypot(span_y, span_z), 0.22), (sx * (W / 2 - 0.04), 0, H / 2), FRAME, rot=(ang * sx, 0, 0), bevel=0.03)
    # lid slid back and resting tilted on the rear edge
    lid = M((0.45, 0.85, H + 0.22), (math.radians(17), math.radians(-3), math.radians(9)))
    for i in range(5):
        box((W / 5 - 0.04, D + 0.1, 0.13), (-W / 2 + W / 10 + i * W / 5, 0, 0), random.choice(PLANK), base=lid)
    for y in (-D / 2 + 0.35, D / 2 - 0.35):
        box((W + 0.08, 0.26, 0.1), (0, y, 0.11), FRAME, base=lid)
        for x in (-W / 2 + 0.3, W / 2 - 0.3):
            box((0.09, 0.09, 0.05), (x, y, 0.18), NAIL, bevel=0.015, base=lid)
    # straw mound just under the rim
    box((W - 0.4, D - 0.45, 0.2), (0, 0, H - 0.45), STRAW[1], bevel=0.08)
    for _ in range(170):
        x, y = random.uniform(-W / 2 + 0.3, W / 2 - 0.3), random.uniform(-D / 2 + 0.3, D / 2 - 0.3)
        box((random.uniform(0.3, 0.7), 0.035, 0.025), (x, y, H - 0.33 + random.uniform(-0.04, 0.16)), random.choice(STRAW),
            rot=(random.uniform(-0.4, 0.4), random.uniform(-0.5, 0.5), random.uniform(0, 6.3)), bevel=0.0, jitter=0.1)
    # a few strands hanging over the front rim
    for x in (-0.2, 0.05, 0.9, 1.05):
        rod((x, -D / 2 + 0.1, H + 0.02), (x + random.uniform(-0.1, 0.1), -D / 2 - 0.1, H - random.uniform(0.2, 0.45)), 0.018, 0.012, random.choice(STRAW), seg=5)
    # worn bear forearm hanging over the front-left rim: shell, joint pin, endo rod, paw with three fingers
    elbow = Vector((-1.0, -0.55, H + 0.02))
    wrist = Vector((-1.08, -D / 2 - 0.36, H - 0.32))
    rod(elbow + Vector((0.05, 0.7, -0.25)), elbow, 0.11, 0.11, METAL)
    ball((0.19, 0.19, 0.19), elbow, METAL)
    a, b = elbow.lerp(wrist, 0.14), elbow.lerp(wrist, 0.86)
    rod(a, b, 0.33, 0.25, FUR, seg=12)
    ball((0.33, 0.24, 0.2), a, FUR_D)
    ball((0.14, 0.14, 0.14), wrist, METAL)
    hand = wrist + Vector((-0.02, -0.14, -0.28))
    ball((0.3, 0.2, 0.3), hand, FUR)
    for dx in (-0.19, 0.01, 0.2):
        k = hand + Vector((dx, -0.03, -0.24))
        rod(k, k + Vector((dx * 0.25, -0.04, -0.28)), 0.085, 0.065, FUR_D, seg=8)
        ball((0.067, 0.067, 0.067), k + Vector((dx * 0.25, -0.04, -0.28)), FUR_D, sub=1)
    ball((0.1, 0.1, 0.15), hand + Vector((0.3, -0.05, -0.08)), FUR_D, sub=1)
    return finish()

def lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

def finish():
    for o in list(bpy.data.objects):
        if o.name.startswith("Ch2Crate"):
            bpy.data.objects.remove(o, do_unlink=True)
    verts, faces, smooth, info = [], [], [], []
    for vs, fs, color, tint in parts:
        base = len(verts)
        verts += vs
        for idx, sm, nz in fs:
            faces.append([base + i for i in idx]); smooth.append(sm); info.append((color, tint, nz))
    me = bpy.data.meshes.new("Ch2Crate")
    me.from_pydata(verts, [], faces)
    me.polygons.foreach_set("use_smooth", smooth)
    if hasattr(me, "use_auto_smooth"):
        me.use_auto_smooth = True; me.auto_smooth_angle = math.radians(50)
    col = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    data = []
    for p, (c, j, nz) in zip(me.polygons, info):
        for li in p.loop_indices:
            v = me.vertices[me.loops[li].vertex_index].co
            k = j
            if v.z < 0.9: k *= 0.7 + 0.3 * max(v.z, 0) / 0.9      # floor grime
            if nz > 0.9: k *= 1.08                                 # dust on tops
            data += [lin(min(1, c[0] * k)), lin(min(1, c[1] * k)), lin(min(1, c[2] * k)), 1.0]
    col.data.foreach_set("color", data)
    mat = bpy.data.materials.new("Ch2CratePaint")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    attr = nt.nodes.new("ShaderNodeVertexColor"); attr.layer_name = "Col"
    nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.8
    me.materials.append(mat)
    ob = bpy.data.objects.new("Ch2Crate", me)
    bpy.context.collection.objects.link(ob)
    return ob, sum(len(f) - 2 for f in faces)

def export(ob):
    os.makedirs(OUT, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    path = os.path.join(OUT, "ch2_crate.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_animations=False)
    return path, os.path.getsize(path)

"""blender -b --python build.py -- <workdir> [voxel]   -> hi/low meshes, UVs, saved as walkie.blend in workdir"""
import bpy, bmesh, sys, os, time, math
import numpy as np
from mathutils import Matrix, Vector
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import walkie_sdf as S
args = sys.argv[sys.argv.index("--") + 1:]
OUT = args[0]; H = float(args[1]) if len(args) > 1 else 0.03
TARGET = 9000
t0 = time.time()
def log(*a): print("[%.0fs]" % (time.time() - t0), *a, flush=True)
bpy.ops.wm.read_factory_settings(use_empty=True)

lo, hi = np.array([-4.55, -2.75, -0.15]), np.array([4.55, 2.35, 10.55])
n = np.ceil((hi - lo) / H).astype(int) + 1
ax = [np.arange(n[i], dtype=np.float32) * H + lo[i] for i in range(3)]
D = np.empty(n, np.float32)
for i in range(0, n[0], 16):                      # in slabs, to keep memory low
    X, Y, Z = np.meshgrid(ax[0][i:i + 16], ax[1], ax[2], indexing="ij")
    D[i:i + 16] = S.scene(X, Y, Z)
log("grid", n, D.nbytes // 2 ** 20, "MB")
np.save(os.path.join(OUT, "grid.npy"), D)

def surface_nets(D):
    neg = D < 0
    c = np.zeros(np.array(D.shape) - 1, np.uint8)
    for a in (0, 1):
        for b in (0, 1):
            for e in (0, 1):
                c += neg[a:D.shape[0] - 1 + a, b:D.shape[1] - 1 + b, e:D.shape[2] - 1 + e]
    act = np.argwhere((c > 0) & (c < 8))
    idx = np.full(c.shape, -1, np.int32); idx[tuple(act.T)] = np.arange(len(act))
    acc = np.zeros((len(act), 3), np.float64); cnt = np.zeros(len(act))
    for d in range(3):
        o = [k for k in range(3) if k != d]
        for a in (0, 1):
            for b in (0, 1):
                p = act.copy(); p[:, o[0]] += a; p[:, o[1]] += b
                q = p.copy(); q[:, d] += 1
                va, vb = D[tuple(p.T)], D[tuple(q.T)]
                m = (va < 0) != (vb < 0)
                t = va[m] / (va[m] - vb[m])
                pt = p[m].astype(np.float64); pt[:, d] += t
                acc[m] += pt; cnt[m] += 1
    V = acc / cnt[:, None] * H + lo
    quads = []
    for d in range(3):
        o1, o2 = (d + 1) % 3, (d + 2) % 3
        s0 = [slice(None)] * 3; s1 = [slice(None)] * 3
        s0[d] = slice(0, -1); s1[d] = slice(1, None)
        a, b = neg[tuple(s0)], neg[tuple(s1)]
        e = np.argwhere(a != b)
        e = e[(e[:, o1] > 0) & (e[:, o2] > 0) & (e[:, o1] < D.shape[o1] - 1) & (e[:, o2] < D.shape[o2] - 1)]
        inside = neg[tuple(e.T)]
        def cell(i, j):
            q = e.copy(); q[:, o1] -= i; q[:, o2] -= j
            return idx[tuple(q.T)]
        q = np.stack([cell(1, 1), cell(0, 1), cell(0, 0), cell(1, 0)], 1)
        q[~inside] = q[~inside][:, ::-1]
        quads.append(q)
    return V, np.concatenate(quads)
V, F = surface_nets(D)
# settle every point on the true surface
for _ in range(2):
    e = 0.01
    x, y, z = V.T
    d = S.scene(x, y, z)
    g = np.stack([S.scene(x + e, y, z) - S.scene(x - e, y, z), S.scene(x, y + e, z) - S.scene(x, y - e, z), S.scene(x, y, z + e) - S.scene(x, y, z - e)], 1) / (2 * e)
    g2 = np.maximum((g ** 2).sum(1), 0.3)
    V -= g * np.clip(d / g2, -H * .4, H * .4)[:, None]
log("hi mesh", len(V), len(F))

def mesh(name, V, F):
    me = bpy.data.meshes.new(name)
    me.vertices.add(len(V)); me.vertices.foreach_set("co", np.asarray(V, np.float32).ravel())
    me.loops.add(F.size); me.loops.foreach_set("vertex_index", F.astype(np.int32).ravel())
    me.polygons.add(len(F)); me.polygons.foreach_set("loop_start", np.arange(0, F.size, F.shape[1], dtype=np.int32))
    me.polygons.foreach_set("loop_total", np.full(len(F), F.shape[1], np.int32))
    me.update(calc_edges=True); me.validate()
    me.polygons.foreach_set("use_smooth", np.ones(len(me.polygons), bool))
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    return o
hiobj = mesh("hi_shell", V, F)
low = mesh("low_shell", V, F)
def only(o):
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
only(low)
m = low.modifiers.new("d", "DECIMATE"); m.ratio = TARGET / (len(F) * 2); m.use_collapse_triangulate = True
bpy.ops.object.modifier_apply(modifier="d")
log("low", len(low.data.polygons))

def lathe(name, spec, seg, axis="z", hi=False):
    bm = bmesh.new(); prof = spec["prof"]; rings = []
    sx, sy = spec.get("sx", 1), spec.get("sy", 1)
    for r, h in prof:
        if r == 0: rings.append([bm.verts.new((0, 0, h))]); continue
        rr = []
        for k in range(seg):
            a = math.tau * k / seg
            cx, cy = math.cos(a), math.sin(a)
            if "sx" in spec:                         # a pill, not an oval
                p = 0.62
                cx, cy = math.copysign(abs(cx) ** p, cx), math.copysign(abs(cy) ** p, cy)
            rr.append(bm.verts.new((cx * r * sx, cy * r * sy, h)))
        rings.append(rr)
    for a, b in zip(rings, rings[1:]):
        for k in range(seg):
            j = (k + 1) % seg
            if len(a) == 1 and len(b) == 1: continue
            if len(a) == 1: bm.faces.new((a[0], b[j], b[k])) 
            elif len(b) == 1: bm.faces.new((a[k], a[j], b[0]))
            else: bm.faces.new((a[k], a[j], b[j], b[k]))
    first = [f for f in bm.faces if all(v.co.z < 1e-6 for v in f.verts)]
    bmesh.ops.delete(bm, geom=first, context="FACES")  # the hidden foot
    M = Matrix.Translation(spec["at"])
    if spec.get("lean"): M = M @ Matrix.Rotation(spec["lean"], 4, "Y")
    if axis == "-y": M = M @ Matrix.Rotation(math.radians(90), 4, "X")
    bm.transform(M); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    me.polygons.foreach_set("use_smooth", np.ones(len(me.polygons), bool)); me.update()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o
for nm, spec, seg, axis in (("antenna", S.ANTENNA, 20, "z"), ("knob", S.KNOB, 24, "z"), ("talk", S.TALK, 28, "-y")):
    lathe("low_" + nm, spec, seg, axis)
    lathe("hi_" + nm, spec, seg * 5, axis)
# lights: a plate in every slot, a skin over the button, a lens on the cap (separate meshes, they glow in the game)
def plates():
    bm = bmesh.new()
    for cx, cz, L_ in S.SLOTS:
        r, vs = S.SLOT_R - .012, []
        for k in range(16):
            a = math.tau * k / 16 + math.pi / 16; s_ = 1 if math.cos(a) > 0 else -1
            vs.append(bm.verts.new((cx + s_ * (L_ / 2 - S.SLOT_R) + math.cos(a) * r, -1.05, cz + math.sin(a) * r)))
        f = bm.faces.new(vs); f.normal_update()
        if f.normal.y > 0: f.normal_flip()
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new("glow_grille"); bm.to_mesh(me); bm.free()
    bpy.context.scene.collection.objects.link(bpy.data.objects.new("glow_grille", me))
plates()
skin = dict(S.TALK, prof=[(r + (.012 if r else 0), h_ + .012) for r, h_ in S.TALK["prof"]])
lathe("glow_button", skin, 28, "-y"); lathe("glow_lamp", S.LAMP, 16)
def clip(name, cs, bs):
    """belt clip: two bevelled plates (a thin plate comes out of the voxel route badly)"""
    bm = bmesh.new()
    for cx, cz, hw, hh, rc, y0, y1, b, tilt in ((0, 3.55, .78, 1.75, .45, 1.85, 2.11, .09, -.03), (0, 4.72, .62, .42, .2, 1.30, 1.90, .06, 0)):
        rings = []
        prof = [(b * (1 - math.sin(k / bs * math.pi / 2)), y0 + b * (1 - math.cos(k / bs * math.pi / 2))) for k in range(bs + 1)] + [(b * (1 - math.cos(k / bs * math.pi / 2)), y1 - b * (1 - math.sin(k / bs * math.pi / 2))) for k in range(bs + 1)]
        for ins, yy in prof:
            ring = []
            for (sx, sz, a0) in ((1, 1, 0), (-1, 1, .5), (-1, -1, 1), (1, -1, 1.5)):
                for k in range(cs + 1):
                    a = math.pi * (a0 + .5 * k / cs); r = rc - ins
                    px, pz = cx + sx * (hw - rc) + math.cos(a) * r, cz + sz * (hh - rc) + math.sin(a) * r
                    ring.append(bm.verts.new((px, yy + tilt * (pz - 3.55), pz)))
            rings.append(ring)
        n_ = len(rings[0])
        for A, B in zip(rings, rings[1:]):
            for k in range(n_): bm.faces.new((A[k], A[(k + 1) % n_], B[(k + 1) % n_], B[k]))
        if y0 > 1.5: bm.faces.new(rings[0])
        bm.faces.new(rings[-1])
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.polygons.foreach_set("use_smooth", np.ones(len(me.polygons), bool)); me.update()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o
clip("low_clip", 3, 2); clip("hi_clip", 10, 6)
log("lathes")

# ---------------------------------------------------------------- UVs: seams where the material changes and round the side
bm = bmesh.new(); bm.from_mesh(low.data)
bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0.12, 0), plane_no=(0, 1, 0), dist=0.004)
bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
bmesh.ops.dissolve_degenerate(bm, dist=1e-4, edges=bm.edges[:])
bm.faces.ensure_lookup_table()
C = np.array([f.calc_center_median() for f in bm.faces]); x, y, z = C.T
cls = S.ids(x, y, z).astype(int) * 10
sh = cls == 0
cls[sh & (y > 0.12)] = 1
cls[sh & (y < 0) & (S.slots2(x, z) < 0.0) & (y > -1.44)] = 2
cls[sh & (y < 0) & (np.hypot(x - S.BUTTON[0], z - S.BUTTON[1]) < S.BUTTON[3] - .01)] = 3
ex, ey, ez, er, dish = S.EAR
cls[sh & (np.hypot(np.abs(x) - ex, z - ez) < dish + .02) & (y < ey) & (y > ey - .54)] = 4
lay = bm.faces.layers.int.new("cls")
for f, c in zip(bm.faces, cls): f[lay] = int(c)
for e in bm.edges:
    e.seam = len(e.link_faces) != 2 or e.link_faces[0][lay] != e.link_faces[1][lay]
bm.to_mesh(low.data); bm.free()
only(low)
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.unwrap(method="ANGLE_BASED", margin=0.0)
bpy.ops.object.mode_set(mode="OBJECT")
def cyl_uv(o, seam_dir=(0, 1, 0)):
    only(o)
    me = o.data
    bm = bmesh.new(); bm.from_mesh(me)
    # one seam up the back, and the top cap where it turns flat
    bm.verts.ensure_lookup_table()
    c = sum((v.co for v in bm.verts), Vector()) / len(bm.verts)
    axis = 1 if "talk" in o.name else 2
    other = [i for i in range(3) if i != axis]
    for e in bm.edges:
        a, b = e.verts
        d = (b.co - a.co)
        mid = (a.co + b.co) / 2 - c
        along = abs(d[axis]) > 1e-4 or abs(d.length) > 0
        e.seam = False
        fl = [abs(f.normal[axis]) > 0.75 for f in e.link_faces]
        if len(fl) == 2 and fl[0] != fl[1]: e.seam = True
        if len(fl) < 2: e.seam = True
    # vertical seam: the ring point furthest to the back / down
    rings = {}
    key = (lambda v: (v.co.y, -abs(v.co.x - c.x))) if axis == 2 else (lambda v: (-v.co.z, -abs(v.co.x - c.x)))
    for e in bm.edges:
        a, b = e.verts
        ra = math.atan2(a.co[other[1]] - o["ax"][other[1]], a.co[other[0]] - o["ax"][other[0]])
        rb = math.atan2(b.co[other[1]] - o["ax"][other[1]], b.co[other[0]] - o["ax"][other[0]])
        tgt = math.pi / 2 if axis == 2 else -math.pi / 2
        if abs(ra - tgt) < 0.09 and abs(rb - tgt) < 0.09: e.seam = True
    bm.to_mesh(me); bm.free()
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.unwrap(method="ANGLE_BASED", margin=0.0); bpy.ops.object.mode_set(mode="OBJECT")
for nm, spec in (("antenna", S.ANTENNA), ("knob", S.KNOB), ("talk", S.TALK), ("clip", None)):
    o = bpy.data.objects["low_" + nm]
    if spec: o["ax"] = spec["at"]; cyl_uv(o)
    else:
        only(o); bm = bmesh.new(); bm.from_mesh(o.data)                      # front and back, split round the rim
        for e in bm.edges: e.seam = len(e.link_faces) != 2 or (e.link_faces[0].normal.y > .3) != (e.link_faces[1].normal.y > .3)
        bm.to_mesh(o.data); bm.free(); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.unwrap(method="ANGLE_BASED", margin=0.0); bpy.ops.object.mode_set(mode="OBJECT")
    at = o.data.attributes.new("cls", "INT", "FACE"); at.data.foreach_set("value", np.full(len(o.data.polygons), {"antenna": 60, "knob": 70, "talk": 80, "clip": 50}[nm], np.int32))
log("uvs")

# texel budget: the face gets the most, hidden and inner bits the least
SCALE = {0: 1.0, 1: .62, 2: .35, 3: .3, 4: .85, 10: 1.25, 20: 1.2, 30: 1.2, 40: .6, 50: .55, 60: .62, 70: .7, 80: 1.05}
lows = [bpy.data.objects[k] for k in ("low_shell", "low_antenna", "low_knob", "low_talk", "low_clip")]
for o in lows:
    me = o.data; uv = me.uv_layers.active.data
    cl = np.empty(len(me.polygons), np.int32); me.attributes["cls"].data.foreach_get("value", cl)
    bm = bmesh.new(); bm.from_mesh(me); uvl = bm.loops.layers.uv.active; bm.faces.ensure_lookup_table()
    seen = set()
    for f in bm.faces:                                # islands: flood fill inside seams
        if f.index in seen: continue
        st, isl = [f], []; seen.add(f.index)
        while st:
            g = st.pop(); isl.append(g)
            for e in g.edges:
                if e.seam: continue
                for h in e.link_faces:
                    if h.index not in seen: seen.add(h.index); st.append(h)
        a3 = sum(g.calc_area() for g in isl)
        a2 = 0
        for g in isl:
            p = [l[uvl].uv for l in g.loops]
            for k in range(1, len(p) - 1): a2 += abs((p[k] - p[0]).cross(p[k + 1] - p[0])) / 2
        k = SCALE[int(cl[isl[0].index])] * math.sqrt(a3 / max(a2, 1e-9)) * 0.05
        for g in isl:
            for l in g.loops: l[uvl].uv = l[uvl].uv * k
    bm.to_mesh(me); bm.free()
bpy.ops.object.select_all(action="DESELECT")
for o in lows: o.select_set(True)
bpy.context.view_layer.objects.active = lows[0]
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT")
bpy.ops.uv.pack_islands(rotate=True, margin_method="FRACTION", margin=0.006)
bpy.ops.object.mode_set(mode="OBJECT")
for o in lows:
    u = np.empty(len(o.data.loops) * 2, np.float32); o.data.uv_layers.active.data.foreach_get("uv", u); u = u.reshape(-1, 2)
    print(o.name, len(o.data.polygons), "uv", u.min(0), u.max(0))
log("packed")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "walkie.blend"))
log("saved")

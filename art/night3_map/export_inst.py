# Night 3 props, instanced: one template mesh per (mesh datablock, material), placed as copies.
# Run headless: blender -b map_props_tmp.blend --python export_inst.py
import bpy, bmesh, mathutils, json, os, re, math
src = open(os.path.join(os.path.dirname(bpy.data.filepath), "export_props.py")).read()
head = src.split("# ---------- per-object decimation budget ----------")[0]
texblock = src.split("# ---------- textures: downscale ones we keep; drop texture on flat-colour materials ----------")[1].split("# ---------- export one GLB")[0]
head = head.replace('OUT = os.path.join(W, "out_props")', 'OUT = os.path.join(W, "out_inst2")')
exec(head)                                   # keep[], mat_info, to_rbx, S, FLOOR_Z, OUT ...
INST_BUDGET = int(os.environ.get("N3_IBUDGET", "800000"))
TPL_MAX = 6000
dg = bpy.context.evaluated_depsgraph_get()
sc = bpy.context.scene

# --- texture diagnostics
missing = {}
for o in keep:
    for s in o.material_slots:
        m = s.material
        if m and m.use_nodes:
            for n in m.node_tree.nodes:
                if n.type == 'TEX_IMAGE' and n.image and n.image.size[0] == 0:
                    missing[n.image.name] = n.image.filepath
print("MISSING_IMAGES", len(missing))
for k, v in list(missing.items())[:15]: print("MISSING", k, v)

def geokey(me, o):
    vs = me.vertices
    if not len(vs): return "empty:" + o.name
    sx = sum(v.co.x for v in vs); sy = sum(v.co.y for v in vs); sz = sum(v.co.z for v in vs)
    s2 = sum(v.co.x * v.co.x + v.co.y * v.co.y + v.co.z * v.co.z for v in vs)
    n = len(vs)
    return f"{n}|{len(me.polygons)}|{sx/n:.3f}|{sy/n:.3f}|{sz/n:.3f}|{s2/n:.3f}|" + ",".join((sl.material.name if sl.material else "") for sl in o.material_slots)
groups = {}
gmesh = {}
for o in keep:
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    k = geokey(me, o)
    if k in groups:
        groups[k].append(o); bpy.data.meshes.remove(me)
    else:
        groups[k] = [o]; gmesh[k] = me
print("objects", len(keep), "groups", len(groups))

def ntri(me): return sum(len(p.vertices) - 2 for p in me.polygons)
gt = {k: ntri(me) for k, me in gmesh.items()}
cnt = {k: len(v) for k, v in groups.items()}
print("unique raw tris", sum(gt.values()), "instance raw tris", sum(gt[k] * cnt[k] for k in gt))
FLOOR = 1200
def target(t, k): return t if t <= FLOOR else min(t, TPL_MAX, FLOOR + k * math.sqrt(t - FLOOR))
WIRE = re.compile(r"dangle", re.I)
iswire = {g: bool(WIRE.search(groups[g][0].name)) for g in gt}
_t = target
def target(t, k, g=None):
    if g is not None and iswire[g]: return min(t, 300)
    return _t(t, k)
lo, hi = 0.0, 5000.0
for _ in range(60):
    k = (lo + hi) / 2
    if sum(target(gt[g], k, g) * cnt[g] for g in gt if not iswire[g]) > INST_BUDGET: hi = k
    else: lo = k
K = lo
print("wire instance tris", int(sum(target(gt[g], K, g) * cnt[g] for g in gt if iswire[g])))
print("k", round(K, 2), "planned instance tris", int(sum(target(gt[g], K, g) * cnt[g] for g in gt)))

_mi = mat_info
def mat_info(m):
    if m is not None and m.use_nodes:
        b = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
        if b and b.inputs["Base Color"].is_linked:
            stack, seen = [b.inputs["Base Color"].links[0].from_node], set()
            while stack:
                x = stack.pop()
                if x.name in seen: continue
                seen.add(x.name)
                if x.type == 'TEX_IMAGE' and x.image and x.image.size[0] > 0 and "dirtmap" not in x.image.name.lower():
                    if not TEXRIP.match(x.image.name): return {"kind": "tex", "image": x.image.name}
                    break
                for i in x.inputs:
                    if i.is_linked: stack.append(i.links[0].from_node)
    return _mi(m)
mats = {}
templates = []   # {name, mat, c_local, group}
tpl_objs = []
for gi, (key, objs) in enumerate(groups.items()):
    me = gmesh[key]
    t = gt[key]; tg = target(t, K, key)
    rep = objs[0]
    slot_names = [(s.material.name if s.material else "<none>") for s in rep.material_slots] or ["<none>"]
    for s in rep.material_slots:
        if s.material and s.material.name not in mats: mats[s.material.name] = mat_info(s.material)
    mats.setdefault("<none>", mat_info(None))
    if t > 0 and tg / t < 0.98:
        b = bmesh.new(); b.from_mesh(me)
        bmesh.ops.remove_doubles(b, verts=b.verts[:], dist=0.002)
        b.to_mesh(me); b.free()
        tmp = bpy.data.objects.new("tmp", me); sc.collection.objects.link(tmp)
        md = tmp.modifiers.new("dec", 'DECIMATE'); md.ratio = tg / t; md.use_collapse_triangulate = True
        d2 = bpy.context.evaluated_depsgraph_get(); d2.update()
        me2 = bpy.data.meshes.new_from_object(tmp.evaluated_get(d2))
        bpy.data.objects.remove(tmp); bpy.data.meshes.remove(me); me = me2
    # split by material slot
    byslot = {}
    for p in me.polygons: byslot.setdefault(min(p.material_index, len(slot_names) - 1), []).append(p.index)
    for si, faces in byslot.items():
        b = bmesh.new(); b.from_mesh(me)
        keepf = set(faces)
        bmesh.ops.delete(b, geom=[f for f in b.faces if f.index not in keepf], context='FACES')
        bmesh.ops.triangulate(b, faces=b.faces[:])
        if not b.faces: b.free(); continue
        nm = f"U{len(templates)}"
        tm = bpy.data.meshes.new(nm); b.to_mesh(tm); b.free()
        mname = slot_names[si]
        mm = bpy.data.materials.get(mname)
        tm.materials.clear()
        if mm: tm.materials.append(mm)
        for p in tm.polygons: p.material_index = 0
        pts = [v.co for v in tm.vertices]
        mn = [min(p[i] for p in pts) for i in range(3)]; mx = [max(p[i] for p in pts) for i in range(3)]
        c = [(mn[i] + mx[i]) / 2 for i in range(3)]
        tm.transform(mathutils.Matrix.Scale(S, 4))
        for p in tm.polygons: p.use_smooth = True
        try: tm.set_sharp_from_angle(angle=math.radians(35))
        except Exception as e: print("SHARP_FAIL", e)
        ob = bpy.data.objects.new(nm, tm); sc.collection.objects.link(ob)
        tpl_objs.append(ob)
        templates.append({"name": nm, "mat": mname, "c": c, "group": key, "tris": len(tm.polygons)})
    bpy.data.meshes.remove(me)
print("templates", len(templates), "template tris", sum(x["tris"] for x in templates))

for mn_, mi_ in mats.items():
    m_ = bpy.data.materials.get(mn_)
    if mi_["kind"] == "flat" and m_ and m_.use_nodes:
        print("FLATMAT", mn_, [(n.type, n.image.name if n.type == 'TEX_IMAGE' and n.image else "") for n in m_.node_tree.nodes][:12])
# --- materials: same handling as the chunk export
exec(texblock)

# --- instances
P = mathutils.Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))
R = mathutils.Matrix(((-1, 0, 0), (0, 1, 0), (0, 0, -1)))
Pi = P.inverted()
inst = []
neg = 0
for ti, tp in enumerate(templates):
    for o in groups[tp["group"]]:
        M = o.matrix_world
        loc, rot, scl = M.decompose()
        if scl.x < 0 or scl.y < 0 or scl.z < 0 or M.to_3x3().determinant() < 0: neg += 1
        c = M @ mathutils.Vector(tp["c"])
        Rc = P @ rot.to_matrix() @ Pi @ R
        pos = to_rbx(c)
        inst.append({"t": ti, "p": pos, "r": [round(Rc[i][j], 5) for i in range(3) for j in range(3)],
                     "s": [round(abs(scl.x), 4), round(abs(scl.z), 4), round(abs(scl.y), 4)], "src": o.name})
print("instances", len(inst), "negative-scale", neg, "instance tris", sum(templates[i["t"]]["tris"] for i in inst))

# --- export templates in batches
BATCH = 60
files = []
for bi in range(0, len(tpl_objs), BATCH):
    bpy.ops.object.select_all(action='DESELECT')
    for ob in tpl_objs[bi:bi + BATCH]: ob.select_set(True)
    bpy.context.view_layer.objects.active = tpl_objs[bi]
    fn = f"N3U_{bi // BATCH:02d}.glb"
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, fn), export_format='GLB', use_selection=True,
                              export_image_format='JPEG', export_apply=False, export_materials='EXPORT')
    for tp in templates[bi:bi + BATCH]: tp["file"] = fn
    files.append(fn)
json.dump({"templates": templates, "instances": inst, "materials": mats}, open(os.path.join(OUT, "inst.json"), "w"))
print("files", len(files), "MB", round(sum(os.path.getsize(os.path.join(OUT, f)) for f in files) / 1e6, 1))
print("DONE")

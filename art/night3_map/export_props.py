# Night 3 map: reduce quindejason's FNAF 3 map (own work only) to Roblox chunks.
# Run headless on a COPY: blender -b map_src.blend --python export.py
import bpy, bmesh, mathutils, json, os, re, math, sys
from collections import defaultdict

W = os.path.dirname(bpy.data.filepath)
OUT = os.path.join(W, "out_props"); os.makedirs(OUT, exist_ok=True)
BUDGET = int(os.environ.get("N3_BUDGET", "160000"))
CHUNK_MAX = 9000            # tris per MeshPart (Roblox cap 20k; stay well under)
CELL = 150.0                # Blender units per spatial cell (~52 studs)
S = 0.35                    # studs per Blender unit (doors 31.5 -> 11 studs, like Night 1)
FLOOR_Z = -7.2              # pizzeria floor top -> Roblox Y = 0
TEX_MAX = 512

RIP_NAME = re.compile(r"^(gotham_|city_|lv_|ex01_|afr_|arg_|tx_|abnd_|env_|char_mat|mi_|t_[a-z]|sm_|icbm_|pn_|oil_puddle|bar_sleazy|striptease|sleazy_|market_signs|farmersmarket|exterior_commercial|det_ceiling|ind_emergency|tech_|metal_columnsupport|fus_|s_fb_|generator_electric|brokenglass|obj_crate|plant_jug|inst_|switchboard|shatteredmonitor|monitor_board|01_-_default|lampadafull|phonediff|speaker\.png|ceiling2d)", re.I)
RIP_MAT = re.compile(r"^(env_mat|mi_|char_mat|animatronic parts|suit|puppet mask)", re.I)
STRUCT_COLS = {"Walls", "Floor and ceiling", "Door", "Grilles", "Vents partition", "Vents Structure", "Metal", "Structure2"}
BOX_COLS = {"Walls", "Floor and ceiling", "Structure2"}   # flagged pieces here become plain boxes
NO_COLLIDE = re.compile(r"(wire|paper|papper|star|cobweb|trash|grille|pipe|light|lamp|sign|poster|cable)", re.I)

TEXRIP = re.compile(r"^(lv_|abnd_|afr_|mi_|t_[a-z]|gotham_|city_|arg_|tx_)", re.I)
HARD = re.compile(r"^(gotham_|city_|cityassetset|abnd_|afr_|lv_|sm_merged_|arg_|det_|sk_)", re.I)
HARD_MAT = re.compile(r"^$^")
def hard(o):
    for n in (o.name, o.data.name):
        if HARD.match(n): return n
    for sl in o.material_slots:
        if sl.material and HARD_MAT.match(sl.material.name): return sl.material.name
    return None
def images_of(m):
    if not m or not m.use_nodes: return []
    return [n.image.name for n in m.node_tree.nodes if n.type == 'TEX_IMAGE' and n.image]

# quindejason confirmed (7 Dec 2026) these office-table models are their own work
OWN_OBJ = {'ENV_MOD_Bobble_Head_Bonnie_Body.mo', 'ENV_MOD_Bobble_Head_Chica_Body.mo', 'ENV_MOD_Bobble_Head_Freddy_Body.mo',
           'fnaf3_monitor_board', 'fnaf3_monitor_board_vent', 'fnaf_2_office_desk_table'}
OWN_MAT = {'ENV_MAT_Bobble_Heads', 'ENV_MAT_Office03_Desk', 'Char_Mat_New_Buttons', 'Monitor_Board_Office03_A',
           'Monitor_Board_Office03_B', 'Monitor_Board_Office03_B_Green_Light', 'Monitor_Board_Office03_B_Vent_Light'}
def flagged(o):
    if o.name in OWN_OBJ: return None
    if any(md.type == 'ARMATURE' for md in o.modifiers): return "skinned"
    col = o.users_collection[0].name
    if col.startswith("Stand") or col == "Empty for Stand": return "stand"
    for n in (o.name, o.data.name):
        if RIP_NAME.match(n): return n
    for s in o.material_slots:
        m = s.material
        if not m: continue
        if RIP_MAT.match(m.name): return m.name
        for im in images_of(m):
            if RIP_NAME.match(im): return im
    return None

def to_rbx(v):  # Blender world -> Roblox studs
    return [round(v[0] * S, 3), round((v[2] - FLOOR_Z) * S, 3), round(-v[1] * S, 3)]

# ---------- material handling: direct texture or flat colour ----------
OVERRIDE = {'GREEN_ARCADE_MACHINE': [0.03, 0.22, 0.07]}  # its texture is a UV test grid
def mat_info(m):
    if m is not None and m.name in OVERRIDE: return {'kind': 'flat', 'color': OVERRIDE[m.name]}
    if m is None: return {"kind": "flat", "color": [0.6, 0.6, 0.6]}
    if not m.use_nodes: return {"kind": "flat", "color": list(m.diffuse_color[:3])}
    b = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if not b: return {"kind": "flat", "color": [0.5, 0.5, 0.5]}
    s = b.inputs["Base Color"]
    if not s.is_linked: return {"kind": "flat", "color": list(s.default_value[:3])}
    if m.name in OWN_MAT:
        im = next((x.image for x in m.node_tree.nodes if x.type == 'TEX_IMAGE' and x.image and 'basecolor' in x.image.name.lower()), None)
        if im and im.size[0] > 0: return {"kind": "tex", "image": im.name}
    n = s.links[0].from_node
    if n.type == 'TEX_IMAGE' and n.image and n.image.size[0] > 0 and (not TEXRIP.match(n.image.name)) and "dirtmap" not in n.image.name.lower():
        return {"kind": "tex", "image": n.image.name}
    # mixed / procedural: find a flat colour somewhere upstream
    stack, seen = [n], set()
    while stack:
        x = stack.pop()
        if x.name in seen: continue
        seen.add(x.name)
        if x.type == 'RGB': return {"kind": "flat", "color": list(x.outputs[0].default_value[:3])}
        for i in x.inputs:
            if i.is_linked: stack.append(i.links[0].from_node)
            elif i.type == 'RGBA' and x.type in ('MIX', 'MIX_RGB'):
                c = list(i.default_value[:3])
                if max(c) - min(c) > 0.02 or 0.05 < sum(c) / 3 < 0.95: return {"kind": "flat", "color": c}
    if n.type == 'TEX_IMAGE' and n.image and n.image.size[0] > 0:
        px = n.image.pixels[:]  # average colour of the image
        k = max(1, len(px) // 4 // 4096)
        r = g = bl = c = 0
        for i in range(0, len(px), 4 * k): r += px[i]; g += px[i + 1]; bl += px[i + 2]; c += 1
        return {"kind": "flat", "color": [r / c, g / c, bl / c]}
    return {"kind": "flat", "color": [0.45, 0.45, 0.45]}

# ---------- enable every collection, pick objects ----------
def unexclude(lc):
    if lc.collection.name != "Empty for Stand": lc.exclude = False
    for c in lc.children: unexclude(c)
unexclude(bpy.context.view_layer.layer_collection)
bpy.context.view_layer.update()

objs = [o for o in bpy.data.objects if o.type == 'MESH' and not o.hide_render]
keep, boxes, dropped, placeholders = [], [], defaultdict(int), []
for o in objs:
    f = flagged(o)
    col = o.users_collection[0].name
    if col == 'Chain Link Fence Panel':
        pts = [o.matrix_world @ mathutils.Vector(c) for c in o.bound_box]
        mn = [min(p[i] for p in pts) for i in range(3)]; mx = [max(p[i] for p in pts) for i in range(3)]
        c = mathutils.Vector([(mn[i] + mx[i]) / 2 for i in range(3)])
        boxes.append({'src': o.name, 'kind': 'fence', 'center': to_rbx(c), 'size': [round(max(0.2, (mx[0] - mn[0]) * S), 3), round((mx[2] - mn[2]) * S, 3), round(max(0.2, (mx[1] - mn[1]) * S), 3)]})
        continue
    if f is None or hard(o) or (col in BOX_COLS and not re.match(r"^(s_fb_|stage_sleazy)", o.name, re.I)): continue
    keep.append(o); continue
    if col in BOX_COLS:
        pts = [o.matrix_world @ mathutils.Vector(c) for c in o.bound_box]
        mn = [min(p[i] for p in pts) for i in range(3)]; mx = [max(p[i] for p in pts) for i in range(3)]
        c = mathutils.Vector([(mn[i] + mx[i]) / 2 for i in range(3)])
        boxes.append({"src": o.name, "center": to_rbx(c), "size": [round((mx[0] - mn[0]) * S, 3), round((mx[2] - mn[2]) * S, 3), round((mx[1] - mn[1]) * S, 3)]})
    else:
        dropped[col] += 1
        pts = [o.matrix_world @ mathutils.Vector(c) for c in o.bound_box]
        mn = [min(p[i] for p in pts) for i in range(3)]; mx = [max(p[i] for p in pts) for i in range(3)]
        size = [(mx[0] - mn[0]) * S, (mx[2] - mn[2]) * S, (mx[1] - mn[1]) * S]
        if max(size) > 0.8 and not re.search(r'(wire|cable|cobweb|pipe 0|grille)', col, re.I):
            c = mathutils.Vector([(mn[i] + mx[i]) / 2 for i in range(3)])
            placeholders.append({'src': o.name, 'col': col, 'center': to_rbx(c), 'size': [round(max(0.2, x), 2) for x in size]})
print("keep", len(keep), "boxes", len(boxes), "dropped", sum(dropped.values()))

# ---------- per-object decimation budget ----------
def tri(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)
tris = {o.name: tri(o) for o in keep}
def target(t, k): return t if t <= 24 else min(t, 24 + k * math.sqrt(t - 24))
lo, hi = 0.0, 2000.0
for _ in range(50):
    k = (lo + hi) / 2
    if sum(target(t, k) for t in tris.values()) > BUDGET: hi = k
    else: lo = k
K = lo
print("raw tris", sum(tris.values()), "k", round(K, 2), "planned", int(sum(target(t, K) for t in tris.values())))

dg = bpy.context.evaluated_depsgraph_get()
sc = bpy.context.scene
mats = {}
# buckets: (struct?, cell, material name) -> list of (bmesh-able mesh)
buckets = defaultdict(list)
colliders = []
objstats = []
for o in keep:
    t = tris[o.name]
    ratio = target(t, K) / t if t else 1
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    me.transform(o.matrix_world)
    if ratio < 0.98:  # weld split corners first, or Decimate cannot collapse anything (skill trap 0)
        wb_ = bmesh.new(); wb_.from_mesh(me)
        bmesh.ops.remove_doubles(wb_, verts=wb_.verts[:], dist=0.002)
        wb_.to_mesh(me); wb_.free()
    tmp = bpy.data.objects.new("tmp", me); sc.collection.objects.link(tmp)
    if ratio < 0.98:
        md = tmp.modifiers.new("dec", 'DECIMATE'); md.ratio = ratio; md.use_collapse_triangulate = True
        d2 = bpy.context.evaluated_depsgraph_get(); d2.update()
        me2 = bpy.data.meshes.new_from_object(tmp.evaluated_get(d2))
        got = sum(len(p.vertices) - 2 for p in me2.polygons)
        if got > 2 * target(t, K) and max(o.dimensions) < 15:
            # non-manifold junk the collapse can't touch: small prop -> convex shell, then collapse
            hb = bmesh.new(); hb.from_mesh(me)
            res = bmesh.ops.convex_hull(hb, input=hb.verts[:])
            junk = set(res['geom_interior']) | set(res['geom_unused'])
            bmesh.ops.delete(hb, geom=[v for v in junk if isinstance(v, bmesh.types.BMVert)], context='VERTS')
            bmesh.ops.delete(hb, geom=[v for v in hb.verts if not v.link_faces], context='VERTS')
            hb.to_mesh(me2); hb.free()
            tmp.modifiers.clear(); tmp.data = me2
            bpy.data.meshes.remove(me); me = None
            md = tmp.modifiers.new("dec", 'DECIMATE'); md.ratio = min(1.0, target(t, K) / max(1, len(me2.polygons)))
            d2 = bpy.context.evaluated_depsgraph_get(); d2.update()
            me3 = bpy.data.meshes.new_from_object(tmp.evaluated_get(d2))
            bpy.data.objects.remove(tmp); bpy.data.meshes.remove(me2)
            me = me3
        else:
            bpy.data.objects.remove(tmp); bpy.data.meshes.remove(me)
            me = me2
    else:
        bpy.data.objects.remove(tmp)
    objstats.append((sum(len(p.vertices) - 2 for p in me.polygons), int(target(t, K)), t, o.name, o.users_collection[0].name, round(max(o.dimensions), 1)))
    col = o.users_collection[0].name
    is_struct = False
    # split faces by material into buckets keyed by cell of the object's centre
    cen = sum((mathutils.Vector(v.co) for v in me.vertices), mathutils.Vector()) / max(1, len(me.vertices))
    cell = (int(math.floor(cen.x / CELL)), int(math.floor(cen.y / CELL)), int(math.floor(cen.z / 60.0)))
    slot_names = [(s.material.name if s.material else "<none>") for s in o.material_slots] or ["<none>"]
    for s in o.material_slots:
        if s.material and s.material.name not in mats: mats[s.material.name] = mat_info(s.material)
    mats.setdefault("<none>", mat_info(None))
    buckets_local = defaultdict(list)
    for p in me.polygons:
        buckets_local[slot_names[min(p.material_index, len(slot_names) - 1)]].append(p.index)
    for mname, faces in buckets_local.items():
        buckets[(is_struct, cell, mname)].append((me, faces))
    # simple box collider for solid props
    if not is_struct and not NO_COLLIDE.search(o.name + " " + col):
        pts = [mathutils.Vector(v.co) for v in me.vertices]
        if pts:
            mn = [min(p[i] for p in pts) for i in range(3)]; mx = [max(p[i] for p in pts) for i in range(3)]
            size = [(mx[0] - mn[0]) * S, (mx[2] - mn[2]) * S, (mx[1] - mn[1]) * S]
            if 1.2 < max(size) < 40 and min(size) > 0.4:
                c = mathutils.Vector([(mn[i] + mx[i]) / 2 for i in range(3)])
                colliders.append({"src": o.name, "center": to_rbx(c), "size": [round(x, 3) for x in size]})

for r in sorted(objstats, reverse=True)[:25]: print('OBJ', r)
# ---------- build chunk meshes ----------
def build(parts, name):
    bm = bmesh.new()
    for me, faces in parts:
        tbm = bmesh.new(); tbm.from_mesh(me)
        keepset = set(faces)
        bmesh.ops.delete(tbm, geom=[f for f in tbm.faces if f.index not in keepset], context='FACES')
        tmpme = bpy.data.meshes.new("t"); tbm.to_mesh(tmpme); tbm.free()
        bm.from_mesh(tmpme); bpy.data.meshes.remove(tmpme)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    return bm

def split(bm, limit):
    """Split a bmesh into pieces of at most `limit` faces along the longest axis."""
    if len(bm.faces) <= limit: return [bm]
    cs = [f.calc_center_median() for f in bm.faces]
    mn = [min(c[i] for c in cs) for i in range(3)]; mx = [max(c[i] for c in cs) for i in range(3)]
    ax = max(range(3), key=lambda i: mx[i] - mn[i])
    order = sorted(range(len(cs)), key=lambda i: cs[i][ax])
    half = set(order[: len(order) // 2])
    out = []
    for side in (True, False):
        nb = bm.copy()
        nb.faces.ensure_lookup_table()
        bmesh.ops.delete(nb, geom=[f for f in nb.faces if (f.index in half) != side], context='FACES')
        out += split(nb, limit)
    bm.free()
    return out

chunks = []
files = defaultdict(list)   # cell -> chunk object names
for (is_struct, cell, mname), parts in buckets.items():
    bm = build(parts, mname)
    if not bm.faces: bm.free(); continue
    pieces = split(bm, CHUNK_MAX)
    safe = re.sub(r"[^A-Za-z0-9]+", "", mname)[:20] or "mat"
    for i, pb in enumerate(pieces):
        nm = f"Q_{cell[0]}_{cell[1]}_{cell[2]}_{safe}_{i}"
        me = bpy.data.meshes.new(nm); pb.to_mesh(me); pb.free()
        m = bpy.data.materials.get(mname)
        if m: me.materials.append(m)
        ob = bpy.data.objects.new(nm, me); sc.collection.objects.link(ob)
        pts = [mathutils.Vector(v.co) for v in me.vertices]
        mn = [min(p[i] for p in pts) for i in range(3)]; mx = [max(p[i] for p in pts) for i in range(3)]
        c = mathutils.Vector([(mn[i] + mx[i]) / 2 for i in range(3)])
        fkey = f"{cell[0]}_{cell[1]}_{cell[2]}"
        files[fkey].append(nm)
        chunks.append({"name": nm, "file": f"N3P_{fkey}.glb", "struct": is_struct, "material": mname,
                       "center": to_rbx(c), "size": [round((mx[0] - mn[0]) * S, 3), round((mx[2] - mn[2]) * S, 3), round((mx[1] - mn[1]) * S, 3)],
                       "tris": len(me.polygons)})
print("chunks", len(chunks), "tris", sum(c["tris"] for c in chunks), "files", len(files))

# ---------- textures: downscale ones we keep; drop texture on flat-colour materials ----------
for mname, info in mats.items():
    m = bpy.data.materials.get(mname)
    if not m or not m.use_nodes: continue
    b = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if not b: continue
    if info["kind"] == "flat":
        for l in list(b.inputs["Base Color"].links): m.node_tree.links.remove(l)
        b.inputs["Base Color"].default_value = (*info["color"], 1)
    else:
        im = bpy.data.images[info["image"]]
        tn = next((x for x in m.node_tree.nodes if x.type == 'TEX_IMAGE' and x.image == im), None)
        if tn:
            for l in list(b.inputs["Base Color"].links): m.node_tree.links.remove(l)
            m.node_tree.links.new(tn.outputs[0], b.inputs["Base Color"])
        if max(im.size) > TEX_MAX:
            f = TEX_MAX / max(im.size); im.scale(max(1, int(im.size[0] * f)), max(1, int(im.size[1] * f)))
    for inp in ("Normal", "Metallic", "Roughness", "Alpha", "Emission Color"):
        if inp in b.inputs:
            for l in list(b.inputs[inp].links): m.node_tree.links.remove(l)

# ---------- export one GLB per cell, in studs, Roblox axes handled by glTF Y-up ----------
chunk_objs = {c["name"]: bpy.data.objects[c["name"]] for c in chunks}
for ob in chunk_objs.values():
    ob.data.transform(mathutils.Matrix.Translation((0, 0, -FLOOR_Z)))
    ob.data.transform(mathutils.Matrix.Scale(S, 4))
for fkey, names in files.items():
    bpy.ops.object.select_all(action='DESELECT')
    for n in names: chunk_objs[n].select_set(True)
    bpy.context.view_layer.objects.active = chunk_objs[names[0]]
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, f"N3P_{fkey}.glb"), export_format='GLB', use_selection=True,
                              export_image_format='JPEG', export_apply=False, export_materials='EXPORT')

lights = []
for o in bpy.data.objects:
    if o.type == 'LIGHT' and not o.hide_render:
        lights.append({"name": o.name, "type": o.data.type, "pos": to_rbx(o.matrix_world.translation),
                       "color": list(o.data.color), "power": o.data.energy})
json.dump({"scale": S, "chunks": chunks, "boxes": boxes, "colliders": colliders, "lights": lights,
           "materials": mats, "dropped": dropped, "placeholders": placeholders}, open(os.path.join(OUT, "manifest.json"), "w"), indent=1)
sizes = {f: os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT) if f.endswith(".glb")}
print("glb files", len(sizes), "MB total", round(sum(sizes.values()) / 1e6, 1), "max MB", round(max(sizes.values()) / 1e6, 1))
print("placeholders", len(placeholders)); print("boxes", len(boxes), "colliders", len(colliders), "lights", len(lights))
print("DONE")

"""blender -b <blend> --python render.py -- <workdir> <mode> <out.png> [views..]   mode: ids (flat colours by part) or tex (painted maps)"""
import bpy, sys, os, math
import numpy as np
from mathutils import Matrix, Vector
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import walkie_sdf as S
a = sys.argv[sys.argv.index("--") + 1:]
OUT, MODE, PNG = a[0], a[1], a[2]
VIEWS = a[3:] or ["ref"]
sc = bpy.context.scene
YAW, ROLL, PITCH = math.radians(20), math.radians(9.5), math.radians(2)
RES = (512, 570)
V = {  # yaw, pitch, roll, centre z, ortho size
    "ref": None, "front": (0, 0, 0, 6.6, 14.6), "right": (90, 0, 0, 6.6, 14.6), "left": (-90, 0, 0, 6.6, 14.6), "back": (180, 0, 0, 6.6, 14.6),
    "q": (35, 18, 0, 6.5, 15.5), "backq": (150, 14, 0, 6.5, 15.5), "top": (15, 55, 0, 6, 13), "face": (14, 4, 0, 7.2, 6.4), "grille": (24, 0, 0, 2.9, 6.6), "backc": (172, 6, 0, 6.2, 7.5)}
def srgb(c): return [(x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4) for x in c]
COL = [srgb(c) for c in ((.77, .48, .13), (.87, .71, .48), (.17, .15, .16), (.17, .15, .16), (.5, .48, .45), (.2, .18, .19))]
objs = [o for o in bpy.data.objects if o.type == "MESH"]
use = [o for o in objs if o.name.startswith("hi_" if MODE == "ids" else ("low_", "glow_lamp"))]
for o in objs: o.hide_render = o not in use
def simple(name, base=None, attr=None, rough=.45):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); b.inputs["Roughness"].default_value = rough
    if attr:
        n = nt.nodes.new("ShaderNodeVertexColor"); n.layer_name = attr; nt.links.new(n.outputs["Color"], b.inputs["Base Color"])
    else: b.inputs["Base Color"].default_value = (*base, 1)
    return m
if MODE == "ids":
    o = bpy.data.objects["hi_shell"]; me = o.data
    co = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3)
    i = S.ids(*co.T); c = np.ones((len(co), 4), np.float32); c[:, :3] = np.array(COL)[i]
    at = me.color_attributes.new("c", "FLOAT_COLOR", "POINT"); at.data.foreach_set("color", c.ravel())
    o.data.materials.clear(); o.data.materials.append(simple("s", attr="c"))
    for n, c in (("hi_antenna", (.03, .026, .03)), ("hi_knob", (.03, .026, .03)), ("hi_talk", (.55, .03, .04))):
        bpy.data.objects[n].data.materials.append(simple(n, c))
else:
    m = bpy.data.materials.new("tex"); m.use_nodes = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    def img(f, data):
        n = nt.nodes.new("ShaderNodeTexImage"); n.image = bpy.data.images.load(os.path.join(OUT, f)); n.image.colorspace_settings.name = "Non-Color" if data else "sRGB"; return n
    nt.links.new(img("color.png", 0).outputs["Color"], b.inputs["Base Color"])
    nt.links.new(img("rough.png", 1).outputs["Color"], b.inputs["Roughness"])
    nt.links.new(img("metal.png", 1).outputs["Color"], b.inputs["Metallic"])
    nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(img("normal.png", 1).outputs["Color"], nm.inputs["Color"]); nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    for o in use: o.data.materials.clear(); o.data.materials.append(m)
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.clip_end = 200
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (.045, .05, .065, 1); bg.inputs[1].default_value = 3.2
if VIEWS == ["ref"]:
    lp = w.node_tree.nodes.new("ShaderNodeLightPath"); mx = w.node_tree.nodes.new("ShaderNodeMixRGB"); mx.inputs[1].default_value = (.045, .05, .065, 1); mx.inputs[2].default_value = (.0025, .0025, .003, 1)
    w.node_tree.links.new(lp.outputs["Is Camera Ray"], mx.inputs[0]); w.node_tree.links.new(mx.outputs[0], bg.inputs[0])
rig = bpy.data.objects.new("rig", None); sc.collection.objects.link(rig)
def area(loc, size, e, col):
    l = bpy.data.lights.new("l", "AREA"); l.size = size; l.energy = e; l.color = col
    o = bpy.data.objects.new("l", l); sc.collection.objects.link(o); o.location = loc; o.parent = rig
    o.rotation_euler = (Vector((0, 0, 6)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
area((-9, -13, 17), 6, 3200, (1, .93, .82)); area((10, -10, 5), 8, 500, (.8, .87, 1)); area((8, 10, 12), 6, 1500, (.75, .85, 1))
r = sc.render; r.engine = "CYCLES"; sc.cycles.samples = 24; sc.cycles.use_denoising = True
sc.view_settings.view_transform = "Standard"; r.resolution_x, r.resolution_y = RES; r.film_transparent = False
tiles = []
for v in VIEWS:
    if v == "ref": yaw, pit, roll = YAW, PITCH, ROLL; ctr = Vector((math.cos(YAW) * .23, math.sin(YAW) * .23, 5.83)); size = 14.25
    else:
        y, p, ro, cz, size = V[v]; yaw, pit, roll = map(math.radians, (y, p, ro)); ctr = Vector((0, 0, cz))
    d = Vector((math.sin(yaw) * math.cos(pit), -math.cos(yaw) * math.cos(pit), math.sin(pit)))
    M = (-d).to_track_quat("-Z", "Y").to_matrix().to_4x4() @ Matrix.Rotation(roll, 4, "Z")
    M.translation = ctr + d * 40
    cam.matrix_world = M; cam.data.ortho_scale = size
    rig.rotation_euler = (0, 0, yaw)
    f = PNG + "_v.png"; r.filepath = f; bpy.ops.render.render(write_still=True)
    im = bpy.data.images.load(f); px = np.empty(RES[0] * RES[1] * 4, np.float32); im.pixels.foreach_get(px); bpy.data.images.remove(im)
    tiles.append(px.reshape(RES[1], RES[0], 4))
if VIEWS == ["ref"]:
    im = bpy.data.images.load(os.path.join(os.path.dirname(OUT), "ref5x.png")); im.scale(*RES); px = np.empty(RES[0] * RES[1] * 4, np.float32); im.pixels.foreach_get(px)
    ref = px.reshape(RES[1], RES[0], 4); tiles = [ref, tiles[0], ref * .5 + tiles[0] * .5]
sheet = np.concatenate(tiles, 1) if len(tiles) < 5 else np.concatenate([np.concatenate(tiles[len(tiles) // 2:], 1), np.concatenate(tiles[:len(tiles) // 2], 1)], 0)[::1]
im = bpy.data.images.new("s", sheet.shape[1], sheet.shape[0]); im.pixels.foreach_set(sheet.astype(np.float32).ravel()); im.filepath_raw = PNG; im.file_format = "PNG"; im.save()
print("wrote", PNG)

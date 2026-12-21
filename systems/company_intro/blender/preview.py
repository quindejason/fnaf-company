# Render-check the office from the four cutscene camera angles into one contact sheet (shots/blender_sheet.png).
import bpy, math, numpy as np, os
from mathutils import Vector

DIR = os.path.join(os.environ.get("FNAF_REPO", os.path.join(os.path.expanduser("~"), "Documents", "RobloxPC", "fnaf-company")), "systems", "company_intro", "shots")  # set FNAF_REPO to your clone
os.makedirs(DIR, exist_ok=True)
sc = bpy.context.scene
for o in list(bpy.data.objects):
    if o.type in ("CAMERA", "LIGHT"):
        bpy.data.objects.remove(o, do_unlink=True)

def light(kind, loc, color, power, size=0.4):
    l = bpy.data.lights.new("L", kind); l.color = color; l.energy = power
    if kind == "POINT": l.shadow_soft_size = size
    else: l.size = size
    o = bpy.data.objects.new("L", l); o.location = loc; sc.collection.objects.link(o)

light("POINT", (-2.6, 1.9, 4.5), (1, 0.72, 0.4), 260)
light("POINT", (0, 3.5, 10.8), (0.75, 0.85, 1), 420, 2)
light("POINT", (6, 8.6, 6.5), (0.3, 0.45, 1), 220, 1.5)
light("POINT", (8.45, 12.0, 7.4), (1, 0.8, 0.45), 120)
light("POINT", (2, -6, 8), (1, 0.85, 0.7), 260, 2)
sc.world = sc.world or bpy.data.worlds.new("W")
sc.world.use_nodes = True
bg = next(n for n in sc.world.node_tree.nodes if n.type == "BACKGROUND")
bg.inputs["Color"].default_value = (0.01, 0.012, 0.02, 1)
try: sc.render.engine = "BLENDER_EEVEE"
except TypeError: pass
sc.eevee.use_gtao = True; sc.eevee.use_soft_shadows = True
sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = 640, 360, 100
cam = bpy.data.cameras.new("C"); cam.sensor_fit = "VERTICAL"
co = bpy.data.objects.new("C", cam); sc.collection.objects.link(co); sc.camera = co
SHOTS = bpy.app.driver_namespace.get("SHOTS") or [
    ((3.5, -8.6, 7.0), (-0.8, 4, 4.0), 58), ((2.6, -6.0, 6.4), (-3.2, 8, 5.6), 50),
    ((-1.6, 0.2, 5.6), (0.1, 5.2, 4.9), 45), ((1.0, -1.6, 7.6), (1.1, 1.3, 3.2), 45)]
sheet = np.zeros((720, 1280, 4), dtype=np.float32)
for i, (p, t, fov) in enumerate(SHOTS):
    co.location = p
    co.rotation_euler = (Vector(t) - Vector(p)).to_track_quat("-Z", "Y").to_euler()
    cam.angle_y = math.radians(fov)
    path = os.path.join(DIR, "_tmp.png")
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(path)
    px = np.empty(640 * 360 * 4, dtype=np.float32); img.pixels.foreach_get(px)
    bpy.data.images.remove(img)
    row, c = 1 - i // 2, i % 2
    sheet[row * 360:(row + 1) * 360, c * 640:(c + 1) * 640] = px.reshape(360, 640, 4)
os.remove(path)
out = bpy.data.images.new("sheet", 1280, 720, alpha=True)
out.pixels.foreach_set(sheet.ravel())
out.filepath_raw = os.path.join(DIR, "blender_sheet.png"); out.file_format = "PNG"; out.save()
bpy.data.images.remove(out)
print("ok")

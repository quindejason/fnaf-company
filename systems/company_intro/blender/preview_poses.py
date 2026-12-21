# Contact sheet of key poses through the matching cutscene camera (shots/blender_poses.png).
import bpy, math, numpy as np, os
from mathutils import Vector
G = bpy.app.driver_namespace
DIR = os.path.join(os.environ.get("FNAF_REPO", os.path.join(os.path.expanduser("~"), "Documents", "RobloxPC", "fnaf-company")), "systems", "company_intro", "shots")  # set FNAF_REPO to your clone
sc, co = bpy.context.scene, bpy.context.scene.camera
W = ((3.5, -8.6, 7.0), (-0.8, 4, 4.0), 58); MAP = ((2.6, -6.0, 6.4), (-3.2, 8, 5.6), 50)
CL = ((-1.6, 0.2, 5.6), (0.1, 5.2, 4.9), 45); FRONT = ((0, -3.5, 5.8), (0, 5.2, 4.3), 45)
want = [(0, W), (7, MAP), (12, CL), (14, FRONT), (17, CL), (20, W)]
sheet = np.zeros((720, 1440, 4), dtype=np.float32)
sc.render.resolution_x, sc.render.resolution_y = 480, 360
for i, (k, (p, t, fov)) in enumerate(want):
    G["pose"](G["KEYS"][k][1])
    co.location = p
    co.rotation_euler = (Vector(t) - Vector(p)).to_track_quat("-Z", "Y").to_euler()
    co.data.angle_y = math.radians(fov)
    path = os.path.join(DIR, "_tmp.png"); sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(path)
    px = np.empty(480 * 360 * 4, dtype=np.float32); img.pixels.foreach_get(px); bpy.data.images.remove(img)
    row, c = 1 - i // 3, i % 3
    sheet[row * 360:(row + 1) * 360, c * 480:(c + 1) * 480] = px.reshape(360, 480, 4)
os.remove(path)
out = bpy.data.images.new("sheet", 1440, 720, alpha=True); out.pixels.foreach_set(sheet.ravel())
out.filepath_raw = os.path.join(DIR, "blender_poses.png"); out.file_format = "PNG"; out.save(); bpy.data.images.remove(out)
G["pose"](G["solve"]())
print("ok")

"""blender -b walkie.blend --python held_preview.py -- <workdir> <out.png>   the poses of Story.BearWalkie seen through the game's camera (FOV 70)"""
import bpy, sys, os, math
import numpy as np
from mathutils import Matrix
a = sys.argv[sys.argv.index("--") + 1:]; OUT, DEST = a; K = .1155
sys.argv = ["x", "--", OUT, "tex", DEST + "_tmp.png", "front"]
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "render.py")).read())
POSES = eval(os.environ.get("POSES") or "dict(low=(-1.5,-2.15,-2.3,-8,18,-7), listen=(-1.42,-1.62,-2.2,-5,15,-9), talk=(-1.2,-1.41,-1.9,-3,11,-8), show=(-.6,-1.2,-1.62,-2,7,-9))")
cam.data.type = "PERSP"; cam.data.sensor_fit = "VERTICAL"; cam.data.angle = math.radians(70); cam.matrix_world = Matrix.Rotation(math.radians(90), 4, "X")
r.resolution_x, r.resolution_y = 724, 382
R = lambda ax, d: Matrix.Rotation(math.radians(d), 4, ax)
C = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))                    # Roblox camera space -> Blender
L = Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1))) @ Matrix.Scale(K, 4)  # Blender prop -> Roblox prop
rig.rotation_euler = (0, 0, 0); rig.scale = (.2,) * 3; rig.location = (0, 2.4, -2)
for l in bpy.data.lights: l.energy *= .012
rest = {o.name: o.matrix_world.copy() for o in use}; tiles = []
for n, (x, y, z, rx, ry, rz) in POSES.items():
    T = Matrix.Translation((x, y, z)) @ R("X", rx) @ R("Y", 180 + ry) @ R("Z", -rz)
    for o in use: o.matrix_world = C @ T @ L @ rest[o.name]
    f = DEST + "_h.png"; r.filepath = f; bpy.ops.render.render(write_still=True)
    im = bpy.data.images.load(f); px = np.empty(724 * 382 * 4, np.float32); im.pixels.foreach_get(px); bpy.data.images.remove(im); tiles.append(px.reshape(382, 724, 4))
s = np.concatenate([np.concatenate(tiles[2:], 1), np.concatenate(tiles[:2], 1)], 0)
im = bpy.data.images.new("s2", s.shape[1], s.shape[0]); im.pixels.foreach_set(s.astype(np.float32).ravel()); im.filepath_raw = DEST; im.file_format = "PNG"; im.save()

# A grey-box copy of the boss and his office at the exact Studio sizes, to judge poses in Blender. Needs actor.py + performance.py.
import numpy as np
def clear():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    for m in list(bpy.data.meshes): bpy.data.meshes.remove(m)
def mat(n, c):
    m = bpy.data.materials.get(n) or bpy.data.materials.new(n); m.diffuse_color = (*c, 1); return m
OBJ = []
def add(name, joint, size, m, color, shape="box", bev=0.06):
    if shape == "box": bpy.ops.mesh.primitive_cube_add(size=1)
    elif shape == "cylx": bpy.ops.mesh.primitive_cylinder_add(vertices=28, radius=0.5, depth=1, rotation=(0, math.pi / 2, 0))
    elif shape == "cyly": bpy.ops.mesh.primitive_cylinder_add(vertices=36, radius=0.5, depth=1, rotation=(math.pi / 2, 0, 0))
    o = bpy.context.object; bpy.ops.object.transform_apply(rotation=True)
    o.name = name; o.data.transform(CI @ M.Identity(4) if False else M.Diagonal((*size, 1)))
    # mesh is in Studio axes; the world matrix carries it to Blender axes
    if bev:
        b = o.modifiers.new("b", "BEVEL"); b.width = bev; b.segments = 3
    o.data.materials.append(mat("%s_%.2f%.2f%.2f" % (name, *color), color))
    o["rest"] = [list(r) for r in m]; o["joint"] = joint or ""
    o.matrix_world = C @ m; OBJ.append(o); return o
SKIN, SUIT, SHIRT, BLK = (0.96, 0.8, 0.19), (0.13, 0.15, 0.22), (0.75, 0.77, 0.8), (0.03, 0.03, 0.035)
def studio(rows):
    for name, j, size, c in rows:
        x, y, z, *r = c
        m = M(((r[0], r[1], r[2], x), (r[3], r[4], r[5], y), (r[6], r[7], r[8], z), (0, 0, 0, 1)))
        if name in ("HumanoidRootPart", "Head", "Handle") or name.startswith("Phone"): continue
        jt = {"LeftHand": "HandL", "RightHand": "HandR"}.get(name, j)
        if name == "ClassicHead": add(name, jt, (1.4375, 1.4375, 1.4375), m, SKIN, "cyly", 0.22)
        else: add(name, jt, size, m, SKIN if "Hand" in name else SUIT, bev=0.09)
def build(rows):
    clear(); OBJ.clear(); studio(rows)
    add("Brim", "Head", (1.95, 0.1, 2.3), T((0, 5.98, -5.24)), BLK, "cyly", 0.03)
    add("Crown", "Head", (1.3, 0.7, 1.45), T((0, 6.3, -5.24)), BLK, "cyly", 0.1)
    for sx in (-1, 1): add("Eye", "Head", (0.12, 0.2, 0.05), T((sx * 0.24, 5.5, -4.60)), BLK, bev=0)
    add("Mouth", "Head", (0.42, 0.06, 0.05), T((0, 5.08, -4.60)), BLK, bev=0)
    # receiver: x ear -> , y back
    add("Bar", "Phone", (0.98, 0.2, 0.24), T((0, 0.07, 0)), BLK, bev=0.07)
    for s in (-1, 1):
        add("Cup", "Phone", (0.42, 0.24, 0.42), T((s * 0.46, -0.04, 0)), BLK, "cyly", 0.05)
        add("Pad", "Phone", (0.3, 0.06, 0.3), T((s * 0.46, -0.18, 0)), (0.2, 0.2, 0.22), "cyly", 0)
    wood = (0.2, 0.12, 0.09)
    add("Desk", None, (9.6, 0.3, 3.8), T((0, 3.05, -2)), wood); add("DeskF", None, (9.2, 2.8, 0.3), T((0, 1.5, -0.3)), wood)
    add("Base", None, (1.2, 0.36, 0.94), T((1.55, 3.38, -2.9)), BLK); add("Cradle", None, (0.4, 0.28, 0.9), T((2.5, 3.34, -2.92)), BLK)
    add("Map", None, (7.4, 5.6, 0.2), T((-5.5, 6.9, -9.7)), (0.75, 0.65, 0.4))
    add("Window", None, (8.6, 6.1, 0.2), T((6, 6.6, -10)), (0.1, 0.15, 0.4)); add("Wall", None, (24, 12, 0.2), T((0, 6, -10.1)), (0.25, 0.22, 0.2)); add("Floor", None, (24, 0.2, 20), T((0, -0.1, 0)), (0.12, 0.1, 0.1))
    add("ChairB", "Root", (2.7, 3.6, 0.5), T((0, 4.2, -6.4)), (0.1, 0.06, 0.05), bev=0.15)
    add("GuestHead", None, (1.2, 1.2, 1.2), T((0, 5.0, 3.0)), (0.6, 0.6, 0.65), "cyly", 0.2); add("GuestBody", None, (2, 2, 1), T((0, 3.4, 3.0)), (0.3, 0.32, 0.4))
    cd = bpy.data.cameras.new("Cam"); co = bpy.data.objects.new("Cam", cd); bpy.context.collection.objects.link(co); bpy.context.scene.camera = co
    s = bpy.context.scene; s.render.engine = "BLENDER_WORKBENCH"; s.display.shading.light = "STUDIO"; s.display.shading.color_type = "MATERIAL"; s.display.shading.show_cavity = True; s.display.shading.show_shadows = True
def pose(t):
    J = solve(t)
    for o in OBJ:
        j = o["joint"]; rest = M([list(r) for r in o["rest"]])
        if j == "Phone": o.matrix_world = C @ J["Phone"] @ rest
        elif j: o.matrix_world = C @ J[j] @ T(-PIV[j]) @ rest
    return J
def cam(p, look, fov):
    co = bpy.context.scene.camera; e = C.to_3x3() @ V(p); l = C.to_3x3() @ V(look)
    co.location = e; co.rotation_euler = (l - e).to_track_quat("-Z", "Y").to_euler(); co.data.sensor_fit = "VERTICAL"; co.data.angle = math.radians(fov)
def sheet(shots, cols, path, w=480, h=270):
    """shots: (t, cam pos, look, fov)"""
    s = bpy.context.scene; s.render.resolution_x, s.render.resolution_y, s.render.resolution_percentage = w, h, 100
    n = (len(shots) + cols - 1) // cols; out = np.zeros((n * h, cols * w, 4), np.float32); out[..., 3] = 1
    tmp = os.path.join(bpy.app.tempdir, "f.png"); s.render.filepath = tmp; s.render.image_settings.file_format = "PNG"
    for i, (t, p, l, f) in enumerate(shots):
        pose(t); cam(p, l, f); bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(tmp, check_existing=False); a = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(a); bpy.data.images.remove(im)
        r, c = n - 1 - i // cols, i % cols; out[r * h:(r + 1) * h, c * w:(c + 1) * w] = a.reshape(h, w, 4)
    im = bpy.data.images.new("sheet", cols * w, n * h); im.pixels.foreach_set(out.ravel()); im.filepath_raw = path; im.file_format = "PNG"; im.save(); bpy.data.images.remove(im)
def add_fingers():
    for i, (m, l) in enumerate(fingers()):
        add("Finger", "Phone", (0.18, 0.24, l), m, (0.8, 0.6, 0.1), bev=0.05)

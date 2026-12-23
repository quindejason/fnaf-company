# Builds the van lever grab (story intro) in Blender: rig, animation, preview strip, and the Luau data the game plays.
#   blender -b --factory-startup --python make_lever_grab.py -- <output folder>
# Space: studs, origin = the panel's LeverHub. Roblox (x, y, z) = Blender (x, -z, y).
import bpy, math, os, sys
from mathutils import Vector, Matrix, Quaternion, Euler
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
FPS, LAST = 60, 84
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.fps, sc.frame_start, sc.frame_end = FPS, 0, LAST
B = lambda v: Vector((v[0], -v[2], v[1]))
R = lambda v: (v[0], v[2], -v[1])
HUB = Vector((30.62, 11.15, 289.83))
EYE = Vector((30.95, 10.9, 292.85)) - HUB
UP, DOWN = 0.6, math.pi - 0.6
col = sc.collection

def empty(name, parent=None):
    o = bpy.data.objects.new(name, None); o.empty_display_size = 0.15; col.objects.link(o); o.parent = parent; return o
def mat(name, rgb):
    m = bpy.data.materials.new(name); m.diffuse_color = (*rgb, 1); return m
def box(name, size, at, m, parent=None, bevel=0.0):
    x, y, z = (s / 2 for s in size)
    v = [(a, b, c) for a in (-x, x) for b in (-y, y) for c in (-z, z)]
    f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    me = bpy.data.meshes.new(name); me.from_pydata([(p[0] + at[0], p[1] + at[1], p[2] + at[2]) for p in v], [], f); me.materials.append(m)
    o = bpy.data.objects.new(name, me); col.objects.link(o); o.parent = parent
    if bevel:
        b = o.modifiers.new("Bevel", "BEVEL"); b.width, b.segments = bevel, 3
    return o

# ---- the panel, as a stand-in, and the lever on its hub
steel, dark, red, blue, skin = mat("steel", (.32, .33, .32)), mat("dark", (.05, .05, .06)), mat("red", (.6, .08, .06)), mat("sleeve", (.07, .12, .4)), mat("glove", (.85, .83, .78))
box("Plate", (2.5, .08, 2.5), (.955, .14, -.15), dark)
box("Box", (1.78, .26, 1.5), (1.22, -.03, .15), steel)
lever = empty("Lever")
box("Shaft", (.07, .07, .56), (0, 0, .3), steel, lever)
box("Knob", (.24, .24, .24), (0, 0, .64), red, lever, .08)
tip = empty("KnobTip", lever); tip.location = (0, 0, .64)

# ---- controls
grab, shoulder, pole, look, head = empty("Grab"), empty("Shoulder"), empty("Pole"), empty("Look"), empty("Head")
grab.rotation_mode = "QUATERNION"
hold = grab.constraints.new("COPY_LOCATION"); hold.target = tip; hold.use_offset = False
look.location = B(EYE)
aim = (B(Vector((30.45, 11.05, 289.9)) - HUB) - look.location).normalized()
look.rotation_euler = aim.to_track_quat("-Z", "Y").to_euler()
head.parent = look
camd = bpy.data.cameras.new("Eye"); camd.angle = math.radians(100); camd.clip_start = .05
cam = bpy.data.objects.new("Eye", camd); col.objects.link(cam); cam.parent = head; sc.camera = cam

# ---- the arm: three bones, IK from the shoulder to the wrist, the hand turned by Grab
UA, LA, HL, PALM = .84, .98, .58, .49   # a Roblox R15 arm as the game draws it here (IntroArm: 0.6 as thick, 1.25 as long, hand 0.65), joint to joint
arm = bpy.data.objects.new("Arm", bpy.data.armatures.new("Arm")); col.objects.link(arm); arm.parent = shoulder
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="EDIT")
eb = arm.data.edit_bones
for n, a, b in (("Upper", (0, 0, 0), (0, UA, .02)), ("Lower", (0, UA, .02), (0, UA + LA, 0))):
    e = eb.new(n); e.head, e.tail = a, b
eb["Lower"].parent = eb["Upper"]; eb["Lower"].use_connect = True
bpy.ops.object.mode_set(mode="OBJECT")
wrist = empty("Wrist", grab); wrist.location = (PALM * .42 * 1.0, HL * .62, 0)   # Grab: X = away from the palm, Y = back up the arm
near = shoulder.constraints.new("LIMIT_DISTANCE"); near.target, near.distance, near.limit_mode = wrist, (UA + LA) * .975, "LIMITDIST_INSIDE"
ik = arm.pose.bones["Lower"].constraints.new("IK"); ik.target, ik.pole_target, ik.chain_count, ik.use_stretch = wrist, pole, 2, False
ik.pole_angle = math.radians(-90)
def limb(name, bone, r, l, m, parent_len):
    o = box(name, (r, l, r), (0, l / 2 - parent_len - (l - parent_len) * .5, 0), m, None, .09); o.parent = arm; o.parent_type = "BONE"; o.parent_bone = bone; return o
limb("UpperMesh", "Upper", .46, 1.25, blue, UA)
limb("LowerMesh", "Lower", .4, 1.02, blue, LA)
box("HandMesh", (PALM * .75, HL, .46), (PALM * .42, HL * .15, 0), skin, grab, .1)

# ---- the animation
def key(o, path, f, v, idx=-1):
    setattr(o, path, v); o.keyframe_insert(path, frame=f)
def pose(f, at, reach, palm):   # where the hand is (Roblox studs from the hub), where the fingers point, where the palm faces
    y = -B(Vector(reach).normalized()); x = -B(Vector(palm).normalized())
    z = x.cross(y).normalized(); x = y.cross(z).normalized()
    q = Matrix((x, y, z)).transposed().to_quaternion()
    if pose.last and q.dot(pose.last) < 0: q.negate()
    pose.last = q.copy()
    key(grab, "location", f, B(at)); key(grab, "rotation_quaternion", f, q)
pose.last = None
def knob(a): return Vector((0, .64 * math.cos(a), .64 * math.sin(a)))
def follow(f, v): hold.influence = v; hold.keyframe_insert("influence", frame=f)

for f, a in ((0, DOWN), (31, DOWN), (34, DOWN + .035), (41, DOWN + .11), (44, DOWN + .06), (47, 1.55), (50, UP - .13), (53, UP + .07), (57, UP - .02), (61, UP), (LAST, UP)):
    key(lever, "rotation_euler", f, (a, 0, 0))
D, U = knob(DOWN), knob(UP)
#     frame  hand                                        fingers point      palm faces
pose(0,  (1.15, -2.55, 2.0),                             (-.25, .55, -.8),  (-.55, -.75, -.2))
pose(10, (1.05, -2.10, 1.85),                            (-.25, .55, -.8),  (-.55, -.75, -.2))
pose(20, (.36, -.42, 1.0),                              (-.30, .62, -.72), (-.30, -.62, -.72))   # up and open
pose(26, (.06, -.30, .66),                               (-.18, .66, -.73), (-.10, -.72, -.68))   # over the knob
pose(31, D + Vector((0, .02, .03)),                      (-.12, .60, -.79), (-.08, -.79, -.60))   # down on it
pose(41, D,                                              (-.14, .48, -.86), (-.05, -.86, -.48))   # weight goes down first
pose(47, knob(1.55),                                     (-.16, .70, -.70), (-.05, -.70, -.70))
pose(50, U,                                              (-.18, .88, -.44), (-.05, -.46, -.88))   # slammed home
pose(56, U,                                              (-.18, .78, -.60), (-.05, -.62, -.78))
pose(61, U + Vector((.12, .10, .30)),                    (-.16, .90, -.40), (-.20, -.44, -.86))   # opens and lifts off
pose(70, (.80, -.70, 1.45),                              (-.20, .50, -.84), (-.45, -.80, -.35))
pose(78, (1.30, -2.45, 1.95),                            (-.25, .40, -.88), (-.55, -.78, -.2))
pose(LAST, (1.35, -2.75, 2.0),                           (-.25, .40, -.88), (-.55, -.78, -.2))
for f, v in ((26, 0), (31, 1), (56, 1), (61, 0)): follow(f, v)
for f, v in ((0, (1.5, -2.9, 2.6)), (20, (1.25, -2.05, 1.9)), (31, (.95, -2.1, 1.55)), (41, (.95, -2.25, 1.6)), (50, (.95, -1.15, 1.5)), (57, (.98, -1.2, 1.52)), (70, (1.35, -2.2, 2.1)), (LAST, (1.6, -3.0, 2.7))):
    key(shoulder, "location", f, B(v))
for f, v in ((0, (2.6, -3.6, 1.6)), (31, (2.5, -3.2, 1.5)), (50, (2.7, -2.4, 1.3)), (LAST, (2.6, -3.6, 1.6))):
    key(pole, "location", f, B(v))
# the head: leans in for the grab, dips with the weight, gets thrown back by the slam. Camera space: x right, y up, z back. Degrees
for f, p, r in ((0, (0, 0, 0), (0, 0, 0)), (14, (.02, .02, .05), (.8, 0, .4)), (30, (-.08, -.06, -.40), (-2.2, 1.0, 1.2)), (41, (-.05, -.15, -.60), (-3.6, .6, 1.9)),
                (50, (.03, .10, -.20), (3.4, -.8, -2.0)), (55, (.01, .04, -.26), (.6, -.2, -.6)), (62, (0, .01, -.14), (1.0, 0, .2)), (76, (0, 0, 0), (0, 0, 0)), (LAST, (0, 0, 0), (0, 0, 0))):
    key(head, "location", f, p); key(head, "rotation_euler", f, tuple(math.radians(x) for x in r))

# ---- bake: what the game reads, one row a frame
rows, gap, reachd = [], 0, 0
for f in range(LAST + 1):
    sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get()
    ev = lambda o: o.evaluated_get(dg)
    g = ev(grab).matrix_world; a = ev(arm)
    s, e, w = (a.matrix_world @ p for p in (a.pose.bones["Upper"].head, a.pose.bones["Lower"].head, a.pose.bones["Lower"].tail))
    want = ev(wrist).matrix_world.translation
    if 20 <= f <= 62: reachd = max(reachd, (want - w).length)
    if 33 <= f <= 55: gap = max(gap, (g.translation - ev(tip).matrix_world.translation).length)
    along = (w - s).normalized(); p = (e - s) - along * (e - s).dot(along); p.normalize()
    ang = ev(lever).rotation_euler.x
    h = ev(head); hr = [math.degrees(x) for x in h.rotation_euler]
    row = [*R(g.translation), *R(-g.col[1].xyz), *R(-g.col[0].xyz), *R(p), *R(s), ang, *h.location, *hr]
    if f % 2 == 0:   # 30 rows a second are enough, the game blends between them
        text = lambda x: (("%.2f" % x).rstrip("0").rstrip(".") or "0").replace("-0.", "-.").replace("0.", ".", 1) if abs(x) < 1 else ("%.2f" % x).rstrip("0").rstrip(".")
        rows.append("{" + ",".join(t if t not in ("", "-", "-0") else "0" for t in map(text, row)) + "}")
with open(os.path.join(OUT, "LeverGrabAnim.lua"), "w", newline="\n") as fh:
    fh.write("-- LeverGrabAnim (data): made in Blender, do not edit by hand. Source: art/story/intro_lever/lever_grab.blend and make_lever_grab.py in the repo\n"
             "-- 30 rows a second, studs from the panel's LeverHub: hand xyz, fingers xyz, palm xyz, elbow side xyz, shoulder xyz, lever angle,\n"
             "-- then the head on top of the camera: xyz and pitch yaw roll in degrees\n"
             "return { fps = 30, touch = %.3f, pull = %.3f, slam = %.3f, letGo = %.3f, rows = {\n" % (31 / FPS, 44 / FPS, 50 / FPS, 57 / FPS) + ",\n".join(rows) + "\n} }\n")
print("INFO worst hand-to-knob gap %.4f, worst wrist reach gap %.4f" % (gap, reachd))

# ---- preview
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light, sc.display.shading.color_type = "STUDIO", "MATERIAL"
sc.display.shading.show_cavity = True; sc.display.shading.show_shadows = True
sc.render.resolution_x, sc.render.resolution_y = 480, 270
sc.render.image_settings.file_format = "PNG"
for f in (14, 20, 26, 31, 41, 47, 50, 61, 70):
    sc.frame_set(f); sc.render.filepath = os.path.join(OUT, "prev", "f%02d.png" % f); bpy.ops.render.render(write_still=True)
sc.frame_set(0); bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "lever_grab.blend"))
print("INFO saved")

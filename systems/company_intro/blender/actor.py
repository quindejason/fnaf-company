# Kessler's performance, v3 (22 Dec 2026, Claude). Run inside Blender: exec(open(path).read()).
# Unlike anim.py (joint rotations), this authors CONTROLS: chair yaw, lean, what he looks at, and where each wrist is,
# in scene seconds. The same two-bone IK runs here (preview) and in Studio (CompanyIntro.Actor), so what you see is what plays.
# All numbers are in Studio space (x right, y up, z towards the guest chair); B() turns them into Blender space for display.
import bpy, math, os, json
from mathutils import Vector as V, Quaternion as Q, Matrix as M

REPO = os.environ.get("FNAF_REPO", os.path.join(os.path.expanduser("~"), "Documents", "RobloxPC", "fnaf-company"))
OUT = os.path.join(REPO, "systems", "company_intro", "src", "AnimData.lua")

# ---- rest pose of the avatar in Set (joint pivots, Studio space)
PIV = dict(Root=V((0, 2.530, -5.3)), Torso=V((0, 2.761, -5.3)), Head=V((0, 4.713, -5.3)),
           UpperL=V((1.117, 4.424, -5.3)), LowerL=V((1.920, 3.761, -5.105)), HandL=V((1.727, 3.437, -4.257)),
           UpperR=V((-1.117, 4.424, -5.3)), LowerR=V((-1.920, 3.761, -5.105)), HandR=V((-1.727, 3.437, -4.257)))
C = M(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))   # Studio -> Blender
CI = C.inverted()
B = lambda m: C @ m @ CI
rad = math.radians
def T(v): return M.Translation(V(v))
def R(ax, d): return M.Rotation(rad(d), 4, {"x": "X", "y": "Y", "z": "Z"}[ax])
def basis(a, n):
    a = a.normalized(); n = (n - a * n.dot(a)).normalized(); c = a.cross(n)
    return M((a, n, c)).transposed()

# ---- easing (same names in Actor)
def ease(k, x):
    if k == "l": return x
    if k == "i": return x * x * x
    if k == "o": return 1 - (1 - x) ** 3
    if k == "b": c = 1.5; y = x - 1; return 1 + (c + 1) * y ** 3 + c * y * y
    if k == "h": return 0.0
    return x * x * x * (x * (6 * x - 15) + 10)
def span(keys, t):
    a = b = keys[0]
    for i, k in enumerate(keys):
        if k[0] <= t: a = k; b = keys[i + 1] if i + 1 < len(keys) else k
    x = 0 if b[0] <= a[0] else max(0, min(1, (t - a[0]) / (b[0] - a[0])))
    e = b[-1] if isinstance(b[-1], str) else "s"
    return a, b, ease(e, x)
def num(ch, t):
    a, b, f = span(CH[ch], t); return a[1] + (b[1] - a[1]) * f
def vec(ch, t):
    a, b, f = span(CH[ch], t); return V(a[1]).lerp(V(b[1]), f)

def solve(t):
    J = {}
    J["Root"] = T(PIV["Root"]) @ R("y", num("yaw", t))
    J["Torso"] = J["Root"] @ T(PIV["Torso"] - PIV["Root"]) @ R("y", num("twist", t)) @ R("x", num("lean", t)) @ R("z", num("side", t))
    neck = J["Torso"] @ T(PIV["Head"] - PIV["Torso"])
    d = neck.to_3x3().inverted() @ (vec("look", t) - neck.translation - V((0, 0.6, 0)))
    yaw = max(-78, min(78, math.degrees(math.atan2(d.x, d.z))))
    pit = max(-28, min(30, -math.degrees(math.atan2(d.y, math.hypot(d.x, d.z)))))
    J["Head"] = neck @ R("y", yaw) @ R("x", pit + num("nod", t)) @ R("z", num("tilt", t))
    for s in "LR":
        up, lo, ha = PIV["Upper" + s], PIV["Lower" + s], PIV["Hand" + s]
        u0, l0 = lo - up, ha - lo
        n0 = u0.cross(l0)
        S = (J["Torso"] @ T(up - PIV["Torso"])).translation
        def at(k):
            sp = k[1]; f = M.Identity(4) if sp == "World" else J[sp]
            return f @ V(k[2]), (J["Torso"].to_3x3() @ V(k[3]))
        a, b, f = span(CH["hand" + s], t)
        (pa, ea), (pb, eb) = at(a), at(b)
        lift = (b[4] if len(b) > 4 and not isinstance(b[4], str) else 0) * math.sin(math.pi * min(1, max(0, f)))
        W = pa.lerp(pb, f) + V((0, lift, 0)); pole = ea.lerp(eb, min(1, max(0, f)))
        A, L = u0.length, l0.length
        d = W - S; D = max(abs(A - L) + 0.12, min(A + L - 0.01, d.length)); d.normalize()
        W = S + d * D
        c = (A * A + D * D - L * L) / (2 * A * D)
        p = (pole - d * pole.dot(d)).normalized()
        E = S + d * (A * c) + p * (A * math.sqrt(max(0, 1 - c * c)))
        n = (E - S).cross(W - E)
        if n.length < 1e-4: n = d.cross(p) * -1
        Ru = basis(E - S, n) @ basis(u0, n0).inverted(); Rl = basis(W - E, n) @ basis(l0, n0).inverted()
        J["Upper" + s] = T(S) @ Ru.to_4x4(); J["Lower" + s] = T(E) @ Rl.to_4x4()
        w = vec("wrist" + s, t)
        # wrist turns about the forearm's own axes: x = roll about the forearm, y = bend, z = side bend
        ax = l0.normalized(); side = n0.normalized(); oth = ax.cross(side)
        Rw = M.Rotation(rad(w.x), 4, ax) @ M.Rotation(rad(w.y), 4, side) @ M.Rotation(rad(w.z), 4, oth)
        J["Hand" + s] = T(W) @ Rl.to_4x4() @ Rw
    # the receiver: "hand" (stuck to the fist) or on the cradle
    a, b, f = span(CH["phone"], t)
    fr = lambda k: (J["HandL"] @ GRIP) if k[1] == "hand" else (J["Head"] @ T(-PIV["Head"]) @ EAR) if k[1] == "ear" else CRADLE
    ma, mb = fr(a), fr(b)
    J["Phone"] = T(ma.translation.lerp(mb.translation, f)) @ ma.to_quaternion().slerp(mb.to_quaternion(), f).to_matrix().to_4x4()
    return J

# receiver model space: x = along the handle (ear cup at +x, mouth cup at -x), y = away from the head (back of the handle)
def frame(o, x, y):
    x = V(x).normalized(); y = V(y); y = (y - x * y.dot(x)).normalized(); z = x.cross(y)
    m = M((x, y, z)).transposed().to_4x4(); m.translation = V(o); return m

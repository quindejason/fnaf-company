# The acting itself: every control, in scene seconds. Needs actor.py loaded first (same namespace).
# Key = (time, value..., ease INTO this key). s smooth, b overshoot, o fast start, i fast end, l linear, h hold.
END = 34.6
G = (0, 5.0, 3.0)            # the new hire's face
DESKR, DESKL = (-0.72, 3.86, -3.62), (0.78, 3.86, -3.70)   # wrists resting on the desk, forearms turned in
OUTR, OUTL = (-1, -0.25, -0.1), (1, -0.25, -0.1)             # elbows out

# receiver at the ear, in rest-pose space (rides the Head joint)
EAR = frame((0.86, 5.18, -4.86), (0.10, 0.62, -0.78), (0.93, 0.0, 0.36))
# where the fist holds it: wrist in Head space + the direction of the forearm at that moment give the hand frame,
# so the grip is measured once from the solved ear pose (see measure_grip)
CRADLE = frame((2.5, 3.70, -2.92), (0, 0, -1), (0, 1, 0))
W_EAR = (1.30, 0.12, 0.50)   # wrist, Head space
E_EAR = (1.0, -1.0, 0.15)

CH = dict(
  yaw=[(0, 14.), (5.0, 14.), (5.9, 2.), (9.0, 0.), (9.75, -84., "b"), (12.0, -80.), (12.65, 0., "b"), (28.7, 0.), (31.6, 0.), (32.4, 34.)],
  twist=[(0, 0.), (7.4, 0.), (8.15, -14., "i"), (8.7, 0.), (9.2, 6.), (9.75, -8.), (12.0, -6.), (12.6, 0.), (13.1, 7.), (14.2, 6.), (15.0, 0.),
         (16.1, 12.), (20.0, 10.), (20.6, 0.), (34.2, 0.)],
  lean=[(0, 5.), (2.9, 8.), (5.2, 5.), (6.1, 3.), (7.4, 1.), (8.15, 19., "i"), (8.9, 5.), (9.75, -2.), (12.0, 0.), (12.7, 15., "b"), (15.5, 18.),
        (16.2, 27.), (20.0, 26.), (20.7, 15., "b"), (24.8, 17.), (25.5, 4.), (26.3, 3.), (26.7, 12., "b"), (28.6, 13.), (29.2, 3.), (29.7, -3., "b"), (31.0, -2.), (31.4, 2.), (34.2, 3.)],
  side=[(0, -3.), (5.0, -3.), (6.0, 0.), (20.3, 0.), (22.5, 3.), (24.8, 0.), (29.2, 0.), (29.7, 4., "b"), (31.0, 3.), (31.5, 0.)],
  look=[(0, (1.2, 3.4, -1.0)), (3.0, (1.4, 3.6, -0.6)), (4.0, (2.2, 4.4, 0.6)), (5.1, (2.2, 4.4, 0.6)), (5.5, G, "o"), (9.0, G), (9.4, (-5.5, 6.6, -9.0), "o"), (10.8, (-5.5, 6.6, -9.0)),
        (11.25, G, "o"), (13.0, G), (13.35, (6.0, 5.4, -10.), "o"), (14.2, (6.0, 5.4, -10.)), (14.6, G, "o"), (15.8, G), (16.1, (-1.4, 3.2, -1.8), "o"), (17.0, (-1.4, 3.2, -1.8)), (17.6, (-0.35, 3.2, -1.8)), (18.3, (-0.35, 3.2, -1.8)), (18.9, (0.68, 3.2, -1.8)), (19.7, (0.68, 3.2, -1.8)),
        (20.4, G, "o"), (25.4, G), (25.75, (-11.8, 2.6, -1.0), "o"), (26.2, (-11.8, 2.6, -1.0)), (26.6, G, "o"), (31.45, G), (31.85, (9.0, 5.4, -20.0), "o"), (34.6, (9.0, 5.4, -20.0))],
  nod=[(0, 2.), (2.9, 4.), (3.5, -4., "b"), (5.0, 0.), (6.9, 4.), (7.25, -3., "b"), (8.15, 6.), (9.0, 0.), (12.7, -4.), (15.8, 0.), (20.6, 2.), (22.2, -4.), (22.9, 0.),
       (26.5, 0.), (27.3, 5.), (27.7, -3., "b"), (29.2, 0.), (30.0, -6., "b"), (31.0, 0.)],
  tilt=[(0, -9.), (5.0, -9.), (6.0, 3.), (6.8, 6.), (8.0, 0.), (12.7, 0.), (13.3, 5.), (15.8, 0.), (20.6, 0.), (22.4, 9.), (24.6, 0.), (29.2, 0.), (29.75, -11., "b"), (31.0, -9.), (31.5, 0.)],
  handL=[(0, "Head", W_EAR, E_EAR), (7.35, "Head", W_EAR, E_EAR), (7.6, "Head", (1.55, 0.30, 0.80), E_EAR, "s"), (8.15, "World", (2.42, 4.08, -3.42), (1, 0.1, -0.3), 0.35, "i"), (8.6, "World", (2.42, 4.08, -3.42), (1, 0.1, -0.3)),
         (9.3, "Root", (1.45, 1.30, 1.42), OUTL, 0.2), (12.1, "Root", (1.45, 1.30, 1.42), OUTL), (12.75, "World", DESKL, OUTL), (12.95, "World", DESKL, OUTL),
         (13.4, "Torso", (1.95, 2.55, -0.15), (0.7, -1, 0.6), 0.2, "b"), (14.3, "Torso", (1.95, 2.55, -0.15), (0.7, -1, 0.6)), (15.0, "World", DESKL, OUTL, 0.2), (15.7, "World", DESKL, OUTL), (16.2, "World", (1.95, 3.86, -3.75), OUTL), (20.0, "World", (1.95, 3.86, -3.75), OUTL), (20.7, "World", DESKL, OUTL),
         (28.8, "World", DESKL, OUTL), (29.6, "Torso", (1.75, 0.95, 1.25), (0.8, -1, -0.2), 0.1, "b"), (30.9, "Torso", (1.72, 0.90, 1.25), (0.8, -1, -0.2)), (31.5, "World", DESKL, OUTL)],
  handR=[(0, "World", DESKR, OUTR), (8.9, "World", DESKR, OUTR), (9.4, "Torso", (-1.35, 1.6, 0.75), (-1, -0.6, -0.6), 0.2), (9.9, "World", (-2.75, 5.35, -6.3), (-0.4, -1, 0), 0.2, "b"),
         (10.6, "World", (-2.75, 5.20, -6.35), (-0.4, -1, 0)), (10.85, "World", (-2.85, 5.45, -6.3), (-0.4, -1, 0), "b"), (12.0, "World", (-2.75, 5.35, -6.3), (-0.4, -1, 0)), (12.75, "World", DESKR, OUTR, 0.3),
         (15.7, "World", DESKR, OUTR),
         (15.95, "World", (-1.30, 4.45, -3.60), OUTR, 0.1), (16.4, "World", (-1.40, 3.86, -2.95), OUTR, "i"), (16.75, "World", (-1.38, 3.86, -2.45), OUTR, "o"),
         (17.1, "World", (-0.70, 3.05, -4.05), OUTR, 0.45), (17.3, "World", (-0.45, 4.45, -3.60), OUTR), (17.7, "World", (-0.35, 3.86, -2.95), OUTR, "i"), (18.05, "World", (-0.33, 3.86, -2.45), OUTR, "o"),
         (18.4, "World", (0.0, 3.05, -4.05), OUTR, 0.45), (18.6, "World", (0.50, 4.45, -3.60), OUTR), (19.0, "World", (0.66, 3.86, -3.0), OUTR, "i"), (19.35, "World", (0.68, 3.86, -2.55), OUTR, "o"),
         (20.0, "World", (0.60, 3.90, -2.70), OUTR), (20.7, "World", DESKR, OUTR, 0.25),
         (26.3, "World", DESKR, OUTR), (26.75, "Torso", (-0.75, 1.55, 1.62), (-1, -0.6, -0.4), 0.2, "b"), (27.35, "Torso", (-0.75, 1.45, 1.55), (-1, -0.6, -0.4)), (27.6, "Torso", (-0.72, 1.62, 1.72), (-1, -0.6, -0.4), "b"), (28.5, "Torso", (-0.75, 1.52, 1.66), (-1, -0.6, -0.4)),
         (28.9, "World", DESKR, OUTR, 0.1), (29.65, "Torso", (-1.75, 0.95, 1.25), (-0.8, -1, -0.2), 0.1, "b"), (30.95, "Torso", (-1.72, 0.90, 1.25), (-0.8, -1, -0.2)), (31.6, "World", DESKR, OUTR)],
  wristL=[(0, (0, 0, 0)), (END, (0, 0, 0))],
  wristR=[(0, (0, 0, 0)), (END, (0, 0, 0))],
  phone=[(0, "hand"), (8.0, "hand"), (8.15, "cradle"), (END, "cradle")],
)

GRIP = M.Identity(4)
def measure_grip(t=2.0):
    """The fist closes on the receiver where the receiver already is: at the ear."""
    global GRIP
    CH["phone"], keep = [(0, "ear"), (END, "ear")], CH["phone"]
    J = solve(t); GRIP = J["HandL"].inverted() @ J["Phone"]; CH["phone"] = keep
measure_grip()

def lua():
    def v(x): return "V(%s)" % ",".join("%.3g" % round(c, 3) for c in x)
    def cf(m):
        q = m.to_quaternion(); p = m.translation
        return "CFrame.new(%.4f,%.4f,%.4f,%.5f,%.5f,%.5f,%.5f)" % (p.x, p.y, p.z, q.x, q.y, q.z, q.w)
    out = ["-- generated by blender/performance.py (Blender). Kessler's controls in scene seconds; solved by CompanyIntro.Actor.",
           "local V = Vector3.new", "local A = {}", "A.End = %.2f" % END,
           "A.Pivot = {" + ",".join("%s=%s" % (k, "V(%.4f,%.4f,%.4f)" % tuple(p)) for k, p in PIV.items()) + "}",
           "A.Grip = " + cf(GRIP), "A.Ear = " + cf(EAR), "A.Cradle = " + cf(CRADLE),
           "A.Fingers = {" + ",".join("{%s,%.3f}" % (cf(m), l) for m, l in fingers()) + "}", "A.Keys = {"]
    for ch, ks in CH.items():
        rows = []
        for k in ks:
            e = [("%.3g" % k[0] if k[0] < 100 else str(k[0]))]
            e[0] = ("%.2f" % k[0]).rstrip("0").rstrip(".") or "0"
            for x in k[1:]:
                e.append('"%s"' % x if isinstance(x, str) else v(x) if isinstance(x, (tuple, list, V)) else "%g" % x)
            rows.append("{" + ",".join(e) + "}")
        out.append("\t%s = {%s}," % (ch, ",".join(rows)))
    out += ["}", "return A", ""]
    open(OUT, "w", newline="\n").write("\n".join(out)); return OUT

def fingers():
    """Four fingers from the fist to the handle: (phone-space matrix, length) each, so they always close on it."""
    slab = V((-0.031, -0.053, 0.139)); rest = M(((-0.9752, 0.2077, 0.0762), (0.0011, 0.3489, -0.9372), (-0.2212, -0.9138, -0.3405)))
    H = T(slab) @ rest.to_4x4(); half = V((0.566, 0.18, 0.591)); out = []
    for i in range(4):
        p1 = GRIP @ V((-0.29 + i * 0.195, 0.16, 0))
        q = H.inverted() @ p1; p0 = H @ V([max(-half[k] + 0.12, min(half[k] - 0.12, q[k])) for k in range(3)])
        d = p1 - p0; x = (GRIP.to_3x3() @ V((1, 0, 0)))
        z = d.normalized(); x = (x - z * x.dot(z)).normalized(); y = z.cross(x)
        m = M((x, y, z)).transposed().to_4x4(); m.translation = (p0 + p1) / 2
        out.append((GRIP.inverted() @ m, d.length + 0.2))
    return out

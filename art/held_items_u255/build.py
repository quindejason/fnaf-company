# u255 (Brady: "handle flashlight models too ... and anything else thatll look bad built in roblox"): the things that were stacks of
# Roblox parts, modelled. Blender 5.3 headless:  blender -b -P build.py  -> held_items.blend, preview_*.png, out/<Model>_<Part>.lua
# Shape helpers and the shading (soft AO, gradient, worn edges in the vertex colours) are those of art/knockout_items/build.py.
# 1 unit = 1 stud. Blender +Y is Roblox -Z (forward), Z is up. What glows or moves stays its own part in Studio (Install.lua).
import os
SRC = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "knockout_items", "build.py"), encoding="utf-8").read()
A = SRC.index("import bpy"); B = SRC.index("# ------------------------------------------------------------------ PUNCH BOX")
C1 = SRC.index("# ------------------------------------------------------------------ paint"); D = SRC.index("# ------------------------------------------------------------------ previews")
exec(SRC[A:B])
pi = math.pi
FWD, BACK, RIGHT, LEFT = (-pi/2,0,0), (pi/2,0,0), (0,pi/2,0), (0,-pi/2,0)
def ball(at, r, n=16, rot=(0,0,0)):
    r = r if isinstance(r, tuple) else (r,r,r)
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=n, v_segments=max(6,n*2//3), radius=1)
    o = obj(bm); o.matrix_world = Matrix.Translation(at) @ Matrix.Rotation(rot[2],4,'Z') @ Matrix.Rotation(rot[1],4,'Y') @ Matrix.Rotation(rot[0],4,'X') @ Matrix.Diagonal((*r,1)); return o
def poly(pts, depth, plane='XZ', at=(0,0,0), rot=(0,0,0)):   # an outline with thickness. XZ: seen from the front; YZ: from the side
    bm = bmesh.new()
    vs = [bm.verts.new((a,-depth/2,b) if plane == 'XZ' else (-depth/2,a,b)) for a,b in pts]; f = bm.faces.new(vs); e = bmesh.ops.extrude_face_region(bm, geom=[f])
    for v in e["geom"]:
        if isinstance(v, bmesh.types.BMVert): v.co[1 if plane == 'XZ' else 0] += depth
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj(bm); o.matrix_world = Matrix.Translation(at) @ Matrix.Rotation(rot[2],4,'Z') @ Matrix.Rotation(rot[1],4,'Y') @ Matrix.Rotation(rot[0],4,'X'); return o
def arc(c, r, a0, a1, n, plane='XZ'):
    o = []
    for i in range(n+1):
        a = a0+(a1-a0)*i/n; u, v = r*math.cos(a), r*math.sin(a)
        o.append((c[0]+u, c[1], c[2]+v) if plane == 'XZ' else (c[0], c[1]+u, c[2]+v) if plane == 'YZ' else (c[0]+u, c[1]+v, c[2]))
    return o
def smooth_path(p, k=4):   # Catmull-Rom through the points
    p = [Vector(x) for x in p]; q = [p[0]*2-p[1]] + p + [p[-1]*2-p[-2]]; o = []
    for i in range(1, len(q)-2):
        for j in range(k):
            t = j/k; a,b,c,d = q[i-1:i+3]
            o.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return o + [p[-1]]
def screw(M, part, at, rot, r=.022, col="#aab0b8"):
    finish(lathe([(0,.012),(r*.8,.012),(r,.006),(r,-.01)], 10, at, rot), M, part, col)
INK, RUB, GREY = "#1b1d22", "#30333a", "#5b616c"

# ------------------------------------------------------------------ TEMU FLASHLIGHT (body 0.64 x 1.0 x 0.5 at the origin, lens at y 0.80)
M = "FlashlightTemplateTemu"
finish(box(.61,.98,.47,(0,-.02,0)), M, "Shell", INK, bevel=.075, seg=4)
finish(box(.67,.86,.15,(0,-.04,-.19)), M, "Shell", RUB, bevel=.05, seg=3)                    # rubber boot
for y in (-.41,): finish(box(.70,.13,.53,(0,y,0)), M, "Shell", RUB, bevel=.06, seg=3)
for z in (-.12,-.04,.04,.12):
    for s in (-1,1): finish(box(.02,.10,.03,(s*.352,-.41,z)), M, "Shell", INK, bevel=.008)
for s in (-1,1):
    finish(box(.05,.56,.27,(s*.30,-.03,.05)), M, "Metal", GREY, bevel=.02)
    for i in range(5): finish(box(.02,.032,.16,(s*.326,-.20+i*.085,.05),(math.radians(18),0,0)), M, "Shell", "#0d0e11", bevel=.006)
    for y in (-.28,.22):
        for z in (-.05,.15): screw(M, "Metal", (s*.325,y,z), RIGHT if s > 0 else LEFT, .016)
# barrel: collar, cooling fins, chrome crown, deep reflector
finish(lathe([(0,.36),(.24,.36),(.33,.44),(.345,.47),(.345,.52),(.315,.54),(.315,.71),(.29,.71),(.29,.62),(0,.62)], 40, rot=FWD), M, "Shell", INK)
for y in (.565,.605,.645): finish(lathe([(.30,y-.013),(.347,y-.011),(.352,y),(.347,y+.011),(.30,y+.013)], 40, rot=FWD), M, "Shell", RUB)
finish(lathe([(.283,.70),(.283,.80),(.295,.822),(.335,.826),(.352,.81),(.356,.70),(.34,.68),(.30,.68)], 40, rot=FWD), M, "Metal", "#cdd2d9", wear=.6)
for i in range(10):
    a = 2*pi*i/10; finish(box(.07,.035,.03,(.342*math.cos(a),.812,.342*math.sin(a)),(0,-a+pi/2,0)), M, "Metal", "#b9bfc8", bevel=.008)
finish(lathe([(0,.665),(.09,.665),(.15,.685),(.22,.73),(.283,.795),(.284,.64),(0,.64)], 36, rot=FWD), M, "Metal", "#f1f3f6", wear=0)
# the gold pod with its four lamps
finish(box(.50,.47,.24,(0,.295,.355)), M, "Gold", "#dca93a", bevel=.06, seg=4, wear=.6)
finish(box(.40,.34,.035,(0,.27,.478)), M, "Gold", "#b58526", bevel=.014)
for i in range(4): finish(box(.32,.022,.02,(0,.16+i*.07,.497)), M, "Gold", "#7f5b18", bevel=.006)
finish(box(.41,.03,.185,(0,.522,.365)), M, "Shell", "#17181c", bevel=.02)
for x in (-.11,.11):
    for z in (.315,.425): finish(lathe([(.046,.0),(.046,.028),(.049,.033),(.052,.03),(.053,.0)], 20, (x,.522,z), FWD), M, "Gold", "#a87a22")
for s in (-1,1): finish(box(.03,.30,.10,(s*.255,.28,.30)), M, "Gold", "#b58526", bevel=.012)
# handle: one bent bar with a rubber grip
hp = smooth_path([(0,.03,.20),(0,.03,.36),(0,-.03,.475),(0,-.14,.515),(0,-.32,.515),(0,-.43,.475),(0,-.47,.36),(0,-.47,.20)], 4)
finish(tube(hp, .048, 12), M, "Shell", INK, smooth=60)
finish(tube([(0,-.10,.515),(0,-.115,.516),(0,-.345,.516),(0,-.36,.515)], lambda t: .07 if 0 < t < 1 else .05, 14), M, "Shell", "#3d414a", smooth=50)
for i in range(6): finish(lathe([(.066,-.008),(.077,-.006),(.077,.006),(.066,.008)], 14, (0,-.135-i*.038,.516), FWD), M, "Shell", RUB)
for y in (.03,-.47): finish(box(.17,.13,.06,(0,y,.245)), M, "Shell", RUB, bevel=.02)
finish(box(.085,.07,.05,(0,-.02,.535),(math.radians(-22),0,0)), M, "Shell", INK, bevel=.015)
finish(lathe([(0,.03),(.022,.028),(.03,.015),(.03,0)], 12, (0,-.03,.555), (math.radians(-22),0,0)), M, "Shell", "#e02a24", wear=.6)
# battery gauge, lamp rings, knob, rear cap
finish(box(.40,.13,.03,(0,-.18,.236)), M, "Shell", "#0f1013", bevel=.012)
finish(lathe([(0,.055),(.05,.055),(.062,.045),(.066,0)], 16, (.328,.32,-.02), RIGHT), M, "Metal", "#8d939d")
finish(box(.05,.012,.012,(.386,.32,-.02)), M, "Shell", "#e02a24")
finish(box(.52,.07,.40,(0,-.505,.0)), M, "Metal", GREY, bevel=.03, seg=3)
finish(box(.18,.05,.11,(0,-.545,-.10)), M, "Shell", RUB, bevel=.02); finish(box(.12,.03,.03,(0,-.572,-.10)), M, "Metal", "#cdd2d9", bevel=.008)
finish(tube([(-.2,-.54,.185),(.2,-.54,.185)], .022, 10), M, "Metal", "#8d939d")
def cau(c, n): return "#f0c02e" if int(math.floor((c.x+c.z)/.045+50)) % 2 == 0 else "#16171a"
bm = bmesh.new(); vs = [bm.verts.new((x,-.543,z)) for x,z in ((-.17,.04),(.17,.04),(.17,.11),(-.17,.11))]; bm.faces.new(vs)
for k in range(-6,12): bmesh.ops.bisect_plane(bm, geom=bm.verts[:]+bm.edges[:]+bm.faces[:], plane_co=(k*.045,0,0), plane_no=(1,0,1))
finish(obj(bm), M, "Shell", INK, stripes=cau, wear=0)

# ------------------------------------------------------------------ MOTION RADAR (0.95 x 1.2, screen up; grip behind)
M = "MotionRadarModel"; OL, OLD = "#66704a", "#424932"
finish(box(.90,1.10,.17,(0,0,.035)), M, "Case", OL, bevel=.065, seg=4)
finish(box(.84,1.04,.15,(0,0,-.075)), M, "Case", OLD, bevel=.055, seg=3)
finish(box(.89,1.09,.018,(0,0,-.035)), M, "Case", "#1d2018", bevel=.006)
for sx in (-1,1):
    for sy in (-1,1): finish(box(.17,.19,.285,(sx*.395,sy*.49,0)), M, "Case", "#20231f", bevel=.055, seg=3)
    for i in range(4): finish(box(.03,.05,.13,(sx*.452,-.14+i*.09,0)), M, "Case", "#20231f", bevel=.012)
finish(lathe([(.322,.10),(.325,.137),(.345,.17),(.375,.178),(.40,.165),(.415,.12),(.415,.09)], 44, (0,.05,0)), M, "Case", "#262a26", wear=.6)
for i in range(4):
    a = pi/4+i*pi/2; screw(M, "Metal", (.445*math.cos(a)*.93,.05+.445*math.sin(a)*.93,.122), (0,0,0), .024)
for i in range(12):   # the scale round the screen
    a = 2*pi*i/12; finish(box(.03 if i%3 else .045,.01,.006,(.374*math.cos(a),.05+.374*math.sin(a),.179),(0,0,a)), M, "Case", "#e8d9a0", wear=0)
# hood that keeps the light off
hood = []
for i in range(13):
    a = math.radians(25+130*i/12); hood.append((.43*math.cos(a), .43*math.sin(a)))
hood += [(.385*math.cos(math.radians(25+130*i/12)), .385*math.sin(math.radians(25+130*i/12))) for i in range(12,-1,-1)]
bm = bmesh.new(); vs = [bm.verts.new((x,y+.05,.10)) for x,y in hood]; f = bm.faces.new(vs); e = bmesh.ops.extrude_face_region(bm, geom=[f])
for v in e["geom"]:
    if isinstance(v, bmesh.types.BMVert): v.co.z += .06+.13*max(0,(v.co.y-.18)/.3)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); finish(obj(bm), M, "Case", OLD, bevel=.012)
# nose with the motion sensor
finish(box(.56,.16,.19,(0,.60,.0)), M, "Case", "#262a26", bevel=.05, seg=3)
for x in (-.15,.15): finish(lathe([(.085,0),(.10,.0),(.105,.03),(.09,.045),(.08,.03)], 20, (x,.665,0), FWD), M, "Metal", "#8f968c"); finish(ball((x,.672,0),(.082,.045,.082),16), M, "Case", "#8c1f1c", wear=.8)
# buttons, dial, speaker
finish(box(.36,.15,.02,(-.21,-.42,.122)), M, "Case", "#262a26", bevel=.01)
for x, c in ((-.29,"#cf3026"),(-.14,"#e8b92c")): finish(lathe([(0,.055),(.036,.052),(.05,.038),(.052,0)], 18, (x,-.42,.122)), M, "Case", c, wear=.7)
finish(lathe([(0,.075),(.045,.075),(.055,.065),(.06,0)], 9, (.13,-.42,.115)), M, "Case", "#262a26"); finish(box(.012,.045,.012,(.13,-.40,.193)), M, "Case", "#e8d9a0")
finish(lathe([(.034,.0),(.034,.02),(.045,.022),(.05,0)], 14, (.30,-.42,.118)), M, "Metal", "#8f968c")
for i in range(5): finish(box(.20,.014,.012,(0,-.295-.0*i,.122+.0*i)) if i == 9 else box(.018,.07,.012,(-.06+i*.03,-.345+.0,.121)), M, "Case", "#1d2018")
finish(box(.34,.075,.012,(0,.515,.122)), M, "Case", "#d9cc9c", bevel=.006); 
for i in range(6): finish(box(.022 if i%2 else .035,.03,.006,(-.11+i*.044,.515,.130)), M, "Case", "#2a2c26", wear=0)
# antenna on the right, bent back a little
finish(lathe([(0,.10),(.03,.10),(.045,.08),(.055,.03),(.06,0)], 14, (.34,-.32,.115)), M, "Metal", "#6f766c")
finish(tube([(.34,-.33,.19),(.34,-.37,.36)], .021, 10), M, "Metal", "#b9beb6"); finish(tube([(.34,-.37,.35),(.34,-.442,.53)], .016, 10), M, "Metal", "#c9cec6"); finish(tube([(.34,-.44,.52),(.34,-.515,.70)], .011, 10), M, "Metal", "#dde0da")
# grip
finish(box(.44,.46,.17,(0,-.66,-.10)), M, "Grip", "#23261f", bevel=.075, seg=4)
for i in range(5): finish(box(.46,.03,.185,(0,-.54-i*.062,-.10)), M, "Grip", "#363b2f", bevel=.013)
finish(tube(arc((.17,-.90,-.10),.05,0,2*pi,14,'XY'), .012, 8), M, "Grip", "#8f968c")

# ------------------------------------------------------------------ FIRST AID (0.72 x 0.26 x 0.46, stands on z 0)
M = "MedkitModel"; CR, RD = "#eae3d3", "#c62f28"
finish(box(.70,.24,.28,(0,0,.14)), M, "Body", CR, bevel=.045, seg=3); finish(box(.70,.24,.17,(0,0,.375)), M, "Body", CR, bevel=.045, seg=3)
finish(box(.685,.225,.05,(0,0,.285)), M, "Body", "#6d675c")
for sx in (-1,1):
    for sz in (.055,.405): finish(box(.10,.262,.10,(sx*.31,0,sz)), M, "Body", RD, bevel=.03, seg=3)
for s in (-1,1):
    finish(lathe([(0,.012),(.125,.012),(.135,.004),(.135,-.01)], 28, (0,s*.121,.185), FWD if s > 0 else BACK), M, "Body", "#f6f1e4")
    r = .088; w = .032; pl = [(-w,r),(w,r),(w,w),(r,w),(r,-w),(w,-w),(w,-r),(-w,-r),(-w,-w),(-r,-w),(-r,w),(-w,w)]
    finish(poly(pl, .02, at=(0,s*.133,.185)), M, "Body", RD, bevel=.005)
for x in (-.2,.2):
    finish(box(.085,.022,.12,(x,-.124,.30)), M, "Metal", "#b8bec6", bevel=.008); finish(box(.055,.02,.05,(x,-.138,.325)), M, "Metal", "#dfe3e8", bevel=.008)
    finish(box(.10,.022,.07,(x,.124,.29)), M, "Metal", "#9aa1aa", bevel=.008)
finish(tube(smooth_path([(-.15,0,.44),(-.15,0,.50),(-.10,0,.545),(.10,0,.545),(.15,0,.50),(.15,0,.44)]), .024, 10), M, "Body", "#33353b", smooth=60)
for x in (-.15,.15): finish(box(.08,.09,.03,(x,0,.465)), M, "Metal", "#9aa1aa", bevel=.01)

# ------------------------------------------------------------------ SPARE BATTERY (a fat D cell, 0.27 thick, 0.62 tall)
M = "SpareBatteryModel"
def cell(c, n): return "#e6b22c" if .345 < c.z < .49 else "#1f2126"
finish(lathe([(0,.015),(.118,.015),(.128,.03),(.135,.05),(.135,.345),(.135,.4),(.135,.49),(.135,.515),(.128,.53),(.11,.535),(0,.535)], 28), M, "Body", INK, stripes=cell)
finish(lathe([(0,0),(.10,0),(.112,.01),(.112,.03),(0,.03)], 28), M, "Metal", "#b9bfc8")
finish(lathe([(.125,.525),(.112,.55),(.075,.556),(.062,.57),(.058,.605),(.045,.618),(0,.62)], 28), M, "Metal", "#d5d9df", wear=.6)
finish(lathe([(.134,.336),(.139,.34),(.139,.35),(.134,.354)], 28), M, "Metal", "#c9992a"); finish(lathe([(.134,.482),(.139,.486),(.139,.494),(.134,.498)], 28), M, "Metal", "#c9992a")
for s in (-1,1):
    bolt = [(.012,.115),(-.05,-.012),(-.006,-.012),(-.022,-.115),(.05,.028),(.006,.028),(.032,.115)]
    finish(poly([(s*-x,z) for x,z in bolt], .03, at=(0,s*.128,.19)), M, "Body", "#f3c64a", bevel=.004)
    for q in ((.055,.016),(.016,.055)): finish(box(q[0],.02,q[1],(0,s*.13,.42)), M, "Body", "#1f2126")

# ------------------------------------------------------------------ NOISE MAKER (wind-up alarm toy, 0.62 round)
M = "NoiseMakerModel"
finish(lathe([(0,-.16),(.25,-.16),(.295,-.145),(.31,-.12),(.30,-.095),(.30,.095),(.31,.12),(.295,.145),(.25,.16),(0,.16)], 40, (0,0,.33), FWD), M, "Body", "#cf3d30", wear=.6)
for y in (-.13,.13): finish(lathe([(.29,y-.02),(.318,y-.018),(.325,y),(.318,y+.018),(.29,y+.02)], 40, (0,0,.33), FWD), M, "Metal", "#e0ac40", wear=.6)
for s in (-1,1):   # a dial on both sides, so it reads from the hand and from the front
    R_ = FWD if s > 0 else BACK
    finish(lathe([(0,.012),(.225,.012),(.235,0)], 36, (0,s*.158,.33), R_), M, "Body", "#f3e8cb", wear=0)
    for i in range(12):
        a = 2*pi*i/12; big = i % 3 == 0
        finish(box(.022 if big else .012,.012,.05 if big else .028,(.19*math.sin(a),s*.171,.33+.19*math.cos(a)),(0,a,0)), M, "Body", "#2b2320", wear=0)
    finish(poly([(-.014,0),(-.01,.10),(0,.125),(.01,.10),(.014,0)], .012, at=(0,s*.178,.33), rot=(0,math.radians(-52)*-s,0)), M, "Body", "#2b2320", wear=0)
    finish(poly([(-.011,0),(-.008,.14),(0,.17),(.008,.14),(.011,0)], .012, at=(0,s*.184,.33), rot=(0,math.radians(48)*-s,0)), M, "Body", "#2b2320", wear=0)
    finish(lathe([(0,.02),(.018,.018),(.026,.006),(.026,0)], 12, (0,s*.178,.33), R_), M, "Metal", "#e0ac40")
for s in (-1,1):
    t = s*math.radians(24); c = Vector((s*.185,0,.665))
    finish(lathe([(0,.115),(.05,.108),(.10,.08),(.135,.035),(.148,-.005),(.15,-.02),(.135,-.022),(0,-.012)], 26, c, (0,t,0)), M, "Metal", "#e9b84a", wear=.7)
    d = Matrix.Rotation(t,3,'Y') @ Vector((0,0,1)); finish(lathe([(0,.03),(.018,.026),(.024,.01),(.02,0)], 10, c+d*.11, (0,t,0)), M, "Metal", "#b98a2e")
    finish(tube([Vector((s*.14,0,.585)), c], .02, 8), M, "Metal", "#8d939d")
    finish(tube([(s*.15,0,.10),(s*.215,0,.03)], .026, 10), M, "Metal", "#b98a2e"); finish(ball((s*.222,0,.032),.036,12), M, "Metal", "#e0ac40")
finish(tube([(0,0,.60),(0,0,.76)], .014, 8), M, "Metal", "#8d939d"); finish(tube([(-.045,0,.77),(.045,0,.77)], .032, 10), M, "Metal", "#cdd2d9")
finish(tube(smooth_path([(-.20,0,.77),(-.17,0,.86),(0,0,.90),(.17,0,.86),(.20,0,.77)]), .018, 8), M, "Metal", "#e0ac40", smooth=60)
finish(tube([(.29,0,.33),(.42,0,.33)], .022, 10), M, "Metal", "#b7bdc6")   # the key
for s in (-1,1): finish(tube(arc((.455,0,.33+s*.062),.048,0,2*pi,18), .017, 8), M, "Metal", "#d5d9df", smooth=60)
finish(ball((.44,0,.33),.03,10), M, "Metal", "#b7bdc6")

# ------------------------------------------------------------------ ROAD FLARE (0.92 tall)
M = "FlareModel"
def fl(c, n): return "#26231f" if c.z < .10 else "#f0e6cf" if .37 < c.z < .56 else "#c8322a"
finish(lathe([(0,0),(.082,0),(.092,.012),(.092,.10),(.088,.105),(.088,.37),(.088,.46),(.088,.56),(.088,.72),(0,.72)], 26), M, "Body", RED, stripes=fl)
for z in (.025,.05,.075): finish(lathe([(.088,z-.007),(.097,z-.005),(.097,z+.005),(.088,z+.007)], 26), M, "Body", "#3a362f")
for z in (.40,.53): finish(lathe([(.086,z-.008),(.0905,z-.006),(.0905,z+.006),(.086,z+.008)], 26), M, "Body", "#1f1d1a", wear=0)
for s in (-1,1): finish(poly([(0,.05),(.045,-.035),(-.045,-.035)], .02, at=(0,s*.083,.462)), M, "Body", "#d0322a", bevel=.003); finish(box(.009,.012,.035,(0,s*.094,.465)), M, "Body", "#f0e6cf", wear=0)
finish(lathe([(.09,.70),(.099,.705),(.10,.72),(.10,.88),(.09,.905),(.07,.912),(0,.912)], 26), M, "Body", "#ece2cb")
for i in range(16):
    a = 2*pi*i/16; finish(box(.008,.02,.12,(.1*math.cos(a),.1*math.sin(a),.79),(0,0,a+pi/2)), M, "Body", "#d9ccb0", bevel=.003)
finish(lathe([(0,.925),(.055,.925),(.06,.918),(.06,.90)], 20), M, "Body", "#6b3a26")
finish(tube(smooth_path([(.092,0,.70),(.112,0,.66),(.108,.01,.58)]), .011, 8), M, "Body", "#ece2cb")

# ------------------------------------------------------------------ LOCKPICKS (leather roll, 0.95 wide)
M = "LockpicksModel"; LE, LD = "#7d4d2c", "#5a341d"
finish(box(.82,.05,.46,(0,0,.24)), M, "Leather", LE, bevel=.02, seg=3)
finish(box(.80,.045,.25,(0,-.04,.15)), M, "Leather", "#8f5a34", bevel=.018, seg=3); finish(box(.80,.045,.25,(0,.04,.15)), M, "Leather", LD, bevel=.018, seg=3)
for s in (-1,1):   # the rolled-up ends
    finish(lathe([(0,0),(.055,0),(.075,.012),(.078,.04),(.078,.44),(.075,.468),(.055,.48),(0,.48)], 20, (s*.44,0,0)), M, "Leather", LE)
    for z in (0,.48): finish(tube([(s*.44+(.015+.05*i/20)*math.cos(i*.75),(.015+.05*i/20)*math.sin(i*.75),z) for i in range(21)], .006, 6), M, "Leather", LD)
for i in range(1,4):
    x = -.4+.2*i
    for k in range(6): finish(box(.008,.012,.024,(x,-.064,.05+k*.04)), M, "Leather", "#e3cf9f", wear=0)
for k in range(17): finish(box(.026,.012,.008,(-.36+k*.045,-.064,.262)), M, "Leather", "#e3cf9f", wear=0)
finish(box(.07,.125,.50,(-.30,0,.24)), M, "Leather", LD, bevel=.02); finish(box(.10,.02,.09,(-.30,-.07,.33)), M, "Metal", "#d8a441", bevel=.01); finish(box(.05,.026,.045,(-.30,-.07,.33)), M, "Leather", LD, bevel=.005)
tips = ([(0,.0),(0,.10),(.012,.15),(.045,.17)], [(0,.0),(0,.09),(.02,.11),(-.01,.13),(.02,.15),(0,.17)], [(0,.0),(0,.13),(.035,.15),(0,.18)], [(0,.0),(0,.16),(.05,.16)])
for i, x in enumerate((-.12,.03,.18,.31)):
    top = .76-.05*(i%2); col = ("#2c2e34","#a52b26","#2c2e34","#c08a2c")[i]
    finish(box(.045,.022,.20,(x,-.015,.42)), M, "Leather", col, bevel=.009, seg=3)
    finish(box(.022,.012,top-.50,(x,-.015,(top+.50)/2)), M, "Metal", "#cfd4da", bevel=.003)
    finish(tube([(x+a,-.015,top-.01+b) for a,b in tips[i]], .0095, 6), M, "Metal", "#dfe3e8")

# ------------------------------------------------------------------ VAN HORN (on the wall, y 0 = wall side, 1.2 x 1.3)
M = "VanHornModel"
finish(box(1.2,.11,1.3,(0,-.08,.65)), M, "Body", "#4c525c", bevel=.04, seg=3); finish(box(1.06,.03,1.16,(0,-.022,.65)), M, "Body", "#3a3f48", bevel=.012)
for sx in (-1,1):
    for z in (.09,1.21): screw(M, "Metal", (sx*.52,-.018,z), FWD, .038, "#c3c8cf")
def trumpet(x, L, r):
    p = [(0,-.02),(.05,-.02),(.06,.02),(.055,L*.35),(.07,L*.6),(.11,L*.82),(r*.8,L*.94),(r,L),(r*1.02,L+.015),(r*.95,L+.02),(r*.72,L*.93),(.085,L*.80),(.045,L*.6),(0,L*.55)]
    finish(lathe(p, 32, (x,0,.98), FWD), M, "Brass", "#e7b445", wear=.7)
    finish(lathe([(.05,0),(.095,0),(.10,.03),(.09,.05),(.05,.05)], 24, (x,-.02,.98), FWD), M, "Metal", "#aab0b8")
    finish(box(.05,.05,.13,(x,L*.45,.90)), M, "Metal", "#8d939d", bevel=.012); finish(tube([(x,-.02,.84),(x,L*.45,.85)], .02, 8), M, "Metal", "#8d939d")
trumpet(-.28,.74,.215); trumpet(.28,.58,.215)
finish(tube(smooth_path([(-.28,.02,.92),(-.24,.03,.80),(-.12,.03,.745),(.12,.03,.745),(.24,.03,.80),(.28,.02,.92)]), .026, 10), M, "Body", "#1e2025", smooth=60)
def hz(c, n):
    a = math.atan2(c.x, c.z-.38); return "#f0c02e" if int((a+pi)/(pi/8)) % 2 == 0 else "#1b1c20"
finish(lathe([(.225,.0),(.225,.045),(.30,.045),(.325,.03),(.33,-.02)], 48, (0,-.01,.38), FWD), M, "Body", "#f0c02e", stripes=hz)
finish(lathe([(.225,.02),(.235,.075),(.255,.075),(.262,.04)], 36, (0,-.01,.38), FWD), M, "Metal", "#c3c8cf")
finish(lathe([(0,.20),(.10,.195),(.17,.17),(.205,.12),(.215,.05),(.215,0),(0,0)], 32, (0,0,.38), FWD), M, "Button", "#df2f27", wear=.7)

# ------------------------------------------------------------------ FUZZY DICE (hang from z 0.95)
M = "FuzzyDiceModel"
def die(at, tilt, col, dot, seed):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=.33); o = obj(bm)
    m = o.modifiers.new("b",'BEVEL'); m.width=.07; m.segments=4; m = o.modifiers.new("s",'SUBSURF'); m.subdivision_type='SIMPLE'; m.levels=m.render_levels=1
    bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); o.modifiers.clear(); o.data = me
    for v in me.vertices: v.co *= 1+.05*noise.noise(v.co*34+Vector((seed,0,0)))
    mw = Matrix.Translation(at) @ Matrix.Rotation(tilt[1],4,'Z') @ Matrix.Rotation(tilt[0],4,'Y'); o.matrix_world = mw
    finish(o, M, "Fur", col, smooth=70, wear=.7)
    pips = {(0,-1,0):[(-.07,.07),(0,0),(.07,-.07)], (0,1,0):[(-.07,.07),(.07,.07),(-.07,-.07),(.07,-.07)], (1,0,0):[(-.07,.07),(.07,.07),(0,0),(-.07,-.07),(.07,-.07)], (-1,0,0):[(-.06,-.06),(.06,.06)], (0,0,1):[(0,0)], (0,0,-1):[(-.07,.08),(-.07,0),(-.07,-.08),(.07,.08),(.07,0),(.07,-.08)]}
    for n, ps in pips.items():
        n = Vector(n); q = n.to_track_quat('Z','Y').to_matrix().to_4x4()
        for a, b in ps:
            d = lathe([(0,.012),(.022,.011),(.031,.004),(.032,-.01)], 12); d.matrix_world = mw @ q @ Matrix.Translation((a,b,.163)); finish(d, M, "Fur", dot, wear=0)
die((-.21,0,.18),(math.radians(8),math.radians(18)),"#e2445a","#fff7ea",1); die((.21,0,.32),(math.radians(-6),math.radians(-24)),"#f2ecdf","#24242a",7)
finish(tube(smooth_path([(-.21,0,.33),(-.17,0,.6),(-.05,0,.86),(0,0,.95)]), .012, 8), M, "Fur", "#e9e1d0"); finish(tube(smooth_path([(.21,0,.47),(.16,0,.68),(.05,0,.88),(0,0,.95)]), .012, 8), M, "Fur", "#e9e1d0")
finish(tube(arc((0,0,1.0),.05,0,2*pi,14), .012, 8), M, "Fur", "#e9e1d0"); finish(ball((0,0,.94),.03,10), M, "Fur", "#e2445a")

# ------------------------------------------------------------------ VAN RADAR SCREEN (on the wall; the screen itself stays a part)
M = "VanRadarModel"; BE = "#c3bca6"
finish(box(2.1,.30,1.7,(0,-.12,.85)), M, "Case", BE, bevel=.09, seg=4)
finish(box(1.9,.10,1.5,(0,.035,.85)), M, "Case", "#9d9683", bevel=.04, seg=3)
for z in (.165,1.535): finish(box(1.84,.10,.07,(0,.075,z)), M, "Case", "#2b2d30", bevel=.025, seg=3)
for x in (-.885,.885): finish(box(.07,.10,1.44,(x,.075,.85)), M, "Case", "#2b2d30", bevel=.025, seg=3)
finish(box(1.74,.03,1.34,(0,.05,.85)), M, "Case", "#0c1a10")
for i in range(9): finish(box(.10,.14,.03,(-.6+i*.15,-.12,1.70)), M, "Case", "#4b483e", bevel=.008)
for i, z in enumerate((1.25,1.02)): finish(lathe([(0,.10),(.06,.10),(.075,.085),(.08,0)], 16, (1.05,-.10,z), RIGHT), M, "Case", "#2b2d30"); finish(box(.012,.02,.05,(1.153,-.10,z+.03)), M, "Case", "#f0e6cf", wear=0)
for i in range(5): finish(box(.02,.16,.03,(1.05,-.10,.45+i*.07)), M, "Case", "#4b483e")
finish(lathe([(0,.09),(.05,.09),(.075,.06),(.085,0)], 16, (.75,-.10,1.69)), M, "Metal", "#8d939d")
finish(tube([(.75,-.10,1.76),(.81,-.10,1.98)], .022, 10), M, "Metal", "#b7bdc6"); finish(tube([(.808,-.10,1.97),(.875,-.10,2.22)], .015, 10), M, "Metal", "#dfe3e8"); finish(ball((.88,-.10,2.24),.05,14), M, "Case", "#e23a30", wear=.8)
for x in (-.95,.95):
    for z in (.10,1.60): screw(M, "Metal", (x,.028,z), FWD, .03)

# ------------------------------------------------------------------ TEDDY BEAR (2.2 wide, 2.75 tall, sits, looks at +Y; middle at the origin)
M = "TeddyBearModel"; FUR, FUR2 = "#cf9fae", "#f0dcd2"
g = blob([((0,-.02,-.50),(.74,.66,.80),0), ((0,.02,-.80),(.76,.70,.55),0), ((0,0,.62),(.63,.56,.55),0), ((0,.10,.50),(.60,.52,.42),0),
          ((-.47,-.04,1.06),(.23,.12,.24),.15), ((.47,-.04,1.06),(.23,.12,.24),-.15),
          ((-.74,.14,-.12),(.24,.26,.28),0), ((-.86,.28,-.38),(.215,.25,.30),0), ((.74,.14,-.12),(.24,.26,.28),0), ((.86,.28,-.38),(.215,.25,.30),0),
          ((-.46,.45,-1.02),(.31,.45,.31),.25), ((-.56,.78,-1.0),(.29,.24,.34),.2), ((.46,.45,-1.02),(.31,.45,.31),-.25), ((.56,.78,-1.0),(.29,.24,.34),-.2)], .045, 5200, 6)
by = lambda x, z: .545+.15*math.sqrt(max(0,1-(x/.46)**2-((z+.55)/.52)**2))   # the belly's surface
finish(g, M, "Fur", FUR, smooth=180, wear=.25)
finish(ball((0,.545,-.55),(.46,.15,.52),24), M, "Fur", FUR2, wear=.1)                                  # belly
for k in range(7): finish(tube([(-.045,by(.045,-.86+k*.11)+.004,-.87+k*.11),(.045,by(.045,-.86+k*.11)+.004,-.85+k*.11)], .012, 6), M, "Detail", "#8a5a62", wear=0)
finish(tube([(0,by(0,-.92+k*.12)+.002,-.92+k*.12) for k in range(7)], .010, 6), M, "Detail", "#8a5a62", wear=0)
finish(ball((0,.52,.50),(.29,.20,.22),24), M, "Fur", FUR2, wear=.1)
finish(ball((0,.715,.60),(.105,.05,.07),16), M, "Detail", "#3a2328", wear=.6)
finish(tube([(0,.735,.54),(0,.735,.46)], .012, 6), M, "Detail", "#3a2328", wear=0)
for s in (-1,1):
    finish(tube(smooth_path([(0,.733,.46),(s*.06,.715,.415),(s*.13,.68,.43)]), .012, 6), M, "Detail", "#3a2328", wear=0)
    finish(lathe([(0,.045),(.05,.04),(.078,.02),(.08,-.02)], 20, (s*.225,.505,.775), (-pi/2+.22,0,-s*.35)), M, "Detail", "#17161a", wear=.7)
    finish(ball((s*.205,.553,.805),.017,8), M, "Detail", "#ffffff", wear=0)
    finish(ball((s*.47,.05,1.055),(.145,.045,.15),18,(0,0,-s*.15)), M, "Fur", FUR2, wear=.1)
    finish(ball((s*.60,.985,-1.0),(.20,.05,.235),20,(0,0,-s*.2)), M, "Fur", FUR2, wear=.1)
    for dx, dz in ((-.10,.30),(0,.335),(.10,.30)): pass
    finish(poly([(.02*s,.05),(s*.30,.19),(s*.36,.12),(s*.36,-.12),(s*.30,-.19),(.02*s,-.05)], .12, at=(0,.60,.19)), M, "Detail", "#a8323c", bevel=.045, seg=3)
    finish(box(.012,.03,.15,(s*.17,.665,.19),(0,s*.0,0)), M, "Detail", "#7e222b", bevel=.004)
finish(box(.13,.15,.15,(0,.61,.19)), M, "Detail", "#c43f49", bevel=.045, seg=3)
finish(tube([(.52*math.cos(a),.03+.50*math.sin(a),.165) for a in [2*pi*i/28 for i in range(29)]], .055, 8), M, "Detail", "#a8323c", smooth=60)
pt = [(-.09,-.08),(.085,-.09),(.09,.08),(-.08,.085)]; PC = Vector((.25,by(.25,-.72)-.008,-.72)); PR = (math.radians(14),0,-.42); finish(poly(pt, .03, at=PC, rot=PR), M, "Detail", "#6f8fa8", bevel=.01)   # a patch
for i in range(4):
    a, b = Vector(pt[i]), Vector(pt[(i+1)%4])
    for t in (.2,.5,.8):
        p = a.lerp(b,t)*.86; q = Matrix.Rotation(PR[2],3,'Z') @ Matrix.Rotation(PR[0],3,'X') @ Vector((p.x,.016,p.y)); finish(ball(PC+q,(.009,.007,.009),6), M, "Detail", "#f0dcd2", wear=0)

# ------------------------------------------------------------------ PAYPHONE (6.45 tall, stands on z 0, front = -Y)
M = "PayphoneModel"; HR = "#a02b26"
finish(box(1.0,1.0,.10,(0,.40,.05)), M, "Metal", "#3c4046", bevel=.03)
for sx in (-1,1):
    for sy in (-1,1): finish(lathe([(0,.07),(.05,.07),(.06,.05),(.06,0)], 6, (sx*.38,.40+sy*.38,.095)), M, "Metal", "#8d939d")
finish(lathe([(.36,.08),(.30,.16),(.25,.30),(.22,.34),(.22,4.0),(.32,4.15),(0,4.15)], 24, (0,.40,0)), M, "Metal", "#4a4f57")
side = [(.72,3.95),(-.30,3.95),(-.62,4.25),(-.86,4.9),(-.86,6.30),(.72,6.30)]
for s in (-1,1):
    finish(poly(side, .12, 'YZ', at=(s*1.25,0,0)), M, "Hood", HR, bevel=.035, seg=3)
    inner = [(.60,4.12),(-.25,4.12),(-.52,4.36),(-.72,4.95),(-.72,5.95),(.60,5.95)]
    finish(poly(inner, .03, 'YZ', at=(s*1.185,0,0)), M, "Hood", "#8f959e", bevel=.01)
    finish(tube([(s*1.25,y,z) for y,z in ((-.30,3.95),(-.62,4.25),(-.86,4.9),(-.86,6.30))], .075, 10), M, "Metal", "#c3c8cf", smooth=50)
finish(box(2.62,.12,2.4,(0,.70,5.12)), M, "Hood", HR, bevel=.03); finish(box(2.36,.04,2.1,(0,.625,5.1)), M, "Hood", "#7b818a", bevel=.01)
finish(box(2.70,1.72,.16,(0,-.07,6.34)), M, "Hood", HR, bevel=.06, seg=3); finish(box(2.44,1.4,.07,(0,-.05,6.235)), M, "Hood", "#d9d4c4", bevel=.02)
finish(box(2.72,.10,.30,(0,-.90,6.24)), M, "Hood", "#7e201c", bevel=.03); finish(box(2.74,.05,.05,(0,-.94,6.12)), M, "Metal", "#c3c8cf", bevel=.015)
# the phone
finish(box(1.62,.78,2.42,(0,.24,4.72)), M, "Phone", "#6d737c", bevel=.09, seg=4)
finish(box(1.44,.06,1.02,(0,-.155,5.05)), M, "Metal", "#b9bfc8", bevel=.03); finish(box(1.44,.06,.86,(0,-.155,4.05)), M, "Phone", "#4c515a", bevel=.03)
for r in range(4):
    for c in range(3):
        finish(box(.125,.06,.105,(.14+c*.165,-.20,5.28-r*.145)), M, "Phone", "#25272c", bevel=.022, seg=3); finish(box(.035,.006,.045,(.14+c*.165,-.231,5.28-r*.145)), M, "Phone", "#e9e4d4", wear=0)
finish(box(.58,.03,.68,(.305,-.18,5.065)), M, "Phone", "#8b919b", bevel=.012)
finish(box(.20,.06,.24,(.58+.0,-.19,4.58)), M, "Metal", "#d5d9df", bevel=.02); finish(box(.022,.03,.13,(.58,-.222,4.59)), M, "Phone", "#0e0f11", wear=0)
finish(box(.50,.02,.24,(.12,-.19,4.585)), M, "Phone", "#e9dfc0", bevel=.006)
for i in range(4): finish(box(.38 if i%2 else .42,.006,.018,(.12-.02*(i%2),-.203,4.665-i*.052)), M, "Phone", "#5b5648", wear=0)
finish(box(.34,.08,.26,(.42,-.18,3.83)), M, "Metal", "#b9bfc8", bevel=.03); finish(box(.24,.05,.16,(.42,-.205,3.82),(.18,0,0)), M, "Phone", "#17181b", bevel=.015)
finish(lathe([(0,.05),(.075,.05),(.09,.035),(.095,0)], 20, (-.36,-.18,4.0), BACK), M, "Metal", "#d5d9df"); finish(box(.014,.02,.07,(-.36,-.232,4.0)), M, "Phone", "#0e0f11", wear=0)
# handset on its hook, steel cord
hx = -.47
finish(box(.22,.16,.12,(hx,-.22,5.36)), M, "Metal", "#8d939d", bevel=.03); finish(box(.30,.13,.06,(hx,-.27,4.88)), M, "Metal", "#8d939d", bevel=.02)
finish(tube(smooth_path([(hx,-.34,5.42),(hx,-.44,5.28),(hx,-.46,4.95),(hx,-.44,4.62),(hx,-.34,4.48)]), lambda t: .075+.02*abs(2*t-1), 14), M, "Phone", "#1a1b1f", smooth=60, wear=.7)
for z, tilt in ((5.40,.35),(4.50,-.35)):
    finish(lathe([(0,.10),(.11,.10),(.15,.075),(.165,.02),(.15,-.05),(.09,-.08),(0,-.08)], 24, (hx,-.32,z), (-pi/2+tilt,0,0)), M, "Phone", "#1a1b1f", wear=.7)
cord = smooth_path([(hx,-.35,4.40),(hx-.02,-.42,4.05),(hx+.06,-.44,3.55),(hx+.30,-.36,3.28),(-.02,-.20,3.36),(.02,-.06,3.56)], 8)
finish(tube(cord, .034, 8), M, "Metal", "#aab0b8", smooth=60)
for i in range(2, len(cord)-2, 1): 
    d = (cord[i+1]-cord[i-1]).normalized(); q = d.to_track_quat('Z','Y').to_euler()
    o = lathe([(.03,-.014),(.043,-.01),(.043,.01),(.03,.014)], 10); o.matrix_world = Matrix.Translation(cord[i]) @ d.to_track_quat('Z','Y').to_matrix().to_4x4(); finish(o, M, "Metal", "#8d939d")
# shelf with the phone book
finish(box(1.5,.62,.07,(.0,.10,3.42)), M, "Metal", "#8d939d", bevel=.02)

S = hz_ = 0; hz = 0
exec(SRC[C1:D])

# ------------------------------------------------------------------ pictures: every model with stand-ins for the glowing Studio parts
exec(SRC[D:SRC.index("lid, gl, sp =")].replace('0,0,.8', '0,0,0'))
sc.render.resolution_x = 900; sc.render.resolution_y = 700
def glow(name, objs, col, e=2.2):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    b.inputs["Base Color"].default_value = (*[c**2.2 for c in srgb(col)],1); b.inputs["Emission Color"].default_value = (*[c**2.2 for c in srgb(col)],1); b.inputs["Emission Strength"].default_value = e
    for i, o in enumerate(objs): o.data.materials.append(m); o.name = name+str(i)
T, Rr = "FlashlightTemplateTemu_g", "MotionRadarModel_g"
disc = lambda r, at, rot=(0,0,0), h=.01: lathe([(0,h),(r,h),(r,0),(0,0)], 32, at, rot)
glow(T+"a", [disc(.11,(0,.77,0),FWD)]+[disc(.046,(x,.54,z),FWD) for x in (-.11,.11) for z in (.315,.425)], "#fff6dc", 6)
glow(T+"b", [box(.05,.07,.025,(-.12+i*.06,-.18,.262)) for i in range(5)], "#3cff78"); glow(T+"c", [box(.06,.06,.03,(s*.18,-.30,.255)) for s in (-1,1)], "#d61e1e")
glow(Rr+"a", [disc(.32,(0,.05,.13))], "#082812", .6); glow(Rr+"b", [lathe([(r-.012,.146),(r,.146),(r,.142),(r-.012,.142)],40,(0,.05,0)) for r in (.10,.22)]+[box(.60,.012,.008,(0,.05,.146)),box(.012,.60,.008,(0,.05,.146))], "#1e783c", 1)
glow(Rr+"c", [box(.03,.30,.01,(0,.20,.15)), disc(.03,(.30,-.42,.125),h=.03)], "#50ff82", 4); glow(Rr+"d", [box(.05,.05,.012,(.13,.20,.15)), ball((.34,-.518,.71),.035)], "#ff463c", 4)
glow("VanRadarModel_g", [box(1.7,.04,1.3,(0,.10,.85))], "#0c3a1c", .5); glow("PayphoneModel_g", [box(1.5,.05,.36,(0,-.17,5.78))], "#1e285a", .4)
sh = {"FlashlightTemplateTemu":((1.9,2.3,1.35),(0,.12,.08)), "FlashlightTemplateTemu ":((-1.6,-2.3,1.5),(0,.05,.1)), "MotionRadarModel":((-1.0,-2.0,2.3),(0,0,.1)), "MedkitModel":((-.65,-1.6,.95),(0,0,.27)),
  "SpareBatteryModel":((-.5,-1.4,.85),(0,0,.31)), "NoiseMakerModel":((-.8,-2.1,1.0),(.05,0,.46)), "FlareModel":((-.8,-1.95,1.0),(0,0,.46)), "LockpicksModel":((-.8,-2.4,1.2),(0,0,.46)),
  "VanHornModel":((2.1,3.4,1.6),(0,.15,.65)), "FuzzyDiceModel":((-.8,-2.6,.95),(0,0,.52)), "VanRadarModel":((2.0,5.3,1.8),(0,0,1.12)), "TeddyBearModel":((2.0,7.0,1.2),(0,.1,-.0)), "PayphoneModel":((-6.4,-14.5,6.6),(0,0,3.25)), "PayphoneModel ":((-1.1,-3.6,5.3),(0,0,4.75))}
import sys
only = [a for a in sys.argv if a.startswith("only=")]; only = only[0][5:].split(",") if only else None
for k, (f, t) in sh.items():
    n = k.strip()
    if only and n not in only: continue
    d = (Vector(f)-Vector(t)).length; s = d/3.2
    for l in [o for o in sc.objects if o.type == 'LIGHT']: bpy.data.objects.remove(l)
    for p, e, z, c in (((3,-4,5),420,2.5,(1,.95,.86)),((-4,-2,2.5),200,3,(.7,.8,1)),((1,4,4),300,2,(1,1,1)),((-2,4,1),120,3,(1,.95,.9))):
        q = Vector(p); q = Vector((q.x*s*.8, q.y*s*.8, q.z*s*.8)) + Vector(t); L_ = bpy.data.lights.new("l",'AREA'); L_.energy = e*s*s*.55; L_.size = z*s; L_.color = c; o = bpy.data.objects.new("l", L_); sc.collection.objects.link(o); o.location = q
        o.rotation_euler = (Vector(t)-q).to_track_quat('-Z','Y').to_euler()
    shot("preview_"+n+("_b" if k != n else "")+".png", n+"_", f, t)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE,"held_items.blend"))

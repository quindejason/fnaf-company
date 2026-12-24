# Knockout items (u250): Punch Box, Shutdown Remote, Freddy's shelf stand. Blender 5.3 headless:
#   blender -b -P build.py            -> knockout_items.blend, preview_*.png, out/<Model>_<Part>.lua (mesh data for install_models.lua)
# 1 unit = 1 stud. Blender +Y is Roblox -Z (forward), Z is up. One mesh per moving part and material; shading (soft AO, a
# light-to-dark gradient, worn edges) is painted into the vertex colours, so nothing needs a texture.
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix, noise
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, "out"); os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(4)
def srgb(h): h = h.lstrip('#'); return tuple(int(h[i:i+2], 16)/255 for i in (0, 2, 4))
MODELS = {}   # model -> part -> list of objects

def finish(o, model, part, col, smooth=35, bevel=0, seg=2, stripes=None, wear=.35):
    bpy.context.view_layer.objects.active = o
    if bevel:
        m = o.modifiers.new("b", 'BEVEL'); m.width = bevel; m.segments = seg; m.limit_method = 'ANGLE'; m.angle_limit = math.radians(40)
        m.harden_normals = False
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    o.modifiers.clear(); o.data = me
    me.transform(o.matrix_world); o.matrix_world = Matrix.Identity(4)
    for p in me.polygons: p.use_smooth = True
    me.set_sharp_from_angle(angle=math.radians(smooth))
    a = me.color_attributes.new("Col", 'FLOAT_COLOR', 'CORNER')
    for p in me.polygons:
        c = stripes(p.center, p.normal) if stripes else col
        c = srgb(c) if isinstance(c, str) else c
        for li in p.loop_indices: a.data[li].color = (*c, 1)
    o["wear"] = wear
    MODELS.setdefault(model, {}).setdefault(part, []).append(o)
    return o
def obj(bm, name="o"):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o
def box(sx, sy, sz, at=(0,0,0), rot=(0,0,0), taper=1.0):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts:
        k = taper if v.co.z > 0 else 1
        v.co = Vector((v.co.x*sx*k, v.co.y*sy*k, v.co.z*sz))
    o = obj(bm); o.matrix_world = Matrix.Translation(at) @ Matrix.Rotation(rot[2],4,'Z') @ Matrix.Rotation(rot[1],4,'Y') @ Matrix.Rotation(rot[0],4,'X'); return o
def lathe(profile, n=24, at=(0,0,0), rot=(0,0,0)):   # profile: (radius, z)
    bm = bmesh.new(); rings = []
    for r, z in profile:
        if r < 1e-4: rings.append([bm.verts.new((0,0,z))])
        else: rings.append([bm.verts.new((r*math.cos(2*math.pi*i/n), r*math.sin(2*math.pi*i/n), z)) for i in range(n)])
    for a, b in zip(rings, rings[1:]):
        for i in range(n):
            j = (i+1) % n
            f = [a[i % len(a)], a[j % len(a)], b[j % len(b)], b[i % len(b)]]
            f = list(dict.fromkeys(f))
            if len(f) > 2: bm.faces.new(f)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj(bm); o.matrix_world = Matrix.Translation(at) @ Matrix.Rotation(rot[2],4,'Z') @ Matrix.Rotation(rot[1],4,'Y') @ Matrix.Rotation(rot[0],4,'X'); return o
def tube(points, r, n=8, closed_ends=True):
    bm = bmesh.new(); rings = []; up = Vector((0,0,1)); prev = None
    for i, p in enumerate(points):
        t = (Vector(points[min(i+1,len(points)-1)]) - Vector(points[max(i-1,0)])).normalized()
        if prev is None: x = t.orthogonal().normalized()
        else: x = (prev - t*prev.dot(t)).normalized()
        prev = x; y = t.cross(x)
        rr = r(i/(len(points)-1)) if callable(r) else r
        rings.append([bm.verts.new(Vector(p) + (x*math.cos(2*math.pi*k/n) + y*math.sin(2*math.pi*k/n))*rr) for k in range(n)])
    for a, b in zip(rings, rings[1:]):
        for i in range(n): bm.faces.new((a[i], a[(i+1)%n], b[(i+1)%n], b[i]))
    if closed_ends: bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj(bm)
def star(r, r2, depth, at, rot=(0,0,0), n=5):
    bm = bmesh.new(); vs = []
    for i in range(n*2):
        a = math.pi/2 + math.pi*i/n; q = r if i % 2 == 0 else r2
        vs.append(bm.verts.new((q*math.cos(a), 0, q*math.sin(a))))
    f = bm.faces.new(vs); e = bmesh.ops.extrude_face_region(bm, geom=[f])
    for v in e["geom"]:
        if isinstance(v, bmesh.types.BMVert): v.co.y += depth
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj(bm); o.matrix_world = Matrix.Translation(at) @ Matrix.Rotation(rot[2],4,'Z') @ Matrix.Rotation(rot[0],4,'X'); return o
def blob(balls, voxel, tris, smooth=8):   # balls: (centre, radii, rotZ) joined, remeshed, smoothed: one organic skin
    bm = bmesh.new()
    for c, r, rot in balls:
        m = Matrix.Translation(c) @ Matrix.Rotation(rot,4,'Z') @ Matrix.Diagonal((*r,1))
        bmesh.ops.create_uvsphere(bm, u_segments=28, v_segments=18, radius=1, matrix=m)
    o = obj(bm); bpy.context.view_layer.objects.active = o
    m = o.modifiers.new("r",'REMESH'); m.mode='VOXEL'; m.voxel_size=voxel
    s = o.modifiers.new("s",'SMOOTH'); s.factor=.5; s.iterations=smooth
    bpy.context.view_layer.update()
    n = len(o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.polygons)*2
    d = o.modifiers.new("d",'DECIMATE'); d.ratio=min(1,tris/n); d.use_collapse_triangulate=True
    return o

RED, RED2, CREAM, BLUE, NAVY, BRASS, STEEL, DARK, WOOD, GOLD = "#c8262a","#8f1a20","#efe2c4","#2f5fa8","#20304f","#d8a441","#a9b0b8","#2b2d33","#8a5a34","#f0b63c"

# ------------------------------------------------------------------ PUNCH BOX (1.9 wide; a wind-up jack-in-the-box)
M = "PunchBoxModel"
S = 1.8; H = 1.55; T = .13
def panel(c, n):   # circus stripes, red and cream, fanning a little toward the top
    if abs(n.z) > .7: return RED2
    u = c.x if abs(n.y) > abs(n.x) else c.y
    return RED if int(math.floor(u/(S/6) + 100.5)) % 2 == 0 else CREAM
def striped(sx, sy, sz, at, cuts):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts: v.co = Vector((v.co.x*sx, v.co.y*sy, v.co.z*sz))
    ax = 0 if sx > sy else 1
    for k in range(1, 6):
        d = -S/2 + S*k/6; co = Vector((0,0,0)); no = Vector((0,0,0)); co[ax] = d; no[ax] = 1
        bmesh.ops.bisect_plane(bm, geom=bm.verts[:]+bm.edges[:]+bm.faces[:], plane_co=co, plane_no=no)
    o = obj(bm); o.matrix_world = Matrix.Translation(at); return o
for s in (-1, 1):
    finish(striped(S, T, H, (0, s*(S/2-T/2), H/2+.08), 6), M, "Box", RED, stripes=panel)
    finish(striped(T, S-2*T, H, (s*(S/2-T/2), 0, H/2+.08), 6), M, "Box", RED, stripes=panel)
finish(box(S-2*T, S-2*T, .08, (0,0,.2)), M, "Box", "#1a1010")
for s in (-1, 1):   # plinth and rim, mitred look
    pass
finish(box(S+.16, S+.16, .2, (0,0,.1)), M, "Box", NAVY, bevel=.04)
for s in (-1,1):
    finish(box(S+.1, .16, .14, (0, s*(S/2-.03), H+.1)), M, "Box", NAVY, bevel=.035)
    finish(box(.16, S-.2, .14, (s*(S/2-.03), 0, H+.1)), M, "Box", NAVY, bevel=.035)
for sx in (-1,1):   # brass corner straps with a rivet
    for sy in (-1,1):
        for z in (.36, H-.12):
            finish(box(.2, .05, .26, (sx*(S/2-.07), sy*(S/2+.015), z)), M, "Metal", BRASS, bevel=.015)
            finish(box(.05, .2, .26, (sx*(S/2+.015), sy*(S/2-.07), z)), M, "Metal", BRASS, bevel=.015)
            finish(lathe([(0,.035),(.03,.028),(.04,0)], 8, (sx*(S/2-.09), sy*(S/2+.04), z), (-sy*math.pi/2,0,0)), M, "Metal", "#f3cd77")
# front medallion: a navy disc with a gold star
finish(lathe([(0,.07),(.36,.07),(.4,.045),(.42,0)], 28, (0, S/2, .88), (-math.pi/2,0,0)), M, "Box", NAVY)
finish(lathe([(.36,.06),(.38,.09),(.42,.09),(.44,.06),(.44,0)], 28, (0, S/2, .88), (-math.pi/2,0,0)), M, "Metal", BRASS)
finish(star(.28, .125, .06, (0, S/2+.055, .87)), M, "Metal", "#ffd46a", bevel=.018)
# crank on the right side
finish(lathe([(0,.1),(.12,.1),(.15,.06),(.15,0)], 16, (S/2, 0, .85), (0,math.pi/2,0)), M, "Metal", BRASS)
finish(tube([(S/2+.05,0,.85),(S/2+.2,0,.85),(S/2+.24,0,.83),(S/2+.26,0,.78),(S/2+.26,0,.5),(S/2+.28,0,.45),(S/2+.33,0,.43)], .038, 8), M, "Metal", STEEL)
finish(lathe([(0,-.02),(.07,0),(.1,.08),(.1,.2),(.07,.28),(0,.3)], 14, (S/2+.3,0,.43), (0,math.pi/2,0)), M, "Box", RED)
# lid (origin at the hinge line, back edge: y = -S/2)
L = "Lid"; hz = H+.17
finish(box(S+.1, S+.1, .13, (0, 0, hz+.065)), M, L, NAVY, bevel=.04)
def lidc(c, n):
    a = math.atan2(c.y, c.x); return RED if int((a+math.pi)/(math.pi/6)) % 2 == 0 else CREAM
finish(lathe([(0,.16),(.3,.15),(.58,.09),(.74,.0)], 24, (0,0,hz+.13)), M, L, RED, stripes=lidc)
finish(lathe([(0,.16),(.09,.13),(.13,.06),(.09,0)], 14, (0,0,hz+.27)), M, L, GOLD)
# spring: one stud long along +Y (Studio stretches Z), radius .24
turns = 7; pts = [(.24*math.cos(2*math.pi*turns*i/126), i/126, .24*math.sin(2*math.pi*turns*i/126)) for i in range(127)]
finish(tube(pts, .04, 6), M, "Spring", STEEL, wear=.1)
# glove: fist forward (+Y), thumb on its left, cuff behind; origin = wrist
g = blob([((.04,.66,.0),(.46,.40,.42),0), ((.06,.92,.13),(.42,.27,.30),0), ((.05,.9,-.17),(.40,.27,.24),0), ((0,.3,0),(.33,.32,.33),0),
          ((-.42,.42,.1),(.17,.24,.17),.35), ((-.52,.66,.12),(.16,.24,.165),.1), ((-.47,.88,.12),(.145,.17,.15),-.5)], .035, 1700, 5)
finish(g, M, "Glove", RED, smooth=70, wear=.5)
finish(lathe([(.3,-.02),(.35,.0),(.365,.05),(.355,.26),(.33,.3),(.27,.3)], 24, (0,0,0), (-math.pi/2,0,0)), M, "Glove", CREAM)
finish(lathe([(.36,.1),(.375,.11),(.375,.18),(.36,.19)], 24, (0,0,0), (-math.pi/2,0,0)), M, "Glove", NAVY)
finish(lathe([(0,-.02),(.3,-.02)], 24, (0,0,0), (-math.pi/2,0,0)), M, "Glove", "#3a2020")

# ------------------------------------------------------------------ SHUTDOWN REMOTE (hand sized: 1.35 tall; button faces +Y... toward the holder is -Y)
M = "ShutdownRemoteModel"
bm = bmesh.new()   # body: a waisted slab, outline swept in depth
prof = [(.0,-.7),(.2,-.7),(.27,-.64),(.27,-.3),(.24,-.1),(.3,.1),(.34,.25),(.34,.56),(.27,.64),(0,.64)]
pts2 = prof + [(-x,z) for x,z in prof[-2:0:-1]]
vs = [bm.verts.new((x,-.13,z)) for x,z in pts2]; f = bm.faces.new(vs); e = bmesh.ops.extrude_face_region(bm, geom=[f])
for v in e["geom"]:
    if isinstance(v, bmesh.types.BMVert): v.co.y += .26
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
finish(obj(bm), M, "Body", DARK, bevel=.05, seg=3)
def haz(c, n): return "#f2c230" if int(math.floor((c.x+c.z)/.11+50)) % 2 == 0 else "#1c1c1e"
bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=.5)   # hazard band under the button
for v in bm.verts: v.co = Vector((v.co.x*.5, 0, v.co.y*.17))
for k in range(-6,7): bmesh.ops.bisect_plane(bm, geom=bm.verts[:]+bm.edges[:]+bm.faces[:], plane_co=(k*.11,0,0), plane_no=(1,0,1))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
o = obj(bm); o.matrix_world = Matrix.Translation((0,-.137,-.02))
if o.data.polygons[0].normal.y > 0: o.data.flip_normals()
finish(o, M, "Body", DARK, stripes=haz)
finish(lathe([(.2,0),(.29,.0),(.3,.03),(.27,.075),(.22,.08),(.2,.05)], 28, (0,-.125,.33), (math.pi/2,0,0)), M, "Metal", STEEL)
finish(lathe([(0,.19),(.12,.18),(.185,.14),(.2,.09),(.17,.0)], 28, (0,-.13,.33), (math.pi/2,0,0)), M, "Button", "#e0241f", wear=.5)
finish(box(.34,.03,.16,(0,-.135,-.27)), M, "Metal", "#5b626b", bevel=.012)   # screen frame
finish(box(.28,.012,.105,(0,-.152,-.27)), M, "Screen", "#7dff9a")
for i in (-1,0,1): finish(box(.075,.05,.05,(i*.115,-.14,-.44)), M, "Body", "#54585f" if i else RED, bevel=.012)
for z in (-.54,-.6): finish(box(.24,.02,.022,(0,-.137,z)), M, "Body", "#121316")
finish(lathe([(0,.0),(.06,0),(.06,.1),(.04,.12),(0,.12)], 12, (.22,0,.61)), M, "Metal", STEEL)   # antenna
finish(tube([(.22,0,.7),(.235,0,.95),(.262,0,1.18)], lambda t: .022-.008*t, 8), M, "Metal", "#cfd5da")
finish(lathe([(0,.09),(.035,.075),(.048,.045),(.035,.012),(0,0)], 10, (.262,0,1.16)), M, "Button", "#e0241f")
for s in (-1,1): finish(box(.03,.2,.34,(s*.278,0,-.46)), M, "Body", "#17181b", bevel=.012)   # rubber grips
for sx in (-1,1):
    for z in (.56,): finish(lathe([(0,.02),(.025,.015),(.032,0)], 8, (sx*.27,-.13,z), (math.pi/2,0,0)), M, "Metal", "#cfd5da")

# ------------------------------------------------------------------ FREDDY'S STAND (sits on the van wall; figure stands at the origin, faces +Y)
M = "FreddyStandModel"
def ang(c, n): a = math.atan2(c.y, c.x); return RED if int((a+math.pi)/(math.pi/8)) % 2 == 0 else CREAM
finish(lathe([(0,-.42),(.95,-.42),(1.0,-.38),(1.0,-.24)], 32), M, "Body", NAVY)
finish(lathe([(.97,-.24),(.97,-.07)], 32), M, "Body", RED, stripes=ang)
finish(lathe([(1.0,-.07),(1.0,-.03),(.96,0),(0,0)], 32), M, "Body", "#3a2352")
finish(lathe([(.99,-.25),(1.03,-.23),(1.03,-.2),(.92,-.19)], 32), M, "Metal", BRASS)
finish(lathe([(.92,-.1),(1.03,-.085),(1.04,-.05),(1.0,-.03)], 32), M, "Metal", BRASS)
# arched back card
bm = bmesh.new(); W = 1.02; pts3 = [(W,-.3),(W,1.25)] + [(W*math.cos(a), 1.25+W*.95*math.sin(a)) for a in [math.pi*i/16 for i in range(1,16)]] + [(-W,1.25),(-W,-.3)]
vs = [bm.verts.new((x,-.86,z)) for x,z in pts3]; f = bm.faces.new(vs); e = bmesh.ops.extrude_face_region(bm, geom=[f])
for v in e["geom"]:
    if isinstance(v, bmesh.types.BMVert): v.co.y -= .12
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
finish(obj(bm), M, "Body", "#4a2a6e", bevel=.03)
bm = bmesh.new()   # sunburst rays behind him
c0 = bm.verts.new((0,-.835,1.0)); N = 24; ring = []
for i in range(N):
    a = 2*math.pi*i/N; d = Vector((math.cos(a), math.sin(a))); t = .02
    while True:
        p = Vector((0,1.0)) + d*t
        ins = (abs(p.x) < W-.1 and -.25 < p.y <= 1.25) or (p.y > 1.25 and (p.x/(W-.1))**2 + ((p.y-1.25)/(W*.95-.1))**2 < 1)
        if not ins: break
        t += .01
    ring.append(bm.verts.new((d.x*t, -.835, 1.0+d.y*t)))
for i in range(N): bm.faces.new((c0, ring[i], ring[(i+1)%N]))
o = obj(bm); 
if o.data.polygons[0].normal.y < 0: o.data.flip_normals()
idx = {p.index: p.index for p in o.data.polygons}
def ray(c, n): a = math.atan2(c.z-1.0, c.x); return "#6b3fa0" if int((a+2*math.pi)/(2*math.pi/N)) % 2 == 0 else "#55308a"
finish(o, M, "Body", RED, stripes=ray, wear=0)
arch = [(W-.02,-.86,-.2),(W-.02,-.86,.4),(W-.02,-.86,1.25)] + [((W-.02)*math.cos(a), -.86, 1.25+(W*.95-.02)*math.sin(a)) for a in [math.pi*i/20 for i in range(1,20)]] + [(-W+.02,-.86,1.25),(-W+.02,-.86,.4),(-W+.02,-.86,-.2)]
finish(tube(arch, .055, 8), M, "Metal", BRASS)
for i in (0,1,2,3,4,5,7,8,9,10,11,12):   # marquee bulbs along the arch
    a = math.pi*i/12; finish(lathe([(0,.1),(.045,.085),(.065,.04),(.05,0)], 10, ((W-.02)*math.cos(a), -.81, 1.25+(W*.95-.02)*math.sin(a)), (-math.pi/2,0,0)), M, "Bulbs", "#ffe7a8")
for s in (-1,1):
    for z in (.2,.55,.9): finish(lathe([(0,.1),(.045,.085),(.065,.04),(.05,0)], 10, (s*(W-.02), -.81, z), (-math.pi/2,0,0)), M, "Bulbs", "#ffe7a8")
finish(star(.26,.115,.07,(0,-.83,2.2)), M, "Metal", "#ffd46a", bevel=.02)

# ------------------------------------------------------------------ paint: AO + gradient + worn edges, then join, export
def dirs(n):
    out = []
    for i in range(n):
        z = 1-(i+.5)/n; r = math.sqrt(1-z*z); a = i*2.399963; out.append(Vector((r*math.cos(a), r*math.sin(a), z)))
    return out
DIRS = dirs(40)
SEP = {"Glove","Spring"}   # moving pieces: shaded alone
for M, parts in MODELS.items():
    groups = [[p] for p in parts if p in SEP] + [[p for p in parts if p not in SEP]]
    for grp in groups:
        verts, polys = [], []
        for p in grp:
            for o in parts[p]:
                b = len(verts); verts += [v.co.copy() for v in o.data.vertices]; polys += [[b+i for i in f.vertices] for f in o.data.polygons]
        tree = BVHTree.FromPolygons(verts, polys)
        zs = [v.z for v in verts]; z0, z1 = min(zs), max(zs); rad = .55*max(.6, min(1.4, z1-z0))
        for p in grp:
            for o in parts[p]:
                me = o.data; bm = bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table()
                conv = {}
                for v in bm.verts:
                    ang = [e.calc_face_angle_signed(0) for e in v.link_edges if len(e.link_faces) == 2]
                    conv[v.index] = max(0, min(1, max(ang, default=0)/.9))
                bm.free()
                a = me.color_attributes["Col"]; cache = {}
                for poly in me.polygons:
                    for li in poly.loop_indices:
                        vi = me.loops[li].vertex_index; n = me.corner_normals[li].vector if hasattr(me,"corner_normals") else poly.normal
                        n = Vector(n); k = (vi, round(n.x,1), round(n.y,1), round(n.z,1))
                        if k not in cache:
                            q = n.to_track_quat('Z','Y'); hit = 0; at = me.vertices[vi].co*.92 + poly.center*.08 + n*.012
                            for d in DIRS:
                                h = tree.ray_cast(at, q @ d, rad)
                                if h[0]: hit += 1 - h[3]/rad
                            ao = 1 - .55*(hit/len(DIRS))**.8
                            g = .88 + .16*((me.vertices[vi].co.z-z0)/max(.01,z1-z0))
                            g *= .93 + .09*n.z + .05*noise.noise(me.vertices[vi].co*2.3)
                            cache[k] = (ao*g, conv[vi]*o["wear"]*.5)
                        s, w = cache[k]; c = a.data[li].color
                        rgb = [min(1, c[i]*s) for i in range(3)]; rgb = [rgb[i]+(min(1,c[i]*1.25+.12)-rgb[i])*w for i in range(3)]
                        a.data[li].color = (*rgb, 1)

LIDPIV = Vector((0, -S/2-.02, hz)); PIV = {("PunchBoxModel","Lid"): LIDPIV}
total = 0
for M, parts in MODELS.items():
    for p, objs in parts.items():
        bpy.ops.object.select_all(action='DESELECT')
        for o in objs: o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1: bpy.ops.object.join()
        o = objs[0]; o.name = M+"_"+p; me = o.data; me.calc_loop_triangles()
        piv = PIV.get((M,p), Vector((0,0,0)))
        V, N_, C, T_ = {}, {}, {}, []
        vl, nl, cl = [], [], []
        def key(d, l, k):
            if k not in d: d[k] = len(d)+1; l.append(k)
            return d[k]
        for t in me.loop_triangles:
            row = []
            for li in t.loops:
                co = me.vertices[me.loops[li].vertex_index].co - piv; n = me.corner_normals[li].vector; c = me.color_attributes["Col"].data[li].color
                row += [key(V, vl, (round(co.x,3), round(co.z,3), round(-co.y,3))), key(N_, nl, (round(n.x,2), round(n.z,2), round(-n.y,2))),
                        key(C, cl, tuple(int(round(x*51))*5 for x in c[:3]))]
            if len({row[0],row[3],row[6]}) == 3: T_.append(row)
        total += len(T_)
        j = lambda L: ",".join(f"{x:g}" for r in L for x in r)
        open(os.path.join(OUT, f"{M}_{p}.lua"), "w", newline="\n").write(
            f'return {{ model = "{M}", part = "{p}", pivot = {{ {piv.x:.3f}, {piv.z:.3f}, {-piv.y:.3f} }},\nv = {{{j(vl)}}},\nn = {{{j(nl)}}},\nc = {{{j(cl)}}},\nt = {{{j(T_)}}} }}\n')
        print("PART", M, p, "tris", len(T_), "verts", len(vl))
print("TOTAL", total)

# ------------------------------------------------------------------ previews
sc = bpy.context.scene
mat = bpy.data.materials.new("vc"); mat.use_nodes = True; nt = mat.node_tree
bs = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); at = nt.nodes.new("ShaderNodeVertexColor"); at.layer_name = "Col"
gm = nt.nodes.new("ShaderNodeGamma"); gm.inputs[1].default_value = 2.2; nt.links.new(at.outputs[0], gm.inputs[0]); nt.links.new(gm.outputs[0], bs.inputs["Base Color"]); bs.inputs["Roughness"].default_value = .55
for o in sc.objects:
    if o.type == 'MESH': o.data.materials.clear(); o.data.materials.append(mat)
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND').inputs[0].default_value = (.12,.13,.17,1)
def light(at, e, s, col=(1,1,1)):
    l = bpy.data.lights.new("l",'AREA'); l.energy = e; l.size = s; l.color = col; o = bpy.data.objects.new("l", l); sc.collection.objects.link(o); o.location = at
    o.rotation_euler = (-Vector(at)+Vector((0,0,.8))).to_track_quat('-Z','Y').to_euler()
light((3,4,5),420,2.5,(1,.95,.86)); light((-4,2,2.5),160,3,(.7,.8,1)); light((-1,-4,4),260,2)
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 60
for e in ("BLENDER_EEVEE","BLENDER_EEVEE_NEXT"):
    try: sc.render.engine = e; break
    except TypeError: pass
sc.render.resolution_x = 760; sc.render.resolution_y = 680; sc.view_settings.view_transform = 'Standard'
def shot(name, show, frm, to):
    for o in sc.objects:
        if o.type == 'MESH': o.hide_render = not o.name.startswith(show)
    cam.location = frm; cam.rotation_euler = (Vector(to)-Vector(frm)).to_track_quat('-Z','Y').to_euler()
    sc.render.filepath = os.path.join(HERE, name); bpy.ops.render.render(write_still=True)
lid, gl, sp = (sc.objects["PunchBoxModel_"+n] for n in ("Lid","Glove","Spring"))
gl.hide_render = True
G0 = gl.matrix_world.copy()
def pose(open_):
    lid.matrix_world = Matrix.Translation(LIDPIV) @ Matrix.Rotation(math.radians(115) if open_ else 0,4,'X') @ Matrix.Translation(-LIDPIV)
    tilt = Matrix.Translation((0,0,1.0)) @ Matrix.Rotation(math.radians(50),4,'X')
    sp.matrix_world = tilt @ Matrix.Diagonal((1,1.5,1,1)); gl.matrix_world = tilt @ Matrix.Translation((0,1.5,0))
pose(False); 
def hide(n, v): sc.objects[n].hide_viewport = v
shot("preview_punchbox.png", ("PunchBoxModel_Box","PunchBoxModel_Metal","PunchBoxModel_Lid"), (3.2,5.4,3.3), (0,0,.95))
pose(True); shot("preview_punchbox_open.png", "PunchBoxModel", (5,5.4,3.6), (0,.7,1.6))
lid.matrix_world = gl.matrix_world = sp.matrix_world = Matrix.Identity(4)
sc.objects["PunchBoxModel_Glove"].hide_render=False; shot("preview_glove.png", "PunchBoxModel_Glove", (-2.2,3.2,2.2), (0,.45,0))
shot("preview_remote.png", "ShutdownRemote", (-1.3,-3.6,1.3), (0,0,.18))
shot("preview_stand.png", "FreddyStand", (2.2,6.4,2.4), (0,-.3,.95))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE,"knockout_items.blend"))

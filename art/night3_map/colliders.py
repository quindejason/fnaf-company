# Night 3: build simple box colliders from the map's real wall/floor geometry.
# blender -b map_src.blend --python colliders.py   -> out/colliders.json (Roblox coords, BEFORE the lot offset)
import bpy, bmesh, json, os, math, re
from collections import defaultdict

W = os.path.dirname(bpy.data.filepath)
S = 0.35
FLOOR_Z = -7.2
CELL = 0.5                      # studs
SLAB = (1.4, 6.2)               # wall band: above a step, below a doorway head
COLS = {"Walls", "Floor and ceiling", "Grilles", "Vents partition", "Vents Structure", "Metal", "Structure2"}   # no "Door"

def unexclude(lc):
    if lc.collection.name != "Empty for Stand": lc.exclude = False
    for c in lc.children: unexclude(c)
unexclude(bpy.context.view_layer.layer_collection)
bpy.context.view_layer.update()
dg = bpy.context.evaluated_depsgraph_get()

def R(v):  # Blender world -> Roblox studs (matches export.py to_rbx)
    return (v[0] * S, (v[2] - FLOOR_Z) * S, -v[1] * S)

wall = set()
floor = {}            # cell -> top y
stats = defaultdict(int)
for o in bpy.data.objects:
    if o.type != 'MESH' or o.hide_render: continue
    col = o.users_collection[0].name
    if col not in COLS: continue
    stats[col] += 1
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    me.transform(o.matrix_world)
    me.calc_loop_triangles()
    vs = [R(v.co) for v in me.vertices]
    for t in me.loop_triangles:
        a, b, c = (vs[i] for i in t.vertices)
        ys = (a[1], b[1], c[1])
        ny = t.normal[2]      # Blender Z = Roblox up
        lo, hi = min(ys), max(ys)
        isfloor = abs(ny) > 0.7 and -1.0 < hi and lo < 3.6
        iswall = hi > SLAB[0] and lo < SLAB[1] and abs(ny) <= 0.7
        if not (isfloor or iswall): continue
        L = max(math.dist(a, b), math.dist(b, c), math.dist(c, a))
        n = max(1, int(L / 0.22) + 1)
        for i in range(n + 1):
            for j in range(n + 1 - i):
                u, v = i / n, j / n
                w = 1 - u - v
                x = a[0] * u + b[0] * v + c[0] * w
                y = a[1] * u + b[1] * v + c[1] * w
                z = a[2] * u + b[2] * v + c[2] * w
                k = (math.floor(x / CELL), math.floor(z / CELL))
                if iswall and SLAB[0] < y < SLAB[1]:
                    wall.add(k)
                elif isfloor and -1.0 < y < 3.6:
                    if y > floor.get(k, -99): floor[k] = y
    bpy.data.meshes.remove(me)

# back door cut (Night 3 office north wall, matches Studio BackDoor_u2)
wall = {k for k in wall if not (-10.2 <= (k[0] + 0.5) * CELL <= -4.8 and 63.5 <= (k[1] + 0.5) * CELL <= 70.5)}
print("objects", dict(stats), "wall cells", len(wall), "floor cells", len(floor))

def rects(cells):
    # greedy: row runs, then merge identical runs downward
    rows = defaultdict(list)
    for (i, j) in cells: rows[j].append(i)
    runs = defaultdict(list)   # j -> [(i0,i1)]
    for j, xs in rows.items():
        xs.sort(); s = p = xs[0]
        for x in xs[1:]:
            if x == p + 1: p = x
            else: runs[j].append((s, p)); s = p = x
        runs[j].append((s, p))
    open_, out = {}, []
    for j in sorted(runs):
        cur = {}
        for r in runs[j]:
            if r in open_ and open_[r][1] == j - 1: cur[r] = (open_[r][0], j)
            else: cur[r] = (j, j)
        for r, (j0, j1) in open_.items():
            if r not in cur or cur[r][0] != j0: out.append((r[0], r[1], j0, j1))
        open_ = cur
    for r, (j0, j1) in open_.items(): out.append((r[0], r[1], j0, j1))
    return out

wr = rects(wall)
# floors: quantise height to 0.25, merge cells of equal height
byh = defaultdict(set)
for k, y in floor.items(): byh[round(y * 4) / 4].add(k)
fr = []
for h, cells in byh.items():
    for (i0, i1, j0, j1) in rects(cells): fr.append((i0, i1, j0, j1, h))
out = {"cell": CELL, "slab": SLAB,
       "walls": [[i0 * CELL, (i1 + 1) * CELL, j0 * CELL, (j1 + 1) * CELL] for (i0, i1, j0, j1) in wr],
       "floors": [[i0 * CELL, (i1 + 1) * CELL, j0 * CELL, (j1 + 1) * CELL, h] for (i0, i1, j0, j1, h) in fr]}
json.dump(out, open(os.path.join(W, "out", "colliders.json"), "w"))
# ascii preview of walls at 1.5 studs
ii = [k[0] for k in wall]; jj = [k[1] for k in wall]
print("walls rects", len(wr), "floor rects", len(fr), "x", min(ii) * CELL, max(ii) * CELL, "z", min(jj) * CELL, max(jj) * CELL)

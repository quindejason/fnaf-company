"""blender -b walkie.blend --python export.py -- <workdir> <out.glb>   one painted body, the button, and the parts that light up"""
import bpy, sys, os
import numpy as np
a = sys.argv[sys.argv.index("--") + 1:]; OUT, GLB = a; K = 0.1155            # 1 unit -> studs (about 1.1 studs tall, 1.55 with the antenna)
def only(objs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs: o.hide_set(False); o.hide_render = False; o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
O = bpy.data.objects
only([O["low_shell"], O["low_antenna"], O["low_knob"], O["low_clip"]]); bpy.ops.object.join(); O["low_shell"].name = "WalkieBody"
O["low_talk"].name = "WalkieButton"; O["glow_button"].name = "WalkieGlowButton"; O["glow_grille"].name = "WalkieGlowGrille"; O["glow_lamp"].name = "WalkieLamp"
keep = ["WalkieBody", "WalkieButton", "WalkieGlowButton", "WalkieGlowGrille", "WalkieLamp"]
for o in list(O):
    if o.name not in keep: bpy.data.objects.remove(o)
def load(f, data):
    i = bpy.data.images.load(os.path.join(OUT, f)); i.colorspace_settings.name = "Non-Color" if data else "sRGB"; return i
r, m = load("rough.png", 1), load("metal.png", 1); n = r.size[0]
R, M = np.empty(n * n * 4, np.float32), np.empty(n * n * 4, np.float32); r.pixels.foreach_get(R); m.pixels.foreach_get(M)
R, M = R.reshape(n, n, 4), M.reshape(n, n, 4); q = np.ones((n, n, 4), np.float32); q[..., 0] = 1; q[..., 1] = R[..., 0]; q[..., 2] = M[..., 0]
if n > 1024: q = (q[::2, ::2] + q[1::2, ::2] + q[::2, 1::2] + q[1::2, 1::2]) / 4
k = q.shape[0]; orm = bpy.data.images.new("orm", k, k, alpha=False); orm.colorspace_settings.name = "Non-Color"; orm.pixels.foreach_set(q.ravel()); orm.filepath_raw = os.path.join(OUT, "orm.png"); orm.file_format = "PNG"; orm.save()
orm = load("orm.png", 1)
mat = bpy.data.materials.new("WalkiePaint"); mat.use_nodes = True; nt = mat.node_tree; b = next(x for x in nt.nodes if x.type == "BSDF_PRINCIPLED")
def tex(i): t = nt.nodes.new("ShaderNodeTexImage"); t.image = i; return t
nt.links.new(tex(load("color.png", 0)).outputs[0], b.inputs["Base Color"])
s = nt.nodes.new("ShaderNodeSeparateColor"); nt.links.new(tex(orm).outputs[0], s.inputs[0]); nt.links.new(s.outputs[1], b.inputs["Roughness"]); nt.links.new(s.outputs[2], b.inputs["Metallic"])
nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(tex(load("normal.png", 1)).outputs[0], nm.inputs["Color"]); nt.links.new(nm.outputs[0], b.inputs["Normal"])
for nme in keep:
    o = O[nme]; me = o.data; me.materials.clear()
    for x in list(me.attributes):
        if x.name in ("cls", "c"): me.attributes.remove(x)
    if nme in ("WalkieBody", "WalkieButton"): me.materials.append(mat)
    else:
        g = bpy.data.materials.new(nme); g.use_nodes = True; next(x for x in g.node_tree.nodes if x.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.6, .05, .04, 1); me.materials.append(g)
        me.polygons.foreach_set("use_smooth", np.full(len(me.polygons), nme != "WalkieGlowGrille"))
    o.scale = (K, K, K); only([o]); bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    v = np.array([x.co for x in me.vertices]); print(nme, "tris", sum(len(p.vertices) - 2 for p in me.polygons), "min", v.min(0).round(4), "max", v.max(0).round(4))
only([O[x] for x in keep])
bpy.ops.export_scene.gltf(filepath=GLB, use_selection=True, export_format="GLB", export_image_format="AUTO", export_apply=True, export_animations=False, export_colors=False)
print("glb", os.path.getsize(GLB) // 1024, "KB")

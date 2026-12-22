"""blender -b walkie.blend --python bake.py -- <workdir> <size>   -> pos/nrm/tan/ao .npy (hi meshes onto the low UVs)"""
import bpy, sys, os, time
import numpy as np
a = sys.argv[sys.argv.index("--") + 1:]; OUT, N = a[0], int(a[1]); t0 = time.time()
sc = bpy.context.scene; r = sc.render; r.engine = "CYCLES"; sc.cycles.use_denoising = False
if sc.world is None: sc.world = bpy.data.worlds.new("w")
sc.world.light_settings.distance = 2.2
PAIRS = [("shell", .14), ("antenna", .06), ("knob", .06), ("talk", .06), ("clip", .05)]
def matte(name):
    m = bpy.data.materials.new(name); m.use_nodes = True; return m
hm = matte("hi"); nt = hm.node_tree; nt.nodes.clear()
out = nt.nodes.new("ShaderNodeOutputMaterial"); em = nt.nodes.new("ShaderNodeEmission"); geo = nt.nodes.new("ShaderNodeNewGeometry")
nt.links.new(em.outputs[0], out.inputs[0])
dif = nt.nodes.new("ShaderNodeBsdfDiffuse")
lm = matte("lo"); tex = lm.node_tree.nodes.new("ShaderNodeTexImage"); lm.node_tree.nodes.active = tex
for n, _ in PAIRS:
    h, l = bpy.data.objects["hi_" + n], bpy.data.objects["low_" + n]
    h.data.materials.clear(); h.data.materials.append(hm); l.data.materials.clear(); l.data.materials.append(lm)
for o in bpy.data.objects:                     # the light mesh and the lamp skins must not shade the detailed one
    if o.name.startswith("glow_"): o.hide_render = True
    if o.name.startswith("low_"):
        for k in ("visible_diffuse", "visible_glossy", "visible_transmission", "visible_shadow", "visible_volume_scatter"): setattr(o, k, False)
def bake(kind, size, samples):
    im = bpy.data.images.new(kind, size, size, alpha=True, float_buffer=True); im.colorspace_settings.name = "Non-Color"
    im.generated_color = (0, 0, 0, 0); tex.image = im; sc.cycles.samples = samples
    for l in list(em.inputs[0].links): nt.links.remove(l)
    for l in list(out.inputs[0].links): nt.links.remove(l)
    if kind in ("pos", "nrm"):
        nt.links.new(geo.outputs["Position" if kind == "pos" else "Normal"], em.inputs[0]); nt.links.new(em.outputs[0], out.inputs[0]); typ = "EMIT"
    else:
        nt.links.new(dif.outputs[0], out.inputs[0]); typ = {"ao": "AO", "tan": "NORMAL"}[kind]
    for i, (n, ext) in enumerate(PAIRS):
        h, l = bpy.data.objects["hi_" + n], bpy.data.objects["low_" + n]
        for o in bpy.data.objects: o.hide_render = o.name.startswith("glow_") or (o.name.startswith("low_") and o != l)
        bpy.ops.object.select_all(action="DESELECT"); h.select_set(True); l.select_set(True); bpy.context.view_layer.objects.active = l
        kw = dict(normal_space="TANGENT") if typ == "NORMAL" else {}
        bpy.ops.object.bake(type=typ, use_selected_to_active=True, cage_extrusion=ext, max_ray_distance=ext * 2.2, margin=0, use_clear=(i == 0), **kw)
    px = np.empty(size * size * 4, np.float32); im.pixels.foreach_get(px); px = px.reshape(size, size, 4)
    np.save(os.path.join(OUT, kind + ".npy"), px.astype(np.float32)); print("[%.0fs] %s cover %.3f" % (time.time() - t0, kind, (px[..., 3] > 0).mean()), flush=True)
bake("pos", N, 1); bake("nrm", N, 1); bake("tan", N, 4); bake("ao", min(N, 1024), 32)

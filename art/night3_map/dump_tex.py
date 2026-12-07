# Save the base-colour image of the structure materials that came out flat, so they can be uploaded and applied as TextureID.
# blender -b map_props_tmp.blend --python dump_tex.py
import bpy, os, re
W = os.path.dirname(bpy.data.filepath)
OUT = os.path.join(W, "out_tex"); os.makedirs(OUT, exist_ok=True)
WANT = {"Floor", "Antislipmetal", "Blackpaintedmetal", "Endo2", "213", "none"}
TEXRIP = re.compile(r"^(lv_|abnd_|afr_|mi_|t_[a-z]|gotham_|city_|arg_|tx_)", re.I)
def safe(n): return re.sub(r"[^A-Za-z0-9]+", "", n)[:20] or "mat"
for m in bpy.data.materials:
    if safe(m.name) not in WANT or not m.use_nodes: continue
    nodes = [(n.type, n.image.name if n.type == 'TEX_IMAGE' and n.image else "") for n in m.node_tree.nodes]
    print("MAT", m.name, nodes[:14])
    b = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if not b: continue
    s = b.inputs["Base Color"]
    print("  base default", list(s.default_value[:3]), "linked", s.is_linked)
    if not s.is_linked: continue
    stack, seen = [s.links[0].from_node], set()
    while stack:
        x = stack.pop()
        if x.name in seen: continue
        seen.add(x.name)
        if x.type == 'TEX_IMAGE' and x.image and x.image.size[0] > 0 and "dirtmap" not in x.image.name.lower() and not TEXRIP.match(x.image.name):
            im = x.image.copy()
            if max(im.size) > 1024:
                f = 1024 / max(im.size); im.scale(max(1, int(im.size[0] * f)), max(1, int(im.size[1] * f)))
            p = os.path.join(OUT, safe(m.name) + ".png")
            im.filepath_raw = p; im.file_format = 'PNG'; im.save()
            print("  SAVED", m.name, x.image.name, tuple(x.image.size), "->", p)
            break
        if x.type in ('RGB',): print("  RGB", list(x.outputs[0].default_value[:3]))
        for i in x.inputs:
            if i.is_linked: stack.append(i.links[0].from_node)
print("DONE")

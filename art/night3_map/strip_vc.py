"""Remove COLOR_* vertex attributes from glb files (Roblox shows them as the mesh colour; in these
assets they are mask layers, e.g. solid red). Only the JSON chunk changes; the binary chunk is kept.
Usage: python strip_vc.py out_dir in1.glb in2.glb ..."""
import json, struct, sys, os
out = sys.argv[1]
for f in sys.argv[2:]:
    b = open(f, "rb").read()
    jl = struct.unpack("<I", b[12:16])[0]
    g = json.loads(b[20:20 + jl]); rest = b[20 + jl:]
    names = []
    for me in g["meshes"]:
        for pr in me["primitives"]:
            for k in [k for k in pr["attributes"] if k.startswith("COLOR_")]:
                del pr["attributes"][k]; names.append(me.get("name"))
    js = json.dumps(g, separators=(",", ":")).encode()
    js += b" " * ((4 - len(js) % 4) % 4)
    body = struct.pack("<II", len(js), 0x4E4F534A) + js + rest
    data = struct.pack("<III", 0x46546C67, 2, 12 + len(body)) + body
    open(os.path.join(out, os.path.basename(f)), "wb").write(data)
    print(os.path.basename(f), "stripped", len(names))

"""Build N3P_Extras.rbxmx for the Night 3 props pass: prop colliders + material colour table."""
import json, re, sys
from xml.sax.saxutils import escape
src = open("gen_rbxmx.py").read()
ns = {"sys": sys}
exec(src.split("m = json.load")[0], ns)           # imports
exec("ref=[0]\n" + src[src.index("def nref"):src.index("CATS = [")], ns)
part, folder = ns["part"], ns["folder"]
m = json.load(open("out_props/manifest.json"))
SKIP = re.compile(r"(foliage|ivy|bush|vine|plant|balloon|baloon|cup|plate|poster|drawing|pin|puddle|glass|wire|cable|star|paper|light|lamp|lampada|trash|sign|pizza)", re.I)
cols = [c for c in m["colliders"] if not SKIP.search(c["src"])]
body = "".join(part("PCol_" + c["src"], c["center"], c["size"], (1, 0, 0), transp=1.0, collide=True, query=False) for c in cols)
safe = {}
for name, info in m["materials"].items():
    k = re.sub(r"[^A-Za-z0-9]+", "", name)[:20] or "mat"
    safe[k] = {"m": name, "col": info.get("color") if info["kind"] == "flat" else None}
sv = f'<Item class="StringValue" referent="RBXSV1"><Properties><string name="Name">N3P_Materials</string><string name="Value">{escape(json.dumps(safe))}</string></Properties></Item>'
xml = '<roblox version="4">' + folder("N3P_Extras", folder("PropColliders2", body) + sv) + '</roblox>'
open("out_props/N3P_Extras.rbxmx", "w", encoding="utf-8").write(xml)
print("colliders", len(cols), "of", len(m["colliders"]), "materials", len(safe))

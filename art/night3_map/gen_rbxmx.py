"""Build N3_Extras.rbxmx: placeholder blocks, rebuilt walls/fences, prop colliders, lights,
and the chunk layout as a StringValue. Usage: python gen_rbxmx.py out/manifest.json out/N3_Extras.rbxmx"""
import json, sys, math, re
from xml.sax.saxutils import escape

m = json.load(open(sys.argv[1]))
ref = [0]
def nref():
    ref[0] += 1; return f"RBX{ref[0]:06d}"
MAT = {"Plastic": 256, "SmoothPlastic": 272, "Brick": 800, "DiamondPlate": 1088, "Metal": 1040, "Concrete": 816}
def rgb(c): r, g, b = (max(0, min(255, int(round(x * 255)))) for x in c); return (0xFF << 24) | (r << 16) | (g << 8) | b

def part(name, center, size, color, mat="SmoothPlastic", transp=0.0, collide=True, query=True, children=""):
    x, y, z = center
    sx, sy, sz = (max(0.05, v) for v in size)
    return (f'<Item class="Part" referent="{nref()}"><Properties>'
            f'<string name="Name">{escape(name)}</string>'
            f'<CoordinateFrame name="CFrame"><X>{x}</X><Y>{y}</Y><Z>{z}</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>'
            f'<Vector3 name="size"><X>{sx}</X><Y>{sy}</Y><Z>{sz}</Z></Vector3>'
            f'<bool name="Anchored">true</bool><bool name="CanCollide">{"true" if collide else "false"}</bool>'
            f'<bool name="CanQuery">{"true" if query else "false"}</bool><bool name="CanTouch">false</bool>'
            f'<float name="Transparency">{transp}</float><bool name="CastShadow">{"true" if transp < 0.9 else "false"}</bool>'
            f'<Color3uint8 name="Color3uint8">{rgb(color)}</Color3uint8><token name="Material">{MAT[mat]}</token>'
            f'</Properties>{children}</Item>')

def folder(name, inner):
    return f'<Item class="Folder" referent="{nref()}"><Properties><string name="Name">{escape(name)}</string></Properties>{inner}</Item>'

CATS = [(r"stand|freddy|bonnie|chica|foxy|endo|suit|puppet|animatronic", (0.45, 0.15, 0.55)),
        (r"trash|paper|papper", (0.40, 0.30, 0.18)),
        (r"box|gift|party", (0.75, 0.42, 0.12)),
        (r"plant|vine|ivy|bush", (0.15, 0.40, 0.15)),
        (r"arcade|system|electric|generator|office|table|monitor|vent|machine", (0.22, 0.30, 0.42)),
        (r"pipe|metal|gas", (0.42, 0.42, 0.45))]
def cat_color(col):
    for pat, c in CATS:
        if re.search(pat, col, re.I): return c
    return (0.55, 0.50, 0.40)

# placeholders grouped by their Blender collection
groups = {}
for p in m["placeholders"]:
    sx, sy, sz = p["size"]
    collide = max(p["size"]) > 3 and min(p["size"]) > 0.8
    groups.setdefault(p["col"].strip(), []).append(part(p["src"], p["center"], p["size"], cat_color(p["col"]), transp=0.15, collide=collide))
ph = "".join(folder(k, "".join(v)) for k, v in sorted(groups.items()))

walls = "".join(
    part(b["src"], b["center"], b["size"], (0.30, 0.31, 0.33) if b.get("kind") == "fence" else (0.27, 0.21, 0.18),
         mat="DiamondPlate" if b.get("kind") == "fence" else "Brick", transp=0.55 if b.get("kind") == "fence" else 0.0)
    for b in m["boxes"])
cols = "".join(part("Collider_" + c["src"], c["center"], c["size"], (1, 0, 0), transp=1.0, collide=True, query=False) for c in m["colliders"])

def light(l):
    pw = max(1.0, float(l["power"]))
    br = max(0.4, min(2.5, pw / 300.0))
    rg = max(14.0, min(45.0, math.sqrt(pw) * 1.4))
    c = l["color"]
    pl = (f'<Item class="PointLight" referent="{nref()}"><Properties><string name="Name">Light</string>'
          f'<Color3 name="Color"><R>{c[0]}</R><G>{c[1]}</G><B>{c[2]}</B></Color3>'
          f'<float name="Brightness">{br:.2f}</float><float name="Range">{rg:.1f}</float><bool name="Shadows">true</bool></Properties></Item>')
    return part("Lamp_" + l["name"], l["pos"], (0.4, 0.4, 0.4), (1, 1, 1), transp=1.0, collide=False, query=False, children=pl)
lights = "".join(light(l) for l in m["lights"] if l["type"] != "SUN")

layout = [{"n": c["name"], "c": c["center"], "z": c["size"], "s": 1 if c["struct"] else 0, "m": c["material"],
           "col": m["materials"].get(c["material"], {}).get("color")} for c in m["chunks"]]
sv = (f'<Item class="StringValue" referent="{nref()}"><Properties><string name="Name">ChunkLayout</string>'
      f'<string name="Value">{escape(json.dumps(layout, separators=(",", ":")))}</string></Properties></Item>')

body = (f'<Item class="Model" referent="{nref()}"><Properties><string name="Name">N3_Extras</string></Properties>'
        + folder("Placeholders", ph) + folder("RebuiltWalls", walls) + folder("PropColliders", cols)
        + folder("Lights", lights) + sv + '</Item>')
xml = '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">' + body + '</roblox>'
open(sys.argv[2], "w", encoding="utf-8").write(xml)
print("wrote", sys.argv[2], len(xml), "bytes;", len(m["placeholders"]), "placeholders,", len(m["boxes"]), "walls/fences,",
      len(m["colliders"]), "colliders,", len(m["lights"]), "lights,", len(layout), "chunks in layout")

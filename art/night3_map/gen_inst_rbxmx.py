"""N3I_Instances.rbxmx: one Part per prop copy (Name = template, CFrame = final placement incl. map offset,
Size = per-axis scale) plus StringValue N3I_Looks: template -> {tex, color, mat (Roblox Enum.Material name)}.
Usage: python gen_inst_rbxmx.py [out_dir]"""
import json, sys
from xml.sax.saxutils import escape
OUT = sys.argv[1] if len(sys.argv) > 1 else "out_inst2"
d = json.load(open(f"{OUT}/inst.json"))
OFF = (9.4, 0.0, 116.7)

# (substring of material name, Roblox material, colour) for materials that have no usable texture
LOOKS = [
    ("gift_wrapping_red", "Fabric", (160, 28, 34)), ("gift_wrapping_white", "Fabric", (225, 222, 214)),
    ("emissive", "Neon", (235, 225, 190)), ("emission", "Neon", (255, 160, 70)), ("lampada", "Neon", (240, 230, 200)),
    ("foliage", "Grass", (58, 78, 42)), ("bush", "Grass", (62, 82, 46)), ("vine", "Grass", (52, 70, 40)), ("plant", "Grass", (60, 84, 44)),
    ("cardboard", "Cardboard", (150, 112, 72)), ("carton", "Cardboard", (145, 108, 70)),
    ("brick", "Brick", (112, 64, 50)), ("thrash", "Plastic", (28, 28, 30)), ("trash", "Plastic", (60, 62, 58)),
    ("toilet", "Marble", (210, 210, 205)), ("markerboard", "SmoothPlastic", (225, 225, 220)),
    ("glitch", "Neon", (20, 50, 30)), ("monitor", "SmoothPlastic", (30, 32, 36)),
    ("fanvent", "DiamondPlate", (90, 92, 96)), ("tallfireandgas", "Metal", (150, 36, 30)), ("generator", "Metal", (74, 82, 74)),
    ("electronics", "Metal", (58, 62, 68)), ("tvbracket", "Metal", (30, 30, 32)), ("breaker", "Metal", (74, 82, 74)),
    ("endo", "Metal", (70, 70, 74)), ("metal", "Metal", (88, 88, 92)), ("chip", "SmoothPlastic", (60, 82, 20)),
    ("black", "SmoothPlastic", (22, 22, 24)), ("white", "SmoothPlastic", (215, 212, 205)), ("blue", "SmoothPlastic", (40, 70, 150)),
    ("red", "SmoothPlastic", (150, 30, 30)), ("wire", "Plastic", (20, 20, 20)), ("dangle", "Plastic", (20, 20, 20)),
]
METALISH = ("metal", "endo", "vent", "pipe", "tech", "generator", "bracket", "fan")

def look(mname):
    info = d["materials"].get(mname, {"kind": "flat", "color": [0.45, 0.45, 0.45]})
    low = mname.lower()
    if info["kind"] == "tex":
        mat = "Metal" if any(k in low for k in METALISH) else "SmoothPlastic"
        if "emissi" in low or "lampada" in low: mat = "Neon"
        return {"tex": True, "mat": mat}
    for k, m, c in LOOKS:
        if k in low: return {"tex": False, "mat": m, "color": c}
    c = info["color"]
    return {"tex": False, "mat": "SmoothPlastic", "color": [max(0, min(255, int(round(x * 255)))) for x in c]}

looks = {tp["name"]: look(tp["mat"]) for tp in d["templates"]}
items = []
for i, it in enumerate(d["instances"]):
    tp = d["templates"][it["t"]]
    r = it["r"]; x, y, z = it["p"][0] + OFF[0], it["p"][1] + OFF[1], it["p"][2] + OFF[2]
    sx, sy, sz = (max(0.001, v) for v in it["s"])
    items.append(f'<Item class="Part" referent="I{i}"><Properties><string name="Name">{tp["name"]}</string>'
        f'<CoordinateFrame name="CFrame"><X>{x}</X><Y>{y}</Y><Z>{z}</Z><R00>{r[0]}</R00><R01>{r[1]}</R01><R02>{r[2]}</R02><R10>{r[3]}</R10><R11>{r[4]}</R11><R12>{r[5]}</R12><R20>{r[6]}</R20><R21>{r[7]}</R21><R22>{r[8]}</R22></CoordinateFrame>'
        f'<Vector3 name="size"><X>{sx}</X><Y>{sy}</Y><Z>{sz}</Z></Vector3><bool name="Anchored">true</bool><bool name="CanCollide">false</bool>'
        f'</Properties></Item>')
sv = f'<Item class="StringValue" referent="SV1"><Properties><string name="Name">N3I_Looks</string><string name="Value">{escape(json.dumps(looks))}</string></Properties></Item>'
xml = '<roblox version="4"><Item class="Folder" referent="F0"><Properties><string name="Name">N3I_Instances</string></Properties>' + "".join(items) + sv + '</Item></roblox>'
open(f"{OUT}/N3I_Instances.rbxmx", "w", encoding="utf-8").write(xml)
print("instances", len(items), "templates", len(d["templates"]), "textured", sum(1 for v in looks.values() if v["tex"]))

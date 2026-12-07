"""N3I_Instances.rbxmx: one Part per prop instance (Name = template, CFrame = final placement incl. map offset,
Size = per-axis scale, Color = colour, Reflectance 1 = keep the template's texture, Material)."""
import json, re
from xml.sax.saxutils import escape
d = json.load(open("out_inst/inst.json"))
OFF = (9.4, 0.0, 116.7)
NAMED = [("black", (22, 22, 24)), ("white", (215, 212, 205)), ("blue", (40, 70, 150)), ("red", (150, 30, 30)), ("endo", (60, 60, 64)),
         ("dangle", (20, 20, 20)), ("wire", (20, 20, 20)), ("cardboard", (150, 112, 72)), ("carton", (150, 112, 72)), ("crate", (115, 85, 55)),
         ("brick", (110, 62, 48)), ("monitor", (30, 32, 36)), ("glitch", (30, 60, 40)), ("shelves", (90, 76, 62)), ("drinkcup", (190, 50, 45)),
         ("metal", (85, 85, 90)), ("bracket", (28, 28, 28)), ("generator", (70, 78, 70)), ("electronics", (55, 60, 66)), ("poster", (150, 130, 100)),
         ("suit", (120, 95, 60)), ("puppet", (230, 230, 230)), ("paperplate", (225, 220, 205)), ("laptop", (70, 110, 170)), ("vent", (80, 82, 86)),
         ("tech", (80, 85, 92)), ("toilet", (210, 210, 205)), ("fan", (70, 72, 76)), ("emergency", (170, 40, 30))]
METALISH = ("metal", "endo", "vent", "pipe", "tech", "generator", "bracket", "fan")
def look(mname):
    info = d["materials"].get(mname, {"kind": "flat", "color": [0.45, 0.45, 0.45]})
    low = mname.lower()
    mat = 1040 if any(k in low for k in METALISH) else 272
    if "emissi" in low or "lampada" in low: mat = 288   # Neon
    if info["kind"] == "tex": return (200, 200, 200), True, mat
    c = info["color"]
    grey = abs(c[0] - c[1]) < 0.01 and abs(c[1] - c[2]) < 0.01 and (abs(c[0] - 0.45) < 0.01 or abs(c[0] - 0.5) < 0.01)
    rgb = tuple(max(0, min(255, int(round(x * 255)))) for x in c)
    if grey:
        for k, col in NAMED:
            if k in low: rgb = col; break
    return rgb, False, mat
items = []
for i, it in enumerate(d["instances"]):
    tp = d["templates"][it["t"]]
    rgb, tex, mat = look(tp["mat"])
    r = it["r"]; x, y, z = it["p"][0] + OFF[0], it["p"][1] + OFF[1], it["p"][2] + OFF[2]
    sx, sy, sz = (max(0.001, v) for v in it["s"])
    col = (0xFF << 24) | (rgb[0] << 16) | (rgb[1] << 8) | rgb[2]
    items.append(f'<Item class="Part" referent="I{i}"><Properties><string name="Name">{tp["name"]}</string>'
        f'<CoordinateFrame name="CFrame"><X>{x}</X><Y>{y}</Y><Z>{z}</Z><R00>{r[0]}</R00><R01>{r[1]}</R01><R02>{r[2]}</R02><R10>{r[3]}</R10><R11>{r[4]}</R11><R12>{r[5]}</R12><R20>{r[6]}</R20><R21>{r[7]}</R21><R22>{r[8]}</R22></CoordinateFrame>'
        f'<Vector3 name="size"><X>{sx}</X><Y>{sy}</Y><Z>{sz}</Z></Vector3><bool name="Anchored">true</bool><bool name="CanCollide">false</bool>'
        f'<Color3uint8 name="Color3uint8">{col}</Color3uint8><float name="Reflectance">{1 if tex else 0}</float><token name="Material">{mat}</token></Properties></Item>')
files = sorted({t["file"] for t in d["templates"]})
xml = '<roblox version="4"><Item class="Folder" referent="F0"><Properties><string name="Name">N3I_Instances</string></Properties>' + "".join(items) + '</Item></roblox>'
open("out_inst/N3I_Instances.rbxmx", "w", encoding="utf-8").write(xml)
print("instances", len(items), "templates", len(d["templates"]), "files", len(files), "textured templates", sum(1 for t in d["templates"] if d["materials"].get(t["mat"], {}).get("kind") == "tex"))

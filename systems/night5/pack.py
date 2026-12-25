# Writes the sources in place/src and the generated data modules into Night5_greybox.rbxlx (keeps everything else in the file). Close the place in Studio first.
import json, os, re, sys, shutil, html, glob
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); PL = os.path.join(ROOT, "place", "Night5_greybox.rbxlx"); SRC = os.path.join(ROOT, "place", "src")
IDS = {"Ballora": ("ballora", 130626037392897, 121662513690710), "Foxy": ("foxy", 123131984357504, 78839150515409), "Baby": ("baby", 73752397423089, 120833605648075), "Freddy": ("freddy", 90118240052926, 120634131244330)}; KIT = 73318433165453
def lua(v):
    if isinstance(v, dict): return "{" + ",".join(f'["{k}"]={lua(x)}' for k, x in v.items()) + "}"
    if isinstance(v, (list, tuple)): return "{" + ",".join(lua(x) for x in v) + "}"
    if isinstance(v, bool): return str(v).lower()
    if isinstance(v, (int, float)): return f"{v:.4f}".rstrip("0").rstrip(".") if isinstance(v, float) else str(v)
    return json.dumps(v)
rigs = {}
for n, (f, a, t) in IDS.items():
    d = json.load(open(f"{ROOT}/out/{f}/{f}_parts.json")); rigs[n] = {"asset": a, "texture": t, "height": d["height"], "joints": d["joints"], "parts": {k: {"center": p["center"], "size": p["size"]} for k, p in d["parts"].items()}}
k = json.load(open(f"{ROOT}/out/kit/kit.json")); snd = {"id": 77902465281779, "regions": json.load(open(f"{ROOT}/audio/regions.json"))["regions"]}
files = {"ServerStorage.N5Data.ModuleScript": "return " + lua({"rigs": rigs, "kit": {"asset": KIT, "parts": k["parts"], "origin": k["origin"]}}), "ReplicatedStorage.N5Clips.ModuleScript": "return " + lua({"fps": k["fps"], "clips": k["clips"], "joints": k["scoopJoints"], "snd": snd})}
for p in glob.glob(SRC + "/*.luau"): files[os.path.basename(p)[:-5]] = open(p, encoding="utf8").read()
x = open(PL, encoding="utf8").read(); shutil.copy(PL, PL + ".bak")
def item(cls, name, src): return f'<Item class="{cls}" referent="N5{name}"><Properties><string name="Name">{name}</string><ProtectedString name="Source"><![CDATA[{src.replace("]]>", "]] >")}]]></ProtectedString></Properties></Item>'
for key, src in files.items():
    svc, name, cls = key.split("."); pat = re.compile(r'(<Item class="%s" referent="[^"]*">\s*<Properties>(?:(?!</Properties>).)*?<string name="Name">%s</string>(?:(?!</Properties>).)*?</Properties>)' % (cls, name), re.S)
    m = pat.search(x)
    if m:
        blk = re.sub(r'<ProtectedString name="Source">.*?</ProtectedString>', lambda _: f'<ProtectedString name="Source"><![CDATA[{src.replace("]]>", "]] >")}]]></ProtectedString>', m.group(1), flags=re.S); x = x[:m.start()] + blk + x[m.end():]; continue
    it = item(cls, name, src); m = re.search(r'<Item class="%s" referent="[^"]*">\s*<Properties>.*?</Properties>' % svc, x, re.S)
    if m: x = x[:m.end()] + it + x[m.end():]
    elif svc == "StarterPlayerScripts": x = x.replace("</roblox>", f'<Item class="StarterPlayer" referent="N5SP"><Properties><string name="Name">StarterPlayer</string></Properties><Item class="StarterPlayerScripts" referent="N5SPS"><Properties><string name="Name">StarterPlayerScripts</string></Properties>{it}</Item></Item></roblox>')
    else: x = x.replace("</roblox>", f'<Item class="{svc}" referent="N5{svc}"><Properties><string name="Name">{svc}</string></Properties>{it}</Item></roblox>')
open(PL, "w", encoding="utf8").write(x); print("packed", {k_: len(v) for k_, v in files.items()}, os.path.getsize(PL))

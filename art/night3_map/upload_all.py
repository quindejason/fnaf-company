"""Upload every Night 3 chunk GLB as a Model, then allow FNAF Company (universe) to use it.
Resumable: ids already in out/assets.json are skipped. Usage: python upload_all.py [--grant-only]"""
import os, sys, json, subprocess, re, urllib.request, time
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out")
UNIVERSE = "10775635031"
UPLOADER = os.path.join(os.path.expanduser("~"), ".claude", "skills", "roblox-3d-model", "scripts", "upload_asset.py")
ids_path = os.path.join(OUT, "assets.json")
ids = json.load(open(ids_path)) if os.path.exists(ids_path) else {}

def grant(asset_ids):
    body = {"subjectType": "Universe", "subjectId": UNIVERSE, "action": "Use",
            "requests": [{"assetId": int(a), "grantToDependencies": True} for a in asset_ids]}
    req = urllib.request.Request("https://apis.roblox.com/asset-permissions-api/v1/assets/permissions",
        data=json.dumps(body).encode(), method="PATCH",
        headers={"x-api-key": os.environ["ROBLOX_API_KEY"], "Content-Type": "application/json"})
    try:
        r = urllib.request.urlopen(req); return r.status, r.read().decode()[:400]
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()[:400]

if "--grant-only" not in sys.argv:
    for f in sorted(x for x in os.listdir(OUT) if x.endswith(".glb")):
        if f in ids: continue
        p = subprocess.run([sys.executable, UPLOADER, "--file", os.path.join(OUT, f), "--name", f[:-4],
                            "--asset-type", "Model", "--group-id", "607989950", "--user-id", "", "--description", "FNAF Company Night 3 map chunk"],
                           capture_output=True, text=True, timeout=600)
        m = re.search(r"assetId=(\d+)", p.stdout)
        if not m:
            print("FAILED", f, (p.stdout + p.stderr)[-300:]); continue
        ids[f] = m.group(1); json.dump(ids, open(ids_path, "w"), indent=1)
        print("uploaded", f, ids[f]); time.sleep(1)

print("assets", len(ids))

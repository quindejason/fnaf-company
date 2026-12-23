# exec(open(run.py).read()) in Blender: loads everything, builds the mock-up, writes AnimData.lua
import os
D = os.path.join(os.environ.get("FNAF_REPO", os.path.join(os.path.expanduser("~"), "Documents", "RobloxPC", "fnaf-company")), "systems", "company_intro", "blender")
G_ = globals()
for f in ("actor.py", "performance.py", "mock.py"): exec(compile(open(os.path.join(D, f)).read(), f, "exec"), G_)
rows = []
for l in open(os.path.join(D, "boss_rest.txt")):
    n, j, s, c = l.strip().split("|"); rows.append((n, j, [float(x) for x in s.split(",")], [float(x) for x in c.split(",")]))
build(rows)
print(lua(), len(open(OUT).read()))
add_fingers()

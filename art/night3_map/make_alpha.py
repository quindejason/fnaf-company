"""Makes the two see-through textures for Night 3 (quindejason's Claude, 7 Dec 2026, tested in Studio).
- N3_Cobweb_alpha.png: the cobweb image from quindejason's map (Web_diff2, taken out of the exported glb) with its alpha boosted, because the strands were too faint in Roblox.
- N3_Leaves_alpha.png: an original leaf texture drawn here with random leaf shapes, used for every leaf/ivy card. The map's own leaf images came from other games' files, so they are not uploaded.
Usage: python make_alpha.py <folder holding Web_diff2.png>"""
import sys, os, random, math
from PIL import Image, ImageDraw
D = sys.argv[1]
w = Image.open(os.path.join(D, "Web_diff2.png")).convert("RGBA")
r, g, b, a = w.split()
a = a.point(lambda v: min(255, int((v / 255) ** 0.6 * 255 * 1.6)))
Image.merge("RGBA", (r, g, b, a)).save(os.path.join(D, "N3_Cobweb_alpha.png"))
random.seed(7); N = 512; S = 2
img = Image.new("RGBA", (N * S, N * S), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
def leaf(cx, cy, L, ang, col):
    pts = [(t / 23 * L, math.sin(math.pi * t / 23) * L * 0.32) for t in range(24)]
    pts += [(x, -y) for x, y in reversed(pts)]
    ca, sa = math.cos(ang), math.sin(ang)
    for ox in (-N * S, 0, N * S):          # wrap so the texture tiles
        for oy in (-N * S, 0, N * S):
            d.polygon([(cx + ox + x * ca - y * sa, cy + oy + x * sa + y * ca) for x, y in pts], fill=col)
            d.line([(cx + ox, cy + oy), (cx + ox + L * 0.9 * ca, cy + oy + L * 0.9 * sa)], fill=tuple(max(0, c - 35) for c in col[:3]) + (255,), width=2)
for _ in range(520):
    gs = random.randint(70, 140)
    leaf(random.uniform(0, N * S), random.uniform(0, N * S), random.uniform(45, 95), random.uniform(0, 2 * math.pi),
         (int(gs * random.uniform(0.35, 0.6)), gs, int(gs * random.uniform(0.2, 0.4)), 255))
img.resize((N, N), Image.LANCZOS).save(os.path.join(D, "N3_Leaves_alpha.png"))

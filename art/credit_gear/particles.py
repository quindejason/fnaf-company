"""blender -b --python particles.py -- <outdir>   particle pictures: static (4x4 flipbook), confetti (4x4 flipbook), dot"""
import bpy, sys, os, numpy as np
out = sys.argv[sys.argv.index("--") + 1]; rng = np.random.default_rng(4)
def save(name, a):
    h, w, _ = a.shape; im = bpy.data.images.new(name, w, h, alpha=True); im.pixels = a[::-1].astype(np.float32).ravel(); im.filepath_raw = os.path.join(out, name + ".png"); im.file_format = "PNG"; im.save()
def sheet(fn, cell=64):
    a = np.ones((cell * 4, cell * 4, 4), np.float32); a[..., 3] = 0
    for k in range(16): a[(k // 4) * cell:(k // 4 + 1) * cell, (k % 4) * cell:(k % 4 + 1) * cell] = fn(k, cell)
    return a
def static(k, c):
    f = np.ones((c, c, 4), np.float32); f[..., 3] = 0
    n = 7; g = rng.random((n, n)); keep = rng.random((n, n)) > 0.45; s = 8; o = (c - n * s) // 2
    for y in range(n):
        for x in range(n):
            if keep[y, x] and abs(x - 3) + abs(y - 3) < 5: f[o + y * s:o + (y + 1) * s, o + x * s:o + (x + 1) * s] = [.35 + .65 * g[y, x]] * 3 + [1]
    return f
def confetti(k, c):
    yy, xx = np.mgrid[0:c, 0:c] - c / 2 + .5; t = k / 16 * np.pi; w = 22 * abs(np.cos(t)) + 2.5; r = k / 16 * np.pi
    u, v = xx * np.cos(r) + yy * np.sin(r), -xx * np.sin(r) + yy * np.cos(r)
    m = np.clip(w / 2 + .5 - abs(u), 0, 1) * np.clip(11.5 - abs(v), 0, 1); sh = .72 + .28 * abs(np.cos(t))
    return np.dstack([np.full((c, c), sh)] * 3 + [m]).astype(np.float32)
save("p_static", sheet(static)); save("p_confetti", sheet(confetti))
yy, xx = np.mgrid[0:64, 0:64] - 31.5; d = np.hypot(xx, yy) / 32
save("p_dot", np.dstack([np.ones((64, 64))] * 3 + [np.clip(np.clip(1 - d, 0, 1) ** 2.2 + (d < .22), 0, 1)]))

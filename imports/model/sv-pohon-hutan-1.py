# sv-pohon-hutan-1 — Pohon Hutan Lebar, LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Batang gelap (#3E2723), daun hijau tua (#1B5E20), ±20 studs (~24 fine bricks), mossy grass base.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

BARK, BARKD = hx("3e2723"), hx("261613")
LEAF = [hx("103b14"), hx("1b5e20"), hx("2e7d32")]
MOSS, MOSSD = hx("2e7d32"), hx("1b4d1e")

def leaf_col(cy, ry):
    def c(x, y, z):
        t = (y - cy) / ry
        idx = np.clip(np.floor((t + 1.0) * 1.3 + 0.25 * np.sin(x * 1.3 + z * 0.9)), 0, 2).astype(int)
        return np.array(LEAF)[idx]
    return c

g = Grid(12, 12, 12, R=3)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (10.5 - Y * 1.3) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], MOSS, MOSSD))

def trunk_fn(X, Y, Z):
    t = np.clip((Y - 2) / 14.0, 0, 1)
    cx = 0.8 * t * t
    r = 2.8 - 1.1 * t + 1.8 * np.exp(-(Y - 2) / 2.0)
    return (Y >= 2) & (Y < 16) & ((X - cx) ** 2 + Z ** 2 < r * r)
g.fshape(trunk_fn, lambda X, Y, Z: np.where(((Y.astype(int) % 3) == 0)[:, None], BARKD, BARK))

for bx, by, bz in ((-5, 16, 1), (5, 17, -1), (0, 18, 4)):
    a = np.array((0.5, 11.0, 0.0)); b = np.array((bx, by, bz), float); ab = b - a
    def bfn(X, Y, Z, a=a, ab=ab):
        t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
        return (X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2 < 1.3 ** 2
    g.fshape(bfn, BARK)

for (cx, cy, cz, rx, ry, rz, s) in (
    (0.0, 20.0, 0.0, 9.5, 5.5, 9.0, 1),
    (-6.5, 17.0, 2.0, 5.8, 4.0, 5.8, 2),
    (6.8, 17.5, -2.0, 5.8, 4.0, 5.8, 3),
    (1.0, 18.0, 6.2, 5.5, 3.8, 5.2, 4),
    (-1.0, 17.5, -6.0, 5.5, 3.8, 5.2, 5),
    (0.5, 24.5, -0.5, 6.0, 3.8, 5.8, 6),
):
    g.blob(cx, cy, cz, rx, ry, rz, leaf_col(cy, ry), lumpy=0.20, seed=s)

g.export("sv-pohon-hutan-1", HERE)

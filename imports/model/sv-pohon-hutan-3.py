# sv-pohon-hutan-3 — Pohon Hutan Bengkok Merah, LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Batang cokelat bengkok (#5D4037), daun merah gelap (#B71C1C), ±15 studs (~18 fine bricks).
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

BARK, BARKD = hx("5d4037"), hx("3e2723")
LEAF = [hx("7f1010"), hx("b71c1c"), hx("d93829")]
MOSS, MOSSD = hx("2e7d32"), hx("1b4d1e")

def leaf_col(cy, ry):
    def c(x, y, z):
        t = (y - cy) / ry
        idx = np.clip(np.floor((t + 1.0) * 1.3 + 0.25 * np.sin(x * 1.3 + z * 0.9)), 0, 2).astype(int)
        return np.array(LEAF)[idx]
    return c

g = Grid(10, 10, 10, R=3)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (7.5 - Y * 1.2) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], MOSS, MOSSD))

def seg(a, b, ra, rb):
    a = np.array(a, float); b = np.array(b, float); ab = b - a
    def fn(X, Y, Z):
        t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
        r = ra + (rb - ra) * t
        return (X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2 < r * r
    g.fshape(fn, lambda X, Y, Z: np.where(((Y.astype(int) % 3) == 0)[:, None], BARKD, BARK))

# Bent gnarled trunk + crooked side branch
seg((0, 1.5, 0), (-2.2, 6.5, 0.5), 2.4, 1.8)
seg((-2.2, 6.5, 0.5), (2.0, 11.5, -0.5), 1.8, 1.4)
seg((2.0, 11.5, -0.5), (3.5, 15.0, 0.5), 1.4, 1.0)
seg((-1.8, 6.5, 0.4), (-5.2, 11.0, -0.8), 1.3, 0.9)

for (cx, cy, cz, rx, ry, rz, s) in (
    (3.8, 16.5, 0.5, 5.2, 3.6, 4.8, 1),
    (1.2, 18.0, -0.5, 4.0, 2.8, 3.8, 2),
    (-5.2, 12.2, -0.8, 4.2, 3.0, 4.0, 3),
):
    g.blob(cx, cy, cz, rx, ry, rz, leaf_col(cy, ry), lumpy=0.20, seed=s)

g.export("sv-pohon-hutan-3", HERE)

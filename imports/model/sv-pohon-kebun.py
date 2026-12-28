# sv-pohon-kebun — Pohon Kebun (Oak style from props_brick.py), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Palet game: bark (#B07A4A / dark), leaf (#4CAF50 -> #7CC35A -> #2E7D32), ~15-17 studs tinggi, grass base.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

BARK, BARKD = hx("b07a4a"), hx("7a502d")
LEAF = [hx("2e7d32"), hx("4caf50"), hx("7cc35a")]
GRASSD = hx("4f8a2e")

def leaf_col(cy, ry):
    def c(x, y, z):
        t = (y - cy) / ry
        idx = np.clip(np.floor((t + 1.0) * 1.3 + 0.25 * np.sin(x * 1.3 + z * 0.9)), 0, 2).astype(int)
        return np.array(LEAF)[idx]
    return c

g = Grid(10, 10, 10, R=3)
# Grass base disc (y: 0..2)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (8.5 - Y * 1.3) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], LEAF[2], GRASSD))
rng = np.random.default_rng(1)
for _ in range(6):
    a = rng.uniform(0, 6.28); d = rng.uniform(4.5, 7.5)
    gx, gz = int(np.cos(a) * d), int(np.sin(a) * d)
    g.fbox(gx, gx + 1, 2, 3, gz, gz + 1, LEAF[1])

# Tapered trunk with root flare + bark rows (y: 2..13 -> ~11 fine = ~9 studs trunk)
def trunk_fn(X, Y, Z):
    t = np.clip((Y - 2) / 11.0, 0, 1)
    cx = 0.8 * t * t
    r = 2.4 - 1.1 * t + 1.4 * np.exp(-(Y - 2) / 1.8)
    return (Y >= 2) & (Y < 13) & ((X - cx) ** 2 + Z ** 2 < r * r)
g.fshape(trunk_fn, lambda X, Y, Z: np.where(((Y.astype(int) % 3) == 0)[:, None], BARKD, BARK))

# 3 short branches
for bx, by, bz in ((-4, 13, 1), (4, 14, -1), (0, 15, 3)):
    a = np.array((0.5, 9.5, 0.0)); b = np.array((bx, by, bz), float); ab = b - a
    def bfn(X, Y, Z, a=a, ab=ab):
        t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
        return (X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2 < 1.2 ** 2
    g.fshape(bfn, BARK)

# 5 overlapping lumpy leaf clumps shaded dark underside -> bright top (~20 fine = ~16.7 studs total height)
for (cx, cy, cz, rx, ry, rz, s) in (
    (0.0, 16.0, 0.0, 7.2, 4.5, 6.8, 1),
    (-5.0, 13.5, 1.5, 4.4, 3.2, 4.4, 2),
    (5.2, 14.0, -1.5, 4.4, 3.2, 4.4, 3),
    (1.0, 14.5, 4.8, 4.2, 3.0, 4.0, 4),
    (0.5, 19.5, -0.5, 4.5, 3.0, 4.5, 5),
):
    g.blob(cx, cy, cz, rx, ry, rz, leaf_col(cy, ry), lumpy=0.20, seed=s)

g.export("sv-pohon-kebun", HERE)

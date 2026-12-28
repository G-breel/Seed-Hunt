# sv-semak — Semak Dekorasi, LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# 2-3 lumpy leaf clumps (#4CAF50 shaded), grass base, ±4-5 studs.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

LEAF = [hx("2e7d32"), hx("4caf50"), hx("7cc35a")]
GRASSD, GOLD, ORANGE = hx("4f8a2e"), "ffd23f", "ff9a3c"

def leaf_col(cy, ry):
    def c(x, y, z):
        t = (y - cy) / ry
        idx = np.clip(np.floor((t + 1.0) * 1.3 + 0.25 * np.sin(x * 1.3 + z * 0.9)), 0, 2).astype(int)
        return np.array(LEAF)[idx]
    return c

g = Grid(6, 4, 6, R=3)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (6.2 - Y * 1.2) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], LEAF[2], GRASSD))

for (cx, cy, cz, rx, ry, rz, s) in ((0, 4.2, 0, 4.6, 3.0, 4.2, 1), (-2.8, 3.5, 2.0, 3.0, 2.4, 2.8, 2), (2.8, 3.5, -1.8, 2.8, 2.4, 2.8, 3)):
    g.blob(cx, cy, cz, rx, ry, rz, leaf_col(cy, ry), lumpy=0.22, seed=s)

# Small flower dots on bush
for fx, fy, fz, fc in ((-2, 6, -2, GOLD), (2, 6, 1, ORANGE), (0, 7, -1, GOLD)):
    g.fbox(fx, fx + 1, fy, fy + 1, fz, fz + 1, fc)

g.export("sv-semak", HERE)

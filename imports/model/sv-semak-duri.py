# sv-semak-duri — Semak Berduri (Thorny Forest Bush), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Hijau tua (#1B5E20) + duri cokelat (#5D4037), ±4 studs, mossy grass base.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

LEAF = [hx("123d15"), hx("1b5e20"), hx("2e7d32")]
THORN, MOSSD = "5d4037", hx("123d15")

def leaf_col(cy, ry):
    def c(x, y, z):
        t = (y - cy) / ry
        idx = np.clip(np.floor((t + 1.0) * 1.3 + 0.25 * np.sin(x * 1.3 + z * 0.9)), 0, 2).astype(int)
        return np.array(LEAF)[idx]
    return c

g = Grid(6, 4, 6, R=3)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (6.2 - Y * 1.2) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], LEAF[1], MOSSD))

for (cx, cy, cz, rx, ry, rz, s) in ((0, 4.0, 0, 4.4, 3.0, 4.0, 1), (-2.5, 3.4, 1.8, 2.8, 2.2, 2.6, 2)):
    g.blob(cx, cy, cz, rx, ry, rz, leaf_col(cy, ry), lumpy=0.22, seed=s)

# Sharp brown voxel thorns poking out around bush
for tx, ty, tz, dx, dy, dz in (
    (4, 4, 0, 2, 1, 0), (-5, 4, 1, -2, 1, 0), (0, 4, -4, 0, 1, -2),
    (0, 4, 4, 0, 1, 2), (1, 7, 0, 0, 2, 0), (-2, 6, -2, -1, 1, -1),
):
    g.fbox(min(tx, tx + dx), max(tx, tx + dx) + 1, min(ty, ty + dy), max(ty, ty + dy) + 1, min(tz, tz + dz), max(tz, tz + dz) + 1, THORN)

g.export("sv-semak-duri", HERE)

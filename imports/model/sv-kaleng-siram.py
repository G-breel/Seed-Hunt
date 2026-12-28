# sv-kaleng-siram — Kaleng Siram (Watering Can), LihFolk Stud-Voxel pipeline (bld.Grid, R=4 -> 0.625 stud/brick).
# Hijau (#4CAF50), bentuk gemuk + corong panjang + kepala siram emas (#FFD23F), ±5 studs.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

GREEN, GREEND, GREENL = "4caf50", "2e7d32", "7cc35a"
GOLD = "ffd23f"

g = Grid(4, 3, 4, R=4)
# Chubby watering can drum body (y: 0..6, r ~3 fine bricks)
g.fshape(lambda X, Y, Z: (Y < 6) & (X * X + Z * Z < 3.2 ** 2),
         lambda X, Y, Z: np.where((Y < 1)[:, None], hx(GREEND), hx(GREEN)))
# Top rim + open water fill recess
g.fbox(-2, 2, 5, 6, -2, 2, GREEND)
g.fbox(-3, 3, 6, 7, -3, 3, GREENL)
g.fcut(-2, 2, 5, 7, -2, 2)

# Long angled spout pointing -Z (front) with golden rose head
for i in range(6):
    g.fbox(-1, 1, 1 + i, 3 + i, -3 - i, -2 - i, GREEN if i < 5 else GOLD)
g.fbox(-2, 2, 6, 8, -9, -7, GOLD)

# Chunky curved handle at back (+Z) and over top
g.fbox(-1, 1, 2, 7, 3, 5, GREEND)
g.fbox(-1, 1, 7, 8, 0, 4, GREEN)
g.fbox(-1, 1, 6, 8, 0, 1, GREEND)

g.export("sv-kaleng-siram", HERE)

# sv-podium — Podium 3 Tingkat, LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# ~10 studs wide (12 fine), ~5 studs tall (6 fine above base), Gold (#FFD700) / Silver (#C0C0C0) / Bronze (#CD7F32), grass base.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

GOLD, GOLDD = "ffd700", "c4961a"
SILVER, SILVERD = "c0c0c0", "8c8c8c"
BRONZE, BRONZED = "cd7f32", "8f541e"
CREAM = "fff4dc"
GRASS, GRASSD = hx("7cc35a"), hx("4f8a2e")

g = Grid(8, 6, 4, R=3)
# Grass base disc (y: 0..2)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X / 10.0 ** 2 + Z * Z / 5.5 ** 2 < (1.0 - Y * 0.12) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], GRASS, GRASSD))
# Cream plinth step
g.fbox(-7, 7, 2, 3, -3, 3, CREAM)

# #2 Silver left (y: 3..6)
g.fbox(-6, -2, 3, 6, -2, 2, SILVER)
g.fbox(-6, -2, 6, 7, -3, 3, SILVERD)
# #1 Gold center (y: 3..8)
g.fbox(-2, 2, 3, 8, -2, 2, GOLD)
g.fbox(-2, 2, 8, 9, -3, 3, GOLDD)
g.fbox(-1, 1, 5, 7, -3, -2, CREAM)
# #3 Bronze right (y: 3..5)
g.fbox(2, 6, 3, 5, -2, 2, BRONZE)
g.fbox(2, 6, 5, 6, -3, 3, BRONZED)

g.export("sv-podium", HERE)

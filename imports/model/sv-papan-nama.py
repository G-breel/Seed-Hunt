# sv-papan-nama — Papan Nama Lahan (Farm Sign), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# ~7 studs tall, sign ~7x3 studs, wooden post & frame (#B07A4A), cream face (#FFF4DC), mossy grass base.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

WOOD, WOODD, WOODL = "b07a4a", "7a502d", "cfa06e"
CREAM, LEAF, GOLD = "fff4dc", "4caf50", "ffd23f"
GRASS, GRASSD = hx("7cc35a"), hx("4f8a2e")

g = Grid(6, 6, 4, R=3)
# Mossy grass base (y: 0..2)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (5.5 - Y * 1.2) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], GRASS, GRASSD))
g.fbox(-3, -2, 2, 3, -2, -1, LEAF)
g.fbox(2, 3, 2, 3, 1, 2, LEAF)

# Post (#B07A4A) + crossbar + wooden frame + cream sign (~8x4 fine = ~6.7x3.3 studs, total height 9 fine = 7.5 studs)
g.fbox(-1, 1, 2, 10, 0, 1, WOODD)
g.fbox(-5, 5, 5, 10, -1, 0, WOOD)
g.fbox(-6, 6, 5, 6, -2, 0, WOODD)
g.fbox(-6, 6, 9, 10, -2, 0, WOODD)
g.fbox(-6, -5, 5, 10, -2, 0, WOODD)
g.fbox(5, 6, 5, 10, -2, 0, WOODD)
g.fbox(-5, 5, 6, 9, -2, -1, CREAM)
# Cute small sprout emblem on top of sign frame
g.fbox(-1, 1, 10, 11, -1, 0, GOLD)

g.export("sv-papan-nama", HERE)

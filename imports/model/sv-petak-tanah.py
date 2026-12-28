# sv-petak-tanah — Petak Tanah 4x4 (10x10 fine bricks), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Tanah (#6B4423), tepi rumput (#7CC35A), grid garis gelap (#52341A), duduk di grass base tipis.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

SOIL, SOILL = "6b4423", "7d522c"
SOILD = "52341a"
GRASS, GRASSD, MOSS = hx("7cc35a"), hx("4f8a2e"), hx("5da83c")

g = Grid(6, 4, 6, R=3)
# Thin mossy grass base disc (y: 0..2)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (8.5 - Y * 1.2) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], GRASS, GRASSD))
# Grass border rim 12x12 fine bricks (y: 2..3)
g.fbox(-6, 6, 2, 3, -6, 6, "7cc35a")
# 10x10 fine-brick soil bed (x: -5..5, z: -5..5, y: 2..4)
g.fbox(-5, 5, 2, 4, -5, 5, SOIL)
# Subtle soil tone variation + dark grid lines (#52341A) dividing 10x10 into 2x2 sub-cells
for x in range(-5, 5):
    for z in range(-5, 5):
        if (x + z) % 2 == 0:
            g.fbox(x, x + 1, 3, 4, z, z + 1, SOILL)
for pos in (-3, 0, 2):
    g.fbox(pos, pos + 1, 3, 4, -5, 5, SOILD)
    g.fbox(-5, 5, 3, 4, pos, pos + 1, SOILD)

g.export("sv-petak-tanah", HERE)

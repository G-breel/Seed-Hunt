# sv-petak-spesial — Petak Kompetisi (Special Plot), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Seperti petak biasa (10x10 tanah #6B4423 + garis gelap #52341A), lebih tinggi 1 brick, ring emas (#FFD700) + glow subtle.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

SOIL, SOILL, SOILD = "6b4423", "7d522c", "52341a"
GOLD, GOLDD = "ffd700", "c4961a"
GRASS, GRASSD = hx("7cc35a"), hx("4f8a2e")
GLOW = {2: hx("ffe666")}

g = Grid(6, 4, 6, R=3)
# Grass base (y: 0..2)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (9.0 - Y * 1.2) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], GRASS, GRASSD))
# Elevated gold outer plinth & frame (y: 2..5)
g.fbox(-6, 6, 2, 4, -6, 6, GOLDD)
for side in ((-6, 6, -6, -5), (-6, 6, 5, 6), (-6, -5, -6, 6), (5, 6, -6, 6)):
    g.fbox(side[0], side[1], 4, 5, side[2], side[3], GOLD)
# Corner gold mounts with recessed subtle glow trim (not bare cubes)
for sx in (-6, 4):
    for sz in (-6, 4):
        g.fbox(sx, sx + 2, 4, 6, sz, sz + 2, GOLDD)
        g.fbox(sx, sx + 2, 5, 6, sz, sz + 2, "000000", k=2)
        g.fbox(sx, sx + 2, 6, 7, sz, sz + 2, GOLD)

# Soil bed (10x10, raised to y: 3..5)
g.fbox(-5, 5, 3, 5, -5, 5, SOIL)
for x in range(-5, 5):
    for z in range(-5, 5):
        if (x + z) % 2 == 0:
            g.fbox(x, x + 1, 4, 5, z, z + 1, SOILL)
for pos in (-3, 0, 2):
    g.fbox(pos, pos + 1, 4, 5, -5, 5, SOILD)
    g.fbox(-5, 5, 4, 5, pos, pos + 1, SOILD)

g.export("sv-petak-spesial", HERE, glow=GLOW)

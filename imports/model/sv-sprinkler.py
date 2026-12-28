# sv-sprinkler — Sprinkler Alat Siram, LihFolk Stud-Voxel pipeline (bld.Grid, R=5 -> 0.5 stud/brick).
# Tiang abu (#808080) + kepala penyiram oranye/hijau (#FF9A3C / #4CAF50), ~4.5 studs tinggi.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

GREY, GREYD = "808080", "565656"
ORANGE, GREEN, GRASS = "ff9a3c", "4caf50", hx("7cc35a")

g = Grid(4, 3, 4, R=5)
# Small mossy base + green sprinkler foot
g.fshape(lambda X, Y, Z: (Y < 1) & (X * X + Z * Z < 5.0 ** 2), GRASS)
g.fshape(lambda X, Y, Z: (Y >= 1) & (Y < 2) & (X * X + Z * Z < 3.2 ** 2), GREEN)
# Grey post (y: 2..7 = 2.5 studs)
g.fbox(-1, 1, 2, 7, -1, 1, GREY)
# Orange collar & rounded dome head (y: 7..9)
g.fbox(-2, 2, 6, 7, -2, 2, ORANGE)
g.fbox(-2, 2, 7, 9, -2, 2, GREYD)
# 2 crossed spray arms + 4 orange nozzle tips
g.fbox(-5, 5, 7, 8, -1, 1, GREY)
g.fbox(-1, 1, 7, 8, -5, 5, GREY)
for nx, nz in ((-5, 0), (4, 0), (0, -5), (0, 4)):
    g.fbox(nx, nx + 1, 8, 9, nz, nz + 1, ORANGE)

g.export("sv-sprinkler", HERE)

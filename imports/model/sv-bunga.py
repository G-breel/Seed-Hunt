# sv-bunga — Bunga Dekorasi, LihFolk Stud-Voxel pipeline (bld.Grid, R=5 -> 0.5 stud/brick).
# Batang hijau (#4CAF50) + kelopak kuning (#FFD23F), ±2.5 studs, grass base.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

LEAF, LEAFD = "4caf50", "2e7d32"
PETAL, CENTER = "ffd23f", "ff9a3c"
GRASS, GRASSD = hx("7cc35a"), hx("4f8a2e")

g = Grid(2, 4, 2, R=5)
# Small mossy base disc (y: 0..1 fine = 0.5 stud)
g.fshape(lambda X, Y, Z: (Y < 1) & (X * X + Z * Z < 3.6 ** 2), GRASS)
# Green stem + 2 leaves (y: 1..5 = 2.0 studs)
g.fbox(-1, 0, 1, 5, -1, 0, LEAFD)
g.fbox(-2, -1, 2, 3, -1, 0, LEAF)
g.fbox(0, 1, 3, 4, -1, 0, LEAF)
# Yellow petal bloom (y: 5..6) + orange center
g.fbox(-2, 1, 5, 6, -2, 1, PETAL)
g.fbox(-3, -2, 5, 6, -1, 0, PETAL)
g.fbox(1, 2, 5, 6, -1, 0, PETAL)
g.fbox(-1, 0, 5, 6, -3, -2, PETAL)
g.fbox(-1, 0, 5, 6, 1, 2, PETAL)
g.fbox(-1, 0, 5, 7, -1, 0, CENTER)

g.export("sv-bunga", HERE)

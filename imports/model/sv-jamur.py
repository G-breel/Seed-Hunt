# sv-jamur — Jamur Bercahaya (Glowing Mushroom), LihFolk Stud-Voxel pipeline (bld.Grid, R=6 -> 0.417 stud/brick).
# Hijau neon (#76FF03) glow, topi lebar, ±2.5 studs tinggi, stem krem (#FFF4DC), mossy base.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

STEM, MOSS = "fff4dc", hx("2e7d32")
CAPD = "1b5e20"
GLOW = {2: hx("76ff03")}

g = Grid(2, 2, 2, R=6)
g.fshape(lambda X, Y, Z: (Y < 1) & (X * X + Z * Z < 3.6 ** 2), MOSS)
# Stem
g.fbox(-1, 2, 1, 5, -1, 2, STEM)
# Wide cap (dark rim underneath + glowing neon green cap top)
g.fshape(lambda X, Y, Z: (Y >= 4) & (Y < 5) & (X * X + Z * Z < 3.8 ** 2), CAPD)
g.fshape(lambda X, Y, Z: (Y >= 5) & (Y < 7) & (X * X + Z * Z < (3.8 - (Y - 5) * 1.1) ** 2), "000000", k=2)

g.export("sv-jamur", HERE, glow=GLOW)

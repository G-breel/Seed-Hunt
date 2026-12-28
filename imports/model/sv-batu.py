# sv-batu — Batu Dekorasi, LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Lumpy boulder abu (#808080) + lumut hijau (#7CC35A) di atas, ±5 studs, duduk di grass base.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

STONE, STONED, STONEL = hx("808080"), hx("585858"), hx("a4a4a4")
MOSS, GRASSD, LEAF = hx("7cc35a"), hx("4f8a2e"), "4caf50"

g = Grid(6, 4, 6, R=3)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (7.0 - Y * 1.2) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], MOSS, GRASSD))
g.fbox(-5, -4, 2, 3, -3, -2, LEAF)
g.fbox(4, 5, 2, 3, 2, 3, LEAF)

def rock_col(cy, ry):
    def c(X, Y, Z):
        t = (Y - cy) / ry
        return np.where((t > 0.45)[:, None], MOSS,
               np.where(((X + Z).astype(int) % 4 == 0)[:, None], STONED,
               np.where((t > 0.05)[:, None], STONEL, STONE)))
    return c

g.blob(0, 4, 0, 4.5, 3.6, 4.0, rock_col(4, 3.6), lumpy=0.28, seed=9)
g.blob(-3.2, 2.8, 2.2, 2.4, 2.0, 2.4, rock_col(2.8, 2.0), lumpy=0.24, seed=12)
g.blob(3.0, 2.5, -2.0, 2.0, 1.8, 2.0, STONE, lumpy=0.22, seed=15)

g.export("sv-batu", HERE)

# sv-batu-lumut — Batu Lumut (Mossy Forest Boulder), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Abu (#616161) + lumut hijau tua (#2E7D32) di atas, ±5 studs, grass base.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

STONE, STONED, STONEL = hx("616161"), hx("404040"), hx("828282")
MOSS, MOSSD = hx("2e7d32"), hx("1b5e20")

g = Grid(6, 4, 6, R=3)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (7.0 - Y * 1.2) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], MOSS, MOSSD))

def rock_col(cy, ry):
    def c(X, Y, Z):
        t = (Y - cy) / ry
        return np.where((t > 0.35)[:, None], MOSS,
               np.where(((X + Z).astype(int) % 4 == 0)[:, None], STONED,
               np.where((t > 0.0)[:, None], STONEL, STONE)))
    return c

g.blob(0, 4.0, 0, 4.5, 3.6, 4.2, rock_col(4.0, 3.6), lumpy=0.28, seed=108)
g.blob(-3.2, 2.8, 2.2, 2.3, 2.0, 2.3, rock_col(2.8, 2.0), lumpy=0.24, seed=111)

g.export("sv-batu-lumut", HERE)

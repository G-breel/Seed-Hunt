# sv-pupuk — Karung Pupuk (Fertilizer Bag), LihFolk Stud-Voxel pipeline (bld.Grid, R=6 -> 0.417 stud/brick).
# Blob cokelat (#B07A4A) + label hijau (#4CAF50) + ikatan krem (#FFF4DC), ~2.9 studs tinggi.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

BAG, BAGD = hx("b07a4a"), hx("7a502d")
LABEL, CREAM = "4caf50", "fff4dc"

g = Grid(2, 2, 2, R=6)
# Plump sack body (blob)
g.blob(0, 2.8, 0, 3.3, 2.8, 2.7, lambda X, Y, Z: np.where((Y < 1.5)[:, None], BAGD, BAG), lumpy=0.14, seed=4)
# Tied neck & flared top ruffle
g.fbox(-1, 2, 5, 6, -1, 2, CREAM)
g.fbox(-2, 3, 6, 8, -2, 3, "b07a4a")
# Green label on front (-Z)
g.fbox(-2, 3, 2, 5, -3, -2, LABEL)
g.fbox(0, 1, 3, 4, -4, -3, CREAM)

g.export("sv-pupuk", HERE)

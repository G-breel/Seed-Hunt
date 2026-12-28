# sv-potion — Botol Potion (Potion Flask), LihFolk Stud-Voxel pipeline (bld.Grid, R=5 -> 0.5 stud/brick).
# Biru muda (#A8E6FF), tutup kayu (#B07A4A), ±4 studs tinggi, glow subtle pada cairan.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

GLASS, GLASSL = hx("a8e6ff"), hx("d6f4ff")
CORK, CORKD = "b07a4a", "7a502d"
GLOW = {2: hx("8fe3ff")}  # subtle light-blue potion glow

g = Grid(2, 3, 2, R=5)
# Bulbous glass flask body (y: 0..5.5)
g.blob(0, 2.6, 0, 3.4, 2.8, 3.4, lambda X, Y, Z: np.where((Y > 3.5)[:, None], GLASSL, GLASS), lumpy=0.08, seed=2)
# Subtle glowing liquid band visible on lower/mid front facets (recessed 1 brick inside flask rim)
g.fbox(-2, 2, 1, 4, -3, -2, "000000", k=2)
# Glass neck + rim
g.fbox(-1, 2, 5, 7, -1, 2, "a8e6ff")
g.fbox(-2, 3, 6, 7, -2, 3, "d6f4ff")
# Wooden cork stopper (y: 7..9 = 4.5 studs total)
g.fbox(-1, 2, 7, 9, -1, 2, CORK)
g.fbox(-1, 2, 8, 9, -1, 2, CORKD)

g.export("sv-potion", HERE, glow=GLOW)

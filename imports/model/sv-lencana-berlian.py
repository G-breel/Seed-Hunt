# sv-lencana-berlian — Lencana Berlian (Diamond Crystal + glow), LihFolk Stud-Voxel pipeline (bld.Grid, R=6).
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

DIA, DIAD, DIAL = "7fdbff", "3fa9f5", "c8f2ff"
GLOW = {2: hx("9ee8ff")}

g = Grid(2, 2, 2, R=6)
# Classic diamond gem silhouette (pointed bottom, wide shoulder, flat crown)
rows = [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 5), (6, 4), (7, 3)]
for y, hw in rows:
    d = 2 if y in (3, 4, 5) else 1
    c = DIAL if y >= 6 else (DIAD if y <= 1 else DIA)
    g.fbox(-hw, hw, y, y + 1, -d, d, c)
# Glowing diamond facet core framed inside
g.fbox(-2, 2, 3, 6, -3, -2, "000000", k=2)
g.fbox(-1, 1, 2, 7, -3, -2, "000000", k=2)

g.export("sv-lencana-berlian", HERE, glow=GLOW)

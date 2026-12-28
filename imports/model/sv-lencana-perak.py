# sv-lencana-perak — Lencana Perak (Silver Shield + Star), LihFolk Stud-Voxel pipeline (bld.Grid, R=6).
# Bentuk perisai + bintang, #C0C0C0, ±2.9 studs.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid

SILVER, SILVERD, STAR = "c0c0c0", "8c8c8c", "ffd700"

g = Grid(2, 2, 2, R=6)
rows = [(0, 1), (1, 2), (2, 3), (3, 4), (4, 4), (5, 4), (6, 4), (7, 3)]
for y, hw in rows:
    g.fbox(-hw, hw, y, y + 1, -1, 1, SILVERD if y in (0, 7) else SILVER)
for y in (1, 2, 3, 4, 5, 6):
    hw = dict(rows)[y]
    g.fbox(-hw, -hw + 1, y, y + 1, -2, -1, SILVERD)
    g.fbox(hw - 1, hw, y, y + 1, -2, -1, SILVERD)
# 4-point star emblem on front
g.fbox(-1, 1, 2, 6, -2, -1, STAR)
g.fbox(-2, 2, 3, 5, -2, -1, STAR)

g.export("sv-lencana-perak", HERE)

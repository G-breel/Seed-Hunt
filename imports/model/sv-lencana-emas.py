# sv-lencana-emas — Lencana Emas (Gold Shield + 2 Stars + subtle glow), LihFolk Stud-Voxel pipeline (bld.Grid, R=6).
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

GOLD, GOLDD = "ffd700", "b9821a"
GLOW = {2: hx("fff0a0")}

g = Grid(2, 2, 2, R=6)
rows = [(0, 1), (1, 2), (2, 3), (3, 4), (4, 4), (5, 4), (6, 4), (7, 3)]
for y, hw in rows:
    g.fbox(-hw, hw, y, y + 1, -1, 1, GOLDD if y in (0, 7) else GOLD)
for y in (1, 2, 3, 4, 5, 6):
    hw = dict(rows)[y]
    g.fbox(-hw, -hw + 1, y, y + 1, -2, -1, GOLDD)
    g.fbox(hw - 1, hw, y, y + 1, -2, -1, GOLDD)
# 2 glowing stars (left & right)
for sx in (-2, 1):
    g.fbox(sx, sx + 1, 3, 6, -2, -1, "000000", k=2)
    g.fbox(sx - 1, sx + 2, 4, 5, -2, -1, "000000", k=2)

g.export("sv-lencana-emas", HERE, glow=GLOW)

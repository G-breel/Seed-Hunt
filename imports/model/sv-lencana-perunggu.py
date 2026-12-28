# sv-lencana-perunggu — Lencana Perunggu (Bronze Shield), LihFolk Stud-Voxel pipeline (bld.Grid, R=6 -> 0.417 stud/brick).
# Bentuk perisai, #CD7F32, ±2.9 studs.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid

BRONZE, BRONZED, GOLD = "cd7f32", "8f541e", "ffd23f"

g = Grid(2, 2, 2, R=6)
# Shield silhouette (x: -4..4, y: 0..8, z: -1..1)
rows = [
    (0, 1), (1, 2), (2, 3), (3, 4), (4, 4), (5, 4), (6, 4), (7, 3),
]
for y, hw in rows:
    g.fbox(-hw, hw, y, y + 1, -1, 1, BRONZED if y in (0, 7) else BRONZE)
# Darker outer trim + center raised boss
for y in (1, 2, 3, 4, 5, 6):
    hw = dict(rows)[y]
    g.fbox(-hw, -hw + 1, y, y + 1, -2, -1, BRONZED)
    g.fbox(hw - 1, hw, y, y + 1, -2, -1, BRONZED)
g.fbox(-1, 1, 3, 5, -2, -1, GOLD)

g.export("sv-lencana-perunggu", HERE)

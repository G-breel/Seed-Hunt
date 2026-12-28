# sv-pedang — Pedang Kayu & Blade Abu, LihFolk Stud-Voxel pipeline (bld.Grid, R=6 -> 0.417 stud/brick).
# Kayu (#B07A4A) + blade & guard abu (#9E9E9E), ±7.5 studs (18 fine bricks tall), beveled angular blade + dark stroke.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid

WOOD, WOODD = "b07a4a", "7a502d"
BLADE, BLADEL, GUARD, DARK = "9e9e9e", "c8c8c8", "707070", "242427"

g = Grid(4, 4, 2, R=6)
g.uvd = 32.0
# Pommel + wooden grip (y: 0..6)
g.fbox(-1, 2, 0, 2, -1, 2, GUARD)
g.fbox(0, 1, 2, 6, 0, 1, WOOD)
g.fbox(0, 1, 3, 4, -1, 2, WOODD)
# Swept crossguard (y: 6..8)
g.fbox(-4, 5, 6, 8, -1, 2, GUARD)
g.fbox(-5, -3, 5, 7, -1, 2, DARK)
g.fbox(4, 6, 5, 7, -1, 2, DARK)
# Angular beveled blade (y: 8..19 -> ~7.9 studs)
for y in range(8, 17):
    g.fbox(-2, 3, y, y + 1, 0, 1, BLADE)
    g.fbox(0, 1, y, y + 1, -1, 2, BLADEL)  # raised center ridge
g.fbox(-1, 2, 17, 18, 0, 1, BLADEL)
g.fbox(0, 1, 18, 19, 0, 1, BLADEL)

g.export("sv-pedang", HERE)

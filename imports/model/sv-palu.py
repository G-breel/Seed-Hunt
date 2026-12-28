# sv-palu — Palu Batu (Stone Hammer), LihFolk Stud-Voxel pipeline (bld.Grid, R=6 -> 0.417 stud/brick).
# Kepala batu (#808080) + gagang kayu (#B07A4A), ±6 studs (15 fine bricks tall).
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid

WOOD, WOODD = "b07a4a", "7a502d"
STONE, STONED, STONEL = "808080", "525252", "a8a8a8"

g = Grid(4, 3, 2, R=6)
g.uvd = 32.0
# Pommel + wooden handle (y: 0..10)
g.fbox(-1, 2, 0, 2, -1, 2, STONED)
g.fbox(0, 1, 2, 11, 0, 1, WOOD)
g.fbox(0, 1, 4, 5, -1, 2, WOODD)
# Stepped stone mallet head (y: 10..15 -> 6.25 studs total height)
g.fbox(-4, 5, 10, 15, -2, 3, STONE)
g.fbox(-5, -4, 11, 14, -2, 3, STONEL)
g.fbox(5, 6, 11, 14, -2, 3, STONEL)
# Dark stone binding bands & top cap
g.fbox(-2, 3, 10, 15, -3, 4, STONED)
g.fbox(-1, 2, 15, 16, -1, 2, STONEL)

g.export("sv-palu", HERE)

# sv-tongkat — Tongkat Kristal Biru (Crystal Staff), LihFolk Stud-Voxel pipeline (bld.Grid, R=6 -> 0.417 stud/brick).
# Kayu gelap (#5D4037) + kristal biru glow (#42A5F5) di ujung dalam dudukan bercabang, ±9 studs (22 fine bricks).
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

DARKW, DARKWD, WOOD = "5d4037", "3e2723", "b07a4a"
GLOW = {2: hx("42a5f5")}

g = Grid(3, 5, 3, R=6)
g.uvd = 32.0
# Gnarled dark wood staff shaft (y: 0..17)
g.fbox(-1, 1, 0, 11, -1, 1, DARKW)
g.fbox(0, 2, 10, 16, -1, 1, DARKWD)
g.fbox(-1, 1, 15, 17, -1, 1, WOOD)
# Cradle prongs holding the crystal (y: 17..20)
g.fbox(-3, 3, 17, 18, -2, 2, DARKWD)
for px, pz in ((-3, 0), (2, 0), (0, -3), (0, 2)):
    g.fbox(px, px + 1, 18, 20, pz, pz + 1, DARKW)
# Stepped faceted glowing blue crystal inside cradle (y: 18..23 = ~9.5 studs)
g.fbox(-1, 2, 18, 22, -1, 2, "000000", k=2)
g.fbox(0, 1, 22, 23, 0, 1, "000000", k=2)

g.export("sv-tongkat", HERE, glow=GLOW)

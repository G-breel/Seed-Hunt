# sv-pagar — Pagar Lahan (Farm Fence), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Modular fence segment ~29 studs wide (12 units = 36 fine bricks) with corner return + central 5-stud door gap,
# wooden posts (#B07A4A) every ~4 studs (5 fine), 2 horizontal rails, grass tufts at post bases.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid

WOOD, WOODD, WOODL = "b07a4a", "7a502d", "cfa06e"
GRASS, GRASSD = "7cc35a", "4caf50"

g = Grid(14, 4, 4, R=3)
# Thin grass strip along fence line (y: 0..1)
g.fbox(-18, -3, 0, 1, -2, 2, GRASS)
g.fbox(3, 18, 0, 1, -2, 2, GRASS)
g.fbox(-18, -15, 0, 1, 2, 5, GRASS)
g.fbox(15, 18, 0, 1, 2, 5, GRASS)

# Posts every 5 fine bricks (~4.1 studs), leaving central gap (-3..3) for gate
posts = [-17, -12, -8, -4, 3, 7, 11, 16]
for px in posts:
    h = 9 if px in (-4, 3) else 8
    g.fbox(px, px + 2, 1, h, -1, 1, WOODD)
    g.fbox(px, px + 2, h, h + 1, -1, 1, WOODL)
    g.fbox(px - 1, px + 3, 1, 2, -2, 2, GRASSD)

# Corner return posts at +Z ends
for px in (-17, 15):
    g.fbox(px, px + 2, 1, 8, 3, 5, WOODD)
    g.fbox(px, px + 2, 8, 9, 3, 5, WOODL)
    for ry in (3, 6):
        g.fbox(px, px + 2, ry, ry + 1, 1, 4, WOOD)

# 2 horizontal rails on left and right spans
for ry in (3, 6):
    g.fbox(-17, -3, ry, ry + 1, -2, -1, WOOD)
    g.fbox(3, 18, ry, ry + 1, -2, -1, WOOD)

g.export("sv-pagar", HERE)

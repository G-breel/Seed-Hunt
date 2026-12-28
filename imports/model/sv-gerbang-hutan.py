# sv-gerbang-hutan — Gerbang Hutan (Locked Gate), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# ~20 studs wide, ~15+ studs tall. Dark wood (#5D4037) + stone bases (#808080), closed gate + crossbars,
# chains + padlock, forest vines (#1B5E20), subtle eerie green eyes peeking through dark slit.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

DARKW, DARKWD = "5d4037", "3e2723"
WOOD = "b07a4a"
STONE, STONED, STONEL = "808080", "525252", "a8a8a8"
IRON, GOLD = "3a3d45", "ffd23f"
VINE, VINEL = "1b5e20", "2e7d32"
GLOW = {2: hx("76ff03")}  # subtle eerie green eyes inside slit

F = 3
g = Grid(14, 10, 6, R=F)

# Stone pillar bases & heavy dark-wood towers (total width 8 units = 20 studs, height 6 units = 15 studs)
g.box(-4, 4, 0, 1, -2, 2, STONED, pat="stone")
for sx in (-1, 1):
    x0, x1 = (2, 4) if sx > 0 else (-4, -2)
    g.box(x0, x1, 1, 2, -2, 2, STONE, pat="stone")
    g.box(x0, x1, 2, 6, -1, 1, DARKW, pat="log")
    # Stepped dark-wood tower cap
    g.fbox(x0 * F - 1, x1 * F + 1, 18, 19, -4, 4, STONEL)
    g.fbox(x0 * F, x1 * F, 19, 21, -3, 3, DARKWD)

# Arched top lintel beam across pillars (y=15..19 fine)
g.fbox(-10, 10, 15, 18, -3, 3, DARKW)
g.fbox(-12, 12, 18, 19, -4, 4, DARKWD)
g.fbox(-6, 6, 19, 20, -3, 3, DARKW)

# Closed dark-wood gate planks (x: -6..6, y: 3..15) + iron crossbars + diagonal X braces
for x in range(-6, 6):
    c = DARKW if x % 2 == 0 else DARKWD
    g.fbox(x, x + 1, 3, 15, -1, 1, c)
for y in (4, 14):
    g.fbox(-6, 6, y, y + 1, -2, 2, DARKWD)
# Diagonal cross braces
for i in range(6):
    g.fbox(-6 + i, -5 + i, 5 + i * 2 // 1, 7 + i * 2 // 1, -2, -1, WOOD)
    g.fbox(5 - i, 6 - i, 5 + i * 2 // 1, 7 + i * 2 // 1, -2, -1, WOOD)

# Subtle glowing monster eyes peeking from a recessed dark slit between planks (NO bare cube)
g.fcut(-3, 3, 10, 12, -1, 1)
g.fbox(-3, 3, 10, 12, 0, 2, "0a0c0a")
g.fbox(-2, -1, 10, 11, 0, 1, "000000", k=2)
g.fbox(1, 2, 10, 11, 0, 1, "000000", k=2)

# Metallic chains across gate + heavy gold/iron padlock at center
for cx in range(-6, 6, 2):
    yy = 8 + (1 if (cx // 2) % 2 == 0 else 0)
    g.fbox(cx, cx + 2, yy, yy + 1, -3, -2, IRON if (cx // 2) % 2 == 0 else STONEL)
# Padlock body + shackle
g.fbox(-2, 2, 5, 8, -4, -2, GOLD)
g.fbox(-1, 1, 8, 10, -3, -2, STONEL)
g.fbox(0, 1, 6, 7, -5, -4, IRON)

# Crawling forest vines (#1B5E20) along left & right pillars + hanging top fronds
for sx in (-1, 1):
    px = sx * 9
    g.blob(px, 6, -2, 2.5, 4.0, 2.5, VINE, lumpy=0.25, seed=3 + sx)
    g.blob(px - sx, 13, -2, 2.5, 3.5, 2.5, VINEL, lumpy=0.25, seed=7 + sx)
    g.fbox(px - 1, px + 1, 12, 16, -4, -3, VINE)

g.export("sv-gerbang-hutan", HERE, glow=GLOW)

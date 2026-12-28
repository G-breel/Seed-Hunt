# sv-kios — Kios Toko Bibit (Seed Shop), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# ~20x15 studs footprint, ~15 studs tall. Plank walls & corner posts (#B07A4A), dark-green shingle roof (#2E7D32),
# front counter, 3-tier back display rack, warm glowing windows + flower boxes, cream signboard (#FFF4DC).
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

WOOD, WOODD, WOODL = "b07a4a", "7a502d", "cfa06e"
ROOF, ROOFD, RIDGE = "2e7d32", "1b5e20", "124016"
CREAM, GOLD, GOLDD = "fff4dc", "ffd23f", "c4961a"
STONE, STONED = "808080", "565656"
LEAF, ORANGE, FLOWER = "4caf50", "ff9a3c", "ffd23f"
GLOW = {2: hx("ffcf6a")}

F = 3
g = Grid(16, 14, 14, R=F)
W, D = 4, 3  # 8 x 6 units = 20 x 15 studs

# Stone plinth + plank walls (open front counter + back wall)
g.box(-W - 1, W + 1, 0, 1, -D - 1, D + 1, STONE, pat="stone")
g.box(-W, W, 1, 4, -D, D, WOOD, pat="plank")
g.cut(-W + 1, W - 1, 1, 4, -D + 1, D - 1)
# Open front service window above counter (units y=2..4, z=-D)
g.cut(-W + 1, W - 1, 2, 4, -D, -D + 1)
# Corner log posts
for x0 in (-W - 1, W - 1):
    for z0 in (-D - 1, D - 1):
        g.box(x0, x0 + 2, 1, 4, z0, z0 + 2, WOODD, pat="log")
g.box(-W - 1, W + 1, 4, 5, -D - 1, D + 1, WOODD, pat="log")

y0 = 5 * F
half_w = (W + 2) * F
zd = (D + 2) * F
# 45-degree green shingle roof (shell 3 bricks thick)
for i in range(half_w):
    h = half_w - i
    c = ROOFD if i < 2 else (hx(ROOF) * (0.82 if i % 3 == 0 else 1.0))
    t = min(h, 3)
    g.fbox(-h, -h + t, y0 + i, y0 + i + 1, -zd, zd, c)
    g.fbox(h - t, h, y0 + i, y0 + i + 1, -zd, zd, c)
    g.fbox(-h, -h + t, y0 + i, y0 + i + 1, -zd, -zd + 1, ROOFD)
    g.fbox(h - t, h, y0 + i, y0 + i + 1, -zd, -zd + 1, ROOFD)
    g.fbox(-h, -h + t, y0 + i, y0 + i + 1, zd - 1, zd, ROOFD)
    g.fbox(h - t, h, y0 + i, y0 + i + 1, zd - 1, zd, ROOFD)
g.fbox(-2, 2, y0 + half_w - 1, y0 + half_w + 1, -zd - 1, zd + 1, RIDGE)
for z in range(-zd, zd, 5):
    g.fbox(-1, 1, y0 + half_w + 1, y0 + half_w + 2, z, z + 2, RIDGE)

zf = -D * F
# Gable plank infill + attic window
for zz in (zf, D * F - 1):
    for i in range(half_w - 2):
        h = half_w - 2 - i
        g.fbox(-h, h, y0 + i, y0 + i + 1, zz, zz + 1, hx(WOOD) * (0.82 if (y0 + i) % 3 == 0 else 1.0))
g.window(-2, 2, y0 + 4, y0 + 9, zf, WOODD)

# Front counter sill & flower boxes
g.fbox(-W * F + 2, W * F - 2, 6, 7, zf - 2, zf + 1, WOODL)
for fx in (-10, 4):
    g.fbox(fx, fx + 6, 3, 5, zf - 3, zf, WOODD)
    for px in range(fx + 1, fx + 6, 2):
        g.fbox(px, px + 1, 5, 6, zf - 2, zf - 1, LEAF)
        g.fbox(px, px + 1, 6, 7, zf - 2, zf - 1, FLOWER if px % 3 else ORANGE)

# Side warm windows
for sx in (-1, 1):
    wx = sx * (W * F - 1)
    g.fcut(wx, wx + 1, 6, 10, -2, 3)
    g.fbox(wx + (-1 if sx < 0 else 1), wx + (0 if sx < 0 else 2), 6, 10, -2, 3, "000000", k=2)
    g.fbox(wx, wx + 1, 5, 6, -3, 4, WOODD)

# 3-tier display rack in back inside shop with colorful seed pots
for sy in (5, 8, 11):
    g.fbox(-7, 7, sy, sy + 1, 4, 7, WOODL)
    for sx in (-5, -1, 3):
        c = ORANGE if (sx + sy) % 2 else LEAF
        g.fbox(sx, sx + 2, sy + 1, sy + 3, 5, 7, c)

# Cream signboard at top front with seed/leaf icon
g.fbox(-6, 6, 13, 18, zf - 2, zf - 1, WOODD)
g.fbox(-5, 5, 14, 17, zf - 3, zf - 2, CREAM)
g.fbox(-1, 1, 14, 17, zf - 4, zf - 3, GOLD)
g.fbox(-2, 0, 16, 17, zf - 4, zf - 3, LEAF)

# 2 front caged lanterns hanging under gable
for lx in (-10, 9):
    g.fbox(lx, lx + 1, 13, 15, zf - 2, zf - 1, STONED)
    g.fbox(lx - 1, lx + 2, 12, 13, zf - 3, zf, STONED)
    g.fbox(lx - 1, lx + 2, 9, 10, zf - 3, zf, STONED)
    g.fbox(lx, lx + 1, 10, 12, zf - 2, zf - 1, "000000", k=2)

g.export("sv-kios", HERE, glow=GLOW)

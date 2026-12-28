# sv-lapak — Lapak Jual (Selling Stall), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# ~15x12 studs footprint, ~12 studs tall. Wooden counter & posts (#B07A4A), red shingle roof (#C0392B) with overhang,
# cream signboard (#FFF4DC) + gold coin ring (#FFD23F), barrel + crate props, 2 warm lantern posts.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

WOOD, WOODD, WOODL = "b07a4a", "7a502d", "cfa06e"
ROOF, ROOFD, RIDGE = "c0392b", "8c251b", "631810"
CREAM, CREAMD = "fff4dc", "dfd0b4"
GOLD, GOLDD = "ffd23f", "c4961a"
STONE, STONED = "808080", "565656"
ORANGE, GREEN = "ff9a3c", "4caf50"
GLOW = {2: hx("ffcf6a")}

F = 3
g = Grid(14, 12, 12, R=F)

# Stone plinth & wooden deck (x: -4..4 = 20 studs incl props, stall core x: -3..3 = 15 studs, z: -2..2 = 10-12 studs)
g.box(-3, 3, 0, 1, -2, 2, STONE, pat="stone")
g.fbox(-9, 9, 3, 4, -6, 6, WOODD)

# Corner wooden posts (4 corners) + back half-wall + front selling counter
for x0 in (-9, 7):
    for z0 in (-6, 4):
        g.fbox(x0, x0 + 2, 3, 12, z0, z0 + 2, WOODD)
# Back plank wall
for y in range(3, 10):
    g.fbox(-7, 7, y, y + 1, 4, 6, WOOD if y % 3 else WOODD)
# Front counter with overhang top & cream signboard
for y in range(3, 7):
    g.fbox(-7, 7, y, y + 1, -6, -4, WOOD if y % 2 else WOODD)
g.fbox(-8, 8, 7, 8, -7, -3, WOODL)
# Cream signboard on front of counter + gold coin ring emblem
g.fbox(-5, 5, 3, 7, -7, -6, WOODD)
g.fbox(-4, 4, 4, 6, -7, -6, CREAM)
g.fbox(-2, 2, 4, 6, -8, -7, GOLD)
g.fbox(-1, 1, 5, 6, -8, -7, GOLDD)

# Produce crates on counter (carrots/oranges + greens)
g.fbox(-6, -2, 8, 10, -6, -3, WOODD)
g.fbox(-5, -3, 9, 11, -5, -4, ORANGE)
g.fbox(-4, -3, 11, 12, -5, -4, GREEN)
g.fbox(2, 6, 8, 10, -6, -3, WOODD)
g.fbox(3, 5, 9, 11, -5, -4, GOLD)

# Stepped red shingle gable roof (y: 12..19) with overhang + ridge
y0 = 12
half_d = 9
for i in range(half_d):
    dz = half_d - i
    c = ROOFD if i < 2 else (hx(ROOF) * (0.82 if i % 3 == 0 else 1.0))
    t = min(dz, 3)
    g.fbox(-11, 11, y0 + i, y0 + i + 1, -dz, -dz + t, c)
    g.fbox(-11, 11, y0 + i, y0 + i + 1, dz - t, dz, c)
    g.fbox(-11, -10, y0 + i, y0 + i + 1, -dz, -dz + t, ROOFD)
    g.fbox(10, 11, y0 + i, y0 + i + 1, -dz, -dz + t, ROOFD)
g.fbox(-12, 12, y0 + half_d - 1, y0 + half_d + 1, -2, 2, RIDGE)
for x in range(-10, 11, 4):
    g.fbox(x, x + 2, y0 + half_d + 1, y0 + half_d + 2, -1, 1, RIDGE)

# Top hanging cream sign under front roof overhang + coin ring
g.fbox(-6, 6, 10, 14, -9, -8, WOODD)
g.fbox(-5, 5, 11, 13, -10, -9, CREAM)
for (x0, x1, yy0, yy1) in ((-1, 2, 11, 12), (-1, 2, 12, 13)):
    g.fbox(x0, x1, yy0, yy1, -11, -10, GOLD)

# Side barrel (-x) and stacked crates (+x)
for y in range(0, 6):
    w = 2 if y in (0, 5) else 3
    g.fbox(-14 - w, -14 + w, y, y + 1, -2 - w, -2 + w, WOODD if y in (1, 4) else WOOD)
for (cx, cy) in ((12, 0), (16, 0), (14, 4)):
    g.fbox(cx - 2, cx + 2, cy, cy + 4, -4, 0, WOOD)
    g.fbox(cx - 2, cx + 2, cy + 3, cy + 4, -5, -4, WOODD)

# 2 front lantern posts (caged warm glow, no bare floating cubes)
for lx in (-10, 9):
    g.fbox(lx, lx + 1, 0, 10, -9, -8, WOODD)
    g.fbox(lx - 1, lx + 2, 9, 10, -10, -7, STONED)
    g.fbox(lx - 1, lx + 2, 13, 14, -10, -7, STONED)
    for (ax, az) in ((lx - 1, -10), (lx + 1, -10), (lx - 1, -8), (lx + 1, -8)):
        g.fbox(ax, ax + 1, 10, 13, az, az + 1, STONED)
    g.fbox(lx, lx + 1, 10, 13, -9, -8, "000000", k=2)

g.export("sv-lapak", HERE, glow=GLOW)

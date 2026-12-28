# sv-papan-ranking — Papan Peringkat 3D (Leaderboard Board), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# ~25x20 studs. Wooden frame (#B07A4A), cream surface (#FFF4DC), 3 top rank slots (Gold #FFD700 / Silver #C0C0C0 / Bronze #CD7F32),
# subtle gold glow on #1 slot, crown crest on top.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

WOOD, WOODD, WOODL = "b07a4a", "7a502d", "cfa06e"
CREAM, CREAMD = "fff4dc", "dfd0b4"
GOLD, SILVER, BRONZE = "ffd700", "c0c0c0", "cd7f32"
STONE = "808080"
GLOW = {2: hx("ffe666")}  # subtle glow inside #1 slot frame

F = 3
g = Grid(14, 12, 6, R=F)

# Stone footings & twin thick wooden posts (total ~25 studs = 30 fine wide, ~20 studs = 24 fine tall)
for sx in (-1, 1):
    px = sx * 13
    g.fbox(px - 2, px + 2, 0, 2, -3, 3, STONE)
    g.fbox(px - 1, px + 1, 2, 20, -2, 2, WOODD)

# Main wooden board frame + cream backboard
g.fbox(-13, 13, 5, 21, -2, 2, WOOD)
g.fbox(-14, 14, 4, 6, -3, 3, WOODD)
g.fbox(-14, 14, 20, 22, -3, 3, WOODD)
g.fbox(-11, 11, 7, 19, -3, -2, CREAM)

# Top crown header crest (gold peaks set in wooden frame)
g.fbox(-6, 6, 22, 24, -2, 2, WOODD)
g.fbox(-5, 5, 23, 25, -3, -1, GOLD)
for cx, ch in ((-4, 27), (0, 28), (4, 27)):
    g.fbox(cx - 1, cx + 1, 25, ch, -3, -1, GOLD)

# 3 top ranking slot bars: #1 Gold (recessed subtle glow line), #2 Silver, #3 Bronze
# #1 Gold frame + recessed glow accent
g.fbox(-9, 9, 15, 18, -4, -3, GOLD)
g.fbox(-7, 7, 16, 17, -4, -3, "000000", k=2)
g.fbox(-10, -9, 15, 18, -5, -3, GOLD)
# #2 Silver
g.fbox(-9, 9, 11, 14, -4, -3, SILVER)
g.fbox(-10, -9, 11, 14, -5, -3, SILVER)
# #3 Bronze
g.fbox(-9, 9, 7, 10, -4, -3, BRONZE)
g.fbox(-10, -9, 7, 10, -5, -3, BRONZE)

g.export("sv-papan-ranking", HERE, glow=GLOW)

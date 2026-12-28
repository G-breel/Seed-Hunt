# sv-lencana-master — Lencana Master (Royal Crown + strong glow), LihFolk Stud-Voxel pipeline (bld.Grid, R=6).
# GLOW: strong
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

CRIMSON, CRIMSOND = "ff4d6d", "b5223e"
GOLD = "ffd700"
GLOW = {2: hx("ff859d"), 3: hx("ffe666")}

g = Grid(2, 2, 2, R=6)
# Stepped crown base + 3 royal peaks
g.fbox(-5, 5, 0, 2, -2, 2, CRIMSOND)
g.fbox(-5, 5, 2, 5, -2, 2, CRIMSON)
g.fbox(-5, 5, 1, 2, -3, 3, GOLD)  # gold crown band
# 3 crown peaks
g.fbox(-5, -3, 5, 7, -2, 2, CRIMSON)
g.fbox(-1, 1, 5, 8, -2, 2, CRIMSON)
g.fbox(3, 5, 5, 7, -2, 2, CRIMSON)
# Glowing crown jewels set inside band & peaks (not bare floating cubes)
g.fbox(-1, 1, 2, 4, -3, -2, "000000", k=3)
g.fbox(-4, -3, 7, 8, -1, 1, "000000", k=2)
g.fbox(-1, 1, 8, 9, -1, 1, "000000", k=3)
g.fbox(3, 4, 7, 8, -1, 1, "000000", k=2)

g.export("sv-lencana-master", HERE, glow=GLOW)

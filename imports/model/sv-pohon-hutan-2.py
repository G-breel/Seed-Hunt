# sv-pohon-hutan-2 — Pohon Hutan Ramping Ungu (Pine style), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Batang abu gelap (#4E342E), daun ungu tua (#4A148C), ±25 studs (~30 fine bricks), notched cone tiers.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

BARK, BARKD = hx("4e342e"), hx("33211d")
PINE = [hx("320d61"), hx("4a148c"), hx("6a24b8")]
MOSS, MOSSD = hx("2e7d32"), hx("1b4d1e")

g = Grid(10, 12, 10, R=3)
g.fshape(lambda X, Y, Z: (Y < 2) & (X * X + Z * Z < (7.5 - Y * 1.2) ** 2),
         lambda X, Y, Z: np.where((Y > 1)[:, None], MOSS, MOSSD))

def trunk_fn(X, Y, Z):
    t = np.clip((Y - 2) / 26.0, 0, 1)
    r = 2.2 - 1.2 * t + 1.2 * np.exp(-(Y - 2) / 1.8)
    return (Y >= 2) & (Y < 28) & (X * X + Z * Z < r * r)
g.fshape(trunk_fn, lambda X, Y, Z: np.where(((Y.astype(int) % 3) == 0)[:, None], BARKD, BARK))

for y, r, h in ((7, 8.5, 6), (12, 7.2, 6), (17, 5.8, 5), (21, 4.5, 5), (25, 3.2, 4), (28, 2.0, 4)):
    def fn(X, Y, Z, y=y, r=r, h=h):
        t = (Y - y) / h
        rr = r * (1.0 - t) + 0.55 * np.sin(np.arctan2(Z, X) * 6)
        return (t >= 0) & (t < 1) & (X * X + Z * Z < rr * rr)
    g.fshape(fn, lambda X, Y, Z, y=y: np.array(PINE)[np.clip(((Y - y) / 2).astype(int), 0, 2)])
g.fbox(0, 1, 32, 34, 0, 1, "6a24b8")

g.export("sv-pohon-hutan-2", HERE)

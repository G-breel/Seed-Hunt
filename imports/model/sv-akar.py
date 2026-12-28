# sv-akar — Akar Besar (Gnarled Root), LihFolk Stud-Voxel pipeline (bld.Grid, R=3).
# Cokelat gelap (#3E2723), melintang ±10 studs (12 fine bricks), mossy base tufts.
import os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
from bld import Grid, hx

BARK, BARKD = hx("3e2723"), hx("261613")
MOSS = hx("2e7d32")

g = Grid(8, 4, 4, R=3)
# Thin mossy tufts at anchor points
g.fshape(lambda X, Y, Z: (Y < 1) & (((X + 5) ** 2 + Z ** 2 < 3.2 ** 2) | ((X - 5) ** 2 + Z ** 2 < 3.2 ** 2)), MOSS)

pts = [(-6.5, 0.5, -0.5), (-3.5, 2.4, 0.5), (0.0, 3.2, 0.8), (3.5, 2.2, -0.2), (6.5, 0.5, -0.8)]
for i in range(len(pts) - 1):
    a = np.array(pts[i], float); b = np.array(pts[i + 1], float); ab = b - a
    r0, r1 = 1.4 - 0.1 * abs(i - 1.5), 1.4 - 0.1 * abs(i - 0.5)
    def fn(X, Y, Z, a=a, ab=ab, r0=r0, r1=r1):
        t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
        r = r0 + (r1 - r0) * t
        return (X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2 < r * r
    g.fshape(fn, lambda X, Y, Z: np.where(((X.astype(int) + Y.astype(int)) % 3 == 0)[:, None], BARKD, BARK))

# Side offshoot root
a = np.array((0.0, 2.6, 0.6)); b = np.array((1.2, 0.5, 4.2)); ab = b - a
g.fshape(lambda X, Y, Z: (lambda t: (X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2 < (1.1 - 0.4 * t) ** 2)(
    np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)), BARKD)

g.export("sv-akar", HERE)

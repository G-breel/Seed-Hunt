"""Graffiti style remake: Kios Toko Bibit (Map.Toko.Visual). Target size: 8.4 x 4.802 x 4.853, < 500 tri."""
import math, os, sys
import bmesh
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import graffiti_lib as gl

gl.clear_scene()
bm = bmesh.new()
col = bm.loops.layers.color.new("Col")
P = gl.GRAFFITI

# Street-art base deck
gl.add_box(bm, col, Vector((0.0, 0.0, 0.16)), (7.9, 4.0, 0.32), P["dark"], P["violet"], jitter=0.03, seed=1)
# 4 bold angular pillars
for idx, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
    gl.add_prism(bm, col, Vector((sx * 3.55, sy * 1.65, 0.28)), Vector((sx * 3.45, sy * 1.55, 3.55)), 0.25, 0.20, 5, P["cyan"], P["lime"], seed=10 + idx)

# Counter + spray front panel
gl.add_box(bm, col, Vector((0.0, -1.35, 0.85)), (6.9, 0.92, 1.08), P["violet"], P["magenta"], jitter=0.02, seed=2)
gl.add_box(bm, col, Vector((0.0, -1.35, 1.44)), (7.3, 1.25, 0.22), P["yellow"], P["orange"], seed=3)
gl.add_box(bm, col, Vector((0.0, -1.78, 0.85)), (5.2, 0.10, 0.72), P["lime"], P["cyan"], seed=4)

# Back wall + 3 display shelves
gl.add_box(bm, col, Vector((0.0, 1.68, 1.85)), (6.8, 0.24, 2.95), P["dark"], P["magenta"], jitter=0.02, seed=5)
for idx, sz in enumerate((1.05, 1.85, 2.65)):
    gl.add_box(bm, col, Vector((0.0, 1.32, sz)), (5.9, 0.56, 0.14), P["orange"], P["yellow"], seed=30 + idx)

# Street-art spray cans / pots on shelves
for idx, (px, pz, c) in enumerate(((-2.0, 1.3, P["magenta"]), (0.0, 1.3, P["cyan"]), (2.0, 1.3, P["lime"]), (-1.2, 2.1, P["yellow"]), (1.2, 2.1, P["orange"]))):
    gl.add_prism(bm, col, Vector((px, 1.32, pz - 0.16)), Vector((px, 1.32, pz + 0.22)), 0.20, 0.17, 5, c, P["cream"], seed=40 + idx)

# Asymmetric pitched graffiti roof (lime/cyan/magenta panels)
gl.add_box(bm, col, Vector((0.0, -1.05, 4.10)), (8.35, 2.35, 0.24), P["lime"], P["cyan"], rot_euler=(math.radians(30), 0.0, 0.0), jitter=0.03, seed=50)
gl.add_box(bm, col, Vector((0.0, 1.05, 4.10)), (8.35, 2.35, 0.24), P["magenta"], P["violet"], rot_euler=(math.radians(-30), 0.0, 0.0), jitter=0.03, seed=51)
gl.add_prism(bm, col, Vector((-4.2, 0.0, 4.70)), Vector((4.2, 0.0, 4.70)), 0.20, 0.20, 5, P["yellow"], P["orange"], seed=52)

# Signboard above front
gl.add_box(bm, col, Vector((0.0, -1.88, 3.92)), (4.20, 0.22, 1.05), P["orange"], P["magenta"], rot_euler=(0.0, math.radians(-2.0), 0.0), seed=60)
gl.add_box(bm, col, Vector((0.0, -1.96, 3.92)), (3.85, 0.10, 0.78), P["cream"], P["yellow"], rot_euler=(0.0, math.radians(-2.0), 0.0), seed=61)

gl.fit_and_export_glb(bm, "KiosTokoBibit", "out_graffiti-kios", (8.4, 4.802, 4.853), 500, HERE)

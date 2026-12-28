"""Graffiti style remake: Lapak Jual (Map.Lapak.Visual). Target size: 6.2 x 3.7 x 4.042, < 500 tri."""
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

# 4 edgy street-art legs
for idx, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
    p0 = Vector((sx * 2.65, sy * 1.15, 0.0))
    p1 = Vector((sx * 2.42, sy * 1.05, 1.32))
    gl.add_prism(bm, col, p0, p1, 0.22, 0.19, 5, P["dark"], P["violet"], seed=10 + idx)

# Counter top + side poles
gl.add_box(bm, col, Vector((0.0, 0.0, 1.38)), (5.60, 2.70, 0.28), P["orange"], P["yellow"], jitter=0.03, seed=1)
for idx, sx in enumerate((-1.0, 1.0)):
    gl.add_prism(bm, col, Vector((sx * 2.50, 0.20, 1.48)), Vector((sx * 2.42, 0.10, 3.18)), 0.16, 0.14, 5, P["cyan"], P["lime"], seed=20 + idx)

# Bold magenta/orange graffiti roof
gl.add_box(bm, col, Vector((0.0, -0.88, 3.32)), (6.15, 1.85, 0.20), P["magenta"], P["orange"], rot_euler=(math.radians(36), 0.0, 0.0), jitter=0.03, seed=30)
gl.add_box(bm, col, Vector((0.0, 0.88, 3.32)), (6.15, 1.85, 0.20), P["violet"], P["cyan"], rot_euler=(math.radians(-36), 0.0, 0.0), jitter=0.03, seed=31)
gl.add_prism(bm, col, Vector((-3.1, 0.0, 3.85)), Vector((3.1, 0.0, 3.85)), 0.16, 0.16, 5, P["yellow"], P["lime"], seed=32)

# Front sign board + graffiti crate props
gl.add_box(bm, col, Vector((0.0, -1.32, 0.90)), (3.40, 0.18, 0.90), P["cyan"], P["magenta"], rot_euler=(0.0, math.radians(2.5), 0.0), seed=40)
gl.add_box(bm, col, Vector((0.0, -1.38, 0.90)), (3.10, 0.10, 0.68), P["cream"], P["yellow"], rot_euler=(0.0, math.radians(2.5), 0.0), seed=41)
gl.add_box(bm, col, Vector((-1.65, -0.25, 1.66)), (1.05, 0.75, 0.30), P["lime"], P["cyan"], jitter=0.02, seed=42)
gl.add_box(bm, col, Vector((1.75, -0.20, 1.64)), (0.52, 0.52, 0.26), P["yellow"], P["orange"], seed=43)

gl.fit_and_export_glb(bm, "LapakJual", "out_graffiti-lapak", (6.2, 3.7, 4.042), 500, HERE)

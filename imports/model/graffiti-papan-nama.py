"""Graffiti style remake: Papan Nama Lahan (Lahan1-6 Sign). Target size: 3.106 x 0.39 x 3.124, < 500 tri."""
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

# Angled street-style post
gl.add_prism(bm, col, Vector((0.0, 0.0, 0.0)), Vector((-0.08, 0.0, 1.45)), 0.20, 0.16, 5, P["dark"], P["violet"], seed=1)
gl.add_prism(bm, col, Vector((-0.08, 0.0, 1.35)), Vector((0.04, 0.0, 2.95)), 0.17, 0.15, 5, P["violet"], P["cyan"], seed=2)

# Bold graffiti-framed sign board with spray corner tags
tilt = (0.0, math.radians(-4.5), 0.0)
gl.add_box(bm, col, Vector((0.05, -0.05, 2.48)), (3.06, 0.24, 1.16), P["magenta"], P["orange"], rot_euler=tilt, jitter=0.02, seed=3)
gl.add_box(bm, col, Vector((0.05, -0.15, 2.48)), (2.72, 0.10, 0.86), P["cream"], P["yellow"], rot_euler=tilt, seed=4)
# Spray tag corner blocks
gl.add_box(bm, col, Vector((-1.32, -0.12, 2.92)), (0.34, 0.14, 0.24), P["cyan"], P["lime"], rot_euler=(0.0, 0.2, 0.0), seed=5)
gl.add_box(bm, col, Vector((1.36, -0.12, 2.04)), (0.34, 0.14, 0.24), P["lime"], P["yellow"], rot_euler=(0.0, -0.2, 0.0), seed=6)

gl.fit_and_export_glb(bm, "PapanNama", "out_graffiti-papan-nama", (3.106, 0.39, 3.124), 500, HERE)

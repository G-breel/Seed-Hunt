"""Graffiti style remake: Pohon Kebun (Map.Decor.Tree). Target size: 15.833 x 14.167 x 19.333, < 500 tri."""
import os, sys
import bmesh
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import graffiti_lib as gl

gl.clear_scene()
bm = bmesh.new()
col = bm.loops.layers.color.new("Col")
P = gl.GRAFFITI

# Street-art tapered trunk + branches (6-sided prisms)
gl.add_prism(bm, col, Vector((0.0, 0.0, 0.0)), Vector((0.3, 0.0, 7.5)), 1.8, 1.25, 6, P["dark"], P["violet"], seed=1)
gl.add_prism(bm, col, Vector((0.3, 0.0, 7.0)), Vector((0.6, 0.2, 12.2)), 1.25, 0.85, 6, P["violet"], P["magenta"], seed=2)
gl.add_prism(bm, col, Vector((0.4, 0.0, 8.8)), Vector((-3.5, 1.0, 12.5)), 0.75, 0.50, 5, P["violet"], P["orange"], seed=3)
gl.add_prism(bm, col, Vector((0.4, 0.0, 9.2)), Vector((3.8, -1.0, 12.8)), 0.75, 0.50, 5, P["violet"], P["cyan"], seed=4)

# 5 bold graffiti foliage shards (icosphere sub=1 = 20 tri each -> 100 tri)
canopy = [
    (Vector((0.0, 0.0, 14.5)), (5.6, 5.2, 4.2), P["lime"], P["cyan"], 10),
    (Vector((-4.2, 1.4, 12.6)), (3.8, 3.5, 2.8), P["cyan"], P["lime"], 11),
    (Vector((4.4, -1.3, 13.0)), (3.8, 3.5, 2.8), P["magenta"], P["orange"], 12),
    (Vector((0.8, 3.8, 13.2)), (3.5, 3.2, 2.6), P["yellow"], P["lime"], 13),
    (Vector((0.4, -0.5, 17.2)), (3.8, 3.6, 2.6), P["lime"], P["yellow"], 14),
]
for pos, sc, c, sp, sd in canopy:
    gl.add_icosphere(bm, col, pos, sc, 1, c, sp, jitter=0.14, seed=sd)

gl.fit_and_export_glb(bm, "PohonKebun", "out_graffiti-pohon-kebun", (15.833, 14.167, 19.333), 500, HERE)

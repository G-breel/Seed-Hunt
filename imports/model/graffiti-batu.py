"""Graffiti style remake: Batu Dekorasi (Map.Decor.Rock). Target size: 10.0 x 10.0 x 7.667, < 200 tri."""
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

# Sharp faceted main boulder (sub=2 = 80 tri) + 2 side street-art shards (2 x 20 = 40 tri; total 120 < 200)
gl.add_icosphere(bm, col, Vector((0.0, 0.0, 3.2)), (4.5, 4.3, 3.5), 2, P["dark"], P["cyan"], jitter=0.15, seed=9)
gl.add_icosphere(bm, col, Vector((-3.1, 2.1, 2.1)), (2.4, 2.2, 2.0), 1, P["violet"], P["magenta"], jitter=0.16, seed=12)
gl.add_icosphere(bm, col, Vector((2.9, -1.9, 1.9)), (2.1, 2.0, 1.8), 1, P["lime"], P["yellow"], jitter=0.16, seed=15)

gl.fit_and_export_glb(bm, "BatuDekorasi", "out_graffiti-batu", (10.0, 10.0, 7.667), 200, HERE)

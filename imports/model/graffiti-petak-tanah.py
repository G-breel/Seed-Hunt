"""Graffiti style remake: Petak Tanah (Lahan1-6 Base + SoilTrim). Target size: 4.0 x 4.0 x 0.33, < 500 tri."""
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

# Asymmetric street-art rim blocks (lime + cyan + magenta spray)
gl.add_box(bm, col, Vector((0.0, 0.0, 0.11)), (4.0, 4.0, 0.22), P["lime"], P["cyan"], jitter=0.03, seed=1)
# Raised dark soil bed with orange/yellow spray accents
gl.add_box(bm, col, Vector((0.0, 0.0, 0.23)), (3.36, 3.36, 0.16), P["dark"], P["violet"], jitter=0.02, seed=2)
# Bold graffiti cross-grid slashes (angled spray strips)
for off, c, sp in ((-0.82, P["magenta"], P["yellow"]), (0.0, P["cyan"], P["lime"]), (0.82, P["orange"], P["yellow"])):
    gl.add_box(bm, col, Vector((off, 0.0, 0.315)), (0.09, 3.16, 0.03), c, sp, seed=int((off + 2) * 10))
    gl.add_box(bm, col, Vector((0.0, off, 0.315)), (3.16, 0.09, 0.03), c, sp, seed=int((off + 5) * 10))

gl.fit_and_export_glb(bm, "PetakTanah", "out_graffiti-petak-tanah", (4.0, 4.0, 0.33), 500, HERE)

"""Graffiti style remake: Podium 3 tingkat (blender-podium). Target 4.2 x 1.85 x 2.0, < 200 tri, origin center-bottom."""
import math, os, sys
import bmesh
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import graffiti_lib as gl
import bpy

gl.clear_scene()
bm = bmesh.new()
col = bm.loops.layers.color.new("Col")
P = gl.GRAFFITI
GOLD, SILVER, BRONZE = gl.hex_srgb("#FFD700"), gl.hex_srgb("#C0C0C0"), gl.hex_srgb("#CD7F32")

# Cream base slab with dark street edge
gl.add_box(bm, col, Vector((0, 0, 0.12)), (4.20, 1.85, 0.24), P["cream"], P["yellow"], jitter=0.02, seed=1)
# Tiers: gold centre, silver left, bronze right (same layout as original)
gl.add_box(bm, col, Vector((0.0, 0, 1.10)), (1.38, 1.45, 1.80), GOLD, P["orange"], jitter=0.03, seed=2)
gl.add_box(bm, col, Vector((-1.32, 0, 0.78)), (1.28, 1.38, 1.16), SILVER, P["cyan"], jitter=0.03, seed=3)
gl.add_box(bm, col, Vector((1.32, 0, 0.58)), (1.28, 1.38, 0.76), BRONZE, P["magenta"], jitter=0.03, seed=4)
# Painted graffiti caps on top of each tier (flush with original heights)
gl.add_box(bm, col, Vector((0.0, 0, 1.96)), (1.46, 1.53, 0.08), P["magenta"], P["yellow"], seed=5)
gl.add_box(bm, col, Vector((-1.32, 0, 1.34)), (1.36, 1.46, 0.08), P["cyan"], P["lime"], seed=6)
gl.add_box(bm, col, Vector((1.32, 0, 0.92)), (1.36, 1.46, 0.08), P["lime"], P["violet"], seed=7)
# Front number plaques 1/2/3 as dark blocks with tag-colour marks
gl.add_box(bm, col, Vector((0.0, -0.76, 1.10)), (0.50, 0.08, 0.62), P["dark"], P["yellow"], seed=8)
gl.add_box(bm, col, Vector((-1.32, -0.72, 0.78)), (0.46, 0.08, 0.46), P["dark"], P["cyan"], seed=9)
gl.add_box(bm, col, Vector((1.32, -0.72, 0.58)), (0.46, 0.08, 0.34), P["dark"], P["orange"], seed=10)

gl.fit_and_export_glb(bm, "Podium", "out_graffiti-podium", (4.2, 1.85, 2.0), 200, HERE)

obj = bpy.data.objects["Podium"]
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
bpy.context.view_layer.objects.active = obj
bpy.ops.export_scene.fbx(filepath=os.path.join(HERE, "graffiti-podium.fbx"), use_selection=True, apply_scale_options="FBX_SCALE_ALL")
print("FBX_OK")

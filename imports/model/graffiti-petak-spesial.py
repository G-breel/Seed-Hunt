"""Graffiti style remake: Petak Spesial. Target 4.0 x 4.0 x 0.56 (same as blender-petak-spesial), origin center-bottom, < 250 tri. Exports graffiti-petak-spesial.fbx (+ glb in out_ dir)."""
import os, sys
import bpy, bmesh
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import graffiti_lib as gl

gl.clear_scene()
bm = bmesh.new()
col = bm.loops.layers.color.new("Col")
P = gl.GRAFFITI

# Gold-ish rim (yellow + orange spray), sparkle lip, raised dark soil, cross lines, 4 corner gems
gl.add_box(bm, col, Vector((0, 0, 0.17)), (4.0, 4.0, 0.34), P["yellow"], P["orange"], jitter=0.03, seed=1)
gl.add_box(bm, col, Vector((0, 0, 0.32)), (3.64, 3.64, 0.10), P["cream"], P["yellow"], seed=2)
gl.add_box(bm, col, Vector((0, 0, 0.36)), (3.30, 3.30, 0.18), P["dark"], P["violet"], jitter=0.02, seed=3)
for i, off in enumerate((-0.55, 0.55)):
    gl.add_box(bm, col, Vector((off, 0, 0.455)), (0.09, 3.05, 0.03), P["magenta"], P["orange"], seed=10 + i)
    gl.add_box(bm, col, Vector((0, off, 0.455)), (3.05, 0.09, 0.03), P["cyan"], P["lime"], seed=20 + i)
n = 0
for sx in (-1.75, 1.75):
    for sy in (-1.75, 1.75):
        n += 1
        gl.add_prism(bm, col, Vector((sx, sy, 0.44)), Vector((sx, sy, 0.68)), 0.20, 0.0, 4, P["magenta"], P["cyan"], seed=30 + n)

gl.fit_and_export_glb(bm, "PetakSpesial", "out_graffiti-petak-spesial", (4.0, 4.0, 0.56), 250, HERE)

obj = bpy.data.objects["PetakSpesial"]
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
bpy.context.view_layer.objects.active = obj
bpy.ops.export_scene.fbx(filepath=os.path.join(HERE, "graffiti-petak-spesial.fbx"), use_selection=True, apply_scale_options="FBX_SCALE_ALL")
print("FBX_OK")

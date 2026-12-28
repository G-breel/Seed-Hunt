"""Graffiti style remake: Gerbang Hutan (blender-gerbang-hutan). Target 8.2 x 1.23 x 6.06, <= 500 tri, origin center-bottom."""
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
STEEL = gl.hex_srgb("#808080")

for sx in (-1, 1):
    # Stone-ish plinth + fat painted pillar + tagged cap
    gl.add_box(bm, col, Vector((sx * 3.55, 0, 0.30)), (1.10, 1.10, 0.60), P["dark"], P["violet"], jitter=0.02, seed=1 + sx)
    gl.add_prism(bm, col, Vector((sx * 3.55, 0, 0.55)), Vector((sx * 3.45, 0, 5.45)), 0.48, 0.40, 5, P["violet"], P["magenta"], seed=5 + sx)
    gl.add_box(bm, col, Vector((sx * 3.50, -0.02, 5.60)), (1.10, 1.00, 0.30), P["lime"], P["cyan"], seed=9 + sx)
    # Angled top beam wings
    gl.add_box(bm, col, Vector((sx * 2.85, 0, 5.48)), (2.25, 0.86, 0.62), P["orange"], P["yellow"], rot_euler=(0, sx * math.radians(11), 0), seed=12 + sx)
    # Spray-paint vine blobs, one low and one high per pillar
    gl.add_box(bm, col, Vector((sx * 3.55, -0.44, 1.60)), (0.62, 0.30, 0.80), P["lime"], P["cyan"], rot_euler=(0, 0, math.radians(12)), seed=20 + sx)
    gl.add_box(bm, col, Vector((sx * 3.50, -0.40, 4.20)), (0.66, 0.30, 0.84), P["lime"], P["yellow"], rot_euler=(0, 0, math.radians(-12)), seed=22 + sx)
    # Door leaf: frame + cross braces
    cx = sx * 1.55
    for z in (4.55, 0.55):
        gl.add_box(bm, col, Vector((cx, 0, z)), (2.95, 0.28, 0.34), P["magenta"], P["violet"], seed=30 + z)
    for dx in (-1.25, 1.25):
        gl.add_box(bm, col, Vector((cx + dx, 0, 2.55)), (0.30, 0.28, 4.00), P["magenta"], P["orange"], seed=40 + dx)
    for a, c in ((33, P["cyan"]), (-33, P["yellow"])):
        gl.add_box(bm, col, Vector((cx, 0, 2.55)), (0.28, 0.22, 4.35), c, P["lime"], rot_euler=(0, math.radians(a), 0), seed=50 + a)

# Centre top beam
gl.add_box(bm, col, Vector((0, 0, 5.72)), (4.20, 0.92, 0.68), P["orange"], P["magenta"], seed=60)
# Chain links + padlock (bright yellow/steel so it pops against the paint)
for ix in range(-2, 3):
    gl.add_box(bm, col, Vector((ix * 0.62, -0.24, 2.55)), (0.56, 0.16, 0.22), STEEL, P["cream"], rot_euler=(math.radians(25 if ix % 2 == 0 else -25), 0, 0), seed=70 + ix)
gl.add_box(bm, col, Vector((0, -0.34, 2.22)), (0.86, 0.32, 0.78), P["yellow"], P["orange"], seed=80)
gl.add_box(bm, col, Vector((0, -0.34, 2.74)), (0.48, 0.18, 0.38), STEEL, P["cream"], seed=81)
gl.add_box(bm, col, Vector((0, -0.50, 2.20)), (0.22, 0.06, 0.30), P["dark"], seed=82)

gl.fit_and_export_glb(bm, "GerbangHutan", "out_graffiti-gerbang-hutan", (8.2, 1.23, 6.06), 500, HERE)

obj = bpy.data.objects["GerbangHutan"]
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
bpy.context.view_layer.objects.active = obj
bpy.ops.export_scene.fbx(filepath=os.path.join(HERE, "graffiti-gerbang-hutan.fbx"), use_selection=True, apply_scale_options="FBX_SCALE_ALL")

try:
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "VERTEX"
    sc.render.resolution_x, sc.render.resolution_y = 768, 576
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam)
    cam.location = (7.0, -13.0, 7.0)
    cam.rotation_euler = (Vector((0, 0, 3.0)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam
    sc.render.filepath = os.path.join(HERE, "preview-graffiti-gerbang-hutan.png")
    bpy.ops.render.render(write_still=True)
except Exception as e:
    print("preview failed", e)

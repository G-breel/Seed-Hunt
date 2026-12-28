"""Graffiti style remake: Pupuk (fertilizer bag). Target size: 0.841 x 0.746 x 0.99, < 100 tri."""
import math, os, sys
import bpy, bmesh
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import graffiti_lib as gl

gl.clear_scene()
bm = bmesh.new()
col = bm.loops.layers.color.new("Col")
P = gl.GRAFFITI

# chunky bag body (6-sided, wide at base) + pinched neck + flared mouth
gl.add_prism(bm, col, Vector((0, 0, 0.0)), Vector((0, 0, 0.62)), 0.42, 0.34, 6, P["orange"], P["yellow"], seed=1)
gl.add_prism(bm, col, Vector((0, 0, 0.62)), Vector((0, 0, 0.80)), 0.20, 0.14, 5, P["orange"], P["magenta"], seed=2)
gl.add_prism(bm, col, Vector((0, 0, 0.80)), Vector((0, 0, 0.99)), 0.14, 0.26, 5, P["yellow"], P["orange"], seed=3)
# cream tie band on the neck, lime label on the front
gl.add_prism(bm, col, Vector((0, 0, 0.70)), Vector((0, 0, 0.76)), 0.23, 0.23, 5, P["cream"], P["cyan"], seed=4)
gl.add_box(bm, col, Vector((0, -0.37, 0.33)), (0.40, 0.08, 0.34), P["lime"], P["cyan"], rot_euler=(0, 0, math.radians(3)), seed=5)

gl.fit_and_export_glb(bm, "Pupuk", "out_graffiti-pupuk", (0.841, 0.746, 0.99), 100, HERE)

obj = bpy.data.objects["Pupuk"]
out = os.path.join(HERE, "graffiti-pupuk.fbx")
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
bpy.ops.export_scene.fbx(filepath=out, use_selection=True, apply_scale_options="FBX_SCALE_ALL")
print("FBX", out)

# preview render
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "VERTEX"
sc.render.resolution_x = sc.render.resolution_y = 512
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam)
cam.location = (1.6, -2.0, 1.4)
cam.rotation_euler = (Vector((0, 0, 0.5)) - cam.location).to_track_quat("-Z", "Y").to_euler()
sc.camera = cam
sc.render.filepath = os.path.join(HERE, "preview-graffiti-pupuk.png")
bpy.ops.render.render(write_still=True)

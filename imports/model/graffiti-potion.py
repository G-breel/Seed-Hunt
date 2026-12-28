"""Graffiti style remake: Potion (replaces blender-potion). Target size: 0.96 x 0.94 x 1.46, < 500 tri."""
import os, sys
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

# Round flask body (icosphere sub=2 = 80 tri), squashed
gl.add_icosphere(bm, col, Vector((0, 0, 0.45)), (0.48, 0.47, 0.45), 2, P["cyan"], P["lime"], jitter=0.04, seed=1)
# Neck, cream label band, magenta liquid-splash plate, cork
gl.add_prism(bm, col, Vector((0, 0, 0.85)), Vector((0, 0, 1.12)), 0.20, 0.17, 5, P["violet"], P["cyan"], seed=2)
gl.add_box(bm, col, Vector((0, -0.40, 0.45)), (0.40, 0.10, 0.30), P["cream"], P["yellow"], rot_euler=(0, 0, 0.05), seed=3)
gl.add_box(bm, col, Vector((0, -0.45, 0.45)), (0.20, 0.05, 0.16), P["magenta"], P["orange"], seed=4)
gl.add_prism(bm, col, Vector((0, 0, 1.12)), Vector((0, 0, 1.40)), 0.17, 0.21, 6, P["orange"], P["yellow"], seed=5)

gl.fit_and_export_glb(bm, "Potion", "out_graffiti-potion", (0.96, 0.94, 1.46), 500, HERE)

# FBX for Studio drop-in (same pivot: centre X/Y, bottom Z=0); glb above is the lib's standard output
obj = bpy.data.objects["Potion"]
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
bpy.ops.export_scene.fbx(filepath=os.path.join(HERE, "graffiti-potion.fbx"), use_selection=True, apply_scale_options="FBX_SCALE_ALL")

# Preview render
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
bpy.context.collection.objects.link(cam)
cam.location = (2.2, -3.0, 1.9)
cam.rotation_euler = (Vector((0, 0, 0.7)) - cam.location).to_track_quat("-Z", "Y").to_euler()
bpy.context.scene.camera = cam
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
sun.rotation_euler = (0.9, 0.2, 0.6)
bpy.context.collection.objects.link(sun)
obj.data.color_attributes.active_color = obj.data.color_attributes["Col"]
bpy.context.scene.render.engine = "BLENDER_WORKBENCH"
bpy.context.scene.display.shading.light = "FLAT"
bpy.context.scene.display.shading.color_type = "VERTEX"
bpy.context.scene.render.resolution_x = bpy.context.scene.render.resolution_y = 512
bpy.context.scene.render.filepath = os.path.join(HERE, "preview-graffiti-potion.png")
bpy.ops.render.render(write_still=True)

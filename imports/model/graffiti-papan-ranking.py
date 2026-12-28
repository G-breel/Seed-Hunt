"""Graffiti style remake: Papan Ranking (leaderboard board). Target 9.8 x 1.65 x 8.0 studs, origin bottom-centre, < 800 tri.
Run: blender --background --python graffiti-papan-ranking.py -> graffiti-papan-ranking.fbx (+ out_graffiti-papan-ranking/model.glb)"""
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
GOLD, SILVER, BRONZE = gl.hex_srgb("#FFD700"), gl.hex_srgb("#C0C0C0"), gl.hex_srgb("#CD7F32")

# Two angled street-style posts + feet
for i, sx in enumerate((-1.0, 1.0)):
    gl.add_box(bm, col, Vector((sx * 4.30, 0.0, 0.25)), (1.15, 1.65, 0.50), P["dark"], P["violet"], jitter=0.03, seed=1 + i)
    gl.add_prism(bm, col, Vector((sx * 4.30, 0.0, 0.5)), Vector((sx * 4.22, 0.0, 6.8)), 0.34, 0.28, 5, P["violet"], P["cyan"], seed=3 + i)

# Board body (magenta/orange frame) + cream face
tilt = (0.0, math.radians(-1.2), 0.0)
gl.add_box(bm, col, Vector((0.0, 0.0, 4.35)), (9.80, 0.65, 5.40), P["magenta"], P["orange"], rot_euler=tilt, jitter=0.04, seed=5)
gl.add_box(bm, col, Vector((0.0, -0.36, 4.35)), (8.80, 0.14, 4.55), P["cream"], P["yellow"], rot_euler=tilt, seed=6)

# Header + spray crown spikes
gl.add_box(bm, col, Vector((0.0, -0.05, 7.28)), (5.20, 0.72, 1.05), P["cyan"], P["lime"], jitter=0.03, seed=7)
gl.add_box(bm, col, Vector((0.0, -0.40, 7.28)), (4.50, 0.14, 0.72), P["dark"], P["magenta"], seed=8)
for i, (ox, h) in enumerate(((-1.15, 0.5), (0.0, 0.72), (1.15, 0.5))):
    gl.add_prism(bm, col, Vector((ox, -0.10, 7.78)), Vector((ox, -0.10, 7.78 + h)), 0.34, 0.0, 4, GOLD, P["yellow"], seed=9 + i)

# Top-3 medal bars (gold / silver / bronze) + round tags
for i, (z, c, s) in enumerate(((5.85, GOLD, P["yellow"]), (4.85, SILVER, P["cyan"]), (3.85, BRONZE, P["orange"]))):
    gl.add_box(bm, col, Vector((0.30, -0.50, z)), (7.10, 0.16, 0.74), c, s, jitter=0.02, seed=12 + i)
    gl.add_prism(bm, col, Vector((-3.72, -0.50, z)), Vector((-3.72, -0.62, z)), 0.34, 0.34, 6, c, P["dark"], seed=15 + i)

# Slot divider lines
for i, z in enumerate((2.95, 2.35)):
    gl.add_box(bm, col, Vector((0.0, -0.46, z)), (7.80, 0.10, 0.20), P["lime"], P["cyan"], seed=18 + i)

gl.fit_and_export_glb(bm, "PapanRanking", "out_graffiti-papan-ranking", (9.8, 1.65, 8.0), 800, HERE)

obj = bpy.data.objects["PapanRanking"]
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
bpy.context.view_layer.objects.active = obj
bpy.ops.export_scene.fbx(filepath=os.path.join(HERE, "graffiti-papan-ranking.fbx"), use_selection=True,
                         apply_scale_options="FBX_SCALE_ALL", colors_type="SRGB")
# preview render
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); bpy.context.collection.objects.link(cam)
cam.location = (9, -17, 8); d = Vector((0, 0, 3.8)) - cam.location
cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler(); bpy.context.scene.camera = cam
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); bpy.context.collection.objects.link(sun)
sun.rotation_euler = (math.radians(50), 0, math.radians(30)); sun.data.energy = 4
sc = bpy.context.scene; sc.render.resolution_x = sc.render.resolution_y = 640
sc.render.filepath = os.path.join(HERE, "preview-graffiti-papan-ranking.png")
try:
    sc.render.engine = "BLENDER_EEVEE"
    bpy.ops.render.render(write_still=True)
except Exception as e:
    print("preview skipped", e)

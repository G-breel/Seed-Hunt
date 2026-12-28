"""Graffiti style remake: Sprinkler. Target 0.96 x 0.96 x 1.5 studs, origin center-bottom, <= 200 tri. Export FBX (object 'Sprinkler')."""
import os, sys, math
import bpy, bmesh
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import graffiti_lib as gl

gl.clear_scene()
bm = bmesh.new()
col = bm.loops.layers.color.new("Col")
P = gl.GRAFFITI

gl.add_prism(bm, col, Vector((0, 0, 0)), Vector((0, 0, 0.22)), 0.48, 0.40, 8, P["lime"], P["cyan"], seed=1)
gl.add_prism(bm, col, Vector((0, 0, 0.2)), Vector((0, 0, 0.96)), 0.16, 0.14, 6, P["cyan"], P["magenta"], seed=2)
gl.add_prism(bm, col, Vector((0, 0, 0.89)), Vector((0, 0, 1.03)), 0.24, 0.24, 6, P["orange"], P["yellow"], seed=3)
gl.add_icosphere(bm, col, Vector((0, 0, 1.24)), (0.32, 0.32, 0.26), 1, P["magenta"], P["violet"], jitter=0.0, seed=4)
for i in range(4):
    a = math.radians(i * 90 + 45)
    d = Vector((math.cos(a) * 0.6, math.sin(a) * 0.6, 0.45)).normalized()
    p0 = Vector((math.cos(a) * 0.30, math.sin(a) * 0.30, 1.22))
    gl.add_prism(bm, col, p0, p0 + d * 0.24, 0.07, 0.11, 5, P["yellow"], P["orange"], seed=10 + i)

bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
xs = [v.co.x for v in bm.verts]; ys = [v.co.y for v in bm.verts]; zs = [v.co.z for v in bm.verts]
cx, cy, mz = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, min(zs)
sx, sy, sz = 0.96 / (max(xs) - min(xs)), 0.96 / (max(ys) - min(ys)), 1.5 / (max(zs) - mz)
for v in bm.verts:
    v.co.x = (v.co.x - cx) * sx; v.co.y = (v.co.y - cy) * sy; v.co.z = (v.co.z - mz) * sz
mesh = bpy.data.meshes.new("SprinklerMesh")
bm.to_mesh(mesh); bm.free()
for p in mesh.polygons: p.use_smooth = False
obj = bpy.data.objects.new("Sprinkler", mesh)
bpy.context.collection.objects.link(obj)
obj.data.materials.append(gl.make_vcol_material())
tris = sum(len(p.vertices) - 2 for p in mesh.polygons)
assert tris <= 200, tris
bpy.ops.object.select_all(action="DESELECT"); obj.select_set(True)
bpy.context.view_layer.objects.active = obj
out = os.path.join(HERE, "graffiti-sprinkler.fbx")
bpy.ops.export_scene.fbx(filepath=out, use_selection=True, apply_scale_options="FBX_SCALE_ALL")
print("GRAFFITI_OK tris=%d size=%s" % (tris, [round(max(v.co[i] for v in mesh.vertices) - min(v.co[i] for v in mesh.vertices), 2) for i in range(3)]))

# preview (best effort)
try:
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "VERTEX"
    sc.render.resolution_x = sc.render.resolution_y = 512
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam)
    cam.location = (2.6, -2.6, 2.0)
    cam.rotation_euler = (Vector((0, 0, 0.75)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam
    sc.render.filepath = os.path.join(HERE, "preview-graffiti-sprinkler.png")
    bpy.ops.render.render(write_still=True)
except Exception as e:
    print("preview failed", e)

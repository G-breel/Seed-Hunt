"""Graffiti style remake: Kaleng Siram. Target 1.04 x 2.32 x 1.25 studs (X,Y,Z), origin center-bottom, spout toward -Y, <= 150 tri. Export FBX (object 'KalengSiram')."""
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

gl.add_prism(bm, col, Vector((0, 0, 0)), Vector((0, 0, 0.88)), 0.52, 0.44, 8, P["lime"], P["cyan"], seed=1)
gl.add_prism(bm, col, Vector((0, 0, 0.85)), Vector((0, 0, 0.99)), 0.48, 0.46, 8, P["magenta"], P["violet"], seed=2)
gl.add_prism(bm, col, Vector((0, -0.32, 0.34)), Vector((0, -1.25, 0.92)), 0.14, 0.08, 6, P["cyan"], P["lime"], seed=3)
gl.add_prism(bm, col, Vector((0, -1.22, 0.90)), Vector((0, -1.42, 1.02)), 0.09, 0.22, 6, P["yellow"], P["orange"], seed=4)
gl.add_prism(bm, col, Vector((0, 0.40, 0.30)), Vector((0, 0.72, 0.78)), 0.08, 0.08, 5, P["orange"], P["yellow"], seed=5)
gl.add_prism(bm, col, Vector((0, 0.72, 0.74)), Vector((0, 0.32, 1.18)), 0.08, 0.08, 5, P["orange"], P["magenta"], seed=6)
gl.add_prism(bm, col, Vector((0, 0.36, 1.18)), Vector((0, -0.18, 0.94)), 0.08, 0.08, 5, P["orange"], P["yellow"], seed=7)

bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
T = (1.04, 2.32, 1.25)
xs = [v.co.x for v in bm.verts]; ys = [v.co.y for v in bm.verts]; zs = [v.co.z for v in bm.verts]
cx, cy, mz = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, min(zs)
sx, sy, sz = T[0] / (max(xs) - min(xs)), T[1] / (max(ys) - min(ys)), T[2] / (max(zs) - mz)
for v in bm.verts:
    v.co.x = (v.co.x - cx) * sx; v.co.y = (v.co.y - cy) * sy; v.co.z = (v.co.z - mz) * sz
mesh = bpy.data.meshes.new("KalengSiramMesh")
bm.to_mesh(mesh); bm.free()
for p in mesh.polygons: p.use_smooth = False
obj = bpy.data.objects.new("KalengSiram", mesh)
bpy.context.collection.objects.link(obj)
obj.data.materials.append(gl.make_vcol_material())
tris = sum(len(p.vertices) - 2 for p in mesh.polygons)
assert tris <= 150, tris
bpy.ops.object.select_all(action="DESELECT"); obj.select_set(True)
bpy.context.view_layer.objects.active = obj
bpy.ops.export_scene.fbx(filepath=os.path.join(HERE, "graffiti-kaleng-siram.fbx"), use_selection=True, apply_scale_options="FBX_SCALE_ALL")
print("GRAFFITI_OK tris=%d size=%s" % (tris, [round(max(v.co[i] for v in mesh.vertices) - min(v.co[i] for v in mesh.vertices), 2) for i in range(3)]))

try:
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "VERTEX"
    sc.render.resolution_x = sc.render.resolution_y = 512
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam)
    cam.location = (3.2, -3.6, 2.6)
    cam.rotation_euler = (Vector((0, 0, 0.6)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam
    sc.render.filepath = os.path.join(HERE, "preview-graffiti-kaleng-siram.png")
    bpy.ops.render.render(write_still=True)
except Exception as e:
    print("preview failed", e)

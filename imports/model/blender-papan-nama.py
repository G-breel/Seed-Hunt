"""
Blender 5.x/4.x script: Papan Nama Lahan (Farm Sign) — Ronde 2 (Chibi Faceted Cartoon).
- Tiang kayu (#B07A4A) tinggi ±3 stud, agak bengkok/kartunis
- Papan krem (#FFF4DC) lebar ±3 stud, tinggi ±1 stud
- Tepi papan kayu, sudut ROUNDED
- Flat shading, origin di center bottom, <= 100 tri
- Export: imports/model/blender-papan-nama.fbx
"""

import math
import os
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler


def hex_rgba(h: str) -> tuple[float, float, float, float]:
    h = h.lstrip("#")
    vals = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in vals]
    return (lin[0], lin[1], lin[2], 1.0)


PALETTE = {
    "wood": hex_rgba("#B07A4A"),
    "cream": hex_rgba("#FFF4DC"),
}


def clear_scene() -> None:
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for mesh in list(bpy.data.meshes):
        if mesh.users == 0:
            bpy.data.meshes.remove(mesh)
    for mat in list(bpy.data.materials):
        if mat.users == 0:
            bpy.data.materials.remove(mat)


def make_material(name: str, rgba: tuple[float, float, float, float]) -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    if mat.node_tree is None:
        mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Roughness"].default_value = 0.88
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.05
    return mat


def add_limb(bm: bmesh.types.BMesh, p0: Vector, p1: Vector, r0: float, r1: float, segments: int, mat_index: int) -> None:
    delta = p1 - p0
    quat = Vector((0.0, 0.0, 1.0)).rotation_difference(delta.normalized())
    mat = Matrix.Translation((p0 + p1) * 0.5) @ quat.to_matrix().to_4x4()
    res = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=segments,
        radius1=r0, radius2=r1, depth=delta.length, matrix=mat,
    )
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = mat_index


def add_rounded_box(
    bm: bmesh.types.BMesh,
    center: Vector,
    size: tuple[float, float, float],
    bevel_offset: float,
    mat_index: int,
    rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> None:
    temp = bmesh.new()
    bmesh.ops.create_cube(temp, size=1.0, matrix=Matrix.Diagonal((size[0], size[1], size[2], 1.0)))
    bmesh.ops.bevel(temp, geom=list(temp.edges), offset=bevel_offset, segments=1, affect="EDGES")
    rot = Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    for v in temp.verts:
        v.co = (rot @ v.co) + center
    vmap = {v: bm.verts.new(v.co) for v in temp.verts}
    for f in temp.faces:
        nf = bm.faces.new([vmap[v] for v in f.verts])
        nf.material_index = mat_index
    temp.free()


def add_box(
    bm: bmesh.types.BMesh,
    center: Vector,
    size: tuple[float, float, float],
    mat_index: int,
    rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> None:
    rot = Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    mat = Matrix.Translation(center) @ rot @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
    res = bmesh.ops.create_cube(bm, size=1.0, matrix=mat)
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = mat_index


def finalize_and_export(obj: bpy.types.Object, out_dir: str, filename: str, max_tris: int) -> dict:
    for p in obj.data.polygons:
        p.use_smooth = False
    bpy.context.view_layer.update()
    xs = [v.co.x for v in obj.data.vertices]
    ys = [v.co.y for v in obj.data.vertices]
    zs = [v.co.z for v in obj.data.vertices]
    cx, cy, min_z = (min(xs) + max(xs)) * 0.5, (min(ys) + max(ys)) * 0.5, min(zs)
    for v in obj.data.vertices:
        v.co.x -= cx
        v.co.y -= cy
        v.co.z -= min_z

    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

    tris = sum(max(0, len(p.vertices) - 2) for p in obj.data.polygons)
    zs = [v.co.z for v in obj.data.vertices]
    xs = [v.co.x for v in obj.data.vertices]
    ys = [v.co.y for v in obj.data.vertices]
    assert tris <= max_tris, f"{obj.name} too many tris: {tris} > {max_tris}"
    assert abs(min(zs)) < 1e-4, f"{obj.name} origin not at bottom"

    out_path = os.path.join(out_dir, filename)
    bpy.ops.export_scene.fbx(filepath=out_path, use_selection=True, apply_scale_options="FBX_SCALE_ALL")
    info = {
        "file": filename,
        "tris": tris,
        "size": [round(max(xs) - min(xs), 2), round(max(ys) - min(ys), 2), round(max(zs), 2)],
    }
    print(f"{obj.name}: {tris} tris, size={info['size']} -> {out_path}")
    return info


def build(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("PapanNamaMesh")
    obj = bpy.data.objects.new("PapanNama", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("SignWood", PALETTE["wood"]))
    obj.data.materials.append(make_material("SignCream", PALETTE["cream"]))

    bm = bmesh.new()
    # Tiang kayu agak bengkok/kartunis (2 segmen 5-sisi = 32 tri)
    add_limb(bm, Vector((0.0, 0.0, 0.0)), Vector((-0.08, 0.0, 1.35)), 0.20, 0.17, segments=5, mat_index=0)
    add_limb(bm, Vector((-0.08, 0.0, 1.25)), Vector((0.05, 0.0, 2.70)), 0.17, 0.15, segments=5, mat_index=0)

    # Papan bingkai kayu rounded + sedikit miring lucu (44 tri)
    tilt = (0.0, math.radians(-3.5), 0.0)
    add_rounded_box(bm, Vector((0.05, -0.06, 2.45)), (3.05, 0.22, 1.15), bevel_offset=0.07, mat_index=0, rot_euler=tilt)
    # Permukaan papan krem di depan (12 tri; total 88 <= 100)
    add_box(bm, Vector((0.05, -0.15, 2.45)), (2.72, 0.08, 0.86), mat_index=1, rot_euler=tilt)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-papan-nama.fbx", max_tris=100)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

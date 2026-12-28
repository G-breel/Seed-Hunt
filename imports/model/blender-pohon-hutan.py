"""
Blender 5.x/4.x script: Set Pohon Hutan (3 variasi) — Ronde 2 (Chibi Faceted Cartoon).
- Variasi 1: Tinggi ±8 stud, batang (#3E2723), daun (#1B5E20), bentuk lebar, <= 400 tri
- Variasi 2: Tinggi ±10 stud, batang (#4E342E), daun ungu (#4A148C), bentuk ramping, <= 400 tri
- Variasi 3: Tinggi ±6 stud, batang (#5D4037), daun merah (#B71C1C), batang bengkok, <= 400 tri
Flat shading, warna cerah sRGB->linear tanpa PBR, origin center bottom.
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
    "trunk_1": hex_rgba("#3E2723"),
    "leaf_1": hex_rgba("#1B5E20"),
    "trunk_2": hex_rgba("#4E342E"),
    "leaf_2": hex_rgba("#4A148C"),
    "trunk_3": hex_rgba("#5D4037"),
    "leaf_3": hex_rgba("#B71C1C"),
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


def add_cone(bm: bmesh.types.BMesh, center: Vector, r1: float, r2: float, depth: float, segments: int, mat_index: int, rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0)) -> None:
    mat = Matrix.Translation(center) @ Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    res = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segments, radius1=r1, radius2=r2, depth=depth, matrix=mat)
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = mat_index


def add_icosphere(bm: bmesh.types.BMesh, center: Vector, scale: tuple[float, float, float], mat_index: int, rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0)) -> None:
    mat = Matrix.Translation(center) @ Euler(rot_euler, "XYZ").to_matrix().to_4x4() @ Matrix.Diagonal((scale[0], scale[1], scale[2], 1.0))
    res = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0, matrix=mat)
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = mat_index


def add_limb(bm: bmesh.types.BMesh, p0: Vector, p1: Vector, r0: float, r1: float, segments: int, mat_index: int) -> None:
    delta = p1 - p0
    quat = Vector((0.0, 0.0, 1.0)).rotation_difference(delta.normalized())
    mat = Matrix.Translation((p0 + p1) * 0.5) @ quat.to_matrix().to_4x4()
    res = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segments, radius1=r0, radius2=r1, depth=delta.length, matrix=mat)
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
    xs = [v.co.x for v in obj.data.vertices]
    ys = [v.co.y for v in obj.data.vertices]
    zs = [v.co.z for v in obj.data.vertices]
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


def build_tree_1(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("PohonHutan1Mesh")
    obj = bpy.data.objects.new("PohonHutan1", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("ForestTrunk1", PALETTE["trunk_1"]))
    obj.data.materials.append(make_material("ForestLeaf1", PALETTE["leaf_1"]))

    bm = bmesh.new()
    add_limb(bm, Vector((0.0, 0.0, 0.0)), Vector((0.08, 0.0, 3.7)), 0.78, 0.48, segments=6, mat_index=0)
    for i in range(3):
        ang = math.radians(i * 120.0 + 20.0)
        add_limb(bm, Vector((math.cos(ang) * 1.15, math.sin(ang) * 1.15, 0.0)), Vector((math.cos(ang) * 0.25, math.sin(ang) * 0.25, 1.15)), 0.28, 0.20, segments=4, mat_index=0)
    for p0, p1 in [
        (Vector((0.04, 0.0, 2.9)), Vector((-1.6, 0.6, 4.9))),
        (Vector((0.04, 0.0, 3.1)), Vector((1.7, -0.5, 5.1))),
        (Vector((0.04, 0.0, 3.3)), Vector((0.1, 1.4, 5.2))),
    ]:
        add_limb(bm, p0, p1, 0.30, 0.18, segments=5, mat_index=0)

    for pos, sc, rot in [
        (Vector((0.0, 0.0, 5.65)), (2.55, 2.45, 1.70), (0.0, 0.0, 0.2)),
        (Vector((-1.95, 0.65, 5.0)), (1.70, 1.60, 1.25), (0.1, -0.2, 0.5)),
        (Vector((2.05, -0.55, 5.1)), (1.75, 1.65, 1.28), (-0.1, 0.2, 0.8)),
        (Vector((0.15, 1.65, 5.3)), (1.60, 1.55, 1.20), (0.2, 0.1, 1.1)),
        (Vector((-0.35, -1.55, 5.1)), (1.60, 1.55, 1.20), (-0.2, 0.0, 0.4)),
        (Vector((0.0, 0.0, 6.75)), (1.70, 1.60, 1.20), (0.0, 0.1, 0.7)),
    ]:
        add_icosphere(bm, pos, sc, mat_index=1, rot_euler=rot)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-pohon-hutan-1.fbx", max_tris=400)


def build_tree_2(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("PohonHutan2Mesh")
    obj = bpy.data.objects.new("PohonHutan2", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("ForestTrunk2", PALETTE["trunk_2"]))
    obj.data.materials.append(make_material("ForestLeaf2", PALETTE["leaf_2"]))

    bm = bmesh.new()
    add_limb(bm, Vector((0.0, 0.0, 0.0)), Vector((0.0, 0.0, 6.2)), 0.52, 0.24, segments=6, mat_index=0)
    for i in range(3):
        ang = math.radians(i * 120.0 + 45.0)
        add_limb(bm, Vector((math.cos(ang) * 0.85, math.sin(ang) * 0.85, 0.0)), Vector((math.cos(ang) * 0.18, math.sin(ang) * 0.18, 0.9)), 0.20, 0.14, segments=4, mat_index=0)

    for cz, r1, r2, h, rot in [
        (3.8, 1.95, 0.65, 2.7, (0.04, -0.03, 0.15)),
        (5.4, 1.62, 0.52, 2.5, (-0.03, 0.04, 0.65)),
        (6.9, 1.30, 0.40, 2.3, (0.03, 0.02, 1.15)),
        (8.3, 0.98, 0.26, 2.0, (-0.04, -0.02, 1.65)),
        (9.35, 0.65, 0.04, 1.5, (0.02, 0.03, 2.15)),
    ]:
        add_cone(bm, Vector((0.0, 0.0, cz)), r1, r2, h, segments=7, mat_index=1, rot_euler=rot)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-pohon-hutan-2.fbx", max_tris=400)


def build_tree_3(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("PohonHutan3Mesh")
    obj = bpy.data.objects.new("PohonHutan3", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("ForestTrunk3", PALETTE["trunk_3"]))
    obj.data.materials.append(make_material("ForestLeaf3", PALETTE["leaf_3"]))

    bm = bmesh.new()
    pts = [
        Vector((0.0, 0.0, 0.0)),
        Vector((-0.55, 0.15, 1.4)),
        Vector((0.25, -0.20, 2.9)),
        Vector((1.05, 0.10, 4.3)),
    ]
    radii = [0.58, 0.46, 0.36, 0.24]
    for i in range(len(pts) - 1):
        d = (pts[i + 1] - pts[i]).normalized()
        p0 = pts[i] - (d * 0.10 if i > 0 else Vector((0, 0, 0)))
        p1 = pts[i + 1] + (d * 0.10 if i < len(pts) - 2 else Vector((0, 0, 0)))
        add_limb(bm, p0, p1, radii[i], radii[i + 1], segments=6, mat_index=0)

    add_limb(bm, pts[1], Vector((-1.45, -0.25, 3.2)), 0.30, 0.16, segments=5, mat_index=0)
    add_limb(bm, pts[2], Vector((0.15, 1.05, 4.1)), 0.24, 0.14, segments=5, mat_index=0)

    for pos, sc, rot in [
        (Vector((1.15, 0.10, 4.85)), (1.55, 1.40, 1.20), (0.1, 0.2, 0.3)),
        (Vector((0.55, -0.20, 5.15)), (1.20, 1.10, 0.95), (-0.1, 0.1, 0.8)),
        (Vector((-1.50, -0.25, 3.55)), (1.20, 1.15, 0.90), (0.2, -0.2, 0.4)),
        (Vector((0.15, 1.10, 4.45)), (1.10, 1.05, 0.85), (0.0, 0.15, 1.1)),
    ]:
        add_icosphere(bm, pos, sc, mat_index=1, rot_euler=rot)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-pohon-hutan-3.fbx", max_tris=400)


def build_all(out_dir: str) -> list[dict]:
    return [build_tree_1(out_dir), build_tree_2(out_dir), build_tree_3(out_dir)]


def main() -> None:
    build_all(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

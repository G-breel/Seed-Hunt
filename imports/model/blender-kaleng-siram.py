"""
Blender 5.x/4.x script: Kaleng Siram (Watering Can) — Ronde 2 (Chibi Faceted Cartoon).
- Hijau (#4CAF50), bentuk kartun gemuk, ±2 stud, corong panjang
- Flat shading, origin di center bottom, <= 150 tri
- Export: imports/model/blender-kaleng-siram.fbx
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
    "green": hex_rgba("#4CAF50"),
    "grass": hex_rgba("#7CC35A"),
    "gold": hex_rgba("#FFD23F"),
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
        bsdf.inputs["Roughness"].default_value = 0.86
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.06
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


def build(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("KalengSiramMesh")
    obj = bpy.data.objects.new("KalengSiram", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("CanGreen", PALETTE["green"]))
    obj.data.materials.append(make_material("CanRimGrass", PALETTE["grass"]))
    obj.data.materials.append(make_material("CanSpoutGold", PALETTE["gold"]))

    bm = bmesh.new()
    # Badan gemuk bulat (8-sisi = 28 tri) + bibir atas cembung (8-sisi = 28 tri)
    res_b = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=8,
        radius1=0.52, radius2=0.44, depth=0.88,
        matrix=Matrix.Translation((0.0, 0.0, 0.44)),
    )
    for v in res_b["verts"]:
        for f in v.link_faces:
            f.material_index = 0
    res_r = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=8,
        radius1=0.48, radius2=0.46, depth=0.14,
        matrix=Matrix.Translation((0.0, 0.0, 0.92)),
    )
    for v in res_r["verts"]:
        for f in v.link_faces:
            f.material_index = 1

    # Corong panjang mengarah ke depan (-Y) + kepala siram emas mekar (20 + 20 = 40 tri)
    add_limb(bm, Vector((0.0, -0.32, 0.34)), Vector((0.0, -1.25, 0.92)), 0.14, 0.08, segments=6, mat_index=0)
    add_limb(bm, Vector((0.0, -1.22, 0.90)), Vector((0.0, -1.42, 1.02)), 0.09, 0.22, segments=6, mat_index=2)

    # Gagang kartun melengkung besar di belakang/atas (3 segmen 5-sisi = 48 tri; total 144 <= 150)
    add_limb(bm, Vector((0.0, 0.40, 0.30)), Vector((0.0, 0.72, 0.78)), 0.08, 0.08, segments=5, mat_index=0)
    add_limb(bm, Vector((0.0, 0.72, 0.74)), Vector((0.0, 0.32, 1.18)), 0.08, 0.08, segments=5, mat_index=0)
    add_limb(bm, Vector((0.0, 0.36, 1.18)), Vector((0.0, -0.18, 0.94)), 0.08, 0.08, segments=5, mat_index=0)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-kaleng-siram.fbx", max_tris=150)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

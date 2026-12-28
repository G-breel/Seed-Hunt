"""
Blender 5.x/4.x script: Sprinkler — Ronde 2 (Chibi Faceted Cartoon).
- Tiang pendek (#808080) + kepala penyiram bulat + aksen daun/oranye kartun
- ±1.5 stud tinggi, flat shading, sudut tumpul, origin center bottom, <= 200 tri
- Export: imports/model/blender-sprinkler.fbx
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
    "metal": hex_rgba("#808080"),
    "orange": hex_rgba("#FF9A3C"),
    "leaf": hex_rgba("#4CAF50"),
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
        bsdf.inputs["Roughness"].default_value = 0.85
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.08
    return mat


def add_cone(
    bm: bmesh.types.BMesh,
    center: Vector,
    r1: float,
    r2: float,
    depth: float,
    segments: int,
    mat_index: int,
    rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> None:
    mat = Matrix.Translation(center) @ Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    res = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=segments,
        radius1=r1, radius2=r2, depth=depth, matrix=mat,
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
    mesh = bpy.data.meshes.new("SprinklerMesh")
    obj = bpy.data.objects.new("Sprinkler", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("SprinklerGrey", PALETTE["metal"]))
    obj.data.materials.append(make_material("SprinklerOrange", PALETTE["orange"]))
    obj.data.materials.append(make_material("SprinklerGreen", PALETTE["leaf"]))

    bm = bmesh.new()
    # Alas hijau bulat gemuk (8-sisi = 28 tri)
    add_cone(bm, Vector((0.0, 0.0, 0.11)), 0.48, 0.40, 0.22, segments=8, mat_index=2)
    # Tiang pendek abu (6-sisi = 20 tri)
    add_cone(bm, Vector((0.0, 0.0, 0.58)), 0.16, 0.14, 0.76, segments=6, mat_index=0)
    # Cincin leher oranye (6-sisi = 20 tri)
    add_cone(bm, Vector((0.0, 0.0, 0.96)), 0.24, 0.24, 0.14, segments=6, mat_index=1)
    # Kepala penyiram bulat (icosphere sub=1 = 20 tri)
    res_h = bmesh.ops.create_icosphere(
        bm, subdivisions=1, radius=1.0,
        matrix=Matrix.Translation((0.0, 0.0, 1.24)) @ Matrix.Diagonal((0.32, 0.32, 0.26, 1.0)),
    )
    for v in res_h["verts"]:
        for f in v.link_faces:
            f.material_index = 0
    # 4 nosel penyemprot miring oranye di sisi kepala (4 x 16 = 64 tri; total 152 <= 200)
    for i in range(4):
        ang = math.radians(i * 90.0 + 45.0)
        pos = Vector((math.cos(ang) * 0.34, math.sin(ang) * 0.34, 1.26))
        add_cone(bm, pos, 0.07, 0.11, 0.22, segments=5, mat_index=1, rot_euler=(0.0, math.radians(65), ang))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-sprinkler.fbx", max_tris=200)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

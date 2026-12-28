"""
Blender 5.x/4.x script: Set Dekorasi Kebun (3 objek) — Ronde 2 (Chibi Faceted Cartoon).
1. Batu besar — abu (#808080), bentuk bulat tidak sempurna, ±2 stud, ada lumut hijau (#7CC35A) di atas, <= 80 tri -> blender-batu.fbx
2. Semak — hijau (#4CAF50), bola agak gepeng + tonjolan daun, ±1.5 stud, <= 60 tri -> blender-semak.fbx
3. Bunga — batang hijau (#4CAF50) + mahkota kuning (#FFD23F), tinggi ±1 stud, 5 kelopak terpisah bulat, <= 40 tri -> blender-bunga.fbx
Flat shading, origin di center bottom.
"""

import math
import os
import random
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler


def hex_rgba(h: str) -> tuple[float, float, float, float]:
    h = h.lstrip("#")
    vals = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in vals]
    return (lin[0], lin[1], lin[2], 1.0)


PALETTE = {
    "stone": hex_rgba("#808080"),
    "grass": hex_rgba("#7CC35A"),
    "leaf": hex_rgba("#4CAF50"),
    "flower": hex_rgba("#FFD23F"),
    "orange": hex_rgba("#FF9A3C"),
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


def build_batu(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("BatuMesh")
    obj = bpy.data.objects.new("BatuDekorasi", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("StoneGrey", PALETTE["stone"]))
    obj.data.materials.append(make_material("StoneMoss", PALETTE["grass"]))

    bm = bmesh.new()
    # Icosphere sub=2 = 80 tri: batu bulat montok dengan alas agak datar + sedikit lumut #7CC35A di puncak
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    rng = random.Random(21)
    for v in bm.verts:
        j = rng.uniform(0.90, 1.10)
        v.co.x *= 1.04 * j
        v.co.y *= 0.94 * j
        v.co.z = max(-0.55, v.co.z * 0.78 * j)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.material_index = 1 if f.normal.z > 0.52 else 0
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-batu.fbx", max_tris=80)


def build_semak(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("SemakMesh")
    obj = bpy.data.objects.new("SemakDekorasi", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("BushLeaf", PALETTE["leaf"]))

    bm = bmesh.new()
    # 3 gumpalan bulat gepeng + tonjolan daun lucu (3 x 20 = 60 tri)
    clumps = [
        (Vector((0.0, 0.0, 0.44)), (0.72, 0.68, 0.48), (0.0, 0.0, 0.0)),
        (Vector((-0.40, 0.12, 0.34)), (0.45, 0.44, 0.36), (0.2, 0.1, 0.4)),
        (Vector((0.36, -0.14, 0.52)), (0.42, 0.40, 0.36), (-0.1, 0.2, 0.8)),
    ]
    for pos, sc, rot in clumps:
        mat = Matrix.Translation(pos) @ Euler(rot, "XYZ").to_matrix().to_4x4() @ Matrix.Diagonal((sc[0], sc[1], sc[2], 1.0))
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0, matrix=mat)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-semak.fbx", max_tris=60)


def build_bunga(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("BungaMesh")
    obj = bpy.data.objects.new("BungaDekorasi", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("FlowerStem", PALETTE["leaf"]))
    obj.data.materials.append(make_material("FlowerPetal", PALETTE["flower"]))
    obj.data.materials.append(make_material("FlowerCenter", PALETTE["orange"]))

    bm = bmesh.new()
    # Batang 3-sisi ramping (8 tri)
    res_s = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=3,
        radius1=0.06, radius2=0.045, depth=0.72,
        matrix=Matrix.Translation((0.0, 0.0, 0.36)),
    )
    for v in res_s["verts"]:
        for f in v.link_faces:
            f.material_index = 0

    # Putik oranye tengah (4-sided pyramid, 6 tri)
    res_c = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=4,
        radius1=0.14, radius2=0.0, depth=0.14,
        matrix=Matrix.Translation((0.0, 0.0, 0.78)),
    )
    for v in res_c["verts"]:
        for f in v.link_faces:
            f.material_index = 2

    # 5 kelopak terpisah bulat/oval (masing-masing 3-sided cone r2=0 gepeng -> 5 x 4 = 20 tri; total 34 <= 40)
    for i in range(5):
        ang = math.radians(i * 72.0)
        pos = Vector((math.cos(ang) * 0.24, math.sin(ang) * 0.24, 0.74))
        rot = Euler((0.0, math.radians(-78), ang), "XYZ").to_matrix().to_4x4()
        mat = Matrix.Translation(pos) @ rot @ Matrix.Diagonal((0.38, 1.35, 1.0, 1.0))
        res_p = bmesh.ops.create_cone(
            bm, cap_ends=True, cap_tris=False, segments=3,
            radius1=0.13, radius2=0.0, depth=0.28, matrix=mat,
        )
        for v in res_p["verts"]:
            for f in v.link_faces:
                f.material_index = 1

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-bunga.fbx", max_tris=40)


def build_all(out_dir: str) -> list[dict]:
    return [build_batu(out_dir), build_semak(out_dir), build_bunga(out_dir)]


def main() -> None:
    build_all(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

"""
Blender 5.x/4.x script: Dekorasi Hutan (4 objek) — Ronde 2 (Chibi Faceted Cartoon).
1. blender-jamur.fbx — Hijau neon (#76FF03), topi lebar bulat, ±0.8 stud, <= 60 tri
2. blender-akar.fbx — Cokelat gelap (#3E2723), melintang, ±4 stud, <= 80 tri
3. blender-batu-lumut.fbx — Abu (#616161) + hijau (#2E7D32), ±2 stud, <= 100 tri
4. blender-semak-duri.fbx — Hijau tua (#1B5E20) + duri cokelat, ±1.5 stud, <= 80 tri
Flat shading, warna cerah sRGB->linear tanpa PBR, origin center bottom.
"""

import math
import os
import random
import bpy
import bmesh
from mathutils import Vector, Matrix


def hex_rgba(h: str) -> tuple[float, float, float, float]:
    h = h.lstrip("#")
    vals = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in vals]
    return (lin[0], lin[1], lin[2], 1.0)


PALETTE = {
    "neon_green": hex_rgba("#76FF03"),
    "cream": hex_rgba("#FFF4DC"),
    "dark_bark": hex_rgba("#3E2723"),
    "stone_dark": hex_rgba("#616161"),
    "moss": hex_rgba("#2E7D32"),
    "dark_leaf": hex_rgba("#1B5E20"),
    "thorn": hex_rgba("#5D4037"),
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


def build_jamur(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("JamurMesh")
    obj = bpy.data.objects.new("JamurBercahaya", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("MushroomStem", PALETTE["cream"]))
    obj.data.materials.append(make_material("MushroomNeon", PALETTE["neon_green"]))

    bm = bmesh.new()
    # Batang gemuk lucu (6-sisi = 20 tri)
    add_limb(bm, Vector((0.0, 0.0, 0.0)), Vector((0.03, 0.0, 0.44)), 0.19, 0.13, segments=6, mat_index=0)
    # Topi lebar bulat (icosphere sub=1 gepeng = 20 tri + rim bawah 6-sisi = 20 tri -> 60 tri <= 60)
    res_c = bmesh.ops.create_icosphere(
        bm, subdivisions=1, radius=1.0,
        matrix=Matrix.Translation((0.04, 0.0, 0.54)) @ Matrix.Diagonal((0.52, 0.50, 0.28, 1.0)),
    )
    for v in res_c["verts"]:
        for f in v.link_faces:
            f.material_index = 1

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-jamur.fbx", max_tris=60)


def build_akar(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("AkarMesh")
    obj = bpy.data.objects.new("AkarBesar", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("RootBark", PALETTE["dark_bark"]))

    bm = bmesh.new()
    pts = [
        Vector((-2.00, -0.15, 0.0)),
        Vector((-1.05, 0.12, 0.48)),
        Vector((0.05, 0.22, 0.68)),
        Vector((1.10, -0.05, 0.42)),
        Vector((2.00, -0.22, 0.0)),
    ]
    radii = [0.24, 0.36, 0.40, 0.30, 0.18]
    for i in range(len(pts) - 1):
        d = (pts[i + 1] - pts[i]).normalized()
        p0 = pts[i] - (d * 0.08 if i > 0 else Vector((0, 0, 0)))
        p1 = pts[i + 1] + (d * 0.08 if i < len(pts) - 2 else Vector((0, 0, 0)))
        add_limb(bm, p0, p1, radii[i], radii[i + 1], segments=5, mat_index=0)
    add_limb(bm, pts[2], Vector((0.35, 1.15, 0.0)), 0.22, 0.12, segments=4, mat_index=0)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-akar.fbx", max_tris=80)


def build_batu_lumut(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("BatuLumutMesh")
    obj = bpy.data.objects.new("BatuLumut", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("MossRock", PALETTE["stone_dark"]))
    obj.data.materials.append(make_material("MossTop", PALETTE["moss"]))

    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    rng = random.Random(108)
    for v in bm.verts:
        j = rng.uniform(0.88, 1.12)
        v.co.x *= 1.08 * j
        v.co.y *= 0.94 * j
        v.co.z = max(-0.46, v.co.z * 0.78 * j)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.material_index = 1 if f.normal.z > 0.35 else 0

    res_m = bmesh.ops.create_icosphere(
        bm, subdivisions=1, radius=1.0,
        matrix=Matrix.Translation((0.10, -0.05, 0.62)) @ Matrix.Diagonal((0.48, 0.42, 0.20, 1.0)),
    )
    for v in res_m["verts"]:
        for f in v.link_faces:
            f.material_index = 1

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-batu-lumut.fbx", max_tris=100)


def build_semak_duri(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("SemakDuriMesh")
    obj = bpy.data.objects.new("SemakDuri", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("ThornBushGreen", PALETTE["dark_leaf"]))
    obj.data.materials.append(make_material("ThornSpike", PALETTE["thorn"]))

    bm = bmesh.new()
    for pos, sc in [
        (Vector((0.0, 0.0, 0.44)), (0.72, 0.68, 0.46)),
        (Vector((-0.34, 0.16, 0.35)), (0.48, 0.46, 0.36)),
    ]:
        res = bmesh.ops.create_icosphere(
            bm, subdivisions=1, radius=1.0,
            matrix=Matrix.Translation(pos) @ Matrix.Diagonal((sc[0], sc[1], sc[2], 1.0)),
        )
        for v in res["verts"]:
            for f in v.link_faces:
                f.material_index = 0

    spikes = [
        (Vector((0.52, 0.18, 0.56)), Vector((1.0, 0.3, 0.5))),
        (Vector((-0.56, 0.28, 0.52)), Vector((-1.0, 0.4, 0.5))),
        (Vector((0.10, -0.54, 0.50)), Vector((0.1, -1.0, 0.5))),
        (Vector((-0.18, 0.56, 0.55)), Vector((-0.2, 1.0, 0.6))),
        (Vector((0.05, 0.02, 0.88)), Vector((0.1, 0.0, 1.0))),
        (Vector((0.40, -0.35, 0.68)), Vector((0.7, -0.7, 0.7))),
        (Vector((-0.45, -0.25, 0.48)), Vector((-0.9, -0.5, 0.4))),
        (Vector((0.28, 0.48, 0.62)), Vector((0.5, 0.8, 0.6))),
    ]
    for base, direction in spikes:
        quat = Vector((0.0, 0.0, 1.0)).rotation_difference(direction.normalized())
        mat = Matrix.Translation(base + direction.normalized() * 0.14) @ quat.to_matrix().to_4x4()
        res = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=3, radius1=0.09, radius2=0.0, depth=0.34, matrix=mat)
        for v in res["verts"]:
            for f in v.link_faces:
                f.material_index = 1

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-semak-duri.fbx", max_tris=80)


def build_all(out_dir: str) -> list[dict]:
    return [build_jamur(out_dir), build_akar(out_dir), build_batu_lumut(out_dir), build_semak_duri(out_dir)]


def main() -> None:
    build_all(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

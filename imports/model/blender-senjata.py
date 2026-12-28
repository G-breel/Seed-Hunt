"""
Blender 5.x/4.x script: Senjata Kartun (3 tipe + 1 perangkap) — Ronde 2 (Chibi Faceted Cartoon).
Kartun gemuk & sudut tumpul, rating 9+ (tanpa darah/gore).
1. blender-pedang.fbx — Kayu (#B07A4A) + guard abu (#9E9E9E), ±3 stud, <= 100 tri
2. blender-palu.fbx — Kepala batu (#808080) + gagang kayu (#B07A4A), ±2.5 stud, <= 120 tri
3. blender-tongkat.fbx — Kayu gelap (#5D4037) + kristal biru (#42A5F5), ±3.5 stud, <= 100 tri
4. blender-perangkap.fbx — Rangka kayu (#B07A4A) + tali krem (#FFF4DC), ±2 stud, <= 150 tri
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
    "wood": hex_rgba("#B07A4A"),
    "dark_wood": hex_rgba("#5D4037"),
    "guard": hex_rgba("#9E9E9E"),
    "stone": hex_rgba("#808080"),
    "crystal": hex_rgba("#42A5F5"),
    "rope": hex_rgba("#FFF4DC"),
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


def add_rounded_box(bm: bmesh.types.BMesh, center: Vector, size: tuple[float, float, float], bevel_offset: float, mat_index: int) -> None:
    temp = bmesh.new()
    bmesh.ops.create_cube(temp, size=1.0, matrix=Matrix.Diagonal((size[0], size[1], size[2], 1.0)))
    bmesh.ops.bevel(temp, geom=list(temp.edges), offset=bevel_offset, segments=1, affect="EDGES")
    for v in temp.verts:
        v.co += center
    vmap = {v: bm.verts.new(v.co) for v in temp.verts}
    for f in temp.faces:
        nf = bm.faces.new([vmap[v] for v in f.verts])
        nf.material_index = mat_index
    temp.free()


def add_cone(bm: bmesh.types.BMesh, center: Vector, r1: float, r2: float, depth: float, segments: int, mat_index: int, rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0)) -> None:
    mat = Matrix.Translation(center) @ Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    res = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segments, radius1=r1, radius2=r2, depth=depth, matrix=mat)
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


def build_pedang(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("PedangKayuMesh")
    obj = bpy.data.objects.new("PedangKayu", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("SwordWood", PALETTE["wood"]))
    obj.data.materials.append(make_material("SwordGuard", PALETTE["guard"]))

    bm = bmesh.new()
    # Pommel bulat gemuk (6-sisi double = 16 tri) + gagang (12 tri) -> total 96 <= 100
    add_cone(bm, Vector((0.0, 0.0, 0.12)), 0.15, 0.11, 0.24, segments=5, mat_index=1)
    add_cone(bm, Vector((0.0, 0.0, 0.48)), 0.10, 0.11, 0.56, segments=4, mat_index=0)
    # Crossguard rounded (44 tri)
    add_rounded_box(bm, Vector((0.0, 0.0, 0.82)), (1.12, 0.28, 0.22), bevel_offset=0.06, mat_index=1)

    # Bilah kartun gemuk & ujung tumpul (2 x 4-sisi -> 12 + 6 = 18 tri? Total 20+16+44+20 = 100 <= 100)
    mat_b = Matrix.Translation((0.0, 0.0, 1.78)) @ Matrix.Diagonal((1.0, 0.34, 1.0, 1.0))
    res_b = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=4, radius1=0.28, radius2=0.34, depth=1.74, matrix=mat_b)
    for v in res_b["verts"]:
        for f in v.link_faces:
            f.material_index = 0
    mat_t = Matrix.Translation((0.0, 0.0, 2.81)) @ Matrix.Diagonal((1.0, 0.34, 1.0, 1.0))
    res_t = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=4, radius1=0.34, radius2=0.10, depth=0.32, matrix=mat_t)
    for v in res_t["verts"]:
        for f in v.link_faces:
            f.material_index = 0

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-pedang.fbx", max_tris=100)


def build_palu(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("PaluBatuMesh")
    obj = bpy.data.objects.new("PaluBatu", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("HammerStone", PALETTE["stone"]))
    obj.data.materials.append(make_material("HammerWood", PALETTE["wood"]))

    bm = bmesh.new()
    # Pommel bulat (20 tri) + gagang gemuk (20 tri)
    res_p = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=0.15, matrix=Matrix.Translation((0.0, 0.0, 0.15)))
    for v in res_p["verts"]:
        for f in v.link_faces:
            f.material_index = 0
    add_cone(bm, Vector((0.0, 0.0, 1.02)), 0.11, 0.13, 1.68, segments=6, mat_index=1)
    # Kepala palu batu rounded kartun gemuk (44 tri) + 2 tutup sisi tumpul (2 x 16 = 32 tri; total 116 <= 120)
    add_rounded_box(bm, Vector((0.0, 0.0, 2.02)), (1.36, 0.92, 0.90), bevel_offset=0.14, mat_index=0)
    for sx in (-1.0, 1.0):
        add_cone(bm, Vector((sx * 0.72, 0.0, 2.02)), 0.40, 0.34, 0.16, segments=5, mat_index=0, rot_euler=(0.0, sx * math.radians(90), 0.0))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-palu.fbx", max_tris=120)


def build_tongkat(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("TongkatKristalMesh")
    obj = bpy.data.objects.new("TongkatKristal", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("StaffDarkWood", PALETTE["dark_wood"]))
    obj.data.materials.append(make_material("StaffCrystal", PALETTE["crystal"]))

    bm = bmesh.new()
    add_limb(bm, Vector((0.0, 0.0, 0.0)), Vector((0.0, 0.0, 1.80)), 0.10, 0.12, segments=5, mat_index=0)
    add_limb(bm, Vector((0.0, 0.0, 1.75)), Vector((0.06, 0.0, 2.75)), 0.12, 0.14, segments=5, mat_index=0)
    for i in range(3):
        ang = math.radians(i * 120.0)
        add_limb(bm, Vector((0.06, 0.0, 2.72)), Vector((0.06 + math.cos(ang) * 0.25, math.sin(ang) * 0.25, 3.12)), 0.07, 0.03, segments=4, mat_index=0)
    # Kristal biru (#42A5F5) gemuk tumpul
    add_cone(bm, Vector((0.06, 0.0, 3.28)), 0.24, 0.03, 0.42, segments=5, mat_index=1)
    add_cone(bm, Vector((0.06, 0.0, 2.95)), 0.24, 0.03, 0.24, segments=5, mat_index=1, rot_euler=(math.pi, 0.0, 0.0))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-tongkat.fbx", max_tris=100)


def build_perangkap(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("PerangkapMesh")
    obj = bpy.data.objects.new("Perangkap", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("TrapWood", PALETTE["wood"]))
    obj.data.materials.append(make_material("TrapRope", PALETTE["rope"]))

    bm = bmesh.new()
    # 4 balok rangka bulat 5-sisi (4 x 16 = 64 tri)
    add_limb(bm, Vector((-0.94, -0.88, 0.11)), Vector((0.94, -0.88, 0.11)), 0.11, 0.11, segments=5, mat_index=0)
    add_limb(bm, Vector((-0.94, 0.88, 0.11)), Vector((0.94, 0.88, 0.11)), 0.11, 0.11, segments=5, mat_index=0)
    add_limb(bm, Vector((-0.88, -0.94, 0.11)), Vector((-0.88, 0.94, 0.11)), 0.11, 0.11, segments=5, mat_index=0)
    add_limb(bm, Vector((0.88, -0.94, 0.11)), Vector((0.88, 0.94, 0.11)), 0.11, 0.11, segments=5, mat_index=0)
    # 4 pasak di sudut (4 x 4 = 16 tri; total 140 <= 150)
    for sx in (-0.88, 0.88):
        for sy in (-0.88, 0.88):
            add_cone(bm, Vector((sx, sy, 0.22)), 0.13, 0.0, 0.42, segments=3, mat_index=0)

    # Tali krem menyilang + cincin jerat (2 x 12 + 4 x 8? Use 4-sided limbs? 4 x 8? No, boxes 4 x 12 = 48 -> 64+24+24+32 = 144? Let's use 2 diagonal boxes (24) + 3-bar triangle snare (3 x 12 = 36 -> 64+24+24+36 = 148 <= 150!))
    for ang_deg in (45.0, -45.0):
        mat = Matrix.Translation((0.0, 0.0, 0.16)) @ Matrix.Rotation(math.radians(ang_deg), 4, "Z") @ Matrix.Diagonal((2.15, 0.08, 0.08, 1.0))
        res = bmesh.ops.create_cube(bm, size=1.0, matrix=mat)
        for v in res["verts"]:
            for f in v.link_faces:
                f.material_index = 1
    for i in range(3):
        a = math.radians(i * 120.0)
        mat = Matrix.Translation((math.cos(a) * 0.26, math.sin(a) * 0.26, 0.20)) @ Matrix.Rotation(a + math.pi * 0.5, 4, "Z") @ Matrix.Diagonal((0.68, 0.08, 0.08, 1.0))
        res = bmesh.ops.create_cube(bm, size=1.0, matrix=mat)
        for v in res["verts"]:
            for f in v.link_faces:
                f.material_index = 1

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-perangkap.fbx", max_tris=150)


def build_all(out_dir: str) -> list[dict]:
    return [build_pedang(out_dir), build_palu(out_dir), build_tongkat(out_dir), build_perangkap(out_dir)]


def main() -> None:
    build_all(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

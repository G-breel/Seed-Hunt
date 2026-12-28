"""
Blender 5.x/4.x script: Kios Toko Bibit (Seed Shop) — Ronde 2 (Chibi Faceted Cartoon).
- Lebar ±8, tinggi ±5, dalam ±4 stud
- Rangka kayu (#B07A4A) dengan 4 tiang bulat
- Atap hijau tua (#2E7D32) melengkung
- Counter di depan, rak 3 tingkat di belakang
- Papan nama krem (#FFF4DC) di atas
- Flat shading, sudut tumpul, origin center bottom, <= 800 tri
- Export: imports/model/blender-kios.fbx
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
    "roof_green": hex_rgba("#2E7D32"),
    "cream": hex_rgba("#FFF4DC"),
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


def add_icosphere(bm: bmesh.types.BMesh, center: Vector, scale: tuple[float, float, float], mat_index: int) -> None:
    mat = Matrix.Translation(center) @ Matrix.Diagonal((scale[0], scale[1], scale[2], 1.0))
    res = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0, matrix=mat)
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
    mesh = bpy.data.meshes.new("KiosBibitMesh")
    obj = bpy.data.objects.new("KiosTokoBibit", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("ShopWood", PALETTE["wood"]))
    obj.data.materials.append(make_material("ShopRoofGreen", PALETTE["roof_green"]))
    obj.data.materials.append(make_material("ShopCream", PALETTE["cream"]))
    obj.data.materials.append(make_material("ShopOrange", PALETTE["orange"]))
    obj.data.materials.append(make_material("ShopLeaf", PALETTE["leaf"]))

    bm = bmesh.new()

    # 1. Lantai kayu rounded (44 tri)
    add_rounded_box(bm, Vector((0.0, 0.0, 0.16)), (7.80, 3.90, 0.32), bevel_offset=0.08, mat_index=0)

    # 2. 4 tiang sudut bulat (6-sisi, 4 x 20 = 80 tri)
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            add_limb(bm, Vector((sx * 3.55, sy * 1.65, 0.28)), Vector((sx * 3.48, sy * 1.58, 3.55)), 0.24, 0.20, segments=6, mat_index=0)

    # 3. Counter depan rounded + papan krem depan (44 + 44 + 12 = 100 tri)
    add_rounded_box(bm, Vector((0.0, -1.35, 0.85)), (6.90, 0.90, 1.08), bevel_offset=0.06, mat_index=0)
    add_rounded_box(bm, Vector((0.0, -1.35, 1.44)), (7.30, 1.25, 0.22), bevel_offset=0.06, mat_index=0)
    add_box(bm, Vector((0.0, -1.78, 0.85)), (5.20, 0.10, 0.72), mat_index=2)

    # 4. Dinding belakang & rak 3 tingkat di belakang (44 + 3 x 12 + 2 x 12 = 104 tri)
    add_rounded_box(bm, Vector((0.0, 1.68, 1.85)), (6.80, 0.22, 2.95), bevel_offset=0.05, mat_index=0)
    for sz in (1.05, 1.85, 2.65):
        add_box(bm, Vector((0.0, 1.32, sz)), (5.90, 0.56, 0.14), mat_index=0)
    for sx in (-2.75, 2.75):
        add_box(bm, Vector((sx, 1.32, 1.85)), (0.18, 0.56, 2.00), mat_index=0)

    # Pot/kantong bibit bulat warna-warni di rak (6 icosphere = 120 tri)
    props = [
        (-1.8, 1.32, 1.30, 3), (0.0, 1.32, 1.30, 4), (1.8, 1.32, 1.30, 3),
        (-1.4, 1.32, 2.10, 4), (0.4, 1.32, 2.10, 2), (2.0, 1.32, 2.10, 4),
    ]
    for px, py, pz, mi in props:
        add_icosphere(bm, Vector((px, py, pz)), (0.24, 0.22, 0.24), mat_index=mi)

    # 5. Atap hijau tua melengkung (4 panel miring cembung + ridge bulat = 48 + 20 = 68 tri)
    add_box(bm, Vector((0.0, -0.92, 4.18)), (8.30, 1.75, 0.22), mat_index=1, rot_euler=(math.radians(28), 0.0, 0.0))
    add_box(bm, Vector((0.0, -1.98, 3.60)), (8.30, 0.90, 0.22), mat_index=1, rot_euler=(math.radians(46), 0.0, 0.0))
    add_box(bm, Vector((0.0, 0.92, 4.18)), (8.30, 1.75, 0.22), mat_index=1, rot_euler=(math.radians(-28), 0.0, 0.0))
    add_box(bm, Vector((0.0, 1.98, 3.60)), (8.30, 0.90, 0.22), mat_index=1, rot_euler=(math.radians(-46), 0.0, 0.0))
    add_limb(bm, Vector((-4.20, 0.0, 4.68)), Vector((4.20, 0.0, 4.68)), 0.20, 0.20, segments=6, mat_index=1)

    # Scallop lucu di tepi depan atap (6 x 12 = 72 tri)
    for ix in range(6):
        cx = -3.30 + ix * 1.32
        mi = 2 if ix % 2 == 0 else 1
        add_box(bm, Vector((cx, -2.35, 3.24)), (1.16, 0.16, 0.24), mat_index=mi)

    # 6. Papan nama krem rounded di atas depan (44 + 12 = 56 tri; total ~644 <= 800)
    add_rounded_box(bm, Vector((0.0, -1.85, 3.92)), (4.20, 0.22, 1.05), bevel_offset=0.06, mat_index=0)
    add_box(bm, Vector((0.0, -1.93, 3.92)), (3.85, 0.10, 0.78), mat_index=2)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-kios.fbx", max_tris=800)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

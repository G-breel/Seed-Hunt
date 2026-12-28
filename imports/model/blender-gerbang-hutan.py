"""
Blender 5.x/4.x script: Gerbang Hutan (Locked Gate) — Ronde 2 (Chibi Faceted Cartoon).
- Lebar ±8, tinggi ±6 stud
- Rangka kayu gelap (#5D4037) dengan palang silang
- Rantai + gembok di tengah (abu metalik #808080)
- Tanaman merambat hijau tua (#2E7D32) di sisi-sisi
- Kesan misterius tapi tetap KARTUN, flat shading, sudut tumpul, <= 500 tri
- Export: imports/model/blender-gerbang-hutan.fbx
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
    "dark_wood": hex_rgba("#5D4037"),
    "wood": hex_rgba("#B07A4A"),
    "metal": hex_rgba("#808080"),
    "vine": hex_rgba("#2E7D32"),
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
            bsdf.inputs["Specular IOR Level"].default_value = 0.08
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
    mesh = bpy.data.meshes.new("GerbangHutanMesh")
    obj = bpy.data.objects.new("GerbangHutan", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("GateDarkWood", PALETTE["dark_wood"]))
    obj.data.materials.append(make_material("GateWood", PALETTE["wood"]))
    obj.data.materials.append(make_material("GateMetal", PALETTE["metal"]))
    obj.data.materials.append(make_material("GateVine", PALETTE["vine"]))

    bm = bmesh.new()

    # 1. Dua pilar bulat gemuk + alas batu tumpul + balok lengkung atas
    for sx in (-1.0, 1.0):
        add_box(bm, Vector((sx * 3.55, 0.0, 0.30)), (1.10, 1.10, 0.60), mat_index=2)
        add_limb(bm, Vector((sx * 3.55, 0.0, 0.55)), Vector((sx * 3.45, 0.0, 5.45)), 0.48, 0.40, segments=6, mat_index=0)
    # Balok atas melengkung (3 segmen)
    add_box(bm, Vector((0.0, 0.0, 5.72)), (4.20, 0.92, 0.68), mat_index=0)
    for sx in (-1.0, 1.0):
        add_box(bm, Vector((sx * 2.85, 0.0, 5.48)), (2.25, 0.86, 0.62), mat_index=0, rot_euler=(0.0, sx * math.radians(11), 0.0))

    # 2. Dua daun pintu kayu dengan palang silang
    for sx in (-1.0, 1.0):
        cx = sx * 1.55
        add_box(bm, Vector((cx, 0.0, 4.55)), (2.95, 0.28, 0.34), mat_index=0)
        add_box(bm, Vector((cx, 0.0, 0.55)), (2.95, 0.28, 0.34), mat_index=0)
        add_box(bm, Vector((cx - 1.25, 0.0, 2.55)), (0.30, 0.28, 4.00), mat_index=0)
        add_box(bm, Vector((cx + 1.25, 0.0, 2.55)), (0.30, 0.28, 4.00), mat_index=0)
        add_box(bm, Vector((cx, 0.0, 2.55)), (0.28, 0.22, 4.35), mat_index=0, rot_euler=(0.0, math.radians(33), 0.0))
        add_box(bm, Vector((cx, 0.0, 2.55)), (0.28, 0.22, 4.35), mat_index=0, rot_euler=(0.0, -math.radians(33), 0.0))

    # 3. Rantai chunkier (5 mata rantai) + gembok rounded di tengah
    for ix in range(-2, 3):
        rot_x = math.radians(25 if ix % 2 == 0 else -25)
        add_box(bm, Vector((ix * 0.62, -0.24, 2.55)), (0.56, 0.16, 0.22), mat_index=2, rot_euler=(rot_x, 0.0, 0.0))
    add_rounded_box(bm, Vector((0.0, -0.34, 2.22)), (0.86, 0.32, 0.78), bevel_offset=0.08, mat_index=2)
    add_box(bm, Vector((0.0, -0.34, 2.74)), (0.48, 0.18, 0.38), mat_index=2)
    add_box(bm, Vector((0.0, -0.50, 2.20)), (0.22, 0.06, 0.30), mat_index=1)

    # 4. Tanaman merambat kartun bulat di kedua pilar (4 icosphere = 80 tri; total <= 500)
    vines = [
        (Vector((-3.55, -0.44, 1.50)), (0.38, 0.28, 0.52)),
        (Vector((-3.50, -0.40, 4.10)), (0.40, 0.30, 0.52)),
        (Vector((3.55, -0.44, 1.80)), (0.38, 0.28, 0.52)),
        (Vector((3.50, -0.40, 4.40)), (0.40, 0.30, 0.52)),
    ]
    for vp, vs in vines:
        add_icosphere(bm, vp, vs, mat_index=3)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-gerbang-hutan.fbx", max_tris=500)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

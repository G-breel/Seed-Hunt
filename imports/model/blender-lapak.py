"""
Blender 5.x/4.x script: Lapak Jual (Selling Stall) — Ronde 2 (Chibi Faceted Cartoon).
- Lebar ±6, tinggi ±4, dalam ±3 stud
- Meja kayu (#B07A4A) dengan 4 kaki agak bengkok
- Atap segitiga merah tua (#C0392B) agak melengkung
- Papan depan krem (#FFF4DC) untuk tulisan
- Flat shading, sudut tumpul, origin center bottom, <= 500 tri
- Export: imports/model/blender-lapak.fbx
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
    "roof_red": hex_rgba("#C0392B"),
    "cream": hex_rgba("#FFF4DC"),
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
    mesh = bpy.data.meshes.new("LapakJualMesh")
    obj = bpy.data.objects.new("LapakJual", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("StallWood", PALETTE["wood"]))
    obj.data.materials.append(make_material("StallRoofRed", PALETTE["roof_red"]))
    obj.data.materials.append(make_material("StallCream", PALETTE["cream"]))
    obj.data.materials.append(make_material("StallGold", PALETTE["gold"]))

    bm = bmesh.new()

    # 1. 4 kaki meja agak bengkok/kartunis (2 segmen 5-sisi per kaki -> 4 x 32 = 128 tri)
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            p0 = Vector((sx * 2.65, sy * 1.15, 0.0))
            p1 = Vector((sx * 2.40, sy * 1.02, 0.68))
            p2 = Vector((sx * 2.52, sy * 1.08, 1.32))
            add_limb(bm, p0, p1, 0.22, 0.18, segments=5, mat_index=0)
            add_limb(bm, p1 - Vector((0, 0, 0.05)), p2, 0.18, 0.21, segments=5, mat_index=0)

    # 2. Meja kayu rounded (44 tri)
    add_rounded_box(bm, Vector((0.0, 0.0, 1.38)), (5.60, 2.70, 0.28), bevel_offset=0.07, mat_index=0)

    # 3. 2 tiang penyangga atap bulat ramping di sisi kiri/kanan (2 x 20 = 40 tri)
    for sx in (-1.0, 1.0):
        add_limb(bm, Vector((sx * 2.50, 0.25, 1.48)), Vector((sx * 2.42, 0.10, 3.15)), 0.16, 0.14, segments=6, mat_index=0)

    # 4. Atap segitiga merah tua agak melengkung (4 panel miring cembung + ridge bulat = 5 x 12 = 60 tri)
    # Kiri & kanan sisi atap dibuat melengkung ke bawah
    add_box(bm, Vector((0.0, -0.78, 3.36)), (6.10, 1.32, 0.18), mat_index=1, rot_euler=(math.radians(34), 0.0, 0.0))
    add_box(bm, Vector((0.0, -1.52, 2.86)), (6.10, 0.72, 0.18), mat_index=1, rot_euler=(math.radians(50), 0.0, 0.0))
    add_box(bm, Vector((0.0, 0.78, 3.36)), (6.10, 1.32, 0.18), mat_index=1, rot_euler=(math.radians(-34), 0.0, 0.0))
    add_box(bm, Vector((0.0, 1.52, 2.86)), (6.10, 0.72, 0.18), mat_index=1, rot_euler=(math.radians(-50), 0.0, 0.0))
    # Bubungan bulat atas
    add_limb(bm, Vector((-3.10, 0.0, 3.82)), Vector((3.10, 0.0, 3.82)), 0.16, 0.16, segments=6, mat_index=1)

    # Scallop lucu di tepi depan atap (5 bantal bulat krem/merah -> 5 x 12 = 60 tri)
    for ix in range(-2, 3):
        mat_idx = 2 if ix % 2 == 0 else 1
        add_box(bm, Vector((ix * 1.18, -1.80, 2.54)), (1.05, 0.16, 0.22), mat_index=mat_idx)

    # 5. Papan depan krem rounded untuk tulisan "JUAL" (44 + 12 = 56 tri)
    add_rounded_box(bm, Vector((0.0, -1.32, 0.90)), (3.40, 0.18, 0.90), bevel_offset=0.05, mat_index=0)
    add_box(bm, Vector((0.0, -1.38, 0.90)), (3.10, 0.10, 0.68), mat_index=2)

    # 6. Peti buah mini di atas meja sebagai aksen (12 + 12 = 24 tri)
    add_box(bm, Vector((-1.65, -0.25, 1.66)), (1.05, 0.75, 0.30), mat_index=0)
    add_box(bm, Vector((1.75, -0.20, 1.64)), (0.52, 0.52, 0.26), mat_index=3)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-lapak.fbx", max_tris=500)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

"""
Blender 5.x/4.x script: Petak Spesial (Competition Plot) — Ronde 2 (Chibi Faceted Cartoon).
- 4x4x0.4 stud, tanah (#6B4423) + ring emas (#FFD700) di tepi
- Sedikit lebih tinggi, ada efek kilau lewat warna terang (#FFEB3B)
- Flat shading, sudut tumpul, origin di center bottom, <= 250 tri
- Export: imports/model/blender-petak-spesial.fbx
"""

import os
import bpy
import bmesh
from mathutils import Vector, Matrix


def hex_rgba(h: str) -> tuple[float, float, float, float]:
    h = h.lstrip("#")
    vals = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in vals]
    return (lin[0], lin[1], lin[2], 1.0)


PALETTE = {
    "soil": hex_rgba("#6B4423"),
    "soil_dark": hex_rgba("#52341A"),
    "gold": hex_rgba("#FFD700"),
    "sparkle": hex_rgba("#FFEB3B"),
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
        bsdf.inputs["Roughness"].default_value = 0.82
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.12
    return mat


def add_rounded_box(
    bm: bmesh.types.BMesh,
    center: Vector,
    size: tuple[float, float, float],
    bevel_offset: float,
    mat_index: int,
) -> None:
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


def add_box(bm: bmesh.types.BMesh, center: Vector, size: tuple[float, float, float], mat_index: int) -> None:
    mat = Matrix.Translation(center) @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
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
    mesh = bpy.data.meshes.new("PetakSpesialMesh")
    obj = bpy.data.objects.new("PetakSpesial", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("SpecialSoil", PALETTE["soil"]))
    obj.data.materials.append(make_material("SpecialSoilDark", PALETTE["soil_dark"]))
    obj.data.materials.append(make_material("SpecialGold", PALETTE["gold"]))
    obj.data.materials.append(make_material("SpecialSparkle", PALETTE["sparkle"]))

    bm = bmesh.new()

    # 1. Alas ring emas rounded 4x4x0.34 (44 tri) + bibir kilau kuning terang (44 tri)
    add_rounded_box(bm, Vector((0.0, 0.0, 0.17)), (4.00, 4.00, 0.34), bevel_offset=0.11, mat_index=2)
    add_rounded_box(bm, Vector((0.0, 0.0, 0.32)), (3.64, 3.64, 0.10), bevel_offset=0.05, mat_index=3)

    # 2. Tanah di tengah lebih tinggi & empuk (44 tri) + garis petak gelap (4 x 12 = 48 tri)
    add_rounded_box(bm, Vector((0.0, 0.0, 0.36)), (3.30, 3.30, 0.18), bevel_offset=0.06, mat_index=0)
    for off in (-0.55, 0.55):
        add_box(bm, Vector((off, 0.0, 0.44)), (0.07, 3.05, 0.03), mat_index=1)
        add_box(bm, Vector((0.0, off, 0.44)), (3.05, 0.07, 0.03), mat_index=1)

    # 3. 4 permata/bintang kilau kuning terang di 4 sudut (4 x 6 = 24 tri; total 204 <= 250)
    for sx in (-1.75, 1.75):
        for sy in (-1.75, 1.75):
            res = bmesh.ops.create_cone(
                bm, cap_ends=True, cap_tris=False, segments=4,
                radius1=0.20, radius2=0.0, depth=0.24,
                matrix=Matrix.Translation((sx, sy, 0.44)),
            )
            for v in res["verts"]:
                for f in v.link_faces:
                    f.material_index = 3

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-petak-spesial.fbx", max_tris=250)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

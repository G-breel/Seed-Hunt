"""
Blender 5.x/4.x script: Pagar Lahan (Farm Fence) — Ronde 2 (Chibi Faceted Cartoon).
- Mengelilingi 1 lahan 29x21 stud
- Tiang kayu (#B07A4A) agak bulat (5-sisi) tiap 4 stud, tinggi 2.5 stud, tebal 0.4
- 2 rel horizontal di 0.8 dan 1.8 stud
- Buka pintu di tengah sisi depan (-Y, gap 4 stud)
- Flat shading, origin di center bottom, <= 600 tri
- Export: imports/model/blender-pagar.fbx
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


PALETTE = {"wood": hex_rgba("#B07A4A")}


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


def add_round_post(bm: bmesh.types.BMesh, x: float, y: float, height: float, radius: float) -> None:
    # 5-sided rounded post tapering slightly at top for chunky cartoon look (16 tri)
    res = bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=5,
        radius1=radius,
        radius2=radius * 0.82,
        depth=height,
        matrix=Matrix.Translation((x, y, height * 0.5)),
    )
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = 0


def add_rail(bm: bmesh.types.BMesh, center: Vector, size: tuple[float, float, float]) -> None:
    mat = Matrix.Translation(center) @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
    res = bmesh.ops.create_cube(bm, size=1.0, matrix=mat)
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = 0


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
    mesh = bpy.data.meshes.new("PagarLahanMesh")
    obj = bpy.data.objects.new("PagarLahan", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("FenceWood", PALETTE["wood"]))

    bm = bmesh.new()
    hx, hy = 14.3, 10.3  # total lebar ~29, dalam ~21

    # Tiang belakang (+Y) tiap ~4 stud
    for px in (-14.3, -10.2, -6.1, -2.0, 2.0, 6.1, 10.2, 14.3):
        add_round_post(bm, px, hy, 2.50, 0.24)
    # Tiang depan (-Y) dengan celah pintu 4 stud di tengah (-2.0 .. +2.0)
    for px in (-14.3, -10.2, -6.1, -2.0, 2.0, 6.1, 10.2, 14.3):
        h = 2.85 if abs(px) == 2.0 else 2.50
        r = 0.28 if abs(px) == 2.0 else 0.24
        add_round_post(bm, px, -hy, h, r)
    # Tiang kiri & kanan (tanpa duplikat sudut)
    for py in (-6.2, -2.1, 2.1, 6.2):
        add_round_post(bm, -hx, py, 2.50, 0.24)
        add_round_post(bm, hx, py, 2.50, 0.24)

    # 2 rel horizontal di 0.8 dan 1.8 stud
    for rz in (0.80, 1.80):
        add_rail(bm, Vector((0.0, hy, rz)), (28.6, 0.16, 0.22))
        add_rail(bm, Vector((-8.15, -hy, rz)), (12.3, 0.16, 0.22))
        add_rail(bm, Vector((8.15, -hy, rz)), (12.3, 0.16, 0.22))
        add_rail(bm, Vector((-hx, 0.0, rz)), (0.16, 20.6, 0.22))
        add_rail(bm, Vector((hx, 0.0, rz)), (0.16, 20.6, 0.22))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-pagar.fbx", max_tris=600)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

"""
Blender 5.x/4.x script: Pupuk (Fertilizer Bag) — Ronde 2 (Chibi Faceted Cartoon).
- Karung cokelat (#B07A4A) agak gembung, label hijau (#4CAF50)
- ±1 stud, bentuk BULAT, flat shading, origin center bottom, <= 100 tri
- Export: imports/model/blender-pupuk.fbx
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
    "bag": hex_rgba("#B07A4A"),
    "label": hex_rgba("#4CAF50"),
    "tie": hex_rgba("#FFF4DC"),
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


def build(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("PupukMesh")
    obj = bpy.data.objects.new("Pupuk", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("BagWood", PALETTE["bag"]))
    obj.data.materials.append(make_material("BagGreenLabel", PALETTE["label"]))
    obj.data.materials.append(make_material("BagTieCream", PALETTE["tie"]))

    bm = bmesh.new()
    # Badan karung bulat gembung dari icosphere sub=2 (80 tri)
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=0.45)
    for v in bm.verts:
        # Gembung di bawah, agak ramping ke leher atas
        t = (v.co.z + 0.45) / 0.90  # 0..1
        bulge = 1.15 - 0.35 * t
        v.co.x *= bulge
        v.co.y *= bulge * 0.85
        v.co.z = max(-0.36, v.co.z) + 0.36

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        c = f.calc_center_median()
        # Label hijau di sisi depan-tengah karung
        if c.y < -0.22 and 0.16 < c.z < 0.56 and abs(c.x) < 0.28:
            f.material_index = 1

    # Mulut karung mekar di atas (5-sided cone terbalik = 16 tri; total 96 <= 100)
    res_top = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=5,
        radius1=0.14, radius2=0.26, depth=0.22,
        matrix=Matrix.Translation((0.0, 0.0, 0.88)),
    )
    for v in res_top["verts"]:
        for f in v.link_faces:
            f.material_index = 0
    # Warnai pita leher pada bagian dasar mulut karung? Tidak perlu mesh baru, cukup ring kecil 3-sisi?
    # Sudah 96 tri <= 100, sangat bulat & gembung!
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-pupuk.fbx", max_tris=100)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

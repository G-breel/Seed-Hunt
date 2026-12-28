"""
Blender 5.x/4.x script: Potion — Ronde 2 (Chibi Faceted Cartoon).
- Botol biru muda (#A8E6FF) warna terang, tutup kayu (#B07A4A)
- ±1.5 stud tinggi, bentuk BULAT bawah lancip atas
- Flat shading, origin di center bottom, <= 120 tri
- Export: imports/model/blender-potion.fbx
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
    "potion": hex_rgba("#A8E6FF"),
    "cork": hex_rgba("#B07A4A"),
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
        bsdf.inputs["Roughness"].default_value = 0.72
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.15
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
    mesh = bpy.data.meshes.new("PotionMesh")
    obj = bpy.data.objects.new("Potion", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("PotionBlue", PALETTE["potion"]))
    obj.data.materials.append(make_material("PotionCork", PALETTE["cork"]))

    bm = bmesh.new()
    # Labu botol bulat bawah lancip ke leher atas (icosphere sub=2 = 80 tri)
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=0.52)
    for v in bm.verts:
        t = (v.co.z + 0.52) / 1.04  # 0..1
        # Bawah gemuk bulat, atas menyempit menuju leher
        taper = 1.15 - 0.65 * (t ** 1.4)
        v.co.x *= taper
        v.co.y *= taper
        v.co.z = max(-0.42, v.co.z * 1.05) + 0.42

    # Leher botol biru muda (5-sisi = 16 tri)
    res_n = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=5,
        radius1=0.22, radius2=0.26, depth=0.28,
        matrix=Matrix.Translation((0.0, 0.0, 1.04)),
    )
    for v in res_n["verts"]:
        for f in v.link_faces:
            f.material_index = 0

    # Tutup gabus kayu gemuk di atas (6-sisi = 20 tri; total 116 <= 120)
    res_c = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=6,
        radius1=0.17, radius2=0.22, depth=0.30,
        matrix=Matrix.Translation((0.0, 0.0, 1.31)),
    )
    for v in res_c["verts"]:
        for f in v.link_faces:
            f.material_index = 1

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-potion.fbx", max_tris=120)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

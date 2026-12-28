"""
Blender 5.x/4.x script: Podium Kompetisi 3 Tingkat — Ronde 2 (Chibi Faceted Cartoon).
- Tingkat 1 (emas #FFD700), 2 (perak #C0C0C0), 3 (perunggu #CD7F32)
- Total ±4 stud lebar, ±2 stud tinggi, sudut ROUNDED
- Flat shading, origin di center bottom, <= 200 tri
- Export: imports/model/blender-podium.fbx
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
    "gold": hex_rgba("#FFD700"),
    "silver": hex_rgba("#C0C0C0"),
    "bronze": hex_rgba("#CD7F32"),
    "cream": hex_rgba("#FFF4DC"),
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
    mesh = bpy.data.meshes.new("PodiumMesh")
    obj = bpy.data.objects.new("Podium", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("PodiumGold", PALETTE["gold"]))
    obj.data.materials.append(make_material("PodiumSilver", PALETTE["silver"]))
    obj.data.materials.append(make_material("PodiumBronze", PALETTE["bronze"]))
    obj.data.materials.append(make_material("PodiumCream", PALETTE["cream"]))

    bm = bmesh.new()
    # Alas krem rounded (44 tri)
    add_rounded_box(bm, Vector((0.0, 0.0, 0.12)), (4.20, 1.85, 0.24), bevel_offset=0.07, mat_index=3)
    # 3 tingkat podium sudut rounded (3 x 44 = 132 tri; total 176 <= 200)
    add_rounded_box(bm, Vector((0.0, 0.0, 1.10)), (1.38, 1.45, 1.80), bevel_offset=0.09, mat_index=0)    # #1 Emas (tinggi total 2.0)
    add_rounded_box(bm, Vector((-1.32, 0.0, 0.78)), (1.28, 1.38, 1.16), bevel_offset=0.09, mat_index=1) # #2 Perak
    add_rounded_box(bm, Vector((1.32, 0.0, 0.58)), (1.28, 1.38, 0.76), bevel_offset=0.09, mat_index=2)  # #3 Perunggu

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-podium.fbx", max_tris=200)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

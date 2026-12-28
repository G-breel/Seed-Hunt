"""
Blender 5.x/4.x script: Petak Tanah (Soil Plot) — Ronde 2 (Chibi Faceted Cartoon).
- Kotak tanah (#6B4423) 4x4x0.3 stud, tepi rumput (#7CC35A) bulat/tumpul
- Garis petak gelap (#52341A) membagi jadi grid kecil
- Flat shading, tanpa tekstur PBR, origin di center bottom, <= 200 tri
- Export: imports/model/blender-petak-tanah.fbx
"""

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
    "soil": hex_rgba("#6B4423"),
    "soil_dark": hex_rgba("#52341A"),
    "grass": hex_rgba("#7CC35A"),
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
        bsdf.inputs["Roughness"].default_value = 0.90
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.05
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
    bmesh.ops.bevel(
        temp,
        geom=list(temp.edges),
        offset=bevel_offset,
        segments=1,
        affect="EDGES",
    )
    for v in temp.verts:
        v.co += center
    # Copy temp into bm
    vert_map = {}
    for v in temp.verts:
        vert_map[v] = bm.verts.new(v.co)
    for f in temp.faces:
        nf = bm.faces.new([vert_map[v] for v in f.verts])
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
    mesh = bpy.data.meshes.new("PetakTanahMesh")
    obj = bpy.data.objects.new("PetakTanah", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("PlotSoil", PALETTE["soil"]))
    obj.data.materials.append(make_material("PlotSoilDark", PALETTE["soil_dark"]))
    obj.data.materials.append(make_material("PlotGrass", PALETTE["grass"]))

    bm = bmesh.new()

    # 1. Alas rumput bulat/tumpul 4x4x0.26 (beveled cube -> 44 tri)
    add_rounded_box(bm, Vector((0.0, 0.0, 0.13)), (4.0, 4.0, 0.26), bevel_offset=0.10, mat_index=2)

    # 2. Kotak tanah bagian dalam menonjol empuk (3.44x3.44x0.16 -> 44 tri)
    add_rounded_box(bm, Vector((0.0, 0.0, 0.24)), (3.44, 3.44, 0.16), bevel_offset=0.06, mat_index=0)

    # 3. Garis grid gelap 4x4 (3 garis X, 3 garis Y -> 6 x 12 = 72 tri; total 160 <= 200)
    for offset in (-0.82, 0.0, 0.82):
        add_box(bm, Vector((offset, 0.0, 0.315)), (0.07, 3.24, 0.03), mat_index=1)
        add_box(bm, Vector((0.0, offset, 0.315)), (3.24, 0.07, 0.03), mat_index=1)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-petak-tanah.fbx", max_tris=200)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

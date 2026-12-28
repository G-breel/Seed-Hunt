"""
Blender 5.x/4.x script: Papan Peringkat 3D (Leaderboard Board) — Ronde 2 (Chibi Faceted Cartoon).
- Lebar ±10, tinggi ±8 stud
- Rangka kayu (#B07A4A), permukaan krem (#FFF4DC)
- 3 slot teratas dihias emas (#FFD700) / perak (#C0C0C0) / perunggu (#CD7F32)
- Sudut ROUNDED, kesan megah tapi kartun, flat shading, origin center bottom, <= 800 tri
- Export: imports/model/blender-papan-ranking.fbx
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
    "wood": hex_rgba("#B07A4A"),
    "cream": hex_rgba("#FFF4DC"),
    "gold": hex_rgba("#FFD700"),
    "silver": hex_rgba("#C0C0C0"),
    "bronze": hex_rgba("#CD7F32"),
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


def add_cone(bm: bmesh.types.BMesh, center: Vector, r1: float, r2: float, depth: float, segments: int, mat_index: int) -> None:
    res = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=segments,
        radius1=r1, radius2=r2, depth=depth,
        matrix=Matrix.Translation(center),
    )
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
    mesh = bpy.data.meshes.new("PapanRankingMesh")
    obj = bpy.data.objects.new("PapanRanking", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("BoardWood", PALETTE["wood"]))
    obj.data.materials.append(make_material("BoardCream", PALETTE["cream"]))
    obj.data.materials.append(make_material("BoardGold", PALETTE["gold"]))
    obj.data.materials.append(make_material("BoardSilver", PALETTE["silver"]))
    obj.data.materials.append(make_material("BoardBronze", PALETTE["bronze"]))

    bm = bmesh.new()

    # 1. Dua kaki & tiang bulat gemuk (2 x 44 + 2 x 20 = 128 tri)
    for sx in (-1.0, 1.0):
        add_rounded_box(bm, Vector((sx * 4.30, 0.0, 0.25)), (1.15, 1.65, 0.50), bevel_offset=0.10, mat_index=0)
        add_cone(bm, Vector((sx * 4.30, 0.0, 3.60)), 0.34, 0.28, 6.40, segments=6, mat_index=0)

    # 2. Badan papan kayu rounded (9.8 x 0.65 x 5.4 -> 44 tri) & muka krem rounded (44 tri)
    add_rounded_box(bm, Vector((0.0, 0.0, 4.35)), (9.80, 0.65, 5.40), bevel_offset=0.16, mat_index=0)
    add_rounded_box(bm, Vector((0.0, -0.30, 4.35)), (8.80, 0.20, 4.55), bevel_offset=0.12, mat_index=1)

    # 3. Mahkota / Header papan di atas (kayu rounded + hiasan emas = 44 + 44 + 24 = 112 tri)
    add_rounded_box(bm, Vector((0.0, -0.05, 7.28)), (5.20, 0.72, 1.05), bevel_offset=0.14, mat_index=0)
    add_rounded_box(bm, Vector((0.0, -0.34, 7.28)), (4.50, 0.22, 0.72), bevel_offset=0.08, mat_index=2)
    # 3 puncak mahkota emas di paling atas (tinggi total ~8.0)
    for ox, hz in ((-1.15, 0.42), (0.0, 0.58), (1.15, 0.42)):
        add_cone(bm, Vector((ox, -0.10, 7.80 + hz * 0.35)), 0.32, 0.0, hz, segments=4, mat_index=2)

    # 4. 3 slot teratas dihias emas / perak / perunggu (rounded bar + medali samping = 3 x (44 + 16) = 180 tri)
    slots = [
        (5.85, 2),  # #1 Emas
        (4.85, 3),  # #2 Perak
        (3.85, 4),  # #3 Perunggu
    ]
    for sz, mi in slots:
        add_rounded_box(bm, Vector((0.30, -0.40, sz)), (7.10, 0.16, 0.74), bevel_offset=0.06, mat_index=mi)
        add_cone(bm, Vector((-3.72, -0.44, sz)), 0.32, 0.32, 0.18, segments=5, mat_index=mi)

    # 5. 2 garis pemisah slot bawah (2 x 12 = 24 tri; total ~532 <= 800)
    for sz in (2.95, 2.35):
        add_box(bm, Vector((0.0, -0.40, sz)), (7.80, 0.10, 0.20), mat_index=0)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-papan-ranking.fbx", max_tris=800)


def main() -> None:
    build(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

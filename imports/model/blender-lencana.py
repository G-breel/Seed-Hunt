"""
Blender 5.x/4.x script: Lencana Bracket (5 tier) — Ronde 2 (Chibi Faceted Cartoon).
Masing-masing medali/shield kecil ±1 stud, <= 60 tri per lencana, flat shading, origin center bottom:
1. blender-lencana-perunggu.fbx — #CD7F32 bentuk perisai
2. blender-lencana-perak.fbx    — #C0C0C0 bentuk perisai + bintang
3. blender-lencana-emas.fbx     — #FFD700 bentuk perisai + 2 bintang
4. blender-lencana-berlian.fbx  — #7FDBFF bentuk kristal/diamond
5. blender-lencana-master.fbx   — #FF4D6D bentuk mahkota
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
    "perunggu": hex_rgba("#CD7F32"),
    "perak": hex_rgba("#C0C0C0"),
    "emas": hex_rgba("#FFD700"),
    "berlian": hex_rgba("#7FDBFF"),
    "master": hex_rgba("#FF4D6D"),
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
        bsdf.inputs["Roughness"].default_value = 0.80
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.14
    return mat


def add_shield_prism(bm: bmesh.types.BMesh, scale: float, depth: float, mat_index: int) -> None:
    # 6-point rounded cartoon shield outline in XZ plane (extruded along Y) -> 24 tri
    outline = [
        (0.00, 0.92),
        (0.42, 0.84),
        (0.38, 0.36),
        (0.00, 0.00),
        (-0.38, 0.36),
        (-0.42, 0.84),
    ]
    hy = depth * 0.5
    front = [bm.verts.new(Vector((x * scale, -hy, z * scale))) for x, z in outline]
    back = [bm.verts.new(Vector((x * scale, hy, z * scale))) for x, z in outline]
    f_front = bm.faces.new(front)
    f_back = bm.faces.new(list(reversed(back)))
    f_front.material_index = mat_index
    f_back.material_index = mat_index
    n = len(outline)
    for i in range(n):
        j = (i + 1) % n
        fs = bm.faces.new([front[i], front[j], back[j], back[i]])
        fs.material_index = mat_index


def add_star(bm: bmesh.types.BMesh, center: Vector, size: float, mat_index: int) -> None:
    # 4-point cute cartoon star dari 2 piramida pipih bersilangan (12 tri)
    for rot_y in (0.0, math.pi * 0.5):
        mat = (
            Matrix.Translation(center)
            @ Matrix.Rotation(rot_y, 4, "Y")
            @ Matrix.Diagonal((size * 0.42, size * 0.45, size * 1.45, 1.0))
        )
        res = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=4, radius1=0.35, radius2=0.0, depth=0.6, matrix=mat)
        for v in res["verts"]:
            for f in v.link_faces:
                f.material_index = mat_index
    # Tambah sisi bawah simetris? Tidak perlu, 2 piramida bersilang di X/Z sudah jelas berbentuk bintang 4 sudut di depan!


def add_star_cross(bm: bmesh.types.BMesh, center: Vector, size: float, mat_index: int) -> None:
    # Bintang 4-arah simetris di bidang XZ (atas, bawah, kiri, kanan = 4 x 3-sisi? Gunakan 1 oktahedron pipih + 1 oktahedron silang -> 16 tri)
    # 2 crossed flattened 4-sided prisms? Use 2 crossed boxes rotated 45 deg? No, 2 crossed 4-sided cones rotated 90 deg around Y!
    for ang in (0.0, math.pi * 0.5):
        # Diagonal bar scaled thin at ends using 4-sided cone
        for flip in (1.0, -1.0):
            pass
    # Even simpler & cleaner: 2 crossed thin rounded-diamond bars (2 x 6 tri? 4-sided cone from center to tip -> 4 tris? No, 12 tris total for a cute 4-point star!)
    # 1 box vertical + 1 box horizontal? That's a plus (+), wait: rotated 45° or diamond-shaped!
    # A 4-point diamond star: 4-sided cone pointing +Z, -Z, +X, -X? Better: 4-sided cone pointing +Y/-Y twisted? No, 1 octagon star!
    # Let's build a single 8-vertex 4-point star plate (outer radius R, inner radius r = 0.42*R) with raised center apex!
    R = size
    r = size * 0.40
    pts = []
    for k in range(8):
        ang = math.radians(k * 45.0)
        rad = R if k % 2 == 0 else r
        pts.append(bm.verts.new(center + Vector((math.sin(ang) * rad, 0.0, math.cos(ang) * rad))))
    apex = bm.verts.new(center + Vector((0.0, -size * 0.35, 0.0)))
    # 8 triangle faces to apex + back cap? Total just 8 tris!!
    for k in range(8):
        f = bm.faces.new([pts[k], pts[(k + 1) % 8], apex])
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


def build_shield_tier(out_dir: str, tier: str, num_stars: int) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new(f"Lencana{tier.capitalize()}Mesh")
    obj = bpy.data.objects.new(f"Lencana{tier.capitalize()}", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material(f"Badge_{tier}", PALETTE[tier]))
    obj.data.materials.append(make_material("BadgeAccent", PALETTE["emas"] if tier != "emas" else PALETTE["cream"]))

    bm = bmesh.new()
    # Perisai dasar (20 tri) + boss/bingkai depan kecil (12 tri)
    add_shield_prism(bm, scale=1.05, depth=0.22, mat_index=0)
    res_b = bmesh.ops.create_cube(
        bm, size=1.0,
        matrix=Matrix.Translation((0.0, -0.10, 0.56)) @ Matrix.Rotation(math.radians(45), 4, "Y") @ Matrix.Diagonal((0.36, 0.08, 0.36, 1.0)),
    )
    for v in res_b["verts"]:
        for f in v.link_faces:
            f.material_index = 1 if num_stars == 0 else 0

    if num_stars == 1:
        add_star_cross(bm, Vector((0.0, -0.14, 0.54)), size=0.26, mat_index=1)
    elif num_stars == 2:
        add_star_cross(bm, Vector((-0.18, -0.14, 0.58)), size=0.18, mat_index=1)
        add_star_cross(bm, Vector((0.18, -0.14, 0.58)), size=0.18, mat_index=1)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, f"blender-lencana-{tier}.fbx", max_tris=60)


def build_berlian(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("LencanaBerlianMesh")
    obj = bpy.data.objects.new("LencanaBerlian", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("Badge_berlian", PALETTE["berlian"]))
    obj.data.materials.append(make_material("Badge_berlian_rim", PALETTE["cream"]))

    bm = bmesh.new()
    # Berlian segi-8 klasik: mahkota atas + kerucut bawah (total 22+14 = 36 tri <= 60)
    res_top = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=8,
        radius1=0.52, radius2=0.34, depth=0.32,
        matrix=Matrix.Translation((0.0, 0.0, 0.84)),
    )
    for v in res_top["verts"]:
        for f in v.link_faces:
            f.material_index = 0
    res_bot = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=8,
        radius1=0.0, radius2=0.52, depth=0.68,
        matrix=Matrix.Translation((0.0, 0.0, 0.34)),
    )
    for v in res_bot["verts"]:
        for f in v.link_faces:
            f.material_index = 0

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-lencana-berlian.fbx", max_tris=60)


def build_master(out_dir: str) -> dict:
    clear_scene()
    mesh = bpy.data.meshes.new("LencanaMasterMesh")
    obj = bpy.data.objects.new("LencanaMaster", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    obj.data.materials.append(make_material("Badge_master", PALETTE["master"]))
    obj.data.materials.append(make_material("Badge_master_gold", PALETTE["emas"]))

    bm = bmesh.new()
    # Dasar mahkota bulat gemuk (6-sisi = 20 tri)
    res_base = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=6,
        radius1=0.44, radius2=0.52, depth=0.40,
        matrix=Matrix.Translation((0.0, 0.0, 0.20)),
    )
    for v in res_base["verts"]:
        for f in v.link_faces:
            f.material_index = 0

    # 3 puncak mahkota + permata emas kecil (3 x 6 = 18 tri + 12 tri = 30 tri; total 50 <= 60)
    peaks = [
        (Vector((-0.34, 0.0, 0.54)), 0.32, (0.0, -0.22, 0.0)),
        (Vector((0.0, 0.0, 0.62)), 0.44, (0.0, 0.0, 0.0)),
        (Vector((0.34, 0.0, 0.54)), 0.32, (0.0, 0.22, 0.0)),
    ]
    for pos, h, rot in peaks:
        mat = Matrix.Translation(pos) @ Euler(rot, "XYZ").to_matrix().to_4x4()
        res_p = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=4, radius1=0.16, radius2=0.0, depth=h, matrix=mat)
        for v in res_p["verts"]:
            for f in v.link_faces:
                f.material_index = 1

    # Permata depan tengah (12 tri)
    res_g = bmesh.ops.create_cube(
        bm, size=1.0,
        matrix=Matrix.Translation((0.0, -0.44, 0.24)) @ Matrix.Rotation(math.radians(45), 4, "Y") @ Matrix.Diagonal((0.18, 0.10, 0.18, 1.0)),
    )
    for v in res_g["verts"]:
        for f in v.link_faces:
            f.material_index = 1

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-lencana-master.fbx", max_tris=60)


def build_all(out_dir: str) -> list[dict]:
    return [
        build_shield_tier(out_dir, "perunggu", 0),
        build_shield_tier(out_dir, "perak", 1),
        build_shield_tier(out_dir, "emas", 2),
        build_berlian(out_dir),
        build_master(out_dir),
    ]


def main() -> None:
    build_all(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

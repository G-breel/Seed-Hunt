"""
Blender 5.x/4.x script: Binatang Mutan (3 tipe + 1 bos) — Ronde 2 (Chibi Faceted Cartoon).
Gaya KARTUN BULAT & LUCU tapi seram — seperti Adopt Me / Islands, bukan kotak/realistis.
1. blender-serigala-mutan.fbx — Abu gelap (#37474F), mata merah (#F44336), ±3 stud, <= 500 tri
2. blender-laba-laba-mutan.fbx — Ungu (#4A148C), kaki neon (#76FF03), ±2 stud, <= 400 tri
3. blender-ular-mutan.fbx — Hijau gelap (#1B5E20), sisik emas (#FFD23F), ±4 stud, <= 350 tri
4. blender-bos-beruang.fbx — BESAR, hitam (#212121), bekas luka merah (#F44336), mata kuning (#FFEB3B), ±6 stud tinggi, <= 800 tri
Flat shading, warna cerah sRGB->linear tanpa PBR, origin center bottom, menghadap -Y.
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
    "wolf_fur": hex_rgba("#37474F"),
    "wolf_dark": hex_rgba("#263238"),
    "red_eye": hex_rgba("#F44336"),
    "spider_body": hex_rgba("#4A148C"),
    "neon_green": hex_rgba("#76FF03"),
    "snake_green": hex_rgba("#1B5E20"),
    "gold": hex_rgba("#FFD23F"),
    "bear_black": hex_rgba("#212121"),
    "yellow_eye": hex_rgba("#FFEB3B"),
    "claw_grey": hex_rgba("#808080"),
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


def add_icosphere(
    bm: bmesh.types.BMesh,
    center: Vector,
    scale: tuple[float, float, float],
    mat_index: int,
    rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0),
    subdivisions: int = 1,
) -> None:
    mat = Matrix.Translation(center) @ Euler(rot_euler, "XYZ").to_matrix().to_4x4() @ Matrix.Diagonal((scale[0], scale[1], scale[2], 1.0))
    res = bmesh.ops.create_icosphere(bm, subdivisions=subdivisions, radius=1.0, matrix=mat)
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = mat_index


def add_cone(
    bm: bmesh.types.BMesh,
    center: Vector,
    r1: float,
    r2: float,
    depth: float,
    segments: int,
    mat_index: int,
    rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> None:
    mat = Matrix.Translation(center) @ Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    res = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segments, radius1=r1, radius2=r2, depth=depth, matrix=mat)
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = mat_index


def add_limb(bm: bmesh.types.BMesh, p0: Vector, p1: Vector, r0: float, r1: float, segments: int, mat_index: int) -> None:
    delta = p1 - p0
    quat = Vector((0.0, 0.0, 1.0)).rotation_difference(delta.normalized())
    mat = Matrix.Translation((p0 + p1) * 0.5) @ quat.to_matrix().to_4x4()
    res = bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segments, radius1=r0, radius2=r1, depth=delta.length, matrix=mat)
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


def build_serigala(out_dir: str) -> dict:
    """Chibi serigala mutan bulat: kepala besar lucu + mata merah menyolok + badan gemuk."""
    clear_scene()
    mesh = bpy.data.meshes.new("SerigalaMutanMesh")
    obj = bpy.data.objects.new("SerigalaMutan", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("WolfFur", PALETTE["wolf_fur"]))
    obj.data.materials.append(make_material("WolfDark", PALETTE["wolf_dark"]))
    obj.data.materials.append(make_material("WolfRedEye", PALETTE["red_eye"]))

    bm = bmesh.new()
    # Badan bulat gemuk (rounded box 44 tri + dada puff 20 tri)
    add_rounded_box(bm, Vector((0.0, 0.15, 0.92)), (0.94, 1.45, 0.80), bevel_offset=0.18, mat_index=0)
    add_icosphere(bm, Vector((0.0, -0.45, 0.95)), (0.56, 0.45, 0.48), mat_index=1, subdivisions=1)

    # Kepala chibi bulat besar (icosphere sub=2 = 80 tri) + moncong rounded (44 tri)
    add_icosphere(bm, Vector((0.0, -0.92, 1.42)), (0.58, 0.56, 0.52), mat_index=0, subdivisions=2)
    add_rounded_box(bm, Vector((0.0, -1.38, 1.32)), (0.44, 0.48, 0.32), bevel_offset=0.09, mat_index=1)
    add_icosphere(bm, Vector((0.0, -1.62, 1.42)), (0.11, 0.10, 0.08), mat_index=1, subdivisions=1)

    # 2 mata merah besar (2 x 20 = 40 tri) + 2 telinga tumpul kartun (2 x 6 = 12 tri)
    for sx in (-1.0, 1.0):
        add_icosphere(bm, Vector((sx * 0.25, -1.38, 1.52)), (0.12, 0.08, 0.11), mat_index=2, subdivisions=1)
        add_cone(bm, Vector((sx * 0.30, -0.82, 1.95)), 0.19, 0.04, 0.38, segments=4, mat_index=1, rot_euler=(0.15, sx * 0.18, 0.0))

    # 3 duri punggung tumpul
    for i, py in enumerate((-0.25, 0.15, 0.55)):
        add_cone(bm, Vector((0.0, py, 1.42 - i * 0.04)), 0.13, 0.04, 0.26, segments=4, mat_index=2, rot_euler=(-0.3, 0.0, 0.0))

    # 4 kaki gemuk pendek + cakar bulat (4 x (16 + 20) = 144 tri)
    for lx, ly in [(-0.32, -0.35), (0.32, -0.35), (-0.30, 0.62), (0.30, 0.62)]:
        add_limb(bm, Vector((lx, ly, 0.72)), Vector((lx, ly, 0.12)), 0.18, 0.14, segments=5, mat_index=0)
        add_icosphere(bm, Vector((lx, ly - 0.06, 0.12)), (0.18, 0.22, 0.12), mat_index=1, subdivisions=1)

    # Ekor puff gemuk terangkat (20 + 16 = 36 tri; total ~442 <= 500)
    add_limb(bm, Vector((0.0, 0.78, 1.05)), Vector((0.0, 1.25, 1.38)), 0.16, 0.22, segments=5, mat_index=1)
    add_icosphere(bm, Vector((0.0, 1.36, 1.48)), (0.24, 0.28, 0.24), mat_index=0, subdivisions=1)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-serigala-mutan.fbx", max_tris=500)


def build_labalaba(out_dir: str) -> dict:
    """Laba-laba mutan bulat lucu: badan ungu gemuk + 8 kaki hijau neon."""
    clear_scene()
    mesh = bpy.data.meshes.new("LabaLabaMutanMesh")
    obj = bpy.data.objects.new("LabaLabaMutan", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("SpiderBody", PALETTE["spider_body"]))
    obj.data.materials.append(make_material("SpiderNeon", PALETTE["neon_green"]))

    bm = bmesh.new()
    # Abdomen gemuk sub=2 (80 tri) + kepala bulat sub=1 (20 tri)
    add_icosphere(bm, Vector((0.0, 0.42, 0.62)), (0.56, 0.64, 0.48), mat_index=0, subdivisions=2)
    add_icosphere(bm, Vector((0.0, -0.32, 0.48)), (0.36, 0.36, 0.30), mat_index=0, subdivisions=1)

    # 4 mata bulat hijau neon + 2 taring tumpul
    for ex, ez, sr in [(-0.15, 0.56, 0.08), (0.15, 0.56, 0.08), (-0.06, 0.62, 0.06), (0.06, 0.62, 0.06)]:
        add_icosphere(bm, Vector((ex, -0.62, ez)), (sr, sr, sr), mat_index=1, subdivisions=1)
    for fx in (-0.11, 0.11):
        add_cone(bm, Vector((fx, -0.64, 0.34)), 0.06, 0.02, 0.18, segments=4, mat_index=1, rot_euler=(math.radians(150), 0.0, 0.0))

    # 8 kaki 2-ruas hijau neon (total ~390 <= 400)
    for side in (-1.0, 1.0):
        for idx, deg in enumerate((-42, -14, 14, 42)):
            rad = math.radians(deg)
            y_root = -0.25 + idx * 0.12
            p0 = Vector((side * 0.24, y_root, 0.46))
            knee = Vector((side * 0.68, y_root + math.sin(rad) * 0.42, 0.86))
            foot = Vector((side * 1.02, y_root + math.sin(rad) * 0.72, 0.0))
            add_limb(bm, p0, knee, 0.075, 0.06, segments=4, mat_index=1)
            add_limb(bm, knee, foot, 0.06, 0.035, segments=4, mat_index=1)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-laba-laba-mutan.fbx", max_tris=400)


def build_ular(out_dir: str) -> dict:
    """Ular mutan kartun gemuk melingkar S + sisik emas."""
    clear_scene()
    mesh = bpy.data.meshes.new("UlarMutanMesh")
    obj = bpy.data.objects.new("UlarMutan", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("SnakeGreen", PALETTE["snake_green"]))
    obj.data.materials.append(make_material("SnakeGold", PALETTE["gold"]))
    obj.data.materials.append(make_material("SnakeRedEye", PALETTE["red_eye"]))

    bm = bmesh.new()
    spine = [
        (Vector((0.10, 1.95, 0.08)), 0.06),
        (Vector((0.45, 1.45, 0.16)), 0.14),
        (Vector((-0.35, 0.85, 0.20)), 0.20),
        (Vector((-0.55, 0.20, 0.24)), 0.24),
        (Vector((0.25, -0.45, 0.26)), 0.26),
        (Vector((0.20, -1.05, 0.58)), 0.24),
        (Vector((0.05, -1.35, 1.12)), 0.22),
        (Vector((0.00, -1.48, 1.52)), 0.20),
    ]
    for i in range(len(spine) - 1):
        p0, r0 = spine[i]
        p1, r1 = spine[i + 1]
        d = (p1 - p0).normalized()
        add_limb(bm, p0 - d * 0.05, p1 + d * 0.05, r0, r1, segments=6, mat_index=0)
        if i >= 1:
            mid = (p0 + p1) * 0.5 + Vector((0.0, 0.0, max(r0, r1) * 0.88))
            add_cone(bm, mid, 0.14, 0.02, 0.12, segments=4, mat_index=1)

    # Kepala ular chibi bulat (20 tri) + mata & taring
    add_icosphere(bm, Vector((0.0, -1.72, 1.54)), (0.34, 0.38, 0.24), mat_index=0, subdivisions=1)
    add_icosphere(bm, Vector((0.0, -1.70, 1.72)), (0.16, 0.20, 0.07), mat_index=1, subdivisions=1)
    for sx in (-1.0, 1.0):
        add_icosphere(bm, Vector((sx * 0.22, -1.86, 1.62)), (0.07, 0.07, 0.07), mat_index=2, subdivisions=1)
        add_cone(bm, Vector((sx * 0.11, -1.96, 1.38)), 0.04, 0.01, 0.15, segments=3, mat_index=1, rot_euler=(math.radians(175), 0.0, 0.0))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-ular-mutan.fbx", max_tris=350)


def build_bos_beruang(out_dir: str) -> dict:
    """BOS Beruang Raksasa: chibi bulat tapi raksasa & mengintimidasi (±6 stud, <= 800 tri)."""
    clear_scene()
    mesh = bpy.data.meshes.new("BosBeruangMesh")
    obj = bpy.data.objects.new("BosBeruangRaksasa", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.data.materials.append(make_material("BearBlack", PALETTE["bear_black"]))
    obj.data.materials.append(make_material("BearScarRed", PALETTE["red_eye"]))
    obj.data.materials.append(make_material("BearEyeYellow", PALETTE["yellow_eye"]))
    obj.data.materials.append(make_material("BearClawGrey", PALETTE["claw_grey"]))

    bm = bmesh.new()
    # Badan gemuk bulat tumpul (rounded box perut + dada bahu lebar)
    add_rounded_box(bm, Vector((0.0, 0.08, 2.30)), (2.55, 1.95, 2.10), bevel_offset=0.45, mat_index=0)
    add_rounded_box(bm, Vector((0.0, -0.05, 3.60)), (2.90, 2.00, 1.65), bevel_offset=0.42, mat_index=0)

    # Kepala beruang bulat besar (icosphere sub=2 = 80 tri) + moncong rounded (44 tri)
    add_icosphere(bm, Vector((0.0, -0.42, 4.95)), (1.12, 1.05, 0.96), mat_index=0, subdivisions=2)
    add_rounded_box(bm, Vector((0.0, -1.35, 4.74)), (0.94, 0.78, 0.68), bevel_offset=0.20, mat_index=0)
    add_icosphere(bm, Vector((0.0, -1.74, 4.92)), (0.18, 0.14, 0.14), mat_index=3, subdivisions=1)

    # Telinga bulat (2 x 20 = 40 tri)
    for sx in (-1.0, 1.0):
        add_icosphere(bm, Vector((sx * 0.82, -0.35, 5.72)), (0.30, 0.22, 0.30), mat_index=0, subdivisions=1)

    # Mata kuning menyolok (2 x 20 = 40 tri)
    for sx in (-1.0, 1.0):
        add_icosphere(bm, Vector((sx * 0.45, -1.28, 5.14)), (0.16, 0.10, 0.14), mat_index=2, subdivisions=1)

    # Bekas luka merah (#F44336) di dada & wajah (3 x 12 = 36 tri)
    for pos, sz, rot in [
        (Vector((0.05, -1.04, 3.55)), (1.55, 0.10, 0.16), (0.0, -0.50, 0.0)),
        (Vector((-0.08, -1.04, 3.22)), (1.15, 0.10, 0.13), (0.0, -0.50, 0.0)),
        (Vector((0.40, -1.32, 5.10)), (0.48, 0.08, 0.10), (0.0, 0.68, 0.0)),
    ]:
        mat = Matrix.Translation(pos) @ Euler(rot, "XYZ").to_matrix().to_4x4() @ Matrix.Diagonal((sz[0], sz[1], sz[2], 1.0))
        res = bmesh.ops.create_cube(bm, size=1.0, matrix=mat)
        for v in res["verts"]:
            for f in v.link_faces:
                f.material_index = 1

    # 2 lengan gemuk bulat + cakar tumpul (2 x (40 + 20 + 18) = 156 tri)
    for sx in (-1.0, 1.0):
        sh = Vector((sx * 1.55, -0.10, 3.92))
        el = Vector((sx * 1.92, -0.75, 3.12))
        wr = Vector((sx * 1.60, -1.42, 2.75))
        add_limb(bm, sh, el, 0.52, 0.44, segments=6, mat_index=0)
        add_limb(bm, el, wr, 0.42, 0.36, segments=6, mat_index=0)
        add_icosphere(bm, wr + Vector((0.0, -0.15, 0.0)), (0.34, 0.32, 0.28), mat_index=0, subdivisions=1)
        for ci in (-0.16, 0.0, 0.16):
            add_cone(bm, wr + Vector((ci, -0.45, -0.04)), 0.07, 0.02, 0.32, segments=4, mat_index=3, rot_euler=(math.radians(-105), 0.0, 0.0))

    # 2 kaki gemuk bulat + cakar (2 x (40 + 20 + 18) = 156 tri)
    for sx in (-1.0, 1.0):
        hp = Vector((sx * 0.80, 0.10, 1.58))
        kn = Vector((sx * 0.84, -0.08, 0.82))
        ak = Vector((sx * 0.84, 0.00, 0.24))
        add_limb(bm, hp, kn, 0.56, 0.46, segments=6, mat_index=0)
        add_limb(bm, kn, ak, 0.44, 0.38, segments=6, mat_index=0)
        add_icosphere(bm, Vector((sx * 0.84, -0.18, 0.22)), (0.42, 0.48, 0.24), mat_index=0, subdivisions=1)
        for ci in (-0.18, 0.0, 0.18):
            add_cone(bm, Vector((sx * 0.84 + ci, -0.66, 0.14)), 0.07, 0.02, 0.26, segments=4, mat_index=3, rot_euler=(math.radians(-90), 0.0, 0.0))

    # Ekor bulat gemuk (20 tri; total ~684 <= 800)
    add_icosphere(bm, Vector((0.0, 1.08, 1.88)), (0.30, 0.28, 0.28), mat_index=0, subdivisions=1)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    return finalize_and_export(obj, out_dir, "blender-bos-beruang.fbx", max_tris=800)


def build_all(out_dir: str) -> list[dict]:
    return [build_serigala(out_dir), build_labalaba(out_dir), build_ular(out_dir), build_bos_beruang(out_dir)]


def main() -> None:
    build_all(os.path.dirname(os.path.abspath(__file__)))


if __name__ == "__main__":
    main()

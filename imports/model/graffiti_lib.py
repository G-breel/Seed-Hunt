"""Shared Blender helper for Seed Hunt Graffiti-style low-poly models (Batch 0)."""

import math
import os
import random
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler


def hex_srgb(h: str) -> tuple[float, float, float]:
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))  # type: ignore


def srgb_to_linear(c: tuple[float, float, float]) -> tuple[float, float, float, float]:
    lin = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
    return (lin[0], lin[1], lin[2], 1.0)


GRAFFITI = {
    "magenta": hex_srgb("#FF1E8E"),
    "cyan": hex_srgb("#00E5FF"),
    "lime": hex_srgb("#8CFF00"),
    "orange": hex_srgb("#FF6D00"),
    "violet": hex_srgb("#7B2CBF"),
    "yellow": hex_srgb("#FFE600"),
    "dark": hex_srgb("#1F1A2E"),
    "cream": hex_srgb("#FFF4DC"),
}


def clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_vcol_material(name: str = "GraffitiVCol") -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    vcol = nt.nodes.new("ShaderNodeVertexColor")
    vcol.layer_name = "Col"
    if bsdf:
        nt.links.new(vcol.outputs["Color"], bsdf.inputs["Base Color"])
        bsdf.inputs["Roughness"].default_value = 0.78
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.15
    return mat


def tag_faces_color(faces: list[bmesh.types.BMFace], col_layer, rgb: tuple[float, float, float], spray_rgb: tuple[float, float, float] | None = None, seed: int = 1) -> None:
    rng = random.Random(seed)
    c_main = srgb_to_linear(rgb)
    c_spray = srgb_to_linear(spray_rgb) if spray_rgb else c_main
    for f in faces:
        # Organic spray-paint gradient across face corners
        use_spray = spray_rgb is not None and rng.random() < 0.38
        for loop in f.loops:
            if use_spray and rng.random() < 0.65:
                loop[col_layer] = c_spray
            else:
                loop[col_layer] = c_main


def add_box(
    bm: bmesh.types.BMesh,
    col_layer,
    center: Vector,
    size: tuple[float, float, float],
    rgb: tuple[float, float, float],
    spray_rgb: tuple[float, float, float] | None = None,
    rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0),
    jitter: float = 0.0,
    seed: int = 1,
) -> list[bmesh.types.BMFace]:
    rot = Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    mat = Matrix.Translation(center) @ rot @ Matrix.Diagonal((size[0], size[1], size[2], 1.0))
    res = bmesh.ops.create_cube(bm, size=1.0, matrix=mat)
    if jitter > 0.0:
        rng = random.Random(seed)
        for v in res["verts"]:
            v.co.x += rng.uniform(-jitter, jitter)
            v.co.y += rng.uniform(-jitter, jitter)
            v.co.z += rng.uniform(-jitter * 0.5, jitter * 0.5)
    faces = list({f for v in res["verts"] for f in v.link_faces})
    tag_faces_color(faces, col_layer, rgb, spray_rgb, seed)
    return faces


def add_prism(
    bm: bmesh.types.BMesh,
    col_layer,
    p0: Vector,
    p1: Vector,
    r0: float,
    r1: float,
    segments: int,
    rgb: tuple[float, float, float],
    spray_rgb: tuple[float, float, float] | None = None,
    seed: int = 1,
) -> list[bmesh.types.BMFace]:
    delta = p1 - p0
    quat = Vector((0.0, 0.0, 1.0)).rotation_difference(delta.normalized())
    mat = Matrix.Translation((p0 + p1) * 0.5) @ quat.to_matrix().to_4x4()
    res = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=segments,
        radius1=r0, radius2=r1, depth=delta.length, matrix=mat,
    )
    faces = list({f for v in res["verts"] for f in v.link_faces})
    tag_faces_color(faces, col_layer, rgb, spray_rgb, seed)
    return faces


def add_icosphere(
    bm: bmesh.types.BMesh,
    col_layer,
    center: Vector,
    scale: tuple[float, float, float],
    subdivisions: int,
    rgb: tuple[float, float, float],
    spray_rgb: tuple[float, float, float] | None = None,
    jitter: float = 0.08,
    seed: int = 1,
    rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> list[bmesh.types.BMFace]:
    rot = Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    mat = Matrix.Translation(center) @ rot @ Matrix.Diagonal((scale[0], scale[1], scale[2], 1.0))
    res = bmesh.ops.create_icosphere(bm, subdivisions=subdivisions, radius=1.0, matrix=mat)
    if jitter > 0.0:
        rng = random.Random(seed)
        for v in res["verts"]:
            f = 1.0 + rng.uniform(-jitter, jitter)
            d = v.co - center
            v.co = center + d * f
    faces = list({f for v in res["verts"] for f in v.link_faces})
    tag_faces_color(faces, col_layer, rgb, spray_rgb, seed)
    return faces


def fit_and_export_glb(
    bm: bmesh.types.BMesh,
    mesh_name: str,
    folder_name: str,
    target_size: tuple[float, float, float],
    max_tris: int,
    base_dir: str,
) -> None:
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

    # Normalize to exact target bounding box, centered in X/Y, bottom at Z=0
    xs = [v.co.x for v in bm.verts]
    ys = [v.co.y for v in bm.verts]
    zs = [v.co.z for v in bm.verts]
    cur_w = max(xs) - min(xs)
    cur_d = max(ys) - min(ys)
    cur_h = max(zs) - min(zs)
    cx = (min(xs) + max(xs)) * 0.5
    cy = (min(ys) + max(ys)) * 0.5
    min_z = min(zs)

    sx = target_size[0] / cur_w if cur_w > 1e-6 else 1.0
    sy = target_size[1] / cur_d if cur_d > 1e-6 else 1.0
    sz = target_size[2] / cur_h if cur_h > 1e-6 else 1.0
    for v in bm.verts:
        v.co.x = (v.co.x - cx) * sx
        v.co.y = (v.co.y - cy) * sy
        v.co.z = (v.co.z - min_z) * sz

    mesh = bpy.data.meshes.new(mesh_name)
    bm.to_mesh(mesh)
    bm.free()

    for p in mesh.polygons:
        p.use_smooth = False

    obj = bpy.data.objects.new(mesh_name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(make_vcol_material())

    tris = sum(max(0, len(p.vertices) - 2) for p in obj.data.polygons)
    assert tris < max_tris, f"{mesh_name} exceeded tri budget: {tris} >= {max_tris}"

    out_dir = os.path.join(base_dir, folder_name)
    os.makedirs(out_dir, exist_ok=True)
    out_path = os.path.join(out_dir, "model.glb")

    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_attributes=True,
    )
    print(f"GRAFFITI_OK {mesh_name}: tris={tris}/{max_tris} size={target_size} -> {out_path}")

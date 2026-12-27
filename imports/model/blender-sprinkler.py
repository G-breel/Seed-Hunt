"""
Blender 4.x script: low-poly Sprinkler for Seed Hunt (Fase 2).
Specs from docs/panduan-delegasi.md:
- Short cylinder on the ground, 3 curved pipes going up, water spray (small light-blue cone) at each pipe tip
- Total height: 2 Blender units (= 2 Roblox studs)
- Origin at bottom center (0, 0, 0), all transforms applied
- Solid colors only (no image textures), <= 10,000 triangles
- Export FBX: blender-sprinkler.fbx in the same directory as this script
"""

import math
import os
import bpy
import bmesh
from mathutils import Vector, Matrix


PALETTE = {
    "base": (0.28, 0.30, 0.34, 1.0),     # dark metal base
    "pipe": (0.69, 0.48, 0.29, 1.0),     # #B07A4A warm brass/wood accent
    "accent": (1.00, 0.60, 0.24, 1.0),   # #FF9A3C Seed Hunt orange ring
    "water": (0.56, 0.83, 1.00, 1.0),    # #8FD3FF light blue spray cone
}


def make_material(name: str, rgba: tuple[float, float, float, float]) -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Roughness"].default_value = 0.6
    return mat


def add_curved_pipe(bm: bmesh.types.BMesh, angle_rad: float, mat_index: int, segs: int = 8, tube_sides: int = 8, radius: float = 0.065) -> tuple[Vector, Vector]:
    """Build one curved pipe from the center hub outward/upward and return tip position."""
    # Path in local RZ plane: starts at hub (r=0.10, z=0.55) and curves up-out to (r=0.58, z=1.18)
    points = []
    for i in range(segs + 1):
        t = i / segs
        # Quarter-arc bend outward then slightly upward
        r = 0.10 + 0.48 * math.sin(t * math.pi * 0.5)
        z = 0.55 + 0.63 * (1.0 - math.cos(t * math.pi * 0.5))
        x = r * math.cos(angle_rad)
        y = r * math.sin(angle_rad)
        points.append(Vector((x, y, z)))

    rings = []
    for i, pt in enumerate(points):
        if i == 0:
            tangent = (points[1] - points[0]).normalized()
        elif i == len(points) - 1:
            tangent = (points[-1] - points[-2]).normalized()
        else:
            tangent = (points[i + 1] - points[i - 1]).normalized()

        up_ref = Vector((0, 0, 1)) if abs(tangent.z) < 0.9 else Vector((1, 0, 0))
        binorm = tangent.cross(up_ref).normalized()
        norm = binorm.cross(tangent).normalized()

        ring = []
        for s in range(tube_sides):
            a = 2.0 * math.pi * s / tube_sides
            offset = (binorm * math.cos(a) + norm * math.sin(a)) * radius
            ring.append(bm.verts.new(pt + offset))
        rings.append(ring)

    for i in range(len(rings) - 1):
        r0, r1 = rings[i], rings[i + 1]
        for s in range(tube_sides):
            ns = (s + 1) % tube_sides
            f = bm.faces.new((r0[s], r0[ns], r1[ns], r1[s]))
            f.material_index = mat_index

    cap = bm.faces.new(rings[-1])
    cap.material_index = mat_index
    return points[-1], (points[-1] - points[-2]).normalized()


def build_sprinkler() -> bpy.types.Object:
    bpy.ops.wm.read_factory_settings(use_empty=True)

    mesh = bpy.data.meshes.new("SprinklerMesh")
    obj = bpy.data.objects.new("Sprinkler", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj

    mats = [
        make_material("SprinklerBase", PALETTE["base"]),
        make_material("SprinklerPipe", PALETTE["pipe"]),
        make_material("SprinklerAccent", PALETTE["accent"]),
        make_material("SprinklerWater", PALETTE["water"]),
    ]
    for m in mats:
        obj.data.materials.append(m)

    bm = bmesh.new()

    # 1. Short ground base cylinder (z: 0.0 -> 0.35, radius 0.48)
    res = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=12,
        radius1=0.48, radius2=0.44, depth=0.35,
        matrix=Matrix.Translation((0, 0, 0.175)),
    )
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = 0

    # 2. Orange accent collar (z: 0.35 -> 0.45, radius 0.34)
    res = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=12,
        radius1=0.34, radius2=0.30, depth=0.10,
        matrix=Matrix.Translation((0, 0, 0.40)),
    )
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = 2

    # 3. Central vertical stem (z: 0.45 -> 0.85, radius 0.14)
    res = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=10,
        radius1=0.15, radius2=0.13, depth=0.40,
        matrix=Matrix.Translation((0, 0, 0.65)),
    )
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = 1

    # 4. Top cap (z: 0.85 -> 0.98)
    res = bmesh.ops.create_cone(
        bm, cap_ends=True, cap_tris=False, segments=10,
        radius1=0.16, radius2=0.06, depth=0.13,
        matrix=Matrix.Translation((0, 0, 0.915)),
    )
    for v in res["verts"]:
        for f in v.link_faces:
            f.material_index = 2

    # 5. Three curved pipes + water spray cones (reaching total height 2.0)
    spray_len = 0.82  # combined with tip z~1.18 -> max z <= 2.0
    for k in range(3):
        ang = k * (2.0 * math.pi / 3.0)
        tip, dir_vec = add_curved_pipe(bm, ang, mat_index=1)
        # Water cone: apex near pipe tip, wider flare outward/upward
        rot = dir_vec.to_track_quat("Z", "Y").to_matrix().to_4x4()
        center = tip + dir_vec * (spray_len * 0.5 + 0.02)
        res = bmesh.ops.create_cone(
            bm, cap_ends=True, cap_tris=False, segments=10,
            radius1=0.05, radius2=0.26, depth=spray_len,
            matrix=Matrix.Translation(center) @ rot,
        )
        for v in res["verts"]:
            for f in v.link_faces:
                f.material_index = 3

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()

    # Snap bottom to z=0 and scale uniformly so total height is exactly 2.0 studs
    bpy.context.view_layer.update()
    zs = [v.co.z for v in obj.data.vertices]
    min_z, max_z = min(zs), max(zs)
    height = max_z - min_z
    scale_factor = 2.0 / height
    for v in obj.data.vertices:
        v.co.x *= scale_factor
        v.co.y *= scale_factor
        v.co.z = (v.co.z - min_z) * scale_factor

    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

    tris = sum(max(0, len(p.vertices) - 2) for p in obj.data.polygons)
    final_zs = [v.co.z for v in obj.data.vertices]
    assert tris <= 10000, f"Too many triangles: {tris}"
    assert abs(min(final_zs)) < 1e-4 and abs(max(final_zs) - 2.0) < 1e-4, "Height/origin mismatch"
    print(f"Sprinkler built: {tris} triangles, height={max(final_zs):.3f}")
    return obj


def main() -> None:
    build_sprinkler()
    out_dir = os.path.dirname(os.path.abspath(__file__))
    out_path = os.path.join(out_dir, "blender-sprinkler.fbx")
    bpy.ops.export_scene.fbx(
        filepath=out_path,
        use_selection=True,
        apply_scale_options="FBX_SCALE_ALL",
    )
    print(f"Exported: {out_path}")


if __name__ == "__main__":
    main()

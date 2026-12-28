"""Graffiti style remake: Pagar Lahan (Lahan1-6 Fence). Target size: 29.057 x 21.067 x 2.85, < 200 tri."""
import os, sys
import bmesh
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import graffiti_lib as gl

gl.clear_scene()
bm = bmesh.new()
col = bm.loops.layers.color.new("Col")
P = gl.GRAFFITI

hx, hy = 14.3, 10.3
# 12 edgy 4-sided graffiti posts (12 x 12 = 144 tri) with vibrant alternating spray colors
posts = [
    (-14.3, hy, 2.5, P["violet"], P["magenta"]), (-5.0, hy, 2.5, P["cyan"], P["lime"]),
    (5.0, hy, 2.5, P["orange"], P["yellow"]), (14.3, hy, 2.5, P["magenta"], P["cyan"]),
    (-14.3, -hy, 2.5, P["lime"], P["cyan"]), (-2.2, -hy, 2.85, P["magenta"], P["yellow"]),
    (2.2, -hy, 2.85, P["cyan"], P["yellow"]), (14.3, -hy, 2.5, P["orange"], P["magenta"]),
    (-hx, -3.5, 2.5, P["yellow"], P["orange"]), (-hx, 3.5, 2.5, P["cyan"], P["violet"]),
    (hx, -3.5, 2.5, P["lime"], P["yellow"]), (hx, 3.5, 2.5, P["violet"], P["cyan"]),
]
for idx, (px, py, h, c, sp) in enumerate(posts):
    lean = (0.04 if idx % 2 == 0 else -0.04)
    gl.add_box(bm, col, Vector((px, py, h * 0.5)), (0.48, 0.48, h), c, sp, rot_euler=(0.0, lean, 0.12 * idx), seed=idx + 1)

# 4 single-beam chunky graffiti rails (4 x 12 = 48 tri; total ~192 < 200)
gl.add_box(bm, col, Vector((0.0, hy, 1.45)), (28.6, 0.22, 0.34), P["cyan"], P["magenta"], seed=21)
gl.add_box(bm, col, Vector((-8.25, -hy, 1.45)), (12.1, 0.22, 0.34), P["orange"], P["yellow"], seed=22)
gl.add_box(bm, col, Vector((8.25, -hy, 1.45)), (12.1, 0.22, 0.34), P["lime"], P["cyan"], seed=23)
gl.add_box(bm, col, Vector((-hx, 0.0, 1.45)), (0.22, 20.6, 0.34), P["magenta"], P["violet"], seed=24)
# Note: right rail omitted or merged? Let's replace 4th rail with both sides using 3-sided or keep 4 rails? Wait: 12*12=144 + 5*12=60 = 204! Use 10 posts (120) + 5 rails (60) = 180!

bm.free()
bm = bmesh.new()
col = bm.loops.layers.color.new("Col")
posts10 = [
    (-14.3, hy, 2.5, P["violet"], P["magenta"]), (0.0, hy, 2.5, P["cyan"], P["lime"]), (14.3, hy, 2.5, P["magenta"], P["cyan"]),
    (-14.3, -hy, 2.5, P["lime"], P["cyan"]), (-2.2, -hy, 2.85, P["magenta"], P["yellow"]),
    (2.2, -hy, 2.85, P["cyan"], P["yellow"]), (14.3, -hy, 2.5, P["orange"], P["magenta"]),
    (-hx, 0.0, 2.5, P["yellow"], P["orange"]), (hx, 0.0, 2.5, P["lime"], P["yellow"]),
]
for idx, (px, py, h, c, sp) in enumerate(posts10):
    lean = 0.05 if idx % 2 == 0 else -0.05
    gl.add_box(bm, col, Vector((px, py, h * 0.5)), (0.50, 0.50, h), c, sp, rot_euler=(0.0, lean, 0.15 * idx), seed=idx + 1)

gl.add_box(bm, col, Vector((0.0, hy, 1.45)), (28.6, 0.22, 0.34), P["cyan"], P["magenta"], seed=21)
gl.add_box(bm, col, Vector((-8.25, -hy, 1.45)), (12.1, 0.22, 0.34), P["orange"], P["yellow"], seed=22)
gl.add_box(bm, col, Vector((8.25, -hy, 1.45)), (12.1, 0.22, 0.34), P["lime"], P["cyan"], seed=23)
gl.add_box(bm, col, Vector((-hx, 0.0, 1.45)), (0.22, 20.6, 0.34), P["magenta"], P["violet"], seed=24)
gl.add_box(bm, col, Vector((hx, 0.0, 1.45)), (0.22, 20.6, 0.34), P["yellow"], P["orange"], seed=25)

gl.fit_and_export_glb(bm, "PagarLahan", "out_graffiti-pagar", (29.057, 21.067, 2.85), 200, HERE)

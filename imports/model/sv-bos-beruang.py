# sv-bos-beruang — BOS Beruang Raksasa (Stud-Voxel Rigged Heavy Boss), LihFolk Stud-Voxel pipeline.
# GLOW: strong
# BESAR: ±15 studs tinggi berdiri (S=0.25, ~60 voxels tall), hitam (#212121), bekas luka merah (#F44336 solid bright),
# mata kuning glow (#FFEB3B, ONE flat glow colour). Menacing stance, NOT chibi.
# Rig: root, body (hips/spine), head, jaw, armL_up/low, armR_up/low, legL_up/low, legR_up/low.
import bpy, math, os, sys
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
import brick_rig
OUT = os.path.join(HERE, "out_sv-bos-beruang")
REN = os.path.join(OUT, "render")
os.makedirs(REN, exist_ok=True)
ID = "sv-bos-beruang"

lo = np.array((-26.0, -0.5, -24.0))
hi = np.array((26.0, 62.5, 22.0))
n = (hi - lo).astype(int)
cx = lo[0] + .5 + np.arange(n[0]); cy = lo[1] + .5 + np.arange(n[1]); cz = lo[2] + .5 + np.arange(n[2])
X, Y, Z = np.meshgrid(cx, cy, cz, indexing="ij"); AX = np.abs(X)
col = np.zeros((*n, 3)); kind = np.zeros(n, np.int8)

def hx(h): return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
BLACK = hx("121214"); FURD = hx("212121"); FURM = hx("303034"); FURL = hx("424248")
SCAR = hx("f44336"); SCARD = hx("b71c1c"); CLAW = hx("b0bec5")
GLOW = {2: hx("ffeb3b")}  # ONE flat yellow glow colour on eyes

def put(m, rgb, k=1): col[m] = rgb; kind[m] = k
def sd_ell(c, r):
    px, py, pz = (X - c[0]) / r[0], (Y - c[1]) / r[1], (Z - c[2]) / r[2]
    k0 = np.sqrt(px * px + py * py + pz * pz)
    k1 = np.sqrt((px / r[0]) ** 2 + (py / r[1]) ** 2 + (pz / r[2]) ** 2) + 1e-9
    return k0 * (k0 - 1) / k1
def smin(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)
def box(x0, x1, y0, y1, z0, z1):
    return (AX > x0) & (AX < x1) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z1)
def cap(a, b, ra, rb):
    a = np.array(a, float); b = np.array(b, float); ab = b - a
    t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
    d = np.sqrt((X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2)
    return d <= ra + (rb - ra) * t
def chain(pts, radii):
    m = np.zeros(n, bool)
    for i in range(len(pts) - 1): m |= cap(pts[i], pts[i + 1], radii[i], radii[i + 1])
    return m

# Massive standing grizzly boss anatomy (~60 voxels = 15 studs tall)
d = sd_ell((0, 26.0, 2.0), (12.5, 13.5, 10.5))            # heavy lower torso
d = smin(d, sd_ell((0, 38.0, -1.0), (14.5, 10.5, 11.5)), 4.0)  # broad hunched shoulders
d = smin(d, sd_ell((0, 44.5, 2.5), (10.5, 6.5, 8.5)), 3.0)     # grizzly shoulder hump
d = smin(d, sd_ell((0, 46.5, -4.5), (8.5, 6.5, 7.0)), 2.5)     # thick neck
put(d < 0, FURD)
# Stepped fur bands across torso & shoulders
put((d < 0.8) & (d > -1.5) & ((np.floor(Y / 5) % 2) == 0), FURM)
put((d < 0) & (Y > 42.0), FURL)

# Massive skull + roaring snout + lower jaw + round ears + recessed yellow eyes
skull = sd_ell((0, 51.0, -6.5), (8.2, 7.4, 7.8)) < 0
muzzle = sd_ell((0, 49.5, -13.5), (4.6, 3.4, 5.2)) < 0
jaw = sd_ell((0, 44.8, -12.5), (4.0, 2.0, 4.6)) < 0
put(skull | muzzle, FURD)
put(jaw, BLACK)
put(box(0, 1.8, 49.5, 52.0, -19.0, -17.5), BLACK)  # nose
# Fangs inside roaring jaw
for sx in (1, -1):
    put(box(2.0, 3.0, 45.8, 47.6, -16.8, -15.6), CLAW)
    put(sd_ell((6.8 * sx, 57.5, -5.5), (2.6, 2.6, 1.8)) < 0, FURM)  # round bear ears
# Angry furrowed brow + glowing yellow eyes (recessed)
put(box(1.5, 6.8, 53.0, 55.2, -14.8, -10.5), FURM)
put(box(2.0, 5.6, 50.8, 53.2, -14.0, -11.5), BLACK)
put(box(2.5, 5.0, 51.2, 52.8, -14.2, -12.0), GLOW[2], k=2)

# Prominent jagged RED SCAR across chest & over right eye (SOLID bright red bricks per skill rule)
scar1 = chain([(-7.0, 32.0, -11.2), (0.0, 35.5, -12.5), (7.5, 39.0, -11.0)], [1.3, 1.4, 1.2])
scar2 = chain([(-4.5, 29.0, -10.8), (4.0, 33.0, -12.2)], [1.0, 1.0])
scar_face = chain([(2.2, 48.5, -14.2), (5.5, 54.5, -12.8)], [0.9, 0.8])
put((scar1 | scar2 | scar_face) & (kind == 1), SCAR)

# Massive arms in menacing forward-raised stance + 3 long claws per paw
for sx in (1, -1):
    arm_m = chain([(14.5 * sx, 39.0, -1.0), (19.0 * sx, 30.0, -7.5), (16.0 * sx, 22.0, -13.5)], [4.8, 4.0, 3.6])
    put(arm_m, FURD)
    put(arm_m & (Y > 31.0), FURM)
    for ci in (-2.0, 0.0, 2.0):
        put(cap((16.0 * sx + ci, 21.5, -15.5), (16.0 * sx + ci, 19.0, -19.5), 0.9, 0.3), CLAW)

# Thick planted legs + 3-toed clawed feet
for sx in (1, -1):
    leg_m = chain([(7.5 * sx, 17.5, 1.5), (8.2 * sx, 9.0, 0.0), (8.2 * sx, 2.0, -1.5)], [5.2, 4.4, 4.2])
    put(leg_m, FURD)
    put(box(4.2, 12.2, -0.5, 3.5, -6.5, 2.5), BLACK)
    for ci in (-2.4, 0.0, 2.4):
        put(box(abs(8.2 * sx + ci) - 0.8, abs(8.2 * sx + ci) + 0.8, -0.5, 2.5, -8.5, -6.0), CLAW)

# Short bear tail
put(sd_ell((0, 21.0, 12.5), (3.0, 3.0, 2.8)) < 0, BLACK)

col *= np.clip(.72 + .35 * (Y / 58.0), .70, 1.12)[..., None]
col = np.clip(col, 0, 1)
PAL = np.array([hx(h) for h in ("121214", "212121", "303034", "424248", "b0bec5", "b71c1c", "f44336")])
sol = kind == 1
col[sol] = PAL[np.argmin(((col[sol][:, None, :] - PAL[None]) ** 2).sum(-1), 1)]

solid = kind > 0
def lin(c): return np.where(c > .04045, ((c + .055) / 1.055) ** 2.4, c / 12.92)
def exposed(mask, ax, s):
    nb = np.roll(solid, -s, axis=ax); sl = [slice(None)] * 3; sl[ax] = -1 if s > 0 else 0; nb[tuple(sl)] = False
    return mask & ~nb

STUD_PNG = os.path.join(SKILL, "assets", "roblox_square_studs.png")
def build(name, mask):
    verts, faces, cols, uvs, nv = [], [], [], [], 0
    for ax in range(3):
        u, w = [k for k in range(3) if k != ax]
        for s in (1, -1):
            e = np.argwhere(exposed(mask, ax, s))
            if not len(e): continue
            base = lo + e; off = np.zeros(3); off[ax] = 1 if s > 0 else 0
            q, t = [], []
            for du, dw in ((0, 0), (1, 0), (1, 1), (0, 1)):
                dd = off.copy(); dd[u] = du; dd[w] = dw; q.append(base + dd)
                t.append(np.stack([(e[:, u] + du) / 8.0, (e[:, w] + dw) / 8.0], 1))
            q = np.stack(q, 1); t = np.stack(t, 1); k = len(e)
            idx = nv + np.arange(4 * k).reshape(k, 4)
            if not ((s > 0) != (ax == 1)):
                idx = idx[:, ::-1]; t = t[:, ::-1]; q = q[:, ::-1]; idx = nv + np.arange(4 * k).reshape(k, 4)
            verts.append(q.reshape(-1, 3)); faces.append(idx); nv += 4 * k; uvs.append(t.reshape(-1, 2))
            cols.append(np.repeat(col[e[:, 0], e[:, 1], e[:, 2]], 4, axis=0))
    Vt = np.concatenate(verts); Cv = np.concatenate(cols); UV = np.concatenate(uvs)
    Vb = np.stack([Vt[:, 0], Vt[:, 2], Vt[:, 1]], 1)
    me = bpy.data.meshes.new(name); me.from_pydata(Vb.tolist(), [], np.concatenate(faces).tolist())
    ca = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    ca.data.foreach_set("color", np.concatenate([lin(np.clip(Cv, 0, 1)), np.ones((len(Cv), 1))], 1).ravel())
    ul = me.uv_layers.new(name="UVMap")
    li = np.zeros(len(me.loops), np.int64); me.loops.foreach_get("vertex_index", li)
    ul.data.foreach_set("uv", UV[li].ravel())
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob); return ob

for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
body = build("BearBoss", kind == 1)
m = bpy.data.materials.new("Brick"); m.use_nodes = True
nt = m.node_tree; bs = nt.nodes["Principled BSDF"]; at = nt.nodes.new("ShaderNodeAttribute"); at.attribute_name = "Col"
bs.inputs["Roughness"].default_value = .6
tx = nt.nodes.new("ShaderNodeTexImage"); tx.image = bpy.data.images.load(STUD_PNG); tx.interpolation = "Linear"
tx.image.colorspace_settings.name = "Non-Color"
mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.blend_type = "OVERLAY"; mx.inputs["Factor"].default_value = 1
nt.links.new(at.outputs["Color"], mx.inputs[6]); nt.links.new(tx.outputs["Color"], mx.inputs[7]); nt.links.new(mx.outputs[2], bs.inputs["Base Color"])
body.data.materials.append(m); body["glow"] = False
for k, c in GLOW.items():
    if not (kind == k).any(): continue
    o = build("Glow%d" % k, kind == k)
    gm = bpy.data.materials.new("Glow%d" % k); gm.use_nodes = True; b2 = gm.node_tree.nodes["Principled BSDF"]
    cl = (*lin(c), 1); b2.inputs["Base Color"].default_value = cl; b2.inputs["Emission Color"].default_value = cl
    b2.inputs["Emission Strength"].default_value = 5.0; gm.diffuse_color = cl
    o.data.materials.append(gm); o.color = cl
print("VOX_OK", int((kind > 0).sum()), "bricks")

def B(x, y, z): return Vector((x, z, y))
def render_all():
    sc = bpy.context.scene
    ENG = "BLENDER_EEVEE" if "BLENDER_EEVEE" in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items.keys() else "BLENDER_EEVEE_NEXT"
    for sx in (1, -1):
        L = bpy.data.objects.new("EyeL%d" % sx, bpy.data.lights.new("EyeL%d" % sx, "POINT")); sc.collection.objects.link(L)
        L.data.energy = 1200; L.data.color = (1.0, .92, .23); L.location = B(3.8 * sx, 52.0, -15.5)
    for nm, e, rot in (("Sun", 2.8, (52, 0, -12)), ("FillL", 1.5, (62, 0, -80)), ("FillR", 1.7, (62, 0, 80)), ("Back", .9, (60, 0, 170))):
        L = bpy.data.objects.new(nm, bpy.data.lights.new(nm, "SUN")); sc.collection.objects.link(L)
        L.data.energy = e; L.rotation_euler = tuple(math.radians(v) for v in rot)
    sh = sc.display.shading; sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x = sc.render.resolution_y = 700
    sc.world = sc.world or bpy.data.worlds.new("W"); sc.world.color = (.75, .8, .9)
    me = bpy.data.meshes.new("G"); s = 2000
    me.from_pydata([(-s, -s, -.5), (s, -s, -.5), (s, s, -.5), (-s, s, -.5)], [], [(0, 1, 2, 3)])
    g = bpy.data.objects.new("Ground", me); sc.collection.objects.link(g)
    gm = bpy.data.materials.new("Gnd"); gm.use_nodes = True; gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.26, .4, .2, 1)
    me.materials.append(gm)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_end = 3000
    def view(name, tgt, dist, az, el):
        t = B(*tgt)
        dv = Vector((math.cos(math.radians(el)) * math.sin(math.radians(az)), -math.cos(math.radians(el)) * math.cos(math.radians(az)), math.sin(math.radians(el))))
        cam.location = t + dv * dist; cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
        p = os.path.join(REN, "%s_%s.png" % (ID, name))
        sc.render.engine = ENG; sc.render.film_transparent = False; sc.render.filepath = p; bpy.ops.render.render(write_still=True)
        sc.render.engine = "BLENDER_WORKBENCH"; sh.light = "FLAT"; sh.color_type = "OBJECT"; sh.show_shadows = False; sh.show_cavity = False
        g.hide_render = True; sc.render.film_transparent = True; sc.render.filepath = p[:-4] + "_mask.png"; bpy.ops.render.render(write_still=True)
        sc.render.film_transparent = False; keep = tuple(sc.world.color); sc.world.color = (0, 0, 0); sh.background_type = "WORLD"
        body.color = (0, 0, 0, 1); sc.render.filepath = p[:-4] + "_glow.png"; bpy.ops.render.render(write_still=True)
        sc.world.color = keep; g.hide_render = False
    for nm, a in (("rest_34", ((0, 30, -2), 165, -35, 14)), ("rest_side", ((0, 30, -2), 170, 90, 6)),
                  ("rest_front", ((0, 30, -6), 155, 0, 6)), ("rest_back", ((0, 30, 4), 165, 150, 16)),
                  ("face", ((0, 49, -12), 55, 0, 2)), ("head34", ((0, 49, -10), 65, -36, 10))):
        view(nm, *a)

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if "render" in argv: render_all()

RIG = [
    ("root", None, (0, 0, 0), (0, 6, 0)),
    ("body", "root", (0, 18, 2), (0, 44, -2)),
    ("head", "body", (0, 46, -4), (0, 56, -12)),
    ("jaw", "head", (0, 45, -8), (0, 45, -17)),
]
OVR = [((Y > 44) & (Z < -3) & (AX < 10) & (Y >= 46.8), "head"), ((Y <= 46.8) & (Y > 42) & (Z < -8) & (AX < 5), "jaw")]
for sx, sd in ((1, "L"), (-1, "R")):
    up_a, lw_a = f"arm{sd}_up", f"arm{sd}_low"
    RIG += [(up_a, "body", (14 * sx, 39, -1), (19 * sx, 30, -7.5)), (lw_a, up_a, (19 * sx, 30, -7.5), (16 * sx, 19, -19))]
    arm_m = (X * sx > 12) & (Y > 18) & (Y < 43)
    OVR += [(arm_m & (Y >= 30), up_a), (arm_m & (Y < 30), lw_a)]

    up_l, lw_l = f"leg{sd}_up", f"leg{sd}_low"
    RIG += [(up_l, "body", (8 * sx, 18, 1.5), (8 * sx, 9, 0)), (lw_l, up_l, (8 * sx, 9, 0), (8 * sx, 0.5, -2))]
    leg_m = (X * sx > 1.5) & (Y < 18.5)
    OVR += [(leg_m & (Y >= 9), up_l), (leg_m & (Y < 9), lw_l)]

brick_rig.S = 0.25; brick_rig.UVD = 8.0  # ~60 bricks * 0.25 = ~15 studs standing height
brick_rig.export(ID, OUT, lo, kind, col, RIG, OVR, glow=GLOW,
                 pose={"head": (15, 0, 0), "jaw": (20, 0, 0), "armL_up": (-35, 0, 0), "armR_up": (20, 0, 0), "legL_up": (-20, 0, 0)},
                 stud_png=STUD_PNG, render="render" in argv)
print("BL_OK")

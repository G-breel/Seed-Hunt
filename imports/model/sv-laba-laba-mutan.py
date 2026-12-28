# sv-laba-laba-mutan — Laba-laba Mutan (Stud-Voxel Rigged Creature), LihFolk Stud-Voxel pipeline.
# GLOW: subtle
# Ungu gelap (#4A148C), kaki hijau neon (#76FF03), ±5 studs (S=0.12, ~42 voxels), 8 jointed legs.
# Rig: root, body, head, 8 legs x 2 segments.
import bpy, math, os, sys
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
import brick_rig
OUT = os.path.join(HERE, "out_sv-laba-laba-mutan")
REN = os.path.join(OUT, "render")
os.makedirs(REN, exist_ok=True)
ID = "sv-laba-laba-mutan"

lo = np.array((-26.0, -0.5, -24.0))
hi = np.array((26.0, 26.5, 24.0))
n = (hi - lo).astype(int)
cx = lo[0] + .5 + np.arange(n[0]); cy = lo[1] + .5 + np.arange(n[1]); cz = lo[2] + .5 + np.arange(n[2])
X, Y, Z = np.meshgrid(cx, cy, cz, indexing="ij"); AX = np.abs(X)
col = np.zeros((*n, 3)); kind = np.zeros(n, np.int8)

def hx(h): return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
PURPD = hx("2b0a54"); PURP = hx("4a148c"); PURPL = hx("7b2cbf")
NEON = hx("76ff03"); NEOND = hx("4cb800"); BLACK = hx("12081c")
GLOW = {2: hx("76ff03")}

def put(m, rgb, k=1): col[m] = rgb; kind[m] = k
def sd_ell(c, r):
    px, py, pz = (X - c[0]) / r[0], (Y - c[1]) / r[1], (Z - c[2]) / r[2]
    k0 = np.sqrt(px * px + py * py + pz * pz)
    k1 = np.sqrt((px / r[0]) ** 2 + (py / r[1]) ** 2 + (pz / r[2]) ** 2) + 1e-9
    return k0 * (k0 - 1) / k1
def cap(a, b, ra, rb):
    a = np.array(a, float); b = np.array(b, float); ab = b - a
    t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
    d = np.sqrt((X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2)
    return d <= ra + (rb - ra) * t
def chain(pts, radii):
    m = np.zeros(n, bool)
    for i in range(len(pts) - 1): m |= cap(pts[i], pts[i + 1], radii[i], radii[i + 1])
    return m

# Stepped bulbous purple abdomen + thorax + forward head
abd = sd_ell((0, 13.0, 9.5), (9.0, 8.2, 9.5)) < 0
ceph = sd_ell((0, 9.5, -5.0), (6.5, 4.5, 6.5)) < 0
head = sd_ell((0, 10.0, -11.5), (5.6, 4.2, 4.8)) < 0
put(abd, PURP); put(abd & ((np.floor(Z / 3) % 2) == 0), PURPD)
put(abd & (Y > 17.5) & (AX < 3.5), PURPL)  # dorsal marking
put(ceph | head, PURPD)
put((ceph | head) & (Y > 11.5), PURP)

# 2 big + 4 small flush glowing neon eyes + fangs
for ex, ey, er in ((2.4, 10.2, 1.4), (1.0, 12.2, 0.9), (4.0, 11.0, 0.9)):
    for sx in (1, -1):
        put((X - sx * ex) ** 2 + (Y - ey) ** 2 + (Z + 15.6) ** 2 < (er + 0.8) ** 2, BLACK)
        put((X - sx * ex) ** 2 + (Y - ey) ** 2 + (Z + 16.0) ** 2 < er ** 2, GLOW[2], k=2)
for sx in (1, -1):
    put(chain([(2.2 * sx, 7.0, -15.0), (3.0 * sx, 4.0, -17.5), (2.2 * sx, 1.8, -16.5)], [1.2, 0.9, 0.5]), NEOND)

# 8 jointed neon-green legs (4 left, 4 right)
LEGS_SPEC = [(-8, -42), (-5, -14), (-2, 14), (1, 42)]
LEGM = []; LEGC = []
for s, sd in ((1, "L"), (-1, "R")):
    for i, (z0, ang) in enumerate(LEGS_SPEC):
        rad = math.radians(ang)
        A = (5.0 * s, 9.0, z0)
        K = (14.5 * s, 18.0, z0 + math.sin(rad) * 6.0)
        T = (22.0 * s, 0.8, z0 + math.sin(rad) * 11.0)
        m_leg = chain([A, K, T], [1.7, 1.5, 0.9])
        put(m_leg, NEON); put(m_leg & (Y < 5.0), NEOND)
        nm = f"leg{i+1}{sd}"
        LEGC.append([(nm + "_1", "body", A, K), (nm + "_2", nm + "_1", K, T)])
        LEGM.append(m_leg)

PAL = np.array([hx(h) for h in ("12081c", "2b0a54", "4a148c", "7b2cbf", "4cb800", "76ff03")])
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
body = build("Spider", kind == 1)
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
    for nm, e, rot in (("Sun", 2.8, (52, 0, -12)), ("FillL", 1.5, (62, 0, -80)), ("FillR", 1.7, (62, 0, 80)), ("Back", .9, (60, 0, 170))):
        L = bpy.data.objects.new(nm, bpy.data.lights.new(nm, "SUN")); sc.collection.objects.link(L)
        L.data.energy = e; L.rotation_euler = tuple(math.radians(v) for v in rot)
    sh = sc.display.shading; sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x = sc.render.resolution_y = 700
    sc.world = sc.world or bpy.data.worlds.new("W"); sc.world.color = (.75, .8, .9)
    me = bpy.data.meshes.new("G"); s = 1500
    me.from_pydata([(-s, -s, -.5), (s, -s, -.5), (s, s, -.5), (-s, s, -.5)], [], [(0, 1, 2, 3)])
    g = bpy.data.objects.new("Ground", me); sc.collection.objects.link(g)
    gm = bpy.data.materials.new("Gnd"); gm.use_nodes = True; gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.5, .5, .52, 1)
    me.materials.append(gm)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_end = 2000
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
    for nm, a in (("rest_34", ((0, 10, 0), 96, -35, 18)), ("rest_side", ((0, 10, 0), 96, 90, 8)),
                  ("rest_front", ((0, 10, -4), 85, 0, 8)), ("rest_back", ((0, 10, 2), 96, 150, 18)),
                  ("face", ((0, 10, -14), 38, 0, 4)), ("head34", ((0, 10, -10), 48, -35, 12))):
        view(nm, *a)

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if "render" in argv: render_all()

RIG = [("root", None, (0, 0, 0), (0, 4, 0)), ("body", "root", (0, 11, 10), (0, 10, -8)), ("head", "body", (0, 10, -8), (0, 10, -16))]
OVR = [((Z < -8) & (AX < 6.5) & (kind > 0), "head"), ((Z >= -8) & (AX < 9.5) & (kind > 0), "body")]
for c, m_leg in zip(LEGC, LEGM):
    RIG += c
    OVR += brick_rig.limb(X, Y, Z, m_leg & (kind > 0), c)

brick_rig.S = 0.12; brick_rig.UVD = 8.0  # ~44 bricks * 0.12 = ~5.3 studs span
brick_rig.export(ID, OUT, lo, kind, col, RIG, OVR, glow=GLOW,
                 pose={"head": (0, 15, 0), "leg1L_1": (0, 0, 25), "leg1L_2": (0, 0, -25), "leg3R_1": (0, 20, 0)},
                 stud_png=STUD_PNG, render="render" in argv)
print("BL_OK")

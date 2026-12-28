# sv-serigala-mutan — Serigala Mutan (Stud-Voxel Rigged Creature), LihFolk Stud-Voxel pipeline.
# GLOW: strong
# Abu gelap (#37474F), mata merah glow (#F44336, one flat glow colour), ±7.5 studs panjang (S=0.20, ~38 voxels).
# Rig: root, body (hips/spine), neck, head, jaw, 4 legs (up/low), tail.
import bpy, math, os, sys
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = r"C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel"
sys.path.insert(0, os.path.join(SKILL, "scripts"))
import brick_rig
OUT = os.path.join(HERE, "out_sv-serigala-mutan")
REN = os.path.join(OUT, "render")
os.makedirs(REN, exist_ok=True)
ID = "sv-serigala-mutan"

lo = np.array((-16.0, -0.5, -26.0))
hi = np.array((16.0, 28.5, 24.0))
n = (hi - lo).astype(int)
cx = lo[0] + .5 + np.arange(n[0])
cy = lo[1] + .5 + np.arange(n[1])
cz = lo[2] + .5 + np.arange(n[2])
X, Y, Z = np.meshgrid(cx, cy, cz, indexing="ij")
AX = np.abs(X)
col = np.zeros((*n, 3))
kind = np.zeros(n, np.int8)
stud = np.zeros(n, bool)
pid = np.zeros(n, np.int32)
lvl = np.zeros(n)

def hx(h): return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
FUR = hx("37474f")
FURD = hx("263238")
FURL = hx("546e7a")
DARK = hx("141a1e")
CLAW = hx("90a4ae")
GLOW = {2: hx("f44336")}  # ONE flat red glow colour

def put(m, rgb, k=1, st=True, p=0, l=0.0):
    col[m] = rgb; kind[m] = k; stud[m] = st; pid[m] = p; lvl[m] = l

def sd_ell(c, r):
    px, py, pz = (X - c[0]) / r[0], (Y - c[1]) / r[1], (Z - c[2]) / r[2]
    k0 = np.sqrt(px * px + py * py + pz * pz)
    k1 = np.sqrt((px / r[0]) ** 2 + (py / r[1]) ** 2 + (pz / r[2]) ** 2) + 1e-9
    return k0 * (k0 - 1) / k1

def smin(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)

def box(x0, x1, y0, y1, z0, z1):
    return (AX > x0) & (AX < x1) & (Y > y0) & (Y < y1) & (Z > z0) & (Z < z1)

def cap(a, b, ra, rb):
    a = np.array(a, float); b = np.array(b, float); ab = b - a
    t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1] + (Z - a[2]) * ab[2]) / ab.dot(ab), 0, 1)
    d = np.sqrt((X - a[0] - ab[0] * t) ** 2 + (Y - a[1] - ab[1] * t) ** 2 + (Z - a[2] - ab[2] * t) ** 2)
    return d <= ra + (rb - ra) * t

def chain(pts, radii):
    m = np.zeros(n, bool)
    for i in range(len(pts) - 1):
        m |= cap(pts[i], pts[i + 1], radii[i], radii[i + 1])
    return m

NEXT = [10]
def newid(): NEXT[0] += 1; return NEXT[0]

# Wolf anatomy: deep chest, tucked waist, muscular shoulders & haunches, thick neck
d = sd_ell((0, 13.5, -4.0), (6.4, 6.2, 7.5))             # ribcage
d = smin(d, sd_ell((0, 13.0, 6.5), (5.4, 5.0, 6.5)), 3.0)  # loin / hips
d = smin(d, sd_ell((0, 15.8, -8.5), (6.8, 6.2, 5.0)), 2.5) # scruff / shoulder hump
d = smin(d, sd_ell((0, 17.0, -13.0), (4.8, 4.8, 4.5)), 2.0) # thick neck
for sx in (1, -1):
    d = smin(d, sd_ell((4.5 * sx, 11.0, -6.5), (2.8, 4.5, 3.2)), 1.5)
    d = smin(d, sd_ell((4.2 * sx, 11.5, 8.0), (2.8, 4.8, 3.8)), 1.5)
put(d < 0, FUR, p=100, l=1)
put((d < 0) & (Y < 9.5), FURD, p=100, l=1)
put((d < 0) & (Y > 17.0) & (Z > -10) & (Z < 6), FURL, p=101, l=2)

# Jagged mutant spine spikes along back
for sz, sh in ((-9, 4.2), (-4, 4.8), (1, 4.2), (6, 3.4)):
    put(chain([(0, 18.0, sz), (0, 18.0 + sh, sz + 2.0)], [1.4, 0.4]), FURD, p=newid(), l=4)

# Legs (4 muscular legs + 3-toed paws with dark gaps)
for (lx, lz, yt) in ((4.8, -6.5, 11.5), (4.6, 8.0, 11.5)):
    # Upper & lower leg
    for sx in (1, -1):
        put(chain([(lx * sx, yt, lz), (lx * sx, 6.2, lz + 0.8), (lx * sx, 1.5, lz - 0.5)], [2.8, 2.1, 1.8]), FUR, p=newid(), l=1)
    # Paws with 3 claws & black toe slits
    put(box(lx - 2.4, lx + 2.4, -0.5, 2.0, lz - 2.8, lz + 1.5), FURD, p=newid(), l=1)
    for t in (-1.4, 0.0, 1.4):
        put(box(abs(lx + t) - 0.6, abs(lx + t) + 0.6, -0.5, 1.5, lz - 3.8, lz - 2.5), CLAW, st=False)
    put(box(lx - 0.8, lx - 0.2, -0.5, 2.0, lz - 3.5, lz - 1.5) | box(lx + 0.2, lx + 0.8, -0.5, 2.0, lz - 3.5, lz - 1.5), DARK, st=False)

# Head + snarling muzzle + jaw + pointed ears + recessed glowing red eyes
head = (sd_ell((0, 18.5, -16.5), (5.0, 4.6, 4.8)) < 0)
snout = (sd_ell((0, 17.5, -21.0), (2.8, 2.3, 4.2)) < 0)
jaw = (sd_ell((0, 14.8, -20.2), (2.4, 1.4, 3.6)) < 0)
put(head | snout, FUR, p=300, l=3)
put(jaw, FURD, p=301, l=2)
put(box(0, 1.2, 17.5, 19.5, -25.6, -24.2), DARK, st=False)  # nose
# Sharp white/grey fangs
for sx in (1, -1):
    put(box(1.5, 2.2, 15.6, 16.8, -23.8, -22.8), CLAW, st=False)
# Pointed ears
for y in range(21, 27):
    w = max(0.6, 2.0 * (1.0 - (y - 21) / 5.5))
    put((np.abs(AX - (3.4 + (y - 21) * 0.15)) < w) & (np.abs(Y - y) < 0.5) & (Z > -16.5) & (Z < -14.0), FURD, p=302, l=4)
# Eyes: recessed dark socket + one flat glowing red slit
put(box(2.0, 4.5, 18.5, 21.0, -20.8, -18.5), DARK, st=False)
put(box(2.5, 4.2, 19.0, 20.5, -21.2, -19.2), GLOW[2], k=2, st=False)

# Bushy raised tail
put(chain([(0, 14.5, 11.5), (0, 16.5, 16.5), (0, 19.5, 20.5), (0, 22.0, 22.0)], [2.4, 2.2, 1.8, 1.0]), FURD, p=400, l=2)

# Shading + palette snap (<=16 colours)
col *= np.clip(.70 + .42 * (Y / 26.0), .68, 1.15)[..., None]
col = np.clip(col, 0, 1)
PAL = np.array([hx(h) for h in ("141a1e", "263238", "37474f", "455a64", "546e7a", "78909c", "90a4ae")])
sol = kind == 1
cs = col[sol]
col[sol] = PAL[np.argmin(((cs[:, None, :] - PAL[None]) ** 2).sum(-1), 1)]

solid = kind > 0
def lin(c): return np.where(c > .04045, ((c + .055) / 1.055) ** 2.4, c / 12.92)
def exposed(mask, ax, s):
    nb = np.roll(solid, -s, axis=ax)
    sl = [slice(None)] * 3; sl[ax] = -1 if s > 0 else 0; nb[tuple(sl)] = False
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
body = build("Wolf", kind == 1)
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
        L.data.energy = 600; L.data.color = (1.0, .2, .15); L.location = B(3.2 * sx, 19.8, -22.5)
    for nm, e, rot in (("Sun", 2.8, (52, 0, -12)), ("FillL", 1.5, (62, 0, -80)), ("FillR", 1.7, (62, 0, 80)), ("Back", .9, (60, 0, 170))):
        L = bpy.data.objects.new(nm, bpy.data.lights.new(nm, "SUN")); sc.collection.objects.link(L)
        L.data.energy = e; L.rotation_euler = tuple(math.radians(v) for v in rot)
    sh = sc.display.shading; sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x = sc.render.resolution_y = 700
    sc.world = sc.world or bpy.data.worlds.new("W"); sc.world.color = (.75, .8, .9)
    me = bpy.data.meshes.new("G"); s = 1500
    me.from_pydata([(-s, -s, -.5), (s, -s, -.5), (s, s, -.5), (-s, s, -.5)], [], [(0, 1, 2, 3)])
    g = bpy.data.objects.new("Ground", me); sc.collection.objects.link(g)
    gm = bpy.data.materials.new("Gnd"); gm.use_nodes = True; gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.26, .4, .2, 1)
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
    for nm, a in (("rest_34", ((0, 12, -2), 92, -35, 16)), ("rest_side", ((0, 12, -2), 95, 90, 8)),
                  ("rest_front", ((0, 14, -10), 75, 0, 8)), ("rest_back", ((0, 12, 2), 90, 150, 18)),
                  ("face", ((0, 17.5, -20), 34, 0, 4)), ("head34", ((0, 17.5, -18), 42, -36, 10))):
        view(nm, *a)

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if "render" in argv: render_all()

RIG = [
    ("root", None, (0, 0, 0), (0, 4, 0)),
    ("body", "root", (0, 13, 8), (0, 15, -12)),
    ("head", "body", (0, 16, -12), (0, 18, -24)),
    ("jaw", "head", (0, 15, -16), (0, 15, -24)),
    ("tail", "body", (0, 15, 11), (0, 22, 22)),
]
OVR = [((Z > 11) & (AX < 4), "tail"), ((Z < -13) & (Y >= 16), "head"), ((Z < -16) & (Y < 16), "jaw")]
for sx, sd in ((1, "L"), (-1, "R")):
    for lz, fb in ((-6.5, "F"), (8.0, "B")):
        up, lw = f"leg{fb}{sd}_up", f"leg{fb}{sd}_low"
        RIG += [(up, "body", (4.8 * sx, 12, lz), (4.8 * sx, 6, lz)), (lw, up, (4.8 * sx, 6, lz), (4.8 * sx, 0.5, lz - 1))]
        leg = (X * sx > 1.5) & (Y < 11.5) & (np.abs(Z - lz) < 4.5)
        OVR += [(leg & (Y >= 6), up), (leg & (Y < 6), lw)]

brick_rig.S = 0.20; brick_rig.UVD = 8.0  # ~40 bricks * 0.20 = ~8 studs long
brick_rig.export(ID, OUT, lo, kind, col, RIG, OVR, glow=GLOW,
                 pose={"head": (15, 0, 0), "jaw": (25, 0, 0), "legFL_up": (25, 0, 0), "legBR_up": (-25, 0, 0), "tail": (-15, 0, 15)},
                 stud_png=STUD_PNG, render="render" in argv)
print("BL_OK")

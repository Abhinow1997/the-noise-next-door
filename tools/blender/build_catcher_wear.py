# The camper as the animal-control catcher (19 Dec 2026; CHANGE-BRIEF.md, "the camper comes as the catcher, with a
# net"): the author, "when all the city tasks are done the catcher should come using his van the same fat guy with a
# unifrom we can make and with pole to catch like a pole with a web at the end like the ones with bug cather", and of
# two looks shown as stills, "A: khaki uniform". He's still the camper (TiZeta's chubby man, chubby_boy.blend), his own
# body, face, rig and clips, which this doesn't touch. It makes:
#   - assets/characters/chubby_boy_catcher.png: his clothes, a copy of his own texture (cicciotto.png, packed in
#     chubby_boy.blend) with his red shirt a khaki uniform shirt (the officer's colour, c2ad80): a placket and five
#     buttons down its front, two chest pockets with flaps and buttons, a gold badge over his left pocket, a blue patch
#     with a pale paw on each upper arm; and his jeans olive uniform trousers (454f3b). Each keeps a softened shading of
#     its folds from his own. The shirt's old logo is patched over with the fabric under it first. His face, hair,
#     shoes and the atlas's other texels stay as they were. The game gives it to him as the cook's is given his
#     (catcher_wear.gd);
#   - assets/characters/catcher_wear.glb: his rig as it is in chubby_boy.blend, with no clips, and one mesh skinned to
#     his head bone, which the game moves onto his own skeleton (catcher_wear.gd): "Cap", a baseball cap in the van's
#     blue (2f5d7c), its crown fitted out over his head and hair, a brim out over his eyes and a white paw on its front.
#     His red beanie, which the raccoon wears in Level 2, is hidden by the game.
# Where on him each texel is comes from his body's triangles in his rest pose (`rasterize`), as the cook's builder does.
# The cap's crown is an ellipsoid pushed out to clear his head and hair by CAP_GAP, along each of its directions.
#
# Claude Code wrote this and ran it in a background Blender on chubby_boy.blend, which it opens and never saves: the
# rig and the clips stay as they are. With -t 1 (one thread), as every figure's script, so the .glb comes out the same
# every time. Run it from the repository's folder (Git Bash); set CATCHER_WEAR_OUT to a folder to write both files
# somewhere else (a test):
#   "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b -t 1 --factory-startup --disable-autoexec \
#       --python-exit-code 1 assets/characters/chubby_boy.blend --python tools/blender/build_catcher_wear.py
# then import (godot --headless --path . --import).

import bpy, bmesh, math, os
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.environ.get("CATCHER_WEAR_OUT") or os.path.join(REPO, "assets", "characters")
TEXTURE = "chubby_boy_catcher.png"
WEAR = "catcher_wear.glb"

RIG = bpy.data.objects["ChubbyBoy_rig"]
BODY = bpy.data.objects["ChubbyBoy"]
ME = BODY.data

# --- the numbers ---------------------------------------------------------------------------------------------------
# His clothes' colours (sRGB): the shirt, the trousers, the buttons, the badge, the patches and their paws.
SHIRT, TROUSERS, BUTTON = "c2ad80", "454f3b", "5a4630"
BADGE, BADGE_EDGE = "d8b24a", "8a6d22"
PATCH, PATCH_PAW = "2f5d7c", "e9e3d3"
# How much of his own shading his clothes keep (0 none, 1 all), and its limits.
FOLDS, FOLDS_LO, FOLDS_HI = 0.55, 0.55, 1.5
# In his rest pose, m over his soles (he faces -y; his right is -x). The front and back of his shirt: y beyond these.
FRONT_Y, BACK_Y = -0.09, 0.09
# The placket: half its width, its top and bottom; its five buttons' heights and their radius.
PLACKET, PLACKET_TOP, PLACKET_BOT = 0.014, 1.46, 1.04
BUTTONS_Z, BUTTON_R = (1.42, 1.34, 1.26, 1.18, 1.10), 0.008
# The two chest pockets: their middles each side, half their width, their bottom and top; the flap over each, and
# its button.
POCKET_X, POCKET_HALF, POCKET_BOT, POCKET_TOP = 0.095, 0.046, 1.22, 1.33
FLAP_BOT, FLAP_TOP, FLAP_BUTTON_Z = 1.30, 1.335, 1.312
# The badge over his left pocket (+x), a hexagon this far across its corners.
BADGE_AT, BADGE_R = (0.095, 1.37), 0.02
# The patches on his upper arms: beyond this far out, round this middle (y, z), this wide; the paw on each.
PATCH_OUT, PATCH_MID, PATCH_R, PAW_R = 0.24, (0.0, 1.26), 0.045, 0.016
# The old shirt's logo (image rows and columns, from the top), and how far down the fabric that covers it is taken from.
LOGO, LOGO_FROM = (782, 852, 88, 168), 70
# The cap: its crown's middle and its radii, how much higher its foot is at the front than at the back (per metre
# back), how far it clears his head and hair; its brim's reach, half its width, its droop and its thickness; the paw.
CAP_C, CAP_R, CAP_TILT, CAP_GAP = Vector((0.0, 0.008, 1.625)), Vector((0.112, 0.128, 0.098)), 0.24, 0.012
# Its crown's rings from its foot up, and how many sides each has.
CROWN_RINGS, CROWN_SIDES = 7, 28
TAU = math.tau
BRIM_OUT, BRIM_HALF, BRIM_DROP, BRIM_THICK = 0.095, 0.104, math.radians(9), 0.012
CAP, CAP_PAW = "2f5d7c", "f2efe6"
PAW_PAD, PAW_TOE = 0.024, 0.009
PAW_TOES = ((-0.028, 0.03), (-0.01, 0.042), (0.01, 0.042), (0.028, 0.03))

EXPORT = dict(export_format="GLB", export_yup=True, use_selection=True, export_apply=True, export_cameras=False,
              export_lights=False, export_materials="EXPORT", export_image_format="AUTO", export_skins=True,
              export_def_bones=True, export_morph=False, export_animations=False, export_reset_pose_bones=True,
              export_current_frame=False)


def enc(h):
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)], np.float32)


def lin(h):
    return [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in enc(h)]


# --- his clothes -----------------------------------------------------------------------------------------------------

def source():
    for n in ME.materials[0].node_tree.nodes:
        if n.type == "TEX_IMAGE":
            return n.image
    raise RuntimeError("his texture")


def rasterize(W, H):
    """Where on him, at rest, each texel of his clothes' material is (rows from the bottom, as Blender's pixels)."""
    ME.calc_loop_triangles()
    uvl = ME.uv_layers.active.data
    ml = BODY.matrix_local
    pos = np.full((H, W, 3), np.nan, np.float32)
    for tri in ME.loop_triangles:
        if ME.polygons[tri.polygon_index].material_index != 0:
            continue
        uvs = [uvl[l].uv for l in tri.loops]
        P = np.array([tuple(ml @ ME.vertices[v].co) for v in tri.vertices])
        X = np.array([u.x * W - 0.5 for u in uvs]); Y = np.array([u.y * H - 0.5 for u in uvs])
        x0, x1 = max(int(np.floor(X.min())), 0), min(int(np.ceil(X.max())), W - 1)
        y0, y1 = max(int(np.floor(Y.min())), 0), min(int(np.ceil(Y.max())), H - 1)
        d = (Y[1] - Y[2]) * (X[0] - X[2]) + (X[2] - X[1]) * (Y[0] - Y[2])
        if x1 < x0 or y1 < y0 or abs(d) < 1e-9:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
        l0 = ((Y[1] - Y[2]) * (gx - X[2]) + (X[2] - X[1]) * (gy - Y[2])) / d
        l1 = ((Y[2] - Y[0]) * (gx - X[2]) + (X[0] - X[2]) * (gy - Y[2])) / d
        l2 = 1 - l0 - l1
        m = (l0 >= -0.03) & (l1 >= -0.03) & (l2 >= -0.03)
        pp = l0[..., None] * P[0] + l1[..., None] * P[1] + l2[..., None] * P[2]
        pos[y0:y1 + 1, x0:x1 + 1][m] = pp[m]
    return pos


def clothes_texture():
    src = source()
    W, H = src.size
    px = np.array(src.pixels[:], np.float32).reshape(H, W, 4).copy()
    yy, xx = np.mgrid[0:H, 0:W]
    iy = (H - 1) - yy
    # the old shirt's logo, patched over with the fabric just under it
    a, b, c, d = LOGO
    px[(H - 1) - b + 1:(H - 1) - a + 1, c:d] = px[(H - 1) - (b + LOGO_FROM) + 1:(H - 1) - (a + LOGO_FROM) + 1, c:d]
    r, g, bl = px[..., 0], px[..., 1], px[..., 2]
    shirt = (xx < 460) & (iy > 440) & (((r > g * 1.6) & (r > bl * 1.6) & (r > 0.03)) | ((bl > r) & (bl > 0.05)))
    jeans = (xx > 440) & (iy > 520) & (iy < 990) & (bl > r * 1.1) & (bl > 0.04)
    lum = px[..., 0] * 0.3 + px[..., 1] * 0.59 + px[..., 2] * 0.11

    def dress(mask, col):
        f = np.clip(lum / max(lum[mask].mean(), 1e-4), FOLDS_LO, FOLDS_HI)
        f = 1.0 + (f - 1.0) * FOLDS
        for k in range(3):
            px[..., k][mask] = np.clip(col[k] * f[mask], 0, 1)

    dress(shirt, enc(SHIRT))
    dress(jeans, enc(TROUSERS))
    pos = rasterize(W, H)
    X, Y, Z = pos[..., 0], pos[..., 1], pos[..., 2]

    def paint(m, col):
        px[m, 0], px[m, 1], px[m, 2] = col[0], col[1], col[2]

    with np.errstate(invalid="ignore"):
        front = shirt & (Y < FRONT_Y)
        tall = (Z > PLACKET_BOT) & (Z < PLACKET_TOP)
        px[front & (np.abs(X) < PLACKET) & tall, :3] *= 0.82
        px[front & (np.abs(np.abs(X) - PLACKET) < 0.002) & tall, :3] *= 0.8
        for bz in BUTTONS_Z:
            paint(front & (np.hypot(X, Z - bz) < BUTTON_R), enc(BUTTON))
        for sx in (-1, 1):
            cx = sx * POCKET_X
            pocket = front & (np.abs(X - cx) < POCKET_HALF) & (Z > POCKET_BOT) & (Z < POCKET_TOP)
            px[pocket, :3] *= 0.9
            px[pocket & ((np.abs(np.abs(X - cx) - POCKET_HALF) < 0.003) | (Z < POCKET_BOT + 0.006)), :3] *= 0.78
            px[front & (np.abs(X - cx) < POCKET_HALF + 0.004) & (Z > FLAP_BOT) & (Z < FLAP_TOP), :3] *= 0.78
            paint(front & (np.hypot(X - cx, Z - FLAP_BUTTON_Z) < BUTTON_R * 0.85), enc(BUTTON))
        # the badge: a hexagon (its distance to its middle, measured as a hexagon's), its edge darker
        hx, hz = np.abs(X - BADGE_AT[0]), np.abs(Z - BADGE_AT[1])
        hexd = np.maximum(hz * 1.0, hx * 0.866 + hz * 0.5)
        paint(front & (hexd < BADGE_R * 0.866), enc(BADGE_EDGE))
        paint(front & (hexd < BADGE_R * 0.866 - 0.003), enc(BADGE))
        for sx in (-1, 1):
            arm = shirt & (sx * X > PATCH_OUT)
            d2 = np.hypot(Y - PATCH_MID[0], Z - PATCH_MID[1])
            paint(arm & (d2 < PATCH_R), enc(PATCH))
            paint(arm & (d2 < PAW_R), enc(PATCH_PAW))
    img = bpy.data.images.new("chubby_boy_catcher", W, H, alpha=True)
    img.pixels[:] = px.ravel()
    return img


# --- the cap ---------------------------------------------------------------------------------------------------------

def material(name, hexcol, rough=0.85):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    m.use_backface_culling = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = lin(hexcol) + [1.0]
    bsdf.inputs["Roughness"].default_value = rough
    return m


def head_tree():
    bm = bmesh.new(); bm.from_mesh(ME)
    bm.transform(BODY.matrix_local)
    tree = BVHTree.FromBMesh(bm)
    bm.free()
    return tree


def crown(bm, tree):
    # a dome of CROWN_RINGS rings of CROWN_SIDES from its foot up, and a point on top, built vertex by vertex and face by
    # face (so it's the same every time)
    rings = []
    for k in range(CROWN_RINGS):
        up = math.pi * 0.5 * k / CROWN_RINGS
        rings.append([bm.verts.new((math.cos(up) * math.cos(TAU * i / CROWN_SIDES),
                                    math.cos(up) * math.sin(TAU * i / CROWN_SIDES), math.sin(up)))
                      for i in range(CROWN_SIDES)])
    top = bm.verts.new((0.0, 0.0, 1.0))
    for k in range(CROWN_RINGS - 1):
        for i in range(CROWN_SIDES):
            j = (i + 1) % CROWN_SIDES
            bm.faces.new((rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]))
    for i in range(CROWN_SIDES):
        bm.faces.new((rings[-1][i], rings[-1][(i + 1) % CROWN_SIDES], top))
    for v in [v for v in bm.verts]:
        d = v.co.normalized()
        p = Vector((d.x * CAP_R.x, d.y * CAP_R.y, d.z * CAP_R.z))
        base = CAP_C + Vector((0, 0, -CAP_TILT * p.y))
        way = p.normalized()
        hit, _n, _i, _d = tree.ray_cast(base + way * 0.5, -way, 0.5)
        r = p.length
        if hit is not None:
            r = max(r, (hit - base).length + CAP_GAP)
        v.co = base + way * r
    for f in bm.faces:
        f.smooth = True
        f.material_index = 0


def brim(bm):
    zf = CAP_C.z + CAP_TILT * CAP_R.y
    yf = CAP_C.y - CAP_R.y + 0.03
    ring = []
    for i in range(17):
        t = math.pi * i / 16
        x = BRIM_HALF * math.cos(t)
        y = yf - (BRIM_OUT + 0.03) * math.sin(t)
        z = zf - (yf - y) * math.tan(BRIM_DROP) - 0.004 * (x / BRIM_HALF) ** 2
        ring.append(bm.verts.new((x, y, z)))
    # its underside BRIM_THICK below, and its edge round them (built face by face, so it's the same every time)
    under = [bm.verts.new(v.co - Vector((0, 0, BRIM_THICK))) for v in ring]
    bm.faces.new(ring)
    bm.faces.new(list(reversed(under)))
    for i in range(len(ring)):
        j = (i + 1) % len(ring)
        bm.faces.new((ring[j], ring[i], under[i], under[j]))


def paw(bm, at, normal):
    """A paw lying on the cap's front at `at`, facing out along `normal`, its toes up."""
    out = []
    shapes = [((0.0, 0.0), PAW_PAD)] + [(t, PAW_TOE) for t in PAW_TOES]
    rot = normal.to_track_quat("Z", "Y").to_matrix().to_4x4()
    place = Matrix.Translation(at) @ rot @ Matrix.Translation(Vector((0, -0.02, 0)))
    for (ox, oy), rad in shapes:
        res = bmesh.ops.create_circle(bm, cap_ends=True, radius=rad, segments=16 if rad > 0.01 else 10)
        for v in res["verts"]:
            v.co = place @ Vector((v.co.x + ox, v.co.y + oy, 0.0))
        for f in {f for v in res["verts"] for f in v.link_faces}:
            f.material_index = 1
            out.append(f)
    return out


def build_cap():
    tree = head_tree()
    bm = bmesh.new()
    crown(bm, tree)
    n_crown = len(bm.verts)
    brim(bm)
    # where the paw goes: the crown's front, up from his eyes
    me = bpy.data.meshes.new("CapCrown"); bm.to_mesh(me)
    probe = bpy.data.objects.new("CapProbe", me); bpy.context.scene.collection.objects.link(probe)
    bpy.context.view_layer.update()
    ctree = BVHTree.FromObject(probe, bpy.context.evaluated_depsgraph_get())
    way = Vector((0.0, -1.0, 0.75)).normalized()
    hit, _n, _i, _d = ctree.ray_cast(CAP_C + way * 0.5, -way, 0.6)
    bpy.data.objects.remove(probe); bpy.data.meshes.remove(me)
    paw(bm, (hit if hit else CAP_C + way * 0.13) + way * 0.003, way)
    # triangulated here, by fixed rules, so the export doesn't triangulate it its own way each time
    bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="FIXED", ngon_method="EAR_CLIP")
    me = bpy.data.meshes.new("Cap"); bm.to_mesh(me); bm.free()
    me.materials.append(material("CatcherCap", CAP))
    me.materials.append(material("CatcherCapPaw", CAP_PAW))
    o = bpy.data.objects.new("Cap", me)
    bpy.context.scene.collection.objects.link(o)
    o.parent = RIG
    o.matrix_parent_inverse = Matrix.Identity(4)
    g = o.vertex_groups.new(name="testa")
    g.add(list(range(len(me.vertices))), 1.0, "REPLACE")
    md = o.modifiers.new("Armature", "ARMATURE")
    md.object = RIG
    return o


def build():
    return clothes_texture(), [build_cap()]


def export(clothes, wear, folder):
    assert bpy.context.scene.render.threads == 1, "run Blender with -t 1, so the .glb comes out the same every time"
    clothes.filepath_raw = os.path.join(folder, TEXTURE)
    clothes.file_format = 'PNG'
    clothes.save()
    for o in bpy.context.view_layer.objects:
        o.select_set(o is RIG or o in wear)
    bpy.context.view_layer.objects.active = RIG
    bpy.ops.export_scene.gltf(filepath=os.path.join(folder, WEAR), **EXPORT)
    print("WROTE", os.path.join(folder, TEXTURE), os.path.join(folder, WEAR))


if __name__ == "__main__":
    clothes, wear = build()
    export(clothes, wear, OUT)

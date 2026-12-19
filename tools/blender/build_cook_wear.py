# The diner's cook's look (17 Dec 2026; CHANGE-BRIEF.md, "the cook's look"): the author, of the cook as first built
# (the low-poly man in his own grey sweater and jeans, a flat box on his chest and two on his head), "the design of the
# cook is soo bad the clothes and apron the hat"; of three looks shown as stills, "A: diner, paper cap". He's still the
# low-poly man (TiZeta's "Lowpoly man", CC BY 3.0), on his own rig and clips, which this doesn't touch. It makes:
#   - assets/characters/lowpoly_man_cook.png: his clothes, a copy of his own texture (OMO1, packed in lowpoly_man.blend)
#     with his sweater a white cook's jacket, two rows of dark buttons down its front and the edge of its overlap, and
#     his jeans black-and-white check trousers, each leg's checks round its own middle. Each garment keeps a softened
#     shading of its folds from his own (its ribs and the denim's fades blurred out). His hair, his shoes and the
#     atlas's other texels stay as they were. The game gives it to the cook as the camp gives the keeper his
#     (cook_wear.gd, campsite.gd `_retexture`);
#   - assets/characters/cook_wear.glb: his rig as it is in lowpoly_man.blend, with no clips, and two meshes skinned to
#     its bones, which the game moves onto the cook's own skeleton (cook_wear.gd):
#       "Apron", a navy waist apron with thin white stripes (a butcher's stripe) and a pocket across its front, wrapped
#       round his hips from his waist to his knees, its band round his waist tied in a bow at the small of his back, and
#       a white towel with two blue stripes tucked into its band at his left side, the side the camera sees as he
#       stands at his spot (cook.gd SPOT, facing the dumpster to the west);
#       "PaperHat", a folded paper diner's cap (a garrison cap): long from front to back, its two sides meeting in a
#       crease on top, a folded cuff round its foot with a navy stripe;
#     one material (CookWear), its texture a small atlas made here, packed in the .glb (the game's import extracts it,
#     as it does every .glb's).
# Fitting: everything is fitted to his body in his rest pose. The apron follows the outline of his hips round its top,
# and below them it hangs, never tucking in between his legs (each row at least as wide as the one above it), flaring
# out a little toward the hem. Its weights: at its top, his own body's nearest weights (his pelvis and belly); down its
# hanging part, his pelvis giving way to his thighs by JOIN_TOP..JOIN_BOT, each side to its own thigh, so a stride
# swings it and his knee stays behind it. The cap is weighted to his head alone. Anything that comes nearer his
# body than its gap is pushed out to it.
#
# Claude Code wrote this and ran it in a background Blender on lowpoly_man.blend, which it opens and never saves: the
# rig and the clips stay as they are. With -t 1 (one thread), as every figure's script, so the .glb comes out the
# same every time. Run it from the repository's folder (Git Bash); set COOK_WEAR_OUT to a folder to write both files
# somewhere else (a test):
#   "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b -t 1 --factory-startup --disable-autoexec \
#       --python-exit-code 1 assets/characters/lowpoly_man.blend --python tools/blender/build_cook_wear.py
# then import (godot --headless --path . --import).

import bpy, bmesh, math, os
import numpy as np
from mathutils import Vector, Matrix
from mathutils.kdtree import KDTree
from mathutils.bvhtree import BVHTree

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.environ.get("COOK_WEAR_OUT") or os.path.join(REPO, "assets", "characters")
TEXTURE = "lowpoly_man_cook.png"
WEAR = "cook_wear.glb"

RIG = bpy.data.objects["LowpolyMan_rig"]
BODY = bpy.data.objects["LowpolyMan"]
ME = BODY.data
BONES = {b.name for b in RIG.data.bones}
GROUPS = {g.index: g.name for g in BODY.vertex_groups}
ARM = ("bicipite", "avambraccio", "mano", "spalla", "dita")

# --- the numbers ---------------------------------------------------------------------------------------------------
# The middle his apron's outline is measured round (x, y), in Blender's axes (he faces -y; his right, the _L bones, -x).
CENTRE = Vector((0.0, 0.012))
# The apron: its top and its hem (m over his soles), how far round him it wraps each way from the front (deg), how far
# off his body it sits at its top and how much further out at its hem, and how thick it is.
APRON_TOP, APRON_BOT, APRON_WRAP = 1.015, 0.52, 118.0
APRON_OFF, APRON_FLARE, APRON_THICK = 0.014, 0.04, 0.005
# Where its hanging part goes over from his pelvis to his thighs, and how wide the middle where it shares them is.
JOIN_TOP, JOIN_BOT, JOIN_MIDDLE = 0.97, 0.80, 0.07
# Its band, round his waist; the bow at his back.
BAND_LO, BAND_HI, BAND_OFF = 0.995, 1.03, 0.02
BOW_Z = 1.012
# how far out from his back the bow stands: past the band's outside (BAND_OFF and its 4 mm)
BOW_OUT = 0.03
# The towel: round from his front toward his left (deg), its top and bottom, how wide (deg round him).
TOWEL_AT, TOWEL_TOP, TOWEL_BOT, TOWEL_WIDE = 58.0, 1.04, 0.72, 34.0
# The paper cap: the foot of it over his soles, how far off his head, its height (more at its two ends).
CAP_FOOT, CAP_OFF, CAP_HIGH, CAP_ENDS = 1.728, 0.010, 0.074, 0.022
HEAD_C = Vector((0.0, 0.014))

# His clothes' colours (sRGB) and the check's size (m).
JACKET, COLLAR, BUTTON = "e9e5dc", "d5d1c8", "2e3036"
CHECK_DARK, CHECK_LIGHT, CHECK = "2b2c30", "d8d5ce", 0.03
BUTTONS_X = (-0.045, 0.045)
BUTTONS_Z = (1.42, 1.345, 1.27, 1.195, 1.12)
BUTTON_R = 0.0105
# The wear's colours.
NAVY, WHITE, TOWEL_BLUE = "243252", "eeebe4", "4f73b8"

# The wear atlas (ATLAS px square) and its regions (u0, v0, u1, v1).
ATLAS = 512
R_APRON = (0.0, 0.25, 0.75, 1.0)
R_WHITE = (0.75, 0.75, 1.0, 1.0)
R_CUFF = (0.75, 0.5, 1.0, 0.75)
R_TOWEL = (0.75, 0.25, 1.0, 0.5)
R_NAVY = (0.0, 0.0, 0.5, 0.25)

EXPORT = dict(export_format="GLB", export_yup=True, use_selection=True, export_apply=True, export_cameras=False,
              export_lights=False, export_materials="EXPORT", export_image_format="AUTO", export_skins=True,
              export_def_bones=True, export_morph=False, export_animations=False, export_reset_pose_bones=True,
              export_current_frame=False)


# --- his body, for fitting and weights -----------------------------------------------------------------------------

def _vw(v):
    return {GROUPS[g.group]: g.weight for g in v.groups if g.weight > 0.0}


VERTS = [(v.co.copy(), _vw(v)) for v in ME.vertices]


def _is_arm(w):
    return sum(x for n, x in w.items() if n.startswith(ARM)) > 0.25


TRUNK = [i for i, (p, w) in enumerate(VERTS) if not _is_arm(w)]
KD = KDTree(len(TRUNK))
for i in TRUNK:
    KD.insert(VERTS[i][0], i)
KD.balance()
BVH = BVHTree.FromPolygons([v.co for v in ME.vertices], [tuple(p.vertices) for p in ME.polygons])


def smooth(t):
    t = min(max(t, 0.0), 1.0)
    return t * t * (3 - 2 * t)


def body_weights(p, k=6):
    """His body's weights near p (not his arms'), by inverse distance."""
    acc = {}
    for co, i, d in KD.find_n(p, k):
        f = 1.0 / (d + 0.01) ** 2
        for n, x in VERTS[i][1].items():
            if n in BONES:
                acc[n] = acc.get(n, 0.0) + x * f
    s = sum(acc.values())
    return {n: x / s for n, x in acc.items() if x / s > 0.01}


def mix(a, b, t):
    # sorted: a set's order changes from run to run (Python hashes strings afresh each time), and with it the order
    # of the vertex groups and the .glb's bytes
    out = {n: a.get(n, 0.0) * (1 - t) + b.get(n, 0.0) * t for n in sorted(set(a) | set(b))}
    s = sum(out.values())
    return {n: x / s for n, x in out.items() if x / s > 0.005}


def hang_weights(p):
    """Down a hanging panel: his pelvis giving way to his thighs, each side to its own."""
    t = smooth((JOIN_TOP - p.z) / (JOIN_TOP - JOIN_BOT))
    right = min(max(0.5 - p.x / JOIN_MIDDLE, 0.0), 1.0)
    hang = {"bacino": 1 - t + 1e-6, "gamba_L": t * right + 1e-6, "gamba_R": t * (1 - right) + 1e-6}
    return mix(body_weights(p), hang, smooth((1.0 - p.z) / 0.12))


def fit_out(p, gap):
    loc, nor, i, d = BVH.find_nearest(p)
    if loc is not None and (p - loc).dot(nor) < gap:
        return loc + nor * gap
    return p


def hull2d(pts):
    pts = sorted(set(pts))
    if len(pts) < 3:
        return pts

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lo, up = [], []
    for p in pts:
        while len(lo) >= 2 and cross(lo[-2], lo[-1], p) <= 0:
            lo.pop()
        lo.append(p)
    for p in reversed(pts):
        while len(up) >= 2 and cross(up[-2], up[-1], p) <= 0:
            up.pop()
        up.append(p)
    return lo[:-1] + up[:-1]


EDGES = [tuple(e.vertices) for e in ME.edges]
TRUNK_SET = set(TRUNK)


def outline(z, all_verts=False):
    """His outline at height z: the hull of where his mesh's edges cross it (not his arms', unless all_verts)."""
    pts = []
    for a, b in EDGES:
        if not all_verts and (a not in TRUNK_SET or b not in TRUNK_SET):
            continue
        pa, pb = VERTS[a][0], VERTS[b][0]
        if (pa.z - z) * (pb.z - z) <= 0 and pa.z != pb.z:
            t = (z - pa.z) / (pb.z - pa.z)
            pts.append((pa.x + (pb.x - pa.x) * t, pa.y + (pb.y - pa.y) * t))
    return hull2d(pts)


def reach(poly, c, d):
    """How far from c along d to the outline poly."""
    best = 0.0
    for i in range(len(poly)):
        a = Vector(poly[i]); e = Vector(poly[(i + 1) % len(poly)]) - a
        den = -d.x * e.y + d.y * e.x
        if abs(den) < 1e-12:
            continue
        r = a - c
        t = (-r.x * e.y + r.y * e.x) / den
        s = (d.x * r.y - d.y * r.x) / den
        if t > 0 and -1e-6 <= s <= 1 + 1e-6:
            best = max(best, t)
    return best


def way(th_deg):
    th = math.radians(th_deg)
    return Vector((math.sin(th), -math.cos(th)))


# --- building the meshes -------------------------------------------------------------------------------------------

def uvr(rect, u, v):
    return Vector((rect[0] + (rect[2] - rect[0]) * u, rect[1] + (rect[3] - rect[1]) * v))


class Piece:
    """One mesh of the wear, built of grids, each made solid, all skinned to his rig."""

    def __init__(self, name):
        self.name = name
        self.bm = bmesh.new()
        self.deform = self.bm.verts.layers.deform.verify()
        self.uv = self.bm.loops.layers.uv.verify()
        self.groups = []

    def group(self, n):
        if n not in self.groups:
            self.groups.append(n)
        return self.groups.index(n)

    def grid(self, rows, uvs, weights, thick, closed=False, out=None):
        """A surface of rows of points, made `thick` (out the way `out(p)` points, on the whole), its vertices skinned;
        `closed`, its last column is its first again. Its faces are laid down in a fixed order, so the mesh comes out
        the same every run (bmesh.ops.solidify lays its rims down in a different order each time)."""
        nr, nc = len(rows), len(rows[0])
        m = nc - 1 if closed else nc

        def at(i, j):
            return rows[min(max(i, 0), nr - 1)][j % m if closed else min(max(j, 0), nc - 1)]
        normals, lean = [], 0.0
        for i in range(nr):
            row = []
            for j in range(m):
                n = (at(i, j + 1) - at(i, j - 1)).cross(at(i + 1, j) - at(i - 1, j))
                n = n.normalized() if n.length > 1e-12 else Vector((0, 0, 1))
                if out:
                    lean += n.dot(out(rows[i][j]))
                row.append(n)
            normals.append(row)
        sign = -1.0 if lean < 0 else 1.0
        shells = []
        for k in (0, 1):
            shell = []
            for i in range(nr):
                r = []
                for j in range(m):
                    v = self.bm.verts.new(rows[i][j] + normals[i][j] * (sign * thick * k))
                    for n, x in weights[i][j].items():
                        v[self.deform][self.group(n)] = x
                    r.append(v)
                shell.append(r + [r[0]] if closed else r)
            shells.append(shell)
        inner, outer = shells
        faces = []

        def face(corners, shell):
            f = self.bm.faces.new([shell[i][j] for i, j in corners])
            for l, (i, j) in zip(f.loops, corners):
                l[self.uv].uv = uvs[i][j]
            faces.append(f)
        for i in range(nr - 1):
            for j in range(nc - 1):
                quad = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
                face(quad, inner)
                face(list(reversed(quad)), outer)
        # its rims, round its edges
        rims = [((0, j), (0, j + 1)) for j in range(nc - 1)] + [((nr - 1, j + 1), (nr - 1, j)) for j in range(nc - 1)]
        if not closed:
            rims += [((i + 1, 0), (i, 0)) for i in range(nr - 1)] + [((i, nc - 1), (i + 1, nc - 1)) for i in range(nr - 1)]
        for a, b in rims:
            f = self.bm.faces.new([inner[a[0]][a[1]], outer[a[0]][a[1]], outer[b[0]][b[1]], inner[b[0]][b[1]]])
            for l, (i, j) in zip(f.loops, (a, a, b, b)):
                l[self.uv].uv = uvs[i][j]
            faces.append(f)
        # wound as laid down, the inner shell faces along its normals (du x dv), the way it's made thick when `sign` is
        # -1; so when it's made thick the other way, every face is turned round, and the shell faces outward
        if sign > 0:
            bmesh.ops.reverse_faces(self.bm, faces=faces)

    def finish(self, material):
        me = bpy.data.meshes.new(self.name)
        self.bm.normal_update()
        self.bm.to_mesh(me)
        self.bm.free()
        for p in me.polygons:
            p.use_smooth = True
        ob = bpy.data.objects.new(self.name, me)
        bpy.context.scene.collection.objects.link(ob)
        for n in self.groups:
            ob.vertex_groups.new(name=n)
        me.materials.append(material)
        ob.parent = RIG
        ob.modifiers.new("Armature", 'ARMATURE').object = RIG
        return ob


def out_hips(p):
    return Vector((p.x - CENTRE.x, p.y - CENTRE.y, 0.0))


def out_back(p):
    return Vector((0.0, 1.0, 0.0))


def out_head(p):
    return p - Vector((HEAD_C.x, HEAD_C.y, CAP_FOOT - 0.02))


def apron_rows(top, bot, th_from, th_to, rows, cols):
    """The apron's surface: round his hips' outline at its top, hanging below them, flaring to its hem."""
    pts, base = [], None
    for i in range(rows + 1):
        t = i / rows
        z = top + (bot - top) * t
        poly = outline(z)
        row, rb = [], []
        for j in range(cols + 1):
            d = way(th_from + (th_to - th_from) * j / cols)
            r = reach(poly, CENTRE, d) if len(poly) >= 3 else 0.0
            if base is not None and z < 0.93:
                r = max(r, base[j] * 0.995)
            rb.append(r)
            o = APRON_OFF + APRON_FLARE * smooth(t) ** 1.2
            row.append(Vector((CENTRE.x + d.x * (r + o), CENTRE.y + d.y * (r + o), z)))
        base = rb
        pts.append(row)
    return pts


def build_apron(material):
    piece = Piece("Apron")
    rows, cols = 18, 28
    pts = apron_rows(APRON_TOP, APRON_BOT, -APRON_WRAP, APRON_WRAP, rows, cols)
    pts = [[fit_out(p, 0.010) if p.z > 0.9 else p for p in r] for r in pts]
    piece.grid(pts, [[uvr(R_APRON, j / cols, 1 - i / rows) for j in range(cols + 1)] for i in range(rows + 1)],
               [[hang_weights(p) for p in r] for r in pts], APRON_THICK, out=out_hips)
    # its band, all the way round his waist
    cols = 48
    band = []
    for z in (BAND_HI, BAND_LO):
        poly = outline(z)
        row = []
        for j in range(cols + 1):
            d = way(-180 + 360 * j / cols)
            r = reach(poly, CENTRE, d) + BAND_OFF
            row.append(fit_out(Vector((CENTRE.x + d.x * r, CENTRE.y + d.y * r, z)), BAND_OFF * 0.8))
        band.append(row)
    piece.grid(band, [[uvr(R_NAVY, j / cols, 1 - i) for j in range(cols + 1)] for i in range(2)],
               [[body_weights(p) for p in r] for r in band], 0.004, closed=True, out=out_hips)
    # the bow at the small of his back: two loops standing out, two tails hanging
    y = CENTRE.y + reach(outline(BOW_Z), CENTRE, Vector((0, 1))) + BOW_OUT
    for side in (-1, 1):
        outer = [Vector((side * (0.006 + 0.04 * (0.5 - 0.5 * math.cos(2 * math.pi * k / 12))), y + 0.004,
                         BOW_Z + 0.018 * math.sin(2 * math.pi * k / 12))) for k in range(13)]
        inner = [Vector((p.x * 0.55 + side * 0.004, y + 0.01, BOW_Z + (p.z - BOW_Z) * 0.4)) for p in outer]
        loop = [outer, inner]
        piece.grid(loop, [[uvr(R_NAVY, k / 12, 1 - i) for k in range(13)] for i in range(2)],
                   [[body_weights(p) for p in r] for r in loop], 0.004, closed=True, out=out_back)
        tail = [[Vector((side * (0.008 + 0.012 * s + 0.03 * h), y + 0.006 + 0.01 * h, BOW_Z - 0.13 * h)) for s in (0, 1)]
                for h in (0, 0.33, 0.66, 1)]
        piece.grid(tail, [[uvr(R_NAVY, s, 1 - h) for s in (0, 1)] for h in (0, 0.33, 0.66, 1)],
                   [[body_weights(p) for p in r] for r in tail], 0.003, out=out_back)
    # the towel, lying on the apron where it hangs, folded over the band at its top
    cols, nrows = 6, 10
    full = apron_rows(APRON_TOP, APRON_BOT, TOWEL_AT - TOWEL_WIDE / 2, TOWEL_AT + TOWEL_WIDE / 2, 40, cols)
    zs = [r[0].z for r in full]
    towel = []
    for i in range(nrows + 1):
        t = i / nrows
        z = TOWEL_TOP + (TOWEL_BOT - TOWEL_TOP) * t
        k = min(range(len(zs)), key=lambda q: abs(zs[q] - z))
        row = []
        for j in range(cols + 1):
            p = full[k][j]
            d = Vector((p.x - CENTRE.x, p.y - CENTRE.y)).normalized()
            o = 0.012 + (0.014 if t < 0.1 else 0.0) + 0.006 * math.sin(math.pi * j / cols)
            row.append(Vector((p.x + d.x * o, p.y + d.y * o, z)))
        towel.append(row)
    piece.grid(towel, [[uvr(R_TOWEL, j / cols, 1 - i / nrows) for j in range(cols + 1)] for i in range(nrows + 1)],
               [[hang_weights(p) for p in r] for r in towel], 0.006, out=out_hips)
    return piece.finish(material)


def build_cap(material):
    """The folded paper cap: long front to back, its sides meeting in a crease on top, bulging a little as paper does;
    a cuff round its foot."""
    piece = Piece("PaperHat")
    cols = 40
    poly = outline(CAP_FOOT + 0.008, all_verts=True)
    ring = []
    for j in range(cols):
        d = way(360.0 * j / cols)
        ring.append((d, reach(poly, HEAD_C, d) + CAP_OFF))
    ry = max(r * abs(d.y) for d, r in ring)
    rows = []
    for i in range(9):
        t = i / 8
        row = []
        for d, r in ring:
            px, py = d.x * r, d.y * r
            h = CAP_HIGH + CAP_ENDS * (abs(py) / ry) ** 2
            row.append(Vector((HEAD_C.x + px * (1 - t ** 1.8) * (1 + 0.10 * math.sin(math.pi * t)),
                               HEAD_C.y + py * (1 - 0.08 * t ** 2), CAP_FOOT + h * t)))
        rows.append(row + [row[0]])
    head = {"testa": 1.0}
    piece.grid(rows, [[uvr(R_WHITE, j / cols, 1 - i / 8) for j in range(cols + 1)] for i in range(9)],
               [[head for p in r] for r in rows], 0.0025, closed=True, out=out_head)
    cuff = []
    for dz in (-0.004, 0.026):
        row = [Vector((HEAD_C.x + d.x * (r + 0.004), HEAD_C.y + d.y * (r + 0.004), CAP_FOOT + dz)) for d, r in ring]
        cuff.append(row + [row[0]])
    piece.grid(cuff, [[uvr(R_CUFF, j / cols, 1 - i) for j in range(cols + 1)] for i in range(2)],
               [[head for p in r] for r in cuff], 0.003, closed=True, out=out_head)
    return piece.finish(material)


# --- the textures --------------------------------------------------------------------------------------------------

W = H = 1024


def hexc(h):
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)


def islands():
    """Each polygon of his textured material, by its island of the atlas: 1 hair or shoes, 2 his body's, 3 a sleeve,
    4 his collar, 5 his trousers."""
    bm = bmesh.new(); bm.from_mesh(ME)
    uv = bm.loops.layers.uv.active
    names = [s.material.name for s in BODY.material_slots]
    seen, kind = set(), {}
    for f in bm.faces:
        if f.index in seen or names[f.material_index] != "LowpolyMan":
            continue
        stack, isl = [f], []
        seen.add(f.index)
        while stack:
            g = stack.pop(); isl.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h.index in seen or h.material_index != g.material_index:
                        continue
                    if all(([l[uv].uv for l in g.loops if l.vert == v][0]
                            - [l[uv].uv for l in h.loops if l.vert == v][0]).length < 1e-4 for v in e.verts):
                        seen.add(h.index); stack.append(h)
        ps = [v.co for g in isl for v in g.verts]
        cz = sum(p.z for p in ps) / len(ps)
        cx = sum(abs(p.x) for p in ps) / len(ps)
        c = 1 if (cz > 1.58 or cz < 0.08) else 4 if (1.47 < cz < 1.56 and len(isl) < 60) else \
            3 if (cx > 0.14 and cz > 0.8) else 2 if cz > 1.0 else 5
        for g in isl:
            kind[g.index] = c
    bm.free()
    return kind


def rasterize():
    """For each texel of the atlas, the island it's in and where on him it is (his rest pose)."""
    kind = islands()
    ME.calc_loop_triangles()
    uvl = ME.uv_layers.active.data
    cls = np.zeros((H, W), np.int8)
    pos = np.zeros((H, W, 3), np.float32)
    for tri in ME.loop_triangles:
        c = kind.get(tri.polygon_index)
        if c is None:
            continue
        uvs = [uvl[l].uv for l in tri.loops]
        P = np.array([tuple(ME.vertices[v].co) for v in tri.vertices])
        X = np.array([u.x * W - 0.5 for u in uvs]); Y = np.array([(1 - u.y) * H - 0.5 for u in uvs])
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
        cls[y0:y1 + 1, x0:x1 + 1][m] = c
        pos[y0:y1 + 1, x0:x1 + 1][m] = pp[m]
    return cls, pos


def blur(a, r):
    def bx(a):
        c = np.cumsum(np.pad(a, ((0, 0), (r + 1, r)), mode='edge'), axis=1)
        return (c[:, 2 * r + 1:] - c[:, :-2 * r - 1]) / (2 * r + 1)
    return bx(bx(a).T).T


def dilate(img, filled, n):
    img = img.copy(); filled = filled.copy()
    for _ in range(n):
        acc = np.zeros_like(img); cnt = np.zeros(filled.shape, np.float32)
        for sh in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            f = np.roll(filled, sh, (0, 1))
            acc += np.roll(img, sh, (0, 1)) * f[..., None]; cnt += f
        grow = (~filled) & (cnt > 0)
        img[grow] = acc[grow] / cnt[grow][..., None]
        filled = filled | grow
    return img, filled


def read_image(img):
    return np.flipud(np.array(img.pixels[:], np.float32).reshape(img.size[1], img.size[0], 4)).copy()


def new_image(arr, name):
    img = bpy.data.images.new(name, arr.shape[1], arr.shape[0], alpha=True)
    img.pixels = np.flipud(arr).ravel().tolist()
    return img


def clothes_texture():
    orig = read_image(bpy.data.images["OMO1.PNG"])
    cls, pos = rasterize()
    rgb = orig[..., :3]
    lum = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]
    out = orig.copy()
    x, y, z = pos[..., 0], pos[..., 1], pos[..., 2]

    def folds(mask, strength):
        """His garment's shading, its ribs blurred out, softened toward its colour."""
        mf = mask.astype(np.float32)
        lb = blur(lum * mf, 4) / np.maximum(blur(mf, 4), 1e-4)
        return 1 + strength * (lb / lb[mask].mean() - 1)

    shirt = (cls == 2) | (cls == 3) | (cls == 4)
    trousers = cls == 5
    k = folds(shirt, 0.45)
    for mask, colour in ((shirt & (cls != 4), JACKET), (cls == 4, COLLAR)):
        out[mask, :3] = np.clip(hexc(colour)[None, :] * k[mask][:, None], 0, 1)
    front = (cls == 2) & (y < -0.04)
    for bx in BUTTONS_X:
        for bz in BUTTONS_Z:
            b = front & (np.sqrt((x - bx) ** 2 + (z - bz) ** 2) < BUTTON_R)
            out[b, :3] = out[b, :3] * 0.25 + hexc(BUTTON) * 0.75
    edge = front & (np.abs(x - 0.078) < 0.0028) & (z > 1.06) & (z < 1.47)
    out[edge, :3] *= 0.78
    leg = np.where(x < 0, -0.095, 0.095)
    a = np.arctan2(x - leg, -(y - 0.035)) * 0.085
    light = 0.5 + 0.5 * np.tanh(5 * np.sin(np.pi * a / CHECK) * np.sin(np.pi * z / CHECK))
    col = hexc(CHECK_DARK)[None, None, :] * (1 - light[..., None]) + hexc(CHECK_LIGHT)[None, None, :] * light[..., None]
    k = folds(trousers, 0.35)
    out[trousers, :3] = np.clip(col[trousers] * k[trousers][:, None], 0, 1)
    # the clothes bleed 8 px into the atlas's background round them (so their edges don't pick it up); the background
    # round the hair and the shoes stays as it was
    filled = cls > 0
    img, _ = dilate(out, filled, 8)
    keep = (~filled) & ~dilate(np.zeros_like(out), shirt | trousers, 8)[1]
    img[keep] = orig[keep]
    img[..., 3] = 1.0
    return img


def wear_atlas():
    img = np.ones((ATLAS, ATLAS, 4), np.float32)

    def region(r):
        y0, y1, x0, x1 = int((1 - r[3]) * ATLAS), int((1 - r[1]) * ATLAS), int(r[0] * ATLAS), int(r[2] * ATLAS)
        v, u = np.mgrid[y0:y1, x0:x1]
        return (u - x0 + 0.5) / (x1 - x0), 1 - (v - y0 + 0.5) / (y1 - y0), img[y0:y1, x0:x1]

    navy, white = hexc(NAVY), hexc(WHITE)
    # the apron: navy, a thin white stripe every 1/12.2 of its way round, a pocket across its front, a white hem
    u, v, sub = region(R_APRON)
    sub[..., :3] = navy
    sub[(u * 12.2) % 1.0 < 0.14, :3] = white * 0.92
    pocket = (v > 0.50) & (v < 0.74) & (u > 0.18) & (u < 0.82)
    sub[pocket, :3] *= 0.86
    sub[pocket & ((np.abs(v - 0.735) < 0.006) | (np.abs(u - 0.5) < 0.004)), :3] = white * 0.8
    hem = v < 0.012
    sub[hem, :3] = sub[hem, :3] * 0.6 + white * 0.4
    for r in (R_WHITE, R_CUFF, R_TOWEL):
        region(r)[2][..., :3] = white
    u, v, sub = region(R_CUFF)
    sub[(v > 0.6) & (v < 0.8), :3] = navy
    u, v, sub = region(R_TOWEL)
    sub[((v > 0.07) & (v < 0.12)) | ((v > 0.16) & (v < 0.19)), :3] = hexc(TOWEL_BLUE)
    region(R_NAVY)[2][..., :3] = navy
    return img


def wear_material(atlas):
    m = bpy.data.materials.new("CookWear")
    m.use_nodes = True
    m.use_backface_culling = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    tex = m.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = atlas
    m.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.9
    return m


def build():
    """The texture, the apron and the cap, in this file (not saved); returns the two meshes."""
    clothes = new_image(clothes_texture(), "lowpoly_man_cook")
    atlas = new_image(wear_atlas(), "atlas")
    atlas.pack()
    material = wear_material(atlas)
    return clothes, [build_apron(material), build_cap(material)]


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

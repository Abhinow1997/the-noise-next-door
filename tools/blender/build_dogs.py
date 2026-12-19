"""Level 2's three dogs: the sausage dog, the big shaggy dog and the tiny yappy dog (phase 5 of
design/level2/PLAN.md, task 7, "Send the dogs up the wrong tree").

Claude Code wrote this on 18 Dec 2026 and runs it in a background Blender. Nothing is downloaded and
no generative model made any of it: each dog is built from the numbers below, in the game's flat,
faceted low-poly shapes, as the raccoon was (design/character/raccoon_v2/mesh.py: the body's parts
voxel-remeshed into one piece, relaxed, then decimated to big flat facets). Their looks, colours and
sizes are CHARACTER-SHEET.md's "The neighbourhood dogs"; the reference images in design/reference/
(sausage-dog.jpg, big-shaggy-dog.jpg, tiny-yappy-dog.jpg) give the feel.

Each dog is one skinned mesh on a rig of its own (a quadruped's: hips, spine, chest, neck, head, jaw,
two ears, two eyes, the tail, three bones a leg), at the game's size, facing -Y with its feet on z 0, as
the raccoon faces. Each vertex is skinned to its 4 heaviest bones at most, as a glTF skin is, so Blender
poses it as the game does. Its clips are animate_dogs.py's, run after this. Its root bone stands on the ground under its middle and isn't exported
(export_def_bones), so its hips are the skeleton's root.

Run from the repo root, one thread so every rebuild is byte-identical (the figures' rule):

    "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup -t 1 \
        --python-exit-code 1 --python tools/blender/build_dogs.py

It writes assets/characters/dog_sausage.glb, dog_big.glb and dog_tiny.glb, and dogs.blend with all
three. After `--`: `--only sausage,big` builds only those; `--look big=B` builds another look;
`--no-save` writes nothing. DOGS_OUT writes them to another folder, to compare.
"""
import math
import os
import random
import sys

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

try:
    HERE = os.path.dirname(os.path.abspath(__file__))
except NameError:
    HERE = os.path.join(os.getcwd(), "tools", "blender")
REPO = os.path.normpath(os.path.join(HERE, "..", ".."))
OUT = os.environ.get("DOGS_OUT", os.path.join(REPO, "assets", "characters"))

DOWN = Vector((0.0, 0.0, -1.0))
## How far over the ground a tuft of fur's lowest point stays, at game size (m).
CLEAR = 0.004
MAX_BONES = 4                    # the most bones a vertex is skinned to: a glTF skin's four


def srgb(hexstr):
    """A CHARACTER-SHEET.md colour (sRGB hex) as Blender's linear RGBA."""
    h = hexstr.lstrip("#")
    out = []
    for i in (0, 2, 4):
        c = int(h[i:i + 2], 16) / 255.0
        out.append(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4)
    return (out[0], out[1], out[2], 1.0)


# --- The dogs, in metres at the game's size ------------------------------------------------------
# Each dog faces -Y, its left at +X, its feet on z 0. Body stations are (y, middle z, half height,
# half width), front to back; paths are lists of points; .L parts are given for the left and mirrored.
# The raccoon in the game: about 0.6 m high, 0.9 m from nose to rump (raccoon_v2 at 0.8).

def sausage(look="A"):
    """The sausage dog: a long, low dachshund, tan, darker floppy ears, a teal collar. About as long
    as he is and two-thirds his height; its capsule about 0.7 by 0.25 m."""
    chubby = look == "B"
    hh = 1.18 if chubby else 1.0       # B: rounder, a bigger head, a shorter snout
    hw = 1.15 if chubby else 1.0
    head = 1.14 if chubby else 1.0
    snout = 0.8 if chubby else 1.0
    s = dict(
        key="sausage", name="Sausage", look=look, height=0.42, voxel=0.011, facets=720,
        colours=dict(fur="#B0703E", back="#A2653A", ear="#8A5530", collar="#4FB3A9", tag="#D8D2C4",
                     tongue="#F09AB0", mouth="#4A2A2A", nose="#3A2420", eye="#211A18"),
        body=[(-0.30, 0.20, 0.100 * hh, 0.085 * hw), (-0.22, 0.20, 0.115 * hh, 0.100 * hw),
              (-0.10, 0.205, 0.105 * hh, 0.100 * hw), (0.04, 0.215, 0.095 * hh, 0.095 * hw),
              (0.16, 0.225, 0.090 * hh, 0.095 * hw), (0.26, 0.23, 0.085 * hh, 0.090 * hw),
              (0.32, 0.235, 0.060 * hh, 0.065 * hw)],
        spine=[(0.25, 0.23), (0.0, 0.215), (-0.22, 0.21)],
        neck=[(-0.27, 0.25, 0.062, 0.068), (-0.31, 0.30, 0.060, 0.064), (-0.345, 0.345, 0.056, 0.058)],
        head=((-0.365, 0.36), (0.084 * head, 0.092 * head, 0.080 * head)),
        snout=[(-0.41, 0.345, 0.058, 0.054), (-0.41 - 0.09 * snout, 0.330, 0.043, 0.039),
               (-0.41 - 0.15 * snout, 0.322, 0.031, 0.030)],
        nose=((-0.41 - 0.165 * snout, 0.328), (0.024, 0.017, 0.019)),
        jaw=[(-0.39, 0.298, 0.038, 0.021), (-0.41 - 0.12 * snout, 0.294, 0.025, 0.014)],
        eye=dict(dir=(0.58, -0.74, 0.34), r=0.0125),
        ear=dict(kind="flop", path=[(0.064, -0.35, 0.42), (0.096, -0.34, 0.355), (0.103, -0.335, 0.27)],
                 width=[0.055, 0.085 * (1.15 if chubby else 1.0), 0.058], thick=0.016),
        front=dict(path=[(0.062, -0.22, 0.20), (0.066, -0.235, 0.10), (0.068, -0.24, 0.035)],
                   r=[0.042, 0.034, 0.030], paw=((0.068, -0.255, 0.022), (0.033, 0.046, 0.022))),
        hind=dict(path=[(0.058, 0.25, 0.22), (0.062, 0.205, 0.11), (0.064, 0.245, 0.038)],
                  r=[0.052, 0.036, 0.030], paw=((0.064, 0.232, 0.022), (0.032, 0.044, 0.022))),
        tail=dict(path=[(0.30, 0.265), (0.38, 0.30), (0.46, 0.355)] if not chubby
                  else [(0.30, 0.27), (0.36, 0.33), (0.37, 0.40)], r=[0.026, 0.017, 0.008]),
        collar=dict(t=0.45, width=0.034, thick=0.016, gap=0.002, tag=0.015),
    )
    top = 0.235 + 0.06 * hh

    def region(p, n, mat):
        if mat != "fur" or chubby:
            return mat
        if n.z > 0.5 and -0.30 < p.y < 0.33 and p.z > top - 0.02:
            return "back"                     # the darker saddle along his back, as the reference
        if n.z > 0.45 and p.y < -0.31 and p.z > 0.405:
            return "back"                     # and the crown of his head
        return mat
    s["region"] = region
    return s


def big(look="A"):
    """The big shaggy dog: huge, off-white with slate patches, a fringe over its eyes, a yellow
    collar. About twice his height; its capsule about 1.1 by 0.55 m. A: shaggy all over, in jagged
    locks, as the reference. B: a smooth clay coat, shaggy only at its fringe and the skirt it trails."""
    smooth = look == "B"
    s = dict(
        key="big", name="BigDog", look=look, height=1.2, voxel=0.012, facets=900,
        colours=dict(fur="#EEE7DA", slate="#7C8798", collar="#F2C14E", tag="#D8D2C4",
                     tongue="#F09AB0", mouth="#4A2A2A", nose="#3B2A2A", eye="#211A18"),
        body=[(-0.42, 0.66, 0.19, 0.18), (-0.30, 0.66, 0.24, 0.22), (-0.10, 0.66, 0.25, 0.23),
              (0.12, 0.68, 0.25, 0.23), (0.30, 0.70, 0.22, 0.21), (0.42, 0.70, 0.15, 0.15)],
        spine=[(0.30, 0.70), (0.0, 0.67), (-0.30, 0.67)],
        neck=[(-0.36, 0.76, 0.16, 0.16), (-0.44, 0.86, 0.155, 0.155), (-0.50, 0.93, 0.15, 0.15)],
        head=((-0.53, 0.97), (0.20, 0.21, 0.19)),
        snout=[(-0.64, 0.92, 0.13, 0.105), (-0.74, 0.90, 0.11, 0.09), (-0.775, 0.90, 0.085, 0.072)],
        nose=((-0.785, 0.925), (0.05, 0.035, 0.04)),
        jaw=[(-0.62, 0.835, 0.09, 0.034), (-0.72, 0.833, 0.07, 0.028)],
        eye=dict(dir=(0.45, -0.82, 0.25), r=0.022),
        ear=dict(kind="flop", path=[(0.17, -0.50, 1.07), (0.215, -0.49, 0.97), (0.225, -0.485, 0.85)],
                 width=[0.11, 0.14, 0.10], thick=0.032),
        front=dict(path=[(0.13, -0.30, 0.55), (0.135, -0.31, 0.30), (0.135, -0.315, 0.08)],
                   r=[0.10, 0.09, 0.08], paw=((0.135, -0.345, 0.05), (0.09, 0.11, 0.055))),
        hind=dict(path=[(0.13, 0.30, 0.60), (0.135, 0.25, 0.33), (0.135, 0.30, 0.08)],
                  r=[0.12, 0.09, 0.08], paw=((0.135, 0.29, 0.05), (0.09, 0.11, 0.055))),
        tail=dict(path=[(0.42, 0.78), (0.49, 0.83), (0.53, 0.84)], r=[0.08, 0.065, 0.04]),
        collar=dict(t=0.45, width=0.055, thick=0.025, gap=0.004, tag=0.03),
        tufts=dict(kind="shard", count=110 if smooth else 320, length=(0.10, 0.17) if smooth else (0.09, 0.16),
                   out=0.35, hang=1.0, back=0.25, width=0.7 if smooth else 0.6, seed=7,
                   skirt=0.60 if smooth else None),
        fringe=dict(count=60, length=(0.13, 0.19), seed=11, centre=(-0.58, 1.06), reach=0.18, parted=False),
    )

    def region(p, n, mat):
        if mat != "fur":
            return mat
        if p.z < 0.46 + 0.04 * math.sin(9.0 * p.y + 1.0):
            return mat                       # white legs
        edge = -0.04 + 0.07 * math.sin(11.0 * p.z + 2.5 * abs(p.x)) + 0.04 * math.sin(17.0 * p.z)
        if p.y > edge and p.y < 0.44 - 0.05 * math.sin(13.0 * p.z):
            return "slate"                   # the slate saddle over his back half
        return mat
    s["region"] = region
    s["ear_mat"] = "slate"
    return s


def tiny(look="A"):
    """The tiny yappy dog: a tiny apricot fluffball, a purple collar. About half his height; its
    capsule about 0.35 by 0.2 m; it can't reach 0.6 m up. A: a round puffball with pricked ears and a
    plume curled over its back, as the character sheet. B: the reference's leggy terrier, folded ears,
    tail up, in the sheet's apricot."""
    terrier = look == "B"
    s = dict(key="tiny", name="TinyDog", look=look, height=0.30, voxel=0.0115 if terrier else 0.0125,
             facets=560, colours=dict(fur="#F0C08A", light="#F7DDB8", ear="#D9A26E", collar="#9B8FC9",
                                      tag="#D8D2C4", tongue="#F09AB0", mouth="#4A2A2A", nose="#2E2220",
                                      eye="#1E1817"))
    if not terrier:
        s.update(
            body=[(-0.10, 0.150, 0.060, 0.060), (-0.06, 0.155, 0.075, 0.075), (0.02, 0.160, 0.076, 0.076),
                  (0.09, 0.160, 0.060, 0.065), (0.13, 0.160, 0.035, 0.040)],
            spine=[(0.08, 0.16), (0.0, 0.158), (-0.06, 0.155)],
            neck=[(-0.08, 0.19, 0.050, 0.050), (-0.10, 0.22, 0.047, 0.047), (-0.11, 0.235, 0.045, 0.045)],
            head=((-0.12, 0.245), (0.060, 0.060, 0.055)),
            snout=[(-0.165, 0.235, 0.030, 0.026), (-0.19, 0.229, 0.022, 0.019), (-0.20, 0.228, 0.017, 0.015)],
            nose=((-0.207, 0.232), (0.011, 0.009, 0.0095)),
            jaw=[(-0.16, 0.212, 0.017, 0.008), (-0.193, 0.214, 0.012, 0.006)],
            eye=dict(dir=(0.55, -0.76, 0.33), r=0.0085),
            ear=dict(kind="perk", path=[(0.032, -0.125, 0.285), (0.040, -0.122, 0.312), (0.046, -0.118, 0.338)],
                     width=[0.030, 0.019, 0.003], thick=0.010),
            front=dict(path=[(0.040, -0.06, 0.12), (0.041, -0.064, 0.065), (0.042, -0.066, 0.018)],
                       r=[0.020, 0.016, 0.014], paw=((0.042, -0.074, 0.011), (0.017, 0.022, 0.011))),
            hind=dict(path=[(0.040, 0.08, 0.13), (0.041, 0.060, 0.07), (0.042, 0.080, 0.018)],
                      r=[0.024, 0.017, 0.014], paw=((0.042, 0.072, 0.011), (0.016, 0.021, 0.011))),
            tail=dict(path=[(0.115, 0.195), (0.135, 0.255), (0.10, 0.29), (0.045, 0.285)],
                      r=[0.022, 0.030, 0.028, 0.015]),
            collar=dict(t=0.35, width=0.013, thick=0.007, gap=0.001, tag=0.007),
            tufts=dict(kind="shard", count=330, length=(0.016, 0.030), out=0.55, hang=0.45, back=0.5,
                       width=0.85, seed=5, ruff=2.0),
        )
    else:
        s.update(
            body=[(-0.09, 0.170, 0.048, 0.040), (-0.05, 0.172, 0.055, 0.046), (0.03, 0.175, 0.050, 0.044),
                  (0.08, 0.180, 0.046, 0.040), (0.105, 0.182, 0.030, 0.028)],
            spine=[(0.07, 0.18), (0.0, 0.175), (-0.06, 0.172)],
            neck=[(-0.075, 0.20, 0.034, 0.036), (-0.095, 0.23, 0.032, 0.034), (-0.11, 0.245, 0.031, 0.032)],
            head=((-0.12, 0.250), (0.044, 0.048, 0.042)),
            snout=[(-0.150, 0.238, 0.024, 0.022), (-0.175, 0.232, 0.019, 0.017), (-0.19, 0.231, 0.015, 0.013)],
            nose=((-0.196, 0.236), (0.010, 0.008, 0.009)),
            jaw=[(-0.148, 0.220, 0.016, 0.007), (-0.183, 0.219, 0.011, 0.005)],
            eye=dict(dir=(0.55, -0.76, 0.33), r=0.0075),
            ear=dict(kind="fold", path=[(0.030, -0.118, 0.280), (0.040, -0.122, 0.303), (0.047, -0.142, 0.296),
                                        (0.050, -0.152, 0.280)],
                     width=[0.026, 0.030, 0.026, 0.012], thick=0.008),
            front=dict(path=[(0.032, -0.055, 0.15), (0.033, -0.060, 0.08), (0.034, -0.062, 0.020)],
                       r=[0.017, 0.013, 0.012], paw=((0.034, -0.070, 0.010), (0.014, 0.019, 0.010))),
            hind=dict(path=[(0.032, 0.075, 0.16), (0.033, 0.055, 0.09), (0.034, 0.075, 0.020)],
                      r=[0.021, 0.014, 0.012], paw=((0.034, 0.067, 0.010), (0.014, 0.018, 0.010))),
            tail=dict(path=[(0.10, 0.205), (0.115, 0.245), (0.118, 0.285)], r=[0.013, 0.010, 0.005]),
            collar=dict(t=0.4, width=0.011, thick=0.006, gap=0.001, tag=0.006),
        )

    def region(p, n, mat):
        if mat != "fur":
            return mat
        if terrier and ((p.y < -0.06 and p.z < 0.23 and n.y < -0.2 and p.z > 0.12)
                        or (p.y < -0.13 and abs(p.x) < 0.02)):
            return "light"                   # the terrier's lighter chest and muzzle
        if terrier and p.y > 0.11:
            return "light"                   # and its tail's tip
        return mat
    s["region"] = region
    s["ear_mat"] = "ear" if terrier else "fur"
    return s


SPECS = dict(sausage=sausage, big=big, tiny=tiny)


# --- Geometry -----------------------------------------------------------------------------------

def _frame(t):
    t = t.normalized()
    x = Vector((1.0, 0.0, 0.0))
    if abs(t.dot(x)) > 0.95:
        x = Vector((0.0, 0.0, 1.0))
    side = (x - t * t.dot(x)).normalized()
    up = t.cross(side).normalized()
    return side, up


def tube(bm, pts, rx, rz, n, mat, caps=True):
    """A tube through `pts`, its rings `rx` across (toward X) by `rz` (the other way)."""
    pts = [Vector(p) for p in pts]
    rings = []
    for k, c in enumerate(pts):
        t = pts[min(k + 1, len(pts) - 1)] - pts[max(k - 1, 0)]
        side, up = _frame(t)
        rings.append([bm.verts.new(c + side * rx[k] * math.cos(2 * math.pi * (i + 0.5) / n)
                                   + up * rz[k] * math.sin(2 * math.pi * (i + 0.5) / n)) for i in range(n)])
    faces = []
    for k in range(len(rings) - 1):
        for i in range(n):
            j = (i + 1) % n
            faces.append(bm.faces.new((rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i])))
    if caps:
        faces.append(bm.faces.new(list(reversed(rings[0]))))
        faces.append(bm.faces.new(rings[-1]))
    for f in faces:
        f.material_index = mat
    return faces


def blob(bm, c, r, mat, seg=10, rings=7):
    """An ellipsoid, `seg` round and `rings` from pole to pole. Made here, not by
    bmesh.ops.create_uvsphere, whose faces come out in an order that changes from run to run."""
    c = Vector(c)
    top = bm.verts.new(c + Vector((0.0, 0.0, r[2])))
    bottom = bm.verts.new(c - Vector((0.0, 0.0, r[2])))
    band = []
    for k in range(1, rings):
        lat = math.pi * k / rings
        band.append([bm.verts.new(c + Vector((math.sin(lat) * math.cos(2 * math.pi * i / seg) * r[0],
                                              math.sin(lat) * math.sin(2 * math.pi * i / seg) * r[1],
                                              math.cos(lat) * r[2]))) for i in range(seg)])
    faces = []
    for i in range(seg):
        j = (i + 1) % seg
        faces.append(bm.faces.new((top, band[0][i], band[0][j])))
        for k in range(len(band) - 1):
            faces.append(bm.faces.new((band[k][i], band[k + 1][i], band[k + 1][j], band[k][j])))
        faces.append(bm.faces.new((band[-1][j], band[-1][i], bottom)))
    for f in faces:
        f.material_index = mat
    return faces


def ico(bm, c, r, mat, squash=None):
    ret = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0)
    vs = ret["verts"]
    for v in vs:
        d = Vector((v.co.x * r, v.co.y * r, v.co.z * r))
        if squash is not None:
            n, k = squash
            d = d - n * d.dot(n) * (1.0 - k)
        v.co = Vector(c) + d
    faces = list(dict.fromkeys(f for v in vs for f in v.link_faces))
    for f in faces:
        f.material_index = mat
    return faces


def mirror(p, s):
    return (p[0] * s, p[1], p[2])


# --- Building one dog ---------------------------------------------------------------------------

class Dog:
    """Builds one dog from its spec: the fused, faceted body, its rig and skin, and the parts that
    aren't fused (ears, jaw, mouth, nose, eyes, collar, fur)."""

    def __init__(self, spec):
        self.s = spec
        self.W = 1.0 / spec["height"]          # built about 1 unit high, so bone heat weighting works
        names = list(spec["colours"].keys())
        self.mats = names
        self.mi = {k: i for i, k in enumerate(names)}

    def v(self, p):
        return Vector(p) * self.W

    def yz(self, p):
        return Vector((0.0, p[0], p[1])) * self.W

    # The pieces fused into one body: body, neck, head, snout, legs, paws, tail.
    def source(self):
        s, W, fur = self.s, self.W, self.mi["fur"]
        bm = bmesh.new()
        body = s["body"]
        tube(bm, [self.yz((b[0], b[1])) for b in body], [b[3] * W for b in body], [b[2] * W for b in body],
             12, fur)
        neck = s["neck"]
        tube(bm, [self.yz((n[0], n[1])) for n in neck], [n[2] * W for n in neck], [n[3] * W for n in neck],
             10, fur)
        (hc, hr) = s["head"]
        blob(bm, self.yz(hc), [r * W for r in hr], fur, 12, 8)
        sn = s["snout"]
        tube(bm, [self.yz((a[0], a[1])) for a in sn], [a[2] * W for a in sn], [a[3] * W for a in sn], 10, fur)
        for side in (1, -1):
            for leg in (s["front"], s["hind"]):
                tube(bm, [self.v(mirror(p, side)) for p in leg["path"]], [r * W for r in leg["r"]],
                     [r * W for r in leg["r"]], 8, fur)
                pc, pr = leg["paw"]
                blob(bm, self.v(mirror(pc, side)), [r * W for r in pr], fur, 8, 5)
        t = s["tail"]
        tube(bm, [self.yz(p) for p in t["path"]], [r * W for r in t["r"]], [r * W for r in t["r"]], 8, fur)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        return bm

    def fuse(self, src):
        s = self.s
        me = bpy.data.meshes.new(s["name"] + "_src")
        src.to_mesh(me)
        ob = bpy.data.objects.new(s["name"] + "_src", me)
        bpy.context.scene.collection.objects.link(ob)
        rem = ob.modifiers.new("Remesh", "REMESH")
        rem.mode = "VOXEL"
        rem.voxel_size = s["voxel"]
        rem.adaptivity = 0.0
        sm = ob.modifiers.new("Relax", "LAPLACIANSMOOTH")
        sm.iterations = 5
        sm.lambda_factor = 1.0
        sm.use_volume_preserve = True
        dg = bpy.context.evaluated_depsgraph_get()
        n_hi = len(ob.evaluated_get(dg).data.polygons)
        dec = ob.modifiers.new("Facets", "DECIMATE")
        dec.decimate_type = "COLLAPSE"
        dec.ratio = s["facets"] / max(n_hi, 1)
        dec.use_symmetry = True
        dec.symmetry_axis = "X"
        dec.use_collapse_triangulate = True
        dg = bpy.context.evaluated_depsgraph_get()
        lo = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        bpy.data.objects.remove(ob)
        bpy.data.meshes.remove(me)
        print(s["name"], "fused:", n_hi, "->", len(lo.polygons), "faces")
        return lo

    def colour_body(self, bm, src):
        """Each facet takes the colour of the piece it came from, then the dog's patches."""
        tree = BVHTree.FromBMesh(src)
        src.faces.ensure_lookup_table()
        region = self.s["region"]
        for f in bm.faces:
            c = f.calc_center_median()
            hit = tree.find_nearest(c)
            mat = self.mats[src.faces[hit[2]].material_index] if hit[2] is not None else "fur"
            f.material_index = self.mi[region(c / self.W, f.normal, mat)]

    # The rig.
    def bones(self):
        s, v, yz = self.s, self.v, self.yz
        sp = s["spine"]
        neck = s["neck"]
        hc = s["head"][0]
        tip = s["snout"][-1]
        jaw = s["jaw"]
        B = [("root", Vector((0, sp[1][0] * self.W, 0)), Vector((0, (sp[1][0] - 0.25 * s["height"]) * self.W, 0)),
              None, False),
             ("hips", yz(sp[0]), yz(sp[1]), "root", True),
             ("spine", yz(sp[1]), yz(sp[2]), "hips", True),
             ("chest", yz(sp[2]), yz(neck[0][:2]), "spine", True),
             ("neck", yz(neck[0][:2]), yz(neck[-1][:2]), "chest", True),
             ("head", yz(neck[-1][:2]), yz((tip[0], tip[1])), "neck", True),
             ("jaw", yz((jaw[0][0] + 0.25 * (jaw[0][0] - jaw[-1][0]), jaw[0][1] + 0.4 * jaw[0][3])),
              yz((jaw[-1][0], jaw[-1][1])), "head", True)]
        t = s["tail"]["path"]
        par = "hips"
        for i in range(len(t) - 1):
            B.append(("tail%d" % (i + 1), yz(t[i]), yz(t[i + 1]), par, True))
            par = "tail%d" % (i + 1)
        for side, sx in (("L", 1), ("R", -1)):
            e = s["ear"]["path"]
            B.append(("ear." + side, v(mirror(e[0], sx)), v(mirror(e[-1], sx)), "head", True))
            for leg, names, parent in ((s["front"], ("upperarm", "forearm", "hand"), "chest"),
                                       (s["hind"], ("thigh", "shin", "foot"), "hips")):
                p = [v(mirror(q, sx)) for q in leg["path"]]
                pc, pr = leg["paw"]
                toe = v(mirror((pc[0], pc[1] - pr[1] * 0.9, pc[2] * 0.6), sx))
                B.append((names[0] + "." + side, p[0], p[1], parent, True))
                B.append((names[1] + "." + side, p[1], p[2], names[0] + "." + side, True))
                B.append((names[2] + "." + side, p[2], toe, names[1] + "." + side, True))
        return B

    def build(self, collection):
        s = self.s
        name = s["name"]
        src = self.source()
        lo = self.fuse(src)
        # The decimation leaves a few faces and edges doubled. The body is rebuilt face by face, so each
        # edge is made once and a doubled face is dropped, in order (a Mesh.validate() would drop them in
        # an order that changes from run to run).
        raw = bmesh.new()
        raw.from_mesh(lo)
        bpy.data.meshes.remove(lo)
        raw.verts.index_update()
        bm = bmesh.new()
        made = [bm.verts.new(vtx.co) for vtx in raw.verts]
        seen, dropped = set(), 0
        for f in raw.faces:
            idx = [vtx.index for vtx in f.verts]
            key = tuple(sorted(idx))
            if key in seen or len(set(idx)) < 3 or bm.faces.get([made[k] for k in idx]) is not None:
                dropped += 1
                continue
            seen.add(key)
            bm.faces.new([made[k] for k in idx])
        raw.free()
        bmesh.ops.delete(bm, geom=[vtx for vtx in bm.verts if not vtx.link_faces], context="VERTS")
        print(name, "doubled faces dropped:", dropped)
        for vtx in bm.verts:                  # exactly symmetric about x 0
            if abs(vtx.co.x) < 1e-5:
                vtx.co.x = 0.0
        bm.normal_update()
        self.colour_body(bm, src)
        src.free()

        me = bpy.data.meshes.new(name)
        bm.to_mesh(me)
        bm.free()
        for key in self.mats:
            m = bpy.data.materials.get(name + "_" + key) or bpy.data.materials.new(name + "_" + key)
            m.diffuse_color = srgb(s["colours"][key])
            bsdf = None
            if m.node_tree:
                bsdf = m.node_tree.nodes.get("Principled BSDF")
            if bsdf:
                bsdf.inputs["Base Color"].default_value = srgb(s["colours"][key])
                bsdf.inputs["Roughness"].default_value = 0.9
                if "Specular IOR Level" in bsdf.inputs:
                    bsdf.inputs["Specular IOR Level"].default_value = 0.2
            m.roughness = 0.9
            me.materials.append(m)
        mesh_ob = bpy.data.objects.new(name, me)
        collection.objects.link(mesh_ob)

        # The rig, and the body's skin by bone heat (the jaw and the ears take only their own parts).
        arm = bpy.data.armatures.new(name + "Rig")
        rig = bpy.data.objects.new(name + "Rig", arm)
        collection.objects.link(rig)
        arm.display_type = "OCTAHEDRAL"
        rig.show_in_front = True
        vl = bpy.context.view_layer
        vl.objects.active = rig
        for o in bpy.context.scene.objects:
            o.select_set(o is rig)
        bpy.ops.object.mode_set(mode="EDIT")
        eb = arm.edit_bones
        for bname, head, tail, parent, deform in self.bones():
            b = eb.new(bname)
            b.head, b.tail = head, tail
            b.roll = 0.0
            b.use_deform = deform and not (bname == "jaw" or bname.startswith("ear."))
            if parent:
                b.parent = eb[parent]
                b.use_connect = (b.head - eb[parent].tail).length < 1e-5
        bpy.ops.object.mode_set(mode="OBJECT")
        for o in bpy.context.scene.objects:
            o.select_set(o in (rig, mesh_ob))
        vl.objects.active = rig
        bpy.ops.object.parent_set(type="ARMATURE_AUTO")
        empty = [g.name for g in mesh_ob.vertex_groups
                 if not any(g.index in [x.group for x in vtx.groups] for vtx in me.vertices)]
        if empty:
            raise RuntimeError("%s: bones with no weights: %s" % (name, empty))
        for b in arm.bones:
            if b.name == "jaw" or b.name.startswith("ear."):
                b.use_deform = True
        for gname in ("jaw", "ear.L", "ear.R", "eye.L", "eye.R"):
            if gname not in mesh_ob.vertex_groups:
                mesh_ob.vertex_groups.new(name=gname)

        self.eye_at = {}
        self.add_parts(mesh_ob)
        self.add_eye_bones(rig)
        self.to_game_size(mesh_ob, rig)
        for p in me.polygons:
            p.use_smooth = False
        return rig, mesh_ob

    def add_eye_bones(self, rig):
        """A bone for each eye, on the head, from its middle outward, so a clip can close it (the eye squashed flat
        along the bone's own up). Added 18 Dec 2026 with the clips; its eye's vertices are its alone."""
        r = self.s["eye"]["r"] * self.W
        bpy.context.view_layer.objects.active = rig
        for o in bpy.context.scene.objects:
            o.select_set(o is rig)
        bpy.ops.object.mode_set(mode="EDIT")
        eb = rig.data.edit_bones
        for side in ("eye.L", "eye.R"):
            c, d = self.eye_at[side]
            b = eb.new(side)
            b.head, b.tail = c, c + d * r * 1.5
            b.roll = 0.0
            b.parent = eb["head"]
            b.use_connect = False
            b.use_deform = True
        bpy.ops.object.mode_set(mode="OBJECT")

    def add_parts(self, mesh_ob):
        """The parts that aren't fused into the body, each weighted to its bone; the fur takes the
        weights of the body where it grows."""
        s, W, mi = self.s, self.W, self.mi
        me = mesh_ob.data
        group = {g.name: g.index for g in mesh_ob.vertex_groups}
        bm = bmesh.new()
        bm.from_mesh(me)
        dl = bm.verts.layers.deform.verify()
        bm.verts.ensure_lookup_table()
        bm.faces.ensure_lookup_table()
        body_faces = list(bm.faces)
        kd = KDTree(len(bm.verts))
        for vtx in bm.verts:
            kd.insert(vtx.co, vtx.index)
        kd.balance()
        body_weights = [dict(vtx[dl]) for vtx in bm.verts]
        # A vertex bone heat left with no weight takes its nearest weighted neighbour's.
        weighted = KDTree(len(bm.verts))
        for vtx in bm.verts:
            if sum(body_weights[vtx.index].values()) > 1e-3:
                weighted.insert(vtx.co, vtx.index)
        weighted.balance()
        for vtx in bm.verts:
            if sum(body_weights[vtx.index].values()) <= 1e-3:
                _, idx, _ = weighted.find(vtx.co)
                body_weights[vtx.index] = dict(body_weights[idx])
                for g, w in body_weights[idx].items():
                    vtx[dl][g] = w
                print(s["name"], "vertex", vtx.index, "unweighted by bone heat: given its neighbour's")
        tree = BVHTree.FromBMesh(bm)

        def weigh(verts, bone=None, like=None):
            for vtx in verts:
                if bone is not None:
                    vtx[dl][group[bone]] = 1.0
                else:
                    _, idx, _ = kd.find(like if like is not None else vtx.co)
                    for g, w in body_weights[idx].items():
                        vtx[dl][g] = w

        def piece(make, bone=None, like=None):
            before = set(bm.verts)
            faces = make()
            verts = [vtx for vtx in bm.verts if vtx not in before]
            bmesh.ops.recalc_face_normals(bm, faces=list(dict.fromkeys(f for vx in verts for f in vx.link_faces)))
            weigh(verts, bone, like)
            return verts

        yz = self.yz
        # Ears.
        ear = s["ear"]
        ear_mat = mi[s.get("ear_mat", "ear")]
        for side, sx in (("L", 1), ("R", -1)):
            pts = [self.v(mirror(p, sx)) for p in ear["path"]]
            thick = [ear["thick"] * W] * len(pts)
            wide = [w * W for w in ear["width"]]
            if ear["kind"] == "flop":         # a flap hanging against the side of the head
                piece(lambda: tube(bm, pts, thick, wide, 6, ear_mat), "ear." + side)
            else:                             # pricked or folded: a flap facing forward
                piece(lambda: tube(bm, pts, wide, thick, 4 if ear["kind"] == "perk" else 6, ear_mat),
                      "ear." + side)
        # The jaw, the mouth inside it and the tongue on it; the palate under the snout.
        jaw = s["jaw"]
        piece(lambda: tube(bm, [yz(j[:2]) for j in jaw], [j[2] * W for j in jaw], [j[3] * W for j in jaw], 8,
                           mi["fur"]), "jaw")
        jt = [yz((j[0], j[1] + j[3] * 0.55)) for j in jaw]
        piece(lambda: tube(bm, jt, [j[2] * W * 0.8 for j in jaw], [j[3] * W * 0.45 for j in jaw], 8,
                           mi["mouth"]), "jaw")
        tc = yz(((jaw[0][0] + 2 * jaw[-1][0]) / 3, (jaw[0][1] + 2 * jaw[-1][1]) / 3 + jaw[0][3] * 0.75))
        piece(lambda: blob(bm, tc, (jaw[-1][2] * W * 0.85, abs(jaw[-1][0] - jaw[0][0]) * W * 0.35,
                                    jaw[-1][3] * W * 0.5), mi["tongue"], 8, 5), "jaw")
        # Nose and eyes.
        nc, nr = s["nose"]
        piece(lambda: blob(bm, yz(nc), [r * W for r in nr], mi["nose"], 8, 6), "head")
        hc = yz(s["head"][0])
        e = s["eye"]
        for sx in (1, -1):
            d = Vector((e["dir"][0] * sx, e["dir"][1], e["dir"][2])).normalized()
            hit = tree.ray_cast(hc, d)
            at = hit[0] if hit[0] is not None else hc + d * s["head"][1][0] * W
            c = at - d * e["r"] * W * 0.35
            side = "eye.L" if sx == 1 else "eye.R"
            self.eye_at[side] = (c.copy(), d.copy())
            piece(lambda: blob(bm, c, (e["r"] * W,) * 3, mi["eye"], 8, 6), side)
        # The collar, fitted round the neck by rays, and its tag at the bottom.
        col = s["collar"]
        neck = [yz(n[:2]) for n in s["neck"]]
        tpos = col["t"] * (len(neck) - 1)
        k = min(int(tpos), len(neck) - 2)
        c = neck[k].lerp(neck[k + 1], tpos - k)
        axis = (neck[k + 1] - neck[k]).normalized()
        side_v, up_v = _frame(axis)
        n = 14
        ring_in, ring_out = [], []
        for i in range(n):
            a = 2 * math.pi * (i + 0.5) / n
            d = (side_v * math.cos(a) + up_v * math.sin(a)).normalized()
            hit = tree.ray_cast(c, d, 2.0)
            r = (hit[3] if hit[0] is not None else s["neck"][k][2] * W) + col["gap"] * W
            ring_in.append((d, r))

        def make_collar():
            hw = col["width"] * W / 2
            th = col["thick"] * W
            quads = []
            for d, r in ring_in:
                quads.append([bm.verts.new(c + d * r + axis * hw), bm.verts.new(c + d * (r + th) + axis * hw),
                              bm.verts.new(c + d * (r + th) - axis * hw), bm.verts.new(c + d * r - axis * hw)])
            fs = []
            for i in range(n):
                q0, q1 = quads[i], quads[(i + 1) % n]
                for a in range(4):
                    b = (a + 1) % 4
                    fs.append(bm.faces.new((q0[a], q0[b], q1[b], q1[a])))
            for f in fs:
                f.material_index = mi["collar"]
            return fs
        collar_verts = piece(make_collar)
        low = min(collar_verts, key=lambda vx: vx.co.z)
        tag_c = low.co + Vector((0, 0, -col["tag"] * W * 0.9))
        piece(lambda: blob(bm, tag_c, (col["tag"] * W * 0.35, col["tag"] * W, col["tag"] * W), mi["tag"], 8, 5),
              like=low.co)

        # Fur: shards or clumps where the body grows them, and the fringe over the eyes.
        tf = s.get("tufts")
        if tf:
            rng = random.Random(tf["seed"])
            on_body = set(body_faces)
            ears = [f for f in bm.faces if f not in on_body and f.material_index == ear_mat]
            pool = [f for f in body_faces if (f.calc_center_median() / W).z > s["height"] * 0.07]
            if tf.get("skirt"):              # only the skirt it trails: its underside and legs
                pool = [f for f in pool if (f.calc_center_median() / W).z < tf["skirt"]
                        and f.normal.z < 0.4]
            if s["key"] == "big":
                snout_y = s["snout"][0][0]
                pool = [f for f in pool if (f.calc_center_median() / W).y > snout_y + 0.02]
            weights = [f.calc_area() * (tf.get("ruff", 1.0) if self._ruff(f) else 1.0) for f in pool]
            for _ in range(tf["count"]):
                f = rng.choices(pool, weights=weights)[0]
                self._tuft(bm, f, rng, tf, weigh)
            ear_w = [f.calc_area() for f in ears]
            for _ in range(int(tf["count"] * 0.08) if ears else 0):
                f = rng.choices(ears, weights=ear_w)[0]
                side = "ear.L" if f.calc_center_median().x > 0 else "ear.R"
                self._tuft(bm, f, rng, tf, weigh, bone=side)
        fr = s.get("fringe")
        if fr:
            rng = random.Random(fr["seed"])
            fc = yz(fr["centre"])
            pool = [f for f in body_faces if (f.calc_center_median() - fc).length < fr["reach"] * W
                    and f.normal.y < 0.3]
            weights = [f.calc_area() for f in pool]
            for i in range(fr["count"]):
                f = rng.choices(pool, weights=weights)[0]
                p = f.calc_center_median()
                if fr["parted"] and abs(p.x) < 0.035 * W:
                    continue
                spec = dict(kind="clump" if fr["parted"] else "shard", length=fr["length"],
                            out=0.35, hang=1.0, fwd=0.55, width=0.38)
                self._tuft(bm, f, rng, spec, weigh, bone="head")
        # Bone heat leaves some vertices on more than 4 bones, and a few weights a little over 1. The game's
        # skin keeps 4 bones a vertex (the glTF exporter keeps the 4 heaviest), so here too: each vertex keeps
        # its 4 heaviest, made to sum to 1, and Blender poses it as the game does.
        for vtx in bm.verts:
            dw = vtx[dl]
            keep = sorted(dw.items(), key=lambda gw: (-gw[1], gw[0]))[:MAX_BONES]
            for g in list(dw.keys()):
                del dw[g]
            total = sum(w for _, w in keep)
            for g, w in keep:
                dw[g] = w / total
        bm.to_mesh(me)
        bm.free()

    def _ruff(self, f):
        """The tiny dog's ruff: its fluff thickest round its neck and chest."""
        p = f.calc_center_median() / self.W
        return self.s["key"] == "tiny" and p.y < -0.05 and p.z > 0.12

    def _tuft(self, bm, f, rng, tf, weigh, bone=None):
        W = self.W
        a, b = rng.random(), rng.random()
        if a + b > 1.0:
            a, b = 1.0 - a, 1.0 - b
        vs = [vx.co for vx in f.verts]
        p = vs[0] + (vs[1] - vs[0]) * a + (vs[2] - vs[0]) * b
        n = f.normal.normalized()
        L = rng.uniform(*tf["length"]) * W
        d = n * tf["out"] + DOWN * tf["hang"] + Vector((0, -1, 0)) * tf.get("fwd", 0.0) \
            + Vector((0, 1, 0)) * tf.get("back", 0.0)
        d = d.normalized() if d.length > 1e-6 else n
        before = set(bm.verts)
        if tf["kind"] == "clump":
            r = L * 0.42
            fs = ico(bm, p + n * r * 0.15 + d * r * 0.35, r, f.material_index, squash=(n, 0.6))
        else:
            side = n.cross(d)
            if side.length < 1e-6:
                side = n.cross(Vector((0, 1, 0)))
            side.normalize()
            w = L * tf["width"]
            b1 = bm.verts.new(p + side * w / 2 - n * w * 0.15)
            b2 = bm.verts.new(p - side * w / 2 - n * w * 0.15)
            b3 = bm.verts.new(p - d * w * 0.35 - n * w * 0.35)
            tip = bm.verts.new(p + d * L)
            fs = [bm.faces.new((b1, b2, b3)), bm.faces.new((b1, tip, b2)), bm.faces.new((b2, tip, b3)),
                  bm.faces.new((b3, tip, b1))]
            for g in fs:
                g.material_index = f.material_index
        verts = [vx for vx in bm.verts if vx not in before]
        for vx in verts:                       # nothing hangs below the ground it stands on
            vx.co.z = max(vx.co.z, CLEAR * W)
        bmesh.ops.recalc_face_normals(bm, faces=list(fs))
        weigh(verts, bone, like=p if bone is None else None)

    def to_game_size(self, mesh_ob, rig):
        k = 1.0 / self.W
        for vtx in mesh_ob.data.vertices:
            vtx.co *= k
        bpy.context.view_layer.objects.active = rig
        for o in bpy.context.scene.objects:
            o.select_set(o is rig)
        bpy.ops.object.mode_set(mode="EDIT")
        # Every joint read first, then set: a joint two connected bones share is one point, and setting
        # the child's head moves its parent's tail too, so scaling them one after the other scaled it twice.
        ends = [(b, b.head * k, b.tail * k) for b in rig.data.edit_bones]
        for b, head, tail in ends:
            b.head, b.tail = head, tail
        bpy.ops.object.mode_set(mode="OBJECT")


# --- The whole run ------------------------------------------------------------------------------

def clear_scene():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    for coll in (bpy.data.meshes, bpy.data.armatures, bpy.data.materials, bpy.data.cameras, bpy.data.lights):
        for d in list(coll):
            coll.remove(d)
    for c in list(bpy.data.collections):
        bpy.data.collections.remove(c)


def build(key, look="A", collection=None):
    spec = SPECS[key](look)
    if collection is None:
        collection = bpy.data.collections.new(spec["name"])
        bpy.context.scene.collection.children.link(collection)
    rig, mesh_ob = Dog(spec).build(collection)
    return spec, rig, mesh_ob


def report(spec, rig, mesh_ob):
    """Its size at the game's scale, against the character sheet's."""
    xs = [v.co for v in mesh_ob.data.vertices]
    lo = Vector((min(p.x for p in xs), min(p.y for p in xs), min(p.z for p in xs)))
    hi = Vector((max(p.x for p in xs), max(p.y for p in xs), max(p.z for p in xs)))
    loose = [v.index for v in mesh_ob.data.vertices if sum(g.weight for g in v.groups) < 1e-3]
    print("%s (%s): %.3f wide, %.3f long, %.3f high; %d faces, %d bones; %d vertices unskinned" % (
        spec["name"], spec["look"], hi.x - lo.x, hi.y - lo.y, hi.z, len(mesh_ob.data.polygons),
        len([b for b in rig.data.bones if b.use_deform]), len(loose)))
    if loose:
        raise RuntimeError("%s: %d vertices with no weight" % (spec["name"], len(loose)))


def export(spec, rig, mesh_ob):
    for o in bpy.context.scene.objects:
        o.select_set(o in (rig, mesh_ob))
    bpy.context.view_layer.objects.active = rig
    path = os.path.join(OUT, "dog_%s.glb" % spec["key"])
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_def_bones=True,
                              export_animations=False, export_yup=True, export_apply=False,
                              export_materials="EXPORT", export_extras=False, export_skins=True,
                              export_morph=False, export_lights=False, export_cameras=False)
    print("exported", path)


def main(argv):
    only = list(SPECS)
    looks = {}
    save = True
    for i, a in enumerate(argv):
        if a == "--only":
            only = argv[i + 1].split(",")
        elif a == "--look":
            looks = dict(x.split("=") for x in argv[i + 1].split(","))
        elif a == "--no-save":
            save = False
    clear_scene()
    for key in only:
        spec, rig, mesh_ob = build(key, looks.get(key, "A"))
        report(spec, rig, mesh_ob)
        if save:
            export(spec, rig, mesh_ob)
    if save and only == list(SPECS):
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "dogs.blend"), compress=False)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])

# The town's men on the male human: Josephbburg's male figure ("Human Basic Shapes- male and female basemesh",
# Blend Swap 72307, Creative Commons Attribution 3.0, so Josephbburg must be credited), as made game-ready in
# assets/characters/humans.blend by prepare_humans.py, stood up, dressed as one of Level 2's people and given the
# clips the town's people play (tools/blender/animate_human_male.py). Level 2's decision 4 (CHANGE-BRIEF.md, kept
# 16 Dec 2026): "Lot 1's owner and the officer: human_male.glb, dressed". Made on 19 Dec 2026 at the author's word,
# "Build human_male's clips": the animal-control officer (WHO "officer"), then lot 1's owner for task 4. The owner was
# taken out of the game on 20 Dec 2026 at the author's word ("remove the house owner completely"), and his DRESS entry
# with him; the dressing options only he used (robe_hem, v_neck, a fringe of hair) stay in the code, unused.
#
# Claude Code wrote this and runs it in a background Blender; nothing in it is downloaded or made by a generative
# model but Josephbburg's figure. It:
#   - stands him as the camper on the male human stands (build_human_camper.py's STAND: shoulders down, arms hanging
#     a little out with the elbows soft, fingers loosely curled, legs a little apart, toes out) and makes that his rig's
#     rest pose, then centres him, rig and all, on the middle of his feet, his soles on the ground;
#   - dresses him in flat colours on his own body, cut along clean seams first (the belt, the boots' tops, the cuffs,
#     the collar): no clothes over the body, so nothing pokes through as he moves. Then the small things, each a mesh
#     of its own on his surface: a cap, a nose, eyes and brows, and the clothes' details (DRESS);
#   - gives every one of those the bone weights of the nearest point of his body, so they move as the skin under them;
#   - keys the town's clips (animate_human_male.py) and exports assets/characters/human_<who>.glb (+Y up, his 62
#     deforming bones, skinned, every clip sampled on every frame) and saves human_<who>.blend beside it.
#
# Run it from the repository's folder (Windows, Git Bash); the person is the word after "--" ("officer"), and
# HUMAN_MALE_OUT, a folder, writes the .blend and .glb there instead (a test):
#   "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b -t 1 --factory-startup --disable-autoexec \
#       --python-exit-code 1 --python tools/blender/build_human_male.py -- officer

import bpy, bmesh, math, os, sys
from mathutils import Vector, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
from mathutils.interpolate import poly_3d_calc

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
HUMANS = os.path.join(REPO, "assets", "characters", "humans.blend")
OUT_DIR = os.environ.get("HUMAN_MALE_OUT") or os.path.join(REPO, "assets", "characters")
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
WHO = ARGS[0] if ARGS else "officer"

# The camper on the male human's stance, from the man's T-pose (degrees): build_human_camper.py's STAND.
STAND = dict(clav=6.0, arm=78.0, elbow=10.0, curl=(12, 20, 16), thumb=12, leg_out=1.6, toe_out=9.0)

# --- The seams, in his standing rest pose (metres over his soles) ---------------------------------------------------
BOOT_TOP = 0.15          # the boots' tops, round his shins
BELT = (0.965, 1.025)    # the belt, round his waist (his hips' joint is at 0.985)
COLLAR = (1.455, 1.505)  # the shirt's collar, round the foot of his neck
CUFF = 0.012             # the cuffs end this far short of his wrists' joints, toward his elbows
HAIR_FROM = 1.695        # his hair, over the back and top of his head, above this

# --- How each person is dressed: the colours of their body's parts, and their small things --------------------------
DRESS = {
    "officer": dict(
        # Animal control: a khaki shirt with long sleeves, olive trousers, a black belt, dark boots, a blue cap.
        colours=dict(shirt="c2ad80", collar="a8915f", trousers="454f3b", belt="1d1d1d", boots="2b2622",
                     skin="c99a78", hair="3a2a20"),
        cap=dict(colour="2f5d7c", brim="24475e", button="24475e"),
        face=dict(nose=True, brows="3a2a20", eyes="1b1715", moustache="3a2a20"),
        # (name, colour, where, what): "chest" things lie on his shirt's front, "arm" on each upper arm's outside
        bits=[("Badge", "d8b24a", "chest", dict(x=0.085, z=1.385, w=0.045, h=0.052, shape="shield")),
              ("PocketFlaps", "a8915f", "chest", dict(x=0.082, z=1.335, w=0.085, h=0.026, both=True)),
              ("Placket", "b39f72", "chest", dict(x=0.0, z=1.24, w=0.026, h=0.42)),
              ("Buttons", "6a5a3e", "chest", dict(x=0.0, zs=(1.42, 1.33, 1.24, 1.15, 1.06), r=0.007)),
              ("Buckle", "b8943a", "belt", dict(x=0.0, w=0.055, h=0.045)),
              ("Patches", "2f5d7c", "arm", dict(down=0.30, w=0.055, h=0.065))]),
}

FLAT = {}


def flat_material(hexc):
    """One flat colour, rough, as the town's other plain figures (prepare_humans.py's)."""
    if hexc in FLAT:
        return FLAT[hexc]
    mat = bpy.data.materials.new("HM_" + hexc)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    srgb = [int(hexc[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in srgb]
    bsdf.inputs["Base Color"].default_value = (*lin, 1.0)
    bsdf.inputs["Roughness"].default_value = 1.0
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    mat.diffuse_color = (*lin, 1.0)
    FLAT[hexc] = mat
    return mat


def only(*objects):
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    for o in objects:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]


def turn(r, name, axis, deg):
    """Turn a pose bone by `deg` about a world axis through its posed head (the rig sits at the identity)."""
    bpy.context.view_layer.update()
    pb = r.pose.bones[name]
    p = pb.head.copy()
    pb.matrix = Matrix.Translation(p) @ Matrix.Rotation(math.radians(deg), 4, axis) @ Matrix.Translation(-p) @ pb.matrix
    bpy.context.view_layer.update()


def stand(r, P):
    """build_human_camper.py's stand(): the camper's stance from the T-pose."""
    for pb in r.pose.bones:
        pb.rotation_mode = "QUATERNION"; pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0); pb.scale = (1, 1, 1)
    for s, sd, cl in ((1, "l", "R"), (-1, "r", "L")):
        turn(r, "chest_" + cl, "Y", s * P["clav"])
        turn(r, "Hum_" + sd, "Y", s * P["arm"])
        turn(r, "Hum_" + sd + ".001", "X", -P["elbow"])
        for f in ("pink", "ring", "mid", "point"):
            for k, c in zip(("", ".001", ".002"), P["curl"]):
                turn(r, "%s_%s%s" % (f, sd, k), "Y", s * c)
        turn(r, "thumb_" + sd, "X", -P["thumb"]); turn(r, "thumb_" + sd + ".001", "X", -P["thumb"])
        turn(r, "thigh_" + sd, "Y", -s * P["leg_out"])
        turn(r, "thigh_" + sd, "Z", s * P["toe_out"])


def dominant(ob):
    """Each vertex's strongest bone."""
    names = {g.index: g.name for g in ob.vertex_groups}
    return [names[max(v.groups, key=lambda g: g.weight).group] if v.groups else None for v in ob.data.vertices]


# --- The man, on his own, stood and centred ---------------------------------------------------------------------
bpy.ops.wm.open_mainfile(filepath=HUMANS, load_ui=False, use_scripts=False)
for n in ("Human_Female", "Human_Female_rig"):
    o = bpy.data.objects[n]; d = o.data; bpy.data.objects.remove(o)
    if d.users == 0:
        (bpy.data.meshes if isinstance(d, bpy.types.Mesh) else bpy.data.armatures).remove(d)
rig = bpy.data.objects["Human_Male_rig"]; body = bpy.data.objects["Human_Male"]
if rig.animation_data:
    rig.animation_data.action = None
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)
assert rig.matrix_world == Matrix.Identity(4) and body.matrix_world == Matrix.Identity(4)

rig.data.pose_position = "POSE"
stand(rig, STAND)
only(body)
bpy.ops.object.modifier_apply(modifier=next(md for md in body.modifiers if md.type == "ARMATURE").name)
only(rig)
bpy.ops.object.mode_set(mode="POSE"); bpy.ops.pose.armature_apply(selected=False); bpy.ops.object.mode_set(mode="OBJECT")
md = body.modifiers.new("Armature", "ARMATURE"); md.object = rig

feet = [v.co for v in body.data.vertices if v.co.z < 0.10]
mid = Vector(((min(p.x for p in feet) + max(p.x for p in feet)) / 2, (min(p.y for p in feet) + max(p.y for p in feet)) / 2,
              min(v.co.z for v in body.data.vertices)))
body.data.transform(Matrix.Translation(-mid)); body.data.update()
before = {b.name: (b.head_local.copy(), b.tail_local.copy()) for b in rig.data.bones}
rig.data.transform(Matrix.Translation(-mid))     # every joint moved once (build_human_camper.py's lesson)
for b in rig.data.bones:
    h, t = before[b.name]
    assert (b.head_local - (h - mid)).length < 1e-5 and (b.tail_local - (t - mid)).length < 1e-5, b.name

NAME = "Human" + WHO.capitalize()
rig.name = rig.data.name = NAME + "_rig"
body.name = body.data.name = NAME + "_Body"
coll = bpy.data.collections.new(NAME); bpy.context.scene.collection.children.link(coll)
for o in (rig, body):
    for c in list(o.users_collection):
        c.objects.unlink(o)
    coll.objects.link(o)

B = rig.data.bones
def head_of(n): return B[n].head_local.copy()
def tail_of(n): return B[n].tail_local.copy()


# --- Dressed: his body cut along the seams, each face given its part's colour -------------------------------------
dress = DRESS[WHO]
col = dress["colours"]
boot_top = dress.get("boot_top", BOOT_TOP)
robe_hem = dress.get("robe_hem")
ARM = {"l": ("Hum_l", "Hum_l.001"), "r": ("Hum_r", "Hum_r.001")}
HAND_BONES = lambda k: ("Hum_%s.002" % k, "HAND2_%s" % k, "HAND2_%s.001" % k) + tuple(
    "%s_%s%s" % (f, k, x) for f in ("pink", "ring", "mid", "point", "thumb") for x in ("", ".001", ".002", ".003"))
wrist = {k: head_of("Hum_%s.002" % k) for k in "lr"}
fore = {k: (head_of("Hum_%s.002" % k) - head_of("Hum_%s.001" % k)).normalized() for k in "lr"}

bm = bmesh.new(); bm.from_mesh(body.data)
deform = bm.verts.layers.deform.active
gname = {g.index: g.name for g in body.vertex_groups}
def vdom(v):
    w = v[deform]
    return gname[max(w.items(), key=lambda kv: kv[1])[0]] if w else None
def cut(co, no, faces=None):
    geom = list(bm.verts) + list(bm.edges) + list(faces if faces is not None else bm.faces)
    bmesh.ops.bisect_plane(bm, geom=geom, dist=1e-5, plane_co=co, plane_no=no, clear_inner=False, clear_outer=False)
def side_of(f):
    return "l" if f.calc_center_median().x > 0 else "r"
for z in (boot_top, BELT[0], BELT[1], COLLAR[0], COLLAR[1]) + ((robe_hem,) if robe_hem else ()):
    cut(Vector((0, 0, z)), Vector((0, 0, 1)))
for k in "lr":
    arm_faces = [f for f in bm.faces if side_of(f) == k and any(vdom(v) in HAND_BONES(k) + ARM[k] for v in f.verts)]
    cut(wrist[k] - fore[k] * CUFF, fore[k], arm_faces)
vn = dress.get("v_neck")
CHEST_Y = head_of("chest").y
def front_torso(f):
    c = f.calc_center_median()
    return c.y < CHEST_Y and vn["bottom"] - 0.03 < c.z < COLLAR[1] + 0.02 and abs(c.x) < 0.2 and not any(
        vdom(v) and vdom(v).startswith(("Hum_", "HAND2", "pink", "ring", "mid", "point", "thumb")) for v in f.verts)
if vn:
    for s_ in (1, -1):
        for off in (0.0, vn["lapel"]):
            # the line x = s * (slope * (z - bottom) + off) on his front
            n = Vector((s_, 0.0, -vn["slope"])).normalized()
            cut(Vector((s_ * off, 0.0, vn["bottom"])), n, [f for f in bm.faces if front_torso(f)])
bm.verts.ensure_lookup_table()
# new vertices from the cuts take their weights from the cut edges' ends (bisect_plane interpolates custom data)

head_c = (head_of("head") + head_of("neck")) / 2
def part_of(f):
    c = f.calc_center_median()
    doms = [vdom(v) for v in f.verts]
    d = max(set(doms), key=doms.count)
    k = "l" if c.x > 0 else "r"
    if d in HAND_BONES(k) or d in ARM[k]:
        return "skin" if (c - (wrist[k] - fore[k] * CUFF)).dot(fore[k]) > 0 else "shirt"
    if d in ("head", "neck"):
        if c.z < COLLAR[1]:
            return "collar"
        behind = c.y - head_of("head").y
        if dress.get("hair") == "fringe":       # bald on top: a fringe round the back and sides
            return "hair" if 1.585 < c.z < 1.735 and behind > 0.02 else "skin"
        return "hair" if c.z > HAIR_FROM or (c.z > 1.60 and behind > 0.045) else "skin"
    if d and d.startswith("FOOT") or c.z < boot_top:
        return "boots" if c.z < boot_top else "trousers"
    if c.z < BELT[0]:
        return "shirt" if robe_hem and c.z > robe_hem else "trousers"
    if c.z < BELT[1]:
        return "belt"
    if vn and c.y < CHEST_Y and vn["bottom"] < c.z < COLLAR[1] + 0.02 and abs(c.x) < 0.2:
        edge = vn["slope"] * (c.z - vn["bottom"])
        if abs(c.x) < edge:
            return "trousers"              # his pyjama top, in the gown's open V
        if abs(c.x) < edge + vn["lapel"]:
            return "collar"                # the gown's lapels
        return "shirt"
    if c.z > COLLAR[0] and abs(c.x) < 0.10:
        return "collar"
    return "shirt"

body.data.materials.clear()
slots = {}
for f in bm.faces:
    p = part_of(f)
    if p not in slots:
        slots[p] = len(slots); body.data.materials.append(flat_material(col[p]))
    f.material_index = slots[p]
    f.smooth = False
bm.to_mesh(body.data); bm.free(); body.data.update()

# --- His small things, each its own mesh on his surface, skinned as the body under them ---------------------------
verts0 = [v.co.copy() for v in body.data.vertices]
bvh = BVHTree.FromPolygons(verts0, [tuple(p.vertices) for p in body.data.polygons])
vw = [{gname[g.group]: g.weight for g in v.groups} for v in body.data.vertices]


def surface_front(x, z, toward=Vector((0, 1, 0)), start=-1.0):
    """Where a ray from in front of him (y = start), going `toward`, meets his body at (x, z)."""
    hit = bvh.ray_cast(Vector((x, start, z)), toward)
    assert hit[0] is not None, (x, z)
    return hit[0], hit[1]


def skin_like_body(ob, max_bones=4):
    """ob's vertices take the weights of the nearest point of his body: the corners of that face, blended."""
    for g in list(ob.vertex_groups): ob.vertex_groups.remove(g)
    for v in ob.data.vertices:
        loc, nor, fi, dist = bvh.find_nearest(v.co)
        poly = body.data.polygons[fi]
        ws = poly_3d_calc([verts0[i] for i in poly.vertices], loc)
        acc = {}
        for i, w in zip(poly.vertices, ws):
            for n, x in vw[i].items():
                acc[n] = acc.get(n, 0.0) + w * x
        top = sorted(acc.items(), key=lambda kv: -kv[1])[:max_bones]
        s = sum(x for _, x in top) or 1.0
        for n, x in top:
            if x / s > 1e-4:
                g = ob.vertex_groups.get(n) or ob.vertex_groups.new(name=n)
                g.add([v.index], x / s, "REPLACE")


def new_part(name, bmesh_fill, hexc):
    me = bpy.data.meshes.new(NAME + "_" + name)
    b2 = bmesh.new()
    bmesh_fill(b2)
    b2.to_mesh(me); b2.free()
    for p in me.polygons:
        p.use_smooth = False
    me.materials.append(flat_material(hexc))
    ob = bpy.data.objects.new(NAME + "_" + name, me)
    coll.objects.link(ob)
    ob.parent = rig
    skin_like_body(ob)
    m = ob.modifiers.new("Armature", "ARMATURE"); m.object = rig
    return ob


def plate(b2, centre, normal, up, w, h, depth=0.004, out=0.003, shape="rect"):
    """A thin plate lying on his surface at centre, facing along normal, `up` its up."""
    n = normal.normalized(); u = (up - n * up.dot(n)).normalized(); r = u.cross(n)
    if shape == "shield":
        outline = [(-0.5, 0.5), (0.5, 0.5), (0.5, -0.05), (0.0, -0.5), (-0.5, -0.05)]
    elif shape == "oval":
        outline = [(0.5 * math.cos(a), 0.5 * math.sin(a)) for a in (math.tau * i / 8 for i in range(8))]
    else:
        outline = [(-0.5, 0.5), (0.5, 0.5), (0.5, -0.5), (-0.5, -0.5)]
    base = centre + n * out
    back = [b2.verts.new(base + r * (a * w) + u * (b * h)) for a, b in outline]
    front = [b2.verts.new(base + n * depth + r * (a * w) + u * (b * h)) for a, b in outline]
    b2.faces.new(front)
    b2.faces.new(list(reversed(back)))
    for i in range(len(outline)):
        j = (i + 1) % len(outline)
        b2.faces.new((back[i], back[j], front[j], front[i]))


def ring_pts(cx, cy, z, rad, n):
    return [Vector((cx + rad[i] * math.sin(math.tau * i / n), cy - rad[i] * math.cos(math.tau * i / n), z)) for i in range(n)]


# the head: its middle, and how far its surface is from it every way (rays from inside it)
hv = [verts0[i] for i, w in enumerate(vw) if w and max(w, key=w.get) == "head"]
H_TOP = max(p.z for p in hv)
H_MID = Vector((sum(p.x for p in hv) / len(hv), sum(p.y for p in hv) / len(hv), 1.665))
def head_reach(d):
    hit = bvh.ray_cast(H_MID, d.normalized())
    return (hit[0] - H_MID).length if hit[0] else None

# The cap: a crown over his head from his brow up, a button on top, a brim out in front, low-poly
cap = dress.get("cap")
CAP_N = 14
CAP_GAP = 0.011
CAP_FOOT = 1.70
if cap:
    def cap_crown(b2):
        rows = []
        foot_z = CAP_FOOT - H_MID.z
        for j, el in enumerate((None, 20.0, 42.0, 64.0)):
            row = []
            for i in range(CAP_N):
                a = math.tau * i / CAP_N
                hz = Vector((math.sin(a), -math.cos(a), 0.0))
                if el is None:          # the foot: level all round, a little lower at the back
                    zz = foot_z - 0.015 * max(0.0, -math.cos(a))
                    d = Vector((hz.x, hz.y, 0)) * 0.2 + Vector((0, 0, zz))
                    d = Vector((hz.x, hz.y, zz / 0.2)).normalized()
                else:
                    e = math.radians(el)
                    d = Vector((hz.x * math.cos(e), hz.y * math.cos(e), math.sin(e)))
                rr = head_reach(d) or 0.1
                p = H_MID + d * (rr + CAP_GAP + (0.006 if el and el > 30 else 0.0))
                if el is None:
                    p.z = CAP_FOOT - 0.015 * max(0.0, -math.cos(a))
                row.append(b2.verts.new(p))
            rows.append(row)
        top = b2.verts.new(Vector((H_MID.x, H_MID.y + 0.004, H_TOP + CAP_GAP + 0.014)))
        for j in range(len(rows) - 1):
            for i in range(CAP_N):
                k = (i + 1) % CAP_N
                b2.faces.new((rows[j][i], rows[j][k], rows[j + 1][k], rows[j + 1][i]))
        for i in range(CAP_N):
            b2.faces.new((rows[-1][i], rows[-1][(i + 1) % CAP_N], top))
        # its inside, so it isn't hollow seen from below
        b2.faces.new(list(reversed(rows[0])))
    new_part("Cap", cap_crown, cap["colour"])

    def cap_brim(b2):
        # the brim's back edge follows the crown's foot round his front; it stands out 0.075 m, tipping down a little
        pts, outs = [], []
        span = range(-4, 5)
        for i in span:
            a = math.tau * i / (CAP_N * 2.0) * 1.15
            d = Vector((math.sin(a), -math.cos(a), (CAP_FOOT - H_MID.z) / 0.2)).normalized()
            rr = head_reach(d) or 0.1
            p = H_MID + d * (rr + CAP_GAP); p.z = CAP_FOOT + 0.004
            hz = Vector((math.sin(a), -math.cos(a), 0.0))
            reach = 0.072 * math.cos(a * 1.6) + 0.012
            pts.append(p); outs.append(p + hz * reach + Vector((0, 0, -0.016)))
        top = [b2.verts.new(p) for p in pts] + [b2.verts.new(p) for p in reversed(outs)]
        bot = [b2.verts.new(v.co + Vector((0, 0, -0.008))) for v in top]
        n = len(pts)
        for i in range(n - 1):
            b2.faces.new((top[i], top[i + 1], top[2 * n - 2 - i], top[2 * n - 1 - i]))
            b2.faces.new((bot[2 * n - 1 - i], bot[2 * n - 2 - i], bot[i + 1], bot[i]))
        for i in range(2 * n):
            j = (i + 1) % (2 * n)
            b2.faces.new((top[j], top[i], bot[i], bot[j]))
    new_part("CapBrim", cap_brim, cap["brim"])

# The face: a nose, eyes, brows (and a moustache), on the front of his head
face = dress.get("face", {})
if face:
    nose_at, nose_n = surface_front(0.0, 1.632)
    def nose(b2):
        n = nose_n.normalized(); u = Vector((0, 0, 1)); r = u.cross(n).normalized(); u = n.cross(r)
        tip = b2.verts.new(nose_at + n * 0.03 + u * -0.006)
        base = [b2.verts.new(nose_at - n * 0.004 + r * x + u * y)
                for x, y in ((-0.014, -0.018), (0.014, -0.018), (0.008, 0.026), (-0.008, 0.026))]
        for i in range(4):
            b2.faces.new((base[i], base[(i + 1) % 4], tip))
        b2.faces.new(list(reversed(base)))
    new_part("Nose", nose, col["skin"])
    def eyes(b2):
        for x in (-0.034, 0.034):
            p, n = surface_front(x, 1.668)
            plate(b2, p, n, Vector((0, 0, 1)), 0.016, 0.011, depth=0.003, out=0.001, shape="oval")
    new_part("Eyes", eyes, face["eyes"])
    def brows(b2):
        for x in (-0.036, 0.036):
            p, n = surface_front(x, 1.688)
            tilt = Vector((0, 0, 1)) + Vector((1 if x > 0 else -1, 0, 0)) * 0.25
            plate(b2, p, n, tilt, 0.03, 0.008, depth=0.004, out=0.001)
    new_part("Brows", brows, face["brows"])
    if face.get("moustache"):
        def moustache(b2):
            p, n = surface_front(0.0, 1.603)
            plate(b2, p, n, Vector((0, 0, 1)), 0.05, 0.012, depth=0.008, out=0.002)
        new_part("Moustache", moustache, face["moustache"])

# The clothes' details
for name, hexc, where, d in dress.get("bits", []):
    def fill(b2, where=where, d=d):
        if where == "chest":
            xs = [d["x"], -d["x"]] if d.get("both") else [d["x"]]
            if "zs" in d:
                for z in d["zs"]:
                    p, n = surface_front(d["x"], z)
                    plate(b2, p, n, Vector((0, 0, 1)), d["r"] * 2, d["r"] * 2, depth=0.004, out=0.002, shape="oval")
                return
            for x in xs:
                p, n = surface_front(x, d["z"])
                plate(b2, p, n, Vector((0, 0, 1)), d["w"], d["h"], depth=0.004, out=0.002, shape=d.get("shape", "rect"))
        elif where == "belt":
            p, n = surface_front(d["x"], (BELT[0] + BELT[1]) / 2 - d.get("drop", 0.0))
            plate(b2, p, n, Vector((0, 0, 1)), d["w"], d["h"], depth=0.006, out=0.002 + d.get("drop", 0.0) * 0.15)
        elif where == "arm":
            for k in "lr":
                s = 1 if k == "l" else -1
                a, e = head_of("Hum_%s" % k), head_of("Hum_%s.001" % k)
                at = a + (e - a).normalized() * d["down"] * (e - a).length / max((e - a).length, 1e-6) * 1.0
                at = a + (e - a) * (d["down"] / (e - a).length)
                hit = bvh.ray_cast(at + Vector((s * 0.4, 0, 0)), Vector((-s, 0, 0)))
                assert hit[0] is not None, name
                plate(b2, hit[0], hit[1], (a - e), d["w"], d["h"], depth=0.003, out=0.002, shape="oval")
    new_part(name, fill, hexc)

parts = [o for o in coll.objects if o.type == "MESH"]
tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in parts)
ws = [v.co for o in parts for v in o.data.vertices]
print("HUMAN %s: %d parts, %d triangles, %.3f x %.3f x %.3f m, lowest %.4f, centred by (%.4f, %.4f, %.4f)" % (
    WHO.upper(), len(parts), tris, max(p.x for p in ws) - min(p.x for p in ws), max(p.y for p in ws) - min(p.y for p in ws),
    max(p.z for p in ws) - min(p.z for p in ws), min(p.z for p in ws), -mid.x, -mid.y, -mid.z))
print("PARTS", sorted(slots, key=slots.get))

# --- His clips (animate_human_male.py), then the files -------------------------------------------------------------
ANIM = os.path.join(HERE, "animate_human_male.py")
if os.path.exists(ANIM) and "--no-anim" not in ARGS:
    A = {"__name__": "animate_human_male", "__file__": ANIM}
    exec(compile(open(ANIM, encoding="utf-8").read(), ANIM, "exec"), A)
    A["animate"](rig, body)
    os.makedirs(OUT_DIR, exist_ok=True)
    out = os.path.join(OUT_DIR, "human_%s" % WHO)
    bpy.ops.wm.save_as_mainfile(filepath=out + ".blend", compress=True)
    A["export_glb"](rig, out + ".glb")
    print("SAVED", out + ".blend", "| EXPORTED", out + ".glb", os.path.getsize(out + ".glb"), "bytes")
else:
    out = os.path.join(OUT_DIR, "human_%s_dressed" % WHO)
    os.makedirs(OUT_DIR, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=out + ".blend", compress=True)
    print("SAVED", out + ".blend", "(no clips)")

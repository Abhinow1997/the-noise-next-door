# The fire keeper's box as a real cardboard box (27 Nov 2026), at the author's request: "for the scare the camper the
# box needs to be like a real moveable model where it doesnt feel like a box at at all", then, from Claude Code's
# options, "A real cardboard box" and "Dragged, but alive". It replaces Viktor Sano's CC0 cube (Box1), which was a
# closed block with a photo texture, its top cut into two flaps in code (scripts/keeper_box.gd before this).
#
# Claude Code wrote this and ran it in a background Blender. Nothing is downloaded or traced: it's built from
# numbers. It makes:
#   - `Walls`: an open box, the size the old one was shown at (SIZE: 0.56 x 0.44 m, 0.354 m tall), its walls and
#     bottom card THICK thick, brown outside, duller inside, the cut card's edge pale along the rim. A few dents
#     (DENTS): the back wall pushed in near a top corner, one end wall pushed in low, a crumpled top corner. Flat
#     shaded, so the dents show as facets. On it: the cut tape down each end (the box was taped shut down the
#     middle of its top and cut open), a shipping label with a barcode and lines of writing, and two "this way up"
#     arrows, on its front (-Y here, +Z in Godot, toward the game's camera).
#   - Four flaps, each its own object with its origin on its hinge, lying shut (so the game turns each about its
#     hinge to open it, keeper_box.gd): `Flap_YN` and `Flap_YP`, the long ones on the front and back walls, each with
#     its half of the cut tape along its free edge; `Flap_XN` and `Flap_XP`, the short ones on the ends, under the
#     long ones when shut. All four are half the box's depth deep, as a real box's are (a regular slotted carton).
# then saves assets/props/keeper_box/keeper_box.blend and exports keeper_box.glb next to it.
#
# Run it from the repository's folder (Windows, Git Bash), on one thread so the .glb comes out the same every time:
#   "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b -t 1 --factory-startup --disable-autoexec \
#       --python-exit-code 1 --python tools/blender/build_keeper_box.py

import bpy, bmesh, os, math
from mathutils import Vector

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(REPO, "assets", "props", "keeper_box")
BLEND_OUT = os.path.join(OUT, "keeper_box.blend")
GLB_OUT = os.path.join(OUT, "keeper_box.glb")

# Its outside, in metres: long (X), deep (Y) and tall (Z); the size the old box was shown at, so the game's reach,
# grip and hiding place stay as they were (keeper_box.gd SIZE).
L, D, H = 0.56, 0.44, 0.354
# The card's thickness (exaggerated a little, so the rim reads at the game's camera).
THICK = 0.008
# The flaps: how deep each is (half the box's depth), and the gap down the middle where the long ones meet, and at
# their ends.
FLAP = D / 2.0
SEAM = 0.003
# The walls' grid (each wall's faces), so the dents have corners to bend at.
XS = [-L / 2, -0.14, 0.0, 0.14, L / 2]
YS = [-D / 2, -0.073, 0.073, D / 2]
ZS = [0.0, 0.12, 0.27, H]
# The dents: a corner of the grid on the outside and how far it moves (x, y, z, m). Kept off the front's label and
# arrows, and off the tape at the ends.
DENTS = [
    ((0.14, D / 2, 0.27), (0.0, -0.013, 0.0)),        # the back wall, pushed in near its top right
    ((0.14, D / 2, 0.12), (0.0, -0.006, 0.0)),
    ((0.0, D / 2, 0.27), (0.0, -0.004, 0.0)),
    ((-L / 2, -0.073, 0.12), (0.011, 0.0, 0.0)),     # the left end, pushed in low
    ((-L / 2, 0.073, 0.12), (0.005, 0.0, 0.0)),
    ((L / 2, D / 2, H), (-0.007, -0.006, -0.006)),   # its back right top corner, crumpled
    ((L / 2, 0.073, 0.27), (-0.004, 0.0, 0.0)),
    ((-L / 2, -D / 2, 0.0), (0.004, 0.004, 0.0)),    # its front left foot, scuffed in
]
# The tape (cut down the middle of the top): how wide the roll was, and how far down each end it ran.
TAPE_W = 0.048
TAPE_DOWN = 0.075
# How far out from a face its print and tape sit (m), so they don't flicker into it.
OFF = 0.0012
COLORS = {"outside": "a97e52", "inside": "8b6744", "edge": "d4b78a", "tape": "c99d58", "label": "ece7da",
          "ink": "2a231d"}
ROUGH = {"tape": 0.6}


def lin(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)


def material(name):
    m = bpy.data.materials.new("Card_" + name.capitalize())
    if m.node_tree is None:
        m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    sock = {s.identifier: s for s in bsdf.inputs}
    sock["Base Color"].default_value = (*lin(COLORS[name]), 1.0)
    sock["Roughness"].default_value = ROUGH.get(name, 0.95)
    m.diffuse_color = (*lin(COLORS[name]), 1.0)
    return m


def link(name, mesh, at=(0.0, 0.0, 0.0)):
    ob = bpy.data.objects.new(name, mesh)
    ob.location = at
    bpy.context.scene.collection.objects.link(ob)
    return ob


def outward(bm, middle):
    # Each face's front away from `middle`.
    bm.normal_update()
    for f in bm.faces:
        if f.normal.dot(f.calc_center_median() - middle) < 0.0:
            f.normal_flip()
    bm.normal_update()


def solidify(ob, thick):
    # The card's thickness, inward from the faces' fronts: the inside on the material after, the cut edge on the one
    # after that.
    mod = ob.modifiers.new("Card", "SOLIDIFY")
    mod.thickness = thick
    mod.offset = -1.0
    mod.use_even_offset = True
    mod.use_rim = True
    mod.material_offset = 1
    mod.material_offset_rim = 2
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)
    bpy.ops.object.modifier_apply(modifier=mod.name)
    ob.select_set(False)


def walls(mats):
    bm = bmesh.new()
    verts = {}

    def v(x, y, z):
        k = (round(x, 5), round(y, 5), round(z, 5))
        if k not in verts:
            verts[k] = bm.verts.new((x, y, z))
        return verts[k]

    for sy in (-D / 2, D / 2):                                   # front and back
        for i in range(len(XS) - 1):
            for j in range(len(ZS) - 1):
                bm.faces.new((v(XS[i], sy, ZS[j]), v(XS[i + 1], sy, ZS[j]), v(XS[i + 1], sy, ZS[j + 1]),
                              v(XS[i], sy, ZS[j + 1])))
    for sx in (-L / 2, L / 2):                                   # the ends
        for i in range(len(YS) - 1):
            for j in range(len(ZS) - 1):
                bm.faces.new((v(sx, YS[i], ZS[j]), v(sx, YS[i + 1], ZS[j]), v(sx, YS[i + 1], ZS[j + 1]),
                              v(sx, YS[i], ZS[j + 1])))
    for i in range(len(XS) - 1):                                 # the bottom
        for j in range(len(YS) - 1):
            bm.faces.new((v(XS[i], YS[j], 0.0), v(XS[i + 1], YS[j], 0.0), v(XS[i + 1], YS[j + 1], 0.0),
                          v(XS[i], YS[j + 1], 0.0)))
    outward(bm, Vector((0.0, 0.0, H * 0.5)))
    for at, by in DENTS:
        verts[tuple(round(c, 5) for c in at)].co += Vector(by)
    bm.normal_update()
    mesh = bpy.data.meshes.new("Walls")
    bm.to_mesh(mesh)
    bm.free()
    for m in (mats["outside"], mats["inside"], mats["edge"]):
        mesh.materials.append(m)
    ob = link("Walls", mesh)
    solidify(ob, THICK)
    return ob


def flat_piece(name, corners_by_face, mat, middle):
    # A thin flat piece on the outside of a face (tape, the label, its print): each face a list of corners.
    bm = bmesh.new()
    for corners in corners_by_face:
        bm.faces.new([bm.verts.new(c) for c in corners])
    outward(bm, middle)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(mat)
    return link(name, mesh)


def front_rect(x0, x1, z0, z1, out):
    y = -D / 2 - out
    return [(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)]


def print_on_walls(mats):
    middle = Vector((0.0, 0.0, H * 0.5))
    pieces = []
    # The cut tape down each end, from the rim.
    for sx in (-1.0, 1.0):
        x = sx * (L / 2 + OFF)
        pieces.append(flat_piece("TapeEnd", [[(x, -TAPE_W / 2, H - TAPE_DOWN), (x, TAPE_W / 2, H - TAPE_DOWN),
                                              (x, TAPE_W / 2, H), (x, -TAPE_W / 2, H)]], mats["tape"], middle))
    # The shipping label, on the front's left, and its barcode and writing.
    pieces.append(flat_piece("Label", [front_rect(-0.205, -0.075, 0.13, 0.225, OFF)], mats["label"], middle))
    ink = []
    x = -0.195
    for w in (0.004, 0.002, 0.006, 0.002, 0.003, 0.005, 0.002, 0.004, 0.002, 0.006, 0.003, 0.002, 0.005, 0.003):
        ink.append(front_rect(x, x + w, 0.14, 0.168, OFF * 2))
        x += w + 0.0035
    for z, length in ((0.181, 0.092), (0.194, 0.07), (0.207, 0.1)):
        ink.append(front_rect(-0.195, -0.195 + length, z, z + 0.0055, OFF * 2))
    # Two "this way up" arrows, on the front's right.
    for cx in (0.13, 0.175):
        ink.append(front_rect(cx - 0.0045, cx + 0.0045, 0.145, 0.192, OFF))
        y = -D / 2 - OFF
        ink.append([(cx - 0.015, y, 0.192), (cx + 0.015, y, 0.192), (cx, y, 0.217)])
    ink.append(front_rect(0.11, 0.195, 0.135, 0.14, OFF))
    pieces.append(flat_piece("Ink", ink, mats["ink"], middle))
    return pieces


def flap(name, hinge, inward, along, length, width, mats, tape):
    # A flap lying shut, its origin on its hinge: `inward` is the way it lies from its hinge, `along` the hinge's
    # way, `length` how far in it reaches and `width` how long its hinge is. Its outside faces up.
    bm = bmesh.new()
    inward, along = Vector(inward), Vector(along)
    corners = [along * (-width / 2), along * (width / 2), along * (width / 2) + inward * length,
               along * (-width / 2) + inward * length]
    top = Vector((0.0, 0.0, THICK))
    face = bm.faces.new([bm.verts.new(c + top) for c in corners])
    bm.normal_update()
    if face.normal.z < 0.0:
        face.normal_flip()
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    for m in (mats["outside"], mats["inside"], mats["edge"]):
        mesh.materials.append(m)
    ob = link(name, mesh, hinge)
    solidify(ob, THICK)
    if tape:
        # Its half of the cut tape, along its free edge.
        bm = bmesh.new()
        z = Vector((0.0, 0.0, THICK + OFF))
        c = [along * (-width / 2) + inward * length, along * (width / 2) + inward * length,
             along * (width / 2) + inward * (length - TAPE_W / 2), along * (-width / 2) + inward * (length - TAPE_W / 2)]
        face = bm.faces.new([bm.verts.new(p + z) for p in c])
        bm.normal_update()
        if face.normal.z < 0.0:
            face.normal_flip()
        tmesh = bpy.data.meshes.new(name + "_Tape")
        bm.to_mesh(tmesh)
        bm.free()
        tmesh.materials.append(mats["tape"])
        tob = link(name + "_Tape", tmesh, hinge)
        join(ob, [tob])
    return ob


def join(into, others):
    bpy.ops.object.select_all(action="DESELECT")
    for o in others:
        o.select_set(True)
    into.select_set(True)
    bpy.context.view_layer.objects.active = into
    bpy.ops.object.join()
    into.select_set(False)


def flat_shaded(ob):
    for p in ob.data.polygons:
        p.use_smooth = False


def build():
    bpy.ops.wm.read_homefile(use_empty=True)
    u = bpy.context.scene.unit_settings
    u.system, u.scale_length, u.length_unit = "METRIC", 1.0, "METERS"
    mats = {name: material(name) for name in COLORS}
    box = walls(mats)
    join(box, print_on_walls(mats))
    # The long flaps lie over the short ones when shut, one card higher.
    flaps = [
        flap("Flap_XN", (-(L / 2 - THICK / 2), 0.0, H), (1, 0, 0), (0, 1, 0), FLAP, D - 2 * THICK - 0.004, mats, False),
        flap("Flap_XP", (L / 2 - THICK / 2, 0.0, H), (-1, 0, 0), (0, 1, 0), FLAP, D - 2 * THICK - 0.004, mats, False),
        flap("Flap_YN", (0.0, -(D / 2 - THICK / 2), H + THICK), (0, 1, 0), (1, 0, 0), FLAP - THICK / 2 - SEAM,
             L - 2 * SEAM, mats, True),
        flap("Flap_YP", (0.0, D / 2 - THICK / 2, H + THICK), (0, -1, 0), (1, 0, 0), FLAP - THICK / 2 - SEAM,
             L - 2 * SEAM, mats, True),
    ]
    for ob in [box] + flaps:
        flat_shaded(ob)
    bpy.context.view_layer.update()
    for ob in [box] + flaps:
        ws = [ob.matrix_world @ v.co for v in ob.data.vertices]
        print(ob.name, "| at", tuple(round(c, 4) for c in ob.location), "| triangles",
              sum(len(p.vertices) - 2 for p in ob.data.polygons),
              "| X %.4f to %.4f | Y %.4f to %.4f | Z %.4f to %.4f" % (
                  min(p.x for p in ws), max(p.x for p in ws), min(p.y for p in ws), max(p.y for p in ws),
                  min(p.z for p in ws), max(p.z for p in ws)))


if __name__ == "__main__":
    assert bpy.context.scene.render.threads == 1 or os.environ.get("KEEPER_BOX_ANY_THREADS"), \
        "run Blender with -t 1, so the .glb comes out the same every time"
    build()
    os.makedirs(OUT, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=BLEND_OUT, compress=True)
    bpy.ops.export_scene.gltf(filepath=GLB_OUT, export_format="GLB", export_yup=True, use_selection=False,
                              export_apply=True, export_cameras=False, export_lights=False, export_materials="EXPORT",
                              export_animations=False, export_skins=False, export_morph=False)
    print("SAVED", BLEND_OUT, "| EXPORTED", GLB_OUT, os.path.getsize(GLB_OUT), "bytes")

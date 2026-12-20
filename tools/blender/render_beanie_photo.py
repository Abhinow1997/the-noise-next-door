"""The beanie photo: the raccoon in the camper's red beanie, snapped at night with a phone's flash.

STORYBOARD.md: "The beanie photo is the same picture everywhere it appears: the poster (panels 10 and 13) and the
camper's phone (14)." Level 2's posters show only this picture (scripts/town_fame.gd), one going up for every 3 photos
the town snaps of him (CHANGE-BRIEF.md, revised 19 Dec 2026: "what phase 3 of the city builds, its last piece, photos
and posters").

It opens assets/characters/raccoon_v2.blend (never saved), takes the beanie off the camper's rig
(assets/characters/chubby_boy.glb) and puts it on his head as the game wears it in Level 2 (scripts/worn_beanie.gd): its
place relative to his head bone, as Godot has it, measured there on 19 Dec 2026 (BEANIE_ON_HEAD, in Godot's skeleton
space, Y up), turned into Blender's (Z up). He stands in his `idle`, looking up at the camera; a phone's flash from the
camera; the night behind him. Rendered with Cycles to assets/textures/beanie_photo.png.

Run from the project folder:
  blender -b -t 1 --factory-startup --disable-autoexec assets/characters/raccoon_v2.blend \
      --python-exit-code 1 --python tools/blender/render_beanie_photo.py

Written by Claude Code on 19 Dec 2026.
"""

import math
import os

import bpy
from mathutils import Matrix, Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CAMPER = os.path.join(ROOT, "assets", "characters", "chubby_boy.glb")
OUT = os.environ.get("BEANIE_PHOTO_OUT", os.path.join(ROOT, "assets", "textures", "beanie_photo.png"))

## The worn beanie's mesh relative to his posed head bone, as Godot has it (Transform3D columns X, Y, Z, then origin),
## in its skeleton space: measured from the game in Level 2 on 19 Dec 2026 (head pose inverse times the drawn mesh's
## transform; scale 1).
BEANIE_ON_HEAD = (
    (-1.0, -0.0, 0.0),
    (0.0, -0.277225, -0.960805),
    (0.0, -0.960805, 0.277225),
    (0.000296, 0.619971, 1.40831),
)
## Blender (Z up) to glTF and Godot (Y up): (x, y, z) to (x, z, -y). The head bone's rest, in Godot's skeleton space, is
## this times its rest in Blender's armature space (checked on 19 Dec 2026), so its own axes are the same in both.
TO_GODOT = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1)))

SIZE = (480, 600)
POSE = ("idle", 1)
## The camera: where its lens is from his head bone, and the point it looks at, from his head bone (his face, under the
## beanie); its lens.
CAMERA_FROM = Vector((0.16, -1.12, 0.5))
LOOK_AT = Vector((0.0, -0.08, -0.02))
LENS = 40.0
NIGHT = (0.012, 0.016, 0.03)
FLASH = 42.0


def godot_rel() -> Matrix:
    x, y, z, o = BEANIE_ON_HEAD
    return Matrix((
        (x[0], y[0], z[0], o[0]),
        (x[1], y[1], z[1], o[1]),
        (x[2], y[2], z[2], o[2]),
        (0, 0, 0, 1),
    ))


def main() -> None:
    scene = bpy.context.scene
    rig = bpy.data.objects["RaccoonRig"]
    keep = {"RaccoonRig", "Raccoon"}
    for ob in list(scene.objects):
        if ob.name not in keep:
            ob.hide_render = True
            ob.hide_viewport = True

    # His pose.
    action, frame = POSE
    rig.animation_data_create()
    rig.animation_data.action = bpy.data.actions[action]
    if hasattr(rig.animation_data, "action_slot") and rig.animation_data.action_slot is None:
        slots = bpy.data.actions[action].slots
        if len(slots):
            rig.animation_data.action_slot = slots[0]
    scene.frame_set(frame)
    bpy.context.view_layer.update()

    # The beanie, off the camper's rig.
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=CAMPER)
    new = [ob for ob in bpy.data.objects if ob not in before]
    beanie = next(ob for ob in new if ob.type == "MESH" and "Beanie" in ob.name)
    for ob in new:
        if ob is not beanie:
            bpy.data.objects.remove(ob, do_unlink=True)
    for mod in list(beanie.modifiers):
        beanie.modifiers.remove(mod)
    beanie.vertex_groups.clear()
    beanie.parent = None
    head = rig.pose.bones["head"].matrix
    # Godot's bones keep Blender's bone axes (its head bone's global pose is TO_GODOT times Blender's), so the beanie's
    # place relative to the head bone carries over as it is; only the mesh's own points are turned to Godot's.
    beanie.matrix_world = rig.matrix_world @ head @ godot_rel() @ TO_GODOT
    beanie.hide_render = False

    # The night behind him, a patch of asphalt under him.
    world = bpy.data.worlds.new("PhotoNight")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (*NIGHT, 1.0)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 1.0
    scene.world = world
    bpy.ops.mesh.primitive_plane_add(size=6.0, location=(0, 0, 0))
    ground = bpy.context.active_object
    mat = bpy.data.materials.new("PhotoAsphalt")
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.05, 0.05, 0.055, 1)
    mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
    ground.data.materials.append(mat)
    bpy.ops.mesh.primitive_plane_add(size=6.0, location=(0, 2.2, 1.5), rotation=(math.radians(90), 0, 0))
    wall = bpy.context.active_object
    wmat = bpy.data.materials.new("PhotoFence")
    wmat.use_nodes = True
    wmat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.09, 0.07, 0.06, 1)
    wall.data.materials.append(wmat)

    # The camera, a phone held over him; its flash.
    cam_data = bpy.data.cameras.new("PhotoCam")
    cam_data.lens = LENS
    cam = bpy.data.objects.new("PhotoCam", cam_data)
    scene.collection.objects.link(cam)
    head_at = rig.matrix_world @ head.translation
    cam.location = head_at + CAMERA_FROM
    direction = head_at + LOOK_AT - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    flash_data = bpy.data.lights.new("PhotoFlash", "POINT")
    flash_data.energy = FLASH
    flash_data.shadow_soft_size = 0.02
    flash = bpy.data.objects.new("PhotoFlash", flash_data)
    flash.location = cam.location + Vector((0.04, 0.0, 0.03))
    scene.collection.objects.link(flash)

    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 64
    scene.cycles.seed = 7
    scene.cycles.use_denoising = True
    scene.render.resolution_x, scene.render.resolution_y = SIZE
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = False
    scene.view_settings.view_transform = "Standard"
    # No metadata in the file (its render time would change it every run).
    for name in dir(scene.render):
        if name.startswith("use_stamp"):
            setattr(scene.render, name, False)
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"
    scene.render.filepath = OUT
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    bpy.ops.render.render(write_still=True)
    print("beanie photo:", OUT, "head at", tuple(round(v, 3) for v in head_at),
          "beanie at", tuple(round(v, 3) for v in beanie.matrix_world.translation))


main()

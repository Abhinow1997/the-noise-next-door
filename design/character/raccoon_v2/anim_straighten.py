"""Builds only the one-shot action straighten in raccoon_v2.blend (20 Dec 2026, CHANGE-BRIEF.md's revision "the city's
finale", step 4, home at last), by running anim.py with ONLY = {"straighten"}. The head, mesh, rig, weights and the other
actions are left as they are, as anim_arrival.py leaves them for sniff and rub_paws.

Its report gives its frame range, that it isn't cyclic, that its first and last keys are his stance's (idle's first
frame), and how near his paws come to the beanie's brim (anim.py BRIM, carried by his head) as he tugs it.

Run from the repo root (add `-- --save` to write the result back into the .blend):

    blender -b assets/characters/raccoon_v2.blend --python design/character/raccoon_v2/anim_straighten.py -- --save

Then export: assets/characters/export_raccoon_v2.py.
"""
import os
import sys

import bpy
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
path = os.path.join(HERE, "anim.py")
ns = {"__name__": "__main__", "__file__": path, "ONLY": {"straighten"}}
if bpy.context.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")
exec(compile(open(path).read(), path, "exec"), ns)

idle = bpy.data.actions["idle"]
idle_first = {}
for fc in ns["action_fcurves"](idle):
    idle_first[(fc.data_path, fc.array_index)] = fc.evaluate(0)
act = bpy.data.actions["straighten"]
fcs = ns["action_fcurves"](act)
frames = sorted({round(k.co.x) for fc in fcs for k in fc.keyframe_points})
off = 0.0
for fc in fcs:
    want = idle_first.get((fc.data_path, fc.array_index))
    if want is None:
        continue
    off = max(off, abs(fc.keyframe_points[0].co.y - want), abs(fc.keyframe_points[-1].co.y - want))
print("straighten: frames %s-%s, cyclic %s, %d F-curves, %d keyed frames; first and last keys off his stance by at most "
      "%.6f" % (act.frame_start, act.frame_end, act.use_cyclic, len(fcs), len(frames), off))

# How near his paws (the tip of each hand bone, his pad) come to the brim as he tugs it.
rig = bpy.data.objects["RaccoonRig"]
rig.animation_data.action = act
scn = bpy.context.scene
a, b, n = ns["STR_TUGS"]
worst = 0.0
for f in range(int(act.frame_start), int(act.frame_end) + 1):
    u = f / 36.0
    if not (a <= u <= b):
        continue
    scn.frame_set(f)
    head = rig.pose.bones["head"].matrix @ rig.data.bones["head"].matrix_local.inverted()
    for side, sx in (("L", 1.0), ("R", -1.0)):
        brim = head @ Vector((sx * ns["BRIM"][0], ns["BRIM"][1], ns["BRIM"][2]))
        pad = rig.pose.bones["hand." + side].tail
        worst = max(worst, (pad - brim).length)
print("straighten: his paws' pads at most %.3f from the brim as he tugs" % worst)
rig.animation_data.action = None
print("  actions now:", sorted(a.name for a in bpy.data.actions))

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if "--save" in argv:
    bpy.ops.wm.save_mainfile()
    print("saved", bpy.data.filepath)

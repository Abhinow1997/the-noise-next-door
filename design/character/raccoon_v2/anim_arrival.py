"""Builds only the one-shot actions sniff and rub_paws in raccoon_v2.blend (17 Dec 2026, CHANGE-BRIEF.md's revision
"what phase 2 of the city builds, the arrival"), by running anim.py with ONLY = {"sniff", "rub_paws"}. The head, mesh,
rig, weights and the other fifteen actions are left as they are, as anim_roll.py leaves them for the roll.

Its report gives each one's frame range, that it isn't cyclic, and that its first and last keys are his stance's (idle's
first frame), so it blends in and out of it.

Run from the repo root (add `-- --save` to write the result back into the .blend):

    blender -b assets/characters/raccoon_v2.blend --python design/character/raccoon_v2/anim_arrival.py -- --save

Then export: assets/characters/export_raccoon_v2.py.
"""
import os
import sys

import bpy

HERE = os.path.dirname(os.path.abspath(__file__))
path = os.path.join(HERE, "anim.py")
ns = {"__name__": "__main__", "__file__": path, "ONLY": {"sniff", "rub_paws"}}
if bpy.context.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")
exec(compile(open(path).read(), path, "exec"), ns)

idle = bpy.data.actions["idle"]
idle_first = {}
for fc in ns["action_fcurves"](idle):
    idle_first[(fc.data_path, fc.array_index)] = fc.evaluate(0)
for name in ("sniff", "rub_paws"):
    act = bpy.data.actions[name]
    fcs = ns["action_fcurves"](act)
    frames = sorted({round(k.co.x) for fc in fcs for k in fc.keyframe_points})
    off = 0.0
    for fc in fcs:
        want = idle_first.get((fc.data_path, fc.array_index))
        if want is None:
            continue
        off = max(off, abs(fc.keyframe_points[0].co.y - want), abs(fc.keyframe_points[-1].co.y - want))
    print("%s: frames %s-%s, cyclic %s, %d F-curves, %d keyed frames; first and last keys off his stance by at most %.6f"
          % (name, act.frame_start, act.frame_end, act.use_cyclic, len(fcs), len(frames), off))
print("  actions now:", sorted(a.name for a in bpy.data.actions))

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if "--save" in argv:
    bpy.ops.wm.save_mainfile()
    print("saved", bpy.data.filepath)

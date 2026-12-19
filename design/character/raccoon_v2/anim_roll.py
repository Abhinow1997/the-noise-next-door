"""Builds only the looping action roll in raccoon_v2.blend (16 Dec 2026, CHANGE-BRIEF.md's revision "the roll gets a
ball of his own"), by running anim.py with ONLY = {"roll"}. The head, mesh, rig, weights and the other fourteen actions
are left as they are, as anim_jump.py leaves them for the jump.

Its report gives roll's frame range and whether every F-curve's first and last keys match (the seam), and the numbers
scripts/raccoon_model.gd takes from it, in the model's own units and the game's axes for him (x to his right, y up, z
behind him):
- ROLL_MIDDLE: the middle of the ball his body makes at u = 0, his tail left out;
- ROLL_REACH: as the game turns the posed ball head over heels about that middle (nose first), how far it reaches down
  below the middle at each frame of the turn, his tail in (the tail touches the ground too). The game rides the middle
  that high over his feet, so the ball rolls along the ground.

Run from the repo root (add `-- --save` to write the result back into the .blend):

    blender -b assets/characters/raccoon_v2.blend --python design/character/raccoon_v2/anim_roll.py -- --save

Then export: assets/characters/export_raccoon_v2.py.
"""
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
path = os.path.join(HERE, "anim.py")
ns = {"__name__": "__main__", "__file__": path, "ONLY": {"roll"}}
if bpy.context.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")
exec(compile(open(path).read(), path, "exec"), ns)

act = bpy.data.actions["roll"]
fcs = ns["action_fcurves"](act)
frames = sorted({round(k.co.x) for fc in fcs for k in fc.keyframe_points})
seam = [fc.data_path + "[%d]" % fc.array_index for fc in fcs
        if abs(fc.keyframe_points[0].co.y - fc.keyframe_points[-1].co.y) > 1e-5]
print("roll: frames %s-%s, cyclic %s, %d F-curves, %d keyed frames (%s-%s)" % (
    act.frame_start, act.frame_end, act.use_cyclic, len(fcs), len(frames), frames[0], frames[-1]))
print("  seam (first key != last key):", seam or "none")
print("  actions now:", sorted(a.name for a in bpy.data.actions))

# The ball's middle and its reach, off the deformed mesh.
rig = bpy.data.objects["RaccoonRig"]
mesh = bpy.data.objects["Raccoon"]
ad = rig.animation_data
was = ad.action
mutes = [t.mute for t in ad.nla_tracks]
for t in ad.nla_tracks:
    t.mute = True
ad.action = act
sc = bpy.context.scene
groups = {g.index: g.name for g in mesh.vertex_groups}


def posed(frame):
    """The deformed mesh's vertices at `frame`, and which of them are mostly his tail's."""
    sc.frame_set(frame)
    dg = bpy.context.evaluated_depsgraph_get()
    ev = mesh.evaluated_get(dg)
    me = ev.to_mesh()
    vs = [mesh.matrix_world @ v.co for v in me.vertices]
    tail = [sum(g.weight for g in v.groups if groups.get(g.group, "").startswith("tail")) >= 0.5 for v in me.vertices]
    ev.to_mesh_clear()
    return vs, tail


vs, tail = posed(0)
body = [v for v, t in zip(vs, tail) if not t]
lo = Vector([min(v[i] for v in body) for i in range(3)])
hi = Vector([max(v[i] for v in body) for i in range(3)])
mid = (lo + hi) / 2
reach = []
n = int(act.frame_end - act.frame_start)
for f in range(n):
    vs, _ = posed(f)
    turn = Matrix.Rotation(math.tau * f / n, 4, "X")    # nose first: the top going forward, -Y
    reach.append(max(-(turn @ (v - mid)).z for v in vs))
# Blender (x, y, z) is the glTF's (x, z, -y), which the game turns round to face -Z: (-x, z, y).
print("  ROLL_MIDDLE (Godot): Vector3(%.3f, %.3f, %.3f); the ball %.3f across, %.3f long, %.3f high (Blender x, y, z)"
      % (-mid.x, mid.z, mid.y, hi.x - lo.x, hi.y - lo.y, hi.z - lo.z))
print("  ROLL_REACH: [%s]" % ", ".join("%.3f" % r for r in reach))
print("  its reach: %.3f to %.3f, on average %.3f" % (min(reach), max(reach), sum(reach) / len(reach)))

ad.action = was
for t, m in zip(ad.nla_tracks, mutes):
    t.mute = m
sc.frame_set(0)

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if "--save" in argv:
    bpy.ops.wm.save_mainfile()
    print("saved", bpy.data.filepath)

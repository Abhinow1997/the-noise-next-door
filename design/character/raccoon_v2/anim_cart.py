"""Builds only the looping actions cart_push and ride in raccoon_v2.blend (20 Dec 2026, CHANGE-BRIEF.md's revision "what
the city builds, the car park's shopping cart", piece 2), by running anim.py with ONLY = {"cart_push", "ride"}. The head,
mesh, rig, weights and the other seventeen actions are left as they are, as anim_roll.py leaves them for the roll.

Its report gives each one's frame range, that it's cyclic, and whether every F-curve's first and last keys match (the
seam); then, posed on every frame, in the model's own units (his feet at z 0, his front toward -y):
- where his front paws' wrists are (the hand bones' heads), and how far they ever move from their place: on the cart's
  back wall (cart_push) or its front rim (ride), which scripts/shopping_cart.gd PUSH_AT and SEAT are fitted to;
- cart_push: the lowest any paw comes (never under the ground), and how fast a planted hind paw goes back (the gait's
  speed at 1x, which scripts/raccoon_model.gd GAITS takes);
- ride: his hind paws' highest (planted on the basket's floor), and his head's lowest and highest;
- each: his tail's tip, how far behind him and aside it goes, and how low and high (in the basket, riding: its back wall
  is 0.905 behind him and its sides 0.34 aside, in these units; off the ground, pushing).

Run from the repo root (add `-- --save` to write the result back into the .blend):

    blender -b assets/characters/raccoon_v2.blend --python design/character/raccoon_v2/anim_cart.py -- --save

Then export: assets/characters/export_raccoon_v2.py.
"""
import os
import sys

import bpy

HERE = os.path.dirname(os.path.abspath(__file__))
path = os.path.join(HERE, "anim.py")
ns = {"__name__": "__main__", "__file__": path, "ONLY": {"cart_push", "ride"}}
if bpy.context.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")
exec(compile(open(path).read(), path, "exec"), ns)

rig = bpy.data.objects["RaccoonRig"]
PB = rig.pose.bones
for name in ("cart_push", "ride"):
    act = bpy.data.actions[name]
    fcs = ns["action_fcurves"](act)
    seam = [fc.data_path + "[%d]" % fc.array_index for fc in fcs
            if abs(fc.keyframe_points[0].co.y - fc.keyframe_points[-1].co.y) > 1e-5]
    print("%s: frames %s-%s, cyclic %s, %d F-curves; seam (first key != last key): %s" % (
        name, act.frame_start, act.frame_end, act.use_cyclic, len(fcs), seam or "none"))
    rig.animation_data.action = act
    hands = {"hand.L": [], "hand.R": []}
    feet = {"foot.L": [], "foot.R": []}
    heads = []
    tips = []
    for f in range(int(act.frame_start), int(act.frame_end) + 1):
        bpy.context.scene.frame_set(f)
        bpy.context.view_layer.update()
        for b in hands:
            hands[b].append(PB[b].head.copy())
        for b in feet:
            feet[b].append(PB[b].head.copy())
        heads.append(PB["head"].head.copy())
        tips.append(PB["tail4"].tail.copy())
    for b, pts in hands.items():
        mid = sum(pts, pts[0] * 0) / len(pts)
        drift = max((p - mid).length for p in pts)
        print("  %s wrist at (%.3f, %.3f, %.3f), moving at most %.4f from there" % (b, mid.x, mid.y, mid.z, drift))
    print("  tail's tip: furthest behind him y %.3f, furthest aside |x| %.3f, lowest z %.3f, highest %.3f" % (
        max(t.y for t in tips), max(abs(t.x) for t in tips), min(t.z for t in tips), max(t.z for t in tips)))
    low = min(min(p.z for p in pts) for pts in feet.values())
    low = min(low, min(min(p.z for p in pts) for pts in hands.values()))
    print("  lowest paw wrist z %.4f" % low)
    if name == "cart_push":
        # How fast a planted hind paw goes back: between frames where it's on the ground (its wrist at its lowest).
        frames = len(feet["foot.L"])
        speeds = []
        for i in range(frames - 1):
            a, b = feet["foot.L"][i], feet["foot.L"][i + 1]
            if a.z < low + 0.002 and b.z < low + 0.002:
                speeds.append((b.y - a.y) * 24.0)
        if speeds:
            print("  planted hind paw going back at %.3f to %.3f model units a second (1x)" % (min(speeds), max(speeds)))
    else:
        top = max(max(p.z for p in pts) for pts in feet.values())
        print("  hind paws' wrists highest z %.4f; head lowest z %.3f, highest %.3f" % (
            top, min(h.z for h in heads), max(h.z for h in heads)))
rig.animation_data.action = None
print("  actions now:", sorted(a.name for a in bpy.data.actions))

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if "--save" in argv:
    bpy.ops.wm.save_mainfile()
    print("saved", bpy.data.filepath)

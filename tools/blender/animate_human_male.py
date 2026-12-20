# The town's men's clips, on the male human's rig as build_human_male.py stands him (the camper's stance as his rest
# pose, centred on his feet). Made on 19 Dec 2026 at the author's word, "Build human_male's clips", for Level 2's
# decision 4 (the officer and lot 1's owner on human_male.glb). The officer's first: what the town's people play
# (town_person.gd) and his own.
#
# Claude Code wrote this; nothing here is motion capture or the download's own animation. It works as
# animate_human_camper.py does, and borrows its solver (its Body, its gait and its key poses, run from that file): the
# legs are solved to feet it places, so planted feet don't slide; the arms are posed by angle in the walk and run, and
# solved to points everywhere else; key poses are eased through with a monotone cubic. Every clip is keyed on every
# frame at 24 fps, in place, facing -Y (+Z in Godot); the game moves him.
#   guard       96 frames, looping: on watch, his torch held out ahead of him in his right hand, his catch-pole in his
#               left, breathing, his weight shifting, glancing about
#   walk        28 frames, looping: the camper's stroll (1.11 m/s at 1x), his fists closed on what he holds, his left
#               carrying the catch-pole steady at his side
#   run         16 frames, looping: the camper's run (3.60 m/s at 1x), the same
#   look_about  72 frames, looping: from his guard, he turns his shoulders and his head one way and the other, the
#               torch going with them
#   shoo        27 frames: the catch-pole's lunge, his left hand thrust out and down ahead of him, then back to his guard
#   bend        36 frames: he stoops and picks a thing up off the ground ahead of him in his right hand (in it by
#               frame 13, 0.55 s: town_person.gd's TAKE_GRIP), straightens up with it at his chest
#   pick_up     36 frames (added 19 Dec 2026): as bend, but down in a squat, his right hand right down on the ground
#               (PICK_GROUND) at PICK_GRIP_FRAME, 14 (0.583 s: lot 1's owner's pick_grip, till he was taken out on 20 Dec 2026); bend stoops with its hand
#               0.3 m off the ground, and stays for the owner's cords
#
# Run by build_human_male.py, which ends with it (the build gives the whole .blend and .glb).

import bpy, math, os
from mathutils import Matrix, Quaternion, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
CAMPER = os.path.join(HERE, "animate_human_camper.py")
H = {"__name__": "animate_human_camper_lib", "__file__": CAMPER}
exec(compile(open(CAMPER, encoding="utf-8").read(), CAMPER, "exec"), H)
Body, Keys, keyed_pose, cycle_pose = H["Body"], H["Keys"], H["keyed_pose"], H["cycle_pose"]
REST, WALK, RUN, EXPORT = H["REST"], H["WALK"], H["RUN"], H["EXPORT"]
X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))

FPS = 24
# His left palm at rest (the middle of his hand), measured on his body in his standing rest pose; the right's mirrors
# it. His soles: his body's vertices under SOLE_LOW.
PALM = Vector((0.259, 0.020, 0.784))
SOLE_LOW = 0.012

# --- His guard: the torch out ahead in his right fist, the catch-pole in his left -----------------------------------
# A hand's place (animate_human_camper.py's REST): (bone, rest point, (finger way, palm way)), carried by that bone.
TORCH = ("chest", Vector((-0.140, -0.300, 1.110)), (Vector((0.08, -0.95, -0.30)), Vector((1.0, 0.0, 0.0))))
POLE = ("chest", Vector((0.235, -0.080, 0.880)), (Vector((-0.30, -0.95, -0.10)), Vector((-1.0, 0.0, 0.1))))
GUARD = dict(REST, r_ik=1.0, r_pole_w=0.25, r_at=TORCH, r_curl=62.0, l_ik=1.0, l_pole_w=0.15, l_at=POLE, l_curl=70.0,
             head_p=6.0, tum_p=1.0)

def guard_keys():
    return Keys(GUARD, [
        (0, {}),
        (24, dict(pel=Vector((0.006, 0.0, -0.004)), hips_r=-1.0, tum_r=0.8, tum_p=1.8, head_y=-6.0, head_p=7.0)),
        (48, dict(pel=Vector((0.012, 0.0, 0.0)), hips_r=-1.8, tum_r=1.2, tum_p=1.0, head_y=4.0, head_p=5.0)),
        (72, dict(pel=Vector((0.005, 0.0, -0.004)), hips_r=-0.8, tum_r=0.6, tum_p=1.8, head_y=9.0, head_p=7.0)),
        (96, dict(GUARD)),
    ])

def look_keys():
    side = lambda s: dict(tum_y=s * 22.0, chest_p=1.0, head_y=s * 52.0, head_p=4.0, hips_y=s * 6.0,
                          pel=Vector((-s * 0.008, 0.0, 0.0)))
    return Keys(GUARD, [
        (0, {}),
        (8, dict(head_p=5.0)),
        (22, side(-1.0)),
        (30, dict(head_y=-58.0)),
        (40, dict(tum_y=0.0, head_y=0.0, hips_y=0.0, pel=Vector())),
        (54, side(1.0)),
        (62, dict(head_y=58.0)),
        (72, dict(GUARD)),
    ])

# --- The lunge: his left hand thrust out and down ahead of him, the pole's loop at the raccoon ------------------
# (the pole runs up through his left fist, along its thumb's side: with his fingers down and a little back, it points
# out ahead of him and down)
THRUST = ("world", Vector((0.100, -0.500, 0.820)), (Vector((0.0, 0.45, -0.89)), Vector((-1.0, 0.0, 0.0))))
WIND = ("chest", Vector((0.250, 0.020, 0.960)), (Vector((-0.20, -0.90, -0.10)), Vector((-1.0, 0.0, 0.1))))
TORCH_BACK = ("chest", Vector((-0.190, -0.120, 1.100)), (Vector((0.10, -0.70, -0.70)), Vector((1.0, 0.0, 0.0))))

def shoo_keys():
    return Keys(GUARD, [
        (0, {}),
        (6, dict(pel=Vector((0.0, 0.035, -0.02)), tum_p=-5.0, hips_p=-2.0, l_at=WIND, head_p=12.0, knee_out=4.0)),
        (11, dict(pel=Vector((0.02, -0.10, -0.11)), hips_p=12.0, tum_p=22.0, tum_y=-12.0, hips_y=-6.0, chest_p=4.0,
                  head_p=22.0, l_at=THRUST, l_pole_w=0.05, l_pro=20.0, r_at=TORCH_BACK, knee_out=8.0)),
        (15, dict(pel=Vector((0.02, -0.11, -0.12)), tum_p=24.0, head_p=24.0)),
        (21, dict(pel=Vector((0.01, -0.03, -0.04)), hips_p=4.0, tum_p=8.0, tum_y=-4.0, hips_y=-2.0, chest_p=1.0,
                  head_p=10.0, l_at=POLE, l_pole_w=0.15, l_pro=0.0, r_at=TORCH, knee_out=2.0)),
        (27, dict(GUARD)),
    ])

# --- The bend: a thing picked up off the ground ahead of him in his right hand ----------------------------------
GROUND = ("world", Vector((-0.110, -0.420, 0.220)), (Vector((0.05, -0.35, -0.94)), Vector((0.95, 0.1, -0.1))))
LIFT = ("world", Vector((-0.120, -0.380, 0.320)), (Vector((0.05, -0.45, -0.89)), Vector((0.95, 0.1, -0.1))))
HOLD = ("chest", Vector((-0.080, -0.240, 1.150)), (Vector((0.70, -0.40, 0.55)), Vector((0.30, 0.20, 1.0))))
LEFT_KNEE = ("thigh_l", Vector((0.110, -0.060, 0.640)), (Vector((-0.25, -0.75, -0.60)), Vector((0, 0.3, -1))))

# --- pick_up: a thing picked up off the ground, down in a squat (19 Dec 2026) ---------------------------------------
# CHANGE-BRIEF.md, "the town's people pick up what he drops"; the author: "the animation to featch it back from the
# ground is werid and not working correctly". The town's people pick up what he drops in this: his right hand right
# down on it at PICK_GRIP_FRAME, where the game stands him so that PICK_GROUND is where it lies.
PICK_FRAMES = 36
PICK_GRIP_FRAME = 14
PICK_GROUND = ("world", Vector((-0.110, -0.420, 0.070)), GROUND[2])
PICK_LIFT = ("world", Vector((-0.120, -0.330, 0.340)), LIFT[2])
PICK_SQUAT = dict(pel=Vector((-0.03, 0.14, -0.55)), hips_p=34.0, hips_y=-5.0, tum_p=74.0, tum_y=-8.0, tum_r=-5.0,
                  chest_p=12.0, neck_p=-20.0, head_p=42.0, knee_out=36.0)


def pick_keys():
    squat = dict(PICK_SQUAT, r_at=PICK_GROUND, r_pole_w=0.8, r_pro=26.0, r_curl=-5.0, l_at=LEFT_KNEE, l_pole_w=1.0,
                 l_curl=15.0)
    return Keys(GUARD, [
        (0, {}),
        (3, dict(head_p=16.0, pel=Vector((0.0, 0.0, -0.01)))),
        (PICK_GRIP_FRAME, squat),                                                       # down, his hand on it
        (16, dict(r_curl=64.0)),                                                        # closes on it
        (22, dict(pel=PICK_SQUAT["pel"] * 0.75, hips_p=26.0, tum_p=58.0, knee_out=24.0, r_at=PICK_LIFT,
                  r_pro=20.0)),                                                         # lifts it
        (30, dict(pel=Vector((0.0, 0.01, -0.02)), hips_p=2.0, hips_y=0.0, tum_p=3.0, tum_y=0.0, tum_r=0.0, chest_p=0.0,
                  neck_p=2.0, head_p=18.0, knee_out=2.0, r_at=HOLD, r_pole_w=0.3, r_pro=0.0, l_at=POLE,
                  l_pole_w=0.15, l_curl=70.0)),                                         # up, it at his chest
        (36, dict(pel=Vector(), hips_p=0.0, neck_p=0.0, head_p=14.0, knee_out=0.0)),
    ])

def bend_keys():
    stoop = dict(pel=Vector((-0.03, 0.15, -0.36)), hips_p=34.0, hips_y=-5.0, tum_p=76.0, tum_y=-8.0, tum_r=-5.0,
                 chest_p=12.0, neck_p=-22.0, head_p=40.0, knee_out=12.0, r_at=GROUND, r_pole_w=0.8, r_pro=26.0,
                 r_curl=-5.0, l_at=LEFT_KNEE, l_pole_w=1.0, l_curl=15.0)
    return Keys(GUARD, [
        (0, {}),
        (3, dict(head_p=16.0, pel=Vector((0.0, 0.0, -0.01)))),
        (12, stoop),
        (14, dict(r_curl=64.0)),
        (18, dict(pel=Vector((-0.03, 0.13, -0.32)), tum_p=66.0, r_at=LIFT, r_pro=20.0)),
        (27, dict(pel=Vector((0.0, 0.01, -0.02)), hips_p=2.0, hips_y=0.0, tum_p=3.0, tum_y=0.0, tum_r=0.0, chest_p=0.0,
                  neck_p=2.0, head_p=18.0, knee_out=2.0, r_at=HOLD, r_pole_w=0.3, r_pro=0.0, l_at=POLE,
                  l_pole_w=0.15, l_curl=70.0)),
        (36, dict(pel=Vector(), hips_p=0.0, neck_p=0.0, head_p=14.0, knee_out=0.0)),
    ])

GAIT_WALK = dict(WALK, curl=55.0)
GAIT_RUN = dict(RUN)
# Walking and running, his left hand carries the catch-pole steady at his side, as in his guard; his right swings.
CARRY_WALK = ("chest", Vector((0.235, -0.070, 0.890)), (Vector((-0.30, -0.95, -0.10)), Vector((-1.0, 0.0, 0.1))))
CARRY_RUN = ("chest", Vector((0.225, -0.120, 0.960)), (Vector((-0.30, -0.95, 0.05)), Vector((-1.0, 0.0, 0.1))))


def carried(body, pose, at):
    """pose's left arm solved to hold `at` (a hand's place, carried by its bone), its fist closed."""
    sd = body.side["l"]
    pose["arms"]["l"] = dict(target=lambda P: H["resolve"](body, P, "l", at),
                             pole=(sd["arm_q"] * 0.85 + Vector((0.75, 0.55, 0.25)) * 0.15).normalized())
    pose["curl"]["l"] = 70.0; pose["thumb"]["l"] = 49.0
    return pose
CLIPS = [("guard", 96, True), ("walk", GAIT_WALK["frames"], True), ("run", GAIT_RUN["frames"], True),
         ("look_about", 72, True), ("shoo", 27, False), ("bend", 36, False), ("pick_up", PICK_FRAMES, False)]
KEYS = {}


def pose_at(body, name, f):
    if name == "walk":
        return carried(body, cycle_pose(body, f / GAIT_WALK["frames"], GAIT_WALK), CARRY_WALK)
    if name == "run":
        return carried(body, cycle_pose(body, f / GAIT_RUN["frames"], GAIT_RUN), CARRY_RUN)
    if name not in KEYS:
        KEYS[name] = {"guard": guard_keys, "look_about": look_keys, "shoo": shoo_keys, "bend": bend_keys,
                      "pick_up": pick_keys}[name]()
    return keyed_pose(body, KEYS[name], f)


def animate(rig, body_ob, log=print):
    """Key the clips on rig, each parked in a muted NLA track so the glTF exporter finds them all (as
    animate_human_camper.py's animate); the rig is left at rest with no action."""
    body = Body(rig, soles=body_ob.name, low=SOLE_LOW, palm=PALM)
    ad = rig.animation_data or rig.animation_data_create()
    ad.action = None
    for t in list(ad.nla_tracks):
        ad.nla_tracks.remove(t)
    PB = rig.pose.bones
    for name, frames, loop in CLIPS:
        old = bpy.data.actions.get(name)
        if old:
            bpy.data.actions.remove(old)
        act = bpy.data.actions.new(name)
        act.use_fake_user = True
        ad.action = act
        prev, worst = {}, 0.0
        for f in range(frames + 1):
            P, short = body.solve(pose_at(body, name, f % frames if loop else f))
            worst = max(worst, short)
            for n, (loc, q) in body.channels(P).items():
                if n in prev and q.dot(prev[n]) < 0:
                    q.negate()
                prev[n] = q
                pb = PB[n]
                pb.rotation_mode = "QUATERNION"
                pb.rotation_quaternion = q
                pb.keyframe_insert("rotation_quaternion", frame=f, group=n)
                if not body.B[n].use_connect:
                    pb.location = loc
                    pb.keyframe_insert("location", frame=f, group=n)
        act.use_frame_range = True
        act.frame_start, act.frame_end = 0, frames
        act.use_cyclic = loop
        log("action %-10s %3d frames%s, limbs short of their targets by at most %.1f mm" % (
            name, frames, " (loops)" if loop else "", worst * 1000))
    ad.action = None
    for name, frames, loop in CLIPS:
        tr = ad.nla_tracks.new(); tr.name = name
        tr.strips.new(name, 0, bpy.data.actions[name]); tr.mute = True
    for pb in PB:
        pb.location = (0, 0, 0); pb.rotation_quaternion = (1, 0, 0, 0); pb.scale = (1, 1, 1)
    bpy.context.scene.render.fps = FPS
    bpy.context.scene.frame_set(0)
    return body


def export_glb(rig, path):
    """As animate_human_camper.py's: +Y up, his deforming bones, skinned, every clip sampled on every frame."""
    parts = [o for o in rig.users_collection[0].objects if o.type == "MESH"]
    for o in bpy.context.view_layer.objects:
        o.select_set(o is rig or o in parts)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.gltf(filepath=path, **EXPORT)

# Keyframes the raccoon's looping actions on RaccoonRig: idle, walk, run, sneak, bored,
# sleep, climb, and (since 23 Nov 2026) drag, (since 24 Nov 2026) push, (since 27 Nov 2026)
# rummage and drag_walk, (since 7 Dec 2026) tie, and (since 16 Dec 2026) roll. Each is a function of the loop phase u in
# [0, 1), sampled every frame, so
# the last frame matches the first. Also two one-shots, jump and jump_land (make_oneshot):
# key poses on the phase table's frames (CHANGE-BRIEF.md), eased between, not cyclic; and since 17 Dec 2026 two more,
# sniff and rub_paws (make_once): sampled as the loops are, from his stance back to it, not cyclic.
# Run inside Blender: exec(open(path).read()).
# World axes: +X his left, -Y forward (he faces -Y), +Z up. In place: the game moves him.
import bpy, math
from mathutils import Matrix, Quaternion, Vector

rig = bpy.data.objects["RaccoonRig"]
PB = rig.pose.bones
TAU = math.tau
ONLY = globals().get("ONLY")          # optional set of action names to (re)build

# Paw rest points (the IK targets' heads).
PAW = {
    "hand_ik.L": Vector((0.15, -0.205, 0.05)), "hand_ik.R": Vector((-0.15, -0.205, 0.05)),
    "foot_ik.L": Vector((0.19, 0.33, 0.055)), "foot_ik.R": Vector((-0.19, 0.33, 0.055)),
}
FK = ["pelvis", "spine", "chest", "neck", "head", "tail1", "tail2", "tail3", "tail4",
      "ear.L", "ear.R", "eye.L", "eye.R"]


def wrot(bone, *turns):
    """Rotation of `bone` as a sequence of (world axis, angle) turns, in its local frame."""
    M = PB[bone].bone.matrix_local.to_3x3()
    R = Matrix.Identity(3)
    for axis, ang in turns:
        R = Matrix.Rotation(ang, 3, axis) @ R
    return (M.inverted() @ R @ M).to_quaternion()


def wloc(bone, offset):
    """A world-space offset as the bone's local location."""
    M = PB[bone].bone.matrix_local.to_3x3()
    return M.inverted() @ Vector(offset)


X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))


def ease(t):
    t = min(max(t, 0.0), 1.0)
    return t * t * (3 - 2 * t)


def gait(p, stride, lift, duty):
    """Paw offset (dy, dz) for leg phase p: on the ground for `duty` of the cycle moving
    back, then a lifted swing forward."""
    p %= 1.0
    if p < duty:
        return -stride / 2 + stride * p / duty, 0.0
    s = (p - duty) / (1 - duty)
    return stride / 2 - stride * ease(s), lift * math.sin(math.pi * s)


def mirror_side(name):
    return name.replace(".L", ".R") if name.endswith(".L") else name.replace(".R", ".L")


class Pose:
    """One frame's pose: rotations (world turns) for FK bones, offsets for paws/pelvis."""

    def __init__(self):
        self.rot = {}
        self.paw = {k: Vector() for k in PAW}
        self.pelvis = Vector()
        self.scale = {}
        # Paws placed relative to a bone after the body has moved: {ik: (bone, offset)}.
        self.rel = {}
        # Since 20 Dec 2026 (straighten): paws carried to a rest-pose point carried by a bone, after the body has moved,
        # blended in by a weight: {ik: (bone, rest point, weight)}. Only clips that set it have it.
        self.carry = {}
        # Paw pitch (radians, positive = toes down), carried to the paws by their controls.
        self.paw_pitch = {k: 0.0 for k in PAW}

    def turn(self, bone, axis, ang):
        self.rot.setdefault(bone, []).append((axis, ang))


def apply(pose, frame):
    for b in FK:
        pb = PB[b]
        pb.rotation_quaternion = wrot(b, *pose.rot.get(b, []))
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        if b.startswith("eye"):
            pb.scale = pose.scale.get(b, (1, 1, 1))
            pb.keyframe_insert("scale", frame=frame)
    PB["pelvis"].location = wloc("pelvis", pose.pelvis)
    PB["pelvis"].keyframe_insert("location", frame=frame)
    if pose.rel:
        for k in PAW:
            PB[k].location = (0, 0, 0)
        bpy.context.view_layer.update()
        for k, (bone, off) in pose.rel.items():
            pose.paw[k] = PB[bone].matrix.translation + Vector(off) - PAW[k]
    if pose.carry:
        for k in PAW:
            PB[k].location = (0, 0, 0)
        bpy.context.view_layer.update()
        for k, (bone, point, w) in pose.carry.items():
            at = PB[bone].matrix @ (rig.data.bones[bone].matrix_local.inverted() @ Vector(point))
            pose.paw[k] = pose.paw[k].lerp(at - PAW[k], w)
    for k, rest in PAW.items():
        PB[k].location = wloc(k, pose.paw[k])
        PB[k].keyframe_insert("location", frame=frame)
        PB[k].rotation_quaternion = wrot(k, (X, pose.paw_pitch[k]))
        PB[k].keyframe_insert("rotation_quaternion", frame=frame)


# How far steady_head may lift the body above where the gait put it, in metres.
RISE_MAX = 0.02


def steady_head(frames, fn, keep):
    """Re-keys the body's place so the head rides steadily while the legs take the
    bounce, as running animals hold theirs: on each frame the pelvis, and everything on
    it, shifts by just enough to take out all but `keep` of the head's rise and fall and
    of its surge back and forth. (The neck is too short to do it alone.) The planted paws
    stay put, so the legs bend and straighten to suit. The whole run sinks by as much as
    it takes for the body never to rise more than RISE_MAX above where it was, so the
    hind legs, at full stretch as they push off, still reach the ground. Returns the
    largest shift, in metres."""
    def posed(f, shift):
        pose = Pose()
        fn(f / frames, pose)
        pose.pelvis = pose.pelvis + shift
        apply(pose, f)

    heads = []
    for f in range(frames):
        posed(f, Vector())
        bpy.context.view_layer.update()
        heads.append(PB["head"].head.copy())
    mean = sum(heads, Vector()) / frames
    shifts = [(keep - 1.0) * Vector((0, h.y - mean.y, h.z - mean.z)) for h in heads]
    sink = Vector((0, 0, max(0.0, max(s.z for s in shifts) - RISE_MAX)))
    for f in range(frames + 1):
        posed(f, shifts[f % frames] - sink)
    return max((s - sink).length for s in shifts)


def make(name, frames, fn, steady=None):
    """Keys action `name`, `frames` long, from fn(u, pose). With `steady`, the head is
    steadied afterwards (see steady_head), keeping that share of its bob."""
    if ONLY and name not in ONLY:
        return
    act = bpy.data.actions.get(name)
    if act:
        bpy.data.actions.remove(act)
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data_create()
    rig.animation_data.action = act
    for b in PB:
        b.location = (0, 0, 0)
        b.rotation_quaternion = Quaternion()
        b.scale = (1, 1, 1)
    for f in range(frames + 1):
        pose = Pose()
        fn(f / frames, pose)
        apply(pose, f)
    if steady is not None:
        print("  head steadied, the body shifting up to %.1f cm" % (100 * steady_head(frames, fn, steady)))
    act.use_frame_range = True
    act.frame_start, act.frame_end = 0, frames
    act.use_cyclic = True
    print("action", name, frames, "frames")


def make_once(name, frames, fn):
    """Keys one-shot action `name` as make() keys a loop, sampled every frame from fn(u, pose) for u 0 to 1, but not
    cyclic: it starts and ends on his stance, and plays once. Since 17 Dec 2026 (sniff, rub_paws)."""
    if ONLY and name not in ONLY:
        return
    make(name, frames, fn)
    bpy.data.actions[name].use_cyclic = False
    print("  (one-shot)")


def action_fcurves(act):
    """Every F-curve of `act`: through its layers' channelbags (Blender 4.4+ slotted
    actions), or the legacy act.fcurves on older Blenders."""
    if hasattr(act, "layers"):
        out = []
        for layer in act.layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    out.extend(bag.fcurves)
        if out:
            return out
    return list(getattr(act, "fcurves", []))


def make_oneshot(name, keys, eases):
    """Keys one-shot action `name` from `keys`, [(frame, fn(pose)), ...]: a pose on each key
    frame only, and the last frame its own pose (not a copy of the first). Between key
    frames Blender interpolates; `eases` maps a key frame to the (interpolation, easing) of
    the segment that starts on it, e.g. {0: ("QUAD", "EASE_IN")}. Not cyclic. The exporter
    samples every frame, so the easing is baked into the .glb."""
    if ONLY and name not in ONLY:
        return
    act = bpy.data.actions.get(name)
    if act:
        bpy.data.actions.remove(act)
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data_create()
    rig.animation_data.action = act
    for b in PB:
        b.location = (0, 0, 0)
        b.rotation_quaternion = Quaternion()
        b.scale = (1, 1, 1)
    for f, fn in keys:
        pose = Pose()
        fn(pose)
        apply(pose, f)
    for fc in action_fcurves(act):
        for kp in fc.keyframe_points:
            interp, easing = eases.get(round(kp.co.x), ("BEZIER", "AUTO"))
            kp.interpolation = interp
            kp.easing = easing
        fc.update()
    frames = keys[-1][0]
    act.use_frame_range = True
    act.frame_start, act.frame_end = 0, frames
    act.use_cyclic = False
    print("action", name, frames, "frames, one-shot, keys at", [f for f, _ in keys])


# --- Shared bits ----------------------------------------------------------------------

def tail_curve(pose, lift, side, curl=0.0, wave=0.0, u=0.0, speed=1.0):
    """Tail: `lift` raises it (radians at the root, spread down the chain), `side` swings
    it (positive to his left), `curl` bends the end segments further, `wave` ripples."""
    for i, b in enumerate(["tail1", "tail2", "tail3", "tail4"]):
        k = [0.45, 0.25, 0.18, 0.12][i]
        ripple = wave * math.sin(TAU * speed * u - i * 0.9)
        pose.turn(b, X, lift * k + curl * i / 3)
        pose.turn(b, Z, -(side * k + ripple * 0.35))


def eyes(pose, open_amount):
    for e in ("eye.L", "eye.R"):
        pose.scale[e] = (1, max(open_amount, 0.08), 1)


# --- Idle: standing, glancing about, tail curled up behind --------------------------------
# No breathing in any action: scaling the chest made him swell and shrink, and the head
# with it, which at the gaits' playback speeds read as the head shaking.

def idle(u, pose):
    look = math.sin(TAU * u) * 0.32 + math.sin(TAU * 2 * u + 1.0) * 0.08
    pose.turn("neck", Z, look * 0.4)
    pose.turn("head", Z, look * 0.6)
    pose.turn("head", Y, math.sin(TAU * u + 0.5) * 0.08)       # a curious head tilt
    pose.turn("head", X, -0.05 + 0.04 * math.sin(TAU * 2 * u))
    pose.pelvis = Vector((0, 0, 0.004 * math.sin(TAU * 2 * u)))
    tail_curve(pose, 1.25, 0.15 * math.sin(TAU * u), curl=0.35, wave=0.25, u=u, speed=2)
    # An ear flick partway through.
    f = max(0.0, 1 - abs(u - 0.62) / 0.03)
    pose.turn("ear.L", X, 0.5 * f)
    blink = max(0.0, 1 - abs(u - 0.3) / 0.02)
    eyes(pose, 1 - blink)


# --- Walk: a trot ------------------------------------------------------------------------
# Diagonal pairs: front-left + hind-right down for u in [0, 0.6), front-right + hind-left
# down for u in [0.5, 1.1); all four feet are down briefly at the handovers (u ~ 0.05 and
# ~ 0.55). The body is highest at the handovers and lowest mid-support (u ~ 0.3, ~ 0.8);
# the hip drops on the side whose hind leg is swinging and the shoulders tip the other
# way; the head stays level; the tail sways with the hips, a beat behind.
WALK = dict(stride=0.26, duty=0.60, lift_h=0.05, lift_f=0.065,
            phase={"hand_ik.L": 0.0, "foot_ik.R": 0.0, "hand_ik.R": 0.5, "foot_ik.L": 0.5})


def walk_leg(p, front):
    """(dy, dz, pitch) for one leg at leg phase p: planted and moving back, rolling onto
    the toes to push off; then a swing that lifts and tucks the paw and reaches forward
    to land flat."""
    st, duty = WALK["stride"], WALK["duty"]
    p %= 1.0
    if p < duty:
        t = p / duty
        roll = max(0.0, (t - 0.75) / 0.25)
        return -st / 2 + st * t, 0.008 * roll, 0.35 * roll
    s = (p - duty) / (1 - duty)
    reach = ease(min(s * 1.1, 1.0)) if front else ease(s)
    lift = (WALK["lift_f"] if front else WALK["lift_h"]) * math.sin(math.pi * s)
    tuck = (0.7 if front else 0.4) * math.sin(math.pi * min(s * 1.4, 1.0))
    settle = 1 if s < 0.75 else (1 - s) / 0.25        # flat again by touchdown
    return st / 2 - st * reach, lift, 0.35 * (1 - s) * (s < 0.3) + tuck * settle


def walk(u, pose):
    for k, p in WALK["phase"].items():
        dy, dz, pitch = walk_leg(u + p, k.startswith("hand"))
        pose.paw[k] = Vector((0, dy, dz))
        pose.paw_pitch[k] = pitch
    rise = math.cos(2 * TAU * (u - 0.05))             # highs at the handovers
    hip = math.cos(TAU * (u - 0.30))                  # +1 left hip down (hind-left swinging)
    pose.pelvis = Vector((-0.006 * hip, 0, -0.008 + 0.012 * rise))   # weight onto the planted hind leg
    pose.turn("pelvis", Y, 0.05 * hip)                # hip drop
    pose.turn("pelvis", Z, 0.025 * hip)               # hips swing a little with the stride
    pose.turn("spine", Y, -0.045 * hip)               # shoulders tip the other way
    pose.turn("chest", Y, -0.045 * hip)
    pose.turn("chest", Z, -0.035 * hip)               # shoulders swing against the hips
    pose.turn("neck", Y, 0.04 * hip)                  # head stays level ...
    pose.turn("neck", Z, 0.02 * hip)
    pose.turn("neck", X, -0.025 * rise)               # ... and steady against the bounce
    pose.turn("head", X, 0.02 * math.cos(2 * TAU * (u - 0.15)))   # a small nod, just behind
    sway = math.cos(TAU * (u - 0.40))                 # tail follows the hips a beat late
    tail_curve(pose, 0.38 + 0.05 * rise, 0.16 * sway, wave=0.10, u=u)


# --- Run: a lope ------------------------------------------------------------------------
# Hind feet land together at u = 0 (body bunched, back arched, paws close under him),
# push off by u ~ 0.45; the front feet reach out and land at u ~ 0.5 (body stretched
# flat), push off by u ~ 0.95. The body rises in the two moments with no foot down
# (u ~ 0.47 and ~ 0.97) and dips while a pair is planted; it rocks nose-up as the front
# feet push off and nose-down as they land. Head and tail counter the rocking.
# The game plays the run at nearly 3x, so the rock and the bounce put the head through
# 14 cm about 4 times a second, which reads as shaking. So make() steadies the head
# afterwards, keeping a quarter of its bob: the hips bound under a head that glides.
RUN = dict(stride=0.46, duty=0.40, lift_h=0.09, lift_f=0.13,
           phase={"foot_ik.L": 0.0, "foot_ik.R": 0.06, "hand_ik.L": 0.50, "hand_ik.R": 0.56})


def run_leg(p, front):
    """(dy, dz, pitch) for one leg at leg phase p: planted and moving back, rolling onto
    the toes as it pushes off; then a swing that tucks the paw and (front legs) reaches
    out early."""
    st, duty = RUN["stride"], RUN["duty"]
    p %= 1.0
    if p < duty:
        t = p / duty
        roll = max(0.0, (t - 0.7) / 0.3)                 # heel lifts at the end of the push
        return -st / 2 + st * t, 0.012 * roll, 0.5 * roll
    s = (p - duty) / (1 - duty)
    reach = 1 - (1 - s) ** 2.2 if front else ease(s)  # front paws shoot forward early
    lift = (RUN["lift_f"] if front else RUN["lift_h"]) * math.sin(math.pi * min(s * 1.15, 1.0))
    tuck = (1.2 if front else 0.7) * math.sin(math.pi * min(s * 1.3, 1.0))
    return st / 2 - st * reach, lift, 0.5 * (1 - s) + tuck * (1 if s < 0.8 else (1 - s) / 0.2)


def run(u, pose):
    for k, p in RUN["phase"].items():
        dy, dz, pitch = run_leg(u + p, k.startswith("hand"))
        pose.paw[k] = Vector((0, dy, dz))
        pose.paw_pitch[k] = pitch
    # Timed off the foot contacts: hind feet down u in [0.94, 0.40), front feet down
    # u in [0.44, 0.90); no foot down around u = 0.42 and u = 0.92.
    gather = math.cos(TAU * (u - 0.96))                # +1 bunched as the hind feet land
    rise = math.cos(2 * TAU * (u - 0.42))              # highs with no foot down, lows mid-support
    nose_up = math.cos(TAU * (u - 0.92))               # +1 just after the front feet push off
    pose.pelvis = Vector((0, -0.02 * gather, -0.035 + 0.03 * rise))
    # Arched when bunched: the hip segment tips up at the front, the back and shoulders
    # tip down; stretched flat (slightly hollow) when extended. Plus the whole-body rock.
    pose.turn("pelvis", X, -0.12 * gather - 0.07 * nose_up)
    pose.turn("spine", X, 0.11 * gather)
    pose.turn("chest", X, 0.07 * gather)
    # The neck undoes the arch and the rock, so the head stays steady and low.
    pose.turn("neck", X, 0.12 - 0.06 * gather + 0.05 * nose_up)
    pose.turn("head", X, -0.14 + 0.02 * nose_up)
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.4)                          # ears back
    lag = math.cos(TAU * (u - 0.06))                   # the tail follows a beat behind
    tail_curve(pose, 0.12 + 0.16 * lag, 0.0, curl=-0.05 * lag, wave=0.0, u=u)


# --- Sneak: a stalk, one paw at a time ----------------------------------------------------
# Lateral sequence, three paws always down. Swings: hind-left u in [0.78, 1.0), front-left
# [0.03, 0.25), hind-right [0.28, 0.50), front-right [0.53, 0.75). Each step lifts and
# curls the paw, holds it, then reaches out and sets it down softly, toes first. The body
# stays low and shifts its weight away from the lifting paw, settling a little as each
# paw lands; the head holds still on its target; ears pricked; the tail low and straight
# with only the tip twitching.
SNEAK = dict(stride=0.16, duty=0.78, lift_h=0.05, lift_f=0.075, crouch=-0.085,
             phase={"foot_ik.L": 0.0, "hand_ik.L": 0.75, "foot_ik.R": 0.5, "hand_ik.R": 0.25})


def stalk_leg(p, front):
    """(dy, dz, pitch, swing) at leg phase p; swing is 0..1 through the step, else None."""
    st, duty = SNEAK["stride"], SNEAK["duty"]
    p %= 1.0
    if p < duty:
        return -st / 2 + st * p / duty, 0.0, 0.0, None
    s = (p - duty) / (1 - duty)
    lift_h = SNEAK["lift_f"] if front else SNEAK["lift_h"]
    up = ease(s / 0.3) if s < 0.6 else ease((1 - s) / 0.4)      # lift, hold, set down
    fwd = 0.15 * ease(s / 0.55) + 0.85 * ease((s - 0.45) / 0.55)  # creeps, then reaches
    curl = (1.0 if front else 0.5) * (ease(s / 0.3) if s < 0.55 else ease((0.85 - s) / 0.3))
    toes_first = 0.18 * math.sin(math.pi * max(0.0, (s - 0.8) / 0.2))
    return st / 2 - st * fwd, lift_h * up, curl + toes_first, s


def sneak(u, pose):
    shift = Vector()
    hip = shoulder = settle = 0.0
    for k, p in SNEAK["phase"].items():
        front = k.startswith("hand")
        side = 1.0 if k.endswith(".L") else -1.0
        dy, dz, pitch, s = stalk_leg(u + p, front)
        pose.paw[k] = Vector((0, dy, dz))
        pose.paw_pitch[k] = pitch
        if s is not None:
            w = math.sin(math.pi * s)                  # weight comes off this paw
            shift.x -= side * 0.010 * w
            shift.y += (0.006 if front else -0.006) * w
            if front:
                shoulder += side * w
            else:
                hip += side * w
        # A small settle just after the paw lands (the start of its stance).
        q = (u + p) % 1.0
        if q < 0.12:
            settle += math.sin(math.pi * q / 0.12)
    pose.pelvis = Vector((shift.x, shift.y, SNEAK["crouch"] - 0.004 * settle))
    pose.turn("pelvis", Y, 0.035 * hip)               # hip drops as a hind paw lifts
    pose.turn("chest", Y, -0.035 * hip - 0.04 * shoulder)   # shoulder rises with a front paw
    pose.turn("spine", Z, 0.02 * (hip - shoulder))
    # Head low and locked on: the neck undoes the body's roll and sway.
    pose.turn("neck", X, 0.28)
    pose.turn("neck", Y, 0.04 * shoulder)
    pose.turn("neck", Z, -0.02 * (hip - shoulder))
    pose.turn("head", X, -0.22)
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, 0.12)                          # pricked forward, alert
    # Tail low and straight; only the tip twitches.
    twitch = math.sin(TAU * 3 * u) * max(0.0, math.sin(TAU * u)) ** 2
    for i, b in enumerate(["tail1", "tail2", "tail3", "tail4"]):
        pose.turn(b, X, [-0.18, 0.04, 0.03, 0.02][i])
        pose.turn(b, Z, [0.0, 0.0, 0.08, 0.16][i] * twitch)
    eyes(pose, 0.7)


# --- Bored: slumped on his rump, legs out, paws hanging, droopy eyes -----------------------
# The author's mock-up (20 Oct 2026): sitting up on his bottom with his back rounded and
# his head sunk low and forward, both front legs hanging straight down in front of his
# belly, the hind legs splayed out in front, the tail lying flat on the ground straight
# behind him, eyes half shut. (In the mock-up the front paws reach the ground between his
# feet; his front legs are too short to from a sit this upright, so they hang limp.) Once a loop he sighs: he draws himself
# up a little as he breathes in, then sags as he lets it out, as the sigh over his head
# puffs out (thought icons, scripts/scribbles.gd: both last 4 seconds and start together).
# P_BORED overrides the numbers, for trying poses.

P_BORED = globals().get("P_BORED", {})


def bored(u, pose):
    g = P_BORED.get
    # The sigh: breathing in over the last fifth of the loop, out over the first.
    sigh = ease((u - 0.8) / 0.2) if u >= 0.8 else 1.0 - ease(u / 0.25)
    sit = g("sit", 1.4)
    pose.turn("pelvis", X, -sit)                     # rear down, front up, onto his rump
    pose.pelvis = Vector(g("seat", (0.0, 0.055, -0.335)))
    # Slumped: the back rounds forward over his belly, less as he breathes in.
    pose.turn("spine", X, g("slump", 0.25) - 0.05 * sigh)
    pose.turn("chest", X, g("slump2", 0.5) - 0.04 * sigh)
    # The head hangs low and forward, chin down, with a lazy tilt.
    pose.turn("neck", X, g("neck", 0.45) - 0.03 * sigh)
    pose.turn("head", X, g("chin", 0.2) - 0.04 * sigh)
    pose.turn("head", Y, g("tilt", 0.08))
    pose.turn("head", Z, g("turn", -0.1))
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, g("ears", -0.25))             # ears drooping back
    # A slow blink halfway round, under half-shut lids.
    blink = max(0.0, 1 - abs(u - 0.55) / 0.04)
    eyes(pose, g("lids", 0.45) * (1 - blink))
    # Front legs hanging limp, straight down from the shoulders in front of his belly
    # (they're too short to reach the ground from a sit as upright as the mock-up's).
    hang = g("hang", (-0.05, -0.08, -0.33))
    pose.rel["hand_ik.L"] = ("upperarm.L", hang)
    pose.rel["hand_ik.R"] = ("upperarm.R", (-hang[0], hang[1], hang[2]))
    # Hind legs splayed out in front, soles forward.
    foot = Vector(g("foot", (0.09, -0.26, -0.005)))
    pose.paw["foot_ik.L"] = foot
    pose.paw["foot_ik.R"] = Vector((-foot.x, foot.y, foot.z))
    for k in ("foot_ik.L", "foot_ik.R"):
        pose.paw_pitch[k] = g("toes", -1.0)
    # The tail flat on the ground behind him: the first segment drops from his rump to the
    # ground (`droop`, radians below level), the rest lie level, and the tip flicks once.
    # Each turn is worked out from the segments' rest slopes, after the body's tip back.
    droop = g("droop", -0.05)
    flick = max(0.0, math.sin(math.pi * (u - 0.3) / 0.15)) if 0.3 <= u <= 0.45 else 0.0
    want = [-droop, 0.0, 0.0, 0.05 + 0.3 * flick]
    turned = -sit                                    # the body's tip back, down the chain
    for i, b in enumerate(["tail1", "tail2", "tail3", "tail4"]):
        turn = want[i] - (TAIL_REST[i] + turned)
        pose.turn(b, X, turn)
        turned += turn


# The tail's segments' slopes at rest, in radians (positive = up, going back).
TAIL_REST = [math.atan2(0.54 - 0.54, 0.15), math.atan2(0.52 - 0.54, 0.15), math.atan2(0.47 - 0.52, 0.15),
             math.atan2(0.40 - 0.47, 0.18)]


# --- Sleep: curled in a ball, head on the paws, tail wrapped round the front ---------------

P_SLEEP = globals().get("P_SLEEP", {})


def sleep(u, pose):
    curl = P_SLEEP.get("curl", 0.66)
    for b, k in (("pelvis", 0.8), ("spine", 1.0), ("chest", 1.0), ("neck", 0.8), ("head", 0.6)):
        pose.turn(b, Z, curl * k)
    pose.pelvis = Vector((0, 0, P_SLEEP.get("drop", -0.10)))
    pose.turn("neck", X, 0.25)
    pose.turn("head", X, P_SLEEP.get("chin", 0.18))  # chin resting on the tail
    pose.turn("head", Y, 0.2)
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.3)
    # Legs folded under.
    pose.rel["hand_ik.L"] = ("head", (0.06, -0.12, -0.16))
    pose.rel["hand_ik.R"] = ("head", (-0.02, -0.16, -0.17))
    pose.paw["foot_ik.L"] = Vector((-0.02, -0.12, 0.10))
    pose.paw["foot_ik.R"] = Vector((0.10, -0.14, 0.10))
    for i, b in enumerate(["tail1", "tail2", "tail3", "tail4"]):
        pose.turn(b, X, P_SLEEP.get("tail_down", -0.36) if i == 0 else 0.03)
        pose.turn(b, Z, -P_SLEEP.get("tail", [0.75, 0.55, 0.5, 0.5])[i])   # round the front, under his chin
    eyes(pose, 0.0)


# --- Climb: belly to the trunk (the game turns him), paws spread to grip -------------------

def climb(u, pose):
    phase = {"hand_ik.L": 0.0, "foot_ik.R": 0.0, "hand_ik.R": 0.5, "foot_ik.L": 0.5}
    for k, p in phase.items():
        dy, dz = gait(u + p, 0.22, 0.05, 0.55)
        side = 0.07 if k.endswith(".L") else -0.07
        pose.paw[k] = Vector((side, dy, dz - 0.045))     # round the trunk's curve
    pose.pelvis = Vector((0, 0, -0.06 + 0.01 * math.cos(TAU * 2 * u)))
    pose.turn("pelvis", Y, 0.05 * math.sin(TAU * u))
    pose.turn("neck", X, -0.15)                        # looking up the trunk
    pose.turn("head", X, -0.1)
    tail_curve(pose, -0.35, 0.06 * math.sin(TAU * u), wave=0.06, u=u)


# --- Drag: jaws gripping, braced, heaving back (23 Nov 2026) --------------------------------
# The author: "we need a new animation for the raccon where he is dragging this we might use for
# other things as well in the game". First for the tablecloth (scripts/camp_pizza.gd): played while
# he holds E at anything marked `drag` (interactable.gd). In place, a loop of two tugs: each one
# heaves him back onto his haunches (fast, the first 35% of the tug), his head yanking back with
# the grip, then he eases forward to take up the slack (the rest). Front paws planted ahead and
# braced, hind paws set back; a hind paw shuffles between tugs, the left after the first, the
# right after the second; the tail swings for balance; ears flat and eyes squeezed with the effort.

def drag_heave(w):
    """0 at rest, 1 at the top of a heave, for tug phase w in [0, 1): fast back, slow forward."""
    w %= 1.0
    return ease(w / 0.35) if w < 0.35 else 1.0 - ease((w - 0.35) / 0.65)


def drag(u, pose):
    w = (2.0 * u) % 1.0
    heave = drag_heave(w)
    side = 1.0 if u < 0.5 else -1.0                    # which tug of the two
    sway = math.sin(TAU * u)
    pose.pelvis = Vector((0.008 * sway, 0.035 + 0.035 * heave, -0.045 - 0.02 * heave))  # back and down
    pose.turn("pelvis", X, -0.08 - 0.09 * heave)      # rocking back onto his haunches
    pose.turn("pelvis", Y, 0.03 * sway)
    pose.turn("spine", X, 0.03 + 0.02 * heave)         # back rounded with the pull
    pose.turn("chest", X, 0.04)
    pose.turn("neck", X, 0.12 - 0.10 * heave)          # head low, drawn back as he heaves
    pose.turn("head", X, 0.06 - 0.18 * heave)          # the snout yanking back and up with the grip
    pose.turn("head", Z, 0.05 * sway)                  # worrying it side to side a little
    for k in ("hand_ik.L", "hand_ik.R"):
        pose.paw[k] = Vector((0, -0.08, 0.0))          # planted ahead, braced
        pose.paw_pitch[k] = -0.15                      # heels down, toes up: digging in
    for k in ("foot_ik.L", "foot_ik.R"):
        mine = 1.0 if (k.endswith(".L") and side > 0) or (k.endswith(".R") and side < 0) else 0.0
        # Between heaves (w from 0.45 to 0.95) this tug's hind paw lifts and resets.
        s = min(max((w - 0.45) / 0.5, 0.0), 1.0)
        lift = mine * math.sin(math.pi * s)
        pose.paw[k] = Vector((0, 0.05 - 0.02 * lift, 0.025 * lift))
        pose.paw_pitch[k] = 0.15 * lift
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.25 - 0.15 * heave)          # flattened with the effort
    tail_curve(pose, 0.55 + 0.2 * heave, 0.22 * sway, wave=0.1, u=u, speed=2)
    eyes(pose, 1.0 - 0.45 * heave)


# --- Drag walk: backing up with it in his jaws (27 Nov 2026) -------------------------------------
# After play: "the animation for draging the a raccon doesnt move this his legs just stand and it
# floats to the direction u go". Played while he drags something free (the keeper's box,
# scripts/camp_box.gd) and moves; `drag` stays for holding it still. The trot run backwards: each
# paw planted and pushing forward under him as he backs off, then lifted and set down behind; a
# slightly longer, quicker step than the walk's (16 frames to its 24). Above the legs, drag's pose
# near the top of a heave (DRAG_WALK_HEAVE): braced back on his haunches, head low and jaws set at
# the box's rim (0.35 m up at his size), ears flat, eyes narrowed, worrying it a little with each
# step. Pushing it ahead, the game plays it backwards, a forward step.
DRAG_WALK = dict(stride=0.28, frames=16)
DRAG_WALK_HEAVE = 0.85


def drag_walk(u, pose):
    v = -u                                             # the trot's phase, run backwards
    st = DRAG_WALK["stride"] / WALK["stride"]
    for k, p in WALK["phase"].items():
        dy, dz, pitch = walk_leg(v + p, k.startswith("hand"))
        ahead = -0.03 if k.startswith("hand") else 0.0  # front paws a little ahead, braced
        pose.paw[k] = Vector((0, dy * st + ahead, dz))
        pose.paw_pitch[k] = pitch
    h = DRAG_WALK_HEAVE
    rise = math.cos(2 * TAU * (v - 0.05))             # highs at the handovers
    hip = math.cos(TAU * (v - 0.30))                  # +1 left hip down
    pose.pelvis = Vector((-0.006 * hip, 0.035 + 0.035 * h, -0.045 - 0.02 * h + 0.008 * rise))
    pose.turn("pelvis", X, -0.08 - 0.09 * h)          # back on his haunches, as in drag
    pose.turn("pelvis", Y, 0.05 * hip)                # hip drop
    pose.turn("pelvis", Z, 0.025 * hip)
    pose.turn("spine", X, 0.03 + 0.02 * h)
    pose.turn("spine", Y, -0.045 * hip)               # shoulders tip the other way
    pose.turn("chest", X, 0.04)
    pose.turn("chest", Y, -0.045 * hip)
    pose.turn("chest", Z, -0.035 * hip)
    pose.turn("neck", X, 0.12 - 0.10 * h - 0.02 * rise)   # head steady at the rim against the bounce
    pose.turn("neck", Y, 0.04 * hip)
    pose.turn("head", X, 0.06 - 0.18 * h)
    pose.turn("head", Z, 0.05 * hip)                  # worrying it a little with each step
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.25 - 0.15 * h)             # flattened with the effort
    sway = math.cos(TAU * (v - 0.40))                 # tail follows the hips a beat late
    tail_curve(pose, 0.55 + 0.2 * h, 0.16 * sway, wave=0.1, u=u)
    eyes(pose, 1.0 - 0.45 * h)


# --- Jump: push off, stretch up snout first, gather at the top, reach down (one-shot) ------
# From CHANGE-BRIEF.md's revision of 21 Nov 2026, "the jump plays as it did before, in three
# phases of its own", at 24 fps for a held jump, frame 0 the takeoff (the tick F is seen):
# frame 0 the push-off, hind legs extending; frame 3 stretched up, snout first; frame 6
# gathered at the top (the peak, ticks 14-15); frame 10 front paws reaching down, the
# landing (tick 25), held by the game through a longer fall. No crouch, no bite. In place:
# the game lifts him, so the airborne poses leave the paws where the legs hang.
# Positive X turns tip the front down; negative tip it (and the snout) up.

# --- Push: up on his hind legs, front paws on a post, shoving (24 Nov 2026) -------------------
# The author: "the raccon should have trying animation standing on its hind legs and hold E to tip".
# First for the pot's stand at the campfire (scripts/camp_fire.gd): played while he holds E at
# anything marked `push` (interactable.gd). In place, a loop of two shoves, as drag's two tugs: he's
# reared up on his hind legs, braced on his tail, his front paws planted on the post ahead at chest
# height (they stay put on it). Each shove (fast, the first 30% of it) drives him forward into the
# post off his hind legs, his back flattening and his head ducking with the effort; then he eases
# back to take another (the rest). Ears flat, eyes squeezed shut on each shove, tail braced behind.

P_PUSH = globals().get("P_PUSH", {})
# The post's middle, from his origin (x, y), on the ground: ahead, and off to his right.
POST = (-0.11, -0.19)


def push_shove(w):
    """0 eased back, 1 at the height of a shove, for shove phase w in [0, 1): fast in, slow back."""
    w %= 1.0
    return ease(w / 0.3) if w < 0.3 else 1.0 - ease((w - 0.3) / 0.7)


def push(u, pose):
    g = P_PUSH.get
    w = (2.0 * u) % 1.0
    shove = push_shove(w)
    sway = math.sin(TAU * u)
    rear = g("rear", 1.15) - g("lean", 0.16) * shove
    pose.turn("pelvis", X, -rear)                      # reared up, leaning into the post as he shoves
    pose.turn("pelvis", Y, 0.03 * sway)
    seat = Vector(g("seat", (0.0, -0.02, -0.2)))
    pose.pelvis = seat + Vector((0.0, -g("drive", 0.045) * shove, -0.01 * shove))
    pose.turn("spine", X, g("spine", -0.06) + 0.05 * shove)   # straight up; flatter on a shove
    pose.turn("chest", X, g("chest", -0.04) + 0.04 * shove)
    # The head brought back near level, turned aside (`aside`, to his left) so his cheek is by the
    # post and he looks up past it, ducking a little into the shove.
    pose.turn("neck", X, g("neck", 0.55) + g("duck", 0.04) * shove)
    pose.turn("head", X, g("chin", 0.45) + g("duck", 0.04) * 1.5 * shove)
    pose.turn("head", Z, g("aside", 0.45) + 0.04 * sway)
    # Front paws planted on the post, which is ahead of his right shoulder (POST, x and y: off his
    # middle, so his head clears it), one each side of it on its near face, the left a little higher;
    # palms flat against it. They stay put. scripts/player.gd PUSH_AT is this place, in the game.
    post = Vector(g("post", POST))
    near = post.y + 0.04
    pose.paw["hand_ik.L"] = Vector((post.x + 0.045, near, g("grip", 0.68))) - PAW["hand_ik.L"]
    pose.paw["hand_ik.R"] = Vector((post.x - 0.045, near, g("grip", 0.68) - 0.04)) - PAW["hand_ik.R"]
    for k in ("hand_ik.L", "hand_ik.R"):
        pose.paw_pitch[k] = g("palms", -1.2)
    # Hind paws planted under him, heels down, digging in.
    foot = Vector(g("feet", (0.0, -0.05, 0.0)))
    for k in ("foot_ik.L", "foot_ik.R"):
        pose.paw[k] = foot
        pose.paw_pitch[k] = g("toes", -0.15)
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.3 - 0.15 * shove)           # flattened with the effort
    eyes(pose, 1.0 - 0.6 * shove)
    # The tail braced on the ground behind him: down from his rump (`droop`, radians below level),
    # the rest lying level, swaying a little. Worked out from the segments' rest slopes, after the
    # body's rear-up, as bored's is.
    droop = g("droop", 0.9)
    want = [-droop, -0.25, 0.0, 0.05]
    turned = -rear
    for i, b in enumerate(["tail1", "tail2", "tail3", "tail4"]):
        turn = want[i] - (TAIL_REST[i] + turned)
        pose.turn(b, X, turn)
        pose.turn(b, Z, -0.05 * sway * (i + 1) / 4)
        turned += turn


# --- Rummage: belly over a cooler's rim, digging inside it (27 Nov 2026) --------------------------
# The author: "the search should take more time ... make sure the animation of searching is done
# better", for the cooler on the picnic table (scripts/camp_puzzles.gd): played while he holds E at
# anything marked `dig` (interactable.gd). In place, a loop of 48 frames (2 s). The cooler's near wall
# is ahead of him, its top (the rim) at RIM (y, z, at model scale 1: the game's 0.28 m at his scale of
# 0.8), and he's up over it: hind paws planted, his chest over the rim, his front paws down inside on
# the ice, his head down in after them. For most of the loop (to DIG_END) the paws scoop by turns,
# four scoops in all: each one rakes back toward him and up, flicking ice out, as his snout roots down
# between them, his head worrying side to side. Then (GLANCE) his head comes up out of it, turned to his
# left, ears up and eyes wide, looking round for the campers, the paws still; and back down to dig.
# scripts/player.gd DIG_AT is RIM's place, in the game.

P_RUMMAGE = globals().get("P_RUMMAGE", {})
# The near wall's top (the rim), from his origin (y, z): just ahead of his shoulders.
RIM = (-0.13, 0.35)
# Digging until DIG_END of the loop; the glance from GLANCE[0] to GLANCE[1], rising and sinking over
# GLANCE_EASE of the loop each way.
DIG_END = 0.6
GLANCE = (0.62, 0.92)
GLANCE_EASE = 0.08


def rummage_scoop(w):
    """0 with the paw down on the ice ahead, 1 at the top of its rake back, for scoop phase w in [0, 1):
    a quick rake back and up (the first 40%), then reaching down and forward again."""
    w %= 1.0
    return ease(w / 0.4) if w < 0.4 else 1.0 - ease((w - 0.4) / 0.6)


def rummage(u, pose):
    g = P_RUMMAGE.get
    rim = Vector((0.0,) + tuple(g("rim", RIM)))
    # How far up out of the cooler he's looking (0 digging, 1 glancing round), and how hard he digs.
    up = ease((u - GLANCE[0]) / GLANCE_EASE) * (1.0 - ease((u - (GLANCE[1] - GLANCE_EASE)) / GLANCE_EASE))
    dig = 1.0 - up
    # Four scoops while digging (two each paw, by turns); none while he glances round.
    d = min(u / DIG_END, 1.0)
    phase = 4.0 * d
    scoops = {"hand_ik.L": rummage_scoop(phase) if d < 1.0 and int(phase) % 2 == 0 else 0.0,
              "hand_ik.R": rummage_scoop(phase) if d < 1.0 and int(phase) % 2 == 1 else 0.0}
    root = math.sin(TAU * 2.0 * phase) if d < 1.0 else 0.0      # the snout rooting, twice a scoop
    side = math.sin(math.pi * phase) if d < 1.0 else 0.0        # worrying toward the scooping paw
    # The body: up over the rim and leaning into the cooler, rocking with the scoops.
    rock = scoops["hand_ik.L"] + scoops["hand_ik.R"]
    pose.turn("pelvis", X, -g("rear", 0.5) + 0.06 * up)
    pose.turn("pelvis", Y, 0.04 * side * dig)
    pose.pelvis = Vector(g("seat", (0.0, -0.1, 0.1))) + Vector((0.0, 0.015 * rock, 0.01 * up))
    pose.turn("spine", X, g("spine", 0.14) - 0.04 * up)
    pose.turn("chest", X, g("chest", 0.55) - g("chest_up", 0.45) * up - 0.04 * rock)
    # The head down in after the paws, rooting; or up out of it, looking round to his left.
    pose.turn("neck", X, g("neck", 0.8) * dig - g("neck_up", 0.7) * up + 0.05 * root * dig)
    pose.turn("head", X, g("chin", 0.55) * dig - g("chin_up", 0.15) * up + 0.08 * root * dig)
    pose.turn("head", Z, 0.12 * side * dig + g("look", 0.55) * up)
    pose.turn("head", Y, 0.08 * side * dig)
    # Front paws down inside on the ice, ahead of the rim; each scoop rakes back toward him and up.
    inside = Vector((0.0, g("reach", -0.2), g("ice", -0.16)))
    for k, x in (("hand_ik.L", g("paws_apart", 0.075)), ("hand_ik.R", -g("paws_apart", 0.075))):
        s = scoops[k]
        at = rim + inside + Vector((x, g("rake", 0.12) * s, g("lift", 0.27) * math.sin(math.pi * min(s * 1.2, 1.0))))
        at.z += g("rest_up", 0.03) * up                              # resting on the ice as he looks round
        pose.paw[k] = at - PAW[k]
        pose.paw_pitch[k] = g("palms", 0.5) - 0.5 * s                # claws down, curling as they rake
    # Hind paws planted on the table behind, heels down.
    foot = Vector(g("feet", (0.0, -0.02, 0.0)))
    for k in ("foot_ik.L", "foot_ik.R"):
        pose.paw[k] = foot
        pose.paw_pitch[k] = g("toes", -0.1)
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.15 * dig + 0.2 * up)                      # back as he digs, pricked as he looks
    eyes(pose, 0.55 + 0.45 * up)
    # The tail up behind him for balance, swaying with the digging.
    tail_curve(pose, g("tail", 0.7), 0.25 * side * dig + 0.1 * up, curl=0.15, wave=0.12, u=u, speed=4)


# --- Tie: crouched at a camper's heels, tying his laces together (7 Dec 2026) ----------------------
# For the cake's song (scripts/player.gd `tying`): played while he holds E at the camper's heels. In
# place, a loop of 24 frames (1 s). He's crouched low behind the heels, facing them: belly low (about
# 6 cm off the ground), hind legs folded under him, hips down and his weight forward, his front paws on
# the ground just ahead of him either side of his snout, which is down in among them over the laces
# (LACES; the mouth marker, raccoon_model.gd RIGGED_MOUTH, 4 to 6 cm off the ground). His paws work at
# them by turns: the left pulls a lace back toward him and across (frames 0-8, PULL_L), then the right
# (8-16, PULL_R): each a quick drag back and in, a little off the ground, its palm hooked, then reaching
# out again, his head bobbing up and worrying toward it, his body rocking onto that side. Then (TUG,
# frames 16-21) he takes a lace in his jaws and gives it a quick tug back, his head pulling back about
# 3.5 cm and up 2 cm and returning, his paws holding it down. Ears up and alert (turned back against
# his head's tip), eyes on his work, a blink near the loop's end; the tail low behind him, still but for
# a flick of its tip after the tug.

P_TIE = globals().get("P_TIE", {})
# Where his front paws work, from his origin (y, z): their wrists (the hand_ik controls' heads) this far
# ahead of him, and this far above where they'd rest flat on the ground (1 cm, so the forearms, slanting
# forward, clear it; the toes still touch it).
LACES = (-0.4, 0.01)
# Each paw's pull, the tug and the blink, as shares of the loop (start, end).
PULL_L = (0.0, 8 / 24)
PULL_R = (8 / 24, 16 / 24)
TUG = (16 / 24, 21 / 24)
TIE_BLINK = (0.9, 0.98)


def tie_pull(w):
    """0 with the paw out on the lace, 1 at the end of its pull back and in, for pull phase w in [0, 1)
    (outside it, 0): a quick pull (the first 45%), then reaching out again."""
    if w <= 0.0 or w >= 1.0:
        return 0.0
    return ease(w / 0.45) if w < 0.45 else 1.0 - ease((w - 0.45) / 0.55)


def tie_span(u, span):
    """Where u is through `span` (0..1), or -1 outside it."""
    a, b = span
    return (u - a) / (b - a) if a <= u < b else -1.0


def tie(u, pose):
    g = P_TIE.get
    u %= 1.0                                           # so u = 1 is u = 0: the seam
    pulls = {"hand_ik.L": tie_pull(tie_span(u, PULL_L)), "hand_ik.R": tie_pull(tie_span(u, PULL_R))}
    both = pulls["hand_ik.L"] + pulls["hand_ik.R"]
    lean = pulls["hand_ik.L"] - pulls["hand_ik.R"]     # toward the working paw (+1 his left)
    w = tie_span(u, TUG)
    tug = 0.0 if w < 0.0 else (ease(w / 0.35) if w < 0.35 else 1.0 - ease((w - 0.35) / 0.65))
    # The body: hips down on the folded hind legs (rear tipped down a little), the back and shoulders
    # bowed forward to the ground; rocking onto the working side, easing back with each pull; back and
    # up a little with the tug.
    pose.turn("pelvis", X, g("tip", -0.06) - g("tug_tip", 0.02) * tug)
    pose.turn("pelvis", Y, g("roll", 0.06) * lean)
    pose.pelvis = Vector(g("seat", (0.0, -0.05, -0.13))) + Vector((
        g("shift", 0.015) * lean, g("tug_back", 0.035) * tug + 0.006 * both, 0.0))
    pose.turn("spine", X, g("spine", 0.06))
    pose.turn("chest", X, g("chest", 0.05))
    pose.turn("chest", Y, -0.03 * lean)
    # The head down in among his paws; bobbing up a little and worrying toward each pull; up and tucked
    # back with the tug, shaking it.
    pose.turn("neck", X, g("neck", 0.44) - g("tug_neck", 0.06) * tug - g("pull_up", 0.06) * both)
    pose.turn("neck", Z, 0.05 * lean)
    pose.turn("head", X, g("chin", 0.1) + g("tug_chin", 0.07) * tug)
    pose.turn("head", Z, g("worry", 0.14) * lean)
    pose.turn("head", Y, 0.06 * lean + g("tug_shake", 0.06) * math.sin(TAU * max(w, 0.0)) * tug)
    # Front paws on the ground either side of his snout, over the laces; each pull drags back toward
    # him and in, a little off the ground, the palm hooked round the lace (toes up).
    laces = Vector((0.0,) + tuple(g("laces", LACES)))
    for k, sx in (("hand_ik.L", 1.0), ("hand_ik.R", -1.0)):
        p = pulls[k]
        at = laces + Vector((sx * g("apart", 0.12), 0.0, PAW[k].z))
        at += Vector((-sx * g("across", 0.04) * p, g("pull", 0.09) * p, g("lift", 0.04) * math.sin(math.pi * p)))
        pose.paw[k] = at - PAW[k]
        pose.paw_pitch[k] = g("palms", 0.1) + g("curl", -0.25) * math.sin(math.pi * p)
    # Hind legs folded under him, the paws flat on the ground a little forward.
    foot = Vector(g("feet", (0.0, -0.08, 0.0)))
    for k in ("foot_ik.L", "foot_ik.R"):
        pose.paw[k] = foot
        pose.paw_pitch[k] = g("toes", 0.0)
    # Ears up: turned back against his head's tip, so they stand, pricked; each twitches toward its pull.
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, g("ears", -0.45))
    pose.turn("ear.L", X, 0.15 * pulls["hand_ik.L"])
    pose.turn("ear.R", X, 0.15 * pulls["hand_ik.R"])
    b = tie_span(u, TIE_BLINK)
    blink = math.sin(math.pi * b) if b >= 0.0 else 0.0
    eyes(pose, (g("lids", 0.75) - 0.25 * tug) * (1.0 - blink))   # intent; a squint on the tug
    # The tail low behind him, still but for a flick of its tip, just after the tug.
    flick = max(0.0, math.sin(math.pi * (u - 0.75) / 0.2)) if 0.75 <= u < 0.95 else 0.0
    tail_curve(pose, g("tail", -0.3), 0.04 * math.sin(TAU * u) + 0.25 * flick, curl=0.1 * flick)


def stance(pose):
    """His stance: idle's first frame."""
    idle(0.0, pose)


def jump_push(pose):                                   # frame 0: the push-off
    # r1 (TUNING.md, 21 Nov 2026): the hind legs bunched under his hips, to drive straight
    # out to the stretch at frame 3 (r0 had them already near straight, 0.05 m back).
    pose.pelvis = Vector((0, 0.01, -0.07))             # hips lowered onto the bunched legs
    pose.turn("pelvis", X, -0.16)                      # front lifting first
    pose.turn("spine", X, -0.02)                       # unrolling from the gather
    pose.turn("chest", X, -0.02)
    pose.turn("neck", X, -0.12)                        # head up, eyeing where he's going
    pose.turn("head", X, -0.12)
    for k in ("foot_ik.L", "foot_ik.R"):
        pose.paw[k] = Vector((0, -0.13, 0.03))         # hind paws forward under his belly, thighs folded
        pose.paw_pitch[k] = 0.3                        # flat under him, to roll onto the toes
    for k in ("hand_ik.L", "hand_ik.R"):
        pose.paw[k] = Vector((0, 0.0, 0.05))           # front paws lifting off
        pose.paw_pitch[k] = 0.4
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.1)                          # going back
    tail_curve(pose, 0.45, 0.0, curl=-0.05)
    eyes(pose, 1.0)


def jump_stretch(pose):                                # frame 3: stretched up, snout first
    pose.pelvis = Vector((0, 0, 0.01))
    pose.turn("pelvis", X, -0.32)                      # the whole body tipped nose-up
    pose.turn("spine", X, -0.04)                       # stretched long
    pose.turn("chest", X, -0.04)
    pose.turn("neck", X, -0.18)                        # snout leading, reaching up
    pose.turn("head", X, -0.22)
    for side, sx in (("L", 1), ("R", -1)):
        pose.rel["hand_ik." + side] = ("upperarm." + side, (-0.03 * sx, -0.09, -0.15))  # paws by his chest
        pose.paw_pitch["hand_ik." + side] = 0.7        # curled
        pose.paw["foot_ik." + side] = Vector((0, 0.08, -0.01))   # hind legs straight from the push
        pose.paw_pitch["foot_ik." + side] = 0.9        # toes pointed
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.35)                         # swept back
    tail_curve(pose, 0.25, 0.0, curl=-0.1)             # streaming out behind
    eyes(pose, 1.0)


def jump_gather(pose):                                 # frame 6: gathered at the top
    pose.pelvis = Vector((0, 0, 0.02))
    pose.turn("pelvis", X, -0.12)                      # levelling out
    pose.turn("spine", X, 0.05)                        # rounding up
    pose.turn("chest", X, 0.03)
    pose.turn("neck", X, -0.06)
    pose.turn("head", X, -0.06)
    for side, sx in (("L", 1), ("R", -1)):
        pose.rel["hand_ik." + side] = ("upperarm." + side, (-0.02 * sx, -0.08, -0.20))
        pose.paw_pitch["hand_ik." + side] = 0.5
        pose.paw["foot_ik." + side] = Vector((0, -0.01, 0.07))   # hind paws tucked up
        pose.paw_pitch["foot_ik." + side] = 0.5
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.2)
    tail_curve(pose, 0.5, 0.0)
    eyes(pose, 1.0)


def jump_reach(pose):                                  # frame 10: front paws reaching down
    pose.pelvis = Vector((0, 0, 0.01))
    pose.turn("pelvis", X, 0.14)                       # nose-down, front end first
    pose.turn("spine", X, -0.03)
    pose.turn("neck", X, 0.05)                         # looking at the ground
    pose.turn("head", X, 0.06)
    for k in ("hand_ik.L", "hand_ik.R"):
        pose.paw[k] = Vector((0, -0.06, 0.0))          # reaching forward and down for the ground
        pose.paw_pitch[k] = 0.1
    for k in ("foot_ik.L", "foot_ik.R"):
        pose.paw[k] = Vector((0, 0.03, 0.04))          # hind paws trailing, a little up
        pose.paw_pitch[k] = 0.35
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.15)
    tail_curve(pose, 0.8, 0.0, curl=0.1)               # up, for balance
    eyes(pose, 1.0)


def land_squash(pose):                                 # jump_land frame 0: paws down, squashed
    pose.pelvis = Vector((0, -0.01, -0.09))
    pose.turn("pelvis", X, 0.07)                       # the weight onto the front paws
    pose.turn("spine", X, 0.05)
    pose.turn("chest", X, 0.03)
    pose.turn("neck", X, 0.06)
    pose.turn("head", X, 0.04)
    for k in ("hand_ik.L", "hand_ik.R"):
        pose.paw[k] = Vector((0, -0.03, 0))            # planted a little ahead
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.25)
    tail_curve(pose, 0.9, 0.0, curl=0.2)
    eyes(pose, 0.6)                                    # a squint on impact


# --- Roll: curled up in a ball, rolling down the run (since 16 Dec 2026) -------------------------
# CHANGE-BRIEF.md's revision "the roll gets a ball of his own" ("the roll os bad it feels the animation need to be
# better"): his back arched round into a ball, his face and front paws tucked against his tail, his hind paws drawn up
# by them, his tail wrapped round the ball's back. The game turns the whole ball head over heels, nose first
# (scripts/raccoon_model.gd), and seeks this clip to how far round he is: u is the turn, 0 to 1. As his back goes over
# the top, the tail's end flicks up off it. The ball's middle sits over his feet (ROLL_SHIFT), its bottom on the ground at
# u = 0. Rebuilt alone by anim_roll.py, whose report gives the numbers the game takes from it.
ROLL_CURL = {"pelvis": 0.4, "spine": 1.25, "chest": 1.1, "neck": 1.0, "head": 0.7}   # each bone's bend, nose down
ROLL_TAIL = [-0.5, -0.6, -0.65, -0.6]          # the tail bent down round the ball's back, root to tip
ROLL_FLICK = [0.0, 0.08, 0.16, 0.22]           # how far each piece of it lifts off as his back faces the sky
ROLL_SHIFT = Vector((0, -0.322, 0.10))         # the body moved so the ball's middle is over his feet, its bottom at 0


def roll(u, pose):
    up_back = max(0.0, math.sin(TAU * u))      # how far his back, the tail's side, faces the sky at this point of a turn
    for b, a in ROLL_CURL.items():
        pose.turn(b, X, a)
    pose.pelvis = ROLL_SHIFT.copy()
    for side, sx in (("L", 1), ("R", -1)):
        pose.rel["hand_ik." + side] = ("head", (0.07 * sx, 0.10, -0.12))   # over his face
        pose.paw_pitch["hand_ik." + side] = 1.2
        pose.rel["foot_ik." + side] = ("head", (0.12 * sx, 0.18, -0.02))   # drawn up beside it
        pose.paw_pitch["foot_ik." + side] = 1.0
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.4)                  # flat back
    for i, b in enumerate(["tail1", "tail2", "tail3", "tail4"]):
        pose.turn(b, X, ROLL_TAIL[i] + up_back * ROLL_FLICK[i])
    eyes(pose, 0.15)                           # screwed up tight


# --- Sniff and rub_paws: his arrival in the town, Level 2 (since 17 Dec 2026, one-shots) ------------------------------
# CHANGE-BRIEF.md's revision "Level 2, the city" (beat 4, the arrival: "he stops dead, sniffs the town's smell, rubs his
# paws and grins"), and STORYBOARD.md panel 9 ("He comes out of the trees at the edge of town and stops dead. The noise
# rolls over him, and then the smell: trash bags everywhere. He grins.") and panel 14's epilogue, which can use rub_paws
# too. Both start and end on his stance (idle's first frame), so they blend in and out of it; the game plays sniff, then
# rub_paws, then he's his own again (scripts/city_arrival.gd). In place: nothing moves him.
#
# sniff, 24 frames (1 s): his head comes up, nose to the air, ears pricked; three quick sniffs, each a jerk of the nose
# up with a squint, his head turning a little to find it; then it settles back, his eyes half shut over the smell.
SNIFF_UP = (0.0, 0.2, 0.8, 1.0)       # rising, holding, and settling back: the phase u at each end
SNIFFS = (0.25, 0.75, 3)              # the sniffs: from, till, how many


def sniff(u, pose):
    stance(pose)
    up = ease(u / SNIFF_UP[1]) * (1.0 - ease((u - SNIFF_UP[2]) / (SNIFF_UP[3] - SNIFF_UP[2])))
    a, b, n = SNIFFS
    jerk = max(0.0, math.sin(math.pi * n * (u - a) / (b - a))) ** 2 if a <= u <= b else 0.0
    pose.turn("chest", X, -0.08 * up)                  # the front of him lifting a little
    pose.turn("neck", X, -0.42 * up)                   # nose up into the air
    pose.turn("head", X, -0.3 * up - 0.08 * jerk)      # each sniff a jerk of the nose up
    pose.turn("head", Z, 0.18 * up * math.sin(TAU * 1.5 * u))   # turning a little to find it
    pose.pelvis = pose.pelvis + Vector((0, 0.01 * up, 0.012 * up))
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, 0.2 * up)                      # pricked forward
    savour = ease((u - 0.72) / 0.1) * (1.0 - ease((u - 0.9) / 0.1))
    eyes(pose, 1.0 - 0.45 * jerk - 0.5 * savour)


# rub_paws, 30 frames (1.25 s): up onto his haunches, his front paws together under his chin, three quick rubs, then down
# again onto all fours. The grin is his face's (scripts/raccoon_face.gd, while the game plays it). The sit is push's
# rear-up without the post (P_RUB overrides the numbers, for trying poses).
P_RUB = globals().get("P_RUB", {})
RUB_UP = (0.0, 0.22, 0.8, 1.0)        # rearing up, sitting, and coming back down: the phase u at each end
RUBS = (0.28, 0.74, 3)                # the rubs: from, till, how many


def rub_paws(u, pose):
    g = P_RUB.get
    stance(pose)
    r = ease(u / RUB_UP[1]) * (1.0 - ease((u - RUB_UP[2]) / (RUB_UP[3] - RUB_UP[2])))
    a, b, n = RUBS
    rub = math.sin(TAU * n * (u - a) / (b - a)) if a <= u <= b else 0.0
    rear = g("rear", 1.05) * r
    pose.turn("pelvis", X, -rear)                      # up on his haunches
    pose.pelvis = Vector(g("seat", (0.0, -0.02, -0.17))) * r
    pose.turn("spine", X, g("spine", -0.04) * r)
    pose.turn("chest", X, g("chest", -0.02) * r + 0.03 * rub * r)
    pose.turn("neck", X, g("neck", 0.5) * r)
    pose.turn("head", X, g("chin", 0.32) * r)          # his head brought level, chin up a little: pleased
    pose.turn("head", Y, g("tilt", 0.1) * r)
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, 0.2 * r)                       # pricked
    # Front paws together under his chin, rubbing up and down past each other.
    hands = Vector(g("hands", (0.0, -0.13, 0.6)))
    for k, sx in (("hand_ik.L", 1.0), ("hand_ik.R", -1.0)):
        at = hands + Vector((sx * g("apart", 0.03), -0.012 * sx * rub, 0.025 * sx * rub))
        pose.paw[k] = (at - PAW[k]) * r
        pose.paw_pitch[k] = g("palms", -1.3) * r
    # Hind paws planted under him.
    foot = Vector(g("feet", (0.0, -0.04, 0.0)))
    for k in ("foot_ik.L", "foot_ik.R"):
        pose.paw[k] = foot * r
        pose.paw_pitch[k] = g("toes", -0.15) * r
    eyes(pose, 1.0 - 0.35 * r)
    # The tail braced on the ground behind him, as push's, eased in with the sit: on top of his stance's curl (idle's
    # tail_curve, `stood`), the difference to the braced tail, as far as he's sat up.
    droop = g("droop", 0.85)
    want = [-droop, -0.25, 0.0, 0.08]
    turned = -rear
    for i, bone in enumerate(["tail1", "tail2", "tail3", "tail4"]):
        braced = want[i] - (TAIL_REST[i] + turned)
        stood = 1.25 * [0.45, 0.25, 0.18, 0.12][i] + 0.35 * i / 3
        pose.turn(bone, X, (braced - stood) * r)
        turned += stood + (braced - stood) * r


# --- straighten: home at last, Level 2's end (since 20 Dec 2026, a one-shot) ---------------------------------------------
# CHANGE-BRIEF.md, "the city's finale", step 4 (STORYBOARD.md panel 14: "The raccoon tumbles out, straightens the beanie
# and scurries up to his hole"); the author, of Claude Code's options, "Paws to the beanie, a clip". Out of the carrier
# under his tree, the beanie knocked askew by his tumble, he puts it right.
#
# straighten, 36 frames (1.5 s): up onto his haunches as rub_paws, both front paws up to the beanie's brim either side
# of his crown (BRIM, carried by his head), his head bowed to them, ears flat; two tugs at it, a nod with each; then
# paws down, and down again onto all fours. The game straightens the beanie over the tugs (scripts/worn_beanie.gd).
# It starts and ends on his stance. In place.
P_STR = globals().get("P_STR", {})
STR_UP = (0.0, 0.2, 0.8, 1.0)         # rearing up, sitting, and coming back down: the phase u at each end
STR_REACH = (0.1, 0.3, 0.66, 0.8)     # paws up: from, there, leaving, down
STR_TUGS = (0.34, 0.64, 2)            # the tugs: from, till, how many
BRIM = (0.09, -0.40, 0.66)            # the beanie's brim at his left (his right mirrored), at rest, carried by his head


def straighten(u, pose):
    g = P_STR.get
    stance(pose)
    r = ease(u / STR_UP[1]) * (1.0 - ease((u - STR_UP[2]) / (STR_UP[3] - STR_UP[2])))
    a0, a1, a2, a3 = STR_REACH
    w = ease((u - a0) / (a1 - a0)) * (1.0 - ease((u - a2) / (a3 - a2)))
    a, b, n = STR_TUGS
    tug = math.sin(math.pi * n * (u - a) / (b - a)) ** 2 if a <= u <= b else 0.0
    rear = g("rear", 1.05) * r
    pose.turn("pelvis", X, -rear)                      # up on his haunches
    pose.pelvis = Vector(g("seat", (0.0, -0.02, -0.17))) * r
    pose.turn("spine", X, g("spine", -0.04) * r)
    pose.turn("chest", X, g("chest", 0.0) * r)
    pose.turn("neck", X, g("neck", 0.5) * r + g("bow", 0.3) * w)    # his head bowed to his paws
    pose.turn("head", X, g("chin", 0.25) * r + g("nod", 0.16) * tug)
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, g("ears", -0.3) * w)          # flat back under it
    # Front paws: up from under his chin (rub_paws's) to the brim, tugging it forward and down a little each time.
    hands = Vector(g("hands", (0.0, -0.13, 0.6)))
    pull = Vector(g("pull", (0.0, -0.025, -0.03)))
    for k, sx in (("hand_ik.L", 1.0), ("hand_ik.R", -1.0)):
        at = hands + Vector((sx * g("apart", 0.05), 0.0, 0.0))
        pose.paw[k] = (at - PAW[k]) * r
        pose.paw_pitch[k] = g("palms", -1.3) * r
        brim = Vector((sx * BRIM[0], BRIM[1], BRIM[2])) + pull * tug
        pose.carry[k] = ("head", brim, w * r)
    # Hind paws planted under him.
    foot = Vector(g("feet", (0.0, -0.04, 0.0)))
    for k in ("foot_ik.L", "foot_ik.R"):
        pose.paw[k] = foot * r
        pose.paw_pitch[k] = g("toes", -0.15) * r
    eyes(pose, 1.0 - 0.3 * r - 0.4 * tug)
    # The tail braced on the ground behind him, as rub_paws's.
    droop = g("droop", 0.85)
    want = [-droop, -0.25, 0.0, 0.08]
    turned = -rear
    for i, bone in enumerate(["tail1", "tail2", "tail3", "tail4"]):
        braced = want[i] - (TAIL_REST[i] + turned)
        stood = 1.25 * [0.45, 0.25, 0.18, 0.12][i] + 0.35 * i / 3
        pose.turn(bone, X, (braced - stood) * r)
        turned += stood + (braced - stood) * r


# --- give: the beanie given back under his tree (since 20 Dec 2026, a one-shot) -----------------------------------------
# CHANGE-BRIEF.md, "the beanie given back at his tree, and then \"The End?\"" (the author: "he gives him his beanie back";
# "Yes, new clips"). give, 48 frames (2 s): up onto his haunches as straighten, both front paws up to the beanie's brim,
# then lifted up high and out ahead of him, holding it up to the camper (GIVE_LIFT), held while he takes it, his head up
# to him, then his paws down and down again onto all fours. The game carries the beanie between his paws and into the
# camper's hand (scripts/worn_beanie.gd, scripts/home_ending.gd).
P_GIVE = globals().get("P_GIVE", {})
GIVE_UP = (0.0, 0.15, 0.82, 1.0)       # rearing up, sitting, and coming back down
GIVE_BRIM = (0.06, 0.18, 0.22, 0.36)   # paws to the brim: from, there, leaving, gone
GIVE_LIFT = (0.22, 0.40, 0.66, 0.8)    # paws up high, holding it out: from, there, leaving, down
GIVE_HANDS = (0.0, -0.28, 0.95)        # where his paws hold it up, at rest (ahead is -y)


def give(u, pose):
    g = P_GIVE.get
    stance(pose)
    r = ease(u / GIVE_UP[1]) * (1.0 - ease((u - GIVE_UP[2]) / (GIVE_UP[3] - GIVE_UP[2])))
    b0, b1, b2, b3 = GIVE_BRIM
    w = ease((u - b0) / (b1 - b0)) * (1.0 - ease((u - b2) / (b3 - b2)))
    l0, l1, l2, l3 = GIVE_LIFT
    lift = ease((u - l0) / (l1 - l0)) * (1.0 - ease((u - l2) / (l3 - l2)))
    rear = g("rear", 1.1) * r
    pose.turn("pelvis", X, -rear)                      # up on his haunches
    pose.pelvis = Vector(g("seat", (0.0, -0.02, -0.17))) * r
    pose.turn("spine", X, g("spine", -0.06) * r)
    pose.turn("chest", X, g("chest", -0.04) * r)
    pose.turn("neck", X, g("neck", 0.5) * r + g("bow", 0.3) * w - g("look", 0.45) * lift)   # bowed, then up to him
    pose.turn("head", X, g("chin", 0.25) * r - g("look_up", 0.2) * lift)
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, g("ears", -0.3) * w + g("ears_up", 0.15) * lift)
    hands = Vector(g("hands", (0.0, -0.13, 0.6)))
    up = Vector(GIVE_HANDS)
    for k, sx in (("hand_ik.L", 1.0), ("hand_ik.R", -1.0)):
        at = hands.lerp(up, lift) + Vector((sx * g("apart", 0.07), 0.0, 0.0))
        pose.paw[k] = (at - PAW[k]) * r
        pose.paw_pitch[k] = g("palms", -1.3) * r
        brim = Vector((sx * BRIM[0], BRIM[1], BRIM[2]))
        pose.carry[k] = ("head", brim, w * r)
    foot = Vector(g("feet", (0.0, -0.04, 0.0)))
    for k in ("foot_ik.L", "foot_ik.R"):
        pose.paw[k] = foot * r
        pose.paw_pitch[k] = g("toes", -0.15) * r
    eyes(pose, 1.0 - 0.2 * r)
    droop = g("droop", 0.85)
    want = [-droop, -0.25, 0.0, 0.08]
    turned = -rear
    for i, bone in enumerate(["tail1", "tail2", "tail3", "tail4"]):
        braced = want[i] - (TAIL_REST[i] + turned)
        stood = 1.25 * [0.45, 0.25, 0.18, 0.12][i] + 0.35 * i / 3
        pose.turn(bone, X, (braced - stood) * r)
        turned += stood + (braced - stood) * r


# --- ride and cart_push: the car park's shopping cart, Level 2 (since 20 Dec 2026, loops) ---------------------------------
# CHANGE-BRIEF.md's revision "what the city builds, the car park's shopping cart", piece 2 (the author: "New ride clip").
# Both reared up as push is, in place: the cart and the game carry him (scripts/shopping_cart.gd, scripts/player.gd).
#
# cart_push, 12 frames (0.5 s): up on his hind legs behind the cart, his front paws planted on the middle of its basket's
# back wall (CART_WALL: they stay put, as the cart goes where he goes), leaning into it, his hind legs running under him
# (CART_RUN: a stride each, by turns), his head up and level, ears flat, tail streaming out behind off the ground. The
# game plays it as fast as he's pushing (scripts/raccoon_model.gd GAITS), so the planted hind paw keeps still on the
# ground. His tail stays off the ground, out level behind him.
P_CART = globals().get("P_CART", {})
CART_WALL = (0.0, -0.16, 0.62)        # where his front paws are on the back wall, from his origin (x, y, z)
CART_RUN = dict(stride=0.36, duty=0.5, lift=0.07, phase={"foot_ik.L": 0.0, "foot_ik.R": 0.5})


def _tail_streaming(pose, rear, want, u, wave):
    """The tail out behind him, each piece at the slope in `want` (radians from level, after the body's rear-up `rear`),
    rippling side to side by `wave`, as push's braced tail is worked out from the segments' rest slopes."""
    turned = -rear
    for i, b in enumerate(["tail1", "tail2", "tail3", "tail4"]):
        turn = want[i] - (TAIL_REST[i] + turned)
        pose.turn(b, X, turn)
        pose.turn(b, Z, -wave * math.sin(TAU * 2 * u - i * 0.9) * (i + 1) / 4)
        turned += turn


def cart_push(u, pose):
    g = P_CART.get
    step = math.cos(2 * TAU * u)                       # +1 as each hind paw lands
    side = math.sin(TAU * u)                           # the hips rolling with the steps
    rear = g("rear", 1.05)
    pose.turn("pelvis", X, -rear)                      # reared up, leaning into the cart
    pose.turn("pelvis", Y, 0.05 * side)
    pose.pelvis = Vector(g("seat", (0.0, -0.02, -0.2))) + Vector((0.0, 0.0, -0.012 * step))
    pose.turn("spine", X, g("spine", -0.02))
    pose.turn("spine", Y, -0.03 * side)
    pose.turn("chest", X, g("chest", -0.02))
    pose.turn("neck", X, g("neck", 0.55))
    pose.turn("head", X, g("chin", 0.42) + 0.02 * step)  # level, looking ahead over his paws
    pose.turn("head", Z, -0.03 * side)
    wall = Vector(g("wall", CART_WALL))
    for k, sx in (("hand_ik.L", 1.0), ("hand_ik.R", -1.0)):
        pose.paw[k] = Vector((wall.x + sx * g("apart", 0.075), wall.y, wall.z)) - PAW[k]
        pose.paw_pitch[k] = g("palms", -1.2)
    run = CART_RUN
    for k, p in run["phase"].items():
        dy, dz = gait(u + p, g("stride", run["stride"]), g("lift", run["lift"]), run["duty"])
        pose.paw[k] = Vector((0.0, g("feet_y", -0.05) + dy, dz))
        pose.paw_pitch[k] = -0.15 + (0.6 if dz > 0.0 else 0.0) * min(1.0, dz / max(run["lift"], 1e-6))
    for e in ("ear.L", "ear.R"):
        pose.turn(e, X, -0.45)                         # flat back with the effort
    eyes(pose, 0.75)
    _tail_streaming(pose, rear, [0.05, 0.12, 0.16, 0.16], u, 0.12)


# ride, 24 frames (1 s): in the cart's basket, up on his hind legs, his front paws up on its front rim (RIDE_RIM: they stay
# put), his head out over it, chin up into the wind, ears blown flat, eyes screwed up with glee, his tail streaming out
# behind, raised up like a flag so its tip clears the basket's back rim; the cart's rattle shakes him, three wobbles a second. The grin is his face's,
# if the game shows it.
P_RIDE = globals().get("P_RIDE", {})
RIDE_RIM = (0.0, -0.17, 0.63)         # where his front paws are on the front rim, from his origin (x, y, z)


def ride(u, pose):
    g = P_RIDE.get
    rattle = math.sin(3 * TAU * u)                     # three wobbles a second
    jolt = math.sin(6 * TAU * u + 0.7)
    rear = g("rear", 1.1)
    pose.turn("pelvis", X, -rear)
    pose.turn("pelvis", Y, 0.035 * rattle)
    pose.pelvis = Vector(g("seat", (0.0, -0.02, -0.19))) + Vector((0.004 * rattle, 0.0, 0.006 * jolt))
    pose.turn("spine", X, g("spine", -0.06))
    pose.turn("spine", Y, -0.025 * rattle)
    pose.turn("chest", X, g("chest", -0.06))
    pose.turn("neck", X, g("neck", 0.7))               # his head out over the rim
    pose.turn("head", X, g("chin", 0.3) - 0.02 * jolt)  # chin up into the wind
    pose.turn("head", Y, 0.05 * rattle)
    pose.turn("head", Z, 0.08 * math.sin(TAU * u))     # looking about as he goes
    rim = Vector(g("rim", RIDE_RIM))
    for k, sx in (("hand_ik.L", 1.0), ("hand_ik.R", -1.0)):
        pose.paw[k] = Vector((rim.x + sx * g("apart", 0.12), rim.y, rim.z)) - PAW[k]
        pose.paw_pitch[k] = g("grip", 0.5)             # gripping over it
    for k in ("foot_ik.L", "foot_ik.R"):
        pose.paw[k] = Vector(g("feet", (0.0, -0.04, 0.0)))
        pose.paw_pitch[k] = -0.15
    for i, e in enumerate(("ear.L", "ear.R")):
        pose.turn(e, X, -0.6 + 0.08 * math.sin(6 * TAU * u + i))   # blown flat, fluttering
    eyes(pose, 0.45)
    _tail_streaming(pose, rear, [0.85, 0.95, 0.9, 0.75], u, 0.18)


make("idle", 96, idle)
make("walk", 24, walk)
make("run", 16, run, steady=0.25)
make("sneak", 48, sneak)
make("bored", 96, bored)
make("sleep", 96, sleep)
make("climb", 24, climb)
# Since 23 Nov 2026: drag, 24 frames (1 s), two tugs; rebuilt alone by anim_drag.py.
make("drag", 24, drag)
# Since 27 Nov 2026: drag_walk, 16 frames (0.667 s), backing up with it in his jaws; rebuilt alone by
# anim_drag_walk.py.
make("drag_walk", DRAG_WALK["frames"], drag_walk)
# Since 24 Nov 2026: push, 24 frames (1 s), two shoves; rebuilt alone by anim_push.py.
make("push", 24, push)
# Since 27 Nov 2026: rummage, 48 frames (2 s), four scoops and a glance round; rebuilt alone by anim_rummage.py.
make("rummage", 48, rummage)
# Since 7 Dec 2026: tie, 24 frames (1 s), a pull with each paw and a tug in his jaws; rebuilt alone by
# anim_tie.py.
make("tie", 24, tie)
# Since 16 Dec 2026: roll, 24 frames (a whole turn head over heels, which the game seeks; never played on its own); rebuilt
# alone by anim_roll.py.
make("roll", 24, roll)
# Since 17 Dec 2026: sniff, 24 frames (1 s), and rub_paws, 30 frames (1.25 s), his arrival in the town, one-shots; rebuilt
# alone by anim_arrival.py.
make_once("sniff", 24, sniff)
make_once("rub_paws", 30, rub_paws)
# Since 20 Dec 2026: straighten, 36 frames (1.5 s), the beanie put right under his tree, a one-shot; rebuilt alone by
# anim_straighten.py.
make_once("straighten", 36, straighten)
# Since 20 Dec 2026: give, 48 frames (2 s), the beanie given back under his tree, a one-shot; rebuilt alone by
# anim_give.py.
make_once("give", 48, give)
# Since 20 Dec 2026: cart_push, 12 frames (0.5 s), and ride, 24 frames (1 s), the car park's shopping cart; rebuilt alone
# by anim_cart.py.
make("cart_push", 12, cart_push)
make("ride", 24, ride)
# The one-shots. jump (revision of 21 Nov 2026), 10 frames at 24 fps; each key's time:
#   frame 0  = 0.0 s     the push-off
#   frame 3  = 0.125 s   stretched up, snout first
#   frame 6  = 0.25 s    gathered at the top
#   frame 10 = 0.4167 s  front paws reaching down (the landing, a held jump's tick 25)
# Out of the push (r1: the bunch) fast and slowing into the stretch (0-3), as the rise slows;
# easing over the top (3-6); falling into the reach, slow then faster (6-10). jump_land: out
# of the squash, settling (0-4).
make_oneshot("jump", [(0, jump_push), (3, jump_stretch), (6, jump_gather), (10, jump_reach)],
             {0: ("QUAD", "EASE_OUT"), 3: ("SINE", "EASE_IN_OUT"), 6: ("QUAD", "EASE_IN")})
make_oneshot("jump_land", [(0, land_squash), (4, stance)], {0: ("QUAD", "EASE_OUT")})

# Leave the rig on its rest pose with no action, and park each action in the NLA so the
# exporter can find them all.
ad = rig.animation_data
ad.action = None
for t in list(ad.nla_tracks):
    ad.nla_tracks.remove(t)
for name in ("idle", "walk", "run", "sneak", "bored", "sleep", "climb", "drag", "drag_walk", "push", "rummage", "tie",
             "roll", "sniff", "rub_paws", "cart_push", "ride", "jump", "jump_land"):
    act = bpy.data.actions.get(name)
    if act:
        tr = ad.nla_tracks.new()
        tr.name = name
        tr.strips.new(name, 0, act)
        tr.mute = True
for b in PB:
    b.location = (0, 0, 0)
    b.rotation_quaternion = Quaternion()
    b.scale = (1, 1, 1)

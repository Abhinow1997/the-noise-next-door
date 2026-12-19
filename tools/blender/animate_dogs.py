"""Level 2's three dogs' clips (phase 5 of design/level2/PLAN.md, its second piece): the brief's run, bark,
sniff, sit, sleep and wake, and a stand (idle) and a walk; and for the pieces after this one, `track`, the
sausage dog's nose-to-the-ground walk along his scent, and `bark_up`, up on its hind legs with its front paws on
a trunk, barking up it (CHARACTER-SHEET.md's D8, for "Send the dogs up the wrong tree").

Claude Code wrote this on 18 Dec 2026 and runs it in a background Blender, after build_dogs.py. Nothing is
downloaded and no generative model made any of it: each clip is a function of its loop's phase u in [0, 1),
sampled every frame, as the raccoon's are (design/character/raccoon_v2/anim.py), its poses the character
sheet's (D2 asleep, chin on its paws; D3 sniffing; D4 barking, front paws planted, tail wagging; D5 running
flat out, ears flying, tongue out; D7 sitting; D8 barking up a tree). Each dog keys its own, to its build and
its character: the sausage dog scurries, the big dog lopes and is slow to wake, the tiny dog bounces and yaps.

In place, as the raccoon's: the game moves the dog, and plays a gait at the speed that keeps its planted paws
still (each gait's natural speed is printed). The legs are placed by two-bone IK worked out here, a paw on
the ground staying put while the body moves over it; the knees bend the dog's way (the elbows back, the
stifles forward). Keyed in Blender's own axes: the dog faces -Y, its left at +X, Z up.

Run from the repo root, one thread so every run is byte-identical, after build_dogs.py:

    "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup -t 1 \\
        --python-exit-code 1 --python tools/blender/animate_dogs.py

It opens assets/characters/dogs.blend, keys each dog's clips (its actions named "<Dog>_<clip>", one NLA
track per clip named for the clip, so every dog's glb has the same clip names), saves dogs.blend and writes
dog_sausage.glb, dog_big.glb and dog_tiny.glb with them. Their loop modes are in each .glb.import, with Godot's
animation optimizer off for its AnimationPlayer, as the campers' rigs have it: on, it drops keys it reckons its
neighbours give, and a planted paw slips 2 to 3 mm a frame. After `--`:
`--only sausage,big`; `--no-save` keys and measures but writes nothing. DOGS_OUT reads and writes another folder.
"""
import math
import os
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector

try:
    HERE = os.path.dirname(os.path.abspath(__file__))
except NameError:
    HERE = os.path.join(os.getcwd(), "tools", "blender")
REPO = os.path.normpath(os.path.join(HERE, "..", ".."))
OUT = os.environ.get("DOGS_OUT", os.path.join(REPO, "assets", "characters"))

TAU = math.tau
X, Y, Z = Vector((1.0, 0.0, 0.0)), Vector((0.0, 1.0, 0.0)), Vector((0.0, 0.0, 1.0))

## Each leg: its three bones, the bone it hangs from, and which way its middle joint bends (+1 back, the
## elbow; -1 forward, the stifle).
LEGS = (("fl", ("upperarm.L", "forearm.L", "hand.L"), "chest", 1.0),
        ("fr", ("upperarm.R", "forearm.R", "hand.R"), "chest", 1.0),
        ("hl", ("thigh.L", "shin.L", "foot.L"), "hips", -1.0),
        ("hr", ("thigh.R", "shin.R", "foot.R"), "hips", -1.0))
LEG_KEYS = tuple(leg[0] for leg in LEGS)
SIDE = dict(fl=1.0, fr=-1.0, hl=1.0, hr=-1.0)
FRONT = dict(fl=True, fr=True, hl=False, hr=False)
## The parts of a dog, by the name its heaviest bone starts with (the rest is its body).
PARTS = (("leg", ("upperarm", "forearm", "hand", "thigh", "shin", "foot")), ("ear", ("ear",)),
         ("head", ("head", "jaw", "eye")), ("neck", ("neck",)), ("tail", ("tail",)))
## Nose to the ground (track, sniff): how high its nose stays (m), and how far its front comes down for it.
NOSE = dict(sausage=0.03, big=0.07, tiny=0.02)
GROUND_PITCH = dict(sausage=-0.06, big=-0.45, tiny=-0.22)
## Sitting: how far its hips turn up, its rump coming down to the ground.
SIT_PITCH = dict(sausage=0.5, big=0.8, tiny=0.75)
## Waking: how far its front comes down in its stretch.
STRETCH = dict(sausage=-0.14, big=-0.3, tiny=-0.25)
## How flat a closed eye is squashed: its height kept.
SHUT = 0.08
SLEEP_LOW = 0.004                                 # its body's lowest point over the ground, asleep (as the sit's)
## The clips: each loops, but wake, which plays once, from asleep to standing.
CLIPS = ("idle", "walk", "run", "track", "sniff", "bark", "bark_up", "sit", "sleep", "wake")
ONCE = ("wake",)
## bark_up: how far up its body's turned, on its hind legs.
UP_PITCH = dict(sausage=0.8, big=0.85, tiny=0.95)
## Each dog's rig, its character, and each clip's length in frames (24 a second).
DOGS = dict(
    sausage=dict(rig="SausageRig", mesh="Sausage", name="Sausage", perk=False,
                 frames=dict(idle=96, walk=12, run=10, track=16, sniff=72, bark=24, bark_up=24, sit=96,
                             sleep=96, wake=48)),
    big=dict(rig="BigDogRig", mesh="BigDog", name="BigDog", perk=False,
             frames=dict(idle=96, walk=20, run=14, track=24, sniff=96, bark=32, bark_up=32, sit=96,
                         sleep=120, wake=64)),
    tiny=dict(rig="TinyDogRig", mesh="TinyDog", name="TinyDog", perk=True,
              frames=dict(idle=72, walk=10, run=8, track=14, sniff=60, bark=12, bark_up=12, sit=72,
                          sleep=96, wake=36)),
)


def ease(t):
    t = min(max(t, 0.0), 1.0)
    return t * t * (3.0 - 2.0 * t)


def ramp(u, a, b):
    """0 before a, 1 after b, eased between."""
    return ease((u - a) / (b - a)) if b > a else float(u >= a)


def bump(u, c, w):
    """A smooth bump, 1 at c, 0 further than w from it (u on a loop: distances wrap)."""
    d = abs(((u - c) + 0.5) % 1.0 - 0.5)
    return 0.5 + 0.5 * math.cos(math.pi * d / w) if d < w else 0.0


def env(v, attack=0.12, decay=0.55):
    """One bark's shape over its beat v in [0, 1): up fast, down slower, then still."""
    v %= 1.0
    if v < attack:
        return ease(v / attack)
    if v < attack + decay:
        return 1.0 - ease((v - attack) / decay)
    return 0.0


# --- A pose, as numbers ------------------------------------------------------------------------------------

class P:
    """One frame's pose. Lengths in metres, turns in radians about the world's axes (as anim.py's):
    lift/fwd/side move the body; pitch (nose up +), roll (its left side down +) and yaw (to its left +) turn it
    about a point `pivot` of the way from its rump (0) to its shoulders (1); arch humps its back (+) or hollows
    it, bend curves it to its left; neck and head (x nose down +, y, z to its left +); jaw open; each ear and
    tail bone's turns; each paw's offset from where it stands at rest and its tilt (toes down +); shut, its
    eyes closed (1)."""
    NUM = ("lift", "fwd", "side", "pitch", "roll", "yaw", "pivot", "arch", "bend", "jaw", "shut")

    def __init__(self, dog):
        for n in self.NUM:
            setattr(self, n, 0.0)
        self.neck = Vector()
        self.head = Vector()
        self.earL = Vector()
        self.earR = Vector()
        self.tail = [Vector() for _ in dog.tails]
        self.paw = {k: Vector() for k in LEG_KEYS}
        self.tilt = {k: 0.0 for k in LEG_KEYS}

    @staticmethod
    def mix(a, b, t):
        out = P.__new__(P)
        for n in P.NUM:
            setattr(out, n, getattr(a, n) + (getattr(b, n) - getattr(a, n)) * t)
        for n in ("neck", "head", "earL", "earR"):
            setattr(out, n, getattr(a, n).lerp(getattr(b, n), t))
        out.tail = [x.lerp(y, t) for x, y in zip(a.tail, b.tail)]
        out.paw = {k: a.paw[k].lerp(b.paw[k], t) for k in LEG_KEYS}
        out.tilt = {k: a.tilt[k] + (b.tilt[k] - a.tilt[k]) * t for k in LEG_KEYS}
        return out


# --- One dog's rig -----------------------------------------------------------------------------------------

class Dog:
    def __init__(self, key):
        self.key = key
        self.cfg = DOGS[key]
        self.ob = bpy.data.objects[self.cfg["rig"]]
        self.mesh = bpy.data.objects[self.cfg["mesh"]]
        self.PB = self.ob.pose.bones
        self.perk = self.cfg["perk"]
        bones = self.ob.data.bones
        self.rest = {b.name: b.matrix_local.copy() for b in bones}
        self.deform = [b.name for b in bones if b.use_deform]
        self.tails = sorted(b.name for b in bones if b.name.startswith("tail"))
        self.eyes = [n for n in ("eye.L", "eye.R") if n in bones]
        self.legs = {}
        for leg, (up, lo, paw), parent, bend in LEGS:
            j0, j1, j2 = (self.rest[n].translation for n in (up, lo, paw))
            toe = bones[paw].tail_local - bones[paw].head_local
            self.legs[leg] = dict(up=up, lo=lo, paw=paw, parent=parent, bend=bend,
                                  L1=(j1 - j0).length, L2=(j2 - j1).length, at=j2.copy(), toe=toe.copy())
        # Sizes it moves by: its shoulder's height, its body's length; where it pitches about.
        self.H = self.rest["upperarm.L"].translation.z
        self.rear = self.rest["hips"].translation.copy()
        self.front = self.rest["chest"].translation.copy()
        self.long = (self.front - self.rear).length
        # Which of an eye bone's own axes is up, to squash it shut along.
        self.eye_up = {}
        for e in self.eyes:
            m = self.rest[e].to_3x3()
            ups = [abs((m @ ax).z) for ax in (X, Y, Z)]
            self.eye_up[e] = ups.index(max(ups))
        for b in self.PB:
            b.rotation_mode = "QUATERNION"
        self.last = {}
        self.short = 0.0
        # Which part each vertex goes with (its heaviest bone): its legs, its head (and jaw and eyes), its
        # ears, its neck, its tail or its body.
        groups = {g.index: g.name for g in self.mesh.vertex_groups}
        def part(v):
            name = groups.get(max(v.groups, key=lambda g: g.weight).group, "") if v.groups else ""
            for k, pre in PARTS:
                if name.startswith(pre):
                    return k
            return "body"
        self.part = [part(v) for v in self.mesh.data.vertices]
        self.belly = min(v.co.z for v, k in zip(self.mesh.data.vertices, self.part) if k == "body")
        self.paw_top = max(v.co.z for v, k in zip(self.mesh.data.vertices, self.part)
                           if k == "leg" and abs(v.co.y - self.legs["fl"]["at"].y) < 0.6 * self.H
                           and v.co.z < 0.35 * self.H)
        self.fits = {}

    def lows(self):
        """The lowest point of each part, as posed now."""
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get()
        me = self.mesh.evaluated_get(dg).to_mesh()
        out = {}
        for v, k in zip(me.vertices, self.part):
            if v.co.z < out.get(k, 1e9):
                out[k] = v.co.z
        self.mesh.evaluated_get(dg).to_mesh_clear()
        return out

    def fit(self, pose_of, measure, target, lo, hi, rising=False, n=16):
        """The x in [lo, hi] at which measure(), with pose_of(x) placed, is `target`: by halving, measure()
        falling as x grows (or rising, with `rising`)."""
        for _ in range(n):
            mid = 0.5 * (lo + hi)
            self.place(pose_of(mid))
            bpy.context.view_layer.update()
            above = measure() > target
            if above != rising:
                lo = mid
            else:
                hi = mid
        return 0.5 * (lo + hi)

    # Bone helpers, as anim.py's wrot/wloc: a world turn or offset in the bone's own rest frame.
    def local(self, bone, R):
        M = self.rest[bone].to_3x3()
        return (M.inverted() @ R @ M).to_quaternion()

    def turn(self, bone, *turns):
        R = Matrix.Identity(3)
        for axis, ang in turns:
            R = Matrix.Rotation(ang, 3, axis) @ R
        self.PB[bone].rotation_quaternion = self.local(bone, R)

    def body(self, p):
        """The body's turn, and where a rest point of the body (the hips and everything on them) goes."""
        R = Matrix.Rotation(p.yaw, 3, Z) @ Matrix.Rotation(p.roll, 3, Y) @ Matrix.Rotation(-p.pitch, 3, X)
        C = self.rear.lerp(self.front, p.pivot)
        move = Vector((p.side, p.fwd, p.lift))
        return R, (lambda q: C + R @ (q - C) + move)

    def place(self, p):
        """Poses the rig from p: the body, then each leg by IK onto its paw's place."""
        PB = self.PB
        for b in PB:
            b.location = (0.0, 0.0, 0.0)
            b.rotation_quaternion = Quaternion()
            b.scale = (1.0, 1.0, 1.0)
        R, moved = self.body(p)
        H = self.rest["hips"].translation
        PB["hips"].rotation_quaternion = self.local("hips", R)
        PB["hips"].location = self.rest["hips"].to_3x3().inverted() @ (moved(H) - H)
        self.turn("spine", (X, 0.6 * p.arch), (Z, 0.6 * p.bend))
        self.turn("chest", (X, 0.4 * p.arch), (Z, 0.4 * p.bend))
        self.turn("neck", (X, p.neck.x), (Y, p.neck.y), (Z, p.neck.z))
        self.turn("head", (X, p.head.x), (Y, p.head.y), (Z, p.head.z))
        self.turn("jaw", (X, p.jaw))
        self.turn("ear.L", (X, p.earL.x), (Y, p.earL.y), (Z, p.earL.z))
        self.turn("ear.R", (X, p.earR.x), (Y, p.earR.y), (Z, p.earR.z))
        for name, t in zip(self.tails, p.tail):
            self.turn(name, (X, t.x), (Z, t.z))
        for e in self.eyes:
            s = [1.0, 1.0, 1.0]
            s[self.eye_up[e]] = 1.0 - (1.0 - SHUT) * min(max(p.shut, 0.0), 1.0)
            PB[e].scale = s
        bpy.context.view_layer.update()
        for leg in LEG_KEYS:
            gap = self.solve(leg, self.legs[leg]["at"] + p.paw[leg], p.tilt[leg])
            if p.paw[leg].z <= 0.01 * self.H + self.lifted(leg, p.tilt[leg]):
                self.short = max(self.short, gap)

    def solve(self, leg, target, tilt):
        """Two-bone IK: the upper and lower bones turned so the paw's joint is on `target`, the middle joint
        bending its way in the plane of the parent's turn; the paw kept at its rest turn, tilted by `tilt`."""
        L = self.legs[leg]
        PB, rest = self.PB, self.rest
        Mp, Mu, Ml, Mw = (rest[L[n]] for n in ("parent", "up", "lo", "paw"))
        Pp = PB[L["parent"]].matrix
        Cu = Pp @ Mp.inverted() @ Mu
        J = Cu.translation
        L1, L2 = L["L1"], L["L2"]
        D = target - J
        d = D.length
        e = D / d
        dc = min(max(d, abs(L1 - L2) + 1e-4), L1 + L2 - 1e-6)
        a = (L1 * L1 - L2 * L2 + dc * dc) / (2.0 * dc)
        h = math.sqrt(max(L1 * L1 - a * a, 0.0))
        bend = (Pp.to_3x3() @ Mp.to_3x3().inverted()) @ Vector((0.0, L["bend"], 0.0))
        side = bend - e * bend.dot(e)
        side = side.normalized() if side.length > 1e-9 else Vector((0.0, L["bend"], 0.0))
        K = J + e * a + side * h
        Cu3 = Cu.to_3x3().normalized()
        Q1 = (Cu3 @ Y).rotation_difference(K - J).to_matrix()
        PB[L["up"]].rotation_quaternion = (Cu3.inverted() @ Q1 @ Cu3).to_quaternion()
        Pu = Matrix.Translation(J) @ (Q1 @ Cu3).to_4x4()
        Cl = Pu @ Mu.inverted() @ Ml
        Cl3 = Cl.to_3x3().normalized()
        end = J + e * dc
        Q2 = (Cl3 @ Y).rotation_difference(end - Cl.translation).to_matrix()
        PB[L["lo"]].rotation_quaternion = (Cl3.inverted() @ Q2 @ Cl3).to_quaternion()
        Pl = Matrix.Translation(Cl.translation) @ (Q2 @ Cl3).to_4x4()
        Cw3 = (Pl @ Ml.inverted() @ Mw).to_3x3().normalized()
        Rw = Matrix.Rotation(tilt, 3, X) @ Mw.to_3x3()
        PB[L["paw"]].rotation_quaternion = (Cw3.inverted() @ Rw).to_quaternion()
        return d - (L1 + L2)

    def lifted(self, leg, tilt):
        """How far its paw's joint rises, the paw tilted toes down by `tilt` about it, its toes staying put."""
        v = self.legs[leg]["toe"]
        return v.z - (Matrix.Rotation(tilt, 3, X) @ v).z

    def keyframe(self, frame):
        for b in self.deform:
            pb = self.PB[b]
            q = pb.rotation_quaternion.copy()
            if b in self.last and self.last[b].dot(q) < 0.0:
                q.negate()                      # the same turn, kept on the side nearest the last frame's
            pb.rotation_quaternion = q
            self.last[b] = q
            pb.keyframe_insert("rotation_quaternion", frame=frame)
        self.PB["hips"].keyframe_insert("location", frame=frame)
        for e in self.eyes:
            self.PB[e].keyframe_insert("scale", frame=frame)

    # Pose-making helpers.
    def ears(self, p, back=0.0, out=0.0, lb=0.0, rb=0.0, twist=0.0):
        """Both ears: back (swung back, or for pricked ears laid back), out (away from the head)."""
        s = -1.0 if self.perk else 1.0
        p.earL = Vector((s * (back + lb), -s * out, twist))
        p.earR = Vector((s * (back + rb), s * out, -twist))

    def wag(self, p, lift=0.0, amp=0.0, ph=0.0, curl=0.0):
        """The tail: `lift` up, wagged `amp` side to side at phase ph, each bone a beat behind the one before."""
        n = len(self.tails)
        weights = (0.6, 0.4) if n == 2 else (0.45, 0.33, 0.22)
        for i in range(n):
            p.tail[i] = Vector((lift * weights[i] + (curl * i / (n - 1) if n > 1 else 0.0), 0.0,
                                amp * weights[i] * 1.6 * math.sin(ph - 0.8 * i)))

    def step(self, p, leg, ph, travel, duty, lift, tuck, roll=0.25):
        """One leg's step at its phase: planted and moving back (rolling onto its toes at the end), then
        lifted, its paw tucked, and swung forward. travel: how far the paw goes back while it's down."""
        ph %= 1.0
        H = self.H
        if ph < duty:
            t = ph / duty
            r = max(0.0, (t - 0.75) / 0.25)
            p.tilt[leg] = roll * r
            p.paw[leg] = Vector((0.0, -travel / 2 + travel * t, self.lifted(leg, p.tilt[leg])))
            return True
        s = (ph - duty) / (1.0 - duty)
        reach = 1.0 - (1.0 - s) ** 2.0 if FRONT[leg] else ease(s)
        settle = 1.0 if s < 0.75 else (1.0 - s) / 0.25
        rolled = roll * max(0.0, 1.0 - s / 0.3)    # the stance's toe roll, eased out over the swing's start
        p.paw[leg] = Vector((0.0, travel / 2 - travel * reach,
                             lift * math.sin(math.pi * s) + self.lifted(leg, rolled)))
        p.tilt[leg] = rolled + tuck * math.sin(math.pi * min(s * 1.3, 1.0)) * settle
        return False

    def trunk_y(self):
        """Where bark_up's trunk stands (its face, y): ahead of its shoulders up on its hind legs, by a little
        over half the reach of its front legs."""
        p = P(self)
        p.pivot = 0.0
        p.pitch = UP_PITCH[self.key]
        p.lift = -0.05 * self.H
        R, moved = self.body(p)
        shoulder = moved(self.rest["upperarm.L"].translation)
        return shoulder.y - 0.6 * (self.legs["fl"]["L1"] + self.legs["fl"]["L2"])

    def nose(self):
        """Where its nose is: the head bone's tip."""
        return (self.ob.matrix_world @ self.PB["head"].tail)


# --- Poses fitted to each dog's own shape ----------------------------------------------------------------

def ground_pose(d, s):
    """Its nose to the ground: its front a little down, its neck and head bent `s` of the way."""
    p = P(d)
    p.pivot = 0.0
    p.pitch = GROUND_PITCH[d.key]
    p.lift = -0.05 * d.H
    p.neck.x = 0.62 * s
    p.head.x = 0.42 * s
    for leg in ("fl", "fr"):
        p.paw[leg] = Vector((0.0, -0.08 * d.H, 0.0))
    return p


def sleep_pose(d, s, drop=None):
    """Lying down, its belly on the ground, its front legs out ahead, its hind legs folded beside it; its
    neck and head bent `s` of the way down to its paws. drop: how far its body is let down (its fitted
    sleep_drop if not given)."""
    p = P(d)
    H = d.H
    p.pivot = 0.5
    p.lift = -(d.fits.get("sleep_drop", d.belly) if drop is None else drop)
    p.pitch = -0.03
    p.roll = 0.08
    for leg in ("fl", "fr"):
        p.paw[leg] = Vector((-0.1 * H * SIDE[leg], -0.8 * (d.legs[leg]["L1"] + d.legs[leg]["L2"]), 0.0))
        p.tilt[leg] = -0.15
    for leg in ("hl", "hr"):
        p.paw[leg] = Vector((0.4 * H * SIDE[leg], -0.3 * H, 0.0))
    p.neck.x = 0.55 * s
    p.head.x = 0.35 * s
    p.shut = 1.0
    if d.perk:
        d.ears(p, back=0.5)
    else:
        d.ears(p, back=0.1, out=0.6)               # spread on the ground
    for i in range(len(p.tail)):
        p.tail[i] = Vector((-0.3 if i == 0 else -0.1, 0.0, 0.9 if i == 0 else 0.6))   # round its left side
    return p


def sit_pose(d, lift, arch):
    """Sitting: its hips turned up and its rump on the ground (`lift`), its back curving forward (`arch`) so
    its shoulders stand over its straight front legs; its head level."""
    p = P(d)
    H = d.H
    p.pivot = 0.0
    p.pitch = SIT_PITCH[d.key]
    p.lift = lift
    p.arch = arch
    for leg in ("hl", "hr"):
        p.paw[leg] = Vector((0.1 * H * SIDE[leg], -0.22 * H, 0.0))
    for leg in ("fl", "fr"):
        p.paw[leg] = Vector((0.0, 0.04 * H, 0.0))
    up = p.pitch - arch
    p.neck.x = 0.45 * up
    p.head.x = 0.35 * up
    return p


def prepare(d):
    """Fits each fitted pose's numbers to the dog."""
    f = d.fits
    f["nose"] = d.fit(lambda s: ground_pose(d, s), lambda: d.nose().z, NOSE[d.key], 0.0, 1.25)
    f["sleep_drop"] = d.fit(lambda x: sleep_pose(d, 1.0, x), lambda: d.lows()["body"], SLEEP_LOW, 0.0,
                            d.belly + 0.1 * d.H)
    f["chin"] = d.fit(lambda s: sleep_pose(d, s), lambda: d.lows()["head"], 0.75 * d.paw_top, -0.4, 1.4)
    shoulder = lambda: d.PB["upperarm.L"].head.z
    f["sit_lift"] = d.fit(lambda x: sit_pose(d, x, 0.0), lambda: d.lows()["body"], 0.004, -0.8 * d.H, 0.2 * d.H,
                          rising=True)
    f["sit_arch"] = d.fit(lambda a: sit_pose(d, f["sit_lift"], a), shoulder, 0.97 * d.H, 0.0, 1.6 * SIT_PITCH[d.key])
    d.place(ground_pose(d, f["nose"]))
    nose = d.nose().z
    print("  fitted: nose down %.2f (nose %.3f m), chin %.2f, sit lift %.3f m and arch %.2f; belly %.3f m, "
          "dropped %.3f m asleep; paws %.3f m high" % (f["nose"], nose, f["chin"], f["sit_lift"], f["sit_arch"],
                                                      d.belly, f["sleep_drop"], d.paw_top))
    d.short = 0.0


# --- The clips -------------------------------------------------------------------------------------------
# Each takes the dog and u in [0, 1) and returns a P. Frequencies are whole numbers a loop, so u = 1 is u = 0.

def stand(d, u=0.0):
    return P(d)


def idle(d, u):
    """Standing, panting a little, looking about, its tail wagging slowly; its weight shifting; a blink and
    an ear flick (D1)."""
    p = P(d)
    big, tiny = d.key == "big", d.key == "tiny"
    look = math.sin(TAU * u) * 0.35 + math.sin(TAU * 2 * u + 1.0) * 0.1
    p.neck.z = 0.4 * look
    p.head.z = 0.6 * look
    p.head.y = 0.12 * math.sin(TAU * u + 0.5) * (1.6 if tiny else 1.0)      # a curious tilt
    pants = 6 if big else (12 if tiny else 8)
    p.jaw = 0.10 + 0.06 * (0.5 - 0.5 * math.cos(TAU * pants * u))
    p.lift = -0.02 * d.H + 0.006 * d.H * math.sin(TAU * pants * u)
    p.side = 0.02 * d.H * math.sin(TAU * u)
    p.roll = -0.02 * math.sin(TAU * u)
    d.wag(p, lift=0.15 if not tiny else 0.0, amp=0.3 if not big else 0.22, ph=TAU * (4 if not tiny else 6) * u)
    d.ears(p, back=-0.05, lb=0.45 * bump(u, 0.62, 0.03))
    p.shut = bump(u, 0.3, 0.025)
    return p


def trot(d, u, travel, duty, lifts, bob, pace=1.0):
    """The legs and body of a trot: diagonal pairs, the hind paw a touch ahead of its front partner."""
    p = P(d)
    H = d.H
    for leg, ph in (("fl", 0.0), ("hr", 0.02), ("fr", 0.5), ("hl", 0.52)):
        d.step(p, leg, u + ph, travel * H, duty, lifts[0 if FRONT[leg] else 1] * H, 1.3 if FRONT[leg] else 0.5)
    rise = math.cos(2 * TAU * (u - 0.05))
    hip = math.cos(TAU * (u - 0.3))
    p.lift = -0.14 * H + bob * H * rise
    p.roll = 0.03 * hip
    p.bend = 0.04 * hip
    p.pivot = 0.5
    return p, rise, hip


def walk(d, u):
    """A trot, its head carried up, its tail wagging twice a stride, its ears bouncing."""
    big, tiny = d.key == "big", d.key == "tiny"
    p, rise, hip = trot(d, u, travel=(0.75 if big else (0.65 if tiny else 0.7)), duty=0.6,
                        lifts=(0.32, 0.26) if not tiny else (0.4, 0.32), bob=(0.025 if big else 0.035))
    p.neck.x = -0.06 - 0.03 * rise
    p.head.x = 0.03 * math.cos(2 * TAU * (u - 0.15)) * (2.0 if big else 1.0)     # the big dog's heavy nod
    p.neck.z = 0.04 * hip
    p.jaw = 0.12 if not big else 0.22
    d.wag(p, lift=0.2 if not tiny else 0.05, amp=0.35, ph=TAU * 2 * u)
    d.ears(p, back=0.12 * math.cos(2 * TAU * (u - 0.2)) * (0.3 if d.perk else 1.0),
           out=0.05 + 0.05 * math.cos(2 * TAU * (u - 0.25)))
    return p


def run(d, u):
    """Flat out (D5): a gallop, the hind paws landing together and pushing it into the reach of its front ones;
    its back bunching and stretching, its ears flying, its tongue out, its tail going. The sausage dog
    scurries, its long back barely bending; the big dog lopes; the tiny dog bounces, all four paws together."""
    p = P(d)
    H = d.H
    key = d.key
    if key == "tiny":
        phases, duty, travel, lifts, arch, high = (("hl", 0.0), ("hr", 0.04), ("fl", 0.44), ("fr", 0.48)), 0.30, \
            0.9, (0.55, 0.5), 0.35, 0.06
    elif key == "big":
        phases, duty, travel, lifts, arch, high = (("hl", 0.0), ("hr", 0.08), ("fr", 0.44), ("fl", 0.53)), 0.38, \
            0.85, (0.42, 0.3), 0.28, 0.03
    else:
        phases, duty, travel, lifts, arch, high = (("hl", 0.0), ("hr", 0.1), ("fr", 0.46), ("fl", 0.56)), 0.40, \
            0.9, (0.5, 0.42), 0.12, 0.03
    for leg, ph in phases:
        d.step(p, leg, u + ph, travel * H, duty, lifts[0 if FRONT[leg] else 1] * H, 1.8 if FRONT[leg] else 0.8,
               roll=0.45)
    gather = math.cos(TAU * (u - 0.96))                # +1 bunched as the hind paws land
    rise = math.cos(2 * TAU * (u - 0.40))              # up with no paw down, down mid-support
    nose_up = math.cos(TAU * (u - 0.9))
    p.pivot = 0.5
    p.lift = -0.18 * H + high * H * rise
    p.fwd = -0.03 * H * gather
    p.arch = arch * gather
    p.pitch = 0.06 * nose_up
    p.neck.x = 0.10 - 0.08 * gather - 0.05 * nose_up
    p.head.x = -0.05 + 0.03 * gather
    p.jaw = 0.38 if key != "tiny" else 0.3              # the tongue out
    flap = math.sin(TAU * (u - 0.1))
    if d.perk:
        d.ears(p, back=0.7 + 0.1 * flap)
    else:
        d.ears(p, back=1.0 + 0.35 * flap, out=0.25 + 0.15 * flap)
    if key == "big":
        d.wag(p, lift=-0.15, amp=0.2, ph=TAU * u)
    elif key == "tiny":
        d.wag(p, lift=0.0, amp=0.25, ph=TAU * 2 * u)
    else:
        d.wag(p, lift=0.35, amp=0.45, ph=TAU * 2 * u)
    return p


def track(d, u):
    """Nose to the ground at a trot, along a scent (the sausage dog's way): its head low and sweeping, its
    nose twitching, its tail up and going."""
    big = d.key == "big"
    p, rise, hip = trot(d, u, travel=0.6 if not big else 0.45, duty=0.62, lifts=(0.24, 0.2), bob=0.02)
    g = ground_pose(d, d.fits["nose"])
    p.pitch, p.pivot = g.pitch, g.pivot
    p.lift += g.lift + 0.12 * d.H
    p.neck = g.neck.copy()
    p.head = g.head.copy()
    p.head.x += 0.05 * math.sin(TAU * 8 * u)
    p.head.z = 0.25 * math.sin(TAU * u)
    p.neck.z = 0.15 * math.sin(TAU * u)
    p.jaw = 0.0
    d.wag(p, lift=0.45 if d.key == "sausage" else 0.2, amp=0.3, ph=TAU * 2 * u)
    d.ears(p, back=0.6 if d.perk else -0.25, out=0.1)
    return p


def sniff(d, u):
    """Standing, sniffing (D3): first the air, its head up and turning, its ears pricked, sniff, sniff; then
    the ground, its nose down and sweeping; then up again."""
    a = P(d)
    a.neck.x = -0.25
    a.head.x = -0.35 + 0.05 * math.sin(TAU * 18 * u)
    a.head.z = 0.35 * math.sin(TAU * 2 * u)
    a.neck.z = 0.12 * math.sin(TAU * 2 * u)
    d.ears(a, back=-0.15, out=-0.05)
    d.wag(a, lift=0.25, amp=0.15, ph=TAU * 3 * u)
    b = ground_pose(d, d.fits["nose"])
    b.head.x += 0.05 * math.sin(TAU * 18 * u)
    b.head.z = 0.3 * math.sin(TAU * u)
    d.ears(b, back=0.6 if d.perk else -0.2, out=0.05)
    d.wag(b, lift=0.35, amp=0.25, ph=TAU * 3 * u)
    return P.mix(a, b, ramp(u, 0.38, 0.5) - ramp(u, 0.88, 1.0))


def barking(d, u, n, attack=0.12, decay=0.5):
    """The strength of the bark at u, n barks a loop."""
    return env(u * n, attack, decay)


def bark(d, u):
    """Barking (D4): its front paws planted wide, its front low, each bark throwing its head up and its jaw
    wide, its body rocking back with it; its tail wagging hard. The tiny dog yaps, its front paws hopping
    off the ground with each one; the big dog's is one slow, deep woof."""
    p = P(d)
    H = d.H
    key = d.key
    n = dict(sausage=2, big=1, tiny=2)[key]
    b = barking(d, u, n, attack=0.1 if key != "big" else 0.16, decay=0.5)
    for leg in ("fl", "fr"):
        p.paw[leg] = Vector((0.12 * H * SIDE[leg], -0.12 * H, 0.0))
    p.pivot = 0.0
    p.pitch = -0.07 + 0.08 * b
    p.lift = -0.09 * H + 0.02 * H * b
    p.fwd = 0.04 * H * b
    p.arch = -0.04 * b
    p.neck.x = 0.12 - 0.22 * b
    p.head.x = 0.05 - 0.25 * b
    p.jaw = 0.08 + (0.75 if key == "big" else 0.6) * b
    if key == "tiny":
        for leg in ("fl", "fr"):
            p.paw[leg].z += 0.3 * H * b
        p.lift += 0.08 * H * b
    if d.perk:
        d.ears(p, back=-0.1 + 0.3 * b)
    else:
        d.ears(p, back=0.15 + 0.35 * b, out=0.1 + 0.15 * b)
    d.wag(p, lift=0.35 if key != "big" else 0.2, amp=0.45, ph=TAU * dict(sausage=4, big=3, tiny=3)[key] * u)
    return p


def bark_up(d, u):
    """Up on its hind legs, its front paws on a tree's trunk, barking up it (D8, "barking up the wrong tree"):
    the trunk's face `TRUNK` of its height ahead of its shoulders as it stands. Its hind paws shuffle."""
    p = P(d)
    H = d.H
    key = d.key
    n = dict(sausage=2, big=1, tiny=2)[key]
    b = barking(d, u, n, attack=0.1 if key != "big" else 0.16, decay=0.5)
    p.pivot = 0.0
    p.pitch = UP_PITCH[key]
    p.lift = -0.05 * H
    p.fwd = 0.0
    p.arch = -0.1
    R, moved = d.body(p)
    for leg in ("fl", "fr"):
        shoulder = moved(d.rest[d.legs[leg]["up"]].translation)
        reach = d.legs[leg]["L1"] + d.legs[leg]["L2"]
        spot = Vector((shoulder.x, d.trunk_y(), shoulder.z - 0.35 * reach))
        p.paw[leg] = spot - d.legs[leg]["at"]
        p.paw[leg].z += 0.03 * H * b
        p.tilt[leg] = -1.1
    shuffle = math.sin(TAU * n * u)
    p.paw["hl"] = Vector((0.0, -0.1 * H, 0.06 * H * max(0.0, shuffle)))
    p.paw["hr"] = Vector((0.0, -0.1 * H, 0.06 * H * max(0.0, -shuffle)))
    p.neck.x = -0.15 - 0.15 * b
    p.head.x = -0.25 - 0.2 * b
    p.jaw = 0.1 + (0.7 if key == "big" else 0.6) * b
    if d.perk:
        d.ears(p, back=0.1 + 0.3 * b)
    else:
        d.ears(p, back=0.6 + 0.3 * b, out=0.15)
    d.wag(p, lift=-0.4, amp=0.5, ph=TAU * 4 * u)
    return p


def sit(d, u):
    """Sitting (D7): its rump down by its hind paws, its front legs straight, panting happily, looking about,
    its tail sweeping the ground."""
    H = d.H
    key = d.key
    p = sit_pose(d, d.fits["sit_lift"], d.fits["sit_arch"])
    look = math.sin(TAU * u) * 0.3 + math.sin(TAU * 3 * u) * 0.06
    p.neck.z = 0.4 * look
    p.head.z = 0.6 * look
    pants = dict(sausage=8, big=6, tiny=9)[key]
    p.jaw = 0.2 + 0.1 * (0.5 - 0.5 * math.cos(TAU * pants * u))
    p.lift += 0.005 * H * math.sin(TAU * pants * u)
    d.wag(p, lift=-0.25 if key != "tiny" else 0.0, amp=0.4, ph=TAU * 3 * u)
    d.ears(p, back=-0.05, rb=0.4 * bump(u, 0.7, 0.03))
    p.shut = bump(u, 0.45, 0.025)
    return p


def sleep(d, u):
    """Asleep (D2): lying down, its chin on its front paws, its hind legs folded beside it, its tail round
    it; breathing slowly; one ear twitching in a dream."""
    H = d.H
    p = sleep_pose(d, d.fits["chin"])
    breath = math.sin(TAU * 2 * u)
    p.lift += 0.008 * H * (breath + 1.0)
    p.arch = 0.02 * breath
    p.earL.x += 0.35 * bump(u, 0.6, 0.025) * (-1.0 if d.perk else 1.0)
    return p


def wake(d, u):
    """Waking (one-shot, from asleep to standing): its head up and its eyes open; its front pushed up; up into a
    long stretch, its front low and its rump high, with a yawn; and up onto all fours, its tail going."""
    s0 = sleep(d, 0.0)
    a = sleep(d, 0.0)                    # head up, eyes open
    a.neck.x, a.head.x, a.head.z, a.shut = 0.1, 0.0, 0.0, 0.2
    d.ears(a, back=-0.1)
    b = P.mix(a, stand(d), 0.0)           # front pushed up, rump still down
    b.pivot = 0.0
    b.pitch = 0.9 * math.asin(min(d.fits["sleep_drop"] / d.long, 0.9))   # its shoulders back up where they stand
    b.lift = a.lift
    for leg in ("fl", "fr"):
        b.paw[leg] = Vector((0.0, -0.1 * d.H, 0.0))
        b.tilt[leg] = 0.0
    b.neck.x, b.head.x, b.shut = -0.1, -0.05, 0.0
    c = P(d)                              # the stretch: front low and forward, rump up, a yawn
    c.pivot = 0.0
    c.pitch = STRETCH[d.key]
    c.lift = -0.08 * d.H
    for leg in ("fl", "fr"):
        c.paw[leg] = Vector((0.0, -0.55 * (d.legs[leg]["L1"] + d.legs[leg]["L2"]), 0.0))
        c.tilt[leg] = -0.2
    c.neck.x, c.head.x = -0.35, -0.2
    c.jaw = 0.95
    c.shut = 0.75
    d.wag(c, lift=0.4, amp=0.0)
    d.ears(c, back=0.3)
    e = idle(d, 0.0)
    f = P.mix(e, stand(d), 0.0)
    d.wag(f, lift=0.2, amp=0.35, ph=0.0)
    keys = ((0.0, s0), (0.16, a), (0.36, b), (0.62, c), (0.8, f), (1.0, e))
    for (u0, p0), (u1, p1) in zip(keys, keys[1:]):
        if u <= u1:
            t = ease((u - u0) / (u1 - u0))
            p = P.mix(p0, p1, t)
            if u0 >= 0.8:                 # the tail starts going as it stands, easing into idle's own
                w = P.mix(p, p, 0.0)
                d.wag(w, lift=0.2, amp=0.35 * (1.0 - t), ph=TAU * 3 * (u - 0.8) / 0.2)
                p.tail = [x.lerp(y, t) for x, y in zip(w.tail, e.tail)]
            return p
    return e


FUNCS = dict(idle=idle, walk=walk, run=run, track=track, sniff=sniff, bark=bark, bark_up=bark_up, sit=sit,
             sleep=sleep, wake=wake)


# --- Keying, measuring and writing ------------------------------------------------------------------------

def action_of(d, clip):
    name = "%s_%s" % (d.cfg["name"], clip)
    act = bpy.data.actions.get(name)
    if act:
        bpy.data.actions.remove(act)
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    return act


def make(d, clip):
    """Keys one clip, sampled every frame; prints how low it goes and whether every paw reached."""
    frames = d.cfg["frames"][clip]
    act = action_of(d, clip)
    d.ob.animation_data_create()
    d.ob.animation_data.action = act
    d.last = {}
    d.short = 0.0
    lows = dict(leg=1e9, body=1e9, head=1e9, ear=1e9, neck=1e9, tail=1e9)
    worst = (1e9, -1)
    nose_low = 1e9
    for f in range(frames + 1):
        p = FUNCS[clip](d, f / frames)
        d.place(p)
        d.keyframe(f)
        for k, z in d.lows().items():
            lows[k] = min(lows[k], z)
            if z < worst[0]:
                worst = (z, f, k)
        nose_low = min(nose_low, d.nose().z)
    act.use_frame_range = True
    act.frame_start, act.frame_end = 0, frames
    act.use_cyclic = clip not in ONCE
    print("  %-8s %3d f: lowest legs %.3f body %.3f head %.3f ear %.3f neck %.3f tail %.3f (worst at %d, %s); "
          "nose %.3f; short %.1f mm" % (clip, frames, lows["leg"], lows["body"], lows["head"], lows["ear"],
                                         lows["neck"], lows["tail"], worst[1], worst[2], nose_low,
                                         1000 * max(d.short, 0.0)))
    return act


def gait_speed(d, clip):
    """How fast a gait goes over the ground at its own rate, its planted paws still: m/s."""
    frames = d.cfg["frames"][clip]
    p0 = FUNCS[clip](d, 0.0)
    for f in range(1, frames):
        p1 = FUNCS[clip](d, f / frames)
        dy = p1.paw["hl"].y - p0.paw["hl"].y
        if p0.paw["hl"].z == 0.0 and p1.paw["hl"].z == 0.0 and dy > 0:
            return dy * 24.0
        p0 = p1
    return 0.0


def export(d):
    ob = d.ob
    ad = ob.animation_data or ob.animation_data_create()
    ad.action = None
    for t in list(ad.nla_tracks):
        ad.nla_tracks.remove(t)
    for clip in CLIPS:
        act = bpy.data.actions["%s_%s" % (d.cfg["name"], clip)]
        track = ad.nla_tracks.new()
        track.name = clip
        track.strips.new(clip, 0, act)
        track.mute = True
    for b in ob.pose.bones:
        b.location = (0.0, 0.0, 0.0)
        b.rotation_quaternion = Quaternion()
        b.scale = (1.0, 1.0, 1.0)
    bpy.context.scene.frame_set(0)
    for o in bpy.context.scene.objects:
        o.select_set(o in (ob, d.mesh))
    bpy.context.view_layer.objects.active = ob
    path = os.path.join(OUT, "dog_%s.glb" % d.key)
    options = dict(filepath=path, export_format="GLB", use_selection=True, export_def_bones=True,
                   export_yup=True, export_apply=False, export_materials="EXPORT", export_extras=False,
                   export_skins=True, export_morph=False, export_lights=False, export_cameras=False,
                   export_animations=True, export_animation_mode="NLA_TRACKS", export_force_sampling=True,
                   export_frame_step=1, export_optimize_animation_size=False, export_anim_single_armature=True,
                   export_reset_pose_bones=True, export_current_frame=False)
    known = bpy.ops.export_scene.gltf.get_rna_type().properties.keys()
    bpy.ops.export_scene.gltf(**{k: v for k, v in options.items() if k in known})
    print("exported", path)


def main(argv):
    only = list(DOGS)
    save = True
    for i, a in enumerate(argv):
        if a == "--only":
            only = argv[i + 1].split(",")
        elif a == "--no-save":
            save = False
    bpy.ops.wm.open_mainfile(filepath=os.path.join(OUT, "dogs.blend"))
    bpy.context.scene.render.fps = 24
    for key in DOGS:
        ob = bpy.data.objects[DOGS[key]["rig"]]
        if ob.animation_data:
            ob.animation_data.action = None
            for t in list(ob.animation_data.nla_tracks):
                ob.animation_data.nla_tracks.remove(t)
    for act in list(bpy.data.actions):
        bpy.data.actions.remove(act)
    for key in only:
        d = Dog(key)
        prepare(d)
        print("%s: shoulder %.3f m; up on its hind legs, the trunk %.3f m ahead of its middle" % (
            d.cfg["name"], d.H, -d.trunk_y()))
        for clip in CLIPS:
            make(d, clip)
        for clip in ("walk", "run", "track"):
            print("  %s goes %.2f m/s at its own rate" % (clip, gait_speed(d, clip)))
        if save:
            export(d)
    if save and only == list(DOGS):
        for key in DOGS:
            ob = bpy.data.objects[DOGS[key]["rig"]]
            for b in ob.pose.bones:
                b.location = (0.0, 0.0, 0.0)
                b.rotation_quaternion = Quaternion()
                b.scale = (1.0, 1.0, 1.0)
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "dogs.blend"), compress=False)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])

# The camper's animations, on the chubby man (TiZeta's "chubby boy", Blend Swap 66415, CC-BY 3.0; made game-ready by
# prepare_chubby.py): walk, run, bend and take_away. Asked for on 22 Oct 2026 at 01:21, when the author chose him as the
# game's camper: "ok i like how this one looks this is our camper now we will work with this as the main npc log the
# model in and work on creating the animations for this model"; the four are the ones asked for the last camper on
# 21 Oct ("this human needs to walk, run(chase), bend and take away"), with what the author chose then: "Snatch it
# back" for take away, "Look down at the raccoon" for bend.
#
# Claude Code wrote this, the same way as tools/blender/animate_human_camper.py, on his own rig (20 bones, named in
# Italian; TiZeta named the sides as seen from in front, so the _R bones are his left, +X). His walk replaces TiZeta's
# "cammina": as it came, its standing foot slid back unevenly (from 8 mm to 9 cm a frame) and neither foot quite
# reached the ground, so in the game, moving at a steady speed, he would skate. (The original is still in
# design/downloads/chubby/chubby.blend.) Every action is keyed on every frame at 25 fps from a pose worked out here:
#   - the legs are solved, not posed by hand: each shoe is placed (planted, rolling heel to toe, or swinging) and the
#     thigh and shin are turned to reach it, the knee pointing the way his toes do, so the feet don't slide;
#   - the arms are posed by angle in the walk and run, and solved to a point in the other two;
#   - the beats of bend and take_away are key poses, eased through with a monotone cubic (no overshoot);
#   - his belly sets the bend and the stoop: more knee, his knees spread round it, less lean than the last camper's.
#   walk       28 frames, looping: an easy, rolling stroll, 0.57 m steps, 1.02 m/s at 1x
#   run        16 frames, looping: the chase, leaning in with his arms pumping, 1.05 m steps, 3.28 m/s at 1x
#   bend       72 frames: hands onto his knees, peers ahead and down, tilts his head one way and the other, stands up
#   take_away  72 frames: squats, grabs with his right hand at TAKE_GRIP (the raccoon's mouth), two tugs, yanks it free
#              and rocks back on his heels, straightens up holding it at his belly in both hands, shakes his head;
#              he ends there, holding it (the game decides what comes next)
#   dance      64 frames, looping (added 23 Oct 2026 for the campsite): a step-touch over four beats, fists up, see DANCE
#   hammer     25 frames, looping (the same day): squatting, knocks a tent peg in with a mallet, see hammer_clip
#   scared, guard, shoo  (the same day, the campers' reactions to the raccoon), see react_clips
#   confused   75 frames, looping (added 10 Nov 2026): scratching his head while it looks about, see confused_clip
#              (natural since 8 Dec 2026: his body follows each look a touch, he breathes and his weight shifts)
#   look_about 75 frames, looping (added 8 Dec 2026): looking about where a noise came from, the head leading and the
#              body following, see look_about_clip
# All in place, facing -Y (+Z in Godot): the game moves him and plays walk and run at speed / their speed above.
#
# prepare_chubby.py ends by running this file (the build gives the whole .blend and .glb). On its own, it re-keys the
# four actions on the saved .blend, saves it and exports the .glb (Windows, Git Bash, from the repository's folder;
# CHUBBY_OUT, a path without an extension, works on a test copy instead):
#   "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b -t 1 --factory-startup --disable-autoexec \
#       --python-exit-code 1 --python tools/blender/animate_chubby.py

import bpy, math, os
from mathutils import Matrix, Quaternion, Vector
from mathutils.bvhtree import BVHTree

FPS = 25
TAKE_GRIP = Vector((-0.16, -0.33, 0.31))    # where he takes the item: the raccoon's mouth (rig space, metres)
X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))
# Turns are in degrees about rig axes: +X tips a bone's top forward (a limb hanging down swings back), +Y tips it to
# his left, +Z turns it to his left. He faces -Y, his left is +X.


def clamp(t, a=0.0, b=1.0):
    return a if t < a else b if t > b else t


def ease(t):
    t = clamp(t); return t * t * (3 - 2 * t)


def rot(axis, deg):
    return Matrix.Rotation(math.radians(deg), 3, axis)


def hermite(p0, p1, m0, m1, s):
    s2, s3 = s * s, s * s * s
    return (2 * s3 - 3 * s2 + 1) * p0 + (s3 - 2 * s2 + s) * m0 + (-2 * s3 + 3 * s2) * p1 + (s3 - s2) * m1


def pchip(ts, vs, t):
    """Monotone cubic through (ts[i], vs[i]): it eases into and out of every highest and lowest key and never
    overshoots, so a pose held over two keys stays still. Flat at both ends."""
    if t <= ts[0]: return vs[0]
    if t >= ts[-1]: return vs[-1]
    n = len(ts)
    h = [ts[k + 1] - ts[k] for k in range(n - 1)]
    d = [(vs[k + 1] - vs[k]) / h[k] for k in range(n - 1)]
    m = [0.0] * n
    for k in range(1, n - 1):
        if d[k - 1] * d[k] > 0:
            w1, w2 = 2 * h[k] + h[k - 1], h[k] + 2 * h[k - 1]
            m[k] = (w1 + w2) / (w1 / d[k - 1] + w2 / d[k])
    i = max(k for k in range(n - 1) if ts[k] <= t)
    s = (t - ts[i]) / h[i]
    return hermite(vs[i], vs[i + 1], m[i] * h[i], m[i + 1] * h[i], s)


class Body:
    """His rig's rest measurements, and the pose solver: a pose (a dict, see solve) becomes every bone's matrix in rig
    space, worked out here rather than by Blender, then each bone's local channels."""

    # TiZeta's _R bones are on his left (+X)
    SIDES = {"l": dict(s=1, arm="bicipite_R", fore="avambraccio_R", hand="mano_R", thigh="gamba_R", shin="polpaccio_R",
                       foot="piede_R", toes="avampiede_R"),
             "r": dict(s=-1, arm="bicipite_L", fore="avambraccio_L", hand="mano_L", thigh="gamba_L", shin="polpaccio_L",
                       foot="piede_L", toes="avampiede_L")}

    def __init__(self, rig, body):
        self.rig = rig
        self.B = rig.data.bones
        self.rest = {b.name: b.matrix_local.copy() for b in self.B}
        self.keyed = [b.name for b in self.B if b.use_deform]
        me = body.data
        names = {g.index: g.name for g in body.vertex_groups}
        def owner(v):
            return names[max(v.groups, key=lambda g: g.weight).group] if v.groups else None
        self.surface = BVHTree.FromPolygons([v.co.copy() for v in me.vertices], [tuple(p.vertices) for p in me.polygons])
        self.side = {}
        for k, sd in self.SIDES.items():
            s = sd["s"]
            low = [v.co for v in me.vertices if owner(v) in (sd["foot"], sd["toes"]) and v.co.z < 0.012]
            heel = max(low, key=lambda c: c.y).copy(); toe = min(low, key=lambda c: c.y).copy()
            heel.z = toe.z = 0.0
            fwd = toe - heel; fwd.z = 0; fwd.normalize()
            S, E, W = self.head(sd["arm"]), self.head(sd["fore"]), self.tail(sd["fore"])
            D = (W - S).normalized(); Q = (E - S) - D * (E - S).dot(D)
            arm_n = Q.normalized().cross(D).normalized()
            fb = self.tail(sd["foot"]) - self.head(sd["foot"])
            toe_out = math.degrees(math.atan2(s * fb.x, -fb.y))
            leg_q = rot(Z, s * toe_out) @ Vector((0, -1, 0))
            leg_n = leg_q.cross((self.tail(sd["shin"]) - self.head(sd["thigh"])).normalized()).normalized()
            hand = self.rest[sd["hand"]].to_3x3()
            palm_n = (Vector((-s, 0, 0)) - hand.col[1] * hand.col[1].dot(Vector((-s, 0, 0)))).normalized()
            hv = [v.co for v in me.vertices if owner(v) == sd["hand"]]
            self.side[k] = dict(sd, heel=heel, toe=toe, fwd=fwd, lat=fwd.cross(Z).normalized(), toe_out=toe_out,
                                arm_n=arm_n, arm_q=Q.normalized(), leg_q=leg_q, leg_n=leg_n,
                                palm=sum(hv, Vector()) / len(hv), palm_n=palm_n, ankle=self.tail(sd["shin"]))

    def head(self, n): return self.rest[n].translation.copy()
    def tail(self, n): return self.rest[n] @ Vector((0, self.B[n].length, 0))

    def front(self, x, z):
        """How far forward his body reaches at (x, z) at rest (the y of its front)."""
        hit = self.surface.ray_cast(Vector((x, -1.0, z)), Vector((0, 1, 0)), 3.0)[0]
        return hit.y

    def fk(self, P, n, R=None):
        """Bone n's matrix from its parent's, its local rotation being R (a rotation in rest rig axes, carried by
        the parent)."""
        b = self.B[n]
        basis = Matrix.Identity(4)
        if R is not None:
            M = self.rest[n].to_3x3()
            basis = (M.inverted() @ R @ M).to_4x4()
        if b.parent:
            return b.convert_local_to_pose(basis, b.matrix_local, parent_matrix=P[b.parent.name],
                                           parent_matrix_local=b.parent.matrix_local)
        return b.convert_local_to_pose(basis, b.matrix_local)

    def absolute(self, P, n, R):
        """Bone n where its parent puts it, but turned by R from rest regardless of how its parent has turned."""
        M = (R @ self.rest[n].to_3x3()).to_4x4(); M.translation = self.fk(P, n).translation
        return M

    def delta(self, P, n):
        """How bone n has moved from rest, as one rig-space transform."""
        return P[n] @ self.rest[n].inverted()

    @staticmethod
    def frame(pos, ydir, hinge, hinge_local):
        """A bone matrix at pos, its length along ydir and its rest hinge axis (local) turned onto hinge."""
        y = ydir.normalized()
        a = hinge - y * hinge.dot(y); a.normalize()
        al = hinge_local - Vector((0, 1, 0)) * hinge_local.y; al.normalize()
        W = Matrix((a, y, a.cross(y))).transposed()
        L = Matrix((al, Vector((0, 1, 0)), al.cross(Vector((0, 1, 0))))).transposed()
        M = (W @ L.transposed()).to_4x4(); M.translation = pos
        return M

    def ik(self, P, upper, lower, target, pole, n_rest):
        """Two-bone reach: upper's head stays, lower's tail goes to target (or as near as the bones reach), the middle
        joint bending towards pole as a true hinge. Returns how far short it fell."""
        root = self.fk(P, upper).translation
        l1, l2 = self.B[upper].length, self.B[lower].length
        D = target - root; d0 = D.length
        d = clamp(d0, abs(l1 - l2) + 1e-4, (l1 + l2) * 0.99999)
        Dn = D.normalized()
        Q = pole - Dn * pole.dot(Dn); Q.normalize()
        a = math.acos(clamp((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1))
        mid = root + l1 * (math.cos(a) * Dn + math.sin(a) * Q)
        end = root + Dn * d
        n = Q.cross(Dn).normalized()
        for b, p, q in ((upper, root, mid), (lower, mid, end)):
            P[b] = self.frame(p, q - p, n, self.rest[b].to_3x3().transposed() @ n_rest)
        return max(0.0, d0 - d)

    def foot(self, k, pitch=0.0, pivot="heel", shift=Vector()):
        """A shoe's transform from rest: tipped toes-up by pitch degrees (negative: heel up) about its heel's or toe's
        edge on the ground, then moved by shift."""
        sd = self.side[k]
        p = sd["heel"] if pivot == "heel" else sd["toe"]
        R = Matrix.Rotation(math.radians(pitch), 4, sd["lat"])
        return Matrix.Translation(shift + p) @ R @ Matrix.Translation(-p)

    def solve(self, pose):
        """pose: pel (Vector, his root moved), turns {bone: [(axis, deg)]} (local, see fk; the belly's are absolute,
        like the last camper's waist), head_world (absolute turns for the head), feet {k: transform from rest},
        knee_out (deg), arms {k: dict(target=fn(P)->(point, rotation or None), pole=Vector)} for solved arms.
        Returns (P, the worst shortfall)."""
        T = pose.get("turns", {})
        def R(n):
            M = Matrix.Identity(3)
            for axis, deg in T.get(n, []):
                M = rot(axis, deg) @ M
            return M
        P = {}
        short = 0.0
        P["root"] = Matrix.Translation(pose.get("pel", Vector())) @ self.fk(P, "root")
        P["bacino"] = self.fk(P, "bacino", R("hips"))
        hipR = self.delta(P, "bacino").to_3x3()
        feet = pose.get("feet", {})
        for k, sd in self.side.items():
            F = feet.get(k, Matrix.Identity(4))
            pole = hipR @ rot(Z, sd["s"] * pose.get("knee_out", 0.0)) @ sd["leg_q"]
            short = max(short, self.ik(P, sd["thigh"], sd["shin"], F @ sd["ankle"], pole, sd["leg_n"]))
            for n in (sd["foot"], sd["toes"]):
                P[n] = F @ self.rest[n]
        P["addome"] = self.absolute(P, "addome", R("tum"))
        P["schiena"] = self.fk(P, "schiena", R("chest"))
        P["collo"] = self.fk(P, "collo", R("neck"))
        Rw = Matrix.Identity(3)
        for axis, deg in pose.get("head_world", []):
            Rw = rot(axis, deg) @ Rw
        P["testa"] = self.absolute(P, "testa", Rw)
        arms = pose.get("arms", {})
        for k, sd in self.side.items():
            a, fo, h = sd["arm"], sd["fore"], sd["hand"]
            P[a] = self.fk(P, a, R("arm_" + k))
            P[fo] = self.fk(P, fo, R("fore_" + k))
            P[h] = self.fk(P, h, R("hand_" + k))
            if k in arms:
                point, Rh = arms[k]["target"](P)
                if Rh is None:
                    Rh = self.delta(P, h).to_3x3()
                wrist = point - Rh @ (sd["palm"] - self.head(h))
                short = max(short, self.ik(P, a, fo, wrist, arms[k]["pole"], sd["arm_n"]))
                M = (Rh @ self.rest[h].to_3x3()).to_4x4()
                M.translation = P[fo] @ Vector((0, self.B[fo].length, 0))
                P[h] = M
        return P, short

    def channels(self, P):
        """Every keyed bone's local (location, rotation) for the matrices in P."""
        out = {}
        for n in self.keyed:
            b = self.B[n]
            if b.parent:
                L = b.convert_local_to_pose(P[n], b.matrix_local, parent_matrix=P[b.parent.name],
                                            parent_matrix_local=b.parent.matrix_local, invert=True)
            else:
                L = b.convert_local_to_pose(P[n], b.matrix_local, invert=True)
            out[n] = (L.to_translation(), L.to_quaternion().normalized())
        return out


# --- the walk and the run: each shoe's path over a step cycle -------------------------------------------------------
def gait_foot(body, k, p, g):
    """Where shoe k is at leg phase p (0 = the heel touching down) for the gait g. On the ground (p < duty) the shoe
    goes back at the body's speed, first rolling flat about its heel, then flat, then tipping onto its toe; in the air
    it swings forward, lifting, and comes round to land heel first."""
    stride, duty = g["stride"], g["duty"]
    back = Vector((0, 1, 0))                               # a planted foot goes straight back under him
    d0 = g["d0"]
    def on_ground(q):
        dist = d0 + stride * q
        if q < g["flat"]:
            return body.foot(k, g["strike"] * (1 - ease(q / g["flat"])), "heel", back * dist)
        if q < g["heel_off"]:
            return body.foot(k, 0.0, "heel", back * dist)
        f = (q - g["heel_off"]) / (duty - g["heel_off"])
        return body.foot(k, g["off"] * (f * f * (3 - 2 * f) * 0.5 + f * 0.5), "toe", back * dist)
    p %= 1.0
    if p < duty:
        return on_ground(p)
    s = (p - duty) / (1 - duty)
    sd = body.side[k]
    mid = (sd["heel"] + sd["toe"]) / 2
    A, Bm = on_ground(duty - 1e-4), body.foot(k, g["strike"], "heel", back * d0)
    a, b = A @ mid, Bm @ mid
    span = 1 - duty
    vy = stride * span                                     # the planted speed, in this swing's time
    y = hermite(a.dot(back), b.dot(back), vy, vy, s)
    z = a.z + (b.z - a.z) * ease(s) + g["lift"] * math.sin(math.pi * s ** g["lift_early"])
    spin = 0.5 * g["off"] / (duty - g["heel_off"])         # how fast it was tipping as it left the ground
    pitch = hermite(g["off"], g["strike"], spin * span, 0.0, s)
    side = mid - back * mid.dot(back); side.z = 0
    c = side + back * y + Vector((0, 0, z))
    Rm = Matrix.Rotation(math.radians(pitch), 4, sd["lat"])
    return Matrix.Translation(c) @ Rm @ Matrix.Translation(-mid)


def cycle_pose(body, u, g):
    """One frame of a looping gait at cycle phase u; his left heel lands at u = 0, his right at u = 0.5. A gait with
    `natural` set is keyed by natural_pose (7 Dec 2026) instead; this, as it was, keys any other."""
    if g.get("natural"):
        return natural_pose(body, u, g)
    c, s2 = math.cos(math.tau * u), math.sin(math.tau * u)
    pose = dict(turns={}, feet={}, arms={})
    t = pose["turns"]
    def turn(n, axis, deg): t.setdefault(n, []).append((axis, deg))
    pose["feet"]["l"] = gait_foot(body, "l", u, g)
    pose["feet"]["r"] = gait_foot(body, "r", u + 0.5, g)
    bob = g["bob"] * math.cos(2 * math.tau * (u - g["bob_low"]) + math.pi)    # low at bob_low and bob_low + 0.5
    pose["pel"] = Vector((g["sway"] * math.sin(math.tau * (u - g["sway_lag"])), 0.0, g["drop"] + bob))
    turn("hips", Z, -g["yaw"] * c)                          # the leg going forward takes its hip forward
    turn("hips", Y, -g["list"] * s2)                        # the hip over the swinging leg dips
    turn("hips", X, g["tilt"])
    turn("tum", X, g["lean"] + g["lean_bob"] * math.cos(2 * math.tau * (u - g["bob_low"])))
    turn("tum", Z, g["twist"] * c)                          # shoulders against the hips
    turn("tum", Y, g["list"] * g["roll"] * s2)              # his body rolls over the standing leg
    turn("chest", X, g["chest"])
    turn("chest", Z, g["twist"] * 0.6 * c)
    turn("neck", X, -0.3 * g["lean"])
    pose["head_world"] = [(Z, 0.0), (X, g["look"])]         # the head steady, looking where he's going
    for k, sd in body.side.items():
        s = sd["s"]
        ph = u + (0.0 if k == "l" else 0.5)                 # this arm comes forward with the other leg
        fwd = math.cos(math.tau * (ph - 0.5 - g["arm_lag"]))       # +1 at full forward
        sw = g["arm_bias"] - g["arm_swing"] * fwd
        turn("arm_" + k, Z, -s * g["arm_in"])
        turn("arm_" + k, Y, -s * g["arm_out"])               # out from his sides, round his belly
        turn("arm_" + k, X, sw)
        # the elbow bends about the hinge of TiZeta's resting arm, which is turned about 22 degrees towards the body:
        # bent far, as in the run, that carries the forearm across him and into his belly and hips. hinge_flat (0 to
        # 1) turns the hinge back square to his sides, so the forearm comes up straight ahead instead
        hinge = sd["arm_n"]
        if g.get("hinge_flat"):
            hinge = hinge.lerp(Vector((-1, 0, 0)), g["hinge_flat"]).normalized()
        turn("fore_" + k, hinge,
             g["elbow"] + g["elbow_fwd"] * max(0.0, fwd) + g["elbow_back"] * max(0.0, -fwd))
        lag = math.cos(math.tau * (ph - 0.5 - g["arm_lag"] - 0.08))
        turn("hand_" + k, sd["arm_n"], g["wrist"] * lag)
    return pose


# his legs (hip to ankle) are 0.88 of the last camper's: the steps and the bounce are his size
WALK = dict(frames=28, stride=1.14, duty=0.60, flat=0.11, heel_off=0.40, strike=14.0, off=-30.0,
            d0=-0.31, lift=0.040, lift_early=0.8,
            bob=0.016, bob_low=0.04, drop=-0.020, sway=0.030, sway_lag=0.02,
            yaw=5.0, list=4.5, roll=0.7, tilt=2.0, lean=2.0, lean_bob=0.6, twist=4.0, chest=0.0, look=3.0,
            arm_swing=17.0, arm_bias=-1.0, arm_lag=0.05, arm_in=2.0, arm_out=8.0,
            elbow=12.0, elbow_fwd=10.0, elbow_back=0.0, wrist=3.0)
RUN = dict(frames=16, stride=2.10, duty=0.36, flat=0.06, heel_off=0.20, strike=9.0, off=-38.0,
           d0=-0.30, lift=0.17, lift_early=0.65,
           bob=0.026, bob_low=0.14, drop=-0.050, sway=0.020, sway_lag=0.10,
           yaw=8.0, list=3.5, roll=0.5, tilt=5.0, lean=14.0, lean_bob=1.5, twist=8.0, chest=2.0, look=0.0,
           arm_swing=42.0, arm_bias=-4.0, arm_lag=0.03, arm_in=10.0, arm_out=14.0,
           elbow=80.0, elbow_fwd=8.0, elbow_back=-15.0, wrist=4.0, hinge_flat=1.0)
WALK_BEFORE, RUN_BEFORE = WALK, RUN               # as keyed till 7 Dec 2026 (cycle_pose), kept to compare
# (23 Oct 2026, 20:20, the author: "while running the arms are goin inside the humans": his hands went 17 cm into his belly
# and hips. With the elbow square to his sides, and his arms 2 degrees further out, they clear him.)


# --- the natural gait (7 Dec 2026) ------------------------------------------------------------------------------------
# Asked for on 7 Dec 2026, the author: "For the human npcs the animations can u make them natural the way they walk feels
# every box like". Measured on the walk keyed above (all three figures' walks come out alike): his knee came down 22
# degrees bent and only straightened late in the step; as the foot left the ground his thigh went back, forward and back
# again (a hitch at every toe-off); the foot hardly tipped up as it pushed off, the shin doing all the bending; the
# elbows were still for half of every swing, and his head never moved at all. A gait with `natural` set is keyed by
# natural_pose instead, from the timing of the joints in people's walking (and jogging), fitted to his own legs:
#   - his pelvis rides on the leg he stands on: on every frame it's as high as puts that knee on its curve (knee_ic as
#     the heel comes down, giving to knee_load under his weight, straightening to knee_mid), so the bob comes out of his
#     legs rather than a sine;
#   - the foot behind him tips up onto its toes as far as its knee's curve says (to knee_off as the toes leave), so the
#     push-off and the knee agree;
#   - in the air each leg swings by its angles: the thigh forward, a little past where it lands and back (reach), the
#     knee folding to knee_swing just after the toes leave and opening out before the heel lands, the ankle flexing up
#     to clear the toes, so the foot leaves and lands with no hitch;
#   - his arms swing with the elbows bending and opening all the way (elbow_amp), the forearm and the hand following a
#     beat behind (fore_lag, hand_lag), a little across him going forward (arm_cross); his chest turns and rolls a beat
#     after his hips (upper_lag); his head nods a little with his steps (nod) and turns a little with his shoulders
#     (head_follow).
# The rest of a gait's numbers (the stride, the duty, the sway, the hips' turns, the lean, the arms' swing) mean what
# they mean above. Its arms are keyed as cycle_pose keys them when the new numbers are left out: carry's hold, and with
# it present's hands and the cake's place (cake_points), come out as before.
NATURAL_GRID = 192          # samples over a cycle for his pelvis's height


def _curve(keys, t):
    """A cubic Hermite curve through keys [(t, value, slope per unit t)], flat beyond its ends."""
    if t <= keys[0][0]:
        return keys[0][1]
    for (t0, v0, m0), (t1, v1, m1) in zip(keys, keys[1:]):
        if t <= t1:
            h = t1 - t0
            return hermite(v0, v1, m0 * h, m1 * h, (t - t0) / h)
    return keys[-1][1]


def _rising(f, lo, hi, n=50):
    """Where f, rising over [lo, hi], crosses zero (the nearer end if it doesn't)."""
    if f(lo) >= 0:
        return lo
    if f(hi) <= 0:
        return hi
    for _ in range(n):
        mid = (lo + hi) / 2
        if f(mid) < 0:
            lo = mid
        else:
            hi = mid
    return (lo + hi) / 2


class NaturalGait:
    """A natural gait's pelvis and feet over the cycle (see above), worked out once for his legs. Leg phase p is 0 as
    that heel lands; his left leg's p is the cycle's u, his right's u + 0.5."""

    def __init__(self, body, g):
        self.b, self.g = body, g
        self.duty, self.ho = g["duty"], g["heel_off"]
        self.hip = {k: body.head(sd["thigh"]) for k, sd in body.side.items()}    # thighs hang from root: they only move with it
        self.l1 = {k: body.B[sd["thigh"]].length for k, sd in body.side.items()}
        self.l2 = {k: body.B[sd["shin"]].length for k, sd in body.side.items()}
        self.walk = self.duty > 0.5                       # a walk has both feet down at each hand-over; a run, neither
        self.rise = {}                                    # a walk's heel lift (degrees, negative) as the other heel lands
        # The smoothing below moves his pelvis a little at the heel's landing, so the knee lands a few degrees off
        # knee_ic (straight on the girl's legs, 8 on the chubby man's): its key is moved by what it missed, till it lands
        # at knee_ic on every figure.
        self.ic = g["knee_ic"]
        for _ in range(4):
            self.K = {k: self._knee_keys(k) for k in body.side}
            self.H = self._heights()
            miss = self.angles("l", 0.0, 0.0, self.stance_foot("l", 0.0, 0.0))[1] - g["knee_ic"]
            if abs(miss) < 0.3:
                break
            self.ic -= miss
        self.swing = {k: self._swing_keys(k) for k in body.side}

    def _heights(self):
        """His root's height over the cycle, on NATURAL_GRID samples: from the leg he stands on, smoothly through the
        air in a run, lightly smoothed over the hand-overs."""
        g = self.g
        n = NATURAL_GRID
        raw = [self._height(i / n) for i in range(n)]
        if not self.walk:                                 # in the air: from leaving the ground to landing, smoothly
            for i in range(n):
                if raw[i] is None and raw[i - 1] is not None:
                    j = i
                    while raw[j % n] is None:
                        j += 1
                    a, b_ = (i - 1) % n, j % n
                    sa = (raw[a] - raw[a - 1]) * n
                    sb = (raw[(b_ + 1) % n] - raw[b_]) * n
                    span = (j - i + 1) / n
                    for m in range(i, j):
                        raw[m % n] = hermite(raw[a], raw[b_], sa * span, sb * span, (m - i + 1) / (j - i + 1))
        sigma = g.get("smooth", 0.012) * n                 # a light smoothing over the hand-overs
        w = [math.exp(-0.5 * (d / sigma) ** 2) for d in range(-int(3 * sigma) - 1, int(3 * sigma) + 2)]
        r = len(w) // 2
        return [sum(w[d + r] * raw[(i + d) % n] for d in range(-r, r + 1)) / sum(w) for i in range(n)]

    # -- the pelvis ----------------------------------------------------------------------------------------------------
    def pelvis(self, u, z):
        """Where his root goes at phase u, with z for its height; and the turns of his hips."""
        g = self.g
        pel = Vector((g["sway"] * math.sin(math.tau * (u - g["sway_lag"])),
                      -g.get("surge", 0.0) * math.sin(2 * math.tau * (u - g.get("surge_at", 0.0))), z))
        tilt = g["tilt"] + g.get("tilt_bob", 0.0) * math.cos(2 * math.tau * (u - g.get("bob_low", 0.0)))
        turns = [(Z, -g["yaw"] * math.cos(math.tau * u)),                         # the leg going forward takes its hip
                 (Y, -g["list"] * math.sin(math.tau * (u - g.get("list_lag", 0.0)))),  # the swinging leg's hip dips
                 (X, tilt)]
        return pel, turns

    def height(self, u):
        """His root's height at phase u (periodic cubic through the samples)."""
        n = NATURAL_GRID
        x = (u % 1.0) * n
        i = int(math.floor(x)); t = x - i
        p0, p1, p2, p3 = (self.H[(i + d) % n] for d in (-1, 0, 1, 2))
        return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3)

    def hip_at(self, k, u, z):
        return self.hip[k] + self.pelvis(u, z)[0]

    # -- a leg's angles from where its hip and ankle are ----------------------------------------------------------------
    def knee(self, k, h, a):
        """The knee's bend (degrees, 0 straight) that puts the ankle at a from the hip at h; below 0 out of reach."""
        l1, l2 = self.l1[k], self.l2[k]
        d = (a - h).length
        if d >= l1 + l2:
            return -math.degrees((d - l1 - l2) / (l1 + l2)) * 10
        return 180.0 - math.degrees(math.acos(clamp((l1 * l1 + l2 * l2 - d * d) / (2 * l1 * l2), -1, 1)))

    def thigh(self, k, h, a):
        """The thigh's angle from straight down (degrees, + forward) with its knee forward of the line hip to ankle."""
        l1, l2 = self.l1[k], self.l2[k]
        D = a - h
        d = D.length
        line = math.degrees(math.atan2(-D.y, -D.z))
        return line + math.degrees(math.acos(clamp((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1)))

    # -- a foot on the ground --------------------------------------------------------------------------------------------
    def planted(self, k, p, pitch=0.0):
        """The shoe at leg phase p in stance: going back at his speed, rolling down off its heel, flat, then tipped up
        onto its toes by pitch (degrees, negative) once its heel lifts."""
        g = self.g
        back = Vector((0, 1, 0)) * (g["d0"] + g["stride"] * p)
        if p < g["flat"]:
            t = p / g["flat"]
            return self.b.foot(k, g["strike"] * (1 - t) ** 2, "heel", back)
        if p < self.ho:
            return self.b.foot(k, 0.0, "heel", back)
        return self.b.foot(k, pitch, "toe", back)

    def _knee_keys(self, k):
        """The knee's curve over the stance (leg phase 0 to duty), as _curve keys. In a walk the knee is knee_50 bent as
        the other heel lands (p = 0.5), and the heel is as far up then (self.rise) as keeps his pelvis's height the same
        from either leg; if no heel lift up to 30 degrees does, the knee bends as far as it takes instead."""
        g = self.g
        keys = [(0.0, self.ic, g["knee_ic_rate"]), (g["knee_load_at"], g["knee_load"], 0.0)]
        if not self.walk:
            return keys + [(self.duty, g["knee_off"], g["knee_off_rate"])]
        other = "r" if k == "l" else "l"
        u = 0.5 if k == "l" else 0.0                     # when this leg is at p = 0.5, the other heel landing
        land = self._stand_height(other, u, 0.0, self.ic)
        mid = (g["knee_mid_at"], g["knee_mid"], 0.0)
        K50 = g["knee_50"]
        def high(q):                                      # the root from this leg, its heel q degrees up, over the landing's
            return self._stand_height(k, u, 0.5, K50, -q) - land
        if high(0.0) >= 0 or high(30.0) <= 0:
            q = 0.0 if high(0.0) >= 0 else 30.0
            K50 = _rising(lambda K: land - self._stand_height(k, u, 0.5, K, -q), -5.0, 60.0)
        else:
            q = _rising(high, 0.0, 30.0)
        self.rise[k] = -q
        # bending on into the push-off, as fast as it can without first straightening below knee_mid (a monotone cubic)
        rate = min((g["knee_off"] - K50) / (self.duty - 0.5) * 0.85,
                   2.7 * max(K50 - g["knee_mid"], 0.0) / (0.5 - g["knee_mid_at"]))
        return keys + [mid, (0.5, K50, rate), (self.duty, g["knee_off"], g["knee_off_rate"])]

    def knee_target(self, k, p):
        return _curve(self.K[k], p)

    def _stand_height(self, k, u, p, K, pitch=None):
        """The root's height at phase u that bends leg k's knee to K, its shoe at leg phase p (tipped up by pitch, or as
        planted gives it)."""
        a = self.planted(k, p, 0.0 if pitch is None else pitch) @ self.b.side[k]["ankle"]
        return _rising(lambda z: K - self.knee(k, self.hip_at(k, u, z), a), -0.4, 0.2)

    def _height(self, u):
        """The root's height from the leg he stands on at phase u (None in the air)."""
        g = self.g
        legs = {"l": u % 1.0, "r": (u + 0.5) % 1.0}
        for k, p in legs.items():
            if p < self.ho:
                return self._stand_height(k, u, p, self.knee_target(k, p))
        for k, p in legs.items():
            if p < self.duty and (not self.walk or p < 0.5):
                f = (p - self.ho) / ((0.5 if self.walk else self.duty) - self.ho)
                rise = self.rise[k] if self.walk else g["off"]
                return self._stand_height(k, u, p, self.knee_target(k, p), rise * f * f)
        return None

    def toes_pitch(self, k, u, p):
        """How far the shoe tips up onto its toes (degrees, negative) at leg phase p, the root as high as it is at u:
        as far as puts the knee on its curve."""
        z = self.height(u)
        h = self.hip_at(k, u, z)
        K = self.knee_target(k, p)
        side = self.b.side[k]
        return -_rising(lambda q: self.knee(k, h, self.planted(k, p, -q) @ side["ankle"]) - K, 0.0, 85.0)

    def stance_foot(self, k, u, p):
        if p < self.ho:
            return self.planted(k, p)
        return self.planted(k, p, self.toes_pitch(k, u, p))

    def angles(self, k, u, p, F):
        """The leg's thigh, knee and shoe pitch (degrees) with its shoe at F."""
        h = self.hip_at(k, u, self.height(u))
        a = F @ self.b.side[k]["ankle"]
        sd = self.b.side[k]
        toe, heel = F @ sd["toe"], F @ sd["heel"]
        f = toe - heel
        pitch = math.degrees(math.atan2(f.z, math.hypot(f.x, f.y)))
        return self.thigh(k, h, a), self.knee(k, h, a), pitch, a

    # -- a foot in the air -------------------------------------------------------------------------------------------------
    def _swing_keys(self, k):
        """The leg's angles as its toes leave the ground and as its heel lands, with their rates (per unit of the
        swing), and its curves through the swing."""
        g, duty = self.g, self.duty
        off = 0.0 if k == "l" else 0.5                    # leg phase p comes at cycle phase p - off
        def at(p):
            u = (p - off) % 1.0
            F = self.stance_foot(k, u, p % 1.0)
            th, kn, pi, a = self.angles(k, u, p % 1.0, F)
            return th, kn, pi - (th - kn), a
        e = 0.004
        span = 1.0 - duty
        t0, k0, a0, A0 = at(duty - 1e-5)
        t0b, k0b, a0b, _ = at(duty - e)
        t1, k1, a1, A1 = at(1.0)
        r0 = [(x - y) / e * span for x, y in ((t0, t0b), (k0, k0b), (a0, a0b))]
        # landing, the thigh coming back as it goes on doing once the heel's down (over the first few frames of the
        # stance, not the instant the shoe starts to roll), never forward
        t1b = at(1.0 + 0.04)[0]
        back = min(0.0, (t1b - t1) / 0.04 * span)
        sw = dict(
            thigh=[(0.0, t0, r0[0]), (g["reach_at"], t1 + g["reach"], 0.0), (1.0, t1, back)],
            knee=[(0.0, k0, r0[1]), (g["knee_swing_at"], g["knee_swing"], 0.0), (1.0, k1, 0.0)],
            ankle=[(0.0, a0, r0[2]), (g["ankle_up_at"], g["ankle_up"], 0.0), (1.0, a1, 0.0)],
            x=(A0.x, A1.x))
        return sw

    def swing_foot(self, k, u, p):
        sw = self.swing[k]
        s = (p - self.duty) / (1.0 - self.duty)
        th, kn, an = (_curve(sw[n], s) for n in ("thigh", "knee", "ankle"))
        kn = max(kn, 0.5)
        h = self.hip_at(k, u, self.height(u))
        l1, l2 = self.l1[k], self.l2[k]
        rt, rs = math.radians(th), math.radians(th - kn)
        A = Vector((sw["x"][0] + (sw["x"][1] - sw["x"][0]) * ease(s),
                    h.y - (l1 * math.sin(rt) + l2 * math.sin(rs)),
                    h.z - (l1 * math.cos(rt) + l2 * math.cos(rs))))
        sd = self.b.side[k]
        R = Matrix.Rotation(math.radians((th - kn) + an), 4, sd["lat"])
        return Matrix.Translation(A) @ R @ Matrix.Translation(-sd["ankle"])

    def foot(self, k, u):
        p = (u + (0.0 if k == "l" else 0.5)) % 1.0
        return self.stance_foot(k, u, p) if p < self.duty else self.swing_foot(k, u, p)


_NATURAL = {}
_NATURAL_ARMS = ("arm_swing", "arm_bias", "arm_lag", "arm_in", "arm_out", "arm_cross", "elbow", "elbow_fwd",
                 "elbow_back", "elbow_amp", "fore_lag", "hand_lag", "wrist", "hinge_flat", "twist", "chest", "look",
                 "lean", "lean_bob", "roll", "nod", "nod_lag", "head_follow", "upper_lag", "frames")


def natural_gait(body, g):
    """The NaturalGait for g on his legs, worked out once (the arms' and the body's numbers don't change it)."""
    key = (id(body),) + tuple(sorted((n, repr(v)) for n, v in g.items() if n not in _NATURAL_ARMS))
    if key not in _NATURAL:
        _NATURAL[key] = NaturalGait(body, g)
    return _NATURAL[key]


def natural_pose(body, u, g):
    """One frame of a natural gait at cycle phase u (see above)."""
    gait = natural_gait(body, g)
    pose = dict(turns={}, feet={}, arms={})
    t = pose["turns"]
    def turn(n, axis, deg): t.setdefault(n, []).append((axis, deg))
    pel, hips = gait.pelvis(u, gait.height(u))
    pose["pel"] = pel
    for axis, deg in hips:
        turn("hips", axis, deg)
    for k in body.side:
        pose["feet"][k] = gait.foot(k, u)
    up = u - g.get("upper_lag", 0.0)                       # his chest a beat behind his hips
    c, s2 = math.cos(math.tau * up), math.sin(math.tau * up)
    turn("tum", X, g["lean"] + g["lean_bob"] * math.cos(2 * math.tau * (u - g["bob_low"])))
    turn("tum", Z, g["twist"] * c)                          # shoulders against the hips
    turn("tum", Y, g["list"] * g["roll"] * s2)              # his body rolls over the standing leg
    turn("chest", X, g["chest"])
    turn("chest", Z, g["twist"] * 0.6 * c)
    turn("neck", X, -0.3 * g["lean"])
    nod = g.get("nod", 0.0) * math.cos(2 * math.tau * (u - g["bob_low"] - g.get("nod_lag", 0.0)))
    pose["head_world"] = [(Z, g.get("head_follow", 0.0) * 1.6 * g["twist"] * c), (X, g["look"] + nod)]
    for k, sd in body.side.items():
        s = sd["s"]
        ph = u + (0.0 if k == "l" else 0.5)                 # this arm comes forward with the other leg
        fwd = math.cos(math.tau * (ph - 0.5 - g["arm_lag"]))       # +1 at full forward
        sw = g["arm_bias"] - g["arm_swing"] * fwd
        turn("arm_" + k, Z, -s * g["arm_in"])
        turn("arm_" + k, Y, -s * g["arm_out"] + s * g.get("arm_cross", 0.0) * fwd)
        turn("arm_" + k, X, sw)
        hinge = sd["arm_n"]
        if g.get("hinge_flat"):
            hinge = hinge.lerp(Vector((-1, 0, 0)), g["hinge_flat"]).normalized()
        fore = math.cos(math.tau * (ph - 0.5 - g["arm_lag"] - g.get("fore_lag", 0.0)))
        turn("fore_" + k, hinge,
             g["elbow"] + g["elbow_fwd"] * max(0.0, fwd) + g["elbow_back"] * max(0.0, -fwd) + g.get("elbow_amp", 0.0) * fore)
        lag = math.cos(math.tau * (ph - 0.5 - g["arm_lag"] - g.get("hand_lag", 0.08)))
        turn("hand_" + k, sd["arm_n"], g["wrist"] * lag)
    return pose


# The natural numbers each figure's walk and run start from (leg phase p: 0 as the heel lands, `duty` as the toes
# leave; swing phase s: 0 as the toes leave, 1 as the heel lands). From people's walking: the knee about 4 degrees bent
# as the heel lands, 15 under the weight at an eighth of the step, nearly straight again by 0.38, 38 as the toes leave
# and 60 at its most, 0.3 into the swing; the heel lifting from about a third of the step (the knee behind 10 degrees
# bent as the other heel lands, knee_50, the heel as far up then as his legs need), so his pelvis goes on down
# into the next heel's landing (lifting it at 0.40, as the old walk did, his pelvis sank and rose again just before
# it, and the landing heel dipped 2 mm into the ground); the thigh furthest forward at 0.62 of the swing, then back a
# little to land. Jogging: the knee 18 as the foot lands, 40 under the weight, 22 as the toes leave and 95 in the
# swing, the ankle flexing up as the foot comes through under him (ankle_up_at), so the toes clear the ground there.
NATURAL_WALK = dict(natural=True, knee_ic=4.0, knee_ic_rate=160.0, knee_load=15.0, knee_load_at=0.13,
                    knee_mid=5.0, knee_mid_at=0.38, knee_off=38.0, knee_off_rate=260.0, heel_off=0.34, knee_50=10.0,
                    reach=3.5, reach_at=0.62, knee_swing=60.0, knee_swing_at=0.30, ankle_up=6.0, ankle_up_at=0.45,
                    flat=0.10, smooth=0.008, surge=0.005, surge_at=0.03, list_lag=-0.10, tilt_bob=1.0, bob_low=0.08,
                    upper_lag=0.03, nod=1.5, nod_lag=0.04, head_follow=0.3,
                    arm_cross=3.0, elbow_amp=10.0, elbow_fwd=0.0, elbow_back=0.0, fore_lag=0.06, hand_lag=0.12)
NATURAL_RUN = dict(natural=True, knee_ic=18.0, knee_ic_rate=250.0, knee_load=40.0, knee_load_at=0.15,
                   knee_off=22.0, knee_off_rate=-60.0, reach=8.0, reach_at=0.75, knee_swing=95.0, knee_swing_at=0.45,
                   ankle_up=9.0, ankle_up_at=0.62, smooth=0.010, surge=0.004, surge_at=0.05, list_lag=-0.05,
                   tilt_bob=1.5, upper_lag=0.03, nod=2.0, nod_lag=0.03, head_follow=0.25, arm_cross=4.0,
                   fore_lag=0.04, hand_lag=0.10)


def natural_report(body, g, name, log=print):
    """The natural gait's joints over its cycle, to check it against people's: the left knee, thigh and shoe, the
    root's height, and the lowest the toes come in the air."""
    gait = natural_gait(body, g)
    n = g["frames"]
    rows = []
    for f in range(n):
        u = f / n
        F = gait.foot("l", u)
        th, kn, pi, _ = gait.angles("l", u, u, F)
        rows.append("%d:%.0f/%.0f/%.0f" % (f, kn, th, pi))
    clear = 1.0                                           # in the air: just past the toes leaving to just before the heel lands
    sd = body.side["l"]
    for i in range(200):
        s = 0.05 + 0.93 * i / 199
        u = gait.duty + s * (1.0 - gait.duty)
        F = gait.foot("l", u)
        clear = min(clear, (F @ sd["toe"]).z, (F @ sd["heel"]).z)
    H = [gait.height(i / 100) for i in range(100)]
    rise = "; heel %.1f degrees up as the other lands" % -gait.rise["l"] if gait.walk else ""
    log("natural %s: knee/thigh/shoe by frame %s; root %.3f..%.3f m; toes and heel clear the ground by %.1f mm in the air%s" % (
        name, " ".join(rows), min(H), max(H), clear * 1000, rise))


# His walk and run, natural (7 Dec 2026): his own steps, sway and arms as above with the natural numbers; his belly still
# keeps his arms out round it (arm_out), and gives a little more under his weight (knee_load).
WALK = dict(WALK_BEFORE, **NATURAL_WALK)
WALK.update(knee_load=16.0, strike=15.0, arm_swing=19.0, arm_bias=-3.0, elbow=20.0, elbow_amp=10.0, wrist=5.0)
RUN = dict(RUN_BEFORE, **NATURAL_RUN)


# --- bend and take_away: key poses ---------------------------------------------------------------------------------
class Keys:
    """Key poses at frames: each key lists only what changes, everything else carrying on from the key before.
    Numbers (and Vectors) are eased through with pchip; hand places are resolved on each frame first (see
    keyed_pose)."""

    def __init__(self, first, keys):
        self.frames, self.vals = [], []
        cur = dict(first)
        for f, change in keys:
            cur = dict(cur); cur.update(change)
            self.frames.append(f); self.vals.append(cur)

    def get(self, name, f):
        vs = [v[name] for v in self.vals]
        if isinstance(vs[0], Vector):
            return Vector([pchip(self.frames, [v[i] for v in vs], f) for i in range(3)])
        return pchip(self.frames, vs, f)

    def each(self, name):
        return [v[name] for v in self.vals]


REST = dict(pel=Vector(), hips_p=0.0, hips_r=0.0, hips_y=0.0, tum_p=0.0, tum_r=0.0, tum_y=0.0, chest_p=0.0,
            neck_p=0.0, head_p=0.0, head_r=0.0, head_y=0.0, knee_out=0.0, l_toe=0.0, r_toe=0.0,
            l_ik=0.0, r_ik=0.0, l_pole_w=0.0, r_pole_w=0.0, l_sw=0.0, r_sw=0.0, l_el=0.0, r_el=0.0,
            l_at=("fk",), r_at=("fk",), l_out=0.0, r_out=0.0, l_lift=0.0, r_lift=0.0, l_twist=0.0, r_twist=0.0,
            l_pole=Vector(), r_pole=Vector())
# (l_out and r_out raise an arm out to the side, l_twist and r_twist turn it outward about itself (negative) or
# inward, l_lift and r_lift a foot off the ground: added on 23 Oct 2026 for
# the campers' reactions; at 0, as every earlier clip has them, they change nothing. l_pole and r_pole, added on 10 Nov
# 2026 for confused, are added to where a solved arm's elbow points (rig space); at zero, the same.)
# a hand's place: ("fk",) as the arm hangs; (bone, rest point, (finger dir, palm dir)): the rest-pose point and the
# way the hand faces, both carried by that bone; ("world", point, (finger dir, palm dir)): fixed in the rig's space


def hand_rot(body, k, fingers, palm):
    """The hand's turn from rest that points its fingers along `fingers` with its palm facing `palm`."""
    sd = body.side[k]
    M = body.rest[sd["hand"]].to_3x3()
    y0, n0 = M.col[1].normalized(), sd["palm_n"]
    A = Matrix((n0, y0, n0.cross(y0))).transposed()
    y1 = fingers.normalized(); n1 = palm - y1 * palm.dot(y1); n1.normalize()
    Bm = Matrix((n1, y1, n1.cross(y1))).transposed()
    return Bm @ A.transposed()


def resolve(body, P, k, at):
    """A hand place (see REST) on this frame: (point, hand rotation from rest or None for the arm's own)."""
    sd = body.side[k]
    if at[0] == "fk":
        D = body.delta(P, sd["hand"])
        return D @ sd["palm"], D.to_3x3()
    _, pt, (fing, palm) = at
    Rh = hand_rot(body, k, fing, palm)
    if at[0] == "world":
        return Vector(pt), Rh
    D = body.delta(P, at[0])
    return D @ Vector(pt), D.to_3x3() @ Rh


def keyed_pose(body, keys, f):
    """One frame of a key-posed clip."""
    g = lambda n: keys.get(n, f)
    pose = dict(turns={}, feet={}, arms={})
    t = pose["turns"]
    def turn(n, axis, deg):
        if deg: t.setdefault(n, []).append((axis, deg))
    pose["pel"] = g("pel")
    turn("hips", Z, g("hips_y")); turn("hips", Y, g("hips_r")); turn("hips", X, g("hips_p"))
    turn("tum", Z, g("tum_y")); turn("tum", Y, g("tum_r")); turn("tum", X, g("tum_p"))
    turn("chest", X, g("chest_p")); turn("neck", X, g("neck_p"))
    # chest_y and neck_y (8 Dec 2026, for look_about and the natural confused) turn the chest and the neck about the
    # vertical as well; only clips whose keys name them have them, so every earlier clip is keyed exactly as before.
    if "chest_y" in keys.vals[0]:
        turn("chest", Z, g("chest_y"))
    if "neck_y" in keys.vals[0]:
        turn("neck", Z, g("neck_y"))
    pose["head_world"] = [(Y, g("head_r")), (X, g("head_p")), (Z, g("head_y"))]
    pose["knee_out"] = g("knee_out")
    # l_fy and r_fy (23 Nov 2026, for the camper's trip and get_up) move a shoe forward or back along the ground as
    # well; only clips whose keys name them have them, so every earlier clip is keyed exactly as before.
    fy = "l_fy" in keys.vals[0]
    for k, sd in body.side.items():
        pose["feet"][k] = body.foot(k, g(k + "_toe"), "heel", Vector((0, g(k + "_fy") if fy else 0, g(k + "_lift"))))
        turn("arm_" + k, Z, -sd["s"] * g(k + "_twist"))
        turn("arm_" + k, Y, -sd["s"] * g(k + "_out"))
        turn("arm_" + k, X, g(k + "_sw"))
        turn("fore_" + k, sd["arm_n"], g(k + "_el"))
        w, pw = g(k + "_ik"), g(k + "_pole_w")
        if w <= 0 and not any(a[0] != "fk" for a in keys.each(k + "_at")):
            continue
        def target(P, k=k, w=w):
            pts = [resolve(body, P, k, at) for at in keys.each(k + "_at")]
            point = Vector([pchip(keys.frames, [p[0][i] for p in pts], f) for i in range(3)])
            q = [p[1].to_quaternion() for p in pts]
            for i in range(1, len(q)):
                if q[i].dot(q[i - 1]) < 0: q[i].negate()
            qv = Quaternion([pchip(keys.frames, [x[i] for x in q], f) for i in range(4)]).normalized()
            fk_pt, fk_R = resolve(body, P, k, ("fk",))
            return fk_pt.lerp(point, w), fk_R.to_quaternion().slerp(qv, w).to_matrix()
        # the elbow: as it hangs at rest (back), swung out and back by pole_w for the reaching poses
        pole = (sd["arm_q"] * (1 - pw) + Vector((sd["s"] * 0.75, 0.55, 0.25)) * pw + g(k + "_pole")).normalized()
        pose["arms"][k] = dict(target=target, pole=pole)
    return pose


def clips(body):
    """bend and take_away for his shape: the hand places are measured on him (the front of his knees, his belly)."""
    knee = {}
    for k, sd in body.side.items():
        x = body.tail(sd["thigh"]).x
        z = body.tail(sd["thigh"]).z + 0.07
        knee[k] = (sd["thigh"], Vector((x, body.front(x, z) - 0.012, z)),
                   (Vector((-sd["s"] * 0.25, -0.75, -0.6)), Vector((0, 0.3, -1))))       # fingers over the knee, palm down
    belly = body.front(0.0, 1.10)                          # the front of his belly, where he holds the item
    hold_r = ("schiena", Vector((-0.045, belly - 0.075, 1.13)), (Vector((0.85, -0.2, 0.45)), Vector((0.2, 0.1, 1.0))))
    hold_l = ("schiena", Vector((0.080, belly - 0.065, 1.10)), (Vector((-0.8, -0.35, 0.45)), Vector((-0.9, 0, 0.2))))
    up_r = ("schiena", Vector((-0.13, belly + 0.02, 1.30)), (Vector((0.4, -0.2, 0.9)), Vector((0.9, 0.2, 0.2))))
    reach = ("world", TAKE_GRIP, (Vector((0.05, -0.55, -0.83)), Vector((0.95, 0.1, -0.1))))
    tug = lambda dy, dz: ("world", TAKE_GRIP + Vector((0, dy, dz)), (Vector((0.05, -0.45, -0.89)), Vector((0.95, 0.1, -0.1))))
    bend = Keys(REST, [
        (0, {}),
        (5, dict(pel=Vector((0, 0.005, -0.004)), tum_p=-2.0, head_p=-3.0)),          # a breath in, about to look
        (17, dict(pel=Vector((0, 0.11, -0.20)), hips_p=18.0, tum_p=34.0, chest_p=6.0, neck_p=-16.0, head_p=20.0,
                  knee_out=16.0, l_ik=1.0, r_ik=1.0, l_pole_w=1.0, r_pole_w=1.0, l_at=knee["l"], r_at=knee["r"])),
        (22, dict(pel=Vector((0, 0.10, -0.21)), tum_p=36.0, head_p=21.0)),               # settles
        (32, dict(pel=Vector((0, 0.09, -0.22)), tum_p=40.0, neck_p=-20.0, head_p=25.0, head_r=-16.0,   # leans in, his
                  head_y=-6.0)),                                                          # head on one side
        (40, dict(head_r=-17.0)),
        (48, dict(head_r=15.0, head_y=6.0, head_p=24.0)),                                  # and the other
        (55, dict(head_r=14.0)),
        (60, dict(pel=Vector((0, 0.10, -0.21)), tum_p=36.0, neck_p=-16.0, head_p=20.0, head_r=0.0, head_y=0.0)),
        (72, dict(REST)),
    ])
    take = Keys(REST, [
        (0, {}),
        (4, dict(pel=Vector((0, -0.005, -0.004)), tum_p=-3.0, head_p=6.0)),         # sees it, draws back a touch
        (13, dict(pel=Vector((-0.05, 0.12, -0.36)), hips_p=22.0, hips_y=-6.0, tum_p=56.0, tum_y=-12.0, tum_r=-10.0,
                  chest_p=10.0, neck_p=-16.0, head_p=48.0, head_y=-8.0, knee_out=34.0,
                  r_ik=1.0, r_pole_w=0.8, r_at=reach, l_ik=1.0, l_pole_w=1.0, l_at=knee["l"])),     # squats and reaches
        (21, dict(pel=Vector((-0.05, 0.14, -0.34)), tum_p=52.0, r_at=tug(0.07, 0.03))),            # tug
        (25, dict(pel=Vector((-0.05, 0.12, -0.36)), tum_p=55.0, r_at=tug(0.02, 0.0))),             # it pulls back
        (30, dict(pel=Vector((-0.05, 0.15, -0.33)), tum_p=51.0, r_at=tug(0.09, 0.04))),            # tug
        (33, dict(pel=Vector((-0.05, 0.13, -0.35)), tum_p=54.0, r_at=tug(0.04, 0.01))),
        (38, dict(pel=Vector((-0.02, 0.10, -0.08)), hips_p=4.0, hips_y=-2.0, tum_p=3.0, tum_y=-4.0, tum_r=0.0,
                  chest_p=-6.0, neck_p=-2.0, head_p=-10.0, head_y=0.0, knee_out=6.0, l_toe=14.0, r_toe=14.0,
                  r_at=up_r, l_ik=0.0, l_pole_w=0.0, l_at=("fk",), l_sw=25.0, l_el=30.0)),          # free: he rocks back
        (44, dict(pel=Vector((0, 0.02, -0.02)), hips_p=0.0, hips_y=0.0, tum_p=2.0, tum_y=0.0, chest_p=-2.0, head_p=0.0,
                  knee_out=0.0, l_toe=0.0, r_toe=0.0, l_sw=-10.0, l_el=40.0)),                     # catches his balance
        (52, dict(pel=Vector((0, 0.0, -0.01)), tum_p=4.0, neck_p=4.0, head_p=24.0,                # holds it to him,
                  r_at=hold_r, r_pole_w=0.3, l_ik=1.0, l_pole_w=0.3, l_at=hold_l,                   # looking down at him
                  l_sw=0.0, l_el=0.0)),
        (56, dict(head_y=13.0)),                                                                  # shakes his head
        (60, dict(head_y=-12.0)),
        (64, dict(head_y=9.0)),
        (68, dict(head_y=0.0, head_p=20.0, tum_p=1.0)),
        (72, dict(head_p=18.0)),
    ])
    return bend, take


# --- dance and hammer: the campsite (23 Oct 2026) --------------------------------------------------------------------
# Asked for with the level 1 campsite: "they are setting tents and partying". Two more loops, in place like the rest:
#   dance   64 frames, looping: a step-touch, out to his right and back over four beats, landing on each beat with a
#           bounce in his knees, his hips popping and his arms grooving (each of the three has his or her own arms);
#           four beats in 64 frames is 93.75 beats a minute, and the game plays it a touch slower to land on the
#           level music's 91.9
#   hammer  25 frames, looping (one blow a second): squatting at a tent peg, he raises the mallet in his right hand and
#           knocks the peg in, his left hand on his knee; the game puts the mallet in his hand (mallet_grip prints
#           where) and the peg at HAMMER_PEG
def _arm(sw=-15.0, sw_amp=0.0, out=8.0, out_amp=0.0, el=90.0, el_amp=0.0, phase=0.0, period=2.0, inward=0.0,
         wrist=0.0):
    """An arm's part in the dance: its swing forward (sw, negative raises it in front), out to the side (out) and its
    elbow (el), each moving by its _amp over `period` beats from `phase`; the elbow pumps once a beat."""
    return dict(sw=sw, sw_amp=sw_amp, out=out, out_amp=out_amp, el=el, el_amp=el_amp, phase=phase, period=period,
                inward=inward, wrist=wrist)


# the camper's dance: elbows bent, his forearms swinging in turn, a big bounce round his belly
DANCE = dict(frames=64, beats=4, step=0.16, lift=0.05, bounce=0.035, drop=-0.035, pop=4.0, yaw=7.0, twist=-6.0,
             lean=4.0, nod=5.0, look=-2.0,
             arms={"l": _arm(sw=-30.0, sw_amp=18.0, out=24.0, el=85.0, el_amp=12.0, phase=0.0, inward=-30.0),
                   "r": _arm(sw=-30.0, sw_amp=18.0, out=24.0, el=85.0, el_amp=12.0, phase=1.0, inward=-30.0)})


def dance_pose(body, u, d):
    """One frame of the dance at loop phase u: over d["beats"] beats his right foot steps out to his right, his left
    closes up to it, his left steps back and his right closes, each step landing on a beat; his knees give on every
    beat, his hips pop to one side and the other, and his arms do as d["arms"] says. A dance with `natural` set is
    keyed by natural_dance_pose (8 Dec 2026) instead; this, as it was, keys any other."""
    if d.get("natural"):
        return natural_dance_pose(body, u, d)
    n = d["beats"]
    t = (u % 1.0) * n                                       # in beats
    w = d["step"]
    # each foot's steps: (the beat it lands on, from, to), across (x, his left +); a step takes half a beat
    steps = {"r": [(1.0, 0.0, -w), (4.0, -w, 0.0)], "l": [(2.0, 0.0, -w), (3.0, -w, 0.0)]}
    pose = dict(turns={}, feet={}, arms={})
    tt = pose["turns"]
    def turn(nm, axis, deg): tt.setdefault(nm, []).append((axis, deg))
    xs = {}
    for k, moves in steps.items():
        x, up = moves[0][1], 0.0
        for land, a, b in moves:
            if t >= land:
                x = b
            elif t >= land - 0.5:
                s = (t - land + 0.5) / 0.5
                x, up = a + (b - a) * ease(s), math.sin(math.pi * s)
                break
            else:
                break
        xs[k] = x
        pose["feet"][k] = body.foot(k, -8.0 * up, "toe", Vector((x, 0.0, d["lift"] * up)))
    beat = math.cos(math.tau * t)                           # +1 on each beat
    pose["pel"] = Vector(((xs["l"] + xs["r"]) / 2, 0.0, d["drop"] - d["bounce"] * (0.5 + 0.5 * beat)))
    pop = math.cos(math.pi * t)                             # one side on the even beats, the other on the odd
    turn("hips", Y, d["pop"] * pop)
    turn("hips", Z, d["yaw"] * math.sin(math.pi * t))
    turn("tum", Z, d["twist"] * math.sin(math.pi * t))
    turn("tum", Y, -0.6 * d["pop"] * pop)
    turn("tum", X, d["lean"])
    turn("neck", X, d["nod"] * (0.5 + 0.5 * beat))
    pose["head_world"] = [(Z, 0.0), (X, d["look"])]
    for k, sd in body.side.items():
        s, a = sd["s"], d["arms"][k]
        c = math.cos(math.tau * (t + a["phase"]) / a["period"])
        turn("arm_" + k, Z, -s * a["inward"])
        turn("arm_" + k, Y, -s * (a["out"] + a["out_amp"] * c))
        turn("arm_" + k, X, a["sw"] + a["sw_amp"] * c)
        turn("fore_" + k, sd["arm_n"], a["el"] + a["el_amp"] * beat)
        turn("hand_" + k, sd["arm_n"], a["wrist"])
    return pose


DANCE_BEFORE = DANCE                # as keyed till 8 Dec 2026 (dance_pose), kept to compare


# --- the natural dance (8 Dec 2026) -----------------------------------------------------------------------------------
# Asked for on 8 Dec 2026, the author, after the natural walk: "the dancing animation as well". Measured on the dance
# keyed above: his knees bent and straightened on a plain wave, both alike; his pelvis stayed midway between his feet,
# so his weight was never on either; his hips popped to one side and the other on alternate beats, whichever foot he
# stood on; his head stayed level and looking the same way whatever his body did; and his arms swung on smooth waves,
# nothing following through. A dance with `natural` set is keyed by natural_dance_pose instead: the same step-touch on
# the same beats (his right foot steps out to his right on beat 1, his left closes up and touches on 2, steps back on 3,
# his right closes and touches on 4), with
#   - the bounce dropping fast into each beat and rising slowly out of it (low_at, high_at), so it hits the beat;
#   - his weight going over onto the foot that steps, from a quarter of a beat before it lands to a third after it
#     (shift_from, shift_to), his pelvis carried a little past it (shift) and that hip popping up (pop); it stays there
#     while the other foot touches;
#   - the foot that steps landing on its ball, its heel down on the beat; the one that touches lifting its heel as the
#     weight leaves it (peel), coming in by the other (touch_in) and tapping its toes down on the beat, its heel up (tap);
#   - his hips turning the touching leg forward (yaw) and his shoulders turning against them (twist) a little after
#     (upper_lag); his body dipping forward a little on each beat (lean_bob, chest_bob);
#   - his head nodding down a moment after the beat (nod, nod_lag), tipping against his body's travel from side to side
#     (head_sway) and turning with his shoulders (head_follow);
#   - his arms keeping his or her own moves (arms), swinging out a little against his travel (arm_sway), his elbows'
#     pump and his wrists' flick coming after the beat (arm_lag, fore_lag, hand_lag, wrist_amp).
# The rest of the numbers (the step, the lift, the bounce, the drop, the lean, the look, the arms) mean what they mean
# above. Every beat is where it was (frames 0, 16, 32 and 48), as the game keeps the dancers on the music's beat
# (campsite.gd's _keep_the_beat).
NATURAL_DANCE = dict(natural=True, low_at=0.04, high_at=0.70, shift_from=0.25, shift_to=0.30, shift=0.03,
                     touch_in=0.03, tap=18.0, peel=12.0, upper_lag=0.06, lean_bob=2.0, chest_bob=1.5, nod_lag=0.08,
                     head_follow=0.5, head_sway=0.35, arm_lag=0.04, arm_sway=0.3, fore_lag=0.08, hand_lag=0.14,
                     wrist_amp=6.0)


def _groove(d, ph):
    """How far down the bounce is (0 at its top, 1 at its bottom) at beat phase ph (0 on the beat): down fast into the
    beat, its bottom just after it (low_at), and slowly up to its top (high_at)."""
    lo, hi = d["low_at"], d["high_at"]
    x = (ph - lo) % 1.0 + lo
    return pchip([lo, hi, hi + 0.65 * (1.0 + lo - hi), 1.0 + lo], [1.0, 0.0, 0.6, 1.0], x)


def _weight_right(d, t):
    """How much of his weight is on his right foot (0 to 1) at beat t of the loop: over onto it as it steps out on
    beat 1, and back onto his left as the left steps back on beat 3."""
    a, b = d["shift_from"], d["shift_to"]
    t = t % 4.0
    if t < 1.0 - a or t >= 3.0 + b:
        return 0.0
    if t < 1.0 + b:
        return ease((t - 1.0 + a) / (a + b))
    if t < 3.0 - a:
        return 1.0
    return 1.0 - ease((t - 3.0 + a) / (a + b))


def _dance_foot(body, k, t, d):
    """Foot k's shoe at beat t of the loop, and how far across it has gone (his left +). In its own time (tau, from the
    beat it touches on: 0 for his right, 2 for his left) it rests on its toes where it touched, steps on beat 1 (off its
    toes, landing on its ball, its heel down on the beat), stands, lifts its heel as the weight leaves it, and comes
    in to touch on beat 4."""
    s = body.side[k]["s"]
    w, tap, peel, lift = d["step"], d["tap"], d["peel"], d["lift"]
    tin = -s * d["touch_in"]                               # in towards the other foot
    if k == "r":
        tau, home, touch = t % 4.0, -w, tin
    else:
        tau, home, touch = (t - 2.0) % 4.0, 0.0, -w + tin
    if tau < 0.5:
        return body.foot(k, -tap * (1.0 - 0.3 * ease(tau / 0.5)), "toe", Vector((touch, 0.0, 0.0))), touch
    if tau < 1.0:
        q = (tau - 0.5) / 0.5
        x = touch + (home - touch) * ease(q)
        z = lift * math.sin(math.pi * min(q / 0.92, 1.0))   # down on its ball at 0.92
        pitch = pchip([0.0, 0.92, 1.0], [-0.7 * tap, -4.0, 0.0], q)
        return body.foot(k, pitch, "toe", Vector((x, 0.0, z))), x
    up = 3.0 + d["shift_to"]                               # the weight's gone from it
    if tau < up:
        return body.foot(k, 0.0, "toe", Vector((home, 0.0, 0.0))), home
    if tau < 3.5:
        return body.foot(k, -peel * ease((tau - up) / (3.5 - up)), "toe", Vector((home, 0.0, 0.0))), home
    q = (tau - 3.5) / 0.5
    x = home + (touch - home) * ease(q)
    return body.foot(k, -peel + (peel - tap) * ease(q), "toe", Vector((x, 0.0, 0.6 * lift * math.sin(math.pi * q)))), x


def _dance_pelvis_x(body, t, d):
    """How far across his root has gone (his left +) at beat t: over the foot his weight is on, a little past it."""
    w = _weight_right(d, t)
    xr, xl = _dance_foot(body, "r", t, d)[1], _dance_foot(body, "l", t, d)[1]
    return w * xr + (1.0 - w) * xl + d["shift"] * (1.0 - 2.0 * w)


def _dance_travel(body, t, d):
    """How fast his root speeds up across (m/s/s, his left +) at beat t."""
    h = 0.05
    bps = d["beats"] * FPS / d["frames"]
    x0, x1, x2 = (_dance_pelvis_x(body, t + e, d) for e in (-h, 0.0, h))
    return (x0 - 2.0 * x1 + x2) / (h * h) * bps * bps


def natural_dance_pose(body, u, d):
    """One frame of the natural dance at loop phase u (see above)."""
    t = (u % 1.0) * d["beats"]                             # in beats
    pose = dict(turns={}, feet={}, arms={})
    tt = pose["turns"]
    def turn(nm, axis, deg): tt.setdefault(nm, []).append((axis, deg))
    for k in body.side:
        pose["feet"][k] = _dance_foot(body, k, t, d)[0]
    g = _groove(d, t % 1.0)
    side = 2.0 * _weight_right(d, t) - 1.0                 # +1 on his right foot, -1 on his left
    pose["pel"] = Vector((_dance_pelvis_x(body, t, d), 0.0, d["drop"] - d["bounce"] * g))
    up = t - d["upper_lag"]
    turn("hips", Y, d["pop"] * side * (0.7 + 0.3 * g))     # the hip he stands on up, a little more on each beat
    turn("hips", Z, d["yaw"] * math.cos(0.5 * math.pi * t))         # the touching leg's hip forward
    twist = d["twist"] * math.cos(0.5 * math.pi * up)               # his shoulders against his hips
    turn("tum", Z, twist)
    turn("tum", Y, -0.4 * d["pop"] * (2.0 * _weight_right(d, up) - 1.0))
    turn("tum", X, d["lean"] + d["lean_bob"] * _groove(d, up % 1.0))
    turn("chest", X, d["chest_bob"] * _groove(d, (up - d["upper_lag"]) % 1.0))
    turn("chest", Z, 0.3 * d["twist"] * math.cos(0.5 * math.pi * (up - d["upper_lag"])))
    nod = _groove(d, (t - d["nod_lag"]) % 1.0)
    turn("neck", X, 0.4 * d["nod"] * nod)
    pose["head_world"] = [(Z, d["head_follow"] * 1.3 * twist), (X, d["look"] + d["nod"] * nod),
                          (Y, -d["head_sway"] * _dance_travel(body, t - d["nod_lag"], d))]
    sway = _dance_travel(body, t - d["arm_lag"], d)
    pump = 2.0 * _groove(d, (t - d["fore_lag"]) % 1.0) - 1.0
    flick = 2.0 * _groove(d, (t - d["hand_lag"]) % 1.0) - 1.0
    for k, sd in body.side.items():
        s, a = sd["s"], d["arms"][k]
        if a["period"] <= 1.0:                              # once a beat: with the bounce, just after it
            c = 2.0 * _groove(d, (t - d["arm_lag"] + a["phase"]) % 1.0) - 1.0
        else:
            c = math.cos(math.tau * (t - d["arm_lag"] + a["phase"]) / a["period"])
        turn("arm_" + k, Z, -s * a["inward"])
        turn("arm_" + k, Y, -s * (a["out"] + a["out_amp"] * c) + d["arm_sway"] * sway)
        turn("arm_" + k, X, a["sw"] + a["sw_amp"] * c)
        turn("fore_" + k, sd["arm_n"], a["el"] + a["el_amp"] * pump)
        turn("hand_" + k, sd["arm_n"], a["wrist"] + d["wrist_amp"] * flick)
    return pose


def natural_dance_report(body, d, log=print):
    """The natural dance over its loop, to check it: by frame, his knees (left/right, degrees bent), his weight on his
    right foot, his root across and down (cm), and the lowest either shoe comes (mm)."""
    rows, low = [], 1.0
    for f in range(d["frames"]):
        pose = natural_dance_pose(body, f / d["frames"], d)
        P, _ = body.solve(pose)
        kn = []
        for k in ("l", "r"):
            sd = body.side[k]
            a = P[sd["thigh"]].to_3x3().col[1].normalized()
            b_ = P[sd["shin"]].to_3x3().col[1].normalized()
            kn.append(math.degrees(a.angle(b_)))
            F = pose["feet"][k]
            low = min(low, (F @ sd["heel"]).z, (F @ sd["toe"]).z)
        t = f / d["frames"] * d["beats"]
        rows.append("%d:%.0f/%.0f w%.1f x%+.1f z%+.1f" % (f, kn[0], kn[1], _weight_right(d, t), pose["pel"].x * 100,
                                                          pose["pel"].z * 100))
    log("natural dance: by frame %s; shoes no lower than %.1f mm" % ("  ".join(rows), low * 1000))


DANCE = dict(DANCE_BEFORE, **NATURAL_DANCE)


HAMMER_FRAMES = 25
HAMMER_PEG = Vector((-0.28, -0.52, 0.08))   # the top of the peg he knocks in, outside his right foot (rig space, m)
# The mallet the game puts in his hand: its handle's length and how much of it sticks out behind his hand, and its
# head's length and radius. Its handle runs along his hand, from his wrist towards his fingers; its head lies across
# the end of it, thumb side to little-finger side.
MALLET = dict(handle=0.32, grip=0.05, head=0.11, head_r=0.04)


def hammer_clip(body):
    """The hammer loop for his shape: squatting as he does to take something, his left hand on his left knee; his
    right hand comes up, cocks back and brings the mallet down on HAMMER_PEG, the head's face landing flat on it, then
    lifts again. Where the hand is and which way its fingers point say where the head lands (see MALLET)."""
    sd = body.side["l"]
    x = body.tail(sd["thigh"]).x
    z = body.tail(sd["thigh"]).z + 0.07
    knee = (sd["thigh"], Vector((x, body.front(x, z) - 0.012, z)),
            (Vector((-0.25, -0.75, -0.6)), Vector((0, 0.3, -1))))
    palm = Vector((1.0, 0.0, 0.0))                          # his right palm faces in, to his left
    # the blow: the handle points forward and a little down, so the head's lower face sits on the peg
    handle = Vector((0.0, -0.82, -0.57)).normalized()
    across = palm.cross(handle).normalized()                # the head's axis
    if across.z < 0:
        across.negate()
    hit_hand = HAMMER_PEG + across * (MALLET["head"] / 2) - handle * (MALLET["handle"] - MALLET["grip"])
    hit = ("world", hit_hand, (handle, palm))
    bounce = ("world", hit_hand + Vector((0, 0.02, 0.06)), (Vector((0.0, -0.95, -0.2)), palm))
    # raised: out to his right of his belly, the mallet upright, then cocked back over his shoulder
    up = ("world", Vector((hit_hand.x - 0.06, hit_hand.y - 0.04, 0.62)), (Vector((0.0, 0.2, 0.98)), palm))
    cock = ("world", Vector((hit_hand.x - 0.07, hit_hand.y + 0.03, 0.70)), (Vector((0.0, 0.6, 0.8)), palm))
    squat = dict(pel=Vector((-0.04, 0.12, -0.38)), hips_p=22.0, hips_y=-6.0, tum_p=50.0, tum_y=-10.0, tum_r=-8.0,
                 chest_p=8.0, neck_p=-14.0, head_p=40.0, head_y=-6.0, knee_out=34.0,
                 r_ik=1.0, r_pole_w=0.6, l_ik=1.0, l_pole_w=1.0, l_at=knee)
    return Keys(REST, [
        (0, dict(squat, r_at=up)),
        (6, dict(r_at=cock, tum_p=47.0, head_p=38.0)),                                # winds up
        (10, dict(r_at=hit, tum_p=62.0, head_p=44.0, pel=Vector((-0.04, 0.14, -0.40)))),   # the blow
        (13, dict(r_at=bounce, tum_p=59.0, pel=Vector((-0.04, 0.135, -0.395)))),     # the mallet bounces off
        (HAMMER_FRAMES, dict(squat, r_at=up)),
    ])


def mallet_grip(body, log=print):
    """Where the game puts the mallet, in his right hand bone's own space (as the .glb keeps it): the middle of his
    palm, the handle along +Y, and the head's axis (thumb to little finger)."""
    sd = body.side["r"]
    M = body.rest[sd["hand"]]
    grip = M.inverted() @ sd["palm"]
    across = M.to_3x3().inverted() @ sd["palm_n"].cross(M.to_3x3().col[1].normalized())
    log("mallet: bone %s, palm (%.4f, %.4f, %.4f), head across (%.4f, %.4f, %.4f)" % (
        (sd["hand"],) + tuple(grip) + tuple(across.normalized())))
    return sd["hand"], grip, across.normalized()


# --- scared, cower, guard and shoo: the campers and the raccoon (23 Oct 2026) ----------------------------------------
# Asked for with the campers' reactions: "when the raccoon comes close and is visible to them they should be scraed
# initially but then if it lingers around the camp the guys start to chasing it away and girl is always scared guys
# trying to protect them". In place, keyed poses like bend's:
#   scared  30 frames: the start: flinches back onto his heels, hands up in front of his face, then settles, wary,
#           his hands at his chest (he ends there; the game goes on to the next)
#   cower   50 frames, looping (the girl): hunched, knees bent, her fists up by her chin, looking from side to side
#   guard   50 frames, looping (the men): feet set, knees soft, arms spread out in front (stay back!), shifting his
#           weight and following the raccoon with his head
#   shoo    25 frames, looping (the men): leaning in, flapping both arms down at the raccoon, stamping his right foot
# REACT's numbers are the chubby man's (his short arms turn out, so his hands clear each other); the other two
# change them.
REACT = dict(hands_sw=-100.0, hands_el=115.0, hands_out=30.0, hands_twist=-30.0, chest_sw=-45.0, chest_el=95.0, guard_out=38.0, guard_sw=-40.0,
             guard_el=35.0, cower_sw=-115.0, cower_el=135.0, cower_drop=-0.14, stamp=0.10,
             look=40.0, scratch_dir=Vector((-0.65, 0.6, 0.2)), scratch_up=0.62, scratch_off=0.035, rub=0.022, rubs=10,
             scratch_elbow=Vector((0.1, -1.6, -0.4)))


def react_clips(body, r=None):
    """scared, cower, guard and shoo (see above), as Keys."""
    r = dict(REACT, **(r or {}))
    V = Vector
    def both(**kw):
        return {side + k: v for k, v in kw.items() for side in ("l_", "r_")}
    scared = Keys(REST, [
        (0, {}),
        (3, dict(pel=V((0, 0.05, -0.05)), hips_p=-4.0, tum_p=-14.0, chest_p=-4.0, neck_p=-6.0, head_p=-12.0,
                 l_toe=8.0, r_toe=8.0,
                 **both(sw=r["hands_sw"], el=r["hands_el"], out=r["hands_out"], twist=r["hands_twist"]))),  # flinches
        (6, dict(pel=V((0, 0.07, -0.02)), tum_p=-12.0, head_p=-10.0)),
        (12, dict(pel=V((0, 0.05, -0.06)), hips_p=2.0, tum_p=-6.0, head_p=-4.0, l_toe=0.0, r_toe=0.0,
                  **both(sw=r["hands_sw"] + 20.0, el=r["hands_el"] - 5.0))),
        (20, dict(pel=V((0, 0.03, -0.05)), hips_p=0.0, tum_p=0.0, head_p=0.0,
                  **both(sw=r["chest_sw"] - 10.0, el=r["chest_el"] + 5.0, out=12.0, twist=r["hands_twist"] * 0.5))),
        (30, dict(pel=V((0, 0.02, -0.04)), tum_p=2.0, **both(sw=r["chest_sw"], el=r["chest_el"]))),   # wary
    ])
    hunch = dict(pel=V((0, 0.03, r["cower_drop"])), hips_p=12.0, tum_p=22.0, chest_p=8.0, neck_p=-12.0, head_p=6.0,
                 knee_out=8.0, **both(sw=r["cower_sw"], el=r["cower_el"], out=10.0))
    cower = Keys(REST, [
        (0, dict(hunch, head_y=-7.0, tum_y=-2.0)),
        (12, dict(pel=V((0.01, 0.03, r["cower_drop"] - 0.012)), head_y=6.0, tum_y=2.0, l_el=r["cower_el"] + 6.0)),
        (25, dict(pel=V((0, 0.035, r["cower_drop"])), head_y=-4.0, tum_y=-1.0, l_el=r["cower_el"])),
        (37, dict(pel=V((-0.01, 0.03, r["cower_drop"] - 0.012)), head_y=7.0, tum_y=2.0, r_el=r["cower_el"] + 6.0)),
        (50, dict(hunch, head_y=-7.0, tum_y=-2.0)),
    ])
    stand = dict(pel=V((0.02, 0.0, -0.05)), hips_p=4.0, hips_r=2.0, tum_p=8.0, chest_p=2.0, neck_p=-4.0, head_p=4.0,
                 head_y=-8.0, knee_out=8.0, **both(sw=r["guard_sw"], el=r["guard_el"], out=r["guard_out"]))
    guard = Keys(REST, [
        (0, stand),
        (25, dict(pel=V((-0.02, 0.0, -0.055)), hips_r=-2.0, head_y=8.0, l_out=r["guard_out"] + 6.0,
                  r_out=r["guard_out"] - 4.0)),
        (50, stand),
    ])
    up = dict(pel=V((0.03, -0.02, -0.06)), hips_p=6.0, tum_p=18.0, chest_p=4.0, neck_p=-6.0, head_p=22.0,
              knee_out=6.0, r_lift=r["stamp"], **both(sw=-75.0, el=60.0, out=20.0))
    shoo = Keys(REST, [
        (0, up),
        (6, dict(pel=V((0.01, -0.03, -0.09)), tum_p=24.0, r_lift=0.0, **both(sw=-25.0, el=30.0))),   # stamp, flap
        (12, dict(pel=V((0.0, -0.02, -0.06)), tum_p=18.0, **both(sw=-75.0, el=60.0))),
        (18, dict(pel=V((0.0, -0.03, -0.08)), tum_p=22.0, **both(sw=-25.0, el=30.0))),               # flap
        (25, up),
    ])
    confused = confused_clip(body, r)
    return dict(scared=scared, cower=cower, guard=guard, shoo=shoo, confused=confused, look_about=look_about_clip(body, r))


# --- confused: once the raccoon's got away (10 Nov 2026) --------------------------------------------------------------
# Asked for on 10 Nov 2026: "the confusion where they have lost the sight animation for the npcs should be head
# scratching and only the head should look around with the '?' sign over the head". Till then the game played guard
# (the girl her cower) and turned the whole of them from side to side. Now, for all three:
#   confused  75 frames, looping (3 s, the game's SEARCH_TIME): standing still, the right hand up at the side of the
#             head, scratching; the head looks to the left, then to the right, then ahead again. Only the head and the
#             scratching arm move: the hand's place is carried by the head, so it goes where the head takes it.
# REACT's look (degrees each way), scratch_up (how far up the head, from the neck to the top of it, the hand goes),
# scratch_dir (from there in the middle of the head to the hand, at rest: out to the right, back and a little up),
# scratch_off (the palm's middle off the head's surface), rub (how far the hand rubs up and down, m), rubs (strokes a
# loop) and scratch_elbow set it. scratch_elbow (rig space, added to where the elbow points) brings the elbow forward,
# a little down and in: the author, 10 Nov 2026, of the first try, "there is a werid gap ... cna u make it better ?".
# With the elbow out to the side at the height of the shoulder, the upper arm squeezed into the chest (the rig has no
# collarbone), and the mesh tore open in the armpit.
CONFUSED_FRAMES = 75


def scratch_spot(body, r):
    """Where the right hand scratches, at rest: just off the side of the head above the right ear and a little behind
    (scratch_up of the way up the head, then along scratch_dir, scratch_off off its surface), measured on the body and
    whatever else the rig carries (the chubby man's beanie, which doesn't count towards the head's top); and the hand's
    way there, fingers up over the head, palm on it."""
    inv = body.rig.matrix_world.inverted()
    verts, faces = [], []
    for o in bpy.data.objects:
        if o.type != "MESH" or o.parent is not body.rig:
            continue
        M = inv @ o.matrix_world
        base = len(verts)
        verts += [M @ v.co for v in o.data.vertices]
        faces += [tuple(base + i for i in p.vertices) for p in o.data.polygons]
    tree = BVHTree.FromPolygons(verts, faces)
    neck = body.head("testa")
    top = body.surface.ray_cast(neck + Vector((0, 0, 1.0)), Vector((0, 0, -1)), 2.0)[0]
    middle = neck + Vector((0, 0, r["scratch_up"] * (top.z - neck.z)))
    d = r["scratch_dir"].normalized()
    hit, n = tree.ray_cast(middle + d * 0.6, -d, 1.0)[:2]
    if hit is None:
        raise RuntimeError("scratch_spot: no head along scratch_dir")
    if n.dot(d) < 0:
        n = -n                                             # outward
    fingers = Z - n * Z.dot(n); fingers.normalize()
    return hit + n * r["scratch_off"], fingers, -n


def confused_before_clip(body, r):
    """confused as it was keyed from 10 Nov to 8 Dec 2026 (see above; confused_clip below since), kept to compare: as
    Keys, keyed on every frame: the rub is a sine, `rubs` strokes a loop, and the head's turns ease between holds, so
    frame CONFUSED_FRAMES is frame 0 again."""
    V = Vector
    spot, fingers, palm = scratch_spot(body, r)
    def scratch(f):
        u = math.tau * r["rubs"] * f / CONFUSED_FRAMES
        up, back = r["rub"] * math.sin(u), r["rub"] * 0.4 * math.cos(u)
        return ("testa", spot + fingers * up + Y * back, ((fingers + Y * 0.3 * math.cos(u)).normalized(), palm))
    ts = [0, 14, 26, 46, 58, CONFUSED_FRAMES]
    turn = [0.0, r["look"], r["look"], -r["look"], -r["look"], 0.0]     # +: to the left
    tilt = [-6.0, -3.0, -9.0, -3.0, -10.0, -6.0]                         # -: the top to the right, into the hand
    still = dict(pel=V((0.012, 0.004, -0.015)), hips_r=1.5, tum_p=2.0, neck_p=-2.0, head_p=-3.0, knee_out=4.0,
                 r_ik=1.0, r_pole_w=1.0, r_pole=r["scratch_elbow"])
    return Keys(REST, [(f, dict(still, head_y=pchip(ts, turn, f), head_r=pchip(ts, tilt, f), r_at=scratch(f)))
                       for f in range(CONFUSED_FRAMES + 1)])


# --- look_about, and confused made natural (8 Dec 2026) ---------------------------------------------------------------
# Asked for on 8 Dec 2026, after the natural walk and dance, the author: "now when they are looking areound as well that
# animation". They look about in two places in the game, measured as they were:
#   - wondering about a noise (camp_person.gd INVESTIGATE), they stood in guard (the girl in cower: the arms out in
#     front, stay back!) while the game turned the whole of them 50° each way on a sine, their feet and all;
#   - confused once he's got away (SEARCH, and looking for the camper's lost mallet, LOOK), the head turned 40° each way
#     (confused_before_clip) and nothing else moved for the 3 s: not the hips, the chest, the free arm, nor a breath.
#     The author asked for that on 10 Nov 2026, in place of the whole of them turning: "only the head should look
#     around".
# Now, for all three (the fire keeper too):
#   look_about  75 frames, looping (3 s, the game's LOOK_TIME): standing at ease, facing the noise, they look to their
#               left, peer, glance back a little, look across to their right, peer, glance back, and look ahead again
#               (LOOK's gaze: each look a quick, smooth turn into a hold). The head leads; the body comes round after
#               it, a fifth as far (body_follow, body_lag; the chest a share of it, chest_share), and the hips a little
#               after that (hips_follow, hips_lag), their feet planted; the neck takes half of the rest of the turn.
#               The head dips to peer in each hold (peer) and comes up a little as it turns (lift), tipping into the
#               look (tip); they lean in a little to peer (lean); their weight goes over onto the foot on the side they
#               look to, that hip up (weight, weight_lag, hip_pop); they breathe in and out once (breath); and their
#               arms hang loose, swinging a little behind the body as it turns (arms). The girl's are up at her chest,
#               wary, and she's hunched a little (her REACT's look_wary). The game turns their eyes with the head, as
#               when they're confused, and keeps them facing the noise.
#   confused    the same 75 frames, the right hand scratching and the head's looks and holds where they were (40° each
#               way, held from frame 14 to 26 and from 46 to 58), now with the head glancing back a little in each hold
#               and dipping to peer; the chest following each look a touch (CONFUSED_LOOK's body_follow; the hips and
#               feet still, so it's the head that looks about); the breath and the weight's shift; the free arm loose;
#               and the scratching easing off as the head turns (rub_turning).
LOOK_FRAMES = 75
LOOK = dict(gaze=[(0, 0.0), (3, 0.0), (16, 48.0), (21, 48.0), (25, 42.0), (30, 42.0), (50, -50.0), (55, -50.0),
                  (59, -44.0), (62, -44.0), (75, 0.0)],
            body_follow=0.2, body_lag=3.0, chest_share=0.3, hips_follow=0.05, hips_lag=6.0,
            down=5.0, peer=5.0, lift=3.0, tip=0.06, neck=0.0, stoop=1.0, lean=2.0, hunch=0.0,
            weight=0.012, weight_lag=8.0, hip_pop=1.5, fwd=0.0, drop=-0.006, knee_out=4.0, breath=1.5,
            arms=dict(sw=-4.0, el=8.0, out=6.0, twist=0.0, swing=5.0, lag=2.0))
CONFUSED_LOOK = dict(LOOK, gaze=[(0, 0.0), (14, 40.0), (18, 40.0), (21, 36.0), (26, 36.0), (46, -40.0), (50, -40.0),
                                 (53, -36.0), (58, -36.0), (75, 0.0)],
                     body_follow=0.12, chest_share=0.4, hips_follow=0.0, down=-3.0, peer=3.0, lift=2.0, tip=0.0,
                     neck=-2.0, stoop=2.0, lean=1.0, weight=0.006, hip_pop=1.0, fwd=0.004, drop=-0.015,
                     rub_turning=0.6)


def _turning(keys, f):
    """A look's angle at frame f (degrees, + to their left), from (frame, degrees) keys over its loop: each pair joined
    by a smooth turn (minimum jerk: easing in and out), a look held over two keys staying still."""
    f = f % keys[-1][0]
    for (f0, v0), (f1, v1) in zip(keys, keys[1:]):
        if f <= f1:
            s = clamp((f - f0) / (f1 - f0)) if f1 > f0 else 1.0
            return v0 + (v1 - v0) * s * s * s * (10.0 - 15.0 * s + 6.0 * s * s)
    return keys[-1][1]


def _look_pose(body, l, f):
    """One frame of a look about (see above): keyed_pose's numbers for the body, the head and the loose (or wary) arms,
    and how fast the head's turning then (0 held, 1 at its fastest)."""
    g = lambda t: _turning(l["gaze"], t)
    speed = lambda t: g(t + 0.5) - g(t - 0.5)                       # degrees a frame
    n = l["gaze"][-1][0]
    top = max(abs(speed(i / 4.0)) for i in range(n * 4))
    m = abs(speed(f)) / top
    torso = l["body_follow"] * g(f - l["body_lag"])                 # how far round the body's come
    w = clamp(g(f - l["weight_lag"]) / 45.0, -1.0, 1.0)             # +1: all on his left foot
    b = 0.5 - 0.5 * math.cos(math.tau * f / n)                      # the breath: in, and out again
    k = dict(pel=Vector((l["weight"] * w, l["fwd"], l["drop"])), hips_r=-l["hip_pop"] * w,
             hips_y=l["hips_follow"] * g(f - l["hips_lag"]),
             tum_y=(1.0 - l["chest_share"]) * torso, chest_y=l["chest_share"] * torso,
             tum_p=l["stoop"] + l["hunch"] + l["lean"] * (1.0 - m) - 0.4 * l["breath"] * b, chest_p=-l["breath"] * b,
             neck_y=0.5 * (g(f) - torso), neck_p=l["neck"],
             head_y=g(f), head_p=l["down"] + l["peer"] * (1.0 - m) - l["lift"] * m, head_r=l["tip"] * g(f),
             knee_out=l["knee_out"])
    a = l.get("wary_arms") or l["arms"]
    lag = l["body_lag"] + a["lag"]
    behind = speed(f - lag) / top                                    # the body's turning, a little before
    for side, sd in body.side.items():
        k[side + "_sw"] = a["sw"] - sd["s"] * a["swing"] * behind
        k[side + "_el"], k[side + "_out"], k[side + "_twist"] = a["el"], a["out"], a["twist"]
    return k, m


def look_about_clip(body, r):
    """look_about (see above), as Keys keyed on every frame, so frame LOOK_FRAMES is frame 0 again."""
    l = dict(LOOK)
    if r.get("look_wary"):
        l["wary_arms"] = dict(sw=r["chest_sw"], el=r["chest_el"], out=12.0, twist=0.5 * r["hands_twist"], swing=2.0,
                              lag=2.0)
        l["hunch"] = 3.0
    return Keys(REST, [(f, _look_pose(body, l, f)[0]) for f in range(LOOK_FRAMES + 1)])


def confused_clip(body, r):
    """confused, natural since 8 Dec 2026 (see above), as Keys keyed on every frame, so frame CONFUSED_FRAMES is frame 0
    again: the rub is a sine, `rubs` strokes a loop, easing off as the head turns, and the hand's place is carried by
    the head, so it goes where the head takes it."""
    l = CONFUSED_LOOK
    spot, fingers, palm = scratch_spot(body, r)
    ts = [0, 14, 26, 46, 58, CONFUSED_FRAMES]
    tilt = [-6.0, -3.0, -9.0, -3.0, -10.0, -6.0]                         # -: the top to the right, into the hand
    def scratch(f, amp):
        u = math.tau * r["rubs"] * f / CONFUSED_FRAMES
        up, back = amp * r["rub"] * math.sin(u), amp * r["rub"] * 0.4 * math.cos(u)
        return ("testa", spot + fingers * up + Y * back, ((fingers + Y * 0.3 * math.cos(u)).normalized(), palm))
    keys = []
    for f in range(CONFUSED_FRAMES + 1):
        k, m = _look_pose(body, l, f)
        k.update(r_sw=0.0, r_el=0.0, r_out=0.0, r_twist=0.0, head_r=pchip(ts, tilt, f), r_ik=1.0, r_pole_w=1.0,
                 r_pole=r["scratch_elbow"], r_at=scratch(f, 1.0 - l["rub_turning"] * m))
        keys.append((f, k))
    return Keys(REST, keys)


def look_report(body, keys, name, frames, log=print):
    """A look about over its loop, to check it: the head's look and the body's turn at their furthest each way, how fast
    the head turns at most (degrees a second), and how far the weight goes across (cm)."""
    hy = [keys.get("head_y", f) for f in range(frames + 1)]
    ty = [keys.get("tum_y", f) + keys.get("chest_y", f) for f in range(frames + 1)]
    px = [keys.get("pel", f).x for f in range(frames + 1)]
    fast = max(abs(hy[f + 1] - hy[f]) for f in range(frames)) * FPS
    log("%s: the head looks %+.0f..%+.0f deg, turning at most %.0f deg/s; the body %+.1f..%+.1f deg; the weight "
        "%+.1f..%+.1f cm across" % (name, min(hy), max(hy), fast, min(ty), max(ty), min(px) * 100, max(px) * 100))


REACT_CLIPS = [("scared", 30, False), ("guard", 50, True), ("shoo", 25, True), ("confused", CONFUSED_FRAMES, True),
               ("look_about", LOOK_FRAMES, True)]

CLIPS = [("walk", WALK["frames"], True), ("run", RUN["frames"], True), ("bend", 72, False), ("take_away", 72, False),
         ("dance", DANCE["frames"], True), ("hammer", HAMMER_FRAMES, True)] + REACT_CLIPS


# --- carry, trip and get_up: the cake (23 Nov 2026) -------------------------------------------------------------------
# Asked for on 23 Nov 2026, the author: "maybe the fat guy can like go in the tent, maybe bring out a cake ... put it on
# the table, and he's like standing alongside the cake, and then we come up and tie his lace ... and then eventually
# when he walks away, he falls, and the cake falls on him, and the beanie sort of slips out" (scripts/camp_finale.gd).
# Three more clips for him alone, in place like the rest:
#   carry   28 frames, looping: his walk, with both forearms out in front of his belly, the hands steady and a palm's
#           width apart under the cake's board; the game puts the cake at CAKE_HELD (cake_points prints it)
#   trip    45 frames: his laces tied together, he steps back and they yank: he teeters on his heels, windmilling, grabs
#           forward (for the cake), and goes over backwards, flat on his back with his legs kicked up; then they come
#           down, knees up, and he lies there, arms out (he ends there; the game decides what comes next). His face is
#           where the cake lands (CAKE_FACE, cake_points)
#   get_up  60 frames: from lying as trip ends: sits up, dazed, his left hand to the top of his head where the beanie
#           was, looks one way and the other, then pulls his feet under him, pushes up through a squat and stands
CARRY = dict(WALK, arm_swing=1.5, arm_bias=-26.0, arm_lag=0.0, arm_in=0.0, arm_out=1.0,
             elbow=78.0, elbow_fwd=0.0, elbow_back=0.0, wrist=0.0, hinge_flat=1.0, twist=1.5, chest=-2.0,
             arm_cross=0.0, elbow_amp=0.0)
# (7 Dec 2026: since the walk is natural, so are carry's legs and body; its arms keep the hold they had, arm_cross and
# elbow_amp left at nothing, so the cake's place on his chest bone, CAKE_HELD, and present's hands come out as before.)
TRIP_FRAMES, GET_UP_FRAMES = 45, 60
TRIP_LANDS = 26                                  # the frame he hits the ground: the cake lands on his face then


def _lying():
    """trip's last pose and get_up's first: flat on his back, knees up, his arms out on the ground."""
    return dict(pel=Vector((0, 0.58, -0.70)), hips_p=-80.0, tum_p=-85.0, chest_p=2.0, neck_p=4.0, head_p=-80.0,
                head_r=0.0, head_y=-6.0, knee_out=14.0, l_toe=28.0, r_toe=34.0, l_fy=-0.06, r_fy=-0.02,
                l_lift=0.12, r_lift=0.16, l_sw=-40.0, r_sw=-48.0, l_out=78.0, r_out=82.0, l_el=12.0, r_el=18.0,
                l_twist=0.0, r_twist=0.0)


def trip_clip(body):
    """trip (see above), as Keys."""
    V = Vector
    first = dict(REST, l_fy=0.0, r_fy=0.0)
    return Keys(first, [
        (0, {}),
        (5, dict(pel=V((0, 0.04, -0.02)), tum_p=-4.0, r_lift=0.05, r_fy=0.04, l_sw=-25.0, r_sw=-25.0,
                 l_el=20.0, r_el=20.0)),                                              # a step back: it won't go
        (10, dict(pel=V((0, 0.10, -0.04)), hips_p=-8.0, tum_p=-14.0, chest_p=-4.0, head_p=-10.0, l_toe=18.0,
                  r_toe=20.0, r_lift=0.0, r_fy=0.02, l_sw=-140.0, l_out=30.0, l_el=20.0, r_sw=-60.0, r_out=40.0,
                  r_el=30.0)),                                                        # on his heels, windmilling
        (14, dict(pel=V((0, 0.14, -0.06)), tum_p=-18.0, l_toe=25.0, r_toe=26.0, l_sw=-70.0, l_out=40.0,
                  r_sw=-150.0, r_out=30.0)),
        (18, dict(pel=V((0, 0.20, -0.10)), hips_p=-14.0, tum_p=-24.0, head_p=-16.0, l_toe=32.0, r_toe=33.0,
                  l_sw=-150.0, l_out=30.0, r_sw=-80.0, r_out=38.0)),
        (21, dict(pel=V((0, 0.27, -0.17)), hips_p=-24.0, tum_p=-32.0, chest_p=-6.0, head_p=-20.0, l_toe=40.0,
                  r_toe=42.0, l_sw=-100.0, r_sw=-96.0, l_out=12.0, r_out=12.0, l_el=4.0, r_el=4.0)),  # grabs forward
        (TRIP_LANDS - 3, dict(pel=V((0, 0.42, -0.42)), hips_p=-52.0, tum_p=-58.0, head_p=-46.0, l_toe=55.0,
                              r_toe=60.0, l_lift=0.10, r_lift=0.18, l_fy=-0.02, r_fy=-0.04, l_sw=-125.0,
                              r_sw=-120.0, l_out=40.0, r_out=44.0)),                  # going over
        (TRIP_LANDS, dict(pel=V((0, 0.56, -0.71)), hips_p=-80.0, tum_p=-86.0, chest_p=2.0, neck_p=6.0, head_p=-78.0,
                          l_toe=70.0, r_toe=78.0, l_lift=0.32, r_lift=0.42, l_fy=-0.05, r_fy=-0.10, l_sw=-70.0,
                          r_sw=-80.0, l_out=76.0, r_out=80.0, l_el=10.0, r_el=14.0, knee_out=10.0)),  # flat on his back
        (TRIP_LANDS + 3, dict(pel=V((0, 0.57, -0.65)), head_p=-72.0, l_lift=0.36, r_lift=0.46)),      # a bounce
        (TRIP_LANDS + 8, dict(_lying(), l_toe=40.0, r_toe=46.0, l_lift=0.20, r_lift=0.24)),            # legs coming down
        (TRIP_FRAMES, dict(_lying())),
    ])


def get_up_clip(body):
    """get_up (see above), as Keys."""
    V = Vector
    sit = dict(pel=V((0, 0.50, -0.66)), hips_p=-36.0, tum_p=-14.0, chest_p=8.0, neck_p=2.0, head_p=4.0,
               knee_out=18.0, l_toe=8.0, r_toe=10.0, l_fy=-0.12, r_fy=-0.08, l_lift=0.0, r_lift=0.0,
               r_sw=30.0, r_out=24.0, r_el=6.0,                                 # his right arm props him behind
               l_sw=-165.0, l_out=26.0, l_el=118.0, l_twist=-20.0)              # his left hand on his head
    first = dict(REST, l_fy=0.0, r_fy=0.0)
    return Keys(first, [
        (0, dict(_lying())),
        (12, dict(sit, head_y=0.0)),                                             # sits up
        (20, dict(head_y=18.0, head_r=-6.0)),                                    # where's it gone?
        (28, dict(head_y=-16.0, head_r=5.0)),
        (34, dict(head_y=0.0, head_r=0.0)),
        (42, dict(pel=V((0, 0.24, -0.42)), hips_p=12.0, tum_p=38.0, chest_p=6.0, neck_p=-8.0, head_p=10.0,
                  knee_out=24.0, l_toe=0.0, r_toe=0.0, l_fy=0.0, r_fy=0.0, l_sw=-40.0, l_out=20.0, l_el=30.0,
                  l_twist=0.0, r_sw=-40.0, r_out=20.0, r_el=30.0)),               # feet under him, leaning in
        (50, dict(pel=V((0, 0.08, -0.22)), hips_p=12.0, tum_p=26.0, chest_p=4.0, neck_p=-4.0, head_p=6.0,
                  knee_out=14.0, l_sw=-20.0, r_sw=-20.0, l_el=20.0, r_el=20.0)),  # pushing up
        (GET_UP_FRAMES, dict(first)),
    ])


def cake_points(body, log=print):
    """Where the game puts the cake (23 Nov 2026): held, at the middle of his two palms on carry's frame 0, in his
    chest bone's (schiena's) space; and on his face as trip lands, a little above his nose, in his head bone's (testa's)
    space, and in his own (rig) space."""
    P, _ = body.solve(cycle_pose(body, 0.0, CARRY))
    palms = [body.delta(P, sd["hand"]) @ sd["palm"] for sd in body.side.values()]
    held = P["schiena"].inverted() @ ((palms[0] + palms[1]) / 2)
    keys = trip_clip(body)
    P, _ = body.solve(keyed_pose(body, keys, TRIP_LANDS))
    face_rest = Vector((0.0, body.front(0.0, 1.56) - 0.06, 1.56))            # a little in front of his nose, at rest
    face = body.delta(P, "testa") @ face_rest
    face_bone = P["testa"].inverted() @ face
    log("cake: held in schiena (%.4f, %.4f, %.4f); face in testa (%.4f, %.4f, %.4f), in rig (%.4f, %.4f, %.4f); "
        "palms %.3f apart" % (tuple(held) + tuple(face_bone) + tuple(face) + ((palms[0] - palms[1]).length,)))
    return held, face_bone, face


# --- stumble and stumble_up: the trip line (27 Nov 2026) --------------------------------------------------------------
# Asked for on 27 Nov 2026 with the raccoon's trip line (scripts/camp_trip.gd): "Tie it across a walkway ... The next
# camper to walk that way falls", then "Anyone who walks into it". Two clips each of the three figures keys (the
# fire keeper is a copy of the low-poly man), in place like the rest, worked out from each one's own measurements
# (prone below): how high his hips are, how long his legs and feet, how far his belly and chest stand out:
#   stumble     30 frames: walking, a foot catches behind him; he lurches forward a step, flings his arms out, pitches
#               over, catches himself on his hands and lands flat on his front, his feet behind him on their toes, his
#               head lifted off the ground; a bounce, and he lies there (he ends there; the game holds it a moment)
#   stumble_up  55 frames: from lying as stumble ends: pushes up on his arms, gets his knees under him, kneels up,
#               brings one foot forward and stands, and brushes the front of his legs off
STUMBLE_FRAMES, STUMBLE_UP_FRAMES = 30, 55


def prone(body):
    """Where things go for him lying on his front: his root moved (lying), his left hand on the ground beside his head
    (rig space; his right mirrors it), his toes' tip and how far up that lifts his heel, and his root moved for
    kneeling on all fours."""
    sd = body.side["l"]
    H = body.head("bacino").z
    sh = body.head(sd["arm"])
    hip, ankle = body.head(sd["thigh"]), sd["ankle"]
    leg = (ankle - hip).length
    front = -min(body.front(0.0, H + 0.10), body.front(0.0, sh.z - 0.12))      # how far his front stands out
    foot = sd["heel"].y - sd["toe"].y
    lying = Vector((0.0, -(leg * 0.92), -(H - front - 0.015)))
    shoulder_y = lying.y - (sh.z - H)
    hand = Vector((sh.x + 0.16, shoulder_y - 0.10, 0.03))
    kneel = Vector((0.0, -(body.B[sd["shin"]].length * 0.85), -(H - body.B[sd["thigh"]].length - 0.06)))
    return dict(lying=lying, hand=hand, toe=-62.0, lift=foot * math.sin(math.radians(62.0)), kneel=kneel)


def _palms_down(body, at):
    """Both hands flat on the ground at `at` (his left's; his right's mirrored), fingers forward."""
    out = {}
    for k, sd in body.side.items():
        out[k] = ("world", Vector((sd["s"] * at.x, at.y, at.z)), (Vector((sd["s"] * 0.15, -1.0, 0.0)), Vector((0, 0, -1))))
    return out


def _lying_pose(pr, flat, head_p):
    """Flat on his front (prone), his hands at `flat`, his elbows up and out, his head lifted head_p."""
    return dict(pel=pr["lying"], hips_p=88.0, tum_p=89.0, chest_p=0.0, neck_p=-6.0, head_p=head_p, head_y=0.0,
                l_toe=pr["toe"], r_toe=pr["toe"], l_lift=pr["lift"], r_lift=pr["lift"], l_fy=0.10, r_fy=0.14,
                knee_out=6.0, l_ik=1.0, r_ik=1.0, l_pole_w=0.0, r_pole_w=0.0, l_at=flat["l"], r_at=flat["r"],
                l_pole=Vector((0.8, 0.4, 2.0)), r_pole=Vector((-0.8, 0.4, 2.0)))


def stumble_clip(body):
    """stumble (see above), as Keys."""
    V = Vector
    pr = prone(body)
    ly, hand, toe, lift = pr["lying"], pr["hand"], pr["toe"], pr["lift"]
    first = dict(REST, l_fy=0.0, r_fy=0.0)
    catch = _palms_down(body, hand + V((0, -0.04, 0.10)))
    flat = _palms_down(body, hand)
    down = _lying_pose(pr, flat, 62.0)
    return Keys(first, [
        (0, {}),
        (3, dict(pel=V((0, -0.05, -0.01)), hips_p=6.0, tum_p=12.0, head_p=8.0, r_fy=0.12, r_lift=0.05, r_toe=-30.0,
                 l_fy=-0.08, l_lift=0.06, l_sw=-40.0, r_sw=-25.0, l_out=22.0, r_out=26.0, l_el=25.0, r_el=20.0)),  # caught
        (7, dict(pel=V((0, -0.26, -0.10)), hips_p=24.0, tum_p=34.0, head_p=16.0, l_fy=-0.30, l_lift=0.0,
                 r_fy=0.20, r_lift=0.20, r_toe=-50.0, l_sw=-100.0, r_sw=-85.0, l_out=14.0, r_out=18.0,
                 l_el=18.0, r_el=18.0)),                                                   # lurches, flinging his arms
        (11, dict(pel=V((0, ly.y * 0.78, ly.z * 0.55)), hips_p=56.0, tum_p=64.0, head_p=36.0, l_fy=-0.26, l_toe=-35.0,
                  l_lift=0.07, r_fy=0.18, r_lift=0.30, r_toe=-62.0, l_ik=1.0, r_ik=1.0, l_at=catch["l"],
                  r_at=catch["r"], l_pole=down["l_pole"], r_pole=down["r_pole"])),         # diving for the ground
        (14, dict(pel=V((0, ly.y * 0.95, ly.z * 0.88)), hips_p=78.0, tum_p=82.0, head_p=50.0, l_fy=0.0,
                  l_toe=toe, l_lift=lift, r_fy=0.10, r_toe=toe, r_lift=lift, l_at=flat["l"], r_at=flat["r"])),  # hands down
        (17, dict(down, head_p=70.0)),                                                     # flat on his front
        (20, dict(pel=ly + V((0, 0, 0.025)), head_p=56.0)),                                # a bounce
        (24, dict(down)),
        (STUMBLE_FRAMES, dict(down, head_p=60.0)),
    ])


def stumble_up_clip(body):
    """stumble_up (see above), as Keys."""
    V = Vector
    pr = prone(body)
    ly, hand, kn = pr["lying"], pr["hand"], pr["kneel"]
    first = dict(REST, l_fy=0.0, r_fy=0.0)
    flat = _palms_down(body, hand)
    back = _palms_down(body, hand + V((-0.04, 0.22, 0.0)))
    down = _lying_pose(pr, flat, 60.0)
    return Keys(first, [
        (0, dict(down)),
        (9, dict(pel=ly + V((0, 0.02, 0.14)), hips_p=84.0, tum_p=70.0, head_p=28.0)),     # pushes up on his arms
        (18, dict(pel=kn, hips_p=70.0, tum_p=74.0, head_p=24.0, knee_out=10.0, l_fy=0.04, r_fy=0.04,
                  l_at=back["l"], r_at=back["r"])),                                       # knees under him
        (27, dict(pel=kn + V((0, 0.06, 0.04)), hips_p=12.0, tum_p=8.0, chest_p=2.0, neck_p=0.0, head_p=6.0,
                  l_ik=0.0, r_ik=0.0, l_at=("fk",), r_at=("fk",), l_sw=-20.0, r_sw=-20.0, l_el=35.0, r_el=35.0,
                  l_out=10.0, r_out=10.0, l_pole=V(), r_pole=V())),                       # kneels up
        (36, dict(pel=V((0, -0.14, kn.z * 0.62)), hips_p=22.0, tum_p=26.0, head_p=10.0, l_fy=-0.36, l_toe=0.0,
                  l_lift=0.0, l_sw=-35.0, l_el=55.0)),                                    # a foot forward
        (44, dict(pel=V((0, -0.12, -0.05)), hips_p=6.0, tum_p=8.0, head_p=2.0, l_fy=-0.18, r_fy=-0.06, r_toe=0.0,
                  r_lift=0.0, knee_out=2.0, l_sw=-15.0, r_sw=-15.0, l_el=30.0, r_el=30.0)),  # stands
        (48, dict(pel=V((0, -0.04, -0.03)), tum_p=14.0, head_p=18.0, l_fy=-0.05, r_fy=0.0, l_sw=-28.0, r_sw=-12.0,
                  l_el=60.0, r_el=40.0, l_out=4.0, r_out=4.0)),                           # brushes himself off
        (51, dict(l_sw=-12.0, r_sw=-28.0, l_el=40.0, r_el=60.0)),
        (STUMBLE_UP_FRAMES, dict(first)),
    ])


# --- present: her birthday cake (7 Dec 2026) --------------------------------------------------------------------------
# For the song at the girl's chair (CHANGE-BRIEF.md, the revision of 7 Dec 2026, "the cake waits on the picnic table, and
# his laces are tied while they sing to her"): "He stands 1 m in front of her chair, facing her, holding the lit cake out
# to her (his new present clip)".
# For him alone, in place like the rest:
#   present  50 frames, looping (2 s): standing, his feet planted where they stand at rest and his knees soft, the cake
#            held at his chest exactly as in carry; he sways with the song, his weight over his left foot and then his
#            right once a loop, his hips and body rolling a few degrees with it, and gives at the knees on each of four
#            beats; his chest up, his head tilted down toward the cake and her, rolling with the sway and nodding on
#            the beats.
# His hands: carry's hold without its walk's arm swing, carried by his chest bone (schiena), which the game puts the
# cake on (CAKE_HELD). Each arm is solved to its hand's place and turn there, its elbow swung as carry's is, so the
# hands ride the chest through the sway and stay on the cake. present_hold prints how far they miss.
PRESENT_FRAMES = 50
PRESENT = dict(beats=4, sway=0.036, drop=-0.008, bob=0.010, fwd=-0.004, hips_roll=3.5, body_roll=3.0, twist=1.5,
               hips_p=-2.0, tum_p=0.5, chest_p=-2.5, neck_p=0.0, head_p=12.0, head_roll=5.0, head_lag=0.06,
               nod=2.5, knee_out=5.0)


def _carry_hold(body):
    """carry's hold with no swing of the arms: for each hand, (its palm's middle, in schiena's rest space; its turn from
    rest, relative to schiena's; its elbow's way out from the line shoulder to wrist, in schiena's turned space), and the
    middle of the two palms in schiena's own space (the cake's place)."""
    P, _ = body.solve(cycle_pose(body, 0.0, dict(CARRY, arm_swing=0.0)))
    Ds = body.delta(P, "schiena")
    Rs = Ds.to_3x3()
    out, palms = {}, []
    for k, sd in body.side.items():
        Dh = body.delta(P, sd["hand"])
        palm = Dh @ sd["palm"]
        palms.append(palm)
        S, E, W = P[sd["arm"]].translation, P[sd["fore"]].translation, P[sd["hand"]].translation
        Dn = (W - S).normalized(); Q = (E - S) - Dn * (E - S).dot(Dn)
        out[k] = (Ds.inverted() @ palm, Rs.inverted() @ Dh.to_3x3(), Rs.inverted() @ Q.normalized())
    return out, P["schiena"].inverted() @ ((palms[0] + palms[1]) / 2)


def _present_body(u, p):
    """present's body at loop phase u (no arms): see PRESENT."""
    V = Vector
    ph = math.tau * u
    s = math.sin(ph)                                         # +1: his weight over his left foot (+X), at u = 0.25
    beat = ((1 + math.cos(p["beats"] * ph)) / 2) ** 2        # 1 on each beat, the knees giving
    lag = math.sin(ph - math.tau * p["head_lag"])
    return dict(pel=V((p["sway"] * s, p["fwd"], p["drop"] - p["bob"] * beat)),
                hips_p=p["hips_p"], hips_r=-p["hips_roll"] * s,       # the hip over the unweighted leg dips
                tum_p=p["tum_p"], tum_r=p["body_roll"] * s,           # his body rolls over the weighted one
                tum_y=p["twist"] * s, chest_p=p["chest_p"], neck_p=p["neck_p"],
                head_p=p["head_p"] + p["nod"] * beat, head_r=p["head_roll"] * lag, head_y=0.0,
                knee_out=p["knee_out"])


def present_clip(body, p=None):
    """present (see above), as Keys, keyed on every frame, so frame PRESENT_FRAMES is frame 0 again."""
    p = dict(PRESENT, **(p or {}))
    hold, _ = _carry_hold(body)
    keys = []
    for f in range(PRESENT_FRAMES + 1):
        d = _present_body(f / PRESENT_FRAMES, p)
        P, _ = body.solve(keyed_pose(body, Keys(REST, [(0, d)]), 0))     # where his chest is on this frame
        Rs = body.delta(P, "schiena").to_3x3()
        for k, sd in body.side.items():
            pt, Rh, q = hold[k]
            y0 = body.rest[sd["hand"]].to_3x3().col[1].normalized()
            d[k + "_at"] = ("schiena", pt, (Rh @ y0, Rh @ sd["palm_n"]))
            d[k + "_ik"], d[k + "_pole_w"] = 1.0, 0.0
            d[k + "_pole"] = Rs @ q - sd["arm_q"]               # keyed_pose adds arm_q back: the elbow as carry's
        keys.append((f, d))
    return Keys(REST, keys)


def present_hold(body, keys, log=print):
    """How far present's hands miss their marks on his chest (carry's hold), and the middle of his palms is off the
    cake's place in carry (cake_points' CAKE_HELD), over the loop; and how far its last frame is from its first (the
    seam: animate keys the last frame as the first anyway)."""
    hold, _ = _carry_hold(body)
    P0, _ = body.solve(cycle_pose(body, 0.0, CARRY))
    cake = P0["schiena"].inverted() @ (sum((body.delta(P0, sd["hand"]) @ sd["palm"] for sd in body.side.values()),
                                           Vector()) / 2)
    miss = mid = short = 0.0
    first = None
    for f in range(PRESENT_FRAMES + 1):
        P, sh = body.solve(keyed_pose(body, keys, f))
        first = first or P
        short = max(short, sh)
        Ds = body.delta(P, "schiena")
        palms = []
        for k, sd in body.side.items():
            at = body.delta(P, sd["hand"]) @ sd["palm"]
            miss = max(miss, (at - Ds @ hold[k][0]).length)
            palms.append(at)
        mid = max(mid, (P["schiena"].inverted() @ ((palms[0] + palms[1]) / 2) - cake).length)
    seam = max(max(abs(a - b) for ra, rb in zip(first[n], P[n]) for a, b in zip(ra, rb)) for n in P)
    log("present: hands off their marks by at most %.2f mm, their middle off the cake's place (%.4f, %.4f, %.4f) by at "
        "most %.2f mm, arms short by %.2f mm; frame %d off frame 0 by at most %.1e" % (
            (miss * 1000,) + tuple(cake) + (mid * 1000, short * 1000, PRESENT_FRAMES, seam)))


# Extra key-posed clips, from a character's own script (see animate()). For him (23 Nov 2026): the cake's trip and
# get_up, and carry, a gait (EXTRA_GAITS). The low-poly man and the girl set their own CLIPS, so they key none of these.
# Since 27 Nov 2026 all three key stumble and stumble_up (TRIP_LINE_CLIPS), the other two's scripts adding them to theirs.
# Since 7 Dec 2026, his present (the birthday song).
TRIP_LINE_CLIPS = {"stumble": stumble_clip, "stumble_up": stumble_up_clip}
TRIP_LINE_LIST = [("stumble", STUMBLE_FRAMES, False), ("stumble_up", STUMBLE_UP_FRAMES, False)]
EXTRA_CLIPS = {"trip": trip_clip, "get_up": get_up_clip, **TRIP_LINE_CLIPS, "present": present_clip}
EXTRA_GAITS = {"carry": CARRY}
CLIPS += [("carry", CARRY["frames"], True), ("trip", TRIP_FRAMES, False), ("get_up", GET_UP_FRAMES, False)] + TRIP_LINE_LIST \
    + [("present", PRESENT_FRAMES, True)]


# --- climb: over the chase's stone (16 Dec 2026) -----------------------------------------------------------------
# The men stuck at the stone in the cake's chase (CHANGE-BRIEF.md, "the men climb the stone, and he rolls down to the
# road") climbed over it in bend; the author: "the animations for the humans to climb can be better", and from Claude
# Code's three ways, "Sit and swing over": hands on top, a hop up to sit on it, the legs swung over, a drop down.
#   climb  38 frames (1.52 s; the game plays it in its CLIMB, 1.5 s): hands onto the slab's near edge as he crouches,
#          a spring up and round onto it, sitting sideways on it with his knees up, a shuffle across, his legs lifted
#          and swung over its far edge, hanging, then a push off with his hands and a drop down onto his feet, knees
#          giving, and up.
# Not in place: the game carries him over the stone (camp_person.gd _stone_tick: his root lifted CLIMB_UP over the
# first and last CLIMB_RISE of the climb, and moved from where he was stuck, STONE_AT short of its line, to
# STONE_LAND past it, from halfway through the lift to halfway through the drop). So each point here is placed on
# the stone, at its numbers (STONE: chase_lane.gd SLAB_DEPTH and its top, SQUEEZE and SLAB_THICK over the floor), in
# "stone space": the rig's axes (his left +X, back +Y, up +Z) with the stone's line on the floor at the origin; and
# on each frame it is taken back to where the game has his root.
CLIMB_FRAMES = 38
STONE = dict(start=-0.78, land=0.80, rise=0.2, up=1.0, top=0.88, half=0.425)
CLIMB_SEAT = 0.08          # his hips over the slab's top as he sits on it (his seat a touch into it, so his hands reach)


def climb_root(u, st=None):
    """Where the game has his root on the stone, u through the climb (0..1): a stone-space point."""
    st = st or STONE
    def ss(a, b, t):
        return ease((t - a) / (b - a))
    r = st["rise"]
    along = st["start"] + (st["land"] - st["start"]) * ss(r * 0.5, 1.0 - r * 0.5, u)
    up = st["up"] * ss(0.0, r, u) * (1.0 - ss(1.0 - r, 1.0, u))
    return Vector((0.0, -along, up))


def _yawed(yaw, x, y):
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    return Vector((x * c - y * s, x * s + y * c, 0.0))


def climb_keys(body, st=None, seat=CLIMB_SEAT):
    """climb's key poses, each worked out to stone-space points for his hips, feet and hands, and their turns."""
    st = st or STONE
    top, H = st["top"], body.head("bacino").z
    hand_z = top + 0.02
    def foot_rest(k):
        sd = body.side[k]
        return (sd["heel"] + sd["toe"]) * 0.5
    # A key: f, hips (along, height), yaw, and how the feet and hands are placed:
    #   feet ("floor", along): standing where his root would be at that along; ("at", x, along, z): each at x out to
    #   its side (his left +); ("sit", out, fwd, z): out to its side and forward of his hips, turned with him
    #   hands ("top", x, along): on the slab's top at x out to its side; ("sit", out, fwd): beside his hips, turned
    #   with him; None: hanging (their weight w 0)
    K = [
        (0, dict(hip=(st["start"], H), yaw=0, hips_p=0, tum_p=0, head_p=0, head_y=0, knee_out=0, pitch=0, w=0,
                 feet=("floor", st["start"]), hands=None, sw=0, el=0)),
        (4, dict(hip=(st["start"] - 0.04, H - 0.10), hips_p=10, tum_p=28, head_p=25, w=1,
                 hands=("top", 0.22, -0.22))),                                             # hands on, crouching
        (8, dict(hip=(-0.40, top + 0.12), yaw=15, hips_p=25, tum_p=38, head_p=20, head_y=10,
                 feet=("at", 0.12, -0.64, 0.62))),                                         # the spring, knees up
        (10, dict(hip=(-0.22, top + 0.10), yaw=58, hips_p=8, tum_p=14, head_y=15,
                  feet=("at", 0.10, -0.46, top + 0.16), hands=("sit", 0.22, -0.02))),      # round onto it
        (12, dict(hip=(-0.10, top + seat), yaw=75, hips_p=-5, tum_p=8, head_p=10, head_y=20, knee_out=12,
                  feet=("sit", 0.10, 0.40, top), hands=("sit", 0.22, 0.05))),              # sitting on it
        (17, dict(hip=(0.05, top + seat), yaw=80, head_y=15)),                             # shuffles across
        (20, dict(hip=(0.10, top + seat), yaw=55, hips_p=-12, tum_p=-8, head_p=15, head_y=5, pitch=-10,
                  feet=("sit", 0.11, 0.42, top + 0.14))),                                  # legs up
        (23, dict(hip=(0.18, top + seat), yaw=15, hips_p=-6, tum_p=0, head_p=20, head_y=0, knee_out=8, pitch=-15,
                  feet=("at", 0.13, 0.64, top + 0.02))),                                   # and over its edge
        (26, dict(hip=(0.22, top + seat), yaw=5, pitch=-25, feet=("at", 0.13, 0.66, 0.48),
                  hands=("top", 0.27, 0.20))),                                             # hanging
        (30, dict(hip=(0.50, top - 0.02), yaw=0, hips_p=6, tum_p=12, head_p=25, pitch=-20,
                  feet=("at", 0.13, 0.78, 0.12), hands=("top", 0.27, 0.34))),              # pushes off
        (33, dict(hip=(st["land"] - 0.01, H - 0.22), hips_p=12, tum_p=22, head_p=10, knee_out=8, pitch=0, w=0,
                  feet=("floor", st["land"]), hands=None, sw=-25, el=30)),                 # lands, knees giving
        (38, dict(hip=(st["land"], H), hips_p=0, tum_p=0, head_p=0, knee_out=0, sw=0, el=0)),   # and up
    ]
    out, cur = [], {}
    for f, change in K:
        cur = dict(cur); cur.update(change)
        hip = Vector((0.0, -cur["hip"][0], cur["hip"][1]))
        yaw = cur["yaw"]
        key = dict(f=f, hip=hip, yaw=yaw, hips_p=cur["hips_p"], tum_p=cur["tum_p"], head_p=cur["head_p"],
                   head_y=cur["head_y"], knee_out=cur["knee_out"], w=cur["w"], sw=cur["sw"], el=cur["el"],
                   feet={}, foot_yaw={}, foot_p={}, hands={}, fingers={}, palms={}, poles={})
        for k, sd in body.side.items():
            s = sd["s"]
            ft = cur["feet"]
            if ft[0] == "floor":
                key["feet"][k] = foot_rest(k) + Vector((0.0, -ft[1], 0.0)); key["foot_yaw"][k] = 0.0; key["foot_p"][k] = 0.0
            elif ft[0] == "at":
                key["feet"][k] = Vector((s * ft[1], -ft[2], ft[3])); key["foot_yaw"][k] = yaw; key["foot_p"][k] = cur["pitch"]
            else:
                key["feet"][k] = Vector((hip.x, hip.y, 0.0)) + _yawed(yaw, s * ft[1], -ft[2]) + Vector((0, 0, ft[3]))
                key["foot_yaw"][k] = yaw; key["foot_p"][k] = cur["pitch"]
            hd = cur["hands"]
            if hd is None:
                key["hands"][k] = None
            elif hd[0] == "top":
                key["hands"][k] = Vector((s * hd[1], -hd[2], hand_z))
            else:
                key["hands"][k] = Vector((hip.x, hip.y, hand_z)) + _yawed(yaw, s * hd[1], -hd[2])
            key["fingers"][k] = _yawed(yaw, s * 0.25, -0.95) + Vector((0, 0, -0.15))      # forward, a little out
            key["palms"][k] = Vector((0, 0, -1))                                           # palm down on the stone
            key["poles"][k] = _yawed(yaw, s * 0.75, 0.55) + Vector((0, 0, 0.25))           # elbows out and back
        out.append(key)
    # a key with its hands hanging takes the places of the nearest key that has them, its weight 0 easing them off
    for i, key in enumerate(out):
        for k in body.side:
            if key["hands"][k] is None:
                near = min((j for j in range(len(out)) if out[j]["hands"][k] is not None), key=lambda j: abs(j - i))
                key["hands"][k] = out[near]["hands"][k]
    return out


def climb_pose(body, f, n, st=None):
    """One frame of climb: the keys eased through (pchip), then taken back from stone space to his root."""
    st = st or STONE
    keys = body._climb_keys
    fs = [kk["f"] for kk in keys]
    num = lambda name: pchip(fs, [kk[name] for kk in keys], f)
    vec = lambda get: Vector([pchip(fs, [get(kk)[i] for kk in keys], f) for i in range(3)])
    root = climb_root(f / n, st)
    yaw = num("yaw")
    pose = dict(turns={}, feet={}, arms={})
    t = pose["turns"]
    t["hips"] = [(X, num("hips_p")), (Z, yaw)]
    t["tum"] = [(X, num("tum_p")), (Z, yaw)]
    rest_hip = body.head("bacino")
    pose["pel"] = vec(lambda kk: kk["hip"]) - root - Vector((0.0, rest_hip.y, rest_hip.z))
    pose["head_world"] = [(X, num("head_p")), (Z, num("head_y"))]
    pose["knee_out"] = num("knee_out")
    w = clamp(num("w"))
    for k, sd in body.side.items():
        c_rest = (sd["heel"] + sd["toe"]) * 0.5
        c = vec(lambda kk: kk["feet"][k]) - root
        fy = pchip(fs, [kk["foot_yaw"][k] for kk in keys], f)
        fp = pchip(fs, [kk["foot_p"][k] for kk in keys], f)
        pose["feet"][k] = (Matrix.Translation(c) @ Matrix.Rotation(math.radians(fy), 4, Z)
                           @ Matrix.Rotation(math.radians(fp), 4, sd["lat"]) @ Matrix.Translation(-c_rest))
        t.setdefault("arm_" + k, []).append((X, num("sw")))
        t.setdefault("fore_" + k, []).append((sd["arm_n"], num("el")))
        if w <= 0.0:
            continue
        point = vec(lambda kk: kk["hands"][k]) - root
        qs = [hand_rot(body, k, kk["fingers"][k], kk["palms"][k]).to_quaternion() for kk in keys]
        for i in range(1, len(qs)):
            if qs[i].dot(qs[i - 1]) < 0: qs[i].negate()
        qv = Quaternion([pchip(fs, [q[i] for q in qs], f) for i in range(4)]).normalized()
        pole = (sd["arm_q"] * 0.5 + vec(lambda kk: kk["poles"][k]) * 0.5).normalized()
        def target(P, k=k, point=point, qv=qv, w=w):
            fk_pt, fk_R = resolve(body, P, k, ("fk",))
            return fk_pt.lerp(point, w), fk_R.to_quaternion().slerp(qv, w).to_matrix()
        pose["arms"][k] = dict(target=target, pole=pole)
    return pose


def climb_report(body, n=CLIMB_FRAMES, st=None, log=print):
    """Where climb's feet come against the stone: the lowest a heel or toe comes over its top while over it."""
    st = st or STONE
    low, at = 9.0, 0
    for f in range(n + 1):
        P, _ = body.solve(climb_pose(body, f, n, st))
        root = climb_root(f / n, st)
        for k, sd in body.side.items():
            for part in ("heel", "toe"):
                p = P[sd["foot"]] @ body.rest[sd["foot"]].inverted() @ sd[part] + root
                if abs(p.y) < st["half"] and p.z - st["top"] < low:
                    low, at = p.z - st["top"], f
    log("climb: feet over the stone's top while over it, at least %.0f mm (frame %d)" % (low * 1000, at))


CLIPS += [("climb", CLIMB_FRAMES, False)]


# --- pick_up: a thing picked up off the ground (19 Dec 2026) ----------------------------------------------------------
# CHANGE-BRIEF.md, "the town's people pick up what he drops"; the author: "when the donut is dropped or any item is
# dropped the npc who scared and made it drop should focus on the item dropped and get it the animation to featch it
# back from the ground is werid". Level 2's catcher (the camper) and cook (the low-poly man, animate_lowpoly_man.py,
# with his own PICK) took things back in bend, the hands-on-knees peer, the thing jumping up into a hand on his knee.
#   pick_up    40 frames: eyes on it, he squats and reaches down with one hand to PICK["grip"] on the ground; his hand's
#              on it at PICK_GRIP_FRAME (the game's grip, town_person.gd `pick_grip`), he lifts it and straightens up
#              holding it in front of his belly. The camper's is his left hand (PICK["hand"]): he's the catcher in the
#              game, his net in his right, which he keeps up at his side (PICK["other"] "up", PICK["up_at"]) so the
#              net's foot stays off the ground; the low-poly man's his right, his left on his knee.
# In place, as the rest; the game stands him so that PICK["grip"] is where the thing lies. PICK's places are given for a
# right-handed pick, and mirrored across for a left-handed one.
PICK_FRAMES = 40
PICK_GRIP_FRAME = 15
PICK = dict(grip=Vector((-0.16, -0.42, 0.07)), pel=Vector((-0.04, 0.14, -0.52)), hips_p=32.0, tum_p=74.0,
            chest_p=12.0, neck_p=-18.0, head_p=44.0, knee_out=38.0, knee_z=0.07, hold_z=1.10, hold_in=0.075,
            lift=Vector((0.0, 0.12, 0.26)), up=0.75, hand="l", other="up", up_at=Vector((0.30, -0.22, 0.88)))


def pick_up_clip(body):
    """pick_up (see above), as Keys: the hand places measured on him (the front of his knee and of his belly)."""
    h = PICK.get("hand", "r")
    o = "l" if h == "r" else "r"
    m = 1.0 if h == "r" else -1.0
    def mx(v):
        return Vector((v.x * m, v.y, v.z))
    if PICK.get("other", "knee") == "up":
        other = ("world", mx(PICK["up_at"]), (mx(Vector((0.1, -0.9, -0.4))), mx(Vector((-0.9, 0.0, 0.1)))))  # up at his side
    else:
        sd = body.side[o]
        x = body.tail(sd["thigh"]).x
        z = body.tail(sd["thigh"]).z + PICK["knee_z"]
        other = (sd["thigh"], Vector((x, body.front(x, z) - 0.012, z)),
                 (Vector((-sd["s"] * 0.25, -0.75, -0.6)), Vector((0, 0.3, -1))))       # fingers over the knee, palm down
    belly = body.front(0.0, PICK["hold_z"])
    hold = ("schiena", mx(Vector((-0.06, belly - PICK["hold_in"], PICK["hold_z"] + 0.02))),
            (mx(Vector((0.85, -0.2, 0.45))), mx(Vector((0.2, 0.1, 1.0)))))              # in front of his belly
    ground = ("world", mx(PICK["grip"]), (mx(Vector((0.05, -0.35, -0.94))), mx(Vector((0.95, 0.1, -0.1)))))
    lift = ("world", mx(PICK["grip"] + PICK["lift"]), (mx(Vector((0.05, -0.45, -0.89))), mx(Vector((0.95, 0.1, -0.1)))))
    squat = {"pel": mx(PICK["pel"]), "hips_p": PICK["hips_p"], "hips_y": -5.0 * m, "tum_p": PICK["tum_p"],
             "tum_y": -8.0 * m, "tum_r": -6.0 * m, "chest_p": PICK["chest_p"], "neck_p": PICK["neck_p"],
             "head_p": PICK["head_p"], "knee_out": PICK["knee_out"],
             h + "_ik": 1.0, h + "_pole_w": 0.8, h + "_at": ground, o + "_ik": 1.0, o + "_pole_w": 1.0, o + "_at": other}
    up = mx(PICK["pel"] * PICK["up"])
    return Keys(REST, [
        (0, {}),
        (4, dict(pel=Vector((0, 0.0, -0.01)), tum_p=5.0, head_p=26.0,                      # eyes on it (his other
                 **({o + "_ik": 1.0, o + "_pole_w": 1.0, o + "_at": other}                  # hand up already, if
                    if PICK.get("other", "knee") == "up" else {}))),                        # it's to stay up)
        (PICK_GRIP_FRAME, squat),                                                           # down, his hand on it
        (18, dict(pel=mx(PICK["pel"]) + Vector((0, 0, 0.005)))),                            # closes on it
        (24, {"pel": up, "hips_p": PICK["hips_p"] * PICK["up"], "tum_p": PICK["tum_p"] * (PICK["up"] + 0.05),
              "head_p": 34.0, h + "_at": lift}),                                            # lifts it
        (32, {"pel": Vector((0, 0.01, -0.02)), "hips_p": 2.0, "hips_y": 0.0, "tum_p": 4.0, "tum_y": 0.0, "tum_r": 0.0,
              "chest_p": 0.0, "neck_p": 2.0, "head_p": 20.0, "knee_out": 2.0, h + "_at": hold, h + "_pole_w": 0.3,
              o + "_ik": 0.0, o + "_pole_w": 0.0, o + "_at": ("fk",)}),                       # up, holding it to him
        (PICK_FRAMES, dict(pel=Vector(), hips_p=0.0, neck_p=0.0, head_p=12.0, knee_out=0.0)),
    ])


EXTRA_CLIPS["pick_up"] = pick_up_clip
CLIPS += [("pick_up", PICK_FRAMES, False)]


# --- swing and tug: the catcher's net, slammed down and tugged free (20 Dec 2026) -------------------------------------
# CHANGE-BRIEF.md, "the catcher swings his net, and he dodges it"; the author, of Claude Code's ideas for the net,
# "Dodge his swing". Level 2's catcher (the camper) carries a butterfly net in his right hand (scripts/officer.gd); the
# game turns the net with his arm, from carried upright to raised overhead to aimed down at where it lands, and keeps
# its hoop there while he tugs it free. These key only his body; in place, as the rest.
#   swing   25 frames: he raises the net in his right hand up over his head, leaning back (to SWING_RAISED), and slams
#           it down ahead of him (SWING_LAND, 0.6 s in: the game's WIND), bent forward over it, then holds there.
#   tug     25 frames, looping: bent over the net stuck on the ground, he tugs at it twice, leaning back on each pull;
#           his torch, in his left hand, points down at the ground.
# SWING["slam"] is where his right hand is as the net lands (rig space: his right is -x, ahead is -y); the game stands
# him so the hoop lands on its ring from there (officer.gd SLAM_HAND, measured on the rig in the game).
SWING_FRAMES = 25
SWING_RAISED = 11
SWING_LAND = 15
TUG_FRAMES = 25
SWING = dict(raised=Vector((-0.20, 0.10, 1.82)), slam=Vector((-0.16, -0.50, 0.86)),
             pulled=Vector((-0.15, -0.37, 0.98)), torch=Vector((0.22, -0.34, 0.80)))


def _bent(**kw):
    """Bent forward over the net on the ground."""
    return dict(dict(pel=Vector((0.0, -0.05, -0.14)), hips_p=14.0, tum_p=30.0, chest_p=8.0, neck_p=-6.0,
                     head_p=30.0, knee_out=12.0), **kw)


def swing_clip(body):
    """swing (see above), as Keys."""
    up = ("world", SWING["raised"], (Vector((0.0, 0.1, 1.0)), Vector((1.0, 0.0, 0.0))))
    mid = ("world", (SWING["raised"] + SWING["slam"]) * 0.5 + Vector((0.0, -0.18, 0.12)),
           (Vector((0.0, -0.8, 0.6)), Vector((1.0, 0.0, 0.0))))
    down = ("world", SWING["slam"], (Vector((0.0, -0.6, -0.8)), Vector((1.0, 0.0, 0.0))))
    torch = dict(l_sw=-30.0, l_el=50.0, l_out=8.0)
    return Keys(REST, [
        (0, dict(torch)),
        (6, dict(pel=Vector((0.0, 0.02, -0.01)), tum_p=-5.0, chest_p=-3.0, head_p=4.0,
                 r_ik=1.0, r_pole_w=0.5, r_at=up)),                                        # up it goes
        (SWING_RAISED, dict(pel=Vector((0.0, 0.05, -0.03)), hips_p=-4.0, tum_p=-12.0, chest_p=-6.0, head_p=12.0,
                            knee_out=4.0)),                                                # over his head, leaning back
        (13, dict(pel=Vector((0.0, 0.0, -0.06)), hips_p=4.0, tum_p=8.0, chest_p=2.0, head_p=20.0, r_at=mid)),
        (SWING_LAND, _bent(r_at=down, r_pole_w=0.7)),                                       # slammed down
        (18, dict(pel=Vector((0.0, -0.055, -0.155)))),
        (SWING_FRAMES, _bent(r_at=down)),
    ])


def tug_clip(body):
    """tug (see above), as Keys: the same pose at its two ends, so it loops."""
    down = ("world", SWING["slam"], (Vector((0.0, -0.6, -0.8)), Vector((1.0, 0.0, 0.0))))
    pulled = ("world", SWING["pulled"], (Vector((0.0, -0.45, -0.89)), Vector((1.0, 0.0, 0.0))))
    pulled2 = ("world", SWING["pulled"] + Vector((0.01, -0.02, -0.02)), (Vector((0.0, -0.5, -0.86)),
               Vector((1.0, 0.0, 0.0))))
    torch = ("world", SWING["torch"], (Vector((0.05, -0.35, -0.94)), Vector((-1.0, 0.0, 0.0))))
    base = _bent(r_ik=1.0, r_pole_w=0.7, r_at=down, l_ik=1.0, l_pole_w=0.6, l_at=torch)
    lean = dict(pel=Vector((0.0, -0.02, -0.12)), hips_p=10.0, tum_p=18.0, head_p=24.0)
    return Keys(REST, [
        (0, base),
        (6, dict(lean, r_at=pulled)),                                                     # a pull
        (12, _bent(r_at=down)),
        (18, dict(lean, r_at=pulled2, tum_p=20.0)),                                       # and another
        (TUG_FRAMES, _bent(r_at=down)),
    ])


EXTRA_CLIPS["swing"] = swing_clip
EXTRA_CLIPS["tug"] = tug_clip
CLIPS += [("swing", SWING_FRAMES, False), ("tug", TUG_FRAMES, True)]


# --- low_swing: the catcher's net swept low along the ground (20 Dec 2026) -----------------------------------------------
# CHANGE-BRIEF.md, "the catcher's fight, read his swings", piece 2. He crouches with the net held low behind him at his
# right (LOW_SET, the game's LOW_WIND, 0.7 s), then sweeps it round in front of him, low, from his right to his left
# (LOW_SET to LOW_DONE, the game's LOW_PASS, 0.4 s), following through, and holds. The game turns the net (officer.gd):
# these key only his body; in place, as the rest.
LOW_FRAMES = 36
LOW_SET = 17
LOW_DONE = 27
LOW = dict(back=Vector((-0.42, 0.22, 0.75)), front=Vector((-0.05, -0.40, 0.72)), through=Vector((0.22, -0.28, 0.78)))


def low_swing_clip(body):
    """low_swing (see above), as Keys."""
    hand = lambda at, fingers: ("world", at, (fingers, Vector((1.0, 0.0, 0.0))))
    crouch = dict(pel=Vector((0.0, 0.03, -0.18)), hips_p=10.0, tum_p=16.0, chest_p=4.0, head_p=14.0, knee_out=12.0)
    torch = dict(l_sw=-30.0, l_el=50.0, l_out=8.0)
    return Keys(REST, [
        (0, dict(torch, chest_y=0.0)),
        (8, dict(crouch, r_ik=1.0, r_pole_w=0.5, r_at=hand(LOW["back"], Vector((-0.4, 0.4, -0.8))))),   # down, net back
        (LOW_SET, dict(crouch, tum_y=-18.0, chest_y=-6.0, r_at=hand(LOW["back"] + Vector((-0.03, 0.04, 0.0)),
                                                                  Vector((-0.5, 0.5, -0.7))))),           # wound up
        ((LOW_SET + LOW_DONE) // 2, dict(crouch, tum_y=0.0, chest_y=0.0, r_at=hand(LOW["front"], Vector((0.0, -0.6, -0.8))))),
        (LOW_DONE, dict(crouch, tum_y=20.0, chest_y=8.0, r_at=hand(LOW["through"], Vector((0.6, -0.3, -0.75))))),  # through
        (LOW_FRAMES, dict(crouch, tum_y=16.0, chest_y=6.0, r_at=hand(LOW["through"], Vector((0.6, -0.3, -0.75))))),
    ])


EXTRA_CLIPS["low_swing"] = low_swing_clip
CLIPS += [("low_swing", LOW_FRAMES, False)]


# --- lunge: the catcher's net jabbed out head-high (20 Dec 2026) ---------------------------------------------------------
# CHANGE-BRIEF.md, "the catcher's fight, read his swings", piece 3. He draws the net back to his shoulder, aimed, his
# left foot forward (LUNGE_SET, the game's LUNGE_WIND, 0.6 s), then lunges, jabbing it out ahead of him head-high
# (LUNGE_SET to LUNGE_DONE, the game's JAB, 0.2 s), overreaching, and holds. The game turns the net and carries him on
# the lunge's step (officer.gd): these key only his body; in place, as the rest.
LUNGE_FRAMES = 32
LUNGE_SET = 15
LUNGE_DONE = 20
LUNGE = dict(back=Vector((-0.30, 0.22, 1.12)), out=Vector((-0.12, -0.52, 1.04)))


def lunge_clip(body):
    """lunge (see above), as Keys."""
    hand = lambda at, fingers: ("world", at, (fingers, Vector((1.0, 0.0, 0.0))))
    torch = dict(l_sw=-30.0, l_el=50.0, l_out=8.0)
    drawn = dict(pel=Vector((0.0, 0.04, -0.04)), hips_p=-2.0, tum_p=-6.0, tum_y=-16.0, chest_y=-8.0, head_p=2.0,
                 head_y=12.0, l_fy=-0.16, r_fy=0.08)
    lunged = dict(pel=Vector((0.0, -0.10, -0.10)), hips_p=8.0, tum_p=16.0, tum_y=10.0, chest_y=4.0, head_p=-6.0,
                  head_y=0.0, l_fy=-0.32, r_fy=0.18, knee_out=4.0)
    return Keys(REST, [
        (0, dict(torch, tum_y=0.0, chest_y=0.0, head_y=0.0)),
        (8, dict(drawn, r_ik=1.0, r_pole_w=0.5, r_at=hand(LUNGE["back"], Vector((0.0, -0.45, -0.89))))),  # drawn back
        (LUNGE_SET, dict(drawn, tum_y=-20.0, r_at=hand(LUNGE["back"] + Vector((-0.02, 0.04, 0.0)),
                                                      Vector((0.0, -0.4, -0.92))))),                     # aimed
        (LUNGE_DONE, dict(lunged, r_at=hand(LUNGE["out"], Vector((0.0, -0.6, -0.8))))),                  # jabbed out
        (LUNGE_FRAMES, dict(lunged, tum_p=20.0, r_at=hand(LUNGE["out"] + Vector((0.0, -0.02, -0.03)),
                                                          Vector((0.0, -0.6, -0.8))))),                  # overreached
    ])


EXTRA_CLIPS["lunge"] = lunge_clip
CLIPS += [("lunge", LUNGE_FRAMES, False)]


# --- take_wave: home at last, the beanie taken back (20 Dec 2026) ---------------------------------------------------------
# CHANGE-BRIEF.md, "the beanie given back at his tree, and then \"The End?\"" (the author: "he gives him his beanie back,
# and the guy waves him goodbye"; "Yes, new clips"). Standing, up from his kneel, he leans down and takes the beanie the
# raccoon holds up to him in his right hand (TAKE_FRAME, at TAKE_AT), brings it up and onto his head (ON_HEAD_FRAME, his
# hand on his crown, carried by his head bone), and waves the raccoon goodbye up his tree, his right hand up high
# (WAVE_FROM to WAVE_TILL, three waves), then stands. The game moves the beanie from the raccoon's paws into his hand,
# then swaps his cap for his own beanie on his head (scripts/home_ending.gd, catcher_wear.gd). In place, as the rest.
TAKE_FRAMES = 100
TAKE_FRAME = 20
ON_HEAD_FRAME = 44
WAVE_FROM = 56
WAVE_TILL = 90
TAKE_AT = Vector((-0.08, -0.39, 0.88))


def take_wave_clip(body):
    """take_wave (see above), as Keys."""
    V = Vector
    hand = lambda at, fingers: ("world", at, (fingers, V((1.0, 0.0, 0.0))))
    top = body.tail("testa")
    crown = ("testa", V((top.x - 0.06, top.y - 0.08, top.z - 0.04)), (V((0.2, -0.3, -0.93)), V((1.0, 0.0, 0.0))))
    lean = dict(pel=V((0.0, -0.03, -0.07)), hips_p=16.0, tum_p=20.0, chest_p=4.0, head_p=24.0)
    up = V((-0.36, -0.12, 1.66))
    keys = [
        (0, dict(tum_p=0.0, chest_p=0.0, head_p=0.0, head_y=0.0)),
        (12, dict(lean, r_ik=1.0, r_pole_w=0.5, r_at=hand(TAKE_AT + V((0.0, 0.0, 0.06)), V((0.0, -0.6, 0.8))))),
        (TAKE_FRAME, dict(lean, r_at=hand(TAKE_AT, V((0.0, -0.5, 0.86))))),                     # takes it
        (32, dict(pel=V(), hips_p=2.0, tum_p=2.0, chest_p=0.0, head_p=6.0,
                  r_at=hand(V((-0.14, -0.30, 1.30)), V((0.0, -0.3, 0.95))))),                    # bringing it up
        (ON_HEAD_FRAME, dict(head_p=-4.0, r_at=crown)),                                         # onto his head
        (50, dict(head_p=0.0, r_at=hand(V((-0.30, -0.12, 1.35)), V((0.0, 0.0, 1.0))))),
    ]
    waves = 3
    for i in range(waves * 2 + 1):
        f = WAVE_FROM + round((WAVE_TILL - WAVE_FROM) * i / (waves * 2))
        side = 0.10 if i % 2 else -0.06
        keys.append((f, dict(head_p=-8.0, head_y=-10.0, r_at=hand(up + V((side, 0.0, 0.0)), V((0.0, 0.1, 1.0))))))
    keys.append((TAKE_FRAMES, dict(head_p=0.0, head_y=0.0, r_ik=0.0, r_pole_w=0.0, r_at=("fk",))))
    return Keys(REST, keys)


EXTRA_CLIPS["take_wave"] = take_wave_clip
CLIPS += [("take_wave", TAKE_FRAMES, False)]


# --- kneel: home at last, the carrier opened under the raccoon's tree (20 Dec 2026) -----------------------------------
# CHANGE-BRIEF.md, "the city's finale", step 4 (STORYBOARD.md panel 14: "kneels under the raccoon's tree and opens the
# animal-control carrier, with the bandit's beanie photo on his phone"); the author, of Claude Code's options, "A kneel
# clip of his own". The camper (the catcher, in his uniform) kneels beside the carrier, on its right as he faces the
# way its door does, so the door swings up and open ahead of him, clear of him (his arm reaches 0.59 m: from a kneel his
# hand can't get down to the door's foot, so he takes it halfway down its near edge).
#   kneel  100 frames (4 s): down on his right knee, his left foot forward (KNEEL_DOWN); he leans in and his left hand
#          takes the carrier's door at the middle of its near edge (KNEEL_DOOR) and swings it up and open, ahead of him,
#          along its arc about its hinge (KNEEL_OPEN), then rests on his left knee; his phone comes up in his right hand
#          in front of him, and he looks at it (KNEEL_PHONE); he holds it out ahead, toward where the raccoon's gone, as
#          if to check it's him (KNEEL_SHOW); he gets up (KNEEL_RISE) and stands.
# KNEEL["carrier"] is where the carrier's middle is, rig space (his left is +x, ahead is -y), its door end KNEEL["door_y"]
# ahead, hinged KNEEL["hinge"] up along its top; KNEEL["grip"] how far below the hinge his hand takes the door. The game
# sets the carrier down there (scripts/home_ending.gd) and opens its door over the same frames (van_trap.gd). In place,
# as the rest.
KNEEL_FRAMES = 100
KNEEL_DOWN = 18
KNEEL_DOOR = 30
KNEEL_OPEN = 40
KNEEL_PHONE = 54
KNEEL_SHOW = 70
KNEEL_RISE = 84
KNEEL = dict(carrier=Vector((0.62, 0.20, 0.0)), door_y=-0.30, hinge=0.75, grip=0.39, edge=0.30, open=1.35,
             phone=Vector((-0.10, -0.36, 1.02)), show=Vector((0.02, -0.56, 0.86)), back_fy=0.32, front_fy=-0.38,
             up=0.008)


def kneel_door(a):
    """Where his left hand is on the carrier's door, its near edge KNEEL["grip"] below the hinge, the door swung up
    `a` radians about its hinge (0 shut): rig space."""
    k = KNEEL
    x = k["carrier"].x - k["edge"]
    return Vector((x, k["door_y"] - k["grip"] * math.sin(a), k["hinge"] - k["grip"] * math.cos(a)))


def kneel_clip(body):
    """kneel (see above), as Keys: down on his right knee, his hands' places in rig space."""
    V = Vector
    pr = prone(body)
    first = dict(REST, l_fy=0.0, r_fy=0.0)
    down = V((0.0, 0.0, pr["kneel"].z + KNEEL["up"]))
    knelt = dict(pel=down, hips_p=8.0, tum_p=10.0, chest_p=2.0, neck_p=-4.0, head_p=26.0, knee_out=5.0,
                 r_fy=KNEEL["back_fy"], r_toe=pr["toe"], r_lift=pr["lift"], l_fy=KNEEL["front_fy"], l_toe=0.0,
                 l_lift=0.0)
    op = KNEEL["open"]
    door = ("world", kneel_door(0.0), (V((0.3, -0.2, -0.93)), V((0.95, 0.0, 0.2))))      # fingers round its edge
    door_mid = ("world", kneel_door(op * 0.5), (V((0.3, -0.6, -0.74)), V((0.95, 0.0, 0.2))))
    door_up = ("world", kneel_door(op), (V((0.3, -0.95, -0.1)), V((0.95, 0.0, 0.2))))    # swung up and open
    sd = body.side["l"]
    x = body.tail(sd["thigh"]).x
    knee = (sd["thigh"], V((x, body.front(x, body.tail(sd["thigh"]).z + 0.05) - 0.012,
                            body.tail(sd["thigh"]).z + 0.05)), (V((0.0, -0.75, -0.6)), V((0, 0.3, -1))))  # on his knee
    phone = ("world", KNEEL["phone"], (V((0.05, -0.3, 0.95)), V((0.0, 1.0, 0.2))))        # up, its screen to him
    show = ("world", KNEEL["show"], (V((0.0, -0.4, 0.9)), V((0.0, -1.0, 0.1))))           # out, its screen to it
    return Keys(first, [
        (0, {}),
        (8, dict(pel=V((0.0, -0.02, -0.12)), hips_p=6.0, tum_p=6.0, head_p=16.0, l_fy=-0.20, l_lift=0.08,
                 r_fy=0.14, r_toe=-30.0, r_lift=0.04)),                                     # a step, going down
        (KNEEL_DOWN, dict(knelt)),                                                          # down on his knee
        (24, dict(hips_p=14.0, tum_p=28.0, head_p=36.0, head_y=10.0, l_ik=1.0, l_pole_w=0.8,
                  l_at=("world", kneel_door(0.0) + V((-0.04, 0.06, 0.10)), door[2]))),      # leans in, reaching
        (KNEEL_DOOR, dict(hips_p=16.0, tum_p=34.0, chest_p=4.0, head_p=40.0, l_at=door)),   # takes the door
        ((KNEEL_DOOR + KNEEL_OPEN) // 2, dict(hips_p=12.0, tum_p=26.0, head_p=34.0, l_at=door_mid)),
        (KNEEL_OPEN, dict(hips_p=12.0, tum_p=26.0, chest_p=4.0, head_p=26.0, head_y=0.0, l_at=door_up)),  # open
        (46, dict(tum_p=10.0, head_p=24.0, l_at=knee, l_pole_w=0.4)),                       # his hand to his knee
        (KNEEL_PHONE, dict(tum_p=6.0, chest_p=0.0, neck_p=4.0, head_p=22.0, r_ik=1.0, r_pole_w=0.6,
                           r_at=phone)),                                                    # his phone up, looking
        (62, dict(head_p=24.0, head_y=-6.0)),
        (KNEEL_SHOW, dict(tum_p=12.0, head_p=28.0, head_y=0.0, r_at=show)),                 # held out to the carrier
        (78, dict(head_p=20.0, r_at=("world", KNEEL["show"] + V((0.0, 0.08, 0.05)), show[2]))),
        (KNEEL_RISE, dict(tum_p=14.0, head_p=10.0, l_ik=0.0, l_pole_w=0.0, l_at=("fk",), r_ik=0.0,
                          r_pole_w=0.0, r_at=("fk",), l_sw=-20.0, r_sw=-20.0, l_el=30.0, r_el=30.0)),  # hands off
        (92, dict(pel=V((0.0, -0.02, -0.14)), hips_p=10.0, tum_p=12.0, head_p=8.0, r_fy=0.10, r_toe=-10.0,
                  r_lift=0.02, l_fy=-0.10, l_lift=0.0, knee_out=4.0)),                      # pushing up
        (KNEEL_FRAMES, dict(first)),                                                       # standing
    ])


def kneel_report(body, log=print):
    """kneel: where his right knee is down on the ground, his shoes, and how near his hands come to their places."""
    keys = kneel_clip(body)
    P, short = body.solve(keyed_pose(body, keys, KNEEL_DOWN + 4))
    sd = body.side["r"]
    knee = P[sd["shin"]].translation
    log("kneel: knelt, his right knee %.3f m up at y %.3f, limbs short by %.1f mm" % (knee.z, knee.y, short * 1000))
    worst = 0.0
    for f, k in ((KNEEL_DOOR, "l"), ((KNEEL_DOOR + KNEEL_OPEN) // 2, "l"), (KNEEL_OPEN, "l"), (KNEEL_PHONE, "r"),
                 (KNEEL_SHOW, "r")):
        P, short = body.solve(keyed_pose(body, keys, f))
        worst = max(worst, short)
        log("kneel: frame %d, his %s hand short of its place by %.1f mm" % (f, "left" if k == "l" else "right",
                                                                           short * 1000))
    return worst


EXTRA_CLIPS["kneel"] = kneel_clip
CLIPS += [("kneel", KNEEL_FRAMES, False)]



def animate(rig, body, only=None, log=print):
    """Key the actions in CLIPS on rig (replacing any of the same names, TiZeta's walk among them), each parked in a
    muted NLA track so the glTF exporter finds them all; the rig is left at rest with no action."""
    for pb in rig.pose.bones:
        pb.location = (0, 0, 0); pb.rotation_mode = "QUATERNION"; pb.rotation_quaternion = (1, 0, 0, 0); pb.scale = (1, 1, 1)
    b = Body(rig, body)
    bend, take = clips(b)
    poses = {"walk": lambda f, n: cycle_pose(b, f / n, WALK), "run": lambda f, n: cycle_pose(b, f / n, RUN),
             "bend": lambda f, n: keyed_pose(b, bend, f), "take_away": lambda f, n: keyed_pose(b, take, f),
             "dance": lambda f, n: dance_pose(b, f / n, DANCE)}
    reacts = react_clips(b, REACT)
    for name, keys in reacts.items():
        poses[name] = lambda f, n, keys=keys: keyed_pose(b, keys, f)
    # Extra key-posed clips a character's own script adds (EXTRA_CLIPS, name -> a function of the body that returns
    # its Keys); none here. Added on 22 Nov 2026 for the girl's sit (animate_simple_girl.py).
    built = {}
    for name, make in EXTRA_CLIPS.items():
        keys = built[name] = make(b)
        poses[name] = lambda f, n, keys=keys: keyed_pose(b, keys, f)
    if "present" in built and (not only or "present" in only):
        present_hold(b, built["present"], log)
    # Extra gaits (EXTRA_GAITS, name -> a gait like WALK), looping as walk does: his carry (23 Nov 2026).
    for name, g in EXTRA_GAITS.items():
        poses[name] = lambda f, n, g=g: cycle_pose(b, f / n, g)
    if any(name == "trip" for name, _, _ in CLIPS) and (not only or "trip" in only or "carry" in only):
        cake_points(b, log)
    if any(name == "climb" for name, _, _ in CLIPS):
        # climb (16 Dec 2026): the keys worked out once on him, then each frame from them
        b._climb_keys = climb_keys(b)
        poses["climb"] = lambda f, n: climb_pose(b, f, n)
    if any(name == "hammer" for name, _, _ in CLIPS) and (not only or "hammer" in only):
        hammer = hammer_clip(b)
        poses["hammer"] = lambda f, n: keyed_pose(b, hammer, f)
        mallet_grip(b, log)
    ad = rig.animation_data or rig.animation_data_create()
    ad.action = None
    for t in list(ad.nla_tracks):
        ad.nla_tracks.remove(t)
    PB = rig.pose.bones
    for name, frames, loop in CLIPS:
        if only and name not in only:
            continue
        old = bpy.data.actions.get(name)
        if old:
            bpy.data.actions.remove(old)
        act = bpy.data.actions.new(name)
        act.use_fake_user = True
        ad.action = act
        prev, worst = {}, 0.0
        for f in range(frames + 1):
            P, short = b.solve(poses[name](f % frames if loop else f, frames))
            worst = max(worst, short)
            for n, (loc, q) in b.channels(P).items():
                if n in prev and q.dot(prev[n]) < 0:
                    q.negate()
                prev[n] = q
                pb = PB[n]
                pb.rotation_quaternion = q
                pb.keyframe_insert("rotation_quaternion", frame=f, group=n)
                if not b.B[n].use_connect:
                    pb.location = loc
                    pb.keyframe_insert("location", frame=f, group=n)
        act.use_frame_range = True
        act.frame_start, act.frame_end = 0, frames
        act.use_cyclic = loop
        log("action %-9s %3d frames%s, limbs short of their targets by at most %.1f mm" % (
            name, frames, " (loops)" if loop else "", worst * 1000))
    ad.action = None
    for name, frames, loop in CLIPS:
        act = bpy.data.actions.get(name)
        if act:
            tr = ad.nla_tracks.new(); tr.name = name
            tr.strips.new(name, 0, act); tr.mute = True
    for pb in PB:
        pb.location = (0, 0, 0); pb.rotation_quaternion = (1, 0, 0, 0); pb.scale = (1, 1, 1)
    bpy.context.scene.render.fps = FPS
    bpy.context.scene.frame_set(0)
    for name, g in (("walk", WALK), ("run", RUN)):
        if g.get("natural") and (not only or name in only):
            natural_report(b, g, name, log)
    if any(c[0] == "climb" for c in CLIPS) and (not only or "climb" in only):
        climb_report(b, log=log)
    if any(c[0] == "kneel" for c in CLIPS) and (not only or "kneel" in only):
        kneel_report(b, log=log)
    if DANCE.get("natural") and (not only or "dance" in only):
        natural_dance_report(b, DANCE, log)
    for name, frames in (("look_about", LOOK_FRAMES), ("confused", CONFUSED_FRAMES)):
        if any(c[0] == name for c in CLIPS) and (not only or name in only):
            look_report(b, reacts[name], name, frames, log)
    return b


# The .glb: as prepare_chubby.py exported him (+Y up, his texture, his 20 bones, skinned, his body and his beanie), with
# the four actions sampled on every frame.
# export_apply (23 Nov 2026, when their edges were smoothed): each figure's modifiers are applied in the .glb, so the
# game gets the Subdivision Surface their prepare_*.py puts ahead of the Armature. The exporter leaves the Armature
# out and exports the skin as before. The three figures (this file's copies in animate_lowpoly_man.py and
# animate_simple_girl.py too) export with it
EXPORT = dict(export_format="GLB", export_yup=True, use_selection=True, export_apply=True, export_cameras=False,
              export_lights=False, export_materials="EXPORT", export_image_format="AUTO", export_skins=True,
              export_def_bones=True, export_morph=False, export_animations=True, export_animation_mode="ACTIONS",
              export_force_sampling=True, export_frame_step=1, export_optimize_animation_size=False,
              export_anim_single_armature=True, export_reset_pose_bones=True, export_current_frame=False)


def export_glb(rig, path):
    # One thread (23 Nov 2026): Blender's subdivision isn't the same to the last bit from run to run on several
    # threads, so the smoothed figures' .glb came out differently (the girl's three ways in four runs, a couple of
    # vertices split or not). With -t 1 on Blender's command line it's byte-identical every time
    assert bpy.context.scene.render.threads == 1, "run Blender with -t 1, so the .glb comes out the same every time"
    parts = [o for o in bpy.data.objects if o.parent is rig]            # his body and his beanie
    for o in bpy.context.view_layer.objects:
        o.select_set(o is rig or o in parts)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.gltf(filepath=path, **EXPORT)


if __name__ == "__main__":
    REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
    OUT = os.environ.get("CHUBBY_OUT") or os.path.join(REPO, "assets", "characters", "chubby_boy")
    bpy.ops.wm.open_mainfile(filepath=OUT + ".blend", load_ui=False, use_scripts=False)
    rig, body = bpy.data.objects["ChubbyBoy_rig"], bpy.data.objects["ChubbyBoy"]
    src = open(__file__, encoding="utf-8").read()
    t = bpy.data.texts.get("chubby_animate") or bpy.data.texts.new("chubby_animate")
    t.clear(); t.write(src)
    # CHUBBY_ONLY (names, comma-separated; 23 Nov 2026, as the girl's SIMPLE_GIRL_ONLY) re-keys only those actions,
    # leaving the rest as they are.
    only = os.environ.get("CHUBBY_ONLY")
    animate(rig, body, only=only.split(",") if only else None)
    bpy.ops.wm.save_as_mainfile(filepath=OUT + ".blend", compress=True)
    export_glb(rig, OUT + ".glb")
    print("SAVED", OUT + ".blend", "| EXPORTED", OUT + ".glb", os.path.getsize(OUT + ".glb"), "bytes")

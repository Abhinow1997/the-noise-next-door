# The low-poly man's animations (TiZeta's "Lowpoly man", Blend Swap 66412, CC-BY 3.0; made game-ready by
# prepare_lowpoly_man.py): walk, run, bend and take_away, as the chubby man has. Asked for on 23 Oct 2026: "ok lets
# create the same like we have done for the chubby guy for this guy as well and add him in the assets and charaters".
#
# He has the chubby man's rig (TiZeta's 20 bones, named in Italian), so this uses tools/blender/animate_chubby.py as it
# is, its pose solver and its gaits, and only gives it a slim man's numbers: his steps scaled to his legs, his arms
# close to his sides, and for bend and take away the poses the rigged camper (animate_human_camper.py) had, bending at
# the waist rather than round a belly. Claude Code wrote it; nothing here is TiZeta's walk ("walkLikeMan", still in
# design/downloads/lowpoly_man/simpleMan2.6.blend). Every action is keyed on every frame at 25 fps:
#   walk       28 frames, looping: an easy stroll, 0.62 m steps, 1.10 m/s at 1x
#   run        16 frames, looping: the chase, leaning in with his arms pumping, 1.14 m steps, 3.56 m/s at 1x
#   bend       72 frames: hands onto his knees, peers ahead and down, tilts his head one way and the other, stands up
#   take_away  72 frames: stoops, grabs with his right hand at TAKE_GRIP (the raccoon's mouth), two tugs, yanks it free
#              and rocks back on his heels, straightens up holding it at his chest in both hands, shakes his head;
#              he ends there, holding it
#   dance      64 frames, looping (added 23 Oct 2026 for the campsite): the chubby man's step-touch with his own
#              arms (DANCE below)
#   scared, guard, shoo  (added 23 Oct 2026, the campers' reactions) as animate_chubby.py has them
#   confused   (added 10 Nov 2026) as animate_chubby.py has it, a little lower on his head (REACT below)
#   look_about (added 8 Dec 2026) as animate_chubby.py has it, his arms loose
#   drink      75 frames (added 24 Nov 2026): at the cooler up on the picnic table, a hand into it, then a swig
#              (drink_clip below)
#   coffee     150 frames, looping (added 19 Dec 2026, the diner's cook's coffee break): sat on an upturned bucket, a
#              donut in his right hand and a mug in his left, both in his lap; a bite, a look one way, a sip, a look the
#              other way (coffee_clip below)
#   pick_up    40 frames (added 19 Dec 2026): a squat, his right hand down to a thing on the ground, up with it at his
#              chest, as animate_chubby.py's with his own numbers (PICK below)
# All in place, facing -Y (+Z in Godot): the game moves him and plays walk and run at speed / their speed above.
#
# prepare_lowpoly_man.py ends by running this file. On its own, it re-keys the four actions on the saved .blend, saves
# it and exports the .glb (LOWPOLY_MAN_OUT, a path without an extension, works on a test copy instead; LOWPOLY_MAN_ONLY,
# names comma-separated, re-keys only those):
#   "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b -t 1 --factory-startup --disable-autoexec \
#       --python-exit-code 1 --python tools/blender/animate_lowpoly_man.py

import bpy, os
from mathutils import Vector

_CHUBBY = os.path.join(os.path.dirname(os.path.abspath(__file__)), "animate_chubby.py")
L = {"__name__": "animate_chubby_lib", "__file__": _CHUBBY}
exec(compile(open(_CHUBBY, encoding="utf-8").read(), _CHUBBY, "exec"), L)
Keys, REST = L["Keys"], L["REST"]

TAKE_GRIP = Vector((-0.10, -0.37, 0.30))    # where he takes the item: the raccoon's mouth (rig space, metres)

# his legs (hip to ankle, 0.84 m) are 0.95 of the rigged camper's: the camper's steps and bounce at his size
WALK = dict(frames=28, stride=1.24, duty=0.60, flat=0.11, heel_off=0.40, strike=16.0, off=-34.0,
            d0=-0.338, lift=0.043, lift_early=0.8,
            bob=0.015, bob_low=0.04, drop=-0.021, sway=0.021, sway_lag=0.02,
            yaw=5.0, list=3.5, roll=0.5, tilt=2.0, lean=3.0, lean_bob=0.6, twist=4.0, chest=1.0, look=4.0,
            arm_swing=19.0, arm_bias=-2.0, arm_lag=0.04, arm_in=4.0, arm_out=3.0,
            elbow=10.0, elbow_fwd=10.0, elbow_back=0.0, wrist=3.0)
RUN = dict(frames=16, stride=2.28, duty=0.36, flat=0.06, heel_off=0.20, strike=9.0, off=-40.0,
           d0=-0.323, lift=0.19, lift_early=0.65,
           bob=0.028, bob_low=0.14, drop=-0.055, sway=0.011, sway_lag=0.10,
           yaw=8.0, list=3.0, roll=0.5, tilt=6.0, lean=15.0, lean_bob=1.5, twist=9.0, chest=2.0, look=0.0,
           arm_swing=45.0, arm_bias=-4.0, arm_lag=0.03, arm_in=6.0, arm_out=8.0,
           elbow=80.0, elbow_fwd=8.0, elbow_back=-15.0, wrist=4.0, hinge_flat=1.0)
# (23 Oct 2026: his hands went 9 cm into his waist and hips in the run. With the elbow square to his sides, his arms
# across him less and a little further out, they clear him.)
# His walk and run, natural (7 Dec 2026, animate_chubby.py's NATURAL_WALK and NATURAL_RUN): his own steps, sway and arms
# as above, keyed by natural_pose; his elbows never quite straight at the back of the swing. carry, his walk with his
# arms solved to the log's hold, comes from this walk, so it walks the same way.
WALK = dict(WALK, **L["NATURAL_WALK"])
WALK.update(elbow=18.0, elbow_amp=10.0)
RUN = dict(RUN, **L["NATURAL_RUN"])
# his dance (23 Oct 2026, the campsite): the chubby man's step-touch a little wider, his right fist punching up from
# his shoulder on every beat, his left arm bent and swinging
_arm = L["_arm"]
DANCE = dict(L["DANCE"], step=0.18, bounce=0.04, pop=5.0,
             arms={"l": _arm(sw=-30.0, sw_amp=20.0, out=16.0, el=90.0, el_amp=10.0, phase=0.0, inward=-20.0),
                   "r": _arm(sw=-120.0, sw_amp=-25.0, out=45.0, el=45.0, el_amp=-25.0, period=1.0)})

# His reactions (scared and the rest, 23 Oct 2026): his arms are long enough to put his hands up without
# turning them out, as the chubby man's are
REACT = dict(L["REACT"], hands_out=18.0, hands_twist=0.0,
             scratch_up=0.5)
# (confused, 10 Nov 2026: his head is shorter above the ear than the chubby man's with his beanie, so he scratches
# lower down it; at the chubby man's 0.62 his fist stuck up over the top of his head)


def clips(body):
    """bend and take_away for a slim man: the rigged camper's poses, with the hand places measured on him (the front of
    his knees and of his chest). His arms are short for his long legs, so he leans further than the camper did and his
    hands go just above his knees."""
    knee = {}
    for k, sd in body.side.items():
        x = body.tail(sd["thigh"]).x
        z = body.tail(sd["thigh"]).z + 0.12
        knee[k] = (sd["thigh"], Vector((x, body.front(x, z) - 0.012, z)),
                   (Vector((-sd["s"] * 0.25, -0.75, -0.6)), Vector((0, 0.3, -1))))       # fingers over the knee, palm down
    chest = body.front(0.0, 1.15)                          # the front of his chest, where he holds the item
    hold_r = ("schiena", Vector((-0.045, chest - 0.11, 1.15)), (Vector((0.85, -0.2, 0.45)), Vector((0.2, 0.1, 1.0))))
    hold_l = ("schiena", Vector((0.075, chest - 0.10, 1.12)), (Vector((-0.8, -0.35, 0.45)), Vector((-0.9, 0, 0.2))))
    up_r = ("schiena", Vector((-0.12, chest - 0.02, 1.32)), (Vector((0.4, -0.2, 0.9)), Vector((0.9, 0.2, 0.2))))
    reach = ("world", TAKE_GRIP, (Vector((0.05, -0.55, -0.83)), Vector((0.95, 0.1, -0.1))))
    tug = lambda dy, dz: ("world", TAKE_GRIP + Vector((0, dy, dz)), (Vector((0.05, -0.45, -0.89)), Vector((0.95, 0.1, -0.1))))
    bend = Keys(REST, [
        (0, {}),
        (5, dict(pel=Vector((0, 0.005, -0.004)), tum_p=-2.0, head_p=-3.0)),          # a breath in, about to look
        (17, dict(pel=Vector((0, 0.13, -0.17)), hips_p=26.0, tum_p=55.0, chest_p=10.0, neck_p=-22.0, head_p=24.0,
                  knee_out=8.0, l_ik=1.0, r_ik=1.0, l_pole_w=1.0, r_pole_w=1.0, l_at=knee["l"], r_at=knee["r"])),
        (22, dict(pel=Vector((0, 0.12, -0.18)), tum_p=57.0, head_p=25.0)),               # settles
        (32, dict(pel=Vector((0, 0.10, -0.19)), tum_p=62.0, neck_p=-26.0, head_p=29.0, head_r=-16.0,   # leans in, his
                  head_y=-6.0)),                                                          # head on one side
        (40, dict(head_r=-17.0)),
        (48, dict(head_r=15.0, head_y=6.0, head_p=28.0)),                                  # and the other
        (55, dict(head_r=14.0)),
        (60, dict(pel=Vector((0, 0.12, -0.18)), tum_p=57.0, neck_p=-22.0, head_p=24.0, head_r=0.0, head_y=0.0)),
        (72, dict(REST)),
    ])
    take = Keys(REST, [
        (0, {}),
        (4, dict(pel=Vector((0, -0.005, -0.004)), tum_p=-3.0, head_p=6.0)),         # sees it, draws back a touch
        (13, dict(pel=Vector((-0.04, 0.07, -0.38)), hips_p=24.0, hips_y=-6.0, tum_p=70.0, tum_y=-10.0, tum_r=-6.0,
                  chest_p=10.0, neck_p=-16.0, head_p=48.0, head_y=-8.0, knee_out=10.0,
                  r_ik=1.0, r_pole_w=0.8, r_at=reach, l_ik=1.0, l_pole_w=1.0, l_at=knee["l"])),     # stoops and reaches
        (21, dict(pel=Vector((-0.04, 0.09, -0.36)), tum_p=64.0, r_at=tug(0.07, 0.03))),            # tug
        (25, dict(pel=Vector((-0.04, 0.07, -0.38)), tum_p=67.0, r_at=tug(0.02, 0.0))),             # it pulls back
        (30, dict(pel=Vector((-0.04, 0.10, -0.35)), tum_p=63.0, r_at=tug(0.09, 0.04))),            # tug
        (33, dict(pel=Vector((-0.04, 0.08, -0.37)), tum_p=66.0, r_at=tug(0.04, 0.01))),
        (38, dict(pel=Vector((-0.02, 0.10, -0.08)), hips_p=6.0, hips_y=-2.0, tum_p=4.0, tum_y=-4.0, tum_r=0.0,
                  chest_p=-6.0, neck_p=-2.0, head_p=-10.0, head_y=0.0, knee_out=4.0, l_toe=14.0, r_toe=14.0,
                  r_at=up_r, l_ik=0.0, l_pole_w=0.0, l_at=("fk",), l_sw=25.0, l_el=30.0)),          # free: he rocks back
        (44, dict(pel=Vector((0, 0.02, -0.02)), hips_p=0.0, hips_y=0.0, tum_p=2.0, tum_y=0.0, chest_p=-2.0, head_p=0.0,
                  knee_out=0.0, l_toe=0.0, r_toe=0.0, l_sw=-10.0, l_el=40.0)),                     # catches his balance
        (52, dict(pel=Vector((0, 0.0, -0.01)), tum_p=4.0, neck_p=4.0, head_p=22.0,                # holds it to his chest,
                  r_at=hold_r, r_pole_w=0.3, l_ik=1.0, l_pole_w=0.3, l_at=hold_l,                   # looking down at him
                  l_sw=0.0, l_el=0.0)),
        (56, dict(head_y=13.0)),                                                                  # shakes his head
        (60, dict(head_y=-12.0)),
        (64, dict(head_y=9.0)),
        (68, dict(head_y=0.0, head_p=18.0, tum_p=1.0)),
        (72, dict(head_p=16.0)),
    ])
    return bend, take


# drink (24 Nov 2026): his drink from the cooler, now up on the picnic table (campsite.gd PICNIC), in place of
# take_away, which stooped to the ground for it. The author: "also when humans are interacting with the cooler handel
# the same". He stands at the table's open end, the cooler's middle DRINK_AT in front of him (campsite.gd DRINK_AT) and
# its rim COOLER_RIM up (the table's top, 0.638 m, and the cooler's box, 0.28 m); the game noses its lid open as he
# gets there (camp_puzzles.gd). 75 frames (3 s, DRINK_TIME's shortest), one-shot; he ends standing with the can at his
# chest, as take_away ended holding what it took:
#   0-10   leans in over the table's end, his left hand onto the cooler's near rim
#   10-26  his right hand down into it, feeling about (three dips)
#   33     straightens up, the can at his chest, his left arm back at his side
#   42-56  the can to his mouth, his head back: a long swig
#   64-75  the can down at his chest
DRINK_AT = 0.70
COOLER_RIM = 0.92
DRINK_FRAMES = 75


def drink_clip(body):
    """drink (see above), as Keys. The hands' places are in his own space at rest: the cooler's in front of him (-Y),
    the can at his chest (in schiena's space) and at his mouth (in testa's, so it follows his head back)."""
    V = Vector
    near = -(DRINK_AT - 0.18)                                         # the cooler's near side
    rim_l = ("world", V((0.13, near - 0.01, COOLER_RIM + 0.02)), (V((0.05, -0.75, -0.65)), V((0.0, 0.35, -1.0))))
    into = lambda dy, dz: ("world", V((-0.07, near - 0.07 + dy, COOLER_RIM - 0.06 + dz)),
                           (V((0.05, -0.30, -0.95)), V((0.95, 0.10, 0.0))))
    chest = body.front(0.0, 1.20)
    can = ("schiena", V((-0.05, chest - 0.09, 1.22)), (V((0.45, -0.2, 0.87)), V((0.9, 0.25, 0.1))))
    face = body.front(0.0, 1.61)
    sip = ("testa", V((-0.06, face - 0.08, 1.55)), (V((0.25, -0.75, 0.6)), V((0.95, 0.15, 0.2))))
    lean = dict(pel=V((0, 0.11, -0.05)), hips_p=20.0, tum_p=40.0, chest_p=10.0, neck_p=-20.0, head_p=34.0,
                l_ik=1.0, l_pole_w=0.6, l_at=rim_l, r_ik=1.0, r_pole_w=0.7, r_at=into(0.0, 0.03))
    return Keys(REST, [
        (0, {}),
        (10, dict(lean)),                                                                # leans in, a hand on it
        (16, dict(pel=V((0, 0.12, -0.06)), tum_p=44.0, r_at=into(0.02, -0.03), head_p=38.0)),   # feels about in it
        (21, dict(r_at=into(-0.01, 0.0), head_y=-6.0)),
        (26, dict(r_at=into(0.02, -0.03), head_y=4.0)),
        (33, dict(pel=V((0, 0.0, 0.0)), hips_p=0.0, tum_p=3.0, chest_p=0.0, neck_p=0.0, head_p=6.0, head_y=0.0,
                  l_ik=0.0, l_pole_w=0.0, l_at=("fk",), r_at=can, r_pole_w=0.3)),          # up, the can at his chest
        (42, dict(tum_p=-2.0, chest_p=-6.0, neck_p=-8.0, head_p=-22.0, r_at=sip, r_pole_w=0.0,      # a swig, his
                  r_pole=V((-0.6, 0.0, -1.0)))),                                                   # elbow out, down
        (56, dict(chest_p=-8.0, head_p=-28.0)),
        (64, dict(tum_p=2.0, chest_p=0.0, neck_p=0.0, head_p=4.0, r_at=can, r_pole_w=0.3, r_pole=V())),  # down again
        (75, dict(tum_p=1.0, head_p=2.0)),
    ])


# --- coffee: the diner's cook's coffee break (19 Dec 2026) ----------------------------------------------------------
# CHANGE-BRIEF.md, "what phase 3 of the city builds, the cook's coffee break and the donut"; the canvas's task 3: "Every
# other run, the cook sits on his bucket for 20-30 s, facing the lane". The author's choices that day: "New clip, sat on
# the bucket", "In his hand" (the donut). In place, as the girl's sit (animate_simple_girl.py): his hip joints are 0.941 m
# up at rest, his knees 0.536 (measured on the rig); on the bucket's lid, BUCKET_TOP high, his hips come down to about
# BUCKET_TOP + SEAT_FLESH, back over his planted feet, so his thighs lie about level. The game (cook.gd) puts his root
# SIT_BACK in front of the bucket's middle.
#   0      sat, the donut in his right hand on his right thigh, the mug in his left on his left thigh
#   12-24  the donut up to his mouth, leaning in: a bite
#   24-40  chewing, then the donut back down to his lap
#   52-66  a look one way (toward his left), and back
#   80-92  the mug up to his mouth, his head back: a sip
#   92-104 the mug back down
#   116-134 a look the other way, and back
#   150    as it began
# coffee_points prints where the game holds the donut and the mug from: each palm's middle and the way it faces, in its
# hand bone's own space, which is the same in every pose (as log_points does).
BUCKET_TOP = 0.40
SEAT_FLESH = 0.10
SIT_BACK = 0.39
COFFEE_FRAMES = 150


def coffee_clip(body):
    """coffee (see above), as Keys."""
    V = Vector
    drop = body.head(body.side["l"]["thigh"]).z - (BUCKET_TOP + SEAT_FLESH)
    def lap(k, along, up):
        sd = body.side[k]
        hip, knee = body.head(sd["thigh"]), body.tail(sd["thigh"])
        x = (hip.x + (knee.x - hip.x) * along) * 1.05
        z = hip.z + (knee.z - hip.z) * along + up
        return x, z
    # His right hand round the donut on his right thigh, near the knee, fingers forward and a little down, palm in toward
    # his middle. These are in his thigh's space at rest, which turns up level as he sits: along the thigh at rest
    # (down) comes out forward.
    rx, rz = lap("r", 1.02, 0.06)
    lap_r = (body.side["r"]["thigh"], V((rx, body.front(rx, rz) - 0.06, rz)), (V((0.05, 0.25, -0.9)), V((1.0, 0.0, 0.1))))
    # His left hand round the mug standing on his left thigh, the same way round.
    lx, lz = lap("l", 1.0, 0.08)
    lap_l = (body.side["l"]["thigh"], V((lx, body.front(lx, lz) - 0.06, lz)), (V((-0.05, 0.25, -0.9)), V((-1.0, 0.0, 0.1))))
    face = body.front(0.0, 1.61)
    bite = ("testa", V((-0.05, face - 0.10, 1.57)), (V((0.30, -0.70, 0.65)), V((0.95, 0.10, 0.25))))
    chew = ("testa", V((-0.07, face - 0.12, 1.52)), (V((0.30, -0.70, 0.65)), V((0.95, 0.10, 0.25))))
    sip = ("testa", V((0.06, face - 0.09, 1.55)), (V((-0.25, -0.75, 0.6)), V((-0.95, 0.15, 0.2))))
    seat = dict(pel=V((0, SIT_BACK, -drop)), hips_p=-6.0, tum_p=8.0, chest_p=2.0, neck_p=-2.0, head_p=4.0, head_y=0.0,
                knee_out=10.0, l_ik=1.0, r_ik=1.0, l_pole_w=0.4, r_pole_w=0.4, l_at=lap_l, r_at=lap_r)
    breath = V((0, SIT_BACK, -drop + 0.006))
    return Keys(REST, [
        (0, seat),
        (12, dict(tum_p=14.0, neck_p=4.0, head_p=10.0, r_at=bite, r_pole_w=0.0, r_pole=V((-0.6, 0.0, -1.0)))),  # a bite
        (24, dict(tum_p=12.0, head_p=8.0, r_at=chew)),                                                         # chews
        (32, dict(head_p=6.0)),
        (40, dict(tum_p=8.0, neck_p=-2.0, head_p=4.0, r_at=lap_r, r_pole_w=0.4, r_pole=V())),                   # down again
        (52, dict(pel=breath, head_y=22.0, neck_y=6.0, head_p=2.0)),                                            # looks one way
        (66, dict(pel=V((0, SIT_BACK, -drop)), head_y=0.0, neck_y=0.0, head_p=4.0)),
        (80, dict(tum_p=4.0, chest_p=-4.0, neck_p=-8.0, head_p=-16.0, l_at=sip, l_pole_w=0.0, l_pole=V((0.6, 0.0, -1.0)))),
        (92, dict(chest_p=-5.0, head_p=-20.0)),                                                                  # a sip
        (104, dict(tum_p=8.0, chest_p=2.0, neck_p=-2.0, head_p=4.0, l_at=lap_l, l_pole_w=0.4, l_pole=V())),     # down
        (116, dict(pel=breath, head_y=-20.0, neck_y=-6.0, head_p=3.0)),                                         # the other way
        (134, dict(pel=V((0, SIT_BACK, -drop)), head_y=0.0, neck_y=0.0, head_p=4.0)),
        (COFFEE_FRAMES, dict(seat)),                                                                             # as it began
    ])


def coffee_points(rig, body, log=print):
    """Where the game holds the donut (his right hand) and the mug (his left) from: each palm's middle and the way it
    faces, in its hand bone's own space."""
    for k, sd in body.side.items():
        M = body.rest[sd["hand"]]
        palm = M.inverted() @ sd["palm"]
        facing = (M.to_3x3().inverted() @ sd["palm_n"]).normalized()
        log("coffee: %s palm (%.4f, %.4f, %.4f) facing (%.4f, %.4f, %.4f)" % ((sd["hand"],) + tuple(palm) + tuple(facing)))


# --- pick_up: a thing picked up off the ground (19 Dec 2026) -------------------------------------------------------
# CHANGE-BRIEF.md, "the town's people pick up what he drops": animate_chubby.py's pick_up (see there), keyed with his
# own numbers, a slim man's deeper squat and less of a stoop round no belly. Worked out by halving, his right hand on
# PICK["grip"] at PICK_GRIP_FRAME and nothing short of its target on any frame.
PICK = dict(L["PICK"], pel=Vector((-0.04, 0.14, -0.56)), tum_p=72.0, hips_p=34.0, grip=Vector((-0.16, -0.40, 0.07)),
            hold_z=1.16, hand="r", other="knee")                       # his right hand, his left on his knee


def pick_up_clip(body):
    """pick_up as animate_chubby.py keys it, with his PICK."""
    L["PICK"] = PICK
    return L["pick_up_clip"](body)


# --- lift, carry and toss: the fire keeper's logs (28 Nov 2026) ------------------------------------------------------
# The author: "the animation for logs is a little bad. Can you update that to getting and fetching the logs and how
# he's carrying it? It feels completely off." (Till then the keeper, a copy of him in the game, bent with his hands on
# his knees, `bend`, and walked off with a shrunk copy of the whole woodpile in one hand.) Three clips, in place:
#   lift   50 frames: at the woodpile, a log lying across his front on top of it (LOG_AHEAD ahead, its middle LOG_UP
#          up, the game's camp_person.gd LOG_ON_PILE), he squats and leans in, both hands onto it near its ends, palms
#          down (LOG_GRIP either side); grips it on LIFT_GRIP; turns his palms up under it as he stands, and ends
#          holding it across his belly in carry's hold (HOLD); the game takes it into his hands on LIFT_GRIP
#   carry  28 frames, looping: his walk, the log held across his belly, his hands steady under it near its ends,
#          palms up (HOLD, in his chest bone's space, so it rides with him); a gait like the chubby man's cake carry,
#          but with his arms solved to the hold rather than set
#   toss   40 frames: from carry's hold, dips at the knees, swings the log down a little and then up and out in front
#          of him, letting go on TOSS_LET_GO (an underhand lob onto the fire 1.1 m ahead: the game flies it there),
#          follows through, his arms out, and comes back to stand
# log_points prints where the game holds the log from: each palm's middle and the way it faces, in its hand bone's
# own space (as mallet_grip does).
LOG_AHEAD, LOG_UP, LOG_R = 0.55, 0.33, 0.07
LOG_GRIP = 0.21
LIFT_FRAMES, LIFT_GRIP = 50, 17
TOSS_FRAMES, TOSS_LET_GO = 40, 17
HOLD_X, HOLD_IN, HOLD_Z = 0.19, 0.13, 1.00
CARRY = dict(WALK, arm_swing=0.0, arm_bias=0.0, arm_lag=0.0, arm_in=0.0, arm_out=0.0, elbow=0.0, elbow_fwd=0.0,
             elbow_back=0.0, wrist=0.0, twist=1.2, chest=-3.0, look=6.0)


def _hold(body):
    """carry's hold: each palm's place in his chest bone's (schiena's) space, palm up under the log, fingers ahead."""
    belly = body.front(0.0, HOLD_Z)
    V = Vector
    return {k: ("schiena", V((sd["s"] * HOLD_X, belly - HOLD_IN, HOLD_Z)),
                (V((-sd["s"] * 0.25, -0.95, 0.15)), V((sd["s"] * 0.1, 0.05, 1.0))))
            for k, sd in body.side.items()}


def _pile(body, dz=0.0):
    """Gripping the log on the pile: each palm on top of it near its end, palm down, fingers over it."""
    V = Vector
    return {k: ("world", V((sd["s"] * LOG_GRIP, -LOG_AHEAD + 0.02, LOG_UP + LOG_R + 0.025 + dz)),
                (V((-sd["s"] * 0.15, -0.55, -0.82)), V((0.0, 0.25, -1.0))))
            for k, sd in body.side.items()}


def lift_clip(body):
    """lift (see above), as Keys."""
    V = Vector
    hold, pile, up = _hold(body), _pile(body), _pile(body, 0.0)
    mid = {k: ("world", V((sd["s"] * (HOLD_X + 0.01), -0.36, 0.78)), (V((-sd["s"] * 0.2, -0.9, 0.3)), V((sd["s"] * 0.1, 0.1, 1.0))))
           for k, sd in body.side.items()}
    both = lambda at, w, pw: dict(l_ik=w, r_ik=w, l_pole_w=pw, r_pole_w=pw, l_at=at["l"], r_at=at["r"])
    return Keys(REST, [
        (0, {}),
        (7, dict(pel=V((0, 0.03, -0.09)), hips_p=6.0, tum_p=18.0, neck_p=-6.0, head_p=16.0, knee_out=4.0,
                 **both(pile, 0.0, 0.3))),                                                          # crouching
        (15, dict(pel=V((0, 0.09, -0.36)), hips_p=24.0, tum_p=62.0, chest_p=8.0, neck_p=-18.0, head_p=38.0,
                  knee_out=12.0, **both(pile, 1.0, 0.9))),                                          # hands on it
        (LIFT_GRIP, dict(pel=V((0, 0.09, -0.375)), tum_p=63.0, **both(_pile(body, -0.01), 1.0, 0.9))),     # grips
        (21, dict(pel=V((0, 0.09, -0.37)), tum_p=62.0, **both(up, 1.0, 0.9))),                      # takes its weight
        (31, dict(pel=V((0, 0.05, -0.17)), hips_p=10.0, tum_p=28.0, chest_p=4.0, neck_p=-8.0, head_p=16.0,
                  knee_out=6.0, **both(mid, 1.0, 0.6))),                                            # up with it
        (42, dict(pel=V((0, 0.0, -0.01)), hips_p=0.0, tum_p=1.0, chest_p=-3.0, neck_p=0.0, head_p=6.0, knee_out=0.0,
                  **both(hold, 1.0, 0.3))),                                                         # standing, holding it
        (LIFT_FRAMES, dict(pel=V((0, 0.0, 0.0)), tum_p=0.0, head_p=5.0)),
    ])


def toss_clip(body):
    """toss (see above), as Keys."""
    V = Vector
    hold = _hold(body)
    at = lambda x, y, z, fz: {k: ("world", V((sd["s"] * x, y, z)), (V((-sd["s"] * 0.2, -0.9, fz)), V((sd["s"] * 0.1, 0.1, 1.0))))
                              for k, sd in body.side.items()}
    both = lambda a, w, pw: dict(l_ik=w, r_ik=w, l_pole_w=pw, r_pole_w=pw, l_at=a["l"], r_at=a["r"])
    return Keys(REST, [
        (0, dict(chest_p=-3.0, head_p=5.0, **both(hold, 1.0, 0.3))),                                # holding it
        (9, dict(pel=V((0, 0.03, -0.11)), hips_p=8.0, tum_p=14.0, chest_p=2.0, head_p=10.0, knee_out=6.0,
                 **both(at(HOLD_X, -0.32, 0.78, -0.1), 1.0, 0.5))),                                 # dips, swings it down
        (TOSS_LET_GO, dict(pel=V((0, -0.02, -0.02)), hips_p=-2.0, tum_p=2.0, chest_p=-4.0, head_p=8.0, knee_out=0.0,
                           l_toe=10.0, r_toe=10.0, **both(at(HOLD_X + 0.02, -0.44, 1.12, 0.35), 1.0, 0.6))),  # lets go
        (24, dict(pel=V((0, -0.01, 0.0)), chest_p=-5.0, head_p=10.0, l_toe=4.0, r_toe=4.0,
                  **both(at(HOLD_X + 0.06, -0.40, 1.24, 0.6), 1.0, 0.6))),                          # follows through
        (TOSS_FRAMES, dict(REST)),
    ])


def _carry_hold(body, cycle):
    """carry's poses: his walk (CARRY), his arms solved to the hold."""
    hold = _hold(body)
    resolve = L["resolve"]
    def pose(f, n):
        p = cycle(body, f / n, CARRY)
        for k, sd in body.side.items():
            p["arms"][k] = dict(target=lambda P, k=k: resolve(body, P, k, hold[k]),
                                pole=(sd["arm_q"] * 0.7 + Vector((sd["s"] * 0.75, 0.55, 0.25)) * 0.3).normalized())
        return p
    return pose


def log_points(body, log=print):
    """Where the game holds the log from: each palm's middle and the way it faces, in its hand bone's own space."""
    out = {}
    for k, sd in body.side.items():
        M = body.rest[sd["hand"]]
        palm = M.inverted() @ sd["palm"]
        facing = (M.to_3x3().inverted() @ sd["palm_n"]).normalized()
        out[k] = (sd["hand"], palm, facing)
        log("log: %s palm (%.4f, %.4f, %.4f) facing (%.4f, %.4f, %.4f)" % ((sd["hand"],) + tuple(palm) + tuple(facing)))
    return out


def animate(rig, body, only=None, log=print):
    """animate_chubby.animate with his numbers."""
    L["WALK"], L["RUN"], L["clips"], L["DANCE"] = WALK, RUN, clips, DANCE
    L["REACT"] = REACT
    # His own extra clip (24 Nov 2026), in place of the chubby man's cake clips, which he doesn't key.
    # Since 27 Nov 2026 the trip line's stumble and stumble_up too (animate_chubby.py TRIP_LINE_CLIPS), and the
    # keeper's lift and toss (his carry is a gait, keyed through _carry_hold below).
    L["EXTRA_CLIPS"] = {"drink": drink_clip, **L["TRIP_LINE_CLIPS"], "lift": lift_clip, "toss": toss_clip,
                        "coffee": coffee_clip, "pick_up": pick_up_clip}
    L["EXTRA_GAITS"] = {}
    L["CLIPS"] = [("walk", WALK["frames"], True), ("run", RUN["frames"], True), ("bend", 72, False), ("take_away", 72, False),
                  ("dance", DANCE["frames"], True)] + L["REACT_CLIPS"] + [("drink", DRINK_FRAMES, False)] + L["TRIP_LINE_LIST"] \
        + [("lift", LIFT_FRAMES, False), ("carry", CARRY["frames"], True), ("toss", TOSS_FRAMES, False)] \
        + [("climb", L["CLIMB_FRAMES"], False)] \
        + [("coffee", COFFEE_FRAMES, True)] \
        + [("pick_up", L["PICK_FRAMES"], False)]    # climb over the chase's stone (16 Dec 2026), as animate_chubby.py's;
    #                                                 coffee the diner's cook's break (19 Dec 2026); pick_up what the
    #                                                 raccoon drops (19 Dec 2026)
    # carry's arms are solved to the log's hold, which a plain gait can't do: animate_chubby.animate keys EXTRA_GAITS
    # through cycle_pose, so for this one gait cycle_pose hands over to _carry_hold's poses.
    carry_pose = None
    plain = L["cycle_pose"]
    def cycle_pose(b, u, g):
        nonlocal carry_pose
        if g is CARRY:
            if carry_pose is None:
                carry_pose = _carry_hold(b, plain)
            return carry_pose(u * CARRY["frames"], CARRY["frames"])
        return plain(b, u, g)
    L["EXTRA_GAITS"] = {"carry": CARRY}
    L["cycle_pose"] = cycle_pose
    try:
        b = L["animate"](rig, body, only=only, log=log)
    finally:
        L["cycle_pose"] = plain
    if not only or any(n in only for n in ("lift", "carry", "toss")):
        log_points(b, log)
    if not only or "coffee" in only:
        coffee_points(rig, b, log)
    return b


export_glb = L["export_glb"]


if __name__ == "__main__":
    REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
    OUT = os.environ.get("LOWPOLY_MAN_OUT") or os.path.join(REPO, "assets", "characters", "lowpoly_man")
    bpy.ops.wm.open_mainfile(filepath=OUT + ".blend", load_ui=False, use_scripts=False)
    rig, body = bpy.data.objects["LowpolyMan_rig"], bpy.data.objects["LowpolyMan"]
    src = open(__file__, encoding="utf-8").read()
    t = bpy.data.texts.get("lowpoly_man_animate") or bpy.data.texts.new("lowpoly_man_animate")
    t.clear(); t.write(src)
    # LOWPOLY_MAN_ONLY (names, comma-separated; 24 Nov 2026, as the girl's SIMPLE_GIRL_ONLY) re-keys only those
    # actions, leaving the rest as they are.
    only = os.environ.get("LOWPOLY_MAN_ONLY")
    animate(rig, body, only=only.split(",") if only else None)
    bpy.ops.wm.save_as_mainfile(filepath=OUT + ".blend", compress=True)
    export_glb(rig, OUT + ".glb")
    print("SAVED", OUT + ".blend", "| EXPORTED", OUT + ".glb", os.path.getsize(OUT + ".glb"), "bytes")

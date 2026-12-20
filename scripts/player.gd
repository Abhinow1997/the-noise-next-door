extends CharacterBody3D
## Goose-game style controls: walk, run, sneak, jump, carry things in your mouth,
## chitter, and climb trees.
## Since 10 Nov 2026 (the bear bag, camp_bear_bag.gd: "Build it") a tree can have a limb
## (its `limb` in `trees`): at the top of its trunk, the move keys pointing out along it
## step him onto it; he walks along it as they point, out or back, and back at the trunk
## he's on the trunk again. It gives under him the further out he goes, and bobs as he
## walks. E or jump drops him off it to the ground below. Out on it he's still
## `climbing` (the campers shoo at the foot of the tree), and `on_limb`.

signal chittered
## He's come down from a jump (heard at the camp: campsite.gd). Added 11 Nov 2026.
signal landed
## A sound effect started; `id` is its asset ID (SOURCES.md). Counted by the level.
signal sound_started(id: String)
## Since 26 Nov 2026: what he's picked up has come into his jaws (GRAB_BITE after E, or at once if
## it was at his mouth already). Presentation only: thought_bubbles.gd draws lines bursting round it.
## What he holds is his from the press (`held`), as before.
signal took(thing: Node3D)

const RaccoonModel := preload("res://scripts/raccoon_model.gd")
const HideSpot := preload("res://scripts/hide_spot.gd")
## Since 14 Dec 2026, for the ground's height east of the camp (chase_lane.gd `height`) and its lip, where he leaps.
const ChaseLane := preload("res://scripts/chase_lane.gd")
## The stream's water's physics layer (forest.gd WATER_LAYER, 27 Nov 2026), kept here as a number so player.gd
## doesn't load the forest.
const WATER_LAYER := 1 << 10
## Since 29 Nov 2026: things only he runs into (the girl's chair, camp_chair.gd; the author: "when she sits on the chair
## we are goin through the object"). The people, their sight and their walkways (baked on layer 1) leave it out.
const PROP_LAYER := 1 << 11
## Since 30 Nov 2026: the broken board in the chase's lane (chase_lane.gd GAP_LAYER, layer 13), which the people always
## run into and he does only while he isn't sneaking, so he squeezes under it sneaking (the author: "Gap under a
## fence"). Kept here as numbers, as WATER_LAYER is.
const GAP_LAYER := 1 << 12
const GAP_BIT := 13
## Since 14 Dec 2026: the lip's edge at the end of the chase's run (chase_lane.gd EDGE_LAYER, layer 14), which the
## people and the beanie always run into and he does but while he holds the beanie (CHANGE-BRIEF.md, 14 Dec 2026, R5),
## so he goes down the bank only with it, and is never stuck below without it.
const EDGE_LAYER := 1 << 13
const EDGE_BIT := 14

## The author's generated sounds (CHANGE-BRIEF.md v2): two loops that play while he
## runs or climbs, and take A of the laugh for the chitter.
const RUN_LOOP := "res://assets/audio/sfx/run-loop.wav"
const CLIMB_LOOP := "res://assets/audio/sfx/climb-loop.wav"
const CHITTER_SOUND := "res://assets/audio/sfx/chitter.wav"
## Raised 4 dB on 6 Oct, after the author's playtest found the effects too quiet.
const RUN_DB := 6.0
const CLIMB_DB := 8.0
const CHITTER_DB := -4.0
## A loop keeps going this long after he stops, so a one-frame stumble doesn't
## restart it.
const LOOP_HOLD := 0.12
## Shooed off by a camper (startle): how far he leaps, trying the longest first, how
## long it takes and how high it goes.
const STARTLE_LEAPS := [1.6, 1.1, 0.7]
const STARTLE_TIME := 0.42
const STARTLE_HEIGHT := 0.35
## Since 16 Dec 2026 (CHANGE-BRIEF.md, "caught, he keeps the beanie, and never leaps through a wall"): his leap never goes
## through what the people can't reach across (STARTLE_WALLS: the chase's run's walls, its lane's fences and the stream,
## the stone's gap, the lip's edge; camp_person.gd `_reach_clear`), tested at STARTLE_RAYS over his feet. Straight away
## first, as before; if every leap that way is walled, turned off it by each of STARTLE_TURNS (radians) in turn.
const STARTLE_WALLS := WATER_LAYER | GAP_LAYER | EDGE_LAYER
const STARTLE_RAYS := [0.25, 0.6]
const STARTLE_TURNS := [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6]
## Diving into a hiding spot and out of it (dive_into): how long each hop takes, how
## high it goes, how far out of its middle he lands (clear of it, nose and tail), and
## how long after coming out before he can dive in again (seconds).
const DIVE_TIME := 0.32
const DIVE_HEIGHT := 0.35
const DIVE_OUT := 1.5
const DIVE_AGAIN := 0.6
## Out on a limb (since 10 Nov 2026): how fast he walks along it (times climb_speed);
## how squarely the move keys must point out along it, at the top of the trunk, to step
## out; how quickly it gives under him; how much it bobs as he walks; and the drop off it
## (seconds, and how high the hop's arc goes).
const LIMB_SPEED := 1.0
const LIMB_STEP := 0.6
const LIMB_GIVE := 8.0
const LIMB_BOB := 0.25
const LIMB_DROP_TIME := 0.45
const LIMB_DROP_HEIGHT := 0.15
## How fast he drops off in the hollow (sleep per second). He starts just before he
## lands there, so the sleep animation has blended in by the time he touches down.
const DOZE_RATE := 1.5
## Getting out of the hollow (see _leave_process), in seconds: waking, uncurling and
## turning to the opening; crouching to spring; in the air; soaking up the landing.
const LEAVE_WAKE := 0.35
const LEAVE_CROUCH := 0.15
const LEAVE_FLIGHT := 0.8
const LEAVE_LAND := 0.22
## How far he steps toward the opening before he leaps, and how high the leap rises
## above where he takes off.
const LEAVE_STEP := 0.3
const LEAVE_RISE := 0.35
## Points in the run animation's cycle he passes through in the air, against the
## share of the flight gone: paws gathered, the hind legs' push, the full stretch
## (held), then the front paws reaching down for the ground.
const LEAP_AIR := [[0.0, 0.95], [0.15, 1.15], [0.35, 1.38], [0.8, 1.43], [1.0, 1.5]]
## Where his front and hind paws are, ahead of and behind his middle (model scale 1).
## Tipping nose up he pivots on the hind paws, nose down on the front ones.
const PAW_REACH := 0.3
## His turning has weight: the turn rate builds up at TURN_ACCEL (rad/s²) and eases off
## at TURN_BRAKE as he comes round, so he neither snaps nor overshoots. Flat out he
## turns at RUN_TURN of turn_speed, so runs carve wider arcs.
const TURN_ACCEL := 40.0
const TURN_BRAKE := 70.0
const RUN_TURN := 0.7
## His velocity carries his weight too: its speed changes at ACCEL / DECEL (m/s²), and
## its direction swings round no faster than GRIP allows (sideways m/s²). His feet push
## him up to SLIP (radians) toward where he wants to go before he faces it.
const ACCEL := 10.0
## How fast he backs away dragging something in his jaws, or eases back toward it (m/s; `grip`).
const DRAG_SPEED := 0.45
## Since 14 Dec 2026: dragging something free, his steps turn round only once he's going toward it or away from it
## by more than this share of his speed (about 17 degrees off going sideways); between, they keep their way.
const DRAG_WAY_SURE := 0.3
## Since 24 Nov 2026: holding E at a job he shoves at (interactable.gd `push`, the pot's post), he's
## turned and moved so it's here, in his own space at model scale 1: at his front paws, ahead of his
## right shoulder, as his `push` clip has them (design/character/raccoon_v2/anim.py POST). He gets
## there PUSH_PULL of the way a second, at up to PUSH_SPEED (m/s), walking.
const PUSH_AT := Vector3(0.11, 0.0, -0.19)
const PUSH_PULL := 12.0
const PUSH_SPEED := 2.0
## He rears up to shove once he's this close to where he shoves from (m); short of it, he walks up.
const PUSH_THERE := 0.08
## Since 27 Nov 2026: taking something free in his jaws that says where he holds it from (`grip_stand()`,
## the keeper's box), he steps in to there first, as to a job he shoves at (PUSH_PULL, PUSH_SPEED), till
## he's this close (m) or for this long at most (s); till then the move keys wait (`grip_ready`).
const GRIP_THERE := 0.02
const GRIP_IN_MOST := 0.4
## Since 27 Nov 2026: holding E at a job he digs at (interactable.gd `dig`, the cooler), he's turned to face
## along the spot's -Z, into it, and moved so the spot (its rim) is here, in his own space at model scale 1:
## just ahead of his shoulders, as his `rummage` clip has it (design/character/raccoon_v2/anim.py RIM). He
## gets there as he does to a job he shoves at (PUSH_PULL, PUSH_SPEED, PUSH_THERE). Up over the rim his
## front is inside what he digs in, so while he's at it, it doesn't stop him (a collision exception).
const DIG_AT := Vector3(0.0, 0.0, -0.2)
## Since 19 Dec 2026 (diner_patio.gd, the pie; CHANGE-BRIEF.md, "the pie on the table, taken with his own grab, turned
## to it"): E up on the patio's empty chair, the pie on the table beside him, turns him on the spot to face it
## (`turn_and_take()`), as fast as he turns walking (turn_speed), stepping round as he does turning on the spot; then
## he takes it with his own grab, as anything. Till he's turned, or for TAKE_TURN_MOST (s) at most, the move keys wait
## and he stays where he stands; turned to within TAKE_TURN_THERE (rad) of facing it, he takes it.
const TAKE_TURN_MOST := 0.4
const TAKE_TURN_THERE := 0.05
## Since 7 Dec 2026 (camp_finale.gd, the camper's fall with the cake): sent for something on his own (`fetch`), the
## keys held, he runs to it along the campers' walkways; this long (s) after, if he still hasn't got there, it comes
## to his jaws wherever he is. (Earlier on 7 Dec 2026 he was brought to the camper's heels to tie his laces, TIE_AT.)
const FETCH_GIVE_UP := 8.0
## Sent for something still flying or rolling, he goes after it but takes it only once it's this slow (m/s).
const FETCH_SETTLED := 0.4
## Coming up with a snack (`take_snack`, the cooler's fish): his chin's toss, this long after (s).
const SNACK_TOSS_AFTER := 0.18
const DECEL := 14.0
const GRIP := 30.0
const SLIP := 0.44
## Jumping (F). He takes off the moment it's pressed and rises JUMP_HEIGHT (m) under
## JUMP_GRAVITY, a snappier pull than the world's, then comes down under FALL_GRAVITY;
## let go of F on the way up and the pull is JUMP_CUT times stronger, so a tap is a
## small hop. A press up to JUMP_BUFFER (s) before he lands is kept until he does,
## and he can still jump JUMP_COYOTE (s) after stepping off an edge. In the air he has
## AIR_CONTROL of his turning and footing, and he soaks up a landing for LAND_TIME (s),
## counted in physics ticks (12 at 60 a second).
## (CHANGE-BRIEF.md's revision of 21 Nov 2026, "the jump plays as it did before": the
## movement as at dc8ff17; Step 1's crouch, bite and 10-tick landing are gone.)
const JUMP_HEIGHT := 0.55
const JUMP_GRAVITY := 20.0
const FALL_GRAVITY := 28.0
const JUMP_CUT := 2.5
const JUMP_BUFFER := 0.12
const JUMP_COYOTE := 0.1
const AIR_CONTROL := 0.35
const LAND_TIME := 0.2
## Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone, and he rolls down to the road", D3 to D5), his roll down
## the run (`roll`), out of the player's hands: down the slope he gathers speed at ROLL_GATHER (m/s each second) to
## ROLL_TOP (m/s), steering for the way ROLL_AHEAD (m) on from where he is along it; coming down off something after
## ROLL_LANDING (s) in the air, he keeps ROLL_BOUNCE of his speed; and he slows to rest at the way's end, braking at no
## more than ROLL_BRAKE (m/s each second). He turns head over heels once for each TUMBLE_TURN (m) he rolls: since
## CHANGE-BRIEF.md's revision "the roll gets a ball of his own" (16 Dec 2026), once round his ball (raccoon_model.gd
## ROLL_REACH, on average 0.42 of the model's units, at his size 0.8: 2π · 0.336 m), so he rolls rather than skids; till
## then 1.2 m. At rest he finishes the turn he's in, UNCURL turns a second, and uncurls.
const ROLL_TOP := 6.0
const ROLL_GATHER := 2.5
const ROLL_AHEAD := 1.0
const ROLL_LANDING := 0.15
const ROLL_BOUNCE := 0.5
const ROLL_BRAKE := 4.0
const TUMBLE_TURN := 2.1
const UNCURL := 1.5
## How far the ground must tip under him for him to gather speed rolling: its normal's height under this (about 2°).
const ROLL_TIPPED := 0.9995
## Since 17 Dec 2026, bowled back by a car on the city's highway (`knock_back`): his flight's time, KNOCK_TIME and
## KNOCK_PER_M for each metre (s); how high, KNOCK_RISE of how far, within KNOCK_HIGH (m); a turn heels over head for each
## KNOCK_TURN he flies (m).
const KNOCK_TIME := 0.3
const KNOCK_PER_M := 0.07
const KNOCK_RISE := 0.15
const KNOCK_HIGH := Vector2(0.3, 0.9)
const KNOCK_TURN := 1.6
## Since 20 Dec 2026, the car park's shopping cart (shopping_cart.gd; CHANGE-BRIEF.md, "what the city builds, the car
## park's shopping cart", a named change to his movement): taking hold, how long he steps in to where he pushes it from
## (s); pushing, how far from there he can be pulled before he lets go (m); hopping in, and out to its side, how long it
## takes (s), how high (m), and how far out he lands (m); flung out of it by its crash (car_park.gd), how long and how
## high.
const CART_STEP_IN := 0.25
const CART_SLIP := 0.6
const CART_IN_TIME := 0.4
const CART_IN_ARC := 0.35
const CART_OUT_TIME := 0.4
const CART_OUT_ARC := 0.3
const CART_OUT := 0.85
const FLING_TIME := 0.75
const FLING_HIGH := 1.1
## How far apart his middle and the cart's must be before he's solid to it again, once he's let go of it (m).
const CART_CLEAR := 1.0
## Since 27 Nov 2026 (the author: "the jump up to the table is also difficult clunky can't do it from the sides"),
## the hop-up: F on the ground with a ledge ahead of him that's higher than he can jump onto, but not too high
## (HOP_UP_HIGH over his feet), on a body in the "hop_up" group (the picnic table, campsite.gd), scrambles him up
## onto it in one go, instead of jumping.
##   - Only where nothing of the ledge's own is lower on the way: the same day (the author: "from the sides it
##     shouldnt be able to direrctly go to the top", "the side ones atleast"), from the table's long sides he
##     jumps onto its bench first (HOP_UP_STEP_UP and over), then up, as before. So he hops straight up at its
##     ends, where there's no bench.
##   - It looks ahead along his facing, out to HOP_UP_REACH, and to either side of it (HOP_UP_SIDE), for the
##     ledge's edge; the first thing on each line he can't simply walk on decides that line.
##   - He lands HOP_UP_IN onto it past its edge, on the line nearest his facing where he has room (not on the
##     cooler, say), facing the way he faced.
##   - It takes HOP_UP_TIME, rising HOP_UP_ARC over the straight line, shown with the jump's clips, and he lands
##     as from a jump: the landing, and `landed` (heard round, as a jump's is).
##   - Anywhere else, F jumps as before.
const HOP_UP_HIGH := Vector2(0.42, 0.85)
const HOP_UP_STEP_UP := 0.1
const HOP_UP_REACH := 1.2
const HOP_UP_STEP := 0.15
const HOP_UP_SIDE := [0.0, -0.3, 0.3, -0.55, 0.55]
const HOP_UP_IN := 0.25
const HOP_UP_TIME := 0.34
const HOP_UP_ARC := 0.3
## Since 26 Nov 2026, picking something up (the author: "make it feel the items grabed need to natural
## motion at this current version it feels very harsh and clunky"). It's his the moment E is pressed,
## as before (`held`); what changes is how it's drawn getting there, in seconds from the press:
##   - he bows to it, his mouth coming down to it by GRAB_REACH (raccoon_grab.gd);
##   - as his mouth gets there (GRAB_PULL), it comes the last of the way to his jaws, never lower than
##     it lay, and is in them by GRAB_BITE;
##   - then he lifts his head with it over GRAB_LIFT, and tosses his chin (GRAB_TOSS long) as his head
##     comes up.
## Something already at his mouth (the speaker's plug, tugged out) is just in it, as before.
const GRAB_REACH := 0.16
const GRAB_PULL := 0.13
const GRAB_BITE := 0.21
const GRAB_LIFT := 0.26
const GRAB_TOSS := 0.24
## Closer to his mouth than this as he takes it (m), it's simply in his mouth.
const GRAB_AT_MOUTH := 0.06
## His mouth never reaches lower than this over the ground under him (m).
const GRAB_FLOOR := 0.05
## Letting go: a nod toward the ground ahead as it leaves his mouth, this deep (of a full reach), down
## by DROP_DOWN and back up by DROP_NOD (s), toward DROP_AT in his own space (m, at his size).
const DROP_DEPTH := 0.3
const DROP_DOWN := 0.08
const DROP_NOD := 0.3
const DROP_AT := Vector3(0.0, 0.06, -0.55)

@export var walk_speed := 2.0
@export var run_speed := 4.0
@export var sneak_speed := 1.0
@export var climb_speed := 1.2
## Fastest he turns standing or walking (rad/s).
@export var turn_speed := 10.0
## Overall scale of the raccoon and its collider.
@export var size := 0.8
@export var grab_range := 0.55

## Set by the level so movement follows the camera's facing.
var camera: Camera3D
## Set by the level: the trunks he can climb (see `climbable` in forest.gd).
var trees: Array[Dictionary] = []
var model: RaccoonModel
var held: RigidBody3D
## Since 23 Nov 2026: something he's dragging in his jaws (`grip`), or null.
var gripping: Node = null
## Since 27 Nov 2026: he's stepped in to what he's gripping (GRIP_THERE), and how long since he took it (s).
var grip_ready := true
var _grip_t := 0.0
## Since 24 Nov 2026: holding E at a job he shoves at, he's at it (PUSH_THERE) and shoving, not still
## walking up to it (_push_process).
var _push_ready := false
## Since 27 Nov 2026: holding E at a job he digs at, he's at it (PUSH_THERE) and digging (_dig_process),
## and the body it's on, which doesn't stop him meanwhile.
var _dig_ready := false
var _dig_body: CollisionObject3D = null
## Since 7 Dec 2026: what he's been sent for (`fetch`), or null; the way to it along the campers' walkways, the point
## on it he's making for, how old the way is (s), and how long he's been at it (s).
var fetching: RigidBody3D = null
var _fetch_path := PackedVector3Array()
var _fetch_i := 0
var _fetch_age := 0.0
var _fetch_t := 0.0
## Since 27 Nov 2026: how long since a snack came into his mouth (`take_snack`), for his chin's toss; -1 if not.
var _toss_t := -1.0
## A snack in his mouth that isn't a body he holds (the tutorial's stolen roasted
## marshmallow, roast_plate.gd): while he has it, E doesn't grab or drop; holding E
## eats it there (an Interactable), once it's allowed.
var snack: Node3D
## Since 30 Nov 2026, set, it also lets him under the broken board in the chase's lane (GAP_LAYER) while it's true;
## since 14 Dec 2026 under the fallen trunk in the chase's run.
var sneaking := false:
	set(value):
		sneaking = value
		set_collision_mask_value(GAP_BIT, not value)
## True while curled up in the hollow, including the hop in and the leap out.
var resting := false
## Set while the title screen is up: asleep in the hollow, a move key doesn't wake him
## (the menu uses W, S and the arrows).
var keep_asleep := false
## Set while the camp's tutorial holds the game (camp_tutorial.gd): he doesn't move, and
## E, Space and jump do nothing, until it lets go. Added 7 Nov 2026. Since 7 Dec 2026 it reads true too while he's
## been sent for something (`fetch`), whatever the tutorial sets it to each frame: the keys are held meanwhile, and
## nobody can catch him (camp_person.gd).
var input_locked := false:
	get:
		return input_locked or fetching != null or keys_held or crawling
## Since 15 Dec 2026 (CHANGE-BRIEF.md, "the bear bag on her head is the finale", F6): set by the finale (camp_finale.gd)
## from the tick the bag lands on her head: the keys are held, as `input_locked` has it, till the finale hands them back.
## Since 17 Dec 2026 the city's arrival holds them too, through it (city_arrival.gd).
var keys_held := false
## Since 17 Dec 2026: true in Level 1, where his leap when caught (`startle`) reads the chase's run's slope and lip by x
## (chase_lane.gd). The city, in its own coordinates and on the flat, sets it false (main.gd `_ready_city`).
var slope := true
## Since 17 Dec 2026 (CHANGE-BRIEF.md, "what phase 2 of the city builds, the arrival"): set by whatever holds the keys for
## it (city_arrival.gd), he stands still on the spot, and his model plays the clip of that name (raccoon_model.gd): "sniff",
## "rub_paws"; any other, such as "stop", his idle. "" is himself.
var gesture := ""
## Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone, and he rolls down to the road"): rolling down the run on
## his own (`roll`), curled up, till he's uncurled at rest at its end; `rolled` from then. Whoever starts it holds the
## keys (`keys_held`). The way (x, z), the piece of it he's on, his speed along it (m/s), how long he's been in the air
## (s), how far he's turned head over heels (radians), and whether he's at rest, uncurling.
var rolling := false
var rolled := false
var _roll_way := PackedVector2Array()
var _roll_i := 0
var _roll_speed := 0.0
var _roll_air := 0.0
var _tumble := 0.0
var _uncurling := false
## Since 17 Dec 2026, bowled back by a car on the city's highway (`knock_back`): till he lands, and how many turns heels
## over head he makes on the way.
var knocked := false
var _knock_turns := 1.0
## Since 20 Dec 2026, which way he tumbles flying (`knock_back`: -1, heels over head as he flies backwards; `fling`: +1,
## nose first the way he flies).
var _knock_sign := -1.0
## Since 20 Dec 2026, the car park's shopping cart (shopping_cart.gd): the one he's pushing, or riding (`riding`), or null;
## how long since he took hold of it (s); the one he's just hopped out of, till he's down.
var cart: Node3D = null
var riding := false
var _cart_t := 0.0
var _cart_left: Node3D = null
## Since 17 Dec 2026 (CHANGE-BRIEF.md, "what phase 2 of the city builds, the culvert"): through the city's culvert
## (`crawl`, culvert.gd), out of sight and the keys held, till he's out of the kerb drain. The way, how long each piece of
## it takes, the piece he's on, and whether he was drawn before.
var crawling := false
var _crawl_way := PackedVector3Array()
var _crawl_times := PackedFloat32Array()
var _crawl_i := 0
var _crawl_shown := true
## Since 26 Nov 2026 (the author: "the tuturial is out of wack completely free roam ... make it stricter in
## terms of what level of frredom user can have interms of actions when he reaches the campsite"): what the
## camp's tutorial lets him do at its step, on top of `input_locked` (camp_tutorial.gd sets it every frame).
## Each one set false stops that: "jump" (F), "laugh" (Space), "grab" (E: picking up, dropping, and the
## camp's jobs, camp_input.gd), "climb" (onto a trunk), "leave_cover" (a move key hopping him out of the
## bush). Left out, it's allowed; empty, as outside the tutorial, everything is.
var allowed := {}
## And how far he may go from `roam_middle` (m, along the ground); 0 for anywhere. At the edge he slides
## along it rather than going on out.
var roam_middle := Vector3.ZERO
var roam_radius := 0.0
## Sent running on his own (run_off): which way along the ground, and for how many more
## seconds; the move keys do nothing till then. Added 11 Nov 2026 for the tutorial's
## "Runnn!" (camp_tutorial.gd).
var _run_off := Vector3.ZERO
var _run_off_left := 0.0
## The hiding spot he's dived into (hide_spot.gd with `dive` on: the camp's bush), or
## null. Added 7 Nov 2026, when the author found hiding "clunky": walking into it, he
## dives in with a little hop and vanishes into it; a move key hops him out the way it
## points (DIVE_OUT), sneaking still if Ctrl's held.
var hiding_in: Node3D = null
var _shown_before := true
var _diving := false
var _dive_wait := 0.0
## True while on a tree trunk, including the hops on and off.
var climbing := false
## True while he's out along a tree's limb (climbing is true too), including the hops on
## and off it.
var on_limb := false
## True while he runs on the ground: Shift held, not sneaking, faster than a walk.
var running := false
## True while he moves on a trunk.
var climb_moving := false
## True from a jump's takeoff until he lands, and the height he took off from (the
## camera stays at it meanwhile).
var jumping := false
var jump_from_y := 0.0

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _push_speed := 0.0
var _speed := 0.0
var _turn := 0.0
## How fast he's turning on the ground (rad/s, positive = left).
var _yaw_rate := 0.0
var _voice: AudioStreamPlayer
var _run_sfx: AudioStreamPlayer
var _climb_sfx: AudioStreamPlayer
## How long each loop's condition has been false, for LOOP_HOLD.
var _quiet := {}
var _shape: CollisionShape3D
var _hop_from: Transform3D
var _hop_to: Transform3D
## 0..1 through a hop (into or out of the hollow, onto or off a trunk); -1 when not hopping.
var _hop_t := -1.0
var _hop_time := 0.8
var _hop_height := 0.9
## Called when the hop lands.
var _hop_done := Callable()
var _waking := false
## Where he lies in the hollow and where he lands when he leaps out.
var _rest_spot: Transform3D
var _rest_exit: Transform3D
## Seconds since he woke and started getting out of the hollow; -1 when he isn't.
var _leave_t := -1.0
## The trunk he's climbing, how far up it he is (metres along it) and where round
## it (radians, 0 on its +Z side).
var _tree: Dictionary
var _climb_along := 0.0
var _climb_angle := 0.0
## Which way round the trunk the held left/right key goes: 1 or -1, 0 when neither is held.
var _climb_side := 0.0
## How long he's been pushing into a trunk.
var _climb_push := 0.0
## Out on a limb: how far along it he is (metres from the trunk's middle), which way he
## faces along it (1 out, -1 back), and how far it's giving under him (radians at its root).
var _limb_along := 0.0
var _limb_facing := 1.0
var _limb_bend := 0.0
## A jump press waiting to be used (seconds it has left), and how long he can still
## jump since he was last on the ground.
var _jump_press := 0.0
var _coyote := 0.0
## Seconds since a jump's takeoff; ticks into soaking up its landing (-1 when he
## isn't), how hard that landing was (0..1) and how far he was tipped as he touched down.
var _air_t := 0.0
var _land_tick := -1
## True while he hops off a tree (the trunk or a limb), which is shown with the jump's
## clips (CHANGE-BRIEF.md, revision of 21 Nov 2026); its timing and path are the hop's.
var _tree_hop := false
var _land_hard := 0.0
var _land_pitch := 0.0
## Picking something up (GRAB_*): seconds since E took it (-1 when he isn't), where it lay, and where
## his mouth goes for it. Letting go (DROP_*): seconds since (-1 when he isn't nodding), and how far he
## was still reaching for it when he let go, which eases out.
var _grab_t := -1.0
var _grab_from := Transform3D()
var _grab_at := Vector3.ZERO
## Turning on the spot to take something (TAKE_TURN_*): what, and for how long so far (s).
var _take_turn: RigidBody3D = null
var _take_turn_t := 0.0
var _drop_t := -1.0
var _drop_reach := 0.0


func _ready() -> void:
	model = RaccoonModel.new()
	model.scale = Vector3.ONE * size
	add_child(model)

	# Lying capsule, bottom flush with the feet.
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.2 * size
	capsule.height = 0.8 * size
	var shape := CollisionShape3D.new()
	shape.shape = capsule
	shape.rotation.x = PI / 2
	shape.position = Vector3(0, 0.2, 0.04) * size
	add_child(shape)
	_shape = shape
	# A closed hiding spot's wall keeps him, and only him, out of it (hide_spot.gd).
	collision_mask |= HideSpot.CLOSED_LAYER
	# Since 27 Nov 2026 the stream's water is solid to him (forest.gd WATER_LAYER): he can't walk onto it.
	collision_mask |= WATER_LAYER
	# Since 29 Nov 2026 so is the girl's chair (camp_chair.gd), and nobody else runs into it.
	collision_mask |= PROP_LAYER
	# Since 30 Nov 2026 the broken board in the chase's lane, but for while he's sneaking (`sneaking`); since 14 Dec
	# 2026 the fallen trunk's gap in the chase's run instead.
	collision_mask |= GAP_LAYER
	# Since 14 Dec 2026 the lip's edge at the run's end, but for while he holds the beanie (`_physics_process`).
	collision_mask |= EDGE_LAYER

	_voice = _sound(CHITTER_SOUND, CHITTER_DB)
	_run_sfx = _sound(RUN_LOOP, RUN_DB)
	_climb_sfx = _sound(CLIMB_LOOP, CLIMB_DB)


## A player for one sound effect on the effects bus. If the sound hasn't been
## imported yet, the player stays silent.
func _sound(path: String, db: float) -> AudioStreamPlayer:
	var sfx := AudioStreamPlayer.new()
	sfx.bus = "SFX"
	sfx.volume_db = db
	if ResourceLoader.exists(path):
		sfx.stream = load(path)
	else:
		push_warning("This sound isn't imported yet: %s" % path)
	add_child(sfx)
	return sfx


func _physics_process(delta: float) -> void:
	running = false
	climb_moving = false
	_dive_wait = maxf(_dive_wait - delta, 0.0)
	_run_off_left = maxf(_run_off_left - delta, 0.0)
	_fetch_process(delta)
	# Since 14 Dec 2026 the lip's edge (EDGE_LAYER): solid to him but while he holds what lets him over it, the beanie
	# (its "over_the_lip", camp_finale.gd).
	set_collision_mask_value(EDGE_BIT, not (held != null and bool(held.get_meta("over_the_lip", false))))
	model.hopping = _hop_t >= 0.0
	model.gesture = gesture
	model.climbing = climbing and not on_limb
	# Only walking sets these.
	model.yaw_rate = 0.0
	model.look = 0.0
	model.accel = 0.0
	if rolling:
		_roll_process(delta)
	elif _hop_t >= 0.0:
		_hop_process(delta)
	elif gesture != "":
		_gesture_process(delta)
	elif resting:
		_rest_process(delta)
	elif hiding_in:
		_hide_process(delta)
	elif climbing and on_limb:
		_limb_process(delta)
	elif climbing:
		_climb_process(delta)
	elif cart:
		_cart_process(delta)
	elif gripping:
		_drag_process(delta)
	elif _pushing():
		_push_process(delta, _pushing())
	elif _digging():
		_dig_process(delta, _digging())
	elif _take_turn:
		_take_turn_process(delta)
	else:
		_walk_process(delta)
	if _cart_left:
		_drop_cart_exception()
	if _dig_body and not _digging():
		remove_collision_exception_with(_dig_body)
		_dig_body = null
		_dig_ready = false
	# After walking, which may have just taken off, so the model knows it the same tick.
	model.jumping = jumping or _land_tick >= 0 or (_tree_hop and _hop_t >= 0.0)
	model.landing = _land_tick >= 0
	# Since 23 Nov 2026: dragging something in his jaws (`gripping`), or at something with E held
	# (interactable.gd `drag`).
	model.dragging = _dragging()
	# Since 24 Nov 2026: tugging at a job with E held (interactable.gd `drag`, the speaker's plug), he turns
	# to face it, so his tug pulls it toward him.
	var tug := _tugging()
	if tug and gripping == null:
		var to := tug.global_position - global_position
		rotation.y = rotate_toward(rotation.y, atan2(-to.x, -to.z), turn_speed * delta)
	# Since 24 Nov 2026: shoving at something with E held (interactable.gd `push`).
	model.pushing = _pushing() != null and _push_ready
	# Since 20 Dec 2026: pushing the shopping cart (his `cart_push`, as fast as it goes), and riding it (his `ride`).
	model.cart_pushing = cart != null and not riding and _hop_t < 0.0
	model.riding = riding and _hop_t < 0.0
	# Since 27 Nov 2026: digging at something with E held, up over its rim (interactable.gd `dig`).
	model.rummaging = _digging() != null and _dig_ready
	# Since 7 Dec 2026: at any job with E held, he never slumps into `bored`.
	model.working = _working() or cart != null
	_reach_process(delta)
	_loop(_run_sfx, running, "SFX-RUN", delta)
	_loop(_climb_sfx, climb_moving, "SFX-CLIMB", delta)


## Starts a loop when its condition turns true and stops it once it has been false
## for LOOP_HOLD. A held key keeps the one loop going; it never stacks.
func _loop(sfx: AudioStreamPlayer, on: bool, id: String, delta: float) -> void:
	_quiet[id] = 0.0 if on else _quiet.get(id, 0.0) + delta
	if sfx.stream == null:
		return
	if on and not sfx.playing:
		sfx.play()
		sound_started.emit(id)
	elif not on and sfx.playing and _quiet[id] >= LOOP_HOLD:
		sfx.stop()


## Takes `thing` in his jaws to drag it (23 Nov 2026, the tablecloth: camp_pizza.gd; the author:
## "the cloth needs to be pulled like the natrual movement e grab and pull"). Till he lets go he
## faces it and moves only along its pull axis, away from it or back toward it, at DRAG_SPEED,
## playing his `drag` clip (_drag_process). `thing` gives `pull_axis()` (level, pointing away
## from it) and `face_point()`, and is told `released(player)` when he lets go. E or F lets go,
## and so does a fright. Since 23 Nov 2026 a thing can be dragged free (the keeper's box, camp_box.gd:
## "the box seems difficult to move around its should be free object it feels heavy"): with
## `drag_free()` true he moves any way the move keys point, still facing it, at its `drag_speed()`.
func grip(thing: Node) -> void:
	if held:
		_drop()
	gripping = thing
	grip_ready = not thing.has_method("grip_stand")
	_grip_t = 0.0
	_speed = 0.0
	_yaw_rate = 0.0
	velocity = Vector3.ZERO


## Lets go of what he's dragging, if anything.
func let_go() -> void:
	_leave_cart()
	if gripping == null:
		return
	var thing := gripping
	gripping = null
	if thing.has_method("released"):
		thing.released(self)


## Dragging: facing the thing, backing away from it or easing toward it along its pull axis, as
## the move keys point (or, dragged free, any way they point); no turning, running, sneaking or
## jumping.
func _drag_process(delta: float) -> void:
	if not is_instance_valid(gripping):
		gripping = null
		return
	var dir := _input_dir(_move_input())
	var free: bool = gripping.has_method("drag_free") and gripping.call("drag_free")
	var speed: float = gripping.call("drag_speed") if gripping.has_method("drag_speed") else DRAG_SPEED
	_grip_t += delta
	if not grip_ready:
		# Since 27 Nov 2026: first he steps in to it, his snout to its rim, the move keys waiting.
		var stand: Vector3 = gripping.call("grip_stand")
		var gap := Vector3(stand.x - global_position.x, 0.0, stand.z - global_position.z)
		var step := (gap * PUSH_PULL).limit_length(PUSH_SPEED)
		grip_ready = gap.length() < GRIP_THERE or _grip_t >= GRIP_IN_MOST
		if gap.length() < GRIP_THERE:
			step = gap / delta
		velocity.x = step.x
		velocity.z = step.z
	elif free:
		# Since 14 Dec 2026 his speed builds up along the way the keys point, not along x and z apart, which
		# set him off up to 31 degrees askew of it for his first few ticks (the girl's chair, camp_chair.gd).
		var want := Vector3(dir.x, 0.0, dir.z).limit_length(1.0) * speed
		var flat := Vector3(velocity.x, 0.0, velocity.z).move_toward(want, ACCEL * delta)
		velocity.x = flat.x
		velocity.z = flat.z
	else:
		var axis: Vector3 = gripping.call("pull_axis")
		var amount := clampf(dir.dot(axis), -1.0, 1.0) if dir.length_squared() > 0.01 else 0.0
		var along := Vector3(velocity.x, 0.0, velocity.z).dot(axis)
		along = move_toward(along, speed * amount, ACCEL * delta)
		velocity.x = axis.x * along
		velocity.z = axis.z * along
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravity * delta
	var at: Vector3 = gripping.call("face_point")
	var want := atan2(-(at.x - global_position.x), -(at.z - global_position.z))
	rotation.y = rotate_toward(rotation.y, want, turn_speed * delta)
	_yaw_rate = 0.0
	sneaking = false
	move_and_slide()
	_speed = Vector2(velocity.x, velocity.z).length()
	model.speed = _speed
	# Dragged free (the keeper's box), he steps with it (his `drag_walk` clip): backing off, or easing
	# forward toward it. Not the tablecloth: it's pulled by how far his mouth goes back in `drag`.
	# Since 14 Dec 2026 (the girl's chair, dragged the way the keys point, camp_chair.gd): going sideways to
	# it, his steps keep the way they had, so they don't flip back and forth tick to tick. Only going clearly
	# toward it or away from it (DRAG_WAY_SURE of his speed) turns them round.
	if free:
		var toward := velocity.dot(-global_basis.z)
		if toward > DRAG_WAY_SURE * _speed:
			model.drag_way = -1.0
		elif toward < -DRAG_WAY_SURE * _speed or model.drag_way == 0.0:
			model.drag_way = 1.0
	else:
		model.drag_way = 0.0
	model.walk_amount = 0.0
	model.crouch = move_toward(model.crouch, 0.0, delta * 5.0)


## True while he's dragging something in his jaws (`gripping`) or holding E at a job he drags at
## (interactable.gd `drag`).
func _dragging() -> bool:
	return gripping != null or _tugging() != null


## The job he's holding E at and tugging (interactable.gd `drag`), or null.
func _tugging() -> Node3D:
	for spot: Node in get_tree().get_nodes_in_group("interactable"):
		if spot.has_method("dragged_by") and spot.dragged_by(self):
			return spot as Node3D
	return null


## The job he's holding E at and shoving (interactable.gd `push`), or null.
func _pushing() -> Node3D:
	for spot: Node in get_tree().get_nodes_in_group("interactable"):
		if spot.has_method("pushed_by") and spot.pushed_by(self):
			return spot as Node3D
	return null


## The job he's holding E at and digging in (interactable.gd `dig`), or null.
func _digging() -> Node3D:
	for spot: Node in get_tree().get_nodes_in_group("interactable"):
		if spot.has_method("dug_by") and spot.dug_by(self):
			return spot as Node3D
	return null


## Since 7 Dec 2026: true while he's holding E at any job.
func _working() -> bool:
	for spot: Node in get_tree().get_nodes_in_group("interactable"):
		if spot.has_method("worked_by") and spot.worked_by(self):
			return true
	return false


## Digging in `spot` with E held (27 Nov 2026): up over its rim (his `rummage` clip), turned to face along
## the spot's -Z and moved so the rim is just ahead of his shoulders (DIG_AT, at his size). The body the
## spot is on doesn't stop him meanwhile. The move keys and F do nothing; letting go of E ends it.
func _dig_process(delta: float, spot: Node3D) -> void:
	if _dig_body == null:
		var body := spot.get_parent()
		while body and not body is CollisionObject3D:
			body = body.get_parent()
		_dig_body = body as CollisionObject3D
		if _dig_body:
			add_collision_exception_with(_dig_body)
	var into := -spot.global_basis.z
	var want := atan2(-into.x, -into.z)
	rotation.y = rotate_toward(rotation.y, want, turn_speed * delta)
	var at := spot.global_position
	var stand := Vector3(at.x, global_position.y, at.z) - Basis(Vector3.UP, want) * (DIG_AT * size)
	var gap := Vector3(stand.x - global_position.x, 0.0, stand.z - global_position.z)
	var step := (gap * PUSH_PULL).limit_length(PUSH_SPEED)
	velocity = Vector3(step.x, 0.0 if is_on_floor() else velocity.y - _gravity * delta, step.z)
	_yaw_rate = 0.0
	sneaking = false
	move_and_slide()
	_dig_ready = gap.length() < PUSH_THERE and absf(angle_difference(rotation.y, want)) < 0.3
	_speed = 0.0 if _dig_ready else Vector2(velocity.x, velocity.z).length()
	model.speed = _speed
	model.walk_amount = clampf(_speed / walk_speed, 0.0, 1.0)
	model.crouch = move_toward(model.crouch, 0.0, delta * 5.0)


## Since 19 Dec 2026 (TAKE_TURN_*): turns him on the spot to face `body`, then takes it with his own grab (`_grab`).
func turn_and_take(body: RigidBody3D) -> void:
	_take_turn = body
	_take_turn_t = 0.0


func _take_turn_process(delta: float) -> void:
	var body := _take_turn
	if not is_instance_valid(body) or held or snack:
		_take_turn = null
		return
	var to := body.global_position - global_position
	var want := atan2(-to.x, -to.z)
	var was := rotation.y
	rotation.y = rotate_toward(rotation.y, want, turn_speed * delta)
	_yaw_rate = 0.0
	velocity = Vector3(0.0, 0.0 if is_on_floor() else velocity.y - _gravity * delta, 0.0)
	sneaking = false
	move_and_slide()
	_speed = 0.0
	model.speed = 0.0
	model.walk_amount = 0.0
	# Turning on the spot, he steps round (raccoon_model.gd TURN_STEP).
	model.yaw_rate = angle_difference(was, rotation.y) / delta
	model.crouch = move_toward(model.crouch, 0.0, delta * 5.0)
	_take_turn_t += delta
	if absf(angle_difference(rotation.y, want)) < TAKE_TURN_THERE or _take_turn_t >= TAKE_TURN_MOST:
		_take_turn = null
		_grab(body)


## Since 27 Nov 2026: `thing` is in his mouth as a snack (`snack`: E doesn't drop it; held E may eat it),
## not a body he holds: the cooler's fish, as he comes up out of it. Whoever gives it puts it in his
## mouth (model.mouth). The lines burst round it (`took`), and he tosses his chin as his head comes up.
func take_snack(thing: Node3D) -> void:
	snack = thing
	_toss_t = 0.0
	took.emit(thing)


## Shoving at `spot` with E held (24 Nov 2026): up on his hind legs (his `push` clip), turned and moved
## so it's at his front paws (PUSH_AT, at his size), on the side of it he came to it from. The move keys
## and F do nothing; letting go of E ends it.
func _push_process(delta: float, spot: Node3D) -> void:
	var at := spot.global_position
	var to := Vector3(at.x - global_position.x, 0.0, at.z - global_position.z)
	var paws := PUSH_AT * size
	# Facing so the spot lies where his paws are: as far round to his right as PUSH_AT is.
	var want := atan2(-to.x, -to.z) + atan2(paws.x, -paws.z)
	rotation.y = rotate_toward(rotation.y, want, turn_speed * delta)
	var stand := Vector3(at.x, global_position.y, at.z) - Basis(Vector3.UP, want) * paws
	var gap := Vector3(stand.x - global_position.x, 0.0, stand.z - global_position.z)
	var step := (gap * PUSH_PULL).limit_length(PUSH_SPEED)
	velocity = Vector3(step.x, 0.0 if is_on_floor() else velocity.y - _gravity * delta, step.z)
	_yaw_rate = 0.0
	sneaking = false
	move_and_slide()
	# He walks up to it, and rears up to shove once he's there (`_push_ready`, read for model.pushing).
	_push_ready = gap.length() < PUSH_THERE
	_speed = 0.0 if _push_ready else Vector2(velocity.x, velocity.z).length()
	model.speed = _speed
	model.walk_amount = clampf(_speed / walk_speed, 0.0, 1.0)
	model.crouch = move_toward(model.crouch, 0.0, delta * 5.0)


func is_hopping() -> bool:
	return _hop_t >= 0.0 or _leave_t >= 0.0


## True from when he starts curling up in the hollow until he wakes.
func is_napping() -> bool:
	return resting and not _waking and model.sleep > 0.0


func _walk_process(delta: float) -> void:
	var input := _move_input()
	var dir := Vector3(input.x, 0.0, input.y)
	if camera:
		dir = dir.rotated(Vector3.UP, camera.global_rotation.y)

	var run_key := Input.is_action_pressed("run") or running_off()
	sneaking = Input.is_action_pressed("sneak") and not running_off()
	var speed := walk_speed
	if sneaking:
		speed = sneak_speed
	elif run_key:
		speed = run_speed
	_push_speed = speed * dir.length()

	# Turn toward the input with weight: the turn rate builds up toward what it takes
	# to face it, and brakes in time to finish facing it. In the air he has less to
	# push against, so he turns less and keeps his momentum.
	var has_input := dir.length_squared() > 0.01
	var control := AIR_CONTROL if jumping else 1.0
	var want := 0.0
	var target_rate := 0.0
	if has_input:
		want = wrapf(atan2(-dir.x, -dir.z) - rotation.y, -PI, PI)
		# Asked to go nearly straight back, he keeps turning the way he already is.
		if absf(want) > 2.6 and _yaw_rate * want < 0.0:
			want -= signf(want) * TAU
		var top := turn_speed * lerpf(1.0, RUN_TURN, clampf(_speed / run_speed, 0.0, 1.0)) * control
		var braking := minf(sqrt(1.6 * TURN_BRAKE * absf(want)), 12.0 * absf(want))
		target_rate = signf(want) * minf(top, braking)
	var building := absf(target_rate) > absf(_yaw_rate) and target_rate * _yaw_rate >= 0.0
	_yaw_rate = move_toward(_yaw_rate, target_rate, (TURN_ACCEL if building else TURN_BRAKE) * control * delta)
	rotation.y = wrapf(rotation.y + _yaw_rate * delta, -PI, PI)
	var forward := -global_basis.z

	# Then travel with momentum, mostly the way he faces: slower while facing away
	# from where he wants to go, so U-turns become arcs, and his heading swings
	# round after his body rather than snapping to it.
	var planar := Vector3(velocity.x, 0.0, velocity.z)
	var moving := planar.length()
	var heading := planar / moving if moving > 0.05 else forward
	var target_speed := 0.0
	if has_input:
		var travel := forward.rotated(Vector3.UP, clampf(want, -SLIP, SLIP))
		target_speed = speed * dir.length() * lerpf(0.35, 1.0, (1.0 + forward.dot(dir.normalized())) * 0.5)
		if moving <= 0.05:
			heading = travel
		else:
			var most := GRIP * control / maxf(moving, 0.5) * delta
			heading = heading.rotated(Vector3.UP, clampf(heading.signed_angle_to(travel, Vector3.UP), -most, most))
	elif jumping:
		target_speed = moving
	var before := moving
	moving = move_toward(moving, target_speed, (ACCEL if target_speed > moving else DECEL) * control * delta)
	_speed = moving
	running = not sneaking and run_key and _speed > walk_speed + 0.1 and not jumping
	velocity.x = heading.x * moving
	velocity.z = heading.z * moving

	# Jumping: off at once (or as soon as he can, for a press just before he lands, which
	# also cuts a landing short), up under a snappy pull that's stronger still if F is let
	# go, down faster still. Each takeoff is a new jump for the model's clips (jump_id).
	_jump_press = maxf(_jump_press - delta, 0.0)
	_coyote = JUMP_COYOTE if is_on_floor() and not jumping else maxf(_coyote - delta, 0.0)
	# Since 27 Nov 2026: by a ledge he can't jump onto (HOP_UP_*), F hops him up onto it instead.
	if _jump_press > 0.0 and is_on_floor() and not jumping:
		var up = _hop_up_spot()
		if up != null:
			_jump_press = 0.0
			_coyote = 0.0
			_hop(global_transform, up, HOP_UP_TIME, HOP_UP_ARC, _end_hop_up)
			_show_tree_hop()
			return
	if _jump_press > 0.0 and _coyote > 0.0:
		_jump_press = 0.0
		_coyote = 0.0
		jumping = true
		jump_from_y = global_position.y
		_air_t = 0.0
		_land_tick = -1
		velocity.y = sqrt(2.0 * JUMP_GRAVITY * JUMP_HEIGHT)
		model.jump_id += 1
	if jumping:
		var pull := JUMP_GRAVITY if velocity.y > 0.0 else FALL_GRAVITY
		if velocity.y > 0.0 and not Input.is_action_pressed("jump"):
			pull *= JUMP_CUT
		velocity.y -= pull * delta
	elif not is_on_floor():
		velocity.y -= _gravity * delta
	var rising := velocity.y

	# For the body: how hard he's turning, where he's looking to go, how he's speeding up.
	model.turn = clampf(_yaw_rate / 6.0, -1.0, 1.0)
	model.yaw_rate = _yaw_rate
	model.look = want
	model.accel = (moving - before) / maxf(delta, 0.0001)

	_keep_in_bounds()
	move_and_slide()
	_push_bodies(delta)
	_carry()
	_jump_pose(delta, rising)

	var ground_speed := Vector2(velocity.x, velocity.z).length()
	model.speed = ground_speed
	model.walk_amount = clampf(ground_speed / walk_speed, 0.0, 1.0)
	model.walk_phase += ground_speed * delta * 7.0 / size
	model.crouch = move_toward(model.crouch, 1.0 if sneaking else 0.0, delta * 5.0)

	# Pushing into a tree trunk for a moment starts a climb.
	var tree := _trunk_ahead(dir) if is_on_floor() else {}
	_climb_push = _climb_push + delta if not tree.is_empty() and can("climb") else 0.0
	if _climb_push > 0.2:
		_start_climb(tree)


## True if the camp's tutorial lets him do `action` now (`allowed`); outside it, always.
func can(action: String) -> bool:
	return bool(allowed.get(action, true))


## Kept within `roam_radius` of `roam_middle`, if it's set: at the edge, what would take him further out
## is taken off his velocity, so he slides along it. Already beyond it, he can only come back in.
func _keep_in_bounds() -> void:
	if roam_radius <= 0.0:
		return
	var out := Vector3(global_position.x - roam_middle.x, 0.0, global_position.z - roam_middle.z)
	if out.length() < roam_radius - 0.05:
		return
	var n := out.normalized()
	var going_out := velocity.x * n.x + velocity.z * n.z
	if going_out > 0.0:
		velocity.x -= n.x * going_out
		velocity.z -= n.z * going_out


func _move_input() -> Vector2:
	if running_off():
		# The way he's been sent, in the keys' terms (turned back by the camera's yaw, as
		# the keys are turned by it).
		var way := _run_off.rotated(Vector3.UP, -camera.global_rotation.y) if camera else _run_off
		return Vector2(way.x, way.z)
	if input_locked:
		return Vector2.ZERO
	return Input.get_vector("move_left", "move_right", "move_forward", "move_back")


## Sends him running `way` (along the ground) on his own for `seconds`, as if Shift and
## a move key were held; the move keys have him again after. For the tutorial's "Runnn!"
## (camp_tutorial.gd).
func run_off(way: Vector3, seconds: float) -> void:
	_run_off = Vector3(way.x, 0.0, way.z).normalized()
	_run_off_left = seconds


## True while he's running on his own (run_off).
func running_off() -> bool:
	return _run_off_left > 0.0


## Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone, and he rolls down to the road", D3 and D4; camp_finale.gd,
## past the gully's bend in the chase with the beanie, chase_lane.gd `rolls_from`): he loses his footing and rolls on his own, curled up, along `way`
## (x, z; chase_lane.gd `roll_way`) down the run, under the stone, over the lip and down the bank, and comes to rest at
## its end. Whoever starts it holds the keys. Curled up he's under the stone, as if sneaking (GAP_LAYER out of his mask
## while he rolls), and over the lip's edge, holding the beanie.
func roll(way: PackedVector2Array) -> void:
	if jumping or _land_tick >= 0:
		_end_jump()
	_run_off_left = 0.0
	rolling = true
	rolled = false
	_uncurling = false
	_roll_way = way
	_roll_i = 0
	_roll_speed = Vector2(velocity.x, velocity.z).length()
	_roll_air = 0.0
	_tumble = 0.0
	sneaking = false
	set_collision_mask_value(GAP_BIT, false)
	model.curled = true
	model.tumble = 0.0
	model.tumble_was = 0.0


## Each tick of his roll (`roll`): along the way, gathering speed down the slope, braking to rest at its end, turning
## head over heels as he goes; then uncurling.
func _roll_process(delta: float) -> void:
	set_collision_mask_value(GAP_BIT, false)
	var at := Vector2(global_position.x, global_position.z)
	if _uncurling:
		var whole := ceilf(_tumble / TAU - 0.001) * TAU
		_tumble = move_toward(_tumble, whole, UNCURL * TAU * delta)
		model.tumble_was = model.tumble
		model.tumble = _tumble
		velocity = Vector3(0.0, velocity.y - _gravity * delta if not is_on_floor() else 0.0, 0.0)
		move_and_slide()
		_carry()
		if is_equal_approx(_tumble, whole):
			_tumble = 0.0
			model.tumble = 0.0
			model.tumble_was = 0.0
			model.curled = false
			rolling = false
			rolled = true
			_uncurling = false
			sneaking = false
		return
	# On along the way: onto the next piece once he's level with this one's end.
	while _roll_i < _roll_way.size() - 2:
		var from := _roll_way[_roll_i]
		var to := _roll_way[_roll_i + 1]
		if (at - to).dot(to - from) < 0.0:
			break
		_roll_i += 1
	var a := _roll_way[_roll_i]
	var b := _roll_way[mini(_roll_i + 1, _roll_way.size() - 1)]
	var ab := b - a
	var t := clampf((at - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	# Where he steers for, ROLL_AHEAD on along it, and how far it is still to its end.
	var ahead := ROLL_AHEAD
	var aim := b
	var left := ab.length() * (1.0 - t)
	var on := left
	for i in range(_roll_i + 1, _roll_way.size()):
		if i > _roll_i + 1:
			left += _roll_way[i].distance_to(_roll_way[i - 1])
	if on >= ahead:
		aim = a + ab * (t + ahead / maxf(ab.length(), 0.0001))
	else:
		ahead -= on
		for i in range(_roll_i + 2, _roll_way.size()):
			var piece := _roll_way[i].distance_to(_roll_way[i - 1])
			aim = _roll_way[i]
			if piece >= ahead:
				aim = _roll_way[i - 1].lerp(_roll_way[i], ahead / maxf(piece, 0.0001))
				break
			ahead -= piece
	var dir := aim - at
	if dir.length() > 0.01:
		dir = dir.normalized()
		rotation.y = atan2(-dir.x, -dir.y)
	else:
		dir = Vector2(-sin(rotation.y), -cos(rotation.y))
	if is_on_floor():
		if _roll_air > ROLL_LANDING:
			_roll_speed *= ROLL_BOUNCE
		_roll_air = 0.0
		# Downhill he gathers speed, as soon as it tips at all (ROLL_TIPPED); on the flat he doesn't.
		if get_floor_normal().y < ROLL_TIPPED:
			_roll_speed = minf(_roll_speed + ROLL_GATHER * delta, ROLL_TOP)
		_roll_speed = minf(_roll_speed, sqrt(2.0 * ROLL_BRAKE * left))
		velocity.y = 0.0
	else:
		_roll_air += delta
		velocity.y -= _gravity * delta
	velocity.x = dir.x * _roll_speed
	velocity.z = dir.y * _roll_speed
	var was := global_position
	move_and_slide()
	_carry()
	var moved := Vector2(global_position.x - was.x, global_position.z - was.z).length()
	_tumble += moved / TUMBLE_TURN * TAU
	model.tumble_was = model.tumble
	model.tumble = _tumble
	model.speed = moved / maxf(delta, 0.0001)
	model.walk_amount = 0.0
	model.crouch = 0.0
	model.pitch = 0.0
	# At rest at its end: he finishes the turn he's in and uncurls.
	if is_on_floor() and (left < 0.05 or (_roll_speed < 0.05 and _roll_i >= _roll_way.size() - 2)):
		_roll_speed = 0.0
		velocity = Vector3.ZERO
		_uncurling = true


## Since 7 Dec 2026 (camp_finale.gd, the camper's fall with the cake: his beanie flies off, and the raccoon takes it on
## his own; the author: "us grabbing it on its own and starting the sequence of running away"): sends him for `item`.
## Whoever sends him holds the keys meanwhile (`input_locked`). He lets go of whatever he has, comes out of a hiding
## spot or down from a tree, runs to it along the campers' walkways (run_off) and takes it in his jaws (`_grab`); since
## 14 Dec 2026 the beanie goes onto his head (its hold, camp_finale.gd), and he still holds it (`held`).
func fetch(item: RigidBody3D) -> void:
	fetching = item
	_fetch_t = 0.0
	_fetch_age = INF


## Each tick he's been sent for something (`fetch`): on his way to it, or taking it.
func _fetch_process(delta: float) -> void:
	if fetching == null:
		return
	if not is_instance_valid(fetching) or held == fetching:
		fetching = null
		return
	_fetch_t += delta
	var at := fetching.global_position
	var to_it := Vector3(at.x - global_position.x, 0.0, at.z - global_position.z)
	if gripping:
		let_go()
	if held and held != fetching:
		_drop()
	if _hop_t >= 0.0:
		return
	if hiding_in:
		hop_out(to_it.normalized() if to_it.length() > 0.01 else -global_basis.z)
		return
	if climbing and on_limb:
		_limb_off()
		return
	if climbing:
		_climb_off()
		return
	var mouth := model.mouth.global_position
	var reach: float = fetching.get_meta("grab_radius", 0.1)
	var close := Vector2(at.x - mouth.x, at.z - mouth.z).length() - reach < grab_range
	if close and fetching.linear_velocity.length() < FETCH_SETTLED or _fetch_t > FETCH_GIVE_UP:
		_grab(fetching)
		fetching = null
		return
	# The way there, worked out again now and then, as the campers' are (camp_person.gd `_go`).
	_fetch_age += delta
	if _fetch_age > 0.5:
		_fetch_path = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, at, true)
		_fetch_i = 0
		_fetch_age = 0.0
	while _fetch_i < _fetch_path.size() - 1 and Vector2(_fetch_path[_fetch_i].x - global_position.x,
			_fetch_path[_fetch_i].z - global_position.z).length() < 0.35:
		_fetch_i += 1
	var next := at if _fetch_i >= _fetch_path.size() - 1 else _fetch_path[_fetch_i]
	var way := Vector3(next.x - global_position.x, 0.0, next.z - global_position.z)
	run_off(way if way.length() > 0.01 else to_it, 0.1)


## Jumps: now if he's on the ground, or as soon as he lands (see JUMP_BUFFER).
func jump() -> void:
	_jump_press = JUMP_BUFFER


## Lands a jump once he's back down, and poses him through it. Leaving, his hind legs
## push off and he squashes for a moment; at the top he's stretched out; he tips nose
## up on the way up and nose down coming down. Landed, his front paws take it, he
## squashes as hard as he came down and his hind legs come in, and then he's back in
## his own stride. `rising` is how fast he was going up (m/s) before this tick's move.
func _jump_pose(delta: float, rising: float) -> void:
	var lift := sqrt(2.0 * JUMP_GRAVITY * JUMP_HEIGHT)
	var just_landed := false
	if jumping and _air_t > 0.0 and rising <= 0.0 and is_on_floor():
		jumping = false
		_land_tick = 0
		just_landed = true
		_land_hard = clampf(-rising / lift, 0.3, 1.0)
		_land_pitch = model.pitch
		landed.emit()
	# His pose through it all is the jump's clips (raccoon_model.gd plays them from
	# `jumping` and `landing`), with squash and pitch laid over them.
	if jumping:
		_air_t += delta
		model.squash = 0.5 * maxf(0.0, 1.0 - _air_t / 0.1)
		var tip := clampf(atan2(velocity.y, maxf(_speed, 1.5)) * 0.35, -0.35, 0.3)
		model.pitch = tip * smoothstep(0.0, 0.08, _air_t)
	elif _land_tick >= 0:
		# LAND_TIME in ticks: landed + 0 to landed + 11; he's out of it on landed + 12.
		var land_ticks := roundi(LAND_TIME * Engine.physics_ticks_per_second)
		if not just_landed:
			_land_tick += 1
		if _land_tick >= land_ticks:
			_end_jump()
			return
		var f := minf((_land_tick + 1.0) / land_ticks, 1.0)
		model.squash = 0.8 * _land_hard * sin(PI * sqrt(f))
		model.pitch = _land_pitch * (1.0 - smoothstep(0.0, 0.6, f))


## Out of a jump's poses, landed or not.
func _end_jump() -> void:
	jumping = false
	_land_tick = -1
	model.leap = -1.0
	model.squash = 0.0
	model.pitch = 0.0


## Puts him straight at `pos` with whatever he's carrying, for the tests. He's drawn
## between physics ticks, so this resets that, or he'd be drawn sliding there.
func place(pos: Vector3) -> void:
	# Put somewhere: no longer sent running.
	_run_off_left = 0.0
	if hiding_in:
		_stop_hiding()
	if _diving:
		# Put somewhere mid-dive: the dive's off.
		_diving = false
		_hop_t = -1.0
		_shape.disabled = false
	global_position = pos
	# Put somewhere mid-grab or mid-nod: what he took is straight in his mouth, his head up.
	_grab_t = -1.0
	_drop_t = -1.0
	_toss_t = -1.0
	model.reach = 0.0
	model.reach_was = 0.0
	model.reach_toss = 0.0
	model.reach_toss_was = 0.0
	_carry()
	reset_physics_interpolation()
	if held:
		held.reset_physics_interpolation()


## Hops up to `spot` (the hollow in the home pine) and curls up there to sleep.
## A move key wakes him and he leaps out, landing on `exit`.
func rest(spot: Transform3D, exit: Transform3D) -> void:
	if resting:
		return
	if held:
		_drop()
	var from_trunk := climbing
	_rest_spot = spot
	_rest_exit = exit
	climbing = false
	resting = true
	_waking = false
	_hop(global_transform, spot, 0.5 if from_trunk else 0.8, 0.25 if from_trunk else 0.9)


## Puts him straight into `spot` in the hollow, already curled up asleep, as the title
## screen leaves him when the game starts. A move key wakes him and he leaps out to
## `exit`, as after any nap.
func start_asleep(spot: Transform3D, exit: Transform3D) -> void:
	_rest_spot = spot
	_rest_exit = exit
	resting = true
	_waking = false
	_shape.disabled = true
	velocity = Vector3.ZERO
	global_transform = spot
	model.sleep = 1.0
	reset_physics_interpolation()


## Moves him from one transform to another along an arc `height` high, turning as
## he goes, then calls `done`. Collisions are off meanwhile.
## Shooed by one of the campers standing at `from` (camp_person.gd): he drops what he's
## carrying and leaps away from them, as far as STARTLE_LEAPS allows without landing
## in anything. Not while he's up a tree, in the hollow or already in the air.
## Since 16 Dec 2026 (CHANGE-BRIEF.md, "caught, he keeps the beanie, and never leaps through a wall"; the author: "user is
## able to go through this also when caught dont let the benie drop other thing can be dropped but not the benie"): he
## keeps the beanie he wears (`keeps_held`), and never leaps through a wall (STARTLE_WALLS). Till then the hop, its
## collider off, could carry him through the gully's bank and out of the run, where the men couldn't follow.
func startle(from: Vector3) -> void:
	if resting or climbing or is_hopping():
		return
	# Out of a hiding spot first, so he's seen again as he leaps (nothing catches him in
	# one: camp_person.gd).
	if hiding_in:
		_stop_hiding()
	if held and not keeps_held():
		_drop()
	let_go()
	var away := global_position - from
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else global_basis.z
	var space := get_world_3d().direct_space_state
	var probe := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.25
	probe.shape = ball
	probe.exclude = [get_rid()]
	var here := Vector2(global_position.x, global_position.z)
	for turn: float in STARTLE_TURNS:
		var way := away.rotated(Vector3.UP, turn)
		var facing := Basis(Vector3.UP, atan2(-way.x, -way.z))
		for far: float in STARTLE_LEAPS:
			var land := global_position + way * far
			# Since 14 Dec 2026, where the ground falls east of the camp (chase_lane.gd `height`), he lands on it as it
			# is there; and never over the lip or back up the bank from below it, so he's never left on the verge
			# without the beanie, nor back up without the chase. On the flat, as before.
			var there := Vector2(land.x, land.z)
			if slope and (there.x >= ChaseLane.LIP) != (here.x >= ChaseLane.LIP):
				continue
			if slope:
				land.y += ChaseLane.height(there) - ChaseLane.height(here)
			probe.transform = Transform3D(Basis(), land + Vector3.UP * 0.3)
			if space.intersect_shape(probe, 1).is_empty() and not _walled(space, land):
				_hop(global_transform, Transform3D(facing, land), STARTLE_TIME, STARTLE_HEIGHT, _end_startle)
				return


## Since 16 Dec 2026: true if a wall the people can't reach across (STARTLE_WALLS) stands between him and `land`, at any
## of STARTLE_RAYS over his feet and the ground there. A ray that starts inside a wall's box doesn't see that box, so
## pressed against a wall he can still leap away from it.
func _walled(space: PhysicsDirectSpaceState3D, land: Vector3) -> bool:
	for up: float in STARTLE_RAYS:
		var query := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * up, land + Vector3.UP * up,
			STARTLE_WALLS, [get_rid()])
		if not space.intersect_ray(query).is_empty():
			return true
	return false


## Since 16 Dec 2026 (CHANGE-BRIEF.md, "caught, he keeps the beanie, and never leaps through a wall"): true if what he
## holds stays with him when he's caught (camp_person.gd PURSUE, `startle`): the beanie he wears (its "kept_when_caught",
## camp_finale.gd). Anything else he drops, as before.
func keeps_held() -> bool:
	return held != null and bool(held.get_meta("kept_when_caught", false))


func _end_startle() -> void:
	_shape.disabled = false


## Since 17 Dec 2026 (CHANGE-BRIEF.md, "what phase 2 of the city builds, its first piece, the traffic"; Level 2's C9, a
## thing the city needs that he couldn't yet do): hit by a car on the city's highway (highway.gd `_hit`, which decides it
## and where: since 17 Dec 2026 as it's about to hit him, and one lane back, CHANGE-BRIEF.md's "a car about to hit him
## startles him back one lane"), he's bowled back onto `to`. He turns to face the way he was hit from and flies
## backwards, curled up in his `roll` ball and tumbling heels over head (model `curled`, `tumble`, as he rolls down the
## run), a hop as the startle's: KNOCK_TIME and KNOCK_PER_M a metre long, KNOCK_RISE of its length high within KNOCK_HIGH,
## a turn for each KNOCK_TURN, at least one. He lets go of what he's dragging, and keeps what he holds. Nothing hurts him.
## (On 17 Dec 2026 it was his startle leap for a while, and back to this at the author's word: "revert bacj to roll for
## the highyway".)
func knock_back(to: Vector3) -> void:
	if knocked or resting or climbing or rolling or is_hopping():
		return
	if hiding_in:
		_stop_hiding()
	let_go()
	var back := Vector3(global_position.x - to.x, 0.0, global_position.z - to.z)
	var far := back.length()
	var facing := Basis(Vector3.UP, atan2(-back.x, -back.z)) if far > 0.01 else global_basis
	knocked = true
	_knock_sign = -1.0
	_knock_turns = maxf(1.0, roundf(far / KNOCK_TURN))
	_hop(global_transform, Transform3D(facing, to), KNOCK_TIME + far * KNOCK_PER_M,
		clampf(far * KNOCK_RISE, KNOCK_HIGH.x, KNOCK_HIGH.y), _end_knock)
	model.curled = true
	model.tumble = 0.0
	model.tumble_was = 0.0


## Down after `knock_back`: uncurled, solid again, and landing as from a jump (no `landed`: nobody hears it yet).
func _end_knock() -> void:
	knocked = false
	_shape.disabled = false
	model.curled = false
	model.tumble = 0.0
	model.tumble_was = 0.0
	_land_tick = 0
	_land_hard = 0.6
	_land_pitch = 0.0


## Since 20 Dec 2026 (CHANGE-BRIEF.md, "what the city builds, the car park's shopping cart"): flung out of the shopping
## cart he's riding as it crashes into the trolley bay (car_park.gd decides it and where), to `to`: as `knock_back`, curled
## up in his `roll` ball, but facing the way he flies and tumbling nose first, FLING_TIME long and FLING_HIGH high, over
## the bay's end rail, onto his feet.
## Since 20 Dec 2026 (home_ending.gd, the carrier opened under his tree) a shorter, lower tumble: `time` and `high` in
## place of FLING_TIME and FLING_HIGH.
func fling(to: Vector3, time := FLING_TIME, high := FLING_HIGH) -> void:
	var c := cart
	cart = null
	riding = false
	if c:
		_cart_left = c
	var way := Vector3(to.x - global_position.x, 0.0, to.z - global_position.z)
	var far := way.length()
	var facing := Basis(Vector3.UP, atan2(-way.x, -way.z)) if far > 0.01 else global_basis
	knocked = true
	_knock_sign = 1.0
	_knock_turns = maxf(1.0, roundf(far / KNOCK_TURN))
	_hop(global_transform, Transform3D(facing, to), time, high, _end_fling)
	model.curled = true
	model.tumble = 0.0
	model.tumble_was = 0.0


func _end_fling() -> void:
	_end_knock()
	_drop_cart_exception()


## Since 20 Dec 2026 (shopping_cart.gd, its E spots): E pressed at the end `at_end` of `the_cart` (+1 its front, -1 its
## back) takes hold of it there. He steps in to where he pushes it from (CART_STEP_IN), then pushes it while E's held
## (_cart_process). Not while he holds anything in his jaws (its E spots need an empty mouth), drags anything, or is in
## the middle of anything else.
func push_cart(the_cart: Node3D, at_end: int) -> void:
	if cart or held or gripping or is_hopping() or resting or climbing or rolling or knocked or hiding_in:
		return
	cart = the_cart
	riding = false
	_cart_t = 0.0
	add_collision_exception_with(cart)
	cart.add_collision_exception_with(self)
	cart.take(at_end)
	velocity = Vector3.ZERO
	_speed = 0.0
	_yaw_rate = 0.0


## Lets go of the cart he's pushing, or gets out of it where he is (a fright, a catch: `let_go`). Not the crash, which
## flings him (`fling`), nor F, which hops him out (_hop_out_of_cart).
func _leave_cart() -> void:
	if cart == null:
		return
	var c := cart
	var was_riding := riding
	cart = null
	riding = false
	c.release()
	_cart_left = c
	if was_riding:
		_shape.disabled = false
	_drop_cart_exception()


## Solid to the cart he's just let go of or got out of again, once he's clear of it (CART_CLEAR between their middles), so
## neither is caught in the other as it rolls off (_physics_process asks every tick till then).
func _drop_cart_exception() -> void:
	if _cart_left == null:
		return
	if not is_instance_valid(_cart_left):
		_cart_left = null
		return
	var d := Vector2(_cart_left.global_position.x - global_position.x, _cart_left.global_position.z - global_position.z)
	if d.length() < CART_CLEAR or _hop_t >= 0.0:
		return
	remove_collision_exception_with(_cart_left)
	_cart_left.remove_collision_exception_with(self)
	_cart_left = null


## Pushing the cart, E held: up on his hind legs at its end (his `push` clip; model `pushing`), where it says
## (shopping_cart.gd `push_spot`), facing it; the move keys steer it and drive it on (it moves itself, from `keys`). Let go
## of E and he lets go of it; pulled more than CART_SLIP from his place (he's caught on something), he lets go too. F
## hops him into it. Riding it: on its basket's floor (`seat`), the move keys steering it, F hopping him out to its side.
func _cart_process(delta: float) -> void:
	if not is_instance_valid(cart):
		cart = null
		riding = false
		return
	var jump_now := Input.is_action_just_pressed("jump") and can("jump") and not input_locked
	model.speed = 0.0
	model.walk_amount = 0.0
	model.turn = 0.0
	model.crouch = move_toward(model.crouch, 0.0, delta * 5.0)
	sneaking = false
	_yaw_rate = 0.0
	if riding:
		global_transform = cart.seat()
		velocity = Vector3.ZERO
		_speed = 0.0
		cart.keys = Vector3.ZERO if input_locked else keys_way()
		_carry()
		if jump_now:
			_hop_out_of_cart()
		return
	if input_locked or not Input.is_action_pressed("grab") or not can("grab"):
		_leave_cart()
		return
	_cart_t += delta
	var spot: Vector3 = cart.push_spot(cart.end)
	var gap := Vector3(spot.x - global_position.x, 0.0, spot.z - global_position.z)
	if _cart_t < CART_STEP_IN:
		# Stepping in to it, the cart waiting.
		cart.keys = Vector3.ZERO
		gap /= maxf((CART_STEP_IN - _cart_t) / delta, 1.0)
	else:
		if jump_now:
			_hop_into_cart()
			return
		if gap.length() > CART_SLIP:
			_leave_cart()
			return
		cart.keys = keys_way()
	# His hind legs run as fast as it goes (raccoon_model.gd GAITS `cart_push`).
	model.speed = cart.speed()
	velocity.x = gap.x / delta
	velocity.z = gap.z / delta
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravity * delta
	var to: Vector3 = cart.global_position - global_position
	if Vector2(to.x, to.z).length() > 0.05:
		rotation.y = atan2(-to.x, -to.z)
	move_and_slide()
	_speed = cart.speed()
	_carry()


## F while pushing it: a hop into its basket, to where it'll be (it rolls on meanwhile), facing the way it's going.
func _hop_into_cart() -> void:
	cart.ride(1 if cart.end < 0 else -1)
	_hop(global_transform, cart.seat_after(CART_IN_TIME), CART_IN_TIME, CART_IN_ARC, _end_cart_in)


## In it: riding, his collider off (its own carries him), on its seat.
func _end_cart_in() -> void:
	if not is_instance_valid(cart):
		cart = null
		_shape.disabled = false
		return
	riding = true
	_shape.disabled = true
	global_transform = cart.seat()


## F riding it: a hop out to its side (his right, or his left if that's walled), facing as he was; it rolls on empty.
func _hop_out_of_cart() -> void:
	var c := cart
	var seat: Transform3D = c.seat()
	var right := seat.basis.x
	right.y = 0.0
	right = right.normalized()
	var to := seat.origin + right * CART_OUT
	var space := get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(seat.origin + Vector3.UP * 0.1, to + Vector3.UP * 0.1,
		1 | WATER_LAYER, [get_rid(), c.get_rid()])
	if not space.intersect_ray(ray).is_empty():
		to = seat.origin - right * CART_OUT
	to.y = 0.0
	var ahead := -seat.basis.z
	ahead.y = 0.0
	var facing := Basis(Vector3.UP, atan2(-ahead.x, -ahead.z))
	cart = null
	riding = false
	c.release()
	_cart_left = c
	_hop(Transform3D(facing, seat.origin), Transform3D(facing, to), CART_OUT_TIME, CART_OUT_ARC, _end_cart_out)


func _end_cart_out() -> void:
	_shape.disabled = false
	_drop_cart_exception()


## Since 17 Dec 2026: standing still on the spot for a `gesture`, stopped dead, his model playing it.
func _gesture_process(delta: float) -> void:
	velocity = Vector3.ZERO
	_speed = 0.0
	_yaw_rate = 0.0
	sneaking = false
	model.speed = 0.0
	model.walk_amount = 0.0
	model.turn = 0.0
	model.crouch = move_toward(model.crouch, 0.0, delta * 5.0)


## The way the move keys point, on the ground, turned by the camera as his walking turns them (zero while they're held).
## Since 17 Dec 2026, for what asks which way he's going in (culvert.gd).
func keys_way() -> Vector3:
	var input := _move_input()
	var dir := Vector3(input.x, 0.0, input.y)
	if camera:
		dir = dir.rotated(Vector3.UP, camera.global_rotation.y)
	return dir


## Since 17 Dec 2026 (Level 2's culvert, C10; culvert.gd decides when): through it on his own, out of sight and the keys
## held (`crawling`, `input_locked`), along `way`, each piece of it taking its time in `times` (s), rounded to whole
## physics ticks. Flat hops one after the other (`_hop`), his collider off, so nothing stops him on the way and no car
## hits him (highway.gd skips him while he hops). He isn't drawn meanwhile, nor what he holds: the beanie on his head
## goes with him. He lets go of what he's dragging, and comes out facing the way of the last piece.
func crawl(way: PackedVector3Array, times: PackedFloat32Array) -> void:
	if crawling or way.is_empty() or way.size() != times.size() or is_hopping() or resting or climbing or rolling \
			or knocked:
		return
	if hiding_in:
		_stop_hiding()
	let_go()
	crawling = true
	_crawl_way = way
	_crawl_times = times
	_crawl_i = 0
	_crawl_shown = model.visible
	model.visible = false
	if held:
		held.visible = false
	_crawl_leg()


## The crawl's next piece, or its end. A piece that goes nowhere is a wait there, facing as he was.
func _crawl_leg() -> void:
	if _crawl_i >= _crawl_way.size():
		_end_crawl()
		return
	var to := _crawl_way[_crawl_i]
	var way := Vector3(to.x - global_position.x, 0.0, to.z - global_position.z)
	var facing := Basis(Vector3.UP, atan2(-way.x, -way.z)) if way.length() > 0.01 else global_basis
	var ticks := maxi(1, roundi(_crawl_times[_crawl_i] * Engine.physics_ticks_per_second))
	_crawl_i += 1
	# Half a tick short, so it ends on its last tick, not one after.
	_hop(global_transform, Transform3D(facing, to), (ticks - 0.5) / Engine.physics_ticks_per_second, 0.0, _crawl_leg)


## Out at the crawl's end: solid, drawn and his keys again.
func _end_crawl() -> void:
	crawling = false
	_shape.disabled = false
	model.visible = _crawl_shown
	if held:
		held.visible = true


## Into a hiding spot with `dive` on (hide_spot.gd calls it as he walks in): a little hop
## to its middle, and he's gone into it.
func dive_into(spot: Node3D) -> void:
	if hiding_in or _diving or _dive_wait > 0.0 or _hop_t >= 0.0 or resting or climbing:
		return
	_diving = true
	_hop(global_transform, Transform3D(global_basis, spot.global_position + Vector3(0, 0.02, 0)), DIVE_TIME,
		DIVE_HEIGHT, _hidden_in.bind(spot))


func _hidden_in(spot: Node3D) -> void:
	# In it before his collider's back on, since turning it on tells the spot he's come
	# in again (dive_into), and he's there already.
	hiding_in = spot
	_diving = false
	_shape.disabled = false
	_shown_before = model.visible
	model.visible = false
	if held:
		held.visible = false
	spot.call("dived", true)


## In the hiding spot: still, out of sight, until a move key hops him out that way.
func _hide_process(_delta: float) -> void:
	velocity = Vector3.ZERO
	_speed = 0.0
	model.speed = 0.0
	model.walk_amount = 0.0
	model.turn = 0.0
	sneaking = Input.is_action_pressed("sneak") and not input_locked
	var input := _move_input()
	if input.length() > 0.3 and can("leave_cover"):
		var dir := Vector3(input.x, 0.0, input.y)
		if camera:
			dir = dir.rotated(Vector3.UP, camera.global_rotation.y)
		hop_out(dir.normalized())


## Out of the hiding spot he's in: a hop `out` metres from its middle along `dir` (level), landing
## facing that way. A move key hops him out DIVE_OUT; since 23 Nov 2026 E bursts him out of the
## keeper's box a shorter way, at whoever's by it (camp_box.gd).
func hop_out(dir: Vector3, out := DIVE_OUT) -> void:
	if hiding_in == null or _hop_t >= 0.0:
		return
	var spot := hiding_in
	_stop_hiding()
	_dive_wait = DIVE_AGAIN
	_hop(global_transform, Transform3D(Basis(Vector3.UP, atan2(-dir.x, -dir.z)),
		spot.global_position + dir * out + Vector3(0, 0.02, 0)), DIVE_TIME, DIVE_HEIGHT, _end_startle)


## Out of the hiding spot where he is: seen again, with whatever he carries.
func _stop_hiding() -> void:
	var spot := hiding_in
	hiding_in = null
	model.visible = _shown_before
	if held:
		held.visible = true
	spot.call("dived", false)


func _hop(from: Transform3D, to: Transform3D, time := 0.8, height := 0.9, done := Callable()) -> void:
	# Tidied into pure turns: one whose axes have drifted a hair apart in length is no
	# rotation to Basis.slerp (_hop_process), which then fails and logs an error on every
	# frame of the hop, as it did 116 and 120 times in the author's plays on 26 Oct 2026.
	_hop_from = from.orthonormalized()
	_hop_to = to.orthonormalized()
	_hop_t = 0.0
	_hop_time = time
	_hop_height = height
	_hop_done = done
	_tree_hop = false
	_shape.disabled = true
	velocity = Vector3.ZERO
	_speed = 0.0
	_yaw_rate = 0.0
	if jumping or _land_tick >= 0:
		_end_jump()


func _hop_process(delta: float) -> void:
	model.speed = 0.0
	model.walk_amount = 0.0
	model.turn = 0.0
	model.crouch = move_toward(model.crouch, 0.0, delta * 5.0)
	_hop_t = minf(_hop_t + delta / _hop_time, 1.0)
	if resting and not _waking and (1.0 - _hop_t) * _hop_time <= RaccoonModel.RIGGED_BLEND:
		model.sleep = move_toward(model.sleep, 1.0, delta * DOZE_RATE)
	var pos := _hop_from.origin.lerp(_hop_to.origin, _hop_t) + Vector3.UP * sin(PI * _hop_t) * _hop_height
	global_transform = Transform3D(_hop_from.basis.slerp(_hop_to.basis, minf(_hop_t * 1.5, 1.0)), pos)
	# Since 17 Dec 2026, bowled back by a car (`knock_back`): heels over head as he flies, whole turns by the landing.
	if knocked:
		model.tumble_was = model.tumble
		model.tumble = _knock_sign * _knock_turns * TAU * _hop_t
	_carry()
	if _hop_t >= 1.0:
		_hop_t = -1.0
		if _hop_done.is_valid():
			_hop_done.call()


func _rest_process(delta: float) -> void:
	model.speed = 0.0
	model.walk_amount = 0.0
	model.turn = 0.0
	if not _waking:
		model.sleep = move_toward(model.sleep, 1.0, delta * DOZE_RATE)
		# A move key wakes him, and since 21 Nov 2026 so does F (CHANGE-BRIEF.md's revision):
		# into the same leap out.
		var wake_key := _move_input().length_squared() > 0.1 or (Input.is_action_pressed("jump") and not input_locked)
		_waking = not keep_asleep and model.sleep >= 1.0 and wake_key
		if _waking:
			_leave_t = 0.0
		return
	_leave_process(delta)


## Getting out of the hollow, as one movement: he wakes, uncurls and turns to the
## opening as he steps up to it, crouches, leaps out and falls in an arc to `exit`,
## lands front paws first and soaks it up, then he's the player's again.
func _leave_process(delta: float) -> void:
	_leave_t += delta
	var exit := _rest_exit
	var out := exit.origin - _rest_spot.origin
	out.y = 0.0
	out = out.normalized()
	var takeoff := _rest_spot.origin + out * LEAVE_STEP
	var t := _leave_t
	if t < LEAVE_WAKE:
		var f := t / LEAVE_WAKE
		var e := smoothstep(0.0, 1.0, f)
		model.sleep = 1.0 - f
		model.leap = lerpf(0.8, 0.88, f)
		global_transform = Transform3D(_rest_spot.basis.slerp(exit.basis, e), _rest_spot.origin.lerp(takeoff, e))
		return
	model.sleep = 0.0
	t -= LEAVE_WAKE
	if t < LEAVE_CROUCH:
		var f := t / LEAVE_CROUCH
		model.leap = lerpf(0.88, 0.95, f)
		model.squash = 0.6 * smoothstep(0.0, 1.0, f)
		global_transform = Transform3D(exit.basis, takeoff)
		return
	t -= LEAVE_CROUCH
	if t < LEAVE_FLIGHT:
		var f := t / LEAVE_FLIGHT
		model.leap = _keyed(LEAP_AIR, f)
		model.squash = 0.6 * (1.0 - smoothstep(0.0, 0.12, f))
		var arc := _leap_arc(takeoff, exit.origin, t)
		global_transform = _pitched(Transform3D(exit.basis, arc[0]), arc[1])
		return
	t -= LEAVE_FLIGHT
	# Landed: he slides to a stop as he levels out and his hind legs come in.
	var ground_speed := Vector2(exit.origin.x - takeoff.x, exit.origin.z - takeoff.z).length() / LEAVE_FLIGHT
	var f := minf(t / LEAVE_LAND, 1.0)
	var pos := exit.origin + out * ground_speed * LEAVE_LAND * (f - f * f * 0.5)
	var pitch: float = _leap_arc(takeoff, exit.origin, LEAVE_FLIGHT)[1]
	model.leap = lerpf(1.5, 1.78, f)
	model.squash = 0.8 * sin(PI * sqrt(f))
	global_transform = _pitched(Transform3D(exit.basis, pos), pitch * (1.0 - smoothstep(0.0, 0.6, f)))
	if f >= 1.0:
		_leave_t = -1.0
		model.leap = -1.0
		model.squash = 0.0
		_end_rest()


## Where he is `t` seconds into the leap from `from` to `to`, and how far he's
## tipped (radians, nose up), as [position, pitch]. He falls under a gravity that
## takes him LEAVE_RISE above `from` and lands him on `to` after LEAVE_FLIGHT; he
## tips into the way he's moving, easing in as he leaves.
func _leap_arc(from: Vector3, to: Vector3, t: float) -> Array:
	var drop := from.y - to.y
	var g := pow((sqrt(2.0 * LEAVE_RISE) + sqrt(2.0 * (LEAVE_RISE + drop))) / LEAVE_FLIGHT, 2.0)
	var rise_speed := sqrt(2.0 * g * LEAVE_RISE)
	var pos := from.lerp(to, t / LEAVE_FLIGHT)
	pos.y = from.y + rise_speed * t - 0.5 * g * t * t
	var ground_speed := Vector2(to.x - from.x, to.z - from.z).length() / LEAVE_FLIGHT
	var pitch := clampf(atan2(rise_speed - g * t, ground_speed) * 0.4, -0.5, 0.35)
	return [pos, pitch * smoothstep(0.0, 0.15, t / LEAVE_FLIGHT)]


## `xf` tipped nose up by `pitch` (radians) on his hind paws, or nose down on his
## front ones, so the paws he's tipping on stay put.
func _pitched(xf: Transform3D, pitch: float) -> Transform3D:
	var pivot := Vector3(0, 0, PAW_REACH * size * (1.0 if pitch > 0.0 else -1.0))
	var tip := Transform3D(Basis(Vector3.RIGHT, pitch), Vector3.ZERO)
	return xf * Transform3D(Basis(), pivot) * tip * Transform3D(Basis(), -pivot)


## The value at `f` along a list of [f, value] keys, straight between them.
func _keyed(keys: Array, f: float) -> float:
	for i in range(1, keys.size()):
		if f <= keys[i][0]:
			return lerpf(keys[i - 1][1], keys[i][1], inverse_lerp(keys[i - 1][0], keys[i][0], f))
	return keys[-1][1]


func _end_rest() -> void:
	resting = false
	_waking = false
	_shape.disabled = false


# --- Climbing ------------------------------------------------------------------

## The trunk he's pressed against and pushing toward, or {} if there isn't one.
func _trunk_ahead(dir: Vector3) -> Dictionary:
	if dir.length_squared() < 0.25:
		return {}
	for tree: Dictionary in trees:
		var to_trunk: Vector3 = tree.base - global_position
		to_trunk.y = 0.0
		if to_trunk.length() - tree.clear < 0.45 * size and dir.normalized().dot(to_trunk.normalized()) > 0.6:
			return tree
	return {}


func _start_climb(tree: Dictionary) -> void:
	_climb_push = 0.0
	_tree = tree
	var from_trunk: Vector3 = global_position - tree.base
	_climb_angle = atan2(from_trunk.x, from_trunk.z)
	_climb_along = _climb_bottom()
	_climb_side = 0.0
	climbing = true
	_hop(global_transform, _climb_transform(), 0.25, 0.15)


## Up and down climbs; left and right go round the trunk. At the bottom he hops
## off, and at the top of the home pine he climbs into the hollow.
func _climb_process(delta: float) -> void:
	var input := _move_input()
	sneaking = Input.is_action_pressed("sneak")
	var speed := climb_speed
	if sneaking:
		speed *= 0.5
	elif Input.is_action_pressed("run"):
		speed *= 1.6
	# The way round chosen when the key went down sticks while it's held, so he
	# keeps going the same way past the side of the trunk.
	if absf(input.x) < 0.1:
		_climb_side = 0.0
	elif _climb_side == 0.0:
		var tangent := Vector3(cos(_climb_angle), 0.0, -sin(_climb_angle))
		_climb_side = -1.0 if camera and tangent.dot(camera.global_basis.x) < 0.0 else 1.0
	var up_speed := -input.y * speed
	var round_speed := input.x * _climb_side * speed * 0.7

	var top := _climb_top()
	if _climb_along >= top - 0.02 and _tree.has("limb") and _toward_limb(input):
		_onto_limb()
		return
	if _climb_along >= top and up_speed > 0.0 and _tree.has("rest_spot"):
		rest(_tree.rest_spot, _tree.rest_exit)
		return
	if _climb_along <= _climb_bottom() and up_speed < 0.0:
		_climb_off()
		return
	var reach := _climb_radius() + 0.3 * size
	var before := Vector2(_climb_along, _climb_angle * reach)
	_climb_along = clampf(_climb_along + up_speed * delta, _climb_bottom(), top)
	_climb_angle = wrapf(_climb_angle + round_speed * delta / reach, -PI, PI)
	global_transform = _climb_transform()
	_carry()

	var moved := Vector2(_climb_along, _climb_angle * reach) - before
	moved.y = wrapf(moved.y, -PI * reach, PI * reach)
	var climbed := moved.length() / maxf(delta, 0.0001)
	climb_moving = climbed > 0.05
	model.speed = climbed
	model.walk_amount = clampf(climbed / walk_speed, 0.0, 1.0)
	model.walk_phase += climbed * delta * 7.0 / size
	model.crouch = move_toward(model.crouch, 1.0 if sneaking else 0.0, delta * 5.0)
	# Going round, he bends toward where he's going.
	_turn = lerpf(_turn, clampf(-round_speed / climb_speed, -1.0, 1.0) * 0.6, 1.0 - exp(-8.0 * delta))
	model.turn = _turn


## Hops down from the trunk onto the ground behind him.
func _climb_off() -> void:
	_hop(global_transform, _ground_spot(_climb_angle), 0.3 + 0.12 * _climb_along, 0.15, _end_climb)
	_show_tree_hop()


## A hop off a tree is shown with the jump's clips: `jump` from frame 0, its push-off, as
## a jump's, until he's down, then `jump_land` (_end_climb). Presentation only: the hop's
## timing, path and input are as before, it isn't `jumping`, and there's no `landed`.
func _show_tree_hop() -> void:
	_tree_hop = true
	model.jump_id += 1


## Where F would hop him up to (HOP_UP_*), or null: on the line nearest his facing with a ledge of a "hop_up"
## body within reach, HOP_UP_IN past its edge, where he has room to stand.
func _hop_up_spot() -> Variant:
	var forward := -global_basis.z
	forward.y = 0.0
	if forward.length_squared() < 1e-6:
		return null
	forward = forward.normalized()
	var across := Vector3(-forward.z, 0.0, forward.x)
	var space := get_world_3d().direct_space_state
	var feet := global_position.y
	for side: float in HOP_UP_SIDE:
		var d := HOP_UP_STEP
		while d <= HOP_UP_REACH + 0.001:
			var at := global_position + across * side + forward * d
			d += HOP_UP_STEP
			var hit := _ground_under(space, at, feet)
			if hit.is_empty():
				continue
			var rise: float = hit.position.y - feet
			if rise < HOP_UP_HIGH.x:
				# The ledge's own step (the table's bench): he jumps onto that first, so not on this line.
				if rise > HOP_UP_STEP_UP and (hit.collider as Node).is_in_group("hop_up"):
					break
				# The ground, or a step of something else: look on.
				continue
			if rise > HOP_UP_HIGH.y or hit.normal.y < 0.8 or not (hit.collider as Node).is_in_group("hop_up"):
				# Too high, a wall, or not a ledge to hop up onto: not on this line.
				break
			var land: Vector3 = hit.position
			var further := _ground_under(space, at + forward * HOP_UP_IN, feet)
			if not further.is_empty() and absf(further.position.y - land.y) < 0.02:
				land = further.position
			var there := Transform3D(global_basis, land + Vector3(0, 0.02, 0))
			if _room_at(space, there):
				return there
			break
	return null


## What's under `at` (a point ahead), from well above his head down to his feet.
func _ground_under(space: PhysicsDirectSpaceState3D, at: Vector3, feet: float) -> Dictionary:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(at.x, feet + 1.2, at.z), Vector3(at.x, feet + 0.05, at.z), 1,
		[get_rid()])
	return space.intersect_ray(ray)


## True if he'd fit standing at `there`, touching nothing but what's under his feet.
func _room_at(space: PhysicsDirectSpaceState3D, there: Transform3D) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _shape.shape
	query.transform = Transform3D(there.basis, there.origin + Vector3(0, 0.05, 0)) * _shape.transform
	query.collision_mask = 1
	query.exclude = [get_rid()]
	return space.intersect_shape(query, 1).is_empty()


## Up after a hop-up (HOP_UP_*): solid again, and down as from a jump, with its landing and `landed`.
func _end_hop_up() -> void:
	_shape.disabled = false
	_tree_hop = false
	_land_tick = 0
	_land_hard = 0.5
	_land_pitch = 0.0
	landed.emit()


func _end_climb() -> void:
	climbing = false
	_shape.disabled = false
	if _tree_hop:
		# Down: the landing's LAND_TIME, shown as for a jump, with no squash or tip.
		_tree_hop = false
		_land_tick = 0
		_land_hard = 0.0
		_land_pitch = 0.0


## Low enough that his tail just reaches the ground.
func _climb_bottom() -> float:
	return 0.75 * size


## High enough that his head is among the branches.
func _climb_top() -> float:
	return maxf(_tree.base.distance_to(_tree.top) - 0.12 * size, _climb_bottom())


func _climb_radius() -> float:
	var t := clampf(_climb_along / _tree.base.distance_to(_tree.top), 0.0, 1.0)
	return lerpf(_tree.r0, _tree.r1, t)


## Where he clings at the current height and angle: feet on the bark, facing up the trunk.
func _climb_transform() -> Transform3D:
	var base: Vector3 = _tree.base
	var axis: Vector3 = (_tree.top - base).normalized()
	var out := Vector3(sin(_climb_angle), 0.0, cos(_climb_angle))
	out = (out - axis * out.dot(axis)).normalized()
	return Transform3D(Basis(axis.cross(out), out, -axis), base + axis * _climb_along + out * _climb_radius())


## A spot on the ground beside the trunk at `angle`, facing away from it and clear
## of its collider.
func _ground_spot(angle: float) -> Transform3D:
	var out := Vector3(sin(angle), 0.0, cos(angle))
	return Transform3D(Basis.looking_at(out), _tree.base + out * (_tree.clear + 0.5 * size))


# --- Out on a limb (10 Nov 2026) --------------------------------------------------

## The tree he's climbing (one of `trees`), or {} when he isn't.
func climbing_tree() -> Dictionary:
	return _tree if climbing else {}


## How far the limb he's on is giving under him (radians at its root), for the tree to
## bend to; 0 off a limb.
func limb_bend() -> float:
	return _limb_bend if on_limb else 0.0


## How far out along the limb he is (metres from the trunk's middle), or -1 off one.
func limb_along() -> float:
	return _limb_along if on_limb else -1.0


## The move keys `input` as a direction on the ground, the way the camera faces.
func _input_dir(input: Vector2) -> Vector3:
	var dir := Vector3(input.x, 0.0, input.y)
	if camera:
		dir = dir.rotated(Vector3.UP, camera.global_rotation.y)
	return dir


## The way the limb runs out from the trunk, level.
func _limb_out() -> Vector3:
	var limb: Dictionary = _tree.limb
	var out: Vector3 = (limb.to - limb.from) * Vector3(1, 0, 1)
	return out.normalized()


## True if `input` points out along the limb of the tree he's on.
func _toward_limb(input: Vector2) -> bool:
	if input.length_squared() < 0.25:
		return false
	return _input_dir(input).normalized().dot(_limb_out()) > LIMB_STEP


## The nearest and furthest he can be along the limb: just clear of the trunk, and short
## of its tip.
func _limb_start() -> float:
	return float(_tree.r1) + 0.1 * size


func _limb_end() -> float:
	var limb: Dictionary = _tree.limb
	return limb.from.distance_to(limb.to) - 0.2 * size


## A point on top of the limb `along` metres out, as far as it's giving now: it turns
## down about its root (camp_bear_bag.gd bends its limb the same way).
func _limb_point(along: float) -> Vector3:
	var limb: Dictionary = _tree.limb
	var run: Vector3 = (limb.to - limb.from).normalized()
	var side := run.cross(Vector3.UP).normalized()
	return limb.from + run.rotated(side, -_limb_bend) * along + Vector3.UP * float(limb.r)


func _limb_transform() -> Transform3D:
	return Transform3D(Basis.looking_at(_limb_out() * _limb_facing), _limb_point(_limb_along))


## From the top of the trunk onto its limb, with a little hop.
func _onto_limb() -> void:
	on_limb = true
	_limb_along = _limb_start()
	_limb_facing = 1.0
	_limb_bend = 0.0
	_hop(global_transform, _limb_transform(), 0.25, 0.12)


## Out on the limb: the move keys walk him along it, the way they point along it; back at
## the trunk, he's on it again, at the top on the limb's side.
func _limb_process(delta: float) -> void:
	var input := _move_input()
	sneaking = Input.is_action_pressed("sneak")
	var speed := climb_speed * LIMB_SPEED
	if sneaking:
		speed *= 0.5
	elif Input.is_action_pressed("run"):
		speed *= 1.6
	var along_speed := _input_dir(input).dot(_limb_out()) * speed
	if absf(along_speed) > 0.05:
		_limb_facing = signf(along_speed)
	if _limb_along <= _limb_start() + 0.001 and along_speed < -0.05:
		on_limb = false
		_limb_bend = 0.0
		var out := _limb_out()
		_climb_angle = atan2(out.x, out.z)
		_climb_along = _climb_top()
		_hop(global_transform, _climb_transform(), 0.2, 0.08)
		return
	var before := _limb_along
	_limb_along = clampf(_limb_along + along_speed * delta, _limb_start(), _limb_end())
	var moved := absf(_limb_along - before) / maxf(delta, 0.0001)
	climb_moving = moved > 0.05
	var limb: Dictionary = _tree.limb
	var give: float = float(limb.get("bend", 0.0)) * clampf(_limb_along / limb.from.distance_to(limb.to), 0.0, 1.0)
	if climb_moving:
		give *= 1.0 + LIMB_BOB * sin(model.walk_phase * 2.0)
	_limb_bend = lerpf(_limb_bend, give, 1.0 - exp(-LIMB_GIVE * delta))
	global_transform = _limb_transform()
	_carry()
	model.speed = moved
	model.walk_amount = clampf(moved / walk_speed, 0.0, 1.0)
	model.walk_phase += moved * delta * 7.0 / size
	model.crouch = move_toward(model.crouch, 1.0 if sneaking else 0.0, delta * 5.0)
	model.turn = 0.0


## Off the limb: a drop to the ground under him, or a little further on if that's taken.
func _limb_off() -> void:
	var facing := Basis.looking_at(_limb_out() * _limb_facing)
	var below := Vector3(global_position.x, float(_tree.base.y), global_position.z)
	var space := get_world_3d().direct_space_state
	var probe := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.25
	probe.shape = ball
	probe.exclude = [get_rid()]
	var land := below
	for far: float in [0.0, 0.4, 0.8]:
		land = below - facing.z * far
		probe.transform = Transform3D(Basis(), land + Vector3.UP * 0.3)
		if space.intersect_shape(probe, 1).is_empty():
			break
	_hop(global_transform, Transform3D(facing, land), LIMB_DROP_TIME, LIMB_DROP_HEIGHT, _end_limb)
	_show_tree_hop()


func _end_limb() -> void:
	on_limb = false
	_limb_bend = 0.0
	_end_climb()


# --- Grabbing and chittering -----------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if resting or _hop_t >= 0.0 or input_locked or hiding_in:
		return
	# Since 20 Dec 2026, pushing or riding the shopping cart, E and F are its (_cart_process); he can still chitter.
	if cart and not event.is_action_pressed("chitter"):
		return
	# Dragging something (`grip`): E or F lets go of it.
	if gripping and (event.is_action_pressed("grab") or event.is_action_pressed("jump")):
		let_go()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("grab"):
		if snack or not can("grab"):
			return
		if held:
			_drop()
		elif climbing and on_limb:
			_limb_off()
		elif climbing:
			_climb_off()
		else:
			_grab()
	elif event.is_action_pressed("chitter"):
		if can("laugh"):
			chitter()
	elif event.is_action_pressed("jump") and can("jump"):
		# Up a tree, a jump hops him off, as E does.
		if climbing and on_limb:
			_limb_off()
		elif climbing:
			_climb_off()
		else:
			jump()


## Shoves rigid bodies we walk into; pushing high up lets tall things topple.
func _push_bodies(delta: float) -> void:
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		var body := hit.get_collider() as RigidBody3D
		if body == null or body == held:
			continue
		var push := -hit.get_normal()
		push.y = 0.0
		var impulse := push.normalized() * _push_speed * delta * 1.5 * minf(body.mass, 2.0)
		body.apply_impulse(impulse, hit.get_position() - body.global_position + Vector3.UP * 0.2)


## Where `body` sits in his mouth, from the mouth (its `hold_offset` and `hold_rotation`).
static func _hold(body: Node3D) -> Transform3D:
	var offset: Vector3 = body.get_meta("hold_offset", Vector3.ZERO)
	var rot: Vector3 = body.get_meta("hold_rotation", Vector3.ZERO)
	return Transform3D(Basis.from_euler(rot), offset)


func _carry() -> void:
	if held == null:
		return
	var hold := model.mouth.global_transform * _hold(held)
	# Just picked up: from where it lay to his jaws as his mouth gets down to it, and never lower than
	# it lay, as his mouth comes down round it.
	if _grab_t >= 0.0:
		hold = _grab_from.interpolate_with(hold, smoothstep(GRAB_PULL, GRAB_BITE, _grab_t))
		hold.origin.y = maxf(hold.origin.y, _grab_from.origin.y)
	held.global_transform = hold


## The grab's and the drop's motion, once a physics tick (GRAB_*, DROP_*): how far he reaches and
## where for, and his chin's toss, for the model (raccoon_grab.gd), which draws them between ticks.
func _reach_process(delta: float) -> void:
	model.reach_was = model.reach
	model.reach_toss_was = model.reach_toss
	var reach := 0.0
	var toss := 0.0
	if _grab_t >= 0.0:
		var t := _grab_t
		reach = smoothstep(0.0, GRAB_REACH, t) if t < GRAB_BITE else 1.0 - smoothstep(GRAB_BITE, GRAB_BITE + GRAB_LIFT, t)
		var toss_from := GRAB_BITE + GRAB_LIFT * 0.5
		toss = sin(PI * clampf((t - toss_from) / GRAB_TOSS, 0.0, 1.0))
		model.reach_at = _grab_at
		if t < GRAB_BITE and t + delta >= GRAB_BITE and held:
			took.emit(held)
		_grab_t += delta
		if _grab_t > toss_from + GRAB_TOSS:
			_grab_t = -1.0
	elif _drop_t >= 0.0:
		var t := _drop_t
		var nod := smoothstep(0.0, DROP_DOWN, t) * (1.0 - smoothstep(DROP_DOWN, DROP_NOD, t))
		# Let go of mid-reach: that reach eases out; otherwise, a nod toward the ground ahead.
		if _drop_reach > 0.0:
			reach = _drop_reach * (1.0 - smoothstep(0.0, DROP_NOD, t))
		else:
			reach = DROP_DEPTH * nod
			model.reach_at = global_transform * (DROP_AT * size)
		_drop_t += delta
		if _drop_t > DROP_NOD:
			_drop_t = -1.0
	elif _toss_t >= 0.0:
		# A snack just come into his mouth (`take_snack`): only the toss, as his head comes up.
		toss = sin(PI * clampf((_toss_t - SNACK_TOSS_AFTER) / GRAB_TOSS, 0.0, 1.0))
		_toss_t += delta
		if _toss_t > SNACK_TOSS_AFTER + GRAB_TOSS:
			_toss_t = -1.0
	model.reach = reach
	model.reach_toss = toss


## Since 7 Dec 2026, `only` (sent for it, `fetch`): that, wherever it is.
func _grab(only: RigidBody3D = null) -> void:
	var mouth := model.mouth.global_position
	var best: RigidBody3D = only
	var best_dist := grab_range
	for node in ([] if only else get_tree().get_nodes_in_group("grabbable")):
		var body := node as RigidBody3D
		if absf(body.global_position.y - mouth.y) > 0.9:
			continue
		# Since 27 Nov 2026 (camp_trip.gd, the rope coil on its barrel): something kept up high is his only once he's
		# up there too, his feet no more than its `grab_above` (m) under it.
		if body.has_meta("grab_above") and global_position.y < body.global_position.y - float(body.get_meta("grab_above")):
			continue
		var reach: float = body.get_meta("grab_radius", 0.1)
		var flat := Vector2(body.global_position.x - mouth.x, body.global_position.z - mouth.z)
		var d := flat.length() - reach
		if d < best_dist:
			best_dist = d
			best = body
	if best == null:
		return
	held = best
	held.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	held.freeze = true
	# A carried kinematic body would shove everything with infinite force, so it
	# stops colliding until it's dropped.
	held.set_meta("layers", Vector2i(held.collision_layer, held.collision_mask))
	held.collision_layer = 0
	held.collision_mask = 0
	# Since 26 Nov 2026: he reaches down for it (GRAB_*), and it comes up into his jaws, unless it's
	# already at his mouth. Where his mouth goes is where it'd be with the thing in it as it lies, but
	# never into the ground.
	_grab_from = held.global_transform
	_drop_t = -1.0
	_grab_t = -1.0
	var hold := _hold(held)
	if _grab_from.origin.distance_to((model.mouth.global_transform * hold).origin) > GRAB_AT_MOUTH:
		_grab_t = 0.0
		_grab_at = (_grab_from * hold.affine_inverse()).origin
		_grab_at.y = maxf(_grab_at.y, global_position.y + GRAB_FLOOR)
	_carry()
	held.reset_physics_interpolation()
	if _grab_t < 0.0:
		took.emit(held)


func _drop() -> void:
	var body := held
	held = null
	# Since 26 Nov 2026: a nod as it leaves his mouth, or, let go of mid-reach, that reach easing out.
	_drop_reach = model.reach if _grab_t >= 0.0 else 0.0
	_grab_t = -1.0
	_drop_t = 0.0
	var layers: Vector2i = body.get_meta("layers")
	body.collision_layer = layers.x
	body.collision_mask = layers.y
	body.freeze = false
	# Toss it forward, or away from the trunk while climbing.
	var toss := global_basis.y if climbing else -global_basis.z
	body.linear_velocity = velocity + Vector3.UP * 0.4 + toss * 0.6
	# Ignore it briefly so it doesn't pop off our nose.
	add_collision_exception_with(body)
	get_tree().create_timer(0.4).timeout.connect(func(): remove_collision_exception_with(body))


## Lets go of what he holds, as E does (since 8 Dec 2026: E tapped at food he holds and could eat, camp_food.gd).
func drop() -> void:
	if held:
		_drop()


## Hands what he holds over, quietly: out of his `held`, with no toss or nod, as it was in his jaws (since 8 Dec 2026:
## food he starts to eat, which camp_food.gd places from then on as his `snack`). Returns it.
func hand_over() -> RigidBody3D:
	var body := held
	held = null
	_grab_t = -1.0
	_drop_t = -1.0
	_drop_reach = 0.0
	return body


## Plays the laugh. Pressing again while it plays restarts it rather than
## stacking a second copy.
func chitter() -> void:
	model.chitter_time = 0.45
	chittered.emit()
	if _voice.stream:
		_voice.play()
		sound_started.emit("SFX-CHITTER")

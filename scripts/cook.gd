extends "res://scripts/town_person.gd"
## The diner's cook (since 17 Dec 2026; CHANGE-BRIEF.md, "what phase 3 of the city builds, its first piece, the cook and
## the dumpster"; Level 2's rules: "The low-poly man's rig in an apron and paper hat: lift, carry, toss, bend, shoo...
## shoos him, takes things back"). Inside the diner between his trash runs, out of sight. His run (the canvas's "every
## 50–70 s"), from the back door to his spot outside the dumpster's screen (SPOT), where he reaches over it:
##   1. out with a bag (`carry`), and tosses it in (`toss`);
##   2. back in for the next (FETCH inside), out with it, and tosses it in: in the dumpster then, it lands on him
##      (diner.gd `bag_lands`);
##   3. and back in. The next run comes RUN_EVERY after this one started; the first FIRST_RUN into Level 2.
## Since 18 Dec 2026 (CHANGE-BRIEF.md, "the dumpster open by default") its lid's always up: till then he propped it for
## his run (the canvas's "props the lid up for 12 s"), waited at his spot, and slammed it at its end.
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "what phase 3 of the city builds, the cook's coffee break and the donut"; the
## canvas's task 3: "Every other run, the cook sits on his bucket for 20-30 s, facing the lane. A noise 5 m off sends him
## to look for 8 s." The author's choices: "First run, then every other", "In his hand", "At least 5 m off", "New clip,
## sat on the bucket"): runs 1, 3, 5... end with his coffee break:
##   4. in by the back door for his coffee (BREAK_FETCH), out with his mug in his left hand and a donut in his right;
##   5. sat on his bucket by the back door (diner.gd BUCKET), facing the lane, in his `coffee`, for BREAK_TIME;
##   6. back in with them.
## Sat there, a noise at least LURE_FROM off him, and no further than LURE_FAR, sends him to look: he sets the donut down
## (diner.gd `put_donut`), walks to within LURE_STOP of the noise, looks about for LURE_LOOK, and comes back. A nearer one
## he turns to on his bucket. Back, he picks the donut up and sits again; gone (task 3, taken by the raccoon), he
## scratches his head at where it was (`confused`, MISSING_LOOK), and the break's over. Going after him from his bucket,
## he sets the donut down first.
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "the donut on a crate at his side, taken with his own grab"): he sets it down on a
## napkin on the little crate at his right hand (diner.gd SIDE_CRATE), not on the bucket he sits on, and picks it back
## up from there, easing it into his hand over GRIP_TIME.
## Off his run (after him, looking at a noise, taking something back: town_person.gd), the run waits, and he picks it up
## where he left it. What he takes back he carries in, through the back door. The bags in his hand
## and in the air, his mug, and the donut in his hand are placed only here.

const Diner := preload("res://scripts/diner.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")
const CookWear := preload("res://scripts/cook_wear.gd")

enum Run { INSIDE, OUT, TOSS, IN, FETCH, OUT_AGAIN, TOSS_AGAIN, HOME, CARRY_IN,
	BREAK_IN, BREAK_FETCH, TO_BUCKET, SIT, LURED, BACK, MISSING, BREAK_HOME }

## The back door, and his spot outside the screen's east side, facing the dumpster over it.
const DOOR := Vector3(41.0, 0.0, -9.8)
const SPOT := Vector3(40.05, 0.0, -8.7)
## Since 18 Dec 2026 (CHANGE-BRIEF.md, "the customer's start, and the cook out of the side door"): the side door in the
## diner's back wall at its patio corner (diner_patio.gd draws it). Called out by the customer while he's inside, he comes
## out of it, and goes back in by it.
const SIDE_DOOR := Vector3(34.95, 0.0, -9.8)
## His runs: the first this long into Level 2 (Claude Code's), then one every so long from the last one's start (the
## canvas's); inside this long for the next bag.
const FIRST_RUN := 45.0
const RUN_EVERY := Vector2(50.0, 70.0)
const FETCH := 6.0
## His toss (the keeper's `toss`, camp_person.gd TOSS_LET_GO): when it leaves his hand (s, in the clip), played TOSS_RATE
## as fast (a busy cook); and how long a bag flies.
const TOSS_LET_GO := 17.0 / 25.0
const TOSS_RATE := 1.25
const BAG_FLY := 0.45
const BAG_ARC := 0.55
const BAG := Vector3(0.34, 0.42, 0.3)
const BAG_GREY := Color("2a2b2e")

## His coffee break (since 19 Dec 2026): inside this long for his coffee; sat on his bucket this long (the canvas's
## 20-30 s, drawn from its own numbers, seeded, so his runs' times are as they were); in again, at least this long before
## his next run.
const BREAK_FETCH := 3.0
const BREAK_TIME := Vector2(20.0, 30.0)
const BREAK_REST := 10.0
## Sat on his bucket: his root this far in front of its middle (animate_lowpoly_man.py SIT_BACK), and where he sees from
## (his head as his `coffee` has it).
const SIT_BACK := 0.39
const SEATED_EYES := Vector3(0, 1.12, -0.20)
## A noise this far off him at least, and no further, sends him to look (the canvas's 5 m; the furthest, Claude Code's: he
## doesn't leave his break for a racket across the town, and his own chitter carries 8 m); how near it he walks, the most
## his walk can take, and how long he looks about there (the canvas's 8 s).
const LURE_FROM := 5.0
const LURE_FAR := 10.0
const LURE_STOP := 1.3
const LURE_WALK := 12.0
const LURE_LOOK := 8.0
## Back to find the donut gone, how long he scratches his head.
const MISSING_LOOK := 3.0
## Turning on his bucket to a nearer noise: for this long (town_person.gd LOOK_FOR), at this rate (rad/s).
const SEAT_TURN := 4.0
## His mug: a diner mug, cream with a teal band (the neon cup's), in his left hand (mano_R's space: against his palm,
## animate_lowpoly_man.py coffee_points, upright as his hand rests in his lap, its middle level with his palm). The donut
## in his right (mano_L's space): held by its edge, its face along his fingers, so it faces ahead of him in his lap.
const MUG_R := 0.038
const MUG_HIGH := 0.09
const MUG_CREAM := Color("efe9dc")
const MUG_BAND := Color("4fb3a9")
const MUG_GRIP := Vector3(0.028, 0.086, -0.024)
const DONUT_GRIP := Vector3(-0.07, 0.10, 0.02)
## Picking the donut back up off the napkin: how long it takes to come into his hand.
const GRIP_TIME := 0.3

## Breaks held off (for the tests that measure the cook's runs as they were, as Highway.held_off).
static var breaks_held_off := false

var diner: Diner
var run := Run.INSIDE
## When his next run starts (s, on the physics tick).
var next_run := FIRST_RUN
## How many runs he's started, and bags tossed in (for the tests).
var runs := 0
var bags_in := 0

var _clock := 0.0
var _rng := RandomNumberGenerator.new()
var _let_go := false
var _bag: Node3D
var _flying: Node3D
var _fly_t := -1.0
var _fly_from := Vector3.ZERO
var _going_in: Node3D
## Called out by the customer (`called()`), till he's back: in by the door he came out of if he was inside, or where he
## was on his run if he wasn't. Walking back, he doesn't go after him again.
var answering := false
## The door he goes back in by: the side door after a call from inside, otherwise the back door.
var in_door := DOOR
var _from_inside := false
var _back_to := Vector3.ZERO

## His breaks (for the tests): how many he's had, how many times a noise has sent him off his bucket, where it was, and
## how many times he's come back to find the donut gone.
var breaks := 0
var lures := 0
var lure_at := Vector3.ZERO
var missed := 0
## The donut in his hand (a mesh, diner.gd `donut_model()`), or null; his mug.
var held_donut: Node3D
var mug: Node3D
var _break_rng := RandomNumberGenerator.new()
var _break_left := 0.0
var _bt := 0.0
var _lure_looking := false
## The donut on its way into his hand off the napkin: where it started, in his hand's space, and how far on it is (-1 once
## it's in his grip).
var _grip_from := Transform3D()
var _grip_t := -1.0
var _seat_angle := 0.0
var _turn_to := Vector3.ZERO
var _turn_t := 0.0
var _off_hand: BoneAttachment3D


func _ready() -> void:
	name = "Cook"
	rig = "res://assets/characters/lowpoly_man.glb"
	super._ready()
	_rng.seed = hash("cook")
	_break_rng.seed = hash("cook's coffee")
	_dress()
	_make_mug()
	set_inside(true)
	global_position = DOOR


## Starts his run now (for the tests and the developer menu), if he's inside.
func run_now() -> void:
	if run == Run.INSIDE:
		next_run = _clock


## Starts his coffee break now (for the tests), if he's inside: straight out with his mug and donut.
func break_now() -> void:
	if run == Run.INSIDE:
		run = Run.BREAK_FETCH
		_bt = BREAK_FETCH


## True while he's sat on his bucket.
func seated() -> bool:
	return run == Run.SIT and state == State.JOB and not inside


## Where he sits: his root SIT_BACK in front of the bucket's middle, the way he faces (`angle`, 0 the lane).
func seat(angle := 0.0) -> Vector3:
	return Diner.BUCKET + Vector3(sin(angle), 0, cos(angle)) * SIT_BACK


## Seeing him, hearing, chasing: not while he's inside, nor with a bag in the air, nor walking back in after a call.
func can_react() -> bool:
	return not inside and _fly_t < 0.0 and not (answering and state == State.JOB)


## Going in, by either door: a call's over, and he comes out of the back door next time unless called.
func set_inside(now: bool) -> void:
	super.set_inside(now)
	if now:
		answering = false
		_from_inside = false
		in_door = DOOR


## Found him in the dumpster (diner.gd: a bag landed on him), as he goes out over its front to `out`: after him,
## wherever he's looking; and once that's over, on with his run.
func found_him(out: Vector3) -> void:
	if inside:
		set_inside(false)
		global_position = DOOR
	# He's found him: seen, where he's going.
	folk.saw(out)
	_after_him()


## The customer saw him at `at` (customer.gd; the canvas's "Seen: ... the cook comes to shoo him"): out of the side door
## if he's inside (since 18 Dec 2026; till then the back door), or off his run, he's after him from there, giving up
## GIVE_UP from where she saw him; then back to his run, or straight back in by the side door if he was inside, not
## after him again on his way (`answering`). True if he came.
func called(at: Vector3) -> bool:
	if state not in [State.JOB, State.LOOK] or not can_react() and not inside:
		return false
	_from_inside = inside
	_back_to = global_position
	if inside:
		set_inside(false)
		global_position = SIDE_DOOR
		in_door = SIDE_DOOR
		rotation.y = atan2(at.x - SIDE_DOOR.x, at.z - SIDE_DOOR.z)
		# Back in afterwards: between runs, or for the next bag.
		if run == Run.INSIDE:
			run = Run.HOME
		elif run == Run.FETCH:
			run = Run.IN
		elif run == Run.BREAK_FETCH:
			run = Run.BREAK_IN
	answering = true
	folk.saw(at)
	_after_him()
	chased_from = at
	return true


func took_back(item: Node3D) -> void:
	_going_in = item
	# The donut taken back: his break's over once it's in.
	if diner and item == diner.donut and run in [Run.SIT, Run.LURED, Run.BACK, Run.MISSING, Run.TO_BUCKET]:
		run = Run.BREAK_HOME


## A noise he hears at `at`: sat on his bucket, one LURE_FROM to LURE_FAR off sends him to look (the donut set down on the
## bucket); a nearer one (or further) he turns to where he sits. Otherwise as anyone (town_person.gd).
func hear(at: Vector3, sharp := false) -> void:
	if seated() and can_react():
		var off := _flat(at - global_position).length()
		if off >= LURE_FROM and off <= LURE_FAR:
			_set_donut_down()
			lures += 1
			lure_at = at
			_lure_looking = false
			_bt = 0.0
			_stand()
			run = Run.LURED
		else:
			heard_at = at
			_turn_to = at
			_turn_t = LOOK_FOR
		return
	super.hear(at, sharp)


## After him from his bucket: the donut set down on it first.
func _after_him() -> void:
	if run == Run.SIT:
		_set_donut_down()
		_stand()
	super._after_him()

## In his hand, the diner's food is his, no longer his to pick up (camp_food.gd would make it so again). A trash bag
## isn't food: only a body is looked for among the food's (its list takes nothing else).
func hold(item: Node3D) -> void:
	if diner and diner.food and item is RigidBody3D and item in diner.food.things:
		diner.food.things.erase(item)
	# Something else into his right hand while the donut's in it (taking something back on his way to his bucket): the
	# donut's set down on the napkin, for him to pick up there.
	if held_donut and item != held_donut:
		_set_donut_down()
	super.hold(item)


func _physics_process(delta: float) -> void:
	_clock += delta
	super._physics_process(delta)
	_fly(delta)
	_grip_tick(delta)


func _job(delta: float) -> void:
	# What he's taken back, carried in first, by the door he goes in by.
	if _going_in and is_instance_valid(_going_in):
		if not at(in_door):
			_go(in_door, walk_natural, delta, "carry", 1.0)
			return
		_going_in.queue_free()
		_going_in = null
		carrying = null
		if run == Run.INSIDE or run == Run.HOME:
			set_inside(true)
			run = Run.INSIDE
		elif run == Run.BREAK_HOME:
			_break_over()
		return
	# Called out while on his run: back to where he was, then on with it.
	if answering and not _from_inside:
		if not at(_back_to):
			_go(_back_to, walk_natural, delta, "walk", 1.0)
			return
		answering = false
	# Back on his run halfway through a toss (he turned to a noise, or went after him): it starts again, unless it had
	# let go already.
	if run in [Run.TOSS, Run.TOSS_AGAIN] and anim and anim.assigned_animation != "toss":
		if _let_go:
			_t = _clip_length("toss", TOSS_RATE)
		else:
			_start_toss()
	match run:
		Run.INSIDE:
			if _clock >= next_run:
				runs += 1
				next_run = _clock + _rng.randf_range(RUN_EVERY.x, RUN_EVERY.y)
				global_position = DOOR
				rotation.y = atan2(SPOT.x - DOOR.x, SPOT.z - DOOR.z)
				set_inside(false)
				_bag = _new_bag()
				hold(_bag)
				run = Run.OUT
		Run.OUT, Run.OUT_AGAIN:
			if _walk_to_spot(delta, "carry"):
				_start_toss()
				run = Run.TOSS if run == Run.OUT else Run.TOSS_AGAIN
		Run.TOSS, Run.TOSS_AGAIN:
			if _toss_tick(delta):
				_throw_bag()
			if _toss_done():
				if run == Run.TOSS:
					run = Run.IN
				# Runs 1, 3, 5...: his coffee break.
				elif runs % 2 == 1 and not breaks_held_off:
					run = Run.BREAK_IN
				else:
					run = Run.HOME
		Run.IN:
			if not at(in_door):
				_go(in_door, walk_natural, delta, "walk", 1.0)
			else:
				set_inside(true)
				_t = 0.0
				run = Run.FETCH
		Run.FETCH:
			if _t >= FETCH:
				# Out of the back door with the next bag, whichever door he went in by.
				global_position = DOOR
				set_inside(false)
				rotation.y = atan2(SPOT.x - DOOR.x, SPOT.z - DOOR.z)
				_bag = _new_bag()
				hold(_bag)
				run = Run.OUT_AGAIN
		Run.HOME:
			if not at(in_door):
				_go(in_door, walk_natural, delta, "walk", 1.0)
			else:
				set_inside(true)
				run = Run.INSIDE
		Run.BREAK_IN:
			if not at(in_door):
				_go(in_door, walk_natural, delta, "walk", 1.0)
			else:
				set_inside(true)
				_bt = 0.0
				run = Run.BREAK_FETCH
		Run.BREAK_FETCH:
			_bt += delta
			if _bt >= BREAK_FETCH:
				breaks += 1
				global_position = DOOR
				rotation.y = atan2(seat().x - DOOR.x, seat().z - DOOR.z)
				set_inside(false)
				mug.visible = true
				held_donut = Diner.donut_model()
				hold(held_donut)
				held_donut.transform = Transform3D(Basis(), DONUT_GRIP)
				_break_left = _break_rng.randf_range(BREAK_TIME.x, BREAK_TIME.y)
				run = Run.TO_BUCKET
		Run.TO_BUCKET, Run.BACK:
			if not at(seat()):
				_go(seat(), walk_natural, delta, "walk", 1.0, 0.05)
				return
			# On his bucket again: the donut back up off it, or gone.
			if held_donut == null:
				var mesh: Node3D = diner.take_donut_back()
				if mesh == null:
					missed += 1
					_bt = 0.0
					run = Run.MISSING
					return
				held_donut = mesh
				hold(held_donut)
				held_donut.transform = Transform3D(Basis(), DONUT_GRIP)
				_sit()
				# Up off the napkin into his hand, from where it lay (once he's sat, where his hand is from now on).
				var hand := held_donut.get_parent() as Node3D
				if hand:
					_grip_from = hand.global_transform.affine_inverse() \
						* Transform3D(Basis(Vector3.UP, 0.5), diner.napkin_top())
					_grip_t = 0.0
					held_donut.transform = _grip_from
			else:
				_sit()
			run = Run.SIT
		Run.SIT:
			_sit_tick(delta)
		Run.LURED:
			_bt += delta
			if not _lure_looking:
				if _flat(lure_at - global_position).length() > LURE_STOP + 0.2 and _bt < LURE_WALK:
					_go(lure_at, walk_natural, delta, "walk", 1.0, LURE_STOP)
					return
				_lure_looking = true
				_bt = 0.0
			_face(lure_at, delta)
			_play("look_about")
			if _bt >= LURE_LOOK:
				run = Run.BACK
		Run.MISSING:
			_bt += delta
			_face(Diner.SIDE_CRATE, delta)
			_play("confused")
			if _bt >= MISSING_LOOK:
				run = Run.BREAK_HOME
		Run.BREAK_HOME:
			if not at(DOOR):
				_go(DOOR, walk_natural, delta, "walk", 1.0)
			else:
				_break_over()


## Sat down on his bucket, facing the lane: his `coffee`, his eyes where his head is, solid to nothing (he doesn't move;
## the bucket's under him).
func _sit() -> void:
	_seat_angle = 0.0
	_turn_t = 0.0
	global_position = seat()
	rotation.y = 0.0
	collision_mask = 0
	eyes.position = SEATED_EYES
	_play("coffee", 1.0, 0.3)


## Up off his bucket.
func _stand() -> void:
	collision_mask = 1 | ChaseLane.BARRIER_LAYER | ChaseLane.GAP_LAYER
	eyes.position = EYES


func _sit_tick(delta: float) -> void:
	# Moved off it (a chase, a call), or back on it with the donut still on the bucket: back to it, and the donut up.
	if not at(seat(_seat_angle), 0.1) or held_donut == null:
		_stand()
		run = Run.BACK
		return
	_play("coffee")
	_break_left -= delta
	# Turned to a nearer noise on his bucket, his seat on it as he turns, then back to the lane.
	var want := 0.0
	if _turn_t > 0.0:
		_turn_t -= delta
		want = atan2(_turn_to.x - Diner.BUCKET.x, _turn_to.z - Diner.BUCKET.z)
	_seat_angle = rotate_toward(_seat_angle, want, SEAT_TURN * delta)
	global_position = seat(_seat_angle)
	rotation.y = _seat_angle
	if _break_left <= 0.0:
		_stand()
		run = Run.BREAK_HOME


## The donut out of his hand onto his bucket's top (diner.gd places it from now on).
func _set_donut_down() -> void:
	if held_donut == null:
		return
	_grip_t = -1.0
	if carrying == held_donut:
		carrying = null
	diner.put_donut(held_donut)
	held_donut = null


## The donut picked back up off the napkin, on its way into his grip over GRIP_TIME.
func _grip_tick(delta: float) -> void:
	if _grip_t < 0.0:
		return
	if held_donut == null:
		_grip_t = -1.0
		return
	_grip_t += delta
	var k := smoothstep(0.0, 1.0, minf(_grip_t / GRIP_TIME, 1.0))
	held_donut.transform = _grip_from.interpolate_with(Transform3D(Basis(), DONUT_GRIP), k)
	if _grip_t >= GRIP_TIME:
		_grip_t = -1.0
		held_donut.transform = Transform3D(Basis(), DONUT_GRIP)


## In again after his break: his mug and the donut away, his next run at least BREAK_REST off.
func _break_over() -> void:
	set_inside(true)
	_stand()
	mug.visible = false
	if held_donut:
		if carrying == held_donut:
			carrying = null
		held_donut.queue_free()
		held_donut = null
	next_run = maxf(next_run, _clock + BREAK_REST)
	run = Run.INSIDE

## Walks to his spot, then turns to the dumpster: true once he's there and facing it.
func _walk_to_spot(delta: float, clip: String) -> bool:
	if not at(SPOT):
		_go(SPOT, walk_natural, delta, clip, 1.0)
		return false
	_face(diner.middle(), delta)
	if not facing(diner.middle()):
		_play(clip, 0.5)
		return false
	return true


func _start_toss() -> void:
	_t = 0.0
	_let_go = false
	_play("toss", TOSS_RATE, 0.15, true)


## True on the tick his toss lets go.
func _toss_tick(delta: float) -> bool:
	_face(diner.middle(), delta)
	if not _let_go and _t >= TOSS_LET_GO / TOSS_RATE:
		_let_go = true
		return true
	return false


func _toss_done() -> bool:
	return _let_go and _t >= _clip_length("toss", TOSS_RATE)


## The bag out of his hand, flying in an arc into the dumpster.
func _throw_bag() -> void:
	if _bag == null:
		return
	var bag := _bag
	_bag = null
	if carrying == bag:
		carrying = null
	bag.reparent(diner, true)
	_flying = bag
	_fly_from = bag.global_position
	_fly_t = 0.0


func _fly(delta: float) -> void:
	if _fly_t < 0.0:
		return
	_fly_t += delta
	var f := minf(_fly_t / BAG_FLY, 1.0)
	var to := diner.mouth()
	_flying.global_position = _fly_from.lerp(to, f) + Vector3.UP * BAG_ARC * 4.0 * f * (1.0 - f)
	if f >= 1.0:
		_fly_t = -1.0
		_flying.queue_free()
		_flying = null
		bags_in += 1
		diner.bag_lands()


## A black bin bag, tied at its top.
func _new_bag() -> Node3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, -BAG.y * 0.5, 0)), BAG, BAG_GREY)
	LowPoly.add_box(st, Transform3D(Basis(Vector3.UP, 0.7), Vector3(0, -BAG.y - 0.02, 0)), BAG * 0.8, BAG_GREY)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, 0.03, 0)), Vector3(0.06, 0.08, 0.06), BAG_GREY)
	var mesh := MeshInstance3D.new()
	mesh.name = "BinBag"
	mesh.mesh = LowPoly.commit(st)
	return mesh


## His whites, his apron and his paper cap (cook_wear.gd).
func _dress() -> void:
	CookWear.dress(model)


## His mug, in his left hand (mano_R), out of sight till his break.
func _make_mug() -> void:
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	_off_hand = BoneAttachment3D.new()
	_off_hand.name = "MugHand"
	_off_hand.bone_name = "mano_R"
	skeletons[0].add_child(_off_hand)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_tube(st, [Vector3.ZERO, Vector3(0, MUG_HIGH, 0)], [MUG_R, MUG_R * 1.06], 10, LowPoly.solid(MUG_CREAM))
	LowPoly.add_tube(st, [Vector3(0, MUG_HIGH * 0.55, 0), Vector3(0, MUG_HIGH * 0.75, 0)],
		[MUG_R * 1.04, MUG_R * 1.05], 10, LowPoly.solid(MUG_BAND))
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(-MUG_R - 0.012, MUG_HIGH * 0.5, 0)), Vector3(0.012, 0.05, 0.012),
		MUG_CREAM)
	LowPoly.add_tube(st, [Vector3(0, MUG_HIGH - 0.012, 0), Vector3(0, MUG_HIGH - 0.011, 0)], [MUG_R * 0.9, MUG_R * 0.9], 10,
		LowPoly.solid(Color("3b2416")))
	mug = MeshInstance3D.new()
	mug.name = "Mug"
	mug.mesh = LowPoly.commit(st)
	# Upright as his hand rests in his lap: its Y along the hand's Z.
	mug.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), MUG_GRIP)
	mug.visible = false
	_off_hand.add_child(mug)

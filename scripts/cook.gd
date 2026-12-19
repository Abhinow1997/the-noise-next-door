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
## Off his run (after him, looking at a noise, taking something back: town_person.gd), the run waits, and he picks it up
## where he left it. What he takes back he carries in, through the back door. The bags in his hand
## and in the air are placed only here.

const Diner := preload("res://scripts/diner.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")
const CookWear := preload("res://scripts/cook_wear.gd")

enum Run { INSIDE, OUT, TOSS, IN, FETCH, OUT_AGAIN, TOSS_AGAIN, HOME, CARRY_IN }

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


func _ready() -> void:
	name = "Cook"
	rig = "res://assets/characters/lowpoly_man.glb"
	super._ready()
	_rng.seed = hash("cook")
	_dress()
	set_inside(true)
	global_position = DOOR


## Starts his run now (for the tests and the developer menu), if he's inside.
func run_now() -> void:
	if run == Run.INSIDE:
		next_run = _clock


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
	answering = true
	folk.saw(at)
	_after_him()
	chased_from = at
	return true


func took_back(item: Node3D) -> void:
	_going_in = item


## In his hand, the diner's food is his, no longer his to pick up (camp_food.gd would make it so again). A trash bag
## isn't food: only a body is looked for among the food's (its list takes nothing else).
func hold(item: Node3D) -> void:
	if diner and diner.food and item is RigidBody3D and item in diner.food.things:
		diner.food.things.erase(item)
	super.hold(item)


func _physics_process(delta: float) -> void:
	_clock += delta
	super._physics_process(delta)
	_fly(delta)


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
				run = Run.IN if run == Run.TOSS else Run.HOME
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

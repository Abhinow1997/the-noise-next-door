extends Node3D
## The camp's food lying about, his to eat (since 8 Dec 2026; the author: "all the food items should be eatable apart from
## the cake", then, for the marshmallow bag and the donut, "Yes, both"):
##   - the three s'mores on the log seat by the camper's roasting place, and the donut on the other log seat, by the
##     fire's south side (built here: `add`; the donut stood on the party table till then, out of his reach);
##   - with the camping pack on disk, the loaf and the apple on the picnic table (camp_dressing.gd FOOD, `adopt`);
##   - the bag of marshmallows from the camper's backpack (camp_puzzles.gd, `adopt`).
## Each is his to pick up in his jaws with E and carry about, as loot is (player.gd `held`: the "grabbable" group), and
## a tap of E drops it again. Then, as he eats the cooler's fish (camp_puzzles.gd):
##   - Standing still (under EAT_STILL) on his feet, out of hiding, where nobody's seen him for EAT_UNSEEN, with it in
##     his jaws, the E shows over him: a tap (interactable.gd TAP_TIME) still drops it; held, he sits up with it in his
##     paws (raccoon_model.gd `eating`) and eats it in BITES bites over EAT_FOR, smaller after each.
##   - From the moment he starts on it, it's his snack (player.gd `snack`, `hand_over`), placed here: let go of E, and
##     it's back in his mouth, what he's eaten eaten, and it's no longer his to drop. Held on, it's gone for good.
##   - Caught with it in his jaws, before he's started on it, he drops it as he drops anything he holds (the bag's
##     snatched back, as ever; nobody carries the others back). Caught once he's started on it, he keeps it, as the fish.
##   - The ones built here are his to pick up only once the tutorial has put the camp's tasks on the list; and he eats
##     any of them only then.
## The cake isn't among them: it's the camper's, for the finale (camp_finale.gd). Nor are the pizza, the fish, the
## treats and the tutorial's marshmallow, which their own scripts give him to eat.
## A held thing is placed only by player.gd `_carry()`; once he's started on it, as a snack, only here.

const Interactable := preload("res://scripts/interactable.gd")
const Player := preload("res://scripts/player.gd")
const RaccoonEat := preload("res://scripts/raccoon_eat.gd")

## Eating it, as the fish and the treats: E held EAT_FOR (s) in BITES bites, heard EAT_NOISE (m) round; only standing
## still (under EAT_STILL, m/s) where nobody's seen him for EAT_UNSEEN (s).
const EAT_FOR := 2.4
const BITES := 3
const EAT_NOISE := 0.8
const EAT_STILL := 0.3
const EAT_UNSEEN := 1.0
## The ones built here: as light as the pack's small things, their box no smaller than LEAST across, and up on something
## higher than HIGH (m), his only once he's up there too, his feet no more than UP_THERE under them (as
## camp_dressing.gd's).
const MASS := 0.25
const LEAST := 0.14
const HIGH := 0.3
const UP_THERE := 0.35
## Each bite takes this much of the whole away.
const BITE_OFF := 0.7

signal eaten(what: String)

## The campsite (campsite.gd), for its tasks and when he was last seen.
var camp: Node3D
## The food still about (not yet started on), each a body with its model in it.
var things: Array[RigidBody3D] = []
## How many he's eaten (for the tests).
var eaten_count := 0

var _player: Player
## The ones built here, made his to pick up once the camp's tasks are on the list.
var _built: Array[RigidBody3D] = []
## The E at his mouth: to eat what he has of these.
var _munch: Interactable
## What he's started on: its model, in a holder, its middle at the holder's origin; and what it was.
var _snack: Node3D
var _snack_name := ""
var _bitten := 0.0
var _sat := false


## Puts `model` (not yet anywhere) down as food: a light loose body standing at `at` (its foot; `at.y` the height of what
## it stands on), turned `turn` (rad), its lowest point at the body's foot, solid to him alone (player.gd PROP_LAYER),
## as the pack's small things are (camp_dressing.gd `_place_loose`). `what` names it (its `food` meta value).
func add(model: Node3D, at: Vector3, turn: float, what: String) -> RigidBody3D:
	var body := RigidBody3D.new()
	body.mass = MASS
	body.collision_layer = Player.PROP_LAYER
	body.collision_mask = 1 | Player.PROP_LAYER
	body.position = at
	body.rotation.y = turn
	add_child(body)
	body.add_child(model)
	var box := _bounds(body, model)
	model.position.y -= box.position.y
	var size := Vector3(maxf(box.size.x, LEAST), box.size.y, maxf(box.size.z, LEAST))
	var middle := Vector3(box.get_center().x, box.size.y * 0.5, box.get_center().z)
	var shape := BoxShape3D.new()
	shape.size = size
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = middle
	body.add_child(col)
	# In his jaws: by its top, hanging just below and ahead of his mouth (player.gd `_carry`), as the pack's things.
	body.set_meta("grab_radius", maxf(box.size.x, box.size.z) * 0.5)
	body.set_meta("hold_offset", -middle + Vector3(0, -box.size.y * 0.3, -0.02))
	body.set_meta("hold_rotation", Vector3.ZERO)
	if at.y > HIGH:
		body.set_meta("grab_above", UP_THERE)
	_built.append(body)
	adopt(body, what)
	return body


## Makes `body` (a thing he picks up in his jaws, player.gd `held`) food: his to eat. `on_eat`, if given, is called with
## it as he starts on it, in place of its being freed (the marshmallow bag, which camp_puzzles.gd keeps).
func adopt(body: RigidBody3D, what: String, on_eat := Callable()) -> void:
	body.set_meta("food", what)
	if on_eat.is_valid():
		body.set_meta("on_eat", on_eat)
	body.add_to_group("food")
	things.append(body)


## The people pass through the ones built here (as camp_dressing.gd `pass_through`): they rest on layer 1, where the
## people are too.
func pass_through(bodies: Array) -> void:
	for thing in _built:
		for body: PhysicsBody3D in bodies:
			thing.add_collision_exception_with(body)


## True while he could eat what he has of these: one in his jaws or started on, standing still on his feet, not hiding,
## nobody's seen him for EAT_UNSEEN, and the camp's tasks on the list (as the cooler's fish, camp_puzzles.gd
## `can_eat_fish`).
func can_eat() -> bool:
	if _player == null or camp == null or camp.tasks == null or not camp.tasks.revealed:
		return false
	var ours := (_snack != null and _player.snack == _snack) or (_player.held != null and _player.held in things)
	return ours and _player.hiding_in == null and _player.is_on_floor() \
		and Vector2(_player.velocity.x, _player.velocity.z).length() < EAT_STILL and not camp.seen_within(EAT_UNSEEN)


## True while he sits eating it, E held (for the tests).
func eating() -> bool:
	return _munch != null and _munch.working and _snack != null


## What he's started on, or null.
func in_mouth() -> Node3D:
	return _snack


func _physics_process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null or _player.model == null or _player.model.mouth == null:
		return
	if _munch == null:
		_munch = Interactable.new()
		_munch.hold_time = EAT_FOR
		_munch.noise = EAT_NOISE
		_munch.camp = camp
		_munch.prompt_height = 0.55
		_munch.needs = "food"
		_munch.enabled = can_eat
		_munch.tap = _tapped
		_munch.finished.connect(_eaten)
		_player.model.mouth.add_child(_munch)
	# The ones built here, his to pick up once the camp's tasks are on the list.
	var open: bool = camp != null and camp.tasks != null and camp.tasks.revealed
	for thing in _built:
		if is_instance_valid(thing) and thing in things and open != thing.is_in_group("grabbable"):
			if open:
				thing.add_to_group("grabbable")
			else:
				thing.remove_from_group("grabbable")
	# E held past a tap at one in his jaws: he starts on it.
	if _munch.working and _munch.held_for >= Interactable.TAP_TIME and _player.held != null and _player.held in things:
		_start_on(_player.held)


## A tap of E at the one in his jaws drops it; started on, it's his snack, not to drop.
func _tapped() -> void:
	if _player and _player.held != null and _player.held in things:
		_player.drop()


## He starts on `body`: out of his jaws as a thing he holds (player.gd `hand_over`), into them as his snack, placed here
## from now on. Its look goes with it; the body's freed (or handed to its `on_eat`).
func _start_on(body: RigidBody3D) -> void:
	things.erase(body)
	_player.hand_over()
	var middle := _bounds(body, body).get_center()
	_snack = Node3D.new()
	_snack_name = body.get_meta("food", "")
	_snack.set_meta("offset", body.get_meta("hold_offset", Vector3.ZERO))
	_snack.set_meta("rotation", Basis.from_euler(body.get_meta("hold_rotation", Vector3.ZERO)))
	_snack.set_meta("middle", middle)
	for child in body.get_children():
		if child is CollisionShape3D or child is Light3D or not child is Node3D:
			continue
		var copy := (child as Node3D).duplicate() as Node3D
		_snack.add_child(copy)
		copy.transform = Transform3D((child as Node3D).transform.basis, (child as Node3D).transform.origin - middle)
	_player.model.mouth.add_child(_snack)
	_player.snack = _snack
	_munch.needs = ""
	_bitten = _munch.progress
	_sat = false
	if body.has_meta("on_eat"):
		(body.get_meta("on_eat") as Callable).call(body)
	else:
		body.queue_free()
	_place(_player.model.mouth, 1.0)


## Eating it, E held: sat up with it in his paws, bite by bite (raccoon_model.gd `eating`, as the fish and the treats are
## eaten); in his mouth otherwise. It's smaller after each bite. The model's eating is written only while he's at it, as
## camp_bear_bag.gd does for the treats.
func _process(_delta: float) -> void:
	if _munch == null or _player == null or _snack == null or _player.snack != _snack:
		return
	var model = _player.model
	var sitting: bool = _munch.working and model.paws != null
	_bitten = maxf(_bitten, _munch.progress)
	_munch.progress = _bitten
	var f := minf(_bitten * BITES, BITES - 0.001)
	var phase := f - floorf(f)
	if sitting or _sat:
		model.eating = sitting
		model.eat_bite = phase if sitting else -1.0
	_sat = sitting
	var bites := clampi(floori(f - RaccoonEat.CHOMP) + 1, 0, BITES)
	_place(model.paws if sitting else model.mouth, 1.0 - BITE_OFF * bites / BITES)


## The snack in `hold`, `left` of its size and its own size in the world whatever the rig's scale there is (as
## camp_puzzles.gd holds the fish): in his paws, its middle there; in his mouth, just where it hung in his jaws as a thing
## he held (player.gd `_carry`: its body at `hold_offset`, turned `hold_rotation`, in his mouth's space), shrunk about
## its middle.
func _place(hold: Node3D, left: float) -> void:
	if _snack.get_parent() != hold:
		_snack.reparent(hold, false)
	var k := 1.0 / maxf(hold.global_basis.get_scale().x, 0.001)
	if hold == _player.model.mouth:
		var turn: Basis = _snack.get_meta("rotation")
		var middle: Vector3 = _snack.get_meta("middle")
		_snack.transform = Transform3D(turn.scaled(Vector3.ONE * left * k),
			(_snack.get_meta("offset") as Vector3) + turn * (middle * k))
	else:
		_snack.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * left * k), Vector3.ZERO)


func _eaten() -> void:
	var model = _player.model
	model.eating = false
	model.eat_bite = -1.0
	_sat = false
	_player.snack = null
	eaten_count += 1
	eaten.emit(_snack_name)
	if _snack:
		_snack.queue_free()
		_snack = null
	_munch.reset()
	_munch.needs = "food"


## `model`'s bounds in `body`'s space, from its meshes (as camp_dressing.gd's).
static func _bounds(body: Node3D, model: Node3D) -> AABB:
	var to_body := body.global_transform.affine_inverse()
	var box := AABB()
	var first := true
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var b := (to_body * mi.global_transform) * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box

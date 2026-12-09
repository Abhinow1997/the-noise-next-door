extends SceneTree
## The check for the camp's food made his to eat (CHANGE-BRIEF.md's revision of 8 Dec 2026, "the camp's food his to
## eat, and the bucket by the woodpile gone"; the author: "all the food items should be eatable apart from the cake also
## remove the water bucket near the logs", then, for the marshmallow bag and the donut, "Yes, both"). The real level at
## the developer menu's "free" point, the campers unseeing, through the level's input:
##   - the food (camp_food.gd): the three s'mores on one log seat and the donut on the other, the bag of marshmallows,
##     and with the camping pack the loaf and the apple on the picnic table; no cake among them;
##   - the s'mores and the donut stay on their logs, and are his to pick up only once the camp's tasks are on the list;
##   - E picks a s'more up in his jaws; seen just now, E drops it as ever; unseen and still, a tap of E drops it, and held
##     he sits up and eats it from his paws, bite by bite; let go part way, it's back in his mouth, smaller, and a tap
##     doesn't drop it now; held on, it's gone;
##   - the donut, picked up off its log seat and eaten;
##   - the marshmallow bag: the backpack unzipped, the bag picked up and eaten; it's gone, and its task's done;
##   - with the pack: the loaf isn't his from the ground, only from up on the table, and he eats it there; and the
##     wooden bucket by the woodpile is gone.
## Run it headless from the project folder:
##   bash scripts/run-test.sh test_camp_food.gd 60
## It prints each check and quits with exit code 0 if every check passes, 1 if not.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampFood := preload("res://scripts/camp_food.gd")
const Interactable := preload("res://scripts/interactable.gd")
const Player := preload("res://scripts/player.gd")

var level: Node
var camp: Node
var player: Node3D
var food: CampFood
var _checks := 0
var _failed := 0


func _initialize() -> void:
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The camp's food his to eat: the real level at the developer menu's \"free\" point, %d physics ticks a second"
		% Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame


func _act(action: String, on: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = on
	Input.parse_input_event(ev)
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


## E held for `seconds`, then let go.
func _hold_e(seconds: float) -> void:
	_act("grab", true)
	await _wait(maxi(ceili(seconds * Engine.physics_ticks_per_second), 1))
	_act("grab", false)
	await _wait(3)


## A tap of E: down for a tick or two, as a quick key press is.
func _tap_e() -> void:
	_act("grab", true)
	await _wait(2)
	_act("grab", false)
	await _wait(30)


## Puts him at `at` (its height his feet's), facing `toward`.
func _put(at: Vector3, toward: Vector3) -> void:
	var f := Vector3(toward.x - at.x, 0.0, toward.z - at.z)
	player.global_basis = Basis(Vector3.UP, atan2(-f.x, -f.z))
	player.place(at)
	player.velocity = Vector3.ZERO
	await _wait(20)


## Puts him `from` m out from `thing` along `out` (flat), on the ground (or `y` up), facing it.
func _put_by(thing: Node3D, out: Vector3, from: float, y := 0.02) -> void:
	var at := thing.global_position
	var flat := Vector3(out.x, 0.0, out.z).normalized()
	await _put(Vector3(at.x, y, at.z) + flat * from, at)


## Lets him be unseen: nobody's seen him for a while (campsite.gd `last_seen`).
func _unseen() -> void:
	camp.last_seen = camp.clock - 10.0


func _thing(what: String) -> RigidBody3D:
	for t: RigidBody3D in food.things:
		if t.get_meta("food", "") == what:
			return t
	return null


func _run() -> void:
	await _wait(30)
	camp = level.get("campsite")
	player = level.get("player")
	camp.cones_on = false
	food = camp.food
	var pack: bool = camp.dressing.placed > 0

	# What's food here.
	var names: Array = food.things.map(func(t: RigidBody3D) -> String: return t.get_meta("food", ""))
	var smores: Array = food.things.filter(func(t: RigidBody3D) -> bool: return t.get_meta("food", "") == "Smore")
	var donut := _thing("Donut")
	var want: Array = ["Smore", "Smore", "Smore", "Donut", "Marshmallows"] + (["Bread_Loaf", "Apple"] if pack else [])
	var sorted_names := names.duplicate()
	sorted_names.sort()
	want.sort()
	_check("the food: three s'mores, the donut and the marshmallow bag%s; no cake among them"
		% (", the loaf and the apple" if pack else " (no pack: no loaf or apple)"), sorted_names == want, names)
	var built_ok := (smores + [donut]).all(func(t: RigidBody3D) -> bool:
		return t.collision_layer == Player.PROP_LAYER and not t.has_meta("camp_loot"))
	_check("the s'mores and the donut are loose, on PROP_LAYER, nobody's loot", built_ok, built_ok)

	# Not before the list.
	camp.tasks.revealed = false
	await _wait(2)
	var before: bool = (smores[0] as RigidBody3D).is_in_group("grabbable")
	camp.tasks.revealed = true
	await _wait(2)
	var after: bool = (smores[0] as RigidBody3D).is_in_group("grabbable")
	_check("before the camp's tasks are on the list, a s'more isn't his to pick up; then it is", not before and after,
		[before, after])

	# Left alone, the s'mores and the donut stay on their logs; the donut's by the fire's south side.
	var left_alone: Array = smores + [donut]
	var at0: Array = left_alone.map(func(t: RigidBody3D) -> Vector3: return t.global_position)
	await _wait(120)
	var moved := 0.0
	for i in left_alone.size():
		moved = maxf(moved, (left_alone[i] as RigidBody3D).global_position.distance_to(at0[i]))
	var seat: Array = camp.LOGS[1]
	var seat_at := Vector3((seat[0] as Vector2).x, 0.0, (seat[0] as Vector2).y)
	var donut_off := Vector3(donut.global_position.x - seat_at.x, 0.0, donut.global_position.z - seat_at.z).length()
	_check("left alone for 2 s, they stay on their logs (the most any moved: %.3f m); the donut on the other log seat, "
		% moved + "%.2f m up, %.2f m from its middle" % [donut.global_position.y, donut_off],
		moved < 0.03 and donut.global_position.y > 0.3 and donut_off < 0.5, moved)

	# A s'more, from beside its log, on the log's west side (the camper roasts on its east, between it and the fire).
	var smore: RigidBody3D = smores[1]
	var on_log: Array = camp.LOGS[0]
	var along := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(on_log[1]))
	var out := Vector3.UP.cross(along).normalized()
	await _put_by(smore, out, 0.42)
	await _tap_e()
	_check("E picks a s'more up in his jaws, as loot is", player.held in smores, player.held)
	# The one he has (the nearest to his mouth), from here on.
	if player.held in smores:
		smore = player.held

	# Seen just now: E drops it, as ever.
	camp.last_seen = camp.clock
	await _wait(2)
	var seen_eat: bool = food.can_eat()
	await _tap_e()
	_check("seen just now, he can't eat it: E drops it, as ever", not seen_eat and player.held == null
		and smore in food.things, [seen_eat, player.held])
	await _put_by(smore, out, 0.42)
	await _tap_e()
	var again: bool = player.held in smores
	if again:
		smore = player.held

	# Unseen and still: a tap drops it.
	_unseen()
	await _wait(5)
	var could: bool = food.can_eat()
	await _tap_e()
	_check("unseen and still, he could eat it, and a tap of E still drops it", again and could and player.held == null
		and food.in_mouth() == null and smore in food.things, [again, could, player.held])
	await _put_by(smore, out, 0.42)
	await _tap_e()
	if player.held in smores:
		smore = player.held

	# Held: he sits up and eats it, let go part way.
	_unseen()
	await _wait(5)
	_act("grab", true)
	await _wait(ceili(CampFood.EAT_FOR * 0.5 * Engine.physics_ticks_per_second))
	var mouth: Node3D = food.in_mouth()
	var sitting: bool = food.eating() and player.model.eating and mouth != null \
		and mouth.get_parent() == player.model.paws and player.held == null and player.snack == mouth
	_act("grab", false)
	await _wait(5)
	_check("held, E has him sit up and eat it from his paws: it's his snack now, not a thing he holds", sitting,
		[sitting, player.held, player.snack])
	var smaller := mouth.global_basis.get_scale().x if is_instance_valid(mouth) else 0.0
	await _tap_e()
	_check("let go part way, it's back in his mouth, smaller (%.2f of its size); a tap of E doesn't drop it now"
		% smaller, is_instance_valid(mouth) and player.snack == mouth and mouth.get_parent() == player.model.mouth
		and smaller < 0.9 and not player.model.eating and player.held == null, [smaller, player.snack])

	# Held on: gone.
	_unseen()
	await _hold_e(CampFood.EAT_FOR + 0.3)
	_check("held on, it's eaten: gone, his mouth empty, one eaten", player.snack == null and food.in_mouth() == null
		and food.eaten_count == 1 and not smore in food.things and not player.model.eating,
		[player.snack, food.eaten_count])

	# The donut, off its log seat.
	var seat_along := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(seat[1]))
	await _put_by(donut, Vector3.UP.cross(seat_along), 0.42)
	await _tap_e()
	var got_donut: bool = player.held == donut
	_unseen()
	await _wait(5)
	await _hold_e(CampFood.EAT_FOR + 0.4)
	_check("the donut: E picks it up off its log seat, and held, eats it", got_donut and player.snack == null
		and food.eaten_count == 2 and not donut in food.things, [got_donut, food.eaten_count])

	# The marshmallow bag.
	var puzzles = camp.puzzles
	var pack_node: Node3D = puzzles._backpack
	var done_before: bool = camp.tasks.is_done("marshmallows")
	# Standing, his mouth's 0.45 m ahead of his middle: from 0.68 m out it's at the zipper, not past it.
	await _put(pack_node.global_position + pack_node.global_basis.z * 0.68 + Vector3(0, 0.02, 0),
		pack_node.global_position)
	await _hold_e(puzzles.ZIP_TIME + 0.3)
	await _wait(60)
	var bag: RigidBody3D = puzzles.bag
	var out_of_pack: bool = puzzles._unzipped and bag.visible and bag in food.things
	await _put_by(bag, player.global_position - bag.global_position, 0.42)
	await _tap_e()
	var got_bag: bool = player.held == bag
	_unseen()
	await _wait(5)
	await _hold_e(CampFood.EAT_FOR + 0.4)
	_check("the marshmallow bag: unzipped, it tumbles out; E picks it up, and held, eats it (its task done before: %s)"
		% done_before, out_of_pack and got_bag and player.snack == null and food.eaten_count == 3,
		[out_of_pack, got_bag, food.eaten_count])
	_check("eaten, the bag's gone for good, the backpack left open, and its task's done", not bag.visible
		and not bag.is_in_group("grabbable") and not bag in food.things and puzzles._unzipped
		and camp.tasks.is_done("marshmallows"), [bag.visible, camp.tasks.is_done("marshmallows")])

	if not pack:
		print("(The camping pack isn't on disk: the loaf and the woodpile's things are skipped.)")
		_finish()
		return

	# The loaf on the picnic table: not from the ground, only from up there.
	var loaf := _thing("Bread_Loaf")
	var loaf_at := loaf.global_position
	var picnic: Vector2 = camp.PICNIC_AT[0]
	await _put(Vector3(picnic.x, 0.02, picnic.y - camp.PICNIC_HALF.x - 0.45), loaf_at)
	await _tap_e()
	_check("at the loaf's table's end, on the ground, it isn't his (%.2f m under it)"
		% (loaf_at.y - player.global_position.y), player.held == null and loaf in food.things, player.held)
	await _put(Vector3(loaf_at.x, camp.PICNIC_TOP + 0.02, loaf_at.z - 0.42), loaf_at)
	await _tap_e()
	var got_loaf: bool = player.held == loaf
	_unseen()
	await _wait(5)
	await _hold_e(CampFood.EAT_FOR + 0.4)
	_check("up on the table by it, E picks it up, and held, he eats it there (%.2f m up)" % player.global_position.y,
		got_loaf and player.snack == null and food.eaten_count == 4 and player.global_position.y > 0.5,
		[got_loaf, food.eaten_count])

	# The wooden bucket by the woodpile is gone.
	var buckets := 0
	for n: Node in camp.dressing.get_children():
		if n.get_child_count() > 0 and n.get_child(0).name.contains("Bucket"):
			buckets += 1
	_check("the wooden bucket by the woodpile is gone", buckets == 0, buckets)
	_finish()


func _finish() -> void:
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

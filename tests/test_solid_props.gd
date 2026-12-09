extends SceneTree
## The check for the camp's things made solid to him, and the camping pack's small things made his to pick up
## (CHANGE-BRIEF.md's revision of 29 Nov 2026, "the camp's loose things solid to him, the small ones his to pick up";
## the author: "also many objects there are like that make all solid and interactable for the small ones to pick
## them"). The real level at the developer menu's "free" point, the campers unseeing, through the level's input:
##   - the string lights' poles and the pot stand's posts stop him, walking at them; they're on player.gd PROP_LAYER,
##     which the people don't run into;
##   - with the camping pack on disk (camp_dressing.gd): its small things rest where they're put; walking into one
##     shoves it; E picks one up off the ground and drops it again; one up on the picnic table isn't his from the
##     ground; and its bigger loose things (a split log by the woodpile) stop him. Without the pack, those are
##     skipped, and there's nothing loose to find.
## Since 8 Dec 2026 the wooden bucket by the woodpile is gone (the author: "also remove the water bucket near the
## logs"), so a split log is the bigger loose thing walked at. The loaf and the apple are food too since then
## (camp_food.gd), still among the dressing's loose things.
## Run it headless from the project folder:
##   bash scripts/run-test.sh test_solid_props.gd 60
## It prints each check and quits with exit code 0 if every check passes, 1 if not.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampDressing := preload("res://scripts/camp_dressing.gd")
const CampFire := preload("res://scripts/camp_fire.gd")
const Player := preload("res://scripts/player.gd")

var level: Node
var camp: Node
var player: Node3D
var _checks := 0
var _failed := 0


func _initialize() -> void:
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The camp's things solid to him, the small ones his to pick up: the real level at the developer menu's \"free\""
		+ " point, %d physics ticks a second" % Engine.physics_ticks_per_second)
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


func _tap(action: String) -> void:
	_act(action, true)
	await _wait(3)
	_act(action, false)
	await _wait(3)


## How near his middle came to `watch` on the last walk (m).
var _nearest := INF


## Walks him toward `to` for `ticks` physics ticks with the move keys, as the way points on the screen; and keeps how
## near he came to `watch` (`_nearest`).
func _walk_at(to: Vector3, ticks: int, watch: Node3D = null) -> void:
	var held := {}
	_nearest = INF
	for i in ticks:
		if watch:
			_nearest = minf(_nearest, _flat(player.global_position - watch.global_position).length())
		var d := Vector3(to.x - player.global_position.x, 0.0, to.z - player.global_position.z)
		if d.length() < 0.02:
			break
		var local := d.normalized().rotated(Vector3.UP, -player.camera.global_rotation.y)
		var want := {"move_right": local.x > 0.38, "move_left": local.x < -0.38, "move_back": local.z > 0.38,
			"move_forward": local.z < -0.38}
		for action: String in want:
			if want[action] != held.get(action, false):
				_act(action, want[action])
				held[action] = want[action]
		await physics_frame
	for action: String in held:
		if held[action]:
			_act(action, false)
	await _wait(10)


func _put(at: Vector3, toward: Vector3) -> void:
	var f := Vector3(toward.x - at.x, 0.0, toward.z - at.z)
	player.global_basis = Basis(Vector3.UP, atan2(-f.x, -f.z))
	player.place(Vector3(at.x, 0.02, at.z))
	await _wait(10)


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


## Walking at `thing` from `from` (m out, along `out`) for 1.5 s: how far his middle is from it after.
func _walk_into(thing: Vector3, out: Vector3, from: float) -> float:
	await _put(thing + out.normalized() * from, thing)
	await _walk_at(thing, 90)
	return _flat(player.global_position - thing).length()


func _run() -> void:
	await _wait(30)
	camp = level.get("campsite")
	player = level.get("player")
	camp.cones_on = false
	var fire: CampFire = camp.campfire

	# The string lights' poles.
	var poles: Array = camp.find_children("*", "StaticBody3D", false, false).filter(func(b: StaticBody3D) -> bool:
		return b.collision_layer == Player.PROP_LAYER)
	_check("the string lights' three poles are solid, on PROP_LAYER alone, which no camper runs into", poles.size() == 3
		and camp.people.all(func(p) -> bool: return p.collision_mask & Player.PROP_LAYER == 0), poles.size())
	var pole: Vector3 = Vector3(camp.POLES[1].x, 0.0, camp.POLES[1].y)
	var gap := await _walk_into(pole, Vector3(0, 0, 1), 1.2)
	_check("walking at the string lights' middle pole, he's stopped at it (%.2f m from it)" % gap, gap > 0.15 and gap < 0.5,
		gap)

	# The pot stand's near post: stopped at it, from out beyond it.
	var post: Vector3 = fire.post_foot(1)
	var out := _flat(post - fire.global_position)
	gap = await _walk_into(post, out, 1.0)
	_check("walking at the pot stand's near post from outside the pit, he's stopped at it (%.2f m from it)" % gap,
		gap > 0.15 and gap < 0.5, gap)

	# The camping pack's things, if it's on disk.
	var dressing: CampDressing = camp.dressing
	var loose: Array = dressing.find_children("*", "RigidBody3D", false, false)
	if dressing.placed == 0:
		_check("without the camping pack, nothing loose is placed (its checks are skipped)", loose.is_empty(), loose.size())
		_finish()
		return
	var kinds := {}
	for body: RigidBody3D in loose:
		kinds[body.get_child(0).name] = true
	_check("the pack's small things are loose and his to pick up, on PROP_LAYER: %d of them" % loose.size(),
		loose.size() >= 10 and loose.all(func(b: RigidBody3D) -> bool:
			return b.is_in_group("grabbable") and b.collision_layer == Player.PROP_LAYER and not b.has_meta("camp_loot")),
		loose.size())
	var was := {}
	for body: RigidBody3D in loose:
		was[body] = body.global_position
	await _wait(120)
	var moved := 0.0
	var mover := ""
	for body: RigidBody3D in loose:
		var d: float = body.global_position.distance_to(was[body])
		if d > moved:
			moved = d
			mover = "%s from %s to %s" % [body.get_child(0).name, was[body], body.global_position]
	_check("left alone for 2 s, they rest where they're put (the most any moved: %.3f m, %s)" % [moved, mover],
		moved < 0.05, moved)

	# A small one on the ground, the furthest from the others: shoved, then picked up and dropped.
	var mug: RigidBody3D = null
	var clear := 0.0
	for body: RigidBody3D in loose:
		if body.global_position.y > 0.1:
			continue
		var nearest := INF
		for other: RigidBody3D in loose:
			if other != body:
				nearest = minf(nearest, _flat(other.global_position - body.global_position).length())
		if nearest > clear:
			clear = nearest
			mug = body
	var at: Vector3 = mug.global_position
	await _put(at + Vector3(0, 0, 1.2), at)
	await _walk_at(at + Vector3(0, 0, -0.6), 60, mug)
	var shoved: float = _flat(mug.global_position - at).length()
	_check("walking into a small one (%s), he doesn't go through it: his middle came no nearer than %.2f m (shoved %.2f m)"
		% [mug.get_child(0).name, _nearest, shoved], _nearest > 0.15, _nearest)
	await _wait(60)
	at = mug.global_position
	await _put(at + _flat(at - player.global_position).normalized() * -0.45, at)
	await _tap("grab")
	await _wait(40)
	_check("E picks it up in his jaws", player.held == mug, player.held)
	# Turned away from the fire's stones, so it's dropped on the open ground.
	await _put(player.global_position, player.global_position + _flat(player.global_position - fire.global_position))
	await _tap("grab")
	await _wait(60)
	_check("E again drops it, and it lands on the ground, loose (%.2f m up)" % mug.global_position.y,
		player.held == null and not mug.freeze and mug.global_position.y < 0.15, mug.global_position)

	# Up on the picnic table: not his from the ground.
	var high: RigidBody3D = null
	for body: RigidBody3D in loose:
		if body.has_meta("grab_above") and body.global_position.y > 0.5 and body.global_position.y < 0.8:
			high = body
	if high:
		var table := _flat(high.global_position)
		var side := Vector3(-1, 0, 0)
		await _put(table + side * 1.2, table)
		await _walk_at(table, 60)
		await _tap("grab")
		await _wait(40)
		_check("up on the picnic table, %s isn't his from the ground" % high.get_child(0).name, player.held == null,
			player.held)
		if player.held:
			await _tap("grab")

	# The bigger loose things: a split log by the woodpile stops him (the wooden bucket till 8 Dec 2026, when it went).
	var log_split: StaticBody3D = null
	var buckets := 0
	for body: StaticBody3D in dressing.find_children("*", "StaticBody3D", false, false):
		if body.get_child(0).name.contains("Bucket"):
			buckets += 1
		if body.collision_layer == Player.PROP_LAYER and body.get_child(0).name.contains("Firewood") and log_split == null:
			log_split = body
	if log_split:
		# From the south, the camera's side: from the east the other split log is in the way.
		gap = await _walk_into(log_split.global_position, Vector3(0, 0, 1), 1.2)
		_check("walking at a split log by the woodpile, he's stopped at it (%.2f m from its middle); no bucket there (%d)"
			% [gap, buckets], gap > 0.15 and gap < 0.6 and buckets == 0, gap)
	else:
		_check("a split log by the woodpile is solid to him", false, "not found")
	_finish()


func _finish() -> void:
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

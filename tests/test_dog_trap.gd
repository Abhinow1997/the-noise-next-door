extends SceneTree
## Task 7, "Give the dogs a time-out" (CHANGE-BRIEF.md, revised 19 Dec 2026: "task 7, two dogs shut in the yards";
## the author: "remove the big dog and we work with 2 dogs and trap the dog in one lot each", and of their options,
## "Lots 1 and 2", "Lead it in, loop out"), through the real game from F1's city start, with real input (the keys as
## input events), the traffic and the arrival held off. It checks:
##   - the task: on the town's list, its name 4 to 7 words and its hint 5 at most; the van the finale's only task;
##   - lots 1 and 2's gates standing open into their yards, solid on the fences' layer, lots 3 and 4 as before;
##   - no E at a gate with no dog behind it;
##   - the tiny dog chasing him into lot 2, round the birdbath and out: E shows only once he's out in the lane; he
##     waits, and the dog's out after him before he kicks it: E's gone, the gate still open;
##   - again, E the tick it shows: the gate swings shut behind him over SWING, its collider off as it swings, a clang
##     heard SHUT_HEARD; the tiny dog's shut in, behind the gate, barking at it (heard 10 m);
##   - it stays: 5 s on behind the gate, barking; the gate solid: walking at it from the lane, he's stopped;
##   - the sausage dog following his trail into lot 1 and round it, him running it ahead of it: E while it's in the yard,
##     and it's shut in;
##   - both shut in: task 7 ticks, with its chime, the pack's done, and nothing's after him.
## Run it from the project folder:
##   bash scripts/run-test.sh test_dog_trap.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 19 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const CityTasks := preload("res://scripts/city_tasks.gd")
const Dogs := preload("res://scripts/dogs.gd")
const Dog := preload("res://scripts/dog.gd")
const DogTrap := preload("res://scripts/dog_trap.gd")
const Town := preload("res://scripts/town.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## Out of everyone's way, in the car park.
const AWAY := Vector2(40.0, 8.0)
## Into lot 2 by its gate, round the birdbath and back to the gateway: the tiny dog's run.
const LOT2_LOOP := [Vector2(64.5, -2.5), Vector2(64.5, -6.5), Vector2(67.2, -8.0), Vector2(66.5, -10.6),
	Vector2(64.0, -10.6), Vector2(63.0, -8.0), Vector2(64.4, -5.5)]
## Into lot 1 by its gate and round its south end, away from its bin: the sausage dog's walk.
const LOT1_LOOP := [Vector2(52.5, -1.0), Vector2(52.5, -6.8), Vector2(55.5, -6.8), Vector2(55.5, -5.0),
	Vector2(53.4, -5.0), Vector2(52.6, -3.4)]

var level: Node
var player: Player
var dogs: Dogs
var trap: DogTrap
var tasks: CityTasks
var folk: Node
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Task 7, the dogs shut in the yards: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame


func _secs(s: float) -> int:
	return int(round(s * Engine.physics_ticks_per_second))


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _load_city() -> void:
	Highway.held_off = true
	CityArrival.held_off = true
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	player = level.get("player")
	dogs = level.get("dogs")
	trap = level.get("dog_trap")
	tasks = level.get("tasks")
	folk = level.get("town_folk")


func _event(action: String, down: bool, strength := 1.0) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	ev.strength = strength
	Input.parse_input_event(ev)


func _tap(action: String) -> void:
	_event(action, true)
	await _wait(2)
	_event(action, false)


func _move(way: Vector2) -> void:
	for action: String in MOVES:
		_event(action, false)
	if way == Vector2.ZERO:
		return
	var keys := Vector3(way.x, 0.0, way.y).normalized().rotated(Vector3.UP, -level.camera.global_rotation.y)
	if keys.x > 0.01:
		_event("move_right", true, keys.x)
	elif keys.x < -0.01:
		_event("move_left", true, -keys.x)
	if keys.z > 0.01:
		_event("move_back", true, keys.z)
	elif keys.z < -0.01:
		_event("move_forward", true, -keys.z)


func _stand(at: Vector2, toward: Vector2) -> void:
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(3)


## Steering him to `to`, the keys set every few ticks, as a player's would be.
func _go_to(to: Vector2, most := 4.0, near := 0.3) -> void:
	for i in _secs(most):
		var d := to - _v2(player.global_position)
		if d.length() < near:
			break
		if i % 3 == 0:
			_move(d.normalized())
		await physics_frame


func _until(done: Callable, most: float) -> float:
	for i in _secs(most):
		if done.call():
			return float(i) / Engine.physics_ticks_per_second
		await physics_frame
	return -1.0


## `dog` after him by its own sense, from `at` facing `facing`, the pack's word of him where he is; the other dog
## waiting where it is, out of the way.
func _set_on(dog: Dog, at: Vector3, facing: float) -> void:
	for other: Dog in dogs.loose_dogs():
		if other != dog:
			other.wait_here()
	dogs.state = Dogs.State.HUNT
	dogs.bay_at = Vector3.INF
	dog.put(at, facing)
	dogs.tell(player.global_position)
	dog.hunt()


func _noises_since(from: int, radius: float) -> Array:
	var out := []
	for i in range(from, folk.heard_log.size()):
		if absf(float(folk.heard_log[i][2]) - radius) < 0.01:
			out.append(folk.heard_log[i])
	return out


func _run() -> void:
	await _load_city()
	if trap == null or dogs == null:
		_check("the city builds the trap and the dogs", false, "%s %s" % [trap, dogs])
		_finish()
		return
	var tiny: Dog = dogs.tiny
	var sausage: Dog = dogs.sausage

	# --- The task, and the gates ---
	var task: Dictionary = {}
	for t: Dictionary in tasks.list:
		if t.id == "dogs":
			task = t
	var words: int = String(task.get("text", "")).split(" ", false).size()
	var hint_words: int = String(task.get("hint", "")).split(" ", false).size()
	_check("task 7 on the town's list: \"%s\" (%d words), \"%s\" (%d); the van the finale's only task" % [
		task.get("text", ""), words, task.get("hint", ""), hint_words], not task.is_empty() and task.get("town", false)
		and words >= 4 and words <= 7 and hint_words <= 5 and CityTasks.FINALE.size() == 1
		and CityTasks.FINALE[0].id == "van", CityTasks.FINALE.map(func(t: Dictionary) -> String: return t.id))
	var gates_ok := trap.gates.size() == 2
	var gate_at := []
	for lot in trap.gates.size():
		var g: StaticBody3D = trap.gates[lot]
		var hinge := g.global_position
		gate_at.append([_v2(hinge).snapped(Vector2(0.01, 0.01)), snappedf(g.rotation.y, 0.01)])
		gates_ok = gates_ok and absf(g.rotation.y - Town.LOT_GATE_OPEN) < 0.001 \
			and (g.collision_layer & ChaseLane.BARRIER_LAYER) != 0 and absf(hinge.z - Town.YARD_Z.y) < 0.1 \
			and hinge.x > Town.YARD_FENCES[lot] and hinge.x < Town.YARD_FENCES[lot + 1] \
			and absf(hinge.x - (float(Town.LOT_WAYS[lot][0]) - float(Town.LOT_WAYS[lot][1]) * 0.5)) < 0.1
	_check("lots 1 and 2's gates stand open into their yards, solid on the fences' layer", gates_ok, gate_at)
	await _stand(Vector2(64.5, -3.4), Vector2(64.5, -1.0))
	_check("no E at a gate with no dog behind it: the dogs asleep in lots 3 and 4", not trap.takes[1].usable_by(player)
		and not trap.can_shut(1) and dogs.state == Dogs.State.ASLEEP, dogs.state)

	# --- The tiny dog after him into lot 2, round the birdbath and out: too late ---
	dogs.wake("the test")
	await _wait(3)
	sausage.put(Vector3(88.0, 0, 0.6), 0.0)
	await _stand(Vector2(62.0, -1.0), Vector2(70.0, -1.0))
	_set_on(tiny, Vector3(58.5, 0, -1.0), -PI / 2.0)
	var seen := await _until(func(): return tiny.doing == "chase", 1.0)
	_event("run", true)
	var in_yard_e := false
	for p: Vector2 in LOT2_LOOP:
		for i in _secs(4.0):
			var d := p - _v2(player.global_position)
			if d.length() < 0.3:
				break
			if i % 3 == 0:
				_move(d.normalized())
			await physics_frame
			in_yard_e = in_yard_e or (player.global_position.z < Town.YARD_Z.y - 0.3 and trap.takes[1].usable_by(player))
	_move(Vector2(0, 1))
	var shown_at := await _until(func(): return trap.takes[1].usable_by(player), 1.0)
	var him_z := player.global_position.z
	var gap := _v2(player.global_position - tiny.global_position).length()
	var dog_inside := trap.in_yard(1, tiny.global_position)
	var gone := await _until(func(): return not trap.in_yard(1, tiny.global_position), 1.5)
	var no_e: bool = not trap.takes[1].usable_by(player) and not trap.can_shut(1)
	_check("the tiny dog after him into lot 2, round the birdbath and out: no E in the yard; out in the lane, E shows, "
		+ "the dog behind him in the yard", seen >= 0.0 and not in_yard_e and shown_at >= 0.0
		and him_z >= Town.YARD_Z.y and dog_inside and dogs.corners == 0,
		"his middle %.2f m past the fence, the dog %.2f m behind him" % [him_z - Town.YARD_Z.y, gap])
	_check("too late: the dog's out after him; E's gone, the gate still open", gone >= 0.0 and no_e
		and not trap.shut[1] and absf(trap.gates[1].rotation.y - Town.LOT_GATE_OPEN) < 0.001,
		"out %.2f s after E showed" % (gone + 0.0))
	_move(Vector2.ZERO)
	_event("run", false)
	tiny.wait_here()

	# --- Again, E the tick it shows ---
	await _stand(Vector2(62.0, -1.0), Vector2(70.0, -1.0))
	_set_on(tiny, Vector3(58.5, 0, -1.0), -PI / 2.0)
	await _until(func(): return tiny.doing == "chase", 1.0)
	_event("run", true)
	for p: Vector2 in LOT2_LOOP:
		await _go_to(p)
	_move(Vector2(0, 1))
	await _until(func(): return trap.takes[1].usable_by(player), 1.0)
	var heard_from: int = folk.heard_log.size()
	var dog_z := tiny.global_position.z
	_event("grab", true)
	var swung := await _until(func(): return trap.shut[1], 0.5)
	_event("grab", false)
	_move(Vector2.ZERO)
	_event("run", false)
	var solid_during := false
	var t0 := 0.0
	var swing_time := -1.0
	for i in _secs(1.0):
		solid_during = solid_during or trap.gates[1].find_children("*", "CollisionShape3D", false, false).any(
			func(c: CollisionShape3D) -> bool: return not c.disabled) and trap.gates[1].rotation.y > 0.001
		if swing_time < 0.0 and trap.gates[1].rotation.y < 0.001:
			swing_time = t0
		await physics_frame
		t0 += 1.0 / Engine.physics_ticks_per_second
	var clangs := _noises_since(heard_from, DogTrap.SHUT_HEARD)
	var clang_ok := clangs.size() == 1 and _v2(clangs[0][1] - trap.gateway(1)).length() < 0.05
	_check("E the tick it shows: the gate swings shut behind him over SWING (0.4 s), not solid as it swings, a clang "
		+ "heard 6 m", swung >= 0.0 and absf(swing_time - DogTrap.SWING) < 0.04 and not solid_during and clang_ok
		and trap.shut[1], "shut in %.3f s, %d clang(s), the dog %.2f m past the fence as he kicked it" % [swing_time,
		clangs.size(), dog_z - Town.YARD_Z.y])
	var behind := await _until(func(): return tiny.anim.assigned_animation == "bark", 3.0)
	_check("the tiny dog's shut in: behind the gate, barking at it", tiny.state == Dog.State.SHUT and behind >= 0.0
		and tiny.global_position.z < Town.YARD_Z.y - 0.5 and trap.in_yard(1, tiny.global_position)
		and dogs.state == Dogs.State.HUNT and dogs.events.any(func(e: Array) -> bool: return e[1] == "tiny shut in"),
		"at %s" % _v2(tiny.global_position).snapped(Vector2(0.01, 0.01)))
	heard_from = folk.heard_log.size()
	await _wait(_secs(5.0))
	var barks := _noises_since(heard_from, 10.0).size()
	_check("5 s on it's still there, barking at the gate (heard 10 m)", tiny.state == Dog.State.SHUT
		and trap.in_yard(1, tiny.global_position) and tiny.global_position.z < Town.YARD_Z.y - 0.5 and barks >= 5,
		"%d barks" % barks)
	await _stand(Vector2(64.5, -2.6), Vector2(64.5, -6.0))
	_move(Vector2(0, -1))
	await _wait(_secs(1.5))
	_move(Vector2.ZERO)
	_check("the gate solid: walking at it from the lane, he's stopped", player.global_position.z > Town.YARD_Z.y,
		"his middle at z %.2f" % player.global_position.z)

	# --- The sausage dog on his trail into lot 1 ---
	# On the dogs' patch (since 19 Dec 2026, "the dogs keep to the houses' lane and the park"), from x 50.5.
	await _stand(Vector2(52.0, -1.0), Vector2(52.5, -1.0))
	_set_on(sausage, Vector3(50.6, 0, -1.0), -PI / 2.0)
	# It trots 2.2 m/s on his trail, faster than his walk: he runs it.
	_event("run", true)
	for p: Vector2 in LOT1_LOOP:
		await _go_to(p, 6.0, 0.2)
	_move(Vector2.ZERO)
	_event("run", false)
	await _stand(Vector2(52.6, -3.4), Vector2(52.6, -1.0))
	var deep := await _until(func(): return _deep_in(0, sausage), 10.0)
	var following := sausage.doing == "follow"
	var shown := trap.takes[0].usable_by(player)
	var chimes_before: int = level.sound_counts.get("SFX-TASK-DONE", 0)
	await _tap("grab")
	await _wait(_secs(1.0))
	_check("the sausage dog follows his trail into lot 1 and round it, him running ahead; E, standing just out of the "
		+ "gate, shuts it in",
		deep >= 0.0 and following and shown and trap.shut[0] and sausage.state == Dog.State.SHUT
		and trap.in_yard(0, sausage.global_position), "in the yard %.2f s on, %s" % [deep, sausage.doing])
	var done := false
	for t: Dictionary in tasks.list:
		if t.id == "dogs":
			done = t.done
	var chimed: int = level.sound_counts.get("SFX-TASK-DONE", 0) - chimes_before
	_check("both shut in: task 7 ticks, with its chime, the pack's done, and nothing's after him", done and chimed == 1
		and dogs.state == Dogs.State.SHUT and dogs.loose_dogs().is_empty()
		and dogs.events.any(func(e: Array) -> bool: return e[1] == "all shut in") and not player.keys_held,
		"the pack %s, %d chime(s)" % [Dogs.State.keys()[dogs.state], chimed])
	await _stand(Vector2(50.0, -1.0), Vector2(70.0, -1.0))
	var corners: int = dogs.corners
	await _go_to(Vector2(68.0, -1.0), 10.0)
	_move(Vector2.ZERO)
	_check("he walks the lane past both gates: they bark behind them, and neither gets out", dogs.corners == corners
		and trap.in_yard(0, sausage.global_position) and trap.in_yard(1, tiny.global_position)
		and sausage.state == Dog.State.SHUT and tiny.state == Dog.State.SHUT, "%d corners" % (dogs.corners - corners))

	print("The pack's decisions: %s" % [dogs.events.map(func(e: Array) -> String: return "%s at %d" % [e[1], e[0]])])
	print("The trap's: %s" % [trap.events.map(func(e: Array) -> String: return "%s at %d" % [e[1], e[0]])])
	_finish()


## True if `dog` is in lot `lot`'s yard, 1.5 m in from its fence.
func _deep_in(lot: int, dog: Dog) -> bool:
	return trap.in_yard(lot, dog.global_position) and dog.global_position.z < Town.YARD_Z.y - 1.5


func _finish() -> void:
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

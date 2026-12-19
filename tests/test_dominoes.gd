extends SceneTree
## Level 2's domino bins, task 6 (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase 4 of the city builds, its first piece,
## the domino bins"), through the real game from F1's city start, with real input (the keys as input events), the
## traffic and the arrival held off. It checks:
##   - the row: five wheelie bins, 1.05 m high, along the back lane's north edge in front of lot 3's fence, solid, the
##     town's walkways round them;
##   - walking into them, he's stopped, and they stand;
##   - the shove's E shows only at the first, from its west side, not at the fifth;
##   - E let go of short of SHOVE, they stand;
##   - E held SHOVE at the first: up on his hind legs, his front paws on it (his `push`), and over they go;
##   - the fifth flat on the lane OVER after his shove, within a tick, each before it leaning on the next, and task 6
##     ticked on that tick, with its chime;
##   - never through each other, measured from their bodies on every tick;
##   - five clangs, sharp, heard HEARD round: an ear 13.6 to 13.7 m off hears all five, one 14.2 to 14.3 m off none;
##   - down, solid, and the shove gone; they stay down.
## Run it from the project folder:
##   bash scripts/run-test.sh test_dominoes.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 17 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const LaneBins := preload("res://scripts/lane_bins.gd")
const Interactable := preload("res://scripts/interactable.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## Where he stands to shove: west of the first, facing east; and east of the fifth, facing west.
const WEST_OF := Vector2(71.15, -3.65)
const EAST_OF := Vector2(76.05, -3.6)
## The two ears: one within HEARD of every clang, one past it.
const NEAR_EAR := Vector3(74.4, 0.0, 10.0)
const FAR_EAR := Vector3(74.4, 0.0, 10.6)


## Something that hears, as one of the town's people does (town_folk.gd `noise` calls `hear()`).
class Ear extends Node3D:
	var heard := 0
	var sharp := 0

	func hear(_at: Vector3, is_sharp: bool) -> void:
		heard += 1
		if is_sharp:
			sharp += 1


var level: Node
var city: Node3D
var player: Player
var bins: LaneBins
var folk: Node
var tasks
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's domino bins: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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
	city = level.get("city")
	player = level.get("player")
	folk = level.get("town_folk")
	tasks = level.get("tasks")
	bins = city.get("lane_bins") if city else null
	if tasks:
		tasks.reveal()


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _move(way: Vector2) -> void:
	for action: String in MOVES:
		_event(action, false)
	if way == Vector2.ZERO:
		return
	var keys := Vector3(way.x, 0.0, way.y).normalized().rotated(Vector3.UP, -level.camera.global_rotation.y)
	if keys.x > 0.01:
		_press_strength("move_right", keys.x)
	elif keys.x < -0.01:
		_press_strength("move_left", -keys.x)
	if keys.z > 0.01:
		_press_strength("move_back", keys.z)
	elif keys.z < -0.01:
		_press_strength("move_forward", -keys.z)


func _press_strength(action: String, strength: float) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	ev.strength = strength
	Input.parse_input_event(ev)


func _stand(at: Vector2, toward: Vector2) -> void:
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(3)


## Walks him along `way` (level) for `secs`; where he got to.
func _walk(way: Vector2, secs: float) -> Vector2:
	_move(way)
	await _wait(_secs(secs))
	_move(Vector2.ZERO)
	await _wait(3)
	return _v2(player.global_position)


## The key prompts' nearest job (camp_input.gd), or null.
func _nearest() -> Interactable:
	var input := level.get_children().filter(func(n): return n.has_method("_nearest"))
	return input[0].call("_nearest") if not input.is_empty() else null


## Each bin's outline side on (x, up), from its collider's place: its four corners, as its body has it now.
func _outlines() -> Array:
	var out := []
	for body: StaticBody3D in bins.bins:
		var col := body.get_child(0) as CollisionShape3D
		var size: Vector3 = (col.shape as BoxShape3D).size
		var xf := col.global_transform
		var poly := PackedVector2Array()
		for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var p := xf * Vector3(c.x * size.x * 0.5, c.y * size.y * 0.5, 0.0)
			poly.append(Vector2(p.x, p.y))
		out.append(poly)
	return out


## How far two outlines go into each other (m), the least push apart along their sides' normals; 0 if they don't.
static func _depth(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var least := INF
	for poly: PackedVector2Array in [a, b]:
		for i in 4:
			var edge := poly[(i + 1) % 4] - poly[i]
			var axis := Vector2(-edge.y, edge.x).normalized()
			var a_lo := INF
			var a_hi := -INF
			var b_lo := INF
			var b_hi := -INF
			for p in a:
				a_lo = minf(a_lo, axis.dot(p))
				a_hi = maxf(a_hi, axis.dot(p))
			for p in b:
				b_lo = minf(b_lo, axis.dot(p))
				b_hi = maxf(b_hi, axis.dot(p))
			var d := minf(a_hi - b_lo, b_hi - a_lo)
			if d <= 0.0:
				return 0.0
			least = minf(least, d)
	return least


## Each bin's angle over, from its body (degrees).
func _overs() -> Array:
	return bins.bins.map(func(b): return snappedf(rad_to_deg(-b.rotation.z), 0.1))


func _run() -> void:
	await _load_city()
	if bins == null or folk == null or tasks == null:
		_check("F1's city start builds the domino bins, the town's people and the tasks", false,
			"bins %s, folk %s, tasks %s" % [bins, folk, tasks])
		_finish()
		return
	# --- The row ---
	var row_ok := bins.bins.size() == 5 and is_equal_approx(LaneBins.BIN.y, 1.05)
	var feet := []
	for i in bins.bins.size():
		var col := bins.bins[i].get_child(0) as CollisionShape3D
		var mid := col.global_position
		feet.append("%.2f" % mid.x)
		row_ok = row_ok and bins.bins[i].collision_layer & 1 != 0 and absf(mid.z - LaneBins.ROW_Z) < 0.01 \
			and mid.x > 70.5 and mid.x < 80.5 and mid.z - LaneBins.BIN.z * 0.5 > -4.2 and absf(mid.y - 0.525) < 0.01
	_check("the row: five wheelie bins 1.05 m high, along the lane's north edge in front of lot 3, solid", row_ok,
		"middles x %s, z %.2f" % [", ".join(feet), LaneBins.ROW_Z])
	var map := city.get_world_3d().navigation_map
	var path := NavigationServer3D.map_get_path(map, Vector3(70.0, 0.0, -1.0), Vector3(77.0, 0.0, -1.0), true)
	var nearest_bin := INF
	for p: Vector3 in path:
		nearest_bin = minf(nearest_bin, p.z - (LaneBins.ROW_Z + LaneBins.BIN.z * 0.5))
	# Between them and lot 3's fence (z -4.2): the walkways' nearest point to there is in the lane or in the yard, not
	# in the strip behind them.
	var behind := NavigationServer3D.map_get_closest_point(map, Vector3(73.5, 0.0, -4.05))
	var in_strip := behind.z > -4.2 and behind.z < LaneBins.ROW_Z + LaneBins.BIN.z * 0.5 and behind.x > 71.6 \
		and behind.x < 75.4
	_check("the town's walkways go round them, none behind them", path.size() > 1 and nearest_bin > 0.1
		and not in_strip, "a way along the lane at least %.2f m clear; the nearest point to behind the middle one "
		% nearest_bin + "at (%.2f, %.2f)" % [behind.x, behind.z])
	# --- Walking into them ---
	await _stand(Vector2(73.5, -1.8), Vector2(73.5, -3.6))
	var at := await _walk(Vector2(0, -1), 1.5)
	_check("walking into the row from the lane, he's stopped at it, and they stand", at.y > LaneBins.ROW_Z
		+ LaneBins.BIN.z * 0.5 and at.y < LaneBins.ROW_Z + LaneBins.BIN.z * 0.5 + 0.3 and not bins.toppling
		and _overs().all(func(a): return a == 0.0), "stopped at z %.2f, over %s" % [at.y, _overs()])
	# --- The shove's E ---
	await _stand(EAST_OF, EAST_OF + Vector2(-1, 0))
	var at_fifth := _nearest()
	await _stand(WEST_OF, WEST_OF + Vector2(1, 0))
	var at_first := _nearest()
	_check("the shove's E shows at the first, from its west side, and not at the fifth", at_first == bins.shove
		and at_fifth != bins.shove, "at the first %s, at the fifth %s" % [at_first, at_fifth])
	# --- E let go of short ---
	_event("grab", true)
	await _wait(_secs(1.0))
	var reared := player.model.pushing
	_event("grab", false)
	await _wait(_secs(1.0))
	_check("E held 1 s and let go of, short of SHOVE: up on his hind legs, and they stand", reared
		and not bins.toppling and _overs().all(func(a): return a == 0.0) and bins.shove.progress < 1.0,
		"reared %s, toppling %s, the shove %.2f" % [reared, bins.toppling, bins.shove.progress])
	# --- E held SHOVE ---
	var ear_near := Ear.new()
	ear_near.name = "NearEar"
	ear_near.position = NEAR_EAR
	city.add_child(ear_near)
	var ear_far := Ear.new()
	ear_far.name = "FarEar"
	ear_far.position = FAR_EAR
	city.add_child(ear_far)
	folk.people.append(ear_near)
	folk.people.append(ear_far)
	var chimes0: int = level.sound_counts.get("SFX-TASK-DONE", 0)
	var heard0: int = folk.heard_log.size()
	await _stand(WEST_OF, WEST_OF + Vector2(1, 0))
	await _wait(_secs(2.5))
	var start: float = bins.shove.progress
	_event("grab", true)
	# Counted from when the game has the press (at 30 fps a key reaches it a tick or two late), to the tick they go.
	var waited := 0
	var held := 0
	var push_clip := false
	while not bins.toppling and waited < _secs(3.0):
		await physics_frame
		waited += 1
		if held > 0 or bins.shove.working or bins.toppling:
			held += 1
		if player.model.pushing and player.model._anim.assigned_animation == "push":
			push_clip = true
	_event("grab", false)
	var held_s := float(held) / Engine.physics_ticks_per_second
	# What's left of SHOVE after the first try's fall back.
	var want := LaneBins.SHOVE * (1.0 - start)
	_check("E held at the first: up on his hind legs, his front paws on it (his push), and over they go as E's held "
		+ "SHOVE", bins.toppling and push_clip and absf(held_s - want) <= 2.5 / Engine.physics_ticks_per_second,
		"over after %.3f s held, %.3f s of SHOVE left after the first try; his push %s" % [held_s, want, push_clip])
	# --- Over ---
	var ticks := 0
	var deepest := 0.0
	var deepest_at := ""
	var ticked_at := -1
	while not bins.down and ticks < _secs(3.0):
		await physics_frame
		ticks += 1
		var lines := _outlines()
		for i in 4:
			var d := _depth(lines[i], lines[i + 1])
			if d > deepest:
				deepest = d
				deepest_at = "%d and %d, tick %d" % [i + 1, i + 2, ticks]
		if ticked_at < 0 and tasks.is_done("dominoes"):
			ticked_at = ticks
	var over_s := float(ticks) / Engine.physics_ticks_per_second
	var overs := _overs()
	# The chime follows the tick in main.gd's frame (one a frame, however many tick together).
	await process_frame
	await process_frame
	var leaning: bool = overs[4] == 90.0 and range(4).all(func(i): return overs[i] > 30.0 and overs[i] < 60.0)
	_check("the fifth flat on the lane OVER after his shove, within a tick, each before it leaning on the next",
		bins.down and absf(over_s - LaneBins.OVER) <= 1.5 / Engine.physics_ticks_per_second and leaning,
		"down %.3f s on, over %s" % [over_s, overs])
	_check("task 6 ticked as the fifth's down, on that tick, with its chime", ticked_at == ticks
		and level.sound_counts.get("SFX-TASK-DONE", 0) == chimes0 + 1, "ticked on tick %d of %d, %d chimes"
		% [ticked_at, ticks, level.sound_counts.get("SFX-TASK-DONE", 0) - chimes0])
	_check("never through each other, from their bodies on every tick (1 cm at most)", deepest <= 0.01,
		"deepest %.4f m (%s)" % [deepest, deepest_at] if deepest > 0.0 else "never touching deeper than 0")
	var clangs: Array = folk.heard_log.slice(heard0).filter(func(e): return is_equal_approx(e[2], LaneBins.HEARD))
	_check("five clangs, each sharp, heard HEARD round: as each reaches the next, and as the fifth hits the lane",
		clangs.size() == 5 and clangs.all(func(e): return e[3]) and bins.clangs.size() == 5
		and bins.clangs[4] == ticks, "%d clangs at ticks %s, sharp %s" % [clangs.size(), bins.clangs,
		clangs.map(func(e): return e[3])])
	var d_near: Array = clangs.map(func(e): return snappedf(_v2(e[1]).distance_to(_v2(NEAR_EAR)), 0.01))
	var d_far: Array = clangs.map(func(e): return snappedf(_v2(e[1]).distance_to(_v2(FAR_EAR)), 0.01))
	_check("an ear within HEARD of each clang hears all five, sharp; one just past it, none", ear_near.heard == 5
		and ear_near.sharp == 5 and ear_far.heard == 0, "near (%s m) heard %d, far (%s m) heard %d"
		% [d_near, ear_near.heard, d_far, ear_far.heard])
	folk.people.erase(ear_near)
	folk.people.erase(ear_far)
	# --- Down ---
	await _stand(Vector2(75.8, -1.8), Vector2(75.8, -3.6))
	at = await _walk(Vector2(0, -1), 1.5)
	_check("down, the fifth still solid: walking into it from the lane, he's stopped", at.y > LaneBins.ROW_Z
		+ LaneBins.BIN.z * 0.5 and at.y < LaneBins.ROW_Z + LaneBins.BIN.z * 0.5 + 0.3,
		"stopped at z %.2f" % at.y)
	await _stand(WEST_OF, WEST_OF + Vector2(1, 0))
	var after := _nearest()
	var overs_before := _overs()
	_event("grab", true)
	await _wait(_secs(2.0))
	_event("grab", false)
	await _wait(_secs(3.0))
	_check("down, the shove's gone and they stay down, the task once", after != bins.shove and _overs()
		== overs_before and tasks.is_done("dominoes") and level.sound_counts.get("SFX-TASK-DONE", 0) == chimes0 + 1,
		"E at the first %s, over %s" % [after, _overs()])
	_finish()


func _finish() -> void:
	for action: String in MOVES + ["grab"]:
		_event(action, false)
	if _failed == 0:
		print("RESULT: all checks passed (%d checks)" % _checks)
	else:
		print("RESULT: %d of %d checks failed" % [_failed, _checks])
	quit(1 if _failed > 0 else 0)

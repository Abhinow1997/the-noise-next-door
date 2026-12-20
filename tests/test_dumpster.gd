extends SceneTree
## Level 2's diner yard: the cook, his trash run and the dumpster, task 1 (CHANGE-BRIEF.md, revised 17 Dec 2026: "what
## phase 3 of the city builds, its first piece, the cook and the dumpster"), through the real game from F1's city start,
## with real input (the keys as input events), the traffic and the arrival held off. It checks:
##   - the yard: the dumpster and its two crates hop-ups, its screen, and the town's walkways round them; the cook in his
##     apron and paper hat, inside at the back door, one of the town's people; his catch on the flat (player.gd `slope`);
##   - the lid up from the start (since 18 Dec 2026, "the dumpster open by default"): before the cook's first run, F onto
##     a crate and the rim, and he's in;
##   - his runs on their timetable: none before FIRST_RUN, the first on its tick, the next RUN_EVERY on; each run's beats,
##     two bags in, no propping and no slam, back inside; the lid never shut, from Level 2's start to the end;
##   - getting in: F onto a crate, F onto the rim, in, hidden, his eyes over the front rim;
##   - out by a move key, always over the front;
##   - task 1: E held DIG in it, the task ticks, he's out over the front with the half-eaten cheeseburger in his jaws,
##     and the cook didn't see him;
##   - the bag landing on him: thrown out, the cook after him; caught, he drops the burger, keeps the beanie, and the cook
##     takes it back in;
##   - hearing: his laugh by the cook out on his run turns him to it, where he stands; inside, he hears nothing.
## Run it from the project folder:
##   bash scripts/run-test.sh test_dumpster.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 17 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")
const Diner := preload("res://scripts/diner.gd")
const Cook := preload("res://scripts/cook.gd")
const CookWear := preload("res://scripts/cook_wear.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const WornBeanie := preload("res://scripts/worn_beanie.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## Where he waits for the cook to go in: out of the cook's sight, south-west of the screen's opening; and in front of the
## second crate, facing it.
const WAIT_AT := Vector2(36.2, -5.6)
const CRATE_FRONT := Vector2(38.15, -6.75)

var level: Node
var city: Node3D
var player: Player
var diner: Diner
var cook: Cook
var folk: Node
var tasks
var _checks := 0
var _failed := 0
## Physics ticks the dumpster's lid wasn't up, from the city's start (`_watch_lid`).
var _lid_down := 0


func _initialize() -> void:
	print("Level 2's diner yard: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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
	if level:
		level.queue_free()
		await process_frame
	Highway.held_off = true
	CityArrival.held_off = true
	# His coffee break (since 19 Dec 2026, cook.gd) held off: this measures his trash runs as they were, with no break
	# after his first (tests/test_donut.gd has the break).
	Cook.breaks_held_off = true
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	cook = level.get("cook")
	folk = level.get("town_folk")
	tasks = level.get("tasks")
	diner = city.get("diner") if city else null
	if tasks:
		tasks.reveal()


## Presses or lets go of `action` as an input event, as a key does.
func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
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


## Walks him toward `to` (level) for at most `most` seconds, or till he's within 0.25 m of it; then stops.
func _walk_to(to: Vector2, most := 4.0) -> void:
	for i in _secs(most):
		var d := to - _v2(player.global_position)
		if d.length() < 0.25:
			break
		if i % 6 == 0:
			_move(d.normalized())
		await physics_frame
	_move(Vector2.ZERO)
	await _wait(2)


## Waits till `done` is true, at most `most` seconds; how long it took (s), or -1.
func _until(done: Callable, most: float) -> float:
	for i in _secs(most):
		if done.call():
			return float(i) / Engine.physics_ticks_per_second
		await physics_frame
	return -1.0


## The cook's apron or paper cap: one mesh of that name, skinned on his own skeleton, so it moves with his bones
## (cook_wear.gd; till 17 Dec 2026 boxes on his chest and head bones).
func _worn(wear: String) -> bool:
	var skeletons := cook.model.find_children("*", "Skeleton3D", true, false)
	var found := cook.find_children(wear, "MeshInstance3D", true, false)
	if skeletons.is_empty() or found.size() != 1:
		return false
	var mi: MeshInstance3D = found[0]
	return mi.skin != null and mi.get_parent() == skeletons[0] and mi.get_node_or_null(mi.skeleton) == skeletons[0]


## His clothes: the low-poly man's body in the cook's whites (cook_wear.gd CLOTHES).
func _in_whites() -> bool:
	for mi: MeshInstance3D in cook.model.find_children("*", "MeshInstance3D", true, false):
		for s in mi.get_surface_override_material_count():
			var mat := mi.get_surface_override_material(s) as BaseMaterial3D
			if mat and mat.resource_name == CookWear.BODY and mat.albedo_texture == CookWear.CLOTHES:
				return true
	return false


## Up onto the second crate and onto the dumpster's rim, F each time, facing north from in front of the crate; his
## highest feet after each.
func _climb_in() -> Array:
	await _stand(CRATE_FRONT, CRATE_FRONT + Vector2(0, -1))
	await _tap("jump")
	var on_crate := 0.0
	for i in _secs(0.6):
		await physics_frame
		on_crate = maxf(on_crate, player.global_position.y)
		if i > 4 and not player.is_hopping() and player.is_on_floor():
			break
	await _wait(2)
	await _tap("jump")
	var on_rim := 0.0
	for i in _secs(0.9):
		await physics_frame
		on_rim = maxf(on_rim, player.global_position.y)
		if player.hiding_in != null or (i > 4 and not player.is_hopping() and player.is_on_floor()):
			break
	return [on_crate, on_rim]


func _watch_lid() -> void:
	if diner and not diner.lid_up:
		_lid_down += 1


func _run() -> void:
	await _load_city()
	if diner == null or cook == null or folk == null:
		_check("F1's city start builds the diner's yard, the cook and the town's people", false,
			"diner %s, cook %s, folk %s" % [diner, cook, folk])
		_finish()
		return
	physics_frame.connect(_watch_lid)
	# --- The yard ---
	var hop_ups: bool = diner.dumpster.is_in_group("hop_up") and diner.crates.size() == 2 \
		and diner.crates.all(func(c): return c.is_in_group("hop_up"))
	var tops := "rim %.2f, crates %.2f" % [Diner.RIM, Diner.CRATE.y]
	_check("the yard: the dumpster (rim 1.2 m) and its two crates (0.5 m) hop-ups, its screen solid", hop_ups
		and is_equal_approx(Diner.RIM, 1.2) and is_equal_approx(Diner.CRATE.y, 0.5)
		and diner.get_node_or_null("DumpsterScreen") != null, tops)
	var path := NavigationServer3D.map_get_path(city.get_world_3d().navigation_map, Vector3(33.0, 0.0, -5.5),
		Cook.SPOT, true)
	var through := false
	var box := Rect2(Diner.DUMPSTER.position - Vector2(0.15, 0.15), Diner.DUMPSTER.size + Vector2(0.3, 0.3))
	var screen := Rect2(Diner.SCREEN.position, Diner.SCREEN.size)
	for i in path.size() - 1:
		for k in 10:
			var p := _v2(path[i].lerp(path[i + 1], k / 10.0))
			through = through or box.has_point(p) or (screen.has_point(p) and p.y < Diner.SCREEN.end.y - 0.4)
	var path_end := _v2(path[path.size() - 1]) if not path.is_empty() else Vector2(INF, INF)
	_check("the town's walkways go round the dumpster and its screen: from the yard's west end to the cook's spot",
		not path.is_empty() and not through and path_end.distance_to(_v2(Cook.SPOT)) < 0.4,
		"%d points, through %s, end %s" % [path.size(), through, path_end])
	var dressed := _worn("Apron") and _worn("PaperHat") and _in_whites()
	_check("the cook: the low-poly man in an apron and paper hat, inside at the back door, one of the town's people",
		dressed and cook.inside and not cook.visible and _v2(cook.global_position).distance_to(_v2(Cook.DOOR)) < 0.1
		and cook in folk.people and cook.anim != null, "dressed %s (apron %s, cap %s, whites %s), inside %s at %s"
		% [dressed, _worn("Apron"), _worn("PaperHat"), _in_whites(), cook.inside, _v2(cook.global_position)])
	# His catch on the flat: in the city his leap doesn't read Level 1's slope (player.gd `slope`).
	await _stand(Vector2(70.0, -1.0), Vector2(72.0, -1.0))
	player.startle(Vector3(69.0, 0.0, -1.0))
	var hop_to: Transform3D = player.get("_hop_to")
	await _wait(_secs(0.6))
	_check("caught in the city, his leap lands on the flat, not on Level 1's slope (x 70 is the run's slope there)",
		not player.slope and absf(hop_to.origin.y - 0.02) < 0.05 and hop_to.origin.x > 71.0
		and absf(player.global_position.y) < 0.05, "lands at (%.2f, %.2f), y now %.2f" % [hop_to.origin.x,
		hop_to.origin.y, player.global_position.y])

	# --- Inside, he hears nothing ---
	await _stand(Vector2(40.5, -8.0), Vector2(40.5, -6.0))
	await _tap("chitter")
	await _wait(3)
	var heard_inside: bool = folk.heard_log.size() > 0 and "Cook" in folk.heard_log[-1][4]
	_check("inside, his laugh by the back door is in the cook's earshot, and he hears nothing", heard_inside
		and cook.inside and cook.state == TownPerson.State.JOB, TownPerson.State.keys()[cook.state])

	# --- Open by default: in before the cook's first run ---
	var before_run: Array = await _climb_in()
	var in_early := await _until(func(): return player.hiding_in == diner.spot, 1.0)
	_check("open by default: before his first run (%.0f s in), F onto the crate (%.2f m) and the rim (%.2f m), and he's in"
		% [folk.clock, before_run[0], before_run[1]], in_early >= 0.0 and diner.lid_up and cook.runs == 0
		and VisionCone.hidden(player), "in %s, lid up %s, runs %d" % [player.hiding_in == diner.spot, diner.lid_up,
		cook.runs])
	await _wait(3)
	_move(Vector2.DOWN)
	await _until(func(): return player.hiding_in == null, 1.0)
	_move(Vector2.ZERO)
	await _until(func(): return not player.is_hopping(), 1.0)

	# --- His runs on their timetable ---
	await _stand(WAIT_AT, WAIT_AT + Vector2(0, -1))
	var waited: float = folk.clock
	var first := await _until(func(): return not cook.inside, Cook.FIRST_RUN + 2.0)
	var out_at: float = waited + first
	_check("his first run: inside till FIRST_RUN into Level 2 (%.0f s), out on its tick with a bag" % Cook.FIRST_RUN,
		first >= 0.0 and absf(out_at - Cook.FIRST_RUN) <= 1.5 / Engine.physics_ticks_per_second
		and cook.carrying != null and cook.runs == 1, "out at %.3f s" % out_at)
	var next_in: float = cook.next_run - out_at
	_check("the next run RUN_EVERY after this one started (50 to 70 s)", next_in >= Cook.RUN_EVERY.x
		and next_in <= Cook.RUN_EVERY.y, "%.2f s" % next_in)
	var at_spot := await _until(func(): return cook.run == Cook.Run.TOSS, 8.0)
	var cook_at := _v2(cook.global_position)
	_check("out at his spot outside the screen, the lid already up: no propping, he tosses the bag in", at_spot >= 0.0
		and cook_at.distance_to(_v2(Cook.SPOT)) < 0.25 and diner.lid_up, "%.2f s on, at %s" % [at_spot, cook_at])
	var first_bag := await _until(func(): return cook.bags_in == 1, 3.0)
	var went_in := await _until(func(): return cook.inside and cook.run == Cook.Run.FETCH, 5.0)
	_check("the first bag in, then back in through the back door for the next", first_bag >= 0.0 and went_in >= 0.0,
		"bag %.2f s, in %.2f s on" % [first_bag, went_in])

	# --- Getting in, while he's in for the next bag ---
	var heights: Array = await _climb_in()
	var hidden := await _until(func(): return player.hiding_in == diner.spot, 1.0)
	await _wait(2)
	_check("F onto the crate (%.2f m), F onto the rim (%.2f m): in, the lid up, out of sight, his eyes over the front rim"
		% [heights[0], heights[1]], heights[0] > Diner.CRATE.y - 0.05 and heights[1] > Diner.RIM - 0.05
		and hidden >= 0.0 and VisionCone.hidden(player) and diner.spot.peeking(),
		"in %s, hidden %s, eyes %s" % [player.hiding_in == diner.spot, VisionCone.hidden(player), diner.spot.peeking()])
	var input := level.get_children().filter(func(n): return n.has_method("_nearest"))
	var near = input[0].call("_nearest") if not input.is_empty() else null
	_check("in it, E's to dig: its E over the rim", near == diner.dig, near)

	# --- Task 1: E held DIG ---
	var e_at: float = folk.clock
	_event("grab", true)
	var dug := await _until(func(): return tasks.is_done("dumpster"), Diner.DIG + 1.0)
	var dug_in: float = folk.clock - e_at
	_event("grab", false)
	await _until(func(): return not player.is_hopping(), 1.0)
	var holding: bool = player.held != null and player.held == diner.burger and diner.burger.has_meta("town_loot")
	_check("task 1: E held DIG (%.0f s) in it ticks \"Order off the dumpster's secret menu\"" % Diner.DIG,
		dug >= 0.0 and absf(dug_in - Diner.DIG) <= 3.0 / Engine.physics_ticks_per_second, "%.3f s" % dug_in)
	_check("he comes up over the front with the half-eaten cheeseburger in his jaws, his to eat", holding
		and player.hiding_in == null and player.global_position.z > Diner.DUMPSTER.end.y + 0.3
		and diner.burger.is_in_group("food"), "burger in his jaws %s, at %s" % [player.held == diner.burger, _v2(player.global_position)])
	# Away before the cook's back out with the next bag, west behind the screen first; he never saw him.
	await _walk_to(Vector2(36.3, -6.9), 2.0)
	await _walk_to(WAIT_AT, 2.0)
	var chased_once := false
	for i in _secs(12.0):
		chased_once = chased_once or cook.state != TownPerson.State.JOB
		await physics_frame
		if cook.inside and cook.run == Cook.Run.INSIDE:
			break
	var run_took: float = folk.clock - out_at
	_check("hidden in it and away, the cook never saw him (never off his run): his next bag in, the lid left up, back in",
		not chased_once and cook.bags_in == 2 and diner.lid_up and cook.inside, "chased %s, bags %d, lid up %s" % [
		chased_once, cook.bags_in, diner.lid_up])
	_check("his run with no slam: out, two bags, back in (%.2f s), the lid up all through it and before it" % run_took,
		_lid_down == 0 and cook.runs == 1, "%d ticks not up" % _lid_down)
	await _stand(WAIT_AT, WAIT_AT + Vector2(0, -1))

	# --- Hearing, the next run ---
	cook.run_now()
	await _wait(2)
	var cook_out := await _until(func(): return cook.run == Cook.Run.TOSS, 6.0)
	await _wait(_secs(0.2))
	var stood := _v2(cook.global_position)
	await _stand(Vector2(39.0, -4.6), Vector2(39.0, -3.0))
	await _tap("chitter")
	await _wait(3)
	var looking: bool = cook.state == TownPerson.State.LOOK
	await _wait(_secs(1.0))
	_check("his laugh 4 m off the cook out on his run turns him to it, looking about where he stands", cook_out >= 0.0
		and looking and _v2(cook.global_position).distance_to(stood) < 0.3 and cook.facing(Vector3(39.0, 0, -4.6), 0.6),
		"state %s, moved %.2f m" % [TownPerson.State.keys()[cook.state], _v2(cook.global_position).distance_to(stood)])
	await _stand(WAIT_AT, WAIT_AT + Vector2(0, -1))

	# --- Out by a move key, always over the front ---
	await _until(func(): return cook.inside and cook.run == Cook.Run.FETCH, 12.0)
	await _climb_in()
	await _until(func(): return player.hiding_in == diner.spot, 1.0)
	await _wait(3)
	_move(Vector2.LEFT)
	var out_by_key := await _until(func(): return player.hiding_in == null, 1.0)
	var out_to: Transform3D = player.get("_hop_to")
	_move(Vector2.ZERO)
	await _wait(_secs(0.7))
	var landed := _v2(out_to.origin)
	_check("in it, a move key (left) hops him out over the front, not the key's way", out_by_key >= 0.0
		and landed.y > Diner.DUMPSTER.end.y + 0.8 and absf(landed.x - Diner.DUMPSTER.get_center().x) < 0.4, landed)

	# --- The bag landing on him; caught, the burger taken back ---
	await _climb_in()
	await _until(func(): return player.hiding_in == diner.spot, 1.0)
	var bags_before: int = cook.bags_in
	var thrown := await _until(func(): return diner.bagged == 1, 10.0)
	var chasing: bool = cook.state == TownPerson.State.CHASE
	await _wait(1)
	_check("in it as the next bag lands: thrown out over the front, and the cook's after him on that tick",
		thrown >= 0.0 and cook.bags_in == bags_before + 1 and player.hiding_in == null and chasing,
		"thrown %.2f s, state %s" % [thrown, TownPerson.State.keys()[cook.state]])
	var caught := await _until(func(): return cook.catches == 1, 6.0)
	await _wait(_secs(0.6))
	var burger: Node3D = diner.burger
	var beanie := player.find_children("*", "", true, false).any(func(n): return n.get_script() == WornBeanie)
	_check("standing there, caught: he drops the burger, and keeps the beanie on his head", caught >= 0.0
		and player.held == null and is_instance_valid(burger) and burger.get_parent() != player and beanie,
		"caught %.2f s, held %s, beanie %s" % [caught, player.held, beanie])
	await _stand(Vector2(33.0, -5.0), Vector2(30.0, -5.0))
	var kept: WeakRef = weakref(burger)
	var taken := await _until(func(): return cook.carrying == kept.get_ref(), 6.0)
	var gone := await _until(func(): return kept.get_ref() == null, 8.0)
	_check("the cook goes straight to the burger, picks it up (pick_up; since 19 Dec 2026, no stamp first) and carries "
		+ "it in through the back door", taken >= 0.0
		and gone >= 0.0, "in hand %.2f s, gone %.2f s on" % [taken, gone])

	# --- No slam: his run over, back in, the lid left up ---
	var home := await _until(func(): return cook.inside and cook.run == Cook.Run.INSIDE, 30.0)
	_check("then he goes back in, the lid left up: never shut from Level 2's start (%.0f s) to now" % folk.clock,
		home >= 0.0 and diner.lid_up and _lid_down == 0, "in %.2f s, %d ticks not up" % [home, _lid_down])

	_finish()


func _finish() -> void:
	print("Level 2's diner yard: %d checks, %d failed" % [_checks, _failed])
	Highway.held_off = false
	CityArrival.held_off = false
	Cook.breaks_held_off = false
	quit(1 if _failed > 0 else 0)

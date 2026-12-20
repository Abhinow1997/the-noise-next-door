extends SceneTree
## Level 2's windows (CHANGE-BRIEF.md, revised 19 Dec 2026: "what phase 4 of the city builds, its fourth piece, the
## windows"), the canvas's "Lit by noise, they see 6 m in a 70° cone, snap photos and call out. Only lot 1's owner
## comes out.", through the real game from F1's city start, with real input (the keys as input events), the traffic,
## the arrival and (since 19 Dec 2026) the dogs held off. It checks:
##   - the four houses' windows built, two cones each at the ground-floor windows, 6 m and 70°, looking into the yards;
##     all dark, nobody watching, the cones hidden;
##   - dark, they see nothing: he stands in front of one;
##   - his footfalls light none: running past the windows;
##   - his laugh in the lane, past LOUD of every house, lights none;
##   - his laugh in lot 2's yard lights lot 2 alone; nobody at its windows till WAKE, then a figure at each, and its
##     cones on the ground; 7 m off, out of their reach, he isn't seen;
##   - sneaking 4.5 m in front of a window, not seen; standing up, seen: a photo, the flash, the town told where he is, a
##     shout from the window heard SHOUT_HEARD round, sharp; nobody comes out; the shout lights no other house;
##   - in its sight, one photo; out of it and back PHOTO_GAP later, another; lit as long as it sees him, and dark
##     LIT_FOR after it last did;
##   - lot 1's house, lit by his laugh, sees him: a photo, and nobody comes out (since 20 Dec 2026 lot 1 has no owner
##     and no motion light: CHANGE-BRIEF.md, "lot 1's owner taken out, and the motion light just a light", and "task 4
##     taken out, the bin left as a prop");
##   - a dog's bark lights each house it reaches: since 19 Dec 2026 ("task 7, two dogs shut in the yards") the two
##     dogs shut in lots 1 and 2, barking at their gates (heard 10 m), light those two houses, not 3 or 4.
## Run it from the project folder:
##   bash scripts/run-test.sh test_windows.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 19 Dec 2026; lot 1's owner taken out of it on 20 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const HouseWindows := preload("res://scripts/house_windows.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const Town := preload("res://scripts/town.gd")
const Dogs := preload("res://scripts/dogs.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]

var level: Node
var city: Node3D
var player: Player
var folk: Node
var win: HouseWindows
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's windows: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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


func _load() -> void:
	Highway.held_off = true
	# Since 19 Dec 2026 any noise wakes the dogs ("task 7, two dogs shut in the yards"): its laughs in the yards would set
	# them yapping. Held off, they're woken only by the dog bark's own check.
	Dogs.held_off = true
	CityArrival.held_off = true
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	folk = level.get("town_folk")
	win = level.get("house_windows")
	physics_frame.connect(_watch_seen)


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _press_strength(action: String, strength: float) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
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
		_press_strength("move_right", keys.x)
	elif keys.x < -0.01:
		_press_strength("move_left", -keys.x)
	if keys.z > 0.01:
		_press_strength("move_back", keys.z)
	elif keys.z < -0.01:
		_press_strength("move_forward", -keys.z)


func _stand(at: Vector2, toward: Vector2) -> void:
	await _until(func(): return not player.is_hopping(), 3.0)
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(5)


## Walks him to `to` with the move keys, sneaking or running if asked; whether he got within 0.3 m.
func _walk_to(to: Vector2, most := 8.0, sneak := false, run := false) -> bool:
	if sneak:
		_event("sneak", true)
	if run:
		_event("run", true)
	for i in _secs(most):
		var d := to - _v2(player.global_position)
		if d.length() < 0.2:
			break
		if i % 4 == 0:
			_move(d.normalized())
		await physics_frame
	_move(Vector2.ZERO)
	if run:
		_event("run", false)
	await _wait(3)
	return _v2(player.global_position).distance_to(to) < 0.3


func _until(done: Callable, most: float) -> float:
	for i in _secs(most):
		if done.call():
			return float(i) / Engine.physics_ticks_per_second
		await physics_frame
	return -1.0


func _lit() -> Array:
	var out: Array = []
	for i in 4:
		out.append(win.lit(i))
	return out


func _events_since(from: int) -> Array:
	return win.events.filter(func(e: Array) -> bool: return e[0] >= from)


func _shouts_since(n: int, house: int) -> Array:
	var out: Array = []
	for k in range(n, folk.heard_log.size()):
		var e: Array = folk.heard_log[k]
		if (e[1] as Vector3).distance_to(HouseWindows.ear(house)) < 0.01:
			out.append(e)
	return out


func _run() -> void:
	await _load()
	if win == null:
		_check("the city builds the houses' windows", false, win)
		_finish()
		return

	# --- Built, dark ---
	var built := win.eyes.size() == 4
	var cones := ""
	for i in win.eyes.size():
		for k in 2:
			var cone = win.eyes[i][k]
			var c: float = Town.HOUSE_X[i] + HouseWindows.WIN_COLS[k] + HouseWindows.WIN.x * 0.5
			var forward: Vector3 = -cone.global_basis.z
			built = built and absf(cone.global_position.x - c) < 0.01 \
				and absf(cone.global_position.z - (Town.HOUSE_Z.y + HouseWindows.OUT)) < 0.01 \
				and forward.dot(Vector3.BACK) > 0.999 and is_equal_approx(cone.reach, HouseWindows.SIGHT) \
				and is_equal_approx(cone.angle, HouseWindows.SIGHT_ANGLE) and cone.blind and not cone.showing()
			cones += "(%.2f, %.2f) " % [cone.global_position.x, cone.global_position.z]
	_check("Level 2 builds the four houses' windows, two cones each at the ground-floor windows, %.0f m and %.0f°, looking "
		% [HouseWindows.SIGHT, HouseWindows.SIGHT_ANGLE] + "into the yards; all dark, nobody watching, the cones hidden",
		built and not _lit().has(true), cones)

	# --- Dark, they see nothing ---
	await _stand(Vector2(63.2, -10.5), Vector2(63.2, -13.2))
	await _wait(_secs(1.5))
	_check("dark, they see nothing: he stands 2.5 m in front of lot 2's west window", win.photos == 0
		and not win.sees(1) and not _lit().has(true), "photos %d, lit %s" % [win.photos, _lit()])

	# --- His footfalls light none ---
	await _stand(Vector2(61.6, -7.4), Vector2(69.4, -7.4))
	var n: int = folk.heard_log.size()
	await _walk_to(Vector2(69.4, -7.4), 5.0, false, true)
	await _walk_to(Vector2(61.6, -7.4), 5.0, false, true)
	var steps := 0
	for k in range(n, folk.heard_log.size()):
		if is_equal_approx(folk.heard_log[k][2], 6.0):
			steps += 1
	_check("his footfalls light none: running past lot 2's windows", steps >= 4 and not _lit().has(true),
		"%d footfalls heard, lit %s" % [steps, _lit()])

	# --- His laugh in the lane lights none ---
	await _stand(Vector2(65.5, -3.0), Vector2(65.5, -13.2))
	await _tap("chitter")
	await _wait(5)
	_check("his laugh in the lane, %.1f m from lot 2's ear, past %.0f m, lights none"
		% [_v2(HouseWindows.ear(1)).distance_to(Vector2(65.5, -3.0)), HouseWindows.LOUD], not _lit().has(true), _lit())

	# --- His laugh in lot 2's yard lights lot 2 ---
	await _stand(Vector2(65.5, -6.0), Vector2(65.5, -13.2))
	var from := win.tick
	await _tap("chitter")
	var lit_after := await _until(func(): return win.lit(1), 1.0)
	var lit_tick := win.tick
	_check("his laugh in lot 2's yard, %.1f m from its ear, lights lot 2 alone"
		% _v2(HouseWindows.ear(1)).distance_to(Vector2(65.5, -6.0)), lit_after >= 0.0
		and _lit() == [false, true, false, false], "%s, %.3f s after" % [_lit(), lit_after])
	await _wait(_secs(HouseWindows.WAKE) - 3)
	var early: bool = not win.watching(1) and not win.eyes[1][0].showing() and not win._figures[1].visible
	await _wait(5)
	var watch_after := float(win.tick - lit_tick) / Engine.physics_ticks_per_second
	_check("nobody at its windows till %.1f s on; then a figure at each, its lit panes, and its cones on the ground"
		% HouseWindows.WAKE, early and win.watching(1) and win.eyes[1][0].showing() and win.eyes[1][1].showing()
		and win._figures[1].visible and win._panes[1].visible, "watching %.2f s after it was lit" % watch_after)
	await _wait(_secs(1.0))
	_check("7 m out in its yard, out of their %.0f m, he isn't seen" % HouseWindows.SIGHT, win.photos == 0
		and not win.sees(1), "photos %d" % win.photos)

	# --- Sneaking, then standing up ---
	var sneak_at := Vector2(63.2, -13.05 + 4.5)
	var got := await _walk_to(sneak_at, 6.0, true)
	await _wait(_secs(1.0))
	var unseen_sneaking: bool = player.sneaking and win.photos == 0 and not win.sees(1)
	n = folk.heard_log.size()
	var lot1_lit := win.lit(0)
	_event("sneak", false)
	var seen_after := await _until(func(): return win.photos > 0, 1.0)
	_check("sneaking 4.5 m in front of its west window, not seen; standing up, seen", got and unseen_sneaking
		and seen_after >= 0.0, "there %s, seen %.3f s after he stood up" % [got, seen_after])
	await _wait(2)
	var shouts := _shouts_since(n, 1)
	var told: float = _v2(folk.last_seen_at as Vector3).distance_to(_v2(player.global_position))
	_check("seen: a photo, its flash, the town told where he is, a shout from the window heard %.0f m round, sharp"
		% HouseWindows.SHOUT_HEARD, win.photos == 1 and win.photos_by[1] == 1 and win._flash_lights[1].visible
		and folk.seen_within(0.1) and told < 0.3 and shouts.size() == 1 and is_equal_approx(shouts[0][2],
		HouseWindows.SHOUT_HEARD) and shouts[0][3] == true, "photos %d, told %.2f m off, shouts %s"
		% [win.photos, told, shouts])
	_check("nobody comes out: none of the town's people after him", not _anyone_after_him(), _anyone_after_him())
	await _wait(5)
	_check("the shout lights no other house, not lot 1's %.1f m off"
		% HouseWindows.ear(0).distance_to(HouseWindows.ear(1)), not lot1_lit and _lit() == [false, true, false, false],
		_lit())

	# --- One photo while it sees him; another after PHOTO_GAP; lit while it sees him ---
	await _wait(_secs(2.5))
	var one: bool = win.photos == 1 and win.sees(1)
	await _walk_to(Vector2(61.0, -5.8), 5.0)
	var out_of_sight: bool = not win.sees(1)
	await _wait(_secs(0.5))
	var before := win.photos
	await _walk_to(sneak_at, 5.0)
	await _wait(5)
	_check("in its sight, one photo; out of it and back %.0f s after the last, another" % HouseWindows.PHOTO_GAP,
		one and out_of_sight and before == 1 and win.photos == 2 and win.photos_by[1] == 2,
		"%d, then out: %s, then %d" % [1 if one else 0, out_of_sight, win.photos])
	await _until(func(): return win.clock - (win._houses[1][0] as float) > HouseWindows.LIT_FOR + 2.0, 20.0)
	var still: bool = win.lit(1) and win.sees(1)
	await _walk_to(Vector2(64.5, -5.0), 5.0)
	await _walk_to(Vector2(64.5, -2.5), 5.0)
	var dark_after := await _until(func(): return not win.lit(1), HouseWindows.LIT_FOR + 3.0)
	var dark_secs := float(win.tick - _last_seen_tick(1)) / Engine.physics_ticks_per_second
	_check("lit as long as it sees him (%.0f s past its first %.0f s), and dark %.0f s after it last did"
		% [2.0, HouseWindows.LIT_FOR, HouseWindows.LIT_FOR], still and dark_after >= 0.0
		and absf(dark_secs - HouseWindows.LIT_FOR) <= 3.0 / Engine.physics_ticks_per_second + 0.001,
		"dark %.3f s after it last saw him" % dark_secs)

	# --- Lot 1: a photo, and nobody comes out ---
	await _stand(Vector2(53.0, -6.5), Vector2(53.0, -13.2))
	await _tap("chitter")
	await _until(func(): return win.watching(0), 3.0)
	await _wait(5)
	_check("his laugh in lot 1's yard lights it; 6.6 m from its windows, he isn't seen",
		win.lit(0) and win.watching(0) and win.photos_by[0] == 0, "lit %s, photos %d" % [win.lit(0), win.photos_by[0]])
	var spot := Vector2(52.6, -10.0)
	_move(spot - _v2(player.global_position))
	var snap_tick := -1
	var after := false
	for k in _secs(4.0):
		if snap_tick < 0 and win.photos_by[0] > 0:
			snap_tick = win.tick
		after = after or _anyone_after_him()
		if _v2(player.global_position).distance_to(spot) < 0.2:
			_move(Vector2.ZERO)
		await physics_frame
	_move(Vector2.ZERO)
	_check("walking into its west window's sight: a photo, the town told, and in 4 s nobody comes out, the beanie on his "
		+ "head", snap_tick >= 0 and not after and _beanie_on() and folk.seen_within(4.0),
		"photo at tick %d, someone after him %s" % [snap_tick, after])

	# --- A dog's bark ---
	await _until(func(): return not win.lit(0) and not win.lit(1), HouseWindows.LIT_FOR + 15.0)
	await _stand(Vector2(70.0, 6.0), Vector2(70.0, 10.0))
	var dogs = level.get("dogs")
	n = folk.heard_log.size()
	from = win.tick
	level.get("dog_trap").trap_now()
	var barked := await _until(func(): return _barks_since(n) > 1, 5.0)
	await _wait(3)
	_check("the dogs shut in lots 1 and 2, barking at their gates (heard 10 m), light those two houses, not 3 or 4",
		barked >= 0.0 and _lit() == [true, true, false, false], "%s, %s" % [_lit(), _events_since(from)])

	_finish()


## The last tick house `i` saw him (kept by `_watch_seen`, every physics tick).
func _last_seen_tick(i: int) -> int:
	return _seen_ticks[i]


var _seen_ticks: Array[int] = [-1, -1, -1, -1]


func _watch_seen() -> void:
	if win == null:
		return
	for i in 4:
		if win.sees(i):
			_seen_ticks[i] = win.tick


## True if any of the town's people is after him.
func _anyone_after_him() -> bool:
	return folk.people.any(func(p) -> bool: return p.state == TownPerson.State.CHASE)


func _beanie_on() -> bool:
	var beanie: Node3D = player.model.mouth.get_node_or_null("WornBeanie")
	return beanie != null and beanie.is_inside_tree()


func _barks_since(n: int) -> int:
	var k := 0
	for j in range(n, folk.heard_log.size()):
		if is_equal_approx(folk.heard_log[j][2], 10.0):
			k += 1
	return k


func _finish() -> void:
	print("windows: %d of %d checks passed" % [_checks - _failed, _checks])
	quit(1 if _failed > 0 else 0)

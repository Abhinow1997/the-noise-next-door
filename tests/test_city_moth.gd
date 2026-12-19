extends SceneTree
## Level 2's moth (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase 2 of the city builds, the moth at the streetlight";
## Level 2's revision, beats 1 and 4; the canvas's arrival, at 2.0 s: "He grins. The moth leaves him for the streetlight
## at the lane's mouth, and stays there"), through the real game from F1's city start, with real input. It checks:
##   - the moth's built in the city, guiding him, its home the streetlight at the back lane's mouth (town.gd
##     `streetlight`), its circle under the lamp;
##   - as Level 2 opens, standing on the verge, it's with him, buzzing round his head, never within MIN_REACH of it;
##   - walking east from where he opens, toward the town fence's gap: it's ahead of him at least 3 ticks in 4 and never
##     more than LEASH from him (as tests/test_moth_guide.gd measures its lead in Level 1);
##   - through the fence's gap, his arrival: it's still with him till MOTH_AT (2.0 s) into it, then it leaves him;
##   - it flies to the streetlight and circles under the lamp, on its circle, shown;
##   - it stays: he walks off down the back lane and away, and it's still there, circling, 10 s on;
##   - through the culvert instead: it keeps within LEASH of him while he crawls, and leaves him MOTH_AT into his
##     arrival out of the kerb drain.
## The traffic's held off (Highway.held_off), so his walks measure the moth.
## Run it from the project folder:
##   bash scripts/run-test.sh test_city_moth.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 17 Dec 2026.

const City := preload("res://scripts/city.gd")
const Town := preload("res://scripts/town.gd")
const Culvert := preload("res://scripts/culvert.gd")
const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const Moths := preload("res://props/moths.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## How near the moth's circle it must be to be on it (m): its bob (Moths.BOB) and a little.
const ON_CIRCLE := 0.08

var level: Node
var city: Node3D
var player: Player
var arrival: CityArrival
var moths: Node3D
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's moth: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	Highway.held_off = true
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
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	arrival = level.get("arrival")
	moths = level.get("moths")


func _move(way: Vector2) -> void:
	for action: String in MOVES:
		Input.action_release(action)
	if way == Vector2.ZERO:
		return
	var keys := Vector3(way.x, 0.0, way.y).normalized().rotated(Vector3.UP, -level.camera.global_rotation.y)
	if keys.x > 0.01:
		Input.action_press("move_right", keys.x)
	elif keys.x < -0.01:
		Input.action_press("move_left", -keys.x)
	if keys.z > 0.01:
		Input.action_press("move_back", keys.z)
	elif keys.z < -0.01:
		Input.action_press("move_forward", -keys.z)


func _stand(at: Vector2, toward: Vector2) -> void:
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(3)


func _head() -> Vector3:
	return player.global_position + Vector3.UP * Moths.HEAD


## Where the moth is: its pivot, which is where the root is while it's on its own, and on its circle at its home
## (props/moths.gd puts the root at the home's middle there).
func _moth() -> Vector3:
	return (moths.get_node("Pivot0") as Node3D).global_position


## The middle of the moth's circle at the streetlight (props/moths.gd CIRCLES[0] over its `fire`).
func _circle_mid() -> Vector3:
	return city.town.streetlight.global_position + Vector3(0.0, float(Moths.CIRCLES[0][1]), 0.0)


## How far the moth is off its circle at the streetlight (m).
func _off_circle() -> float:
	var m := _moth()
	var mid := _circle_mid()
	var flat := Vector2(m.x - mid.x, m.z - mid.z).length()
	return Vector2(flat - float(Moths.CIRCLES[0][0]), m.y - mid.y).length()


## The physics ticks a rendered frame can take at this rate, at least one (the moth moves on the frame, its guide's end
## read on the next one).
func _frame_ticks() -> int:
	return maxi(1, int(ceil(_dt() * Engine.physics_ticks_per_second - 0.001)))


## This frame's length (s): under --fixed-fps, game time follows frames.
func _dt() -> float:
	return get_root().get_process_delta_time()


func _run() -> void:
	await _load_city()
	var home: Node3D = city.town.streetlight if city and city.get("town") else null
	_check("F1's city start builds the moth, guiding him, its home the streetlight at the back lane's mouth",
		moths != null and home != null and moths.get("fire") == home and bool(moths.call("guiding")))
	if moths == null or home == null:
		_finish()
		return
	var lane: Rect2 = Town.LANE
	var lamp_bottom := Town.STREETLIGHT_HIGH - 0.1 - 0.06 - 0.15
	var mid := _circle_mid()
	_check("the streetlight at the lane's mouth (%.1f, %.1f), the moth's circle %.2f m under its lamp, %.2f m up"
		% [home.global_position.x, home.global_position.z, lamp_bottom - mid.y, mid.y],
		absf(mid.x - Town.LAMP_AT.x) < 0.01 and mid.z > lane.position.y and mid.z < lane.end.y
		and mid.x > lane.position.x and mid.x < lane.position.x + 3.0 and mid.y < lamp_bottom
		and absf(lamp_bottom - mid.y - Town.MOTH_UNDER) < 0.01)

	# As Level 2 opens, on the verge: with him.
	var far := 0.0
	var near := INF
	var shown := true
	var t := 0.0
	while t < 2.0:
		await process_frame
		t += _dt()
		var d := _moth().distance_to(_head())
		if t > 0.8:
			far = maxf(far, d)
		near = minf(near, d)
		shown = shown and moths.visible
	_check("as Level 2 opens, standing on the verge, it's with him, buzzing round his head (at most %.2f m), never within"
		% far + " MIN_REACH (%.2f m) of it" % near, shown and far < 1.2 and near >= Moths.MIN_REACH - 0.001)

	# Walking east toward the gap: it leads him.
	_move(Vector2.RIGHT)
	var ahead := 0
	var behind := 0
	var most := 0.0
	var walked := 0.0
	var from := player.global_position
	t = 0.0
	while t < 3.5:
		await process_frame
		t += _dt()
		walked = player.global_position.x - from.x
		if walked > 3.0:
			var m := _moth()
			if m.x > player.global_position.x:
				ahead += 1
			else:
				behind += 1
			most = maxf(most, _v2(m).distance_to(_v2(player.global_position)))
	_move(Vector2.ZERO)
	var frames := maxi(ahead + behind, 1)
	_check("walking east toward the gap (%.1f m): it's ahead of him at least 3 frames in 4 (%d ahead, %d behind), never"
		% [walked, ahead, behind] + " more than LEASH (%.1f m) from him (at most %.2f m)" % [Moths.LEASH, most],
		walked > 4.0 and ahead >= 0.75 * frames and most <= Moths.LEASH + 0.2 and bool(moths.call("guiding")))

	# Through the gap: his arrival, and the moth leaves him MOTH_AT into it.
	var fx := City.fence_x()
	await _stand(Vector2(fx - 1.0, City.GAP_Z), Vector2(fx + 2.0, City.GAP_Z))
	Input.action_press("sneak")
	_move(Vector2.RIGHT)
	var waited := 0
	while not arrival.arrived and waited < _secs(4.0):
		await physics_frame
		waited += 1
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	var start: int = arrival.arrived_tick
	var left_at := -1
	var guided_till := -1
	for i in _secs(CityArrival.ARRIVAL + 0.5):
		await physics_frame
		var k: int = arrival._tick - start
		if bool(moths.call("guiding")):
			guided_till = k
		elif left_at < 0:
			left_at = k
	var tps := float(Engine.physics_ticks_per_second)
	var want := _secs(CityArrival.MOTH_AT)
	_check("through the gap, his arrival: it's with him till MOTH_AT (%.1f s) into it, then leaves him (%.3f s)"
		% [CityArrival.MOTH_AT, left_at / tps], arrival.arrived and left_at >= want - 1 and left_at <= want + _frame_ticks()
		and guided_till == left_at - 1, "guiding till %d ticks, left at %d, want %d" % [guided_till, left_at, want])

	# To the streetlight, and on its circle.
	var reached := -1.0
	t = 0.0
	while t < 6.0:
		await process_frame
		t += _dt()
		if _off_circle() < ON_CIRCLE:
			reached = t
			break
	var worst := 0.0
	var lit := true
	t = 0.0
	while t < 2.0:
		await process_frame
		t += _dt()
		worst = maxf(worst, _off_circle())
		lit = lit and moths.visible
	_check("it flies to the streetlight and circles under its lamp (there %.2f s on; at most %.3f m off its circle after),"
		% [reached + (CityArrival.ARRIVAL + 0.5 - left_at / tps), worst] + " shown", reached >= 0.0
		and worst < ON_CIRCLE and lit)

	# It stays: he walks off down the back lane and away.
	await _stand(Vector2(lane.position.x + 1.5, lane.get_center().y), Vector2(lane.end.x, lane.get_center().y))
	_move(Vector2.RIGHT)
	await _wait(_secs(4.0))
	_move(Vector2.ZERO)
	var away := _v2(player.global_position).distance_to(_v2(home.global_position))
	var stayed := 0.0
	var still_lit := true
	t = 0.0
	while t < 10.0:
		await process_frame
		t += _dt()
		stayed = maxf(stayed, _off_circle())
		still_lit = still_lit and moths.visible and not bool(moths.call("guiding"))
	_check("it stays: he walks off down the back lane (%.1f m from it), and 10 s on it's still circling under the lamp"
		% away + " (at most %.3f m off its circle), shown" % stayed, away > 6.0 and stayed < ON_CIRCLE and still_lit)

	# Through the culvert instead.
	await _load_city()
	await _stand(Vector2(Culvert.MOUTH_X - 0.4, Culvert.LINE_Z), Vector2(0.0, Culvert.LINE_Z))
	# Put there in a step, 23 m down the verge: the moth comes after him first.
	var caught := 0.0
	while _moth().distance_to(_head()) > 1.2 and caught < 10.0:
		await process_frame
		caught += _dt()
	await _wait(_secs(0.5))
	Input.action_press("sneak")
	_move(Vector2.RIGHT)
	await _wait(_secs(0.5))
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	var crawled := player.crawling
	var leash := 0.0
	while player.crawling:
		await process_frame
		leash = maxf(leash, _v2(_moth()).distance_to(_v2(player.global_position)))
	while not arrival.arrived:
		await physics_frame
	start = arrival.arrived_tick
	left_at = -1
	for i in _secs(CityArrival.ARRIVAL + 0.5):
		await physics_frame
		if left_at < 0 and not bool(moths.call("guiding")):
			left_at = arrival._tick - start
	_check("through the culvert: it keeps within LEASH of him as he crawls (at most %.2f m), and leaves him MOTH_AT into"
		% leash + " his arrival out of the kerb drain (%.3f s)" % (left_at / tps), crawled and leash <= Moths.LEASH + 0.2
		and left_at >= want - 1 and left_at <= want + _frame_ticks())
	_finish()


func _finish() -> void:
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	Highway.held_off = false
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

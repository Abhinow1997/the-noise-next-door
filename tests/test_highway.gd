extends SceneTree
## The city's highway traffic (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase 2 of the city builds, its first piece,
## the traffic"; Level 2's revision "Level 2, the city, from where the roll leaves him", its C5, C8 and C9), through the
## real game from F1's city start, with real input. It checks:
##   - C8: every car on every physics tick where the lane's timetable puts it (highway.gd `z_at`), so where it is on each
##     tick is the same at every frame rate; each car out of its bore on its timetable's tick; the gaps the brief's;
##     southbound out of the north bore and into the south one, northbound the other way, the slow northbound lane trucks;
##   - crossing in a gap: run across each carriageway (Shift) when the timetable has its lanes clear, he's not hit;
##   - C9: walking into a lane in front of a car, from the verge, either side of the median and the east side, he's hit,
##     and lands back on that strip, level with where he was, and walks on after; nothing hurts him. Since 17 Dec 2026
##     (CHANGE-BRIEF.md, "a car about to hit him startles him back one lane"), the car startles him while it's still more
##     than HIT_REACH off him (highway.gd SCARE_AHEAD), and he tumbles back curled up in his roll ball, landing facing the
##     road (his startle leap for a while that day, then back to the roll); and in a carriageway's far lane he's bowled
##     one lane back, into its near lane, where its next car startles him again, onto the strip;
##   - C5: a step into a bore is a tumble back out, not an invisible wall;
##   - since 17 Dec 2026 (CHANGE-BRIEF.md, "what phase 2 of the city builds, its second piece, the warnings"): the camera
##     CITY_PULL (1.4x) as far away on the highway, the haze pushed out with it, easing in over CITY_PULL_TIME (2.5 s) past
##     the town fence and back out back through it; and the warning marks: each car coming into view has its mark up WARN
##     (1.5 s) before, at the screen's edge where it comes in, its arrow the way it's coming, gone once it's in view, and
##     none for a car that doesn't come in;
##   - since 17 Dec 2026 (CHANGE-BRIEF.md, "what phase 2 of the city builds, its third piece, the cars' sounds"): each car's
##     engine, a car's or a truck's loop, looping, heard from where it is; its zoom, the pitch raised as it comes and
##     dropped as it goes, as road_car.gd `zoom` has it from the game's ear; the random horns, each car that honks on its
##     own doing it once where its sounds (highway.gd `sounds_of`) have it, with its own horn, and the others not; and each
##     hit honked, by the car, or in a bore by the bore's horn;
##   - since 17 Dec 2026 (CHANGE-BRIEF.md, "Level 2 gets the town's music, and past the highway the cars' horns stop"):
##     past the town fence, the highway behind him, no car honks on its own; back on the verge, they do again.
## It prints, measured: how often a run straight across a carriageway at a random moment is hit, the longest wait for a
## clear run, and how long a car shows on screen before it reaches him, at the game camera.
## Run it from the project folder:
##   bash scripts/run-test.sh test_highway.gd 60 300
## It walks him through the town fence's gap to measure the camera, not his arrival, so it holds the arrival off first
## (CityArrival.held_off, since 17 Dec 2026, CHANGE-BRIEF.md's revision "what phase 2 of the city builds, the arrival").
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 17 Dec 2026.

const City := preload("res://scripts/city.gd")
const Highway := preload("res://scripts/highway.gd")
const RoadCar := preload("res://scripts/road_car.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const CarMarks := preload("res://scripts/car_marks.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## How long the C8 check follows the traffic (s).
const TRACK := 12.0
## The C8 check's tolerance (m): the cars' positions are 32-bit floats, summed each tick; a tick's step is 0.13 to 0.2 m.
const NEAR := 0.005
## A clear window: no car's outline within this of his middle along the road (m), his body and a margin.
const CLEAR_BAND := 1.0
## The warning marks' check: how long it watches from each strip (s); how far off WARN a mark's lead may be (s: a frame at
## 30 fps, two ticks, and a tick); and how far its mark may be from where the car's front shows (px at 720 high: its half
## width at the far edge, as the camera's 15 degrees see it).
const MARK_WATCH := 10.0
## How long the sounds' check watches the traffic from the verge (s).
const SOUND_WATCH := 20.0
const MARK_SLACK := 0.05
const MARK_NEAR := 90.0

var level: Node
var city: Node3D
var highway: Highway
var player: Player
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("The city's highway traffic: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	CityArrival.held_off = true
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
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	highway = level.get("highway")
	player = level.get("player")


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


## Holds the move keys that point him along `way` (x, z) on the ground (turned by the camera's yaw); ZERO lets go.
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


## When each car of `lane` has its outline within `half_extra` (m) more than its half length of `z` along the road, as
## the timetable has them, up to tick `upto`: [from, till] in ticks (fractional), in order.
static func _passes(lane: int, z: float, upto: int, half_extra: float) -> Array[Vector2]:
	var tps := float(Engine.physics_ticks_per_second)
	var way: int = Highway.WAYS[lane]
	var speed: float = Highway.SPEEDS[lane]
	var half := Highway.length_of(lane) * 0.5 + half_extra
	var start := Highway.entry(lane) - way * Highway.length_of(lane) * 0.5
	var out: Array[Vector2] = []
	for s: int in Highway.timetable(lane, upto):
		var reach := way * (z - start)
		out.append(Vector2(s + (reach - half) * tps / speed, s + (reach + half) * tps / speed))
	return out


## True if no car of `lanes` comes within `band` of `z` along the road from tick `from` for `ticks`.
static func _clear(lanes: Array, z: float, from: int, ticks: int, band: float) -> bool:
	for lane: int in lanes:
		for pass_: Vector2 in _passes(lane, z, from + ticks, band):
			if pass_.y > from and pass_.x < from + ticks:
				return false
	return true


## The first tick from `from` on which `lanes` stay clear at `z` for `ticks` (within a minute).
static func _next_clear(lanes: Array, z: float, from: int, ticks: int, band: float) -> int:
	var t := from
	while not _clear(lanes, z, t, ticks, band) and t < from + 60 * Engine.physics_ticks_per_second:
		t += 3
	return t


## The first tick from `from` on which a car of `lane` reaches `z` (its outline within `band` of it).
static func _next_car(lane: int, z: float, from: int, band: float) -> int:
	for pass_: Vector2 in _passes(lane, z, from + 60 * Engine.physics_ticks_per_second, band):
		if pass_.x >= from:
			return int(ceil(pass_.x))
	return -1


func _run() -> void:
	await _load_city()
	_check("F1's city start builds the highway's traffic, in the city", highway != null and city != null
		and highway.get_parent() == city and not highway.traffic.is_empty(), "%d cars" % highway.traffic.size())
	highway.hit.connect(_on_hit)
	_pull_open()
	# Out of the way while the traffic's followed.
	await _stand(Vector2(-2.5, 4.0), Vector2(0.0, 4.0))
	await _follow()
	await _sounds()
	await _cross()
	await _hits()
	await _far_lane()
	await _bore()
	_check("each hit honked: the car that hit him its own horn, in a bore the bore's long horn", _hit_honks.size() == 7
		and _hit_honks.all(func(h: String) -> bool: return h.begins_with("car") or h == "bore " + Highway.BORE_HORN.get_file()),
		", ".join(_hit_honks))
	await _pull()
	await _quiet()
	await _marks()
	await _measure()
	_finish()


## C8: every car on every tick where its timetable puts it, for TRACK.
func _follow() -> void:
	var worst := 0.0
	var worst_at := ""
	var checked := 0
	var digest := 0
	var first_z := {}
	var last_z := {}
	var lane_of := {}
	var outs := [{}, {}, {}, {}]
	var late := 0
	var was := {}
	var gone := {}
	var t_first := -1
	var t_last := 0
	for i in _secs(TRACK):
		await physics_frame
		var t: int = highway.tick
		if t_first < 0:
			t_first = t
		t_last = t
		var now := {}
		for car: RoadCar in highway.traffic:
			var lane: int = car.get_meta("lane")
			var out: int = car.get_meta("out")
			var called := String(car.name)
			now[called] = true
			if not first_z.has(called):
				first_z[called] = car.global_position.z
				lane_of[called] = lane
				if out > t_first:
					outs[lane][out] = true
					if out != t:
						late += 1
			last_z[called] = car.global_position.z
			var off := absf(car.global_position.z - Highway.z_at(lane, out, t)) \
				+ absf(car.global_position.x - Highway.LANE_X[lane]) + absf(car.global_position.y)
			if off > worst:
				worst = off
				worst_at = "%s on tick %d" % [called, t]
			checked += 1
			digest += roundi(car.global_position.z * 100.0) * (lane + 1)
		for called: String in was:
			if not now.has(called):
				gone[called] = true
		was = now
	_check("C8: on each of %d ticks every car is where its lane's timetable puts it, within %.3f m (%d car-ticks)"
		% [_secs(TRACK), NEAR, checked], worst < NEAR and checked > 4 * _secs(TRACK), "worst %.5f m, %s" % [worst, worst_at])
	print("    the traffic's digest over those ticks (the same at every rate): %d" % digest)
	var same := late == 0
	var gaps_ok := true
	var got := ""
	var busy := true
	for lane in 4:
		var want := Array(Highway.timetable(lane, t_last)).filter(func(s: int) -> bool: return s > t_first)
		var seen: Array = outs[lane].keys()
		seen.sort()
		same = same and seen == want
		busy = busy and seen.size() >= 2
		for k in range(1, seen.size()):
			var gap: float = (seen[k] - seen[k - 1]) / float(Engine.physics_ticks_per_second)
			gaps_ok = gaps_ok and gap >= Highway.GAP.x - 0.01 and gap <= Highway.GAP.y + 0.01
		got += "lane %d: %d out; " % [lane, seen.size()]
	_check("C8: each car comes out of its bore on its timetable's tick, every lane busy", same and busy,
		got + "%d late" % late)
	_check("the gaps between cars in a lane are the brief's, %.1f to %.1f s" % [Highway.GAP.x, Highway.GAP.y], gaps_ok, got)
	# Their ways: from one bore's dark to the other's.
	var ways_ok := true
	var whole := 0
	for called: String in gone:
		var lane: int = lane_of[called]
		var out_of := Highway.entry(lane)
		var into := City.SOUTH + City.BORE_DEEP if out_of < 0.0 else City.NORTH - City.BORE_DEEP
		var half := Highway.length_of(lane) * 0.5
		var started_in := absf(first_z[called] - (out_of - signf(into - out_of) * half)) < 0.2
		if not started_in:
			continue
		whole += 1
		ways_ok = ways_ok and (last_z[called] - into) * signf(into - out_of) > half - 0.3
	_check("southbound cars come out of the north bore's dark and go into the south's, northbound the other way",
		ways_ok and whole >= 4, "%d followed the whole way" % whole)
	var trucks := 0
	var lanes_ok := true
	for car: RoadCar in highway.traffic:
		var lane: int = car.get_meta("lane")
		lanes_ok = lanes_ok and car.truck == (lane == 3) and is_equal_approx(car.speed, Highway.SPEEDS[lane]) \
			and (car.global_basis.z.z > 0.99) == (lane < 2)
		trucks += 1 if car.truck else 0
	_check("lanes at 10 and 12 m/s south, 9.5 and 8 m/s north, the 8 m/s lane's trucks", lanes_ok and trucks > 0
		and Highway.SPEEDS == [10.0, 12.0, 9.5, 8.0], "%d trucks on the road" % trucks)


## Crossing in a gap: across southbound to the median, over the barrier, across northbound to the east side.
func _cross() -> void:
	var z := 1.0
	await _stand(Vector2(-0.6, z), Vector2(3.0, z))
	var hits0: int = highway.hits
	var run_t := _secs(3.0)
	var go := _next_clear([0, 1], z, highway.tick + 1, run_t, CLEAR_BAND)
	await _wait(maxi(go - highway.tick - 1, 0))
	_move(Vector2.RIGHT)
	Input.action_press("run")
	for i in run_t:
		await physics_frame
		if player.global_position.x > City.ROAD + 0.3:
			break
	Input.action_release("run")
	_move(Vector2.ZERO)
	await _wait(_secs(0.4))
	var x1 := player.global_position.x
	_check("crossing in a gap: running across southbound when its lanes are clear, he's on the median, not hit",
		highway.hits == hits0 and x1 > City.ROAD and x1 < City.barrier_x(), "x %.2f, %d hits" % [x1, highway.hits - hits0])
	# Over the barrier (F).
	_event("jump", true)
	await _wait(2)
	_event("jump", false)
	await _wait(_secs(0.8))
	_move(Vector2.RIGHT)
	for i in _secs(0.6):
		await physics_frame
		if player.global_position.x > City.barrier_x() + 0.5:
			break
	_move(Vector2.ZERO)
	await _wait(_secs(0.3))
	z = player.global_position.z
	go = _next_clear([2, 3], z, highway.tick + 1, run_t, CLEAR_BAND)
	await _wait(maxi(go - highway.tick - 1, 0))
	_move(Vector2.RIGHT)
	Input.action_press("run")
	for i in run_t:
		await physics_frame
		if player.global_position.x > City.ROAD * 2.0 + City.MEDIAN + 0.6:
			break
	Input.action_release("run")
	_move(Vector2.ZERO)
	await _wait(_secs(0.4))
	var x2 := player.global_position.x
	_check("crossing in a gap: over the barrier (F), then across northbound when its lanes are clear, he's on the east side",
		highway.hits == hits0 and x2 > City.ROAD * 2.0 + City.MEDIAN and highway.last_strip == Highway.Strip.EAST,
		"x %.2f, %d hits" % [x2, highway.hits - hits0])


## C9: hit from each strip, walking into the lane next to it in front of a car.
func _hits() -> void:
	# [the strip's x, the way he walks (x), the lane, the strip, what it's called]
	var cases := [
		[Highway.LAND_X[Highway.Strip.VERGE], 1.0, 0, Highway.Strip.VERGE, "from the verge, by a car in southbound's slow lane"],
		[Highway.LAND_X[Highway.Strip.MEDIAN_WEST], -1.0, 1, Highway.Strip.MEDIAN_WEST,
			"from the median's west side, by a car in southbound's fast lane"],
		[Highway.LAND_X[Highway.Strip.MEDIAN_EAST], 1.0, 2, Highway.Strip.MEDIAN_EAST,
			"from the median's east side, by a car in northbound's fast lane"],
		[Highway.LAND_X[Highway.Strip.EAST], -1.0, 3, Highway.Strip.EAST, "from the east side, by a truck in northbound's slow lane"],
	]
	var z := -3.0
	for case: Array in cases:
		var sx: float = case[0]
		var way: float = case[1]
		var lane: int = case[2]
		var strip: int = case[3]
		await _stand(Vector2(sx, z), Vector2(sx + way * 3.0, z))
		var hits0: int = highway.hits
		# Walking (2 m/s), he's at the lane's middle about `lead` after he sets off: set off so the car comes then.
		var lead := _secs(0.15 + absf(float(Highway.LANE_X[lane]) - sx) / player.walk_speed)
		var meet := _next_car(lane, z, highway.tick + lead + 2, Highway.HIT_REACH)
		await _wait(maxi(meet - lead - highway.tick - 1, 0))
		var start := _v2(player.global_position)
		_move(Vector2(way, 0.0))
		var curled := false
		var flew := false
		var clips := {}
		for i in _secs(3.0):
			await physics_frame
			if highway.hits > hits0:
				_move(Vector2.ZERO)
				curled = curled or player.model.curled
				flew = flew or player.knocked
				if player.knocked:
					clips[_clip()] = true
			if highway.hits > hits0 and not player.knocked and not player.is_hopping():
				break
		_move(Vector2.ZERO)
		await _wait(_secs(0.4))
		var hit: Dictionary = highway.last_hit
		var at := _v2(player.global_position)
		var facing := Vector2(-sin(player.rotation.y), -cos(player.rotation.y))
		var to_road := Vector2(way, 0.0)
		var landed_ok := highway.hits == hits0 + 1 and int(hit.get("strip", -1)) == strip and absf(at.x - Highway.LAND_X[strip]) < 0.15 \
			and absf(at.y - hit.get("at", Vector3.INF).z) < 0.15 and Highway.strip_at(at.x) == strip
		_check(("C9: %s, the car startles him while it's still more than HIT_REACH off him, and he tumbles back onto that"
			+ " strip curled up in his roll ball, level with where he was") % case[4],
			landed_ok and flew and curled and clips.has("roll")
			and float(hit.get("gap", 0.0)) > Highway.HIT_REACH and String(hit.get("car", "")).begins_with("Car%d_" % lane),
			"%d hits, by %s at (%.2f, %.2f), %.2f m off it, landed (%.2f, %.2f), the roll clip %s, curled %s" % [highway.hits
			- hits0, hit.get("car", "-"), hit.get("at", Vector3.ZERO).x, hit.get("at", Vector3.ZERO).z,
			float(hit.get("gap", 0.0)), at.x, at.y, clips.has("roll"), curled])
		# Facing the road, on his feet, his to move: he walks along the strip.
		var faced := facing.dot(to_road) > 0.95
		var settled := not player.knocked and not player.model.curled and player.is_on_floor() and not player.input_locked
		var before := _v2(player.global_position)
		_move(Vector2(0.0, 1.0))
		await _wait(_secs(0.5))
		_move(Vector2.ZERO)
		await _wait(_secs(0.2))
		var walked := _v2(player.global_position).distance_to(before)
		_check("C9: then he's on his feet facing the road, nothing hurts him, and he walks on",
			faced and settled and walked > 0.5 and highway.hits == hits0 + 1,
			"facing %s, settled %s, walked %.2f m" % [facing, settled, walked])


## Since 17 Dec 2026, one lane back: running from the verge, through southbound's slow lane into its fast lane as a car
## there is about to hit him, he's bowled back into the slow lane's middle, level with where he was; and standing there,
## the slow lane's next car startles him again, onto the verge.
func _far_lane() -> void:
	var sx: float = Highway.LAND_X[Highway.Strip.VERGE]
	var z := 2.0
	await _stand(Vector2(sx, z), Vector2(sx + 3.0, z))
	var hits0: int = highway.hits
	# Running (4 m/s, up to it at player.gd ACCEL), he's at the fast lane's middle about `lead` after he sets off. A fast
	# lane's car that comes then, with the slow lane clear of anything that could startle him from when he sets off till
	# he's landed in it (walking, he's in the slow lane longer than its gaps are clear).
	var lead := _secs(0.25 + (float(Highway.LANE_X[1]) - sx) / player.run_speed)
	var band: float = CLEAR_BAND + float(Highway.SPEEDS[0]) * Highway.SCARE_AHEAD
	var from := highway.tick + lead + 2
	var meet := -1
	for tries in 60:
		meet = _next_car(1, z, from, Highway.HIT_REACH)
		if meet < 0 or _clear([0], z, meet - lead - 2, lead + _secs(0.7), band):
			break
		from = meet + 1
	await _wait(maxi(meet - lead - highway.tick - 1, 0))
	_move(Vector2.RIGHT)
	Input.action_press("run")
	var curled := false
	var clips := {}
	for i in _secs(4.0):
		await physics_frame
		if highway.hits > hits0:
			_move(Vector2.ZERO)
			Input.action_release("run")
			curled = curled or player.model.curled
			if player.knocked:
				clips[_clip()] = true
		if highway.hits > hits0 and not player.knocked and not player.is_hopping():
			break
	_move(Vector2.ZERO)
	Input.action_release("run")
	var first: Dictionary = highway.last_hit
	var hit_at: Vector3 = first.get("at", Vector3.INF)
	var at := _v2(player.global_position)
	var slow_mid: float = Highway.LANE_X[0]
	_check("one lane back: running from the verge into southbound's fast lane, a car about to hit him bowls him into the slow"
		+ " lane's middle, level with where he was, curled up in his roll ball",
		highway.hits == hits0 + 1 and String(first.get("car", "")).begins_with("Car1_") and Highway.lane_at(hit_at.x) == 1
		and absf(at.x - slow_mid) < 0.15 and absf(at.y - hit_at.z) < 0.15 and Highway.lane_at(at.x) == 0
		and float(first.get("gap", 0.0)) > Highway.HIT_REACH and curled and clips.has("roll"),
		"%d hits, by %s at (%.2f, %.2f), %.2f m off it, landed (%.2f, %.2f), the roll clip %s, curled %s" % [highway.hits
		- hits0, first.get("car", "-"), hit_at.x, hit_at.z, float(first.get("gap", 0.0)), at.x, at.y, clips.has("roll"),
		curled])
	# Standing there, the slow lane's next car startles him again: onto the verge.
	var hits1: int = highway.hits
	for i in _secs(6.0):
		await physics_frame
		if highway.hits > hits1 and not player.knocked and not player.is_hopping():
			break
	var second: Dictionary = highway.last_hit
	var second_at: Vector3 = second.get("at", Vector3.INF)
	var at2 := _v2(player.global_position)
	_check("one lane back: standing in the slow lane, its next car startles him again, onto the verge",
		highway.hits == hits1 + 1 and String(second.get("car", "")).begins_with("Car0_") and absf(at2.x - sx) < 0.15
		and Highway.strip_at(at2.x) == Highway.Strip.VERGE and absf(at2.y - second_at.z) < 0.15,
		"%d hits, by %s at (%.2f, %.2f), landed (%.2f, %.2f)" % [highway.hits - hits1, second.get("car", "-"),
		second_at.x, second_at.z, at2.x, at2.y])


## The clip his rig is playing (raccoon_model.gd's AnimationPlayer), or "".
func _clip() -> String:
	var anim: AnimationPlayer = player.model.get("_anim")
	return String(anim.assigned_animation) if anim else ""


## C5: a step into a bore is a tumble back out, not an invisible wall.
func _bore() -> void:
	var z := City.NORTH + 1.2
	await _stand(Vector2(-0.6, z), Vector2(1.0, z - 2.0))
	var hits0: int = highway.hits
	var go := _next_clear([0], City.NORTH, highway.tick + 1, _secs(2.5), 2.0)
	await _wait(maxi(go - highway.tick - 1, 0))
	var deepest := 0.0
	_move(Vector2(1.0, -1.6))
	for i in _secs(2.5):
		await physics_frame
		deepest = minf(deepest, player.global_position.z - City.NORTH)
		if highway.hits > hits0:
			break
	_move(Vector2.ZERO)
	await _wait(_secs(1.0))
	var hit: Dictionary = highway.last_hit
	var at := _v2(player.global_position)
	_check("C5: a step into the north bore off southbound's lane, he's tumbled back out onto the verge, not walled",
		highway.hits == hits0 + 1 and String(hit.get("car", "?")) == "" and deepest > -1.0 and deepest < 0.0
		and absf(at.x - Highway.LAND_X[Highway.Strip.VERGE]) < 0.15 and absf(at.y - (City.NORTH + Highway.OUT_OF_BORE)) < 0.15,
		"%d hits, by \"%s\", %.2f m into it, landed (%.2f, %.2f)" % [highway.hits - hits0, hit.get("car", "?"), -deepest,
		at.x, at.y])


## Each hit's honk, as it's hit: the car's, how many times it's honked and its horn; or the bore's horn.
var _hit_honks: Array[String] = []


func _on_hit(car: Node3D) -> void:
	if car:
		var horn: AudioStreamPlayer3D = car.get("_horn")
		_hit_honks.append("car %d %s" % [car.honks, horn.stream.resource_path.get_file() if horn and horn.playing else "silent"])
	else:
		var horn: AudioStreamPlayer3D = highway.get("_horn")
		_hit_honks.append("bore " + (horn.stream.resource_path.get_file() if horn and horn.playing else "silent"))


## The cars' sounds, him on the verge facing the road for SOUND_WATCH: each car's engine and its zoom, tick by tick, and the
## random horns.
func _sounds() -> void:
	await _stand(Vector2(Highway.LAND_X[0], 0.0), Vector2(1.0, 0.0))
	var ear: Node3D = level.get_viewport().get_audio_listener_3d()
	var engines_ok := 0
	var engines_bad: Array[String] = []
	var worst := 0.0
	var seen := {}
	var honk_log: Array[String] = []
	var zoom_hi := 0.0
	var zoom_lo := 9.0
	var zoom_car := ""
	var zoom_before := 1.0
	var zoom_after := 1.0
	var near := 99.0
	for i in _secs(SOUND_WATCH):
		await physics_frame
		for car: RoadCar in highway.traffic:
			if not is_instance_valid(car) or car.is_queued_for_deletion():
				continue
			var lane: int = car.get_meta("lane")
			var out: int = car.get_meta("out")
			var key := "%d_%d" % [lane, out]
			var engine: AudioStreamPlayer3D = car.get_node_or_null("Engine")
			var sounds := Highway.sounds_of(lane, out)
			if not seen.has(key):
				var horn: AudioStreamPlayer3D = car.get("_horn")
				var stream: AudioStreamWAV = engine.stream if engine else null
				if (engine and engine.playing and stream.resource_path == sounds.engine and stream.loop_mode == AudioStreamWAV.LOOP_FORWARD
						and engine.bus == "SFX" and engine.unit_size == RoadCar.ENGINE_NEAR and engine.max_distance == RoadCar.ENGINE_FAR
						and (sounds.engine == Highway.TRUCK_ENGINE) == car.truck and horn and horn.stream.resource_path == sounds.horn):
					engines_ok += 1
				else:
					engines_bad.append(car.name)
				seen[key] = {"car": car, "lane": lane, "out": out, "at": sounds.honk_at, "first": car.get("_driven")}
			seen[key].honked_at = car.honked_at
			seen[key].honks = car.honks
			seen[key].last = car.get("_driven")
			if engine == null:
				continue
			# Its zoom, from the ear as the car has it on this tick.
			var to_ear := ear.global_position - (car.global_position + Vector3(0, RoadCar.BODY.y, 0))
			var toward := car.global_basis.z.dot(to_ear.normalized()) * car.speed
			var want := clampf(RoadCar.ZOOM_SPEED / (RoadCar.ZOOM_SPEED - toward), RoadCar.ZOOM_PITCH.x, RoadCar.ZOOM_PITCH.y)
			worst = maxf(worst, absf(engine.pitch_scale - want))
			# The southbound slow lane's car that passes him nearest: its pitch a metre and more before and after.
			if lane == 0:
				var along := car.global_position.z - player.global_position.z
				if absf(along) < 1.0:
					near = minf(near, Vector2(to_ear.x, to_ear.z).length())
				if along < -6.0 and along > -8.0:
					zoom_before = engine.pitch_scale
					zoom_car = key
				elif along > 6.0 and along < 8.0 and key == zoom_car:
					zoom_after = engine.pitch_scale
					zoom_hi = maxf(zoom_hi, zoom_before)
					zoom_lo = minf(zoom_lo, zoom_after)
	var honked := 0
	var silent := 0
	var timed := 0
	var wrong: Array[String] = []
	for key in seen:
		var c: Dictionary = seen[key]
		var at: float = c.at
		var step: float = Highway.SPEEDS[c.lane] / float(Engine.physics_ticks_per_second)
		# Only cars met before where they'd honk and seen past it are timed.
		if at >= 0.0 and c.first < at and c.last >= at + step:
			timed += 1
			if c.honks == 1 and c.honked_at >= at and c.honked_at < at + step + 0.001:
				honked += 1
				honk_log.append("%s at %.1f m (%s)" % [key, c.honked_at, Highway.sounds_of(c.lane, c.out).horn.get_file()])
			else:
				wrong.append("%s honked %d times at %.2f m for %.2f m" % [key, c.honks, c.honked_at, at])
		elif at < 0.0:
			if c.honks == 0:
				silent += 1
			else:
				wrong.append("%s honked %d times, none due" % [key, c.honks])
	_check("each car on the road has its engine, a car's or a truck's loop, playing, heard from where it is, and its own horn",
		engines_ok >= 10 and engines_bad.is_empty(), "%d cars, %d not: %s" % [engines_ok, engines_bad.size(), engines_bad])
	_check("the zoom: its engine's pitch raised as it comes and dropped as it goes, on every tick as from the game's ear",
		worst < 1e-4 and zoom_hi > 1.1 and zoom_lo < 0.9 and near < 3.0,
		"at worst %.6f off; the nearest car past him %.2f m off, %.3f 7 m before and %.3f 7 m after, a drop of %.1f semitones"
		% [worst, near, zoom_hi, zoom_lo, 12.0 * log(zoom_hi / maxf(zoom_lo, 0.01)) / log(2.0)])
	_check("random horns: each car that honks on its own does it once, where its sounds have it, the others not",
		timed >= 2 and honked == timed and wrong.is_empty() and silent >= 5,
		"%d of %d honked where due, %d silent; %s" % [honked, timed, silent, wrong if wrong else ", ".join(honk_log)])


## How far the camera is from what it aims at just now (m): its height over it, over the sine of its pitch.
func _cam_distance() -> float:
	var anchor: Vector3 = level.get("_anchor")
	return (level.camera.global_position.y - anchor.y) / sin(deg_to_rad(level.camera_pitch))


## The camera as the city opens, him on the verge.
func _pull_open() -> void:
	var want: float = level.CAMERA_DISTANCE * level.CITY_PULL
	var extra: float = want - level.CAMERA_DISTANCE
	var got := _cam_distance()
	var haze: float = level.get("_env").fog_depth_begin
	_check("the camera opens pulled back CITY_PULL (1.4x) as far, %.2f m, the haze pushed out as far" % want,
		absf(got - want) < 0.01 and absf(haze - (18.0 + extra)) < 0.01, "%.2f m, the haze from %.2f m" % [got, haze])


## Sneaks him through the town fence's gap, east or west; the physics tick he crossed its line on, or -1.
func _through_gap(east: bool) -> int:
	var fx := City.fence_x()
	var crossed := -1
	Input.action_press("sneak")
	_move(Vector2(1.0 if east else -1.0, 0.0))
	for i in _secs(4.0):
		await physics_frame
		var x := player.global_position.x
		if crossed < 0 and (x > fx if east else x < fx):
			crossed = Engine.get_physics_frames()
		if x > fx + 0.6 if east else x < fx - 0.6:
			break
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	return crossed


## The camera through the town fence's gap and back: in to as it is over CITY_PULL_TIME, and out again.
func _pull() -> void:
	var fx := City.fence_x()
	var full: float = level.CAMERA_DISTANCE
	var pulled: float = full * level.CITY_PULL
	var time: float = level.CITY_PULL_TIME
	await _stand(Vector2(fx - 0.8, City.GAP_Z), Vector2(fx + 1.0, City.GAP_Z))
	await _wait(_secs(0.5))
	var before := _cam_distance()
	var crossed: int = await _through_gap(true)
	await _wait(maxi(crossed + _secs(time * 0.5) - Engine.get_physics_frames(), 0))
	var half := _cam_distance()
	await _wait(maxi(crossed + _secs(time + 0.2) - Engine.get_physics_frames(), 0))
	var past := _cam_distance()
	var haze: float = level.get("_env").fog_depth_begin
	_check("through the fence's gap, past the fence the camera eases in over CITY_PULL_TIME (2.5 s): halfway 1.2x, then as it is, %.1f m, the haze as it is" % full,
		absf(before - pulled) < 0.01 and crossed > 0 and absf(half - full * 1.2) < 0.3 and absf(past - full) < 0.01
		and absf(haze - 18.0) < 0.01, "%.2f m on the verge, %.2f m halfway, %.2f m past it, the haze from %.2f m"
		% [before, half, past, haze])
	crossed = await _through_gap(false)
	await _wait(maxi(crossed + _secs(time + 0.2) - Engine.get_physics_frames(), 0))
	var back := _cam_distance()
	_check("back through the gap, pulled back out again, %.2f m" % pulled, crossed > 0 and absf(back - pulled) < 0.01,
		"%.2f m" % back)


## Since 17 Dec 2026 (the author: "also passing the hightway the car horns should stop"): stood past the town fence, no
## car honks on its own, at least two of them due to while he's there; back on the verge, the next one due does.
func _quiet() -> void:
	var fx := City.fence_x()
	await _stand(Vector2(fx + 2.0, City.GAP_Z), Vector2(fx + 4.0, City.GAP_Z))
	var past: Vector2i = await _due(2)
	await _stand(Vector2(-1.0, 4.0), Vector2(1.0, 4.0))
	var back: Vector2i = await _due(1)
	_check("past the town fence, the highway behind him, no car honks on its own; back on the verge, they do again",
		past.x >= 2 and past.y == 0 and back.x >= 1 and back.y == back.x,
		"past it %d due, %d honked; back %d due, %d honked" % [past.x, past.y, back.x, back.y])


## Watches the cars till `want` of them have come to where they'd honk on its own (road_car.gd `honk_at`), at most 40 s:
## how many came to it, and how many honks they made there.
func _due(want: int) -> Vector2i:
	var watch := {}
	var due := 0
	var honked := 0
	for i in _secs(40.0):
		await physics_frame
		for car: RoadCar in highway.traffic:
			var key := String(car.name)
			if not watch.has(key):
				var pending := car.honk_at >= 0.0 and float(car.get("_driven")) < car.honk_at
				watch[key] = {"car": car, "at": car.honk_at, "honks": car.honks, "done": not pending}
				continue
			var w: Dictionary = watch[key]
			if w.done or not is_instance_valid(w.car):
				continue
			if float(w.car.get("_driven")) >= float(w.at):
				w.done = true
				due += 1
				honked += int(w.car.honks) - int(w.honks)
		if due >= want:
			break
	return Vector2i(due, honked)


## Whether `car` is in view: some corner of its box in the camera's frustum, and its front out of its bore.
func _in_view(car: RoadCar) -> bool:
	var front_z: float = car.front().z
	if (car.global_basis.z.z > 0.0 and front_z < City.NORTH) or (car.global_basis.z.z < 0.0 and front_z > City.SOUTH):
		return false
	var cam: Camera3D = level.camera
	for x: float in [-0.5, 0.5]:
		for y: float in [0.0, 1.0]:
			for z: float in [-0.5, 0.5]:
				if cam.is_position_in_frustum(car.global_transform * Vector3(x * car.width, y * car.height, z * car.length)):
					return true
	return false


## Calls `on_frame` each frame after every other node's _process (the camera placed, the marks worked out), as the frame
## is drawn: what the player sees.
class Watcher extends Node:
	var on_frame: Callable

	func _process(_delta: float) -> void:
		if on_frame.is_valid():
			on_frame.call()


## What the marks' check has seen from one strip: each car's (lane, tick out) first tick with its mark up, its first in view,
## its last mark, the cars it doesn't time (marked or in view as it started), and how its marks were placed.
var _mk := {}


## One frame of the marks' check, as it's drawn.
func _mark_frame() -> void:
	var tick := Engine.get_physics_frames()
	var cam: Camera3D = level.camera
	var screen: Vector2 = level.get_viewport().get_visible_rect().size
	var px := screen.y / 720.0
	var inset := CarMarks.INSET * px
	var marked := {}
	for mark: Dictionary in level.car_marks.marks:
		marked[Vector2i(mark.lane, mark.out)] = mark
	var cars := {}
	for car: RoadCar in highway.traffic:
		if is_instance_valid(car) and not car.is_queued_for_deletion():
			cars[Vector2i(car.get_meta("lane"), car.get_meta("out"))] = car
	if _mk.first:
		_mk.first = false
		for key in marked:
			_mk.skip[key] = true
		for key in cars:
			if _in_view(cars[key]):
				_mk.skip[key] = true
	for key in marked:
		if not _mk.first_mark.has(key):
			_mk.first_mark[key] = tick
		_mk.last_mark[key] = marked[key]
	for key in cars:
		var car: RoadCar = cars[key]
		if not _in_view(car):
			continue
		if marked.has(key):
			_mk.shown_in_view += 1
		if _mk.first_view.has(key):
			continue
		_mk.first_view[key] = tick
		if _mk.skip.has(key) or not _mk.last_mark.has(key):
			continue
		# Where it shows first: its front's middle, on the road, on the screen, kept on the screen as the mark is.
		var front := cam.unproject_position(car.front())
		var way := (cam.unproject_position(car.front() + car.global_basis.z) - front).normalized()
		var mark: Dictionary = _mk.last_mark[key]
		var off: float = mark.at.distance_to(front.clamp(Vector2(inset, inset), screen - Vector2(inset, inset))) / px
		var edge := minf(minf(mark.at.x, screen.x - mark.at.x), minf(mark.at.y, screen.y - mark.at.y)) - inset
		var where := "a tunnel's mouth" if edge > 0.5 else ("the top" if mark.at.y - inset < 0.5 else ("the bottom"
			if screen.y - inset - mark.at.y < 0.5 else "a side"))
		_mk.edges[where] = _mk.edges.get(where, 0) + 1
		_mk.worst_at = maxf(_mk.worst_at, off)
		_mk.worst_way = minf(_mk.worst_way, way.dot(mark.way))
		_mk.placed += 1
		if off > MARK_NEAR or way.dot(mark.way) < 0.95:
			_mk.misplaced += 1


## The warning marks, him standing on each strip facing the road, the camera settled, for MARK_WATCH there: each car's first
## tick with its mark up, and its first in view, by the camera's own frustum test (`_in_view`), not the marks' sums.
func _marks() -> void:
	var watcher := Watcher.new()
	watcher.process_priority = 1000
	root.add_child(watcher)
	var leads: Array[float] = []
	var shown_in_view := 0
	var placed := 0
	var misplaced := 0
	var unmet := 0
	var worst_at := 0.0
	var worst_way := 1.0
	var edges := {}
	for spot: float in [Highway.LAND_X[0], Highway.LAND_X[1], Highway.LAND_X[2], Highway.LAND_X[3]]:
		await _stand(Vector2(spot, 0.0), Vector2(spot + 1.0, 0.0))
		await _wait(_secs(2.0))
		_mk = {"first": true, "skip": {}, "first_mark": {}, "first_view": {}, "last_mark": {}, "shown_in_view": 0,
			"placed": 0, "misplaced": 0, "worst_at": 0.0, "worst_way": 1.0, "edges": edges}
		var until := Engine.get_physics_frames() + _secs(MARK_WATCH)
		watcher.on_frame = _mark_frame
		await _wait(_secs(MARK_WATCH))
		watcher.on_frame = Callable()
		for key in _mk.first_mark:
			if _mk.skip.has(key):
				continue
			if _mk.first_view.has(key):
				leads.append((_mk.first_view[key] - _mk.first_mark[key]) / float(Engine.physics_ticks_per_second))
			elif _mk.first_mark[key] < until - _secs(CarMarks.WARN + 0.1):
				unmet += 1
		shown_in_view += _mk.shown_in_view
		placed += _mk.placed
		misplaced += _mk.misplaced
		worst_at = maxf(worst_at, _mk.worst_at)
		worst_way = minf(worst_way, _mk.worst_way)
	watcher.queue_free()
	leads.sort()
	var ok := leads.size() >= 8 and leads[0] >= CarMarks.WARN - MARK_SLACK and leads[-1] <= CarMarks.WARN + MARK_SLACK
	_check("each car coming into view has its mark up first, WARN (1.5 s) before, and none for a car that doesn't come in",
		ok and unmet == 0, "%d cars, %.3f to %.3f s before, %d marked and never in view" % [leads.size(),
		leads[0] if leads else 0.0, leads[-1] if leads else 0.0, unmet])
	_check("a mark never shows while its car's in view: it's gone as its car comes in", shown_in_view == 0,
		"%d frames" % shown_in_view)
	_check("each mark where its car comes in, at the screen's edge or a tunnel's mouth, its arrow the way the car's coming",
		placed >= 8 and misplaced == 0, "%d placed (%s), %d not; at most %.0f px (at 720 high) off its front, the arrow at worst %.3f along its way"
		% [placed, ", ".join(edges.keys().map(func(k): return "%d at %s" % [edges[k], k])), misplaced, worst_at, worst_way])


## Printed, not checked: how hard it is, as built. A run straight across a carriageway at z 0, from strip to strip, at a
## steady pace, started on every third tick over a minute: hit if he's within a car's reach (its half width and HIT_REACH
## across, its half length and HIT_REACH along, and since 17 Dec 2026 its speed's SCARE_AHEAD on ahead of it, where it
## startles him) while it's there. And how long a car shows on screen before it reaches
## him, at the game camera, him on the verge and on the median.
func _measure() -> void:
	var tps := float(Engine.physics_ticks_per_second)
	var from := 1000
	var span := 60 * Engine.physics_ticks_per_second
	for side: Array in [[[0, 1], -0.3, City.ROAD + 0.3, "southbound"], [[2, 3], City.ROAD + City.MEDIAN - 0.3,
			City.ROAD * 2.0 + City.MEDIAN + 0.3, "northbound"]]:
		var passes := {}
		for lane: int in side[0]:
			passes[lane] = _passes(lane, 0.0, from + span + 200, Highway.HIT_REACH)
		for pace: Array in [[4.0, "running"], [2.0, "walking"]]:
			var hit_n := 0
			var tries := 0
			var wait := 0
			var longest := 0
			for t0 in range(from, from + span, 3):
				var hit := false
				for lane: int in side[0]:
					var lx: float = Highway.LANE_X[lane]
					var half_w := Highway.width_of(lane) * 0.5 + Highway.HIT_REACH
					var t_in: float = t0 + (lx - half_w - side[1]) / pace[0] * tps
					var t_out: float = t0 + (lx + half_w - side[1]) / pace[0] * tps
					for pass_: Vector2 in passes[lane]:
						if pass_.y > t_in and pass_.x - Highway.SCARE_AHEAD * tps < t_out:
							hit = true
							break
					if hit:
						break
				tries += 1
				if hit:
					hit_n += 1
					wait += 3
					longest = maxi(longest, wait)
				else:
					wait = 0
			print("    measured: %s across %s at a random moment, hit %d%% of the time; the longest wait for a clear run %.1f s"
				% [pace[1], side[3], roundi(100.0 * hit_n / tries), longest / tps])
	var cam: Camera3D = level.camera
	for spot: Array in [[Vector2(-0.6, 0.0), 0, "southbound's slow lane, from the top, him on the verge"],
			[Vector2(City.ROAD + City.MEDIAN - 0.4, 0.0), 2, "northbound's fast lane, from the bottom, him on the median"]]:
		player.place(Vector3(spot[0].x, 0.02, spot[0].y))
		await _wait(_secs(2.0))
		var lane: int = spot[1]
		var lx: float = Highway.LANE_X[lane]
		var way: int = Highway.WAYS[lane]
		var seen_at := 0.0
		for k in 400:
			var dz := -way * k * 0.1
			var local := cam.global_transform.affine_inverse() * Vector3(lx, 0.7, player.global_position.z + dz)
			if local.z < 0.0 and absf(atan2(local.y, -local.z)) <= deg_to_rad(cam.fov * 0.5):
				seen_at = absf(dz)
		print("    measured: a car's front on screen %.1f m before it reaches him, %.2f s at %.1f m/s (%s)" % [seen_at,
			seen_at / Highway.SPEEDS[lane], Highway.SPEEDS[lane], spot[2]])


func _finish() -> void:
	_move(Vector2.ZERO)
	Input.action_release("run")
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

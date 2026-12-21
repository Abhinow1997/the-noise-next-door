extends SceneTree
## Film capture driver for The Noise Next Door (Assignment 10's walkthrough film). Not a test and not a playtest.
##
## It runs the real main scene (res://main.tscn) and plays it only through the keyboard's input path: InputEventKey
## events sent through Input.parse_input_event(), as a keyboard sends them. It chooses which keys to hold from what it
## observes each physics tick (his position, a node's place, whether a prompt is up). It never places or teleports him,
## never ticks a task, never turns collision or sight off, and calls no test-only shortcut. Where a route starts from a
## developer-menu start point (DevMenu._next, exactly what F1 and `-- --dev-start=` set), the film labels it.
##
## Route from the environment: FILM_ROUTE = launch | camp | run | continue | home | probe-camp | probe-run | probe-city.
## Every key down and up is logged with its physics tick and frame to FILM_LOG (JSON lines). FILM_FPS (30) turns
## process frames into video seconds (Movie Maker writes one frame each, drawn or not). It quits 0 once its route's expected outcome is seen, 1 if it isn't.
##
## Written by Claude Code, 20 Dec 2026, for the films' session. Lives in the reel; copied into the capture checkout.

const DevMenu := preload("res://scripts/dev_menu.gd")
const Forest := preload("res://scripts/forest.gd")
const Campsite := preload("res://scripts/campsite.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")

signal ticked

const POINTS := {"camp": "fire", "run": "run", "home": "home", "probe-camp": "fire", "probe-run": "run",
	"probe-city": "city"}
## The 8 key directions on screen (x right, y down) and the keys for each axis.
const DIRS := [Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1),
	Vector2i(0, -1), Vector2i(1, -1)]

var level: Node
var route := ""
var fps := 30.0
var _log: FileAccess
var _dir := Vector2i.ZERO
var _down := {}
var _ticks := 0
var _last_pos := Vector2.INF
var _still := 0
var _start_at := {}


func _initialize() -> void:
	route = OS.get_environment("FILM_ROUTE")
	if OS.get_environment("FILM_FPS") != "":
		fps = float(OS.get_environment("FILM_FPS"))
	var path := OS.get_environment("FILM_LOG")
	if path != "":
		_log = FileAccess.open(path, FileAccess.WRITE)
	var probe := Probe.new()
	probe.driver = self
	probe.process_physics_priority = 1000
	root.add_child(probe)
	var point: String = POINTS.get(route, "")
	if point != "":
		DevMenu._next = point
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	_note("start", {"route": route, "dev_point": point, "physics_ticks": Engine.physics_ticks_per_second,
		"user_data": OS.get_user_data_dir()})
	_run()


class Probe extends Node:
	var driver: Object

	func _physics_process(_delta: float) -> void:
		driver.call("_step")

	func _notification(what: int) -> void:
		if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_IN:
			driver.call("_note", "window_focus", {"in": what == NOTIFICATION_APPLICATION_FOCUS_IN})


func _step() -> void:
	_ticks += 1
	_hold_keys()
	ticked.emit()


## Godot lets go of every pressed key when its window loses focus (another window opening, a click elsewhere on the
## desktop), seen in the first windowed takes of 20 Dec 2026: he stopped on the trail and sat down. So a key the route
## is holding and the game no longer has down is pressed again, by the same kind of event, on the next physics tick.
func _hold_keys() -> void:
	for k: int in _down.keys():
		# A press reaches Input's state as the next frame starts: give it three ticks before calling it let go.
		if _ticks - int(_down[k]) >= 3 and not Input.is_key_pressed(k as Key):
			var ev := InputEventKey.new()
			ev.keycode = k as Key
			ev.physical_keycode = k as Key
			ev.pressed = true
			Input.parse_input_event(ev)
			_note("key_repressed", {"key": OS.get_keycode_string(k)})


# --- the log ---------------------------------------------------------------------------------------------------------

func _note(event: String, data: Dictionary = {}) -> void:
	var line := {"tick": Engine.get_physics_frames(), "drawn": Engine.get_frames_drawn(),
		"process": Engine.get_process_frames(), "t_video": snappedf(Engine.get_process_frames() / fps, 0.001),
		"event": event}
	var p: Variant = _pos_or_null()
	if p != null:
		line["pos"] = [snappedf(p.x, 0.01), snappedf(p.y, 0.01)]
	line.merge(data)
	var text := JSON.stringify(line)
	print("FILM ", text)
	if _log:
		_log.store_line(text)
		_log.flush()


func _finish(ok: bool, why: String) -> void:
	_set_dir(Vector2i.ZERO)
	for k in _down.keys():
		_key(k, false)
	_note("finish", {"ok": ok, "why": why})
	if _log:
		_log.close()
	quit(0 if ok else 1)


# --- observation -----------------------------------------------------------------------------------------------------

func _player() -> Node3D:
	var lv: Node = current_scene if current_scene else level
	if lv and is_instance_valid(lv) and lv.get("player"):
		return lv.player
	return null


func _pos_or_null() -> Variant:
	var p := _player()
	if p == null or not is_instance_valid(p) or not p.is_inside_tree():
		return null
	return Vector2(p.global_position.x, p.global_position.z)


func _pos() -> Vector2:
	var p: Variant = _pos_or_null()
	return p if p != null else Vector2.ZERO


func _find(script_path: String, from: Node = null) -> Node:
	var s := load(script_path)
	var stack: Array[Node] = [from if from else root]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n.get_script() == s:
			return n
		for c in n.get_children():
			stack.append(c)
	return null


# --- input: real key events only -------------------------------------------------------------------------------------

func _key(keycode: int, pressed: bool) -> void:
	if pressed == _down.has(keycode):
		return
	var ev := InputEventKey.new()
	ev.keycode = keycode as Key
	ev.physical_keycode = keycode as Key
	ev.pressed = pressed
	Input.parse_input_event(ev)
	if pressed:
		_down[keycode] = _ticks
	else:
		_down.erase(keycode)
	_note("key", {"key": OS.get_keycode_string(keycode), "down": pressed})


func _tap(keycode: int, hold_ticks := 3) -> void:
	_key(keycode, true)
	await _wait(hold_ticks)
	_key(keycode, false)
	await _wait(2)


func _wait(n: int) -> void:
	for i in n:
		await ticked


func _secs(s: float) -> void:
	await _wait(int(round(s * Engine.physics_ticks_per_second)))


func _set_dir(d: Vector2i) -> void:
	if d == _dir:
		return
	_dir = d
	_key(KEY_D, d.x > 0)
	_key(KEY_A, d.x < 0)
	_key(KEY_S, d.y > 0)
	_key(KEY_W, d.y < 0)


## Hold the move keys whose screen way best matches `way` on the ground, as the camera turns it. Keeps the keys it
## holds while they're within 30 degrees of the way, so it doesn't flicker between two neighbours.
func _steer(way: Vector2) -> void:
	if way.length() < 0.001:
		_set_dir(Vector2i.ZERO)
		return
	var cam: Camera3D = (current_scene if current_scene else level).get("camera")
	var w3 := Vector3(way.x, 0.0, way.y).normalized().rotated(Vector3.UP, -cam.global_rotation.y)
	var screen := Vector2(w3.x, w3.z)
	if _dir != Vector2i.ZERO and absf(screen.angle_to(Vector2(_dir).normalized())) < deg_to_rad(30.0):
		return
	var i := posmod(int(round(screen.angle() / (PI / 4.0))), 8)
	_set_dir(DIRS[i])


## Walk (or run, or sneak) to `target`, steering each tick; true once within `near`, false after `most` ticks.
func _go_to(target: Vector2, near := 0.5, most := 900, run := false, sneak := false) -> bool:
	_key(KEY_SHIFT, run)
	_key(KEY_CTRL, sneak)
	for i in most:
		var d := target - _pos()
		if d.length() <= near:
			return true
		_steer(d)
		_watch_stuck()
		await ticked
	_note("go_to_ran_out", {"target": [target.x, target.y]})
	return false


func _follow(points: Array, near := 1.2, last_near := 0.5, run := false, sneak := false) -> bool:
	for i in points.size():
		var ok := await _go_to(points[i], last_near if i == points.size() - 1 else near, 900, run, sneak)
		if not ok:
			return false
	return true


func _stop() -> void:
	_set_dir(Vector2i.ZERO)
	_key(KEY_SHIFT, false)
	_key(KEY_CTRL, false)


func _watch_stuck() -> void:
	var p := _pos()
	if p.distance_to(_last_pos) < 0.005:
		_still += 1
		if _still == 90:
			_note("stuck")
	else:
		_still = 0
	_last_pos = p


func _until(cond: Callable, most_ticks: int) -> bool:
	for i in most_ticks:
		if cond.call():
			return true
		await ticked
	return false


# --- routes ----------------------------------------------------------------------------------------------------------

func _run() -> void:
	await _wait(2)
	match route:
		"launch":
			await _route_launch()
		"camp":
			await _route_camp()
		"run":
			await _route_run()
		"continue":
			await _route_continue()
		"home":
			await _route_home()
		"probe-camp", "probe-run", "probe-city":
			await _probe()
		_:
			_finish(false, "unknown route '%s'" % route)


func _probe() -> void:
	await _secs(2.0)
	var lv: Node = current_scene
	_note("probe", {"camera_yaw_deg": rad_to_deg(lv.camera.global_rotation.y)})
	if lv.get("campsite") and lv.campsite:
		for p in lv.campsite.people:
			_note("person", {"name": p.name, "state": p.state, "at": [p.global_position.x, p.global_position.z]})
		_note("bush", {"at": [lv.campsite.bush.global_position.x, lv.campsite.bush.global_position.z]})
	if route == "probe-run":
		var lane := _find("res://scripts/chase_lane.gd")
		if lane:
			var way: PackedVector2Array = lane.way_from(ChaseLane.MOUTH)
			var pts: Array = []
			for v in way:
				pts.append([snappedf(v.x, 0.1), snappedf(v.y, 0.1)])
			_note("lane_way", {"points": pts})
	if route == "probe-city":
		for i in 30:
			await _secs(1.0)
			_note("city_t", {"s": i})
	_finish(true, "probe done")


## Launch: the title (no save), New Game, the prompt to wake him, F (his leap out of the hollow), then the trail the
## moth leads him along, to the camp's edge and the tutorial's first pan.
func _route_launch() -> void:
	await _secs(3.5)
	_note("title_seen")
	await _tap(KEY_ENTER)
	_note("new_game_chosen")
	var lv: Node = current_scene
	var prompt_up := await _until(_wake_prompt_up.bind(lv), 900)
	_note("wake_prompt", {"up": prompt_up})
	await _secs(1.0)
	await _tap(KEY_F, 4)
	_note("jump_pressed")
	await _secs(2.5)
	var trail: Array = []
	for v: Vector2 in Forest.TRAIL_POINTS:
		if v.x > _pos().x + 0.5:
			trail.append(v)
	var ok := await _follow(trail.slice(0, 2), 1.2, 1.2, false)
	# A7's jump on flat ground (the hollow's leap above is the leap pose, not the `jump` clip): F once, on the move.
	_note("ground_jump")
	await _tap(KEY_F, 4)
	await _secs(0.8)
	ok = ok and await _follow(trail.slice(2), 1.4, 1.0, true)
	_stop()
	await _secs(9.0)
	_finish(ok, "trail followed to the camp's edge" if ok else "trail not reached")


func _wake_prompt_up(lv: Node) -> bool:
	var w: Variant = lv.get("_wake_prompt")
	return w != null and is_instance_valid(w) and w.modulate.a > 0.95


func _people_text(lv: Node) -> Array:
	var out: Array = []
	for p in lv.campsite.people:
		out.append([p.name, p.state, snappedf(p.global_position.x, 0.01), snappedf(p.global_position.z, 0.01)])
	return out


## The camp, at F1's "fire" point (the tutorial over, the fire burning; labelled in the film): F3 on, a sneak into the
## bush, one laugh from it, and what the camp's map does with it, watched till it sleeps again.
func _route_camp() -> void:
	var lv: Node = current_scene
	# Time to see the camp before F3 (the cones, the smoke, the cooler), and the map's label asleep after it.
	await _secs(4.0)
	await _tap(KEY_F3)
	_note("f3_on")
	await _secs(3.0)
	var bush: Vector3 = lv.campsite.bush.global_position
	var b := Vector2(bush.x, bush.z)
	var spot := b + (_pos() - b).normalized() * 1.5
	var ok := await _go_to(spot, 0.2, 600, false, true)
	_stop()
	await _secs(1.0)
	_note("by_bush", {"ok": ok, "hiding": lv.player.hiding_in != null, "people": _people_text(lv),
		"awake": lv.campsite.leads.awake})
	# His laugh works only out of hiding (player.gd: no chitter while hiding_in); then into the bush.
	await _tap(KEY_SPACE, 4)
	_note("laughed")
	for p in lv.campsite.people:
		_start_at[p.name] = p.global_position
	await _secs(0.6)
	var hid := await _go_to(b, 0.25, 300, false, true)
	_stop()
	_note("in_bush", {"ok": hid, "hiding": lv.player.hiding_in != null})
	var sent_before: int = lv.campsite.leads.sent_log.size()
	var far := {}
	for i in 40:
		await _secs(0.5)
		for p in lv.campsite.people:
			far[p.name] = maxf(float(far.get(p.name, 0.0)), p.global_position.distance_to(_start_at.get(p.name, p.global_position)))
		_note("watch", {"people": _people_text(lv), "awake": lv.campsite.leads.awake,
			"leads": lv.campsite.leads.leads.size(), "sent": lv.campsite.leads.sent_log.slice(sent_before),
			"hiding": lv.player.hiding_in != null})
		if i > 8 and not lv.campsite.leads.awake:
			break
	await _secs(4.0)
	# Who walked to it: the farthest each went from where they were at the laugh, while it was awake.
	var moved: Array = []
	for n in far:
		if float(far[n]) > 1.5:
			moved.append(n)
	_finish(moved.size() == 1, "walked to it: %s" % [moved])


## Level 1's end, at F1's "The run: the chase on" point (labelled): he runs the gully on the keys till the roll takes
## him out of the player's hands, then the road, the car, and the card, which writes the save.
func _route_run() -> void:
	var lv: Node = current_scene
	var lane := _find("res://scripts/chase_lane.gd")
	var way: PackedVector2Array = lane.way_from(ChaseLane.MOUTH)
	await _secs(0.2)
	_note("run_from", {"lane_points": way.size()})
	_key(KEY_SHIFT, true)
	var i := 0
	var sneak_ticks := 0
	var best := INF
	var since_best := 0
	while i < way.size() and not lv.player.rolling:
		var target: Vector2 = way[i]
		var d := target - _pos()
		if d.length() <= 1.2:
			i += 1
			best = INF
			continue
		if d.length() < best - 0.05:
			best = d.length()
			since_best = 0
		else:
			since_best += 1
		# Blocked (the rock squeeze lets him under only sneaking): sneak through, as a player would.
		if since_best > 20 and sneak_ticks == 0:
			_note("blocked_sneak")
			_key(KEY_SHIFT, false)
			_key(KEY_CTRL, true)
			sneak_ticks = 240
		if sneak_ticks > 0:
			sneak_ticks -= 1
			if sneak_ticks == 0:
				_key(KEY_CTRL, false)
				_key(KEY_SHIFT, true)
		if _ticks % 30 == 0:
			var pl: Node = lv.player
			var h: Variant = pl.get("held")
			_note("run_state", {"held": str(h.name) if h != null and is_instance_valid(h) else "", "hopping": pl.is_hopping(), "rolled": pl.get("rolled"), "rolls_from": lane.rolls_from(_pos()), "along": snappedf(lane.along_of(_pos()), 0.1), "bend": snappedf(float(lane.get("bend_s")), 0.1), "way_i": i})
		_steer(d)
		await ticked
	_stop()
	_note("hands_off", {"rolling": lv.player.rolling})
	var start := current_scene
	var save_path := "user://save.cfg"
	for t in 60 * 50:
		if FileAccess.file_exists(save_path) or current_scene != start:
			break
		await ticked
	var saved := FileAccess.file_exists(save_path)
	_note("save_seen", {"saved": saved, "path": ProjectSettings.globalize_path(save_path)})
	await _until(func() -> bool: return current_scene != start, 60 * 30)
	_note("title_back", {"title": current_scene != start})
	await _secs(3.0)
	_finish(saved, "the save was written as the card showed" if saved else "no save seen")


## A relaunch with the save on disk: the title (Continue lit), Enter, Level 2 at the verge; then he walks onto the
## road into the traffic till a car bowls him back, and tries again till he's over the first carriageway.
func _route_continue() -> void:
	# The title's items take focus under the pointer: park the pointer in the window's corner, off the menu, so a
	# pointer left over it (seen in the first take: Settings picked) doesn't choose for the keys. Not game input.
	await _secs(0.5)
	get_root().warp_mouse(Vector2(8, 700))
	_note("pointer_parked")
	await _secs(3.0)
	_note("title_seen", {"save_exists": FileAccess.file_exists("user://save.cfg")})
	await _tap(KEY_ENTER)
	_note("continue_chosen")
	var lv: Node = null
	var in_city := await _until(_in_city, 600)
	lv = current_scene
	_note("city", {"in_city": in_city})
	await _secs(7.0)
	# Into the traffic once: he steps off the kerb as a car in the near lane comes (the driver reads the cars, as a
	# player watches them), and walks on till the game bowls him back.
	var hits := 0
	var hit_ok := false
	var t_wait := await _until(_car_due.bind(lv, 0, 1.0, 1.4), 60 * 20)
	_note("step_in", {"car_due": t_wait})
	for t in 300:
		if lv.player.knocked:
			hit_ok = true
			break
		_steer(Vector2(1.0, 0.0))
		await ticked
	_stop()
	if hit_ok:
		hits += 1
		_note("hit", {"n": hits})
		await _until(func() -> bool: return not lv.player.knocked, 600)
		_note("back_up", {"x": _pos().x})
	await _secs(1.5)
	# Then across the first carriageway on a gap: no car due in either near lane for 3 s.
	var gap := await _until(_gap_clear.bind(lv, 3.2), 60 * 30)
	var cars: Array = []
	for car in lv.highway.traffic:
		if is_instance_valid(car):
			cars.append([snappedf(car.global_position.x, 0.1), snappedf(car.global_position.z, 0.1)])
	_note("gap", {"found": gap, "eta0": [_car_eta(lv, 0), _due_eta(lv, 0)], "eta1": [_car_eta(lv, 1), _due_eta(lv, 1)],
		"cars": cars, "next": [lv.highway.next_out(0), lv.highway.next_out(1)], "hw_tick": lv.highway.tick})
	_key(KEY_SHIFT, true)
	for t in 400:
		if lv.player.knocked:
			hits += 1
			_note("hit_again", {"n": hits})
			break
		if _pos().x > 8.0:
			break
		_steer(Vector2(1.0, 0.0))
		await ticked
	_stop()
	_note("across", {"x": _pos().x, "hits": hits})
	await _secs(3.0)
	_finish(hit_ok and _pos().x > 7.0, "hit %d time(s), then across to x %.1f" % [hits, _pos().x])


var _car_z := {}
var _car_z_tick := {}
var _car_eta_last := {}


## Seconds till a car in `lane` reaches his z, or INF; tracked by each car's z a tick apart.
func _car_eta(lv: Node, lane: int) -> float:
	var best := INF
	var lane_x: float = lv.highway.LANE_X[lane]
	for car in lv.highway.traffic:
		if not is_instance_valid(car) or absf(car.global_position.x - lane_x) > 1.2:
			continue
		var id: int = car.get_instance_id()
		var z: float = car.global_position.z
		if not _car_z.has(id):
			best = 0.0
		elif _car_z_tick.get(id, -1) == Engine.get_physics_frames():
			best = minf(best, float(_car_eta_last.get(id, INF)))
		else:
			var vz: float = (z - float(_car_z[id])) * Engine.physics_ticks_per_second
			var dz: float = _pos().y - z
			var e: float = dz / vz if absf(vz) > 0.5 and dz / vz > 0.0 else INF
			_car_eta_last[id] = e
			best = minf(best, e)
		if _car_z_tick.get(id, -1) != Engine.get_physics_frames():
			_car_z[id] = z
			_car_z_tick[id] = Engine.get_physics_frames()
	return best


func _car_due(lv: Node, lane: int, lo: float, hi: float) -> bool:
	var eta := _car_eta(lv, lane)
	return eta >= lo and eta <= hi


## Seconds till the lane's next car from its timetable (still in its bore's dark) reaches his z, as the game's own
## warning marks read it (highway.gd next_out(), z_at()); INF with none.
func _due_eta(lv: Node, lane: int) -> float:
	var hw: Node = lv.highway
	var out: int = hw.next_out(lane)
	if out < 0:
		return INF
	var z: float = hw.z_at(lane, out, hw.tick)
	var v: float = float(hw.WAYS[lane]) * float(hw.SPEEDS[lane])
	var eta: float = (_pos().y - z) / v
	return eta if eta > 0.0 else INF


func _gap_clear(lv: Node, secs: float) -> bool:
	var a := minf(_car_eta(lv, 0), _due_eta(lv, 0))
	var b := minf(_car_eta(lv, 1), _due_eta(lv, 1))
	return a > secs and b > secs


func _in_city() -> bool:
	return current_scene != null and current_scene.get("city") != null and current_scene.city != null


## The ending, at F1's "Home: at his tree" point (labelled): out of the player's hands from start to end.
func _route_home() -> void:
	var start := current_scene
	var title := await _until(func() -> bool: return current_scene != start, 60 * 100)
	_note("scene_changed", {"to_title": title})
	await _secs(4.0)
	_finish(title, "the ending played to the title")

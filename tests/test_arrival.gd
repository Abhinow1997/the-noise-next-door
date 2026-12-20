extends SceneTree
## Level 2's arrival on the kerb strip (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase 2 of the city builds, the
## arrival"; Level 2's revision, beat 4 and C11), through the real game from F1's city start, with real input. It checks:
##   - the city's TO DO list: its eight tasks, the canvas's, names 4 to 7 words and hints 5 at most, seven on the list and
##     the finale's one to come (since 19 Dec 2026, "task 7, two dogs shut in the yards": the dogs' on the list; since
##     20 Dec 2026, "task 4 taken out, the bin left as a prop" and "task 5 taken out, the birdbath left as a prop": the
##     bin's and the birdbath's off it; and "what the city builds, the car park's shopping cart": the cart's on it); as Level 2 opens the list shows the road's alone, and it's the key task at the bottom of
##     the screen;
##   - his two new clips, `sniff` and `rub_paws`, in his rig, played once each (not looping);
##   - C11: sneaking through the fence's gap onto the kerb strip, on the tick he's on it the road's task ticks (its
##     chime), the town's six come on the list, and the keys are held; he stops dead, then sniffs (`sniff`), then rubs
##     his paws (`rub_paws`) with his grin, ARRIVAL (2.5 s) in all; then the keys are his, and the TO DO page comes up
##     on its own with seven on it, the road crossed off and the town's six, and goes PAGE_UP later; he walks on, with
##     nothing at the bottom of the screen;
##   - the finale's (the van's), put on (`add_finale()`), comes up as the key task at the bottom of the screen, not on the page;
##   - once: back through the gap and in again, no second arrival;
##   - out of the kerb drain, the same arrival.
## Run it from the project folder:
##   bash scripts/run-test.sh test_arrival.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 17 Dec 2026.

const City := preload("res://scripts/city.gd")
const Culvert := preload("res://scripts/culvert.gd")
const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const CityTasks := preload("res://scripts/city_tasks.gd")
const RaccoonFace := preload("res://scripts/raccoon_face.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]

var level: Node
var city: Node3D
var player: Player
var arrival: CityArrival
var plan: Control
var tasks: CityTasks
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's arrival: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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
	plan = level.get("_plan")
	tasks = level.get("tasks") as CityTasks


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


func _clip() -> String:
	var anim: AnimationPlayer = player.model.get("_anim")
	return anim.assigned_animation if anim else ""


func _mouth_shown() -> bool:
	for node in level.get_children():
		if node.get_script() == RaccoonFace:
			var mouth: MeshInstance3D = node.get("_mouth")
			return mouth != null and mouth.visible
	return false


func _words(text: String) -> int:
	return text.split(" ", false).size()


func _run() -> void:
	await _load_city()
	_check("F1's city start builds his arrival and the city's TO DO page, with the city's tasks", arrival != null
		and plan != null and tasks != null and arrival.player == player and arrival.tasks == tasks and arrival.plan == plan)
	if arrival == null or tasks == null:
		_finish()
		return
	var names := ""
	var sized := true
	for task: Dictionary in tasks.list + CityTasks.FINALE:
		sized = sized and _words(task.text) >= 4 and _words(task.text) <= 7 and _words(task.hint) <= 5
		names += "%s; " % task.text
	_check("the city's eight tasks, the canvas's, names 4 to 7 words, hints 5 at most: seven on the list, the finale's one"
		+ " to come", tasks.list.size() == 7 and CityTasks.FINALE.size() == 1 and sized
		and tasks.list[0].id == "road" and tasks.list[0].text == "Cross the road like a chicken", names)
	await _wait(_secs(0.5))
	_check("as Level 2 opens the list shows the road's alone, the key task at the bottom of the screen",
		plan.listed().size() == 1 and plan.listed()[0].id == "road" and plan.key_showing() == "road" and not plan.open,
		"listed %d, key \"%s\"" % [plan.listed().size(), plan.key_showing()])

	# His new clips.
	var anim: AnimationPlayer = player.model.get("_anim")
	var clips := ""
	var once := true
	for name: String in ["sniff", "rub_paws"]:
		var a: Animation = anim.get_animation(name) if anim and anim.has_animation(name) else null
		once = once and a != null and a.loop_mode == Animation.LOOP_NONE
		clips += "%s %.3f s; " % [name, a.length if a else -1.0]
	_check("his rig has his two new clips, sniff and rub_paws, each played once (not looping)", once, clips)

	# Through the gap: his arrival.
	var fx := City.fence_x()
	await _stand(Vector2(fx - 1.0, City.GAP_Z), Vector2(fx + 2.0, City.GAP_Z))
	var chimes0: int = level.sound_counts.get("SFX-TASK-DONE", 0)
	Input.action_press("sneak")
	_move(Vector2.RIGHT)
	var waited := 0
	while not arrival.arrived and waited < _secs(4.0):
		await physics_frame
		waited += 1
	var at := player.global_position
	_check("C11: sneaking through the fence's gap, on the kerb strip he's arrived (%.2f m past the fence): the road's task"
		% (at.x - fx) + " ticked, the town's six on the list, the keys held", arrival.arrived and tasks.is_done("road")
		and tasks.revealed and player.input_locked and at.x > fx + CityArrival.ON_TOWN and at.x < fx + City.KERB,
		"x %.2f" % at.x)
	var start: int = arrival.arrived_tick
	var sniff_from := -1
	var rub_from := -1
	var free_at := -1
	var moved := 0.0
	var speed := 0.0
	var mouth_sniff := 0
	var mouth_rub := 0
	var rub_ticks := 0
	var page_at := -1
	var page_listed := 0
	for i in _secs(CityArrival.ARRIVAL + 1.0):
		await physics_frame
		var t: int = arrival._tick - start
		var clip := _clip()
		if clip == "sniff" and sniff_from < 0:
			sniff_from = t
		if clip == "rub_paws" and rub_from < 0:
			rub_from = t
		if player.input_locked:
			moved = maxf(moved, _v2(player.global_position).distance_to(_v2(at)))
			if t > 1:
				speed = maxf(speed, player.velocity.length())
		elif free_at < 0:
			free_at = t
			Input.action_release("sneak")
			_move(Vector2.ZERO)
		if player.gesture == "sniff" and sniff_from >= 0 and t > sniff_from + 3:
			mouth_sniff += int(_mouth_shown())
		if player.gesture == "rub_paws" and rub_from >= 0 and t > rub_from + 3:
			rub_ticks += 1
			mouth_rub += int(_mouth_shown())
		if plan.open and page_at < 0:
			page_at = t
			page_listed = plan.listed().size()
	var tps := float(Engine.physics_ticks_per_second)
	_check("the road's chime as it ticks", level.sound_counts.get("SFX-TASK-DONE", 0) == chimes0 + 1,
		"%d chimes" % (level.sound_counts.get("SFX-TASK-DONE", 0) - chimes0))
	_check("he stops dead and stays put through it (moved %.3f m, at most %.3f m/s after a tick)" % [moved, speed],
		moved < 0.05 and speed < 0.01)
	_check("he stands, then sniffs (sniff, from %.2f s), then rubs his paws (rub_paws, from %.2f s)" % [sniff_from / tps,
		rub_from / tps], absi(sniff_from - _secs(CityArrival.STOP)) <= 1
		and absi(rub_from - _secs(CityArrival.STOP + CityArrival.SNIFF)) <= 1)
	_check("he grins as he rubs his paws, his face's (%d of %d ticks), and not as he sniffs" % [mouth_rub, rub_ticks],
		rub_ticks > 0 and mouth_rub == rub_ticks and mouth_sniff == 0)
	_check("C11: ARRIVAL (%.1f s) on, the keys are his again (%.3f s)" % [CityArrival.ARRIVAL, free_at / tps],
		absi(free_at - _secs(CityArrival.ARRIVAL)) <= 1 and player.gesture == "")
	_check("C11: then the TO DO page comes up on its own, once, with seven on it, the road crossed off and the town's"
		+ " six (%.3f s)" % (page_at / tps), page_at >= free_at and page_at <= free_at + 2 and page_listed == 7
		and plan.listed()[0].id == "road" and tasks.is_done("road"), "%d listed" % page_listed)
	var on := player.global_position
	_move(Vector2.RIGHT)
	await _wait(_secs(1.0))
	_move(Vector2.ZERO)
	_check("he walks on, the page up, nothing at the bottom of the screen: the finale's not yet on",
		_v2(player.global_position).distance_to(_v2(on)) > 0.8 and plan.open and plan.key_showing() == ""
		and tasks.key_task().is_empty(), "%.2f m, key \"%s\"" % [_v2(player.global_position).distance_to(_v2(on)),
		plan.key_showing()])
	var up_for := 0
	while plan.open and up_for < _secs(CityArrival.PAGE_UP + 2.0):
		await physics_frame
		up_for += 1
	var up_total := (up_for + _secs(1.0) + (_secs(CityArrival.ARRIVAL + 1.0) - page_at)) / tps
	_check("the page goes on its own, PAGE_UP (%.1f s) after it came up (%.2f s)" % [CityArrival.PAGE_UP, up_total],
		not plan.open and absf(up_total - CityArrival.PAGE_UP) < 0.1)

	# Once.
	await _stand(Vector2(fx + 1.0, City.GAP_Z), Vector2(fx - 2.0, City.GAP_Z))
	Input.action_press("sneak")
	_move(Vector2.LEFT)
	await _wait(_secs(2.0))
	_move(Vector2.RIGHT)
	var again := false
	for i in _secs(3.0):
		await physics_frame
		again = again or player.input_locked or plan.open or player.gesture != ""
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	_check("once: back through the gap and in again, no second arrival", arrival.arrived_tick == start and not again
		and player.global_position.x > fx + CityArrival.ON_TOWN, "x %.2f" % player.global_position.x)

	# The finale's, as its phase puts it on: at the bottom of the screen, not on the page.
	tasks.add_finale(CityTasks.FINALE[0])
	var key_at := -1
	for i in _secs(2.0):
		await physics_frame
		if plan.key_showing() == "van":
			key_at = i
			break
	_check("the finale's task put on (add_finale), it's the key task at the bottom of the screen, not on the page",
		key_at >= 0 and tasks.key_task().get("id", "") == "van"
		and not plan.listed().any(func(t: Dictionary) -> bool: return t.id == "van"),
		"key \"%s\", %d listed" % [plan.key_showing(), plan.listed().size()])

	# Out of the kerb drain.
	Highway.held_off = true
	await _load_city()
	await _stand(Vector2(Culvert.MOUTH_X - 0.4, Culvert.LINE_Z), Vector2(0.0, Culvert.LINE_Z))
	Input.action_press("sneak")
	_move(Vector2.RIGHT)
	await _wait(_secs(0.5))
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	var culvert: Culvert = city.culvert
	var crawled := player.crawling
	var out := -1
	for i in _secs(Culvert.TIME + 1.0):
		await physics_frame
		if out < 0 and not player.crawling:
			out = arrival._tick
		if arrival.arrived:
			break
	_check("out of the kerb drain, the same: he's arrived within a tick of his coming out, the road's task ticked, the keys"
		+ " held", crawled and culvert.went_in == 1 and arrival.arrived and arrival.arrived_tick - out <= 1
		and tasks.is_done("road") and player.input_locked and player.gesture != "",
		"%d ticks after he's out, at %s" % [arrival.arrived_tick - out, _v2(player.global_position)])
	Highway.held_off = false
	_finish()


func _finish() -> void:
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

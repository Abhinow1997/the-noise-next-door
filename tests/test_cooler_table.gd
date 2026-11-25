extends SceneTree
## Raid the cooler on its picnic table (campsite.gd PICNIC, camp_puzzles.gd `up_with_cooler`, 24 Nov 2026),
## through the real level at the developer menu's "free" point, the campers' sight off (as `--dev-unseen`
## has it), with real input (Input.parse_input_event and the actions held). It checks:
##   - the cooler stands on the picnic table's top, at its south end, the table where PICNIC_AT puts it;
##   - from the ground right by the cooler, E doesn't open it (he's not up there);
##   - walking into the table's east bench without jumping, he stays on the ground, stopped at it;
##   - walking at it and jumping (F), he lands on the bench; there E still doesn't open it;
##   - jumping again, onto the top: he's up there with the cooler;
##   - holding E there for LID_TIME noses the lid open, and the sausages can be reached only from up there;
##   - tapping E takes them, and the task's done as he does (it's no longer the stash at his tree).
## Run it from the project folder:
##   bash scripts/run-test.sh test_cooler_table.gd 60
## It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 24 Nov 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampPuzzles := preload("res://scripts/camp_puzzles.gd")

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
	print("Raid the cooler on its picnic table: the real level at the developer menu's \"free\" point")
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame


## Presses or lets go of `action`, as a key would: the event, and the action held.
func _act(action: String, on: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = on
	Input.parse_input_event(ev)
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _lid_usable(puzzles) -> bool:
	return puzzles._lid_spot.usable_by(player) and puzzles._lid_spot.enabled.call()


func _run() -> void:
	await _wait(30)
	camp = level.get("campsite")
	player = level.get("player")
	camp.cones_on = false
	var puzzles = camp.get("puzzles")
	var cooler: Node3D = puzzles.cooler
	var table: Vector2 = camp.PICNIC_AT[0]
	var on_top: float = camp.PICNIC_TOP
	# Shut, with the sausages inside, whatever the low-poly man has done with it.
	puzzles._reset_cooler()
	var off := Vector2(cooler.global_position.x - table.x, cooler.global_position.z - table.y)
	_check("the cooler stands on the picnic table's top, at its south end (%.2f m up, %.2f m south of its middle)"
		% [cooler.global_position.y, off.y], absf(cooler.global_position.y - on_top) < 0.01 and absf(off.x) < 0.01
		and absf(off.y + camp.COOLER_ON) < 0.01, off)

	# On the ground right by the cooler, south-east of the table's end, facing it.
	player.global_basis = Basis(Vector3.UP, deg_to_rad(45.0))
	player.place(Vector3(table.x + 0.6, 0.02, table.y + 2.0))
	await _wait(30)
	_check("on the ground by the cooler: E doesn't open it (he's not up there)",
		not _lid_usable(puzzles) and not puzzles.up_with_cooler(), "%s %s" % [_lid_usable(puzzles), puzzles.up_with_cooler()])

	# East of the table, facing it (west), walking into its east bench for 1.5 s without jumping: he can't
	# step up onto it (the author, 24 Nov 2026: "make sure to reach the table raccon needs to jump").
	player.global_basis = Basis(Vector3.UP, PI * 0.5)
	player.place(Vector3(table.x + 2.0, 0.02, table.y + 0.6))
	await _wait(20)
	_act("move_left", true)
	var highest := 0.0
	for i in 90:
		await physics_frame
		highest = maxf(highest, player.global_position.y)
	_act("move_left", false)
	await _wait(10)
	var stopped_at: float = player.global_position.x - table.x
	_check("walking into the east bench without jumping, he stays on the ground, stopped at it (%.3f m up at most, %.2f m east of the table's middle)"
		% [highest, stopped_at], highest < 0.05 and player.is_on_floor()
		and stopped_at > camp.PICNIC_BENCH_OUT + camp.PICNIC_BENCH_HALF, highest)

	# Back east of it, walking at its east bench, and jumping.
	player.global_basis = Basis(Vector3.UP, PI * 0.5)
	player.place(Vector3(table.x + 2.0, 0.02, table.y + 0.6))
	await _wait(20)
	_act("move_left", true)
	await _wait(12)
	_act("jump", true)
	await _wait(28)
	_act("jump", false)
	await _wait(4)
	_act("move_left", false)
	await _wait(26)
	var y: float = player.global_position.y
	_check("walking at the east bench and jumping, he lands on the bench (%.3f m up)" % y,
		absf(y - camp.PICNIC_BENCH) < 0.03 and player.is_on_floor(), y)
	_check("on the bench: still not up there with the cooler, so E doesn't open it",
		not puzzles.up_with_cooler() and not _lid_usable(puzzles), "%s %s" % [puzzles.up_with_cooler(), _lid_usable(puzzles)])

	# Onto the top.
	_act("move_left", true)
	_act("jump", true)
	await _wait(30)
	_act("jump", false)
	await _wait(6)
	_act("move_left", false)
	await _wait(34)
	y = player.global_position.y
	_check("jumping again, he's on the top, up there with the cooler (%.3f m up)" % y,
		absf(y - on_top) < 0.03 and puzzles.up_with_cooler(), y)

	# Toward the cooler, along the top.
	_act("move_back", true)
	await _wait(22)
	_act("move_back", false)
	await _wait(28)
	_check("by the cooler on the top, E is his to use", _lid_usable(puzzles), player.global_position)
	_act("grab", true)
	await _wait(int((CampPuzzles.LID_TIME + 0.5) * 60.0))
	_act("grab", false)
	await _wait(10)
	_check("holding E noses the lid open", puzzles._lid_open, puzzles._lid_spot.progress)
	_check("up there, the sausages can be reached", puzzles.sausages.is_in_group("grabbable"), "")
	_check("not done yet: the task waits for the sausages", not camp.tasks.is_done("cooler"), "")
	_act("grab", true)
	await _wait(3)
	_act("grab", false)
	await _wait(17)
	_check("tapping E takes the sausages, and the task's done as he does",
		player.get("held") == puzzles.sausages and camp.tasks.is_done("cooler"),
		"%s %s" % [player.get("held") == puzzles.sausages, camp.tasks.is_done("cooler")])

	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _checks, _failed])
	quit(1 if _failed > 0 else 0)

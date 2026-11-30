extends SceneTree
## Raid the cooler on its picnic table (campsite.gd PICNIC, camp_puzzles.gd `up_with_cooler`, 24 Nov 2026),
## through the real level at the developer menu's "free" point, the campers' sight off (as `--dev-unseen`
## has it), with real input (Input.parse_input_event and the actions held). It checks:
##   - the cooler stands on the picnic table's top, at its south end, the table where PICNIC_AT puts it;
##   - from the ground right by the cooler, E doesn't open it (he's not up there);
##   - walking into the table's east bench without jumping, he stays on the ground, stopped at it;
##   - walking at it and jumping (F), he lands on the bench; there E still doesn't open it;
##   - jumping again, onto the top: he's up there with the cooler;
##   - holding E there for LID_TIME noses the lid open;
##   - since 27 Nov 2026 (the fish, camp_puzzles.gd RUMMAGE_TIME): with the lid up he can dig in it, and the
##     task waits; holding E he's up over the rim digging, playing his `rummage` clip, ice flying out, and
##     he can't walk off meanwhile; done, he comes up with the fish in his mouth, and the task's done (it
##     was tapping E to take the sausages);
##   - standing still, unseen, holding E eats the fish, sat up with it in his paws, and its bones are left.
## Run it from the project folder:
##   bash scripts/run-test.sh test_cooler_table.gd 60
## It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 24 Nov 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampPuzzles := preload("res://scripts/camp_puzzles.gd")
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


## Put on the ground at `from`, facing `toward`, and F tapped there; back once he's come down, with the
## highest he got over the ground (m).
func _tap_jump_from(from: Vector3, toward: Vector3) -> float:
	var to := toward - from
	player.global_basis = Basis(Vector3.UP, atan2(-to.x, -to.z))
	player.place(from)
	await _wait(20)
	var highest := 0.0
	_act("jump", true)
	for i in 4:
		await physics_frame
		highest = maxf(highest, player.global_position.y)
	_act("jump", false)
	for i in 50:
		await physics_frame
		highest = maxf(highest, player.global_position.y)
	return highest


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
	# Shut, with the fish inside, whatever the low-poly man has done with it.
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

	# Since 27 Nov 2026 (the author: "the jump up to the table is also difficult clunky can't do it from the
	# sides", then "from the sides it shouldnt be able to direrctly go to the top", "the side ones atleast"): at
	# the table's ends, where there's no bench, F hops him up onto its top in one go (player.gd HOP_UP_*). From
	# the ground, facing the table's middle, a tap of F. Its length runs north and south; its benches are east
	# and west.
	var half: Vector2 = camp.PICNIC_HALF
	for side: Array in [["the north end", Vector3(0.0, 0.0, -(half.x + 0.6))],
			["the south end, the cooler's, beside the cooler", Vector3(0.0, 0.0, half.x + 0.6)]]:
		await _tap_jump_from(Vector3(table.x, 0.02, table.y) + side[1], Vector3(table.x, 0.0, table.y))
		var y: float = player.global_position.y
		var near_cooler := Vector2(player.global_position.x - cooler.global_position.x,
			player.global_position.z - cooler.global_position.z).length()
		var ok: bool = absf(y - on_top) < 0.03 and player.is_on_floor()
		if "cooler" in side[0]:
			ok = ok and puzzles.up_with_cooler()
		_check("from %s, F hops him up onto the top (%.3f m up, %.2f m from the cooler)" % [side[0], y, near_cooler], ok, y)
	# From a long side, F isn't a hop to the top: a jump, as before, onto the bench first if he's moving.
	var peak: float = await _tap_jump_from(Vector3(table.x - 1.75, 0.02, table.y + 0.6), Vector3(table.x, 0.0, table.y + 0.6))
	var after: float = player.global_position.y
	_check("from the west side, F doesn't hop him to the top: a plain jump (up %.2f m, down at %.3f m)" % [peak, after],
		peak > 0.1 and after < on_top - 0.2 and player.is_on_floor(), after)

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
	_check("not done yet: the task waits for the fish", not camp.tasks.is_done("cooler"), "")
	# Since 27 Nov 2026: digging for the fish, E held, a move key held too (it doesn't take him away).
	var dig_spot = null
	for spot in puzzles._digs:
		if spot.usable_by(player) and spot.enabled.call():
			dig_spot = spot
	_check("with the lid up, E at its rim is his to dig in it", dig_spot != null, player.global_position)
	_act("grab", true)
	_act("move_forward", true)
	var dug := 0
	var clip_seen := 0
	var chips := 0
	var drift := 0.0
	var at_start: Vector3 = player.global_position
	for i in int((CampPuzzles.RUMMAGE_TIME - 0.1) * 60.0):
		await physics_frame
		if player.model.rummaging:
			# How far he goes once he's at the rim (he walks up to it first).
			if dug == 0:
				at_start = player.global_position
			dug += 1
			drift = maxf(drift, (player.global_position - at_start).length())
		if player.model.get("_anim") and player.model._anim.assigned_animation == "rummage":
			clip_seen += 1
		chips = maxi(chips, puzzles._chips.size())
	_act("move_forward", false)
	var found_yet: bool = player.snack == puzzles.fish
	await _wait(18)
	_act("grab", false)
	_check("holding E, he's up over its rim digging, his rummage clip on (%d ticks digging, %d on the clip), ice flying out (%d bits)"
		% [dug, clip_seen, chips], dug > 150 and clip_seen > 150 and chips >= 5, "%d %d %d" % [dug, clip_seen, chips])
	_check("not before %.1f s of it, and the move key doesn't take him off it (%.3f m at most)" % [CampPuzzles.RUMMAGE_TIME, drift],
		not found_yet and drift < Player.PUSH_THERE + 0.02, "%s %.3f" % [found_yet, drift])
	_check("done, he comes up with the fish in his mouth, and the task's done",
		player.snack == puzzles.fish and puzzles.fish.get_parent() == player.model.mouth and camp.tasks.is_done("cooler")
		and not player.model.rummaging,
		"%s %s %s" % [player.snack == puzzles.fish, camp.tasks.is_done("cooler"), player.model.rummaging])
	# Eating it: standing still, unseen (the campers' sight is off).
	await _wait(30)
	_check("standing still with it, unseen, E is his to eat it", puzzles.can_eat_fish() and puzzles._munch.usable_by(player),
		puzzles.can_eat_fish())
	_act("grab", true)
	var sat := 0
	for i in int((CampPuzzles.EAT_FOR + 0.3) * 60.0):
		await physics_frame
		if player.model.eating and puzzles.fish.get_parent() == player.model.paws:
			sat += 1
	_act("grab", false)
	await _wait(10)
	var bones := camp.find_child("FishBones", true, false)
	_check("holding E he sits up and eats it from his paws (%d ticks), and its bones are left lying there" % sat,
		sat > 100 and player.snack == null and not puzzles.fish.visible and bones != null and not player.model.eating,
		"%d %s %s" % [sat, player.snack == null, bones != null])

	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _checks, _failed])
	quit(1 if _failed > 0 else 0)

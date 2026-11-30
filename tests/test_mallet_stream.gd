extends SceneTree
## The stream made solid and flowing, and Lose the camper's hammer in the stream (forest.gd's water, camp_mallet.gd;
## CHANGE-BRIEF.md's revision of 27 Nov 2026, "the stream is solid and flows; lose the camper's mallet in it"), through
## the real level at the developer menu's "free" point, the campers' sight off (as `--dev-unseen` has it), with real
## input (Input.parse_input_event and the actions held). It checks:
##   - the task is on the camp's list, its name 4 to 7 words, its hint 5 at most;
##   - the flow: the stream's clip (animations/stream_flow.tres) read back: every track resolves (tests/track_check.gd),
##     length 5 s, step 1/24 s, LOOP_LINEAR, linear and continuous, one tile in the clip; it's playing, and both
##     layers' textures move downstream (east) at their speeds;
##   - the water is on its own layer, which he and the campers collide with and the campers' walkways keep off;
##   - walking at it from the bank, he's stopped on the bank; over each footbridge (the cabin's, and the chase's), he
##     gets across;
##   - at first the camper hammers, the mallet in his hand, nothing lying out; his pegging done, it's down by the peg,
##     twinkling, and E takes it;
##   - left lying loose near the peg, the camper, back at it, finds it, picks it up, puts it back and hammers again;
##   - caught with it, he drops it and the low-poly man takes it back to the peg;
##   - at the water's edge, stopped on the bank, E lets go of it: it falls in, the task's done, a splash of rings; it
##     drifts off east at the water's speed, on the water; then it's gone;
##   - the camper, back at his peg, looks for it: his mallet's thought over him ("mallet"), scratching his head, a
##     "huh?"; he looks round where it lay; then gives up and goes to have his pizza; from then on his pegging's left
##     out, and he can't pitch his tent again;
##   - chasing the raccoon across the stream, the camper can't wade it either.
## Run it from the project folder:
##   bash scripts/run-test.sh test_mallet_stream.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 27 Nov 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampMallet := preload("res://scripts/camp_mallet.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const Forest := preload("res://scripts/forest.gd")
const Player := preload("res://scripts/player.gd")
const TrackCheck := preload("res://tests/track_check.gd")

var level: Node
var camp: Node
var forest: Forest
var player: Node3D
var mallet: CampMallet
var camper: CampPerson
var _checks := 0
var _failed := 0


func _initialize() -> void:
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The stream and the camper's mallet: the real level at the developer menu's \"free\" point, %d physics ticks a second"
		% Engine.physics_ticks_per_second)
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


func _tap(action: String) -> void:
	_act(action, true)
	await _wait(3)
	_act(action, false)
	await _wait(3)


## Holds the move keys that take him toward `to` (as the camera has them: up the screen is forward), for up to
## `ticks`, or till he's within `near`; then lets go. Returns the nearest he came to the stream's middle.
func _walk_to(to: Vector3, ticks: int, near := 0.2) -> float:
	var nearest := INF
	var held := {}
	for i in ticks:
		var d := Vector3(to.x - player.global_position.x, 0.0, to.z - player.global_position.z)
		nearest = minf(nearest, _off_middle(player.global_position))
		if d.length() < near:
			break
		var local := d.normalized().rotated(Vector3.UP, -player.camera.global_rotation.y)
		var want := {"move_right": local.x > 0.38, "move_left": local.x < -0.38, "move_back": local.z > 0.38,
			"move_forward": local.z < -0.38}
		for action: String in want:
			if want[action] != held.get(action, false):
				_act(action, want[action])
				held[action] = want[action]
		await physics_frame
	for action: String in held:
		if held[action]:
			_act(action, false)
	await _wait(3)
	return nearest


## Put on the ground at `at`, facing `toward`.
func _put(at: Vector3, toward: Vector3) -> void:
	var f := Vector3(toward.x - at.x, 0.0, toward.z - at.z)
	player.global_basis = Basis(Vector3.UP, atan2(-f.x, -f.z))
	player.place(Vector3(at.x, 0.02, at.z))
	await _wait(10)


func _off_middle(p: Vector3) -> float:
	return forest.water_distance(Vector2(p.x, p.z))


func _words(text: String) -> int:
	return text.split(" ", false).size()


## A point `off` metres from the stream's middle, `s` along it (+ north, - south).
func _beside(s: float, off: float) -> Vector3:
	var p := forest.stream_point(s)
	var h := forest.stream_heading(s)
	var q := p + Vector2(h.y, -h.x) * off
	return Vector3(q.x, 0.0, q.y)


## Moves the camper's routine on to the step before `called`, and ends it: he heads for `called`.
func _send_camper_to(called: String) -> void:
	var i := camper._step_named(called)
	camper._step = (i - 1 + camper.routine.size()) % camper.routine.size()
	camper._arrived = true
	camper._step_left = 0.01


func _run() -> void:
	await _wait(30)
	camp = level.get("campsite")
	forest = level.get("forest")
	player = level.get("player")
	camp.cones_on = false
	mallet = camp.get("mallet")
	camper = camp.camper
	var tasks = camp.tasks

	# The task.
	var task: Dictionary = {}
	for t: Dictionary in tasks.list:
		if t.id == "mallet":
			task = t
	_check("the task is on the camp's list, its name 4 to 7 words and its hint 5 at most: \"%s\", \"%s\""
		% [task.get("text", ""), task.get("hint", "")], task.get("camp", false) and _words(task.get("text", "")) >= 4
		and _words(task.get("text", "")) <= 7 and _words(task.get("hint", "")) <= 5 and tasks.shown().has(task), task)

	# The mallet: in his hand at first, then down by his peg.
	var peg_at: Vector3 = camper.routine[camper._step_named("peg")].at
	_check("at first the camper hammers, the mallet in his hand, nothing lying out to take",
		camper.anim.current_animation == "hammer" and mallet.where == CampMallet.Where.HAND and not mallet.body.visible
		and not mallet.body.is_in_group("grabbable"), mallet.where)
	camper._step_left = 0.01
	await _wait(20)
	var lies := mallet.body.global_position
	_check("his pegging done, he's put it down by the peg (%.2f m off, %.2f m up), twinkling, his to take"
		% [Vector2(lies.x - peg_at.x, lies.z - peg_at.z).length(), lies.y], mallet.where == CampMallet.Where.DOWN
		and Vector2(lies.x - peg_at.x, lies.z - peg_at.z).length() < 0.8 and lies.y < 0.08 and mallet.body.visible
		and mallet.body.is_in_group("grabbable") and not mallet.body.get_meta("found", true), mallet.where)

	# The flow's clip, read back, and moving.
	var anim := forest.flow.get_node("AnimationPlayer") as AnimationPlayer
	var clip := anim.get_animation("flow")
	var problems := TrackCheck.track_problems(anim)
	var tracks_ok := clip.get_track_count() == 2
	for t in clip.get_track_count():
		tracks_ok = tracks_ok and clip.track_get_type(t) == Animation.TYPE_VALUE \
			and clip.track_get_interpolation_type(t) == Animation.INTERPOLATION_LINEAR \
			and clip.value_track_get_update_mode(t) == Animation.UPDATE_CONTINUOUS and clip.track_get_key_count(t) == 2 \
			and absf(clip.track_get_key_time(t, 1) - clip.length) < 1.0 / 48.0 \
			and (clip.track_get_key_value(t, 1) as Vector3).distance_to(Vector3(-1, 0, 0)) < 1e-4
	_check("the flow's clip: every track resolves, %.2f s, step 1/24, LOOP_LINEAR, two linear continuous tracks, a tile each"
		% clip.length, problems.is_empty() and absf(clip.length - 5.0) < 1.0 / 48.0
		and is_equal_approx(clip.step, 1.0 / 24.0) and clip.loop_mode == Animation.LOOP_LINEAR and tracks_ok, problems)
	var mats: Array[StandardMaterial3D] = [(forest.flow.get_node("FlowA") as MeshInstance3D).material_override,
		(forest.flow.get_node("FlowB") as MeshInstance3D).material_override]
	var was: Array[float] = [mats[0].uv1_offset.x, mats[1].uv1_offset.x]
	await _wait(30)
	var moved: Array[float] = []
	for k in 2:
		moved.append(fposmod(was[k] - mats[k].uv1_offset.x, 1.0) * Forest.FLOW_TILES[k] / 0.5)
	_check("it plays, and both layers' streaks move downstream (east): %.2f and %.2f m/s" % [moved[0], moved[1]],
		anim.is_playing() and anim.current_animation == "flow" and absf(moved[0] - 0.6) < 0.08 and absf(moved[1] - 0.4) < 0.06,
		moved)

	# Solid: its layer, and who meets it.
	var map: RID = player.get_world_3d().navigation_map
	var s_camp: float = forest.stream_project(Vector2(Forest.CAMP.x, -10.0)).x
	var mid := _beside(s_camp, 0.0)
	var walk_near: Vector3 = NavigationServer3D.map_get_closest_point(map, mid + Vector3(0, 0.1, 0))
	_check("the water's on its own layer, which he and the campers collide with; the walkways keep %.2f m off its middle"
		% _off_middle(walk_near), forest.water.collision_layer == Forest.WATER_LAYER and Player.WATER_LAYER == Forest.WATER_LAYER
		and player.collision_mask & Forest.WATER_LAYER and camper.collision_mask & Forest.WATER_LAYER
		and _off_middle(walk_near) > Forest.WATER_HALF, walk_near)
	await _put(_beside(s_camp, -2.4), mid)
	var nearest := await _walk_to(_beside(s_camp, 2.4), 180)
	_check("walking at it from the south bank for 3 s, he's stopped on the bank (%.2f m from its middle at the nearest)"
		% nearest, nearest > Forest.WATER_SOLID and player.global_position.z > mid.z, player.global_position)
	for b in forest.bridges.size():
		var middle: Vector2 = forest.bridges[b][0]
		var deck: Vector2 = forest.bridges[b][1]
		var south := 1.0 if deck.y > 0.0 else -1.0
		var start := Vector3(middle.x + deck.x * 3.0 * south, 0.0, middle.y + deck.y * 3.0 * south)
		var end := Vector3(middle.x - deck.x * 3.0 * south, 0.0, middle.y - deck.y * 3.0 * south)
		await _put(start, end)
		await _walk_to(Vector3(middle.x + deck.x * 1.2 * south, 0, middle.y + deck.y * 1.2 * south), 240, 0.25)
		await _walk_to(end, 300, 0.3)
		_check("over the %s footbridge, he gets across (%.2f m from the far end)" % ["cabin's" if b == 0 else "chase's",
			Vector2(player.global_position.x - end.x, player.global_position.z - end.z).length()],
			Vector2(player.global_position.x - end.x, player.global_position.z - end.z).length() < 0.6, player.global_position)

	# Next to it, it twinkles; E takes it.
	await _put(lies + Vector3(-0.45, 0, 0.35), lies)
	var glinting: Array = level.bubbles.glinting()
	await _tap("grab")
	await _wait(40)
	_check("next to it, it twinkles; E takes it in his mouth", glinting.has(mallet.body) and player.held == mallet.body
		and mallet.where == CampMallet.Where.LOOSE, player.held)

	# Left lying near the peg: the camper finds it and puts it back.
	await _put(peg_at + Vector3(-1.2, 0, 1.0), peg_at + Vector3(-2.0, 0, 1.6))
	await _tap("grab")
	await _wait(40)
	player.place(peg_at + Vector3(-7.0, 0.02, 5.0))
	_send_camper_to("peg")
	var ticks := 0
	var looked := false
	while not (mallet.where == CampMallet.Where.HAND and camper.state == CampPerson.State.WORK) and ticks < 60 * 60:
		await physics_frame
		looked = looked or camper.state == CampPerson.State.LOOK
		ticks += 1
	_check("left lying near the peg, the camper back at it finds it, picks it up, puts it back and hammers again (%.1f s)"
		% (ticks / 60.0), looked and mallet.where == CampMallet.Where.HAND and camper.anim.current_animation == "hammer"
		and not mallet.lost(), mallet.where)

	# Caught with it: the low-poly man takes it back to the peg.
	camper._step_left = 0.01
	await _wait(20)
	lies = mallet.body.global_position
	await _put(lies + Vector3(-0.45, 0, 0.35), lies)
	await _tap("grab")
	await _wait(40)
	var man: CampPerson = camp.dancers[0]
	await _put(peg_at + Vector3(-2.5, 0, 2.5), peg_at)
	man.global_position = player.global_position + Vector3(-1.6, 0.0, 0.4)
	man.reset_physics_interpolation()
	man._to_state(CampPerson.State.CHASE)
	ticks = 0
	var dropped := false
	while not (mallet.where == CampMallet.Where.DOWN and man.state != CampPerson.State.TAKE) and ticks < 60 * 40:
		if man.state == CampPerson.State.CHASE:
			camp.saw(player.global_position)
		dropped = dropped or player.held == null
		await physics_frame
		ticks += 1
	lies = mallet.body.global_position
	_check("caught with it, he drops it and the low-poly man takes it back to the peg (%.1f s; %.2f m from it)"
		% [ticks / 60.0, Vector2(lies.x - peg_at.x, lies.z - peg_at.z).length()], dropped
		and mallet.where == CampMallet.Where.DOWN and Vector2(lies.x - peg_at.x, lies.z - peg_at.z).length() < 0.8, man.state)
	man._to_state(CampPerson.State.RETURN)

	# Into the stream.
	await _put(lies + Vector3(-0.45, 0, 0.35), lies)
	await _tap("grab")
	await _wait(40)
	var bank := _beside(s_camp, -2.2)
	await _put(bank, mid)
	nearest = await _walk_to(_beside(s_camp, 2.0), 120)
	var mouth: Vector3 = player.model.mouth.global_position
	_check("with it, at the water: stopped on the bank (%.2f m from the middle), his mouth over its edge (%.2f m)"
		% [nearest, _off_middle(mouth)], nearest > Forest.WATER_SOLID and player.held == mallet.body
		and _off_middle(mouth) < Forest.WATER_HALF + CampMallet.IN_REACH, mouth)
	var rings_before: int = mallet._rings.size()
	await _tap("grab")
	await _wait(6)
	var in_at: Vector2 = forest.stream_project(Vector2(mallet.body.global_position.x, mallet.body.global_position.z))
	_check("E lets go: it falls in, the task's done, a splash of rings", mallet.where == CampMallet.Where.WATER
		and tasks.is_done("mallet") and mallet._rings.size() > rings_before and not mallet.body.is_in_group("grabbable"),
		"%d %s %d" % [mallet.where, tasks.is_done("mallet"), mallet._rings.size()])
	await _wait(60 * 4)
	var now: Vector2 = forest.stream_project(Vector2(mallet.body.global_position.x, mallet.body.global_position.z))
	var drift := now.x - in_at.x
	_check("4 s on it's drifted %.2f m downstream (east), on the water (%.2f m off its middle, %.3f m up)"
		% [drift, absf(now.y), mallet.body.global_position.y], drift > 1.6 and drift < 2.6 and absf(now.y) < Forest.WATER_HALF
		and absf(mallet.body.global_position.y) < 0.03 and mallet.body.visible, now)
	await _wait(int((CampMallet.FLOAT_TIME + CampMallet.SINK_TIME - 4.0) * 60.0) + 10)
	_check("after %.1f s it's gone under, gone for good" % (CampMallet.FLOAT_TIME + CampMallet.SINK_TIME),
		mallet.where == CampMallet.Where.GONE and not mallet.body.visible and mallet.lost()
		and not mallet.body.is_in_group("grabbable"), mallet.where)

	# The camper looks for it, gives up, and goes to his pizza.
	player.place(peg_at + Vector3(-7.0, 0.02, 5.0))
	var huhs: Array[String] = []
	camper.sound_started.connect(func(id: String) -> void: huhs.append(id))
	_send_camper_to("peg")
	ticks = 0
	while camper.state != CampPerson.State.LOOK and ticks < 60 * 60:
		await physics_frame
		ticks += 1
	await _wait(40)
	_check("back at his peg (%.1f s), it's gone: he looks for it, his mallet's thought over him (\"%s\"), scratching his head, a \"huh?\""
		% [ticks / 60.0, camper.missing], camper.state == CampPerson.State.LOOK and camper.missing == "mallet"
		and camper.anim.current_animation == CampPerson.CONFUSED and huhs.has("SFX-HUH"), huhs)
	var bent_at: Array[Vector3] = []
	var lay: Vector3 = mallet.home()
	var look_ticks := 40
	while camper.state == CampPerson.State.LOOK and look_ticks < 60 * 40:
		if camper.anim.current_animation == "bend":
			var here := camper.global_position
			if bent_at.is_empty() or bent_at.back().distance_to(here) > 0.4:
				bent_at.append(here)
		await physics_frame
		look_ticks += 1
	var far_enough := bent_at.filter(func(p: Vector3) -> bool: return Vector2(p.x - lay.x, p.z - lay.z).length() > 0.6)
	_check("he looks round where it lay: bent over the ground in %d places about it" % far_enough.size(),
		far_enough.size() >= 2, bent_at)
	_check("after %.1f s he gives up and goes to have his pizza (%s), the thought gone" % [look_ticks / 60.0, camper.activity()],
		camper.state == CampPerson.State.WORK and camper.activity() == "pizza" and camper.missing == "" and mallet.given_up
		and look_ticks / 60.0 > 6.0 and look_ticks / 60.0 < 25.0, CampPerson.State.keys()[camper.state])
	ticks = 0
	while not camper.at_activity() and ticks < 60 * 30:
		await physics_frame
		ticks += 1
	camper._step_left = 0.01
	await _wait(3)
	camper.pitch(camp.tent_pegs)
	_check("from then on his pegging's left out (after his pizza: %s), and he can't pitch his tent again" % camper.activity(),
		camper.activity() == "roast" and camper.state == CampPerson.State.WORK and not camper.can_hammer.call(), camper.activity())

	# Chasing him across the stream, the camper can't wade it either.
	await _put(_beside(s_camp, 2.6), mid)
	camper.global_position = _beside(s_camp, -2.6)
	camper.reset_physics_interpolation()
	camper.pursue()
	var camper_nearest := INF
	for i in 180:
		await physics_frame
		camper_nearest = minf(camper_nearest, _off_middle(camper.global_position))
	camper.stand_down()
	_check("chasing him from across the stream for 3 s, the camper can't wade it (%.2f m from its middle at the nearest)"
		% camper_nearest, camper_nearest > Forest.WATER_SOLID and camper.global_position.z > mid.z, camper.global_position)
	_finish()


func _finish() -> void:
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

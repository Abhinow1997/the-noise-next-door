extends SceneTree
## Level 2's culvert under the highway (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase 2 of the city builds, the
## beanie he wears, the Ctrl at the squeezes, and the culvert, the grate and the kerb drain"; Level 2's revision, beat 2
## and C10), through the real game from F1's city start, with real input, the traffic on. It checks:
##   - the culvert where the canvas has it: its mouth on the verge by the bank, where the stream comes down; the grate in
##     the median, beside the barrier; the kerb drain past the town fence, on the kerb strip;
##   - from where Level 2 opens he can walk to its mouth, along the verge;
##   - upright, the headwall stops him, and its Ctrl says "Sneak in" (5 words at most);
##   - C10: sneaking in, he's in: out of sight (vision_cone.gd `hidden`), not drawn, the keys held; his eyes show at the
##     grate only while he's under it; the cars go over him and none hits him; out of the kerb drain, past the fence,
##     TIME (6 s) after he went in, drawn, solid, his keys his again, facing east, and he walks on;
##   - the beanie still on his head after;
##   - it's one way: sneaking at the drain from the kerb strip, he doesn't go in.
## His arrival, which would hold his keys as he comes out of the drain, is held off (`CityArrival.held_off`): it's
## tests/test_arrival.gd's.
## Run it from the project folder:
##   bash scripts/run-test.sh test_culvert.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 17 Dec 2026.

const City := preload("res://scripts/city.gd")
const Culvert := preload("res://scripts/culvert.gd")
const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")
const CampInput := preload("res://scripts/camp_input.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## Where he waits in front of the mouth, upright, before going in.
const IN_FRONT := Vector2(Culvert.MOUTH_X - 0.6, Culvert.LINE_Z)

var level: Node
var city: Node3D
var highway: Highway
var culvert: Culvert
var player: Player
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's culvert: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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
	culvert = city.get("culvert") if city else null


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


## Walks him to `target`, re-aiming as he goes, for up to `secs`; true if he got within 0.3 m.
func _walk_to(target: Vector2, secs: float) -> bool:
	for i in _secs(secs):
		var gap := target - _v2(player.global_position)
		if gap.length() < 0.3:
			break
		if i % 3 == 0:
			_move(gap)
		await physics_frame
	_move(Vector2.ZERO)
	await _wait(6)
	return _v2(player.global_position).distance_to(target) < 0.3


## Walks him along `way` for `secs`, sneaking or not; where he ends up.
func _walk(way: Vector2, secs: float, sneak := false) -> Vector2:
	if sneak:
		Input.action_press("sneak")
	_move(way)
	await _wait(_secs(secs))
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	await _wait(4)
	return _v2(player.global_position)


func _worn() -> Node3D:
	return player.model.mouth.get_node_or_null("WornBeanie") as Node3D


func _run() -> void:
	await _load_city()
	_check("F1's city start builds the culvert, in the city, given him", culvert != null and culvert.get_parent() == city
		and culvert.player == player and highway != null)
	if culvert == null:
		_finish()
		return
	highway.hit.connect(_on_hit)

	# Where the canvas has it.
	var mouth: StaticBody3D = culvert.mouth_body
	var drain: StaticBody3D = culvert.drain_body
	_check("its mouth on the verge, its face toward the bank, solid on layer 1, where the stream comes down the bank",
		Culvert.MOUTH_X > City.bank_foot() + 0.6 and Culvert.MOUTH_X + Culvert.HEADWALL.x < 0.0
		and mouth.collision_layer == 1 and Culvert.LINE_Z > City.GAP_Z and Culvert.LINE_Z < City.SOUTH - 2.0,
		"face x %.2f, line z %.2f" % [Culvert.MOUTH_X, Culvert.LINE_Z])
	_check("the grate in the median, beside the barrier's foot, flat (nothing solid)",
		Culvert.GRATE.position.x >= City.ROAD and Culvert.GRATE.end.x <= City.barrier_x() - 0.35
		and absf(Culvert.GRATE.get_center().y - Culvert.LINE_Z) < 0.01, Culvert.GRATE)
	_check("the kerb drain past the town fence, on the kerb strip, solid on layer 1, he comes out of it east of it",
		Culvert.DRAIN.position.x > City.fence_x() and Culvert.DRAIN.position.x < City.fence_x() + City.KERB
		and drain.collision_layer == 1 and Culvert.OUT_AT.x > Culvert.DRAIN.end.x, Culvert.DRAIN)

	# On foot from where he opens, down the verge.
	await _stand(_v2(city.start), Vector2(city.start.x, 30.0))
	var got_there := await _walk_to(Vector2(IN_FRONT.x, Culvert.LINE_Z - 2.0), 16.0)
	got_there = got_there and await _walk_to(IN_FRONT, 3.0)
	_check("from where Level 2 opens, he walks down the verge to the culvert's mouth", got_there and highway.hits == 0,
		"at %s, hit %d times" % [_v2(player.global_position), highway.hits])

	# Upright, the headwall; its Ctrl.
	var at := await _walk(Vector2.RIGHT, 1.5)
	_check("walking upright at the culvert's mouth, the headwall stops him, and he isn't in",
		at.x < Culvert.MOUTH_X and not player.crawling and culvert.went_in == 0, "x %.2f" % at.x)
	var marker: Node3D = null
	for node in root.get_tree().get_nodes_in_group("squeeze"):
		if (node as Node3D).get_meta("prompt", "") == "Sneak in":
			marker = node
	var prompts: Node = null
	for node in level.get_children():
		if node.get_script() == CampInput:
			prompts = node
	var text: String = marker.get_meta("prompt") if marker else ""
	_check("by it, its Ctrl shows (camp_input.gd): \"%s\", %d words, he upright and free" % [text,
		text.split(" ").size()], marker != null and prompts != null and text.split(" ").size() <= 5
		and _v2(marker.global_position).distance_to(_v2(player.global_position)) < CampInput.SQUEEZE_NEAR
		and not player.sneaking and not player.input_locked)

	# In: sneaking, the keys pointing in. Where along the road the cars will be is from the timetable; he goes in when a
	# southbound car will be over the culvert's line as he's under its lane, so a car goes over him.
	var hits0: int = highway.hits
	var under_lane := _ticks_to(player.global_position.x, Highway.LANE_X[0])
	var meet := _next_car(0, Culvert.LINE_Z, highway.tick + under_lane + 4)
	await _wait(maxi(meet - under_lane - highway.tick - 2, 0))
	Input.action_press("sneak")
	_move(Vector2.RIGHT)
	var waited := 0
	while not player.crawling and waited < _secs(1.0):
		await physics_frame
		waited += 1
	var in_tick: int = culvert.went_in_tick
	var hidden_in := VisionCone.hidden(player)
	_check("sneaking (Ctrl) into the mouth, he's in: out of sight, not drawn, the keys held, the beanie with him",
		player.crawling and hidden_in and not player.model.visible and player.input_locked and culvert.went_in == 1
		and _worn() != null, "in %d ticks after the keys, hidden %s" % [waited, hidden_in])

	# Through: every tick, till he's out.
	var ticks := 0
	var eyes_ticks := 0
	var eyes_far := 0.0
	var eyes_out := 0
	var hidden_all := true
	var locked_all := true
	var nearest_car := INF
	var off_line := 0.0
	var east := 0.0
	while player.crawling and ticks < _secs(8.0):
		await physics_frame
		ticks += 1
		if not player.crawling:
			break
		var p := player.global_position
		hidden_all = hidden_all and VisionCone.hidden(player) and not player.model.visible
		locked_all = locked_all and player.input_locked and player.keys_way() == Vector3.ZERO
		off_line = maxf(off_line, absf(p.z - Culvert.LINE_Z))
		east = p.x
		if culvert.eyes.visible:
			eyes_ticks += 1
			eyes_far = maxf(eyes_far, absf(p.x - Culvert.GRATE.get_center().x))
		for car in highway.traffic:
			if p.x > 0.0 and p.x < City.fence_x() - 5.0:
				nearest_car = minf(nearest_car, car.reach_to(p))
		if ticks == _secs(1.0):
			# The keys let go meanwhile: it makes no difference.
			_move(Vector2.ZERO)
			Input.action_release("sneak")
	_check("in it, he's out of sight, not drawn, and the keys are held, all the way (%d ticks)" % ticks,
		hidden_all and locked_all)
	_check("his eyes show at the grate only while he's under it (%d ticks, at most %.2f m off its middle), as he looks up"
		% [eyes_ticks, eyes_far], eyes_ticks >= _secs(Culvert.GRATE_LOOK) and eyes_far <= Culvert.EYES_NEAR + 0.01)
	_check("the cars go over him (the nearest %.2f m from him) and none hits him" % nearest_car,
		nearest_car < Highway.HIT_REACH and highway.hits == hits0 and _hits_seen == 0,
		"hit %d times" % (highway.hits - hits0))
	var out_at := _v2(player.global_position)
	var took: int = culvert._tick - in_tick
	await _wait(2)
	for i in 6:
		eyes_out += int(culvert.eyes.visible)
		await physics_frame
	var shape: CollisionShape3D = player.get("_shape")
	_check("C10: out of the kerb drain, past the fence, %.3f s after he went in (TIME %.1f s), drawn, solid, his keys his,"
		% [took / float(Engine.physics_ticks_per_second), Culvert.TIME] + " facing east, his eyes gone",
		not player.crawling and absi(took - _secs(Culvert.TIME)) <= 1 and out_at.distance_to(Culvert.OUT_AT) < 0.05
		and out_at.x > City.fence_x() and player.model.visible and not shape.disabled and not player.input_locked
		and not VisionCone.hidden(player) and absf(wrapf(player.rotation.y + PI / 2.0, -PI, PI)) < 0.05 and eyes_out == 0
		and off_line < 0.36, "at %s, %d ticks, off its line %.2f m" % [out_at, took, off_line])
	var on := await _walk(Vector2.RIGHT, 1.0)
	_check("out, he walks on", on.x > out_at.x + 0.8, "x %.2f" % on.x)
	var worn := _worn()
	_check("the beanie still on his head, part of him, not what he holds", worn != null and worn.visible
		and player.held == null)

	# One way.
	await _stand(Vector2(Culvert.DRAIN.end.x + 0.6, Culvert.LINE_Z), Vector2(Culvert.DRAIN.position.x, Culvert.LINE_Z))
	at = await _walk(Vector2.LEFT, 1.5, true)
	_check("one way: sneaking at the kerb drain from the kerb strip, he doesn't go in", culvert.went_in == 1
		and not player.crawling and at.x > Culvert.DRAIN.end.x, "x %.2f, in %d times" % [at.x, culvert.went_in])
	_finish()


var _hits_seen := 0


func _on_hit(_car: Node3D) -> void:
	if player.crawling:
		_hits_seen += 1


## How many ticks from going in at `from_x` he takes to be under `x`, crawling, as culvert.gd `go_in` times it.
func _ticks_to(from_x: float, x: float) -> int:
	var rate := float(Engine.physics_ticks_per_second)
	var grate_x := Culvert.GRATE.get_center().x
	var first := grate_x - from_x
	var second := Culvert.OUT_AT.x - grate_x
	var to_grate := roundi((roundi(Culvert.TIME * rate) - roundi(Culvert.GRATE_LOOK * rate)) * first / (first + second))
	return roundi(to_grate * (x - from_x) / first)


## The first tick from `from` on which a car of `lane` has its middle at `z`, as the timetable has it.
static func _next_car(lane: int, z: float, from: int) -> int:
	var tps := float(Engine.physics_ticks_per_second)
	var way: int = Highway.WAYS[lane]
	var speed: float = Highway.SPEEDS[lane]
	var start := Highway.entry(lane) - way * Highway.length_of(lane) * 0.5
	for s: int in Highway.timetable(lane, from + 60 * Engine.physics_ticks_per_second):
		var t := s + way * (z - start) * tps / speed
		if t >= from:
			return int(round(t))
	return from


func _finish() -> void:
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

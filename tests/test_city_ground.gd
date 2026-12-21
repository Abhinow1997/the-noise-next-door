extends SceneTree
## Level 2's way in (CHANGE-BRIEF.md, revised 16 Dec 2026: "Level 2, the city, from where the roll leaves him"; phase 1,
## its first piece, 17 Dec 2026), through the real game with real input. It checks:
##   - C1: with no save, the title's Continue can't be picked, and the title is over Level 1;
##   - C2: as Level 1's card shows (camp_finale.gd `_end_card`), the save says Level 2; then the title opens on Continue,
##     and Enter on it starts Level 2 (city.gd) in place of the forest and the camp, the game running and the music as
##     it was; Quit to title after it is over Level 1 again;
##   - C3's part here: Level 1 isn't built in Level 2, and F1 has the city's start;
##   - C4: where Level 2 opens, the bank stops him, walking and jumping (F held): no way back up;
##   - the median's barrier stops him walking, and F scrambles him up onto it and over;
##   - C7: the town fence's gap lets him through only while he sneaks, both ways; the fence away from it never; the gap's
##     collider on the gap's layer (player.gd GAP_LAYER), the people's always;
##   - C6's part here: from where Level 2 opens, over the barrier and through the gap, to the kerb strip on foot;
##   - C5's part here: he can't leave the level by the verge, a bore or the town's walls (the honk and tumble at a
##     portal's lanes come with the traffic, phase 2).
## Since phase 1's second piece (17 Dec 2026, the town in grey, town.gd), on from the kerb strip on foot:
##   - C6 for the town: the back lane, the diner's service yard and patio, each backyard by its way in (lots 1 and 2
##     through an open gate; lots 3 and 4 only sneaking, under a gate and through broken pickets: C7), the park, the car
##     park;
##   - the park's oak and maple, his to climb; the east gate across the lane, shut;
##   - C5 for the town: its edges (the east wall, the barricade on the frontage road, the hedges, the alley's fence, the
##     fences between the houses) stop him; and up the off-ramp from the highway, cars only, the fence's gate there;
##   - its walkways: a way from the kerb strip to each area; over lots 3 and 4, but no way in for the people; none out
##     of the town.
## This run's save is set aside first and put back at the end (game_save.gd), so it measures with none. Since 17 Dec 2026
## the highway has traffic (highway.gd, tests/test_highway.gd): here it's held off (`Highway.held_off`), so the walks
## across the road measure the ground, with the same expected values as before. So too, since 17 Dec 2026, his arrival on
## the kerb strip (city_arrival.gd, tests/test_arrival.gd: `CityArrival.held_off`), which would hold his keys there.
## Run it from the project folder:
##   bash scripts/run-test.sh test_city_ground.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 17 Dec 2026.

const City := preload("res://scripts/city.gd")
const GameSave := preload("res://scripts/game_save.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const Highway := preload("res://scripts/highway.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")
const Town := City.Town
const CampInput := preload("res://scripts/camp_input.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const Dogs := preload("res://scripts/dogs.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]

var level: Node
var city: Node3D
var player: Node3D
## The test's own save (in the run's user folder, run-test.sh's scratch).
const SAVE := "user://test_city_ground_save.cfg"
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's way in: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	# Since 20 Dec 2026 a save of its own, none there to start with (a headless run reads and writes none unless a
	# test sets its path); till then it set this run's aside and put it back.
	GameSave.path_override = SAVE
	_remove_save()
	Highway.held_off = true
	# Since 19 Dec 2026 any noise wakes the dogs, and one that catches him snaps and he leaps away (CHANGE-BRIEF.md,
	# "task 7, two dogs shut in the yards" and "a dog that catches him snaps, he bolts, and the chase goes on"): its walks
	# by lots 3 and 4 would wake them. Held off, as the traffic is.
	Dogs.held_off = true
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


## The level, started afresh from main.tscn (with no developer menu's point: the title, over Level 1).
func _load_level() -> void:
	if level:
		level.queue_free()
		await process_frame
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)


func _key(keycode: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.physical_keycode = keycode
		ev.pressed = pressed
		Input.parse_input_event(ev)


## Presses or lets go of `action` as an input event, as a key does (F's jump goes by its event).
func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _stand(at: Vector2, toward: Vector2) -> void:
	player.call("place", Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(3)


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


## Walks him `way` (x, z) for `secs`, sneaking or not; [where he ends (x, z), the highest he got (m)].
func _walk(way: Vector2, secs: float, sneak := false) -> Array:
	if sneak:
		Input.action_press("sneak")
	_move(way)
	var top := 0.0
	for i in _secs(secs):
		await physics_frame
		top = maxf(top, player.global_position.y)
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	await _wait(_secs(0.3))
	return [_v2(player.global_position), top]


## Walks him toward `target` (x, z), re-aimed every 3 ticks, till he's within 0.3 m of it or `secs` are up, sneaking or
## running if asked; whether he got there (within 0.5 m, once he's let go).
func _walk_to(target: Vector2, secs: float, sneak := false, run := false) -> bool:
	if sneak:
		Input.action_press("sneak")
	if run:
		Input.action_press("run")
	for i in _secs(secs):
		var at := _v2(player.global_position)
		if at.distance_to(target) < 0.3:
			break
		if i % 3 == 0:
			_move(target - at)
		await physics_frame
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	Input.action_release("run")
	await _wait(_secs(0.2))
	return _v2(player.global_position).distance_to(target) < 0.5


## Walks him through `points` in turn, running; [whether he got to each, what happened]. Stopped short of one, he's put
## at it, so the checks after it can go on.
func _route(points: Array) -> Array:
	var ok := true
	var log := ""
	for p: Vector2 in points:
		var got: bool = await _walk_to(p, 3.0 + _v2(player.global_position).distance_to(p) / 2.0, false, true)
		if not got:
			ok = false
			log += "short of %s at %s; " % [p, _v2(player.global_position)]
			await _stand(p, p + Vector2.UP)
	return [ok, log if log else "at %s" % _v2(player.global_position)]


## Into one of the squeezes, from the lane at `lane` to the yard at `yard`, and back: [stopped upright, through and
## back sneaking, what happened].
func _squeeze(lane: Vector2, yard: Vector2) -> Array:
	var got: bool = await _walk_to(lane, 3.0 + _v2(player.global_position).distance_to(lane) / 2.0, false, true)
	var log := "lane %s %s; " % [got, _v2(player.global_position)]
	await _walk_to(yard, 2.5)
	var upright := _v2(player.global_position)
	log += "upright %s; " % upright
	var stopped := upright.y > Town.YARD_Z.y
	var through: bool = await _walk_to(yard, 10.0, true)
	log += "sneaking %s; " % _v2(player.global_position)
	var back: bool = await _walk_to(lane, 10.0, true)
	log += "back %s" % _v2(player.global_position)
	if not back:
		await _stand(lane, lane + Vector2.UP)
	return [stopped, through and back, log]


## Walks him into the tree at `at` (x, z) from 1 m `side` of its trunk; whether he climbed it. Then down again.
func _climb(at: Vector2, side: Vector2) -> bool:
	var from := at + side.normalized() * 1.0
	await _stand(from, at)
	_move(at - from)
	var climbed := false
	for i in _secs(1.5):
		await physics_frame
		climbed = climbed or player.climbing
	_move(Vector2.ZERO)
	if player.climbing:
		Input.action_press("move_back")
		for i in 240:
			await physics_frame
			if not player.climbing:
				break
		Input.action_release("move_back")
	await _wait(30)
	return climbed


## From where he stands, runs him `way` with F pressed four times; [where he ends (x, z), the highest he got (m)].
func _jump_at(way: Vector2) -> Array:
	_move(way)
	Input.action_press("run")
	var top := 0.0
	for k in 4:
		_event("jump", true)
		for i in _secs(0.45):
			await physics_frame
			top = maxf(top, player.global_position.y)
		_event("jump", false)
		await _wait(_secs(0.3))
	Input.action_release("run")
	_move(Vector2.ZERO)
	await _wait(_secs(0.5))
	return [_v2(player.global_position), top]


func _run() -> void:
	# C1: no save, the title over Level 1.
	await _load_level()
	_check("with no save, the save says Level 1", GameSave.level() == 1, GameSave.level())
	var title = level.get("title")
	_check("C1: with no save, the title's Continue can't be picked, and it opens on New Game",
		title != null and not title.menu.can_continue and title.menu._pick == 1,
		"title %s, continue %s" % [title != null, title.menu.can_continue if title else "-"])
	_check("C1: under the title, Level 1 is built, not the city",
		level.get("forest") != null and level.get("campsite") != null and level.get("city") == null)

	# C2: as Level 1's card shows, the save.
	var finale = level.get("finale")
	finale.call("_end_card")
	var card: Label = finale.get("_card")
	_check("C2: as Level 1's card shows, the save says Level 2", GameSave.level() == 2 and card != null
		and card.text == "To be continued", "save %d, card \"%s\"" % [GameSave.level(), card.text if card else "-"])
	GameSave.reached(1)
	_check("reaching Level 1 again leaves the save at Level 2", GameSave.level() == 2, GameSave.level())

	# C2: the title again, Continue, Enter.
	await _load_level()
	title = level.get("title")
	_check("C2: with Level 2 saved, Continue can be picked, and the title opens on it",
		title != null and title.menu.can_continue and title.menu._pick == 0,
		"continue %s, pick %d" % [title.menu.can_continue, title.menu._pick] if title else "no title")
	var old := level
	_key(KEY_ENTER)
	for i in _secs(4.0):
		await process_frame
		if current_scene != old and current_scene != null and current_scene.is_node_ready():
			break
	await _wait(10)
	level = current_scene
	city = level.get("city")
	player = level.get("player")
	var music := AudioServer.get_bus_index("Music")
	_check("C2: Enter on Continue starts Level 2: the city in place of the forest and the camp, with no title",
		level != old and city != null and level.get("forest") == null and level.get("campsite") == null
		and level.get("title") == null, "city %s, forest %s" % [city != null, level.get("forest") != null])
	_check("C2: the game running, the music as it was (not muffled or dipped), Level 1's finale not built",
		not paused and not AudioServer.is_bus_effect_enabled(music, 0) and AudioServer.get_bus_volume_db(music) == 0.0
		and level.get("finale") == null, "paused %s" % paused)
	var start: Vector3 = city.start
	_check("he opens where Level 1's roll left him, a step back onto the verge, facing the road (east)",
		_v2(player.global_position).distance_to(Vector2(start.x, start.z)) < 0.1 and start.x < 0.0
		and start.x > City.bank_foot() and absf(wrapf(player.rotation.y + PI / 2.0, -PI, PI)) < 0.05,
		"at %s, turned %.2f" % [_v2(player.global_position), player.rotation.y])
	# Since 17 Dec 2026, the beanie he took in Level 1's chase, part of him in Level 2 (worn_beanie.gd).
	var worn: Node3D = player.model.mouth.get_node_or_null("WornBeanie")
	var over: float = worn.global_position.y - player.global_position.y if worn else 0.0
	_check("the beanie he took in Level 1's chase is on his head as Level 2 opens: part of him, drawn, not what he holds"
		+ " (its middle %.2f m over his feet)" % over, worn != null and worn.get("drawn") != null
		and worn.get("drawn").mesh != null and player.held == null and over > 0.35 and over < 0.8)
	_event("grab", true)
	await _wait(_secs(0.5))
	_event("grab", false)
	await _wait(_secs(0.5))
	_check("E doesn't take it off", player.model.mouth.get_node_or_null("WornBeanie") == worn and player.held == null)
	var has_city_point := false
	for point: Array in DevMenu.POINTS:
		has_city_point = has_city_point or point[0] == "city"
	_check("F1's developer menu has the city's start", has_city_point)

	# C4: the bank.
	var foot := City.bank_foot()
	await _stand(Vector2(foot + 1.2, 2.0), Vector2(foot - 2.0, 2.0))
	var walked: Array = await _walk(Vector2.LEFT, 2.0)
	_check("C4: walking at the bank from the verge, he's stopped at its foot (%.2f m out from it)" % (walked[0].x - foot),
		walked[0].x > foot and walked[1] < 0.3, "x %.2f, highest %.2f m" % [walked[0].x, walked[1]])
	await _stand(Vector2(foot + 0.6, -3.0), Vector2(foot - 2.0, -3.0))
	var jumped: Array = await _jump_at(Vector2.LEFT)
	_check("C4: running and jumping (F held) at the bank, up to %.2f m, he doesn't get up it" % jumped[1],
		jumped[0].x > foot and jumped[1] < City.BANK * 0.5, "x %.2f" % jumped[0].x)

	# The median's barrier.
	var bx := City.barrier_x()
	await _stand(Vector2(bx - 1.5, 3.0), Vector2(bx + 2.0, 3.0))
	walked = await _walk(Vector2.RIGHT, 1.5)
	_check("walking at the median's barrier, he's stopped by it", walked[0].x < bx - City.BARRIER_TOP * 0.5,
		"x %.2f" % walked[0].x)
	_event("jump", true)
	await _wait(2)
	_event("jump", false)
	var up_top := 0.0
	for i in _secs(0.8):
		await physics_frame
		up_top = maxf(up_top, player.global_position.y)
	walked = await _walk(Vector2.RIGHT, 1.2)
	_check("F by it scrambles him up onto it (%.2f m), and walking on he comes down past it" % up_top,
		up_top > City.BARRIER_HIGH - 0.1 and walked[0].x > bx + City.BARRIER_TOP * 0.5 and player.global_position.y < 0.1,
		"x %.2f, y %.2f" % [walked[0].x, player.global_position.y])

	# C7: the fence's gap.
	var fx := City.fence_x()
	await _stand(Vector2(fx - 1.2, City.GAP_Z), Vector2(fx + 2.0, City.GAP_Z))
	walked = await _walk(Vector2.RIGHT, 1.5)
	_check("C7: walking upright at the fence's gap, he's stopped at it", walked[0].x < fx, "x %.2f" % walked[0].x)
	walked = await _walk(Vector2.RIGHT, 2.0, true)
	_check("C7: sneaking (Ctrl), he's through it, onto the kerb strip", walked[0].x > fx + 0.4
		and walked[0].x < fx + City.KERB + 0.6, "x %.2f" % walked[0].x)
	walked = await _walk(Vector2.LEFT, 1.5)
	_check("C7: from the town's side, upright, he's stopped at it", walked[0].x > fx, "x %.2f" % walked[0].x)
	walked = await _walk(Vector2.LEFT, 2.0, true)
	_check("C7: sneaking, he's back through it", walked[0].x < fx - 0.4, "x %.2f" % walked[0].x)
	await _stand(Vector2(fx - 1.0, 6.0), Vector2(fx + 2.0, 6.0))
	walked = await _walk(Vector2.RIGHT, 2.0, true)
	_check("C7: sneaking at the fence away from its gap, he's stopped at it", walked[0].x < fx, "x %.2f" % walked[0].x)
	var gap: StaticBody3D = city.fence_gap
	# Since 17 Dec 2026, the squeezes' Ctrl in Level 2, as in Level 1's run (camp_input.gd).
	var prompts: Node = null
	for node in level.get_children():
		if node.get_script() == CampInput:
			prompts = node
	var marks := ""
	var marked := true
	for spot: Vector2 in [Vector2(fx, City.GAP_Z), Vector2(78.7, Town.YARD_Z.y), Vector2(84.5, Town.YARD_Z.y)]:
		var near := INF
		for node in get_nodes_in_group("squeeze"):
			if (node as Node3D).get_meta("prompt", CampInput.SQUEEZE_TEXT) == CampInput.SQUEEZE_TEXT:
				near = minf(near, _v2(node.global_position).distance_to(spot))
		marked = marked and near < 0.6
		marks += "%.2f m; " % near
	_check("its Ctrl, \"%s\", shown in Level 2 (camp_input.gd) at the fence's gap, and at lots 3 and 4's squeezes"
		% CampInput.SQUEEZE_TEXT, prompts != null and marked, marks)
	_check("C7: the gap's collider is on the gap's layer only, which the people's masks always have (camp_person.gd)",
		gap.collision_layer == Player.GAP_LAYER, gap.collision_layer)

	# C6's part: from where he opens to the kerb strip, on foot.
	await _stand(Vector2(start.x, start.z), Vector2(start.x + 2.0, start.z))
	var ok := true
	var log := ""
	# Across southbound to the barrier, where it stops him.
	walked = await _walk(Vector2.RIGHT, 4.0)
	log += "at the barrier %.2f; " % walked[0].x
	_event("jump", true)
	await _wait(2)
	_event("jump", false)
	await _wait(_secs(0.8))
	walked = await _walk(Vector2.RIGHT, 1.0)
	log += "past the barrier %.2f; " % walked[0].x
	ok = ok and walked[0].x > bx + 0.5
	# Off the barrier he may be a step aside of the gap's line (the hop up lands him up to 0.55 m aside): toward it, then
	# through it, sneaking.
	var by_gap := Vector2(fx - 1.0, City.GAP_Z)
	walked = await _walk(by_gap - _v2(player.global_position), by_gap.distance_to(_v2(player.global_position)) / 2.0)
	log += "by the gap (%.2f, %.2f); " % [walked[0].x, walked[0].y]
	walked = await _walk(Vector2.RIGHT, 2.5, true)
	log += "on %.2f" % walked[0].x
	ok = ok and walked[0].x > fx + 0.4
	_check("C6: from where Level 2 opens, over the barrier (F) and through the gap (Ctrl), to the kerb strip on foot",
		ok, log)

	# C6 for the town (phase 1's second piece), on from the kerb strip, on foot.
	var town = city.town
	var lane := Vector2(30.0, -1.2)
	var walk: Array = await _route([lane])
	_check("C6: on foot from the kerb strip, across the frontage road to the back lane", walk[0]
		and Town.LANE.has_point(_v2(player.global_position)), walk[1])
	walk = await _route([Vector2(40.0, -7.0)])
	_check("C6: on foot, the diner's service yard, behind it", walk[0]
		and Town.SERVICE_YARD.has_point(_v2(player.global_position)), walk[1])
	# Since phase 3a (the cook and the dumpster), round the diner's dumpster screen and crates, south of its open side,
	# then up west of the screen: the straight way from the service yard went through them. Its expected value is the same.
	# Since phase 3's patio (18 Dec 2026, the customer and the pie), up its east side past the empty chair, then west to
	# between its two tables: the straight way north went into table B. Its expected value is the same.
	walk = await _route([Vector2(40.0, -5.6), Vector2(32.5, -5.6), Vector2(32.5, -9.0), Vector2(34.1, -11.0),
		Vector2(34.1, -15.0), Vector2(32.5, -15.0)])
	_check("C6: on foot, the diner's patio, beside it", walk[0] and Town.PATIO.has_point(_v2(player.global_position)),
		walk[1])
	var yard1 := Rect2(Town.YARD_FENCES[0], Town.YARD_Z.x, 10.0, Town.YARD_Z.y - Town.YARD_Z.x)
	walk = await _route([Vector2(32.5, -2.0), Vector2(52.5, -1.5), Vector2(52.5, -6.0), Vector2(55.5, -8.5)])
	_check("C6: on foot along the lane, lot 1's backyard, through its open gate", walk[0]
		and yard1.has_point(_v2(player.global_position)), walk[1])
	walk = await _route([Vector2(52.5, -6.0), Vector2(52.5, -1.5), Vector2(64.5, -1.5), Vector2(64.5, -6.0),
		Vector2(67.0, -8.5)])
	_check("C6: on foot, lot 2's backyard, through its open gate", walk[0]
		and Rect2(Town.YARD_FENCES[1], yard1.position.y, 10.0, yard1.size.y).has_point(_v2(player.global_position)), walk[1])
	await _route([Vector2(64.5, -6.0), Vector2(64.5, -1.5)])
	var squeezed: Array = await _squeeze(Vector2(78.7, -1.5), Vector2(78.7, -6.5))
	_check("C6, C7: lot 3's shut gate: upright he's stopped at it; sneaking he's under it into the yard, and back out",
		squeezed[0] and squeezed[1], squeezed[2])
	squeezed = await _squeeze(Vector2(84.5, -1.5), Vector2(84.5, -6.5))
	_check("C6, C7: lot 4's broken pickets: upright he's stopped; sneaking he's through into the yard, and back out",
		squeezed[0] and squeezed[1], squeezed[2])
	walk = await _route([Vector2(75.0, 4.0)])
	_check("C6: on foot from the lane, the pocket park", walk[0] and Town.PARK.has_point(_v2(player.global_position)),
		walk[1])
	# Since 20 Dec 2026 round the car park's parked cars (car_park.gd), north of the trolley bay and south of the cars,
	# to the empty bay at x 40.5: the same spot, measured the same way.
	walk = await _route([Vector2(58.0, 4.0), Vector2(52.5, 8.6), Vector2(40.0, 8.6), Vector2(40.0, 7.0)])
	_check("C6: on foot, the car park", walk[0] and Town.CAR_PARK.has_point(_v2(player.global_position)), walk[1])

	# The park's trees, his to climb.
	var trees: Array = player.trees
	_check("the town's two trees are his to climb, the park's oak and maple", trees.size() == 2 and city.trees.size() == 2
		and _v2(trees[0].base).distance_to(Town.OAK) < 0.01 and _v2(trees[1].base).distance_to(Town.MAPLE) < 0.01,
		"%d trees" % trees.size())
	var climbed: bool = await _climb(Town.OAK, Vector2(0.0, -1.0))
	_check("walking into the oak, he climbs it, and gets down again", climbed and not player.climbing)
	climbed = await _climb(Town.MAPLE, Vector2(-1.0, 0.0))
	_check("walking into the maple, he climbs it, and gets down again", climbed and not player.climbing)

	# The east gate, shut.
	await _stand(Vector2(Town.EAST_WALL - 2.5, -1.2), Vector2(Town.EAST_WALL + 5.0, -1.2))
	walked = await _walk(Vector2.RIGHT, 2.0)
	_check("the east gate across the lane is shut: walking east at it, he's stopped",
		walked[0].x < Town.EAST_WALL and town.east_gate.collision_layer == ChaseLane.BARRIER_LAYER,
		"x %.2f" % walked[0].x)

	# C5's part: he can't leave the level.
	await _stand(Vector2(-2.0, City.NORTH + 3.0), Vector2(-2.0, City.NORTH - 5.0))
	walked = await _walk(Vector2.UP, 2.5)
	_check("C5: walking north up the verge, he's stopped at the portal", walked[0].y > City.NORTH, "z %.2f" % walked[0].y)
	await _stand(Vector2(3.5, City.SOUTH - 2.0), Vector2(3.5, City.SOUTH + 5.0))
	walked = await _walk(Vector2.DOWN, 4.0)
	_check("C5: walking south into a bore, he's stopped in it, short of BORE_DEEP",
		walked[0].y < City.SOUTH + City.BORE_DEEP, "z %.2f" % walked[0].y)
	# Since the town's built (phase 1's second piece), at its east wall and at the barricade across the frontage road,
	# where the grey hoarding stood.
	await _stand(Vector2(Town.EAST_WALL - 1.5, 5.0), Vector2(Town.EAST_WALL + 5.0, 5.0))
	walked = await _walk(Vector2.RIGHT, 2.0)
	_check("C5: walking east at the town's wall, he's stopped at it", walked[0].x < Town.EAST_WALL, "x %.2f" % walked[0].x)
	await _stand(Vector2(25.5, Town.NORTH_EDGE + 1.5), Vector2(25.5, Town.NORTH_EDGE - 5.0))
	walked = await _walk(Vector2.UP, 2.0)
	_check("C5: walking north at the town's wall, he's stopped at it, on the ground", walked[0].y > Town.NORTH_EDGE
		and player.global_position.y > -0.1, "z %.2f, y %.2f" % [walked[0].y, player.global_position.y])
	# C5 for the town: its other edges.
	await _stand(Vector2(60.0, Town.SOUTH_EDGE - 1.5), Vector2(60.0, Town.SOUTH_EDGE + 5.0))
	walked = await _walk(Vector2.DOWN, 2.0)
	_check("C5: walking south at the town's hedge, he's stopped at it", walked[0].y < Town.SOUTH_EDGE,
		"z %.2f" % walked[0].y)
	await _stand(Vector2(32.5, Town.NORTH_EDGE + 1.7), Vector2(32.5, Town.NORTH_EDGE - 5.0))
	walked = await _walk(Vector2.UP, 2.0)
	_check("C5: walking north from the patio at the hedge to Main Street, he's stopped at it",
		walked[0].y > Town.NORTH_EDGE, "z %.2f" % walked[0].y)
	await _stand(Vector2(49.5, -8.5), Vector2(49.5, -15.0))
	walked = await _walk(Vector2.UP, 2.0)
	_check("C5: walking north up the alley by the diner, he's stopped at its fence", walked[0].y > Town.SERVICE_YARD.position.y,
		"z %.2f" % walked[0].y)
	await _stand(Vector2(60.0, -11.5), Vector2(60.0, -18.0))
	walked = await _walk(Vector2.UP, 2.0)
	_check("C5: walking north from lot 1's yard between the houses, he's stopped at the fence there",
		walked[0].y > Town.YARD_Z.x, "z %.2f" % walked[0].y)
	var on_ramp := Town.ramp_at(0.3)
	await _stand(on_ramp, Town.ramp_at(0.6))
	await _walk_to(Town.ramp_at(0.6), 3.0)
	var gate: Vector2 = town.ramp_gate
	var at_gate := _v2(player.global_position)
	_check("up the off-ramp from the highway (cars only), he's stopped at the fence's gate across it",
		at_gate.x < City.fence_x() and at_gate.y > gate.x and at_gate.y < gate.y,
		"at %s, the gate z %.2f to %.2f" % [at_gate, gate.x, gate.y])

	# The town's walkways (the people and the dogs come in later phases).
	var map: RID = city.get_world_3d().navigation_map
	var from := Vector3(22.0, 0.0, 0.0)
	var reach := ""
	var reached := true
	for spot: Array in [["the lane", Vector2(70.0, -1.2)], ["the service yard", Vector2(40.0, -7.0)],
			["the patio", Vector2(32.5, -15.0)], ["lot 1", Vector2(55.5, -8.5)], ["lot 2", Vector2(67.0, -8.5)],
			["the park", Vector2(75.0, 4.0)], ["the oak", Town.OAK + Vector2(0.0, -1.0)],
			["the maple", Town.MAPLE + Vector2(-1.0, 0.0)], ["the car park", Vector2(40.0, 7.0)],
			["the east gate", Vector2(Town.EAST_WALL - 1.0, -1.2)]]:
		var to := Vector3(spot[1].x, 0.0, spot[1].y)
		var path := NavigationServer3D.map_get_path(map, from, to, true)
		var off := INF if path.is_empty() else _v2(path[-1]).distance_to(spot[1])
		reached = reached and off < 0.3
		reach += "%s %.2f m; " % [spot[0], off]
	_check("the town's walkways: a way from the kerb strip to each of its areas", reached, reach)
	var shut := true
	var log3 := ""
	for spot: Vector2 in [Vector2(78.7, -8.5), Vector2(84.5, -8.5)]:
		var to := Vector3(spot.x, 0.0, spot.y)
		var on := _v2(NavigationServer3D.map_get_closest_point(map, to)).distance_to(spot)
		var path := NavigationServer3D.map_get_path(map, from, to, true)
		var off := INF if path.is_empty() else _v2(path[-1]).distance_to(spot)
		shut = shut and on < 0.3 and off > 1.0
		log3 += "walkways %.2f m off, a way to %.2f m; " % [on, off]
	_check("C7: the walkways cover lots 3 and 4, but no way reaches them: the people never get through the squeezes",
		shut, log3)
	var inside := true
	var log5 := ""
	for spot: Vector2 in [Vector2(19.5, 0.0), Vector2(40.0, -27.0), Vector2(60.0, 28.0), Vector2(98.0, -1.2)]:
		var path := NavigationServer3D.map_get_path(map, from, Vector3(spot.x, 0.0, spot.y), true)
		for p: Vector3 in path:
			inside = inside and p.x > City.fence_x() and p.x < Town.EAST_WALL and p.z > Town.NORTH_EDGE \
				and p.z < Town.SOUTH_EDGE
		log5 += "to %s, ends %s; " % [spot, _v2(path[-1]) if not path.is_empty() else "-"]
	_check("C5: the walkways stay in the town: ways toward the verge, Main Street, past the hedge and the gate end inside",
		inside, log5 + "baked in %.0f ms" % town.bake_ms)

	_check("the beanie still on his head after the walk through the town, the squeezes and the climbs",
		player.model.mouth.get_node_or_null("WornBeanie") == worn and worn.visible and player.held == null)

	# Quit to title: Level 1 again.
	old = level
	level.call("quit_to_title")
	for i in _secs(2.0):
		await process_frame
		if current_scene != old and current_scene != null and current_scene.is_node_ready():
			break
	await _wait(10)
	level = current_scene
	_check("Quit to title from Level 2: the title, over Level 1", level != old and level.get("title") != null
		and level.get("forest") != null and level.get("city") == null)
	_finish()


func _finish() -> void:
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	_remove_save()
	GameSave.path_override = ""
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)


func _remove_save() -> void:
	for p in [SAVE, SAVE + ".tmp", SAVE + ".bad"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

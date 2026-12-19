extends SceneTree
## Level 2's task 7, "Send the dogs up the wrong tree" (CHANGE-BRIEF.md, revised 18 Dec 2026: "what phase 5 of the city
## builds, its fourth piece, the wrong tree"), through the real game from F1's city start and F1's "The dogs:
## restless", with real input (the keys as input events), the traffic and the arrival held off. It checks:
##   - the ring: three laps round either of the park's two trees, under its crown, lay a ring of scent there, drawn faint
##     on the ground where he ran; 2.5 laps don't; stepping out from under the crown starts the count again; the other
##     way round counts too; it fades over its last 20 s and is gone 60 s after it was laid;
##   - restless: with three of the town's six done the dogs aren't, and his laugh by the big dog doesn't wake it; the
##     fourth makes them restless; the next noise the big dog hears wakes it, and the finale starts: task 7 at the bottom
##     of the screen, the key task, not on the page; with no noise, 40 s after they grew restless;
##   - F1's "The dogs: restless": four of the six ticked, the dogs asleep and restless;
##   - the wrong tree: the oak ringed and him up the maple, the sausage dog smells the ring and barks up the oak; the
##     others come and bark up it too, each its own side of the trunk; 5 s of all three barking up it, task 7 ticks and
##     they're fooled: they stay barking up it, his laugh doesn't move them, and walking past them they don't corner him;
##   - the right tree: him up the ringed oak himself, they bark up it and aren't fooled;
##   - either tree: the maple ringed and him up the oak, they're fooled up the maple.
## Run it from the project folder:
##   bash scripts/run-test.sh test_wrong_tree.gd 60 600
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 18 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const CityTasks := preload("res://scripts/city_tasks.gd")
const Dogs := preload("res://scripts/dogs.gd")
const Dog := preload("res://scripts/dog.gd")
const Scent := preload("res://scripts/scent.gd")
const Town := preload("res://scripts/town.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## How far from a tree's middle he runs his laps.
const LAP_R := 1.4
## Out of the way, waiting: east in the lane.
const PARKED := [Vector3(86.0, 0, 0.6), Vector3(88.0, 0, 0.6), Vector3(90.0, 0, 0.6)]

var level: Node
var city: Node3D
var player: Player
var dogs: Dogs
var scent: Scent
var folk: Node
var tasks: RefCounted
var oak: Dictionary
var maple: Dictionary
## Each task ticked: [id, the pack's tick].
var ticked: Array = []
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's wrong tree: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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


func _load(point: String) -> void:
	_move(Vector2.ZERO)
	if level:
		level.queue_free()
		await _wait(3)
	Highway.held_off = true
	CityArrival.held_off = true
	DevMenu._next = point
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	dogs = level.get("dogs")
	scent = level.get("scent")
	folk = level.get("town_folk")
	tasks = level.get("tasks")
	oak = dogs.tree_near(Vector3(Town.OAK.x, 0, Town.OAK.y), 0.1)
	maple = dogs.tree_near(Vector3(Town.MAPLE.x, 0, Town.MAPLE.y), 0.1)
	ticked.clear()
	tasks.ticked.connect(_on_ticked)


func _on_ticked(id: String) -> void:
	ticked.append([id, dogs.tick])


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _tap(action: String) -> void:
	_event(action, true)
	await _wait(2)
	_event(action, false)


func _press_strength(action: String, strength: float) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	ev.strength = strength
	Input.parse_input_event(ev)


func _move(way: Vector2) -> void:
	for action: String in MOVES:
		_event(action, false)
	if way == Vector2.ZERO or level == null:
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
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(3)


func _walk_to(to: Vector2, most := 15.0) -> void:
	for i in _secs(most):
		var d := to - _v2(player.global_position)
		if d.length() < 0.2:
			break
		if i % 4 == 0:
			_move(d.normalized())
		await physics_frame
	_move(Vector2.ZERO)
	await _wait(2)


## Walking `turns` times round `center`, `r` out, `way` 1 one way round and -1 the other, steering as a player would.
func _circle(center: Vector2, r: float, turns: float, way := 1.0) -> void:
	var p := _v2(player.global_position) - center
	var last := atan2(p.y, p.x)
	var gone := 0.0
	for i in _secs(40.0):
		p = _v2(player.global_position) - center
		var a := atan2(p.y, p.x)
		gone += absf(angle_difference(last, a))
		last = a
		if gone >= turns * TAU:
			break
		if i % 2 == 0:
			var tangent := Vector2(-sin(a), cos(a)) * way
			var radial := -p.normalized() * clampf((p.length() - r) * 2.0, -1.0, 1.0)
			_move((tangent + radial).normalized())
		await physics_frame
	_move(Vector2.ZERO)
	await _wait(2)


## Up `tree` from the south: walking into its trunk, then up to the top.
func _climb(tree: Dictionary) -> void:
	var base: Vector3 = tree.base
	await _walk_to(Vector2(base.x, base.z + 1.2))
	_move(Vector2(0, -1))
	await _until(func(): return player.climbing, 3.0)
	_move(Vector2.ZERO)
	_event("move_forward", true)
	await _wait(_secs(2.5))
	_event("move_forward", false)
	await _wait(2)


## Down from the tree he's up, onto the ground.
func _climb_down() -> void:
	_event("move_back", true)
	await _until(func(): return not player.climbing and not player.is_hopping(), 5.0)
	_event("move_back", false)
	await _wait(5)


func _until(done: Callable, most: float) -> float:
	for i in _secs(most):
		if done.call():
			return float(i) / Engine.physics_ticks_per_second
		await physics_frame
	return -1.0


## Setting a scene: all three waiting out of the way in the lane, the pack after him (so nothing sets them off) and its
## word of him forgotten.
func _park() -> void:
	var k := 0
	for dog: Dog in dogs.dogs:
		dog.wait_here()
		dog.put(PARKED[k], 0.0)
		k += 1
	dogs.state = Dogs.State.HUNT
	dogs.word = Vector3.INF
	dogs.bay_at = Vector3.INF


## The three set going from round `tree`, west of it: the sausage dog within its smell, the others back a little, the
## pack's word of him by the tree.
func _set_off_round(tree: Dictionary) -> void:
	var b: Vector3 = tree.base
	dogs.tell(Vector3(b.x - 2.5, 0, b.z))
	dogs.sausage.put(Vector3(b.x - 3.2, 0, b.z + 2.0), PI / 2.0)
	dogs.tiny.put(Vector3(b.x - 5.0, 0, b.z - 3.0), PI / 2.0)
	dogs.big.put(Vector3(b.x - 6.0, 0, b.z + 1.0), PI / 2.0)
	for dog: Dog in dogs.dogs:
		dog.hunt()


## True while all three stand barking up `tree` (bark_up at its trunk).
func _all_up(tree: Dictionary) -> bool:
	for d: Dog in dogs.dogs:
		if d.doing != "bay" or d.bay_tree != tree or d.bay_from == Vector3.INF or d.anim.assigned_animation != "bark_up":
			return false
	return true


## True while the sausage dog stands barking up the oak.
func _sausage_up_oak() -> bool:
	var d: Dog = dogs.sausage
	return d.doing == "bay" and d.bay_tree == oak and d.anim.assigned_animation == "bark_up"


## True while the pack's asleep, each dog at its rest.
func _asleep() -> bool:
	if dogs.state != Dogs.State.ASLEEP:
		return false
	for d: Dog in dogs.dogs:
		if d.state != Dog.State.REST:
			return false
	return true


## How far each dog is from where its front paws are on `tree`'s trunk, the worst of them.
func _worst_off(tree: Dictionary) -> float:
	var b: Vector3 = tree.base
	var worst := 0.0
	for d: Dog in dogs.dogs:
		worst = maxf(worst, absf(_v2(d.global_position - b).length() - d.stand_off(tree)))
	return worst


## The smallest angle round `tree`'s trunk between any two of the dogs.
func _closest_apart(tree: Dictionary) -> float:
	var b: Vector3 = tree.base
	var angles := []
	for d: Dog in dogs.dogs:
		var o := _v2(d.global_position - b)
		angles.append(atan2(o.y, o.x))
	var least := TAU
	for i in angles.size():
		for j in range(i + 1, angles.size()):
			least = minf(least, absf(angle_difference(angles[i], angles[j])))
	return least


func _event_tick(prefix: String) -> int:
	for e: Array in dogs.events:
		if String(e[1]).begins_with(prefix):
			return int(e[0])
	return -1


func _task_ticked(id: String) -> int:
	for t: Array in ticked:
		if t[0] == id:
			return int(t[1])
	return -1


func _run() -> void:
	await _load("city")
	if dogs == null or scent == null or tasks == null:
		_check("the city builds the dogs, his scent and its tasks", false, "%s %s %s" % [dogs, scent, tasks])
		_finish()
		return
	_check("the pack knows the city's tasks, and his scent the park's two trees to ring, the oak and the maple",
		dogs.tasks == tasks and scent.trees.size() == 2 and scent.trees.has(oak) and scent.trees.has(maple),
		"%d trees" % scent.trees.size())

	# --- The ring ---
	await _stand(Town.OAK + Vector2(LAP_R, 0), Town.OAK + Vector2(LAP_R, 1))
	await _circle(Town.OAK, LAP_R, 2.5, 1.0)
	var laps_25: float = scent.laps()
	var rings_25: int = scent.rings.size()
	_check("2.5 laps round the oak lay no ring", rings_25 == 0 and laps_25 >= 2.4 and laps_25 < 3.0,
		"%.2f laps, %d rings" % [laps_25, rings_25])
	await _circle(Town.OAK, LAP_R, 0.7, 1.0)
	var ring: Dictionary = scent.ring_of(oak)
	_check("three laps round the oak, under its crown, lay a ring there", not ring.is_empty(),
		"%d rings" % scent.rings.size())
	var mesh: MeshInstance3D = null if ring.is_empty() else ring.mesh
	var mat: StandardMaterial3D = null if mesh == null else mesh.material_override
	_check("the ring drawn faint on the ground where he ran, unlit, deciding nothing", mesh != null and mesh.visible
		and mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED
		and mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA
		and absf(mat.albedo_color.a - Scent.RING_ALPHA) < 0.001 and absf(float(ring.radius) - LAP_R) < 0.25
		and scent.find_children("*", "CollisionObject3D", true, false).is_empty(),
		"radius %.2f, alpha %.2f" % [ring.get("radius", 0.0), mat.albedo_color.a if mat else -1.0])
	var oak_laid: float = ring.get("at", 0.0)

	await _walk_to(Town.MAPLE + Vector2(-LAP_R, 0))
	await _circle(Town.MAPLE, LAP_R, 2.0, -1.0)
	var laps_2: float = scent.laps()
	await _walk_to(Town.MAPLE + Vector2(-4.0, 0))
	var laps_out: float = scent.laps()
	await _walk_to(Town.MAPLE + Vector2(-LAP_R, 0))
	await _circle(Town.MAPLE, LAP_R, 2.0, -1.0)
	_check("stepping out from under its crown starts the count again: two laps of the maple, out, and two more lay none",
		laps_2 >= 1.9 and laps_out == 0.0 and scent.ring_of(maple).is_empty(),
		"%.2f laps, %.2f out from under it, %d rings" % [laps_2, laps_out, scent.rings.size()])
	await _circle(Town.MAPLE, LAP_R, 1.1, -1.0)
	_check("three laps the other way round the maple lay a ring there too: either tree",
		not scent.ring_of(maple).is_empty() and scent.ring_of(maple).tree == maple, "%d rings" % scent.rings.size())

	await _stand(Vector2(70.0, 2.0), Vector2(70.0, 3.0))
	await _until(func(): return scent.clock - oak_laid >= 50.0, 70.0)
	var alpha_50: float = mat.albedo_color.a if is_instance_valid(mesh) else -1.0
	var gone := await _until(func(): return scent.ring_of(oak).is_empty(), 15.0)
	var gone_at: float = scent.clock - oak_laid
	await _wait(3)
	_check("the ring fades over its last 20 s, and is gone 60 s after it was laid", absf(alpha_50 - 0.2) < 0.01
		and gone >= 0.0 and absf(gone_at - Scent.RING_TIME) < 0.05 and not is_instance_valid(mesh),
		"alpha %.3f at 50 s, gone at %.2f s" % [alpha_50, gone_at])

	# --- Restless ---
	# The road's crossed, as his arrival (held off) would tick it, so the finale's task is the next key task.
	tasks.done("road")
	tasks.reveal()
	await _stand(Vector2(58.0, -1.0), Vector2(63.0, -1.4))
	for id: String in ["dumpster", "pie", "dominoes"]:
		tasks.done(id)
	await _wait(30)
	_check("three of the town's six done: the dogs aren't restless, and sleep on", not dogs.restless and _asleep(),
		"%d done" % tasks.town_done())
	var heard_from: int = folk.heard_log.size()
	await _tap("chitter")
	await _wait(30)
	var heard_big := false
	for i in range(heard_from, folk.heard_log.size()):
		heard_big = heard_big or folk.heard_log[i][4].has("BigDog")
	_check("not restless, his laugh by the big dog doesn't wake it", heard_big and _asleep(), heard_big)
	var done_at: int = dogs.tick
	tasks.done("donut")
	await _until(func(): return dogs.restless, 1.0)
	_check("the fourth done: restless on its next tick, the dogs still asleep, task 7 not on the list yet",
		dogs.restless and _event_tick("restless") - done_at <= 1 and _asleep()
		and not tasks.list.any(func(t: Dictionary) -> bool: return t.id == "dogs"),
		"restless %d tick(s) after" % (_event_tick("restless") - done_at))
	await _wait(60)
	heard_from = folk.heard_log.size()
	var laugh_at: int = dogs.tick
	await _tap("chitter")
	await _until(func(): return dogs.state != Dogs.State.ASLEEP, 1.0)
	var woke := _event_tick("woken by a noise")
	_check("restless, the next noise the big dog hears (his laugh 5 m off) wakes it, and the finale starts",
		woke >= 0 and woke - laugh_at <= 3 and dogs.big.state == Dog.State.WAKE and dogs.tiny.state == Dog.State.HUNT,
		"woken %d tick(s) after the laugh: %s" % [woke - laugh_at, dogs.events])
	var key: Dictionary = tasks.key_task()
	_check("task 7 at the bottom of the screen, the key task, not on the page", key.get("id", "") == "dogs"
		and key.text == CityTasks.FINALE[0].text and key.hint == CityTasks.FINALE[0].hint
		and not tasks.shown().any(func(t: Dictionary) -> bool: return t.id == "dogs"), key.get("text", ""))

	# --- The wrong tree ---
	_park()
	await _stand(Town.OAK + Vector2(LAP_R, 0), Town.OAK + Vector2(LAP_R, 1))
	await _circle(Town.OAK, LAP_R, 3.1, 1.0)
	var oak_ring := not scent.ring_of(oak).is_empty()
	await _climb(maple)
	_check("setting the scene: the oak ringed, him up the maple, the dogs out of the way",
		oak_ring and player.climbing and player.global_position.y > 2.0
		and _v2(player.global_position - maple.base).length() < 1.0, "%s up" % player.global_position)
	var corners: int = dogs.corners
	_set_off_round(oak)
	var off_tick: int = dogs.tick
	var sausage_up := await _until(_sausage_up_oak, 6.0)
	var sausage_off := absf(_v2(dogs.sausage.global_position - oak.base).length() - dogs.sausage.stand_off(oak))
	_check("the sausage dog smells the ring and barks up the oak, its paws on the trunk, though he's up the maple",
		sausage_up >= 0.0 and sausage_off < 0.07, "%.2f s on, %.3f m off" % [sausage_up, sausage_off])
	var all_up := await _until(func(): return _all_up(oak), 15.0)
	var all_tick: int = dogs.tick
	_check("the others come to its bay and bark up the oak too, each its own side of the trunk", all_up >= 0.0
		and _worst_off(oak) < 0.07 and _closest_apart(oak) >= Dog.SPREAD - 0.1,
		"all three up it %.2f s after they set off, %.3f m off at worst, %.2f rad apart at least"
		% [float(all_tick - off_tick) / Engine.physics_ticks_per_second, _worst_off(oak), _closest_apart(oak)])
	await _until(func(): return dogs.state == Dogs.State.FOOLED, 8.0)
	var fooled := _event_tick("fooled up the oak")
	var after := float(fooled - all_tick) / Engine.physics_ticks_per_second
	_check("5 s of all three barking up it, him up the maple out of the tiny dog's sight: task 7 ticks", fooled >= 0
		and absf(after - Dogs.TREED_TIME) <= 2.5 / Engine.physics_ticks_per_second and tasks.is_done("dogs")
		and _task_ticked("dogs") == fooled and tasks.key_task().get("id", "") != "dogs",
		"%.3f s after all three were up it: %s" % [after, dogs.events])
	await _wait(_secs(10.0))
	_check("fooled, they stay barking up it, the tiny dog's eyes shut to him", dogs.state == Dogs.State.FOOLED
		and dogs.dogs.all(func(d: Dog) -> bool: return d.state == Dog.State.TREED) and _all_up(oak)
		and dogs.tiny.eyes.blind, "10 s on: %.3f m off at worst" % _worst_off(oak))
	await _climb_down()
	await _walk_to(Vector2(Town.OAK.x + 2.2, Town.OAK.y + 0.5), 20.0)
	await _tap("chitter")
	await _wait(_secs(3.0))
	_check("he climbs down and walks past them, laughing: they don't move, nor corner him", dogs.corners == corners
		and dogs.state == Dogs.State.FOOLED and _all_up(oak) and _worst_off(oak) < 0.07,
		"%.2f m from the oak, corners %d" % [_v2(player.global_position - oak.base).length(), dogs.corners - corners])
	print("The pack's decisions (city): %s" % [dogs.events])

	# --- F1's "The dogs: restless", and the 40 s ---
	await _load("restless")
	await _wait(5)
	_check("F1's \"The dogs: restless\": four of the six ticked, the dogs asleep and restless, him in the back lane",
		tasks.town_done() == 4 and dogs.restless and _event_tick("restless") >= 0
		and dogs.dogs.all(func(d: Dog) -> bool: return d.state == Dog.State.REST)
		and _v2(player.global_position).distance_to(Vector2(56.0, -1.0)) < 0.3, "%d done" % tasks.town_done())
	var restless_at: float = dogs.restless_at
	await _until(func(): return dogs.state != Dogs.State.ASLEEP, Dogs.RESTLESS_WAIT + 5.0)
	var waited: float = dogs.clock - restless_at
	_check("with no noise, 40 s after they grew restless the big dog wakes, and task 7 is on",
		_event_tick("woken by 40 s") >= 0 and absf(waited - Dogs.RESTLESS_WAIT) <= 1.5 / Engine.physics_ticks_per_second
		and tasks.key_task().get("id", "") == "dogs", "%.3f s: %s" % [waited, dogs.events])

	# --- The right tree ---
	_park()
	await _walk_to(Town.OAK + Vector2(LAP_R, 0))
	await _circle(Town.OAK, LAP_R, 3.1, 1.0)
	await _climb(oak)
	_set_off_round(oak)
	all_up = await _until(func(): return _all_up(oak), 15.0)
	await _wait(_secs(Dogs.TREED_TIME + 3.0))
	_check("the right tree: him up the ringed oak himself, all three bark up it, and 8 s on they aren't fooled",
		all_up >= 0.0 and player.climbing and dogs.state == Dogs.State.HUNT and _all_up(oak)
		and not tasks.is_done("dogs"), "all up %.2f s on, the tiny dog seeing him up it %s, %s"
		% [all_up, dogs.tiny.eyes.seeing, dogs.events])

	# --- Either tree: the maple ringed, him up the oak ---
	_park()
	await _climb_down()
	await _walk_to(Town.MAPLE + Vector2(-LAP_R, 0), 20.0)
	await _circle(Town.MAPLE, LAP_R, 3.1, 1.0)
	var maple_ring := not scent.ring_of(maple).is_empty()
	await _climb(oak)
	_set_off_round(maple)
	await _until(func(): return dogs.state == Dogs.State.FOOLED, 25.0)
	_check("either tree: the maple ringed and him up the oak, they're fooled up the maple, and task 7 ticks",
		maple_ring and _event_tick("fooled up the maple") >= 0 and tasks.is_done("dogs") and _all_up(maple),
		"%s" % [dogs.events])
	print("The pack's decisions (restless): %s" % [dogs.events])
	_finish()


func _finish() -> void:
	_move(Vector2.ZERO)
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

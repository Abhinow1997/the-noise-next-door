extends SceneTree
## Level 2's dogs in the town (CHANGE-BRIEF.md, revised 18 Dec 2026: "what phase 5 of the city builds, its third
## piece, the dogs in the town"; since 19 Dec 2026, "task 7, two dogs shut in the yards": two dogs, the big dog gone,
## woken by a noise), through the real game from F1's city start, with real input (the keys as input events), the
## traffic and the arrival held off. It checks:
##   - the pack: two dogs, each its own rig and AnimationPlayer, where the canvas has them (the tiny dog sitting in lot
##     3's yard, the sausage dog asleep in lot 4's), solid to nothing, hearing the town's noises; the puddle; the
##     walkways' ways through the lots' squeezes for the small dogs alone, and no dog's way through the town fence's gap
##     (C7);
##   - asleep, they do nothing: he walks the lane past both their yards and laughs out of their earshot;
##   - his trail: a point every STEP he walks, its head's time kept up while he stands, none while he's up on a crate,
##     each gone TRAIL_TIME after it's laid;
##   - a noise wakes them: his laugh in the lane, heard by the tiny dog; the sausage dog gets up (`wake`), the tiny
##     dog's straight off, and the two come out through their own squeezes;
##   - the tiny dog's eyes: not him sneaking past its sneaking reach; him in its cone, it's after him yapping (heard 10
##     m), no faster than TINY's run; losing him, it runs to where it last saw him and looks about; its cone drawn at
##     CONE_FAINT, and only as far as it sees him in the dark (since 19 Dec 2026);
##   - the sausage dog's nose: it follows his trail without cutting the corner, and loses it at the puddle he waded
##     through, staying on its near side;
##   - caught (since 19 Dec 2026, "a dog that catches him snaps, he bolts, and the chase goes on"): a dog touching him
##     snaps and yaps, and he leaps away at once, dropping what he held, never the beanie, his keys his; it barks at him
##     SNAP_BARK where it stands, then it's after him again, the other dog hunting on, nobody going home;
##   - their patch (since 19 Dec 2026, "the dogs keep to the houses' lane and the park"): the houses' lane, the yards and
##     the park, not the car park, the diner's yard or the lane past the houses; him off it, they're after him no
##     further than its edge, and back on it they're after him again; off it, each barks after him at the lane's edge
##     EDGE_BARK, then goes home and lies down where it lay, asleep again till a noise wakes them;
##   - out of reach: up the oak, the tiny dog barks up its trunk, the sausage dog comes to the bay and barks up it too,
##     and neither corners him.
## Run it from the project folder:
##   bash scripts/run-test.sh test_dogs.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 18 Dec 2026; two dogs, woken by a noise, on 19 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const Dogs := preload("res://scripts/dogs.gd")
const Dog := preload("res://scripts/dog.gd")
const Scent := preload("res://scripts/scent.gd")
const Town := preload("res://scripts/town.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## Out of every dog's sight and reach, in the car park.
const AWAY := Vector2(88.0, 13.0)
## Out of the way, waiting: east in the lane.
const PARKED := [Vector3(88.0, 0, 0.6), Vector3(90.0, 0, 0.6)]

var level: Node
var city: Node3D
var player: Player
var dogs: Dogs
var scent: Scent
var folk: Node
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's dogs: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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
	Highway.held_off = true
	CityArrival.held_off = true
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	dogs = level.get("dogs")
	scent = level.get("scent")
	folk = level.get("town_folk")


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _tap(action: String) -> void:
	_event(action, true)
	await _wait(2)
	_event(action, false)


func _move(way: Vector2) -> void:
	for action: String in MOVES:
		_event(action, false)
	if way == Vector2.ZERO:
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


func _press_strength(action: String, strength: float) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	ev.strength = strength
	Input.parse_input_event(ev)


func _stand(at: Vector2, toward: Vector2) -> void:
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(3)


func _walk_to(to: Vector2, most := 6.0) -> void:
	for i in _secs(most):
		var d := to - _v2(player.global_position)
		if d.length() < 0.25:
			break
		if i % 6 == 0:
			_move(d.normalized())
		await physics_frame
	_move(Vector2.ZERO)
	await _wait(2)


func _until(done: Callable, most: float) -> float:
	for i in _secs(most):
		if done.call():
			return float(i) / Engine.physics_ticks_per_second
		await physics_frame
	return -1.0


## Setting a scene for `dog`: all three waiting, the other two out of the way, the pack after him (so nothing sets them
## off again) and its word of him forgotten. The test then sets `dog` hunting.
func _only(dog: Dog) -> void:
	var k := 0
	for other: Dog in dogs.dogs:
		other.wait_here()
		if other != dog:
			other.put(PARKED[k], 0.0)
			k += 1
	dogs.state = Dogs.State.HUNT
	dogs.word = Vector3.INF
	dogs.bay_at = Vector3.INF


## The pack's barks heard since `from` in town_folk.gd's log, `radius` round.
func _heard_since(from: int, radius: float) -> int:
	var n := 0
	for i in range(from, folk.heard_log.size()):
		if absf(float(folk.heard_log[i][2]) - radius) < 0.01:
			n += 1
	return n


func _run() -> void:
	await _load_city()
	if dogs == null or scent == null:
		_check("the city builds the dogs and his scent", false, "%s %s" % [dogs, scent])
		_finish()
		return
	var tiny: Dog = dogs.tiny
	var sausage: Dog = dogs.sausage
	await _stand(Vector2(58.0, -1.0), Vector2(70.0, -1.0))

	# --- The pack ---
	var rigs := []
	for dog: Dog in dogs.dogs:
		rigs.append("%s %s" % [dog.kind, dog.spec.rig.get_file()])
	var places_ok := true
	for dog: Dog in dogs.dogs:
		var rest: Array = Dogs.RESTS[dog.kind]
		places_ok = places_ok and _v2(dog.global_position - rest[0]).length() < 0.01 \
			and dog.anim.assigned_animation == rest[2] and dog.state == Dog.State.REST
	_check("the pack: two dogs, the tiny dog and the sausage dog, each its own rig and AnimationPlayer, solid to nothing",
		dogs.dogs.size() == 2 and dogs.dogs.all(func(d: Dog) -> bool: return d.anim != null and d.collision_layer == 0)
		and tiny.spec.rig.ends_with("dog_tiny.glb") and sausage.spec.rig.ends_with("dog_sausage.glb")
		and level.find_children("*", "", true, false).all(func(n: Node) -> bool: return not (n is Dog) or dogs.dogs.has(n)),
		rigs)
	_check("where the canvas has them: the tiny dog sitting in lot 3's yard, the sausage dog asleep in lot 4's",
		places_ok and tiny.global_position.x > 70.5 and tiny.global_position.x < 80.5
		and tiny.global_position.z < Town.YARD_Z.y and sausage.global_position.x > 80.5
		and sausage.global_position.z < Town.YARD_Z.y,
		"%s %s" % [_v2(tiny.global_position), _v2(sausage.global_position)])
	_check("they hear the town's noises, as its people do", dogs.dogs.all(func(d: Dog) -> bool: return folk.people.has(d)),
		folk.people.size())
	var puddle: Node3D = scent.get_node_or_null("Puddle")
	_check("the puddle in the pocket park, where the canvas has it, drawn only", puddle != null and puddle.visible
		and Scent.PUDDLE.distance_to(Vector2(73.5, 6.8)) < 0.01
		and scent.find_children("*", "CollisionObject3D", true, false).is_empty(), Scent.PUDDLE)
	var map: RID = player.get_world_3d().navigation_map
	var small_layers := 1 | Dog.SMALL_WAY
	var lot3 := Vector3(76.0, 0, -8.0)
	var lot4 := Vector3(86.0, 0, -8.0)
	var lane := Vector3(80.0, 0, -1.5)
	var small_in := NavigationServer3D.map_get_path(map, lane, lot3, true, small_layers)
	var small_in4 := NavigationServer3D.map_get_path(map, lane, lot4, true, small_layers)
	var plain_in := NavigationServer3D.map_get_path(map, lane, lot3, true, 1)
	var through_x := INF
	for i in range(1, small_in.size()):
		if (small_in[i - 1].z - Town.YARD_Z.y) * (small_in[i].z - Town.YARD_Z.y) <= 0.0:
			through_x = small_in[i].x
	_check("the walkways: a small dog's way into lots 3 and 4 is through their squeezes, its own; the walkways alone "
		+ "don't get there", small_in.size() > 0 and _v2(small_in[-1] - lot3).length() < 0.1 and small_in4.size() > 0
		and _v2(small_in4[-1] - lot4).length() < 0.1 and absf(through_x - 78.7) < 0.3
		and (plain_in.is_empty() or _v2(plain_in[-1] - lot3).length() > 1.0),
		"small in at x %.2f; the walkways' alone ends %.2f m short" % [through_x,
			_v2(plain_in[-1] - lot3).length() if not plain_in.is_empty() else INF])
	var over := NavigationServer3D.map_get_path(map, Vector3(23.0, 0, 0.0), Vector3(15.0, 0, 0.0), true, small_layers)
	_check("C7: no dog's way through the town fence's gap", over.is_empty() or over[-1].x > Town.FENCE_X,
		"its way ends at x %.2f" % (over[-1].x if not over.is_empty() else INF))

	# --- Asleep, they do nothing; his trail ---
	var first_id: int = scent.head() + 1
	var heard_before: int = folk.heard_log.size()
	await _walk_to(Vector2(70.0, -0.3), 8.0)
	await _walk_to(Vector2(80.0, -0.3), 8.0)
	await _tap("chitter")
	await _wait(_secs(2.0))
	var still := dogs.dogs.all(_resting)
	var dog_heard := false
	var laughs := 0
	for i in range(heard_before, folk.heard_log.size()):
		laughs += 1
		for dog: Dog in dogs.dogs:
			dog_heard = dog_heard or (folk.heard_log[i][4] as Array).has(String(dog.name))
	_check("asleep they do nothing: he walks the lane past both their yards, and laughs 9.7 m from the nearest, out of its "
		+ "earshot (8 m)", still and laughs > 0 and not dog_heard and dogs.state == Dogs.State.ASLEEP,
		"%d noise(s), a dog heard %s, both still %s" % [laughs, dog_heard, still])
	var gaps := []
	for id in range(first_id + 1, scent.head() + 1):
		if scent.has(id) and scent.has(id - 1):
			gaps.append(snappedf(_v2(scent.at(id) - scent.at(id - 1)).length(), 0.001))
	var gaps_ok := gaps.size() > 10 and gaps.slice(0, -1).all(_one_step)
	_check("his trail: a point every STEP (0.3 m) he walks", gaps_ok, "%d points, %s to %s m apart" % [gaps.size(),
		gaps.min() if gaps else 0, gaps.max() if gaps else 0])
	_check("standing, its head's time kept up under him", absf(scent.laid(scent.head()) - scent.clock) < 0.05,
		"%.3f s old" % (scent.clock - scent.laid(scent.head())))
	# Up on a crate in the diner's yard (the cook's inside till his first run).
	await _stand(Vector2(37.54, -6.6), Vector2(37.54, -7.62))
	await _wait(5)
	var head_before: int = scent.head()
	await _tap("jump")
	await _until(func(): return not player.is_hopping() and player.global_position.y > 0.4, 2.0)
	var on_crate := player.global_position.y
	var laid_before: float = scent.laid(scent.head())
	await _wait(_secs(1.0))
	_check("up on a crate (0.5 m) he lays none", on_crate > 0.4 and scent.head() == head_before
		and scent.laid(scent.head()) == laid_before, "his feet %.2f m up, %d new points" % [on_crate,
		scent.head() - head_before])

	# --- A noise wakes them ---
	# In the lane 6 m from where the tiny dog sits, him facing away from it, then off out of the way.
	await _stand(Vector2(73.0, -2.4), Vector2(73.0, 2.0))
	var tick0: int = dogs.tick
	heard_before = folk.heard_log.size()
	await _tap("chitter")
	var woke_in := await _until(func(): return dogs.state != Dogs.State.ASLEEP, 1.0)
	var tiny_heard := false
	for i in range(heard_before, folk.heard_log.size()):
		tiny_heard = tiny_heard or (folk.heard_log[i][4] as Array).has(String(tiny.name))
	var waking := sausage.state == Dog.State.WAKE and sausage.anim.assigned_animation == "wake"
	var tiny_hunts := tiny.state == Dog.State.HUNT
	var woke_by := dogs.events.any(func(e: Array) -> bool: return e[1] == "woken by a noise")
	_check("a noise wakes them: his laugh in the lane, 6 m from the tiny dog, heard by it; the sausage dog gets up "
		+ "(`wake`), the tiny dog's straight off", woke_in >= 0.0 and tiny_heard and woke_by and waking and tiny_hunts
		and dogs.state == Dogs.State.HUNT, "woken %.3f s on, tiny heard %s" % [woke_in, tiny_heard])
	await _stand(AWAY, AWAY + Vector2(1, 0))
	var crossed := {"tiny": INF, "sausage": INF}
	var t := 0.0
	while t < 12.0 and (crossed.tiny == INF or crossed.sausage == INF):
		var was := {"tiny": tiny.global_position, "sausage": sausage.global_position}
		await physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
		for kind: String in ["tiny", "sausage"]:
			var now: Vector3 = dogs.get(kind).global_position
			if crossed[kind] == INF and was[kind].z < Town.YARD_Z.y and now.z >= Town.YARD_Z.y:
				crossed[kind] = now.x
	_check("the two come out through their own squeezes", absf(crossed.tiny - Dogs.SQUEEZES[0]) < 0.35
		and absf(crossed.sausage - Dogs.SQUEEZES[1]) < 0.35, "tiny at x %.2f, sausage at x %.2f" % [crossed.tiny,
		crossed.sausage])

	# --- The tiny dog's eyes ---
	_only(tiny)
	tiny.put(Vector3(72.0, 0, 0.6), -PI / 2.0)
	# The sausage dog just ahead of it, so it stands facing him (trotting after it, it keeps FOLLOW_GAP behind).
	sausage.put(Vector3(71.0, 0, 0.6), -PI / 2.0)
	await _stand(Vector2(68.0, 0.6), Vector2(60.0, 0.6))
	_event("sneak", true)
	await _wait(3)
	tiny.hunt()
	await _wait(_secs(1.0))
	var sneaked_unseen: bool = not tiny.eyes.seeing and tiny.doing != "chase"
	_event("sneak", false)
	var seen_in := await _until(func(): return tiny.doing == "chase", 1.0)
	_check("the tiny dog's eyes: him sneaking 4 m ahead, past its sneaking reach (3.3 m), not seen; upright, seen",
		sneaked_unseen and seen_in >= 0.0, "seen %.2f s after he stood up" % seen_in)
	# He runs west, it after him.
	heard_before = folk.heard_log.size()
	await _stand(Vector2(_v2(player.global_position).x - 0.0, 0.6), Vector2(50.0, 0.6))
	_event("run", true)
	_move(Vector2(-1, 0))
	var fastest := 0.0
	var prev := tiny.global_position
	for i in _secs(2.0):
		await physics_frame
		fastest = maxf(fastest, _v2(tiny.global_position - prev).length() * Engine.physics_ticks_per_second)
		prev = tiny.global_position
	_move(Vector2.ZERO)
	_event("run", false)
	var yaps := _heard_since(heard_before, Dog.YAP_HEARD)
	_check("seeing him, it's after him yapping (heard 10 m), at up to its run (3.6 m/s)", tiny.doing == "chase"
		and fastest > 3.3 and fastest < 3.65 and yaps >= 3, "%.2f m/s at most, %d yaps in 2 s" % [fastest, yaps])
	var last_seen: Vector3 = tiny.lead
	await _stand(AWAY, AWAY + Vector2(1, 0))
	var sought := await _until(func(): return tiny.doing == "look", 6.0)
	var looked_from := tiny.global_position
	var look_t := await _until(func(): return tiny.doing != "look", 4.0)
	_check("out of its sight, it runs to where it last saw him and looks about there (`sniff`) for 2 s",
		sought >= 0.0 and _v2(looked_from - last_seen).length() < 0.8 and absf(look_t - Dog.LOOK_FOR) < 0.1,
		"%.2f m from it, looked %.2f s" % [_v2(looked_from - last_seen).length(), look_t])

	# Its cone, drawn: fainter than the people's, and only as far as it sees him in the dark.
	await _stand(Vector2(73.5, 0.4), Vector2(73.5, 3.0))
	await _wait(3)
	var lit_reach: float = tiny.eyes.reach
	var drawn: float = tiny.eyes.drawn_length()
	var look: ShaderMaterial = tiny.eyes.material()
	var watch: Color = look.get_shader_parameter("watch_color")
	var alarm: Color = look.get_shader_parameter("alarm_color")
	_check("its cone drawn at half the people's strength, and only as far as it sees him in the dark: in a streetlight's "
		+ "pool it sees him %.1f m, its cone drawn %.1f m" % [lit_reach, drawn], absf(lit_reach - Dog.TINY_SIGHT * 1.5)
		< 0.01 and absf(drawn - Dog.TINY_SIGHT) < 0.01 and absf(watch.a - VisionCone.WATCHING.a * Dog.CONE_FAINT) < 0.01
		and absf(alarm.a - VisionCone.SEEING.a * Dog.CONE_FAINT) < 0.01, "alpha %.3f and %.3f" % [watch.a, alarm.a])

	# --- The sausage dog's nose, and the puddle ---
	_only(sausage)
	sausage.put(Vector3(59.5, 0, 0.6), PI / 2.0)
	await _stand(Vector2(61.0, 0.6), Vector2(68.0, 0.6))
	var route := [Vector2(68.0, 0.6), Vector2(68.0, 6.8), Vector2(70.6, 6.8), Vector2(76.6, 6.8), Vector2(78.5, 6.8)]
	var wades_before: int = scent.wades
	await _walk_to(route[0])
	sausage.hunt()
	var trail := []
	var path := []
	var walking := [true]
	var follow := func() -> void:
		while walking[0]:
			await physics_frame
			path.append(sausage.global_position)
	follow.call()
	for p: Vector2 in route.slice(1):
		await _walk_to(p)
	for id in range(scent.points.size()):
		trail.append(scent.at(scent.first_id + id))
	var lost_at := await _until(func(): return _lost_east(sausage), 12.0)
	var lost_x := sausage.global_position.x
	await _wait(_secs(4.0))
	walking[0] = false
	var furthest_east := -INF
	var off_trail := 0.0
	for p: Vector3 in path:
		if p.x < 66.0 and p.z < 0.0:
			continue
		furthest_east = maxf(furthest_east, p.x)
	# How far it strayed from his walk up to the corner and round it.
	for p: Vector3 in path:
		if p.x > 66.0 and p.x < 68.5 and p.z < 6.0:
			var best := INF
			for q: Vector3 in trail:
				best = minf(best, _v2(p - q).length())
			off_trail = maxf(off_trail, best)
	_check("the sausage dog's nose: it follows his trail round the corner without cutting it", off_trail < 0.4
		and lost_at >= 0.0, "%.2f m off his trail at most" % off_trail)
	var cut_ok := false
	for id in range(scent.first_id + 1, scent.head() + 1):
		if scent.has(id) and bool(scent.points[id - scent.first_id][3]):
			cut_ok = scent.after(id - 1) == -1 or not scent.has(id - 1)
	_check("he wades through the puddle: the trail there washed out, and started afresh past it", scent.wades
		== wades_before + 1 and cut_ok, "%d wade(s)" % (scent.wades - wades_before))
	_check("at the water it loses his trail, and stays on its near side, sniffing", lost_x < Scent.PUDDLE.x
		- Scent.PUDDLE_HALF.x - Scent.SPLASH + Dog.SNIFF_REACH and furthest_east < Scent.PUDDLE.x
		and sausage.doing == "sniff", "lost him at x %.2f, never past x %.2f" % [lost_x, furthest_east])
	_check("each point gone TRAIL_TIME (20 s) after it's laid", not scent.has(first_id) and scent.points.all(
		func(p: Array) -> bool: return scent.clock - float(p[2]) <= Scent.TRAIL_TIME + 0.001),
		"the oldest %.2f s old" % (scent.clock - float(scent.points[0][2])))

	# --- Caught: a snap, and he bolts ---
	await _stand(Vector2(66.0, 0.6), Vector2(70.0, 0.6))
	var snack: RigidBody3D = city.diner.food.add(MeshInstance3D.new(), player.model.mouth.global_position, 0.0, "snack")
	snack.add_to_group("grabbable")
	player._grab(snack)
	await _wait(_secs(0.5))
	var holding := player.held == snack
	_only(tiny)
	# The sausage dog hunting on, far off along the lane.
	sausage.put(Vector3(88.0, 0, 0.6), 0.0)
	sausage.hunt()
	tiny.put(Vector3(69.0, 0, 0.6), -PI / 2.0)
	var corners_before: int = dogs.corners
	tiny.hunt()
	var caught_in := await _until(func(): return dogs.corners > corners_before, 3.0)
	var caught_tick: int = dogs.events[-1][0] if not dogs.events.is_empty() else -1
	var leapt := await _until(func(): return player.is_hopping(), 0.1)
	var bark_from := tiny.global_position
	await _wait(2)
	var worn: Node3D = player.model.mouth.get_node_or_null("WornBeanie")
	var beanie := worn != null and worn.visible
	_check("caught: the tiny dog reaching him snaps and yaps at him (`bark`), and he leaps away at once, dropping what he "
		+ "held, keeping the beanie, his keys his", holding and caught_in >= 0.0 and leapt >= 0.0
		and dogs.cornered_by == tiny and tiny.state == Dog.State.BARK and tiny.anim.assigned_animation == "bark"
		and player.held == null and beanie and not player.keys_held and dogs.state == Dogs.State.HUNT,
		"caught %.2f s on, leaping %.3f s after, held %s, the dog %s in `%s`, beanie %s, keys held %s" % [caught_in,
		leapt, player.held, Dog.State.keys()[tiny.state], tiny.anim.assigned_animation, beanie, player.keys_held])
	var saus_hunts := true
	var pack_hunts := true
	while tiny.state == Dog.State.BARK and dogs.tick < caught_tick + _secs(3.0):
		await physics_frame
		saus_hunts = saus_hunts and sausage.state == Dog.State.HUNT
		pack_hunts = pack_hunts and dogs.state == Dogs.State.HUNT
	var barked := float(dogs.tick - caught_tick) / Engine.physics_ticks_per_second
	var stood := _v2(tiny.global_position - bark_from).length()
	var after_him := await _until(func(): return tiny.doing in ["chase", "seek"], 0.5)
	_check("it stands barking at him SNAP_BARK (%.1f s), his head start, then it's after him again; the sausage dog hunts "
		% Dog.SNAP_BARK + "on, and nobody goes home", absf(barked - Dog.SNAP_BARK) < 0.05 and stood < 0.1
		and after_him >= 0.0 and saus_hunts and pack_hunts and dogs.corners == corners_before + 1,
		"barked %.2f s, moved %.2f m, then %s" % [barked, stood, tiny.doing])

	# --- Their patch ---
	var ins := [Vector2(56.0, -1.0), Vector2(75.0, -8.0), Vector2(61.5, 9.0), Vector2(93.0, -1.0)]
	var outs := [Vector2(40.0, 8.0), Vector2(45.0, -6.0), Vector2(49.0, -1.0), Vector2(52.5, 8.0), Vector2(92.0, 8.0),
		Vector2(70.0, 18.0)]
	_check("their patch: the houses' lane to the east wall, the yards and the park; not the car park, the diner's yard, "
		+ "the lane past the houses' west end or the grass round the park", ins.all(_on_patch)
		and not outs.any(_on_patch), "in %s, out %s" % [ins, outs])
	# Both after him in the lane: he steps off their patch at its west end, and back on.
	await _stand(Vector2(52.5, -1.0), Vector2(40.0, -1.0))
	_only(tiny)
	tiny.put(Vector3(57.5, 0, -1.0), -PI / 2.0)
	sausage.put(Vector3(59.0, 0, -1.0), -PI / 2.0)
	dogs.tell(player.global_position)
	tiny.hunt()
	sausage.hunt()
	await _wait(3)
	_move(Vector2(-1, 0))
	var off_in := await _until(func(): return dogs.state == Dogs.State.EDGE, 2.0)
	var off_x := player.global_position.x
	_move(Vector2.ZERO)
	await _wait(_secs(0.3))
	_move(Vector2(1, 0))
	var back_in := await _until(func(): return dogs.state == Dogs.State.HUNT, 2.0)
	_move(Vector2.ZERO)
	_check("off their patch, the pack's at its edge; back on, they're after him again", off_in >= 0.0
		and off_x < 50.5 and back_in >= 0.0 and dogs.events.any(func(e: Array) -> bool: return e[1] == "back on their patch")
		and tiny.state != Dog.State.EDGE and sausage.state != Dog.State.EDGE,
		"off at x %.2f, back %.2f s later" % [off_x, back_in + 0.3])
	# Off it for good: west along the lane to the diner's end.
	await _stand(Vector2(52.5, -1.0), Vector2(40.0, -1.0))
	_only(tiny)
	tiny.put(Vector3(57.5, 0, -1.0), -PI / 2.0)
	sausage.put(Vector3(59.0, 0, -1.0), -PI / 2.0)
	dogs.tell(player.global_position)
	tiny.hunt()
	sausage.hunt()
	await _wait(3)
	var edge_from: int = dogs.tick
	var furthest := {"tiny": INF, "sausage": INF}
	var edge_barked := {"tiny": 0.0, "sausage": 0.0}
	var yaps_from: int = folk.heard_log.size()
	_event("run", true)
	_move(Vector2(-1, 0))
	var t_off := 0.0
	var asleep := -1.0
	while t_off < 45.0:
		await physics_frame
		t_off += 1.0 / Engine.physics_ticks_per_second
		if player.global_position.x < 44.0:
			_move(Vector2.ZERO)
			_event("run", false)
		for dog: Dog in dogs.dogs:
			furthest[dog.kind] = minf(furthest[dog.kind], dog.global_position.x)
			if dog.state == Dog.State.EDGE and dog.anim.assigned_animation == "bark":
				edge_barked[dog.kind] += 1.0 / Engine.physics_ticks_per_second
		if dogs.state == Dogs.State.ASLEEP:
			asleep = t_off
			break
	_move(Vector2.ZERO)
	_event("run", false)
	var edge_yaps := _heard_since(yaps_from, 10.0)
	# A tick or two for the last one down to be in its clip for it.
	await _wait(3)
	_check("off for good, neither goes past their patch's edge, and each barks after him there EDGE_BARK (%.0f s), "
		% Dogs.EDGE_BARK + "heard 10 m", furthest.tiny > 50.5 and furthest.sausage > 50.5
		and absf(edge_barked.tiny - Dogs.EDGE_BARK) < 0.1 and absf(edge_barked.sausage - Dogs.EDGE_BARK) < 0.1 and edge_yaps >= 4,
		"furthest west x %.2f and %.2f, barked %.2f and %.2f s, %d barks" % [furthest.tiny, furthest.sausage,
		edge_barked.tiny, edge_barked.sausage, edge_yaps])
	var lying := dogs.dogs.all(_lying)
	_check("then each goes home to its own yard and lies down where it lay, and they're asleep again", asleep >= 0.0
		and lying and dogs.events.any(func(e: Array) -> bool: return e[1] == "asleep again"),
		"asleep %.1f s after he left; %s" % [asleep, dogs.dogs.map(_where)])
	await _stand(Vector2(73.0, -2.4), Vector2(73.0, 2.0))
	await _tap("chitter")
	var rewoke := await _until(func(): return dogs.state == Dogs.State.HUNT, 1.0)
	_check("asleep again, his laugh by lot 3 wakes them", rewoke >= 0.0, "woken %.3f s on" % rewoke)
	var since := dogs.events.filter(func(e: Array) -> bool: return e[0] >= edge_from)
	print("  at the edge: %s" % [since.map(func(e: Array) -> String: return "%s at +%d" % [e[1], e[0] - edge_from])])

	# --- Out of reach: up the oak ---
	await _stand(Vector2(61.5, 8.4), Vector2(61.5, 7.3))
	_only(tiny)
	tiny.put(Vector3(61.5, 0, 11.0), PI)
	sausage.put(Vector3(58.0, 0, 11.5), PI / 2.0)
	sausage.hunt()
	tiny.hunt()
	corners_before = dogs.corners
	_move(Vector2(0, -1))
	await _until(func(): return player.climbing, 2.0)
	_move(Vector2.ZERO)
	await _wait(_secs(1.5))
	var tiny_bays := await _until(func(): return tiny.doing == "bay" and tiny.anim.assigned_animation == "bark_up", 6.0)
	var oak := Vector3(Town.OAK.x, 0, Town.OAK.y)
	var tree: Dictionary = dogs.tree_near(oak, 0.1)
	var tiny_off := _v2(tiny.global_position - oak).length() - tiny.stand_off(tree)
	var saus_bays := await _until(func(): return sausage.doing == "bay" and sausage.anim.assigned_animation == "bark_up",
		10.0)
	var saus_off := _v2(sausage.global_position - oak).length() - sausage.stand_off(tree)
	_check("up the oak, out of reach: the tiny dog barks up its trunk (`bark_up`), its front paws on the bark",
		tiny_bays >= 0.0 and absf(tiny_off) < 0.07, "%.3f m off where they'd be on it" % tiny_off)
	_check("the sausage dog comes to the bay and barks up it too; neither corners him", saus_bays >= 0.0
		and absf(saus_off) < 0.07 and dogs.corners == corners_before, "%.3f m off where its paws would be on it" % saus_off)

	print("The pack's decisions: %s" % [dogs.events.map(func(e: Array) -> String: return "%s at %d" % [e[1],
		e[0] - tick0])])
	_finish()


func _on_patch(p: Vector2) -> bool:
	return Dogs.in_patch(Vector3(p.x, 0.0, p.y))


## Lying down where it lay before it was loose, in its clip for it.
func _lying(d: Dog) -> bool:
	return d.state == Dog.State.REST and _v2(d.global_position - Dogs.RESTS[d.kind][0]).length() < 0.3 \
		and d.anim.assigned_animation == Dogs.RESTS[d.kind][2]


func _where(d: Dog) -> String:
	return "%s at %s, %s" % [d.kind, _v2(d.global_position).snapped(Vector2(0.01, 0.01)), d.anim.assigned_animation]


func _resting(d: Dog) -> bool:
	return d.state == Dog.State.REST and _v2(d.global_position - Dogs.RESTS[d.kind][0]).length() < 0.01


func _one_step(g: float) -> bool:
	return g >= Scent.STEP - 0.001 and g < Scent.STEP + 0.12


func _lost_east(d: Dog) -> bool:
	return d.follow_id < 0 and d.doing == "sniff" and d.global_position.x > 66.0


func _finish() -> void:
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

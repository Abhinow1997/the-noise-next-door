extends SceneTree
## Level 2's photos and posters (CHANGE-BRIEF.md, revised 19 Dec 2026: "what phase 3 of the city builds, its last piece,
## photos and posters"), through the real game from F1's city start, with real input (the keys as input events), the
## traffic, the arrival and (since 19 Dec 2026) the dogs held off. It checks:
##   - the town's lampposts: town.gd's streetlight and the canvas's four others, each new post solid on layer 1, the
##     walkways round them, walking into one he's stopped; the beanie photo loaded; no photos, no posters;
##   - eating, the customer sees him: a photo, hers, and her phone's flash; the cook out after him snaps none;
##   - lot 2's lit window snaps him: with hers, two photos and no poster; its second, the third photo, puts a poster on
##     the lamppost nearest where it was snapped, on its face toward the camera, the beanie photo on it, popping up over
##     POP;
##   - three more there: a second poster on the same post, the next slot down;
##   - three from lot 4's window: a poster on the lamppost nearest lot 4;
##   - nothing in it solid but the posts.
## Run it from the project folder:
##   bash scripts/run-test.sh test_fame.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 19 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const HouseWindows := preload("res://scripts/house_windows.gd")
const TownFame := preload("res://scripts/town_fame.gd")
const Customer := preload("res://scripts/customer.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const Town := preload("res://scripts/town.gd")
const Dogs := preload("res://scripts/dogs.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## In front of her at table B, as the pie's test stands him (test_pie.gd IN_FRONT).
const IN_FRONT := Vector2(32.6, -11.6)
## Lot 2's yard: where his laugh lights it out of its windows' reach, in front of its west window, and out of its sight.
const LOT2_LAUGH := Vector2(65.5, -6.0)
const LOT2_IN := Vector2(63.2, -8.6)
const LOT2_OUT := Vector2(61.0, -5.8)
## Lot 4's, the same.
const LOT4_LAUGH := Vector2(85.5, -6.0)
const LOT4_IN := Vector2(83.2, -8.6)
const LOT4_OUT := Vector2(81.2, -5.8)

var level: Node
var city: Node3D
var player: Player
var folk: Node
var fame: TownFame
var win: HouseWindows
var customer: Customer
var cook: Node
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's photos and posters: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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


func _load() -> void:
	Highway.held_off = true
	# Since 19 Dec 2026 any noise wakes the dogs ("task 7, two dogs shut in the yards"), and their barks light the houses
	# and stir up the photos. Held off, as the traffic is.
	Dogs.held_off = true
	CityArrival.held_off = true
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	folk = level.get("town_folk")
	fame = city.get("town_fame")
	win = level.get("house_windows")
	customer = level.get("customer")
	cook = level.get("cook")
	process_frame.connect(_watch_pop)


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _press_strength(action: String, strength: float) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	ev.strength = strength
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


func _stand(at: Vector2, toward: Vector2) -> void:
	await _until(func(): return not player.is_hopping(), 3.0)
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(5)


func _walk_to(to: Vector2, most := 6.0) -> bool:
	for i in _secs(most):
		var d := to - _v2(player.global_position)
		if d.length() < 0.2:
			break
		if i % 4 == 0:
			_move(d.normalized())
		await physics_frame
	_move(Vector2.ZERO)
	await _wait(3)
	return _v2(player.global_position).distance_to(to) < 0.3


func _until(done: Callable, most: float) -> float:
	for i in _secs(most):
		if done.call():
			return float(i) / Engine.physics_ticks_per_second
		await physics_frame
	return -1.0


## Lights house `house` with his laugh from `laugh`, and waits till someone's at its windows.
func _light(house: int, laugh: Vector2) -> bool:
	await _stand(laugh, Vector2(laugh.x, Town.HOUSE_Z.y))
	await _tap("chitter")
	return await _until(func(): return win.watching(house), 3.0) >= 0.0


## One photo from house `house`'s window: out of its sight to `out`, then back into it at `inside` once PHOTO_GAP has
## passed since its last; whether the town counted one more.
func _window_photo(house: int, inside: Vector2, out: Vector2) -> bool:
	await _walk_to(out)
	await _until(func(): return not win.sees(house), 2.0)
	var last: float = fame._last_snap.get("house %d" % (house + 1), -INF)
	await _until(func(): return fame.clock > last + TownFame.PHOTO_GAP + 0.1, 4.0)
	var before := fame.photos.size()
	await _walk_to(inside)
	return await _until(func(): return fame.photos.size() > before, 1.5) >= 0.0


func _run() -> void:
	await _load()
	if fame == null or win == null or customer == null:
		_check("the city builds the town's fame, the windows and the customer", false, [fame, win, customer])
		_finish()
		return

	# --- The lampposts ---
	var posts_ok: bool = fame.post_at.size() == 5 and fame.post_at[0] == Town.STREETLIGHT and fame.bodies[0] == null
	var where := ""
	for i in TownFame.POSTS.size():
		var body: StaticBody3D = fame.bodies[i + 1]
		var box := (body.get_child(0) as CollisionShape3D).shape as BoxShape3D
		posts_ok = posts_ok and _v2(body.global_position).distance_to(TownFame.POSTS[i][0]) < 0.001 \
			and body.collision_layer == 1 and box.size.is_equal_approx(Vector3(0.14, TownFame.POST_HIGH, 0.14))
		where += "%s " % _v2(body.global_position)
	var picture: Texture2D = fame._picture
	_check("the town's lampposts: town.gd's streetlight and the canvas's four others, each post solid on layer 1; the "
		+ "beanie photo loaded; no photos, no posters", posts_ok and picture != null and picture.get_width() == 480
		and picture.get_height() == 600 and fame.photos.is_empty() and fame.posters.is_empty(), where)
	var map: RID = city.get_world_3d().navigation_map
	var nearest := INF
	for i in range(1, fame.post_at.size()):
		var p := Vector3(fame.post_at[i].x, 0.0, fame.post_at[i].y)
		nearest = minf(nearest, _v2(NavigationServer3D.map_get_closest_point(map, p)).distance_to(fame.post_at[i]))
	_check("the town's walkways go round the posts", nearest > TownFame.POST_HALF + 0.1,
		"the walkways' nearest to a post's middle %.2f m" % nearest)
	var post3: Vector2 = fame.post_at[3]
	await _stand(post3 + Vector2(0.0, 1.0), post3)
	await _walk_to(post3 + Vector2(0.0, -1.0), 2.0)
	var stopped_at := _v2(player.global_position)
	_check("walking into a lamppost, he's stopped at it", stopped_at.y > post3.y + TownFame.POST_HALF,
		"stopped at %s" % stopped_at)

	# --- The customer's photo; the cook's none ---
	await _stand(Vector2(58.0, -1.0), Vector2(59.0, -1.0))
	var eat_start := func() -> bool:
		return customer.doing == Customer.Doing.EAT and customer.doing_t < 0.05 and cook.inside \
			and cook.state == TownPerson.State.JOB
	await _until(eat_start, 60.0)
	await _stand(IN_FRONT, IN_FRONT + Vector2(1, 0))
	var snapped := await _until(func(): return fame.photos.size() > 0, 1.0)
	var flash_at: float = fame._flash.global_position.distance_to(customer.phone.global_position)
	await _wait(1)
	_check("eating, she sees him: a photo, hers, and her phone's flash", snapped >= 0.0 and fame.photos.size() == 1
		and fame.photos[0][1] == "the customer" and fame._flash.visible and flash_at < 0.2,
		"%s, the flash %.2f m from her phone" % [fame.photos, flash_at])
	var out_after := await _until(func(): return not cook.inside and cook.state == TownPerson.State.CHASE, 3.0)
	var caught := await _until(func(): return cook.catches > 0, 6.0)
	await _wait(_secs(1.0))
	_check("the cook out after him, catching him, snaps none", out_after >= 0.0 and caught >= 0.0
		and fame.photos.size() == 1, "photos %s" % fame.photos.map(func(p): return p[1]))

	# --- Lot 2's window: two photos, with hers three, a poster ---
	var lit := await _light(1, LOT2_LAUGH)
	var before := fame.photos.size()
	await _walk_to(LOT2_IN)
	var first := await _until(func(): return fame.photos.size() > before, 1.5) >= 0.0
	var none_at_two: bool = fame.posters.is_empty()
	var third := await _window_photo(1, LOT2_IN, LOT2_OUT)
	var poster: Node3D = fame.posters[0][3] if fame.posters.size() > 0 else null
	await _until(func(): return _pop.size() > 0 and _pop[0][1] >= 0.0, TownFame.POP + 0.5)
	var scale_then: float = _pop[0][0] if _pop.size() > 0 else -1.0
	var popped: float = _pop[0][1] if _pop.size() > 0 else -1.0
	var near3 := _nearest(fame.photos[-1][2])
	var faces := poster != null and poster.global_basis.z.normalized().dot(Vector3.BACK) > 0.99
	var shows := false
	if poster:
		var mat := (poster.get_node("Picture") as MeshInstance3D).material_override as StandardMaterial3D
		shows = mat.albedo_texture == picture
	_check("lot 2's lit window snaps him: with hers, two photos, and no poster", lit and first and none_at_two,
		fame.photos.map(func(p): return p[1]))
	_check("its second, the third photo: a poster on the lamppost nearest where the third was snapped, at %.2f m, on its face toward the "
		% TownFame.SLOTS[0] + "camera, the beanie photo on it", third and fame.posters.size() == 1
		and fame.photos.size() == 3 and fame.photos[2][1] == "house 2"
		and fame.posters[0][1] == near3 and fame.posters[0][2] == 0 and faces and shows and poster != null
		and absf(poster.global_position.y - TownFame.SLOTS[0]) < 0.001
		and absf(poster.global_position.z - (fame.post_at[near3].y + TownFame.POST_HALF + TownFame.ON_POST)) < 0.001,
		"post %d (the nearest, %d), slot %d" % [fame.posters[0][1] if poster else -1, near3,
		fame.posters[0][2] if poster else -1])
	_check("it pops up, from a fifth of its size, within %.2f s" % TownFame.POP, scale_then < 0.5 and popped >= 0.0
		and popped <= TownFame.POP + 2.0 / Engine.physics_ticks_per_second + 0.001,
		"at %.2f of its size as it went up, full size %.3f s on" % [scale_then, popped])

	# --- Three more there: the next slot down ---
	var more := 0
	for k in 3:
		if await _window_photo(1, LOT2_IN, LOT2_OUT):
			more += 1
	await _wait(1)
	_check("three more there: a second poster on the same post, the next slot down, at %.2f m" % TownFame.SLOTS[1],
		more == 3 and fame.photos.size() == 6 and fame.posters.size() == 2 and fame.posters[1][1] == fame.posters[0][1]
		and fame.posters[1][2] == 1 and absf((fame.posters[1][3] as Node3D).global_position.y - TownFame.SLOTS[1]) < 0.001,
		"%d photos, posters %s" % [fame.photos.size(), fame.posters.map(func(p): return [p[1], p[2]])])

	# --- Lot 4's window: a poster on the post nearest lot 4 ---
	lit = await _light(3, LOT4_LAUGH)
	before = fame.photos.size()
	await _walk_to(LOT4_IN)
	var got := 1 if await _until(func(): return fame.photos.size() > before, 1.5) >= 0.0 else 0
	for k in 2:
		if await _window_photo(3, LOT4_IN, LOT4_OUT):
			got += 1
	await _wait(1)
	var near4 := _nearest(fame.photos[-1][2])
	_check("three from lot 4's window: a poster on the lamppost nearest lot 4", lit and got == 3
		and fame.posters.size() == 3 and fame.posters[2][1] == near4 and near4 != fame.posters[0][1]
		and fame.posters[2][2] == 0, "post %d (the nearest, %d)" % [fame.posters[2][1] if fame.posters.size() > 2
		else -1, near4])

	# --- Nothing solid but the posts ---
	var solid := fame.find_children("*", "CollisionObject3D", true, false)
	_check("nothing in it is solid but the four posts", solid.size() == 4 and solid.all(func(b): return b in fame.bodies),
		"%d bodies" % solid.size())
	_finish()


## Each poster as it goes up: [its size the first frame it's drawn, how long it had been up when it reached full size],
## watched every frame before the posters are drawn.
var _pop: Array = []


func _watch_pop() -> void:
	if fame == null:
		return
	while _pop.size() < fame.posters.size():
		_pop.append([(fame.posters[_pop.size()][3] as Node3D).scale.x, -1.0])
	for i in _pop.size():
		var n: Node3D = fame.posters[i][3]
		if _pop[i][1] < 0.0 and n.scale.is_equal_approx(Vector3.ONE):
			_pop[i][1] = float(n.get_meta("age", 0.0))


## The lamppost nearest `at` (its index in fame.post_at), as the posters are put up: every post has room here.
func _nearest(at: Vector3) -> int:
	var best := -1
	var best_d := INF
	for i in fame.post_at.size():
		var d: float = fame.post_at[i].distance_to(Vector2(at.x, at.z))
		if d < best_d:
			best_d = d
			best = i
	return best


func _finish() -> void:
	for action: String in MOVES + ["grab", "sneak", "run"]:
		_event(action, false)
	Highway.held_off = false
	CityArrival.held_off = false
	print("fame: %d of %d checks passed" % [_checks - _failed, _checks])
	quit(1 if _failed > 0 else 0)

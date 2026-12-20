extends SceneTree
## Level 2's car park, "Take a shopping cart for a joyride" (CHANGE-BRIEF.md, revised 20 Dec 2026: "what the city builds,
## the car park's shopping cart"): the real game from F1's city start, with real input, the traffic, the arrival and the
## dogs held off. It checks:
##   - the car park: four cars parked nose north in its bays, solid on layer 1; the trolley bay at its east end, its rails
##     and nested carts solid; the stray cart at its start, on the props' layer; the town's walkways round the cars and the
##     bay;
##   - walking into the cart, he's stopped, and it stays put;
##   - its E at its back, the one shown; none from its side;
##   - E held at its back: he takes hold, up on his hind legs (since piece 2, his `cart_push`), at its end; pushing the
##     keys' way, it gathers speed
##     at PUSH_ACCEL, no faster than PUSH_TOP, and he stays at its end; his hind legs run as fast as it goes (`cart_push`
##     played at its speed over the clip's own), his front paws on its end wall; E let go of, he lets go, and it rolls on empty,
##     slowing at ROLL_DRAG, and stops;
##   - pushed into a parked car, it stops dead, and the car's alarm goes off: its indicators flashing, a noise heard
##     ALARM_HEARD round, sharp, every ALARM_EVERY, for ALARM_TIME, then quiet;
##   - F pushing it: he hops into it and rides it, on its seat every tick, it rolling on, slowing at ROLL_DRAG; in his
##     `ride`, his front paws on its front rim; the keys
##     steer it, no faster than STEER_RATE; ridden into a parked car, it bounces back off it keeping BOUNCE_KEEP of its
##     speed, the alarm going off, him still in it; F riding it: he hops out to its side, and it rolls on empty;
##   - rolled empty into the trolley bay, it only bumps the nested carts: no task;
##   - ridden into them: the task ticked on that tick, with its chime; a clang heard CLANG_HEARD round, sharp; the cart
##     nested with the others for good, its E gone; him flung out over the end rail, curled up, onto his feet past it,
##     the beanie on his head; the task once.
## Written by Claude Code on 20 Dec 2026.

const Player := preload("res://scripts/player.gd")
const ShoppingCart := preload("res://scripts/shopping_cart.gd")
const CarPark := preload("res://scripts/car_park.gd")
const Interactable := preload("res://scripts/interactable.gd")
const Highway := preload("res://scripts/highway.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const Dogs := preload("res://scripts/dogs.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Town := preload("res://scripts/town.gd")
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## Where the cart's set for the alarm and the bounce: south of the parked car at x 44.5, facing it (north).
const BY_CAR := Vector3(44.5, 0.0, 10.4)
const BY_CAR_RIDE := Vector3(44.5, 0.0, 12.2)
## Where it's set to roll in empty: west of the trolley bay, facing east.
const BY_BAY := Vector3(46.0, 0.0, 10.6)
## His `cart_push`'s own pace (design/character/raccoon_v2/anim.py CART_RUN, its report in anim_cart.py): its hind paws'
## stride in the model's units, the share of the cycle a paw's down, the cycle (s), and the fastest it's played.
const CART_PUSH_PACE := [0.36, 0.5, 0.5, 3.0]


## Something that hears, as one of the town's people does (town_folk.gd `noise` calls `hear()`).
class Ear extends Node3D:
	var heard := 0
	var sharp := 0
	var log: Array = []

	func hear(at: Vector3, is_sharp: bool) -> void:
		heard += 1
		if is_sharp:
			sharp += 1
		log.append([at, is_sharp])

	## How many it's heard from `at` (within 0.1 m), and how many of them sharp.
	func from(at: Vector3) -> Vector2i:
		var out := Vector2i.ZERO
		for e: Array in log:
			if (e[0] as Vector3).distance_to(at) < 0.1:
				out.x += 1
				if e[1]:
					out.y += 1
		return out


var level: Node
var city: Node3D
var player: Player
var park: CarPark
var cart: ShoppingCart
var folk: Node
var tasks
var _checks := 0
var _failed := 0
## The physics tick, counted, and each task ticked [id, on which tick].
var _tick := 0
var _ticks_log: Array = []


func _initialize() -> void:
	print("Level 2's car park, the shopping cart: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _wait(ticks: int) -> void:
	for i in ticks:
		# Counted before the frame, so what happens in it (a task's tick) and what's seen after it share its number.
		_tick += 1
		await physics_frame


func _secs(s: float) -> int:
	return int(round(s * Engine.physics_ticks_per_second))


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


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
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(3)


## The key prompts' nearest job (camp_input.gd), or null.
func _nearest() -> Interactable:
	var input := level.get_children().filter(func(n): return n.has_method("_nearest"))
	return input[0].call("_nearest") if not input.is_empty() else null


## The cart set at `at`, its front facing `front` (level), and him behind it facing it, E not held.
func _set_cart(at: Vector3, front: Vector2) -> void:
	_event("grab", false)
	_move(Vector2.ZERO)
	await _wait(2)
	cart.put(Transform3D(Basis(Vector3.UP, atan2(-front.x, -front.y)), at))
	await _wait(1)
	# Where walking into its back stops him (0.76 to 0.79 m from its middle), clear of it.
	var back := _v2(cart.push_spot(-1))
	await _stand(back - front.normalized() * 0.22, _v2(at))


## E held at the cart's back: he takes hold of it, and steps in.
func _take_hold() -> void:
	_event("grab", true)
	await _wait(_secs(0.35))


## His front paws' wrists (his hand bones' heads), in the cart's own space: x across it, y up, z along it (its front -z).
func _paws_on_cart() -> Array[Vector3]:
	var skeleton: Skeleton3D = player.model.get("_skeleton")
	var out: Array[Vector3] = []
	for bone: String in ["hand.L", "hand.R"]:
		var i := skeleton.find_bone(bone)
		var at := skeleton.global_transform * skeleton.get_bone_global_pose(i).origin
		out.append(cart.global_transform.affine_inverse() * at)
	return out


## The way it rolls, as an angle on the ground (rad), or NAN standing.
func _heading() -> float:
	return atan2(-cart.vel.x, -cart.vel.z) if cart.speed() > 0.01 else NAN


func _run() -> void:
	Highway.held_off = true
	CityArrival.held_off = true
	Dogs.held_off = true
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	folk = level.get("town_folk")
	tasks = level.get("tasks")
	park = city.get("car_park") if city else null
	cart = park.cart if park else null
	if park == null or cart == null or player == null or folk == null:
		_check("Level 2 builds the car park, its cart, and the town", false, "%s %s %s" % [park, cart, folk])
		_finish()
		return
	if tasks:
		tasks.reveal()

	# --- The car park ---
	var cars_ok := park.cars.size() == 4
	var where := ""
	for i in park.cars.size():
		var c: Dictionary = park.cars[i]
		var body: StaticBody3D = c.body
		var want: Vector3 = CarPark.PARKED[i][0]
		cars_ok = cars_ok and body.collision_layer == 1 and body.global_position.distance_to(want) < 0.01 \
			and absf(wrapf(c.car.rotation.y - PI, -PI, PI)) < 0.01 and Town.CAR_PARK.has_point(_v2(want))
		where += "(%.1f, %.1f) " % [want.x, want.z]
	var bay_ok := park.stop != null and park.stop.collision_layer == 1 \
		and park.find_child("TrolleyBayRails", false, false) != null
	_check("the car park: four cars parked nose north in its bays, solid on layer 1; the trolley bay at its east end, "
		+ "its rails and nested carts solid; the cart at its start, on the props' layer", cars_ok and bay_ok
		and cart.global_position.distance_to(CarPark.CART_AT) < 0.01 and cart.collision_layer == Player.PROP_LAYER,
		"cars at %s; cart at %s, layer %d" % [where, cart.global_position, cart.collision_layer])
	var map: RID = city.get_world_3d().navigation_map
	var nearest_car := INF
	for c: Dictionary in park.cars:
		var p: Vector3 = c.body.global_position
		nearest_car = minf(nearest_car, _v2(NavigationServer3D.map_get_closest_point(map, p)).distance_to(_v2(p)))
	var stop_mid := Vector3(50.6, 0.0, CarPark.BAY_AT.z)
	var nearest_bay := _v2(NavigationServer3D.map_get_closest_point(map, stop_mid)).distance_to(_v2(stop_mid))
	_check("the town's walkways go round the parked cars and the trolley bay", nearest_car > 0.85 and nearest_bay > 0.6,
		"nearest to a car's middle %.2f m, to the nested carts' %.2f m" % [nearest_car, nearest_bay])

	# --- Solid, and its E ---
	var start := cart.global_position
	await _stand(Vector2(start.x - 2.2, start.z + 0.3), _v2(start))
	_move(Vector2(1.0, 0.0))
	await _wait(_secs(1.5))
	_move(Vector2.ZERO)
	await _wait(2)
	var gap := _v2(player.global_position).distance_to(_v2(start))
	_check("walking into the cart, he's stopped, and it stays put", gap > 0.55
		and cart.global_position.distance_to(start) < 0.02, "his middle %.2f m from its middle; it moved %.3f m"
		% [gap, cart.global_position.distance_to(start)])
	await _set_cart(CarPark.CART_AT, Vector2(1.0, 0.0))
	var at_back := _nearest()
	await _stand(_v2(CarPark.CART_AT) + Vector2(0.0, -1.2), _v2(CarPark.CART_AT))
	var at_side := _nearest()
	_check("its E at its back, the one shown; none from its side", at_back == cart.spots[0]
		and not cart.spots.has(at_side), "%s; from its side %s" % [at_back, at_side])

	# --- Pushing ---
	await _set_cart(CarPark.CART_AT, Vector2(1.0, 0.0))
	await _take_hold()
	var spot_gap := _v2(player.global_position).distance_to(_v2(cart.push_spot(-1)))
	var anim: AnimationPlayer = player.model.get("_anim")
	await _wait(2)
	var clip: String = String(anim.assigned_animation) if anim else "?"
	_check("E held at its back: he takes hold, up on his hind legs (cart_push), at its end", player.cart == cart
		and not player.riding and player.model.cart_pushing and clip == "cart_push" and spot_gap < 0.1,
		"holding %s, clip %s, %.3f m from where he pushes it" % [player.cart != null, clip, spot_gap])
	_move(Vector2(1.0, 0.0))
	await _wait(_secs(1.0))
	var after_1 := cart.speed()
	var off_way := absf(wrapf(_heading() - atan2(-1.0, 0.0), -PI, PI))
	var behind := 0.0
	var top := 0.0
	for i in _secs(2.0):
		await _wait(1)
		top = maxf(top, cart.speed())
		behind = maxf(behind, _v2(player.global_position).distance_to(_v2(cart.push_spot(-1))))
	_check("pushing the keys' way (east), it gathers speed at PUSH_ACCEL, no faster than PUSH_TOP, and he stays at its "
		+ "end", absf(after_1 - ShoppingCart.PUSH_ACCEL * 1.0) < 0.15 and top <= ShoppingCart.PUSH_TOP + 0.001
		and top > ShoppingCart.PUSH_TOP - 0.3 and off_way < deg_to_rad(5.0) and behind < 0.12,
		"%.2f m/s after 1 s, %.2f at most, %.1f deg off the keys, at most %.3f m off his place" % [after_1, top,
		rad_to_deg(off_way), behind])
	var natural: float = CART_PUSH_PACE[0] * float(player.size) / (CART_PUSH_PACE[1] * CART_PUSH_PACE[2])
	var want_rate: float = minf(cart.speed() / natural, CART_PUSH_PACE[3])
	var paws := _paws_on_cart()
	_check("pushing, his hind legs run as fast as it goes (cart_push at its speed over the clip's own), his front paws on "
		+ "its end wall", String(anim.assigned_animation) == "cart_push" and absf(anim.speed_scale - want_rate) < 0.05
		and absf(paws[0].z - ShoppingCart.BASKET_LONG / 2.0) < 0.06 and absf(paws[1].z - ShoppingCart.BASKET_LONG / 2.0)
		< 0.06 and paws[0].y > ShoppingCart.BASKET_FLOOR and paws[0].y < ShoppingCart.BASKET_RIM
		and absf(paws[0].x) < ShoppingCart.BASKET_WIDE.x / 2.0 and absf(paws[1].x) < ShoppingCart.BASKET_WIDE.x / 2.0,
		"clip %s at %.2fx (%.2fx for %.2f m/s); wrists at %s and %s from its middle (the wall at z %.2f)"
		% [anim.assigned_animation, anim.speed_scale, want_rate, cart.speed(), paws[0], paws[1],
		ShoppingCart.BASKET_LONG / 2.0])
	_event("grab", false)
	# At 30 fps a key reaches the game a tick or two late now and then (CLAUDE.md), so it's read from when he's let go.
	var waited := 0
	while player.cart != null and waited < 10:
		await _wait(1)
		waited += 1
	await _wait(2)
	var let_go := player.cart == null
	var v0 := cart.speed()
	await _wait(_secs(0.5))
	var drag := (v0 - cart.speed()) / 0.5
	var stopped_in := 0.0
	while cart.speed() > 0.0 and stopped_in < 12.0:
		await _wait(1)
		stopped_in += 1.0 / Engine.physics_ticks_per_second
	_check("E let go of: he lets go, and it rolls on empty, slowing at ROLL_DRAG, and stops", let_go
		and cart.state == ShoppingCart.FREE and absf(drag - ShoppingCart.ROLL_DRAG) < 0.05 and stopped_in < 12.0,
		"slowing %.3f m/s each second; stopped %.1f s on" % [drag, stopped_in])
	_move(Vector2.ZERO)

	# --- Pushed into a parked car: the alarm ---
	var near_ear := Ear.new()
	var far_ear := Ear.new()
	root.add_child(near_ear)
	root.add_child(far_ear)
	var car_mid: Vector3 = park.cars[2].body.global_position + Vector3.UP * 0.8
	near_ear.global_position = car_mid + Vector3(0.0, 0.0, CarPark.ALARM_HEARD - 0.5)
	far_ear.global_position = car_mid + Vector3(0.0, 0.0, CarPark.ALARM_HEARD + 0.5)
	folk.people.append(near_ear)
	folk.people.append(far_ear)
	await _set_cart(BY_CAR, Vector2(0.0, -1.0))
	await _take_hold()
	var alarms0: int = park.alarms.size()
	_move(Vector2(0.0, -1.0))
	var t := 0
	while park.alarms.size() == alarms0 and t < _secs(4.0):
		await _wait(1)
		t += 1
	var dead := cart.speed()
	var which: int = park.alarms[-1][0] if park.alarms.size() > alarms0 else -1
	_move(Vector2.ZERO)
	_event("grab", false)
	var shown := 0
	var hidden := 0
	var from_car: Vector3 = park.cars[2].body.global_position + Vector3.UP * 0.8
	for i in _secs(CarPark.ALARM_TIME + 0.5):
		await _wait(1)
		if park.wailing(2):
			if park.cars[2].lamps.visible:
				shown += 1
			else:
				hidden += 1
	var noises: int = near_ear.from(from_car).x
	_check("pushed into a parked car, it stops dead, and the car's alarm goes off: its indicators flashing, a noise heard "
		+ "ALARM_HEARD round, sharp, every ALARM_EVERY, for ALARM_TIME, then quiet", which == 2 and dead < 0.01
		and shown > 0 and hidden > 0 and noises == int(CarPark.ALARM_TIME / CarPark.ALARM_EVERY)
		and near_ear.from(from_car).y == noises and far_ear.from(from_car).x == 0 and not park.wailing(2)
		and not park.cars[2].lamps.visible, "car %d, %.2f m/s after; flashing on %d ticks, off %d; %d noises heard %.1f m "
		% [which, dead, shown, hidden, noises, CarPark.ALARM_HEARD - 0.5] + "off, none %.1f m off"
		% (CarPark.ALARM_HEARD + 0.5))

	# --- Riding: hop in, the seat, its slowing, steering ---
	await _set_cart(CarPark.CART_AT, Vector2(1.0, 0.0))
	await _take_hold()
	_move(Vector2(1.0, 0.0))
	await _wait(_secs(2.0))
	_event("jump", true)
	await _wait(1)
	_event("jump", false)
	await _wait(_secs(Player.CART_IN_TIME + 0.05))
	_move(Vector2.ZERO)
	var on_seat := 0.0
	var v1 := cart.speed()
	for i in _secs(0.5):
		await _wait(1)
		on_seat = maxf(on_seat, player.global_position.distance_to(cart.seat().origin))
	var ride_drag := (v1 - cart.speed()) / 0.5
	_check("F pushing it: he hops into it and rides it, on its seat every tick, it rolling on, slowing at ROLL_DRAG",
		player.riding and player.cart == cart and cart.state == ShoppingCart.RIDDEN and on_seat < 0.01
		and absf(ride_drag - ShoppingCart.ROLL_DRAG) < 0.05, "riding %s, at most %.4f m off its seat, slowing %.3f m/s "
		% [player.riding, on_seat, ride_drag] + "each second")
	var rim := _paws_on_cart()
	_check("riding, in his ride, his front paws on its front rim", String(anim.assigned_animation) == "ride"
		and absf(rim[0].z + ShoppingCart.BASKET_LONG / 2.0) < 0.06 and absf(rim[1].z + ShoppingCart.BASKET_LONG / 2.0)
		< 0.06 and absf(rim[0].y - ShoppingCart.BASKET_RIM) < 0.06 and absf(rim[1].y - ShoppingCart.BASKET_RIM) < 0.06,
		"clip %s; wrists at %s and %s from its middle (the rim at z %.2f, %.2f up)" % [anim.assigned_animation, rim[0],
		rim[1], -ShoppingCart.BASKET_LONG / 2.0, ShoppingCart.BASKET_RIM])
	var turned := 0.0
	var h0 := _heading()
	var fastest := 0.0
	_move(Vector2(0.0, 1.0))
	for i in _secs(0.5):
		var before := _heading()
		await _wait(1)
		var rate := absf(wrapf(_heading() - before, -PI, PI)) * Engine.physics_ticks_per_second
		fastest = maxf(fastest, rate)
	turned = absf(wrapf(_heading() - h0, -PI, PI))
	_move(Vector2.ZERO)
	_check("riding, the keys steer it (south), no faster than STEER_RATE", turned > 0.2
		and fastest <= ShoppingCart.STEER_RATE + 0.01, "turned %.2f rad in 0.5 s, at most %.2f rad/s"
		% [turned, fastest])
	_event("jump", true)
	await _wait(1)
	_event("jump", false)
	await _wait(_secs(Player.CART_OUT_TIME + 0.1))
	var side := _v2(player.global_position).distance_to(_v2(cart.global_position))
	var rolling := cart.speed()
	_check("F riding it: he hops out to its side, on his feet, and it rolls on empty", not player.riding
		and player.cart == null and cart.state == ShoppingCart.FREE and rolling > 0.0 and side > 0.5
		and player.global_position.y < 0.1, "%.2f m from its middle, it at %.2f m/s" % [side, rolling])

	# --- Ridden into a parked car: it bounces, him still in it ---
	await _set_cart(BY_CAR_RIDE, Vector2(0.0, -1.0))
	await _take_hold()
	_move(Vector2(0.0, -1.0))
	await _wait(_secs(1.5))
	_event("jump", true)
	await _wait(1)
	_event("jump", false)
	_move(Vector2.ZERO)
	var alarms1: int = park.alarms.size()
	var last := cart.vel
	t = 0
	while park.alarms.size() == alarms1 and t < _secs(4.0):
		last = cart.vel
		await _wait(1)
		t += 1
	var hit_at := last.length()
	var back_off := cart.vel
	await _wait(1)
	_check("ridden into a parked car, it bounces back off it keeping BOUNCE_KEEP of its speed, the alarm going off, him "
		+ "still in it", park.alarms.size() > alarms1 and back_off.z > 0.0 and absf(back_off.length() - hit_at
		* ShoppingCart.BOUNCE_KEEP) < 0.1 and player.riding, "%.2f m/s into it, %.2f back off it; riding %s"
		% [hit_at, back_off.length(), player.riding])
	_event("jump", true)
	await _wait(1)
	_event("jump", false)
	await _wait(_secs(Player.CART_OUT_TIME + 0.1))

	# --- Rolled empty into the trolley bay: only a bump ---
	await _set_cart(BY_BAY, Vector2(1.0, 0.0))
	await _take_hold()
	_move(Vector2(1.0, 0.0))
	await _wait(_secs(1.3))
	_event("grab", false)
	_move(Vector2.ZERO)
	await _wait(_secs(4.0))
	var task_done := false
	for task: Dictionary in tasks.list:
		if task.id == "cart":
			task_done = task.done
	_check("rolled empty into the trolley bay, it only bumps the nested carts: no task, not nested", not park.crashed
		and not task_done and cart.state == ShoppingCart.FREE and cart.global_position.x < CarPark.NEST.x - 0.5,
		"crashed %s, task %s, the cart at x %.2f" % [park.crashed, task_done, cart.global_position.x])

	# --- The crash ---
	var clang_near := Ear.new()
	var clang_far := Ear.new()
	root.add_child(clang_near)
	root.add_child(clang_far)
	folk.people.erase(near_ear)
	folk.people.erase(far_ear)
	clang_near.global_position = CarPark.NEST + Vector3(0.0, 0.5, CarPark.CLANG_HEARD - 0.5)
	clang_far.global_position = CarPark.NEST + Vector3(0.0, 0.5, CarPark.CLANG_HEARD + 0.5)
	folk.people.append(clang_near)
	folk.people.append(clang_far)
	await _set_cart(CarPark.CART_AT, Vector2(1.0, 0.0))
	await _take_hold()
	_move(Vector2(1.0, 0.0))
	await _wait(_secs(3.0))
	_event("jump", true)
	await _wait(1)
	_event("jump", false)
	_move(Vector2.ZERO)
	var chimes0: int = level.sound_counts.get("SFX-TASK-DONE", 0)
	var crashed_at := -1
	var curled := false
	tasks.ticked.connect(_on_ticked)
	t = 0
	while t < _secs(10.0) and (crashed_at < 0 or _tick < crashed_at + _secs(Player.FLING_TIME + 0.3)):
		await _wait(1)
		t += 1
		if park.crashed and crashed_at < 0:
			crashed_at = _tick
		if crashed_at >= 0 and player.model.curled:
			curled = true
	await _wait(2)
	var ticked_at := -1
	for e: Array in _ticks_log:
		if e[0] == "cart":
			ticked_at = e[1]
	_check("ridden into the nested carts: the task ticked on that tick, with its chime", crashed_at > 0
		and ticked_at == crashed_at and level.sound_counts.get("SFX-TASK-DONE", 0) == chimes0 + 1,
		"crashed on tick %d, ticked on %d, %d chimes" % [crashed_at, ticked_at,
		level.sound_counts.get("SFX-TASK-DONE", 0) - chimes0])
	var clang_at := CarPark.NEST + Vector3.UP * 0.5
	_check("a clang heard CLANG_HEARD round, sharp", clang_near.from(clang_at) == Vector2i(1, 1)
		and clang_far.from(clang_at).x == 0, "%.1f m off: %s; %.1f m off: %s" % [CarPark.CLANG_HEARD - 0.5,
		clang_near.from(clang_at), CarPark.CLANG_HEARD + 0.5, clang_far.from(clang_at)])
	_check("the cart nested with the others for good, its E gone", cart.state == ShoppingCart.NESTED
		and cart.global_position.distance_to(CarPark.NEST) < 0.01 and not cart.spots[0].usable_by(player)
		and not cart.spots[1].usable_by(player), "at %s, state %d" % [cart.global_position, cart.state])
	var beanie := player.find_child("WornBeanie", true, false)
	_check("he's flung out over the end rail, curled up, onto his feet past it, the beanie on his head", curled
		and not player.knocked and not player.riding and player.cart == null
		and player.global_position.x > CarPark.BAY_AT.x + CarPark.BAY_SIZE.x / 2.0 + 0.2
		and player.global_position.y < 0.1 and (beanie == null or beanie.is_visible_in_tree()),
		"at %s, beanie %s" % [player.global_position, beanie != null])
	var dones := 0
	for task: Dictionary in tasks.list:
		if task.id == "cart" and task.done:
			dones += 1
	await _stand(_v2(cart.push_spot(-1)) + Vector2(-0.3, 0.0), _v2(cart.global_position))
	_check("once: the nested cart offers no E, and the task's done once", not cart.spots.has(_nearest()) and dones == 1,
		"nearest %s, %d done" % [_nearest(), dones])
	_finish()


func _on_ticked(id: String) -> void:
	_ticks_log.append([id, _tick])


func _finish() -> void:
	_event("grab", false)
	_move(Vector2.ZERO)
	print("Level 2's car park: %d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

extends SceneTree
## Level 2's light (CHANGE-BRIEF.md, revised 19 Dec 2026: "what phase 3 of the city builds, the light"), through the real
## game from F1's city start, with real input (the keys as input events), the traffic and the arrival held off. It checks:
##   - the five streetlights lit: a spotlight straight down from each lamp, sodium warm, its pool POOL round on the
##     ground, the lamp's face glowing; the town's pools (the five, the diner's back door, the four yards: lot 1's motion
##     light went with task 4 on 20 Dec 2026, CHANGE-BRIEF.md, "task 4 taken out, the bin left as a prop"); nothing in
##     it solid;
##   - where it's lit: inside each streetlight's pool and not just past it, the diner's back door's, the lane between
##     two lamps dark;
##   - lot 1's porch in front of the bin dark, with no motion light; a house's yard lit only while its windows are;
##   - how much further he's seen: half as far again standing in light, not sneaking in it, not in the dark; the town's
##     people's eyes (the cook's, the customer's) so; the windows' own sight not;
##   - the tiny dog: him standing 7.3 m ahead of it in the dark, not seen; in a streetlight's pool as far, seen.
## Run it from the project folder:
##   bash scripts/run-test.sh test_light.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 19 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const TownLight := preload("res://scripts/town_light.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const HouseWindows := preload("res://scripts/house_windows.gd")
const Dogs := preload("res://scripts/dogs.gd")
const Dog := preload("res://scripts/dog.gd")
const Town := preload("res://scripts/town.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## In the back lane between the second and third lamps, dark (the lamps at x 43.5 and 55.7).
const LANE_DARK := Vector2(49.6, -1.0)
## In lot 1's yard, in front of its bin, where its motion light's fan was till 20 Dec 2026, and away from it.
const IN_FAN := Vector2(57.1, -10.0)
const OFF_FAN := Vector2(53.0, -6.0)
## Lot 2's yard: where his laugh lights it (as test_windows.gd), and a spot in its yard's pool.
const LOT2_LAUGH := Vector2(65.5, -6.0)
const LOT2_YARD := Vector2(65.5, -9.5)
## The tiny dog's eyes: it faces west from each spot, him 7.3 m ahead of it, in the dark and then under the third lamp.
const DOG_DARK := Vector3(56.3, 0, 0.6)
const HIM_DARK := Vector2(49.0, 0.6)
const DOG_LIT := Vector3(63.0, 0, 0.6)
const HIM_LIT := Vector2(55.7, 0.6)
## Out of the way, waiting: east in the lane (test_dogs.gd's).
const PARKED := [Vector3(88.0, 0, 0.6), Vector3(90.0, 0, 0.6)]

var level: Node
var city: Node3D
var player: Player
var light: TownLight
var dogs: Dogs
var win: HouseWindows
var cook: TownPerson
var customer: TownPerson
var bin: Node
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's light: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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


static func _v3(p: Vector2) -> Vector3:
	return Vector3(p.x, 0.0, p.y)


func _load() -> void:
	Highway.held_off = true
	CityArrival.held_off = true
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	light = level.get("town_light")
	dogs = level.get("dogs")
	win = level.get("house_windows")
	cook = level.get("cook")
	customer = level.get("customer")
	bin = city.get("lot_bin")


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _tap(action: String) -> void:
	_event(action, true)
	await _wait(2)
	_event(action, false)


func _stand(at: Vector2, toward: Vector2) -> void:
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(5)


func _until(done: Callable, most: float) -> float:
	for i in _secs(most):
		if done.call():
			return float(i) / Engine.physics_ticks_per_second
		await physics_frame
	return -1.0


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


func _run() -> void:
	await _load()
	if light == null or dogs == null or win == null or cook == null or customer == null or bin == null:
		_check("the city builds the town's light, the dogs, the windows, the cook, the customer and lot 1's bin", false,
			[light, dogs, win, cook, customer, bin])
		_finish()
		return

	# --- The streetlights ---
	var lamps_ok := light.lamps.size() == 5 and light.spots.size() == 5
	var reach := ""
	for i in light.spots.size():
		var spot: SpotLight3D = light.spots[i]
		var lamp: Vector3 = light.lamps[i]
		var down := -spot.global_basis.z
		var pool := spot.global_position.y * tan(deg_to_rad(spot.spot_angle))
		lamps_ok = lamps_ok and down.dot(Vector3.DOWN) > 0.9999 and not spot.shadow_enabled \
			and spot.light_color.r > spot.light_color.b and absf(pool - TownLight.POOL) < 0.05 \
			and spot.spot_range > Vector2(lamp.y, TownLight.POOL).length() \
			and _v2(spot.global_position).distance_to(_v2(lamp)) < 0.001
		reach += "%.2f " % pool
	var first: Vector3 = light.lamps[0]
	lamps_ok = lamps_ok and _v2(first).distance_to(Town.LAMP_AT) < 0.001
	var faces := light.get_node_or_null("LampFaces") as MeshInstance3D
	var glowing := faces != null and (faces.material_override as StandardMaterial3D).emission_enabled \
		and (faces.material_override as StandardMaterial3D).emission_energy_multiplier > 1.0
	_check("the five streetlights lit: a spotlight straight down from each lamp, sodium warm, no shadow, its pool "
		+ "POOL (3.5 m) round on the ground; each lamp's face glowing", lamps_ok and glowing,
		"pools %s m round" % reach)
	var names: Array = light.pools.map(func(p: Array) -> String: return p[2])
	_check("the town's pools: the five streetlights, the diner's back door, the four yards; no motion light",
		light.pools.size() == 10 and names.has("the diner's back door") and not names.has("lot 1's motion light")
		and names.has("lot 4's lit windows"), names)
	var solid := light.find_children("*", "CollisionObject3D", true, false)
	_check("nothing in it solid", solid.is_empty(), "%d solid" % solid.size())

	# --- Where it's lit ---
	var edges_ok := true
	var edges := ""
	for lamp: Vector3 in light.lamps:
		var inside := _v3(_v2(lamp) + Vector2(0.0, TownLight.POOL - 0.1))
		var past := _v3(_v2(lamp) + Vector2(0.0, TownLight.POOL + 0.1))
		edges_ok = edges_ok and light.lit(inside) and not light.lit(past)
		edges += "%s/%s " % [light.lit_by(inside) != "", light.lit_by(past) != ""]
	_check("inside each streetlight's pool lit, just past it dark", edges_ok, edges)
	var door := _v3(TownLight.DOOR_LAMP + Vector2(0.0, TownLight.DOOR_POOL - 0.1))
	_check("the diner's back door's pool lit; the back lane between two lamps dark",
		light.lit_by(door) == "the diner's back door" and not light.lit(_v3(LANE_DARK)),
		"%s; %s" % [light.lit_by(door), light.lit_by(_v3(LANE_DARK))])

	# --- Lot 1's porch, and a lit house ---
	await _stand(OFF_FAN, OFF_FAN + Vector2(1, 0))
	var dark_before: bool = not light.lit(_v3(IN_FAN))
	await _stand(IN_FAN, IN_FAN + Vector2(0, 1))
	await _wait(_secs(0.5))
	var lights := bin.find_children("*", "Light3D", true, false).size()
	_check("lot 1's porch in front of the bin dark, standing there too: the bin has no motion light", dark_before
		and not light.lit(_v3(IN_FAN)) and light.sight_scale() == 1.0 and lights == 0,
		"%s; %d lights on the bin" % [light.lit_by(_v3(IN_FAN)), lights])
	var yard_dark_before: bool = not light.lit(_v3(LOT2_YARD))
	await _stand(LOT2_LAUGH, Vector2(LOT2_LAUGH.x, Town.HOUSE_Z.y))
	await _tap("chitter")
	await _until(func() -> bool: return win.lit(1), 1.0)
	_check("a house's yard lit only while its windows are: lot 2's, by his laugh", yard_dark_before
		and light.lit_by(_v3(LOT2_YARD)) == "lot 2's lit windows", light.lit_by(_v3(LOT2_YARD)))

	# --- How much further he's seen ---
	await _stand(LOT2_YARD, Vector2(LOT2_YARD.x, Town.HOUSE_Z.y))
	await _until(func() -> bool: return win.watching(1), 2.0)
	await _wait(3)
	var win_reach: float = (win.eyes[1][0] as VisionCone).reach
	_check("the windows' own sight isn't lengthened: lot 2's, him standing in its lit yard",
		absf(win_reach - HouseWindows.SIGHT) < 0.001, "%.2f m" % win_reach)
	var scales := []
	var reaches := []
	await _stand(_v2(light.lamps[1]), _v2(light.lamps[1]) + Vector2(1, 0))
	scales.append(light.sight_scale())
	reaches.append([cook.eyes.reach, customer.eyes.reach, customer.sight])
	_event("sneak", true)
	await _wait(5)
	scales.append(light.sight_scale())
	reaches.append([cook.eyes.reach, customer.eyes.reach, customer.sight])
	_event("sneak", false)
	await _stand(LANE_DARK, LANE_DARK + Vector2(1, 0))
	scales.append(light.sight_scale())
	reaches.append([cook.eyes.reach, customer.eyes.reach, customer.sight])
	_check("half as far again standing in light; sneaking in it, and in the dark, as far as ever",
		is_equal_approx(scales[0], 1.5) and is_equal_approx(scales[1], 1.0) and is_equal_approx(scales[2], 1.0),
		scales)
	var lit_r: Array = reaches[0]
	var sneak_r: Array = reaches[1]
	var dark_r: Array = reaches[2]
	_check("the town's people's eyes so: the cook's 3.5 m to 5.25 m in light, 1.93 m sneaking in it; the customer's "
		+ "her sight's half again", absf(lit_r[0] - TownPerson.SIGHT * 1.5) < 0.001
		and absf(sneak_r[0] - TownPerson.SIGHT * TownPerson.SNEAK_SIGHT) < 0.001
		and absf(dark_r[0] - TownPerson.SIGHT) < 0.001 and absf(lit_r[1] - lit_r[2] * 1.5) < 0.001
		and absf(dark_r[1] - dark_r[2]) < 0.001, reaches)

	# --- The tiny dog ---
	dogs.loose()
	await _wait(_secs(3.0))
	var tiny: Dog = dogs.get("tiny")
	var sausage: Dog = dogs.get("sausage")
	_only(tiny)
	tiny.put(DOG_DARK, -PI / 2.0)
	sausage.put(DOG_DARK + Vector3(-1.0, 0, 0), -PI / 2.0)
	await _stand(HIM_DARK, HIM_DARK + Vector2(-1, 0))
	tiny.hunt()
	await _wait(_secs(1.0))
	var dark_unseen: bool = not tiny.eyes.seeing and tiny.doing != "chase"
	var dark_reach: float = tiny.eyes.reach
	_only(tiny)
	tiny.put(DOG_LIT, -PI / 2.0)
	sausage.put(DOG_LIT + Vector3(-1.0, 0, 0), -PI / 2.0)
	await _stand(HIM_LIT, HIM_LIT + Vector2(-1, 0))
	tiny.hunt()
	var seen_in := await _until(func() -> bool: return tiny.doing == "chase", 1.0)
	_check("the tiny dog: him standing 7.3 m ahead of it in the dark, not seen (6 m); under a streetlight as far, seen "
		+ "(9 m)", dark_unseen and absf(dark_reach - Dog.TINY_SIGHT) < 0.001 and seen_in >= 0.0,
		"in the dark %s, reach %.2f; lit, seen %.2f s on, reach %.2f" % [dark_unseen, dark_reach, seen_in,
		tiny.eyes.reach])
	_finish()


func _finish() -> void:
	print("%d of %d checks passed" % [_checks - _failed, _checks])
	Highway.held_off = false
	CityArrival.held_off = false
	quit(1 if _failed > 0 else 0)

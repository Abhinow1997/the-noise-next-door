extends SceneTree
## Lot 1's bin and lot 2's birdbath as props (CHANGE-BRIEF.md, revised 20 Dec 2026: "task 4 taken out, the bin left as
## a prop", and "task 5 taken out, the birdbath left as a prop"; they were tasks 4 and 5, "Prove the raccoon-proof bin
## wrong" and "Wash dinner in the birdbath, obviously", from 19 Dec 2026), through the real game from F1's city start,
## with real input (the keys as input events), the traffic, the arrival and the dogs held off. It checks:
##   - the bin on lot 1's porch where it stood, solid on layer 1, 1.05 m high, its lid on; nothing on it to use or light:
##     no E, no cords, no motion light;
##   - the birdbath in lot 2's yard where it stood, solid on layer 1, its water in it; nothing on it to use;
##   - the town's tasks: six since the car park's cart (CHANGE-BRIEF.md, 20 Dec 2026), none of them the bin's or the
##     birdbath's;
##   - walking at it from the yard, he's stopped at it; E there takes nothing and ticks nothing.
## Run it from the project folder:
##   bash scripts/run-test.sh test_lot_bin.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 19 Dec 2026, for task 4; rewritten for the props on 20 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const Dogs := preload("res://scripts/dogs.gd")
const LotBin := preload("res://scripts/lot_bin.gd")
const Birdbath := preload("res://scripts/birdbath.gd")
const Interactable := preload("res://scripts/interactable.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## In lot 1's yard, in front of the bin, facing it; and how far short of its front face he's stopped, at most.
const IN_FRONT := Vector2(57.1, -9.4)
const STOPPED_BY := 0.45

var level: Node
var city: Node3D
var player: Player
var tasks: RefCounted
var bin: LotBin
var ticked: Array = []
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's lot 1 bin and lot 2 birdbath, props: the real game, %d physics ticks a second"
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


func _secs(s: float) -> int:
	return int(round(s * Engine.physics_ticks_per_second))


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _load() -> void:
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
	tasks = level.get("tasks")
	bin = city.get("lot_bin")
	tasks.ticked.connect(func(id: String) -> void: ticked.append(id))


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
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(5)


func _run() -> void:
	await _load()
	if bin == null:
		_check("the city builds lot 1's bin", false, bin)
		_finish()
		return
	# His arrival (held off) would put the town's tasks on the list.
	tasks.done("road")
	tasks.reveal()

	# --- The bin, a prop ---
	var shape := bin.body.get_child(0) as CollisionShape3D
	var box := shape.shape as BoxShape3D
	var uses := bin.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n is Interactable).size()
	var lights := bin.find_children("*", "Light3D", true, false).size()
	_check("the bin on lot 1's porch where it stood, solid on layer 1, 1.05 m high, its lid on; nothing on it to use "
		+ "or light: no E, no cords, no motion light", _v2(shape.global_position).distance_to(_v2(LotBin.BIN_AT)) < 0.01
		and box.size.is_equal_approx(LotBin.BIN) and bin.body.collision_layer == 1 and bin.lid != null
		and absf(bin.lid.global_position.y - (LotBin.BIN.y - 0.02)) < 0.01 and uses == 0 and lights == 0,
		"%s, %s, layer %d, %d to use, %d lights" % [shape.global_position, box.size, bin.body.collision_layer, uses,
		lights])

	# --- The birdbath, a prop ---
	var bath: Node3D = city.get("birdbath")
	var bowl := bath.body.get_child(0) as CollisionShape3D
	var bath_uses := bath.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n is Interactable).size()
	_check("the birdbath in lot 2's yard where it stood, solid on layer 1, its water in it; nothing on it to use",
		_v2(bowl.global_position).distance_to(Birdbath.SPOT) < 0.01 and bath.body.collision_layer == 1
		and bath.find_child("Water", true, false) != null and bath_uses == 0,
		"%s, layer %d, %d to use" % [bowl.global_position, bath.body.collision_layer, bath_uses])

	# --- The town's tasks ---
	var town: Array = tasks.list.filter(func(t: Dictionary) -> bool: return t.get("town", false))
	var ids: Array = town.map(func(t: Dictionary) -> String: return t.id)
	_check("the town's tasks: six, the cart's among them, none of them the bin's or the birdbath's", town.size() == 6
		and ids.has("cart") and not ids.has("bin")
		and not tasks.list.any(func(t: Dictionary) -> bool: return t.id in ["bin", "birdbath"]), ids)

	# --- At it ---
	await _stand(IN_FRONT, _v2(LotBin.BIN_AT))
	_move(_v2(LotBin.BIN_AT) - IN_FRONT)
	await _wait(_secs(1.5))
	_move(Vector2.ZERO)
	await _wait(5)
	var front := LotBin.BIN_AT.z + LotBin.BIN.z * 0.5
	var short := player.global_position.z - front
	var before := ticked.size()
	_event("grab", true)
	await _wait(_secs(1.5))
	_event("grab", false)
	await _wait(5)
	_check("walking at it from the yard, he's stopped at it (%.2f m short of its front); E there takes nothing and ticks "
		% short + "nothing", short > 0.0 and short < STOPPED_BY and player.held == null and ticked.size() == before,
		"held %s, ticked %s" % [player.held, ticked.slice(before)])
	_finish()


func _finish() -> void:
	for action: String in MOVES + ["grab", "sneak", "run"]:
		_event(action, false)
	Highway.held_off = false
	CityArrival.held_off = false
	Dogs.held_off = false
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

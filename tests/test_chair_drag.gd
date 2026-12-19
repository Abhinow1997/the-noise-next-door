extends SceneTree
## The girl's chair dragged the way the keys point (camp_chair.gd `_drag()`, CHANGE-BRIEF.md's revision of 14 Dec 2026,
## "the girl's chair dragged the way the keys point"), through the real level at the developer menu's "free" point, the
## campers' sight off, with real input (E and the move keys pressed through Input.parse_input_event and held).
## The chair's set down in the open, clear of anything solid and anyone, twice: square to the camera, so the keys push
## it, pull it and take it sideways, and turned 25 degrees from that (TURNS). Each time, for each of its four sides and
## each of the four move keys, he takes it by that side and holds the key for 0.75 s (HOLD, 45 physics ticks). Each of
## the 32 checks:
##   - the chair goes the way the key points (within MOST_OFF), and as far as he goes (within FAR_SHARE of his way);
##   - it keeps its turn (within KEEP_TURN), and he keeps facing it (within KEEP_FACE);
##   - his steps (`drag_walk`, player.gd `drag_way`) turn round at most once, as he starts toward it or away from it,
##     and never going sideways (less than player.gd DRAG_WAY_SURE of his way toward it or away from it).
## Before the change, pushing it folded it sideways like a trailer on a hitch: he walked round it, both turned about
## 100 degrees, it went 0.35 m for his 1.32 m, and his steps turned round twice (measured 14 Dec 2026). So each push
## fails here on the old code.
## Run it from the project folder:
##   bash scripts/run-test.sh test_chair_drag.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 14 Dec 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampChair := preload("res://scripts/camp_chair.gd")
const Player := preload("res://scripts/player.gd")

## How far off the key's way the chair may go (degrees); how near its way to his it must be (a share, each way); how
## much it may turn, and he (degrees).
const MOST_OFF := 5.0
const FAR_SHARE := 0.05
const KEEP_TURN := 0.5
const KEEP_FACE := 2.0
## How far round the open spot is clear of anything solid, and of anyone (m), and how long each key's held (ticks).
const CLEAR := 2.0
const NOBODY := 3.5
const HOLD := 45
## How it's turned from square to the camera, each time it's set down (degrees).
const TURNS := [0.0, 25.0]
const SIDES := {"back": Vector3(0, 0, 1), "front": Vector3(0, 0, -1), "right side": Vector3(1, 0, 0),
	"left side": Vector3(-1, 0, 0)}
const KEYS := {"move_forward": Vector2(0, -1), "move_back": Vector2(0, 1), "move_left": Vector2(-1, 0),
	"move_right": Vector2(1, 0)}

var level: Node
var camp: Node
var player: Node3D
var chair: CampChair
var _checks := 0
var _failed := 0


func _initialize() -> void:
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The girl's chair dragged the way the keys point: the real level at the developer menu's \"free\" point, %d physics ticks a second"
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


func _act(action: String, on: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = on
	Input.parse_input_event(ev)
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


## A spot in the camp with nothing solid within CLEAR of it (from just over the ground to 0.95 m up, on the layer the
## chair's stopped by) and nobody within NOBODY, looked for round where the chair stands, nearest first.
func _open_spot() -> Vector3:
	var home: Vector3 = chair.middle()
	var round_it := CylinderShape3D.new()
	round_it.radius = CLEAR
	round_it.height = 0.9
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = round_it
	query.collision_mask = CampChair.BLOCK_MASK
	query.exclude = [player.get_rid()]
	var space: PhysicsDirectSpaceState3D = chair.get_world_3d().direct_space_state
	for ring in range(0, 21):
		for k in 16:
			var at := home + Vector3(ring * 0.5, 0.0, 0.0).rotated(Vector3.UP, TAU * k / 16.0)
			if not camp.in_camp(at, -CampChair.EDGE - CLEAR):
				continue
			query.transform = Transform3D(Basis(), at + Vector3(0, 0.5, 0))
			if not space.intersect_shape(query, 1).is_empty():
				continue
			if camp.people.any(func(p: Node3D) -> bool: return _flat(p.global_position - at).length() < NOBODY):
				continue
			return at
	return Vector3.INF


func _run() -> void:
	await _wait(30)
	camp = level.get("campsite")
	player = level.get("player")
	chair = camp.chair
	camp.cones_on = false
	camp.tasks.revealed = true
	# The girl to her dance, there for a long while, so she doesn't come to sit in it (as bear_bag_test.gd has her).
	for person: Node3D in camp.people:
		if person.role == "girl":
			person.set("_step", 0)
			person.set("_arrived", false)
			person.set("_step_left", 400.0)
	player.place(chair.middle() + Vector3(0, 0.02, 6.0))
	await _wait(2)
	var spot := _open_spot()
	_check("an open spot in the camp for it, clear %.1f m round and nobody within %.1f m" % [CLEAR, NOBODY],
		spot != Vector3.INF, spot)
	if spot == Vector3.INF:
		_finish()
		return
	var cam: Camera3D = level.camera
	print("camera yaw %.1f deg; the chair set down at %s" % [rad_to_deg(cam.global_rotation.y), spot])
	for turn: float in TURNS:
		var square := Basis(Vector3.UP, cam.global_rotation.y + deg_to_rad(turn))
		var set_down := Transform3D(square, Vector3(spot.x, chair.global_position.y, spot.z)
			- square * Vector3(CampChair.CHAIR.x, 0.0, CampChair.CHAIR.y))
		for side_name: String in SIDES:
			for key: String in KEYS:
				await _drag_once(set_down, turn, side_name, key)
	_finish()


## Taken by its side `side_name` where it's `set_down`, `key` held for HOLD ticks: one check.
func _drag_once(set_down: Transform3D, turn: float, side_name: String, key: String) -> void:
	chair.global_transform = set_down
	camp.chair_moved()
	var out: Vector3 = _flat(chair.global_basis * SIDES[side_name]).normalized()
	var at: Vector3 = chair.middle() + out * 0.75 + Vector3(0, 0.02, 0)
	var d: Vector3 = chair.middle() - at
	player.global_basis = Basis(Vector3.UP, atan2(-d.x, -d.z))
	player.place(at)
	await _wait(12)
	_act("grab", true)
	await _wait(36)
	var gripped: bool = chair.gripped() and player.grip_ready
	var him0: Vector3 = player.global_position
	var ch0: Vector3 = chair.middle()
	var yaw0: float = chair.global_rotation.y
	var face0: float = player.global_rotation.y
	var way: float = player.model.drag_way
	var flips := 0
	_act(key, true)
	for i in HOLD:
		await physics_frame
		if player.model.drag_way != way:
			flips += 1
			way = player.model.drag_way
	_act(key, false)
	var key_dir: Vector3 = player._input_dir(KEYS[key]).normalized()
	var him: Vector3 = _flat(player.global_position - him0)
	var ch: Vector3 = _flat(chair.middle() - ch0)
	# Going sideways to it: the key's way across what he faces, as player.gd judges it.
	var sideways: bool = absf(key_dir.dot(_flat(-player.global_basis.z).normalized())) < Player.DRAG_WAY_SURE
	var off: float = rad_to_deg(absf(key_dir.signed_angle_to(ch, Vector3.UP))) if ch.length() > 0.01 else 180.0
	var share: float = ch.length() / him.length() if him.length() > 0.01 else 0.0
	var turned: float = rad_to_deg(absf(angle_difference(yaw0, chair.global_rotation.y)))
	var faced: float = rad_to_deg(absf(angle_difference(face0, player.global_rotation.y)))
	var most_flips := 0 if sideways else 1
	_check("turned %.0f deg, by its %s, %s held %.2f s: it goes the key's way (%.1f deg off), as far as he goes (%.2f m for his %.2f m), keeps its turn (%.2f deg), he keeps facing it (%.2f deg), his steps turn round %d times"
		% [turn, side_name, key, HOLD / float(Engine.physics_ticks_per_second), off, ch.length(), him.length(), turned, faced, flips],
		gripped and him.length() > 0.8 and off < MOST_OFF and absf(share - 1.0) < FAR_SHARE and turned < KEEP_TURN
		and faced < KEEP_FACE and flips <= most_flips,
		"gripped %s, %d at most" % [gripped, most_flips])
	_act("grab", false)
	await _wait(12)


func _finish() -> void:
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

extends SceneTree
## Only his tree and the bear bag's are his to climb (main.gd: player.gd `trees`; CHANGE-BRIEF.md's revision of 14 Dec
## 2026, "only his tree and the bear bag's are his to climb"; the author: "remove the ability to get up or climb on the
## trees apart from the home one and the one with bear bag"), through the real level at the developer menu's "free"
## point, the campers' sight off, with real input (the move keys held, as walking into a trunk climbs it). It checks:
##   - he has two trees to climb: the home pine (the one with the hollow, `rest_spot`) and the bear bag's (its `limb`);
##   - the forest's other trunks are all still on its list (forest.gd `climbable`), and solid;
##   - walking into each of four of them for a second (two nearest the camp, two nearest his tree), he's stopped at it
##     and doesn't climb it;
##   - walking into the bear bag's tree, and into his own, he climbs it.
## Before the change he climbed every one of the forest's trunks: so each of the four fails on the old code.
## Run it from the project folder:
##   bash scripts/run-test.sh test_climb_trees.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 14 Dec 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const Forest := preload("res://scripts/forest.gd")

## How long each trunk's walked into (physics ticks); how far out from its collider he starts (m).
const PUSH := 60
const OUT := 0.45
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]

var level: Node
var camp: Node
var player: Node3D
var forest: Node3D
var _checks := 0
var _failed := 0


func _initialize() -> void:
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("Only his tree and the bear bag's are his to climb: the real level at the developer menu's \"free\" point, %d physics ticks a second"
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


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


## The move keys held toward `dir` (along the ground), as the camera turns them (bear_bag_test.gd's way).
func _hold_toward(dir: Vector3) -> void:
	_release_moves()
	var local := _flat(dir).normalized().rotated(Vector3.UP, -level.camera.global_rotation.y)
	if absf(local.x) > 0.01:
		Input.action_press("move_right" if local.x > 0.0 else "move_left", absf(local.x))
	if absf(local.z) > 0.01:
		Input.action_press("move_back" if local.z > 0.0 else "move_forward", absf(local.z))


func _release_moves() -> void:
	for action: String in MOVES:
		Input.action_release(action)


## A spot OUT from `tree`'s collider with nothing solid where he'd stand, facing it; looked for round it, starting from
## the side toward `from`. Vector3.INF if there's none.
func _stand_by(tree: Dictionary, from: Vector3) -> Vector3:
	var ball := SphereShape3D.new()
	ball.radius = 0.3
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = ball
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	var space: PhysicsDirectSpaceState3D = forest.get_world_3d().direct_space_state
	var toward: Vector3 = _flat(from - tree.base).normalized()
	for k in 16:
		var out := toward.rotated(Vector3.UP, TAU * k / 16.0)
		var at: Vector3 = _flat(tree.base) + out * (tree.clear + OUT)
		query.transform = Transform3D(Basis(), at + Vector3(0, 0.4, 0))
		if space.intersect_shape(query, 1).is_empty():
			return at
	return Vector3.INF


## Walks him into `tree` for PUSH ticks from a clear spot by it; returns [whether he climbed, how near its collider he
## got (m), the spot].
func _walk_into(tree: Dictionary, from: Vector3) -> Array:
	var at := _stand_by(tree, from)
	if at == Vector3.INF:
		return [false, INF, at]
	var to: Vector3 = _flat(tree.base) - at
	player.global_basis = Basis(Vector3.UP, atan2(-to.x, -to.z))
	player.place(at + Vector3(0, 0.02, 0))
	await _wait(6)
	_hold_toward(to)
	var climbed := false
	var nearest := INF
	for i in PUSH:
		await physics_frame
		climbed = climbed or player.climbing
		nearest = minf(nearest, _flat(player.global_position - tree.base).length() - tree.clear)
	_release_moves()
	return [climbed, nearest, at]


## Down off the tree he's up, the move key back held, or put down off it.
func _get_down() -> void:
	if not player.climbing:
		return
	Input.action_press("move_back")
	for i in 240:
		await physics_frame
		if not player.climbing:
			break
	Input.action_release("move_back")
	await _wait(30)


func _run() -> void:
	await _wait(30)
	camp = level.get("campsite")
	player = level.get("player")
	forest = level.get("forest")
	camp.cones_on = false
	var bag_tree: Dictionary = camp.bear_bag.tree
	var home: Dictionary = {}
	for tree: Dictionary in forest.climbable:
		if tree.has("rest_spot"):
			home = tree
	var his: Array = player.trees
	_check("he has two trees to climb: the home pine (with its hollow) and the bear bag's (with its limb)",
		his.size() == 2 and his.any(func(t: Dictionary) -> bool: return is_same(t, home))
		and his.any(func(t: Dictionary) -> bool: return is_same(t, bag_tree)) and bag_tree.has("limb"),
		"%d trees" % his.size())
	var others: Array = forest.climbable.filter(func(t: Dictionary) -> bool: return not is_same(t, home))
	_check("the forest's other trunks are still on its list (%d of them)" % others.size(), others.size() > 20, others.size())

	# Four of the others: two nearest the camp's middle, two nearest his tree.
	var middle := Vector3(Forest.CAMP.x, 0.0, Forest.CAMP.y)
	var picks: Array = []
	for at: Vector3 in [middle, home.base]:
		var by_near := others.duplicate()
		by_near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return _flat(a.base - at).length() < _flat(b.base - at).length())
		var n := 0
		for tree: Dictionary in by_near:
			if n == 2:
				break
			if tree in picks or _stand_by(tree, at) == Vector3.INF:
				continue
			picks.append(tree)
			n += 1
	for tree: Dictionary in picks:
		var got: Array = await _walk_into(tree, middle if _flat(tree.base - middle).length() < 25.0 else home.base)
		_check("walking into the forest's trunk at %s for a second, he's stopped at it (%.2f m from its collider at the nearest) and doesn't climb it"
			% [tree.base, got[1]], not got[0] and got[1] < 0.35, "climbed %s" % got[0])
		await _get_down()

	var bag: Array = await _walk_into(bag_tree, middle)
	_check("walking into the bear bag's tree, he climbs it", bag[0], "climbed %s" % bag[0])
	await _get_down()
	var own: Array = await _walk_into(home, home.base + Vector3(0, 0, 3.0))
	_check("walking into his own tree, he climbs it", own[0], "climbed %s" % own[0])
	_finish()


func _finish() -> void:
	_release_moves()
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

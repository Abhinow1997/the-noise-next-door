extends SceneTree
## The town's tree crowns see-through (CHANGE-BRIEF.md, revised 18 Dec 2026: "the town's tree crowns see-through"),
## through the real game from F1's city start, with real input. It checks:
##   - every tree in the town has its crown drawn see-through (scripts/tree_crowns.gd, town.gd `crowns`): the oak's,
##     the maple's and the row's nine, each its own mesh with its own material, see-through at SEE_THROUGH, casting no
##     shadow;
##   - each over its tree: the oak's and the maple's over their trunks as before, each of the row's over its trunk, the
##     trunk's top (2.6 m) inside it;
##   - drawn only: nothing solid in any crown, and no body among them;
##   - in the open, every crown at SEE_THROUGH;
##   - walking to behind one of the row's trees, where its crown is between him and the camera, that crown fades to
##     BEHIND, and the others don't;
##   - walking out from behind it, it's back to SEE_THROUGH within FADE_TIME;
##   - up the oak, his middle in its crown, the oak's crown fades to BEHIND; down again, back.
## The traffic and the arrival are held off (Highway.held_off, CityArrival.held_off), so his walks measure the crowns.
## Run it from the project folder:
##   bash scripts/run-test.sh test_tree_crowns.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 18 Dec 2026.

const Town := preload("res://scripts/town.gd")
const TreeCrowns := preload("res://scripts/tree_crowns.gd")
const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## How high the row's trunks are drawn and solid (town.gd `_build_park()`).
const ROW_TRUNK_TOP := 2.6

var level: Node
var city: Node3D
var player: Player
var crowns: TreeCrowns
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("The town's tree crowns: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	Highway.held_off = true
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


## Waits `secs` of game time, frame by frame (the camera follows him on the frame).
func _settle(secs: float) -> void:
	var t := 0.0
	while t < secs:
		await process_frame
		t += _dt()


func _secs(s: float) -> int:
	return int(round(s * Engine.physics_ticks_per_second))


## This frame's length (s): under --fixed-fps, game time follows frames.
func _dt() -> float:
	return get_root().get_process_delta_time()


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _load_city() -> void:
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	crowns = city.town.crowns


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


## Walks him to `to` (x, z) with the move keys, up to `secs`; how far short he stopped (m).
func _walk_to(to: Vector2, secs := 6.0) -> float:
	for i in _secs(secs):
		var off := to - _v2(player.global_position)
		if off.length() < 0.15:
			break
		_move(off)
		await physics_frame
	_move(Vector2.ZERO)
	await _wait(6)
	return _v2(player.global_position).distance_to(to)


## His middle, as tree_crowns.gd reads it.
func _middle() -> Vector3:
	return player.global_position + Vector3.UP * TreeCrowns.MIDDLE


func _eye() -> Vector3:
	return level.camera.global_position


## Whether `crown` is between the camera and him now, as tree_crowns.gd decides it.
func _hides(crown: Dictionary) -> bool:
	return TreeCrowns.hides(crown, _eye(), _middle())


## The crowns not at `alpha` but `except` (an index, or -1), as "index: alpha" lines.
func _others_not(alpha: float, except: int) -> Array:
	var off: Array = []
	for k in crowns.crowns.size():
		if k != except and absf(float(crowns.crowns[k].alpha) - alpha) > 0.001:
			off.append("%d: %.3f" % [k, crowns.crowns[k].alpha])
	return off


## Which crown is the tree at `at` (x, z)'s, or -1.
func _crown_at(at: Vector2) -> int:
	for k in crowns.crowns.size():
		if _v2(crowns.crowns[k].center).distance_to(at) < 0.01:
			return k
	return -1


## Waits, frame by frame up to `secs`, till crown `k` is at `alpha`; how long it took (s), or -1.
func _till_alpha(k: int, alpha: float, secs := 1.0) -> float:
	var t := 0.0
	while t < secs:
		if absf(float(crowns.crowns[k].alpha) - alpha) < 0.0005:
			return t
		await process_frame
		t += _dt()
	return -1.0


func _run() -> void:
	await _load_city()
	var town: Node3D = city.town

	# Every tree's crown, see-through.
	var all_see_through := crowns != null and crowns.crowns.size() == 2 + Town.ROW.size()
	var how: Array = []
	if crowns != null:
		for c: Dictionary in crowns.crowns:
			var inst: MeshInstance3D = c.mesh
			var mat := inst.mesh.surface_get_material(0) as StandardMaterial3D
			var own: bool = mat == c.mat and mat != town.get_node("TownGreyMesh").mesh.surface_get_material(0)
			var ok: bool = mat != null and own and mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA \
				and absf(mat.albedo_color.a - TreeCrowns.SEE_THROUGH) < 0.001 \
				and inst.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and inst.is_visible_in_tree()
			all_see_through = all_see_through and ok
			if not ok:
				how.append(inst.name)
	_check("every tree in the town has its crown drawn see-through: the oak's, the maple's and the row's %d, each its own mesh and material, alpha %.2f, casting no shadow"
		% [Town.ROW.size(), TreeCrowns.SEE_THROUGH], all_see_through,
		"%d crowns, %s" % [crowns.crowns.size() if crowns else 0, "all so" if how.is_empty() else "not: %s" % [how]])

	# Each over its tree.
	var placed := true
	var notes: Array = []
	for spec: Array in [[Town.OAK, Town.OAK_CROWN], [Town.MAPLE, Town.MAPLE_CROWN]]:
		var k := _crown_at(spec[0])
		var c: Dictionary = crowns.crowns[k] if k >= 0 else {}
		var ok: bool = k >= 0 and absf(c.radius.x - float(spec[1])) < 0.001 \
			and absf(c.center.y - (Town.CLIMB_TOP + float(spec[1]) * 0.55)) < 0.001
		placed = placed and ok
		if not ok:
			notes.append("park tree at %s" % [spec[0]])
	var lowest := 99.0
	for spec: Array in Town.ROW:
		var k := _crown_at(Vector2(spec[0], spec[1]))
		var c: Dictionary = crowns.crowns[k] if k >= 0 else {}
		var ok: bool = k >= 0 and absf(c.radius.x - float(spec[2])) < 0.001 \
			and c.center.y - c.radius.y < ROW_TRUNK_TOP and c.center.y > ROW_TRUNK_TOP
		if k >= 0:
			lowest = minf(lowest, c.center.y - c.radius.y)
		placed = placed and ok
		if not ok:
			notes.append("row tree at (%.1f, %.1f)" % [spec[0], spec[1]])
	var aabb_ok := true
	for c: Dictionary in crowns.crowns:
		var box: AABB = (c.mesh as MeshInstance3D).mesh.get_aabb()
		aabb_ok = aabb_ok and box.get_center().distance_to(c.center) < 0.25 * c.radius.x \
			and absf(box.size.x * 0.5 - c.radius.x) < 0.2 * c.radius.x
	placed = placed and aabb_ok
	_check("each crown over its tree: the oak's and the maple's as before, each of the row's over its trunk, the trunk's top (%.1f m) inside it"
		% ROW_TRUNK_TOP, placed, "row crowns' undersides from %.2f m; meshes %s; %s"
		% [lowest, "where they are" if aabb_ok else "off", "all" if notes.is_empty() else "not: %s" % [notes]])

	# Drawn only.
	var space := town.get_world_3d().direct_space_state
	var solid_in: Array = []
	for c: Dictionary in crowns.crowns:
		var from := maxf(c.center.y - c.radius.y * 0.8, ROW_TRUNK_TOP + 0.1)
		var to: float = c.center.y + c.radius.y * 0.8
		var shape := BoxShape3D.new()
		shape.size = Vector3(c.radius.x * 1.2, to - from, c.radius.z * 1.2)
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = shape
		q.transform = Transform3D(Basis.IDENTITY, Vector3(c.center.x, (from + to) * 0.5, c.center.z))
		q.collision_mask = 0xFFFFFFFF
		q.collide_with_areas = true
		var hits := space.intersect_shape(q, 4)
		if not hits.is_empty():
			solid_in.append("%s: %s" % [(c.mesh as Node).name, hits[0].collider.name])
	var bodies := crowns.find_children("*", "CollisionObject3D", true, false)
	_check("drawn only: nothing solid in any crown, and no body among them", solid_in.is_empty() and bodies.is_empty(),
		"%s; %d bodies" % ["none solid" if solid_in.is_empty() else str(solid_in), bodies.size()])

	# In the open.
	await _stand(Vector2(45.0, -1.2), Vector2(46.0, -1.2))
	await _settle(1.5)
	var hidden_by: Array = []
	for k in crowns.crowns.size():
		if _hides(crowns.crowns[k]):
			hidden_by.append(k)
	var open_off := _others_not(TreeCrowns.SEE_THROUGH, -1)
	_check("in the open, down the back lane: no crown between him and the camera, every crown at %.2f"
		% TreeCrowns.SEE_THROUGH, hidden_by.is_empty() and open_off.is_empty(),
		"between: %s; off: %s" % [hidden_by, open_off])

	# Behind one of the row's trees: where the camera's line to him passes through its crown's middle.
	var row_at := Vector2(Town.ROW[2][0], Town.ROW[2][1])
	var k_row := _crown_at(row_at)
	var crown: Dictionary = crowns.crowns[k_row]
	var start := Vector2(row_at.x, 10.5)
	await _stand(start, start + Vector2(0.0, 1.0))
	await _settle(2.0)
	var off := _eye() - player.global_position
	var s := (float(crown.center.y) - TreeCrowns.MIDDLE) / off.y
	var behind_v3: Vector3 = crown.center - off * s
	var behind := Vector2(behind_v3.x, behind_v3.z)
	var short := await _walk_to(behind)
	await _settle(1.5)
	var faded := absf(float(crown.alpha) - TreeCrowns.BEHIND) < 0.0005
	var others := _others_not(TreeCrowns.SEE_THROUGH, k_row)
	_check("walking to behind a tree of the row, its crown between him and the camera, that crown fades to %.2f, the others don't"
		% TreeCrowns.BEHIND, short < 0.3 and _hides(crown) and faded and others.is_empty(),
		"at (%.2f, %.2f), %.2f m short of (%.2f, %.2f), behind it: %s, its alpha %.3f; others off: %s"
		% [player.global_position.x, player.global_position.z, short, behind.x, behind.y, _hides(crown), crown.alpha,
			others])

	# Out from behind it: walk back north; time from the frame he's out of its way to its alpha back.
	var out_t := -1.0
	var out_way := Vector2(0.0, -1.0)
	var walked := 0.0
	while walked < 4.0:
		_move(out_way)
		await process_frame
		walked += _dt()
		if not _hides(crown):
			_move(Vector2.ZERO)
			out_t = await _till_alpha(k_row, TreeCrowns.SEE_THROUGH)
			break
	_move(Vector2.ZERO)
	var frame := _dt()
	_check("walking out from behind it, its crown's back to %.2f within FADE_TIME (%.2f s), a frame either way"
		% [TreeCrowns.SEE_THROUGH, TreeCrowns.FADE_TIME],
		out_t >= 0.0 and absf(out_t - TreeCrowns.FADE_TIME) <= 2.0 * frame + 0.001,
		"%.3f s (a frame %.3f s)" % [out_t, frame])
	await _wait(10)

	# Up the oak: his middle in its crown.
	var k_oak := _crown_at(Town.OAK)
	var oak: Dictionary = crowns.crowns[k_oak]
	var from := Town.OAK + Vector2(0.0, 1.0)
	await _stand(from, Town.OAK)
	_move(Town.OAK - from)
	for i in _secs(1.5):
		await physics_frame
		if player.climbing:
			break
	var foot_alpha := float(oak.alpha)
	_move(Vector2.ZERO)
	Input.action_press("move_forward")
	for i in _secs(3.0):
		await physics_frame
	Input.action_release("move_forward")
	await _settle(1.5)
	var up_y := player.global_position.y
	var in_crown := _hides(oak)
	var oak_faded := absf(float(oak.alpha) - TreeCrowns.BEHIND) < 0.0005
	_check("up the oak, his middle in its crown, the oak's crown fades to %.2f" % TreeCrowns.BEHIND,
		player.climbing and in_crown and oak_faded,
		"climbing %s, %.2f m up, in it %s, alpha %.3f (%.3f at its foot)" % [player.climbing, up_y, in_crown, oak.alpha,
			foot_alpha])
	Input.action_press("move_back")
	for i in _secs(5.0):
		await physics_frame
		if not player.climbing:
			break
	Input.action_release("move_back")
	await _wait(30)
	await _stand(Vector2(45.0, -1.2), Vector2(46.0, -1.2))
	var back_t := await _till_alpha(k_oak, TreeCrowns.SEE_THROUGH, 1.5)
	_check("down again and away, the oak's crown is back to %.2f" % TreeCrowns.SEE_THROUGH,
		not player.climbing and back_t >= 0.0, "climbing %s, back after %.3f s more" % [player.climbing, back_t])

	print("%d of %d checks passed" % [_checks - _failed, _checks])
	quit(1 if _failed > 0 else 0)

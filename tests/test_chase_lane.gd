extends SceneTree
## The check for the chase's fenced lane (scripts/chase_lane.gd; CHANGE-BRIEF.md's revision of 30 Nov 2026, "the cake's
## chase runs down a fenced lane"; the author: "for the final chase not very specific player can run anywhere design it
## better", then "Fenced lane" and "Gap under a fence"). The real level at the developer menu's "free" point, the
## campers' sight off, through real input (the move keys, F, Ctrl):
##   - the lane runs from just past the camp's east edge over the east footbridge to the chase's end (camp_finale.gd
##     EXIT); nothing of the forest grows or lies in it; its fences are on the water's layer, its gap on its own;
##   - walking, or jumping, at its fences, he stays in it; where the forest's path crosses it, a shut gate in each
##     fence, and walking along the path at it from outside, he's stopped;
##   - upright, the broken board stops him; sneaking, he squeezes under it; its Ctrl is there to show;
##   - the campers' walkways run down it from the camp to its end, and from one side of the broken board to the other
##     only round by the paddock's gate;
##   - a man chasing him (PURSUE) right across the board from him can't catch him through it: he goes round by the
##     gate, and catches him on the far side;
##   - the moth's way from the camp runs down it;
##   - since 30 Nov 2026 (the highway's phase 1), its end is a farm gate in the forest's east hedge: shut outside the
##     cake's chase, he's stopped at it; opened (as for the chase), he walks out through the hedge's gap; slammed shut,
##     he can't come back in.
## Run it headless from the project folder:
##   bash scripts/run-test.sh test_chase_lane.gd 60
## It prints each check and quits with exit code 0 if every check passes, 1 if not.
## Written by Claude Code on 30 Nov 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const CampFinale := preload("res://scripts/camp_finale.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")
const Forest := preload("res://scripts/forest.gd")
const Player := preload("res://scripts/player.gd")
const S := CampPerson.State
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]

var level: Node
var camp: Node
var forest: Forest
var lane: ChaseLane
var player: CharacterBody3D
var _checks := 0
var _failed := 0


func _initialize() -> void:
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The chase's fenced lane: the real level at the developer menu's \"free\" point, %d physics ticks a second"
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


static func _v3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## Puts him at `at` (x, z), facing `toward`, still.
func _stand(at: Vector2, toward: Vector2) -> void:
	player.call("place", _v3(at, 0.02))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(2)


## Holds the move keys that point him along `way` (x, z) on the ground (turned by the camera's yaw); ZERO lets go.
func _move(way: Vector2) -> void:
	for action: String in MOVES:
		Input.action_release(action)
	if way == Vector2.ZERO:
		return
	var keys := _v3(way.normalized()).rotated(Vector3.UP, -level.camera.global_rotation.y)
	if keys.x > 0.01:
		Input.action_press("move_right", keys.x)
	elif keys.x < -0.01:
		Input.action_press("move_left", -keys.x)
	if keys.z > 0.01:
		Input.action_press("move_back", keys.z)
	elif keys.z < -0.01:
		Input.action_press("move_forward", -keys.z)


## Presses or lets go of `action` as an input event, as a key does (F's jump goes by its event).
func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


## The point `s` metres along the lane's middle, and the way it runs there.
func _along(s: float) -> Array:
	var run := 0.0
	for i in range(1, lane.line.size()):
		var seg := lane.line[i].distance_to(lane.line[i - 1])
		if run + seg >= s:
			return [lane.line[i - 1].lerp(lane.line[i], (s - run) / seg), (lane.line[i] - lane.line[i - 1]).normalized()]
		run += seg
	return [lane.line[-1], (lane.line[-1] - lane.line[-2]).normalized()]


func _off_middle(p: Vector2) -> float:
	return ChaseLane._line_dist(p, lane.line)


func _path_length(path: PackedVector3Array) -> float:
	var length := 0.0
	for i in range(1, path.size()):
		length += path[i].distance_to(path[i - 1])
	return length


func _run() -> void:
	await _wait(30)
	camp = level.get("campsite")
	forest = level.get("forest")
	player = level.get("player")
	lane = forest.lane
	camp.cones_on = false
	var way := (ChaseLane.PADDOCK_TO - ChaseLane.PADDOCK_FROM).normalized()
	var right := Vector2(-way.y, way.x)
	var gap: Vector2 = lane.gap_at
	var gate := gap - right * (ChaseLane.PADDOCK_OUT - ChaseLane.GATE * 0.5)

	# Where it runs.
	var bridge: Vector2 = forest.bridges[1][0]
	var past_edge: float = lane.line[0].distance_to(Forest.CAMP) - camp.CAMP_ZONE
	_check("it runs from just past the camp's east edge (%.1f m out) over the east footbridge to the chase's end"
		% past_edge, past_edge > 0.5 and past_edge < 3.0 and _off_middle(bridge) < 0.05
		and lane.line[-1].distance_to(CampFinale.EXIT) < 0.01, "%.2f m off the bridge's middle, ends %.2f m from EXIT"
		% [_off_middle(bridge), lane.line[-1].distance_to(CampFinale.EXIT)])
	# Nothing of the forest's in it, nor of the camp's: no solid thing on layer 1 but the footbridge's rails, no trunk.
	var in_it := []
	for node in level.find_children("*", "CollisionShape3D", true, false):
		var shape := node as CollisionShape3D
		var body := shape.get_parent() as StaticBody3D
		if body == null or body.collision_layer & 1 == 0 or shape.shape is WorldBoundaryShape3D:
			continue
		var p := _v2(shape.global_position)
		if lane.has(p) and p.distance_to(bridge) > ChaseLane.DECK_END + 0.4:
			in_it.append("%s at (%.1f, %.1f)" % [shape.shape.get_class(), p.x, p.y])
	for tree: Dictionary in forest.climbable:
		if lane.has(_v2(tree.base), 0.3):
			in_it.append("a climbable trunk at %s" % tree.base)
	_check("nothing grows or lies in it: no solid thing but the footbridge's rails, no trunk", in_it.is_empty(), in_it)
	_check("its fences are on the water's layer, which he and the people run into; its gap on its own (GAP_LAYER), "
		+ "which the people run into, and he does but while he's sneaking", lane.barrier.collision_layer
		== Forest.WATER_LAYER and lane.squeeze.collision_layer == ChaseLane.GAP_LAYER
		and ChaseLane.GAP_LAYER == Player.GAP_LAYER and player.collision_mask & Forest.WATER_LAYER
		and player.collision_mask & ChaseLane.GAP_LAYER and camp.camper.collision_mask & ChaseLane.GAP_LAYER
		and camp.camper.collision_mask & Forest.WATER_LAYER, "fences %d, gap %d, his mask %d, the camper's %d"
		% [lane.barrier.collision_layer, lane.squeeze.collision_layer, player.collision_mask, camp.camper.collision_mask])

	# Its fences hold him in.
	var at: Array = _along(8.0)
	var side: Vector2 = Vector2(-at[1].y, at[1].x)
	await _stand(at[0], at[0] + side)
	_move(side)
	await _wait(_secs(2.0))
	_move(Vector2.ZERO)
	var off := _off_middle(_v2(player.global_position))
	_check("walking at its east fence for 2 s, he's stopped at it, still in it (%.2f m from its middle)" % off,
		off > ChaseLane.HALF - 0.5 and off < ChaseLane.HALF, player.global_position)
	await _stand(at[0] - side * 0.6, at[0] - side * 2.0)
	_move(-side)
	Input.action_press("run")
	var top := 0.0
	for k in 4:
		_event("jump", true)
		for i in _secs(0.45):
			await physics_frame
			top = maxf(top, player.global_position.y)
		_event("jump", false)
		await _wait(_secs(0.3))
	_move(Vector2.ZERO)
	Input.action_release("run")
	await _wait(_secs(0.5))
	off = _off_middle(_v2(player.global_position))
	_check("running and jumping (F held) at its west fence, up to %.2f m, he doesn't get over it (%.2f m from its "
		% [top, off] + "middle)", top > 0.4 and off < ChaseLane.HALF, player.global_position)
	# Where the forest's path crosses it: a shut gate in each fence; walking along the path at it from outside, stopped.
	var path: PackedVector2Array = forest._fork_east
	var cross := Vector2.INF
	for i in range(1, path.size()):
		if _off_middle(path[i]) < 0.3:
			cross = path[i]
			break
	var outside := Vector2.INF
	for i in range(1, path.size()):
		if path[i].x > cross.x + 3.5:
			outside = path[i]
			break
	await _stand(outside, cross)
	_move(cross - outside)
	await _wait(_secs(2.5))
	_move(Vector2.ZERO)
	off = _off_middle(_v2(player.global_position))
	_check("where the forest's path crosses it, a shut gate in each fence (%d); walking along the path at it from "
		% lane.gates + "outside for 2.5 s, he's stopped at the fence (%.2f m from its middle)" % off, lane.gates == 2
		and off > ChaseLane.HALF and off < ChaseLane.HALF + 0.6, player.global_position)

	# The broken board: upright, stopped; sneaking, under it.
	await _stand(gap - way * 1.0, gap + way)
	_move(way)
	await _wait(_secs(2.0))
	_move(Vector2.ZERO)
	var past := (_v2(player.global_position) - gap).dot(way)
	_check("upright, walking at the broken board for 2 s, it stops him (%.2f m short of it)" % -past, past < 0.0,
		player.global_position)
	Input.action_press("sneak")
	await _wait(2)
	_move(way)
	var through := -1.0
	for i in _secs(4.0):
		await physics_frame
		if through < 0.0 and (_v2(player.global_position) - gap).dot(way) > 0.5:
			through = i / float(Engine.physics_ticks_per_second)
	_move(Vector2.ZERO)
	Input.action_release("sneak")
	past = (_v2(player.global_position) - gap).dot(way)
	_check("sneaking (Ctrl held), he squeezes under it, through in %.2f s (%.2f m past it), still in the lane"
		% [through, past], through > 0.0 and past > 0.5 and lane.has(_v2(player.global_position)),
		player.global_position)
	var markers := get_nodes_in_group("squeeze")
	_check("its Ctrl is shown from a node at the gap (camp_input.gd, within %.1f m of it)" % ChaseLane.PROMPT_NEAR,
		markers.size() == 1 and _v2((markers[0] as Node3D).global_position).distance_to(gap) < 0.05, markers.size())

	# The walkways: down the lane from the camp to its end; across the board only round by the gate.
	var map: RID = player.get_world_3d().navigation_map
	var down := NavigationServer3D.map_get_path(map, _v3(Forest.CAMP), _v3(CampFinale.EXIT), true)
	var strays := 0
	var after_mouth := false
	for p in down:
		if not after_mouth:
			after_mouth = _v2(p).distance_to(ChaseLane.MOUTH) < 2.0 or lane.has(_v2(p))
			continue
		if not lane.has(_v2(p), 0.4):
			strays += 1
	_check("the campers' walkways run down it from the camp's middle to its end (%.1f m), every turn of the way past "
		% _path_length(down) + "its mouth in it", down.size() > 1 and _v2(down[-1]).distance_to(CampFinale.EXIT) < 0.6
		and strays == 0, "ends %.2f m from EXIT, %d turns out of it" % [_v2(down[-1]).distance_to(CampFinale.EXIT) if
			down.size() > 0 else INF, strays])
	var round := NavigationServer3D.map_get_path(map, _v3(gap - way * 1.5), _v3(gap + way * 1.5), true)
	var by_gate := INF
	for p in round:
		by_gate = minf(by_gate, _v2(p).distance_to(gate))
	_check("from one side of the broken board to the other, the walkways go round by the paddock's gate: %.1f m, not "
		% _path_length(round) + "3 m", by_gate < 0.8 and _path_length(round) > 9.0, "%.2f m from the gate" % by_gate)

	# A man chasing him from right across the board: not caught through it; round by the gate, caught on the far side.
	var man: CampPerson = null
	for p: CampPerson in camp.people:
		if p.name == "lowpoly_man":
			man = p
	await _stand(gap + way * 0.35, gap + way * 3.0)
	man.global_position = _v3(gap - way * 0.45)
	man.reset_physics_interpolation()
	man.pursue(0.0)
	var caught_across := false
	var caught_at := -1.0
	var nearest_gate := INF
	for i in _secs(9.0):
		await physics_frame
		var his: float = (_v2(man.global_position) - gap).dot(way)
		nearest_gate = minf(nearest_gate, _v2(man.global_position).distance_to(gate))
		if player.call("is_hopping"):
			if his < 0.0:
				caught_across = true
			if caught_at < 0.0:
				caught_at = i / float(Engine.physics_ticks_per_second)
			break
	man.stand_down()
	_check("a man chasing him from right across the board (0.8 m off) can't catch him through it, and goes round by "
		+ "the gate (%.2f m from its middle)" % nearest_gate, not caught_across
		and nearest_gate < 0.8, "caught across %s" % caught_across)
	_check("round by the gate, he catches him on the far side (%.1f s on)" % caught_at, caught_at > 2.0
		and not caught_across, caught_at)

	# The moth's way from the camp: down the lane.
	var moth_way: PackedVector2Array = lane.way_from(Vector2(53.0, 3.0))
	var off_way := 0
	for i in range(1, moth_way.size()):
		if not lane.has(moth_way[i]):
			off_way += 1
	_check("from the camp, the moth's way runs down the lane to its end (%d turns, %d out of it)"
		% [moth_way.size() - 1, off_way], off_way == 0 and moth_way[-1].distance_to(CampFinale.EXIT) < 0.01,
		moth_way[-1])

	# Its end (since 30 Nov 2026, the highway's phase 1): a farm gate in the forest's east hedge, shut outside the chase.
	var length := 0.0
	for i in range(1, lane.line.size()):
		length += lane.line[i].distance_to(lane.line[i - 1])
	var out: Vector2 = lane.end_dir()
	var short_of: Array = _along(length - 3.0)
	# Down first from the leap the man's catch sent him on: a leap carries on from where it was.
	for i in _secs(3.0):
		if not player.call("is_hopping"):
			break
		await physics_frame
	await _stand(short_of[0], ChaseLane.END)
	_move(out)
	await _wait(_secs(2.5))
	_move(Vector2.ZERO)
	var short := (ChaseLane.END - _v2(player.global_position)).dot(out)
	_check("its end is a farm gate in the forest's east hedge (in its wall's line, x %.1f), shut outside the chase: " % ChaseLane.END.x
		+ "walking at it, he's stopped (%.2f m short of it)" % short, not lane.gate_open and short > 0.0 and short < 0.6
		and absf(ChaseLane.END.x - (Forest.REACH.end.x + 0.2)) < 0.01, player.global_position)
	# Opened as for the chase: out through the hedge's gap, nothing in it; slammed: no way back in.
	lane.open_gate()
	await _wait(_secs(1.5))
	_move(out)
	await _wait(_secs(3.0))
	_move(Vector2.ZERO)
	var beyond := (_v2(player.global_position) - ChaseLane.END).dot(out)
	_check("opened (as for the cake's chase), he walks out through the gap in the hedge, nothing in it (%.2f m past it)"
		% beyond, lane.gate_open and beyond > 2.0, player.global_position)
	lane.slam_gate()
	await _wait(_secs(1.0))
	_move(-out)
	await _wait(_secs(3.0))
	_move(Vector2.ZERO)
	beyond = (_v2(player.global_position) - ChaseLane.END).dot(out)
	_check("slammed shut, he can't come back in: walking at it from outside, he's stopped (%.2f m past it)" % beyond,
		lane.gate_slammed and not lane.gate_open and beyond > 0.0, player.global_position)

	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _checks, _failed])
	quit(1 if _failed > 0 else 0)

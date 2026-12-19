extends SceneTree
## The check for the cake's chase's run downhill (scripts/chase_lane.gd; CHANGE-BRIEF.md's revision of 14 Dec 2026, "the
## cake's chase runs downhill to the road's lights", its rules R1 to R6 and R10, and its revision of the same day, "the
## trunk raised to 0.6 m"), and its revision of 16 Dec 2026, "the men climb the stone, and he rolls down to the road",
## its D1 to D4. The real level at the developer menu's "free" point, the campers' sight off, through real input (the
## move keys, F, Ctrl):
##   - where it runs: from just past the camp's east edge over the east footbridge, down the gully to the lip in the
##     forest's east hedge's line; its ground, flat to FALL_FROM, falling to the lip, then the bank, solid where it's
##     drawn; nothing of the forest's in it; its fences and walls on the water's layer, the trunk's gap on its own; from
##     the mouth to the footbridge, its fences' colliders where the fenced lane's were, the two shut gates' among them;
##   - walking, or running and jumping, at its fences, where they meet the gully's walls, at the gully's walls past its
##     bend, and at its left wall beside the stone (where the way round was till 16 Dec 2026), he stays in it; where the
##     forest's path crosses the fences, a shut gate in each, and walking along the path at them from outside, he's
##     stopped (R1, R2);
##   - upright, the stone (the code's trunk) stops him; sneaking, he squeezes under it; its Ctrl is there to show (R3);
##   - the campers' walkways run down it from the camp to the lip and stop there (R4), and from one side of the stone
##     to the other run straight through its gap, with no way round (D1); a man chasing him from right across the stone
##     can't catch him through it: he's stuck at it, then climbs over it, and catches him on the far side (D2);
##   - since 16 Dec 2026 (CHANGE-BRIEF.md's revision "caught, he keeps the beanie, and never leaps through a wall"),
##     caught pressed to a wall, by its fences and down the gully past its bend, each side, the leap away from the man
##     never takes him through it: he lands in the run (R1);
##   - the lip's edge (R5) and the bank (R6): outside the chase he's stopped at the edge; a man chasing him from it, him
##     at the bank's foot, stays up and can't catch him over it; on the verge he can't get back up the bank. Then the
##     chase as the finale has it (camp_finale.gd: the camper's beanie thrown off, fetched by him, the chase started):
##     the moth's way runs down the run, under the trunk, to the lip and on along the verge, ducking under the trunk
##     (R10); left at the lip, the beanie stays up; without it, he's stopped at the edge; with it on his head, past
##     the gully's bend he rolls on his own, the keys held (D3; till CHANGE-BRIEF.md's revision "the roll starts at the
##     gully's bend", the slope's top), down the gully, over the lip and down the bank onto the verge, never outside
##     its walls and never caught (D4).
## Run it headless from the project folder:
##   bash scripts/run-test.sh test_chase_lane.gd 60 300
## (also at 30 and 144). It prints each check and quits with exit code 0 if every check passes, 1 if not.
## Written by Claude Code on 30 Nov 2026 for the fenced lane, and rewritten on 14 Dec 2026 for the run downhill. The
## fenced lane's check, with its paddock, its broken board and its farm gate, is at d335553.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const CampFinale := preload("res://scripts/camp_finale.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")
const Forest := preload("res://scripts/forest.gd")
const Player := preload("res://scripts/player.gd")
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## R2: the fenced lane's fences' colliders from the mouth to the east footbridge's south end, read off its build at
## d335553 on 14 Dec 2026, each [x, z, yaw (degrees), length (m)]: all of them SOLID_TALL tall and SOLID_THICK thick,
## their middles SOLID_TALL / 2 up. They stay where they are, whatever the fences look like.
const TO_BRIDGE_SOLIDS := [
	[55.847, -0.454, -25.97, 1.020], [56.698, -1.199, 64.65, 2.204], [57.632, -3.061, 62.08, 2.203],
	[58.689, -4.854, 56.88, 2.204], [59.353, 1.254, 154.03, 1.020], [59.373, 0.161, 64.67, 2.103],
	[59.861, -6.576, 54.67, 2.204], [60.259, -1.611, 62.17, 2.102], [61.085, -8.262, 53.36, 2.204],
	[61.267, -3.315, 56.65, 2.102], [62.256, -9.976, 57.95, 2.191], [62.386, -4.952, 54.62, 2.103],
	[63.229, -11.784, 65.55, 2.165], [63.553, -6.554, 53.22, 2.102], [64.706, -8.164, 55.58, 2.099],
	[65.355, -11.836, 105.52, 2.100], [65.442, -9.931, 79.44, 2.055],
]

var level: Node
var camp: Node
var forest: Forest
var lane: ChaseLane
var finale: Node
var player: CharacterBody3D
var _checks := 0
var _failed := 0


func _initialize() -> void:
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The chase's run downhill: the real level at the developer menu's \"free\" point, %d physics ticks a second"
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


## A point (x, z) on the ground, `y` over it.
static func _g(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y + ChaseLane.height(p), p.y)


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## Puts him at `at` (x, z) on the ground, facing `toward`, still.
func _stand(at: Vector2, toward: Vector2) -> void:
	player.call("place", _g(at, 0.02))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(2)


## Holds the move keys that point him along `way` (x, z) on the ground (turned by the camera's yaw); ZERO lets go.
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


## Presses or lets go of `action` as an input event, as a key does (F's jump goes by its event).
func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


## The point `s` metres along the run's middle, and the way it runs there.
func _along(s: float) -> Array:
	var run := 0.0
	for i in range(1, lane.line.size()):
		var seg := lane.line[i].distance_to(lane.line[i - 1])
		if run + seg >= s:
			return [lane.line[i - 1].lerp(lane.line[i], (s - run) / seg), (lane.line[i] - lane.line[i - 1]).normalized()]
		run += seg
	return [lane.line[-1], (lane.line[-1] - lane.line[-2]).normalized()]


## To the right of the way `d` (x, z) runs, as the run's offsets are (chase_lane.gd `_at`).
static func _right(d: Vector2) -> Vector2:
	return Vector2(-d.y, d.x)


func _off_middle(p: Vector2) -> float:
	return ChaseLane._line_dist(p, lane.line)


func _path_length(path: PackedVector3Array) -> float:
	var length := 0.0
	for i in range(1, path.size()):
		length += path[i].distance_to(path[i - 1])
	return length


## How high he is over the ground under him.
func _over_ground() -> float:
	return player.global_position.y - ChaseLane.height(_v2(player.global_position))


## True if the segment from `a` to `b` crosses `path` (x, z).
static func _crosses(a: Vector2, b: Vector2, path: PackedVector2Array) -> bool:
	for i in range(1, path.size()):
		if Geometry2D.segment_intersects_segment(a, b, path[i - 1], path[i]) != null:
			return true
	return false


## Put somewhere (`_stand`) while something loose touches him, it's thrown as fast as he moved there (a teleport, to
## the physics): so, the beanie within reach of him, he first walks away from it for 0.6 s.
func _clear_of(body: Node3D) -> void:
	var off := _v2(player.global_position) - _v2(body.global_position)
	if off.length() > 0.8:
		return
	_move(off if off.length() > 0.01 else Vector2.LEFT)
	await _wait(_secs(0.6))
	_move(Vector2.ZERO)
	await _wait(2)


## Walks him from `at`, the run's middle, at its side `toward` (x, z) for 2 s; or, `jumping`, from 0.6 m that way runs
## at it with F pressed four times. Then [how far from the run's middle he is, the highest he got over the ground].
func _at_wall(at: Vector2, toward: Vector2, jumping: bool) -> Array:
	await _stand(at + toward * (0.6 if jumping else 0.0), at + toward * 2.0)
	_move(toward)
	var top := 0.0
	if jumping:
		Input.action_press("run")
		for k in 4:
			_event("jump", true)
			for i in _secs(0.45):
				await physics_frame
				top = maxf(top, _over_ground())
			_event("jump", false)
			await _wait(_secs(0.3))
		Input.action_release("run")
	else:
		await _wait(_secs(2.0))
	_move(Vector2.ZERO)
	await _wait(_secs(0.5))
	return [_off_middle(_v2(player.global_position)), top]


func _run() -> void:
	await _wait(30)
	camp = level.get("campsite")
	forest = level.get("forest")
	player = level.get("player")
	finale = level.get("finale")
	lane = forest.lane
	camp.cones_on = false
	var home := {}
	for person: CampPerson in camp.people:
		home[person] = person.global_position
	var out: Vector2 = lane.end_dir()
	var bridge: Vector2 = forest.bridges[1][0]
	var deck: Vector2 = (forest.bridges[1][1] as Vector2).normalized()
	if deck.y < 0.0:
		deck = -deck
	var south_end := bridge + deck * ChaseLane.DECK_END
	var verge_y := -ChaseLane.FALL - ChaseLane.BANK

	# Where it runs.
	var past_edge: float = lane.line[0].distance_to(Forest.CAMP) - camp.CAMP_ZONE
	_check("it runs from just past the camp's east edge (%.1f m out) over the east footbridge, down the gully to the lip "
		% past_edge + "in the forest's east hedge's line (x %.1f), where the chase ends" % ChaseLane.END.x,
		past_edge > 0.5 and past_edge < 3.0 and _off_middle(bridge) < 0.05
		and lane.line[-1].distance_to(ChaseLane.END) < 0.01 and CampFinale.EXIT == ChaseLane.END
		and absf(ChaseLane.END.x - (Forest.REACH.end.x + 0.2)) < 0.01,
		"%.2f m off the bridge's middle, ends %.2f m from the lip" % [_off_middle(bridge),
		lane.line[-1].distance_to(ChaseLane.END)])
	# Its ground: down its middle from the mouth to the lip (but on the footbridge), and down the bank's face and along
	# the verge past it, what he stands on is at the height it's drawn at (chase_lane.gd `height`).
	var space := player.get_world_3d().direct_space_state
	var spots := PackedVector2Array()
	for p in lane.line:
		if p.distance_to(bridge) > ChaseLane.DECK_END + 0.4:
			spots.append(p)
	for k in 17:
		spots.append(ChaseLane.END + out * (0.1 + 0.25 * k))
	var worst := 0.0
	var flat_worst := 0.0
	var other := []
	for p in spots:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, 5.0, p.y),
			Vector3(p.x, -10.0, p.y), 1))
		if hit.is_empty() or hit.collider != forest.ground_body:
			other.append(p)
			continue
		worst = maxf(worst, absf(hit.position.y - ChaseLane.height(p)))
		if p.x <= ChaseLane.FALL_FROM:
			flat_worst = maxf(flat_worst, absf(hit.position.y))
	_check("its ground: flat to x %.0f, falling %.0f m to the lip, then the bank's %.1f m down to the verge; solid at the "
		% [ChaseLane.FALL_FROM, ChaseLane.FALL, ChaseLane.BANK] + "height it's drawn at under all of it (%d places, within "
		% (spots.size() - other.size()) + "%.4f m; on the flat at 0 within %.4f m)" % [worst, flat_worst],
		other.is_empty() and worst < 0.002 and flat_worst < 0.002
		and ChaseLane.height(Vector2(ChaseLane.FALL_FROM, 0.0)) == 0.0
		and is_equal_approx(ChaseLane.height(Vector2(ChaseLane.LIP, 0.0)), -ChaseLane.FALL)
		and is_equal_approx(ChaseLane.height(Vector2(ChaseLane.LIP + ChaseLane.BANK_FACE, 0.0)), verge_y),
		"%d places on something else: %s" % [other.size(), other.slice(0, 3)])
	# Nothing of the forest's in it, nor of the camp's: nothing solid on the ground's layer but the ground and the
	# footbridge's rails, no tree. The trunk is on the gap's layer and the water's (below).
	var in_it := []
	for node in level.find_children("*", "CollisionShape3D", true, false):
		var shape := node as CollisionShape3D
		var body := shape.get_parent() as StaticBody3D
		if body == null or body == forest.ground_body or body.collision_layer & 1 == 0:
			continue
		var p := _v2(shape.global_position)
		if lane.has(p) and p.distance_to(bridge) > ChaseLane.DECK_END + 0.4:
			in_it.append("%s at (%.1f, %.1f)" % [shape.shape.get_class(), p.x, p.y])
	for tree: Dictionary in forest.climbable:
		if lane.has(_v2(tree.base), 0.3):
			in_it.append("a climbable trunk at %s" % tree.base)
	_check("nothing grows or lies in it: nothing solid on the ground's layer but the ground and the footbridge's rails, "
		+ "no tree", in_it.is_empty(), in_it)
	_check("its fences, the gully's walls and the trunk's sides are on the water's layer, which he and the people run "
		+ "into; the trunk's gap on its own (GAP_LAYER), which the people run into, and he does but while he's sneaking",
		lane.barrier.collision_layer == Forest.WATER_LAYER and lane.squeeze.collision_layer == ChaseLane.GAP_LAYER
		and ChaseLane.GAP_LAYER == Player.GAP_LAYER and player.collision_mask & Forest.WATER_LAYER
		and player.collision_mask & ChaseLane.GAP_LAYER and camp.camper.collision_mask & ChaseLane.GAP_LAYER
		and camp.camper.collision_mask & Forest.WATER_LAYER, "fences %d, gap %d, his mask %d, the camper's %d"
		% [lane.barrier.collision_layer, lane.squeeze.collision_layer, player.collision_mask, camp.camper.collision_mask])
	# R2: from the mouth to the footbridge, its fences' colliders are the fenced lane's, whatever the fences look like.
	var mine: Array[CollisionShape3D] = []
	for node in lane.barrier.get_children():
		var shape := node as CollisionShape3D
		if shape and shape.global_position.z > south_end.y:
			mine.append(shape)
	var moved := []
	for want: Array in TO_BRIDGE_SOLIDS:
		var found := false
		for shape: CollisionShape3D in mine:
			var box := shape.shape as BoxShape3D
			var yaw := rad_to_deg(shape.global_basis.get_euler().y)
			if box and Vector2(shape.global_position.x - want[0], shape.global_position.z - want[1]).length() < 0.002 \
					and absf(fposmod(yaw - want[2] + 90.0, 180.0) - 90.0) < 0.02 and absf(box.size.x - want[3]) < 0.002 \
					and absf(box.size.y - ChaseLane.SOLID_TALL) < 0.001 and absf(box.size.z - ChaseLane.SOLID_THICK) < 0.001 \
					and absf(shape.global_position.y - ChaseLane.SOLID_TALL * 0.5) < 0.002:
				found = true
				break
		if not found:
			moved.append(Vector2(want[0], want[1]))
	var gate_bays := 0
	for shape: CollisionShape3D in mine:
		var half: Vector3 = shape.global_basis.x * (shape.shape as BoxShape3D).size.x * 0.5
		if _crosses(_v2(shape.global_position - half), _v2(shape.global_position + half), forest._fork_east):
			gate_bays += 1
	_check("from the mouth to the footbridge, its fences' %d colliders are where the fenced lane's were (d335553), to "
		% mine.size() + "the millimetre, the two shut gates' bays (%d) among them" % gate_bays,
		mine.size() == TO_BRIDGE_SOLIDS.size() and moved.is_empty() and gate_bays == 2 and lane.gates == 2,
		"%d not where they were: %s" % [moved.size(), moved])

	# R1: its fences hold him in.
	var at: Array = _along(8.0)
	var side: Vector2 = _right(at[1])
	var got: Array = await _at_wall(at[0], side, false)
	_check("walking at its east fence for 2 s, he's stopped at it, still in it (%.2f m from its middle)" % got[0],
		got[0] > ChaseLane.HALF - 0.5 and got[0] < ChaseLane.HALF, player.global_position)
	got = await _at_wall(at[0], -side, true)
	_check("running and jumping (F held) at its west fence, up to %.2f m, he doesn't get over it (%.2f m from its "
		% [got[1], got[0]] + "middle)", got[1] > 0.4 and got[0] < ChaseLane.HALF, player.global_position)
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
	var off := _off_middle(_v2(player.global_position))
	_check("where the forest's path crosses it, a shut gate in each fence (%d); walking along the path at it from "
		% lane.gates + "outside for 2.5 s, he's stopped at the fence (%.2f m from its middle)" % off, lane.gates == 2
		and off > ChaseLane.HALF and off < ChaseLane.HALF + 0.6, player.global_position)
	# R1: where the fences meet the gully's walls, each side, walking and jumping.
	var join: Array = _along(lane.gully_s)
	var most := 0.0
	var top := 0.0
	for sgn: float in [1.0, -1.0]:
		for jumping: bool in [false, true]:
			got = await _at_wall(join[0], _right(join[1]) * sgn, jumping)
			most = maxf(most, got[0])
			top = maxf(top, got[1])
	_check("where the fences meet the gully's walls (%.0f m past the footbridge), walking at each side for 2 s, and "
		% ChaseLane.FENCE_ON + "running and jumping at each (up to %.2f m), he stays in it (%.2f m from its middle at "
		% [top, most] + "most)", top > 0.4 and most < ChaseLane.HALF, player.global_position)
	# R1: down the gully past its bend, on the slope, each wall; and beside the stone, its left wall, where the way round
	# went out through the bank till 16 Dec 2026.
	var low: Array = _along(lane.end_s - 4.0)
	most = 0.0
	top = 0.0
	for sgn: float in [1.0, -1.0]:
		for jumping: bool in [false, true]:
			got = await _at_wall(low[0], _right(low[1]) * sgn, jumping)
			most = maxf(most, got[0])
			top = maxf(top, got[1])
	var by_gap: Array = _along(lane.trunk_s - 2.0)
	var left_side: Vector2 = _right(by_gap[1]) * ChaseLane.LEFT
	await _stand(by_gap[0], by_gap[0] + left_side)
	_move(left_side)
	Input.action_press("run")
	await _wait(_secs(3.0))
	Input.action_release("run")
	_move(Vector2.ZERO)
	await _wait(_secs(0.5))
	var left_out: float = (_v2(player.global_position) - by_gap[0]).dot(left_side)
	_check("down the gully past its bend, on the slope, walking at each wall and running and jumping at each (up to "
		+ "%.2f m), he stays in it (%.2f m from its middle at most); beside the stone, running at its left wall, where "
		% [top, most] + "the way round went out till 16 Dec 2026, it stops him (%.2f m out, its wall at %.2f m)"
		% [left_out, ChaseLane.HALF], top > 0.4 and most < ChaseLane.HALF and left_out < ChaseLane.HALF,
		player.global_position)

	# R3: the stone (the code's trunk). Upright, stopped; sneaking, under it.
	var way: Vector2 = (_along(lane.trunk_s)[1] as Vector2)
	var gap: Vector2 = lane.gap_at
	await _stand(gap - way * 1.0, gap + way)
	_move(way)
	await _wait(_secs(2.0))
	_move(Vector2.ZERO)
	var past := (_v2(player.global_position) - gap).dot(way)
	_check("upright, walking at the stone for 2 s, it stops him (%.2f m short of its middle)" % -past, past < 0.0,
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
	_check("sneaking (Ctrl held), he squeezes under it, through in %.2f s (%.2f m past it), still in the run"
		% [through, past], through > 0.0 and past > 0.5 and lane.has(_v2(player.global_position)),
		player.global_position)
	var markers := get_nodes_in_group("squeeze")
	_check("its Ctrl is shown from a node at the gap (camp_input.gd, within %.1f m of it)" % ChaseLane.PROMPT_NEAR,
		markers.size() == 1 and _v2((markers[0] as Node3D).global_position).distance_to(gap) < 0.05, markers.size())

	# R4: the walkways, down it from the camp to the lip and no further.
	var map: RID = player.get_world_3d().navigation_map
	var down := NavigationServer3D.map_get_path(map, _g(Forest.CAMP), _g(ChaseLane.END), true)
	var strays := 0
	var after_mouth := false
	for p in down:
		if not after_mouth:
			after_mouth = _v2(p).distance_to(ChaseLane.MOUTH) < 2.0 or lane.has(_v2(p))
			continue
		if not lane.has(_v2(p), 0.4):
			strays += 1
	var below := NavigationServer3D.map_get_path(map, _g(Forest.CAMP), _g(ChaseLane.END + out * 2.0), true)
	var down_end: Vector3 = down[-1] if down.size() > 0 else Vector3(INF, INF, INF)
	var below_end: Vector3 = below[-1] if below.size() > 0 else Vector3(INF, -INF, INF)
	_check("the campers' walkways run down it from the camp's middle to the lip (%.1f m), every turn of the way past its "
		% _path_length(down) + "mouth in it; asked for the verge below, they stop at the lip too, never down the bank",
		down.size() > 1 and _v2(down_end).distance_to(ChaseLane.END) < 0.8 and not lane.past_lip(_v2(down_end))
		and strays == 0 and below.size() > 1 and not lane.past_lip(_v2(below_end))
		and below_end.y > -ChaseLane.FALL - 0.3, "ends %.2f m from the lip, %d turns out of it; for the verge, ends at %s"
		% [_v2(down_end).distance_to(ChaseLane.END), strays, below_end])
	# D1: from one side of the stone to the other, the walkways run straight through its gap: no way round.
	var through_way := NavigationServer3D.map_get_path(map, _g(gap - way * 1.5), _g(gap + way * 1.5), true)
	var off_middle := 0.0
	for p in through_way:
		off_middle = maxf(off_middle, absf((_v2(p) - gap).dot(_right(way))))
	var through_end: Vector2 = _v2(through_way[-1]) if through_way.size() > 0 else Vector2(INF, INF)
	_check("from one side of the stone to the other, the walkways run straight through its gap, with no way round: "
		+ "%.2f m for 3 m, never more than %.2f m off the gully's middle" % [_path_length(through_way), off_middle],
		through_way.size() > 1 and _path_length(through_way) < 3.3 and off_middle < ChaseLane.GAP * 0.5
		and through_end.distance_to(gap + way * 1.5) < 0.2, "%d turns" % through_way.size())
	# D2: a man chasing him from right across the stone: not caught through it; stuck at it, then over it, and caught
	# on the far side.
	var man: CampPerson = null
	for p: CampPerson in camp.people:
		if p.name == "lowpoly_man":
			man = p
	await _stand(gap + way * 0.35, gap + way * 3.0)
	man.global_position = _g(gap - way * 0.9)
	man.reset_physics_interpolation()
	man.pursue(0.0)
	var caught_across := false
	var caught_at := -1.0
	var stuck_at := -1.0
	var climb_at := -1.0
	var over_at := -1.0
	var man_under := false
	var feet := -INF
	for i in _secs(9.0):
		await physics_frame
		var t := i / float(Engine.physics_ticks_per_second)
		var his: float = (_v2(man.global_position) - gap).dot(way)
		if man.at_the_stone() and stuck_at < 0.0:
			stuck_at = t
		if man.climbing_stone():
			if climb_at < 0.0:
				climb_at = t
			feet = maxf(feet, man.global_position.y - ChaseLane.height(_v2(man.global_position)))
		elif his > 0.0 and his < 0.5 and climb_at < 0.0:
			man_under = true
		if climb_at >= 0.0 and over_at < 0.0 and not man.at_the_stone():
			over_at = t
		if player.call("is_hopping"):
			if his < 0.0:
				caught_across = true
			if caught_at < 0.0:
				caught_at = t
			break
	man.stand_down()
	var stuck_for := climb_at - stuck_at if stuck_at >= 0.0 and climb_at >= 0.0 else -1.0
	var climb_for := over_at - climb_at if climb_at >= 0.0 and over_at >= 0.0 else -1.0
	_check("a man chasing him from right across the stone (1.25 m off) can't catch him through it, and never gets "
		+ "under it: he's stuck at it for %.2f s (at least %.1f), then climbs over it in %.2f s (within %.1f), his feet "
		% [stuck_for, CampPerson.STUCK, climb_for, CampPerson.CLIMB] + "up to %.2f m over the gully's floor" % feet,
		not caught_across and not man_under and stuck_for >= CampPerson.STUCK - 0.02 and climb_for > 0.0
		and climb_for <= CampPerson.CLIMB + 0.05 and feet > ChaseLane.SQUEEZE + 0.3,
		"caught across %s, under %s" % [caught_across, man_under])
	_check("over the stone, he catches him on the far side (%.1f s on, %.1f s after he's over)" % [caught_at, caught_at
		- over_at], caught_at > CampPerson.STUCK + CampPerson.CLIMB and over_at > 0.0 and caught_at >= over_at
		and not caught_across, caught_at)

	# R1, since 16 Dec 2026 (CHANGE-BRIEF.md's revision "caught, he keeps the beanie, and never leaps through a wall"):
	# caught pressed to a wall, the man between him and the run's middle, his leap away from the man never takes him
	# through it. Till then it could (the author's screenshot that day: the men at the gully's bank, him out past it).
	# By its fences, and down the gully past its bend, each side.
	for i in _secs(3.0):
		if not player.call("is_hopping"):
			break
		await physics_frame
	var thrown := 0.0
	var leapt := INF
	var catches := 0
	for along: Array in [_along(8.0), _along(lane.end_s - 4.0)]:
		for sgn: float in [1.0, -1.0]:
			var to_wall: Vector2 = _right(along[1]) * sgn
			var him: Vector2 = along[0] + to_wall * (ChaseLane.HALF - 0.35)
			# Not while he's at the stone (going back over it after the last catch): its climb carries him on along its
			# arc from wherever he's put.
			for i in _secs(CampPerson.STUCK + CampPerson.CLIMB + 1.0):
				if not man.at_the_stone():
					break
				await physics_frame
			await _stand(him, him + to_wall)
			await _wait(2)
			man.global_position = _g(him - to_wall * 0.7)
			man.reset_physics_interpolation()
			man.pursue(0.0)
			var was := _v2(player.global_position)
			var hit := false
			for i in _secs(2.0):
				await physics_frame
				if player.call("is_hopping"):
					hit = true
					break
			man.stand_down()
			for i in _secs(2.0):
				if not player.call("is_hopping"):
					break
				await physics_frame
			if hit:
				catches += 1
			print("  catch at %s side %d: hit %s, man state %d, %.2f m off, landed %.2f m from the middle, leapt %.2f m" % [
				along[0], sgn, hit, man.state, _v2(man.global_position).distance_to(was),
				_off_middle(_v2(player.global_position)), (_v2(player.global_position) - was).length()])
			thrown = maxf(thrown, _off_middle(_v2(player.global_position)))
			leapt = minf(leapt, (_v2(player.global_position) - was).length())
	_check("caught pressed to a wall, the man between him and the run's middle, by its fences and down the gully past "
		+ "its bend, each side (%d catches), his leap away never takes him through it (%.2f m from its middle at most, "
		% [catches, thrown] + "its walls at %.2f m; each leap at least %.2f m)" % [ChaseLane.HALF, leapt],
		catches == 4 and thrown < ChaseLane.HALF and leapt > 0.5, player.global_position)

	# R5: the lip's edge, outside the chase. Down first from the leap the man's catch sent him on.
	for i in _secs(3.0):
		if not player.call("is_hopping"):
			break
		await physics_frame
	await _stand(ChaseLane.END - out * 1.6, ChaseLane.END)
	_move(out)
	await _wait(_secs(2.0))
	_move(Vector2.ZERO)
	var short := (ChaseLane.END - _v2(player.global_position)).dot(out)
	_check("the lip's edge is on its own layer (EDGE_LAYER), which the people run into, and he does but while he holds "
		+ "the beanie: outside the chase, walking at it for 2 s, he's stopped at the top (%.2f m short of it)" % short,
		lane.edge.collision_layer == ChaseLane.EDGE_LAYER and ChaseLane.EDGE_LAYER == Player.EDGE_LAYER
		and player.collision_mask & ChaseLane.EDGE_LAYER and man.collision_mask & ChaseLane.EDGE_LAYER
		and short > 0.0 and short < 0.6 and player.global_position.y > -ChaseLane.FALL - 0.3, player.global_position)
	# A man is always stopped: chasing him from the lip, him at the bank's foot below, near enough on the flat to reach.
	await _stand(ChaseLane.END + out * (ChaseLane.BANK_FACE + 0.15), ChaseLane.END + out * 3.0)
	man.global_position = _g(ChaseLane.END - out * 0.6)
	man.reset_physics_interpolation()
	man.pursue(0.0)
	var man_low := INF
	var man_far := -INF
	var man_near := INF
	var caught := false
	for i in _secs(3.0):
		await physics_frame
		man_low = minf(man_low, man.global_position.y)
		man_far = maxf(man_far, (_v2(man.global_position) - ChaseLane.END).dot(out))
		man_near = minf(man_near, _v2(man.global_position).distance_to(_v2(player.global_position)))
		caught = caught or bool(player.call("is_hopping"))
	man.stand_down()
	_check("a man is always stopped: chasing him from the lip for 3 s, him at the bank's foot below, the man stays up "
		+ "(%.2f m short of the edge at most, never lower than %.2f m) " % [-man_far, man_low] + "and doesn't catch him "
		+ "over it (%.2f m from him on the flat at the nearest)" % man_near, man_far < 0.0
		and man_low > -ChaseLane.FALL - 0.3 and not caught, "caught %s" % caught)
	# R6: on the verge he can't get back up the bank, walking or jumping.
	var foot := ChaseLane.END + out * (ChaseLane.BANK_FACE + 0.8)
	await _stand(foot, foot - out)
	_move(-out)
	await _wait(_secs(2.0))
	var top_y := player.global_position.y
	Input.action_press("run")
	for k in 4:
		_event("jump", true)
		for i in _secs(0.45):
			await physics_frame
			top_y = maxf(top_y, player.global_position.y)
		_event("jump", false)
		await _wait(_secs(0.3))
	_move(Vector2.ZERO)
	Input.action_release("run")
	await _wait(_secs(0.5))
	_check("on the verge he can't get back up: walking at the bank for 2 s, then running and jumping at it (up to %.2f m "
		% (top_y - verge_y) + "over the verge), he stays below (%.2f m out from the lip)" % (_v2(player.global_position)
		- ChaseLane.END).dot(out), top_y < verge_y + 1.0 and player.global_position.y < verge_y + 0.3
		and lane.past_lip(_v2(player.global_position)), player.global_position)

	# The chase, as the finale has it (camp_finale.gd): the camper's beanie thrown off, he fetches it, the chase starts.
	# The man sent down the run above goes back where he was first, in the camp, as the others are.
	man.global_position = home[man]
	man.reset_physics_interpolation()
	man.stand_down()
	finale.call("_throw_beanie")
	var beanie: RigidBody3D = finale.get("beanie")
	await _wait(_secs(1.0))
	var lay := beanie.global_position
	player.call("place", Vector3(lay.x + 2.0, 0.02, lay.z + 1.5))
	await _wait(2)
	player.input_locked = true
	player.fetch(beanie)
	for i in _secs(7.0):
		await physics_frame
		if player.held == beanie:
			break
	player.input_locked = false
	finale.call("_start_chase")
	await _wait(2)
	# R10: the moth's way, from him down the run, under the trunk, to the lip and on along the verge.
	var moths: Node = finale.get("moths")
	var mway: PackedVector2Array = moths.get("_way")
	var ceiling: Callable = moths.get("_ceiling")
	var off_run := 0
	for i in range(1, mway.size() - 1):
		if not lane.has(mway[i]):
			off_run += 1
	var under := INF
	for i in mway.size() - 1:
		under = minf(under, gap.distance_to(Geometry2D.get_closest_point_to_segment(gap, mway[i], mway[i + 1])))
	var on_verge := (mway[-1] - ChaseLane.END).dot(out) if mway.size() > 1 else -INF
	_check("he's fetched the beanie and the chase is on: the moth's way runs from him down the run (%d turns, %d out of "
		% [mway.size() - 1, off_run] + "it), under the trunk (%.2f m off its gap's middle), to the lip and on along the "
		% under + "verge, %.1f m past the lip; and it ducks under the trunk (the run's ceiling)" % on_verge,
		player.held == beanie and int(finale.get("phase")) == CampFinale.Phase.CHASE and bool(moths.call("guiding"))
		and off_run == 0 and under < 0.1 and mway.size() > 2 and mway[-2].distance_to(ChaseLane.END) < 0.01
		and absf(on_verge - (ChaseLane.BANK_FACE + CampFinale.AWAY_PAST)) < 0.01 and ceiling.is_valid()
		and ceiling.get_object() == lane and ceiling.get_method() == &"ceiling",
		mway[-1] if mway.size() > 0 else "no way")
	# R5: left at the lip in the chase, the beanie stays up. (Since 16 Dec 2026, "the men climb the stone, and he rolls
	# down to the road", D3: in the chase with it on his head, past the gully's bend he rolls, so he can't stand at the lip
	# with it and let go of it there. It's let go of in the camp and put down at the lip, 0.3 m short of it, him beside
	# it; till then he let go of it at the lip, standing 0.3 m short of it.)
	player.call("drop")
	await _wait(2)
	await _clear_of(beanie)
	await _stand(ChaseLane.END - out * 1.4 + _right(out) * 0.9, ChaseLane.END)
	beanie.linear_velocity = Vector3.ZERO
	beanie.angular_velocity = Vector3.ZERO
	beanie.global_position = _g(ChaseLane.END - out * 0.3, 0.15)
	beanie.reset_physics_interpolation()
	var fell := false
	var back_at := -1.0
	for i in _secs(4.0):
		await physics_frame
		if beanie.global_position.y < -ChaseLane.FALL - ChaseLane.BANK * 0.5:
			fell = true
		elif fell and back_at < 0.0:
			back_at = i / float(Engine.physics_ticks_per_second)
	var stays := beanie.global_position.y > -ChaseLane.FALL - 0.3 and not lane.past_lip(_v2(beanie.global_position))
	var apart := _v2(beanie.global_position).distance_to(_v2(player.global_position))
	_check("in the chase, left at the lip (0.3 m short of it), the beanie stays up: %s, and 4 s on it's at the top"
		% ("it went down the bank and was put back at the top %.2f s after it was let go of, clear of him (%.2f m off)"
		% [back_at, apart] if fell else "it never went down"), player.held == null and stays
		and (not fell or back_at > 0.0 and apart > 0.6), beanie.global_position)
	# R5: in the chase without it, he's stopped at the edge (0.9 m to the side of the lip's middle away from it).
	var across: Vector2 = _right(out) * (-1.0 if (_v2(beanie.global_position) - ChaseLane.END).dot(_right(out)) > 0.0
		else 1.0)
	await _clear_of(beanie)
	await _stand(ChaseLane.END - out * 1.6 + across * 0.9, ChaseLane.END + across * 0.9)
	_move(out)
	await _wait(_secs(2.0))
	_move(Vector2.ZERO)
	short = (ChaseLane.END - _v2(player.global_position)).dot(out)
	_check("in the chase without it, walking at the lip's edge for 2 s, he's stopped at the top (%.2f m short of it)"
		% short, player.held == null and short > 0.0 and short < 0.6
		and player.global_position.y > -ChaseLane.FALL - 0.3, player.global_position)
	# D3 and D4 (CHANGE-BRIEF.md, 16 Dec 2026, "the men climb the stone, and he rolls down to the road", in place of R5's
	# "with it, over the edge and down the bank onto the verge"): with it on his head, short of the gully's bend, he runs
	# on down the run; on the tick he passes it (chase_lane.gd `bend_s`) he loses his footing and rolls on his own, the
	# keys held, down the gully, over the lip and down the bank onto the verge, never outside its walls and never
	# caught. Since 16 Dec 2026 (CHANGE-BRIEF.md's revision "the roll starts at the gully's bend"), he starts 5 m short
	# of the bend, past the stone; till then 5 m short of the slope's top (x 67), and rolled on under the stone.
	var top_s: float = lane.bend_s
	var start: Array = _along(top_s - 5.0)
	var go: Vector2 = start[1]
	await _clear_of(beanie)
	await _stand(start[0], (start[0] as Vector2) + go)
	# The men, after him still, 12 m back down the run, as they are in the finale's chase once he's got away.
	var back: Array = _along(top_s - 17.0)
	var abreast := -1.0
	for person: CampPerson in camp.people:
		if person.role != "girl":
			person.global_position = _g((back[0] as Vector2) + _right(back[1]) * abreast * 0.8)
			person.reset_physics_interpolation()
			abreast += 1.0
	beanie.linear_velocity = Vector3.ZERO
	beanie.angular_velocity = Vector3.ZERO
	beanie.global_position = _g((start[0] as Vector2) + go * 0.8, 0.1)
	beanie.reset_physics_interpolation()
	await _wait(10)
	player.input_locked = true
	player.fetch(beanie)
	for i in _secs(4.0):
		await physics_frame
		if player.held == beanie:
			break
	player.input_locked = false
	var had: bool = player.held == beanie
	Input.action_press("run")
	_move(go)
	var roll_s := INF
	var keys_at_roll := false
	for i in _secs(3.0):
		await physics_frame
		if player.rolling:
			roll_s = lane.along_of(_v2(player.global_position))
			keys_at_roll = player.keys_held and player.input_locked
			break
	_move(Vector2.ZERO)
	Input.action_release("run")
	_check("with it on his head, running on down the run, past the gully's bend he loses his footing and rolls on his "
		+ "own, the keys held (rolling from %.2f m along the run; the bend at %.2f m, %.2f m before the lip)"
		% [roll_s, top_s, lane.end_s - top_s], had and roll_s >= top_s and roll_s < top_s + 0.25 and keys_at_roll,
		"had it %s, keys held then %s" % [had, keys_at_roll])
	var rolled_out := 0
	var down_at := -1.0
	var kept := true
	var nearest_man := INF
	for i in _secs(8.0):
		await physics_frame
		var p := _v2(player.global_position)
		if p.x < ChaseLane.LIP - 0.3 and not lane.has(p):
			rolled_out += 1
		if player.held != beanie:
			kept = false
		for person: CampPerson in camp.people:
			if person.role != "girl":
				nearest_man = minf(nearest_man, _v2(person.global_position).distance_to(p))
		if lane.past_foot(p) > 0.0 and player.global_position.y < verge_y + 0.1:
			down_at = i / float(Engine.physics_ticks_per_second)
			break
	_check("rolling, he follows the run down the gully from its bend, over the lip and down the bank onto the verge "
		+ "(there %.2f s on, still rolling), never outside its walls, and nobody catches him (the nearest man %.1f m off)"
		% [down_at, nearest_man], had and down_at > 0.0 and player.rolling and rolled_out == 0 and kept,
		"still rolling %s, %d ticks outside its walls, kept it %s, at %s"
		% [player.rolling, rolled_out, kept, player.global_position])

	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _checks, _failed])
	quit(1 if _failed > 0 else 0)

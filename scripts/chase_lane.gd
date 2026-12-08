extends Node3D
## The chase's lane (30 Nov 2026; CHANGE-BRIEF.md, "the cake's chase runs down a fenced lane"). The author: "for the
## final chase not very specific player can run anywhere design it better do we have boards railing items ??", then,
## from Claude Code's options, "Fenced lane" and "Gap under a fence".
##
## A trodden lane, HALF either way of its middle, fenced on both sides with plank fences (posts and three boards,
## built here like the footbridges' rails), from the camp's east edge by the cake's table (MOUTH) over the east
## footbridge to the glow at the forest's north-east (END, camp_finale.gd EXIT):
##   - its mouth opens toward the camp, its fences flaring out a little each side; its end is a farm gate in a gap in
##     the forest's east hedge (since 30 Nov 2026, the highway's phase 1: CHANGE-BRIEF.md, "a playable highway from the
##     forest to the city"). The gate's shut but in the cake's chase: it stands open from the chase's start
##     (`open_gate`), and the camper slams it behind him once he's through with the beanie (`slam_gate`, called by
##     camp_person.gd GATE), so there's no going back. It's solid only while it's shut; its swing is presentation;
##   - where the forest's path crosses it, a shut field gate in each fence, so the path is cut, not open;
##   - at the footbridge its fences close in to the bridge's rails, so the stream's only crossing there is in it;
##   - halfway along its north half, a paddock off its west side (PADDOCK_*), with a fence across lane and paddock
##     both. On the lane's middle that fence's bottom board is broken out (GAP): he squeezes under it, sneaking. The
##     people can't: they go round by the gate at the paddock's far end (GATE), about 8 m further.
## Nothing grows in it: forest.gd plants and scatters as before, the trees in it worked out all the same but left
## out (`no_tree`), and the small things in it left out as in the camp's clearings (`covers`), so everything else in
## the forest is where it was.
## Its physics: the fences are on the stream's water's layer (BARRIER_LAYER, forest.gd WATER_LAYER), which he and the
## people run into and their sight sees across, as over the low boards; the broken board's gap is on a layer of its
## own (GAP_LAYER), which the people always run into and he does only while he isn't sneaking (player.gd `sneaking`).
## The campers' walkways (campsite.gd _bake_walkways) are baked along it too (`floor_faces`), round its fences, so
## chasing him they follow it, and round by the gate (camp_person.gd PURSUE).
## It's built by forest.gd: laid out (`lay_out`) before the trees out east, and built (`build`) after the water,
## with its own random numbers, so nothing else in the forest moves.
## Written by Claude Code on 30 Nov 2026.

const LowPoly := preload("res://scripts/lowpoly.gd")

## Its physics layers: the fences on the water's (forest.gd WATER_LAYER, player.gd WATER_LAYER); the gap's own.
const BARRIER_LAYER := 1 << 10
const GAP_LAYER := 1 << 12
## The gap's layer as a layer number (1-based), for set_collision_mask_value.
const GAP_BIT := 13

## Its half-width (m), and at the footbridge, where its fences close in to the rails (forest.gd _build_bridge), over
## TAPER metres.
const HALF := 1.5
const RAIL_HALF := 0.72
const TAPER := 2.5
## How far along the footbridge's deck its ends are from its middle (forest.gd BRIDGE_HALF.y).
const DECK_END := 1.85
## Its middle (x, z): from the mouth to the footbridge's south end; from its north end to the paddock; the paddock's
## straight (PADDOCK_FROM to PADDOCK_TO); and on to the end.
const MOUTH := Vector2(57.6, 0.4)
const TO_BRIDGE := [Vector2(57.6, 0.4), Vector2(59.4, -3.2), Vector2(62.0, -7.0), Vector2(63.9, -9.6)]
const TO_PADDOCK := [Vector2(65.5, -20.8)]
const PADDOCK_FROM := Vector2(67.0, -24.4)
const PADDOCK_TO := Vector2(68.9, -32.4)
const TO_END := [Vector2(70.7, -35.3), Vector2(73.6, -36.6), Vector2(76.2, -36.8)]
## Its end, the gate's middle: in the east hedge's line (forest.gd REACH's east edge at x = 78, its wall's middle 0.2 m
## out), facing east. Till 30 Nov 2026 the lane ended in a gateway at (73, -36), 5 m short of the hedge.
const END := Vector2(78.2, -36.8)
## The paddock: how far its far side is from the lane's middle, off its west side (m); the gate at the far end of the
## fence across it, how wide; and the gap under that fence on the lane's middle, how wide.
const PADDOCK_OUT := 7.5
const GATE := 1.2
const GAP := 0.9
## How far the mouth's fences flare out each side, past HALF (m).
const FLARE := 0.9
## The fences: posts every about POST_EVERY metres along each, POST in size; the boards' middles (m up) and their
## height and thickness; their colliders' height (over his best jump, 0.51 m, and the 0.83 m the top of him reaches
## then) and thickness.
const POST_EVERY := 2.0
const POST := Vector3(0.09, 0.92, 0.09)
const GATEPOST := Vector3(0.13, 1.4, 0.13)
const BOARDS := [0.17, 0.5, 0.79]
const BOARD := Vector2(0.15, 0.025)
const SOLID_TALL := 1.4
const SOLID_THICK := 0.12
## How near the gap (m) he has to be for its Ctrl to show (camp_input.gd).
const PROMPT_NEAR := 2.2
## The farm gate at its end: how long it takes to swing open (s), and to slam shut, how far it bounces back open after
## (a share of its swing) and how long that takes; its leaf's bars' heights (m); and how far clear of its leaf he must
## be before it's slammed (m), so it never shuts on him. Its leaf hangs on the north post and opens outward.
const GATE_OPENING := 1.2
const GATE_SLAMMING := 0.25
const GATE_BOUNCE := 0.07
const GATE_BOUNCE_TIME := 0.5
const GATE_BARS := [0.18, 0.42, 0.66, 0.9]
const GATE_CLEAR := 0.4
## The colours: forest.gd's PLANK (as the footbridges), and its PATH and PATH_EDGE for the trodden track.
const PLANK := Color("8d7a5c")
const PATH := Color("978b73")
const PATH_EDGE := Color("7f7a60")
## The small-things mask's cells (m), as forest.gd MASK.
const CELL := 0.5

## Its middle, mouth to end, through the gap (the way the moth leads: camp_finale.gd), every about 0.35 m.
var line := PackedVector2Array()
## The gap's middle (x, z), and a node there in the "squeeze" group (camp_input.gd shows its Ctrl).
var gap_at := Vector2.ZERO
var gap_marker: Node3D
## The bodies: its fences', and the gap's.
var barrier: StaticBody3D
var squeeze: StaticBody3D
## How many shut gates it has where the forest's path crosses it (one in each fence).
var gates := 0
## The farm gate at its end: open (the cake's chase, till it's slammed), slammed shut behind him, and its leaf (a
## pivot on its hinge post) and its body.
var gate_open := false
var gate_slammed := false
var gate_leaf: Node3D
var gate_body: StaticBody3D

var _bridge_mid := Vector2.ZERO
var _deck := Vector2.UP
var _to_bridge := PackedVector2Array()
var _to_paddock := PackedVector2Array()
var _paddock := PackedVector2Array()
var _to_end := PackedVector2Array()
var _cells := {}
var _box := Rect2()
var _end_dir := Vector2.RIGHT
var _end_right := Vector2.DOWN
var _gate_shape: CollisionShape3D
var _shut_angle := 0.0
var _open_angle := 0.0
var _gate_turn := 0.0
var _swing_from := 0.0
var _swing_to := 0.0
var _swing_t := 0.0
var _swing_time := 1.0
var _slamming := false
var _rng := RandomNumberGenerator.new()


## Lays it out from the east footbridge's middle and the way its deck runs (forest.gd `bridges`): no random numbers.
func lay_out(bridge_mid: Vector2, deck: Vector2) -> void:
	_bridge_mid = bridge_mid
	_deck = deck.normalized()
	# The deck runs south (+z) from its middle: its south end is where the lane comes to it from the camp.
	if _deck.y < 0.0:
		_deck = -_deck
	var south := _bridge_mid + _deck * DECK_END
	var north := _bridge_mid - _deck * DECK_END
	var way := (PADDOCK_TO - PADDOCK_FROM).normalized()
	_to_bridge = _spline(TO_BRIDGE + [south + _deck * 1.3, south])
	_to_paddock = _spline([north, north - _deck * 1.3] + TO_PADDOCK + [PADDOCK_FROM - way * 1.5, PADDOCK_FROM])
	_paddock = _spline([PADDOCK_FROM, PADDOCK_TO], 0.35)
	_to_end = _spline([PADDOCK_TO, PADDOCK_TO + way * 1.2] + TO_END + [END])
	line = PackedVector2Array()
	for part: PackedVector2Array in [_to_bridge, _spline([south, north]), _to_paddock, _paddock, _to_end]:
		for p in part:
			if line.is_empty() or line[-1].distance_to(p) > 0.01:
				line.append(p)
	gap_at = (PADDOCK_FROM + PADDOCK_TO) * 0.5
	_end_dir = (END - _to_end[-2]).normalized()
	_end_right = Vector2(-_end_dir.y, _end_dir.x)
	_find_bounds()
	# The small-things mask: every cell within HALF and a little of its middle, or in the paddock.
	for p in line:
		_mark(p, HALF + 0.7)
	var corners := _paddock_corners(0.7)
	var box := Rect2(corners[0], Vector2.ZERO)
	for c: Vector2 in corners:
		box = box.expand(c)
	for x in range(int(floor(box.position.x / CELL)), int(ceil(box.end.x / CELL)) + 1):
		for y in range(int(floor(box.position.y / CELL)), int(ceil(box.end.y / CELL)) + 1):
			var q := Vector2(x + 0.5, y + 0.5) * CELL
			if _in_paddock(q, 0.7):
				_cells[Vector2i(x, y)] = true


## True where no tree may grow (forest.gd `_plant_east`): within HALF and a metre of its middle (so no trunk stands
## at a fence), in the paddock or a metre round it, or at the mouth's flares.
func no_tree(p: Vector2) -> bool:
	if not _bounds().grow(1.5).has_point(p):
		return false
	if _line_dist(p, line) < HALF + 1.0 or _in_paddock(p, 1.0):
		return true
	return p.distance_to(MOUTH) < HALF + FLARE + 1.0


## True where small things (rocks, mushrooms, tufts, leaves) are left out (forest.gd `_in_clearing`): its trodden
## ground, to within the mask's half a metre.
func covers(p: Vector2) -> bool:
	return _cells.has(Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL))))


## True if `p` is in it: within its fences (HALF, or narrower at the footbridge), or in the paddock.
func has(p: Vector2, margin := 0.0) -> bool:
	return _line_dist(p, line) < HALF + margin or _in_paddock(p, margin)


## The way the moth leads (camp_finale.gd): from `from`, on along its middle from the nearest point of it ahead of
## him, every about `step` metres, to its end.
func way_from(from: Vector2, step := 1.5) -> PackedVector2Array:
	var nearest := 0
	for i in line.size():
		if line[i].distance_to(from) < line[nearest].distance_to(from):
			nearest = i
	var way := PackedVector2Array([from])
	var run := 0.0
	for i in range(nearest + 1, line.size()):
		run += line[i].distance_to(line[i - 1])
		if run >= step or i == line.size() - 1:
			way.append(line[i])
			run = 0.0
	return way


## Its ground for the campers' walkways (campsite.gd _bake_walkways): a strip HALF and a little either way of its
## middle, the paddock, and the ground before its mouth, as triangles at y = 0. Its fences carve them.
func floor_faces() -> PackedVector3Array:
	var faces := PackedVector3Array()
	var wide := HALF + 0.3
	for i in line.size() - 1:
		var d := (line[i + 1] - line[i]).normalized()
		var side := Vector2(-d.y, d.x) * wide
		_quad(faces, line[i] - side, line[i + 1] - side, line[i + 1] + side, line[i] + side)
	var c := _paddock_corners(0.0)
	_quad(faces, c[0], c[1], c[2], c[3])
	var d0 := (line[1] - line[0]).normalized()
	var r0 := Vector2(-d0.y, d0.x) * (HALF + FLARE + 0.3)
	_quad(faces, MOUTH - d0 * 2.5 - r0, MOUTH - r0, MOUTH + r0, MOUTH - d0 * 2.5 + r0)
	return faces


## Everything it covers (x, z), for the walkways' bake.
func bounds() -> Rect2:
	return _bounds().grow(1.0)


## Builds its fences, gates, track and colliders, in `forest`'s night colours (forest.gd `night_mesh`), the
## fences in its see-through (`see_through`, as the trees, so he's seen behind them). `path` is the forest's path
## out east (forest.gd `_fork_east`), where a fence it crosses gets a shut gate.
func build(forest: Node, path: PackedVector2Array) -> void:
	_rng.seed = 31
	barrier = StaticBody3D.new()
	barrier.name = "LaneFences"
	barrier.collision_layer = BARRIER_LAYER
	barrier.collision_mask = 0
	add_child(barrier)
	squeeze = StaticBody3D.new()
	squeeze.name = "LaneGap"
	squeeze.collision_layer = GAP_LAYER
	squeeze.collision_mask = 0
	add_child(squeeze)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var south := _bridge_mid + _deck * DECK_END
	var north := _bridge_mid - _deck * DECK_END
	var way := (PADDOCK_TO - PADDOCK_FROM).normalized()
	var right := Vector2(-way.y, way.x)
	var to_rail := func(s: float, _length: float) -> float: return lerpf(RAIL_HALF, HALF, smoothstep(0.0, TAPER, s))
	var from_rail := func(_s: float, rest: float) -> float: return lerpf(RAIL_HALF, HALF, smoothstep(0.0, TAPER, rest))
	# Mouth to the footbridge, each side: flaring out at the mouth, closing in to the rails at the bridge.
	var d0 := (_to_bridge[1] - _to_bridge[0]).normalized()
	var r0 := Vector2(-d0.y, d0.x)
	for side: float in [-1.0, 1.0]:
		var fence := PackedVector2Array([MOUTH + r0 * side * (HALF + FLARE)])
		fence.append_array(_offset(_to_bridge, side, from_rail))
		_fence(st, fence, path, [1])
	# The footbridge's north end to the end, its east side: past the paddock, the paddock's east side.
	var east := _offset(_to_paddock, 1.0, to_rail)
	east.append_array(_offset(_paddock, 1.0, func(_s: float, _r: float) -> float: return HALF))
	east.append_array(_offset(_to_end, 1.0, func(_s: float, _r: float) -> float: return HALF))
	_fence(st, _dedupe(east), path, [])
	# Its west side: to the paddock, then the paddock (its south, far and north sides), then on to the end.
	var west := _offset(_to_paddock, -1.0, to_rail)
	west.append(PADDOCK_FROM - right * PADDOCK_OUT)
	west.append(PADDOCK_TO - right * PADDOCK_OUT)
	west.append(PADDOCK_TO - right * HALF)
	west.append_array(_offset(_to_end, -1.0, func(_s: float, _r: float) -> float: return HALF))
	_fence(st, _dedupe(west), path, [])
	# The fence across lane and paddock: from the lane's east side to the gap, the gap, then on to the gate.
	var mid := gap_at
	_fence(st, PackedVector2Array([mid + right * HALF, mid + right * GAP * 0.5]), path, [])
	_gap(st, mid + right * GAP * 0.5, mid - right * GAP * 0.5)
	_fence(st, PackedVector2Array([mid - right * GAP * 0.5, mid - right * (PADDOCK_OUT - GATE)]), path, [])
	_open_gate(st, mid - right * (PADDOCK_OUT - GATE), mid - right * PADDOCK_OUT, way, right)
	# The end: two tall posts in the hedge's gap, and the farm gate between them.
	for side: float in [-1.0, 1.0]:
		_post(st, END + _end_right * side * HALF, GATEPOST)
	_build_gate(forest)
	var fences := MeshInstance3D.new()
	fences.name = "LaneFenceMesh"
	fences.mesh = forest.night_mesh(LowPoly.commit(st))
	fences.material_override = forest.see_through
	add_child(fences)
	# The trodden track down its middle, off the footbridge (its planks are there).
	for part: PackedVector2Array in [_to_bridge, _dedupe(_to_paddock + _paddock + _to_end)]:
		var track := MeshInstance3D.new()
		var tst := SurfaceTool.new()
		tst.begin(Mesh.PRIMITIVE_TRIANGLES)
		_ribbon(tst, part, 0.8, 0.12, 0.008, PATH_EDGE)
		_ribbon(tst, part, 0.55, 0.1, 0.01, PATH)
		track.mesh = forest.night_mesh(LowPoly.commit(tst))
		add_child(track)
	gap_marker = Node3D.new()
	gap_marker.name = "LaneGapMarker"
	gap_marker.position = _v3(gap_at, 0.3)
	gap_marker.add_to_group("squeeze")
	add_child(gap_marker)


# --- Its gate ------------------------------------------------------------------------------------------------

## Opens its gate (camp_finale.gd, as the cake's chase starts): it swings open outward, and nothing stands in the gap.
func open_gate() -> void:
	if gate_open or gate_slammed:
		return
	gate_open = true
	_gate_shape.set_deferred("disabled", true)
	_swing(1.0, GATE_OPENING, false)


## Slams its gate shut (camp_person.gd GATE, the camper's): solid again, for good.
func slam_gate() -> void:
	if not gate_open:
		return
	gate_open = false
	gate_slammed = true
	_gate_shape.set_deferred("disabled", false)
	_swing(0.0, GATE_SLAMMING, true)


## True once `p` (x, z) is through its gate, on the far side of the hedge.
func past_gate(p: Vector2) -> bool:
	return (p - END).dot(_end_dir) > 0.4


## True if `p` (x, z) is clear of its gate's leaf as it swings shut: through it, and out of its reach.
func clear_of_gate(p: Vector2) -> bool:
	var hinge := END - _end_right * HALF
	return past_gate(p) and p.distance_to(hinge) > HALF * 2.0 + GATE_CLEAR


## Where the men stand at its gate, on its forest side, facing out (camp_finale.gd): the camper (0) at its middle,
## the others either side of him and a little back.
func gate_spot(i: int) -> Vector3:
	if i == 0:
		return _v3(END - _end_dir * 0.9)
	return _v3(END - _end_dir * 1.4 + _end_right * (0.9 if i % 2 == 1 else -0.9))


## A point past its gate, for facing out through it.
func gate_out() -> Vector3:
	return _v3(END + _end_dir * 4.0)


## The way it runs at its end, out through its gate (x, z).
func end_dir() -> Vector2:
	return _end_dir


## Its gate's two posts (x, z), north then south: where forest.gd's hedge is cut for it.
func gate_posts() -> Array:
	return [END - _end_right * HALF, END + _end_right * HALF]


func _swing(to: float, time: float, slam: bool) -> void:
	_swing_from = _gate_turn
	_swing_to = to
	_swing_t = 0.0
	_swing_time = time
	_slamming = slam


## Its gate's leaf, swung toward where it's going (presentation; the game reads `gate_open` and its body): eased
## open; slammed shut ever faster, then a little bounce back off the post.
func _process(delta: float) -> void:
	if gate_leaf == null:
		return
	_swing_t += delta
	var f := clampf(_swing_t / _swing_time, 0.0, 1.0)
	if _slamming:
		_gate_turn = lerpf(_swing_from, 0.0, f * f)
		var after := _swing_t - _swing_time
		if after > 0.0 and after < GATE_BOUNCE_TIME:
			_gate_turn = GATE_BOUNCE * absf(sin(after / GATE_BOUNCE_TIME * TAU)) * (1.0 - after / GATE_BOUNCE_TIME)
	else:
		_gate_turn = lerpf(_swing_from, _swing_to, smoothstep(0.0, 1.0, f))
	gate_leaf.rotation.y = lerp_angle(_shut_angle, _open_angle, _gate_turn)


## Its farm gate: a leaf of four bars, a stile at each end and a brace, hung on the north post, and a body across the
## gap while it's shut.
func _build_gate(forest: Node) -> void:
	var hinge := END - _end_right * HALF
	var leaf := HALF * 2.0 - 0.16
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var color := _vary(PLANK.lightened(0.1), 0.03)
	# Along its own +X from the hinge, just off the posts' line (on the far side of the hedge once it's shut).
	var out := -0.07
	for y: float in GATE_BARS:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(0.08 + leaf * 0.5, y, out)), Vector3(leaf, 0.09, 0.035), color)
	for x: float in [0.1, leaf + 0.04]:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(x, 0.54, out)), Vector3(0.08, 1.0, 0.05), color.darkened(0.08))
	var rise: float = GATE_BARS[-1] - GATE_BARS[0]
	var brace := Transform3D(Basis(Vector3.BACK, atan2(rise, leaf)), Vector3(0.08 + leaf * 0.5, 0.54, out))
	LowPoly.add_box(st, brace, Vector3(sqrt(leaf * leaf + rise * rise), 0.08, 0.03), color)
	gate_leaf = Node3D.new()
	gate_leaf.name = "LaneGateLeaf"
	gate_leaf.position = _v3(hinge)
	var mesh := MeshInstance3D.new()
	mesh.mesh = forest.night_mesh(LowPoly.commit(st))
	mesh.material_override = forest.see_through
	gate_leaf.add_child(mesh)
	add_child(gate_leaf)
	_shut_angle = atan2(-_end_right.y, _end_right.x)
	_open_angle = atan2(-_end_dir.y, _end_dir.x)
	gate_leaf.rotation.y = _shut_angle
	gate_body = StaticBody3D.new()
	gate_body.name = "LaneGate"
	gate_body.collision_layer = BARRIER_LAYER
	gate_body.collision_mask = 0
	add_child(gate_body)
	var box := BoxShape3D.new()
	box.size = Vector3(HALF * 2.0 + 0.1, SOLID_TALL, SOLID_THICK)
	_gate_shape = CollisionShape3D.new()
	_gate_shape.shape = box
	_gate_shape.transform = Transform3D(Basis(Vector3.UP, _shut_angle), _v3(END, SOLID_TALL * 0.5))
	gate_body.add_child(_gate_shape)


# --- The fences ---------------------------------------------------------------------------------------------

## A plank fence along `points`: posts every about POST_EVERY metres along it (at each of its corners too), three
## boards between each two, and a collider along each bay. A bay the forest's `path` crosses is a shut field gate.
## Posts at `tall` (indices into `points`) are gateposts.
func _fence(st: SurfaceTool, points: PackedVector2Array, path: PackedVector2Array, tall: Array) -> void:
	# Posts along it: at each corner sharper than 25 degrees, and evenly between.
	var posts := PackedVector2Array([points[0]])
	var tall_posts := {}
	if 0 in tall:
		tall_posts[0] = true
	var run := PackedVector2Array([points[0]])
	for i in range(1, points.size()):
		run.append(points[i])
		var corner := i == points.size() - 1
		if not corner:
			var a := (points[i] - points[i - 1]).normalized()
			var b := (points[i + 1] - points[i]).normalized()
			corner = absf(a.angle_to(b)) > deg_to_rad(25.0)
		if corner:
			var length := 0.0
			for k in range(1, run.size()):
				length += run[k].distance_to(run[k - 1])
			var bays := maxi(1, int(round(length / POST_EVERY)))
			for b in range(1, bays + 1):
				posts.append(_along(run, length * b / bays))
			if i in tall:
				tall_posts[posts.size() - 1] = true
			run = PackedVector2Array([points[i]])
	for i in posts.size():
		_post(st, posts[i], GATEPOST if tall_posts.has(i) else POST)
	for i in posts.size() - 1:
		var a := posts[i]
		var b := posts[i + 1]
		if _crosses(a, b, path):
			_shut_gate(st, a, b)
		else:
			_boards(st, a, b)
		_solid(barrier, a, b)


func _post(st: SurfaceTool, at: Vector2, size: Vector3) -> void:
	var lean := Basis(Vector3.RIGHT, _rng.randf_range(-0.03, 0.03)) * Basis(Vector3.FORWARD, _rng.randf_range(-0.03, 0.03))
	var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU) * lean, _v3(at, size.y * 0.5))
	LowPoly.add_box(st, xform, size, _vary(PLANK.darkened(0.18), 0.05))


## Three boards from post `a` to post `b`, each a little off true.
func _boards(st: SurfaceTool, a: Vector2, b: Vector2) -> void:
	for y: float in BOARDS:
		_board(st, a, b, y + _rng.randf_range(-0.015, 0.015), _rng.randf_range(-0.025, 0.025))


func _board(st: SurfaceTool, a: Vector2, b: Vector2, y: float, tilt: float, color := Color()) -> void:
	var d := b - a
	var xform := Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)) * Basis(Vector3.BACK, tilt), _v3((a + b) * 0.5, y))
	LowPoly.add_box(st, xform, Vector3(d.length() + 0.06, BOARD.x, BOARD.y),
		color if color != Color() else _vary(PLANK, 0.06))


## A shut field gate between posts `a` and `b`, where the forest's path meets a fence: a top and a bottom bar, two
## between, and a brace from the bottom of one end to the top of the other.
func _shut_gate(st: SurfaceTool, a: Vector2, b: Vector2) -> void:
	gates += 1
	var color := _vary(PLANK.lightened(0.08), 0.03)
	for y: float in [0.16, 0.4, 0.62, 0.84]:
		_board(st, a + (b - a) * 0.03, b - (b - a) * 0.03, y, 0.0, color)
	var d := b - a
	var length := d.length() * 0.94
	var rise := 0.84 - 0.16
	var brace := Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)) * Basis(Vector3.BACK, atan2(rise, length)),
		_v3((a + b) * 0.5, 0.5))
	LowPoly.add_box(st, brace, Vector3(sqrt(length * length + rise * rise), 0.09, 0.03), color)


## The fence's gap, from `a` to `b` across the lane's middle: its top two boards whole, its bottom one broken out,
## a stub of it hanging from each end, and a piece lying on the ground past it. Its collider is on GAP_LAYER.
func _gap(st: SurfaceTool, a: Vector2, b: Vector2) -> void:
	for k in range(1, BOARDS.size()):
		_board(st, a, b, BOARDS[k] + _rng.randf_range(-0.01, 0.01), _rng.randf_range(-0.015, 0.015))
	var d := (b - a).normalized()
	for end: Array in [[a, d, 0.11, -0.2], [b, -d, 0.08, 0.16]]:
		var from: Vector2 = end[0]
		var into: Vector2 = end[1]
		var stub := Transform3D(Basis(Vector3.UP, atan2(-into.y, into.x)) * Basis(Vector3.BACK, end[3]),
			_v3(from + into * end[2] * 0.5, BOARDS[0] - 0.01))
		LowPoly.add_box(st, stub, Vector3(end[2], BOARD.x, BOARD.y), _vary(PLANK, 0.05))
	var across := Vector2(-d.y, d.x)
	# Past it toward the end: the side the moth leads him on to.
	var past := across if across.dot(PADDOCK_TO - PADDOCK_FROM) > 0.0 else -across
	var piece := Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x) + 0.5) * Basis(Vector3.RIGHT, 1.45),
		_v3((a + b) * 0.5 + past * 0.45 + d * 0.15, 0.013))
	LowPoly.add_box(st, piece, Vector3(GAP * 0.55, BOARD.x, BOARD.y), _vary(PLANK.darkened(0.08), 0.04))
	_solid(squeeze, a, b, 0.0)
	gap_at = (a + b) * 0.5


## The paddock's gate, from its hinge post `hinge` to `to` (the fence's end), standing open: swung back toward the
## lane's mouth (`way` the lane runs) against the paddock's far side (`inward` from it), a gatepost at each end of
## its opening.
func _open_gate(st: SurfaceTool, from: Vector2, hinge: Vector2, way: Vector2, inward: Vector2) -> void:
	_post(st, from, GATEPOST)
	_post(st, hinge, GATEPOST)
	var leaf := GATE - 0.12
	# Just inside the far side's boards, so the two don't run through each other.
	hinge += inward * 0.1
	var swung := hinge - way * leaf
	var color := _vary(PLANK.lightened(0.08), 0.03)
	for y: float in [0.16, 0.4, 0.62, 0.84]:
		_board(st, hinge - way * 0.06, swung, y, 0.0, color)
	var d := swung - hinge
	var rise := 0.84 - 0.16
	var brace := Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)) * Basis(Vector3.BACK, atan2(rise, leaf)),
		_v3((hinge + swung) * 0.5, 0.5))
	LowPoly.add_box(st, brace, Vector3(sqrt(leaf * leaf + rise * rise), 0.09, 0.03), color)


## A collider from `a` to `b` on `body`, SOLID_TALL high and SOLID_THICK thick, reaching a little past each end so
## the bays meet (none past them for the gap, so it's no wider than its opening).
func _solid(body: StaticBody3D, a: Vector2, b: Vector2, past := 0.06) -> void:
	var d := b - a
	var box := BoxShape3D.new()
	box.size = Vector3(d.length() + past * 2.0, SOLID_TALL, SOLID_THICK)
	var col := CollisionShape3D.new()
	col.shape = box
	col.transform = Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), _v3((a + b) * 0.5, SOLID_TALL * 0.5))
	body.add_child(col)


# --- Its ground ----------------------------------------------------------------------------------------------

## A trodden strip along `points`, `half` either way give or take `wobble`, `y` up.
func _ribbon(st: SurfaceTool, points: PackedVector2Array, half: float, wobble: float, y: float, color: Color) -> void:
	var phase := _rng.randf() * TAU
	var lefts: Array[Vector3] = []
	var rights: Array[Vector3] = []
	var s := 0.0
	for i in points.size():
		if i > 0:
			s += points[i].distance_to(points[i - 1])
		var d := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-d.y, d.x)
		var wl := half + wobble * (sin(s * 0.8 + phase) * 0.6 + sin(s * 2.3 + phase * 1.7) * 0.4)
		var wr := half + wobble * (sin(s * 0.7 + phase * 2.3) * 0.6 + sin(s * 1.9 + phase * 0.6) * 0.4)
		lefts.append(_v3(points[i] + side * wl, y))
		rights.append(_v3(points[i] - side * wr, y))
	for i in points.size() - 1:
		var c := _vary(color, 0.02)
		var below := (lefts[i] + rights[i]) * 0.5 - Vector3.UP
		LowPoly.add_tri(st, lefts[i], rights[i], rights[i + 1], below, c)
		LowPoly.add_tri(st, lefts[i], rights[i + 1], lefts[i + 1], below, c)


# --- Geometry -----------------------------------------------------------------------------------------------

## `points` moved `side` (1: to the right of the way they run, -1: the left) by `half.call(s, rest)`, where `s` is
## how far along them and `rest` how far from their end.
func _offset(points: PackedVector2Array, side: float, half: Callable) -> PackedVector2Array:
	var length := 0.0
	for i in range(1, points.size()):
		length += points[i].distance_to(points[i - 1])
	var out := PackedVector2Array()
	var s := 0.0
	for i in points.size():
		if i > 0:
			s += points[i].distance_to(points[i - 1])
		var d := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		out.append(points[i] + Vector2(-d.y, d.x) * side * half.call(s, length - s))
	return out


func _dedupe(points: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		if out.is_empty() or out[-1].distance_to(p) > 0.05:
			out.append(p)
	return out


## The point `s` metres along `points`.
static func _along(points: PackedVector2Array, s: float) -> Vector2:
	var run := 0.0
	for i in range(1, points.size()):
		var seg := points[i].distance_to(points[i - 1])
		if run + seg >= s and seg > 0.0:
			return points[i - 1].lerp(points[i], (s - run) / seg)
		run += seg
	return points[-1]


## True if the bay from `a` to `b` crosses `path`.
static func _crosses(a: Vector2, b: Vector2, path: PackedVector2Array) -> bool:
	for i in range(1, path.size()):
		if Geometry2D.segment_intersects_segment(a, b, path[i - 1], path[i]) != null:
			return true
	return false


## The paddock's corners, `margin` out: lane-east-side south, lane-east-side north, far side north, far side south.
func _paddock_corners(margin: float) -> Array:
	var way := (PADDOCK_TO - PADDOCK_FROM).normalized()
	var right := Vector2(-way.y, way.x)
	var s0 := PADDOCK_FROM - way * margin
	var s1 := PADDOCK_TO + way * margin
	return [s0 + right * (HALF + margin), s1 + right * (HALF + margin), s1 - right * (PADDOCK_OUT + margin),
		s0 - right * (PADDOCK_OUT + margin)]


func _in_paddock(p: Vector2, margin: float) -> bool:
	var way := (PADDOCK_TO - PADDOCK_FROM).normalized()
	var right := Vector2(-way.y, way.x)
	var u := (p - PADDOCK_FROM).dot(way)
	var v := (p - PADDOCK_FROM).dot(right)
	return u > -margin and u < PADDOCK_FROM.distance_to(PADDOCK_TO) + margin and v > -PADDOCK_OUT - margin \
		and v < HALF + margin


func _bounds() -> Rect2:
	return _box


func _find_bounds() -> void:
	_box = Rect2(MOUTH, Vector2.ZERO)
	for p in line:
		_box = _box.expand(p)
	for c: Vector2 in _paddock_corners(0.0):
		_box = _box.expand(c)
	_box = _box.grow(HALF + FLARE)


func _mark(p: Vector2, reach: float) -> void:
	var cells := int(ceil(reach / CELL))
	var c := Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL)))
	for dx in range(-cells, cells + 1):
		for dy in range(-cells, cells + 1):
			var k := c + Vector2i(dx, dy)
			if ((Vector2(k) + Vector2(0.5, 0.5)) * CELL).distance_to(p) < reach:
				_cells[k] = true


static func _line_dist(p: Vector2, points: PackedVector2Array) -> float:
	var best := INF
	for i in range(1, points.size()):
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, points[i - 1], points[i])))
	return best


static func _quad(faces: PackedVector3Array, a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	_tri(faces, a, b, c)
	_tri(faces, a, c, d)


## One triangle of ground, wound as campsite.gd's own ground for the walkways is (its turn from b to c, seen from a,
## negative about y), so the bake takes it as walkable.
static func _tri(faces: PackedVector3Array, a: Vector2, b: Vector2, c: Vector2) -> void:
	var u := b - a
	var v := c - a
	if u.y * v.x - u.x * v.y > 0.0:
		var swap := b
		b = c
		c = swap
	faces.append_array(PackedVector3Array([_v3(a), _v3(b), _v3(c)]))


## A Catmull-Rom curve through `points`, every about `step` metres (forest.gd `_spline`'s kind).
static func _spline(points: Array, step := 0.35) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := points.size()
	for i in n - 1:
		var p0: Vector2 = points[maxi(i - 1, 0)]
		var p1: Vector2 = points[i]
		var p2: Vector2 = points[i + 1]
		var p3: Vector2 = points[mini(i + 2, n - 1)]
		var count := maxi(1, int(ceil(p1.distance_to(p2) / step)))
		for k in count:
			var t := float(k) / count
			out.append(0.5 * (2.0 * p1 + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t
				+ (3.0 * p1 - p0 - 3.0 * p2 + p3) * t * t * t))
	out.append(points[-1])
	return out


func _vary(color: Color, amount: float) -> Color:
	return color.lightened(_rng.randf_range(0.0, amount)) if _rng.randf() < 0.5 \
		else color.darkened(_rng.randf_range(0.0, amount))


static func _v3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)

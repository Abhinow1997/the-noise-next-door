extends Node3D
## Trip a camper with the crate's rope (CHANGE-BRIEF.md's revision of 27 Nov 2026, "a trip line takes the balloons'
## place"). Till 8 Dec 2026 a task of its own (camp_tasks.gd "trip", Introduce a camper to the ground); then the
## rope was the cake's task's (camp_finale.gd `across_his_way`; the author: "with cake its two times"). Since 15 Dec 2026
## its own task again, in the bear bag's place among the camp's eight (CHANGE-BRIEF.md's revision of that day; the
## author: "keep it and make it the replacement for the crown her head task of just trip someone"), and no longer the
## cake's: carrying it, the camper steps over it (camp_person.gd `can_trip`). The author, from Claude Code's ideas: "Hop up on the gear
## crate, pull the rope coil off, and tie it across a walkway (hold E at each end). The next camper to walk that way
## falls. Which one depends on where you put it, so you have to read their routines." — "Yeah, I like this idea ...
## We can remove the balloon routine and update this." Then "Anyone who walks into it".
## Game code: what happens, and when, is decided here on the physics tick, never from the clips.
##   - The rope: a coil on the barrel in the gear corner, north-east (CRATE_AT, BARREL_AT). Up there it's out of
##     his reach from the ground (player.gd `grab_above`): he hops up onto the crate beside it (F, player.gd's
##     hop-up; the crate is in the "hop_up" group) and takes it in his mouth (E). It twinkles while it's his to take.
##   - Tying it: with the coil in his mouth, at one of the camp's upright things (SPOTS: the string lights' poles,
##     the bear bag's tree, the party table's legs, the speaker, the pot's posts, the log seats' ends, the girl's
##     chair, and since 7 Dec 2026 the picnic table's north legs), holding E for TIE_TIME ties its end there (he tugs at it, his `drag` clip). The spots he could tie at
##     twinkle while he has it. Then he carries the coil off, the rope paying out behind him, ROPE_LEN at most:
##     pulled taut, it's out of his mouth (as the speaker's cord is). At a second spot, MIN_LEN to ROPE_LEN from the
##     first, and with the line clear of the fire (FIRE_CLEAR), holding E ties it across, KNOT_Y up: the trip line.
##     The coil's left lying at its foot.
##   - The trip: anyone whose step crosses the line (not within END_CLEAR of a knot) while walking or running, the
##     chasers too, goes over (camp_person.gd `trip_over`), unless they're round the cake (gathering) or already
##     down. From 7 to 15 Dec 2026 the camper carrying the lit cake to the girl went over too, with it: the rope across
##     his way (camp_finale.gd). Since 15 Dec 2026, with the cake in his hands, he never does. Their fall is heard HEAR_FALL round (sharp: the others come to look). The second knot gives: the rope
##     lies slack from the first, the coil his to take again and tie somewhere else. The first trip ticks the rope's
##     own task, as it did from 27 Nov to 8 Dec 2026, and since 15 Dec 2026.
##   - Untying: with his mouth empty, holding E at the knot he tied last (UNTIE_TIME) unties it, and the coil's in
##     his mouth again.
##   - Without the camping pack on disk (its licence keeps its files out of the repo), the crate, the barrel and
##     the coil are built here in code; with it, they're its models, made matte as camp_dressing.gd's are.
## Built on 27 Nov 2026 by Claude Code.

const LowPoly := preload("res://scripts/lowpoly.gd")
const Interactable := preload("res://scripts/interactable.gd")
const Player := preload("res://scripts/player.gd")
const ThoughtBubbles := preload("res://scripts/thought_bubbles.gd")
const CampBearBag := preload("res://scripts/camp_bear_bag.gd")
const CampChair := preload("res://scripts/camp_chair.gd")
const CampFire := preload("res://scripts/camp_fire.gd")

const PACK := "res://assets/props/camping_pack/SM_%s.glb"
## The gear corner, from the fire (x, z): the crate (camp_dressing.gd's till 27 Nov 2026), turned CRATE_TURN degrees,
## its size; the barrel at its east side, its size. Both solid (their colliders), so the walkways go round them.
const CRATE_AT := Vector2(8.7, -5.7)
const CRATE_TURN := -10.0
const CRATE := Vector3(0.6, 0.6, 0.62)
const BARREL_OUT := 0.58
const BARREL := Vector3(0.52, 0.9, 0.52)
## The coil: across and how tall; where it sits in his mouth (hung by a loop, upright); how high up he has to be to
## take it (his feet no lower than this under it: player.gd `grab_above`).
const COIL_ACROSS := 0.22
const COIL_TALL := 0.08
const COIL_HOLD := Vector3(0.0, -0.1, -0.05)
const COIL_TURN := Vector3(PI * 0.5, 0.0, 0.0)
const COIL_REACH_UP := 0.45
## The rope: how long, the shortest line worth tying, how high the line is, how far from the fire's middle it must
## stay, and how thick it's drawn.
const ROPE_LEN := 5.5
const LEASH_BACK := 0.25
const MIN_LEN := 1.5
const KNOT_Y := 0.15
const FIRE_CLEAR := 0.75
const ROPE_R := 0.011
## Tying and untying: how long E is held, how far it's heard (m), and how near and how square to a spot he has to be.
const TIE_TIME := 1.2
const UNTIE_TIME := 0.8
const TIE_NOISE := 1.5
const TIE_REACH := 0.7
const TIE_FACING := 110.0
## A step crossing the line this near a knot doesn't count; a fall is heard this far round (m), as his laugh is.
const END_CLEAR := 0.2
## Since 7 Dec 2026: how far across the picnic table its north leg frame's feet stand from its middle (m), under its
## benches (campsite.gd PICNIC_BENCH_OUT).
const PICNIC_FOOT := 1.0
const HEAR_FALL := 8.0
## The spots' twinkle shows this far from him (m).
const GLINT_RANGE := 5.5
const ROPE := Color("cdb88e")
const WOOD := Color("8a6a45")
const WOOD_DARK := Color("5e4630")
const STAVE := Color("7b5a3a")
const HOOP := Color("3e3b38")

## Set before it's added (campsite.gd).
var camp
## The coil (his to carry), the crate and the barrel.
var coil: RigidBody3D
var crate: StaticBody3D
var barrel: StaticBody3D
## The tie spots: each {name, at (the upright's middle at KNOT_Y, in the world), r (its radius: the rope's tied round
## it), up (a Callable: whether it's there)}.
var spots: Array[Dictionary] = []
## The spot tied first, or -1; the one tied second (the line's across), or -1. How many have gone over it.
var first := -1
var second := -1
var trips := 0

var _player: Player
var _ties: Array[Interactable] = []
var _glints: Array[Node3D] = []
var _untie: Interactable
var _line: MeshInstance3D
var _knots: Array[MeshInstance3D] = []
var _drawn_at := Vector3.INF
var _drawn_state := ""
## Where each of the people was last tick (x, z), for the crossing.
var _was := {}


func _ready() -> void:
	var fire: Vector2 = camp.FIRE
	var turn := Basis(Vector3.UP, deg_to_rad(CRATE_TURN))
	crate = _solid(_v3(fire + CRATE_AT), CRATE_TURN, CRATE, "Wooden_Crate", _crate_mesh())
	crate.add_to_group("hop_up")
	var beside := _v3(fire + CRATE_AT) + turn * Vector3(BARREL_OUT, 0, 0)
	barrel = _solid(beside, 0.0, BARREL, "Barrel", _barrel_mesh())
	coil = _build_coil()
	coil.global_position = beside + Vector3(0, BARREL.y, 0)
	# Kept still on the lid till he takes it (solid, so he can't push it off); not his to grab till the tasks are shown.
	coil.freeze = true
	_build_spots()
	for i in spots.size():
		var spot := Interactable.new()
		spot.hold_time = TIE_TIME
		spot.noise = TIE_NOISE
		spot.camp = camp
		spot.reach = TIE_REACH + float(spots[i].r)
		spot.facing = TIE_FACING
		spot.drag = true
		spot.needs = "rope"
		spot.prompt_height = KNOT_Y + 0.3
		spot.position = _ground(spots[i].at)
		spot.enabled = tie_ok.bind(i)
		spot.finished.connect(_tie.bind(i))
		add_child(spot)
		_ties.append(spot)
		var glint := Node3D.new()
		glint.position = spots[i].at + Vector3(0, 0.05, 0)
		glint.add_to_group("shiny")
		glint.set_meta("bubble_range", GLINT_RANGE)
		glint.set_meta("found", true)
		add_child(glint)
		_glints.append(glint)
	_untie = Interactable.new()
	_untie.hold_time = UNTIE_TIME
	_untie.noise = TIE_NOISE
	_untie.camp = camp
	_untie.facing = TIE_FACING
	_untie.drag = true
	_untie.prompt_height = KNOT_Y + 0.3
	_untie.enabled = func() -> bool: return _revealed() and (taut() or first >= 0 and _player != null and _player.held != coil)
	_untie.finished.connect(_untie_knot)
	add_child(_untie)
	_line = MeshInstance3D.new()
	_line.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_line)
	for k in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		LowPoly.add_icosphere(st, Vector3.ZERO, Vector3.ONE * ROPE_R * 2.0, 0, 0.1, 3 + k, func(_n: Vector3) -> Color: return ROPE)
		var knot := MeshInstance3D.new()
		knot.mesh = LowPoly.commit(st)
		knot.visible = false
		add_child(knot)
		_knots.append(knot)


## True while the line's tied across, from `first` to `second`.
func taut() -> bool:
	return first >= 0 and second >= 0


## Since 7 Dec 2026 (camp_finale.gd, the rope across his way): the line's two ends on the ground (x, z), first then
## second, while it's taut; or nothing.
func line() -> PackedVector2Array:
	if not taut():
		return PackedVector2Array()
	return PackedVector2Array([_flat(spots[first].at), _flat(spots[second].at)])


## True if he could tie the rope at spot `i` now: the coil's in his mouth, the spot's there, and it's the first end,
## or a second within reach of the first with the line clear of the fire.
func tie_ok(i: int) -> bool:
	if not _revealed() or _player == null or _player.held != coil or not spots[i].up.call():
		return false
	if first < 0:
		return true
	if taut() or i == first:
		return false
	return line_ok(first, i)


## True if a line from spot `a` to spot `b` may be tied: MIN_LEN to ROPE_LEN long, and FIRE_CLEAR from the fire's
## middle all along.
func line_ok(a: int, b: int) -> bool:
	var pa := _flat(spots[a].at)
	var pb := _flat(spots[b].at)
	var length := pa.distance_to(pb)
	if length < MIN_LEN or length > ROPE_LEN:
		return false
	var fire: Vector2 = camp.FIRE
	return Geometry2D.get_closest_point_to_segment(fire, pa, pb).distance_to(fire) >= FIRE_CLEAR


## The index of the spot called `name`, or -1.
func spot_named(name: String) -> int:
	for i in spots.size():
		if spots[i].name == name:
			return i
	return -1


## True while the rope's tied at the spot called `name` (the first end, or the second).
func tied_to(name: String) -> bool:
	var i := spot_named(name)
	return i >= 0 and (i == first or i == second)


## Since 28 Nov 2026: the spot called `name` has moved to `at` (the girl's chair, dragged: campsite.gd `chair_moved`),
## with its E and its twinkle. Not while the rope's tied there (camp_chair.gd won't be dragged then).
func move_spot(name: String, at: Vector3) -> void:
	var i := spot_named(name)
	if i < 0 or tied_to(name):
		return
	spots[i].at = Vector3(at.x, KNOT_Y, at.z)
	if i < _ties.size():
		_ties[i].position = _ground(spots[i].at)
	if i < _glints.size():
		_glints[i].position = spots[i].at + Vector3(0, 0.05, 0)


## Where the rope's tied round spot `i`: on its side toward `toward` (in the world), KNOT_Y up.
func knot_at(i: int, toward: Vector3) -> Vector3:
	var at: Vector3 = spots[i].at
	var way := _flat3(toward - at)
	if way.length() < 1e-4:
		return at
	return at + way.normalized() * float(spots[i].r)


func _physics_process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		if _player == null:
			return
	_coil_state()
	if first >= 0 and not taut():
		_leash()
	_check_trips()
	for i in spots.size():
		_glints[i].set_meta("found", not tie_ok(i))
	var at := -1
	if taut():
		at = second
	elif first >= 0:
		at = first
	if at >= 0:
		_untie.position = _ground(spots[at].at)
		_untie.reach = TIE_REACH + float(spots[at].r)
	_draw()


## The coil's his to take only once the tutorial has shown the camp's tasks, and not while it's left lying at the
## line's foot. It twinkles while it is.
func _coil_state() -> void:
	var free := _revealed() and not taut()
	if free and not coil.is_in_group("grabbable") and _player.held != coil:
		coil.add_to_group("grabbable")
	elif not free and coil.is_in_group("grabbable") and _player.held != coil:
		coil.remove_from_group("grabbable")
	coil.set_meta("found", not free)


## With one end tied and the coil in his mouth, he can go only ROPE_LEN from the knot: further, it's pulled out of his
## mouth, and back LEASH_BACK, so it's his to pick up again where it lies. Lying, it's kept within reach of the knot.
func _leash() -> void:
	var a := knot_at(first, coil.global_position)
	var reach := _flat3(coil.global_position - a)
	if reach.length() <= ROPE_LEN:
		return
	if _player.held == coil:
		_player._drop()
		ThoughtBubbles.notify(_player, "frustrated")
	if not coil.freeze:
		coil.global_position = Vector3(a.x, coil.global_position.y, a.z) + reach.normalized() * (ROPE_LEN - LEASH_BACK)
		coil.linear_velocity = Vector3.ZERO


## Anyone whose step this tick crossed the line goes over it.
func _check_trips() -> void:
	var line_a := Vector2.ZERO
	var line_b := Vector2.ZERO
	if taut():
		line_a = _flat(spots[first].at)
		line_b = _flat(spots[second].at)
	for person in camp.people:
		var now := _flat(person.global_position)
		var was: Vector2 = _was.get(person, now)
		_was[person] = now
		if not taut() or was.distance_squared_to(now) < 1e-8:
			continue
		var hit = Geometry2D.segment_intersects_segment(was, now, line_a, line_b)
		if hit == null or (hit as Vector2).distance_to(line_a) < END_CLEAR or (hit as Vector2).distance_to(line_b) < END_CLEAR:
			continue
		if person.trip_over(Vector3(now.x - was.x, 0.0, now.y - was.y)):
			_tripped(person)


## Someone's gone over it: heard round, the second knot gives, and since 15 Dec 2026 the rope's own task is done, the
## first time (as from 27 Nov to 8 Dec 2026).
func _tripped(person: Node3D) -> void:
	trips += 1
	var b := second
	second = -1
	var lying := coil.global_position
	_put_down(coil, lying)
	camp.noise(person.global_position, HEAR_FALL, 0.0, true)
	if camp.tasks:
		camp.tasks.done("trip")
	_ties[b].reset()


## E held at spot `i` with the coil: the first end tied there, or the line across to it.
func _tie(i: int) -> void:
	if not tie_ok(i):
		_ties[i].reset()
		return
	if first < 0:
		first = i
	else:
		second = i
		# Out of his mouth: the coil's left lying at the spot's foot, on its far side from the first.
		_player._drop()
		var away := _flat3(spots[i].at - spots[first].at).normalized()
		var foot := _ground(spots[i].at) + away * (float(spots[i].r) + COIL_ACROSS * 0.6)
		_lift(coil)
		coil.global_transform = Transform3D(Basis(), foot)
		coil.reset_physics_interpolation()
		# Nobody's step from before it was tied counts.
		_was.clear()
	_ties[i].reset()


## E held at the last knot with his mouth empty: it's untied, and the coil's in his mouth again.
func _untie_knot() -> void:
	if taut():
		second = -1
	elif first >= 0:
		first = -1
	else:
		return
	_untie.reset()
	_put_down(coil, _player.model.mouth.global_position)
	coil.freeze = true
	_player._grab()


## The rope as it is now: nothing but the coil, or from the first knot to the coil (lying, or in his mouth), or across
## to the second knot and down to the coil at its foot. Drawn again only when it's changed.
func _draw() -> void:
	var state := "%d %d" % [first, second]
	var to := coil.global_position + Vector3(0, COIL_TALL * 0.5, 0)
	if _player and _player.held == coil:
		to = _player.model.mouth.global_position + Vector3(0, -0.03, 0)
	if state == _drawn_state and to.distance_to(_drawn_at) < 0.01:
		return
	_drawn_state = state
	_drawn_at = to
	_knots[0].visible = first >= 0
	_knots[1].visible = taut()
	if first < 0:
		_line.mesh = null
		return
	var color := LowPoly.solid(ROPE)
	var radii := []
	if taut():
		var a := knot_at(first, spots[second].at)
		var b := knot_at(second, spots[first].at)
		_knots[0].position = a
		_knots[1].position = b
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var points := []
		for k in 13:
			var s := k / 12.0
			points.append(a.lerp(b, s) - Vector3(0, 0.012 * 4.0 * s * (1.0 - s), 0))
			radii.append(Vector2(ROPE_R, ROPE_R))
		st.append_from(LowPoly.loft(points, radii, 4, color), 0, Transform3D.IDENTITY)
		st.append_from(LowPoly.loft(_slack(b, to), _radii(14), 4, color), 0, Transform3D.IDENTITY)
		_line.mesh = LowPoly.commit(st)
		return
	var from := knot_at(first, to)
	_knots[0].position = from
	_line.mesh = LowPoly.loft(_slack(from, to), _radii(14), 4, color)


## A slack rope from `from` (a knot) down to the ground, along it, and up to `to`, bowed a little to one side.
func _slack(from: Vector3, to: Vector3) -> Array:
	var g0 := Vector3(from.x, ROPE_R, from.z)
	var g1 := Vector3(to.x, ROPE_R, to.z)
	var length := g0.distance_to(g1)
	var side := Vector3.ZERO
	if length > 0.01:
		side = (g1 - g0).cross(Vector3.UP).normalized() * 0.12 * minf(length, 2.0)
	var mid := g0.lerp(g1, 0.5) + side
	var points := []
	for k in 14:
		var s := k / 13.0
		var p: Vector3 = g0.lerp(mid, s).lerp(mid.lerp(g1, s), s)
		p.y = ROPE_R + (from.y - ROPE_R) * (1.0 - smoothstep(0.0, 0.2, s)) + (to.y - ROPE_R) * smoothstep(0.75, 1.0, s)
		points.append(p)
	return points


func _radii(count: int) -> Array:
	var radii := []
	for k in count:
		radii.append(Vector2(ROPE_R, ROPE_R))
	return radii


## The tie spots (SPOTS), from the camp's things: chosen on 27 Nov 2026 from where the campers walk (a scratch run
## of their routines, 10 minutes: every line between two of these through the middle of the camp was walked across
## within about 40 s, by the keeper, the camper, the low-poly man or the girl, as the line goes).
func _build_spots() -> void:
	var always := func() -> bool: return true
	for i in camp.POLES.size():
		var pole: Vector2 = camp.POLES[i]
		_spot("pole %d" % i, _v3(pole), 0.04, always)
	_spot("bag tree", _v3(camp.FIRE + CampBearBag.TREE), CampBearBag.TRUNK_R.x, always)
	var table: Vector2 = camp.TABLE[0]
	var legs: Vector2 = camp.TABLE_LEGS
	_spot("table leg west", _v3(table + Vector2(-legs.x, legs.y)), 0.03, always)
	_spot("table leg east", _v3(table + Vector2(legs.x, legs.y)), 0.03, always)
	# Since 30 Nov 2026 at the stump the speaker stands on (campsite.gd SPEAKER_STUMP); it was round the speaker itself.
	_spot("speaker", _v3(camp.SPEAKER[0]), camp.SPEAKER_STUMP.x, always)
	var fire = camp.campfire
	for i in 2:
		_spot(CampFire.PARTS[i].replace("_", " "), fire.post_foot(i), CampFire.POST_R, fire.part_is_up.bind(i))
	for i in camp.LOGS.size():
		var seat: Array = camp.LOGS[i]
		var along := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(seat[1]))
		var middle := _v3(seat[0])
		var half: float = float(seat[2]) * 0.5 - 0.1
		_spot("log %d end a" % i, middle + along * half, 0.12, always)
		_spot("log %d end b" % i, middle - along * half, 0.12, always)
	var chair: Node3D = camp.chair
	_spot("chair", chair.to_global(Vector3(CampChair.CHAIR.x, 0, CampChair.CHAIR.y)), 0.22, always)
	# Since 7 Dec 2026 (the rope across his way, camp_finale.gd): the feet of the picnic table's north leg frame, under
	# its benches, where the camper's way to the girl's chair starts, so it can be crossed there wherever her chair is.
	var picnic: Vector2 = camp.PICNIC_AT[0]
	var turn := Basis(Vector3.UP, deg_to_rad(camp.PICNIC_AT[1]))
	for side in [["west", -1.0], ["east", 1.0]]:
		var at := _v3(picnic) + turn * Vector3(camp.PICNIC_LEGS, 0.0, PICNIC_FOOT * side[1])
		_spot("picnic leg %s" % side[0], at, 0.05, always)


func _spot(name: String, at: Vector3, r: float, up: Callable) -> void:
	spots.append({"name": name, "at": Vector3(at.x, KNOT_Y, at.z), "r": r, "up": up})


## A solid prop of the gear corner at `at`, turned `turn` degrees: its collider `size` on the ground, and the pack's
## model `model` if it's on disk (made matte, sat on the ground and fitted to `size`), or `fallback`.
func _solid(at: Vector3, turn: float, size: Vector3, model: String, fallback: Mesh) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = at
	body.rotation.y = deg_to_rad(turn)
	add_child(body)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = Vector3(0, size.y * 0.5, 0)
	body.add_child(col)
	var path := PACK % model
	if ResourceLoader.exists(path):
		var node := _matte((load(path) as PackedScene).instantiate() as Node3D)
		body.add_child(node)
		var box := _bounds(node)
		node.position = Vector3(-box.get_center().x, -box.position.y, -box.get_center().z)
	else:
		var mi := MeshInstance3D.new()
		mi.mesh = fallback
		body.add_child(mi)
	return body


## The coil: a rigid body (a box round it), the pack's coil if it's on disk, else one built here, COIL_ACROSS across,
## its base on its origin.
func _build_coil() -> RigidBody3D:
	var body := RigidBody3D.new()
	body.mass = 0.3
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(COIL_ACROSS, COIL_TALL, COIL_ACROSS)
	col.shape = shape
	col.position = Vector3(0, COIL_TALL * 0.5, 0)
	body.add_child(col)
	var path := PACK % "Rope_Coil"
	if ResourceLoader.exists(path):
		var node := _matte((load(path) as PackedScene).instantiate() as Node3D)
		body.add_child(node)
		var box := _bounds(node)
		var k := COIL_ACROSS / maxf(box.size.x, box.size.z)
		node.scale = Vector3.ONE * k
		node.position = Vector3(-box.get_center().x, -box.position.y, -box.get_center().z) * k
	else:
		var mi := MeshInstance3D.new()
		mi.mesh = _coil_mesh()
		body.add_child(mi)
	body.add_to_group("rope")
	body.add_to_group("shiny")
	body.set_meta("grab_radius", COIL_ACROSS * 0.5)
	body.set_meta("hold_offset", COIL_HOLD)
	body.set_meta("hold_rotation", COIL_TURN)
	body.set_meta("grab_above", COIL_REACH_UP)
	body.continuous_cd = true
	camp.add_child(body)
	return body


## Out of play where it is: frozen, solid to nothing, not to be grabbed (as camp_puzzles.gd `lift`).
func _lift(item: RigidBody3D) -> void:
	if not item.has_meta("camp_layers"):
		item.set_meta("camp_layers", Vector2i(item.collision_layer, item.collision_mask))
	item.freeze = true
	item.collision_layer = 0
	item.collision_mask = 0
	item.remove_from_group("grabbable")


## Back in play at `at`: solid, falling, his to grab (as camp_puzzles.gd `put_down`).
func _put_down(item: RigidBody3D, at: Vector3) -> void:
	item.global_transform = Transform3D(Basis(), at + Vector3.UP * 0.02)
	var layers: Vector2i = item.get_meta("camp_layers", Vector2i(item.collision_layer, item.collision_mask))
	item.collision_layer = layers.x
	item.collision_mask = layers.y
	item.freeze = false
	item.add_to_group("grabbable")
	item.reset_physics_interpolation()


## The code-built crate: a box of planks, darker battens on its edges. Its base on its origin.
func _crate_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, CRATE.y * 0.5, 0)), CRATE - Vector3(0.02, 0.0, 0.02), WOOD)
	var h := CRATE * 0.5
	var b := 0.05
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			LowPoly.add_box(st, Transform3D(Basis(), Vector3(x * (h.x - b * 0.5), h.y, z * (h.z - b * 0.5))),
				Vector3(b, CRATE.y, b), WOOD_DARK)
	for y: float in [b * 0.5, CRATE.y - b * 0.5]:
		for x: float in [-1.0, 1.0]:
			LowPoly.add_box(st, Transform3D(Basis(), Vector3(x * (h.x - b * 0.5), y, 0)), Vector3(b, b, CRATE.z), WOOD_DARK)
		for z: float in [-1.0, 1.0]:
			LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, y, z * (h.z - b * 0.5))), Vector3(CRATE.x, b, b), WOOD_DARK)
	return LowPoly.commit(st)


## The code-built barrel: staves bellied out a little, two dark hoops. Its base on its origin.
func _barrel_mesh() -> Mesh:
	var r := BARREL.x * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centers := []
	var radii := []
	for k in 7:
		var s := k / 6.0
		centers.append(Vector3(0, BARREL.y * s, 0))
		var w := r * (0.88 + 0.12 * sin(PI * s))
		radii.append(Vector2(w, w))
	st.append_from(LowPoly.loft(centers, radii, 10, LowPoly.solid(STAVE)), 0, Transform3D.IDENTITY)
	for y: float in [0.18, BARREL.y - 0.18]:
		var w := r * (0.88 + 0.12 * sin(PI * y / BARREL.y)) + 0.008
		st.append_from(LowPoly.loft([Vector3(0, y - 0.025, 0), Vector3(0, y + 0.025, 0)], [Vector2(w, w), Vector2(w, w)], 10,
			LowPoly.solid(HOOP)), 0, Transform3D.IDENTITY)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, BARREL.y - 0.01, 0)), Vector3(r * 1.5, 0.02, r * 1.5), WOOD)
	return LowPoly.commit(st)


## The code-built coil: four loops of rope laid one on the next, COIL_ACROSS across. Its base on its origin.
func _coil_mesh() -> Mesh:
	var points := []
	var radii := []
	var per := 18
	var thick := 0.012
	for k in 4 * per + 1:
		var turns := float(k) / per
		var t := turns * TAU
		var r := COIL_ACROSS * 0.5 - thick - 0.012 * (0.5 + 0.5 * sin(turns * 2.3))
		points.append(Vector3(cos(t) * r, thick + turns * thick * 1.5, sin(t) * r))
		radii.append(Vector2(thick, thick))
	return LowPoly.loft(points, radii, 5, LowPoly.solid(ROPE))


## The pack's model made matte (as camp_dressing.gd does): rough, no specular, its palette sampled nearest.
func _matte(model: Node3D) -> Node3D:
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if mat == null:
				continue
			var copy := mat.duplicate() as BaseMaterial3D
			copy.roughness = 1.0
			copy.metallic = 0.0
			copy.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
			copy.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			mi.set_surface_override_material(s, copy)
	return model


## The box round a model's meshes, in its own space.
func _bounds(model: Node3D) -> AABB:
	var box := AABB()
	var started := false
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var b := _relative(model, mi) * mi.get_aabb()
		box = b if not started else box.merge(b)
		started = true
	return box


func _relative(root: Node3D, node: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != root:
		t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


func _revealed() -> bool:
	return camp.tasks != null and camp.tasks.revealed


static func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


static func _flat3(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


static func _ground(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


static func _v3(v: Vector2) -> Vector3:
	return Vector3(v.x, 0.0, v.y)

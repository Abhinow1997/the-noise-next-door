extends Node3D
## His scent in the town, for the dogs' noses (since 18 Dec 2026; CHANGE-BRIEF.md, "what phase 5 of the city builds, its
## third piece, the dogs in the town"). The town's rules (the canvas): "His trail is the last 20 s of where he's been ...
## Water washes it out." Built by main.gd `_ready_city()`, with the park's puddle.
##   - **The trail:** a point every STEP he moves while his feet are on the ground (not up on anything, climbing, out on a
##     limb, crawling in the culvert, hidden or curled up), each with when it was laid; standing still, the newest point's
##     time is laid again, so the trail's head stays fresh under him. A point is gone TRAIL_TIME after it was laid.
##   - **The puddle:** the canvas's, in the pocket park, PUDDLE_HALF each way round PUDDLE, drawn only. While he's in it
##     or within SPLASH of its edge he lays none, and the trail there is washed out (`washed`); the next point he lays
##     past it starts the trail afresh (`cut`), so a nose following it can't go on across.
##   - **The ring** (since 18 Dec 2026; CHANGE-BRIEF.md, "what phase 5 of the city builds, its fourth piece, the wrong
##     tree"): "Three laps round a tree make a ring, the strongest scent" (the canvas). Three laps (LAPS) round either of
##     the park's two trees, under its crown (RING_REACH of its trunk), his own feet's (not climbing, on a limb, crawling,
##     curled up or hidden), and dry, lay a ring there. Stepping out from under it, into the water or up the tree starts
##     the count again. A ring lasts RING_TIME; laid round the same tree again, it's laid afresh. It's drawn faint on the
##     ground where he ran (`_draw_ring`), fading over its last RING_FADE: drawn only, deciding nothing.
## Each point keeps its id, counting up from the first; only the oldest go, from the front, so a point's index is its
## id less the first's. Nothing here moves or decides anything for the dogs: dog.gd reads it.

const TRAIL_TIME := 20.0
const STEP := 0.3
## How high his feet can be over the ground and still lay scent.
const GROUND := 0.3
## The puddle (the canvas's, at 13 px a metre: its middle, and half its size each way).
const PUDDLE := Vector2(73.5, 6.8)
const PUDDLE_HALF := Vector2(1.0, 0.54)
## How far round its edge the water splashes, washing the trail too.
const SPLASH := 0.6
const WATER := Color("34506a")
## The ring: how many laps lay it; how far round a tree's trunk they count (under its crown, the maple's reach; the
## oak's is 3.2 m); how long it lasts, and over how much of its end it fades.
const LAPS := 3
const RING_REACH := 2.8
const RING_TIME := 60.0
const RING_FADE := 20.0
## As drawn: how wide its band is, how strong at its middle, its colour (pale, as his trail would be if it showed).
const RING_WIDE := 0.3
const RING_ALPHA := 0.4
const RING_COLOR := Color("f2ead2")

## Set before it's added.
var player: Node3D
## The trees he can ring (city.gd `trees`: each "base", "r0"): the park's oak and maple.
var trees: Array = []

## The game's own clock, on the physics tick.
var clock := 0.0
## The trail, oldest first: each [x, z, time laid, cut, washed]. `first_id` is the oldest's id.
var points: Array = []
var first_id := 0
## How many times he's waded through the water (for the tests).
var wades := 0
## The rings laid, oldest first: each {"tree": one of `trees`, "at": when it was laid, "radius": how far out he ran,
## "mesh": how it's drawn}.
var rings: Array = []
## The tree he's going round now (its index in `trees`, -1 none), and how far round it he's gone (radians, signed).
var lap_tree := -1
var turned := 0.0

var _lap_angle := 0.0
var _lap_r_sum := 0.0
var _lap_n := 0

var _cut := false
var _was_wet := false


func _ready() -> void:
	# After he's moved on each tick (player.gd), as the culvert is.
	process_physics_priority = 1
	_draw_puddle()


func _physics_process(delta: float) -> void:
	clock += delta
	while not points.is_empty() and clock - float(points[0][2]) > TRAIL_TIME:
		points.pop_front()
		first_id += 1
	_fade_rings()
	if player == null:
		return
	var at := Vector2(player.global_position.x, player.global_position.z)
	var wet := in_water(at, SPLASH) and _on_ground()
	_count_laps(at, wet)
	if wet:
		_wash()
		_cut = true
		if not _was_wet:
			wades += 1
	_was_wet = wet
	# Up off the ground the trail stops, and goes on from where he comes down, joined to it.
	if wet or not _on_ground():
		return
	if not points.is_empty() and not _cut:
		var last: Array = points[-1]
		if Vector2(last[0], last[1]).distance_to(at) < STEP:
			last[2] = clock
			return
	points.append([at.x, at.y, clock, _cut, false])
	_cut = false


## True while he lays scent: his feet on the ground and his own.
func _on_ground() -> bool:
	if player.global_position.y > GROUND:
		return false
	for flag: String in ["climbing", "on_limb", "crawling", "resting"]:
		if player.get(flag) == true:
			return false
	return player.get("hiding_in") == null


## True if `at` is in the puddle, or within `margin` of its edge.
static func in_water(at: Vector2, margin := 0.0) -> bool:
	var d := at - PUDDLE
	var a := PUDDLE_HALF.x + margin
	var b := PUDDLE_HALF.y + margin
	return (d.x * d.x) / (a * a) + (d.y * d.y) / (b * b) <= 1.0


func _wash() -> void:
	for p: Array in points:
		if not p[4] and in_water(Vector2(p[0], p[1]), SPLASH):
			p[4] = true


## The id of the newest point laid, or -1.
func head() -> int:
	return -1 if points.is_empty() else first_id + points.size() - 1


## True if point `id` is still there and not washed out.
func has(id: int) -> bool:
	var i := id - first_id
	return i >= 0 and i < points.size() and not points[i][4]


## Where point `id` is (level, on the ground).
func at(id: int) -> Vector3:
	var p: Array = points[id - first_id]
	return Vector3(p[0], 0.0, p[1])


## When point `id` was laid.
func laid(id: int) -> float:
	return float(points[id - first_id][2])


## The point after `id` along the trail, or -1 if `id` is its head or the trail breaks there (washed out, or started
## afresh past the water).
func after(id: int) -> int:
	var next := id + 1
	if not has(id) or not has(next):
		return -1
	if bool(points[next - first_id][3]):
		return -1
	return next


## The newest point within `reach` of `from` (level), not washed out, or -1.
func newest_near(from: Vector3, reach: float) -> int:
	var here := Vector2(from.x, from.z)
	for i in range(points.size() - 1, -1, -1):
		var p: Array = points[i]
		if not p[4] and Vector2(p[0], p[1]).distance_to(here) <= reach:
			return first_id + i
	return -1


## The ring round `tree` that's still there, or {}.
func ring_of(tree: Dictionary) -> Dictionary:
	for ring: Dictionary in rings:
		if ring.tree == tree:
			return ring
	return {}


## The newest ring whose tree is within `reach` of `from` (level), or {}.
func ring_near(from: Vector3, reach: float) -> Dictionary:
	for i in range(rings.size() - 1, -1, -1):
		var base: Vector3 = rings[i].tree.base
		if Vector2(base.x - from.x, base.z - from.z).length() <= reach:
			return rings[i]
	return {}


## How many laps he's made round the tree he's going round now.
func laps() -> float:
	return absf(turned) / TAU


## Counting his laps round the tree he's under (`lap_tree`), laying a ring at LAPS.
func _count_laps(at: Vector2, wet: bool) -> void:
	var i := -1
	if not wet and _can_lap():
		var best := RING_REACH
		for k in trees.size():
			var base: Vector3 = trees[k].base
			var d := Vector2(base.x, base.z).distance_to(at)
			if d <= best:
				best = d
				i = k
	if i != lap_tree:
		lap_tree = i
		turned = 0.0
		_lap_r_sum = 0.0
		_lap_n = 0
		if i >= 0:
			var b: Vector3 = trees[i].base
			_lap_angle = atan2(at.y - b.z, at.x - b.x)
		return
	if i < 0:
		return
	var base: Vector3 = trees[i].base
	var a := atan2(at.y - base.z, at.x - base.x)
	turned += angle_difference(_lap_angle, a)
	_lap_angle = a
	_lap_r_sum += Vector2(base.x, base.z).distance_to(at)
	_lap_n += 1
	if absf(turned) >= LAPS * TAU:
		_lay_ring(trees[i], _lap_r_sum / maxf(_lap_n, 1))
		turned = 0.0
		_lap_r_sum = 0.0
		_lap_n = 0


## True while his laps count: his own feet (a hop's fine), not up the tree, on a limb, in the culvert, curled up or
## hidden.
func _can_lap() -> bool:
	for flag: String in ["climbing", "on_limb", "crawling", "resting"]:
		if player.get(flag) == true:
			return false
	return player.get("hiding_in") == null


func _lay_ring(tree: Dictionary, radius: float) -> void:
	var ring := ring_of(tree)
	if ring.is_empty():
		ring = {"tree": tree}
		rings.append(ring)
	else:
		# Laid afresh: the newest.
		rings.erase(ring)
		rings.append(ring)
		if is_instance_valid(ring.get("mesh")):
			ring.mesh.queue_free()
	ring.at = clock
	ring.radius = clampf(radius, float(tree.r0) + 0.3, RING_REACH)
	ring.mesh = _draw_ring(tree.base, ring.radius)


## Rings gone RING_TIME after they were laid; those near their end fading.
func _fade_rings() -> void:
	for i in range(rings.size() - 1, -1, -1):
		var ring: Dictionary = rings[i]
		var age := clock - float(ring.at)
		if age > RING_TIME:
			if is_instance_valid(ring.get("mesh")):
				ring.mesh.queue_free()
			rings.remove_at(i)
			continue
		if is_instance_valid(ring.get("mesh")):
			var mat: StandardMaterial3D = ring.mesh.material_override
			mat.albedo_color.a = ring_alpha(age)


## How strong the ring is drawn `age` after it was laid: RING_ALPHA, fading to nothing over its last RING_FADE.
static func ring_alpha(age: float) -> float:
	return RING_ALPHA * clampf((RING_TIME - age) / RING_FADE, 0.0, 1.0)


## The ring on the ground round `base`, `radius` out: a soft pale band, strongest at its middle, unlit.
func _draw_ring(base: Vector3, radius: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 48
	var rims := [radius - RING_WIDE * 0.5, radius, radius + RING_WIDE * 0.5]
	var strength := [0.0, 1.0, 0.0]
	for k in n:
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		for band in 2:
			var quad := []
			for corner: Array in [[a0, band], [a1, band], [a1, band + 1], [a0, band + 1]]:
				var r: float = rims[corner[1]]
				quad.append([Vector3(base.x + cos(corner[0]) * r, 0.016, base.z + sin(corner[0]) * r),
					strength[corner[1]]])
			for idx: int in [0, 2, 1, 0, 3, 2]:
				st.set_color(Color(1, 1, 1, quad[idx][1]))
				st.set_normal(Vector3.UP)
				st.add_vertex(quad[idx][0])
	var mesh := MeshInstance3D.new()
	mesh.name = "Ring"
	mesh.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(RING_COLOR, RING_ALPHA)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)
	return mesh


## The puddle on the ground: an ellipse of dark water, a little glossy.
func _draw_puddle() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 28
	for k in n:
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(PUDDLE.x, 0.012, PUDDLE.y))
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(PUDDLE.x + cos(a1) * PUDDLE_HALF.x, 0.012, PUDDLE.y + sin(a1) * PUDDLE_HALF.y))
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(PUDDLE.x + cos(a0) * PUDDLE_HALF.x, 0.012, PUDDLE.y + sin(a0) * PUDDLE_HALF.y))
	var mesh := MeshInstance3D.new()
	mesh.name = "Puddle"
	mesh.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = WATER
	mat.roughness = 0.12
	mat.metallic = 0.35
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)

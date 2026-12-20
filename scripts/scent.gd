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
##   - The ring round a tree (18 Dec 2026, "the wrong tree") is gone since 19 Dec 2026, with the wrong tree
##     (CHANGE-BRIEF.md, "task 7, two dogs shut in the yards").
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


## Set before it's added.
var player: Node3D

## The game's own clock, on the physics tick.
var clock := 0.0
## The trail, oldest first: each [x, z, time laid, cut, washed]. `first_id` is the oldest's id.
var points: Array = []
var first_id := 0
## How many times he's waded through the water (for the tests).
var wades := 0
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
	if player == null:
		return
	var at := Vector2(player.global_position.x, player.global_position.z)
	var wet := in_water(at, SPLASH) and _on_ground()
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

extends Node3D
## teach/'s greybox: a fenced floor, three tents (boxes), a bush, three guards with cones, and a target you move
## with the arrow keys or WASD. Space makes a noise where the target is. F3 shows the occupancy map: the chance the
## target is in each cell, as the guards believe it.
## - The map is occupancy_map.gd (exercises 1 and 3). Every UPDATE_TICKS physics ticks it updates: the chance
##   spreads to where the target could have gone, the cells a guard can see are wiped, and what's left is scaled
##   back up to 1 (update()).
## - A noise puts the chance back where it came from (hear()), and one guard is sent to search there (search.gd,
##   exercise 2). The others who heard it turn to look from where they stand.
## - A guard that sees the target puts all of the chance on it (place()). Hidden in the bush, it's never seen.
## - The fence round the floor is solid, like the tents: the target can't leave the floor, so the chance doesn't
##   either. Off the map is only where it is before anything's been heard, or with nowhere left on the floor.
## It all runs on the physics tick, 60 a second, so it does the same at any frame rate.
## Written by Claude Code on 12 Dec 2026 (CHANGE-BRIEF.md, "teach/"). MIT licence: teach/LICENSE.

const Map := preload("res://occupancy_map.gd")
const Search := preload("res://search.gd")
const GuardScript := preload("res://guard.gd")
const TargetScript := preload("res://target.gd")
const MapView := preload("res://map_view.gd")

## The floor: x from 0 to SIZE.x and z from 0 to SIZE.y, in metres, in cells CELL wide. Its outermost cells are
## the fence, FENCE_HEIGHT high.
const SIZE := Vector2(18.0, 12.0)
const CELL := 0.5
const FENCE_HEIGHT := 0.35
## How often the map updates: every 6 physics ticks, 0.1 s.
const UPDATE_TICKS := 6
## How far a noise carries, in metres.
const HEAR := 8.0
## The tents, as rectangles on the ground: x, z, width and depth, in metres. B and C touch at one corner.
const TENTS: Array[Rect2] = [Rect2(4.0, 4.0, 2.0, 2.0), Rect2(10.0, 2.0, 2.0, 2.0), Rect2(12.0, 4.0, 2.0, 2.0)]
const TENT_NAMES: Array[String] = ["A", "B", "C"]
const TENT_HEIGHT := 1.2
## The bush's middle, a cell's middle. The target's hidden while it's in the bush's cell.
const BUSH := Vector2(15.75, 9.25)
## How close a guard has to be to the bush's middle to see into it, in metres (PEEK in the game).
const PEEK := 1.25
## The guards: where each one stands, and which way it faces there.
const POSTS: Array[Vector2] = [Vector2(2.25, 1.75), Vector2(9.25, 10.75), Vector2(16.75, 3.25)]
const FACING: Array[Vector2] = [Vector2(1.0, 1.0), Vector2(0.0, -1.0), Vector2(-1.0, 1.0)]
## Where the target starts.
const TARGET_START := Vector2(1.25, 10.75)
## The keys, added in code (_enter_tree) so project.godot stays short.
const KEYS := {
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"noise": [KEY_SPACE],
	"map_view": [KEY_F3],
}

## The occupancy map, and exercise 2's code.
var map: Map
var search: Search
## The three guards (guard.gd), the target (target.gd) and the F3 view (map_view.gd).
var guards: Array = []
var target: Node3D
var view: Node3D
## The cells wiped at the last update, what the update cost (microseconds), and how many updates there have been.
var last_seen := PackedInt32Array()
var last_update_usec := 0
var updates := 0
## Where the last noise came from (INF before any).
var last_noise := Vector2.INF
## The checks set this false to drive maps of their own: then the level doesn't update its map.
var auto_update := true
var _astar := AStarGrid2D.new()


func _enter_tree() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in KEYS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)


func _ready() -> void:
	map = Map.new(int(SIZE.x / CELL), int(SIZE.y / CELL), CELL, Vector2.ZERO)
	map.set_walls(_solid_cells())
	_astar.region = Rect2i(0, 0, map.columns, map.rows)
	_astar.cell_size = Vector2(CELL, CELL)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.update()
	for i in map.walls.size():
		if map.walls[i] != 0:
			_astar.set_point_solid(_cell(i), true)
	search = Search.new()
	_build_world()
	for k in POSTS.size():
		var guard: Node3D = GuardScript.new()
		guard.setup(self, k + 1, POSTS[k], FACING[k])
		add_child(guard)
		guards.append(guard)
	target = TargetScript.new()
	target.level = self
	add_child(target)
	target.place_at(TARGET_START)
	view = MapView.new()
	view.level = self
	add_child(view)


func _physics_process(_delta: float) -> void:
	# A guard that sees the target puts all of the chance on it.
	var seen_target := false
	for guard in guards:
		guard.sees_target = not target.hidden and guard.sees(target.ground())
		if guard.sees_target:
			seen_target = true
	if seen_target:
		map.place(target.ground())
	# update()'s three steps, with what the guards see worked out after the spread, and only for cells that hold
	# some chance: wiping an empty cell changes nothing, and testing every cell would cost several milliseconds.
	if auto_update and Engine.get_physics_frames() % UPDATE_TICKS == 0:
		var began := Time.get_ticks_usec()
		map.spread()
		last_seen = seen_cells(true)
		map.clear(last_seen)
		map.normalise()
		last_update_usec = Time.get_ticks_usec() - began
		updates += 1


## A noise from `at`, as Space makes it where the target is: the map hears it, every guard in earshot turns to
## look, and one guard is sent to search there (search.gd, exercise 2).
func noise(at: Vector2) -> void:
	last_noise = at
	map.hear(at)
	for guard in guards_who_heard(at):
		guard.glance(at)
	search.send_guard(self, at)


## The guards within HEAR of `at`, in their order: guard 1, 2, 3.
func guards_who_heard(at: Vector2) -> Array:
	return guards.filter(func(guard) -> bool: return guard.ground().distance_to(at) <= HEAR)


## Where a guard looks into a hiding spot from: the bush's middle, if `at` is in the bush's cell; Vector2.INF if
## `at` isn't in a hiding spot.
func hiding_spot_at(at: Vector2) -> Vector2:
	return BUSH if in_bush(at) else Vector2.INF


## True if `at` is in the bush's cell.
func in_bush(at: Vector2) -> bool:
	return map.cell_at(at) == map.cell_at(BUSH)


## True if the target could stand at `at`: on the floor, and not in a tent.
func open_at(at: Vector2) -> bool:
	var i := map.cell_at(at)
	return i >= 0 and map.walls[i] == 0


## The cells any guard can see now, lowest first, each once. With `holding`, only those that hold some chance.
func seen_cells(holding := false) -> PackedInt32Array:
	var marks := PackedByteArray()
	marks.resize(map.chance.size())
	for guard in guards:
		for i in map.cells_within(guard.ground(), GuardScript.REACH):
			if marks[i] == 0 and (not holding or map.chance[i] > 0.0) and sees_cell(guard, i):
				marks[i] = 1
	var seen := PackedInt32Array()
	for i in marks.size():
		if marks[i] != 0:
			seen.append(i)
	return seen


## The cells `guard` can see now, lowest first.
func cells_seen_by(guard: Node3D) -> PackedInt32Array:
	var seen := PackedInt32Array()
	for i in map.cells_within(guard.ground(), GuardScript.REACH):
		if sees_cell(guard, i):
			seen.append(i)
	return seen


## True if `guard` can see the middle of cell `i`: in its cone (guard.gd sees()), with no tent in the way. The
## bush's cell only from PEEK or nearer.
func sees_cell(guard: Node3D, i: int) -> bool:
	var middle := map.centre(i)
	if in_bush(middle) and guard.ground().distance_to(BUSH) > PEEK:
		return false
	return guard.sees(middle)


## True if no tent stands between `from` and `to` on the ground. A line through the corner where two tents touch
## counts as blocked.
func clear_line(from: Vector2, to: Vector2) -> bool:
	for tent in TENTS:
		if _crosses(from, to, tent):
			return false
	return true


## The way along the floor from `from` to `to`, round the tents: points in metres, the last one `to` itself. A
## step on a corner way only where neither cell beside it is a tent, as the map's spread has it.
func path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	var start := map.nearest_open(from)
	var end := map.nearest_open(to)
	if start < 0 or end < 0:
		return points
	for cell in _astar.get_id_path(_cell(start), _cell(end)):
		points.append(map.centre(cell.y * map.columns + cell.x))
	if points.size() > 1:
		# It's in its first cell already.
		points.remove_at(0)
	if points.is_empty():
		points.append(to)
	else:
		points[points.size() - 1] = to
	return points


## How far it is from `from` to `to` along path(), in metres.
func walk_length(from: Vector2, to: Vector2) -> float:
	var length := 0.0
	var at := from
	for point in path(from, to):
		length += at.distance_to(point)
		at = point
	return length


## What's solid at cell `i`: "tent A", "tent B", "tent C" or "the fence", or "" if it's open.
func solid_at(i: int) -> String:
	var middle := map.centre(i)
	for k in TENTS.size():
		if TENTS[k].has_point(middle):
			return "tent " + TENT_NAMES[k]
	return "the fence" if map.walls[i] != 0 else ""


## Cell `i` as (column, row).
func cell_name(i: int) -> String:
	var cell := _cell(i)
	return "(%d, %d)" % [cell.x, cell.y]


func _cell(i: int) -> Vector2i:
	return Vector2i(i % map.columns, floori(float(i) / map.columns))


## The solid cells, 1 for solid and 0 for open: the fence, the floor's outermost cells, and every cell whose middle
## is in a tent.
func _solid_cells() -> PackedByteArray:
	var solid := PackedByteArray()
	solid.resize(map.columns * map.rows)
	for i in solid.size():
		var cell := _cell(i)
		if cell.x == 0 or cell.y == 0 or cell.x == map.columns - 1 or cell.y == map.rows - 1:
			solid[i] = 1
		for tent in TENTS:
			if tent.has_point(map.centre(i)):
				solid[i] = 1
	return solid


## Whether the line from `a` to `b` passes through `box`, its edges and corners counted in.
static func _crosses(a: Vector2, b: Vector2, box: Rect2) -> bool:
	var along := b - a
	var enter := 0.0
	var leave := 1.0
	for axis in 2:
		var low := box.position[axis]
		var high := box.end[axis]
		if absf(along[axis]) < 1e-9:
			if a[axis] < low or a[axis] > high:
				return false
			continue
		var t_low := (low - a[axis]) / along[axis]
		var t_high := (high - a[axis]) / along[axis]
		enter = maxf(enter, minf(t_low, t_high))
		leave = minf(leave, maxf(t_low, t_high))
		if enter > leave:
			return false
	return true


func _build_world() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = SIZE
	ground.mesh = plane
	ground.position = Vector3(SIZE.x * 0.5, 0.0, SIZE.y * 0.5)
	ground.material_override = _material(Color(0.3, 0.34, 0.29))
	add_child(ground)
	# The fence: a low wall over the outermost cells, all round.
	var rails: Array[Rect2] = [Rect2(0.0, 0.0, SIZE.x, CELL), Rect2(0.0, SIZE.y - CELL, SIZE.x, CELL),
		Rect2(0.0, CELL, CELL, SIZE.y - 2.0 * CELL), Rect2(SIZE.x - CELL, CELL, CELL, SIZE.y - 2.0 * CELL)]
	for rail in rails:
		var wall := MeshInstance3D.new()
		var plank := BoxMesh.new()
		plank.size = Vector3(rail.size.x, FENCE_HEIGHT, rail.size.y)
		wall.mesh = plank
		wall.position = Vector3(rail.get_center().x, FENCE_HEIGHT * 0.5, rail.get_center().y)
		wall.material_override = _material(Color(0.45, 0.36, 0.26))
		add_child(wall)
	for k in TENTS.size():
		var tent := TENTS[k]
		var box := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = Vector3(tent.size.x, TENT_HEIGHT, tent.size.y)
		box.mesh = shape
		box.position = Vector3(tent.get_center().x, TENT_HEIGHT * 0.5, tent.get_center().y)
		box.material_override = _material(Color(0.8, 0.72, 0.56))
		add_child(box)
		var name_label := Label3D.new()
		name_label.text = "tent " + TENT_NAMES[k]
		name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		name_label.font_size = 48
		name_label.position = Vector3(tent.get_center().x, TENT_HEIGHT + 0.4, tent.get_center().y)
		add_child(name_label)
	var bush := MeshInstance3D.new()
	var leaves := SphereMesh.new()
	leaves.radius = 0.45
	leaves.height = 0.7
	bush.mesh = leaves
	bush.position = Vector3(BUSH.x, 0.3, BUSH.y)
	bush.material_override = _material(Color(0.2, 0.5, 0.22))
	add_child(bush)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55.0, 35.0, 0.0)
	add_child(sun)
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.1, 0.12, 0.15)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.7, 0.72, 0.75)
	environment.ambient_light_energy = 0.5
	world.environment = environment
	add_child(world)
	var camera := Camera3D.new()
	add_child(camera)
	camera.look_at_from_position(Vector3(SIZE.x * 0.5, 13.0, SIZE.y + 4.5), Vector3(SIZE.x * 0.5, 0.0, SIZE.y * 0.52))
	camera.current = true
	var layer := CanvasLayer.new()
	add_child(layer)
	var hint := Label.new()
	hint.text = "Move: arrow keys    Noise: Space    Map: F3"
	hint.position = Vector2(16.0, 12.0)
	hint.add_theme_font_size_override("font_size", 18)
	layer.add_child(hint)


func _material(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	return material

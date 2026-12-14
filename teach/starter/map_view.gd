extends Node3D
## The F3 view: the occupancy map, drawn on the ground. F3 (the `map_view` action) shows and hides it.
## - Heat: the chance the target is in each cell, brightest in the likeliest, fading over DECADES powers of ten
##   below it. Blue: the cells the guards wiped at the last update. The solid cells, the tents' and the fence's,
##   faintly dark.
## - A white ring round the last noise, and a yellow line from each guard searching to where it's searching.
## - In the bottom-left corner: how much of the chance is off the map, the likeliest cell's, and what the last
##   update cost.
## It reads the level's map and writes nothing. Made in code, with unshaded StandardMaterial3Ds, as the game's
## (scripts/leads_view.gd).
## Written by Claude Code on 12 Dec 2026 (CHANGE-BRIEF.md, "teach/"). MIT licence: teach/LICENSE.

## How far over the ground the heat lies, and the rings and lines over it, in metres: over the cones (0.03 m).
const HEAT_UP := 0.05
const LINE_UP := 0.07
const LINE_WIDTH := 0.07
const RING_STEPS := 48
## The likeliest cell's colour, the faintest's, and how many powers of ten below the likeliest it shows.
const HOT := Color(1.0, 0.95, 0.45, 0.85)
const COOL := Color(0.8, 0.12, 0.05, 0.3)
const DECADES := 3.0
const WIPED := Color(0.3, 0.7, 1.0, 0.4)
const TENT := Color(0.0, 0.0, 0.0, 0.3)
const RING := Color(1.0, 1.0, 1.0, 0.95)
const LINE := Color(1.0, 0.85, 0.2, 0.95)

## The level (level.gd), whose map this reads.
var level: Node3D

var _image: Image
var _texture: ImageTexture
var _pixels := PackedByteArray()
var _wiped := PackedByteArray()
var _lines: ImmediateMesh
var _layer: CanvasLayer
var _label: Label


func _ready() -> void:
	var map = level.map
	_image = Image.create_empty(map.columns, map.rows, false, Image.FORMAT_RGBA8)
	_texture = ImageTexture.create_from_image(_image)
	_pixels.resize(map.columns * map.rows * 4)
	_wiped.resize(map.columns * map.rows)
	var heat := StandardMaterial3D.new()
	heat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	heat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	heat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	heat.cull_mode = BaseMaterial3D.CULL_DISABLED
	heat.albedo_texture = _texture
	heat.render_priority = 1
	var quad := MeshInstance3D.new()
	quad.mesh = _grid_quad(map.corner, Vector2(map.columns, map.rows) * map.cell_size)
	quad.material_override = heat
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(quad)
	var lines := StandardMaterial3D.new()
	lines.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lines.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lines.vertex_color_use_as_albedo = true
	lines.cull_mode = BaseMaterial3D.CULL_DISABLED
	lines.render_priority = 2
	_lines = ImmediateMesh.new()
	var drawn := MeshInstance3D.new()
	drawn.mesh = _lines
	drawn.material_override = lines
	drawn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(drawn)
	_layer = CanvasLayer.new()
	add_child(_layer)
	_label = Label.new()
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	_label.add_theme_font_size_override("font_size", 16)
	_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_layer.add_child(_label)
	show_map(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("map_view") and not event.is_echo():
		show_map(not visible)


## Shows or hides it.
func show_map(on: bool) -> void:
	visible = on
	_layer.visible = on


func _process(_delta: float) -> void:
	if not visible:
		return
	_draw_heat()
	_draw_lines()
	var map = level.map
	var likeliest := 0.0
	for c in map.chance:
		likeliest = maxf(likeliest, c)
	_label.text = "Occupancy map (F3)\noff the map %.2f, the likeliest cell %.3f\nlast update %.2f ms" % [map.off,
		likeliest, level.last_update_usec / 1000.0]


## The heat, the wiped cells and the tents, a pixel a cell, into the texture.
func _draw_heat() -> void:
	var map = level.map
	var top := 0.0
	for c in map.chance:
		top = maxf(top, c)
	_wiped.fill(0)
	for i in level.last_seen:
		_wiped[i] = 1
	for i in map.chance.size():
		var colour := Color(0.0, 0.0, 0.0, 0.0)
		if map.walls[i] != 0:
			colour = TENT
		elif map.chance[i] > 0.0 and top > 0.0:
			var t := clampf(1.0 + log(map.chance[i] / top) / (DECADES * log(10.0)), 0.0, 1.0)
			if t > 0.0:
				colour = COOL.lerp(HOT, t)
		elif _wiped[i] != 0:
			colour = WIPED
		_pixels[i * 4] = colour.r8
		_pixels[i * 4 + 1] = colour.g8
		_pixels[i * 4 + 2] = colour.b8
		_pixels[i * 4 + 3] = colour.a8
	_image.set_data(map.columns, map.rows, false, Image.FORMAT_RGBA8, _pixels)
	_texture.update(_image)


## The ring round the last noise, and a line from each guard searching to where it's searching.
func _draw_lines() -> void:
	_lines.clear_surfaces()
	var searching: Array = level.guards.filter(func(guard) -> bool: return guard.search_at != Vector2.INF)
	if level.last_noise == Vector2.INF and searching.is_empty():
		return
	_lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	if level.last_noise != Vector2.INF:
		_ring(level.last_noise, level.map.LEAD_DISC * 0.5, RING)
	for guard in searching:
		_line(guard.ground(), guard.search_at, LINE)
	_lines.surface_end()


func _line(from: Vector2, to: Vector2, colour: Color) -> void:
	var along := to - from
	if along.length() < 0.01:
		return
	var side := along.normalized().orthogonal() * LINE_WIDTH * 0.5
	var corners: Array[Vector2] = [from - side, from + side, to + side, from - side, to + side, to - side]
	for corner in corners:
		_lines.surface_set_color(colour)
		_lines.surface_add_vertex(Vector3(corner.x, LINE_UP, corner.y))


func _ring(at: Vector2, radius: float, colour: Color) -> void:
	var inner := radius - LINE_WIDTH * 0.5
	var outer := radius + LINE_WIDTH * 0.5
	for s in RING_STEPS:
		var a := Vector2.from_angle(TAU * s / RING_STEPS)
		var b := Vector2.from_angle(TAU * (s + 1) / RING_STEPS)
		var corners: Array[Vector2] = [at + a * inner, at + a * outer, at + b * outer, at + a * inner, at + b * outer,
			at + b * inner]
		for corner in corners:
			_lines.surface_set_color(colour)
			_lines.surface_add_vertex(Vector3(corner.x, LINE_UP, corner.y))


## A flat quad over the grid, its texture's pixel (column, row) over cell (column, row).
func _grid_quad(corner: Vector2, size: Vector2) -> ArrayMesh:
	var a := Vector3(corner.x, HEAT_UP, corner.y)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([a, a + Vector3(size.x, 0.0, 0.0), a + Vector3(size.x, 0.0, size.y),
		a + Vector3(0.0, 0.0, size.y)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

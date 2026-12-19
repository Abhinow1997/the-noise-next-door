extends Node3D
## The occupancy map's debug view (CHANGE-BRIEF.md, "The debug view", 10 Dec 2026). F3, the `ai_debug` action
## (main.gd INPUTS), shows and hides it.
## - On the ground: the chance he's there, as heat, brightest in the likeliest cell and fading over DECADES powers of
##   ten below it; the cells the last update wiped, in blue; the walls the map read, faintly; and each lead as a ring
##   the width of the spot a noise puts the chance on, inside a fainter one CLAIM round, where a noise is the same lead,
##   with a line to it from the man sent to it, if someone is. Since 11 Dec 2026, after a lost chase, each man's one
##   look (camp_leads.gd `after_look`) as a ring of its own colour, with a line to it from him, till he's looked.
## - In the bottom-left corner: whether the map's asleep, how many leads there are, and the last update's cost.
## It reads the map (camp_leads.gd) and writes nothing to it. Made in code, with unshaded StandardMaterial3Ds.
## Written by Claude Code on 10 Dec 2026.

const OccupancyMap := preload("res://scripts/occupancy_map.gd")
const CampLeads := preload("res://scripts/camp_leads.gd")
const TitleMenu := preload("res://scripts/title_menu.gd")

## How far over the ground the heat lies, and the rings over it (m): above the cones (vision_cone.gd, 0.03 m).
const HEAT_UP := 0.06
const RING_UP := 0.08
const RING_WIDTH := 0.07
const RING_STEPS := 48
## The heat: the likeliest cell's colour, the faintest's, and how many powers of ten below the likeliest it shows.
const HOT := Color(1.0, 0.95, 0.45, 0.85)
const COOL := Color(0.8, 0.12, 0.05, 0.3)
const DECADES := 3.0
const CLEARED := Color(0.3, 0.7, 1.0, 0.4)
const WALL := Color(0.0, 0.0, 0.0, 0.3)
const LEAD := Color(1.0, 1.0, 1.0, 0.95)
const CLAIM_RING := Color(1.0, 1.0, 1.0, 0.35)
## A look after a lost chase.
const LOOK := Color(0.45, 1.0, 0.75, 0.95)
## The line from a lead's man to it, and how wide.
const MAN_LINE := Color(1.0, 0.85, 0.2, 0.95)
const LINE_WIDTH := 0.06

## The map's authority, which this reads.
var leads: CampLeads

var _heat: MeshInstance3D
var _image: Image
var _texture: ImageTexture
var _pixels := PackedByteArray()
var _cleared_mark := PackedByteArray()
var _rings: ImmediateMesh
var _layer: CanvasLayer
var _label: Label
## The update last drawn (camp_leads.gd `updates`), and whether the map was awake then.
var _drawn := -1
var _drawn_awake := false


func _ready() -> void:
	var map := leads.map
	_image = Image.create_empty(map.columns, map.rows, false, Image.FORMAT_RGBA8)
	_texture = ImageTexture.create_from_image(_image)
	_pixels.resize(map.columns * map.rows * 4)
	_cleared_mark.resize(map.columns * map.rows)
	var heat := StandardMaterial3D.new()
	heat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	heat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	heat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	heat.cull_mode = BaseMaterial3D.CULL_DISABLED
	heat.albedo_texture = _texture
	# Over the cones, which are see-through too.
	heat.render_priority = 1
	_heat = MeshInstance3D.new()
	_heat.mesh = _grid_quad(map)
	_heat.material_override = heat
	_heat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_heat)
	var lines := StandardMaterial3D.new()
	lines.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lines.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lines.vertex_color_use_as_albedo = true
	lines.cull_mode = BaseMaterial3D.CULL_DISABLED
	lines.render_priority = 2
	_rings = ImmediateMesh.new()
	var rings := MeshInstance3D.new()
	rings.mesh = _rings
	rings.material_override = lines
	rings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rings)
	_layer = CanvasLayer.new()
	_layer.layer = 110
	add_child(_layer)
	_label = Label.new()
	_label.add_theme_font_override("font", TitleMenu.FONT)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	_label.add_theme_font_size_override("font_size", 16)
	_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_layer.add_child(_label)
	_show(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ai_debug") and not event.is_echo():
		_show(not visible)


## True while it's showing.
func showing() -> bool:
	return visible


func _show(on: bool) -> void:
	visible = on
	_layer.visible = on
	_drawn = -1


func _process(_delta: float) -> void:
	if not visible:
		return
	if leads.updates != _drawn or leads.awake != _drawn_awake:
		_drawn = leads.updates
		_drawn_awake = leads.awake
		_draw_heat()
	# The men move every frame, so the leads are drawn every frame.
	_draw_rings()
	if not leads.walls_read:
		_label.text = "Occupancy map (F3)\nreading its walls"
	elif leads.awake:
		var looking := _looking()
		_label.text = "Occupancy map (F3)\nawake, %d %s%s\nlast update %.2f ms, most in one tick %.2f ms" % [
			leads.leads.size(), "lead" if leads.leads.size() == 1 else "leads",
			"" if leads.chasers.is_empty() else ", %d %s after a chase" % [looking.size(),
				"look" if looking.size() == 1 else "looks"],
			leads.last_update_usec / 1000.0, leads.last_most_usec / 1000.0]
	else:
		_label.text = "Occupancy map (F3)\nasleep"


## The heat, the cleared cells and the walls, a pixel a cell, into the texture.
func _draw_heat() -> void:
	var map := leads.map
	var top := 0.0
	for c in map.chance:
		top = maxf(top, c)
	_cleared_mark.fill(0)
	for i in leads.cleared:
		_cleared_mark[i] = 1
	for i in map.chance.size():
		var colour := Color(0, 0, 0, 0)
		if map.walls[i] != 0:
			colour = WALL
		elif map.chance[i] > 0.0 and top > 0.0:
			var t := clampf(1.0 + log(map.chance[i] / top) / (DECADES * log(10.0)), 0.0, 1.0)
			if t > 0.0:
				colour = COOL.lerp(HOT, t)
		elif _cleared_mark[i] != 0:
			colour = CLEARED
		if not leads.awake and colour.a > 0.0 and map.walls[i] == 0:
			# Asleep, what it last had, greyed.
			var grey := colour.get_luminance()
			colour = Color(grey, grey, grey, colour.a * 0.5)
		_pixels[i * 4] = colour.r8
		_pixels[i * 4 + 1] = colour.g8
		_pixels[i * 4 + 2] = colour.b8
		_pixels[i * 4 + 3] = colour.a8
	_image.set_data(map.columns, map.rows, false, Image.FORMAT_RGBA8, _pixels)
	_texture.update(_image)


## Each lead's two rings, and the line from its man; each look after a lost chase that's still to come or under way,
## and the line from its man.
func _draw_rings() -> void:
	_rings.clear_surfaces()
	var looking := _looking()
	if leads.leads.is_empty() and looking.is_empty():
		return
	_rings.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for lead in leads.leads:
		_ring(lead.at, OccupancyMap.LEAD_DISC * 0.5, LEAD)
		_ring(lead.at, CampLeads.CLAIM, CLAIM_RING)
		var man := lead.man as Node3D
		if man:
			_line(Vector2(man.global_position.x, man.global_position.z), lead.at, MAN_LINE)
	for man: Node3D in looking:
		var at: Vector2 = leads.looks[man]
		_ring(at, OccupancyMap.LEAD_DISC * 0.5, LOOK)
		_line(Vector2(man.global_position.x, man.global_position.z), at, MAN_LINE)
	_rings.surface_end()


## The men who lost him in a chase who've gone to take their one look and haven't yet.
func _looking() -> Array[Node3D]:
	var found: Array[Node3D] = []
	for man in leads.chasers:
		if leads.looks.has(man):
			found.append(man as Node3D)
	return found


## A flat strip from `from` to the edge of the ring round `to`.
func _line(from: Vector2, to: Vector2, colour: Color) -> void:
	var along := to - from
	var length := along.length() - OccupancyMap.LEAD_DISC * 0.5
	if length <= 0.0:
		return
	along = along.normalized()
	var end := from + along * length
	var side := along.orthogonal() * LINE_WIDTH * 0.5
	var corners: Array[Vector2] = [from - side, from + side, end + side, from - side, end + side, end - side]
	for corner in corners:
		_rings.surface_set_color(colour)
		_rings.surface_add_vertex(Vector3(corner.x, RING_UP, corner.y))


func _ring(at: Vector2, radius: float, colour: Color) -> void:
	var inner := radius - RING_WIDTH * 0.5
	var outer := radius + RING_WIDTH * 0.5
	for s in RING_STEPS:
		var a := Vector2.from_angle(TAU * s / RING_STEPS)
		var b := Vector2.from_angle(TAU * (s + 1) / RING_STEPS)
		var corners: Array[Vector2] = [at + a * inner, at + a * outer, at + b * outer, at + a * inner, at + b * outer,
			at + b * inner]
		for corner in corners:
			_rings.surface_set_color(colour)
			_rings.surface_add_vertex(Vector3(corner.x, RING_UP, corner.y))


## A flat quad over the grid, its texture's pixel (column, row) over cell (column, row).
func _grid_quad(map: OccupancyMap) -> ArrayMesh:
	var a := Vector3(map.corner.x, HEAT_UP, map.corner.y)
	var size := Vector2(map.columns, map.rows) * map.cell_size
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

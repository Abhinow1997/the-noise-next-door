extends Node3D
## The diner's look (since 18 Dec 2026; CHANGE-BRIEF.md, "Revised 18 Dec 2026: the diner's look"): the author, of the
## grey box town.gd builds for the Bottomless Cup, "the building has no aspects of details that its a restratant"; of
## three looks shown as stills in the game, "A: chrome diner". Drawn over that box on the two sides the game camera
## sees, its back on the service yard and its west side over the patio, and low on them, since from the yard the camera
## shows the back wall only to about 2.2 m:
##   - its walls ribbed stainless steel, two red bands round them and a red cap along the roof's edge;
##   - its windows down the west side (the ones town.gd draws) lit warm, chrome-framed, red booths and a table in each,
##     a diner in two of them, a lamp hanging over each table; "Open" in pink neon in the one nearest the yard;
##   - on the back, the steel back door with a push bar and its little window lit, a caged lamp over it; the kitchen's
##     hatch lit, a steel sill with two plates (one with a burger), a heat lamp, utensils hanging inside; the kitchen's
##     extract fan, its duct up past the roof's edge, grease under it; a drainpipe at the corner;
##   - its name in red neon on a dark sign out from the west wall's south end, where the patio and the yard both see it;
##   - the neon cup on its post by the yard, in teal tubes with pink steam, open so it hides little of the patio behind.
## Nothing here is solid, moves or decides anything: no colliders, so the town's walkways and everyone's sight are as they
## were; its lights are for the look alone (being seen further in light is phase 3's, CHANGE-BRIEF.md "Level 2"). No
## asset is loaded but the game's own font: every piece is a box drawn here. Built once by town.gd `_build_diner()`.

const LowPoly := preload("res://scripts/lowpoly.gd")
const TitleMenu := preload("res://scripts/title_menu.gd")

## The windows town.gd draws down the west side: the first this far in from its north end, one every so far while
## there's room before its south end, each this wide, from and to (m up).
const WIN_FROM := 1.0
const WIN_EVERY := 2.2
const WIN_ROOM := 1.5
const WIN_WIDE := 1.6
const WIN_LO := 0.9
const WIN_HI := 2.4
## The steel: a rib every so far up (left off the west side round its windows); its two red bands (from, to m up); the
## parapet over the roof, town.gd's.
const RIB_EVERY := 0.22
const BANDS: Array[Vector2] = [Vector2(0.72, 0.84), Vector2(2.62, 2.74)]
const PARAPET := 0.4
## The name's sign: this far in from the west wall's south end, out from it this far, from and to (m up).
const SIGN_IN := 0.45
const SIGN_OUT := 1.55
const SIGN_LO := 2.45
const SIGN_HI := 3.45
const SIGN_TEXT := "Bottomless\nCup"
## The kitchen's extract fan on the back wall (x from, to; m up from, to), its duct's top.
const FAN := Rect2(45.6, 2.2, 1.2, 0.95)
const DUCT_TOP := 4.5
## The neon cup: its middle this far over the post's top; its outline (m, across and up from its middle).
const CUP_OVER := 0.6
const CUP: Array[Vector2] = [Vector2(-0.34, 0.12), Vector2(-0.26, -0.28), Vector2(0.26, -0.28), Vector2(0.34, 0.12),
	Vector2(-0.34, 0.12)]
const HANDLE: Array[Vector2] = [Vector2(0.31, 0.04), Vector2(0.47, 0.0), Vector2(0.47, -0.12), Vector2(0.28, -0.18)]
const SAUCER: Array[Vector2] = [Vector2(-0.48, -0.36), Vector2(0.48, -0.36)]

const STEEL := Color("a3acb6")
const RIB := Color("c3cad2")
const RED := Color("b8333a")
const CHROME := Color("d6dce2")
const BOOTH := Color("8e1f2a")
const TABLE := Color("3a3a40")
const DOOR_STEEL := Color("7d868f")
const DARK := Color("2a2a2a")
const SIGN_BOARD := Color("1d2540")
const PLATE := Color("f2f0ea")
const BUN := Color("c8904f")
const FAN_GREY := Color("5a5d62")
const SLAT := Color("8a8e94")
const DUCT := Color("6a6d72")
const PIPE := Color("7a7d82")
const SHIRT := Color("3a5068")
const HAIR := Color("2a2420")
## Light from inside, the hatch's, the heat lamp's; the neon's three colours.
const WARM := Color("ffd59e")
const KITCHEN := Color("ffc27a")
const HEAT := Color("ff8a3a")
const TEAL := Color("4ff0e0")
const PINK := Color("ff4fa0")
const RED_NEON := Color("ff3b4a")
## How bright each glows (the scene glows above 1, main.gd): the windows a little, lamps and neon well over.
const WINDOW_GLOW := 1.15
const LAMP_GLOW := 5.0
const NEON_GLOW := 3.0

var _rect: Rect2
var _high: float
var _door: Vector2
var _hatch: Vector2
var _post: Vector2
var _post_high: float
var _st: SurfaceTool
var _glows := {}


## The diner's box (x, z), its height, its back door and hatch (x from, to), the neon post (x, z) and its height:
## town.gd's numbers.
func setup(rect: Rect2, high: float, door: Vector2, hatch: Vector2, post: Vector2, post_high: float) -> Node3D:
	name = "DinerLook"
	_rect = rect
	_high = high
	_door = door
	_hatch = hatch
	_post = post
	_post_high = post_high
	return self


func _ready() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_walls()
	_windows()
	_back()
	_name_sign()
	_neon_cup()
	var mesh := MeshInstance3D.new()
	mesh.name = "DinerDressing"
	mesh.mesh = LowPoly.commit(_st)
	add_child(mesh)
	for key: String in _glows:
		var glow: Array = _glows[key]
		var mi := MeshInstance3D.new()
		mi.name = "DinerGlow"
		mi.mesh = (glow[0] as SurfaceTool).commit()
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color.BLACK
		mat.emission_enabled = true
		mat.emission = glow[1]
		mat.emission_energy_multiplier = glow[2]
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


## The west face's x and the back face's z.
func _x0() -> float:
	return _rect.position.x


func _z1() -> float:
	return _rect.end.y


## The surface for everything that glows in `color` at `energy`.
func _glow(color: Color, energy: float) -> SurfaceTool:
	var key := "%s %s" % [color.to_html(), energy]
	if not _glows.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_glows[key] = [st, color, energy]
	return _glows[key][0]


## A box from corner `a` to corner `b`.
func _box(st: SurfaceTool, a: Vector3, b: Vector3, color: Color) -> void:
	LowPoly.add_box(st, Transform3D(Basis(), (a + b) * 0.5), (b - a).abs(), color)


## A box on the west face: z from, to; m up from, to; out from the wall from, to.
func _west(st: SurfaceTool, z0: float, z1: float, y0: float, y1: float, d0: float, d1: float, color := Color.WHITE) -> void:
	_box(st, Vector3(_x0() - d1, y0, z0), Vector3(_x0() - d0, y1, z1), color)


## A box on the back face: x from, to; m up from, to; out from the wall from, to.
func _back_box(st: SurfaceTool, x0: float, x1: float, y0: float, y1: float, d0: float, d1: float,
		color := Color.WHITE) -> void:
	_box(st, Vector3(x0, y0, _z1() + d0), Vector3(x1, y1, _z1() + d1), color)


## A tube of radius `r` through `points`, each segment a box, turned about its length to face `up`.
func _tube(st: SurfaceTool, points: Array, r: float, up: Vector3) -> void:
	for i in points.size() - 1:
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var along := b - a
		if along.length() < 0.001:
			continue
		LowPoly.add_box(st, Transform3D(Basis.looking_at(along.normalized(), up), (a + b) * 0.5),
			Vector3(r, r, along.length() + r), Color.WHITE)


## Words in the game's hand: neon (bright past the glow's threshold, with a soft halo) or painted.
func _words(text: String, at: Vector3, size: int, pixel: float, color: Color) -> Label3D:
	var label := Label3D.new()
	label.font = TitleMenu.FONT
	label.text = text
	label.font_size = size
	label.pixel_size = pixel
	label.position = at
	label.line_spacing = -size * 0.25
	label.modulate = Color(color.r * 2.6, color.g * 2.6, color.b * 2.6)
	label.outline_size = int(size * 0.22)
	label.outline_modulate = Color(color.r, color.g, color.b, 0.35)
	add_child(label)
	return label


func _light(at: Vector3, color: Color, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.4
	add_child(light)


## The steel over both faces and the parapet's, its ribs, its two red bands, the red cap along the roof's edge.
func _walls() -> void:
	var z0 := _rect.position.y
	var z1 := _z1()
	var x0 := _x0()
	var x1 := _rect.end.x
	var top := _high + PARAPET
	_west(_st, z0, z1, 0.0, top, 0.0, 0.03, STEEL)
	_back_box(_st, x0 - 0.03, x1, 0.0, top, 0.0, 0.03, STEEL)
	_west(_st, z0, z1 + 0.03, _high, top, 0.03, 0.05, RED)
	_back_box(_st, x0 - 0.05, x1, _high, top, 0.03, 0.05, RED)
	var y := 0.15
	while y < _high:
		if y < WIN_LO - 0.1 or y > WIN_HI + 0.25:
			_west(_st, z0, z1, y, y + 0.025, 0.03, 0.045, RIB)
		_back_box(_st, x0 - 0.045, x1, y, y + 0.025, 0.03, 0.045, RIB)
		y += RIB_EVERY
	for band: Vector2 in BANDS:
		_west(_st, z0, z1 + 0.05, band.x, band.y, 0.03, 0.06, RED)
		_back_box(_st, x0 - 0.06, x1, band.x, band.y, 0.03, 0.06, RED)


## The windows down the west side, as town.gd places them: lit, framed, a booth each side of a table, a lamp over it.
func _windows() -> void:
	var z := _rect.position.y + WIN_FROM
	var n := 0
	var last := 0.0
	while z < _z1() - WIN_ROOM:
		var a := z
		var b := z + WIN_WIDE
		_west(_glow(WARM, WINDOW_GLOW), a, b, WIN_LO, WIN_HI, 0.10, 0.105)
		_west(_st, a - 0.07, b + 0.07, WIN_LO - 0.07, WIN_LO, 0.03, 0.14, CHROME)
		_west(_st, a - 0.07, b + 0.07, WIN_HI, WIN_HI + 0.07, 0.03, 0.14, CHROME)
		_west(_st, a - 0.07, a, WIN_LO, WIN_HI, 0.03, 0.14, CHROME)
		_west(_st, b, b + 0.07, WIN_LO, WIN_HI, 0.03, 0.14, CHROME)
		_west(_st, a + 0.78, a + 0.82, WIN_LO, WIN_HI, 0.03, 0.13, CHROME)
		_west(_st, a + 0.08, a + 0.42, WIN_LO, WIN_LO + 0.66, 0.11, 0.12, BOOTH)
		_west(_st, a + 1.18, a + 1.52, WIN_LO, WIN_LO + 0.66, 0.11, 0.12, BOOTH)
		_west(_st, a + 0.5, a + 1.1, WIN_LO + 0.38, WIN_LO + 0.43, 0.11, 0.12, TABLE)
		if n % 2 == 1:
			_west(_st, a + 0.18, a + 0.36, WIN_LO + 0.62, WIN_LO + 0.84, 0.11, 0.12, HAIR)
			_west(_st, a + 0.1, a + 0.44, WIN_LO + 0.4, WIN_LO + 0.64, 0.11, 0.12, SHIRT)
		_west(_glow(WARM, LAMP_GLOW - 1.0), a + 0.72, a + 0.88, WIN_HI - 0.42, WIN_HI - 0.34, 0.11, 0.125)
		_west(_st, a + 0.79, a + 0.81, WIN_HI - 0.34, WIN_HI, 0.11, 0.12, DARK)
		_light(Vector3(_x0() - 0.6, 1.7, a + 0.8), WARM, 0.7, 3.2)
		last = a
		z += WIN_EVERY
		n += 1
	var open := _words("Open", Vector3(_x0() - 0.11, 2.05, last + 0.8), 40, 0.006, PINK)
	open.name = "OpenSign"
	open.rotation_degrees.y = -90.0


## The back: the door and its lamp, the kitchen's hatch, the extract fan and its duct, a drainpipe at the corner.
func _back() -> void:
	_back_box(_st, _door.x + 0.05, _door.y - 0.05, 0.0, 2.05, 0.05, 0.08, DOOR_STEEL)
	_back_box(_st, _door.x + 0.3, _door.y - 0.3, 1.0, 1.06, 0.08, 0.13, CHROME)
	_back_box(_glow(WARM, 0.8), _door.x + 0.75, _door.y - 0.75, 1.4, 1.8, 0.08, 0.085)
	_back_box(_st, _door.x - 0.08, _door.y + 0.08, 2.05, 2.13, 0.03, 0.1, CHROME)
	var lamp := Vector3((_door.x + _door.y) * 0.5, 2.42, _z1())
	_back_box(_st, lamp.x - 0.06, lamp.x + 0.06, lamp.y + 0.1, lamp.y + 0.22, 0.03, 0.26, DARK)
	_back_box(_glow(WARM, LAMP_GLOW), lamp.x - 0.07, lamp.x + 0.07, lamp.y - 0.08, lamp.y + 0.1, 0.12, 0.26)
	_back_box(_st, lamp.x - 0.09, lamp.x + 0.09, lamp.y - 0.1, lamp.y + 0.12, 0.27, 0.28, DARK)
	_light(Vector3(lamp.x, lamp.y - 0.2, _z1() + 0.6), WARM, 1.6, 5.0)
	var h := _hatch
	_back_box(_glow(KITCHEN, 1.4), h.x + 0.05, h.y - 0.05, 1.05, 1.78, 0.05, 0.055)
	_back_box(_st, h.x - 0.05, h.y + 0.05, 1.78, 1.84, 0.03, 0.1, CHROME)
	_back_box(_st, h.x - 0.12, h.y + 0.12, 0.98, 1.03, 0.03, 0.34, CHROME)
	for plate_x: float in [h.x + 0.33, h.y - 0.33]:
		_back_box(_st, plate_x - 0.12, plate_x + 0.12, 1.03, 1.05, 0.12, 0.3, PLATE)
	_back_box(_st, h.x + 0.24, h.x + 0.42, 1.05, 1.1, 0.15, 0.27, BUN)
	_back_box(_glow(HEAT, NEON_GLOW), h.x + 0.1, h.y - 0.1, 1.68, 1.72, 0.06, 0.09)
	_back_box(_st, h.x + 0.1, h.y - 0.1, 1.6, 1.62, 0.056, 0.06, HAIR)
	for i in 5:
		var u := h.x + 0.25 + i * 0.2
		var drop := (i % 2) * 0.06
		_back_box(_st, u - 0.01, u + 0.01, 1.38 + drop, 1.6, 0.056, 0.06, HAIR)
		_back_box(_st, u - 0.045, u + 0.045, 1.33 + drop, 1.4 + drop, 0.056, 0.06, HAIR)
	_light(Vector3((h.x + h.y) * 0.5, 1.4, _z1() + 0.5), KITCHEN, 0.8, 3.0)
	_back_box(_st, FAN.position.x, FAN.end.x, FAN.position.y, FAN.end.y, 0.03, 0.34, FAN_GREY)
	var y := FAN.position.y + 0.1
	while y < FAN.end.y - 0.1:
		_back_box(_st, FAN.position.x + 0.08, FAN.end.x - 0.08, y, y + 0.05, 0.34, 0.37, SLAT)
		y += 0.12
	var mid := FAN.get_center().x
	_back_box(_st, mid - 0.25, mid + 0.25, FAN.end.y, DUCT_TOP, 0.08, 0.5, DUCT)
	_back_box(_st, mid - 0.35, mid + 0.35, DUCT_TOP, DUCT_TOP + 0.08, 0.0, 0.6, FAN_GREY.darkened(0.2))
	_back_box(_st, mid - 0.3, mid + 0.3, FAN.position.y - 0.5, FAN.position.y, 0.03, 0.035, STEEL.darkened(0.35))
	_back_box(_st, _rect.end.x - 0.45, _rect.end.x - 0.35, 0.0, _high, 0.03, 0.13, PIPE)


## The name in red neon on a dark board out from the west wall's south end, on two brackets, facing the camera.
func _name_sign() -> void:
	var z := _z1() - SIGN_IN
	var a := Vector3(_x0() - SIGN_OUT, SIGN_LO, z - 0.04)
	var b := Vector3(_x0() - 0.1, SIGN_HI, z + 0.04)
	_box(_st, a, b, SIGN_BOARD)
	_box(_st, a - Vector3(0.05, 0.05, 0.01), Vector3(b.x + 0.05, a.y, b.z + 0.01), CHROME)
	_box(_st, Vector3(a.x - 0.05, b.y, a.z - 0.01), b + Vector3(0.05, 0.05, 0.01), CHROME)
	_box(_st, Vector3(_x0() - 0.1, SIGN_HI + 0.05, z - 0.03), Vector3(_x0(), SIGN_HI + 0.11, z + 0.03), DARK)
	_box(_st, Vector3(_x0() - 0.1, SIGN_LO - 0.07, z - 0.03), Vector3(_x0(), SIGN_LO - 0.01, z + 0.03), DARK)
	var middle := Vector3((a.x + b.x) * 0.5, (SIGN_LO + SIGN_HI) * 0.5, z + 0.05)
	_words(SIGN_TEXT, middle, 64, 0.0047, RED_NEON).name = "DinerSign"
	_light(middle + Vector3(0.0, -0.05, 0.65), RED_NEON, 0.9, 3.5)


## The neon cup on its post, facing the camera: teal tubes for the cup, its handle and saucer, pink for its steam, on
## two thin bars and a stub down to the post's top. Open, so it hides little of the patio behind it.
func _neon_cup() -> void:
	var c := Vector3(_post.x, _post_high + CUP_OVER, _post.y + 0.12)
	_box(_st, Vector3(_post.x - 0.04, _post_high, _post.y + 0.06), Vector3(_post.x + 0.04, c.y - 0.48, _post.y + 0.14),
		DARK)
	for bar_y: float in [-0.5, 0.0]:
		_box(_st, c + Vector3(-0.62, bar_y, -0.02), c + Vector3(0.62, bar_y + 0.03, 0.02), DARK)
	var front := c + Vector3(0.0, 0.0, 0.04)
	for line: Array[Vector2] in [CUP, HANDLE, SAUCER]:
		var points := []
		for q: Vector2 in line:
			points.append(front + Vector3(q.x, q.y, 0.0))
		_tube(_glow(TEAL, NEON_GLOW), points, 0.04, Vector3.BACK)
	for sx: float in [-0.14, 0.0, 0.14]:
		var points := []
		for i in 7:
			points.append(front + Vector3(sx + sin(i * 1.4) * 0.04, 0.2 + i * 0.07, 0.0))
		_tube(_glow(PINK, NEON_GLOW), points, 0.035, Vector3.BACK)
	_light(c + Vector3(0.0, -0.4, 0.6), TEAL, 1.2, 6.0)

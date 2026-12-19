extends Node3D
## The houses' look (since 18 Dec 2026; CHANGE-BRIEF.md, "Revised 18 Dec 2026: the houses' look"): the author, of the
## four grey boxes town.gd builds behind the backyards, "update the houses too so they look like real homes"; of three
## looks shown as stills in the game, "A: clapboard suburb". Drawn over each box's back, which faces the yards and the
## camera, its two gable ends and its back roof, each house in its own soft colour:
##   - its walls painted clapboard, white corner boards, the eave's fascia and gutter, a downpipe at its east corner;
##   - its windows (the ones town.gd draws) dark, white-framed and barred, curtains or a blind half down inside,
##     shutters either side, a flower box under the ground-floor ones of houses 1 and 3;
##   - its back door (town.gd's) painted, panelled, a little window in it, a screen door over it, a lamp beside it (off),
##     a little gabled porch roof over it on two brackets;
##   - its porch (town.gd's) a wooden deck, a doormat at the door;
##   - its roof shingled, a ridge cap and a brick chimney on it;
##   - one more thing each on its back: a hose reel, a window unit upstairs, a dryer vent, a hose reel.
## The windows stay dark and the lamps off: phase 4 lights the windows when he makes a noise (CHANGE-BRIEF.md,
## "Level 2"). Nothing here is solid, moves or decides anything: no colliders, so the town's walkways and everyone's
## sight are as they were. Below his height nothing sticks out from a wall further than he can come to it. No asset is
## loaded: every piece is a box drawn here. Built once by town.gd `_build_houses()`.

const LowPoly := preload("res://scripts/lowpoly.gd")

## As town.gd draws them on each house's back: its windows' rows (m up) and columns (m in from its west end), each so
## wide and high; its back door (m in from its west end) and how high; its porch (m in, from and to), so deep. Its
## roof's eave, out past its walls.
const WIN_ROWS: Array[float] = [1.0, 3.6]
const WIN_COLS: Array[float] = [1.0, 5.6]
const WIN := Vector2(1.4, 1.2)
const DOOR := Vector2(3.4, 4.4)
const DOOR_HIGH := 2.1
const PORCH := Vector2(1.0, 7.0)
const PORCH_DEEP := 1.5
const EAVE := 0.3
## The clapboard: a board every so far up; the frames' width round a window or the door; a shutter's width.
const BOARD := 0.2
const FRAME := 0.08
const SHUTTER := 0.46
## The porch roof over the door: out from the wall, its eaves and its ridge (m up), how far past the door each side.
const CANOPY_OUT := 1.0
const CANOPY_LOW := 2.55
const CANOPY_TOP := 2.95
const CANOPY_PAST := 0.45
## The roof's shingles, a row every so far up the slope; the chimney, in from the house's west end, how wide.
const SHINGLE := 0.28
const CHIMNEY_IN := 1.6
const CHIMNEY := 0.75
## Under his height (m), nothing here stands further out from a wall than he can come to it (his collider's radius,
## 0.16 m); what lies on the ground (under GROUND) is walked over.
const HIS_HEIGHT := 0.8
const NEAR_WALL := 0.16
const GROUND := 0.07

## Each house's own, west to east: its clapboard, its shutters, its door, the curtains inside, the one more thing on
## its back.
const SIDING: Array[Color] = [Color("a9c4d6"), Color("b9c9a5"), Color("e3d29a"), Color("d9aeb0")]
const SHUTTERS: Array[Color] = [Color("2e4a66"), Color("4f3a2e"), Color("3c5a40"), Color("5a3048")]
const DOORS: Array[Color] = [Color("7a2e2e"), Color("2e4e6a"), Color("3e5e3a"), Color("4a4a52")]
const CURTAINS: Array[Color] = [Color("e8dcc8"), Color("d8e0e8"), Color("f0e0c8"), Color("e0d0d8")]
const EXTRAS: Array[String] = ["hose", "window_unit", "dryer", "hose"]

const TRIM := Color("f1eee6")
const GLASS := Color("1b2130")
const GUTTER := Color("8a8f96")
const SHINGLE_A := Color("4a4d55")
const SHINGLE_B := Color("3c3f46")
const BRICK := Color("8a4a3a")
const POT := Color("9a5a40")
const DECK_A := Color("7a5c44")
const DECK_B := Color("6e5240")
const DECK_EDGE := Color("5a4434")
const MAT := Color("6a5030")
const IRON := Color("2a2a2a")
const LAMP_GLASS := Color("b8b4a0")
const BRASS := Color("c8b070")
const BOX_WOOD := Color("6a4a32")
const FLOWERS: Array[Color] = [Color("e05a6a"), Color("f0d060"), Color("f4f0f0"), Color("b070d0")]
const HOSE := Color("2f6a3a")
const UNIT := Color("c8c8c0")
const UNIT_GRILLE := Color("6a6d72")

var _xs: Array[float] = []
var _wide := 8.0
var _z := Vector2.ZERO
var _high := 5.6
var _roof := 2.0
var _st: SurfaceTool
## The back face's z, for the house being drawn.
var _back := 0.0


## The houses' west ends (x), how wide each is, from and to (z: its front, its back on the yard), its walls' height and
## its roof's: town.gd's numbers.
func setup(xs: Array, wide: float, z: Vector2, high: float, roof_high: float) -> Node3D:
	name = "HouseLook"
	for x: float in xs:
		_xs.append(x)
	_wide = wide
	_z = z
	_high = high
	_roof = roof_high
	return self


func _ready() -> void:
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_back = _z.y
	for i in _xs.size():
		_house(i)
	var mesh := MeshInstance3D.new()
	mesh.name = "HouseDressing"
	mesh.mesh = LowPoly.commit(_st)
	add_child(mesh)


func _box(a: Vector3, b: Vector3, color: Color) -> void:
	LowPoly.add_box(_st, Transform3D(Basis(), (a + b) * 0.5), (b - a).abs(), color)


## A box on the back face: x from, to; y from, to; out from the wall from, to.
func _on_back(x0: float, x1: float, y0: float, y1: float, d0: float, d1: float, color: Color) -> void:
	_box(Vector3(x0, y0, _back + d0), Vector3(x1, y1, _back + d1), color)


func _house(i: int) -> void:
	var x0: float = _xs[i]
	var x1 := x0 + _wide
	_walls(x0, x1, SIDING[i])
	_gables(x0, x1, SIDING[i])
	_shingles(x0, x1)
	for y: float in WIN_ROWS:
		for c: float in WIN_COLS:
			_window(x0 + c, x0 + c + WIN.x, y, y + WIN.y, i, y == WIN_ROWS[0] and i % 2 == 0)
	_door(x0, i)
	_porch(x0)
	_extra(x0, EXTRAS[i])


## Its back in clapboard, a shadow under each board; its corner boards, the eave's fascia and gutter, a downpipe.
func _walls(x0: float, x1: float, siding: Color) -> void:
	_on_back(x0, x1, 0.0, _high, 0.03, 0.05, siding)
	var y := BOARD
	while y < _high:
		_on_back(x0, x1, y, y + 0.03, 0.05, 0.065, siding.darkened(0.28))
		y += BOARD
	_on_back(x0, x0 + 0.14, 0.0, _high, 0.05, 0.08, TRIM)
	_on_back(x1 - 0.14, x1, 0.0, _high, 0.05, 0.08, TRIM)
	_box(Vector3(x0 - EAVE, _high - 0.18, _back + EAVE - 0.03), Vector3(x1 + EAVE, _high + 0.02, _back + EAVE + 0.01),
		TRIM)
	_box(Vector3(x0 - EAVE, _high - 0.22, _back + EAVE), Vector3(x1 + EAVE, _high - 0.08, _back + EAVE + 0.13), GUTTER)
	_on_back(x1 - 0.32, x1 - 0.24, 0.0, _high - 0.2, 0.04, 0.12, GUTTER)
	_on_back(x1 - 0.32, x1 - 0.24, _high - 0.22, _high - 0.12, 0.04, EAVE + 0.1, GUTTER)


## Its two gable ends in the same clapboard, over town.gd's grey, their triangles to the roof.
func _gables(x0: float, x1: float, siding: Color) -> void:
	var mid := (_z.x + _z.y) * 0.5
	var side := siding.darkened(0.06)
	for end: Array in [[x0, -1.0], [x1, 1.0]]:
		var x: float = end[0]
		var out: float = end[1]
		_box(Vector3(x + out * 0.01, 0.0, _z.x), Vector3(x + out * 0.04, _high, _z.y), side)
		var face := x + out * 0.04
		LowPoly.add_tri(_st, Vector3(face, _high, _z.x), Vector3(face, _high, _z.y),
			Vector3(face, _high + _roof - 0.12, mid), Vector3(x - out, _high + 0.5, mid), side)
		var y := BOARD
		while y < _high:
			_box(Vector3(face, y, _z.x), Vector3(x + out * 0.055, y + 0.03, _z.y), siding.darkened(0.3))
			y += BOARD


## Its back roof in rows of shingles up the slope, their joints staggered row to row; a ridge cap, a brick chimney with
## two pots.
func _shingles(x0: float, x1: float) -> void:
	var mid := (_z.x + _z.y) * 0.5
	var lo := Vector3(0.0, _high, _back + EAVE)
	var up := Vector3(0.0, _high + _roof, mid) - lo
	var length := up.length()
	var along := up / length
	var normal := Vector3.RIGHT.cross(along)
	if normal.y < 0.0:
		normal = -normal
	var basis := Basis(Vector3.RIGHT, normal, Vector3.RIGHT.cross(normal))
	var t := 0.0
	var row := 0
	while t < length - 0.1:
		var c := lo + along * (t + SHINGLE * 0.5) + normal * (0.02 + 0.012 * (row % 2))
		c.x = (x0 + x1) * 0.5
		var color := SHINGLE_A if row % 2 == 0 else SHINGLE_B
		LowPoly.add_box(_st, Transform3D(basis, c), Vector3(_wide + 2.0 * EAVE, 0.03, SHINGLE + 0.04), color)
		var x := x0 - EAVE + (0.0 if row % 2 == 0 else 0.25)
		while x < x1 + EAVE:
			LowPoly.add_box(_st, Transform3D(basis, Vector3(x, c.y, c.z) + normal * 0.02), Vector3(0.02, 0.035,
				SHINGLE * 0.6), SHINGLE_B.darkened(0.2))
			x += 0.5
		t += SHINGLE
		row += 1
	_box(Vector3(x0 - EAVE, _high + _roof - 0.05, mid - 0.14), Vector3(x1 + EAVE, _high + _roof + 0.08, mid + 0.14),
		SHINGLE_B.darkened(0.1))
	var cx := x0 + CHIMNEY_IN
	var half := CHIMNEY * 0.5 - 0.025
	_box(Vector3(cx, _high + 0.8, mid - half), Vector3(cx + CHIMNEY, _high + _roof + 0.9, mid + half), BRICK)
	_box(Vector3(cx - 0.06, _high + _roof + 0.9, mid - half - 0.06), Vector3(cx + CHIMNEY + 0.06,
		_high + _roof + 1.0, mid + half + 0.06), BRICK.darkened(0.3))
	for k in 2:
		_box(Vector3(cx + 0.12 + k * 0.32, _high + _roof + 1.0, mid - 0.1), Vector3(cx + 0.3 + k * 0.32,
			_high + _roof + 1.25, mid + 0.1), POT)


## A window over town.gd's: dark glass, curtains drawn half to or a blind half down, a white frame and bars, a sill,
## shutters with their slats, and on the ground floor of houses 1 and 3 a flower box.
func _window(x0: float, x1: float, y0: float, y1: float, i: int, flower_box: bool) -> void:
	var curtain: Color = CURTAINS[i]
	_on_back(x0, x1, y0, y1, 0.05, 0.075, GLASS)
	if fposmod(x0 * 3.0 + y0, 2.0) < 1.0:
		_on_back(x0 + 0.06, x0 + 0.42, y0 + 0.06, y1 - 0.06, 0.075, 0.08, curtain.darkened(0.15))
		_on_back(x1 - 0.42, x1 - 0.06, y0 + 0.06, y1 - 0.06, 0.075, 0.08, curtain.darkened(0.15))
	else:
		var y := y1 - 0.1
		while y > y1 - (y1 - y0) * 0.45:
			_on_back(x0 + 0.06, x1 - 0.06, y - 0.03, y, 0.075, 0.08, curtain.darkened(0.05))
			y -= 0.06
	_on_back(x0 - FRAME, x1 + FRAME, y1, y1 + FRAME, 0.05, 0.12, TRIM)
	_on_back(x0 - FRAME, x0, y0, y1, 0.05, 0.12, TRIM)
	_on_back(x1, x1 + FRAME, y0, y1, 0.05, 0.12, TRIM)
	var mid := (x0 + x1) * 0.5
	_on_back(mid - 0.025, mid + 0.025, y0, y1, 0.075, 0.1, TRIM)
	for k in 2:
		var bar := y0 + (y1 - y0) * (k + 1) / 3.0
		_on_back(x0, x1, bar - 0.02, bar + 0.02, 0.075, 0.1, TRIM)
	_on_back(x0 - FRAME - 0.04, x1 + FRAME + 0.04, y0 - 0.07, y0, 0.05, 0.18, TRIM)
	var shutter: Color = SHUTTERS[i]
	for span: Vector2 in [Vector2(x0 - FRAME - SHUTTER - 0.04, x0 - FRAME - 0.04),
			Vector2(x1 + FRAME + 0.04, x1 + FRAME + SHUTTER + 0.04)]:
		_on_back(span.x, span.y, y0 - 0.02, y1 + 0.02, 0.05, 0.085, shutter)
		var y := y0 + 0.08
		while y < y1 - 0.04:
			_on_back(span.x + 0.05, span.y - 0.05, y, y + 0.025, 0.085, 0.095, shutter.lightened(0.15))
			y += 0.1
	if flower_box:
		# Under the sill, over his height, so it may stand out; its flowers in front of the glass.
		_on_back(x0 - 0.04, x1 + 0.04, HIS_HEIGHT + 0.01, y0 - 0.07, 0.05, 0.26, BOX_WOOD)
		for k in 9:
			var fx := x0 + 0.05 + k * (x1 - x0 - 0.1) / 8.0
			_on_back(fx - 0.05, fx + 0.05, y0 - 0.07, y0 + 0.03, 0.1, 0.22, FLOWERS[k % FLOWERS.size()])


## Its back door over town.gd's: painted and panelled, a little window in it, a brass knob, a white frame, a screen
## door over it; a lamp beside it, off; a little gabled porch roof over it on two brackets.
func _door(x0: float, i: int) -> void:
	var d0 := x0 + DOOR.x
	var d1 := x0 + DOOR.y
	var color: Color = DOORS[i]
	_on_back(d0, d1, 0.0, DOOR_HIGH, 0.05, 0.08, color)
	_on_back(d0 + 0.15, d1 - 0.15, 1.25, 1.9, 0.08, 0.085, GLASS)
	_on_back(d0 + 0.15, d1 - 0.15, 0.25, 0.65, 0.08, 0.09, color.darkened(0.2))
	_on_back(d0 + 0.15, d1 - 0.15, 0.75, 1.15, 0.08, 0.09, color.darkened(0.2))
	_on_back(d1 - 0.18, d1 - 0.1, 1.0, 1.06, 0.08, 0.13, BRASS)
	_on_back(d0 - 0.1, d1 + 0.1, DOOR_HIGH, DOOR_HIGH + 0.1, 0.05, 0.12, TRIM)
	_on_back(d0 - 0.1, d0, 0.0, DOOR_HIGH, 0.05, 0.12, TRIM)
	_on_back(d1, d1 + 0.1, 0.0, DOOR_HIGH, 0.05, 0.12, TRIM)
	for r: Array in [[d0, d0 + 0.05, 0.0, DOOR_HIGH], [d1 - 0.05, d1, 0.0, DOOR_HIGH],
			[d0, d1, DOOR_HIGH - 0.05, DOOR_HIGH], [d0, d1, 0.0, 0.08], [d0, d1, 1.0, 1.05]]:
		_on_back(r[0], r[1], r[2], r[3], 0.12, 0.15, IRON)
	_on_back(d1 + 0.25, d1 + 0.45, 1.75, 2.1, 0.05, 0.16, IRON)
	_on_back(d1 + 0.28, d1 + 0.42, 1.8, 2.04, 0.16, 0.18, LAMP_GLASS)
	var c0 := d0 - CANOPY_PAST
	var c1 := d1 + CANOPY_PAST
	var cmid := (c0 + c1) * 0.5
	var inside := Vector3(cmid, CANOPY_LOW, _back + CANOPY_OUT * 0.5)
	var gable := TRIM.darkened(0.05)
	for x: float in [c0, c1]:
		LowPoly.add_tri(_st, Vector3(x, CANOPY_LOW, _back), Vector3(x, CANOPY_LOW, _back + CANOPY_OUT),
			Vector3(cmid, CANOPY_TOP, _back + CANOPY_OUT), inside, gable)
		LowPoly.add_tri(_st, Vector3(x, CANOPY_LOW, _back), Vector3(cmid, CANOPY_TOP, _back + CANOPY_OUT),
			Vector3(cmid, CANOPY_TOP, _back), inside, gable)
	for s: float in [-1.0, 1.0]:
		var edge := Vector3(cmid + s * (cmid - c0) * 1.08, CANOPY_LOW - 0.06, 0.0)
		var ridge := Vector3(cmid, CANOPY_TOP + 0.05, 0.0)
		var half := (edge + ridge) * 0.5
		var dir := (ridge - edge).normalized()
		var up := dir.cross(Vector3.BACK)
		if up.y < 0.0:
			up = -up
		LowPoly.add_box(_st, Transform3D(Basis(dir, up, dir.cross(up)), Vector3(half.x, half.y,
			_back + CANOPY_OUT * 0.5 + 0.03)), Vector3((ridge - edge).length() + 0.04, 0.05, CANOPY_OUT + 0.12),
			SHINGLE_A)
	for bx: float in [c0 + 0.1, c1 - 0.18]:
		_on_back(bx, bx + 0.08, CANOPY_LOW - 0.55, CANOPY_LOW, 0.05, 0.12, TRIM)
		_on_back(bx, bx + 0.08, CANOPY_LOW - 0.08, CANOPY_LOW, 0.12, CANOPY_OUT - 0.05, TRIM)


## Its porch, over town.gd's: a wooden deck lying on the ground, its boards along the house, its edge board; a doormat.
func _porch(x0: float) -> void:
	var a := x0 + PORCH.x
	var b := x0 + PORCH.y
	var z := _back + 0.02
	var k := 0
	while z < _back + PORCH_DEEP:
		_box(Vector3(a, 0.041, z), Vector3(b, 0.05, z + 0.13), DECK_A if k % 2 == 0 else DECK_B)
		z += 0.15
		k += 1
	_box(Vector3(a, 0.041, _back + PORCH_DEEP - 0.02), Vector3(b, 0.055, _back + PORCH_DEEP + 0.06), DECK_EDGE)
	_box(Vector3(x0 + DOOR.x + 0.05, 0.05, _back + 0.12), Vector3(x0 + DOOR.y - 0.05, 0.062, _back + 0.6), MAT)


## The one more thing on its back: a hose reel by its west corner, a window unit under an upstairs window, or a dryer
## vent.
func _extra(x0: float, what: String) -> void:
	match what:
		"hose":
			_on_back(x0 + 0.5, x0 + 0.85, 0.35, 0.7, 0.05, 0.15, HOSE)
			_on_back(x0 + 0.62, x0 + 0.73, 0.15, 0.35, 0.05, 0.1, GUTTER)
		"window_unit":
			var wx := x0 + WIN_COLS[1]
			_on_back(wx + 0.15, wx + 1.25, WIN_ROWS[1] - 0.35, WIN_ROWS[1] + 0.05, 0.05, 0.55, UNIT)
			_on_back(wx + 0.25, wx + 1.15, WIN_ROWS[1] - 0.3, WIN_ROWS[1], 0.55, 0.56, UNIT_GRILLE)
		"dryer":
			_on_back(x0 + 2.4, x0 + 2.65, 0.45, 0.6, 0.05, 0.15, UNIT)

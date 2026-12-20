extends Node3D
## The houses' windows (since 19 Dec 2026; CHANGE-BRIEF.md, "what phase 4 of the city builds, its fourth piece, the
## windows"), the canvas's: "Lit by noise, they see 6 m in a 70° cone, snap photos and call out. Only lot 1's owner
## comes out." Built by main.gd `_ready_city()`, over the four houses town.gd builds and house_look.gd dresses.
##   - **Lit by noise:** a noise loud enough to wake a house (heard LOUD or more round: his laugh, a clang, the dominoes,
##     a dog's bark; not his footfalls or his landing) that reaches its back wall's middle
##     (EAR) lights all four of its windows, for LIT_FOR after the last such noise, and while they see him.
##   - **Someone comes to the window:** WAKE after it's lit, a figure in each of its two ground-floor windows, and from
##     then they watch: each a cone (vision_cone.gd) SIGHT long and SIGHT_ANGLE wide (the canvas's 6 m and 70°), times
##     the town's SNEAK_SIGHT while he sneaks, over the pickets (they block nobody's sight), never him hidden. Its cone
##     shows on the ground while they watch.
##   - **Seeing him:** the house tells the town where (town_folk.gd `saw()`, every tick it sees him), snaps a photo (a
##     flash; counted in `photos`, `snapped`, for the posters to come), at most one every PHOTO_GAP, and calls out: a
##     shout from the window, heard SHOUT_HEARD round, sharp, which the town's people and the dogs hear as any noise. A
##     shout wakes no other house.
##   - **Nobody comes out:** lot 1's owner, whom its window called out, was taken out on 20 Dec 2026 at the author's
##     word (CHANGE-BRIEF.md, "lot 1's owner taken out, and the motion light just a light").
## It decides only what the windows see and say. Presentation (the lit
## panes, the figures, the yard's warm light, the flash) reads its own state and writes nothing else. It writes nothing
## to the houses: their look is house_look.gd's, the lit panes drawn just over its glass, behind its curtains.

const VisionCone := preload("res://scripts/vision_cone.gd")
const Town := preload("res://scripts/town.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")

signal snapped(house: int, at: Vector3)

## Tests that walk the yards to measure something else hold the windows dark.
static var held_off := false

## How loud a noise must be to light a house: heard this far round or further (his laugh is 8 m, his footfalls 6 m).
const LOUD := 8.0
## Where each house hears from: its back wall's middle, this high and out from the wall.
const EAR_HIGH := 1.6
const OUT := 0.15
const LIT_FOR := 12.0
const WAKE := 1.0
const SIGHT := 6.0
const SIGHT_ANGLE := 70.0
const PHOTO_GAP := 2.0
const SHOUT_HEARD := 10.0
## As town.gd draws them, and house_look.gd over them: each house's windows' rows (m up) and columns (m in from its
## west end), each WIN across and up.
const WIN_ROWS: Array[float] = [1.0, 3.6]
const WIN_COLS: Array[float] = [1.0, 5.6]
const WIN := Vector2(1.4, 1.2)
## The lit pane, out from the back wall: just over house_look.gd's glass (0.05 to 0.075 out), behind its curtains and
## blinds (to 0.08) and its bars and frames (to 0.1 and 0.12).
const PANE := Vector2(0.0765, 0.0775)
const FIGURE := Vector2(0.0778, 0.0786)
const WARM := Color("ffd59e")
const FLASH_WHITE := Color("f4f8ff")
const FIGURE_DARK := Color("1c1612")
const GLOW := 1.15
const YARD_LIGHT := 1.6
const YARD_REACH := 5.5
const FADE_IN := 0.3
const FADE_OUT := 0.6
const FLASH := 0.25
const FLASH_LIGHT := 7.0

var folk
var player: Node3D

var clock := 0.0
## Each house: [lit_from, lit_until, saw_him, photo_at, flash_t, shown].
var _houses: Array = []
## Each house's two cones, west then east.
var eyes: Array = []
## Photos snapped, in all and by house.
var photos := 0
var photos_by: Array[int] = [0, 0, 0, 0]
## For the tests: [tick, what].
var events: Array = []
var tick := 0

var _heard_n := 0
var _panes: Array[MeshInstance3D] = []
var _pane_mats: Array[StandardMaterial3D] = []
var _figures: Array[MeshInstance3D] = []
var _yard_lights: Array[OmniLight3D] = []
var _flash_lights: Array[OmniLight3D] = []


func _ready() -> void:
	process_physics_priority = -1
	for i in Town.HOUSE_X.size():
		_houses.append([-INF, -INF, false, -INF, 0.0, 0.0])
		var x0: float = Town.HOUSE_X[i]
		var pair: Array = []
		for c: float in WIN_COLS:
			var cone := VisionCone.new()
			cone.name = "House%dWindow%d" % [i + 1, pair.size() + 1]
			cone.reach = SIGHT
			cone.angle = SIGHT_ANGLE
			cone.blind = true
			# The cone looks along its -Z; the windows look out into the yards, +Z.
			cone.position = Vector3(x0 + c + WIN.x * 0.5, EAR_HIGH, Town.HOUSE_Z.y + OUT)
			cone.rotation.y = PI
			add_child(cone)
			cone.show_on_ground(false)
			pair.append(cone)
		eyes.append(pair)
		_build_look(i, x0)


## Where house `i` hears from.
static func ear(i: int) -> Vector3:
	return Vector3(Town.HOUSE_X[i] + Town.HOUSE * 0.5, EAR_HIGH, Town.HOUSE_Z.y + OUT)


## True while house `i`'s windows are lit.
func lit(i: int) -> bool:
	return clock < _houses[i][1]


## True while someone's at house `i`'s windows, watching.
func watching(i: int) -> bool:
	return lit(i) and clock >= _houses[i][0] + WAKE


## True while house `i` sees him.
func sees(i: int) -> bool:
	return watching(i) and (eyes[i][0].seeing or eyes[i][1].seeing)


func _physics_process(delta: float) -> void:
	clock += delta
	tick += 1
	_hear()
	var sneaking: bool = player != null and player.get("sneaking") == true
	for i in _houses.size():
		var h: Array = _houses[i]
		var on := watching(i)
		var seen_at := Vector3.ZERO
		var seeing := false
		for cone: VisionCone in eyes[i]:
			cone.reach = SIGHT * (TownPerson.SNEAK_SIGHT if sneaking else 1.0)
			if on and cone.seeing and not seeing:
				seeing = true
				seen_at = cone.seen_at
			cone.blind = not on
			cone.show_on_ground(on)
		if seeing:
			h[1] = maxf(h[1], clock + LIT_FOR)
			if folk:
				folk.saw(seen_at)
			if not h[2] and clock >= h[3] + PHOTO_GAP:
				_snap(i, seen_at)
		h[2] = seeing


## Reads what the town heard since the last tick (town_folk.gd `heard_log`, written there; read here only): each noise
## heard LOUD or further round lights each house it reaches, but the windows' own shouts.
func _hear() -> void:
	if folk == null:
		return
	var log: Array = folk.heard_log
	while _heard_n < log.size():
		var entry: Array = log[_heard_n]
		_heard_n += 1
		if held_off:
			continue
		var at: Vector3 = entry[1]
		var radius: float = entry[2]
		if radius < LOUD or _is_shout(at):
			continue
		for i in _houses.size():
			var e := ear(i)
			if Vector2(at.x - e.x, at.z - e.z).length() <= radius:
				_light(i)


func _is_shout(at: Vector3) -> bool:
	for i in _houses.size():
		if at.distance_to(ear(i)) < 0.01:
			return true
	return false


func _light(i: int) -> void:
	var h: Array = _houses[i]
	if not lit(i):
		h[0] = clock
		events.append([tick, "house %d lit" % (i + 1)])
	h[1] = maxf(h[1], clock + LIT_FOR)


func _snap(i: int, at: Vector3) -> void:
	var h: Array = _houses[i]
	h[3] = clock
	h[4] = FLASH
	photos += 1
	photos_by[i] += 1
	events.append([tick, "house %d snaps" % (i + 1)])
	snapped.emit(i, at)
	if folk:
		folk.noise(ear(i), SHOUT_HEARD, 0.0, true)
	events.append([tick, "house %d calls out" % (i + 1)])


func _process(delta: float) -> void:
	for i in _houses.size():
		var h: Array = _houses[i]
		var want := 1.0 if lit(i) else 0.0
		var rate := 1.0 / (FADE_IN if want > h[5] else FADE_OUT)
		h[5] = move_toward(h[5], want, rate * delta)
		h[4] = maxf(h[4] - delta, 0.0)
		var flash: float = h[4] / FLASH
		var mat := _pane_mats[i]
		mat.emission = WARM.lerp(FLASH_WHITE, flash)
		mat.emission_energy_multiplier = GLOW * h[5] + 3.0 * flash
		_panes[i].visible = h[5] > 0.001 or flash > 0.0
		_figures[i].visible = watching(i)
		_yard_lights[i].light_energy = YARD_LIGHT * h[5]
		_yard_lights[i].visible = h[5] > 0.001
		_flash_lights[i].light_energy = FLASH_LIGHT * flash
		_flash_lights[i].visible = flash > 0.0


## House `i`'s lit panes, its two figures at the ground-floor windows, the warm light it throws on its yard and the
## flash's light: all hidden till it's lit.
func _build_look(i: int, x0: float) -> void:
	var back := Town.HOUSE_Z.y
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for y: float in WIN_ROWS:
		for c: float in WIN_COLS:
			var a := Vector3(x0 + c, y, back + PANE.x)
			var b := Vector3(x0 + c + WIN.x, y + WIN.y, back + PANE.y)
			LowPoly.add_box(st, Transform3D(Basis(), (a + b) * 0.5), b - a, Color.WHITE)
	var pane := MeshInstance3D.new()
	pane.name = "House%dLit" % (i + 1)
	pane.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.BLACK
	mat.emission_enabled = true
	mat.emission = WARM
	mat.emission_energy_multiplier = 0.0
	pane.material_override = mat
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pane.visible = false
	add_child(pane)
	_panes.append(pane)
	_pane_mats.append(mat)
	# Head and shoulders, dark against the light, in each ground-floor window.
	var fs := SurfaceTool.new()
	fs.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y0 := WIN_ROWS[0]
	for c: float in WIN_COLS:
		var mid := x0 + c + WIN.x * 0.5 + (0.12 if c == WIN_COLS[0] else -0.1)
		var z := back + (FIGURE.x + FIGURE.y) * 0.5
		var deep := FIGURE.y - FIGURE.x
		LowPoly.add_box(fs, Transform3D(Basis(), Vector3(mid, y0 + 0.3, z)), Vector3(0.6, 0.4, deep), FIGURE_DARK)
		LowPoly.add_box(fs, Transform3D(Basis(), Vector3(mid, y0 + 0.56, z)), Vector3(0.36, 0.14, deep), FIGURE_DARK)
		LowPoly.add_box(fs, Transform3D(Basis(), Vector3(mid, y0 + 0.75, z)), Vector3(0.24, 0.3, deep), FIGURE_DARK)
	var figure := MeshInstance3D.new()
	figure.name = "House%dFigures" % (i + 1)
	figure.mesh = LowPoly.commit(fs)
	figure.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	figure.visible = false
	add_child(figure)
	_figures.append(figure)
	var yard := OmniLight3D.new()
	yard.name = "House%dYardLight" % (i + 1)
	yard.position = Vector3(x0 + Town.HOUSE * 0.5, 1.8, back + 1.0)
	yard.light_color = WARM
	yard.light_energy = 0.0
	yard.omni_range = YARD_REACH
	yard.omni_attenuation = 1.4
	yard.visible = false
	add_child(yard)
	_yard_lights.append(yard)
	var flash := OmniLight3D.new()
	flash.name = "House%dFlash" % (i + 1)
	flash.position = Vector3(x0 + Town.HOUSE * 0.5, 1.7, back + 0.6)
	flash.light_color = FLASH_WHITE
	flash.light_energy = 0.0
	flash.omni_range = 6.0
	flash.omni_attenuation = 1.2
	flash.visible = false
	add_child(flash)
	_flash_lights.append(flash)

extends Node3D
## The town's light (CHANGE-BRIEF.md, revised 19 Dec 2026: "what phase 3 of the city builds, the light"). The canvas's
## Rules: "Light: Streetlights, the porch's motion light, lit windows: in light he's seen half as far again, as in the
## camp's firelight. The dark between is his." design/level2/PLAN.md: "in the streetlights and the diner's light he's
## seen 1.5 times as far".
##   - **Its pools,** each a disc on the ground (`pools`): under each of the five streetlights (town.gd's at the back
##     lane's mouth and town_fame.gd's four), lit here; under the diner's back-door lamp (diner_look.gd's light); a
##     lit house's yard (house_windows.gd `lit()`). Lot 1's motion light's fan was one till it went with task 4 on
##     20 Dec 2026 (CHANGE-BRIEF.md, "task 4 taken out, the bin left as a prop").
##   - **Seen further:** standing in one, not sneaking, the town's people (town_person.gd) and the tiny dog (dog.gd) see
##     him LIT_SIGHT as far (`sight_scale()`), as the camp's at their calm in the firelight (camp_person.gd
##     FIRELIT_SIGHT). Crouching, he isn't. The windows' own 6 m is the canvas's number for them, lit: they're the
##     light.
##   - **The streetlights' light:** a spotlight straight down from each lamp, its pool POOL round on the ground, and the
##     lamp's face glowing. The diner's and the windows' lights are their own scripts'.
## It reads where he is and whether each light's on, and writes nothing but its own lights. Written by Claude Code on
## 19 Dec 2026.

const Town := preload("res://scripts/town.gd")
const TownFame := preload("res://scripts/town_fame.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")

## In light, standing, he's seen this much further (the canvas's "half as far again"; camp_person.gd FIRELIT_SIGHT).
const LIT_SIGHT := 1.5
## A streetlight's pool on the ground, round its lamp: the back lane is 6 m across, so a pool lights most of it where a
## lamp is, and leaves the stretches between dark.
const POOL := 3.5
## The diner's back-door lamp's pool, round under it (diner_look.gd `_back()`: its caged lamp over the door, 2.42 m up;
## its light 0.6 m out from the back wall), on the service yard, lit here too, from just under the lamp, so it reads.
const DOOR_LAMP := Vector2(41.0, -9.6)
const DOOR_HIGH := 2.3
const DOOR_POOL := 2.5
const DOOR_ENERGY := 2.5
## A lit house's yard, round under its yard light (house_windows.gd: the house's middle, 1 m out from its back wall).
const YARD_OUT := 1.0
const YARD_POOL := 3.5
## The streetlights' light: sodium warm, how bright, and its edge: the lower, the more it keeps its brightness out to
## its edge (Godot's `spot_angle_attenuation`), so the pool reads as one.
const SODIUM := Color(1.0, 0.78, 0.47)
const LAMP_ENERGY := 4.0
const EDGE := 0.7
## The lamp's face, glowing (the scene's glow blooms over 1).
const FACE_GLOW := 3.0

var player: Node3D
## The houses' windows (house_windows.gd).
var windows: Node
## Each pool: [middle (x, z), how far round, its name, a Callable that says whether it's on].
var pools: Array = []
## The five streetlights' lamps (their faces' middles), town.gd's first.
var lamps: Array[Vector3] = []
var spots: Array[SpotLight3D] = []
## The diner's back door's pool's spotlight.
var door_spot: SpotLight3D


func _ready() -> void:
	add_to_group("town_light")


## Light the town's streetlights and take its other lights' pools, from the city as city.gd built it.
func watch(city: Node, house_windows: Node) -> void:
	windows = house_windows
	var top := Town.STREETLIGHT_HIGH - 0.1 - 0.06 - 0.15
	_streetlight(Vector3(Town.LAMP_AT.x, top, Town.LAMP_AT.y), "the back lane's streetlight")
	for i in TownFame.POSTS.size():
		var foot: Vector2 = TownFame.POSTS[i][0]
		var way: Vector2 = TownFame.POSTS[i][1]
		var end := foot + way * TownFame.ARM
		var high := TownFame.POST_HIGH - 0.1 - 0.06 - 0.15
		_streetlight(Vector3(end.x, high, end.y), "lamppost %d" % (i + 1))
	door_spot = _spot(Vector3(DOOR_LAMP.x, DOOR_HIGH, DOOR_LAMP.y), DOOR_POOL, DOOR_ENERGY)
	door_spot.name = "DinerBackDoor"
	pools.append([DOOR_LAMP, DOOR_POOL, "the diner's back door", func() -> bool: return true])
	if windows:
		for i in Town.HOUSE_X.size():
			var at := Vector2(Town.HOUSE_X[i] + Town.HOUSE * 0.5, Town.HOUSE_Z.y + YARD_OUT)
			var house := i
			pools.append([at, YARD_POOL, "lot %d's lit windows" % (i + 1),
				func() -> bool: return windows.lit(house)])
	_glow_faces()


## Which pool lights `at` (his feet), by its name, or "" in the dark.
func lit_by(at: Vector3) -> String:
	var p := Vector2(at.x, at.z)
	for pool: Array in pools:
		if not (pool[3] as Callable).call():
			continue
		if p.distance_to(pool[0]) <= pool[1]:
			return pool[2]
	return ""


func lit(at: Vector3) -> bool:
	return lit_by(at) != ""


## How much further he's seen where he is now: LIT_SIGHT standing in light, 1 sneaking or in the dark.
func sight_scale() -> float:
	if player == null or player.get("sneaking") == true:
		return 1.0
	return LIT_SIGHT if lit(player.global_position) else 1.0


## A streetlight: a spotlight straight down from under its lamp's face, its pool POOL round on the ground.
func _streetlight(lamp: Vector3, called: String) -> void:
	lamps.append(lamp)
	var spot := _spot(lamp - Vector3(0.0, 0.02, 0.0), POOL, LAMP_ENERGY)
	spot.name = "Streetlight%d" % lamps.size()
	spots.append(spot)
	pools.append([Vector2(lamp.x, lamp.z), POOL, called, func() -> bool: return true])


## A spotlight straight down from `at`, its pool `pool` round on the ground under it.
func _spot(at: Vector3, pool: float, energy: float) -> SpotLight3D:
	var spot := SpotLight3D.new()
	spot.position = at
	# A spotlight shines along its -Z: turned to shine down.
	spot.rotation.x = -PI * 0.5
	spot.light_color = SODIUM
	spot.light_energy = energy
	spot.spot_angle = rad_to_deg(atan(pool / at.y))
	spot.spot_angle_attenuation = EDGE
	# Twice as far as its pool's edge, so Godot's fade out to its range leaves the whole pool lit; and hardly fading
	# with how far it shines.
	spot.spot_range = Vector2(at.y, pool).length() * 2.0
	spot.spot_attenuation = 0.15
	spot.shadow_enabled = false
	add_child(spot)
	return spot


## Each lamp's face glowing, just under the grey's.
func _glow_faces() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in lamps.size():
		var lamp := lamps[i]
		# town.gd's lamp runs along z; the new posts' along their arm.
		var size := Vector3(0.26, 0.012, 0.48)
		if i > 0:
			var way: Vector2 = TownFame.POSTS[i - 1][1]
			size = Vector3(absf(way.x) * 0.5 + absf(way.y) * 0.26, 0.012, absf(way.y) * 0.5 + absf(way.x) * 0.26)
		LowPoly.add_box(st, Transform3D(Basis(), lamp - Vector3(0.0, 0.008, 0.0)), size, SODIUM)
	var mesh := MeshInstance3D.new()
	mesh.name = "LampFaces"
	mesh.mesh = st.commit()
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = SODIUM
	glow.emission_enabled = true
	glow.emission = SODIUM
	glow.emission_energy_multiplier = FACE_GLOW
	mesh.material_override = glow
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)

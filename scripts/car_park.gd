extends Node3D
## The car park's task, "Take a shopping cart for a joyride" (CHANGE-BRIEF.md, revised 20 Dec 2026: "what the city
## builds, the car park's shopping cart"; the author's picks that day: "Push, then hop on", "E held at its back", "Just a
## racket", "West to east, as the still", "New ride clip", "Flung out over the rail"). Built by city.gd before the town,
## so the town's walkways go round its parked cars and its trolley bay.
##   - The stray cart (shopping_cart.gd) stands at the car park's west end, by its way in from the sidewalk (CART_AT).
##   - Four cars stand parked, nose in, in the bays along the car park's north side (PARKED): Level 1's car
##     (road_car.gd), still, its headlights off, each in a box of its own on layer 1, so the walkways go round it.
##   - The trolley bay stands at the car park's east end (BAY_AT): rails down its north and south sides and across its
##     east end, open to the west, three carts nested in it (`stop`, solid as one block).
##   - The cart into a parked car (anyhow: pushed, ridden or rolling on its own) at ALARM_FROM or faster sets its alarm
##     off for ALARM_TIME: its indicators flashing and its wail (assets/audio/sfx/car-alarm.wav), a noise heard
##     ALARM_HEARD round, sharp, every ALARM_EVERY (town_folk.gd `noise`). Nobody comes for it: it's a racket.
##   - Ridden into the trolley bay's nested carts: the crash. The task's ticked, a clang heard CLANG_HEARD round (and
##     assets/audio/sfx/cart-crash.wav), the cart's nested in with the others for good (NEST), and he's flung out of
##     its basket forward over the end rail, tumbling, onto his feet past it (player.gd `fling`, to LAND). Pushed in, or
##     rolling in empty, it only bumps them.
## It writes the parked cars' alarms and the cart's place in the bay; the cart places itself otherwise, and player.gd
## places him. Written by Claude Code on 20 Dec 2026.

const ShoppingCart := preload("res://scripts/shopping_cart.gd")
const RoadCar := preload("res://scripts/road_car.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")
const Player := preload("res://scripts/player.gd")

## The stray cart: where it stands, and which way its front faces (rad, rotation.y: -100 degrees is east, a little south).
const CART_AT := Vector3(34.2, 0.0, 10.6)
const CART_YAW := deg_to_rad(-100.0)
## The parked cars' middles, nose north in the bays along the car park's north side (town.gd BAYS), and their paint. The
## bay at x 40.5 stays empty: the town's test walks to (40, 7), and the dogs' tests wait at (40, 8).
const PARKED := [
	[Vector3(36.5, 0.0, 5.3), Color("6b7f99")],
	[Vector3(42.5, 0.0, 5.3), Color("c9b991")],
	[Vector3(44.5, 0.0, 5.3), Color("4f6b5a")],
	[Vector3(48.5, 0.0, 5.3), Color("8a8f96")],
]
## The trolley bay: its middle, its length (x) and width (z), its rails' heights and how solid they stand (y from, to).
## Its open end at x 48.6, clear of the way north out from behind the row's third tree (x 47.9: tests/test_tree_crowns.gd).
const BAY_AT := Vector3(50.0, 0.0, 10.6)
const BAY_SIZE := Vector2(2.8, 1.5)
const RAILS := [0.45, 0.95]
const RAIL_SOLID := Vector2(0.15, 1.05)
## The three carts nested in it, facing east: their middles' x, the frontmost against the end rail.
const NESTED_X := [50.91, 50.59, 50.27]
## The cart crashed in, nested behind them, facing east; where he lands, flung out over the end rail.
const NEST := Vector3(49.95, 0.0, 10.6)
const LAND := Vector3(52.9, 0.0, 10.6)
## An alarm: how hard a hit sets it off (m/s), how long it wails (s), how far it's heard (m) and how often (s); its
## indicators' blink (s).
const ALARM_FROM := 0.4
const ALARM_TIME := 8.0
const ALARM_HEARD := 20.0
const ALARM_EVERY := 1.0
const BLINK := 0.4
const ALARM_SOUND := "res://assets/audio/sfx/car-alarm.wav"
const ALARM_DB := -8.0
## The crash: how far its clang's heard (m), and its sound.
const CLANG_HEARD := 14.0
const CRASH_SOUND := "res://assets/audio/sfx/cart-crash.wav"
const CRASH_DB := -4.0
const AMBER := Color(1.0, 0.62, 0.12)
const METAL := Color("b9bec5")

## Set before it's added... after, by main.gd: the town (town_folk.gd), its tasks, and him.
var folk: Node
var tasks
var player: Player:
	set(value):
		player = value
		if cart:
			cart.player = value
var cart: ShoppingCart
## Each parked car: {"car": road_car, "body": its box, "lamps": its indicators, "light": its flash, "sound", "left": s}.
var cars: Array[Dictionary] = []
## The trolley bay's nested carts, solid as one: what the cart crashes into.
var stop: StaticBody3D
## For the tests: each alarm set off ([car index, when]), each noise made, and whether it's crashed.
var alarms: Array = []
var crashed := false

var _t := 0.0
var _crash_sound: AudioStreamPlayer3D


func _ready() -> void:
	for p in PARKED:
		_park(p[0], p[1])
	_build_bay()
	cart = ShoppingCart.new()
	cart.name = "ShoppingCart"
	cart.on_hit = _hit
	cart.player = player
	add_child(cart)
	cart.put(Transform3D(Basis(Vector3.UP, CART_YAW), CART_AT))
	if ResourceLoader.exists(CRASH_SOUND):
		_crash_sound = AudioStreamPlayer3D.new()
		_crash_sound.stream = load(CRASH_SOUND)
		_crash_sound.bus = "SFX"
		_crash_sound.volume_db = CRASH_DB
		add_child(_crash_sound)
		_crash_sound.global_position = NEST + Vector3.UP * 0.6


## A parked car at `at`, nose north: Level 1's car, still, its headlights off; a box round it on layer 1; and its alarm's
## four indicators and flash, off.
func _park(at: Vector3, paint: Color) -> void:
	var car := RoadCar.new()
	car.name = "ParkedCar%d" % cars.size()
	car.speed = 0.0
	car.horn_at_start = false
	car.horn_sound = ""
	car.paint = paint
	add_child(car)
	car.global_position = at
	car.rotation.y = PI
	for beam: SpotLight3D in car.find_children("*", "SpotLight3D", true, false):
		beam.visible = false
	var body := StaticBody3D.new()
	body.name = "ParkedCarBody%d" % cars.size()
	body.collision_layer = 1
	body.collision_mask = 0
	body.add_to_group("parked_car")
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(RoadCar.WIDTH, RoadCar.CABIN_TOP, RoadCar.LENGTH)
	shape.shape = box
	shape.position = Vector3(0.0, RoadCar.CABIN_TOP / 2.0, 0.0)
	body.add_child(shape)
	add_child(body)
	body.global_position = at
	# Its indicators, one at each corner, and an amber flash over it: off till its alarm.
	var lamps := MeshInstance3D.new()
	lamps.name = "Indicators"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			LowPoly.add_box(st, Transform3D(Basis(), Vector3(sx * (RoadCar.WIDTH / 2.0 - 0.12), 0.62,
				sz * (RoadCar.LENGTH / 2.0 + 0.01))), Vector3(0.16, 0.08, 0.04), AMBER)
	lamps.mesh = st.commit()
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = AMBER
	glow.emission_enabled = true
	glow.emission = AMBER
	glow.emission_energy_multiplier = 3.0
	lamps.material_override = glow
	lamps.visible = false
	body.add_child(lamps)
	var light := OmniLight3D.new()
	light.name = "AlarmFlash"
	light.light_color = AMBER
	light.light_energy = 2.5
	light.omni_range = 4.0
	light.position = Vector3(0.0, 1.0, 0.0)
	light.visible = false
	body.add_child(light)
	var sound: AudioStreamPlayer3D = null
	if ResourceLoader.exists(ALARM_SOUND):
		sound = AudioStreamPlayer3D.new()
		sound.stream = load(ALARM_SOUND)
		sound.bus = "SFX"
		sound.volume_db = ALARM_DB
		sound.position = Vector3(0.0, 0.8, 0.0)
		body.add_child(sound)
	cars.append({"car": car, "body": body, "lamps": lamps, "light": light, "sound": sound, "left": 0.0,
		"since": 0.0, "noises": 0})


## The trolley bay: posts at its corners, two rails down its sides and across its east end (solid from RAIL_SOLID.x to
## .y), and the three nested carts, solid as one block (`stop`).
func _build_bay() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx := BAY_SIZE.x / 2.0
	var hz := BAY_SIZE.y / 2.0
	for x: float in [-hx, hx]:
		for z: float in [-hz, hz]:
			LowPoly.add_box(st, Transform3D(Basis(), BAY_AT + Vector3(x, 0.5, z)), Vector3(0.06, 1.0, 0.06), METAL)
	for h: float in RAILS:
		for z: float in [-hz, hz]:
			LowPoly.add_box(st, Transform3D(Basis(), BAY_AT + Vector3(0.0, h, z)), Vector3(BAY_SIZE.x, 0.04, 0.04), METAL)
		LowPoly.add_box(st, Transform3D(Basis(), BAY_AT + Vector3(hx, h, 0.0)), Vector3(0.04, 0.04, BAY_SIZE.y), METAL)
	var rails := MeshInstance3D.new()
	rails.name = "TrolleyBay"
	rails.mesh = LowPoly.commit(st)
	add_child(rails)
	var tall := RAIL_SOLID.y - RAIL_SOLID.x
	var mid := (RAIL_SOLID.x + RAIL_SOLID.y) / 2.0
	var body := StaticBody3D.new()
	body.name = "TrolleyBayRails"
	body.collision_layer = 1
	body.collision_mask = 0
	for z: float in [-hz, hz]:
		_solid(body, BAY_AT + Vector3(0.0, mid, z), Vector3(BAY_SIZE.x, tall, 0.06))
	_solid(body, BAY_AT + Vector3(hx, mid, 0.0), Vector3(0.06, tall, BAY_SIZE.y))
	add_child(body)
	for x: float in NESTED_X:
		var nested := MeshInstance3D.new()
		nested.name = "NestedCart"
		nested.mesh = ShoppingCart.look()
		add_child(nested)
		nested.global_position = Vector3(x, 0.0, BAY_AT.z)
		nested.rotation.y = -PI / 2.0
	# Solid from the frontmost one's nose at the end rail back to the last one's handle.
	var west: float = NESTED_X[-1] - ShoppingCart.BODY_SIZE.z / 2.0 - ShoppingCart.BODY_AT.z
	var east := BAY_AT.x + hx - 0.04
	stop = StaticBody3D.new()
	stop.name = "NestedCarts"
	stop.collision_layer = 1
	stop.collision_mask = 0
	_solid(stop, Vector3((west + east) / 2.0, mid, BAY_AT.z), Vector3(east - west, tall, BAY_SIZE.y - 0.2))
	add_child(stop)


func _solid(body: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = at
	body.add_child(shape)


## The cart hit `what` at `impact` m/s (shopping_cart.gd `on_hit`).
func _hit(what: Object, impact: float, by: ShoppingCart) -> void:
	if what == stop and by.state == ShoppingCart.RIDDEN and not crashed:
		_crash()
		return
	for i in cars.size():
		if what == cars[i].body and impact >= ALARM_FROM:
			_alarm(i)


## Car `i`'s alarm, from now (again, if it was going).
func _alarm(i: int) -> void:
	var c: Dictionary = cars[i]
	var was: float = c.left
	c.left = ALARM_TIME
	c.since = 0.0
	c.noises = 0
	alarms.append([i, _t])
	if was <= 0.0 and c.sound:
		c.sound.play()


## Ridden into the nested carts: the task, the clang, the cart nested, and him flung out over the end rail.
func _crash() -> void:
	crashed = true
	var at := player.global_position if player else NEST
	if tasks:
		tasks.done("cart")
	if folk:
		folk.noise(NEST + Vector3.UP * 0.5, CLANG_HEARD, 0.0, true)
	if _crash_sound:
		_crash_sound.play()
	cart.nest(Transform3D(Basis(Vector3.UP, -PI / 2.0), NEST))
	if player:
		player.fling(Vector3(LAND.x, 0.0, at.z))


func _physics_process(delta: float) -> void:
	_t += delta
	for c: Dictionary in cars:
		if c.left <= 0.0:
			continue
		# A noise each ALARM_EVERY from its start, ALARM_TIME / ALARM_EVERY in all (counted, not summed, so none's lost or
		# added to the clock's rounding).
		if c.noises < roundi(ALARM_TIME / ALARM_EVERY) and c.since >= c.noises * ALARM_EVERY - 0.0001:
			c.noises += 1
			if folk:
				folk.noise(c.body.global_position + Vector3.UP * 0.8, ALARM_HEARD, 0.0, true)
		c.since += delta
		c.left = ALARM_TIME - c.since if c.since < ALARM_TIME - 0.0001 else 0.0
		var on: bool = c.left > 0.0 and fmod(c.since, 2.0 * BLINK) < BLINK
		c.lamps.visible = on
		c.light.visible = on
		if c.left <= 0.0 and c.sound:
			c.sound.stop()


## True while car `i`'s alarm wails.
func wailing(i: int) -> bool:
	return cars[i].left > 0.0

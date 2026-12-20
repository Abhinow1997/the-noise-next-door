extends CharacterBody3D
## The car park's stray shopping cart (CHANGE-BRIEF.md, revised 20 Dec 2026: "what the city builds, the car park's
## shopping cart"; the author's picks that day: "Push, then hop on", "E held at its back", "Just a racket", "West to
## east, as the still", "Flung out over the rail"). Built by car_park.gd, which puts it at its start and hears its hits.
##   - E held at either end takes hold of it (an E spot at each end, interactable.gd presses; player.gd `push_cart`).
##     While he pushes, the move keys steer it, and it gathers speed the way it's going, away from him, while they
##     point that way (PUSH_ACCEL, up to PUSH_TOP); pointed back, or let go of, he holds it back (HOLD_BRAKE).
##   - F while pushing hops him into its basket (player.gd), and it rolls on: slowing (ROLL_DRAG on the car park, the
##     lane and the way in; ROUGH_DRAG anywhere else), the move keys steering it (STEER_RATE, gentler slower). Empty, it
##     rolls on the same way, unsteered.
##   - Its axis lines up with the way it rolls, either end first, as a cart's casters let it (ALIGN_RATE).
##   - Into anything solid it bounces off, keeping SLIDE_KEEP of its speed along what it hit and BOUNCE_KEEP of it back
##     off it, and tells car_park.gd (`on_hit`) what it hit and how hard. Pushed, it stops dead there instead.
## It's on the props' layer (player.gd PROP_LAYER): solid to him, left out of the people's walkways and sight. It runs
## into the world (layer 1: buildings, the parked cars, the trolley bay, the lampposts, him and the people) and the
## fences' layer, but not him while he pushes it or rides it. Placed only by itself, on the physics tick; car_park.gd
## puts it at its start and, once it's crashed, in the trolley bay (`nest`). Written by Claude Code on 20 Dec 2026.

const LowPoly := preload("res://scripts/lowpoly.gd")
const Interactable := preload("res://scripts/interactable.gd")
const Town := preload("res://scripts/town.gd")
const Player := preload("res://scripts/player.gd")

## Its look (m): the basket's length, its width at the back and the front, its floor and its rim over the ground; the
## handle's height; the bottom rack's height; its wheels' radius; a wire's thickness; its colours. Its front is -Z.
const BASKET_LONG := 0.86
const BASKET_WIDE := Vector2(0.54, 0.44)
const BASKET_FLOOR := 0.46
const BASKET_RIM := 0.96
const HANDLE_HIGH := 1.02
const RACK_HIGH := 0.17
const WHEEL_R := 0.065
const WIRE := 0.014
const METAL := Color("b9bec5")
const PLASTIC := Color("3d7f8c")
const TYRE := Color("2b2b2e")
## Its body (m): a box over its wheels, the handle in it, so it rolls over nothing on the ground.
const BODY_SIZE := Vector3(0.56, 0.86, 1.03)
const BODY_AT := Vector3(0.0, 0.6, 0.065)
## Where he stands to push it: along its axis from its middle, at either end (m), so his front paws are on its basket's
## end wall (at z 0.43 from its middle): his `cart_push` has their wrists 0.16 ahead of him and 0.62 up, in the model's
## units (anim.py CART_WALL; anim_cart.py's report), 0.128 m and 0.5 m at his size, 0.8. Since 20 Dec 2026, piece 2.
const PUSH_AT := 0.558
## Where he rides it, on its basket's floor, from its middle (m), facing its front (-z): his `ride` has his front paws'
## wrists 0.17 ahead of him and 0.63 up (anim.py RIDE_RIM), 0.136 m and 0.504 m at his size, so on the front rim (z
## -0.43, 0.49 m over the floor). Riding it backwards (`ride_way` -1), the same toward its back.
const SEAT := Vector3(0.0, 0.47, -0.294)
## Its E spots, either end of its basket, from its middle (m); how near his mouth must be, and how far round he can face.
const SPOT_BACK := Vector3(0.0, 0.5, 0.48)
const SPOT_FRONT := Vector3(0.0, 0.5, -0.45)
const SPOT_REACH := 0.7
const SPOT_FACING := 70.0

## How it rolls (m, s): pushed, its top speed, how fast it gathers it, how fast it turns to the keys, and how hard he
## holds it back; rolling on, how fast it slows on paving and off it; steered from in it, how fast it turns at
## STEER_FULL or faster (in proportion slower); its bounce; its casters lining it up; below what speed it's stopped.
const PUSH_TOP := 3.2
const PUSH_ACCEL := 1.4
const PUSH_STEER := 1.8
const HOLD_BRAKE := 2.5
const ROLL_DRAG := 0.45
const ROUGH_DRAG := 3.0
const STEER_RATE := 1.1
const STEER_FULL := 1.5
const BOUNCE_KEEP := 0.3
const SLIDE_KEEP := 0.8
const ALIGN_RATE := 5.0
const STOP_BELOW := 0.03
## Where it rolls freely: the car park, its way in, and the back lane.
const PAVED: Array[Rect2] = [Town.CAR_PARK, Town.CAR_PARK_WAY, Town.LANE]

enum { FREE, PUSHED, RIDDEN, NESTED }

var state := FREE
## Its speed and way along the ground (m/s).
var vel := Vector3.ZERO
## Set each tick by player.gd while he pushes it or rides it: the way the move keys point, on the ground. Pushing,
## which end he's at (`end`: +1 its front, -1 its back); riding, which way he faces in it (`ride_way`, the same).
var keys := Vector3.ZERO
var end := -1
var ride_way := 1
## Set by car_park.gd: who pushes it, and told (collider, how hard it hit, m/s) on each hit.
var player: Player
var on_hit := Callable()
## Its two E spots: [back, front].
var spots: Array[Interactable] = []

static var _look: ArrayMesh


func _ready() -> void:
	collision_layer = Player.PROP_LAYER
	collision_mask = 1 | Player.WATER_LAYER
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = BODY_SIZE
	shape.shape = box
	shape.position = BODY_AT
	add_child(shape)
	var mesh := MeshInstance3D.new()
	mesh.name = "CartMesh"
	mesh.mesh = look()
	add_child(mesh)
	for i in 2:
		var spot := Interactable.new()
		spot.name = "PushBack" if i == 0 else "PushFront"
		spot.reach = SPOT_REACH
		spot.facing = SPOT_FACING
		spot.prompt_height = 0.6
		spot.position = SPOT_BACK if i == 0 else SPOT_FRONT
		spot.enabled = func() -> bool: return state == FREE and player != null and player.cart == null
		spot.pressed.connect(_taken.bind(-1 if i == 0 else 1))
		add_child(spot)
		spots.append(spot)


## E pressed at an end: he takes hold of it there.
func _taken(at_end: int) -> void:
	if player and state == FREE:
		player.push_cart(self, at_end)


## Its axis, its front's way, on the ground.
func axis() -> Vector3:
	var a := -global_basis.z
	a.y = 0.0
	return a.normalized()


## Where he stands to push it from `at_end` (+1 its front, -1 its back).
func push_spot(at_end: int) -> Vector3:
	var p := global_position + axis() * at_end * PUSH_AT
	p.y = 0.0
	return p


## Where he rides it: on its basket's floor, facing `ride_way`.
func seat() -> Transform3D:
	var b := global_basis if ride_way > 0 else global_basis.rotated(Vector3.UP, PI)
	return Transform3D(b.orthonormalized(), global_transform * Vector3(SEAT.x, SEAT.y, SEAT.z * ride_way))


## Where he'd be in it `ahead` seconds on, rolling on as it goes: where player.gd hops him in to.
func seat_after(ahead: float) -> Transform3D:
	var s := seat()
	s.origin += vel * ahead
	return s


## Its speed (m/s).
func speed() -> float:
	return Vector2(vel.x, vel.z).length()


## He's taken hold of it at `at_end`, let go of it, got in or got out (player.gd).
func take(at_end: int) -> void:
	state = PUSHED
	end = at_end
	keys = Vector3.ZERO


func release() -> void:
	if state == PUSHED or state == RIDDEN:
		state = FREE
	keys = Vector3.ZERO


func ride(way: int) -> void:
	state = RIDDEN
	ride_way = way
	keys = Vector3.ZERO


## Stood at `at`, still and free (car_park.gd at its start; the tests, to set it where they need it).
func put(at: Transform3D) -> void:
	state = FREE
	vel = Vector3.ZERO
	keys = Vector3.ZERO
	global_transform = at
	reset_physics_interpolation()


## Crashed into the trolley bay (car_park.gd): stopped dead at `at`, for good.
func nest(at: Transform3D) -> void:
	state = NESTED
	vel = Vector3.ZERO
	keys = Vector3.ZERO
	global_transform = at
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	if state == NESTED:
		return
	var s := speed()
	var dir := vel / s if s > 0.0001 else Vector3.ZERO
	if state == PUSHED:
		dir = -axis() * end
		var k := Vector3(keys.x, 0.0, keys.z)
		if k.length() > 0.1:
			var turn := clampf(_angle(dir, k), -PUSH_STEER * delta, PUSH_STEER * delta)
			rotation.y += turn
			dir = dir.rotated(Vector3.UP, turn)
			var along := k.normalized().dot(dir)
			if along > 0.2:
				s = move_toward(s, PUSH_TOP * minf(k.length(), 1.0), PUSH_ACCEL * delta)
			elif along < -0.2:
				s = move_toward(s, 0.0, HOLD_BRAKE * delta)
			else:
				s = move_toward(s, 0.0, ROLL_DRAG * delta)
		else:
			s = move_toward(s, 0.0, HOLD_BRAKE * delta)
	else:
		s = move_toward(s, 0.0, (ROLL_DRAG if paved(global_position) else ROUGH_DRAG) * delta)
		if s < STOP_BELOW:
			s = 0.0
		if s > 0.0 and state == RIDDEN and Vector2(keys.x, keys.z).length() > 0.1:
			var rate := STEER_RATE * minf(s / STEER_FULL, 1.0)
			var turn := clampf(_angle(dir, Vector3(keys.x, 0.0, keys.z)), -rate * delta, rate * delta)
			rotation.y += turn
			dir = dir.rotated(Vector3.UP, turn)
		elif s > 0.0:
			_align(dir, delta)
	vel = dir * s
	if s > 0.0:
		var hit := move_and_collide(vel * delta)
		if hit:
			_bounce(hit)
	global_position.y = 0.0


## The angle from `a` to `b` round the up axis (rad), the way rotation.y turns.
static func _angle(a: Vector3, b: Vector3) -> float:
	return atan2(a.cross(b).y, a.dot(b))


## True where it rolls freely (PAVED).
static func paved(at: Vector3) -> bool:
	var p := Vector2(at.x, at.z)
	for r: Rect2 in PAVED:
		if r.has_point(p):
			return true
	return false


## Its casters line its axis up with the way it rolls, whichever end leads.
func _align(dir: Vector3, delta: float) -> void:
	var yaw := atan2(-dir.x, -dir.z)
	var back := yaw + PI
	var target := yaw if absf(wrapf(yaw - rotation.y, -PI, PI)) <= absf(wrapf(back - rotation.y, -PI, PI)) else back
	rotation.y = rotate_toward(rotation.y, rotation.y + wrapf(target - rotation.y, -PI, PI), ALIGN_RATE * delta)


## Off what it hit: pushed, it stops dead; rolling, it bounces. Either way car_park.gd is told.
func _bounce(hit: KinematicCollision3D) -> void:
	var n := hit.get_normal()
	n.y = 0.0
	n = n.normalized() if n.length() > 0.001 else -vel.normalized()
	var impact := maxf(-vel.dot(n), 0.0)
	# Touching something it's already going away from (him, just let go of, behind it): nothing to bounce off.
	if impact <= 0.0:
		return
	if state == PUSHED:
		vel = Vector3.ZERO
	else:
		var vn := n * vel.dot(n)
		vel = (vel - vn) * SLIDE_KEEP - vn * BOUNCE_KEEP
	if on_hit.is_valid():
		on_hit.call(hit.get_collider(), impact, self)


## A shopping cart in grey wire and teal plastic, its front toward -Z, as one mesh (shared by every cart: the stray one
## and those nested in the trolley bay).
static func look() -> ArrayMesh:
	if _look:
		return _look
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var back := BASKET_LONG / 2.0
	var front := -BASKET_LONG / 2.0
	var tall := BASKET_RIM - BASKET_FLOOR
	for h: float in [BASKET_FLOOR, BASKET_RIM]:
		_box(st, Vector3(BASKET_WIDE.x / 2.0, h, 0.0), Vector3(WIRE, WIRE, BASKET_LONG), METAL)
		_box(st, Vector3(-BASKET_WIDE.x / 2.0, h, 0.0), Vector3(WIRE, WIRE, BASKET_LONG), METAL)
		_box(st, Vector3(0.0, h, back), Vector3(BASKET_WIDE.x, WIRE, WIRE), METAL)
		_box(st, Vector3(0.0, h, front), Vector3(BASKET_WIDE.y, WIRE, WIRE), METAL)
	_box(st, Vector3(0.0, BASKET_FLOOR - 0.01, 0.0), Vector3(BASKET_WIDE.x, 0.01, BASKET_LONG), METAL.darkened(0.25))
	var z := front
	while z <= back + 0.001:
		for side: float in [-1.0, 1.0]:
			_box(st, Vector3(side * BASKET_WIDE.x / 2.0, BASKET_FLOOR + tall / 2.0, z), Vector3(WIRE, tall, WIRE), METAL)
		z += 0.107
	var x := -BASKET_WIDE.y / 2.0
	while x <= BASKET_WIDE.y / 2.0 + 0.001:
		_box(st, Vector3(x, BASKET_FLOOR + tall / 2.0, front), Vector3(WIRE, tall, WIRE), METAL)
		_box(st, Vector3(x * BASKET_WIDE.x / BASKET_WIDE.y, BASKET_FLOOR + tall / 2.0, back), Vector3(WIRE, tall, WIRE),
			METAL)
		x += 0.11
	_box(st, Vector3(0.0, HANDLE_HIGH, back + 0.12), Vector3(BASKET_WIDE.x + 0.04, 0.035, 0.035), PLASTIC)
	for side: float in [-1.0, 1.0]:
		_box(st, Vector3(side * BASKET_WIDE.x / 2.0, (BASKET_RIM + HANDLE_HIGH) / 2.0, back + 0.06),
			Vector3(WIRE, HANDLE_HIGH - BASKET_RIM + 0.02, 0.13), METAL)
		_box(st, Vector3(side * BASKET_WIDE.x / 2.0, (RACK_HIGH + BASKET_FLOOR) / 2.0, back - 0.05),
			Vector3(0.022, BASKET_FLOOR - RACK_HIGH, 0.022), METAL)
		_box(st, Vector3(side * BASKET_WIDE.y / 2.0, (RACK_HIGH + BASKET_FLOOR) / 2.0, front + 0.06),
			Vector3(0.022, BASKET_FLOOR - RACK_HIGH, 0.022), METAL)
		_box(st, Vector3(side * BASKET_WIDE.x / 2.0, RACK_HIGH, 0.0), Vector3(0.025, 0.025, BASKET_LONG), METAL)
		for at_z: float in [back - 0.05, front + 0.06]:
			_box(st, Vector3(side * BASKET_WIDE.x / 2.0, WHEEL_R, at_z), Vector3(0.03, WHEEL_R * 2.0, WHEEL_R * 2.0), TYRE)
	_box(st, Vector3(0.0, RACK_HIGH + 0.01, 0.0), Vector3(BASKET_WIDE.x, 0.012, BASKET_LONG * 0.8), METAL.darkened(0.15))
	_look = LowPoly.commit(st)
	return _look


static func _box(st: SurfaceTool, at: Vector3, size: Vector3, colour: Color) -> void:
	LowPoly.add_box(st, Transform3D(Basis(), at), size, colour)

extends Node3D
## The diner's service yard (since 17 Dec 2026; CHANGE-BRIEF.md, "what phase 3 of the city builds, its first piece, the
## cook and the dumpster"): the dumpster, its lid and its wooden screen, the two crates in front of it, and task 1, "Order
## off the dumpster's secret menu" (the canvas's Tasks page: "The cook's trash run, every 50–70 s, props the lid up for
## 12 s. Crates, then the rim (F); in, hold E 3 s to dig." Ticked: "He comes up with a half-eaten cheeseburger." Wrong:
## "The next bag lands on him, or the lid slams with him in: the cook comes."). Built by city.gd before the town, so the
## town's walkways go round all of it. Since 18 Dec 2026 (CHANGE-BRIEF.md, "the dumpster open by default"; the author's
## "the dumpster should be open by default", and "Always open, no slam"): its lid is up from the start and never shut.
##   - **Getting in:** the crates (0.5 m) and the dumpster (its rim 1.2 m) are hop-ups (player.gd HOP_UP_*): F onto a
##     crate, F again onto the rim. On the rim he dives in (hide_spot.gd `dive`), out of sight, his eyes peeking over the
##     front rim.
##   - **Digging:** in it, E held DIG (3 s) digs (`Dig`, its E and ring over the rim, camp_input.gd). Done,
##     task 1 ticks and he comes up with a half-eaten cheeseburger in his jaws, out over the front (FRONT_OUT): his to eat
##     (camp_food.gd), the cook's to take back if he's caught with it ("town_loot"). Once till a bag lands: the next
##     trash has another.
##   - **Out:** a move key hops him out, always over the front rim (its back and sides are the screen and the diner's
##     wall), FRONT_OUT onto the yard.
##   - **Wrong:** in it as a bag lands (the cook's `bag_lands`), he's thrown out over the front, and the cook's after him.
##     (Till 18 Dec 2026, too: the cook propped the lid for his run and slammed it at its end, and in it then he was shut
##     in.)
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "what phase 3 of the city builds, the cook's coffee break and the donut"; the
## canvas's task 3, "Swipe the cook's coffee-break donut", hint "Make a racket elsewhere."): the cook's bucket by the back
## door (BUCKET, where the canvas's level map has it), upturned, solid, his seat on his coffee break (cook.gd). The donut's
## in his hand while he sits; sent off by a noise, he sets it down (`put_donut`), and he takes it back up as he sits
## again (`take_donut_back`).
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "the donut on a crate at his side, taken with his own grab"; the author's "it feels
## really cluncky currently he sits on the donut in the same location its place the way u grab it as well or try to get
## it as well is weird", and of Claude Code's two ways, "A: crate at his side"): he sets it down on a napkin on a little
## milk crate at his right hand (SIDE_CRATE), no longer on the bucket he sits on, easing it there from his hand over
## SET_TIME. It lies there as a real thing (camp_food.gd's, frozen, "grabbable", sparkling as loot does), and E takes it as
## he takes anything: he leans to it and it comes into his jaws (player.gd `_grab`). Task 3 ticks as it's his (it was a
## press at the bucket, `DonutTake`, the donut made at his mouth). It's his to eat (camp_food.gd), the cook's to take back
## if he's caught with it ("town_loot"); left on the napkin, the cook takes it back up as he sits again.
## The lid is placed only here, propped up as it's built. The cook decides when a bag lands (cook.gd). The donut on the
## napkin is placed only here (as he sets it down, and lying there), in the cook's hand by him (town_person.gd `hold`), in
## his jaws by player.gd `_carry()`.

const Player := preload("res://scripts/player.gd")
const HideSpot := preload("res://scripts/hide_spot.gd")
const Interactable := preload("res://scripts/interactable.gd")
const CampFood := preload("res://scripts/camp_food.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")

## The wooden screen round it, open to the south (the canvas's), waist high (Claude Code's: so the cook, outside it,
## sees over it as the camera does), and its boards' thickness.
const SCREEN := Rect2(35.5, -9.7, 4.0, 3.0)
## Its east side, by the back door, stops short of the others (Claude Code's), at z EAST_END: past the dumpster's front,
## and clear of the straight way from the back lane's mouth into the yard (tests/test_city_ground.gd's C6). Its two sides
## run on back to the diner's wall (WALL_Z), so the gap behind it is shut: no slot to wedge into.
const EAST_END := -7.3
const WALL_Z := -10.2
const SCREEN_HIGH := 1.3
const BOARD := 0.08
## The dumpster: against the screen's east side (the canvas has it in the middle; moved 1 m east, Claude Code's, so the
## cook reaches its lid over the screen from the back door's side), its rim RIM high.
const DUMPSTER := Rect2(37.6, -9.2, 1.8, 1.0)
const RIM := 1.2
## The lid: hinged along the back, propped up LID_OPEN (radians).
const LID_OPEN := 1.75
## The two crates, where the canvas has them (middles, x and z), their size and height.
const CRATES := [Vector2(37.54, -7.62), Vector2(38.15, -7.47)]
const CRATE := Vector3(0.54, 0.5, 0.54)
## Digging: E held this long (the canvas's 3 s); out over the front this far from the dumpster's middle.
const DIG := 3.0
const FRONT_OUT := 1.9
## The cook's bucket, upturned by the back door (its middle, on the ground; the canvas's level map), how high its top is
## (cook.gd's sit, animate_lowpoly_man.py BUCKET_TOP) and how wide round its foot and its top.
const BUCKET := Vector3(45.5, 0.0, -9.0)
const BUCKET_TOP := 0.40
const BUCKET_FOOT := 0.165
const BUCKET_LID := 0.15
## The little milk crate at the cook's right hand as he sits, upturned, the napkin his donut's set down on (Claude
## Code's, since 19 Dec 2026): its middle on the ground, how wide and how high (its top under camp_food.gd HIGH, so it's
## his to take from the ground), and the napkin's size and thickness.
const SIDE_CRATE := Vector3(45.0, 0.0, -9.15)
const SIDE_WIDE := 0.34
const SIDE_TOP := 0.28
const NAPKIN := 0.2
const NAPKIN_THICK := 0.006
## How long the donut takes from his hand to the napkin as he sets it down; how near the napkin's middle it must lie for
## him to find it there when he's back.
const SET_TIME := 0.3
const ON_NAPKIN := 0.15
## The donut: how wide round it is and its dough's thickness (a cartoon donut, a little big, so it reads).
const DONUT_R := 0.065
const DONUT_TUBE := 0.026

const GREEN := Color("2f4a3a")
const GREEN_DARK := Color("1f2f26")
const INSIDE := Color("1a1c1a")
const WOOD := Color("6b5640")
const CRATE_WOOD := Color("8a6d4c")
const BUN := Color("c8904f")
const PATTY := Color("4a2e20")
const CHEESE := Color("e0b43c")
const BUCKET_GREY := Color("9aa1a8")
const BUCKET_RIM := Color("7d848c")
const CRATE_TEAL := Color("3f8f8a")
const CRATE_TEAL_DARK := Color("2c6662")
const NAPKIN_WHITE := Color("efe9dc")
const DOUGH := Color("d09a5c")
const ICING := Color("f29ac2")
const SPRINKLES := [Color("4fb3a9"), Color("f2c14e"), Color("f4f1e8"), Color("8f9bff")]


## The dig, worked only from inside it with its lid up (interactable.gd's checks are for jobs from outside).
class Dig extends "res://scripts/interactable.gd":
	var diner: Node3D

	func usable_by(player: Player) -> bool:
		return diner.can_dig(player)


## Set before it's added (main.gd): the town (town_folk.gd), its tasks, and him.
var folk: Node
var tasks
var player: Player
## The cook (cook.gd), told when he's found in it.
var cook: Node3D

## Its lid's up: always, since 18 Dec 2026.
var lid_up := true
## How many times he's been thrown out by a bag (for the tests).
var bagged := 0
## The burger he came up with last, and the food it's one of.
var burger: RigidBody3D
var food: Node3D

var spot: HideSpot
var dig: Interactable
var dumpster: StaticBody3D
var crates: Array[StaticBody3D] = []
var bucket: StaticBody3D
var side_crate: StaticBody3D
## The donut lying on the napkin while the cook's off his bucket (cook.gd sets it down), his to take, or null; the last
## one set down there (one of `food`'s: once he's taken it, the one in his jaws), and how many he's taken (for the
## tests).
var donut_down: RigidBody3D
var donut: RigidBody3D
var donuts_taken := 0
## Setting it down: where it came from (the cook's hand), and how far on its way it is (-1 once it's lying there).
var _set_from := Transform3D()
var _set_t := -1.0

var _lid: Node3D
var _dug_this_run := false


func _ready() -> void:
	process_physics_priority = -1
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_build_screen(st)
	_build_dumpster(st)
	_build_crates(st)
	_build_bucket(st)
	_build_side_crate(st)
	var mesh := MeshInstance3D.new()
	mesh.name = "DinerYardMesh"
	mesh.mesh = LowPoly.commit(st)
	add_child(mesh)
	_build_lid()
	spot = HideSpot.new()
	spot.name = "DumpsterSpot"
	spot.dive = true
	spot.own_eyes = true
	spot.height = 0.4
	spot.position = Vector3(middle().x, RIM, middle().z)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(DUMPSTER.size.x - 0.2, 0.6, DUMPSTER.size.y - 0.2)
	shape.shape = box
	shape.position = Vector3(0, 0.3, 0)
	spot.add_child(shape)
	add_child(spot)
	dig = Dig.new()
	dig.diner = self
	dig.name = "DumpsterDig"
	dig.hold_time = DIG
	dig.prompt_height = 0.45
	dig.position = spot.position
	dig.finished.connect(_dug)
	add_child(dig)
	food = CampFood.new()
	food.name = "DinerFood"
	add_child(food)


## The dumpster's middle, on the ground.
func middle() -> Vector3:
	return Vector3(DUMPSTER.get_center().x, 0.0, DUMPSTER.get_center().y)


## Where a bag goes in: over the middle of its open top.
func mouth() -> Vector3:
	return middle() + Vector3(0, RIM - 0.1, 0)


## The middle of the bucket's top, where he sits.
func bucket_top() -> Vector3:
	return BUCKET + Vector3(0, BUCKET_TOP, 0)


## The middle of the napkin's top, on the crate at his side, where the donut's set down.
func napkin_top() -> Vector3:
	return SIDE_CRATE + Vector3(0, SIDE_TOP + NAPKIN_THICK, 0)


## The cook sets the donut (`mesh`, in his hand) down on the napkin (cook.gd, as a noise sends him off his bucket, or
## he goes after him): it's a thing lying there from now on, one of the diner's food, placed here. It goes from his hand
## to the napkin over SET_TIME, then lies there, frozen, sparkling as loot does ("shiny"). It's his to take (`grabbable`)
## from the start, as all the diner's food is once the town's tasks are on the list (camp_food.gd).
func put_donut(mesh: Node3D) -> void:
	var from := mesh.global_transform
	if mesh.get_parent():
		mesh.get_parent().remove_child(mesh)
	mesh.transform = Transform3D()
	var body: RigidBody3D = food.add(mesh, napkin_top(), 0.5, "donut")
	body.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	body.freeze = true
	body.set_meta("town_loot", true)
	# The model sits on the body's origin (camp_food.gd `add`): the body starts where the model was in his hand, turned
	# as it was there (unscaled: a body takes no scale).
	var turned := from.basis.orthonormalized()
	_set_from = Transform3D(turned, from.origin - turned * mesh.position)
	_set_t = 0.0
	body.global_transform = _set_from
	body.reset_physics_interpolation()
	donut_down = body
	donut = body


## The cook takes it back up off the napkin as he sits again (cook.gd): a donut for his hand, made here, the one lying
## there gone. Null if it isn't there: taken, or carried off and dropped elsewhere.
func take_donut_back() -> Node3D:
	var lying: RigidBody3D = donut_down if donut_down else donut
	if lying == null or not is_instance_valid(lying) or (player and player.held == lying) or _set_t >= 0.0 \
			or Vector2(lying.global_position.x - SIDE_CRATE.x, lying.global_position.z - SIDE_CRATE.z).length() > ON_NAPKIN:
		donut_down = null
		return null
	food.things.erase(lying)
	lying.queue_free()
	if donut == lying:
		donut = null
	donut_down = null
	return donut_model()


## A bag lands in it (cook.gd): fresh trash, another burger in it. In it, he's thrown out, and the cook's after him.
func bag_lands() -> void:
	_dug_this_run = false
	if player and player.hiding_in == spot:
		bagged += 1
		_thrown_out()


## True while he's in it and hasn't dug out its burger since the last bag landed: E digs.
func can_dig(p: Player) -> bool:
	return lid_up and not _dug_this_run and p.hiding_in == spot and p.can("grab")


func _physics_process(delta: float) -> void:
	_set_tick(delta)
	if player == null:
		return
	# The donut on the napkin in his jaws: he's taken it (player.gd `_grab`, his reach and all).
	if donut_down and player.held == donut_down:
		_donut_taken()
	# Out of it by a move key: always over the front rim, before player.gd would hop him out the key's way (this runs
	# first, process_physics_priority).
	if player.hiding_in == spot and not player.input_locked and player.can("leave_cover"):
		var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		if keys.length() > 0.3 and not dig.working:
			player.hop_out(Vector3.BACK, FRONT_OUT)


## Out over the front, and the cook's after him.
func _thrown_out() -> void:
	player.hop_out(Vector3.BACK, FRONT_OUT)
	if cook:
		cook.found_him(spot.global_position + Vector3.BACK * FRONT_OUT - Vector3.UP * spot.global_position.y)


## Dug out: task 1 ticks, and he comes up over the front with the burger in his jaws.
func _dug() -> void:
	_dug_this_run = true
	dig.reset()
	if tasks:
		tasks.done("dumpster")
	player.hop_out(Vector3.BACK, FRONT_OUT)
	burger = food.add(_burger_model(), player.model.mouth.global_position, 0.0, "cheeseburger")
	burger.set_meta("town_loot", true)
	burger.add_to_group("grabbable")
	burger.reset_physics_interpolation()
	player._grab(burger)


## The donut on its way from his hand to the napkin (`put_donut`): eased there over SET_TIME, then lying there, his to
## take.
func _set_tick(delta: float) -> void:
	if _set_t < 0.0 or donut_down == null:
		return
	_set_t += delta
	var k := smoothstep(0.0, 1.0, minf(_set_t / SET_TIME, 1.0))
	var rest := Transform3D(Basis(Vector3.UP, 0.5), napkin_top())
	# Its way: up a little from his hand, then down onto the napkin.
	var at := _set_from.interpolate_with(rest, k)
	at.origin.y += sin(PI * k) * 0.06
	donut_down.global_transform = at
	if _set_t >= SET_TIME:
		_set_t = -1.0
		donut_down.global_transform = rest
		donut_down.add_to_group("shiny")


## Taken off the napkin, in his jaws (his own grab): task 3 ticks.
func _donut_taken() -> void:
	donut_down = null
	_set_t = -1.0
	donuts_taken += 1
	if tasks:
		tasks.done("donut")


## The little milk crate at his side, upturned: teal plastic, a post at each corner and slats round its sides, a napkin
## on its top. Solid as a box to its top.
func _build_side_crate(st: SurfaceTool) -> void:
	side_crate = _body("SideCrate", false)
	var c := SIDE_CRATE
	var h := SIDE_WIDE * 0.5
	_box(st, side_crate, c - Vector3(h, 0, h), c + Vector3(h, SIDE_TOP, h), Color.TRANSPARENT)
	_box(st, null, c + Vector3(-h, SIDE_TOP - 0.04, -h), c + Vector3(h, SIDE_TOP, h), CRATE_TEAL)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var post := c + Vector3(sx * (h - 0.02), 0, sz * (h - 0.02))
			_box(st, null, post - Vector3(0.02, 0, 0.02), post + Vector3(0.02, SIDE_TOP - 0.04, 0.02), CRATE_TEAL)
	for k in 3:
		var y := 0.04 + k * (SIDE_TOP - 0.1) / 2.0
		var color := CRATE_TEAL_DARK if k == 1 else CRATE_TEAL
		for side in 4:
			var b := Basis(Vector3.UP, side * PI * 0.5)
			LowPoly.add_box(st, Transform3D(b, c + Vector3(0, y, 0) + b * Vector3(0, 0, h - 0.01)),
				Vector3(SIDE_WIDE - 0.04, 0.035, 0.02), color)
	LowPoly.add_box(st, Transform3D(Basis(Vector3.UP, 0.4), napkin_top() - Vector3(0, NAPKIN_THICK * 0.5, 0)),
		Vector3(NAPKIN, NAPKIN_THICK, NAPKIN), NAPKIN_WHITE)


func _process(_delta: float) -> void:
	if spot.peeking() and spot.eyes():
		var camera := get_viewport().get_camera_3d()
		var rim := Vector3(middle().x, RIM + 0.06, DUMPSTER.end.y)
		spot.eyes().global_position = rim
		if camera:
			spot.eyes().look_at(camera.global_position)


# --- What's built ---------------------------------------------------------------------------------------------------


func _build_screen(st: SurfaceTool) -> void:
	var body := _body("DumpsterScreen", false)
	var a := SCREEN.position
	var b := SCREEN.end
	for wall: Array in [[a.x, a.x + BOARD, WALL_Z, b.y], [b.x - BOARD, b.x, WALL_Z, EAST_END], [a.x, b.x, a.y, a.y + BOARD]]:
		_box(st, body, Vector3(wall[0], 0.0, wall[2]), Vector3(wall[1], SCREEN_HIGH, wall[3]), WOOD)


func _build_dumpster(st: SurfaceTool) -> void:
	dumpster = _body("Dumpster", true)
	var a := Vector3(DUMPSTER.position.x, 0.0, DUMPSTER.position.y)
	var b := Vector3(DUMPSTER.end.x, RIM, DUMPSTER.end.y)
	# Solid as a box to its rim; drawn as one with its inside dark under the lid.
	_box(st, dumpster, a, b, Color.TRANSPARENT)
	_box(st, null, a + Vector3(0, 0.12, 0), Vector3(b.x, RIM - 0.02, b.z), GREEN)
	_box(st, null, Vector3(a.x + 0.06, RIM - 0.02, a.z + 0.06), Vector3(b.x - 0.06, RIM, b.z - 0.06), INSIDE)
	for edge: Array in [[a.x, b.x, a.z, a.z + 0.06], [a.x, b.x, b.z - 0.06, b.z], [a.x, a.x + 0.06, a.z, b.z],
			[b.x - 0.06, b.x, a.z, b.z]]:
		_box(st, null, Vector3(edge[0], RIM - 0.06, edge[2]), Vector3(edge[1], RIM + 0.02, edge[3]), GREEN_DARK)
	for x: float in [a.x + 0.15, b.x - 0.15]:
		for z: float in [a.z + 0.15, b.z - 0.15]:
			_box(st, null, Vector3(x - 0.06, 0.0, z - 0.06), Vector3(x + 0.06, 0.12, z + 0.06), GREEN_DARK)


func _build_crates(st: SurfaceTool) -> void:
	for i in CRATES.size():
		var c: Vector2 = CRATES[i]
		var body := _body("Crate%d" % (i + 1), true)
		crates.append(body)
		var a := Vector3(c.x - CRATE.x * 0.5, 0.0, c.y - CRATE.z * 0.5)
		var b := Vector3(c.x + CRATE.x * 0.5, CRATE.y, c.y + CRATE.z * 0.5)
		_box(st, body, a, b, CRATE_WOOD)
		for y: float in [0.16, 0.34]:
			_box(st, null, Vector3(a.x - 0.005, y - 0.015, a.z - 0.005), Vector3(b.x + 0.005, y + 0.015, b.z + 0.005),
				WOOD)


## The cook's bucket, upturned: a grey pail, wider at its foot, a rim round its foot and its base for a top. Solid to its
## top (as a cylinder).
func _build_bucket(st: SurfaceTool) -> void:
	bucket = _body("Bucket", false)
	var foot := BUCKET
	LowPoly.add_tube(st, [foot, foot + Vector3(0, BUCKET_TOP - 0.01, 0)], [BUCKET_FOOT, BUCKET_LID], 12,
		LowPoly.solid(BUCKET_GREY))
	LowPoly.add_tube(st, [foot, foot + Vector3(0, 0.035, 0)], [BUCKET_FOOT + 0.012, BUCKET_FOOT + 0.008], 12,
		LowPoly.solid(BUCKET_RIM))
	LowPoly.add_tube(st, [foot + Vector3(0, BUCKET_TOP - 0.015, 0), foot + Vector3(0, BUCKET_TOP, 0)],
		[BUCKET_LID + 0.004, BUCKET_LID], 12, LowPoly.solid(BUCKET_RIM))
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = BUCKET_FOOT
	shape.height = BUCKET_TOP
	col.shape = shape
	col.position = foot + Vector3(0, BUCKET_TOP * 0.5, 0)
	bucket.add_child(col)


## The lid, its pivot on the back edge at the rim: its own mesh, propped up.
func _build_lid() -> void:
	_lid = Node3D.new()
	_lid.name = "DumpsterLid"
	_lid.position = Vector3(DUMPSTER.get_center().x, RIM, DUMPSTER.position.y)
	_lid.rotation.x = -LID_OPEN
	add_child(_lid)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, 0.03, DUMPSTER.size.y * 0.5 + 0.02)),
		Vector3(DUMPSTER.size.x + 0.04, 0.05, DUMPSTER.size.y + 0.04), GREEN_DARK)
	var mesh := MeshInstance3D.new()
	mesh.mesh = LowPoly.commit(st)
	_lid.add_child(mesh)


## A half-eaten cheeseburger: its bun, a bite out of its top, the patty and the cheese.
func _burger_model() -> Node3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, 0.015, 0)), Vector3(0.13, 0.03, 0.13), BUN)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, 0.04, 0)), Vector3(0.135, 0.022, 0.135), PATTY)
	LowPoly.add_box(st, Transform3D(Basis(Vector3.UP, 0.4), Vector3(0, 0.055, 0)), Vector3(0.12, 0.008, 0.12), CHEESE)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(-0.02, 0.075, -0.015)), Vector3(0.09, 0.035, 0.1), BUN)
	var mesh := MeshInstance3D.new()
	mesh.name = "Cheeseburger"
	mesh.mesh = LowPoly.commit(st)
	return mesh


## A donut with pink icing and sprinkles, lying flat (its hole along its Y): on the bucket, in the cook's hand (cook.gd)
## and, taken, in his jaws.
static func donut_model() -> Node3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var around := 12
	var tube := 6
	var ring := func(i: int, j: int) -> Vector3:
		var a := TAU * i / around
		var b := TAU * j / tube
		var out := Vector3(cos(a), 0, sin(a))
		return out * (DONUT_R + cos(b) * DONUT_TUBE) + Vector3(0, sin(b) * DONUT_TUBE * 0.8 + DONUT_TUBE * 0.8, 0)
	for i in around:
		var mid := Vector3(cos(TAU * (i + 0.5) / around), 0, sin(TAU * (i + 0.5) / around)) * DONUT_R \
			+ Vector3(0, DONUT_TUBE * 0.8, 0)
		for j in tube:
			var a: Vector3 = ring.call(i, j)
			var b: Vector3 = ring.call(i + 1, j)
			var c: Vector3 = ring.call(i + 1, j + 1)
			var d: Vector3 = ring.call(i, j + 1)
			# The icing on its top half, the dough below.
			var top := (a.y + b.y + c.y + d.y) * 0.25 > DONUT_TUBE * 0.95
			var color := ICING if top else DOUGH
			LowPoly.add_tri(st, a, b, c, mid, color)
			LowPoly.add_tri(st, a, c, d, mid, color)
	for k in 9:
		var a := TAU * (k + 0.37 * (k % 3)) / 9.0
		var r := DONUT_R + DONUT_TUBE * (0.35 if k % 2 == 0 else -0.3)
		var at := Vector3(cos(a) * r, DONUT_TUBE * 1.58, sin(a) * r)
		LowPoly.add_box(st, Transform3D(Basis(Vector3.UP, a * 1.7), at), Vector3(0.016, 0.006, 0.005),
			SPRINKLES[k % SPRINKLES.size()])
	var mesh := MeshInstance3D.new()
	mesh.name = "Donut"
	mesh.mesh = LowPoly.commit(st)
	return mesh


func _body(called: String, hop_up: bool) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = called
	body.collision_layer = 1
	body.collision_mask = 0
	if hop_up:
		body.add_to_group("hop_up")
	add_child(body)
	return body


func _box(st: SurfaceTool, body: StaticBody3D, a: Vector3, b: Vector3, color := Color.TRANSPARENT) -> void:
	var size := (b - a).abs()
	var mid := (a + b) * 0.5
	if color.a > 0.0:
		LowPoly.add_box(st, Transform3D(Basis(), mid), size, color)
	if body:
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		col.position = mid
		body.add_child(col)

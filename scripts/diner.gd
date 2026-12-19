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
## The lid is placed only here, propped up as it's built. The cook decides when a bag lands (cook.gd).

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

const GREEN := Color("2f4a3a")
const GREEN_DARK := Color("1f2f26")
const INSIDE := Color("1a1c1a")
const WOOD := Color("6b5640")
const CRATE_WOOD := Color("8a6d4c")
const BUN := Color("c8904f")
const PATTY := Color("4a2e20")
const CHEESE := Color("e0b43c")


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

var _lid: Node3D
var _dug_this_run := false


func _ready() -> void:
	process_physics_priority = -1
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_build_screen(st)
	_build_dumpster(st)
	_build_crates(st)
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


## A bag lands in it (cook.gd): fresh trash, another burger in it. In it, he's thrown out, and the cook's after him.
func bag_lands() -> void:
	_dug_this_run = false
	if player and player.hiding_in == spot:
		bagged += 1
		_thrown_out()


## True while he's in it and hasn't dug out its burger since the last bag landed: E digs.
func can_dig(p: Player) -> bool:
	return lid_up and not _dug_this_run and p.hiding_in == spot and p.can("grab")


func _physics_process(_delta: float) -> void:
	if player == null:
		return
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

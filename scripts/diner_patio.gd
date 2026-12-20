extends Node3D
## The diner's patio (since 18 Dec 2026; CHANGE-BRIEF.md, "what phase 3 of the city builds, the customer and the pie"):
## its two round tables and their chairs, where the canvas's level map has them, and task 2, "Pinch the pie while they
## scroll" (the canvas's Tasks page: "The customer eats, scrolls and looks round. A ding gives 8 s. F onto the empty
## chair, and E takes the pie off the table." Ticked: "The pie is in his mouth."). Built by city.gd after the diner's
## yard and before the town, so the town's walkways go round it.
##   - **Table B,** the south one: the customer (customer.gd) in its west chair, facing east, her pie on the table in
##     front of her; its east chair empty, facing her, a hop-up (0.45 m, the brief's; player.gd HOP_UP_*).
##   - **Table A,** the north one: its two chairs empty, solid, not hop-ups.
##   - **The pie:** standing on the empty chair, E (`PieTake`, a press) takes it: task 2 ticks, and it's in his jaws, his
##     to eat (camp_food.gd), the cook's to take back if he's caught with it ("town_loot"). Once.
##   - **Taken with his own grab** (since 19 Dec 2026; CHANGE-BRIEF.md, "the pie on the table, taken with his own
##     grab, turned to it"; the author: "Fix the pie too", after the donut's): the pie lies on its plate at the
##     table's edge by the empty chair (PIE_AT), a thing of its own, one of the diner's food (camp_food.gd): still,
##     the cook's, sparkling. E up on the chair, his jaws free, turns him on the spot to it (player.gd
##     `turn_and_take()`), and he leans to it and takes it as anything, the plate left on the table. Task 2 ticks as
##     it's his. Till then it was made at his mouth.
##   - **The side door** (since 18 Dec 2026; CHANGE-BRIEF.md, "the customer's start, and the cook out of the side
##     door"): in the diner's back wall at its patio corner, where the game's camera sees it face on, drawn as the back
##     door is (diner_look.gd): the cook comes out of it when she calls him (cook.gd SIDE_DOOR). Drawn only.
## The tables, the chairs, the plate and the pie lying on it are placed only here; the pie once in his jaws by player.gd
## `_carry()`.

const Player := preload("res://scripts/player.gd")
const Interactable := preload("res://scripts/interactable.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")
const DinerLook := preload("res://scripts/diner_look.gd")

## The two tables' middles (x, z), from the canvas's level map, how wide round and how high.
const TABLE_A := Vector2(32.5, -16.7)
const TABLE_B := Vector2(32.5, -12.7)
const TABLE_R := 0.54
const TABLE_HIGH := 0.76
const TOP_THICK := 0.04
const POST_R := 0.05
## A chair: its seat's middle this far out from its table's middle, its seat SEAT wide and deep and SEAT_HIGH up (the
## brief's 0.45 m), its back BACK_HIGH over the seat on its far side.
const CHAIR_OUT := 1.05
const SEAT := 0.44
const SEAT_HIGH := 0.45
const BACK_HIGH := 0.42
const BACK_THICK := 0.05
## The pie on table B, toward the empty chair from the middle; and E's reach to it from his mouth on the chair. Since
## 19 Dec 2026 at the table's edge (0.18 m in before), so turned to it on the chair his lean reaches it; its plate's edge
## 0.08 m in from the table's.
const PIE_AT := 0.30
const PIE_R := 0.13
const PIE_REACH := 1.2
const PLATE_THICK := 0.01
## In his jaws by its rim (since 19 Dec 2026): its foot this far over his mouth and its middle this far out ahead of it, in
## his mouth's own space (camp_food.gd's hold hangs a thing's middle just under his mouth: up on the chair, at the table,
## half the pie went into the table's top and his chin).
const PIE_HOLD_UP := 0.005
const PIE_HOLD_AHEAD := 0.1
## Standing on the empty chair: his feet at least this high, within this of its seat's middle (level).
const ON_SEAT_UP := 0.3
const ON_SEAT_NEAR := 0.35

## The side door: from and to along the diner's back wall (x), in its face at BACK_Z (town.gd DINER's south side), its
## top; out from the wall as the back door is drawn (diner_look.gd `_back()`); its little window, lit, from and to m up.
const SIDE_DOOR := Vector2(34.62, 35.38)
const BACK_Z := -10.2
const SIDE_DOOR_HIGH := 2.05
const SIDE_WINDOW := Vector2(1.35, 1.72)

const TABLE_TOP := Color("d9d4c7")
const METAL := Color("4a4e55")
const CHAIR_SEAT := Color("8c3b33")
const CRUST := Color("c98d4a")
const CRUST_DARK := Color("9c6230")
const FILLING := Color("7a2238")
const PLATE := Color("eeeae0")


## E at the pie, only from up on the empty chair.
class PieTake extends "res://scripts/interactable.gd":
	var patio: Node3D

	func usable_by(player: Player) -> bool:
		# Since 19 Dec 2026: only with his jaws free (holding something, E lets go of it first, as anywhere).
		return patio.on_seat(player) and player.held == null and player.snack == null and super.usable_by(player)


## Set before it's added's ready runs its job (main.gd): the town's tasks, him, and the food the pie becomes.
var tasks
var player: Player
var food: Node3D

var empty_chair: StaticBody3D
var her_chair: StaticBody3D
var take: Interactable
## The pie: lying on its plate on the table till he takes it, then his (one of `food`'s); and whether it's been taken.
var pie: RigidBody3D
var taken := false

var _plate_mesh: MeshInstance3D


func _ready() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_table(st, TABLE_A, "TableA")
	_table(st, TABLE_B, "TableB")
	her_chair = _chair(st, TABLE_B, -1.0, "HerChair", false)
	empty_chair = _chair(st, TABLE_B, 1.0, "EmptyChair", true)
	_chair(st, TABLE_A, -1.0, "ChairAWest", false)
	_chair(st, TABLE_A, 1.0, "ChairAEast", false)
	_side_door(st)
	var mesh := MeshInstance3D.new()
	mesh.name = "PatioMesh"
	mesh.mesh = LowPoly.commit(st)
	add_child(mesh)
	_plate_mesh = MeshInstance3D.new()
	_plate_mesh.name = "PlateOnTable"
	_plate_mesh.mesh = _plate_model_mesh()
	_plate_mesh.position = pie_spot()
	add_child(_plate_mesh)
	take = PieTake.new()
	take.patio = self
	take.name = "PieTake"
	take.hold_time = 0.0
	take.reach = PIE_REACH
	# Up on the chair, the pie's his whichever way he's turned (Claude Code's).
	take.facing = 180.0
	take.prompt_height = 0.25
	take.position = pie_spot()
	take.enabled = func() -> bool: return not taken and pie != null
	take.finished.connect(_turn_to_pie)
	add_child(take)


## Since 19 Dec 2026: the pie laid on its plate once there's the diner's food to make it of (main.gd sets `food` after
## this is built), and task 2 ticked as it's his.
func _physics_process(_delta: float) -> void:
	if pie == null and not taken and food:
		_lay_pie()
	if not taken and pie and player and player.held == pie:
		_taken()


## The pie on its plate: one of the diner's food, lying still, the cook's, sparkling (thought_bubbles.gd "shiny").
func _lay_pie() -> void:
	pie = food.add(_pie_model(), pie_spot() + Vector3(0, PLATE_THICK, 0), 0.0, "pie")
	pie.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	pie.freeze = true
	pie.set_meta("town_loot", true)
	pie.set_meta("hold_offset", Vector3(0.0, PIE_HOLD_UP, -PIE_HOLD_AHEAD))
	pie.add_to_group("shiny")
	pie.reset_physics_interpolation()


## E up on the chair: he turns to the pie, and takes it with his own grab (player.gd `turn_and_take()`).
func _turn_to_pie() -> void:
	if pie and not taken:
		player.turn_and_take(pie)


## The side door in the diner's back wall, by the patio: steel in a chrome frame, a push bar, a kick plate, and its little
## window lit warm (a mesh of its own, glowing as the diner's windows do).
func _side_door(st: SurfaceTool) -> void:
	var x0 := SIDE_DOOR.x
	var x1 := SIDE_DOOR.y
	_back_box(st, x0 + 0.05, x1 - 0.05, 0.0, SIDE_DOOR_HIGH, 0.05, 0.08, DinerLook.DOOR_STEEL)
	_back_box(st, x0 - 0.03, x0 + 0.05, 0.0, SIDE_DOOR_HIGH + 0.08, 0.03, 0.1, DinerLook.CHROME)
	_back_box(st, x1 - 0.05, x1 + 0.03, 0.0, SIDE_DOOR_HIGH + 0.08, 0.03, 0.1, DinerLook.CHROME)
	_back_box(st, x0 - 0.03, x1 + 0.03, SIDE_DOOR_HIGH, SIDE_DOOR_HIGH + 0.08, 0.03, 0.1, DinerLook.CHROME)
	_back_box(st, x0 + 0.2, x1 - 0.2, 1.0, 1.05, 0.08, 0.12, DinerLook.CHROME)
	_back_box(st, x0 + 0.05, x1 - 0.05, 0.0, 0.25, 0.08, 0.085, DinerLook.STEEL)
	var mid := (x0 + x1) * 0.5
	_back_box(st, mid - 0.17, mid + 0.17, SIDE_WINDOW.x - 0.04, SIDE_WINDOW.y + 0.04, 0.08, 0.09, DinerLook.CHROME)
	var glow := SurfaceTool.new()
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	_back_box(glow, mid - 0.13, mid + 0.13, SIDE_WINDOW.x, SIDE_WINDOW.y, 0.09, 0.095, Color.WHITE)
	var lit := StandardMaterial3D.new()
	lit.albedo_color = DinerLook.WARM
	lit.emission_enabled = true
	lit.emission = DinerLook.WARM
	lit.emission_energy_multiplier = DinerLook.WINDOW_GLOW
	var window := MeshInstance3D.new()
	window.name = "SideDoorWindow"
	window.mesh = glow.commit()
	window.material_override = lit
	add_child(window)


## A box on the diner's back wall: x from, to; m up from, to; out from the wall (+z) from, to.
func _back_box(st: SurfaceTool, x0: float, x1: float, y0: float, y1: float, d0: float, d1: float, color: Color) -> void:
	var size := Vector3(x1 - x0, y1 - y0, d1 - d0)
	var middle := Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, BACK_Z + (d0 + d1) * 0.5)
	LowPoly.add_box(st, Transform3D(Basis(), middle), size, color)


## The pie on table B: its middle, on the table's top.
func pie_spot() -> Vector3:
	return Vector3(TABLE_B.x + PIE_AT, TABLE_HIGH, TABLE_B.y)


## The empty chair's seat's middle, and the customer's (on the ground).
func empty_seat() -> Vector3:
	return Vector3(TABLE_B.x + CHAIR_OUT, 0.0, TABLE_B.y)


func her_seat() -> Vector3:
	return Vector3(TABLE_B.x - CHAIR_OUT, 0.0, TABLE_B.y)


## True while he's standing up on the empty chair.
func on_seat(p: Player) -> bool:
	var d := p.global_position - empty_seat()
	return p.global_position.y >= ON_SEAT_UP and Vector2(d.x, d.z).length() <= ON_SEAT_NEAR


## Taken: it's his, and task 2 ticks.
func _taken() -> void:
	taken = true
	if tasks:
		tasks.done("pie")


# --- What's built ---------------------------------------------------------------------------------------------------

func _table(st: SurfaceTool, at: Vector2, called: String) -> void:
	var body := _body(called, false)
	var top := TABLE_HIGH - TOP_THICK
	_disc(st, Vector3(at.x, top, at.y), TABLE_R, TOP_THICK, TABLE_TOP)
	_disc(st, Vector3(at.x, 0.0, at.y), TABLE_R * 0.55, 0.03, METAL)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(at.x, top * 0.5, at.y)), Vector3(POST_R * 2, top, POST_R * 2), METAL)
	# Solid as its top and its post (he can walk under the top, as under a picnic table's).
	_shape(body, Vector3(at.x, TABLE_HIGH - TOP_THICK * 0.5, at.y), Vector3(TABLE_R * 1.7, TOP_THICK, TABLE_R * 1.7))
	_shape(body, Vector3(at.x, top * 0.5, at.y), Vector3(POST_R * 2, top, POST_R * 2))


## A chair `side` (-1 west, 1 east) of a table, facing it: its seat on `hop_up`'s body, its back on one of its own.
func _chair(st: SurfaceTool, table: Vector2, side: float, called: String, hop_up: bool) -> StaticBody3D:
	var mid := Vector3(table.x + side * CHAIR_OUT, 0.0, table.y)
	var body := _body(called, hop_up)
	LowPoly.add_box(st, Transform3D(Basis(), mid + Vector3(0, SEAT_HIGH - 0.02, 0)), Vector3(SEAT, 0.04, SEAT), CHAIR_SEAT)
	for corner in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
		var leg := mid + Vector3(corner.x * (SEAT * 0.5 - 0.03), (SEAT_HIGH - 0.04) * 0.5, corner.y * (SEAT * 0.5 - 0.03))
		LowPoly.add_box(st, Transform3D(Basis(), leg), Vector3(0.03, SEAT_HIGH - 0.04, 0.03), METAL)
	_shape(body, mid + Vector3(0, SEAT_HIGH * 0.5, 0), Vector3(SEAT, SEAT_HIGH, SEAT))
	var back := _body(called + "Back", false)
	var back_at := mid + Vector3(side * (SEAT * 0.5 - BACK_THICK * 0.5), SEAT_HIGH + BACK_HIGH * 0.5, 0)
	LowPoly.add_box(st, Transform3D(Basis(), back_at), Vector3(BACK_THICK, BACK_HIGH, SEAT), CHAIR_SEAT)
	_shape(back, back_at, Vector3(BACK_THICK, BACK_HIGH, SEAT))
	return body


func _body(called: String, hop_up: bool) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = called
	body.collision_layer = 1
	body.collision_mask = 0
	if hop_up:
		body.add_to_group("hop_up")
	add_child(body)
	return body


func _shape(body: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = at
	body.add_child(col)


## A flat eight-sided disc `thick` high, its foot's middle at `foot`.
func _disc(st: SurfaceTool, foot: Vector3, r: float, thick: float, color: Color) -> void:
	var sides := 12
	var mid := foot + Vector3(0, thick * 0.5, 0)
	for i in sides:
		var a := TAU * i / sides
		var b := TAU * (i + 1) / sides
		var pa := Vector3(cos(a) * r, 0, sin(a) * r)
		var pb := Vector3(cos(b) * r, 0, sin(b) * r)
		var up := Vector3(0, thick, 0)
		LowPoly.add_tri(st, foot + up, foot + pa + up, foot + pb + up, mid, color)
		LowPoly.add_tri(st, foot, foot + pb, foot + pa, mid, color)
		LowPoly.add_tri(st, foot + pa, foot + pb, foot + pb + up, mid, color)
		LowPoly.add_tri(st, foot + pa, foot + pb + up, foot + pa + up, mid, color)


## The plate it stands on, left on the table once he's taken the pie (since 19 Dec 2026).
func _plate_model_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_disc(st, Vector3.ZERO, PIE_R + 0.03, PLATE_THICK, PLATE)
	return LowPoly.commit(st)


## A cherry pie, a slice gone, its foot at 0: what stands on the plate.
func _pie_model_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_disc(st, Vector3.ZERO, PIE_R, 0.035, CRUST_DARK)
	_disc(st, Vector3(0, 0.035, 0), PIE_R - 0.012, 0.008, CRUST)
	for i in 3:
		var a := TAU * i / 3.0 + 0.3
		LowPoly.add_box(st, Transform3D(Basis(Vector3.UP, a), Vector3(0, 0.045, 0)), Vector3(PIE_R * 1.8, 0.006, 0.018), CRUST)
	# The slice gone: its filling shows at the cut.
	LowPoly.add_box(st, Transform3D(Basis(Vector3.UP, -0.5), Vector3(PIE_R * 0.45, 0.022, PIE_R * 0.3)),
			Vector3(PIE_R * 0.7, 0.03, 0.012), FILLING)
	return LowPoly.commit(st)


## In a holder (since 19 Dec 2026), so camp_food.gd measures it (it looks for the meshes under what it's given): its size
## for his reach and how it hangs in his jaws, and a collider of its own if it's dropped.
func _pie_model() -> Node3D:
	var holder := Node3D.new()
	holder.name = "Pie"
	var mesh := MeshInstance3D.new()
	mesh.name = "PieMesh"
	mesh.mesh = _pie_model_mesh()
	holder.add_child(mesh)
	return holder

extends Node3D
## Lot 1's bin: a green wheelie bin on lot 1's back porch, east of the back door, solid, with nothing to do.
##
## It was task 4, "Prove the raccoon-proof bin wrong" (CHANGE-BRIEF.md, "what phase 4 of the city builds, its third
## piece, the raccoon-proof bin"): three bungee cords to tug off, a motion light over it, its owner, and a lid that flew
## over the fence. On 20 Dec 2026, at the author's word, its owner was taken out ("lot 1's owner taken out, and the
## motion light just a light"), then the task ("no remove this task"; of two ways, "Leave it as a prop": CHANGE-BRIEF.md,
## "task 4 taken out, the bin left as a prop"). Its cords, its motion light, its lid's flight and the chicken leg went
## with it. Built by city.gd before the town, so the town's walkways go round it.
##
## One writer: this script places the bin and its lid, once, as it's built. It decides nothing.

const LowPoly := preload("res://scripts/lowpoly.gd")

## The bin's middle on the porch (the canvas's), and its size: across (x), high, deep (z). Its back's a metre off the
## house's back wall (z −13.2).
const BIN_AT := Vector3(57.1, 0.0, -11.7)
const BIN := Vector3(0.58, 1.05, 0.69)
## Its colours: the bin, its lid, its wheels and handle.
const GREEN := Color("3f5e3a")
const LID := Color("324b2e")
const WHEEL := Color("1f2224")

var body: StaticBody3D
var lid: MeshInstance3D


func _ready() -> void:
	body = StaticBody3D.new()
	body.name = "LotBin"
	body.collision_layer = 1
	body.collision_mask = 0
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = BIN
	col.shape = box
	col.position = BIN_AT + Vector3(0.0, BIN.y * 0.5, 0.0)
	body.add_child(col)
	add_child(body)
	var look := MeshInstance3D.new()
	look.name = "Bin"
	look.mesh = _bin_mesh()
	add_child(look)
	lid = MeshInstance3D.new()
	lid.name = "BinLid"
	lid.mesh = LowPoly.box(Vector3(BIN.x + 0.02, 0.05, BIN.z + 0.02), LID)
	lid.position = BIN_AT + Vector3(0.0, BIN.y - 0.02, 0.0)
	add_child(lid)


func _bin_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body_size := Vector3(BIN.x - 0.04, BIN.y - 0.08, BIN.z - 0.06)
	LowPoly.add_box(st, Transform3D(Basis(), BIN_AT + Vector3(0.0, 0.04 + body_size.y * 0.5, 0.0)), body_size, GREEN)
	# Its handle at the back, by the wall, and its wheels.
	LowPoly.add_box(st, Transform3D(Basis(), BIN_AT + Vector3(0.0, BIN.y - 0.1, -BIN.z * 0.5 - 0.02)),
		Vector3(BIN.x * 0.7, 0.04, 0.04), WHEEL)
	for side: float in [-1.0, 1.0]:
		var at := BIN_AT + Vector3(side * (BIN.x * 0.5 - 0.06), 0.09, -BIN.z * 0.5 + 0.07)
		LowPoly.add_tube(st, [at - Vector3(0.04, 0, 0), at + Vector3(0.04, 0, 0)], [0.09, 0.09], 8,
			LowPoly.solid(WHEEL))
	return LowPoly.commit(st)

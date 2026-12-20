extends Node3D
## Lot 2's birdbath: a low stone birdbath in lot 2's yard, water in its bowl, solid, with nothing to do.
##
## It was task 5, "Wash dinner in the birdbath, obviously" (CHANGE-BRIEF.md, "what phase 4 of the city builds, its second
## piece, the birdbath"): food in his jaws washed at its rim and eaten there. On 20 Dec 2026, at the author's word
## ("remove it"; of two ways, "Leave it as a prop": CHANGE-BRIEF.md, "task 5 taken out, the birdbath left as a prop"),
## the task was taken out, and its four ways to wash at it with it. Built by city.gd before the town, so the town's
## walkways go round its bowl.
##
## One writer: this script places the birdbath, once, as it's built. It decides nothing.

const LowPoly := preload("res://scripts/lowpoly.gd")

## Its middle (the canvas's, at 13 px a metre), its bowl's reach round, its rim's height, its pedestal's.
const SPOT := Vector2(65.5, -8.7)
const BOWL_R := 0.54
const RIM := 0.42
const PEDESTAL_R := 0.13

const STONE := Color("8e8b84")
const STONE_DARK := Color("6d6a64")
const WATER := Color("34506a")

## The bowl's body.
var body: StaticBody3D


func _ready() -> void:
	position = Vector3(SPOT.x, 0.0, SPOT.y)
	_build()


func _build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A square plinth, the pedestal and the bowl flaring out to its rim.
	LowPoly.add_box(st, Transform3D(Basis.IDENTITY, Vector3(0, 0.03, 0)), Vector3(0.42, 0.06, 0.42), STONE_DARK)
	LowPoly.add_tube(st, [Vector3(0, 0.05, 0), Vector3(0, RIM - 0.14, 0)], [PEDESTAL_R, PEDESTAL_R * 0.8], 8,
		LowPoly.solid(STONE))
	LowPoly.add_tube(st, [Vector3(0, RIM - 0.15, 0), Vector3(0, RIM - 0.06, 0), Vector3(0, RIM, 0)],
		[PEDESTAL_R * 1.2, BOWL_R * 0.9, BOWL_R], 12, LowPoly.solid(STONE))
	var mesh := MeshInstance3D.new()
	mesh.name = "Stone"
	mesh.mesh = LowPoly.commit(st)
	add_child(mesh)
	# The water in it, a little glossy, as the park's puddle (scent.gd).
	var water := MeshInstance3D.new()
	water.name = "Water"
	var disc := CylinderMesh.new()
	disc.top_radius = BOWL_R - 0.07
	disc.bottom_radius = BOWL_R - 0.07
	disc.height = 0.004
	disc.radial_segments = 24
	water.mesh = disc
	water.position = Vector3(0, RIM + 0.004, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = WATER
	mat.roughness = 0.12
	mat.metallic = 0.35
	water.material_override = mat
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	# Solid as its bowl.
	body = StaticBody3D.new()
	body.name = "Bowl"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CylinderShape3D.new()
	shape.radius = BOWL_R
	shape.height = RIM
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = Vector3(0, RIM * 0.5, 0)
	body.add_child(col)
	add_child(body)

extends Node3D
## The target: you move it with the arrow keys or WASD, and Space makes a noise where it is (level.gd noise()).
## In the bush's cell it's hidden: a guard sees into the bush only from PEEK or nearer, and even then it doesn't
## see the target, as in the game.
## Written by Claude Code on 12 Dec 2026 (CHANGE-BRIEF.md, "teach/"). MIT licence: teach/LICENSE.

## How fast it moves, in metres a second.
const SPEED := 3.0

## The level (level.gd).
var level: Node3D
## True while it's in the bush.
var hidden := false
var _look: StandardMaterial3D


func _ready() -> void:
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.18
	capsule.height = 0.6
	body.mesh = capsule
	body.position = Vector3(0.0, 0.3, 0.0)
	_look = StandardMaterial3D.new()
	_look.albedo_color = Color(0.95, 0.2, 0.25)
	_look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	body.material_override = _look
	add_child(body)


## Where it is, on the ground: x and z, in metres.
func ground() -> Vector2:
	return Vector2(position.x, position.z)


## Puts it at `at`, on the ground.
func place_at(at: Vector2) -> void:
	position = Vector3(at.x, 0.0, at.y)
	hidden = level.in_bush(at)


func _physics_process(delta: float) -> void:
	var move := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if move != Vector2.ZERO:
		var at := ground()
		var to := at + move * SPEED * delta
		# Each way on its own, so it slides along a tent's side.
		if level.open_at(Vector2(to.x, at.y)):
			at.x = to.x
		if level.open_at(Vector2(at.x, to.y)):
			at.y = to.y
		place_at(at)
	if Input.is_action_just_pressed("noise"):
		level.noise(ground())
	_look.albedo_color.a = 0.35 if hidden else 1.0

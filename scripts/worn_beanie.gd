extends Node3D
## The camper's red beanie, part of the raccoon in Level 2 (CHANGE-BRIEF.md, revised 17 Dec 2026: "the beanie he wears
## in Level 2, and the Ctrl at the squeezes"; the author: "now this will be a part of the raccoon make sure for level 2
## its always there for it").
##
## Level 1's chase ends with it on his head as the thing he holds (camp_finale.gd `_throw_beanie`, player.gd `held`). In
## Level 2 he wears it: a child of his mouth's marker, which rides his head bone, where Level 1's `_carry` puts it, so it
## looks as it did. It's never his `held`, so his mouth is free for the town's food, and nothing he does lets go of it:
## not E, not a catch, not a car's knock. main.gd puts it on him as Level 2 opens (`put_on`).
##
## Its transform is set once, as it's put on; then it moves only with his head. Nothing writes it after. Since 20 Dec
## 2026 (CHANGE-BRIEF.md, "the city's finale", step 3: the carrier's door slamming on him) `knock()` hops the beanie's
## drawn mesh up off his head and back down onto it, KNOCK_UP over KNOCK_TIME; this script is still its one writer.
## Since 20 Dec 2026 (step 4, home at his tree, home_ending.gd) `tilt()` knocks it askew on his head as he tumbles out of
## the carrier, and `straighten()` turns it back to TURN as he tugs it straight (his `straighten`).

## The camper's rig, whose beanie it is (camp_finale.gd takes the same mesh off him, `_worn`).
const CAMPER := "res://assets/characters/chubby_boy.glb"
## Where it sits from his mouth's marker, as in Level 1 (camp_finale.gd `_throw_beanie`, its "hold_offset" and
## "hold_rotation"): on his crown, pushed back a little.
const ON_HEAD := Vector3(0, 0.36, 0.18)
const TURN := Vector3(0.2, 0, 0)
## Knocked: how far up off his head it hops (in his mouth's marker's own space), and for how long, up and back down.
const KNOCK_UP := 0.3
const KNOCK_TIME := 0.6

## The beanie's mesh as drawn (null without the camper's rig).
var drawn: MeshInstance3D


## Puts it on `player`'s head and returns it; if he wears one already, that one.
func put_on(player: Node) -> Node3D:
	var mouth: Node3D = player.model.mouth
	var worn := mouth.get_node_or_null("WornBeanie") as Node3D
	if worn:
		queue_free()
		return worn
	name = "WornBeanie"
	transform = Transform3D(Basis.from_euler(TURN), ON_HEAD)
	mouth.add_child(self)
	return self


func _ready() -> void:
	var mesh := _mesh()
	if mesh == null:
		return
	drawn = MeshInstance3D.new()
	drawn.mesh = mesh
	# The mesh is in his rig's space, at his head's height: its middle brought to the beanie's own, as in Level 1.
	drawn.position = -mesh.get_aabb().get_center()
	add_child(drawn)


## Knocked up off his head, and back down onto it (since 20 Dec 2026).
func knock() -> void:
	if drawn == null:
		return
	var rest := drawn.position
	var tween := create_tween()
	tween.tween_property(drawn, "position", rest + Vector3(0.0, KNOCK_UP, 0.0), KNOCK_TIME * 0.4) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(drawn, "position", rest, KNOCK_TIME * 0.6).set_trans(Tween.TRANS_BOUNCE) \
		.set_ease(Tween.EASE_OUT)


## Since 20 Dec 2026: knocked askew on his head, `angle` (radians) about its own front-to-back line.
func tilt(angle: float) -> void:
	rotation = Vector3(TURN.x, TURN.y, angle)


## Since 20 Dec 2026: turned back straight over `time`, as his paws tug it.
func straighten(time: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "rotation", TURN, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the beanie given back at his tree"): lifted off his head over `time` and held
## between his two paws `a` and `b` (bone attachments), HOLD_UP over their middle, upright; this script still its one
## writer.
const HOLD_UP := 0.05
var _between: Array = []
var _lift_from := Transform3D()
var _lift_t := 0.0
var _lift_time := 0.0


func hold_between(a: Node3D, b: Node3D, time: float) -> void:
	_lift_from = global_transform
	top_level = true
	global_transform = _lift_from
	_between = [a, b]
	_lift_t = 0.0
	_lift_time = maxf(time, 0.001)


## Then into the camper's hand: under `parent`, eased to `at` (its own place there) over `time`, as big as it was.
func hand_to(parent: Node3D, at: Vector3, time: float) -> void:
	_between = []
	var g := global_transform
	top_level = false
	reparent(parent, false)
	global_transform = g
	var tween := create_tween()
	tween.tween_property(self, "position", at, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _process(delta: float) -> void:
	if _between.is_empty():
		return
	var a: Node3D = _between[0]
	var b: Node3D = _between[1]
	if not is_instance_valid(a) or not is_instance_valid(b):
		return
	_lift_t += delta
	var k := smoothstep(0.0, 1.0, clampf(_lift_t / _lift_time, 0.0, 1.0))
	var mid := (a.global_position + b.global_position) * 0.5 + Vector3.UP * HOLD_UP
	var flat := Vector3(_lift_from.basis.z.x, 0.0, _lift_from.basis.z.z)
	var yaw := atan2(flat.x, flat.z) if flat.length() > 0.01 else 0.0
	var size := _lift_from.basis.get_scale()
	var upright := Basis(Vector3.UP, yaw).scaled(size)
	var from_q := _lift_from.basis.get_rotation_quaternion()
	var basis_now := Basis(from_q.slerp(upright.get_rotation_quaternion(), k)).scaled(size)
	global_transform = Transform3D(basis_now, _lift_from.origin.lerp(mid, k))


## The beanie's mesh, off the camper's rig.
static func _mesh() -> Mesh:
	if not ResourceLoader.exists(CAMPER):
		return null
	var rig := (load(CAMPER) as PackedScene).instantiate()
	var found: Mesh = null
	for node in rig.find_children("*", "MeshInstance3D", true, false):
		if "Beanie" in String(node.name):
			found = (node as MeshInstance3D).mesh
	rig.free()
	return found

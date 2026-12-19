extends Node3D
## The girl's folding camp chair by the fire, where she sits for a while after warming her hands (her "sit" step,
## campsite.gd _routines; her `sit` clip, tools/blender/animate_simple_girl.py).
##   - It came with Let the balloons go (camp_balloons.gd, 21 Nov 2026): she set it out on her first balloon step and
##     tied the balloons to it. Since 27 Nov 2026 the balloons are gone (CHANGE-BRIEF.md's revision of that day, "a
##     trip line takes the balloons' place"; the author: "We can remove the balloon routine"), and the chair stands
##     here from the start, at my word ("Keep the chair and her sit").
##   - The node stands at PLACE, turned (campsite.gd) so the chair faces the fire, its -Z.
##   - Since 29 Nov 2026 it's solid to him (the author: "when she sits on the chair we are goin through the object"): a
##     box round it, SOLID, as high as its back, on player.gd PROP_LAYER, which only he runs into. So the people, their
##     sight and their walkways (baked on layer 1, campsite.gd) are as they were, and she still sits in it. While he has
##     it in his jaws it doesn't stop him (a collision exception).
##   - Since 29 Nov 2026, too: E at it with her sitting on it alerts her, as being seen does (camp_person.gd `alert`; the
##     author: "it should alert her if tried to move"). It stays put.
##   - Since 28 Nov 2026 (CHANGE-BRIEF.md, "the bear bag dropped on the girl, lured under it in her own chair"; the
##     author's pick, "The girl's chair"), he can drag it, as the keeper's box is dragged (camp_box.gd): E held at its
##     back or a side takes it in his jaws (player.gd `grip`), and while E's held the move keys take him and it any
##     way, at DRAG_SPEED, the chair trailing his mouth, the side he has it by toward him. Anything solid in its way
##     (BLOCK_MASK, tested from GROUND_GAP up) stops it, and so does the camp's edge (campsite.gd CAMP_ZONE, less EDGE).
##     Not while she's on it, nor with the trip line tied to it (camp_trip.gd `tied_to`). Each move tells the camp
##     (campsite.gd `chair_moved`), so where she sits and the trip line's tie place follow it. Where it is, is game
##     state: the bear bag drops on whoever sits under it (camp_bear_bag.gd).
##   - Since 14 Dec 2026 (CHANGE-BRIEF.md, "the girl's chair dragged the way the keys point"; the author: "the draging of
##     the chair is so cluncky", "its goint he opposite direction when draged", "it should move natrually in the
##     direction it is being pushed by the user") it goes as he goes, by his step each tick, and keeps its turn: pushed,
##     pulled or taken sideways, it goes the way the move keys point. Till then it trailed his mouth like a trailer on
##     a hitch, which folded sideways when he pushed it: he walked round it, and it went 0.35 m for his 1.32 m.

const LowPoly := preload("res://scripts/lowpoly.gd")
const Interactable := preload("res://scripts/interactable.gd")
const Player := preload("res://scripts/player.gd")

## Where it is, from the camp's middle (Forest.CAMP, x, z), facing the fire. Since 9 Dec 2026 right in front of the bear
## bag, on the line from under the bag to the fire (the author: "can we have the girls chair right infront of the bear bag
## ? The chair should be in line with the bag so the user is able to drag in a strigh line"): campsite.gd FIRE + (2.17,
## -1.38), so the chair's middle (CHAIR, 0.3 m further from the fire) is 2.42 m east and 1.54 m north of the fire, 1.5 m
## from under the bag (camp_bear_bag.gd TREE, LIMB_DIR, HANG_AT), its back to it. Taken by its back and pulled straight
## back, it's under the bag. From 29 Nov 2026 it stood north of the fire, behind the speaker, its middle 0.29 m east and
## 4.68 m north of the fire, 4.1 m from under the bag (PLACE (-2.23, -5.18): "put the chair she sits on near the tree").
## From 24 Nov 2026 it was south-west of the fire, its middle 1.3 m west and 4.3 m south of it (PLACE (-3.75, 3.25):
## "chair where the raccon is sittong", "facing the fire ofc"; camp_balloons.gd's PLACE and CHAIR till 27 Nov 2026).
const PLACE := Vector2(-0.33, -2.18)
## The chair, from PLACE: where its middle stands (x, z), facing -Z; its seat's height, width and depth, and its back's
## top (m).
const CHAIR := Vector2(0.0, 0.3)
const SEAT := Vector3(0.48, 0.42, 0.42)
const BACK_TOP := 0.85
const CANVAS := Color("3f6a5c")
const FRAME := Color("8d9196")
## Where she stands to sit, from PLACE: the seat's middle, less her sit's SIT_BACK (animate_simple_girl.py: her hips
## go 0.37 m back over her feet), facing the chair's way. Then her hips are over the seat's middle, at its height.
const SIT := Vector2(CHAIR.x, CHAIR.y - 0.37)
## Dragged (since 28 Nov 2026): how fast (m/s, the keeper's box's), how far out from the middle of the side he has it
## by he stands (m, the box's HOLD_AT), and where he takes it in his jaws (out from that side, and up); what stops it,
## tested from GROUND_GAP up; and how far inside the camp's edge it stops (m).
const DRAG_SPEED := 1.4
const HOLD_AT := 0.41
const GRIP_OUT := 0.04
const GRIP_UP := 0.2
const BLOCK_MASK := 1
const GROUND_GAP := 0.04
const EDGE := 0.3
## Solid to him (since 29 Nov 2026): its box round the chair's middle (x, up, z: its seat and armrests across, its leaning
## back behind, as high as the back's top, more than his jump), and how far back of the middle it sits.
const SOLID := Vector3(0.52, BACK_TOP, 0.5)
const SOLID_BACK := 0.03

## Set before it's added (campsite.gd).
var camp

var _player: Player
var _grab: Interactable
## Gripped: the side he took it by, in its own space (±X or ±Z), the way out from it (level, in the camp's space), and
## where he was last tick, the chair's place good for it.
var _side := Vector3.ZERO
var _axis := Vector3.ZERO
var _him_was := Vector3.ZERO
var _shape: BoxShape3D
## What he runs into (since 29 Nov 2026).
var _body: StaticBody3D


func _ready() -> void:
	add_child(_build_chair())
	if camp == null:
		return
	_body = StaticBody3D.new()
	_body.collision_layer = Player.PROP_LAYER
	_body.collision_mask = 0
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = SOLID
	col.shape = box
	col.position = Vector3(CHAIR.x, SOLID.y * 0.5, CHAIR.y + SOLID_BACK)
	_body.add_child(col)
	add_child(_body)
	# After he's moved each tick, so the chair goes where he's got to.
	process_physics_priority = 10
	_shape = BoxShape3D.new()
	_shape.size = Vector3(SEAT.x, BACK_TOP - GROUND_GAP * 2.0, SEAT.z + 0.1)
	_grab = Interactable.new()
	_grab.camp = camp
	_grab.prompt_height = 0.35
	# Which way it is is judged from his middle, not his mouth (interactable.gd `drag`, as the plug's and the pot's
	# post's): right up at the chair his snout is past its edge, and from his mouth its side was beside him.
	_grab.drag = true
	_grab.enabled = _can_take
	_grab.finished.connect(_take)
	add_child(_grab)


## The chair's middle, on the ground.
func middle() -> Vector3:
	return to_global(Vector3(CHAIR.x, 0.0, CHAIR.y))


## Where she stands to sit on it (SIT), and which way she faces then: its way (its -Z), and a person faces their +Z.
func sit_spot() -> Vector3:
	return to_global(Vector3(SIT.x, 0.0, SIT.y))


func sit_yaw() -> float:
	return global_rotation.y + PI


## True while he has it in his jaws.
func gripped() -> bool:
	return _player != null and _player.gripping == self


## True while she's sitting on it (at her sit step, there).
func occupied() -> bool:
	return sitter() != null


## Who's sitting on it (the girl, at her sit step, there), or null.
func sitter() -> Node3D:
	if camp == null:
		return null
	for person in camp.people:
		if person.role == "girl" and person.activity() == "sit" and person.at_activity():
			return person
	return null


## E at it takes it in his jaws: once the camp's tasks are out, his mouth empty, and not while the trip line's tied to
## it. Nor while the bear bag lies burst by it (camp_bear_bag.gd `opened`), its treats spilled round it, so E there is
## for them. With her on it, E's still his to try, and alerts her (`_take`).
func _can_take() -> bool:
	return camp.tasks != null and camp.tasks.revealed and _player != null and _player.gripping == null \
		and _player.held == null and _player.snack == null \
		and not (camp.trip != null and camp.trip.tied_to("chair")) \
		and not (camp.bear_bag != null and camp.bear_bag.opened)


## For player.gd `grip`: dragged free, any way, at DRAG_SPEED; the way out from the side he took; what he faces; and
## where he holds it from, out from the middle of that side (HOLD_AT).
func drag_free() -> bool:
	return true


func drag_speed() -> float:
	return DRAG_SPEED


func pull_axis() -> Vector3:
	return _axis


func face_point() -> Vector3:
	return middle()


func grip_stand() -> Vector3:
	var out: Vector3 = _flat(global_basis * _side).normalized()
	return middle() + out * (_half(_side) + HOLD_AT)


## player.gd `let_go`: it stays where it's got to, solid to him again.
func released(by) -> void:
	if by and _body:
		by.remove_collision_exception_with(_body)


## Where he takes it in his jaws, on its side toward `from` (for the tests too).
func grip_point(from: Vector3) -> Vector3:
	var side := _side_toward(from)
	return middle() + global_basis * (side * (_half(side) + GRIP_OUT)) + Vector3.UP * GRIP_UP


func _physics_process(_delta: float) -> void:
	if camp == null:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	# Held only while E is, and never with her on it.
	if gripped() and (not Input.is_action_pressed("grab") or occupied()):
		_player.let_go()
	if gripped():
		_drag()
	_grab.global_position = grip_point(_player.global_position)


## E at it: in his jaws, to be dragged about while E's held, and not solid to him meanwhile. With her sitting on it, a
## tug at it alerts her instead, as being seen does, and it stays put (since 29 Nov 2026).
func _take() -> void:
	_grab.reset()
	if _player == null:
		return
	var on := sitter()
	if on:
		on.alert()
		return
	if _body:
		_player.add_collision_exception_with(_body)
	_side = _side_toward(_player.global_position)
	_axis = _flat(global_basis * _side).normalized()
	_him_was = _player.global_position
	_player.grip(self)


## Gripped, each tick, once he's stepped in to it: since 14 Dec 2026 it goes by his step this tick, along the ground,
## and keeps its turn, if nothing solid's in the way and it stays in the camp; if not, he's held where he was. Till
## then it trailed his mouth and turned to it, as the box does (camp_box.gd).
func _drag() -> void:
	if not _player.grip_ready:
		_him_was = _player.global_position
		return
	# A step too small to bother with waits, and adds to the next, so none of his way is lost.
	var step := _flat(_player.global_position - _him_was)
	if step.length() < 0.0005:
		return
	var want := middle() + step
	var to := global_transform.translated(step)
	var blocked: bool = not camp.in_camp(want, -EDGE)
	if not blocked:
		var already := _in_the_way(global_transform)
		for rid: RID in _in_the_way(to):
			if rid not in already:
				blocked = true
				break
	if blocked:
		_player.global_position = Vector3(_him_was.x, _player.global_position.y, _him_was.z)
		_player.velocity = Vector3.ZERO
		return
	global_transform = to
	_him_was = _player.global_position
	camp.chair_moved()


## How far its side `side` (±X or ±Z, in its own space) is from its middle (m).
func _half(side: Vector3) -> float:
	return absf(side.x) * SEAT.x * 0.5 + absf(side.z) * SEAT.z * 0.5


## What solid there is where the chair would be with the node at `at`, as RIDs (not him, not the ground).
func _in_the_way(at: Transform3D) -> Array[RID]:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _shape
	query.transform = Transform3D(at.basis, at * Vector3(CHAIR.x, GROUND_GAP + _shape.size.y * 0.5, CHAIR.y))
	query.collision_mask = BLOCK_MASK
	query.exclude = [_player.get_rid()]
	var found: Array[RID] = []
	for hit: Dictionary in get_world_3d().direct_space_state.intersect_shape(query, 8):
		found.append(hit.rid)
	return found


## Its side toward `from`, outward, in its own space (±X or ±Z).
func _side_toward(from: Vector3) -> Vector3:
	var to: Vector3 = global_basis.inverse() * (from - middle())
	var across := absf(to.x) / (SEAT.x * 0.5)
	var along := absf(to.z) / (SEAT.z * 0.5)
	if across >= along:
		return Vector3(1.0 if to.x >= 0.0 else -1.0, 0.0, 0.0)
	return Vector3(0.0, 0.0, 1.0 if to.z >= 0.0 else -1.0)


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


## A folding camp chair, low-poly: a canvas seat and back on a frame of thin legs crossed at the sides, and armrests.
## Facing -Z, its middle on CHAIR.
func _build_chair() -> Node3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := SEAT.x * 0.5
	var d := SEAT.z * 0.5
	var leg := 0.022
	# The seat, sagging a little, and the back, leaning back.
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, SEAT.y, 0)), Vector3(SEAT.x, 0.03, SEAT.z), CANVAS)
	var lean := Basis(Vector3.RIGHT, -0.18)
	LowPoly.add_box(st, Transform3D(lean, Vector3(0, (SEAT.y + BACK_TOP) * 0.5, d + 0.04)),
		Vector3(SEAT.x, BACK_TOP - SEAT.y, 0.025), CANVAS)
	# The legs: an X at each side, from the front foot to the back of the seat and back again.
	for x: float in [-w, w]:
		for pair: Array in [[Vector3(x, 0, -d), Vector3(x, SEAT.y, d)], [Vector3(x, 0, d), Vector3(x, SEAT.y, -d)]]:
			_add_bar(st, pair[0], pair[1], leg)
		# The back's upright, and the armrest.
		_add_bar(st, Vector3(x, SEAT.y, d), Vector3(x, BACK_TOP, d + 0.13), leg)
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(x, SEAT.y + 0.2, 0)), Vector3(0.05, 0.025, SEAT.z), CANVAS)
		_add_bar(st, Vector3(x, SEAT.y, -d), Vector3(x, SEAT.y + 0.2, -d), leg)
	# A bar along the front and the back at the feet.
	_add_bar(st, Vector3(-w, 0.03, -d), Vector3(w, 0.03, -d), leg)
	_add_bar(st, Vector3(-w, 0.03, d), Vector3(w, 0.03, d), leg)
	var mi := MeshInstance3D.new()
	mi.mesh = LowPoly.commit(st)
	mi.position = Vector3(CHAIR.x, 0, CHAIR.y)
	return mi


## A square bar of `size` from `a` to `b`.
func _add_bar(st: SurfaceTool, a: Vector3, b: Vector3, size: float) -> void:
	var along := b - a
	var basis := Basis(Quaternion(Vector3.UP, along.normalized()))
	LowPoly.add_box(st, Transform3D(basis, (a + b) * 0.5), Vector3(size, along.length(), size), FRAME)

extends Node3D
## The keeper's box at the camp (keeper_box.gd is its look): a hiding place he can drag about, and
## Scare a camper, a level 1 task (camp_tasks.gd "scare"). Asked for on 23 Nov 2026, after riding it
## into the green tent didn't work in play ("everything beyond hiding in the box looks wrong ...
## something other we need to think"), the author: "It can be just like scare a person. So when you
## hide inside the box, maybe we can have like rustling ... F maybe as a key to shuffle the box when
## somebody's around. If anybody whoever is around that box ... when they come to check the box, we
## can jump out to scare them, and then that would be a task ... It doesn't have to be the same guy.
## Anybody. And can we give the ability for the raccoon to like drag the box around? Like like it's a
## block ... similar to what we have done to the cloth."
##   - Once the camp's tasks are revealed it's a hiding place, as the bush is: walking into it, he
##     dives in.
##   - In it, F rustles it: it shakes, and it's a noise HEAR_RUSTLE round (campsite.gd `noise`), so
##     whoever hears it wonders. The nearest of them still going about their routine (or wondering)
##     comes right up to it and bends over it to look (camp_person.gd `check`). Not again for
##     RUSTLE_AGAIN.
##   - In it, E bursts him out, a short hop (BURST_OUT) at the nearest camper within SCARE_REACH:
##     each of them not alarmed already takes fright, as on seeing him (camp_person.gd `scare`), and
##     the task's done. With nobody near, he just pops out toward the camera.
##   - In it, the two keys show over it (camp_input.gd draws them, `prompts`): F, "Make noise", dim
##     till it can rustle again; and E, "Jump out", or "Scare!" while someone's near enough to be
##     frightened. Asked for the same day: "give me option when inside the box make noise and F option".
##   - Out of it, E held at its side takes it in his jaws (player.gd `grip`), as the tablecloth, but
##     free and light (after play: "the box seems difficult to move around its should be free object
##     it feels heavy ... E needs to be along with direction keys for it to move around"): while E's
##     held, the move keys take him and it any way they point, at DRAG_SPEED, facing it, playing his
##     `drag` clip. Anything solid stops it. Letting go of E (or F) lets go, and it stays where it's
##     got to. Till then it went only straight back or ahead, at the cloth's 0.45 m/s, and E toggled.
##   - Its look follows (keeper_box.gd, since 27 Nov 2026, "Dragged, but alive"): this tells it the side
##     he has it by (`held_side`), his mouth (`held_mouth`, for his tugs) and which way E burst him out
##     (`burst`); it tips, jolts and sways its flaps from where this puts it.
##   - Since 29 Nov 2026 (the author: "update the scare from box task tht when the scare happens tht one person who is
##     scared needs to fall and then he should pick the box up and get it away somewhere else out of access"): E bursting
##     him out, the one who came to look (or the nearest, if nobody did) falls over (camp_person.gd `fall_from_fright`);
##     the others near take fright as ever. From then the box is theirs (`claimed`): not a hiding place, not his to drag.
##     Once he's up, the one who fell, if he's a man, takes it away (camp_person.gd STOW): lifts it, carries it in both
##     hands to the nearest standing tent's door, and puts it in there (`stowed`): gone for good. If she's the girl, or he's
##     interrupted and puts it down, a man at his routine comes for it once the camp's been calm CALM_FIRST (`carrier`).
##     While it's in their hands, this places it there, on the process tick (`_process`), from their hands as drawn.
## Game code: the rustle's noise, who comes to look, the frights, the task and where the box is.

const KeeperBox := preload("res://scripts/keeper_box.gd")
const Interactable := preload("res://scripts/interactable.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const Player := preload("res://scripts/player.gd")

## The rustle: how far it's heard (m; as his footfalls and landings are, campsite.gd HEAR_STEPS), and
## how soon F rustles it again (s).
const HEAR_RUSTLE := 6.0
const RUSTLE_AGAIN := 1.0
## Bursting out: who's near enough to be scared, from its middle (m); and how far from its middle he
## lands, at them (clear of the box, and of whoever's bent over it, camp_person.gd CHECK_NEAR).
const SCARE_REACH := 2.0
const BURST_OUT := 0.7
## Dragged: how fast he takes it about (m/s; he walks at 2, and drags the cloth at 0.45).
const DRAG_SPEED := 1.4
## Where he takes it in his jaws: how far out from its side and how high (m).
const GRIP_OUT := 0.04
const GRIP_UP := 0.24
## In his jaws (since 27 Nov 2026, after play: "there is a gap btw the box and raccon itself"): he stands
## this far (m) out from the middle of the side he has it by, so his snout's on its rim (player.gd steps
## him in), and it trails his mouth there, turning to keep that side to him, as a thing dragged by one
## edge does.
const HOLD_AT := 0.41
## Dragged, what stops it: anything solid on these layers in the way (the ground's left out by
## testing from GROUND_GAP up).
const BLOCK_MASK := 1
const GROUND_GAP := 0.04
## Taken away (since 29 Nov 2026): how far from its middle the one lifting it stands, on one of its long sides (as the
## keeper stands from a log on the woodpile, animate_lowpoly_man.py LOG_AHEAD); in his hands, how far above them its
## bottom is, and how far out from them, toward the way he faces (so its near side is just clear of his front: the
## low-poly man's palms are 0.13 m out from his belly, measured on 29 Nov 2026), or for the camper, whose hands are
## under its middle, none; and the camper's hold, the middle of his palms on his chest bone (camp_finale.gd CAKE_HELD).
const LIFT_AHEAD := 0.55
const HOLD_UP := 0.015
const HOLD_OUT := 0.12
const CAMPER_HOLD := Vector3(0.0003, -0.0143, 0.3398)
## Put down in a hurry: this far ahead of them. At the tent: they stand this far out from its middle at its door (as
## the camper at his, camp_finale.gd DOOR_AT), and it goes in this far out from it.
const PUT_AHEAD := 0.55
const DOOR_OUT := 1.5
const DOOR_IN := 0.4
## A man at his routine comes for it once nobody's taken fright for this long (s).
const CALM_FIRST := 4.0

## Set before it's added (campsite.gd): the camp and the box.
var camp
var box: KeeperBox
## How many he's scared out of the box so far, and how many rustles (for the tests).
var scared := 0
var rustles := 0
## Since 29 Nov 2026: theirs since the scare felled one of them (`claimed`; who fell: `felled`); put away in a tent
## (`stowed`); and who's taking it away, or will once he's up (`carrier`).
var claimed := false
var stowed := false
var felled: CampPerson
var carrier: CampPerson

var _player: Player
var _grab: Interactable
var _rustled_at := -INF
## Gripped: the way out from the side he took (level, in the camp's space), that side in its own space
## (±X or ±Z), and where he was last tick, the box's place good for it.
var _axis := Vector3.ZERO
var _side := Vector3.ZERO
var _him_was := Vector3.ZERO
var _shape: BoxShape3D
## In their hands: whose, their skeleton, where it was from their hands as they took hold (it comes up from there into
## their hold over _lift_for), whether it's turned round in their hands (kept the way it lay), the long side they lift
## it from (1 or -1 along its own Z; 0 not picked yet), and the tent it's going to.
var _held_by: CampPerson
var _sk: Skeleton3D
var _grip_from := Transform3D()
var _lift_for := 0.0
var _lift_t := 0.0
var _flip := false
var _lift_side := 0.0
var _tent: Node3D
var _solid := false


func _ready() -> void:
	# After he's moved each tick, so the box goes where he's got to.
	process_physics_priority = 10
	# In their hands, after their clip has posed them this frame (since 29 Nov 2026).
	process_priority = 100
	_shape = BoxShape3D.new()
	_shape.size = Vector3(KeeperBox.SIZE.x, KeeperBox.SIZE.y - GROUND_GAP * 2.0, KeeperBox.SIZE.z)
	_grab = Interactable.new()
	_grab.camp = camp
	_grab.prompt_height = 0.35
	_grab.enabled = func() -> bool: return _open() and _player != null and _player.gripping == null
	_grab.finished.connect(_take)
	add_child(_grab)


## True while he's in it.
func inside() -> bool:
	return _player != null and _player.hiding_in == box.hide_spot


## While he's in it, the keys to show over it (camp_input.gd), top first: each {key, text, ready}.
## Out of it, none.
func prompts() -> Array:
	if not inside():
		return []
	return [{"key": "F", "text": "Make noise", "ready": camp.clock >= _rustled_at + RUSTLE_AGAIN},
		{"key": "E", "text": "Scare!" if _scare_near() else "Jump out", "ready": true}]


## True if someone near enough to be scared (SCARE_REACH) would be frightened now.
func _scare_near() -> bool:
	for person: CampPerson in camp.people:
		if _flat(person.global_position - box.global_position).length() <= SCARE_REACH and person.scareable():
			return true
	return false


## True while he has it in his jaws.
func gripped() -> bool:
	return _player != null and _player.gripping == self


## For player.gd `grip`: dragged free, any way, at DRAG_SPEED; the way out from the side he took (for
## a straight pull, unused); and what he faces.
func drag_free() -> bool:
	return true


func drag_speed() -> float:
	return DRAG_SPEED


func pull_axis() -> Vector3:
	return _axis


func face_point() -> Vector3:
	return box.global_position


## For player.gd `grip`: where he holds it from, out from the middle of the side he has it by (HOLD_AT).
func grip_stand() -> Vector3:
	var out: Vector3 = _flat(box.global_basis * _side).normalized()
	return box.global_position + out * (_half(_side) + HOLD_AT)


## player.gd `let_go`: it stays where it's got to (and drops back flat, keeper_box.gd).
func released(_by) -> void:
	box.held_side = Vector3.ZERO
	box.held_mouth = null


## Where he takes it in his jaws, on its side toward `from` (for the tests too).
func grip_point(from: Vector3) -> Vector3:
	var side := _side_toward(from)
	var half := Vector3(KeeperBox.SIZE.x, 0.0, KeeperBox.SIZE.z) * 0.5
	var out := absf(side.x) * half.x + absf(side.z) * half.z + GRIP_OUT
	return box.global_position + box.global_basis * (side * out) + Vector3.UP * GRIP_UP


## Once the camp's tasks are revealed, and not while he's in it; since 29 Nov 2026, not once it's theirs.
func _open() -> bool:
	return camp.tasks != null and camp.tasks.revealed and box.visible and not claimed \
		and (_player == null or _player.hiding_in != box.hide_spot)


func _physics_process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		return
	# A hiding place once the tasks are out, but not while he's dragging it, nor once it's theirs.
	var hideable: bool = camp.tasks != null and camp.tasks.revealed and box.visible and not gripped() and not claimed
	if box.hide_spot.monitoring != hideable:
		box.hide_spot.set_deferred("monitoring", hideable)
	if claimed and not stowed:
		_find_carrier()
	# Theirs and lying on the ground, it's solid to him: he can't walk into it (since 29 Nov 2026).
	var solid := claimed and not stowed and not carried()
	if solid != _solid:
		_solid = solid
		box.solid_to_him(solid, Player.PROP_LAYER)
	# Held only while E is.
	if gripped() and not Input.is_action_pressed("grab"):
		_player.let_go()
	if gripped():
		_drag()
	_grab.global_position = grip_point(_player.global_position)


func _unhandled_input(event: InputEvent) -> void:
	if _player == null or _player.hiding_in != box.hide_spot or _player.input_locked or event.is_echo():
		return
	if event.is_action_pressed("jump"):
		_rustle()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("grab"):
		_burst()
		get_viewport().set_input_as_handled()


## F in the box: it shakes, it's heard, and the nearest who hears it and isn't busy comes to look.
func _rustle() -> void:
	if camp.clock < _rustled_at + RUSTLE_AGAIN:
		return
	_rustled_at = camp.clock
	rustles += 1
	box.rustle()
	var at: Vector3 = box.global_position
	# Since 10 Dec 2026 a lead for the occupancy map, which sends nobody to it: the one who comes is this rule's
	# (camp_person.gd `check`, camp_leads.gd `claim`), and the others who heard it look from where they stand.
	camp.noise(at, HEAR_RUSTLE, 0.0, true, true, false)
	var near: Array = []
	for person: CampPerson in camp.people:
		if _flat(person.global_position - at).length() <= HEAR_RUSTLE:
			near.append(person)
	near.sort_custom(func(a, b) -> bool: return _flat(a.global_position - at).length() < _flat(b.global_position - at).length())
	for person: CampPerson in near:
		if person.check(at):
			return


## E in the box: out with a hop at the nearest camper near enough, and a fright for each of them.
func _burst() -> void:
	var at: Vector3 = box.global_position
	var near: Array = []
	for person: CampPerson in camp.people:
		if _flat(person.global_position - at).length() <= SCARE_REACH:
			near.append(person)
	near.sort_custom(func(a, b) -> bool: return _flat(a.global_position - at).length() < _flat(b.global_position - at).length())
	var way := Vector3.ZERO
	if not near.is_empty():
		way = _flat(near[0].global_position - at)
	if way.length() < 0.05:
		var camera := get_viewport().get_camera_3d()
		way = _flat(camera.global_position - at) if camera else box.global_basis.z
	_player.hop_out(way.normalized(), BURST_OUT)
	box.burst(way.normalized())
	# Since 29 Nov 2026 one of them falls over: whoever came to look, or the nearest. A man of them takes it away once
	# he's up (`carrier`).
	var faller: CampPerson = null
	for person: CampPerson in near:
		if person.checking() and person.scareable():
			faller = person
			break
	if faller == null:
		for person: CampPerson in near:
			if person.scareable():
				faller = person
				break
	var frightened := 0
	if faller and faller.fall_from_fright(at, self):
		frightened += 1
		claimed = true
		felled = faller
		if faller.role != "girl":
			carrier = faller
	for person: CampPerson in near:
		if person != faller and person.scare():
			frightened += 1
	if frightened > 0:
		scared += frightened
		if camp.tasks:
			camp.tasks.done("scare")


## E at its side: in his jaws, to be dragged about while E's held.
func _take() -> void:
	_grab.reset()
	if _player == null:
		return
	var side := _side_toward(_player.global_position)
	_side = side
	_axis = box.global_basis * side
	_axis = _flat(_axis).normalized()
	_him_was = _player.global_position
	_player.grip(self)
	# For its look (keeper_box.gd): the side he has it by (its flap's pushed down there), and his mouth,
	# whose tugs tip it toward him.
	box.held_side = side
	box.held_mouth = _player.model.get("mouth") if _player.model else null


## Gripped, each tick, once he's stepped in to it: the box trailing his mouth, the side he has it by to
## him, if nothing solid's in the way; if it is, he's held where he was.
func _drag() -> void:
	if not _player.grip_ready:
		_him_was = _player.global_position
		return
	var from: Transform3D = box.global_transform
	# Where his mouth holds it: HOLD_AT ahead of him.
	var ahead := _flat(-_player.global_basis.z).normalized()
	var mouth := _flat(_player.global_position) + ahead * HOLD_AT
	# It hangs back from there the way it already lies, its side turned to him.
	var back := _flat(from.origin) - mouth
	back = back.normalized() if back.length() > 0.001 else -ahead
	var want := Vector3(mouth.x, from.origin.y, mouth.z) + back * _half(_side)
	var turn := atan2(-back.x, -back.z) - atan2(_side.x, _side.z)
	var to := Transform3D(Basis(Vector3.UP, turn), want)
	if to.origin.distance_to(from.origin) < 0.0005 and absf(angle_difference(turn, box.global_rotation.y)) < 0.0005:
		_him_was = _player.global_position
		return
	var already := _in_the_way(from)
	for rid: RID in _in_the_way(to):
		if rid not in already:
			_player.global_position = Vector3(_him_was.x, _player.global_position.y, _him_was.z)
			_player.velocity = Vector3.ZERO
			return
	box.global_transform = to
	_axis = _flat(box.global_basis * _side).normalized()
	_him_was = _player.global_position


# --- Taken away (since 29 Nov 2026; camp_person.gd STOW) ----------------------------------------------------------

## Its middle on the ground, which they face lifting it.
func middle() -> Vector3:
	return box.global_position


## Where the one taking it away stands to lift it: LIFT_AHEAD out from its middle on one of its long sides (its own
## ±Z), the one nearer `from` unless that's blocked; kept once picked.
func lift_spot(from: Vector3) -> Vector3:
	var z := _flat(box.global_basis.z).normalized()
	if _lift_side == 0.0:
		var near := 1.0 if (from - box.global_position).dot(z) >= 0.0 else -1.0
		_lift_side = near if _room_at(box.global_position + z * near * LIFT_AHEAD) else -near
	return box.global_position + z * _lift_side * LIFT_AHEAD


## True if someone could stand at `at`: nothing solid there but the people and him.
func _room_at(at: Vector3) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.26
	query.shape = ball
	query.transform = Transform3D(Basis(), at + Vector3.UP * 0.7)
	query.collision_mask = BLOCK_MASK
	var skip: Array[RID] = []
	for person: CampPerson in camp.people:
		skip.append(person.get_rid())
	if _player:
		skip.append(_player.get_rid())
	query.exclude = skip
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


## True while it's in `person`'s hands.
func held_by(person: CampPerson) -> bool:
	return _held_by == person


## True while it's in anyone's hands.
func carried() -> bool:
	return _held_by != null


## Into `person`'s hands, from where it lies: it comes up into their hold over `lift_for` (s; 0, at once).
func take_up(person: CampPerson, lift_for: float) -> void:
	var skeletons := person.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	_held_by = person
	_sk = skeletons[0]
	_lift_side = 0.0
	_tent = _nearest_tent()
	_flip = _flat(box.global_basis.z).dot(_flat(person.global_basis.z)) < 0.0
	_grip_from = _hands(person).affine_inverse() * box.global_transform
	_lift_for = lift_for
	_lift_t = 0.0
	box.held_side = Vector3.ZERO
	box.held_mouth = null
	box.reparent(_sk, true)
	box.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	_place()
	box.reset_physics_interpolation()


## Where they stand at the tent's door, and where in it it goes (which they face, bent in).
func door_stand() -> Vector3:
	return _door(DOOR_OUT)


func door_in() -> Vector3:
	return _door(DOOR_IN)


## Interrupted taking it away (camp_person.gd `_to_state`): out of `person`'s hands, it's put down PUT_AHEAD in front of
## them, turned as it was, and left for a man to come back for.
func let_go_of(person: CampPerson) -> void:
	if carrier == person:
		carrier = null
	if _held_by != person:
		return
	_held_by = null
	_lift_side = 0.0
	var ahead := _flat(person.global_basis.z).normalized()
	var yaw: float = box.global_rotation.y
	box.reparent(camp, true)
	box.put_down(person.global_position + ahead * PUT_AHEAD, yaw)


## Bent in at the tent's door: it's put away in there, out of sight and out of his reach for good.
func stow_away(person: CampPerson) -> void:
	_held_by = null
	if carrier == person:
		carrier = null
	stowed = true
	var yaw: float = _tent.global_rotation.y if _tent else box.global_rotation.y
	box.reparent(camp, true)
	box.put_down(door_in(), yaw)
	box.visible = false


## Its claim kept: nobody's taking it, or the one who was is doing something else now; once the camp's been calm a
## while, the nearest man at his routine comes for it.
func _find_carrier() -> void:
	if carrier and carrier.state not in [CampPerson.State.FALLEN, CampPerson.State.RISE, CampPerson.State.STOW]:
		carrier = null
	if carrier or camp.clock - camp.frightened < CALM_FIRST:
		return
	var best: CampPerson = null
	for person: CampPerson in camp.people:
		if person.role == "girl" or person.state != CampPerson.State.WORK:
			continue
		if best == null or _flat(person.global_position - box.global_position).length() \
				< _flat(best.global_position - box.global_position).length():
			best = person
	if best:
		best.stow(self)


func _process(delta: float) -> void:
	if _held_by == null:
		return
	if not is_instance_valid(_held_by) or not is_instance_valid(_sk):
		_held_by = null
		return
	_lift_t += delta
	_place()


## In their hands: its bottom on their palms, out from them toward the way they face (HOLD_UP, HOLD_OUT), turned with
## them; coming up from where it lay into that while they lift it. Set in their skeleton's space, so it's drawn with
## their hands whatever the frame rate (they're drawn between physics ticks), as the keeper's log is (camp_person.gd).
func _place() -> void:
	var hands := _hands(_held_by)
	var out := 0.0 if _held_by == camp.camper else HOLD_OUT
	var hold := hands * Transform3D(Basis(Vector3.UP, PI if _flip else 0.0), Vector3(0.0, HOLD_UP, out))
	var want := hold
	if _lift_t < _lift_for:
		want = (hands * _grip_from).interpolate_with(hold, smoothstep(0.0, 1.0, _lift_t / _lift_for))
	box.transform = _sk.global_transform.affine_inverse() * want


## Their hands, in the camp's space: the middle of their two palms (camp_person.gd LOG_PALMS), or the camper's cake
## hold (CAMPER_HOLD: his palms aren't the low-poly man's), turned the way they face.
func _hands(person: CampPerson) -> Transform3D:
	var at := Vector3.ZERO
	if person == camp.camper:
		at = _sk.global_transform * (_sk.get_bone_global_pose(_sk.find_bone("schiena")) * CAMPER_HOLD)
	else:
		for bone: String in ["mano_L", "mano_R"]:
			var palm: Vector3 = CampPerson.LOG_PALMS[bone][0]
			at += _sk.global_transform * (_sk.get_bone_global_pose(_sk.find_bone(bone)) * palm) * 0.5
	return Transform3D(Basis(Vector3.UP, person.global_rotation.y), at)


## The nearest of the two tents still standing to it (campsite.gd `tent_pegs`, `other_tent_pegs`); the nearest of
## them if neither stands.
func _nearest_tent() -> Node3D:
	var best: Node3D = null
	var best_up := false
	for tent_task in [camp.get("tent_pegs"), camp.get("other_tent_pegs")]:
		if tent_task == null:
			continue
		var tent: Node3D = tent_task.tent
		var up: bool = not tent_task.down
		var nearer := best == null or _flat(tent.global_position - box.global_position).length() \
			< _flat(best.global_position - box.global_position).length()
		if best == null or up and not best_up or up == best_up and nearer:
			best = tent
			best_up = up
	return best


## `out` metres out from the tent's middle, through its door (its +Z), on the ground.
func _door(out: float) -> Vector3:
	if _tent == null:
		_tent = _nearest_tent()
	if _tent == null:
		return box.global_position
	var front := _flat(_tent.global_basis.z).normalized()
	return _flat(_tent.global_position) + front * out


## How far its side `side` (±X or ±Z, in its own space) is from its middle (m).
func _half(side: Vector3) -> float:
	return absf(side.x) * KeeperBox.SIZE.x * 0.5 + absf(side.z) * KeeperBox.SIZE.z * 0.5


## What solid there is where the box would be at `at`, as RIDs (not him, not the ground).
func _in_the_way(at: Transform3D) -> Array[RID]:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _shape
	query.transform = Transform3D(at.basis, at.origin + Vector3.UP * (GROUND_GAP + _shape.size.y * 0.5))
	query.collision_mask = BLOCK_MASK
	query.exclude = [_player.get_rid()]
	var found: Array[RID] = []
	for hit: Dictionary in get_world_3d().direct_space_state.intersect_shape(query, 8):
		found.append(hit.rid)
	return found


## Its side toward `from`, outward, in its own space (±X or ±Z): the one a line from its middle to
## `from` crosses.
func _side_toward(from: Vector3) -> Vector3:
	var to: Vector3 = box.global_basis.inverse() * (from - box.global_position)
	var across := absf(to.x) / (KeeperBox.SIZE.x * 0.5)
	var along := absf(to.z) / (KeeperBox.SIZE.z * 0.5)
	if across >= along:
		return Vector3(1.0 if to.x >= 0.0 else -1.0, 0.0, 0.0)
	return Vector3(0.0, 0.0, 1.0 if to.z >= 0.0 else -1.0)


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)

extends CharacterBody3D
## One of the town's people (Level 2's decision 3: "A script of their own, on the camp's cone and hearing. camp_person.gd
## stays the camp's"). Since 17 Dec 2026 (CHANGE-BRIEF.md, "what phase 3 of the city builds, its first piece, the cook
## and the dumpster"); the cook (cook.gd) is the first of them. What each does at their job is their own (`_job()`); what
## they all do, whatever their job:
##   - **Sees** with the camp's cone (vision_cone.gd): `sight` (SIGHT), times SNEAK_SIGHT while he sneaks, SIGHT_ANGLE wide; never
##     him hidden. Seeing him, they tell the town (town_folk.gd `saw`) and are after him (CHASE), from wherever they are
##     at their job, unless their job says not now (`can_react()`).
##   - **After him** at `chase_speed`: caught within REACH (not hidden, not in the air), he's shooed (player.gd
##     `startle`), dropping what he holds, never the beanie (Level 2's rules: "No losing: caught, he's shooed and drops
##     what he has, never the beanie, and they take it back"). What he dropped is theirs (meta "town_loot"): since
##     19 Dec 2026 they go straight to it, their eyes on it, with no stamp, stand where their hand lands on it and pick
##     it up (TAKE, their rig's `pick_up`), the thing easing up into their hand. Otherwise they stamp at him (STAMP,
##     SHOO_TIME, in `shoo`) and go back to their job. Not seen for LOSE, or further than GIVE_UP from where they set
##     off, they stamp after him and go back.
##   - **Hearing** a noise (town_folk.gd `noise`), they turn to it and look about from where they stand for LOOK_FOR
##     (LOOK, `look_about`), then back to their job. Never sent to it: the town has no occupancy map (decision 8).
##   - **Inside** (`inside`): out of sight and solid to nothing, seeing and hearing nothing.
##   - **A "!" over them** (since 18 Dec 2026, camp_input.gd, as over the campers): while they're after him, or as their
##     job has it (`alert_mark()`). They're in the group "town_people" for it.
## Each moving thing has one writer: this places them; their AnimationPlayer is played only here (`_play`).

const Player := preload("res://scripts/player.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")

enum State { JOB, LOOK, CHASE, STAMP, TAKE }

const SIGHT := 3.5
const SIGHT_ANGLE := 110.0
const SNEAK_SIGHT := 0.55
const EYES := Vector3(0, 1.55, 0.12)
const REACH := 1.0
const SHOO_TIME := 1.1
const LOSE := 2.5
const GIVE_UP := 8.0
const LOOK_FOR := 2.0
const TURN := 6.0
## How they walk: turning, starting and stopping (as camp_person.gd's GO_*), and how near is there.
const GO_TURN := 10.0
const GO_UP := 0.15
const GO_DOWN := 0.2
const ARRIVE := 0.12
## Taking back what he dropped, with a rig that has no `pick_clip`: how near they stand to it, and when in their `bend`
## it's in their hand (s), as before 19 Dec 2026.
const TAKE_NEAR := 0.55
const TAKE_GRIP := 0.55
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "the town's people pick up what he drops"): how long the thing takes to come up
## from where it lay into their grip (s); how near the spot they pick it up from they walk the last steps straight to
## it, turning to face it (m); and the most those last steps take before they pick it up from where they are (s).
const HAND_EASE := 0.15
const STEP_NEAR := 0.6
const STEP_MOST := 1.0
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale, the catcher's arrival, the marshmallow trap, and home to his
## tree"): set by dog_van.gd while the catcher's arrival holds the keys. Seeing him then starts no chase.
static var on_hold := false

## Set before it's added.
var folk: Node
var player: Player
## Their rig's path; their walking and running speeds (m/s), their clips' own, and how fast they chase.
var rig := ""
## How far they see at their routine (SIGHT; since 18 Dec 2026 the customer's changes with what she's doing).
var sight := SIGHT
## The town's light (town_light.gd), found once it's there. Since 19 Dec 2026.
var _light: Node
var walk_natural := 1.10
var run_natural := 3.56
var chase_speed := 3.1
## Where in their right hand (mano_L's space) they hold things.
var hand_grip := Vector3(0.0204, 0.1065, 0.0347)
## Picking up what he dropped (since 19 Dec 2026): their rig's clip for it, when in it their hand's on the thing (s),
## and where their hand is then from where they stand, facing the way they set off to it (their own space, m). The
## low-poly man's `pick_up` (animate_lowpoly_man.py PICK, his right hand, frame 15 at 25 fps); others set their own.
## A rig without the clip bends to it (`bend`) from TAKE_NEAR, as before.
var pick_clip := "pick_up"
var pick_grip := 0.6
var pick_reach := Vector3(-0.16, 0.0, 0.40)

var state := State.JOB
var model: Node3D
var anim: AnimationPlayer
var eyes: VisionCone
## Out of sight inside a building, solid to nothing.
var inside := false
## What's in their hand, placed by them.
var carrying: Node3D
## Where they set off after him, where they last heard something, and what they're taking back.
var chased_from := Vector3.ZERO
var heard_at := Vector3.ZERO
var take_item: Node3D
## How many times they've caught him (for the tests).
var catches := 0

var _t := 0.0
var _shape: CollisionShape3D
var _hand: BoneAttachment3D
var _path := PackedVector3Array()
var _path_i := 0
var _path_to := Vector3(INF, INF, INF)
var _path_age := 0.0
var _speed_now := 0.0
var _taken := false
## Which way they face, picking it up (set as they set off to it), how long their last steps have taken, and the
## thing's way up into their hand: from where it lay, in their hand's space, and how far along (-1 when it's not).
var _take_yaw := 0.0
var _near_t := 0.0
var _ease_from := Transform3D()
var _ease_t := -1.0


func _ready() -> void:
	add_to_group("town_people")
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	collision_mask = 1 | ChaseLane.BARRIER_LAYER | ChaseLane.GAP_LAYER
	if rig != "":
		model = (load(rig) as PackedScene).instantiate()
		add_child(model)
		var players := model.find_children("*", "AnimationPlayer", true, false)
		anim = null if players.is_empty() else players[0]
	_shape = CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.28
	capsule.height = 1.6
	_shape.shape = capsule
	_shape.position = Vector3(0, 0.8, 0)
	add_child(_shape)
	eyes = VisionCone.new()
	eyes.reach = SIGHT
	eyes.angle = SIGHT_ANGLE
	eyes.position = EYES
	# The cone looks along its -Z; they face +Z.
	eyes.rotation.y = PI
	eyes.ignore.append(get_rid())
	add_child(eyes)


## How much further they see him where he stands: the town's light (town_light.gd `sight_scale()`), or 1.
func _lit() -> float:
	if _light == null or not is_instance_valid(_light):
		_light = get_tree().get_first_node_in_group("town_light")
	return _light.sight_scale() if _light else 1.0


func _physics_process(delta: float) -> void:
	_t += delta
	velocity = Vector3.ZERO
	eyes.blind = inside
	eyes.show_on_ground(not inside)
	# Since 19 Dec 2026, half as far again with him standing in the town's light (town_light.gd).
	eyes.reach = sight * (SNEAK_SIGHT if player and player.sneaking else 1.0) * _lit()
	if player and eyes.seeing and not inside:
		folk.saw(eyes.seen_at)
		if state in [State.JOB, State.LOOK] and can_react() and not on_hold:
			_after_him()
	match state:
		State.JOB:
			_job(delta)
		State.LOOK:
			_play("look_about")
			_face(heard_at, delta)
			if _t >= LOOK_FOR:
				_to(State.JOB)
		State.CHASE:
			_chase(delta)
		State.STAMP:
			_play("shoo")
			_face(player.global_position, delta)
			if _t >= SHOO_TIME:
				_to(State.TAKE if take_item and is_instance_valid(take_item) else State.JOB)
		State.TAKE:
			_take(delta)
	_place_carried(delta)
	if not inside:
		move_and_slide()
		global_position.y = 0.0


## What they do at their job, each their own (cook.gd).
func _job(_delta: float) -> void:
	pass


## True if seeing him or hearing something takes them off their job now (cook.gd: not while he's inside, nor halfway
## through a toss).
func can_react() -> bool:
	return not inside


## True while a "!" shows over them (camp_input.gd draws it; presentation): after him, as the campers show it chasing.
func alert_mark() -> bool:
	return state == State.CHASE and not inside


## They've taken back `item` (cook.gd puts it where it goes). Till then it's in their hand.
func took_back(_item: Node3D) -> void:
	pass


## A noise they hear at `at` (town_folk.gd `noise`): they turn to it and look about where they stand.
func hear(at: Vector3, _sharp := false) -> void:
	if inside or state != State.JOB or not can_react():
		return
	heard_at = at
	_to(State.LOOK)


## Off their job after him, from where they are (and, as the cook when he finds him in the dumpster, without seeing him
## first).
func _after_him() -> void:
	chased_from = global_position
	_to(State.CHASE)


func _chase(delta: float) -> void:
	var him := player.global_position
	if _flat(him - global_position).length() < REACH and not player.is_hopping() and not player.resting \
			and not VisionCone.hidden(player):
		var item: Node3D = player.held
		if item and player.keeps_held():
			item = null
		catches += 1
		player.startle(global_position)
		take_item = item if item and item.has_meta("town_loot") else null
		# Since 19 Dec 2026, what he dropped first: straight to it, with no stamp at him.
		_to(State.TAKE if take_item else State.STAMP)
		return
	if not folk.seen_within(LOSE) or _flat(him - chased_from).length() > GIVE_UP:
		take_item = null
		_to(State.STAMP)
		return
	var target: Vector3 = him if folk.seen_within(0.3) else folk.last_seen_at
	_go(target, chase_speed, delta, "run", chase_speed / run_natural, -1.0)


func _take(delta: float) -> void:
	if take_item == null or not is_instance_valid(take_item) or (player and player.held == take_item):
		take_item = null
		_ease_t = -1.0
		_to(State.JOB)
		return
	var picks := anim != null and anim.has_animation(pick_clip)
	var clip := pick_clip if picks else "bend"
	var grip := pick_grip if picks else TAKE_GRIP
	if not _taken:
		var at := take_item.global_position
		if picks:
			# Where to stand, facing the way they set off, for their hand to land on it.
			var spot := at - Basis(Vector3.UP, _take_yaw) * Vector3(pick_reach.x, 0.0, pick_reach.z)
			var off := _flat(spot - global_position)
			if off.length() > STEP_NEAR and _near_t <= 0.0:
				_t = 0.0
				_go(spot, walk_natural, delta, "walk", 1.0, 0.0)
				return
			if _near_t < STEP_MOST and (off.length() > 0.02 or absf(angle_difference(rotation.y, _take_yaw)) > 0.06):
				# The last steps straight there, turning to face it (or from where they are, if something's in the way).
				_t = 0.0
				_near_t += delta
				rotation.y = rotate_toward(rotation.y, _take_yaw, TURN * delta)
				var step := minf(walk_natural * 0.7, off.length() / delta)
				velocity = off.normalized() * step if off.length() > 0.005 else Vector3.ZERO
				_play("walk", maxf(step / walk_natural, 0.45))
				return
		elif _flat(at - global_position).length() > TAKE_NEAR:
			_t = 0.0
			_go(at, walk_natural, delta, "walk", 1.0, TAKE_NEAR)
			return
		if not picks:
			_face(at, delta)
	_play(clip, 1.0, 0.15)
	if not _taken and _t >= grip:
		_taken = true
		var lay := take_item.global_transform
		hold(take_item)
		if _hand and take_item.get_parent() == _hand:
			# Up from where it lay into their grip, not jumping there (`_place_carried`).
			_ease_from = _hand.global_transform.affine_inverse() * lay
			take_item.transform = _ease_from
			_ease_t = 0.0
	if _taken and _t >= _clip_length(clip, 1.0):
		var item := take_item
		take_item = null
		_taken = false
		_ease_t = -1.0
		_to(State.JOB)
		took_back(item)


## Puts `item` in their right hand, placed there from now on (a body is frozen and solid to nothing till they let go).
func hold(item: Node3D) -> void:
	if _hand == null and model:
		var skeletons := model.find_children("*", "Skeleton3D", true, false)
		if not skeletons.is_empty():
			_hand = BoneAttachment3D.new()
			_hand.bone_name = "mano_L"
			skeletons[0].add_child(_hand)
	if item is RigidBody3D:
		var body := item as RigidBody3D
		body.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		body.freeze = true
		body.collision_layer = 0
		body.collision_mask = 0
		for group in ["grabbable", "food"]:
			body.remove_from_group(group)
	if _hand:
		if item.get_parent():
			item.reparent(_hand, false)
		else:
			_hand.add_child(item)
		item.transform = Transform3D(Basis(), hand_grip)
	carrying = item


## A body in their hand (what they took back) placed there every tick, as player.gd `_carry()` places what's in his
## jaws: a frozen body left alone stays where it was last put, not following their hand (since 19 Dec 2026). Just
## taken, it comes up from where it lay into their grip over HAND_EASE. Things of their job's own (the cook's bags, his
## donut) they place themselves.
func _place_carried(delta: float) -> void:
	if not (carrying is RigidBody3D) or not is_instance_valid(carrying) or _hand == null \
			or carrying.get_parent() != _hand:
		_ease_t = -1.0
		return
	var grip := Transform3D(Basis(), hand_grip)
	if _ease_t >= 0.0:
		_ease_t += delta
		var k := smoothstep(0.0, 1.0, minf(_ease_t / HAND_EASE, 1.0))
		grip = _ease_from.interpolate_with(grip, k)
		if k >= 1.0:
			_ease_t = -1.0
	carrying.transform = grip


## Lets go of what's in their hand (whoever it goes to places it from now on).
func let_go() -> Node3D:
	var item := carrying
	carrying = null
	return item


## In or out of their building: out of sight and solid to nothing while in.
func set_inside(now: bool) -> void:
	inside = now
	visible = not now
	_shape.disabled = now
	if now:
		_speed_now = 0.0


func _to(to: State) -> void:
	state = to
	_t = 0.0
	_path_to = Vector3(INF, INF, INF)
	if to == State.TAKE:
		_taken = false
		_near_t = 0.0
		_ease_t = -1.0
		if take_item and is_instance_valid(take_item):
			var d := _flat(take_item.global_position - global_position)
			_take_yaw = atan2(d.x, d.z) if d.length() > 0.05 else rotation.y


## Walking (or running) toward `to` along the town's walkways, as camp_person.gd `_go`, slowing to stop within `arrive`
## (or not, below 0), playing `clip` at `rate` of its speed.
func _go(to: Vector3, speed: float, delta: float, clip: String, rate: float, arrive := ARRIVE) -> void:
	var left := _flat(to - global_position).length()
	if left < 0.05:
		return
	_path_age += delta
	if _flat(to - _path_to).length() > 0.3 or _path_age > 0.5:
		_path = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, to, true)
		_path_to = to
		_path_i = 0
		_path_age = 0.0
	while _path_i < _path.size() and _flat(_path[_path_i] - global_position).length() < 0.35:
		_path_i += 1
	var next: Vector3 = to if _path_i >= _path.size() else _path[_path_i]
	var d := _flat(next - global_position)
	if d.length() < 0.01:
		return
	var want := atan2(d.x, d.z)
	rotation.y = rotate_toward(rotation.y, want, GO_TURN * delta)
	var top := speed * clampf(1.0 - absf(angle_difference(rotation.y, want)) / 1.75, 0.0, 1.0)
	if arrive >= 0.0:
		top = minf(top, sqrt(0.16 * speed * speed + 2.0 * speed / GO_DOWN * maxf(left - arrive, 0.0)))
	_speed_now = move_toward(_speed_now, top, speed / (GO_UP if top > _speed_now else GO_DOWN) * delta)
	velocity = Vector3(sin(rotation.y), 0.0, cos(rotation.y)) * minf(_speed_now, left / delta)
	_play(clip, rate * maxf(_speed_now / speed, 0.45))


## True once they're within `near` of `at` (level).
func at(spot: Vector3, near := ARRIVE + 0.05) -> bool:
	return _flat(spot - global_position).length() <= near


func _face(point: Vector3, delta: float) -> void:
	var d := _flat(point - global_position)
	if d.length() > 0.05:
		rotation.y = rotate_toward(rotation.y, atan2(d.x, d.z), TURN * delta)


## True once they face `point` within `within` radians.
func facing(point: Vector3, within := 0.15) -> bool:
	var d := _flat(point - global_position)
	return d.length() < 0.05 or absf(angle_difference(rotation.y, atan2(d.x, d.z))) <= within


## Plays `clip` at `rate`, unless it's what they're playing already: a one-shot that's run out (`bend`, `toss`) holds
## its last pose till another clip is played, or `again`.
func _play(clip: String, rate := 1.0, blend := 0.25, again := false) -> void:
	if anim == null or not anim.has_animation(clip):
		return
	if again or anim.assigned_animation != clip:
		anim.play(clip, blend)
		if again:
			anim.seek(0.0, true)
	anim.speed_scale = rate


## How long `clip` takes at `rate`, or 1 s without it.
func _clip_length(clip: String, rate := 1.0) -> float:
	if anim == null or not anim.has_animation(clip):
		return 1.0
	return anim.get_animation(clip).length / maxf(rate, 0.01)


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)

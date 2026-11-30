extends Node3D
## The fire keeper's box (23 Nov 2026), the author: "the guy will carry the box, and in that he'll
## have ... a pot ... We will replace the bucket which we are using to douse ... the fire ... there
## are like three sticks ... and the pot will be inside the box which he'll bring ... he keeps the
## box a little far away, gets the pot, and then starts to fix the pot". Their picks: the pot comes
## at the tutorial's end (camp_tutorial.gd); a free CC0 model, the closed cube as it comes ("Use the
## closed cube").
##   - The model, since 27 Nov 2026 ("for the scare the camper the box needs to be like a real moveable
##     model where it doesnt feel like a box at at all"; from Claude Code's options, "A real cardboard
##     box" and "Dragged, but alive"): an open cardboard box built in Blender by
##     tools/blender/build_keeper_box.py (assets/props/keeper_box/), the size the old one was shown at
##     (SIZE). Card walls with a few dents, the cut tape down its ends, a label and "this way up" arrows
##     on its front, and four flaps, each on its own hinge. Till then it was Viktor Sano's CC0 closed
##     cube (assets/props/cardboard_box/), its top cut into two flaps here in code.
##   - `put_down`: on the ground, at AT (from the fire) near the camp's edge. It stands there from the
##     start, and the keeper takes the pot's stand out of it, piece by piece, at the tutorial's end. At first he
##     carried it in, and into the green tent and out on his rounds; after play ("everything beyond
##     hiding in the box looks wrong the animation of the guy carying it messed up"), nobody carries
##     it. The raccoon drags it about (camp_box.gd).
##   - A hiding spot like the bush (`hide_spot`, dive on), which camp_box.gd opens and closes. Its
##     solid shape is only there for the campers' walkways to be baked round it (`unsolid` after
##     that), so he can dive in.
##   - Its flaps (since 27 Nov 2026): empty, they stand open, each at its own angle (REST), loose on
##     their creases, swaying a little as it moves (FLAP_*). As he dives in they flop shut over him, the
##     short ones first; as he comes out they fly open and bounce. In his jaws, the flap on the side he
##     has it by is pushed down flat against the outside of its wall, out of his face, and stays down
##     once he lets go (GRIP_FLAP).
##   - Dragged (since 27 Nov 2026): each tug of his `drag` clip tips it toward him onto its near bottom
##     edge, and it drops flat again as he eases forward (TUG_*, read from his mouth's height); it leans a
##     little the way it's going (LEAN_*); it catches on the ground as it goes, a small jolt every
##     JOLT_EVERY of the way, and swings a little on its middle (YAW_*). Let go, it drops back flat with
##     a rock. E bursting him out kicks it back (`burst`). After play ("looks completely off when we try
##     to drag it anywhere"), all of it smaller, and the tip comes with his tugs, not with the speed.
##   - `rustle`: it shakes, as it does when he dives in, and its shut flaps rattle (F in it: camp_box.gd).
##   - With him in it, on the ground, once the flaps are shut, the long flap on the far side from the
##     camera opens a crack and his eyes peek out from under it, blinking, out of the dark inside (after
##     play: "the eyes look off when he is in it", then "maybe the upper flap peaking from there not
##     from the botttom ... we are basicially inside the box").
## Presentation and a hiding place: it writes nothing in the game. Its leaning, jolts and flaps are
## worked out on the physics tick, from where camp_box.gd has put it, so they're the same at every
## frame rate, and drawn between ticks by the physics interpolation.

const HideSpot := preload("res://scripts/hide_spot.gd")
const MODEL := "res://assets/props/keeper_box/keeper_box.glb"
## Where it's put down, from the fire (x, z), and which way it's turned (degrees). Near the camp's edge,
## 8.5 m south-east of its middle, behind the green tent from the fire, where the trees begin 2.5 m on
## (forest.gd CAMP_RADIUS): out of the camp's middle (23 Nov 2026, after play: "the box needs to be kept
## away from the campsite its literally in the middle", then "somewhere near the edge of the camp").
## It was 1.9, 3.0, between the fire and the green tent.
const AT := Vector2(6.5, 8.3)
const TURN := 20.0
## Its size (m), outside its walls: the old model's Box1 at the three-quarters it was shown at (after
## play: "reduce its size"), which the new one is built to (build_keeper_box.py L, H, D).
const SIZE := Vector3(0.56, 0.354, 0.44)
## The card's thickness (build_keeper_box.py THICK).
const CARD := 0.008
## As a hiding spot: how far round it he dives in (m, just over its own size, so it's walking into it
## that dives him in).
const HIDE := SIZE + Vector3(0.05, 0.03, 0.07)

## Its flaps, by their names in the model: how far open each stands, empty (degrees from shut, on its
## hinge: 90 is straight up, 180 lying flat outward, 270 hanging straight down outside). Each its own,
## as a used box's are.
const REST := {"Flap_YN": 126.0, "Flap_YP": 108.0, "Flap_XN": 98.0, "Flap_XP": 116.0}
## The flap on the side he has it by, in his jaws: pushed down flat against the outside of its wall, out
## of his face, his teeth on the rim (after play, 27 Nov 2026: "looks completely off when we try to drag
## it anywhere"; stood up, it was where his head is). Creased, it stays down once he lets go, till the
## flaps flop shut over him. How far down it goes before the wall stops it (degrees).
const GRIP_FLAP := 264.0
const FOLD_MOST := 268.0
## How a flap swings on its crease: how often it bounces (Hz), how soon it stops (a share of what would
## stop it dead), how far out it can swing before its crease stops it (degrees, and how much it bounces
## back off that), how much it bounces off shut, and how hard the box's own
## moves swing it (a light flap's 3 / 2l from its hinge, l its depth, damped down), the shove smoothed
## over SHOVE_EASE (s) so a single tick's step doesn't fling it.
const FLAP_HZ := 2.6
const FLAP_DAMP := 0.3
const FLAP_MOST := 165.0
const FLAP_STOP := 0.3
const FLAP_BOUNCE := 0.25
const FLAP_SWAY := 2.5
const SHOVE_EASE := 0.08
## As he dives in, the long flaps shut this long after the short ones (s), over them. As he comes out
## they're flung open this fast (rad/s, each a little different). F in it: each shut flap is kicked up
## this fast (rad/s).
const CLOSE_AFTER := 0.12
const FLING := Vector2(5.0, 7.5)
const RATTLE := Vector2(4.0, 8.0)
## In his jaws, each tug of his `drag` clip tips it toward him onto its near bottom edge, TUG_TIP degrees
## at the top of a heave and flat again as he eases forward: read from how high his mouth is over the
## ground, from TUG_FROM (his head down, easing forward) to TUG_TO (heaved back to the rim). The clip's
## mouth goes from 0.234 to 0.355 m, measured 27 Nov 2026.
const TUG_TIP := 3.5
const TUG_FROM := 0.25
const TUG_TO := 0.35
## Dragged, it leans a little the way it's going: degrees for each m/s; at most, all told; and how it
## rocks back (Hz, and how soon it stops). Till 27 Nov 2026's play it leaned 4.5° for each m/s, 13° at
## most, and 3° toward him just held, so it rode along on one edge, its far side 6–8 cm off the ground.
const LEAN_PER_SPEED := 1.2
const LEAN_MOST := 5.0
const LEAN_HZ := 3.2
const LEAN_DAMP := 0.3
## Dragged, it catches on the ground every JOLT_EVERY of the way (m, a new length each time): it tips on
## a little (rad/s) and swings on its middle a little either way (rad/s), which springs back (YAW_*).
const JOLT_EVERY := Vector2(0.12, 0.28)
const JOLT_TIP := 0.5
const JOLT_TURN := Vector2(0.3, 0.6)
const YAW_HZ := 3.0
const YAW_DAMP := 0.35
const YAW_MOST := 3.0
## Faster than this (m/s), it's being dragged along, not just held.
const MOVING := 0.15
## E bursting him out kicks it back from the way he goes (rad/s).
const BURST_KICK := 2.4
## With him in it: how far the far flap opens (degrees, on its hinge at the box's far top edge), how long
## it takes to open or shut (s), and how long after he's in it starts (s), once the flaps have flopped shut.
const FLAP_OPEN := 18.0
const OPEN_TIME := 0.3
const PEEK_AFTER := 0.35
## His eyes under it: how far back from the middle of the top (m, toward the hinge), how high their
## middles are over the top, and how big against the bush's (hide_spot.gd), to fit under the flap.
## They show once it's this far open (0–1).
const EYES_IN := 0.04
const EYES_UP := 0.022
const EYES_SCALE := 0.65
const EYES_FROM := 0.6
## The dark inside, seen under the open flap while he's in it: just under the walls' top, just in from
## their insides.
const INSIDE_DARK := Color(0.02, 0.02, 0.025)
const INSIDE_DOWN := 0.003

## The hiding spot in it (hide_spot.gd), shut till camp_box.gd opens it.
var hide_spot: HideSpot
## Set by camp_box.gd: the side he has it by in his jaws, out from its middle in its own space (±X or
## ±Z), or zero while nobody has it.
var held_side := Vector3.ZERO
## Set by camp_box.gd while he has it in his jaws: his mouth (raccoon_model.gd `mouth`), whose height
## gives each tug (TUG_*). Read, never written.
var held_mouth: Node3D

var _body: StaticBody3D
## What leans (and swings on its middle), and in it what shakes as he dives in (hide_spot.gd `leaves`).
var _tilt: Node3D
var _holder: Node3D
var _walls: MeshInstance3D
var _inside: MeshInstance3D
## Its flaps by name: each {node, hinge, side (out from the middle, level), axis (opening turns about
## it), angle, speed (rad, rad/s), rest (rad), shove (how its hinge is being shoved, smoothed, m/s²),
## folded (pushed down outside by his jaws, GRIP_FLAP)}.
var _flaps := {}
## How far the far flap is open for his eyes (0–1), and which flap that is: the long one hinged at the
## box's +Z top edge (1) or its −Z one (−1), the one away from the camera; chosen while it's shut.
var _open := 0.0
var _side := 1.0
## How long he's been in it (s), or -1 while he isn't.
var _in_for := -1.0
var _was_in := false
## Its lean (in its own space, level: the way its top goes, its length the angle, rad) and how fast it
## changes; its swing on its middle (rad) and how fast.
var _lean := Vector2.ZERO
var _lean_v := Vector2.ZERO
var _yaw := 0.0
var _yaw_v := 0.0
## Where it was the last two ticks (for its speed, and each hinge's for how it's shoved), and how many
## ticks since it was put down (none of that counts till there are two).
var _last := Vector3.ZERO
var _hinges := {}
var _settled := 0
var _to_jolt := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	# After camp_box.gd has moved it each tick (its priority is 10).
	process_physics_priority = 20
	_rng.seed = hash("keeper_box")
	_tilt = Node3D.new()
	_tilt.name = "Lean"
	add_child(_tilt)
	_holder = Node3D.new()
	_holder.name = "Shake"
	_tilt.add_child(_holder)
	var scene: Node3D = (load(MODEL) as PackedScene).instantiate()
	for part: Node in scene.get_children():
		scene.remove_child(part)
		part.owner = null
		_holder.add_child(part)
		if part is MeshInstance3D:
			_matte(part)
		if part.name == "Walls":
			_walls = part
		elif REST.has(String(part.name)):
			_add_flap(part)
	scene.free()
	_to_jolt = _rng.randf_range(JOLT_EVERY.x, JOLT_EVERY.y)
	_make_inside()
	_body = StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = SIZE
	col.shape = shape
	col.position = Vector3(0, SIZE.y * 0.5, 0)
	_body.add_child(col)
	add_child(_body)
	hide_spot = HideSpot.new()
	hide_spot.dive = true
	hide_spot.height = SIZE.y
	hide_spot.leaves = _holder
	# His eyes peek out from under the open flap (_process places them).
	hide_spot.own_eyes = true
	hide_spot.hold_eyes = true
	hide_spot.eye_scale = EYES_SCALE
	var area := CollisionShape3D.new()
	var hide := BoxShape3D.new()
	hide.size = HIDE
	area.shape = hide
	area.position = Vector3(0, HIDE.y * 0.5, 0)
	hide_spot.add_child(area)
	hide_spot.monitoring = false
	add_child(hide_spot)


## Where it's put down out of the tent, in the camp's space: AT from the fire at `fire` (x, z).
static func spot_by_fire(fire: Vector2) -> Vector3:
	return Vector3(fire.x + AT.x, 0.0, fire.y + AT.y)


## Kept for camp_tutorial.gd: the same as spot_by_fire.
static func spot(fire: Vector2) -> Vector3:
	return spot_by_fire(fire)


## The walkways are baked (campsite.gd): from now it isn't solid, so he can dive into it.
func unsolid() -> void:
	_body.process_mode = Node.PROCESS_MODE_DISABLED


## Since 29 Nov 2026: solid to him alone (on `layer`, player.gd PROP_LAYER) while it's the campers' and lying on the
## ground (camp_box.gd `claimed`), so he can't walk into it; otherwise not solid, as `unsolid` left it.
func solid_to_him(on: bool, layer: int) -> void:
	_body.collision_layer = layer
	_body.collision_mask = 0
	_body.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


## On the ground at `at` (the camp's space), turned `yaw`: put there, not moved there, so it doesn't
## lean or swing its flaps for the jump.
func put_down(at: Vector3, yaw: float) -> void:
	global_transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, 0.0, at.z))
	_settled = 0
	for flap: Dictionary in _flaps.values():
		flap.shove = Vector3.ZERO
	if is_inside_tree():
		reset_physics_interpolation()


## It shakes, as when he dives in (hide_spot.gd), with him in it, and its shut flaps rattle (F:
## camp_box.gd).
func rustle() -> void:
	hide_spot.rustle()
	for flap: Dictionary in _flaps.values():
		flap.speed += _rng.randf_range(RATTLE.x, RATTLE.y)


## E has burst him out of it, the way `way` goes (level, in the camp's space): it's kicked back from it.
func burst(way: Vector3) -> void:
	var back := global_basis.inverse() * -way
	var flat := Vector2(back.x, back.z)
	if flat.length() > 0.01:
		_lean_v += flat.normalized() * BURST_KICK
	_yaw_v += _rng.randf_range(-JOLT_TURN.y, JOLT_TURN.y)


## How far the far flap is open (0–1), and which it is (the side of its hinge, 1 or −1, along the box's
## own Z): for the tests.
func opened() -> float:
	return _open


func flap_side() -> float:
	return _side


## The long flap hinged on `side` (1 or −1, along the box's own Z): for the tests.
func flap(side: float) -> Node3D:
	for flap_data: Dictionary in _flaps.values():
		if is_equal_approx(flap_data.side.z, side):
			return flap_data.node
	return null


## Each flap's name, and how far open it is (degrees from shut): for the tests.
func flap_names() -> Array:
	return _flaps.keys()


func flap_angle(flap_name: String) -> float:
	return rad_to_deg(_flaps[flap_name].angle)


## The flap on the side `side` (out from its middle, in its own space): its name, or "".
func flap_on(side: Vector3) -> String:
	for flap_name: String in _flaps:
		if _flaps[flap_name].side.dot(side) > 0.9:
			return flap_name
	return ""


## How it leans: level, in the camp's space, the way its top goes, its length the angle (degrees).
## For the tests.
func leaning() -> Vector3:
	return global_basis * Vector3(_lean.x, 0.0, _lean.y) * rad_to_deg(1.0)


## How far it's swung on its middle from its own turn (degrees): for the tests.
func swing() -> float:
	return rad_to_deg(_yaw)


## Its walls, as shown (the tests measure them).
func walls() -> MeshInstance3D:
	return _walls


func _process(_delta: float) -> void:
	hide_spot.hold_eyes = _open < EYES_FROM
	var eyes := hide_spot.eyes()
	if eyes:
		eyes.global_position = _holder.global_transform * Vector3(0, SIZE.y + EYES_UP, _side * EYES_IN)


func _physics_process(delta: float) -> void:
	var inside: bool = hide_spot.occupied
	if inside != _was_in:
		_was_in = inside
		_in_for = 0.0 if inside else -1.0
		if not inside:
			for flap: Dictionary in _flaps.values():
				flap.speed = maxf(flap.speed, 0.0) + _rng.randf_range(FLING.x, FLING.y)
	elif inside:
		_in_for += delta
	_peek(delta)
	_lean_process(delta)
	_flaps_process(delta)
	_settled += 1


## With him in it, once the flaps are shut, the long flap away from the camera opens a crack; his eyes
## peek out from under it once it's open far enough.
func _peek(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if _open == 0.0 and camera:
		var to_cam := global_transform.basis.inverse() * (camera.global_position - global_position)
		_side = -1.0 if to_cam.z > 0.0 else 1.0
	var want := _in_for >= PEEK_AFTER
	_open = move_toward(_open, 1.0 if want else 0.0, delta / OPEN_TIME)
	_inside.visible = hide_spot.occupied


## Its lean and swing: toward where it's going while he drags it, with a jolt now and then; back flat,
## rocking, once he lets go.
func _lean_process(delta: float) -> void:
	var at := global_position
	var moved := Vector3.ZERO
	if _settled >= 1:
		moved = global_basis.inverse() * (at - _last)
	_last = at
	var going := Vector2(moved.x, moved.z) / delta
	var want := Vector2.ZERO
	var held := held_side != Vector3.ZERO
	if held:
		# His tugs only while he holds it still: stepping with it (`drag_walk`), his head stays up at the rim.
		if going.length() < MOVING:
			want = Vector2(held_side.x, held_side.z) * deg_to_rad(TUG_TIP) * tug()
		want += going * deg_to_rad(LEAN_PER_SPEED)
		want = want.limit_length(deg_to_rad(LEAN_MOST))
		if going.length() > MOVING:
			_to_jolt -= going.length() * delta
			if _to_jolt <= 0.0:
				_to_jolt = _rng.randf_range(JOLT_EVERY.x, JOLT_EVERY.y)
				_lean_v += going.normalized() * JOLT_TIP
				_yaw_v += _rng.randf_range(JOLT_TURN.x, JOLT_TURN.y) * (1.0 if _rng.randf() < 0.5 else -1.0)
	var w := TAU * LEAN_HZ
	_lean_v += (w * w * (want - _lean) - 2.0 * LEAN_DAMP * w * _lean_v) * delta
	_lean += _lean_v * delta
	if _lean.length() > deg_to_rad(LEAN_MOST):
		_lean = _lean.limit_length(deg_to_rad(LEAN_MOST))
		_lean_v *= 0.5
	var y := TAU * YAW_HZ
	_yaw_v += (-y * y * _yaw - 2.0 * YAW_DAMP * y * _yaw_v) * delta
	_yaw = clampf(_yaw + _yaw_v * delta, -deg_to_rad(YAW_MOST), deg_to_rad(YAW_MOST))
	# Tipped on the bottom edge (or corner) on the side it leans to: its top goes that way.
	var swing := Basis(Vector3.UP, _yaw)
	var angle := _lean.length()
	if angle < 0.0001:
		_tilt.transform = Transform3D(swing, Vector3.ZERO)
		return
	var way := Vector3(_lean.x, 0.0, _lean.y) / angle
	var edge := Vector3(clampf(way.x * 3.0, -1.0, 1.0) * SIZE.x * 0.5, 0.0, clampf(way.z * 3.0, -1.0, 1.0) * SIZE.z * 0.5)
	var tip := Basis(Vector3.UP.cross(way).normalized(), angle)
	_tilt.transform = Transform3D(tip, edge - tip * edge) * Transform3D(swing, Vector3.ZERO)


## How far into a tug he is, in his jaws (0 easing forward, 1 at the top of a heave), from how high his
## mouth is over the ground (TUG_*); 0 while nobody has it.
func tug() -> float:
	if held_side == Vector3.ZERO or not is_instance_valid(held_mouth):
		return 0.0
	var high: float = held_mouth.global_position.y - global_position.y
	return smoothstep(TUG_FROM, TUG_TO, high)


## Each flap toward where it wants to be on its crease, swung by how its hinge is shoved about.
func _flaps_process(delta: float) -> void:
	var w := TAU * FLAP_HZ
	var shut_long := _in_for >= CLOSE_AFTER
	var lean := _tilt.global_transform
	for flap_name: String in _flaps:
		var flap: Dictionary = _flaps[flap_name]
		var target: float = flap.rest
		if hide_spot.occupied:
			flap.folded = false
			var long: bool = absf(flap.side.z) > 0.5
			if not long:
				target = 0.0
			elif shut_long:
				target = 0.0
				if is_equal_approx(flap.side.z, _side):
					target = deg_to_rad(FLAP_OPEN) * smoothstep(0.0, 1.0, _open)
		elif held_side != Vector3.ZERO and flap.side.dot(held_side) > 0.9:
			flap.folded = true
		if flap.folded:
			target = deg_to_rad(GRIP_FLAP)
		# How its hinge is shoved (the box's moves, its lean and swing): it swings the other way.
		var hinge: Vector3 = lean * flap.hinge
		var push := 0.0
		if _settled >= 2 and _hinges.has(flap_name):
			var before: Array = _hinges[flap_name]
			var now: Vector3 = (hinge - 2.0 * before[1] + before[0]) / (delta * delta)
			flap.shove = flap.shove.lerp(now.limit_length(40.0), 1.0 - exp(-delta / SHOVE_EASE))
			var shove: Vector3 = flap.shove
			var out: Vector3 = lean.basis * (Basis(flap.axis, flap.angle) * -flap.side)
			push = FLAP_SWAY * out.cross(-shove).dot(lean.basis * flap.axis)
		_hinges[flap_name] = [_hinges[flap_name][1] if _hinges.has(flap_name) else hinge, hinge]
		# Folded down, or swinging back up from it, only the wall stops it.
		var most := deg_to_rad(FLAP_MOST)
		if flap.folded or flap.angle > most:
			most = deg_to_rad(FOLD_MOST)
		flap.speed += (w * w * (target - flap.angle) - 2.0 * FLAP_DAMP * w * flap.speed + push) * delta
		flap.angle += flap.speed * delta
		if flap.angle < 0.0:
			flap.angle = 0.0
			flap.speed = -flap.speed * FLAP_BOUNCE
		elif flap.angle > most:
			flap.angle = most
			flap.speed = -absf(flap.speed) * FLAP_STOP
		(flap.node as Node3D).transform = Transform3D(Basis(flap.axis, flap.angle), flap.hinge)


## A flap from the model: it lies shut there, its origin on its hinge; it starts at its REST.
func _add_flap(node: Node3D) -> void:
	var hinge := node.position
	var side := Vector3(hinge.x, 0.0, hinge.z).normalized()
	var axis := (-side).cross(Vector3.UP).normalized()
	var rest := deg_to_rad(REST[String(node.name)])
	_flaps[String(node.name)] = {"node": node, "hinge": hinge, "side": side, "axis": axis, "angle": rest,
		"speed": 0.0, "rest": rest, "shove": Vector3.ZERO, "folded": false}
	node.transform = Transform3D(Basis(axis, rest), hinge)


## The dark inside, under the flaps, shown while he's in it.
func _make_inside() -> void:
	_inside = MeshInstance3D.new()
	_inside.name = "Dark"
	var plane := PlaneMesh.new()
	plane.size = Vector2(SIZE.x - CARD * 2.0, SIZE.z - CARD * 2.0)
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.albedo_color = INSIDE_DARK
	plane.material = dark
	_inside.mesh = plane
	_inside.position = Vector3(0.0, SIZE.y - INSIDE_DOWN, 0.0)
	_inside.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_inside.visible = false
	_holder.add_child(_inside)


## Matte like the camp's props: no shine.
func _matte(mi: MeshInstance3D) -> void:
	for s in mi.mesh.get_surface_count():
		var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
		if mat == null:
			continue
		var copy := mat.duplicate() as BaseMaterial3D
		copy.metallic = 0.0
		copy.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		mi.set_surface_override_material(s, copy)

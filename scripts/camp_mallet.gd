extends Node3D
## Lose the camper's hammer in the stream, a task at the camp (camp_tasks.gd "mallet"; CHANGE-BRIEF.md's revision of
## 27 Nov 2026, "the stream is solid and flows; lose the camper's mallet in it"). The author: "we want a task in which
## is like to lose the hammer. So after the third guy is done with the hammer, he puts it down right after he's put up
## the tent. So let's put the hammer, steal the hammer, and put it into the the water. So it basically floats away."
## Then, for what he does about it: "he starts looking for the hammer around and then gives up and then goes to eat
## pizza", with "the huh ... something like this with the hammer" (a picture of someone scratching their head under a
## thought of what they've lost).
## Game code: what happens, and when, is decided here on the physics tick, never from a clip.
##   - The mallet is the camper's (campsite.gd: the man in the red beanie, who pegs out his tent's guy rope). While he
##     hammers (his `hammer` clip, at his peg or pitching his tent again) it's in his hand (campsite.gd `_mallet_hand`);
##     the rest of the time it lies on the ground by the peg (DOWN, where the old mallet lay: campsite.gd MALLET_DOWN),
##     so once his first pegging's done, he's put it down.
##   - Lying there, once the tutorial has shown the camp's tasks, it twinkles and E takes it in his mouth, as any
##     loot (player.gd `held`, `_carry`). Caught with it, he drops it and the men take it back to the peg
##     (camp_person.gd TAKE, its `camp_loot` and `reset`), as anything of theirs.
##   - Let go of over the stream, or at its edge (IN_REACH of the water), it falls in (forest.gd `water_distance`): a
##     splash of rings, and the task's done. It drifts off downstream (east), at the water's speed (forest.gd
##     FLOW_SPEED), turning slowly and bobbing, for FLOAT_TIME; then it goes under and is gone for good.
##   - The camper, next at his peg with it not there (camp_person.gd LOOK, through his peg activity's `needs`):
##     scratching his head under a thought of it (camp_input.gd draws it, `missing` "mallet"), with a "huh?", he looks
##     round where it lay, then gives up and goes to have his pizza. Gone for good, he leaves his pegging out of his
##     routine from then on (`skip`), and he can't hammer his tent's pegs back in (`can_hammer`). Lying loose near, he
##     picks it up and puts it back instead (`found`, `put_back`).
## Built on 27 Nov 2026 by Claude Code.

const LowPoly := preload("res://scripts/lowpoly.gd")

## Where it is: in his hand, down by the peg, loose (in the raccoon's mouth, lying where he dropped it, or carried home
## by one of them), drifting off in the stream, gone.
enum Where { HAND, DOWN, LOOSE, WATER, GONE }

## In its own space (m): the handle along +X, its middle at the origin; the head across its +X end (along Z). Their
## sizes are campsite.gd MALLET's.
const TILT := 0.08
## Where it sits in his mouth (from player.gd's mouth, whose x runs across his jaws): gripped by the handle a little
## toward its head, across his jaws, turned so the head sticks out ahead of his snout and shows from the side.
const HOLD := Vector3(-0.045, -0.015, 0.02)
const HOLD_TURN := Vector3(0.0, 0.45, 0.1)
## Let go of within this far of the water's edge (m), it falls in.
const IN_REACH := 0.35
## In the stream: how long it takes to tumble in from where it fell, how far off the middle it floats at most, how long
## it drifts before it goes under, how long it takes to go under, how fast it turns (rad/s), how high it floats.
const TUMBLE := 0.35
const FLOAT_OFF := 0.55
const FLOAT_TIME := 10.0
const SINK_TIME := 1.4
const SPIN := 0.45
const FLOAT_Y := 0.004
## The rings: the splash's (count, size, how long), and one now and then round it as it drifts (every, size, life).
const SPLASH := [3, 0.7, 0.9]
const RIPPLE := [1.3, 0.32, 1.1]
const RING_NIGHT := Color(0.55, 0.66, 0.82, 0.55)

## Set before it's added (campsite.gd).
var camp
## The mallet, and where it is.
var body: RigidBody3D
var where := Where.HAND
## Once the camper's looked for it and given up while it's gone for good.
var given_up := false

var _player: Node3D
var _down: Transform3D
var _peg: Dictionary
## In the stream: how far along it and off its middle, how long it's been in, where it fell in, its turn.
var _s := 0.0
var _off := 0.0
var _in_for := 0.0
var _fell_at := Vector3.ZERO
var _yaw := 0.0
var _ripple_t := 0.0
var _rings: Array[Dictionary] = []
var _ring_mesh: Mesh


func _ready() -> void:
	var camper = camp.camper
	for a: Dictionary in camper.routine:
		if a.name == "peg":
			_peg = a
	var basis := Basis(Vector3.UP, float(_peg.yaw))
	var lie := Basis(Vector3.UP, float(_peg.yaw) + 0.4) * Basis(Vector3.BACK, TILT)
	_down = Transform3D(lie, _peg.at + basis * Vector3(camp.MALLET_DOWN.x, 0.0, camp.MALLET_DOWN.z)
		+ Vector3(0, camp.MALLET.head_r * 0.7, 0))
	body = _build()
	_hide()
	# His peg: done with it; looked for when it's gone; left out once it's gone for good.
	_peg.merge({"needs": usable, "found": lying_near, "put_back": put_back, "give_up": _give_up,
		"skip": func() -> bool: return given_up, "missing": "mallet", "then": "pizza", "look_at": _down.origin}, true)
	camper.can_hammer = usable
	_ring_mesh = _ring()


## True while he has it to hammer with: in his hand, or down by the peg.
func usable() -> bool:
	return where == Where.HAND or where == Where.DOWN


## True once it's in the stream, or gone.
func lost() -> bool:
	return where == Where.WATER or where == Where.GONE


## Where it goes back to (the peg), for the men taking it home (campsite.gd `home_of`).
func home() -> Vector3:
	return _down.origin


## Where it lies, if it's lying loose (not in his mouth, nor in anyone's hand); Vector3.INF if not.
func lying_near() -> Vector3:
	if where != Where.LOOSE or body == _held() or body.get_parent() != camp:
		return Vector3.INF
	return body.global_position


## Put back down by the peg (the men taking it home, or the camper finding it).
func put_back() -> void:
	if body.get_parent() != camp:
		body.reparent(camp, false)
	where = Where.DOWN
	_lie_down()


func _physics_process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var camper = camp.camper
	var hammering: bool = camper.anim != null and camper.anim.current_animation == "hammer"
	match where:
		Where.HAND:
			if not hammering:
				where = Where.DOWN
				_lie_down()
		Where.DOWN:
			if _held() == body:
				where = Where.LOOSE
			elif hammering:
				where = Where.HAND
				_hide()
		Where.LOOSE:
			if body.get_parent() == camp and _held() != body and not body.freeze and _at_water():
				_fall_in()
		Where.WATER:
			_drift(delta)
	var free := _revealed() and (where == Where.DOWN or where == Where.LOOSE and _held() != body)
	if free and not body.is_in_group("grabbable"):
		body.add_to_group("grabbable")
	elif not free and body.is_in_group("grabbable") and _held() != body:
		body.remove_from_group("grabbable")
	body.set_meta("found", not free)


## True if it's over the stream, or at its edge.
func _at_water() -> bool:
	var p := body.global_position
	if p.y > 0.6:
		return false
	return camp.forest.water_distance(Vector2(p.x, p.z)) < camp.forest.WATER_HALF + IN_REACH


## Into the stream: out of play, the splash, and the task's done. It'll tumble in to the water, then drift.
func _fall_in() -> void:
	where = Where.WATER
	_out_of_play()
	var p := body.global_position
	_fell_at = p
	var at: Vector2 = camp.forest.stream_project(Vector2(p.x, p.z))
	_s = at.x
	_off = clampf(at.y, -FLOAT_OFF, FLOAT_OFF)
	_in_for = 0.0
	_ripple_t = RIPPLE[0]
	_yaw = body.global_basis.get_euler().y
	var splash := _on_water()
	for k in SPLASH[0]:
		_add_ring(splash.origin, SPLASH[1] * (0.55 + 0.45 * k / maxf(SPLASH[0] - 1, 1)), SPLASH[2], k * 0.12)
	if camp.tasks:
		camp.tasks.done("mallet")


## Drifting: tumbled in to the water from where it fell, then off downstream at the water's speed, easing toward the
## middle, turning and bobbing; after FLOAT_TIME, under it goes; then it's gone.
func _drift(delta: float) -> void:
	_in_for += delta
	var speed: float = camp.forest.FLOW_SPEED * smoothstep(0.0, 1.5, _in_for)
	var length: float = camp.forest.stream_along[camp.forest.stream_along.size() - 1]
	_s = minf(_s + speed * delta, length - 0.01)
	_off = lerpf(_off, 0.18 * sin(_in_for * 0.5 + 1.3), 1.0 - exp(-delta * 0.4))
	var on := _on_water()
	if _in_for < TUMBLE:
		var k := smoothstep(0.0, TUMBLE, _in_for)
		on.origin = _fell_at.lerp(on.origin, k) + Vector3(0, 0.12 * sin(PI * k), 0)
	var sink := smoothstep(FLOAT_TIME, FLOAT_TIME + SINK_TIME, _in_for)
	on.origin.y -= 0.12 * sink
	body.global_transform = on
	_ripple_t -= delta
	if _ripple_t <= 0.0 and sink < 0.5:
		_ripple_t = RIPPLE[0]
		_add_ring(on.origin, RIPPLE[1], RIPPLE[2], 0.0)
	if _in_for >= FLOAT_TIME + SINK_TIME:
		where = Where.GONE
		body.visible = false


## Where it is on the water now: `_s` along, `_off` off the middle, bobbing and turning.
func _on_water() -> Transform3D:
	var forest = camp.forest
	var p: Vector2 = forest.stream_point(_s)
	var h: Vector2 = forest.stream_heading(_s)
	p += Vector2(h.y, -h.x) * _off
	var turn := _yaw + _in_for * SPIN + 0.3 * sin(_in_for * 0.7)
	var rock := Basis(Vector3.RIGHT, 0.07 * sin(_in_for * 2.3)) * Basis(Vector3.BACK, 0.05 * sin(_in_for * 1.7 + 0.6))
	var y := FLOAT_Y + 0.006 * sin(_in_for * 3.1)
	return Transform3D(Basis(Vector3.UP, turn) * rock, Vector3(p.x, y, p.y))


## The camper's given up looking for it: if it's gone for good, he leaves his pegging out from now on.
func _give_up() -> void:
	if lost():
		given_up = true


## Lying by the peg: still (frozen), solid to nothing (nothing walks into it), his to grab once the tasks are shown.
func _lie_down() -> void:
	body.global_transform = _down
	body.visible = true
	body.freeze = true
	body.collision_layer = 0
	body.collision_mask = 1
	body.add_to_group("shiny")
	body.reset_physics_interpolation()


## In his hand: this one isn't seen (campsite.gd shows the one in his hand).
func _hide() -> void:
	body.freeze = true
	body.visible = false
	body.remove_from_group("grabbable")
	body.remove_from_group("shiny")


## Out of play for good: still, solid to nothing, not to be grabbed, not twinkling.
func _out_of_play() -> void:
	body.freeze = true
	body.collision_layer = 0
	body.collision_mask = 0
	body.remove_from_group("grabbable")
	body.remove_from_group("shiny")


func _held() -> Node3D:
	return _player.get("held") if _player else null


func _revealed() -> bool:
	return camp.tasks != null and camp.tasks.revealed


## The mallet: a rigid body (a box round it), its mesh built as campsite.gd's in his hand is, laid along +X. Solid to
## nothing (layer 0) but landing on the ground (mask 1): dropped, it falls; nobody walks into it; over the water
## (forest.gd WATER_LAYER) it falls through to it.
func _build() -> RigidBody3D:
	var m: Dictionary = camp.MALLET
	var rb := RigidBody3D.new()
	rb.name = "Mallet"
	rb.mass = 0.4
	rb.collision_layer = 0
	rb.collision_mask = 1
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(m.handle + m.head_r, m.head_r * 1.6, m.head)
	col.shape = shape
	col.position = Vector3(m.head_r * 0.5, 0, 0)
	rb.add_child(col)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half: float = m.handle * 0.5
	st.append_from(LowPoly.loft([Vector3(-half, 0, 0), Vector3(half, 0, 0)], [Vector2(0.014, 0.014), Vector2(0.014, 0.014)],
		6, LowPoly.solid(camp.HANDLE)), 0, Transform3D.IDENTITY)
	st.append_from(LowPoly.loft([Vector3(half, 0, -m.head * 0.5), Vector3(half, 0, m.head * 0.5)],
		[Vector2(m.head_r, m.head_r), Vector2(m.head_r, m.head_r)], 8, LowPoly.solid(camp.MALLET_HEAD)), 0, Transform3D.IDENTITY)
	var mi := MeshInstance3D.new()
	mi.mesh = LowPoly.commit(st)
	rb.add_child(mi)
	rb.set_meta("grab_radius", half)
	rb.set_meta("hold_offset", HOLD)
	rb.set_meta("hold_rotation", HOLD_TURN)
	rb.set_meta("camp_loot", "mallet")
	rb.set_meta("reset", put_back)
	rb.continuous_cd = true
	camp.add_child(rb)
	return rb


# --- The rings on the water (presentation) -----------------------------------------

## A ring spreading out on the water at `at` to `size` across over `life` seconds, fading, after `wait`.
func _add_ring(at: Vector3, size: float, life: float, wait: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = _ring_mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(RING_NIGHT, 0.0)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	mi.position = Vector3(at.x, 0.016, at.z)
	mi.scale = Vector3.ONE * 0.05
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camp.add_child(mi)
	_rings.append({"node": mi, "mat": mat, "t": -wait, "size": size, "life": life})


func _process(delta: float) -> void:
	for k in range(_rings.size() - 1, -1, -1):
		var r: Dictionary = _rings[k]
		r.t += delta
		var node: MeshInstance3D = r.node
		if r.t >= r.life:
			node.queue_free()
			_rings.remove_at(k)
			continue
		var u := clampf(r.t / r.life, 0.0, 1.0)
		var grow := 1.0 - pow(1.0 - u, 2.0)
		node.scale = Vector3.ONE * maxf(r.size * 0.5 * grow, 0.02)
		(r.mat as StandardMaterial3D).albedo_color.a = RING_NIGHT.a * (1.0 - u) * (1.0 if r.t >= 0.0 else 0.0)


## A flat ring 1 m across, its band 0.12 of that, lying on the ground.
func _ring() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 28
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var o0 := Vector3(cos(a0), 0, sin(a0))
		var o1 := Vector3(cos(a1), 0, sin(a1))
		for v: Vector3 in [o0, o1, o1 * 0.88, o0, o1 * 0.88, o0 * 0.88]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()

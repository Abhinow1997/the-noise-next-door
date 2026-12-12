extends Node3D
## A guard. It stands at its post facing one way, and sees what's in its cone: within REACH, within half of ANGLE
## either side of the way it faces, with no tent in the way. Sent to search (search(), from search.gd), it walks
## there round the tents, stops short of the spot, faces it and looks about, till search.gd's search_over() says
## the search is over; then it walks back to its post.
## Written by Claude Code on 12 Dec 2026 (CHANGE-BRIEF.md, "teach/"). MIT licence: teach/LICENSE.

enum State { POST, GOING, LOOKING, RETURNING }

## How far it sees, in metres, and how wide its cone is, in degrees.
const REACH := 6.0
const ANGLE := 90.0
## How fast it walks (metres a second) and turns (radians a second).
const SPEED := 1.4
const TURN := 5.0
## How long it turns to look at a noise it heard from its post, in seconds.
const GLANCE := 2.0
## While it searches, how far it looks to each side (degrees), and how long one look to and fro takes (seconds).
const LOOK_ABOUT := 40.0
const SWEEP := 1.5
const COLOURS: Array[Color] = [Color(0.25, 0.45, 0.95), Color(0.9, 0.5, 0.15), Color(0.6, 0.3, 0.85)]

## The level (level.gd).
var level: Node3D
## Its number (1, 2 or 3), its post, and which way it faces there, on the ground.
var number := 0
var post := Vector2.ZERO
var post_way := Vector2.UP
## Which way it faces now, on the ground: its cone points this way.
var way := Vector2.UP
var state := State.POST
## Where it's been sent to search (search()), or INF; how far short of it it stops; and how long it's looked about
## there, in seconds.
var search_at := Vector2.INF
var stop := 0.0
var looked_for := 0.0
## True while it sees the target.
var sees_target := false
var _path := PackedVector2Array()
var _glance := Vector2.INF
var _glance_left := 0.0
var _cone: StandardMaterial3D


## Sets it up at its post, facing `facing`, before it's added to the level.
func setup(the_level: Node3D, its_number: int, its_post: Vector2, facing: Vector2) -> void:
	level = the_level
	number = its_number
	name = "Guard%d" % number
	post = its_post
	post_way = facing.normalized()
	way = post_way
	_put(post)
	_build()
	_show()


## Where it stands, on the ground: x and z, in metres.
func ground() -> Vector2:
	return Vector2(position.x, position.z)


## True while it's at its post, not sent anywhere: free to be sent.
func is_free() -> bool:
	return state == State.POST


## How far it would walk to `to`, round the tents, in metres.
func walk_length(to: Vector2) -> float:
	return level.walk_length(ground(), to)


## Sends it to search `at`: it walks there round the tents, stops `stop_short` metres from it, faces it and looks
## about, till search.gd's search_over() says the search is over. Then it walks back to its post.
func search(at: Vector2, stop_short: float) -> void:
	search_at = at
	stop = stop_short
	looked_for = 0.0
	_glance_left = 0.0
	_path = level.path(ground(), at)
	state = State.GOING


## It heard a noise from `at`: if it's at its post, it turns to look that way for GLANCE seconds.
func glance(at: Vector2) -> void:
	if state == State.POST:
		_glance = at
		_glance_left = GLANCE


## True if it sees `at` now: within REACH, within half of ANGLE of the way it faces, and no tent in the way.
func sees(at: Vector2) -> bool:
	var to := at - ground()
	var distance := to.length()
	if distance > REACH:
		return false
	if distance > 0.05 and rad_to_deg(absf(way.angle_to(to))) > ANGLE * 0.5:
		return false
	return level.clear_line(ground(), at)


func _physics_process(delta: float) -> void:
	match state:
		State.POST:
			if _glance_left > 0.0:
				_glance_left -= delta
				_face(_glance - ground(), delta)
			else:
				_face(post_way, delta)
		State.GOING:
			var arrived := _walk(delta)
			if arrived or ground().distance_to(search_at) <= stop:
				_path = PackedVector2Array()
				if ground().distance_to(search_at) > 0.01:
					way = (search_at - ground()).normalized()
				looked_for = 0.0
				state = State.LOOKING
		State.LOOKING:
			looked_for += delta
			var toward := search_at - ground()
			if toward.length() > 0.01:
				_face(toward.rotated(deg_to_rad(LOOK_ABOUT) * sin(TAU * looked_for / SWEEP)), delta)
			if level.search.search_over(self, looked_for):
				_path = level.path(ground(), post)
				state = State.RETURNING
		State.RETURNING:
			if _walk(delta):
				search_at = Vector2.INF
				state = State.POST
	_show()


## Turns it toward `toward`, at most TURN radians a second.
func _face(toward: Vector2, delta: float) -> void:
	if toward.length_squared() < 1e-6:
		return
	var turn := clampf(way.angle_to(toward), -TURN * delta, TURN * delta)
	way = way.rotated(turn).normalized()


## Walks along its path for `delta` seconds at SPEED, facing the way it goes; true once it's at the path's end.
func _walk(delta: float) -> bool:
	var left := SPEED * delta
	while left > 0.0 and not _path.is_empty():
		var to := _path[0] - ground()
		var distance := to.length()
		if distance > 0.001:
			way = to / distance
		if distance <= left:
			_put(_path[0])
			_path.remove_at(0)
			left -= distance
		else:
			_put(ground() + to / distance * left)
			left = 0.0
	return _path.is_empty()


func _put(at: Vector2) -> void:
	position = Vector3(at.x, 0.0, at.y)


## Turns its body and cone to `way`; its cone red while it sees the target.
func _show() -> void:
	rotation.y = atan2(-way.x, -way.y)
	if _cone:
		_cone.albedo_color = Color(1.0, 0.25, 0.2, 0.35) if sees_target else Color(1.0, 0.9, 0.3, 0.22)


## Its body (a capsule), a nose to show which way it faces, its number, and its cone, flat on the ground.
func _build() -> void:
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.25
	capsule.height = 1.5
	body.mesh = capsule
	body.position = Vector3(0.0, 0.75, 0.0)
	var colour := StandardMaterial3D.new()
	colour.albedo_color = COLOURS[(number - 1) % COLOURS.size()]
	body.material_override = colour
	add_child(body)
	var nose := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.12, 0.12, 0.3)
	nose.mesh = box
	nose.position = Vector3(0.0, 1.25, -0.3)
	nose.material_override = colour
	add_child(nose)
	var label := Label3D.new()
	label.text = str(number)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 64
	label.position = Vector3(0.0, 1.9, 0.0)
	add_child(label)
	var fan := SurfaceTool.new()
	fan.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := deg_to_rad(ANGLE * 0.5)
	var steps := 24
	for s in steps:
		var a := -half + 2.0 * half * s / steps
		var b := -half + 2.0 * half * (s + 1) / steps
		fan.add_vertex(Vector3(0.0, 0.03, 0.0))
		fan.add_vertex(Vector3(sin(a) * REACH, 0.03, -cos(a) * REACH))
		fan.add_vertex(Vector3(sin(b) * REACH, 0.03, -cos(b) * REACH))
	var cone := MeshInstance3D.new()
	cone.mesh = fan.commit()
	_cone = StandardMaterial3D.new()
	_cone.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_cone.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_cone.cull_mode = BaseMaterial3D.CULL_DISABLED
	cone.material_override = _cone
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cone)

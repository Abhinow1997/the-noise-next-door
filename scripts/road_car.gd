extends Node3D
## The car on the road past the verge (since 16 Dec 2026; CHANGE-BRIEF.md's revision "the men climb the stone, and he
## rolls down to the road", its step 3, D6 and D9): built in code, low-poly, in the game's flat shapes: a body, a cabin
## with dark windows, four wheels, two headlights with a spotlight ahead of each, and two tail lights. camp_finale.gd
## puts it out of sight to the north, in the road's near lane, as he comes to rest at the road's edge; it drives south
## at SPEED, toward the camera, past him, and on out of sight, then it's gone.
##
## It's placed only by itself, on the physics tick, and moves the same at every frame rate. It has no collider: it
## touches nothing, decides nothing and writes no game state. What's timed by it (the end) is timed by camp_finale.gd
## from when he came to rest, not by the car.
##
## Its horn, as it rushes past, is the author's to make (`assets/audio/sfx/car-pass.wav`, as the chitter is theirs);
## till that's on disk, it passes in silence.
##
## Since 17 Dec 2026 the city's highway drives many of them (highway.gd; CHANGE-BRIEF.md's revision "what phase 2 of the
## city builds, its first piece, the traffic"), each told before it's added how fast it goes, how far before it's gone,
## its grey, whether it's a truck, and that it sounds its horn only when told (`honk`, a hit). Left as they are, it's
## Level 1's car, as before.
##
## Since 17 Dec 2026 the city's cars are heard (CHANGE-BRIEF.md's revision "what phase 2 of the city builds, its third
## piece, the cars' sounds"): each is told its engine's loop and where in it to start, its own horn, and how far it drives
## before it honks on its own, if it does (`honk_at`). Its engine is heard from where it is, louder the nearer it is, and
## its pitch is raised as it comes and dropped as it goes (`zoom`), worked out on the physics tick from its way and where
## the game's ear is: the zoom as it rushes past. Level 1's car has none of it, as before.

const LowPoly := preload("res://scripts/lowpoly.gd")
## How fast it goes (m/s, 50 km/h), and its size (m): its width and length, and how high its body's bottom and top, its
## cabin's top and its wheels' middles are over the road.
const SPEED := 14.0
const WIDTH := 1.8
const LENGTH := 4.2
const BODY := Vector2(0.22, 0.78)
const CABIN_TOP := 1.36
const WHEEL := 0.31
## Once it's driven GONE (m), it's out of sight to the south, and it's gone.
const GONE := 70.0
## Its headlights: how bright, how far and how wide each spotlight is, how far down it tips (rad), and how long they
## take to come up to full as it appears (s), so they don't pop on.
const BEAM_ENERGY := 4.0
const BEAM_RANGE := 18.0
const BEAM_ANGLE := 24.0
const BEAM_TIP := 0.12
const BEAM_IN := 0.3
## Its colours: a pale blue-grey body (never the beanie's red: STORYBOARD.md keeps that for the beanie), dark glass,
## black tyres, warm headlights and amber-red tail lights.
const PAINT := Color("8796a2")
const PAINT_DARK := Color("5f6b75")
const GLASS := Color("2c3540")
const TYRE := Color("1c1c1e")
const HEAD := Color("fff0c8")
const TAIL := Color("d2502c")
const HORN_SOUND := "res://assets/audio/sfx/car-pass.wav"
const HORN_DB := -4.0
## Since 17 Dec 2026, the city's cars' engines (design/sfx/make_car_sounds.py): how loud (dB), how near it's at its
## loudest and how far off it's still heard (m); the speed of sound its zoom is worked from (m/s: a fifth of the real
## one, so the drop is heard as a cartoon's "neeoww", about six semitones as a car passes at 12 m/s), and the most and
## least its pitch is scaled.
const ENGINE_DB := -10.0
const ENGINE_NEAR := 3.0
const ENGINE_FAR := 45.0
const ZOOM_SPEED := 70.0
const ZOOM_PITCH := Vector2(0.7, 1.4)
## Since 17 Dec 2026, the truck (the city's slow northbound lane), in grey: its width, length and its box's top (m); its
## cab's length and top (m); how high its wheels' middles are (m); its box's grey.
const TRUCK := Vector3(2.4, 7.5, 3.0)
const TRUCK_CAB := Vector2(1.9, 2.4)
const TRUCK_WHEEL := 0.45
const TRUCK_BOX := Color("8b8c89")

## Set before it's added, by whoever puts it on the road; left as they are, it's Level 1's car. Since 17 Dec 2026, for the
## city's traffic (highway.gd): how fast it goes (m/s), how far it drives before it's gone (m), its paint, a truck in
## place of a car, and whether its horn sounds as it appears (Level 1's near miss) or only when told (`honk`).
var speed := SPEED
var gone := GONE
var paint := PAINT
var truck := false
var horn_at_start := true
## Since 17 Dec 2026, set before it's added for the city's traffic (highway.gd `sounds_of`): its engine's loop ("" for
## none, Level 1's) and how far into it it starts (s), its horn, and how far it drives before it honks on its own (m, −1
## never).
var engine_sound := ""
var engine_from := 0.0
var horn_sound := HORN_SOUND
var honk_at := -1.0
## How many times it's honked, and how far it had driven when it honked on its own (−1 till then), for the tests.
var honks := 0
var honked_at := -1.0
## Since 17 Dec 2026 (the author: "also passing the hightway the car horns should stop"): while it's set, it doesn't honk
## on its own, and once its point's gone by it never will. The highway sets it while he's past the town fence
## (highway.gd `_quiet`). A hit still honks.
var quiet := false
## Its size (m): the car's, or the truck's (TRUCK) once it's built. `height` is how high its top is over the road.
var width := WIDTH
var length := LENGTH
var height := CABIN_TOP

var _driven := 0.0
var _t := 0.0
var _beams: Array[SpotLight3D] = []
var _horn: AudioStreamPlayer3D
var _engine: AudioStreamPlayer3D


func _ready() -> void:
	if truck:
		width = TRUCK.x
		length = TRUCK.y
		height = TRUCK.z
		_build_truck()
	else:
		_build()
	if ResourceLoader.exists(horn_sound):
		_horn = AudioStreamPlayer3D.new()
		_horn.stream = load(horn_sound)
		_horn.bus = "SFX"
		_horn.volume_db = HORN_DB
		_horn.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_PHYSICS_STEP
		_horn.position = Vector3(0, BODY.y, length * 0.5)
		add_child(_horn)
		if horn_at_start:
			_horn.play()
	if engine_sound != "" and ResourceLoader.exists(engine_sound):
		_engine = AudioStreamPlayer3D.new()
		_engine.name = "Engine"
		_engine.stream = load(engine_sound)
		_engine.bus = "SFX"
		_engine.volume_db = ENGINE_DB
		_engine.unit_size = ENGINE_NEAR
		_engine.max_distance = ENGINE_FAR
		_engine.position = Vector3(0, BODY.y, 0)
		add_child(_engine)
		_engine.pitch_scale = zoom()
		_engine.play(engine_from)


func _physics_process(delta: float) -> void:
	_t += delta
	var step := speed * delta
	global_position += global_basis.z * step
	_driven += step
	var up := clampf(_t / BEAM_IN, 0.0, 1.0)
	for beam: SpotLight3D in _beams:
		beam.light_energy = BEAM_ENERGY * up
	if _engine:
		_engine.pitch_scale = zoom()
	if honk_at >= 0.0 and honked_at < 0.0 and _driven >= honk_at:
		if quiet:
			honk_at = -1.0
		else:
			honked_at = _driven
			honk()
	if _driven > gone:
		# Still from here, so it's nowhere else on a tick before it's freed (at the frame's end).
		set_physics_process(false)
		hide()
		queue_free()


## Since 17 Dec 2026: its horn, now (the city's highway: as it hits him, or on its own at `honk_at`), if it's on disk.
func honk() -> void:
	honks += 1
	if _horn:
		_horn.play()


## Since 17 Dec 2026: its engine's pitch scale just now, heard from the game's ear (the viewport's listener, or its
## camera): raised as it comes and dropped as it goes, as a sound's pitch is by its source's speed toward the ear, at
## ZOOM_SPEED for the speed of sound.
func zoom() -> float:
	var ear: Node3D = get_viewport().get_audio_listener_3d()
	if ear == null:
		ear = get_viewport().get_camera_3d()
	if ear == null:
		return 1.0
	var to_ear := ear.global_position - (global_position + Vector3(0, BODY.y, 0))
	if to_ear.length() < 0.01:
		return 1.0
	var toward := global_basis.z.dot(to_ear.normalized()) * speed
	return clampf(ZOOM_SPEED / (ZOOM_SPEED - toward), ZOOM_PITCH.x, ZOOM_PITCH.y)


## Its front's middle, on the road (it drives along its own +Z).
func front() -> Vector3:
	return global_position + global_basis.z * length * 0.5


## How near it comes, flat, to `p`: from `p` to the nearest point of its outline on the road (m). Since 17 Dec 2026, with
## `ahead`, its outline stretched that far on in front of it, where it's about to be (highway.gd SCARE_AHEAD).
func reach_to(p: Vector3, ahead := 0.0) -> float:
	var local := global_transform.affine_inverse() * p
	var out := Vector2(maxf(absf(local.x) - width * 0.5, 0.0),
		maxf(absf(local.z - ahead * 0.5) - (length + ahead) * 0.5, 0.0))
	return out.length()


func _build() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := WIDTH
	var l := LENGTH
	# Its body, a bumper at each end, and its cabin set a little back, its windows its dark glass with the paint
	# showing as pillars between them.
	var body_h := BODY.y - BODY.x
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, BODY.x + body_h * 0.5, 0)), Vector3(w, body_h, l), paint)
	for end: float in [1.0, -1.0]:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, BODY.x + 0.12, end * (l * 0.5 + 0.03))),
			Vector3(w * 0.96, 0.18, 0.08), PAINT_DARK)
	var cabin_l := l * 0.5
	var cabin_z := -l * 0.07
	var cabin_h := CABIN_TOP - BODY.y
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, BODY.y + cabin_h * 0.5, cabin_z)),
		Vector3(w * 0.84, cabin_h, cabin_l), GLASS)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, CABIN_TOP - 0.04, cabin_z)),
		Vector3(w * 0.86, 0.08, cabin_l * 1.02), paint)
	for side: float in [1.0, -1.0]:
		for z: float in [cabin_z + cabin_l * 0.49, cabin_z, cabin_z - cabin_l * 0.49]:
			LowPoly.add_box(st, Transform3D(Basis(), Vector3(side * w * 0.42, BODY.y + cabin_h * 0.5, z)),
				Vector3(0.05, cabin_h, 0.09), paint)
	# Its wheels, eight-sided, half under the body, each capped on its outer side (the tube's last end).
	for side: float in [1.0, -1.0]:
		for z: float in [l * 0.32, -l * 0.32]:
			var x := side * (w * 0.5 - 0.1)
			LowPoly.add_tube(st, [Vector3(x - side * 0.11, WHEEL, z), Vector3(x + side * 0.11, WHEEL, z)],
				[WHEEL, WHEEL], 8, LowPoly.solid(TYRE))
	var shell := MeshInstance3D.new()
	shell.name = "Body"
	shell.mesh = LowPoly.commit(st)
	add_child(shell)
	_lights(BODY.y - 0.16, BODY.y - 0.12)


## Its lights, its headlights `head_y` and its tail lights `tail_y` over the road: glowing, lit by nothing (unshaded), and
## a spotlight ahead of each headlight, down the road.
func _lights(head_y: float, tail_y: float) -> void:
	var w := width
	var l := length
	for side: float in [1.0, -1.0]:
		_lamp(Vector3(side * w * 0.33, head_y, l * 0.5 + 0.005), Vector3(0.34, 0.13, 0.02), HEAD)
		_lamp(Vector3(side * w * 0.36, tail_y, -l * 0.5 - 0.005), Vector3(0.28, 0.1, 0.02), TAIL)
		var beam := SpotLight3D.new()
		beam.light_color = HEAD
		beam.light_energy = 0.0
		beam.spot_range = BEAM_RANGE
		beam.spot_angle = BEAM_ANGLE
		beam.shadow_enabled = false
		beam.position = Vector3(side * w * 0.33, head_y, l * 0.5 + 0.1)
		# A spotlight shines along its -Z: turned round to face the car's way, and tipped down to the road.
		beam.rotation = Vector3(-BEAM_TIP, PI, 0.0)
		add_child(beam)
		_beams.append(beam)


## Since 17 Dec 2026, the truck (`truck`), in grey: a cab at the front, its windscreen and side windows dark, a box behind
## it, a chassis under both and three axles; its lights as the car's, higher.
func _build_truck() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := width
	var l := length
	var cab_l := TRUCK_CAB.x
	var cab_top := TRUCK_CAB.y
	var floor_y := TRUCK_WHEEL + 0.25
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, floor_y - 0.15, 0)), Vector3(w * 0.9, 0.3, l), PAINT_DARK)
	var cab_z := l * 0.5 - cab_l * 0.5
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, (BODY.x + cab_top) * 0.5, cab_z)),
		Vector3(w, cab_top - BODY.x, cab_l), paint)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, cab_top - 0.5, l * 0.5 + 0.01)), Vector3(w * 0.86, 0.65, 0.04),
		GLASS)
	for side: float in [1.0, -1.0]:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(side * (w * 0.5 + 0.01), cab_top - 0.5, cab_z + cab_l * 0.15)),
			Vector3(0.04, 0.55, cab_l * 0.5), GLASS)
	var box_l := l - cab_l - 0.15
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, (floor_y + height) * 0.5, -l * 0.5 + box_l * 0.5)),
		Vector3(w, height - floor_y, box_l), TRUCK_BOX)
	for side: float in [1.0, -1.0]:
		for z: float in [cab_z, -l * 0.5 + 2.3, -l * 0.5 + 1.1]:
			var x := side * (w * 0.5 - 0.12)
			LowPoly.add_tube(st, [Vector3(x - side * 0.13, TRUCK_WHEEL, z), Vector3(x + side * 0.13, TRUCK_WHEEL, z)],
				[TRUCK_WHEEL, TRUCK_WHEEL], 8, LowPoly.solid(TYRE))
	var shell := MeshInstance3D.new()
	shell.name = "Body"
	shell.mesh = LowPoly.commit(st)
	add_child(shell)
	_lights(0.75, floor_y + 0.2)


func _lamp(at: Vector3, size: Vector3, color: Color) -> void:
	var lamp := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = color
	box.material = glow
	lamp.mesh = box
	lamp.position = at
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lamp)

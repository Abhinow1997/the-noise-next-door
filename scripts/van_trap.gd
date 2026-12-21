extends Node3D
## The carrier at the open gate, the city's finale's step 3 (CHANGE-BRIEF.md, revised 20 Dec 2026: "the city's finale's
## step 3 again, the open gate, a surprise in place of the trap"; the author, "i want a element of supirse where the
## user thinks he is safe and completes in ivading the catcher", and of Claude Code's ways, "The open gate", "Net, then
## the carrier" and "Carrier, slam, trombone"). Till then (the step built first, "what step 3 of the city's finale
## builds, the trap", not kept) it was a marshmallow trap, the carrier set down in the lane at the end of a trail.
##
## The catcher's given up and driven off, the east gate left open (dog_van.gd). Walking out through it, past the wall's
## line (dog_van.gd OUT_PAST), he's caught (`caught`): the keys held from that tick to the title, and the catcher out
## from round the corner, his net down on him (officer.gd `pounce`, NET_DOWN). NET_HOLD after it's down (`netted`), he's
## tipped into the carrier, set down beside him, its door at the catcher's end (eased from the catcher's hands over
## SET_EASE), and the door slams on him. With it the carrier hops, the beanie's knocked up off his head and lands back
## on it (worn_beanie.gd `knock`), the town's music stops dead (main.gd `city_music_stop`), a slam and a sad trombone,
## the catcher laughing (officer.gd `sprung`); CAUGHT_HOLD later the screen fades, and (till step 4 builds his tree)
## it's back to the title, the save left at Level 2.
##
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the catcher's fight can be lost: netted three times, caught, and the fight
## again") the carrier comes in the fight too: netted CAUGHT_AFTER times while he hunts him (officer.gd), he's caught for
## real (`caught_in_hunt`), the carrier set down where he stands, its door toward the catcher, and the door slammed on
## him as at the gate; the town on hold meanwhile (town_person.gd `on_hold`), so nobody else is after him; and the fade
## goes on to the fight again from the catcher's arrival (main.gd `finale_retry`), not to the ending.
##
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale", step 4, home at his tree; STORYBOARD.md panel 14) shut in,
## it hands on to the ending (main.gd `home_ending`), and the carrier comes again there (home_ending.gd): `home_at` sets
## it down shut by his tree, solid, him in it; `open_door` lifts its door open over DOOR_LIFT, for him to tumble out of
## it (`out_way`).
##
## One writer each: the carrier and its door, this script, which places the carrier in front of the catcher as he sets
## it down (it reads where he is). He's placed in it by player.gd (`place`, asked here). The catcher is placed by
## officer.gd. It decides that he's caught and when he's shut in, and holds the keys from then on.

const Town := preload("res://scripts/town.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")

## The carrier's size: long (its local x, its door at -x), wide (z), high; its walls.
const CARRIER := Vector3(1.0, 0.75, 0.7)
const WALL := 0.04
## Where it's set down: its middle this far out past the wall's line, along the wall, level with where he was caught, its
## door at the catcher's end; his middle in it this far in from its middle toward its door, facing its back. Its back
## wall is solid BACK_THICK in from its back.
const CARRIER_OUT := 0.75
const IN_AT := 0.1
const BACK_THICK := 0.15
## Netted, how long the net holds him before he's tipped in; the carrier eased from the catcher's hands to the ground
## over the last SET_EASE of it, from this far ahead of him (m) and up.
const NET_HOLD := 0.8
const SET_EASE := 0.4
const CARRY_AHEAD := 0.7
const CARRY_UP := 0.35
## The door, hinged along the top of the carrier's door end: open to DOOR_OPEN (radians), slammed shut over SLAM; the
## carrier's hop as it does.
const DOOR_OPEN := 1.35
const SLAM := 0.12
const HOP := 0.12
const HOP_TIME := 0.3
## Since 20 Dec 2026, home at his tree: the door lifted open by the camper's hand, over his kneel's frames 30 to 40.
const DOOR_LIFT := 0.4
## Shut in: how long before the screen fades, the fade, and black before the ending (before the title, till step 4).
const CAUGHT_HOLD := 2.5
const CAUGHT_FADE := 1.5
const BLACK_HOLD := 1.0
const SLAM_SOUND := "res://assets/audio/sfx/carrier-slam.wav"
const TROMBONE_SOUND := "res://assets/audio/sfx/sad-trombone.wav"
const SLAM_DB := -2.0
const TROMBONE_DB := -4.0
const TROMBONE_AFTER := 0.35
## Its colours: a grey plastic shell, a dark wire door, the van's paw (dog_van.gd PAW).
const SHELL := Color("8b939c")
const SHELL_DARK := Color("5d646c")
const WIRE := Color("2a2e33")
const PAW := Color("2f5d7c")

## In the van; caught (the net on its way down); netted; the carrier on its way down; shut in. Since 20 Dec 2026, home at
## his tree: shut by it, its door being lifted, open.
enum Stage { IN_VAN, CAUGHT, NETTED, SET, SHUT, HOME, OPENING, OPENED, CARRIED }

## Set before it's added (dog_van.gd).
var player: CharacterBody3D
var officer: CharacterBody3D
var level: Node
var stage := Stage.IN_VAN
## Where he was caught, and where the carrier's set down (its door toward the catcher).
var caught_at := Vector3.ZERO
var spot := Transform3D()
## The log the tests read: [physics tick, what].
var events: Array = []
var tick := 0
var clock := 0.0

var carrier: Node3D
var door: Node3D
var bodies: StaticBody3D
var door_body: StaticBody3D

var _netted_at := -1.0
var _set_from := Transform3D()
var _set_t := -1.0
var _shut_at := -1.0
var _ending := false
var _open_at := -1.0
## Since 20 Dec 2026: caught in the fight, not at the gate: its fade goes on to the fight again; and the town held.
var retry := false
var _held_town := false
var _fade: ColorRect
var _slam: AudioStreamPlayer3D
var _trombone: AudioStreamPlayer3D


func _ready() -> void:
	name = "VanTrap"
	_build_carrier()
	_build_sounds()
	_build_fade()
	carrier.visible = false
	_solid(false)


## He's out past the wall's line (dog_van.gd): the keys held, and the catcher out from round the corner with his net.
func caught(at: Vector3) -> void:
	if stage != Stage.IN_VAN:
		return
	stage = Stage.CAUGHT
	caught_at = Vector3(at.x, 0.0, at.z)
	player.set("keys_held", true)
	player.velocity = Vector3.ZERO
	events.append([tick, "caught"])
	if officer and officer.has_method("pounce"):
		officer.pounce(caught_at)


## The catcher's net's down on him (officer.gd): NET_HOLD from now he's tipped into the carrier.
func netted() -> void:
	if stage != Stage.CAUGHT:
		return
	stage = Stage.NETTED
	_netted_at = clock
	# The carrier's spot: beside him, out past the wall's line, its door toward the catcher, who's along the wall from
	# him.
	var from: Vector3 = officer.global_position if officer else caught_at + Vector3.FORWARD
	var door_way := Vector3(0.0, 0.0, signf(from.z - caught_at.z) if absf(from.z - caught_at.z) > 0.01 else -1.0)
	var turn := Basis(Vector3.UP, atan2(door_way.z, -door_way.x))
	spot = Transform3D(turn, Vector3(Town.EAST_WALL + CARRIER_OUT, 0.0, caught_at.z))
	events.append([tick, "netted"])


## Since 20 Dec 2026: netted CAUGHT_AFTER times in the fight (officer.gd `_catch_for_real`), his net held down on him:
## the keys held and the town on hold from now; NET_HOLD from now he's tipped into the carrier, set down where he stands,
## its door toward the catcher, as at the gate (`netted`). Its fade then goes on to the fight again (`_end`).
func caught_in_hunt(at: Vector3) -> void:
	if stage != Stage.IN_VAN:
		return
	stage = Stage.NETTED
	retry = true
	caught_at = Vector3(at.x, 0.0, at.z)
	_netted_at = clock
	player.set("keys_held", true)
	player.velocity = Vector3.ZERO
	TownPerson.on_hold = true
	_held_town = true
	var from: Vector3 = officer.global_position if officer else caught_at + Vector3.FORWARD
	var door_way := Vector3(from.x - caught_at.x, 0.0, from.z - caught_at.z)
	door_way = door_way.normalized() if door_way.length() > 0.01 else Vector3.FORWARD
	# Its middle set so that where he goes in it (`in_spot`) is where he stands.
	spot = Transform3D(Basis(Vector3.UP, atan2(door_way.z, -door_way.x)), caught_at - door_way * IN_AT)
	events.append([tick, "caught in the fight"])


## The hold is static (town_person.gd `on_hold`): let go of with the level, so the fight again isn't held.
func _exit_tree() -> void:
	if _held_town:
		TownPerson.on_hold = false


## Where he goes in it, and the way he faces there (toward its back).
func in_spot() -> Vector3:
	return spot * Vector3(-IN_AT, 0.0, 0.0)


func in_way() -> Vector3:
	return spot.basis * Vector3.RIGHT


func _physics_process(delta: float) -> void:
	tick += 1
	clock += delta
	if stage == Stage.NETTED and clock - _netted_at >= NET_HOLD - SET_EASE - 0.0001:
		_set_down()
	if _set_t >= 0.0:
		_set_t += delta
		var k := smoothstep(0.0, 1.0, clampf(_set_t / SET_EASE, 0.0, 1.0))
		carrier.global_transform = _set_from.interpolate_with(spot, k)
		if _set_t >= SET_EASE - 0.0001:
			_set_t = -1.0
			carrier.global_transform = spot
			_shut()
	if stage == Stage.SHUT:
		_shut_tick()
	if stage == Stage.CARRIED and is_instance_valid(_holder):
		# Since 20 Dec 2026, home at his tree: carried in front of the camper, across him, as at the gate.
		var ahead := _holder.global_basis.z
		ahead.y = 0.0
		ahead = ahead.normalized() if ahead.length() > 0.01 else Vector3.FORWARD
		carrier.global_transform = Transform3D(Basis(Vector3.UP, atan2(ahead.x, ahead.z)),
			_holder.global_position + ahead * CARRY_AHEAD + Vector3.UP * CARRY_UP)
	if stage == Stage.OPENING:
		var k := clampf((clock - _open_at) / DOOR_LIFT, 0.0, 1.0)
		door.rotation.z = -DOOR_OPEN * smoothstep(0.0, 1.0, k)
		if k >= 1.0:
			stage = Stage.OPENED
			events.append([tick, "the door open"])


## Since 20 Dec 2026, home at his tree (home_ending.gd): set down at `at`, its door shut, solid, the door too.
func home_at(at: Transform3D) -> void:
	spot = at
	carrier.global_transform = at
	carrier.visible = true
	door.rotation.z = 0.0
	_solid(true)
	door_body.collision_layer = 1
	stage = Stage.HOME
	events.append([tick, "by his tree"])


## Since 20 Dec 2026: the door lifted open, over DOOR_LIFT, the camper's hand on it; not solid from now.
func open_door() -> void:
	if stage != Stage.HOME:
		return
	stage = Stage.OPENING
	_open_at = clock
	door_body.collision_layer = 0
	events.append([tick, "the door opening"])


## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the beanie given back at his tree"): picked up by `holder` and carried in front
## of him, not solid; then stowed in the van with him (`stow`).
var _holder: Node3D


func carry_by(holder: Node3D) -> void:
	_holder = holder
	_solid(false)
	door_body.collision_layer = 0
	stage = Stage.CARRIED
	events.append([tick, "picked up"])


func stow() -> void:
	_holder = null
	carrier.visible = false
	stage = Stage.IN_VAN
	events.append([tick, "in the van"])


## The way out of it, out of its door (the way in's back).
func out_way() -> Vector3:
	return -in_way()


## The carrier out of the catcher's hands, in front of him, across him, its door open: eased down beside him.
func _set_down() -> void:
	stage = Stage.SET
	var ahead: Vector3 = officer.global_basis.z if officer else Vector3.FORWARD
	ahead.y = 0.0
	ahead = ahead.normalized() if ahead.length() > 0.01 else Vector3.FORWARD
	var at: Vector3 = (officer.global_position if officer else caught_at) + ahead * CARRY_AHEAD + Vector3.UP * CARRY_UP
	_set_from = Transform3D(Basis(Vector3.UP, atan2(ahead.x, ahead.z)), at)
	carrier.global_transform = _set_from
	carrier.visible = true
	door.rotation.z = -DOOR_OPEN
	_set_t = 0.0
	events.append([tick, "the carrier"])


## Tipped into it, the door slammed on him: shut in.
func _shut() -> void:
	stage = Stage.SHUT
	_shut_at = clock
	player.set("keys_held", true)
	player.place(in_spot())
	var way := in_way()
	player.rotation.y = atan2(-way.x, -way.z)
	player.velocity = Vector3.ZERO
	_solid(true)
	door_body.collision_layer = 1
	var beanie: Node = player.model.mouth.get_node_or_null("WornBeanie")
	if beanie and beanie.has_method("knock"):
		beanie.knock()
	if level and level.has_method("city_music_stop"):
		level.city_music_stop()
	if _slam:
		_slam.global_position = spot.origin + Vector3.UP * 0.4
		_slam.play()
	if officer and officer.has_method("sprung"):
		officer.sprung()
	events.append([tick, "shut in"])


func _shut_tick() -> void:
	var t := clock - _shut_at
	door.rotation.z = -DOOR_OPEN * (1.0 - clampf(t / SLAM, 0.0, 1.0))
	var k := clampf(t / HOP_TIME, 0.0, 1.0)
	carrier.global_position = spot.origin + Vector3.UP * HOP * 4.0 * k * (1.0 - k)
	if _trombone and not _trombone.playing and t >= TROMBONE_AFTER and t < TROMBONE_AFTER + 0.1:
		_trombone.global_position = spot.origin + Vector3.UP * 1.0
		_trombone.play()
		events.append([tick, "trombone"])
	if not _ending and t >= CAUGHT_HOLD:
		_ending = true
		events.append([tick, "the fade"])
		var tween := create_tween()
		tween.tween_property(_fade, "color:a", 1.0, CAUGHT_FADE)
		tween.tween_interval(BLACK_HOLD)
		tween.tween_callback(_end)


## Since 20 Dec 2026 (step 4): on to the ending at his tree (main.gd `home_ending`); till then, back to the title, as
## Level 1's end. The save's left at Level 2 either way.
func _end() -> void:
	events.append([tick, "the end"])
	if retry and level and level.has_method("finale_retry"):
		# Since 20 Dec 2026 ("the catcher's fight, read his swings"): the round he lost in again.
		level.finale_retry(int(officer.get("fight_round")) if officer else 0)
	elif level and level.has_method("home_ending"):
		level.home_ending()
	elif level and level.has_method("finale_over"):
		level.finale_over()


# --- The carrier -----------------------------------------------------------------------------------------------------

## A plastic pet carrier: its shell (top, back and sides) a shade darker underneath, vents along its sides, the van's
## paw on each side, a carry handle on its top, a wire door at its door end (its local -x) hinged along its top.
func _build_carrier() -> void:
	carrier = Node3D.new()
	carrier.name = "Carrier"
	add_child(carrier)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := CARRIER * 0.5
	# Its floor, top, back and sides.
	_box(st, Vector3(0.0, WALL * 0.5, 0.0), Vector3(CARRIER.x, WALL, CARRIER.z), SHELL_DARK)
	_box(st, Vector3(0.0, CARRIER.y - WALL * 0.5, 0.0), Vector3(CARRIER.x, WALL, CARRIER.z), SHELL)
	_box(st, Vector3(half.x - WALL * 0.5, half.y, 0.0), Vector3(WALL, CARRIER.y, CARRIER.z), SHELL)
	for side: float in [1.0, -1.0]:
		_box(st, Vector3(0.0, half.y, side * (half.z - WALL * 0.5)), Vector3(CARRIER.x, CARRIER.y, WALL), SHELL)
		# A seam round its middle, and three vents along its back half.
		_box(st, Vector3(0.0, half.y, side * (half.z + 0.002)), Vector3(CARRIER.x, 0.035, 0.004), SHELL_DARK)
		for v in 3:
			_box(st, Vector3(0.12 + v * 0.11, half.y + 0.16, side * (half.z + 0.003)), Vector3(0.05, 0.12, 0.004),
				WIRE)
		# The van's paw on each side, toward its door.
		var pad := Vector3(-0.18, half.y - 0.08, side * (half.z + 0.004))
		LowPoly.add_tube(st, [pad, pad + Vector3(0.0, 0.0, side * 0.004)], [0.075, 0.075], 10, LowPoly.solid(PAW))
		for toe: Vector2 in [Vector2(-0.085, 0.07), Vector2(-0.03, 0.11), Vector2(0.03, 0.11), Vector2(0.085, 0.07)]:
			var at := pad + Vector3(toe.x, toe.y, 0.0)
			LowPoly.add_tube(st, [at, at + Vector3(0.0, 0.0, side * 0.004)], [0.026, 0.026], 8, LowPoly.solid(PAW))
	# Its handle.
	_box(st, Vector3(0.0, CARRIER.y + 0.05, 0.0), Vector3(0.36, 0.03, 0.05), SHELL_DARK)
	for end: float in [1.0, -1.0]:
		_box(st, Vector3(end * 0.17, CARRIER.y + 0.025, 0.0), Vector3(0.03, 0.05, 0.05), SHELL_DARK)
	var shell := MeshInstance3D.new()
	shell.name = "Shell"
	shell.mesh = LowPoly.commit(st)
	carrier.add_child(shell)
	# The door: a wire grid in a frame, hinged along the top of its west end, turning about z.
	door = Node3D.new()
	door.name = "Door"
	door.position = Vector3(-half.x, CARRIER.y, 0.0)
	carrier.add_child(door)
	var dt := SurfaceTool.new()
	dt.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := CARRIER.y - WALL
	for side: float in [1.0, -1.0]:
		_box(dt, Vector3(0.0, -h * 0.5, side * (half.z - 0.02)), Vector3(0.025, h, 0.025), WIRE)
	_box(dt, Vector3(0.0, -0.0125, 0.0), Vector3(0.025, 0.025, CARRIER.z - 0.02), WIRE)
	_box(dt, Vector3(0.0, -h + 0.0125, 0.0), Vector3(0.025, 0.025, CARRIER.z - 0.02), WIRE)
	for b in 5:
		var z := lerpf(-half.z + 0.1, half.z - 0.1, b / 4.0)
		_box(dt, Vector3(0.0, -h * 0.5, z), Vector3(0.012, h, 0.012), WIRE)
	for b in 3:
		_box(dt, Vector3(0.0, -h * (b + 1) / 4.0, 0.0), Vector3(0.012, 0.012, CARRIER.z - 0.04), WIRE)
	var grid := MeshInstance3D.new()
	grid.name = "Grid"
	grid.mesh = LowPoly.commit(dt)
	door.add_child(grid)
	door.rotation.z = -DOOR_OPEN
	# Solid: its floor, top, back and sides on layer 1, so he goes in only by its door; the door solid once it's shut.
	bodies = StaticBody3D.new()
	bodies.name = "CarrierBody"
	bodies.collision_mask = 0
	carrier.add_child(bodies)
	_shape(bodies, Vector3(0.0, CARRIER.y - WALL * 0.5, 0.0), Vector3(CARRIER.x, WALL, CARRIER.z))
	_shape(bodies, Vector3(half.x - (WALL + BACK_THICK) * 0.5, half.y, 0.0), Vector3(WALL + BACK_THICK, CARRIER.y,
		CARRIER.z))
	for side: float in [1.0, -1.0]:
		_shape(bodies, Vector3(0.0, half.y, side * (half.z - WALL * 0.5)), Vector3(CARRIER.x, CARRIER.y, WALL))
	door_body = StaticBody3D.new()
	door_body.name = "DoorBody"
	door_body.collision_mask = 0
	door_body.collision_layer = 0
	carrier.add_child(door_body)
	_shape(door_body, Vector3(-half.x - 0.02, half.y, 0.0), Vector3(0.04, CARRIER.y, CARRIER.z))


func _solid(on: bool) -> void:
	bodies.collision_layer = 1 if on else 0


# --- Its sounds and the fade -----------------------------------------------------------------------------------------

func _build_sounds() -> void:
	if ResourceLoader.exists(SLAM_SOUND):
		_slam = AudioStreamPlayer3D.new()
		_slam.stream = load(SLAM_SOUND)
		_slam.bus = "SFX"
		_slam.volume_db = SLAM_DB
		add_child(_slam)
	if ResourceLoader.exists(TROMBONE_SOUND):
		_trombone = AudioStreamPlayer3D.new()
		_trombone.stream = load(TROMBONE_SOUND)
		_trombone.bus = "SFX"
		_trombone.volume_db = TROMBONE_DB
		add_child(_trombone)


func _build_fade() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)


func _box(st: SurfaceTool, at: Vector3, size: Vector3, color: Color) -> void:
	LowPoly.add_box(st, Transform3D(Basis(), at), size, color)


func _shape(body: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	col.position = at
	body.add_child(col)

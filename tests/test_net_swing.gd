extends SceneTree
## Level 2's catcher swinging his net (CHANGE-BRIEF.md, revised 20 Dec 2026: "the catcher swings his net, and he dodges
## it"; the author, of Claude Code's ideas for the net, "Dodge his swing"), through the real game from F1's "The van: at
## the gate", with real input (the keys as input events), the traffic and the arrival held off. It checks:
##   - his two new clips on the camper's rig: `swing` (1 s, once) and `tug` (1 s, looping);
##   - standing in his torch's beam: he comes after him, and within SWING_FROM he swings: a ring NET_R round on the
##     ground where he stood, in his `swing`, a "!" over him;
##   - the ring shows WIND before the net lands; staying put in it, he's netted as it lands: leapt away west, the beanie
##     on his head; the net's hoop on the ring;
##   - again, running out of the ring as it shows, Shift held (since 20 Dec 2026 it follows his feet for RING_FOLLOW,
##     then freezes): the net lands and sticks, its hoop on the ring, the ring gone; he's
##     in his `tug`, his torch down, seeing nothing, his cone off the ground, no "!";
##   - while he tugs, walking right past him, within his reach: not seen, not caught;
##   - STUCK after it landed, he's free, and walks back to his post; his net upright again in his hand.
## Run it from the project folder:
##   bash scripts/run-test.sh test_net_swing.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 20 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const Dogs := preload("res://scripts/dogs.gd")
const Officer := preload("res://scripts/officer.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const S := TownPerson.State

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## How far ahead of his post, along his sweep's middle, he's put to be seen; how near the hoop must land to the ring's
## middle; how much more than the carried tilt counts as upright again.
const AHEAD := 4.0
const HOOP_NEAR := 0.12
const UPRIGHT_SLACK := 1.0

var level: Node
var player: Player
var off: Officer
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's catcher's net swing: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame


func _secs(s: float) -> int:
	return int(round(s * Engine.physics_ticks_per_second))


func _until(cond: Callable, most: float) -> bool:
	for i in _secs(most):
		if cond.call():
			return true
		await physics_frame
	return cond.call()


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _press_strength(action: String, strength: float) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	ev.strength = strength
	Input.parse_input_event(ev)


func _move(way: Vector2) -> void:
	for action: String in MOVES:
		_event(action, false)
	if way == Vector2.ZERO:
		return
	var keys := Vector3(way.x, 0.0, way.y).normalized().rotated(Vector3.UP, -level.camera.global_rotation.y)
	if keys.x > 0.01:
		_press_strength("move_right", keys.x)
	elif keys.x < -0.01:
		_press_strength("move_left", -keys.x)
	if keys.z > 0.01:
		_press_strength("move_back", keys.z)
	elif keys.z < -0.01:
		_press_strength("move_forward", -keys.z)


func _stand(at: Vector2, toward: Vector2) -> void:
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(3)


func _settled() -> bool:
	return off.state == S.JOB and off.at(off.POST) and not off.returning and off.rest_left <= 0.0


func _logged(what: String, after := 0) -> int:
	for e: Array in off.swing_log:
		if e[1] == what and int(e[0]) > after:
			return int(e[0])
	return -1


## The net's hoop's middle, where it is now.
func _hoop() -> Vector3:
	return off.net.global_transform * Vector3(0.0, Officer.NET_POLE - Officer.NET_GRIP + Officer.HOOP_R, 0.0)


## How high the hoop's far rim is: on the ground, as it lands.
func _rim() -> float:
	return (off.net.global_transform * Vector3(0.0, Officer.NET_POLE - Officer.NET_GRIP + 2.0 * Officer.HOOP_R, 0.0)).y


func _tilt() -> float:
	return rad_to_deg(off.net.global_transform.basis.y.normalized().angle_to(Vector3.UP))


## Puts him in the catcher's beam AHEAD of his post, standing, and waits for the swing: the tick it started.
func _swing_at_him() -> int:
	var mid: float = off.sweep_middle()
	var ahead := Vector2(Officer.POST.x, Officer.POST.z) + Vector2(sin(mid), cos(mid)) * AHEAD
	await _stand(ahead, Vector2(Officer.POST.x, Officer.POST.z))
	var before: int = off.swing_log.size()
	await _until(func(): return off.swing_log.size() > before, Officer.SWEEP_TIME + 6.0)
	return int(off.swing_log[before][0]) if off.swing_log.size() > before else -1


func _run() -> void:
	Highway.held_off = true
	CityArrival.held_off = true
	# Since 20 Dec 2026 (the city's finale, step 2): it measures his post, his sweep and his swing, so he's held off
	# hunting (officer.gd `hunt_held_off`): after the arrival he stands guard at his post, as before.
	Officer.hunt_held_off = true
	DevMenu._next = "van"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	player = level.get("player")
	off = level.get("officer")
	if off == null or off.anim == null:
		_check("F1's van point builds the catcher", false, off)
		_finish()
		return

	# --- His clips ---
	var sw: Animation = off.anim.get_animation("swing") if off.anim.has_animation("swing") else null
	var tg: Animation = off.anim.get_animation("tug") if off.anim.has_animation("tug") else null
	_check("his two new clips on the camper's rig: swing (1 s, once) and tug (1 s, looping)", sw != null and tg != null
		and is_equal_approx(sw.length, 1.0) and sw.loop_mode == Animation.LOOP_NONE and is_equal_approx(tg.length, 1.0)
		and tg.loop_mode == Animation.LOOP_LINEAR, [sw.length if sw else -1.0, sw.loop_mode if sw else -1,
		tg.length if tg else -1.0, tg.loop_mode if tg else -1])

	await _until(_settled, 40.0)
	print("  his post %s, he swings from %.2f m off the ring's middle" % [Officer.POST, Officer.stand_off()])

	# --- Standing still: netted ---
	var stood := player.global_position
	var start := await _swing_at_him()
	await _wait(1)
	var ring_ok: bool = off.ring.visible and _v2(off.ring.global_position).distance_to(_v2(off.ring_at)) < 0.01 \
		and _v2(off.ring_at).distance_to(_v2(player.global_position)) < 0.3
	stood = player.global_position
	_check("standing in his torch's beam %.0f m off: he comes after him, and within %.1f m he swings: a ring %.2f m round "
		% [AHEAD, Officer.SWING_FROM, Officer.NET_R] + "on the ground where he stands, in his swing, a \"!\" over him",
		start > 0 and ring_ok and off.anim.assigned_animation == "swing" and off.alert_mark(),
		"swing at tick %d, ring at %s, he at %s" % [start, off.ring_at, stood])
	var catches: int = off.catches
	var landed := await _until(func(): return _logged("netted") > 0 or _logged("missed") > 0, Officer.WIND + 0.5)
	var at := _logged("netted")
	await _wait(1)
	await process_frame
	var hoop_off := _v2(_hoop()).distance_to(_v2(off.ring_at))
	var rim := _rim()
	_check("the ring shows %.1f s before the net lands" % Officer.WIND, landed and at > 0
		and absi(at - start - _secs(Officer.WIND)) <= 1, "landed %d ticks after the swing" % (at - start))
	await _until(func(): return not player.is_hopping(), 2.0)
	var beanie: Node3D = player.model.mouth.get_node_or_null("WornBeanie")
	_check("staying put in it, he's netted as it lands: leapt away west, the beanie on his head, the ring gone",
		off.catches == catches + 1 and player.global_position.x < stood.x - 0.5 and beanie != null
		and beanie.is_inside_tree() and not off.ring.visible, "from %s to %s" % [stood, player.global_position])
	_check("as it lands, the net's hoop on the ring (within %.2f m of its middle), its far rim on the ground" % HOOP_NEAR,
		hoop_off < HOOP_NEAR and absf(rim) < 0.03, "%.3f m off, its rim %.3f m up" % [hoop_off, rim])

	# --- Stepping out of the ring: it sticks ---
	await _until(_settled, 30.0)
	start = await _swing_at_him()
	# Since 20 Dec 2026 the ring follows his feet for RING_FOLLOW, then freezes: he runs out of it as it shows, Shift held.
	var side := Vector2(0.0, 1.0)
	_event("run", true)
	_move(side)
	await _until(func(): return _logged("missed", start) > 0 or _logged("netted", start) > 0, Officer.WIND + 0.5)
	_move(Vector2.ZERO)
	_event("run", false)
	var miss := _logged("missed", start)
	var out_by := _v2(player.global_position).distance_to(_v2(off.ring_at))
	await _wait(1)
	await process_frame
	hoop_off = _v2(_hoop()).distance_to(_v2(off.ring_at))
	rim = _rim()
	_check("running out of the ring as it shows, Shift held: the net lands %.1f s on and sticks, its hoop on the ring, the ring gone,"
		% Officer.WIND + " him not caught", miss > 0 and absi(miss - start - _secs(Officer.WIND)) <= 1 and out_by > Officer.NET_R
		and hoop_off < HOOP_NEAR and absf(rim) < 0.03 and not off.ring.visible and off.catches == catches + 1,
		"out %.2f m from the ring's middle, the hoop %.3f m off it, its rim %.3f m up" % [out_by, hoop_off, rim])
	await _wait(_secs(0.3))
	_check("he tugs at it (tug), his torch down: seeing nothing, his cone off the ground, no \"!\"",
		off.anim.assigned_animation == "tug" and off.eyes.blind and not off.eyes._cone.visible and not off.alert_mark()
		and is_equal_approx(off.torch.rotation.x, -Officer.TORCH_DOWN), "clip %s, blind %s, cone shown %s, mark %s"
		% [off.anim.assigned_animation, off.eyes.blind, off.eyes._cone.visible, off.alert_mark()])

	# --- Walking right past him as he tugs ---
	var past_from := Vector2(off.global_position.x - 0.8, off.global_position.z - 1.6)
	await _stand(past_from, past_from + Vector2(0.0, 1.0))
	var nearest := INF
	var seen := false
	_move(Vector2(0.0, 1.0))
	for i in _secs(1.2):
		await physics_frame
		nearest = minf(nearest, _v2(player.global_position).distance_to(_v2(off.global_position)))
		seen = seen or off.eyes.seeing
	_move(Vector2.ZERO)
	_check("while he tugs, walking right past him (%.2f m from him at the nearest, inside his reach): not seen, not "
		% nearest + "caught", nearest < TownPerson.REACH and not seen and off.catches == catches + 1
		and off.swing == Officer.Swing.STUCK, "seen %s, catches %d, swing %d" % [seen, off.catches, off.swing])

	# --- Free ---
	await _until(func(): return _logged("free", miss) > 0, Officer.STUCK + 1.0)
	var free := _logged("free", miss)
	_check("%.1f s after it landed he's free, and walks back to his post" % Officer.STUCK, free > 0
		and absi(free - miss - _secs(Officer.STUCK)) <= 1 and off.state == S.JOB and off.returning,
		"free %d ticks after it landed, state %d, returning %s" % [free - miss, off.state, off.returning])
	await _wait(_secs(0.5))
	await process_frame
	var carried := rad_to_deg(Vector3.UP.angle_to(Basis.from_euler(Officer.NET_TIP).y))
	_check("half a second on, his net upright again in his hand (%.0f° off upright, as he carries it)" % carried,
		_tilt() < carried + UPRIGHT_SLACK and not off.eyes.blind, "%.1f° off upright" % _tilt())
	print("  swing log: %s" % [off.swing_log])
	_finish()


func _finish() -> void:
	for action: String in MOVES + ["grab", "sneak", "run"]:
		_event(action, false)
	Highway.held_off = false
	CityArrival.held_off = false
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

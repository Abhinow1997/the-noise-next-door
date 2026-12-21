extends SceneTree
## Level 2's finale, step 3 again: the open gate (CHANGE-BRIEF.md, revised 20 Dec 2026: "the city's finale's step 3
## again, the open gate, a surprise in place of the trap"; till then "what step 3 of the city's finale builds, the
## trap", the marshmallow trap, which this test checked first), through the real game from F1's points, the traffic and
## the city's arrival held off. It checks:
##   - F1's "The gate: open": the van gone, the gate open, the catcher given up and in the van round the corner, out of
##     sight, task 8 ticked, the keys his;
##   - from it, walking out through the gateway's south part: the catcher out from the south corner, the net on him;
##   - from F1's "The van: at the gate", every round won (G1; three dodges till "the catcher's fight, read his swings"): he's given up, stamps, scratches his head (`confused`) for
##     SLUMP and walks out to the gateway, into the van, after nobody all the while;
##   - the cutscene (G2): on that tick the keys held and the town on hold, the camera eased over to the van; it drives
##     off down the strip, gathering speed, its engine playing and fading, its light bar dark, drawn only, out of sight
##     by DRIVE_OFF; the gate left open; the camera eased back to him and the keys his;
##   - safe (G3): the music up SWELL_DB over SWELL_IN, and the TO DO page up on its own once, everything on it crossed
##     off, then away PAGE_UP later;
##   - the gate open (G4) and the catch (G5): walking out through it, on the tick his middle's OUT_PAST past the wall's
##     line, the keys held and the catcher out from round the corner nearer him, a "!" over him, the ring on him; his net
##     down on him NET_DOWN later, netted where he stands, no leap away;
##   - shut in (G6): NET_HOLD later, the carrier out of the catcher's hands as he bends, he's in it, its door at the
##     catcher's end slammed shut within SLAM and solid, the carrier's hop; the beanie knocked up and back on; the music
##     stopped dead, the slam, the trombone TROMBONE_AFTER on; the catcher laughing; the move keys don't move him;
##   - the end (G7): CAUGHT_HOLD on the fade, black, then the title, the save left at Level 2. Since step 4 (20 Dec 2026),
##     on to the ending at his tree (home_ending.gd, main.gd `home_ending`) in place of the title; test_home.gd checks it.
## Run it from the project folder:
##   bash scripts/run-test.sh test_trap.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 20 Dec 2026, for the trap; rewritten for the open gate the same day.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const DogVan := preload("res://scripts/dog_van.gd")
const VanTrap := preload("res://scripts/van_trap.gd")
const Officer := preload("res://scripts/officer.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const Town := preload("res://scripts/town.gd")
const GameSave := preload("res://scripts/game_save.gd")
const Player := preload("res://scripts/player.gd")
const Main := preload("res://scripts/main.gd")

const S := TownPerson.State
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
const LANE_Z := -1.0
## Where he walks out through the gateway from: its north part (the catcher from HIDE_AT) and its south part (from
## HIDE_SOUTH).
const OUT_NORTH := Vector3(93.3, 0.02, -3.0)
const OUT_SOUTH := Vector3(93.3, 0.02, 1.0)

var level: Node
var player: Player
var tasks: RefCounted
var van: DogVan
var trap: VanTrap
var off: Officer
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's finale, the open gate: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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


func _load(point: String) -> void:
	Highway.held_off = true
	# Since 20 Dec 2026 ("the catcher's fight, read his swings", piece 2): it measures the fight's other parts, so
	# every swing a slam (officer.gd `slams_only`); test_fight.gd checks the kinds.
	Officer.slams_only = true
	CityArrival.held_off = true
	DevMenu._next = point
	if level and is_instance_valid(level):
		level.queue_free()
		await _wait(5)
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	player = level.get("player")
	tasks = level.get("tasks")
	van = level.get("van")
	trap = van.trap
	off = level.get("officer")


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


## Him at `at`, facing `toward`.
func _stand(at: Vector3, toward: Vector3) -> void:
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(Vector3(at.x, 0.02, at.z))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.z - at.z))
	player.velocity = Vector3.ZERO
	await _wait(5)


func _press_e() -> void:
	_event("grab", true)
	await _wait(2)
	_event("grab", false)


func _logged(what: String, after: int) -> int:
	for i in range(after, off.swing_log.size()):
		if String(off.swing_log[i][1]) == what:
			return i
	return -1


func _free() -> bool:
	return off.hunting and off.state == S.JOB and not off.returning and off.rest_left <= 0.0 \
		and off.swing == Officer.Swing.NONE


## As test_hunt.gd: put him 4 m west of the catcher, and out of the ring as it shows.
func _dodge() -> bool:
	await _until(_free, 8.0)
	await _stand(Vector3(off.global_position.x - 4.0, 0.02, LANE_Z), off.global_position)
	var before: int = off.swing_log.size()
	await _until(func(): return _logged("swing", before) >= 0, 10.0)
	var i := _logged("swing", before)
	if i < 0:
		return false
	# Since 20 Dec 2026 the ring follows his feet for RING_FOLLOW, then freezes: as a player dodges it, running across
	# the lane as it shows, Shift held.
	_event("run", true)
	_move(Vector2(0.0, 1.0))
	await _until(func(): return _logged("missed", i) >= 0 or _logged("netted", i) >= 0, Officer.WIND + 0.5)
	_move(Vector2.ZERO)
	_event("run", false)
	await _wait(2)
	return _logged("missed", i) >= 0


## The tick of the last `what` in `log` (the arrival's camera and the drive off's share their names).
func _last_tick(log: Array, what: String) -> int:
	for i in range(log.size() - 1, -1, -1):
		if String(log[i][1]) == what:
			return int(log[i][0])
	return -1


func _event_tick(log: Array, what: String) -> int:
	for e: Array in log:
		if String(e[1]) == what:
			return int(e[0])
	return -1


## Walks him east out through the gateway from `from` till he's caught, or `most` seconds; the tick he's caught on.
func _walk_out(from: Vector3, most: float) -> int:
	await _stand(from, from + Vector3(1.0, 0.0, 0.0))
	_move(Vector2(1.0, 0.0))
	await _until(func(): return trap.stage != VanTrap.Stage.IN_VAN, most)
	_move(Vector2.ZERO)
	return _event_tick(trap.events, "caught")


## Him in the carrier: his middle between its door and its back wall, and between its sides.
func _in_carrier() -> bool:
	var local := trap.carrier.global_transform.affine_inverse() * player.global_position
	var half := VanTrap.CARRIER * 0.5
	return local.x > -half.x and local.x < half.x - VanTrap.BACK_THICK - VanTrap.WALL and absf(local.z) < half.z \
		- VanTrap.WALL


func _run() -> void:
	var save_before := GameSave.level()

	# --- F1's "The gate: open" ---
	await _load("gate")
	await _wait(3)
	var gate_open: bool = van.gate.collision_layer == 0 and not van.gate.transform.basis.is_equal_approx(Basis())
	_check("F1's \"The gate: open\": the van gone, the gate open, the catcher given up and in the van round the corner, out "
		+ "of sight, task 8 ticked, the keys his", van.phase == DogVan.Phase.GONE and not van.van.visible
		and van.under.collision_layer == 0 and gate_open and off.gave_up and off.in_van and off.inside
		and _v2(off.global_position).distance_to(_v2(Officer.HIDE_AT)) < 0.05 and tasks.is_done("van")
		and not player.keys_held, "phase %d, van shown %s, gate open %s, gave up %s, in the van %s, at %s, task 8 %s, "
		% [van.phase, van.van.visible, gate_open, off.gave_up, off.in_van, off.global_position, tasks.is_done("van")]
		+ "keys held %s" % player.keys_held)

	# --- Out through its south part: from the south corner ---
	var caught_s := await _walk_out(OUT_SOUTH, 6.0)
	var from_s := off.global_position
	await _until(func(): return _logged("netted", 0) >= 0, Officer.NET_DOWN + 0.5)
	var netted_s: int = off.swing_log[_logged("netted", 0)][0] if _logged("netted", 0) >= 0 else -1
	var ring_s := _v2(off.hoop_at()).distance_to(_v2(trap.caught_at))
	_check("F1's gate, out through its south part: the catcher out from the south corner, his net down on him",
		caught_s >= 0 and _v2(from_s).distance_to(_v2(Officer.HIDE_SOUTH)) < 0.6 and netted_s >= 0 and ring_s < 0.05,
		"caught %s, he came from %s, netted %s, the hoop %.3f m from him" % [caught_s >= 0, from_s, netted_s >= 0, ring_s])

	# --- From F1's "The van: at the gate": every round won, and he gives up (G1). Since 20 Dec 2026 ("the catcher's
	# fight, read his swings") the rounds' right answers, where it was three dodges. ---
	await _load("van")
	await _until(func(): return van.view == DogVan.View.DONE, 20.0)
	var dodged := 0
	var answers := 0
	for r: Array in Officer.ROUNDS:
		answers += r.size()
	for d in answers + 4:
		if off.gave_up:
			break
		if await _dodge():
			dodged += 1
	# Out of his way, west down the lane.
	await _stand(Vector3(80.0, 0.02, LANE_Z), Vector3(79.0, 0.02, LANE_Z))
	var stamped := false
	var slump_ticks := 0
	var slump_clip := true
	var after_him := false
	var in_van := false
	for k in _secs(60.0):
		await physics_frame
		stamped = stamped or off.state == S.STAMP
		# From when he's tugged his net free (his last dodge's tug is still his chase).
		after_him = after_him or (off.gate_step != Officer.Gate.NONE and off.state == S.CHASE)
		if off.gate_step == Officer.Gate.SLUMP:
			slump_ticks += 1
			if slump_ticks > 2:
				slump_clip = slump_clip and off.anim.assigned_animation == "confused"
		if off.in_van:
			in_van = true
			break
	var at_gateway := _v2(off.global_position).distance_to(_v2(Officer.HIDE_AT)) < 0.05
	_check("every round won: he's given up, stamps, scratches his head (confused) %.0f s and walks out to the gateway, into "
		% Officer.SLUMP + "the van, out of sight, after nobody all the while", dodged == answers and off.gave_up
		and tasks.is_done("van") and stamped and slump_clip and absi(slump_ticks - _secs(Officer.SLUMP)) <= 2
		and in_van and off.inside and at_gateway and not after_him, "dodged %d, stamped %s, head-scratch %d ticks (%s), "
		% [dodged, stamped, slump_ticks, slump_clip] + "in the van %s, round the corner %s, after him %s" % [in_van,
		at_gateway, after_him])

	# --- The cutscene: the van drives off (G2) ---
	await _wait(1)
	var leave_tick := _event_tick(van.events, "the van leaving")
	var held_from: bool = player.keys_held and TownPerson.on_hold and van.view == DogVan.View.THERE
	var focus_ok := true
	var held := true
	var engine_on := false
	var engine_start := 0.0
	var engine_end := 0.0
	var dark := true
	var solid := false
	var gate_shut := false
	var south := true
	var last_z := DogVan.SPOT.z
	var last_seen := Vector3.ZERO
	var drive_tick := -1
	var gone_tick := -1
	var cam: Camera3D = level.camera
	var in_view_start := false
	var in_view_end := true
	for k in _secs(DogVan.ARRIVE_EASE * 2.0 + DogVan.DRIVE_OFF + 1.0):
		await physics_frame
		if van.view == DogVan.View.DONE:
			break
		held = held and player.keys_held and TownPerson.on_hold
		if van.view == DogVan.View.HOLD:
			var f: Variant = level.get("camera_focus")
			focus_ok = focus_ok and f != null and _v2(f).distance_to(_v2(DogVan.VIEW_AT)) < 0.01
		if van._drive_at >= 0.0 and van.van.visible:
			if drive_tick < 0:
				drive_tick = van.tick
				in_view_start = cam.is_position_in_frustum(van.van.global_position + Vector3.UP)
				engine_start = van._engine.volume_db if van._engine else 0.0
			engine_on = engine_on or (van._engine != null and van._engine.playing)
			engine_end = van._engine.volume_db if van._engine else 0.0
			dark = dark and not van._bar[0].visible and not van._bar[1].visible and not van._glow.visible
			solid = solid or van.under.collision_layer != 0 or van.wheels.collision_layer != 0
			south = south and van.van.position.z >= last_z - 0.0001
			last_z = van.van.position.z
			last_seen = van.van.global_position
		if drive_tick >= 0 and gone_tick < 0 and not van.van.visible:
			gone_tick = van.tick
			in_view_end = cam.is_position_in_frustum(last_seen + Vector3.UP)
		gate_shut = gate_shut or van.gate.collision_layer != 0
	_check("the cutscene: on that tick the keys held and the town on hold, the camera on its way to the van, there while "
		+ "it drives off down the strip, gathering speed, its engine on and fading, its light bar dark, drawn only, out "
		+ "of sight %.0f s on; the gate left open" % DogVan.DRIVE_OFF, leave_tick >= 0 and held_from and held and focus_ok
		and drive_tick >= 0 and in_view_start and not in_view_end and engine_on and engine_end < engine_start - 20.0
		and dark and not solid and south and last_z > DogVan.SPOT.z + DogVan.DRIVE_FROM * 0.9 and not gate_shut
		and absi(gone_tick - drive_tick - _secs(DogVan.DRIVE_OFF)) <= 2, "held %s/%s, focus %s, in view %s then %s, "
		% [held_from, held, focus_ok, in_view_start, in_view_end] + "engine %s %.1f to %.1f dB, dark %s, solid %s, "
		% [engine_on, engine_start, engine_end, dark, solid] + "down the strip %s to z %.1f, gone %d ticks on, gate shut %s"
		% [south, last_z, gone_tick - drive_tick, gate_shut])
	var back_tick := _last_tick(van.events, "the camera back to him")
	var keys_tick := _last_tick(van.events, "the keys his again")
	_check("then the camera eased back to him over %.1f s, and the keys his, the town off hold" % DogVan.ARRIVE_EASE,
		van.view == DogVan.View.DONE and not player.keys_held and not TownPerson.on_hold
		and level.get("camera_focus") == null and absi(keys_tick - back_tick - _secs(DogVan.ARRIVE_EASE)) <= 2,
		"keys %s, on hold %s, focus %s, %d ticks back" % [player.keys_held, TownPerson.on_hold, level.get("camera_focus"),
		keys_tick - back_tick])

	# --- Safe: the music up, the page up once (G3) ---
	var plan: Control = level.get("_plan")
	var safe_tick := _event_tick(van.events, "safe")
	var page_up: bool = plan.open and safe_tick == keys_tick
	var all_crossed: bool = tasks.list.all(func(t: Dictionary) -> bool: return t.done)
	await _wait(_secs(DogVan.SWELL_IN + 0.2))
	var music: AudioStreamPlayer = level.get("_city_music")
	var swelled: float = music.volume_db if music else -80.0
	await _wait(_secs(CityArrival.PAGE_UP))
	_check("safe: the music up %.0f dB over %.1f s, and the TO DO page up on its own, everything on it crossed off, away "
		% [DogVan.SWELL_DB, DogVan.SWELL_IN] + "%.0f s later" % CityArrival.PAGE_UP, page_up and all_crossed
		and absf(swelled - (Main.CITY_MUSIC_DB + DogVan.SWELL_DB)) < 0.1 and not plan.open, "page up %s, all crossed "
		% page_up + "off %s, music %.2f dB (%.2f), page up after %s" % [all_crossed, swelled, Main.CITY_MUSIC_DB
		+ DogVan.SWELL_DB, plan.open])

	# --- The gate open, and the catch (G4, G5) ---
	var beanie: Node3D = player.model.mouth.get_node_or_null("WornBeanie")
	var rest_y: float = beanie.drawn.position.y if beanie and beanie.drawn else 0.0
	await _stand(OUT_NORTH, OUT_NORTH + Vector3(1.0, 0.0, 0.0))
	_move(Vector2(1.0, 0.0))
	var caught_tick := -1
	var caught_x := 0.0
	var out_ok := false
	for k in _secs(6.0):
		await physics_frame
		if trap.stage != VanTrap.Stage.IN_VAN:
			caught_tick = _event_tick(trap.events, "caught")
			caught_x = player.global_position.x
			out_ok = player.keys_held and not off.inside and off.alert_mark() and off.ring.visible \
				and _v2(off.ring_at).distance_to(_v2(player.global_position)) < 0.1 \
				and _v2(off.global_position).distance_to(_v2(Officer.HIDE_AT)) < 0.25
			break
	_move(Vector2.ZERO)
	var caught_at := player.global_position
	var line := Town.EAST_WALL + DogVan.OUT_PAST
	_check("the gate open: walking out through it, on the tick his middle's %.1f m past the wall's line he's caught, the "
		% DogVan.OUT_PAST + "keys held, the catcher out from round the corner, a \"!\" over him, the ring on him",
		caught_tick >= 0 and caught_x >= line and caught_x < line + 0.1 and out_ok and van.phase == DogVan.Phase.CAUGHT,
		"caught %s at x %.3f (the line %.2f), the catcher out %s" % [caught_tick >= 0, caught_x, line, out_ok])
	var netted_tick := -1
	var leapt := false
	var bent := false
	var pounced := _logged("pounce", 0)
	for k in _secs(Officer.NET_DOWN + 0.5):
		await physics_frame
		leapt = leapt or player.is_hopping()
		var i := _logged("netted", pounced) if pounced >= 0 else -1
		if i >= 0:
			netted_tick = off.swing_log[i][0]
			break
	var net_ok := pounced >= 0 and netted_tick >= 0 and absi(netted_tick - off.swing_log[pounced][0]
		- _secs(Officer.NET_DOWN)) <= 2
	var hoop := _v2(off.hoop_at()).distance_to(_v2(caught_at))
	_check("his net down on him %.2f s later, netted where he stands: no leap away" % Officer.NET_DOWN, net_ok
		and hoop < 0.05 and not leapt and _v2(player.global_position).distance_to(_v2(caught_at)) < 0.1,
		"netted %s, the hoop %.3f m from him, leapt %s, moved %.2f m" % [net_ok, hoop, leapt,
		_v2(player.global_position).distance_to(_v2(caught_at))])

	# --- Shut in (G6) ---
	var carrier_tick := -1
	var shut_tick := -1
	var door_shut := false
	var hop := 0.0
	var beanie_up := 0.0
	var laughing := false
	var inside := false
	for k in _secs(VanTrap.NET_HOLD + 1.2):
		await physics_frame
		if carrier_tick < 0 and trap.carrier.visible:
			carrier_tick = trap.tick
		bent = bent or (carrier_tick >= 0 and shut_tick < 0 and off.anim.assigned_animation == "bend")
		if shut_tick < 0 and trap.stage == VanTrap.Stage.SHUT:
			shut_tick = _event_tick(trap.events, "shut in")
			inside = _in_carrier()
		if trap._shut_at >= 0.0 and trap.clock - trap._shut_at <= VanTrap.SLAM + 0.02:
			door_shut = door_shut or absf(trap.door.rotation.z) < 0.01
		# Its hop as the door slams (set down, it's eased from his hands, CARRY_UP up).
		if trap.stage == VanTrap.Stage.SHUT:
			hop = maxf(hop, trap.carrier.global_position.y)
		if beanie and beanie.drawn:
			beanie_up = maxf(beanie_up, beanie.drawn.position.y - rest_y)
		laughing = laughing or off.anim.assigned_animation == "dance"
	var trap_netted := _event_tick(trap.events, "netted")
	var door_end := trap.carrier.global_transform * Vector3(-VanTrap.CARRIER.x * 0.5, 0.0, 0.0)
	var back_end := trap.carrier.global_transform * Vector3(VanTrap.CARRIER.x * 0.5, 0.0, 0.0)
	var door_to_him: bool = _v2(door_end).distance_to(_v2(off.global_position)) \
		< _v2(back_end).distance_to(_v2(off.global_position))
	_check("%.1f s later he's tipped into the carrier, out of the catcher's hands as he bends: in it, its door at the " % 
		VanTrap.NET_HOLD + "catcher's end slammed shut within %.2f s and solid, the carrier's hop" % VanTrap.SLAM,
		shut_tick >= 0 and absi(shut_tick - trap_netted - _secs(VanTrap.NET_HOLD)) <= 2
		and absi(carrier_tick - trap_netted - _secs(VanTrap.NET_HOLD - VanTrap.SET_EASE)) <= 2 and bent and inside
		and door_shut and door_to_him and trap.door_body.collision_layer == 1 and trap.bodies.collision_layer == 1
		and hop > VanTrap.HOP * 0.8, "shut in %d ticks after netted, the carrier out %d ticks after, bent %s, in it %s, "
		% [shut_tick - trap_netted, carrier_tick - trap_netted, bent, inside] + "door shut %s, at his end %s, hop %.3f m"
		% [door_shut, door_to_him, hop])
	var beanie_back: bool = beanie != null and absf(beanie.drawn.position.y - rest_y) < 0.005
	_check("the beanie's knocked up off his head and lands back on it", beanie_up > 0.2 and beanie_back,
		"up %.3f, back %s" % [beanie_up, beanie_back])
	var trombone_tick := _event_tick(trap.events, "trombone")
	_check("the town's music stops dead, the slam, the trombone %.2f s on, and the catcher laughing"
		% VanTrap.TROMBONE_AFTER, music != null and not music.playing and trap._slam != null and trap._trombone != null
		and absi(trombone_tick - shut_tick - _secs(VanTrap.TROMBONE_AFTER)) <= 2 and laughing, "music playing %s, "
		% (music.playing if music else true) + "trombone %d ticks after, laughing %s" % [trombone_tick - shut_tick,
		laughing])

	# --- Shut in, and the end (G7) ---
	var shut_at := player.global_position
	_move(Vector2(-1.0, 0.0))
	await _wait(_secs(1.0))
	_move(Vector2.ZERO)
	_check("shut in, the keys held: he stays in", player.keys_held and player.global_position.distance_to(shut_at) < 0.1,
		"moved %.2f m" % player.global_position.distance_to(shut_at))
	await _until(func(): return _event_tick(trap.events, "the fade") >= 0, VanTrap.CAUGHT_HOLD + 1.0)
	var fade_tick := _event_tick(trap.events, "the fade")
	await _wait(_secs(VanTrap.CAUGHT_FADE + 0.2))
	var fade: ColorRect = trap._fade
	var black := fade.color.a > 0.99
	var old := level
	await _wait(_secs(VanTrap.BLACK_HOLD + 0.5))
	var back := current_scene
	_check("%.1f s on the screen fades to black, then on to the ending at his tree, the save left at Level 2"
		% VanTrap.CAUGHT_HOLD, absi(fade_tick - shut_tick - _secs(VanTrap.CAUGHT_HOLD)) <= 2 and black
		and not is_instance_valid(old) and back != null and back.get("home") != null and back.get("city") == null
		and back.get("title") == null and GameSave.level() == save_before,
		"fade %d ticks after, black %s, back %s, ending %s, save %d (%d before)" % [fade_tick - shut_tick, black, back,
		back.get("home") if back else null, GameSave.level(), save_before])
	_finish()


func _finish() -> void:
	_move(Vector2.ZERO)
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

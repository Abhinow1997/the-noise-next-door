extends SceneTree
## The catcher's fight can be lost (CHANGE-BRIEF.md, revised 20 Dec 2026: "the catcher's fight can be lost: netted three
## times, caught, and the fight again"; the author, "what if the user doesnt dooge ?", and of Claude Code's options,
## "Caught: retry the fight"), through the real game from F1's "The van: at the gate", with real input (the keys as
## input events), the traffic and the city's arrival held off. It checks:
##   - the arrival over, he's hunting, with no nets landed;
##   - standing still in his torch, netted: shooed west, the beanie on his head, one net landed, the hunt on;
##   - a dodge (running out of the ring as it shows, Shift held): the net sticks, and the nets landed stay at one;
##   - netted again: two landed, shooed, the hunt on;
##   - the third that lands (CAUGHT_AFTER): caught for real on that tick: no leap away, the keys held, the town on hold,
##     the hunt over;
##   - NET_HOLD later the carrier set down beside him as the catcher bends, him in it where he stood, its door toward the
##     catcher slammed shut within SLAM and solid, the carrier's hop;
##   - the beanie knocked up and back on; the town's music stopped dead, the slam, the trombone TROMBONE_AFTER on; the
##     catcher laughing; the move keys don't move him;
##   - CAUGHT_HOLD on the fade, black, then the round he lost in again (since "the catcher's fight, read his swings"; till
##     then the fight again from the catcher's arrival): no arrival, the van parked, the town's tasks done and task 8
##     not, him FACE_OFF west of the catcher at his post, the keys held, the round 1 again with no nets landed and no
##     answers; READY later the keys his, he's hunting, the town off hold; the save as it was.
## Run it from the project folder:
##   bash scripts/run-test.sh test_caught.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 20 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const DogVan := preload("res://scripts/dog_van.gd")
const VanTrap := preload("res://scripts/van_trap.gd")
const Officer := preload("res://scripts/officer.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const GameSave := preload("res://scripts/game_save.gd")

const S := TownPerson.State
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## The lane's middle line (z), and how far west of him he's put to be seen.
const LANE_Z := -1.0
const OFFER := 4.0

var level: Node
var player: CharacterBody3D
var tasks: RefCounted
var van: DogVan
var off: Officer
var trap: VanTrap
## Where he stood as the last swing started (`_stand_netted`).
var _stood := Vector3.ZERO
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's catcher, caught and the fight again: the real game, %d physics ticks a second"
		% Engine.physics_ticks_per_second)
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


func _key(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	ev.strength = 1.0 if down else 0.0
	Input.parse_input_event(ev)


func _logged(what: String, after: int) -> int:
	for i in range(after, off.swing_log.size()):
		if String(off.swing_log[i][1]) == what:
			return i
	return -1


func _event_tick(log: Array, what: String) -> int:
	for e: Array in log:
		if String(e[1]) == what:
			return int(e[0])
	return -1


## Free to come after him: hunting, rested, not swinging, at his job.
func _free() -> bool:
	return off.hunting and off.state == S.JOB and not off.returning and off.rest_left <= 0.0 \
		and off.swing == Officer.Swing.NONE


func _stand(at: Vector3) -> void:
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(at)
	player.velocity = Vector3.ZERO
	await _wait(3)


## Put him OFFER west of the catcher along the lane, and wait for the catcher's next swing: its index in his log.
func _offer() -> int:
	await _until(_free, 8.0)
	var at := Vector3(off.global_position.x - OFFER, 0.02, LANE_Z)
	await _stand(at)
	var before: int = off.swing_log.size()
	await _until(func(): return _logged("swing", before) >= 0, 10.0)
	return _logged("swing", before)


## Standing still in the ring: netted. The index of the "netted" or "caught" in his log, or -1.
func _stand_netted() -> int:
	var i := await _offer()
	_stood = player.global_position
	if i < 0:
		return -1
	await _until(func(): return _logged("netted", i) >= 0 or _logged("missed", i) >= 0, Officer.WIND + 0.5)
	return _logged("netted", i)


## As a player dodges: running across the lane as the ring shows, Shift held.
func _dodge() -> bool:
	var i := await _offer()
	if i < 0:
		return false
	_key("run", true)
	_key("move_back", true)
	await _until(func(): return _logged("missed", i) >= 0 or _logged("netted", i) >= 0, Officer.WIND + 0.5)
	_key("move_back", false)
	_key("run", false)
	await _wait(2)
	return _logged("missed", i) >= 0


func _pick_up(the_level: Node) -> void:
	level = the_level
	player = level.get("player")
	tasks = level.get("tasks")
	van = level.get("van")
	off = level.get("officer")
	trap = van.trap


func _run() -> void:
	var save_before := GameSave.level()
	Highway.held_off = true
	# Since 20 Dec 2026 ("the catcher's fight, read his swings", piece 2): it measures the fight's other parts, so
	# every swing a slam (officer.gd `slams_only`); test_fight.gd checks the kinds.
	Officer.slams_only = true
	CityArrival.held_off = true
	DevMenu._next = "van"
	var first := (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(first)
	current_scene = first
	await _wait(10)
	_pick_up(first)

	# --- The arrival over: hunting, no nets landed ---
	await _until(func(): return not van.arriving() and van.view == DogVan.View.DONE, 20.0)
	await _wait(1)
	_check("the arrival over, he's hunting, with no nets landed", off.hunting and off.nettings == 0
		and not off.caught_him and not player.keys_held, "hunting %s, nettings %d" % [off.hunting, off.nettings])

	# --- Netted once, a dodge, netted again ---
	var n1 := await _stand_netted()
	var stood := _stood
	await _until(func(): return not player.is_hopping(), 2.0)
	var beanie: Node3D = player.model.mouth.get_node_or_null("WornBeanie")
	_check("standing still in his torch, netted: shooed west, the beanie on his head, one net landed, the hunt on",
		n1 >= 0 and off.nettings == 1 and player.global_position.x < stood.x - 0.5 and beanie != null and beanie.visible
		and off.hunting and not off.caught_him, "netted %s, nettings %d, from x %.2f to %.2f" % [n1 >= 0, off.nettings,
		stood.x, player.global_position.x])
	var dodged := await _dodge()
	_check("a dodge, running out of the ring as it shows: the net sticks, and the nets landed stay at one", dodged
		and off.dodges == 1 and off.nettings == 1, "missed %s, dodges %d, nettings %d" % [dodged, off.dodges, off.nettings])
	var n2 := await _stand_netted()
	await _until(func(): return not player.is_hopping(), 2.0)
	_check("netted again: two landed, shooed, the hunt on", n2 >= 0 and off.nettings == 2 and off.hunting
		and not off.caught_him and not player.keys_held, "netted %s, nettings %d" % [n2 >= 0, off.nettings])

	# --- The third: caught for real ---
	var i := await _offer()
	var at := player.global_position
	await _until(func(): return off.caught_him or _logged("missed", maxi(i, 0)) >= 0, Officer.WIND + 0.5)
	var caught_i := _logged("caught", maxi(i, 0))
	var caught_tick: int = off.swing_log[caught_i][0] if caught_i >= 0 else -1
	var trap_tick := _event_tick(trap.events, "caught in the fight")
	_check("the third that lands (%d): caught for real on that tick, no leap away, the keys held, the town on hold, the "
		% Officer.CAUGHT_AFTER + "hunt over", i >= 0 and caught_i >= 0 and off.nettings == Officer.CAUGHT_AFTER
		and off.caught_him and not off.hunting and player.keys_held and TownPerson.on_hold and not player.is_hopping()
		and _v2(player.global_position).distance_to(_v2(at)) < 0.05 and trap_tick >= 0,
		"caught %s, nettings %d, keys %s, on hold %s, moved %.3f m" % [caught_i >= 0, off.nettings, player.keys_held,
		TownPerson.on_hold, _v2(player.global_position).distance_to(_v2(at))])
	var t0 := trap.tick
	await _until(func(): return trap.stage == VanTrap.Stage.SHUT, VanTrap.NET_HOLD + 0.5)
	var shut_tick := _event_tick(trap.events, "shut in")
	var set_tick := _event_tick(trap.events, "the carrier")
	var bent: bool = off.anim.assigned_animation == "bend" or off.gate_step == Officer.Gate.LAUGH
	await _wait(_secs(VanTrap.SLAM) + 2)
	var local := trap.carrier.global_transform.affine_inverse() * player.global_position
	var in_it := absf(local.z) < VanTrap.CARRIER.z * 0.5 and local.x > -VanTrap.CARRIER.x * 0.5 \
		and local.x < VanTrap.CARRIER.x * 0.5
	var door_to := trap.carrier.global_basis * Vector3.LEFT
	var to_him := _v2(off.global_position - player.global_position).normalized()
	var toward := Vector2(door_to.x, door_to.z).normalized().dot(to_him) > 0.9
	_check("%.1f s later the carrier's set down beside him as the catcher bends, him in it where he stood, its door toward"
		% VanTrap.NET_HOLD + " the catcher slammed shut and solid", shut_tick >= 0
		and absi(shut_tick - trap_tick - _secs(VanTrap.NET_HOLD)) <= 1
		and absi(shut_tick - set_tick - _secs(VanTrap.SET_EASE)) <= 1 and bent and in_it and toward
		and absf(trap.door.rotation.z) < 0.01 and trap.door_body.collision_layer == 1 and trap.bodies.collision_layer == 1,
		"shut %d ticks after, set down %d before that, bent %s, in it %s (%s), door toward him %s" % [shut_tick - trap_tick,
		shut_tick - set_tick, bent, in_it, local, toward])
	var city_music: AudioStreamPlayer = level.get("_city_music")
	await _until(func(): return _event_tick(trap.events, "trombone") >= 0, VanTrap.TROMBONE_AFTER + 0.5)
	var trombone_tick := _event_tick(trap.events, "trombone")
	var laughing: bool = off.gate_step == Officer.Gate.LAUGH
	_check("the beanie knocked and back on; the music stopped dead, the slam, the trombone %.2f s on; the catcher laughing"
		% VanTrap.TROMBONE_AFTER, beanie != null and beanie.visible and city_music != null and not city_music.playing
		and absi(trombone_tick - shut_tick - _secs(VanTrap.TROMBONE_AFTER)) <= 2 and laughing,
		"music playing %s, trombone %d ticks after, laughing %s" % [city_music.playing if city_music else true,
		trombone_tick - shut_tick, laughing])
	var shut_at := player.global_position
	_key("move_left", true)
	await _wait(_secs(0.8))
	_key("move_left", false)
	_check("shut in, the keys held: the move keys don't move him", player.keys_held
		and player.global_position.distance_to(shut_at) < 0.05, "moved %.3f m" % player.global_position.distance_to(shut_at))

	# --- The fade, and the fight again ---
	await _until(func(): return _event_tick(trap.events, "the fade") >= 0, VanTrap.CAUGHT_HOLD + 1.0)
	var fade_tick := _event_tick(trap.events, "the fade")
	await _wait(_secs(VanTrap.CAUGHT_FADE + 0.2))
	var black: bool = trap._fade.color.a > 0.99
	var old := level
	await _until(func(): return current_scene != old and current_scene != null and current_scene.get("van") != null,
		VanTrap.BLACK_HOLD + 2.0)
	await _wait(3)
	var back := current_scene
	var again := back != old and back != null and back.get("van") != null and back.get("home") == null
	if again:
		_pick_up(back)
	var town_done: bool = again and tasks.list.filter(func(t: Dictionary) -> bool: return t.get("town", false)) \
		.all(func(t: Dictionary) -> bool: return t.done)
	var apart := _v2(off.global_position).distance_to(_v2(player.global_position)) if again else -1.0
	_check("%.1f s on the fade, black, then round 1 again: no arrival, the van parked, the town's tasks done and task 8 "
		% VanTrap.CAUGHT_HOLD + "not, him %.0f m west of the catcher at his post, the keys held, no nets landed or answers"
		% DogVan.FACE_OFF, absi(fade_tick - shut_tick - _secs(VanTrap.CAUGHT_HOLD)) <= 2 and black and again
		and town_done and not tasks.is_done("van") and not van.arriving() and van.phase == DogVan.Phase.OPEN
		and van.van.visible and absf(apart - DogVan.FACE_OFF) < 0.1 and player.global_position.x < off.global_position.x
		and _v2(off.global_position).distance_to(_v2(Officer.POST)) < 0.05 and player.keys_held and off.fight_round == 0
		and off.nettings == 0 and off.round_answers == 0 and not off.caught_him and not is_instance_valid(old),
		"fade %d ticks after, black %s, again %s, town done %s, " % [fade_tick - shut_tick, black, again, town_done]
		+ "arriving %s, apart %.2f m, keys %s, round %d, nettings %d" % [van.arriving() if again else true, apart,
		player.keys_held if again else false, off.fight_round if again else -1, off.nettings if again else -1])
	var start_tick: int = van.tick if again else 0
	var ready: bool = again and await _until(func(): return not player.keys_held, DogVan.READY + 1.0)
	var ready_ticks: int = van.tick - start_tick if again else -1
	await _wait(1)
	_check("%.0f s later the keys his, he's hunting, the town off hold, the save as it was" % DogVan.READY, ready
		and absi(ready_ticks - _secs(DogVan.READY)) <= 4 and off.hunting and not TownPerson.on_hold
		and GameSave.level() == save_before, "keys his %d ticks on, hunting %s, on hold %s, save %d (%d before)"
		% [ready_ticks, off.hunting if again else false, TownPerson.on_hold, GameSave.level(), save_before])
	_finish()


func _finish() -> void:
	for action: String in MOVES + ["run"]:
		_key(action, false)
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

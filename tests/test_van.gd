extends SceneTree
## Level 2's task 8, "Slip past the dogcatcher's van", and the level's end (CHANGE-BRIEF.md, revised 19 Dec 2026: "what
## phase 6 of the city builds, the van, the officer and the level's end"), through the real game from F1's points, with
## real input (the keys as input events), the traffic and the arrival held off. It checks:
##   - F1's "The van: at the gate": the town's tasks ticked and the dogs shut in lots 1 and 2 at once, task 7 ticked,
##     and the van on its way;
##   - before the town's tasks are done: no van, the officer in it, the gate shut; the dogs shut in with only two of
##     the town's other five done (six in all since 20 Dec 2026: "task 4 taken out, the bin left as a prop", and "task 5
##     taken out, the birdbath left as a prop"; and the shopping cart's put on, "what the city builds, the car park's
##     shopping cart"): still no van (since 19 Dec 2026, "the camper comes as the catcher, with a net": it
##     waits for all the town's tasks, in any order; and "task 7, two dogs shut in the yards");
##   - since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale, the catcher's arrival, the marshmallow trap, and home to
##     his tree", step 1), the arrival: on the tick the last of them is done, the keys held, the town on hold, and the
##     camera on its way over to the van; there ARRIVE_EASE on, the van in its view as it's parked and the catcher as
##     he's out; seen by him through it, nobody's after him; ARRIVE_HOLD after he's out the camera's on its way back,
##     and ARRIVE_EASE after that the keys are his, the town off hold, the camera his;
##   - the last of them done: VAN_AFTER later the van comes, DRIVE later it's parked across the gate outside, solid,
##     task 8 the key task, not on the page; OPEN_AFTER later the gate swings open over GATE_SWING, left lying open
##     along the lane's north side, solid to nothing; the catcher out through the gateway: the camper (chubby_boy.glb)
##     in his khaki uniform and cap (catcher_wear.gd), his beanie hidden, his torch in his left hand and his net in his
##     right, carried upright; to his post, facing the barking, sweeping SWEEP each way over SWEEP_TIME, in `guard`;
##   - his torch: sneaking out of its reach in front of him, not seen; standing there, seen, and he's after him, a "!"
##     over him; caught, he's leapt west, keeping the beanie; walking and running, his net upright and its foot never
##     into the ground; the officer walks straight back to his post, not after him
##     again though he sees him on the way, and rests there REST before he's after him again;
##   - behind him, never seen; in the gateway, seen;
##   - the van plugs the gateway: upright, it stops him, and since 20 Dec 2026 sneaking too, its underside solid to him.
##     (Till then, sneaking, he was under it and through: task 8, the run on into the block, the card "To be continued"
##     and "Next: the block", and the title. That end's gone with the arrival.)
## Run it from the project folder:
##   bash scripts/run-test.sh test_van.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 19 Dec 2026; the catcher and the van's wait, and the dogs shut in, the same day; the arrival,
## and the way under the van gone, on 20 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const CityTasks := preload("res://scripts/city_tasks.gd")
const Dogs := preload("res://scripts/dogs.gd")
const Town := preload("res://scripts/town.gd")
const DogVan := preload("res://scripts/dog_van.gd")
const Officer := preload("res://scripts/officer.gd")
const TownPerson := preload("res://scripts/town_person.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
const S := TownPerson.State

var level: Node
var city: Node3D
var player: Player
var dogs: Dogs
var tasks: RefCounted
var van: DogVan
var off: Officer
var chimes := 0
var ticked: Array = []
## His net, watched on every physics tick while he's out: its foot's lowest, and its pole's most off upright (degrees).
## Since 20 Dec 2026 not while he swings it, nor for NET_SETTLE after ("the catcher swings his net, and he dodges it":
## test_net_swing.gd watches the swing).
var net_low := INF
var net_tilt := 0.0
var _since_swing := 0
const NET_SETTLE := 0.5
## Through the arrival, nobody in the town after him (`_watch_town`).
var nobody_after := true
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's van and its end: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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
	CityArrival.held_off = true
	# Since 20 Dec 2026 (the city's finale, step 2): it measures his post, his sweep and his torch, so he's held off
	# hunting (officer.gd `hunt_held_off`): after the arrival he stands guard at his post, as before.
	Officer.hunt_held_off = true
	DevMenu._next = point
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	dogs = level.get("dogs")
	tasks = level.get("tasks")
	van = level.get("van")
	off = level.get("officer")
	ticked.clear()
	tasks.ticked.connect(func(id: String) -> void: ticked.append([id, van.tick]))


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
	await _wait(5)


func _event_tick(what: String) -> int:
	for e: Array in van.events:
		if String(e[1]) == what:
			return int(e[0])
	return -1


## The officer at his post, rested, sweeping.
func _watch_net() -> void:
	if not is_instance_valid(off) or not off.is_inside_tree() or off.inside:
		return
	var net := off.find_child("Net", true, false) as Node3D
	if net == null or not net.is_inside_tree():
		return
	if off.swing != Officer.Swing.NONE:
		_since_swing = 0
		return
	_since_swing += 1
	if _since_swing < _secs(NET_SETTLE):
		return
	var foot := net.global_transform * Vector3(0.0, -Officer.NET_GRIP, 0.0)
	net_low = minf(net_low, foot.y)
	net_tilt = maxf(net_tilt, rad_to_deg(net.global_transform.basis.y.normalized().angle_to(Vector3.UP)))


func _settled() -> bool:
	return off.state == S.JOB and off.at(off.POST) and not off.returning and off.rest_left <= 0.0


## Through the arrival: anyone in the town after him (town_person.gd, the group "town_people").
func _watch_town() -> void:
	for person: Node in root.get_tree().get_nodes_in_group("town_people"):
		if person.get("state") == S.CHASE:
			nobody_after = false


func _worn() -> Node3D:
	return player.model.mouth.get_node_or_null("WornBeanie")


func _run() -> void:
	# --- F1's "The van: at the gate" ---
	await _load("van")
	var trap: Node3D = level.get("dog_trap")
	await _until(func(): return van.phase >= DogVan.Phase.DRIVING, DogVan.VAN_AFTER + 0.5)
	_check("F1's \"The van: at the gate\": Level 2, the town's tasks ticked, the dogs shut in lots 1 and 2 at once, task "
		+ "7 ticked, and the van on its way %.1f s later" % DogVan.VAN_AFTER, dogs.state == Dogs.State.SHUT
		and trap.shut == [true, true] and tasks.is_done("dogs") and tasks.town_done() == 6
		and van.phase == DogVan.Phase.DRIVING and van.van.visible,
		"dogs %d, gates shut %s, town %d, van %s" % [dogs.state, trap.shut, tasks.town_done(), van.events])
	level.queue_free()
	await _wait(5)

	# --- Before the town's tasks are done ---
	await _load("city")
	tasks.done("road")
	tasks.reveal()
	var gate: StaticBody3D = city.town.east_gate
	var shut_layer := gate.collision_layer
	await _wait(_secs(5.0))
	_check("before the town's tasks are done: no van, the officer in it out of sight, the gate shut and solid, no task 8",
		van.phase == DogVan.Phase.WAIT and not van.van.visible and off.inside and not off.visible
		and gate.transform == Transform3D.IDENTITY and shut_layer != 0 and gate.collision_layer == shut_layer
		and van.under.collision_layer == 0 and not tasks.list.any(func(t: Dictionary) -> bool: return t.id == "van"),
		"phase %d, van shown %s, officer inside %s, gate layer %d" % [van.phase, van.van.visible, off.inside,
		gate.collision_layer])

	# --- The dogs shut in, two of the other five done: no van yet; the last three done: the van comes (the town's six
	# since 20 Dec 2026: "task 4 taken out, the bin left as a prop", and "task 5 taken out, the birdbath left as a
	# prop"; the shopping cart's put on, "what the city builds, the car park's shopping cart") ---
	for id: String in ["dumpster", "pie"]:
		tasks.done(id)
	level.get("dog_trap").trap_now()
	await _wait(_secs(DogVan.VAN_AFTER + 2.0))
	_check("the dogs shut in with two of the town's other five done: still no van, %.1f s on" % (DogVan.VAN_AFTER
		+ 2.0), dogs.state == Dogs.State.SHUT and tasks.is_done("dogs") and tasks.town_done() == 3
		and van.phase == DogVan.Phase.WAIT and not van.van.visible and off.inside,
		"dogs %d, town %d, phase %d" % [dogs.state, tasks.town_done(), van.phase])
	tasks.done("donut")
	tasks.done("cart")
	await _wait(_secs(1.0))
	var five := van.phase == DogVan.Phase.WAIT
	tasks.done("dominoes")
	var last_at: int = van.tick
	# Since 20 Dec 2026, the arrival: the town watched from the tick it starts till the keys are his again.
	nobody_after = true
	physics_frame.connect(_watch_town)
	await _wait(1)
	var focus_from: Variant = level.get("camera_focus")
	_check("the arrival: on that tick the keys are held, the town's on hold, and the camera's on its way over to the van",
		player.keys_held and TownPerson.on_hold and van.arriving() and van.view == DogVan.View.THERE
		and focus_from != null and _event_tick("the camera to the van") == _event_tick("the town's tasks done"),
		"keys %s, hold %s, view %d, focus %s" % [player.keys_held, TownPerson.on_hold, van.view, focus_from])
	await _wait(_secs(DogVan.ARRIVE_EASE + 0.3))
	var focus_at: Vector3 = level.get("_focus_at")
	var focus: Variant = level.get("camera_focus")
	var there := van.view == DogVan.View.HOLD and focus != null and _v2(focus).distance_to(_v2(DogVan.VIEW_AT)) < 0.01 \
		and _v2(focus_at).distance_to(_v2(DogVan.VIEW_AT)) < 0.3 and float(level.get("_focus_w")) >= 0.99
	await _until(func(): return van.phase >= DogVan.Phase.PARKED, 10.0)
	var van_seen: bool = level.camera.is_position_in_frustum(DogVan.SPOT + Vector3(0.0, 1.2, 0.0))
	var came := await _until(func(): return van.phase == DogVan.Phase.OPEN, 20.0)
	var off_seen: bool = level.camera.is_position_in_frustum(off.global_position + Vector3(0.0, 1.0, 0.0))
	_check("the camera's there %.1f s on, on the gateway, and it holds there: the van in its view as it's parked, the "
		% DogVan.ARRIVE_EASE + "catcher as he's out", there and van_seen and off_seen and came and van.arriving(),
		"view %d, focus %s, the camera's aim %s, van seen %s, catcher seen %s" % [van.view, focus, focus_at, van_seen,
		off_seen])
	var t0 := _event_tick("the town's tasks done")
	_check("one short: still none; the last of the town's tasks done: the van's called on that tick", five
		and absi(t0 - last_at) <= 1, "five %s, called at %d, last done at %d" % [five, t0, last_at])
	var t1 := _event_tick("the van comes")
	var t2 := _event_tick("parked")
	var t3 := _event_tick("the gate unlocked")
	var t4 := _event_tick("the gate open")
	print("  the van's ticks: called %d, comes +%d, parked +%d, unlocked +%d, open +%d" % [t0, t1 - t0, t2 - t1,
		t3 - t2, t4 - t3])
	_check("called, %.1f s later the van comes, and %.1f s after that it's parked across the gate, outside it"
		% [DogVan.VAN_AFTER, DogVan.DRIVE], came and absi(t1 - t0 - _ticks(DogVan.VAN_AFTER)) <= 1
		and absi(t2 - t1 - _ticks(DogVan.DRIVE)) <= 1 and van.van.position.is_equal_approx(DogVan.SPOT),
		"%s at %s" % [van.events, van.van.position])
	_check("parked, it's solid: under it on layer 1 (since 20 Dec 2026; on the gap's layer till then), its wheels on "
		+ "layer 1, its bulk on the torch's layer only", van.under.collision_layer == 1 and van.wheels.collision_layer == 1
		and van.skirt.collision_layer == DogVan.SKIRT_LAYER, [van.under.collision_layer, van.wheels.collision_layer,
		van.skirt.collision_layer])
	var key: Dictionary = tasks.key_task()
	_check("task 8 at the bottom of the screen, the key task, not on the page", key.get("id", "") == "van"
		and key.text == CityTasks.FINALE[0].text and key.hint == CityTasks.FINALE[0].hint
		and not tasks.shown().any(func(t: Dictionary) -> bool: return t.id == "van")
		and ticked.filter(func(t: Array) -> bool: return t[0] == "van").is_empty(), key.get("text", ""))
	var far_end: Vector3 = gate.transform * Vector3(Town.EAST_WALL, 0.0, Town.GATE_Z.y)
	_check("%.1f s after it's parked the gate's unlocked, and %.1f s later it's open, left lying along the lane's north "
		% [DogVan.OPEN_AFTER, DogVan.GATE_SWING] + "side, solid to nothing", absi(t3 - t2 - _ticks(DogVan.OPEN_AFTER))
		<= 1 and absi(t4 - t3 - _ticks(DogVan.GATE_SWING)) <= 1 and far_end.distance_to(Vector3(Town.EAST_WALL
		- (Town.GATE_Z.y - Town.GATE_Z.x), 0.0, Town.GATE_Z.x)) < 0.05 and gate.collision_layer == 0,
		"far end %s, layer %d" % [far_end, gate.collision_layer])

	# --- The catcher ---
	var out_at: Vector3 = off.global_position
	physics_frame.connect(_watch_net)
	var skeleton: Skeleton3D = off.model.find_children("*", "Skeleton3D", true, false)[0]
	# The camper (chubby_boy.glb), dressed as the catcher (catcher_wear.gd, since 19 Dec 2026): his body in the
	# uniform's texture, his cap skinned on his skeleton, his beanie hidden, his torch in his left hand and his net
	# following his right.
	var cap := skeleton.get_node_or_null("Cap") as MeshInstance3D
	var uniform := false
	var beanie_hidden := true
	for mi: MeshInstance3D in off.model.find_children("*", "MeshInstance3D", true, false):
		if "Beanie" in String(mi.name):
			beanie_hidden = beanie_hidden and not mi.visible
		for s in mi.mesh.get_surface_count():
			var mat := mi.get_surface_override_material(s) as BaseMaterial3D
			uniform = uniform or (mat != null and mat.albedo_texture != null
				and mat.albedo_texture.resource_path == "res://assets/characters/chubby_boy_catcher.png")
	var dressed := off.model.scene_file_path == "res://assets/characters/chubby_boy.glb" and uniform and beanie_hidden
	var torch := off.find_child("Torch", true, false)
	var net := off.find_child("Net", true, false) as Node3D
	var follow := off.find_child("NetFollow", true, false) as RemoteTransform3D
	var hands := torch != null and net != null and follow != null \
		and (torch.get_parent() as BoneAttachment3D).bone_name == off.LEFT_HAND \
		and (follow.get_parent() as BoneAttachment3D).bone_name == off.RIGHT_HAND and follow.get_node(follow.remote_path) == net
	_check("the gate open, the catcher's out through the gateway: the camper in his khaki uniform and cap, his beanie "
		+ "hidden, his torch in his left hand and his net in his right", not off.inside and off.visible
		and _v2(out_at).distance_to(_v2(DogVan.OFFICER_IN)) < 0.15 and dressed and cap != null
		and cap.skeleton == NodePath("..") and cap.skin != null and hands,
		"at %s, dressed %s (uniform %s, beanie hidden %s), cap %s, hands %s" % [out_at, dressed, uniform,
		beanie_hidden, cap, hands])
	# Through the hold, put him in the catcher's torch, 3 m ahead of him: seen, and not after him. Then back where he was.
	var was := player.global_position
	var ahead_of: Vector3 = off.global_basis.z
	ahead_of.y = 0.0
	var front := off.global_position + ahead_of.normalized() * 3.0
	await _stand(_v2(front), _v2(off.global_position))
	var held_seen := await _until(func(): return off.eyes.seeing, DogVan.ARRIVE_HOLD - 0.3)
	player.place(was)
	var keys_back := await _until(func(): return not player.keys_held, DogVan.ARRIVE_HOLD + DogVan.ARRIVE_EASE + 1.0)
	physics_frame.disconnect(_watch_town)
	_check("through the arrival, in his torch, the catcher sees him and isn't after him, nor is anyone in the town",
		held_seen and nobody_after, "seen %s, nobody after him %s" % [held_seen, nobody_after])
	var t_back := _event_tick("the camera back to him")
	var t_keys := _event_tick("the keys his again")
	_check("%.1f s after he's out the camera's on its way back, and %.1f s after that the keys are his, the town off "
		% [DogVan.ARRIVE_HOLD, DogVan.ARRIVE_EASE] + "hold and the camera his", keys_back
		and absi(t_back - t4 - _ticks(DogVan.ARRIVE_HOLD)) <= 1 and absi(t_keys - t_back - _ticks(DogVan.ARRIVE_EASE)) <= 1
		and not TownPerson.on_hold and level.get("camera_focus") == null and not van.arriving(),
		"back +%d, keys +%d after it, hold %s" % [t_back - t4, t_keys - t_back, TownPerson.on_hold])
	var posted := await _until(func(): return off.at(off.POST) and off.state == S.JOB, 6.0)
	var mid: float = off.sweep_middle()
	var lo := INF
	var hi := -INF
	var guard := true
	for i in _secs(Officer.SWEEP_TIME + 0.1):
		await physics_frame
		var a := angle_difference(mid, off.rotation.y)
		lo = minf(lo, a)
		hi = maxf(hi, a)
		guard = guard and off.anim.assigned_animation == "guard"
	var barking: Vector3 = dogs.barking_at()
	var oak_way := atan2(barking.x - Officer.POST.x, barking.z - Officer.POST.z)
	_check("he walks to his post and stands guard there in `guard`, facing the barking (the yards), his torch turning "
		+ "%.0f° each way over %.0f s" % [rad_to_deg(Officer.SWEEP), Officer.SWEEP_TIME], posted and guard
		and absf(angle_difference(mid, oak_way)) < 0.01 and absf(lo + Officer.SWEEP) < 0.03
		and absf(hi - Officer.SWEEP) < 0.03, "middle %.1f°, sweep %.1f° to %.1f°" % [rad_to_deg(mid), rad_to_deg(lo),
		rad_to_deg(hi)])
	_check("his torch is his eyes: %.0f° wide, %.0f m long, its light along it, blocked by the van's bulk"
		% [Officer.BEAM, Officer.TORCH_REACH], off.eyes.angle == Officer.BEAM and off.sight == Officer.TORCH_REACH
		and off.eyes.blocked_by & DogVan.SKIRT_LAYER != 0 and off.torch.spot_angle == Officer.BEAM * 0.5,
		[off.eyes.angle, off.sight, off.eyes.blocked_by])

	# --- His torch, sneaking and standing ---
	var ahead := Vector2(Officer.POST.x, Officer.POST.z) + Vector2(sin(mid), cos(mid)) * 6.5
	_event("sneak", true)
	await _wait(3)
	await _stand(ahead, ahead + Vector2(-1.0, 0.0))
	var sneak_seen := false
	var sneak_all := true
	var nearest := INF
	for i in _secs(Officer.SWEEP_TIME + 0.5):
		await physics_frame
		sneak_seen = sneak_seen or off.eyes.seeing or off.state != S.JOB
		sneak_all = sneak_all and player.sneaking
		nearest = minf(nearest, _v2(off.eyes.global_position).distance_to(_v2(player.global_position)))
	_check("sneaking 6.5 m in front of him, out of his torch's reach (%.1f m sneaking), through a whole sweep: not seen"
		% (Officer.TORCH_REACH * TownPerson.SNEAK_SIGHT), not sneak_seen and sneak_all, "seen %s, sneaking %s, "
		% [sneak_seen, sneak_all] + "%.2f m from his eyes, his reach %.2f m, state %d" % [nearest, off.eyes.reach,
		off.state])
	var stood_at := player.global_position
	_event("sneak", false)
	var seen := await _until(func(): return off.state == S.CHASE, Officer.SWEEP_TIME + 0.5)
	_check("standing up there, his torch finds him within a sweep, and he's after him, a \"!\" over him", seen
		and off.alert_mark(), off.state)
	var catches: int = off.catches
	var caught := await _until(func(): return off.catches > catches, 6.0)
	await _until(func(): return not player.is_hopping(), 2.0)
	var landed := player.global_position
	_check("caught, he's leapt away west, the beanie still on his head", caught
		and landed.x < stood_at.x - 0.5 and _worn() != null and _worn().visible,
		"from %s to %s" % [stood_at, landed])
	_check("walking to his post and running after him, not swinging it, he carries his net upright, %.0f° off at most, its foot never "
		% rad_to_deg(Vector3.UP.angle_to(Basis.from_euler(Officer.NET_TIP).y)) + "into the ground", net_low > 0.05
		and net_tilt < rad_to_deg(Vector3.UP.angle_to(Basis.from_euler(Officer.NET_TIP).y)) + 0.5,
		"its foot at least %.3f m up, %.1f° off upright at most" % [net_low, net_tilt])
	# On his way back, put him in the officer's way: seen, but not after him again.
	await _until(func(): return off.state == S.JOB and off.returning, 3.0)
	await _wait(10)
	var to_post: Vector3 = (Officer.POST - off.global_position)
	to_post.y = 0.0
	# In his torch's beam as he walks (0.6 m off his line, 3 m on: 11°, its half-width 15°).
	var spot := off.global_position + to_post.normalized() * minf(3.0, to_post.length() * 0.7) \
		+ to_post.normalized().cross(Vector3.UP) * 0.6
	await _stand(_v2(spot), _v2(off.global_position))
	var saw_back := false
	var chased_back := false
	for i in _secs(8.0):
		await physics_frame
		if off.returning:
			saw_back = saw_back or off.eyes.seeing
			chased_back = chased_back or off.state == S.CHASE
		elif off.at(off.POST):
			break
	_check("he walks straight back to his post, not after him again though his torch finds him on the way",
		saw_back and not chased_back and off.at(off.POST), "saw %s, chased %s" % [saw_back, chased_back])
	var back_at := van.clock
	await _stand(_v2(Officer.POST) + Vector2(sin(mid), cos(mid)) * 3.0, _v2(Officer.POST))
	var again := await _until(func(): return off.state == S.CHASE, Officer.REST + Officer.SWEEP_TIME + 0.5)
	var rested := van.clock - back_at
	_check("back at his post, he rests there %.0f s before his torch sends him after him again" % Officer.REST, again
		and rested >= Officer.REST - 0.02, "after %.2f s" % rested)
	# Away out of his sight, so he loses him and goes back.
	await _stand(Vector2(70.0, -1.0), Vector2(60.0, -1.0))
	var settled := await _until(_settled, 20.0)

	# --- Behind him, under the van, in the gateway ---
	await _stand(Vector2(93.4, 0.6), Vector2(93.4, -1.2))
	var behind_seen := false
	for i in _secs(Officer.SWEEP_TIME + 0.2):
		await physics_frame
		behind_seen = behind_seen or off.eyes.seeing or off.state != S.JOB
	_check("behind him, by the van, through a whole sweep: never seen", settled and not behind_seen, off.state)
	await _stand(Vector2(94.15, -1.2), Vector2(95.0, -1.2))
	off.hear(Vector3(94.15, 0.0, -1.2))
	var gateway_seen := await _until(func(): return off.eyes.seeing, TownPerson.LOOK_FOR)
	_check("in the gateway, not under it, his torch turned to it finds him", gateway_seen, off.state)
	await _stand(Vector2(70.0, -1.0), Vector2(60.0, -1.0))
	await _until(_settled, 20.0)

	# --- No way past it (since 20 Dec 2026: the arrival; its underside solid to him, sneaking or not) ---
	await _stand(Vector2(94.0, -1.0), Vector2(95.0, -1.0))
	_move(Vector2(1.0, 0.0))
	await _wait(_secs(1.0))
	var stopped := player.global_position.x
	_check("walking upright at the van from the gateway, it stops him: no way on past it", stopped < DogVan.SPOT.x
		- DogVan.SIZE.x * 0.5 - 0.1 and van.phase == DogVan.Phase.OPEN, "at x %.2f" % stopped)
	_event("sneak", true)
	var furthest := -INF
	var sneaking := true
	for i in _secs(2.0):
		await physics_frame
		if i > 5:
			sneaking = sneaking and player.sneaking
		furthest = maxf(furthest, player.global_position.x)
	_move(Vector2.ZERO)
	_event("sneak", false)
	_check("sneaking at it, it stops him too: no way under it, nor past the gate's line", sneaking
		and furthest < DogVan.SPOT.x - DogVan.SIZE.x * 0.5 - 0.1 and not tasks.is_done("van")
		and not player.keys_held, "sneaking %s, at most x %.2f" % [sneaking, furthest])
	_finish()


func _ticks(s: float) -> int:
	return int(round(s * 60.0))


func _finish() -> void:
	_move(Vector2.ZERO)
	_event("sneak", false)
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

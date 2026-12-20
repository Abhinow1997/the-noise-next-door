extends SceneTree
## Level 2's town's people taking back what he drops (CHANGE-BRIEF.md, revised 19 Dec 2026: "the town's people pick up
## what he drops"; the author: "when the donut is dropped or any item is dropped the npc who scared and made it drop
## should focus on the item dropped and get it the animation to featch it back from the ground is werid and not working
## correctly"), through the real game from F1's points, the traffic, the arrival and the dogs held off. For each of the
## two who take things back, the cook and the catcher (lot 1's owner was the third till he was taken out on 20 Dec 2026:
## CHANGE-BRIEF.md, "lot 1's owner taken out, and the motion light just a light"), called out after him or seeing him
## with something of theirs in his jaws, it checks:
##   - on the tick he's caught, the one who caught him goes straight to what he dropped (TAKE), and never stamps at him;
##   - he walks straight to where he picks it up from (never further from it than he's been, by more than STRAY), and
##     picks it up within PICK_MOST of the catch, facing it, in his `pick_up`: his hand's grip on it, within HAND_NEAR
##     of where it lay;
##   - it comes up from there into his grip over HAND_EASE, never moving more than POP_MOST in a physics tick: it no
##     longer jumps into his hand;
##   - then as before: the cook carries it in, the catcher puts it in the van and walks back to his
##     post; and the catcher's net, in his right hand while his left picks it up, never goes into the ground.
## Run it from the project folder:
##   bash scripts/run-test.sh test_take_back.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 19 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const Dogs := preload("res://scripts/dogs.gd")
const Cook := preload("res://scripts/cook.gd")
const Officer := preload("res://scripts/officer.gd")
const TownPerson := preload("res://scripts/town_person.gd")

const S := TownPerson.State
## How near his hand's grip must be to where the thing lay as it's picked up (m).
const HAND_NEAR := 0.12
## The most it may move in a thirtieth of a second (two physics ticks, a frame at 30 fps, the hand's pose changing once
## a frame) on its way into his hand and after (m): 6 m/s, over his hand's own quickest (about 5 m/s, standing up with
## it); before 19 Dec 2026 it jumped about 1 m in a tick, 60 m/s.
const POP_MOST := 0.2
## The most from the catch to his hand on it (s), and how much further from the spot he picks it up from he may get on
## his way there (m).
const PICK_MOST := 3.5
const STRAY := 0.05

var level: Node
var city: Node3D
var player: Player
var diner: Node3D
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's take-backs: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func _load(point: String) -> void:
	Highway.held_off = true
	CityArrival.held_off = true
	Dogs.held_off = true
	Cook.breaks_held_off = true
	# Since 20 Dec 2026 (the city's finale, step 2): it measures the catcher taking back at his post, so he's held off
	# hunting (officer.gd `hunt_held_off`): after the arrival he stands guard at his post, as before.
	Officer.hunt_held_off = true
	DevMenu._next = point
	if level:
		level.queue_free()
		await _wait(2)
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	diner = city.get("diner")


## Stands him at `at` facing `toward`, a cheeseburger of the diner's in his jaws (the town's: "town_loot").
func _with_burger(at: Vector2, toward: Vector2) -> RigidBody3D:
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(5)
	var burger: RigidBody3D = diner.food.add(diner._burger_model(), player.model.mouth.global_position, 0.0,
		"cheeseburger")
	burger.set_meta("town_loot", true)
	burger.add_to_group("grabbable")
	burger.reset_physics_interpolation()
	player._grab(burger)
	await _wait(5)
	return burger


## Where in the world `who`'s hand holds things (its bone's pose, and `hand_grip` in it), as drawn now.
func _grip_point(who: TownPerson, bone: String) -> Vector3:
	var sk: Skeleton3D = who.model.find_children("*", "Skeleton3D", true, false)[0]
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(bone)) * who.hand_grip


## Watches `who` catch him holding `item` and take it back, `bone` the hand it goes in; `net`, the catcher's to watch.
func _watch(who: TownPerson, item: RigidBody3D, bone: String, most: float, net: Node3D = null) -> Dictionary:
	var r := {"caught": false, "straight": false, "stamped": false, "grip_t": -1.0, "hand_off": INF, "clip": "",
		"pop": 0.0, "eased": false, "facing": INF, "stray": 0.0, "net_low": INF, "in_hand": false}
	var back := [item.global_position, item.global_position]
	var catches: int = who.catches
	var prev := item.global_position
	var t_catch := -1
	var t_grip := -1
	var nearest := INF
	for i in _secs(most):
		await physics_frame
		if not is_instance_valid(item):
			break
		if net and net.is_inside_tree() and t_catch >= 0:
			r.net_low = minf(r.net_low, (net.global_transform * Vector3(0.0, -Officer.NET_GRIP, 0.0)).y)
		if t_catch < 0 and who.catches > catches:
			t_catch = i
			r.caught = true
			r.straight = who.state == S.TAKE and who.take_item == item
		if t_catch >= 0 and t_grip < 0:
			r.stamped = r.stamped or who.state == S.STAMP
			if who._taken:
				t_grip = i
				r.grip_t = float(i - t_catch) / Engine.physics_ticks_per_second
				r.hand_off = _grip_point(who, bone).distance_to(prev)
				r.clip = who.anim.assigned_animation
				var to := _flat(prev - who.global_position)
				r.facing = rad_to_deg(absf(angle_difference(who.rotation.y, atan2(to.x, to.z))))
			elif who.state == S.TAKE:
				var spot := item.global_position - Basis(Vector3.UP, who._take_yaw) \
					* Vector3(who.pick_reach.x, 0.0, who.pick_reach.z)
				var d := _flat(spot - who.global_position).length()
				nearest = minf(nearest, d)
				r.stray = maxf(r.stray, d - nearest)
		if t_grip >= 0:
			r.pop = maxf(r.pop, item.global_position.distance_to(back[0]))
			if who.carrying == item and float(i - t_grip) / Engine.physics_ticks_per_second \
					>= TownPerson.HAND_EASE + 0.05 and not r.in_hand:
				# Read as the frame's drawn, after their tick has placed it (a tick's start has the physics' copy).
				r.in_hand = true
				await process_frame
				r.eased = who._ease_t < 0.0 and is_instance_valid(item) \
					and item.transform.origin.distance_to(who.hand_grip) < 0.005
		back = [back[1], item.global_position]
		prev = item.global_position
		if t_grip >= 0 and who.state != S.TAKE:
			break
	return r


func _report(who: String, r: Dictionary, clip: String) -> void:
	_check("%s: on the tick he's caught, %s goes straight to what he dropped, and never stamps at him" % [who, who],
		r.caught and r.straight and not r.stamped, "caught %s, straight %s, stamped %s" % [r.caught, r.straight,
		r.stamped])
	_check("%s: he walks straight to where he picks it up from and, facing it, picks it up in his `%s` within %.1f s, "
		% [who, clip, PICK_MOST] + "his hand's grip on it within %.2f m of where it lay" % HAND_NEAR,
		r.grip_t >= 0.0 and r.grip_t <= PICK_MOST and r.stray <= STRAY and r.clip == clip and r.facing < 30.0
		and r.hand_off <= HAND_NEAR, "%.2f s, strayed %.3f m, in %s, %.1f° off facing it, his hand %.3f m from it"
		% [r.grip_t, r.stray, r.clip, r.facing, r.hand_off])
	_check("%s: it comes up from there into his grip over %.2f s, never more than %.2f m in a thirtieth of a second: no jump"
		% [who, TownPerson.HAND_EASE, POP_MOST], r.pop <= POP_MOST and r.eased, "at most %.3f m in a thirtieth of a second, in his grip %s"
		% [r.pop, r.eased])


func _run() -> void:
	# --- The cook, called out of the side door after him in his yard ---
	await _load("city")
	level.get("tasks").reveal()
	var cook: Cook = diner.cook
	var burger := await _with_burger(Vector2(36.6, -7.2), Vector2(36.6, -6.0))
	var burger_id := burger.get_instance_id()
	var came: bool = cook.called(player.global_position)
	var r := await _watch(cook, burger, "mano_L", 10.0)
	_report("the cook", r, "pick_up")
	var carried := await _until(func(): return cook.carrying == burger and cook.state == S.JOB, 1.0)
	var gone := await _until(func(): return not is_instance_id_valid(burger_id), 8.0)
	_check("the cook: then, as before, he carries it in", came and carried and gone, "came %s, carried %s, gone %s"
		% [came, carried, gone])

	# --- The catcher, at his post by the van, his torch finding him ---
	await _load("van")
	var off: Officer = level.get("officer")
	var at_post := func() -> bool:
		return off.state == S.JOB and off.at(off.POST) and not off.returning and off.rest_left <= 0.0
	var settled := await _until(at_post, 25.0)
	var mid: float = off.sweep_middle()
	var ahead := Vector2(Officer.POST.x, Officer.POST.z) + Vector2(sin(mid), cos(mid)) * 3.0
	var thing := await _with_burger(ahead, ahead + Vector2(-1.0, 0.0))
	var thing_id := thing.get_instance_id()
	var net := off.find_child("Net", true, false) as Node3D
	r = await _watch(off, thing, Officer.LEFT_HAND, Officer.SWEEP_TIME + 8.0, net)
	_report("the catcher", r, "pick_up")
	var freed := await _until(func(): return not is_instance_id_valid(thing_id), 1.0)
	_check("the catcher: his net, in his right hand while his left picks it up, never into the ground", settled
		and r.net_low > 0.05, "its foot at least %.3f m up" % r.net_low)
	_check("the catcher: then, as before, it goes in the van and he walks back to his post", freed
		and off.returning and off.state == S.JOB, "freed %s, returning %s, state %d" % [freed, off.returning,
		off.state])
	_finish()


func _finish() -> void:
	print("%d/%d checks passed" % [_checks - _failed, _checks])
	if level:
		level.queue_free()
	await _wait(2)
	quit(1 if _failed > 0 else 0)

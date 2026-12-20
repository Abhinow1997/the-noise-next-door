extends SceneTree
## Level 2's diner patio: the customer, her phone and the pie, task 2 (CHANGE-BRIEF.md, revised 18 Dec 2026: "what phase
## 3 of the city builds, the customer and the pie"), through the real game from F1's city start, with real input (the
## keys as input events), the traffic and the arrival held off. It checks:
##   - the patio: two tables and four chairs where the canvas has them, the empty chair a hop-up and no other; the pie on
##     table B; the town's walkways round the chairs;
##   - the customer: the girl's rig, sitting in table B's west chair facing east, her phone in her hands; her two new
##     clips, `scroll` and `look_round`, looping; she hears nothing and isn't one the town's noises reach;
##   - her loop: eat, scroll, look round, over and over, each as long as customer.gd has it, every third scroll a ding
##     (its sound, and 8 s); how far she sees at each, and her clip;
##   - the side door (since 18 Dec 2026, "the customer's start, and the cook out of the side door"): in the diner's back
##     wall at its patio corner, drawn only, the cook's spot out of it on the walkways;
##   - seen and unseen: scrolling she doesn't see him 1.5 m off in front of her; eating she does: she starts up out of her
##     chair (`scared`), a "!" over her, for START; the cook comes out of the side door after him, a "!" over him, catches
##     him, and goes straight back in by it, not after him again on his way though he sees him; back in, she doesn't call
##     him again till CALL_REST, though she sees him, and then she does;
##   - task 2: while she scrolls, F onto the empty chair and E: the task ticks, the pie's in his jaws, she never saw him;
##     since 19 Dec 2026 ("the pie on the table, taken with his own grab, turned to it"): the pie lies on its plate at
##     the table's edge, a thing of its own; from the ground, E by the table doesn't take it; up on the chair, E turns
##     him on the spot to it, he leans to it and it comes up off its plate into his jaws, the plate left on the table,
##     and the task ticks as it's his;
##   - caught with it: she sees him as she looks round, the cook catches him, he drops the pie, keeps the beanie, and the
##     cook carries it in by the side door; the task stays done.
## Run it from the project folder:
##   bash scripts/run-test.sh test_pie.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 18 Dec 2026; the pie's take changed on 19 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const Patio := preload("res://scripts/diner_patio.gd")
const Customer := preload("res://scripts/customer.gd")
const Cook := preload("res://scripts/cook.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const WornBeanie := preload("res://scripts/worn_beanie.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## Out of everyone's way, in the back lane east of the yard, in the dark between two lampposts' pools (town_light.gd),
## so her eyes' reach is read as it is on the patio. Since 19 Dec 2026; it was (58.0, -1.0), in a pool.
const AWAY := Vector2(50.0, -1.0)
## In front of her, south-east of her across the table, 1.5 m from her eyes.
const IN_FRONT := Vector2(32.6, -11.6)
## South of the empty chair, facing it, to hop up.
const BELOW_CHAIR := Vector2(33.55, -11.85)
## On the ground by table B's east edge, facing the pie on it (since 19 Dec 2026), his mouth under its edge.
const BY_TABLE := Vector2(33.2, -12.35)
## Just south of the side door, where the cook sees him on his way back in and she doesn't (5.1 m from her eyes).
const BY_SIDE_DOOR := Vector2(35.0, -8.9)

var level: Node
var city: Node3D
var player: Player
var patio: Patio
var customer: Customer
var cook: Cook
var folk: Node
var tasks
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's diner patio: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _load_city() -> void:
	Highway.held_off = true
	CityArrival.held_off = true
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	cook = level.get("cook")
	customer = level.get("customer")
	folk = level.get("town_folk")
	tasks = level.get("tasks")
	patio = city.get("patio") if city else null
	if tasks:
		tasks.reveal()


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _tap(action: String) -> void:
	_event(action, true)
	await _wait(2)
	_event(action, false)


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


func _press_strength(action: String, strength: float) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	ev.strength = strength
	Input.parse_input_event(ev)


func _stand(at: Vector2, toward: Vector2) -> void:
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(3)


func _walk_to(to: Vector2, most := 4.0) -> void:
	for i in _secs(most):
		var d := to - _v2(player.global_position)
		if d.length() < 0.25:
			break
		if i % 6 == 0:
			_move(d.normalized())
		await physics_frame
	_move(Vector2.ZERO)
	await _wait(2)


func _until(done: Callable, most: float) -> float:
	for i in _secs(most):
		if done.call():
			return float(i) / Engine.physics_ticks_per_second
		await physics_frame
	return -1.0


## Waits for her to start `what`: the tick it starts on.
func _start_of(what: int, most: float) -> float:
	await _until(func(): return customer.doing != what, most)
	return await _until(func(): return customer.doing == what, most)


func _run() -> void:
	await _load_city()
	if patio == null or customer == null or cook == null:
		_check("the city builds the patio, the customer and the cook", false, "%s %s %s" % [patio, customer, cook])
		_finish()
		return
	await _stand(AWAY, AWAY + Vector2(1, 0))

	# --- The patio ---
	var hop_ups := []
	for body in patio.find_children("*", "StaticBody3D", false, false):
		if body.is_in_group("hop_up"):
			hop_ups.append(String(body.name))
	var b := Vector2(Patio.TABLE_B.x, Patio.TABLE_B.y)
	_check("the patio: tables A and B where the canvas has them, four chairs, the empty chair (0.45 m) the one hop-up",
		hop_ups == ["EmptyChair"] and patio.get_node_or_null("TableA") != null and patio.get_node_or_null("TableB") != null
		and patio.find_children("*Chair*", "StaticBody3D", false, false).filter(func(c): return not String(c.name).ends_with("Back")).size() == 4,
		"hop-ups %s" % [hop_ups])
	var plate: Node3D = patio.get_node("PlateOnTable")
	var lying: RigidBody3D = patio.pie
	_check("the pie on table B, on its plate on its top, toward the empty chair at its edge: a thing of its own, the "
		+ "diner's food, still, the cook's, sparkling", lying != null and lying.is_in_group("food") and lying.freeze
		and lying.has_meta("town_loot") and lying.is_in_group("shiny") and plate.visible
		and absf(plate.global_position.y - Patio.TABLE_HIGH) < 0.01
		and absf(lying.global_position.y - Patio.TABLE_HIGH - Patio.PLATE_THICK) < 0.01
		and _v2(lying.global_position).distance_to(_v2(plate.global_position)) < 0.01
		and lying.global_position.x - b.x > Patio.PIE_AT - 0.01,
		"%s on the plate at %s" % [lying.global_position if lying else null, plate.global_position])
	var map: RID = player.get_world_3d().navigation_map
	var near_seat := NavigationServer3D.map_get_closest_point(map, patio.empty_seat())
	var near_hers := NavigationServer3D.map_get_closest_point(map, patio.her_seat())
	_check("the town's walkways go round the chairs", _v2(near_seat - patio.empty_seat()).length() > 0.2
		and _v2(near_hers - patio.her_seat()).length() > 0.2, "%.2f, %.2f m off their middles" % [
		_v2(near_seat - patio.empty_seat()).length(), _v2(near_hers - patio.her_seat()).length()])
	var door_mid := Vector3((Patio.SIDE_DOOR.x + Patio.SIDE_DOOR.y) * 0.5, 1.0, Patio.BACK_Z + 0.07)
	var query := PhysicsPointQueryParameters3D.new()
	query.position = door_mid
	var solid_there: int = player.get_world_3d().direct_space_state.intersect_point(query).size()
	var near_door := NavigationServer3D.map_get_closest_point(map, Cook.SIDE_DOOR)
	_check("the side door: in the diner's back wall at its patio corner, its window lit, drawn only; the cook's spot out of it on the walkways",
		patio.get_node_or_null("SideDoorWindow") != null and _v2(Cook.SIDE_DOOR - door_mid).length() < 0.5
		and solid_there == 0 and _v2(near_door - Cook.SIDE_DOOR).length() < 0.05,
		"%.2f m from the door's middle, %d solid in it, %.2f m off the walkways, %.2f m from the empty chair" % [
		_v2(Cook.SIDE_DOOR - door_mid).length(), solid_there, _v2(near_door - Cook.SIDE_DOOR).length(),
		_v2(Cook.SIDE_DOOR - patio.empty_seat()).length()])

	# --- The customer ---
	var anim: AnimationPlayer = customer.anim
	var loops: bool = anim != null and anim.has_animation("scroll") and anim.has_animation("look_round") \
		and anim.get_animation("scroll").loop_mode == Animation.LOOP_LINEAR \
		and anim.get_animation("look_round").loop_mode == Animation.LOOP_LINEAR
	var facing := Vector3(sin(customer.rotation.y), 0, cos(customer.rotation.y))
	var seat_off := _v2(customer.global_position) - _v2(patio.her_seat() + Vector3(Customer.SIT_BACK, 0, 0))
	_check("the customer: the girl's rig, in table B's west chair facing east; her clips scroll and look_round, looping",
		customer.rig.ends_with("simple_girl.glb") and loops and seat_off.length() < 0.01 and facing.x > 0.99,
		"loops %s, %.3f m off, facing %s" % [loops, seat_off.length(), facing])
	var phone_ok := false
	for i in 3:
		await process_frame
	if anim:
		var skel: Skeleton3D = customer.model.find_children("*", "Skeleton3D", true, false)[0]
		var l := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("mano_L"))
		var r := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("mano_R"))
		phone_ok = customer.phone.global_position.distance_to((l.origin + r.origin) * 0.5) < 0.12
	_check("her phone between her hands", phone_ok, customer.phone.global_position)
	_check("she hears nothing and isn't one of those the town's noises reach; she never leaves her chair",
		not folk.people.has(customer) and not customer.can_react(), folk.people.size())

	# --- Her loop: eat, scroll, look round; every third scroll a ding (counted from after one) ---
	await _start_of(Customer.Doing.DING, 60.0)
	await _start_of(Customer.Doing.EAT, 30.0)
	var log: Array = []
	var clips: Dictionary = {}
	var sights: Dictionary = {}
	var t := 0
	var was: int = customer.doing
	var since := 0
	var dinged := false
	var dings_before: int = customer.dings
	while log.size() < 9 and t < _secs(60.0):
		await physics_frame
		t += 1
		var now: int = customer.doing
		if now != was:
			log.append([Customer.Doing.keys()[was], float(t - since) / Engine.physics_ticks_per_second])
			was = now
			since = t
			if now == Customer.Doing.DING:
				dinged = customer.get_node("Ding").playing and customer.get_node("Ding").stream != null
		if t - since == _secs(0.5):
			clips[Customer.Doing.keys()[now]] = anim.assigned_animation if anim else ""
			sights[Customer.Doing.keys()[now]] = customer.eyes.reach
	var want := [["EAT", 6.0], ["SCROLL", 6.0], ["LOOK_ROUND", 3.0], ["EAT", 6.0], ["SCROLL", 6.0],
		["LOOK_ROUND", 3.0], ["EAT", 6.0], ["DING", 8.0], ["LOOK_ROUND", 3.0]]
	var order_ok := log.size() == want.size()
	for i in mini(log.size(), want.size()):
		order_ok = order_ok and log[i][0] == want[i][0] and absf(log[i][1] - want[i][1]) <= 1.5 / Engine.physics_ticks_per_second
	_check("her loop: eat 6 s, scroll 6 s, look round 3 s, over and over; every third scroll a ding, 8 s", order_ok,
		", ".join(log.map(func(e): return "%s %.2f" % e)))
	_check("each ding: the phone's ding plays", dinged and customer.dings == dings_before + 1, customer.dings - dings_before)
	_check("her clips: eating sit, scrolling and the ding scroll, looking round look_round", clips.get("EAT") == "sit"
		and clips.get("SCROLL") == "scroll" and clips.get("DING") == "scroll" and clips.get("LOOK_ROUND") == "look_round", clips)
	_check("how far she sees: 2 m eating, 0.6 m scrolling, 3.5 m looking round, 0.4 m after a ding (the brief's)",
		is_equal_approx(sights.get("EAT", 0.0), 2.0) and is_equal_approx(sights.get("SCROLL", 0.0), 0.6)
		and is_equal_approx(sights.get("LOOK_ROUND", 0.0), 3.5) and is_equal_approx(sights.get("DING", 0.0), 0.4), sights)

	# --- Unseen while she scrolls, seen while she eats: the cook comes ---
	await _start_of(Customer.Doing.SCROLL, 30.0)
	await _stand(IN_FRONT, IN_FRONT + Vector2(1, 0))
	var calls_before: int = customer.calls
	var seen_scrolling := false
	for i in _secs(4.0):
		await physics_frame
		seen_scrolling = seen_scrolling or customer.eyes.seeing
	var eyes_at := customer.eyes.global_position
	_check("scrolling, she doesn't see him standing %.1f m off in front of her" % _v2(player.global_position - eyes_at).length(),
		not seen_scrolling and customer.calls == calls_before, "seen %s" % seen_scrolling)
	await _stand(AWAY, AWAY + Vector2(1, 0))
	# Her eating's start with the cook inside (his first run, 45 s in, can take the one before), so that he's back in
	# while she's still eating, for her rest below.
	var eat_start := func() -> bool:
		return customer.doing == Customer.Doing.EAT and customer.doing_t < 0.05 and cook.inside \
			and cook.state == TownPerson.State.JOB
	await _until(eat_start, 60.0)
	var was_inside: bool = cook.inside
	var catches_before: int = cook.catches
	await _stand(IN_FRONT, IN_FRONT + Vector2(1, 0))
	var seen := await _until(func(): return customer.calls > calls_before, 1.0)
	var out_at := cook.global_position
	var chasing: bool = cook.state == TownPerson.State.CHASE and not cook.inside
	var hz := float(Engine.physics_ticks_per_second)
	_check("eating, she sees him there: she starts up out of her chair (scared), a \"!\" over her", seen >= 0.0
		and anim.assigned_animation == "scared" and customer.alert_mark(), "seen %.2f s, clip %s, mark %s" % [seen,
		anim.assigned_animation, customer.alert_mark()])
	_check("and the cook comes out of the side door after him, a \"!\" over him", chasing and was_inside
		and _v2(out_at - Cook.SIDE_DOOR).length() < 0.1 and cook.alert_mark(), "cook %s, was inside %s, %.2f m from the side door, mark %s" % [
		TownPerson.State.keys()[cook.state], was_inside, _v2(out_at - Cook.SIDE_DOOR).length(), cook.alert_mark()])
	# Her start, his catch, and his way back in: where he sees him (just south of the side door, put there once he's
	# landed from the shoo), and she doesn't.
	var caught := -1.0
	var start_over := -1.0
	var clip_after := ""
	var put_by_door := false
	var saw_him := false
	var chased_again := false
	var in_at := Vector3.ZERO
	var home := -1.0
	for i in _secs(15.0):
		await physics_frame
		var at_t := float(i + 1) / hz
		if caught < 0.0 and cook.catches > catches_before:
			caught = at_t
		if start_over < 0.0 and not customer.alert_mark():
			start_over = at_t
		if start_over >= 0.0 and clip_after == "" and at_t >= start_over + 0.1:
			clip_after = anim.assigned_animation
		if caught >= 0.0 and not put_by_door and not player.is_hopping():
			put_by_door = true
			player.place(Vector3(BY_SIDE_DOOR.x, 0.02, BY_SIDE_DOOR.y))
			player.velocity = Vector3.ZERO
		if put_by_door and cook.state == TownPerson.State.JOB and cook.eyes.seeing:
			saw_him = true
		if caught >= 0.0 and cook.state == TownPerson.State.CHASE:
			chased_again = true
		if cook.inside:
			home = at_t
			in_at = cook.global_position
			if clip_after != "":
				break
	_check("her start lasts START (%.1f s), the \"!\" with it, then she's back at her loop" % Customer.START,
		absf(start_over - Customer.START) <= 1.5 / hz and clip_after == "sit", "%.3f s, then %s" % [start_over, clip_after])
	var beanie := player.find_children("*", "", true, false).any(func(n): return n.get_script() == WornBeanie)
	_check("the cook catches him: shooed, the beanie kept", caught >= 0.0 and beanie, "caught %.2f s" % caught)
	_check("then he goes straight back in by the side door, not after him again on his way, though he sees him",
		home >= 0.0 and saw_him and not chased_again and _v2(in_at - Cook.SIDE_DOOR).length() < 0.2,
		"in %.2f s, saw him %s, chased again %s, %.2f m from the side door" % [home, saw_him, chased_again,
		_v2(in_at - Cook.SIDE_DOOR).length()])
	# Back in: she doesn't call him again till CALL_REST, though she sees him; then she does.
	calls_before = customer.calls
	await _stand(IN_FRONT, IN_FRONT + Vector2(1, 0))
	print("  (back in: she's at %s, %.2f s in; he's %.2f m from her eyes)" % [Customer.Doing.keys()[customer.doing],
		customer.doing_t, _v2(player.global_position - customer.eyes.global_position).length()])
	var seen_resting := false
	var called_at := -1.0
	for i in _secs(20.0):
		await physics_frame
		var at_t := float(i + 1) / hz
		if customer.calls > calls_before:
			called_at = at_t
			break
		if customer.eyes.seeing and at_t < Customer.CALL_REST - 0.1:
			seen_resting = true
	_check("back in, she doesn't call him again till CALL_REST (%.0f s), though she sees him; then she does" % Customer.CALL_REST,
		seen_resting and called_at >= Customer.CALL_REST - 0.1, "seen resting %s, called %.2f s after" % [seen_resting,
		called_at])
	await _stand(AWAY, AWAY + Vector2(1, 0))
	await _until(func(): return cook.inside and cook.state == TownPerson.State.JOB, 20.0)

	# --- Task 2: while she scrolls, F onto the empty chair and E ---
	await _start_of(Customer.Doing.SCROLL, 30.0)
	calls_before = customer.calls
	# From the ground by the table, E doesn't take it: it's up there (camp_food.gd HIGH, UP_THERE).
	await _stand(BY_TABLE, _v2(lying.global_position))
	var mouth_off: float = _v2(player.model.mouth.global_position).distance_to(_v2(lying.global_position))
	await _tap("grab")
	await _wait(_secs(0.5))
	_check("from the ground by the table, his mouth under the pie, E doesn't take it", player.held == null
		and patio.pie == lying and lying.freeze and not tasks.is_done("pie"),
		"mouth %.2f m from it across, held %s" % [mouth_off, player.held])
	await _stand(BELOW_CHAIR, BELOW_CHAIR + Vector2(0, -1))
	await _tap("jump")
	var up := await _until(func(): return patio.on_seat(player) and not player.is_hopping(), 1.5)
	_check("F onto the empty chair: he's up on its seat", up >= 0.0, "feet %.2f m up at %s" % [player.global_position.y,
		_v2(player.global_position)])
	await _wait(_secs(0.5))
	var lay_at := lying.global_position
	var to_pie := _v2(lay_at - player.global_position)
	var facing_off := func() -> float:
		return absf(angle_difference(player.rotation.y, atan2(-(lay_at.x - player.global_position.x),
			-(lay_at.z - player.global_position.z))))
	var off_before: float = facing_off.call()
	await _tap("grab")
	var turned := -1.0
	var off_seat := false
	var most_reach := 0.0
	var held_at := -1
	var ticked_at := -1
	var start_at := player.global_position
	for i in _secs(1.0):
		await physics_frame
		off_seat = off_seat or not patio.on_seat(player)
		most_reach = maxf(most_reach, player.model.reach)
		if turned < 0.0 and player.held == lying:
			turned = float(i) / Engine.physics_ticks_per_second
		if held_at < 0 and player.held == lying:
			held_at = i
		if ticked_at < 0 and tasks.is_done("pie"):
			ticked_at = i
	var off_after: float = facing_off.call()
	_check("E there: he turns on the spot to the pie, on the chair all the while, and takes it as he faces it",
		off_before > 1.2 and off_after < 0.1 and not off_seat and turned >= 0.0 and turned <= Player.TAKE_TURN_MOST + 0.02
		and _v2(player.global_position - start_at).length() < 0.25,
		"%.2f rad off facing it, then %.2f, turned in %.2f s, moved %.2f m, on the chair %s (from %.2f m off it)" % [
			off_before, off_after, turned, _v2(player.global_position - start_at).length(), not off_seat, to_pie.length()])
	var mouth_now: Vector3 = player.model.mouth.global_position
	_check("he leans to it, and it comes up off its plate into his jaws, the plate left on the table", most_reach > 0.3
		and player.held == lying and mouth_now.distance_to(lying.global_position) < 0.15 and plate.visible
		and lying.global_position.distance_to(lay_at) > 0.05,
		"reach to %.2f, %.3f m from his mouth, plate %s" % [most_reach, mouth_now.distance_to(lying.global_position),
			plate.visible])
	_check("as it's his, task 2 ticks, and it's the cook's to take back", held_at >= 0 and ticked_at >= 0
		and ticked_at - held_at <= 2 and patio.pie == lying and lying.has_meta("town_loot"),
		"held on tick %d, ticked on tick %d" % [held_at, ticked_at])
	_check("she never saw him, scrolling", customer.calls == calls_before and customer.doing == Customer.Doing.SCROLL,
		"calls %d, %s" % [customer.calls - calls_before, Customer.Doing.keys()[customer.doing]])
	var e_again: bool = patio.take.usable_by(player)
	_check("once: E at the table no longer takes anything", not e_again, e_again)

	# --- Caught with it: the cook takes it back in ---
	await _stand(Vector2(34.0, -9.0), Vector2(34.0, -8.0))
	var held_now: bool = player.held == patio.pie
	await _start_of(Customer.Doing.LOOK_ROUND, 30.0)
	while cook.state != TownPerson.State.JOB or (not cook.inside and cook.run != Cook.Run.INSIDE):
		await physics_frame
	await _stand(IN_FRONT, IN_FRONT + Vector2(1, 0))
	catches_before = cook.catches
	var seen_again := await _until(func(): return customer.calls > calls_before, 1.0)
	var caught_again := await _until(func(): return cook.catches > catches_before, 10.0)
	await _wait(_secs(0.6))
	var pie := patio.pie
	_check("looking round, she sees him with it; the cook catches him: he drops the pie, keeps the beanie", held_now
		and seen_again >= 0.0 and caught_again >= 0.0 and player.held == null and is_instance_valid(pie),
		"seen %.2f s, caught %.2f s, held %s" % [seen_again, caught_again, player.held])
	await _stand(AWAY, AWAY + Vector2(1, 0))
	var kept: WeakRef = weakref(pie)
	var taken := await _until(func(): return cook.carrying == kept.get_ref(), 8.0)
	var where := [Vector3.ZERO]
	var gone := await _until(func():
		where[0] = cook.global_position
		return kept.get_ref() == null, 25.0)
	_check("the cook takes the pie back and carries it in by the side door; task 2 stays done", taken >= 0.0
		and gone >= 0.0 and tasks.is_done("pie") and _v2(where[0] - Cook.SIDE_DOOR).length() < 0.2,
		"in hand %.2f s, gone %.2f s on, %.2f m from the side door" % [taken, gone, _v2(where[0] - Cook.SIDE_DOOR).length()])

	_finish()


func _finish() -> void:
	print("Level 2's diner patio: %d checks, %d failed" % [_checks, _failed])
	Highway.held_off = false
	CityArrival.held_off = false
	quit(1 if _failed > 0 else 0)

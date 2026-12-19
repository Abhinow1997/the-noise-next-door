extends SceneTree
## Trip a camper with the crate's rope (camp_trip.gd, CHANGE-BRIEF.md's revision of 27 Nov 2026, "a trip line takes
## the balloons' place"), through the real level at the developer menu's "free" point, the campers' sight off (as
## `--dev-unseen` has it), with real input (Input.parse_input_event and the actions held). It checks:
##   - since 15 Dec 2026 the rope's task is on the camp's list again, in the bear bag's place (CHANGE-BRIEF.md's
##     revision of that day), its name 4 to 7 words, its hint 5 at most, as from 27 Nov to 8 Dec 2026; the balloons are
##     gone. (From 8 to 15 Dec 2026 it had no task of its own: the cake's was the rope's.)
##   - the gear corner: the crate (a ledge to hop up onto) and the barrel beside it, the coil on the barrel's lid;
##   - from the ground by the barrel, E doesn't take the coil; F hops him up onto the crate, and there E does;
##   - with the coil, the spots he could tie at twinkle; holding E at one for TIE_TIME ties the first end, and he
##     still has the coil;
##   - walking off further than ROPE_LEN, the rope pulls it out of his mouth; it lies at the rope's end, and E
##     takes it again;
##   - with one end tied, a second spot is his to tie at only if it's within ROPE_LEN and the line keeps clear of
##     the fire; holding E at one ties the line across, the coil left lying at its foot, not his to take;
##   - the campers' routines walk someone into it (the low-poly man's moved on to his next step, as tasks_test.gd
##     moves theirs on): they go over forward (`stumble`), the first fall ticks the rope's task, once (since 15 Dec
##     2026, as from 27 Nov to 8 Dec 2026), the fall's heard (someone else wonders),
##     the second knot gives and the coil's his to take again;
##   - they lie there a moment, get up (`stumble_up`), and are confused where they fell ("?", SEARCH);
##   - with his mouth empty, holding E at the knot unties it, and the coil's in his mouth;
##   - tied across again, the camper chasing him (PURSUE, as in the cake's chase) runs over it, goes over, gets up and
##     is after him again;
##   - since 7 Dec 2026 (the rope across his way, camp_finale.gd): the picnic table's two north legs are places to tie
##     at, at its north leg frame's feet; and since 15 Dec 2026 (CHANGE-BRIEF.md, "the bear bag on her head is the
##     finale", F11) the camper on the move with the cake in his hands never goes over it: fetching it out to the table,
##     carrying it lit to the girl, or taking it back (camp_person.gd `can_trip`). From 7 to 15 Dec 2026 he went over it
##     while he carried it lit to her (`carrying_to_her`), the rope across his way.
## Run it from the project folder:
##   bash scripts/run-test.sh test_trip_line.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 27 Nov 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampTrip := preload("res://scripts/camp_trip.gd")
const CampPerson := preload("res://scripts/camp_person.gd")

## The line tied in the test: from the party table's east leg south to the north end of the log seat west of the
## fire, across the low-poly man's way between dancing and his drink at the cooler (the scratch run of 27 Nov 2026,
## the table's leg to the log: crossed 18 times in 10 minutes by him, and by the camper).
const FROM := "table leg east"
const TO := "log 0 end a"
const WAIT_TRIP := 90.0

var level: Node
var camp: Node
var player: Node3D
var trip: CampTrip
var _checks := 0
var _failed := 0


func _initialize() -> void:
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("Trip a camper with the crate's rope: the real level at the developer menu's \"free\" point, %d physics ticks a second"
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


## Presses or lets go of `action`, as a key would: the event, and the action held.
func _act(action: String, on: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = on
	Input.parse_input_event(ev)
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _tap(action: String) -> void:
	_act(action, true)
	await _wait(3)
	_act(action, false)
	await _wait(3)


## E held for `seconds` (and a little more).
func _hold_e(seconds: float) -> void:
	_act("grab", true)
	await _wait(int(ceil(seconds * 60.0)) + 6)
	_act("grab", false)
	await _wait(3)


## Put on the ground `back` m from `at`, on its side toward `from_side`, facing it.
func _stand_at(at: Vector3, from_side: Vector3, back: float) -> void:
	var out := Vector3(from_side.x - at.x, 0.0, from_side.z - at.z)
	out = out.normalized() if out.length() > 0.01 else Vector3.BACK
	var spot := Vector3(at.x, 0.02, at.z) + out * back
	player.global_basis = Basis(Vector3.UP, atan2(out.x, out.z))
	player.place(spot)
	await _wait(12)


func _words(text: String) -> int:
	return text.split(" ", false).size()


func _run() -> void:
	await _wait(30)
	camp = level.get("campsite")
	player = level.get("player")
	camp.cones_on = false
	trip = camp.get("trip")
	var tasks = camp.tasks
	var task: Dictionary = {}
	for t: Dictionary in tasks.list:
		if t.id == "trip":
			task = t
	var ids := " ".join(tasks.list.map(func(t: Dictionary) -> String: return t.id))
	# Since 15 Dec 2026 (the author: "keep it and make it the replacement for the crown her head task of just trip
	# someone"), the rope's task again, as from 27 Nov to 8 Dec 2026, in the bear bag's place. From 8 to 15 Dec 2026 it
	# had none (the author then: "intro humans to ground needs to be removed now with cake its two times").
	_check("the rope's task is on the camp's list, in the bear bag's place, its name 4 to 7 words and its hint 5 at most: "
		+ "\"%s\", \"%s\"; no balloons" % [task.get("text", ""), task.get("hint", "")], task.get("camp", false)
		and _words(task.get("text", "")) >= 4 and _words(task.get("text", "")) <= 7 and _words(task.get("hint", "")) <= 5
		and not task.get("done", true) and tasks.shown().has(task) and ids.contains("tent trip scare")
		and not ids.contains("bearbag") and not ids.contains("balloons") and camp.get("balloons") == null, ids)
	# Each tick of the rope's task, counted (a lambda can't set a local of its own).
	var trip_ticks: Array[int] = [0]
	tasks.ticked.connect(func(id: String) -> void:
		if id == "trip":
			trip_ticks[0] += 1)

	var coil: RigidBody3D = trip.coil
	var crate: StaticBody3D = trip.crate
	var barrel: StaticBody3D = trip.barrel
	var on_lid := Vector2(coil.global_position.x - barrel.global_position.x, coil.global_position.z - barrel.global_position.z)
	_check("the gear corner: the crate, a ledge to hop up onto, the barrel at its side, the coil on the barrel's lid (%.2f m up)"
		% coil.global_position.y, crate.is_in_group("hop_up") and crate.global_position.distance_to(barrel.global_position) < 0.7
		and on_lid.length() < 0.02 and absf(coil.global_position.y - CampTrip.BARREL.y) < 0.02 and coil.is_in_group("grabbable"),
		coil.global_position)

	# On the ground by the barrel, south of it, facing it: E doesn't take the coil (it's up out of his reach).
	await _stand_at(barrel.global_position, barrel.global_position + Vector3(0, 0, 1), 0.5)
	await _tap("grab")
	_check("on the ground by the barrel, E doesn't take the coil (it's up out of his reach)", player.held != coil, player.held)

	# West of the crate, facing it (east), F: up onto the crate. There, facing the barrel, E takes the coil.
	var east := (barrel.global_position - crate.global_position).normalized()
	await _stand_at(crate.global_position, crate.global_position - east, 0.75)
	await _tap("jump")
	await _wait(40)
	var up_y: float = player.global_position.y
	_check("F hops him up onto the crate (%.2f m up)" % up_y, absf(up_y - CampTrip.CRATE.y) < 0.04 and player.is_on_floor(), up_y)
	player.global_basis = Basis(Vector3.UP, atan2(-east.x, -east.z))
	await _wait(6)
	await _tap("grab")
	await _wait(40)
	_check("up there, E takes the coil in his mouth", player.held == coil, player.held)

	# To the first spot, and the twinkles.
	var a: int = trip.spot_named(FROM)
	var b: int = trip.spot_named(TO)
	var a_at: Vector3 = trip.spots[a].at
	var b_at: Vector3 = trip.spots[b].at
	await _stand_at(a_at, b_at, float(trip.spots[a].r) + 0.42)
	var glinting: Array = level.bubbles.glinting()
	_check("with the coil, the spots he could tie at twinkle (%s's among them)" % FROM,
		trip.tie_ok(a) and not trip._glints[a].get_meta("found", true) and glinting.has(trip._glints[a]), glinting.size())
	await _hold_e(CampTrip.TIE_TIME)
	_check("holding E at %s for %.1f s ties the first end there; he still has the coil" % [FROM, CampTrip.TIE_TIME],
		trip.first == a and trip.second < 0 and player.held == coil, "%d %d" % [trip.first, trip.second])

	# Walking off north-east, into the open, further than the rope reaches: it's pulled out of his mouth.
	var from_knot := 0.0
	_act("move_forward", true)
	_act("move_right", true)
	for i in 600:
		await physics_frame
		if player.held != coil:
			break
	_act("move_forward", false)
	_act("move_right", false)
	await _wait(30)
	from_knot = Vector2(coil.global_position.x - a_at.x, coil.global_position.z - a_at.z).length()
	_check("walking off further than %.1f m, the rope pulls the coil out of his mouth; it lies at its end (%.2f m from the knot)"
		% [CampTrip.ROPE_LEN, from_knot], player.held != coil and from_knot <= CampTrip.ROPE_LEN + 0.25 and from_knot > 3.0,
		from_knot)
	await _stand_at(coil.global_position, a_at, 0.55)
	await _tap("grab")
	await _wait(30)
	_check("E takes the coil up again", player.held == coil, player.held)

	# Which spots he could tie the other end at now: within reach of the first, the line clear of the fire.
	var too_far := 0
	var through_fire := 0
	var matches := true
	var fire: Vector2 = camp.FIRE
	for j in trip.spots.size():
		if j == a:
			continue
		var pj: Vector3 = trip.spots[j].at
		var length := Vector2(pj.x - a_at.x, pj.z - a_at.z).length()
		var near := Geometry2D.get_closest_point_to_segment(fire, Vector2(a_at.x, a_at.z), Vector2(pj.x, pj.z)).distance_to(fire)
		var should: bool = trip.spots[j].up.call() and length >= CampTrip.MIN_LEN and length <= CampTrip.ROPE_LEN \
			and near >= CampTrip.FIRE_CLEAR
		matches = matches and trip.tie_ok(j) == should and trip._glints[j].get_meta("found", true) == not should
		if length > CampTrip.ROPE_LEN:
			too_far += 1
		elif near < CampTrip.FIRE_CLEAR:
			through_fire += 1
	_check("with one end tied, the other end only within %.1f m and with the line clear of the fire (%d too far, %d through the fire)"
		% [CampTrip.ROPE_LEN, too_far, through_fire], matches and too_far > 0 and through_fire > 0 and trip.tie_ok(b),
		"%d %d" % [too_far, through_fire])

	await _stand_at(b_at, a_at, float(trip.spots[b].r) + 0.42)
	await _hold_e(CampTrip.TIE_TIME)
	var lying := Vector2(coil.global_position.x - b_at.x, coil.global_position.z - b_at.z).length()
	_check("holding E at %s ties the line across, %.2f m up; the coil's left lying at its foot (%.2f m off), not his to take"
		% [TO, CampTrip.KNOT_Y, lying], trip.taut() and trip.first == a and trip.second == b and player.held != coil
		and lying < 0.5 and not coil.is_in_group("grabbable"), "%d %d" % [trip.first, trip.second])

	# Out of the way, north of the table, and the campers go about their routines till one walks into it.
	player.place(Vector3(fire.x - 6.0, 0.02, fire.y - 8.0))
	# (Who went over first, in an array: a lambda can't set a local of its own.)
	var fell: Array[CampPerson] = []
	for p: CampPerson in camp.people:
		p.tripped.connect(func() -> void: fell.append(p))
	# The low-poly man on to his next step now: from dancing to his drink, or back, his way crosses the line.
	camp.dancers[0]._step_left = 0.01
	var ticks := 0
	while fell.is_empty() and ticks < int(WAIT_TRIP * 60.0):
		await physics_frame
		ticks += 1
	if fell.is_empty():
		_check("someone walks into it within %.0f s" % WAIT_TRIP, false, "nobody")
		_finish()
		return
	var who: CampPerson = fell[0]
	await _wait(2)
	var clip: String = who.anim.current_animation if who.anim else ""
	var wondering: Array = camp.people.filter(func(p: CampPerson) -> bool: return p != who and p.state == CampPerson.State.INVESTIGATE)
	_check("after %.1f s, %s walks into it and goes over forward (%s)" % [ticks / 60.0, who.role, clip],
		who.state == CampPerson.State.FALLEN and clip == CampPerson.STUMBLE, who.name)
	_check("the first fall ticks the rope's task, Introduce a camper to the ground, once (%d)" % trip_ticks[0],
		tasks.is_done("trip") and trip_ticks[0] == 1, trip_ticks[0])
	await _wait(20)
	wondering = camp.people.filter(func(p: CampPerson) -> bool: return p != who and p.state == CampPerson.State.INVESTIGATE)
	_check("the fall's heard: someone else wonders about it (%d)" % wondering.size(), wondering.size() > 0, wondering.size())
	_check("the second knot gives: the rope lies slack from the first, and the coil's his to take again",
		trip.first == a and trip.second < 0 and coil.is_in_group("grabbable"), "%d %d" % [trip.first, trip.second])

	# (Counted from the tick they went over: 22 ticks have gone since.)
	var down_for := 22
	while who.state == CampPerson.State.FALLEN and down_for < 600:
		await physics_frame
		down_for += 1
	var rise_clip: String = who.anim.current_animation if who.anim else ""
	var rose := 0
	while who.state == CampPerson.State.RISE and rose < 600:
		await physics_frame
		rose += 1
	_check("they lie there %.1f s, get up (%s, %.1f s), and are confused where they fell (%s)"
		% [down_for / 60.0, rise_clip, rose / 60.0, CampPerson.State.keys()[who.state]],
		down_for / 60.0 >= CampPerson.STUMBLE_LIE and rise_clip == CampPerson.STUMBLE_UP
		and who.state == CampPerson.State.SEARCH, who.state)

	# Untying: at the knot, his mouth empty.
	await _stand_at(a_at, b_at, float(trip.spots[a].r) + 0.42)
	await _hold_e(CampTrip.UNTIE_TIME)
	await _wait(30)
	_check("with his mouth empty, holding E at the knot unties it, and the coil's in his mouth",
		trip.first < 0 and trip.second < 0 and player.held == coil, "%d %s" % [trip.first, player.held])

	# A chaser too: tied across again, the camper sent after him from the line's far side runs over it, goes over,
	# gets up and is after him again.
	await _stand_at(a_at, b_at, float(trip.spots[a].r) + 0.42)
	await _hold_e(CampTrip.TIE_TIME)
	await _stand_at(b_at, a_at, float(trip.spots[b].r) + 0.42)
	await _hold_e(CampTrip.TIE_TIME)
	var cross := a_at.lerp(b_at, 0.75)
	var side := Vector3(b_at.z - a_at.z, 0.0, a_at.x - b_at.x).normalized()
	player.place(Vector3(cross.x, 0.02, cross.z) + side * 2.2)
	var camper: CampPerson = camp.camper
	camper.global_position = Vector3(cross.x, 0.0, cross.z) - side * 2.2
	camper.reset_physics_interpolation()
	await physics_frame
	trip._was.clear()
	fell.clear()
	camper.pursue()
	var after := 0
	while not fell.has(camper) and after < 300:
		await physics_frame
		after += 1
	await _wait(2)
	var chased_clip: String = camper.anim.current_animation if camper.anim else ""
	_check("tied across again (%s), the camper chasing him runs over it and goes over (%s)" % [trip.taut() or fell.has(camper),
		chased_clip], fell.has(camper) and camper.state == CampPerson.State.FALLEN and chased_clip == CampPerson.STUMBLE,
		camper.state)
	var up_after := 0
	while camper.state in [CampPerson.State.FALLEN, CampPerson.State.RISE] and up_after < 900:
		await physics_frame
		up_after += 1
	_check("up again (%.1f s), he's after him again (%s)" % [up_after / 60.0, CampPerson.State.keys()[camper.state]],
		camper.state == CampPerson.State.PURSUE, camper.state)
	camper.stand_down()

	# Since 7 Dec 2026: the picnic table's north legs, where the camper's way to the girl's chair starts.
	var picnic: Vector2 = camp.PICNIC_AT[0]
	var turn := Basis(Vector3.UP, deg_to_rad(camp.PICNIC_AT[1]))
	var legs_ok := true
	var legs := []
	for side_of in [["west", -1.0], ["east", 1.0]]:
		var k: int = trip.spot_named("picnic leg %s" % side_of[0])
		var want: Vector3 = Vector3(picnic.x, 0.0, picnic.y) + turn * Vector3(camp.PICNIC_LEGS, 0.0, CampTrip.PICNIC_FOOT * side_of[1])
		if k < 0 or Vector2(trip.spots[k].at.x - want.x, trip.spots[k].at.z - want.z).length() > 0.02 or not trip.spots[k].up.call():
			legs_ok = false
		legs.append(trip.spots[k].at if k >= 0 else "missing")
	_check("the picnic table's two north legs are places to tie at, at its north leg frame's feet", legs_ok, legs)
	# Who goes over it on the move with the cake, by the stage of his cake (read in one go, then put back as it was).
	var was_state: int = camper.state
	var was_stage: int = camper.get("_cake_stage")
	var was_v: Vector3 = camper.velocity
	camper.state = CampPerson.State.CAKE
	camper.velocity = Vector3(1.1, 0.0, 0.0)
	var trips_at := {}
	for stage in [2, 14, 16]:
		camper.set("_cake_stage", stage)
		trips_at[stage] = camper.can_trip()
	camper.state = was_state
	camper.set("_cake_stage", was_stage)
	camper.velocity = was_v
	# Since 15 Dec 2026 never (CHANGE-BRIEF.md, F11). Till then: "goes over it only while he carries it lit to her (not
	# fetching it out to the table, nor taking it back)", {2: false, 14: true, 16: false}.
	_check("the camper on the move with the cake in his hands never goes over it: fetching it out to the table, carrying "
		+ "it lit to her, nor taking it back", trips_at == {2: false, 14: false, 16: false}, trips_at)
	_finish()


func _finish() -> void:
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

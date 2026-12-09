extends SceneTree
## The cake and the end of level 1 at the camp (scripts/camp_finale.gd, 23 Nov 2026; since 7 Dec 2026 the girl's
## birthday, and the trap's the raccoon's: CHANGE-BRIEF.md, "the rope across his way trips him with the cake, and the
## beanie's taken on its own"): the camper brings a cake out onto the picnic table and paces out his way to the girl's
## chair; the crate's rope tied across that way brings him out with it lit, and he trips over it into the cake face
## first; his beanie flies off, the raccoon goes for it on his own, the chase, the gate and "To be continued".
##
## In the real level (main.tscn at the developer menu's "fire" point: the open world, the fire burning; the camp's tasks
## are ticked here one by one), with the campers blind to him (campsite.gd `cones_on` off, as `--dev-unseen` has them);
## driven through the game loop with real key presses (Input.parse_input_event, and the move keys through
## Input.action_press), read each physics tick after the game's. It checks:
##   - the camper's clips: carry and present looping, stumble and stumble_up one-shots;
##   - since 9 Dec 2026, seven of the camp's eight tasks done, no cake yet and the forest loop on; the eighth, Happy
##     Birthday takes over the camp's music; he goes into his tent for it under a thought of it, carries it out in both
##     hands (`carry`) and sets it down on the picnic table's north end, unlit; then he paces out his way to her chair
##     and looks it over (`bend`), and goes back to his routine, nobody gathering; the cake isn't the raccoon's to take;
##     (till then two tasks done and then a third, CAKE_OUT_AFTER);
##   - its task goes on the TO DO list (its name 4 to 7 words, its hint 5 at most), the key task at the bottom of the
##     screen, not counted by all_done(), and since 9 Dec 2026 it's all the list shows; with no rope across his way, the
##     cake waits (till then with five done);
##   - with the rope's coil in the raccoon's mouth, his way shows on the ground as footprints, along it;
##   - the rope tied across somewhere else doesn't tick the task; untied, the coil's his again;
##   - tied across his way, it ticks the task (once); he goes to light the cake;
##   - sprung by the low-poly man walking over it, the task's back on the list, quietly (no second tick);
##   - a miss: with no rope across his way, he carries it to her and holds it out (`present`), everyone there, singing,
##     seeing only 0.3 of their sight; at the song's end the candles out, everyone back to their routines, the cake back
##     on the table, the task still not done;
##   - tied across his way again, it's ticked again and he comes again, with no wait;
##   - they all come to her chair and sing as he carries it to her; he trips over the rope (`stumble`), forward, and
##     the knot gives; the cake out of his hands, onto the ground ahead of him, then on his face (his head bone), its
##     candles out; his beanie hidden on his head, a loose one flying on ahead; the men coming round him, the girl in
##     her chair;
##   - the raccoon goes for the beanie on his own, the keys held (a move key held the other way doesn't stop him), and
##     takes it within FETCH_GIVE_UP; then the chase starts at once: the keys his, "RUN!", and the moth leads the way;
##     the camper gets up (`stumble_up`) and the cake drops off his face to the ground; the other men stamp first, then
##     go after him; the girl takes fright; once he's up, the camper goes after him too;
##   - they chase him out of the camp, never giving up; caught, he drops the beanie;
##   - since 30 Nov 2026 (the highway's phase 1), through the lane's gate in the forest's east hedge with the beanie:
##     the chase is over, the camper slams the gate behind him, angry at it, and none of them comes through; he can't
##     go back through it; on across the bare ground past it (CampFinale.AWAY_PAST), "To be continued", the keys held,
##     the chase over. (Till then: with the beanie at the forest's north-east edge, "To be continued".)
## How it measures: the rope's tie spots are picked from where his way runs (the picnic table's east leg, and a spot
## whose line from it crosses his way, or one that doesn't); the man is put across the rope on two ticks while he walks;
## the miss's 25 s song is cut short (`_song_t`).
## Run it from the project folder:
##   bash scripts/run-test.sh test_cake_finale.gd 60
## It prints PASS or FAIL per check and a count, and quits with exit code 1 if any check fails.
## Written by Claude Code on 23 Nov 2026; the song's since 7 Dec 2026, and the rope across his way since later that day.

signal ticked

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampFinale := preload("res://scripts/camp_finale.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const CampTrip := preload("res://scripts/camp_trip.gd")
const Campsite := preload("res://scripts/campsite.gd")
const Player := preload("res://scripts/player.gd")
const Forest := preload("res://scripts/forest.gd")
const S := CampPerson.State
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## The first end of the rope, at the start of his way; and the other end, tied not across it (or the first such spot).
const FIRST := "picnic leg east"
const ELSEWHERE := "picnic leg west"

var level: Node
var camp: Node
var player: CharacterBody3D
var finale: CampFinale
var camper: CampPerson
var trip

var _checks := 0
var _failed := 0
var _tick := 0
## How often the cake's task was ticked and put back (a lambda can't set a local of its own).
var _cake_ticks := 0
var _cake_reopens := 0


func _initialize() -> void:
	var probe := Probe.new()
	probe.test = self
	probe.process_physics_priority = 1000
	root.add_child(probe)
	DevMenu._next = "fire"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The cake and the end of level 1: the real level at the developer menu's \"fire\" point, %d physics"
		% Engine.physics_ticks_per_second + " ticks a second")
	_run()


class Probe extends Node:
	var test: Object

	func _physics_process(_delta: float) -> void:
		test.call("step")


func step() -> void:
	_tick += 1
	if player == null and level and level.get("player") and level.get("finale"):
		camp = level.campsite
		finale = level.finale
		camper = camp.camper
		player = level.player
		trip = camp.get("trip")
	ticked.emit()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _key(keycode: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode as Key
	ev.physical_keycode = keycode as Key
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _tap(keycode: int) -> void:
	_key(keycode, true)
	await _wait(2)
	_key(keycode, false)
	await _wait(2)


## E held for `seconds` (and a little more).
func _hold_e(seconds: float) -> void:
	_key(KEY_E, true)
	await _wait(_secs(seconds) + 6)
	_key(KEY_E, false)
	await _wait(3)


func _wait(n: int) -> void:
	for i in n:
		await ticked


func _until(cond: Callable, most: int) -> bool:
	for i in most:
		if cond.call():
			return true
		await ticked
	return cond.call()


func _secs(s: float) -> int:
	return int(round(s * Engine.physics_ticks_per_second))


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _v2(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


## Puts him at `from`, facing `at` (he faces his -Z).
func _stand(from: Vector3, at: Vector3) -> void:
	player.call("place", Vector3(from.x, 0.02, from.z))
	player.rotation.y = atan2(-(at.x - from.x), -(at.z - from.z))
	player.velocity = Vector3.ZERO


## Puts him on the ground `back` m from `at`, on its side toward `from_side`, facing it.
func _stand_at(at: Vector3, from_side: Vector3, back: float) -> void:
	var out := Vector3(from_side.x - at.x, 0.0, from_side.z - at.z)
	out = out.normalized() if out.length() > 0.01 else Vector3.BACK
	_stand(Vector3(at.x, 0.0, at.z) + out * back, at)
	await _wait(12)


## Holds the move keys that point him along `way` on the ground (turned by the camera's yaw).
func _move(way: Vector3) -> void:
	for action: String in MOVES:
		Input.action_release(action)
	if way == Vector3.ZERO:
		return
	var keys := way.normalized().rotated(Vector3.UP, -level.camera.global_rotation.y)
	if keys.x > 0.01:
		Input.action_press("move_right", keys.x)
	elif keys.x < -0.01:
		Input.action_press("move_left", -keys.x)
	if keys.z > 0.01:
		Input.action_press("move_back", keys.z)
	elif keys.z < -0.01:
		Input.action_press("move_forward", -keys.z)


func _task(id: String) -> Dictionary:
	for t: Dictionary in level.tasks.list:
		if t.id == id:
			return t
	return {}


## Since 9 Dec 2026: whether the camp's music (main.gd's player from the speaker) is playing the track `file`.
func _music_is(file: String) -> bool:
	var music: AudioStreamPlayer3D = level.get("_music")
	return music != null and music.stream != null and music.stream.resource_path.ends_with(file)


## The ids of `list`'s tasks, in order.
func _ids(list: Array) -> String:
	return " ".join(list.map(func(t: Dictionary) -> String: return t.id))

func _words(text: String) -> int:
	return text.split(" ", false).size()


## The campers other than the camper, in the camp's order.
func _others() -> Array:
	return camp.people.filter(func(p: CampPerson) -> bool: return p != camper)


func _clip() -> String:
	return camper.anim.assigned_animation if camper.anim else ""


func _their_clip(person: CampPerson) -> String:
	return person.anim.assigned_animation if person.anim else ""


func _lit() -> bool:
	var flames: Array = finale.get("_flames")
	return flames.all(func(f: Node3D) -> bool: return f.visible)


func _unlit() -> bool:
	var flames: Array = finale.get("_flames")
	return flames.all(func(f: Node3D) -> bool: return not f.visible)


## The cake standing on the picnic table's north end.
func _cake_on_picnic() -> bool:
	var at: Vector3 = finale.table_at() + Vector3.UP * Campsite.PICNIC_TOP
	return finale.cake.visible and finale.cake.get_parent() == finale and finale.cake.global_position.distance_to(at) < 0.03


## Every one of the others at their place for the song: the girl sitting in her chair, the men either side of the
## camper's place, a step back, facing her chair and swaying.
func _all_there() -> bool:
	var i := 0
	for person: CampPerson in _others():
		if not person.gathered():
			return false
		if person.role == "girl":
			if _flat(person.global_position, camp.chair.sit_spot()) > 0.12 or _their_clip(person) != "sit":
				return false
		else:
			var to := finale.present_face() - person.global_position
			var off := rad_to_deg(absf(angle_difference(person.rotation.y, atan2(to.x, to.z))))
			if _flat(person.global_position, finale.man_spot(i)) > CampPerson.GATHER_NEAR or off > 25.0 or _their_clip(person) != "dance":
				return false
			i += 1
	return true


func _song_text() -> String:
	var bits := []
	var i := 0
	for person: CampPerson in _others():
		var place: Vector3 = camp.chair.sit_spot() if person.role == "girl" else finale.man_spot(i)
		bits.append("%s state %d %s, %.2f m from place" % [person.name, person.state, _their_clip(person),
			_flat(person.global_position, place)])
		if person.role != "girl":
			i += 1
	return "; ".join(bits)


## Where the line from spot `i` to spot `j` crosses his way (his_way), as the test reads it: no nearer than
## CampFinale.WAY_CLEAR to its ends and END_CLEAR to the knots. -1 if it doesn't; -2 if it crosses it only too near.
func _crosses(i: int, j: int) -> float:
	var a := _v2(trip.spots[i].at)
	var b := _v2(trip.spots[j].at)
	var way: PackedVector3Array = finale.his_way()
	var total := 0.0
	for k in way.size() - 1:
		total += _v2(way[k]).distance_to(_v2(way[k + 1]))
	var along := 0.0
	var found := -1.0
	for k in way.size() - 1:
		var p := _v2(way[k])
		var q := _v2(way[k + 1])
		var hit = Geometry2D.segment_intersects_segment(p, q, a, b)
		if hit != null:
			var h: Vector2 = hit
			var at := along + p.distance_to(h)
			if at >= CampFinale.WAY_CLEAR and total - at >= CampFinale.WAY_CLEAR and h.distance_to(a) >= CampTrip.END_CLEAR \
					and h.distance_to(b) >= CampTrip.END_CLEAR:
				return at
			found = -2.0
		along += p.distance_to(q)
	return found


## How far point `p` is from the path `way` on the ground.
func _off_way(p: Vector3, way: PackedVector3Array) -> float:
	var best := INF
	for k in way.size() - 1:
		var c := Geometry2D.get_closest_point_to_segment(_v2(p), _v2(way[k]), _v2(way[k + 1]))
		best = minf(best, c.distance_to(_v2(p)))
	return best


## Up onto the crate (F) and the coil off the barrel (E), as camp_trip.gd has it.
func _take_coil() -> void:
	var crate: Node3D = trip.crate
	var barrel: Node3D = trip.barrel
	var east := (barrel.global_position - crate.global_position).normalized()
	await _stand_at(crate.global_position, crate.global_position - east, 0.75)
	await _tap(KEY_F)
	await _wait(40)
	player.global_basis = Basis(Vector3.UP, atan2(-east.x, -east.z))
	await _wait(6)
	await _tap(KEY_E)
	await _wait(40)


## Ties the rope's end at spot `i` (E held), standing on its side toward `from`.
func _tie_at(i: int, from: Vector3) -> void:
	await _stand_at(trip.spots[i].at, from, float(trip.spots[i].r) + 0.42)
	await _hold_e(CampTrip.TIE_TIME)


## Unties the knot he tied last, at spot `i`, his mouth empty (E held).
func _untie_at(i: int, from: Vector3) -> void:
	await _stand_at(trip.spots[i].at, from, float(trip.spots[i].r) + 0.42)
	await _hold_e(CampTrip.UNTIE_TIME)


func _finish() -> void:
	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _checks, _failed])
	quit(1 if _failed > 0 else 0)


func _run() -> void:
	await _until(func() -> bool: return player != null, 60)
	camp.set("cones_on", false)
	level.tasks.ticked.connect(func(id: String) -> void: _cake_ticks += 1 if id == CampFinale.CAKE_TASK.id else 0)
	level.tasks.reopened.connect(func(id: String) -> void: _cake_reopens += 1 if id == CampFinale.CAKE_TASK.id else 0)
	await _wait(5)

	# The clips.
	var anim: AnimationPlayer = camper.anim
	var modes := []
	for clip: String in ["carry", "present", "stumble", "stumble_up"]:
		modes.append(anim.get_animation(clip).loop_mode if anim.has_animation(clip) else -1)
	_check("his clips: carry and present looping, stumble and stumble_up one-shots", modes == [Animation.LOOP_LINEAR,
		Animation.LOOP_LINEAR, Animation.LOOP_NONE, Animation.LOOP_NONE], modes)

	# The cake out once every one of the camp's tasks is done (since 9 Dec 2026; from 7 Dec 2026 CAKE_OUT_AFTER, three,
	# the marshmallows counting). In the list's order, all but the last.
	for id: String in ["marshmallows", "music", "pizza", "cooler", "mallet", "tent", "bearbag"]:
		level.tasks.done(id)
	await _wait(_secs(CampFinale.FETCH_AFTER + 2.0))
	_check("seven of the camp's eight tasks done: no cake yet, and the forest loop still on",
		level.tasks.camp_done() == level.tasks.camp_count() - 1 and level.tasks.camp_count() == 8
		and finale.phase == CampFinale.Phase.WAIT and not finale.cake.visible and camper.state != S.CAKE
		and _music_is("forest-loop.wav"), "%d of %d done, phase %d, cake shown %s, forest loop %s" % [
			level.tasks.camp_done(), level.tasks.camp_count(), finale.phase, finale.cake.visible,
			_music_is("forest-loop.wav")])
	level.tasks.done("scare")
	await _wait(_secs(0.2))
	_check("the eighth: Happy Birthday takes over the camp's music, from the speaker, from its start",
		_music_is("happy-birthday.wav") and level._music.playing and not level._music.stream_paused
		and level._music.get_playback_position() < 1.0, "happy birthday %s, playing %s, paused %s, at %.2f s" % [
			_music_is("happy-birthday.wav"), level._music.playing, level._music.stream_paused,
			level._music.get_playback_position()])
	var thought := [false]
	var went := await _until(func() -> bool:
		if camper.state == S.CAKE and camper.thought() == "cake":
			thought[0] = true
		return _clip() == "carry" and finale.cake.visible and finale.cake.get_parent() is BoneAttachment3D, _secs(60.0))
	_check("then he goes into his tent for the cake under a thought of it, and carries it out in both hands (carry)",
		went and thought[0], "state %d, clip %s, thought %s, cake under %s" % [camper.state, _clip(), thought[0],
			finale.cake.get_parent().name])
	var out := await _until(func() -> bool: return finale.phase == CampFinale.Phase.OUT, _secs(40.0))
	var set_down := out and _cake_on_picnic() and _unlit()
	# Then he paces out his way to her chair, looks it over, and goes back to his routine.
	var paced := [false, false]
	var back := await _until(func() -> bool:
		if camper.state == S.CAKE and _flat(camper.global_position, finale.present_spot()) < 0.3 and _clip() == "bend":
			paced[0] = true
		if _others().any(func(p: CampPerson) -> bool: return p.state == S.GATHER):
			paced[1] = true
		return camper.state in [S.RETURN, S.WORK], _secs(30.0))
	_check("he sets it down on the picnic table's north end, unlit; then paces out his way to her chair, looks it over "
		+ "(bend) and goes back to his routine, nobody gathering", set_down and paced[0] and back and not paced[1],
		"set down %s (%.2f m off), at her chair %s, back %s (state %d), gathered %s" % [set_down,
			finale.cake.global_position.distance_to(finale.table_at() + Vector3.UP * Campsite.PICNIC_TOP), paced[0], back,
			camper.state, paced[1]])
	var near_it := 0
	for spot: Node in level.get_tree().get_nodes_in_group("interactable"):
		if spot is Node3D and _flat((spot as Node3D).global_position, finale.cake.global_position) < 0.5:
			near_it += 1
	_check("it isn't the raccoon's (nothing to take there, no E)", not finale.cake.is_in_group("grabbable")
		and near_it == 0, "grabbable %s, %d jobs at it" % [finale.cake.is_in_group("grabbable"), near_it])
	var task := _task(CampFinale.CAKE_TASK.id)
	await _wait(_secs(2.0))
	var plan = level.get("_plan")
	var key_shown: String = plan.key_showing() if plan else "(no plan)"
	_check("its task goes on the TO DO list, \"%s\" (%d words), hint \"%s\" (%d), the key task at the bottom of the screen, "
		% [task.get("text", ""), _words(task.get("text", "")), task.get("hint", ""), _words(task.get("hint", ""))]
		+ "not counted by all_done(), and it's all the list shows", not task.is_empty() and not task.done
		and _words(task.text) >= 4 and _words(task.text) <= 7 and _words(task.hint) <= 5
		and level.tasks.key_task().get("id", "") == task.id and key_shown == task.id and _ids(level.tasks.shown()) == task.id
		and _ids(plan.listed()) == task.id and level.tasks.all_done() == level.tasks.list.all(
			func(t: Dictionary) -> bool: return t.done or t.get("finale", false)), "key task %s, at the bottom %s, listed %s" % [
			level.tasks.key_task().get("id", "(none)"), key_shown, _ids(level.tasks.shown())])

	# No rope across his way: the cake waits (since 7 Dec 2026 the fifth task no longer brought it; since 9 Dec 2026
	# they're all done by now).
	await _wait(_secs(CampFinale.FETCH_AFTER + 4.0))
	_check("no rope across his way: the cake waits", finale.phase == CampFinale.Phase.OUT
		and _cake_on_picnic() and camper.state != S.CAKE, "phase %d, camper %d" % [finale.phase, camper.state])

	# The coil, and his way's footprints.
	var steps: MultiMeshInstance3D = finale.get("_steps")
	var hidden_first := not steps.visible
	await _take_coil()
	await _wait(3)
	var way: PackedVector3Array = finale.his_way()
	var length := 0.0
	for k in way.size() - 1:
		length += _v2(way[k]).distance_to(_v2(way[k + 1]))
	# (Where each is, from the finale: headless, the MultiMesh's own instances read back as nothing.)
	var placed: Array = finale.get("_marks")
	var marks := steps.multimesh.instance_count
	var worst := 0.0 if placed.size() == marks else INF
	var worst_at := Vector3.ZERO
	for t: Transform3D in placed:
		var at_k: Vector3 = t.origin
		if _off_way(at_k, way) > worst:
			worst = _off_way(at_k, way)
			worst_at = at_k
	var want_marks := int(length / CampFinale.STEP_EVERY)
	_check("with the rope's coil in his mouth, his way shows as footprints along it (%.1f m, %d of them)" % [length, marks],
		hidden_first and player.get("held") == trip.coil and steps.visible and absi(marks - want_marks) <= 1
		and worst < CampFinale.STEP_SIDE + 0.03, "hidden first %s, coil %s, shown %s, %d marks (want %d), %.2f m off at most (%s)"
		% [hidden_first, player.get("held") == trip.coil, steps.visible, marks, want_marks, worst, worst_at])

	# The first end at the picnic table's leg; then where the other end may go.
	var a: int = trip.spot_named(FIRST)
	var a_at: Vector3 = trip.spots[a].at
	await _tie_at(a, a_at + Vector3(0, 0, -1))
	var across := -1
	var elsewhere := -1
	for j in trip.spots.size():
		if j == a or not trip.tie_ok(j):
			continue
		var c := _crosses(a, j)
		if c >= 0.0 and (across < 0 or trip.spots[j].name == "pole 0"):
			across = j
		elif c == -1.0 and (elsewhere < 0 or trip.spots[j].name == ELSEWHERE):
			elsewhere = j
	if across < 0 or elsewhere < 0:
		_check("a spot whose line from %s crosses his way, and one whose doesn't" % FIRST, false, "%d %d" % [across,
			elsewhere])
		_finish()
		return
	# (Off the table's north end, as for the first: under it, its top's a block to the ground.)
	var north_of: Vector3 = trip.spots[elsewhere].at + Vector3(0, 0, -1)
	await _tie_at(elsewhere, north_of)
	var taut_elsewhere: bool = trip.taut()
	await _wait(5)
	var not_ticked: bool = not _task(CampFinale.CAKE_TASK.id).done and _cake_ticks == 0
	await _untie_at(elsewhere, north_of)
	_check("tied across from %s to %s, not across his way: the task isn't ticked; untied, the coil's his again" % [FIRST,
		trip.spots[elsewhere].name], taut_elsewhere and not_ticked and not trip.taut() and trip.first == a
		and player.get("held") == trip.coil, "taut %s, ticked %s, now %d %d, coil %s" % [taut_elsewhere, not not_ticked,
			trip.first, trip.second, player.get("held") == trip.coil])

	# Across his way: ticked, and he goes to light the cake.
	var man: CampPerson = camp.dancers[0]
	await _tie_at(across, a_at)
	await _wait(3)
	_check("tied across his way, %s to %s (%.2f m along it): the task's ticked, once" % [FIRST, trip.spots[across].name,
		_crosses(a, across)], trip.taut() and finale.across_his_way() and _task(CampFinale.CAKE_TASK.id).done
		and _cake_ticks == 1, "taut %s, across %s, ticks %d" % [trip.taut(), finale.across_his_way(), _cake_ticks])
	_stand(Vector3(Campsite.FIRE.x, 0.0, Campsite.FIRE.y + 11.0), camper.global_position)
	var lighting := await _until(func() -> bool: return finale.phase == CampFinale.Phase.LIGHTING, _secs(40.0))
	_check("he goes to light the cake", lighting, "phase %d, camper %d" % [finale.phase, camper.state])

	# Sprung by the low-poly man walking over it: put across it on two ticks while he walks (how it measures).
	man.set("_step_left", 0.01)
	var walking := await _until(func() -> bool: return man.state != S.GATHER and man.velocity.length() > 0.3, _secs(4.0))
	var ra := _v2(trip.spots[trip.first].at)
	var rb := _v2(trip.spots[trip.second].at)
	var mid := (ra + rb) * 0.5
	var across_it := (rb - ra).normalized().orthogonal()
	var side := 1.0 if across_it.dot(_v2(man.global_position) - mid) >= 0.0 else -1.0
	var before := mid + across_it * side * 0.35
	var after := mid - across_it * side * 0.35
	man.global_position = Vector3(before.x, man.global_position.y, before.y)
	await _wait(1)
	man.global_position = Vector3(after.x, man.global_position.y, after.y)
	var sprung := await _until(func() -> bool: return man.state == S.FALLEN, 10)
	await _wait(3)
	_check("sprung by %s walking over it: the knot gives, and the task's back on the list, quietly (no second tick)"
		% man.name, walking and sprung and not trip.taut() and not _task(CampFinale.CAKE_TASK.id).done and _cake_ticks == 1
		and _cake_reopens == 1, "walking %s, fell %s, taut %s, done %s, ticks %d, put back %d" % [walking, sprung,
			trip.taut(), _task(CampFinale.CAKE_TASK.id).done, _cake_ticks, _cake_reopens])

	# A miss: he carries it to her with no rope across his way, and they sing to her there.
	var to_her := await _until(func() -> bool: return finale.phase == CampFinale.Phase.SONG, _secs(90.0))
	await _wait(_secs(0.6))
	var to_chair := finale.present_face() - camper.global_position
	var facing := rad_to_deg(absf(angle_difference(camper.rotation.y, atan2(to_chair.x, to_chair.z))))
	await _until(func() -> bool: return _all_there(), _secs(6.0))
	_check("a miss: with no rope across his way he gets to her chair and holds it out to her, lit (present), facing "
		+ "it; everyone's there, singing", to_her and _flat(camper.global_position, finale.present_spot()) < 0.2
		and facing < 20.0 and _clip() == "present" and _lit() and finale.singing() and _all_there(),
		"phase %d, %.2f m from his place, %.0f degrees off, clip %s; %s" % [finale.phase, _flat(camper.global_position,
			finale.present_spot()), facing, _clip(), _song_text()])
	# Their eyes on the candles (he's far off, out of the firelight).
	_stand(Vector3(Campsite.FIRE.x, 0.0, Campsite.FIRE.y + 11.0), camper.global_position)
	await _wait(3)
	var reach_ok := true
	# The brief's share (CHANGE-BRIEF.md, 7 Dec 2026: "0.3 of their sight"), not the constant, so a wrong one fails it.
	var want: float = CampPerson.SIGHT * 0.3 * (CampPerson.FIRELIT_SIGHT
		if camp.in_firelight(player.global_position) else 1.0)
	for person: CampPerson in camp.people:
		if absf(person.eyes.reach - want) > 0.01:
			reach_ok = false
	_check("singing, their eyes on the candles, they see only %.2f m (0.3 of their sight), him too" % want,
		reach_ok, ", ".join(camp.people.map(func(p: CampPerson) -> String: return "%.2f" % p.eyes.reach)))
	finale.set("_song_t", CampFinale.SONG_TIME - 0.5)
	var missed := await _until(func() -> bool: return finale.phase == CampFinale.Phase.OUT, _secs(1.5))
	var put_out := _unlit()
	var home := await _until(func() -> bool: return _others().all(func(p: CampPerson) -> bool:
		return p.state != S.GATHER), _secs(2.0))
	var taken_back := await _until(func() -> bool: return _cake_on_picnic() and camper.state in [S.RETURN, S.WORK],
		_secs(40.0))
	_check("at the song's end: the candles out, everyone back to their routines, the cake back on the picnic table, "
		+ "and the task still not done", missed and put_out and home and taken_back
		and not _task(CampFinale.CAKE_TASK.id).done and level.tasks.key_task().get("id", "") == CampFinale.CAKE_TASK.id,
		"missed %s, out %s, home %s, back on the table %s, done %s (%s)" % [missed, put_out, home, taken_back,
			_task(CampFinale.CAKE_TASK.id).done, _song_text()])

	# Tied across his way again: ticked again, and he comes again, with no wait.
	var coil: RigidBody3D = trip.coil
	await _stand_at(coil.global_position, a_at, 0.32)
	await _tap(KEY_E)
	await _wait(20)
	var got_coil: bool = player.get("held") == coil
	await _tie_at(across, a_at)
	var tied_at := _tick
	var ticked_again: bool = _task(CampFinale.CAKE_TASK.id).done and _cake_ticks == 2
	_stand(Vector3(Campsite.FIRE.x, 0.0, Campsite.FIRE.y + 11.0), camper.global_position)
	var again := await _until(func() -> bool: return finale.phase == CampFinale.Phase.LIGHTING, _secs(40.0))
	var after_s := float(_tick - tied_at) / Engine.physics_ticks_per_second
	_check("tied across his way again: ticked again, and he comes again %.1f s later, with no wait" % after_s,
		got_coil and ticked_again and again and after_s < 20.0, "coil %s, ticks %d, came %s" % [got_coil, _cake_ticks,
			again])

	# They all come to her chair, and sing as he carries it to her; over the rope he goes.
	var carrying := await _until(func() -> bool: return camper.carrying_to_her(), _secs(CampFinale.GATHER_WAIT + 30.0))
	var sang := finale.singing()
	var all_came := _all_there()
	var song_then := _song_text()
	var fell := await _until(func() -> bool: return camper.state == S.FALLEN, _secs(15.0))
	var fell_tick := _tick
	var heading := camper.global_basis.z
	heading = Vector3(heading.x, 0.0, heading.z).normalized()
	_check("they all come to her chair and sing as he carries it to her; he trips over the rope, forward (stumble), "
		+ "and the knot gives", carrying and sang and all_came and fell and _clip() == "stumble" and not trip.taut()
		and finale.phase == CampFinale.Phase.DOWN, "carrying %s, singing %s, all there %s, fell %s, clip %s, taut %s; %s"
		% [carrying, sang, all_came, fell, _clip(), trip.taut(), song_then])

	# The cake: out of his hands as he lurches, on the ground ahead of him, then on his face.
	await _wait(_secs(CampFinale.STUMBLE_LETS_GO + 0.1) - (_tick - fell_tick))
	var out_of_hands: bool = finale.cake.get_parent() == finale and finale.cake.global_position.y > 0.2
	await _wait(_secs(CampFinale.STUMBLE_CAKE_DOWN + 0.05) - (_tick - fell_tick))
	var ground_at := camper.model.global_transform * CampFinale.CAKE_ON_GROUND
	var on_ground: bool = finale.cake.get_parent() == finale and finale.cake.global_position.y < 0.02 \
		and _flat(finale.cake.global_position, ground_at) < 0.05 and finale.cake.global_basis.y.normalized().y > 0.95
	await _wait(_secs(CampFinale.STUMBLE_FACE + 0.05) - (_tick - fell_tick))
	var worn: MeshInstance3D = finale.get("_worn")
	var beanie: RigidBody3D = finale.beanie
	_check("the cake flies out of his hands as he lurches, lands on the ground ahead of him, and he goes face first into "
		+ "it: on his face (his head bone), its candles out", out_of_hands and on_ground
		and finale.cake.get_parent() is BoneAttachment3D and (finale.cake.get_parent() as BoneAttachment3D).bone_name == "testa"
		and _unlit(), "out of his hands %s, on the ground %s, now under %s, unlit %s" % [out_of_hands, on_ground,
			finale.cake.get_parent().name, _unlit()])
	var flying_ahead: bool = beanie != null and beanie.linear_velocity.dot(heading) > 1.0
	var round_ok := true
	var i := 0
	var round_text := []
	for person: CampPerson in _others():
		if person.role == "girl":
			if person.state != S.GATHER or _flat(person.get("_gather_at"), camp.chair.sit_spot()) > 0.05:
				round_ok = false
			continue
		var place: Array = finale.call("_round_him", i)
		round_text.append("%s state %d to %.2f m off his place" % [person.name, person.state,
			_flat(person.get("_gather_at"), place[0])])
		if person.state != S.GATHER or _flat(person.get("_gather_at"), place[0]) > 0.05:
			round_ok = false
		i += 1
	_check("his beanie flies off on ahead of him, tumbling: hidden on his head, a loose one; the men come round him, the "
		+ "girl stays in her chair", worn != null and not worn.visible and flying_ahead and round_ok,
		"worn shown %s, flying ahead %s; %s" % [worn.visible if worn else "-", flying_ahead, ", ".join(round_text)])

	# The raccoon goes for it on his own, the keys held: a move key held the other way doesn't stop him.
	var sent: bool = player.get("fetching") == beanie and player.get("input_locked")
	var head := camper.model.global_transform * Vector3(0.0, 0.0, 1.29)
	var off_it := Vector3(player.global_position.x - head.x, 0.0, player.global_position.z - head.z).normalized()
	_move(off_it)
	var landed_at := [Vector3.ZERO]
	var grabbed := await _until(func() -> bool:
		if beanie.linear_velocity.length() < 0.2 and landed_at[0] == Vector3.ZERO:
			landed_at[0] = beanie.global_position
		return player.get("held") == beanie, _secs(Player.FETCH_GIVE_UP + 2.0))
	var grab_at := _tick
	_move(Vector3.ZERO)
	await _wait(2)
	var took_s := float(grab_at - fell_tick) / Engine.physics_ticks_per_second - CampFinale.STUMBLE_FACE
	var lay: Vector3 = landed_at[0] if landed_at[0] != Vector3.ZERO else beanie.global_position
	var on_ahead := (_v2(lay) - _v2(head)).dot(_v2(heading))
	_check("the raccoon goes for it on his own, the keys held (a move key held the other way), and takes it %.1f s "
		% took_s + "later; it had landed %.1f m on ahead of his head" % on_ahead, sent and grabbed
		and took_s < Player.FETCH_GIVE_UP - 0.5 and on_ahead > 1.0 and on_ahead < 3.5, "sent %s, took it %s" % [sent, grabbed])
	var card: Label = finale.get("_card")
	_check("with it in his jaws the chase starts at once: the keys his, \"RUN!\", nothing more on the TO DO list, and the "
		+ "moth leads the way", player.get("held") == beanie and finale.phase == CampFinale.Phase.CHASE
		and not player.get("input_locked") and card.visible and card.text == "RUN!" and _task("getaway").is_empty()
		and level.tasks.key_task().is_empty() and level.moths.call("guiding"),
		"held %s, phase %d, locked %s, card %s \"%s\", key task %s, moth %s" % [player.get("held") == beanie,
			finale.phase, player.get("input_locked"), card.visible, card.text, level.tasks.key_task().get("id", "(none)"),
			level.moths.call("guiding")])
	await _wait(_secs(0.3) - (_tick - grab_at))
	var girl: CampPerson = null
	var men_stamp := true
	for person: CampPerson in _others():
		if person.role == "girl":
			girl = person
		elif person.state != S.PURSUE or (person.anim and person.anim.current_animation != "shoo"):
			men_stamp = false
	_check("the camper gets up at once (stumble_up), bare-headed; the other men stamp at him first; the girl takes "
		+ "fright", camper.state == S.RISE and _clip() == "stumble_up" and worn and not worn.visible and men_stamp
		and girl != null and girl.state in [S.STARTLED, S.FLEE, S.COWER], "camper %d %s, men stamping %s, girl %d"
		% [camper.state, _clip(), men_stamp, girl.state if girl else -1])
	await _wait(_secs(CampFinale.CAKE_OFF_AFTER + 0.2) - (_tick - grab_at))
	_check("pushing himself up, the cake drops off his face to the ground under it, the right way up",
		finale.cake.get_parent() == finale and finale.cake.global_position.y < 0.05
		and finale.cake.global_basis.y.normalized().y > 0.95, "cake under %s, %.2f m up" % [finale.cake.get_parent().name,
			finale.cake.global_position.y])
	# Off he goes, ahead of them.
	_stand(Vector3(58.0, 0.0, -2.0), Vector3(CampFinale.EXIT.x, 0, CampFinale.EXIT.y))
	await _wait(_secs(CampFinale.MEN_STAMP.y + 0.4) - (_tick - grab_at))
	var men_run := true
	for person: CampPerson in _others():
		if person.role != "girl" and (person.state != S.PURSUE or person.get_real_velocity().length() < 1.0):
			men_run = false
	_check("their stamp over, the other men run after him", men_run and player.get("held") == beanie,
		"men running %s, held %s" % [men_run, player.get("held") == beanie])
	var up := await _until(func() -> bool: return camper.state == S.PURSUE and camper.anim.current_animation == "run",
		_secs(camper.anim_length("stumble_up") + 1.5))
	_check("once he's up, the camper goes after him too", up, "state %d, clip %s" % [camper.state,
		camper.anim.current_animation])

	# The chase: out of the camp, and on.
	var outside := Vector3(62.0, 0.0, -8.0)
	_stand(outside, Vector3(CampFinale.EXIT.x, 0, CampFinale.EXIT.y))
	var gap_before := _flat(camper.global_position, outside)
	await _wait(_secs(3.0))
	var gap_after := _flat(camper.global_position, player.global_position)
	_check("they chase him out of the camp and on, not giving up", camper.state == S.PURSUE
		and not camp.in_camp(player.global_position, 3.0) and gap_after < gap_before - 4.0,
		"camper %d, %.1f m off, then %.1f" % [camper.state, gap_before, gap_after])
	var ahead := camper.global_position + camper.global_basis.z * 0.6
	_stand(ahead, camper.global_position)
	var dropped := await _until(func() -> bool: return player.get("held") == null, _secs(1.5))
	_check("caught, he drops the beanie (and leaps away)", dropped and beanie.is_in_group("grabbable"),
		"held %s" % player.get("held"))
	# Got back: away from the chasers, near the lane's end, once he's down from his leap; the beanie in his mouth
	# again, and on through its gate (since 30 Nov 2026, the highway's phase 1: a farm gate in the forest's east hedge,
	# open for the chase).
	var lane = level.get("forest").lane
	var out3 := Vector3(lane.end_dir().x, 0.0, lane.end_dir().y)
	var gate3 := Vector3(CampFinale.EXIT.x, 0.0, CampFinale.EXIT.y)
	var near_exit := gate3 - out3 * 3.0
	_stand(near_exit, gate3)
	await _until(func() -> bool: return not player.call("is_hopping"), _secs(3.0))
	_stand(near_exit, gate3)
	await _wait(_secs(0.3))
	beanie.global_transform = Transform3D(Basis(), near_exit + out3 * 0.35 + Vector3(0, 0.1, 0))
	beanie.linear_velocity = Vector3.ZERO
	beanie.angular_velocity = Vector3.ZERO
	await _wait(10)
	await _tap(KEY_E)
	var regrabbed: bool = player.get("held") == beanie
	var open_for_it: bool = lane.gate_open
	_move(out3)
	var through := await _until(func() -> bool: return finale.phase == CampFinale.Phase.AWAY, _secs(3.0))
	# On, clear of the gate's swing, and there he waits for the camper to come and slam it.
	await _until(func() -> bool: return lane.clear_of_gate(Vector2(player.global_position.x, player.global_position.z)),
		_secs(3.0))
	_move(Vector3.ZERO)
	var come_through := [false]
	var slammed := await _until(func() -> bool:
		for person: CampPerson in _others():
			if person.role != "girl" and lane.past_gate(Vector2(person.global_position.x, person.global_position.z)):
				come_through[0] = true
		return lane.gate_slammed, _secs(70.0))
	var camper_off := _flat(camper.global_position, lane.gate_spot(0))
	var angry := await _until(func() -> bool: return camper.state == S.ANGRY, _secs(2.0))
	_check("through the lane's gate with the beanie, the chase is over: the camper comes and slams it shut behind him, "
		+ "angry at it, and none of them comes through", regrabbed and open_for_it and through and slammed
		and camper_off < 1.0 and angry and not come_through[0], "regrabbed %s, open %s, phase %d, slammed %s, camper "
		% [regrabbed, open_for_it, finale.phase, slammed] + "%.2f m from his place at it, state %d, came through %s"
		% [camper_off, camper.state, come_through[0]])
	# No going back.
	_move(-out3)
	await _wait(_secs(2.0))
	_move(Vector3.ZERO)
	var past: float = (Vector2(player.global_position.x, player.global_position.z) - CampFinale.EXIT).dot(lane.end_dir())
	_check("no going back: walking at the shut gate from outside, he's stopped (%.2f m past it)" % past,
		past > 0.0 and lane.gate_slammed, player.global_position)
	# On across the bare ground past it: to be continued.
	Input.action_press("run")
	_move(out3)
	var away := await _until(func() -> bool: return finale.phase == CampFinale.Phase.DONE, _secs(15.0))
	_move(Vector3.ZERO)
	Input.action_release("run")
	var stood_down := true
	for person: CampPerson in camp.people:
		if person.state == S.PURSUE:
			stood_down = false
	_check("on across the bare ground past it (%.0f m), away with it: the keys held, the chase over" % CampFinale.AWAY_PAST,
		away and player.get("held") == beanie and player.get("input_locked") and stood_down,
		"phase %d, held %s, locked %s, stood down %s" % [finale.phase, player.get("held") == beanie,
			player.get("input_locked"), stood_down])
	await _wait(_secs(CampFinale.FADE_TIME + 0.3))
	card = finale.get("_card")
	var fade: ColorRect = finale.get("_fade")
	_check("then the screen fades to \"To be continued\"", card.visible and card.text == "To be continued"
		and fade.color.a > 0.99, "card %s \"%s\", fade %.2f" % [card.visible, card.text, fade.color.a])

	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _checks, _failed])
	quit(1 if _failed > 0 else 0)

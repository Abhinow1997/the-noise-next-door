extends SceneTree
## The cake and the end of level 1 at the camp (scripts/camp_finale.gd, 23 Nov 2026; since 7 Dec 2026 the girl's
## birthday: CHANGE-BRIEF.md, "the cake waits on the picnic table, and his laces are tied while they sing to her"): the
## camper brings a cake out onto the picnic table, later lights it and carries it to the girl's chair, and they sing;
## his laces are tied mid-song, and at its end he steps forward and falls, the cake lands on him, his beanie slips off,
## the raccoon grabs it, the chase, the gate and "To be continued".
##
## In the real level (main.tscn at the developer menu's "fire" point: the open world, the fire burning; the camp's tasks
## are ticked here one by one), with the campers blind to him (campsite.gd `cones_on` off, as `--dev-unseen` has them)
## but for one check of what they see while they sing; driven through the game loop with real key presses
## (Input.parse_input_event, and the move keys through Input.action_press), read each physics tick after the game's.
## It checks:
##   - the camper's clips: carry and present looping, trip and get_up one-shots;
##   - two tasks done, no cake yet; a third, he goes into his tent for it under a thought of it, carries it out in both
##     hands (`carry`) and sets it down on the picnic table's north end, unlit, and goes back to his routine, nobody
##     gathering; it's not the raccoon's to take, and nothing's on the TO DO list for it;
##   - the song waits for the fifth task; then he goes to the cake under its thought, lights its candles, carries it to
##     the girl's chair and holds it out to her (`present`); everyone comes (she sits in her chair, the men either side
##     of him, facing her) and they sing, seeing only 0.3 of their sight; the laces' hint shows at the bottom of the
##     screen, and nothing's on the TO DO list;
##   - the song's end untied: the candles out, the hint gone, the cake back on the picnic table, everyone back to their
##     routines; and the song again AGAIN_AFTER later, not sooner;
##   - sneaking at his heels while they sing, with their sight on, nobody sees him;
##   - stood still behind him till he's bored, E held at his heels: he's brought to them and ties them (`tie`), never
##     bored; tied, the song ends SONG_LAST later, he steps forward and falls (`trip`), all of them round him; the cake
##     lands on his face; his beanie is hidden on his head and a loose one lies by him, nothing on the list for it;
##   - E takes the beanie, and the chase starts at once (24 Nov 2026; till then a cutscene came first):
##     the keys stay his, "RUN!", nothing on the list, and the moth leads the way; the
##     camper gets up (`get_up`) and the cake slides off his face; the other men stamp first, then go
##     after him; the girl takes fright; once he's up, the camper goes after him too;
##   - they chase him out of the camp, never giving up; caught, he drops the beanie;
##   - since 30 Nov 2026 (the highway's phase 1), through the lane's gate in the forest's east hedge with the beanie:
##     the chase is over, the camper slams the gate behind him, angry at it, and none of them comes through; he can't
##     go back through it; on across the bare ground past it (CampFinale.AWAY_PAST), "To be continued", the keys held,
##     the chase over. (Till then: with the beanie at the forest's north-east edge, "To be continued".)
## How it measures: the first song's 25 s are cut short (`_song_t`), so the miss comes sooner; the wait for the next go
## (AGAIN_AFTER) is waited out in full.
## Run it from the project folder:
##   bash scripts/run-test.sh test_cake_finale.gd 60
## It prints PASS or FAIL per check and a count, and quits with exit code 1 if any check fails.
## Written by Claude Code on 23 Nov 2026; the song's since 7 Dec 2026.

signal ticked

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampFinale := preload("res://scripts/camp_finale.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const Campsite := preload("res://scripts/campsite.gd")
const RaccoonModel := preload("res://scripts/raccoon_model.gd")
const Forest := preload("res://scripts/forest.gd")
const S := CampPerson.State
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]

var level: Node
var camp: Node
var player: CharacterBody3D
var finale: CampFinale
var camper: CampPerson

var _checks := 0
var _failed := 0
var _tick := 0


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


## Puts him at `from`, facing `at` (he faces his -Z).
func _stand(from: Vector3, at: Vector3) -> void:
	player.call("place", Vector3(from.x, 0.02, from.z))
	player.rotation.y = atan2(-(at.x - from.x), -(at.z - from.z))
	player.velocity = Vector3.ZERO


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


func _note() -> String:
	var plan = level.get("_plan")
	return plan.note_showing() if plan else "(no plan)"


## The cake standing on the picnic table's north end.
func _cake_on_picnic() -> bool:
	var at: Vector3 = finale.table_at() + Vector3.UP * Campsite.PICNIC_TOP
	return finale.cake.visible and finale.cake.get_parent() == finale and finale.cake.global_position.distance_to(at) < 0.03


## Every one of the others at their place for the song: the girl sitting in her chair, the men either side of the
## camper, a step back, facing her chair and swaying.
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


func _run() -> void:
	await _until(func() -> bool: return player != null, 60)
	camp.set("cones_on", false)
	await _wait(5)

	# The clips.
	var anim: AnimationPlayer = camper.anim
	var modes := []
	for clip: String in ["carry", "present", "trip", "get_up"]:
		modes.append(anim.get_animation(clip).loop_mode if anim.has_animation(clip) else -1)
	_check("his clips: carry and present looping, trip and get_up one-shots", modes == [Animation.LOOP_LINEAR,
		Animation.LOOP_LINEAR, Animation.LOOP_NONE, Animation.LOOP_NONE], modes)

	# The cake out, after a couple of tasks (since 7 Dec 2026: CAKE_OUT_AFTER, the marshmallows counting).
	level.tasks.done("marshmallows")
	level.tasks.done("music")
	await _wait(_secs(CampFinale.FETCH_AFTER + 2.0))
	_check("two of the camp's tasks done: no cake yet", level.tasks.camp_done() == CampFinale.CAKE_OUT_AFTER - 1
		and finale.phase == CampFinale.Phase.WAIT and not finale.cake.visible and camper.state != S.CAKE,
		"%d done, phase %d, cake shown %s" % [level.tasks.camp_done(), finale.phase, finale.cake.visible])
	level.tasks.done("cooler")
	var thought := [false]
	var went := await _until(func() -> bool:
		if camper.state == S.CAKE and camper.thought() == "cake":
			thought[0] = true
		return _clip() == "carry" and finale.cake.visible and finale.cake.get_parent() is BoneAttachment3D, _secs(60.0))
	_check("a third: he goes into his tent for the cake under a thought of it, and carries it out in both hands (carry)",
		went and thought[0], "state %d, clip %s, thought %s, cake under %s" % [camper.state, _clip(), thought[0],
			finale.cake.get_parent().name])
	var out := await _until(func() -> bool: return finale.phase == CampFinale.Phase.OUT, _secs(40.0))
	var back := await _until(func() -> bool: return camper.state in [S.RETURN, S.WORK], _secs(3.0))
	var gathered := _others().any(func(p: CampPerson) -> bool: return p.state == S.GATHER)
	_check("he sets it down on the picnic table's north end, its candles out, and goes back to his routine, nobody "
		+ "gathering", out and _cake_on_picnic() and _unlit() and back and not gathered, "phase %d, on the table %s "
		% [finale.phase, _cake_on_picnic()] + "(%.2f m off), unlit %s, camper %d, gathered %s" % [
			finale.cake.global_position.distance_to(finale.table_at() + Vector3.UP * Campsite.PICNIC_TOP), _unlit(),
			camper.state, gathered])
	var near_it := 0
	for spot: Node in level.get_tree().get_nodes_in_group("interactable"):
		if spot is Node3D and _flat((spot as Node3D).global_position, finale.cake.global_position) < 0.5:
			near_it += 1
	_check("it isn't the raccoon's (nothing to take there, no E), and nothing's on the TO DO list for it",
		not finale.cake.is_in_group("grabbable") and near_it == 0 and _task("laces").is_empty()
		and level.tasks.key_task().is_empty(), "grabbable %s, %d jobs at it, key task %s" % [
			finale.cake.is_in_group("grabbable"), near_it, level.tasks.key_task().get("id", "(none)")])
	_check("the camp's tasks still decide all_done(): the cake's aren't counted",
		level.tasks.all_done() == level.tasks.list.all(func(t: Dictionary) -> bool: return t.done \
			or t.get("finale", false)), level.tasks.all_done())

	# The song waits for the fifth task.
	level.tasks.done("tent")
	await _wait(_secs(CampFinale.FETCH_AFTER + 3.0))
	_check("four done: the cake waits", finale.phase == CampFinale.Phase.OUT and _cake_on_picnic(),
		"phase %d" % finale.phase)
	level.tasks.done("bearbag")
	var lighting := [false]
	var lit_on_table := [false]
	var to_her := await _until(func() -> bool:
		if finale.phase == CampFinale.Phase.LIGHTING and camper.thought() == "cake":
			lighting[0] = true
		if _cake_on_picnic() and _lit():
			lit_on_table[0] = true
		return finale.phase == CampFinale.Phase.SONG, _secs(120.0))
	_check("five: he goes to the cake under its thought, lights its candles there, and carries it to her chair",
		lighting[0] and lit_on_table[0] and to_her, "went %s, lit on the table %s, phase %d" % [lighting[0],
			lit_on_table[0], finale.phase])
	await _wait(_secs(0.6))
	var to_chair := finale.present_face() - camper.global_position
	var facing := rad_to_deg(absf(angle_difference(camper.rotation.y, atan2(to_chair.x, to_chair.z))))
	_check("he stands in front of her chair holding it out to her, lit (present), facing it",
		_flat(camper.global_position, finale.present_spot()) < 0.2 and facing < 20.0 and _clip() == "present"
		and finale.cake.get_parent() is BoneAttachment3D and _lit(), "%.2f m from his place, %.0f degrees off, clip %s"
		% [_flat(camper.global_position, finale.present_spot()), facing, _clip()])
	var singing := await _until(func() -> bool: return finale.singing(), _secs(CampFinale.GATHER_WAIT + 2.0))
	await _wait(_secs(0.5))
	_check("everyone comes: she sits in her chair, the men either side of him, a step back, facing her, swaying; and "
		+ "they sing", singing and _all_there(), _song_text())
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
	_check("the laces' hint shows at the bottom of the screen (\"%s\"), and they aren't on the TO DO list"
		% CampFinale.LACES_HINT, _note() == CampFinale.LACES_HINT and _task("laces").is_empty()
		and CampFinale.LACES_HINT.split(" ", false).size() <= 5, "note \"%s\"" % _note())

	# The song's end, untied (cut short: how it measures).
	finale.set("_song_t", CampFinale.SONG_TIME - 0.5)
	var missed := await _until(func() -> bool: return finale.phase == CampFinale.Phase.OUT, _secs(1.5))
	var missed_at := _tick
	var put_out := _unlit()
	var hint_gone := _note() != CampFinale.LACES_HINT
	var home := await _until(func() -> bool: return _others().all(func(p: CampPerson) -> bool:
		return p.state != S.GATHER), _secs(2.0))
	var taken_back := await _until(func() -> bool: return _cake_on_picnic() and camper.state in [S.RETURN, S.WORK],
		_secs(40.0))
	_check("untied at the song's end: the candles out, the hint gone, everyone back to their routines, and he takes "
		+ "the cake back to the picnic table", missed and put_out and hint_gone and home and taken_back,
		"missed %s, out %s, hint gone %s, home %s, back on the table %s (%s)" % [missed, put_out, hint_gone, home,
			taken_back, _song_text()])
	var again := await _until(func() -> bool: return finale.phase == CampFinale.Phase.LIGHTING,
		_secs(CampFinale.AGAIN_AFTER + 60.0))
	var after := float(_tick - missed_at) / Engine.physics_ticks_per_second
	_check("again %.0f s later, not sooner: he goes to light it again" % CampFinale.AGAIN_AFTER,
		again and after >= CampFinale.AGAIN_AFTER - 0.05, "after %.1f s, phase %d" % [after, finale.phase])
	var sing_again := await _until(func() -> bool: return finale.singing(), _secs(CampFinale.GATHER_WAIT + 40.0))
	await _wait(_secs(1.0))

	# Sneaking at his heels while they sing, with their sight on: nobody sees him.
	var behind := -camper.global_basis.z
	behind.y = 0.0
	behind = behind.normalized()
	var heels := camper.global_position + behind * 0.2
	_stand(camper.global_position + behind * 0.75, heels)
	Input.action_press("sneak")
	await _wait(_secs(0.4))
	camp.set("cones_on", true)
	var seen := [""]
	await _until(func() -> bool:
		for person: CampPerson in camp.people:
			if person.eyes.seeing:
				seen[0] = person.name
		return seen[0] != "", _secs(1.5))
	camp.set("cones_on", false)
	Input.action_release("sneak")
	_check("sneaking at his heels while they sing, their sight on, nobody sees him", sing_again and seen[0] == ""
		and finale.singing(), "singing %s, seen by %s" % [sing_again, seen[0] if seen[0] != "" else "nobody"])

	# Stood still behind him till he's bored, then E held at his heels: he's brought to them and ties them.
	_stand(camper.global_position + behind * 0.75, heels)
	var model_anim: AnimationPlayer = player.model.get("_anim")
	var bored := await _until(func() -> bool: return model_anim.assigned_animation == "bored",
		_secs(RaccoonModel.BORED_AFTER + 1.5))
	var usable: bool = finale.laces.usable_by(player)
	_key(KEY_E, true)
	var pressed_at := _tick
	var clips := {}
	var tied := await _until(func() -> bool:
		if _tick - pressed_at > _secs(0.3):
			clips[model_anim.assigned_animation] = clips.get(model_anim.assigned_animation, 0) + 1
		return camper.laces_tied, _secs(CampFinale.LACE_TIME + 1.0))
	var tied_at := _tick
	var held := float(tied_at - pressed_at) / Engine.physics_ticks_per_second
	var mouth_off := _flat(player.model.mouth.global_position, finale.laces.global_position)
	_key(KEY_E, false)
	_check("stood still behind him till he's bored, E held at his heels: he's brought to them and ties them (tie), "
		+ "never bored, tied in %.1f s" % CampFinale.LACE_TIME, bored and usable and tied
		and absf(held - CampFinale.LACE_TIME) < 0.1 and clips.get("bored", 0) == 0
		and clips.get("tie", 0) > clips.values().reduce(func(a, b): return a + b, 0) * 0.8 and mouth_off < 0.12,
		"bored first %s, usable %s, tied %s after %.2f s, clips %s, mouth %.3f m from the laces" % [bored, usable, tied,
			held, clips, mouth_off])
	_stand(camper.global_position + behind * 2.4 + camper.global_basis.x * 1.2, camper.global_position)

	# Tied, the song ends SONG_LAST later: he steps forward to hand her the cake, and falls.
	var fell := await _until(func() -> bool: return camper.state == S.FALLEN, _secs(CampFinale.SONG_LAST + 1.5))
	var fell_after := float(_tick - tied_at) / Engine.physics_ticks_per_second
	_check("tied, the song ends %.0f s later: he steps forward to hand her the cake and goes over backwards (trip), all "
		% CampFinale.SONG_LAST + "of them round him", fell and absf(fell_after - CampFinale.SONG_LAST) < 0.25
		and _clip() == "trip" and _all_there(), "fell %s after %.2f s, clip %s; %s" % [fell, fell_after, _clip(),
			_song_text()])
	await _wait(_secs(CampFinale.TRIP_LANDS + 0.15))
	var worn: MeshInstance3D = finale.get("_worn")
	var beanie: RigidBody3D = finale.beanie
	_check("the cake flies out of his hands and lands on his face (on his head bone), and his beanie slips off: "
		+ "hidden on his head, a loose one thrown off", finale.cake.get_parent() is BoneAttachment3D
		and (finale.cake.get_parent() as BoneAttachment3D).bone_name == "testa" and worn != null and not worn.visible
		and beanie != null and beanie.is_in_group("grabbable"), "cake under %s, worn shown %s, loose %s" % [
			finale.cake.get_parent().name, worn.visible if worn else "-", beanie != null])
	await _wait(_secs(1.5))
	var head := camper.model.global_transform * CampFinale.CAKE_FACE_LANDED
	var off := _flat(beanie.global_position, head) if beanie else INF
	_check("it lies on the ground by his head, nothing on the TO DO list for it",
		beanie != null and beanie.global_position.y < 0.3 and off < 1.5 and _task("beanie").is_empty()
		and level.tasks.key_task().is_empty(), "%.2f m up, %.2f m from his head, key task %s" % [
			beanie.global_position.y if beanie else -1.0, off, level.tasks.key_task().get("id", "(none)")])

	# E takes it: the chase starts at once.
	var by := beanie.global_position + (beanie.global_position - head).normalized() * 0.32
	_stand(by, beanie.global_position)
	await _wait(3)
	var grab_at := _tick
	await _tap(KEY_E)
	var card: Label = finale.get("_card")
	_check("E takes the beanie, and the chase starts at once: the keys stay his, \"RUN!\", nothing on the TO DO list, "
		+ "and the moth leads the way", player.get("held") == beanie
		and finale.phase == CampFinale.Phase.CHASE and not player.get("input_locked")
		and card.visible and card.text == "RUN!" and _task("getaway").is_empty() and level.tasks.key_task().is_empty()
		and level.moths.call("guiding"), "held %s, phase %d, locked %s, card %s \"%s\", key task %s, moth %s"
		% [player.get("held") == beanie, finale.phase, player.get("input_locked"),
			card.visible, card.text, level.tasks.key_task().get("id", "(none)"), level.moths.call("guiding")])
	await _wait(_secs(0.3) - (_tick - grab_at))
	var girl: CampPerson = null
	var men_stamp := true
	for person: CampPerson in _others():
		if person.role == "girl":
			girl = person
		elif person.state != S.PURSUE or (person.anim and person.anim.current_animation != "shoo"):
			men_stamp = false
	_check("the camper gets up at once (get_up), bare-headed; the other men stamp at him first; the girl takes "
		+ "fright", camper.state == S.RISE and _clip() == "get_up" and worn and not worn.visible and men_stamp
		and girl != null and girl.state in [S.STARTLED, S.FLEE, S.COWER], "camper %d %s, men stamping %s, girl %d"
		% [camper.state, _clip(), men_stamp, girl.state if girl else -1])
	await _wait(_secs(CampFinale.CAKE_OFF_AFTER + 0.2) - (_tick - grab_at))
	_check("sitting up, the cake slides off his face to the ground", finale.cake.get_parent() == finale
		and finale.cake.global_position.y < 0.3, "cake under %s, %.2f m up" % [finale.cake.get_parent().name,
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
		_secs(camper.anim_length("get_up") + 1.5))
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

extends SceneTree
## Level 2's finale, step 2: the hunt and task 8, since 20 Dec 2026 "Tire out the huffing dogcatcher" (till then
## "Dodge the dogcatcher's net three times"; CHANGE-BRIEF.md, revised
## 20 Dec 2026: "the city's finale, the catcher's arrival, the marshmallow trap, and home to his tree", and "what step 2
## of the city's finale builds, the hunt"), through the real game from F1's "The van: at the gate", the traffic and the
## city's arrival held off. It checks:
##   - the catcher's arrival over, he's hunting, and task 8 is the key task, its new words;
##   - far off and out of his sight, he comes after him along the walkways, walking, not running;
##   - seeing him in his torch, he's after him, running, a "!" over him; within SWING_FROM he swings;
##   - standing still, netted: shooed west, the beanie on his head, and no dodge counted;
##   - after it he stands REST where he is, not back to his post, then he's after him again;
##   - a dodge: running out of the ring as it shows, Shift held (since 20 Dec 2026 it follows his feet for RING_FOLLOW,
##     then freezes), the net sticks, one dodged; a net that lands then doesn't take one off;
##   - every round won (since 20 Dec 2026, "the catcher's fight, read his swings"; till then the third dodged): task 8 ticks
##     on that tick, once, with its chime; he's given up;
##   - tugged free, he stamps, scratches his head (`confused`) for SLUMP, and walks off to the gateway, for the van (since
##     step 3 again, the open gate; till then back to his post, then off to set the marshmallow trap); in his torch on
##     his way, he's after nobody and swings at nobody.
## Run it from the project folder:
##   bash scripts/run-test.sh test_hunt.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 20 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const CityTasks := preload("res://scripts/city_tasks.gd")
const DogVan := preload("res://scripts/dog_van.gd")
const Officer := preload("res://scripts/officer.gd")
const TownPerson := preload("res://scripts/town_person.gd")

const S := TownPerson.State
## Far off in the pocket park, out of his torch's reach, for the walk after him.
const FAR := Vector3(60.0, 0.02, 10.0)
## The lane's middle line (z), and how far west of him he's put to be seen.
const LANE_Z := -1.0
const OFFER := 4.0

var level: Node
var player: CharacterBody3D
var tasks: RefCounted
var van: DogVan
var off: Officer
var ticked: Array = []
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's finale, the hunt: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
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


func _stand(at: Vector3) -> void:
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(at)
	player.velocity = Vector3.ZERO
	await _wait(3)


func _logged(what: String, after: int) -> int:
	for i in range(after, off.swing_log.size()):
		if String(off.swing_log[i][1]) == what:
			return i
	return -1


## Free to come after him: hunting, rested, not swinging, at his job.
func _free() -> bool:
	return off.hunting and off.state == S.JOB and not off.returning and off.rest_left <= 0.0 \
		and off.swing == Officer.Swing.NONE


## Put him OFFER west of the catcher along the lane, and wait for the catcher's next swing: its index in his log.
func _offer() -> int:
	await _until(_free, 8.0)
	var at := Vector3(off.global_position.x - OFFER, 0.02, LANE_Z)
	await _stand(at)
	var before: int = off.swing_log.size()
	await _until(func(): return _logged("swing", before) >= 0, 10.0)
	return _logged("swing", before)


## A dodge as a player makes it: as the ring shows, running across the lane, Shift held. Since 20 Dec 2026 the ring
## follows his feet for RING_FOLLOW, then freezes; running, he's out of it before the net lands.
func _dodge() -> bool:
	return await _run_out(await _offer())


## Running out of the swing logged at `i`, as `_dodge` does.
func _run_out(i: int) -> bool:
	if i < 0:
		return false
	_key("run", true)
	_key("move_back", true)
	await _until(func(): return _logged("missed", i) >= 0 or _logged("netted", i) >= 0, Officer.WIND + 0.5)
	_key("move_back", false)
	_key("run", false)
	await _wait(2)
	return _logged("missed", i) >= 0


func _key(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	ev.strength = 1.0 if down else 0.0
	Input.parse_input_event(ev)


func _run() -> void:
	Highway.held_off = true
	# Since 20 Dec 2026 ("the catcher's fight, read his swings", piece 2): it measures the fight's other parts, so
	# every swing a slam (officer.gd `slams_only`); test_fight.gd checks the kinds.
	Officer.slams_only = true
	CityArrival.held_off = true
	DevMenu._next = "van"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	player = level.get("player")
	tasks = level.get("tasks")
	van = level.get("van")
	off = level.get("officer")
	tasks.ticked.connect(func(id: String) -> void: ticked.append([id, van.tick]))

	# --- The arrival over: hunting, and task 8 ---
	# Far off in the park meanwhile, out of his sight.
	await _until(func(): return van.phase == DogVan.Phase.OPEN, 15.0)
	await _stand(FAR)
	var arrived := await _until(func(): return not van.arriving() and van.view == DogVan.View.DONE, 10.0)
	await _wait(1)
	var key: Dictionary = tasks.key_task()
	var words := String(key.get("text", "")).split(" ").size()
	var hint_words := String(key.get("hint", "")).split(" ").size()
	_check("the arrival over, he's hunting him, and task 8's the key task: \"%s\" (%d words), \"%s\" (%d)"
		% [key.get("text", ""), words, key.get("hint", ""), hint_words], arrived and off.hunting
		and key.get("id", "") == "van" and key.text == "Tire out the huffing dogcatcher"
		and key.hint == "Run, jump, duck his net." and words >= 4 and words <= 7 and hint_words <= 5,
		"hunting %s, key %s" % [off.hunting, key])

	# --- Far off, out of his sight: he comes after him, walking ---
	var from := _v2(off.global_position).distance_to(_v2(player.global_position))
	var walked := true
	var chased := false
	for i in _secs(6.0):
		await physics_frame
		chased = chased or off.state == S.CHASE
		if i > _secs(1.0):
			walked = walked and (off.anim.assigned_animation == "walk" or off.state != S.JOB)
	var to := _v2(off.global_position).distance_to(_v2(player.global_position))
	_check("far off in the park, out of his torch's reach, he comes after him along the walkways, walking, not running",
		from - to > 4.0 and walked and not chased and off.state == S.JOB, "%.1f m to %.1f m in 6 s, walking %s, "
		% [from, to, walked] + "chased %s" % chased)

	# --- Seen: after him, and his swing; standing still, netted ---
	await _until(_free, 8.0)
	await _stand(Vector3(off.global_position.x - OFFER, 0.02, LANE_Z))
	var after := await _until(func(): return off.state == S.CHASE, 3.0)
	var marked: bool = off.alert_mark()
	await _wait(10)
	var ran: bool = off.anim.assigned_animation in ["run", "swing"]
	var before: int = off.swing_log.size()
	await _until(func(): return _logged("swing", before) >= 0, 6.0)
	var swung := _logged("swing", before)
	var swung_from := _v2(off.global_position).distance_to(_v2(player.global_position))
	_check("seeing him in his torch %.0f m off, he's after him, running, a \"!\" over him; within %.1f m he swings"
		% [OFFER, Officer.SWING_FROM], after and marked and ran and swung >= 0
		and swung_from < Officer.SWING_FROM + 0.4, "after %s, mark %s, ran %s, swung from %.2f m" % [after, marked, ran,
		swung_from])
	var stood := player.global_position
	await _until(func(): return _logged("netted", swung) >= 0 or _logged("missed", swung) >= 0, Officer.WIND + 0.5)
	await _until(func(): return not player.is_hopping(), 2.0)
	var beanie: Node3D = player.model.mouth.get_node_or_null("WornBeanie")
	_check("standing still, netted: shooed west, the beanie still on his head, and no dodge counted",
		_logged("netted", swung) >= 0 and player.global_position.x < stood.x - 0.5 and beanie != null
		and beanie.visible and off.dodges == 0, "netted %s, from %s to %s, dodges %d" % [_logged("netted", swung) >= 0,
		stood, player.global_position, off.dodges])

	# --- After it: REST where he is, then after him again ---
	await _until(func(): return off.state == S.JOB, Officer.SHOO_TIME + 4.0)
	var rested_at := off.global_position
	var post_was := _v2(off.global_position).distance_to(_v2(Officer.POST))
	var t0 := van.clock
	await _until(func(): return off.rest_left > 0.0, 0.2)
	await _until(func(): return off.rest_left <= 0.0, Officer.REST + 0.5)
	var rested := van.clock - t0
	var still := _v2(off.global_position).distance_to(_v2(rested_at))
	var post_now := _v2(off.global_position).distance_to(_v2(Officer.POST))
	var again := await _until(func(): return off.state == S.CHASE, 4.0)
	var b2: int = off.swing_log.size()
	_check("after it he stands %.0f s where he is, not back to his post, then he's after him again" % Officer.REST,
		rested >= Officer.REST - 0.05 and rested <= Officer.REST + 0.1 and still < 0.1 and post_now >= post_was - 0.1
		and again and off.hunting, "rested %.2f s, moved %.2f m, from his post %.1f m to %.1f m, again %s"
		% [rested, still, post_was, post_now, again])
	# --- A dodge, of the swing that comes now; a net that lands then; two dodges more ---
	# (Since 20 Dec 2026 a third net that lands catches him for real, CHANGE-BRIEF.md, "the catcher's fight can be lost":
	# this swing's dodged, where it landed on him till then, so the test nets him twice, and its counts are as they were.)
	await _until(func(): return _logged("swing", b2) >= 0, 8.0)
	var first := await _run_out(_logged("swing", b2))
	var one: int = off.dodges
	_check("a dodge: out of the ring as it shows, the net sticks, and that's one dodged", first and one == 1
		and not off.gave_up, "missed %s, dodges %d" % [first, one])
	var i := await _offer()
	await _until(func(): return _logged("netted", maxi(i, 0)) >= 0 or _logged("missed", maxi(i, 0)) >= 0,
		Officer.WIND + 0.5)
	_check("netted after it: that doesn't take one off", i >= 0 and _logged("netted", i) >= 0 and off.dodges == 1,
		"netted %s, dodges %d" % [i >= 0 and _logged("netted", i) >= 0, off.dodges])
	# Since 20 Dec 2026 ("the catcher's fight, read his swings"): every round's right answers, where it was a third dodge.
	var chimes_before: int = level.sound_counts.get("SFX-TASK-DONE", 0)
	var answers := 0
	for r: Array in Officer.ROUNDS:
		answers += r.size()
	var second := true
	var third := true
	for d in answers + 4:
		if off.gave_up:
			break
		third = await _dodge()
	var miss_tick := -1
	for k in range(off.swing_log.size() - 1, -1, -1):
		if String(off.swing_log[k][1]) == "missed":
			miss_tick = int(off.swing_log[k][0])
			break
	await _wait(3)
	var task_tick := -1
	for e: Array in van.events:
		if String(e[1]) == "dodged three":
			task_tick = int(e[0])
	var chimed: int = level.sound_counts.get("SFX-TASK-DONE", 0) - chimes_before
	_check("the last round's last right answer: task 8 ticks on that tick, once, with its chime, and he's given up",
		second and third and off.dodges == answers and off.gave_up and not off.hunting and tasks.is_done("van")
		and ticked.filter(func(t: Array) -> bool: return t[0] == "van").size() == 1 and absi(task_tick - miss_tick) <= 1
		and chimed == 1, "dodges %d, gave up %s, missed at %d, ticked at %d, chimes %d" % [off.dodges, off.gave_up,
		miss_tick, task_tick, chimed])

	# --- Given up: he stamps, scratches his head and walks off to the gateway, after nobody (since 20 Dec 2026, "the city's
	# finale's step 3 again, the open gate": till then he went back to his post and stood guard, then off to set the
	# marshmallow trap) ---
	var stamped := await _until(func(): return off.state == S.STAMP, Officer.STUCK + 0.5)
	var slumped := await _until(func(): return off.gate_step == Officer.Gate.SLUMP, 4.0)
	await _wait(3)
	var scratching: bool = off.anim.assigned_animation == "confused"
	var going := await _until(func(): return off.gate_step == Officer.Gate.TO_VAN, Officer.SLUMP + 1.0)
	# On his way east to the gateway, turned to it: him 3 m on along the lane, in his way.
	await _until(func(): return off.global_basis.z.x > 0.9, 3.0)
	var swings: int = off.swing_log.size()
	await _stand(Vector3(off.global_position.x + 3.0, 0.02, LANE_Z))
	var seen := false
	var after_him := false
	for k in _secs(3.0):
		await physics_frame
		seen = seen or off.eyes.seeing
		after_him = after_him or off.state == S.CHASE
	_check("tugged free, he stamps, scratches his head and walks off to the gateway; in his torch on his way, he's after "
		+ "nobody and swings at nobody", stamped and slumped and scratching and going and seen and not after_him
		and off.swing_log.size() == swings, "stamped %s, his head-scratch %s (%s), to the gateway %s (step %d), seen %s, "
		% [stamped, slumped, scratching, going, off.gate_step, seen] + "after him %s, swings %d more" % [after_him,
		off.swing_log.size() - swings])
	print("  his log: %s" % [off.swing_log])
	_finish()


func _finish() -> void:
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

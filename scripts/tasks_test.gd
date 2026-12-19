extends Node
## The automated check for level 1's first puzzles (camp_puzzles.gd) and the campers'
## routines (camp_person.gd): it plays each task through E, as the player would (an E
## press goes through camp_input.gd), and checks what the campers make of it. Run it
## headless from the project folder:
##   godot --headless --path . --audio-driver Dummy -- --tasks-test
## It prints a table and quits with exit code 0 if every check passes, 1 if not. With
## `--tasks-shots=<folder>` in a window it saves a picture at each stage, and with
## `--tasks-debug` it prints each camper's every change of state as it goes.

const CampPerson := preload("res://scripts/camp_person.gd")
const Campsite := preload("res://scripts/campsite.gd")
const Forest := preload("res://scripts/forest.gd")
const ConeDriver := preload("res://scripts/cone_driver.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")
const S := CampPerson.State
## Where he's put out of everyone's way.
const AWAY := Vector3(20.0, 0.02, 6.5)

## Set by the level (main.gd).
var level: Node
var shots := ""

var _results: Array[Array] = []
var _failed := false
var _camp: Campsite
var _puzzles: Node
var _camper: CampPerson
var _man: CampPerson
var _girl: CampPerson
var _player: Node3D
var _seen_states := {}
var _been_at := {}
var _debug := false
var _last_state := {}
var _frame := 0


func _ready() -> void:
	_camp = level.campsite
	_puzzles = _camp.puzzles
	_camper = _camp.camper
	_man = _camp.dancers[0]
	_girl = _camp.dancers[1]
	_player = level.player
	_debug = OS.get_cmdline_user_args().has("--tasks-debug")
	_run.call_deferred()


func _physics_process(_delta: float) -> void:
	_frame += 1
	for person: CampPerson in [_camper, _man, _girl]:
		if not _seen_states.has(person):
			_seen_states[person] = {}
		_seen_states[person][person.state] = true
		if not _been_at.has(person):
			_been_at[person] = {}
		if person.at_activity():
			_been_at[person][person.activity()] = true
		if _debug and _last_state.get(person, -1) != person.state:
			_last_state[person] = person.state
			print("%6.1f %-8s %-11s %-6s %s %s  him %s seeing %s" % [_camp.clock, person.name.left(8),
				S.keys()[person.state], person.activity(), person.at_activity(),
				person.global_position.snapped(Vector3.ONE * 0.01), _player.global_position.snapped(Vector3.ONE * 0.01),
				person.eyes.seeing])


func _run() -> void:
	await _wait(1.0)
	# Since 26 Oct 2026 the camp's three were the sub-tasks of one main task, Rock the party,
	# which came out on 22 Nov 2026 (CHANGE-BRIEF.md's revision of that day): a plain list.
	# Dismantle the tent joined them on 8 Nov 2026 (camp_tent.gd), Raid the bear bag on
	# 10 Nov 2026 (camp_bear_bag.gd), and Pop the balloons on 21 Nov 2026 (camp_balloons.gd), the trip line
	# in their place since 27 Nov 2026 (camp_trip.gd), and Lose the camper's hammer in the stream the same day
	# (camp_mallet.gd). Since 15 Dec 2026 the rope's task in the bear bag's place (CHANGE-BRIEF.md's revision of that
	# day, "the bear bag on her head is the finale, and a cutscene into the run").
	_check("The to-do list: the music, then the camp's six",
		"investigate marshmallows music pizza cooler mallet tent trip scare",
		" ".join(level.tasks.list.map(func(t: Dictionary) -> String: return t.id)))
	_check("Routines: the camper starts pegging out his tent", "peg", _camper.activity())
	_check("Routines: the low-poly man starts dancing", "dance", _man.activity())

	# Routines: each moves on to their next activity in turn, walking there.
	_camper._step_left = 0.01
	_man._step_left = 0.01
	_girl._step_left = 0.01
	await _wait(0.2)
	_check("Routines: each moves on to their next activity", "roast drink warm",
		" ".join([_camper.activity(), _man.activity(), _girl.activity()]))
	_check("Routines: walking there", "false false false",
		"%s %s %s" % [_camper.at_activity(), _man.at_activity(), _girl.at_activity()])
	await _until(func() -> bool: return _man.at_activity(), 10.0)
	await _wait(0.5)
	_check("Routines: the low-poly man gets to the cooler and opens it for a drink", true,
		_man.at_activity() and _man.activity() == "drink" and _puzzles._lid_open)
	await _until(func() -> bool: return _man.activity() == "dance", 6.0)
	_check("Routines: drink done, he goes back to dancing", "dance", _man.activity())
	await _wait(0.1)
	_check("Routines: he shuts the cooler after him, unless he forgets", _puzzles._forgot, _puzzles._lid_open)
	await _until(func() -> bool: return _camper.at_activity(), 15.0)
	_check("Routines: the camper sits roasting by the fire", true, _been_at[_camper].has("roast"))
	await _until(func() -> bool: return _been_at[_girl].has("warm"), 10.0)
	_check("Routines: the girl warms her hands at the fire", true, _been_at[_girl].has("warm"))
	if _girl.activity() == "warm":
		_girl._step_left = 0.01
	# From 21 Nov 2026 she minded the balloons after warming her hands, then sat on their chair (CHANGE-BRIEF.md's
	# revisions); since 27 Nov 2026, the balloons gone (the revision "a trip line takes the balloons' place"), she
	# goes from warming her hands to sit on her chair (camp_chair.gd), and that's cut short the same way.
	await _until(func() -> bool: return _girl.activity() == "sit" and _girl.at_activity(), 40.0)
	if _girl.activity() == "sit":
		_girl._step_left = 0.01
	await _until(func() -> bool: return _girl.activity() == "dance" and _girl.at_activity(), 40.0)
	_check("Routines: then to her chair to sit, and round again: she's back dancing", true,
		_girl.activity() == "dance" and _girl.at_activity())

	# Steal the marshmallows, caught: unzipped behind the roasting camper, then seen
	# with the bag; they snatch it back and the bag goes back in, zipped.
	await _settle([1, 0, 0])
	await _sneak_to(_backpack_front(), _puzzles._backpack.global_position)
	await _wait(0.3)
	_mark()
	await _press_e(Campsite.CampPuzzles.ZIP_TIME + 0.3)
	_check("Marshmallows: holding E unzips the backpack", true, _puzzles._unzipped)
	_check("Marshmallows: the bag tumbles out", true, _puzzles.bag.visible and _puzzles.bag.is_in_group("grabbable"))
	_check("Marshmallows: unzipped behind his back, unheard over the music", "WORK", S.keys()[_camper.state])
	await _press_e(0.0)
	await _wait(0.3)
	_check("Marshmallows: E picks the bag up", true, _player.held == _puzzles.bag)
	_mark()
	var by_fire := Vector3(Campsite.FIRE.x - 0.3, 0.02, Campsite.FIRE.y - 0.95)
	_stand(by_fire, _man.global_position)
	Input.action_release("sneak")
	await _until(func() -> bool: return S.TAKE in _seen(_camper) or S.TAKE in _seen(_man), 15.0)
	_check("Caught with the bag: a man snatches it back", true, S.TAKE in _seen(_camper) or S.TAKE in _seen(_man))
	_check("Caught with the bag: it's out of his mouth", false, _player.held == _puzzles.bag)
	await _wait(1.2)
	_shot("01_caught_with_the_bag_snatched_back_by-claude")
	# Since 8 Nov 2026 the bag's dropped and carried home before its puzzle resets, so the
	# check waits for that rather than a fixed 2.3 s; the expected values are the same.
	_player.place(AWAY)
	await _until(func() -> bool: return not _puzzles._unzipped, 20.0)
	_check("Caught: the backpack's zipped up again", false, _puzzles._unzipped)
	_check("Caught: the bag's back inside", false, _puzzles.bag.visible)
	_check("Caught: the task's still to do", false, level.tasks.is_done("marshmallows"))
	_player.place(AWAY)
	await _until(func() -> bool: return _states() == "WORK WORK WORK", 30.0)
	_check("Calm again after the snatch", "WORK WORK WORK", _states())

	# Steal the marshmallows, clean: behind the roasting camper, then off home with it.
	await _settle([1, 0, 0])
	await _sneak_to(_backpack_front(), _puzzles._backpack.global_position)
	await _wait(0.3)
	_mark()
	await _press_e(Campsite.CampPuzzles.ZIP_TIME + 0.3, "02_unzipping_behind_his_back_by-claude")
	_shot("03_the_bag_tumbles_out_by-claude")
	await _press_e(0.0)
	await _wait(0.3)
	_check("Marshmallows again: the bag's in his mouth", true, _player.held == _puzzles.bag)
	_check("Marshmallows again: nobody noticed", "WORK WORK WORK", _states())
	Input.action_release("sneak")
	_player.place(Forest.HOME + Vector3(1.0, 0.02, 1.2))
	await _wait(0.3)
	await _press_e(0.0)
	await _wait(0.8)
	_check("Marshmallows: dropped in his stash, the task's done", true, level.tasks.is_done("marshmallows"))

	# Music off: since 30 Nov 2026 he shoves the speaker off its stump (camp_puzzles.gd), from its west side, the
	# table's; everyone wonders, then the low-poly man sets it back up. (Till then he tugged its plug out of its side
	# and dragged the plug off on its cord, and the man found it and put it back.)
	await _settle([0, 0, 0])
	var stump: Vector3 = _puzzles._home.origin
	await _sneak_to(Vector3(stump.x - 0.55, 0.02, stump.z), Vector3(stump.x, 0.02, stump.z))
	await _wait(0.3)
	_mark()
	await _press_e(Campsite.CampPuzzles.SHOVE_TIME + 0.3)
	await _wait(Campsite.CampPuzzles.TOPPLE + 0.1)
	_check("Music off: he shoves the speaker off its stump, and it falls", true, _puzzles.lying() and _puzzles._down)
	_check("Music off: the music stops", false, _camp.music_on)
	_check("Music off: the speaker's quiet", false, _camp.party.playing)
	_check("Music off: the task's done", true, level.tasks.is_done("music"))
	_check("Music off: the dancers stop dead, mid-move", "0 0",
		"%d %d" % [_man.anim.speed_scale, _girl.anim.speed_scale])
	_shot("04_music_off_they_stop_dead_by-claude")
	var lies: Vector3 = _puzzles.speaker_middle()
	_check("Music off: it lies on the ground, off its stump", true, lies.y < 0.25
		and Vector2(lies.x - stump.x, lies.z - stump.z).length() > Campsite.SPEAKER_STUMP.x)
	_player.place(AWAY)
	await _wait(2.0)
	_check("Music off: frozen, they don't see him get away", false,
		S.STARTLED in _seen(_man) or S.STARTLED in _seen(_girl))
	_check("Music off: the dancers wonder what happened", true,
		S.INVESTIGATE in _seen(_man) and S.INVESTIGATE in _seen(_girl))
	await _until(func() -> bool: return S.FIX in _seen(_man), 20.0)
	_check("Music off: the low-poly man goes to set it back up", true, S.FIX in _seen(_man))
	await _until(func() -> bool: return _camp.music_on, 30.0)
	_check("Music off: he sets it back on its stump and the music's on", true, _camp.music_on and _camp.party.playing
		and _puzzles.standing() and _puzzles.speaker.global_transform.is_equal_approx(_puzzles._home))
	_check("Music off: the task stays done", true, level.tasks.is_done("music"))

	# Noise: the same clunk is lost in the music, and heard in the quiet.
	await _settle([0, 0, 0])
	_mark()
	var near_man: Vector3 = _man.global_position + Vector3(2.5, 0, 0)
	_camp.noise(near_man, Campsite.CampPuzzles.LID_NOISE)
	await _wait(0.5)
	_check("Noise: a clunk 2.5 m off, with the music on: unheard", false, S.INVESTIGATE in _seen(_man))
	_puzzles.music_on = false
	_camp.noise(near_man, Campsite.CampPuzzles.LID_NOISE)
	await _wait(0.5)
	_check("Noise: the same clunk with the music off: he wonders", true, S.INVESTIGATE in _seen(_man))
	_puzzles.music_on = true

	# Raid the cooler: nose the lid open while the camper's pegging his tent and the
	# others are dancing, lost in the music; then dig for the fish. Since 24 Nov 2026 the cooler's up on
	# a picnic table (campsite.gd PICNIC), so he's put up on its top beside it, behind it, facing it
	# (getting up there by jumping is played in tests/test_cooler_table.gd). Since 27 Nov 2026 he digs
	# in it for a fish (camp_puzzles.gd RUMMAGE_TIME), and coming up with it is the task (it was taking
	# a pack of sausages; till 24 Nov 2026, getting them home to his stash). Eating it is played in
	# tests/test_cooler_table.gd.
	await _settle([0, 0, 0])
	if _puzzles._lid_open:
		# Left open after a drink: shut, so it's his to open.
		_puzzles._reset_cooler()
		await _wait(0.5)
	var cooler: Node3D = _puzzles.cooler
	await _sneak_to(cooler.global_position - cooler.global_basis.z * 0.55 + Vector3(0, 0.02, 0), cooler.global_position)
	await _wait(0.3)
	_mark()
	await _press_e(Campsite.CampPuzzles.LID_TIME + 0.3, "05_nosing_the_cooler_open_by-claude")
	await _wait(0.5)
	_check("Cooler: holding E noses the lid open", true, _puzzles._lid_open)
	_check("Cooler: he can dig in it for the fish", true,
		_puzzles._digs.any(func(spot) -> bool: return spot.usable_by(_player) and spot.enabled.call()))
	await _press_e(Campsite.CampPuzzles.RUMMAGE_TIME + 0.3, "06_digging_for_the_fish_by-claude")
	await _wait(0.3)
	_check("Cooler: holding E, he digs it out, the fish in his mouth", true, _player.snack == _puzzles.fish)
	_check("Cooler: nobody noticed", "WORK WORK WORK", _states())
	Input.action_release("sneak")
	_check("Cooler: the task's done as he comes up with it", true, level.tasks.is_done("cooler"))
	# After the tasks played above, so they keep their own timing (the fire keeper, who isn't settled,
	# is where he always was at the cooler). His laugh (11 Nov 2026): heard HEAR_CHITTER
	# round, the music or not, and it turns those already wondering to where it came from.
	# Sneaking, out of the low-poly man's sight: 6.5 m behind him, further than other noises
	# carry with the music on.
	await _settle([0, 0, 0])
	Input.action_press("sneak")
	_mark()
	var behind: Vector3 = _man.global_position - _man.global_basis.z * 6.5
	_player.place(Vector3(behind.x, 0.02, behind.z))
	await _wait(0.1)
	_player.chitter()
	await _wait(0.1)
	_check("Laugh: 6.5 m behind him, the music on: he turns to it", "true true",
		"%s %s" % [_camp.music_on, S.INVESTIGATE in _seen(_man) and _man._noise_at.distance_to(_player.global_position) < 0.3])
	var side: Vector3 = _man.global_position + _man.global_basis.x * 6.0
	_player.place(Vector3(side.x, 0.02, side.z))
	_player.chitter()
	await get_tree().physics_frame
	_check("Laugh again from his side while he wonders: he turns to that one", "INVESTIGATE true",
		"%s %s" % [S.keys()[_man.state], _man._noise_at.distance_to(_player.global_position) < 0.3])
	_player.place(AWAY)
	Input.action_release("sneak")

	# His running and his landing from a jump (11 Nov 2026): heard HEAR_STEPS round, as his
	# laugh is, the music or not. 5.3 m behind the low-poly man, out of his sight: further
	# than his running was heard before (4 m). Run past by hand (as Shift and a key would),
	# or a jump on the spot.
	for how: String in ["Running", "A jump"]:
		await _settle([0, 0, 0])
		_mark()
		behind = _man.global_position - _man.global_basis.z * 5.3
		_player.place(Vector3(behind.x, 0.02, behind.z))
		_player.velocity = Vector3.ZERO
		await _wait(0.1)
		if how == "Running":
			_player.run_off(_man.global_basis.x, 0.5)
		else:
			_player.jump()
		await _until(func() -> bool: return S.INVESTIGATE in _seen(_man), 1.2)
		_check("%s 5.3 m behind him, the music on: he turns to it" % how, "true true",
			"%s %s" % [_camp.music_on, S.INVESTIGATE in _seen(_man)])
		_player.place(AWAY)

	# The cones and how he moves (11 Nov 2026): they show while he sneaks, fade while he
	# moves about upright, and stay as they were while he stands still. On the trail, out of
	# everyone's sight, read off the low-poly man's cone.
	await _settle([0, 0, 0])
	await _until(func() -> bool: return _man.eyes.showing(), 10.0)
	Input.action_press("move_right")
	await _wait(ConeDriver.STEALTH_OUT + 0.3)
	var walking := _cone_shown(_man)
	Input.action_release("move_right")
	await _wait(0.8)
	var stopped := _cone_shown(_man)
	Input.action_press("sneak")
	await _wait(VisionCone.FADE_OUT + 0.2)
	_check("Cones: walking upright they fade; stopped, they stay faded; sneaking, they're back", "true 0.00 0.00 1.00",
		"%s %.2f %.2f %.2f" % [_man.eyes.showing(), walking, stopped, _cone_shown(_man)])
	Input.action_release("sneak")

	# Ticked off last of all (since 14 Dec 2026), after the hearing and the cones: with every task done the cake's party
	# comes on its own (camp_finale.gd, CHANGE-BRIEF.md's revision "the party starts once the cake's out"), and the men
	# gathering at her chair for it don't turn to a noise. Till then this came before the hearing.
	# The tent (8 Nov 2026) is played through in tent_test.gd, the trip line (27 Nov 2026, in the balloons' place; its
	# task again since 15 Dec 2026, in the bear bag's place, after a week as the cake's) in tests/test_trip_line.gd; here
	# they're ticked off, so this still checks the list is done once every task is.
	level.tasks.done("tent")
	level.tasks.done("trip")
	# Eat the pizza (23 Nov 2026) is played through in tests/test_pizza_task.gd.
	level.tasks.done("pizza")
	# Scare a camper (23 Nov 2026) is played through in tests/test_box_scare.gd.
	level.tasks.done("scare")
	# Lose the camper's hammer in the stream (27 Nov 2026) is played through in tests/test_mallet_stream.gd.
	level.tasks.done("mallet")
	_check("All nine tasks done", true, level.tasks.all_done())
	await _wait(1.0)
	_shot("07_loot_in_his_stash_all_ticked_by-claude")

	for music in [level._music, level._sleep_music]:
		if music:
			music.stop()
	if _camp.party:
		_camp.party.stop()
	await _wait(0.3)
	_finish()


# --- Moves ---------------------------------------------------------------------

## Out of the way, everyone calm, then each at step `steps[i]` of their routine (the
## camper, the low-poly man, the girl), staying at it; and since 21 Nov 2026 the fire keeper
## too, at the first step of his (eating at the table, away from the backpack), so where his
## routine has got to doesn't depend on how long the scenes before took (CHANGE-BRIEF.md,
## "the tasks test settles the fire keeper too").
func _settle(steps: Array) -> void:
	Input.action_release("sneak")
	_player.place(AWAY)
	await _until(func() -> bool: return _states() == "WORK WORK WORK", 40.0)
	var people: Array[CampPerson] = [_camper, _man, _girl, _camp.keeper]
	var at_steps: Array = steps + [0]
	for i in people.size():
		if people[i]._step != at_steps[i]:
			people[i]._step = at_steps[i]
			people[i]._arrived = false
		people[i]._step_left = 400.0
	await _until(func() -> bool: return people.all(func(p: CampPerson) -> bool: return p.at_activity()), 30.0)
	await _wait(0.5)


func _backpack_front() -> Vector3:
	var pack: Node3D = _puzzles._backpack
	return pack.global_position + pack.global_basis.z * 0.42 + Vector3(0, 0.02, 0)


## Sneaking, put at `at` facing `look`. He's sneaking before he's put there, as he
## would be walking up.
func _sneak_to(at: Vector3, look: Vector3) -> void:
	Input.action_press("sneak")
	await get_tree().physics_frame
	await get_tree().physics_frame
	_stand(at, look)


func _stand(at: Vector3, look: Vector3) -> void:
	var d := look - at
	_player.global_basis = Basis(Vector3.UP, atan2(-d.x, -d.z))
	_player.place(at)


## E pressed (through the level's input, as a key would be), held `hold` seconds;
## with `shot`, a picture halfway through.
func _press_e(hold: float, shot := "") -> void:
	var down := InputEventAction.new()
	down.action = "grab"
	down.pressed = true
	Input.parse_input_event(down)
	if shot != "":
		await _wait(hold * 0.5)
		_shot(shot)
		await _wait(hold * 0.5)
	else:
		await _wait(maxf(hold, 0.05))
	var up := InputEventAction.new()
	up.action = "grab"
	up.pressed = false
	Input.parse_input_event(up)
	await _wait(0.05)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _until(done: Callable, timeout: float) -> void:
	var left := timeout
	while left > 0.0 and not done.call():
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()


func _mark() -> void:
	_seen_states.clear()


## How much of `person`'s cone shows (the cone shader's `shown`, as cone_driver.gd sets it).
func _cone_shown(person: CampPerson) -> float:
	return person.eyes.material().get_shader_parameter("shown")


func _seen(person: CampPerson) -> Array:
	return _seen_states.get(person, {}).keys()


func _states() -> String:
	return " ".join([_camper, _man, _girl].map(func(p: CampPerson) -> String: return S.keys()[p.state]))


func _check(name: String, expected, actual) -> void:
	var ok: bool = str(expected) == str(actual)
	_failed = _failed or not ok
	_results.append([name, str(expected), str(actual), "pass" if ok else "FAIL"])


func _shot(name: String) -> void:
	if shots == "" or DisplayServer.get_name() == "headless":
		return
	DirAccess.make_dir_recursive_absolute(shots)
	get_viewport().get_texture().get_image().save_png(shots.path_join(name + ".png"))


func _finish() -> void:
	print("")
	print("Camp tasks check, %s" % Time.get_datetime_string_from_system())
	for r: Array in _results:
		print("  %-4s  %-66s expected %-16s got %s" % [r[3], r[0], r[1], r[2]])
	print("RESULT: %s (%d checks)" % ["all checks passed" if not _failed else "SOME CHECKS FAILED", _results.size()])
	get_tree().quit(1 if _failed else 0)

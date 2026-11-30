extends SceneTree
## Shut off the party's music (scripts/camp_puzzles.gd, since 30 Nov 2026): the speaker on its stump, shoved off.
##
## In the real level (main.tscn at the developer menu's "fire" point, the camp's tasks revealed), with the campers
## blind to him (campsite.gd `cones_on` off, as `--dev-unseen` has them); driven with real key presses
## (Input.parse_input_event), read each physics tick after the game's. It checks:
##   - the task's hint, 5 words at most, and no plug or cord left;
##   - the speaker stands on its stump (campsite.gd SPEAKER_STUMP), which is solid: walking at it, he's stopped;
##   - E held at it: he's brought to its foot and shoves at it up on his hind legs (his `push` clip); it rocks on the
##     stump (camp_puzzles.gd ROCK), and stays on it;
##   - let go early, it sits back down on the stump, and the music plays on;
##   - held for SHOVE_TIME, it topples off away from him: the music plays on while it falls, and stops as it lands;
##   - it lies on the ground off the stump, on the far side from him, its light out, dirt kicked up;
##   - lying there, it isn't his to shove;
##   - the low-poly man comes, stands beside it and lifts it (his `lift`), and it's in his hands; he carries it to the
##     stump upright in both hands (`carry`), by its sides in front of his chest; he sets it down on the stump, playing his `lift` back, exactly where it
##     stood, and the music and its light are on again; the task stays done. (Since 30 Nov 2026, after the author's
##     "make the animation for it better": till then he bent to it and it swung back up onto the stump by itself.)
## Run it from the project folder:
##   bash scripts/run-test.sh test_speaker_stump.gd 60
## It prints PASS or FAIL per check and a count, and quits with exit code 1 if any check fails.
## Written by Claude Code on 30 Nov 2026.

signal ticked

const DevMenu := preload("res://scripts/dev_menu.gd")
const Campsite := preload("res://scripts/campsite.gd")
const CampPuzzles := preload("res://scripts/camp_puzzles.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]

var level: Node
var camp: Node
var player: CharacterBody3D
var puzzles: CampPuzzles

var _checks := 0
var _failed := 0


func _initialize() -> void:
	var probe := Probe.new()
	probe.test = self
	probe.process_physics_priority = 1000
	root.add_child(probe)
	DevMenu._next = "fire"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The speaker on its stump: the real level at the developer menu's \"fire\" point, %d physics ticks a second"
		% Engine.physics_ticks_per_second)
	_run()


class Probe extends Node:
	var test: Object

	func _physics_process(_delta: float) -> void:
		test.call("step")


func step() -> void:
	if player == null and level and level.get("player") and level.get("campsite") and level.campsite.get("puzzles"):
		camp = level.campsite
		puzzles = camp.puzzles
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


func _wait(n: int) -> void:
	for i in n:
		await ticked


func _until(cond: Callable, most: int) -> bool:
	for i in most:
		if cond.call():
			return true
		await ticked
	return cond.call()


func _ticks(seconds: float) -> int:
	return ceili(seconds * Engine.physics_ticks_per_second)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Puts him at `from`, facing `at` (he faces his -Z).
func _stand(from: Vector3, at: Vector3) -> void:
	player.call("place", Vector3(from.x, 0.02, from.z))
	player.rotation.y = atan2(-(at.x - from.x), -(at.z - from.z))
	player.velocity = Vector3.ZERO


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


## How far the speaker leans from upright (degrees).
func _lean() -> float:
	return rad_to_deg(puzzles.speaker.global_basis.y.normalized().angle_to(Vector3.UP))


func _run() -> void:
	await _until(func() -> bool: return player != null, 60)
	camp.set("cones_on", false)
	await _wait(30)
	var tasks = level.tasks
	var task: Dictionary = {}
	for t: Dictionary in tasks.list:
		if t.id == "music":
			task = t
	var hint: String = task.get("hint", "")
	_check("the task's hint is \"Shove it off its stump.\", 5 words at most; no plug or cord left",
		hint == "Shove it off its stump." and hint.split(" ", false).size() <= 5 and puzzles.get("plug") == null
		and puzzles.get("_cord") == null, "\"%s\", plug %s" % [hint, puzzles.get("plug")])

	var home: Transform3D = puzzles._home
	var stump := Vector3(home.origin.x, 0.0, home.origin.z)
	_check("the speaker stands on its stump", absf(home.origin.y - Campsite.SPEAKER_STUMP.z) < 0.001
		and _flat(home.origin, camp._v3(Campsite.SPEAKER[0])) < 0.001 and puzzles.standing() and camp.music_on,
		"its foot %.3f m up (the stump %.2f m), standing %s, music %s" % [home.origin.y, Campsite.SPEAKER_STUMP.z,
			puzzles.standing(), camp.music_on])

	# The stump is solid: walking at it from its east, he's stopped at it.
	var east := Vector3(1, 0, 0)
	_stand(stump + east * 1.4, stump)
	await _wait(5)
	_move(-east)
	await _wait(_ticks(1.2))
	_move(Vector3.ZERO)
	await _wait(5)
	var stopped := _flat(player.global_position, stump)
	_check("the stump is solid: walking at it, he's stopped at it", stopped > Campsite.SPEAKER_STUMP.x
		and stopped < 0.6 and puzzles.standing(), "%.2f m from its middle" % stopped)

	# Shoving, let go early: it rocks, and sits back down.
	var west := Vector3(-1, 0, 0)
	_stand(stump + west * 0.6, stump)
	await _wait(10)
	_key(KEY_E, true)
	var pushing := 0
	var rock_most := 0.0
	var on_stump := true
	var at_foot := INF
	var half := _ticks(CampPuzzles.SHOVE_TIME * 0.6)
	for i in half:
		await ticked
		if player.model.pushing and player.model._anim.assigned_animation == "push":
			pushing += 1
		rock_most = maxf(rock_most, _lean())
		on_stump = on_stump and puzzles.standing() and puzzles.speaker.global_position.y > Campsite.SPEAKER_STUMP.z - 0.05
		at_foot = minf(at_foot, _flat(player.global_position, puzzles._shove.global_position))
	_check("E held at it: he's brought to its foot and shoves at it up on his hind legs (`push`)",
		pushing > half * 0.6 and at_foot < 0.3, "%d of %d ticks shoving, his middle %.2f m from its foot" % [pushing,
			half, at_foot])
	_check("it rocks on the stump as he shoves, and stays on it", rock_most > 1.5 and rock_most <= CampPuzzles.ROCK + 0.5
		and on_stump and camp.music_on, "leaning up to %.1f°, on the stump %s, music %s" % [rock_most, on_stump,
			camp.music_on])
	_key(KEY_E, false)
	await _wait(_ticks(0.5))
	_check("let go early, it sits back down on the stump, and the music plays on", puzzles.standing()
		and puzzles.speaker.global_transform.is_equal_approx(home) and camp.music_on and not tasks.is_done("music"),
		"standing %s, leaning %.2f°, music %s" % [puzzles.standing(), _lean(), camp.music_on])

	# Held to the end: off it goes.
	await _until(func() -> bool: return puzzles._shove.progress <= 0.0, _ticks(10.0))
	_stand(stump + west * 0.6, stump)
	await _wait(10)
	var him: Vector3 = player.global_position
	_key(KEY_E, true)
	await _until(func() -> bool: return puzzles._fall_t >= 0.0, _ticks(CampPuzzles.SHOVE_TIME + 1.0))
	_key(KEY_E, false)
	var fell_at: int = Engine.get_physics_frames()
	var falling_music := true
	await _until(func() -> bool: return puzzles._down, _ticks(1.0))
	var dirt: int = puzzles._chips.size()
	var landed_after: float = (Engine.get_physics_frames() - fell_at) / float(Engine.physics_ticks_per_second)
	falling_music = landed_after > CampPuzzles.TOPPLE - 0.05
	_check("held for %.1f s, it topples off: the music plays on as it falls, and stops as it lands" % CampPuzzles.SHOVE_TIME,
		falling_music and not camp.music_on and tasks.is_done("music"),
		"landed %.2f s after it went over, music %s, done %s" % [landed_after, camp.music_on, tasks.is_done("music")])
	await _until(func() -> bool: return puzzles._fall_t < 0.0, _ticks(1.0))
	var mid: Vector3 = puzzles.speaker_middle()
	var away: float = (mid - stump).dot((stump - him) * Vector3(1, 0, 1))
	var led: Node3D = puzzles.speaker.get_meta("led")
	_check("it lies on the ground off the stump, on the far side from him, its light out, dirt kicked up", mid.y < 0.25
		and _flat(mid, stump) > Campsite.SPEAKER_STUMP.x and away > 0.0 and _lean() > 80.0 and not led.visible
		and dirt > 0, "its middle %.2f m up, %.2f m from the stump's middle, leaning %.0f°, light %s, %d clods" % [mid.y,
			_flat(mid, stump), _lean(), led.visible, dirt])

	# Lying there, it isn't his to shove.
	_stand(mid + west * 0.6, mid)
	await _wait(10)
	_key(KEY_E, true)
	await _wait(_ticks(0.5))
	var shoving: bool = player.model.pushing
	_key(KEY_E, false)
	await _wait(5)
	_check("lying there, it isn't his to shove", not puzzles._shove.enabled.call() and not shoving and puzzles._down,
		"open %s, shoving %s" % [puzzles._shove.enabled.call(), shoving])
	_stand(stump + Vector3(0, 0, 9.0), stump)

	# The low-poly man lifts it, carries it to the stump and sets it back up on it.
	var man: CampPerson = camp.dancers[0]
	var lifted := await _until(func() -> bool: return puzzles.held_by(man), _ticks(40.0))
	var lift_clip: String = man.anim.assigned_animation
	var held_in: bool = puzzles.speaker.get_parent() is Skeleton3D
	_check("the low-poly man comes, stands beside it and lifts it (`lift`): it's in his hands", lifted
		and lift_clip == "lift" and held_in and man.state == CampPerson.State.FIX,
		"in his hands %s, playing %s, on his skeleton %s" % [lifted, lift_clip, held_in])
	await _until(func() -> bool: return man.get("_fix_stage") == 2, _ticks(5.0))
	var ticks := 0
	var carrying := 0
	var upright := 1.0
	var low := INF
	var high := -INF
	while man.get("_fix_stage") == 2 and ticks < _ticks(20.0):
		await ticked
		ticks += 1
		if man.anim.current_animation == "carry":
			carrying += 1
		upright = minf(upright, puzzles.speaker.global_basis.y.normalized().dot(Vector3.UP))
		low = minf(low, puzzles.speaker.global_position.y)
		high = maxf(high, puzzles.speaker.global_position.y)
	_check("he carries it to the stump upright in both hands (`carry`), by its sides in front of his chest, its foot about 0.7 m up",
		ticks > 5 and carrying >= ticks - 2 and upright > 0.97 and low > 0.6 and high < 0.85,
		"%d ticks carrying (%d playing carry), upright %.3f, its foot %.2f–%.2f m up" % [ticks, carrying, upright, low,
			high])
	# (A lambda keeps its own copy of a local, so what it sees is kept in a dictionary.)
	var seen := {"back": false}
	var set_down := await _until(func() -> bool:
		if man.anim.current_animation == "lift" and man.anim.get_playing_speed() < 0.0:
			seen.back = true
		return camp.music_on, _ticks(6.0))
	var backwards: bool = seen.back
	_check("he sets it down on the stump, playing his `lift` back: where it stood, the music and its light on again, the task still done",
		set_down and backwards and puzzles.standing() and puzzles.speaker.global_transform.is_equal_approx(home)
		and puzzles.speaker.get_parent() == camp and led.visible and camp.party.playing and tasks.is_done("music"),
		"set down %s, the lift played back %s, standing %s, light %s, music %s, done %s" % [set_down, backwards,
			puzzles.standing(), led.visible, camp.music_on, tasks.is_done("music")])
	var back := await _until(func() -> bool: return man.state in [CampPerson.State.RETURN, CampPerson.State.WORK], _ticks(3.0))
	_check("then he stands up and goes back to his routine", back, CampPerson.State.keys()[man.state])

	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _checks, _failed])
	quit(1 if _failed > 0 else 0)

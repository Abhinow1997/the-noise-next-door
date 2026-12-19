extends SceneTree
## Level 2's music (CHANGE-BRIEF.md, revised 17 Dec 2026: "Level 2 gets the town's music, and past the highway the cars'
## horns stop"; the author: "use this music for the city level"), through the real game from F1's city start, with real
## keys. It checks:
##   - Level 2's music is the city loop (main.gd CITY_MUSIC_PATH), on the music's bus, playing on while paused, and none
##     of Level 1's music is built;
##   - its loop: from its start, then round and round from 46.06 s to 107.76 s (its .import), 48 kHz stereo;
##   - it fades in, from -60 dB to CITY_MUSIC_DB over MUSIC_FADE_IN, never going down on the way;
##   - Esc: paused, it plays on, muffled and PAUSE_DB down on the music's bus, as Level 1's; Esc again, as it was;
##   - M mutes it, the music's bus; M again, it's back;
##   - as the road's task ticks (his arrival past the town fence), it dips DUCK_DB under the task's chime, then back up
##     to CITY_MUSIC_DB, as Level 1's does;
##   - Level 1 as it was: at F1's "free" point, the forest loop, and no city music.
## A headless run hears nothing: it checks what plays, on which bus, and how loud it's set.
## Run it from the project folder:
##   bash scripts/run-test.sh test_city_music.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 17 Dec 2026.

const Main := preload("res://scripts/main.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Highway := preload("res://scripts/highway.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const City := preload("res://scripts/city.gd")

## The loop, in samples at 48 kHz (assets/audio/music/city-loop.wav.import, from design/music/make_city_loop.py).
const LOOP_BEGIN := 2211008
const LOOP_END := 5172480

var level: Node
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's music: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	Highway.held_off = true
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame


func _frames(n: int) -> void:
	for i in n:
		await process_frame


## This frame's length (s): under --fixed-fps, game time follows frames.
func _dt() -> float:
	return get_root().get_process_delta_time()


func _key(key: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = key
		ev.physical_keycode = key
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await _frames(2)


func _load(point: String) -> void:
	if level:
		level.queue_free()
		await process_frame
	DevMenu._next = point
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level


func _music() -> AudioStreamPlayer:
	return level.get("_city_music")


func _run() -> void:
	await _load("city")
	await process_frame
	var music := _music()
	var stream: AudioStream = music.stream if music else null
	_check("F1's city start: Level 2's music is the city loop, playing on the music's bus, playing on while paused, and"
		+ " none of Level 1's music built", music != null and stream != null
		and stream.resource_path == Main.CITY_MUSIC_PATH and music.playing and music.bus == "Music"
		and music.process_mode == Node.PROCESS_MODE_ALWAYS and level.get("_music") == null
		and level.get("_sleep_music") == null and level.get("chase_stream") == null,
		"%s, playing %s, bus %s" % [stream.resource_path if stream else "none", music.playing if music else false,
		music.bus if music else "-"])
	if music == null:
		_finish()
		return
	var wav := stream as AudioStreamWAV
	_check("its loop: from its start, then round and round from %.2f s to %.2f s, 48 kHz stereo"
		% [LOOP_BEGIN / 48000.0, LOOP_END / 48000.0], wav != null and wav.loop_mode == AudioStreamWAV.LOOP_FORWARD
		and wav.loop_begin == LOOP_BEGIN and wav.loop_end == LOOP_END and wav.mix_rate == 48000 and wav.stereo,
		"mode %s, %d to %d, %d Hz, stereo %s" % [wav.loop_mode, wav.loop_begin, wav.loop_end, wav.mix_rate, wav.stereo]
		if wav else "not a WAV")

	# Its fade in, from where it started (this frame, or the one before).
	var first := music.volume_db
	var t := 0.0
	var rising := true
	var was := first
	var reached := -1.0
	while t < Main.MUSIC_FADE_IN + 1.0:
		await process_frame
		t += _dt()
		rising = rising and music.volume_db >= was - 0.001
		was = music.volume_db
		if reached < 0.0 and music.volume_db >= Main.CITY_MUSIC_DB - 0.01:
			reached = t
	_check("it fades in, from %.1f dB to CITY_MUSIC_DB (%.1f dB), never going down, there %.2f s on (MUSIC_FADE_IN %.1f s)"
		% [first, Main.CITY_MUSIC_DB, reached, Main.MUSIC_FADE_IN], first < -50.0 and rising and reached > 0.0
		and absf(reached - Main.MUSIC_FADE_IN) < 0.15 and absf(music.volume_db - Main.CITY_MUSIC_DB) < 0.01,
		"%.2f dB now" % music.volume_db)

	# The level makes the music's bus (main.gd `setup_buses`), read here, once the audio server has it by name.
	var bus := AudioServer.get_bus_index("Music")
	await _key(KEY_ESCAPE)
	var held := paused
	var muffled := AudioServer.is_bus_effect_enabled(bus, 0)
	var down := AudioServer.get_bus_volume_db(bus)
	var playing := music.playing
	await _wait(30)
	var still := music.playing and not music.stream_paused
	await _key(KEY_ESCAPE)
	_check("Esc: paused, it plays on, muffled and PAUSE_DB down on the music's bus; Esc again, as it was", held
		and muffled and absf(down + Main.PAUSE_DB) < 0.01 and playing and still and not paused
		and not AudioServer.is_bus_effect_enabled(bus, 0) and AudioServer.get_bus_volume_db(bus) == 0.0
		and music.playing, "paused %s, muffled %s, %.1f dB, playing %s then %s" % [held, muffled, down, playing, still])

	await _key(KEY_M)
	var muted := AudioServer.is_bus_mute(bus)
	await _key(KEY_M)
	_check("M mutes it, the music's bus; M again, it's back", muted and not AudioServer.is_bus_mute(bus)
		and music.playing, "muted %s, then %s" % [muted, AudioServer.is_bus_mute(bus)])

	# His arrival past the town fence ticks the road's task, with its chime.
	var player: Node3D = level.get("player")
	var arrival: CityArrival = level.get("arrival")
	var chime: AudioStreamPlayer = level.get("_task_sound")
	player.call("place", Vector3(City.fence_x() + 2.0, 0.02, 0.0))
	var low := INF
	var waited := 0
	while not arrival.arrived and waited < 120:
		await physics_frame
		waited += 1
	var length := chime.stream.get_length() if chime and chime.stream else 0.0
	t = 0.0
	while t < length + 1.0:
		await process_frame
		t += _dt()
		low = minf(low, music.volume_db)
	var chimed := chime != null and chime.stream != null and int(level.sound_counts.get("SFX-TASK-DONE", 0)) == 1
	_check("as the road's task ticks, it dips DUCK_DB under the chime (to %.2f dB), then back to CITY_MUSIC_DB (%.2f dB)"
		% [low, music.volume_db], arrival.arrived and chimed and absf(low - (Main.CITY_MUSIC_DB - Main.DUCK_DB)) < 0.05
		and absf(music.volume_db - Main.CITY_MUSIC_DB) < 0.01, "chime %s, %.2f s" % [chimed, length])

	# Level 1 as it was.
	await _load("free")
	await _wait(10)
	var forest: Node = level.get("_music")
	_check("Level 1 as it was: at F1's \"free\" point, the forest loop, and no city music", forest != null
		and forest.get("stream") != null and forest.get("stream").resource_path == Main.MUSIC_PATH
		and level.get("_city_music") == null, "%s, city %s" % [forest.get("stream").resource_path
		if forest and forest.get("stream") else "none", level.get("_city_music")])
	_finish()


func _finish() -> void:
	Highway.held_off = false
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

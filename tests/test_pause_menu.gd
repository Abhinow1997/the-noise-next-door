extends SceneTree
## Esc's pause page (scripts/pause_menu.gd, 16 Dec 2026; the author: "in the game when clicked esc the user should be
## given the general options abt music sound and instructions/control details look the tab or the to do list"),
## through the real level at the developer menu's "free" point, with real input (keys and the mouse through
## Input.parse_input_event()). It checks:
##   - Esc pauses the game and brings the page up, PAUSED, its six lines, Resume marked; the music muffled and 8 dB
##     down as before; the TO DO list out of sight behind it;
##   - every line on both its pages is 5 words at most, and fits on the page's ruled lines;
##   - the volumes: Left and Right step them, as on the title's Settings page, into the buses and the settings file;
##     Enter mutes and brings back, as M and N do (and M and N still work over it); a click on a tick sets it;
##   - Full screen on and off; Quit to title asks once more;
##   - Controls: the keys' page, agreeing with the game's own keys (main.gd INPUTS), and Esc turning back from it;
##   - the page's keys don't walk him, and Space choosing Resume doesn't make him chitter;
##   - Esc again, or a click on Resume, carries on: the page away, the TO DO list back, the music as it was;
##   - F1's restart while paused (the developer menu's, scripts/dev_menu.gd): the level starts again at its point, the
##     game running, the music not left muffled and quiet;
##   - Quit to title, chosen twice: the level starts again under the title, the game running, the music as it was.
## It puts the player's own settings file back afterwards. Run it from the project folder:
##   bash scripts/run-test.sh test_pause_menu.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 16 Dec 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const PauseMenu := preload("res://scripts/pause_menu.gd")
const PlanNote := preload("res://scripts/plan_note.gd")
const GameSettings := preload("res://scripts/game_settings.gd")
const Main := preload("res://scripts/main.gd")

var level: Node
var player: Node3D
var pause: PauseMenu
var _checks := 0
var _failed := 0
## The test's own settings file (in the run's user folder, run-test.sh's scratch).
const SETTINGS := "user://test_pause_menu_settings.cfg"


func _initialize() -> void:
	# Since 20 Dec 2026 (Assignment 10's save rules) a settings file of its own, none to start with: a headless run
	# reads and writes none unless a test sets its path. Till then it set the player's own aside and put it back.
	GameSettings.path_override = SETTINGS
	_remove_settings()
	GameSettings.music = GameSettings.STEPS
	GameSettings.effects = GameSettings.STEPS
	GameSettings.fullscreen = false
	GameSettings.save_settings()
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("Esc's pause page: the real level at the developer menu's \"free\" point, %d physics ticks a second"
		% Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _key(key: Key, hold := 0) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = key
		ev.physical_keycode = key
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await _frames(2 + (hold if pressed else 0))


func _mouse_to(at: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = at
	ev.global_position = at
	Input.parse_input_event(ev)
	await _frames(2)


func _click(at: Vector2) -> void:
	await _mouse_to(at)
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = at
		ev.global_position = at
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await _frames(2)


## Waits till the page is all the way up (or all the way down), at most 3 s of frames.
func _settle(up: bool) -> void:
	for i in 3 * Engine.get_frames_per_second() + 200:
		if pause.up() == (1.0 if up else 0.0):
			return
		await process_frame


func _amp_db(bus_name: String) -> float:
	var bus := AudioServer.get_bus_index(bus_name)
	for i in AudioServer.get_bus_effect_count(bus):
		var effect := AudioServer.get_bus_effect(bus, i)
		if effect is AudioEffectAmplify:
			return effect.volume_db
	return NAN


func _saved(section: String, key: String) -> Variant:
	var cfg := ConfigFile.new()
	cfg.load(GameSettings.path())
	return cfg.get_value(section, key)


func _muted(bus_name: String) -> bool:
	return AudioServer.is_bus_mute(AudioServer.get_bus_index(bus_name))


## As the game was before the page: the music muffled and 8 dB down while paused, as it was without them.
func _music_paused() -> bool:
	var music := AudioServer.get_bus_index("Music")
	return AudioServer.is_bus_effect_enabled(music, 0) and is_equal_approx(AudioServer.get_bus_volume_db(music), -8.0)


func _music_running() -> bool:
	var music := AudioServer.get_bus_index("Music")
	return not AudioServer.is_bus_effect_enabled(music, 0) and is_equal_approx(AudioServer.get_bus_volume_db(music), 0.0)


## Every piece on the page now: the most words in one, and those that end past the ruled lines on the right.
func _fit_report() -> Array:
	var most := 0
	var over: Array = []
	for text: String in pause.words():
		most = maxi(most, text.split(" ", false).size())
	for piece: Dictionary in pause.layout():
		if piece.right > PlanNote.RULE_X.y:
			over.append("%s ends at %.0f" % [piece.text, piece.right])
	return [most, over]


func _run() -> void:
	await _frames(2)
	level.get("campsite").cones_on = false
	await _frames(40)
	player = level.get("player")
	pause = level.get("_pause")
	var plan: Control = level.get("_plan")
	# He can chitter here: Space, the game running.
	var first: int = level.sound_counts.get("SFX-CHITTER", 0)
	await _key(KEY_SPACE)
	await _frames(40)
	var chitters: int = level.sound_counts.get("SFX-CHITTER", 0)
	_check("first, the game running: Space, and he chitters", chitters == first + 1, "%d then %d" % [first, chitters])
	var before := player.global_position

	# Esc: paused, the page up.
	await _key(KEY_ESCAPE)
	await _settle(true)
	_check("Esc: the game pauses and the pause page comes up, PAUSED, Resume marked", paused and pause.open
		and pause.up() == 1.0 and pause.words()[0] == PauseMenu.TITLE and pause.marked() == 0,
		"paused %s, up %.2f, %s, marked %d" % [paused, pause.up(), pause.words()[0], pause.marked()])
	var lines := pause.layout().map(func(p: Dictionary) -> String: return p.text)
	_check("its lines: Resume, Music, Effects, Full screen, Controls, Quit to title", lines == PauseMenu.ITEMS, lines)
	_check("as before: the music muffled and 8 dB down while paused", _music_paused(),
		AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")))
	_check("the TO DO list out of sight behind it", not plan.visible, plan.visible)

	# The volumes, from full.
	await _key(KEY_S)
	await _key(KEY_LEFT)
	_check("Down marks Music, and Left takes it a step down: into its bus and the settings file",
		pause.marked() == PauseMenu.MUSIC and GameSettings.music == GameSettings.STEPS - 1
		and is_equal_approx(_amp_db("Music"), linear_to_db(0.9)) and _saved("audio", "music") == GameSettings.STEPS - 1,
		"marked %d, music %d, %.2f dB, saved %s" % [pause.marked(), GameSettings.music, _amp_db("Music"),
			_saved("audio", "music")])
	await _key(KEY_ENTER)
	var muted_shown: bool = PauseMenu.MUTED in pause.words()
	var fit := _fit_report()
	_check("Enter on Music mutes it, as M does: \"muted\" after its ticks, on the page", _muted("Music") and muted_shown
		and fit[1].is_empty(), "muted %s, shown %s, %s" % [_muted("Music"), muted_shown, fit[1]])
	await _key(KEY_RIGHT)
	_check("Right on it, muted: brought back, and back up to full", not _muted("Music")
		and GameSettings.music == GameSettings.STEPS and not PauseMenu.MUTED in pause.words(),
		"muted %s, music %d" % [_muted("Music"), GameSettings.music])
	await _key(KEY_M)
	var m_muted := _muted("Music") and PauseMenu.MUTED in pause.words()
	await _key(KEY_N)
	var n_muted := _muted("SFX") and pause.words().count(PauseMenu.MUTED) == 2
	await _key(KEY_M)
	await _key(KEY_N)
	_check("M and N still mute over it, and it shows; again, they're back", m_muted and n_muted
		and not _muted("Music") and not _muted("SFX") and paused,
		"M %s, N %s, now %s %s" % [m_muted, n_muted, _muted("Music"), _muted("SFX")])
	await _key(KEY_DOWN)
	await _key(KEY_LEFT)
	await _key(KEY_A)
	_check("Effects: Left, then A, two steps down, into its bus and the settings file", pause.marked() == PauseMenu.EFFECTS
		and GameSettings.effects == GameSettings.STEPS - 2 and is_equal_approx(_amp_db("SFX"), linear_to_db(0.8))
		and _saved("audio", "effects") == GameSettings.STEPS - 2,
		"marked %d, effects %d, %.2f dB" % [pause.marked(), GameSettings.effects, _amp_db("SFX")])
	await _click(pause.tick_point(PauseMenu.MUSIC, 4))
	var at_five := GameSettings.music
	var marked_music := pause.marked()
	await _click(pause.tick_point(PauseMenu.MUSIC, GameSettings.STEPS - 1))
	_check("the mouse: over Music it's marked, a click on its 5th tick sets it to 5, on its last to full",
		marked_music == PauseMenu.MUSIC and at_five == 5 and GameSettings.music == GameSettings.STEPS
		and _saved("audio", "music") == GameSettings.STEPS, "marked %d, %d then %d" % [marked_music, at_five,
			GameSettings.music])
	await _key(KEY_RIGHT, 0)
	await _key(KEY_D)
	_check("Right and D on Music, already full: it stays full, and Effects as it was",
		GameSettings.music == GameSettings.STEPS and GameSettings.effects == GameSettings.STEPS - 2, "%d %d" % [
			GameSettings.music, GameSettings.effects])

	# Full screen.
	await _key(KEY_DOWN)
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	var on: bool = GameSettings.fullscreen and _saved("display", "fullscreen") == true
	await _key(KEY_ENTER)
	_check("Full screen: Enter turns it on, into the settings file, and Enter again off", pause.marked()
		== PauseMenu.FULL_SCREEN and on and not GameSettings.fullscreen and _saved("display", "fullscreen") == false,
		"marked %d, on %s, then %s" % [pause.marked(), on, GameSettings.fullscreen])

	# Quit to title asks once more.
	await _key(KEY_UP)
	await _key(KEY_UP)
	await _key(KEY_UP)
	await _key(KEY_UP)
	await _key(KEY_ENTER)
	var asks: bool = pause.marked() == PauseMenu.QUIT and pause.confirming and PauseMenu.CONFIRM in pause.words()
	fit = _fit_report()
	await _key(KEY_UP)
	await _key(KEY_DOWN)
	_check("Up from Resume wraps to Quit to title; Enter asks once more (\"%s\"), still paused; off it and back, it asks again"
		% PauseMenu.CONFIRM, asks and fit[1].is_empty() and paused and not pause.confirming
		and PauseMenu.ITEMS[PauseMenu.QUIT] in pause.words(), "asks %s, %s, now %s" % [asks, fit[1], pause.confirming])
	_check("every line on PAUSED is 5 words at most (the most %d), and fits on the ruled lines" % fit[0],
		fit[0] <= 5 and fit[1].is_empty(), fit)

	# Controls.
	await _key(KEY_UP)
	await _key(KEY_ENTER)
	var words := pause.words()
	_check("Controls: Enter turns to CONTROLS, Back marked", pause.page == "keys" and words[0] == PauseMenu.KEYS_TITLE
		and PauseMenu.BACK in words and pause.marked() == 0, words)
	fit = _fit_report()
	var right_starts := INF
	var left_ends := 0.0
	for piece: Dictionary in pause.layout():
		if piece.at.x >= PauseMenu.RIGHT_COLUMN:
			right_starts = minf(right_starts, piece.at.x)
		else:
			left_ends = maxf(left_ends, piece.right)
	_check("every line on it is 5 words at most (the most %d), and fits: the first column ends %.0f px before the second, the second before the ruled lines' end"
		% [fit[0], right_starts - left_ends], fit[0] <= 5 and fit[1].is_empty() and left_ends + 8.0 <= right_starts, fit)
	_check("it agrees with the game's keys (main.gd INPUTS)", _keys_agree().is_empty(), _keys_agree())
	await _key(KEY_S)
	await _key(KEY_ESCAPE)
	_check("Esc on it turns back to PAUSED, Controls marked, still paused", pause.page == "main" and pause.marked() == 4
		and paused and pause.open, "%s, marked %d, paused %s" % [pause.page, pause.marked(), paused])
	await _key(KEY_ENTER)
	await _click(pause.line_point(0))
	_check("on it, a click on Back turns back too", pause.page == "main", pause.page)

	# Esc again: carries on.
	await _key(KEY_ESCAPE)
	var carried := not paused and not pause.open
	await _settle(false)
	await _frames(20)
	_check("Esc again: the game carries on, the page away, the TO DO list back, the music as it was", carried
		and pause.up() == 0.0 and not pause.get_child(0).visible and plan.visible and _music_running(),
		"carried %s, up %.2f, TO DO %s, music %s" % [carried, pause.up(), plan.visible, _music_running()])
	var moved := (player.global_position - before).length()
	_check("the page's keys (W, S, A, D, the arrows, Space, E) didn't walk him: %.3f m from where he stood" % moved,
		moved < 0.05, moved)

	# Space on Resume.
	await _key(KEY_ESCAPE)
	await _settle(true)
	await _key(KEY_SPACE, 6)
	await _frames(30)
	var now_chitters: int = level.sound_counts.get("SFX-CHITTER", 0)
	_check("Space on Resume, held a few frames: the game carries on, and he doesn't chitter", not paused
		and now_chitters == chitters, "paused %s, chitters %d then %d" % [paused, chitters, now_chitters])

	# The mouse on Resume.
	await _key(KEY_ESCAPE)
	await _settle(true)
	await _click(pause.line_point(PauseMenu.QUIT))
	var asked_by_click := pause.confirming
	await _click(pause.line_point(0))
	_check("a click on Quit to title asks too; a click on Resume carries on", asked_by_click and not paused
		and not pause.open, "asked %s, paused %s" % [asked_by_click, paused])

	# F1's restart while paused, as its buttons call it.
	await _frames(10)
	await _key(KEY_ESCAPE)
	await _settle(true)
	var dev: Node = level.get_children().filter(func(n: Node) -> bool: return n is DevMenu).front()
	dev._restart("free")
	await _frames(10)
	var restarted := current_scene
	_check("F1's restart while paused: the level starts again at its point, the game running, the music as it was (not muffled, not 8 dB down)",
		restarted != level and restarted.get("title") == null and not paused and _music_running(),
		"new %s, paused %s, music %s" % [restarted != level, paused, _music_running()])
	level = restarted
	player = level.get("player")
	pause = level.get("_pause")
	level.get("campsite").cones_on = false
	await _frames(40)

	# Quit to title.
	await _key(KEY_ESCAPE)
	await _settle(true)
	await _key(KEY_UP)
	await _key(KEY_ENTER)
	await _key(KEY_ENTER)
	await _frames(10)
	var fresh := current_scene
	_check("Quit to title, chosen twice: the level starts again under the title, the game running, the music as it was",
		fresh != null and fresh != level and fresh.get("title") != null and not paused and _music_running(),
		"new %s, title %s, paused %s, music %s" % [fresh != level, fresh.get("title") if fresh else null,
			paused, _music_running()])
	_finish()


## Each of the game's actions (but the occupancy map's F3) has its keys on the keys' page, on its own line: every one
## of its keys named (by Godot's own name for it), the move keys as "WASD or arrows", a mouse button as "click".
## Returns what's missing.
func _keys_agree() -> Array:
	var names := {"move_forward": "Move", "move_back": "Move", "move_left": "Move", "move_right": "Move", "run": "Run",
		"sneak": "Sneak", "grab": "Grab", "chitter": "Chitter", "jump": "Jump"}
	var keys := {}
	for row: Array in PauseMenu.KEYS_LEFT + PauseMenu.KEYS_RIGHT:
		keys[row[0]] = row[1].split(" ", false)
	var missing: Array = []
	for action: String in Main.INPUTS:
		if action == "ai_debug":
			continue
		if not names.has(action) or not keys.has(names[action]):
			missing.append("%s has no line" % action)
			continue
		var said: Array = keys[names[action]]
		for ev: InputEvent in InputMap.action_get_events(action):
			var name := "click" if ev is InputEventMouseButton else OS.get_keycode_string(ev.physical_keycode)
			if names[action] == "Move":
				name = "arrows" if name in ["Up", "Down", "Left", "Right"] else name
				if name != "arrows" and not name in "WASD":
					missing.append("%s: %s" % [action, name])
				continue
			if not name in said:
				missing.append("%s: %s" % [action, name])
	for extra: Array in [["TO DO list", "Tab"], ["Mute music", "M"], ["Mute effects", "N"], ["Zoom", "wheel"]]:
		if not keys.has(extra[0]) or not extra[1] in keys[extra[0]]:
			missing.append("%s: %s" % extra)
	return missing


func _finish() -> void:
	_remove_settings()
	GameSettings.path_override = ""
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)


func _remove_settings() -> void:
	for p in [SETTINGS, SETTINGS + ".tmp", SETTINGS + ".bad"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

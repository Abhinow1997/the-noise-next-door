extends SceneTree
## Assignment 10's front door (CHANGE-BRIEF.md): start, play, pause and quit by the keyboard alone, with the keyboard's
## focus set as each menu opens, and the menus' accessible names (their words are drawn in code, which carries none).
## The real game from launch, the title over Level 1, keys only through Input.parse_input_event(), no mouse event:
##   - the title: the focus its menu's, its name "Main menu: New Game"; Down and Up move it, the name with them;
##   - Enter on New Game: the title goes and the game's on;
##   - Esc: the pause page, the focus its own, "Paused: Resume"; Down, "Paused: Music"; Esc again, the game carries on,
##     the focus given back;
##   - Quit to title by keys (Esc, Up, Enter, Enter): the title again, its menu focused;
##   - Up to Quit and Enter: the game quits. Its results print first; a Quit that didn't quit would hang to the timeout.
##   bash scripts/run-test.sh test_front_door.gd 60

var level: Node
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("The front door, by the keyboard alone: %d physics ticks a second" % Engine.physics_ticks_per_second)
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	_run.call_deferred()


func _run() -> void:
	await _frames(40)
	var title = level.get("title")
	var menu: Control = title.menu if title else null
	_check("as the game starts, the title's menu has the keyboard's focus, named \"Main menu: New Game\"",
		menu != null and root.gui_get_focus_owner() == menu and menu.accessibility_name == "Main menu: New Game",
		"focus %s, name \"%s\"" % [root.gui_get_focus_owner(), menu.accessibility_name if menu else "-"])
	await _key(KEY_DOWN)
	var down: String = menu.accessibility_name
	await _key(KEY_UP)
	_check("Down and Up move the menu's mark, its accessible name with it", down == "Main menu: Settings"
		and menu.accessibility_name == "Main menu: New Game", "\"%s\", then \"%s\"" % [down, menu.accessibility_name])

	await _key(KEY_ENTER)
	await _frames(300)
	_check("Enter on New Game: the title's gone and the game's on, past the camera's glide to his hollow", level.get("title") == null and not paused,
		"title %s, paused %s" % [level.get("title"), paused])

	var pause: Control = level.get("_pause")
	await _key(KEY_ESCAPE)
	await _frames(20)
	var opened: bool = pause.open and paused
	var focused := root.gui_get_focus_owner() == pause
	var named: String = pause.accessibility_name
	await _key(KEY_DOWN)
	_check("Esc: the game paused, the pause page up with the keyboard's focus, named \"Paused: Resume\", then "
		+ "\"Paused: Music\" one line down", opened and focused and named == "Paused: Resume"
		and pause.accessibility_name == "Paused: Music", "open %s, focus %s, \"%s\" then \"%s\"" % [opened, focused,
		named, pause.accessibility_name])
	await _key(KEY_ESCAPE)
	await _frames(20)
	_check("Esc again: the game carries on, the page away, the focus given back", not pause.open and not paused
		and root.gui_get_focus_owner() != pause, "open %s, paused %s, focus %s" % [pause.open, paused,
		root.gui_get_focus_owner()])

	await _key(KEY_ESCAPE)
	await _frames(20)
	await _key(KEY_UP)
	await _key(KEY_ENTER)
	await _key(KEY_ENTER)
	await _frames(60)
	level = current_scene
	title = level.get("title") if level else null
	menu = title.menu if title else null
	_check("Quit to title by its keys (Esc, Up, Enter, Enter): the title again, its menu focused", menu != null
		and root.gui_get_focus_owner() == menu and not paused, "title %s, focus %s, paused %s" % [title,
		root.gui_get_focus_owner(), paused])

	await _key(KEY_UP)
	_check("Up (past Continue, faint with no save) to Quit, named \"Main menu: Quit\"", menu.accessibility_name == "Main menu: Quit",
		menu.accessibility_name)
	print("RESULT: %s (%d checks); then Enter on Quit, which quits the game (a hang here is a Quit that didn't)"
		% ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	if _failed > 0:
		quit(1)
		return
	await _key(KEY_ENTER)


func _key(key: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = key
		ev.physical_keycode = key
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await _frames(3)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _check(name: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if ok:
		print("PASS  %s" % name)
	else:
		_failed += 1
		print("FAIL  %s  (got %s)" % [name, got])

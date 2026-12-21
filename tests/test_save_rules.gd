extends SceneTree
## Assignment 10's save rules (CHANGE-BRIEF.md section 3), for the save (game_save.gd) and the settings
## (game_settings.gd), through their shared rules (safe_config.gd). Each file's five cases on a file this test makes in
## a folder of its own, user://save_rules_test (run-test.sh points user:// at its scratch folder): round trip, missing,
## corrupt, newer-version and unwritable (a path in a folder that doesn't exist); and for each, that the version is read
## first, so a newer file with nonsense in it is "newer", not "corrupt". First, the primary rule: a headless run with no
## path set reads and writes nothing.
##   bash scripts/run-test.sh test_save_rules.gd 60

const GameSave := preload("res://scripts/game_save.gd")
const GameSettings := preload("res://scripts/game_settings.gd")

const DIR := "user://save_rules_test"
const SAVE := DIR + "/save.cfg"
const SETTINGS := DIR + "/settings.cfg"
const NOWHERE := DIR + "/no_such_folder/save.cfg"

var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("The save rules: the save and the settings, on files of this test's own (%s)" % OS.get_user_data_dir())
	DirAccess.make_dir_recursive_absolute(DIR)
	_clear()
	_headless()
	_save()
	_settings()
	_clear()
	DirAccess.remove_absolute(DIR)
	GameSave.path_override = ""
	GameSettings.path_override = ""
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)


func _headless() -> void:
	GameSave.path_override = ""
	GameSettings.path_override = ""
	var had := [FileAccess.file_exists(GameSave.PATH), FileAccess.file_exists(GameSettings.PATH),
		FileAccess.file_exists("user://save_headless.cfg")]
	var saved := GameSave.reached(2)
	GameSettings.music = 4
	var set_saved := GameSettings.save_settings()
	_check("a headless run with no path set: no path, nothing written (the save reaching Level 2, a setting changed), "
		+ "and the save reads as none", GameSave.path() == "" and GameSettings.path() == "" and saved == OK
		and set_saved == OK and [FileAccess.file_exists(GameSave.PATH), FileAccess.file_exists(GameSettings.PATH),
		FileAccess.file_exists("user://save_headless.cfg")] == had and GameSave.level() == 1,
		"paths \"%s\" \"%s\", files %s (before %s), level %d" % [GameSave.path(), GameSettings.path(),
		[FileAccess.file_exists(GameSave.PATH), FileAccess.file_exists(GameSettings.PATH)], had, GameSave.level()])
	GameSettings.music = GameSettings.STEPS


# --- The save ----------------------------------------------------------------------

func _save() -> void:
	GameSave.path_override = SAVE

	_reset()
	var err := GameSave.reached(2)
	var cfg := ConfigFile.new()
	cfg.load(SAVE)
	_check("the save, round trip: Level 2 reached, written whole, [meta] version 1 and [game] level 2, read back as 2, "
		+ "no temp file left", err == OK and GameSave.level() == 2 and cfg.get_value("meta", "version") == 1
		and cfg.get_value("game", "level") == 2 and not FileAccess.file_exists(SAVE + ".tmp") and GameSave.warning == "",
		"err %d, level %d, version %s, tmp %s" % [err, GameSave.level(), cfg.get_value("meta", "version"),
		FileAccess.file_exists(SAVE + ".tmp")])
	GameSave.reached(1)
	_check("the save: reaching Level 1 again leaves it at Level 2", GameSave.level() == 2, GameSave.level())

	_reset()
	_check("the save, missing: Level 1, no warning (a first run)", GameSave.level() == 1 and GameSave.warning == "",
		"level %d, warning \"%s\"" % [GameSave.level(), GameSave.warning])

	_reset("[meta]\nversion=1\n[game]\nlevel=7\n")
	var before := _bytes(SAVE)
	var level := GameSave.level()
	_check("the save, corrupt (a level that isn't one): Level 1, warned \"%s\", the file untouched as it's read"
		% GameSave.CORRUPT, level == 1 and GameSave.warning == GameSave.CORRUPT and _bytes(SAVE) == before,
		"level %d, warning \"%s\"" % [level, GameSave.warning])
	err = GameSave.reached(2)
	_check("the save, corrupt: at the next save it's renamed save.cfg.bad, as it was, and the new save's good",
		err == OK and _bytes(SAVE + ".bad") == before and GameSave.level() == 2,
		"err %d, .bad kept %s, level %d" % [err, _bytes(SAVE + ".bad") == before, GameSave.level()])
	for bad: String in ["this isn't [a config file", "[meta]\nversion=\"one\"\n[game]\nlevel=2\n",
			"[meta]\nversion=-1\n[game]\nlevel=2\n", "[game]\nlevel=\"two\"\n", "[meta]\nversion=1\n"]:
		_reset(bad)
		level = GameSave.level()
		_check("the save, corrupt %s: Level 1, warned" % JSON.stringify(bad.left(28)),
			level == 1 and GameSave.warning == GameSave.CORRUPT, "level %d, warning \"%s\"" % [level, GameSave.warning])

	_reset("[game]\nlevel=2\n")
	_check("the save, version 0 (no [meta], as written 16 to 20 Dec 2026, its level good): read as Level 2, no warning",
		GameSave.level() == 2 and GameSave.warning == "", "level %d, warning \"%s\"" % [GameSave.level(), GameSave.warning])

	_reset("[meta]\nversion=2\n[game]\nlevel=2\n")
	before = _bytes(SAVE)
	level = GameSave.level()
	err = GameSave.reached(2)
	_check("the save, newer (version 2): Level 1, warned \"%s\", and reaching Level 2 writes nothing over it"
		% GameSave.NEWER, level == 1 and GameSave.warning == GameSave.NEWER and err == ERR_ALREADY_EXISTS
		and _bytes(SAVE) == before and not FileAccess.file_exists(SAVE + ".bad"),
		"level %d, warning \"%s\", err %d, untouched %s" % [level, GameSave.warning, err, _bytes(SAVE) == before])

	_reset("[meta]\nversion=9\n[game]\nlevel=\"nonsense\"\n")
	before = _bytes(SAVE)
	level = GameSave.level()
	GameSave.reached(2)
	_check("the save, the version read first: version 9 with nonsense in it is newer, not corrupt, and never written over",
		level == 1 and GameSave.warning == GameSave.NEWER and _bytes(SAVE) == before,
		"warning \"%s\", untouched %s" % [GameSave.warning, _bytes(SAVE) == before])

	_reset()
	GameSave.path_override = NOWHERE
	err = GameSave.reached(2)
	_check("the save, unwritable (a folder that doesn't exist): warned \"%s\", nothing left behind, and the game plays "
		% GameSave.UNWRITABLE + "on (Level 1)", err != OK and GameSave.warning == GameSave.UNWRITABLE
		and not FileAccess.file_exists(NOWHERE) and not FileAccess.file_exists(NOWHERE + ".tmp") and GameSave.level() == 1,
		"err %d, warning \"%s\"" % [err, GameSave.warning])
	GameSave.path_override = SAVE


# --- The settings ------------------------------------------------------------------

func _settings() -> void:
	GameSettings.path_override = SETTINGS

	_reset_settings()
	GameSettings.music = 3
	GameSettings.effects = 7
	GameSettings.fullscreen = true
	var err := GameSettings.save_settings()
	_defaults()
	GameSettings.load_settings()
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	_check("the settings, round trip: music 3, effects 7, full screen, written with [meta] version 1, read back the same,"
		+ " no temp file left", err == OK and [GameSettings.music, GameSettings.effects, GameSettings.fullscreen]
		== [3, 7, true] and cfg.get_value("meta", "version") == 1 and not FileAccess.file_exists(SETTINGS + ".tmp")
		and GameSettings.warning == "", "err %d, %s" % [err, [GameSettings.music, GameSettings.effects,
		GameSettings.fullscreen]])

	_reset_settings()
	GameSettings.load_settings()
	_check("the settings, missing: the defaults (full volumes, windowed), no warning",
		[GameSettings.music, GameSettings.effects, GameSettings.fullscreen] == [10, 10, false]
		and GameSettings.warning == "", "%s, warning \"%s\"" % [[GameSettings.music, GameSettings.effects,
		GameSettings.fullscreen], GameSettings.warning])

	_reset_settings("[meta]\nversion=1\n[audio]\nmusic=3\neffects=99\n[display]\nfullscreen=false\n")
	var before := _bytes(SETTINGS)
	GameSettings.music = 5
	GameSettings.load_settings()
	_check("the settings, corrupt (effects 99, music 3): the whole file checked first, so nothing of it is used: the "
		+ "defaults, warned \"%s\", the file untouched" % GameSettings.CORRUPT, [GameSettings.music,
		GameSettings.effects, GameSettings.fullscreen] == [10, 10, false] and GameSettings.warning
		== GameSettings.CORRUPT and _bytes(SETTINGS) == before, "%s, warning \"%s\"" % [[GameSettings.music,
		GameSettings.effects, GameSettings.fullscreen], GameSettings.warning])
	GameSettings.music = 6
	err = GameSettings.save_settings()
	GameSettings.load_settings()
	_check("the settings, corrupt: at the next save it's renamed settings.cfg.bad, as it was, and the new file's good",
		err == OK and _bytes(SETTINGS + ".bad") == before and GameSettings.music == 6, "err %d, .bad kept %s, music %d"
		% [err, _bytes(SETTINGS + ".bad") == before, GameSettings.music])
	for bad: String in ["[audio\nmusic=", "[meta]\nversion=1\n[audio]\nmusic=\"loud\"\neffects=10\n[display]\n"
			+ "fullscreen=false\n", "[meta]\nversion=1\n[audio]\nmusic=10\neffects=10\n[display]\nfullscreen=1\n"]:
		_reset_settings(bad)
		GameSettings.load_settings()
		_check("the settings, corrupt %s: the defaults, warned" % JSON.stringify(bad.left(28)),
			GameSettings.music == 10 and GameSettings.warning == GameSettings.CORRUPT, "music %d, warning \"%s\""
			% [GameSettings.music, GameSettings.warning])

	_reset_settings("[audio]\nmusic=4\neffects=6\n[display]\nfullscreen=false\n")
	GameSettings.load_settings()
	_check("the settings, version 0 (no [meta], as written since the title's Settings page, all good): read as they are",
		[GameSettings.music, GameSettings.effects] == [4, 6] and GameSettings.warning == "", "%d %d, warning \"%s\""
		% [GameSettings.music, GameSettings.effects, GameSettings.warning])

	_reset_settings("[meta]\nversion=2\n[audio]\nmusic=2\neffects=2\n[display]\nfullscreen=true\n")
	before = _bytes(SETTINGS)
	GameSettings.load_settings()
	var loaded := [GameSettings.music, GameSettings.effects, GameSettings.fullscreen]
	GameSettings.music = 8
	err = GameSettings.save_settings()
	_check("the settings, newer (version 2): the defaults, warned \"%s\"; a change still works for this run, and "
		% GameSettings.NEWER + "nothing's written over the file", loaded == [10, 10, false] and GameSettings.warning
		== GameSettings.NEWER and err == ERR_ALREADY_EXISTS and GameSettings.music == 8 and _bytes(SETTINGS) == before,
		"loaded %s, err %d, music %d, untouched %s" % [loaded, err, GameSettings.music, _bytes(SETTINGS) == before])

	_reset_settings("[meta]\nversion=5\n[audio]\nmusic=\"loud\"\n")
	before = _bytes(SETTINGS)
	GameSettings.load_settings()
	GameSettings.save_settings()
	_check("the settings, the version read first: version 5 with nonsense in it is newer, not corrupt, never written over",
		GameSettings.warning == GameSettings.NEWER and _bytes(SETTINGS) == before, "warning \"%s\", untouched %s"
		% [GameSettings.warning, _bytes(SETTINGS) == before])

	_reset_settings()
	GameSettings.path_override = NOWHERE
	GameSettings.effects = 2
	err = GameSettings.save_settings()
	var first := GameSettings.warning
	GameSettings.warning = ""
	GameSettings.save_settings()
	_check("the settings, unwritable (a folder that doesn't exist): warned \"%s\" once a run, nothing left behind, and "
		% GameSettings.UNWRITABLE + "the change stays for this run", err != OK and first == GameSettings.UNWRITABLE
		and GameSettings.warning == "" and GameSettings.effects == 2 and not FileAccess.file_exists(NOWHERE + ".tmp"),
		"err %d, first \"%s\", again \"%s\", effects %d" % [err, first, GameSettings.warning, GameSettings.effects])
	GameSettings.path_override = SETTINGS
	_defaults()


# --- Helpers -----------------------------------------------------------------------

## The save's file as `text` (none if ""), its warning cleared.
func _reset(text := "") -> void:
	_clear_file(SAVE)
	if text != "":
		_write(SAVE, text)
	GameSave.warning = ""


func _reset_settings(text := "") -> void:
	_clear_file(SETTINGS)
	if text != "":
		_write(SETTINGS, text)
	GameSettings.warning = ""
	GameSettings._warned = {}
	_defaults()


func _defaults() -> void:
	GameSettings.music = GameSettings.STEPS
	GameSettings.effects = GameSettings.STEPS
	GameSettings.fullscreen = false


func _clear() -> void:
	_clear_file(SAVE)
	_clear_file(SETTINGS)


func _clear_file(path: String) -> void:
	for p in [path, path + ".tmp", path + ".bad"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _bytes(path: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else PackedByteArray()


func _check(name: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if ok:
		print("PASS  %s" % name)
	else:
		_failed += 1
		print("FAIL  %s  (got %s)" % [name, got])

extends RefCounted
## The save rules (CHANGE-BRIEF.md, Assignment 10's brief, section 3), written once for the game's two files, the save
## (game_save.gd) and the settings (game_settings.gd), so they can't drift apart (Assignment 10, 20 Dec 2026):
##   - Read into a ConfigFile of its own, the version first: nothing live changes here. The caller checks the whole
##     file before it uses any of it.
##   - A file from a newer version is never written over, whatever else happens.
##   - A corrupt file is renamed <path>.bad at the next write, so nothing's lost.
##   - Written whole to <path>.tmp, then renamed over <path>. If either step fails, the old file is as it was, the temp
##     file is gone, and the caller warns and plays on.
## Plain static functions with no nodes, so a test can drive them on files of its own (tests/test_save_rules.gd).

enum State { MISSING, READ, CORRUPT, NEWER }


## Reads `path`, for a reader that knows versions 0 to `known`. Returns {"state": State, "cfg": ConfigFile,
## "version": int}:
##   - MISSING: no path (a headless run with none set) or no file;
##   - CORRUPT: it won't parse, or its [meta] version isn't a whole number from 0 up;
##   - NEWER: its version is past `known` (its other contents aren't looked at);
##   - READ: its ConfigFile and version (0 for a file with no [meta] version, as written before the rules) for the
##     caller to check.
static func read(path: String, known: int) -> Dictionary:
	if path == "" or not FileAccess.file_exists(path):
		return {"state": State.MISSING}
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return {"state": State.CORRUPT}
	if not cfg.has_section_key("meta", "version"):
		return {"state": State.READ, "cfg": cfg, "version": 0}
	var version: Variant = cfg.get_value("meta", "version")
	if typeof(version) != TYPE_INT or int(version) < 0:
		return {"state": State.CORRUPT}
	if int(version) > known:
		return {"state": State.NEWER, "version": int(version)}
	return {"state": State.READ, "cfg": cfg, "version": int(version)}


## Writes `cfg` to `path`, for a writer of version `known`. `corrupt`: the caller's last read found the file there
## corrupt (its contents wrong, which only the caller can judge). Returns OK, or:
##   - ERR_UNCONFIGURED with no path (a headless run with none set): nothing's written;
##   - ERR_ALREADY_EXISTS when the file there is from a newer version: it's left as it is;
##   - the error of the step that failed (the .bad rename, the temp file, the rename over), the old file as it was.
## A corrupt file there (as `corrupt` says, or one that won't parse) is renamed <path>.bad first (an older .bad goes).
static func write(path: String, cfg: ConfigFile, known: int, corrupt := false) -> Error:
	if path == "":
		return ERR_UNCONFIGURED
	var was: int = read(path, known).state
	if was == State.NEWER:
		return ERR_ALREADY_EXISTS
	var tmp := path + ".tmp"
	var err := cfg.save(tmp)
	if err != OK:
		_remove(tmp)
		return err
	if was == State.CORRUPT or (corrupt and was == State.READ):
		var bad := path + ".bad"
		_remove(bad)
		err = DirAccess.rename_absolute(path, bad)
		if err != OK:
			_remove(tmp)
			return err
	err = DirAccess.rename_absolute(tmp, path)
	if err != OK:
		_remove(tmp)
	return err


static func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

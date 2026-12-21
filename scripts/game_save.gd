extends RefCounted
## The game's one save (CHANGE-BRIEF.md, revised 16 Dec 2026: "Level 2, the city, from where the roll leaves him"):
## the level he's reached, and nothing else. One save, with no slots and no saving partway through a level, as the GDD
## has it: "The game has save states. The player can't select a stage".
##   - Written as Level 1's card shows (camp_finale.gd `_end_card()`): `reached(2)`.
##   - Read by the title (title_screen.gd): with Level 2 reached, Continue can be picked, and opens it.
##   - Till Level 3 is built, nothing writes past Level 2.
## Since 20 Dec 2026, Assignment 10's save rules (CHANGE-BRIEF.md section 3, through safe_config.gd):
##   - The file: user://save.cfg, a ConfigFile, [meta] version=1 and [game] level. A file with no version but a good
##     level is version 0, the save as written from 16 to 20 Dec 2026.
##   - Read whole before anything uses it: the version first; a newer file means no save, never written over; a corrupt
##     one means no save, renamed save.cfg.bad at the next save. Each warns (`warning`, shown under the title's menu).
##   - Written to save.cfg.tmp, then renamed over it. Unwritable, it warns and the game plays on.
##   - The path is injectable (`path_override`): a headless run (every test) with none set reads and writes nothing.

const SafeConfig := preload("res://scripts/safe_config.gd")

const PATH := "user://save.cfg"
const VERSION := 1
## The last level there is.
const LAST := 2
const CORRUPT := "Save couldn't be read."
const NEWER := "Save from a newer version."
const UNWRITABLE := "Couldn't save your progress."

## A test sets this to a file of its own (and back to "" after): the file every read and write uses.
static var path_override := ""
## The last problem with the save, as the player's told it (under the title's menu), or "".
static var warning := ""


## The file this run reads and writes: the test's own, or user://save.cfg; none in a headless run with none set.
static func path() -> String:
	if path_override != "":
		return path_override
	return "" if DisplayServer.get_name() == "headless" else PATH


## Reads the save, the whole file checked first: {"state": SafeConfig.State, "level": int}. A missing, corrupt or
## newer save is level 1; corrupt and newer warn.
static func read() -> Dictionary:
	var r := SafeConfig.read(path(), VERSION)
	if r.state == SafeConfig.State.MISSING:
		return {"state": r.state, "level": 1}
	if r.state == SafeConfig.State.NEWER:
		_warn(NEWER)
		return {"state": r.state, "level": 1}
	if r.state == SafeConfig.State.READ:
		var cfg: ConfigFile = r.cfg
		var level: Variant = cfg.get_value("game", "level") if cfg.has_section_key("game", "level") else null
		if typeof(level) == TYPE_INT and int(level) >= 1 and int(level) <= LAST:
			return {"state": r.state, "level": int(level)}
	_warn(CORRUPT)
	return {"state": SafeConfig.State.CORRUPT, "level": 1}


## The level he's reached: 1 with no save, or a save that can't be used.
static func level() -> int:
	return read().level


## He's reached level `n`: saved, unless he'd reached it already. A newer save is never written over: it warns again.
## Returns OK, or why nothing was saved.
static func reached(n: int) -> Error:
	n = clampi(n, 1, LAST)
	var r := read()
	if r.state == SafeConfig.State.NEWER:
		return ERR_ALREADY_EXISTS
	if r.state == SafeConfig.State.READ and n <= r.level:
		return OK
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "version", VERSION)
	cfg.set_value("game", "level", n)
	var err := SafeConfig.write(path(), cfg, VERSION, r.state == SafeConfig.State.CORRUPT)
	if err == ERR_UNCONFIGURED:
		return OK
	if err != OK:
		_warn(UNWRITABLE)
	return err


static func _warn(text: String) -> void:
	if warning != text:
		push_warning("%s (%s)" % [text, path()])
	warning = text

extends RefCounted
## The game's one save (CHANGE-BRIEF.md, revised 16 Dec 2026: "Level 2, the city, from where the roll leaves him"):
## the level he's reached, and nothing else. One save, with no slots and no saving partway through a level, as the GDD
## has it: "The game has save states. The player can't select a stage".
##   - Written as Level 1's card shows (camp_finale.gd `_end_card()`): `reached(2)`.
##   - Read by the title (title_screen.gd): with Level 2 reached, Continue can be picked, and opens it.
##   - Till Level 3 is built, nothing writes past Level 2.
## A headless run (every test, scripts/run-test.sh) keeps its own file, HEADLESS_PATH, so a test that plays Level 1 to
## its card never gives the player a Continue; a test that reads the title sets aside whichever file its run uses
## (`set_aside()`, `put_back()`). Kept in a ConfigFile, as game_settings.gd keeps the settings.

const PATH := "user://save.cfg"
const HEADLESS_PATH := "user://save_headless.cfg"
## The last level there is.
const LAST := 2


## The file this run reads and writes.
static func path() -> String:
	return HEADLESS_PATH if DisplayServer.get_name() == "headless" else PATH


## The level he's reached: 1 with no save.
static func level() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(path()) != OK:
		return 1
	return clampi(int(cfg.get_value("game", "level", 1)), 1, LAST)


## He's reached level `n`: saved, unless he'd reached it already.
static func reached(n: int) -> void:
	n = clampi(n, 1, LAST)
	if n <= level():
		return
	var cfg := ConfigFile.new()
	cfg.set_value("game", "level", n)
	cfg.save(path())


## For a test that reads the title: this run's save moved out of the way till `put_back()`, so it starts with none. A
## save already set aside (a run stopped before it put one back) stays as it is, and what's there now goes.
static func set_aside() -> void:
	var aside := path() + ".aside"
	if FileAccess.file_exists(aside):
		DirAccess.remove_absolute(path())
	elif FileAccess.file_exists(path()):
		DirAccess.rename_absolute(path(), aside)


## The save set aside put back as it was, and any written meanwhile gone.
static func put_back() -> void:
	var aside := path() + ".aside"
	DirAccess.remove_absolute(path())
	if FileAccess.file_exists(aside):
		DirAccess.rename_absolute(aside, path())

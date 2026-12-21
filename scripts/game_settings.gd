extends RefCounted
## The player's settings from the title screen's Settings page and the pause page: how loud the music and the
## effects are (0..STEPS) and full screen. Kept in user://settings.cfg between runs.
## The volumes are each an amplifier at the end of its bus, so they stack with the
## level's own pause dip and its M and N mutes (main.gd) without touching them.
## Since 20 Dec 2026, under the save's rules (CHANGE-BRIEF.md, Assignment 10's brief, section 3, through
## safe_config.gd):
##   - The file: [meta] version=1, [audio] music and effects (whole numbers 0 to 10), [display] fullscreen (true or
##     false). A file with no version but those three good is version 0, as written since the title's Settings page.
##   - Read whole and checked before anything's applied: missing, the defaults with no warning; corrupt, the defaults
##     and a warning, renamed settings.cfg.bad at the next save; newer, the defaults, never written over. Out-of-range
##     values are corrupt: they're no longer clamped quietly.
##   - Written to settings.cfg.tmp, then renamed over it, as each setting changes. A change that can't be saved (a
##     newer file, or unwritable) stays for this run, and warns once a run.
##   - The path is injectable (`path_override`): a headless run (every test) with none set reads and writes nothing.

const SafeConfig := preload("res://scripts/safe_config.gd")

const PATH := "user://settings.cfg"
const VERSION := 1
const STEPS := 10
const CORRUPT := "Settings couldn't be read."
const NEWER := "Settings from a newer version."
const UNWRITABLE := "Couldn't save your settings."

static var music := STEPS
static var effects := STEPS
static var fullscreen := false
## A test sets this to a file of its own (and back to "" after).
static var path_override := ""
## The last problem with the settings, as the player's told it (the title, the pause page), or "".
static var warning := ""
static var _warned := {}


## The file this run reads and writes: the test's own, or user://settings.cfg; none in a headless run with none set.
static func path() -> String:
	if path_override != "":
		return path_override
	return "" if DisplayServer.get_name() == "headless" else PATH


## Reads the settings file, the whole of it checked, and changes nothing: {"state": SafeConfig.State, "values":
## [music, effects, fullscreen]} (values only when READ; a READ file with anything wrong in it is CORRUPT).
static func read() -> Dictionary:
	var r := SafeConfig.read(path(), VERSION)
	if r.state != SafeConfig.State.READ:
		return {"state": r.state}
	var cfg: ConfigFile = r.cfg
	var values := []
	for key: Array in [["audio", "music"], ["audio", "effects"], ["display", "fullscreen"]]:
		values.append(cfg.get_value(key[0], key[1]) if cfg.has_section_key(key[0], key[1]) else null)
	if _step(values[0]) and _step(values[1]) and typeof(values[2]) == TYPE_BOOL:
		return {"state": r.state, "values": values}
	return {"state": SafeConfig.State.CORRUPT}


## Reads the settings, the whole file checked before any is used. Missing (or no path), what's set stays; corrupt or
## newer, the defaults and a warning.
static func load_settings() -> void:
	var r := read()
	if r.state == SafeConfig.State.MISSING:
		return
	if r.state == SafeConfig.State.READ:
		music = int(r.values[0])
		effects = int(r.values[1])
		fullscreen = r.values[2]
		return
	_defaults()
	_warn(NEWER if r.state == SafeConfig.State.NEWER else CORRUPT)


## Writes the settings as they are now. Returns OK, or why they weren't saved (the change stays for this run).
static func save_settings() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "version", VERSION)
	cfg.set_value("audio", "music", music)
	cfg.set_value("audio", "effects", effects)
	cfg.set_value("display", "fullscreen", fullscreen)
	if path() == "":
		return OK
	var err := SafeConfig.write(path(), cfg, VERSION, read().state == SafeConfig.State.CORRUPT)
	if err == ERR_UNCONFIGURED:
		return OK
	if err == ERR_ALREADY_EXISTS:
		_warn(NEWER, true)
	elif err != OK:
		_warn(UNWRITABLE, true)
	return err


## Sets the buses' volumes and the window to the settings. The buses must exist.
static func apply() -> void:
	_set_volume("Music", music)
	_set_volume("SFX", effects)
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)


static func _step(v: Variant) -> bool:
	return typeof(v) == TYPE_INT and int(v) >= 0 and int(v) <= STEPS


static func _defaults() -> void:
	music = STEPS
	effects = STEPS
	fullscreen = false


## `once`: a warning that comes with each change warns once a run.
static func _warn(text: String, once := false) -> void:
	if once and _warned.has(text):
		return
	_warned[text] = true
	if warning != text:
		push_warning("%s (%s)" % [text, path()])
	warning = text


static func _set_volume(bus_name: String, step: int) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus == -1:
		return
	var amp: AudioEffectAmplify
	for i in AudioServer.get_bus_effect_count(bus):
		if AudioServer.get_bus_effect(bus, i) is AudioEffectAmplify:
			amp = AudioServer.get_bus_effect(bus, i)
	if amp == null:
		amp = AudioEffectAmplify.new()
		AudioServer.add_bus_effect(bus, amp)
	amp.volume_db = linear_to_db(float(step) / STEPS) if step > 0 else -80.0

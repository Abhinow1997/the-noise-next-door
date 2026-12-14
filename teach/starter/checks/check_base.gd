extends SceneTree
## What the three checks share. Each check (exercise_1.gd, exercise_2.gd, exercise_3.gd) loads the greybox
## (main.tscn), runs on the physics tick, and prints PASS or FAIL for each thing it checks. At the first FAIL it
## says what went wrong and where to look, and stops there. Run one from this project's folder, headless:
##   godot --headless --fixed-fps 60 --path . --script res://checks/exercise_1.gd
## It ends with a RESULT line, and quits with 0 if every check passed, 1 if one failed.
## Written by Claude Code on 12 Dec 2026 (CHANGE-BRIEF.md, "teach/"). MIT licence: teach/LICENSE.

const Map := preload("res://occupancy_map.gd")
## How near two amounts of chance must be to count as the same.
const TOLERANCE := 1e-6
## If a check hasn't finished after this long, in game seconds, it stops and says so: something stopped it, such
## as a SCRIPT ERROR.
const TIME_LIMIT := 120.0

## The greybox: level.gd.
var level: Node3D
var _passed := 0
var _failed := false
var _done := false


func _initialize() -> void:
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	create_timer(TIME_LIMIT, true, true).timeout.connect(_out_of_time)
	_run.call_deferred()


## The check itself: each check writes its own. It returns when it's done, or as soon as one thing has failed.
func run() -> void:
	pass


## Checks one thing. Prints PASS and `what`, or FAIL, `what` and `why`. Returns false if it failed: then the check
## stops.
func expect(ok: bool, what: String, why := "") -> bool:
	if ok:
		_passed += 1
		print("PASS  %s" % what)
		return true
	_failed = true
	print("FAIL  %s" % what)
	for line in why.split("\n"):
		print("      %s" % line)
	return false


## A map of the check's own, the size of the level's and with the same tents, so the level's own map is left alone.
func new_map() -> Map:
	var map: Map = Map.new(level.map.columns, level.map.rows, level.map.cell_size, level.map.corner)
	map.set_walls(level.map.walls)
	return map


## Cell `i` as (column, row).
func cell_name(i: int) -> String:
	return level.cell_name(i)


## An amount of chance, to four places, or in full where it's tiny. (GDScript's % has no %e.)
func amount(chance: float) -> String:
	if chance != 0.0 and absf(chance) < 0.0001:
		return "%s" % chance
	return "%.4f" % chance


func _run() -> void:
	await physics_frame
	await run()
	_done = true
	if _failed:
		print("RESULT: a check failed (%d passed before it)" % _passed)
		quit(1)
	else:
		print("RESULT: all checks passed (%d checks)" % _passed)
		quit(0)


func _out_of_time() -> void:
	if _done:
		return
	print("FAIL  the check didn't finish within %d s" % int(TIME_LIMIT))
	print("      Something stopped it part way. Look above for a SCRIPT ERROR: it names the file and line.")
	print("RESULT: a check failed (%d passed before it)" % _passed)
	quit(1)

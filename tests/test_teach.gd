extends SceneTree
## teach/ (CHANGE-BRIEF.md, "teach/", and "What Claude Code holds each check to"): its two greybox projects
## and their three exercise checks.
##   - The solution's occupancy_map.gd is the game's (scripts/occupancy_map.gd), byte for byte.
##   - The starter and the solution are the same project, but for the exercises' two files
##     (occupancy_map.gd, search.gd) and project.godot's name.
##   - teach/.gdignore keeps both out of the game's own project.
##   - Each check passes on the solution, and fails on the starter on an assertion whose message
##     teaches, never on a script error.
##   - Each typical wrong answer, made in a copy of the solution, fails its check with its message.
## Each check runs as its own headless Godot, with the command TUTORIAL.md gives.
## Run it from the project folder:
##   bash scripts/run-test.sh test_teach.gd 60 300
## It prints PASS or FAIL per check and a count, and quits with exit code 1 if any check fails.
## Written by Claude Code on 12 Dec 2026.

const TEACH := "res://teach"
## Where the copies of the solution with a wrong answer in them go, and are cleared away after.
const MUTANTS := "user://teach_mutants"
## The files the starter and solution may differ in.
const EXERCISE_FILES: Array[String] = ["occupancy_map.gd", "search.gd", "project.godot"]
## What each check's first FAIL says on the starter, and a line of its message.
const STARTER_FAILS := {
	1: ["FAIL  a noise from cell (27, 19), which the map had crossed off", "added, not multiplied"],
	2: ["FAIL  a guard sets off to search on the tick the noise is heard", "Nobody went to search"],
	3: ["FAIL  every cell a guard can see goes to 0", "clear() should set the chance of every cell"],
}
## The typical wrong answers: a name, the exercise, the file, what's replaced and with what, and lines its
## check must print.
const WRONG_ANSWERS := [
	["a noise multiplied in", 1, "occupancy_map.gd", "chance[i] += HEARD / spot.size()",
		"chance[i] *= HEARD / spot.size()", ["FAIL  a noise from cell (27, 19)", "added, not multiplied"]],
	["too long a search", 2, "search.gd", "return looked_for >= LOOK_TIME",
		"return looked_for >= LOOK_TIME * 10.0", ["It should not spend too much time in the search."]],
	["not scaled back up", 3, "occupancy_map.gd", "\t_scale(1.0 / sum)\n", "\tpass\n",
		["FAIL  the rest is scaled back up: it all adds up to 1", "the chance adds up to"]],
	["leaking past a corner", 3, "occupancy_map.gd",
		"elif _solid(to) or (step.x != 0 and step.y != 0\n\t\t\t\t\t\tand (_solid(Vector2i(to.x, row)) or _solid(Vector2i(column, to.y)))):",
		"elif _solid(to):", ["FAIL  the chance spreads round tent A, never through it", "slipped past its corner"]],
]
const SCRIPT_ERRORS: Array[String] = ["SCRIPT ERROR", "Parse Error", "ERROR:"]

var _passed := 0
var _failed := 0


func _initialize() -> void:
	var game := FileAccess.get_file_as_bytes("res://scripts/occupancy_map.gd")
	var copy := FileAccess.get_file_as_bytes(TEACH + "/solution/occupancy_map.gd")
	_check(not game.is_empty() and game == copy, "the solution's occupancy_map.gd is the game's, byte for byte",
		"%d bytes against %d" % [copy.size(), game.size()])
	_check(FileAccess.file_exists(TEACH + "/.gdignore"), "teach/.gdignore keeps teach/ out of the game's project")
	_same_but_exercises()
	for n in [1, 2, 3]:
		var solution := _run_check(TEACH + "/solution", n)
		_check(solution[0] == 0 and solution[1].contains("RESULT: all checks passed") and _clean(solution[1]),
			"exercise %d's check passes on the solution" % n, _tail(solution[1]))
		var starter := _run_check(TEACH + "/starter", n)
		var fails: Array = STARTER_FAILS[n]
		_check(starter[0] == 1 and _first_fail(starter[1]).begins_with(fails[0]) and starter[1].contains(fails[1])
			and _clean(starter[1]), "exercise %d's check fails on the starter, on its teaching message" % n,
			_tail(starter[1]))
	for wrong: Array in WRONG_ANSWERS:
		var project := _mutant(wrong[0], wrong[2], wrong[3], wrong[4])
		if project.is_empty():
			_check(false, "a copy of the solution with %s" % wrong[0], "couldn't make it")
			continue
		var run := _run_check(project, wrong[1])
		var says := true
		for line: String in wrong[5]:
			says = says and run[1].contains(line)
		_check(run[0] == 1 and says and _clean(run[1]),
			"%s: exercise %d's check fails, and says so" % [wrong[0], wrong[1]], _tail(run[1]))
	_clear_mutants()
	print("RESULT: %s (%d checks, %d failed)" % ["all checks passed" if _failed == 0 else "FAILED",
		_passed + _failed, _failed])
	quit(1 if _failed > 0 else 0)


func _check(ok: bool, what: String, detail: String = "") -> void:
	if ok:
		_passed += 1
		print("PASS %s" % what)
	else:
		_failed += 1
		print("FAIL %s%s" % [what, (":\n" + detail) if detail != "" else ""])


## The two projects hold the same files, and differ only in EXERCISE_FILES.
func _same_but_exercises() -> void:
	var starter := _files(TEACH + "/starter")
	var solution := _files(TEACH + "/solution")
	starter.sort()
	solution.sort()
	_check(starter == solution and not starter.is_empty(), "the starter and the solution hold the same files",
		"starter %s, solution %s" % [starter, solution])
	var differ: Array[String] = []
	for file in solution:
		if starter.has(file) and FileAccess.get_file_as_bytes(TEACH + "/starter/" + file) \
				!= FileAccess.get_file_as_bytes(TEACH + "/solution/" + file):
			differ.append(file)
	differ.sort()
	var expected := EXERCISE_FILES.duplicate()
	expected.sort()
	_check(differ == expected, "they differ only in occupancy_map.gd, search.gd and project.godot's name",
		"they differ in %s" % [differ])


## The project's own files, as paths from its folder: not .godot/, nor the editor's .uid files.
func _files(folder: String, under := "") -> Array[String]:
	var found: Array[String] = []
	var dir := DirAccess.open(folder + "/" + under)
	if dir == null:
		return found
	for file in dir.get_files():
		if not file.ends_with(".uid"):
			found.append(under + file)
	for sub in dir.get_directories():
		if not sub.begins_with("."):
			found.append_array(_files(folder, under + sub + "/"))
	return found


## Runs exercise `n`'s check in `project`, as TUTORIAL.md says: its exit code and all it printed.
func _run_check(project: String, n: int) -> Array:
	var output := []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--fixed-fps", "60", "--path",
		ProjectSettings.globalize_path(project), "--script", "res://checks/exercise_%d.gd" % n], output, true)
	var text := "\n".join(PackedStringArray(output))
	print("  -- exercise %d in %s (exit %d):" % [n, project, code])
	for line in text.split("\n"):
		if line.strip_edges() != "" and not line.begins_with("Godot Engine"):
			print("     " + line)
	return [code, text]


## A copy of the solution with `old` replaced by `new` in `file`, or "" if `old` isn't there once.
func _mutant(name: String, file: String, old: String, new: String) -> String:
	var project := MUTANTS + "/" + name.replace(" ", "_")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(project + "/checks"))
	for path in _files(TEACH + "/solution"):
		var text := FileAccess.get_file_as_string(TEACH + "/solution/" + path)
		if path == file:
			if text.count(old) != 1:
				return ""
			text = text.replace(old, new)
		var out := FileAccess.open(project + "/" + path, FileAccess.WRITE)
		out.store_string(text)
		out.close()
	return project


func _clear_mutants() -> void:
	_remove(ProjectSettings.globalize_path(MUTANTS))


func _remove(folder: String) -> void:
	var dir := DirAccess.open(folder)
	if dir == null:
		return
	dir.include_hidden = true
	for sub in dir.get_directories():
		_remove(folder + "/" + sub)
	for file in dir.get_files():
		DirAccess.remove_absolute(folder + "/" + file)
	DirAccess.remove_absolute(folder)


## True if nothing it printed is a script error.
func _clean(text: String) -> bool:
	for error in SCRIPT_ERRORS:
		if text.contains(error):
			return false
	return true


func _first_fail(text: String) -> String:
	for line in text.split("\n"):
		if line.begins_with("FAIL"):
			return line
	return ""


func _tail(text: String) -> String:
	var lines := text.strip_edges().split("\n")
	return "\n".join(lines.slice(maxi(lines.size() - 8, 0)))

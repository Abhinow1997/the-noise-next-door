extends "res://checks/check_base.gd"
## Exercise 2, the search (search.gd send_guard() and search_over()). The target hides in the bush and makes a
## noise with the `noise` action (Space), as a player would. Then:
## - on the tick the noise is heard, one guard sets off to search the cell it came from: of the guards who heard
##   it, the free one with the shortest walk. The others look from where they stand;
## - it comes right up to the bush, within PEEK, where it can see into it;
## - it looks about there for LOOK_TIME, no longer, and goes back to its post.
## Run it from this project's folder:
##   godot --headless --fixed-fps 60 --path . --script res://checks/exercise_2.gd
## Written by Claude Code on 12 Dec 2026 (CHANGE-BRIEF.md, "teach/"). MIT licence: teach/LICENSE.

const GuardScript := preload("res://guard.gd")
const Search := preload("res://search.gd")
## How long the guard may take to get there, in seconds, before the check gives up on it.
const WALK_LIMIT := 30.0
## How many ticks either side of LOOK_TIME its look may end: it's counted a tick at a time.
const SLACK_TICKS := 2


func run() -> void:
	level.auto_update = false
	var bush: Vector2 = level.BUSH
	var peek: float = level.PEEK
	var bush_cell: int = level.map.cell_at(bush)
	var bush_name := cell_name(bush_cell)
	level.target.place_at(bush)
	# Who should go: of the guards who'd hear a noise from the bush, the free one with the shortest walk there.
	var best: Node3D = null
	for heard: Node3D in level.guards_who_heard(bush):
		if heard.is_free() and (best == null or heard.walk_length(bush) < best.walk_length(bush) - 0.001):
			best = heard
	# Space, pressed for a tick or two: the target makes its noise on the next physics tick.
	await physics_frame
	Input.action_press("noise")
	var waited := 0
	while level.last_noise == Vector2.INF and waited < 5:
		await physics_frame
		waited += 1
	Input.action_release("noise")
	if not expect(level.last_noise != Vector2.INF, "Space (the `noise` action) makes a noise from the bush",
			"The level heard no noise: the `noise` action didn't reach target.gd. That's the greybox, not your code."):
		return
	# On the tick it was heard, one guard set off.
	var going: Array = level.guards.filter(func(each: Node3D) -> bool: return not each.is_free())
	if not expect(not going.is_empty(), "a guard sets off to search on the tick the noise is heard",
			("Nobody went to search: on the tick the noise was heard, every guard was still at its post.\n"
			+ "send_guard() should send one guard to search where the noise came from: of the guards who heard it\n"
			+ "(level.guards_who_heard()) and are free (guard.is_free()), the one with the shortest walk"
			+ " (guard.walk_length()).\nguard.search() sends it.")):
		return
	if not expect(going.size() == 1, "only one guard goes: the others look from where they stand",
			("Guards %s all set off for one noise. Send one guard to each noise, and let the others look from where"
			+ " they stand:\nthen a second noise somewhere else can draw a second guard.") % _names(going)):
		return
	var guard: Node3D = going[0]
	var searching: int = level.map.cell_at(guard.search_at) if guard.search_at != Vector2.INF else -1
	if not expect(searching == bush_cell, "it searches the cell the noise came from, %s, the bush's" % bush_name,
			("Guard %d is searching %s, but the noise came from cell %s, the bush's.\nSend the guard to search where"
			+ " the noise came from (`noise_at`), or for a hiding spot, to the spot\nitself"
			+ " (level.hiding_spot_at()).") % [guard.number, "cell " + cell_name(searching) if searching >= 0
			else "nowhere on the floor", bush_name]):
		return
	if not expect(guard == best, "it's the free guard with the shortest walk there, guard %d" % best.number,
			("Guard %d went, but guard %d has the shorter walk there (%.2f m against %.2f m).\nSend the free guard with"
			+ " the shortest walk (guard.walk_length()): a noise then draws the guard nearest it along\nthe floor,"
			+ " and the others keep their posts.") % [guard.number, best.number, best.walk_length(bush),
			guard.walk_length(bush)]):
		return
	# It walks there, and comes right up to the bush to look in.
	var walked := 0
	while guard.state == GuardScript.State.GOING and walked < WALK_LIMIT * Engine.physics_ticks_per_second:
		await physics_frame
		walked += 1
	if not expect(guard.state == GuardScript.State.LOOKING, "it gets there and looks about",
			"Guard %d set off but hasn't got there after %d s of walking." % [guard.number, int(WALK_LIMIT)]):
		return
	var near: float = guard.ground().distance_to(bush)
	if not expect(near <= peek and level.sees_cell(guard, bush_cell),
			"it comes right up to the bush, within PEEK (%.2f m), and can see into it" % peek,
			("Guard %d stopped %.2f m from the bush's middle, and looks at it from there. From further than PEEK"
			+ " (%.2f m)\nit can't see into the bush, so its search would find nothing even with the target in"
			+ " there.\nFor a noise from a hiding spot (level.hiding_spot_at()), send the guard right up to it:"
			+ "\nguard.search(hiding_spot, PEEK_STOP).") % [guard.number, near, peek]):
		return
	# It looks about for LOOK_TIME, no longer, then goes back.
	var look_ticks := roundi(Search.LOOK_TIME * Engine.physics_ticks_per_second)
	var looked := 0
	while guard.state == GuardScript.State.LOOKING:
		if looked > look_ticks + SLACK_TICKS:
			expect(false, "the search doesn't take too long",
				("It should not spend too much time in the search.\nGuard %d has looked about the bush for %.2f s, and"
				+ " is still looking. search_over() should say the search is over\nonce it's looked for LOOK_TIME"
				+ " (%.0f s), so it goes back to its post. While it looks, its post is unwatched,\nand no other noise"
				+ " can send it.") % [guard.number, float(looked) / Engine.physics_ticks_per_second,
				Search.LOOK_TIME])
			return
		await physics_frame
		looked += 1
	var seconds := float(looked) / Engine.physics_ticks_per_second
	if not expect(looked >= look_ticks - SLACK_TICKS, "it looks about for LOOK_TIME (%.0f s)" % Search.LOOK_TIME,
			("Guard %d looked about the bush for only %.2f s. search_over() should say the search is over once it's"
			+ " looked\nfor LOOK_TIME (%.0f s), not before: a look that short doesn't search the bush.") % [
			guard.number, seconds, Search.LOOK_TIME]):
		return
	expect(guard.state == GuardScript.State.RETURNING, "after %.2f s of looking, it goes back to its post" % seconds,
		"Guard %d stopped looking, but isn't going back to its post." % guard.number)


## The guards' numbers, as "2 and 3" or "1, 2 and 3".
func _names(guards: Array) -> String:
	var numbers: Array[String] = []
	for each: Node3D in guards:
		numbers.append(str(each.number))
	if numbers.size() == 1:
		return numbers[0]
	return ", ".join(numbers.slice(0, numbers.size() - 1)) + " and " + numbers[-1]

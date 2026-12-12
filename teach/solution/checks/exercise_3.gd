extends "res://checks/check_base.gd"
## Exercise 3, the spread and the look (occupancy_map.gd clear(), normalise() and spread()).
## - The wipe: a cell a guard can see goes to 0, and the rest is scaled back up, so it still adds up to 1, the
##   off-the-map share counted in. Every cell nobody can see keeps its share of what's left. With every cell that
##   held any chance wiped, all of it goes off the map, and nothing is divided by 0.
## - The spread: the chance moves one cell an update along all eight ways, and never through a tent, not even
##   diagonally between two that touch at a corner (tents B and C).
## Which cells the guards can see comes ready: the level's seen_cells().
## Run it from this project's folder:
##   godot --headless --fixed-fps 60 --path . --script res://checks/exercise_3.gd
## Written by Claude Code on 12 Dec 2026 (CHANGE-BRIEF.md, "teach/"). MIT licence: teach/LICENSE.

## Where all of the chance starts for the spread's checks: out in the open, cell (16, 18); beside tent A, cell (7, 9);
## and in the gap where tents B and C touch at a corner, cell (24, 7), with cell (23, 8) diagonally across it.
const OPEN_FROM := Vector2(8.25, 9.25)
const TENT_FROM := Vector2(3.75, 4.75)
const PINCH_FROM := Vector2(12.25, 3.75)
const PINCH_ACROSS := Vector2(11.75, 4.25)
## How many updates the chance spreads round tent A.
const ROUND_UPDATES := 12


func run() -> void:
	level.auto_update = false
	if _wipe() and _all_seen() and _spreads() and _round_tent() and _pinch():
		_whole_update()


## The wipe: a cell a guard can see goes to 0, and the rest is scaled back up to 1.
func _wipe() -> bool:
	var map := new_map()
	var seen: PackedInt32Array = level.seen_cells()
	var is_seen := _marks(map, seen)
	_even(map)
	var before := map.chance.duplicate()
	map.clear(seen)
	for i in seen:
		if map.chance[i] != 0.0:
			return expect(false, "every cell a guard can see goes to 0",
				("Guard %d can see cell %s, but after clear() it still holds %s.\nclear() should set the chance of every"
				+ " cell in `seen` to 0: a guard's looking right at it, so the target isn't there.") % [
				_who_sees(i), cell_name(i), amount(map.chance[i])])
	expect(true, "every cell a guard can see goes to 0 (%d cells)" % seen.size())
	var wiped := 0.0
	for i in seen:
		wiped += before[i]
	map.normalise()
	var total := map.total()
	if not expect(absf(total - 1.0) < TOLERANCE, "the rest is scaled back up: it all adds up to 1",
			("After clear() and normalise(), the chance adds up to %s, not 1 (every cell's chance and the"
			+ " off-the-map share, `off`).\nThe guards wiped %s of it. normalise() should scale it all back up so"
			+ " it adds up to 1 again: divide every cell's\nchance, and `off`, by what's left. Without it the"
			+ " chance shrinks away a little more every update, and soon\nevery cell looks the same.") % [
			amount(total), amount(wiped)]):
		return false
	for i in map.chance.size():
		if map.walls[i] != 0 or is_seen[i] != 0:
			continue
		var should := before[i] / (1.0 - wiped)
		if absf(map.chance[i] - should) > TOLERANCE * should:
			return expect(false, "every cell nobody can see keeps its share of what's left",
				("Cell %s, which no guard can see, holds %s after normalise(), but it should hold %s: every cell's"
				+ " chance\nis scaled up by the same amount, so the likeliest cells stay the likeliest. Divide each"
				+ " by the total that's left;\ndon't add the same amount to each, or put what was wiped off the map.")
				% [cell_name(i), amount(map.chance[i]), amount(should)])
	return expect(true, "every cell nobody can see keeps its share of what's left")


## Every cell that held any chance wiped: all of it goes off the map, with no division by 0.
func _all_seen() -> bool:
	var map := new_map()
	var seen: PackedInt32Array = level.seen_cells()
	map.place(map.centre(seen[0]))
	map.clear(seen)
	map.normalise()
	var total := map.total()
	var broken := is_nan(total) or is_nan(map.off)
	return expect(not broken and absf(total - 1.0) < TOLERANCE and absf(map.off - 1.0) < TOLERANCE,
		"with every cell that held any chance wiped, all of it goes off the map",
		("All of the chance was on cell %s, which guard %d can see. After clear() and normalise(), the chance adds"
		+ " up to %s\nand the off-the-map share `off` is %s: they should both be 1.%s\nWith every cell that held"
		+ " any chance wiped, nothing's left to scale up: the target's somewhere nobody's looked.\nPut all of it"
		+ " off the map (forget()), and divide by nothing.") % [cell_name(seen[0]), _who_sees(seen[0]),
		amount(total), amount(map.off), " The map holds NaN (not a number): normalise() divided by 0." if broken
		else ""])


## The spread, out in the open: after one update, the chance has moved to all eight neighbours, and no further.
func _spreads() -> bool:
	var map := new_map()
	map.place(OPEN_FROM)
	var from := map.cell_at(OPEN_FROM)
	map.update(PackedInt32Array())
	for i in map.chance.size():
		var steps := _steps_apart(map, from, i)
		if steps == 1 and map.chance[i] <= 0.0:
			return expect(false, "after an update, the chance has moved one cell, along all eight ways",
				("All of the chance was on cell %s. After one update, cell %s, next to it, holds none.\nspread() should"
				+ " move SPREAD (0.8) of each cell's chance on, an eighth along each of the eight ways: the four\nsides"
				+ " and the four corners. The target could have gone any way.") % [cell_name(from), cell_name(i)])
		if steps > 1 and map.chance[i] != 0.0:
			return expect(false, "after an update, the chance has moved one cell, along all eight ways",
				("All of the chance was on cell %s. After one update, cell %s, %d cells away, holds %s.\nThe chance"
				+ " should move one cell an update. Spread from the old grid into a new one: done in place,\na share"
				+ " moved into a cell moves on again in the same update.") % [cell_name(from), cell_name(i), steps,
				amount(map.chance[i])])
	var total := map.total()
	if not expect(absf(total - 1.0) < TOLERANCE, "after an update, the chance has moved one cell, along all eight ways",
			("After one update the chance adds up to %s, not 1: spread() made or lost some. Each share that moves"
			+ " is taken\nfrom the cell it leaves.") % amount(total)):
		return false
	return true


## The spread round tent A: after each update, the chance is only where the target could have walked to by then,
## round the tent and never through it, and it's reached every such cell.
func _round_tent() -> bool:
	var map := new_map()
	map.place(TENT_FROM)
	var from := map.cell_at(TENT_FROM)
	var distance := _walk_steps(map, from)
	for update in range(1, ROUND_UPDATES + 1):
		map.update(PackedInt32Array())
		for i in map.chance.size():
			var chance := map.chance[i]
			if map.walls[i] != 0:
				if chance != 0.0:
					return expect(false, "the chance spreads round tent A, never through it",
						("Cell %s, inside %s, holds %s after %d updates. The chance never goes into a solid cell: the"
						+ " target can't be there.\nA share whose way leads into a tent's cell, or the fence's, stays"
						+ " where it is.") % [cell_name(i), level.solid_at(i), amount(chance), update])
				continue
			if chance != 0.0 and distance[i] > update:
				if _steps_apart(map, from, i) > update:
					return expect(false, "the chance spreads round tent A, never through it",
						("Cell %s holds %s after %d updates, but it's %d cells from where all of the chance started,"
						+ " cell %s.\nThe chance moved more than one cell an update. Spread from the old grid into a new"
						+ " one, so a share\nmoves only once an update; and a share whose way leaves the grid goes off the"
						+ " map (`off`), not round\nto the far side.") % [cell_name(i), amount(chance), update,
						_steps_apart(map, from, i), cell_name(from)])
				return expect(false, "the chance spreads round tent A, never through it",
					("Cell %s, past tent %s, holds %s after %d updates, but the shortest way there round the tent is"
					+ " %s steps.\nThe chance got through the tent, or slipped past its corner. A share whose way leads"
					+ " into a tent's cell\nstays where it is, and so does a share on a corner way if either cell beside"
					+ " the way is a tent's.") % [cell_name(i), _nearest_tent(map, i), amount(chance), update,
					str(distance[i]) if distance[i] < INF_STEPS else "no"])
			if chance == 0.0 and distance[i] <= update:
				return expect(false, "the chance spreads round tent A, never through it",
					("Cell %s is %d steps from where all of the chance started, cell %s, but after %d updates it holds"
					+ " none.\nThe chance should reach every cell the target could have walked to: one step an update,"
					+ " along each\nof the eight ways, round the tents.") % [cell_name(i), distance[i], cell_name(from),
					update])
		var total := map.total()
		if absf(total - 1.0) >= TOLERANCE:
			return expect(false, "the chance spreads round tent A, never through it",
				"After %d updates beside tent A the chance adds up to %s, not 1." % [update, amount(total)])
	return expect(true, "the chance spreads round tent A, never through it (%d updates)" % ROUND_UPDATES)


## The spread between tents B and C, which touch at a corner: nothing squeezes diagonally between them.
func _pinch() -> bool:
	var map := new_map()
	map.place(PINCH_FROM)
	map.update(PackedInt32Array())
	var across := map.cell_at(PINCH_ACROSS)
	return expect(map.chance[across] == 0.0, "nothing squeezes diagonally between tents B and C, where they touch",
		("All of the chance was on cell %s. After one update, cell %s, diagonally across the corner where tents B and"
		+ " C\ntouch, holds %s: the chance squeezed between the two tents. A share on a corner way stays where it"
		+ " is\nif either cell beside the way is a tent's.") % [cell_name(map.cell_at(PINCH_FROM)), cell_name(across),
		amount(map.chance[across])])


## The whole update, as the level runs it: spread, wipe what the guards see, scale back up.
func _whole_update() -> void:
	var map := new_map()
	var seen: PackedInt32Array = level.seen_cells()
	_even(map)
	var began := Time.get_ticks_usec()
	map.update(seen)
	var took := Time.get_ticks_usec() - began
	var still := 0
	for i in seen:
		if map.chance[i] != 0.0:
			still += 1
	if expect(still == 0 and absf(map.total() - 1.0) < TOLERANCE,
			"a whole update leaves every cell a guard can see at 0, and it all adds up to 1",
			("After update(), %d of the cells the guards can see hold some chance, and it all adds up to %s.\n"
			+ "update() spreads, then wipes, then scales back up, in that order.") % [still, amount(map.total())]):
		print("      The whole update took %.3f ms on this %d x %d grid." % [took / 1000.0, map.columns, map.rows])


## The same chance in every open cell, and none off the map.
func _even(map: Map) -> void:
	var open := 0
	for wall in map.walls:
		if wall == 0:
			open += 1
	for i in map.chance.size():
		map.chance[i] = 1.0 / open if map.walls[i] == 0 else 0.0
	map.off = 0.0


## 1 for each cell in `cells`, 0 for the rest.
func _marks(map: Map, cells: PackedInt32Array) -> PackedByteArray:
	var marks := PackedByteArray()
	marks.resize(map.chance.size())
	for i in cells:
		marks[i] = 1
	return marks


## The first guard who can see cell `i`, by number, or 0.
func _who_sees(i: int) -> int:
	for guard: Node3D in level.guards:
		if level.sees_cell(guard, i):
			return guard.number
	return 0


## How many steps apart two cells are, along the eight ways, with nothing in the way.
func _steps_apart(map: Map, a: int, b: int) -> int:
	return maxi(absi(a % map.columns - b % map.columns), absi(floori(float(a) / map.columns)
		- floori(float(b) / map.columns)))


## More steps than any cell can be away.
const INF_STEPS := 1 << 30


## How many steps it is from cell `from` to every cell, walking along the eight ways round the tents: never into a
## tent's cell, and never along a corner way with a tent's cell beside it. INF_STEPS where it can't be walked to.
func _walk_steps(map: Map, from: int) -> PackedInt32Array:
	var steps := PackedInt32Array()
	steps.resize(map.chance.size())
	steps.fill(INF_STEPS)
	steps[from] = 0
	var queue: Array[int] = [from]
	var next := 0
	while next < queue.size():
		var i := queue[next]
		next += 1
		var at := Vector2i(i % map.columns, floori(float(i) / map.columns))
		for way: Vector2i in Map.WAYS:
			var to := at + way
			if not _open(map, to):
				continue
			if way.x != 0 and way.y != 0 and (not _open(map, Vector2i(to.x, at.y)) or not _open(map, Vector2i(at.x,
					to.y))):
				continue
			var j := to.y * map.columns + to.x
			if steps[j] > steps[i] + 1:
				steps[j] = steps[i] + 1
				queue.append(j)
	return steps


func _open(map: Map, cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < map.columns and cell.y < map.rows \
		and map.walls[cell.y * map.columns + cell.x] == 0


## The tent nearest cell `i`, by name.
func _nearest_tent(map: Map, i: int) -> String:
	var middle := map.centre(i)
	var best := ""
	var best_distance := INF
	for k in level.TENTS.size():
		var tent: Rect2 = level.TENTS[k]
		var nearest := Vector2(clampf(middle.x, tent.position.x, tent.end.x), clampf(middle.y, tent.position.y,
			tent.end.y))
		if middle.distance_to(nearest) < best_distance:
			best_distance = middle.distance_to(nearest)
			best = level.TENT_NAMES[k]
	return best

extends SceneTree
## The map alone (CHANGE-BRIEF.md, "The rules, as they'll be measured": M1, M2, M3, M5, M6 and the map's
## part of M7), on small made-up grids, step by step. No scene and no physics: the map is plain
## arithmetic (scripts/occupancy_map.gd).
##   - M1 the sum: after every update, the grid's chance and the off-the-map share sum to 1 within 1e-5,
##     with walls, the grid's edge, three noises and a view sweeping across; never negative or NaN.
##   - M2 the walls: nothing gets into a walled-off room or out of one, and nothing slips between two
##     walls that meet at a corner (a wall drawn corner to corner, cell by cell).
##   - M3 the front: from one cell, chance reaches a cell n steps away after n updates, and no sooner.
##   - M5 all cleared: all of it off the map, with no division by zero and no NaN.
##   - M6 a noise from a spot that was crossed off: HEARD on its disc all the same.
##   - A spread in parts (spread_part(), the camp's over two ticks): the same answer as one spread.
##   - Seen (M7's part on the map): all of it on his cell, or off the map if he's off the grid.
##   - What the camp asks it: cell_at() and centre() agree, a noise from a solid spot goes to the
##     nearest open cell and one from off the grid off the map, a tie goes to the lower cell number.
## It also prints how long a spread and a normalise of the camp's 74 x 74 grid take, measured and not
## checked: the budget is checked in the camp, with the cones' rays (tests/test_camp_leads.gd).
## Run it from the project folder:
##   bash scripts/run-test.sh test_occupancy_map.gd 60
## It prints PASS or FAIL per check and a count, and quits with exit code 1 if any check fails.
## Written by Claude Code on 10 Dec 2026.

const OccupancyMap := preload("res://scripts/occupancy_map.gd")
const CELL := 0.5
const SUM_WITHIN := 1e-5
## M1's grid: walls in the middle, and open to its edges.
const ROOMS := [
	"....................",
	"....................",
	"......####..........",
	"......####......#...",
	"......####......#...",
	"................#...",
	"....................",
	"..........###.......",
	"..........#.........",
	"....................",
	"....................",
	"....................",
]

var _passed := 0
var _failed := 0


func _initialize() -> void:
	_the_sum()
	_in_parts()
	_the_walls()
	_the_front()
	_all_cleared()
	_a_noise_from_a_crossed_off_spot()
	_seen()
	_the_answers()
	_the_cost()
	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _passed + _failed, _failed])
	quit(1 if _failed > 0 else 0)


func _check(ok: bool, what: String, detail: String = "") -> void:
	if ok:
		_passed += 1
		print("PASS %s" % what)
	else:
		_failed += 1
		print("FAIL %s%s" % [what, (": " + detail) if detail != "" else ""])


## A grid drawn as text, a row a line, row 0 first: "#" is a solid cell, anything else open.
func _grid(art: Array) -> OccupancyMap:
	var first: String = art[0]
	var map := OccupancyMap.new(first.length(), art.size(), CELL, Vector2.ZERO)
	var solid := PackedByteArray()
	solid.resize(map.columns * map.rows)
	for row in art.size():
		var line: String = art[row]
		for column in line.length():
			solid[row * map.columns + column] = 1 if line[column] == "#" else 0
	map.set_walls(solid)
	return map


func _open(width: int, height: int) -> OccupancyMap:
	var art := []
	for row in height:
		art.append(".".repeat(width))
	return _grid(art)


## The middle of cell (column, row).
func _at(map: OccupancyMap, column: int, row: int) -> Vector2:
	return map.centre(row * map.columns + column)


## The chance in the cells from (first_column, first_row) to (last_column, last_row), both included.
func _sum_in(map: OccupancyMap, first_column: int, first_row: int, last_column: int, last_row: int) -> float:
	var sum := 0.0
	for row in range(first_row, last_row + 1):
		for column in range(first_column, last_column + 1):
			sum += map.chance[row * map.columns + column]
	return sum


## No cell's chance and not the off-the-map share is negative or NaN.
func _sane(map: OccupancyMap) -> bool:
	if is_nan(map.off) or map.off < 0.0:
		return false
	for c in map.chance:
		if is_nan(c) or c < 0.0:
			return false
	return true


func _the_sum() -> void:
	var map := _grid(ROOMS)
	map.hear(_at(map, 2, 2))
	var worst := 0.0
	var sane := true
	for update in 120:
		if update == 30:
			map.hear(_at(map, 15, 9))
		if update == 70:
			map.hear(_at(map, 8, 6))
		# Someone looking across the grid: a band three columns wide, a column further each update.
		var seen := PackedInt32Array()
		var band := update % map.columns
		for row in map.rows:
			for column in range(band, mini(band + 3, map.columns)):
				if map.walls[row * map.columns + column] == 0:
					seen.append(row * map.columns + column)
		map.update(seen)
		worst = maxf(worst, absf(map.total() - 1.0))
		sane = sane and _sane(map)
	_check(worst <= SUM_WITHIN, "M1: after every one of 120 updates, the grid's chance and the off-the-map share sum to 1 (within 1e-5)",
		"worst %s" % worst)
	_check(sane, "M1: no cell's chance, and not the off-the-map share, is ever negative or NaN")
	var in_walls := 0.0
	for i in map.chance.size():
		if map.walls[i] != 0:
			in_walls += map.chance[i]
	_check(in_walls == 0.0, "no solid cell ever holds any chance", "%s" % in_walls)


## spread_part(), the camp's spread over two physics ticks: in any number of parts, spread()'s answer to the last
## digit, and till its last part the map as it was.
func _in_parts() -> void:
	var whole := _spread_sample()
	var halves := _spread_sample()
	var fifths := _spread_sample()
	var before := halves.chance.duplicate()
	var off_before := halves.off
	whole.spread()
	halves.spread_part(0, 2)
	var unchanged := halves.chance == before and halves.off == off_before
	halves.spread_part(1, 2)
	for part in 5:
		fifths.spread_part(part, 5)
	_check(unchanged, "a spread in parts: till its last part, the map is as it was")
	_check(halves.chance == whole.chance and halves.off == whole.off and fifths.chance == whole.chance
		and fifths.off == whole.off and whole.off > 0.0,
		"a spread in parts (2, and 5 over 12 rows) comes to spread()'s answer, to the last digit, edge share and all",
		"off %s, %s and %s" % [whole.off, halves.off, fifths.off])


## M1's grid, six spreads after two noises: chance over most of it, up to its walls and edges.
func _spread_sample() -> OccupancyMap:
	var map := _grid(ROOMS)
	map.hear(_at(map, 2, 2))
	map.hear(_at(map, 15, 9))
	for update in 6:
		map.spread()
	return map


func _the_walls() -> void:
	var room := [
		"............",
		"..########..",
		"..#......#..",
		"..#......#..",
		"..#......#..",
		"..########..",
		"............",
		"............",
	]
	var map := _grid(room)
	map.place(_at(map, 0, 0))
	for update in 200:
		map.update(PackedInt32Array())
	var inside := _sum_in(map, 3, 2, 8, 4)
	_check(inside == 0.0, "M2: from outside, nothing gets into a walled-off room in 200 updates", "%s inside" % inside)

	map = _grid(room)
	map.place(_at(map, 5, 3))
	for update in 200:
		map.update(PackedInt32Array())
	inside = _sum_in(map, 3, 2, 8, 4)
	_check(absf(inside - 1.0) <= 1e-9 and map.off == 0.0, "M2: from inside, nothing gets out of it",
		"%.12f inside, %s off the map" % [inside, map.off])

	# Two walls meeting at a corner, again and again: a wall drawn corner to corner, so each solid cell
	# touches the next only at a corner. The chance starts above it (column > row); none may come below.
	var diagonal := []
	for row in 12:
		var line := ""
		for column in 12:
			line += "#" if column == row else "."
		diagonal.append(line)
	map = _grid(diagonal)
	map.place(_at(map, 6, 1))
	for update in 200:
		map.update(PackedInt32Array())
	var below := 0.0
	for row in 12:
		for column in row:
			below += map.chance[row * 12 + column]
	var above := 0.0
	for row in 12:
		for column in range(row + 1, 12):
			above += map.chance[row * 12 + column]
	_check(below == 0.0 and above > 0.0, "M2: nothing slips between two walls that meet at a corner (a wall drawn corner to corner, 200 updates)",
		"%s got through, %s still above" % [below, above])


func _the_front() -> void:
	var width := 21
	var map := _open(width, width)
	var middle := Vector2i(10, 10)
	map.place(_at(map, middle.x, middle.y))
	var ok := true
	var detail := ""
	for n in range(1, 9):
		map.update(PackedInt32Array())
		for row in width:
			for column in width:
				var steps := maxi(absi(column - middle.x), absi(row - middle.y))
				var c := map.chance[row * width + column]
				if (steps <= n and c <= 0.0) or (steps > n and c != 0.0):
					ok = false
					if detail == "":
						detail = "after %d updates, cell (%d, %d), %d steps away, holds %s" % [n, column, row, steps, c]
	_check(ok, "M3: from one cell, chance reaches every cell n steps away after n updates, and none further (n = 1 to 8)", detail)
	print("  the front: a cell (%.2f m) an update (0.1 s), so %.1f m/s every way, and more on the diagonals" % [CELL, CELL / 0.1])


func _all_cleared() -> void:
	var map := _grid([
		"........",
		"..##....",
		"........",
		"........",
	])
	var everything := PackedInt32Array()
	for i in map.chance.size():
		if map.walls[i] == 0:
			everything.append(i)
	map.hear(_at(map, 5, 2))
	for update in 3:
		map.update(PackedInt32Array())
	map.update(everything)
	_check(absf(map.off - 1.0) <= 1e-12 and absf(map.total() - 1.0) <= 1e-12 and _sane(map),
		"M5: every cell cleared after a noise: all of it off the map, and no NaN", "off %.12f, total %.12f" % [map.off, map.total()])
	# Seen, so nothing's off the map; then every cell is looked at and he isn't in any of them. Cleared
	# and normalised straight away, so no spread puts a little off the map first.
	map.place(_at(map, 5, 2))
	map.clear(everything)
	map.normalise()
	_check(map.off == 1.0 and map.total() == 1.0 and _sane(map),
		"M5: every cell cleared with nothing off the map to share it out: all of it off the map, nothing divided by zero",
		"off %.12f, total %.12f" % [map.off, map.total()])


func _a_noise_from_a_crossed_off_spot() -> void:
	var map := _open(16, 12)
	map.place(_at(map, 2, 2))
	var spot := _at(map, 11, 8)
	# Someone's been looking at the spot, and he wasn't there.
	var looked := map.cells_within(spot, 1.5)
	for update in 10:
		map.update(looked)
	var disc_radius := OccupancyMap.LEAD_DISC / 2.0
	var before := map.chance_within(spot, disc_radius)
	map.hear(spot)
	var after := map.chance_within(spot, disc_radius)
	_check(before == 0.0 and after >= OccupancyMap.HEARD - 1e-9 and absf(map.total() - 1.0) <= 1e-9,
		"M6: a noise from a spot that was crossed off puts HEARD (0.8) on its disc all the same, and it all still sums to 1",
		"before %s, after %.6f, total %.12f" % [before, after, map.total()])
	var disc := map.cells_within(spot, disc_radius)
	_check(disc.size() == 5, "a noise's disc, 1 m wide (LEAD_DISC), is the 5 cells whose middles are within 0.5 m of a cell's middle",
		str(disc.size()))


func _seen() -> void:
	var map := _grid([
		"........",
		"...#....",
		"........",
	])
	map.hear(_at(map, 6, 2))
	map.update(PackedInt32Array())
	map.place(_at(map, 1, 1))
	var there := map.chance[1 * 8 + 1]
	_check(there == 1.0 and map.off == 0.0 and map.total() == 1.0, "seen (M7, on the map): all of the chance goes on his cell",
		"%.6f there, %s off the map" % [there, map.off])
	map.place(Vector2(-3.0, 0.5))
	_check(map.off == 1.0 and map.total() == 1.0, "seen off the grid: all of it off the map", "off %.6f" % map.off)


func _the_answers() -> void:
	var map := OccupancyMap.new(7, 5, CELL, Vector2(-1.75, 3.0))
	var round_trip := true
	for i in map.chance.size():
		round_trip = round_trip and map.cell_at(map.centre(i)) == i
	_check(round_trip, "cell_at() finds each cell from its middle, on a grid whose corner isn't the origin")
	_check(map.cell_at(Vector2(-1.76, 3.1)) == -1 and map.cell_at(Vector2(0.0, 5.6)) == -1, "off the grid, cell_at() is -1")
	map.chance[8] = 0.3
	map.chance[10] = 0.3
	map.off = 0.4
	_check(map.likeliest_within(map.centre(9), 1.0) == 8, "a tie in likeliest_within() goes to the lower cell number",
		str(map.likeliest_within(map.centre(9), 1.0)))

	var block := _grid([
		"......",
		"..##..",
		"..##..",
		"......",
	])
	var in_block := Vector2(1.5, 1.0)
	block.hear(in_block)
	var nearest := block.nearest_open(in_block)
	_check(block.walls[block.cell_at(in_block)] != 0 and nearest == 2 and absf(block.chance[2] - OccupancyMap.HEARD) <= 1e-9,
		"a noise from a solid spot goes to the nearest open cell, a tie going to the lower cell number",
		"nearest %d, its chance %.6f" % [nearest, block.chance[maxi(nearest, 0)]])
	block.forget()
	block.hear(Vector2(-5.0, -5.0))
	var on_grid := block.total() - block.off
	_check(block.off == 1.0 and on_grid == 0.0, "a noise from off the grid: its share goes off the map", "off %.6f" % block.off)


func _the_cost() -> void:
	var map := _open(74, 74)
	for i in map.chance.size():
		map.chance[i] = 1.0 / map.chance.size()
	map.off = 0.0
	var start := Time.get_ticks_usec()
	for n in 20:
		map.spread()
	var spread_ms := (Time.get_ticks_usec() - start) / 20000.0
	start = Time.get_ticks_usec()
	for n in 20:
		map.normalise()
	var normalise_ms := (Time.get_ticks_usec() - start) / 20000.0
	print("  measured, not checked: on a 74 x 74 grid of open cells, all holding chance, a spread takes %.2f ms and a normalise %.2f ms"
		% [spread_ms, normalise_ms])

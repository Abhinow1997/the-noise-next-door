extends RefCounted
## An occupancy map: a grid of the chance that someone unseen is in each cell, as the ones looking
## for him believe it. The technique is Damián Isla's, built for the stealth game Third Eye Crime
## (Isla 2013, "Third Eye Crime: Building a Stealth Game Around Occupancy Maps", AIIDE 2013).
## - A noise puts the chance back where it came from: hear().
## - Each update, the chance spreads to where he could have moved (spread()), what anyone can see
##   right now is wiped (clear()), and what's left is made to sum to 1 again (normalise()).
## - Seen, or lost in a chase, all of it goes on one spot: place().
## One more share, `off`, holds the chance he's somewhere off the map. With the grid's, it sums to 1.
## A position on the ground is a Vector2 of its x and z, in metres.
## It's plain arithmetic on packed arrays, with no nodes and no random numbers, so it can be tested
## on its own and the same answers come every time. Load it with preload(); it has no class_name.
## THE STARTER: hear() is exercise 1, and clear(), normalise() and spread() are exercise 3. Each one
## runs but does nothing yet. Their checks:
##   godot --headless --fixed-fps 60 --path . --script res://checks/exercise_1.gd
##   godot --headless --fixed-fps 60 --path . --script res://checks/exercise_3.gd
## The solution's copy (teach/solution) is the game's own file, byte for byte.
## Written by Claude Code on 10 Dec 2026, from CHANGE-BRIEF.md, "How the map works"; made the
## starter on 12 Dec 2026 ("teach/"). MIT licence: teach/LICENSE.

## The share of all the chance a noise moves onto where it came from (HEARD in the brief).
const HEARD := 0.8
## How wide that spot is, in metres: the cells whose middles are within half of it.
const LEAD_DISC := 1.0
## The share of a cell's chance that moves on at each update, an eighth along each of the eight ways.
const SPREAD := 0.8
## Below this, nothing's left to normalise: all of it goes off the map, and nothing is divided by zero.
const EMPTY := 1e-12
## How many cells away nearest_open() looks for an open cell, when a spot is solid.
const NEAR_REACH := 4
## The eight ways out of a cell, as a column step and a row step: the four sides, then the four corners.
const WAYS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]

## The grid's size in cells.
var columns: int
var rows: int
## A cell's width, in metres.
var cell_size: float
## The grid's corner on the ground: its lowest x and z.
var corner: Vector2
## The chance he's in each cell, a row at a time: cell (column, row) is row * columns + column.
var chance := PackedFloat64Array()
## The chance he's somewhere off the map.
var off := 1.0
## 1 where a cell is solid (a tent, a table, the stream): he can't be there, so it never holds any chance.
var walls := PackedByteArray()



func _init(column_count: int, row_count: int, size: float, grid_corner: Vector2) -> void:
	columns = column_count
	rows = row_count
	cell_size = size
	corner = grid_corner
	chance.resize(columns * rows)
	walls.resize(columns * rows)


## Marks which cells are solid (1) and which are open (0), a byte a cell, a row at a time. Any chance
## in a cell that turns solid goes off the map, so it all still sums to 1.
func set_walls(solid: PackedByteArray) -> void:
	assert(solid.size() == columns * rows, "one byte a cell")
	walls = solid.duplicate()
	for i in chance.size():
		if walls[i] != 0 and chance[i] != 0.0:
			off += chance[i]
			chance[i] = 0.0


## A noise heard from `at`. HEARD of all the chance moves onto the cells within LEAD_DISC / 2 of it,
## shared equally. It's added, not multiplied, so a spot that was crossed off still gets its share:
## multiplied by zero, a noise from there would count for nothing. Everything else shrinks to make
## room, so it all still sums to 1. From a solid spot, the nearest open cell takes it; from off the
## grid, the noise's share goes off the map.
func hear(at: Vector2) -> void:
	# Exercise 1: write this.
	pass


## He's seen at `at`, or a chase has just lost him there: all of the chance goes on his cell (the
## nearest open one, if his is solid), or all of it off the map if `at` is off the grid.
func place(at: Vector2) -> void:
	chance.fill(0.0)
	var i := cell_at(at)
	if i >= 0 and walls[i] != 0:
		i = nearest_open(at)
	if i < 0:
		off = 1.0
	else:
		off = 0.0
		chance[i] = 1.0


## Back to knowing nothing: all of it off the map, as before he was ever heard.
func forget() -> void:
	chance.fill(0.0)
	off = 1.0


## One whole update: spread, wipe what's seen, normalise. The camp does the same three over several
## physics ticks, so no one tick carries them all.
func update(seen: PackedInt32Array) -> void:
	spread()
	clear(seen)
	normalise()


## Moves SPREAD of each cell's chance one cell on, an eighth along each of the eight ways: a random
## walk. From one cell, the chance reaches a cell n steps away after n updates, and no sooner.
## A share that would go into a solid cell stays where it is, and so does one on a corner way if
## either cell beside the way is solid: so nothing cuts a wall's corner, or slips between two walls
## that meet at one. A share that would leave the grid goes off the map (`off`).
## Work it out from the old grid into a new one. Done in place, in the one grid, the chance would
## run on across several cells in one update.
func spread() -> void:
	# Exercise 3: write this.
	pass


## The cells someone can see right now: he isn't there, so their chance goes. normalise() after.
func clear(seen: PackedInt32Array) -> void:
	# Exercise 3: write this.
	pass


## Makes the grid's chance and the off-the-map share sum to 1 again, after clear() has taken some
## away. If nothing is left anywhere, he's somewhere nobody's looked: all of it goes off the map.
func normalise() -> void:
	# Exercise 3: write this.
	pass


## All of the chance, the grid's and the off-the-map share: 1 after every normalise().
func total() -> float:
	var sum := off
	for c in chance:
		sum += c
	return sum


## The cell `at` is in, or -1 if it's off the grid.
func cell_at(at: Vector2) -> int:
	var column := floori((at.x - corner.x) / cell_size)
	var row := floori((at.y - corner.y) / cell_size)
	if column < 0 or row < 0 or column >= columns or row >= rows:
		return -1
	return row * columns + column


## The middle of cell `i`, on the ground.
func centre(i: int) -> Vector2:
	return corner + Vector2(i % columns + 0.5, floori(float(i) / columns) + 0.5) * cell_size


## The open cells whose middles are within `radius` of `at`, lowest cell number first.
func cells_within(at: Vector2, radius: float) -> PackedInt32Array:
	var found := PackedInt32Array()
	var first := Vector2i(maxi(floori((at.x - radius - corner.x) / cell_size), 0),
		maxi(floori((at.y - radius - corner.y) / cell_size), 0))
	var last := Vector2i(mini(floori((at.x + radius - corner.x) / cell_size), columns - 1),
		mini(floori((at.y + radius - corner.y) / cell_size), rows - 1))
	for row in range(first.y, last.y + 1):
		for column in range(first.x, last.x + 1):
			var i := row * columns + column
			if walls[i] == 0 and centre(i).distance_squared_to(at) <= radius * radius + 1e-9:
				found.append(i)
	return found


## The cells a noise from `at` puts its share on (`hear`): the open cells whose middles are within
## LEAD_DISC / 2 of it; if none, the nearest open cell (its own, if that's open); none off the grid.
func disc(at: Vector2) -> PackedInt32Array:
	var spot := cells_within(at, LEAD_DISC / 2.0)
	if spot.is_empty():
		var nearest := nearest_open(at)
		if nearest >= 0:
			spot.append(nearest)
	return spot


## How likely it is he's within `radius` of `at`: the chance in those cells.
func chance_within(at: Vector2, radius: float) -> float:
	var sum := 0.0
	for i in cells_within(at, radius):
		sum += chance[i]
	return sum


## The cell within `radius` of `at` with the most chance, or -1 if none of them holds any. A tie goes
## to the lower cell number, so the answer depends on nothing but the map.
func likeliest_within(at: Vector2, radius: float) -> int:
	var best := -1
	for i in cells_within(at, radius):
		if chance[i] > 0.0 and (best < 0 or chance[i] > chance[best]):
			best = i
	return best


## The open cell nearest `at`: its own if that's open, else the nearest within NEAR_REACH cells, a tie
## going to the lower cell number. -1 if `at` is off the grid, or nothing that near is open.
func nearest_open(at: Vector2) -> int:
	var home := cell_at(at)
	if home < 0 or walls[home] == 0:
		return home
	var best := -1
	var best_distance := INF
	for i in cells_within(at, NEAR_REACH * cell_size):
		var distance := centre(i).distance_squared_to(at)
		if distance < best_distance:
			best = i
			best_distance = distance
	return best


func _scale(by: float) -> void:
	var scaled := chance
	for i in scaled.size():
		scaled[i] *= by
	chance = scaled
	off *= by


func _solid(cell: Vector2i) -> bool:
	return walls[cell.y * columns + cell.x] != 0


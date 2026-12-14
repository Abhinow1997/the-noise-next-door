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
## on its own and the same answers come every time. The game's camp and teach/'s greybox both drive
## this same file. Load it with preload(); it has no class_name, so nothing depends on the editor's
## class list.
## Written by Claude Code on 10 Dec 2026, from CHANGE-BRIEF.md, "How the map works".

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

## Worked out once from the walls, by _route(), for spread():
## - _from: for each cell and way, the neighbour whose share comes into it along that way, or -1;
## - _keep: the share of its own chance a cell keeps, which is more beside a wall;
## - _edge: how many of a cell's ways lead off the grid;
## - _plain: 1 where all eight neighbours are open and on the grid, so spread() can take the quick way.
var _from := PackedInt32Array()
var _keep := PackedFloat64Array()
var _edge := PackedByteArray()
var _plain := PackedByteArray()
## A spread done in parts (spread_part()): the new grid so far, and the share gone off its edge so far.
var _next := PackedFloat64Array()
var _gone := 0.0


func _init(column_count: int, row_count: int, size: float, grid_corner: Vector2) -> void:
	columns = column_count
	rows = row_count
	cell_size = size
	corner = grid_corner
	chance.resize(columns * rows)
	walls.resize(columns * rows)
	_route()


## Marks which cells are solid (1) and which are open (0), a byte a cell, a row at a time. Any chance
## in a cell that turns solid goes off the map, so it all still sums to 1.
func set_walls(solid: PackedByteArray) -> void:
	assert(solid.size() == columns * rows, "one byte a cell")
	walls = solid.duplicate()
	for i in chance.size():
		if walls[i] != 0 and chance[i] != 0.0:
			off += chance[i]
			chance[i] = 0.0
	_route()


## A noise heard from `at`. HEARD of all the chance moves onto the cells within LEAD_DISC / 2 of it,
## shared equally. It's added, not multiplied, so a spot that was crossed off still gets its share:
## multiplied by zero, a noise from there would count for nothing. Everything else shrinks to make
## room, so it all still sums to 1. From a solid spot, the nearest open cell takes it; from off the
## grid, the noise's share goes off the map.
func hear(at: Vector2) -> void:
	var spot := disc(at)
	_scale(1.0 - HEARD)
	if spot.is_empty():
		off += HEARD
		return
	for i in spot:
		chance[i] += HEARD / spot.size()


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
## A share that would go into a solid cell stays where it is, and so does one that would cut the
## corner of a wall (_route()). A share that would leave the grid goes off the map.
## It's worked out as each cell gathering what comes into it, from the old grid into a new one: the
## same sums as each cell sending its shares out, but quicker for a cell whose eight neighbours are
## all open, as most are. Done in place, in the one grid, the chance would run on across several
## cells in one update.
func spread() -> void:
	spread_part(0, 1)


## spread() in `parts` pieces, so no one physics tick has to carry all of it: call it with part 0,
## then 1, and so on to parts - 1. Each piece works out a band of the new grid's rows from the old
## grid. The last puts the new grid in place, and adds the share that left the grid's edge to `off`.
## Till then, `chance` and `off` are as they were, and nothing else may change them. The sums are
## spread()'s, done in the same order, so the answer is the same to the last digit.
func spread_part(part: int, parts: int) -> void:
	var old := chance
	var w := columns
	var plain := _plain
	var next := _next
	var gone := _gone
	_next = PackedFloat64Array()
	if part == 0:
		next = PackedFloat64Array()
		next.resize(old.size())
		gone = 0.0
	var share := SPREAD / 8.0
	var stay := 1.0 - SPREAD
	for i in range(floori(float(rows * part) / parts) * w, floori(float(rows * (part + 1)) / parts) * w):
		if plain[i] != 0:
			next[i] = old[i] * stay + share * (old[i - 1] + old[i + 1] + old[i - w] + old[i + w]
				+ old[i - w - 1] + old[i - w + 1] + old[i + w - 1] + old[i + w + 1])
		elif walls[i] == 0:
			var gathered := old[i] * _keep[i]
			for way in 8:
				var j := _from[i * 8 + way]
				if j >= 0:
					gathered += share * old[j]
			next[i] = gathered
			gone += share * old[i] * _edge[i]
	if part < parts - 1:
		_next = next
		_gone = gone
		return
	chance = next
	off += gone
	_gone = 0.0


## The cells someone can see right now: he isn't there, so their chance goes. normalise() after.
func clear(seen: PackedInt32Array) -> void:
	for i in seen:
		chance[i] = 0.0


## Makes the grid's chance and the off-the-map share sum to 1 again, after clear() has taken some
## away. If nothing is left anywhere, he's somewhere nobody's looked: all of it goes off the map.
func normalise() -> void:
	var sum := total()
	if sum < EMPTY:
		forget()
		return
	_scale(1.0 / sum)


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


## Works out, once for the walls, where each cell's eight shares go when the chance spreads. A share
## goes one cell along its way. It stays where it is if that cell is solid, and on a corner way also
## if either cell beside the way is: so nothing cuts a wall's corner, or slips between two walls that
## meet at one. A share whose way leaves the grid goes off the map.
func _route() -> void:
	var count := columns * rows
	_from.resize(count * 8)
	_from.fill(-1)
	_keep.resize(count)
	_edge.resize(count)
	_plain.resize(count)
	for row in rows:
		for column in columns:
			var i := row * columns + column
			_keep[i] = 0.0
			_edge[i] = 0
			_plain[i] = 0
			if walls[i] != 0:
				continue
			var stays := 0
			var leaves := 0
			for way in 8:
				var step: Vector2i = WAYS[way]
				var to := Vector2i(column, row) + step
				if to.x < 0 or to.y < 0 or to.x >= columns or to.y >= rows:
					leaves += 1
				elif _solid(to) or (step.x != 0 and step.y != 0
						and (_solid(Vector2i(to.x, row)) or _solid(Vector2i(column, to.y)))):
					stays += 1
				else:
					_from[(to.y * columns + to.x) * 8 + way] = i
			_keep[i] = 1.0 - SPREAD + SPREAD / 8.0 * stays
			_edge[i] = leaves
			_plain[i] = 1 if stays == 0 and leaves == 0 else 0

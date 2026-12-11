extends Node
## The camp's occupancy map (occupancy_map.gd) and its leads: CHANGE-BRIEF.md, "How the map works" (10 Dec 2026).
## - The map's one authority: nothing else writes to it. The F3 view (leads_view.gd) only reads it.
## - Its walls are read once, on its first physics tick, from the walkways' colliders (_read_walls()).
## - Asleep, it does nothing. A noise someone hears is a lead (heard()), and wakes it.
## - Awake, it updates every UPDATE physics ticks, its work spread over them: the spread over the first two, half on
##   each; then each camper's clearing on a tick of its own; and on the last, after its clearing, what they saw wiped,
##   the rest made to sum to 1, and the leads. A noise heard between the spread's halves finishes it first.
## - Seen, all of the chance goes onto where he is, every lead is dropped, and it sleeps (seen()): there's nothing to
##   track while they can see him.
## - A lead nobody's heard again for LEAD_KEEP is dropped. With none left, it sleeps.
## Who's sent to each lead comes in the next step of the brief's order of work.
## Written by Claude Code on 10 Dec 2026.

const OccupancyMap := preload("res://scripts/occupancy_map.gd")
const Forest := preload("res://scripts/forest.gd")
const HideSpot := preload("res://scripts/hide_spot.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")

## A cell of the grid (m), and how far the grid reaches each way from the camp's middle: over the walkways' area
## (campsite.gd `_bake_walkways`, CAMP_ZONE + 6), in whole cells, 50 x 50.
## The brief's cells were 0.5 m (74 x 74). Measured in the game on 10 Dec 2026, a spread of those took 2.1 ms a tick
## on average and up to 3.6 ms, over the budget's 2 ms, and no less with no walls; the spread only over the box round
## the chance can't help once that's reached the grid's edges, a few seconds after a noise. So the brief's own
## fallback, cells of 0.75 m. With those, a spread in one tick still took up to 1.5 to 2.3 ms in a run; so the
## brief's other fallback too, the spread split over two ticks (SPREAD_TICKS). Both are in the brief's revision of
## 10 Dec 2026.
const CELL := 0.75
const REACH := 18.5
## Physics ticks to an update: 0.1 s. The spread takes the first SPREAD_TICKS of them, a part on each
## (occupancy_map.gd `spread_part`). Then each camper's clearing has a tick of its own, CLEAR_TICKS of them, and the
## last also ends the update.
const UPDATE := 6
const SPREAD_TICKS := 2
const CLEAR_TICKS := UPDATE - SPREAD_TICKS
## A noise this near a lead is the same lead (m).
const CLAIM := 2.5
## A lead nobody's heard again for this long is dropped (s).
const LEAD_KEEP := 12.0
## How close a camper has to be to see into the bush or the keeper's box (m): as close as the box's check comes
## (camp_person.gd CHECK_NEAR).
const PEEK := 1.25
## How far past a hiding spot's own shape he can be and still be in it: his body reaches that far past his middle.
const SPOT_MARGIN := 0.25
## What the walls are read from: the walkways' colliders that he can't get through. campsite.gd bakes the walkways
## from these and the chase's broken board, which he can sneak under. A cell is a wall where a static body on these
## layers is in it, from WALL_LOW to WALL_HIGH over the ground: what's in his way, but not what he steps over.
const WALL_LAYERS := 1 | Forest.WATER_LAYER
const WALL_LOW := 0.1
const WALL_HIGH := 1.0
## How much wider than a cone the clearing first looks, in degrees: a cell outside that isn't asked of the cone.
const CONE_SLACK := 2.0


## A noise someone heard: where it was (x, z), and on which physics frame it was last heard.
class Lead:
	var at: Vector2
	var heard_frame: int

	func _init(where: Vector2, frame: int) -> void:
		at = where
		heard_frame = frame


## The campsite (campsite.gd), which makes this after its walkways.
var camp: Node3D
## The map: written only here.
var map: OccupancyMap
## True once its walls are read. Till then nothing is heard.
var walls_read := false
## False while it's asleep.
var awake := false
var leads: Array[Lead] = []
## True while the tutorial runs, when nothing is a lead (main.gd gives it the tutorial's).
var tutorial_running := func() -> bool: return false

## For the view and the tests, read only:
## - the cells the last update wiped, and how many updates there have been;
## - the last update's work, all of it and the most in one physics tick, in microseconds;
## - all its work since the start, the most in any one physics tick, and how many ticks it was awake. A tick's work
##   is all the map did in it: its part of an update, and any noise heard or sighting in it;
## - how long reading the walls took;
## - which part of an update ran on the last physics tick (below SPREAD_TICKS a part of the spread, then a clearing,
##   the last with the update's end), or -1 if none did.
var cleared := PackedInt32Array()
var updates := 0
var last_update_usec := 0
var last_most_usec := 0
var spent_usec := 0
var worst_tick_usec := 0
var awake_ticks := 0
var walls_usec := 0
var phase_done := -1
## The most each part of an update has taken in one tick, and all it has taken, since the start (microseconds).
var phase_most_usec := PackedInt32Array()
var phase_spent_usec := PackedInt32Array()

var _player: Node3D
var _phase := 0
## How many of the spread's parts are done in this update.
var _parts_done := 0
## The cells seen so far in this update, as a list and marked a byte a cell.
var _seen := PackedInt32Array()
var _seen_mark := PackedByteArray()
## The hiding spot each cell is in (an index into _spots, their middles), or -1; and the cells marked.
var _spot_of := PackedInt32Array()
var _spot_cells := PackedInt32Array()
var _spots: Array[Vector2] = []
var _spot_radii := {}
## The physics tick the map last worked in, and its work in it so far; the work in this update so far, all of it and
## the most in one tick (microseconds).
var _frame := -1
var _frame_usec := 0
var _update_usec := 0
var _update_most := 0


func _ready() -> void:
	var count := ceili(REACH * 2.0 / CELL)
	map = OccupancyMap.new(count, count, CELL, Forest.CAMP - Vector2.ONE * count * CELL * 0.5)
	_seen_mark.resize(map.chance.size())
	_spot_of.resize(map.chance.size())
	_spot_of.fill(-1)
	phase_most_usec.resize(UPDATE)
	phase_spent_usec.resize(UPDATE)


func _physics_process(_delta: float) -> void:
	if not walls_read:
		_read_walls()
		return
	phase_done = -1
	if not awake:
		return
	var start := Time.get_ticks_usec()
	var phase := _phase
	phase_done = phase
	_phase = (_phase + 1) % UPDATE
	if phase < SPREAD_TICKS:
		if phase == 0:
			_parts_done = 0
		_spread_to(phase + 1)
		if phase == SPREAD_TICKS - 1:
			_find_spots()
	else:
		if phase == SPREAD_TICKS:
			_forget_seen()
		var people: Array = camp.people
		for k in people.size():
			if clears(k, phase):
				_clear_seen_by(people[k])
		if phase == UPDATE - 1:
			_finish_update()
	var part := Time.get_ticks_usec() - start
	awake_ticks += 1
	phase_most_usec[phase] = maxi(phase_most_usec[phase], part)
	phase_spent_usec[phase] += part
	_count(part)
	if phase == UPDATE - 1:
		last_update_usec = _update_usec
		last_most_usec = _update_most
		_update_usec = 0
		_update_most = 0
		updates += 1


## A noise someone heard, at `at`: a lead, unless the tutorial's running. Within CLAIM of a lead, it's that lead,
## moved to it; otherwise it's a new one. HEARD of the chance goes onto it (occupancy_map.gd `hear`), added to what
## was there, and the map wakes, knowing nothing till then. A spread half done is finished first, so the noise goes
## onto the new grid.
func heard(at: Vector3) -> void:
	if not walls_read or tutorial_running.call():
		return
	var start := Time.get_ticks_usec()
	var spot := Vector2(at.x, at.z)
	var lead := lead_near(spot)
	if lead:
		lead.at = spot
		lead.heard_frame = Engine.get_physics_frames()
	else:
		leads.append(Lead.new(spot, Engine.get_physics_frames()))
	if not awake:
		map.forget()
		awake = true
		_phase = 0
		_parts_done = 0
		_update_usec = 0
		_update_most = 0
	elif _parts_done > 0:
		_spread_to(SPREAD_TICKS)
	map.hear(spot)
	_count(Time.get_ticks_usec() - start)


## He's been seen at `at`: all of the chance goes there, every lead is dropped, and the map sleeps. Asleep, there's
## nothing to do.
func seen(at: Vector3) -> void:
	if not awake:
		return
	var start := Time.get_ticks_usec()
	map.place(Vector2(at.x, at.z))
	leads.clear()
	_sleep()
	_count(Time.get_ticks_usec() - start)


## The lead within CLAIM of `spot`, the nearest; a tie goes to the one made first. Null if there's none.
func lead_near(spot: Vector2) -> Lead:
	var best: Lead = null
	var best_distance := INF
	for lead in leads:
		var distance := lead.at.distance_to(spot)
		if distance <= CLAIM and distance < best_distance:
			best = lead
			best_distance = distance
	return best


## True if `person` would see him standing in cell `i`'s middle right now: their cone's own test (vision_cone.gd
## `sees_point`), at the reach they'd see him standing there (camp_person.gd `standing_sight`). A cell a hiding spot
## would hide him in, only from PEEK of its middle or nearer. `exclude` is what their sight passes through: themselves
## and him, as when the cone looks at him.
func sees_cell(person: CampPerson, i: int, exclude: Array[RID] = []) -> bool:
	var eyes := person.eyes
	if eyes.blind:
		return false
	var spot := _spot_of[i]
	if spot >= 0 and Vector2(person.global_position.x, person.global_position.z).distance_to(_spots[spot]) > PEEK:
		return false
	if exclude.is_empty():
		exclude = _exclude_for(person)
	var middle := map.centre(i)
	var at := Vector3(middle.x, 0.0, middle.y)
	return eyes.sees_point(at, person.standing_sight(at), exclude)


## The hiding spot cell `i` is in, as an index into spot_middles(), or -1.
func spot_of(i: int) -> int:
	return _spot_of[i]


func spot_middles() -> Array[Vector2]:
	return _spots


## True if cell `i` has been seen so far in the update under way; after an update's last tick, till the next one's
## clearing starts, if it was seen in that update.
func seen_so_far(i: int) -> bool:
	return _seen_mark[i] != 0


## True if camper `k` (of camp.people) clears on part `phase` of an update: each on a tick of their own, after the
## spread (more campers than CLEAR_TICKS would share one).
func clears(k: int, phase: int) -> bool:
	return phase >= SPREAD_TICKS and k % CLEAR_TICKS == phase - SPREAD_TICKS


## The walls: a cell is one where a static body on WALL_LAYERS is in it, from WALL_LOW to WALL_HIGH over the ground.
## Once, on the first physics tick, when the walkways' colliders are all in the physics space.
func _read_walls() -> void:
	var start := Time.get_ticks_usec()
	var space := camp.get_world_3d().direct_space_state
	var box := BoxShape3D.new()
	box.size = Vector3(CELL, WALL_HIGH - WALL_LOW, CELL)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.collision_mask = WALL_LAYERS
	var solid := PackedByteArray()
	solid.resize(map.chance.size())
	for i in solid.size():
		var middle := map.centre(i)
		query.transform = Transform3D(Basis(), Vector3(middle.x, (WALL_LOW + WALL_HIGH) * 0.5, middle.y))
		for hit: Dictionary in space.intersect_shape(query, 16):
			if hit.collider is StaticBody3D:
				solid[i] = 1
				break
	map.set_walls(solid)
	walls_read = true
	walls_usec = Time.get_ticks_usec() - start


## Where the hiding spots are, each update (the keeper's box is dragged about, and carried off): the cells each would
## hide him in, those within its shape and SPOT_MARGIN of its middle. Only a spot that would hide him standing up:
## open, and not one he has to sneak in.
func _find_spots() -> void:
	for i in _spot_cells:
		_spot_of[i] = -1
	_spot_cells.clear()
	_spots.clear()
	for node in get_tree().get_nodes_in_group("hide_spot"):
		var spot := node as HideSpot
		if spot == null or spot.closed or not spot.monitoring or spot.needs_sneak:
			continue
		var middle := Vector2(spot.global_position.x, spot.global_position.z)
		var number := _spots.size()
		_spots.append(middle)
		for i in map.cells_within(middle, _spot_radius(spot) + SPOT_MARGIN):
			if _spot_of[i] < 0:
				_spot_of[i] = number
				_spot_cells.append(i)


## How far a hiding spot's shapes reach from its middle, on the ground.
func _spot_radius(spot: HideSpot) -> float:
	var id := spot.get_instance_id()
	if not _spot_radii.has(id):
		var radius := 0.0
		for child: CollisionShape3D in spot.find_children("*", "CollisionShape3D", false, false):
			var off := Vector2(child.position.x, child.position.z).length()
			var shape := child.shape
			if shape is BoxShape3D:
				radius = maxf(radius, off + Vector2(shape.size.x, shape.size.z).length() * 0.5)
			elif shape is CylinderShape3D or shape is SphereShape3D or shape is CapsuleShape3D:
				radius = maxf(radius, off + shape.radius)
		_spot_radii[id] = radius
	return _spot_radii[id]


## The spread, on to part `parts` of its SPREAD_TICKS (occupancy_map.gd `spread_part`).
func _spread_to(parts: int) -> void:
	while _parts_done < parts:
		map.spread_part(_parts_done, SPREAD_TICKS)
		_parts_done += 1


## Marks every cell that holds some chance and `person` would see him standing in: rays only for those. Cells well
## outside their cone (CONE_SLACK wider than it) are passed over first, as sees_cell() would turn them down.
func _clear_seen_by(person: CampPerson) -> void:
	var eyes := person.eyes
	if eyes.blind:
		return
	var exclude := _exclude_for(person)
	var from := Vector2(eyes.global_position.x, eyes.global_position.z)
	var ahead := Vector2(-eyes.global_basis.z.x, -eyes.global_basis.z.z)
	if ahead.length_squared() < 1e-6:
		return
	ahead = ahead.normalized()
	var wide := cos(deg_to_rad(minf(eyes.angle * 0.5 + CONE_SLACK, 180.0)))
	var chance := map.chance
	for i in map.cells_within(from, person.most_sight()):
		if chance[i] <= 0.0 or _seen_mark[i] != 0:
			continue
		var to := map.centre(i) - from
		var distance := to.length()
		if distance > 0.06 and ahead.dot(to) < wide * distance:
			continue
		if sees_cell(person, i, exclude):
			_seen_mark[i] = 1
			_seen.append(i)


## What `person`'s sight passes through: themselves, and him.
func _exclude_for(person: CampPerson) -> Array[RID]:
	var exclude: Array[RID] = person.eyes.ignore.duplicate()
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player is CollisionObject3D:
		exclude.append((_player as CollisionObject3D).get_rid())
	return exclude


## The end of an update, after its last clearing: what they saw is wiped and the rest made to sum to 1 again; then
## the leads. What they saw stays marked till the next update's clearing starts.
func _finish_update() -> void:
	map.clear(_seen)
	map.normalise()
	cleared = _seen.duplicate()
	var keep := roundi(LEAD_KEEP * Engine.physics_ticks_per_second)
	var now := Engine.get_physics_frames()
	for k in range(leads.size() - 1, -1, -1):
		if now - leads[k].heard_frame >= keep:
			leads.remove_at(k)
	if leads.is_empty():
		_sleep()


func _forget_seen() -> void:
	for i in _seen:
		_seen_mark[i] = 0
	_seen.clear()


func _sleep() -> void:
	awake = false
	_phase = 0
	_parts_done = 0


## Counts `usec` of the map's work toward the physics tick it was done in (the brief's budget is a tick's), all of
## it, and the update's.
func _count(usec: int) -> void:
	var frame := Engine.get_physics_frames()
	if frame != _frame:
		_frame = frame
		_frame_usec = 0
	_frame_usec += usec
	spent_usec += usec
	worst_tick_usec = maxi(worst_tick_usec, _frame_usec)
	_update_usec += usec
	_update_most = maxi(_update_most, _frame_usec)

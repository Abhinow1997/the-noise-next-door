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
## - One man is sent to each lead (heard(): CHANGE-BRIEF.md, "Who's sent: one to a cell"), and everyone else who heard
##   it looks from where they stand. He walks up to it, looks about there facing its likeliest cell (look_spot()), and
##   it's done (looked()). One nobody's sent to, or whose man was taken off it, is done once its spot's been seen, or
##   once nobody's heard it again for LEAD_KEEP (the brief's revision of 10 Dec 2026, "when a lead's done, and the man
##   sent"). With none left, and no lost chase being looked into (below), it sleeps.
## - A chase that's lost him (lost(), from camp_person.gd `_chase`: nobody's seen him for LOSE) puts all of the chance
##   where he was last seen, and wakes it. Each man who was after him, once he's scratched his head, takes one look on
##   his way back: at its likeliest place within AFTER_NEAR of him, more than CLAIM from the others' (after_look(); the
##   brief's "After a lost chase", S7). It stays awake till they've all looked, or been taken off it.
## Written by Claude Code on 10 Dec 2026; the looks after a lost chase on 11 Dec 2026.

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
## How far round its lead the man sent there looks for where he could have slipped to (m).
const LEAD_NEAR := 2.0
## A lead nobody's on, heard again by nobody for this long, is dropped (s).
const LEAD_KEEP := 12.0
## After a lost chase, how far from where each man who was after him scratched his head his one look can be (m). How
## long the look lasts is camp_person.gd AFTER_LOOK.
const AFTER_NEAR := 4.0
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
## How far round the box `in_view` looks through reaches past their cone's slice, in metres: more than the 0.06 m under
## their eyes it takes whichever way they face.
const BOX_SLACK := 0.1


## A noise someone heard: where it was (x, z), and on which physics frame it was last heard; the man sent to look at
## it (a camp_person.gd), or null if nobody's on it; the cells the noise put its chance on (occupancy_map.gd `disc`),
## and those of them nobody's seen since.
class Lead:
	var at: Vector2
	var heard_frame: int
	var man: Node
	var spot := PackedInt32Array()
	var unseen := PackedInt32Array()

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
## Who's been sent where, in order, for the tests (read only): "<physics frame> <name> <x> <z> +<ticks>", the lead's
## spot, or where he takes his look after a lost chase, with ", after a lost chase". The ticks, since 12 Dec 2026, are
## how many after the noise the lead was last heard on, or after the chase lost him: so that the runs at each frame
## rate can be held to the same decisions, though a key reaches the game a tick later now and then at 30 fps.
var sent_log: Array[String] = []
## A chase that's lost him (lost()), read only: where he was last seen, or INF if no chase has; the physics frame it
## lost him on; the men who were after him who are still to take their one look or are taking it; and where each of
## them has gone to look (x, z), kept till they've all done so, by person.
var lost_at := Vector2.INF
var lost_frame := -1
var chasers: Array[Node] = []
var looks := {}

## For the view and the tests, read only:
## - the cells the last update wiped, and how many updates there have been;
## - the last update's work, all of it and the most in one physics tick, in microseconds;
## - all its work since the start, the most in any one physics tick, and how many ticks it was awake. A tick's work
##   is all the map did in it: its part of an update, and any noise heard or sighting in it;
## - how long reading the walls took;
## - which part of an update ran on the last physics tick (below SPREAD_TICKS a part of the spread, then a clearing,
##   the last with the update's end), or -1 if none did;
## - the physics tick the map last worked in, and its work in it so far (microseconds).
var cleared := PackedInt32Array()
var updates := 0
var last_update_usec := 0
var last_most_usec := 0
var spent_usec := 0
var worst_tick_usec := 0
var awake_ticks := 0
var walls_usec := 0
var phase_done := -1
var tick_frame := -1
var tick_usec := 0
## The most each part of an update has taken in one tick, and all it has taken, since the start (microseconds).
var phase_most_usec := PackedInt32Array()
var phase_spent_usec := PackedInt32Array()
## Since 12 Dec 2026, for the brief's budget per camper: each one's clearing, by their place in camp.people, all of it
## since the start and the most of it in one tick (microseconds).
var clear_spent_usec := PackedInt64Array()
var clear_most_usec := PackedInt64Array()

var _player: Node3D
var _phase := 0
## How many of the spread's parts are done in this update.
var _parts_done := 0
## The cells seen so far in this update, as a list and marked a byte a cell.
var _seen := PackedInt32Array()
var _seen_mark := PackedByteArray()
## The hiding spot each cell is in (an index into _spots, their middles), or -1; and the cells marked. How far from
## each spot's middle he could be in it (its shape and SPOT_MARGIN).
var _spot_of := PackedInt32Array()
var _spot_cells := PackedInt32Array()
var _spots: Array[Vector2] = []
var _spot_reach := PackedFloat32Array()
var _spot_radii := {}
## The work in this update so far, all of it and the most in one tick (microseconds).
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
	_check_men()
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
		if clear_spent_usec.size() != people.size():
			clear_spent_usec.resize(people.size())
			clear_most_usec.resize(people.size())
		for k in people.size():
			if clears(k, phase):
				var began := Time.get_ticks_usec()
				_clear_seen_by(people[k])
				var took := Time.get_ticks_usec() - began
				clear_spent_usec[k] += took
				clear_most_usec[k] = maxi(clear_most_usec[k], took)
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


## A noise at `at`, heard by `heard_by` (campsite.gd `noise`, in the camp's order of its people): a lead, unless the
## tutorial's running. Within CLAIM of a lead, it's that lead, moved to it; otherwise it's a new one. HEARD of the
## chance goes onto it (occupancy_map.gd `hear`), added to what was there, and the map wakes, knowing nothing till
## then. A spread half done is finished first, so the noise goes onto the new grid.
## Who's sent to it, on this tick (CHANGE-BRIEF.md, "Who's sent: one to a cell"), as what each who heard it is to do
## (camp_person.gd `Heard`), by person; empty if it's no lead, and they hear it as they always have:
## - a lead with a man on it: a sharp noise sends him on to it, and nobody else (S4);
## - a lead without: of the free men who heard it (`free_for`), the one with the shortest walk to it (S1, S3); if
##   there's none, for a sharp noise, the man on another lead who heard it with the shortest walk switches to it (S5);
##   with `send` false (the keeper's box, whose own rule sends its nearest, `claim`), nobody;
## - a man on another lead keeps to his; everyone else who heard it looks from where they stand (S2).
func heard(at: Vector3, heard_by: Array = [], sharp := false, send := true) -> Dictionary:
	if not walls_read or tutorial_running.call():
		return {}
	var start := Time.get_ticks_usec()
	_check_men()
	var spot := Vector2(at.x, at.z)
	var lead := lead_near(spot)
	if lead:
		lead.at = spot
		lead.heard_frame = Engine.get_physics_frames()
	else:
		lead = Lead.new(spot, Engine.get_physics_frames())
		leads.append(lead)
	if not awake:
		map.forget()
		awake = true
		_phase = 0
		_parts_done = 0
		_update_usec = 0
		_update_most = 0
		_find_spots()
	elif _parts_done > 0:
		_spread_to(SPREAD_TICKS)
	map.hear(spot)
	lead.spot = map.disc(spot)
	lead.unseen = lead.spot.duplicate()
	var orders := {}
	for person: CampPerson in heard_by:
		var theirs := lead_of(person)
		orders[person] = CampPerson.Heard.KEEP if theirs and theirs != lead else CampPerson.Heard.LOOK
	var man := lead.man as CampPerson
	if man:
		if orders.has(man):
			orders[man] = CampPerson.Heard.SENT if sharp else CampPerson.Heard.KEEP
	elif send:
		man = _shortest_walk(heard_by.filter(func(p: CampPerson) -> bool: return free_for(p, sharp)), spot)
		if man == null and sharp:
			man = _shortest_walk(heard_by.filter(func(p: CampPerson) -> bool:
				return lead_of(p) != null and p.can_be_sent(true)), spot)
			if man:
				lead_of(man).man = null
		if man:
			lead.man = man
			orders[man] = CampPerson.Heard.SENT
			sent_log.append("%d %s %.2f %.2f +%d" % [Engine.get_physics_frames(), man.name, spot.x, spot.y,
				Engine.get_physics_frames() - lead.heard_frame])
	_count(Time.get_ticks_usec() - start)
	return orders


## The keeper's box's own rule (camp_box.gd `_rustle`) has sent `person` to look in it, at `at`: they're the man of the
## lead there, so the map sends nobody else to it. True if there's a lead there for them.
func claim(person: Node, at: Vector3) -> bool:
	var lead := lead_near(Vector2(at.x, at.z))
	if lead == null:
		return false
	var theirs := lead_of(person)
	if theirs and theirs != lead:
		theirs.man = null
	lead.man = person
	sent_log.append("%d %s %.2f %.2f +%d" % [Engine.get_physics_frames(), person.name, lead.at.x, lead.at.y,
		Engine.get_physics_frames() - lead.heard_frame])
	return true


## `person` has looked about at the lead they were sent to (camp_person.gd `_investigate`): it's done.
func looked(person: Node) -> void:
	var lead := lead_of(person)
	if lead:
		leads.erase(lead)


## The lead `person` is the man sent to, or null.
func lead_of(person: Node) -> Lead:
	for lead in leads:
		if lead.man == person:
			return lead
	return null


## True if `person` can be sent to a new lead: a man (the girl never is), on no lead, whom the noise would set
## wondering (or, `sharp`, turn to it), and who isn't busy (camp_person.gd `can_be_sent`).
func free_for(person: CampPerson, sharp: bool) -> bool:
	return person.role == "guy" and lead_of(person) == null and person.can_be_sent(sharp)


## How far `person` would walk to `spot`: along the walkways (NavigationServer3D, as camp_person.gd `_go` goes), and
## straight on from where they end to it.
func walk_length(person: Node3D, spot: Vector2) -> float:
	var from := person.global_position
	var path := NavigationServer3D.map_get_path(camp.get_world_3d().navigation_map, from,
		Vector3(spot.x, from.y, spot.y), true)
	var length := 0.0
	var last := Vector2(from.x, from.z)
	for point in path:
		var next := Vector2(point.x, point.z)
		length += last.distance_to(next)
		last = next
	return length + last.distance_to(spot)


## Where `person`, looking about at their lead, faces: the likeliest cell within LEAD_NEAR of it (a tie to the lower
## cell number), where he could have slipped to; the lead's own spot if none of them holds any chance. INF if they're
## on no lead.
func look_spot(person: Node) -> Vector3:
	var lead := lead_of(person)
	if lead == null:
		return Vector3.INF
	var i := map.likeliest_within(lead.at, LEAD_NEAR)
	var at := map.centre(i) if i >= 0 else lead.at
	return Vector3(at.x, 0.0, at.y)


## The middle of the hiding spot (a bush, the keeper's box) that a noise at `at` could have come from, which a man sent
## there comes up to within PEEK of, to see into it: the first whose reach the noise's spot (LEAD_DISC across) reaches
## into, as he'd be laughing right by it, then diving in. INF if there's none.
func peek_at(at: Vector3) -> Vector3:
	var spot := Vector2(at.x, at.z)
	for k in _spots.size():
		if spot.distance_to(_spots[k]) <= _spot_reach[k] + OccupancyMap.LEAD_DISC * 0.5:
			return Vector3(_spots[k].x, at.y, _spots[k].y)
	return Vector3.INF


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


## A chase has lost him (camp_person.gd `_chase`: nobody's seen him for LOSE): `person` was after him, and he was last
## seen at `at`. The first of them puts all of the chance there and wakes the map, its update begun afresh: it slept
## while they could see him, and anything it had is moved. The others join him. True if `person` is to take one look on
## his way back once he's scratched his head (after_look()); false while the tutorial runs, as for a noise, or before
## the walls are read.
func lost(at: Vector3, person: Node) -> bool:
	if not walls_read or tutorial_running.call():
		return false
	var start := Time.get_ticks_usec()
	_check_men()
	if chasers.is_empty():
		lost_at = Vector2(at.x, at.z)
		lost_frame = Engine.get_physics_frames()
		looks.clear()
		map.place(lost_at)
		awake = true
		_phase = 0
		_parts_done = 0
		_forget_seen()
		_update_usec = 0
		_update_most = 0
		_find_spots()
	if not chasers.has(person):
		chasers.append(person)
	_count(Time.get_ticks_usec() - start)
	return true


## `person`, after him in a chase that lost him (lost()), has scratched his head (camp_person.gd `_search`): where he
## takes his one look on his way back (the brief's "After a lost chase", S7). The likeliest cell within AFTER_NEAR of
## him that's more than CLAIM from where each of the others has gone to look, and that nobody's seen so far in this
## update; a tie to the lower cell number. INF if none of those holds any chance: he goes straight back, and is done.
func after_look(person: Node) -> Vector3:
	if not chasers.has(person):
		return Vector3.INF
	var start := Time.get_ticks_usec()
	var from := Vector2((person as Node3D).global_position.x, (person as Node3D).global_position.z)
	var chance := map.chance
	var best := -1
	for i in map.cells_within(from, AFTER_NEAR):
		if chance[i] <= 0.0 or _seen_mark[i] != 0 or best >= 0 and chance[i] <= chance[best]:
			continue
		var middle := map.centre(i)
		var apart := true
		for other: Vector2 in looks.values():
			if middle.distance_to(other) <= CLAIM:
				apart = false
				break
		if apart:
			best = i
	var at := Vector3.INF
	if best < 0:
		_drop_chaser(person)
	else:
		var middle := map.centre(best)
		looks[person] = middle
		at = Vector3(middle.x, (person as Node3D).global_position.y, middle.y)
		sent_log.append("%d %s %.2f %.2f +%d, after a lost chase" % [Engine.get_physics_frames(), person.name, middle.x,
			middle.y, Engine.get_physics_frames() - lost_frame])
	_count(Time.get_ticks_usec() - start)
	return at


## `person` has taken his one look after a lost chase (camp_person.gd `_after_look`): he's done.
func looked_after(person: Node) -> void:
	_drop_chaser(person)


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
	_spot_reach.clear()
	for node in get_tree().get_nodes_in_group("hide_spot"):
		var spot := node as HideSpot
		if spot == null or spot.closed or not spot.monitoring or spot.needs_sneak:
			continue
		var middle := Vector2(spot.global_position.x, spot.global_position.z)
		var number := _spots.size()
		_spots.append(middle)
		_spot_reach.append(_spot_radius(spot) + SPOT_MARGIN)
		for i in map.cells_within(middle, _spot_reach[number]):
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


## Of `men`, the one with the shortest walk to `spot` (`walk_length`); a tie, within a centimetre, to the first of them
## in the camp's order of its people (the camper, the low-poly man, the keeper). Null if there are none.
func _shortest_walk(men: Array, spot: Vector2) -> CampPerson:
	var best: CampPerson = null
	var shortest := INF
	for man: CampPerson in men:
		var length := walk_length(man, spot)
		if length < shortest - 0.01:
			best = man
			shortest = length
	return best


## A man taken off his lead by anything but its end (a fright, a call to look elsewhere): it's his no longer, and it
## waits, as one nobody was sent to, for its spot to be seen or LEAD_KEEP to pass.
func _check_men() -> void:
	for lead in leads:
		if lead.man and not (lead.man as CampPerson).on_lead():
			lead.man = null
	# A man who lost him in a chase taken off his look by anything but its end (a noise, a fright): he's done with it.
	for k in range(chasers.size() - 1, -1, -1):
		if not (chasers[k] as CampPerson).after_chase():
			_drop_chaser(chasers[k])


## `person`'s done with his look after a lost chase, or won't take one. Once they all are, the lost chase is over.
func _drop_chaser(person: Node) -> void:
	chasers.erase(person)
	if chasers.is_empty():
		looks.clear()
		lost_at = Vector2.INF


## Marks every cell that holds some chance and `person` would see him standing in: rays only for those (`in_view`),
## all on one ray query (`sees_cells`).
func _clear_seen_by(person: CampPerson) -> void:
	var cells := in_view(person)
	var seen := sees_cells(person, cells)
	for k in cells.size():
		if seen[k] != 0:
			_seen_mark[cells[k]] = 1
			_seen.append(cells[k])


## The cells `person` clears from (`_clear_seen_by`): open and holding some chance, not seen yet in this update unless
## `seen_too`, their middles within the furthest they see (`most_sight`, as map.cells_within() counts it) and within
## CONE_SLACK of their cone, or under their eyes; cells further round sees_cell() would turn down. Since 12 Dec 2026
## only the box round that slice of their reach is looked through, not the whole circle: an alarmed camper's reach,
## ALERT_SIGHT, holds some 920 open cells, and going through them all took 0.9 to 1.5 ms.
func in_view(person: CampPerson, seen_too := false) -> PackedInt32Array:
	var found := PackedInt32Array()
	var eyes := person.eyes
	if eyes.blind:
		return found
	var from := Vector2(eyes.global_position.x, eyes.global_position.z)
	var ahead := Vector2(-eyes.global_basis.z.x, -eyes.global_basis.z.z)
	if ahead.length_squared() < 1e-6:
		return found
	ahead = ahead.normalized()
	var half := deg_to_rad(minf(eyes.angle * 0.5 + CONE_SLACK, 180.0))
	var wide := cos(half)
	var reach := person.most_sight()
	# The box round the slice: its tip, the ends of its two sides, and the arc's furthest along x and z, where it has them.
	var turn := ahead.angle()
	var ends: Array[Vector2] = [from + Vector2.from_angle(turn - half) * reach,
		from + Vector2.from_angle(turn + half) * reach]
	for k in 4:
		if absf(angle_difference(turn, k * PI * 0.5)) <= half:
			ends.append(from + Vector2.from_angle(k * PI * 0.5) * reach)
	var low := from
	var high := from
	for end in ends:
		low = low.min(end)
		high = high.max(end)
	var size := map.cell_size
	var corner := map.corner
	var columns := map.columns
	var first := Vector2i(maxi(floori((low.x - BOX_SLACK - corner.x) / size), 0),
		maxi(floori((low.y - BOX_SLACK - corner.y) / size), 0))
	var last := Vector2i(mini(floori((high.x + BOX_SLACK - corner.x) / size), columns - 1),
		mini(floori((high.y + BOX_SLACK - corner.y) / size), map.rows - 1))
	var walls := map.walls
	var chance := map.chance
	var furthest := reach * reach + 1e-9
	for row in range(first.y, last.y + 1):
		for column in range(first.x, last.x + 1):
			var i := row * columns + column
			if walls[i] != 0 or chance[i] <= 0.0 or not seen_too and _seen_mark[i] != 0:
				continue
			# As map.centre(i), step for step, so the same cells pass as through map.cells_within().
			var to := corner + Vector2(column + 0.5, row + 0.5) * size - from
			if to.length_squared() > furthest:
				continue
			var distance := to.length()
			if distance > 0.06 and ahead.dot(to) < wide * distance:
				continue
			found.append(i)
	return found


## sees_cell() for each of `cells`, all on one ray query (vision_cone.gd `sees_points`): 1 where `person` would see
## him standing in its middle, 0 where not.
func sees_cells(person: CampPerson, cells: PackedInt32Array, exclude: Array[RID] = []) -> PackedByteArray:
	var seen := PackedByteArray()
	seen.resize(cells.size())
	seen.fill(0)
	var eyes := person.eyes
	if eyes.blind or cells.is_empty():
		return seen
	if exclude.is_empty():
		exclude = _exclude_for(person)
	var body := Vector2(person.global_position.x, person.global_position.z)
	var asked := PackedInt32Array()
	var points := PackedVector3Array()
	var within := PackedFloat64Array()
	for k in cells.size():
		var spot := _spot_of[cells[k]]
		if spot >= 0 and body.distance_to(_spots[spot]) > PEEK:
			continue
		var middle := map.centre(cells[k])
		var at := Vector3(middle.x, 0.0, middle.y)
		asked.append(k)
		points.append(at)
		within.append(person.standing_sight(at))
	var sees := eyes.sees_points(points, within, exclude)
	for n in asked.size():
		seen[asked[n]] = sees[n]
	return seen


## What `person`'s sight passes through: themselves, and him.
func _exclude_for(person: CampPerson) -> Array[RID]:
	var exclude: Array[RID] = person.eyes.ignore.duplicate()
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player is CollisionObject3D:
		exclude.append((_player as CollisionObject3D).get_rid())
	return exclude


## The end of an update, after its last clearing: what they saw is wiped and the rest made to sum to 1 again; then
## the leads: the cells of each one's spot that were seen are crossed off it, and one nobody's on is done once they all
## are, or once LEAD_KEEP has passed since it was last heard. With none left, and no lost chase being looked into, the
## map sleeps. What they saw stays marked till the next update's clearing starts.
func _finish_update() -> void:
	map.clear(_seen)
	map.normalise()
	cleared = _seen.duplicate()
	var keep := roundi(LEAD_KEEP * Engine.physics_ticks_per_second)
	var now := Engine.get_physics_frames()
	for k in range(leads.size() - 1, -1, -1):
		var lead := leads[k]
		var unseen := PackedInt32Array()
		for i in lead.unseen:
			if _seen_mark[i] == 0:
				unseen.append(i)
		lead.unseen = unseen
		if lead.man == null and (now - lead.heard_frame >= keep or not lead.spot.is_empty() and unseen.is_empty()):
			leads.remove_at(k)
	if leads.is_empty() and chasers.is_empty():
		_sleep()


func _forget_seen() -> void:
	for i in _seen:
		_seen_mark[i] = 0
	_seen.clear()


func _sleep() -> void:
	awake = false
	_phase = 0
	_parts_done = 0
	chasers.clear()
	looks.clear()
	lost_at = Vector2.INF


## Counts `usec` of the map's work toward the physics tick it was done in (the brief's budget is a tick's), all of
## it, and the update's.
func _count(usec: int) -> void:
	var frame := Engine.get_physics_frames()
	if frame != tick_frame:
		tick_frame = frame
		tick_usec = 0
	tick_usec += usec
	spent_usec += usec
	worst_tick_usec = maxi(worst_tick_usec, tick_usec)
	_update_usec += usec
	_update_most = maxi(_update_most, tick_usec)

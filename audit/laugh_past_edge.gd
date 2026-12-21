extends SceneTree
## Assignment 10's audit, the author's choice (CHANGE-BRIEF.md section 6, "(a) Past the grid's edge"): a laugh just past
## the occupancy map's edge, which no Assignment 9 test makes. The camp's map is 50 x 50 cells of 0.75 m round (44, 4):
## x 25.25 to 62.75, z -14.75 to 22.75. Past it, the map puts the noise's chance "off the map", but `heard()` still
## sends a man. What he should do there was never written down.
##
## It measures; it doesn't decide whether what it sees is right (that's the author's call, CHANGE-BRIEF.md section 6).
## The real level at the developer menu's "free" point, the campers at their routines, the map asleep. For each side
## (the lane east, the trail west, the forest north) one laugh 1 m past the edge, where a free man at his routine is
## within earshot (8 m) and nobody sees the raccoon, then a control laugh 1 m inside the edge, heard by the same man.
## He's put there as a printed fixture, laughs with a real key press (Space), and is parked out of everyone's way.
## It reads only what the test contract allows: each camper's state, position and facing, `sent_log`, whether the map
## is awake, its leads, and its off-the-map share.
##   bash scripts/run-test.sh audit/laugh_past_edge.gd 60 600

const CampPerson := preload("res://scripts/camp_person.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")

const EDGE_LO := Vector2(25.25, -14.75)
const EDGE_HI := Vector2(62.75, 22.75)
const HEAR := 8.0
const MARGIN := 0.5
const PARK := Vector3(2.0, 0.5, -2.0)
const ROUTINE := [CampPerson.State.WORK, CampPerson.State.TEND, CampPerson.State.PITCH, CampPerson.State.HANG]
## How long each laugh is watched, at most.
const WATCH := 40.0

signal ticked
var level: Node
var camp: Node
var leads: Node
var player: Node3D
var _rows: Array[String] = []


func _initialize() -> void:
	var probe := Probe.new()
	probe.test = self
	probe.process_physics_priority = 1000
	root.add_child(probe)
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("Audit: a laugh just past the occupancy map's edge, %d physics ticks a second" % Engine.physics_ticks_per_second)
	_run()


class Probe extends Node:
	var test: Object

	func _physics_process(_delta: float) -> void:
		test.emit_signal("ticked")


func _run() -> void:
	await _wait(120)
	camp = level.get("campsite")
	leads = camp.leads
	player = level.get("player")
	_park()
	await _wait(240)
	for side: Array in [["the lane, east", Vector2(1, 0)], ["the trail, west", Vector2(-1, 0)],
			["the forest, north", Vector2(0, -1)], ["the forest, south", Vector2(0, 1)]]:
		await _calm()
		var pair := _spots(side[1])
		if pair.is_empty():
			_rows.append("%s: no spot 1 m past the edge within earshot (%.1f m) of a free man at his routine; the nearest "
				% [side[0], HEAR - MARGIN] + _nearest(side[1]))
			continue
		await _calm()
		var past := await _laugh(side[0] + ", 1 m past the edge", pair[0], pair[2])
		await _calm()
		var inside := await _laugh(side[0] + ", control 1 m inside", pair[1], pair[2])
		_rows.append(past)
		_rows.append(inside)
	print("")
	print("Audit results (measured, not judged):")
	for row in _rows:
		print("  " + row)
	print("RESULT: audit done (%d laughs measured)" % _rows.size())
	quit(0)


## For a side, a spot 1 m past the edge and its control 1 m inside, both within earshot of the same free man.
func _spots(out: Vector2) -> Array:
	var men: Array = camp.people.filter(func(p) -> bool: return p.role == "guy" and p.state in ROUTINE \
		and leads.free_for(p, true))
	var best := []
	var best_d := INF
	for t in range(0, 76):
		var past: Vector2
		var inside: Vector2
		if out.x != 0.0:
			var x := EDGE_HI.x + 1.0 if out.x > 0 else EDGE_LO.x - 1.0
			var z := EDGE_LO.y + 0.5 * t
			if z > EDGE_HI.y:
				break
			past = Vector2(x, z)
			inside = Vector2(x - 2.0 * out.x, z)
		else:
			var x := EDGE_LO.x + 0.5 * t
			if x > EDGE_HI.x:
				break
			var edge := EDGE_HI.y if out.y > 0 else EDGE_LO.y
			past = Vector2(x, edge + out.y)
			inside = Vector2(x, edge - out.y)
		if leads.map.cell_at(inside) < 0 or leads.map.walls[leads.map.cell_at(inside)] != 0:
			continue
		for man in men:
			var at := Vector2(man.global_position.x, man.global_position.z)
			var d := maxf(at.distance_to(past), at.distance_to(inside))
			if d <= HEAR - MARGIN and d < best_d:
				best_d = d
				best = [past, inside, man]
	return best


## How near any man at his routine comes to a spot 1 m past this side's edge, and where everyone stands.
func _nearest(out: Vector2) -> String:
	var best := INF
	var who := ""
	for p in camp.people:
		var at := Vector2(p.global_position.x, p.global_position.z)
		var d: float
		if out.x > 0:
			d = absf(EDGE_HI.x + 1.0 - at.x)
		elif out.x < 0:
			d = absf(at.x - (EDGE_LO.x - 1.0))
		elif out.y > 0:
			d = absf(EDGE_HI.y + 1.0 - at.y)
		else:
			d = absf(at.y - (EDGE_LO.y - 1.0))
		if p.role == "guy" and d < best:
			best = d
			who = "%s (%s) at (%.1f, %.1f)" % [p.name, CampPerson.State.keys()[p.state], at.x, at.y]
	return "man is %.1f m from it: %s" % [best, who]


func _laugh(what: String, spot: Vector2, near: Node) -> String:
	var at := Vector3(spot.x, 0.3, spot.y)
	var seen_before: float = camp.last_seen
	player.call("place", at)
	player.velocity = Vector3.ZERO
	await _wait(3)
	if camp.last_seen != seen_before:
		_park()
		return "%s (%.1f, %.1f): seen before he could laugh; not measured" % [what, spot.x, spot.y]
	var sent_before: int = leads.sent_log.size()
	var off_before: float = leads.map.off
	var start := Engine.get_physics_frames()
	_key(KEY_SPACE, true)
	await _wait(2)
	_key(KEY_SPACE, false)
	_park()
	var lead = null
	for l in leads.leads:
		if l.heard_frame >= start:
			lead = l
	var man: Node = lead.man if lead else null
	var off_after: float = leads.map.off
	var in_grid: bool = leads.map.cell_at(spot) >= 0
	if man == null:
		await _wait(60)
		return "%s (%.1f, %.1f), on the grid %s: a lead %s, nobody sent (sent_log +%d), off-map share %.2f -> %.2f" % [
			what, spot.x, spot.y, in_grid, lead != null, leads.sent_log.size() - sent_before, off_before, off_after]
	var closest := INF
	var looked_facing := INF
	var stopped_at := Vector2.INF
	var back := -1
	var lead_gone := -1
	var slept := -1
	var states := {}
	for i in roundi(WATCH * Engine.physics_ticks_per_second):
		await ticked
		var here := Vector2(man.global_position.x, man.global_position.z)
		closest = minf(closest, here.distance_to(spot))
		states[CampPerson.State.keys()[man.state]] = true
		if man.state == CampPerson.State.INVESTIGATE and man.velocity.length() < 0.05 and stopped_at == Vector2.INF \
				and here.distance_to(Vector2(man.global_position.x, man.global_position.z)) < 0.01 and i > 30:
			stopped_at = here
			var face := Vector2(man.global_basis.z.x, man.global_basis.z.z)
			looked_facing = rad_to_deg(absf(face.angle_to(spot - here)))
		if lead_gone < 0 and not leads.leads.has(lead):
			lead_gone = i
		if slept < 0 and not leads.awake:
			slept = i
		if back < 0 and man.state in ROUTINE:
			back = i
		if back >= 0 and slept >= 0:
			break
	var tps := float(Engine.physics_ticks_per_second)
	return ("%s (%.1f, %.1f), on the grid %s, heard by %s %.1f m off: %s sent; off-map share %.2f -> %.2f; closest he came "
		+ "%.2f m%s; facing %s off the laugh as he stood looking; states %s; the lead gone %s s on; the map asleep %s s on; "
		+ "back at his routine %s s on") % [what, spot.x, spot.y, in_grid, near.name,
		Vector2(near.global_position.x, near.global_position.z).distance_to(spot), man.name, off_before, off_after,
		closest, " (a stop at (%.1f, %.1f))" % [stopped_at.x, stopped_at.y] if stopped_at != Vector2.INF else "",
		"%.0f deg" % looked_facing if looked_facing != INF else "-", ", ".join(states.keys()),
		"%.1f" % (lead_gone / tps) if lead_gone >= 0 else "not", "%.1f" % (slept / tps) if slept >= 0 else "not",
		"%.1f" % (back / tps) if back >= 0 else "not"]


func _calm() -> void:
	_park()
	for i in roundi(90.0 * Engine.physics_ticks_per_second):
		if not leads.awake and leads.leads.is_empty() and camp.people.all(func(p) -> bool: return p.state in ROUTINE):
			return
		await ticked


func _park() -> void:
	player.call("place", PARK)
	player.velocity = Vector3.ZERO


func _key(key: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = key
	ev.physical_keycode = key
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _wait(n: int) -> void:
	for i in n:
		await ticked

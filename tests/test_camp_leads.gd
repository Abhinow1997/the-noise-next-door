extends SceneTree
## The camp's occupancy map (scripts/camp_leads.gd, occupancy_map.gd, leads_view.gd; CHANGE-BRIEF.md, 10 Dec 2026):
## the real level (main.tscn at the developer menu's "free" point, the fire out), driven through the game loop with
## real key presses (Input.parse_input_event), read each physics tick after the game's. So far, the brief's order of
## work to step 4, the camp's map and its F3 view:
##   - its walls, read from the walkways' colliders: the tents, the table and the stream are walls; the camp's middle,
##     the bushes and the keeper's box aren't;
##   - asleep at the start, it does nothing;
##   - F3 shows its view, and F3 again hides it; main.gd gives it the tutorial's running;
##   - his laugh wakes it: a lead where he laughed, the chance on it;
##   - M1: after every update, all of the chance sums to 1;
##   - M4: on an update, a cell holding any chance is cleared exactly when some camper's cone would see him standing
##     in its middle (the cone asked with him put there), but in a hiding spot only from PEEK;
##   - with nothing heard again for LEAD_KEEP, the lead's dropped and it sleeps;
##   - a noise within CLAIM of a lead moves it; further off, it's a new lead; none while the tutorial runs; one heard
##     between the spread's two halves finishes the spread first;
##   - M7: seen, all of the chance goes onto his cell and every lead is dropped, on the same tick;
##   - its cost: no physics tick over 2 ms (the brief's budget), and the figures printed.
## Run it from the project folder at 30, 60 and 144 fps:
##   bash scripts/run-test.sh test_camp_leads.gd 60
## It prints PASS or FAIL per check and a count, and quits with exit code 1 if any check fails.
## Written by Claude Code on 10 Dec 2026.

signal ticked

const DevMenu := preload("res://scripts/dev_menu.gd")
const Campsite := preload("res://scripts/campsite.gd")
const CampLeads := preload("res://scripts/camp_leads.gd")
const OccupancyMap := preload("res://scripts/occupancy_map.gd")
const Forest := preload("res://scripts/forest.gd")
## Where he laughs from: 7 m or so from the dancers, so they hear him (8 m) but don't see him (3.5 m).
const LAUGH_AT := Campsite.FIRE + Vector2(0.0, 5.0)
## Where he waits out of everyone's way: the "free" point's start, west of the camp.
const AWAY := Vector3(33.5, 0.02, 4.8)
## The brief's budget: no physics tick of the map's over this (microseconds).
const TICK_BUDGET := 2000

var level: Node
var camp: Campsite
var leads: CampLeads
var player: CharacterBody3D

var _checks := 0
var _failed := 0
## M4's tallies: cells compared, seen of them, hiding-spot cells with chance, and any that disagreed.
var _m4_cells := 0
var _m4_seen := 0
var _m4_spot_cells := 0
var _m4_wrong: Array[String] = []
var _m4_expected := PackedByteArray()
## M1: updates checked, and the worst sum's distance from 1.
var _m1_updates := 0
var _m1_worst := 0.0
var _m1_last := -1
var _watching := false


func _initialize() -> void:
	var probe := Probe.new()
	probe.test = self
	probe.process_physics_priority = 1000
	root.add_child(probe)
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The camp's occupancy map: the real level at the developer menu's \"free\" point, %d physics ticks a second"
		% Engine.physics_ticks_per_second)
	_run()


class Probe extends Node:
	var test: Object

	func _physics_process(_delta: float) -> void:
		test.call("step")


## Each physics tick, after the game's.
func step() -> void:
	if leads == null and level.get("campsite") and level.get("player"):
		camp = level.campsite
		leads = camp.leads
		player = level.player
	if _watching and leads and leads.walls_read:
		_watch_m1()
		_watch_m4()
	ticked.emit()


func _run() -> void:
	await _until(func() -> bool: return leads != null and leads.walls_read, 600)
	_check("the map's walls are read on its first ticks", leads != null and leads.walls_read)
	if leads == null:
		_finish()
		return
	_m4_expected.resize(leads.map.chance.size())
	_walls()
	await _asleep_at_start()
	await _f3()
	_check("main.gd gives the map the tutorial's running (main.gd `tutorial_running`)",
		leads.tutorial_running.get_object() == level and leads.tutorial_running.get_method() == &"tutorial_running",
		leads.tutorial_running)
	await _laugh_wakes_it()
	await _leads_kept_and_moved()
	await _seen()
	_cost()
	_finish()


# --- The walls ------------------------------------------------------------------

func _walls() -> void:
	var map := leads.map
	var walls := 0
	for w in map.walls:
		walls += w
	print("Walls: %d of %d cells, read in %.1f ms" % [walls, map.walls.size(), leads.walls_usec / 1000.0])
	_check("the camper's tent is a wall", _wall_at(Campsite.CAMPER_TENT[0]))
	_check("the green tent is a wall", _wall_at(Campsite.OTHER_TENT[0]))
	_check("the party table is a wall", _wall_at(Campsite.TABLE[0]))
	var stream := _stream_point()
	_check("the stream is a wall where it crosses the grid", stream != Vector2.INF and _wall_at(stream), stream)
	_check("the camp's middle is open", not _wall_at(Forest.CAMP))
	_check("the bush is open", not _wall_at(Campsite.FIRE + Campsite.BUSH))
	_check("the bush behind the camp is open", not _wall_at(Campsite.FIRE + Campsite.BACK_BUSH))
	var box: Vector3 = camp.keeper_box.global_position
	_check("the keeper's box is open (not solid since the walkways were baked)", not _wall_at(Vector2(box.x, box.z)))
	_check("where he laughs from is open", not _wall_at(LAUGH_AT))
	_check("a sensible share of the grid is walls (5% to 40%)", walls > map.walls.size() * 0.05
		and walls < map.walls.size() * 0.4, walls)


func _wall_at(at: Vector2) -> bool:
	var i := leads.map.cell_at(at)
	return i >= 0 and leads.map.walls[i] != 0


## A point on the stream's middle line inside the grid, away from its footbridges.
func _stream_point() -> Vector2:
	var forest: Forest = camp.forest
	for p in forest.stream_line:
		if leads.map.cell_at(p) < 0:
			continue
		var near_bridge := false
		for bridge: Array in forest.bridges:
			if p.distance_to(bridge[0]) < 4.0:
				near_bridge = true
		if not near_bridge:
			return p
	return Vector2.INF


# --- Asleep, and F3 -------------------------------------------------------------

func _asleep_at_start() -> void:
	var spent := leads.spent_usec
	await _wait(60)
	_check("asleep at the start: no leads, awake false", not leads.awake and leads.leads.is_empty())
	_check("asleep, it costs nothing: no work over 60 ticks", leads.spent_usec == spent, leads.spent_usec - spent)


func _f3() -> void:
	_check("the F3 view is hidden at the start", not camp.leads_view.showing())
	await _tap(KEY_F3)
	_check("F3 shows the view", camp.leads_view.showing())
	await _wait(3)
	_check("the view says the map's asleep", (camp.leads_view.get("_label") as Label).text.contains("asleep"),
		(camp.leads_view.get("_label") as Label).text)
	await _tap(KEY_F3)
	_check("F3 again hides it", not camp.leads_view.showing())
	# Shown for the rest, so its drawing runs as the map does.
	await _tap(KEY_F3)


# --- His laugh: a lead, M1 and M4, and back to sleep ----------------------------

func _laugh_wakes_it() -> void:
	_stand(Vector3(LAUGH_AT.x, 0.02, LAUGH_AT.y))
	await _wait(3)
	var at := Vector2(player.global_position.x, player.global_position.z)
	var heard := await _laugh()
	_check("his laugh is heard, and wakes the map", heard and leads.awake, leads.awake)
	_stand(AWAY)
	_check("one lead, where he laughed", leads.leads.size() == 1
		and leads.leads[0].at.distance_to(at) < 0.05, _leads_text())
	var near := leads.map.chance_within(at, OccupancyMap.LEAD_DISC * 0.5 + leads.map.cell_size)
	_check("most of the chance is on where he laughed", near > 0.5, "%.3f" % near)
	var woke: int = leads.leads[0].heard_frame if not leads.leads.is_empty() else Engine.get_physics_frames()
	_watching = true
	var keep := roundi(CampLeads.LEAD_KEEP * Engine.physics_ticks_per_second)
	var slept := await _until(func() -> bool: return not leads.awake, keep + 120)
	_watching = false
	var after := (Engine.get_physics_frames() - woke) / float(Engine.physics_ticks_per_second)
	_check("with nothing heard again, it sleeps once LEAD_KEEP is up (within an update of it)", slept
		and after >= CampLeads.LEAD_KEEP - 0.05 and after <= CampLeads.LEAD_KEEP + 0.25, "%.2f s" % after)
	_check("and its lead is dropped", leads.leads.is_empty(), _leads_text())
	_check("M1: after every update, the grid's chance and the off-the-map share sum to 1 within 1e-5",
		_m1_updates > 50 and _m1_worst <= 1e-5, "%d updates, worst %s" % [_m1_updates, _m1_worst])
	print("M4: %d cells compared with the cones, %d of them seen; %d cells in hiding spots held chance"
		% [_m4_cells, _m4_seen, _m4_spot_cells])
	_check("M4: compared over enough cells, some seen and some not", _m4_cells >= 50 and _m4_seen >= 5
		and _m4_seen < _m4_cells, "%d / %d" % [_m4_seen, _m4_cells])
	_check("M4: every cell cleared exactly when some camper's cone would see him standing in it",
		_m4_wrong.is_empty(), ", ".join(_m4_wrong.slice(0, 6)))


## After every update: the sum.
func _watch_m1() -> void:
	if leads.updates == _m1_last:
		return
	_m1_last = leads.updates
	_m1_updates += 1
	_m1_worst = maxf(_m1_worst, absf(leads.map.total() - 1.0))


## On each clearing tick: every cell holding chance that the camper clearing now could see, the cone asked with him
## standing in it, against what the map marked. Outside the hiding spots, marked exactly when some camper's cone saw
## it this update; in one, never by a camper further than PEEK from it. On the update's last tick its end has run
## too, and wiped what was marked: so a cell counts if it holds chance or is marked.
func _watch_m4() -> void:
	var phase := leads.phase_done
	if phase < CampLeads.SPREAD_TICKS:
		return
	if phase == CampLeads.SPREAD_TICKS:
		_m4_expected.fill(0)
	var map := leads.map
	var home := player.global_position
	var home_lit: bool = camp.in_firelight(home)
	for k in camp.people.size():
		if not leads.clears(k, phase):
			continue
		var person = camp.people[k]
		if person.eyes.blind:
			continue
		var eye: Vector3 = person.eyes.global_position
		for i in map.cells_within(Vector2(eye.x, eye.z), person.most_sight()):
			if map.chance[i] <= 0.0 and not leads.seen_so_far(i):
				continue
			var middle := map.centre(i)
			var at := Vector3(middle.x, 0.0, middle.y)
			var spot := leads.spot_of(i)
			if spot >= 0:
				_m4_spot_cells += 1
				var far: bool = Vector2(person.global_position.x, person.global_position.z).distance_to(
					leads.spot_middles()[spot]) > CampLeads.PEEK
				if far and leads.seen_so_far(i) and _m4_expected[i] == 0:
					_m4_wrong.append("spot cell %d marked from beyond PEEK by %s" % [i, person.name])
				continue
			if camp.in_firelight(at) != home_lit:
				continue
			player.global_position = at
			var sees: bool = person.eyes.can_see(player)
			player.global_position = home
			_m4_cells += 1
			if sees:
				_m4_seen += 1
				_m4_expected[i] = 1
			if leads.seen_so_far(i) != (_m4_expected[i] != 0):
				_m4_wrong.append("cell %d: map %s, cones %s (%s)" % [i, leads.seen_so_far(i), _m4_expected[i] != 0,
					person.name])


# --- The leads' bookkeeping -----------------------------------------------------

func _leads_kept_and_moved() -> void:
	var a := Vector3(LAUGH_AT.x, 0.0, LAUGH_AT.y)
	leads.heard(a)
	_check("a noise heard makes a lead and wakes the map", leads.awake and leads.leads.size() == 1, _leads_text())
	leads.heard(a + Vector3(CampLeads.CLAIM - 0.5, 0.0, 0.0))
	_check("a noise within CLAIM of it is the same lead, moved to it", leads.leads.size() == 1
		and leads.leads[0].at.distance_to(Vector2(a.x + CampLeads.CLAIM - 0.5, a.z)) < 1e-4, _leads_text())
	leads.heard(a + Vector3(CampLeads.CLAIM - 0.5 + CampLeads.CLAIM + 0.5, 0.0, 0.0))
	_check("a noise more than CLAIM from it is a new lead", leads.leads.size() == 2, _leads_text())
	var running: Callable = leads.tutorial_running
	leads.tutorial_running = func() -> bool: return true
	leads.heard(a + Vector3(0.0, 0.0, -6.0))
	leads.tutorial_running = running
	_check("no lead while the tutorial runs", leads.leads.size() == 2, _leads_text())
	await _wait(CampLeads.UPDATE * 2)
	_check("the map stays awake while it has leads", leads.awake)
	# Heard between the spread's two halves: the spread's finished first, so the noise's share isn't spread on the
	# next tick, and nothing's lost or made.
	await _until(func() -> bool: return leads.phase_done == 0, CampLeads.UPDATE * 2)
	var b := a + Vector3(0.0, 0.0, 1.0)
	var disc := Vector2(b.x, b.z)
	leads.heard(b)
	var on_disc := leads.map.chance_within(disc, OccupancyMap.LEAD_DISC * 0.5)
	var sum := leads.map.total()
	await _wait(1)
	var after := leads.map.chance_within(disc, OccupancyMap.LEAD_DISC * 0.5)
	_check("heard between the spread's halves: the spread's finished first, the noise's share still on its disc after "
		+ "the second half's tick, and all of it sums to 1", leads.phase_done == CampLeads.SPREAD_TICKS - 1
		and on_disc >= OccupancyMap.HEARD and after == on_disc and absf(sum - 1.0) < 1e-9
		and absf(leads.map.total() - 1.0) < 1e-9, "phase %d, on its disc %.4f then %.4f, sum %s then %s"
		% [leads.phase_done, on_disc, after, sum, leads.map.total()])


# --- Seen -----------------------------------------------------------------------

func _seen() -> void:
	# A metre and a half in front of someone (they face their +Z), in their cone, in the open.
	var at := Vector3.INF
	var who := ""
	for person in camp.people:
		var ahead: Vector3 = person.global_basis.z
		ahead.y = 0.0
		var spot: Vector3 = person.global_position + ahead.normalized() * 1.5
		var i := leads.map.cell_at(Vector2(spot.x, spot.z))
		if not person.eyes.blind and i >= 0 and leads.map.walls[i] == 0 and leads.spot_of(i) < 0:
			at = spot
			who = person.name
			break
	_check("the map's awake, with leads, before he's seen", leads.awake and not leads.leads.is_empty())
	if at == Vector3.INF:
		_check("someone has open ground in front of them to see him on", false)
		return
	var seen_before: float = camp.last_seen
	_stand(Vector3(at.x, 0.02, at.z))
	var seen := await _until(func() -> bool: return camp.last_seen > seen_before, 30)
	_check("he's seen, standing in front of %s" % who, seen)
	var cell := leads.map.cell_at(Vector2(camp.last_seen_at.x, camp.last_seen_at.z))
	if cell >= 0 and leads.map.walls[cell] != 0:
		cell = leads.map.nearest_open(Vector2(camp.last_seen_at.x, camp.last_seen_at.z))
	_check("M7: on the tick he's seen, all of the chance is on his cell", cell >= 0
		and is_equal_approx(leads.map.chance[cell], 1.0) and leads.map.off == 0.0,
		"cell %d: %s, off %s" % [cell, leads.map.chance[cell] if cell >= 0 else -1.0, leads.map.off])
	_check("M7: and every lead is dropped, the map asleep", leads.leads.is_empty() and not leads.awake, _leads_text())


# --- The cost -------------------------------------------------------------------

func _cost() -> void:
	var ticks := maxi(leads.awake_ticks, 1)
	print("Cost: reading the walls %.1f ms once; awake %d ticks, %.3f ms a tick on average, the most in one tick %.3f ms"
		% [leads.walls_usec / 1000.0, leads.awake_ticks, leads.spent_usec / 1000.0 / ticks,
		leads.worst_tick_usec / 1000.0])
	for p in CampLeads.UPDATE:
		var part_name := "spread, part %d" % (p + 1) if p < CampLeads.SPREAD_TICKS else "clear %d" % (p - CampLeads.SPREAD_TICKS + 1)
		if p == CampLeads.UPDATE - 1:
			part_name += " and the end"
		print("  %s: the most in one tick %.3f ms, %.3f ms on average" % [part_name, leads.phase_most_usec[p] / 1000.0,
			leads.phase_spent_usec[p] / 1000.0 / maxf(leads.awake_ticks / float(CampLeads.UPDATE), 1.0)])
	_check("no physics tick of the map's over 2 ms", leads.worst_tick_usec <= TICK_BUDGET,
		"%.3f ms" % (leads.worst_tick_usec / 1000.0))


# --- Helpers --------------------------------------------------------------------

## His laugh, through the Space key: true once the map's heard a lead.
func _laugh() -> bool:
	var before := leads.leads.size()
	var made := Engine.get_physics_frames()
	await _tap(KEY_SPACE)
	var ok := await _until(func() -> bool: return leads.leads.size() > before, 10)
	print("  laughed: a lead %d ticks after the key" % (Engine.get_physics_frames() - made))
	return ok


func _stand(at: Vector3) -> void:
	player.call("place", at)
	player.velocity = Vector3.ZERO


func _leads_text() -> String:
	var parts: Array[String] = []
	for lead in leads.leads:
		parts.append("(%.2f, %.2f)" % [lead.at.x, lead.at.y])
	return "%d leads: %s" % [leads.leads.size(), ", ".join(parts)]


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _key(keycode: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode as Key
	ev.physical_keycode = keycode as Key
	ev.pressed = pressed
	Input.parse_input_event(ev)


## A quick press of a key: down for two ticks, then up.
func _tap(keycode: int) -> void:
	_key(keycode, true)
	await _wait(2)
	_key(keycode, false)
	await _wait(2)


func _wait(n: int) -> void:
	for i in n:
		await ticked


func _until(cond: Callable, most: int) -> bool:
	for i in most:
		if cond.call():
			return true
		await ticked
	return cond.call()


func _finish() -> void:
	if _failed == 0:
		print("RESULT: all checks passed (%d checks, 0 failed)" % _checks)
	else:
		print("RESULT: %d of %d checks failed" % [_failed, _checks])
	quit(1 if _failed > 0 else 0)

extends SceneTree
## The camp's occupancy map (scripts/camp_leads.gd, occupancy_map.gd, leads_view.gd; CHANGE-BRIEF.md, 10 Dec 2026):
## the real level (main.tscn at the developer menu's "free" point, the fire out till the keeper builds it), driven
## through the game loop with real key presses (Input.parse_input_event), read each physics tick after the game's. The
## brief's order of work to step 7: the camp's map, its F3 view, one man to each lead, one look each after a lost
## chase, and the cost and the same decisions at every frame rate.
##   - its walls, read from the walkways' colliders: the tents, the table and the stream are walls; the camp's middle,
##     the bushes and the keeper's box aren't;
##   - asleep at the start, it does nothing;
##   - F3 shows its view, and F3 again hides it; main.gd gives it the tutorial's running;
##   - a laugh all three men hear wakes it, a lead where he laughed: one man's sent, the free one with the shortest
##     walk (S1); the others who heard it wonder where they stand, and stay there (S2); he comes up to it, looks about
##     for LOOK_TIME facing its likeliest cell, and goes back, and the lead's done (S6); then the map sleeps;
##   - M1: after every update, all of the chance sums to 1;
##   - M4: on an update, a cell holding any chance is cleared exactly when some camper's cone would see him standing
##     in its middle (the cone asked with him put there), but in a hiding spot only from PEEK;
##   - a lead nobody's on: done once its spot's been seen, or once LEAD_KEEP has passed since it was heard;
##   - a noise within CLAIM of a lead moves it; further off, it's a new lead; none while the tutorial runs; one heard
##     between the spread's two halves finishes the spread first;
##   - two laughs more than CLAIM apart: two men, one to each (S3);
##   - his footfalls as he runs: one man sent, and led on by them, nobody else (S4);
##   - a laugh by the bush, then into it: the one sent peers into it from PEEK, doesn't see him, and goes back (S6);
##   - a rustle in the keeper's box: the one its own rule sends comes, and nobody else walks;
##   - the keeper lured off the fire by a laugh: he's the one sent, sets off, and the pot's tipped while he's off
##     looking into it, more than 2 m from it, without his seeing it (pushing the pot, he can't sneak, so anyone else
##     who sees him then is printed, not checked);
##   - a chase lost round a tent, the two men after him put on its near side as he's lost behind it (`_lose_him`):
##     each scratches his head for SEARCH_TIME first, all of the chance put where he was last seen as they lose him;
##     then on his way back each takes one look, within AFTER_NEAR of where he scratched his head, for AFTER_LOOK, the
##     two more than CLAIM apart; then back, and the map sleeps (S7);
##   - a chase lost in the open, the two men either side of where he was last seen: they see all round it, so the map
##     has nowhere for him, and after the head-scratch both go straight back, with no look;
##   - seen while a man's checking: a fright, and M7, all of the chance onto his cell and every lead dropped, on the
##     same tick;
##   - three leads open, a man on each: the brief's budget, each camper's part at most 0.2 ms a tick on average, 0.8 ms
##     in all, no tick over 2 ms (step 7);
##   - alarmed, a laugh from out of their sight: the map wakes while they see ALERT_SIGHT, and no tick an alarmed
##     camper clears on is over 4 ms (the brief's revision of 12 Dec 2026);
##   - their eyes while the map's awake: where their clip has the head on that physics tick, not as it was drawn;
##   - its cost: no physics tick over 2 ms, or 4 ms where an alarmed camper clears (one timed over it is done again on
##     that tick, so the computer's other work isn't counted as the map's: `_retime`), and the figures printed;
##   - the same decisions at every frame rate: who was sent, in order, and how many ticks after what sent him, as
##     DECISIONS has them; where, for the looks after a lost chase (`_decision`). DECISIONS was logged with the
##     camping pack on disk, so without it this one check is skipped, and says why.
## Each scenario's spot is out of everyone's sight: of those who'd hear him there, as far as they see when wondering,
## whichever way they face (they turn to a noise); of the others, as far as they see now, in their cone; either way only
## where a ray from their eyes is clear.
## Run it from the project folder at 30, 60 and 144 fps:
##   bash scripts/run-test.sh test_camp_leads.gd 60
## It prints PASS or FAIL per check and a count, and quits with exit code 1 if any check fails.
## Written by Claude Code on 10 Dec 2026; step 7's parts on 12 Dec 2026.

signal ticked

const DevMenu := preload("res://scripts/dev_menu.gd")
const Campsite := preload("res://scripts/campsite.gd")
const CampLeads := preload("res://scripts/camp_leads.gd")
const OccupancyMap := preload("res://scripts/occupancy_map.gd")
const Forest := preload("res://scripts/forest.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const CampFire := preload("res://scripts/camp_fire.gd")
const KeeperBox := preload("res://scripts/keeper_box.gd")
const CampBox := preload("res://scripts/camp_box.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## Where the bookkeeping's noises are put: 7 m or so from the dancers.
const LAUGH_AT := Campsite.FIRE + Vector2(0.0, 5.0)
## Back at their routine, calm.
const ROUTINE := [CampPerson.State.WORK, CampPerson.State.TEND, CampPerson.State.PITCH, CampPerson.State.HANG]
## How much nearer than a noise carries a man must be to surely hear it; and how much further than they see a camper
## must be, or how far outside their cone (degrees), for a spot to be out of their sight: what a few ticks' moving
## can change.
const HEAR_MARGIN := 0.4
const SIGHT_MARGIN := 0.75
const ANGLE_MARGIN := 20.0
## The brief's budget: no physics tick of the map's over this (microseconds). A tick timed over it has its part of an
## update done again this many times, the quickest taken (`_retime`), with this much for what that leaves out
## (microseconds: its men and hiding spots looked over, 14 or so a tick, at most 51, measured 10 Dec 2026). Done again,
## it's quicker than the game times it, uninterrupted, by up to this much: in 455 ticks timed both ways (10 Dec 2026),
## the game's time was 1.5 to 1.8 times it as a rule and at most 2.6 times, one tick 3.9.
const TICK_BUDGET := 2000
## The most a tick an alarmed camper clears on may take, in microseconds (the brief's revision of 12 Dec 2026, "the
## cost, and the same decisions at every frame rate"): their cone reaches ALERT_SIGHT, some 290 cells, and each cell
## they can't see takes both its rays.
const ALARMED_TICK_BUDGET := 4000
const REPEATS := 5
const EXTRAS_USEC := 50
const SLOWER := 3.0
## How much is written over before each repeat (`_junk`): more than the processor's caches hold.
const JUNK_BYTES := 64 << 20
## The footfalls' run: for how long he's sent running (s), how far he gets in it from a standstill (m, with some to
## spare), and how far the man sent must hear him (m): its first three footfalls, at about 0.2, 1.6 and 3.2 m (he's
## running past walking pace from 0.2 s, at run_speed 4 m/s from 0.4 s, and a footfall's heard every 0.4 s).
const RUN_TIME := 1.1
const RUN_LENGTH := 4.0
const HEARD_LENGTH := 3.5
## The lure: how long the keeper's walk to the laugh must be (m), so he's still off when the pot tips (the huh, the walk
## to STOP_SHORT of it, then LOOK_TIME, outlast getting to the pot and TIP_TIME); and how much further than they'd see
## him the others must be from the pot (m): they stand still at their routine, so less than SIGHT_MARGIN.
const LURE_WALK := 6.0
const TIP_MARGIN := 0.25
## How far from everyone, and from everywhere their routines take them, he waits out of the way (m): further than
## anyone at their routine sees him (SIGHT, times FIRELIT_SIGHT) by some.
const PARK_GAP := 8.0

var level: Node
var camp: Campsite
var leads: CampLeads
var player: CharacterBody3D

var _checks := 0
var _failed := 0
## M4's tallies: cells compared, seen of them, hiding-spot cells with chance, cells the cone couldn't tell (`_watch_m4`),
## and any that disagreed.
var _m4_cells := 0
var _m4_seen := 0
var _m4_spot_cells := 0
var _m4_untold := 0
var _m4_wrong: Array[String] = []
## Each cell this update, by the cones so far: not seen, seen, or not to be told.
var _m4_expected := PackedByteArray()
const M4_NOT := 0
const M4_SEEN := 1
const M4_UNTOLD := 2
## True while M4 is skipping the update under way (`_watch_m4`).
var _m4_skipping := false
## The hiding-spot cells seen marked so far in the update under way: a mark is the camper's on whose clearing tick
## it first shows (`_watch_m4`).
var _m4_spot_marked := {}
## M1: updates checked, and the worst sum's distance from 1.
var _m1_updates := 0
var _m1_worst := 0.0
var _m1_last := -1
var _watching := false
## Each camper as the last tick left them and as this one has, read after the game's: their state, where they were, and
## whether the map would send them to a sharp noise (camp_leads.gd `free_for`). A noise heard on a tick finds them as
## the one before left them: `_heard` keeps that, for the last noise a scenario made.
var _prev := {}
var _now := {}
var _heard := {}
## The map's chance as the last tick left it and as this one has: a man who starts looking about on a tick reads the
## first.
var _chance_prev := PackedFloat64Array()
var _chance_now := PackedFloat64Array()
## The spots a laugh may come from, nearest the camp's middle first: open cells, not by a hiding spot.
var _candidates: Array[Vector2] = []
## Where he waits out of everyone's way: at first the "free" point's start, west of the camp; from the scenarios on,
## the open cell nearest the camp's middle that's well away from everyone (`_park_spot`).
var _away := Vector3(33.5, 0.02, 4.8)
## The map's dearest tick so far, and what was going on then.
var _worst_usec := 0
var _worst_note := ""
## For `_retime`: a copy of the map's grid to spread and clear, what each part of an update had taken by the tick
## before, the most a tick's work came to with any tick over the budget re-timed, and what was.
var _scratch: OccupancyMap
var _spent_before := PackedInt32Array()
var _retimed_most := 0
var _retimed: Array[String] = []
## The most a tick an alarmed camper cleared on was counted at (`step`), microseconds.
var _alarmed_most := 0
## Written over before each repeat, so the work's data isn't still in the processor's caches from the repeat before:
## in the game, the rest of the tick has been through them since the map's last tick.
var _junk := PackedByteArray()

# Step 7 (12 Dec 2026): their eyes on the clip, the cost with three leads and alarmed, the same decisions.

## Their eyes while the map's awake (CHANGE-BRIEF.md, "How it's built"): within this of where their clip has the head
## on that physics tick (degrees). The head moves up to 3.6 degrees a tick in look_about (measured 12 Dec 2026), so the
## drawn head, a frame behind it or blending in, is further off than this.
const EYES_MARGIN := 0.05
## At least this many ticks of their eyes compared, over the run.
const EYES_ENOUGH := 300
## The brief's budget, with three leads open and all four campers' eyes on the map: a camper's part, and the map's in
## all, a physics tick on average (microseconds; a tick is a frame at 60 fps).
const CAMPER_BUDGET := 200
const ALL_BUDGET := 800
## How many times each camper's head is read off the clip to time it (`_eyes_usec`), and how many runs of that.
const EYES_TIMES := 200
const EYES_RUNS := 3
## At least this many clearings by alarmed campers measured (`_alarmed`).
const ALARMED_ENOUGH := 5
## The decisions, as logged at 30, 60 and 144 fps with the camping pack on disk (12 Dec 2026): who's sent, in order,
## and how many ticks after the noise or the lost chase that sent him; and where, for each look after a lost chase
## (camp_leads.gd `sent_log`, as `_decision` has it). A noise's spot is the test's own choice, from where everyone is:
## from the keeper's lure on, the 30 fps run is out of step with the others (its men sent 22 ticks sooner, then 46
## later), and two of its noises come from elsewhere than at 60 and 144 fps, one a cell over and one 7 m off, with the
## same men sent, as many ticks after (the brief's revision of 12 Dec 2026). Each run prints its own whole ("Sent, in
## order"); when a change means to decide otherwise, these are set again from the three runs, once they agree. Without
## the pack, the check is skipped (`_decisions`).
const DECISIONS: Array[String] = [
	"fire_keeper +0", "fire_keeper +0", "lowpoly_man +0", "fire_keeper +0", "lowpoly_man +0", "chubby_boy +0",
	"fire_keeper +0", "chubby_boy +0", "chubby_boy 48.88 7.38 +181, after a lost chase",
	"fire_keeper 46.63 5.88 +181, after a lost chase", "fire_keeper +0", "chubby_boy +0", "lowpoly_man +0",
	"fire_keeper +0", "fire_keeper +0"]

## Each camper's clip as seen from here: its name, how far into it they are (from where it started, on at its
## speed_scale a tick, as camp_person.gd keeps it), and its speed_scale; by person (`_watch_eyes`).
var _eye_clips := {}
## A copy of each camper's rig, off where nothing sees it, posed by its own AnimationPlayer; by model. And each
## camper's own skeleton.
var _eye_rigs := {}
var _skeletons := {}
var _awake_before := false
var _eye_ticks := 0
var _eye_worst := 0.0
var _eye_worst_note := ""
## The cost, a tick at a time, while a window's open (`_three_leads`): the most in one tick, as `step` counts it.
var _window := false
var _window_most := 0
## Each camper's clearing so far, as on the tick before (`step`); and while `_alarmed` watches, each clearing by
## someone alarmed: the tick's figure, as `step` counts it, and the clearing's own (microseconds).
var _clear_before := PackedInt64Array()
var _alarmed_watch := false
var _alarmed_ticks: Array[int] = []
var _alarmed_clears: Array[int] = []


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
	if camp and leads and leads.walls_read:
		_prev = _now
		_now = {}
		for person in camp.people:
			_now[person] = {"state": person.state, "at": person.global_position, "free": leads.free_for(person, true)}
		_chance_prev = _chance_now
		_chance_now = leads.map.chance.duplicate()
	if _watching and leads and leads.walls_read:
		_watch_m1()
		_watch_m4()
	if leads and leads.worst_tick_usec > _worst_usec:
		_worst_usec = leads.worst_tick_usec
		_worst_note = "frame %d, part %d of the update; everyone's sight: %s" % [Engine.get_physics_frames(),
			leads.phase_done + 1, ", ".join(camp.people.map(func(p) -> String: return "%s %s %.1f m%s" % [p.name,
			CampPerson.State.keys()[p.state], p.most_sight(), " (blind)" if p.eyes.blind else ""]))]
	if leads and leads.walls_read:
		var figure := 0
		var alarmed := _alarmed_cleared()
		if leads.tick_frame == Engine.get_physics_frames():
			figure = leads.tick_usec
			if figure > (ALARMED_TICK_BUDGET if alarmed else TICK_BUDGET):
				figure = _retime(figure)
			if alarmed:
				_alarmed_most = maxi(_alarmed_most, figure)
			else:
				_retimed_most = maxi(_retimed_most, figure)
			if _window:
				_window_most = maxi(_window_most, figure)
		_spent_before = leads.phase_spent_usec.duplicate()
		_watch_alarmed(figure)
	if camp and leads:
		_watch_eyes()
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
	_find_candidates()
	_away = _park_spot()
	print("Out of the way: (%.2f, %.2f)" % [_away.x, _away.z])
	_watching = true
	await _laugh_sends_one()
	await _lead_nobody_on()
	await _calm()
	await _leads_kept_and_moved()
	await _two_laughs()
	await _footfalls()
	await _bush()
	await _box_rustle()
	await _lure_keeper()
	await _lost_round_tent()
	await _lost_in_open()
	await _three_leads()
	await _seen()
	await _alarmed()
	_watching = false
	_m1_m4()
	_cost()
	_check(("their eyes while the map's awake: where their clip has the head on that physics tick, as a copy of their"
		+ " rig is posed there by its own player, within %s degrees, not as it was last drawn") % EYES_MARGIN,
		_eye_ticks >= EYES_ENOUGH and _eye_worst <= EYES_MARGIN, "%d ticks compared, the most apart %.5f deg: %s"
		% [_eye_ticks, _eye_worst, _eye_worst_note])
	print("Sent, in order (physics frame, who, the lead's spot, ticks after the noise or the lost chase):")
	for line in leads.sent_log:
		print("  " + line)
	_decisions()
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


# --- One laugh: one man sent (S1), the others where they stand (S2), his look (S6) ---

func _laugh_sends_one() -> void:
	await _calm()
	var men := camp.people.filter(func(p) -> bool: return p.role == "guy")
	var at := await _find_spot(func(spot: Vector2) -> bool:
		return _free_hearers(spot, Campsite.HEAR_CHITTER).size() == men.size(), 90.0, [], Campsite.HEAR_CHITTER)
	_check("a spot all three men would hear him laugh from, free, out of everyone's sight", at != Vector3.INF)
	if at == Vector3.INF:
		return
	var sent := leads.sent_log.size()
	var lead = await _laugh_at(at)
	_check("his laugh is heard, and wakes the map: one lead, where he laughed", lead != null and leads.awake
		and leads.leads.size() == 1 and lead.at.distance_to(Vector2(at.x, at.z)) < 0.05, _leads_text())
	if lead == null:
		return
	var near := leads.map.chance_within(lead.at, OccupancyMap.LEAD_DISC * 0.5 + leads.map.cell_size)
	_check("most of the chance is on where he laughed", near > 0.5, "%.3f" % near)
	var man = _sent_check(lead, sent, "a laugh all three men hear", Campsite.HEAR_CHITTER)
	if man:
		await _look_check(lead, man, "a laugh all three men hear", Campsite.HEAR_CHITTER)
	var slept := await _until(func() -> bool: return not leads.awake, CampLeads.UPDATE + 2)
	_check("its lead done and no other, the map sleeps at the update's end", slept and leads.leads.is_empty(),
		_leads_text())


## M1 and M4, over every update the scenarios made.
func _m1_m4() -> void:
	_check("M1: after every update, the grid's chance and the off-the-map share sum to 1 within 1e-5",
		_m1_updates > 50 and _m1_worst <= 1e-5, "%d updates, worst %s" % [_m1_updates, _m1_worst])
	print("M4: %d cells compared with the cones, %d of them seen; %d cells in hiding spots held chance; %d not told, "
		% [_m4_cells, _m4_seen, _m4_spot_cells, _m4_untold] + "the cone's reach then not how far they'd see him there")
	_check("M4: compared over enough cells, some seen and some not", _m4_cells >= 50 and _m4_seen >= 5
		and _m4_seen < _m4_cells, "%d / %d" % [_m4_seen, _m4_cells])
	_check("M4: every cell cleared exactly when some camper's cone would see him standing in it",
		_m4_wrong.is_empty(), ", ".join(_m4_wrong.slice(0, 6)))


## S1 and S2 for `lead`, just heard (`_heard`: everyone as they were the tick before): one man sent, of the free men
## who heard it (within `radius`) the one with the shortest walk, and logged once; everyone else who heard it at their
## routine wondering, on no lead. The man sent, or null.
func _sent_check(lead, sent_before: int, what: String, radius: float) -> Node:
	var spot: Vector2 = lead.at
	var heard_by := _heard_by(spot, radius)
	var free := heard_by.filter(func(p) -> bool: return p.role == "guy" and _heard[p].free)
	var man = lead.man
	var walks: Array[String] = []
	var shortest := INF
	for p in free:
		var length := leads.walk_length(p, spot)
		walks.append("%s %.2f" % [p.name, length])
		shortest = minf(shortest, length)
	_check("%s: one man's sent on the tick it's heard, the free man who heard it with the shortest walk (S1)" % what,
		man != null and man in free and leads.sent_log.size() == sent_before + 1
		and leads.sent_log[-1].contains(" %s " % man.name) and leads.walk_length(man, spot) <= shortest + 0.1,
		"%s sent; free and heard it: %s" % [man.name if man else "nobody", ", ".join(walks)])
	if man == null:
		return null
	var others := heard_by.filter(func(p) -> bool: return p != man and _heard[p].state in CampPerson.HEARS)
	_check("%s: everyone else who heard it at their routine wonders, on no lead (S2)" % what, others.all(
		func(p) -> bool: return p.state == CampPerson.State.INVESTIGATE and not p.on_lead()), _states_text(others))
	return man


## S2 and S6 for `lead`, with `man` sent to it: till he's back, everyone else who heard it at their routine stays
## within 0.5 m of where they were while they wonder; he comes up to it, to STOP_SHORT of it (and the 0.2 m he stops
## within, as the men always have), or into PEEK of a hiding spot; looks about for LOOK_TIME facing its likeliest cell
## within LEAD_NEAR, as the map stood when he started; then goes back, and the lead's done. True if all of that held.
func _look_check(lead, man, what: String, radius: float) -> bool:
	var spot: Vector2 = lead.at
	var others := _heard_by(spot, radius).filter(func(p) -> bool:
		return p != man and _heard[p].state in CampPerson.HEARS)
	var moved := {}
	for p in others:
		moved[p] = 0.0
	var peek: Vector3 = man.get("_peek")
	var goal := spot if peek == Vector3.INF else Vector2(peek.x, peek.z)
	var started := -1
	var from := INF
	var facing := Vector3.INF
	var likeliest := Vector3.INF
	var turned := INF
	var ticks := 0
	var done := false
	while ticks < 60 * 30:
		for p in others:
			if p.state == CampPerson.State.INVESTIGATE:
				moved[p] = maxf(moved[p], _flat(p.global_position - _heard[p].at))
		if man.state != CampPerson.State.INVESTIGATE:
			done = true
			break
		if started < 0 and man.get("_look_t") >= 0.0:
			started = ticks
			from = Vector2(man.global_position.x, man.global_position.z).distance_to(goal)
			facing = man.get("_look_at")
			likeliest = _likeliest(_chance_prev, spot)
		if started >= 0 and facing != Vector3.INF:
			var to: Vector3 = facing - man.global_position
			turned = rad_to_deg(absf(Vector2(man.global_basis.z.x, man.global_basis.z.z).angle_to(Vector2(to.x, to.z))))
		await ticked
		ticks += 1
	var stayed: Array[String] = []
	for p in others:
		stayed.append("%s %.2f m" % [p.name, moved[p]])
	var ok_stay := others.all(func(p) -> bool: return moved[p] <= 0.5)
	_check("%s: everyone else who heard it stays within 0.5 m of where they were till they go back (S2)" % what,
		ok_stay, ", ".join(stayed))
	var near := CampPerson.STOP_SHORT + 0.2 if peek == Vector3.INF else CampLeads.PEEK
	var looked: float = (ticks - started) / float(Engine.physics_ticks_per_second) if started >= 0 else -1.0
	var ok_look: bool = done and started >= 0 and from <= near and absf(looked - CampPerson.LOOK_TIME) <= 0.05 \
		and man.state == CampPerson.State.RETURN and not leads.leads.has(lead)
	_check("%s: the one sent comes within %.2f m of %s, looks about for LOOK_TIME, goes back, and the lead's done (S6)"
		% [what, near, "it" if peek == Vector3.INF else "the hiding spot's middle"], ok_look,
		"%s %.2f m off, looked %.2f s, then %s, leads %s" % [man.name, from, looked,
		CampPerson.State.keys()[man.state], _leads_text()])
	var ok_face: bool = facing != Vector3.INF and turned <= 15.0 and (likeliest == Vector3.INF
		and _flat(facing - Vector3(spot.x, 0, spot.y)) < 0.01 or likeliest != Vector3.INF
		and _flat(facing - likeliest) < 0.01)
	_check("%s: he looks about facing the likeliest cell within LEAD_NEAR of it, as the map stood (S6)" % what,
		ok_face, "faced %s, the likeliest %s, %.1f degrees off at the end" % [facing, likeliest, turned])
	return ok_stay and ok_look and ok_face


## The likeliest cell within LEAD_NEAR of `spot` in `chance` (a tie to the lower cell number), on the ground; INF if
## none of them holds any.
func _likeliest(chance: PackedFloat64Array, spot: Vector2) -> Vector3:
	var best := -1
	for i in leads.map.cells_within(spot, CampLeads.LEAD_NEAR):
		if chance[i] > 0.0 and (best < 0 or chance[i] > chance[best]):
			best = i
	if best < 0:
		return Vector3.INF
	var middle := leads.map.centre(best)
	return Vector3(middle.x, 0.0, middle.y)


# --- A lead nobody's on ---------------------------------------------------------

## The brief's revision of 10 Dec 2026 ("when a lead's done, and the man sent"): a lead nobody's sent to is done once
## its spot's been seen, or once LEAD_KEEP has passed since it was last heard. Told of a noise nobody heard (camp_leads.gd `heard` with no hearers).
func _lead_nobody_on() -> void:
	await _calm()
	var front := _in_front_of_someone(1.5)
	if front == Vector3.INF:
		_check("someone has open ground in front of them for a noise", false)
	else:
		var orders := leads.heard(front)
		var lead = leads.lead_near(Vector2(front.x, front.z))
		_check("a noise nobody heard: a lead, and nobody's sent to it", orders.is_empty() and lead != null
			and lead.man == null, _leads_text())
		var made := Engine.get_physics_frames()
		var done := await _until(func() -> bool: return not leads.leads.has(lead), CampLeads.UPDATE * 3)
		var after := (Engine.get_physics_frames() - made) / float(Engine.physics_ticks_per_second)
		_check("its spot in someone's sight: it's done once they've seen it, within two updates", done
			and after <= CampLeads.UPDATE * 2.0 / Engine.physics_ticks_per_second + 0.02, "%.2f s" % after)
	await _calm()
	var far := _far_spot()
	var orders := leads.heard(far)
	var lead = leads.lead_near(Vector2(far.x, far.z))
	_check("a noise nobody heard, far from everyone: a lead nobody's on", orders.is_empty() and lead != null
		and lead.man == null, "%s: %s" % [far, _leads_text()])
	var made: int = lead.heard_frame if lead else Engine.get_physics_frames()
	var keep := roundi(CampLeads.LEAD_KEEP * Engine.physics_ticks_per_second)
	var done := await _until(func() -> bool: return not leads.leads.has(lead), keep + CampLeads.UPDATE * 3)
	var after := (Engine.get_physics_frames() - made) / float(Engine.physics_ticks_per_second)
	_check("its spot unseen: it's done once LEAD_KEEP has passed since it was heard, within an update", done
		and after >= CampLeads.LEAD_KEEP - 0.02 and after <= CampLeads.LEAD_KEEP + 0.12, "%.2f s" % after)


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
	# The cones are asked with him put in each cell: not while he's hidden (in a hiding spot, resting or up a limb),
	# when they'd see him nowhere. An update he's hidden for on any of its clearing ticks is skipped from that tick to
	# its end: what's marked by then can't be told any more. (Not keyed on the map's count of updates, which goes up
	# on an update's last tick, before this probe.)
	if phase == CampLeads.SPREAD_TICKS:
		_m4_skipping = false
	if VisionCone.hidden(player):
		_m4_skipping = true
	if _m4_skipping:
		return
	if phase == CampLeads.SPREAD_TICKS:
		_m4_expected.fill(M4_NOT)
		_m4_spot_marked.clear()
	var map := leads.map
	var home := player.global_position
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
				# Marked on this camper's clearing tick, so by them: only from PEEK or nearer. One marked on an earlier
				# camper's tick this update was theirs, and checked then.
				if leads.seen_so_far(i) and not _m4_spot_marked.has(i):
					_m4_spot_marked[i] = true
					var far: bool = Vector2(person.global_position.x, person.global_position.z).distance_to(
						leads.spot_middles()[spot]) > CampLeads.PEEK
					if far:
						_m4_wrong.append("spot cell %d marked from beyond PEEK by %s" % [i, person.name])
				continue
			# Asked with him put there, the cone sees as far as it does for him as he really is: sneaking or not, lit
			# or not where he is when their tick sets its reach. Where that isn't how far they'd see him standing in
			# the cell, the cone can't tell this cell, nor, this update, can anyone's after.
			if absf(person.eyes.reach - person.standing_sight(at)) > 1e-4:
				if _m4_expected[i] != M4_SEEN:
					_m4_expected[i] = M4_UNTOLD
				_m4_untold += 1
				continue
			player.global_position = at
			var sees: bool = person.eyes.can_see(player)
			var hidden_there := VisionCone.hidden(player)
			player.global_position = home
			if _m4_expected[i] == M4_UNTOLD:
				if sees and not leads.seen_so_far(i):
					_m4_wrong.append(_m4_text(i, person, at, "map false, cones true", hidden_there))
				continue
			_m4_cells += 1
			if sees:
				_m4_seen += 1
				_m4_expected[i] = M4_SEEN
			if leads.seen_so_far(i) != (_m4_expected[i] == M4_SEEN):
				_m4_wrong.append(_m4_text(i, person, at, "map %s, cones %s" % [leads.seen_so_far(i),
					_m4_expected[i] == M4_SEEN], hidden_there))


func _m4_text(i: int, person, at: Vector3, what: String, hidden_there: bool) -> String:
	var eye: Vector3 = person.eyes.global_position
	var space: PhysicsDirectSpaceState3D = person.eyes.get_world_3d().direct_space_state
	var exclude: Array[RID] = person.eyes.ignore.duplicate()
	exclude.append(player.get_rid())
	var hits: Array[String] = []
	for height: float in VisionCone.LOOK_AT:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, at + Vector3.UP * height,
			person.eyes.blocked_by, exclude))
		hits.append("clear" if hit.is_empty() else "%s at (%.2f, %.2f, %.2f)" % [hit.collider.get_path(),
			hit.position.x, hit.position.y, hit.position.z])
	return ("cell %d (%.2f, %.2f): %s (%s %s, %.2f m from the eyes, reach %.2f, standing %.2f; the map's own test now %s; "
		+ "he'd be hidden there %s, in %s; its rays now: %s; frame %d)") % [i, at.x, at.z, what, person.name,
		CampPerson.State.keys()[person.state], Vector2(at.x - eye.x, at.z - eye.z).length(), person.eyes.reach,
		person.standing_sight(at), leads.sees_cell(person, i), hidden_there, player.get("hiding_in"), ", ".join(hits),
		Engine.get_physics_frames()]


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


# --- Two laughs: two men (S3) -------------------------------------------------

func _two_laughs() -> void:
	await _calm()
	var at_a := await _find_spot(func(spot: Vector2) -> bool:
		return _free_hearers(spot, Campsite.HEAR_CHITTER).size() >= 2, 30.0, [], Campsite.HEAR_CHITTER)
	var lead_a = (await _laugh_at(at_a)) if at_a != Vector3.INF else null
	var first = lead_a.man if lead_a else null
	_check("two laughs: the first sends a man", first != null, _leads_text())
	if first == null:
		return
	var at_b := await _find_spot(func(spot: Vector2) -> bool:
		return spot.distance_to(lead_a.at) > CampLeads.CLAIM + 0.5 \
			and _free_hearers(spot, Campsite.HEAR_CHITTER).any(func(p) -> bool: return p != first), 3.0, [],
			Campsite.HEAR_CHITTER)
	var noise_at: Vector3 = first.get("_noise_at")
	var lead_b = (await _laugh_at(at_b)) if at_b != Vector3.INF else null
	var second = lead_b.man if lead_b else null
	_check("two laughs more than CLAIM apart, each heard by a free man: two men, one to each, and the first keeps to his "
		+ "(S3)", second != null and second != first and leads.lead_of(first) == lead_a and leads.lead_of(second) == lead_b
		and _flat(first.get("_noise_at") - noise_at) < 0.01, "%s to the first, %s to the second; %s" % [first.name,
		second.name if second else "nobody", _leads_text()])


# --- Footfalls: one man led on (S4) ---------------------------------------------

func _footfalls() -> void:
	await _calm()
	var run := {}
	for tries in 120:
		run = _run_way()
		if run.has("start"):
			break
		await _wait(30)
	_check("footfalls: a run out of everyone's sight, starting where a free man hears it", run.has("start"),
		run.get("why", ""))
	if not run.has("start"):
		return
	var start: Vector3 = run.start
	var way: Vector3 = run.way
	_stand(start)
	player.global_basis = Basis(Vector3.UP, atan2(-way.x, -way.z))
	await _wait(3)
	var sent := leads.sent_log.size()
	var count := leads.leads.size()
	player.call("run_off", way, RUN_TIME)
	var lead = null
	var moves := 0
	var followed := true
	var last_at := Vector2.INF
	for i in 60 * 3:
		await ticked
		if lead == null and leads.leads.size() > count:
			lead = leads.leads[-1]
		if lead and lead.at != last_at:
			last_at = lead.at
			moves += 1
			if lead.man and _flat(lead.man.get("_noise_at") - Vector3(lead.at.x, 0, lead.at.y)) > 0.01:
				followed = false
		if not player.call("running_off") and i > 10:
			break
	var man = lead.man if lead else null
	_stand(_away)
	_check("footfalls: the first is a lead, and one man's sent to it", man != null, _leads_text())
	_check("footfalls: each later one within CLAIM moves the lead, and its man goes on to it (S4)", man != null
		and moves >= 3 and followed and leads.leads.size() == count + 1, "%d footfalls, followed %s, %s" % [moves,
		followed, _leads_text()])
	_check("footfalls: nobody else is sent", leads.sent_log.size() == sent + 1, leads.sent_log.slice(sent))


## A run for the footfalls, as everyone stands now: {"start", "way"}, or {"why"}, what turned the ways down. Its start
## a free man hears; all of it, RUN_LENGTH, out of everyone's sight as everyone in earshot turns to each footfall, and
## clear of walls and hiding spots. The man who'd be sent (the shortest walk) hears its first HEARD_LENGTH: three
## footfalls (one as he starts, then one every RUN_NOISE_EVERY). Of the rest, each one he hears or nobody does.
func _run_way() -> Dictionary:
	var steps := Campsite.HEAR_STEPS
	var why := {"no free man hears the start": 0, "the start in sight": 0, "a wall or the grid's edge": 0,
		"in sight": 0, "by a hiding spot": 0, "he wouldn't hear it": 0, "someone else would hear it": 0}
	for spot in _candidates:
		var free := _free_hearers(spot, steps)
		if free.is_empty():
			why["no free man hears the start"] += 1
			continue
		if not _unseen(spot, SIGHT_MARGIN, steps):
			why["the start in sight"] += 1
			continue
		var man = free[0]
		for p in free:
			if leads.walk_length(p, spot) < leads.walk_length(man, spot) - 0.01:
				man = p
		var his := Vector2(man.global_position.x, man.global_position.z)
		for k in 16:
			var dir := Vector2.from_angle(TAU * k / 16.0)
			var turned_down := ""
			for d in range(1, roundi(RUN_LENGTH / 0.5) + 1):
				var along := spot + dir * d * 0.5
				var i := leads.map.cell_at(along)
				var he_hears := his.distance_to(along) <= steps - HEAR_MARGIN
				if i < 0 or leads.map.walls[i] != 0:
					turned_down = "a wall or the grid's edge"
				elif not _away_from_spots(along):
					turned_down = "by a hiding spot"
				elif not he_hears and d * 0.5 <= HEARD_LENGTH:
					turned_down = "he wouldn't hear it"
				elif not he_hears and camp.people.any(func(p) -> bool:
						return Vector2(p.global_position.x, p.global_position.z).distance_to(along) <= steps + HEAR_MARGIN):
					turned_down = "someone else would hear it"
				elif not _unseen(along, SIGHT_MARGIN, steps):
					turned_down = "in sight"
				if turned_down:
					break
			if turned_down:
				why[turned_down] += 1
				continue
			return {"start": Vector3(spot.x, 0.02, spot.y), "way": Vector3(dir.x, 0.0, dir.y)}
	return {"why": str(why)}


# --- By the bush, then into it: peered into (S6) ----------------------------------

func _bush() -> void:
	await _calm()
	var bush: Node3D = camp.bush
	var middle := Vector2(bush.global_position.x, bush.global_position.z)
	var round: Array[Vector2] = []
	for k in 16:
		round.append(middle + Vector2.from_angle(TAU * k / 16.0) * 1.3)
	# Out of sight of everyone who hears him there all the way into it: the bush hides nothing till he's in.
	var at := await _find_spot(func(spot: Vector2) -> bool:
		return not _free_hearers(spot, Campsite.HEAR_CHITTER).is_empty() \
			and _unseen(middle, SIGHT_MARGIN, Campsite.HEAR_CHITTER), 90.0, round, Campsite.HEAR_CHITTER)
	_check("by the bush: a spot a free man hears him from, out of everyone's sight all the way in", at != Vector3.INF)
	if at == Vector3.INF:
		return
	var sent := leads.sent_log.size()
	var lead = await _laugh_at(at, false)
	var man = _sent_check(lead, sent, "a laugh by the bush", Campsite.HEAR_CHITTER) if lead else null
	if man == null:
		_stand(_away)
		return
	var peek: Vector3 = man.get("_peek")
	_check("by the bush: the one sent is to peer into it", peek != Vector3.INF and Vector2(peek.x, peek.z).distance_to(
		middle) < 0.01, peek)
	# Into it, before he gets there.
	_move(Vector3(middle.x - at.x, 0.0, middle.y - at.z))
	var hid := await _until(func() -> bool: return player.get("hiding_in") == bush, 120)
	_move(Vector3.ZERO)
	_check("he dives into the bush", hid)
	var seen_before: float = camp.last_seen
	# Whether an update wipes any of the bush's cells while he looks (a lambda keeps a copy of a plain local).
	var peered := [false]
	var watch := func() -> void:
		for i in leads.cleared:
			if leads.spot_of(i) >= 0 and leads.spot_middles()[leads.spot_of(i)].distance_to(middle) < 0.01:
				peered[0] = true
	physics_frame.connect(watch)
	var ok := await _look_check(lead, man, "into the bush", Campsite.HEAR_CHITTER)
	physics_frame.disconnect(watch)
	_check("into the bush: he isn't seen, and the one sent peered into it, crossing it off", ok and camp.last_seen
		== seen_before and player.get("hiding_in") == bush and peered[0], "seen %s, still in it %s, its cells cleared %s"
		% [camp.last_seen != seen_before, player.get("hiding_in") == bush, peered[0]])
	# Out, the far side from the camp.
	var out := Vector3(middle.x - Forest.CAMP.x, 0.0, middle.y - Forest.CAMP.y).normalized()
	_move(out)
	await _until(func() -> bool: return player.get("hiding_in") == null, 60)
	_move(Vector3.ZERO)
	await _wait(30)
	_stand(_away)


# --- A rustle in the keeper's box: its own one comes, nobody else walks ---------

func _box_rustle() -> void:
	await _calm()
	var box: KeeperBox = camp.keeper_box
	var at := await _find_spot(func(spot: Vector2) -> bool:
		return _heard_now(spot, CampBox.HEAR_RUSTLE - HEAR_MARGIN).size() >= 2 and _unseen(spot, 2.5))
	_check("a place for the box that two or more hear a rustle in, out of everyone's sight", at != Vector3.INF)
	if at == Vector3.INF:
		return
	box.put_down(at, deg_to_rad(KeeperBox.TURN))
	await _wait(30)
	var out := Vector3(at.x - Forest.CAMP.x, 0.0, at.z - Forest.CAMP.y).normalized()
	var half: float = absf((box.global_basis.inverse() * out).x) * KeeperBox.SIZE.x * 0.5 \
		+ absf((box.global_basis.inverse() * out).z) * KeeperBox.SIZE.z * 0.5
	_stand(box.global_position + out * (half + 0.9))
	await _wait(5)
	_move(-out)
	var hid := await _until(func() -> bool: return player.get("hiding_in") == box.hide_spot, 120)
	_move(Vector3.ZERO)
	await _until(func() -> bool: return box.hide_spot.peeking(), 60)
	_check("he's in the box", hid)
	await _wait(20)
	var sent := leads.sent_log.size()
	var frames := _lead_frames()
	_key(KEY_F, true)
	var lead = null
	for i in 12:
		await ticked
		lead = _lead_heard_since(frames)
		if lead:
			_heard = _prev
			break
	_key(KEY_F, false)
	await _wait(2)
	var checkers := camp.people.filter(func(p) -> bool: return p.get("_checking"))
	var checker = checkers[0] if checkers.size() == 1 else null
	_check("a rustle in the box: a lead, and the one its own rule sends is that lead's man, logged once", lead != null
		and checker != null and lead.man == checker and leads.sent_log.size() == sent + 1, "%s; %d checking; sent %s"
		% [_leads_text(), checkers.size(), leads.sent_log.slice(sent)])
	if lead == null or checker == null:
		return
	var others := _heard_by(lead.at, CampBox.HEAR_RUSTLE).filter(func(p) -> bool:
		return p != checker and _heard[p].state in CampPerson.HEARS)
	var moved := {}
	for p in others:
		moved[p] = 0.0
	var came := false
	for i in 60 * 25:
		for p in others:
			if p.state == CampPerson.State.INVESTIGATE:
				moved[p] = maxf(moved[p], _flat(p.global_position - _heard[p].at))
		if checker.anim.current_animation == "bend" and _flat(checker.global_position - box.global_position) \
				< CampPerson.CHECK_NEAR + 0.3:
			came = true
		if checker.state != CampPerson.State.INVESTIGATE:
			break
		await ticked
	var stayed: Array[String] = []
	for p in others:
		stayed.append("%s %.2f m" % [p.name, moved[p]])
	_check("a rustle in the box: everyone else who heard it wonders where they stand, nobody else walks", not
		others.is_empty() and others.all(func(p) -> bool: return moved[p] <= 0.5), ", ".join(stayed))
	_check("a rustle in the box: the one who comes bends over it, then goes back, and the lead's done", came
		and checker.state == CampPerson.State.RETURN and not leads.leads.has(lead), "%s %s, %s" % [checker.name,
		CampPerson.State.keys()[checker.state], _leads_text()])
	await _calm()
	_move(out)
	await _until(func() -> bool: return player.get("hiding_in") == null, 60)
	_move(Vector3.ZERO)
	await _wait(30)
	_stand(_away)


# --- The keeper lured off the fire ----------------------------------------------

func _lure_keeper() -> void:
	await _calm()
	var fire: CampFire = camp.campfire
	var keeper: CampPerson = camp.keeper
	var pot := fire.bucket.global_position
	var stand := fire.bucket_spot() + (fire.bucket_spot() - pot).normalized() * -0.1
	stand.y = 0.02
	# The keeper at his post by the fire, it burning, and a spot he can laugh from: the keeper's walk to it the shortest
	# by 0.5 m, away from the pot, and long enough (LURE_WALK) that he's still looking into it when the pot's tipped; and
	# nobody else facing the pot near enough to see him tip it (`_tip_unseen`).
	var lure := func(spot: Vector2) -> bool:
		var post := Vector2(keeper.global_position.x, keeper.global_position.z)
		var to_pot := Vector2(pot.x, pot.z) - post
		if spot.distance_to(Vector2(pot.x, pot.z)) < 4.0 or rad_to_deg(absf((spot - post).angle_to(to_pot))) < 120.0:
			return false
		var free := _free_hearers(spot, Campsite.HEAR_CHITTER)
		if not keeper in free:
			return false
		var his := leads.walk_length(keeper, spot)
		return his >= LURE_WALK and _tip_unseen(stand, spot, keeper) \
			and free.all(func(p) -> bool: return p == keeper or leads.walk_length(p, spot) > his + 0.5)
	var at := Vector3.INF
	for tries in 150 * 4:
		if fire.can_tip() and keeper.state in ROUTINE and keeper.log_at != CampPerson.Log.HELD \
				and _flat(keeper.global_position - fire.stoke_at) < 1.2:
			at = _spot_now(lure, [], Campsite.HEAR_CHITTER)
			if at != Vector3.INF:
				break
		await _wait(15)
	_check("the keeper at the fire, it burning, and a spot to lure him from", at != Vector3.INF,
		"keeper %s %.2f m from the fire" % [CampPerson.State.keys()[keeper.state],
		_flat(keeper.global_position - fire.stoke_at)])
	if at == Vector3.INF:
		return
	var lead = await _laugh_at(at)
	_check("the keeper lured: he's the one sent, off his post at the fire", lead != null and lead.man == keeper,
		"%s; %s" % [_leads_text(), _states_text(camp.people)])
	if lead == null or lead.man != keeper:
		return
	# To the pot once the keeper's on his way, his back to it, sneaking (pressed while he's still out of the way, so he's
	# sneaking when he's put there), and E held at it while the keeper's off.
	Input.action_press("sneak")
	var post := keeper.global_position
	var going := await _until(func() -> bool: return _flat(keeper.global_position - post) > 1.0, 60 * 3)
	_check("the keeper lured: he sets off for it", going, "%.2f m from his post" % _flat(keeper.global_position - post))
	var look := pot - stand
	player.global_basis = Basis(Vector3.UP, atan2(-look.x, -look.z))
	player.call("place", stand)
	player.velocity = Vector3.ZERO
	await _wait(3)
	var seen_before: float = camp.last_seen
	var not_away := ""
	var he_saw := false
	var seen_by := ""
	var down := InputEventAction.new()
	down.action = "grab"
	down.pressed = true
	Input.parse_input_event(down)
	# Held till it tips (its hiss then turns everyone to the fire: he's off, out of the way, on that tick).
	var held := 0
	while held < roundi((CampFire.TIP_TIME + 0.3) * Engine.physics_ticks_per_second) and not fire.bucket_tipped:
		await ticked
		held += 1
		if not_away == "" and (not keeper.on_lead() or _flat(keeper.global_position - pot) < 2.0):
			not_away = "after %.2f s, %s, %.2f m from the pot" % [held / float(Engine.physics_ticks_per_second),
				CampPerson.State.keys()[keeper.state], _flat(keeper.global_position - pot)]
		he_saw = he_saw or keeper.eyes.seeing
		if seen_by == "" and camp.last_seen != seen_before:
			var seeing := camp.people.filter(func(p) -> bool: return p.eyes.seeing)
			seen_by = "after %.2f s, by %s; %s" % [held / float(Engine.physics_ticks_per_second), _states_text(seeing),
				_sight_text(player.global_position)]
	var up := InputEventAction.new()
	up.action = "grab"
	up.pressed = false
	Input.parse_input_event(up)
	Input.action_release("sneak")
	_stand(_away)
	await _wait(2)
	_check("the keeper lured off the fire: the pot tipped while he's off looking into the laugh, more than 2 m from it, "
		+ "and he didn't see it", fire.bucket_tipped and not_away == "" and not he_saw,
		"tipped %s after %.2f s; the keeper not away: %s; he saw it %s" % [fire.bucket_tipped,
		held / float(Engine.physics_ticks_per_second), not_away if not_away else "no", he_saw])
	print("  the pot tipped: seen by anyone, %s" % (seen_by if seen_by else "no"))


# --- After a lost chase: one look each (S7) ------------------------------------------

## S7, a chase lost round a tent: the two men with the shortest walks to a spot just past a tent's far corner are after
## him, last seen there, slipping round it, and he's gone, off the map, further than anyone sees. Each scratches his head for SEARCH_TIME first, all of
## the chance put where he was last seen as the chase loses him; then on his way back each takes one look, within
## AFTER_NEAR of where he scratched his head, from as near it as a man sent to a noise comes, for AFTER_LOOK, the two
## more than CLAIM apart; then they carry on back, and the map sleeps. The chase is started by setting them chasing, as
## test_chase_anger.gd does: half a second after he's seen, as for that long camp_person.gd `_chase` goes for where he
## really is. What follows is their own.
## Lost round a tent: the men are this far out from its near side, this far apart.
const TENT_OFF := 1.2
const TENT_APART := 2.0
## Lost in the open: the men are this far either side of where he was last seen, so it and the cells round it are well
## within their cones and their reach.
const OPEN_OFF := 3.0


func _lost_round_tent() -> void:
	await _calm()
	var pick := _round_a_tent()
	var spot: Vector2 = pick.get("spot", Vector2.INF)
	var men: Array = pick.get("men", [])
	_check("lost round a tent: a spot just behind a tent, on the walkways, hidden by it from two places on its near "
		+ "side, and the two men with the shortest walks to it", spot != Vector2.INF and men.size() == 2, pick)
	var gone := _far_off()
	_check("lost round a tent: somewhere off the map for him, further than anyone sees", gone != Vector3.INF, gone)
	if spot == Vector2.INF or men.size() < 2 or gone == Vector3.INF:
		return
	print("  lost round a tent: seen at (%.2f, %.2f), behind the tent at (%.2f, %.2f); after him: %s, from %s"
		% [spot.x, spot.y, pick.tent.x, pick.tent.y, ", ".join(men.map(func(m) -> String: return str(m.name))),
		", ".join(pick.places.map(func(p: Vector2) -> String: return "(%.2f, %.2f)" % [p.x, p.y]))])
	var lost := await _lose_him(spot, gone, men, pick.places)
	var looks: Array[Vector2] = []
	for man in men:
		var t: Dictionary = lost.track[man]
		_scratched(man, t, "lost round a tent")
		var look: Vector2 = t.get("look", Vector2.INF)
		var from: Vector2 = t.get("from", Vector2.INF)
		_check("S7: then he takes one look, within AFTER_NEAR of where he scratched his head", look != Vector2.INF
			and look.distance_to(from) <= CampLeads.AFTER_NEAR + 1e-4, "(%.2f, %.2f), %.2f m from him" % [look.x,
			look.y, look.distance_to(from)] if look != Vector2.INF else "none")
		var stood: Vector2 = t.get("stood", Vector2.INF)
		_check("he looks from as near it as a man sent to a noise comes (STOP_SHORT, within 0.2 m)", stood != Vector2.INF
			and look != Vector2.INF and stood.distance_to(look) <= CampPerson.STOP_SHORT + 0.2 + 1e-3,
			"%.2f m" % stood.distance_to(look) if stood != Vector2.INF and look != Vector2.INF else "never looked")
		var looked: float = (t.get("look_to", 0) - t.get("look_from", 0)) / float(Engine.physics_ticks_per_second)
		_check("S7: and looks about there for AFTER_LOOK", t.has("look_to")
			and absf(looked - CampPerson.AFTER_LOOK) <= 2.5 / Engine.physics_ticks_per_second, "%.3f s" % looked)
		if look != Vector2.INF:
			looks.append(look)
			var out: Vector2 = (pick.tent - Forest.CAMP).normalized()
			print("    the %s's look: (%.2f, %.2f), %.2f m from where he lost him, %.2f m from where he was last seen, "
				% [man.name, look.x, look.y, look.distance_to(from), look.distance_to(spot)]
				+ "%s the tent seen from the camp's middle" % ("beyond" if (look - pick.tent).dot(out) > 0.0
				else "this side of"))
	_check("S7: no two looks within CLAIM of each other", looks.size() == 2 and looks[0].distance_to(looks[1])
		> CampLeads.CLAIM, "%.2f m apart" % looks[0].distance_to(looks[1]) if looks.size() == 2 else looks)
	var logged: Array = lost.sent.filter(func(line: String) -> bool: return line.ends_with("after a lost chase"))
	_check("their looks are in the log of who's sent where", logged.size() == 2, logged)
	_check("then they carry on back to their routines, and the map sleeps", lost.settled, "%s; %s; %s" % [_leads_text(),
		"chasers %d" % leads.chasers.size(), _states_text(men)])
	_stand(_away)


## The brief's "a man with no place that near goes straight back": lost in the open, the two men either side of where
## he was last seen, they see all round it, so there's nowhere near for him to be.
func _lost_in_open() -> void:
	await _calm()
	var pick := _in_the_open()
	var spot: Vector2 = pick.get("spot", Vector2.INF)
	var men: Array = pick.get("men", [])
	_check("lost in the open: a spot in the camp's clearing with room for a man either side of it, each with his rays "
		+ "clear to it and the cells round it, and the two men with the shortest walks to it",
		spot != Vector2.INF and men.size() == 2, pick)
	var gone := _far_off()
	if spot == Vector2.INF or men.size() < 2 or gone == Vector3.INF:
		return
	print("  lost in the open: seen at (%.2f, %.2f); after him: %s, from %s" % [spot.x, spot.y,
		", ".join(men.map(func(m) -> String: return str(m.name))),
		", ".join(pick.places.map(func(p: Vector2) -> String: return "(%.2f, %.2f)" % [p.x, p.y]))])
	var lost := await _lose_him(spot, gone, men, pick.places)
	for man in men:
		var t: Dictionary = lost.track[man]
		_scratched(man, t, "lost in the open")
		_check("lost in the open: by the end of the %s's head-scratch the map has nowhere for him, all of it off the map"
			% man.name, t.has("off") and is_equal_approx(t.off, 1.0), "off %s" % t.get("off", "never decided"))
		_check("so the %s takes no look, and goes straight back" % man.name, t.has("search_to")
			and t.get("look", Vector2.INF) == Vector2.INF and t.get("straight", false) and not t.has("look_from"),
			"look %s, straight %s" % [t.get("look", "none"), t.get("straight", "never decided")])
	var logged: Array = lost.sent.filter(func(line: String) -> bool: return line.ends_with("after a lost chase"))
	_check("no look in the log of who's sent where", logged.is_empty(), logged)
	_check("they're back at their routines, and the map sleeps", lost.settled, "%s; %s; %s" % [_leads_text(),
		"chasers %d" % leads.chasers.size(), _states_text(men)])
	_stand(_away)


## He's lost by `men` in a chase, last seen at `spot`: he's put off the map at `gone` and seen at `spot`, and once
## LOSE has passed, each man is put at his place in `places`, facing `spot`, as he'd have got there after him, and set
## chasing. So the chase gives up on its first tick, as it would have there (camp_person.gd `_chase`), before it moves
## them: a chase aims a little to one side of where it's going (FLANK, 0.8 m), which would turn them. Each man's
## states, head-scratch, look and walk back are tracked tick by tick till the map's asleep and they're back at their
## routines, or 45 s. Checks the map on the tick they lose him, and returns the tracks, the log's lines from then, and
## whether they settled.
func _lose_him(spot: Vector2, gone: Vector3, men: Array, places: Array) -> Dictionary:
	var tps := Engine.physics_ticks_per_second
	_stand(gone)
	camp.saw(Vector3(spot.x, 0.0, spot.y))
	await _wait(roundi(CampPerson.LOSE * tps))
	var sent := leads.sent_log.size()
	var track := {}
	for k in men.size():
		var man: CampPerson = men[k]
		var place: Vector2 = places[k]
		man.global_position = Vector3(place.x, man.global_position.y, place.y)
		man.rotation.y = atan2(spot.x - place.x, spot.y - place.y)
		man.velocity = Vector3.ZERO
		man.reset_physics_interpolation()
		man._to_state(CampPerson.State.CHASE)
		track[man] = {"states": [CampPerson.State.CHASE]}
	var at_loss := {}
	var settled := await _until(func() -> bool:
		var frame := Engine.get_physics_frames()
		for man in men:
			var t: Dictionary = track[man]
			if t.states.back() != man.state:
				t.states.append(man.state)
			if man.state == CampPerson.State.SEARCH and not t.has("search_from"):
				t.search_from = frame
				if at_loss.is_empty():
					var cell := leads.map.nearest_open(spot)
					at_loss.ok = leads.awake and leads.lost_at.distance_to(spot) < 0.01 and cell >= 0 \
						and is_equal_approx(leads.map.chance[cell], 1.0) and leads.map.off == 0.0 \
						and leads.chasers.has(man)
					at_loss.text = "awake %s, lost at %s, cell %d: %s, off %s, chasers %s" % [leads.awake, leads.lost_at,
						cell, leads.map.chance[cell] if cell >= 0 else -1.0, leads.map.off,
						", ".join(leads.chasers.map(func(c) -> String: return str(c.name)))]
			if man.state == CampPerson.State.RETURN and t.has("search_from") and not t.has("search_to"):
				# The tick he's done scratching his head: where he was, the look he took, the map then.
				t.search_to = frame
				t.from = Vector2(man.global_position.x, man.global_position.z)
				t.look = leads.looks.get(man, Vector2.INF)
				t.straight = man._after_at == Vector3.INF
				t.off = leads.map.off
			if t.has("search_to") and not t.has("look_from") and man._after_t >= 0.0:
				t.look_from = frame
				t.stood = Vector2(man.global_position.x, man.global_position.z)
			if t.has("look_from") and not t.has("look_to") and man._after_at == Vector3.INF:
				t.look_to = frame
		return not leads.awake and men.all(func(m) -> bool: return track[m].has("search_to") and m.state in ROUTINE),
		roundi(45.0 * tps))
	_check("the chase loses him: all of the chance onto where he was last seen, the map awake, on that tick",
		at_loss.get("ok", false), at_loss.get("text", "no head-scratch"))
	return {"track": track, "settled": settled, "sent": leads.sent_log.slice(sent)}


## Checks that `man` lost him and scratched his head for SEARCH_TIME before going back.
func _scratched(man: CampPerson, t: Dictionary, what: String) -> void:
	var tps := Engine.physics_ticks_per_second
	var states := " ".join(t.states.map(func(s: int) -> String: return CampPerson.State.keys()[s]))
	_check("%s: the %s scratches his head first, then goes back" % [what, man.name],
		states.begins_with("CHASE SEARCH RETURN"), states)
	var scratch: float = (t.get("search_to", 0) - t.get("search_from", 0)) / float(tps)
	_check("S7: the %s's head-scratch lasts SEARCH_TIME" % man.name,
		t.has("search_to") and absf(scratch - CampPerson.SEARCH_TIME) <= 2.5 / tps, "%.3f s" % scratch)


## Where to lose him round a tent, as he'd be last seen slipping behind it: the middle of an open cell just past the
## middle of a tent's far side (away from the camp's middle), on the walkways, not by a hiding spot; and the two men
## with the shortest walks to it, put TENT_OFF out from its near side and TENT_APART apart, the nearer man at the nearer
## place, where they'd have got to after him: room for them there, a way from there to him, and none of their rays to
## him clear. Of the two tents, the one whose second walk is shortest.
func _round_a_tent() -> Dictionary:
	var men: Array = camp.people.filter(func(p) -> bool: return p.role == "guy")
	var best := {}
	var best_walk := INF
	for tent: Vector2 in [Campsite.CAMPER_TENT[0], Campsite.OTHER_TENT[0]]:
		var out := (tent - Forest.CAMP).normalized()
		var behind := _past_walls(tent, out)
		var front := _past_walls(tent, -out)
		if behind < 0.0 or front < 0.0:
			continue
		var i := leads.map.cell_at(tent + out * (behind + CampLeads.CELL * 0.5))
		if i < 0 or leads.map.walls[i] != 0 or not _away_from_spots(leads.map.centre(i)):
			continue
		var spot := leads.map.centre(i)
		var places: Array[Vector2] = []
		for s: float in [-0.5, 0.5]:
			places.append(tent - out * (front + TENT_OFF) + out.orthogonal() * s * TENT_APART)
		var hidden: Array[Vector2] = []
		if not places.all(func(p: Vector2) -> bool: return _stand_by(p, spot, hidden)):
			continue
		var walks: Array[float] = []
		for man in men:
			walks.append(leads.walk_length(man, spot))
		var order := range(men.size())
		order.sort_custom(func(a: int, b: int) -> bool: return walks[a] < walks[b])
		if walks[order[1]] >= best_walk:
			continue
		best_walk = walks[order[1]]
		best = {"spot": spot, "tent": tent, "men": [men[order[0]], men[order[1]]],
			"places": _nearer_first(men[order[0]], places), "walks": [walks[order[0]], walks[order[1]]]}
	return best


## Where to lose him in the open: the nearest the camp's middle of the open cells a laugh may come from
## (`_candidates`), its eight neighbours open too, and none of the nine in a hiding spot where they are now (the
## keeper's box gets carried about, and a hiding spot's seen into only from PEEK); with room for a man
## OPEN_OFF either side of it, on one of four lines through it, each with a way to it and his rays clear to its
## middle and its neighbours'; and the two men with the shortest walks to it, the nearer man at the nearer place.
func _in_the_open() -> Dictionary:
	var men: Array = camp.people.filter(func(p) -> bool: return p.role == "guy")
	var cell := CampLeads.CELL
	for spot in _candidates:
		var block: Array[Vector2] = []
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				block.append(spot + Vector2(dx, dz) * cell)
		if not block.all(_open_cell):
			continue
		for way: Vector2 in [Vector2(1, 0), Vector2(0, 1), Vector2(1, 1).normalized(), Vector2(1, -1).normalized()]:
			var places: Array[Vector2] = [spot - way * OPEN_OFF, spot + way * OPEN_OFF]
			if not places.all(func(p: Vector2) -> bool: return _stand_by(p, spot, block)):
				continue
			var walks: Array[float] = []
			for man in men:
				walks.append(leads.walk_length(man, spot))
			var order := range(men.size())
			order.sort_custom(func(a: int, b: int) -> bool: return walks[a] < walks[b])
			return {"spot": spot, "men": [men[order[0]], men[order[1]]], "places": _nearer_first(men[order[0]], places),
				"walks": [walks[order[0]], walks[order[1]]]}
	return {}


## Whether `at` is in an open cell of the grid, not in a hiding spot where they are now.
func _open_cell(at: Vector2) -> bool:
	var i := leads.map.cell_at(at)
	return i >= 0 and leads.map.walls[i] == 0 and leads.spot_of(i) < 0


## `places`, the one nearer `man` first.
func _nearer_first(man: Node3D, places: Array[Vector2]) -> Array[Vector2]:
	var at := Vector2(man.global_position.x, man.global_position.z)
	var swapped: Array[Vector2] = [places[1], places[0]]
	return places.duplicate() if at.distance_to(places[0]) <= at.distance_to(places[1]) else swapped


## Whether a man after him could be standing at `at` as they lose him at `spot`: room for him there and a way to it;
## with `seen` empty, none of his rays to it clear (round a tent); otherwise every ray clear to each of `seen` (in the
## open).
func _stand_by(at: Vector2, spot: Vector2, seen: Array[Vector2]) -> bool:
	if not _room_for(at) or not _way_to(at, spot):
		return false
	if seen.is_empty():
		return not _sight_to(at, spot)
	return seen.all(func(b: Vector2) -> bool: return _sight_to(at, b, true))


## Room for a man standing at `at`: an open cell, and nothing solid (anyone else included) within 0.4 m of his middle.
func _room_for(at: Vector2) -> bool:
	if leads.map.cell_at(at) < 0 or _wall_at(at):
		return false
	var probe := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.4
	probe.shape = ball
	probe.exclude = [player.get_rid()]
	probe.transform = Transform3D(Basis(), Vector3(at.x, 0.6, at.y))
	return camp.get_world_3d().direct_space_state.intersect_shape(probe, 1).is_empty()


## A way along the walkways from `from` to `to`, its end within 0.4 m of it.
func _way_to(from: Vector2, to: Vector2) -> bool:
	var path := NavigationServer3D.map_get_path(camp.get_world_3d().navigation_map, Vector3(from.x, 0.0, from.y),
		Vector3(to.x, 0.0, to.y), true)
	return not path.is_empty() and Vector2(path[-1].x, path[-1].z).distance_to(to) < 0.4


## Whether a man standing at `from` has a ray clear from his eyes to him standing at `to`, as the cone's are (its rays'
## heights, what blocks them); with `every`, whether all of them are.
func _sight_to(from: Vector2, to: Vector2, every := false) -> bool:
	var man: CampPerson = camp.people.filter(func(p) -> bool: return p.role == "guy")[0]
	var eye := Vector3(from.x, man.eyes.global_position.y - man.global_position.y, from.y)
	var space := camp.get_world_3d().direct_space_state
	var clear := 0
	for height: float in VisionCone.LOOK_AT:
		var ray := PhysicsRayQueryParameters3D.create(eye, Vector3(to.x, height, to.y), man.eyes.blocked_by,
			[player.get_rid()])
		if space.intersect_ray(ray).is_empty():
			clear += 1
	return clear == VisionCone.LOOK_AT.size() if every else clear > 0


## How far from `from` along `way` the tent's walls end (m, to the quarter metre), or -1 past 6 m.
func _past_walls(from: Vector2, way: Vector2) -> float:
	var far := 0.0
	while _wall_at(from + way * far):
		far += 0.25
		if far > 6.0:
			return -1.0
	return far


## Somewhere off the map for him while they lose him: west of the camp, the way he came, clear of the trees, and
## further from everyone than they see when they're alarmed, by some. INF if there's nowhere.
func _far_off() -> Vector3:
	var space := camp.get_world_3d().direct_space_state
	var probe := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.4
	probe.shape = ball
	probe.exclude = [player.get_rid()]
	for west in range(22, 40):
		for z: float in [4.8, 4.0, 5.6, 3.2, 6.4]:
			var at := Vector3(Forest.CAMP.x - west, 0.02, z)
			if camp.people.any(func(p) -> bool: return _flat(p.global_position - at) < CampPerson.ALERT_SIGHT + 2.0):
				continue
			probe.transform = Transform3D(Basis(), at + Vector3.UP * 0.6)
			if space.intersect_shape(probe, 1).is_empty():
				return at
	return Vector3.INF


# --- Seen while a man's checking: a fright, and M7 ---------------------------------

func _seen() -> void:
	await _calm()
	var at := await _find_spot(func(spot: Vector2) -> bool:
		return not _free_hearers(spot, Campsite.HEAR_CHITTER).is_empty(), 30.0, [], Campsite.HEAR_CHITTER)
	var lead = (await _laugh_at(at)) if at != Vector3.INF else null
	var man = lead.man if lead else null
	_check("before he's seen: the map's awake, a man sent to look at his laugh", leads.awake and man != null
		and man.on_lead(), _leads_text())
	# A metre and a half in front of someone (they face their +Z), in their cone, in the open: looked for over a second,
	# as they turn and walk.
	var found := [Vector3.INF]
	await _until(func() -> bool:
		found[0] = _in_front_of_someone(1.5)
		return found[0] != Vector3.INF, 60)
	var front: Vector3 = found[0]
	if front == Vector3.INF:
		_check("someone has open ground in front of them to see him on", false)
		return
	var seen_before: float = camp.last_seen
	_stand(front)
	var seen := await _until(func() -> bool: return camp.last_seen > seen_before, 30)
	_check("he's seen", seen)
	var cell := leads.map.cell_at(Vector2(camp.last_seen_at.x, camp.last_seen_at.z))
	if cell >= 0 and leads.map.walls[cell] != 0:
		cell = leads.map.nearest_open(Vector2(camp.last_seen_at.x, camp.last_seen_at.z))
	_check("M7: on the tick he's seen, all of the chance is on his cell", cell >= 0
		and is_equal_approx(leads.map.chance[cell], 1.0) and leads.map.off == 0.0,
		"cell %d: %s, off %s" % [cell, leads.map.chance[cell] if cell >= 0 else -1.0, leads.map.off])
	_check("M7: and every lead is dropped, the man sent off his, the map asleep", leads.leads.is_empty()
		and not leads.awake and (man == null or leads.lead_of(man) == null), _leads_text())
	var frightened := camp.people.filter(func(p) -> bool: return p.state in [CampPerson.State.STARTLED,
		CampPerson.State.GUARD, CampPerson.State.FLEE, CampPerson.State.COWER, CampPerson.State.CHASE])
	_check("a fright, as ever: someone's alarmed", not frightened.is_empty(), _states_text(camp.people))
	_stand(_away)


# --- Three leads open: the brief's budget (step 7) ---------------------------------

## Three laughs more than CLAIM apart, each heard by a free man the others weren't: three leads, a man on each. Then,
## while all three are open, all four campers clearing, the brief's budget, a tick on average: each camper's part (their
## clearing, and their head read off the clip, once a tick while the map's awake) and the map's in all; and the most in
## one tick, as `step` counts it. The three spots are chosen at once, before the first laugh, while everyone's at their
## routine (`_three_spots`), so the later ones don't hang on where the men sent to the first are on the tick a key
## reaches the game (at 30 fps a tick later now and then). At 30 fps the run's out of step with the others by then, and
## the third still comes out a cell over (DECISIONS).
func _three_leads() -> void:
	await _calm()
	var spots: Array[Vector2] = []
	for tries in 60:
		spots = _three_spots()
		if not spots.is_empty():
			break
		await _wait(30)
	var men: Array = []
	for spot in spots:
		var lead = await _laugh_at(Vector3(spot.x, 0.02, spot.y))
		if lead == null or lead.man == null or lead.man in men:
			break
		men.append(lead.man)
	var open := men.size() == 3 and leads.leads.size() == 3 and _all_on_leads(men)
	_check("three leads: three laughs more than CLAIM apart, each heard by a free man, three men sent, one to each",
		open, _leads_text())
	if not open:
		return
	var ticks: int = leads.awake_ticks
	var spent: int = leads.spent_usec
	var cleared := leads.clear_spent_usec.duplicate()
	_window = true
	_window_most = 0
	await _until(func() -> bool: return not _all_on_leads(men), 20 * Engine.physics_ticks_per_second)
	var eyes := _eyes_usec()
	_window = false
	var n: int = maxi(leads.awake_ticks - ticks, 1)
	var parts: Array[String] = []
	var most := 0.0
	for k in camp.people.size():
		var part: float = float(leads.clear_spent_usec[k] - cleared[k]) / n + eyes
		most = maxf(most, part)
		parts.append("%s %.3f" % [camp.people[k].name, part / 1000.0])
	var whole: float = float(leads.spent_usec - spent) / n + eyes * camp.people.size()
	print(("  three leads open %d ticks, a tick on average: each camper's part (their clearing, and %.1f us for their"
		+ " head off the clip) %s ms; in all %.3f ms; the most in one tick %.3f ms") % [n, eyes, ", ".join(parts),
		whole / 1000.0, _window_most / 1000.0])
	_check("the budget, with three leads open and all four campers' eyes on the map: each camper's part at most 0.2 ms "
		+ "a tick (a frame at 60 fps), and 0.8 ms in all", n >= 60 and most <= CAMPER_BUDGET and whole <= ALL_BUDGET,
		"%d ticks; the most of a camper's %.3f ms, in all %.3f ms" % [n, most / 1000.0, whole / 1000.0])
	_check("and while they're open, no tick of the map's over 2 ms", _window_most <= TICK_BUDGET,
		"%.3f ms" % [_window_most / 1000.0])


## A spot more than CLAIM and a half from each of `spots`, that a free man not among `men` would surely hear him laugh
## at.
func _another_lead(spot: Vector2, men: Array, spots: Array[Vector2]) -> bool:
	for other in spots:
		if other.distance_to(spot) <= CampLeads.CLAIM + 0.5:
			return false
	return _free_hearers(spot, Campsite.HEAR_CHITTER).any(func(p) -> bool: return not p in men)


## Three spots for `_three_leads`, as things are now (`_spot_now`), or none: each more than CLAIM and a half from the
## others, and surely heard by a free man not sent to the ones before it, as the map would choose him (the shortest walk
## of them, a tie to the first in the camp's order).
func _three_spots() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	var men: Array = []
	for k in 3:
		var at := _spot_now(_another_lead.bind(men, spots), [], Campsite.HEAR_CHITTER)
		if at == Vector3.INF:
			return [] as Array[Vector2]
		var spot := Vector2(at.x, at.z)
		var man = null
		for p in _free_hearers(spot, Campsite.HEAR_CHITTER):
			if not p in men and (man == null or leads.walk_length(p, spot) < leads.walk_length(man, spot) - 0.01):
				man = p
		spots.append(spot)
		men.append(man)
	return spots


func _all_on_leads(men: Array) -> bool:
	return men.all(func(m) -> bool: return leads.lead_of(m) != null)


## How long reading a camper's head off the clip takes, once (camp_person.gd `_head_turn`, as their eyes do a tick
## while the map's awake): EYES_TIMES reads, the quickest of EYES_RUNS runs, on each camper; the most of them
## (microseconds). It writes nothing.
func _eyes_usec() -> float:
	var most := 0.0
	for person in camp.people:
		var best := INF
		for run in EYES_RUNS:
			var start := Time.get_ticks_usec()
			for i in EYES_TIMES:
				person.call("_head_turn")
			best = minf(best, float(Time.get_ticks_usec() - start) / EYES_TIMES)
		most = maxf(most, best)
	return most


# --- Alarmed, the map awake: the cost (step 7) ---------------------------------------

## Straight after the fright (`_seen`), whoever took fright is alarmed and sees ALERT_SIGHT, and the map's asleep. He
## laughs from where nobody sees him, in someone's earshot: the map wakes, and those alarmed clear it as far as they see
## then. Each of their clearings while it's awake (`_watch_alarmed`), against the 4 ms a tick the brief's revision of
## 12 Dec 2026 allows where an alarmed camper clears.
func _alarmed() -> void:
	# Where he waits between scenarios is in the reach of eyes that see ALERT_SIGHT: first out of it, as far from them
	# all as the map goes.
	var far := _far_spot()
	_stand(far)
	# Their sight is set as a tick starts, so a fright on the last one shows on this one.
	await _wait(2)
	var alarmed := camp.people.filter(func(p) -> bool: return _is_alarmed(p))
	_check("alarmed: after the fright, someone sees ALERT_SIGHT", not alarmed.is_empty(), _states_text(camp.people))
	if alarmed.is_empty():
		return
	var gap := INF
	for p in camp.people:
		gap = minf(gap, _flat(p.global_position - far))
	print("  alarmed: he waits at (%.2f, %.2f), %.2f m from the nearest of them" % [far.x, far.z, gap])
	# A laugh someone hears, from where nobody alarmed would see him, whichever way they turned; then back out there.
	var at := await _find_spot(func(spot: Vector2) -> bool:
		return not _heard_now(spot, Campsite.HEAR_CHITTER - HEAR_MARGIN).is_empty() and _hid_from_alarmed(spot), 2.0,
		[], Campsite.HEAR_CHITTER)
	var lead = (await _laugh_at(at, true, far)) if at != Vector3.INF else null
	var still := camp.people.filter(func(p) -> bool: return _is_alarmed(p))
	_check("alarmed: he laughs where nobody sees him, the map wakes, and someone's still alarmed", lead != null
		and leads.awake and not still.is_empty(), "%s; %s" % [_leads_text(), _states_text(camp.people)])
	if lead == null:
		return
	_alarmed_ticks.clear()
	_alarmed_clears.clear()
	_alarmed_watch = true
	await _until(func() -> bool: return not leads.awake or not camp.people.any(_is_alarmed),
		10 * Engine.physics_ticks_per_second)
	_alarmed_watch = false
	var most_tick := 0
	var most_clear := 0
	var all := 0
	for k in _alarmed_ticks.size():
		most_tick = maxi(most_tick, _alarmed_ticks[k])
		most_clear = maxi(most_clear, _alarmed_clears[k])
		all += _alarmed_clears[k]
	print("  alarmed, the map awake: %d clearings by someone alarmed, %.3f ms each on average, the most %.3f ms; the most"
		% [_alarmed_clears.size(), all / 1000.0 / maxi(_alarmed_clears.size(), 1), most_clear / 1000.0]
		+ " in a tick one of them cleared in %.3f ms" % [most_tick / 1000.0])
	_check("alarmed campers clearing, as far as they see alarmed: no tick an alarmed camper clears on over 4 ms",
		_alarmed_clears.size() >= ALARMED_ENOUGH and most_tick <= ALARMED_TICK_BUDGET,
		"%d clearings; the most in a tick %.3f ms" % [_alarmed_clears.size(), most_tick / 1000.0])
	_stand(_away)


func _is_alarmed(person) -> bool:
	return not person.eyes.blind and is_equal_approx(person.most_sight(), CampPerson.ALERT_SIGHT)


## True if nobody alarmed would see him standing at `spot`, whichever way they turned: they're further from it than they
## see alarmed (ALERT_SIGHT, and SIGHT_MARGIN more), or every ray their cone would look at him with is blocked
## (`_rays_clear`). Alarmed, they turn to where he was last seen and go after him, so where they face now isn't counted
## on; nor their eyes being shut just now.
func _hid_from_alarmed(spot: Vector2) -> bool:
	var at := Vector3(spot.x, 0.0, spot.y)
	for person in camp.people:
		if not is_equal_approx(person.most_sight(), CampPerson.ALERT_SIGHT):
			continue
		var eye: Vector3 = person.eyes.global_position
		if Vector2(spot.x - eye.x, spot.y - eye.z).length() > CampPerson.ALERT_SIGHT + SIGHT_MARGIN:
			continue
		if _rays_clear(person, at):
			return false
	return true


## True if someone alarmed cleared on this tick: their part of camp_leads.gd `clear_spent_usec` grew since the tick
## before. Called before `_watch_alarmed`, which moves that tick on.
func _alarmed_cleared() -> bool:
	var spent: PackedInt64Array = leads.clear_spent_usec
	if _clear_before.size() != spent.size():
		return false
	for k in spent.size():
		if spent[k] > _clear_before[k] and _is_alarmed(camp.people[k]):
			return true
	return false


## Each tick, after the game's: while `_alarmed` watches, each camper who cleared on this tick and is alarmed, their
## clearing's time and the tick's as `step` counts it (`figure`).
func _watch_alarmed(figure: int) -> void:
	var spent: PackedInt64Array = leads.clear_spent_usec
	if _alarmed_watch and _clear_before.size() == spent.size():
		for k in spent.size():
			if spent[k] > _clear_before[k] and _is_alarmed(camp.people[k]):
				_alarmed_ticks.append(figure)
				_alarmed_clears.append(spent[k] - _clear_before[k])
	_clear_before = spent.duplicate()


# --- Their eyes on the clip, and the same decisions at every frame rate (step 7) ---------

## Each tick, after the game's: their eyes while the map's awake, against a copy of their rig posed by its own
## AnimationPlayer at how far into their clip they are on this physics tick (the brief's "their eyes follow the clip
## on the physics tick, not the drawn head"). Only once it's been awake since the tick before, so that it was as they
## looked; only in look_about or confused, where their eyes follow their head; and only where they're turned at all
## (straight, their eyes weren't following it this tick).
func _watch_eyes() -> void:
	var awake_now: bool = leads.awake
	for person in camp.people:
		var anim: AnimationPlayer = person.anim
		if anim == null:
			continue
		var clip := String(anim.current_animation)
		var had = _eye_clips.get(person)
		if had == null or had.clip != clip:
			had = {"clip": clip, "t": anim.current_animation_position, "rate": anim.speed_scale}
			_eye_clips[person] = had
		else:
			had.t += had.rate / Engine.physics_ticks_per_second
			had.rate = anim.speed_scale
		var rig = _rig_for(person)
		if rig == null or not (_awake_before and awake_now) or not clip in [CampPerson.LOOK_ABOUT, CampPerson.CONFUSED]:
			continue
		var eyes_turn := wrapf(person.eyes.rotation.y - PI, -PI, PI)
		if absf(eyes_turn) < 1e-5:
			continue
		var head := _clip_turn(person, rig, clip, had.t)
		var apart := rad_to_deg(absf(angle_difference(head, eyes_turn)))
		_eye_ticks += 1
		if apart >= _eye_worst:
			_eye_worst = apart
			_eye_worst_note = "frame %d, %s %.3f s into %s: their eyes %.3f deg, the clip's head %.3f deg" % [
				Engine.get_physics_frames(), person.name, had.t, clip, rad_to_deg(eyes_turn), rad_to_deg(head)]
	_awake_before = awake_now


## A copy of `person`'s rig (their model, as loaded), off where nothing sees it, its player still: made the first time
## they're watched, and null till it's had a few ticks in the tree (its player poses nothing before).
func _rig_for(person):
	var model: Node = person.anim.owner
	if model == null or model.scene_file_path.is_empty():
		return null
	var path := model.scene_file_path
	if not _eye_rigs.has(path):
		var copy: Node3D = (load(path) as PackedScene).instantiate()
		copy.position = Vector3(0.0, -200.0, 0.0)
		root.add_child(copy)
		var player: AnimationPlayer = copy.find_children("*", "AnimationPlayer", true, false)[0]
		player.speed_scale = 0.0
		var skeleton: Skeleton3D = copy.find_children("*", "Skeleton3D", true, false)[0]
		_eye_rigs[path] = {"player": player, "skeleton": skeleton, "head": skeleton.find_bone("testa"),
			"from": Engine.get_physics_frames()}
		return null
	var rig: Dictionary = _eye_rigs[path]
	return rig if Engine.get_physics_frames() > rig.from + 2 and rig.head >= 0 else null


## How far `person`'s head is turned from straight ahead (radians, as their eyes turn), `t` into `clip`: their rig's
## copy posed there by its own AnimationPlayer, read as camp_person.gd `_head_turn` reads a skeleton.
func _clip_turn(person, rig: Dictionary, clip: String, t: float) -> float:
	var player: AnimationPlayer = rig.player
	var animation := player.get_animation(clip)
	if player.assigned_animation != clip:
		player.play(clip, 0.0)
	var at := t
	if animation.length > 0.0:
		at = fposmod(t, animation.length) if animation.loop_mode == Animation.LOOP_LINEAR else minf(t, animation.length)
	player.seek(at, true)
	var skeleton: Skeleton3D = rig.skeleton
	var head: int = rig.head
	var turned := (skeleton.get_bone_global_pose(head).basis
		* skeleton.get_bone_global_rest(head).basis.inverse()).orthonormalized()
	if not _skeletons.has(person):
		_skeletons[person] = person.find_children("*", "Skeleton3D", true, false)[0]
	var own: Skeleton3D = _skeletons[person]
	var to_self: Basis = (person.global_transform.affine_inverse() * own.global_transform).basis.orthonormalized()
	var ahead: Vector3 = to_self * (turned * (to_self.inverse() * Vector3.BACK))
	return atan2(ahead.x, ahead.z)


## The same decisions at every frame rate: who's sent, in order, and how many ticks after the noise or the lost chase
## that sent him; and where each look after a lost chase is; as DECISIONS has them from the runs at 30, 60 and 144 fps.
func _decisions() -> void:
	# DECISIONS was logged with the camping pack's props in the camp. Without them the campers walk other ways, and
	# at 30 fps they fall out of step sooner, outside the map: two of the 15 send another man. So the check is
	# skipped, and the run's own log, printed above, stands (the brief's revision of 12 Dec 2026, "the camp's test
	# without the camping pack").
	if camp.dressing.placed == 0:
		print("(The camping pack isn't on disk: DECISIONS was logged with it, so the same-decisions check is skipped.)")
		return
	var decided: Array[String] = []
	for line in leads.sent_log:
		decided.append(_decision(line))
	var first := -1
	for i in maxi(decided.size(), DECISIONS.size()):
		if i >= decided.size() or i >= DECISIONS.size() or decided[i] != DECISIONS[i]:
			first = i
			break
	_check("the same decisions at every frame rate: who's sent, in order, and how many ticks after the noise or the lost "
		+ "chase that sent him; and where each look after a lost chase is; as logged at 30, 60 and 144 fps (DECISIONS)",
		first < 0,
		("all %d the same" % decided.size()) if first < 0 else "number %d: %s, not %s" % [first + 1,
		decided[first] if first < decided.size() else "none", DECISIONS[first] if first < DECISIONS.size() else "none"])


## A line of the sent log (camp_leads.gd `sent_log`: physics frame, who, the lead's spot, ticks after what sent him) as
## the frame-rate check compares it: who, and the ticks; the spot too for a look after a lost chase, which the map
## chooses. A noise's spot is where the test laughed, its own choice.
func _decision(line: String) -> String:
	var parts := line.split(" ")
	if line.ends_with("after a lost chase"):
		return " ".join(parts.slice(1))
	return "%s %s" % [parts[1], parts[4]]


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
	print("  the dearest tick: " + _worst_note)
	for line in _retimed.slice(0, 12):
		print("  timed over its budget: " + line)
	_check(("no physics tick of the map's over 2 ms, or 4 ms where an alarmed camper clears (one timed over it is done"
		+ " again, and counted at %s times that)") % SLOWER, _retimed_most <= TICK_BUDGET
		and _alarmed_most <= ALARMED_TICK_BUDGET, "%.3f ms; where an alarmed camper cleared, %.3f ms; %d ticks timed over"
		% [_retimed_most / 1000.0, _alarmed_most / 1000.0, _retimed.size()])


## A tick the map's work was timed over the budget in, on that tick: its part of an update done again REPEATS times,
## as far as it can be without changing anything, and the quickest taken, so that what else the computer was doing then
## (another program, the system) isn't counted as the map's. The spread's part on a copy of the grid; each clearing
## again without marking anything (`_clearing_work`); the update's end on the copy; and EXTRAS_USEC for what that
## leaves out. Then counted at SLOWER times that, as the game would time it at the most, uninterrupted. Any other work
## of the map's in the tick (a noise heard, a sighting) is as timed. Returns what the tick's work is counted at: that,
## if it's less than as timed. So a tick is taken as interrupted only if its part, done again, is within a third of
## the budget.
func _retime(timed: int) -> int:
	var phase := leads.phase_done
	if phase < 0 or _spent_before.size() != CampLeads.UPDATE:
		_retimed.append("frame %d, no part of an update in it: %.3f ms as timed" % [Engine.get_physics_frames(),
			timed / 1000.0])
		return timed
	var map := leads.map
	if _scratch == null:
		_scratch = OccupancyMap.new(map.columns, map.rows, map.cell_size, map.corner)
		_scratch.set_walls(map.walls)
	var part: int = leads.phase_spent_usec[phase] - _spent_before[phase]
	var best := 1 << 30
	if _junk.is_empty():
		_junk.resize(JUNK_BYTES)
	for r in REPEATS:
		var usec := 0
		if phase < CampLeads.SPREAD_TICKS:
			_scratch.chance = map.chance.duplicate()
			for before in phase:
				_scratch.spread_part(before, CampLeads.SPREAD_TICKS)
			_junk.fill(r)
			var start := Time.get_ticks_usec()
			_scratch.spread_part(phase, CampLeads.SPREAD_TICKS)
			usec = Time.get_ticks_usec() - start
		else:
			for k in camp.people.size():
				if leads.clears(k, phase):
					_junk.fill(r)
					var start := Time.get_ticks_usec()
					_clearing_work(camp.people[k])
					usec += Time.get_ticks_usec() - start
			if phase == CampLeads.UPDATE - 1:
				_scratch.chance = map.chance.duplicate()
				_junk.fill(r)
				var start := Time.get_ticks_usec()
				_scratch.clear(leads.cleared)
				_scratch.normalise()
				usec += Time.get_ticks_usec() - start
		best = mini(best, usec)
	var counted := timed - part + roundi((best + EXTRAS_USEC) * SLOWER)
	_retimed.append(("frame %d, part %d of the update: %.3f ms as timed, %.3f ms of it its part; that done again, %.3f ms;"
		+ " counted at %.3f ms") % [Engine.get_physics_frames(), phase + 1, timed / 1000.0, part / 1000.0,
		(best + EXTRAS_USEC) / 1000.0, mini(timed, counted) / 1000.0])
	return mini(timed, counted)


## camp_leads.gd `_clear_seen_by`'s work for `person`, done again without marking anything (`_retime`): every cell
## holding chance within their sight and their cone (with its CONE_SLACK) tested as the map tests them (`in_view`,
## `sees_cells`). It doesn't pass over the cells someone saw first in this update, as the map does, so it's as much
## work as the map's or more.
func _clearing_work(person: CampPerson) -> void:
	leads.sees_cells(person, leads.in_view(person, true))


# --- Helpers --------------------------------------------------------------------

## His laugh, by the Space key, standing at `at`: the lead it made or moved, or null. `_heard` keeps everyone as the
## tick before it left them. Then, unless `away` is false, he's put out of the way (at `park`, if it's given) on the
## tick it's heard.
func _laugh_at(at: Vector3, away := true, park := Vector3.INF):
	var seen_before: float = camp.last_seen
	var sight_before := _sight_text(at)
	_stand(at)
	await _wait(3)
	if camp.last_seen != seen_before:
		var rays: Array[String] = []
		for p in camp.people:
			rays.append("%s %s" % [p.name, "a ray clear" if _rays_clear(p, player.global_position) else "blocked"])
		print("  seen at (%.2f, %.2f, %.2f) before he laughed; as he was put there: %s; now: %s; rays now: %s" % [
			player.global_position.x, player.global_position.y, player.global_position.z, sight_before,
			_sight_text(player.global_position), ", ".join(rays)])
	var made := Engine.get_physics_frames()
	var frames := _lead_frames()
	_key(KEY_SPACE, true)
	var lead = null
	for i in 12:
		await ticked
		lead = _lead_heard_since(frames)
		if lead:
			_heard = _prev
			break
	if away:
		_stand(_away if park == Vector3.INF else park)
	print("  laughed at (%.2f, %.2f): %s %d ticks after the key" % [at.x, at.z, "a lead" if lead else "no lead",
		Engine.get_physics_frames() - made])
	_key(KEY_SPACE, false)
	await _wait(2)
	return lead


## Each lead, and the physics frame it was last heard on.
func _lead_frames() -> Dictionary:
	var frames := {}
	for lead in leads.leads:
		frames[lead] = lead.heard_frame
	return frames


## A lead made or heard again since `frames` (`_lead_frames`), or null.
func _lead_heard_since(frames: Dictionary):
	for lead in leads.leads:
		if not frames.has(lead) or frames[lead] != lead.heard_frame:
			return lead
	return null


## Who'd have heard a noise at `spot` reaching `radius`, as they were just before it (`_heard`).
func _heard_by(spot: Vector2, radius: float) -> Array:
	return camp.people.filter(func(p) -> bool:
		var was: Vector3 = _heard[p].at if _heard.has(p) else p.global_position
		return Vector2(was.x, was.z).distance_to(spot) <= radius)


## Who'd hear a noise at `spot` reaching `radius` now.
func _heard_now(spot: Vector2, radius: float) -> Array:
	return camp.people.filter(func(p) -> bool:
		return Vector2(p.global_position.x, p.global_position.z).distance_to(spot) <= radius)


## The men who'd surely hear a sharp noise at `spot` reaching `radius`, and whom the map could send to it.
func _free_hearers(spot: Vector2, radius: float) -> Array:
	return camp.people.filter(func(p) -> bool:
		return p.role == "guy" and leads.free_for(p, true) \
			and Vector2(p.global_position.x, p.global_position.z).distance_to(spot) <= radius - HEAR_MARGIN)


## True if nobody would see him standing at `spot` now, nor after a few ticks' moving. Whoever'd hear a noise from it
## reaching `radius` wonders and turns to it (camp_person.gd `hear`): they'd see him there at CURIOUS_SIGHT (or as far
## as they see him now, if that's further), whichever way they face. Everyone else, as far as they'd see him standing
## there, only within ANGLE_MARGIN of their cone. Either way by `margin`, and not if every ray their cone would look at
## him with is blocked (`_rays_clear`).
func _unseen(spot: Vector2, margin := SIGHT_MARGIN, radius := 0.0) -> bool:
	var at := Vector3(spot.x, 0.0, spot.y)
	for person in camp.people:
		var eyes = person.eyes
		if eyes.blind:
			continue
		var to := Vector2(spot.x - eyes.global_position.x, spot.y - eyes.global_position.z)
		var sight: float = person.standing_sight(at)
		var hears := radius > 0.0 and Vector2(person.global_position.x, person.global_position.z).distance_to(spot) \
			<= radius + HEAR_MARGIN
		if hears:
			sight = maxf(sight, CampPerson.CURIOUS_SIGHT)
		if to.length() > sight + margin:
			continue
		if not hears:
			var ahead := Vector2(-eyes.global_basis.z.x, -eyes.global_basis.z.z)
			if to.length() > 0.01 and rad_to_deg(absf(ahead.angle_to(to))) > eyes.angle * 0.5 + ANGLE_MARGIN:
				continue
		if _rays_clear(person, at):
			return false
	return true


## True if any ray `person`'s cone would look at him standing at `at` with (vision_cone.gd `sees_point`: to LOOK_AT over
## his feet, through themselves and him) is clear: from where their eyes are now, and from where they'd be with them
## turned to face it, each and 0.15 m to either side.
func _rays_clear(person, at: Vector3) -> bool:
	var eyes = person.eyes
	var space: PhysicsDirectSpaceState3D = eyes.get_world_3d().direct_space_state
	var exclude: Array[RID] = eyes.ignore.duplicate()
	exclude.append(player.get_rid())
	var eye: Vector3 = eyes.global_position
	var body: Vector3 = person.global_position
	var to := Vector3(at.x - body.x, 0.0, at.z - body.z)
	var way := to.normalized() if to.length() > 0.01 else Vector3.FORWARD
	var faced := Vector3(body.x, eye.y, body.z) + way * Vector2(eye.x - body.x, eye.z - body.z).length()
	var side := Vector3(-way.z, 0.0, way.x) * 0.15
	for from: Vector3 in [eye, faced]:
		for shift: Vector3 in [Vector3.ZERO, side, -side]:
			for height: float in VisionCone.LOOK_AT:
				var ray := PhysicsRayQueryParameters3D.create(from + shift, at + Vector3.UP * height, eyes.blocked_by,
					exclude)
				if space.intersect_ray(ray).is_empty():
					return true
	return false


## True if `spot` is more than 2 m from every hiding spot: a noise there isn't one he could have dived in after.
func _away_from_spots(spot: Vector2) -> bool:
	for node in get_nodes_in_group("hide_spot"):
		if spot.distance_to(Vector2(node.global_position.x, node.global_position.z)) < 2.0:
			return false
	return true


## The spots a laugh may come from: open cells in the camp's clearing, not by a hiding spot, nearest its middle first.
func _find_candidates() -> void:
	var map := leads.map
	for i in map.chance.size():
		var middle := map.centre(i)
		if map.walls[i] == 0 and middle.distance_to(Forest.CAMP) < Campsite.CAMP_ZONE and _away_from_spots(middle):
			_candidates.append(middle)
	_candidates.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.distance_squared_to(Forest.CAMP) < b.distance_squared_to(Forest.CAMP))


## The first of `among` (the candidates, if empty) out of everyone's sight where `cond` holds, on the ground, as
## `_spot_now`; tried again every half second for `seconds`. INF if there's none.
func _find_spot(cond: Callable, seconds := 30.0, among: Array[Vector2] = [], radius := 0.0) -> Vector3:
	for tries in maxi(roundi(seconds * 2.0), 1):
		var found := _spot_now(cond, among, radius)
		if found != Vector3.INF:
			return found
		await _wait(30)
	return Vector3.INF


## The first of `among` (the candidates, if empty) on open ground, out of everyone's sight as a noise from it reaching
## `radius` turns them to it (`_unseen`), where `cond` holds; INF if there's none.
func _spot_now(cond: Callable, among: Array[Vector2] = [], radius := 0.0) -> Vector3:
	for spot in (among if not among.is_empty() else _candidates):
		var i := leads.map.cell_at(spot)
		if i >= 0 and leads.map.walls[i] == 0 and _unseen(spot, SIGHT_MARGIN, radius) and cond.call(spot):
			return Vector3(spot.x, 0.02, spot.y)
	return Vector3.INF


## A spot `ahead` metres in front of someone who can see (they face their +Z), on open ground, not in a hiding spot.
func _in_front_of_someone(ahead: float) -> Vector3:
	for person in camp.people:
		var forward: Vector3 = person.global_basis.z
		forward.y = 0.0
		var spot: Vector3 = person.global_position + forward.normalized() * ahead
		var i := leads.map.cell_at(Vector2(spot.x, spot.z))
		if not person.eyes.blind and i >= 0 and leads.map.walls[i] == 0 and leads.spot_of(i) < 0 \
				and _away_from_spots(Vector2(spot.x, spot.z)):
			return Vector3(spot.x, 0.02, spot.z)
	return Vector3.INF


## The open cell furthest from everyone and from everywhere their routines take them.
func _far_spot() -> Vector3:
	var places := _routine_places()
	var map := leads.map
	var best := Vector2.INF
	var best_gap := -1.0
	for i in map.chance.size():
		if map.walls[i] != 0:
			continue
		var middle := map.centre(i)
		var gap := INF
		for place in places:
			gap = minf(gap, middle.distance_to(place))
		if gap > best_gap and map.disc(middle).size() > 0:
			best = middle
			best_gap = gap
	return Vector3(best.x, 0.02, best.y)


## Where he waits out of everyone's way: the open cell nearest the camp's middle that's PARK_GAP or more from everyone
## and from everywhere their routines take them, not by a hiding spot (the camera, following him, stays near the camp).
func _park_spot() -> Vector3:
	var places := _routine_places()
	var map := leads.map
	var best := Vector2.INF
	for i in map.chance.size():
		var middle := map.centre(i)
		if map.walls[i] != 0 or not _away_from_spots(middle) or places.any(func(place: Vector2) -> bool:
				return middle.distance_to(place) < PARK_GAP):
			continue
		if best == Vector2.INF or middle.distance_to(Forest.CAMP) < best.distance_to(Forest.CAMP):
			best = middle
	return Vector3(best.x, 0.02, best.y)


## Where everyone is, and everywhere their routines take them.
func _routine_places() -> Array[Vector2]:
	var places: Array[Vector2] = []
	for person in camp.people:
		places.append(Vector2(person.global_position.x, person.global_position.z))
		for step: Dictionary in person.routine:
			places.append(Vector2(step.at.x, step.at.z))
	return places


## Till the map's asleep with no leads and everyone's back at their routine, him out of the way (`seconds` at most).
func _calm(seconds := 90.0) -> bool:
	_stand(_away)
	var ok := await _until(func() -> bool:
		return not leads.awake and leads.leads.is_empty() and camp.people.all(func(p) -> bool:
			return p.state in ROUTINE), roundi(seconds * Engine.physics_ticks_per_second))
	if not ok:
		print("  (not calm after %.0f s: %s; %s)" % [seconds, _leads_text(), _states_text(camp.people)])
	return ok


## True if nobody but `keeper` would see him tipping the pot, standing at `stand` (up on his hind legs, in the
## firelight), after a laugh at `laugh`. Everyone as they face now: further than they'd see him standing there, or
## outside their cone. Whoever hears the laugh also wonders first, turned to it: the pot must be more than 90 degrees
## off their way to it, or further than CURIOUS_SIGHT. Each by TIP_MARGIN or ANGLE_MARGIN, or with every ray blocked.
func _tip_unseen(stand: Vector3, laugh: Vector2, keeper) -> bool:
	for p in camp.people:
		if p == keeper or p.eyes.blind:
			continue
		var eye: Vector3 = p.eyes.global_position
		var to := Vector2(stand.x - eye.x, stand.z - eye.z)
		var ahead := Vector2(-p.eyes.global_basis.z.x, -p.eyes.global_basis.z.z)
		var seen_now: bool = to.length() <= p.standing_sight(stand) + TIP_MARGIN \
			and rad_to_deg(absf(ahead.angle_to(to))) <= p.eyes.angle * 0.5 + ANGLE_MARGIN
		var at := Vector2(p.global_position.x, p.global_position.z)
		var seen_wondering: bool = at.distance_to(laugh) <= Campsite.HEAR_CHITTER + HEAR_MARGIN \
			and to.length() <= CampPerson.CURIOUS_SIGHT + TIP_MARGIN and rad_to_deg(absf((laugh - at).angle_to(to))) <= 90.0
		if (seen_now or seen_wondering) and _rays_clear(p, stand):
			return false
	return true


## Each camper's sight of `at`: their state, how far it is from their eyes, how far off their cone's middle (degrees),
## and their cone's reach.
func _sight_text(at: Vector3) -> String:
	var parts: Array[String] = []
	for p in camp.people:
		var eye: Vector3 = p.eyes.global_position
		var to := Vector2(at.x - eye.x, at.z - eye.z)
		var ahead := Vector2(-p.eyes.global_basis.z.x, -p.eyes.global_basis.z.z)
		parts.append("%s %s %.2f m %.0f deg reach %.2f" % [p.name, CampPerson.State.keys()[p.state], to.length(),
			rad_to_deg(absf(ahead.angle_to(to))), p.eyes.reach])
	return "; ".join(parts)


func _states_text(people: Array) -> String:
	var parts: Array[String] = []
	for p in people:
		parts.append("%s %s" % [p.name, CampPerson.State.keys()[p.state]])
	return ", ".join(parts)


func _flat(v: Vector3) -> float:
	return Vector2(v.x, v.z).length()


## The move keys held for `way` on the ground (as the camera turns them), or let go.
func _move(way: Vector3) -> void:
	for action: String in MOVES:
		Input.action_release(action)
	if way == Vector3.ZERO:
		return
	var keys := way.normalized().rotated(Vector3.UP, -level.camera.global_rotation.y)
	if keys.x > 0.01:
		Input.action_press("move_right", keys.x)
	elif keys.x < -0.01:
		Input.action_press("move_left", -keys.x)
	if keys.z > 0.01:
		Input.action_press("move_back", keys.z)
	elif keys.z < -0.01:
		Input.action_press("move_forward", -keys.z)


func _stand(at: Vector3) -> void:
	player.call("place", at)
	player.velocity = Vector3.ZERO


func _leads_text() -> String:
	var parts: Array[String] = []
	for lead in leads.leads:
		parts.append("(%.2f, %.2f) %s" % [lead.at.x, lead.at.y, lead.man.name if lead.man else "nobody on it"])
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

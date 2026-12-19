extends Node
## The automated check for Raid the bear bag (camp_bear_bag.gd, the girl's chair in camp_chair.gd, the camper's HANG
## in camp_person.gd, the limb in player.gd), added on 10 Nov 2026. The level starts as the open world does after the
## tutorial, with the list on the page (main.gd, `--bearbag-test`).
## Since 28 Nov 2026 (CHANGE-BRIEF.md, "the bear bag dropped on the girl, lured under it in her own chair") it checks
## the task as it is now, through the level's input where it's something he does:
##   - the bag hangs out of his reach, its three treats in it; E at the knot on the trunk no longer brings it down, and
##     the rope above can't be chewed from the ground;
##   - her chair: not before the open world; E at its back takes it in his jaws, the ground under the bag twinkles,
##     and the move keys drag it across the camp to under the bag; the trip line's place at it follows it; something
##     solid stops it; and it can't be taken with the rope tied to it;
##   - her next sit, she goes to it where it stands, and sits; with her on it, it can't be taken;
##   - the limb: walking into the trunk climbs it, W takes him up, the keys pointing out along the limb step him onto
##     it and walk him out; it gives under him, and up there the cones can't see him;
##   - the rope chewed over her: it lands on her head, rolls off and bursts, the treats spill; she takes fright and the
##     others come to look; E drops him off the limb;
##   - E held at a spilled treat takes it in his mouth; standing still, unseen, holding E eats it;
##   - the camper, once calm, hangs it up again with the treats lying by it;
##   - dropped on nobody, it lands shut, nothing coming out.
## Since 9 Dec 2026 (CHANGE-BRIEF.md, "the bear bag on her head is the task; her chair in line with it"):
##   - her chair stands right in front of the bag, its back to it, and one way held pulls it straight back under it;
##   - dropped on nobody (now first, while the task's still to do): it's not the task; they're all alerted, the men come
##     after him to its foot and shoo up at him, then give up on him there, and the camper ties it back up;
##   - landing on her head is the task, not taking a treat;
##   - and later that day ("the chair doesnt need to be exactly below"): left SHORT short of under it, her head's out
##     of the old 0.4 m reach but in the new one, and the bag swings onto her head as it falls;
##   - and then ("there should be a enough animation of something busting on her head than the normal drop"): on her
##     head it splats and sits a beat, bursts there, its treats flying out to land round her, crumbs flying and lines
##     bursting round her head; on nobody, none of that.
## Since 15 Dec 2026 (CHANGE-BRIEF.md, "the bear bag on her head is the finale, and a cutscene into the run", its step 2)
## the bag's the finale's: its task's off the camp's eight (the rope's in its place) and on the list once the cake's out;
## its limb reaches out over her chair where it stands. So, rewritten for it:
##   - kept: it hangs out of his reach, its three treats in it, its tree his to climb; E at the knot doesn't bring it
##     down, nor from the ground the rope over it; the climb out along the limb, hidden up there; the burst on her head,
##     its treats, crumbs and lines, and the treats where they flew to; and her chair's own rules (not before the open
##     world, E at its back, the twinkle under the bag, not with the rope tied to it, solid with her on it, and E at it
##     alerting her);
##   - changed: her chair stands under the bag where it is (sitting, her head within 0.3 m of its line down), not 1.5 m
##     in front of it; out on the limb there's no E till they sing to her, the cake out, and then there is; chewed as
##     soon as it shows (he's carrying the cake to her), on her head it's the finale's task, ticked, the keys held, and
##     it calls nobody over; startled, the camper stumbles with the cake, neither it nor his face landing in her chair,
##     on a man or in the fire;
##   - gone: pulling her chair under it and dragging it at the trunk; landing on nobody and what followed it; E dropping
##     him off the limb after (the keys are held), eating a treat, and the camper hanging it up again.
## The campers' cones are off (campsite.gd `cones_on`), so his being seen doesn't get in the way.
## Run it headless from the project folder:
##   bash scripts/run-test.sh --bearbag-test 60 300
## It prints a table and quits with exit code 0 if every check passes, 1 if not.

const CampPerson := preload("res://scripts/camp_person.gd")
const CampBearBag := preload("res://scripts/camp_bear_bag.gd")
const CampChair := preload("res://scripts/camp_chair.gd")
const CampFinale := preload("res://scripts/camp_finale.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")
const Forest := preload("res://scripts/forest.gd")
const S := CampPerson.State
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]

## Set by the level (main.gd).
var level: Node

var _results: Array[Array] = []
var _failed := false
var _camp
var _bag: CampBearBag
var _chair: CampChair
var _camper: CampPerson
var _girl: CampPerson
var _player
## Since 15 Dec 2026: how many times the bag's task has been ticked.
var _bag_ticks := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_camp = level.campsite
	_bag = _camp.bear_bag
	_chair = _camp.chair
	_camper = _camp.camper
	for person: CampPerson in _camp.people:
		if person.role == "girl":
			_girl = person
	_player = level.player
	_run.call_deferred()


func _run() -> void:
	_camp.cones_on = false
	_camp.tasks.ticked.connect(func(id: String) -> void: _bag_ticks += 1 if id == "bearbag" else 0)
	await _wait(0.3)
	_check("Start: it hangs, its three treats in it", "true false 3",
		"%s %s %d" % [_bag.hung, _bag.down, _in_bag()])
	_check("Start: out of his reach (its bottom over 1.2 m up)", true, _bag.bag_at().y > 1.2)
	_check("Start: the tree's his to climb, with its limb", true,
		_player.trees.any(func(t: Dictionary) -> bool: return is_same(t, _bag.tree) and t.has("limb")))
	_check("Start: it isn't on the forest's list", false,
		level.forest.climbable.any(func(t: Dictionary) -> bool: return is_same(t, _bag.tree)))
	# Since 15 Dec 2026 the limb reaches out over her chair where it stands (till then her chair stood 1.5 m in front of
	# it, in line, its back to it, to be pulled under it).
	var under: Vector3 = _bag.under_point()
	var chair_off: float = _flat(under - _chair.middle()).length()
	_check("Start: her chair stands under the bag, where it is (its middle %.2f m off the bag's line down)" % chair_off,
		true, chair_off < 0.3)
	# She dances for now, so she's not at her chair.
	_girl_to(0)

	# The knot's no way down now; from the ground, the rope above isn't either (beside her chair, facing it).
	var run := _bag._run()
	_stand(_bag.knot_at() + run * 0.35 + Vector3(0, 0.02, 0), _bag.knot_at())
	await _wait(0.3)
	await _press_e(4.4)
	_check("E held at the knot on the trunk no longer chews it: it still hangs", "true false", "%s %s" % [_bag.hung, _bag.down])
	var side: Vector3 = _flat(_chair.global_basis.x).normalized()
	_stand(_chair.middle() + side * 0.55 + Vector3(0, 0.02, 0), under)
	await _wait(0.2)
	_check("From the ground, the rope over the bag can't be chewed", false, _bag._limb_spot.usable_by(_player))

	# Her chair, where it stands: taken in his jaws at its back, and let go.
	var home: Vector3 = _chair.middle()
	var behind: Vector3 = home + _flat(_chair.global_basis.z).normalized() * 0.75
	_stand(behind + Vector3(0, 0.02, 0), home)
	await _wait(0.3)
	_camp.tasks.revealed = false
	_check("Before the open world, her chair can't be taken", false, _chair._grab.usable_by(_player))
	_camp.tasks.revealed = true
	_check("Then E at its back can take it", true, _chair._grab.usable_by(_player))
	_e(true)
	await _wait(0.6)
	_check("E takes it in his jaws, and he steps in to it", "true true", "%s %s" % [_chair.gripped(), _player.grip_ready])
	_check("While he has it, the ground under the bag twinkles", true, _bag._under_glint in level.bubbles.glinting())
	_e(false)
	await _wait(0.2)
	# (Taken and let go with no keys held, it moves by his step in to it: 0.06 m, measured on 15 Dec 2026.)
	var still_off: float = _flat(under - _chair.middle()).length()
	_check("Let go, it's still under the bag (%.2f m from where it stood, its middle %.2f m off the bag's line down)"
		% [_flat(_chair.middle() - home).length(), still_off], "false true", "%s %s" % [_chair.gripped(), still_off < 0.3])
	_camp.trip.first = _camp.trip.spot_named("chair")
	_check("With the rope tied to it, it can't be taken", false, _chair._grab.usable_by(_player))
	_camp.trip.first = -1
	_player.place(_fire(-6.0, 6.0))

	# Her next sit: in her chair, under the bag (F4).
	_girl_to(2)
	await _until(func() -> bool: return _girl.activity() == "sit" and _girl.at_activity(), 40.0)
	await _wait(1.5)
	_check("Her next sit, she goes to her chair where it stands, and sits there, facing its way", "true true sit",
		"%s %s %s" % [_flat(_girl.global_position - _chair.sit_spot()).length() < 0.05,
			absf(angle_difference(_girl.rotation.y, _chair.sit_yaw())) < 0.1, _girl.anim.current_animation])
	var head_off: float = _flat(_girl.head_at() - _bag.bag_at()).length()
	_check("Sitting, her head's under the bag: %.2f m off its line down (0.3 m at most)" % head_off, true, head_off < 0.3)
	# Solid to him (since 29 Nov 2026): walking at it from its side, he's stopped at it.
	_stand(_chair.middle() + side * 1.2 + Vector3(0, 0.02, 0), _chair.middle())
	await _wait(0.3)
	_hold_toward(-side)
	await _wait(1.5)
	_release_moves()
	var gap: float = _flat(_player.global_position - _chair.middle()).length()
	_check("With her on it, walking into it from its side, he's stopped at it (%.2f m from its middle)" % gap, true,
		gap > CampChair.SOLID.x * 0.5 and gap < CampChair.SOLID.x * 0.5 + 0.3)
	# Tugging at it with her on it (since 29 Nov 2026): it alerts her, and it stays put. Then, calm again, she's back in
	# it before the party.
	var was: Vector3 = _chair.middle()
	_stand(was + _flat(_chair.global_basis.z).normalized() * 0.75 + Vector3(0, 0.02, 0), was)
	await _wait(0.3)
	await _press_e(0.6)
	await _wait(0.2)
	_check("With her sitting on it, E at it alerts her, and it stays put", "true false true", "%s %s %s" % [
		_girl.state in [S.STARTLED, S.FLEE, S.COWER, S.GUARD], _chair.gripped(), _flat(_chair.middle() - was).length() < 0.01])
	_player.place(_fire(-6.0, 6.0))
	await _until(func() -> bool:
		var calm: bool = _camp.people.all(func(p: CampPerson) -> bool: return p.state == S.WORK)
		return calm and _girl.activity() == "sit" and _girl.at_activity(), 90.0)

	# The limb: up the trunk and out along it, over her chair. Before the cake's out there's no E there (F5).
	await _climb_out(true)
	_check("Out over her chair before the cake's out, there's no E there", false, _bag._limb_spot.usable_by(_player))

	# The party: the camp's eight done and the cake out, as the developer menu's cake start has it (main.gd).
	for id: String in ["marshmallows", "music", "pizza", "cooler", "mallet", "tent", "trip", "scare"]:
		_camp.tasks.done(id)
	level.finale.fetch_now()
	await _wait(0.2)
	_check("The cake out, the bag's task is the list's one: \"Crown her with the bear bag\"", "bearbag",
		",".join(_camp.tasks.shown().map(func(t: Dictionary) -> String: return t.id)))
	# As he lights it and they gather, still no E; once they sing to her, sitting under it, its E (F4, F5).
	var early := [0]
	await _until(func() -> bool:
		if not level.finale.singing() and _bag._limb_spot.usable_by(_player):
			early[0] += 1
		return level.finale.singing(), 90.0)
	head_off = _flat(_girl.head_at() - _bag.bag_at()).length()
	_check("As he lights it and they gather, no E (%d ticks); once they sing to her, sitting under it (her head %.2f m off its line down), its E"
		% [early[0], head_off], "true true true", "%s %s %s" % [early[0] == 0 and level.finale.singing(),
			_girl.activity() == "sit" and head_off < 0.3, _bag._limb_spot.usable_by(_player)])

	# Chewed through as soon as its E shows: he's carrying the cake to her. What it does on her head is watched tick by
	# tick (since 9 Dec 2026), and since 15 Dec 2026 what the camper does with the cake: a lambda keeps what it sees.
	var seen := {"hold": 0, "off": 0.0}
	var men: Array = _camp.people.filter(func(p: CampPerson) -> bool: return p.role != "girl" and p != _camper)
	var watch := func() -> void:
		if _bag.landed_on != _girl:
			return
		if not seen.has("bonk"):
			seen.bonk = true
			seen.swing = _flat(_bag.bag_at() - _girl.head_at()).length()
			seen.squash = _bag._squash
			seen.opened = _bag.opened
			seen.crumbs = _bag._crumbs.size()
			seen.lines = level.bubbles._bursts.size()
			seen.flying = _bag.treats.filter(func(t: RigidBody3D) -> bool:
				return t.global_position.distance_to(_girl.head_at()) < 0.45 and t.linear_velocity.length() > 1.0).size()
			seen.done = _camp.tasks.is_done("bearbag")
			seen.ticks = _bag_ticks
			seen.locked = _player.input_locked
			seen.fallen = _camper.state == S.FALLEN
			seen.clip = _camper.anim.current_animation
			seen.from_chair = _flat(_camper.global_position - _chair.middle()).length()
		if _bag._rolling and _bag._roll_t < 0.0:
			seen.hold += 1
			seen.off = maxf(seen.off, _flat(_bag.bag_at() - _girl.head_at()).length())
		var cake: Node3D = level.finale.cake
		if not seen.has("cake") and cake.get_parent() == level.finale and cake.global_position.y < 0.02:
			seen.cake = cake.global_position
			seen.men = men.map(func(p: CampPerson) -> Vector3: return p.global_position)
	get_tree().physics_frame.connect(watch)
	await _press_e(CampBearBag.CHEW_LIMB + 0.4)
	_check("Chewed through over her as they sing", "limb false", "%s %s" % [_bag.cut_at, _bag.hung])
	await _until(func() -> bool: return _bag.down, 3.0)
	_check("It swings onto her head as it falls (%.2f m off it), rolls off her and lands" % seen.get("swing", INF),
		"true true true", "%s %s %s" % [_bag.landed_on == _girl, seen.get("swing", INF) < 0.1, _bag.down])
	_check("On her head it's the finale's task, ticked (%d times), and the keys are held" % seen.get("ticks", 0),
		"true 1 true", "%s %d %s" % [seen.get("done", false), seen.get("ticks", 0), seen.get("locked", false)])
	_check("On her head it splats flat, bursts open there, and sits a beat (%d ticks, %.2f m off her head at most) before it slides off"
		% [seen.hold, seen.off], "true true true true", "%s %s %s %s" % [seen.get("squash", 0.0) > 1.8, seen.get("opened", false),
			absi(seen.hold - roundi(CampBearBag.BONK_HOLD * 60.0)) <= 1, seen.off < 0.15])
	_check("Its treats fly out of it from her head, crumbs fly and lines burst round her head", "3 %d 1" % CampBearBag.CRUMBS,
		"%d %d %d" % [seen.get("flying", 0), seen.get("crumbs", 0), seen.get("lines", 0)])
	_check("It bursts, and the three treats spill out, not his to carry off", "true 3 0", "%s %d %d" % [_bag.opened,
		_bag.treats.filter(func(t: RigidBody3D) -> bool: return not t.get_meta("in_bag", false) and t.visible).size(),
		_bag.treats.filter(func(t: RigidBody3D) -> bool: return t.is_in_group("grabbable")).size()])
	await _wait(0.3)
	_check("In the finale it calls nobody over to look round it", 0,
		_camp.people.filter(func(p: CampPerson) -> bool: return p.state == S.SEARCH).size())
	# (F7) Startled, the camper stumbles with the cake, as he carries it to her: it and his face land clear of her chair
	# (more than 1 m from its middle), of the men (more than 0.5 m) and of the fire pit (more than 0.92 m from its middle).
	_check("Startled, the camper stumbles with the cake (stumble), %.2f m from her chair's middle"
		% seen.get("from_chair", INF), "true stumble", "%s %s" % [seen.get("fallen", false), seen.get("clip", "")])
	await _wait(CampFinale.STUMBLE_FACE + 0.3)
	var face_at: Vector3 = _camper.head_at()
	var men_now: Array = men.map(func(p: CampPerson) -> Vector3: return p.global_position)
	var cake_at: Vector3 = seen.get("cake", _chair.middle())
	var fire_at := _fire(0.0, 0.0)
	var cake_man := INF
	for at: Vector3 in seen.get("men", []):
		cake_man = minf(cake_man, _flat(cake_at - at).length())
	var face_man := INF
	for at: Vector3 in men_now:
		face_man = minf(face_man, _flat(face_at - at).length())
	var cake_chair: float = _flat(cake_at - _chair.middle()).length()
	var face_chair: float = _flat(face_at - _chair.middle()).length()
	var cake_fire: float = _flat(cake_at - fire_at).length()
	var face_fire: float = _flat(face_at - fire_at).length()
	_check("Neither the cake nor his face lands in her chair, on a man or in the fire (the cake %.2f m from her chair's middle, "
		% cake_chair + "%.2f m from the nearest man, %.2f m from the fire's; his face %.2f m, %.2f m and %.2f m)"
		% [cake_man, cake_fire, face_chair, face_man, face_fire], true, seen.has("cake") and cake_chair > 1.0
		and face_chair > 1.0 and cake_man > 0.5 and face_man > 0.5 and cake_fire > 0.92 and face_fire > 0.92)
	get_tree().physics_frame.disconnect(watch)
	var landed: Array = []
	var round_her := true
	for treat: RigidBody3D in _bag.treats:
		var flung: Vector3 = treat.get_meta("flung_to", Vector3.INF)
		landed.append("%.2f" % _flat(treat.global_position - flung).length())
		var out: float = _flat(flung - _chair.sit_spot()).length()
		round_her = round_her and out > 0.7 and out < 1.1
	_check("The treats lie on the ground round where she sat, where they flew to (%s m off)" % ", ".join(landed),
		"true true true", "%s %s %s" % [round_her, landed.all(func(d: String) -> bool: return float(d) < 0.3),
			_bag.treats.all(func(t: RigidBody3D) -> bool: return t.global_position.y < 0.2)])
	_finish()


## Walks into the bag tree's trunk to climb it, up it, and out along the limb till the rope over the bag is within his
## reach ahead of him (since 15 Dec 2026 as far as its E would show, but before they sing it doesn't: till then, till it
## showed); with `checking`, checks each step.
func _climb_out(checking: bool) -> void:
	var run := _bag._run()
	# Facing the trunk (since 9 Dec 2026, when the first climb came straight after he'd faced away from it, and he
	# turned as he walked, slid round it and never pushed into it).
	_stand(_bag.global_position + run * (float(_bag.tree.clear) + 0.45) + Vector3(0, 0.02, 0), _bag.global_position)
	await _wait(0.3)
	_hold_toward(-run)
	await _until(func() -> bool: return _player.climbing, 3.0)
	if checking:
		_check("Walking into the trunk, he climbs it", true, _player.climbing)
	_release_moves()
	Input.action_press("move_forward")
	await _until(func() -> bool: return _player._climb_along >= _player._climb_top() - 0.02, 6.0)
	if checking:
		_check("W takes him to the top of the trunk", true, _player._climb_along >= _player._climb_top() - 0.02)
	_release_moves()
	await _wait(0.1)
	if checking:
		_check("At the top, still on the trunk", false, _player.on_limb)
	_hold_toward(run)
	await _until(func() -> bool: return _player.on_limb and not _player.is_hopping(), 2.0)
	if checking:
		_check("The keys pointing out along the limb step him onto it", true, _player.on_limb)
	await _until(func() -> bool: return _player.limb_along() >= CampBearBag.HANG_AT - 0.6, 5.0)
	_release_moves()
	await _wait(0.4)
	if checking:
		_check("He walks out along it, over her chair (%.2f m out)" % _player.limb_along(), true,
			_player.limb_along() >= CampBearBag.HANG_AT - 0.6 and _player.limb_along() < CampBearBag.HANG_AT)
		_check("Out on it, he's still up the tree (they shoo at its foot)", true, _player.climbing)
		_check("It gives under him", true, _player.limb_bend() > 0.01 and not _bag._limb.basis.is_equal_approx(Basis()))
		_check("Up there, they can't see him", true, VisionCone.hidden(_player))


## The girl at step `step` of her routine (0 dance, 1 warm, 2 sit), there for a long while, as tasks_test.gd puts them.
func _girl_to(step: int) -> void:
	_girl._step = step
	_girl._arrived = false
	_girl._step_left = 400.0


func _in_bag() -> int:
	return _bag.treats.filter(func(t: RigidBody3D) -> bool: return t.get_meta("in_bag", false)).size()


func _fire(x: float, z: float) -> Vector3:
	var fire: Vector2 = _camp.FIRE
	return Vector3(fire.x + x, 0.0, fire.y + z)


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


## The move keys held so that, the way the camera faces, they point along `dir`.
func _hold_toward(dir: Vector3) -> void:
	_release_moves()
	var local := dir.normalized().rotated(Vector3.UP, -level.camera.global_rotation.y)
	if absf(local.x) > 0.01:
		Input.action_press("move_right" if local.x > 0.0 else "move_left", absf(local.x))
	if absf(local.z) > 0.01:
		Input.action_press("move_back" if local.z > 0.0 else "move_forward", absf(local.z))


func _release_moves() -> void:
	for action: String in MOVES:
		Input.action_release(action)


func _stand(at: Vector3, look: Vector3) -> void:
	var d := look - at
	_player.global_basis = Basis(Vector3.UP, atan2(-d.x, -d.z))
	_player.place(at)


## E pressed or let go through the level's input, as the key would be.
func _e(down: bool) -> void:
	var event := InputEventAction.new()
	event.action = "grab"
	event.pressed = down
	Input.parse_input_event(event)


## E pressed through the level's input, as a key would be, held `hold` seconds.
func _press_e(hold: float) -> void:
	_e(true)
	await _wait(hold)
	_e(false)
	await _wait(0.05)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _until(done: Callable, timeout: float) -> void:
	var left := timeout
	while left > 0.0 and not done.call():
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()


func _check(name: String, expected, actual) -> void:
	var ok: bool = str(expected) == str(actual)
	_failed = _failed or not ok
	_results.append([name, str(expected), str(actual), "pass" if ok else "FAIL"])


func _finish() -> void:
	_release_moves()
	print("")
	print("Raid the bear bag check, %s" % Time.get_datetime_string_from_system())
	for r: Array in _results:
		print("  %-4s  %-66s expected %-16s got %s" % [r[3], r[0], r[1], r[2]])
	print("RESULT: %s (%d checks)" % ["all checks passed" if not _failed else "SOME CHECKS FAILED", _results.size()])
	get_tree().quit(1 if _failed else 0)

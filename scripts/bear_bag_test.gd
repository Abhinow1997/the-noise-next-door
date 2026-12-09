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
## The campers' cones are off (campsite.gd `cones_on`), so his being seen doesn't get in the way.
## Run it headless from the project folder:
##   bash scripts/run-test.sh --bearbag-test 60 300
## It prints a table and quits with exit code 0 if every check passes, 1 if not.

const CampPerson := preload("res://scripts/camp_person.gd")
const CampBearBag := preload("res://scripts/camp_bear_bag.gd")
const CampChair := preload("res://scripts/camp_chair.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")
const Forest := preload("res://scripts/forest.gd")
const S := CampPerson.State
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## Since 9 Dec 2026: how far short of under the bag (m) her chair's left for the drop on her, back toward where it stood.
const SHORT := 0.6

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
	await _wait(0.3)
	var run := _bag._run()
	_check("Start: it hangs, its three treats in it", "true false 3",
		"%s %s %d" % [_bag.hung, _bag.down, _in_bag()])
	_check("Start: out of his reach (its bottom over 1.2 m up)", true, _bag.bag_at().y > 1.2)
	_check("Start: the tree's his to climb, with its limb", true,
		_player.trees.any(func(t: Dictionary) -> bool: return is_same(t, _bag.tree) and t.has("limb")))
	_check("Start: it isn't on the forest's list", false,
		level.forest.climbable.any(func(t: Dictionary) -> bool: return is_same(t, _bag.tree)))
	var to_under: Vector3 = _flat(_bag.under_point() - _chair.middle())
	var back: Vector3 = _flat(_chair.global_basis.z).normalized()
	_check("Start: her chair stands right in front of it, in line, its back to it (%.2f m off, %.1f degrees round)"
		% [to_under.length(), rad_to_deg(back.angle_to(to_under))], true,
		to_under.length() > 1.3 and to_under.length() < 1.7 and back.angle_to(to_under) < 0.05)
	# She dances for now, so she's not at her chair.
	_girl_to(0)

	# The knot's no way down now; from the ground, the rope above isn't either.
	_stand(_bag.knot_at() + run * 0.35 + Vector3(0, 0.02, 0), _bag.knot_at())
	await _wait(0.3)
	await _press_e(4.4)
	_check("E held at the knot on the trunk no longer chews it: it still hangs", "true false", "%s %s" % [_bag.hung, _bag.down])
	var under: Vector3 = _bag.under_point()
	_stand(under - run * 0.3 + Vector3(0, 0.02, 0), under)
	await _wait(0.2)
	_check("From the ground, the rope over the bag can't be chewed", false, _bag._limb_spot.usable_by(_player))

	# On nobody (since 9 Dec 2026 it's no task): she's away dancing, and it lands shut. They're all alerted, the men
	# come after him to its foot and shoo up at him, then give up on him up there; and the camper ties it back up.
	await _until(func() -> bool: return _flat(_girl.global_position - _bag.under_point()).length() > 1.5, 30.0)
	await _climb_out(true)
	await _press_e(CampBearBag.CHEW_LIMB + 0.4)
	_check("Chewed through over nobody", "limb false", "%s %s" % [_bag.cut_at, _bag.hung])
	await _until(func() -> bool: return _bag.down, 3.0)
	_check("On nobody, it lands shut: nothing comes out, and it's not the task", "true true false 3 false",
		"%s %s %s %d %s" % [_bag.down, _bag.landed_on == null, _bag.opened, _in_bag(), _camp.tasks.is_done("bearbag")])
	_check("On nobody, no burst: no crumbs, no lines, just its small squash", "0 0 true", "%d %d %s" % [
		_bag._crumbs.size(), level.bubbles._bursts.size(), _bag._squash <= 1.0])
	await _wait(0.2)
	var men: Array = _camp.people.filter(func(p: CampPerson) -> bool: return p.role != "girl")
	_check("They're all alerted", true, _camp.people.all(func(p: CampPerson) -> bool:
		return p.state in [S.STARTLED, S.FLEE, S.COWER, S.CHASE]))
	await _wait(CampPerson.FLINCH)
	_check("The men come after him", men.size(), men.filter(func(p: CampPerson) -> bool: return p.state == S.CHASE).size())
	await _until(func() -> bool: return men.any(func(p: CampPerson) -> bool: return p.state == S.SHOO), 15.0)
	var shooing: Array = men.filter(func(p: CampPerson) -> bool: return p.state == S.SHOO)
	_check("They get to its foot and shoo up at him (%d of them)" % shooing.size(), true, shooing.size() > 0
		and _flat(_player.global_position - shooing[0].global_position).length() < 1.4)
	await _until(func() -> bool: return _camp.gave_up_on_tree, CampPerson.TREED_TIME + 3.0)
	_check("Then they give up on him up there", true, _camp.gave_up_on_tree)
	await _wait(1.0)
	await _press_e(0.0)
	await _until(func() -> bool: return not _player.climbing, 2.0)
	_player.place(Vector3(20.0, 0.02, 6.5))
	await _until(func() -> bool: return _bag.hung, 90.0)
	await _wait(CampBearBag.HOIST_TIME + 0.3)
	_check("Calm, the camper ties it back up, its three treats in it, and the task's still to do", "true 3 false",
		"%s %d %s" % [_bag.hung and _bag.bag_at().y > 1.2, _in_bag(), _camp.tasks.is_done("bearbag")])

	# Her chair: taken in his jaws at its back, and pulled straight back under the bag.
	var behind: Vector3 = _chair.middle() + _flat(_chair.global_basis.z).normalized() * 0.75
	_stand(behind + Vector3(0, 0.02, 0), _chair.middle())
	await _wait(0.3)
	_camp.tasks.revealed = false
	_check("Before the open world, her chair can't be taken", false, _chair._grab.usable_by(_player))
	_camp.tasks.revealed = true
	_check("Then E at its back can take it", true, _chair._grab.usable_by(_player))
	_e(true)
	await _wait(0.6)
	_check("E takes it in his jaws, and he steps in to it", "true true", "%s %s" % [_chair.gripped(), _player.grip_ready])
	_check("While he has it, the ground under the bag twinkles", true, _bag._under_glint in level.bubbles.glinting())
	var home: Vector3 = _chair.middle()
	# Since 9 Dec 2026 from right in front of it: one way held all the way, never steered (till then, from behind the
	# speaker, round clear of the string lights' middle pole).
	var way: Vector3 = _flat(under - home)
	var astray := 0.0
	_hold_toward(way)
	var left := 15.0
	while left > 0.0 and way.normalized().dot(_flat(_chair.middle() - home)) < way.length() - 0.03:
		astray = maxf(astray, way.normalized().cross(_flat(_chair.middle() - home)).length())
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	_release_moves()
	await _wait(0.3)
	_e(false)
	await _wait(0.2)
	var off: float = _flat(_chair.middle() - under).length()
	_check("Pulled straight back (%.1f m, %.2f m off the line at most), it stands under the bag (%.2f m off) and he's let go"
		% [_flat(home - under).length(), astray, off], "true true false", "%s %s %s" % [astray < 0.1, off < 0.25,
			_chair.gripped()])
	var spot: Dictionary = _camp.trip.spots[_camp.trip.spot_named("chair")]
	_check("The trip line's place at it has gone with it", true, _flat(spot.at - _chair.middle()).length() < 0.01)
	_camp.trip.first = _camp.trip.spot_named("chair")
	_check("With the rope tied to it, it can't be taken", false, _chair._grab.usable_by(_player))
	_camp.trip.first = -1

	# Something solid stops it: dragged at the bag tree's trunk, it stays clear of it, and back again.
	var trunk: Vector3 = _bag.global_position
	_stand(_chair.middle() + _flat(_chair.middle() - trunk).normalized() * 0.75 + Vector3(0, 0.02, 0), _chair.middle())
	await _wait(0.3)
	_e(true)
	await _wait(0.6)
	_hold_toward(trunk - _chair.middle())
	await _wait(3.0)
	_release_moves()
	var clear: float = _flat(_chair.middle() - trunk).length()
	_check("Dragged at the trunk, it's stopped clear of it (%.2f m from its middle)" % clear, true,
		_chair.gripped() and clear > CampBearBag.TRUNK_R.x + 0.08 + CampChair.SEAT.z * 0.5 - 0.02)
	# Since 9 Dec 2026 it needn't be right under it: left SHORT (m) short of it, back toward where it stood.
	var short_of: Vector3 = under + _flat(home - under).normalized() * SHORT
	await _drag_to(short_of, 0.1, 15.0)
	_release_moves()
	await _wait(0.3)
	_e(false)
	await _wait(0.2)
	_player.place(_fire(-6.0, 6.0))

	# Her next sit: to her chair where it stands now.
	_girl_to(2)
	await _until(func() -> bool: return _girl.activity() == "sit" and _girl.at_activity(), 40.0)
	await _wait(1.5)
	_check("Her next sit, she goes to her chair where it stands, and sits there, facing its way", "true true sit",
		"%s %s %s" % [_flat(_girl.global_position - _chair.sit_spot()).length() < 0.05,
			absf(angle_difference(_girl.rotation.y, _chair.sit_yaw())) < 0.1, _girl.anim.current_animation])
	var head: Vector3 = _girl.head_at()
	var head_off: float = _flat(head - _bag.bag_at()).length()
	_check("Left %.1f m short of under the bag, sitting, her head's %.2f m off its line down: not right under it, but in its reach"
		% [SHORT, head_off], true, head_off > 0.4 and head_off < CampBearBag.BONK_REACH)
	# Solid to him (since 29 Nov 2026): walking at it from its side, he's stopped at it.
	var side: Vector3 = _flat(_chair.global_basis.x).normalized()
	_stand(_chair.middle() + side * 1.2 + Vector3(0, 0.02, 0), _chair.middle())
	await _wait(0.3)
	_hold_toward(-side)
	await _wait(1.5)
	_release_moves()
	var gap: float = _flat(_player.global_position - _chair.middle()).length()
	_check("With her on it, walking into it from its side, he's stopped at it (%.2f m from its middle)" % gap, true,
		gap > CampChair.SOLID.x * 0.5 and gap < CampChair.SOLID.x * 0.5 + 0.3)

	# The limb: up the trunk, out along it, over her. Since 9 Dec 2026 what it does on her head is watched tick by tick:
	# a lambda keeps what it sees in a dictionary.
	var seen := {"hold": 0, "off": 0.0}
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
		if _bag._rolling and _bag._roll_t < 0.0:
			seen.hold += 1
			seen.off = maxf(seen.off, _flat(_bag.bag_at() - _girl.head_at()).length())
	get_tree().physics_frame.connect(watch)
	await _climb_out(false)
	await _press_e(CampBearBag.CHEW_LIMB + 0.4)
	_check("Chewed through over her, not the task yet", "limb false false", "%s %s %s" % [_bag.cut_at, _bag.hung,
		_camp.tasks.is_done("bearbag")])
	await _until(func() -> bool: return _bag.down, 3.0)
	_check("It swings onto her head as it falls (%.2f m off it), rolls off her and lands" % seen.get("swing", INF),
		"true true true", "%s %s %s" % [_bag.landed_on == _girl, seen.get("swing", INF) < 0.1, _bag.down])
	_check("On her head: that's the task", true, _camp.tasks.is_done("bearbag"))
	_check("On her head it splats flat, bursts open there, and sits a beat (%d ticks, %.2f m off her head at most) before it slides off"
		% [seen.hold, seen.off], "true true true true", "%s %s %s %s" % [seen.get("squash", 0.0) > 1.8, seen.get("opened", false),
			absi(seen.hold - roundi(CampBearBag.BONK_HOLD * 60.0)) <= 1, seen.off < 0.15])
	_check("Its treats fly out of it from her head, crumbs fly and lines burst round her head", "3 %d 1" % CampBearBag.CRUMBS,
		"%d %d %d" % [seen.get("flying", 0), seen.get("crumbs", 0), seen.get("lines", 0)])
	get_tree().physics_frame.disconnect(watch)
	_check("It bursts, and the three treats spill out, not his to carry off", "true 3 0", "%s %d %d" % [_bag.opened,
		_bag.treats.filter(func(t: RigidBody3D) -> bool: return not t.get_meta("in_bag", false) and t.visible).size(),
		_bag.treats.filter(func(t: RigidBody3D) -> bool: return t.is_in_group("grabbable")).size()])
	await _wait(0.3)
	_check("She takes fright, and the others come to look round it", "true true", "%s %s" % [
		_girl.state in [S.STARTLED, S.FLEE, S.COWER, S.GUARD],
		_camp.people.filter(func(p: CampPerson) -> bool: return p != _girl and p.state == S.SEARCH).size() >= 2])
	await _press_e(0.0)
	await _until(func() -> bool: return not _player.climbing, 2.0)
	await _wait(0.2)
	_check("E drops him off it, onto the ground", "false false true",
		"%s %s %s" % [_player.climbing, _player.on_limb, _player.global_position.y < 0.15])
	_check("Down, they can see him again", false, VisionCone.hidden(_player))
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

	# A treat: taken, it's the task; eaten where he stands.
	var choc: RigidBody3D = _bag.treats[1]
	# Since 9 Dec 2026 from the side away from her chair (till then from the bag's; the treats lay round it).
	var to_choc: Vector3 = _flat(choc.global_position - _chair.middle()).normalized()
	_stand(choc.global_position + to_choc * 0.35 + Vector3(0, 0.02, 0), choc.global_position)
	await _wait(0.4)
	_check("The spilled treats twinkle", true, _bag.treats.any(func(t: RigidBody3D) -> bool:
		return t in level.bubbles.glinting()))
	_check("With the bag lying burst there, her chair can't be taken: E's for the treats", false,
		_chair._grab.usable_by(_player))
	await _press_e(CampBearBag.TAKE_TIME + 0.2)
	_check("E held takes it in his mouth (the task done already)", "true true 2",
		"%s %s %d" % [_player.snack != null, _camp.tasks.is_done("bearbag"), _bag.treats.size()])
	await _wait(CampBearBag.EAT_UNSEEN + 0.3)
	_check("Standing still, unseen, E is his to eat it", true, _bag.can_eat())
	_e(true)
	await _wait(CampBearBag.EAT_FOR * 0.5)
	_check("Holding E, he sits up and eats it from his paws", "true true", "%s %s" % [_bag.eating(), _player.model.eating])
	await _wait(CampBearBag.EAT_FOR * 0.5 + 0.4)
	_e(false)
	await _wait(0.1)
	_check("Eaten, it's gone", "false false", "%s %s" % [_player.snack != null, _player.model.eating])

	# The camper, calm, hangs it up again.
	_player.place(Vector3(20.0, 0.02, 6.5))
	await _until(func() -> bool: return _camper.state == S.HANG, 90.0)
	_check("Calm, the camper goes to hang it", "HANG", S.keys()[_camper.state])
	await _until(func() -> bool: return _bag.hung, 60.0)
	_check("He hoists it up again", "true false", "%s %s" % [_bag.hung, _bag.down])
	await _wait(CampBearBag.HOIST_TIME + 0.3)
	_check("Up, out of reach again, the two treats lying by it back in", "true 2", "%s %d" % [_bag.bag_at().y > 1.2, _in_bag()])
	_check("Its ropes are back", "true true", "%s %s" % [_bag._knot_rope.visible, _bag._hang_rope.visible])

	# Tugging at her chair with her sitting on it (since 29 Nov 2026): it alerts her, and it stays put.
	_girl_to(2)
	await _until(func() -> bool: return _girl.activity() == "sit" and _girl.at_activity(), 60.0)
	await _wait(1.0)
	var was: Vector3 = _chair.middle()
	_stand(was + _flat(_chair.global_basis.z).normalized() * 0.75 + Vector3(0, 0.02, 0), was)
	await _wait(0.3)
	await _press_e(0.6)
	await _wait(0.2)
	_check("With her sitting on it, E at it alerts her, and it stays put", "true false true", "%s %s %s" % [
		_girl.state in [S.STARTLED, S.FLEE, S.COWER, S.GUARD], _chair.gripped(), _flat(_chair.middle() - was).length() < 0.01])
	_player.place(Vector3(20.0, 0.02, 6.5))
	_finish()


## Walks into the bag tree's trunk to climb it, up it, and out along the limb over the bag; with `checking`, checks
## each step.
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
	await _until(func() -> bool: return _bag._limb_spot.usable_by(_player), 5.0)
	_release_moves()
	await _wait(0.4)
	if checking:
		_check("He walks out along it, over the bag", true, _bag._limb_spot.usable_by(_player))
		_check("Out on it, he's still up the tree (they shoo at its foot)", true, _player.climbing)
		_check("It gives under him", true, _player.limb_bend() > 0.01 and not _bag._limb.basis.is_equal_approx(Basis()))
		_check("Up there, they can't see him", true, VisionCone.hidden(_player))


## With E held, the move keys steer the chair's middle to `to` (within `near` m), or for `timeout` s at most.
func _drag_to(to: Vector3, near: float, timeout: float) -> void:
	var left := timeout
	while left > 0.0:
		var d: Vector3 = _flat(to - _chair.middle())
		if d.length() < near:
			break
		_hold_toward(d)
		await get_tree().physics_frame
		left -= get_physics_process_delta_time()
	_release_moves()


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

extends SceneTree
## The check for the chase going on while they can see him, and their anger when he gets away past it in sight
## (CHANGE-BRIEF.md's revision of 29 Nov 2026, "after him while they can see him; angry, not puzzled, when he gets away";
## the author: "when caught and chasing if not out of sight the shoing shoulnt stop ... if shoed out a range from the
## camp it should be anger rather than huh"). The real level at the developer menu's "free" point, the campers seeing:
##   - after a shoo, with him still in sight within the chase's range, the camper's after him again, not puzzled;
##   - seen getting away past the chase's range (campsite.gd CAMP_ZONE, plus camp_person.gd CHASE_OUT), he's angry
##     (ANGRY): stamping and shooing after him, with no "?" and no "huh?"; then back to his routine;
##   - lost from sight in the camp (in the bush), puzzled as before (SEARCH), with a "huh?".
## The first chase is his own: he spots him lingering. The other two are started by setting him chasing; what follows
## is his own.
## Run it headless from the project folder:
##   bash scripts/run-test.sh test_chase_anger.gd 60
## It prints each check and quits with exit code 0 if every check passes, 1 if not.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const Forest := preload("res://scripts/forest.gd")
const S := CampPerson.State

var level: Node
var camp: Node
var player: Node3D
var camper: CampPerson
var _checks := 0
var _failed := 0
var _huhs := 0
var _any_huhs := 0
var _seen: Array = []


func _initialize() -> void:
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("After him while they can see him, angry when he gets away: the real level at the developer menu's \"free\""
		+ " point, %d physics ticks a second" % Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


## Waits `ticks` physics ticks, keeping each state the camper's in, in order.
func _wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame
		if camper and (_seen.is_empty() or _seen.back() != camper.state):
			_seen.append(camper.state)


func _names(states: Array) -> String:
	return " ".join(states.map(func(s: int) -> String: return S.keys()[s]))


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


## The camper calm at his routine, nobody else about him, and him put `at`, facing the camper.
func _settle() -> void:
	player.place(Vector3(20.0, 0.02, 6.5))
	for p: CampPerson in camp.people:
		if p.state != S.WORK:
			p._to_state(S.WORK)
	await _wait(30)


func _run() -> void:
	await _wait(30)
	camp = level.get("campsite")
	player = level.get("player")
	camp.cones_on = true
	camper = camp.camper
	for p: CampPerson in camp.people:
		# His own "huh?"s (`_huhs`), and anyone's (`_any_huhs`: one "huh?" for several, campsite.gd `huh_at`).
		p.sound_started.connect(func(id: String) -> void:
			if id == "SFX-HUH":
				_any_huhs += 1
				if p == camper:
					_huhs += 1)
	var middle := Vector3(Forest.CAMP.x, 0.0, Forest.CAMP.y)

	# After a shoo, in sight and within range: after him again.
	await _settle()
	var near: Vector3 = camper.global_position + camper.global_basis.z * 2.0
	player.global_basis = Basis(Vector3.UP, atan2(-(camper.global_position - near).x, -(camper.global_position - near).z))
	player.place(Vector3(near.x, 0.02, near.z))
	_seen.clear()
	# He spots him, stands guard, and once he's lingered (LINGER), chases him and catches him.
	for i in 12 * 6:
		await _wait(10)
		if _seen.has(S.SHOO):
			break
	var caught := _seen.has(S.SHOO)
	await _wait(80)
	var after: Array = _seen.slice(_seen.find(S.SHOO)) if caught else []
	_check("caught, he's shooed, and with him still in sight in the camp, after him again (%s)" % _names(_seen),
		caught and after.has(S.CHASE) and not after.has(S.SEARCH), _names(_seen))

	# Shooed to just past the camp's edge, still in sight and within the chase's range: after him again. (Till 29 Nov
	# 2026, puzzled: after a shoo they went on only if he was inside the camp itself.)
	await _settle()
	var edge: Vector3 = middle + _flat(camper.global_position - middle).normalized() * (camp.CAMP_ZONE + 1.5)
	player.place(Vector3(edge.x, 0.02, edge.z))
	_seen.clear()
	camper._to_state(S.SHOO)
	await _wait(int((CampPerson.SHOO_TIME + 0.3) * 60.0))
	_check("shooed to just past the camp's edge (%.1f m out), in sight, after him again, not puzzled (%s)"
		% [_flat(edge - middle).length() - camp.CAMP_ZONE, _names(_seen)], _seen.has(S.CHASE) and not _seen.has(S.SEARCH),
		_names(_seen))

	# Seen getting away past the chase's range: angry, not puzzled. The camper by the camp's open south edge (the
	# camera's side), looking out; him past the range in front of him, in plain view. Since 8 Dec 2026 a step to the
	# side, or a little nearer (still past the range), if something's in the way: straight out in front, a row of low
	# things on the ground hid him, and the camper saw him only through a gap as he slid off sideways at full speed on
	# the first tick, as they did till campers turned before they stepped (CHANGE-BRIEF.md's revision of 8 Dec 2026).
	# Nowhere in view, it fails as not staged.
	await _settle()
	var by_edge: Vector3 = middle + Vector3(0, 0, camp.CAMP_ZONE - 2.0)
	var far: Vector3 = middle + Vector3(0, 0, camp.CAMP_ZONE + CampPerson.CHASE_OUT + 1.5)
	camper.global_position = by_edge
	camper.global_basis = Basis(Vector3.UP, 0.0)
	var in_view := false
	for out: float in [1.5, 1.0, 0.6]:
		for side: float in [0.0, 1.0, -1.0, 2.0, -2.0]:
			var spot: Vector3 = middle + Vector3(side, 0, camp.CAMP_ZONE + CampPerson.CHASE_OUT + out)
			player.place(Vector3(spot.x, 0.02, spot.z))
			camper.eyes.reach = CampPerson.ALERT_SIGHT
			if camper.eyes.can_see(player):
				far = spot
				in_view = true
				break
		if in_view:
			break
	var huhs := _huhs
	_seen.clear()
	camper._to_state(S.CHASE)
	await _wait(20)
	var past: float = _flat(far - middle).length() - camp.CAMP_ZONE - CampPerson.CHASE_OUT
	_check("seen out past the chase's range (%.1f m past it, %.1f m from him, in plain view %s), he stops and is angry "
		% [past, _flat(far - camper.global_position).length(), in_view] + "(%s)" % _names(_seen),
		in_view and camper.state == S.ANGRY, _names(_seen))
	_check("angry: stamping and shooing after him, no \"?\"", camper.anim.current_animation == "shoo"
		and camper.state not in CampPerson.PUZZLED, camper.anim.current_animation)
	await _wait(int((CampPerson.ANGRY_TIME + 0.4) * 60.0))
	_check("then back to his routine, never puzzled, and no \"huh?\" from him (%s)" % _names(_seen),
		_seen.has(S.RETURN) and not _seen.has(S.SEARCH) and _huhs == huhs, "%s, %d huh" % [_names(_seen), _huhs - huhs])

	# Lost from sight in the camp, in the bush: puzzled, as before.
	await _settle()
	var bush: Node3D = camp.bush
	player.place(bush.global_position + Vector3(0, 0.02, 0))
	await _wait(20)
	player.dive_into(bush)
	await _wait(40)
	camp.saw(bush.global_position)
	huhs = _any_huhs
	_seen.clear()
	camper._to_state(S.CHASE)
	await _wait(int((CampPerson.LOSE + 1.5) * 60.0))
	_check("lost from sight in the camp (in the bush), he's puzzled as before, with a \"huh?\" (%s)" % _names(_seen),
		_seen.has(S.SEARCH) and not _seen.has(S.ANGRY) and _any_huhs > huhs, "%s, %d huh" % [_names(_seen), _any_huhs - huhs])
	_finish()


func _finish() -> void:
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

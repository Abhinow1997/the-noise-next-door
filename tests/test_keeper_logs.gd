extends SceneTree
## The fire keeper's logs and the campers' thoughts of what they're going for (camp_person.gd `_tend`, `thought`;
## camp_fire.gd `log_on_pile`, `log_landing`; tools/blender/animate_lowpoly_man.py's lift, carry and toss;
## CHANGE-BRIEF.md's revision of 28 Nov 2026, "the keeper's logs lifted, carried and lobbed on; thoughts of a log and a
## pizza"), through the real level at the developer menu's "free" point (the fire out, its cycle on, so the keeper sets
## off to light it), the campers' sight off. It checks:
##   - the keeper's clips: lift and toss once through, carry looping, at their lengths; every track of his resolves;
##   - heading for the woodpile, he thinks of a log, nothing in his hands;
##   - there, a log lies on the pile's top as he starts to lift; it's in his hands LIFT_GRIP s in, its ends on his palms;
##     the thought's gone;
##   - he carries it to the fire (carry), its ends on his palms all the way, lying level;
##   - at the fire he lobs it (toss): it leaves his hands TOSS_LET_GO s in, flies LOG_FLY s, and the fire takes it only
##     as it lands; it lands on the fire, burns down into it and is gone;
##   - frightened with a log in his hands, it's gone from them;
##   - the camper walking to his pizza thinks of it; walking to roast, or there, he doesn't;
##   - the thoughts' drawings: a filled bubble with the log, and with the pizza.
## Run it from the project folder:
##   bash scripts/run-test.sh test_keeper_logs.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 28 Nov 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const CampFire := preload("res://scripts/camp_fire.gd")
const Scribbles := preload("res://scripts/scribbles.gd")
const TrackCheck := preload("res://tests/track_check.gd")

var level: Node
var camp: Node
var player: Node3D
var keeper: CampPerson
var fire: CampFire
var _checks := 0
var _failed := 0


func _initialize() -> void:
	DevMenu._next = "free"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The keeper's logs and the campers' thoughts: the real level at the developer menu's \"free\" point, %d physics ticks a second"
		% Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame


## How far the log's middle is from the middle of his two palm points (m), and how square its length lies to the line
## between them (1 along it). Both in his skeleton's space, where the held log is placed, so it's what's drawn whatever
## the frame rate; INF if it isn't the skeleton's.
func _on_palms() -> Vector2:
	var ends: Array = keeper._palm_points()
	if ends.size() < 2 or keeper._log == null or keeper._log.get_parent() != keeper._skeleton:
		return Vector2(INF, 0.0)
	var a: Vector3 = ends[0]
	var b: Vector3 = ends[1]
	var log_x: Vector3 = keeper._log.transform.basis.x.normalized()
	return Vector2(keeper._log.transform.origin.distance_to((a + b) * 0.5), absf(log_x.dot((b - a).normalized())))


func _run() -> void:
	await _wait(20)
	camp = level.get("campsite")
	player = level.get("player")
	camp.cones_on = false
	keeper = camp.keeper
	fire = camp.campfire
	player.place(fire.global_position + Vector3(-6.0, 0.02, 6.0))

	# His clips.
	var a := keeper.anim
	var lift := a.get_animation(CampPerson.LIFT)
	var carry := a.get_animation(CampPerson.CARRY)
	var toss := a.get_animation(CampPerson.TOSS)
	var problems := TrackCheck.track_problems(a)
	_check("the keeper's clips: lift %.2f s and toss %.2f s once through, carry %.2f s looping; every track resolves"
		% [lift.length, toss.length, carry.length], absf(lift.length - 2.0) < 0.02 and lift.loop_mode == Animation.LOOP_NONE
		and absf(toss.length - 1.6) < 0.02 and toss.loop_mode == Animation.LOOP_NONE and absf(carry.length - 1.12) < 0.02
		and carry.loop_mode == Animation.LOOP_LINEAR and problems.is_empty(), problems)

	# Off to the woodpile, thinking of a log.
	var ticks := 0
	while not (keeper.state == CampPerson.State.TEND and keeper._tend_stage == 2) and ticks < 60 * 10:
		await physics_frame
		ticks += 1
	await _wait(10)
	_check("the fire out, he heads for the woodpile thinking of a log (%s), nothing in his hands" % keeper.thought(),
		keeper.thought() == "log" and keeper.log_at == CampPerson.Log.NONE, CampPerson.Log.keys()[keeper.log_at])

	# At the pile: the log on its top, then in his hands.
	ticks = 0
	while keeper._tend_stage != 3 and ticks < 60 * 15:
		await physics_frame
		ticks += 1
	var lift_from: float = camp.clock
	await physics_frame
	var lying: Transform3D = keeper._log.global_transform if keeper._log else Transform3D()
	var on_pile: Transform3D = fire.log_on_pile()
	_check("there, a log lies on the pile's top (%.3f m from its place) as he starts to lift it (%s), not yet in his hands"
		% [lying.origin.distance_to(on_pile.origin), a.current_animation], keeper.log_at == CampPerson.Log.PILE
		and keeper._log.visible and lying.origin.distance_to(on_pile.origin) < 0.01 and a.current_animation == CampPerson.LIFT,
		CampPerson.Log.keys()[keeper.log_at])
	while keeper.log_at == CampPerson.Log.PILE and camp.clock - lift_from < 4.0:
		await physics_frame
	var gripped: float = camp.clock - lift_from
	await process_frame
	await process_frame
	var palms := _on_palms()
	_check("it's in his hands %.3f s in (LIFT_GRIP %.3f), its ends on his palms (%.3f m off, %.3f square); the thought gone"
		% [gripped, CampPerson.LIFT_GRIP, palms.x, palms.y], keeper.log_at == CampPerson.Log.HELD
		and absf(gripped - CampPerson.LIFT_GRIP) <= 2.5 / 60.0 and palms.x < 0.03 and palms.y > 0.98 and keeper.thought() == "",
		gripped)

	# Carrying it to the fire.
	ticks = 0
	while keeper._tend_stage != 4 and ticks < 60 * 5:
		await physics_frame
		ticks += 1
	await _wait(15)
	var worst := 0.0
	var tilt := 0.0
	var carried := 0
	var clip_ok := true
	while keeper._tend_stage == 4 and ticks < 60 * 20:
		await physics_frame
		ticks += 1
		if keeper.velocity.length() < 0.1:
			continue
		carried += 1
		clip_ok = clip_ok and a.current_animation == CampPerson.CARRY
		worst = maxf(worst, _on_palms().x)
		tilt = maxf(tilt, absf(keeper._log.global_basis.x.normalized().y))
	_check("he carries it to the fire (carry on all %d ticks of the walk), its ends on his palms (at most %.3f m off), level (tilted %.2f at most)"
		% [carried, worst, tilt], carried > 30 and clip_ok and worst < 0.03 and tilt < 0.15 and keeper.log_at == CampPerson.Log.HELD,
		worst)

	# The toss: let go, flight, and only as it lands does the fire take it.
	var toss_from: float = camp.clock
	while keeper.log_at == CampPerson.Log.HELD and camp.clock - toss_from < 4.0:
		await physics_frame
	var let_go: float = camp.clock - toss_from
	var tossing: bool = a.current_animation == CampPerson.TOSS
	var flew_from: float = camp.clock
	var strength_before: float = fire.strength
	var rose_in_flight := false
	while keeper.log_at == CampPerson.Log.FLYING and camp.clock - flew_from < 2.0:
		var was: float = fire.strength
		await physics_frame
		if keeper.log_at == CampPerson.Log.FLYING and fire.strength > was + 0.01:
			rose_in_flight = true
		strength_before = was
	var flew: float = camp.clock - flew_from
	var gained: float = fire.strength - strength_before
	_check("at the fire he lobs it (toss): out of his hands %.3f s in (TOSS_LET_GO %.3f), it flies %.3f s (LOG_FLY %.2f), and the fire takes it only as it lands (+%.2f)"
		% [let_go, CampPerson.TOSS_LET_GO, flew, CampPerson.LOG_FLY, gained], tossing
		and absf(let_go - CampPerson.TOSS_LET_GO) <= 2.5 / 60.0 and absf(flew - CampPerson.LOG_FLY) <= 1.5 / 60.0
		and not rose_in_flight and gained > CampFire.LOG_ADDS - 0.05, gained)
	await process_frame
	var landed_at: Vector3 = keeper._log.global_position
	var landing: Vector3 = keeper._log_to.origin
	_check("it lands on the fire (%.3f m from the pit's middle, %.2f m up)" % [Vector2(landed_at.x - fire.global_position.x,
		landed_at.z - fire.global_position.z).length(), landed_at.y], keeper.log_at == CampPerson.Log.BURNING
		and landed_at.distance_to(landing) < 0.1 and Vector2(landed_at.x - fire.global_position.x, landed_at.z
		- fire.global_position.z).length() < 0.15, landed_at)
	var burnt_from: float = camp.clock
	while keeper.log_at == CampPerson.Log.BURNING and camp.clock - burnt_from < 3.0:
		await physics_frame
	_check("it burns down into the fire and is gone after %.2f s (LOG_BURN %.1f)" % [camp.clock - burnt_from, CampPerson.LOG_BURN],
		keeper.log_at == CampPerson.Log.NONE and not keeper._log.visible
		and absf(camp.clock - burnt_from - CampPerson.LOG_BURN) <= 2.0 / 60.0, camp.clock - burnt_from)

	# Frightened with a log in his hands, it's gone from them.
	ticks = 0
	while keeper.log_at != CampPerson.Log.HELD and keeper.state == CampPerson.State.TEND and ticks < 60 * 20:
		await physics_frame
		ticks += 1
	var had := keeper.log_at == CampPerson.Log.HELD
	keeper._startle()
	await _wait(3)
	_check("frightened with a log in his hands (%s), it's gone from them" % had, had and keeper.log_at == CampPerson.Log.NONE
		and not keeper._log.visible, CampPerson.Log.keys()[keeper.log_at])

	# The camper: thinking of his pizza on the way to it, not on the way to roast, nor once he's there.
	var camper: CampPerson = camp.camper
	var to_roast := camper._step_named("roast")
	camper._step = to_roast - 1
	camper._arrived = true
	camper._step_left = 0.01
	await _wait(20)
	var roast_thought := camper.thought()
	var walking_to_roast: bool = camper.activity() == "roast" and not camper._arrived
	var to_pizza := camper._step_named("pizza")
	camper._step = to_pizza - 1
	camper._arrived = true
	camper._step_left = 0.01
	await _wait(20)
	var pizza_thought := camper.thought()
	var walking_to_pizza: bool = camper.activity() == "pizza" and not camper._arrived
	ticks = 0
	while not camper.at_activity() and ticks < 60 * 20:
		await physics_frame
		ticks += 1
	_check("the camper walking to his pizza thinks of it (\"%s\"); walking to roast (\"%s\") or there (\"%s\"), he doesn't"
		% [pizza_thought, roast_thought, camper.thought()], walking_to_roast and roast_thought == "" and walking_to_pizza
		and pizza_thought == "pizza" and camper.at_activity() and camper.thought() == "", camper.activity())

	# The drawings.
	var drawn := true
	for icon: String in ["log", "pizza", "mallet"]:
		var list: Array = Scribbles.strokes(icon, 0, 0)
		var fills := list.filter(func(s: Dictionary) -> bool: return s.fill).size()
		drawn = drawn and list.size() >= 6 and fills >= 3
	_check("the thoughts' drawings: a filled bubble with the log in it, and with the pizza (as with the mallet)", drawn, drawn)
	_finish()


func _finish() -> void:
	print("RESULT: %s (%d checks)" % ["all checks passed" if _failed == 0 else "%d of %d checks FAILED" % [_failed, _checks], _checks])
	quit(1 if _failed > 0 else 0)

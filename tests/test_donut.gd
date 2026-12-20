extends SceneTree
## Level 2's cook's coffee break and his donut, task 3 (CHANGE-BRIEF.md, revised 19 Dec 2026: "what phase 3 of the city
## builds, the cook's coffee break and the donut"), through the real game from F1's city start, with real input (the keys
## as input events), the traffic and the arrival held off. It checks:
##   - the bucket by the back door, upturned, solid to its top, the town's walkways round it; his new clip, `coffee`,
##     looping on his rig;
##   - his first run ends with his coffee break: after his second bag, in by the back door, out again BREAK_FETCH later
##     with his mug in his left hand and a donut in his right; sat on his bucket facing the lane, in his `coffee`, his
##     hips over the bucket; no E at the bucket while the donut's in his hand; he gets up after BREAK_TIME and goes in,
##     his mug and donut away;
##   - his second run has no break: two bags and back in;
##   - sat there, a noise nearer than LURE_FROM (his chitter, out of his sight), or further than LURE_FAR, he turns to on
##     his bucket, still sat, and back to the lane;
##   - one LURE_FROM to LURE_FAR off (his chitter) sends him to look: he sets the donut down, from his hand onto the
##     napkin on the crate at his side over SET_TIME, where it lies, his to take (since 19 Dec 2026, CHANGE-BRIEF.md, "the
##     donut on a crate at his side, taken with his own grab": till then on the bucket he sits on, taken by a press);
##   - left there, he comes back, takes it up off the napkin into his hand over GRIP_TIME, and sits again;
##   - he walks to within LURE_STOP of it and looks about for LURE_LOOK;
##   - task 3: while he's off it, E by the crate: he leans to it and it comes into his jaws (his own grab, player.gd
##     `_grab`), and the task ticks; back, he finds it gone, scratches his head for MISSING_LOOK, and goes in;
##   - he comes back too soon: sees him with it, catches him, the donut dropped, the beanie kept, carried in, the break
##     over; the task stays done;
##   - breaks held off (cook.gd `breaks_held_off`, for the tests that measure his runs as they were): no break.
## Run it from the project folder:
##   bash scripts/run-test.sh test_donut.gd 60
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 19 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Player := preload("res://scripts/player.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const Diner := preload("res://scripts/diner.gd")
const Cook := preload("res://scripts/cook.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const WornBeanie := preload("res://scripts/worn_beanie.gd")
const Dogs := preload("res://scripts/dogs.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## Out of everyone's way, in the back lane east of the yard.
const AWAY := Vector2(58.0, -1.0)
## In the alley east of the yard, 4.4 m from him as he sits: nearer than LURE_FROM, out of his sight.
const NEAR_NOISE := Vector2(49.9, -8.6)
## In the back lane's mouth, 5.8 m from him as he sits, in front of him but out of his reach.
const LURE_SPOT := Vector2(44.0, -3.0)
## South-west of the crate at his side, facing it, behind him as he sits.
const BY_CRATE := Vector2(44.5, -8.85)
## A noise 10.8 m off him (as a dog's bark, heard 20 m): further than LURE_FAR.
const FAR_NOISE := Vector3(54.0, 0.0, -2.0)

var level: Node
var city: Node3D
var player: Player
var diner: Diner
var cook: Cook
var folk: Node
var tasks
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's cook's coffee break: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame


func _secs(s: float) -> int:
	return int(round(s * Engine.physics_ticks_per_second))


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _load_city() -> void:
	Highway.held_off = true
	# Since 19 Dec 2026 any noise wakes the dogs (CHANGE-BRIEF.md, "task 7, two dogs shut in the yards"): its noise heard
	# 20 m would reach the tiny dog asleep in lot 3. Held off, as the traffic is.
	Dogs.held_off = true
	CityArrival.held_off = true
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	city = level.get("city")
	player = level.get("player")
	cook = level.get("cook")
	folk = level.get("town_folk")
	tasks = level.get("tasks")
	diner = city.get("diner") if city else null
	if tasks:
		tasks.reveal()


func _event(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)


func _tap(action: String) -> void:
	_event(action, true)
	await _wait(2)
	_event(action, false)


func _stand(at: Vector2, toward: Vector2) -> void:
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(Vector3(at.x, 0.02, at.y))
	player.rotation.y = atan2(-(toward.x - at.x), -(toward.y - at.y))
	player.velocity = Vector3.ZERO
	await _wait(3)


func _until(done: Callable, most: float) -> float:
	for i in _secs(most):
		if done.call():
			return float(i) / Engine.physics_ticks_per_second
		await physics_frame
	return -1.0


## The cook's bone `bone` in the world, as his clip poses it.
func _bone(bone: String) -> Vector3:
	var skeletons := cook.model.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return Vector3.INF
	var skel: Skeleton3D = skeletons[0]
	var i := skel.find_bone(bone)
	return skel.global_transform * skel.get_bone_global_pose(i).origin


func _sat_right(what: String) -> void:
	var hips := _bone("bacino")
	var off := _v2(hips) - _v2(Diner.BUCKET)
	var clip: String = cook.anim.assigned_animation if cook.anim else ""
	var hand: Node = cook.held_donut.get_parent() if cook.held_donut else null
	var mug_hand: Node = cook.mug.get_parent() if cook.mug else null
	_check(what, cook.seated() and _v2(cook.global_position - cook.seat()).length() < 0.02
		and absf(cook.rotation.y) < 0.02 and clip == "coffee" and off.length() < 0.12 and hips.y > 0.42 and hips.y < 0.65
		and cook.eyes.position == Cook.SEATED_EYES
		and hand is BoneAttachment3D and hand.bone_name == "mano_L" and cook.mug.visible
		and mug_hand is BoneAttachment3D and mug_hand.bone_name == "mano_R",
		"seated %s, %.3f m off his seat, facing %.2f rad, in %s, his hips %.3f m off the bucket's middle and %.2f m up, the donut in %s, the mug %s in %s"
		% [cook.seated(), _v2(cook.global_position - cook.seat()).length(), cook.rotation.y, clip, off.length(), hips.y,
			hand.bone_name if hand is BoneAttachment3D else hand, "shown" if cook.mug.visible else "hidden",
			mug_hand.bone_name if mug_hand is BoneAttachment3D else mug_hand])


func _run() -> void:
	await _load_city()
	if diner == null or cook == null:
		_check("the city builds the diner's yard and the cook", false, "%s %s" % [diner, cook])
		_finish()
		return
	await _stand(AWAY, AWAY + Vector2(1, 0))

	# --- The bucket and his clip ---
	var shape: CylinderShape3D = null
	for col in diner.bucket.get_children():
		if col is CollisionShape3D and col.shape is CylinderShape3D:
			shape = col.shape
	var map: RID = player.get_world_3d().navigation_map
	var near_bucket := NavigationServer3D.map_get_closest_point(map, Diner.BUCKET)
	_check("the bucket by the back door, upturned, solid to its top (%.2f m), the town's walkways round it" % Diner.BUCKET_TOP,
		shape != null and absf(shape.height - Diner.BUCKET_TOP) < 0.001 and diner.bucket.collision_layer == 1
		and _v2(near_bucket - Diner.BUCKET).length() > Diner.BUCKET_FOOT,
		"its walkways %.2f m from its middle" % _v2(near_bucket - Diner.BUCKET).length())
	var clip: Animation = cook.anim.get_animation("coffee") if cook.anim and cook.anim.has_animation("coffee") else null
	_check("his `coffee` on his rig, 6 s, looping", clip != null and absf(clip.length - 6.0) < 0.05
		and clip.loop_mode == Animation.LOOP_LINEAR, "%s s, loop %s" % [clip.length if clip else -1.0, clip.loop_mode if clip else -1])

	# --- His first run, and its break ---
	var runs_before: int = cook.runs
	cook.run_now()
	var second := await _until(func(): return cook.bags_in >= 2, 30.0)
	var in_at := await _until(func(): return cook.inside, 10.0)
	var went_in: bool = cook.run == Cook.Run.BREAK_FETCH
	var out_t := await _until(func(): return not cook.inside, Cook.BREAK_FETCH + 1.0)
	var hand: Node = cook.held_donut.get_parent() if cook.held_donut else null
	_check("his first run ends with his coffee break: in by the back door after his second bag, out again BREAK_FETCH (%.0f s) on, his mug in his left hand and a donut in his right"
		% Cook.BREAK_FETCH, cook.runs == runs_before + 1 and second >= 0.0 and in_at >= 0.0 and went_in
		and absf(out_t - Cook.BREAK_FETCH) <= 2.0 / Engine.physics_ticks_per_second
		and _v2(cook.global_position - Cook.DOOR).length() < 0.2 and cook.mug.visible
		and hand is BoneAttachment3D and hand.bone_name == "mano_L" and cook.breaks == 1,
		"run %d, out %.2f s after he went in, at the back door %.2f m, mug %s, donut in %s"
		% [cook.runs, out_t, _v2(cook.global_position - Cook.DOOR).length(), cook.mug.visible,
			hand.bone_name if hand is BoneAttachment3D else hand])
	var sat_in := await _until(func(): return cook.seated(), 12.0)
	var sat_clock: float = folk.clock
	await _wait(_secs(1.0))
	_sat_right("sat on his bucket (%.1f s on) facing the lane, in his `coffee`, his hips over the bucket, his eyes where his head is" % sat_in)
	await _stand(BY_CRATE, Vector2(Diner.SIDE_CRATE.x, Diner.SIDE_CRATE.z))
	await _tap("grab")
	await _wait(3)
	_check("the donut in his hand: nothing on the napkin for him to take, him by the crate behind the cook",
		player.held == null and diner.donut_down == null and cook.seated(), "holding %s" % player.held)
	await _stand(AWAY, AWAY + Vector2(1, 0))
	var sat_t := await _until(func(): return not cook.seated(), Cook.BREAK_TIME.y + 2.0)
	var sat_for: float = folk.clock - sat_clock
	var home := await _until(func(): return cook.inside and cook.run == Cook.Run.INSIDE, 10.0)
	_check("he gets up after BREAK_TIME (%.0f-%.0f s) and goes in by the back door, his mug and donut away" % [Cook.BREAK_TIME.x, Cook.BREAK_TIME.y],
		sat_t >= 0.0 and sat_for >= Cook.BREAK_TIME.x - 0.05 and sat_for <= Cook.BREAK_TIME.y + 0.05 and home >= 0.0
		and not cook.mug.visible and cook.held_donut == null and diner.donut_down == null and cook.next_run >= folk.clock + Cook.BREAK_REST - 0.5,
		"sat %.2f s, in %.1f s later, next run in %.1f s" % [sat_for, home, cook.next_run - folk.clock])

	# --- His second run: no break ---
	cook.run_now()
	var bags: int = cook.bags_in
	await _until(func(): return cook.bags_in >= bags + 2, 30.0)
	var in2 := await _until(func(): return cook.inside, 10.0)
	await _wait(_secs(Cook.BREAK_FETCH + 0.5))
	_check("his second run has no break: two bags and back in, and still in BREAK_FETCH (%.0f s) later" % Cook.BREAK_FETCH,
		in2 >= 0.0 and cook.inside
		and cook.run == Cook.Run.INSIDE and cook.breaks == 1 and cook.runs == runs_before + 2,
		"run %d, breaks %d, %s" % [cook.runs, cook.breaks, Cook.Run.keys()[cook.run]])

	# --- A noise nearer than LURE_FROM, and one further than LURE_FAR: he turns on his bucket ---
	cook.break_now()
	await _until(func(): return cook.seated(), 12.0)
	await _wait(_secs(0.5))
	await _stand(NEAR_NOISE, NEAR_NOISE + Vector2(-1, 0))
	var lures: int = cook.lures
	await _tap("chitter")
	var turned := 0.0
	var off_seat := 0.0
	var stayed := true
	for i in _secs(1.5):
		await physics_frame
		turned = maxf(turned, cook.rotation.y)
		off_seat = maxf(off_seat, absf(_v2(cook.global_position - Diner.BUCKET).length() - Cook.SIT_BACK))
		stayed = stayed and cook.seated()
	var back := await _until(func(): return absf(cook.rotation.y) < 0.02, TownPerson.LOOK_FOR + 2.0)
	var want := atan2(NEAR_NOISE.x - Diner.BUCKET.x, NEAR_NOISE.y - Diner.BUCKET.z)
	_check("his chitter %.1f m off, out of his sight: he turns to it on his bucket, still sat there, and back to the lane"
		% _v2(cook.global_position - Vector3(NEAR_NOISE.x, 0, NEAR_NOISE.y)).length(), stayed and turned > want - 0.1
		and off_seat < 0.01 and back >= 0.0 and cook.lures == lures and cook.state == TownPerson.State.JOB and diner.donut_down == null,
		"turned %.2f rad (%.2f to face it), his seat %.3f m off, back %.1f s on, lures %d" % [turned, want, off_seat, back, cook.lures - lures])
	await _stand(AWAY, AWAY + Vector2(1, 0))
	folk.noise(FAR_NOISE, 20.0, 0.0, true)
	turned = 0.0
	stayed = true
	for i in _secs(1.5):
		await physics_frame
		turned = maxf(turned, cook.rotation.y)
		stayed = stayed and cook.seated()
	want = atan2(FAR_NOISE.x - Diner.BUCKET.x, FAR_NOISE.z - Diner.BUCKET.z)
	_check("a noise %.1f m off (heard 20 m, as the big dog's bark): further than LURE_FAR (%.0f m), he only turns to it"
		% [_v2(cook.global_position - FAR_NOISE).length(), Cook.LURE_FAR], stayed and turned > want - 0.1 and cook.lures == lures,
		"turned %.2f rad (%.2f to face it), lures %d" % [turned, want, cook.lures - lures])
	await _until(func(): return absf(cook.rotation.y) < 0.02, TownPerson.LOOK_FOR + 2.0)

	# --- A chitter LURE_FROM to LURE_FAR off: he sets the donut down on the napkin and goes to look ---
	await _stand(LURE_SPOT, LURE_SPOT + Vector2(0, -1))
	var lure_off := _v2(cook.global_position).distance_to(LURE_SPOT)
	var hand_at := _bone("mano_L")
	await _tap("chitter")
	await _until(func(): return diner.donut_down != null, 0.5)
	var start_off := diner.donut_down.global_position.distance_to(hand_at) if diner.donut_down else INF
	var down_t := await _until(func(): return diner.donut_down != null and diner.donut_down.is_in_group("shiny"),
		Diner.SET_TIME + 0.5)
	var down: RigidBody3D = diner.donut_down
	var down_at: Vector3 = down.global_position if down else Vector3.INF
	_check("his chitter %.1f m off, in front of him but out of his reach: he sets the donut down, from his hand (%.2f m off it) onto the napkin on the crate at his side over SET_TIME (%.1f s), and gets up to look"
		% [lure_off, start_off, Diner.SET_TIME], cook.lures == lures + 1 and down != null and start_off < 0.2
		and absf(down_t - Diner.SET_TIME) <= 3.0 / Engine.physics_ticks_per_second
		and down_at.distance_to(diner.napkin_top()) < 0.01 and cook.held_donut == null and not cook.seated()
		and cook.run == Cook.Run.LURED,
		"lures %d, set down in %.2f s, lying %.3f m from the napkin's middle, %s"
		% [cook.lures - lures, down_t, down_at.distance_to(diner.napkin_top()), Cook.Run.keys()[cook.run]])
	_check("it lies there as a thing of its own: one of the diner's food, the cook's (\"town_loot\"), still, his to take, sparkling, and not on the bucket",
		down != null and down.is_in_group("food") and down.has_meta("town_loot") and down.freeze
		and down.is_in_group("grabbable") and down.is_in_group("shiny")
		and down_at.distance_to(diner.bucket_top()) > 0.4,
		"%.2f m from the bucket's top" % down_at.distance_to(diner.bucket_top()))
	await _stand(AWAY, AWAY + Vector2(1, 0))

	# --- Left there: back, he takes it up off the napkin into his hand and sits again ---
	var picked_off := INF
	var gripped := -1.0
	var picked_clock := -1.0
	for i in _secs(Cook.LURE_WALK + Cook.LURE_LOOK + 15.0):
		await physics_frame
		if picked_clock < 0.0 and cook.held_donut != null:
			picked_clock = folk.clock
			picked_off = cook.held_donut.global_position.distance_to(diner.napkin_top())
		if picked_clock >= 0.0 and gripped < 0.0 and cook.held_donut \
				and cook.held_donut.transform.origin.distance_to(Cook.DONUT_GRIP) < 0.001:
			gripped = folk.clock - picked_clock
		if gripped >= 0.0 and cook.seated():
			break
	var grip_hand: Node = cook.held_donut.get_parent() if cook.held_donut else null
	_check("left there, he comes back and takes it up off the napkin (%.3f m from it as he does) into his hand over GRIP_TIME (%.1f s), and sits again, the napkin bare"
		% [picked_off, Cook.GRIP_TIME], picked_off < 0.05 and absf(gripped - Cook.GRIP_TIME) <= 2.0 / Engine.physics_ticks_per_second
		and cook.seated() and grip_hand is BoneAttachment3D and grip_hand.bone_name == "mano_L"
		and diner.donut_down == null and not is_instance_valid(down) and cook.missed == 0,
		"in his grip %.2f s on, seated %s, the napkin %s" % [gripped, cook.seated(), "bare" if diner.donut_down == null else "not bare"])
	await _wait(_secs(0.5))
	await _stand(LURE_SPOT, LURE_SPOT + Vector2(0, -1))
	lures = cook.lures
	await _tap("chitter")
	await _until(func(): return diner.donut_down != null and diner.donut_down.is_in_group("shiny"), Diner.SET_TIME + 0.5)
	await _stand(AWAY, AWAY + Vector2(1, 0))
	await _until(func(): return _v2(cook.global_position - Diner.BUCKET).length() > 3.0, 6.0)

	# --- Task 3: E by the crate while he's off his bucket: his own grab ---
	await _stand(BY_CRATE, Vector2(Diner.SIDE_CRATE.x, Diner.SIDE_CRATE.z))
	var lying: RigidBody3D = diner.donut_down
	var lay_at: Vector3 = lying.global_position if lying else Vector3.INF
	await _tap("grab")
	var reached := 0.0
	var ticked_on := -1
	for i in _secs(0.6):
		reached = maxf(reached, player.model.reach)
		if ticked_on < 0 and tasks.is_done("donut"):
			ticked_on = i
		await physics_frame
	var mouth_off: float = lying.global_position.distance_to(player.model.mouth.global_position) if is_instance_valid(lying) else INF
	_check("task 3: E by the crate, and he leans to the donut (his reach %.2f) and it comes up off the napkin into his jaws, as anything he takes"
		% reached, lying != null and player.held == lying and reached > 0.3 and mouth_off < 0.15
		and lying.global_position.distance_to(lay_at) > 0.05,
		"holding it %s, %.3f m from his mouth" % [player.held == lying and lying != null, mouth_off])
	var taken: bool = tasks.is_done("donut") and player.held != null and player.held == diner.donut \
		and diner.donut.has_meta("town_loot") and diner.donut.is_in_group("food")
	_check("as it's his, \"Swipe the cook's coffee-break donut\" ticks: the donut in his jaws, his to eat",
		taken and ticked_on >= 0 and ticked_on <= 2 and diner.donut_down == null and diner.donuts_taken == 1
		and cook.state == TownPerson.State.JOB,
		"done %s on tick %d of the grab, in his jaws %s" % [tasks.is_done("donut"), ticked_on, player.held == diner.donut and player.held != null])
	await _stand(AWAY, AWAY + Vector2(1, 0))
	var looking := await _until(func(): return cook._lure_looking, Cook.LURE_WALK + 1.0)
	var near_it := _v2(cook.global_position).distance_to(LURE_SPOT)
	var looked := await _until(func(): return cook.run == Cook.Run.BACK, Cook.LURE_LOOK + 2.0)
	_check("he walks to LURE_STOP (%.1f m) of it, within 0.3 m of that, and looks about there for LURE_LOOK (%.0f s)"
		% [Cook.LURE_STOP, Cook.LURE_LOOK],
		looking >= 0.0 and near_it <= Cook.LURE_STOP + 0.3 and absf(looked - Cook.LURE_LOOK) <= 2.0 / Engine.physics_ticks_per_second,
		"%.2f m from it, looked %.2f s" % [near_it, looked])
	var missing := await _until(func(): return cook.run == Cook.Run.MISSING, 15.0)
	var confused: bool = false
	if missing >= 0.0:
		await _wait(_secs(0.5))
		confused = cook.anim.assigned_animation == "confused"
	var head_for := await _until(func(): return cook.run == Cook.Run.BREAK_HOME, Cook.MISSING_LOOK + 1.0)
	var in3 := await _until(func(): return cook.inside and cook.run == Cook.Run.INSIDE, 10.0)
	_check("back at his bucket he finds it gone: he scratches his head (`confused`) for MISSING_LOOK (%.0f s) and goes in, his mug away"
		% Cook.MISSING_LOOK, missing >= 0.0 and confused and absf(head_for + 0.5 - Cook.MISSING_LOOK) <= 3.0 / Engine.physics_ticks_per_second
		and in3 >= 0.0 and cook.missed == 1 and not cook.mug.visible and diner.donuts_taken == 1,
		"missed %d, confused %s, %.2f s, in %.1f s later" % [cook.missed, confused, head_for + 0.5, in3])
	# The donut he took: eaten or dropped out of the way, before the next.
	if player.held:
		await _tap("grab")
		await _wait(3)

	# --- He comes back too soon ---
	cook.break_now()
	await _until(func(): return cook.seated(), 12.0)
	await _wait(_secs(0.5))
	await _stand(LURE_SPOT, LURE_SPOT + Vector2(0, -1))
	await _tap("chitter")
	await _wait(2)
	await _stand(AWAY, AWAY + Vector2(1, 0))
	await _until(func(): return _v2(cook.global_position - Diner.BUCKET).length() > 3.0, 6.0)
	await _stand(BY_CRATE, Vector2(Diner.SIDE_CRATE.x, Diner.SIDE_CRATE.z))
	await _tap("grab")
	await _wait(_secs(0.6))
	var had_it: bool = player.held != null and player.held == diner.donut
	var donut_food: Node3D = diner.donut
	var catches: int = cook.catches
	var caught := await _until(func(): return cook.catches > catches, Cook.LURE_WALK + Cook.LURE_LOOK + 12.0)
	await _wait(3)
	var beanie := player.model.find_children("*", "", true, false).filter(func(n): return n.get_script() == WornBeanie)
	_check("he comes back too soon: sees him with it, catches him; the donut dropped, the beanie kept",
		had_it and caught >= 0.0 and player.held != donut_food and not beanie.is_empty(),
		"had it %s, caught %.1f s on, holding %s, beanie %s" % [had_it, caught, player.held, not beanie.is_empty()])
	# Out of his way while he takes it back.
	await _until(func(): return not player.is_hopping(), 2.0)
	await _stand(AWAY, AWAY + Vector2(1, 0))
	var donut_ref: WeakRef = weakref(donut_food)
	var carried := await _until(func(): return donut_ref.get_ref() == null, 25.0)
	var in4 := await _until(func(): return cook.inside and cook.run == Cook.Run.INSIDE, 10.0)
	_check("he takes it back and carries it in by the back door, the break over, his mug away; the task stays done",
		carried >= 0.0 and in4 >= 0.0 and not cook.mug.visible and cook.held_donut == null and diner.donut_down == null
		and tasks.is_done("donut") and cook.breaks == 3,
		"gone %.1f s on, in %.1f s later, breaks %d, done %s" % [carried, in4, cook.breaks, tasks.is_done("donut")])

	# --- Breaks held off ---
	Cook.breaks_held_off = true
	await _until(func(): return cook.run == Cook.Run.INSIDE and cook.inside, 5.0)
	var runs_now: int = cook.runs
	cook.run_now()
	await _until(func(): return cook.runs > runs_now, 2.0)
	if cook.runs % 2 == 0:
		# An odd run, the one that would have its break.
		await _until(func(): return cook.inside and cook.run == Cook.Run.INSIDE, 30.0)
		cook.run_now()
		await _until(func(): return cook.runs % 2 == 1, 2.0)
	bags = cook.bags_in
	await _until(func(): return cook.bags_in >= bags + 2, 30.0)
	await _until(func(): return cook.inside, 10.0)
	await _wait(_secs(Cook.BREAK_FETCH + 0.5))
	_check("breaks held off (for the tests that measure his runs as they were): his odd run %d, two bags and back in, no break"
		% cook.runs, cook.runs % 2 == 1 and cook.inside and cook.run == Cook.Run.INSIDE and cook.breaks == 3,
		"breaks %d, %s" % [cook.breaks, Cook.Run.keys()[cook.run]])
	Cook.breaks_held_off = false
	_finish()


func _finish() -> void:
	print("Level 2's cook's coffee break: %d checks, %d failed" % [_checks, _failed])
	Highway.held_off = false
	CityArrival.held_off = false
	quit(1 if _failed > 0 else 0)

extends SceneTree
## The keeper's box (scripts/camp_box.gd, keeper_box.gd, 23 Nov 2026): dragging it about, hiding in
## it, rustling it, and Scare a camper.
##
## In the real level (main.tscn at the developer menu's "fire" point, the camp's tasks revealed), with
## the campers blind to him (campsite.gd `cones_on` off, as `--dev-unseen` has them); driven through
## the game loop with real key presses (Input.parse_input_event, and the move keys through
## Input.action_press), read each physics tick after the game's. It checks:
##   - the task: on the camp's list, "A box full of scares" (since 8 Dec 2026; "Scare a camper off their feet" from
##     30 Nov 2026, "Give a camper a nasty scare" from 27 Nov 2026, "Scare a camper" before), its
##     hint 5 words at most;
##   - to start with: the box near the camp's edge, inside its clearing; open, its four flaps standing
##     up (since 27 Nov 2026, a real cardboard box: keeper_box.gd);
##   - its walls are the size the old box was shown at;
##   - E held at its side takes it in his jaws, playing `drag`; he steps in to it till his snout's on its
##     rim (camp_box.gd HOLD_AT), and it waits for him; with E held the move keys pull it back with him,
##     light (about DRAG_SPEED), push it ahead, and take it sideways, where it swings round to trail him,
##     the side he has it by still to him (since 27 Nov 2026: it slid along beside him, square, till
##     then); pulling, he steps back (`drag_walk`), pushing he steps forward (it backwards), still he
##     tugs (`drag`); as he pulls it, it tips toward him a little, it jolts and swings on its middle a
##     little, its flaps sway, and the flap on his side is pushed down outside its wall, out of his face;
##     held still, his tugs tip it toward him and it drops flat between; letting go of E lets go, and it
##     stays, dropping back flat with a rock; pushed against the green tent, it stops there;
##   - walking into it, he dives in, hidden: its flaps flop shut over him, and his eyes peek out from
##     under the far one, ajar; its keys show over it: F, "Make noise", and E, "Jump out";
##   - with nobody near, E pops him out, its flaps flung open again: nobody's frightened and the task
##     isn't done;
##   - by the fire, F in it: it shakes, and the nearest camper who hears it comes up to it and bends
##     over it; F is dim till it can rustle again, and E says "Scare!" while they're there; then E
##     bursts him out at them: they take fright, Scare a camper is done, and the keys are gone.
##   - since 29 Nov 2026 (the author: "when the scare happens tht one person who is scared needs to fall and then he
##     should pick the box up and get it away somewhere else out of access"): the one who came to look falls over (the
##     camper over backwards in his `trip`; the others whirl round and go flat on their faces, `stumble`), away from
##     the box; the box is theirs now: walking into it, he's stopped at it, and E at it doesn't take it. Here the girl
##     came: she gets up and flees, and doesn't take it. Once the camp's calm, a man at his routine comes and lifts it
##     into his hands; frightened with it, he puts it down in front of him, still theirs; once it's calm again, a man
##     comes back for it and carries it in both hands to a tent's door, riding in them all the way (its height from
##     UP_AFTER into his walk, once he's up); he bends in, it's gone into the tent for good, and he's back at his
##     routine. Then, a fresh box by the camper: rustled, he comes to look; E, and he goes over backwards; he gets up
##     and takes it away into a tent himself.
## Run it from the project folder (its run, with the box taken away twice, takes longer than the default 120 s allows):
##   bash scripts/run-test.sh test_box_scare.gd 60 300
## It prints PASS or FAIL per check and a count, and quits with exit code 1 if any check fails.
## Written by Claude Code on 23 Nov 2026.

signal ticked

const DevMenu := preload("res://scripts/dev_menu.gd")
const Campsite := preload("res://scripts/campsite.gd")
const KeeperBox := preload("res://scripts/keeper_box.gd")
const CampBox := preload("res://scripts/camp_box.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const Forest := preload("res://scripts/forest.gd")
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## How far off its side he stands to take it in his jaws (m): within E's reach of it, his nose short of
## the box (walking into it dives him in).
const GRIP_FROM := 0.55
## How far into his walk with it the box's height in his hands is measured from (s): once he's up. Since 10 Dec 2026
## (the occupancy map sends one man to a noise, so the men are elsewhere when it's taken away; CHANGE-BRIEF.md, its
## revision "when a lead's done, and the man sent") the one who comes back for it can be the camper, who has no `lift`:
## he bends for it and straightens up into `carry` as he sets off. Traced, the box rose from 0.74 m to its height in his
## first 0.38 s, then rode at 1.27 to 1.29 m. The low-poly man's `lift` ends standing. The limits are as they were.
const UP_AFTER := 0.5

var level: Node
var camp: Node
var player: CharacterBody3D
var box: KeeperBox
var task_node: CampBox

var _checks := 0
var _failed := 0


func _initialize() -> void:
	var probe := Probe.new()
	probe.test = self
	probe.process_physics_priority = 1000
	root.add_child(probe)
	DevMenu._next = "fire"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The keeper's box and Scare a camper: the real level at the developer menu's \"fire\" point, %d physics"
		% Engine.physics_ticks_per_second + " ticks a second")
	_run()


class Probe extends Node:
	var test: Object

	func _physics_process(_delta: float) -> void:
		test.call("step")


func step() -> void:
	if player == null and level and level.get("player") and level.get("campsite") \
			and level.campsite.get("box_task"):
		camp = level.campsite
		task_node = camp.box_task
		box = camp.keeper_box
		player = level.player
	ticked.emit()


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


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Puts him at `from`, facing `at` (he faces his -Z).
func _stand(from: Vector3, at: Vector3) -> void:
	player.call("place", Vector3(from.x, 0.02, from.z))
	player.rotation.y = atan2(-(at.x - from.x), -(at.z - from.z))
	player.velocity = Vector3.ZERO


## Holds the move keys that point him along `way` on the ground (turned by the camera's yaw, as
## player.gd `_input_dir` turns them); `way` zero lets them go.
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


## Each flap's name and how far open it is (degrees), for the logs.
func _flaps_text() -> String:
	var parts: Array[String] = []
	for flap_name: String in box.flap_names():
		parts.append("%s %.0f" % [flap_name, box.flap_angle(flap_name)])
	return ", ".join(parts)


## The least and most any flap is open (degrees).
func _flaps_range() -> Vector2:
	var span := Vector2(INF, -INF)
	for flap_name: String in box.flap_names():
		span.x = minf(span.x, box.flap_angle(flap_name))
		span.y = maxf(span.y, box.flap_angle(flap_name))
	return span


## Since 29 Nov 2026: where the box is from `person`, in their own terms: x ahead of them, y its bottom above the ground,
## z to their side.
func _in_hands(person: CampPerson) -> Vector3:
	if person == null:
		return Vector3(INF, INF, INF)
	var rel: Vector3 = box.global_position - person.global_position
	var fwd := _flat_dir(person.global_basis.z)
	var side := Vector3.UP.cross(fwd)
	return Vector3(rel.dot(fwd), box.global_position.y, rel.dot(side))


## Their fall from the box's fright: the camper over backwards (`trip`), facing it; the others whirled round, away from
## it, flat on their faces (`stumble`).
func _fall_check(person: CampPerson) -> void:
	if person == null:
		_check("they fall away from it", false, "nobody")
		return
	var backwards: bool = person.anim.has_animation("trip")
	var clip := "trip" if backwards else "stumble"
	var down := await _until(func() -> bool: return person.anim.current_animation == clip, 60)
	await _wait(10)
	var away := _flat_dir(person.global_position - box.global_position)
	var facing: float = _flat_dir(person.global_basis.z).dot(away)
	if backwards:
		_check("he goes over backwards (his `trip`), away from it, facing it", down and facing < -0.8,
			"playing %s, facing the box %.2f" % [person.anim.current_animation, -facing])
	else:
		_check("%s whirls round to run and goes flat on %s face (`stumble`), away from it" % [
			"she" if person.role == "girl" else "he", "her" if person.role == "girl" else "his"], down and facing > 0.8,
			"playing %s, facing away %.2f" % [person.anim.current_animation, facing])


## The box is theirs now: walking into it, he's stopped at it (not hidden); E at its side doesn't take it.
func _theirs_check(person: CampPerson) -> void:
	var out := _flat_dir(box.global_position - person.global_position) if person else _flat_dir(box.global_basis.x)
	_by_side(out, 0.9)
	await _wait(5)
	_move(-out)
	await _wait(60)
	_move(Vector3.ZERO)
	await _wait(5)
	var hid: bool = player.get("hiding_in") == box.hide_spot
	var gap: float = _flat(player.global_position, box.global_position)
	_by_side(out, GRIP_FROM)
	await _wait(10)
	_key(KEY_E, true)
	await _wait(10)
	var gripped: bool = task_node.gripped()
	_key(KEY_E, false)
	await _wait(5)
	_check("the box is theirs now: walking into it, he's stopped at it, and E at it doesn't take it",
		task_node.claimed and not hid and gap > 0.35 and not gripped,
		"theirs %s, hidden %s, stopped %.2f m from its middle, taken %s" % [task_node.claimed, hid, gap, gripped])
	# Out of their way again.
	_stand(box.global_position + out * 3.0, box.global_position)


## A place for the box 2 m from `person`, clear of everything, them nearer it than anyone else by 1 m, inside the camp.
func _spot_by(person: CampPerson) -> Vector3:
	for i in 16:
		var way := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0)
		var at: Vector3 = person.global_position + way * 2.0
		at.y = 0.0
		if Vector2(at.x, at.z).distance_to(Forest.CAMP) > Forest.CAMP_RADIUS - 2.0:
			continue
		if not task_node.call("_in_the_way", Transform3D(Basis(), at)).is_empty():
			continue
		var nearest := true
		for other: CampPerson in camp.people:
			if other != person and _flat(other.global_position, at) < 3.0:
				nearest = false
		if nearest:
			return at
	return person.global_position + Vector3(2.0, 0.0, 0.0)


## Stands him `gap` metres off the box's side along `out` (level, a side's outward way), facing it.
## The clip the rig's player was last asked for.
func _clip() -> String:
	return player.model._anim.assigned_animation


## `v` level, at length 1.
static func _flat_dir(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z).normalized()


func _by_side(out: Vector3, gap: float) -> void:
	var half: float = absf((box.global_basis.inverse() * out).x) * KeeperBox.SIZE.x * 0.5 \
		+ absf((box.global_basis.inverse() * out).z) * KeeperBox.SIZE.z * 0.5
	_stand(box.global_position + out * (half + gap), box.global_position)


## True if the box's keys are F saying `f`, then E saying `e`.
func _keys_say(keys: Array, f: String, e: String) -> bool:
	return keys.size() == 2 and keys[0].key == "F" and keys[0].text == f and keys[1].key == "E" and keys[1].text == e


func _keys_text(keys: Array) -> String:
	var parts: Array[String] = []
	for row: Dictionary in keys:
		parts.append("%s %s%s" % [row.key, row.text, "" if row.ready else " (dim)"])
	return "none" if parts.is_empty() else ", ".join(parts)


## Walks him into the box from `out` (level) and waits till he's in it and peeking.
func _dive_in(out: Vector3) -> bool:
	_by_side(out, 0.9)
	await _wait(5)
	_move(-out)
	var dived := await _until(func() -> bool: return player.get("hiding_in") == box.hide_spot, 120)
	_move(Vector3.ZERO)
	await _until(func() -> bool: return box.hide_spot.peeking(), 60)
	return dived


func _run() -> void:
	await _until(func() -> bool: return player != null, 60)
	camp.set("cones_on", false)
	await _wait(30)
	var tasks = level.tasks
	var task: Dictionary = {}
	for t: Dictionary in tasks.list:
		if t.id == "scare":
			task = t
	_check("the task is on the camp's list: \"A box full of scares\"", task.get("text", "") == "A box full of scares" \
		and task.get("camp", false) and tasks.shown().has(task), task.get("text", "(none)"))
	var hint: String = task.get("hint", "")
	_check("its hint is 5 words at most: \"%s\"" % hint, hint != "" and hint.split(" ", false).size() <= 5,
		hint.split(" ", false).size())

	# To start with.
	var home: Vector3 = KeeperBox.spot(Campsite.FIRE)
	var out_from_middle: float = Vector2(box.global_position.x, box.global_position.z).distance_to(Forest.CAMP)
	var span := _flaps_range()
	_check("to start with: the box near the camp's edge, inside its clearing, open, its four flaps standing up",
		_flat(box.global_position, home) < 0.05 and out_from_middle > 7.5 and out_from_middle < Forest.CAMP_RADIUS - 1.5
		and box.flap_names().size() == 4 and span.x > 90.0 and span.y < 135.0 and box.opened() == 0.0
		and not box.hide_spot.peeking(),
		"%.2f m from its place, %.1f m from the camp's middle (its trees from %.1f m), flaps %s, peek open %.2f" % [
			_flat(box.global_position, home), out_from_middle, Forest.CAMP_RADIUS, _flaps_text(), box.opened()])
	# The size the old box was shown at (after play: "reduce its size"): its walls measured as shown.
	var model: MeshInstance3D = box.walls()
	var shown: AABB = box.global_transform.affine_inverse() * model.global_transform * model.mesh.get_aabb()
	_check("its walls are %.2f × %.2f m, %.3f m tall, the size the old box was shown at" % [KeeperBox.SIZE.x,
		KeeperBox.SIZE.z, KeeperBox.SIZE.y], (shown.size - KeeperBox.SIZE).length() < 0.005,
		"%.3f × %.3f m, %.3f m tall" % [shown.size.x, shown.size.z, shown.size.y])

	# Dragging it: E held at its side, with the move keys, any way, light.
	var side: Vector3 = box.global_basis.x
	side = Vector3(side.x, 0, side.z).normalized()
	var across: Vector3 = box.global_basis.z
	across = Vector3(across.x, 0, across.z).normalized()
	_by_side(side, GRIP_FROM)
	await _wait(10)
	_key(KEY_E, true)
	await _wait(5)
	_check("E held at its side takes it in his jaws, playing `drag`", task_node.gripped() and player.model.dragging,
		"gripped %s, dragging %s" % [task_node.gripped(), player.model.dragging])
	# He steps in to it, his snout to its rim, before it goes anywhere (27 Nov 2026, after play: "there is a
	# gap btw the box and raccon itself").
	var box_at: Vector3 = box.global_position
	for i in 40:
		if player.grip_ready:
			break
		await ticked
	var held_from: float = _flat(player.global_position, box.global_position) - KeeperBox.SIZE.x * 0.5
	_check("he steps in to it, his snout on its rim (%.2f m from its side), and it waits for him" % CampBox.HOLD_AT,
		player.grip_ready and absf(held_from - CampBox.HOLD_AT) < 0.03 and _flat(box.global_position, box_at) < 0.005,
		"ready %s, %.3f m from its side (from %.2f), the box moved %.3f m" % [player.grip_ready, held_from, GRIP_FROM,
			_flat(box.global_position, box_at)])
	var box_before: Vector3 = box.global_position
	var him_before: Vector3 = player.global_position
	var backing := 0
	var lean_most := 0.0
	var swing_most := 0.0
	var swung := Vector2(INF, -INF)
	var near_flap: String = box.flap_on(box.global_basis.inverse() * side)
	var near_least := INF
	var near_most := -INF
	var near_sum := 0.0
	var other: String = box.flap_on(box.global_basis.inverse() * across)
	_move(side)
	for i in 60:
		await ticked
		if i >= 10:
			if _clip() == "drag_walk" and player.model._anim.speed_scale > 0.5:
				backing += 1
			lean_most = maxf(lean_most, box.leaning().dot(side))
			swing_most = maxf(swing_most, absf(box.swing()))
			swung = Vector2(minf(swung.x, box.flap_angle(other)), maxf(swung.y, box.flap_angle(other)))
			near_least = minf(near_least, box.flap_angle(near_flap))
			near_most = maxf(near_most, box.flap_angle(near_flap))
			near_sum += box.flap_angle(near_flap)
	_move(Vector3.ZERO)
	await _wait(20)
	var pulled: float = (box.global_position - box_before).dot(side)
	var walked: float = (player.global_position - him_before).dot(side)
	_check("pulling, the box comes back with him, light: about %.1f m in a second" % CampBox.DRAG_SPEED,
		pulled > CampBox.DRAG_SPEED * 0.8 and absf(pulled - walked) < 0.02, "the box %.2f m, he %.2f m" % [pulled, walked])
	# Alive (27 Nov 2026, "Dragged, but alive", then after play, "looks completely off when we try to drag
	# it anywhere"): it tips toward him a little with his tugs, catches and swings on its middle a little,
	# its flaps sway, and the flap on his side is pushed down flat outside its wall, out of his face.
	_check("as he pulls it, it tips toward him a little, jolts and swings on its middle, his side's flap down",
		lean_most > 1.0 and lean_most <= KeeperBox.LEAN_MOST + 0.01 and swing_most > 0.3
		and swung.y - swung.x < 20.0
		and absf(near_sum / 50.0 - KeeperBox.GRIP_FLAP) < 8.0 and near_least > 200.0
		and near_most <= KeeperBox.FOLD_MOST + 0.01,
		"leaning toward him up to %.1f°, swung up to %.1f°, %s %.0f–%.0f°, %s %.0f–%.0f°, %.0f° on average (%s)" % [
			lean_most, swing_most, other, swung.x, swung.y, near_flap, near_least, near_most, near_sum / 50.0,
			_flaps_text()])
	box_before = box.global_position
	var easing := 0
	_move(-side)
	for i in 40:
		await ticked
		if i >= 10 and _clip() == "drag_walk" and player.model._anim.speed_scale < -0.5:
			easing += 1
	_move(Vector3.ZERO)
	await _wait(20)
	var pushed: float = (box_before - box.global_position).dot(side)
	_check("pushing, it goes ahead of him", pushed > 0.5, "%.2f m" % pushed)
	var still_clip := _clip()
	# His legs (27 Nov 2026, after play: "the raccon doesnt move this his legs just stand and it floats"):
	# backing off with it, he steps back (`drag_walk`); pushing it, he steps forward (it backwards); held
	# still, he tugs (`drag`).
	_check("pulling, he steps back with it (drag_walk); pushing, he steps forward (it backwards); still, he tugs (drag)",
		backing >= 45 and easing >= 25 and still_clip == "drag",
		"%d of 50 ticks stepping back, %d of 30 stepping forward, held still: %s" % [backing, easing, still_clip])
	box_before = box.global_position
	him_before = player.global_position
	var turned_from: float = box.global_rotation.y
	_move(across)
	await _wait(40)
	_move(Vector3.ZERO)
	await _wait(20)
	var slid: float = (box.global_position - box_before).dot(across)
	var stepped: float = (player.global_position - him_before).dot(across)
	var turned := absf(rad_to_deg(angle_difference(turned_from, box.global_rotation.y)))
	var to_him := player.global_position - box.global_position
	to_him = Vector3(to_him.x, 0, to_him.z)
	var faces: float = _flat_dir(box.global_basis.x).dot(to_him.normalized())
	# Since 27 Nov 2026 it trails his mouth, turning to keep the side he has it by to him: taken
	# sideways, it swings round behind him (till then it slid along beside him, square).
	_check("sideways, it swings round to trail him, the side he has it by to him, his snout still on its rim",
		slid > 0.3 and stepped > 0.5 and turned > 15.0 and faces > 0.97
		and absf(to_him.length() - KeeperBox.SIZE.x * 0.5 - CampBox.HOLD_AT) < 0.03,
		"the box %.2f m, he %.2f m, turned %.0f°, its side to him %.3f, he's %.3f m from its side" % [slid, stepped,
			turned, faces, to_him.length() - KeeperBox.SIZE.x * 0.5])
	# Held still, his `drag` clip tugs on: each heave tips it toward him, and it drops flat again as he
	# eases forward. He lets go at the top of a heave.
	var toward_him := to_him.normalized()
	var tug_most := -INF
	var tug_least := INF
	for i in 90:
		await ticked
		var toward: float = box.leaning().dot(toward_him)
		tug_most = maxf(tug_most, toward)
		tug_least = minf(tug_least, toward)
		if i >= 50 and toward >= KeeperBox.TUG_TIP * 0.7 and box.tug() > 0.9:
			break
	var held_lean: float = box.leaning().dot(toward_him)
	var rocked := INF
	_key(KEY_E, false)
	for i in 3:
		await ticked
		rocked = minf(rocked, box.leaning().dot(toward_him))
	box_before = box.global_position
	_move(toward_him)
	for i in 40:
		await ticked
		rocked = minf(rocked, box.leaning().dot(toward_him))
	_move(Vector3.ZERO)
	await _wait(10)
	var lean_after: float = box.leaning().length()
	_check("letting go of E lets go, and it stays where it's got to", not task_node.gripped()
		and _flat(box.global_position, box_before) < 0.005, "gripped %s, moved %.3f m" % [task_node.gripped(),
			_flat(box.global_position, box_before)])
	_check("held still, his tugs tip it toward him and it drops flat between; let go, it drops back flat, rocking past it, and settles",
		tug_most >= KeeperBox.TUG_TIP * 0.7 and tug_most <= KeeperBox.LEAN_MOST + 0.01 and tug_least < 0.8
		and held_lean > 2.0 and rocked < -0.15 and lean_after < 0.2,
		"tugging, toward him %.1f° to %.1f°; %.1f° as he let go, back past flat to %.1f°, %.2f° after 0.9 s" % [
			tug_least, tug_most, held_lean, -rocked, lean_after])

	# Pushed against the green tent's back, it stops there.
	var tent := Transform3D(Basis(Vector3.UP, deg_to_rad(Campsite.OTHER_TENT[1])),
		Vector3(Campsite.OTHER_TENT[0].x, 0, Campsite.OTHER_TENT[0].y))
	var back: Vector3 = -tent.basis.z
	var gap := 0.5
	box.put_down(tent.origin + back * (2.1 * 0.5 + KeeperBox.SIZE.z * 0.5 + gap), Campsite.OTHER_TENT[1] * PI / 180.0)
	await _wait(5)
	_by_side(back, GRIP_FROM)
	await _wait(10)
	_key(KEY_E, true)
	await _wait(5)
	box_before = box.global_position
	_move(-back)
	await _wait(90)
	_move(Vector3.ZERO)
	await _wait(10)
	var went: float = (box_before - box.global_position).dot(back)
	var clear: bool = task_node.call("_in_the_way", box.global_transform).is_empty()
	_check("pushed against the green tent, it stops there", task_node.gripped() and went > gap - 0.1
		and went < gap + 0.02 and clear, "it went %.2f m of the %.2f m to the tent, clear of it %s" % [went, gap, clear])
	_key(KEY_E, false)
	await _wait(5)

	# Back home, and into it.
	box.put_down(home, deg_to_rad(KeeperBox.TURN))
	await _wait(10)
	var from_side: Vector3 = box.global_basis.x
	from_side = Vector3(from_side.x, 0, from_side.z).normalized()
	var dived: bool = await _dive_in(from_side)
	var far_flap: String = box.flap_on(Vector3(0, 0, box.flap_side()))
	var shut := true
	for flap_name: String in box.flap_names():
		if flap_name != far_flap and box.flap_angle(flap_name) > 5.0:
			shut = false
	var ajar: float = box.flap_angle(far_flap)
	_check("walking into it, he dives in: hidden, its flaps shut over him, his eyes peeking out under the far one",
		dived and box.hide_spot.covers(player) and box.hide_spot.peeking() and box.opened() > 0.5 and shut
		and ajar > 8.0 and ajar < KeeperBox.FLAP_OPEN + 6.0,
		"in it %s, hidden %s, peeking %s, open %.2f, flaps %s (the far one %s)" % [dived, box.hide_spot.covers(player),
			box.hide_spot.peeking(), box.opened(), _flaps_text(), far_flap])
	var keys: Array = task_node.prompts()
	_check("in it, its keys show: F, \"Make noise\", and E, \"Jump out\"", _keys_say(keys, "Make noise", "Jump out")
		and keys[0].ready, _keys_text(keys))

	# With nobody near: E pops him out, no fright.
	var nearest := INF
	for person: CampPerson in camp.people:
		nearest = minf(nearest, _flat(person.global_position, box.global_position))
	await _wait(20)
	await _tap(KEY_E)
	await _until(func() -> bool: return not player.call("is_hopping"), 60)
	await _wait(5)
	var flung := _flaps_range()
	_check("with nobody near, E pops him out, its flaps flung open: nobody's frightened, the task isn't done",
		player.get("hiding_in") == null and flung.x > 30.0 and task_node.scared == 0 and not tasks.is_done("scare"),
		"out %s, flaps %s, scared %d, done %s (the nearest camper %.1f m off)" % [player.get("hiding_in") == null,
			_flaps_text(), task_node.scared, tasks.is_done("scare"), nearest])

	# By the fire, where people are: F, then E.
	var by_fire := Vector3(Campsite.FIRE.x - 0.2, 0, Campsite.FIRE.y + 3.3)
	box.put_down(by_fire, deg_to_rad(KeeperBox.TURN))
	await _wait(60)
	var in_again: bool = await _dive_in(from_side)
	await _wait(20)
	var hearers := 0
	for person: CampPerson in camp.people:
		if _flat(person.global_position, box.global_position) <= CampBox.HEAR_RUSTLE:
			hearers += 1
	await _tap(KEY_F)
	var shook: bool = box.hide_spot.get("_rustle_t") >= 0.0
	var dim: Array = task_node.prompts()
	var checker: CampPerson = null
	for person: CampPerson in camp.people:
		if person.get("_checking"):
			checker = person
	var came := false
	if checker:
		var bent := func() -> bool:
			return _flat(checker.global_position, box.global_position) < CampPerson.CHECK_NEAR + 0.3 				and checker.anim.current_animation == "bend"
		came = await _until(bent, 60 * 15)
	_check("F in it: it shakes, and the nearest who hears it comes up to it and bends over it", in_again
		and task_node.rustles == 1 and shook and checker != null and came,
		"in it %s, rustles %d, shook %s, %d within earshot, %s came %s (%.2f m off, playing %s)" % [in_again,
			task_node.rustles, shook, hearers, checker.role if checker else "nobody", came,
			_flat(checker.global_position, box.global_position) if checker else -1.0,
			checker.anim.current_animation if checker else "-"])
	var near_keys: Array = task_node.prompts()
	_check("F is dim till it can rustle again; with them there, E says \"Scare!\"", dim.size() == 2
		and not dim[0].ready and _keys_say(near_keys, "Make noise", "Scare!") and near_keys[0].ready,
		"just after F: %s; with them there: %s" % [_keys_text(dim), _keys_text(near_keys)])
	await _tap(KEY_E)
	await _wait(3)
	# Since 29 Nov 2026 the one who came to look falls over; the others near take fright, as ever.
	var fell: bool = checker != null and checker.state == CampPerson.State.FALLEN and task_node.felled == checker
	await _until(func() -> bool: return not player.call("is_hopping"), 60)
	await _wait(5)
	var toward: float = _flat(player.global_position, checker.global_position) if checker else INF
	_check("E bursts him out at them: the one who came to look falls over, and Scare a camper is done", fell
		and player.get("hiding_in") == null and task_node.scared >= 1 and tasks.is_done("scare")
		and toward < _flat(box.global_position, checker.global_position) and task_node.prompts().is_empty(),
		"%s %s, out %s, scared %d, done %s, he's %.2f m from them, keys %s" % [checker.role if checker else "nobody",
			CampPerson.State.keys()[checker.state] if checker else "-", player.get("hiding_in") == null,
			task_node.scared, tasks.is_done("scare"), toward, _keys_text(task_node.prompts())])
	await _fall_check(checker)
	await _theirs_check(checker)
	# She gets up and flees, as she does; the box waits for a man (camp_box.gd `carrier`).
	if checker and checker.role == "girl":
		var up := await _until(func() -> bool: return checker.state in [CampPerson.State.FLEE, CampPerson.State.COWER],
			60 * 10)
		_check("she gets up (stumble_up) and runs off, as she does, leaving the box", up and task_node.carrier != checker
			and not task_node.carried() and box.visible, "%s, playing %s, the box carried %s" % [
				CampPerson.State.keys()[checker.state], checker.anim.current_animation, task_node.carried()])
	else:
		_check("(the one who came is a man: he takes it away himself)", true, checker.role if checker else "nobody")

	# Once the camp's calm, a man at his routine comes for it.
	var lifted := await _until(func() -> bool: return task_node.carried(), 60 * 45)
	var man: CampPerson = task_node.carrier
	var lift_clip: String = man.anim.current_animation if man else "-"
	await _until(func() -> bool: return man == null or man.stow_stage() == 2, 60 * 5)
	await _wait(10)
	var held: Vector3 = _in_hands(man)
	_check("once the camp's calm, a man at his routine comes and lifts it into his hands", lifted and man != null
		and man.role != "girl" and box.get_parent() is Skeleton3D and held.y > 0.85 and held.y < 1.4
		and held.x > 0.2 and held.x < 0.6 and absf(held.z) < 0.15,
		"%s, lifting it in %s; its bottom %.2f m up, %.2f m ahead of him, %.2f m to the side; on his skeleton %s" % [
			man.name if man else "nobody", lift_clip, held.y, held.x, held.z, box.get_parent() is Skeleton3D])
	if man == null:
		print("RESULT: FAILED (%d checks, %d failed, cut short)" % [_checks, _failed + 1])
		quit(1)
		return
	# Frightened with it in his hands, he puts it down, still theirs.
	await _wait(30)
	man.alert()
	await _wait(3)
	var ahead: float = (box.global_position - man.global_position).dot(_flat_dir(man.global_basis.z))
	_check("frightened with it in his hands, he puts it down in front of him, and it's still theirs",
		not task_node.carried() and box.visible and box.global_position.y < 0.01 and ahead > 0.3 and ahead < 0.8
		and task_node.claimed and not box.hide_spot.monitoring and task_node.carrier == null,
		"carried %s, %.2f m up, %.2f m ahead of him, theirs %s, a hiding place %s" % [task_node.carried(),
			box.global_position.y, ahead, task_node.claimed, box.hide_spot.monitoring])
	# Once it's calm again, a man comes back for it, and carries it to a tent in both hands.
	var again := await _until(func() -> bool: return task_node.carried(), 60 * 45)
	man = task_node.carrier
	await _until(func() -> bool: return man == null or man.stow_stage() == 2, 60 * 5)
	var ticks := 0
	var lowest := INF
	var highest := -INF
	var off_most := 0.0
	var carried_ticks := 0
	while man and man.stow_stage() == 2 and ticks < 60 * 30:
		await ticked
		ticks += 1
		var at: Vector3 = _in_hands(man)
		if ticks > roundi(UP_AFTER * Engine.physics_ticks_per_second):
			lowest = minf(lowest, at.y)
			highest = maxf(highest, at.y)
		off_most = maxf(off_most, absf(at.z))
		if man.anim.current_animation == ("carry" if man.anim.has_animation("carry") else "walk"):
			carried_ticks += 1
	_check("once it's calm again, a man comes back for it and carries it to a tent in both hands, riding in them",
		again and man != null and ticks > 60 and carried_ticks > ticks * 0.8 and lowest > 0.85 and highest < 1.4
		and off_most < 0.15,
		"%s, %d ticks carrying it (%d playing carry), its bottom %.2f–%.2f m up from %.1f s in, up to %.2f m to the side"
		% [man.name if man else "nobody", ticks, carried_ticks, lowest, highest, UP_AFTER, off_most])
	var gone := await _until(func() -> bool: return task_node.stowed, 60 * 5)
	var at_door: float = _flat(man.global_position, task_node.door_stand()) if man else INF
	var bending: String = man.anim.current_animation if man else "-"
	var routine_again := await _until(func() -> bool: return man.state in [CampPerson.State.RETURN, CampPerson.State.WORK],
		60 * 5)
	_check("at the tent's door he bends in, it's gone in there for good, he's back at his routine, the task still done",
		gone and not box.visible and at_door < 0.4 and bending == "bend" and routine_again and tasks.is_done("scare")
		and not box.hide_spot.monitoring and not task_node.call("_open"),
		"put away %s, shown %s, %.2f m from the door, playing %s, back %s, done %s" % [gone, box.visible, at_door,
			bending, routine_again, tasks.is_done("scare")])

	# A fresh box by the camper: he comes to look, falls over backwards, and takes it away himself.
	var camper: CampPerson = camp.camper
	await _until(func() -> bool: return camper.state == CampPerson.State.WORK and camp.clock - camp.frightened > 3.0,
		60 * 40)
	task_node.claimed = false
	task_node.stowed = false
	task_node.felled = null
	task_node.carrier = null
	box.visible = true
	var spot: Vector3 = _spot_by(camper)
	box.put_down(spot, camper.rotation.y)
	await _wait(10)
	var away_side: Vector3 = _flat_dir(spot - camper.global_position)
	var by_him: bool = await _dive_in(away_side)
	await _wait(20)
	await _tap(KEY_F)
	var bent_over := func() -> bool:
		return camper.checking() and camper.anim.current_animation == "bend" 			and _flat(camper.global_position, box.global_position) < CampPerson.CHECK_NEAR + 0.3
	var came_b := await _until(bent_over, 60 * 15)
	await _tap(KEY_E)
	await _wait(3)
	var over: bool = camper.state == CampPerson.State.FALLEN and task_node.felled == camper
	_check("a fresh box by the camper: rustled, he comes to look; E, and he's the one who falls",
		by_him and came_b and over, "in it %s, came %s, %s (the box %.1f m from him)" % [by_him, came_b,
			CampPerson.State.keys()[camper.state], _flat(spot, camper.global_position)])
	await _fall_check(camper)
	var took := await _until(func() -> bool: return task_node.held_by(camper), 60 * 15)
	var stood: String = camper.anim.assigned_animation
	var stowed_b := await _until(func() -> bool: return task_node.stowed, 60 * 30)
	_check("he gets up and takes it away himself: lifts it, carries it into a tent, and it's gone",
		took and stowed_b and not box.visible, "in his hands %s (after %s), put away %s" % [took, stood, stowed_b])

	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _checks, _failed])
	quit(1 if _failed > 0 else 0)

extends SceneTree
## The cake and the end of level 1 at the camp (scripts/camp_finale.gd, 23 Nov 2026; since 7 Dec 2026 the girl's
## birthday, and the trap's the raccoon's: CHANGE-BRIEF.md, "the rope across his way trips him with the cake, and the
## beanie's taken on its own"): the camper brings a cake out onto the picnic table and paces out his way to the girl's
## chair; the crate's rope tied across that way brings him out with it lit, and he trips over it into the cake face
## first; his beanie flies off, the raccoon goes for it on his own, the chase, the lip and "To be continued".
##
## In the real level (main.tscn at the developer menu's "fire" point: the open world, the fire burning; the camp's tasks
## are ticked here one by one), with the campers blind to him (campsite.gd `cones_on` off, as `--dev-unseen` has them);
## driven through the game loop with real key presses (Input.parse_input_event, and the move keys through
## Input.action_press), read each physics tick after the game's. It checks:
##   - the camper's clips: carry and present looping, stumble and stumble_up one-shots;
##   - since 9 Dec 2026, seven of the camp's eight tasks done, no cake yet and the forest loop on; the eighth, Happy
##     Birthday takes over the camp's music; he goes into his tent for it under a thought of it, carries it out in both
##     hands (`carry`) and sets it down on the picnic table's north end, unlit; then he paces out his way to her chair
##     and looks it over (`bend`), and (since 14 Dec 2026, CHANGE-BRIEF.md's revision "the party starts once the cake's
##     out") goes straight on to light it, not back to his routine, nobody gathering till then (till that day, back to
##     his routine); the cake isn't the raccoon's to take; (till 9 Dec 2026 two tasks done and then a third,
##     CAKE_OUT_AFTER);
##   - its task goes on the TO DO list (its name 4 to 7 words, its hint 5 at most), the key task at the bottom of the
##     screen, not counted by all_done(), and since 9 Dec 2026 it's all the list shows; since 15 Dec 2026
##     (CHANGE-BRIEF.md's revision of that day, "the bear bag on her head is the finale, and a cutscene into the run",
##     F3) the bear bag's, "Crown her with the bear bag", hint "Drop it from the limb." (the cake's till then);
##   - the party starts on its own: he lights the candles and calls them (till 14 Dec 2026 the cake waited for the rope);
##   - a miss: the bag still up, he carries it to her and holds it out (`present`), everyone there, singing, seeing only
##     0.3 of their sight; at the song's end the candles out, everyone back to their routines, the cake back on the
##     table, the task still not done;
##   - after a miss the party comes round again on its own, AGAIN_AFTER later, not before;
##   - since 15 Dec 2026 (F5): up the bear bag's tree and out along its limb over her chair, as he lights it and they
##     gather, no E there; once they sing to her, its E;
##   - (F6) chewed through as he holds the cake out to her, it lands on her head and bursts: on that tick its task's
##     ticked, once, and the keys are held;
##   - (F7) startled, he stumbles with the cake (`stumble`), turned away from her chair, there within TURN_AWAY: the
##     cake out of his hands, onto the ground ahead of him, then on his face (his head bone), its candles out; neither
##     the cake nor his head lands in her chair or on a man; his beanie hidden on his head, a loose one flying on ahead;
##     the men coming round him, the girl in her chair;
##   - (from 7 to 15 Dec 2026 the rope's checks, the trap then: his way's footprints with the coil in the raccoon's
##     mouth; tied elsewhere, no tick; tied across his way, ticked, and he came with no wait; sprung by the low-poly man,
##     the task back on the list; tied across again, ticked again; over it he went, forward, and the knot gave);
##   - since 16 Dec 2026 (CHANGE-BRIEF.md's revision "the chase gets music of its own"), as it lands on her head Happy
##     Birthday plays on; as he drops off the limb for the beanie (the author: "as soon as the raccon drops from the
##     tree after the task is done this should initate") it stops, within main.gd SONG_OUT, and the chase's own music
##     (assets/audio/music/chase-loop.wav, "Cartoon Gallop") starts from its first beat on the music's bus, at
##     CHASE_MUSIC_DB (a silent stand-in, were the file not there, so the switch is still measured);
##   - the raccoon goes for the beanie on his own, the keys held (a move key held the other way doesn't stop him), and
##     takes it within FETCH_GIVE_UP; then the chase starts at once: the keys his, "RUN!", and the moth leads the way;
##     the camper gets up (`stumble_up`) and the cake drops off his face to the ground; the other men stamp first, then
##     go after him; the girl takes fright; once he's up, the camper goes after him too;
##   - they chase him out of the camp, never giving up; caught, he drops the beanie; since 16 Dec 2026 (CHANGE-BRIEF.md's
##     revision "caught, he keeps the beanie, and never leaps through a wall") he keeps it on his head, and leaps away;
##   - since 16 Dec 2026 (CHANGE-BRIEF.md's revision "the men climb the stone, and he rolls down to the road", D3 to D5
##     and D8), with the beanie still on his head, past the gully's bend he loses his footing and rolls on his own, the
##     keys held from that tick: down the run, over the lip and down the bank, to rest on the road's near edge, never
##     caught; since its step 3 (D6 to D8), the car comes down the road's near lane from out of sight to the north, its
##     front passing him CampFinale.DIZZY after he came to rest, CampFinale.CAR_MISS in front of him, never nearer him
##     than 0.5 m, its headlights on; the men head for the lip and none of them comes down; CampFinale.CAR_PAST after
##     the car passed him the chase is over, the men still on their way, and "To be continued", and under it "Next: the
##     city", the chase's music easing out under them. (Till step 3, once the men were angry at the lip and he'd sat there DIZZY, "To be continued" alone. From
##     14 Dec 2026, R7 and R8: over the lip's edge
##     and down the bank on his own feet, the men angry at the lip, no getting back up the bank, and on along the verge
##     CampFinale.AWAY_PAST; from 30 Nov 2026, through the lane's gate in the forest's east hedge, which the camper
##     slammed behind him; till then with the beanie at the forest's north-east edge, "To be continued".)
## How it measures: the misses' 25 s songs are cut short (`_song_t`); he's out on the limb, the rope over the bag
## within his reach ahead of him, as he lights it and they gather, and chews it through once the camper's holding the
## cake out to her (as most will: they sing there SONG_TIME); its burst read on the tick it comes, after the game's.
## Run it from the project folder:
##   bash scripts/run-test.sh test_cake_finale.gd 60
## It prints PASS or FAIL per check and a count, and quits with exit code 1 if any check fails.
## Written by Claude Code on 23 Nov 2026; the song's since 7 Dec 2026, the rope across his way from later that day, and
## the bear bag on her head since 15 Dec 2026.

signal ticked

const DevMenu := preload("res://scripts/dev_menu.gd")
const CampFinale := preload("res://scripts/camp_finale.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const CampBearBag := preload("res://scripts/camp_bear_bag.gd")
const Campsite := preload("res://scripts/campsite.gd")
const Player := preload("res://scripts/player.gd")
const Forest := preload("res://scripts/forest.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")
const S := CampPerson.State
const MOVES := ["move_left", "move_right", "move_forward", "move_back"]

var level: Node
var camp: Node
var player: CharacterBody3D
var finale: CampFinale
var camper: CampPerson
var bag: CampBearBag

var _checks := 0
var _failed := 0
var _tick := 0
## How often the bear bag's task was ticked (a lambda can't set a local of its own). (Till 15 Dec 2026 the cake's, and
## how often it was put back.)
var _bag_ticks := 0


func _initialize() -> void:
	var probe := Probe.new()
	probe.test = self
	probe.process_physics_priority = 1000
	root.add_child(probe)
	DevMenu._next = "fire"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	print("The cake and the end of level 1: the real level at the developer menu's \"fire\" point, %d physics"
		% Engine.physics_ticks_per_second + " ticks a second")
	_run()


class Probe extends Node:
	var test: Object

	func _physics_process(_delta: float) -> void:
		test.call("step")


func step() -> void:
	_tick += 1
	if player == null and level and level.get("player") and level.get("finale"):
		camp = level.campsite
		finale = level.finale
		camper = camp.camper
		player = level.player
		bag = camp.bear_bag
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


func _tap(keycode: int) -> void:
	_key(keycode, true)
	await _wait(2)
	_key(keycode, false)
	await _wait(2)


## E held for `seconds` (and a little more).
func _hold_e(seconds: float) -> void:
	_key(KEY_E, true)
	await _wait(_secs(seconds) + 6)
	_key(KEY_E, false)
	await _wait(3)


func _wait(n: int) -> void:
	for i in n:
		await ticked


func _until(cond: Callable, most: int) -> bool:
	for i in most:
		if cond.call():
			return true
		await ticked
	return cond.call()


func _secs(s: float) -> int:
	return int(round(s * Engine.physics_ticks_per_second))


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _v2(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


## The point `s` metres along the chase's run's middle (chase_lane.gd `line`), and the way it runs there (x, z).
func _run_point(lane: Object, s: float) -> Array:
	var line: PackedVector2Array = lane.get("line")
	var run := 0.0
	for i in range(1, line.size()):
		var seg := line[i].distance_to(line[i - 1])
		if run + seg >= s:
			return [line[i - 1].lerp(line[i], (s - run) / seg), (line[i] - line[i - 1]).normalized()]
		run += seg
	return [line[-1], (line[-1] - line[-2]).normalized()]


## Puts him at `from`, facing `at` (he faces his -Z).
func _stand(from: Vector3, at: Vector3) -> void:
	player.call("place", Vector3(from.x, ChaseLane.height(Vector2(from.x, from.z)) + 0.02, from.z))
	player.rotation.y = atan2(-(at.x - from.x), -(at.z - from.z))
	player.velocity = Vector3.ZERO


## Puts him on the ground `back` m from `at`, on its side toward `from_side`, facing it.
func _stand_at(at: Vector3, from_side: Vector3, back: float) -> void:
	var out := Vector3(from_side.x - at.x, 0.0, from_side.z - at.z)
	out = out.normalized() if out.length() > 0.01 else Vector3.BACK
	_stand(Vector3(at.x, 0.0, at.z) + out * back, at)
	await _wait(12)


## Holds the move keys that point him along `way` on the ground (turned by the camera's yaw).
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


func _task(id: String) -> Dictionary:
	for t: Dictionary in level.tasks.list:
		if t.id == id:
			return t
	return {}


## Since 9 Dec 2026: whether the camp's music (main.gd's player from the speaker) is playing the track `file`.
func _music_is(file: String) -> bool:
	var music: AudioStreamPlayer3D = level.get("_music")
	return music != null and music.stream != null and music.stream.resource_path.ends_with(file)


## The ids of `list`'s tasks, in order.
func _ids(list: Array) -> String:
	return " ".join(list.map(func(t: Dictionary) -> String: return t.id))

func _words(text: String) -> int:
	return text.split(" ", false).size()


## The campers other than the camper, in the camp's order.
func _others() -> Array:
	return camp.people.filter(func(p: CampPerson) -> bool: return p != camper)


func _clip() -> String:
	return camper.anim.assigned_animation if camper.anim else ""


func _their_clip(person: CampPerson) -> String:
	return person.anim.assigned_animation if person.anim else ""


func _lit() -> bool:
	var flames: Array = finale.get("_flames")
	return flames.all(func(f: Node3D) -> bool: return f.visible)


func _unlit() -> bool:
	var flames: Array = finale.get("_flames")
	return flames.all(func(f: Node3D) -> bool: return not f.visible)


## The cake standing on the picnic table's north end.
func _cake_on_picnic() -> bool:
	var at: Vector3 = finale.table_at() + Vector3.UP * Campsite.PICNIC_TOP
	return finale.cake.visible and finale.cake.get_parent() == finale and finale.cake.global_position.distance_to(at) < 0.03


## Every one of the others at their place for the song: the girl sitting in her chair, the men either side of the
## camper's place, a step back, facing her chair and swaying.
func _all_there() -> bool:
	var i := 0
	for person: CampPerson in _others():
		if not person.gathered():
			return false
		if person.role == "girl":
			if _flat(person.global_position, camp.chair.sit_spot()) > 0.12 or _their_clip(person) != "sit":
				return false
		else:
			var to := finale.present_face() - person.global_position
			var off := rad_to_deg(absf(angle_difference(person.rotation.y, atan2(to.x, to.z))))
			if _flat(person.global_position, finale.man_spot(i)) > CampPerson.GATHER_NEAR or off > 25.0 or _their_clip(person) != "dance":
				return false
			i += 1
	return true


func _song_text() -> String:
	var bits := []
	var i := 0
	for person: CampPerson in _others():
		var place: Vector3 = camp.chair.sit_spot() if person.role == "girl" else finale.man_spot(i)
		bits.append("%s state %d %s, %.2f m from place" % [person.name, person.state, _their_clip(person),
			_flat(person.global_position, place)])
		if person.role != "girl":
			i += 1
	return "; ".join(bits)


## Since 15 Dec 2026: walks into the bear bag's trunk to climb it, up it (W), and out along its limb till the rope over the
## bag is within his reach ahead of him (as its E would show, but before they sing it doesn't), as bear_bag_test.gd does.
func _climb_out() -> void:
	var run: Vector3 = bag._run()
	_stand(bag.global_position + run * (float(bag.tree.clear) + 0.45), bag.global_position)
	await _wait(12)
	_move(-run)
	await _until(func() -> bool: return player.climbing, _secs(3.0))
	_move(Vector3.ZERO)
	Input.action_press("move_forward")
	await _until(func() -> bool: return player._climb_along >= player._climb_top() - 0.02, _secs(6.0))
	_move(Vector3.ZERO)
	await _wait(6)
	_move(run)
	await _until(func() -> bool: return player.on_limb and not player.is_hopping(), _secs(2.0))
	await _until(func() -> bool: return player.limb_along() >= CampBearBag.HANG_AT - 0.6, _secs(5.0))
	_move(Vector3.ZERO)
	await _wait(20)


func _finish() -> void:
	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _checks, _failed])
	quit(1 if _failed > 0 else 0)


func _run() -> void:
	await _until(func() -> bool: return player != null, 60)
	camp.set("cones_on", false)
	level.tasks.ticked.connect(func(id: String) -> void: _bag_ticks += 1 if id == CampFinale.BAG_TASK.id else 0)
	await _wait(5)

	# The clips.
	var anim: AnimationPlayer = camper.anim
	var modes := []
	for clip: String in ["carry", "present", "stumble", "stumble_up"]:
		modes.append(anim.get_animation(clip).loop_mode if anim.has_animation(clip) else -1)
	_check("his clips: carry and present looping, stumble and stumble_up one-shots", modes == [Animation.LOOP_LINEAR,
		Animation.LOOP_LINEAR, Animation.LOOP_NONE, Animation.LOOP_NONE], modes)

	# The cake out once every one of the camp's tasks is done (since 9 Dec 2026; from 7 Dec 2026 CAKE_OUT_AFTER, three,
	# the marshmallows counting). In the list's order, all but the last. Since 15 Dec 2026 the rope's task in the bear
	# bag's place (CHANGE-BRIEF.md's revision of that day).
	for id: String in ["marshmallows", "music", "pizza", "cooler", "mallet", "tent", "trip"]:
		level.tasks.done(id)
	await _wait(_secs(CampFinale.FETCH_AFTER + 2.0))
	_check("seven of the camp's eight tasks done: no cake yet, and the forest loop still on",
		level.tasks.camp_done() == level.tasks.camp_count() - 1 and level.tasks.camp_count() == 8
		and finale.phase == CampFinale.Phase.WAIT and not finale.cake.visible and camper.state != S.CAKE
		and _music_is("forest-loop.wav"), "%d of %d done, phase %d, cake shown %s, forest loop %s" % [
			level.tasks.camp_done(), level.tasks.camp_count(), finale.phase, finale.cake.visible,
			_music_is("forest-loop.wav")])
	level.tasks.done("scare")
	# Since 20 Dec 2026 Happy Birthday eases in over the forest loop after the task's chime (main.gd
	# BIRTHDAY_CROSSFADE), so it's read once it's started, up to 4 s on; its expected values are as they were.
	await _until(func() -> bool: return _music_is("happy-birthday.wav") and level._music.playing, _secs(4.0))
	await _wait(_secs(0.2))
	_check("the eighth: Happy Birthday takes over the camp's music, from the speaker, from its start",
		_music_is("happy-birthday.wav") and level._music.playing and not level._music.stream_paused
		and level._music.get_playback_position() < 1.0, "happy birthday %s, playing %s, paused %s, at %.2f s" % [
			_music_is("happy-birthday.wav"), level._music.playing, level._music.stream_paused,
			level._music.get_playback_position()])
	var thought := [false]
	var went := await _until(func() -> bool:
		if camper.state == S.CAKE and camper.thought() == "cake":
			thought[0] = true
		return _clip() == "carry" and finale.cake.visible and finale.cake.get_parent() is BoneAttachment3D, _secs(60.0))
	_check("then he goes into his tent for the cake under a thought of it, and carries it out in both hands (carry)",
		went and thought[0], "state %d, clip %s, thought %s, cake under %s" % [camper.state, _clip(), thought[0],
			finale.cake.get_parent().name])
	var out := await _until(func() -> bool: return finale.phase == CampFinale.Phase.OUT, _secs(40.0))
	var set_down := out and _cake_on_picnic() and _unlit()
	# Then he paces out his way to her chair and looks it over; since 14 Dec 2026 (CHANGE-BRIEF.md's revision "the party
	# starts once the cake's out") straight on from there to light it, not back to his routine first.
	var paced := [false, false, false]
	var looked_at := [-1]
	var lit_on := await _until(func() -> bool:
		if camper.state == S.CAKE and _flat(camper.global_position, finale.present_spot()) < 0.3 and _clip() == "bend":
			paced[0] = true
		if _others().any(func(p: CampPerson) -> bool: return p.state == S.GATHER):
			paced[1] = true
		if camper.state == S.WORK:
			paced[2] = true
		# Done looking it over (camp_person.gd `_pace`, its stage 6): on that tick he's called on to light it.
		if paced[0] and looked_at[0] < 0 and int(camper.get("_cake_stage")) != 6:
			looked_at[0] = _tick
		return finale.phase == CampFinale.Phase.LIGHTING, _secs(40.0))
	var on_after := float(_tick - looked_at[0]) / Engine.physics_ticks_per_second if looked_at[0] >= 0 else INF
	_check("he sets it down on the picnic table's north end, unlit; then paces out his way to her chair, looks it over "
		+ "(bend), and goes straight on to light it (%.2f s after), not back to his routine, nobody gathering till then"
		% on_after, set_down and paced[0] and lit_on and on_after < 0.1 and not paced[2] and not paced[1],
		"set down %s (%.2f m off), at her chair %s, lighting %s (phase %d), at his routine %s, gathered %s" % [set_down,
			finale.cake.global_position.distance_to(finale.table_at() + Vector3.UP * Campsite.PICNIC_TOP), paced[0],
			lit_on, finale.phase, paced[2], paced[1]])
	var near_it := 0
	for spot: Node in level.get_tree().get_nodes_in_group("interactable"):
		if spot is Node3D and _flat((spot as Node3D).global_position, finale.cake.global_position) < 0.5:
			near_it += 1
	_check("it isn't the raccoon's (nothing to take there, no E)", not finale.cake.is_in_group("grabbable")
		and near_it == 0, "grabbable %s, %d jobs at it" % [finale.cake.is_in_group("grabbable"), near_it])
	var task := _task(CampFinale.BAG_TASK.id)
	await _wait(_secs(2.0))
	var plan = level.get("_plan")
	var key_shown: String = plan.key_showing() if plan else "(no plan)"
	# Since 15 Dec 2026 the bear bag's (CHANGE-BRIEF.md, "the bear bag on her head is the finale", F3); the cake's till then.
	_check("its task goes on the TO DO list, \"%s\" (%d words), hint \"%s\" (%d), the key task at the bottom of the screen, "
		% [task.get("text", ""), _words(task.get("text", "")), task.get("hint", ""), _words(task.get("hint", ""))]
		+ "not counted by all_done(), and it's all the list shows", not task.is_empty() and not task.done
		and task.text == "Crown her with the bear bag" and task.hint == "Drop it from the limb."
		and _words(task.text) >= 4 and _words(task.text) <= 7 and _words(task.hint) <= 5
		and level.tasks.key_task().get("id", "") == task.id and key_shown == task.id and _ids(level.tasks.shown()) == task.id
		and _ids(plan.listed()) == task.id and level.tasks.all_done() == level.tasks.list.all(
			func(t: Dictionary) -> bool: return t.done or t.get("finale", false)), "key task %s, at the bottom %s, listed %s" % [
			level.tasks.key_task().get("id", "(none)"), key_shown, _ids(level.tasks.shown())])

	# The party starts on its own (since 14 Dec 2026; till then the cake waited for the rope).
	var called := await _until(func() -> bool: return bool(finale.get("_called")), _secs(40.0))
	_check("the party starts on its own: he lights the candles and calls them to her chair, the task not done",
		called and _lit() and finale.phase == CampFinale.Phase.LIGHTING and not _task(CampFinale.BAG_TASK.id).done,
		"called %s, lit %s, phase %d, done %s" % [called, _lit(), finale.phase, _task(CampFinale.BAG_TASK.id).done])
	_stand(Vector3(Campsite.FIRE.x, 0.0, Campsite.FIRE.y + 11.0), camper.global_position)

	# A miss: the bag still up, he carries it to her, and they sing to her there.
	var to_her := await _until(func() -> bool: return finale.phase == CampFinale.Phase.SONG, _secs(90.0))
	await _wait(_secs(0.6))
	var to_chair := finale.present_face() - camper.global_position
	var facing := rad_to_deg(absf(angle_difference(camper.rotation.y, atan2(to_chair.x, to_chair.z))))
	await _until(func() -> bool: return _all_there(), _secs(6.0))
	_check("a miss: with the bag still up he gets to her chair and holds it out to her, lit (present), facing it; "
		+ "everyone's there, singing", to_her and _flat(camper.global_position, finale.present_spot()) < 0.2
		and facing < 20.0 and _clip() == "present" and _lit() and finale.singing() and _all_there() and bag.hung,
		"phase %d, %.2f m from his place, %.0f degrees off, clip %s, bag up %s; %s" % [finale.phase,
			_flat(camper.global_position, finale.present_spot()), facing, _clip(), bag.hung, _song_text()])
	# Their eyes on the candles (he's far off, out of the firelight).
	_stand(Vector3(Campsite.FIRE.x, 0.0, Campsite.FIRE.y + 11.0), camper.global_position)
	await _wait(3)
	var reach_ok := true
	# The brief's share (CHANGE-BRIEF.md, 7 Dec 2026: "0.3 of their sight"), not the constant, so a wrong one fails it.
	var want: float = CampPerson.SIGHT * 0.3 * (CampPerson.FIRELIT_SIGHT
		if camp.in_firelight(player.global_position) else 1.0)
	for person: CampPerson in camp.people:
		if absf(person.eyes.reach - want) > 0.01:
			reach_ok = false
	_check("singing, their eyes on the candles, they see only %.2f m (0.3 of their sight), him too" % want,
		reach_ok, ", ".join(camp.people.map(func(p: CampPerson) -> String: return "%.2f" % p.eyes.reach)))
	finale.set("_song_t", CampFinale.SONG_TIME - 0.5)
	var missed := await _until(func() -> bool: return finale.phase == CampFinale.Phase.OUT, _secs(1.5))
	var missed_at := _tick
	var put_out := _unlit()
	var home := await _until(func() -> bool: return _others().all(func(p: CampPerson) -> bool:
		return p.state != S.GATHER), _secs(2.0))
	var taken_back := await _until(func() -> bool: return _cake_on_picnic() and camper.state in [S.RETURN, S.WORK],
		_secs(30.0))
	_check("at the song's end: the candles out, everyone back to their routines, the cake back on the picnic table, "
		+ "and the task still not done", missed and put_out and home and taken_back
		and not _task(CampFinale.BAG_TASK.id).done and level.tasks.key_task().get("id", "") == CampFinale.BAG_TASK.id,
		"missed %s, out %s, home %s, back on the table %s, done %s (%s)" % [missed, put_out, home, taken_back,
			_task(CampFinale.BAG_TASK.id).done, _song_text()])

	# After a miss the party comes round again on its own, AGAIN_AFTER later, not before (since 14 Dec 2026).
	var round_again := await _until(func() -> bool: return finale.phase == CampFinale.Phase.LIGHTING,
		_secs(CampFinale.AGAIN_AFTER + 10.0) - (_tick - missed_at))
	var again_s := float(_tick - missed_at) / Engine.physics_ticks_per_second
	_check("after a miss the party comes round again on its own, %.2f s later " % again_s
		+ "(AGAIN_AFTER %.0f s), not before" % CampFinale.AGAIN_AFTER, round_again
		and again_s >= CampFinale.AGAIN_AFTER and again_s < CampFinale.AGAIN_AFTER + 1.0
		and not _task(CampFinale.BAG_TASK.id).done, "came %s, phase %d" % [round_again, finale.phase])

	# Since 15 Dec 2026 (F5): up the bear bag's tree and out along its limb, over her chair, as he lights it and they
	# gather: no E there till they sing to her; then its E.
	await _climb_out()
	var out_on: bool = player.on_limb and finale.phase == CampFinale.Phase.LIGHTING and not finale.singing()
	var early := [0]
	var sing := await _until(func() -> bool:
		if not finale.singing() and bag._limb_spot.usable_by(player):
			early[0] += 1
		return finale.singing(), _secs(CampFinale.GATHER_WAIT + 40.0))
	var e_then: bool = bag._limb_spot.usable_by(player)
	_check("up the bear bag's tree and out along its limb over her chair (%.2f m out), as he lights it and they gather: no "
		% player.limb_along() + "E there; once they sing to her, its E", out_on and early[0] == 0 and sing and e_then,
		"out on it as he lights it %s, E on %d ticks before, singing %s, E then %s" % [out_on, early[0], sing, e_then])

	# (F6) Chewed through as he holds the cake out to her: it lands on her head and bursts, and on that tick its task's
	# ticked and the keys are held. (F7) Startled, he stumbles with the cake: within TURN_AWAY of her chair, turned away
	# from it. What comes on the burst's tick is read then, after the game's tick.
	var presenting := await _until(func() -> bool: return camper.presenting(), _secs(30.0))
	await _wait(_secs(0.5))
	var e_at_her: bool = bag._limb_spot.usable_by(player)
	var bonk := {}
	var on_bonk := func() -> void:
		if bonk.is_empty() and bag.landed_on != null:
			var away := camper.global_position - finale.present_face()
			bonk.merge({"tick": _tick, "on": String(bag.landed_on.get("role")), "done": _task(CampFinale.BAG_TASK.id).done,
				"ticks": _bag_ticks, "locked": player.get("input_locked"), "fallen": camper.state == S.FALLEN,
				"song": level._music.playing, "chase_music": level.chase_music_on(), "on_limb": player.on_limb,
				"clip": _clip(), "phase": finale.phase, "from_chair": _flat(camper.global_position, finale.present_face()),
				"turned": rad_to_deg(Vector2(camper.global_basis.z.x, camper.global_basis.z.z).angle_to(Vector2(away.x, away.z)))})
	ticked.connect(on_bonk)
	# The chase's music: with none in yet (it's the author's to make), a second of silence looping in its place, so the
	# switch to it is still measured.
	if level.chase_stream == null:
		var hush := AudioStreamWAV.new()
		hush.format = AudioStreamWAV.FORMAT_16_BITS
		hush.mix_rate = 22050
		var silence := PackedByteArray()
		silence.resize(22050 * 2)
		silence.fill(0)
		hush.data = silence
		hush.loop_mode = AudioStreamWAV.LOOP_FORWARD
		hush.loop_end = 22050
		level.chase_stream = hush
		print("(%s isn't in yet: a silent stand-in for the chase's music)" % level.CHASE_MUSIC_PATH)
	# The music, read each tick after the game's: the tick the chase's music starts, whether he's been sent off the limb
	# for the beanie by then (his drop), and the tick Happy Birthday's stopped.
	var music_log := {}
	var on_music := func() -> void:
		var chase_now: AudioStreamPlayer = level.get("_chase_music")
		if not music_log.has("start") and chase_now != null:
			music_log.merge({"start": _tick, "dropping": player.get("fetching") != null, "at": chase_now.get_playback_position(),
				"playing": chase_now.playing, "db": chase_now.volume_db, "bus": chase_now.bus})
		if music_log.has("start") and not music_log.has("song_off") and not level._music.playing:
			music_log["song_off"] = _tick
	ticked.connect(on_music)
	await _hold_e(CampBearBag.CHEW_LIMB + 0.1)
	await _until(func() -> bool: return not bonk.is_empty(), _secs(2.0))
	ticked.disconnect(on_bonk)
	_check("as they sing to her, he holding it out, its E there: chewed through, it lands on her head and bursts, and on "
		+ "that tick its task's ticked (once) and the keys are held", presenting and e_at_her
		and bonk.get("on", "") == "girl" and bonk.get("done", false) and bonk.get("ticks", 0) == 1 and bonk.get("locked", false)
		and bag.opened, "presenting %s, E %s; %s, burst %s" % [presenting, e_at_her, bonk, bag.opened])
	var fell_tick: int = bonk.get("tick", _tick)
	var heading := camper.global_basis.z
	heading = Vector3(heading.x, 0.0, heading.z).normalized()
	# Within TURN_AWAY of her chair: away from it, or the nearest way round from that, STUMBLE_TURN at a time, that's
	# clear (where he and the cake come down is checked next).
	var turned: float = absf(bonk.get("turned", INF))
	var steps_round := turned / rad_to_deg(CampFinale.STUMBLE_TURN)
	_check("on that tick, startled, he stumbles with it (stumble), %.2f m from her chair's middle: away from it, or a "
		% bonk.get("from_chair", INF) + "way round from that (%.0f degrees round)" % turned, bonk.get("fallen", false)
		and bonk.get("clip", "") == "stumble" and bonk.get("phase", -1) == CampFinale.Phase.DOWN
		and bonk.get("from_chair", INF) < CampFinale.TURN_AWAY and absf(steps_round - round(steps_round)) < 0.02, str(bonk))

	# The cake: out of his hands as he lurches, on the ground ahead of him, then on his face.
	await _wait(_secs(CampFinale.STUMBLE_LETS_GO + 0.1) - (_tick - fell_tick))
	var out_of_hands: bool = finale.cake.get_parent() == finale and finale.cake.global_position.y > 0.2
	await _wait(_secs(CampFinale.STUMBLE_CAKE_DOWN + 0.05) - (_tick - fell_tick))
	var ground_at := camper.model.global_transform * CampFinale.CAKE_ON_GROUND
	var cake_lands: Vector3 = finale.cake.global_position
	var men_then: Array = _others().filter(func(p: CampPerson) -> bool: return p.role != "girl").map(
		func(p: CampPerson) -> Vector3: return p.global_position)
	var on_ground: bool = finale.cake.get_parent() == finale and finale.cake.global_position.y < 0.02 \
		and _flat(finale.cake.global_position, ground_at) < 0.05 and finale.cake.global_basis.y.normalized().y > 0.95
	await _wait(_secs(CampFinale.STUMBLE_FACE + 0.05) - (_tick - fell_tick))
	var face_at: Vector3 = camper.head_at()
	var men_now: Array = _others().filter(func(p: CampPerson) -> bool: return p.role != "girl").map(
		func(p: CampPerson) -> Vector3: return p.global_position)
	var worn: MeshInstance3D = finale.get("_worn")
	var beanie: RigidBody3D = finale.beanie
	_check("the cake flies out of his hands as he lurches, lands on the ground ahead of him, and he goes face first into "
		+ "it: on his face (his head bone), its candles out", out_of_hands and on_ground
		and finale.cake.get_parent() is BoneAttachment3D and (finale.cake.get_parent() as BoneAttachment3D).bone_name == "testa"
		and _unlit(), "out of his hands %s, on the ground %s, now under %s, unlit %s" % [out_of_hands, on_ground,
			finale.cake.get_parent().name, _unlit()])
	# (F7) Clear of her chair (more than 1 m from its middle), of the men (more than 0.5 m from each one's middle: a
	# camper's 0.28 m round, and a little) and, since it faces the fire, of the fire pit (more than its 0.62 m and 0.3 m
	# from its middle).
	var chair_mid := finale.present_face()
	var fire_at := Vector3(Campsite.FIRE.x, 0.0, Campsite.FIRE.y)
	var cake_chair := _flat(cake_lands, chair_mid)
	var face_chair := _flat(face_at, chair_mid)
	var cake_man := INF
	for at: Vector3 in men_then:
		cake_man = minf(cake_man, _flat(cake_lands, at))
	var face_man := INF
	for at: Vector3 in men_now:
		face_man = minf(face_man, _flat(face_at, at))
	_check("neither the cake nor his face lands in her chair, on a man or in the fire (the cake %.2f m from her chair's "
		% cake_chair + "middle, %.2f m from the nearest man, %.2f m from the fire's; his face %.2f m, %.2f m and %.2f m)" % [
			cake_man, _flat(cake_lands, fire_at), face_chair, face_man, _flat(face_at, fire_at)], cake_chair > 1.0
		and face_chair > 1.0 and cake_man > 0.5 and face_man > 0.5 and _flat(cake_lands, fire_at) > 0.92
		and _flat(face_at, fire_at) > 0.92, "%s %s" % [cake_lands, face_at])
	var flying_ahead: bool = beanie != null and beanie.linear_velocity.dot(heading) > 1.0
	var round_ok := true
	var i := 0
	var round_text := []
	for person: CampPerson in _others():
		if person.role == "girl":
			if person.state != S.GATHER or _flat(person.get("_gather_at"), camp.chair.sit_spot()) > 0.05:
				round_ok = false
			continue
		var place: Array = finale.call("_round_him", i)
		round_text.append("%s state %d to %.2f m off his place" % [person.name, person.state,
			_flat(person.get("_gather_at"), place[0])])
		if person.state != S.GATHER or _flat(person.get("_gather_at"), place[0]) > 0.05:
			round_ok = false
		i += 1
	_check("his beanie flies off on ahead of him, tumbling: hidden on his head, a loose one; the men come round him, the "
		+ "girl stays in her chair", worn != null and not worn.visible and flying_ahead and round_ok,
		"worn shown %s, flying ahead %s; %s" % [worn.visible if worn else "-", flying_ahead, ", ".join(round_text)])

	# The raccoon goes for it on his own, the keys held: a move key held the other way doesn't stop him.
	var sent: bool = player.get("fetching") == beanie and player.get("input_locked")
	var head := camper.model.global_transform * Vector3(0.0, 0.0, 1.29)
	var off_it := Vector3(player.global_position.x - head.x, 0.0, player.global_position.z - head.z).normalized()
	_move(off_it)
	var landed_at := [Vector3.ZERO]
	var grabbed := await _until(func() -> bool:
		if beanie.linear_velocity.length() < 0.2 and landed_at[0] == Vector3.ZERO:
			landed_at[0] = beanie.global_position
		return player.get("held") == beanie, _secs(Player.FETCH_GIVE_UP + 2.0))
	var grab_at := _tick
	_move(Vector3.ZERO)
	await _wait(2)
	var took_s := float(grab_at - fell_tick) / Engine.physics_ticks_per_second - CampFinale.STUMBLE_FACE
	var lay: Vector3 = landed_at[0] if landed_at[0] != Vector3.ZERO else beanie.global_position
	var on_ahead := (_v2(lay) - _v2(head)).dot(_v2(heading))
	_check("the raccoon goes for it on his own, the keys held (a move key held the other way), and takes it %.1f s "
		% took_s + "later; it had landed %.1f m on ahead of his head" % on_ahead, sent and grabbed
		and took_s < Player.FETCH_GIVE_UP - 0.5 and on_ahead > 1.0 and on_ahead < 3.5, "sent %s, took it %s" % [sent, grabbed])
	ticked.disconnect(on_music)
	var chase_player: AudioStreamPlayer = level.get("_chase_music")
	var start_s := float(music_log.get("start", -1) - fell_tick) / Engine.physics_ticks_per_second
	var off_s := float(music_log.get("song_off", -1) - music_log.get("start", 0)) / Engine.physics_ticks_per_second
	_check("as it lands on her head, Happy Birthday plays on, he still on the limb; as he drops off it for the beanie "
		+ "(%.2f s after), it stops (%.2f s on) and the chase's own music starts from its first beat, everywhere alike, "
		% [start_s, off_s] + "on the music's bus", bonk.get("song", false) and not bonk.get("chase_music", true)
		and bonk.get("on_limb", false) and music_log.get("dropping", false)
		and absf(start_s - CampFinale.STUMBLE_FACE) < 0.05 and off_s >= 0.0 and off_s <= level.SONG_OUT + 0.05
		and music_log.get("playing", false) and music_log.get("at", INF) < 0.1 and music_log.get("bus", "") == "Music"
		and is_equal_approx(music_log.get("db", 0.0), level.CHASE_MUSIC_DB) and chase_player.stream == level.chase_stream
		and chase_player.playing, "at the burst %s; %s; its file %s" % [{"song": bonk.get("song"), "chase music":
		bonk.get("chase_music"), "on the limb": bonk.get("on_limb")}, music_log, level.chase_stream.resource_path
		if level.chase_stream else "none"])
	var card: Label = finale.get("_card")
	_check("with it on his head the chase starts at once: the keys his, \"RUN!\", nothing more on the TO DO list, and the "
		+ "moth leads the way", player.get("held") == beanie and finale.phase == CampFinale.Phase.CHASE
		and not player.get("input_locked") and card.visible and card.text == "RUN!" and _task("getaway").is_empty()
		and level.tasks.key_task().is_empty() and level.moths.call("guiding"),
		"held %s, phase %d, locked %s, card %s \"%s\", key task %s, moth %s" % [player.get("held") == beanie,
			finale.phase, player.get("input_locked"), card.visible, card.text, level.tasks.key_task().get("id", "(none)"),
			level.moths.call("guiding")])
	await _wait(_secs(0.3) - (_tick - grab_at))
	var girl: CampPerson = null
	var men_stamp := true
	for person: CampPerson in _others():
		if person.role == "girl":
			girl = person
		elif person.state != S.PURSUE or (person.anim and person.anim.current_animation != "shoo"):
			men_stamp = false
	_check("the camper gets up at once (stumble_up), bare-headed; the other men stamp at him first; the girl takes "
		+ "fright", camper.state == S.RISE and _clip() == "stumble_up" and worn and not worn.visible and men_stamp
		and girl != null and girl.state in [S.STARTLED, S.FLEE, S.COWER], "camper %d %s, men stamping %s, girl %d"
		% [camper.state, _clip(), men_stamp, girl.state if girl else -1])
	await _wait(_secs(CampFinale.CAKE_OFF_AFTER + 0.2) - (_tick - grab_at))
	_check("pushing himself up, the cake drops off his face to the ground under it, the right way up",
		finale.cake.get_parent() == finale and finale.cake.global_position.y < 0.05
		and finale.cake.global_basis.y.normalized().y > 0.95, "cake under %s, %.2f m up" % [finale.cake.get_parent().name,
			finale.cake.global_position.y])
	# Off he goes, ahead of them.
	_stand(Vector3(58.0, 0.0, -2.0), Vector3(CampFinale.EXIT.x, 0, CampFinale.EXIT.y))
	await _wait(_secs(CampFinale.MEN_STAMP.y + 0.4) - (_tick - grab_at))
	var men_run := true
	for person: CampPerson in _others():
		if person.role != "girl" and (person.state != S.PURSUE or person.get_real_velocity().length() < 1.0):
			men_run = false
	_check("their stamp over, the other men run after him", men_run and player.get("held") == beanie,
		"men running %s, held %s, its middle %.2f m over his feet" % [men_run, player.get("held") == beanie,
			beanie.global_position.y - player.global_position.y])
	var up := await _until(func() -> bool: return camper.state == S.PURSUE and camper.anim.current_animation == "run",
		_secs(camper.anim_length("stumble_up") + 1.5))
	_check("once he's up, the camper goes after him too", up, "state %d, clip %s" % [camper.state,
		camper.anim.current_animation])

	# The chase: out of the camp, and on.
	var outside := Vector3(62.0, 0.0, -8.0)
	_stand(outside, Vector3(CampFinale.EXIT.x, 0, CampFinale.EXIT.y))
	var gap_before := _flat(camper.global_position, outside)
	await _wait(_secs(3.0))
	var gap_after := _flat(camper.global_position, player.global_position)
	_check("they chase him out of the camp and on, not giving up", camper.state == S.PURSUE
		and not camp.in_camp(player.global_position, 3.0) and gap_after < gap_before - 4.0,
		"camper %d, %.1f m off, then %.1f" % [camper.state, gap_before, gap_after])
	var ahead := camper.global_position + camper.global_basis.z * 0.6
	_stand(ahead, camper.global_position)
	# Since 16 Dec 2026 (CHANGE-BRIEF.md's revision "caught, he keeps the beanie, and never leaps through a wall"; the
	# author: "dont let the benie drop"): caught, he keeps it on his head, and leaps away. Till then he dropped it.
	var kept_on := [true]
	var leapt := await _until(func() -> bool:
		if player.get("held") != beanie:
			kept_on[0] = false
		return bool(player.call("is_hopping")), _secs(1.5))
	await _until(func() -> bool:
		if player.get("held") != beanie:
			kept_on[0] = false
		return not player.call("is_hopping"), _secs(1.5))
	var on_head: float = beanie.global_position.y - player.global_position.y
	_check("caught, he keeps the beanie on his head (its middle %.2f m over his feet), and leaps away" % on_head,
		leapt and kept_on[0] and player.get("held") == beanie and on_head > 0.45, "leapt %s, kept %s, held %s"
		% [leapt, kept_on[0], player.get("held") == beanie])
	# Got back: away from the chasers, short of the gully's bend, once he's down from his leap; the beanie still on his
	# head (till 16 Dec 2026 put down and taken again), and on down the run. Since 16 Dec 2026 (CHANGE-BRIEF.md's revision "the men climb the stone, and he rolls
	# down to the road", D3 to D5 and D8): past the gully's bend (since CHANGE-BRIEF.md's revision "the roll starts at
	# the gully's bend"; till then the slope's top) he rolls on his own to the road's edge, and the men come to the lip,
	# angry there. (From 14 Dec 2026 he went on over the lip's edge and down the bank himself, and on along the verge;
	# from 30 Nov 2026 through the lane's gate, which the camper slammed.)
	var lane = level.get("forest").lane
	var top_s: float = lane.bend_s
	var short: Array = _run_point(lane, top_s - 3.0)
	var here := Vector3((short[0] as Vector2).x, 0.0, (short[0] as Vector2).y)
	var go3 := Vector3((short[1] as Vector2).x, 0.0, (short[1] as Vector2).y)
	_stand(here, here + go3)
	await _until(func() -> bool: return not player.call("is_hopping"), _secs(3.0))
	_stand(here, here + go3)
	await _wait(_secs(0.3))
	if player.get("held") != beanie:
		var lies := here + go3 * 0.35
		beanie.global_transform = Transform3D(Basis(), Vector3(lies.x, ChaseLane.height(_v2(lies)) + 0.1, lies.z))
		beanie.linear_velocity = Vector3.ZERO
		beanie.angular_velocity = Vector3.ZERO
		await _wait(10)
		await _tap(KEY_E)
	var regrabbed: bool = player.get("held") == beanie
	Input.action_press("run")
	_move(go3)
	var roll_s := [INF]
	var keys_then := [false]
	var rolls := await _until(func() -> bool:
		if player.get("rolling"):
			roll_s[0] = lane.along_of(Vector2(player.global_position.x, player.global_position.z))
			keys_then[0] = bool(player.get("keys_held")) and bool(player.get("input_locked"))
			return true
		return false, _secs(4.0))
	_move(Vector3.ZERO)
	Input.action_release("run")
	_check("with it still on his head, running on down the run, past the gully's bend he loses his footing and rolls on "
		+ "his own, the keys held from that tick (rolling from %.2f m along the run; the bend at %.2f m)"
		% [roll_s[0], top_s], regrabbed and rolls and roll_s[0] >= top_s and roll_s[0] < top_s + 0.25
		and keys_then[0], "regrabbed %s, rolling %s, keys held then %s"
		% [regrabbed, rolls, keys_then[0]])
	# Rolling: over the lip, down the bank, and to rest on the road's near edge (D4, D5).
	var verge_y := -ChaseLane.FALL - ChaseLane.BANK
	var model: Node = player.get("model")
	var kept := [true]
	var curled := [true]
	var nearest := [INF]
	var rolled_for := [0]
	var at_rest := await _until(func() -> bool:
		if player.get("held") != beanie:
			kept[0] = false
		if player.get("rolling") and not player.get("_uncurling") and not model.get("curled"):
			curled[0] = false
		for person: CampPerson in camp.people:
			if person.role != "girl":
				nearest[0] = minf(nearest[0], _flat(person.global_position, player.global_position))
		rolled_for[0] += 1
		return bool(player.get("rolled")), _secs(12.0))
	var rest := player.global_position
	var onto: float = float(lane.past_foot(_v2(rest))) - ChaseLane.VERGE
	_check("curled up, he rolls down the run, over the lip and down the bank, and comes to rest on the road's near edge "
		+ "(%.2f m onto it, %.1f s on), uncurled, the beanie on his head, the keys held, never caught (the nearest man "
		% [onto, rolled_for[0] / float(Engine.physics_ticks_per_second)] + "%.1f m off)" % nearest[0], at_rest
		and onto >= 0.0 and onto <= ChaseLane.REST_IN and rest.y < verge_y + 0.1 and kept[0] and curled[0]
		and not model.get("curled") and player.get("held") == beanie and player.get("keys_held")
		and player.get("input_locked"), "at rest %s at %s, kept it %s, curled while rolling %s, curled now %s, keys %s"
		% [at_rest, rest, kept[0], curled[0], model.get("curled"), player.get("keys_held")])
	# Since 16 Dec 2026 (its step 3, D6 to D8; the author's choice "Once he's dizzy"): as he comes to rest the car's put
	# on the road, out of sight to the north in its near lane, facing south; CampFinale.DIZZY after he came to rest its
	# front passes him, its near side CampFinale.CAR_MISS in front of him, on toward the camera, never nearer him than
	# 0.5 m, its headlights on. The men set off for the lip (chase_lane.gd `lip_spot`: the camper the gully's mouth, the
	# others either side of him, in the camp's order) and none comes down; CampFinale.CAR_PAST after the car's front
	# passed him the chase is over, the men still on their way. (From the roll's step 2 that day the end waited for each
	# to be angry at his place there.)
	var men: Array = []
	var places := {}
	var beside := 1
	for person: CampPerson in camp.people:
		if person.role == "girl":
			continue
		men.append(person)
		places[person] = lane.lip_spot(0 if person == camper else beside)
		if person != camper:
			beside += 1
	var came_down := [false]
	var rested_for := [0]
	var car_from := [INF]
	var car_lane := [true]
	var car_near := [INF]
	var passed_at := [-1.0]
	var car_lit := [false]
	var over := await _until(func() -> bool:
		for person: CampPerson in men:
			if lane.past_lip(_v2(person.global_position)) or person.global_position.y < -ChaseLane.FALL - 0.3:
				came_down[0] = true
		var road_car: Node3D = finale.get("car")
		if is_instance_valid(road_car):
			var c := road_car.global_position
			if car_from[0] == INF:
				car_from[0] = rest.z - (road_car.call("front") as Vector3).z
			if c.x < ChaseLane.road_x() or c.x > ChaseLane.road_x() + ChaseLane.ROAD * 0.5 or road_car.global_basis.z.z < 0.99:
				car_lane[0] = false
			car_near[0] = minf(car_near[0], float(road_car.call("reach_to", player.global_position)))
			if passed_at[0] < 0.0 and (road_car.call("front") as Vector3).z >= player.global_position.z:
				passed_at[0] = rested_for[0] / float(Engine.physics_ticks_per_second)
			for beam: Node in road_car.get_children():
				if beam is SpotLight3D and (beam as SpotLight3D).light_energy > 0.0:
					car_lit[0] = true
		if finale.phase == CampFinale.Phase.DONE:
			return true
		rested_for[0] += 1
		return false, _secs(CampFinale.DIZZY + CampFinale.CAR_PAST + 3.0))
	var waited: float = rested_for[0] / float(Engine.physics_ticks_per_second)
	var tick := 1.5 / Engine.physics_ticks_per_second
	_check("%.1f s after he came to rest, the car comes down the road's near lane from out of sight to the north "
		% CampFinale.DIZZY + "(put %.1f m off), its front passing him %.2f s after he came to rest, its near side "
		% [car_from[0], passed_at[0]] + "%.2f m in front of him at the nearest, its headlights on" % car_near[0],
		car_from[0] > 12.0 and car_lane[0] and absf(passed_at[0] - CampFinale.DIZZY) <= tick
		and absf(car_near[0] - CampFinale.CAR_MISS) < 0.05 and car_near[0] >= 0.5 and car_lit[0],
		"put %.1f m off, in its lane %s, passed at %.3f s, nearest %.2f m, lit %s"
		% [car_from[0], car_lane[0], passed_at[0], car_near[0], car_lit[0]])
	var to_lip: Array = finale.get("_to_lip")
	var to_lip_all := true
	var off_text: Array = []
	for person: CampPerson in men:
		if not person in to_lip or not person.state in [S.GATE, S.ANGRY]:
			to_lip_all = false
		off_text.append("%s %s %.1f m" % [person.name, S.keys()[person.state], _flat(person.global_position,
			places[person])])
	var stood_down := true
	for person: CampPerson in camp.people:
		if person.state == S.PURSUE:
			stood_down = false
	_check("the men head for the lip, and none comes down; %.1f s after the car's front passed him the chase is over "
		% CampFinale.CAR_PAST + "(%.2f s after he came to rest), the men still on their way: the keys held, them stood "
		% waited + "down (%s)" % ", ".join(off_text), over and to_lip_all and not came_down[0]
		and absf(waited - CampFinale.DIZZY - CampFinale.CAR_PAST) <= tick and player.get("held") == beanie
		and player.get("input_locked") and stood_down, "phase %d, sent %d, heading %s, came down %s, stood down %s"
		% [finale.phase, to_lip.size(), to_lip_all, came_down[0], stood_down])
	await _wait(_secs(CampFinale.FADE_TIME + 0.3))
	card = finale.get("_card")
	var card_next: Label = finale.get("_card_next")
	var fade: ColorRect = finale.get("_fade")
	var chase_at := [chase_player.playing, chase_player.volume_db] if chase_player else [false, INF]
	_check("the chase's music plays on to the end, easing out under the fade and the card (%.1f dB, from %.1f dB)"
		% [chase_at[1], level.CHASE_MUSIC_DB], chase_at[0] and chase_at[1] < level.CHASE_MUSIC_DB - 1.0, str(chase_at))
	_check("then the screen fades to \"%s\", and under it \"%s\"" % [CampFinale.END_CARD, CampFinale.NEXT_CARD],
		card.visible and card.text == CampFinale.END_CARD and card_next.visible and card_next.text == CampFinale.NEXT_CARD
		and fade.color.a > 0.99, "card %s \"%s\", next %s \"%s\", fade %.2f" % [card.visible, card.text,
		card_next.visible, card_next.text, fade.color.a])

	print("RESULT: %s (%d checks, %d failed)" % ["FAILED" if _failed > 0 else "all checks passed", _checks, _failed])
	quit(1 if _failed > 0 else 0)

extends SceneTree
## The game's ending, home at his tree (CHANGE-BRIEF.md, revised 20 Dec 2026: "the city's finale, the catcher's arrival,
## the marshmallow trap, and home to his tree", step 4; STORYBOARD.md panel 14), through the real game from F1's "Home:
## at his tree" (home_ending.gd, main.gd `_ready_home`). It checks:
##   - the scene: Level 1's forest and his home pine, no camp and no city, his one tree the home pine; the beanie on his
##     head; him in the carrier, shut and solid; the van parked by his tree, its engine idling, its headlights on, its
##     light bar dark, drawn only; the camper in his uniform and cap, his beanie hidden; the crickets and the lullaby;
##     no TO DO list; the camera pulled back and held on his tree; the keys held;
##   - the fade in from black over FADE_IN;
##   - his kneel from KNEEL_AT, the carrier's door taken at DOOR_FRAME and lifted open over DOOR_LIFT, not solid then;
##   - out of the carrier at OUT_FRAME: curled up and tumbling, the beanie knocked askew, landed OUT_TO out of its door,
##     on his feet, facing out;
##   - landed, his `straighten`, the beanie turned back straight from STRAIGHT_AT, still on his head; the move keys move
##     him nowhere;
##   - the camper's phone in his right hand, the beanie photo on it, out from PHONE_FROM to PHONE_TILL of his kneel;
##   - (since 20 Dec 2026, "the beanie given back at his tree") straightened, he comes to the camper, up from his kneel,
##     and gives the beanie back: his `give`, the beanie lifted off between his paws at LIFT_AT, in the camper's right
##     hand at TAKE_AT_T (his `take_wave`), and on the camper's head at ON_HEAD_T in place of his cap, the raccoon's gone;
##     the camper waving as he goes up his tree;
##   - off round them to his tree, never into the camper or the carrier, up the trunk and into his hollow, asleep there;
##     the move keys don't wake him;
##   - the camper bends for the carrier, carries it to the van (`carry`), in it with it, the door's sound; DOOR_AFTER later the van away, nose
##     first, its engine fading, gone by DRIVE_OFF;
##   - the camera held on his tree till the van's gone, then let go of it, easing in on him asleep;
##   - SETTLE and HOLD after, the fade to black, BLACK later the title, Level 1 under it, the save as it was.
## Run it from the project folder:
##   bash scripts/run-test.sh test_home.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 20 Dec 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const HomeEnding := preload("res://scripts/home_ending.gd")
const DogVan := preload("res://scripts/dog_van.gd")
const VanTrap := preload("res://scripts/van_trap.gd")
const WornBeanie := preload("res://scripts/worn_beanie.gd")
const Forest := preload("res://scripts/forest.gd")
const GameSave := preload("res://scripts/game_save.gd")
const CatcherWear := preload("res://scripts/catcher_wear.gd")
const Main := preload("res://scripts/main.gd")
const Player := preload("res://scripts/player.gd")

const MOVES := ["move_left", "move_right", "move_forward", "move_back"]
## The camper's right hand on his rig (its _L side, as officer.gd RIGHT_HAND has it), where his phone is.
const CAMPER_RIGHT := "mano_L"

var level: Node
var player: Player
var home: HomeEnding
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("The ending, home at his tree: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _secs(s: float) -> int:
	return int(round(s * Engine.physics_ticks_per_second))


func _event_tick(events: Array, what: String) -> int:
	for e: Array in events:
		if e[1] == what:
			return e[0]
	return -1


func _key(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	ev.strength = 1.0 if down else 0.0
	Input.parse_input_event(ev)


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _run() -> void:
	var save_before := GameSave.level()
	DevMenu._next = "home"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await physics_frame
	player = level.get("player")
	home = level.get("home")
	var beanie: Node3D = player.model.mouth.get_node_or_null("WornBeanie") if player else null
	var van: DogVan = home.van if home else null
	var carrier: VanTrap = home.carrier if home else null

	# --- The scene ---
	var forest: Node = level.get("forest")
	var trees: Array = player.trees
	_check("F1's \"Home: at his tree\": the ending's scene, Level 1's forest and his home pine, no camp and no city, his one"
		+ " tree the home pine", home != null and forest != null and level.get("campsite") == null
		and level.get("city") == null and trees.size() == 1 and (trees[0] as Dictionary).has("rest_spot"),
		"home %s, forest %s, camp %s, city %s, trees %d" % [home, forest, level.get("campsite"), level.get("city"),
		trees.size()])
	var in_spot := carrier.in_spot()
	_check("him in the carrier, shut and solid, the beanie on his head, the keys held, kept asleep once he naps",
		carrier.stage == VanTrap.Stage.HOME and carrier.bodies.collision_layer == 1
		and carrier.door_body.collision_layer == 1 and absf(carrier.door.rotation.z) < 0.001
		and _flat(player.global_position, in_spot) < 0.05 and beanie != null and beanie.visible
		and player.keys_held and player.keep_asleep,
		"stage %d, %.3f m from in it, beanie %s, keys %s" % [carrier.stage, _flat(player.global_position, in_spot),
		beanie, player.keys_held])
	var beams := van.van.find_children("*", "SpotLight3D", true, false)
	var lit := not beams.is_empty() and beams.all(func(b: Node) -> bool: return (b as Node3D).is_visible_in_tree())
	_check("the van parked by his tree, its engine idling, its headlights on, its light bar dark, drawn only",
		van.phase == DogVan.Phase.HOME and van.van.visible and _flat(van.van.global_position, HomeEnding.VAN_AT) < 0.01
		and van._engine != null and van._engine.playing and is_equal_approx(van._engine.volume_db, DogVan.IDLE_DB)
		and lit and not van._glow.visible and van._bar.all(func(l: Node3D) -> bool: return not l.visible)
		and van.under.collision_layer == 0 and van.wheels.collision_layer == 0,
		"phase %d, engine %s %.1f dB, headlights %s" % [van.phase, van._engine.playing if van._engine else false,
		van._engine.volume_db if van._engine else 0.0, lit])
	var camper := home.camper
	var cap: Node = null
	var beanie_shown := false
	var dressed := false
	for mi: MeshInstance3D in camper.find_children("*", "MeshInstance3D", true, false):
		if String(mi.name) == "Cap":
			cap = mi
		if "Beanie" in String(mi.name) and mi.visible:
			beanie_shown = true
		for s in mi.get_surface_override_material_count():
			var m := mi.get_surface_override_material(s) as BaseMaterial3D
			if m and m.albedo_texture == CatcherWear.CLOTHES:
				dressed = true
	_check("the camper at the carrier's side, facing the camera, in his uniform and cap, his own beanie hidden",
		_flat(camper.position, HomeEnding.CARRIER_AT + HomeEnding.KNEEL_OFF) < 0.01 and dressed and cap != null
		and not beanie_shown, "dressed %s, cap %s, beanie shown %s" % [dressed, cap, beanie_shown])
	var music: AudioStreamPlayer = level.get("_sleep_music")
	_check("the crickets and the lullaby from the start, no TO DO list",
		home._crickets != null and home._crickets.playing and music != null and music.playing
		and level.get("_plan") == null, "crickets %s, lullaby %s, plan %s" % [home._crickets.playing if home._crickets
		else false, music.playing if music else false, level.get("_plan")])
	_check("the camera pulled back HOME_PULL and held on his tree, the van and the camper",
		is_equal_approx(level.get("camera_pull"), Main.HOME_PULL) and level.get("camera_focus") == HomeEnding.CAMERA_AT,
		"pull %.2f, focus %s" % [level.get("camera_pull"), level.get("camera_focus")])

	# --- Every tick, to the end ---
	var fade: ColorRect = home._fade
	var fade_in_tick := -1
	var opening_tick := -1
	var door_open_tick := -1
	var door_solid_once_opening := false
	var out_tick := -1
	var curled_out := false
	var askew := 0.0
	var landed_at := Vector3.ZERO
	var landed_facing := 0.0
	var straighten_seen := false
	var straight_on_head := false
	var give_seen := false
	var lifted_ok := -1
	var in_hand_ok := -1
	var take_seen := false
	var waving_as_he_goes := false
	var carried := false
	var carried_off := 0.0
	var straight_tick := -1
	var keys_pressed_at := Vector3.ZERO
	var moved_by_keys := 0.0
	var phone_frames := Vector2(-1.0, -1.0)
	var phone_hand := ""
	var phone_photo := false
	var nearest_camper := INF
	var nearest_carrier := INF
	var climbed := false
	var rest_tick := -1
	var asleep_tick := -1
	var woke := false
	var walk_seen := false
	var in_van_tick := -1
	var door_played := false
	var away_tick := -1
	var gone_tick := -1
	var van_from := Vector3.ZERO
	var nose_first := true
	var engine_loud := -100.0
	var engine_end := 0.0
	var focus_held := true
	var release_tick := -1
	var view_in_tick := -1
	var fade_tick := -1
	var black := false
	# What the scene is like as it fades (it's gone after), and its log.
	var ev: Array = []
	var snap := {}
	var t := 0
	var last_tick := _secs(40.0)
	while t < last_tick and is_instance_valid(home):
		await physics_frame
		t += 1
		if not is_instance_valid(home) or not home.is_inside_tree():
			break
		var tick := home.tick
		var p := player.global_position
		ev = home.events.duplicate()
		if fade_in_tick < 0 and fade.color.a <= 0.001:
			fade_in_tick = tick
		if opening_tick < 0 and carrier.stage in [VanTrap.Stage.OPENING, VanTrap.Stage.OPENED]:
			opening_tick = tick
		if door_open_tick < 0 and carrier.stage == VanTrap.Stage.OPENED:
			door_open_tick = tick
		if carrier.stage in [VanTrap.Stage.OPENING, VanTrap.Stage.OPENED] and carrier.door_body.collision_layer != 0:
			door_solid_once_opening = true
		if out_tick < 0 and _event_tick(home.events, "out of the carrier") >= 0:
			out_tick = tick
		if out_tick >= 0 and home._landed_at < 0.0:
			if player.model.curled:
				curled_out = true
			if is_instance_valid(beanie):
				askew = maxf(askew, absf(beanie.rotation.z))
		if home._landed_at >= 0.0 and landed_at == Vector3.ZERO:
			landed_at = p
			landed_facing = player.rotation.y
			# The move keys, while he sits up straightening the beanie: they move him nowhere.
			keys_pressed_at = p
			_key("move_left", true)
		if player.gesture == "straighten" and player.model.get("_anim").assigned_animation == "straighten":
			straighten_seen = true
			moved_by_keys = maxf(moved_by_keys, _flat(p, keys_pressed_at))
		if straight_tick < 0 and straighten_seen and is_instance_valid(beanie) \
				and absf(beanie.rotation.z - WornBeanie.TURN.z) < 0.01 and _event_tick(home.events, "the beanie straight") >= 0:
			straight_tick = tick
			straight_on_head = beanie.get_parent() == player.model.mouth
		# The beanie given back.
		if player.gesture == "give" and player.model.get("_anim").assigned_animation == "give":
			give_seen = true
		if lifted_ok < 0 and _event_tick(home.events, "the beanie lifted") >= 0 and is_instance_valid(beanie):
			lifted_ok = 1 if beanie.top_level else 0
		if in_hand_ok < 0 and _event_tick(home.events, "the beanie in his hand") >= 0 and is_instance_valid(beanie):
			in_hand_ok = 1 if beanie.get_parent() == home._hand else 0
		if home._taking and home.anim.assigned_animation == "take_wave":
			take_seen = true
		if home._up and home._taking and home.anim.assigned_animation == "take_wave":
			waving_as_he_goes = true
		if home._carrying and carrier.stage == VanTrap.Stage.CARRIED:
			carried = true
			carried_off = maxf(carried_off, _flat(carrier.carrier.global_position, camper.global_position))
		if home._up:
			_key("move_left", false)
		if home.phone and home.phone.visible:
			var f := home.kneel_frame()
			phone_frames = Vector2(f, f) if phone_frames.x < 0.0 else Vector2(phone_frames.x, f)
			var hand := home.phone.get_parent() as BoneAttachment3D
			phone_hand = hand.bone_name if hand else ""
			for screen: MeshInstance3D in home.phone.find_children("Screen", "MeshInstance3D", true, false):
				var m := (screen.mesh as QuadMesh).material as StandardMaterial3D
				if m and m.albedo_texture and m.albedo_texture.resource_path == HomeEnding.PHOTO:
					phone_photo = true
		if home._up and not player.climbing and not player.resting:
			nearest_camper = minf(nearest_camper, _flat(p, camper.global_position))
			nearest_carrier = minf(nearest_carrier, _flat(p, HomeEnding.CARRIER_AT))
		if player.climbing:
			climbed = true
		if rest_tick < 0 and player.resting:
			rest_tick = tick
		if asleep_tick < 0 and player.is_napping():
			asleep_tick = tick
			# The move keys, asleep: they don't wake him.
			_key("move_forward", true)
		if asleep_tick >= 0 and tick == asleep_tick + _secs(0.6):
			_key("move_forward", false)
		if asleep_tick >= 0 and not player.resting:
			woke = true
		if home._walking and home.anim.assigned_animation == "carry":
			walk_seen = true
		if in_van_tick < 0 and _event_tick(home.events, "in the van") >= 0:
			in_van_tick = tick
			door_played = home._door != null and home._door.playing
		if away_tick < 0 and van.phase == DogVan.Phase.HOME_OFF:
			away_tick = tick
			van_from = van.van.global_position
		if van.phase == DogVan.Phase.HOME_OFF:
			var moved := van.van.global_position - van_from
			if moved.length() > 0.01 and moved.normalized().dot(van.van.global_basis.z) < 0.99:
				nose_first = false
			if van._engine and van._engine.playing:
				engine_loud = maxf(engine_loud, van._engine.volume_db)
				engine_end = van._engine.volume_db
		if gone_tick < 0 and van.phase == DogVan.Phase.HOME_GONE:
			gone_tick = tick
		if gone_tick < 0 and level.get("camera_focus") != HomeEnding.CAMERA_AT:
			focus_held = false
		if release_tick < 0 and gone_tick >= 0 and level.get("camera_focus") == null:
			release_tick = tick
		if view_in_tick < 0 and float(level.get("_sleep_view")) >= 1.0:
			view_in_tick = tick
		if fade_tick < 0 and _event_tick(home.events, "the fade") >= 0:
			fade_tick = tick
			snap = {"at": p, "keys": player.keys_held, "resting": player.resting, "camper_shown": camper.visible,
				"camper_at": camper.position, "van_shown": van.van.visible, "door": carrier.door.rotation.z,
				"phone_shown": home.phone.visible, "carrier_shown": carrier.carrier.visible,
				"carrier_stage": carrier.stage,
				"raccoons_gone": player.model.mouth.get_node_or_null("WornBeanie") == null}
			for mi: MeshInstance3D in camper.find_children("*", "MeshInstance3D", true, false):
				if "Cap" in String(mi.name):
					snap["cap_shown"] = mi.visible
				if "Beanie" in String(mi.name):
					snap["own_shown"] = mi.visible
		if fade_tick >= 0 and fade.color.a > 0.99:
			black = true
	for action: String in MOVES:
		_key(action, false)
	for i in 10:
		await physics_frame
	var back := current_scene

	_check("the screen fades in from black over FADE_IN", fade_in_tick >= 0
		and absi(fade_in_tick - _secs(HomeEnding.FADE_IN)) <= 2, "clear %d ticks in" % fade_in_tick)
	var kneel_tick := _event_tick(ev, "kneeling")
	_check("he kneels from KNEEL_AT; the door's taken at his kneel's DOOR_FRAME and lifted open over DOOR_LIFT, not solid"
		+ " from then", absi(kneel_tick - _secs(HomeEnding.KNEEL_AT)) <= 1
		and absi(opening_tick - kneel_tick - _secs(HomeEnding.DOOR_FRAME / 25.0)) <= 3
		and absi(door_open_tick - opening_tick - _secs(VanTrap.DOOR_LIFT)) <= 2 and not door_solid_once_opening
		and is_equal_approx(float(snap.get("door", 0.0)), -VanTrap.DOOR_OPEN), "kneeling %d, door taken %d ticks after, open"
		% [kneel_tick, opening_tick - kneel_tick] + " %d after that, solid %s" % [door_open_tick - opening_tick,
		door_solid_once_opening])
	var out_way := Basis(Vector3.UP, HomeEnding.CARRIER_TURN) * Vector3.LEFT
	var out_to := HomeEnding.CARRIER_AT + out_way * (VanTrap.CARRIER.x * 0.5 + HomeEnding.OUT_TO)
	var facing_out := absf(angle_difference(landed_facing, atan2(-out_way.x, -out_way.z))) < 0.15
	var landed_tick := _event_tick(ev, "landed")
	_check("out of the carrier at his kneel's OUT_FRAME: curled up and tumbling, the beanie knocked askew, landed OUT_TO out"
		+ " of its door, facing out, within OUT_TIME", absi(out_tick - kneel_tick - _secs(HomeEnding.OUT_FRAME / 25.0)) <= 3
		and curled_out and askew > HomeEnding.ASKEW * 0.9 and _flat(landed_at, out_to) < 0.1 and facing_out
		and absi(landed_tick - out_tick - _secs(HomeEnding.OUT_TIME)) <= 2, "out %d ticks into his kneel, curled %s,"
		% [out_tick - kneel_tick, curled_out] + " askew %.2f rad, landed %.3f m off, facing out %s, %d ticks" % [askew,
		_flat(landed_at, out_to), facing_out, landed_tick - out_tick])
	_check("landed, he sits up in his straighten and the beanie's turned back straight from STRAIGHT_AT, on his head; the"
		+ " move keys move him nowhere", straighten_seen and straight_tick >= 0
		and absi(_event_tick(ev, "the beanie straight") - landed_tick - _secs(HomeEnding.STRAIGHT_AT)) <= 1
		and straight_tick - landed_tick <= _secs(HomeEnding.STRAIGHT_AT + HomeEnding.STRAIGHT_TIME) + 2
		and straight_on_head and moved_by_keys < 0.02,
		"straighten %s, straight %d ticks after landing, moved %.3f m" % [straighten_seen, straight_tick - landed_tick,
		moved_by_keys])
	_check("the camper's phone in his right hand, the beanie photo on it, out from PHONE_FROM to PHONE_TILL of his kneel",
		phone_hand == CAMPER_RIGHT and phone_photo and absf(phone_frames.x - HomeEnding.PHONE_FROM) <= 2.0
		and absf(phone_frames.y - HomeEnding.PHONE_TILL) <= 2.0 and not bool(snap.get("phone_shown", true)),
		"hand %s, photo %s, frames %.1f to %.1f" % [phone_hand, phone_photo, phone_frames.x, phone_frames.y])
	# The beanie given back.
	var at_tick := _event_tick(ev, "at the camper")
	var give_tick := _event_tick(ev, "giving")
	var lift_tick := _event_tick(ev, "the beanie lifted")
	var hand_tick := _event_tick(ev, "the beanie in his hand")
	var head_tick := _event_tick(ev, "the beanie on his head")
	var cap_shown: bool = snap.get("cap_shown", true)
	var own_shown: bool = snap.get("own_shown", false)
	var raccoons_gone: bool = snap.get("raccoons_gone", false)
	_check("straightened, he comes to the camper, up from his kneel, and gives the beanie back: his give, the beanie lifted"
		+ " off between his paws at LIFT_AT, in the camper's right hand at TAKE_AT_T (take_wave), on his head at ON_HEAD_T"
		+ " in place of his cap; the camper waving as he goes up", at_tick >= 0 and give_tick >= at_tick and give_seen
		and take_seen and absi(lift_tick - give_tick - _secs(HomeEnding.LIFT_AT)) <= 1 and lifted_ok == 1
		and absi(hand_tick - give_tick - _secs(HomeEnding.TAKE_AT_T)) <= 1 and in_hand_ok == 1
		and absi(head_tick - give_tick - _secs(HomeEnding.ON_HEAD_T)) <= 1 and own_shown and not cap_shown
		and raccoons_gone and waving_as_he_goes, "at %d, giving %d, give %s, take %s, lifted %d ticks in (%d), in hand %d"
		% [at_tick, give_tick, give_seen, take_seen, lift_tick - give_tick, lifted_ok, hand_tick - give_tick]
		+ " (%d), on head %d, his beanie %s, cap %s, the raccoon's gone %s, waving %s" % [in_hand_ok,
		head_tick - give_tick, own_shown, cap_shown, raccoons_gone, waving_as_he_goes])
	var rest_spot: Transform3D = (trees[0] as Dictionary).rest_spot
	var at_end: Vector3 = snap.get("at", Vector3.INF)
	_check("off round them to his tree, never into the camper or the carrier, up the trunk and into his hollow, asleep",
		climbed and rest_tick >= 0 and asleep_tick >= 0 and at_end.distance_to(rest_spot.origin) < 0.1
		and nearest_camper > 0.5 and nearest_carrier > 0.5, "climbed %s, home %d, asleep %d, %.2f m from the hollow,"
		% [climbed, rest_tick, asleep_tick, at_end.distance_to(rest_spot.origin)]
		+ " nearest the camper %.2f m, the carrier %.2f m" % [nearest_camper, nearest_carrier])
	_check("asleep, the move keys don't wake him, the keys held to the end", not woke and bool(snap.get("keys", false))
		and bool(snap.get("resting", false)), "woke %s, keys %s" % [woke, snap.get("keys", false)])
	var up_tick := _event_tick(ev, "up, to the van")
	_check("the take_wave over, he bends for the carrier, carries it to the van in front of him (carry), in it with it,"
		+ " its door's sound", up_tick >= 0
		and absi(up_tick - give_tick - _secs(HomeEnding.TAKE_TIME + HomeEnding.BEND_FOR)) <= 2 and walk_seen and carried
		and carried_off < VanTrap.CARRY_AHEAD + 0.05 and not bool(snap.get("carrier_shown", true))
		and int(snap.get("carrier_stage", -1)) == VanTrap.Stage.IN_VAN
		and in_van_tick >= 0 and not bool(snap.get("camper_shown", true))
		and _flat(snap.get("camper_at", Vector3.INF), HomeEnding.VAN_DOOR) < 0.01
		and door_played, "up %d ticks after giving, carrying %s, %.2f m ahead, in the van %d, door %s" % [up_tick - give_tick,
		walk_seen, carried_off, in_van_tick, door_played])
	_check("DOOR_AFTER later the van away, nose first, its engine fading, gone by DRIVE_OFF",
		absi(away_tick - in_van_tick - _secs(HomeEnding.DOOR_AFTER)) <= 1 and nose_first
		and engine_loud >= DogVan.ENGINE_DB - 0.5 and engine_end <= DogVan.ENGINE_DB - DogVan.ENGINE_FADE + 1.0
		and gone_tick >= 0
		and absi(gone_tick - away_tick - _secs(DogVan.DRIVE_OFF)) <= 1 and not bool(snap.get("van_shown", true)),
		"away %d ticks after, nose first %s, engine %.1f dB to %.1f dB, gone %d ticks after" % [away_tick - in_van_tick,
		nose_first, engine_loud, engine_end, gone_tick - away_tick])
	_check("the camera held on his tree till the van's gone, then let go of, easing in on him asleep within"
		+ " SLEEP_CAMERA_IN", focus_held and release_tick >= 0 and absi(release_tick - gone_tick) <= 1 and view_in_tick >= 0
		and view_in_tick - release_tick <= _secs(Main.SLEEP_CAMERA_IN) + 2, "held %s, let go %d ticks after, in %d after"
		% [focus_held, release_tick - gone_tick, view_in_tick - release_tick])
	_check("SETTLE and HOLD after, the screen fades to black, then the title, Level 1 under it, the save as it was",
		absi(fade_tick - release_tick - _secs(HomeEnding.SETTLE + HomeEnding.HOLD)) <= 1 and black
		and not is_instance_valid(home) and back != null and back != level and back.get("title") != null
		and back.get("home") == null and back.get("city") == null and GameSave.level() == save_before,
		"fade %d ticks after, black %s, back %s, save %d (%d before)" % [fade_tick - release_tick, black, back,
		GameSave.level(), save_before])
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

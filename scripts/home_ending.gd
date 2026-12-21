extends Node3D
## Home at last, the game's ending at his tree (CHANGE-BRIEF.md, revised 20 Dec 2026: "the city's finale, the catcher's
## arrival, the marshmallow trap, and home to his tree", step 4; STORYBOARD.md panel 14; the author's picks "Game camera
## on the tree", "A kneel clip of his own", "Paws to the beanie, a clip" and "Fade in, the van parked").
##
## Caught at the city's open gate and shut in the carrier (van_trap.gd), the scene starts again as the ending
## (main.gd `home_ending`, `_ready_home`): Level 1's forest and his home pine alone, no camp, the night's lullaby and
## the crickets. Out of the player's hands from start to end (E8): the keys are held all through.
##   1. From black over FADE_IN: the van parked by his tree, its engine idling and its headlights on, the carrier set
##      down shut in front of the trunk, him in it, the camper (the catcher, in his uniform) standing at its side.
##   2. He kneels at it (his `kneel`, from KNEEL_AT), takes its door and lifts it open (van_trap.gd `open_door`).
##   3. The raccoon tumbles out of it toward his tree (player.gd `fling`, curled up), the beanie knocked askew on his
##      head (worn_beanie.gd `tilt`); landed, he sits up and tugs it straight (his `straighten`, a `gesture`;
##      worn_beanie.gd `straighten`), and scurries off up the trunk into his hollow (player.gd `run_off`), asleep there.
##   4. Meanwhile the camper holds his phone up, the beanie photo on it, looks at it and holds it out to the raccoon
##      (the poster's photo, assets/textures/beanie_photo.png), puts it away, gets up, walks to the van and gets in;
##      the door shuts, and DOOR_AFTER later it drives off nose first (dog_van.gd `drive_home_off`), its engine fading.
##   Since 20 Dec 2026 (CHANGE-BRIEF.md, "the beanie given back at his tree, and then \"The End?\""; the author: "he
##   gives him his beanie back, and the guy waves him goodbye when he goes up and takes the box as well with him"):
##   straightened, the raccoon comes to the camper (GIVE_SPOT, in front of him, facing him), who's stood up from his kneel;
##   he sits up and lifts the beanie off, holding it up (his `give`), the camper leans down and takes it (his
##   `take_wave`), puts it on in place of his cap (catcher_wear.gd `beanie_back`), and waves him goodbye as he scurries
##   up into his hollow. Then the camper picks the carrier up (`bend`, van_trap.gd `carry_by`), carries it to the van
##   (`carry`), and gets in with it (`stow`).
##   5. The van gone, the camera lets go of the tree (main.gd `camera_focus`) and eases in on him asleep in the hollow
##      (main.gd's sleep view); after SETTLE and HOLD, the camera smoothly pans to the title view, the title music starts,
##      and “The End?” fades in before the scene transitions to the title. The save is left as it was, at Level 2.
##
## One writer each: the camper and his phone, this script (placed and played here, on the physics tick); the van,
## dog_van.gd; the carrier and its door, van_trap.gd; the raccoon, player.gd (sent here, as the tutorial's "Runnn!"
## sends him); the beanie, worn_beanie.gd; the camera, main.gd (its focus set here). It decides nothing in a game: it's
## the ending, played out.

const DogVan := preload("res://scripts/dog_van.gd")
const VanTrap := preload("res://scripts/van_trap.gd")
const CatcherWear := preload("res://scripts/catcher_wear.gd")
const Forest := preload("res://scripts/forest.gd")
const TitleScreen := preload("res://scripts/title_screen.gd")
const TitleMenu := preload("res://scripts/title_menu.gd")

const CAMPER := "res://assets/characters/chubby_boy.glb"
const PHOTO := "res://assets/textures/beanie_photo.png"
const DOOR_SOUND := "res://assets/audio/sfx/car-door.wav"
const CRICKETS := "res://assets/audio/sfx/crickets-loop.wav"

## Where things are, in the forest's coordinates (his tree at Forest.HOME): the carrier's middle south-east of the trunk,
## its door end (its local -x) south, toward the camera; the camper's root from it, kneeling at its west side facing
## south, toward the camera (his kneel has it at his left, its door ahead: animate_chubby.py KNEEL), so his phone shows;
## the van behind them to the east, its nose (+Z) south, and where he gets in, by its cab's west door; the way the
## raccoon goes round them to his tree; the camera's aim while the van's there.
const CARRIER_AT := Vector3(3.0, 0.0, 1.0)
const CARRIER_TURN := PI / 2.0
const KNEEL_OFF := Vector3(-0.62, 0.0, 0.2)
const KNEEL_TURN := 0.0
const VAN_AT := Vector3(6.2, 0.0, -0.5)
const VAN_TURN := 0.0
const VAN_DOOR := Vector3(4.7, 0.0, 2.0)
const RUN_VIA := Vector3(1.2, 0.0, 2.3)
const VIA_NEAR := 0.35
const CAMERA_AT := Vector3(2.8, 0.0, 0.9)
## Since 20 Dec 2026, the beanie given back: where the raccoon stands to give it, ahead of the camper (his take_wave's
## TAKE_AT, 0.39 m ahead, and the raccoon's paws GIVE_PAWS ahead of him as he holds it up); his `give` (anim.py, 48 frames
## at 24 fps) and when in it the beanie's lifted (GIVE_LIFT's start, over its rise); the camper's `take_wave`
## (animate_chubby.py, 100 frames at 25 fps), when in it he takes it and has it on his head, and where in his hand it
## sits; how near GIVE_SPOT the raccoon has to be; then the camper's bend for the carrier.
const GIVE_OFF := 0.39 + 0.225
const GIVE_NEAR := 0.12
const GIVE_TIME := 2.0
const LIFT_AT := 0.44
const LIFT_TIME := 0.36
const TAKE_TIME := 4.0
const TAKE_AT_T := 0.8
const ON_HEAD_T := 1.76
const IN_HAND := Vector3(0.0, 0.1, 0.0)
const IN_HAND_TIME := 0.15
const BEND_FOR := 0.8
const TO_GIVE_MOST := 4.0
## The fade in from black, and when he starts kneeling.
const FADE_IN := 1.2
const KNEEL_AT := 0.4
## His kneel's frames (animate_chubby.py KNEEL_*, at 25 fps): the door taken, the raccoon out just after it's open, his
## phone in his hand from as it comes up to as his hands come off.
const KNEEL_FRAMES := 100.0
const DOOR_FRAME := 30.0
const OUT_FRAME := 41.0
const PHONE_FROM := 47.0
const PHONE_TILL := 84.0
## Out of the carrier: how far out of its door end he lands, how long his tumble takes and how high, and how far askew
## it knocks the beanie (radians).
const OUT_TO := 0.9
const OUT_TIME := 0.6
const OUT_HIGH := 0.3
const ASKEW := 0.45
## His `straighten` (anim.py, 36 frames at 24 fps), and when in it his paws turn the beanie straight, and over how long
## (STR_TUGS, 0.34 to 0.64 of it).
const STRAIGHTEN := 1.5
const STRAIGHT_AT := 0.51
const STRAIGHT_TIME := 0.45
## Off up his tree: how long he's sent for (more than he needs: he's stopped as he's home).
const UP_FOR := 12.0
## The camper's walk to the van (town_person.gd WALK), and his turn as he goes; in the van, its door shut, then this
## later it drives off.
const WALK := 1.1
const TURN_RATE := 6.0
const DOOR_AFTER := 0.8
## The van gone and the camera let go of his tree: as long as the sleep view takes to ease in (main.gd SLEEP_CAMERA_IN),
## then HOLD on him asleep before panel 15 shows “The End?” over the title view.
const SETTLE := 3.0
const HOLD := 2.0
## Panel 15: the camera pans from the sleeping close-up to the title view, “The End?” fades in, then the title menu.
const PANEL15_PAN := 2.0
const END_CARD_IN := 0.75
const END_HOLD := 3.0
const TITLE_FADE := 0.8
const CRICKETS_DB := -16.0
const DOOR_DB := -4.0
## His phone: its slab (its thin side along his palm's way, his hand bone's -X), its screen and the photo on it, and its
## glow on his face.
const PHONE := Vector3(0.012, 0.15, 0.075)
const PHONE_AT := Vector3(-0.03, 0.085, 0.0)
const SCREEN := Vector2(0.062, 0.078)
const PHONE_DARK := Color("1d2126")
const RIGHT_HAND := "mano_L"

## Set before it's added (main.gd).
var level: Node
var player: CharacterBody3D

var van: DogVan
var carrier: VanTrap
var camper: Node3D
var phone: Node3D
var anim: AnimationPlayer
## The log the tests read: [physics tick, what].
var events: Array = []
var tick := 0
var clock := 0.0

var _fade: ColorRect
var _crickets: AudioStreamPlayer
var _door: AudioStreamPlayer3D
var _beanie: Node
var _kneeling := false
var _kneel_at := -1.0
var _walking := false
var _in_van_at := -1.0
var _out := false
var _landed_at := -1.0
var _straightened := false
var _up := false
var _past_via := false
var _climbing := false
var _home := false
var _asleep := false
var _released_at := -1.0
var _ending := false
## Since 20 Dec 2026, the beanie given back.
var _hand: Node3D
var _paws: Array = []
var _to_give := false
var _to_give_at := -1.0
var _at_give := false
var _waiting := false
var _give_at := -1.0
var _lifted := false
var _in_hand := false
var _on_head := false
var _taking := false
var _bend_at := -1.0
var _carrying := false
var _panel15_at := -1.0
var _end_card_at := -1.0
var _end_card: Label


func _ready() -> void:
	name = "HomeEnding"
	van = DogVan.new()
	van.home = true
	add_child(van)
	van.park_home(Transform3D(Basis(Vector3.UP, VAN_TURN), VAN_AT))
	carrier = VanTrap.new()
	add_child(carrier)
	carrier.home_at(Transform3D(Basis(Vector3.UP, CARRIER_TURN), CARRIER_AT))
	_build_camper()
	_build_sounds()
	_build_fade()
	if player:
		player.keys_held = true
		player.keep_asleep = true
		player.place(carrier.in_spot())
		var way := carrier.in_way()
		player.rotation.y = atan2(-way.x, -way.z)
		player.velocity = Vector3.ZERO
		player.reset_physics_interpolation()
		_beanie = player.model.mouth.get_node_or_null("WornBeanie")
		_paws = _paw_hands()
	events.append([tick, "faded in"])


func _physics_process(delta: float) -> void:
	tick += 1
	clock += delta
	_camper_tick(delta)
	_raccoon_tick()
	# The van gone: the camera lets go of his tree, and eases in on him asleep.
	if _released_at < 0.0 and van.phase == DogVan.Phase.HOME_GONE:
		_released_at = clock
		if level:
			level.set("camera_focus_exact", false)
			level.set("camera_focus", null)
		events.append([tick, "the camera to him"])
	if _panel15_at < 0.0 and _released_at >= 0.0 and _asleep and clock - _released_at >= SETTLE + HOLD:
		_start_panel15()
	elif _panel15_at >= 0.0 and _end_card_at >= 0.0 and not _ending \
			and clock - _end_card_at >= END_HOLD:
		_ending = true
		events.append([tick, "title transition"])
		var tween := create_tween()
		tween.set_parallel()
		tween.tween_property(_end_card, "modulate:a", 0.0, TITLE_FADE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(_fade, "color:a", 1.0, TITLE_FADE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.chain().tween_callback(_end)


## Kneeling, the door, the phone; up, to the van, in, and the van away.
func _camper_tick(delta: float) -> void:
	if not _kneeling and not _walking and _in_van_at < 0.0 and clock >= KNEEL_AT:
		_kneeling = true
		_kneel_at = clock
		_play("kneel", 0.15)
		events.append([tick, "kneeling"])
	if _kneeling:
		var frame := kneel_frame()
		if carrier.stage == VanTrap.Stage.HOME and frame >= DOOR_FRAME:
			carrier.open_door()
		if phone:
			var showing := frame >= PHONE_FROM and frame < PHONE_TILL
			if showing != phone.visible:
				phone.visible = showing
				events.append([tick, "the phone out" if showing else "the phone away"])
		if frame >= KNEEL_FRAMES:
			_kneeling = false
			_waiting = true
			_play("idle", 0.25)
			events.append([tick, "up, waiting for him"])
	if _waiting and _at_give and _give_at < 0.0:
		_waiting = false
		_give_at = clock
		_taking = true
		_play("take_wave", 0.2)
		if player:
			player.gesture = "give"
		events.append([tick, "giving"])
	if _give_at >= 0.0:
		_give_tick()
	if _bend_at >= 0.0 and not _carrying and clock - _bend_at >= BEND_FOR:
		_carrying = true
		carrier.carry_by(camper)
		_walking = true
		_play("carry", 0.25)
		events.append([tick, "up, to the van"])
	if _walking and camper:
		var to := VAN_DOOR - camper.position
		to.y = 0.0
		var step := WALK * delta
		if to.length() <= step:
			camper.position = VAN_DOOR
			_walking = false
			_in_van_at = clock
			camper.visible = false
			if _carrying:
				carrier.stow()
			if _door:
				_door.play()
			events.append([tick, "in the van"])
		else:
			camper.position += to.normalized() * step
			var want := atan2(to.x, to.z)
			camper.rotation.y = rotate_toward(camper.rotation.y, want, TURN_RATE * delta)
	if _in_van_at >= 0.0 and van.phase == DogVan.Phase.HOME and clock - _in_van_at >= DOOR_AFTER:
		van.drive_home_off()
		events.append([tick, "the van away"])


## Out of the carrier, the beanie straightened, up his tree, home and asleep.
func _raccoon_tick() -> void:
	if player == null:
		return
	if not _out and _kneeling and kneel_frame() >= OUT_FRAME:
		_out = true
		var to := carrier.spot.origin + carrier.out_way() * (VanTrap.CARRIER.x * 0.5 + OUT_TO)
		if _beanie and _beanie.has_method("tilt"):
			_beanie.tilt(ASKEW)
		player.fling(Vector3(to.x, 0.02, to.z), OUT_TIME, OUT_HIGH)
		events.append([tick, "out of the carrier"])
		return
	if _out and _landed_at < 0.0 and not player.get("knocked") and not player.is_hopping():
		_landed_at = clock
		player.gesture = "straighten"
		events.append([tick, "landed"])
	if _landed_at >= 0.0 and not _straightened and clock - _landed_at >= STRAIGHT_AT:
		_straightened = true
		if _beanie and _beanie.has_method("straighten"):
			_beanie.straighten(STRAIGHT_TIME)
		events.append([tick, "the beanie straight"])
	if _landed_at >= 0.0 and not _to_give and clock - _landed_at >= STRAIGHTEN:
		# Since 20 Dec 2026: straightened, to the camper, to give him the beanie back.
		_to_give = true
		_to_give_at = clock
		player.gesture = ""
		events.append([tick, "to the camper"])
	if _to_give and not _at_give:
		var spot := give_spot()
		var off := spot - player.global_position
		off.y = 0.0
		if off.length() <= GIVE_NEAR or clock - _to_give_at >= TO_GIVE_MOST:
			_at_give = true
			player.run_off(Vector3.ZERO, 0.0)
			var face := camper.position - spot if camper else Vector3.BACK
			player.rotation.y = atan2(-face.x, -face.z)
			player.velocity = Vector3.ZERO
			events.append([tick, "at the camper"])
		else:
			player.run_off(off, UP_FOR)
	if _give_at >= 0.0 and not _up and clock - _give_at >= GIVE_TIME:
		_up = true
		player.gesture = ""
		events.append([tick, "off to his tree"])
	if _up and not _home:
		# Round the camper and the carrier (RUN_VIA), then straight at the trunk; up it once he's on it.
		if not player.climbing and not player.resting:
			var at := player.global_position
			if not _past_via and Vector2(at.x - RUN_VIA.x, at.z - RUN_VIA.z).length() < VIA_NEAR:
				_past_via = true
			player.run_off((Forest.HOME if _past_via else RUN_VIA) - at, UP_FOR)
		if player.climbing:
			if not _climbing:
				_climbing = true
				events.append([tick, "climbing"])
			# Straight up the trunk: the way in the keys' terms is up (the keys are turned by the camera's yaw).
			var cam: Camera3D = player.get("camera")
			var yaw := cam.global_rotation.y if cam else 0.0
			player.run_off(Vector3.FORWARD.rotated(Vector3.UP, yaw), UP_FOR)
		if player.resting:
			_home = true
			player.run_off(Vector3.ZERO, 0.0)
			events.append([tick, "home in his hollow"])
	if _home and not _asleep and player.is_napping():
		_asleep = true
		events.append([tick, "asleep"])


## Where the raccoon stands to give the beanie back: in front of the camper, facing him.
func give_spot() -> Vector3:
	if camper == null:
		return CARRIER_AT
	var ahead := camper.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	return camper.position + ahead * GIVE_OFF


## The beanie lifted off his head between his paws, into the camper's hand, and onto his head; his wave; then, the
## take_wave over, a bend for the carrier.
func _give_tick() -> void:
	var t := clock - _give_at
	if not _lifted and t >= LIFT_AT and _beanie and _paws.size() == 2:
		_lifted = true
		_beanie.hold_between(_paws[0], _paws[1], LIFT_TIME)
		events.append([tick, "the beanie lifted"])
	if _lifted and not _in_hand and t >= TAKE_AT_T and _hand:
		_in_hand = true
		_beanie.hand_to(_hand, IN_HAND, IN_HAND_TIME)
		events.append([tick, "the beanie in his hand"])
	if _in_hand and not _on_head and t >= ON_HEAD_T:
		_on_head = true
		if is_instance_valid(_beanie):
			_beanie.queue_free()
		_beanie = null
		CatcherWear.beanie_back(camper)
		events.append([tick, "the beanie on his head"])
	if _taking and t >= TAKE_TIME:
		_taking = false
		_bend_at = clock
		_play("bend", 0.2)
		events.append([tick, "bending for the carrier"])


## How far into his kneel he is, in its frames (25 a second), on the physics tick's clock from when it started, so the
## door, the raccoon and the phone come on the same tick at every frame rate (the clip itself is drawn as it plays).
func kneel_frame() -> float:
	if _kneel_at < 0.0:
		return 0.0
	return minf((clock - _kneel_at) * 25.0, KNEEL_FRAMES)


## His two front paws, as bone attachments on his skeleton, for the beanie to be held between.
func _paw_hands() -> Array:
	var found: Array = player.model.find_children("*", "Skeleton3D", true, false)
	if found.is_empty():
		return []
	var sk: Skeleton3D = found[0]
	var out := []
	for bone: String in ["hand.L", "hand.R"]:
		if sk.find_bone(bone) < 0:
			return []
		var at := BoneAttachment3D.new()
		at.name = "Paw" + bone.right(1)
		at.bone_name = bone
		sk.add_child(at)
		out.append(at)
	return out


func _end() -> void:
	events.append([tick, "the end"])
	if level and level.has_method("finale_over"):
		level.finale_over()


func _start_panel15() -> void:
	_panel15_at = clock
	if level:
		level.set("title_camera", TitleScreen.picture_view(Forest.HOME))
		level.set("title_fov", TitleScreen.VIEW_FOV)
		level.set("title_fog", TitleScreen.FOG)
		level.set("title_view", 0.0)
	if level and level.has_method("start_title_music"):
		level.start_title_music()
	_build_panel15_card()
	events.append([tick, "panel 15 pan"])
	var tween := create_tween()
	var pan := tween.tween_method(func(weight: float) -> void: level.set("title_view", weight), 0.0, 1.0, PANEL15_PAN)
	pan.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(_show_end_card)
	tween.tween_property(_end_card, "modulate:a", 1.0, END_CARD_IN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_end_card_ready)


## The title's sleeping-tree image with the single “The End?” card over it.
func _build_panel15_card() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Panel15"
	layer.layer = 91
	add_child(layer)
	_end_card = Label.new()
	_end_card.name = "EndCard"
	_end_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_end_card.add_theme_font_override("font", TitleMenu.FONT)
	_end_card.add_theme_font_size_override("font_size", 64)
	_end_card.add_theme_color_override("font_color", TitleMenu.CHALK)
	_end_card.add_theme_color_override("font_outline_color", Color("13171b"))
	_end_card.add_theme_constant_override("outline_size", 8)
	_end_card.material = TitleMenu.chalk()
	_end_card.text = "The End?"
	_end_card.modulate.a = 0.0
	_end_card.visible = false
	layer.add_child(_end_card)


func _show_end_card() -> void:
	_end_card.visible = true
	events.append([tick, "The End?"])


func _end_card_ready() -> void:
	_end_card_at = clock


func _play(clip: String, blend: float) -> void:
	if anim and anim.has_animation(clip):
		anim.play(clip, blend)


# --- The camper, his phone, the sounds and the fade ------------------------------------------------------------------

## The camper as the catcher (catcher_wear.gd), standing at the carrier's side, facing south; his phone in his right
## hand, out of sight till he takes it out.
func _build_camper() -> void:
	if not ResourceLoader.exists(CAMPER):
		return
	camper = (load(CAMPER) as PackedScene).instantiate()
	camper.name = "Camper"
	add_child(camper)
	CatcherWear.dress(camper)
	# Facing south, the camera's way (+Z, the way the town's people face): his left is east, the carrier there.
	camper.rotation.y = KNEEL_TURN
	camper.position = CARRIER_AT + KNEEL_OFF
	camper.reset_physics_interpolation()
	var players := camper.find_children("*", "AnimationPlayer", true, false)
	anim = null if players.is_empty() else players[0]
	if anim and anim.has_animation("idle"):
		anim.play("idle")
	var skeletons := camper.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	var hand := BoneAttachment3D.new()
	hand.name = "PhoneHand"
	hand.bone_name = RIGHT_HAND
	(skeletons[0] as Skeleton3D).add_child(hand)
	_hand = hand
	phone = Node3D.new()
	phone.name = "Phone"
	phone.position = PHONE_AT
	hand.add_child(phone)
	var slab := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = PHONE
	var dark := StandardMaterial3D.new()
	dark.albedo_color = PHONE_DARK
	dark.roughness = 0.4
	box.material = dark
	slab.mesh = box
	phone.add_child(slab)
	var photo := StandardMaterial3D.new()
	photo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if ResourceLoader.exists(PHOTO):
		photo.albedo_texture = load(PHOTO)
	photo.cull_mode = BaseMaterial3D.CULL_BACK
	# Its screen on both faces, so it reads whichever way he holds it.
	for side: float in [1.0, -1.0]:
		var screen := MeshInstance3D.new()
		screen.name = "Screen"
		var quad := QuadMesh.new()
		quad.size = SCREEN
		quad.material = photo
		screen.mesh = quad
		screen.position = Vector3(side * (PHONE.x * 0.5 + 0.001), 0.005, 0.0)
		# A quad faces its +Z: turned to face out along +X or -X, the photo upright along the phone's length (+Y).
		screen.rotation.y = side * PI * 0.5
		screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		phone.add_child(screen)
	var glow := OmniLight3D.new()
	glow.name = "ScreenGlow"
	glow.light_color = Color(0.85, 0.9, 1.0)
	glow.light_energy = 0.35
	glow.omni_range = 0.7
	glow.shadow_enabled = false
	phone.add_child(glow)
	phone.visible = false


func _build_sounds() -> void:
	if ResourceLoader.exists(CRICKETS):
		_crickets = AudioStreamPlayer.new()
		_crickets.name = "Crickets"
		_crickets.stream = load(CRICKETS)
		_crickets.bus = "SFX"
		_crickets.volume_db = CRICKETS_DB
		add_child(_crickets)
		_crickets.play()
	if ResourceLoader.exists(DOOR_SOUND):
		_door = AudioStreamPlayer3D.new()
		_door.name = "CarDoor"
		_door.stream = load(DOOR_SOUND)
		_door.bus = "SFX"
		_door.volume_db = DOOR_DB
		_door.position = VAN_DOOR + Vector3(0.0, 1.0, 0.0)
		add_child(_door)


## From black, over FADE_IN.
func _build_fade() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 0.0, FADE_IN)

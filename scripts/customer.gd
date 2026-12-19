extends "res://scripts/town_person.gd"
## The diner's customer (since 18 Dec 2026; CHANGE-BRIEF.md, "what phase 3 of the city builds, the customer and the
## pie"): the girl's rig, sitting at the patio's table B (diner_patio.gd), facing east, her pie in front of her. Level 2's
## numbers: "Sees 2 m eating, 0.6 m scrolling, 3.5 m looking round; a ding gives 8 s, seeing 0.4 m". Her time, the
## author's choice "Fixed loop, ding every third", over and over from Level 2's start, on the physics tick:
##   eat EAT (`sit`, seeing EAT_SIGHT) → scroll SCROLL (`scroll`, SCROLL_SIGHT) → look round LOOK_ROUND (`look_round`,
##   LOOK_SIGHT) → ...; every DING_EVERY-th scroll is a ding instead: the phone's ding, then DING with her face in it
##   (`scroll`, DING_SIGHT).
## She never leaves her chair, never hears, never chases. Seeing him, she tells the town (town_folk.gd `saw`) and the
## cook comes out to shoo him (cook.gd `called`; the author's "The cook comes, flash later": the canvas's flash and photo
## are phase 3's last piece). Since 18 Dec 2026 (CHANGE-BRIEF.md, "the customer's start, and the cook out of the side
## door"; the author's "Cook, made readable"): as she calls him she starts up out of her chair, the campers' `scared`, a
## "!" over her (camp_input.gd), for START; and she doesn't call him again till CALL_REST after he's back.
## Her phone is placed only here, between her hands; her AnimationPlayer is played only here (town_person.gd `_play`).

const Patio := preload("res://scripts/diner_patio.gd")

enum Doing { EAT, SCROLL, LOOK_ROUND, DING }

const EAT := 6.0
const SCROLL := 6.0
const LOOK_ROUND := 3.0
const DING := 8.0
const DING_EVERY := 3
const EAT_SIGHT := 2.0
const SCROLL_SIGHT := 0.6
const LOOK_SIGHT := 3.5
const DING_SIGHT := 0.4
## Where she sees from, sitting (her root SIT_BACK in front of her seat's middle; animate_simple_girl.py's SIT_BACK and
## SIT_DROP): her eyes, lowered and back.
const SEATED_EYES := Vector3(0, 1.19, -0.25)
## Her seat's middle is this far behind her root (animate_simple_girl.py SIT_BACK).
const SIT_BACK := 0.37
## The phone: its size, and its screen's light, brighter for DING_FLARE after a ding.
const PHONE := Vector3(0.075, 0.008, 0.15)
const SCREEN := Color("bfe3ff")
const SCREEN_GLOW := 1.2
const DING_GLOW := 4.0
const DING_FLARE := 0.6
const DING_DB := -6.0
const DING_SOUND := "res://assets/audio/sfx/phone-ding.wav"
## Calling the cook: her start, and the "!" over her, this long (camp_input.gd ALERT_FOR, the campers' "!"); and how long
## after he's back (cook.gd `answering`) before she can call him again.
const START := 1.6
const CALL_REST := 3.0

var patio: Patio
var cook: Node3D

var doing := Doing.EAT
## How long she's been at what she's doing, how many scrolls she's started, and how many dings (for the tests).
var doing_t := 0.0
var scrolls := 0
var dings := 0
## How many times she's called the cook out (for the tests).
var calls := 0
## Her start's time left, and her rest's (s, on the physics tick).
var start_t := 0.0
var rest_t := 0.0

var phone: MeshInstance3D
var _screen: StandardMaterial3D
var _ding_sfx: AudioStreamPlayer3D
var _skeleton: Skeleton3D
var _hand_l := -1
var _hand_r := -1
var _flare := 0.0


func _ready() -> void:
	name = "Customer"
	rig = "res://assets/characters/simple_girl.glb"
	super._ready()
	# Sitting: solid as her chair, not as herself.
	_shape.disabled = true
	eyes.position = SEATED_EYES
	var seat := patio.her_seat()
	global_position = seat + Vector3(SIT_BACK, 0, 0)
	rotation.y = PI * 0.5
	_build_phone()
	_ding_sfx = AudioStreamPlayer3D.new()
	_ding_sfx.name = "Ding"
	if ResourceLoader.exists(DING_SOUND):
		_ding_sfx.stream = load(DING_SOUND)
	_ding_sfx.bus = "SFX"
	_ding_sfx.volume_db = DING_DB
	_ding_sfx.position = Vector3(0, 0.9, 0.2)
	add_child(_ding_sfx)
	_start(Doing.EAT)


## Never off her chair.
func can_react() -> bool:
	return false


## A "!" over her while she starts at him (camp_input.gd; presentation).
func alert_mark() -> bool:
	return start_t > 0.0


## She doesn't hear (the canvas gives her only her sight).
func hear(_at: Vector3, _sharp := false) -> void:
	pass


## How far she sees now.
func sight_now() -> float:
	match doing:
		Doing.SCROLL:
			return SCROLL_SIGHT
		Doing.LOOK_ROUND:
			return LOOK_SIGHT
		Doing.DING:
			return DING_SIGHT
	return EAT_SIGHT


func _physics_process(delta: float) -> void:
	sight = sight_now()
	super._physics_process(delta)
	start_t = maxf(start_t - delta, 0.0)
	if rest_t > 0.0 and cook and not cook.answering:
		rest_t = maxf(rest_t - delta, 0.0)
	if player and eyes.seeing and cook and rest_t <= 0.0 and cook.called(eyes.seen_at):
		calls += 1
		start_t = START
		rest_t = CALL_REST
		_play("scared", 1.0, 0.15, true)


func _job(delta: float) -> void:
	doing_t += delta
	match doing:
		Doing.EAT:
			_loop("sit")
			if doing_t >= EAT:
				scrolls += 1
				_start(Doing.DING if scrolls % DING_EVERY == 0 else Doing.SCROLL)
		Doing.SCROLL:
			_loop("scroll")
			if doing_t >= SCROLL:
				_start(Doing.LOOK_ROUND)
		Doing.DING:
			_loop("scroll")
			if doing_t >= DING:
				_start(Doing.LOOK_ROUND)
		Doing.LOOK_ROUND:
			_loop("look_round")
			if doing_t >= LOOK_ROUND:
				_start(Doing.EAT)


## Her loop's clip, unless she's starting at him.
func _loop(clip: String) -> void:
	if start_t <= 0.0:
		_play(clip)


func _start(what: Doing) -> void:
	doing = what
	doing_t = 0.0
	if what == Doing.DING:
		dings += 1
		_flare = DING_FLARE
		if _ding_sfx.stream:
			_ding_sfx.play()


## Her phone, between her two hands (presentation: it decides nothing).
func _process(delta: float) -> void:
	_flare = maxf(_flare - delta, 0.0)
	_screen.emission_energy_multiplier = DING_GLOW if _flare > 0.0 else SCREEN_GLOW
	if _skeleton == null or _hand_l < 0 or _hand_r < 0:
		return
	var a := _skeleton.global_transform * _skeleton.get_bone_global_pose(_hand_l)
	var b := _skeleton.global_transform * _skeleton.get_bone_global_pose(_hand_r)
	var mid := (a.origin + b.origin) * 0.5
	# Lying across her palms, its screen tipped up toward her face.
	var face := global_basis * Basis(Vector3.RIGHT, -0.9)
	phone.global_transform = Transform3D(face, mid + global_basis.z * 0.02 + Vector3(0, 0.03, 0))


func _build_phone() -> void:
	phone = MeshInstance3D.new()
	phone.name = "Phone"
	var body := BoxMesh.new()
	body.size = PHONE
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("1b1d22")
	body.material = dark
	phone.mesh = body
	var screen := MeshInstance3D.new()
	screen.name = "Screen"
	var quad := BoxMesh.new()
	quad.size = Vector3(PHONE.x * 0.86, 0.002, PHONE.z * 0.88)
	_screen = StandardMaterial3D.new()
	_screen.albedo_color = SCREEN
	_screen.emission_enabled = true
	_screen.emission = SCREEN
	_screen.emission_energy_multiplier = SCREEN_GLOW
	quad.material = _screen
	screen.mesh = quad
	screen.position = Vector3(0, PHONE.y * 0.5 + 0.001, 0)
	phone.add_child(screen)
	add_child(phone)
	if model:
		var skeletons := model.find_children("*", "Skeleton3D", true, false)
		if not skeletons.is_empty():
			_skeleton = skeletons[0]
			_hand_l = _skeleton.find_bone("mano_L")
			_hand_r = _skeleton.find_bone("mano_R")

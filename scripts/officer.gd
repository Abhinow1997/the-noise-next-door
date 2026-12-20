extends "res://scripts/town_person.gd"
## The animal control officer, task 8 (CHANGE-BRIEF.md, "what phase 6 of the city builds, the van, the officer and the
## level's end"; the canvas's Rules page: "Animal control: the van, a torch, a catch-pole. Opens the east gate and leaves
## it open. Level 3's main human."). One of the town's people (town_person.gd), on the male human's rig in his uniform
## and cap, with clips of his own (assets/characters/human_officer.glb, tools/blender/build_human_male.py and
## animate_human_male.py: Level 2's decision 4, "Lot 1's owner and the officer: human_male.glb, dressed"; since 19 Dec
## 2026, at the author's word, "Build human_male's clips").
##
## In the van (`inside`, out of sight, seeing and hearing nothing) till it's parked across the east gate and the gate's
## open (dog_van.gd); then he comes in through the gateway to his POST in the lane and stands guard there, in `guard`,
## facing the barking (the tree the dogs were fooled up), turning his torch from side to side, SWEEP each way over
## SWEEP_TIME. His torch is his eyes: a cone BEAM wide and TORCH_REACH long (times the town's SNEAK_SIGHT while he
## sneaks), shown on the ground as everyone's is, with its light along it; it can't see under the van (dog_van.gd
## SKIRT_LAYER). Seeing him, he's after him as the town's people are (the canvas's "The torch finds him: a catch-pole
## lunge misses, and he's shooed west"): caught, he's shooed, stamped at, and the officer walks straight back to his
## post, not after him again on the way though he sees him, and rests there REST before his torch sends him after him
## again (as the cook's one shoo, cook.gd `answering`: the author, of the cook, "why is the cook running when we try and
## go near her ?"). So too when he's lost him.
## Hearing something, he turns his torch to it and looks about. What he takes back goes in the van.
##
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "the camper comes as the catcher, with a net"; the author, "the catcher should
## come using his van the same fat guy with a unifrom we can make and with pole to catch like a pole with a web at the
## end like the ones with bug cather", and of its looks, "A: khaki uniform") he's the camper: Level 1's chubby man
## (chubby_boy.glb), his own body and clips, in a khaki uniform with a blue cap where his beanie was (catcher_wear.gd),
## a butterfly net in his right hand, carried upright, and his torch in his left. The code keeps the name "officer".
##
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the catcher swings his net, and he dodges it"; the author, of Claude Code's
## ideas for the net, "Dodge his swing") he doesn't simply catch him: after him and within SWING_FROM, he winds up an
## overhead swing of his net (his `swing`), a ring on the ground (NET_R) where the raccoon is showing where it'll land,
## WIND later. Still in the ring as it lands, he's netted: shooed west, dropping what he holds but the beanie, as a
## catch was. Out of it, the net slams down on the ground and sticks: he tugs at it (his `tug`) for STUCK, his torch
## pointing at the ground, seeing nothing, then walks back to his post: the window to get past him. He stands where his
## swing lands the net's hoop on the ring (SLAM_HAND, stand_off()).
##
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale's step 3 again, the open gate, a surprise in place of the
## trap"; the author, "i want a element of supirse where the user thinks he is safe and completes in ivading the
## catcher", and of Claude Code's ways, "The open gate" and "A short cutscene"): given up, tugged free and stamped, he
## scratches his head (`confused`) for SLUMP and walks out to the gateway, into the van (`in_van`, out of sight), and
## dog_van.gd drives it off. He's round the corner, out of sight, at HIDE_AT north of the gateway or its mirror south of
## it. Walking out through the open gate, he's caught (van_trap.gd): the catcher steps out from the corner nearer him
## (`pounce`), his swing played POUNCE_RATE as fast so the net's down on him NET_DOWN later, a "!" over him, stepping up
## to POUNCE_STEP to where its hoop lands on him; netted, with no startle and no dodging it; then he bends to set the
## carrier down, and laughs (`dance`) as its door slams (`sprung`).
##
## One writer each: he's placed and played only by town_person.gd and this; his torch rides his left hand
## (BoneAttachment3D), his net's place follows his right (a RemoteTransform3D on it), its turn is this script's (carried
## upright, raised, aimed down at the ring: `_process`), the ring is this script's, and his eyes turn with him.

const DogVan := preload("res://scripts/dog_van.gd")
const VanTrap := preload("res://scripts/van_trap.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")
const CatcherWear := preload("res://scripts/catcher_wear.gd")

## His torch: how far it reaches, how wide its beam is (degrees, side to side), and how its light is tipped down.
const TORCH_REACH := 10.0
const BEAM := 30.0
const TORCH_TIP := 0.12
## His sweep, at his post: how far each way from facing the barking (radians, 70°), and how long a sweep there and back.
const SWEEP := 1.2217
const SWEEP_TIME := 5.0
## His post in the lane, a little in from the gateway.
const POST := Vector3(91.6, 0.0, -1.2)
## Back at his post after a chase, how long before his torch sends him after him again. Since 20 Dec 2026, hunting, how
## long he stands where he is after a catch, a lost chase or his net stuck, before he's after him again.
const REST := 2.0
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale, the catcher's arrival, the marshmallow trap, and home to his
## tree", step 2; the author, of Claude Code's options, "Dodge him, then the trap"): the hunt. Once the arrival's over
## (dog_van.gd `hunt()`), he comes after him wherever he is in the town, walking along the town's walkways, his torch
## ahead: seeing him in it, he's after him (running), and within SWING_FROM he swings, as before. Netted, he's shooed
## west, and the catcher's after him again REST later, from where he is. Each net that sticks is one dodged; at DODGES
## he gives up (`gave_up`, task 8, ticked by dog_van.gd): tugged free, he stamps, goes back to his post and stands
## guard, after nobody. Within HUNT_NEAR of him without seeing him (him hidden), he stands and looks about.
const DODGES := 3
const HUNT_NEAR := 1.2
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the catcher's fight can be lost: netted three times, caught, and the fight again";
## the author, "what if the user doesnt dooge ?", and of Claude Code's options, "Caught: retry the fight"): hunting, the
## nets that land on him are counted (`nettings`); at CAUGHT_AFTER he's caught for real (`caught_him`): no leap away, the
## net held down on him, the carrier set down beside him and the door slammed (van_trap.gd `caught_in_hunt`), his laugh;
## then the fight again from his arrival (main.gd `finale_retry`).
const CAUGHT_AFTER := 3
## A test that measures something else of his (his post and sweep, his swing, his taking back) sets it: after the
## arrival he goes to his post and stands guard, as before the hunt.
static var hunt_held_off := false
## Since 20 Dec 2026 (the open gate): given up, his head-scratch; where he waits round the corner, out of sight, north
## of the gateway (HIDE_AT) and its mirror south of it (HIDE_SOUTH), the nearer to him the one he steps out from; his
## net down on him NET_DOWN after he's out past the wall's line, his swing played POUNCE_RATE as fast as its own WIND; how
## fast he can step to where its hoop lands on him; and never in from x STEP_FROM, so he keeps out past the gateposts.
const SLUMP := 2.0
const HIDE_AT := Vector3(95.0, 0.0, -4.9)
const HIDE_SOUTH := Vector3(95.0, 0.0, 2.5)
const NET_DOWN := 0.35
const POUNCE_RATE := WIND / NET_DOWN
const POUNCE_STEP := 7.0
const STEP_FROM := 94.9
## His hands' bones on the camper's rig (his right is its _L side), his right with his net, his left with his torch (and
## what he takes back); where in a fist something sits (along the bone's +Y, toward his fingers).
const RIGHT_HAND := "mano_L"
const LEFT_HAND := "mano_R"
const FIST := 0.07
## His net: the pole's length, where along it from its foot he holds it, its grip's length; the hoop's radius; how much
## further back its bag reaches than the hoop is wide, and how far it sags at its end; how far it's tipped forward and
## out to his right from upright as he carries it (radians, 9° and 7°).
const NET_POLE := 1.7
const NET_GRIP := 0.62
const GRIP_LONG := 0.26
const HOOP_R := 0.21
const BAG_DEEP := 2.5
const BAG_SAG := 0.24
const NET_TIP := Vector3(0.157, 0.0, 0.122)
## His torch's and his net's colours.
const TORCH_BODY := Color("23262b")
const LENS := Color(1.0, 0.96, 0.8)
const POLE_WOOD := Color("9a7448")
const GRIP := Color("3a2e26")
const HOOP := Color("c9ccd1")
const MESH := Color("eeece6")
## Since 20 Dec 2026, his net's swing: after him and this near, he swings; the ring follows him, then freezes before the
## net lands; how far round the ring is, and its line's width; how long he tugs at the
## net when it misses; his right hand as the net lands (measured on his rig in the game, his own space: to his right, up,
## ahead); how fast he steps to where he swings from; the ring's start size, shrinking to its own as the net comes down;
## when in his swing the net's over his head (his `swing`'s SWING_RAISED, 11 frames at 25 fps), how it's turned then
## (from his own space), how long it takes to come back upright after, and how far his torch tips down as he tugs.
const SWING_FROM := 1.8
const WIND := 0.7
const RING_FOLLOW := 0.35
const NET_R := 0.6
const RING_W := 0.06
const STUCK := 2.5
const SLAM_HAND := Vector3(-0.166, 0.836, 0.470)
const SWING_STEP := 3.0
const RING_FROM := 1.6
const RAISE := 0.44
const RAISED := Vector3(-0.75, 0.0, 0.1)
const NET_BACK := 14.0
## Netting him, the net stays down over where he was this long before it comes back up.
const HIT_HOLD := 0.3
const TORCH_DOWN := 1.1
const RING := Color(1.0, 0.38, 0.22)

## Where the barking is, which he faces at his post.
var looks_to := Vector3(60.0, 0.0, -1.2)
## Out of the van (`come_out`).
var out := false
## The van (dog_van.gd), so he can't see under it.
var van: Node3D
## His sweep's own clock: it runs only while he's at his post, so it's the same at every frame rate.
var sweep_t := 0.0
## His torch's light, on his eyes.
var torch: SpotLight3D
## Walking back to his post after a chase (`_to`), and then resting there (`rest_left`): not after him again till both
## are over.
var returning := false
var rest_left := 0.0
## Since 20 Dec 2026: hunting him (`hunt()`), the swings he's had stick while hunting, and given up after DODGES.
var hunting := false
var dodges := 0
var gave_up := false
## Since 20 Dec 2026, the nets that landed on him while hunting, and caught for real at CAUGHT_AFTER.
var nettings := 0
var caught_him := false
## Since 20 Dec 2026 (the open gate): the carrier (van_trap.gd, set by dog_van.gd); how far he's got since he gave up
## (his head-scratch, to the van, in it, waiting round the corner, out with his net, the net on him, laughing), and since
## when; in the van, for dog_van.gd to drive it off.
enum Gate { NONE, SLUMP, TO_VAN, WAIT, POUNCE, NETTED, LAUGH }
var trap: Node3D
var gate_step := Gate.NONE
var _gate_t := 0.0
var in_van := false
## His net's swing (since 20 Dec 2026): winding up and slamming it down, or tugging it free; how long it's been; where
## it lands; and what happened, for the tests: [physics tick, "swing" / "netted" / "missed" / "free"].
enum Swing { NONE, WIND, STUCK }
var swing := Swing.NONE
var swing_t := 0.0
var ring_at := Vector3.ZERO
## The slam only counts as answered if Shift was held after the ring froze and he left its radius.
var _slam_ran := false
var swing_log: Array = []
var tick := 0
var net: MeshInstance3D
var ring: MeshInstance3D
var _held_down := 0.0


func _ready() -> void:
	name = "Officer"
	rig = "res://assets/characters/chubby_boy.glb"
	hand_grip = Vector3(0.0, FIST + 0.02, -0.02)
	# Since 19 Dec 2026: the camper's pick_up is his left hand's (animate_chubby.py PICK, his net up in his right).
	pick_reach = Vector3(0.16, 0.0, 0.42)
	sight = TORCH_REACH
	super._ready()
	eyes.angle = BEAM
	eyes.blocked_by = 1 | DogVan.SKIRT_LAYER
	if model:
		CatcherWear.dress(model)
	_props()
	set_inside(true)


func _physics_process(delta: float) -> void:
	tick += 1
	super._physics_process(delta)
	# Tugging his net free, his torch points at the ground: he sees nothing, and his cone's off the ground.
	var stuck := swing == Swing.STUCK
	eyes.blind = inside or stuck
	if stuck:
		eyes.show_on_ground(false)
	torch.rotation.x = -TORCH_DOWN if stuck else -TORCH_TIP


## How far from the ring's middle he stands to swing, so his net's hoop lands on it: his hand as it lands is SLAM_HAND,
## the hoop's middle a pole and a hoop's reach on from his grip, its far rim touching the ground.
static func stand_off() -> float:
	var reach := NET_POLE - NET_GRIP + HOOP_R
	var flat := sqrt(reach * reach - pow(SLAM_HAND.y - hoop_up(), 2.0))
	return SLAM_HAND.z + sqrt(flat * flat - SLAM_HAND.x * SLAM_HAND.x)


## How high the hoop's middle is as it lands, its far rim on the ground.
static func hoop_up() -> float:
	return HOOP_R * SLAM_HAND.y / (NET_POLE - NET_GRIP + 2.0 * HOOP_R)


## Where the hoop's middle lands.
func hoop_at() -> Vector3:
	return ring_at + Vector3(0.0, hoop_up(), 0.0)


## After him: within SWING_FROM he swings his net, and a swing runs its course (`_swinging`); otherwise as everyone.
func _chase(delta: float) -> void:
	if swing != Swing.NONE:
		_swinging(delta)
		return
	var him := player.global_position
	if _flat(him - global_position).length() < SWING_FROM and not player.is_hopping() and not player.resting \
			and not player.climbing and not VisionCone.hidden(player):
		swing = Swing.WIND
		swing_t = 0.0
		ring_at = Vector3(him.x, 0.0, him.z)
		_slam_ran = false
		swing_log.append([tick, "swing"])
		ring.global_position = ring_at + Vector3(0.0, 0.03, 0.0)
		ring.scale = Vector3.ONE * RING_FROM
		ring.visible = true
		_play("swing", 1.0, 0.1, true)
		_swinging(0.0)
		return
	super._chase(delta)


func _swinging(delta: float) -> void:
	swing_t += delta
	if swing == Swing.WIND:
		# The first half of the warning tracks his feet; the second half fixes the target and gives him
		# time to run clear. Only the Shift answer is accepted when the net lands.
		if swing_t < RING_FOLLOW:
			var target := player.global_position
			ring_at = Vector3(target.x, 0.0, target.z)
			ring.global_position = ring_at + Vector3(0.0, 0.03, 0.0)
		else:
			_slam_ran = _slam_ran or Input.is_action_pressed("run")
		# Facing the ring, stepping to where his swing lands the hoop on it.
		var d := _flat(ring_at - global_position)
		if d.length() > 0.05:
			rotation.y = atan2(d.x, d.z)
			var step := _flat(ring_at - d.normalized() * stand_off() - global_position)
			if delta > 0.0:
				velocity = step / delta if step.length() / delta <= SWING_STEP else step.normalized() * SWING_STEP
		_play("swing")
		var k := clampf(swing_t / WIND, 0.0, 1.0)
		var ring_size := lerpf(RING_FROM, 1.0, 1.0 - (1.0 - k) * (1.0 - k))
		if swing_t >= RING_FOLLOW:
			ring_size *= 1.0 + 0.045 * sin((swing_t - RING_FOLLOW) * 34.0)
		ring.scale = Vector3.ONE * ring_size
		if swing_t >= WIND - 0.0001:
			_land()
	elif swing == Swing.STUCK:
		_play("tug", 1.0, 0.15)
		if swing_t >= STUCK - 0.0001:
			swing_log.append([tick, "free"])
			swing = Swing.NONE
			if gave_up:
				# Since 20 Dec 2026: the last of his dodges, he stamps at it and gives up.
				_to(State.STAMP)
			else:
				returning = true
				_to(State.JOB)


## The net lands: on him, he's netted and shooed west, as a catch was; off him, it sticks, and he tugs at it.
func _land() -> void:
	ring.visible = false
	var him := player.global_position
	if (not _slam_ran or _flat(him - ring_at).length() <= NET_R) and not player.is_hopping() and not player.resting \
			and not VisionCone.hidden(player):
		swing_log.append([tick, "netted"])
		if hunting:
			nettings += 1
			if nettings >= CAUGHT_AFTER:
				_catch_for_real(him)
				return
		var item: Node3D = player.held
		if item and player.keeps_held():
			item = null
		catches += 1
		_held_down = HIT_HOLD
		player.startle(him + Vector3(1.0, 0.0, 0.0))
		take_item = item if item and item.has_meta("town_loot") else null
		swing = Swing.NONE
		_to(State.TAKE if take_item else State.STAMP)
		return
	swing_log.append([tick, "missed"])
	swing = Swing.STUCK
	swing_t = 0.0
	_play("tug", 1.0, 0.15)
	if hunting:
		dodges += 1
		if dodges >= DODGES:
			gave_up = true
			hunting = false
			swing_log.append([tick, "gave up"])


## Since 20 Dec 2026: hunting, his net's landed on him CAUGHT_AFTER times: caught for real. No leap away: the net held
## down on him, the hunt over, and the carrier (van_trap.gd `caught_in_hunt`), as at the gate.
func _catch_for_real(him: Vector3) -> void:
	swing_log.append([tick, "caught"])
	catches += 1
	hunting = false
	caught_him = true
	swing = Swing.NONE
	velocity = Vector3.ZERO
	_held_down = VanTrap.NET_HOLD
	_to(State.JOB)
	_gate_to(Gate.NETTED)
	if trap and trap.has_method("caught_in_hunt"):
		trap.caught_in_hunt(him)


## No "!" over him while he tugs at his net.
func alert_mark() -> bool:
	return (super.alert_mark() and swing != Swing.STUCK) or gate_step == Gate.POUNCE


## His net's turn (presentation): carried upright, raised over his head and slammed down at the ring as he swings, aimed
## at where it landed as he tugs, and easing back upright after.
func _process(delta: float) -> void:
	if net == null or model == null:
		return
	var carry := (model.global_basis * Basis.from_euler(NET_TIP)).orthonormalized()
	var turn: Basis
	if swing == Swing.WIND:
		var raised := (model.global_basis * Basis.from_euler(RAISED)).orthonormalized()
		if swing_t < RAISE:
			turn = carry.slerp(raised, smoothstep(0.0, 1.0, swing_t / RAISE))
		else:
			var u := clampf((swing_t - RAISE) / (WIND - RAISE), 0.0, 1.0)
			turn = raised.slerp(_aimed(), u * u)
	elif swing == Swing.STUCK or _held_down > 0.0:
		_held_down = maxf(_held_down - delta, 0.0)
		turn = _aimed()
	else:
		turn = net.global_basis.orthonormalized().slerp(carry, 1.0 - exp(-NET_BACK * delta))
	net.global_basis = turn.orthonormalized()


## The net aimed from his grip at where its hoop lands, its hoop as flat as it goes, the bag up off the ground.
func _aimed() -> Basis:
	var y := (hoop_at() - net.global_position).normalized()
	var z := Vector3.DOWN - y * Vector3.DOWN.dot(y)
	z = z.normalized() if z.length() > 0.01 else Vector3.FORWARD
	return Basis(y.cross(z), y, z)

## Out of the van, in through the gateway at `at`, to stand guard facing `barking`; `at_post`, there at once.
func come_out(at: Vector3, barking: Vector3, at_post := false) -> void:
	looks_to = barking
	set_inside(false)
	out = true
	global_position = POST if at_post else at
	rotation.y = _toward(looks_to)
	_to(State.JOB)


## Not while he's in the van, walking back to his post or resting there after a chase, nor (since 20 Dec 2026) once he's
## given up. (Nor, till 20 Dec 2026, seeing him under the van: since the city's finale's arrival its underside is solid
## to him, dog_van.gd.)
func can_react() -> bool:
	return out and not inside and not returning and rest_left <= 0.0 and not gave_up and not caught_him


## Hunting, he hears nothing: he knows where he is, and the dogs barking behind the gates would stop him every few
## steps. Nor (since 20 Dec 2026) once he's given up.
func hear(at: Vector3, sharp := false) -> void:
	if hunting or gave_up or caught_him:
		return
	super.hear(at, sharp)


## Since 20 Dec 2026, the arrival over (dog_van.gd): after him wherever he is, unless a test holds it off or he's given
## up.
func hunt() -> void:
	if hunt_held_off or gave_up:
		return
	hunting = true


## After stamping at him, caught or lost, or taking back what he dropped (since 19 Dec 2026 straight after the catch,
## with no stamp), he walks back to his post (`returning`). Off his chase, any swing's over.
func _to(to: State) -> void:
	if state in [State.STAMP, State.TAKE] and to not in [State.STAMP, State.TAKE]:
		returning = true
	if to != State.CHASE:
		swing = Swing.NONE
		if ring:
			ring.visible = false
	super._to(to)


## What he's taken back goes in the van.
func took_back(item: Node3D) -> void:
	let_go()
	if is_instance_valid(item):
		item.queue_free()


## To his post, then standing guard there, his torch turning from side to side toward the barking. Since 20 Dec 2026,
## hunting, after him instead (`_hunt`).
func _job(delta: float) -> void:
	if not out:
		return
	if hunting:
		_hunt(delta)
		return
	if gave_up or caught_him:
		_gate(delta)
		return
	if not at(POST):
		eyes.rotation.y = PI
		_go(POST, walk_natural, delta, "walk", 1.0)
		return
	if returning:
		returning = false
		rest_left = REST
	rest_left = maxf(rest_left - delta, 0.0)
	sweep_t += delta
	rotation.y = _toward(looks_to) + SWEEP * sin(TAU * sweep_t / SWEEP_TIME)
	_play("guard")


## Hunting: REST where he is after a chase or his net stuck, then walking along the walkways to where he is, his torch
## ahead; within HUNT_NEAR, still not seeing him, looking about there.
func _hunt(delta: float) -> void:
	if returning:
		returning = false
		rest_left = REST
	if rest_left > 0.0:
		rest_left = maxf(rest_left - delta, 0.0)
		_play("guard")
		return
	eyes.rotation.y = PI
	var him := player.global_position
	if _flat(him - global_position).length() > HUNT_NEAR:
		_go(him, walk_natural, delta, "walk", 1.0)
	else:
		_face(him, delta)
		_play("look_about")


## Given up: his head-scratch, then out to the gateway and into the van; round the corner, waiting; out with his net
## (`pounce`); the net on him; laughing.
func _gate(delta: float) -> void:
	_gate_t += delta
	match gate_step:
		Gate.NONE:
			returning = false
			_gate_to(Gate.SLUMP)
		Gate.SLUMP:
			_play("confused")
			if _gate_t >= SLUMP:
				_gate_to(Gate.TO_VAN)
		Gate.TO_VAN:
			eyes.rotation.y = PI
			if not at(DogVan.OFFICER_IN):
				_go(DogVan.OFFICER_IN, walk_natural, delta, "walk", 1.0)
			else:
				_into_van()
		Gate.WAIT:
			pass
		Gate.POUNCE:
			_pounce_tick(delta)
		Gate.NETTED:
			# The net held down on him, then bending to set the carrier down as it's eased from his hands.
			if _gate_t >= VanTrap.NET_HOLD - VanTrap.SET_EASE:
				_play("bend")
		Gate.LAUGH:
			_face(player.global_position, delta)
			_play("dance")


func _gate_to(to: Gate) -> void:
	gate_step = to
	_gate_t = 0.0


## In the van, out of sight: and from there round the corner, north of the gateway, waiting (out of sight still).
func _into_van() -> void:
	in_van = true
	set_inside(true)
	global_position = HIDE_AT
	_gate_to(Gate.WAIT)


## He's out past the wall's line (van_trap.gd `caught`): out from the corner nearer him, a "!" over him, his net swung
## down on `at` NET_DOWN from now, the ring showing where.
func pounce(at: Vector3) -> void:
	var from := HIDE_AT if absf(at.z - HIDE_AT.z) <= absf(at.z - HIDE_SOUTH.z) else HIDE_SOUTH
	global_position = from
	set_inside(false)
	ring_at = Vector3(at.x, 0.0, at.z)
	var d := _flat(ring_at - global_position)
	if d.length() > 0.05:
		rotation.y = atan2(d.x, d.z)
	swing = Swing.WIND
	swing_t = 0.0
	ring.global_position = ring_at + Vector3(0.0, 0.03, 0.0)
	ring.scale = Vector3.ONE * RING_FROM
	ring.visible = true
	_play("swing", POUNCE_RATE, 0.05, true)
	swing_log.append([tick, "pounce"])
	_gate_to(Gate.POUNCE)


## His swing at the gate, its own clock run POUNCE_RATE as fast, stepping to where its hoop lands on him; down on him,
## he's netted: no startle, and the net held down (`_held_down`) till the carrier (van_trap.gd `netted`).
func _pounce_tick(delta: float) -> void:
	swing_t += delta * POUNCE_RATE
	var d := _flat(ring_at - global_position)
	if d.length() > 0.05:
		rotation.y = atan2(d.x, d.z)
		var to := ring_at - d.normalized() * stand_off()
		to.x = maxf(to.x, STEP_FROM)
		var step := _flat(to - global_position)
		if delta > 0.0:
			velocity = step / delta if step.length() / delta <= POUNCE_STEP else step.normalized() * POUNCE_STEP
	_play("swing", POUNCE_RATE)
	var k := clampf(swing_t / WIND, 0.0, 1.0)
	ring.scale = Vector3.ONE * lerpf(RING_FROM, 1.0, 1.0 - (1.0 - k) * (1.0 - k))
	if swing_t >= WIND - 0.0001:
		ring.visible = false
		swing = Swing.NONE
		_held_down = VanTrap.NET_HOLD
		swing_log.append([tick, "netted"])
		_gate_to(Gate.NETTED)
		if trap and trap.has_method("netted"):
			trap.netted()


## F1's "The gate: open" (dog_van.gd `gate_now`): given up, and in the van round the corner at once.
func gate_now() -> void:
	gave_up = true
	hunting = false
	returning = false
	_to(State.JOB)
	_into_van()


## Shut in (van_trap.gd): he laughs.
func sprung() -> void:
	_gate_to(Gate.LAUGH)


## Which way he faces at his post, the sweep's middle (radians, as `rotation.y`).
func sweep_middle() -> float:
	return _toward(looks_to)


func _toward(point: Vector3) -> float:
	var d := _flat(point - POST)
	return atan2(d.x, d.z) if d.length() > 0.05 else -PI * 0.5


## What he takes back, in his left hand with his torch (town_person.gd's `hold`, on his own rig's hand): his right
## has his net.
func hold(item: Node3D) -> void:
	if _hand == null and model:
		var skeletons := model.find_children("*", "Skeleton3D", true, false)
		if not skeletons.is_empty():
			_hand = BoneAttachment3D.new()
			_hand.bone_name = LEFT_HAND
			skeletons[0].add_child(_hand)
	super.hold(item)


## His torch (its light along his eyes) in his left hand, and his net in his right.
func _props() -> void:
	torch = SpotLight3D.new()
	torch.name = "TorchLight"
	torch.light_color = LENS
	torch.light_energy = 3.0
	torch.spot_range = TORCH_REACH + 1.0
	torch.spot_angle = BEAM * 0.5
	torch.shadow_enabled = false
	# From his hand's height, ahead of him, tipped down to the ground (his eyes look along their -Z, as a spotlight).
	torch.position = Vector3(0.0, -0.4, -0.3)
	torch.rotation.x = -TORCH_TIP
	eyes.add_child(torch)
	var skeletons := model.find_children("*", "Skeleton3D", true, false) if model else []
	if skeletons.is_empty():
		return
	var sk: Skeleton3D = skeletons[0]
	# The torch out of his left fist along its fingers (its bone's +Y), its lens lit: ahead of him and down in his
	# guard, down at his side walking.
	var left := BoneAttachment3D.new()
	left.name = "TorchHand"
	left.bone_name = LEFT_HAND
	sk.add_child(left)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_tube(st, [Vector3(0.0, -0.05, 0.0), Vector3(0.0, 0.15, 0.0), Vector3(0.0, 0.21, 0.0)],
		[0.022, 0.022, 0.034], 8, LowPoly.solid(TORCH_BODY))
	LowPoly.add_tube(st, [Vector3(0.0, 0.212, 0.0), Vector3(0.0, 0.218, 0.0)], [0.03, 0.03], 8, LowPoly.solid(LENS))
	var lamp := MeshInstance3D.new()
	lamp.name = "Torch"
	lamp.mesh = LowPoly.commit(st)
	lamp.position = Vector3(0.0, FIST, 0.0)
	left.add_child(lamp)
	# The net, carried upright, tipped a little forward and out (NET_TIP): its place is where his right fist is (a
	# RemoteTransform3D on it, moving only its place), its turn his own, so his arm's swing carries it along without
	# flinging it about.
	net = MeshInstance3D.new()
	net.name = "Net"
	net.mesh = _net_mesh()
	net.rotation = NET_TIP
	model.add_child(net)
	var right := BoneAttachment3D.new()
	right.name = "NetHand"
	right.bone_name = RIGHT_HAND
	sk.add_child(right)
	var follow := RemoteTransform3D.new()
	follow.name = "NetFollow"
	follow.position = Vector3(0.0, FIST, 0.0)
	follow.update_rotation = false
	follow.update_scale = false
	right.add_child(follow)
	follow.remote_path = follow.get_path_to(net)
	# The ring where his net will land (since 20 Dec 2026), on the ground, not moving with him.
	ring = MeshInstance3D.new()
	ring.name = "NetRing"
	ring.mesh = _ring_mesh()
	ring.top_level = true
	ring.visible = false
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	ring.material_override = mat
	add_child(ring)


## The ring: its line NET_R round, RING_W wide, and a faint fill inside it.
static func _ring_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var line := Color(RING, 0.9)
	var fill := Color(RING, 0.18)
	var n := 40
	for k in n:
		var a := Vector3(sin(TAU * k / n), 0.0, cos(TAU * k / n))
		var b := Vector3(sin(TAU * (k + 1) / n), 0.0, cos(TAU * (k + 1) / n))
		var inner := NET_R - RING_W
		for v: Array in [[a * NET_R, line], [b * NET_R, line], [a * inner, line], [a * inner, line], [b * NET_R, line],
				[b * inner, line], [Vector3.ZERO, fill], [a * inner, fill], [b * inner, fill]]:
			st.set_color(v[1])
			st.add_vertex(v[0])
	return st.commit()


## The net, its grip at its origin, the pole up its +Y: a wooden pole with a dark grip, a wire hoop at its top facing
## ahead (+Z), and a mesh bag hanging back from it (-Z), sagging.
static func _net_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var foot := -NET_GRIP
	var top := NET_POLE - NET_GRIP
	LowPoly.add_tube(st, [Vector3(0.0, foot, 0.0), Vector3(0.0, top, 0.0)], [0.015, 0.015], 6,
		LowPoly.solid(POLE_WOOD))
	LowPoly.add_tube(st, [Vector3(0.0, -GRIP_LONG * 0.5, 0.0), Vector3(0.0, GRIP_LONG * 0.5, 0.0)], [0.019, 0.019], 6,
		LowPoly.solid(GRIP))
	var c := Vector3(0.0, top + HOOP_R, 0.0)
	var hoop: Array = []
	for k in 33:
		var a := TAU * k / 32.0
		hoop.append(c + Vector3(HOOP_R * sin(a), -HOOP_R * cos(a), 0.0))
	for k in 32:
		LowPoly.add_tube(st, [hoop[k], hoop[k + 1]], [0.008, 0.008], 5, LowPoly.solid(HOOP))
	# The bag: a hemisphere of wire behind the hoop, drawn out BAG_DEEP times as deep, its end sagging BAG_SAG.
	var rings := 6
	var sides := 16
	var pts: Array = []
	for r in rings + 1:
		var down := PI * 0.5 * (1.0 - float(r) / rings)
		var deep := cos(down)
		var row: Array = []
		for k in sides + 1:
			var a := TAU * k / sides
			var x := HOOP_R * sin(down) * sin(a) * (1.0 - 0.2 * deep)
			var y := -HOOP_R * sin(down) * cos(a) * (1.0 - 0.2 * deep) - BAG_SAG * pow(deep, 1.6)
			row.append(c + Vector3(x, y, -HOOP_R * BAG_DEEP * deep))
		pts.append(row)
	for r in rings:
		for k in sides:
			LowPoly.add_tube(st, [pts[r][k], pts[r + 1][k]], [0.004, 0.004], 4, LowPoly.solid(MESH))
			if r > 0:
				LowPoly.add_tube(st, [pts[r][k], pts[r][k + 1]], [0.004, 0.004], 4, LowPoly.solid(MESH))
	return LowPoly.commit(st)

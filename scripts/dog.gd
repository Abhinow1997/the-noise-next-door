extends CharacterBody3D
## One of Level 2's three dogs (since 18 Dec 2026; CHANGE-BRIEF.md, "what phase 5 of the city builds, its third piece,
## the dogs in the town"). The canvas: "Three dogs, three senses: the sausage dog's nose, the big dog's ears, the tiny
## dog's eyes. They bark, never bite." The pack (dogs.gd) says when they're loose, when they've cornered him and when
## they go home; what each does while it hunts (HUNT) is its own, by its sense (`doing` says what, for the tests):
##   - **The sausage dog's nose:** it follows his trail (scent.gd) point by point, scurrying (`run`) at its RUN speed.
##     Lost (the trail washed out, broken, gone stale or out of its reach), it sniffs where it is for SNIFF_TIME, picking
##     the trail up from any point within SNIFF_REACH; then it casts about, nose down (`track`), toward the pack's last
##     word of him, picking the trail up as it crosses it. At the trail's head with him there, it has him.
##   - **The big dog's ears:** it goes to the newest noise it's heard (town_folk.gd, as the town's people hear), slow to
##     get going (BIG_ACCEL), and looks about there; with nothing to go on it trots after the sausage dog. No eyes: the
##     fringe is over them. Its one huge bark (BIG_BARK_HEARD) as it sets off after waking.
##   - **The tiny dog's eyes:** a cone as the town's people's (vision_cone.gd), TINY_SIGHT, less while he sneaks, never
##     him hidden. Seeing him, it's after him yapping (a noise YAP_HEARD round every YAP_EVERY), the fastest of them;
##     losing him, it runs to where it last saw him and looks about; otherwise it trots after the sausage dog.
##   - **Out of reach:** a dog can't get at him up off the ground past its REACH_UP (the tiny dog "can't reach 0.6 m up",
##     the canvas), climbing a tree or past a wall; near him then, it bays: barks up the trunk (`bark_up`) at a tree,
##     barks (`bark`) at anything else. The others come to a bay.
##   - **Touching him** (`touches()`): its capsule, lying along its body (the sheet's sizes), within his and its reach,
##     the same side of any wall. The pack corners him then.
##   - **The wrong tree** (since 18 Dec 2026; CHANGE-BRIEF.md, "what phase 5 of the city builds, its fourth piece, the
##     wrong tree"): a scent ring (scent.gd) is the strongest scent. The sausage dog, hunting, smells one RING_SMELL from
##     its tree and is sure he's up it: it barks up it (`_bay_up`), whether he's there or not. The others come to a bay
##     at a tree and bark up it too, each its own side of the trunk (SPREAD), unless their own sense has him elsewhere.
##     Fooled (the pack's, `treed()`), it stays barking up that tree (TREED).
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "task 7, two dogs shut in the yards"): the big dog, its ears and the wrong tree
## are gone. Asleep, either dog hearing a noise wakes the pack (dogs.gd `heard_asleep`); shut in a yard by its gate
## (dog_trap.gd, dogs.gd `shut_in`), it stays behind the gate barking at it (SHUT). The tiny dog with nothing to go on
## and the sausage dog shut in trots home and looks about there.
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "a dog that catches him snaps, he bolts, and the chase goes on"): touching him,
## it snaps and yaps (BARK) for SNAP_BARK where it stands, facing him, as he leaps away, then it hunts again; nobody
## trots home (HOME is gone). The tiny dog's cone is drawn fainter (CONE_FAINT) and only as far as it sees him in the
## dark, never the half again the town's light gives it (its sight in light is as it was).
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "the dogs keep to the houses' lane and the park"): wherever it's going is kept on
## the pack's patch (dogs.gd `on_patch`, in `_go`). With him off it, it barks after him at the patch's edge (EDGE), then
## trots home to where it lies and lies down (HOME, then REST), till a noise wakes the pack.
## Each dog is placed only here, and its AnimationPlayer played only here (`_play`), as Level 2's C16 has it.

const VisionCone := preload("res://scripts/vision_cone.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")

enum State { REST, WAKE, HUNT, BARK, WAIT, EDGE, HOME, SHUT }

## Each dog's: its rig; its speeds (m/s) running, trotting (home, and after the sausage dog) and casting about nose down
## (the sausage dog's); its
## clips' own speeds at their rate (animate_dogs.py, measured from planted paws); its capsule (the sheet's: its radius,
## and half the length of its middle line); how high up it can get at him; how far its bark is heard; how far ahead of
## its middle a trunk's face is as it barks up it, and how high its front paws are on it at least (animate_dogs.py
## `bark_up`); how wide its body is against walls (the tiny dog's fluff is softer than its capsule); its height; whether
## it fits through the lots' squeezes.
const KINDS := {
	"sausage": {"rig": "res://assets/characters/dog_sausage.glb", "run": 2.2, "trot": 1.5, "cast": 0.6,
		"natural": {"walk": 0.47, "run": 1.08, "track": 0.29}, "radius": 0.125, "half": 0.225, "reach_up": 0.6,
		"bark_heard": 10.0, "trunk_face": 0.199, "paws_up": 0.48, "body": 0.125, "high": 0.44, "small": true},
	"tiny": {"rig": "res://assets/characters/dog_tiny.glb", "run": 3.6, "trot": 1.6, "cast": 0.5,
		"natural": {"walk": 0.31, "run": 1.08, "track": 0.20}, "radius": 0.1, "half": 0.075, "reach_up": 0.6,
		"bark_heard": 10.0, "trunk_face": 0.095, "paws_up": 0.21, "body": 0.06, "high": 0.34, "small": true},
}

## The tiny dog's eyes: how far it sees him and how wide; times SNEAK_SIGHT while he sneaks (as the people's); where its
## eyes are.
const TINY_SIGHT := 6.0
const TINY_ANGLE := 120.0
const SNEAK_SIGHT := 0.55
const TINY_EYES := Vector3(0, 0.28, 0.12)
## Its yaps while it sees him: one every YAP_EVERY, heard YAP_HEARD round (the canvas's 10 m).
const YAP_EVERY := 0.5
const YAP_HEARD := 10.0
## How fast it gets going (m/s each second).
const ACCEL := 10.0
## The sausage dog's nose: how near a trail point it has to be to have reached it; how far round it finds the trail
## sniffing; how long it sniffs before it casts about.
const TRAIL_NEAR := 0.35
const SNIFF_REACH := 1.5
const SNIFF_TIME := 2.0
## Looking about where it last saw him or heard something.
const LOOK_FOR := 2.0
## Casting about: further than this from the pack's word of him it trots there, nearer it goes nose down.
const CAST_NEAR := 4.0
## Trotting after the sausage dog: how far behind it keeps, and past how far it runs.
const FOLLOW_GAP := 1.2
const FOLLOW_RUN := 3.0
## A town tree's trunk as town.gd draws it: its radius at its foot (times its "r0") and how high up it's narrowed to "r0".
const TRUNK_FLARE := 1.15
const FLARE_UP := 1.4
## How far round him a dog that can't get at him bays, and how near a trunk he is for it to bark up the tree.
const BAY_NEAR := 1.5
const AT_TREE := 1.2
## Up off the ground, a dog jumping up at him reaches this much further.
const LEAN := 0.35
## His capsule (player.gd `_ready`): its radius, half its middle line and how far its middle is behind him, each times
## his size.
const HIS_RADIUS := 0.2
const HIS_HALF := 0.2
const HIS_BACK := 0.04
## Turning, and short of where it's going how near is there.
const GO_TURN := 12.0
const ARRIVE := 0.15
## A path that ends this much short of where it's going can't get there.
const SHORT := 0.5
## Barking up a tree with another dog there: how far round the trunk from it it stands (radians).
const SPREAD := 0.9
## The lots' squeezes are on this navigation layer, for the two small dogs only (dogs.gd's links).
const SMALL_WAY := 2
## Shut in a yard: how near the spot behind its gate it stands.
const SHUT_NEAR := 0.2
## Caught him: how long it stands barking at him, his head start, before it's after him again.
const SNAP_BARK := 1.5
## Home where it lies, the longest it turns to the way it lies before it lies down.
const HOME_TURN_MOST := 1.0
## The tiny dog's cone on the ground: how much of the town's people's strength it's drawn at.
const CONE_FAINT := 0.5

## Set before it's added.
var kind := "sausage"
var pack: Node
var player: Node3D
var scent: Node
## Where it lies or sits before the hunt, which way it faces then, and its clip there.
var rest_at := Vector3.ZERO
var rest_facing := 0.0
var rest_clip := "sleep"

var state := State.REST
## What it's doing while it hunts: "follow", "sniff", "cast", "chase", "seek", "look", "tag", "bay"; "" otherwise.
var doing := ""
var model: Node3D
var anim: AnimationPlayer
var eyes: VisionCone
## The town's light (town_light.gd), found once it's there.
var _light: Node
var spec: Dictionary
## The trail point it's on (the sausage dog), -1 lost.
var follow_id := -1
## Where it last saw him (the tiny dog), and when; INF none.
var lead := Vector3.INF
## How many yaps and barks it's made (for the tests).
var barks := 0
## Where it bays from and at, while it does.
var bay_from := Vector3.INF
## The tree it's barking up, while it does ({} otherwise).
var bay_tree := {}

var _t := 0.0
var _clock := 0.0
var _shape: CollisionShape3D
var _path := PackedVector3Array()
var _path_i := 0
var _path_to := Vector3.INF
var _path_age := 0.0
var _speed_now := 0.0
var _yap_t := 0.0
## Shut in (SHUT): where it stands behind the gate, and the gate it barks at.
var _edge_spot := Vector3.INF
var _edge_barked := 0.0
var _shut_at := Vector3.INF
var _shut_gate := Vector3.INF


func _ready() -> void:
	spec = KINDS[kind]
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	# Solid to nothing, so he and the people walk through them, and they through each other; they run into walls and
	# fences, and the big dog into the squeezes too.
	collision_layer = 0
	collision_mask = 1 | ChaseLane.BARRIER_LAYER | (0 if spec.small else ChaseLane.GAP_LAYER)
	model = (load(spec.rig) as PackedScene).instantiate()
	add_child(model)
	var players := model.find_children("*", "AnimationPlayer", true, false)
	anim = null if players.is_empty() else players[0]
	_shape = CollisionShape3D.new()
	var body := CylinderShape3D.new()
	body.radius = spec.body
	body.height = spec.high
	_shape.shape = body
	_shape.position = Vector3(0, spec.high * 0.5, 0)
	add_child(_shape)
	# He doesn't stop them, nor they him: touching him is the pack's to decide (`touches()`).
	if player is CollisionObject3D:
		add_collision_exception_with(player)
	if kind == "tiny":
		eyes = VisionCone.new()
		eyes.reach = TINY_SIGHT
		eyes.angle = TINY_ANGLE
		eyes.position = TINY_EYES
		# The cone looks along its -Z; the dogs face +Z.
		eyes.rotation.y = PI
		eyes.target = player
		eyes.blind = true
		add_child(eyes)
		eyes.show_on_ground(false)
		# Fainter than the town's people's (vision_cone.gd WATCHING, SEEING), on its own material.
		var look := eyes.material()
		if look:
			for colour: Array in [["watch_color", VisionCone.WATCHING], ["alarm_color", VisionCone.SEEING]]:
				var c: Color = colour[1]
				look.set_shader_parameter(colour[0], Color(c.r, c.g, c.b, c.a * CONE_FAINT))
	global_position = rest_at
	rotation.y = rest_facing
	_play(rest_clip, 1.0, 0.0)


## How much further the tiny dog sees him where he stands: the town's light (town_light.gd `sight_scale()`), or 1.
func _lit() -> float:
	if _light == null or not is_instance_valid(_light):
		_light = get_tree().get_first_node_in_group("town_light")
	return _light.sight_scale() if _light else 1.0


func _physics_process(delta: float) -> void:
	_t += delta
	_clock += delta
	velocity = Vector3.ZERO
	bay_from = Vector3.INF
	bay_tree = {}
	if eyes:
		var looking := state == State.HUNT
		eyes.blind = not looking
		eyes.show_on_ground(looking)
		# Since 19 Dec 2026, half as far again with him standing in the town's light (town_light.gd).
		var dark_reach := TINY_SIGHT * (SNEAK_SIGHT if player.get("sneaking") == true else 1.0)
		eyes.reach = dark_reach * _lit()
		# Since 19 Dec 2026, drawn only as far as it sees him in the dark: lit, its cone covered the screen.
		eyes.held_length = dark_reach
	match state:
		State.REST:
			_play(rest_clip)
		State.WAKE:
			_wake()
		State.HUNT:
			match kind:
				"sausage":
					_nose(delta)
				"tiny":
					_eyes(delta)
		State.BARK:
			# It's caught him: barking at him where it stands, his head start, then after him again.
			doing = "snap"
			_face(player.global_position, delta)
			_play("bark")
			if _t >= SNAP_BARK:
				hunt()
		State.WAIT:
			doing = ""
			_face(player.global_position, delta)
			_play("idle")
		State.EDGE:
			# He's off their patch: to its edge nearest him, then barking after him there.
			doing = "edge"
			if _edge_barked >= pack.EDGE_BARK or _t >= pack.EDGE_MOST:
				go_rest()
			elif _flat(_edge_spot - global_position).length() > ARRIVE + 0.1:
				_go(_edge_spot, spec.run, delta, "run")
			else:
				_face(player.global_position, delta)
				_play("bark")
				_edge_barked += delta
				_yap_t -= delta
				if _yap_t <= 0.0:
					_yap_t = _clip_length("bark")
					_bark(spec.bark_heard)
		State.HOME:
			# Home to where it lies, then turned the way it lies, and down.
			doing = "home"
			if _flat(rest_at - global_position).length() > ARRIVE + 0.05:
				_go(rest_at, spec.trot, delta, _gait(spec.trot))
			else:
				var lie := global_position + Vector3(sin(rest_facing), 0.0, cos(rest_facing))
				_face(lie, delta)
				_play("idle")
				if absf(angle_difference(rotation.y, rest_facing)) < 0.05 or _t > HOME_TURN_MOST:
					_to(State.REST)
		State.SHUT:
			# Shut in a yard: to its spot behind the gate, then barking at the gate, for good.
			doing = ""
			if _flat(_shut_at - global_position).length() > SHUT_NEAR:
				_go(_shut_at, spec.trot, delta, _gait(spec.trot), ACCEL, SHUT_NEAR * 0.5)
			else:
				_face(_shut_gate, delta)
				_play("bark")
				_yap_t -= delta
				if _yap_t <= 0.0:
					_yap_t = _clip_length("bark")
					_bark(spec.bark_heard)
	move_and_slide()
	global_position.y = 0.0


# --- What the pack tells it -------------------------------------------------------------------------------------------

## Loose: the sausage dog gets up (`wake`), the tiny dog's straight off.
func loose() -> void:
	if state != State.REST:
		return
	if rest_clip == "sleep":
		_to(State.WAKE)
	else:
		hunt()


## After him, by its sense, from where it is.
func hunt() -> void:
	_to(State.HUNT)
	follow_id = -1
	lead = pack.word if kind != "sausage" else Vector3.INF
	doing = "sniff" if kind == "sausage" else ("seek" if lead != Vector3.INF else "tag")


## He's off their patch (the pack's `_edge`, each tick): to `spot`, on its edge, barking after him there.
func edge_at(spot: Vector3) -> void:
	_edge_spot = Vector3(spot.x, 0.0, spot.z)
	if state != State.EDGE:
		_yap_t = 0.0
		_edge_barked = 0.0
		_to(State.EDGE)


## Home to where it lies, and down there, asleep (once it's barked after him at its patch's edge).
func go_rest() -> void:
	_to(State.HOME)


## It's caught him (the pack's `_snap`): barking at him where it stands SNAP_BARK, then after him again.
func snap_at() -> void:
	_to(State.BARK)


func wait_here() -> void:
	_to(State.WAIT)


## Shut in a yard (dog_trap.gd): to `spot` behind its gate, then barking at the gate (`gate`) from now on.
func shut(spot: Vector3, gate: Vector3) -> void:
	_shut_at = Vector3(spot.x, 0.0, spot.z)
	_shut_gate = Vector3(gate.x, 0.0, gate.z)
	_yap_t = 0.0
	if eyes:
		eyes.blind = true
	_to(State.SHUT)


## A noise heard at `at` (town_folk.gd `noise`): asleep, it wakes the pack (dogs.gd `heard_asleep`). Awake, neither acts
## on noises: the sausage dog goes by its nose, the tiny dog by its eyes.
func hear(at: Vector3, _sharp := false) -> void:
	if state == State.REST or state == State.HOME:
		pack.heard_asleep(at)
		pack.heard_going_home(at)


# --- Getting up ------------------------------------------------------------------------------------------------------

func _wake() -> void:
	if _t < _clip_length("wake"):
		_play("wake", 1.0, 0.1)
		return
	hunt()


# --- The sausage dog's nose -------------------------------------------------------------------------------------------

func _nose(delta: float) -> void:
	if _bay_if_near(delta):
		return
	if follow_id >= 0 and not scent.has(follow_id):
		follow_id = -1
		_lost()
	# His trail off the pack's patch is no use to it: lost there, as at the water.
	if follow_id >= 0 and not pack.in_patch(scent.at(follow_id)):
		follow_id = -1
		_lost()
	if follow_id < 0:
		var found: int = scent.newest_near(global_position, SNIFF_REACH)
		if found >= 0 and pack.in_patch(scent.at(found)):
			follow_id = found
			doing = "follow"
	if follow_id >= 0:
		var point: Vector3 = scent.at(follow_id)
		if _flat(point - global_position).length() <= TRAIL_NEAR:
			var next: int = scent.after(follow_id)
			if next >= 0:
				follow_id = next
				point = scent.at(follow_id)
			elif follow_id != scent.head():
				# The trail breaks here (washed out, or started afresh past the water).
				follow_id = -1
				_lost()
				_sniff(delta)
				return
			else:
				# At its head and he isn't here: he's moved on, and it'll be laid on ahead.
				doing = "follow"
				_speed_now = 0.0
				_play("sniff")
				return
		doing = "follow"
		if _go(point, spec.run, delta, "run"):
			# Can't get to it (past a wall or a fence it can't get through): it bays there.
			_bay(delta)
		return
	if doing == "sniff" and _t < SNIFF_TIME:
		_sniff(delta)
		return
	# Casting about, nose down, toward the pack's last word of him.
	var word: Vector3 = pack.word
	if pack.bay_at != Vector3.INF:
		word = pack.bay_at
	if word == Vector3.INF or _flat(word - global_position).length() <= ARRIVE + 0.2:
		doing = "sniff"
		_play("sniff")
		return
	doing = "cast"
	if _flat(word - global_position).length() > CAST_NEAR:
		_go(word, spec.trot, delta, _gait(spec.trot))
	else:
		_go(word, spec.cast, delta, "track")


func _lost() -> void:
	doing = "sniff"
	_t = 0.0


func _sniff(_delta: float) -> void:
	doing = "sniff"
	_play("sniff")


# --- The tiny dog's eyes ----------------------------------------------------------------------------------------------

func _eyes(delta: float) -> void:
	if eyes.seeing:
		# Where its eyes saw him (this tick's, or the last's).
		lead = eyes.seen_at
		pack.tell(lead)
		_yap_t -= delta
		if _yap_t <= 0.0:
			_yap_t = YAP_EVERY
			_bark(YAP_HEARD)
		if _bay_if_near(delta):
			return
		doing = "chase"
		if _go(lead, spec.run, delta, "run", ACCEL, -1.0):
			_bay(delta)
		return
	_yap_t = 0.0
	if _bay_if_near(delta):
		return
	if lead != Vector3.INF and doing in ["chase", "seek", "tag", ""]:
		doing = "seek"
		if _flat(lead - global_position).length() <= ARRIVE + 0.3 or _go(lead, spec.run, delta, "run"):
			lead = Vector3.INF
			doing = "look"
			_t = 0.0
		return
	if doing == "look" and _t < LOOK_FOR:
		_play("sniff")
		return
	_tag_along(delta)


# --- Shared -----------------------------------------------------------------------------------------------------------

## Trotting after the sausage dog, FOLLOW_GAP behind it; or to a bay, barking up the tree if it's at one.
func _tag_along(delta: float) -> void:
	if not pack.bay_tree.is_empty():
		_bay_up(pack.bay_tree, delta, spec.run, pack.bay_real)
		return
	if pack.bay_at != Vector3.INF:
		doing = "tag"
		_go(pack.bay_at, spec.run, delta, "run", ACCEL, BAY_NEAR * 0.6)
		return
	doing = "tag"
	var leader: Node3D = pack.sausage
	if leader.state == State.SHUT:
		# Its leader shut in: home, and looking about there.
		if _flat(pack.HOMES[kind] - global_position).length() > ARRIVE + 0.05:
			_go(pack.HOMES[kind], spec.trot, delta, _gait(spec.trot))
		else:
			doing = "look"
			_play("sniff")
		return
	var gap := _flat(leader.global_position - global_position).length()
	if gap <= FOLLOW_GAP:
		_face(leader.global_position, delta)
		_play("idle")
		_speed_now = 0.0
		return
	var speed: float = spec.run if gap > FOLLOW_RUN else spec.trot
	_go(leader.global_position, speed, delta, _gait(speed), ACCEL, FOLLOW_GAP)


## True (and baying) if he's within BAY_NEAR and it can't get at him: up off the ground past its reach, or up a tree.
## Nothing to bay at while he's hidden.
func _bay_if_near(delta: float) -> bool:
	if VisionCone.hidden(player) and player.get("on_limb") != true:
		return false
	var him := player.global_position
	if _flat(him - global_position).length() > BAY_NEAR + spec.half + spec.radius:
		return false
	if not (him.y > spec.reach_up or player.get("climbing") == true or player.get("on_limb") == true):
		return false
	# The others can't see or smell him up there either: only the one that's under him knows.
	_bay(delta)
	return true


## Baying where it is at him: up the trunk at a tree he's up (standing its trunk's face off it), at him at anything
## else.
func _bay(delta: float) -> void:
	var tree: Dictionary = pack.tree_near(player.global_position, AT_TREE)
	if not tree.is_empty():
		_bay_up(tree, delta, spec.trot, true)
		return
	doing = "bay"
	_face(player.global_position, delta)
	_play("bark")
	_bayed(delta, true)


## Barking up `tree`, whether he's up it (`real`) or not: to its own side of the trunk at `speed` (trotting once it's
## near), its front paws on the trunk's face, then `bark_up`.
func _bay_up(tree: Dictionary, delta: float, speed: float, real := false) -> void:
	doing = "bay"
	bay_tree = tree
	var base: Vector3 = tree.base
	base.y = 0.0
	var off := _flat(global_position - base)
	var a := atan2(off.z, off.x) if off.length() > 0.05 else PI / 2.0
	a = _spread(tree, base, a)
	var stand: Vector3 = base + Vector3(cos(a), 0.0, sin(a)) * stand_off(tree)
	var far := _flat(stand - global_position).length()
	if far > 0.06:
		var pace: float = speed if far > FOLLOW_RUN else spec.trot
		if not _go(stand, pace, delta, _gait(pace), ACCEL, 0.0):
			return
	_face(base, delta)
	_play("bark_up")
	_bayed(delta, real)


## Round the trunk from the other dog already standing there barking up the same tree: SPREAD from it, the sausage dog
## one way, the tiny dog the other. The one that was there first stays.
func _spread(tree: Dictionary, base: Vector3, a: float) -> float:
	var way := -1.0 if kind == "tiny" else 1.0
	for other: Node3D in pack.dogs:
		if other == self or other.bay_tree != tree or other.bay_from == Vector3.INF:
			continue
		var o := _flat(other.global_position - base)
		if o.length() < 0.05:
			continue
		var ao := atan2(o.z, o.x)
		if absf(angle_difference(ao, a)) < SPREAD - 0.05:
			a = ao + SPREAD * way
	return a


## Baying this tick: the pack told, its bark every bark clip's length.
func _bayed(delta: float, real: bool) -> void:
	bay_from = global_position
	pack.bayed(global_position, bay_tree, real)
	_yap_t -= delta
	if _yap_t <= 0.0:
		_yap_t = _clip_length("bark")
		_bark(spec.bark_heard)


## How far from a tree's middle it stands to bark up it: its front paws on the trunk's face, the trunk as wide as it's
## drawn where they are (its foot flares).
func stand_off(tree: Dictionary) -> float:
	var r0: float = tree.r0
	var up := clampf(float(spec.paws_up) / FLARE_UP, 0.0, 1.0)
	return r0 * lerpf(TRUNK_FLARE, 1.0, up) + float(spec.trunk_face)


## A bark (or a yap) heard `radius` round, from where it is.
func _bark(radius: float) -> void:
	barks += 1
	pack.noise(self, radius)


## True if it touches him: its capsule within reach of his (and up to its REACH_UP), with no wall between.
func touches() -> bool:
	if player.call("is_hopping") or player.get("resting") == true or player.get("climbing") == true \
			or player.get("crawling") == true or player.get("knocked") == true or VisionCone.hidden(player):
		return false
	var feet := player.global_position.y
	if feet > spec.reach_up:
		return false
	var size: float = player.get("size")
	var his_fwd: Vector3 = -player.global_basis.z
	his_fwd.y = 0.0
	his_fwd = his_fwd.normalized() if his_fwd.length() > 0.01 else Vector3(0, 0, -1)
	var his_mid := _flat(player.global_position) - his_fwd * HIS_BACK * size
	var my_fwd := Vector3(sin(rotation.y), 0.0, cos(rotation.y))
	var my_mid := _flat(global_position)
	var apart := _segments(my_mid - my_fwd * spec.half, my_mid + my_fwd * spec.half,
		his_mid - his_fwd * HIS_HALF * size, his_mid + his_fwd * HIS_HALF * size)
	var lean := LEAN if feet > 0.1 else 0.0
	if apart > spec.radius + HIS_RADIUS * size + lean:
		return false
	var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.15,
		player.global_position + Vector3.UP * 0.15, 1 | ChaseLane.BARRIER_LAYER | ChaseLane.GAP_LAYER,
		[player.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


## The level distance between segments a0-a1 and b0-b1.
static func _segments(a0: Vector3, a1: Vector3, b0: Vector3, b1: Vector3) -> float:
	var best := INF
	for pair: Array in [[a0, b0, b1], [a1, b0, b1], [b0, a0, a1], [b1, a0, a1]]:
		best = minf(best, _to_segment(pair[0], pair[1], pair[2]))
	# Crossing.
	var d1 := a1 - a0
	var d2 := b1 - b0
	var den := d1.x * d2.z - d1.z * d2.x
	if absf(den) > 1e-9:
		var w := b0 - a0
		var s := (w.x * d2.z - w.z * d2.x) / den
		var u := (w.x * d1.z - w.z * d1.x) / den
		if s >= 0.0 and s <= 1.0 and u >= 0.0 and u <= 1.0:
			return 0.0
	return best


static func _to_segment(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var t := 0.0 if ab.length_squared() < 1e-9 else clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return _flat(p - (a + ab * t)).length()


func _to(to: State) -> void:
	state = to
	_t = 0.0
	_path_to = Vector3.INF
	_speed_now = 0.0 if to != State.HUNT else _speed_now


## Going toward `to` along the town's walkways (the small dogs through the lots' squeezes too), as the town's people go
## (town_person.gd `_go`), at up to `speed`, getting going at `accel`, slowing to stop within `arrive` (or not, below 0),
## playing `clip` at its own speed's rate. True if it's at the end of a path that can't get there (SHORT of it).
func _go(to: Vector3, speed: float, delta: float, clip: String, accel := ACCEL, arrive := ARRIVE) -> bool:
	# Never off the pack's patch: wherever it's going is kept on it.
	to = pack.on_patch(to)
	to.y = 0.0
	var natural: float = spec.natural[clip]
	_path_age += delta
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) == 0:
		# The walkways aren't ready yet (the level's first tick).
		_play("idle")
		return false
	# Not while it's off the walkways, crossing a squeeze: a path from there would take it back to the squeeze's start.
	var off := _flat(NavigationServer3D.map_get_closest_point(map, global_position) - global_position).length() > 0.1
	if (_flat(to - _path_to).length() > 0.3 or _path_age > 0.5) and not (off and _path_i < _path.size()):
		_path = NavigationServer3D.map_get_path(map, global_position, to, true, 1 | (SMALL_WAY if spec.small else 0))
		_path_to = to
		_path_i = 0
		_path_age = 0.0
	var end := to if _path.is_empty() else _path[_path.size() - 1]
	var stuck := _flat(end - to).length() > SHORT
	var goal := end if stuck else to
	var to_goal := _flat(goal - global_position).length()
	if to_goal <= maxf(arrive, 0.05):
		_speed_now = 0.0
		_play("idle")
		return stuck
	while _path_i < _path.size() and _flat(_path[_path_i] - global_position).length() < 0.25:
		_path_i += 1
	var next: Vector3 = goal if _path_i >= _path.size() else _path[_path_i]
	var d := _flat(next - global_position)
	if d.length() < 0.01:
		_play("idle")
		return stuck
	var want := atan2(d.x, d.z)
	rotation.y = rotate_toward(rotation.y, want, GO_TURN * delta)
	var top := speed * clampf(1.0 - absf(angle_difference(rotation.y, want)) / 1.75, 0.0, 1.0)
	if arrive >= 0.0:
		top = minf(top, sqrt(0.16 * speed * speed + 2.0 * accel * maxf(to_goal - arrive, 0.0)))
	_speed_now = move_toward(_speed_now, top, (accel if top > _speed_now else ACCEL * 1.5) * delta)
	velocity = Vector3(sin(rotation.y), 0.0, cos(rotation.y)) * minf(_speed_now, to_goal / delta)
	_play(clip, maxf(_speed_now, 0.45 * speed) / natural)
	return false


## Its clip at `speed`: walking up to twice its walk's own speed, running past that.
func _gait(speed: float) -> String:
	return "walk" if speed <= 2.0 * float(spec.natural.walk) else "run"


## Put at `at` facing `facing` (the pack's start, and a test setting a scene), its path forgotten.
func put(at: Vector3, facing: float) -> void:
	global_position = Vector3(at.x, 0.0, at.z)
	rotation.y = facing
	velocity = Vector3.ZERO
	_speed_now = 0.0
	_path_to = Vector3.INF
	_path = PackedVector3Array()


func _face(point: Vector3, delta: float) -> void:
	var d := _flat(point - global_position)
	if d.length() > 0.05:
		rotation.y = rotate_toward(rotation.y, atan2(d.x, d.z), GO_TURN * 0.6 * delta)
	_speed_now = 0.0


## Plays `clip` at `rate`, unless it's what it's playing already (`wake` once holds its last pose till another).
func _play(clip: String, rate := 1.0, blend := 0.2) -> void:
	if anim == null or not anim.has_animation(clip):
		return
	if anim.assigned_animation != clip:
		anim.play(clip, blend)
	anim.speed_scale = rate


func _clip_length(clip: String) -> float:
	if anim == null or not anim.has_animation(clip):
		return 1.0
	return anim.get_animation(clip).length


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)

extends SkeletonModifier3D
## The rigged raccoon reaching down to take something in his jaws, and letting go of it, laid over
## whatever animation is playing (raccoon_model.gd `reach`, from player.gd's grab and drop). The
## author, 26 Nov 2026, on picking things up: "make it feel the items grabed need to natural motion
## at this current version it feels very harsh and clunky". Before, E put the thing straight in his
## mouth on the tick it was pressed, and he didn't move.
##   - He leans forward onto his front legs, pivoting on his hind paws, which stay where they are;
##     his back and chest bow, his neck stretches down and his head turns to it, so his mouth meets
##     it where it lies (`target`, in the skeleton's space). A few passes down the chain (CCD) find
##     the reach, each part turning only so far from its pose (LIMIT), and `amount` shows it, from
##     his pose (0) to the reach (1).
##   - The lean, his back and his chest only bow (about his side axis); his neck and head turn any
##     way, so he reaches for something beside him too.
##   - Something further off than he can reach from where he stands, he gets down to as far out as he
##     can (REACH_SPAN); it comes the rest of the way to his jaws (player.gd GRAB_PULL).
##   - His front paws stay where the animation put them: the eating IK (raccoon_model.gd) reaches
##     for targets set here, his elbows bending back as he leans onto them.
##   - His eyes narrow as his jaws close on it (SQUINT), and `toss` lifts his chin a little once
##     he's got it.
## Angles are in radians.

## The chain his mouth is brought down by: the lean on his hind paws ("lean", which turns his pelvis
## about them), then his back to his head; and the ones that only bow.
const CHAIN := ["lean", "spine", "chest", "neck", "head"]
const BOW_ONLY := ["lean", "spine", "chest"]
## How far each may turn from its pose (the lean only ever forward), and how much of the turn that
## would bring his mouth to the target each takes in a pass: some from the lean and his back, most
## from his neck and head.
const LIMIT := {"lean": 0.2, "spine": 0.12, "chest": 0.3, "neck": 0.8, "head": 0.85}
const GIVE := {"lean": 0.35, "spine": 0.15, "chest": 0.3, "neck": 0.55, "head": 0.85}
const PASSES := 6
## How far his mouth reaches from his hind paws, of how far it is in his pose: short of straight.
const REACH_SPAN := 0.97
## His chin's toss once he has it (nose up), and how far his eyes narrow at full reach (1 = open).
const TOSS := 0.16
const SQUINT := 0.55
## Where each front elbow is pointed while his paws stay put: back from it and out (m, model scale 1).
const ELBOW_BACK := 0.15
const ELBOW_OUT := 0.03

## 0..1: how far he reaches for `target` (raccoon_model.gd, from player.gd's, drawn between ticks).
var amount := 0.0
## 0..1: his chin's toss once he has it.
var toss := 0.0
## Where his mouth reaches for, in the skeleton's space.
var target := Vector3.ZERO
## The eating IK's paw targets and elbow poles, left then right (raccoon_model.gd's, shared with
## raccoon_eat.gd: he never eats and grabs at once).
var targets: Array[Node3D] = []
var poles: Array[Node3D] = []
## After the IK, keeps his front paws flat (raccoon_model.gd makes it).
var flat: PawsFlat

var _up := Vector3.UP
var _forward := Vector3.BACK
var _scale := 1.0
var _mouth := Vector3.ZERO
var _bones := {}


## His up and forward axes in the skeleton's space, metres in the skeleton per metre at model
## scale 1, and his mouth in his head bone's space (as raccoon_eat.gd's).
func setup(up: Vector3, forward: Vector3, scale_: float, mouth: Vector3) -> void:
	_up = up.normalized()
	_forward = (forward - _up * forward.dot(_up)).normalized()
	_scale = scale_
	_mouth = mouth


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or (amount <= 0.0 and toss <= 0.0):
		return
	if _bones.is_empty():
		for name: String in ["pelvis", "spine", "chest", "neck", "head", "eye.L", "eye.R", "upperarm.L",
				"upperarm.R", "forearm.L", "forearm.R", "hand.L", "hand.R", "foot.L", "foot.R"]:
			_bones[name] = sk.find_bone(name)
	for bone: int in _bones.values():
		if bone < 0:
			return
	# His side axis, turned so that a positive turn about it pitches him nose down.
	var side := _up.cross(_forward).normalized()
	if (Basis(side, 0.1) * _forward).dot(_up) > 0.0:
		side = -side
	# His paws and elbows as the animation has them, before he leans.
	var paws: Array[Vector3] = []
	var paw_turns: Array[Basis] = []
	var elbows: Array[Vector3] = []
	for s: String in ["L", "R"]:
		var hand := sk.get_bone_global_pose(_bones["hand." + s])
		paws.append(hand.origin)
		paw_turns.append(hand.basis.orthonormalized())
		elbows.append(sk.get_bone_global_pose(_bones["forearm." + s]).origin)
	var out := (sk.get_bone_global_pose(_bones["upperarm.L"]).origin
		- sk.get_bone_global_pose(_bones["upperarm.R"]).origin)
	out = (out - _up * out.dot(_up)).normalized()
	if amount > 0.0:
		_reach(sk, side)
	if toss > 0.0:
		_turn(sk, _bones.head, side, -TOSS * toss)
	# Eyes narrowing as his jaws close on it.
	var squint := lerpf(1.0, SQUINT, smoothstep(0.6, 1.0, amount))
	if squint < 1.0:
		for name: String in ["eye.L", "eye.R"]:
			var s := sk.get_bone_pose_scale(_bones[name])
			sk.set_bone_pose_scale(_bones[name], Vector3(s.x, s.y * squint, s.z))
	# His front paws held where they were: the IK reaches for them, elbows back and a little out; then
	# `flat` turns them back flat on the ground, as they were.
	if targets.size() < 2 or poles.size() < 2:
		return
	for i in 2:
		var away := out if i == 0 else -out
		targets[i].position = paws[i]
		poles[i].position = elbows[i] + (-_forward * ELBOW_BACK + away * ELBOW_OUT) * _scale
	if flat:
		flat.paws = paw_turns


## Runs after the eating IK: turns his front paws back the way they faced before he leaned (`paws`, in
## the skeleton's space), so they stay flat on the ground while his elbows bend. raccoon_model.gd sets
## `amount`.
class PawsFlat extends SkeletonModifier3D:
	var amount := 0.0
	var paws: Array[Basis] = []
	var _hands := PackedInt32Array()

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		if sk == null or amount <= 0.0 or paws.size() < 2:
			return
		if _hands.is_empty():
			_hands = PackedInt32Array([sk.find_bone("hand.L"), sk.find_bone("hand.R")])
		for i in 2:
			var hand := _hands[i]
			var parent := sk.get_bone_parent(hand)
			if hand < 0 or parent < 0:
				continue
			var frame := sk.get_bone_global_pose(parent).basis.orthonormalized()
			var want := (frame.inverse() * paws[i]).get_rotation_quaternion()
			sk.set_bone_pose_rotation(hand, sk.get_bone_pose_rotation(hand).slerp(want, amount))


## The mouth, in the skeleton's space, as the skeleton is posed now.
func _mouth_point(sk: Skeleton3D) -> Vector3:
	return sk.get_bone_global_pose(_bones.head) * _mouth


## Between his hind paws, which he leans forward on.
func _hind(sk: Skeleton3D) -> Vector3:
	return (sk.get_bone_global_pose(_bones["foot.L"]).origin + sk.get_bone_global_pose(_bones["foot.R"]).origin) * 0.5


## Brings his mouth down to `target`: a few passes from the lean to his head, each part turning toward
## it by its GIVE and no further than its LIMIT from its pose; then shows `amount` of that, each part
## way from its pose to its reach.
func _reach(sk: Skeleton3D, side: Vector3) -> void:
	var pelvis: int = _bones.pelvis
	var pelvis_at := sk.get_bone_pose_position(pelvis)
	var pelvis_turn := sk.get_bone_pose_rotation(pelvis)
	var start := {}
	for name: String in CHAIN:
		if name != "lean":
			start[name] = sk.get_bone_pose_rotation(_bones[name])
	var hind := _hind(sk)
	var goal := _reachable(sk, hind)
	var lean := 0.0
	for p in PASSES:
		for name: String in CHAIN:
			var joint := hind if name == "lean" else sk.get_bone_global_pose(_bones[name]).origin
			var a := _mouth_point(sk) - joint
			var b := goal - joint
			if name in BOW_ONLY:
				a -= side * a.dot(side)
				b -= side * b.dot(side)
			if a.length_squared() < 1e-8 or b.length_squared() < 1e-8:
				continue
			if name == "lean":
				var to := clampf(lean + a.signed_angle_to(b, side) * GIVE.lean, 0.0, LIMIT.lean)
				_lean(sk, pelvis_at, pelvis_turn, hind, side, to)
				lean = to
				continue
			var axis := a.cross(b)
			if axis.length_squared() < 1e-12:
				continue
			var bone: int = _bones[name]
			_turn(sk, bone, axis.normalized(), a.angle_to(b) * GIVE[name])
			_limit(sk, bone, start[name], LIMIT[name])
	if amount < 1.0:
		_lean(sk, pelvis_at, pelvis_turn, hind, side, lean * amount)
		for name: String in CHAIN:
			if name != "lean":
				var bone: int = _bones[name]
				var from: Quaternion = start[name]
				sk.set_bone_pose_rotation(bone, from.slerp(sk.get_bone_pose_rotation(bone), amount))
	# His hind feet kept flat as he leans over them.
	for name: String in ["foot.L", "foot.R"]:
		_turn(sk, _bones[name], side, -lean * minf(amount, 1.0))


## Where his mouth goes for `target`: there, if leaning from his hind paws would get it there; if it's
## further off than that, at its height, but only as far out toward it as he reaches (REACH_SPAN of
## his hind paws to his mouth), so he gets down to it and it comes the rest of the way.
func _reachable(sk: Skeleton3D, hind: Vector3) -> Vector3:
	var span := (_mouth_point(sk) - hind).length() * REACH_SPAN
	var to := target - hind
	if to.length() <= span:
		return target
	var high := to.dot(_up)
	var flat := to - _up * high
	var room := sqrt(maxf(span * span - high * high, 0.0))
	return hind + _up * high + flat.normalized() * minf(flat.length(), room)


## Leans him `angle` forward (nose down) on his hind paws at `hind`: his pelvis, and everything on it,
## turned about them from its pose (`at`, `turn`), so they stay where they are.
func _lean(sk: Skeleton3D, at: Vector3, turn: Quaternion, hind: Vector3, side: Vector3, angle: float) -> void:
	var q := Quaternion(side, angle)
	sk.set_bone_pose_rotation(_bones.pelvis, q * turn)
	sk.set_bone_pose_position(_bones.pelvis, hind + q * (at - hind))


## Keeps `bone` within `most` radians of `from`, its pose before he reached.
func _limit(sk: Skeleton3D, bone: int, from: Quaternion, most: float) -> void:
	var turn := from.inverse() * sk.get_bone_pose_rotation(bone)
	if turn.w < 0.0:
		turn = -turn
	var angle := turn.get_angle()
	if angle > most:
		sk.set_bone_pose_rotation(bone, from * Quaternion(turn.get_axis(), most))


## Turns `bone` by `angle` about `axis` (in the skeleton's space), at its joint, on top of its pose.
func _turn(sk: Skeleton3D, bone: int, axis: Vector3, angle: float) -> void:
	if bone < 0 or absf(angle) < 0.0001:
		return
	var parent := sk.get_bone_parent(bone)
	var frame := sk.get_bone_global_pose(parent).basis.orthonormalized() if parent >= 0 else Basis()
	sk.set_bone_pose_rotation(bone, Quaternion((frame.inverse() * axis).normalized(), angle) * sk.get_bone_pose_rotation(bone))

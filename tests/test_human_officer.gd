extends SceneTree
## The officer on the male human (assets/characters/human_officer.glb, from tools/blender/build_human_male.py and
## animate_human_male.py; CHANGE-BRIEF.md, revised 19 Dec 2026: "the officer on the male human, with clips of his own"),
## read as Godot imports it. His clips are posed from their own tracks (the same at every frame rate), his body skinned
## on the CPU from its binds and weights. It checks:
##   - one skeleton, one player, his body and its small things all skinned on that skeleton, the rig's node as it is;
##   - his six clips, the ones the town's people and he play (town_person.gd, officer.gd), and no others: their lengths,
##     a key every 1/24 s, the four loops looping and their seams, the lunge and the bend from his guard;
##   - the walk and the run in place, a planted foot going back at the speed town_person.gd moves him at;
##   - his soles on the ground standing, and his body never under it, in every clip;
##   - his guard: the torch ahead of him and down in his right fist, the catch-pole upright in his left; walking and
##     running, the pole carried upright; looking about, his head and his torch going with his shoulders;
##   - his lunge (`shoo`): the pole out ahead of him and down at the raccoon; his bend: his right hand down at the ground
##     ahead of him by TAKE_GRIP, at his chest by its end.
## Run it from the project folder:
##   bash scripts/run-test.sh test_human_officer.gd 60

## His hands on his rig, his right with his torch, his left with his catch-pole, and where in a fist a thing sits: his
## own, as officer.gd had them till the camper came as the catcher (19 Dec 2026), since this measures his .glb, which
## the game no longer plays.
const RIGHT_HAND := "Hum_r.002"
const LEFT_HAND := "Hum_l.002"
const FIST := 0.075
const TownPerson := preload("res://scripts/town_person.gd")
const FILE := "res://assets/characters/human_officer.glb"
const FPS := 24.0
const FRAMES := {"guard": 96, "walk": 28, "run": 16, "look_about": 72, "shoo": 27, "bend": 36}
const LOOPS: Array[String] = ["guard", "walk", "run", "look_about"]
## The clips the town's people play (town_person.gd), and his own guard (officer.gd).
const PLAYED: Array[String] = ["walk", "run", "look_about", "shoo", "bend", "guard"]
## The clips' own speeds: the camper's stroll and run (animate_human_camper.py's WALK and RUN).
const SPEEDS := {"walk": 1.30 / (28.0 / 24.0), "run": 2.40 / (16.0 / 24.0)}
## How close a seam and a pose shared with his guard must be (radians, metres).
const SAME_TURN := 0.01
const SAME_PLACE := 0.003
## His soles' lowest point standing, and the most he may go under the ground anywhere.
const ON_GROUND := 0.01
const UNDER := 0.01
## How much of a planted foot's going back must match its clip's speed, and his speed in the game.
const SPEED_NEAR := 0.03
const GAME_NEAR := 0.04
## Of every clip, every this many frames posed with the whole body.
const EVERY := 2

var _checks := 0
var _failed := 0

var skel: Skeleton3D
var player: AnimationPlayer
var meshes: Array = []
var rest: Array[Transform3D] = []
var parent: Array[int] = []


func _initialize() -> void:
	print("The officer on the male human, his clips")
	var scene := load(FILE) as PackedScene
	if scene == null:
		_check("his glb loads", false, FILE)
		_end()
		return
	var model := scene.instantiate()
	root.add_child(model)
	_read(model)
	_rig(model)
	_clips()
	_gaits()
	_ground()
	_hands()
	model.queue_free()
	_end()


func _end() -> void:
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _read(model: Node) -> void:
	var skels := model.find_children("*", "Skeleton3D", true, false)
	var players := model.find_children("*", "AnimationPlayer", true, false)
	meshes = model.find_children("*", "MeshInstance3D", true, false)
	skel = skels[0] if skels.size() == 1 else null
	player = players[0] if players.size() == 1 else null
	if skel:
		for b in skel.get_bone_count():
			rest.append(skel.get_bone_rest(b))
			parent.append(skel.get_bone_parent(b))


func _rig(model: Node) -> void:
	var skinned := 0
	for mi: MeshInstance3D in meshes:
		if mi.get_parent() == skel and mi.skeleton == NodePath("..") and mi.skin != null:
			skinned += 1
	var rig_node := skel.get_parent() as Node3D if skel else null
	_check("one skeleton and one player; his body and its small things (%d) all skinned on that skeleton; the rig's node "
		% meshes.size() + "as it is, so the skeleton's space is his", skel != null and player != null and meshes.size() >= 10
		and skinned == meshes.size() and rig_node != null and rig_node.transform.is_equal_approx(Transform3D())
		and model.find_child("HumanOfficer_Body", true, false) != null,
		"%d skeletons' bones %d, %d meshes, %d skinned" % [1 if skel else 0, skel.get_bone_count() if skel else 0,
		meshes.size(), skinned])


## Every bone's pose at `time` in `clip`, global in the skeleton's space: its tracks, or its rest.
func _pose(clip: Animation, time: float) -> Array[Transform3D]:
	var local: Array[Transform3D] = rest.duplicate()
	for t in clip.get_track_count():
		var b := skel.find_bone(str(clip.track_get_path(t)).get_slice(":", 1))
		if b < 0:
			continue
		var xf := local[b]
		match clip.track_get_type(t):
			Animation.TYPE_POSITION_3D:
				xf.origin = clip.position_track_interpolate(t, time)
			Animation.TYPE_ROTATION_3D:
				xf.basis = Basis(clip.rotation_track_interpolate(t, time)).scaled_local(xf.basis.get_scale())
			Animation.TYPE_SCALE_3D:
				xf.basis = Basis(xf.basis.get_rotation_quaternion()).scaled_local(clip.scale_track_interpolate(t, time))
		local[b] = xf
	var out: Array[Transform3D] = []
	out.resize(local.size())
	var done: Array[bool] = []
	done.resize(local.size())
	for b in local.size():
		_global(b, local, out, done)
	return out


func _global(b: int, local: Array[Transform3D], out: Array[Transform3D], done: Array[bool]) -> void:
	if done[b]:
		return
	if parent[b] < 0:
		out[b] = local[b]
	else:
		_global(parent[b], local, out, done)
		out[b] = out[parent[b]] * local[b]
	done[b] = true


func _bone(glob: Array[Transform3D], name: String) -> Transform3D:
	return glob[skel.find_bone(name)]


## How far apart two poses are: the most any bone has turned (radians) and moved (metres).
func _apart(a: Array[Transform3D], b: Array[Transform3D]) -> Vector2:
	var turn := 0.0
	var move := 0.0
	for i in a.size():
		turn = maxf(turn, a[i].basis.get_rotation_quaternion().angle_to(b[i].basis.get_rotation_quaternion()))
		move = maxf(move, a[i].origin.distance_to(b[i].origin))
	return Vector2(turn, move)


func _clips() -> void:
	var names := Array(player.get_animation_list()) if player else []
	names.sort()
	var want := FRAMES.keys()
	want.sort()
	var played := PLAYED.all(func(c): return names.has(c))
	_check("his six clips and no others, every one the town's people or he plays: %s" % ", ".join(want),
		names == want and played, names)
	var lengths := true
	var steps := true
	var got := []
	for c: String in FRAMES:
		if not names.has(c):
			lengths = false
			continue
		var a := player.get_animation(c)
		lengths = lengths and absf(a.length - FRAMES[c] / FPS) < 1e-4
		var keys := a.track_get_key_count(0)
		steps = steps and keys == FRAMES[c] + 1 and absf(a.track_get_key_time(0, 1) - 1.0 / FPS) < 1e-4
		got.append("%s %.3f s, %d keys" % [c, a.length, keys])
	_check("each its length (guard 4 s, walk 1.17 s, run 0.67 s, look_about 3 s, shoo 1.125 s, bend 1.5 s), a key every "
		+ "1/24 s", lengths and steps, got)
	var loops := true
	var modes := []
	for c: String in FRAMES:
		if names.has(c):
			var m := player.get_animation(c).loop_mode
			loops = loops and m == (Animation.LOOP_LINEAR if LOOPS.has(c) else Animation.LOOP_NONE)
			modes.append("%s %d" % [c, m])
	_check("guard, walk, run and look_about loop; shoo and bend play once", loops, modes)
	var seams := true
	var worst := Vector2.ZERO
	for c in LOOPS:
		if not names.has(c):
			seams = false
			continue
		var a := player.get_animation(c)
		var d := _apart(_pose(a, 0.0), _pose(a, a.length))
		worst = worst.max(d)
		seams = seams and d.x < SAME_TURN and d.y < SAME_PLACE
	_check("each loop ends where it starts, so it wraps with no jump", seams, "at most %.4f rad, %.4f m" % [worst.x, worst.y])
	if not (names.has("guard") and names.has("shoo") and names.has("bend")):
		return
	var guard := _pose(player.get_animation("guard"), 0.0)
	var shoo := player.get_animation("shoo")
	var s0 := _apart(guard, _pose(shoo, 0.0))
	var s1 := _apart(guard, _pose(shoo, shoo.length))
	var b0 := _apart(guard, _pose(player.get_animation("bend"), 0.0))
	_check("the lunge starts and ends on his guard, the bend starts on it, so they blend from it and back",
		s0.x < SAME_TURN and s0.y < SAME_PLACE and s1.x < SAME_TURN and s1.y < SAME_PLACE and b0.x < SAME_TURN
		and b0.y < SAME_PLACE, "shoo %s and %s, bend %s" % [s0, s1, b0])


## A planted foot's going back, over a gait's cycle: the ankle when it's at its lowest goes back at the clip's speed.
func _gaits() -> void:
	for c: String in SPEEDS:
		if not player.has_animation(c):
			_check("%s in place" % c, false, "no clip")
			continue
		var a := player.get_animation(c)
		var speeds: Array[float] = []
		for foot in ["FOOT_L", "FOOT_R"]:
			var at: Array[Vector3] = []
			for f in FRAMES[c] + 1:
				at.append(_bone(_pose(a, f / FPS), foot).origin)
			var low := INF
			for p in at:
				low = minf(low, p.y)
			for f in FRAMES[c]:
				if at[f].y < low + 0.004 and at[f + 1].y < low + 0.004:
					speeds.append((at[f].z - at[f + 1].z) * FPS)
		speeds.sort()
		var mid: float = speeds[speeds.size() / 2] if not speeds.is_empty() else 0.0
		var tp := TownPerson.new()
		var game: float = tp.walk_natural if c == "walk" else tp.run_natural
		tp.free()
		_check("%s in place: a planted foot goes back at its clip's %.2f m/s, so its feet don't slide at the speed the town's "
			% [c, SPEEDS[c]] + "people move him (%.2f m/s)" % game, speeds.size() >= 2
			and absf(mid - SPEEDS[c]) <= SPEED_NEAR * SPEEDS[c] and absf(game - SPEEDS[c]) <= GAME_NEAR * SPEEDS[c],
			"%.3f m/s over %d planted frames" % [mid, speeds.size()])


## His body's lowest point, skinned on the CPU, in each pose.
func _ground() -> void:
	var body: MeshInstance3D = null
	for mi: MeshInstance3D in meshes:
		if mi.name == "HumanOfficer_Body":
			body = mi
	if body == null:
		_check("his body", false, "none")
		return
	var skin := body.skin
	var bone_of: Array[int] = []
	var bind: Array[Transform3D] = []
	for k in skin.get_bind_count():
		var b := skin.get_bind_bone(k)
		bone_of.append(b if b >= 0 else skel.find_bone(skin.get_bind_name(k)))
		bind.append(skin.get_bind_pose(k))
	var verts := PackedVector3Array()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var per := 4
	for s in body.mesh.get_surface_count():
		var arrays := body.mesh.surface_get_arrays(s)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bi: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var wi: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		per = bi.size() / v.size()
		verts.append_array(v)
		bones.append_array(bi)
		weights.append_array(wi)
	var lowest := func(glob: Array[Transform3D]) -> float:
		var sk: Array[Transform3D] = []
		for k in bone_of.size():
			sk.append(glob[bone_of[k]] * bind[k])
		var low := INF
		for i in verts.size():
			var p := Vector3.ZERO
			for k in per:
				var w := weights[i * per + k]
				if w > 0.0:
					p += (sk[bones[i * per + k]] * verts[i]) * w
			low = minf(low, p.y)
		return low
	var standing: float = lowest.call(_pose(player.get_animation("guard"), 0.0))
	_check("standing in his guard, his soles on the ground", absf(standing) < ON_GROUND, "lowest %.4f m" % standing)
	var worst := INF
	var where := ""
	for c: String in FRAMES:
		var a := player.get_animation(c)
		for f in range(0, FRAMES[c] + 1, EVERY):
			var low: float = lowest.call(_pose(a, f / FPS))
			if low < worst:
				worst = low
				where = "%s frame %d" % [c, f]
	_check("in every clip his body never goes under the ground", worst > -UNDER, "lowest %.4f m, %s" % [worst, where])


func _hands() -> void:
	var guard := player.get_animation("guard")
	var torch_ok := true
	var pole_up := 1.0
	var torch_at := Vector3.ZERO
	for f in range(0, FRAMES["guard"] + 1, EVERY):
		var g := _pose(guard, f / FPS)
		var right := _bone(g, RIGHT_HAND)
		var left := _bone(g, LEFT_HAND)
		var fist := right * Vector3(0.0, FIST, 0.0)
		torch_at = fist
		torch_ok = torch_ok and fist.z > 0.15 and fist.y > 0.95 and fist.y < 1.3 and right.basis.y.normalized().z > 0.6 \
			and right.basis.y.y < 0.0
		pole_up = minf(pole_up, left.basis.x.normalized().y)
	_check("in his guard the torch is ahead of him at his waist, pointing ahead and down, in his right fist; the "
		+ "catch-pole upright in his left", torch_ok and pole_up > 0.9, "torch at %s, pole up %.2f at least" % [torch_at,
		pole_up])
	var carry := 1.0
	for c in ["walk", "run", "look_about"]:
		var a := player.get_animation(c)
		for f in FRAMES[c] + 1:
			carry = minf(carry, _bone(_pose(a, f / FPS), LEFT_HAND).basis.x.normalized().y)
	_check("walking, running and looking about, he carries the catch-pole upright, not swinging it", carry > 0.85,
		"up %.2f at least" % carry)
	var look := player.get_animation("look_about")
	# his head's own way ahead, as it faces at the clip's start (straight ahead, +Z)
	var head0 := _bone(_pose(look, 0.0), "head").basis
	var ahead_local := head0.inverse() * Vector3(0, 0, 1)
	var h0 := 0.0
	var head_min := INF
	var head_max := -INF
	var torch_min := INF
	var torch_max := -INF
	for f in FRAMES["look_about"] + 1:
		var g := _pose(look, f / FPS)
		var fwd := _bone(g, "head").basis * ahead_local
		var yaw := atan2(fwd.x, fwd.z)
		var fist := _bone(g, RIGHT_HAND) * Vector3(0.0, FIST, 0.0)
		var tyaw := atan2(fist.x, fist.z)
		head_min = minf(head_min, yaw)
		head_max = maxf(head_max, yaw)
		torch_min = minf(torch_min, tyaw)
		torch_max = maxf(torch_max, tyaw)
	_check("looking about, his head turns at least 45° each way, and his torch goes with his shoulders, 15° each way",
		head_min < h0 - deg_to_rad(45) and head_max > h0 + deg_to_rad(45) and torch_max - torch_min > deg_to_rad(30),
		"head %.0f° to %.0f° (from %.0f°), torch %.0f° to %.0f°" % [rad_to_deg(head_min), rad_to_deg(head_max),
		rad_to_deg(h0), rad_to_deg(torch_min), rad_to_deg(torch_max)])
	var shoo := player.get_animation("shoo")
	var lunge := _bone(_pose(shoo, 11.0 / FPS), LEFT_HAND)
	var way := lunge.basis.x.normalized()
	var tip := lunge * Vector3(1.41, FIST, 0.0)
	_check("his lunge (`shoo`): the catch-pole thrust out ahead of him and down, its loop low by the raccoon, a metre on",
		way.z > 0.7 and way.y < -0.2 and tip.y < 0.6 and tip.z > 1.0, "the pole along %s, its loop at %s" % [way, tip])
	var bend := player.get_animation("bend")
	var grab := _bone(_pose(bend, TownPerson.TAKE_GRIP), RIGHT_HAND)
	var held := _bone(_pose(bend, bend.length), RIGHT_HAND)
	_check("his bend: by TAKE_GRIP (%.2f s) his right hand is down at the ground ahead of him, and by its end at his chest"
		% TownPerson.TAKE_GRIP, grab.origin.y < 0.45 and grab.origin.z > 0.2 and held.origin.y > 0.95,
		"at %s, then %s" % [grab.origin, held.origin])

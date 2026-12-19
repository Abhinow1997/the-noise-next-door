extends SceneTree
## Level 2's three dogs' clips (CHANGE-BRIEF.md, revised 18 Dec 2026: "what phase 5 of the city builds, its second
## piece, the dogs' clips"). It loads each of assets/characters/dog_sausage.glb, dog_big.glb and dog_tiny.glb as
## imported (their clips keyed by tools/blender/animate_dogs.py; no game script plays them yet) and reads back, from
## each clip's own tracks, posing the skeleton and its skinned mesh on the CPU:
##   - its ten clips, the same names on each dog: idle, walk, run, track, sniff, bark, bark_up, sit and sleep, which
##     loop, and wake, which plays once; every track on a bone of its skeleton;
##   - each clip's length, its frames at 24 a second (within half a frame), its step 1/24 s, its loop mode (from the
##     .glb.import), and each loop's seam, every track the same at its start and its end;
##   - wake from asleep to standing: its first pose sleep's, its last idle's first;
##   - walking, running and tracking, in place: each paw that's down stays down and goes back at the gait's one
##     speed, so the game, playing it at the speed that keeps its paws still, can match its ground speed (printed);
##   - in every clip, its paws never below the ground, and nothing but the fur on its legs below it;
##   - asleep, its eyes shut, its jaw shut, its belly on the ground and its head down by its paws; standing, its
##     eyes open; barking, its jaw wide; sitting, its rump on the ground and its front paws where they stand; up on
##     its hind legs, its front paws side by side on the trunk's face (how far ahead of it, printed);
##   - the tiny dog never as high as 0.6 m, whatever it does (Level 2's numbers: it can't reach that high).
## How the clips look is for eyes, in a windowed run (previews/dogs_preview.tscn) and their videos.
##   bash scripts/run-test.sh test_dog_clips.gd 60
## Written by Claude Code on 18 Dec 2026.

const FILES := {
	"sausage": "res://assets/characters/dog_sausage.glb",
	"big": "res://assets/characters/dog_big.glb",
	"tiny": "res://assets/characters/dog_tiny.glb",
}
const CLIPS: Array[String] = ["idle", "walk", "run", "track", "sniff", "bark", "bark_up", "sit", "sleep", "wake"]
const ONCE: Array[String] = ["wake"]
const GAITS: Array[String] = ["walk", "run", "track"]
## Each clip's length in frames (animate_dogs.py's).
const FRAMES := {
	"sausage": {"idle": 96, "walk": 12, "run": 10, "track": 16, "sniff": 72, "bark": 24, "bark_up": 24, "sit": 96,
		"sleep": 96, "wake": 48},
	"big": {"idle": 96, "walk": 20, "run": 14, "track": 24, "sniff": 96, "bark": 32, "bark_up": 32, "sit": 96,
		"sleep": 120, "wake": 64},
	"tiny": {"idle": 72, "walk": 10, "run": 8, "track": 14, "sniff": 60, "bark": 12, "bark_up": 12, "sit": 72,
		"sleep": 96, "wake": 36},
}
const FPS := 24.0
const PAWS := {"fl": "hand.L", "fr": "hand.R", "hl": "foot.L", "hr": "foot.R"}
const LEG_BONES: Array[String] = ["upperarm", "forearm", "hand", "thigh", "shin", "foot"]
## A loop's seam, and wake's ends against the poses they're from: a turn within this (rad), a place within 1 mm.
const SEAM_TURN := 0.002
const NEAR := 0.001
## A paw counts as down within this over its rest height; down, it slips no more than SLIP a frame off the gait's
## speed; it's never more than BELOW under its rest height.
const DOWN := 0.001
const SLIP := 0.001
const BELOW := 0.003
## Nothing but the fur on its legs further than this below the ground.
const GROUND := 0.01
## Shut: an eye squashed to this of its height, or less. Open: at least OPEN.
const SHUT := 0.1
const OPEN := 0.95
## Barking, its jaw open at least this far; asleep, no more than JAW_SHUT.
const JAW_WIDE := deg_to_rad(25.0)
const JAW_SHUT := deg_to_rad(3.0)
## The tiny dog's top under this (m).
const TINY_REACH := 0.6
## Of every clip, every this many frames posed in full, mesh and all.
const EVERY := 2

var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's dogs, their clips")
	for key: String in FILES:
		_run(key)
	print("%d of %d checks passed" % [_checks - _failed, _checks])
	quit(1 if _failed > 0 else 0)


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


static func _find(node: Node, type: String, into: Array) -> void:
	if node.is_class(type):
		into.append(node)
	for child in node.get_children():
		_find(child, type, into)


## One dog's skeleton, skin and clips, read once.
class Rig:
	var skel: Skeleton3D
	var mi: MeshInstance3D
	var player: AnimationPlayer
	var rest: Array[Transform3D] = []
	var parent: Array[int] = []
	var bone_of: Array[int] = []        # each skin bind's bone
	var bind: Array[Transform3D] = []   # each skin bind's pose
	var verts := PackedVector3Array()   # each vertex once
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var per := 4
	var on_leg := PackedByteArray()
	var part := PackedStringArray()     # "head" (head, jaw, eyes), "leg" or "rest"

	func bone(name: String) -> int:
		return skel.find_bone(name)

	## Every bone's pose at `time` in `clip`, global in the skeleton's space: its tracks, or its rest.
	func pose(clip: Animation, time: float) -> Array[Transform3D]:
		var local: Array[Transform3D] = rest.duplicate()
		for t in clip.get_track_count():
			var path := str(clip.track_get_path(t))
			var b := skel.find_bone(path.get_slice(":", 1))
			if b < 0:
				continue
			var xf := local[b]
			match clip.track_get_type(t):
				Animation.TYPE_POSITION_3D:
					xf.origin = clip.position_track_interpolate(t, time)
				Animation.TYPE_ROTATION_3D:
					var sc := xf.basis.get_scale()
					xf.basis = Basis(clip.rotation_track_interpolate(t, time)).scaled_local(sc)
				Animation.TYPE_SCALE_3D:
					xf.basis = Basis(xf.basis.get_rotation_quaternion()).scaled_local(
						clip.scale_track_interpolate(t, time))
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

	## Its skinned mesh posed by `glob`: the lowest point of its head, of its legs and of the rest; its highest.
	func reach(glob: Array[Transform3D]) -> Dictionary:
		var skin: Array[Transform3D] = []
		for k in bone_of.size():
			skin.append(glob[bone_of[k]] * bind[k])
		var low := {"head": INF, "leg": INF, "rest": INF}
		var high := -INF
		for i in verts.size():
			var p := Vector3.ZERO
			for k in per:
				var w := weights[i * per + k]
				if w > 0.0:
					p += (skin[bones[i * per + k]] * verts[i]) * w
			var pt: String = part[i]
			if p.y < low[pt]:
				low[pt] = p.y
			high = maxf(high, p.y)
		low["high"] = high
		return low


static func _read(dog: Node) -> Rig:
	var r := Rig.new()
	var skels: Array = []
	_find(dog, "Skeleton3D", skels)
	var players: Array = []
	_find(dog, "AnimationPlayer", players)
	var meshes: Array = []
	_find(dog, "MeshInstance3D", meshes)
	if skels.size() != 1 or players.size() != 1 or meshes.size() != 1:
		return null
	r.skel = skels[0]
	r.player = players[0]
	r.mi = meshes[0]
	for b in r.skel.get_bone_count():
		r.rest.append(r.skel.get_bone_rest(b))
		r.parent.append(r.skel.get_bone_parent(b))
	var skin := r.mi.skin
	for k in skin.get_bind_count():
		var b := skin.get_bind_bone(k)
		if b < 0:
			b = r.skel.find_bone(skin.get_bind_name(k))
		r.bone_of.append(b)
		r.bind.append(skin.get_bind_pose(k))
	var seen := {}
	for s in r.mi.mesh.get_surface_count():
		var arrays := r.mi.mesh.surface_get_arrays(s)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bi: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var wi: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		r.per = bi.size() / v.size()
		for i in v.size():
			if seen.has(v[i]):
				continue                    # the same corner of another flat face
			seen[v[i]] = true
			r.verts.append(v[i])
			var heaviest := -1.0
			var top := 0
			for k in r.per:
				r.bones.append(bi[i * r.per + k])
				r.weights.append(wi[i * r.per + k])
				if wi[i * r.per + k] > heaviest:
					heaviest = wi[i * r.per + k]
					top = bi[i * r.per + k]
			var name := r.skel.get_bone_name(r.bone_of[top])
			var pt := "rest"
			for leg in LEG_BONES:
				if name.begins_with(leg):
					pt = "leg"
			if name == "head" or name == "jaw" or name.begins_with("eye"):
				pt = "head"
			r.part.append(pt)
	return r


func _run(key: String) -> void:
	var file: String = FILES[key]
	var scene := load(file) as PackedScene
	_check("%s: %s loads as a scene" % [key, file.get_file()], scene != null)
	if scene == null:
		return
	var dog := scene.instantiate() as Node3D
	var r := _read(dog)
	_check("%s: one skeleton, one skinned mesh and one AnimationPlayer" % key, r != null)
	if r == null:
		dog.free()
		return
	_clips(key, r)
	dog.free()


func _clips(key: String, r: Rig) -> void:
	var frames: Dictionary = FRAMES[key]
	var listed := Array(r.player.get_animation_list())
	listed.sort()
	var want := CLIPS.duplicate()
	want.sort()
	_check("%s: its ten clips, and no others" % key, listed == want, listed)
	if listed != want:
		return
	var clips := {}
	for name in CLIPS:
		clips[name] = r.player.get_animation(name)

	# Every track on one of its bones.
	var strays: Array[String] = []
	var tracks := 0
	for name in CLIPS:
		var clip: Animation = clips[name]
		for t in clip.get_track_count():
			tracks += 1
			var path := str(clip.track_get_path(t))
			var kind := clip.track_get_type(t)
			if r.skel.find_bone(path.get_slice(":", 1)) < 0 or not kind in [Animation.TYPE_POSITION_3D,
					Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
				strays.append("%s %s" % [name, path])
	_check("%s: every track a bone's, on its skeleton" % key, strays.is_empty() and tracks > 0,
		"%d tracks%s" % [tracks, ("; " + ", ".join(strays.slice(0, 4))) if not strays.is_empty() else ""])

	# Lengths, steps and loop modes.
	var off: Array[String] = []
	for name in CLIPS:
		var clip: Animation = clips[name]
		var want_len: float = float(frames[name]) / FPS
		if absf(clip.length - want_len) > 0.5 / FPS or not is_equal_approx(clip.step, 1.0 / FPS):
			off.append("%s %.4f s step %.4f" % [name, clip.length, clip.step])
	_check("%s: each clip its frames long at 24 a second, its step 1/24 s" % key, off.is_empty(),
		", ".join(off) if not off.is_empty() else "all ten")
	var loops: Array[String] = []
	for name in CLIPS:
		var clip: Animation = clips[name]
		var want_mode := Animation.LOOP_NONE if name in ONCE else Animation.LOOP_LINEAR
		if clip.loop_mode != want_mode:
			loops.append("%s %d" % [name, clip.loop_mode])
	_check("%s: nine loops (LOOP_LINEAR) and wake once (LOOP_NONE)" % key, loops.is_empty(),
		", ".join(loops) if not loops.is_empty() else "as they should")

	# Each loop's seam.
	var seams: Array[String] = []
	var worst_turn := 0.0
	var worst_place := 0.0
	for name in CLIPS:
		if name in ONCE:
			continue
		var clip: Animation = clips[name]
		for t in clip.get_track_count():
			var gap := _gap(clip, t, 0.0, clip, t, clip.length)
			if clip.track_get_type(t) == Animation.TYPE_ROTATION_3D:
				worst_turn = maxf(worst_turn, gap)
				if gap > SEAM_TURN:
					seams.append("%s %s" % [name, clip.track_get_path(t)])
			else:
				worst_place = maxf(worst_place, gap)
				if gap > NEAR:
					seams.append("%s %s" % [name, clip.track_get_path(t)])
	_check("%s: each loop's seam: every track the same at its start and its end" % key, seams.is_empty(),
		"the most apart %.5f rad, %.5f m%s" % [worst_turn, worst_place,
			("; " + ", ".join(seams.slice(0, 4))) if not seams.is_empty() else ""])

	# Wake, from asleep to standing.
	var wake: Animation = clips["wake"]
	var ends := _pose_gap(r, clips["sleep"], 0.0, wake, 0.0)
	var to := _pose_gap(r, clips["idle"], 0.0, wake, wake.length)
	_check("%s: wake starts asleep (sleep's first pose) and ends standing (idle's first)" % key,
		ends.x <= SEAM_TURN and ends.y <= NEAR and to.x <= SEAM_TURN and to.y <= NEAR,
		"from sleep %.5f rad, %.5f m; to idle %.5f rad, %.5f m" % [ends.x, ends.y, to.x, to.y])

	# The gaits: its paws down stay down, and go back at the gait's one speed.
	var hips := r.bone("hips")
	var rest_glob := r.pose(Animation.new(), 0.0)
	for gait in GAITS:
		var clip: Animation = clips[gait]
		var n: int = frames[gait]
		var at := {}
		for paw: String in PAWS:
			at[paw] = []
		for f in n + 1:
			var glob := r.pose(clip, f / FPS)
			for paw: String in PAWS:
				(at[paw] as Array).append(glob[r.bone(PAWS[paw])].origin)
		var steps: Array[Vector3] = []
		var downs := {}
		for paw: String in PAWS:
			var h0 := rest_glob[r.bone(PAWS[paw])].origin.y
			var path: Array = at[paw]
			downs[paw] = 0
			for f in n:
				var a: Vector3 = path[f]
				var b: Vector3 = path[f + 1]
				if a.y <= h0 + DOWN and b.y <= h0 + DOWN:
					steps.append(b - a)
					downs[paw] += 1
		var backs: Array[float] = []
		for s in steps:
			backs.append(s.z)
		backs.sort()
		var v: float = backs[backs.size() / 2] if not backs.is_empty() else 0.0
		var slip := 0.0
		for s in steps:
			slip = maxf(slip, maxf(absf(s.z - v), maxf(absf(s.x), absf(s.y))))
		var every_paw := true
		for paw: String in PAWS:
			every_paw = every_paw and int(downs[paw]) > 0
		_check("%s: %s in place, each paw down going back at its one speed and staying down" % [key, gait],
			every_paw and v < 0.0 and slip <= SLIP,
			"%.2f m/s at its own rate; frames down %s; the most off %.2f mm a frame" % [-v * FPS, downs,
				1000.0 * slip])

	# Every clip, posed: its paws never below the ground; nothing but its legs' fur below it; the tiny dog's top.
	var paw_low := INF
	var paw_where := ""
	var low := INF
	var low_where := ""
	var high := -INF
	var high_where := ""
	var lows := {}
	for name in CLIPS:
		var clip: Animation = clips[name]
		var n: int = frames[name]
		for f in n + 1:
			var glob := r.pose(clip, f / FPS)
			for paw: String in PAWS:
				var b := r.bone(PAWS[paw])
				var under := glob[b].origin.y - rest_glob[b].origin.y
				if under < paw_low:
					paw_low = under
					paw_where = "%s %d %s" % [name, f, paw]
			if f % EVERY != 0 and f != n:
				continue
			var got := r.reach(glob)
			var rest_low := minf(got["rest"], got["head"])
			if rest_low < low:
				low = rest_low
				low_where = "%s %d" % [name, f]
			if got["high"] > high:
				high = got["high"]
				high_where = "%s %d" % [name, f]
			if f == 0:
				lows[name] = got
	_check("%s: in every clip its paws never below the ground" % key, paw_low >= -BELOW,
		"the lowest %.1f mm under its rest height, %s" % [1000.0 * paw_low, paw_where])
	_check("%s: in every clip nothing but its legs' fur below the ground" % key, low >= -GROUND,
		"the lowest %.3f m, %s" % [low, low_where])
	if key == "tiny":
		_check("tiny: never as high as 0.6 m, whatever it does", high < TINY_REACH,
			"its highest %.3f m, %s" % [high, high_where])

	# Asleep: eyes and jaw shut, belly down, head by its paws. Standing: eyes open. Barking: jaw wide.
	var shoulder := rest_glob[r.bone("upperarm.L")].origin.y
	var sleep: Animation = clips["sleep"]
	var eyes_sleep := _eyes(r, sleep, int(frames["sleep"]))
	var eyes_idle := _eyes(r, clips["idle"], 0)
	var jaw_sleep := _jaw(r, sleep, int(frames["sleep"]))
	var asleep: Dictionary = lows["sleep"]
	_check("%s: asleep, its eyes and jaw shut, its belly on the ground, its head down by its paws" % key,
		eyes_sleep.y <= SHUT and jaw_sleep.y <= JAW_SHUT and float(asleep["rest"]) <= 0.02
		and float(asleep["head"]) <= 0.45 * shoulder,
		"its eyes at most %.2f of their height, its jaw at most %.1f deg; its body down to %.3f m, its head to %.3f m"
			% [eyes_sleep.y, rad_to_deg(jaw_sleep.y), asleep["rest"], asleep["head"]])
	_check("%s: standing, its eyes open" % key, eyes_idle.x >= OPEN, "%.2f of their height" % eyes_idle.x)
	var barks: Array[String] = []
	var wide := true
	for name in ["bark", "bark_up"]:
		var jaw := _jaw(r, clips[name], int(frames[name]))
		wide = wide and jaw.y >= JAW_WIDE
		barks.append("%s %.1f deg" % [name, rad_to_deg(jaw.y)])
	_check("%s: barking, its jaw wide (bark and bark_up)" % key, wide, ", ".join(barks))

	# Sitting: its rump on the ground and its front paws where they stand.
	var sit := r.pose(clips["sit"], 0.0)
	var sat: Dictionary = lows["sit"]
	var front_off := 0.0
	for paw in ["fl", "fr"]:
		var b := r.bone(PAWS[paw])
		front_off = maxf(front_off, absf(sit[b].origin.y - rest_glob[b].origin.y))
	_check("%s: sitting, its rump on the ground and its front paws down" % key,
		float(sat["rest"]) <= 0.02 and front_off <= BELOW,
		"its body down to %.3f m; its front paws %.1f mm off their height" % [sat["rest"], 1000.0 * front_off])

	# Up on its hind legs: its front paws side by side on the trunk's face, held there.
	var up: Animation = clips["bark_up"]
	var faces: Array[float] = []
	var heights: Array[float] = []
	for f in int(frames["bark_up"]) + 1:
		var glob := r.pose(up, f / FPS)
		for paw in ["fl", "fr"]:
			faces.append(glob[r.bone(PAWS[paw])].origin.z)
			heights.append(glob[r.bone(PAWS[paw])].origin.y)
	var face_lo: float = faces.min()
	var face_hi: float = faces.max()
	var paw_high: float = heights.min()
	_check("%s: up on its hind legs, its front paws side by side on the trunk's face, up off the ground" % key,
		face_hi - face_lo <= NEAR and paw_high >= 0.6 * shoulder,
		"the trunk's face %.3f m ahead of its middle (held to %.1f mm); its front paws at least %.3f m up"
			% [face_lo, 1000.0 * (face_hi - face_lo), paw_high])


## How far apart a track of one clip at one time and a track of another at another are: a turn's angle, or a
## place's (or scale's) distance.
static func _gap(a: Animation, ta: int, time_a: float, b: Animation, tb: int, time_b: float) -> float:
	match a.track_get_type(ta):
		Animation.TYPE_ROTATION_3D:
			var qa := a.rotation_track_interpolate(ta, time_a)
			var qb := b.rotation_track_interpolate(tb, time_b)
			return absf((qa.inverse() * qb).normalized().get_angle()) if not qa.is_equal_approx(qb) else 0.0
		Animation.TYPE_POSITION_3D:
			return a.position_track_interpolate(ta, time_a).distance_to(b.position_track_interpolate(tb, time_b))
		Animation.TYPE_SCALE_3D:
			return a.scale_track_interpolate(ta, time_a).distance_to(b.scale_track_interpolate(tb, time_b))
	return 0.0


## The most apart any bone of two poses is: (turn, place), comparing each bone's local pose (tracks, or rest).
static func _pose_gap(r: Rig, a: Animation, time_a: float, b: Animation, time_b: float) -> Vector2:
	var out := Vector2.ZERO
	var ga := r.pose(a, time_a)
	var gb := r.pose(b, time_b)
	for i in ga.size():
		var qa := ga[i].basis.get_rotation_quaternion()
		var qb := gb[i].basis.get_rotation_quaternion()
		var turn := 0.0 if qa.is_equal_approx(qb) else absf((qa.inverse() * qb).normalized().get_angle())
		out.x = maxf(out.x, turn)
		out.y = maxf(out.y, ga[i].origin.distance_to(gb[i].origin))
		out.y = maxf(out.y, (ga[i].basis.get_scale() - gb[i].basis.get_scale()).length())
	return out


## Its eyes' smallest axis, in a clip, over its frames up to `n` (0: the first only): (the least, the most).
static func _eyes(r: Rig, clip: Animation, n: int) -> Vector2:
	var most := 0.0
	var least := INF
	for f in n + 1:
		var glob := r.pose(clip, f / FPS)
		for e in ["eye.L", "eye.R"]:
			var b := r.bone(e)
			var s: Vector3 = glob[b].basis.get_scale() / glob[r.parent[b]].basis.get_scale()
			var smallest := minf(s.x, minf(s.y, s.z))
			most = maxf(most, smallest)
			least = minf(least, smallest)
	return Vector2(least, most)


## How far its jaw is open from its rest, in a clip, over its frames: (the least, the most), radians.
static func _jaw(r: Rig, clip: Animation, n: int) -> Vector2:
	var b := r.bone("jaw")
	var least := INF
	var most := 0.0
	for f in n + 1:
		var glob := r.pose(clip, f / FPS)
		var local := glob[r.parent[b]].affine_inverse() * glob[b]
		var q := r.rest[b].basis.get_rotation_quaternion().inverse() * local.basis.get_rotation_quaternion()
		var a := absf(q.normalized().get_angle())
		if a > PI:
			a = TAU - a
		least = minf(least, a)
		most = maxf(most, a)
	return Vector2(least, most)

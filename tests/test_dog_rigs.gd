extends SceneTree
## Level 2's three dogs, their rigs and looks (CHANGE-BRIEF.md, revised 18 Dec 2026: "what phase 5 of the city builds,
## its first piece, the three dogs' rigs and looks"). It loads each of assets/characters/dog_sausage.glb, dog_big.glb
## and dog_tiny.glb as imported (built by tools/blender/build_dogs.py; no game script runs on them yet) and reads back:
##   - its skeleton: every bone the clips will need (since its clips, 18 Dec 2026, an eye bone each side too),
##     `hips` its root, nothing else at the root; and each joint where its two bones bend, in the middle of the
##     flesh they both move (added with the clips, when its joints were found scaled twice: see build_dogs.py);
##   - its skin: one skinned mesh on that skeleton, every bind one of its bones, and every vertex on it, its weights
##     adding up to 1;
##   - standing in its rest pose: its feet on the ground, its nose toward +Z (as the raccoon's rig, which the game
##     turns round) and its left side toward +X;
##   - its size against the raccoon's as the game draws him (his rig at `size` 0.8), as the character sheet has it:
##     the sausage dog about as long as him and two-thirds his height, the big dog about twice his height, the tiny dog
##     about half his height, and under 0.6 m (it can't reach that high). Heights are to the top of the head, his and
##     theirs; lengths from nose to rump, their tails left out, since his reaches 60% of his body back;
##   - its colours, the sheet's: its fur, its ears or saddle, its collar (teal, yellow, purple), a pink tongue; and
##     nothing red anywhere, which the sheet keeps for the beanie;
##   - its faceted finish: every triangle shaded flat, as the raccoon's;
##   - the three told apart: three rigs of their own, not one.
## Each dog's skinned mesh is posed on the CPU from its skeleton's rest, its binds and its weights, so its size and
## where its feet are come from what the game would draw, not from the mesh's own box. How they look is for eyes, in a
## windowed run (previews/dogs_preview.tscn).
##   bash scripts/run-test.sh test_dog_rigs.gd 60
## Written by Claude Code on 18 Dec 2026.

const RACCOON := "res://assets/characters/raccoon_v2.glb"
## The raccoon as the game draws him (player.gd `size`).
const HIS_SIZE := 0.8
## Each dog: its file, its name in its materials, its colours (the character sheet's), and its size against his.
const DOGS := {
	"sausage": {
		"file": "res://assets/characters/dog_sausage.glb", "name": "Sausage",
		"colours": {"fur": "B0703E", "ear": "8A5530", "back": "A2653A", "collar": "4FB3A9", "tongue": "F09AB0"},
		"high": [0.55, 0.85], "long": [0.85, 1.3],
	},
	"big": {
		"file": "res://assets/characters/dog_big.glb", "name": "BigDog",
		"colours": {"fur": "EEE7DA", "slate": "7C8798", "collar": "F2C14E", "tongue": "F09AB0"},
		"high": [1.6, 2.4],
	},
	"tiny": {
		"file": "res://assets/characters/dog_tiny.glb", "name": "TinyDog",
		"colours": {"fur": "F0C08A", "collar": "9B8FC9", "tongue": "F09AB0"},
		"high": [0.4, 0.65],
	},
}
## The bones every dog has, for its clips (piece 2): the spine, the head and jaw, both ears and eyes, and each
## leg's three.
const BONES: Array[String] = ["hips", "spine", "chest", "neck", "head", "jaw", "tail1", "tail2",
	"ear.L", "ear.R", "eye.L", "eye.R", "upperarm.L", "upperarm.R", "forearm.L", "forearm.R", "hand.L", "hand.R",
	"thigh.L", "thigh.R", "shin.L", "shin.R", "foot.L", "foot.R"]
## Its joints, each a bone and the one it hangs from, end to end: where its skin is a tube round them, its neck,
## its tail and its legs. (Not the two along its back: the skin its spine's bones share there is the whole of its
## middle, its legs' tops and all, whose middle is lower than the joint.)
const JOINTS := [["neck", "chest"], ["head", "neck"], ["tail2", "tail1"],
	["forearm.L", "upperarm.L"], ["hand.L", "forearm.L"], ["forearm.R", "upperarm.R"], ["hand.R", "forearm.R"],
	["shin.L", "thigh.L"], ["foot.L", "shin.L"], ["shin.R", "thigh.R"], ["foot.R", "shin.R"]]
## A joint this near (a share of its height) the middle of the skin both its bones move, each by at least BOTH.
const JOINT_NEAR := 0.1
const BOTH := 0.15
## Its lowest point this near the ground, standing (m).
const GROUND := 0.02
## A material's colour this near the sheet's, each channel.
const COLOUR := 0.012
## Red: a hue this near 0 (degrees), at least this saturated and this bright.
const RED_HUE := 15.0
const RED_SAT := 0.5
const RED_VAL := 0.4
## A triangle shaded flat: its three normals this near each other.
const FLAT := 0.999
## The tiny dog's top under this (m): it can't reach 0.6 m up (Level 2's numbers).
const TINY_REACH := 0.6

var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's dogs, their rigs and looks")
	_run()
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


## The global transform of `node` relative to `root`, outside the tree.
static func _to_root(node: Node3D, root: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != root:
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf


## Every vertex of every mesh under `root`, posed as drawn at rest, in `root`'s space. Skinned meshes by their
## skeleton's rest, their binds and their weights; the rest by their own transform. With `tails` false, a skinned
## vertex whose heaviest weight is on a tail bone is left out.
static func _posed(root: Node3D, tails := true) -> PackedVector3Array:
	var out := PackedVector3Array()
	var meshes: Array = []
	_find(root, "MeshInstance3D", meshes)
	for mi: MeshInstance3D in meshes:
		var mesh := mi.mesh
		if mesh == null:
			continue
		var skel: Skeleton3D = null
		if mi.skin != null and not mi.skeleton.is_empty():
			skel = mi.get_node_or_null(mi.skeleton) as Skeleton3D
		var binds: Array[Transform3D] = []
		var tail_binds: Array[bool] = []
		if skel != null:
			var skel_xf := _to_root(skel, root)
			for b in mi.skin.get_bind_count():
				var bone := mi.skin.get_bind_bone(b)
				if bone < 0:
					bone = skel.find_bone(mi.skin.get_bind_name(b))
				binds.append(skel_xf * skel.get_bone_global_rest(bone) * mi.skin.get_bind_pose(b))
				tail_binds.append(skel.get_bone_name(bone).begins_with("tail"))
		var own := _to_root(mi, root)
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			if skel == null or arrays[Mesh.ARRAY_BONES] == null:
				for v in verts:
					out.append(own * v)
				continue
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var per := bones.size() / verts.size()
			for i in verts.size():
				var p := Vector3.ZERO
				var heaviest := -1.0
				var on_tail := false
				for k in per:
					var w := weights[i * per + k]
					if w > 0.0:
						p += (binds[bones[i * per + k]] * verts[i]) * w
					if w > heaviest:
						heaviest = w
						on_tail = tail_binds[bones[i * per + k]]
				if tails or not on_tail:
					out.append(p)
	return out


## The middle of the skin two bones both move, each by at least BOTH, at rest, in `root`'s space; null if none.
static func _flesh(root: Node3D, skel: Skeleton3D, mi: MeshInstance3D, a: int, b: int) -> Variant:
	var skel_xf := _to_root(skel, root)
	var binds: Array[Transform3D] = []
	var bone_of: Array[int] = []
	for k in mi.skin.get_bind_count():
		var bone := mi.skin.get_bind_bone(k)
		if bone < 0:
			bone = skel.find_bone(mi.skin.get_bind_name(k))
		bone_of.append(bone)
		binds.append(skel_xf * skel.get_bone_global_rest(bone) * mi.skin.get_bind_pose(k))
	var sum := Vector3.ZERO
	var n := 0
	for s in mi.mesh.get_surface_count():
		var arrays := mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var per := bones.size() / verts.size() if verts.size() > 0 else 0
		for i in verts.size():
			var on_a := 0.0
			var on_b := 0.0
			var p := Vector3.ZERO
			for k in per:
				var w := weights[i * per + k]
				var j := bones[i * per + k]
				if bone_of[j] == a:
					on_a += w
				elif bone_of[j] == b:
					on_b += w
				if w > 0.0:
					p += (binds[j] * verts[i]) * w
			if on_a >= BOTH and on_b >= BOTH:
				sum += p
				n += 1
	return sum / n if n > 0 else null


static func _box(points: PackedVector3Array) -> AABB:
	var box := AABB(points[0], Vector3.ZERO)
	for p in points:
		box = box.expand(p)
	return box


static func _red(c: Color) -> bool:
	var hue := c.h * 360.0
	return minf(hue, 360.0 - hue) < RED_HUE and c.s > RED_SAT and c.v > RED_VAL


func _run() -> void:
	# The raccoon as the game draws him: his rig at `size`.
	var raccoon := (load(RACCOON) as PackedScene).instantiate() as Node3D
	var his := _box(_posed(raccoon))
	var his_body := _box(_posed(raccoon, false))
	raccoon.free()
	var his_high := his.size.y * HIS_SIZE
	var his_long := his_body.size.z * HIS_SIZE
	print("the raccoon as drawn: %.3f m high, %.3f m from nose to rump (%.3f m to his tail's tip)" % [his_high,
		his_long, his.size.z * HIS_SIZE])

	var meshes_seen: Array = []
	for key: String in DOGS:
		var d: Dictionary = DOGS[key]
		var file: String = d["file"]
		var scene := load(file) as PackedScene
		_check("%s: %s loads as a scene" % [key, file.get_file()], scene != null)
		if scene == null:
			continue
		var dog := scene.instantiate() as Node3D
		_check_dog(key, d, dog, his_high, his_long, meshes_seen)
		dog.free()
	_check("the three are rigs of their own, each its own mesh", meshes_seen.size() == 3
		and meshes_seen[0] != meshes_seen[1] and meshes_seen[1] != meshes_seen[2]
		and meshes_seen[0] != meshes_seen[2], meshes_seen.size())


func _check_dog(key: String, d: Dictionary, dog: Node3D, his_high: float, his_long: float,
		meshes_seen: Array) -> void:
	# Its skeleton.
	var skels: Array = []
	_find(dog, "Skeleton3D", skels)
	_check("%s: one skeleton" % key, skels.size() == 1, skels.size())
	if skels.size() != 1:
		return
	var skel: Skeleton3D = skels[0]
	var missing: Array[String] = []
	for bone in BONES:
		if skel.find_bone(bone) < 0:
			missing.append(bone)
	var roots: Array[String] = []
	for b in skel.get_bone_count():
		if skel.get_bone_parent(b) < 0:
			roots.append(skel.get_bone_name(b))
	_check("%s: every bone its clips need, `hips` its one root" % key, missing.is_empty() and roots == ["hips"],
		"%d bones, missing %s, roots %s" % [skel.get_bone_count(), missing, roots])

	# Its skin.
	var meshes: Array = []
	_find(dog, "MeshInstance3D", meshes)
	var skinned: Array = meshes.filter(func(m: MeshInstance3D) -> bool:
		return m.skin != null and m.get_node_or_null(m.skeleton) == skel)
	_check("%s: one mesh, skinned on that skeleton" % key, meshes.size() == 1 and skinned.size() == 1,
		"%d meshes, %d skinned on it" % [meshes.size(), skinned.size()])
	if skinned.size() != 1:
		return
	var mi: MeshInstance3D = skinned[0]
	meshes_seen.append(mi.mesh)
	var strays: Array[String] = []
	for b in mi.skin.get_bind_count():
		var bone := mi.skin.get_bind_bone(b)
		if bone < 0 and skel.find_bone(mi.skin.get_bind_name(b)) < 0:
			strays.append(mi.skin.get_bind_name(b))
	var verts := 0
	var off := 0
	var worst := 0.0
	var not_flat := 0
	var tris := 0
	for s in mi.mesh.get_surface_count():
		var arrays := mi.mesh.surface_get_arrays(s)
		var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var per := weights.size() / v.size() if v.size() > 0 else 0
		verts += v.size()
		for i in v.size():
			var sum := 0.0
			for k in per:
				sum += weights[i * per + k]
			worst = maxf(worst, absf(sum - 1.0))
			if absf(sum - 1.0) > 0.01:
				off += 1
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var corners := index.size() if index.size() > 0 else v.size()
		for t in range(0, corners, 3):
			var a := index[t] if index.size() > 0 else t
			var b := index[t + 1] if index.size() > 0 else t + 1
			var c := index[t + 2] if index.size() > 0 else t + 2
			tris += 1
			if normals[a].dot(normals[b]) < FLAT or normals[a].dot(normals[c]) < FLAT:
				not_flat += 1
	_check("%s: every bind one of its bones, every vertex on the skin, its weights adding up to 1" % key,
		strays.is_empty() and off == 0 and verts > 0,
		"%d binds, strays %s; %d vertices, %d off, the worst %.4f" % [mi.skin.get_bind_count(), strays, verts, off,
			worst])
	_check("%s: faceted, every triangle shaded flat" % key, not_flat == 0 and tris > 0,
		"%d triangles, %d not flat" % [tris, not_flat])

	# Standing in its rest pose.
	var box := _box(_posed(dog))
	var skel_xf := _to_root(skel, dog)
	var hips := skel_xf * skel.get_bone_global_rest(skel.find_bone("hips")).origin
	var head := skel_xf * skel.get_bone_global_rest(skel.find_bone("head")).origin
	var ear_l := skel_xf * skel.get_bone_global_rest(skel.find_bone("ear.L")).origin
	var ear_r := skel_xf * skel.get_bone_global_rest(skel.find_bone("ear.R")).origin
	_check("%s: standing, its feet on the ground" % key, absf(box.position.y) < GROUND,
		"its lowest point %.3f m" % box.position.y)
	var joints_off: Array[String] = []
	var joint_worst := 0.0
	for pair: Array in JOINTS:
		var child := skel.find_bone(pair[0])
		var parent := skel.find_bone(pair[1])
		if child < 0 or parent < 0:
			joints_off.append("%s missing" % pair[0])
			continue
		var flesh: Variant = _flesh(dog, skel, mi, child, parent)
		var at := skel_xf * skel.get_bone_global_rest(child).origin
		if flesh == null:
			joints_off.append("%s: no skin on both" % pair[0])
			continue
		var off_by := (at - (flesh as Vector3)).length() / box.size.y
		joint_worst = maxf(joint_worst, off_by)
		if off_by > JOINT_NEAR:
			joints_off.append("%s %.2f" % [pair[0], off_by])
	_check("%s: each joint in the middle of the flesh its two bones move" % key, joints_off.is_empty(),
		"%d joints, the furthest %.3f of its height off%s" % [JOINTS.size(), joint_worst,
			("; " + ", ".join(joints_off)) if not joints_off.is_empty() else ""])
	_check("%s: its nose toward +Z, its left toward +X" % key, head.z > hips.z + 0.05 and ear_l.x > ear_r.x
		and absf(box.get_center().x) < 0.02,
		"head z %.3f, hips z %.3f; ear.L x %.3f, ear.R x %.3f" % [head.z, hips.z, ear_l.x, ear_r.x])

	# Its size against his: what the character sheet gives, each dog's height, and the sausage dog's length.
	var body := _box(_posed(dog, false))
	var high_by := box.size.y / his_high
	var long_by := body.size.z / his_long
	var high: Array = d["high"]
	var sized: bool = high_by >= high[0] and high_by <= high[1]
	if d.has("long"):
		var long: Array = d["long"]
		sized = sized and long_by >= long[0] and long_by <= long[1]
	if key == "tiny":
		sized = sized and box.end.y < TINY_REACH
	_check("%s: its size against his, the character sheet's" % key, sized,
		"%.3f m high (%.2f of his), %.3f m from nose to rump (%.2f of his), %.3f m to its tail's tip, %.3f m wide"
			% [box.size.y, high_by, body.size.z, long_by, box.size.z, box.size.x])

	# Its colours.
	var name: String = d["name"]
	var colours: Dictionary = d["colours"]
	var found := {}
	var reds: Array[String] = []
	for s in mi.mesh.get_surface_count():
		var m := mi.mesh.surface_get_material(s)
		if m == null:
			m = mi.get_active_material(s)
		var mat := m as BaseMaterial3D
		if mat == null:
			continue
		var part := mat.resource_name.trim_prefix(name + "_")
		found[part] = mat.albedo_color
		if _red(mat.albedo_color):
			reds.append("%s %s" % [part, mat.albedo_color.to_html(false)])
	var wrong: Array[String] = []
	for part: String in colours:
		var want := Color(colours[part] as String)
		if not found.has(part):
			wrong.append("%s missing" % part)
			continue
		var got: Color = found[part]
		if absf(got.r - want.r) > COLOUR or absf(got.g - want.g) > COLOUR or absf(got.b - want.b) > COLOUR:
			wrong.append("%s %s, not %s" % [part, got.to_html(false), want.to_html(false)])
	_check("%s: its colours the character sheet's, its collar %s" % [key, "#" + (colours["collar"] as String)],
		wrong.is_empty(), "%d materials; %s" % [found.size(), wrong if not wrong.is_empty() else "as the sheet"])
	_check("%s: nothing red anywhere" % key, reds.is_empty(), reds if not reds.is_empty() else "none")

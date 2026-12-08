extends Node3D
## The camp dressed with props and plants from GGiedrius's "Low Poly Camping & Survival Pack" (itch.io,
## https://ggiedrius.itch.io/lowpoly-camping-survival-pack, 85 props, v1.1), since 26 Nov 2026. The author:
## "the current version we have seems very empty", then "can u add the planks [plants] and assests in the
## camp more ? it feels really empty currently".
##   - Its terms: "Royalty-free for personal and commercial projects. You may not resell or redistribute the
##     raw asset files." This repo is public, so the files live only on disk, in assets/props/camping_pack/
##     (kept out of git: .gitignore). Each prop goes in only if its file is there, so a fresh clone without
##     the pack has the camp as it was.
##   - PROPS says what goes where, from the fire: low things (plants, sleeping bags, the cooking spot) in the
##     foreground, where the camera looks over them; tall and solid ones round the camp's edges, away from
##     the campers' routines and the camp's tasks.
##   - A solid prop has a collider box (it blocks him, and the campers' sight, as any solid thing does), and
##     campsite.gd adds this before it bakes the campers' walkways, so they walk round it.
##   - Each prop sits on the ground (its lowest point there), or `y` up (on a crate or a table's top).
##   - Their look is made matte like the camp's own props (LowPoly.material: rough, no specular), and their
##     palette texture is sampled nearest, so far off its colours don't run into each other.
##   - The lanterns glow (their emissive part, as the pack makes them) and light a little round them
##     (LANTERN_*).
## Presentation only: nothing here is used by a task, and nothing reads it but the walkways' bake and the
## campers' sight.

const DIR := "res://assets/props/camping_pack/SM_%s.glb"
const Player := preload("res://scripts/player.gd")
## Since 29 Nov 2026 (the author: "also many objects there are like that make all solid and interactable for the small
## ones to pick them"):
##   - PICK, the small things: loose, his to bump about and pick up in his jaws (E, as any loot: the "grabbable" group,
##     player.gd `held`), and to drop. Each is a light body (PICK_MASS) round the model's bounds. They're nobody's
##     loot: no task, no twinkle, and caught with one he drops it, and it isn't carried back. A lantern's light goes
##     with it.
##   - SOLID_TO_HIM, the bigger loose things: a box round the model's bounds that stops him.
##   - Both on player.gd PROP_LAYER, which only he runs into, so the people, their sight and their walkways (baked
##     on layer 1) are as they were. The PICK things rest on the ground, the tables and the crates (layer 1).
##   - The plants (ferns, flowers, grass, mushrooms) stay walk-through, and so does the axe on its stump.
const PICK := ["Lantern", "Bread_Loaf", "Apple", "Camping_Stove", "Mug", "Tin_Can_Open", "Kettle"]
const SOLID_TO_HIM := ["Firewood_Split", "Bucket_Wood", "SleepingBag_Rolled"]
const PICK_MASS := 0.25
const PICK_LEAST := 0.14

## The berry bushes (27 Nov 2026, after play: "these bushes seem off the beeries on them", "also ur able to go
## through them that shouldnt happen"):
##   - In the pack's model some berries hang in the air beyond its leaves. TUCKED's models have their berries
##     (each a small loose piece of the mesh, under BERRY across) moved in along the line from the bush's
##     middle till they sit on the leaves, half in them (_tucked); the model's file isn't touched.
##   - They're solid (BUSH_SOLID, at their 1.3 times; a little inside the leaves), so he bumps into them. The
##     ferns, grass, flowers and mushrooms stay walk-through, as low plants.
const TUCKED := ["Berry_Bush"]
const BERRY := 0.1
const BUSH_SOLID := Vector3(0.7, 0.55, 0.65)

## Each prop: its model ("m", the file SM_<m>.glb), where ("at": x, z m from the fire, x east, z south toward
## the camera) and turned ("turn", degrees); optionally raised ("y", m: on a crate or a table), tipped over
## ("tilt", degrees about x, y, z, before it's turned), sized ("scale": the plants, a little bigger than the
## pack's so they read from the game's camera), and solid ("solid": its collider box, m, on the ground under
## it; or "posts": thin posts at its two ends, for the hammock). Nothing solid is within 4 m of the fire.
const PROPS := [
	# Behind the string lights, the camp's back edge.
	{"m": "Fallen_Log_Mossy", "at": Vector2(3.2, -7.8), "turn": 10.0, "solid": Vector3(2.3, 0.55, 0.5)},
	{"m": "Mushroom_Cluster", "at": Vector2(4.7, -7.3), "turn": 40.0, "scale": 1.4},
	{"m": "Fern", "at": Vector2(1.5, -8.5), "turn": 20.0, "scale": 1.4},
	{"m": "Fern", "at": Vector2(-0.6, -7.6), "turn": 200.0, "scale": 1.3},
	{"m": "Fern", "at": Vector2(5.9, -8.4), "turn": 120.0, "scale": 1.4},
	{"m": "Flowers", "at": Vector2(0.5, -6.9), "turn": 30.0, "scale": 1.4},
	{"m": "Grass_Tall", "at": Vector2(-3.1, -8.2), "turn": 0.0, "scale": 1.3},
	{"m": "Berry_Bush", "at": Vector2(7.4, -6.6), "turn": 70.0, "scale": 1.3, "solid": BUSH_SOLID},
	# The back corner behind the party's table: a crate with a lantern on it, and a barrel.
	{"m": "Wooden_Crate", "at": Vector2(-4.9, -6.6), "turn": 15.0, "solid": Vector3(0.6, 0.6, 0.62)},
	{"m": "Lantern", "at": Vector2(-4.85, -6.6), "turn": 30.0, "y": 0.62},
	{"m": "Barrel", "at": Vector2(-5.9, -6.0), "turn": 0.0, "solid": Vector3(0.52, 0.9, 0.52)},
	# The way in from the trail, on the west: a signpost and a notice board.
	{"m": "Signpost", "at": Vector2(-7.6, 3.0), "turn": 60.0, "solid": Vector3(0.14, 1.96, 0.14)},
	{"m": "Notice_Board", "at": Vector2(-8.6, -1.4), "turn": 75.0, "solid": Vector3(1.35, 1.9, 0.25)},
	# Since 30 Nov 2026 no flowers or tuft on the trail here (the author: "just remove flower and grass on the rad"):
	# Flowers at (-9.3, 1.8), 0.83 m in from its edge, and a Grass_Tuft at (-8.3, 2.5), on it, came out.
	{"m": "Flowers", "at": Vector2(-6.9, 4.1), "turn": 90.0, "scale": 1.4},
	{"m": "Grass_Tuft", "at": Vector2(-7.0, -0.6), "turn": 150.0, "scale": 1.6},
	{"m": "Berry_Bush", "at": Vector2(-9.8, -3.2), "turn": 200.0, "scale": 1.3, "solid": BUSH_SOLID},
	{"m": "Fern", "at": Vector2(-7.4, -4.6), "turn": 80.0, "scale": 1.4},
	{"m": "Grass_Tall", "at": Vector2(-9.8, 0.2), "turn": 40.0, "scale": 1.3},
	# The picnic table's north end, away from the cooler: a lantern, a loaf and an apple. Since 7 Dec 2026 the camper's
	# cake stands at its very end (camp_finale.gd CAKE_ON), so the lantern stands nearer the middle (it was at -2.5).
	{"m": "Lantern", "at": Vector2(-5.4, -1.45), "turn": 0.0, "y": 0.638},
	{"m": "Bread_Loaf", "at": Vector2(-5.4, -2.0), "turn": 80.0, "y": 0.638},
	{"m": "Apple", "at": Vector2(-5.8, -1.85), "turn": 0.0, "y": 0.638},
	# The gear corner, north-east. (Its blue tarp came out on 27 Nov 2026, after play: "remove the tent u added
	# the blue tent". Its crate, the rope coil on it and its barrel went the same day to camp_trip.gd, the trip
	# line's task, which builds them with or without the pack: the coil on the barrel, the crate beside it. Its
	# jerrycan and metal bucket came out on 28 Nov 2026, after play, on a screenshot of them: "remove both of
	# these objects".)
	{"m": "Lantern", "at": Vector2(9.9, -4.3), "turn": 0.0},
	# At the bear bag's tree and the camper's tent: mushrooms, ferns, grass and a lantern.
	{"m": "Mushroom_Cluster", "at": Vector2(6.2, -1.5), "turn": 0.0, "scale": 1.3},
	{"m": "Fern", "at": Vector2(5.0, -2.9), "turn": 160.0, "scale": 1.3},
	{"m": "Fern", "at": Vector2(6.6, -0.9), "turn": 20.0, "scale": 1.2},
	{"m": "Grass_Tall", "at": Vector2(9.6, 1.0), "turn": 0.0, "scale": 1.2},
	{"m": "Lantern", "at": Vector2(7.0, 0.5), "turn": 0.0},
	# By the woodpile: a stump with the axe on it, and split logs.
	{"m": "Tree_Stump", "at": Vector2(5.3, 2.0), "turn": 0.0, "solid": Vector3(0.5, 0.45, 0.55)},
	{"m": "Axe", "at": Vector2(5.3, 2.0), "turn": 30.0, "y": 0.45, "tilt": Vector3(90.0, 0.0, 0.0)},
	{"m": "Firewood_Split", "at": Vector2(4.8, 3.1), "turn": 20.0},
	{"m": "Firewood_Split", "at": Vector2(5.8, 2.9), "turn": 110.0},
	{"m": "Bucket_Wood", "at": Vector2(3.3, 3.4), "turn": 0.0},
	# The second tent: a lantern at its door, a rolled sleeping bag, and a little cooking spot. (The sleeping bag
	# laid out beside it came out on 28 Nov 2026, after play, on a screenshot of it: "remove the bed as well".)
	{"m": "Lantern", "at": Vector2(2.4, 4.9), "turn": 0.0},
	{"m": "SleepingBag_Rolled", "at": Vector2(2.0, 7.2), "turn": 70.0},
	{"m": "Camping_Stove", "at": Vector2(1.3, 5.6), "turn": 0.0},
	{"m": "Mug", "at": Vector2(1.6, 5.85), "turn": 40.0},
	{"m": "Tin_Can_Open", "at": Vector2(1.05, 5.85), "turn": 0.0},
	{"m": "Fern", "at": Vector2(2.2, 7.0), "turn": 100.0, "scale": 1.3},
	{"m": "Grass_Tall", "at": Vector2(5.2, 6.9), "turn": 0.0, "scale": 1.2},
	{"m": "Flowers", "at": Vector2(4.4, 4.6), "turn": 60.0, "scale": 1.3},
	# A third tent at the camp's far south edge, with a lantern, a chair and a sleeping bag.
	{"m": "Tent_Dome", "at": Vector2(-2.0, 10.6), "turn": 160.0, "solid": Vector3(2.1, 1.19, 2.2)},
	{"m": "Lantern", "at": Vector2(-0.6, 9.5), "turn": 0.0},
	{"m": "Folding_Chair", "at": Vector2(0.4, 9.9), "turn": 200.0, "solid": Vector3(0.45, 0.89, 0.45)},
	{"m": "SleepingBag_Rolled", "at": Vector2(-3.6, 9.4), "turn": 20.0},
	# Round the fire's south side: a kettle and a mug, and low plants a little further out. Since 29 Nov 2026 the kettle
	# and the mug sit on the log seat there (campsite.gd LOGS, the second; its top 0.34 m up). They'd stood inside it,
	# at (0.1, 1.15) and (0.45, 1.25), which showed once they were loose: it kept pushing them out.
	{"m": "Kettle", "at": Vector2(0.18, 1.04), "turn": -30.0, "y": 0.34},
	{"m": "Mug", "at": Vector2(0.46, 1.23), "turn": 10.0, "y": 0.34},
	{"m": "Fern", "at": Vector2(2.2, 3.6), "turn": 50.0, "scale": 1.2},
	{"m": "Flowers", "at": Vector2(-2.4, 2.1), "turn": 0.0, "scale": 1.3},
	{"m": "Grass_Tuft", "at": Vector2(0.9, 3.2), "turn": 80.0, "scale": 1.6},
	{"m": "Grass_Tall", "at": Vector2(-4.9, 3.3), "turn": 20.0, "scale": 1.2},
	# The south-west corner: a hammock, and plants across the foreground.
	{"m": "Hammock", "at": Vector2(-6.2, 7.6), "turn": 20.0, "posts": true},
	{"m": "Berry_Bush", "at": Vector2(-4.6, 8.8), "turn": 0.0, "scale": 1.3, "solid": BUSH_SOLID},
	{"m": "Berry_Bush", "at": Vector2(3.4, 9.4), "turn": 140.0, "scale": 1.3, "solid": BUSH_SOLID},
	{"m": "Berry_Bush", "at": Vector2(-0.8, 12.0), "turn": 60.0, "scale": 1.3, "solid": BUSH_SOLID},
	{"m": "Fern", "at": Vector2(-1.8, 7.9), "turn": 60.0, "scale": 1.4},
	{"m": "Fern", "at": Vector2(6.2, 10.0), "turn": 300.0, "scale": 1.4},
	{"m": "Fern", "at": Vector2(2.4, 11.0), "turn": 180.0, "scale": 1.4},
	{"m": "Flowers", "at": Vector2(0.4, 6.9), "turn": 0.0, "scale": 1.4},
	{"m": "Flowers", "at": Vector2(-3.0, 6.1), "turn": 45.0, "scale": 1.4},
	{"m": "Flowers", "at": Vector2(4.8, 7.7), "turn": 120.0, "scale": 1.4},
	{"m": "Flowers", "at": Vector2(-5.6, 9.9), "turn": 200.0, "scale": 1.4},
	{"m": "Mushroom_Cluster", "at": Vector2(-2.6, 7.3), "turn": 0.0, "scale": 1.4},
	{"m": "Grass_Tall", "at": Vector2(-7.9, 6.0), "turn": 0.0, "scale": 1.3},
	{"m": "Grass_Tall", "at": Vector2(7.9, 9.6), "turn": 90.0, "scale": 1.3},
	{"m": "Grass_Tall", "at": Vector2(-4.4, 11.6), "turn": 30.0, "scale": 1.3},
	{"m": "Grass_Tuft", "at": Vector2(1.2, 8.5), "turn": 0.0, "scale": 1.6},
	{"m": "Grass_Tuft", "at": Vector2(-5.2, 5.0), "turn": 70.0, "scale": 1.6},
	{"m": "Grass_Tuft", "at": Vector2(-1.2, 5.6), "turn": 10.0, "scale": 1.6},
	{"m": "Grass_Tuft", "at": Vector2(3.0, 8.3), "turn": 120.0, "scale": 1.6},
]
## A lantern's light: its colour, how bright, how far it reaches (m), and how high over its base (m).
const LANTERN_COLOR := Color(1.0, 0.78, 0.46)
const LANTERN_ENERGY := 0.9
const LANTERN_RANGE := 3.2
const LANTERN_HIGH := 0.2
## The hammock's posts: how thick, and how tall (m).
const POST := Vector2(0.12, 1.6)

## Set by campsite.gd: where the fire is (x, z).
var fire := Vector2.ZERO
## How many props went in (none without the pack).
var placed := 0

var _matte := {}
## Each TUCKED model's mesh with its berries sat on its leaves, made once and shared.
var _tucked_meshes := {}


func _ready() -> void:
	for p: Dictionary in PROPS:
		var path := DIR % p.m
		if not ResourceLoader.exists(path):
			continue
		_place(p, load(path) as PackedScene)
		placed += 1


## One prop from PROPS: a body where it goes, turned; the model in it, tipped over, its lowest point on the
## ground (or `y` up); its collider; a lantern's light.
func _place(p: Dictionary, scene: PackedScene) -> void:
	if p.m in PICK:
		_place_loose(p, scene)
		return
	var at: Vector2 = fire + p.at
	var body := StaticBody3D.new() if p.has("solid") or p.has("posts") or p.m in SOLID_TO_HIM else Node3D.new()
	if p.m in SOLID_TO_HIM:
		body.collision_layer = Player.PROP_LAYER
		body.collision_mask = 0
	body.position = Vector3(at.x, 0.0, at.y)
	body.rotation.y = deg_to_rad(p.turn)
	add_child(body)
	var model := scene.instantiate() as Node3D
	body.add_child(model)
	if p.has("tilt"):
		var tilt: Vector3 = p.tilt
		model.rotation = Vector3(deg_to_rad(tilt.x), deg_to_rad(tilt.y), deg_to_rad(tilt.z))
	model.scale = Vector3.ONE * float(p.get("scale", 1.0))
	if p.m in TUCKED:
		for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			mi.mesh = _tucked(mi.mesh)
	var box := _bounds(body, model)
	model.position.y = float(p.get("y", 0.0)) - box.position.y
	_make_matte(model)
	var middle := box.get_center()
	if p.has("solid"):
		var size: Vector3 = p.solid
		_box(body, size, Vector3(middle.x, float(p.get("y", 0.0)) + size.y * 0.5, middle.z))
	elif p.m in SOLID_TO_HIM:
		_box(body, box.size, Vector3(middle.x, float(p.get("y", 0.0)) + box.size.y * 0.5, middle.z))
	if p.has("posts"):
		for side: float in [-1.0, 1.0]:
			_box(body, Vector3(POST.x, POST.y, POST.x),
				Vector3(middle.x + side * (box.size.x * 0.5 - POST.x * 0.5), POST.y * 0.5, middle.z))
	if p.m == "Lantern":
		var light := OmniLight3D.new()
		light.light_color = LANTERN_COLOR
		light.light_energy = LANTERN_ENERGY
		light.omni_range = LANTERN_RANGE
		light.position = Vector3(middle.x, float(p.get("y", 0.0)) + LANTERN_HIGH, middle.z)
		body.add_child(light)


## Since 29 Nov 2026: the PICK things pass through `bodies` (the people), as everything solid to him alone does. They
## rest on layer 1, which the people are on too, so it's done one by one (collision exceptions).
func pass_through(bodies: Array) -> void:
	for loose: RigidBody3D in find_children("*", "RigidBody3D", false, false):
		for body: PhysicsBody3D in bodies:
			loose.add_collision_exception_with(body)


## One of PICK (since 29 Nov 2026): a light body standing where it goes (or `y` up, on a table or a crate), the model in
## it, its lowest point at the body's foot, and a box round it; his to pick up, as loot is, and nobody's.
func _place_loose(p: Dictionary, scene: PackedScene) -> void:
	var at: Vector2 = fire + p.at
	var body := RigidBody3D.new()
	body.mass = PICK_MASS
	body.collision_layer = Player.PROP_LAYER
	body.collision_mask = 1 | Player.PROP_LAYER
	body.position = Vector3(at.x, float(p.get("y", 0.0)), at.y)
	body.rotation.y = deg_to_rad(p.turn)
	add_child(body)
	var model := scene.instantiate() as Node3D
	body.add_child(model)
	model.scale = Vector3.ONE * float(p.get("scale", 1.0))
	var box := _bounds(body, model)
	model.position.y = -box.position.y
	_make_matte(model)
	# A tiny box on the ground jitters and never settles (a mug's, measured): no smaller than PICK_LEAST across.
	var size := Vector3(maxf(box.size.x, PICK_LEAST), box.size.y, maxf(box.size.z, PICK_LEAST))
	var middle := Vector3(box.get_center().x, box.size.y * 0.5, box.get_center().z)
	_box(body, size, middle)
	# In his jaws: by its top, hanging just below and ahead of his mouth (player.gd `_carry`).
	body.set_meta("grab_radius", maxf(box.size.x, box.size.z) * 0.5)
	body.set_meta("hold_offset", -middle + Vector3(0, -box.size.y * 0.3, -0.02))
	body.set_meta("hold_rotation", Vector3.ZERO)
	# Up on a table or a crate, it's his only once he's up there too, as the rope's coil on its barrel is (player.gd
	# `grab_above`).
	if float(p.get("y", 0.0)) > 0.3:
		body.set_meta("grab_above", 0.35)
	body.add_to_group("grabbable")
	if p.m == "Lantern":
		var light := OmniLight3D.new()
		light.light_color = LANTERN_COLOR
		light.light_energy = LANTERN_ENERGY
		light.omni_range = LANTERN_RANGE
		light.position = Vector3(middle.x, LANTERN_HIGH, middle.z)
		body.add_child(light)


## `mesh` with its berries sat on its leaves (TUCKED): its loose pieces under BERRY across are the berries,
## the rest its leaves. Each berry is moved in along the line from the leaves' middle (a third of the way up)
## to where that line last leaves the leaves before reaching it, so it sits half in them. A berry already in
## the leaves stays where it is.
func _tucked(mesh: Mesh) -> Mesh:
	if _tucked_meshes.has(mesh):
		return _tucked_meshes[mesh]
	var out := ArrayMesh.new()
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		if idx.is_empty():
			idx = PackedInt32Array(range(verts.size()))
		# The loose pieces: vertices joined by a triangle, or at the same place (the flat shading's copies).
		var parent: Array[int] = []
		parent.resize(verts.size())
		for i in verts.size():
			parent[i] = i
		var first_at := {}
		for i in verts.size():
			var key := Vector3i((verts[i] * 10000.0).round())
			if first_at.has(key):
				_join(parent, i, first_at[key])
			else:
				first_at[key] = i
		for t in range(0, idx.size(), 3):
			_join(parent, idx[t], idx[t + 1])
			_join(parent, idx[t], idx[t + 2])
		var bounds := {}
		for i in verts.size():
			var r := _root(parent, i)
			bounds[r] = (bounds[r] as AABB).expand(verts[i]) if bounds.has(r) else AABB(verts[i], Vector3.ZERO)
		var berries := {}
		for r: int in bounds:
			if (bounds[r] as AABB).size.length() < BERRY:
				berries[r] = true
		var leaves := PackedVector3Array()
		var leaf_box := AABB()
		for t in range(0, idx.size(), 3):
			if berries.has(_root(parent, idx[t])):
				continue
			for k in 3:
				var v := verts[idx[t + k]]
				leaf_box = leaf_box.expand(v) if not leaves.is_empty() else AABB(v, Vector3.ZERO)
				leaves.append(v)
		var middle := leaf_box.get_center()
		middle.y = leaf_box.position.y + leaf_box.size.y / 3.0
		var moves := {}
		for r: int in berries:
			var c := (bounds[r] as AABB).get_center()
			var dist := c.distance_to(middle)
			if dist < 0.001:
				continue
			var dir := (c - middle) / dist
			var last := -1.0
			for k in range(0, leaves.size(), 3):
				var hit = Geometry3D.ray_intersects_triangle(middle, dir, leaves[k], leaves[k + 1], leaves[k + 2])
				if hit != null:
					var d := (hit as Vector3).distance_to(middle)
					if d < dist:
						last = maxf(last, d)
			if last > 0.0:
				moves[r] = dir * (last - dist)
		for i in verts.size():
			var r := _root(parent, i)
			if moves.has(r):
				verts[i] += moves[r]
		arrays[Mesh.ARRAY_VERTEX] = verts
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.surface_set_material(s, mesh.surface_get_material(s))
	_tucked_meshes[mesh] = out
	return out


static func _root(parent: Array[int], i: int) -> int:
	while parent[i] != i:
		parent[i] = parent[parent[i]]
		i = parent[i]
	return i


static func _join(parent: Array[int], a: int, b: int) -> void:
	var ra := _root(parent, a)
	var rb := _root(parent, b)
	if ra != rb:
		parent[ra] = rb


## The model's bounds in `body`'s space, as it stands in it.
func _bounds(body: Node3D, model: Node3D) -> AABB:
	var to_body := body.global_transform.affine_inverse()
	var box := AABB()
	var first := true
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var b := (to_body * mi.global_transform) * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


## Rough and without specular, like the camp's props, with the palette sampled nearest.
func _make_matte(model: Node3D) -> void:
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if mat == null:
				continue
			if not _matte.has(mat):
				var copy := mat.duplicate() as BaseMaterial3D
				copy.roughness = 1.0
				copy.metallic = 0.0
				copy.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
				copy.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				_matte[mat] = copy
			mi.set_surface_override_material(s, _matte[mat])


func _box(body: Node3D, size: Vector3, at: Vector3) -> void:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = at
	body.add_child(col)

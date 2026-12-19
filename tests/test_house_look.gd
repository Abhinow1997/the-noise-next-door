extends SceneTree
## Level 2's houses, their look (CHANGE-BRIEF.md, revised 18 Dec 2026: "the houses' look"), through the real game from
## F1's city start: the look built once, over the four houses; nothing in it solid, so the town's walkways and
## everyone's sight are as they were, and no light of its own, so the windows stay dark for phase 4 to light; each of
## the four dressed, in its own colour; and nothing drawn low enough for him to walk through it sticks out from a
## house's walls further than he can come to them. How it looks is for eyes, in a windowed run.
##   bash scripts/run-test.sh test_house_look.gd 60

const Highway := preload("res://scripts/highway.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Town := preload("res://scripts/town.gd")
const HouseLook := preload("res://scripts/house_look.gd")
## His height with the beanie on, standing (0.67 m, CHANGE-BRIEF.md's trunk revision), and a little more.
const HIS_HEIGHT := 0.8
## What lies on the ground under this (the porch's deck, its doormat) is walked over.
const GROUND := 0.07
## How many corners at least it draws on each house's back and gable ends.
const DRESSED := 2000

var level: Node
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's houses, their look: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


## How far `p` (the town's own) is out from `rect` (x, z), on the ground's plane; 0 inside it.
static func _out_from(rect: Rect2, p: Vector3) -> float:
	var dx := maxf(rect.position.x - p.x, p.x - rect.end.x)
	var dz := maxf(rect.position.y - p.z, p.z - rect.end.y)
	return maxf(0.0, maxf(dx, dz)) if dx <= 0.0 or dz <= 0.0 else Vector2(dx, dz).length()


func _run() -> void:
	Highway.held_off = true
	CityArrival.held_off = true
	DevMenu._next = "city"
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	for i in 10:
		await physics_frame
	var city: Node3D = level.get("city")
	var player: Node3D = level.get("player")
	var town: Node3D = null
	if city:
		for child in city.get_children():
			if child.get_script() == Town:
				town = child
	var looks: Array[Node] = town.find_children("HouseLook", "", true, false) if town else []
	_check("Level 2 builds the houses' look once, over the four houses (town.gd's)",
		looks.size() == 1 and looks[0].get_script() == HouseLook and looks[0].get_parent() == town,
		"%d, in %s" % [looks.size(), looks[0].get_parent().name if looks.size() == 1 else "-"])
	if looks.size() != 1:
		_finish()
		return
	var look: Node3D = looks[0]

	var solid: Array[Node] = look.find_children("*", "CollisionObject3D", true, false)
	solid.append_array(look.find_children("*", "CollisionShape3D", true, false))
	var meshes: Array[Node] = look.find_children("*", "MeshInstance3D", true, false)
	var lights: Array[Node] = look.find_children("*", "Light3D", true, false)
	_check("nothing in it is solid, so the town's walkways and everyone's sight are as they were; and no light of its own, its windows dark and its lamps off for phase 4 to light",
		solid.is_empty() and lights.is_empty() and not meshes.is_empty(), "%d solid, %d lights; %d meshes" % [solid.size(),
		lights.size(), meshes.size()])

	# Every corner of what it draws, read back off its meshes, with its colour.
	var houses: Array[Rect2] = []
	for x: float in Town.HOUSE_X:
		houses.append(Rect2(x, Town.HOUSE_Z.x, Town.HOUSE, Town.HOUSE_Z.y - Town.HOUSE_Z.x))
	var on_house: Array[int] = []
	var in_colour: Array[bool] = []
	for r in houses:
		on_house.append(0)
		in_colour.append(false)
	var reach: float = 0.2 * float(player.get("size")) if player else 0.16
	var worst := 0.0
	var worst_at := Vector3.ZERO
	var corners := 0
	for mi: MeshInstance3D in meshes:
		var to_town := town.global_transform.affine_inverse() * mi.global_transform
		for s in mi.mesh.get_surface_count():
			var arrays: Array = mi.mesh.surface_get_arrays(s)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			for k in points.size():
				var p := to_town * points[k]
				corners += 1
				var nearest := 0
				var out := INF
				for h in houses.size():
					var o := _out_from(houses[h], p)
					if o < out:
						out = o
						nearest = h
				if out <= 0.6:
					on_house[nearest] += 1
					if k < colours.size() and _same(colours[k], HouseLook.SIDING[nearest]):
						in_colour[nearest] = true
				if p.y > GROUND and p.y < HIS_HEIGHT and out > worst:
					worst = out
					worst_at = p
	_check("each of the four houses dressed (at least %d corners on its walls and roof), each in its own clapboard colour"
		% DRESSED, on_house.all(func(n: int) -> bool: return n >= DRESSED) and in_colour.all(func(b: bool) -> bool:
		return b), "corners %s, own colour %s" % [on_house, in_colour])
	_check("below his height (%.1f m), nothing drawn but what lies on the ground sticks out from a house's walls further than he can come to them (%.2f m)"
		% [HIS_HEIGHT, reach], corners > 0 and worst <= reach, "%d corners, the furthest %.3f m out at %s" % [corners,
		worst, worst_at])
	_finish()


static func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.01 and absf(a.g - b.g) < 0.01 and absf(a.b - b.b) < 0.01


func _finish() -> void:
	print("Level 2's houses, their look: %d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

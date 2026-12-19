extends SceneTree
## Level 2's diner, its look (CHANGE-BRIEF.md, revised 18 Dec 2026: "the diner's look"), through the real game from F1's
## city start: the look built once, over the diner; nothing in it solid, so the town's walkways and everyone's sight
## are as they were; its words in the game's hand; and nothing drawn low enough for him to walk through it sticks out
## from the walls further than he can come to them. How it looks is for eyes, in a windowed run.
##   bash scripts/run-test.sh test_diner_look.gd 60

const Highway := preload("res://scripts/highway.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const Town := preload("res://scripts/town.gd")
const DinerLook := preload("res://scripts/diner_look.gd")
const HAND := "res://assets/fonts/PatrickHand-Regular.ttf"
## His height with the beanie on, standing (0.67 m, CHANGE-BRIEF.md's trunk revision), and a little more.
const HIS_HEIGHT := 0.8

var level: Node
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's diner, its look: the real game, %d physics ticks a second" % Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


## How far `p` (the town's own) is out from the diner's box, on the ground's plane; 0 inside it.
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
	var looks: Array[Node] = town.find_children("DinerLook", "", true, false) if town else []
	_check("Level 2 builds the diner's look once, over the diner (town.gd's)",
		looks.size() == 1 and looks[0].get_script() == DinerLook and looks[0].get_parent() == town,
		"%d, in %s" % [looks.size(), looks[0].get_parent().name if looks.size() == 1 else "-"])
	if looks.size() != 1:
		_finish()
		return
	var look: Node3D = looks[0]

	var solid: Array[Node] = look.find_children("*", "CollisionObject3D", true, false)
	solid.append_array(look.find_children("*", "CollisionShape3D", true, false))
	var meshes: Array[Node] = look.find_children("*", "MeshInstance3D", true, false)
	var lights: Array[Node] = look.find_children("*", "OmniLight3D", true, false)
	_check("nothing in it is solid: no body and no shape, so the town's walkways and everyone's sight are as they were",
		solid.is_empty() and not meshes.is_empty(), "%d solid; %d meshes, %d lights" % [solid.size(), meshes.size(),
		lights.size()])

	var words: Array[Node] = look.find_children("*", "Label3D", true, false)
	var texts := []
	var in_hand := not words.is_empty()
	for w: Label3D in words:
		texts.append(w.text.replace("\n", " "))
		in_hand = in_hand and w.font != null and w.font.resource_path == HAND
	_check("its words, the name on its sign and \"Open\", in the game's hand (Patrick Hand)",
		in_hand and "Bottomless Cup" in texts and "Open" in texts, texts)

	# Every corner of what it draws, read back off its meshes: below his height, none further out from the walls than
	# he can come to them side-on (his capsule's radius).
	var reach: float = 0.2 * float(player.get("size")) if player else 0.16
	var rect: Rect2 = Town.DINER
	var worst := 0.0
	var worst_at := Vector3.ZERO
	var corners := 0
	for mi: MeshInstance3D in meshes:
		var to_town := town.global_transform.affine_inverse() * mi.global_transform
		for s in mi.mesh.get_surface_count():
			var points: PackedVector3Array = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for q in points:
				var p := to_town * q
				corners += 1
				if p.y < HIS_HEIGHT and p.distance_to(Vector3(Town.NEON_POST.x, p.y, Town.NEON_POST.y)) > 0.2:
					var out := _out_from(rect, p)
					if out > worst:
						worst = out
						worst_at = p
	_check("below his height (%.1f m), nothing drawn sticks out from the diner's walls further than he can come to them (%.2f m)"
		% [HIS_HEIGHT, reach], corners > 0 and worst <= reach, "%d corners, the furthest %.3f m out at %s" % [corners,
		worst, worst_at])
	_finish()


func _finish() -> void:
	print("Level 2's diner, its look: %d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

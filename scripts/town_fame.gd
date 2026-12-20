extends Node3D
## The town's photos and posters, his fame (since 19 Dec 2026; CHANGE-BRIEF.md, "what phase 3 of the city builds, its last
## piece, photos and posters"). The canvas's Rules: "Whoever sees him snaps a photo: a flash, a click. Every 3 photos a
## lamppost poster goes up, his face in the beanie: how the camper finds him." The GDD: "whenever a neighbour sees him,
## they snap a photo. It's a consequence of being seen, not a task". STORYBOARD.md: "a lamppost poster showing only his
## picture in the beanie", "the same picture everywhere it appears".
##   - **Who snaps him:** the neighbours, from their lit windows (house_windows.gd `snapped`), and the customer on the
##     patio, with her phone (her cone's `spotted`), at most one each every PHOTO_GAP. The cook and the catcher are at
##     work, and snap none.
##   - **Her flash:** a white burst of light from her phone as she snaps him, going with it. The windows flash their own.
##   - **Posters:** for every POSTER_EVERY photos, a poster goes up on the lamppost nearest where the last of them was
##     snapped that has room: the beanie photo (assets/textures/beanie_photo.png, tools/blender/render_beanie_photo.py)
##     on a sheet of paper, on the post's face toward the camera, SLOTS a post. It pops up over POP.
##   - **The lampposts:** town.gd's streetlight at the back lane's mouth, and the canvas map's four others (POSTS), in grey
##     as town.gd's is: each post solid on layer 1, its arm and lamp drawn only. Built by city.gd before the town, so the
##     town's walkways go round them. Their light is the town's light, the next piece.
## It decides nothing: what it counts and puts up is presentation, and nobody reads it in Level 2. Each poster, flash
## and post is placed only here.

const Town := preload("res://scripts/town.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")

signal photo_taken(count: int, at: Vector3)
signal poster_up(post: int, slot: int)

const PHOTO := "res://assets/textures/beanie_photo.png"
const PHOTO_GAP := 2.0
const POSTER_EVERY := 3
## The canvas map's other four streetlights, each [where its post stands, which way its arm reaches]: on the sidewalk by
## the patio, over the frontage road; between the back lane and the car park; at the pocket park's north-west corner,
## by its path's mouth (the map's "the poster"); at the park's north edge. The last three reach over the lane.
const POSTS: Array = [
	[Vector2(28.75, -15.2), Vector2(-1, 0)],
	[Vector2(43.5, 2.3), Vector2(0, -1)],
	[Vector2(55.7, 2.3), Vector2(0, -1)],
	[Vector2(73.5, 2.3), Vector2(0, -1)],
]
const POST_HALF := 0.07
const POST_HIGH := 4.8
const ARM := 1.6
## Where on a post its posters go, each up from the ground; how far out from the post's face.
const SLOTS: Array[float] = [1.55, 0.98, 2.12]
const ON_POST := 0.006
const PAPER := Vector2(0.44, 0.56)
const PICTURE := Vector2(0.38, 0.475)
const PICTURE_UP := 0.02
const PAPER_COLOR := Color("efe9da")
const TAPE := Color("d9d6cc")
## How much the paper and the picture glow of their own, so they read at night.
const GLOW := 0.3
const POP := 0.35
const FLASH := 0.25
const FLASH_LIGHT := 6.0
const FLASH_WHITE := Color("f4f8ff")
## Her flash, over her phone, as it goes with her hands.
const FLASH_UP := Vector3(0.0, 0.1, 0.0)

## Set by main.gd: the town's hearing and seeing, the windows, and the customer's eyes and phone.
var folk
var windows: Node

var clock := 0.0
var tick := 0
## Every photo snapped: [tick, who, where he was].
var photos: Array = []
## Every poster up: [tick, its post (0 is town.gd's streetlight), its slot, the poster].
var posters: Array = []
## The lampposts' feet, town.gd's streetlight first, then POSTS.
var post_at: Array[Vector2] = []
## Each post's body (null for town.gd's).
var bodies: Array = []

var _last_snap := {}
var _flash: OmniLight3D
var _flash_t := 0.0
var _phone: Node3D
var _picture: Texture2D


func _ready() -> void:
	process_physics_priority = 1
	_picture = load(PHOTO) if ResourceLoader.exists(PHOTO) else null
	post_at.append(Town.STREETLIGHT)
	bodies.append(null)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Array in POSTS:
		_build_post(st, p[0], p[1])
	var mesh := MeshInstance3D.new()
	mesh.name = "Lampposts"
	mesh.mesh = LowPoly.commit(st)
	add_child(mesh)
	_flash = OmniLight3D.new()
	_flash.name = "PhoneFlash"
	_flash.light_color = FLASH_WHITE
	_flash.omni_range = 4.0
	_flash.omni_attenuation = 1.2
	_flash.light_energy = 0.0
	_flash.visible = false
	add_child(_flash)


## The windows' photos count (house_windows.gd `snapped`).
func watch_windows(w: Node) -> void:
	windows = w
	w.snapped.connect(func(house: int, at: Vector3) -> void: snap("house %d" % (house + 1), at, false))


## The customer's photos count: her cone's spotting him, her phone flashing.
func watch_phone(who: String, eyes: Node, phone: Node3D) -> void:
	_phone = phone
	eyes.spotted.connect(func(body: Node3D) -> void: snap(who, body.global_position, true))


## Someone (`who`) snaps him at `at`; with `flash`, from the customer's phone.
func snap(who: String, at: Vector3, flash: bool) -> void:
	if clock < float(_last_snap.get(who, -INF)) + PHOTO_GAP:
		return
	_last_snap[who] = clock
	photos.append([tick, who, at])
	photo_taken.emit(photos.size(), at)
	if flash and _phone and is_instance_valid(_phone):
		_flash.global_position = _phone.global_position + FLASH_UP
		_flash_t = FLASH
	if photos.size() % POSTER_EVERY == 0:
		_put_up(at)


func _physics_process(delta: float) -> void:
	clock += delta
	tick += 1


func _process(delta: float) -> void:
	_flash_t = maxf(_flash_t - delta, 0.0)
	if _flash_t > 0.0 and _phone and is_instance_valid(_phone):
		_flash.global_position = _phone.global_position + FLASH_UP
	_flash.light_energy = FLASH_LIGHT * _flash_t / FLASH
	_flash.visible = _flash_t > 0.0
	for p: Array in posters:
		var node: Node3D = p[3]
		var age: float = float(node.get_meta("age", 0.0)) + delta
		node.set_meta("age", age)
		var k := clampf(age / POP, 0.0, 1.0)
		# Up from a fifth of its size with a little overshoot, as if slapped on.
		var s := lerpf(0.2, 1.0, 1.0 - pow(1.0 - k, 3.0)) + 0.12 * sin(k * PI)
		node.scale = Vector3.ONE * (1.0 if k >= 1.0 else s)


## The next poster, on the lamppost nearest `at` with a slot free.
func _put_up(at: Vector3) -> void:
	var best := -1
	var best_d := INF
	for i in post_at.size():
		if _used(i) >= SLOTS.size():
			continue
		var d := post_at[i].distance_to(Vector2(at.x, at.z))
		if d < best_d:
			best_d = d
			best = i
	if best < 0:
		return
	var slot := _used(best)
	var poster := _poster(best, slot)
	add_child(poster)
	posters.append([tick, best, slot, poster])
	poster_up.emit(best, slot)


func _used(post: int) -> int:
	return posters.filter(func(p: Array) -> bool: return p[1] == post).size()


## A poster: the paper, the beanie photo on it, two strips of tape; on post `post`'s face toward the camera, slot `slot`
## up, a little askew.
func _poster(post: int, slot: int) -> Node3D:
	var foot := post_at[post]
	var poster := Node3D.new()
	poster.name = "Poster%d_%d" % [post, slot]
	poster.position = Vector3(foot.x, SLOTS[slot], foot.y + POST_HALF + ON_POST)
	poster.rotation.z = deg_to_rad([-3.0, 4.0, -5.0][slot] + 2.0 * post)
	poster.scale = Vector3.ONE * 0.2
	var paper := MeshInstance3D.new()
	paper.name = "Paper"
	var box := BoxMesh.new()
	box.size = Vector3(PAPER.x, PAPER.y, 0.004)
	paper.mesh = box
	paper.material_override = _material(PAPER_COLOR, null)
	poster.add_child(paper)
	var picture := MeshInstance3D.new()
	picture.name = "Picture"
	var quad := QuadMesh.new()
	quad.size = PICTURE
	picture.mesh = quad
	picture.position = Vector3(0.0, PICTURE_UP, 0.0025)
	picture.material_override = _material(Color.WHITE, _picture)
	poster.add_child(picture)
	for side in [-1.0, 1.0]:
		var tape := MeshInstance3D.new()
		var strip := BoxMesh.new()
		strip.size = Vector3(0.1, 0.035, 0.002)
		tape.mesh = strip
		tape.position = Vector3(side * (PAPER.x * 0.5 - 0.03), PAPER.y * 0.5 - 0.01, 0.003)
		tape.rotation.z = side * deg_to_rad(-35.0)
		tape.material_override = _material(TAPE, null)
		poster.add_child(tape)
	for m: MeshInstance3D in poster.find_children("*", "MeshInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return poster


func _material(color: Color, texture: Texture2D) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = GLOW
	if texture:
		mat.albedo_texture = texture
		mat.emission_texture = texture
	return mat


## A lamppost at `foot`, its arm reaching `way`: the post solid on layer 1, its arm and lamp drawn, in grey as town.gd's.
func _build_post(st: SurfaceTool, foot: Vector2, way: Vector2) -> void:
	var p := Vector3(foot.x, 0.0, foot.y)
	var body := StaticBody3D.new()
	body.name = "Lamppost%d" % post_at.size()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(POST_HALF * 2.0, POST_HIGH, POST_HALF * 2.0)
	shape.shape = box
	shape.position = Vector3(0.0, POST_HIGH * 0.5, 0.0)
	body.add_child(shape)
	body.position = p
	add_child(body)
	bodies.append(body)
	post_at.append(foot)
	_box(st, p + Vector3(-POST_HALF, 0.0, -POST_HALF), p + Vector3(POST_HALF, POST_HIGH, POST_HALF), Town.POST_GREY)
	var top := POST_HIGH - 0.1
	var end := p + Vector3(way.x, 0.0, way.y) * ARM
	var side := Vector3(-way.y, 0.0, way.x) * 0.04
	_box(st, p + side + Vector3(0.0, top - 0.06, 0.0), end - side + Vector3(0.0, top + 0.02, 0.0), Town.POST_GREY)
	var lamp := end + Vector3(0.0, top - 0.06, 0.0)
	var along := Vector3(absf(way.x), 0.0, absf(way.y)) * 0.28 + Vector3(absf(way.y), 0.0, absf(way.x)) * 0.16
	_box(st, lamp - along + Vector3(0.0, -0.12, 0.0), lamp + along, Town.POST_GREY)
	var inner := along - Vector3(0.03, 0.0, 0.03)
	_box(st, lamp - inner + Vector3(0.0, -0.15, 0.0), lamp + inner + Vector3(0.0, -0.12, 0.0), Town.LAMP)


func _box(st: SurfaceTool, a: Vector3, b: Vector3, color: Color) -> void:
	var lo := a.min(b)
	var hi := a.max(b)
	LowPoly.add_box(st, Transform3D(Basis(), (lo + hi) * 0.5), hi - lo, color)

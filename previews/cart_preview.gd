extends Node3D
## The car park's shopping cart at the game camera, at night, for the author's eyes (CHANGE-BRIEF.md, revised 20 Dec 2026:
## "what the city builds, the car park's shopping cart"). Till piece 2 it was a grey mock-up of the car park, made before
## any of it was built, which the layout was chosen from (its stills: design/level2/cart/mock_layout.png, mock_cart.png).
## Since piece 2 it shows the real car park (car_park.gd, built by the game's own Level 2, main.tscn instanced as Level and
## started at F1's city point) with two copies of the raccoon at his size and night tint: one in the stray cart's basket,
## in his `ride`, where the game puts him (shopping_cart.gd `seat`); and one up on his hind legs behind a second cart, in
## his `cart_push`, where he pushes it from (`push_spot`), held at `--cart-frame`'s point of it (0 to 1). Each labelled.
## The camera is held at the game camera's pitch, yaw, field of view and aim (main.gd, _place_camera()), at `zoom` times
## its distance, aimed at `aim` on the ground. Run it with F1's city point:
##   ..\Godot\Godot_v4.7.2-stable_win64_console.exe --path . --resolution 1280x720
##     res://previews/cart_preview.tscn -- --dev-start=city [--cart-zoom=0.6] [--cart-aim=36.3,10.6] [--cart-frame=0.25]
## and for a still, add main.gd's `--screenshot=<file>.png --shot-frame=90`. It moves only the camera and adds its own
## nodes; the copies' players are its own. It writes nothing to the game. Written by Claude Code on 20 Dec 2026.

const Main := preload("res://scripts/main.gd")
const RaccoonModel := preload("res://scripts/raccoon_model.gd")
const ShoppingCart := preload("res://scripts/shopping_cart.gd")
const Night := preload("res://scripts/night.gd")
const FONT := preload("res://assets/fonts/PatrickHand-Regular.ttf")

## The second cart, the one he's pushing: its middle, its front facing east.
const PUSHED_AT := Vector3(38.6, 0.0, 10.6)

@export var zoom := 0.6
@export var aim := Vector3(36.4, 0.0, 10.6)
@export var frame := 0.25

@onready var level: Node3D = $Level
var _models: Array[RaccoonModel] = []


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--cart-zoom="):
			zoom = float(arg.get_slice("=", 1))
		elif arg.begins_with("--cart-aim="):
			var xz := arg.get_slice("=", 1).split(",")
			aim = Vector3(float(xz[0]), 0.0, float(xz[1]))
		elif arg.begins_with("--cart-frame="):
			frame = float(arg.get_slice("=", 1))
	var park: Node = level.city.get("car_park")
	var cart: ShoppingCart = park.cart
	cart.put(Transform3D(Basis(Vector3.UP, -PI / 2.0), cart.global_position))
	_copy("ride", cart.seat(), "riding")
	var pushed := MeshInstance3D.new()
	pushed.mesh = ShoppingCart.look()
	add_child(pushed)
	pushed.global_transform = Transform3D(Basis(Vector3.UP, -PI / 2.0), PUSHED_AT)
	var behind := PUSHED_AT - Vector3.RIGHT * ShoppingCart.PUSH_AT
	_copy("cart_push", Transform3D(Basis(Vector3.UP, -PI / 2.0), behind), "pushing")


## A copy of him, playing `clip`, placed at `at`, labelled.
func _copy(clip: String, at: Transform3D, text: String) -> void:
	var holder := Node3D.new()
	add_child(holder)
	holder.global_transform = at
	var model := RaccoonModel.new()
	model.scale = Vector3.ONE * float(level.player.size)
	model.forced_animation = clip
	holder.add_child(model)
	if Main.NIGHT:
		Night.tint_raccoon(model)
	_models.append(model)
	var label := Label3D.new()
	label.text = text
	label.font = FONT
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 44
	label.outline_size = 10
	label.pixel_size = 0.004
	add_child(label)
	label.global_position = at.origin + Vector3.UP * 1.45


## Runs after the level's own _process (process_priority 100 in the scene): the pushing copy held at `frame` of its clip,
## and the camera moved off him every frame.
func _process(_delta: float) -> void:
	var anim: AnimationPlayer = _models[1].get("_anim") if _models.size() > 1 else null
	if anim and anim.assigned_animation == "cart_push":
		anim.seek(frame * anim.current_animation_length, true)
	var camera: Camera3D = level.camera
	var pitch := deg_to_rad(level.camera_pitch)
	var back := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(level.camera_yaw))
	var focus := aim + Main.PIVOT - back * float(level.camera_ahead)
	camera.fov = level.camera_fov
	camera.global_position = focus + (back * cos(pitch) + Vector3.UP * sin(pitch)) * float(level.camera_distance) * zoom
	camera.look_at(focus)

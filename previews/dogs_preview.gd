extends Node3D
## Level 2's three dogs beside the raccoon, at the game camera, at night (CHANGE-BRIEF.md, revised 18 Dec 2026: "what
## phase 5 of the city builds, its first piece, the three dogs' rigs and looks"), for the author's eyes.
## The background is the game's own Level 2 (main.tscn, instanced as Level, started at F1's city point): the town at
## night, with its light and haze, as in play. In a row across the view in the back lane at `center`, side on and
## turned a little toward the camera as he is at his start: a copy of his model (scripts/raccoon_model.gd) at his size
## and night tint, standing, then the sausage dog, the tiny dog and the big dog, each its .glb as imported
## (tools/blender/build_dogs.py), playing its clips (tools/blender/animate_dogs.py; CHANGE-BRIEF.md, revised 18 Dec 2026:
## "what phase 5 of the city builds, its second piece, the dogs' clips"): each of the ten in turn, `CYCLE` seconds
## each, or one held with `--dogs-clip=<name>`. Over each is its name, and the clip the dogs are playing.
## The camera is held on the row at the game camera's pitch, yaw, field of view and aim (main.gd, _place_camera()),
## at `zoom` times its distance (the wheel's 0.5 to 1.6), aimed `shift` metres along the row from its middle.
## main.gd shows the title screen when it gets no `--` argument, so run it with F1's city point:
##   ..\Godot\Godot_v4.7.2-stable_win64_console.exe --path . --resolution 1280x720
##     res://previews/dogs_preview.tscn -- --dev-start=city [--dogs-zoom=0.5] [--dogs-shift=1.9] [--dogs-clip=walk]
## and for a still, add main.gd's `--screenshot=<file>.png --shot-frame=90`. It moves only the camera and adds its own
## nodes: it writes nothing to the game. Each dog here is its own copy, and this script its AnimationPlayer's one writer.
## Written by Claude Code on 18 Dec 2026.

const Main := preload("res://scripts/main.gd")
const RaccoonModel := preload("res://scripts/raccoon_model.gd")
const Night := preload("res://scripts/night.gd")
const FONT := preload("res://assets/fonts/PatrickHand-Regular.ttf")
## Left to right across the view: who, its .glb (none for him), and how long it is, nose to tail's tip (m).
const ROW := [
	["Raccoon", "", 1.35],
	["Sausage dog", "res://assets/characters/dog_sausage.glb", 1.06],
	["Tiny dog", "res://assets/characters/dog_tiny.glb", 0.39],
	["Big dog", "res://assets/characters/dog_big.glb", 1.44],
]
## Between one and the next, past their lengths (m).
const GAP := 0.45
## The dogs' clips, in the order they're shown, and how long each is shown (s). wake plays once, then holds.
const CLIPS := ["idle", "walk", "run", "track", "sniff", "bark", "bark_up", "sit", "sleep", "wake"]
const CYCLE := 4.0

## The middle of the row, on the back lane's floor, by lot 2's gate.
@export var center := Vector3(58.0, 0.0, -1.2)
## The camera's distance, times the game camera's (the wheel's zoom).
@export var zoom := 1.0
## Where the camera's aimed, along the row from its middle (m), for a close look at one of them.
@export var shift := 0.0

## The one clip to hold, or "" to show each in turn.
@export var clip := ""

@onready var level: Node3D = $Level
var players: Array[AnimationPlayer] = []
var labels: Array[Label3D] = []
var shown := -1
var clock := 0.0


## Runs after Level's _ready (it's a child), so the city and the player are built.
func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--dogs-zoom="):
			zoom = float(arg.get_slice("=", 1))
		elif arg.begins_with("--dogs-shift="):
			shift = float(arg.get_slice("=", 1))
		elif arg.begins_with("--dogs-clip="):
			clip = arg.get_slice("=", 1)
	var yaw := deg_to_rad(level.camera_yaw)
	var across := Vector3.RIGHT.rotated(Vector3.UP, yaw)
	var width := 0.0
	for who in ROW:
		width += float(who[2])
	width += GAP * (ROW.size() - 1)
	var at := -width / 2.0
	for who in ROW:
		var length := float(who[2])
		var holder := Node3D.new()
		holder.name = String(who[0]).replace(" ", "")
		add_child(holder)
		holder.global_position = center + across * (at + length / 2.0)
		# As he faces at his start (main.gd: -122 deg with the camera's -14), side on and turned a little toward the camera.
		holder.rotation.y = yaw - deg_to_rad(108.0)
		at += length + GAP
		var top := 0.0
		if String(who[1]).is_empty():
			var model := RaccoonModel.new()
			model.scale = Vector3.ONE * float(level.player.size)
			model.forced_animation = "idle"
			holder.add_child(model)
			if Main.NIGHT:
				Night.tint_raccoon(model)
			top = 0.62
		else:
			var dog := (load(who[1]) as PackedScene).instantiate() as Node3D
			# Its nose is toward +Z; his model's toward -Z (raccoon_model.gd turns his rig round), so the dog turns too.
			dog.rotation.y = PI
			holder.add_child(dog)
			var player := dog.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
			players.append(player)
			var meshes := dog.find_children("*", "MeshInstance3D", true, false)
			for mi: MeshInstance3D in meshes:
				top = maxf(top, mi.get_aabb().end.y)
		var label := Label3D.new()
		label.text = who[0]
		label.font = FONT
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.font_size = 40
		label.outline_size = 10
		label.pixel_size = 0.004
		add_child(label)
		label.global_position = holder.global_position + Vector3.UP * (top + 0.25)
		if not String(who[1]).is_empty():
			labels.append(label)
	_show(CLIPS.find(clip) if clip in CLIPS else 0)


## Every dog plays clip i of CLIPS from its start, its label naming it.
func _show(i: int) -> void:
	shown = i
	clock = 0.0
	for player in players:
		player.play(CLIPS[i])
	for k in labels.size():
		labels[k].text = "%s: %s" % [ROW[k + 1][0], CLIPS[i]]


## Runs after the level's own _process (process_priority 100 in the scene), so the camera the level placed on the
## raccoon is moved onto the row every frame.
func _process(delta: float) -> void:
	clock += delta
	if clip.is_empty() and clock >= CYCLE:
		_show((shown + 1) % CLIPS.size())
	var camera: Camera3D = level.camera
	var pitch := deg_to_rad(level.camera_pitch)
	var back := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(level.camera_yaw))
	var across := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(level.camera_yaw))
	var focus := center + across * shift + Main.PIVOT - back * float(level.camera_ahead)
	camera.fov = level.camera_fov
	camera.global_position = focus + (back * cos(pitch) + Vector3.UP * sin(pitch)) * float(level.camera_distance) * zoom
	camera.look_at(focus)

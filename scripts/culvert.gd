extends Node3D
## Level 2's culvert under the highway, in grey (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase 2 of the city builds,
## the culvert, the grate and the kerb drain"; Level 2's revision, beat 2: "down the verge to the stream's culvert, 6 s in
## the dark, his eyes up at the median's grate", and C10). Its places are the canvas's, on its level map at z 22.8.
##
## The stream comes down the bank into the culvert's mouth, on the verge. Sneaking (Ctrl) into the mouth, he's in: out of
## sight and the keys held, he goes under the southbound lanes, looks up through the grate in the median (his eyes show
## there), goes on under the northbound lanes and the town fence, and comes out of the kerb drain on the kerb strip, TIME
## after he went in. It's one way: the drain's too small to get back into.
##
## It decides when he goes in (as highway.gd decides a hit); player.gd moves him (`crawl`), as it's the only thing that
## moves him: flat hops with his collider off, so nothing stops him and no car hits him (highway.gd skips him while he
## hops). The eyes at the grate are drawn from where he is, and decide nothing. city.gd builds it; main.gd gives it him.

const LowPoly := preload("res://scripts/lowpoly.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")

## The culvert's line under the highway (z), 23 m south of where Level 2 opens on the canvas.
const LINE_Z := 22.8
## Its mouth on the verge: the headwall's face toward the bank (x), how deep, high and wide the headwall is, and the
## pipe's opening in it, its radius (its bottom on the ground).
const MOUTH_X := -3.3
const HEADWALL := Vector3(1.0, 1.1, 2.4)
const MOUTH_R := 0.42
## Where he goes in from: up to ENTER.x in front of the headwall's face, within ENTER.y of the opening's middle (z),
## sneaking, the move keys pointing in (at least IN_WAY of them).
const ENTER := Vector2(0.75, 0.35)
const IN_WAY := 0.6
## The grate in the median, on its west side by the barrier's foot (x from, z from, wide, long): the canvas draws it
## under the barrier's line, where the barrier would hide it, so it's beside it.
const GRATE := Rect2(7.1, 22.4, 0.5, 0.8)
## The kerb drain past the town fence, on the kerb strip: its box (x, z), how high, its slot on its east face; where he
## comes out of it, facing east.
const DRAIN := Rect2(21.6, 22.4, 1.0, 0.8)
const DRAIN_HIGH := 0.35
const OUT_AT := Vector2(23.0, 22.8)
## From going in to coming out of the drain (the canvas's 6 s), and of it, how long he stops under the grate looking up.
const TIME := 6.0
const GRATE_LOOK := 0.8
## His eyes at the grate: how far from its middle (x) he is when they show, and how far apart they are.
const EYES_NEAR := 0.6
const EYES_APART := 0.07
## The stream: how wide, and from how far back in the forest (x) it runs down to the mouth.
const STREAM_WIDE := 0.8
const STREAM_FROM := -14.0

const CONCRETE := Color("7d7c75")
const COPING := Color("8d8c85")
const DARK := Color("0b0c0f")
const GRATE_METAL := Color("6b6d70")
const STREAM := Color("2c4550")
const EYE := Color("f2e6b8")

## Who goes through it (player.gd), set by main.gd.
var player: Node3D
## How many times he's gone in, and the physics tick he last went in on (for its test).
var went_in := 0
var went_in_tick := -1
## His eyes under the grate, shown while he's under it.
var eyes: Node3D
## The kerb drain's body, and the mouth's (both on layer 1).
var mouth_body: StaticBody3D
var drain_body: StaticBody3D

var _tick := 0


func _ready() -> void:
	# After he's moved on each tick (player.gd), so his eyes are where he is, and he goes in from where he's got to.
	process_physics_priority = 1
	mouth_body = _body("CulvertMouth")
	drain_body = _body("KerbDrain")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_build_mouth(st)
	_build_stream(st)
	_build_grate(st)
	_build_drain(st)
	var grey := MeshInstance3D.new()
	grey.name = "CulvertGreyMesh"
	grey.mesh = LowPoly.commit(st)
	add_child(grey)
	_build_eyes()
	# Its Ctrl over the mouth, as the squeezes' (camp_input.gd, the "squeeze" group), saying what it does.
	var marker := Node3D.new()
	marker.name = "CulvertMarker"
	marker.position = Vector3(MOUTH_X - 0.3, 0.3, LINE_Z)
	marker.set_meta("prompt", "Sneak in")
	marker.add_to_group("squeeze")
	add_child(marker)


func _body(called: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = called
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	return body


func _box(st: SurfaceTool, body: StaticBody3D, a: Vector3, b: Vector3, color := Color.TRANSPARENT) -> void:
	var size := (b - a).abs()
	var mid := (a + b) * 0.5
	if color.a > 0.0:
		LowPoly.add_box(st, Transform3D(Basis(), mid), size, color)
	if body:
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		col.position = mid
		body.add_child(col)


# --- What's built -------------------------------------------------------------------------------------------------

## The headwall on the verge, solid, its face toward the bank, the pipe's dark opening in it at the ground, a rim round
## it, its coping over it.
func _build_mouth(st: SurfaceTool) -> void:
	var half := HEADWALL.z * 0.5
	_box(st, mouth_body, Vector3(MOUTH_X, 0.0, LINE_Z - half), Vector3(MOUTH_X + HEADWALL.x, HEADWALL.y, LINE_Z + half),
		CONCRETE)
	_box(st, null, Vector3(MOUTH_X - 0.06, HEADWALL.y, LINE_Z - half - 0.06), Vector3(MOUTH_X + HEADWALL.x + 0.06,
		HEADWALL.y + 0.1, LINE_Z + half + 0.06), COPING)
	# The opening: a half disc standing on the ground, and its rim.
	var face := MOUTH_X - 0.012
	var mid := Vector3(face, 0.0, LINE_Z)
	var sides := 16
	for k in sides:
		var a := PI * k / sides
		var b := PI * (k + 1) / sides
		var pa := mid + Vector3(0.0, sin(a), cos(a)) * MOUTH_R
		var pb := mid + Vector3(0.0, sin(b), cos(b)) * MOUTH_R
		LowPoly.add_tri(st, mid + Vector3(0.0, 0.002, 0.0), pa, pb, mid + Vector3(1.0, 0.2, 0.0), DARK)
		var ra := mid + Vector3(-0.01, sin(a), cos(a)) * (MOUTH_R + 0.07)
		var rb := mid + Vector3(-0.01, sin(b), cos(b)) * (MOUTH_R + 0.07)
		var pa2 := pa + Vector3(-0.01, 0.0, 0.0)
		var pb2 := pb + Vector3(-0.01, 0.0, 0.0)
		LowPoly.add_tri(st, pa2, ra, rb, mid + Vector3(1.0, 0.2, 0.0), COPING)
		LowPoly.add_tri(st, pa2, rb, pb2, mid + Vector3(1.0, 0.2, 0.0), COPING)


## The stream, from the forest over the bank, down its face and along the verge into the mouth: drawn only.
func _build_stream(st: SurfaceTool) -> void:
	var foot := -ChaseLane.VERGE
	var lip := foot - ChaseLane.BANK_FACE
	var w := STREAM_WIDE * 0.5
	var y := ChaseLane.BANK + 0.012
	ChaseLane.flat_strip(st, STREAM_FROM, lip, LINE_Z - w, LINE_Z + w, y, STREAM)
	var a := Vector3(lip, y, LINE_Z - w)
	var b := Vector3(lip, y, LINE_Z + w)
	var c := Vector3(foot + 0.05, 0.012, LINE_Z + w)
	var d := Vector3(foot + 0.05, 0.012, LINE_Z - w)
	var inside := Vector3(lip - 1.0, 0.0, LINE_Z)
	LowPoly.add_tri(st, a, b, c, inside, STREAM)
	LowPoly.add_tri(st, a, c, d, inside, STREAM)
	ChaseLane.flat_strip(st, foot, MOUTH_X, LINE_Z - w, LINE_Z + w, 0.012, STREAM)


## The grate in the median: a dark hole in the concrete with bars across it, flat, walked over.
func _build_grate(st: SurfaceTool) -> void:
	ChaseLane.flat_strip(st, GRATE.position.x - 0.05, GRATE.end.x + 0.05, GRATE.position.y - 0.05, GRATE.end.y + 0.05,
		0.0045, GRATE_METAL)
	ChaseLane.flat_strip(st, GRATE.position.x, GRATE.end.x, GRATE.position.y, GRATE.end.y, 0.005, DARK)
	var bars := 6
	for k in bars + 1:
		var z := lerpf(GRATE.position.y, GRATE.end.y, float(k) / bars)
		ChaseLane.flat_strip(st, GRATE.position.x, GRATE.end.x, z - 0.02, z + 0.02, 0.007, GRATE_METAL)


## The kerb drain past the fence: a low concrete box, solid, a grate on its top and a dark slot in its east face, where
## he comes out.
func _build_drain(st: SurfaceTool) -> void:
	_box(st, drain_body, Vector3(DRAIN.position.x, 0.0, DRAIN.position.y), Vector3(DRAIN.end.x, DRAIN_HIGH, DRAIN.end.y),
		CONCRETE)
	var top := DRAIN_HIGH + 0.004
	ChaseLane.flat_strip(st, DRAIN.position.x + 0.15, DRAIN.end.x - 0.15, DRAIN.position.y + 0.12, DRAIN.end.y - 0.12,
		top, DARK)
	for k in 5:
		var x := lerpf(DRAIN.position.x + 0.15, DRAIN.end.x - 0.15, float(k) / 4.0)
		ChaseLane.flat_strip(st, x - 0.02, x + 0.02, DRAIN.position.y + 0.12, DRAIN.end.y - 0.12, top + 0.002, GRATE_METAL)
	_box(st, null, Vector3(DRAIN.end.x - 0.01, 0.04, DRAIN.position.y + 0.1), Vector3(DRAIN.end.x + 0.012,
		DRAIN_HIGH - 0.08, DRAIN.end.y - 0.1), DARK)


## His eyes under the grate: two small glints, shown only while he's under it.
func _build_eyes() -> void:
	eyes = Node3D.new()
	eyes.name = "CulvertEyes"
	eyes.position = Vector3(GRATE.get_center().x, 0.003, LINE_Z)
	eyes.visible = false
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = EYE
	for side: float in [-1.0, 1.0]:
		var dot := MeshInstance3D.new()
		var ball := SphereMesh.new()
		ball.radius = 0.022
		ball.height = 0.03
		dot.mesh = ball
		dot.material_override = mat
		dot.position = Vector3(0.0, 0.0, side * EYES_APART * 0.5)
		eyes.add_child(dot)
	add_child(eyes)


# --- Going through -------------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	_tick += 1
	if player == null:
		return
	var under := Vector2(player.global_position.x - GRATE.get_center().x, player.global_position.z - LINE_Z)
	eyes.visible = player.crawling and absf(under.x) < EYES_NEAR and absf(under.y) < 0.5
	if not player.crawling and can_go_in():
		go_in()


## True if, this tick, he's going into the mouth: sneaking in front of it, the move keys pointing into it, and free to.
func can_go_in() -> bool:
	if not player.sneaking or player.input_locked or player.is_hopping() or player.climbing or player.resting \
			or player.rolling or player.knocked:
		return false
	var p: Vector3 = player.global_position
	if p.x < MOUTH_X - ENTER.x or p.x > MOUTH_X + 0.05 or absf(p.z - LINE_Z) > ENTER.y:
		return false
	var keys: Vector3 = player.keys_way()
	return keys.length() > 0.3 and keys.x > IN_WAY * keys.length()


## In: from where he is to under the grate, a look up through it, and on to the drain, TIME in all (player.gd `crawl`).
func go_in() -> void:
	var p: Vector3 = player.global_position
	var grate := Vector3(GRATE.get_center().x, p.y, LINE_Z)
	var out := Vector3(OUT_AT.x, 0.02, OUT_AT.y)
	var first := Vector2(p.x, p.z).distance_to(Vector2(grate.x, grate.z))
	var second := Vector2(grate.x, grate.z).distance_to(OUT_AT)
	# In whole physics ticks, so the three pieces come to TIME exactly at every frame rate.
	var rate := float(Engine.physics_ticks_per_second)
	var all := roundi(TIME * rate)
	var look := roundi(GRATE_LOOK * rate)
	var to_grate := roundi((all - look) * first / (first + second))
	var way := PackedVector3Array([grate, grate, out])
	var times := PackedFloat32Array([to_grate / rate, look / rate, (all - look - to_grate) / rate])
	went_in += 1
	went_in_tick = _tick
	player.crawl(way, times)

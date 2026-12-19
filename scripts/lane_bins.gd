extends Node3D
## The domino bins (since 17 Dec 2026; CHANGE-BRIEF.md, "what phase 4 of the city builds, its first piece, the domino
## bins"): five wheelie bins in a row along the back lane, in front of lot 3's fence, and task 6, "Topple the bins like
## dominoes" (the canvas's Tasks page: "Hold E 1.5 s at the first of five wheelie bins (his push). They go over in 1.6 s,
## heard 14 m: the best lure in town." Ticked: "The fifth bin is down."). Built by city.gd before the town, so the town's
## walkways go round them.
##   - **The shove:** at the first, the west end's, E held SHOVE (the canvas's 1.5 s), up on his hind legs with his front
##     paws on it, as at the camp's pot (interactable.gd `push`, player.gd PUSH_AT). Its E shows from its west side.
##   - **Over:** each goes over east, about its east foot, onto the next, which goes over in turn, and the fifth lies flat
##     on the lane OVER (the canvas's 1.6 s) after his shove. Each falls as it would on its own (`_free()`), and is held
##     where it would go into the one in front of it (`_rest()`, worked out once from their size and spacing): so the next
##     is set going as the one before reaches it, and the four lean on each other as dominoes do once the fifth's down.
##   - **Heard:** each clang, as one reaches the next and as the fifth hits the lane, is a sharp noise HEARD (the canvas's
##     14 m) round (town_folk.gd `noise`): five in 1.6 s.
##   - **Ticked:** task 6 as the fifth's down. Once: down, they stay down, and the shove's gone.
## Only this places them, on the physics tick, bodies and all (solid on layer 1 standing and down). They decide nothing
## but their own fall, its noises and the task.

const Player := preload("res://scripts/player.gd")
const Interactable := preload("res://scripts/interactable.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")

## Each one's middle along the row (x), and the row's (z): the canvas's five, along the lane's north edge in front of lot
## 3's fence, the west end first.
const BIN_X: Array[float] = [71.9, 72.7, 73.5, 74.3, 75.1]
const ROW_Z := -3.6
## A wheelie bin: across the row (x), high (the brief's 1.05 m), and deep (z), as the canvas draws them.
const BIN := Vector3(0.58, 1.05, 0.69)
## The shove: E held this long (the canvas's 1.5 s), from this far (m) and this many degrees round; its E this far out
## from the first's west side and this high, so he can rear up to it.
const SHOVE := 1.5
const SHOVE_REACH := 0.9
const SHOVE_FACING := 100.0
const SHOVE_OUT := 0.1
const SHOVE_HIGH := 0.45
## Over: from his shove to the fifth flat on the lane (the canvas's 1.6 s). Each falls as it would alone, starting with
## this share of its speed already (the shove's, or the one before's knock) and the rest gathered as it goes.
const OVER := 1.6
const KNOCK := 0.25
## How far each clang's heard (the canvas's 14 m).
const HEARD := 14.0

const BLUE := Color("4f6f86")
const LID := Color("3d5869")
const WHEEL := Color("1f2224")
const HANDLE := Color("2e3f4b")

## Set before it's added (main.gd): the town (town_folk.gd), and its tasks.
var folk: Node
var tasks

## Each one's body, its origin at its east foot (the edge it goes over on), turned about it as it falls.
var bins: Array[StaticBody3D] = []
## The shove at the first (interactable.gd).
var shove: Interactable
## Each one's angle over (radians, 0 standing, PI / 2 flat).
var angles: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
## True from his shove on; and once the fifth's down.
var toppling := false
var down := false
## When (the physics ticks since his shove) each clang came, for the tests: one reaching the next, the fifth hitting.
var clangs: Array[int] = []

## Each one's fall on its own: how long it takes to go flat, and the gap from one starting to the next (worked out from
## OVER and how far one tips before it reaches the next).
var fall_time := 0.0
var step := 0.0
var _ticks := 0
## How far one can go over (radians) before it goes into the next, for every whole degree the next is over.
var _rest_table: Array[float] = []


func _ready() -> void:
	process_physics_priority = -1
	for i in 91:
		_rest_table.append(_rest_at(deg_to_rad(float(i))))
	# One tips `_rest(0)` before it reaches the next standing; the next starts then, so the five over is 4 steps and a
	# fall, OVER.
	var touch := _rest(0.0) / (PI / 2.0)
	var u := (-KNOCK + sqrt(KNOCK * KNOCK + 4.0 * (1.0 - KNOCK) * touch)) / (2.0 * (1.0 - KNOCK))
	fall_time = OVER / (4.0 * u + 1.0)
	step = u * fall_time
	var mesh := _bin_mesh()
	for i in BIN_X.size():
		var body := StaticBody3D.new()
		body.name = "LaneBin%d" % i
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = Vector3(BIN_X[i] + BIN.x * 0.5, 0.0, ROW_Z)
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = BIN
		col.shape = box
		col.position = Vector3(-BIN.x * 0.5, BIN.y * 0.5, 0.0)
		body.add_child(col)
		var look := MeshInstance3D.new()
		look.mesh = mesh
		body.add_child(look)
		add_child(body)
		bins.append(body)
	shove = Interactable.new()
	shove.name = "BinShove"
	shove.hold_time = SHOVE
	shove.reach = SHOVE_REACH
	shove.facing = SHOVE_FACING
	shove.push = true
	shove.prompt_height = 0.6
	shove.position = Vector3(BIN_X[0] - BIN.x * 0.5 - SHOVE_OUT, SHOVE_HIGH, ROW_Z)
	shove.enabled = func() -> bool: return not toppling
	shove.finished.connect(topple)
	add_child(shove)


## His shove's done: over they go.
func topple() -> void:
	if toppling:
		return
	toppling = true
	_ticks = 0


func _physics_process(_delta: float) -> void:
	if not toppling or down:
		return
	_ticks += 1
	var t := float(_ticks) / Engine.physics_ticks_per_second
	var n := BIN_X.size()
	# Each as it would fall alone, then, from the fifth back, held where it would go into the one in front of it.
	for i in n:
		angles[i] = _free(t - i * step)
	for i in range(n - 2, -1, -1):
		angles[i] = minf(angles[i], _rest(angles[i + 1]))
	for i in n:
		bins[i].rotation.z = -angles[i]
	# A clang as each reaches the next (the next set going), and as the fifth hits the lane.
	for i in range(1, n):
		if clangs.size() == i - 1 and t >= i * step:
			_clang(Vector3(BIN_X[i], 0.0, ROW_Z))
	if angles[n - 1] >= PI / 2.0:
		down = true
		_clang(Vector3(BIN_X[n - 1] + BIN.x * 0.5 + BIN.y * 0.5, 0.0, ROW_Z))
		if tasks:
			tasks.done("dominoes")


func _clang(at: Vector3) -> void:
	clangs.append(_ticks)
	if folk:
		folk.noise(at, HEARD, 0.0, true)


## How far one is over (radians) `t` seconds into its own fall: starting with KNOCK of its speed, flat at fall_time.
func _free(t: float) -> float:
	if t <= 0.0:
		return 0.0
	var u := minf(t / fall_time, 1.0)
	return PI / 2.0 * (KNOCK * u + (1.0 - KNOCK) * u * u)


## How far one can go over before it goes into the next, the next `next` over (radians): from the table, between degrees.
func _rest(next: float) -> float:
	var f := clampf(rad_to_deg(next), 0.0, 90.0)
	var k := mini(int(f), 89)
	return lerpf(_rest_table[k], _rest_table[k + 1], f - k)


## The same, worked out: the least it's over where it touches the next, side on (x and up), by halving.
func _rest_at(next: float) -> float:
	var ahead := _side(BIN_X[1] - BIN_X[0], next)
	var lo := 0.0
	var hi := PI / 2.0
	if not _overlap(_side(0.0, hi), ahead):
		return hi
	for i in 30:
		var mid := (lo + hi) * 0.5
		if _overlap(_side(0.0, mid), ahead):
			hi = mid
		else:
			lo = mid
	return lo


## One's outline side on (x, up), its east foot at `foot`, `over` radians over toward +x.
static func _side(foot: float, over: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in [Vector2(-BIN.x, 0.0), Vector2.ZERO, Vector2(0.0, BIN.y), Vector2(-BIN.x, BIN.y)]:
		out.append(Vector2(foot + p.x * cos(over) + p.y * sin(over), -p.x * sin(over) + p.y * cos(over)))
	return out


## True if two outlines overlap (separating axes).
static func _overlap(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for poly: PackedVector2Array in [a, b]:
		for i in poly.size():
			var edge := poly[(i + 1) % poly.size()] - poly[i]
			var axis := Vector2(-edge.y, edge.x)
			var a_lo := INF
			var a_hi := -INF
			var b_lo := INF
			var b_hi := -INF
			for p in a:
				a_lo = minf(a_lo, axis.dot(p))
				a_hi = maxf(a_hi, axis.dot(p))
			for p in b:
				b_lo = minf(b_lo, axis.dot(p))
				b_hi = maxf(b_hi, axis.dot(p))
			if a_hi <= b_lo + 1e-6 or b_hi <= a_lo + 1e-6:
				return false
	return true


## A wheelie bin in grey-blue, its east foot at the origin: its body, its lid overhanging the front (the lane's side, +z),
## the handle and two wheels at the back (the fence's side).
func _bin_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mid_x := -BIN.x * 0.5
	var body := Vector3(BIN.x - 0.04, BIN.y - 0.08, BIN.z - 0.06)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(mid_x, 0.04 + body.y * 0.5, 0.0)), body, BLUE)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(mid_x, BIN.y - 0.025, 0.02)), Vector3(BIN.x, 0.05, BIN.z), LID)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(mid_x, BIN.y - 0.1, -BIN.z * 0.5 - 0.02)),
		Vector3(BIN.x * 0.7, 0.04, 0.04), HANDLE)
	for side: float in [-1.0, 1.0]:
		var at := Vector3(mid_x + side * (BIN.x * 0.5 - 0.06), 0.09, -BIN.z * 0.5 + 0.07)
		LowPoly.add_tube(st, [at - Vector3(0.04, 0, 0), at + Vector3(0.04, 0, 0)], [0.09, 0.09], 8,
			LowPoly.solid(WHEEL))
	return LowPoly.commit(st)

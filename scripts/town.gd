extends Node3D
## Level 2's town, in grey: phase 1's second piece (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase 1 of the city
## builds, its second piece, the town in grey"; the level's revision of 16 Dec 2026, "Level 2, the city, from where the
## roll leaves him"; its design the claude.ai canvas "The city: Level 2 design", its level map). city.gd adds it, past
## the town fence, last, so its walkways are baked from everything the city has built.
##
## In the city's own coordinates (city.gd): x east, z south, y up, the verge's height y 0. Its numbers are the canvas's,
## 13 px a metre: x = (px − 266.5) / 13, z = (py − 431.6) / 13.
##
## What it builds, in grey boxes with their colliders (people and dogs come in later phases, props with their tasks):
##   - the diner: its building, one storey; its patio on its west side; its service yard behind it, to the back lane;
##     the neon cup's post by the yard;
##   - four houses, two storeys, their backs to the camera; their backyards behind picket fences, each with its way in
##     from the back lane: lots 1 and 2 by a gate standing open, lot 3 under its shut gate and lot 4 through a broken
##     picket, both a squeeze (Ctrl), on the gap's layer as the town fence's gap is;
##   - the back lane, the car park, the pocket park with its oak and maple (his to climb: `trees`), and a row of trees
##     south of it;
##   - the town's edges, so he can't leave it (C5): the east wall and its padlocked gate across the lane (shut), the
##     block beyond it; Main Street, a backdrop he never walks, behind the barricade across the frontage road; a low
##     hedge along the south;
##   - the frontage road's turning circle, and the off-ramp from the highway, shut at the town fence by a gate;
##   - the walkways: a navigation mesh over the town's side, as the camp's, for the people and the dogs to come.
## Since 17 Dec 2026 (CHANGE-BRIEF.md, "what phase 2 of the city builds, the moth at the streetlight"), the streetlight at
## the back lane's mouth, the moth's home from his arrival on (`streetlight`, props/moths.gd), in grey, its post on
## layer 1; its light is the look's phase.
## Since 18 Dec 2026 (CHANGE-BRIEF.md, "the town's tree crowns see-through"), every tree's crown, the oak's, the
## maple's and the row's, is drawn see-through by tree_crowns.gd (`crowns`), fading further while he's behind it.

const LowPoly := preload("res://scripts/lowpoly.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")
const StreetLamp := preload("res://scripts/street_lamp.gd")
const TreeCrowns := preload("res://scripts/tree_crowns.gd")
const DinerLook := preload("res://scripts/diner_look.gd")
const HouseLook := preload("res://scripts/house_look.gd")

## The town fence's line (city.gd `fence_x()`), and past it the kerb strip, the frontage road and the sidewalk (city.gd
## KERB, FRONTAGE, SIDEWALK), which city.gd draws.
const FENCE_X := 21.0
const KERB_END := 22.5
const FRONTAGE_END := 28.5
const SIDEWALK_END := 30.5

## The town's edges, inside which he plays (C5): its north edge, a barricade across the frontage road, the kerb strip
## and the sidewalk in line with Main Street's south pavement, and a low hedge from there to the diner's corner; the
## east wall's line; the low hedge along the south.
const NORTH_EDGE := -22.2
const EAST_WALL := 94.3
const SOUTH_EDGE := 24.8
## How high the edges and the fences are solid, whatever's drawn (the run's walls' SOLID_TALL), and how thick.
const SOLID_TALL := ChaseLane.SOLID_TALL
const SOLID_THICK := ChaseLane.SOLID_THICK

## Main Street, from the hill at the fence's line to the canvas's east edge: its road (z), its pavements, and the
## town's front along its north side, a backdrop of buildings.
const MAIN_ROAD := Vector2(-30.2, -24.2)
const MAIN_EAST := 105.4
const MAIN_NORTH_WALK := -31.2
const FRONT_DEEP := 9.0

## The diner (the Bottomless Cup), one storey: its building, its patio, its service yard; its back door and hatch on
## the yard's side (x from, to); the neon cup's post by the yard, and how tall.
const DINER := Rect2(34.5, -20.2, 14.0, 10.0)
const DINER_HIGH := 3.6
const PATIO := Rect2(30.5, -19.2, 4.0, 8.0)
const SERVICE_YARD := Rect2(30.5, -10.2, 18.0, 6.0)
const BACK_DOOR := Vector2(40.0, 42.0)
const HATCH := Vector2(43.4, 44.7)
const NEON_POST := Vector2(30.1, -8.0)
const NEON_HIGH := 5.0
## Since 17 Dec 2026, the streetlight at the back lane's mouth, on its south side (the canvas's arrival: "the back lane's
## mouth running off to the right under a streetlight with the moth by its lamp"): its post; how tall; its arm out over
## the lane's mouth, to its lamp; and how far under the lamp the moth circles (props/moths.gd, its circle CIRCLES[0]).
const STREETLIGHT := Vector2(30.9, 2.3)
const STREETLIGHT_HIGH := 4.8
const LAMP_AT := Vector2(30.9, 0.7)
const MOTH_UNDER := 0.35
## The alley between the diner and lot 1's fence, shut by a fence in line with the diner's back.
const ALLEY := Vector2(48.5, 50.5)

## The four houses, two storeys: each HOUSE across, from its x to HOUSE_Z; their walls' height, and their roofs'.
const HOUSE_X: Array[float] = [51.5, 61.5, 71.5, 81.5]
const HOUSE := 8.0
const HOUSE_Z := Vector2(-21.2, -13.2)
const HOUSE_HIGH := 5.6
const ROOF_HIGH := 2.0
## Their backyards (z), between the houses' backs and the back fences; the yards' fences (x), and how high their
## pickets are drawn.
const YARD_Z := Vector2(-13.2, -4.2)
const YARD_FENCES: Array[float] = [50.5, 60.5, 70.5, 80.5, 90.5]
const PICKET_HIGH := 1.1
## Each lot's way in from the back lane, along the back fences: [its middle (x), how wide, how]: "open", a gate standing
## open into the yard; "under", a shut gate hung SQUEEZE over a dug-out hollow; "broken", pickets broken off SQUEEZE up.
## The two squeezes are on the gap's layer: solid to him but while he sneaks, and to the people and the dogs always.
const LOT_WAYS := [[52.5, 1.0, "open"], [64.5, 1.0, "open"], [78.7, 1.0, "under"], [84.5, 0.9, "broken"]]
## Lots 1 and 2's gates standing open: their +X turned to the world's -Z, into the yard (`_build_lot_gate`).
const LOT_GATE_OPEN := PI / 2.0
const SQUEEZE := 0.6
## East of lot 4, to the east wall: a row of garages, one storey.
const GARAGES := Rect2(90.5, -22.2, 3.8, 18.0)
const GARAGE_HIGH := 2.8

## The back lane, behind the yards and the diner, from the sidewalk to the east gate.
const LANE := Rect2(28.5, -4.2, 65.8, 6.0)
## The car park, and its way in from the sidewalk; its bays' lines (x from, to, every) along its north side (z).
const CAR_PARK := Rect2(31.5, 2.8, 20.0, 10.0)
const CAR_PARK_WAY := Rect2(28.5, 6.2, 3.0, 3.1)
const BAYS := Vector3(33.5, 49.5, 2.0)
const BAY_Z := Vector2(2.95, 7.6)
## The pocket park, its path (two curves: from the first point to the third, bent toward the second, and on to the
## fifth, bent toward the fourth), and its hedge along the south side (z).
const PARK := Rect2(54.5, 1.8, 35.0, 13.0)
const PARK_PATH := [Vector2(56.5, 3.1), Vector2(68.0, 5.7), Vector2(76.4, 5.3), Vector2(84.8, 4.9), Vector2(88.7, 12.3)]
const PARK_HEDGE := Vector2(14.35, 15.25)
const HEDGE_HIGH := 0.6
## Its two trees, his to climb: where, how wide the trunk and the crown; and where the trunk's branches start (`top`).
const OAK := Vector2(61.5, 7.3)
const OAK_TRUNK := 0.38
const OAK_CROWN := 3.2
const MAPLE := Vector2(81.5, 9.3)
const MAPLE_TRUNK := 0.35
const MAPLE_CROWN := 2.8
const CLIMB_TOP := 2.4
## The row of trees south of the park, their crowns see-through as the park's are: [x, z, crown] each.
const ROW := [[33.3, 19.9, 1.85], [39.5, 22.4, 1.54], [46.4, 19.3, 2.0], [53.3, 21.9, 1.69], [60.3, 19.9, 1.92],
	[67.2, 22.4, 1.62], [74.1, 19.7, 1.85], [81.0, 22.0, 1.69], [88.0, 19.9, 1.92]]
const ROW_TRUNK := 0.2

## The east wall, its gate across the lane (z), padlocked; how high; the block beyond it to MAIN_EAST.
const GATE_Z := Vector2(-4.2, 1.8)
const EAST_HIGH := 2.2
const GATE_HIGH := 2.0
## The frontage road's turning circle at its south end.
const TURN_AT := Vector2(26.5, 12.8)
const TURN_R := 4.0
## The off-ramp, cars only: a cubic curve from the northbound shoulder round to Main Street, through these four points
## (the canvas's), RAMP_WIDE across once it's left the shoulder.
const RAMP := [Vector2(17.4, -7.8), Vector2(19.35, -13.97), Vector2(22.27, -18.88), Vector2(25.2, -24.2)]
const RAMP_WIDE := 3.4
const RAMP_STEPS := 28
## Where the portal's hill starts (city.gd NORTH): the ramp's gate runs from it along the fence's line.
const HILL_FACE := -20.0

## The walkways' cells, across and up (m), as the camp's (campsite.gd WALK_CELL).
const WALK_CELL := Vector2(0.1, 0.05)

## Its grey, in its own colours as the night has them, not turned (as city.gd's).
const GROUND := Color("4b4a47")
const GRASS := Color("3e4a3d")
const LANE_GREY := Color("57564f")
const YARD_CONCRETE := Color("6a6963")
const PATIO_PAVING := Color("6f685e")
const SIDEWALK_GREY := Color("6c6b67")
const LINE_WHITE := Color("bdbbb2")
const DINER_WALL := Color("8b8a84")
const DINER_ROOF := Color("5a5955")
const HOUSE_WALLS: Array[Color] = [Color("7e7d77"), Color("86847d"), Color("7a7974"), Color("83817b")]
const ROOF := Color("4e4c49")
const WINDOW := Color("2b2d33")
const DOOR := Color("3f3a35")
const PORCH := Color("5f5850")
const PICKET := Color("a9a69c")
const HEDGE := Color("2f3d31")
const HOLLOW := Color("26241f")
const BRICK := Color("6d625a")
const METAL := Color("8c9196")
const POST_GREY := Color("6b6d70")
const LAMP := Color("efe6c8")
const BACKDROP := Color("45454b")
const BACKDROP_DARK := Color("35363b")
const TRUNK := Color("3d352f")
const CROWN := Color("2a3a2f")
const STRIPE := Color("b9b6ad")

## The trees he can climb, the oak then the maple (player.gd `trees`, as forest.gd `climbable`): `base`, `top`, `r0`,
## `r1`, `clear` (its collider's radius).
var trees: Array[Dictionary] = []
## The walkways' region (its navigation mesh), on the world's navigation map.
var walkways: NavigationRegion3D
## The east gate, padlocked, on the fences' layer, a body of its own for the van's phase to open.
var east_gate: StaticBody3D
## The two squeezes into lots 3 and 4, on the gap's layer.
var squeezes: StaticBody3D
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "task 7, two dogs shut in the yards"), lots 1 and 2's gates, each a body of its
## own, its origin at its hinge, standing open into the yard (`rotation.y` LOT_GATE_OPEN), on the fences' layer:
## dog_trap.gd swings them shut on the dogs (rotation.y 0, across the gateway), as dog_van.gd swings the east gate.
var lot_gates: Array[StaticBody3D] = []
## Since 17 Dec 2026, the moth's home from his arrival on, under the streetlight's lamp: where it circles from (its
## circle CIRCLES[0] goes over this, as over the campfire), lit all night (street_lamp.gd burning(), props/moths.gd).
var streetlight: Node3D
## Every tree's crown, see-through (tree_crowns.gd): drawn only.
var crowns: TreeCrowns
## The ramp's gate where it meets the fence's line: from, to (z).
var ramp_gate := Vector2.ZERO
## How long the walkways took to bake (ms), for the test to print.
var bake_ms := 0.0

var _solid: StaticBody3D
var _fences: StaticBody3D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 2117
	_solid = _body("TownSolid", 1)
	_fences = _body("TownFences", ChaseLane.BARRIER_LAYER)
	squeezes = _body("TownSqueezes", ChaseLane.GAP_LAYER)
	east_gate = _body("TownEastGate", ChaseLane.BARRIER_LAYER)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_build_ground(st)
	_build_main_street(st)
	_build_ramp(st)
	_build_diner(st)
	_build_streetlight(st)
	_build_houses(st)
	_build_yards(st)
	_build_park(st)
	_build_edges(st)
	var grey := MeshInstance3D.new()
	grey.name = "TownGreyMesh"
	grey.mesh = LowPoly.commit(st)
	add_child(grey)
	# The gate drawn as its own mesh, so it can move with its body once the van's phase opens it.
	var gate_st := SurfaceTool.new()
	gate_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_build_east_gate(gate_st)
	var gate_mesh := MeshInstance3D.new()
	gate_mesh.name = "TownEastGateMesh"
	gate_mesh.mesh = LowPoly.commit(gate_st)
	east_gate.add_child(gate_mesh)
	_bake_walkways()


func _body(called: String, layer: int) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = called
	body.collision_layer = layer
	body.collision_mask = 0
	add_child(body)
	return body


## A box from corner `a` to corner `b` on `body` (none: drawn only), drawn in `color` (clear: solid only).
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


## A flat patch of ground over `r` (x, z), at `y`.
func _patch(st: SurfaceTool, r: Rect2, y: float, color: Color) -> void:
	ChaseLane.flat_strip(st, r.position.x, r.end.x, r.position.y, r.end.y, y, color)


## A flat ribbon `wide` across along `points` (x, z), at `y`.
func _ribbon(st: SurfaceTool, points: Array, wide: float, y: float, color: Color) -> void:
	for i in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var side := (b - a).orthogonal().normalized() * wide * 0.5
		var under := Vector3((a.x + b.x) * 0.5, y - 1.0, (a.y + b.y) * 0.5)
		var a0 := Vector3(a.x + side.x, y, a.y + side.y)
		var a1 := Vector3(a.x - side.x, y, a.y - side.y)
		var b0 := Vector3(b.x + side.x, y, b.y + side.y)
		var b1 := Vector3(b.x - side.x, y, b.y - side.y)
		LowPoly.add_tri(st, a0, b0, b1, under, color)
		LowPoly.add_tri(st, a0, b1, a1, under, color)


## A flat disc of `radius` round `at`, at `y`.
func _disc(st: SurfaceTool, at: Vector2, radius: float, y: float, color: Color) -> void:
	var sides := 24
	var mid := Vector3(at.x, y, at.y)
	for k in sides:
		var a := TAU * k / sides
		var b := TAU * (k + 1) / sides
		LowPoly.add_tri(st, mid, mid + Vector3(cos(a), 0.0, sin(a)) * radius, mid + Vector3(cos(b), 0.0, sin(b)) * radius,
			mid + Vector3.DOWN, color)


# --- The ground -----------------------------------------------------------------------------------------------------

## The town's ground past the sidewalk, and on it the back lane, the diner's patio and service yard and the alley, the
## lots' grass, the car park and its way in, the park's grass and path, the frontage road's turning circle; the kerb
## strip north of the portal's line, where the ramp comes in; the block beyond the east gate, its lane going on.
func _build_ground(st: SurfaceTool) -> void:
	_patch(st, Rect2(FENCE_X, MAIN_NORTH_WALK - FRONT_DEEP, MAIN_EAST - FENCE_X, SOUTH_EDGE + 4.2 - MAIN_NORTH_WALK
		+ FRONT_DEEP), 0.001, GROUND)
	_patch(st, Rect2(FENCE_X, MAIN_ROAD.y, KERB_END - FENCE_X, HILL_FACE - MAIN_ROAD.y), 0.003, GRASS)
	_patch(st, Rect2(LANE.position.x, LANE.position.y, MAIN_EAST - LANE.position.x, LANE.size.y), 0.004, LANE_GREY)
	_patch(st, SERVICE_YARD, 0.004, YARD_CONCRETE)
	_patch(st, Rect2(ALLEY.x, SERVICE_YARD.position.y, ALLEY.y - ALLEY.x, SERVICE_YARD.size.y), 0.004, YARD_CONCRETE)
	_patch(st, PATIO, 0.004, PATIO_PAVING)
	_patch(st, Rect2(YARD_FENCES[0], YARD_Z.x, YARD_FENCES[-1] - YARD_FENCES[0], YARD_Z.y - YARD_Z.x), 0.003, GRASS)
	_patch(st, Rect2(YARD_FENCES[0], NORTH_EDGE, YARD_FENCES[-1] - YARD_FENCES[0], HOUSE_Z.x - NORTH_EDGE), 0.003, GRASS)
	_patch(st, CAR_PARK, 0.004, ChaseLane.ASPHALT)
	_patch(st, CAR_PARK_WAY, 0.0045, ChaseLane.ASPHALT)
	var x := BAYS.x
	while x <= BAYS.y + 0.01:
		ChaseLane.flat_strip(st, x - 0.05, x + 0.05, BAY_Z.x, BAY_Z.y, 0.006, LINE_WHITE)
		x += BAYS.z
	_patch(st, PARK, 0.003, GRASS)
	# Two curves, each from a point to the next but one, bent toward the one between.
	var path: Array = []
	for i in range(0, PARK_PATH.size() - 2, 2):
		var a: Vector2 = PARK_PATH[i]
		var c: Vector2 = PARK_PATH[i + 1]
		var b: Vector2 = PARK_PATH[i + 2]
		for k in 10:
			var t := k / 10.0
			path.append(a.lerp(c, t).lerp(c.lerp(b, t), t))
	path.append(PARK_PATH[-1])
	_ribbon(st, path, 0.8, 0.005, PATIO_PAVING)
	_disc(st, TURN_AT, TURN_R, 0.0047, ChaseLane.ASPHALT)
	_disc(st, TURN_AT, TURN_R - 1.4, 0.0062, ChaseLane.ASPHALT_WORN)


# --- Main Street ----------------------------------------------------------------------------------------------------

## Main Street, the town's front: a backdrop he never walks, behind the town's north edge. Its road along x, a dashed
## line down its middle; its pavements; along its north side a row of buildings, the town's front.
func _build_main_street(st: SurfaceTool) -> void:
	ChaseLane.flat_strip(st, FENCE_X, MAIN_EAST, MAIN_ROAD.x, MAIN_ROAD.y, 0.004, ChaseLane.ASPHALT)
	var mid := (MAIN_ROAD.x + MAIN_ROAD.y) * 0.5
	var x := FENCE_X + 1.0
	while x < MAIN_EAST - 1.0:
		ChaseLane.flat_strip(st, x, x + 1.0, mid - 0.06, mid + 0.06, 0.006, LINE_WHITE)
		x += 2.15
	ChaseLane.flat_strip(st, FENCE_X, MAIN_EAST, MAIN_NORTH_WALK, MAIN_ROAD.x, 0.005, SIDEWALK_GREY)
	ChaseLane.flat_strip(st, FRONTAGE_END, MAIN_EAST, MAIN_ROAD.y, NORTH_EDGE, 0.005, SIDEWALK_GREY)
	# The town's front: buildings of the town's height and width, their windows dark till the look's phase lights them.
	x = FENCE_X
	while x < MAIN_EAST:
		var wide := _rng.randf_range(6.0, 11.0)
		var high := _rng.randf_range(5.0, 9.0)
		var x1 := minf(x + wide, MAIN_EAST)
		var face := MAIN_NORTH_WALK
		_box(st, null, Vector3(x + 0.2, 0.0, face - FRONT_DEEP), Vector3(x1 - 0.2, high, face),
			BACKDROP if _rng.randf() < 0.5 else BACKDROP_DARK)
		var floors := int(high / 2.6)
		for f in floors:
			var wy := 1.2 + f * 2.6
			var wx := x + 1.2
			while wx < x1 - 1.6:
				_box(st, null, Vector3(wx, wy, face - 0.02), Vector3(wx + 1.0, wy + 1.1, face + 0.02), WINDOW)
				wx += 2.0
		x = x1


# --- The off-ramp ---------------------------------------------------------------------------------------------------

## A point on the ramp's middle, `t` 0 (the shoulder) to 1 (Main Street).
static func ramp_at(t: float) -> Vector2:
	var u := 1.0 - t
	return RAMP[0] * u * u * u + RAMP[1] * 3.0 * u * u * t + RAMP[2] * 3.0 * u * t * t + RAMP[3] * t * t * t


## The off-ramp, cars only: from the northbound shoulder round to Main Street, coming in to the frontage road's north end
## (city.gd draws the frontage road over it, as the canvas has it). Narrow where it leaves the shoulder. Where it crosses
## the town fence's line (city.gd's fence, solid from portal to portal) the fence is a gate, shut: the town's ways in are
## its gap and the drain, as the canvas has them, and the ramp is cars only.
func _build_ramp(st: SurfaceTool) -> void:
	var left: Array[Vector2] = []
	var right: Array[Vector2] = []
	for i in RAMP_STEPS + 1:
		var t := float(i) / RAMP_STEPS
		var p := ramp_at(t)
		var ahead := (ramp_at(minf(t + 0.01, 1.0)) - ramp_at(maxf(t - 0.01, 0.0))).normalized()
		var side := Vector2(-ahead.y, ahead.x)
		var half := lerpf(0.5, RAMP_WIDE * 0.5, smoothstep(0.0, 0.3, t))
		left.append(p - side * half)
		right.append(p + side * half)
	for i in RAMP_STEPS:
		var under := Vector3(left[i].x, -1.0, left[i].y)
		var a := Vector3(left[i].x, 0.0036, left[i].y)
		var b := Vector3(right[i].x, 0.0036, right[i].y)
		var c := Vector3(right[i + 1].x, 0.0036, right[i + 1].y)
		var d := Vector3(left[i + 1].x, 0.0036, left[i + 1].y)
		LowPoly.add_tri(st, a, b, c, under, ChaseLane.ASPHALT)
		LowPoly.add_tri(st, a, c, d, under, ChaseLane.ASPHALT)
	for edge: Array[Vector2] in [left, right]:
		var line: Array = []
		for p: Vector2 in edge:
			line.append(p)
		_ribbon(st, line, 0.12, 0.0039, LINE_WHITE)
	# Where its two edges cross the fence's line, the gate's ends, from the hill's face.
	var z0 := INF
	var z1 := -INF
	for edge: Array[Vector2] in [left, right]:
		for i in edge.size() - 1:
			var a: Vector2 = edge[i]
			var b: Vector2 = edge[i + 1]
			if (a.x - FENCE_X) * (b.x - FENCE_X) <= 0.0 and absf(b.x - a.x) > 1e-5:
				var z := lerpf(a.y, b.y, (FENCE_X - a.x) / (b.x - a.x))
				z0 = minf(z0, z)
				z1 = maxf(z1, z)
	z0 = maxf(minf(z0, z1) - 0.4, HILL_FACE)
	z1 += 0.4
	ramp_gate = Vector2(z0, z1)
	# The gate: two leaves of chain-link in tube frames, on the fence's own wire, a post at each end and in the middle.
	var mid := (z0 + z1) * 0.5
	for z: float in [z0, mid, z1]:
		_box(st, null, Vector3(FENCE_X - 0.06, 0.0, z - 0.06), Vector3(FENCE_X + 0.06, 1.95, z + 0.06), METAL)
	for leaf: Vector2 in [Vector2(z0 + 0.08, mid - 0.05), Vector2(mid + 0.05, z1 - 0.08)]:
		for y: float in [0.12, 1.78]:
			_box(st, null, Vector3(FENCE_X - 0.03, y, leaf.x), Vector3(FENCE_X + 0.03, y + 0.05, leaf.y), METAL)
		for z: float in [leaf.x, leaf.y]:
			_box(st, null, Vector3(FENCE_X - 0.03, 0.12, z - 0.025), Vector3(FENCE_X + 0.03, 1.83, z + 0.025), METAL)
		# Its brace, corner to corner, in short steps.
		var steps := 12
		for k in steps:
			var f := (k + 0.5) / steps
			var z := lerpf(leaf.x, leaf.y, f)
			var y := lerpf(0.15, 1.75, f)
			_box(st, null, Vector3(FENCE_X - 0.025, y - 0.06, z - (leaf.y - leaf.x) / steps * 0.55),
				Vector3(FENCE_X + 0.025, y + 0.06, z + (leaf.y - leaf.x) / steps * 0.55), METAL)
	# Shut: a chain round the middle post.
	_box(st, null, Vector3(FENCE_X - 0.09, 0.95, mid - 0.12), Vector3(FENCE_X + 0.09, 1.05, mid + 0.12), POST_GREY)


# --- The diner ------------------------------------------------------------------------------------------------------

## The Bottomless Cup: one storey, its flat roof with a parapet; on its yard's side its back door and the kitchen's
## hatch; windows down its west side, over the patio. The neon cup's post by the yard. All on layer 1, so the people's
## sight stops at it. Since 18 Dec 2026 its look, the neon cup on the post among it, is diner_look.gd's, drawn over
## these and solid nowhere.
func _build_diner(st: SurfaceTool) -> void:
	var a := Vector3(DINER.position.x, 0.0, DINER.position.y)
	var b := Vector3(DINER.end.x, DINER_HIGH, DINER.end.y)
	_box(st, _solid, a, b, DINER_WALL)
	_box(st, null, a + Vector3(0.15, DINER_HIGH, 0.15), Vector3(b.x - 0.15, DINER_HIGH + 0.02, b.z - 0.15), DINER_ROOF)
	for side: Array in [[a.x, a.x + 0.2, a.z, b.z], [b.x - 0.2, b.x, a.z, b.z], [a.x, b.x, a.z, a.z + 0.2],
			[a.x, b.x, b.z - 0.2, b.z]]:
		_box(st, null, Vector3(side[0], DINER_HIGH, side[2]), Vector3(side[1], DINER_HIGH + 0.4, side[3]), DINER_WALL)
	var back := DINER.end.y
	_box(st, null, Vector3(BACK_DOOR.x, 0.0, back - 0.02), Vector3(BACK_DOOR.y, 2.1, back + 0.04), DOOR)
	_box(st, null, Vector3(HATCH.x, 1.0, back - 0.02), Vector3(HATCH.y, 1.8, back + 0.04), WINDOW)
	var z := DINER.position.y + 1.0
	while z < DINER.end.y - 1.5:
		_box(st, null, Vector3(a.x - 0.04, 0.9, z), Vector3(a.x + 0.02, 2.4, z + 1.6), WINDOW)
		z += 2.2
	var p := Vector3(NEON_POST.x, 0.0, NEON_POST.y)
	_box(st, _solid, p + Vector3(-0.08, 0.0, -0.08), p + Vector3(0.08, NEON_HIGH, 0.08), POST_GREY)
	add_child(DinerLook.new().setup(DINER, DINER_HIGH, BACK_DOOR, HATCH, NEON_POST, NEON_HIGH))


## Since 17 Dec 2026, the streetlight at the back lane's mouth: its post on layer 1, its arm out north over the lane's
## mouth, its lamp a pale box under the arm's end, and under that the moth's home (`streetlight`). Grey: its light comes
## with the town's night, in the look's phase.
func _build_streetlight(st: SurfaceTool) -> void:
	var p := Vector3(STREETLIGHT.x, 0.0, STREETLIGHT.y)
	_box(st, _solid, p + Vector3(-0.07, 0.0, -0.07), p + Vector3(0.07, STREETLIGHT_HIGH, 0.07), POST_GREY)
	var top := STREETLIGHT_HIGH - 0.1
	_box(st, null, Vector3(STREETLIGHT.x - 0.04, top - 0.06, LAMP_AT.y), Vector3(STREETLIGHT.x + 0.04, top + 0.02,
		STREETLIGHT.y), POST_GREY)
	var lamp := Vector3(LAMP_AT.x, top - 0.06, LAMP_AT.y)
	_box(st, null, lamp + Vector3(-0.16, -0.12, -0.28), lamp + Vector3(0.16, 0.0, 0.28), POST_GREY)
	_box(st, null, lamp + Vector3(-0.13, -0.15, -0.24), lamp + Vector3(0.13, -0.12, 0.24), LAMP)
	streetlight = StreetLamp.new()
	streetlight.name = "StreetlightMothHome"
	var circle_high: float = 1.2
	streetlight.position = lamp + Vector3(0.0, -0.15 - MOTH_UNDER - circle_high, 0.0)
	add_child(streetlight)


# --- The houses -----------------------------------------------------------------------------------------------------

## The four houses, two storeys, their backs to the camera: walls on layer 1, a roof along them, windows and a back door
## on the yard's side, a back porch drawn flat on the ground. Since 18 Dec 2026 their look, clapboard each in its own
## colour, is house_look.gd's, drawn over these and solid nowhere.
func _build_houses(st: SurfaceTool) -> void:
	for i in HOUSE_X.size():
		var x0: float = HOUSE_X[i]
		var x1 := x0 + HOUSE
		var wall: Color = HOUSE_WALLS[i]
		_box(st, _solid, Vector3(x0, 0.0, HOUSE_Z.x), Vector3(x1, HOUSE_HIGH, HOUSE_Z.y), wall)
		# Its roof, a ridge along it, over a little eave.
		var mid := (HOUSE_Z.x + HOUSE_Z.y) * 0.5
		var inside := Vector3((x0 + x1) * 0.5, HOUSE_HIGH + ROOF_HIGH * 0.3, mid)
		var e := 0.3
		var lo0 := Vector3(x0 - e, HOUSE_HIGH, HOUSE_Z.x - e)
		var lo1 := Vector3(x1 + e, HOUSE_HIGH, HOUSE_Z.x - e)
		var lo2 := Vector3(x1 + e, HOUSE_HIGH, HOUSE_Z.y + e)
		var lo3 := Vector3(x0 - e, HOUSE_HIGH, HOUSE_Z.y + e)
		var top0 := Vector3(x0 - e, HOUSE_HIGH + ROOF_HIGH, mid)
		var top1 := Vector3(x1 + e, HOUSE_HIGH + ROOF_HIGH, mid)
		LowPoly.add_tri(st, lo0, lo1, top1, inside, ROOF)
		LowPoly.add_tri(st, lo0, top1, top0, inside, ROOF)
		LowPoly.add_tri(st, lo3, lo2, top1, inside, ROOF)
		LowPoly.add_tri(st, lo3, top1, top0, inside, ROOF)
		LowPoly.add_tri(st, Vector3(x0, HOUSE_HIGH, HOUSE_Z.x), Vector3(x0, HOUSE_HIGH, HOUSE_Z.y),
			Vector3(x0, HOUSE_HIGH + ROOF_HIGH - 0.1, mid), inside, wall)
		LowPoly.add_tri(st, Vector3(x1, HOUSE_HIGH, HOUSE_Z.x), Vector3(x1, HOUSE_HIGH, HOUSE_Z.y),
			Vector3(x1, HOUSE_HIGH + ROOF_HIGH - 0.1, mid), inside, wall)
		# On the yard's side: windows up and down, a back door, a porch.
		var back := HOUSE_Z.y
		for wy: float in [1.0, 3.6]:
			for wx: float in [x0 + 1.0, x0 + 5.6]:
				_box(st, null, Vector3(wx, wy, back - 0.02), Vector3(wx + 1.4, wy + 1.2, back + 0.04), WINDOW)
		_box(st, null, Vector3(x0 + 3.4, 0.0, back - 0.02), Vector3(x0 + 4.4, 2.1, back + 0.04), DOOR)
		ChaseLane.flat_strip(st, x0 + 1.0, x0 + 7.0, back, back + 1.5, 0.04, PORCH)
	add_child(HouseLook.new().setup(HOUSE_X, HOUSE, HOUSE_Z, HOUSE_HIGH, ROOF_HIGH))


# --- The yards ------------------------------------------------------------------------------------------------------

## The backyards' picket fences: down the outer sides and between the lots, across between the houses (so the yards are
## shut on the houses' side), and along the back lane with each lot's way in (LOT_WAYS). The alley shut by a fence in
## line with the diner's back. The garages east of lot 4. All the fences on the fences' layer, solid to SOLID_TALL,
## as the run's fences are: the people see over them.
func _build_yards(st: SurfaceTool) -> void:
	for x: float in YARD_FENCES:
		var z0 := HOUSE_Z.x if x == YARD_FENCES[0] or x == YARD_FENCES[-1] else YARD_Z.x
		_fence(st, _fences, Vector2(x, z0), Vector2(x, YARD_Z.y))
	for i in HOUSE_X.size() + 1:
		var from := YARD_FENCES[0] if i == 0 else HOUSE_X[i - 1] + HOUSE
		var to := HOUSE_X[i] if i < HOUSE_X.size() else YARD_FENCES[-1]
		_fence(st, _fences, Vector2(from, YARD_Z.x), Vector2(to, YARD_Z.x))
	var open: Array[Vector2] = []
	for way: Array in LOT_WAYS:
		open.append(Vector2(way[0] - way[1] * 0.5, way[0] + way[1] * 0.5))
	_fence(st, _fences, Vector2(YARD_FENCES[0], YARD_Z.y), Vector2(YARD_FENCES[-1], YARD_Z.y), open)
	for way: Array in LOT_WAYS:
		var x0: float = way[0] - way[1] * 0.5
		var x1: float = way[0] + way[1] * 0.5
		var z := YARD_Z.y
		if way[2] != "open":
			# Since 17 Dec 2026 its Ctrl, "Sneak under", over it, as the fence's gap's (camp_input.gd, "squeeze").
			var marker := Node3D.new()
			marker.name = "SqueezeMarker%d" % (LOT_WAYS.find(way) + 1)
			marker.position = Vector3(way[0], 0.3, z)
			marker.add_to_group("squeeze")
			add_child(marker)
		match way[2]:
			"open":
				# Its gate stands open into the yard, along its hinge's side: since 19 Dec 2026 a body of its own,
				# for dog_trap.gd to shut (`_build_lot_gate`), where it stood and as it was drawn.
				lot_gates.append(_build_lot_gate(Vector3(x0 + 0.035, 0.0, z - 0.05), way[1]))
			"under":
				# Shut, hung SQUEEZE over a hollow dug out under it: a squeeze.
				_box(st, squeezes, Vector3(x0, -0.3, z - SOLID_THICK * 0.5), Vector3(x1, SOLID_TALL, z + SOLID_THICK * 0.5))
				_pickets(st, true, z, x0 + 0.06, x1 - 0.06, SQUEEZE)
				for y: float in [SQUEEZE + 0.05, 0.9]:
					_box(st, null, Vector3(x0, y, z - 0.04), Vector3(x1, y + 0.07, z + 0.02), PICKET)
				ChaseLane.flat_strip(st, x0 + 0.05, x1 - 0.05, z - 0.45, z + 0.45, 0.006, HOLLOW)
			"broken":
				# Its pickets broken off SQUEEZE up, the top rail still across: a squeeze.
				_box(st, squeezes, Vector3(x0, -0.3, z - SOLID_THICK * 0.5), Vector3(x1, SOLID_TALL, z + SOLID_THICK * 0.5))
				_pickets(st, true, z, x0 + 0.04, x1 - 0.04, SQUEEZE)
				_box(st, null, Vector3(x0, 0.85, z - 0.04), Vector3(x1, 0.92, z + 0.02), PICKET)
	_fence(st, _fences, Vector2(ALLEY.x, SERVICE_YARD.position.y), Vector2(ALLEY.y, SERVICE_YARD.position.y))
	_box(st, _solid, Vector3(GARAGES.position.x, 0.0, GARAGES.position.y), Vector3(GARAGES.end.x, GARAGE_HIGH,
		GARAGES.end.y), DINER_WALL)
	_box(st, null, Vector3(GARAGES.position.x + 0.15, GARAGE_HIGH, GARAGES.position.y + 0.15), Vector3(GARAGES.end.x
		- 0.15, GARAGE_HIGH + 0.02, GARAGES.end.y - 0.15), DINER_ROOF)
	# Its door onto the lane.
	_box(st, null, Vector3(GARAGES.position.x + 0.5, 0.0, GARAGES.end.y - 0.02), Vector3(GARAGES.end.x - 0.5, 2.2,
		GARAGES.end.y + 0.04), DOOR)


## Lots 1 and 2's gate (since 19 Dec 2026): a body of its own on the fences' layer, its origin at its hinge `hinge`, the
## gate along its +X, `wide` long less its gap at the latch, standing open into the yard (LOT_GATE_OPEN: its +X along
## the world's -Z) as the gate was drawn till then: solid to PICKET_HIGH, its pickets and two rails drawn with it.
func _build_lot_gate(hinge: Vector3, wide: float) -> StaticBody3D:
	var gate := _body("LotGate%d" % (lot_gates.size() + 1), ChaseLane.BARRIER_LAYER)
	gate.position = hinge
	gate.rotation.y = LOT_GATE_OPEN
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var long := wide - 0.05
	_box(st, gate, Vector3(0.0, 0.0, -0.025), Vector3(long, PICKET_HIGH, 0.025))
	_pickets(st, true, 0.0, 0.03, long - 0.03, 0.1)
	for y: float in [0.3, 0.85]:
		_box(st, null, Vector3(0.0, y, -0.03), Vector3(long, y + 0.07, 0.03), PICKET)
	var mesh := MeshInstance3D.new()
	mesh.name = "LotGateMesh"
	mesh.mesh = LowPoly.commit(st)
	gate.add_child(mesh)
	return gate


## A picket fence along the line from `a` to `b` (x, z; along x or along z), left open over each of `open` (from, to,
## along the line): solid to SOLID_TALL on `body`, drawn with posts, two rails and its pickets PICKET_HIGH.
func _fence(st: SurfaceTool, body: StaticBody3D, a: Vector2, b: Vector2, open: Array = []) -> void:
	var along_x := absf(a.y - b.y) < 0.001
	var line := a.y if along_x else a.x
	var s0 := minf(a.x, b.x) if along_x else minf(a.y, b.y)
	var s1 := maxf(a.x, b.x) if along_x else maxf(a.y, b.y)
	var cuts: Array[float] = [s0]
	for gap: Vector2 in open:
		cuts.append(gap.x)
		cuts.append(gap.y)
	cuts.append(s1)
	var half := SOLID_THICK * 0.5
	for k in range(0, cuts.size(), 2):
		var u0 := cuts[k]
		var u1 := cuts[k + 1]
		if u1 - u0 < 0.01:
			continue
		if body:
			if along_x:
				_box(null, body, Vector3(u0, -0.3, line - half), Vector3(u1, SOLID_TALL, line + half))
			else:
				_box(null, body, Vector3(line - half, -0.3, u0), Vector3(line + half, SOLID_TALL, u1))
		_pickets(st, along_x, line, u0, u1, 0.0)
		for y: float in [0.3, 0.85]:
			if along_x:
				_box(st, null, Vector3(u0, y, line - 0.045), Vector3(u1, y + 0.07, line - 0.005), PICKET)
			else:
				_box(st, null, Vector3(line - 0.045, y, u0), Vector3(line - 0.005, y + 0.07, u1), PICKET)
		var count := maxi(1, int(round((u1 - u0) / 2.0)))
		for i in count + 1:
			var u := lerpf(u0, u1, float(i) / count)
			var at := Vector3(u, 0.0, line) if along_x else Vector3(line, 0.0, u)
			_box(st, null, at + Vector3(-0.05, 0.0, -0.05), at + Vector3(0.05, PICKET_HIGH + 0.1, 0.05), PICKET)


## Pickets along the line `line` (z if `along_x`, else x), from `u0` to `u1` along it, each from `bottom` up to
## PICKET_HIGH, pointed.
func _pickets(st: SurfaceTool, along_x: bool, line: float, u0: float, u1: float, bottom: float) -> void:
	var u := u0 + 0.06
	while u < u1 - 0.04:
		var a := Vector3(u - 0.035, bottom, line - 0.01) if along_x else Vector3(line - 0.01, bottom, u - 0.035)
		var b := Vector3(u + 0.035, PICKET_HIGH - 0.06, line + 0.01) if along_x \
			else Vector3(line + 0.01, PICKET_HIGH - 0.06, u + 0.035)
		_box(st, null, a, b, PICKET)
		var tip := Vector3(u, PICKET_HIGH, line) if along_x else Vector3(line, PICKET_HIGH, u)
		var mid := (a + b) * 0.5
		var l := Vector3(u - 0.035, PICKET_HIGH - 0.06, line) if along_x else Vector3(line, PICKET_HIGH - 0.06, u - 0.035)
		var r := Vector3(u + 0.035, PICKET_HIGH - 0.06, line) if along_x else Vector3(line, PICKET_HIGH - 0.06, u + 0.035)
		LowPoly.add_tri(st, l, r, tip, mid + (Vector3(0, 0, 1) if along_x else Vector3(1, 0, 0)), PICKET)
		LowPoly.add_tri(st, l, r, tip, mid - (Vector3(0, 0, 1) if along_x else Vector3(1, 0, 0)), PICKET)
		u += 0.15


# --- The park -------------------------------------------------------------------------------------------------------

## The pocket park's two trees, his to climb (player.gd `trees`): trunks solid on layer 1, as the forest's are, and
## their crowns over them; its hedge along its south side; and south of it the row of trees, their trunks solid. Every
## crown is see-through, drawn by tree_crowns.gd (`crowns`), not in the grey mesh.
func _build_park(st: SurfaceTool) -> void:
	crowns = TreeCrowns.new()
	crowns.name = "TownCrowns"
	add_child(crowns)
	for spec: Array in [[OAK, OAK_TRUNK, OAK_CROWN], [MAPLE, MAPLE_TRUNK, MAPLE_CROWN]]:
		var at := Vector3(spec[0].x, 0.0, spec[0].y)
		var trunk: float = spec[1]
		var crown: float = spec[2]
		var shape := CylinderShape3D.new()
		shape.radius = trunk + 0.08
		shape.height = 2.0
		var col := CollisionShape3D.new()
		col.shape = shape
		col.position = at + Vector3(0.0, 1.0, 0.0)
		_solid.add_child(col)
		LowPoly.add_tube(st, [at, at + Vector3.UP * 1.4, at + Vector3.UP * (CLIMB_TOP + 0.6)],
			[trunk * 1.15, trunk, trunk * 0.75], 7, LowPoly.solid(TRUNK))
		crowns.add(at + Vector3.UP * (CLIMB_TOP + crown * 0.55), Vector3(crown, crown * 0.6, crown), 0.12,
			int(at.x * 10.0), CROWN)
		trees.append({"base": at, "top": at + Vector3.UP * CLIMB_TOP, "r0": trunk, "r1": trunk * 0.8,
			"clear": shape.radius})
	var hedge := Rect2(PARK.position.x, PARK_HEDGE.x, PARK.size.x, PARK_HEDGE.y - PARK_HEDGE.x)
	_hedge(st, Vector3(hedge.position.x, 0.0, hedge.position.y), Vector3(hedge.end.x, 0.0, hedge.end.y))
	for spec: Array in ROW:
		var at := Vector3(spec[0], 0.0, spec[1])
		var crown: float = spec[2]
		_box(st, _solid, at + Vector3(-ROW_TRUNK, 0.0, -ROW_TRUNK), at + Vector3(ROW_TRUNK, 2.6, ROW_TRUNK), TRUNK)
		# Its crown, widest 3 m up as its sketch was, over the trunk's top.
		crowns.add(at + Vector3.UP * (3.0 + crown * 0.35), Vector3(crown, crown * 0.7, crown), 0.12, int(at.x * 10.0),
			CROWN)


## A low hedge from corner `a` to corner `b` on the ground (x, z): drawn HEDGE_HIGH high, solid to SOLID_TALL on the
## fences' layer, as the gully's low bank is.
func _hedge(st: SurfaceTool, a: Vector3, b: Vector3) -> void:
	_box(null, _fences, Vector3(a.x, -0.3, a.z), Vector3(b.x, SOLID_TALL, b.z))
	_box(st, null, Vector3(a.x, 0.0, a.z), Vector3(b.x, HEDGE_HIGH, b.z), HEDGE)
	_box(st, null, Vector3(a.x + 0.08, HEDGE_HIGH, a.z + 0.08), Vector3(b.x - 0.08, HEDGE_HIGH + 0.12, b.z - 0.08), HEDGE)


# --- The edges ------------------------------------------------------------------------------------------------------

## The town's edges, so he can't leave it (C5), with the town fence (city.gd) on its west:
##   - north: a barricade across the kerb strip, the frontage road and the sidewalk, in line with Main Street's south
##     pavement (Main Street's a backdrop he never walks), and a low hedge on from it to the diner's corner;
##   - east: the wall at EAST_WALL, its gate across the lane (`_build_east_gate`), and the block beyond, drawn only;
##   - south: a low hedge.
func _build_edges(st: SurfaceTool) -> void:
	var t := SOLID_THICK * 0.5
	var north := NORTH_EDGE
	# The barricade: striped boards on trestles, solid to SOLID_TALL on the fences' layer.
	_box(null, _fences, Vector3(FENCE_X, -0.3, north - t), Vector3(SIDEWALK_END, SOLID_TALL, north + t))
	var x := FENCE_X + 0.1
	while x < SIDEWALK_END - 0.5:
		var x1 := minf(x + 1.8, SIDEWALK_END - 0.05)
		for leg: float in [x + 0.15, x1 - 0.15]:
			_box(st, null, Vector3(leg - 0.04, 0.0, north - 0.25), Vector3(leg + 0.04, 0.95, north - 0.17), POST_GREY)
			_box(st, null, Vector3(leg - 0.04, 0.0, north + 0.17), Vector3(leg + 0.04, 0.95, north + 0.25), POST_GREY)
		for y: float in [0.55, 0.85]:
			var stripe := 0.3
			var u := x
			var light := true
			while u < x1 - 0.01:
				var u1 := minf(u + stripe, x1)
				_box(st, null, Vector3(u, y, north - 0.03), Vector3(u1, y + 0.18, north + 0.03),
					STRIPE if light else POST_GREY)
				light = not light
				u = u1
		x = x1 + 0.1
	_hedge(st, Vector3(SIDEWALK_END, 0.0, north - 0.3), Vector3(DINER.position.x + 0.3, 0.0, north + 0.3))
	_hedge(st, Vector3(DINER.position.x - 0.3, 0.0, north + 0.3), Vector3(DINER.position.x + 0.3, 0.0,
		DINER.position.y))
	# The east wall, either side of its gate.
	for span: Vector2 in [Vector2(NORTH_EDGE, GATE_Z.x), Vector2(GATE_Z.y, SOUTH_EDGE)]:
		_box(st, _solid, Vector3(EAST_WALL - 0.15, 0.0, span.x), Vector3(EAST_WALL + 0.15, EAST_HIGH, span.y), BRICK)
		_box(st, null, Vector3(EAST_WALL - 0.2, EAST_HIGH, span.x), Vector3(EAST_WALL + 0.2, EAST_HIGH + 0.1, span.y),
			POST_GREY)
	for z: float in [GATE_Z.x, GATE_Z.y]:
		_box(st, _solid, Vector3(EAST_WALL - 0.22, 0.0, z - 0.22), Vector3(EAST_WALL + 0.22, EAST_HIGH + 0.3, z + 0.22),
			BRICK)
	# The block beyond, Level 3's: low dark houses either side of the lane, drawn only.
	for span: Vector2 in [Vector2(NORTH_EDGE, GATE_Z.x - 2.0), Vector2(GATE_Z.y + 2.0, SOUTH_EDGE)]:
		var z := span.x
		while z < span.y - 3.0:
			var deep := minf(_rng.randf_range(6.0, 9.0), span.y - z)
			_box(st, null, Vector3(EAST_WALL + 2.5, 0.0, z + 0.5), Vector3(MAIN_EAST, _rng.randf_range(3.0, 5.5), z + deep
				- 0.5), BACKDROP_DARK)
			z += deep
	# South: a low hedge, from the fence to the east wall.
	_hedge(st, Vector3(FENCE_X, 0.0, SOUTH_EDGE), Vector3(EAST_WALL + 0.15, 0.0, SOUTH_EDGE + 0.6))


## The east gate across the lane: two leaves of chain-link in tube frames, padlocked where they meet. On its own body
## (`east_gate`), solid to GATE_HIGH, shut.
func _build_east_gate(st: SurfaceTool) -> void:
	var x := EAST_WALL
	_box(null, east_gate, Vector3(x - 0.08, -0.3, GATE_Z.x), Vector3(x + 0.08, GATE_HIGH, GATE_Z.y))
	var mid := (GATE_Z.x + GATE_Z.y) * 0.5
	for leaf: Vector2 in [Vector2(GATE_Z.x + 0.25, mid - 0.03), Vector2(mid + 0.03, GATE_Z.y - 0.25)]:
		for y: float in [0.08, GATE_HIGH - 0.08]:
			_box(st, null, Vector3(x - 0.03, y - 0.03, leaf.x), Vector3(x + 0.03, y + 0.03, leaf.y), METAL)
		for z: float in [leaf.x, leaf.y]:
			_box(st, null, Vector3(x - 0.03, 0.05, z - 0.03), Vector3(x + 0.03, GATE_HIGH - 0.05, z + 0.03), METAL)
		for k in 7:
			var y := 0.25 + (GATE_HIGH - 0.45) * k / 6.0
			_box(st, null, Vector3(x - 0.01, y, leaf.x), Vector3(x + 0.01, y + 0.02, leaf.y), METAL)
	# The padlock and its chain.
	_box(st, null, Vector3(x - 0.07, 1.0, mid - 0.18), Vector3(x + 0.07, 1.08, mid + 0.18), POST_GREY)
	_box(st, null, Vector3(x - 0.1, 0.82, mid - 0.07), Vector3(x + 0.1, 0.98, mid + 0.07), DOOR)


# --- The walkways ---------------------------------------------------------------------------------------------------

## The town's walkways, as the camp's (campsite.gd `_bake_walkways`): a navigation mesh baked from the static colliders,
## cells 0.1 m, over the town's side, from the fence's line to the east wall and from its north edge to its south. It
## goes round the buildings, the fences, the trees and the edges; the town fence's gap and the two lots' squeezes are on
## the gap's layer, in its mask, so they stay solid to the people and the dogs (C7). The city's ground is its floor.
func _bake_walkways() -> void:
	var map := get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(map, WALK_CELL.x)
	NavigationServer3D.map_set_cell_height(map, WALK_CELL.y)
	var nav := NavigationMesh.new()
	nav.cell_size = WALK_CELL.x
	nav.cell_height = WALK_CELL.y
	nav.agent_radius = WALK_CELL.x * 3.0
	nav.agent_height = WALK_CELL.y * 35.0
	nav.agent_max_climb = WALK_CELL.y * 2.0
	nav.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav.geometry_collision_mask = 1 | ChaseLane.BARRIER_LAYER | ChaseLane.GAP_LAYER
	nav.filter_baking_aabb = AABB(Vector3(FENCE_X, -0.5, NORTH_EDGE), Vector3(EAST_WALL - FENCE_X, 2.5,
		SOUTH_EDGE - NORTH_EDGE))
	var began := Time.get_ticks_usec()
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nav, source, get_parent())
	NavigationServer3D.bake_from_source_geometry_data(nav, source)
	bake_ms = (Time.get_ticks_usec() - began) / 1000.0
	walkways = NavigationRegion3D.new()
	walkways.name = "TownWalkways"
	walkways.navigation_mesh = nav
	add_child(walkways)

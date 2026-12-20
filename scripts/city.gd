extends Node3D
## Level 2, the city (CHANGE-BRIEF.md, revised 16 Dec 2026: "Level 2, the city, from where the roll leaves him"; its
## plan design/level2/PLAN.md; its design the claude.ai canvas "The city: Level 2 design"). main.gd builds it in place
## of the forest and the camp when Level 2 is chosen: Continue on the title, or F1's "The city: where he lands".
##
## In its own coordinates, laid out from where Level 1's roll leaves him, not placed east of the forest, so nothing in
## Level 1 that goes by where he is reaches into it: x east, z south, y up; the origin on the road's near edge where he
## came to rest, the verge's height y 0. Its numbers are the canvas's, 13 px a metre.
##
## Phase 1's first piece (17 Dec 2026), the way in, in grey: the bank behind him, too high to climb (C4); the verge; the
## highway with no traffic, its two carriageways drawn by Level 1's road code (chase_lane.gd `draw_road`); the median's
## barrier, a hop up (F); the tunnels' portals north and south; the town fence and its gap under the wire, Ctrl (C7);
## past it the kerb strip, the frontage road and the sidewalk.
##
## Phase 1's second piece (17 Dec 2026), the town in grey, past the fence: town.gd, added last (`town`), with its own
## edges, its two trees (`trees`) and its walkways.
##
## Phase 2's (17 Dec 2026), the culvert under the highway: its mouth on the verge, the grate in the median, the kerb
## drain past the fence (culvert.gd, `culvert`).

const LowPoly := preload("res://scripts/lowpoly.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")
const Town := preload("res://scripts/town.gd")
const Culvert := preload("res://scripts/culvert.gd")
const Diner := preload("res://scripts/diner.gd")
const LaneBins := preload("res://scripts/lane_bins.gd")
const DinerPatio := preload("res://scripts/diner_patio.gd")
const Birdbath := preload("res://scripts/birdbath.gd")
const LotBin := preload("res://scripts/lot_bin.gd")
const TownFame := preload("res://scripts/town_fame.gd")
const CarPark := preload("res://scripts/car_park.gd")

## Level 1's, so the two meet: the bank behind him, its face's lean, the verge he lands on, the road's width.
const BANK := ChaseLane.BANK
const BANK_FACE := ChaseLane.BANK_FACE
const VERGE := ChaseLane.VERGE
const ROAD := ChaseLane.ROAD
## The highway, west to east from the road's near edge (x 0): southbound (ROAD), the median, northbound (ROAD), its
## shoulder and the east verge, to the town fence at x 21.
const MEDIAN := 2.0
const SHOULDER := 2.5
const EAST_VERGE := 2.5
## The median's barrier down its middle: 0.8 m high, flat on top and wide enough to scramble onto (F: player.gd's hop
## up, onto a ledge HOP_UP_HIGH 0.42 to 0.85 m over his feet, in the "hop_up" group), wider at its foot, as a concrete
## barrier is. Solid as BARRIER_TOP wide.
const BARRIER_HIGH := 0.8
const BARRIER_TOP := 0.5
const BARRIER_FOOT := 0.7
const BARRIER_KNEE := 0.25
## The town fence: chain-link, too high to jump or hop, on the run's fences' layer (ChaseLane.BARRIER_LAYER, the
## water's), so the people will see through it as they see over those. Its gap under the wire is in line with where he
## opens: GAP_WIDE across, its hole GAP_HIGH under the wire, as the rock slab's squeeze is high. Its collider is on the
## gap's layer (player.gd GAP_LAYER) to FENCE_HIGH: solid to him but while he sneaks, and to the people and the dogs
## always (C7), as the slab's is.
const FENCE_HIGH := 1.8
const POST_EVERY := 2.5
const WIRES := 6
const GAP_Z := 0.0
const GAP_WIDE := 0.9
const GAP_HIGH := 0.6
## Past the fence: the kerb strip, the frontage road and the sidewalk; the frontage road from Main Street's side
## (FRONTAGE_Z.x) to its end (FRONTAGE_Z.y). Its turning circle, Main Street and the town are the second piece's.
const KERB := 1.5
const FRONTAGE := 6.0
const FRONTAGE_Z := Vector2(-24.2, 12.8)
const SIDEWALK := 2.0
## The tunnels' portals, north (z NORTH) and south (z SOUTH), across from the bank's hill to the fence; each
## carriageway goes in by a bore of its own, BORE_SPARE wider each side, BORE_HIGH high and dark BORE_DEEP in, where
## it's shut. A step onto a lane toward one is a honk and a tumble back once there's traffic (C5, phase 2).
const NORTH := -20.0
const SOUTH := 29.0
const PORTAL_HIGH := 6.0
const HILL_DEEP := 40.0
const BORE_HIGH := 5.0
const BORE_DEEP := 6.0
const BORE_SPARE := 0.3
## How far west the forest goes behind the bank.
const FOREST_WEST := -30.0
## How high the bank's wall over its lip is solid, as the run's walls are.
const WALL_HIGH := 1.4
## Where Level 2 opens: where Level 1's roll left him (ChaseLane.REST_IN / 2 onto the road), OPEN_BACK back onto the
## verge, facing the road (main.gd turns him east).
const OPEN_BACK := 1.0
## The forest's edge over the bank: this many trees, in grey.
const TREES := 46

## Its grey, in its own colours as the night has them, not turned (as Level 1's road isn't).
const GRASS := Color("3e4a3d")
const BANK_EARTH := Color("5b5147")
const FOREST_FLOOR := Color("323e30")
const TRUNK := Color("3d352f")
const CROWN := Color("2a3a2f")
const CONCRETE := Color("77766f")
const BARRIER_GREY := Color("9b9a93")
const KERB_GREY := Color("8a8984")
const SIDEWALK_GREY := Color("6c6b67")
const GROUND := Color("4b4a47")
const HILL := Color("535650")
const TUNNEL := Color("0b0c0f")
const FENCE_METAL := Color("8c9196")

## Where he starts (main.gd).
var start: Vector3
## The trees he can climb (player.gd `trees`): the town's, its park's oak and maple.
var trees: Array[Dictionary] = []
## The town, past the fence (town.gd).
var town: Node3D
## The culvert under the highway (culvert.gd): main.gd gives it him.
var culvert: Node3D
## Since 17 Dec 2026, the diner's service yard: the dumpster, its lid, screen and crates (diner.gd; CHANGE-BRIEF.md,
## "what phase 3 of the city builds, its first piece, the cook and the dumpster"). main.gd gives it him, the cook and the
## town's tasks.
var diner: Node3D
## Since 17 Dec 2026, the domino bins in the back lane, task 6 (lane_bins.gd; CHANGE-BRIEF.md, "what phase 4 of the city
## builds, its first piece, the domino bins"). main.gd gives it the town and its tasks.
var lane_bins: Node3D
## Since 18 Dec 2026, the diner's patio: its tables, chairs and the pie, task 2 (diner_patio.gd; CHANGE-BRIEF.md, "what
## phase 3 of the city builds, the customer and the pie"). Built before the town, so its walkways go round them.
var patio: Node3D
## Since 19 Dec 2026, lot 2's birdbath (birdbath.gd; CHANGE-BRIEF.md, "what phase 4 of the city builds, its second
## piece, the birdbath"); since 20 Dec 2026 a prop, its task taken out ("task 5 taken out, the birdbath left as a
## prop").
var birdbath: Node3D
## Since 19 Dec 2026, lot 1's raccoon-proof bin (lot_bin.gd; CHANGE-BRIEF.md, "what phase 4 of the city builds, its third
## piece, the raccoon-proof bin"); since 20 Dec 2026 a prop, its task, cords and motion light taken out ("task 4 taken
## out, the bin left as a prop").
var lot_bin: Node3D
## Since 19 Dec 2026, the town's photos and posters and the canvas's four other lampposts (town_fame.gd; CHANGE-BRIEF.md,
## "what phase 3 of the city builds, its last piece, photos and posters"): built before the town, so its walkways go
## round the posts.
var town_fame: Node3D
## Since 20 Dec 2026, the car park's shopping cart, its parked cars and its trolley bay (car_park.gd; CHANGE-BRIEF.md,
## "what the city builds, the car park's shopping cart").
var car_park: Node3D
## The fence's gap's collider, on the gap's layer.
var fence_gap: StaticBody3D
## The median's barrier, in the "hop_up" group.
var barrier: StaticBody3D

var _walls: StaticBody3D
var _rng := RandomNumberGenerator.new()


## The town fence's line: past southbound, the median, northbound, its shoulder and the east verge (x 21).
static func fence_x() -> float:
	return ROAD + MEDIAN + ROAD + SHOULDER + EAST_VERGE


## The median barrier's line (x 8).
static func barrier_x() -> float:
	return ROAD + MEDIAN * 0.5


## The bank's foot (x −4.5), where the verge starts; its lip is BANK_FACE further west, BANK up.
static func bank_foot() -> float:
	return -VERGE


func _ready() -> void:
	_rng.seed = 1702
	start = Vector3(ChaseLane.REST_IN * 0.5 - OPEN_BACK, 0.0, GAP_Z)
	_walls = _body("CityWalls", 1)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_build_ground(st)
	_build_bank(st)
	_build_barrier(st)
	_build_portal(st, NORTH, -1.0)
	_build_portal(st, SOUTH, 1.0)
	_build_fence(st)
	var grey := MeshInstance3D.new()
	grey.name = "CityGreyMesh"
	grey.mesh = LowPoly.commit(st)
	add_child(grey)
	culvert = Culvert.new()
	culvert.name = "Culvert"
	add_child(culvert)
	# Since 17 Dec 2026, before the town, so its walkways go round the dumpster, its screen and the crates.
	diner = Diner.new()
	diner.name = "Diner"
	add_child(diner)
	# Since 18 Dec 2026, the patio's tables and chairs, before the town too.
	patio = DinerPatio.new()
	patio.name = "DinerPatio"
	add_child(patio)
	# Since 17 Dec 2026, the domino bins, before the town too, so its walkways go round them standing.
	lane_bins = LaneBins.new()
	lane_bins.name = "LaneBins"
	add_child(lane_bins)
	# Since 19 Dec 2026, lot 2's birdbath (a prop since 20 Dec 2026), before the town too, so its walkways go round its
	# bowl.
	birdbath = Birdbath.new()
	birdbath.name = "Birdbath"
	add_child(birdbath)
	# Since 19 Dec 2026, lot 1's bin (a prop since 20 Dec 2026), before the town too, so its walkways go round it.
	lot_bin = LotBin.new()
	lot_bin.name = "LotBin"
	add_child(lot_bin)
	# Since 19 Dec 2026, the town's photos and posters and its four other lampposts, before the town too, so its
	# walkways go round the posts.
	town_fame = TownFame.new()
	town_fame.name = "TownFame"
	add_child(town_fame)
	# Since 20 Dec 2026, the car park's parked cars, its trolley bay and its stray cart, before the town too, so its
	# walkways go round the cars and the bay (the cart's on the props' layer, which they leave out).
	car_park = CarPark.new()
	car_park.name = "CarPark"
	add_child(car_park)
	# Last, so its walkways are baked from everything above.
	town = Town.new()
	town.name = "Town"
	add_child(town)
	trees.assign(town.trees)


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


# --- The ground -----------------------------------------------------------------------------------------------------

## The ground under it all at the verge's height, solid; and on it, west to east, the verge, the two carriageways and
## the median between them, the shoulder, the east verge; past the fence the kerb strip, the frontage road and the
## sidewalk (the town's ground is town.gd's).
func _build_ground(st: SurfaceTool) -> void:
	var north_in := NORTH - BORE_DEEP
	var south_in := SOUTH + BORE_DEEP
	var floor_body := _body("CityGround", 1)
	_box(st, floor_body, Vector3(bank_foot() - 1.0, -1.0, NORTH - HILL_DEEP), Vector3(Town.EAST_WALL + 1.0, 0.0, SOUTH + HILL_DEEP))
	var fx := fence_x()
	# Beyond the walls, so there's ground to the haze.
	ChaseLane.flat_strip(st, FOREST_WEST, Town.MAIN_EAST + 60.0, NORTH - HILL_DEEP, SOUTH + HILL_DEEP, -0.02, GROUND)
	ChaseLane.flat_strip(st, bank_foot(), 0.0, NORTH, SOUTH, 0.002, GRASS)
	ChaseLane.draw_road(st, 0.0, 0.0, north_in, south_in)
	ChaseLane.flat_strip(st, ROAD, ROAD + MEDIAN, north_in, south_in, 0.002, CONCRETE)
	ChaseLane.draw_road(st, ROAD + MEDIAN, 0.0, north_in, south_in)
	ChaseLane.flat_strip(st, ROAD * 2.0 + MEDIAN, ROAD * 2.0 + MEDIAN + SHOULDER, NORTH, SOUTH, 0.004, ChaseLane.ASPHALT)
	ChaseLane.flat_strip(st, fx - EAST_VERGE, fx, NORTH, SOUTH, 0.002, GRASS)
	ChaseLane.flat_strip(st, fx, fx + KERB, NORTH, SOUTH, 0.003, GRASS)
	ChaseLane.flat_strip(st, fx + KERB - 0.15, fx + KERB, NORTH, SOUTH, 0.004, KERB_GREY)
	ChaseLane.draw_road(st, fx + KERB, 0.0, FRONTAGE_Z.x, FRONTAGE_Z.y, FRONTAGE)
	ChaseLane.flat_strip(st, fx + KERB + FRONTAGE, fx + KERB + FRONTAGE + SIDEWALK, FRONTAGE_Z.x, FRONTAGE_Z.y, 0.004,
		SIDEWALK_GREY)


# --- The bank -------------------------------------------------------------------------------------------------------

## The bank behind him, Level 1's: from the verge up BANK to its lip, BANK_FACE further west, between the portals'
## hills; the forest's floor over it, and its edge in grey trees. Solid to BANK, and a wall WALL_HIGH more over its lip,
## so there's no way back up (C4): his best jump is 0.51 m, and it's no ledge to hop up onto.
func _build_bank(st: SurfaceTool) -> void:
	var foot := bank_foot()
	var lip := foot - BANK_FACE
	_box(null, _walls, Vector3(FOREST_WEST, -1.0, NORTH - HILL_DEEP), Vector3(foot, BANK, SOUTH + HILL_DEEP))
	_box(null, _walls, Vector3(lip, BANK, NORTH - HILL_DEEP), Vector3(foot, BANK + WALL_HIGH, SOUTH + HILL_DEEP))
	# Its face, leaning back from the verge to the lip, a little ragged along it.
	var z := NORTH
	var step := 1.5
	while z < SOUTH - 0.001:
		var z1 := minf(z + step, SOUTH)
		var lean0 := lip + _rng.randf_range(-0.08, 0.08)
		var lean1 := lip + _rng.randf_range(-0.08, 0.08)
		var inside := Vector3(foot - 1.0, BANK * 0.5, (z + z1) * 0.5)
		LowPoly.add_tri(st, Vector3(foot, 0.0, z), Vector3(foot, 0.0, z1), Vector3(lean1, BANK, z1), inside, BANK_EARTH)
		LowPoly.add_tri(st, Vector3(foot, 0.0, z), Vector3(lean1, BANK, z1), Vector3(lean0, BANK, z), inside, BANK_EARTH)
		z = z1
	ChaseLane.flat_strip(st, FOREST_WEST, lip + 0.1, NORTH, SOUTH, BANK, FOREST_FLOOR)
	for i in TREES:
		var at := Vector3(_rng.randf_range(FOREST_WEST + 2.0, lip - 0.8), BANK, _rng.randf_range(NORTH + 1.0, SOUTH - 1.0))
		_tree(st, at, _rng.randf_range(1.0, 1.7), _rng.randf_range(3.5, 5.5))


## A grey tree at `at`: a trunk, and a cone `wide` round and `tall` high over it.
func _tree(st: SurfaceTool, at: Vector3, wide: float, tall: float) -> void:
	_box(st, null, at + Vector3(-0.12, 0.0, -0.12), at + Vector3(0.12, 1.2, 0.12), TRUNK)
	var base := at + Vector3.UP * 0.9
	var top := base + Vector3.UP * tall
	var inside := base + Vector3.UP * tall * 0.3
	var sides := 7
	var turn := _rng.randf() * TAU
	for k in sides:
		var a := base + Vector3(cos(turn + TAU * k / sides), 0.0, sin(turn + TAU * k / sides)) * wide
		var b := base + Vector3(cos(turn + TAU * (k + 1) / sides), 0.0, sin(turn + TAU * (k + 1) / sides)) * wide
		LowPoly.add_tri(st, a, b, top, inside, CROWN)
		LowPoly.add_tri(st, a, b, base, top, CROWN)


# --- The median -----------------------------------------------------------------------------------------------------

## The median's barrier down its middle, from bore to bore: solid as a box BARRIER_TOP wide and BARRIER_HIGH high, in the
## "hop_up" group so F scrambles him up onto it (player.gd `_hop_up_spot`); drawn wider at its foot.
func _build_barrier(st: SurfaceTool) -> void:
	barrier = _body("CityMedianBarrier", 1)
	barrier.add_to_group("hop_up")
	var x := barrier_x()
	var z0 := NORTH - BORE_DEEP
	var z1 := SOUTH + BORE_DEEP
	_box(null, barrier, Vector3(x - BARRIER_TOP * 0.5, 0.0, z0), Vector3(x + BARRIER_TOP * 0.5, BARRIER_HIGH, z1))
	# Its profile: the foot, the slope in to its knee, and straight up to its top.
	var profile := [Vector2(-BARRIER_FOOT * 0.5, 0.0), Vector2(-BARRIER_TOP * 0.5, BARRIER_KNEE),
		Vector2(-BARRIER_TOP * 0.5, BARRIER_HIGH), Vector2(BARRIER_TOP * 0.5, BARRIER_HIGH),
		Vector2(BARRIER_TOP * 0.5, BARRIER_KNEE), Vector2(BARRIER_FOOT * 0.5, 0.0)]
	var inside_y := BARRIER_HIGH * 0.4
	for k in profile.size() - 1:
		var p: Vector2 = profile[k]
		var q: Vector2 = profile[k + 1]
		var inside := Vector3(x, inside_y, (z0 + z1) * 0.5)
		LowPoly.add_tri(st, Vector3(x + p.x, p.y, z0), Vector3(x + q.x, q.y, z0), Vector3(x + q.x, q.y, z1), inside,
			BARRIER_GREY)
		LowPoly.add_tri(st, Vector3(x + p.x, p.y, z0), Vector3(x + q.x, q.y, z1), Vector3(x + p.x, p.y, z1), inside,
			BARRIER_GREY)


# --- The portals ----------------------------------------------------------------------------------------------------

## A tunnel's portal across the highway at z `face`, its hill going on away from the level (`out`: −1 north, 1 south),
## from the forest's side to the fence's line: solid, but for a bore over each carriageway, dark and shut BORE_DEEP in.
func _build_portal(st: SurfaceTool, face: float, out: float) -> void:
	var far := face + out * HILL_DEEP
	var in_z := face + out * BORE_DEEP
	var s_bore := Vector2(-BORE_SPARE, ROAD + BORE_SPARE)
	var n_bore := Vector2(ROAD + MEDIAN - BORE_SPARE, ROAD * 2.0 + MEDIAN + BORE_SPARE)
	# The hill: west of the southbound bore, between the bores, and east of the northbound to the fence's line.
	for span: Vector2 in [Vector2(FOREST_WEST, s_bore.x), Vector2(s_bore.y, n_bore.x), Vector2(n_bore.y, fence_x())]:
		_box(st, _walls, Vector3(span.x, 0.0, face), Vector3(span.y, PORTAL_HIGH, far), HILL)
	for bore: Vector2 in [s_bore, n_bore]:
		# Over the bore, and its dark: shut BORE_DEEP in.
		_box(st, null, Vector3(bore.x, BORE_HIGH, face), Vector3(bore.y, PORTAL_HIGH, far), HILL)
		_box(st, _walls, Vector3(bore.x, 0.0, in_z), Vector3(bore.y, BORE_HIGH, in_z + out * 0.5), TUNNEL)
		# Its walls and roof dark inside, so it reads as a tunnel going on.
		var mid := Vector3((bore.x + bore.y) * 0.5, BORE_HIGH * 0.5, (face + in_z) * 0.5)
		for wall_x: float in [bore.x + 0.01, bore.y - 0.01]:
			LowPoly.add_tri(st, Vector3(wall_x, 0.0, face), Vector3(wall_x, BORE_HIGH, face), Vector3(wall_x, BORE_HIGH, in_z),
				mid, TUNNEL)
			LowPoly.add_tri(st, Vector3(wall_x, 0.0, face), Vector3(wall_x, BORE_HIGH, in_z), Vector3(wall_x, 0.0, in_z),
				mid, TUNNEL)
		var roof := BORE_HIGH - 0.01
		LowPoly.add_tri(st, Vector3(bore.x, roof, face), Vector3(bore.y, roof, face), Vector3(bore.y, roof, in_z), mid,
			TUNNEL)
		LowPoly.add_tri(st, Vector3(bore.x, roof, face), Vector3(bore.y, roof, in_z), Vector3(bore.x, roof, in_z), mid,
			TUNNEL)


# --- The fence ------------------------------------------------------------------------------------------------------

## The town fence along x 21, from portal to portal: posts, a top rail and its wire, its gap under the wire at GAP_Z.
## Solid on the run's fences' layer either side of the gap; the gap itself on the gap's layer, to FENCE_HIGH.
func _build_fence(st: SurfaceTool) -> void:
	var x := fence_x()
	var fence := _body("CityFence", ChaseLane.BARRIER_LAYER)
	var g0 := GAP_Z - GAP_WIDE * 0.5
	var g1 := GAP_Z + GAP_WIDE * 0.5
	var half := ChaseLane.SOLID_THICK * 0.5
	_box(null, fence, Vector3(x - half, -0.3, NORTH), Vector3(x + half, FENCE_HIGH, g0))
	_box(null, fence, Vector3(x - half, -0.3, g1), Vector3(x + half, FENCE_HIGH, SOUTH))
	fence_gap = _body("CityFenceGap", ChaseLane.GAP_LAYER)
	_box(null, fence_gap, Vector3(x - half, -0.3, g0), Vector3(x + half, FENCE_HIGH, g1))
	# Since 17 Dec 2026 its Ctrl, "Sneak under", over it, as the run's squeeze's (camp_input.gd, the "squeeze" group).
	var marker := Node3D.new()
	marker.name = "CityFenceGapMarker"
	marker.position = Vector3(x, 0.3, GAP_Z)
	marker.add_to_group("squeeze")
	add_child(marker)
	# Posts every about POST_EVERY, and one either side of the gap.
	var posts: Array[float] = [g0, g1]
	var count := int(ceil((SOUTH - NORTH) / POST_EVERY))
	for i in count + 1:
		var z := NORTH + (SOUTH - NORTH) * i / count
		if absf(z - g0) > 0.6 and absf(z - g1) > 0.6:
			posts.append(z)
	for z: float in posts:
		_box(st, null, Vector3(x - 0.035, 0.0, z - 0.035), Vector3(x + 0.035, FENCE_HIGH + 0.08, z + 0.035), FENCE_METAL)
	_box(st, null, Vector3(x - 0.025, FENCE_HIGH - 0.03, NORTH), Vector3(x + 0.025, FENCE_HIGH + 0.02, SOUTH), FENCE_METAL)
	# Its wire, in lines: over the gap only from GAP_HIGH up.
	for k in WIRES:
		var y := 0.12 + (FENCE_HIGH - 0.2) * k / (WIRES - 1)
		if y < GAP_HIGH:
			_box(st, null, Vector3(x - 0.01, y, NORTH), Vector3(x + 0.01, y + 0.02, g0), FENCE_METAL)
			_box(st, null, Vector3(x - 0.01, y, g1), Vector3(x + 0.01, y + 0.02, SOUTH), FENCE_METAL)
		else:
			_box(st, null, Vector3(x - 0.01, y, NORTH), Vector3(x + 0.01, y + 0.02, SOUTH), FENCE_METAL)
	# The gap's torn edge: the wire's bottom line over it, a little bent up.
	_box(st, null, Vector3(x - 0.01, GAP_HIGH, g0), Vector3(x + 0.01, GAP_HIGH + 0.02, g1), FENCE_METAL)

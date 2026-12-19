extends Node3D
## The forest from design/reference/the-forest.jpg and the-rest.jpg, built in code:
## faceted ground plates, pines, broadleaf trees and birches, the raccoon's home pine
## with its hollow (now the title picture's, see HOME_TRUNK_HEIGHTS), a bench, a dirt
## path, a stream with a footbridge, and the log cabin across it. Trees, bushes and the
## cabin use `see_through`, which main.gd drives so the raccoon can still be seen when
## he walks behind them. With `night` on it's all drawn in its night colours (NIGHT),
## for the moonlit game.

const LowPoly := preload("res://scripts/lowpoly.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")

# Albedo colours. Lighting changes them on screen, so they were tuned until
# screenshots matched colours sampled from the reference images.
const GRASS := Color("6e8a69")
const PINE := Color("42613f")
const PINE_TRUNK := Color("6b645c")
const BARK := Color("625b52")
const CANOPIES := {
	"green": Color("6f8c4b"),
	"olive": Color("6c773f"),
	"yellow": Color("9c9a46"),
	"gold": Color("ab9f45"),
}
const BIRCH_BARK := Color("d2d3cc")
const BIRCH_MARK := Color("2a2b2a")
const BIRCH_LEAF := Color("b3c680")
const BUSH := Color("507548")
const ROCK := Color("8f8f8b")
const CAP := Color("a8653f")
const STEM := Color("e2d8c6")
const LEAVES := [Color("c96a32"), Color("d27f38"), Color("b85a2e"), Color("a8763a"), Color("7d8a45")]
const TUFT := Color("567a50")
const CATTAIL := Color("6b4a32")
const PATH := Color("978b73")
const PATH_EDGE := Color("7f7a60")
const WATER := Color("6688a8")
const WATER_DEEP := Color("5b7c9c")
const BANK := Color("8a7c5f")
const WOOD := Color("b39a77")
const LOG := Color("84714f")
const ROOF := Color("5e4b3e")
const ROOF_MOSS := Color("8f6a3c")
const FRAME := Color("c8c2ae")
const GLASS := Color("4f6f94")
const DOOR := Color("6a4e36")
const PLANK := Color("8d7a5c")
const SLAT := Color("7c836d")
const IRON := Color("4b5547")
const HOLLOW_FLOOR := Color("6e5039")
const HOLLOW_WALL := Color("553c2a")
const HOLLOW_DARK := Color("3a291c")
const NEST := [Color("8a8a3e"), Color("9c9845"), Color("7b7f3a"), Color("6f7a3a"), Color("b0703a")]

## The night colours (with `night` on), measured against the author's title picture,
## design/reference/title-screen.webp. Under the moon alone (night.gd) the day colours
## above come out too grey: the picture keeps its yellow trees warm, turns the
## pines blue-green and the grass dark. So at night each day colour is
## multiplied by its gain here, in linear light, as measured against the picture region
## by region. A vertex colour takes the gain of the day colour it's nearest to (or of
## that colour's darkened underside), if it's within NIGHT_MATCH; others stay as they are.
const NIGHT := [
	[GRASS, Color(0.48, 0.48, 0.48)], [TUFT, Color(0.62, 0.58, 0.44)],
	[PINE, Color(1.15, 1.0, 1.35)], [PINE_TRUNK, Color(0.77, 0.68, 0.67)], [BARK, Color(0.77, 0.68, 0.67)],
	[Color("6f8c4b"), Color(0.61, 0.56, 0.37)], [Color("6c773f"), Color(3.0, 2.0, 0.68)],
	[Color("9c9a46"), Color(2.5, 1.6, 0.52)], [Color("ab9f45"), Color(2.5, 1.55, 0.5)],
	[BIRCH_BARK, Color(1.38, 1.25, 1.22)], [BIRCH_MARK, Color(1, 1, 1)], [BIRCH_LEAF, Color(1.2, 1.15, 1.15)],
	[ROCK, Color(1.03, 1.03, 1.27)], [PATH, Color(1.4, 1.45, 1.45)], [PATH_EDGE, Color(1.4, 1.45, 1.45)],
	[WATER, Color(0.97, 0.79, 0.71)], [WATER_DEEP, Color(0.97, 0.79, 0.71)],
	[HOLLOW_WALL, Color(1.3, 0.9, 0.8)], [HOLLOW_FLOOR, Color(1.3, 0.9, 0.8)], [HOLLOW_DARK, Color(1.3, 0.9, 0.8)],
	[NEST[0], Color(1.2, 1.15, 1.5)], [NEST[1], Color(1.2, 1.15, 1.5)], [NEST[2], Color(1.2, 1.15, 1.5)],
	[NEST[3], Color(1.2, 1.15, 1.5)], [NEST[4], Color(1.0, 1.0, 1.3)],
]
const NIGHT_MATCH := 0.1

## The raccoon's home pine. The ground round its roots is his den.
const HOME := Vector3(0, 0, -0.5)
const DEN_RADIUS := 2.0
const START := Vector3(0, 0.02, 3.4)
const CABIN := Vector3(-5.5, 0, -20.0)
const BENCH := Vector3(6.0, 0, -1.6)
## Where the raccoon could first walk. Since 23 Oct 2026 he can go anywhere in REACH,
## but BOUNDS still sets how the forest was laid out (how close trees grow, where small
## things lie), so it stays as it is.
const BOUNDS := Rect2(-15, -23, 30, 33)
## Where scenery is generated.
const WORLD := Rect2(-44, -50, 88, 74)

## Level 1's campsite (campsite.gd) is out east, about 20 seconds' walk (40 m) from the
## home pine, as the author asked on 23 Oct 2026 ("move the party away like 25seconds
## walk away from the house tree", then "20seconds*"). It's a clearing round CAMP at the
## forest's south edge, so the open ground in front of the camera stays open, reached
## by a trodden trail (TRAIL_POINTS) along the edge of the trees, where the trees stand
## back to north of TRAIL_EDGE. No tree grows in either, without moving any other tree
## (see _plant_trees). The forest carries on east to EAST_END.
## On 7 Nov 2026 the camp grew, as the author asked ("expand it a little bigger. Things
## should be a little far away from each other so that we have enough space and working
## area to play in"): its clearing went from 7.5 m round to 11, growing east and a little
## south so its west edge stays where the trail meets it (x = 33), and the trees along
## the trail stand back a metre further (TRAIL_EDGE was 4.2), with a wider trodden path.
const CAMP := Vector2(44.0, 4.0)
const CAMP_RADIUS := 11.0
const TRAIL_POINTS := [Vector2(2.6, 3.0), Vector2(6.5, 4.8), Vector2(11.2, 6.9), Vector2(17.0, 6.8), Vector2(24.0, 6.1),
	Vector2(30.0, 5.6), Vector2(34.5, 4.4), Vector2(37.0, 3.6)]
const TRAIL_EDGE := 3.2
## The trail's width (m): its trodden edge, and the bare middle on it (0.55 and 0.36
## before 7 Nov 2026).
const TRAIL_WIDTH := Vector2(0.8, 0.55)
const EAST_END := 80.0
## Where the raccoon can go: the whole forest, everywhere a tree can grow, out to a
## fence just inside its edge, the only one in the level. Every tree and big rock in it
## is solid and every tree can be climbed. (There used to be invisible walls round the
## play area and along the stream; the author asked on 23 Oct 2026 for them to go:
## "remove the barriers u have in the game in the invisible barriers those are killing
## the game we are unable to play correctly".) The ground goes on GROUND_BEYOND metres
## further, so the camera doesn't see where it ends.
const REACH := Rect2(WORLD.position.x + 2.0, WORLD.position.y + 2.0, EAST_END - WORLD.position.x - 4.0,
	WORLD.size.y - 4.0)
const GROUND_BEYOND := 30.0
## The ground's solid (_build_ground_body) is cut into tiles at most GROUND_TILE across (m), each GROUND_DEPTH deep
## under the ground's top (m): on one box over the whole flat ground his landing sank 2 cm, on tiles of 8 m 1 mm, on
## tiles of 6 m and less not at all (measured headless, 14 Dec 2026).
const GROUND_TILE := 4.0
const GROUND_DEPTH := 1.0
## How far apart the bushes of the hedge round REACH stand (m): close enough that they
## make a solid hedge.
const EDGE_SPACING := 1.2
## How far past each of the lane's gate's posts the hedge's bushes are left out (m), so none stands in its gap: a bush
## reaches about 0.95 m round its middle.
const GATE_GAP_CLEAR := 1.5
## The stream and the path east of x = 50, where they stopped before: each drawn on
## from there along these points (the first two are their own last two).
const STREAM_EAST := [Vector2(34, -14.4), Vector2(50, -13.6), Vector2(64, -14.6), Vector2(76, -13.9),
	Vector2(92, -14.4)]
const FORK_EAST := [Vector2(20.0, -8.8), Vector2(50.0, -7.6), Vector2(66.0, -8.6), Vector2(78.0, -8.0),
	Vector2(92.0, -8.3)]

## The home pine, from the author's title picture (design/reference/title-screen.webp):
## since 21 Oct 2026 the level has the title's pine too, so the title hands over to the
## level's nap close-up without the tree changing. (The level's first home pine, from
## the-rest.jpg, was 9 m tall and wider, with a smaller hollow.) The trunk (heights and
## radii), then the skirt the hollow is cut into: its hem, its shoulder (where the tier
## above covers it), apex and radius, and how much narrower it is at the shoulder. Then
## the two tiers above it: hem, apex, radius.
const HOME_TRUNK_HEIGHTS := [0.0, 0.45, 2.4, 4.6]
const HOME_TRUNK_RADII := [0.62, 0.44, 0.36, 0.2]
const SKIRT_HEM := 2.1
const SKIRT_SHOULDER := 4.0
const SKIRT_APEX := 4.9
const SKIRT_RADIUS := 1.16
const SKIRT_TAPER := 0.82
const HOME_TIERS := [[4.12, 6.3, 1.0], [5.07, 7.3, 0.8]]
## Round the skirt (degrees from the front), its points and the notches between them in
## turn. The point at the front is a fold, and the two faces either side of it, out to
## the notches at SKIRT_FRONT degrees, hold the hollow, which straddles the fold as in
## the picture.
const SKIRT_ANGLES := [0.0, 54.0, 108.0, 144.0, 180.0, 216.0, 252.0, 306.0]
const SKIRT_FRONT := 54.0
## The hollow's opening, as measured in the picture (x across, height up): a pointed top
## on the fold, upper and lower corners, and the bottom on the fold. Then how deep it goes.
const OPENING := [Vector2(0, 3.95), Vector2(0.58, 3.69), Vector2(0.64, 2.77), Vector2(0, 2.53),
	Vector2(-0.64, 2.77), Vector2(-0.58, 3.69)]
const OPENING_DEPTH := 0.95
## The nest: leafy lumps (centre across and up from the middle of the hollow's floor,
## radius) that spill out over the lip.
const NEST_LUMPS := [[Vector2(0.0, 0.0), 0.26], [Vector2(-0.3, -0.02), 0.22], [Vector2(0.3, -0.02), 0.22],
	[Vector2(-0.12, 0.05), 0.2], [Vector2(0.16, 0.04), 0.2], [Vector2(-0.45, -0.06), 0.15], [Vector2(0.46, -0.06), 0.15]]

# Control points (x, z) for the path, its fork to the east, and the stream.
const PATH_POINTS := [Vector2(-50, -2.6), Vector2(-30, -3.4), Vector2(-17, -3.0), Vector2(-10, -4.2),
	Vector2(-5.5, -6.4), Vector2(-1.5, -8.8), Vector2(2.6, -10.8), Vector2(4.6, -12.7), Vector2(4.4, -15.0),
	Vector2(1.8, -16.6), Vector2(-2.6, -17.4), Vector2(-5.5, -17.2)]
const FORK_POINTS := [Vector2(0.6, -9.9), Vector2(6.0, -9.6), Vector2(12.0, -8.4), Vector2(20.0, -8.8),
	Vector2(50.0, -7.6)]
const STREAM_POINTS := [Vector2(-50, -11.4), Vector2(-34, -12.8), Vector2(-20, -12.0), Vector2(-10, -13.4),
	Vector2(-2, -12.6), Vector2(4.5, -13.6), Vector2(12, -14.6), Vector2(22, -13.4), Vector2(34, -14.4),
	Vector2(50, -13.6)]

## Since 27 Nov 2026 the stream is solid to him and to the campers, and flows (the author: "we can walk over the
## water in the game. So I don't want that. So update that we can't walk over the water. It's flowing. Some
## animation, if you can add it to the water, that'll be nice"). It flows east, from x = -50 to EAST_END and on.
##   - Solid: boxes over the water all along it (`water`, _build_water), on their own physics layer, WATER_LAYER,
##     which only he (player.gd) and the campers (camp_person.gd) collide with, and the campers' walkways go round
##     (campsite.gd `_bake_walkways`). Nothing else sees it: their sight crosses it, and a thing dropped over it
##     falls through to the water (camp_mallet.gd). WATER_SOLID either side of the middle: the water's widest, with
##     its wobble; WATER_TALL high, so no jump or hop off a tree lands on it.
##   - Crossed only by footbridges: the one where the path crosses it by the cabin, and a second (EAST_BRIDGE_X)
##     where the cake's chase crosses it on the way to the forest's north-east edge (since 30 Nov 2026 down the
##     chase's fenced lane, chase_lane.gd; the author was asked, and the second bridge is Claude Code's pick). BRIDGE_HALF: half the deck's width inside
##     its rails, and half its length. Boxes along the rails' outsides close the water off up to them.
##   - Flowing: two layers of pale ripple streaks over it (props/stream_flow.tscn, its clip
##     animations/stream_flow.tres), their textures sliding east, FLOW_TILES[i] metres to a tile, one tile in the
##     clip's 5 s: 0.6 and 0.4 m/s. A thing in the water drifts at FLOW_SPEED, as fast as the faster streaks.
## Built on 27 Nov 2026 by Claude Code, after everything else in the forest, with its own random numbers, so no tree,
## rock or leaf moved.
const WATER_LAYER := 1 << 10
const WATER_HALF := 0.98
const WATER_SOLID := 1.08
const WATER_TALL := 8.0
const EAST_BRIDGE_X := 64.4
const BRIDGE_HALF := Vector2(0.64, 1.85)
const FLOW_TILES := [3.0, 2.0]
const FLOW_SPEED := 0.6
## The streaks: how wide each layer is either side of the middle (m), how high it lies over the ground, and its
## colour, added over the water (night, day).
const FLOW_HALF := [0.86, 0.7]
const FLOW_Y := [0.011, 0.013]
const FLOW_NIGHT := [Color(0.5, 0.62, 0.8, 0.42), Color(0.62, 0.72, 0.88, 0.3)]
const FLOW_DAY := [Color(0.85, 0.92, 1.0, 0.45), Color(0.9, 0.95, 1.0, 0.35)]
const StreamFlow := preload("res://props/stream_flow.tscn")

## Trees placed by hand round the home pine, so that from the title screen's camera
## (title_screen.gd) they stand as the trees do in the author's title picture
## (design/reference/title-screen.webp): kind, position (x, z), and height in metres,
## worked out from where each stands and how tall it is in the picture. Those that would
## have stood on the path, in the stream or by the bin were moved along the camera's
## line of sight to the nearest free spot and resized to cover the same part of the
## picture; the two in the clearing in front of the pine, where he plays, were left out.
const HERO_TREES := [
	["olive", Vector2(-9.06, -8.29), 5.44], ["pine", Vector2(-6.52, -7.70), 7.13],
	["pine", Vector2(-18.28, -22.33), 8.45], ["pine", Vector2(-20.46, -31.00), 10.29],
	["green", Vector2(-3.07, -4.97), 5.46], ["green", Vector2(-5.73, -10.19), 3.97],
	["pine", Vector2(-0.06, -25.69), 9.58], ["pine", Vector2(2.44, -26.64), 8.47],
	["green", Vector2(4.61, -8.11), 6.85], ["gold", Vector2(5.44, -5.62), 5.77],
	["yellow", Vector2(9.66, -10.41), 6.98], ["birch", Vector2(8.35, -7.25), 4.46],
	["birch", Vector2(7.74, -3.55), 4.80], ["olive", Vector2(11.01, -6.88), 5.75],
	["pine", Vector2(15.95, -11.88), 7.66],
]

## Resolution of the masks that say how far a spot is from the path and the stream.
const MASK := 0.5
## Since 30 Nov 2026 (the author: "remove grass from the road", then "just remove flower and grass on the rad"): how far
## past a way's trodden edge a grass tuft's middle keeps (m), its blades reaching about 0.2 m out (_on_a_way).
const WAY_CLEAR := 0.3
## Where the random sequence stood after the old plated ground, which the rest of
## the forest was laid out from (see _build_ground).
const RNG_AFTER_GROUND := 6889569028940052091
## Cell size of the grid used to keep trees apart.
const SPACING_CELL := 3.3

## Where the raccoon curls up in the hollow, in world space.
var rest_spot: Transform3D
## Where he lands when he leaps out of the hollow: on the ground clear of the skirt,
## facing away from the tree.
var rest_exit: Transform3D
## The trunks the raccoon can climb, one per tree he can reach: `base` and `top`
## (where the branches start) in world space, the trunk's radius at each (`r0`, `r1`),
## and `clear`, its collider's radius. The home pine's also has `rest_spot` and `rest_exit`.
var climbable: Array[Dictionary] = []
var bin_spot := Vector3(7.6, 0, -1.1)
var can_spots: Array[Vector3] = [Vector3(6.9, 0, -0.3), Vector3(8.4, 0, -0.5), Vector3(7.8, 0, 0.3),
	Vector3(2.8, 0, 2.4), Vector3(-4.2, 0, 6.0)]
## Top of the stump the gnome stands on.
var gnome_spot: Vector3
var see_through: ShaderMaterial
## Set before it's added: draws everything in its night colours (NIGHT), for the
## moonlit game (night.gd).
var night := false
## Set before it's added: circles of ground (x, z, radius) kept clear of the small
## things (rocks, mushrooms, tufts and leaves), where the campsite stands
## (campsite.gd). The rest of the forest is laid out as it was without them.
var clearings: Array[Vector3] = []
## The grass sheet under everything, so the level can give it a texture.
var ground: MeshInstance3D
## Since 14 Dec 2026 the ground's solid body (`_build_ground_body`): flat, then down the run's slope and its bank
## (chase_lane.gd `height`). Its own body, so the camp's walkways leave it out of their bake (campsite.gd), as they
## left out the plane it was.
var ground_body: StaticBody3D
## Since 27 Nov 2026: the stream's middle, west to east, the way it flows, and how far along it each point is (m);
## the water's colliders (WATER_LAYER); its footbridges, each [middle, the way its deck runs] (x, z); its flow.
var stream_line := PackedVector2Array()
var stream_along := PackedFloat32Array()
var water: StaticBody3D
var bridges: Array = []
var flow: Node3D
## Since 30 Nov 2026: the cake's chase's run (chase_lane.gd), from the camp's east edge over the east footbridge to the
## forest's east edge; since 14 Dec 2026 down a gully to the bank there.
var lane: ChaseLane

var _rng := RandomNumberGenerator.new()
var _body: StaticBody3D
var _path: PackedVector2Array
var _fork: PackedVector2Array
## Since 30 Nov 2026: the trail's line, and the path's on east from x = 50 (_extend_east's), so grass keeps off them, and
## how far each mask cell is from any of the four ways (_on_a_way).
var _trail: PackedVector2Array
var _fork_east: PackedVector2Array
var _near_way := {}
var _stream: PackedVector2Array
## The stream's part east of x = 50 (_extend_east).
var _stream_east := PackedVector2Array()
var _bridge := Vector2.ZERO
var _bridge_dir := Vector2.UP
var _near_path := {}
var _near_stream := {}
var _spacing := {}
## Every tree: [position (x, z), kind, trunk radius].
var _trees: Array = []
## Mesh variants by kind: [[mesh, trunk radius], ...].
var _variants := {}
## Instances waiting to become MultiMeshes: key -> {mesh, xforms, see, shadow}.
var _batches := {}
## Each mesh's night version, by its batch name, and each colour's.
var _night_meshes := {}
var _night_colors := {}


func _ready() -> void:
	_rng.seed = 11
	see_through = ShaderMaterial.new()
	see_through.shader = preload("res://scripts/see_through.gdshader")
	_body = StaticBody3D.new()
	add_child(_body)
	_build_ground_body()

	_path = _spline(PATH_POINTS, 0.35)
	_fork = _spline(FORK_POINTS, 0.35)
	_stream = _spline(STREAM_POINTS, 0.35)
	_rasterize(_path, _near_path)
	_rasterize(_fork, _near_path)
	_rasterize(_stream, _near_stream)
	# Lines only, no random numbers, so nothing after this moves.
	_trail = _spline(TRAIL_POINTS, 0.35)
	_fork_east = _from_x(_spline(FORK_EAST, 0.35), FORK_EAST[1].x - 0.3)
	for line: PackedVector2Array in [_path, _fork, _trail, _fork_east]:
		_rasterize(line, _near_way, 2.5)
	_find_bridge()

	_make_variants()
	_build_ground()
	_build_path_and_stream()
	_build_bridge(_bridge, _bridge_dir)
	_build_home()
	_build_cabin()
	_build_bench()
	_plant_trees()
	_scatter()
	# Out east, after everything above, so none of that moves.
	_rng.seed = 13
	_extend_east()
	# Since 30 Nov 2026 the chase's run, laid out from the east footbridge (no random numbers) before the trees out
	# here grow, so none grows in it and nothing small lies in it (chase_lane.gd `no_tree`, `covers`). Since 14 Dec
	# 2026 everything stands on the ground's height (`_v3`), which falls east of chase_lane.gd FALL_FROM.
	lane = ChaseLane.new()
	lane.name = "ChaseLane"
	var east_bridge := _east_bridge(_stream_whole())
	lane.lay_out(east_bridge[0], east_bridge[1])
	_plant_east()
	_scatter_east()
	_build_trail()
	_build_edge()
	_flush()
	# Since 27 Nov 2026, after everything above and with its own random numbers, so none of that moves.
	_build_water()
	# Since 30 Nov 2026 the chase's run's fences, walls and track, after the water, with their own random numbers.
	add_child(lane)
	lane.build(self, _fork_east)


# --- Ground, path and stream -------------------------------------------------

## The ground: one smooth sheet of grass, lit evenly, with only a soft colour drift
## over tens of metres so it doesn't look painted on. Since 14 Dec 2026 it falls east of chase_lane.gd FALL_FROM down
## the run's slope and its bank, in the slope's own pieces (`ground_steps`), each lit as it faces.
func _build_ground() -> void:
	var cell := 2.0
	var origin := WORLD.position - Vector2.ONE * GROUND_BEYOND
	var nx := int(ceil((EAST_END + GROUND_BEYOND - origin.x) / cell))
	var nz := int(ceil((WORLD.end.y + GROUND_BEYOND - origin.y) / cell))
	var steps := ChaseLane.ground_steps()
	var xs := PackedFloat64Array()
	for i in nx + 1:
		var x := origin.x + i * cell
		if x <= steps[0] or x >= steps[-1]:
			xs.append(x)
	xs.append_array(steps)
	xs.sort()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in xs.size() - 1:
		if xs[i + 1] - xs[i] < 0.001:
			continue
		var fall := ChaseLane.height(Vector2(xs[i + 1], 0.0)) - ChaseLane.height(Vector2(xs[i], 0.0))
		var normal := Vector3(-fall / (xs[i + 1] - xs[i]), 1.0, 0.0).normalized()
		var up := [normal, normal, normal]
		for j in nz:
			var corners: Array[Vector3] = []
			var colors: Array[Color] = []
			for c: Vector2 in [Vector2(xs[i], j), Vector2(xs[i + 1], j), Vector2(xs[i + 1], j + 1), Vector2(xs[i], j + 1)]:
				var p := Vector2(c.x, origin.y + c.y * cell)
				corners.append(_v3(p))
				colors.append(_grass_at(p))
			LowPoly.add_tri_attrs(st, [corners[0], corners[1], corners[2]], up, [colors[0], colors[1], colors[2]], normal)
			LowPoly.add_tri_attrs(st, [corners[0], corners[2], corners[3]], up, [colors[0], colors[2], colors[3]], normal)
	ground = _add_mesh(LowPoly.commit(st))
	# The old plated ground drew from _rng. Carry on from where it left off, so every
	# tree, rock and leaf placed after this stays where it was.
	_rng.state = RNG_AFTER_GROUND


## The ground, solid (since 14 Dec 2026, CHANGE-BRIEF.md's revision of that day, "the cake's chase runs downhill to the
## road's lights"): as it's drawn (`_build_ground`), flat at 0 to chase_lane.gd FALL_FROM, then down the run's slope
## and its bank, a piece of collider under each piece of the slope (`ground_steps`), over the ground mesh's whole
## width; past them, and all round beyond the mesh, a plane at the verge's height. Till then one plane at 0
## (a WorldBoundaryShape3D), which the walkways' bake never saw: the camp's bake leaves this body out as well
## (campsite.gd _bake_walkways). The flat ground and each piece of the slope are cut into solid tiles, GROUND_TILE
## across and GROUND_DEPTH deep, each shape about its own middle: on one box over the whole flat ground he sank 2 cm
## as he landed, which moved the jump-edges test's heights and landing ticks; on a flat heightmap, exact but thin, a
## push out of the girl's chair put him through it, which failed two of the chair test's drags (found by the whole
## list, 14 Dec 2026).
func _build_ground_body() -> void:
	ground_body = StaticBody3D.new()
	ground_body.name = "Ground"
	add_child(ground_body)
	var low := -(ChaseLane.FALL + ChaseLane.BANK)
	var plane := WorldBoundaryShape3D.new()
	plane.plane = Plane(Vector3.UP, low)
	_ground_shape(plane, Transform3D.IDENTITY)
	var west := WORLD.position.x - GROUND_BEYOND
	var north := WORLD.position.y - GROUND_BEYOND
	var south := WORLD.end.y + GROUND_BEYOND
	var rows := int(ceil((south - north) / GROUND_TILE))
	var deep := (south - north) / rows
	# The flat ground, to FALL_FROM: tiles with their tops at 0, all one shape.
	var cols := int(ceil((ChaseLane.FALL_FROM - west) / GROUND_TILE))
	var wide := (ChaseLane.FALL_FROM - west) / cols
	var tile := BoxShape3D.new()
	tile.size = Vector3(wide, GROUND_DEPTH, deep)
	for i in cols:
		for j in rows:
			_ground_shape(tile, Transform3D(Basis(), Vector3(west + (i + 0.5) * wide, -GROUND_DEPTH * 0.5,
				north + (j + 0.5) * deep)))
	# Each piece of the slope, down to the bank's foot: a row of tiles as deep as the flat ground's, one shape a piece.
	var steps := ChaseLane.ground_steps()
	for i in range(1, steps.size()):
		var a := steps[i - 1]
		var b := steps[i]
		var ha := ChaseLane.height(Vector2(a, 0.0))
		var hb := ChaseLane.height(Vector2(b, 0.0))
		var mid := Vector3((a + b) * 0.5, (ha + hb - GROUND_DEPTH) * 0.5, 0.0)
		var points := PackedVector3Array()
		for z: float in [-deep * 0.5, deep * 0.5]:
			for p: Vector3 in [Vector3(a, ha, z), Vector3(b, hb, z), Vector3(b, hb - GROUND_DEPTH, z),
					Vector3(a, ha - GROUND_DEPTH, z)]:
				points.append(p - mid)
		var piece := ConvexPolygonShape3D.new()
		piece.points = points
		for j in rows:
			_ground_shape(piece, Transform3D(Basis(), mid + Vector3(0.0, 0.0, north + (j + 0.5) * deep)))


func _ground_shape(shape: Shape3D, xform: Transform3D) -> void:
	var col := CollisionShape3D.new()
	col.shape = shape
	col.transform = xform
	ground_body.add_child(col)


## GRASS at `p`, at most 2% lighter or darker in broad, soft patches.
func _grass_at(p: Vector2) -> Color:
	var drift := (sin(p.x * 0.11 + 1.3) * sin(p.y * 0.09 + 0.4) + sin((p.x + p.y) * 0.05)) * 0.5
	return GRASS.lightened(drift * 0.02) if drift > 0.0 else GRASS.darkened(-drift * 0.02)


func _build_path_and_stream() -> void:
	var off_stream := func(p: Vector2) -> bool: return _stream_dist(p) < 1.45
	for line: PackedVector2Array in [_path, _fork]:
		var lift := 0.0005 if line == _fork else 0.0
		_add_mesh(_ribbon(line, 0.88, 0.1, 0.004 + lift, PATH_EDGE, off_stream))
		_add_mesh(_ribbon(line, 0.74, 0.1, 0.006 + lift, PATH, off_stream))
	_add_mesh(_ribbon(_stream, 1.38, 0.12, 0.004, BANK))
	_add_mesh(_ribbon(_stream, 0.98, 0.1, 0.006, WATER))
	_add_mesh(_ribbon(_stream, 0.5, 0.12, 0.008, WATER_DEEP))


## A flat strip along `line` at height `y`, about `half_width` either side, with
## wobbly edges. Quads whose middle makes `skip` return true are left out. With a
## `taper`, it narrows to a point over that many metres at each end.
func _ribbon(line: PackedVector2Array, half_width: float, wobble: float, y: float, color: Color,
		skip := Callable(), taper := 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lefts: Array[Vector3] = []
	var rights: Array[Vector3] = []
	var phase := _rng.randf() * TAU
	var length := 0.0
	for i in range(1, line.size()):
		length += line[i].distance_to(line[i - 1])
	var s := 0.0
	for i in line.size():
		if i > 0:
			s += line[i].distance_to(line[i - 1])
		var dir := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-dir.y, dir.x)
		var wl := half_width + wobble * (sin(s * 0.8 + phase) * 0.6 + sin(s * 2.3 + phase * 1.7) * 0.4)
		var wr := half_width + wobble * (sin(s * 0.7 + phase * 2.3) * 0.6 + sin(s * 1.9 + phase * 0.6) * 0.4)
		if taper > 0.0:
			var narrow := smoothstep(0.0, 1.0, minf(s, length - s) / taper)
			wl *= narrow
			wr *= narrow
		lefts.append(_v3(line[i] + side * wl, y))
		rights.append(_v3(line[i] - side * wr, y))
	for i in line.size() - 1:
		if skip.is_valid() and skip.call((line[i] + line[i + 1]) * 0.5):
			continue
		var c := _vary(color, 0.02)
		var below := (lefts[i] + rights[i]) * 0.5 - Vector3.UP
		LowPoly.add_tri(st, lefts[i], rights[i], rights[i + 1], below, c)
		LowPoly.add_tri(st, lefts[i], rights[i + 1], lefts[i + 1], below, c)
	return LowPoly.commit(st)


## A plank footbridge at `at` (x, z), its deck running along `dir`: where the path crosses the stream, and since
## 27 Nov 2026 a second where the cake's chase crosses it (_build_water), with its own random numbers (`rng`; the
## first draws from the forest's, as it always did).
func _build_bridge(at: Vector2, dir: Vector2, rng: RandomNumberGenerator = null) -> void:
	var r := rng if rng else _rng
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 9:
		var plank := Transform3D(Basis(Vector3.UP, r.randf_range(-0.03, 0.03)), Vector3(0, 0.014, -1.6 + k * 0.4))
		LowPoly.add_box(st, plank, Vector3(1.3, 0.028, 0.36), _vary(PLANK, 0.06, rng))
	for x: float in [-0.66, 0.66]:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(x, 0.03, 0)), Vector3(0.09, 0.05, 3.7), PLANK.darkened(0.2))
		for z: float in [-1.6, 0.0, 1.6]:
			LowPoly.add_box(st, Transform3D(Basis(), Vector3(x, 0.24, z)), Vector3(0.08, 0.44, 0.08), PLANK.darkened(0.12))
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(x, 0.42, 0)), Vector3(0.06, 0.06, 3.5), PLANK)
	var xform := Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.y)), _v3(at))
	_add_mesh(LowPoly.commit(st), xform)
	for x: float in [-0.7, 0.7]:
		var rail := BoxShape3D.new()
		rail.size = Vector3(0.12, 2.0, 3.8)
		_collider(rail, xform * Transform3D(Basis(), Vector3(x, 1.0, 0)))


## Invisible walls round the play area and along both banks of the stream.
## The edge of the world he can reach (REACH): a thick hedge of bushes all the way
## round, solid, with boulders where the stream runs through it, so he sees where it
## ends; and a fence just outside it, so nothing gets through a gap. Since 30 Nov 2026 there's one gap, at the end of
## the chase's run (chase_lane.gd): for its farm gate till 14 Dec 2026, since then its lip, where the bank drops to the
## verge. The stream had no wall of its own, and he waded across it, till 27 Nov 2026: since then it's solid
## (_build_water), crossed by its footbridges. Since 14 Dec 2026, where the ground falls (chase_lane.gd FALL_FROM),
## the fence goes down past the slope, so nothing gets under it there; over the flat ground it's as it was.
func _build_edge() -> void:
	var r := REACH
	var corners := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in corners.size():
		var p: Vector2 = corners[i]
		var q: Vector2 = corners[(i + 1) % corners.size()]
		var along := (q - p).normalized()
		var inward := Vector2(-along.y, along.x)
		var length := p.distance_to(q)
		# Since 30 Nov 2026 a gap in the hedge where the chase's run meets it (chase_lane.gd): from s0 to s1 along this
		# side, if its end is on it. Since 14 Dec 2026 its lip, between its gully's walls.
		var gap := false
		var s0 := 0.0
		var s1 := 0.0
		if lane:
			var posts: Array = lane.lip_ends()
			var mid: Vector2 = (posts[0] + posts[1]) * 0.5
			if absf((mid - p).dot(inward)) < 1.0:
				gap = true
				s0 = minf((posts[0] - p).dot(along), (posts[1] - p).dot(along))
				s1 = maxf((posts[0] - p).dot(along), (posts[1] - p).dot(along))
		var count := int(length / EDGE_SPACING)
		for k in count:
			var s := (k + 0.5) * EDGE_SPACING
			var at := p + along * s + inward * (0.6 + _rng.randf_range(-0.2, 0.2))
			if _stream_dist(at) < 1.6:
				_add_rock(at, _rng.randf_range(0.8, 1.0))
			elif gap and s > s0 - GATE_GAP_CLEAR and s < s1 + GATE_GAP_CLEAR:
				# In the lip's gap: worked out all the same (its size, its turn, its kind), so nothing after it moves,
				# but left out.
				_rng.randf_range(0.95, 1.35)
				_rng.randf()
				_rng.randi()
				_remember(at)
			else:
				_add_bush(at, _rng.randf_range(0.95, 1.35))
		# The wall behind the bushes, in two pieces either side of the gap, each reaching a little past the gully's walls.
		var spans := [Vector2(-0.2, length + 0.2)]
		if gap:
			spans = [Vector2(-0.2, s0 + 0.1), Vector2(s1 - 0.1, length + 0.2)]
		# Since 14 Dec 2026 a side the ground falls along is cut where it starts to: over the flat as before, and past
		# it from under the slope's foot to as high as over the flat.
		var cut := INF
		if absf(along.x) > 0.5:
			cut = (ChaseLane.FALL_FROM - p.x) * along.x
		for span: Vector2 in spans:
			var pieces := [span]
			if cut > span.x and cut < span.y:
				pieces = [Vector2(span.x, cut), Vector2(cut, span.y)]
			for piece: Vector2 in pieces:
				var box := BoxShape3D.new()
				var mid := p + along * (piece.x + piece.y) * 0.5 - inward * 0.2
				if mid.x <= ChaseLane.FALL_FROM or absf(along.x) < 0.5:
					box.size = Vector3(piece.y - piece.x, 3.0, 0.4)
					_collider(box, Transform3D(Basis(Vector3.UP, -(q - p).angle()), _v3(mid, 1.5)))
				else:
					var low := minf(ChaseLane.height(p + along * piece.x), ChaseLane.height(p + along * piece.y)) - 0.5
					box.size = Vector3(piece.y - piece.x, 3.0 - low, 0.4)
					_collider(box, Transform3D(Basis(Vector3.UP, -(q - p).angle()),
						Vector3(mid.x, (3.0 + low) * 0.5, mid.y)))


# --- The water (27 Nov 2026) ----------------------------------------------------

## The stream made solid, its second footbridge, and its flow (see WATER_LAYER). After everything else, with its
## own random numbers.
func _build_water() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 29
	stream_line = _stream_whole()
	stream_along.resize(stream_line.size())
	var s := 0.0
	for i in stream_line.size():
		if i > 0:
			s += stream_line[i].distance_to(stream_line[i - 1])
		stream_along[i] = s
	# The second footbridge: across the stream where it reaches EAST_BRIDGE_X, square to it.
	var east_bridge := _east_bridge(stream_line)
	bridges = [[_bridge, _bridge_dir], east_bridge]
	_build_bridge(east_bridge[0], east_bridge[1], rng)
	water = StaticBody3D.new()
	water.name = "Water"
	water.collision_layer = WATER_LAYER
	water.collision_mask = 0
	add_child(water)
	# Boxes along the water, two of its points to a box (one near a bridge), each leaving out any that would reach
	# onto a bridge's deck; and at each bridge, a box along each rail's outside, over the water, up to the rail.
	var i := 0
	while i < stream_line.size() - 1:
		var near := _near_bridge(stream_line[i], 3.5)
		var j := mini(i + (1 if near else 2), stream_line.size() - 1)
		var a := stream_line[i]
		var b := stream_line[j]
		var half := a.distance_to(b) * 0.5 + 0.06
		var xform := Transform2D((b - a).angle(), (a + b) * 0.5)
		if not _over_deck(xform, Vector2(half, WATER_SOLID)):
			_water_box(xform, Vector2(half, WATER_SOLID))
		i = j
	for bridge: Array in bridges:
		var middle: Vector2 = bridge[0]
		var deck: Vector2 = bridge[1]
		var across := Vector2(-deck.y, deck.x)
		for side: float in [-1.0, 1.0]:
			var out := BRIDGE_HALF.x + 0.6
			_water_box(Transform2D(deck.angle(), middle + across * side * out), Vector2(1.3, 0.6))
	_build_flow(rng)


## The second footbridge on the stream's middle `line`: [its middle where the stream reaches EAST_BRIDGE_X, the way
## its deck runs, square to the stream] (x, z).
func _east_bridge(line: PackedVector2Array) -> Array:
	var at := 0
	for i in line.size():
		if absf(line[i].x - EAST_BRIDGE_X) < absf(line[at].x - EAST_BRIDGE_X):
			at = i
	var along := (line[mini(at + 2, line.size() - 1)] - line[maxi(at - 2, 0)]).normalized()
	return [line[at], Vector2(-along.y, along.x)]


## The stream's middle, west to east: its first part up to where the part east of x = 50 takes over, then that.
func _stream_whole() -> PackedVector2Array:
	var cut: float = STREAM_EAST[1].x - 0.3
	var out := PackedVector2Array()
	for p in _stream:
		if p.x < cut:
			out.append(p)
	out.append_array(_stream_east)
	return out


## A box of the water: its footprint `half` either way of `xform` (x along its own x, y along its own y), from 1 m
## under the ground to WATER_TALL - 1 over it.
func _water_box(xform: Transform2D, half: Vector2) -> void:
	var box := BoxShape3D.new()
	box.size = Vector3(half.x * 2.0, WATER_TALL, half.y * 2.0)
	var col := CollisionShape3D.new()
	col.shape = box
	col.transform = Transform3D(Basis(Vector3.UP, -xform.get_rotation()), _v3(xform.origin, WATER_TALL * 0.5 - 1.0))
	water.add_child(col)


## True within `reach` of a footbridge's middle.
func _near_bridge(p: Vector2, reach: float) -> bool:
	for bridge: Array in bridges:
		if p.distance_to(bridge[0]) < reach:
			return true
	return false


## True if a footprint `half` either way of `xform` reaches onto a bridge's deck, between its rails.
func _over_deck(xform: Transform2D, half: Vector2) -> bool:
	for bridge: Array in bridges:
		var middle: Vector2 = bridge[0]
		var deck: Vector2 = bridge[1]
		var across := Vector2(-deck.y, deck.x)
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var p := xform * (corner * half) - middle
			var q := Vector2(p.dot(across), p.dot(deck))
			lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
			hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
		if lo.x < BRIDGE_HALF.x and hi.x > -BRIDGE_HALF.x and lo.y < BRIDGE_HALF.y and hi.y > -BRIDGE_HALF.y:
			return true
	return false


## The flow: the two layers of streaks (FLOW_TILES), each a ribbon along the stream with its own texture and an
## unshaded material that adds its colour over the water, and the clip that slides their textures along.
func _build_flow(rng: RandomNumberGenerator) -> void:
	flow = StreamFlow.instantiate() as Node3D
	add_child(flow)
	var looks: Array = FLOW_NIGHT if night else FLOW_DAY
	for k in 2:
		var layer := flow.get_node("FlowA" if k == 0 else "FlowB") as MeshInstance3D
		layer.mesh = _flow_ribbon(stream_line, FLOW_HALF[k], FLOW_Y[k], FLOW_TILES[k])
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_color = looks[k]
		mat.albedo_texture = _streaks(rng, 34 if k == 0 else 22, Vector2(26, 80) if k == 0 else Vector2(14, 44))
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		mat.texture_repeat = true
		layer.material_override = mat
	(flow.get_node("AnimationPlayer") as AnimationPlayer).play("flow")


## A flat strip along `line`, `half` either side of it, `y` up, its texture's u running along it, a tile every `tile`
## metres, and v across it.
func _flow_ribbon(line: PackedVector2Array, half: float, y: float, tile: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lefts: Array[Vector3] = []
	var rights: Array[Vector3] = []
	var us: Array[float] = []
	var s := 0.0
	for i in line.size():
		if i > 0:
			s += line[i].distance_to(line[i - 1])
		var dir := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-dir.y, dir.x)
		lefts.append(_v3(line[i] + side * half, y))
		rights.append(_v3(line[i] - side * half, y))
		us.append(s / tile)
	for i in line.size() - 1:
		for v: Array in [[lefts[i], us[i], 0.0], [rights[i], us[i], 1.0], [rights[i + 1], us[i + 1], 1.0],
				[lefts[i], us[i], 0.0], [rights[i + 1], us[i + 1], 1.0], [lefts[i + 1], us[i + 1], 0.0]]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(v[1], v[2]))
			st.add_vertex(v[0])
	return st.commit()


## A tile of ripple streaks: `count` soft dashes, white, `lengths` pixels long (from, to), lying along u on a
## 256 x 64 texture that repeats along u; faded out toward its edges across (v), so the strip's edges don't show.
func _streaks(rng: RandomNumberGenerator, count: int, lengths: Vector2) -> ImageTexture:
	var w := 256
	var h := 64
	var alpha := PackedFloat32Array()
	alpha.resize(w * h)
	for n in count:
		var c := Vector2(rng.randf() * w, rng.randf_range(10.0, h - 10.0))
		var half_len := rng.randf_range(lengths.x, lengths.y) * 0.5
		var thick := rng.randf_range(0.9, 2.0)
		var strength := rng.randf_range(0.35, 1.0)
		# A little bow across, as a ripple's line has.
		var bow := rng.randf_range(-2.5, 2.5)
		for x in range(int(c.x - half_len) - 1, int(c.x + half_len) + 2):
			var t := (x - c.x) / half_len
			if absf(t) > 1.0:
				continue
			var along := 1.0 - t * t
			var mid := c.y + bow * along
			for y in range(maxi(int(mid - thick * 3.0), 0), mini(int(mid + thick * 3.0) + 1, h)):
				var d := (y - mid) / thick
				var a := strength * along * exp(-d * d)
				var k := y * w + posmod(x, w)
				alpha[k] = maxf(alpha[k], a)
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		var edge := smoothstep(0.0, 12.0, float(y)) * smoothstep(0.0, 12.0, float(h - 1 - y))
		for x in w:
			img.set_pixel(x, y, Color(1, 1, 1, clampf(alpha[y * w + x] * edge, 0.0, 1.0)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Where `p` (x, z) is against the stream: how far along it from its west end (m), and how far off its middle (m),
## to the left of the way it flows (north) if positive. INF far off with nothing near.
func stream_project(p: Vector2) -> Vector2:
	var best := INF
	var out := Vector2(INF, INF)
	for i in stream_line.size() - 1:
		var a := stream_line[i]
		var ab := stream_line[i + 1] - a
		var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var d := p.distance_squared_to(a + ab * t)
		if d < best:
			best = d
			var side := -1.0 if ab.cross(p - a) > 0.0 else 1.0
			out = Vector2(stream_along[i] + ab.length() * t, sqrt(d) * side)
	return out


## How far `p` (x, z) is from the stream's middle (m).
func water_distance(p: Vector2) -> float:
	if stream_line.is_empty():
		return INF
	return absf(stream_project(p).y)


## The stream's middle `s` metres along it from its west end (x, z), and which way it flows there.
func stream_point(s: float) -> Vector2:
	var i := _along_index(s)
	var span := stream_along[i + 1] - stream_along[i]
	return stream_line[i].lerp(stream_line[i + 1], clampf((s - stream_along[i]) / span, 0.0, 1.0))


func stream_heading(s: float) -> Vector2:
	var i := _along_index(s)
	return (stream_line[i + 1] - stream_line[i]).normalized()


## The segment `s` metres along falls in (its first point's index).
func _along_index(s: float) -> int:
	var lo := 0
	var hi := stream_line.size() - 2
	while lo < hi:
		var m := (lo + hi + 1) / 2
		if stream_along[m] <= s:
			lo = m
		else:
			hi = m - 1
	return lo


# --- The home pine -----------------------------------------------------------

## The home pine at `at` (HOME in the level), with its collider, the trunk he climbs,
## and where he curls up in the hollow and lands when he leaps out.
func _build_home(at := HOME) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_tube(st, HOME_TRUNK_HEIGHTS.map(func(y: float) -> Vector3: return Vector3(0, y, 0)), HOME_TRUNK_RADII, 7,
		LowPoly.solid(PINE_TRUNK), 0.2, [1.7, 1.15, 1.6, 1.1, 1.65, 1.2, 1.5])
	var rest := _add_skirt(st)
	for i in HOME_TIERS.size():
		_add_pine_tier(st, HOME_TIERS[i][0], HOME_TIERS[i][1], HOME_TIERS[i][2], 0.4 + i * 1.3, PINE)
	_add_mesh(LowPoly.commit(st), Transform3D(Basis(), at), true)
	var trunk := CylinderShape3D.new()
	trunk.radius = 0.85
	trunk.height = 3.0
	_collider(trunk, Transform3D(Basis(), at + Vector3(0, 1.5, 0)))
	_remember(_v2(at))
	# He lies across the hollow facing -X, so his side and curled tail face the camera.
	rest_spot = Transform3D(Basis(Vector3.UP, PI / 2), at + rest)
	# Far enough out that his leap clears the lip of the hollow and the skirt below it.
	rest_exit = Transform3D(Basis(Vector3.UP, PI), at + Vector3(0, 0, 2.8))
	# He can climb the trunk up to the skirt's lowest points; from there he goes in.
	climbable.append({"base": at, "top": at + Vector3(0, SKIRT_HEM - SKIRT_RADIUS * 0.06, 0), "r0": 0.5,
		"r1": 0.4, "clear": trunk.radius, "rest_spot": rest_spot, "rest_exit": rest_exit})


## A point of the skirt's hem (`shoulder` false) or of its shoulder, `angle` degrees
## round from the front. Points hang a little lower and stand further out than notches,
## except that the notches either side of the front sit level with the front point, so
## the two faces that hold the hollow are flat.
func _skirt_point(angle: float, shoulder: bool) -> Vector3:
	var r := SKIRT_RADIUS * (SKIRT_TAPER if shoulder else 1.0)
	var y := SKIRT_SHOULDER if shoulder else SKIRT_HEM - SKIRT_RADIUS * 0.06
	if SKIRT_ANGLES.find(angle) % 2 == 1:
		r *= 0.84
		if not is_equal_approx(absf(angle_difference(deg_to_rad(angle), 0.0)), deg_to_rad(SKIRT_FRONT)):
			y += 0.05 if shoulder else SKIRT_RADIUS * 0.16
	var a := deg_to_rad(angle)
	return Vector3(sin(a) * r, y, cos(a) * r)


## The skirt: a pleated band from the hem up to the shoulder and a cone above it. The
## hollow straddles the fold at the front, as in the picture, cut through the two flat
## faces either side of it; inside are its walls, a back wall and a nest of leaves.
## Returns where the middle of the curled-up raccoon lies.
func _add_skirt(st: SurfaceTool) -> Vector3:
	var apex := Vector3(0, SKIRT_APEX, 0)
	var below := Vector3(0, SKIRT_HEM + SKIRT_RADIUS * 0.3, 0)
	var n := SKIRT_ANGLES.size()
	for k in n:
		var a: float = SKIRT_ANGLES[k]
		var b: float = SKIRT_ANGLES[(k + 1) % n]
		var h0 := _skirt_point(a, false)
		var h1 := _skirt_point(b, false)
		var s0 := _skirt_point(a, true)
		var s1 := _skirt_point(b, true)
		var axis := Vector3(0, (h0.y + s1.y) * 0.5, 0)
		# The two faces at the front are cut round the opening below.
		if k != 0 and k != n - 1:
			LowPoly.add_tri(st, h0, h1, s1, axis, PINE)
			LowPoly.add_tri(st, h0, s1, s0, axis, PINE)
		LowPoly.add_tri(st, s0, s1, apex, Vector3(0, s0.y, 0), PINE)
		LowPoly.add_tri(st, h0, h1, below, apex, PINE.darkened(0.4))

	# Each front face, from the fold out to its notch, with half the opening cut out of
	# it: laid out flat (across, up), split into triangles, and lifted back onto the face.
	var fold_low := _skirt_point(0.0, false)
	var fold_high := _skirt_point(0.0, true)
	var rim: Array[Vector3] = []
	rim.resize(OPENING.size())
	var out := Vector3.ZERO
	for side: float in [1.0, -1.0]:
		var notch_low := _skirt_point(SKIRT_FRONT if side > 0.0 else 360.0 - SKIRT_FRONT, false)
		var notch_high := _skirt_point(SKIRT_FRONT if side > 0.0 else 360.0 - SKIRT_FRONT, true)
		var normal := (notch_low - fold_low).cross(fold_high - fold_low).normalized()
		if normal.z < 0.0:
			normal = -normal
		out += normal
		var lift := func(p: Vector2) -> Vector3:
			return Vector3(p.x, p.y, fold_low.z - (normal.x * p.x + normal.y * (p.y - fold_low.y)) / normal.z)
		# The face's outline, then round the half of the opening on this side of the fold.
		var flat := PackedVector2Array([Vector2(0, fold_low.y), Vector2(notch_low.x, notch_low.y),
			Vector2(notch_high.x, notch_high.y), Vector2(0, fold_high.y)])
		for i: int in ([0, 1, 2, 3] if side > 0.0 else [0, 5, 4, 3]):
			flat.append(OPENING[i])
		var tris := Geometry2D.triangulate_polygon(flat)
		for t in range(0, tris.size(), 3):
			var a: Vector3 = lift.call(flat[tris[t]])
			var b: Vector3 = lift.call(flat[tris[t + 1]])
			var c: Vector3 = lift.call(flat[tris[t + 2]])
			LowPoly.add_tri(st, a, b, c, Vector3(0, (a.y + b.y + c.y) / 3.0, 0), PINE)
		for i in OPENING.size():
			if signf(OPENING[i].x) == side or (OPENING[i].x == 0.0 and side > 0.0):
				rim[i] = lift.call(OPENING[i])
	out = out.normalized()

	# The hollow: walls from the rim back into the tree, then a back wall.
	var top := rim[0]
	var bottom := rim[3]
	var center := (top + bottom) * 0.5
	var inner: Array[Vector3] = []
	for v in rim:
		inner.append(center + (v - center) * 0.72 - out * OPENING_DEPTH)
	var axis := center - out * OPENING_DEPTH * 0.5
	for k in 6:
		var a := rim[k]
		var b := rim[(k + 1) % 6]
		var c := inner[(k + 1) % 6]
		var d := inner[k]
		var mid := (a + b + c + d) * 0.25
		var normal := (b - a).cross(d - a).normalized()
		if normal.dot(axis - mid) < 0.0:
			normal = -normal
		var color := HOLLOW_WALL
		if normal.y > 0.35:
			color = HOLLOW_FLOOR
		elif normal.y < -0.35:
			color = HOLLOW_DARK
		LowPoly.add_tri(st, a, b, c, mid - normal, color)
		LowPoly.add_tri(st, a, c, d, mid - normal, color)
	var back := center - out * OPENING_DEPTH
	for k in 6:
		LowPoly.add_tri(st, inner[k], inner[(k + 1) % 6], back, back - out, HOLLOW_DARK)

	# The nest: leafy lumps across the floor, spilling out over the lip.
	var nest_rng := RandomNumberGenerator.new()
	nest_rng.seed = 5
	var nest := center - out * OPENING_DEPTH * 0.42 + Vector3(0, -(top.y - bottom.y) * 0.3, 0)
	for lump: Array in NEST_LUMPS:
		var at: Vector2 = lump[0]
		var r: float = lump[1]
		LowPoly.add_icosphere(st, nest + Vector3(at.x, at.y, 0), Vector3(r, r * 0.5, r * 0.85), 1, 0.3,
			nest_rng.randi(), func(_n: Vector3) -> Color: return NEST[nest_rng.randi() % 4])
	return nest + Vector3(0, 0.1, 0)


# --- Trees -------------------------------------------------------------------

## A pine hem: `panels` points hanging a little lower than the notches between them,
## which gives the reference's pleated skirts. Point 0 faces +Z (before `twist`).
func _hem_ring(hem: float, radius: float, panels: int, twist: float) -> Array[Vector3]:
	var ring: Array[Vector3] = []
	for k in panels * 2:
		var a := twist + TAU * k / (panels * 2)
		var point := k % 2 == 0
		var r := radius if point else radius * 0.84
		var y := hem - radius * 0.06 if point else hem + radius * 0.1
		ring.append(Vector3(sin(a) * r, y, cos(a) * r))
	return ring


## One face of a pine skirt, plus its underside so the skirt is solid from below.
func _tier_face(st: SurfaceTool, a: Vector3, b: Vector3, top: Vector3, hem: float, radius: float,
		color: Color) -> void:
	LowPoly.add_tri(st, a, b, top, Vector3(0, (a.y + b.y + top.y) / 3.0, 0), color)
	LowPoly.add_tri(st, a, b, Vector3(0, hem + radius * 0.3, 0), top, color.darkened(0.4))


func _add_pine_tier(st: SurfaceTool, hem: float, apex: float, radius: float, twist: float, color: Color) -> void:
	var ring := _hem_ring(hem, radius, 7, twist)
	var top := Vector3(0, apex, 0)
	for k in ring.size():
		_tier_face(st, ring[k], ring[(k + 1) % ring.size()], top, hem, radius, color)


## `trunk` gets the climbable part of the trunk, as described for `climbable`.
func _pine_mesh(h: float, tiers: int, seed: int, trunk := {}) -> ArrayMesh:
	# Up to the points of the lowest skirt.
	trunk.merge({"top": Vector3(0, h * 0.3 - h * 0.155 * 0.06, 0), "r0": h * 0.038, "r1": h * 0.031})
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_tube(st, [Vector3.ZERO, Vector3(0, h * 0.05, 0), Vector3(0, h * 0.62, 0)],
		[h * 0.046, h * 0.038, h * 0.022], 6, LowPoly.solid(PINE_TRUNK), rng.randf() * TAU,
		[1.6, 1.1, 1.5, 1.05, 1.55, 1.15])
	var color := _vary(PINE, 0.04, rng)
	for i in tiers:
		var t := float(i) / (tiers - 1)
		var hem := h * lerpf(0.3, 0.8, t)
		var apex := h if i == tiers - 1 else hem + h * 0.25
		_add_pine_tier(st, hem, apex, h * lerpf(0.155, 0.06, pow(t, 1.3)), rng.randf() * TAU, color)
	return LowPoly.commit(st)


## A broadleaf tree: a trunk that forks into limbs, under a crown of faceted clumps.
## `trunk` gets the climbable part of the trunk, up to the fork.
func _broadleaf_mesh(h: float, color: Color, seed: int, trunk := {}) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lean := Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * h * 0.02
	var fork := Vector3(0, h * rng.randf_range(0.36, 0.44), 0) + lean
	var r := h * 0.03
	trunk.merge({"top": fork, "r0": r * 1.15, "r1": r * 0.85})
	LowPoly.add_tube(st, [Vector3.ZERO, Vector3(0, h * 0.04, 0), fork * 0.6, fork], [r * 1.5, r * 1.15, r, r * 0.85],
		6, LowPoly.solid(BARK), rng.randf() * TAU, [1.8, 1.0, 1.6, 1.05, 1.7, 1.0])

	# One clump on top, a ring round the middle, a ring below, maybe one low on a limb.
	var clumps: Array = [[Vector3(0, h * 0.85, 0) + lean * 2.0, h * rng.randf_range(0.15, 0.17)]]
	for ring: Array in [[rng.randi_range(3, 4), 0.12, 0.16, 0.72, 0.78, 0.14, 0.16],
			[rng.randi_range(4, 5), 0.18, 0.23, 0.58, 0.64, 0.13, 0.15]]:
		var spin := rng.randf() * TAU
		for k in ring[0]:
			var a: float = spin + TAU * k / ring[0] + rng.randf_range(-0.3, 0.3)
			var d := h * rng.randf_range(ring[1], ring[2])
			var y := h * rng.randf_range(ring[3], ring[4])
			clumps.append([Vector3(cos(a) * d, y, sin(a) * d) + lean * 1.8, h * rng.randf_range(ring[5], ring[6])])
	if rng.randf() < 0.6:
		var a := rng.randf() * TAU
		clumps.append([Vector3(cos(a) * h * 0.27, h * 0.47, sin(a) * h * 0.27), h * rng.randf_range(0.085, 0.1)])
	for clump: Array in clumps:
		var target: Vector3 = clump[0]
		LowPoly.add_tube(st, [fork, fork.lerp(target, 0.5) + Vector3(0, h * 0.02, 0), target],
			[r * 0.6, r * 0.42, r * 0.25], 5, LowPoly.solid(BARK))
	for clump: Array in clumps:
		var c := _vary(color, 0.05, rng)
		var size: float = clump[1]
		LowPoly.add_icosphere(st, clump[0], Vector3(size, size * 0.88, size), 1, 0.14, rng.randi(),
			func(_n: Vector3) -> Color: return c)
	return LowPoly.commit(st)


## A birch: a white trunk with black dashes, thin limbs and small pale clumps.
## `trunk` gets the climbable part of the trunk, up to the lowest limb.
func _birch_mesh(h: float, seed: int, trunk := {}) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lean := Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized() * h * 0.03
	var top := Vector3(0, h * 0.9, 0) + lean
	var r0 := h * 0.019
	var limb := h * 0.45 / top.y
	trunk.merge({"top": Vector3(0, h * 0.45, 0) + lean * limb * limb, "r0": r0, "r1": lerpf(r0, r0 * 0.45, limb)})
	var sides := 6
	# Bark rings, with a thin band between some of them for the dashes.
	var centers: Array = []
	var radii: Array = []
	var marks := {}
	var y := 0.0
	while y < top.y:
		var u := y / top.y
		centers.append(Vector3(0, y, 0) + lean * u * u)
		radii.append(lerpf(r0, r0 * 0.45, u))
		if y > 0.2 and rng.randf() < 0.55:
			marks[centers.size() - 1] = [rng.randi() % sides, rng.randi_range(1, 3)]
			y += h * 0.006
		else:
			y += h * rng.randf_range(0.035, 0.06)
	centers.append(top)
	radii.append(r0 * 0.4)
	var bark := func(segment: int, side: int, _n: Vector3) -> Color:
		if marks.has(segment):
			var m: Array = marks[segment]
			if (side - int(m[0]) + sides) % sides < int(m[1]):
				return BIRCH_MARK
		return BIRCH_BARK
	LowPoly.add_tube(st, centers, radii, sides, bark, 0.0, [1.25, 1.1, 1.2, 1.1, 1.3, 1.1])

	var leaf := func(_n: Vector3) -> Color: return _vary(BIRCH_LEAF, 0.04, rng)
	var limbs := rng.randi_range(3, 4)
	var spin := rng.randf() * TAU
	for k in limbs:
		var a := spin + k * 2.4
		var base_y := h * lerpf(0.45, 0.78, float(k) / maxf(limbs - 1, 1))
		var base := Vector3(0, base_y, 0) + lean * pow(base_y / top.y, 2.0)
		var tip := base + Vector3(cos(a) * h * rng.randf_range(0.12, 0.18), h * rng.randf_range(0.12, 0.18),
			sin(a) * h * rng.randf_range(0.12, 0.18))
		LowPoly.add_tube(st, [base, base.lerp(tip, 0.5), tip], [r0 * 0.5, r0 * 0.35, r0 * 0.22], 5,
			LowPoly.solid(BIRCH_BARK))
		for m in rng.randi_range(1, 2):
			var off := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.5, 0.8), rng.randf_range(-1, 1)) * h * 0.04
			var size := h * rng.randf_range(0.06, 0.08)
			LowPoly.add_icosphere(st, tip + off, Vector3(size, size * 0.9, size), 1, 0.15, rng.randi(), leaf)
	for m in rng.randi_range(3, 4):
		var off := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 0.6), rng.randf_range(-1, 1)) * h * 0.06
		var size := h * rng.randf_range(0.065, 0.085)
		LowPoly.add_icosphere(st, top + off + Vector3(0, h * 0.02, 0), Vector3(size, size * 0.9, size), 1, 0.15,
			rng.randi(), leaf)
	return LowPoly.commit(st)


## Trees are [mesh, trunk radius, climbable trunk]; everything else is [mesh, 0.0].
func _make_variants() -> void:
	var pines: Array = []
	for i in 5:
		var h: float = [5.0, 5.6, 6.2, 6.8, 4.6][i]
		var trunk := {}
		pines.append([_pine_mesh(h, [5, 5, 6, 6, 4][i], 100 + i, trunk), h * 0.046, trunk])
	_variants["pine"] = pines
	for kind: String in CANOPIES:
		var list: Array = []
		for i in 2:
			var h := 4.4 + i * 0.7
			var trunk := {}
			list.append([_broadleaf_mesh(h, CANOPIES[kind], kind.hash() + i, trunk), h * 0.034, trunk])
		_variants[kind] = list
	var birches: Array = []
	for i in 3:
		var h := 5.0 + i * 0.6
		var trunk := {}
		birches.append([_birch_mesh(h, 300 + i, trunk), h * 0.022, trunk])
	_variants["birch"] = birches
	_variants["bush"] = [[_bush_mesh(400), 0.0], [_bush_mesh(401), 0.0], [_bush_mesh(402), 0.0]]
	var rocks: Array = []
	for i in 5:
		rocks.append([_rock_mesh(500 + i), 0.0])
	_variants["rock"] = rocks
	_variants["mushroom"] = [[_mushroom_mesh(600), 0.0], [_mushroom_mesh(601), 0.0]]
	_variants["tuft"] = [[_tuft_mesh(700), 0.0], [_tuft_mesh(701), 0.0], [_tuft_mesh(702), 0.0]]
	_variants["reed"] = [[_reed_mesh(800), 0.0], [_reed_mesh(801), 0.0]]
	var leaves: Array = []
	for color: Color in LEAVES:
		leaves.append([_leaf_mesh(color), 0.0])
	_variants["leaf"] = leaves
	_variants["stump"] = [[_stump_mesh(900), 0.0]]


func _plant_trees() -> void:
	for tree: Array in HERO_TREES:
		_add_tree(tree[0], tree[1], 1.0, tree[2])
	for i in 7000:
		var p := Vector2(_rng.randf_range(WORLD.position.x, WORLD.end.x), _rng.randf_range(WORLD.position.y, WORLD.end.y))
		if _is_open(p) or _too_close(p, 2.9 if BOUNDS.has_point(p) else 2.6):
			continue
		# On the trail or in the camp: worked out all the same, so every tree after it
		# grows where it did, but not there.
		_add_tree(_random_kind(), p, 1.0, 0.0, not _east_open(p))


func _random_kind() -> String:
	var r := _rng.randf()
	if r < 0.42:
		return "pine"
	if r < 0.56:
		return "green"
	if r < 0.66:
		return "olive"
	if r < 0.75:
		return "yellow"
	if r < 0.81:
		return "gold"
	return "birch"


## A tree of `kind` at `p`, `scale` times its size give or take a little, or exactly
## `height` metres tall if that's given. Not `shown`, it's left out but still counted
## for spacing, so the trees round it come out the same.
func _add_tree(kind: String, p: Vector2, scale := 1.0, height := 0.0, shown := true) -> void:
	var list: Array = _variants[kind]
	var pick := _rng.randi() % list.size()
	var s := scale * _rng.randf_range(0.88, 1.12)
	if height > 0.0:
		s = height / (list[pick][0] as Mesh).get_aabb().end.y
	var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * s), _v3(p))
	_remember(p)
	var trunk: float = list[pick][1] * s
	_trees.append([p, kind, trunk])
	if not shown:
		return
	_place("%s%d" % [kind, pick], list[pick][0], xform, true)
	if _in_play(p, 1.0):
		var shape := CylinderShape3D.new()
		shape.radius = trunk + 0.08
		shape.height = 2.0
		_collider(shape, Transform3D(Basis(), _v3(p, 1.0)))
		var climb: Dictionary = list[pick][2]
		climbable.append({"base": xform.origin, "top": xform * climb.top, "r0": climb.r0 * s,
			"r1": climb.r1 * s, "clear": shape.radius})


## Spots where no tree may grow: the clearing, the paths, the stream, the cabin's yard,
## and everything south of the clearing, where trees would stand in front of the camera.
func _is_open(p: Vector2) -> bool:
	if p.y > 10.5:
		return true
	if p.y > -1.8 + sin(p.x * 0.5) * 0.8 and absf(p.x) < 11.5 + sin(p.y * 0.45) * 1.5:
		return true
	if p.distance_to(_v2(HOME)) < 3.6 or p.distance_to(_v2(BENCH)) < 2.6 or p.distance_to(_v2(bin_spot)) < 1.8:
		return true
	if _path_dist(p) < 1.5 or _stream_dist(p) < 2.1:
		return true
	return Rect2(CABIN.x - 4.6, CABIN.z - 3.0, 9.2, 8.5).has_point(p)


## The camp's clearing and the open ground along the trail to it, where no tree grows.
func _east_open(p: Vector2) -> bool:
	if p.distance_to(CAMP) < CAMP_RADIUS:
		return true
	return p.x > 9.0 and p.x < CAMP.x and p.y > TRAIL_EDGE + sin(p.x * 0.45) * 0.7


## True where the raccoon can walk (to within `margin`): where trees and big rocks get
## colliders.
func _in_play(p: Vector2, margin := 0.0) -> bool:
	return REACH.grow(margin).has_point(p)


## The stream and the path on east from x = 50, a hair under the old ends where they
## overlap, and in the masks, so the forest out there keeps off them.
func _extend_east() -> void:
	var off_stream := func(p: Vector2) -> bool: return _stream_dist(p) < 1.45
	var stream := _from_x(_spline(STREAM_EAST, 0.35), STREAM_EAST[1].x - 0.3)
	_stream_east = stream
	var fork := _from_x(_spline(FORK_EAST, 0.35), FORK_EAST[1].x - 0.3)
	_rasterize(stream, _near_stream)
	_rasterize(fork, _near_path)
	_add_mesh(_ribbon(fork, 0.88, 0.1, 0.0042, PATH_EDGE, off_stream))
	_add_mesh(_ribbon(fork, 0.74, 0.1, 0.0062, PATH, off_stream))
	_add_mesh(_ribbon(stream, 1.38, 0.12, 0.0037, BANK))
	_add_mesh(_ribbon(stream, 0.98, 0.1, 0.0057, WATER))
	_add_mesh(_ribbon(stream, 0.5, 0.12, 0.0077, WATER_DEEP))


## The part of `line` from where it first reaches x.
func _from_x(line: PackedVector2Array, x: float) -> PackedVector2Array:
	for i in line.size():
		if line[i].x >= x:
			return line.slice(i)
	return PackedVector2Array()


## The forest east of WORLD, out to EAST_END, as thick as the rest and by the same
## rules, round the camp.
func _plant_east() -> void:
	var area := Rect2(WORLD.end.x, WORLD.position.y, EAST_END - WORLD.end.x, WORLD.size.y)
	for i in int(7000.0 * area.get_area() / WORLD.get_area()):
		var p := Vector2(_rng.randf_range(area.position.x, area.end.x), _rng.randf_range(area.position.y, area.end.y))
		if _is_open(p) or _east_open(p) or _too_close(p, 2.6):
			continue
		# Since 30 Nov 2026, in the chase's lane: worked out all the same, so every tree after it grows where it did,
		# but not there.
		_add_tree(_random_kind(), p, 1.0, 0.0, not lane.no_tree(p))


# --- Small things ------------------------------------------------------------

func _bush_mesh(seed: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := rng.randi_range(3, 5)
	for k in count:
		var a := TAU * k / count + rng.randf_range(-0.4, 0.4)
		var d := 0.0 if k == 0 else rng.randf_range(0.35, 0.6)
		var r := rng.randf_range(0.42, 0.58) if k == 0 else rng.randf_range(0.32, 0.46)
		var c := _vary(BUSH, 0.04, rng)
		LowPoly.add_icosphere(st, Vector3(cos(a) * d, r * 0.72, sin(a) * d), Vector3(r, r * 0.85, r), 1, 0.16,
			rng.randi(), func(_n: Vector3) -> Color: return c)
	return LowPoly.commit(st)


## A rock about 1 m across; instances scale it down.
func _rock_mesh(seed: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_icosphere(st, Vector3(0, 0.09, 0), Vector3(1.0, 0.62, 0.82) * 0.5, 0, 0.22, seed,
		func(n: Vector3) -> Color: return _vary(ROCK, 0.05, rng).lightened(maxf(n.y, 0.0) * 0.08), -0.3)
	return LowPoly.commit(st)


func _mushroom_mesh(seed: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_tube(st, [Vector3.ZERO, Vector3(0, 0.075, 0)], [0.018, 0.015], 6, LowPoly.solid(STEM))
	var rim: Array[Vector3] = []
	var crown: Array[Vector3] = []
	for k in 8:
		var a := TAU * k / 8.0
		rim.append(Vector3(sin(a) * 0.06, 0.062, cos(a) * 0.06))
		crown.append(Vector3(sin(a) * 0.036, 0.098, cos(a) * 0.036))
	var tip := Vector3(0, 0.112, 0)
	var under := Vector3(0, 0.076, 0)
	var cap := _vary(CAP, 0.06, rng)
	for k in 8:
		var a := rim[k]
		var b := rim[(k + 1) % 8]
		var c := crown[(k + 1) % 8]
		var d := crown[k]
		LowPoly.add_tri(st, a, b, c, under, cap)
		LowPoly.add_tri(st, a, c, d, under, cap)
		LowPoly.add_tri(st, d, c, tip, under, cap.lightened(0.05))
		LowPoly.add_tri(st, a, b, under, tip, STEM.darkened(0.15))
	return LowPoly.commit(st)


## A tuft of grass blades; `tall` stretches them into reeds.
func _tuft_mesh(seed: int, tall := 1.0) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_blades(st, rng, tall)
	return LowPoly.commit(st)


func _add_blades(st: SurfaceTool, rng: RandomNumberGenerator, tall: float) -> void:
	var blades := rng.randi_range(5, 7)
	for k in blades:
		var a := TAU * k / blades + rng.randf_range(-0.5, 0.5)
		var out := Vector3(cos(a), 0, sin(a))
		var height := rng.randf_range(0.13, 0.25) * tall
		var base := out * rng.randf_range(0.0, 0.04)
		var tip := base + out * height * rng.randf_range(0.2, 0.55) + Vector3(0, height, 0)
		var side := Vector3(-out.z, 0, out.x) * 0.017 * sqrt(tall)
		var c := _vary(TUFT, 0.07, rng)
		var n := (side * 2.0).cross(tip - (base - side)).normalized()
		var mid := (base + tip) * 0.5
		LowPoly.add_tri(st, base - side, base + side, tip, mid - n, c)
		LowPoly.add_tri(st, base - side, base + side, tip, mid + n, c.darkened(0.1))


## Reeds for the stream banks: tall blades and a couple of cattails.
func _reed_mesh(seed: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_blades(st, rng, 2.4)
	for k in 2:
		var at := Vector3(rng.randf_range(-0.05, 0.05), 0, rng.randf_range(-0.05, 0.05))
		var height := rng.randf_range(0.42, 0.55)
		LowPoly.add_tube(st, [at, at + Vector3(0, height, 0)], [0.006, 0.005], 4, LowPoly.solid(TUFT))
		LowPoly.add_tube(st, [at + Vector3(0, height, 0), at + Vector3(0, height + 0.11, 0)], [0.018, 0.016], 6,
			LowPoly.solid(CATTAIL))
	return LowPoly.commit(st)


static func _leaf_mesh(color: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var outline: Array[Vector3] = [Vector3(0.075, 0, 0), Vector3(0.027, 0, 0.031), Vector3(-0.033, 0, 0.028),
		Vector3(-0.075, 0, 0), Vector3(-0.03, 0, -0.03), Vector3(0.03, 0, -0.031)]
	for k in 6:
		LowPoly.add_tri(st, Vector3.ZERO, outline[k], outline[(k + 1) % 6], Vector3.DOWN, color)
	return LowPoly.commit(st)


func _stump_mesh(seed: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_tube(st, [Vector3.ZERO, Vector3(0, 0.07, 0), Vector3(0, 0.32, 0)], [0.27, 0.23, 0.22], 8,
		func(_s: int, _i: int, n: Vector3) -> Color: return WOOD if n.y > 0.9 else BARK, float(seed % 7),
		[1.5, 1.05, 1.4, 1.0, 1.45, 1.1, 1.35, 1.0])
	# Growth rings on the cut.
	for k in 8:
		var a := TAU * k / 8.0
		var b := TAU * (k + 1) / 8.0
		LowPoly.add_tri(st, Vector3(0, 0.323, 0), Vector3(sin(a) * 0.12, 0.323, cos(a) * 0.12),
			Vector3(sin(b) * 0.12, 0.323, cos(b) * 0.12), Vector3(0, 0, 0), WOOD.darkened(0.12))
	return LowPoly.commit(st)


func _scatter() -> void:
	# Rocks, mostly small, plus the big ones in the corner of the clearing.
	for i in 150:
		var p := _random_spot()
		if _free_ground(p, 0.6):
			_add_rock(p, 0.12 + pow(_rng.randf(), 2.2) * 0.45)
	for rock: Array in [[Vector2(9.2, 7.4), 1.5], [Vector2(9.95, 8.25), 1.0], [Vector2(8.5, 8.4), 0.75],
			[Vector2(-2.6, -13.4), 0.7], [Vector2(-8.3, -15.2), 0.9], [Vector2(-7.4, -15.6), 0.55]]:
		_add_rock(rock[0], rock[1])

	# Stumps: one by the stream as in the reference, and the gnome's in the cabin's yard.
	for spot: Vector2 in [Vector2(-0.9, -11.0), Vector2(-8.6, 4.8), Vector2(11.4, 5.6)]:
		_add_stump(spot)
	var gnome_stump := Vector2(CABIN.x + 3.6, CABIN.z + 0.8)
	_add_stump(gnome_stump)
	gnome_spot = _v3(gnome_stump, 0.32)

	# Mushrooms round the roots of some trees.
	for i in 22:
		var tree: Array = _trees[_rng.randi() % _trees.size()]
		for k in _rng.randi_range(1, 3):
			var p: Vector2 = tree[0] + Vector2.from_angle(_rng.randf() * TAU) * (tree[2] + _rng.randf_range(0.3, 0.8))
			if _free_ground(p, 0.0):
				var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.8, 1.5)), _v3(p))
				_place_variant("mushroom", xform, false)

	# Grass tufts: half at the feet of trees and rocks, half anywhere.
	for i in 520:
		var p := _random_spot()
		if i % 2 == 0:
			var tree: Array = _trees[_rng.randi() % _trees.size()]
			p = tree[0] + Vector2.from_angle(_rng.randf() * TAU) * (tree[2] + _rng.randf_range(0.2, 1.0))
		if _free_ground(p, 0.0):
			var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.8, 1.3)), _v3(p))
			_place_variant("tuft", xform, false)

	# Fallen leaves, mostly under the broadleaf trees and birches.
	var leafy: Array = _trees.filter(func(t: Array) -> bool: return t[1] != "pine")
	for i in 1400:
		var p := _random_spot()
		if _rng.randf() < 0.7:
			var tree: Array = leafy[_rng.randi() % leafy.size()]
			p = tree[0] + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.3, 3.4)
		if _path_dist(p) > 0.9 and _stream_dist(p) > 1.5:
			var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), _v3(p, 0.01))
			_place_variant("leaf", xform, false)

	# Reeds along the banks of the stream.
	for i in 40:
		var at := _rng.randi_range(4, _stream.size() - 5)
		var q := _stream[at]
		if absf(q.x) > 24.0 or q.distance_to(_bridge) < 2.0:
			continue
		var dir := (_stream[at + 1] - _stream[at - 1]).normalized()
		var p := q + Vector2(-dir.y, dir.x) * (1.05 + _rng.randf() * 0.3) * (1.0 if _rng.randf() < 0.5 else -1.0)
		var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.8, 1.2)), _v3(p))
		_place_variant("reed", xform, false)


## Rocks, mushrooms, tufts and leaves east of where _scatter reaches, at the same
## thickness, out to EAST_END.
func _scatter_east() -> void:
	var area := Rect2(BOUNDS.end.x + 14, BOUNDS.position.y - 12, EAST_END - BOUNDS.end.x - 14, BOUNDS.size.y + 16)
	var share := area.get_area() / ((BOUNDS.size.x + 28) * (BOUNDS.size.y + 16))
	var spot := func() -> Vector2:
		return Vector2(_rng.randf_range(area.position.x, area.end.x), _rng.randf_range(area.position.y, area.end.y))
	var east: Array = _trees.filter(func(t: Array) -> bool: return area.has_point(t[0]))
	var leafy: Array = east.filter(func(t: Array) -> bool: return t[1] != "pine")
	for i in int(150 * share):
		var p: Vector2 = spot.call()
		if _free_ground(p, 0.6):
			_add_rock(p, 0.12 + pow(_rng.randf(), 2.2) * 0.45)
	for i in int(22 * share):
		var tree: Array = east[_rng.randi() % east.size()]
		for k in _rng.randi_range(1, 3):
			var p: Vector2 = tree[0] + Vector2.from_angle(_rng.randf() * TAU) * (tree[2] + _rng.randf_range(0.3, 0.8))
			if area.has_point(p) and _free_ground(p, 0.0):
				var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.8, 1.5)), _v3(p))
				_place_variant("mushroom", xform, false)
	for i in int(520 * share):
		var p: Vector2 = spot.call()
		if i % 2 == 0:
			var tree: Array = east[_rng.randi() % east.size()]
			p = tree[0] + Vector2.from_angle(_rng.randf() * TAU) * (tree[2] + _rng.randf_range(0.2, 1.0))
		if area.has_point(p) and _free_ground(p, 0.0):
			var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.8, 1.3)), _v3(p))
			_place_variant("tuft", xform, false)
	for i in int(1400 * share):
		var p: Vector2 = spot.call()
		if _rng.randf() < 0.7:
			var tree: Array = leafy[_rng.randi() % leafy.size()]
			p = tree[0] + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.3, 3.4)
		if area.has_point(p) and _path_dist(p) > 0.9 and _stream_dist(p) > 1.5:
			var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), _v3(p, 0.01))
			_place_variant("leaf", xform, false)


## The campers' trail: a narrow trodden path along the edge of the trees, from the
## clearing by the home pine to the camp.
func _build_trail() -> void:
	var trail := _spline(TRAIL_POINTS, 0.35)
	_add_mesh(_ribbon(trail, TRAIL_WIDTH.x, 0.12, 0.004, PATH_EDGE, Callable(), 2.5))
	_add_mesh(_ribbon(trail, TRAIL_WIDTH.y, 0.1, 0.006, PATH, Callable(), 2.5))


func _random_spot() -> Vector2:
	return Vector2(_rng.randf_range(BOUNDS.position.x - 14, BOUNDS.end.x + 14),
		_rng.randf_range(BOUNDS.position.y - 12, BOUNDS.end.y + 4))


## True where small things can lie: off the path and the stream, clear of trunks,
## out of the cabin and away from the bench.
func _free_ground(p: Vector2, margin: float) -> bool:
	if _path_dist(p) < 1.0 + margin or _stream_dist(p) < 1.45 + margin:
		return false
	if Rect2(CABIN.x - 2.9, CABIN.z - 2.3, 5.8, 4.8).has_point(p) or p.distance_to(_v2(BENCH)) < 1.0:
		return false
	if p.distance_to(_v2(HOME)) < 1.5:
		return false
	var c := _cell(p, SPACING_CELL)
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			for q: Vector2 in _spacing.get(c + Vector2i(dx, dy), []):
				if p.distance_to(q) < 0.45 + margin:
					return false
	return true


func _add_rock(p: Vector2, size: float) -> void:
	var s := Vector3(size, size * _rng.randf_range(0.75, 1.2), size * _rng.randf_range(0.8, 1.1))
	_place_variant("rock", Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(s), _v3(p)))
	if size > 0.45 and _in_play(p) and not _in_clearing(p):
		var shape := CylinderShape3D.new()
		shape.radius = size * 0.42
		shape.height = 1.0
		_collider(shape, Transform3D(Basis(), _v3(p, 0.5)))


func _add_stump(p: Vector2) -> void:
	_place_variant("stump", Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), _v3(p)))
	_remember(p)
	var shape := CylinderShape3D.new()
	shape.radius = 0.3
	shape.height = 0.64
	_collider(shape, Transform3D(Basis(), _v3(p, 0.0)))


func _add_bush(p: Vector2, scale: float) -> void:
	var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * scale), _v3(p))
	_place_variant("bush", xform, true, true)
	_remember(p)
	var shape := CylinderShape3D.new()
	shape.radius = 0.7 * scale
	shape.height = 1.2
	_collider(shape, Transform3D(Basis(), _v3(p, 0.6)))


# --- Bench and cabin -----------------------------------------------------------

func _build_bench() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, 0.44, -0.12 + k * 0.12)), Vector3(1.4, 0.035, 0.1),
			_vary(SLAT, 0.03))
	var lean := Basis(Vector3.RIGHT, -0.18)
	for y: float in [0.62, 0.77]:
		LowPoly.add_box(st, Transform3D(lean, Vector3(0, y, -0.2 - (y - 0.5) * 0.18)), Vector3(1.4, 0.1, 0.03),
			_vary(SLAT, 0.03))
	for x: float in [-0.58, 0.58]:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(x, 0.21, 0.14)), Vector3(0.05, 0.42, 0.05), IRON)
		LowPoly.add_box(st, Transform3D(lean, Vector3(x, 0.42, -0.2)), Vector3(0.05, 0.84, 0.05), IRON)
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(x, 0.41, -0.02)), Vector3(0.05, 0.04, 0.42), IRON)
	var xform := Transform3D(Basis(Vector3.UP, 0.12), BENCH)
	_add_mesh(LowPoly.commit(st), xform)
	var seat := BoxShape3D.new()
	seat.size = Vector3(1.5, 1.0, 0.55)
	_collider(seat, xform * Transform3D(Basis(), Vector3(0, 0.5, -0.03)))
	_remember(_v2(BENCH))
	# The bushes huddled behind the bench, as in the reference, came out on 9 Dec 2026 (the author: "removet the bushes
	# u cant hide in"): four, at these places from it and these sizes, solid. Each is still worked out (its turn and
	# which bush, as _add_bush and _place_variant draw them) and its place kept, so nothing after it in the forest
	# moves; only the bushes and their colliders are left out.
	for bush: Array in [[Vector2(-1.5, -1.0), 0.95], [Vector2(-0.2, -1.5), 1.1], [Vector2(1.4, -1.1), 1.0],
			[Vector2(-2.4, 0.1), 0.8]]:
		_rng.randf()
		_rng.randi()
		_remember(_v2(BENCH) + bush[0])


func _build_cabin() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := 5.0
	var d := 3.8
	var r := 0.12
	var wall := 2.16
	var ridge := 3.55
	# Front and back walls: logs along X that poke out past the corners.
	var y := r
	while y < wall:
		for z: float in [d * 0.5, -d * 0.5]:
			_log(st, Vector3(-w * 0.5 - 0.24, y, z), Vector3(w * 0.5 + 0.24, y, z), r)
		y += r * 2.0
	# Side walls sit half a log higher and carry on up into the gables.
	y = r * 2.0
	while y < ridge - 0.2:
		var half := d * 0.5 + 0.24
		if y > wall:
			half = d * 0.5 * (1.0 - (y - wall) / (ridge - wall))
		for x: float in [-w * 0.5, w * 0.5]:
			_log(st, Vector3(x, y, -half), Vector3(x, y, half), r)
		y += r * 2.0

	# Roof: stepped rows of shingles down each side of the ridge, with a few mossy patches.
	var eave := d * 0.5 + 0.5
	var drop := ridge + 0.1 - (wall - 0.1)
	var angle := atan2(drop, eave)
	var row_length := Vector2(eave, drop).length() / 4.0
	for side: float in [1.0, -1.0]:
		var tilt := Basis(Vector3.RIGHT, side * angle)
		for k in 4:
			var u := (k + 0.5) / 4.0
			var pos := Vector3(0, ridge + 0.1 - drop * u, side * eave * u) + tilt.y * 0.03 * (k % 2)
			LowPoly.add_box(st, Transform3D(tilt, pos), Vector3(w + 0.9, 0.08, row_length + 0.1), _vary(ROOF, 0.05))
		for k in 3:
			var u := _rng.randf_range(0.2, 0.85)
			var pos := Vector3(_rng.randf_range(-2.0, 2.0), ridge + 0.1 - drop * u, side * eave * u) + tilt.y * 0.075
			LowPoly.add_box(st, Transform3D(tilt, pos), Vector3(_rng.randf_range(0.4, 0.9), 0.02, 0.4), _vary(ROOF_MOSS, 0.08))
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, ridge + 0.14, 0)), Vector3(w + 0.95, 0.12, 0.26), ROOF.darkened(0.2))

	# Door, windows and a step at the front; another window on the east side.
	var front := d * 0.5 + r + 0.02
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(1.2, 0.98, front)), Vector3(1.0, 1.96, 0.05), DOOR.darkened(0.25))
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(1.2, 0.95, front + 0.02)), Vector3(0.86, 1.86, 0.05), DOOR)
	for x: float in [-1.7, -0.3]:
		_window(st, Transform3D(Basis(), Vector3(x, 1.3, front)))
	_window(st, Transform3D(Basis(Vector3.UP, PI / 2), Vector3(w * 0.5 + r + 0.02, 1.3, -0.3)))
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(1.2, 0.08, front + 0.3)), Vector3(1.4, 0.16, 0.55), PLANK)

	_add_mesh(LowPoly.commit(st), Transform3D(Basis(), CABIN), true)
	var box := BoxShape3D.new()
	box.size = Vector3(w + 0.6, 3.0, d + 0.6)
	_collider(box, Transform3D(Basis(), CABIN + Vector3(0, 1.5, 0)))


func _log(st: SurfaceTool, a: Vector3, b: Vector3, r: float) -> void:
	var color := _vary(LOG, 0.06)
	var mesh := LowPoly.loft([a, b], [Vector2(r, r), Vector2(r, r)], 7,
		func(segment: int, _side: int, _n: Vector3) -> Color: return WOOD if segment != 0 else color)
	st.append_from(mesh, 0, Transform3D.IDENTITY)


func _window(st: SurfaceTool, xform: Transform3D) -> void:
	LowPoly.add_box(st, xform, Vector3(0.78, 0.78, 0.05), FRAME)
	LowPoly.add_box(st, xform.translated_local(Vector3(0, 0, 0.012)), Vector3(0.64, 0.64, 0.05), GLASS)
	LowPoly.add_box(st, xform.translated_local(Vector3(0, 0, 0.02)), Vector3(0.05, 0.64, 0.05), FRAME)
	LowPoly.add_box(st, xform.translated_local(Vector3(0, 0, 0.02)), Vector3(0.64, 0.05, 0.05), FRAME)


# --- Helpers -----------------------------------------------------------------

## Adds an instance of a mesh to its MultiMesh batch.
func _place(key: String, mesh: Mesh, xform: Transform3D, see := false, shadow := true) -> void:
	if night:
		if not _night_meshes.has(key):
			_night_meshes[key] = _at_night(mesh)
		mesh = _night_meshes[key]
	if not _batches.has(key):
		_batches[key] = {"mesh": mesh, "xforms": [], "see": see, "shadow": shadow}
	_batches[key].xforms.append(xform)


func _place_variant(kind: String, xform: Transform3D, shadow := true, see := false) -> void:
	var list: Array = _variants[kind]
	var pick := _rng.randi() % list.size()
	# Still picked in a clearing, so everything after it comes out the same. On the
	# trail and in the camp the ground is trodden: no mushrooms or fallen leaves.
	if kind in ["rock", "mushroom", "tuft", "leaf"] and _in_clearing(_v2(xform.origin)):
		return
	# Since 30 Nov 2026 no grass on the trail or the paths, nor over their edges, and nothing in its place.
	if kind == "tuft" and _on_a_way(_v2(xform.origin)):
		return
	if kind in ["mushroom", "leaf"] and _east_open(_v2(xform.origin)):
		return
	_place("%s%d" % [kind, pick], list[pick][0], xform, see, shadow)


## True where a grass tuft would lie on a way or over its trodden edge: within WAY_CLEAR of the trail's edge
## (TRAIL_WIDTH.x, and its wobble of 0.12) or of the path's and its forks' (0.88, and 0.1).
func _on_a_way(p: Vector2) -> bool:
	# The mask's cells are 0.5 m and its lines sampled every 0.35 m, so it's within 0.6 m of the truth.
	if _near_way.get(_cell(p, MASK), INF) > 0.98 + WAY_CLEAR + 0.6:
		return false
	if _line_dist(p, _trail) < TRAIL_WIDTH.x + 0.12 + WAY_CLEAR:
		return true
	return minf(_line_dist(p, _path), minf(_line_dist(p, _fork), _line_dist(p, _fork_east))) < 0.98 + WAY_CLEAR


## How far `p` is from the polyline `line`.
func _line_dist(p: Vector2, line: PackedVector2Array) -> float:
	var best := INF
	for i in range(1, line.size()):
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i - 1], line[i])))
	return best


func _in_clearing(p: Vector2) -> bool:
	# Since 30 Nov 2026 the chase's lane's trodden ground too (chase_lane.gd).
	if lane != null and lane.covers(p):
		return true
	for c: Vector3 in clearings:
		if p.distance_to(Vector2(c.x, c.y)) < c.z:
			return true
	return false


## `mesh` in the forest's colours: its night colours (NIGHT) when `night` is on, for
## things the level builds beside the forest.
func night_mesh(mesh: Mesh) -> Mesh:
	return _at_night(mesh) if night else mesh


## `c` as `night_mesh` turns it (as it is by day). Since 16 Dec 2026, for chase_lane.gd's gully bed, which comes from the
## trodden track's colours as the night has them.
func night_color(c: Color) -> Color:
	return _night_color(c) if night else c


## Turns the batches into one MultiMeshInstance3D each.
func _flush() -> void:
	for key: String in _batches:
		var batch: Dictionary = _batches[key]
		var xforms: Array = batch.xforms
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = batch.mesh
		multimesh.instance_count = xforms.size()
		for i in xforms.size():
			multimesh.set_instance_transform(i, xforms[i])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = multimesh
		if batch.see:
			instance.material_override = see_through
		if not batch.shadow:
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)
	_batches.clear()


func _add_mesh(mesh: Mesh, xform := Transform3D.IDENTITY, see := false) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = _at_night(mesh) if night else mesh
	instance.transform = xform
	if see:
		instance.material_override = see_through
	add_child(instance)
	return instance


## `mesh` with every vertex colour in its night colour.
func _at_night(mesh: Mesh) -> ArrayMesh:
	var out := ArrayMesh.new()
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for i in colors.size():
			colors[i] = _night_color(colors[i])
		arrays[Mesh.ARRAY_COLOR] = colors
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.surface_set_material(s, mesh.surface_get_material(s))
	return out


func _night_color(c: Color) -> Color:
	if _night_colors.has(c):
		return _night_colors[c]
	var best := NIGHT_MATCH
	var gain := Color(1, 1, 1)
	for pair: Array in NIGHT:
		var day: Color = pair[0]
		for base: Color in [day, day.darkened(0.4)]:
			var d := Vector3(c.r - base.r, c.g - base.g, c.b - base.b).length()
			if d < best:
				best = d
				gain = pair[1]
	var l := c.srgb_to_linear()
	var out := Color(minf(l.r * gain.r, 1.0), minf(l.g * gain.g, 1.0), minf(l.b * gain.b, 1.0), c.a).linear_to_srgb()
	_night_colors[c] = out
	return out


func _collider(shape: Shape3D, xform: Transform3D) -> void:
	var col := CollisionShape3D.new()
	col.shape = shape
	col.transform = xform
	_body.add_child(col)


## Catmull-Rom curve through `points`, sampled about every `step` metres.
func _spline(points: Array, step: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in points.size() - 1:
		var p0: Vector2 = points[maxi(i - 1, 0)]
		var p1: Vector2 = points[i]
		var p2: Vector2 = points[i + 1]
		var p3: Vector2 = points[mini(i + 2, points.size() - 1)]
		var n := maxi(1, int(ceil(p1.distance_to(p2) / step)))
		for k in n:
			out.append(p1.cubic_interpolate(p2, p0, p3, float(k) / n))
	out.append(points[points.size() - 1])
	return out


## Records, for every mask cell within `reach` of `line`, how far it is from the line.
func _rasterize(line: PackedVector2Array, into: Dictionary, reach := 3.0) -> void:
	var cells := int(ceil(reach / MASK))
	for p in line:
		var c := _cell(p, MASK)
		for dx in range(-cells, cells + 1):
			for dy in range(-cells, cells + 1):
				var k := c + Vector2i(dx, dy)
				var d := ((Vector2(k) + Vector2(0.5, 0.5)) * MASK).distance_to(p)
				if d < into.get(k, INF):
					into[k] = d


func _path_dist(p: Vector2) -> float:
	return _near_path.get(_cell(p, MASK), INF)


func _stream_dist(p: Vector2) -> float:
	return _near_stream.get(_cell(p, MASK), INF)


func _find_bridge() -> void:
	var best := INF
	var at := 0
	for i in _path.size():
		for q in _stream:
			var d := _path[i].distance_squared_to(q)
			if d < best:
				best = d
				at = i
	_bridge = _path[at]
	_bridge_dir = (_path[mini(at + 3, _path.size() - 1)] - _path[maxi(at - 3, 0)]).normalized()


func _too_close(p: Vector2, spacing: float) -> bool:
	var c := _cell(p, SPACING_CELL)
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			for q: Vector2 in _spacing.get(c + Vector2i(dx, dy), []):
				if p.distance_squared_to(q) < spacing * spacing:
					return true
	return false


func _remember(p: Vector2) -> void:
	var c := _cell(p, SPACING_CELL)
	if not _spacing.has(c):
		_spacing[c] = []
	_spacing[c].append(p)


## `color`, randomly lightened or darkened by up to `amount`.
func _vary(color: Color, amount: float, rng: RandomNumberGenerator = null) -> Color:
	var r := (rng if rng else _rng).randf_range(-amount, amount)
	return color.lightened(r) if r > 0.0 else color.darkened(-r)


func _cell(p: Vector2, size: float) -> Vector2i:
	return Vector2i(floori(p.x / size), floori(p.y / size))


## `p` (x, z) on the ground, `y` over it: since 14 Dec 2026 on the run's slope east of chase_lane.gd FALL_FROM, flat
## (0) everywhere else.
func _v3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y + ChaseLane.height(p), p.y)


func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)

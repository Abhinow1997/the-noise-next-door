extends Node3D
## The cake's chase's run (since 14 Dec 2026; CHANGE-BRIEF.md's revision of that day, "the cake's chase runs downhill
## to the road's lights", its plan and drawing in design/level1/downhill/). The author, of the fenced lane before it:
## "the final runs of from the forest i dont like it at all of how it looks and how it has been designed"; then, from
## Claude Code's three directions, "Downhill to the lights". This was its phase 1, the run in grey: its ground, walls,
## trunk, lip, bank and verge in plain grey, for the author's eyes at the game camera before its look and its lights.
## Since 15 Dec 2026 its phase 2, its look, a piece at a time (the author, of phase 1: "forest chase path is just
## blocks"): first the gully, its earth banks with their cut faces, roots, boulders, bushes and rocks, and its sandy,
## stony bed (`_build_gully`). Since 16 Dec 2026 its banks' shape and colours again (the author, of that first look:
## "The banks' shape" and "The colours"): the bank whose face the camera sees cut earth, the one in front of the bed
## low, and the earth and the bed in colours of their own for the night; and the fallen trunk gone, a slab of rock
## across two boulders the squeeze in its place (the author: "remove the tree", "the fallen tree", "and update with
## rocks"; then "Rock squeeze"). The lip and the verge are grey still.
##
## From the camp's east edge by the cake's table (MOUTH), north-east to the forest's east edge (END):
##   - the fenced path: plank fences both sides (posts and three boards, built here like the footbridges' rails),
##     flaring out at the mouth, closing in to the east footbridge's rails, and on FENCE_ON metres past its north end
##     (the author's drawing: "the fences should be there to guide the player in the direction like i have done it
##     should feel natural"). Where the forest's path crosses them, a shut field gate in each, so the path is cut;
##   - the gully: where the fences end, its walls take over in their line. It runs on north, then bends once and runs
##     east down the slope, the ground falling from FALL_FROM to the lip (`height`). Its banks about CUT_HIGH high
##     where they're cut, LOW_HIGH where they're low;
##   - the squeeze: since 16 Dec 2026 a slab of rock across two boulders (till then a fallen trunk; the names keep
##     "trunk"), across it on its way north (TRUNK_ON past the fences' end), its underside SQUEEZE over the floor, with
##     the old broken board's rule: solid to him but while he's sneaking (GAP_LAYER), always to
##     the men. Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone, and he rolls down to the road"; the author:
##     "they don't need to go from around the edge ... Maybe they're stuck there, and then they try to jump over it")
##     there's no way round it: a man at it is stuck there, then climbs over it (camp_person.gd, `at_stone`,
##     `over_stone`). Till then they went round, out through a gap in its west bank and behind the bank;
##   - the lip: the bank at the forest's edge, in its east hedge's line (END), BANK high down to the verge. Its edge
##     (EDGE_LAYER) lets him over only while he holds the beanie (player.gd); the men and the beanie never.
## Nothing grows in it: forest.gd plants and scatters as before, the trees in it worked out all the same but left out
## (`no_tree`), the small things in it left out as in the camp's clearings (`covers`), so nothing else in the forest
## moves. The ground's height (`height`) is the forest's too: forest.gd builds everything on it.
## Its physics: its fences and walls are on the stream's water's layer (BARRIER_LAYER, forest.gd WATER_LAYER), which
## he and the people run into and their sight sees across; the trunk's gap on its own (GAP_LAYER), the lip's edge on
## its own (EDGE_LAYER). The campers' walkways (campsite.gd _bake_walkways) are baked along it (`floor_faces`), round
## its walls, to the lip, so chasing him they follow it (camp_person.gd PURSUE); since 16 Dec 2026 through the stone's
## gap, which is left out of the bake and still solid to them, so they're stopped at it, and climb over.
## It's built by forest.gd: laid out (`lay_out`) before the trees out east, and built (`build`) after the water, with
## its own random numbers.
## The fenced lane before it (30 Nov 2026), with its paddock, its broken board and its farm gate, is at `d335553`.
## Written by Claude Code on 14 Dec 2026, from the lane of 30 Nov 2026.

const LowPoly := preload("res://scripts/lowpoly.gd")

## Its physics layers: the fences and walls on the water's (forest.gd WATER_LAYER, player.gd WATER_LAYER); the trunk's
## gap's own; and since 14 Dec 2026 the lip's edge's own, layer 14 (player.gd EDGE_LAYER).
const BARRIER_LAYER := 1 << 10
const GAP_LAYER := 1 << 12
const EDGE_LAYER := 1 << 13
## The gap's and the edge's layers as layer numbers (1-based), for set_collision_mask_value.
const GAP_BIT := 13
const EDGE_BIT := 14

## Its half-width (m), between its fences and its gully's walls; at the footbridge, where its fences close in to the
## rails (forest.gd _build_bridge), over TAPER metres.
const HALF := 1.5
const RAIL_HALF := 0.72
const TAPER := 2.5
## How far along the footbridge's deck its ends are from its middle (forest.gd BRIDGE_HALF.y).
const DECK_END := 1.85
## Its middle (x, z): from the mouth to the footbridge's south end; past its north end, the fenced path's way (the old
## lane's, as far as its paddock began), then the gully's, north, bending east, on to its end.
const MOUTH := Vector2(57.6, 0.4)
const TO_BRIDGE := [Vector2(57.6, 0.4), Vector2(59.4, -3.2), Vector2(62.0, -7.0), Vector2(63.9, -9.6)]
const PAST_BRIDGE := [Vector2(65.5, -20.8), Vector2(66.65, -22.94), Vector2(67.0, -24.4), Vector2(67.4, -28.5),
	Vector2(67.8, -32.4), Vector2(68.8, -35.2), Vector2(70.8, -36.5), Vector2(73.0, -36.8), Vector2(75.6, -36.8)]
## Its end, the lip's middle: in the east hedge's line (forest.gd REACH's east edge at x = 78, its wall's middle 0.2 m
## out), where the farm gate stood, facing east (`end_dir`).
const END := Vector2(78.2, -36.8)
## How far the mouth's fences flare out each side, past HALF (m).
const FLARE := 0.9
## The fences: posts every about POST_EVERY metres along each, POST in size; the boards' middles (m up) and their
## height and thickness; their colliders' height (over his best jump, 0.51 m, and the 0.83 m the top of him reaches
## then) and thickness. The gully's walls are as solid, a collider every about WALL_EVERY metres.
const POST_EVERY := 2.0
const POST := Vector3(0.09, 0.92, 0.09)
const GATEPOST := Vector3(0.13, 1.4, 0.13)
const BOARDS := [0.17, 0.5, 0.79]
const BOARD := Vector2(0.15, 0.025)
const SOLID_TALL := 1.4
const SOLID_THICK := 0.12
const WALL_EVERY := 1.0
## How near the trunk's gap (m) he has to be for its Ctrl to show (camp_input.gd SQUEEZE_NEAR).
const PROMPT_NEAR := 2.2

## The ground (CHANGE-BRIEF.md, 14 Dec 2026, "The numbers"): flat (0) up to x FALL_FROM, just past the footbridge's
## north end; from there it falls FALL metres, eased in and out, to the lip at x LIP, in the hedge's line; there the
## bank drops BANK more, over BANK_FACE, to the verge, VERGE wide, by where the highway plan's road will be. It's drawn
## and solid in straight pieces SLOPE_STEP wide (`ground_steps`), and `height` is the same pieces, so everything
## stands on the ground it's drawn on.
const FALL_FROM := 67.0
const FALL := 3.0
const LIP := 78.2
const BANK := 1.8
const BANK_FACE := 0.4
const SLOPE_STEP := 0.5
const VERGE := 4.5
## Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone, and he rolls down to the road"): in the chase with the
## beanie, his roll starts as he passes the gully's bend in it (`bend_s`; till its revision "the roll starts at the
## gully's bend", the same day, the slope's top, x 67, ROLL_FROM), and he comes to rest REST_IN / 2 onto the road past
## the verge (`rest_spot`; REST_IN, m, how far onto it he may be).
const REST_IN := 0.5
## Since 16 Dec 2026 (its step 3, the road, the car and the card): the road past the verge, ROAD wide, north to south
## along the forest's edge at the verge's height, as far as the verge runs (ROAD_Z), drawn only: the ground under it is
## the forest's plane at the verge's height. Since CHANGE-BRIEF.md's revision "Level 2, the city" (16 Dec 2026), the
## highway's southbound side, where Level 2 opens. Dark asphalt (ASPHALT), a dashed white line down its middle (DASH
## long, DASH_GAP between, LINE wide) and a solid one along each edge, EDGE_IN in from it.
const ROAD := 7.0
const ROAD_Z := Vector2(-80.0, 54.0)
const DASH := 2.0
const DASH_GAP := 3.0
const LINE := 0.12
const EDGE_IN := 0.25
## How far apart the points of his roll's way are (m), along its middle.
const ROLL_STEP := 0.75
## The fences go on FENCE_ON metres past the footbridge's north end (along its middle), to where the gully starts.
const FENCE_ON := 8.0
## The gully's banks' shape across, out from its wall's line (HALF): the top's inner edge, its outer edge, and the foot
## of its outer slope (m); the last is how far out round the gully the forest's things are kept clear of them. (Till
## 16 Dec 2026, GULLY_BANK, 1 m, how high they stood: now CUT_SHAPE and LOW_SHAPE.)
const BANK_SHAPE := [0.12, 0.9, 2.1]
## The squeeze (the names keep "trunk", its first look): how far past where the gully starts (m along its middle), how
## high its underside is over the floor, and the gap under it he squeezes through: as wide as the old board's (0.9 m).
## Its underside since the author's "Raise it to 0.6 m" (14 Dec 2026), from the brief's 0.45 m: the beanie he wears
## reached 0.56 m sneaking under it. Upright or sneaking is the gap's rule, not how high it's drawn.
const TRUNK_ON := 4.0
const SQUEEZE := 0.6
const GAP := 0.9
## Since 16 Dec 2026 it's a slab of rock across two boulders, not a fallen trunk (its radius 0.26 m, reaching 2.2 m
## either side of the middle): the slab SLAB_REACH either side of the gully's middle across it, SLAB_DEPTH along it and
## about SLAB_THICK thick, its east end SLAB_TILT higher than over the gap, so it lies a little askew; each boulder
## BOULDER across (along the slab, along the gully), its inner side SLAB_CLEAR further from the middle than half the gap.
const SLAB_REACH := 1.35
const SLAB_TILT := 0.12
const SLAB_DEPTH := 0.85
const SLAB_THICK := 0.26
const BOULDER := Vector2(0.84, 0.8)
const SLAB_CLEAR := 0.04
## Over the trunk, for what flies (ceiling()): how much higher the open air goes for each metre out from under the log.
const OVER_RISE := 1.0
## The gully's left side (west before its bend, north past it; the bend's outside). Till 16 Dec 2026 ROUND_SIDE, the
## side the men's way round the trunk went out through its bank (ROUND_OPEN, ROUND_ISLAND, ROUND_OUT).
const LEFT := -1.0
## Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone, and he rolls down to the road"): a man is at the stone
## (`at_stone`) within STONE_AT of its line along the gully, in front of the slab (half its depth, SLAB_DEPTH, and his
## own reach); he climbs over to STONE_LAND past its line, his way across kept within STONE_ACROSS of the gully's middle,
## where the slab's top is lowest (`over_stone`).
const STONE_AT := 0.8
const STONE_LAND := 0.8
const STONE_ACROSS := 0.5
## The walkways' bake box (campsite.gd _bake_walkways, merged with the camp's): kept at the fenced lane's, to the bit,
## so the camp's part of the walkways is baked on the same cells as before (`bounds`). Everything of the run's the men
## walk on or round is inside it.
const BAKE_BOX := Rect2(54.199997, -40.214817, 27.399998, 44.014812)
## The colours: forest.gd's PLANK (as the footbridges), its PATH and PATH_EDGE for the trodden track; the greys of
## phase 1 (CHANGE-BRIEF.md, 14 Dec 2026, "How it's built"): the bank's face and the verge (and till 15 Dec 2026 the
## banks, 7d7b76, and the gully's floor, 8a8883; till 16 Dec 2026 the trunk, 66635e).
const PLANK := Color("8d7a5c")
const PATH := Color("978b73")
const PATH_EDGE := Color("7f7a60")
const GREY_FACE := Color("72706b")
const GREY_VERGE := Color("908f8a")
## Since 16 Dec 2026 the road's, chosen for the night as they are (its mesh isn't turned, as the gully's earth isn't):
## dark asphalt, a shade lighter down its lanes' middles where the wheels wear it, and its white lines a little worn.
const ASPHALT := Color("2f3134")
const ASPHALT_WORN := Color("383a3d")
const ROAD_WHITE := Color("cfcdc4")
## Since 15 Dec 2026 (phase 2, its look; its first piece, the gully): the forest's own colours (forest.gd), which the
## night turns as it turns the rest: its GRASS on the banks, the trodden track's PATH_EDGE for the way round, ROCK for
## the stones, BARK for the roots and BUSH for the bushes. (Till 16 Dec 2026 also the stream's BANK, 8a7c5f, for the
## cut faces' earth, and PATH and PATH_EDGE for the creek's bed.)
const GRASS := Color("6e8a69")
## GRASS a little darker (0.92 of it), for the edges of the banks' tops; near enough GRASS that the night turns it so.
const GRASS_EDGE := Color("657f61")
const ROCK := Color("8f8f8b")
const BARK := Color("625b52")
const BUSH := Color("507548")
## Since 16 Dec 2026 (the author, of its first look: "The banks' shape" and "The colours"), the cut faces' earth and the
## creek's bed in colours of their own, chosen for the night as they are: the game is always at night (main.gd NIGHT),
## and forest.gd's night turns only colours near its own, so these go in a mesh of their own it doesn't turn
## (RunGullyEarth). Under the moon's blue light the earth comes out a warm tan, lighter up the face (CUT_LIGHT) than at
## its foot (CUT_FOOT), as image 4 has it (design/level1/downhill/ref/); the bed a grey-beige, lighter than the ground
## round it and darker than its stones, lighter down its middle (BED_MID) than at its edges (BED_EDGE). Its first
## BED_FADE metres go from the trodden track's colours, as the night has them, to its own.
const CUT_LIGHT := Color("cc9548")
const CUT_MID := Color("a47134")
const CUT_FOOT := Color("785228")
const BED_MID := Color("7e714f")
const BED_EDGE := Color("635940")
const BED_FADE := 2.0
## Which bank is cut (since 16 Dec 2026): the one whose face the camera sees is cut earth with roots, as image 4 has
## it; the one between the camera and the bed is low, grass with boulders along it, so it never stands over him or the
## bed (its wall is as solid either way). VIEW is the camera's way back from him along the ground (main.gd CAMERA_YAW,
## -14 degrees). A bank is wholly low where its face looks along VIEW by CUT_FROM or less, and wholly cut from CUT_TO.
## Before the bend, running north, the east bank's cut and the west, the way round's side, low; past it, running east,
## the north bank's cut and the south's low.
const VIEW := Vector2(-0.2419, 0.9703)
const CUT_FROM := -0.05
const CUT_TO := 0.08
## The cut bank: how high (m over the bed), give or take CUT_WANDER along it. The low side: how high, give or take
## LOW_WANDER. Their shapes across, each corner out past the wall's line (m) and up as a share of its height (but the
## first and last, at -0.05 m): the cut face leaning back a little to its top's earth edge, its grassy lip a little proud
## of it, back over the bank's top and down behind; the low side a grassy rise from the bed's edge. The same count of
## corners, so one turns into the other round the bend. How far each corner wanders (out, up, along), so the face is
## faceted earth, not a slab; and its rings of corners every about FACET metres along it.
const CUT_HIGH := 1.1
const CUT_WANDER := 0.14
const LOW_HIGH := 0.4
const LOW_WANDER := 0.05
const CUT_SHAPE := [Vector2(-0.03, -0.05), Vector2(0.02, 0.3), Vector2(0.07, 0.62), Vector2(0.13, 0.94),
	Vector2(0.09, 1.0), Vector2(0.5, 1.03), Vector2(1.0, 0.93), Vector2(2.1, -0.05)]
const LOW_SHAPE := [Vector2(-0.03, -0.05), Vector2(0.12, 0.18), Vector2(0.28, 0.42), Vector2(0.45, 0.65),
	Vector2(0.62, 0.82), Vector2(0.9, 1.0), Vector2(1.35, 0.9), Vector2(2.1, -0.05)]
const CUT_JITTER := [Vector3.ZERO, Vector3(0.09, 0.07, 0.18), Vector3(0.1, 0.07, 0.18), Vector3(0.08, 0.05, 0.15),
	Vector3(0.05, 0.03, 0.1), Vector3(0.08, 0.03, 0.12), Vector3(0.15, 0.04, 0.12), Vector3.ZERO]
const LOW_JITTER := [Vector3.ZERO, Vector3(0.05, 0.03, 0.1), Vector3(0.05, 0.04, 0.1), Vector3(0.05, 0.04, 0.1),
	Vector3(0.05, 0.04, 0.1), Vector3(0.08, 0.04, 0.1), Vector3(0.12, 0.04, 0.1), Vector3.ZERO]
const FACET := 0.6
## Each face's colour between two corners of each shape, and whether it's earth (into RunGullyEarth) or grass (turned
## by the night): the cut bank's face in three bands of earth, its lip's edge and top grass; the low side's foot earth,
## the rest grass.
const CUT_COLORS := [CUT_FOOT, CUT_MID, CUT_LIGHT, GRASS_EDGE, GRASS, GRASS, GRASS]
const CUT_EARTH := [true, true, true, false, false, false, false]
const LOW_COLORS := [CUT_FOOT, GRASS_EDGE, GRASS, GRASS, GRASS, GRASS, GRASS]
const LOW_EARTH := [true, false, false, false, false, false, false]
## How many stones lie on its bed, a metre along it; and every how many metres (from, to) along a cut bank there's a
## root in its face, a boulder at its foot, and a bush or a rock on its top. Along a low side, since 16 Dec 2026, a
## boulder on its line every LOW_BOULDERS_EVERY metres (from, to), LOW_BOULDER across (from, to), so where its wall stops
## him reads; and a bush or a rock behind them.
const BED_STONES := 3.0
const ROOTS_EVERY := Vector2(2.2, 4.0)
const BOULDERS_EVERY := Vector2(1.8, 3.5)
const TOPS_EVERY := Vector2(2.0, 3.6)
const LOW_BOULDERS_EVERY := Vector2(0.9, 1.7)
const LOW_BOULDER := Vector2(0.3, 0.55)
## The small-things mask's cells (m), as forest.gd MASK.
const CELL := 0.5

## Its middle, mouth to end, under the trunk (the way the moth leads: camp_finale.gd), every about 0.35 m, and how far
## along it each point is (m).
var line := PackedVector2Array()
var along := PackedFloat64Array()
## How far along its middle (m) the footbridge's north end is, the gully starts (where the fences end), the trunk
## lies, and its end is.
var bridge_s := 0.0
var gully_s := 0.0
var trunk_s := 0.0
var end_s := 0.0
## Since 16 Dec 2026 (CHANGE-BRIEF.md, "the roll starts at the gully's bend"; the author: "the rolling down starts tooo
## early", and of the three places offered, "At the bend"): how far along its middle (m) the gully's bend is, where his
## roll starts: the first point past the trunk where its way runs as much east as north, the bend's middle. Past it the
## ground falls most of its way to the lip.
var bend_s := 0.0
## The trunk's gap's middle (x, z), and a node there in the "squeeze" group (camp_input.gd shows its Ctrl).
var gap_at := Vector2.ZERO
var gap_marker: Node3D
## The bodies: its fences' and walls', the trunk's gap's, and the lip's edge's.
var barrier: StaticBody3D
var squeeze: StaticBody3D
var edge: StaticBody3D
## How many shut gates it has where the forest's path crosses it (one in each fence).
var gates := 0

var _bridge_mid := Vector2.ZERO
var _deck := Vector2.UP
var _to_bridge := PackedVector2Array()
## Its middle from the footbridge's north end to where the gully starts (the fences' stretch), and from there to its
## end (the gully).
var _fenced := PackedVector2Array()
var _gully := PackedVector2Array()
## Its middle from the mouth to where the gully starts.
var _to_gully := PackedVector2Array()
## The way each point of `line` runs (central differences, as `_offset`'s).
var _dirs := PackedVector2Array()
var _cells := {}
var _box := Rect2()
var _end_dir := Vector2.RIGHT
var _end_right := Vector2.DOWN
## The trunk's line across the gully: the way across (to the right of the way the gully runs), its middle's height (y)
## over the gap, and how much it rises a metre to the right (the gully's floor's lean between its walls).
var _trunk_right := Vector2.RIGHT
var _trunk_y := 0.0
var _trunk_lean := 0.0
var _rng := RandomNumberGenerator.new()
## Since 15 Dec 2026 its look's own random numbers, so the looks it adds move nothing else it draws.
var _look := RandomNumberGenerator.new()


# --- The ground ------------------------------------------------------------------------------------------------

## The ground's height at `p` (x, z): 0 up to FALL_FROM; falling to -FALL at the lip, in straight pieces SLOPE_STEP
## wide along an eased curve; down the bank's face; -(FALL + BANK) on the verge and past it. It depends on x alone.
static func height(p: Vector2) -> float:
	var x := p.x
	if x <= FALL_FROM:
		return 0.0
	if x >= LIP + BANK_FACE:
		return -FALL - BANK
	if x >= LIP:
		return -FALL - BANK * (x - LIP) / BANK_FACE
	var a := FALL_FROM + floorf((x - FALL_FROM) / SLOPE_STEP) * SLOPE_STEP
	var b := minf(a + SLOPE_STEP, LIP)
	return lerpf(_fall(a), _fall(b), (x - a) / (b - a))


## Where each straight piece of the ground's slope starts and ends (x): from FALL_FROM, every SLOPE_STEP, to the lip,
## then the bank's foot (forest.gd builds the ground's mesh and its colliders on them).
static func ground_steps() -> PackedFloat64Array:
	var xs := PackedFloat64Array()
	var x := FALL_FROM
	while x < LIP - 0.001:
		xs.append(x)
		x += SLOPE_STEP
	xs.append(LIP)
	xs.append(LIP + BANK_FACE)
	return xs


static func _fall(x: float) -> float:
	return -FALL * smoothstep(FALL_FROM, LIP, x)


# --- Laying it out -----------------------------------------------------------------------------------------------

## Lays it out from the east footbridge's middle and the way its deck runs (forest.gd `bridges`): no random numbers.
func lay_out(bridge_mid: Vector2, deck: Vector2) -> void:
	_bridge_mid = bridge_mid
	_deck = deck.normalized()
	# The deck runs south (+z) from its middle: its south end is where the lane comes to it from the camp.
	if _deck.y < 0.0:
		_deck = -_deck
	var south := _bridge_mid + _deck * DECK_END
	var north := _bridge_mid - _deck * DECK_END
	_to_bridge = _spline(TO_BRIDGE + [south + _deck * 1.3, south])
	var past := _spline([north, north - _deck * 1.3] + PAST_BRIDGE + [END])
	line = PackedVector2Array()
	for part: PackedVector2Array in [_to_bridge, _spline([south, north]), past]:
		for p in part:
			if line.is_empty() or line[-1].distance_to(p) > 0.01:
				line.append(p)
	along.resize(line.size())
	_dirs.resize(line.size())
	var s := 0.0
	for i in line.size():
		if i > 0:
			s += line[i].distance_to(line[i - 1])
		along[i] = s
		_dirs[i] = (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
	end_s = s
	bridge_s = along[_nearest(north)]
	gully_s = bridge_s + FENCE_ON
	trunk_s = gully_s + TRUNK_ON
	bend_s = end_s
	for i in line.size():
		if along[i] > trunk_s and _dirs[i].x >= -_dirs[i].y:
			bend_s = along[i]
			break
	_fenced = _part(bridge_s, gully_s)
	_gully = _part(gully_s, end_s)
	_to_gully = _part(0.0, gully_s)
	gap_at = _at(trunk_s)
	# The trunk's line: SQUEEZE over the gully's floor at the gap, leaning across as the floor does between its walls,
	# not as the ground under its ends, which are in the banks.
	_trunk_right = (_at(trunk_s, 1.0) - gap_at).normalized()
	_trunk_lean = (height(_at(trunk_s, HALF)) - height(_at(trunk_s, -HALF))) / (2.0 * HALF)
	_trunk_y = height(gap_at) + SQUEEZE
	_end_dir = Vector2.RIGHT
	_end_right = Vector2(-_end_dir.y, _end_dir.x)
	_find_bounds()
	# The small-things mask: every cell within HALF and a little of its middle to where the gully starts (as the
	# lane's), and within its banks' reach along the gully. (Till 16 Dec 2026 the way round too.)
	for p in _to_gully:
		_mark(p, HALF + 0.7)
	for p in _gully:
		_mark(p, HALF + BANK_SHAPE[2] + 0.3)


## True where no tree may grow (forest.gd `_plant_east`): within HALF and a metre of its middle to the gully (so no
## trunk stands at a fence), within its banks' reach and a little along the gully, at the mouth's flares; and past the
## lip, on the bank and the verge, all along the forest's east edge. (Till 16 Dec 2026 round the way round too.)
func no_tree(p: Vector2) -> bool:
	if p.x > LIP:
		return true
	if not _box.grow(1.5).has_point(p):
		return false
	if _line_dist(p, _to_gully) < HALF + 1.0 or _line_dist(p, _gully) < HALF + BANK_SHAPE[2] + 0.6:
		return true
	return p.distance_to(MOUTH) < HALF + FLARE + 1.0


## True where small things (rocks, mushrooms, tufts, leaves) are left out (forest.gd `_in_clearing`): its trodden
## ground and its banks, to within the mask's half a metre, and the bank's face all along the forest's east edge.
func covers(p: Vector2) -> bool:
	if p.x > LIP - 0.2 and p.x < LIP + BANK_FACE + 0.3:
		return true
	return _cells.has(Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL))))


## True if `p` is in it: within its fences and walls (HALF, or narrower at the footbridge). (Till 16 Dec 2026 or on
## the way round.)
func has(p: Vector2, margin := 0.0) -> bool:
	return _line_dist(p, line) < HALF + margin


## Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone"): true if a man at `p` (x, z), on his way to `to`, is at
## the stone: in the gully, within STONE_AT of its line along it, and `to` on its other side.
func at_stone(p: Vector2, to: Vector2) -> bool:
	if line.is_empty():
		return false
	var along := _stone_way()
	var a := (p - gap_at).dot(along)
	var b := (to - gap_at).dot(along)
	if absf(a) > STONE_AT or a * b >= 0.0:
		return false
	return absf((p - gap_at).dot(_trunk_right)) < HALF


## Where a man at the stone from `p` (x, z) lands, climbing over it: STONE_LAND past its line on the other side, across
## the gully as he was, but within STONE_ACROSS of its middle.
func over_stone(p: Vector2) -> Vector2:
	var along := _stone_way()
	var a := (p - gap_at).dot(along)
	var across := clampf((p - gap_at).dot(_trunk_right), -STONE_ACROSS, STONE_ACROSS)
	return gap_at - along * signf(a) * STONE_LAND + _trunk_right * across


## The gully's way at the stone, square to its line: on along the run.
func _stone_way() -> Vector2:
	return Vector2(_trunk_right.y, -_trunk_right.x) * (1.0 if Vector2(_trunk_right.y, -_trunk_right.x).dot(
		_at(trunk_s + 1.0) - gap_at) > 0.0 else -1.0)


## The way the moth leads (camp_finale.gd): from `from`, on along its middle from the nearest point of it ahead of
## him, every about `step` metres, to its end.
func way_from(from: Vector2, step := 1.5) -> PackedVector2Array:
	var nearest := _nearest(from)
	var way := PackedVector2Array([from])
	var run := 0.0
	for i in range(nearest + 1, line.size()):
		run += line[i].distance_to(line[i - 1])
		if run >= step or i == line.size() - 1:
			way.append(line[i])
			run = 0.0
	return way


## Its ground for the campers' walkways (campsite.gd _bake_walkways), as triangles on the ground's height: a strip HALF
## and a little either way of its middle (to the footbridge as the lane's was, past it in pieces, so the strip lies on
## the slope), and the ground before its mouth. Its fences and walls carve them (since 16 Dec 2026 not the stone: its
## gap's layer is left out of the bake, campsite.gd); they end at the lip. (Till 16 Dec 2026 the way round too.)
func floor_faces() -> PackedVector3Array:
	var faces := PackedVector3Array()
	var wide := HALF + 0.3
	var bridge_i := _nearest(_at(bridge_s))
	for i in bridge_i:
		var d := (line[i + 1] - line[i]).normalized()
		var side := Vector2(-d.y, d.x) * wide
		_quad(faces, line[i] - side, line[i + 1] - side, line[i + 1] + side, line[i] + side)
	for i in range(bridge_i, line.size() - 1):
		for k in 6:
			var o0 := lerpf(-wide, wide, k / 6.0)
			var o1 := lerpf(-wide, wide, (k + 1) / 6.0)
			_quad(faces, _off(i, o0), _off(i + 1, o0), _off(i + 1, o1), _off(i, o1))
	var d0 := (line[1] - line[0]).normalized()
	var r0 := Vector2(-d0.y, d0.x) * (HALF + FLARE + 0.3)
	_quad(faces, MOUTH - d0 * 2.5 - r0, MOUTH - r0, MOUTH + r0, MOUTH - d0 * 2.5 + r0)
	return faces


## The box the walkways are baked in, for the run (BAKE_BOX: the fenced lane's, so the camp's cells stay as they were).
func bounds() -> Rect2:
	return BAKE_BOX


# --- The lip ---------------------------------------------------------------------------------------------------------

## True once `p` (x, z) is over the lip's edge, on its way down the bank or below it.
func past_lip(p: Vector2) -> bool:
	return (p - END).dot(_end_dir) > 0.2


## How far `p` (x, z) is past the bank's foot, out along the verge (m; less than 0 short of it).
func past_foot(p: Vector2) -> float:
	return (p - END).dot(_end_dir) - BANK_FACE


## Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone, and he rolls down to the road", D3): true where his roll
## starts, in it past the gully's bend (`bend_s`; till that day's revision "the roll starts at the gully's bend", past
## the slope's top, x 67) and short of the lip.
func rolls_from(p: Vector2) -> bool:
	return has(p) and not past_lip(p) and along_of(p) >= bend_s


## Since 16 Dec 2026: how far along its middle (m) `p` (x, z) is, measured where it's nearest to `p`.
func along_of(p: Vector2) -> float:
	var i := _nearest(p)
	var best := along[i]
	var near := INF
	for k: int in [i - 1, i]:
		if k < 0 or k + 1 >= line.size():
			continue
		var a := line[k]
		var seg := line[k + 1] - a
		var u := clampf((p - a).dot(seg) / seg.length_squared(), 0.0, 1.0) if seg.length_squared() > 0.0 else 0.0
		var d := p.distance_to(a + seg * u)
		if d < near:
			near = d
			best = along[k] + seg.length() * u
	return best


## His roll's way (player.gd `roll`, D4): from `from` down its middle, about every ROLL_STEP, to the lip, then out over
## it, down the bank and across the verge to where he comes to rest (`rest_spot`).
func roll_way(from: Vector2) -> PackedVector2Array:
	var way := way_from(from, ROLL_STEP)
	way.append(rest_spot())
	return way


## Where his roll comes to rest (D5): REST_IN / 2 onto the road past the verge, straight out from the lip.
func rest_spot() -> Vector2:
	return END + _end_dir * (BANK_FACE + VERGE + REST_IN * 0.5)


## Since 16 Dec 2026 (step 3): the road's near edge (x), past the verge, and its height (y), the verge's.
static func road_x() -> float:
	return LIP + BANK_FACE + VERGE


static func road_y() -> float:
	return -FALL - BANK


## The squeeze's underside's height (y) over `p` (x, z): its line across the gully, SQUEEZE over the floor at the gap.
func trunk_under(p: Vector2) -> float:
	return _trunk_y + _trunk_lean * (p - gap_at).dot(_trunk_right)


## How high the open air goes over `p` (x, z) for what flies, since 14 Dec 2026 the moth leading him under the trunk
## (props/moths.gd, given it by camp_finale.gd): under the log, its underside; out from under it, past its sides or its
## ends, OVER_RISE higher for each metre, so it dips under the log before it gets there and rises again past it.
func ceiling(p: Vector2) -> float:
	var q := p - gap_at
	var out := Vector2(maxf(absf(q.dot(_trunk_right)) - SLAB_REACH, 0.0),
		maxf(absf(q.dot(Vector2(-_trunk_right.y, _trunk_right.x))) - SLAB_DEPTH * 0.5, 0.0))
	return trunk_under(p) + out.length() * OVER_RISE


## Where the men stand at the lip, facing out over the drop (camp_finale.gd): the camper (0) at the gully's mouth, the
## others either side of him and a little back.
func lip_spot(i: int) -> Vector3:
	if i == 0:
		return _v3(END - _end_dir * 0.9)
	return _v3(END - _end_dir * 1.4 + _end_right * (0.9 if i % 2 == 1 else -0.9))


## A point out over the drop, on the verge, for facing out from the lip.
func lip_out() -> Vector3:
	return _v3(END + _end_dir * 4.0)


## The way it runs at its end, out over the lip (x, z): east.
func end_dir() -> Vector2:
	return _end_dir


## Its gully's two walls at the lip (x, z), north then south: where forest.gd's hedge is cut for it.
func lip_ends() -> Array:
	return [END - _end_right * HALF, END + _end_right * HALF]


# --- Building it -------------------------------------------------------------------------------------------------

## Builds its fences, walls, trunk, lip, bank, verge and track, in `forest`'s night colours (forest.gd `night_mesh`),
## the fences in its see-through (`see_through`, as the trees, so he's seen behind them). `path` is the forest's path
## out east (forest.gd `_fork_east`), where a fence it crosses gets a shut gate.
func build(forest: Node, path: PackedVector2Array) -> void:
	_rng.seed = 31
	barrier = _body("LaneFences", BARRIER_LAYER)
	squeeze = _body("LaneGap", GAP_LAYER)
	edge = _body("LaneLipEdge", EDGE_LAYER)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var to_rail := func(s: float, _length: float) -> float: return lerpf(RAIL_HALF, HALF, smoothstep(0.0, TAPER, s))
	var from_rail := func(_s: float, rest: float) -> float: return lerpf(RAIL_HALF, HALF, smoothstep(0.0, TAPER, rest))
	# Mouth to the footbridge, each side: flaring out at the mouth, closing in to the rails at the bridge.
	var d0 := (_to_bridge[1] - _to_bridge[0]).normalized()
	var r0 := Vector2(-d0.y, d0.x)
	for side: float in [-1.0, 1.0]:
		var fence := PackedVector2Array([MOUTH + r0 * side * (HALF + FLARE)])
		fence.append_array(_offset(_to_bridge, side, from_rail))
		_fence(st, fence, path, [1])
	# Past the footbridge's north end, FENCE_ON metres, each side: out from the rails to the gully's walls' line.
	for side: float in [1.0, -1.0]:
		_fence(st, _offset(_fenced, side, to_rail), path, [])
	var fences := MeshInstance3D.new()
	fences.name = "LaneFenceMesh"
	fences.mesh = forest.night_mesh(LowPoly.commit(st))
	fences.material_override = forest.see_through
	add_child(fences)
	# Since 15 Dec 2026 the gully in its look (phase 2), in a mesh of its own, since 16 Dec 2026 its squeeze in rock with
	# it; the lip grey still.
	_look.seed = 1501
	var gully := SurfaceTool.new()
	gully.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bushes := SurfaceTool.new()
	bushes.begin(Mesh.PRIMITIVE_TRIANGLES)
	var earth := SurfaceTool.new()
	earth.begin(Mesh.PRIMITIVE_TRIANGLES)
	_build_gully(gully, earth, bushes, forest.night_color(PATH), forest.night_color(PATH_EDGE))
	_build_squeeze(gully)
	var gully_mesh := MeshInstance3D.new()
	gully_mesh.name = "RunGullyMesh"
	gully_mesh.mesh = forest.night_mesh(LowPoly.commit(gully))
	add_child(gully_mesh)
	# Since 16 Dec 2026 its cut earth and its bed in their own colours, as the night has them (CUT_LIGHT): not turned.
	var earth_mesh := MeshInstance3D.new()
	earth_mesh.name = "RunGullyEarth"
	earth_mesh.mesh = LowPoly.commit(earth)
	add_child(earth_mesh)
	# Its bushes see-through round him, as the forest's are (main.gd drives it): on the bank between him and the camera
	# they'd stand over him in the gully.
	var bush_mesh := MeshInstance3D.new()
	bush_mesh.name = "RunGullyBushes"
	bush_mesh.mesh = forest.night_mesh(LowPoly.commit(bushes))
	bush_mesh.material_override = forest.see_through
	add_child(bush_mesh)
	var grey := SurfaceTool.new()
	grey.begin(Mesh.PRIMITIVE_TRIANGLES)
	_build_lip(grey)
	var greys := MeshInstance3D.new()
	greys.name = "RunGreyMesh"
	greys.mesh = forest.night_mesh(LowPoly.commit(grey))
	add_child(greys)
	# Since 16 Dec 2026 (step 3) the road past the verge, in its own colours, not turned.
	var road := SurfaceTool.new()
	road.begin(Mesh.PRIMITIVE_TRIANGLES)
	_build_road(road)
	var road_mesh := MeshInstance3D.new()
	road_mesh.name = "RunRoadMesh"
	road_mesh.mesh = LowPoly.commit(road)
	add_child(road_mesh)
	# The trodden track down its middle to the gully, off the footbridge (its planks are there).
	for part: PackedVector2Array in [_to_bridge, _fenced]:
		var track := MeshInstance3D.new()
		var tst := SurfaceTool.new()
		tst.begin(Mesh.PRIMITIVE_TRIANGLES)
		_ribbon(tst, part, 0.8, 0.12, 0.008, PATH_EDGE)
		_ribbon(tst, part, 0.55, 0.1, 0.01, PATH)
		track.mesh = forest.night_mesh(LowPoly.commit(tst))
		add_child(track)
	gap_marker = Node3D.new()
	gap_marker.name = "LaneGapMarker"
	gap_marker.position = _v3(gap_at, 0.3)
	gap_marker.add_to_group("squeeze")
	add_child(gap_marker)


func _body(called: String, layer: int) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = called
	body.collision_layer = layer
	body.collision_mask = 0
	add_child(body)
	return body


## The gully, from where the fences end to the lip: its walls' colliders in the fences' line, its banks on them, and its
## floor. Since 15 Dec 2026 in its look, its bushes into `bushes`; since 16 Dec 2026 its cut earth and its bed into
## `earth`, its bed coming from the trodden track's colours as the night has them (`track_middle`, `track_edge`). Since
## 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone") with no way round the trunk: its walls and banks run on
## unbroken past it.
func _build_gully(st: SurfaceTool, earth: SurfaceTool, bushes: SurfaceTool, track_middle: Color,
		track_edge: Color) -> void:
	# Its walls, both whole (till 16 Dec 2026 its left-hand one but for the way round's two gaps).
	_wall(_line_part(gully_s, end_s, -LEFT * HALF))
	_wall(_line_part(gully_s, end_s, LEFT * HALF))
	# Its banks (since 15 Dec 2026 in their look; till then grey ridges), both whole. Since 16 Dec 2026 each cut where the
	# camera sees its face and low where it's between the camera and the bed (`_gully_bank`).
	_gully_bank(st, earth, gully_s, end_s, -LEFT)
	_gully_bank(st, earth, gully_s, end_s, LEFT)
	# Its bed, between its walls: since 16 Dec 2026 its own grey-beige (BED_MID), lighter down the middle, coming from
	# the trodden track's colours over its first BED_FADE; its stones on it, lighter than it.
	_bed(earth, _line_part(gully_s, end_s), -HALF, HALF, BED_MID, BED_EDGE, track_middle, track_edge)
	_bed_stones(st, gully_s, end_s)
	# Along the gully's banks, both sides: roots in a cut face, boulders at its foot and bushes and rocks on its top;
	# boulders along a low side's line, bushes and rocks behind them. None where the stone lies across it.
	for side: float in [-1.0, 1.0]:
		_dress_bank(st, bushes, side)


## The squeeze across the gully at `trunk_s` (since 16 Dec 2026 a slab of rock across two boulders; till then a fallen
## trunk, grey, its root plate over the east bank): the slab's underside SQUEEZE over its floor at the gap, following the
## floor's lean across (`trunk_under`), exactly, so what clears the log clears it; its top faceted, SLAB_THICK thick
## give or take. A boulder under each end, either side of the gap, no nearer the middle than half the gap and SLAB_CLEAR
## more, its top in the slab. In the forest's rock grey, into `st` (the gully's mesh, which the night turns).
func _build_squeeze(st: SurfaceTool) -> void:
	var right := _trunk_right
	var along := Vector2(right.y, -right.x)
	# The two boulders: in the barriers' place either side of the gap, which stay as solid as they were.
	for side: float in [-1.0, 1.0]:
		var r := Vector3(BOULDER.x, 0.0, BOULDER.y) * 0.5
		var out := GAP * 0.5 + SLAB_CLEAR + r.x * 1.1
		var at := gap_at + right * side * out + along * _look.randf_range(-0.06, 0.06)
		var ground := height(at)
		r.y = (_slab_under(at, side * out) - ground + 0.13) / 1.6
		var base := _look_vary(ROCK, 0.05)
		LowPoly.add_icosphere(st, Vector3(at.x, ground - 0.05 + 0.6 * r.y, at.y), r, 1, 0.1, _look.randi(),
			func(n: Vector3) -> Color: return base.lightened(maxf(n.y, 0.0) * 0.06), -0.6)
	# The slab: its outline a squarish ring round the gap, its underside on `trunk_under`, its top raised and drawn in a
	# little at its edges, and higher in the middle.
	var count := 10
	var unders: Array[Vector3] = []
	var tops: Array[Vector3] = []
	var phase := _look.randf() * TAU
	for k in count:
		var turn := phase + TAU * k / count + _look.randf_range(-0.12, 0.12)
		var c := cos(turn)
		var s := sin(turn)
		var f := _look.randf_range(0.9, 1.03)
		var o := Vector2(signf(c) * sqrt(absf(c)) * SLAB_REACH, signf(s) * sqrt(absf(s)) * SLAB_DEPTH * 0.5) * f
		var p := gap_at + right * o.x + along * o.y
		var q := gap_at + right * o.x * 0.94 + along * o.y * 0.85
		unders.append(Vector3(p.x, _slab_under(p, o.x), p.y))
		tops.append(Vector3(q.x, _slab_under(q, o.x * 0.94) + SLAB_THICK * _look.randf_range(0.8, 1.1), q.y))
	# Small rocks wedged at the boulders' outer feet, clear of the gap.
	for side: float in [-1.0, 1.0]:
		for k in _look.randi_range(1, 2):
			var at := gap_at + right * side * _look.randf_range(1.3, 1.45) + along * _look.randf_range(-0.5, 0.5)
			var size := _look.randf_range(0.2, 0.32)
			_stone(st, at, Vector3(size, size * 0.6, size * 0.85))
	var under_mid := Vector3(gap_at.x, trunk_under(gap_at), gap_at.y)
	var top_mid := under_mid + Vector3.UP * SLAB_THICK * 1.2
	var inside := under_mid + Vector3.UP * SLAB_THICK * 0.5
	for k in count:
		var n := (k + 1) % count
		LowPoly.add_tri(st, under_mid, unders[k], unders[n], top_mid, _look_vary(ROCK, 0.04))
		LowPoly.add_tri(st, unders[k], unders[n], tops[n], inside, _look_vary(ROCK, 0.05))
		LowPoly.add_tri(st, unders[k], tops[n], tops[k], inside, _look_vary(ROCK, 0.05))
		LowPoly.add_tri(st, top_mid, tops[n], tops[k], under_mid, _look_vary(ROCK, 0.04).lightened(0.04))
	_solid(squeeze, _at(trunk_s, -GAP * 0.5), _at(trunk_s, GAP * 0.5), 0.0)
	_solid(barrier, _at(trunk_s, -HALF - 0.06), _at(trunk_s, -GAP * 0.5), 0.0)
	_solid(barrier, _at(trunk_s, GAP * 0.5), _at(trunk_s, HALF + 0.06), 0.0)


## The slab's underside over `p`, `across` metres to the right of the gully's middle: on `trunk_under`, rising SLAB_TILT
## from past the gap to its east end; over the gap and a little either side, never less than SQUEEZE over the ground
## under it, so where the floor rises along the gully under its depth, it still clears what clears the gap's middle.
func _slab_under(p: Vector2, across: float) -> float:
	var tilt := SLAB_TILT * smoothstep(GAP * 0.5, SLAB_REACH, across * -LEFT)
	if absf(across) > GAP * 0.5 + 0.15:
		return trunk_under(p) + tilt
	return maxf(trunk_under(p), height(p) + SQUEEZE) + tilt


## The lip: its edge's collider across the gully's mouth (EDGE_LAYER), from the bank's top to SOLID_TALL over it; the
## bank's face and the verge in grey, all along the forest's east edge, as low over the ground as the stream's lowest
## ribbon is, so the stream and the path show over them.
func _build_lip(st: SurfaceTool) -> void:
	var a := END - _end_right * (HALF + 0.15)
	var b := END + _end_right * (HALF + 0.15)
	_solid(edge, a - _end_dir * 0.06, b - _end_dir * 0.06, 0.0)
	var top := -FALL
	var foot := -FALL - BANK
	var z0 := -80.0
	var z1 := 54.0
	var x0 := LIP
	var x1 := LIP + BANK_FACE
	var x2 := LIP + BANK_FACE + VERGE
	var lift := 0.003
	var face_up := Vector3(BANK, BANK_FACE, 0.0).normalized() * lift
	var below := Vector3(x0, foot - 1.0, (z0 + z1) * 0.5)
	LowPoly.add_tri(st, Vector3(x0, top, z0) + face_up, Vector3(x1, foot, z0) + face_up,
		Vector3(x1, foot, z1) + face_up, below, GREY_FACE)
	LowPoly.add_tri(st, Vector3(x0, top, z0) + face_up, Vector3(x1, foot, z1) + face_up,
		Vector3(x0, top, z1) + face_up, below, GREY_FACE)
	var under := Vector3((x1 + x2) * 0.5, foot - 1.0, (z0 + z1) * 0.5)
	LowPoly.add_tri(st, Vector3(x1, foot + lift, z0), Vector3(x2, foot + lift, z0), Vector3(x2, foot + lift, z1),
		under, GREY_VERGE)
	LowPoly.add_tri(st, Vector3(x1, foot + lift, z0), Vector3(x2, foot + lift, z1), Vector3(x1, foot + lift, z1),
		under, GREY_VERGE)


## The road past the verge (since 16 Dec 2026, step 3): its asphalt, ROAD wide from `road_x`, as long as the verge, each
## lane a shade lighter down its middle; a dashed line down its middle, and a solid line along each edge, EDGE_IN in.
## Each a flat strip a few millimetres over the one under it, so none fights another for the same depth.
func _build_road(st: SurfaceTool) -> void:
	draw_road(st, road_x(), road_y(), ROAD_Z.x, ROAD_Z.y)


## A road `wide` across from x `x0`, at height `y`, from z `z0` to `z1`, north to south: its asphalt, each lane's worn
## middle, its edge lines and its dashed middle line. Since 17 Dec 2026 static, so Level 2's highway and frontage road
## (city.gd) are drawn by the same code as Level 1's road (CHANGE-BRIEF.md, "Level 2, the city").
static func draw_road(st: SurfaceTool, x0: float, y: float, z0: float, z1: float, wide := ROAD) -> void:
	flat_strip(st, x0, x0 + wide, z0, z1, y + 0.004, ASPHALT)
	for lane_mid: float in [x0 + wide * 0.25, x0 + wide * 0.75]:
		flat_strip(st, lane_mid - 0.9, lane_mid + 0.9, z0, z1, y + 0.006, ASPHALT_WORN)
	for edge_x: float in [x0 + EDGE_IN, x0 + wide - EDGE_IN]:
		flat_strip(st, edge_x - LINE * 0.5, edge_x + LINE * 0.5, z0, z1, y + 0.008, ROAD_WHITE)
	var mid := x0 + wide * 0.5
	var z := z0
	while z < z1:
		flat_strip(st, mid - LINE * 0.5, mid + LINE * 0.5, z, minf(z + DASH, z1), y + 0.008, ROAD_WHITE)
		z += DASH + DASH_GAP


## A flat strip, facing up, from x `x0` to `x1` and z `z0` to `z1`, at height `y`.
static func flat_strip(st: SurfaceTool, x0: float, x1: float, z0: float, z1: float, y: float, color: Color) -> void:
	var under := Vector3((x0 + x1) * 0.5, y - 1.0, (z0 + z1) * 0.5)
	LowPoly.add_tri(st, Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), under, color)
	LowPoly.add_tri(st, Vector3(x0, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), under, color)


# --- The fences ---------------------------------------------------------------------------------------------

## A plank fence along `points`: posts every about POST_EVERY metres along it (at each of its corners too), three
## boards between each two, and a collider along each bay. A bay the forest's `path` crosses is a shut field gate.
## Posts at `tall` (indices into `points`) are gateposts.
func _fence(st: SurfaceTool, points: PackedVector2Array, path: PackedVector2Array, tall: Array) -> void:
	# Posts along it: at each corner sharper than 25 degrees, and evenly between.
	var posts := PackedVector2Array([points[0]])
	var tall_posts := {}
	if 0 in tall:
		tall_posts[0] = true
	var run := PackedVector2Array([points[0]])
	for i in range(1, points.size()):
		run.append(points[i])
		var corner := i == points.size() - 1
		if not corner:
			var a := (points[i] - points[i - 1]).normalized()
			var b := (points[i + 1] - points[i]).normalized()
			corner = absf(a.angle_to(b)) > deg_to_rad(25.0)
		if corner:
			var length := 0.0
			for k in range(1, run.size()):
				length += run[k].distance_to(run[k - 1])
			var bays := maxi(1, int(round(length / POST_EVERY)))
			for b in range(1, bays + 1):
				posts.append(_along(run, length * b / bays))
			if i in tall:
				tall_posts[posts.size() - 1] = true
			run = PackedVector2Array([points[i]])
	for i in posts.size():
		_post(st, posts[i], GATEPOST if tall_posts.has(i) else POST)
	for i in posts.size() - 1:
		var a := posts[i]
		var b := posts[i + 1]
		if _crosses(a, b, path):
			_shut_gate(st, a, b)
		else:
			_boards(st, a, b)
		_solid(barrier, a, b)


func _post(st: SurfaceTool, at: Vector2, size: Vector3) -> void:
	var lean := Basis(Vector3.RIGHT, _rng.randf_range(-0.03, 0.03)) * Basis(Vector3.FORWARD, _rng.randf_range(-0.03, 0.03))
	var xform := Transform3D(Basis(Vector3.UP, _rng.randf() * TAU) * lean, _v3(at, size.y * 0.5))
	LowPoly.add_box(st, xform, size, _vary(PLANK.darkened(0.18), 0.05))


## Three boards from post `a` to post `b`, each a little off true.
func _boards(st: SurfaceTool, a: Vector2, b: Vector2) -> void:
	for y: float in BOARDS:
		_board(st, a, b, y + _rng.randf_range(-0.015, 0.015), _rng.randf_range(-0.025, 0.025))


## A board from over `a` to over `b`, `y` up, tilted `tilt` and along the ground's fall between them.
func _board(st: SurfaceTool, a: Vector2, b: Vector2, y: float, tilt: float, color := Color()) -> void:
	var d := b - a
	var fall := atan2(height(b) - height(a), d.length())
	var mid := (a + b) * 0.5
	var xform := Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)) * Basis(Vector3.BACK, tilt + fall),
		Vector3(mid.x, y + (height(a) + height(b)) * 0.5, mid.y))
	LowPoly.add_box(st, xform, Vector3(d.length() + 0.06, BOARD.x, BOARD.y),
		color if color != Color() else _vary(PLANK, 0.06))


## A shut field gate between posts `a` and `b`, where the forest's path meets a fence: a top and a bottom bar, two
## between, and a brace from the bottom of one end to the top of the other.
func _shut_gate(st: SurfaceTool, a: Vector2, b: Vector2) -> void:
	gates += 1
	var color := _vary(PLANK.lightened(0.08), 0.03)
	for y: float in [0.16, 0.4, 0.62, 0.84]:
		_board(st, a + (b - a) * 0.03, b - (b - a) * 0.03, y, 0.0, color)
	var d := b - a
	var length := d.length() * 0.94
	var rise := 0.84 - 0.16
	var brace := Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)) * Basis(Vector3.BACK, atan2(rise, length)),
		_v3((a + b) * 0.5, 0.5))
	LowPoly.add_box(st, brace, Vector3(sqrt(length * length + rise * rise), 0.09, 0.03), color)


## A collider from `a` to `b` on `body`, SOLID_TALL over the ground and SOLID_THICK thick, reaching a little past each
## end so the bays meet (none past them for the gap, so it's no wider than its opening). Where the ground falls under
## it, from 0.3 m under its lower end to SOLID_TALL over its higher, so nothing gets under or over it; on flat ground
## exactly as the lane's were.
func _solid(body: StaticBody3D, a: Vector2, b: Vector2, past := 0.06) -> void:
	var d := b - a
	var low := minf(height(a), height(b))
	if low < 0.0:
		low -= 0.3
	var high := maxf(height(a), height(b)) + SOLID_TALL
	var mid := (a + b) * 0.5
	var box := BoxShape3D.new()
	box.size = Vector3(d.length() + past * 2.0, high - low, SOLID_THICK)
	var col := CollisionShape3D.new()
	col.shape = box
	col.transform = Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3(mid.x, (low + high) * 0.5, mid.y))
	body.add_child(col)


## A wall of the run's along `points`, as solid as its fences, a collider every about WALL_EVERY metres.
func _wall(points: PackedVector2Array) -> void:
	var length := 0.0
	for i in range(1, points.size()):
		length += points[i].distance_to(points[i - 1])
	var count := maxi(1, int(round(length / WALL_EVERY)))
	var from := points[0]
	for k in range(1, count + 1):
		var to := _along(points, length * k / count)
		_solid(barrier, from, to)
		from = to


# --- Grey shapes (phase 1; since 15 Dec 2026 the trunk's, its ridges and strips gone with the gully's grey) ------------

## A log from `a` to `b`, `r` round, eight-sided.
func _log(st: SurfaceTool, a: Vector3, b: Vector3, r: float, color: Color) -> void:
	var axis := (b - a).normalized()
	var side := axis.cross(Vector3.UP).normalized()
	var up := side.cross(axis).normalized()
	var ring_a: Array[Vector3] = []
	var ring_b: Array[Vector3] = []
	for k in 8:
		var turn := TAU * k / 8.0
		var out := (side * cos(turn) + up * sin(turn)) * r
		ring_a.append(a + out)
		ring_b.append(b + out)
	var middle := (a + b) * 0.5
	for k in 8:
		var n := (k + 1) % 8
		var shade := color.lightened(0.06) if k < 4 else color
		LowPoly.add_tri(st, ring_a[k], ring_b[k], ring_b[n], middle, shade)
		LowPoly.add_tri(st, ring_a[k], ring_b[n], ring_a[n], middle, shade)
	for k in range(1, 7):
		LowPoly.add_tri(st, ring_a[0], ring_a[k], ring_a[k + 1], middle, color.lightened(0.15))
		LowPoly.add_tri(st, ring_b[0], ring_b[k], ring_b[k + 1], middle, color.lightened(0.15))


static func _middle(points: Array) -> Vector3:
	var sum := Vector3.ZERO
	for p: Vector3 in points:
		sum += p
	return sum / points.size()


# --- Its look (phase 2, since 15 Dec 2026) -------------------------------------------------------------------------

## An earthy ridge along `points`, on the ground's height at each of its corners: each corner of its shape across
## (`shape`, each point [out to the right of the way they run, up]) wandering out and up by up to its `wander`, and each
## face between two of them in its colour of `colors`, each of its two triangles a little varied, so it's faceted.
## Closed at both ends in `cap`. (Phase 1's grey ridges were these without the wander, in one grey.) Since 16 Dec 2026
## only the way round's low rises.
func _earth_ridge(st: SurfaceTool, points: PackedVector2Array, shape: Array, wander: Array, colors: Array,
		cap: Color) -> void:
	var rings: Array = []
	for i in points.size():
		var d := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var right := Vector2(-d.y, d.x)
		var ring: Array[Vector3] = []
		for j in shape.size():
			var q: Vector2 = shape[j]
			var w: Vector2 = wander[j]
			ring.append(_v3(points[i] + right * (q.x + _look.randf_range(-w.x, w.x)), q.y + _look.randf_range(-w.y, w.y)))
		rings.append(ring)
	for i in rings.size() - 1:
		var r0: Array[Vector3] = rings[i]
		var r1: Array[Vector3] = rings[i + 1]
		var inside := _middle(r0 + r1)
		for j in r0.size() - 1:
			LowPoly.add_tri(st, r0[j], r0[j + 1], r1[j + 1], inside, _look_vary(colors[j], 0.05))
			LowPoly.add_tri(st, r0[j], r1[j + 1], r1[j], inside, _look_vary(colors[j], 0.05))
	for k: int in [0, rings.size() - 1]:
		var ring: Array[Vector3] = rings[k]
		var inside := _middle(rings[1 if k == 0 else rings.size() - 2])
		for j in range(1, ring.size() - 1):
			LowPoly.add_tri(st, ring[0], ring[j], ring[j + 1], inside, _look_vary(cap, 0.03))


## `shape` (as `_earth_ridge` takes it) on `side`: its outs times `side` (1, the right; -1, the left).
static func _sided(shape: Array, side: float) -> Array:
	return shape.map(func(q: Vector2) -> Vector2: return Vector2(q.x * side, q.y))


## `points` again, evenly about every `step` metres along them, both ends kept.
static func _resample(points: PackedVector2Array, step: float) -> PackedVector2Array:
	var length := 0.0
	for i in range(1, points.size()):
		length += points[i].distance_to(points[i - 1])
	var count := maxi(1, int(round(length / step)))
	var out := PackedVector2Array()
	for k in count + 1:
		out.append(_along(points, length * k / count))
	return out


## A creek's bed along `points`, from `o0` to `o1` out to their right, a little over the ground, in pieces of about half
## a metre each way so it lies on the slope: `middle` down its middle (o 0), going to `edge` toward the gully's walls,
## each triangle a little varied. Given `from_middle` and `from_edge` (since 16 Dec 2026), its first BED_FADE metres go
## from those to its own.
func _bed(st: SurfaceTool, points: PackedVector2Array, o0: float, o1: float, middle: Color, edge: Color,
		from_middle := Color(0, 0, 0, 0), from_edge := Color(0, 0, 0, 0)) -> void:
	var bands := maxi(1, int(ceil(absf(o1 - o0) / 0.5)))
	var s := 0.0
	for i in points.size() - 1:
		var da := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var db := (points[mini(i + 2, points.size() - 1)] - points[i]).normalized()
		var ra := Vector2(-da.y, da.x)
		var rb := Vector2(-db.y, db.x)
		var step := points[i].distance_to(points[i + 1])
		var mid := middle
		var rim := edge
		if from_middle.a > 0.0:
			var w := smoothstep(0.0, BED_FADE, s + step * 0.5)
			mid = from_middle.lerp(middle, w)
			rim = from_edge.lerp(edge, w)
		s += step
		for k in bands:
			var oa := lerpf(o0, o1, float(k) / bands)
			var ob := lerpf(o0, o1, float(k + 1) / bands)
			var c := mid.lerp(rim, smoothstep(0.25, 1.0, absf(oa + ob) * 0.5 / HALF))
			var p0 := _v3(points[i] + ra * oa, 0.012)
			var p1 := _v3(points[i + 1] + rb * oa, 0.012)
			var p2 := _v3(points[i + 1] + rb * ob, 0.012)
			var p3 := _v3(points[i] + ra * ob, 0.012)
			var below := (p0 + p2) * 0.5 - Vector3.UP
			LowPoly.add_tri(st, p0, p1, p2, below, _look_vary(c, 0.03))
			LowPoly.add_tri(st, p0, p2, p3, below, _look_vary(c, 0.03))


## Stones over its bed, from `s0` to `s1` metres along its middle, BED_STONES a metre: flat, most of them small, none
## more than 0.11 m high, so his running over them reads.
func _bed_stones(st: SurfaceTool, s0: float, s1: float) -> void:
	for k in int((s1 - s0) * BED_STONES):
		var at := _at(_look.randf_range(s0, s1), _look.randf_range(-HALF + 0.12, HALF - 0.12))
		var size := lerpf(0.05, 0.24, pow(_look.randf(), 2.0))
		_stone(st, at, Vector3(size, size * _look.randf_range(0.3, 0.45), size * _look.randf_range(0.65, 1.0)), 0.0,
			ROCK.lightened(0.06))


## A low-poly stone `size` across (x, up, z) at `at`, its foot `up` over the ground there, pressed flat underneath, in
## `tone` (the forest's rock grey), lighter on its top.
func _stone(st: SurfaceTool, at: Vector2, size: Vector3, up := 0.0, tone := ROCK) -> void:
	var r := size * 0.5
	var base := _look_vary(tone, 0.06)
	LowPoly.add_icosphere(st, _v3(at, up + r.y * 0.25), r, 0, 0.22, _look.randi(),
		func(n: Vector3) -> Color: return base.lightened(maxf(n.y, 0.0) * 0.08), -0.3)


## A bank of the gully on `side` (1, its right; -1, its left), from `s0` to `s1` metres along its middle (since 16 Dec
## 2026): cut where the camera sees its face, low where it's between the camera and the bed, turning from one to the
## other between (`_cut`). Its rings of corners every about FACET along it, each corner wandering by CUT_JITTER or
## LOW_JITTER; each face its colour, a little varied, its earth into `earth` and its grass into `st`, and each quad split
## along one diagonal or the other at random, so its facets don't line up. Round the bend, where it's partly cut, each
## face is earth or grass at random, as likely earth as it's cut. Closed at both ends.
func _gully_bank(st: SurfaceTool, earth: SurfaceTool, s0: float, s1: float, side: float) -> void:
	var count := maxi(1, int(round((s1 - s0) / FACET)))
	var rings: Array = []
	var cuts: Array[float] = []
	for i in count + 1:
		var s := lerpf(s0, s1, float(i) / count)
		var p := _at(s)
		var d := _way(s)
		var right := Vector2(-d.y, d.x) * side
		var cut := _cut(s, side)
		var ring: Array[Vector3] = []
		for j in CUT_SHAPE.size():
			var q := _bank_corner(j, cut, p)
			var w: Vector3 = (LOW_JITTER[j] as Vector3).lerp(CUT_JITTER[j], cut)
			var at := p + right * (HALF + q.x + _look.randf_range(-w.x, w.x)) + d * _look.randf_range(-w.z, w.z)
			ring.append(_v3(at, q.y + _look.randf_range(-w.y, w.y)))
		rings.append(ring)
		cuts.append(cut)
	for i in count:
		var r0: Array[Vector3] = rings[i]
		var r1: Array[Vector3] = rings[i + 1]
		var inside := _middle(r0 + r1)
		var cut := (cuts[i] + cuts[i + 1]) * 0.5
		for j in r0.size() - 1:
			var cut_face := _look.randf() < cut
			var to := earth if (CUT_EARTH[j] if cut_face else LOW_EARTH[j]) else st
			var color: Color = CUT_COLORS[j] if cut_face else LOW_COLORS[j]
			var amount := 0.07 if to == earth else 0.03
			if _look.randf() < 0.5:
				LowPoly.add_tri(to, r0[j], r0[j + 1], r1[j + 1], inside, _look_vary(color, amount))
				LowPoly.add_tri(to, r0[j], r1[j + 1], r1[j], inside, _look_vary(color, amount))
			else:
				LowPoly.add_tri(to, r0[j], r0[j + 1], r1[j], inside, _look_vary(color, amount))
				LowPoly.add_tri(to, r0[j + 1], r1[j + 1], r1[j], inside, _look_vary(color, amount))
	for k: int in [0, rings.size() - 1]:
		var ring: Array[Vector3] = rings[k]
		var inside := _middle(rings[1 if k == 0 else rings.size() - 2])
		var to := earth if cuts[k] >= 0.5 else st
		var color := CUT_FOOT if cuts[k] >= 0.5 else GRASS_EDGE
		for j in range(1, ring.size() - 1):
			LowPoly.add_tri(to, ring[0], ring[j], ring[j + 1], inside, _look_vary(color, 0.03))


## The way the gully's middle runs, `s` metres along it.
func _way(s: float) -> Vector2:
	return (_at(s + 0.3) - _at(s - 0.3)).normalized()


## How cut the gully's bank on `side` is, `s` metres along (0, low; 1, cut): by how far its face, looking into the
## gully, looks toward the camera (VIEW), from CUT_FROM to CUT_TO.
func _cut(s: float, side: float) -> float:
	var d := _way(s)
	return smoothstep(CUT_FROM, CUT_TO, Vector2(d.y, -d.x).dot(VIEW) * side)


## How high the cut bank and the low side stand at `p` (x: cut, y: low), each wandering along the gully with where it
## is, the same every time.
static func _bank_highs(p: Vector2) -> Vector2:
	var cut := CUT_HIGH + CUT_WANDER * (0.6 * sin(p.x * 0.9 + p.y * 0.45 + 1.3) + 0.4 * sin(p.x * 0.31 - p.y * 1.1 + 4.2))
	var low := LOW_HIGH + LOW_WANDER * sin(p.x * 1.3 + p.y * 0.7 + 0.5)
	return Vector2(cut, low)


## Corner `j` of a bank's shape across, `cut` of the way from the low side's to the cut bank's, at `p` on the gully's
## middle: out past the wall's line, and up (m), before it wanders.
static func _bank_corner(j: int, cut: float, p: Vector2) -> Vector2:
	var highs := _bank_highs(p)
	var c: Vector2 = CUT_SHAPE[j]
	var l: Vector2 = LOW_SHAPE[j]
	var end := j == 0 or j == CUT_SHAPE.size() - 1
	var cy := c.y if end else c.y * highs.x
	var ly := l.y if end else l.y * highs.y
	return Vector2(lerpf(l.x, c.x, cut), lerpf(ly, cy, cut))


## How high the gully's bank on `side` is (m over the ground), `s` metres along and `out` metres past its wall's line,
## on its top and behind (out from its lip on), as its shape across has it before it wanders.
func _bank_y(s: float, side: float, out: float) -> float:
	var p := _at(s)
	var cut := _cut(s, side)
	var prev := _bank_corner(4, cut, p)
	if out <= prev.x:
		return prev.y
	for j in range(5, CUT_SHAPE.size()):
		var q := _bank_corner(j, cut, p)
		if out <= q.x:
			return lerpf(prev.y, q.y, inverse_lerp(prev.x, q.x, out))
		prev = q
	return -0.05


## How far out from the gully's middle a cut face `high` metres high is, `y` metres up it (before its corners wander).
static func _face_out(y: float, high: float) -> float:
	var prev: Vector2 = CUT_SHAPE[0]
	for j in range(1, 4):
		var corner: Vector2 = CUT_SHAPE[j]
		var q := Vector2(corner.x, corner.y * high)
		if y <= q.y:
			return HALF + lerpf(prev.x, q.x, inverse_lerp(prev.y, q.y, y))
		prev = q
	return HALF + prev.x


## Along the gully's own bank on `side` (1, its right; -1, its left): where it's cut, roots in its face, boulders at its
## foot, and bushes (into `bushes`) and rocks on its top, each every so many metres (ROOTS_EVERY, BOULDERS_EVERY,
## TOPS_EVERY); where it's low (since 16 Dec 2026), boulders along its line every LOW_BOULDERS_EVERY, and bushes, fewer
## and smaller, and rocks behind them. None by the stone. (Till 16 Dec 2026 none on the way round's side in its gaps.)
func _dress_bank(st: SurfaceTool, bushes: SurfaceTool, side: float) -> void:
	var s := gully_s + _look.randf_range(0.6, ROOTS_EVERY.y)
	while s < end_s - 0.6:
		if _bank_free(s, 0.5) and _cut(s, side) > 0.85:
			_root(st, s, side)
		s += _look.randf_range(ROOTS_EVERY.x, ROOTS_EVERY.y)
	s = gully_s + _look.randf_range(0.3, 1.0)
	while s < end_s - 0.4:
		var low := _cut(s, side) < 0.5
		if _bank_free(s, 0.4):
			if low:
				var size := _look.randf_range(LOW_BOULDER.x, LOW_BOULDER.y)
				_stone(st, _at(s, side * (HALF + size * 0.3)), Vector3(size, size * _look.randf_range(0.55, 0.75),
					size * _look.randf_range(0.8, 1.1)))
			else:
				var size := _look.randf_range(0.2, 0.4)
				_stone(st, _at(s, side * (HALF + 0.08)), Vector3(size, size * _look.randf_range(0.45, 0.65),
					size * _look.randf_range(0.8, 1.1)))
		var every := LOW_BOULDERS_EVERY if low else BOULDERS_EVERY
		s += _look.randf_range(every.x, every.y)
	s = gully_s + _look.randf_range(0.5, TOPS_EVERY.y)
	while s < end_s - 0.5:
		if _bank_free(s, 0.7):
			var low := _cut(s, side) < 0.5
			var out := _look.randf_range(1.0, 1.5) if low else _look.randf_range(0.45, 1.3)
			var at := _at(s, side * (HALF + out))
			var y := _bank_y(s, side, out)
			if _look.randf() < (0.4 if low else 0.6):
				_bush(bushes, at, y, _look.randf_range(0.4, 0.65) if low else _look.randf_range(0.5, 0.8))
			else:
				var size := _look.randf_range(0.3, 0.6)
				_stone(st, at, Vector3(size, size * 0.6, size * 0.85), y - 0.04)
		s += _look.randf_range(TOPS_EVERY.x, TOPS_EVERY.y)


## True if a bank's dressing may go `s` metres along the gully, `margin` (m) clear: within it, and clear of the stone.
## (Till 16 Dec 2026 also clear of the way round's gaps on its side; its rocks were `_round_rocks`.)
func _bank_free(s: float, margin: float) -> bool:
	return s >= gully_s + margin and s <= end_s - margin and absf(s - trunk_s) >= 1.0 + margin


## A root in the gully's cut face on `side`, `s` metres along: from under its top edge down the face, wandering along
## it as it goes and tapering, with a branch or two, a little proud of the face.
func _root(st: SurfaceTool, s: float, side: float) -> void:
	var high := _bank_highs(_at(s)).x
	var ys := [high * 0.94 - 0.04, high * 0.68, high * 0.44, high * 0.22]
	var points: Array[Vector3] = []
	var at_s := s
	for y: float in ys:
		points.append(_v3(_at(at_s, side * (_face_out(y, high) - 0.025)), y))
		at_s += _look.randf_range(-0.28, 0.28)
	for k in points.size() - 1:
		_log(st, points[k], points[k + 1], lerpf(0.045, 0.02, float(k) / (points.size() - 2)), _look_vary(BARK, 0.06))
	for k: int in [1, 2]:
		if _look.randf() < 0.75:
			var way := 1.0 if _look.randf() < 0.5 else -1.0
			var y_end := maxf(float(ys[k]) - _look.randf_range(0.18, 0.3), 0.08)
			var end := _v3(_at(s + way * _look.randf_range(0.25, 0.45), side * (_face_out(y_end, high) - 0.02)), y_end)
			_log(st, points[k], end, 0.02, _look_vary(BARK, 0.06))


## A bush as the forest's are (forest.gd `_bush_mesh`): three to five low-poly balls, `scale` of its size, at `at`, its
## foot `up` over the ground there.
func _bush(st: SurfaceTool, at: Vector2, up: float, scale: float) -> void:
	var base := _v3(at, up - 0.05)
	var count := _look.randi_range(3, 5)
	for k in count:
		var turn := TAU * k / count + _look.randf_range(-0.4, 0.4)
		var d := 0.0 if k == 0 else _look.randf_range(0.35, 0.6)
		var r := (_look.randf_range(0.42, 0.58) if k == 0 else _look.randf_range(0.32, 0.46)) * scale
		var c := _look_vary(BUSH, 0.04)
		LowPoly.add_icosphere(st, base + Vector3(cos(turn) * d * scale, r * 0.72, sin(turn) * d * scale),
			Vector3(r, r * 0.85, r), 1, 0.16, _look.randi(), func(_n: Vector3) -> Color: return c)


func _look_vary(color: Color, amount: float) -> Color:
	return color.lightened(_look.randf_range(0.0, amount)) if _look.randf() < 0.5 \
		else color.darkened(_look.randf_range(0.0, amount))


# --- Its ground ----------------------------------------------------------------------------------------------

## A trodden strip along `points`, `half` either way give or take `wobble`, `y` up.
func _ribbon(st: SurfaceTool, points: PackedVector2Array, half: float, wobble: float, y: float, color: Color) -> void:
	var phase := _rng.randf() * TAU
	var lefts: Array[Vector3] = []
	var rights: Array[Vector3] = []
	var s := 0.0
	for i in points.size():
		if i > 0:
			s += points[i].distance_to(points[i - 1])
		var d := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-d.y, d.x)
		var wl := half + wobble * (sin(s * 0.8 + phase) * 0.6 + sin(s * 2.3 + phase * 1.7) * 0.4)
		var wr := half + wobble * (sin(s * 0.7 + phase * 2.3) * 0.6 + sin(s * 1.9 + phase * 0.6) * 0.4)
		lefts.append(_v3(points[i] + side * wl, y))
		rights.append(_v3(points[i] - side * wr, y))
	for i in points.size() - 1:
		var c := _vary(color, 0.02)
		var below := (lefts[i] + rights[i]) * 0.5 - Vector3.UP
		LowPoly.add_tri(st, lefts[i], rights[i], rights[i + 1], below, c)
		LowPoly.add_tri(st, lefts[i], rights[i + 1], lefts[i + 1], below, c)


# --- Geometry -----------------------------------------------------------------------------------------------

## `points` moved `side` (1: to the right of the way they run, -1: the left) by `half.call(s, rest)`, where `s` is
## how far along them and `rest` how far from their end.
func _offset(points: PackedVector2Array, side: float, half: Callable) -> PackedVector2Array:
	var length := 0.0
	for i in range(1, points.size()):
		length += points[i].distance_to(points[i - 1])
	var out := PackedVector2Array()
	var s := 0.0
	for i in points.size():
		if i > 0:
			s += points[i].distance_to(points[i - 1])
		var d := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		out.append(points[i] + Vector2(-d.y, d.x) * side * half.call(s, length - s))
	return out


## The point `o` metres to the right of its middle (to its left if less than 0), `s` metres along it from the mouth.
func _at(s: float, o := 0.0) -> Vector2:
	var i := clampi(_index_at(s), 0, line.size() - 2)
	var f := clampf((s - along[i]) / maxf(along[i + 1] - along[i], 0.0001), 0.0, 1.0)
	var d := _dirs[i].lerp(_dirs[i + 1], f).normalized()
	return line[i].lerp(line[i + 1], f) + Vector2(-d.y, d.x) * o


## Point `i` of its middle, `o` metres to its right.
func _off(i: int, o: float) -> Vector2:
	return line[i] + Vector2(-_dirs[i].y, _dirs[i].x) * o


## Its middle from `s0` to `s1` metres along it, `o` to its right: its own points between, and the two ends.
func _line_part(s0: float, s1: float, o := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array([_at(s0, o)])
	for i in line.size():
		if along[i] > s0 + 0.05 and along[i] < s1 - 0.05:
			out.append(_off(i, o))
	out.append(_at(s1, o))
	return out


## Its middle from `s0` to `s1` metres along it.
func _part(s0: float, s1: float) -> PackedVector2Array:
	return _line_part(s0, s1)


## The point of its middle at or before `s` metres along it.
func _index_at(s: float) -> int:
	var lo := 0
	var hi := along.size() - 1
	while lo < hi:
		var mid := (lo + hi + 1) / 2
		if along[mid] <= s:
			lo = mid
		else:
			hi = mid - 1
	return lo


## The point of its middle nearest `p`.
func _nearest(p: Vector2) -> int:
	var nearest := 0
	for i in line.size():
		if line[i].distance_to(p) < line[nearest].distance_to(p):
			nearest = i
	return nearest


func _dedupe(points: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		if out.is_empty() or out[-1].distance_to(p) > 0.05:
			out.append(p)
	return out


## The point `s` metres along `points`.
static func _along(points: PackedVector2Array, s: float) -> Vector2:
	var run := 0.0
	for i in range(1, points.size()):
		var seg := points[i].distance_to(points[i - 1])
		if run + seg >= s and seg > 0.0:
			return points[i - 1].lerp(points[i], (s - run) / seg)
		run += seg
	return points[-1]


## True if the bay from `a` to `b` crosses `path`.
static func _crosses(a: Vector2, b: Vector2, path: PackedVector2Array) -> bool:
	for i in range(1, path.size()):
		if Geometry2D.segment_intersects_segment(a, b, path[i - 1], path[i]) != null:
			return true
	return false


func _find_bounds() -> void:
	_box = Rect2(MOUTH, Vector2.ZERO)
	for p in line:
		_box = _box.expand(p)
	_box = _box.grow(HALF + BANK_SHAPE[2])


func _mark(p: Vector2, reach: float) -> void:
	var cells := int(ceil(reach / CELL))
	var c := Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL)))
	for dx in range(-cells, cells + 1):
		for dy in range(-cells, cells + 1):
			var k := c + Vector2i(dx, dy)
			if ((Vector2(k) + Vector2(0.5, 0.5)) * CELL).distance_to(p) < reach:
				_cells[k] = true


static func _line_dist(p: Vector2, points: PackedVector2Array) -> float:
	var best := INF
	for i in range(1, points.size()):
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, points[i - 1], points[i])))
	return best


static func _quad(faces: PackedVector3Array, a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	_tri(faces, a, b, c)
	_tri(faces, a, c, d)


## One triangle of ground, wound as campsite.gd's own ground for the walkways is (its turn from b to c, seen from a,
## negative about y), so the bake takes it as walkable.
static func _tri(faces: PackedVector3Array, a: Vector2, b: Vector2, c: Vector2) -> void:
	var u := b - a
	var v := c - a
	if u.y * v.x - u.x * v.y > 0.0:
		var swap := b
		b = c
		c = swap
	faces.append_array(PackedVector3Array([_v3(a), _v3(b), _v3(c)]))


## A Catmull-Rom curve through `points`, every about `step` metres (forest.gd `_spline`'s kind).
static func _spline(points: Array, step := 0.35) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := points.size()
	for i in n - 1:
		var p0: Vector2 = points[maxi(i - 1, 0)]
		var p1: Vector2 = points[i]
		var p2: Vector2 = points[i + 1]
		var p3: Vector2 = points[mini(i + 2, n - 1)]
		var count := maxi(1, int(ceil(p1.distance_to(p2) / step)))
		for k in count:
			var t := float(k) / count
			out.append(0.5 * (2.0 * p1 + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t
				+ (3.0 * p1 - p0 - 3.0 * p2 + p3) * t * t * t))
	out.append(points[-1])
	return out


func _vary(color: Color, amount: float) -> Color:
	return color.lightened(_rng.randf_range(0.0, amount)) if _rng.randf() < 0.5 \
		else color.darkened(_rng.randf_range(0.0, amount))


## `p` (x, z) on the ground, `y` over it.
static func _v3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y + height(p), p.y)

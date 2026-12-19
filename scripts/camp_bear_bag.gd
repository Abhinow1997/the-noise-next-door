extends Node3D
## Raid the bear bag, a level 1 task at the camp (camp_tasks.gd "bearbag"), built on
## 10 Nov 2026 from Claude Code's design, at the author's word ("Build it"): real
## campers hang their food high in a tree, out of the reach of bears and raccoons, and
## getting it down is the puzzle.
##   - East of the fire, between it and the camper's tent, stands a tree with one long,
##     low limb reaching back toward the fire (TREE, LIMB_DIR, LIMB_HEIGHT). The campers'
##     food bag hangs from it on a rope that runs over the limb and down to a knot on the
##     trunk.
##   - Till 28 Nov 2026 there were two ways to bring it down, chewing through the knot at the trunk (E held 4 s, out
##     in the open) or the rope over the bag from the limb; it dropped with a thump; E held 2 s at its drawstring
##     opened it; and a treat carried home to his stash at his tree ticked the task. The author, 28 Nov 2026: "the
##     bear bag task is sooo cluncky what even do we nned to do that ?" (CHANGE-BRIEF.md's revision of that day,
##     "the bear bag dropped on the girl, lured under it in her own chair").
##   - Since then, once the tutorial's done (camp_tasks.gd `revealed`), the one way down is from the limb: climb the
##     trunk, walk out along it (player.gd `on_limb`) and chew the rope over the bag (hold E, CHEW_LIMB), up where none
##     of them looks (vision_cone.gd `hidden`). The limb gives under him. The knot stays, where the camper ties it off.
##   - The lure: he drags the girl's chair under it (camp_chair.gd; the ground there twinkles while he has the chair in
##     his jaws), and she sits wherever it stands (campsite.gd `chair_moved`). Since 9 Dec 2026 the chair stands 1.5 m in
##     front of it, its back to it, so it's pulled straight back under it (camp_chair.gd PLACE).
##   - Since 15 Dec 2026 (CHANGE-BRIEF.md's revision of that day, "the bear bag on her head is the finale, and a cutscene
##     into the run"; the author: "up the tree and make the bear bag fall on her head and the cake on the guys face"),
##     it's the finale's: its task comes off the camp's eight (the rope's in its place) and goes on the list once the
##     cake's out (camp_finale.gd BAG_TASK). The limb reaches out over her chair where it stands (LIMB_DIR, LIMB_LENGTH,
##     HANG_AT), so she sits under it; the chair isn't moved. Its E shows only while they sing to her, with her the one
##     under it (`_finale_ready`), so it always lands on her head with the cake in the camper's hands; there, its burst
##     calls nobody over (the finale's cutscene has them), and it tells the finale (`bonked`), which has the camper
##     stumble with the cake. Landing on nobody, and what follows it, stays below, but can't happen in play.
##   - Whoever's head is within BONK_REACH of its line down as it falls, it lands on (`landed_on`): it rolls off them
##     to the ground (ROLL_OUT, ROLL_TIME) and bursts, its treats spilling round it (SPILL). They take fright, facing
##     it, and call the others to look round it (camp_person.gd `call_out`). Either way its thump is heard (THUMP).
##   - Since 9 Dec 2026 (the author: "the chair doesnt need to be exactly below the the hit box is a bit too strict")
##     BONK_REACH is 1 m, not 0.4, and it swings onto their head as it falls (`_aim`), so it never stops in the air
##     beside them.
##   - Since 9 Dec 2026 too (the author: "there should be a enough animation of something busting on her head than the
##     normal drop of the bag ... currently u cant tell the difference"), it bursts on their head, not on the ground
##     after: it splats flat there and sits a beat (SPLAT, BONK_HOLD) before it slides off; its treats fly out of it
##     in arcs to land round them (FLING, FLING_TIME); a puff of crumbs bursts out (CRUMBS); and lines burst round
##     their head (thought_bubbles.gd `burst_at`, BONK_LINES). On nobody it lands shut, with just its small squash.
##   - Since 14 Dec 2026 (CHANGE-BRIEF.md, "the girl's chair dragged the way the keys point"; the author: "Keep 0.3 m, fix
##     roll") each treat flung from their head settles where it lands: as its flight's done (FLING_TIME) its slide and
##     tumble are damped hard for a moment (SETTLE_DAMP, SETTLE_TIME). Till then it landed going 2 to 3 m/s along the
##     ground and slid on like a puck, and with her chair facing the fire one slid 0.31 m from where it came down.
##   - Since 9 Dec 2026 (the author: "drop it down on her head and that needs to be the task rather than get the food from
##     the bag"), landing on the girl's head ticks the task. Till then a treat taken did. Since 15 Dec 2026 on the tick it
##     lands on her head and bursts (`_bonk`), the finale's task; till then as it landed after rolling off her (`_land`).
##   - On nobody, it lands shut, and nothing comes out; since 9 Dec 2026 they're all alerted (camp_person.gd `alert`)
##     and the men go after him (`chase_next`; the author: "even if the user just drops the bag down they would be
##     alerted and chase him away but tie it back up and the task wont be completed until it is dropped on her head").
##     For SEEN_UP while he stays up its tree they know he's up there (campsite.gd `saw`), so they get to its foot and
##     shoo up at him, then give up on him there, as up any tree (camp_person.gd SHOO, TREED_TIME). No tick.
##   - A spilled treat twinkles; E held (TAKE_TIME) takes it in his mouth (player.gd `snack`), as the marshmallow is
##     taken off its plate. He eats it as he does the cooler's fish (camp_puzzles.gd): still, on his feet, unseen for
##     EAT_UNSEEN, E held EAT_FOR, BITES bites. Caught with it, he keeps it, as the fish.
##   - Down, once he's at his routine, the camper puts the treats lying by it back in, ties it shut and hoists it up
##     again (camp_person.gd HANG).
## The tree is built here, not in forest.gd, and it's given to the raccoon alone
## (main.gd: player.trees), so the checks that pick trees from the forest's list pick
## the ones they always have. The props are built in code, like the fire pit:
## placeholders for Blender props later.

const Interactable := preload("res://scripts/interactable.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")
const Forest := preload("res://scripts/forest.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const Player := preload("res://scripts/player.gd")
const ThoughtBubbles := preload("res://scripts/thought_bubbles.gd")
const RaccoonEat := preload("res://scripts/raccoon_eat.gd")

## Where the tree stands, from the fire (x, z), and the way its limb runs out (x, z). Since 15 Dec 2026 (CHANGE-BRIEF.md,
## "the bear bag on her head is the finale") the limb runs toward the middle of the girl's chair where it stands
## (camp_chair.gd PLACE, 3.0 m off), 20.3 degrees round from (-0.98, -0.2), its way till then.
const TREE := Vector2(5.4, -2.0)
const LIMB_DIR := Vector2(-0.988, 0.152)
## The trunk: its radius at the foot and where the limb leaves it, and how high it goes
## on into its crown.
const TRUNK_R := Vector2(0.22, 0.16)
const TRUNK_TOP := 4.1
## The limb: how high it leaves the trunk, how long it is, its radius at the trunk and at
## its tip, how high on it he walks (its middle's radius), and how far it gives under him
## at its tip (radians at its root). Since 15 Dec 2026 it reaches on past where she sits (2.4 m long till then).
const LIMB_HEIGHT := 2.6
const LIMB_LENGTH := 3.4
const LIMB_R := Vector2(0.09, 0.045)
const LIMB_SIT := 0.07
const LIMB_BEND := 0.05
## The rope goes over the limb HANG_AT metres out from the trunk's middle; the bag hangs
## DROP below the limb (to its top). How big the bag is, and how high the knot is on the
## trunk. Since 15 Dec 2026 HANG_AT is over her head as she sits in her chair where it stands: measured headless that
## day, her head 3.10 m out along the limb's way and 0.07 m off it (1.75 m till then, 1.5 m short of her chair).
const HANG_AT := 3.1
const DROP := 0.55
const BAG_SIZE := Vector3(0.36, 0.44, 0.3)
const KNOT_HEIGHT := 0.35
## Chewing the rope up on the limb: how long E is held (up there it isn't heard). (Chewing the knot, CHEW_KNOT 4 s
## heard KNOT_NOISE 1.2 m, and opening the bag at its drawstring, OPEN_TIME 2 s heard 1 m, went on 28 Nov 2026.)
const CHEW_LIMB := 2.0
## The fall (m/s²) and how far its thump carries. Hoisting it back up takes HOIST_TIME.
const FALL := 14.0
const THUMP := 9.0
const HOIST_TIME := 1.2
## Since 28 Nov 2026, falling on someone: their head (camp_person.gd `head_at`, its bone) within BONK_REACH (m) of its
## line down, it lands HEAD_TOP over the bone; then it rolls off them, ROLL_OUT (m) out from them, in ROLL_TIME (s).
## BONK_REACH was 0.4 m till 9 Dec 2026; since then it's 1 m, and the bag swings onto their head as it falls.
const BONK_REACH := 1.0
const HEAD_TOP := 0.18
const ROLL_OUT := 0.7
const ROLL_TIME := 0.3
## Since 9 Dec 2026, landed on nobody: how long (s) they know he's up its tree while he stays up there, how far out from
## its trunk (m) he counts as up it, so the men get to its foot (camp_person.gd CHASE, chase_speed 3 m/s, after its FLINCH).
const SEEN_UP := 8.0
const UP_IT := LIMB_LENGTH + 0.5
## A spilled treat: how far off it twinkles (m), and how long E is held to take it (s; the marshmallow's, roast_plate.gd).
## Eating it, as the cooler's fish (camp_puzzles.gd): E held EAT_FOR (s) in BITES bites, heard EAT_NOISE (m) round;
## only standing still (under EAT_STILL, m/s) on his feet, out of hiding, where nobody's seen him for EAT_UNSEEN (s).
const TREAT_GLINT := 4.0
## How far off the twinkle under it shows while he has her chair in his jaws (m): from across the camp.
const UNDER_GLINT := 12.0
const TAKE_TIME := 0.3
const EAT_FOR := 2.4
const BITES := 3
const EAT_NOISE := 0.8
const EAT_STILL := 0.3
const EAT_UNSEEN := 1.0
## The knot and the fallen bag twinkle within this (thought_bubbles.gd "shiny"); the
## camper puts back the treats lying this near the bag.
const GLINT_RANGE := 2.0
const GATHER := 2.5
## Where the treats land as it spills, from the bag (x, z).
const SPILL := [Vector2(0.4, 0.05), Vector2(-0.12, 0.4), Vector2(-0.25, -0.34)]
## Since 9 Dec 2026, bursting on someone's head (presentation, but for where the treats land):
##   - SPLAT: how flat it squashes on their head (its squash, 1 on the ground); BONK_HOLD (s): how long it sits there
##     before it slides off;
##   - FLING: where each treat lands, from them (x to their side, z to their front, m), in FLING_TIME (s) from their head;
##   - CRUMBS: how many bits fly out, CRUMB_SIZE (m) across, lying CRUMB_LIES (s), then gone over CRUMB_GONE (s);
##   - BONK_LINES: how big the lines round their head are, against the grab's (thought_bubbles.gd `burst_at`).
const SPLAT := 2.2
const BONK_HOLD := 0.3
const FLING := [Vector2(0.85, 0.1), Vector2(-0.85, 0.15), Vector2(0.1, 0.95)]
const FLING_TIME := 0.55
## Since 14 Dec 2026: as a flung treat lands, how hard its slide and tumble are damped (1/s, on top of the project's), and
## for how long (s), so it settles where it comes down.
const SETTLE_DAMP := 30.0
const SETTLE_TIME := 0.3
const CRUMBS := 24
const CRUMB_SIZE := 0.045
const CRUMB_LIES := 0.8
const CRUMB_GONE := 0.5
const CRUMB_COLORS := [Color("e8d3a8"), Color("c89b5e"), Color("f2e4c4"), Color("5a3a24"), Color("d9a95b")]
const BONK_LINES := 2.2

const BARK := Color("5e554b")
const ROPE := Color("c9b58a")
const SACK := Color("2f5d8a")
const SACK_DARK := Color("1f4060")
const COOKIES := Color("c48a4a")
const COOKIE_BAND := Color("efe2c4")
const CHOCOLATE := Color("4a2c1e")
const FOIL := Color("c8ccd0")
const TRAIL_MIX := Color("6f8f3a")
const TRAIL_BAND := Color("e2c25a")

signal dropped
## Since 15 Dec 2026: on `person`'s head, on the tick it bursts there (`_bonk`), for the finale (camp_finale.gd).
signal bonked(person: Node3D)

## Set before it's added (campsite.gd): the camp, and the forest (for its night colours
## and its see-through look).
var camp
var forest: Forest
## Since 15 Dec 2026 the finale (camp_finale.gd, which sets it): its E shows only while they sing to her.
var finale
## The tree, for his climbing (player.gd `trees`): forest.gd's `climbable` keys, and its
## `limb`: {from, to (its tip), r (how high on it he walks), bend}.
var tree := {}
## Up in the tree; on the ground (landed); open (burst, spilled).
var hung := true
var down := false
var opened := false
## Where it was cut: "limb", or "" while it hangs.
var cut_at := ""
## The treats still the camp's (camp_puzzles.gd `_loot`), each with "in_bag" meta; one he's taken is gone from here.
var treats: Array[RigidBody3D] = []
## Since 28 Nov 2026: who it last landed on as it fell, or null (it landed on nobody, or it hangs).
var landed_on: Node3D = null
## Since 9 Dec 2026: till when (camp.clock) they know he's up its tree, after it landed on nobody.
var seen_up_until := -INF

var _player: Player
var _limb: Node3D
var _knot_rope: MeshInstance3D
var _hang_rope: MeshInstance3D
var _bag: Node3D
var _bag_mesh: MeshInstance3D
var _closed_mesh: Mesh
var _open_mesh: Mesh
var _limb_spot: Interactable
## The twinkle on the ground under it while he has her chair in his jaws.
var _under_glint: Node3D
## Each spilled treat's E, by treat.
var _takes := {}
## Since 14 Dec 2026: each treat flung from someone's head, by treat, and how long since (s), till it's settled.
var _settling := {}
var _falling := false
var _fall_speed := 0.0
## Where it was as it started to fall (since 9 Dec 2026): its line down, which BONK_REACH is measured from.
var _fall_from := Vector3.ZERO
var _rolling := false
var _roll_t := 0.0
var _roll_from := Vector3.ZERO
var _bag_ground := Vector3.ZERO
var _hoist := 1.0
var _squash := 0.0
## Since 9 Dec 2026: the crumbs flying from a burst on someone's head (presentation, with their own random numbers).
var _crumbs: Array[Dictionary] = []
var _crumb_rng := RandomNumberGenerator.new()
var _crumb_meshes: Array[Mesh] = []
## The treat he's taken (player.gd `snack`), in his mouth or paws, and the E that eats it; how much is eaten (0-1),
## and whether he sat up to eat last frame.
var _snack: MeshInstance3D
var _munch: Interactable
var _bitten := 0.0
var _sat := false


func _ready() -> void:
	var from := global_position + Vector3.UP * LIMB_HEIGHT
	tree = {"base": global_position, "top": from, "r0": TRUNK_R.x, "r1": TRUNK_R.y, "clear": TRUNK_R.x + 0.08,
		"limb": {"from": from, "to": from + _run() * LIMB_LENGTH, "r": LIMB_SIT, "bend": LIMB_BEND}}
	_build_tree()
	_build_rope_and_bag()
	_build_spots()
	_build_treats()


# --- Where things are ------------------------------------------------------------

func _run() -> Vector3:
	return Vector3(LIMB_DIR.x, 0.0, LIMB_DIR.y).normalized()


func _side() -> Vector3:
	return _run().cross(Vector3.UP).normalized()


## How far the limb's giving under him (player.gd turns it the same way), if he's on it.
func _bend() -> float:
	if _player and is_same(_player.climbing_tree(), tree):
		return _player.limb_bend()
	return 0.0


## The top of the limb where the rope goes over it.
func over_point() -> Vector3:
	return global_position + Vector3.UP * LIMB_HEIGHT + _run().rotated(_side(), -_bend()) * HANG_AT \
		+ Vector3.UP * LIMB_SIT


## Where the bag's bottom is while it hangs.
func _hang_point() -> Vector3:
	return over_point() - Vector3.UP * (DROP + BAG_SIZE.y)


## The knot on the trunk, on the limb's side.
func knot_at() -> Vector3:
	return global_position + _run() * TRUNK_R.x * 0.95 + Vector3.UP * KNOT_HEIGHT


## The bag, where it is now (its bottom's middle).
func bag_at() -> Vector3:
	return _bag.global_position


## Where the camper stands to gather it up: just past it, away from the trunk.
func bag_spot() -> Vector3:
	var away := (_bag_ground - global_position) * Vector3(1, 0, 1)
	return _bag_ground + away.normalized() * 0.55


## Where the camper stands to tie it off and hoist it: by the knot.
func knot_spot() -> Vector3:
	return global_position + _run() * (TRUNK_R.x + 0.6)


## True while the camper should put it right: it's down. (Till 28 Nov 2026, only once they'd seen him since it fell,
## or taken a treat back; now it's down only after he's dropped it on purpose, and one way or another they know.)
func needs_hanging() -> bool:
	return down

## The ground under it as it hangs, where her chair wants to be (since 28 Nov 2026).
func under_point() -> Vector3:
	var at := _hang_point()
	return Vector3(at.x, global_position.y, at.z)


func _open_world() -> bool:
	return camp.tasks != null and camp.tasks.revealed


## Since 15 Dec 2026 (CHANGE-BRIEF.md, "the bear bag on her head is the finale", F5): true while they sing to her (the
## finale's `singing`) and she's the one under it: hers the nearest head within BONK_REACH of its line down, so it would
## land on her. Dragged away in her chair, she isn't, till it's back.
func _finale_ready() -> bool:
	if finale == null or not finale.singing():
		return false
	var under := _nearest_head(_bag.global_position)
	return under != null and under.role == "girl"


## True while it's the finale's to land on her: they're singing to her (and so its burst calls nobody over).
func _in_finale() -> bool:
	return finale != null and finale.singing()


# --- Building ---------------------------------------------------------------------

func _build_tree() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1110
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crown := Vector3(0, TRUNK_TOP, 0) - _run() * 0.25
	LowPoly.add_tube(st, [Vector3.ZERO, Vector3(0, 0.12, 0), Vector3(0, LIMB_HEIGHT, 0), crown],
		[TRUNK_R.x * 1.35, TRUNK_R.x, TRUNK_R.y, TRUNK_R.y * 0.6], 6, LowPoly.solid(BARK), rng.randf() * TAU,
		[1.7, 1.0, 1.6, 1.05, 1.7, 1.0])
	# Its crown: limbs up from the top of the trunk to clumps of leaves, and none low down
	# but the one with the bag.
	var leaves: Color = Forest.CANOPIES["green"]
	var clumps: Array = [[crown + Vector3(0, 0.55, 0), 1.05]]
	for k in 5:
		var a := TAU * k / 5.0 + rng.randf_range(-0.3, 0.3)
		var d := rng.randf_range(0.8, 1.1)
		clumps.append([crown + Vector3(cos(a) * d, rng.randf_range(-0.3, 0.15), sin(a) * d), rng.randf_range(0.6, 0.8)])
	for clump: Array in clumps:
		var to: Vector3 = clump[0]
		LowPoly.add_tube(st, [crown - Vector3(0, 0.4, 0), crown.lerp(to, 0.5), to], [0.1, 0.07, 0.04], 5,
			LowPoly.solid(BARK))
	for clump: Array in clumps:
		var c := _vary(leaves, 0.05, rng)
		var size: float = clump[1]
		LowPoly.add_icosphere(st, clump[0], Vector3(size, size * 0.85, size), 1, 0.14, rng.randi(),
			func(_n: Vector3) -> Color: return c)
	# The rope's knot round the trunk: a turn of rope, and the knot on the limb's side.
	var ring: Array = []
	var radii: Array = []
	for k in 9:
		var a := TAU * k / 8.0
		ring.append(Vector3(cos(a), 0, sin(a)) * (TRUNK_R.x * 0.98 + 0.012) + Vector3.UP * KNOT_HEIGHT)
		radii.append(0.014)
	LowPoly.add_tube(st, ring, radii, 4, LowPoly.solid(ROPE))
	LowPoly.add_icosphere(st, _run() * (TRUNK_R.x + 0.02) + Vector3.UP * KNOT_HEIGHT, Vector3.ONE * 0.035, 0, 0.1, 3,
		func(_n: Vector3) -> Color: return ROPE)
	_tree_mesh(LowPoly.commit(st), self)

	# The limb, on its own so it can give under him: it turns down about its root.
	_limb = Node3D.new()
	_limb.position = Vector3.UP * LIMB_HEIGHT
	add_child(_limb)
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tip := _run() * LIMB_LENGTH
	LowPoly.add_tube(st2, [-_run() * 0.05, tip * 0.55, tip], [LIMB_R.x, (LIMB_R.x + LIMB_R.y) * 0.5, LIMB_R.y], 5,
		LowPoly.solid(BARK))
	var twig := tip + _run() * 0.25 + Vector3(0, 0.22, 0)
	LowPoly.add_tube(st2, [tip * 0.9, twig], [LIMB_R.y, 0.02], 4, LowPoly.solid(BARK))
	for k in 2:
		var c := _vary(leaves, 0.05, rng)
		LowPoly.add_icosphere(st2, twig + Vector3(0, 0.1 + 0.15 * k, 0) - _side() * (0.15 - 0.3 * k),
			Vector3(0.32, 0.26, 0.32), 1, 0.14, rng.randi(), func(_n: Vector3) -> Color: return c)
	_tree_mesh(LowPoly.commit(st2), _limb)

	# The trunk's collider, as the forest's trees have (forest.gd _add_tree).
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = TRUNK_R.x + 0.08
	shape.height = 2.0
	col.shape = shape
	col.position.y = 1.0
	body.add_child(col)
	add_child(body)


func _tree_mesh(mesh: Mesh, parent: Node) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = forest.night_mesh(mesh) if forest else mesh
	if forest:
		mi.material_override = forest.see_through
	parent.add_child(mi)


func _build_rope_and_bag() -> void:
	var rope := LowPoly.box(Vector3(0.022, 1.0, 0.022), ROPE)
	_knot_rope = MeshInstance3D.new()
	_knot_rope.mesh = rope
	add_child(_knot_rope)
	_hang_rope = MeshInstance3D.new()
	_hang_rope.mesh = rope
	add_child(_hang_rope)
	_closed_mesh = _sack_mesh(false)
	_open_mesh = _sack_mesh(true)
	_bag = Node3D.new()
	add_child(_bag)
	_bag_mesh = MeshInstance3D.new()
	_bag_mesh.mesh = _closed_mesh
	_bag.add_child(_bag_mesh)
	_bag.global_position = _hang_point()
	_update_ropes()


## The stuff sack: round, cinched at the top by its drawstring, a dark band round it;
## open, its top's loose and gaping.
func _sack_mesh(open: bool) -> Mesh:
	var h := BAG_SIZE.y
	var w := Vector2(BAG_SIZE.x, BAG_SIZE.z) * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := [w * 0.85, w * 0.8] if open else [w * 0.4, w * 0.22]
	st.append_from(LowPoly.loft(
		[Vector3.ZERO, Vector3(0, 0.05, 0), Vector3(0, h * 0.7, 0), Vector3(0, h * 0.9, 0), Vector3(0, h, 0)],
		[w * 0.75, w, w * 0.95, top[0], top[1]], 8, LowPoly.solid(SACK)), 0, Transform3D.IDENTITY)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, h * 0.45, 0)), Vector3(w.x * 2.02, 0.05, w.y * 2.02), SACK_DARK)
	if open:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, h * 0.99, 0)), Vector3(w.x * 1.4, 0.01, w.y * 1.4), SACK_DARK)
	else:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, h + 0.01, 0)), Vector3(0.05, 0.04, 0.03), ROPE)
	return LowPoly.commit(st)


## Up on the limb, the rope over the bag to chew; and the twinkle under it, for her chair. (The knot's E and its
## twinkle, and the drawstring's E, went on 28 Nov 2026.) Since 15 Dec 2026 only in the finale, while they sing to her
## with her under it (`_finale_ready`).
func _build_spots() -> void:
	_limb_spot = _spot(CHEW_LIMB, 0.0, 0.55, 0.25, func() -> bool:
		return _open_world() and hung and _hoist >= 1.0 and _player != null and is_same(_player.climbing_tree(), tree) \
			and _finale_ready())
	_limb_spot.up_tree = true
	_limb_spot.finished.connect(_cut.bind("limb"))
	_under_glint = _glint(to_local(under_point()) + Vector3(0, 0.05, 0))
	# Seen from across the camp, where her chair is.
	_under_glint.set_meta("bubble_range", UNDER_GLINT)


func _spot(hold: float, noise: float, reach: float, prompt: float, enabled: Callable) -> Interactable:
	var spot := Interactable.new()
	spot.hold_time = hold
	spot.noise = noise
	spot.camp = camp
	spot.reach = reach
	spot.prompt_height = prompt
	spot.enabled = enabled
	add_child(spot)
	return spot


func _glint(at: Vector3) -> Node3D:
	var glint := Node3D.new()
	glint.position = at
	glint.add_to_group("shiny")
	glint.set_meta("bubble_range", GLINT_RANGE)
	glint.set_meta("found", true)
	add_child(glint)
	return glint


## The cookies, the chocolate bar and the trail mix, in the bag to begin with.
func _build_treats() -> void:
	var kinds := [
		[_cookies_mesh(), Vector3(0.14, 0.05, 0.14), Vector3(0, -0.03, -0.07)],
		[_chocolate_mesh(), Vector3(0.16, 0.025, 0.07), Vector3(0, -0.02, -0.06)],
		[_trail_mix_mesh(), Vector3(0.1, 0.13, 0.06), Vector3(0, -0.06, -0.04)]]
	for kind: Array in kinds:
		var treat: RigidBody3D
		treat = camp.puzzles._loot(kind[0], kind[1], "bearbag", Callable(), kind[2])
		treat.set_meta("reset", _taken_back.bind(treat))
		treat.add_to_group("food")
		treats.append(treat)
		_stow(treat)


func _cookies_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(LowPoly.loft([Vector3.ZERO, Vector3(0, 0.05, 0)], [Vector2(0.07, 0.07), Vector2(0.07, 0.07)], 10,
		LowPoly.solid(COOKIES)), 0, Transform3D.IDENTITY)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, 0.025, 0)), Vector3(0.145, 0.02, 0.05), COOKIE_BAND)
	return LowPoly.commit(st)


func _chocolate_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, 0.0125, 0)), Vector3(0.12, 0.025, 0.07), CHOCOLATE)
	for x: float in [-0.07, 0.07]:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(x, 0.0125, 0)), Vector3(0.025, 0.027, 0.072), FOIL)
	return LowPoly.commit(st)


func _trail_mix_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(LowPoly.loft([Vector3.ZERO, Vector3(0, 0.02, 0), Vector3(0, 0.11, 0), Vector3(0, 0.13, 0)],
		[Vector2(0.04, 0.022), Vector2(0.05, 0.03), Vector2(0.05, 0.028), Vector2(0.05, 0.006)], 6,
		LowPoly.solid(TRAIL_MIX)), 0, Transform3D.IDENTITY)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, 0.07, 0)), Vector3(0.102, 0.03, 0.062), TRAIL_BAND)
	return LowPoly.commit(st)


func _vary(c: Color, by: float, rng: RandomNumberGenerator) -> Color:
	var d := rng.randf_range(-by, by)
	return Color(clampf(c.r + d, 0, 1), clampf(c.g + d, 0, 1), clampf(c.b + d * 0.5, 0, 1))


# --- What happens ----------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
	_limb.basis = Basis(_side(), -_bend())
	_limb_spot.global_position = over_point()
	if hung and _hoist < 1.0:
		_hoist = minf(_hoist + delta / HOIST_TIME, 1.0)
		_bag.global_position = _bag_ground.lerp(_hang_point(), smoothstep(0.0, 1.0, _hoist))
	elif hung:
		_bag.global_position = _hang_point()
	elif _falling:
		_fall_speed += FALL * delta
		var p := _bag.global_position - Vector3.UP * _fall_speed * delta
		# Since 9 Dec 2026: with someone's head within BONK_REACH of its line down, it swings over onto it as it falls,
		# all the way over by the time it's down to their head.
		var aim := _aim()
		if aim:
			var head: Vector3 = aim.head_at()
			var k := clampf((_fall_from.y - p.y) / maxf(_fall_from.y - (head.y + HEAD_TOP), 0.01), 0.0, 1.0)
			var flat := Vector2(_fall_from.x, _fall_from.z).lerp(Vector2(head.x, head.z), smoothstep(0.0, 1.0, k))
			p.x = flat.x
			p.z = flat.y
		# On someone's head on the way down (since 28 Nov 2026): it stops there and rolls off them.
		var on := _head_under(_bag.global_position, p)
		if on:
			p.y = on.head_at().y + HEAD_TOP
			_bag.global_position = p
			_bonk(on)
		else:
			if p.y <= _bag_ground.y:
				p = _bag_ground
				_land()
			_bag.global_position = p
	elif _rolling:
		_roll_t += delta
		# Since 9 Dec 2026: first a beat on their head, splatted there, as they flinch.
		if _roll_t < 0.0 and is_instance_valid(landed_on):
			_bag.global_position = landed_on.head_at() + Vector3.UP * HEAD_TOP
			_roll_from = _bag.global_position
		var k := clampf(_roll_t / ROLL_TIME, 0.0, 1.0)
		_bag.global_position = _roll_from.lerp(_bag_ground, k) + Vector3.UP * 0.12 * sin(PI * k)
		if k >= 1.0:
			_rolling = false
			_land()
	_squash = move_toward(_squash, 0.0, delta * 5.0)
	_bag.scale = Vector3(1.0 + 0.15 * _squash, 1.0 - 0.25 * _squash, 1.0 + 0.15 * _squash)
	_update_ropes()
	# Under it, a twinkle while he has her chair in his jaws: that's where it wants to go.
	var chair = camp.chair
	_under_glint.set_meta("found", not (_open_world() and hung and _hoist >= 1.0 and _player != null
		and chair != null and _player.gripping == chair))
	for treat: RigidBody3D in _takes:
		var take: Interactable = _takes[treat]
		take.global_position = treat.global_position
	_settle(delta)
	if needs_hanging() and camp.camper and camp.camper.state == CampPerson.State.WORK:
		camp.camper.hang(self)
	# Landed on nobody (since 9 Dec 2026): they know he's up its tree a while, till they've given up on him there.
	var up_it: bool = _player != null and _player.climbing \
		and _flat(_player.global_position - global_position).length() < UP_IT
	if camp.clock < seen_up_until and up_it and not camp.gave_up_on_tree:
		camp.saw(_player.global_position)


func _update_ropes() -> void:
	var over := over_point()
	_knot_rope.visible = cut_at != "knot"
	_hang_rope.visible = hung
	if _knot_rope.visible:
		_span(_knot_rope, knot_at() + _run() * 0.02, over)
	if _hang_rope.visible:
		_span(_hang_rope, over, _bag.global_position + Vector3.UP * BAG_SIZE.y)


## A rope from `a` to `b`: the unit box stretched between them.
func _span(mi: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	if d.length() < 0.001:
		return
	var y := d.normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	mi.global_transform = Transform3D(Basis(x, y * d.length(), x.cross(y)), (a + b) * 0.5)


## Chewed through up on the limb: down it comes.
func _cut(where: String) -> void:
	hung = false
	cut_at = where
	landed_on = null
	_falling = true
	_fall_speed = 0.0
	_fall_from = _bag.global_position
	_bag_ground = Vector3(_bag.global_position.x, global_position.y, _bag.global_position.z)


## Since 28 Nov 2026: the camper whose head it comes down on between `from` and `to` (its bottom, falling), if anyone's:
## their head within BONK_REACH of its line down (`_aim`), and HEAD_TOP over their head's bone between the two.
func _head_under(from: Vector3, to: Vector3) -> Node3D:
	var person := _aim()
	if person:
		var top: float = person.head_at().y + HEAD_TOP
		if from.y >= top and to.y <= top:
			return person
	return null


## Since 9 Dec 2026: whose head it's falling for: the nearest within BONK_REACH of its line down (where it started to
## fall), under it.
func _aim() -> Node3D:
	return _nearest_head(_fall_from)


## The nearest head within BONK_REACH of the line down from `from`, under it, if anyone's (since 15 Dec 2026 also for
## whether she's under it as it hangs, `_finale_ready`).
func _nearest_head(from: Vector3) -> Node3D:
	var best: Node3D = null
	var nearest := BONK_REACH
	for person in camp.people:
		var head: Vector3 = person.head_at()
		var off := _flat(head - from).length()
		if off <= nearest and head.y + HEAD_TOP <= from.y:
			best = person
			nearest = off
	return best


## On `person`'s head: it rolls off them, down their front (a person faces their +Z; so, sitting, away from her chair),
## and they take fright, facing it, and call the others to look round it (camp_person.gd `call_out`). It bursts as it
## lands (`_land`). Since 15 Dec 2026, on her head in the finale (`_in_finale`), that's its task, on this tick, and it
## calls nobody over: it tells the finale (`bonked`), whose cutscene has them.
func _bonk(person: Node3D) -> void:
	var in_finale := _in_finale()
	landed_on = person
	_falling = false
	_rolling = true
	_roll_t = -BONK_HOLD
	_roll_from = _bag.global_position
	_squash = SPLAT
	_bag_ground = Vector3(person.global_position.x, global_position.y, person.global_position.z) \
		+ _flat(person.global_basis.z).normalized() * ROLL_OUT
	# Since 9 Dec 2026 it bursts here, on their head (till then as it landed after rolling off them).
	_burst(person)
	if person.role == "girl" and camp.tasks:
		camp.tasks.done("bearbag")
	if not in_finale:
		person.call_out(_bag_ground)
	bonked.emit(person)


## Landed. On nobody, they're all alerted, the men go after him, and they know he's up its tree for SEEN_UP. (On her
## head it ticked the task here from 9 Dec 2026; since 15 Dec 2026 that's as it bursts there, `_bonk`.)
func _land() -> void:
	_falling = false
	down = true
	_squash = 1.0
	camp.noise(_bag_ground, THUMP)
	if not landed_on:
		for person in camp.people:
			if person.role != "girl":
				person.chase_next = true
			person.alert()
		seen_up_until = camp.clock + SEEN_UP
	dropped.emit()


## Landed on someone, it bursts: the treats still in it spill out round it, his to take (since 28 Nov 2026; till then
## E held at its drawstring opened it, OPEN_TIME). Each twinkles, and has an E to take it.
## Since 9 Dec 2026 it bursts on `person`'s head: each treat flies out of it in an arc to land FLING from them, tumbling,
## the crumbs puff out and the lines burst round their head. Without anyone (none calls it so now), they spill round
## where it lies, as before (SPILL).
func _burst(person: Node3D = null) -> void:
	opened = true
	_bag_mesh.mesh = _open_mesh
	var from := _bag.global_position
	if person:
		_crumbs_out(from)
		var bubbles := ThoughtBubbles.find(self)
		if bubbles:
			bubbles.burst_at(person.head_at() + Vector3.UP * 0.08, BONK_LINES)
	for i in treats.size():
		var treat := treats[i]
		if not treat.get_meta("in_bag", false):
			continue
		treat.set_meta("in_bag", false)
		treat.visible = true
		if person:
			var fling: Vector2 = FLING[i % FLING.size()]
			var side := _flat(person.global_basis.x).normalized()
			var front := _flat(person.global_basis.z).normalized()
			var to := Vector3(person.global_position.x, global_position.y, person.global_position.z) \
				+ side * fling.x + front * fling.y + Vector3.UP * 0.05
			# Each starts a little way out of it toward where it's going, so they don't start inside one another.
			var start := from + _flat(to - from).normalized() * 0.1
			treat.set_meta("flung_to", to)
			camp.put_down(treat, start)
			# Through whoever's head it is, and since 15 Dec 2026 (the finale) through all of them: with the camper holding
			# the cake out to her, one flew into his legs, where it was flung to, and landed 0.46 m off.
			for other in camp.people:
				if other is PhysicsBody3D:
					treat.add_collision_exception_with(other)
			# The arc that lands it there in FLING_TIME under its gravity, tumbling.
			var g := float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)) * treat.gravity_scale
			treat.linear_velocity = (to - start - Vector3.UP * 0.05) / FLING_TIME + Vector3.UP * 0.5 * g * FLING_TIME
			treat.angular_velocity = Vector3(7.0 - 5.0 * i, 4.0 + 3.0 * i, 6.0 * (1 - i))
			_settling[treat] = 0.0
		else:
			var spill: Vector2 = SPILL[i % SPILL.size()]
			camp.put_down(treat, _bag_ground + Vector3(spill.x, 0.0, spill.y))
		# Not his to carry off in his jaws, as loot is: taken, it's to eat (player.gd `snack`).
		treat.remove_from_group("grabbable")
		treat.add_to_group("shiny")
		treat.set_meta("bubble_range", TREAT_GLINT)
		var take := _spot(TAKE_TIME, 0.0, 0.5, 0.2, func() -> bool:
			return (_open_world() and _player != null and _player.snack == null and _player.held == null
				and treat in treats and not treat.get_meta("in_bag", false)))
		take.finished.connect(_take.bind(treat))
		take.global_position = treat.global_position
		_takes[treat] = take


## Since 14 Dec 2026: each treat flung from someone's head flies untouched for FLING_TIME, its arc's time, which lands
## it where it was flung to; then for SETTLE_TIME its slide and tumble are damped by SETTLE_DAMP, and after that it's as
## any other thing lying there.
func _settle(delta: float) -> void:
	for treat: RigidBody3D in _settling.keys():
		if not is_instance_valid(treat) or not treat in treats:
			_settling.erase(treat)
			continue
		var t: float = _settling[treat] + delta
		_settling[treat] = t
		var damp := SETTLE_DAMP if t >= FLING_TIME and t < FLING_TIME + SETTLE_TIME else 0.0
		treat.linear_damp = damp
		treat.angular_damp = damp
		if t >= FLING_TIME + SETTLE_TIME:
			_settling.erase(treat)


## E held at a spilled treat: it's in his mouth (player.gd `snack`). Holding E eats it, once he's stood still where
## nobody's seen him lately (`can_eat`). (Till 9 Dec 2026 taking it was the task.)
func _take(treat: RigidBody3D) -> void:
	if _player == null or _player.snack != null or not treat in treats:
		return
	_unspot(treat)
	treats.erase(treat)
	var mesh: Mesh = null
	for child in treat.get_children():
		if child is MeshInstance3D:
			mesh = child.mesh
	var hold := Transform3D(Basis.from_euler(treat.get_meta("hold_rotation", Vector3.ZERO)),
		treat.get_meta("hold_offset", Vector3.ZERO))
	treat.queue_free()
	_snack = MeshInstance3D.new()
	_snack.mesh = mesh
	_snack.set_meta("hold", hold)
	_player.model.mouth.add_child(_snack)
	_snack.transform = hold
	_player.take_snack(_snack)
	_bitten = 0.0
	_sat = false
	_munch = Interactable.new()
	_munch.hold_time = EAT_FOR
	_munch.noise = EAT_NOISE
	_munch.camp = camp
	_munch.prompt_height = 0.55
	_munch.enabled = can_eat
	_munch.finished.connect(_eaten)
	_player.model.mouth.add_child(_munch)


## True while he could eat the treat he has: standing still on his feet, not hiding, and nobody's seen him for
## EAT_UNSEEN (as the cooler's fish, camp_puzzles.gd `can_eat_fish`).
func can_eat() -> bool:
	return _player != null and _snack != null and _player.snack == _snack and _player.hiding_in == null \
		and _player.is_on_floor() and Vector2(_player.velocity.x, _player.velocity.z).length() < EAT_STILL \
		and not camp.seen_within(EAT_UNSEEN)


## True while he sits eating it, E held (for the tests).
func eating() -> bool:
	return _munch != null and _munch.working


## Eating it, E held: sat up with it in his paws, bite by bite (raccoon_model.gd `eating`, as the fish and the
## marshmallow are eaten); in his mouth otherwise. It's smaller after each bite. The model's eating is written only
## while he's at it, as camp_puzzles.gd does for the fish.
func _process(delta: float) -> void:
	_crumbs_fly(delta)
	if _munch == null or _player == null or _snack == null or _player.snack != _snack:
		return
	var model = _player.model
	var sitting: bool = _munch.working and model.paws != null
	_bitten = maxf(_bitten, _munch.progress)
	_munch.progress = _bitten
	var f := minf(_bitten * BITES, BITES - 0.001)
	var phase := f - floorf(f)
	if sitting or _sat:
		model.eating = sitting
		model.eat_bite = phase if sitting else -1.0
	_sat = sitting
	var bites := clampi(floori(f - RaccoonEat.CHOMP) + 1, 0, BITES)
	var left := 1.0 - 0.7 * bites / BITES
	var hold: Node3D = model.paws if sitting else model.mouth
	if _snack.get_parent() != hold:
		_snack.reparent(hold, false)
	var at: Transform3D = Transform3D() if sitting else _snack.get_meta("hold")
	_snack.transform = Transform3D(at.basis.scaled_local(Vector3.ONE * left), at.origin)


## Since 9 Dec 2026, bursting on someone's head: a puff of crumbs out of it, up and out all round (presentation).
func _crumbs_out(at: Vector3) -> void:
	if _crumb_meshes.is_empty():
		_crumb_rng.seed = 9122026
		for color: Color in CRUMB_COLORS:
			_crumb_meshes.append(LowPoly.box(Vector3.ONE * CRUMB_SIZE, color))
	for i in CRUMBS:
		var node := MeshInstance3D.new()
		node.mesh = _crumb_meshes[i % _crumb_meshes.size()]
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		camp.add_child(node)
		node.global_position = at + Vector3(_crumb_rng.randf_range(-0.06, 0.06), 0.0, _crumb_rng.randf_range(-0.06, 0.06))
		var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + _crumb_rng.randf_range(-0.3, 0.3)) / CRUMBS)
		var size := _crumb_rng.randf_range(0.6, 1.4)
		node.scale = Vector3.ONE * size
		_crumbs.append({"node": node, "size": size, "down": -1.0,
			"v": out * _crumb_rng.randf_range(0.6, 1.5) + Vector3.UP * _crumb_rng.randf_range(1.4, 2.6),
			"spin": Vector3(_crumb_rng.randf_range(-14, 14), _crumb_rng.randf_range(-14, 14), 0.0)})


## The crumbs fall, bounce once off whatever they land on, lie a moment and are gone.
func _crumbs_fly(delta: float) -> void:
	if _crumbs.is_empty():
		return
	var space := get_world_3d().direct_space_state
	for i in range(_crumbs.size() - 1, -1, -1):
		var crumb: Dictionary = _crumbs[i]
		var node: MeshInstance3D = crumb.node
		if crumb.down >= 0.0:
			crumb.down += delta
			var gone := clampf((crumb.down - CRUMB_LIES) / CRUMB_GONE, 0.0, 1.0)
			if gone >= 1.0:
				node.queue_free()
				_crumbs.remove_at(i)
			elif gone > 0.0:
				node.scale = Vector3.ONE * maxf(1.0 - gone, 0.01) * crumb.size
			continue
		crumb.v += Vector3.DOWN * 9.8 * delta
		var from := node.global_position
		var to: Vector3 = from + crumb.v * delta
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
		if not hit.is_empty():
			to = hit.position + Vector3.UP * CRUMB_SIZE * 0.4
			if crumb.v.y < -1.2:
				crumb.v = Vector3(crumb.v.x * 0.4, -crumb.v.y * 0.25, crumb.v.z * 0.4)
			else:
				crumb.down = 0.0
		elif to.y < -0.5:
			crumb.down = CRUMB_LIES + CRUMB_GONE
		node.global_position = to
		if crumb.down < 0.0:
			node.rotation += crumb.spin * delta


func _eaten() -> void:
	var model = _player.model
	model.eating = false
	model.eat_bite = -1.0
	_sat = false
	_player.snack = null
	if _snack:
		_snack.queue_free()
		_snack = null
	if _munch:
		_munch.queue_free()
		_munch = null


## A spilled treat's E and twinkle gone (taken, or back in the bag).
func _unspot(treat: RigidBody3D) -> void:
	treat.remove_from_group("shiny")
	if _takes.has(treat):
		var take: Interactable = _takes[treat]
		_takes.erase(treat)
		take.queue_free()


## Into the bag, out of play: frozen, solid to nothing, hidden.
func _stow(treat: RigidBody3D) -> void:
	_unspot(treat)
	camp.lift(treat)
	treat.visible = false
	treat.set_meta("in_bag", true)
	treat.global_position = _bag.global_position + Vector3.UP * BAG_SIZE.y * 0.5


## Snatched back from him and carried to the bag (camp_person.gd TAKE): back in it. (Since 28 Nov 2026 a treat he's
## taken is his to eat, not carried, so this is only for a treat that's somehow loose loot again.)
func _taken_back(treat: RigidBody3D) -> void:
	_stow(treat)


## The camper, at the bag (camp_person.gd HANG): the treats lying by it go back in, and
## he ties it shut.
func gather() -> void:
	for treat: RigidBody3D in treats:
		if treat == _player.held or treat.get_parent() != camp or treat.get_meta("in_bag", false):
			continue
		var d := (treat.global_position - _bag_ground) * Vector3(1, 0, 1)
		if d.length() < GATHER:
			_stow(treat)
	opened = false
	_bag_mesh.mesh = _closed_mesh


## The camper, at the knot (camp_person.gd HANG): a new rope over the limb, and up it goes.
func hoist() -> void:
	gather()
	hung = true
	down = false
	cut_at = ""
	landed_on = null
	seen_up_until = -INF
	_hoist = 0.0
	_limb_spot.reset()


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)

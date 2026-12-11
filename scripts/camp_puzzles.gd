extends Node3D
## Level 1's first puzzles at the campsite (campsite.gd), the GDD's tasks, built on
## 23 Oct 2026 when the author chose the first three: Steal the marshmallows, Music off
## and Raid the cooler. Each is worked with E (interactable.gd, camp_input.gd) and the
## campers' routines (camp_person.gd) decide when it's safe.
##   - Steal the marshmallows: the camper's backpack leans on the log behind where he
##     roasts. Hold E to unzip it tooth by tooth (ZIP_TIME; a little noise); the bag of
##     marshmallows tumbles out. Get it home to his tree, his stash: that's the task.
##     Running with the bag, it crinkles (CRINKLE). Since 8 Dec 2026 it's his to eat, too (camp_food.gd; the author:
##     "Yes, both"): standing still and unseen, holding E he sits up and eats it, and once he's started on it, it's
##     gone from the camp for good (`bag_eaten`), and that's the task, if it wasn't done.
##   - Music off: since 30 Nov 2026 (the author: "the mechinc for the unpluging the wire needs update think of
##     something else for stoping the music rather than unpluging it"; its place kept, "let the postion be") the
##     speaker stands on a tree stump (campsite.gd SPEAKER_STUMP), with no cord. Hold E at it and he shoves at it up
##     on his hind legs (his `push` clip, interactable.gd `push`), and it rocks on the stump with each shove
##     (ROCK), more as the hold fills (SHOVE_TIME). Done, it topples off the far side, away from him, onto one of
##     its faces (TOPPLE), and as it lands the music stops, which is the task. The dancers stop dead mid-move
##     (FREEZE), which is his moment to get away; then everyone wonders where the music went, and the low-poly man
##     comes, lifts it, carries it to the stump and sets it back up on it (camp_person.gd FIX), and the music comes
##     back on. While
##     it's off, every noise carries further (campsite.gd `noise`). Till then its cord ran to a power strip under
##     the table, and he tugged the plug out of its side (since 24 Nov 2026; the plug was in the strip before),
##     and could drag it off on the cord; the man found the plug and put it back.
##   - Raid the cooler: since 24 Nov 2026 it's up on a picnic table (campsite.gd PICNIC). He jumps onto a
##     bench, then onto the top. Up there, hold E to nose its lid open (LID_TIME; it clunks), or wait for
##     the low-poly man, who opens it for a drink in his routine and sometimes leaves it open (FORGET).
##     Since 27 Nov 2026 (the author: "the search should take more time also for the cooler what can we get
##     from it needs to be better food and the eat animation should be available sooner ... make sure the
##     animation of searching is done better"; their picks: his rummage in the cooler, its food eaten
##     straight away, a fish): it's open inside, ice and cans in it, and under the ice a fish. With the lid
##     up, he holds E at its east or west rim to dig for it (RUMMAGE_TIME), up over the rim with his head and
##     paws down in the ice (his `rummage` clip, player.gd DIG_AT), ice flying out, heard RUMMAGE_NOISE
##     round. Done, he comes up with the fish in his mouth (player.gd `snack`), and that's the task. Then,
##     standing still where nobody's seen him for EAT_UNSEEN, holding E eats it in BITES bites, sat up with
##     it in his paws, and its bones are left lying there. (It was a pack of sausages, taken with a tap of E,
##     and till 24 Nov 2026 got home to his stash.)
##   - Caught with the bag, the men snatch it back (camp_person.gd TAKE) and the puzzle resets: the bag
##     zipped back in.
## Built in code with LowPoly, like the fire pit: placeholders for Blender props later.

const LowPoly := preload("res://scripts/lowpoly.gd")
const Forest := preload("res://scripts/forest.gd")
const Interactable := preload("res://scripts/interactable.gd")
const Player := preload("res://scripts/player.gd")
const ThoughtBubbles := preload("res://scripts/thought_bubbles.gd")
const RaccoonEat := preload("res://scripts/raccoon_eat.gd")

## Where things are, from the fire (x, z), and which way their fronts face (degrees).
const BACKPACK := Vector2(-2.05, 0.5)
const BACKPACK_FACING := -90.0
## Setting the speaker back up (since 30 Nov 2026), the low-poly man stands this far from its middle to lift it as it
## lies, and from the stump's middle to set it down on it (m): his hands, in his `lift`, are at its near side
## (animate_lowpoly_man.py LOG_AHEAD, 0.55 m ahead of him, less the speaker's half-depth).
const LIFT_OFF := 0.68
## The backpack: how long the zip takes, and how far the zipping is heard (m).
const ZIP_TIME := 3.0
const ZIP_NOISE := 1.5
## The bag crinkles this far (m) every CRINKLE_EVERY seconds while he runs with it.
const CRINKLE := 4.0
const CRINKLE_EVERY := 0.5
## Shoving the speaker off its stump (since 30 Nov 2026): how long he shoves, how far it's heard, E at it from this
## far (his mouth, m) and this far round from facing it (degrees, judged from his middle), as at the pot's post
## (camp_fire.gd TIP_REACH, TIP_FACING); and where his front paws go, this far out from its middle toward him: the
## stump's rim, at the speaker's foot (player.gd PUSH_AT brings him there).
const SHOVE_TIME := 2.0
const SHOVE_NOISE := 1.5
const SHOVE_REACH := 0.95
const SHOVE_FACING := 120.0
const SHOVE_AT := 0.21
## While he shoves, it rocks on the stump: each of his shoves (his `push` clip: two a second, ROCK_RATE, ROCK_LAG as the
## pot's) kicks its near edge up, up to ROCK degrees as the hold fills, and it drops back down onto the stump and
## clacks there, bouncing a little (ROCK_FALL, rad/s², and ROCK_BOUNCE of the speed it hit with). Let go, it drops
## back the same way. Since 30 Nov 2026, after the author: "make the animation for it better".
const ROCK := 6.0
const ROCK_RATE := 2.0
const ROCK_LAG := 0.94
const ROCK_FALL := 22.0
const ROCK_BOUNCE := 0.3
## Shoved off, it topples: over the far edge of its foot, going with what his last shove gave it (TOPPLE_PUSH of its
## swing, at an even rate) and then falling faster and faster (TOPPLE_EASE), that edge slipping off
## the stump's rim SLIP_AT s in and dropping to the ground as it falls, landing flat on the face toward the way he shoved
## it TOPPLE s in. It bounces back up off the ground (BOUNCES: each how far, degrees, and how long, s), sliding on a
## little the way it fell (SLIDE, m) and twisting a little (up to TWIST degrees), and a puff of dirt flies up (DIRT
## clods, DIRT_SIZE). It's moved on the physics tick and drawn between ticks.
const TOPPLE := 0.62
const TOPPLE_EASE := 2.6
const TOPPLE_PUSH := 0.22
const SLIP_AT := 0.32
const BOUNCES := [[9.0, 0.16], [3.0, 0.1], [1.0, 0.06]]
const SLIDE := 0.05
const TWIST := 5.0
const DIRT := 12
const DIRT_SIZE := 0.032
const DIRT_COLOR := Color("8a7658")
## In the low-poly man's hands (his `lift`: in them from its LIFT_GRIP, up in them by its LIFT_STAND; camp_person.gd):
## upright, its front away from him, held by its sides at its middle, its foot HOLD_UP from his palms (below them), and
## HOLD_OUT out from them, so its back's just clear of his belly (his palms are 0.13 m out from it). So it's in front of
## his chest, his head clear over it (seen at the game camera: held by its foot, it hid his face). Setting it down, he
## plays his `lift` back, and it goes from his hands onto the stump over the same part of the clip, and leaves them at
## its grip.
const HOLD_UP := -0.3
const HOLD_OUT := 0.055
## Off the stump it lies this far clear of its edge (m). He's let through the stump while he shoves till he's this far
## from its middle (m): clear of it, whichever way he faces (walking at it, he's stopped 0.49 m from its middle).
const CLEAR := 0.03
const CLEAR_OF := 0.52
## How long after the music stops the low-poly man goes to put it back, how far the
## music stopping is noticed, and how long the dancers stand frozen mid-move first.
const FIX_AFTER := 2.5
const SILENCE_HEARD := 12.0
const FREEZE := 2.0
## The cooler: how far its lid opens (degrees), how long nosing it open takes and how
## far its clunk carries, and the chance the low-poly man leaves it open after a drink.
const LID_OPEN := -100.0
const LID_TIME := 2.0
const LID_NOISE := 3.5
const FORGET := 0.3
## Since 24 Nov 2026 the cooler's up on the picnic table (campsite.gd PICNIC): he's up there with it while
## he stands on the table's top (no more than UP_SLACK below the cooler's base: not on a bench, 0.32 m down)
## within UP_NEAR of it; and the lid's E takes him from any side of it, within LID_FACING degrees of facing it.
const UP_SLACK := 0.15
const UP_NEAR := 1.2
const LID_FACING := 120.0
## Since 27 Nov 2026, digging for the fish: how long E's held and how far the digging's heard (m); and E at a
## rim from this far (his mouth, m) and this far round from facing it (degrees, judged from his middle).
const RUMMAGE_TIME := 3.5
const RUMMAGE_NOISE := 2.5
const DIG_REACH := 0.6
const DIG_FACING := 110.0
## Eating it: how long E's held, in how many bites, how far the munching's heard (m), how hard a chomp
## squashes it; and only while nobody's seen him for EAT_UNSEEN (s) and he's standing still (under
## EAT_STILL, m/s).
const EAT_FOR := 2.4
const BITES := 3
const EAT_NOISE := 0.8
const FISH_SQUASH := 0.3
const EAT_UNSEEN := 1.0
const EAT_STILL := 0.3
## The cooler inside, in its model's space (cooler.glb's body: 0.54 x 0.28 x 0.34 m): half its width, its rim's
## height and half its depth; the liner's walls; how high the ice comes; how many cubes lie on it; the cans
## (where, colour, tilt about x and z) and how tall they are.
const INSIDE := Vector3(0.27, 0.28, 0.17)
const WALL := 0.02
const ICE_TOP := 0.13
const ICE_CUBES := 34
const CANS := [[Vector3(-0.15, 0.09, -0.06), Color("b8382f"), 0.15, -0.2],
	[Vector3(0.14, 0.08, 0.07), Color("3d8a4f"), -0.25, 0.3]]
const CAN_TALL := 0.12
## The fish: the camping pack's model if it's on disk, and how long it is (m).
const FISH_MODEL := "res://assets/props/camping_pack/SM_Fish.glb"
const FISH_LONG := 0.24
## The ice flicked out as he digs: its size (m), how often (s, from and to), and how long it lies before it
## melts away, and the melting (s).
const CHIP_SIZE := 0.028
const CHIP_EVERY := Vector2(0.1, 0.28)
const CHIP_LIES := 5.0
const CHIP_MELT := 0.8

const PACK := Color("3f7f86")
const PACK_DARK := Color("2f5f66")
const ZIP := Color("d8c27a")
const BAG := Color("f4f1e6")
const BAG_BAND := Color("4f7fc4")
const LINER := Color("e6e9e4")
const ICE := Color("d9eef3")
const ICE_DEEP := Color("b4d6e2")
const CAN_TOP := Color("c9ccce")
const FISH_BACK := Color("5e7d70")
const FISH_BELLY := Color("c7cfc2")
const FISH_EYE := Color("1c1c1c")
const BONE := Color("eae3d2")

## Set before it's added (campsite.gd): the camp, the to-do list, where the fire is
## (x, z), and the props the puzzles use.
var camp
var tasks
var fire := Vector2.ZERO
var cooler: Node3D
var speaker: Node3D
## Since 30 Nov 2026: the stump it stands on (campsite.gd).
var stump: StaticBody3D
var table: Node3D

## True while the speaker's up on its stump and the music can play.
var music_on := true
var bag: RigidBody3D
## Since 27 Nov 2026: the fish, under the ice in the cooler, then in his mouth or paws (player.gd `snack`).
var fish: Node3D
## Where the fish lies under the ice (on its side, a little tipped), and where it's held: in his mouth,
## across his jaws on a slant, its tail end drooping, so it shows from the side as well as from above; and
## in his paws as he eats it, the same way (each in their own space, as if at his scale of 1: `_hold_fish`
## takes out the rig's scale, so it's FISH_LONG long wherever it is).
const FISH_IN_ICE := Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, 0.15) * Basis(Vector3.RIGHT, PI * 0.5),
	Vector3(0.02, ICE_TOP - 0.006, -0.01))
const FISH_IN_MOUTH := Transform3D(Basis(Vector3.UP, 0.65) * Basis(Vector3.BACK, -0.3), Vector3(0.0, -0.015, -0.03))
const FISH_IN_PAWS := Transform3D(Basis(Vector3.UP, 0.7), Vector3.ZERO)

var _player: Player
var _backpack: StaticBody3D
var _zipper: Interactable
var _pull: Node3D
var _flap: Node3D
var _unzipped := false
## The speaker (since 30 Nov 2026): where it stands on its stump; the shove; whether it's off the stump (lying, or in his
## hands); how far it's got toppling (s, -1 when it isn't); the way it falls (one of its faces' outward ways, level),
## where that foot edge was and lands, and how far it twists; its rocking (degrees as rad, and how fast), how long he's
## shoved this hold and where that is in a shove; who has it in his hands, his skeleton, and where it was from his
## hands as he took hold; and its light.
var _home := Transform3D()
var _shove: Interactable
var _down := false
var _fall_t := -1.0
var _way := Vector3.ZERO
var _edge_from := Vector3.ZERO
var _edge_to := Vector3.ZERO
var _twist := 0.0
var _topple_from := 0.0
var _rock_angle := 0.0
var _rock_v := 0.0
var _rock_clock := 0.0
var _rock_phase := 0.0
var _held_by: Node3D
var _held_sk: Skeleton3D
var _grip_from := Transform3D()
var _setting := false
var _led: Node3D
var _dirt_mesh: Mesh
var _dirt_rng := RandomNumberGenerator.new()
## Shoving, he's let through the stump and the speaker (they're solid to him otherwise), as he's let through the pot's
## post (camp_fire.gd): up on his hind legs his paws are at its foot, where his body can't otherwise get.
var _let_through := false
var _cut_at := -INF
var _lid: Node3D
var _lid_spot: Interactable
var _lid_open := false
var _lid_t := 0.0
var _lid_by_man := false
var _forgot := false
var _was_drinking := false
var _crinkle_t := 0.0
var _rng := RandomNumberGenerator.new()
var _inside: Node3D
var _digs: Array[Interactable] = []
var _munch: Interactable
var _fish_found := false
var _bitten := 0.0
var _sat := false
var _chips: Array[Dictionary] = []
var _chip_t := 0.0
var _chip_mesh: Mesh


func _ready() -> void:
	_rng.seed = 5
	_build_backpack()
	_build_shove()
	_build_cooler()


func _physics_process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		if _player == null:
			return
	_stash_check()
	# The bag crinkles while he runs with it.
	_crinkle_t -= delta
	if _player.held == bag and _player.running and _crinkle_t <= 0.0:
		_crinkle_t = CRINKLE_EVERY
		camp.noise(_player.global_position, CRINKLE)
	_music(delta)
	_cooler_routine(delta)


# --- Loot ------------------------------------------------------------------------

## A thing of the campers' that he can carry off: in `groups`, worth task `task` once
## it's in his stash, and put back by `reset` if he's caught with it.
func _loot(mesh: Mesh, size: Vector3, task: String, reset: Callable, hold_offset: Vector3) -> RigidBody3D:
	var body := RigidBody3D.new()
	body.mass = 0.2
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	body.add_child(mi)
	body.set_meta("grab_radius", maxf(size.x, size.z) * 0.5)
	body.set_meta("hold_offset", hold_offset)
	body.set_meta("hold_rotation", Vector3.ZERO)
	if task != "":
		body.set_meta("camp_loot", task)
	body.set_meta("reset", reset)
	body.continuous_cd = true
	camp.add_child(body)
	return body


## Out of play, kept where it is: frozen, solid to nothing, not to be grabbed.
func lift(item: RigidBody3D) -> void:
	if not item.has_meta("camp_layers"):
		item.set_meta("camp_layers", Vector2i(item.collision_layer, item.collision_mask))
	item.freeze = true
	item.collision_layer = 0
	item.collision_mask = 0
	item.remove_from_group("grabbable")


## Back in play at `at`: solid, falling, his to grab.
func put_down(item: RigidBody3D, at: Vector3) -> void:
	if item.get_parent() != camp:
		item.reparent(camp, true)
	item.global_transform = Transform3D(Basis(), at + Vector3.UP * 0.05)
	var layers: Vector2i = item.get_meta("camp_layers", Vector2i(1, 1))
	item.collision_layer = layers.x
	item.collision_mask = layers.y
	item.freeze = false
	item.add_to_group("grabbable")
	item.reset_physics_interpolation()


## Where a thing of theirs belongs, for carrying it home (camp_person.gd TAKE): the bag at
## the backpack.
func home_of(item: Node3D) -> Vector3:
	if item == bag and _backpack:
		return _backpack.global_position
	return fire_point()


## The fire's place, for anything else of theirs.
func fire_point() -> Vector3:
	return Vector3(fire.x, 0.0, fire.y)


## Snatched back from him (camp_person.gd TAKE): it goes home and its puzzle resets.
func take_back(item: RigidBody3D) -> void:
	if item.get_parent() != camp:
		item.reparent(camp, true)
	var reset: Callable = item.get_meta("reset", Callable())
	if reset.is_valid():
		reset.call()


## Loot lying in his stash at his tree ticks its task off.
func _stash_check() -> void:
	for item: RigidBody3D in [bag]:
		if item == null or not item.has_meta("camp_loot") or item == _player.held or item.get_parent() != camp:
			continue
		var p := item.global_position - Forest.HOME
		if Vector2(p.x, p.z).length() < Forest.DEN_RADIUS:
			tasks.done(item.get_meta("camp_loot"))
			item.remove_meta("camp_loot")


# --- Steal the marshmallows ------------------------------------------------------

func _build_backpack() -> void:
	_backpack = StaticBody3D.new()
	_backpack.position = _at(BACKPACK)
	_backpack.rotation.y = deg_to_rad(BACKPACK_FACING)
	camp.add_child(_backpack)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(LowPoly.loft(
		[Vector3(0, 0, 0), Vector3(0, 0.05, 0), Vector3(0, 0.3, 0), Vector3(0, 0.38, -0.01), Vector3(0, 0.4, -0.02)],
		[Vector2(0.14, 0.08), Vector2(0.16, 0.1), Vector2(0.16, 0.1), Vector2(0.14, 0.085), Vector2(0.1, 0.05)],
		8, LowPoly.solid(PACK)), 0, Transform3D.IDENTITY)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, 0.15, 0.1)), Vector3(0.22, 0.15, 0.05), PACK_DARK)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, 0.31, 0.095)), Vector3(0.24, 0.012, 0.012), ZIP)
	for x: float in [-0.08, 0.08]:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(x, 0.22, -0.11)), Vector3(0.04, 0.32, 0.02), PACK_DARK)
	_mesh(LowPoly.commit(st), _backpack)
	# The flap over the top, which lifts when it's unzipped, and the zip's pull.
	_flap = Node3D.new()
	_flap.position = Vector3(0, 0.4, -0.04)
	_backpack.add_child(_flap)
	_mesh(LowPoly.box(Vector3(0.24, 0.025, 0.16), PACK_DARK), _flap).position = Vector3(0, 0.0, 0.07)
	_pull = _mesh(LowPoly.box(Vector3(0.03, 0.045, 0.012), ZIP), _backpack)
	_pull.position = Vector3(-0.12, 0.29, 0.105)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.34, 0.42, 0.22)
	col.shape = shape
	col.position = Vector3(0, 0.21, 0)
	_backpack.add_child(col)
	_zipper = Interactable.new()
	_zipper.hold_time = ZIP_TIME
	_zipper.noise = ZIP_NOISE
	_zipper.camp = camp
	_zipper.prompt_height = 0.25
	_zipper.position = Vector3(0, 0.3, 0.2)
	# Since 26 Nov 2026, as the camp's other tasks: only once the tutorial has put them on the list.
	_zipper.enabled = func() -> bool: return not _unzipped and tasks != null and tasks.revealed
	_zipper.progressed.connect(func(f: float) -> void: _pull.position.x = lerpf(-0.12, 0.12, f))
	_zipper.finished.connect(_unzip)
	_backpack.add_child(_zipper)

	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	LowPoly.add_box(st2, Transform3D.IDENTITY, Vector3(0.16, 0.07, 0.11), BAG)
	LowPoly.add_box(st2, Transform3D.IDENTITY, Vector3(0.165, 0.074, 0.04), BAG_BAND)
	bag = _loot(LowPoly.commit(st2), Vector3(0.16, 0.07, 0.11), "marshmallows", _reset_backpack,
		Vector3(0, -0.04, -0.06))
	bag.add_to_group("food")
	_reset_backpack()


## He's started eating the bag (camp_food.gd, since 8 Dec 2026): it's his snack now, so the bag itself is out of play
## for good, and if its task wasn't done, eating it does it, as getting it home would.
func bag_eaten(_body: RigidBody3D) -> void:
	if bag.has_meta("camp_loot"):
		tasks.done(bag.get_meta("camp_loot"))
		bag.remove_meta("camp_loot")
	lift(bag)
	bag.visible = false


## Unzipped: the flap lifts and the bag tumbles out at his feet.
func _unzip() -> void:
	_unzipped = true
	_flap.rotation.x = deg_to_rad(-110.0)
	bag.visible = true
	put_down(bag, _backpack.global_transform * Vector3(0, 0.2, 0.3))
	bag.apply_central_impulse(_backpack.global_basis.z * 0.08 + Vector3.UP * 0.1)


## Zipped back up with the bag inside.
func _reset_backpack() -> void:
	_unzipped = false
	_flap.rotation.x = 0.0
	_pull.position.x = -0.12
	_zipper.reset()
	lift(bag)
	bag.global_transform = _backpack.global_transform * Transform3D(Basis(), Vector3(0, 0.22, 0))
	bag.visible = false
	bag.reset_physics_interpolation()
	if not bag.has_meta("camp_loot") and not tasks.is_done("marshmallows"):
		bag.set_meta("camp_loot", "marshmallows")


# --- Music off -------------------------------------------------------------------

## The speaker on its stump (campsite.gd): E at it to shove it off, from the side he comes to it from.
func _build_shove() -> void:
	_home = speaker.global_transform
	_led = speaker.get_meta("led", null)
	_dirt_rng.seed = 30
	_dirt_mesh = LowPoly.box(Vector3.ONE * DIRT_SIZE, DIRT_COLOR)
	_shove = Interactable.new()
	_shove.hold_time = SHOVE_TIME
	_shove.noise = SHOVE_NOISE
	_shove.camp = camp
	_shove.reach = SHOVE_REACH
	_shove.facing = SHOVE_FACING
	_shove.push = true
	_shove.prompt_height = 0.75
	_shove.enabled = func() -> bool: return standing() and tasks != null and tasks.revealed
	_shove.finished.connect(_knock_off)
	camp.add_child(_shove)
	_shove.global_position = _home.origin + Vector3(0.0, 0.0, SHOVE_AT)


## True while it's up on its stump, not toppling.
func standing() -> bool:
	return not _down and _fall_t < 0.0


## True while it's off its stump: toppling, lying there, or in the low-poly man's hands.
func lying() -> bool:
	return not standing()


## Shoved off: it topples away from him, onto the face toward the way he shoved it.
func _knock_off() -> void:
	_shove.reset()
	_way = _face_way(_home.origin - _player.global_position)
	_edge_from = _home.origin + _way * _half(_way)
	_edge_to = Vector3(_home.origin.x, 0.0, _home.origin.z) + _way * (camp.SPEAKER_STUMP.x + CLEAR)
	_twist = deg_to_rad(TWIST) * _dirt_rng.randf_range(-1.0, 1.0)
	_topple_from = _rock_angle
	_rock_angle = 0.0
	_rock_v = 0.0
	_fall_t = 0.0


## As it lands: the music stops, and its light goes out.
func _music_off() -> void:
	if not music_on:
		return
	music_on = false
	_cut_at = camp.clock
	if camp.party:
		camp.party.stop()
	if camp.music:
		camp.music.stream_paused = true
	if _led:
		_led.visible = false
	tasks.done("music")
	# Everyone notices the quiet and wonders what happened to the music; the dancers
	# stop dead first, which gives him a moment to get away. It's no lead for the occupancy map (since 10 Dec 2026,
	# camp_leads.gd): it tells them nothing of where he is.
	camp.noise(speaker.global_position, SILENCE_HEARD, FREEZE, false, false)


## Back up on its stump: the music comes on again, from where it stopped, and its light.
func _music_on() -> void:
	if music_on:
		return
	music_on = true
	if _led:
		_led.visible = true
	if camp.party:
		camp.party.play()
	# The level's music plays from the speaker too (main.gd MUSIC_NEAR).
	if camp.music:
		camp.music.stream_paused = false


# --- For the low-poly man, setting it back up (camp_person.gd FIX) -----------------

## Where he stands to lift it as it lies, coming from `from`: LIFT_OFF out to the side of it, on the ground, so it lies
## across his front.
func lift_spot(from: Vector3) -> Vector3:
	var mid := speaker_middle()
	var side := Vector3.UP.cross(_way).normalized()
	if (from - mid).dot(side) < 0.0:
		side = -side
	return Vector3(mid.x, 0.0, mid.z) + side * LIFT_OFF


## Where he stands to set it down on its stump, coming from `from`: LIFT_OFF out from the stump's middle his way.
func set_spot(from: Vector3) -> Vector3:
	var out := Vector3(from.x - _home.origin.x, 0.0, from.z - _home.origin.z)
	if out.length() < 0.05:
		out = _home.basis.z
	return Vector3(_home.origin.x, 0.0, _home.origin.z) + out.normalized() * LIFT_OFF


## Its middle, wherever it is, and the stump's middle on the ground.
func speaker_middle() -> Vector3:
	return speaker.global_transform * Vector3(0.0, camp.SPEAKER_SIZE.y * 0.5, 0.0)


func stump_at() -> Vector3:
	return Vector3(_home.origin.x, 0.0, _home.origin.z)


## True while it's in `man`'s hands.
func held_by(man: Node3D) -> bool:
	return _held_by == man


## Into `man`'s hands, from where it lies (his `lift` at its grip): it comes up into his hold as he stands.
func take_up(man: Node3D) -> void:
	var skeletons := man.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty() or _held_by:
		return
	_held_by = man
	_held_sk = skeletons[0]
	_setting = false
	_grip_from = _hands(man).affine_inverse() * speaker.global_transform
	_solid(false)
	speaker.reparent(_held_sk, true)
	speaker.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	_place_held()
	speaker.reset_physics_interpolation()


## He's setting it down on the stump (his `lift` played back): it goes from his hands onto it.
func setting_down(man: Node3D) -> void:
	if _held_by == man:
		_setting = true


## On the stump, out of his hands at his `lift`'s grip: up where it stood, and the music's on.
func put_back(man: Node3D) -> void:
	if _held_by != man:
		return
	_held_by = null
	_setting = false
	speaker.reparent(camp, true)
	speaker.global_transform = _home
	speaker.reset_physics_interpolation()
	_solid(true)
	_down = false
	_music_on()


## Interrupted with it in his hands (a fright): it's put down in front of him, lying across his way, and left for him to
## come back for.
func let_go_of(man: Node3D) -> void:
	if _held_by != man:
		return
	_held_by = null
	_setting = false
	speaker.reparent(camp, true)
	var ahead := Vector3(man.global_basis.z.x, 0.0, man.global_basis.z.z).normalized()
	_way = Vector3.UP.cross(ahead).normalized()
	var at: Vector3 = Vector3(man.global_position.x, 0.0, man.global_position.z) + ahead * 0.5 - _way * camp.SPEAKER_SIZE.y * 0.5
	speaker.global_transform = _tipped(PI * 0.5, at)
	speaker.reset_physics_interpolation()
	_solid(true)


## Its collider on or off (off while it's in his hands, so it doesn't stop him or anyone).
func _solid(on: bool) -> void:
	var body := speaker as CollisionObject3D
	if body == null:
		return
	if not body.has_meta("layers"):
		body.set_meta("layers", Vector2i(body.collision_layer, body.collision_mask))
	var layers: Vector2i = body.get_meta("layers")
	body.collision_layer = layers.x if on else 0
	body.collision_mask = layers.y if on else 0


func _music(delta: float) -> void:
	# The shove's spot, where his paws go: at the stump's rim on his side (not while he's at it).
	if standing() and not _shove.working:
		var to := _player.global_position - _home.origin
		to.y = 0.0
		if to.length() > 0.05:
			_shove.global_position = _home.origin + to.normalized() * SHOVE_AT
	# Let through while he shoves, and till he's stepped clear of the stump after (so he isn't shoved out of it).
	var through: bool = _shove.working or (_let_through and _player != null
		and Vector2(_player.global_position.x - _home.origin.x, _player.global_position.z - _home.origin.z).length() < CLEAR_OF)
	if through != _let_through and _player:
		_let_through = through
		for body: Node in [stump, speaker]:
			if body is PhysicsBody3D:
				if through:
					_player.add_collision_exception_with(body)
				else:
					_player.remove_collision_exception_with(body)
	if standing():
		_rock(delta)
	elif _fall_t >= 0.0:
		_topple(delta)
	# Someone goes to set it back up.
	if _down and _held_by == null and _fall_t < 0.0 and camp.clock - _cut_at > FIX_AFTER:
		camp.dancers[0].fix(self)


## Shoved at: each of his shoves kicks its near edge up, more as the hold fills, and it drops back onto the stump with
## a clack and a little bounce; let go, it drops back the same way.
func _rock(delta: float) -> void:
	var p: float = _shove.progress
	if _shove.working:
		_rock_clock += delta
		_way = _face_way(_home.origin - _player.global_position)
		var phase := fposmod(ROCK_RATE * _rock_clock - ROCK_LAG / TAU, 1.0)
		if phase < _rock_phase and _rock_angle < deg_to_rad(0.5):
			# A shove: up it goes, as high as the hold has got to.
			_rock_v = sqrt(2.0 * ROCK_FALL * deg_to_rad(ROCK) * clampf(p, 0.0, 1.0))
		_rock_phase = phase
	else:
		_rock_clock = 0.0
		_rock_phase = 0.0
	if _rock_angle > 0.0 or _rock_v > 0.0:
		_rock_v -= ROCK_FALL * delta
		_rock_angle += _rock_v * delta
		if _rock_angle <= 0.0:
			# Back down on the stump: a clack, and a little bounce if it came down hard enough.
			_rock_angle = 0.0
			_rock_v = -_rock_v * ROCK_BOUNCE if _rock_v < -0.4 else 0.0
	if _rock_angle <= 0.0:
		if speaker.global_transform != _home:
			speaker.global_transform = _home
		return
	speaker.global_transform = _tipped(_rock_angle, _home.origin + _way * _half(_way))


## Toppling off: over its foot's far edge, slow and then faster; that edge slips off the stump's rim and drops to the
## ground as it falls; landing flat, the music stops and the dirt flies; then it bounces, sliding on and twisting a
## little, and lies there.
func _topple(delta: float) -> void:
	_fall_t += delta
	if _fall_t < TOPPLE:
		var u := _fall_t / TOPPLE
		var angle := lerpf(_topple_from, PI * 0.5, TOPPLE_PUSH * u + (1.0 - TOPPLE_PUSH) * pow(u, TOPPLE_EASE))
		var edge := _edge_from
		if _fall_t > SLIP_AT:
			var v := (_fall_t - SLIP_AT) / (TOPPLE - SLIP_AT)
			var out := _edge_from.lerp(_edge_to, 1.0 - (1.0 - v) * (1.0 - v))
			edge = Vector3(out.x, _edge_from.y * (1.0 - v * v), out.z)
		speaker.global_transform = _tipped(angle, edge)
		return
	if not _down:
		_down = true
		_music_off()
		_kick_dirt()
	# The bounces, one after another, each a lift of its top end off the ground and back down.
	var t := _fall_t - TOPPLE
	var back := 0.0
	var total := 0.0
	for bounce: Array in BOUNCES:
		var length: float = bounce[1]
		if t >= total and t < total + length:
			back = deg_to_rad(bounce[0]) * sin(PI * (t - total) / length)
		total += length
	var on := smoothstep(0.0, total, t)
	var lie := _tipped(PI * 0.5 - back, _edge_to + _way * SLIDE * on)
	var mid: Vector3 = lie * Vector3(0.0, camp.SPEAKER_SIZE.y * 0.5, 0.0)
	mid.y = 0.0
	var turn := Transform3D(Basis(Vector3.UP, _twist * on), Vector3.ZERO)
	speaker.global_transform = Transform3D(Basis(), mid) * turn * Transform3D(Basis(), -mid) * lie
	if t >= total:
		_fall_t = -1.0
		# Lying there, twisted as it came to rest: the way it lies, for lifting it (lift_spot).
		_edge_to = Transform3D(Basis(), mid) * turn * Transform3D(Basis(), -mid) * (_edge_to + _way * SLIDE)
		_way = _way.rotated(Vector3.UP, _twist)


## A puff of dirt where it lands: clods kicked up off the ground along it, out to either side, falling back and lying a
## moment (they fly as the cooler's ice does: `_chips_fly`).
func _kick_dirt() -> void:
	var along := _way
	var across := Vector3.UP.cross(_way).normalized()
	for i in DIRT:
		var node := MeshInstance3D.new()
		node.mesh = _dirt_mesh
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		camp.add_child(node)
		var at: Vector3 = _edge_to + along * _dirt_rng.randf_range(0.0, camp.SPEAKER_SIZE.y)
		var side := 1.0 if _dirt_rng.randf() < 0.5 else -1.0
		node.global_position = at + across * side * camp.SPEAKER_SIZE.x * 0.5 + Vector3.UP * 0.02
		var v := across * side * _dirt_rng.randf_range(0.4, 1.0) + along * _dirt_rng.randf_range(-0.3, 0.5) \
			+ Vector3.UP * _dirt_rng.randf_range(0.8, 1.6)
		var size := _dirt_rng.randf_range(0.6, 1.3)
		node.scale = Vector3.ONE * size
		_chips.append({"node": node, "v": v, "spin": Vector3(_dirt_rng.randf_range(-14, 14), _dirt_rng.randf_range(-14, 14),
			0.0), "down": -1.0, "size": size, "lies": 0.6})


## In his hands, each frame as he's drawn (presentation): coming up from where it lay into his hold as he stands with it
## (his `lift`, from its grip to LIFT_STAND), in his hold as he carries it, and going down onto the stump as he plays it
## back. Set in his skeleton's space, so it's drawn with his hands whatever the frame rate, as the keeper's log is.
func _place_held() -> void:
	if _held_by == null or not is_instance_valid(_held_sk):
		return
	var hands := _hands(_held_by)
	var hold := hands * Transform3D(Basis(), Vector3(0.0, HOLD_UP, HOLD_OUT))
	var want := hold
	var anim: AnimationPlayer = _held_by.get("anim")
	var at: float = anim.current_animation_position if anim and anim.current_animation == "lift" else -1.0
	var grip: float = _held_by.LIFT_GRIP
	var stand: float = _held_by.LIFT_STAND
	if _setting:
		if at >= 0.0:
			want = hold.interpolate_with(_home, smoothstep(stand, grip, at))
	elif at >= 0.0:
		want = (hands * _grip_from).interpolate_with(hold, smoothstep(grip, stand, at))
	speaker.transform = _held_sk.global_transform.affine_inverse() * want


## His hands, in the camp's space: the middle of his two palms (camp_person.gd LOG_PALMS), turned the way he faces.
func _hands(man: Node3D) -> Transform3D:
	var at := Vector3.ZERO
	var palms: Dictionary = man.LOG_PALMS
	for bone: String in ["mano_L", "mano_R"]:
		var palm: Vector3 = palms[bone][0]
		at += _held_sk.global_transform * (_held_sk.get_bone_global_pose(_held_sk.find_bone(bone)) * palm) * 0.5
	return Transform3D(Basis(Vector3.UP, man.global_rotation.y), at)


## It as it stands on its stump, turned `angle` (rad) over the edge of its foot on the side `_way` (level), with that
## edge moved to `edge`.
func _tipped(angle: float, edge: Vector3) -> Transform3D:
	var axis := Vector3.UP.cross(_way).normalized()
	var pivot := _home.origin + _way * _half(_way)
	var rel := Transform3D(_home.basis, _home.origin - pivot)
	return Transform3D(Basis(), edge) * Transform3D(Basis(axis, angle), Vector3.ZERO) * rel


## Of its four sides' outward ways (level), the one nearest `toward`.
func _face_way(toward: Vector3) -> Vector3:
	var flat := Vector3(toward.x, 0.0, toward.z)
	if flat.length() < 0.01:
		flat = _home.basis.z
	var best := Vector3.ZERO
	for axis: Vector3 in [_home.basis.x, -_home.basis.x, _home.basis.z, -_home.basis.z]:
		var way := Vector3(axis.x, 0.0, axis.z).normalized()
		if best == Vector3.ZERO or way.dot(flat) > best.dot(flat):
			best = way
	return best


## How far its side on the way `way` (level) is from its middle (m).
func _half(way: Vector3) -> float:
	var size: Vector3 = camp.SPEAKER_SIZE
	return absf(way.dot(_home.basis.x.normalized())) * size.x * 0.5 + absf(way.dot(_home.basis.z.normalized())) * size.z * 0.5


# --- Raid the cooler -------------------------------------------------------------

func _build_cooler() -> void:
	# The lid, its handle and the handle's posts turn together on a hinge along the lid's back edge.
	var model := cooler.get_child(0) as Node3D
	_lid = Node3D.new()
	_lid.name = "LidHinge"
	_lid.position = Vector3(0, 0.28, -0.18)
	model.add_child(_lid)
	for part in model.find_children("*", "MeshInstance3D", true, false):
		if part.name.contains("Lid") or part.name.contains("Handle") or part.name.contains("Post"):
			part.reparent(_lid, true)
	_lid_spot = Interactable.new()
	_lid_spot.hold_time = LID_TIME
	_lid_spot.noise = LID_NOISE
	_lid_spot.camp = camp
	_lid_spot.reach = 0.65
	_lid_spot.prompt_height = 0.2
	# Since 24 Nov 2026 the cooler's up on the picnic table (campsite.gd PICNIC): the lid's noses open from
	# up there only (`up_with_cooler`), from any side of it, so the spot is the lid's middle, not its front.
	_lid_spot.position = Vector3(0, 0.36, 0.0)
	_lid_spot.facing = LID_FACING
	_lid_spot.enabled = func() -> bool: return not _lid_open and up_with_cooler() and tasks != null and tasks.revealed
	_lid_spot.finished.connect(func() -> void:
		_lid_open = true
		_lid_by_man = false)
	cooler.add_child(_lid_spot)
	# Since 27 Nov 2026: open inside, with the ice, the cans and the fish in it, and a spot to dig at on its
	# east and west rims, each facing in (its -Z across the cooler).
	_hollow(model)
	_inside = _build_inside()
	model.add_child(_inside)
	fish = _build_fish()
	_inside.add_child(fish)
	for side: float in [1.0, -1.0]:
		var dig := Interactable.new()
		dig.dig = true
		dig.hold_time = RUMMAGE_TIME
		dig.noise = RUMMAGE_NOISE
		dig.camp = camp
		dig.reach = DIG_REACH
		dig.facing = DIG_FACING
		dig.prompt_height = 0.12
		dig.transform = Transform3D(Basis(Vector3.UP, side * PI * 0.5), Vector3(side * INSIDE.x, INSIDE.y, 0.0))
		dig.enabled = func() -> bool: return _lid_t > 0.8 and not _fish_found and up_with_cooler() \
			and tasks != null and tasks.revealed and _player != null and _player.snack == null
		dig.finished.connect(_found_fish)
		cooler.add_child(dig)
		_digs.append(dig)
	_chip_mesh = LowPoly.box(Vector3.ONE * CHIP_SIZE, ICE)
	_reset_cooler()


## The cooler's body was a solid box: its top comes off, so it's open inside, and its sides keep their paint
## (materials/cooler_body.tres, untouched). The liner goes inside it (_build_inside).
func _hollow(model: Node3D) -> void:
	var body := model.find_child("Cooler_Body", true, false) as MeshInstance3D
	if body == null or body.mesh == null:
		return
	var arrays := body.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if index.is_empty():
		for i in verts.size():
			index.append(i)
	var kept := PackedInt32Array()
	for t in range(0, index.size(), 3):
		var a := verts[index[t]]
		var b := verts[index[t + 1]]
		var c := verts[index[t + 2]]
		var up := absf((b - a).cross(c - a).normalized().y) > 0.9
		if up and minf(a.y, minf(b.y, c.y)) > INSIDE.y - 0.01:
			continue
		kept.append_array([index[t], index[t + 1], index[t + 2]])
	arrays[Mesh.ARRAY_INDEX] = kept
	var open := ArrayMesh.new()
	open.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	open.surface_set_material(0, body.mesh.surface_get_material(0))
	body.mesh = open


## Inside the cooler, in its model's space: a white liner (its walls WALL thick, a hair inside its sides, and
## their tops the rim), ice heaped on its floor, and two cans standing in it.
func _build_inside() -> Node3D:
	var node := Node3D.new()
	node.name = "Inside"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := INSIDE - Vector3(0.001, 0.0, 0.001)
	var tall := h.y - WALL
	for side: float in [-1.0, 1.0]:
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(side * (h.x - WALL * 0.5), WALL + tall * 0.5, 0)),
			Vector3(WALL, tall, h.z * 2.0), LINER)
		LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, WALL + tall * 0.5, side * (h.z - WALL * 0.5))),
			Vector3(h.x * 2.0 - WALL * 2.0, tall, WALL), LINER)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, WALL * 0.5, 0)), Vector3(h.x * 2.0, WALL, h.z * 2.0), LINER)
	# The ice: a bed of it, and cubes tumbled on top.
	var floor_in := Vector2(h.x - WALL, h.z - WALL)
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0, (WALL + ICE_TOP) * 0.5, 0)),
		Vector3(floor_in.x * 2.0, ICE_TOP - WALL, floor_in.y * 2.0), ICE_DEEP)
	var rng := RandomNumberGenerator.new()
	rng.seed = 27
	for i in ICE_CUBES:
		var size := rng.randf_range(0.03, 0.05)
		var at := Vector3(rng.randf_range(-floor_in.x, floor_in.x) * 0.9, ICE_TOP + rng.randf_range(-0.005, 0.015),
			rng.randf_range(-floor_in.y, floor_in.y) * 0.85)
		var turn := Basis.from_euler(Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(0.0, TAU), rng.randf_range(-0.6, 0.6)))
		LowPoly.add_box(st, Transform3D(turn, at), Vector3.ONE * size, ICE if i % 3 != 0 else ICE_DEEP)
	_mesh(LowPoly.commit(st), node)
	for can: Array in CANS:
		var c := MeshInstance3D.new()
		var band: Color = can[1]
		c.mesh = LowPoly.loft([Vector3(0, 0, 0), Vector3(0, 0.006, 0), Vector3(0, CAN_TALL - 0.008, 0), Vector3(0, CAN_TALL, 0)],
			[Vector2(0.027, 0.027), Vector2(0.033, 0.033), Vector2(0.033, 0.033), Vector2(0.026, 0.026)], 8,
			func(segment: int, _side: int, _normal: Vector3) -> Color: return band if segment == 1 else CAN_TOP)
		c.transform = Transform3D(Basis.from_euler(Vector3(can[2], 0.0, can[3])), can[0])
		node.add_child(c)
	return node


## The fish, FISH_LONG long: the camping pack's if it's on disk (as camp_dressing.gd's props; its licence keeps
## it out of the repo), else one built here. Its length along x, its back up, its middle at the node.
func _build_fish() -> Node3D:
	var node := Node3D.new()
	node.name = "Fish"
	if ResourceLoader.exists(FISH_MODEL):
		var model := (load(FISH_MODEL) as PackedScene).instantiate() as Node3D
		var box := AABB(Vector3(-0.13, 0.0, -0.03), Vector3(0.265, 0.11, 0.06))
		for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			box = mi.get_aabb()
			for s in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
				if mat:
					var matte := mat.duplicate() as BaseMaterial3D
					matte.roughness = 1.0
					matte.metallic = 0.0
					matte.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
					matte.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
					mi.set_surface_override_material(s, matte)
		var k := FISH_LONG / box.size.x
		model.scale = Vector3.ONE * k
		model.position = -box.get_center() * k
		node.add_child(model)
	else:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var two_tone := func(_segment: int, _side: int, normal: Vector3) -> Color: return FISH_BACK if normal.y > 0.25 else FISH_BELLY
		var k := FISH_LONG / 0.26
		st.append_from(LowPoly.loft(
			[Vector3(-0.1, 0, 0) * k, Vector3(-0.07, 0, 0) * k, Vector3(0.0, 0.004, 0) * k, Vector3(0.08, 0.002, 0) * k,
				Vector3(0.12, -0.004, 0) * k],
			[Vector2(0.006, 0.012) * k, Vector2(0.012, 0.028) * k, Vector2(0.02, 0.045) * k, Vector2(0.016, 0.034) * k,
				Vector2(0.006, 0.01) * k], 6, two_tone), 0, Transform3D.IDENTITY)
		st.append_from(LowPoly.loft([Vector3(-0.098, 0, 0) * k, Vector3(-0.14, 0, 0) * k],
			[Vector2(0.004, 0.01) * k, Vector2(0.003, 0.045) * k], 4, LowPoly.solid(FISH_BACK)), 0, Transform3D.IDENTITY)
		for side: float in [-1.0, 1.0]:
			LowPoly.add_box(st, Transform3D(Basis(), Vector3(0.09, 0.012, side * 0.015) * k), Vector3(0.012, 0.012, 0.004) * k,
				FISH_EYE)
		_mesh(LowPoly.commit(st), node)
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.set_meta("grab_radius", FISH_LONG * 0.5)
	return node


## The lid shut, with the fish back under the ice (and out of his mouth if it was there), none of it eaten.
func _reset_cooler() -> void:
	_lid_open = false
	_lid_by_man = false
	_lid_spot.reset()
	for dig in _digs:
		dig.reset()
	_fish_found = false
	_bitten = 0.0
	if _munch:
		_munch.queue_free()
		_munch = null
	if _player and _player.snack == fish:
		_player.snack = null
		if _sat:
			_player.model.eating = false
			_player.model.eat_bite = -1.0
	_sat = false
	if fish.get_parent() != _inside:
		fish.reparent(_inside, false)
	fish.transform = FISH_IN_ICE
	fish.visible = true
	for chip: Dictionary in _chips:
		chip.node.queue_free()
	_chips.clear()


## The lid follows whether it's open; the low-poly man opens it for his drink and shuts
## it after, unless he forgets; while it's open he can dig in it for the fish.
func _cooler_routine(delta: float) -> void:
	var man = camp.dancers[0]
	var drinking: bool = man.activity() == "drink" and man.at_activity()
	if drinking and not _was_drinking:
		# He opens it (or finds it open), and may forget to shut it after.
		_lid_open = true
		_lid_by_man = true
		_forgot = _rng.randf() < FORGET
	elif not drinking and _was_drinking and _lid_by_man and not _forgot:
		_lid_open = false
		_lid_by_man = false
		_lid_spot.reset()
	_was_drinking = drinking
	_lid_t = move_toward(_lid_t, 1.0 if _lid_open else 0.0, delta * 3.0)
	_lid.rotation.x = deg_to_rad(LID_OPEN) * smoothstep(0.0, 1.0, _lid_t)
	# With the lid up, the fish sparkles as loot (thought_bubbles.gd "shiny") till he's found it.
	var shows := _lid_t > 0.8 and not _fish_found and not _digs.any(func(spot) -> bool: return spot.working)
	if shows != fish.is_in_group("shiny"):
		if shows:
			fish.add_to_group("shiny")
		else:
			fish.remove_from_group("shiny")
	# Ice flies out while he digs, up over the rim (presentation).
	_chip_t -= delta
	if _player and _player.model.rummaging and _chip_t <= 0.0:
		_chip_t = _rng.randf_range(CHIP_EVERY.x, CHIP_EVERY.y)
		_fling_chip(_player)
	_chips_fly(delta)


## Dug out (a dig spot's `finished`): he comes up with the fish in his mouth, and that's the task (since
## 27 Nov 2026; it was taking the sausages). Holding E eats it, once nobody's seen him lately.
func _found_fish() -> void:
	if _player == null or _fish_found:
		return
	_fish_found = true
	fish.remove_from_group("shiny")
	_hold_fish(_player.model.mouth, FISH_IN_MOUTH, Vector3.ONE)
	_player.take_snack(fish)
	tasks.done("cooler")
	_bitten = 0.0
	_munch = Interactable.new()
	_munch.hold_time = EAT_FOR
	_munch.noise = EAT_NOISE
	_munch.camp = camp
	_munch.prompt_height = 0.55
	_munch.enabled = can_eat_fish
	_munch.finished.connect(_ate_fish)
	_player.model.mouth.add_child(_munch)


## True while he could eat the fish he has: standing still on his feet, not hiding, and nobody's seen him
## for EAT_UNSEEN.
func can_eat_fish() -> bool:
	return _player != null and fish != null and _player.snack == fish and _player.hiding_in == null \
		and _player.is_on_floor() and Vector2(_player.velocity.x, _player.velocity.z).length() < EAT_STILL \
		and not camp.seen_within(EAT_UNSEEN)


## True while he sits eating the fish, E held (for the tests).
func eating_fish() -> bool:
	return _munch != null and _munch.working


## Eating the fish, E held: sat up with it in his paws, bite by bite (raccoon_model.gd `eating`, as the pizza
## and the marshmallow are eaten); in his mouth otherwise. It's shorter after each bite, squashed for a
## moment by the chomp. The model's eating is written only while he's at it, as camp_pizza.gd does.
func _process(_delta: float) -> void:
	# The speaker in the low-poly man's hands (since 30 Nov 2026).
	_place_held()
	if _munch == null or _player == null or _player.snack != fish:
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
	var since := phase - RaccoonEat.CHOMP
	var squash := FISH_SQUASH * (1.0 - since / 0.12) if sitting and since >= 0.0 and since < 0.12 else 0.0
	var left := 1.0 - 0.65 * bites / BITES
	_hold_fish(model.paws if sitting else model.mouth, FISH_IN_PAWS if sitting else FISH_IN_MOUTH,
		Vector3(left, 1.0 - squash, 1.0 + squash * 0.5))


## The fish in `hold` (his mouth or his paws) at `at`, stretched by `stretch` along its own axes, and
## FISH_LONG long in the world whatever the rig's scale there is.
func _hold_fish(hold: Node3D, at: Transform3D, stretch: Vector3) -> void:
	if fish.get_parent() != hold:
		fish.reparent(hold, false)
	var k := 1.0 / maxf(hold.global_basis.get_scale().x, 0.001)
	fish.transform = Transform3D(at.basis.scaled_local(stretch * k), at.origin)


func _ate_fish() -> void:
	var model = _player.model
	model.eating = false
	model.eat_bite = -1.0
	_sat = false
	# Its bones, left lying where he ate it.
	var bones := _fish_bones()
	camp.add_child(bones)
	var at: Vector3 = _player.global_position - _player.global_basis.z * (0.25 * _player.size)
	bones.global_transform = Transform3D(Basis(Vector3.UP, _player.rotation.y + PI * 0.5 + 0.3), at + Vector3.UP * 0.006)
	_player.snack = null
	fish.reparent(_inside, false)
	fish.visible = false
	if _munch:
		_munch.queue_free()
		_munch = null


## What's left of the fish: its head, spine, ribs and tail, off-white.
func _fish_bones() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var k := FISH_LONG / 0.26
	LowPoly.add_box(st, Transform3D(Basis(), Vector3(0.0, 0.004, 0) * k), Vector3(0.17, 0.006, 0.006) * k, BONE)
	for i in 6:
		var x := -0.06 + i * 0.024
		for side: float in [-1.0, 1.0]:
			LowPoly.add_box(st, Transform3D(Basis(Vector3.UP, side * 0.5), Vector3(x, 0.004, side * 0.014) * k),
				Vector3(0.004, 0.004, 0.03) * k, BONE)
	LowPoly.add_box(st, Transform3D(Basis(Vector3.UP, 0.2), Vector3(0.1, 0.01, 0) * k), Vector3(0.045, 0.02, 0.03) * k, BONE)
	LowPoly.add_box(st, Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(-0.1, 0.004, 0) * k), Vector3(0.03, 0.005, 0.03) * k,
		BONE)
	var mi := MeshInstance3D.new()
	mi.mesh = LowPoly.commit(st)
	mi.name = "FishBones"
	return mi


## A bit of ice flicked out of the cooler as he digs: from by his snout, inside, up over the rim and away.
func _fling_chip(player: Player) -> void:
	var node := MeshInstance3D.new()
	node.mesh = _chip_mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camp.add_child(node)
	var inward := -player.global_basis.z
	inward.y = 0.0
	inward = inward.normalized()
	var across := inward.cross(Vector3.UP)
	var from := player.global_position + inward * (0.3 * player.size) + Vector3.UP * (INSIDE.y - 0.03)
	node.global_position = from + across * _rng.randf_range(-0.06, 0.06)
	var out := (-inward * _rng.randf_range(0.1, 0.8) + across * _rng.randf_range(-1.0, 1.0)).normalized()
	var v := out * _rng.randf_range(0.5, 1.1) + Vector3.UP * _rng.randf_range(1.6, 2.3)
	var size := _rng.randf_range(0.7, 1.2)
	node.scale = Vector3.ONE * size
	_chips.append({"node": node, "v": v, "spin": Vector3(_rng.randf_range(-12, 12), _rng.randf_range(-12, 12), 0.0),
		"down": -1.0, "size": size})


## The flicked ice falls, bounces once off whatever it lands on, then lies there and melts away.
func _chips_fly(delta: float) -> void:
	var space := get_world_3d().direct_space_state
	for i in range(_chips.size() - 1, -1, -1):
		var chip: Dictionary = _chips[i]
		var node: MeshInstance3D = chip.node
		if chip.down >= 0.0:
			chip.down += delta
			var melt := clampf((chip.down - chip.get("lies", CHIP_LIES)) / CHIP_MELT, 0.0, 1.0)
			if melt >= 1.0:
				node.queue_free()
				_chips.remove_at(i)
			elif melt > 0.0:
				node.scale = Vector3.ONE * maxf(1.0 - melt, 0.01) * chip.size
			continue
		chip.v += Vector3.DOWN * 9.8 * delta
		var from := node.global_position
		var to: Vector3 = from + chip.v * delta
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
		if not hit.is_empty():
			to = hit.position + Vector3.UP * CHIP_SIZE * 0.4
			if chip.v.y < -1.2:
				chip.v = Vector3(chip.v.x * 0.4, -chip.v.y * 0.25, chip.v.z * 0.4)
			else:
				chip.down = 0.0
		elif to.y < -0.5:
			chip.down = chip.get("lies", CHIP_LIES) + CHIP_MELT
		node.global_position = to
		if chip.down < 0.0:
			node.rotation += chip.spin * delta


## True while he's up on the picnic table with the cooler (campsite.gd PICNIC): on its top, near the cooler.
func up_with_cooler() -> bool:
	if _player == null or cooler == null:
		return false
	var off := _player.global_position - cooler.global_position
	return off.y > -UP_SLACK and Vector2(off.x, off.z).length() < UP_NEAR


# --- Helpers ---------------------------------------------------------------------

func _at(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(fire.x + p.x, y, fire.y + p.y)


func _mesh(mesh: Mesh, parent: Node) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	parent.add_child(mi)
	return mi

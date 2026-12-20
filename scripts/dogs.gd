extends Node3D
## Level 2's dogs as a pack (since 18 Dec 2026; CHANGE-BRIEF.md, "what phase 5 of the city builds, its third piece, the
## dogs in the town"). Built by main.gd `_ready_city()`, with his scent (scent.gd). Each dog is dog.gd's; the pack holds
## what they share and decides the rest.
##
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "task 7, two dogs shut in the yards"; the author, "remove the big dog and we work
## with 2 dogs and trap the dog in one lot each", "any tasks can be done in any order in the city"), there are two, the
## tiny dog and the sausage dog; the big dog, its ears and the wrong tree are gone. Task 7, "Give the dogs a time-out",
## is theirs: each shut in a yard, lot 1's or lot 2's (dog_trap.gd).
##   - **Where they are** till they're loose: the tiny dog sitting in lot 3's yard by its west fence, next to the
##     birdbath's yard, the sausage dog asleep in lot 4's. They get out of their yards through their own squeeze (under
##     lot 3's gate, through lot 4's broken pickets): the town's walkways have a way through each for them alone
##     (SMALL_WAY, navigation links). No dog ever gets through the town fence's gap (C7).
##   - **Woken by a noise** (`heard_asleep`): any noise either of them hears asleep (his laugh, his running past, the
##     dominoes' clangs, a shout), at any point in the level. Then they're loose (`wake`). The birdbath's "Mind the dog"
##     was the tiny dog's, asleep next door, till the birdbath's task was taken out on 20 Dec 2026.
##   - **Loose** (`loose()`; also F1's "The dogs: after him"): they get up and are after him, the pack's first word of
##     him where he is.
##   - **Its word of him** (`word`): where the tiny dog last saw him; the sausage dog casts about toward it when it's lost
##     his trail. A bay (`bay_at`) brings the other.
##   - **Caught** (any loose dog touching him, dog.gd `touches()`; since 19 Dec 2026, CHANGE-BRIEF.md, "a dog that
##     catches him snaps, he bolts, and the chase goes on"): the canvas's "barked at, never bitten". The dog snaps and
##     yaps at him, and he leaps away at once as when the cook catches him (player.gd `startle`), dropping what he holds
##     but never the beanie, his keys his. That dog stands barking at him for dog.gd SNAP_BARK, his head start, then
##     it's after him again; the other dog hunts on. Till then a catch froze him for 2 s while both barked, and they
##     trotted back to the lane and started over.
##   - **Shut in** (`shut_in`, from dog_trap.gd as a yard's gate swings shut on it): a dog stays behind that gate barking
##     at it (dog.gd SHUT). With no dog loose, task 7 ticks (SHUT).
##   - **Their patch** (since 19 Dec 2026, CHANGE-BRIEF.md, "the dogs keep to the houses' lane and the park"; the author,
##     "the dogs need to stick until the house road", and of the options, "The lane and the park" and "Bark, then go to
##     sleep"): the back lane from the houses' west end to the east wall, the yards, and the pocket park (PATCH). They
##     never go off it (dog.gd `_go` keeps where it's going on it). With him off it (`EDGE`), each runs to the edge of
##     the lane or the park nearest him and barks after him there EDGE_BARK (or gives up EDGE_MOST after it set off),
##     then goes home to its own yard and lies down there (`HOME`); back on their patch meanwhile, they're after him
##     again. Once both are lying down they're asleep again, till a noise wakes them; one heard on their way home, with
##     him on their patch, sends them after him again.
## Their barks are noises the town hears (town_folk.gd `noise`). It writes nothing but its own: the dogs move
## themselves, and the gates are dog_trap.gd's.

const Dog := preload("res://scripts/dog.gd")
const Town := preload("res://scripts/town.gd")

enum State { ASLEEP, HUNT, EDGE, HOME, SHUT }

## The dogs, in the order they're built.
const KINDS := ["tiny", "sausage"]
## Where each lies or sits before they're loose, which way it faces, and its clip: the tiny dog in lot 3's yard by its
## west fence (next to the birdbath's yard), the sausage dog in lot 4's (the canvas's).
const RESTS := {
	"tiny": [Vector3(71.8, 0.0, -8.5), 0.0, "sit"],
	"sausage": [Vector3(86.0, 0.0, -8.0), -PI / 2.0, "sleep"],
}
## Where each goes back to and looks about with nobody to follow (the tiny dog, the sausage dog shut in): in the lane,
## in front of lots 1 and 2.
const HOMES := {
	"tiny": Vector3(62.0, 0.0, -0.5),
	"sausage": Vector3(64.0, 0.0, -0.5),
}
## Their patch (x and z): the back lane from the houses' west end to the east wall, the yards, the pocket park.
const PATCH: Array[Rect2] = [Rect2(50.5, -4.2, 43.8, 6.0), Rect2(50.5, -13.2, 40.0, 9.0), Rect2(54.5, 1.8, 35.0, 13.0)]
## Its edges he can leave by: the lane's and the park's (the yards' are fences and houses).
const EDGES: Array[Rect2] = [Rect2(50.5, -4.2, 43.8, 6.0), Rect2(54.5, 1.8, 35.0, 13.0)]
## With him off their patch: how far inside its edge they stop, how long each barks after him there before it goes home
## (or how long after it set off for the edge it gives up), and each one's side of the spot nearest him, so they don't
## stand in one another.
const EDGE_IN := 0.5
const EDGE_BARK := 3.0
const EDGE_MOST := 10.0
const EDGE_SIDE := {"tiny": Vector3(0.5, 0.0, 0.5), "sausage": Vector3(-0.5, 0.0, -0.5)}
## The lots' squeezes the small dogs get through (town.gd LOT_WAYS: lot 3's "under", lot 4's "broken"), and how far
## either side of the fence's line their way through starts.
const SQUEEZES := [78.7, 84.5]
const THROUGH := 0.5

## A test that measures something else near the yards sets this, as `Highway.held_off`: no noise wakes them, only
## `wake()` called directly (F1's points, the trap's `trap_now`).
static var held_off := false

## Set before it's added.
var player: Node3D
var folk: Node
var scent: Node
## The city's tasks (city_tasks.gd), for task 7.
var tasks: RefCounted
## The trees in town (city.gd `trees`: each "base", "r0"), for barking up the one he's up.
var trees: Array = []

var state := State.ASLEEP
var dogs: Array[Dog] = []
var sausage: Dog
var tiny: Dog
## The pack's last word of him, and when (INF none).
var word := Vector3.INF
var word_at := -INF
## Where a dog's baying, this tick or the last (INF none); the tree it's barking up ({} none); and whether he's there.
var bay_at := Vector3.INF
var bay_tree := {}
var bay_real := false
## While one of them is barking, and which.
var making_noise := false
var noise_dog: Dog
## The dog that cornered him, and how many times they have.
var cornered_by: Dog
var corners := 0
## What happened, for the tests: [physics tick, what].
var events: Array = []
## The game's own clock and tick, on the physics tick.
var clock := 0.0
var tick := 0

var _t := 0.0
var _bayed_tick := -1


func _ready() -> void:
	# After the dogs and he have moved, each tick.
	process_physics_priority = 2
	for kind: String in KINDS:
		var dog := Dog.new()
		dog.name = kind.capitalize() + "Dog"
		dog.kind = kind
		dog.pack = self
		dog.player = player
		dog.scent = scent
		dog.rest_at = RESTS[kind][0]
		dog.rest_facing = RESTS[kind][1]
		dog.rest_clip = RESTS[kind][2]
		add_child(dog)
		dogs.append(dog)
		set(kind, dog)
	for x: float in SQUEEZES:
		var link := NavigationLink3D.new()
		link.name = "Squeeze%d" % SQUEEZES.find(x)
		link.navigation_layers = Dog.SMALL_WAY
		link.bidirectional = true
		link.start_position = Vector3(x, 0.0, Town.YARD_Z.y + THROUGH)
		link.end_position = Vector3(x, 0.0, Town.YARD_Z.y - THROUGH)
		add_child(link)


func _physics_process(delta: float) -> void:
	clock += delta
	tick += 1
	_t += delta
	if _bayed_tick < tick - 1:
		bay_at = Vector3.INF
		bay_tree = {}
		bay_real = false
	match state:
		State.HUNT:
			if not in_patch(player.global_position):
				_to(State.EDGE)
				events.append([tick, "off their patch"])
				_edge()
			else:
				for dog in loose_dogs():
					if dog.state == Dog.State.HUNT and dog.touches():
						_snap(dog)
						break
		State.EDGE:
			if in_patch(player.global_position):
				events.append([tick, "back on their patch"])
				_after_him()
			elif loose_dogs().all(func(d: Dog) -> bool: return d.state == Dog.State.HOME or d.state == Dog.State.REST):
				_to(State.HOME)
				events.append([tick, "going home"])
			else:
				_edge()
		State.HOME:
			if loose_dogs().all(func(d: Dog) -> bool: return d.state == Dog.State.REST):
				_to(State.ASLEEP)
				events.append([tick, "asleep again"])


## The dogs not shut in a yard.
func loose_dogs() -> Array[Dog]:
	var out: Array[Dog] = []
	for dog in dogs:
		if dog.state != Dog.State.SHUT:
			out.append(dog)
	return out


## Woken, whatever woke them (`why` for the tests' log): loose.
func wake(why := "") -> void:
	if state != State.ASLEEP:
		return
	events.append([tick, "woken" + ("" if why.is_empty() else " by " + why)])
	loose()


## A noise one of them heard, asleep: they wake.
func heard_asleep(_at: Vector3) -> void:
	if state == State.ASLEEP and not held_off:
		wake("a noise")


## A noise one of them heard on its way home (or lying down already, the other on its way): with him on their patch,
## they're after him again.
func heard_going_home(_at: Vector3) -> void:
	if state == State.HOME and not held_off and in_patch(player.global_position):
		events.append([tick, "woken on the way home"])
		_after_him()


## True if `at` (level) is on their patch.
static func in_patch(at: Vector3) -> bool:
	var p := Vector2(at.x, at.z)
	for r: Rect2 in PATCH:
		if r.has_point(p):
			return true
	return false


## `at` if it's on their patch, or the nearest point on it (on `rects`, its parts), `inset` in from its edge.
static func on_patch(at: Vector3, inset := 0.0, rects: Array[Rect2] = PATCH) -> Vector3:
	if inset <= 0.0 and in_patch(at):
		return at
	var p := Vector2(at.x, at.z)
	var best := p
	var best_d := INF
	for r: Rect2 in rects:
		var g := r.grow(-inset)
		var q := Vector2(clampf(p.x, g.position.x, g.end.x), clampf(p.y, g.position.y, g.end.y))
		var d := q.distance_to(p)
		if d < best_d:
			best_d = d
			best = q
	return Vector3(best.x, at.y, best.y)


## Each loose dog not on its way home to its spot on the edge of the lane or the park nearest him, barking after him
## there.
func _edge() -> void:
	tell(player.global_position)
	var nearest := on_patch(player.global_position, EDGE_IN, EDGES)
	for dog in loose_dogs():
		if dog.state != Dog.State.HOME and dog.state != Dog.State.REST:
			dog.edge_at(on_patch(nearest + EDGE_SIDE[dog.kind], EDGE_IN, EDGES))


## After him again: woken where they lie, straight off where they stand.
func _after_him() -> void:
	_to(State.HUNT)
	tell(player.global_position)
	for dog in loose_dogs():
		if dog.state == Dog.State.REST:
			dog.loose()
		else:
			dog.hunt()


## Loose: they get up and are after him, their first word of him where he is.
func loose() -> void:
	if state != State.ASLEEP:
		return
	tell(player.global_position)
	_to(State.HUNT)
	events.append([tick, "loose"])
	for dog in dogs:
		dog.loose()


## Where he's been seen, now.
func tell(at: Vector3) -> void:
	word = Vector3(at.x, 0.0, at.z)
	word_at = clock


## A dog baying at `at` this tick, up `tree` ({} none); `real` if he's there. A bay at him this tick isn't taken over
## by one that isn't.
func bayed(at: Vector3, tree := {}, real := true) -> void:
	if not real and bay_real and _bayed_tick == tick:
		return
	bay_at = at
	bay_tree = tree
	bay_real = real
	_bayed_tick = tick


## A dog's bark (or yap), heard `radius` round from where it is.
func noise(dog: Dog, radius: float) -> void:
	making_noise = true
	noise_dog = dog
	if folk:
		folk.noise(dog.global_position, radius, 0.0, true)
	making_noise = false
	noise_dog = null


## The name of `tree`: the park's oak or maple.
static func tree_name(tree: Dictionary) -> String:
	if tree.is_empty():
		return ""
	var base: Vector3 = tree.base
	return "oak" if Vector2(base.x, base.z).distance_to(Town.OAK) < 0.5 else "maple"


## The tree whose trunk is within `within` of `at` (level), nearest first, or {}.
func tree_near(at: Vector3, within: float) -> Dictionary:
	var best := {}
	var best_d := within
	for tree: Dictionary in trees:
		var base: Vector3 = tree.base
		var d := Vector2(base.x - at.x, base.z - at.z).length()
		if d <= best_d:
			best_d = d
			best = tree
	return best


## `dog` shut in a yard by its gate (dog_trap.gd): behind the gate at `spot`, barking at it toward `gate` from now on.
## With no dog loose, task 7 ticks. Woken first, if they weren't (F1's and the tests' `trap_now`).
func shut_in(dog: Dog, spot: Vector3, gate: Vector3) -> void:
	if dog.state == Dog.State.SHUT:
		return
	if state == State.ASLEEP:
		wake("the trap")
	dog.shut(spot, gate)
	events.append([tick, dog.kind + " shut in"])
	if not loose_dogs().is_empty():
		return
	_to(State.SHUT)
	events.append([tick, "all shut in"])
	if tasks:
		tasks.done("dogs")


## Where their barking is, the van's catcher faces it (dog_van.gd): the middle of the dogs shut in, or INF.
func barking_at() -> Vector3:
	var shut := dogs.filter(func(d: Dog) -> bool: return d.state == Dog.State.SHUT)
	if shut.is_empty():
		return Vector3.INF
	var sum := Vector3.ZERO
	for dog: Dog in shut:
		sum += dog.global_position
	return sum / shut.size()


## `by` has caught him: it snaps and yaps at him, and he leaps away at once (dropping what he holds, never the beanie).
## It barks at him SNAP_BARK where it stands, then it's after him again; the other dog hunts on.
func _snap(by: Dog) -> void:
	cornered_by = by
	corners += 1
	events.append([tick, "caught by " + by.kind])
	tell(player.global_position)
	player.call("startle", by.global_position)
	by.snap_at()
	noise(by, by.spec.bark_heard)


func _to(to: State) -> void:
	state = to
	_t = 0.0

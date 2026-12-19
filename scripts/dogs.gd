extends Node3D
## Level 2's three dogs as a pack (since 18 Dec 2026; CHANGE-BRIEF.md, "what phase 5 of the city builds, its third
## piece, the dogs in the town"). Built by main.gd `_ready_city()`, with his scent (scent.gd). Each dog is dog.gd's; the
## pack holds what they share and decides the rest:
##   - **Where they are** till they're loose, as the canvas has them: the big dog asleep in the back lane by lot 2's open
##     gate, the tiny dog sitting in lot 3's yard, the sausage dog asleep in lot 4's. The two small dogs get out of their
##     yards through their own squeeze (under lot 3's gate, through lot 4's broken pickets), small enough: the town's
##     walkways have a way through each for them alone (SMALL_WAY, navigation links). The big dog is too big; and no dog
##     ever gets through the town fence's gap (C7).
##   - **Restless** (since 18 Dec 2026; CHANGE-BRIEF.md, "what phase 5 of the city builds, its fourth piece, the wrong
##     tree"): the canvas's "Once four are done the dogs grow restless: the next noise heard 6 m into the lane, or 40 s
##     later, wakes the big dog, and the finale starts." Once RESTLESS_AT of the town's six are done (city_tasks.gd
##     `town_done`), the next noise the big dog hears asleep in the lane, or RESTLESS_WAIT later, wakes it (`wake()`).
##     `wake()` is the finale's start, whenever it comes (task 5's splashing at the birdbath will call it early): Send
##     the dogs up the wrong tree goes on at the bottom of the screen (`add_finale`), and they're loose.
##   - **Loose** (`loose()`; also F1's "The dogs: after him"): they get up and are after him, the pack's first word of
##     him where he is.
##   - **Its word of him** (`word`): where the tiny dog last saw him or the big dog last heard him; the sausage dog casts
##     about toward it when it's lost his trail. A bay (`bay_at`) brings the others.
##   - **Cornered** (any dog that's after him touching him, dog.gd `touches()`): the canvas's "Cornered: barked at, never
##     bitten, and the dogs start over". All three bark at him for CORNER_BARK, the keys held; then he leaps away as when
##     the cook catches him (player.gd `startle`), dropping what he holds but never the beanie. The dogs trot back to the
##     big dog's spot in the lane (HOMES) and set off after him again RESTART after the last of them is back (or HOME_MOST
##     after they set off home, if one can't get there).
##   - **The wrong tree:** all three barking up the same tree (dog.gd `_bay_up`) for TREED_TIME, him not up it and out
##     of the tiny dog's sight, they're fooled: task 7 ticks, and they stay barking up it (FOOLED) till the van comes for
##     them (phase 6). They no longer hunt him, nor corner him.
## Their barks are noises the town hears (town_folk.gd `noise`), the big dog's hearing the others'. It writes nothing
## but its own: the dogs move themselves.

const Dog := preload("res://scripts/dog.gd")
const Town := preload("res://scripts/town.gd")
const CityTasks := preload("res://scripts/city_tasks.gd")

enum State { ASLEEP, HUNT, CORNERED, HOME, WAIT, FOOLED }

## Where each lies or sits before they're loose (the canvas's places), which way it faces, and its clip.
const RESTS := {
	"big": [Vector3(63.0, 0.0, -1.4), -PI / 2.0, "sleep"],
	"tiny": [Vector3(75.5, 0.0, -8.5), 0.0, "sit"],
	"sausage": [Vector3(86.0, 0.0, -8.0), -PI / 2.0, "sleep"],
}
## Where each stands back home after cornering him: round the big dog's spot in the lane.
const HOMES := {
	"big": Vector3(63.0, 0.0, -1.4),
	"tiny": Vector3(62.0, 0.0, -0.5),
	"sausage": Vector3(64.0, 0.0, -0.5),
}
## The lots' squeezes the small dogs get through (town.gd LOT_WAYS: lot 3's "under", lot 4's "broken"), and how far
## either side of the fence's line their way through starts.
const SQUEEZES := [78.7, 84.5]
const THROUGH := 0.5
## Cornered: how long they bark at him; back home, how long before they're after him again; the most it waits for them
## to be home.
const CORNER_BARK := 2.0
const RESTART := 3.0
const HOME_MOST := 20.0
## Restless once this many of the town's six are done; then woken by the next noise the big dog hears, or this long
## after (the canvas's four and 40 s).
const RESTLESS_AT := 4
const RESTLESS_WAIT := 40.0
## All three barking up a tree he isn't up, him out of sight, this long: fooled (the canvas's 5 s).
const TREED_TIME := 5.0

## Set before it's added.
var player: Node3D
var folk: Node
var scent: Node
## The city's tasks (city_tasks.gd), for the town's six done and the finale's task 7.
var tasks: RefCounted
## The trees in town (city.gd `trees`: each "base", "r0"), for barking up one.
var trees: Array = []

var state := State.ASLEEP
var dogs: Array[Dog] = []
var sausage: Dog
var big: Dog
var tiny: Dog
## The pack's last word of him, and when (INF none).
var word := Vector3.INF
var word_at := -INF
## Where a dog's baying, this tick or the last (INF none); the tree it's barking up ({} none); and whether he's there
## (a bay at him wins over one at a ring's tree he isn't up).
var bay_at := Vector3.INF
var bay_tree := {}
var bay_real := false
## While one of them is barking (so the big dog knows the noise for theirs), and which.
var making_noise := false
var noise_dog: Dog
## Restless, and since when.
var restless := false
var restless_at := INF
## How long all three have been barking up the wrong tree, and the tree they're fooled by.
var treed_for := 0.0
var fooled_tree := {}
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
var _held_keys := false


func _ready() -> void:
	# After the dogs and he have moved, each tick.
	process_physics_priority = 2
	for kind: String in ["big", "tiny", "sausage"]:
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
		State.ASLEEP:
			_restless()
		State.HUNT:
			for dog in dogs:
				if dog.state == Dog.State.HUNT and dog.touches():
					_corner(dog)
					break
			if state == State.HUNT:
				_up_the_tree(delta)
		State.CORNERED:
			if _t >= CORNER_BARK:
				_shoo()
		State.HOME:
			if dogs.all(func(d: Dog) -> bool: return d.at_home()) or _t >= HOME_MOST:
				for dog in dogs:
					dog.wait_here()
				_to(State.WAIT)
				events.append([tick, "home"])
		State.WAIT:
			if _t >= RESTART:
				for dog in dogs:
					dog.hunt()
				_to(State.HUNT)
				events.append([tick, "off again"])


## The finale's start: task 7 at the bottom of the screen, and the dogs loose. Restless, the big dog waking does it;
## anything else that wakes it calls it (`why` for the tests' log).
func wake(why := "") -> void:
	if state != State.ASLEEP:
		return
	events.append([tick, "woken" + ("" if why.is_empty() else " by " + why)])
	if tasks:
		tasks.add_finale(CityTasks.FINALE[0])
	loose()


## A noise the big dog heard, asleep in the lane: restless, it wakes.
func heard_asleep(_at: Vector3) -> void:
	if restless and state == State.ASLEEP:
		wake("a noise")


## Loose: they get up and are after him, their first word of him where he is.
func loose() -> void:
	if state != State.ASLEEP:
		return
	tell(player.global_position)
	_to(State.HUNT)
	events.append([tick, "loose"])
	for dog in dogs:
		dog.loose()


## Where he's been seen or heard, now.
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


## Asleep: restless once RESTLESS_AT of the town's six are done, and woken RESTLESS_WAIT after if nothing's woken it.
func _restless() -> void:
	if not restless and tasks != null and int(tasks.call("town_done")) >= RESTLESS_AT:
		restless = true
		restless_at = clock
		events.append([tick, "restless"])
	if restless and clock - restless_at >= RESTLESS_WAIT:
		wake("%d s" % int(RESTLESS_WAIT))


## All three barking up the same tree (at its trunk, not on their way), him not up it and out of the tiny dog's sight:
## TREED_TIME of it fools them.
func _up_the_tree(delta: float) -> void:
	var tree := {}
	var all_up := true
	for dog in dogs:
		if dog.state != Dog.State.HUNT or dog.doing != "bay" or dog.bay_tree.is_empty() \
				or dog.bay_from == Vector3.INF or (not tree.is_empty() and dog.bay_tree != tree):
			all_up = false
			break
		tree = dog.bay_tree
	if all_up:
		var base: Vector3 = tree.base
		var him := player.global_position
		var up_it: bool = (player.get("climbing") == true or player.get("on_limb") == true) \
			and Vector2(him.x - base.x, him.z - base.z).length() <= Dog.AT_TREE + 0.5
		all_up = not up_it and not (tiny.eyes != null and tiny.eyes.seeing)
	if not all_up:
		treed_for = 0.0
		return
	treed_for += delta
	if treed_for >= TREED_TIME:
		_fool(tree)


## Fooled: task 7 ticks, and they stay barking up `tree`.
func _fool(tree: Dictionary) -> void:
	fooled_tree = tree
	_to(State.FOOLED)
	events.append([tick, "fooled up the " + tree_name(tree)])
	if tasks:
		tasks.done(CityTasks.FINALE[0].id)
	for dog in dogs:
		dog.treed()


func _corner(by: Dog) -> void:
	cornered_by = by
	corners += 1
	_to(State.CORNERED)
	events.append([tick, "cornered by " + by.kind])
	player.set("keys_held", true)
	_held_keys = true
	for dog in dogs:
		dog.bark_at()
	for dog in dogs:
		noise(dog, dog.spec.bark_heard)


## Barked at long enough: he leaps away (dropping what he holds, never the beanie), and they go home.
func _shoo() -> void:
	if _held_keys:
		player.set("keys_held", false)
		_held_keys = false
	player.call("startle", cornered_by.global_position)
	for dog in dogs:
		dog.go_home(HOMES[dog.kind])
	_to(State.HOME)
	events.append([tick, "shooed"])


func _to(to: State) -> void:
	state = to
	_t = 0.0

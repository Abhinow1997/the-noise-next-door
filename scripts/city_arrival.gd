extends Node
## Level 2's arrival on the kerb strip (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase 2 of the city builds, the
## arrival"; Level 2's revision, beat 4 and C11: "On the kerb strip, task 0 ticks, the keys are held through the arrival
## (ARRIVAL), and the city's TO DO page comes up once"; STORYBOARD.md panel 9: "He comes out of the trees at the edge of
## town and stops dead. The noise rolls over him, and then the smell ... He grins.").
##
## The first time he's on the town's side of the fence, on his feet (through its gap, or out of the kerb drain), it's
## his arrival: Cross the road like a chicken ticks, the town's eight come on the list, and the keys are held (player.gd
## `keys_held`) for ARRIVAL while he stops dead (STOP), sniffs the town's smell (his `sniff`, SNIFF) and rubs his paws
## with a grin (his `rub_paws`, the rest; his face's grin, raccoon_face.gd). Then the keys are his, and the TO DO page
## comes up on its own, once, for PAGE_UP, or till Tab puts it away. It never comes again.
##
## It decides the arrival and its times on the physics tick, as the culvert decides when he goes in; player.gd moves him
## and plays nothing (`gesture`, which his model plays, raccoon_model.gd). main.gd builds it in the city and gives it him,
## the list and the page.

const City := preload("res://scripts/city.gd")

## How far past the town fence's line (x) he must be: his body clear of it.
const ON_TOWN := 0.5
## The arrival, the keys held (the brief's ARRIVAL), and of it: stopped dead, then sniffing; the rest, rubbing his paws.
const ARRIVAL := 2.5
const STOP := 0.25
const SNIFF := 1.0
## How long the TO DO page stays up after it, unless Tab puts it away first.
const PAGE_UP := 5.0
## Since 17 Dec 2026 (the canvas's arrival, at 2.0 s: "He grins. The moth leaves him for the streetlight at the lane's
## mouth, and stays there"): how far into the arrival the moth's guiding is done (moth_free(), props/moths.gd).
const MOTH_AT := 2.0

## A test that walks him into the town without it sets this first (as Highway.held_off holds the traffic off).
static var held_off := false

## Set by main.gd.
var player: Node3D
var tasks: RefCounted
var plan: Control
## Whether he's arrived, and the physics tick it started on (for its test).
var arrived := false
var arrived_tick := -1
## How far into the arrival he is (s), or -1 once it's over or before it.
var into := -1.0

var _tick := 0
var _page_left := -1.0


func _ready() -> void:
	# After he's moved on each tick (player.gd), as the culvert is, so he arrives from where he's got to.
	process_physics_priority = 1


func _physics_process(delta: float) -> void:
	_tick += 1
	if player == null:
		return
	if not arrived and not held_off and _here():
		_arrive()
	if into < 0.0:
		return
	into += delta
	if into >= ARRIVAL - 0.5 * delta:
		_over()
	elif into >= STOP + SNIFF - 0.5 * delta:
		player.gesture = "rub_paws"
	elif into >= STOP - 0.5 * delta:
		player.gesture = "sniff"


func _process(delta: float) -> void:
	# The page's time up is on the clock, as the page's own is (plan_note.gd runs on real time).
	if _page_left < 0.0 or plan == null:
		return
	if not plan.open:
		_page_left = -1.0
		return
	_page_left -= delta
	if _page_left <= 0.0:
		_page_left = -1.0
		plan.toggle()


## True once the moth's guiding is done: MOTH_AT into his arrival, and from then on. The moth reads it (main.gd gives it
## as its guide's `done`); it decides nothing.
func moth_free() -> bool:
	return arrived and (into < 0.0 or into >= MOTH_AT - 0.0001)


## True if he's on the town's side of the fence, on his feet and his own.
func _here() -> bool:
	return player.global_position.x > City.fence_x() + ON_TOWN and player.is_on_floor() and not player.crawling \
		and not player.is_hopping() and not player.climbing and not player.knocked and not player.rolling


func _arrive() -> void:
	arrived = true
	arrived_tick = _tick
	into = 0.0
	tasks.done("road")
	tasks.reveal()
	player.keys_held = true
	player.gesture = "stop"


## The keys his again, and the page up, once.
func _over() -> void:
	into = -1.0
	player.gesture = ""
	player.keys_held = false
	if plan and not plan.open:
		plan.toggle()
		_page_left = PAGE_UP

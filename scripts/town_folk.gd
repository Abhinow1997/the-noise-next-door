extends Node3D
## The town's people, as one (since 17 Dec 2026; CHANGE-BRIEF.md, "what phase 3 of the city builds, its first piece, the
## cook and the dumpster"): who hears a noise, and when he was last seen. Level 2's counterpart of what campsite.gd does
## for the camp's people, with nothing else of the camp's. Built by main.gd `_ready_city()`.
##   - Hearing, as the camp's: his laugh is heard HEAR_CHITTER round, his landing from a jump and his running (a footfall
##     every RUN_NOISE_EVERY) HEAR_STEPS round, all sharp; a job's working noise (interactable.gd `camp`) as far as it
##     says. Whoever's within the radius hears it (`hear()`), the town's people as they're added to `people`.
##   - Seen: each of them tells it where they saw him (`saw()`), and `seen_within()` says how lately anyone did, for the
##     food he eats (camp_food.gd) and for giving up a shoo.
## It decides nothing for them: each of the town's people does what they do with what they hear and see
## (town_person.gd). No occupancy map in town (Level 2's revision, decision 8).

const Player := preload("res://scripts/player.gd")

const HEAR_CHITTER := 8.0
const HEAR_STEPS := 6.0
const RUN_NOISE_EVERY := 0.4

## Set before it's added.
var player: Player
## The city's tasks (city_tasks.gd), for the food he eats (camp_food.gd reads `tasks.revealed`).
var tasks
## The town's people (town_person.gd), as they're built.
var people: Array = []

## The game's own clock, on the physics tick.
var clock := 0.0
var last_seen := -INF
var last_seen_at := Vector3.ZERO
## Each noise heard, for the tests: [clock, where, radius, sharp, who heard it].
var heard_log: Array = []

var _run_noise_t := 0.0


func _ready() -> void:
	process_physics_priority = -2
	if player:
		player.chittered.connect(_on_chitter)
		player.landed.connect(_on_landed)


func _physics_process(delta: float) -> void:
	clock += delta
	if player and player.running:
		_run_noise_t -= delta
		if _run_noise_t <= 0.0:
			_run_noise_t = RUN_NOISE_EVERY
			noise(player.global_position, HEAR_STEPS, 0.0, true)
	else:
		_run_noise_t = 0.0


## A noise at `at`, heard `radius` metres round (level). `freeze` is the camp's, unused here; `sharp`, a noise that turns
## them to it (his laugh, his footfalls).
func noise(at: Vector3, radius: float, _freeze := 0.0, sharp := false) -> void:
	var heard_by: Array = []
	for person in people:
		if not is_instance_valid(person):
			continue
		var d: Vector3 = person.global_position - at
		if Vector2(d.x, d.z).length() <= radius:
			heard_by.append(person)
	heard_log.append([clock, at, radius, sharp, heard_by.map(func(p): return String(p.name))])
	for person in heard_by:
		person.hear(at, sharp)


## Someone saw him at `at`, on this tick.
func saw(at: Vector3) -> void:
	last_seen = clock
	last_seen_at = at


## True if someone has seen him within the last `seconds`.
func seen_within(seconds: float) -> bool:
	return clock - last_seen <= seconds


func _on_chitter() -> void:
	noise(player.global_position, HEAR_CHITTER, 0.0, true)


func _on_landed() -> void:
	noise(player.global_position, HEAR_STEPS, 0.0, true)

extends Node3D
## Task 7, "Give the dogs a time-out" (since 19 Dec 2026; CHANGE-BRIEF.md, "task 7, two dogs shut in the yards"; the
## author: "remove the big dog and we work with 2 dogs and trap the dog in one lot each", and of its options, "Lots 1 and
## 2" and "Lead it in, loop out"). Built by main.gd `_ready_city()` after the dogs.
##
## Lots 1 and 2's gates stand open into their yards (town.gd `lot_gates`). He leads a dog in after him, loops round the
## yard and out of the gate ahead of it, and E as he's out, in the lane, kicks the gate shut behind him: it swings shut
## over SWING, a clang heard SHUT_HEARD, and every dog in that yard or its gateway is shut in (dogs.gd `shut_in`),
## behind the gate, barking at it, for good. Both dogs shut in, one in each yard or both in one, and task 7 ticks (the
## pack's).
##   - Its E (a press, `GateShut`) shows only with his middle in the lane, OUT_BY past the fence's line and within
##     SHUT_REACH of the gateway's middle, whichever way he faces, with a loose dog behind the gate (in the yard, or in
##     the gateway, GATEWAY past the fence's line at most), and only once. Chased in and out (measured, 19 Dec 2026), the
##     tiny dog runs about 1.3 m behind him, so he has to kick it shut as he dashes out: a dog that close would be out
##     before he'd turned round to the gate.
##   - The gate shoves a dog in its gateway back into the yard: its collider is off while it swings, and the dog
##     trots to its spot behind it (BEHIND).
##   - Something in his jaws doesn't stop him: he kicks it.
## One writer: lots 1 and 2's gates, once they're built, are moved only here; the dogs move themselves.

const Dog := preload("res://scripts/dog.gd")
const Town := preload("res://scripts/town.gd")
const Player := preload("res://scripts/player.gd")
const Interactable := preload("res://scripts/interactable.gd")

## The gate swinging shut, and its clang.
const SWING := 0.4
const SHUT_HEARD := 6.0
## The E: how near the gateway's middle his middle must be, and how far past the fence's line into the lane; how high
## it shows, and how far into the lane from the fence's line.
const SHUT_REACH := 1.6
const OUT_BY := 0.0
const PROMPT_UP := 0.6
const OUT := 0.3
## A dog with its middle no further than this past the fence's line, toward the lane, is behind the gate: in the yard,
## or in its gateway.
const GATEWAY := 0.25
## Shut in: how far behind the gate's middle a dog stands, barking at it (out of the gate's swing).
const BEHIND := 1.35

## A press at the gateway, from the lane.
class GateShut extends "res://scripts/interactable.gd":
	var trap: Node3D
	var lot := 0

	func usable_by(player: Player) -> bool:
		if enabled.is_valid() and not enabled.call():
			return false
		if player.resting or player.is_hopping() or not player.can("grab") or player.hiding_in or player.climbing:
			return false
		# His middle out in the lane, near the gateway: whichever way he faces, he kicks it shut behind him.
		var at := player.global_position
		if at.z < Town.YARD_Z.y + OUT_BY:
			return false
		var mid: Vector3 = trap.gateway(lot)
		return Vector2(at.x - mid.x, at.z - mid.z).length() <= reach


## Set before it's added.
var town: Node3D
var dogs: Node3D
var player: Player
var folk: Node

## Each lot's gate (town.gd `lot_gates`), whether it's shut, and since when (its swing).
var gates: Array[StaticBody3D] = []
var shut := [false, false]
var swing_t := [-1.0, -1.0]
## Each lot's E.
var takes: Array[GateShut] = []
## What happened, for the tests: [the pack's physics tick, what].
var events: Array = []


func _ready() -> void:
	# After the dogs have moved, each tick.
	process_physics_priority = 3
	gates.assign(town.lot_gates)
	for lot in gates.size():
		var take := GateShut.new()
		take.name = "GateShut%d" % (lot + 1)
		take.trap = self
		take.lot = lot
		take.hold_time = 0.0
		take.reach = SHUT_REACH
		take.facing = 180.0
		take.prompt_height = PROMPT_UP
		take.position = gateway(lot) + Vector3(0.0, 0.0, OUT)
		take.enabled = func() -> bool: return can_shut(lot)
		take.finished.connect(func() -> void: shut_gate(lot))
		add_child(take)
		takes.append(take)


func _physics_process(delta: float) -> void:
	for lot in gates.size():
		if swing_t[lot] < 0.0:
			continue
		swing_t[lot] += delta
		var k := clampf(swing_t[lot] / SWING, 0.0, 1.0)
		gates[lot].rotation.y = Town.LOT_GATE_OPEN * (1.0 - (1.0 - pow(1.0 - k, 2.0)))
		if k >= 1.0:
			swing_t[lot] = -1.0
			_solid(lot, true)


## The middle of lot `lot`'s gateway, on the fence's line.
func gateway(lot: int) -> Vector3:
	var way: Array = Town.LOT_WAYS[lot]
	return Vector3(way[0], 0.0, Town.YARD_Z.y)


## True if `at` (level) is behind lot `lot`'s gate: in its yard, or in its gateway (GATEWAY past the fence's line at
## most).
func in_yard(lot: int, at: Vector3) -> bool:
	return at.x > Town.YARD_FENCES[lot] and at.x < Town.YARD_FENCES[lot + 1] and at.z < Town.YARD_Z.y + GATEWAY \
		and at.z > Town.YARD_Z.x


## The loose dogs behind lot `lot`'s gate.
func dogs_in(lot: int) -> Array:
	return dogs.loose_dogs().filter(func(d: Dog) -> bool: return in_yard(lot, d.global_position))


## True while lot `lot`'s gate can be kicked shut: open, and a loose dog behind it.
func can_shut(lot: int) -> bool:
	return not shut[lot] and not dogs_in(lot).is_empty()


## E at lot `lot`'s gateway: it swings shut, and every loose dog behind it is shut in. Its collider is off while it
## swings, so it shoves a dog in the gateway back into the yard.
func shut_gate(lot: int) -> void:
	if shut[lot]:
		return
	var inside := dogs_in(lot)
	shut[lot] = true
	swing_t[lot] = 0.0
	_solid(lot, false)
	events.append([dogs.tick, "lot %d shut on %s" % [lot + 1, ", ".join(inside.map(func(d: Dog) -> String:
		return d.kind))]])
	if folk:
		folk.noise(gateway(lot), SHUT_HEARD, 0.0, true)
	for dog: Dog in inside:
		dogs.shut_in(dog, behind(lot, dog), gateway(lot))


func _solid(lot: int, on: bool) -> void:
	for shape: CollisionShape3D in gates[lot].find_children("*", "CollisionShape3D", false, false):
		shape.disabled = not on


## Where `dog` stands shut in lot `lot`: BEHIND the gate's middle, a little to its own side.
func behind(lot: int, dog: Dog) -> Vector3:
	var side := -0.3 if dog.kind == "tiny" else 0.3
	return gateway(lot) + Vector3(side, 0.0, -BEHIND)


## F1's "The van: at the gate", and the tests: the tiny dog shut in lot 1 and the sausage dog in lot 2, at once, both
## gates shut.
func trap_now() -> void:
	for lot in gates.size():
		var dog: Dog = dogs.tiny if lot == 0 else dogs.sausage
		dog.put(behind(lot, dog), 0.0)
		shut[lot] = true
		swing_t[lot] = -1.0
		gates[lot].rotation.y = 0.0
		events.append([dogs.tick, "lot %d shut on %s, at once" % [lot + 1, dog.kind]])
		dogs.shut_in(dog, behind(lot, dog), gateway(lot))

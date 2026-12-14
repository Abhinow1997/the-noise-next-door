extends RefCounted
## Exercise 2: the search. When a noise is heard, send one guard to search where it came from, and end the
## search after a short look. level.gd calls send_guard() on the tick the noise is heard, and each guard
## searching calls search_over() every tick it looks about (guard.gd).
## Written by Claude Code on 12 Dec 2026 (CHANGE-BRIEF.md, "teach/"). MIT licence: teach/LICENSE.

## How long a guard looks about where it searches, in seconds (LOOK_TIME in the game).
const LOOK_TIME := 3.0
## How far short of a noise in the open a guard stops, in metres (STOP_SHORT in the game).
const STOP_SHORT := 1.3
## How close to the bush's middle a guard comes to look in, in metres: nearer than the level's PEEK (1.25 m),
## from where a guard can see into the bush (PEEK_STOP in the game).
const PEEK_STOP := 1.0


## Part 1. A noise was heard from `noise_at` (x and z, in metres). Send one guard to search there: of the guards
## who heard it (level.guards_who_heard()) and are free (guard.is_free()), the one with the shortest walk
## (guard.walk_length()). From the bush (level.hiding_spot_at()), it comes right up to the bush to look in;
## anywhere else, it stops STOP_SHORT from the noise. guard.search() sends it.
func send_guard(level: Node3D, noise_at: Vector2) -> void:
	var sent: Node3D = null
	for guard in level.guards_who_heard(noise_at):
		if guard.is_free() and (sent == null or guard.walk_length(noise_at) < sent.walk_length(noise_at)):
			sent = guard
	if sent == null:
		return
	var hiding_spot: Vector2 = level.hiding_spot_at(noise_at)
	if hiding_spot != Vector2.INF:
		sent.search(hiding_spot, PEEK_STOP)
	else:
		sent.search(noise_at, STOP_SHORT)


## Part 2. `guard` has been looking about where it's searching for `looked_for` seconds. True once the search is
## over and it should go back to its post: after LOOK_TIME.
func search_over(_guard: Node3D, looked_for: float) -> bool:
	return looked_for >= LOOK_TIME

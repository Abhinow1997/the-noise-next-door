# Debugging the occupancy map

These are failures that really happened while this was built, in the game (`scripts/occupancy_map.gd`, `scripts/camp_leads.gd`) and in this greybox. Each says what it looked like, why, and the fix.

(Drafted by Claude Code on 12 Dec 2026, from the build's runs and logs.)

## In the greybox

### Everything went off the map right after a noise
- **What it looked like:** a noise put 0.8 of the chance on its spot. One update later, the grid held nothing and `off` was 1.0.
- **Why:** it wasn't a bug. A guard who heard the noise turned to look at it, saw the whole spot empty, and wiped it. With nothing left anywhere, `normalise()` put it all off the map, as it should.
- **How it was found:** printing `off`, the grid's total and how many cells were wiped, update by update. The first update wiped 21 cells.
- **The lesson:** before you look for a bug in the map, ask whether a guard can see the spot.

### The chance drained away through the floor's edges
- **What it looked like:** with nobody looking, a noise near the edge lost 0.4 to 0.6 of its chance off the map within 3 to 6 s.
- **Why:** the map sends a share that leaves the grid off the map. In the game the raccoon can leave the camp, but the greybox's target can't leave its floor.
- **The fix:** a fence round the floor, whose cells are solid like the tents'. Now nothing leaves by the edges.

### The guards all stood in one corner
- **What it looked like:** the guards could see only 112 cells between them. With each at its post, it's 237.
- **Why:** `guard.gd` `setup()` set the guard's post, but never moved the guard there, so all three stood at (0, 0).
- **The fix:** `_put(post)` in `setup()`.

### One update took 11.6 ms
- **What it looked like:** the F3 view's corner read "last update 11.57 ms".
- **Why:** each update tested every cell against every guard's sight, some 2,400 calls in GDScript.
- **The fix:** test only the cells within each guard's reach (`map.cells_within()`), and in play only those that hold some chance, since wiping an empty cell changes nothing.
  - So the level works out what's seen after the spread, as the game does.
  - With chance on every open cell, an update now takes 1.6 ms on average, and 2.0 ms at most.

### The check pressed Space, and nothing happened
- **What it looked like:** exercise 2's check said "The level heard no noise" on the solution.
- **Why:** `Input.action_press()` reaches `is_action_just_pressed()` in `_physics_process` on the next physics tick, not the one it's pressed on. The check looked a tick too soon.
- **The fix:** the check waits for the noise, up to 5 ticks.

### "Cannot infer the type of … variable"
- **What it looked like:** `SCRIPT ERROR: Parse Error: Cannot infer the type of "last" variable because the value doesn't have a set type.`
- **Why:** `var last := level.updates`. The level is typed `Node3D`, so GDScript can't know what `updates` is, and `:=` needs a type.
- **The fix:** give the type: `var last: int = level.updates`.

## Wrong answers, and what the checks print

Each was made on purpose in a copy of the solution (`tests/test_teach.gd`). These are the checks' real messages, cut short.

| Wrong answer | Exercise | Its check prints |
|---|---|---|
| A noise multiplied in: `chance[i] *= …` | 1 | "The noise came from cell (27, 19), but after hear() the chance on it and the cells round it adds up to 0.0000, not HEARD (0.8). … added, not multiplied, since anything times 0 is still 0." |
| A search that never ends | 2 | "It should not spend too much time in the search. Guard 3 has looked about the bush for 3.05 s, and is still looking." |
| Not scaled back up after wiping | 3 | "After clear() and normalise(), the chance adds up to 0.6614, not 1 … Without it the chance shrinks away a little more every update, and soon every cell looks the same." |
| No corner rule in the spread | 3 | "Cell (8, 7), past tent A, holds 0.0100 after 2 updates, but the shortest way there round the tent is 3 steps. The chance got through the tent, or slipped past its corner." |

The starter itself, before any of it's written, fails each check at its first step: "Nobody went to search", a seen cell still holding chance, and the noise's cell holding 0.

## In the game

### The map's test was broken four ways on purpose, and caught each
In `tests/test_occupancy_map.gd`, 10 Dec 2026, it caught:
- corners cut;
- the spread done in place;
- a noise multiplied in;
- no guard against an empty map, so normalise() divided by 0.

### A lead was finished before its man got there
- **The brief's rule:** a lead was done once its chance fell to a quarter.
- **What happened:** with nobody looking, the chance spreads off its spot and falls that far in 0.1 to 0.4 s.
- **The fix:** a lead is done once its man has looked, or its spot's been seen.

### One update was over the 2 ms budget
- **What it looked like:** on 0.5 m cells, the camp's spread took 2.14 ms a tick on average, and up to 3.64 ms.
- **The fix:** the brief's own fallbacks: cells of 0.75 m, and the spread split over two ticks. The two halves come to the same answer as one spread, to the last digit.

### The map's test and the cones disagreed, but the map was right
The test skipped an update while the raccoon was hidden. The map had counted one more update just before the test read it, so the test compared the wrong update.

### A noise heard between the spread's two halves lost most of its share
- **Why:** the half-finished spread overwrote the grid the noise had just gone onto.
- **The fix:** a noise finishes the spread first, then goes on.
- **How it was found:** the test made that noise on purpose. Without the fix, the noise's share on its disc fell from 0.80 to 0.24 on the next tick.

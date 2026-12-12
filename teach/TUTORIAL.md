# An occupancy map, from the starter to the working map

**Who wrote what.**
- The explanations are mine, in my own words: the technique, why each exercise's code works as it does, and what to try once every check passes. I gave them to Claude Code in chat on 12 Dec 2026, and it put them in as I wrote them, but for "Damián", spelled as the paper has it, and three wordings of Claude Code's that I kept, so they match what the greybox does. `SOURCES.md` lists each one.
- Claude Code laid it out on 12 Dec 2026, and wrote the commands, the controls, and what each exercise's code has to do, taken from the starter's own comments.
- The objectives and the exercises' designs are mine, from `CHANGE-BRIEF.md`.
- Any edit of Claude Code's that I keep goes in `SOURCES.md`.

## What you'll be able to do

After the tutorial, the learner can:
1. understand the source of the noise;
2. initiate a search by triggering an action;
3. understand the working of the system to evade, to attract attention, and the workflow of the gameplay to sneak around and avoid detection.

## Before you start

- **You need** Godot 4.7, and the GDScript you've used for nodes, scenes, signals and `_physics_process`.
- **Open** `teach/starter/project.godot` in Godot. `teach/solution/` is the same project with the exercises done. Look at it only once you're stuck, or done.
- **Play it** (F5):
  - the arrow keys or WASD move the red target;
  - Space makes a noise where it is;
  - F3 shows the map: the chance, as heat, and the cells the guards just wiped, in blue.
- **In the starter,** the map's four functions and the search do nothing yet, so a noise draws nobody and the map stays empty.
- **Each exercise has a check.** Run it from the project's folder, with your Godot in place of `godot`. On Windows, that's the `_console.exe` beside the editor:
  ```
  godot --headless --fixed-fps 60 --path . --script res://checks/exercise_1.gd
  ```
  - It prints PASS or FAIL for each thing it checks.
  - At the first FAIL, it says what's wrong and where to look, and stops.
  - It ends with a RESULT line.
- **The exercises are independent:** do them in any order.

## The technique

An occupancy map is a grid of probabilities tracking where the guards currently believe the target might be, alongside an "off-map" value for total uncertainty. Instead of switching abruptly between knowing your exact location and forgetting you completely, guards use this grid to reason about where you could have gone after breaking line of sight. As Damián Isla (2013) describes, Third Eye Crime projects this probability grid directly onto the floor; in my own reading of the game, exposing the guards' mental model turns stealth into a puzzle of actively manipulating their beliefs—using noise and brief sightings to steer their suspicion away from your actual path.

## Exercise 1: the source

**The code:** `hear(at)` in `occupancy_map.gd`.
- **What it has to do:** move HEARD (0.8) of all the chance onto the cells round where the noise came from, `disc(at)`, shared between them.
  - It's added, not multiplied, so a cell the map had crossed off still gets its share.
  - Everything else, `off` included, shrinks to make room, so it all still adds up to 1.

A noise provides fresh sensory evidence, concentrating `HEARD` (`0.8`) of the guards' suspicion onto the cells around the sound (`disc(at)`). We add this probability mass rather than multiplying it because multiplying against a previously cleared cell (`0.0`) would keep it stuck at zero forever—adding ensures guards can still investigate a sound coming from somewhere they just checked.

**The check:**
```
godot --headless --fixed-fps 60 --path . --script res://checks/exercise_1.gd
```
- The map believes the target is in one cell, cell (6, 14), and a noise comes from another, cell (27, 19), which it had crossed off.
- It checks that HEARD of the chance goes on the noise's cell and the cells round it, and that it all still adds up to 1.
- It checks the same with all of the chance off the map, as before anything's been heard.

**A wrong answer,** the noise multiplied in, prints:
```
FAIL  a noise from cell (27, 19), which the map had crossed off, puts HEARD (0.8) of the chance on it and the cells round it
      The noise came from cell (27, 19), but after hear() the chance on it and the cells round it adds up to 0.0000, not HEARD (0.8).
      ...
      added, not multiplied, since anything times 0 is still 0.
      The map still has most of it, 0.2000, on cell (6, 14). That's where it believed the target was before the noise.
```

## Exercise 2: the search

**The code:** `send_guard()` and `search_over()` in `search.gd`.
- **`send_guard(level, noise_at)`:** of the guards who heard the noise (`level.guards_who_heard()`) and are free (`guard.is_free()`), send the one with the shortest walk (`guard.walk_length()`).
  - From the bush (`level.hiding_spot_at()`), it comes right up to it: `guard.search(hiding_spot, PEEK_STOP)`.
  - Anywhere else, it stops short: `guard.search(noise_at, STOP_SHORT)`.
- **`search_over(guard, looked_for)`:** true once it's looked about for LOOK_TIME (3 s).

Dispatching only the free guard with the shortest walk keeps the rest of the patrol distributed across the map, while the other guards simply turn to watch the area of suspicion from their posts. The search is kept short (`LOOK_TIME` = 3 s) because the target is constantly on the move; lingering at a single spot wastes time while the probability cloud spreads elsewhere.

**The check:**
```
godot --headless --fixed-fps 60 --path . --script res://checks/exercise_2.gd
```
- The target hides in the bush and makes a noise with Space, as you would.
- It checks:
  - one guard sets off on the tick the noise is heard: the free one with the shortest walk;
  - it searches the cell the noise came from;
  - it comes right up to the bush, close enough to see in;
  - it looks about for LOOK_TIME, no longer, and goes back.

**A wrong answer,** a search that never ends, prints:
```
FAIL  the search doesn't take too long
      It should not spend too much time in the search.
      Guard 3 has looked about the bush for 3.05 s, and is still looking. ...
```

## Exercise 3: the spread and the look

**The code:** `clear()`, `normalise()` and `spread()` in `occupancy_map.gd`. The level gives you which cells each guard can see.
- **`clear(seen)`:** every cell a guard can see goes to 0.
- **`normalise()`:** scale it all back up so it adds up to 1 again, `off` included. If nothing's left, all of it goes off the map (`forget()`): never divide by 0.
- **`spread()`:** SPREAD (0.8) of each cell's chance moves on, an eighth along each of the eight ways.
  - A share that would go into a tent or the fence stays where it is, and so does one on a corner way with a tent beside it.
  - Work it from the old grid into a new one.

Seeing empty tiles (`clear()`) rules out where the target can be, which is just as informative as hearing a sound. Because total probability across the map and off-map state must equal `1.0`, `normalise()` scales up the remaining unsearched cells—sharpening the guards' suspicion on hidden areas (or resetting via `forget()` if nothing remains). Each update, `spread()` diffuses probability into adjacent walkable tiles around obstacles, predicting where a moving target could have slipped away and creating predictable search waves you can sneak behind or lure away.

**The check:**
```
godot --headless --fixed-fps 60 --path . --script res://checks/exercise_3.gd
```
- It checks that a cell a guard can see goes to 0, and the rest still adds up to 1, the off-the-map share counted in.
- It checks that the chance spreads one cell an update, all eight ways, and never through a tent, not even diagonally between tents B and C, where they touch.

**Two wrong answers it catches.** Not scaling back up:
```
FAIL  the rest is scaled back up: it all adds up to 1
      After clear() and normalise(), the chance adds up to 0.6614, not 1 ...
```
Leaking past a tent's corner:
```
FAIL  the chance spreads round tent A, never through it
      Cell (8, 7), past tent A, holds 0.0100 after 2 updates, but the shortest way there round the tent is 3 steps.
```
A third, wiping cells behind a tent, it can't catch, since the level gives which cells are seen.

## When every check passes

Toggle the debug map on with F3 and try these three scenarios:

- Lure and slip: Make a noise behind a tent with Space, watch the heat spike, then move away before the guard sent arrives to see their vision cone wipe the empty spot back to zero, the wiped cells shown in blue.
- Watch the spread: Make a noise from the bush, or from somewhere no guard can see, and stay still to see how probability bleeds outward around tents, showing where the guards expect you to flee.
- Split the patrol: Make two noises on opposite sides of the map to pull two different guards away from their posts at once.

## If something goes wrong

See `DEBUGGING.md`: real failures from building this, each with what it looked like, why, and the fix.

## Reference

Isla, D. (2013). "Third Eye Crime: Building a Stealth Game Around Occupancy Maps." *Proceedings of the AAAI Conference on Artificial Intelligence and Interactive Digital Entertainment (AIIDE 2013)*, 9(1). https://ojs.aaai.org/index.php/AIIDE/article/view/12663

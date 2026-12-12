# Report: teaching an occupancy map

**A draft.** Claude Code drafted it on 12 Dec 2026, from `CHANGE-BRIEF.md` and the build's measurements.
- The objectives, the exercises' designs and the first predicted challenge are mine.
- No tryout was done (12 Dec 2026). So every claim about how well this teaches is **predicted**.

## Who it's for

(Claude Code's draft of the learner, in the brief, which I kept on 12 Dec 2026: "keep the learner description".)
- **Who:** a Godot programmer who writes GDScript and has finished the course's first seven assignments.
- **What they know:** nodes, scenes and signals; `_physics_process` and the physics tick; raycasts; and a finite state machine.
- **What they don't know:** game AI that keeps track of what it can't see:
  - chance on a grid, and how it spreads;
  - why looking and not finding is evidence;
  - how several guards share one belief and split up the work.

## What it should achieve

| # | After the tutorial, the learner can… | Exercise | Its check |
|---|---|---|---|
| 1 | understand the source of the noise | 1, the source: `hear()` | The chance goes on the noise's cell, even one the map had crossed off, and it all still adds up to 1 |
| 2 | initiate a search by triggering an action | 2, the search: `send_guard()`, `search_over()` | One guard goes to the noise's cell, comes right up to the bush, looks for 3 s, no longer, and goes back |
| 3 | understand the working of the system to evade, to attract attention, and the workflow of the gameplay to sneak around and avoid detection | 3, the spread and the look: `clear()`, `normalise()`, `spread()` | A cell a guard can see goes to 0, the rest still adds up to 1, and the chance never gets through a tent, not even diagonally between two that touch |

- **What a check can show:** only what the code does.
- **What it can't:** whether a learner understands where a noise comes from (1), or how to evade, lure and sneak (3). Only a tryout can show that, and none was done.
- **Past my designs,** each check tests a little more. These are Claude Code's additions, which I kept on 12 Dec 2026 ("keep the licence name and extra checks"):
  - **exercise 1:** the chance still adds up to 1 after a noise;
  - **exercise 2:** only one guard goes, the free one with the shortest walk; a look that's too short fails too; and the guard goes back;
  - **exercise 3:** the chance really spreads, to all eight neighbours; cells nobody can see keep their share; and with every cell wiped, all of it goes off the map, with no division by 0.

## What's in teach/

- **`starter/` and `solution/`:** two standalone Godot 4.7 projects, the same greybox.
  - It has a fenced floor, three tents (B and C touch at a corner), a bush, three guards with cones, a target moved with the keys that makes a noise with Space, and the F3 view.
  - It's all shapes.
  - The two differ only in the exercises' two files and the project's name.
- **The solution's `occupancy_map.gd`** is the game's own, byte for byte.
- **`checks/`:** a check for each exercise, run headless with one command (`TUTORIAL.md`).
  - Each passes on the solution: 3, 9 and 8 checks.
  - Each fails on the starter on its first step, with a message saying what to fix, and no script error.
- **Checked from the game's repo** by `tests/test_teach.gd` (14 checks, all passing on 12 Dec 2026). It makes four typical wrong answers in copies of the solution, and each check fails with its message.

## The measured cost

All measured headless.

**In the game,** at 30, 60 and 144 fps (`tests/test_camp_leads.gd`, step 7's runs, 12 Dec 2026; the final run's, on a slower computer, are in `TEST-REPORT.md`):

| What | Measured |
|---|---|
| The map awake, in all | 0.22 to 0.25 ms a tick on average |
| Three leads open, each camper's part | 0.019 to 0.028 ms a tick on average |
| Three leads open, in all | 0.22 to 0.27 ms a tick, against a budget of 0.8 ms |
| The most in one tick | 0.83 to 0.88 ms, against 2 ms |
| The most in a tick where an alarmed camper clears | 2.1 to 2.6 ms, against 4 ms |
| Asleep | nothing |

**In the greybox** (12 Dec 2026):

| What | Measured |
|---|---|
| One update in play, with chance on every open cell and all three guards looking | 1.6 ms on average, 2.0 ms at most, over 60 updates, once every 6 ticks |
| The map's own update, without the sight tests (exercise 3's check) | 0.2 ms |

The greybox tests each cell's sight in GDScript, with no physics rays, and isn't held to the game's budget.

## Predicted learner challenges

**Mine,** in my words or kept from Claude Code's:
1. Too long a search: "It should not spend too much time in the search." Exercise 2's check catches it.
2. Not scaling back up after wiping, so the chance shrinks away and every cell looks the same. Exercise 3's check catches it.
3. Leaking: letting the chance spread through tents, or squeeze diagonally between two that touch. Exercise 3's check catches it.
4. Wiping cells behind a tent, which the guard can't really see. No check catches it, since the level gives which cells are seen. It was left for a tryout, which wasn't done.

**Claude Code's drafts,** still its own:
- the edge: losing chance off the grid's edge, or making some there;
- multiplying a noise in, so a noise from a cleared spot is ignored (exercise 1's check catches it);
- the nearest guard every time, so two go to one noise and none to another;
- updating once a rendered frame, so the spread's speed depends on the frame rate.

## The tryout

**Not done** (12 Dec 2026, my answer: "No, label it predicted"). Nobody has worked an exercise, so nothing here shows how well it teaches: each challenge below stays a prediction.

A tryout would be one real person working an exercise, and for each:
- who, and when;
- which exercise;
- where they got stuck, and for how long;
- what the check printed, and whether its message helped;
- whether they could say, after, what the exercise's objective asks.

My own playtest of the game (TEST-REPORT.md, "Checked by me") isn't a tryout: it's about the game, not the teaching.

| Predicted challenge | What the tryout showed |
|---|---|
| Too long a search | No tryout: still predicted |
| Not scaling back up | No tryout: still predicted |
| Leaking | No tryout: still predicted |
| Wiping behind a tent | No tryout: still predicted |

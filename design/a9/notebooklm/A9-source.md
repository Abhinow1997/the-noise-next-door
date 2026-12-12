# Teaching an occupancy map: Assignment 9 of The Noise Next Door

A source for NotebookLM's Video Overview of Assignment 9. Claude Code drafted it on 12 Dec 2026, from the repo at commit `d7e2dd1` on the branch `assignment-9`.
- **`CHANGE-BRIEF.md`** is the record of what was planned and decided.
- **`teach/TUTORIAL.md`** holds the author's own explanations.
- **Where they differ from this file,** they win.

**The honesty rule.**
- **What's built** is described as built, with its commit.
- **What's measured** has the number the logs give.
- **What isn't done** is said not to be done: the tryout, the walkthrough film, the test report and the `a9` tag. Until the tryout's done, every claim about how well the teaching works is predicted.
- **Nothing is invented:** no learners, quotes, scores or numbers that weren't measured.

---

## The assignment

**The course:** CSYE 7270, Fall 2026, Assignment 9, "Teach One Game-AI Technique: Explain, Show, Try".

**What it asks:**
1. **Predict, before building:** a brief saying what a learner should be able to do afterward, and what the student predicts learners will get wrong.
2. **The technique, in the game:** it does real work, with deterministic tests, a measured CPU cost, and a debug view a player can toggle.
3. **The teaching:**
   - a starter project and a solution project;
   - at least three exercises, each with a headless check that fails on the starter for the right reason and passes on the solution;
   - a tutorial;
   - a debugging guide built from failures that really happened;
   - a film, Explain → Show → Try, at most 15 minutes;
   - a short report, with at least one real person's tryout.
4. **Who writes what:**
   - the student writes the learning objectives, the exercise designs and the tutorial's explanations, in their own words;
   - Claude Code does the rest under the student's review: the implementation, the checks and the projects.

**The course's own warning:** a passing check proves a learner's code meets the check, not that the learner understood. Only a real tryout shows where the teaching works.

## The game, briefly

**The Noise Next Door** is a slapstick stealth-puzzle game made in Godot 4.7.2 by one student.
- **The player** is a raccoon who pranks four noisy campers at a party under his tree: the camper in his red beanie, the low-poly man, the girl and the fire keeper.
- **Their sight** is drawn on the ground as cones.
- **Earlier assignments built** the cones' shader (tag `a5`), the particle effects (`a6`), the raccoon's jump animation (`a7`) and the game's pitch (`a8`).
- **This assignment adds one layer:** what the campers do about what they hear and can't see.

## The technique: an occupancy map

**What it is:** a grid laid over the camp. Each cell holds the chance that the raccoon is there, as the campers believe it. One more share holds "somewhere off the map". It all adds up to 1.

**What changes it:**
- **Hearing:** a noise someone hears puts 0.8 of all the chance back where it came from. It's added, not multiplied, so a noise from a spot they've already checked still counts.
- **Spreading:** every update, part of each cell's chance moves to its eight neighbours: where he could have moved. It goes round tents, tables and the stream, never through them, and never diagonally between two walls that meet at a corner.
- **Looking:** every cell a camper can see right now goes to zero. Looking and not finding him is evidence too.
- **Scaling back up:** the rest is scaled back up to add to 1. If nothing's left, it's all off the map.
- **Seeing him:** all of it goes onto his cell.

**Why it's worth teaching:**
- It's the step past guards who either see you or don't. They act on what they don't know: where he might have gone, and which spot is worth a look.
- A player can read it and play with it, which is what a lure is.

**Where it comes from:** Damián Isla, "Third Eye Crime: Building a Stealth Game Around Occupancy Maps", AIIDE 2013 (DOI 10.1609/aiide.v9i1.12663). Its abstract notes that AI algorithms rarely form the core mechanic of a commercial game. Its subject is Third Eye Crime, an iOS stealth puzzler whose gameplay relies heavily on occupancy maps. Anything said here about Third Eye Crime past that is the author's own reading of the game.

**Built into Godot?** No. Godot gives two things it stands on:
- the walkways the campers walk on (NavigationServer3D);
- the rays of their sight (the physics space's ray queries).

The map is written from scratch in GDScript, and the tutorial shows all of it.

## Where it does real work: one man to each noise

| What the raccoon does | Before this assignment | Now |
|---|---|---|
| Laughs behind the woodpile while the keeper stokes the fire | Every man in earshot walked over | One man is sent: of the free men who heard it, the one with the shortest walk. If that's the keeper, the fire's left unwatched. The others turn and look from where they stand |
| Laughs at one spot, then at another a few metres off | Whoever was wondering walked on to the newest | Each call more than 2.5 m from a lead is a lead of its own, with its own man |
| Laughs from hiding: the bush, or the keeper's box | The men came and looked round it | The one sent comes right up and peers in. Hidden, he still isn't seen |
| Runs past, his footfalls heard | Those wondering went toward the newest footfall | The same: footfalls close together are one lead, and its man follows them |
| Gets away from a chase round a tent | A head-scratch for 3 s, then back | The same head-scratch. Then each man who was chasing takes one look, within 4 m, at a different place he might be |
| Is seen | A fright | A fright, as before: the leads are dropped, and the chase takes over |

**The player's tactics:**
- **Lure one off his post:** laugh where the man you want has the shortest walk.
- **Split them:** call in one place, then in another.
- **Call from hiding:** whoever comes can only peer in.
- **Then move:** the one sent looks toward where you could have slipped to.
- **Lead one on:** run past, and your footfalls draw him after you.

**What doesn't change:**
- the game's tutorial, which makes no leads;
- the girl, who is never sent;
- the cake's chase and the shoo;
- every task and hint;
- every earlier test's expected value.

## How the camp's map works

- **The grid:** 50 × 50 cells of 0.75 m over the walkways' area, 18.5 m round the camp's middle.
- **Its walls** are read once, on the camp's first physics tick, from the colliders: 11 to 12 ms.
- **Asleep** until a camper hears a noise. Asleep, it costs nothing.
- **Every 6 physics ticks (0.1 s), an update:**
  - ticks 1 and 2: the spread, half on each;
  - ticks 3 to 6: each camper's clearing, one to a tick;
  - tick 6: the update's end. What they saw is wiped, the rest is scaled back up, and the leads are checked.
- **The clearing uses the cone's own test,** for a standing raccoon in each cell's middle, so the map and the cones can't disagree. The bush and the keeper's box are seen into only from 1.25 m.
- **Their eyes, while it's awake,** read the head off their clip's own keys on the physics tick, not off the drawn skeleton. Assignment 7 showed that the clips and the game run on two clocks, and this keeps what they see the same at every frame rate.
- **A lead is done** once its man has looked about at it, or once its spot's been seen. One nobody's on is dropped after 12 s.

| Name | Value | What it is |
|---|---|---|
| CELL | 0.75 m | a cell (the brief planned 0.5 m) |
| UPDATE | 6 ticks (0.1 s) | how often the map updates |
| SPREAD | 0.8 | the share of a cell's chance that moves on each update |
| HEARD | 0.8 | the share of the chance a noise puts on its lead |
| CLAIM | 2.5 m | a noise this near a lead is the same lead |
| LOOK_TIME | 3 s | how long the man sent looks about |
| PEEK | 1.25 m | how close a man must be to see into the bush or the box |
| AFTER_NEAR | 4 m | how far a man goes for his one look after a lost chase |
| AFTER_LOOK | 2 s | how long that look is |

## The debug view: F3

- **The key:** a new input action, `ai_debug`, on F3. It's added in code, so `project.godot` is unchanged.
- **On the ground:**
  - the chance, as heat;
  - the cells just cleared, in blue;
  - each lead, as a ring with a line from the man sent to it.
- **In a corner:**
  - in the game: "asleep", or "awake" with how many leads there are and the last update's cost;
  - in the greybox: what's off the map, the likeliest cell's chance, and the last update's cost.
- **It only reads the map,** and changes nothing.

## The pictures: one lure, in play

The author took two screenshots of a windowed run of the game on 12 Dec 2026, with F3 on. The brief leaves whether the view reads well to the author's eyes. The author's verdict: "looks really good".

**01, the camper sent.** The raccoon has just laughed, in the open.
- **The lead** is the small bright ring round him: the spot the noise put its chance on, 1 m wide.
- **The fainter ring** is 2.5 m round it. A noise inside it counts as the same lead.
- **The man sent** is the camper in the red beanie, with a yellow line from him to the lead, and a "?" over him.
- **The heat** is brightest round the lead, and fades to red as it spreads.
- **The blue cells** are what the campers can see, just wiped.
- **The corner** reads "awake, 1 lead".
  - The most work in one tick was 0.57 ms, against the 2 ms budget.
  - Its "last update 1.49 ms" is the whole update, all six ticks.

**02, moments later.** The camper has walked up to the lead and looks about there.
- **His cone** has wiped the cells round it, in blue.
- **The raccoon** has slipped away, out of everyone's sight.
- **The chance** has spread over the ground nobody can see, including the spot the raccoon slipped to.
- **The others** are still at the party by the fire.

## The brief, written before the build

**When:** committed as `38ea701` on 10 Dec 2026, before the build's first prompt.

**The learner:** a Godot programmer who writes GDScript and has finished the course's first seven assignments.
- **They know** nodes, scenes and signals, the physics tick, raycasts and finite state machines.
- **They don't know** AI that keeps track of what it can't see: chance on a grid and how it spreads, why looking and not finding is evidence, and how guards share one belief and split up the work.

**The author's learning objectives,** in the author's words:

| # | After the tutorial, the learner can… | Exercise |
|---|---|---|
| 1 | understand the source of the noise | 1, the source |
| 2 | initiate a search by triggering an action | 2, the search |
| 3 | understand the working of the system to evade, to attract attention, and the workflow of the gameplay to sneak around and avoid detection | 3, the spread and the look |

**The author's exercise designs,** in quotes where they're the author's words:
- **Exercise 1:** "The learner code should help the system to identify the correct cell, if not it should help to redirect to the correct cell."
- **Exercise 2:** "The check should identify if the search was initiated to the correct cell. It should also interact with the objects, the elements within the correct cell." Its typical wrong answer: "It should not spend too much time in the search."
- **Exercise 3:** a line of Claude Code's, which the author chose ("we can go ahead with this"): a cell a guard can see goes to zero, and the rest still adds up to 1. The author also chose that the check makes sure the chance never gets through a tent ("Wiping and spread").

**The rules:** seven for the map (M1 to M7) and eight for who's sent (S1 to S8), each measurable. For example:
- M1: it all adds up to 1 after every update;
- M2: nothing gets through a wall, or a corner;
- S1: a new lead sends exactly one man, on the tick the noise is heard.

**The budget,** at 60 fps, with all four campers and three leads open:
- 0.2 ms per camper per frame;
- 0.8 ms in all;
- no physics tick over 2 ms.

**Predicted learner challenges:**
- **The author's:** "too long a search".
- **Claude Code's, which the author kept as predictions:**
  - not scaling back up after wiping;
  - leaking through tents, or diagonally between two that touch;
  - wiping cells behind a tent, which a guard can't really see.

**Predicted failures in the implementation,** each with the check that would catch it:
- the map and the cones disagree;
- chance leaks or is miscounted;
- a division by zero;
- two men sent to one noise;
- the keeper's box sends two;
- it depends on the frame rate;
- it costs more than the budget;
- an earlier test's behaviour changes.

**Three of them showed up in the build, and the checks caught them:**
- **over the budget:** with 0.5 m cells, the spread took up to 3.64 ms in a tick;
- **an earlier test's behaviour changed:** in `test_box_scare.gd`, a different man now carries the keeper's box;
- **a difference between frame rates,** outside the map: from the keeper's lure on, the 30 fps run fell out of step with the others.

## Five dated revisions: what the build changed

Each is a dated revision below the brief, which stays as it was. Each was the author's choice, made from Claude Code's options.

1. **10 Dec 2026, cells of 0.75 m and the spread over two ticks.** With 0.5 m cells, the spread alone took 2.14 ms a tick on average, and up to 3.64 ms. Both fixes were fallbacks the brief already listed. The author: "Keep it".
2. **10 Dec 2026, when a lead's done.** The brief's rule, done once its chance fell to a quarter, couldn't work: the chance spreads off its spot in 0.1 to 0.2 s, before any man gets there. Now a lead is done by its man's look, or once its spot's been seen. The author chose "His look, or spot seen". The same revision has an earlier test measure the keeper's box being carried from when the man is up out of his bend: "Measure from when up".
3. **11 Dec 2026, the one look after a lost chase.** It's measured round a tent, and in the open, where the men see all round the spot and go straight back.
4. **12 Dec 2026, the cost and the same decisions.**
   - An alarmed camper sees 14 m, and their clearing took up to 2.6 ms in a tick. The author chose "4 ms while alarmed" for those ticks.
   - From the keeper's lure on, the 30 fps run was out of step with the others, so the comparison across frame rates is who's sent and when. The author chose "Who and when".
5. **12 Dec 2026, exercise 3's check and its wrong answers.** The author chose "Wiping and spread", and kept the three wrong answers: "yes i agree i would like to consider them".

## How it was built, in order

| Step | What | Commit |
|---|---|---|
| 1 | The brief | `38ea701` |
| 3 | The map alone, `occupancy_map.gd`, and its test | `db809a7` |
| 4 | The camp's map, `camp_leads.gd`, and the F3 view | `db809a7` |
| 5 | One man to each noise | `da0929c` |
| 6 | One look each after a lost chase | `da0929c` |
| 7 | Their eyes on the clip, the cost, the same decisions at every frame rate | `d95f1c6` |
| 8 | The whole list of earlier tests, unchanged | (run in step 7) |
| 9 | `teach/`: the two projects, the checks, the tutorial | `d7e2dd1` |

## The evidence

**The tests,** each run headless, all passing:

| Test | Checks | Frame rates | What it covers |
|---|---|---|---|
| `test_occupancy_map.gd` | 20 | 30, 60, 144 | the map alone: it adds up to 1, walls and corners, how fast the front moves, everything cleared, a noise in a cleared cell, the spread in halves |
| `test_camp_leads.gd` | 106 | 30, 60, 144 | the real level through real input: the scenarios below, the cones, F3, the cost and the same decisions |
| `test_teach.gd` | 14 | 60 | teach/: each check passes on the solution, fails on the starter, and catches four wrong answers |

**The camp test's scenarios:**
- one laugh all three men hear;
- two laughs;
- footfalls;
- the bush and the keeper's box;
- the keeper lured off the fire;
- seen while checking;
- two lost chases;
- three leads at once;
- alarmed campers clearing.

**Broken on purpose:** the map's test fails each of four ways: corners cut, the spread done in place, a noise multiplied in, and no guard against an empty map.

**Deterministic:**
- no random numbers in the map or in who's sent;
- ties go by cell number and the men's fixed order;
- the campers' own random numbers are seeded from their names;
- the tests run at pinned frame rates.

All 15 decisions in the camp's test match at 30, 60 and 144 fps: who's sent, in order, and how many ticks after what sent him.

**The cost,** measured headless:

| What | Measured | Budget |
|---|---|---|
| Asleep | nothing | nothing |
| Three leads open, each camper | 0.019 to 0.028 ms a tick | 0.2 ms |
| Three leads open, in all | 0.22 to 0.27 ms a tick | 0.8 ms |
| The most in one tick | 0.83 to 0.88 ms | 2 ms |
| The most where an alarmed camper clears | 2.1 to 2.6 ms | 4 ms |
| Their eyes on the clip | within 0.05° of a posed copy | — |

**The earlier tests:** every one passes at its count. The one exception is one check of `cost_effects.gd`, which already failed at the baseline before this assignment.

## The teaching package: teach/

**Two standalone Godot 4.7 projects,** `teach/starter/` and `teach/solution/`, that a learner opens without the game:
- **the greybox:** a fenced floor 18 × 12 m, in 0.5 m cells, with three tents (B and C touch at a corner) and a bush;
- three guards with cones;
- a red target, moved with the arrow keys or WASD, that makes a noise with Space;
- F3 for the map.

**Free to share:**
- it's all shapes: none of the game's models, no bought assets;
- it's under the MIT licence;
- credits are in `SOURCES.md`.

**What's in each:**
- **The solution's `occupancy_map.gd`** is the game's own, byte for byte.
- **The starter** has `hear()`, `spread()`, `clear()` and `normalise()` emptied, and the search unwritten.
- **The two differ only** in those two files and the project's name.

**The exercises,** each run with one command from the project's folder: `godot --headless --fixed-fps 60 --path . --script res://checks/exercise_1.gd`.

| Exercise | The learner writes | The check | The starter fails with |
|---|---|---|---|
| 1, the source | `hear()` | A noise from a cell the map had crossed off puts 0.8 of the chance on it, and it all still adds up to 1 (3 checks) | "The noise came from cell (27, 19), but after hear() the chance on it and the cells round it adds up to 0.0000, not HEARD (0.8)." |
| 2, the search | `send_guard()` and `search_over()` | One guard, the free one with the shortest walk, goes to the bush the noise came from, comes close enough to see in, looks for 3 s, no longer, and goes back (9 checks) | "Nobody went to search: on the tick the noise was heard, every guard was still at its post." |
| 3, the spread and the look | `clear()`, `normalise()` and `spread()` | A cell a guard can see goes to 0, the rest adds up to 1, and the chance spreads one cell an update, never through a tent (8 checks) | "Guard 1 can see cell (4, 3), but after clear() it still holds 0.0014." |

**The wrong answers the checks catch,** each made on purpose in a copy of the solution:
- **a noise multiplied in:** "added, not multiplied, since anything times 0 is still 0";
- **a search that never ends:** "It should not spend too much time in the search.";
- **not scaling back up:** "the chance adds up to 0.6614, not 1";
- **leaking past a tent's corner:** "Cell (8, 7), past tent A, holds 0.0100 after 2 updates, but the shortest way there round the tent is 3 steps."

**One no check here can catch:** wiping cells behind a tent, since the level gives which cells each guard sees. It's left for the tryout.

**The documents:**
- **`TUTORIAL.md`:** from the starter to the working map, with each check's command. Its explanations are the author's own (below). Claude Code laid it out and wrote the commands and controls.
- **`DEBUGGING.md`:** failures that really happened, each with what it looked like, why, and the fix. Among them:
  - the greybox's guards all stood in one corner;
  - one update took 11.6 ms;
  - in the game, a lead was finished before its man got there;
  - a noise heard between the spread's two halves lost most of its share.
- **`REPORT.md`:** who it's for, what it should achieve, the measured cost, the predictions, and the tryout, still to come.
- **`LICENSE`:** MIT.

## The author's own explanations, from TUTORIAL.md

**The technique:** "An occupancy map is a grid of probabilities tracking where the guards currently believe the target might be, alongside an "off-map" value for total uncertainty. Instead of switching abruptly between knowing your exact location and forgetting you completely, guards use this grid to reason about where you could have gone after breaking line of sight. As Damián Isla (2013) describes, Third Eye Crime projects this probability grid directly onto the floor; in my own reading of the game, exposing the guards' mental model turns stealth into a puzzle of actively manipulating their beliefs—using noise and brief sightings to steer their suspicion away from your actual path."

**Exercise 1:** "A noise provides fresh sensory evidence, concentrating `HEARD` (`0.8`) of the guards' suspicion onto the cells around the sound (`disc(at)`). We add this probability mass rather than multiplying it because multiplying against a previously cleared cell (`0.0`) would keep it stuck at zero forever—adding ensures guards can still investigate a sound coming from somewhere they just checked."

**Exercise 2:** "Dispatching only the free guard with the shortest walk keeps the rest of the patrol distributed across the map, while the other guards simply turn to watch the area of suspicion from their posts. The search is kept short (`LOOK_TIME` = 3 s) because the target is constantly on the move; lingering at a single spot wastes time while the probability cloud spreads elsewhere."

**Exercise 3:** "Seeing empty tiles (`clear()`) rules out where the target can be, which is just as informative as hearing a sound. Because total probability across the map and off-map state must equal `1.0`, `normalise()` scales up the remaining unsearched cells—sharpening the guards' suspicion on hidden areas (or resetting via `forget()` if nothing remains). Each update, `spread()` diffuses probability into adjacent walkable tiles around obstacles, predicting where a moving target could have slipped away and creating predictable search waves you can sneak behind or lure away."

**What to try once every check passes,** the author's three scenarios:
- **Lure and slip:** make a noise behind a tent, then move away before the guard sent arrives, and watch its cone wipe the empty spot.
- **Watch the spread:** make a noise from the bush and stay still, and watch the chance bleed out round the tents.
- **Split the patrol:** make two noises on opposite sides of the map, to pull two guards off their posts at once.

## Who did what

**The author:**
- the three learning objectives and the exercise designs, in their own words;
- the tutorial's explanations;
- every choice in the five revisions;
- keeping or changing each of Claude Code's drafts: the learner, the extra checks, three wordings in the tutorial;
- the two screenshots;
- recording the film and running the tryout.

**Claude Code, under the author's review:**
- the brief's draft, from a plan the author reviewed;
- the implementation;
- the tests and the checks;
- the two projects;
- the drafts of `DEBUGGING.md` and `REPORT.md`, and the tutorial's layout and commands.

Every edit of Claude Code's the author kept for the tutorial is listed in `SOURCES.md`.

## What isn't done yet

- **The tryout:** nobody has worked an exercise yet. Until someone does, every claim about how well the teaching works is predicted.
- **The walkthrough film,** the test report and the `a9` tag.
- **The game design document's update** for the search stage.

## Limits

- **A passing check** proves a learner's code meets it, not that the learner understood.
- **Headless runs draw nothing,** so how the game looks is for the author's eyes.
  - The F3 view: "looks really good", on 12 Dec 2026.
  - Whether a lure reads as one in play is still to come.
- **This video is NotebookLM's summary** of these files. It may simplify or misstate details; the repo is the record.

## Words used

- **Occupancy map:** the grid of chances of where the raccoon might be, as the campers believe it.
- **Off the map:** the share of the chance that he's somewhere outside the grid.
- **Lead:** a noise's spot, which one man is sent to check.
- **The man sent:** of the free men who heard it, the one with the shortest walk along the walkways.
- **Physics tick:** the game's fixed step, 60 a second at every frame rate. The map decides on it.
- **Greybox:** a level made of plain shapes, for teaching.
- **Starter and solution:** the learner's project with the exercises unwritten, and the same project with them done.
- **Headless check:** a test script run without a window, which prints PASS or FAIL.

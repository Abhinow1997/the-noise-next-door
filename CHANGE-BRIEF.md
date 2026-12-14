# Change brief: The Noise Next Door

`the-noise-next-door` · CSYE 7270 · Assignment 9: teach one game-AI technique · Draft v1, 10 Dec 2026 · branch `assignment-9`

This is the plan for this assignment's change, written before the work. As the course asks, this file now holds only this assignment.

The brief before it, the animation's, is in history: as handed in at `e21bb3a` (22 Nov 2026), and with its later revisions at `829bfe1` (9 Dec 2026). Later changes go below as dated revisions, and the original text stays.

**Status (10 Dec 2026).**
- **Draft v1, made from PLAN.md.** I reviewed that plan on 9 Dec ("Yes, make the brief"), and this file supersedes it.
- **My learning objectives and exercise designs are in,** in my own words. I told them to Claude Code in chat on 9 and 10 Dec.
- **Still mine to write:** exercise 3's check and its wrong answer. They come as a dated revision, before teach/ is built.
- **When it's committed:** before the build's first prompt.

## The technique

**An occupancy map,** a kind of influence map. It's the technique Damián Isla built the stealth game Third Eye Crime around (Isla 2013, in the references).
- **The grid:** each cell holds the chance the raccoon is there, as the campers believe it.
- **Spreading:** the chance spreads with where he could have moved.
- **Clearing:** what the campers can see clears it.
- **Hearing:** what they hear puts it back where the noise came from.

**Why it's worth teaching.** It's the step past guards who either see you or don't. They act on what they don't know: where he might have gone, and which spot is worth a look. And a player can read it and play with it, which is what a lure is.

**Where it does real work.** It decides which of the three men goes to look when they hear something.
- Every noise becomes a lead, and one man is sent to each lead.
- So the raccoon's laugh becomes his distraction. One call pulls one man to one spot, and a second call pulls a second man. He can split them up and lure them off what they're guarding.
- It replaces two things:
  - today's rule, where every man who hears a noise walks over to it;
  - the head-scratch on its own after a lost chase.

**How it came about** (9 Dec 2026):
- **The technique:** I picked the occupancy map from Claude Code's ideas: "Yea i like that idea".
- **The distractions:** I turned its first plan, a hunt of up to 12 s over the camp, toward distractions: "more focus should be on distraction tactics also they go out and hunt for him too agresssively is not needed imo but i like the divide and concer section of the 3 ppl the tactic of call for distraction to identfy one to a cell is good".

## The learner

(Claude Code's draft, for me to keep or change.)
- **Who:** a Godot programmer who writes GDScript and has finished this course's first seven assignments.
- **What they know:** nodes, scenes and signals; `_physics_process` and the physics tick; raycasts; and a finite state machine like the campers'.
- **What they don't know:** game AI that keeps track of what it can't see. That means:
  - chance on a grid, and how it spreads;
  - why looking and not finding is evidence;
  - how several guards share one belief and split up the work.

## Learning objectives (mine)

Each is mapped to an exercise and the check that exercises it.

| # | After the tutorial, the learner can… (my words) | Exercise | Its check |
|---|---|---|---|
| 1 | understand the source of the noise | 1, the source | The chance goes on the correct cell, the one the noise came from |
| 2 | initiate a search by triggering an action | 2, the search | The search goes to the correct cell, the guard comes up to what's in it, and it doesn't take too long |
| 3 | understand the working of the system to evade, to attract attention, and the workflow of the gameplay to sneak around and avoid detection | 3, the spread and the look | Mine to write, before teach/ is built |

- **Objectives 1 and 2** are one sentence of mine, split at its "and".
- **The checks' wording in this table** is Claude Code's summary of my designs, which follow in the exercise plan.

**Where each exercise sits in the code** (Claude Code's):
- **Exercises 1 and 3:** the map's noise, and its spread and clearing, in `occupancy_map.gd`. So the solution's copy can be the game's.
- **Exercise 2:** who's sent and the search, in the greybox guards' own code.

---

## Facts from the code

(Claude Code's, 9 Dec 2026, from the files named, at `829bfe1`.)

**Hearing, today.**
- **`campsite.gd` `noise()` (:729):** whoever's within a noise's radius hears it. While the party's music plays, the radius is 0.6 times as far (`PARTY_MASK`), unless the noise is sharp.
  - His laugh is sharp and heard 8 m round (`HEAR_CHITTER`).
  - His running is sharp and heard 6 m round (`HEAR_STEPS`), as a footfall every 0.4 s.
  - His landing from a jump is the same.
- **`camp_person.gd` `hear()` (:712):** anyone at their routine who hears it wonders (INVESTIGATE). A sharp noise also turns anyone already wondering to it.
- **`_investigate()` (:1888),** for everyone who heard it:
  1. They turn to it for 0.6 s. Each gets the "?", and one "huh?" is said for all of them.
  2. **Every man among them** walks to 1.3 m short of it (`STOP_SHORT`). The girl doesn't.
  3. They look about for 3 s (`LOOK_TIME`), in `look_about`.
  4. Then they go back.
- **Two places already send only one:**
  - the keeper's box's rustle (`camp_box.gd` `_rustle()`, :243) sends the nearest who hears it and isn't busy;
  - the tutorial's laugh (`camp_tutorial.gd`, :503) is heard only by the nearest at work.

**Losing him, today.**
- **`_chase()` (:1964):** a chase that hasn't seen him for 2.5 s (`LOSE`) goes to SEARCH.
- **`_after_him()` (:2016):** so does a shoo once he's out of sight.
- **`_search()` (:2114):** the head-scratch, `confused` where they stand for 3 s (`SEARCH_TIME`). Then they go back (RETURN).

**Seeing.**
- **`vision_cone.gd` `can_see()`:** never while he's hidden. Otherwise he's seen if he's within its reach (the flat distance) and within half its angle each side, and either of two rays is clear on layer 1. The rays go to 0.25 m and 0.45 m over his feet, his back and his head.
- **How far they see:**
  - 3.5 m at their routine (`SIGHT`): 0.6 of that dancing, 0.3 singing, 1.5 times as far in the firelight, and 0.55 of it while he sneaks;
  - 4.5 m wondering or confused (`CURIOUS_SIGHT`);
  - 14 m alarmed (`ALERT_SIGHT`).
- **Their eyes follow the drawn head.** Wondering and confused, their eyes follow the head as it's drawn (`_head_turn()`, :2150, read from the skeleton).
  - Their AnimationPlayer moves the skeleton on the process tick, its default.
  - So what they see then depends on the frame rate.

**Walking.**
- **The walkways** (`campsite.gd` `_bake_walkways()`, :1111): a navigation mesh baked from the static colliders on layer 1, the water's layer and the gap's layer. Its cells are 0.1 m. It covers 18.5 m round the camp's middle, and the chase's lane.
- **`_go()` (:2327):** asks `NavigationServer3D.map_get_path()` for the way there.

**Determinism.**
- Each camper's `_rng` is seeded from their name (`_ready()`, :481).
- Physics runs at 60 ticks a second at every frame rate, under `--fixed-fps` too.

**The cost.** The camp adds 1.60 ms a frame over an empty scene, headless (26 Nov 2026).

---

## The implementation specification

### What changes in play

| What he does | Today | With the map |
|---|---|---|
| Laughs behind the woodpile while the keeper stokes the fire | Every man in earshot walks over to look | One man is sent: whoever has the shortest walk, so the keeper if it's him. The others turn and look from where they stand. The fire's unwatched while he's gone |
| Laughs at one spot, then at another a few metres off | Whoever's wondering walks on to the newest | Each call is its own lead with its own man. The second call pulls a second man, if a free one heard it |
| Laughs from hiding (the bush, the keeper's box) | The men come and look round it | The one sent comes right up and peers in. Hidden, he still isn't seen, and the man goes back |
| Runs past, his footfalls heard | Those wondering go on toward the newest footfall | The same: footfalls close together are one lead, so its man follows them |
| Laughs, then sneaks off along the edge of someone's view | — | Unseen, so the spot he's in is crossed off: sneaking fools them |
| Gets away from a chase round a tent | They stop, scratch their heads for 3 s and go back | The same head-scratch. Then, on the way back, each man who was chasing takes one look at a different place he might be, within 4 m: behind the tent, or round the woodpile |
| Is seen | A fright, as now | A fright, as now: the leads are dropped and the chase takes over |

**How he can use it,** the distraction tactics:
- **Lure one off his post:** laugh where the man you want has the shortest walk. That way you can pull the keeper off the fire, the camper off his pegs, or the low-poly man away from the speaker.
- **Split them:** a call in one place, then another somewhere else.
- **Call from hiding:** whoever comes can only peer in.
- **Then move:** the one sent looks toward where you could have slipped to, within 2 m, so staying put isn't safe.
- **Lead one on:** run past, and your footfalls draw him after you.

**What doesn't change:**
- the tutorial: no leads while it runs;
- the girl: she turns and looks from where she stands, and is never sent, as now;
- the music cutting out: they wonder where it went, and the low-poly man sets the speaker back up, as now;
- the cake and its chase, the shoo, anger past the chase's range, and climbing a tree;
- every task and every hint;
- every existing test's expected value.

### How the map works

- **The grid:** 0.5 m cells over the walkways' area (18.5 m round the camp's middle), 74 × 74.
  - Each cell holds the chance he's there.
  - One more share holds "somewhere off the map".
- **Asleep** until there's something to track: a lead, or a chase that's lost him. Asleep, it costs nothing.
- **What goes in:**
  - **A noise someone hears:** a lead. `HEARD` of the chance goes onto a disc `LEAD_DISC` wide round where it came from. It's added, not multiplied, so a noise from a spot they've already crossed off still counts.
  - **He's seen:** all of it goes onto where he's seen.
  - **A chase loses him:** all of it goes onto where he was last seen.
- **Every `UPDATE`** (6 physics ticks, 0.1 s):
  1. **Spread:** each cell passes part of its chance to its eight neighbours, a random walk.
     - It goes round tents, tables and the stream, never through them, and never diagonally between two walls that meet at a corner.
     - Its front moves at least 5 m/s every way, faster than his run (4 m/s).
     - What crosses the grid's edge goes "off the map".
  2. **Clear:** every cell any camper can see right now goes to zero.
     - "Can see" is the cone's own test, for a standing raccoon in the cell's middle: its reach, its angle and its two rays. So the map and the cone can't disagree.
     - The reach is the one they'd see a standing raccoon at, so a sneaking one fools them.
     - The bush and the keeper's box are the exception: they can't be seen into from further than `PEEK`.
  3. **Normalise:** it all sums to 1 again. If nothing's left on the grid, it's all off the map.
- **A lead is done** when any of these happens:
  - its man has looked about at it;
  - someone's seen the spot and he wasn't there: its chance has fallen to `DONE` of what it had;
  - nobody's checked it for `LEAD_KEEP`.
- **With no leads left,** and no lost chase being looked into, the map goes back to sleep.

### Who's sent: one to a cell

- **Who can be sent:** the three men who heard it and aren't busy.
  - **Busy** means alarmed, carrying something (a log, the box, the speaker), or at the cake.
  - **At a routine job** (stoking, pegging), a man can be sent, so a noise can lure him off his post.
  - **The girl** is never sent, as now.
- **Which one:** the shortest walk to the lead along the walkways. A tie goes to the men in a fixed order: the camper, the low-poly man, the keeper.
- **One lead, one man:**
  - **A noise within `CLAIM` of a lead someone's checking** moves that lead, and its man goes on to it.
  - **A noise anywhere else** is a new lead, for a free man who heard it.
  - **If nobody free heard it,** the nearest man already checking who heard it switches to it, as now.
- **The man sent:**
  1. turns to it ("?", the one "huh?");
  2. walks to 1.3 m short of it, as now, or to `PEEK` of the bush or the box;
  3. looks about there for `LOOK_TIME` (3 s, as now), facing the map's likeliest cell within `LEAD_NEAR` of the lead: where the raccoon could have slipped behind something;
  4. goes back.
- **Everyone else who heard it** turns to it and looks about from where they stand, then goes back. They still wonder (INVESTIGATE) and still show the "?", as now. They just don't walk.
- **The box's rustle** keeps its own rule: the nearest who isn't busy comes right up and bends over it. That one counts as the lead's man, so nobody else is sent.
- **After a lost chase:**
  1. The head-scratch comes first, as now (SEARCH, 3 s).
  2. Then, on his way back, each man who was chasing takes one of the map's likeliest places within `AFTER_NEAR` of him. Each takes a different one, at least `CLAIM` apart.
  3. He walks there, looks about for `AFTER_LOOK`, and carries on back.
  4. A man with no place that near goes straight back, as now.

### The rules, as they'll be measured

**The map's:**
- **M1.** After every update, the grid's chance plus the off-the-map share sums to 1, within 1e-5.
- **M2.** No chance gets into a space walled off from where it started, not even diagonally through a corner where two walls meet.
- **M3.** From one cell, chance first reaches a cell n steps away (eight neighbours) after n updates, not sooner.
- **M4.** On an update, a cell holding any chance is cleared exactly when some camper's cone would see a standing raccoon in its middle. The bush and the box are the exception: they're cleared only from `PEEK` or nearer.
- **M5.** With every cell cleared, it's all off the map, with no division by zero and no NaN.
- **M6.** A noise puts `HEARD` of the chance on its lead's disc, even where the map was zero.
- **M7.** Seen, all of the chance goes onto his cell and every lead is dropped, on the same tick.

**Who's sent:**
- **S1.** A noise that starts a new lead sends exactly one man, on the tick it's heard: of the free men who heard it, the one with the shortest walk. A new lead is one more than `CLAIM` from any lead being checked. The music cutting out never starts one.
- **S2.** Within one tick, every other camper at their routine who heard it is wondering (INVESTIGATE). Each stays within 0.5 m of where they were till they go back.
- **S3.** Two noises more than `CLAIM` apart, each heard by a free man, send two different men.
- **S4.** A noise within `CLAIM` of a lead being checked moves the lead. Its man goes on to it, and nobody else is sent.
- **S5.** If nobody free heard a new lead's noise, the nearest man already checking who heard it switches to it.
- **S6.** The man sent comes within 1.3 m of the lead, or `PEEK` of the bush or the box. He looks about for `LOOK_TIME`, facing the map's likeliest cell within `LEAD_NEAR`, then goes back.
- **S7.** After a lost chase:
  - the head-scratch comes first and lasts `SEARCH_TIME`;
  - then each chaser's one look is within `AFTER_NEAR` of where he was, and lasts `AFTER_LOOK`;
  - no two looks are within `CLAIM` of each other.
- **S8.** No leads while the tutorial runs.

### The numbers

(Claude Code's, to tune in play.)

| Name | Value | What it is |
|---|---|---|
| `CELL` | 0.5 m | a cell of the grid |
| `UPDATE` | 6 ticks (0.1 s) | how often the map updates |
| `SPREAD` | 0.8 | the share of a cell's chance that moves on at each update, an eighth to each neighbour. The rest stays, and so does any share that would go into a wall |
| `HEARD` | 0.8 | the share of the chance a noise moves onto its lead |
| `LEAD_DISC` | 1 m | how wide a lead starts |
| `CLAIM` | 2.5 m | a noise this near a lead is the same lead |
| `LEAD_NEAR` | 2 m | how far round its lead the man sent looks |
| `DONE` | 0.25 | a lead's done once its chance falls to this share of what it had |
| `LEAD_KEEP` | 12 s | a lead nobody's checked is dropped |
| `PEEK` | 1.25 m | how close you have to be to see into the bush or the box: as close as the box's check comes (`CHECK_NEAR`) |
| `AFTER_NEAR` | 4 m | how far a man goes for his one look after a lost chase |
| `AFTER_LOOK` | 2 s | how long that look is |

### How it's built

**New files:**
- **`scripts/occupancy_map.gd`:** the map alone.
  - Plain arithmetic on packed arrays, with no nodes.
  - So it can be tested on its own and copied into teach/.
- **`scripts/camp_leads.gd`:** the camp's map, its leads, and who's sent.
  - It reads the walls once, from the walkways' colliders, after they're baked.
  - It runs on the physics tick.
  - It's the map's one authority: nothing else writes to it.
- **`scripts/leads_view.gd`:** the debug view (below).

**Changed files:**
- **`camp_person.gd`:**
  - `hear()` asks the camp whether they're the one sent;
  - `_investigate()` walks only if they are, and looks toward their lead;
  - `_return()` can go by the one look after a lost chase;
  - while the map's awake, their eyes follow the clip's head as the clip has it at that moment on the physics tick, not as it's drawn. The angles are the same, read from the clip, not the skeleton.
- **`vision_cone.gd`:** `can_see()` gains a test for a point that the map can call. The cone sees exactly as now.
- **`campsite.gd`:** `noise()` and `saw()` reach the map, and it builds the leads after the walkways.
- **`main.gd`:** the debug view's input action, and no leads while the tutorial runs.

**What isn't added:**
- no new state in the campers' machine;
- no new clips: they use `walk`, `look_about`, `bend` and `confused`;
- nothing in `shaders/`;
- nothing that needs the camping pack.

**Named changes:**
- the campers' reaction to a noise: one man sent, the others looking from where they stand;
- the one look each after a lost chase;
- their eyes while the map's awake;
- the cone's point test, with the cone's own sight unchanged;
- the debug view and its input action.

### The debug view

- **The key:** a new input action, `ai_debug`, on F3, shows and hides it.
- **On the ground:**
  - the chance, as heat;
  - each lead, as a ring with a line from its man;
  - the cells cleared in the last update.
- **In a corner:** whether the map's asleep, how many leads there are, and the last update's cost.
- **How it's made:** in code, with an unshaded StandardMaterial3D. It reads the map and writes nothing.

### Boundaries

These stay unchanged, as the assignment sets them:
- his movement, collision and input. The only addition is the debug view's action. It's added in code beside the others (`main.gd` `INPUTS`), so `project.godot` stays as it is. F3 is free: the developer menu uses F1 and F9 (`dev_menu.gd`);
- the game-state authority, from the animation: the game's code decides, what's drawn only reads it, and each animated node has exactly one writer;
- the earlier effects;
- the earlier tests.

The map gets one authority of its own, `camp_leads.gd`, and the F3 view only reads it.

And as the project sets them (CLAUDE.md):
- `shaders/`;
- the clips, as resources;
- the camping pack, on disk only;
- the effects' settings;
- the renderer and `project.godot`.

### The clock, determinism and the budget

- **The clock:** the physics tick.
  - The map updates every 6 ticks, with its work spread over the six: the spread on one, each camper's clearing on its own, and the leads on another.
  - Who's sent is decided on the tick the noise is heard.
- **Determinism:**
  - no random numbers in the map or in who's sent;
  - ties go by cell number and the men's fixed order;
  - the campers' own random numbers are seeded from their names, as now;
  - the tests run at a pinned frame rate (30, 60 and 144 fps) with fixed placements;
  - their eyes follow the clip on the physics tick, not the drawn head.
- **The budget,** with all four campers' eyes on the map and three leads open, at 60 fps:
  - at most 0.2 ms per camper per frame, 0.8 ms in all;
  - no physics tick over 2 ms;
  - nothing while the map's asleep.
- **Keeping it down:**
  - rays only for cells that hold some chance;
  - the spread only over the box round them;
  - if that's still over: cells of 0.75 m, or the spread split over two ticks.

### The evidence split

| Rule | Checked by | How |
|---|---|---|
| M1 the sum, M3 the front, M5 all cleared, M6 a noise in a cleared cell | `tests/test_occupancy_map.gd` | The map alone, step by step, on small made-up grids |
| M2 the walls and corners | `tests/test_occupancy_map.gd` | A walled-off room, and two walls meeting at a corner: nothing gets through |
| M4 agreement with the cone | `tests/test_camp_leads.gd` | He's put in sample cells, and the cone's asked, against what the map cleared |
| M7, S1 to S7 | `tests/test_camp_leads.gd` | The real level through real input, at 30, 60 and 144 fps (below) |
| S5, and a man wondering turning to a second laugh | `scripts/tasks_test.gd`, unchanged | Its laugh checks, as they are |
| S8 no leads in the tutorial | `scripts/tutorial_test.gd`, unchanged, and `tests/test_camp_leads.gd` | The tutorial's run, and no lead made while it runs |
| The same decisions at every frame rate | `tests/test_camp_leads.gd` | Each run logs who's sent where and on which tick, and the three logs must match |
| The cost | `tests/test_camp_leads.gd` | `Time.get_ticks_usec()` round the map's work, against the budget |
| F3 | `tests/test_camp_leads.gd` | The key pressed through `Input.parse_input_event()`: the view shows, then hides |
| The earlier tests | The whole list | Every one at its count, unchanged |
| That the F3 view is readable | My eyes | At the game camera, in a windowed run |
| That a lure reads as one in play: the one sent, the others looking on, the fire left alone | My eyes | In play, and in the film |

---

## The exercise plan (my designs)

For each exercise: what the starter gives, what the learner writes, what the check asserts, and what a typical wrong answer prints. My words are in quotation marks, with the spelling fixed. Everything else is Claude Code's, from my answers, and says so.

**Exercise 1: the source** (objective 1)
- **The starter gives:** the rest of the project, already working (Claude Code's, from my answers).
- **The learner writes:** "The learner code should help the system to identify the correct cell, if not it should help to redirect to the correct cell."
- **The check asserts:** the chance goes on the correct cell, the one the noise came from. That's Claude Code's line, to which I said "yes". Its reading of "if not", which I left as it is: the noise comes from a cell the map had already crossed off, and the chance still goes there.
- **A typical wrong answer:** the map stays on the old cell. Its message names the correct cell, to point the learner to it (Claude Code's, from my answer).

**Exercise 2: the search** (objective 2)
- **The starter gives:** the rest of the project, already working (Claude Code's, from my answers).
- **The learner writes:** both parts, sending the guard and ending the search, since the check tests both (Claude Code's, from my answers).
- **The check asserts:** "The check should identify if the search was initiated to the correct cell. It should also interact with the objects, the elements within the correct cell." Claude Code took two things as read, and I left them as they are:
  - the correct cell is the one the noise came from;
  - interacting is the guard coming right up to what's in the cell, the bush or a box, and looking in, as the game's men do.
- **A typical wrong answer prints:** "It should not spend too much time in the search." Too much time is longer than the game's men look about for: 3 s (`LOOK_TIME`).

**Exercise 3: the spread and the look** (objective 3)
- **Its part of the code,** proposed by Claude Code: where a guard can see, the chance is wiped, and the rest spreads to where he could have gone. That decides where the guards look next, and so where it's safe to be, which is what sneaking and luring depend on.
- **What the check asserts, and what a wrong answer prints:** mine to write, as a dated revision before teach/ is built.

**What Claude Code holds each check to:**
- it fails on the starter on an assertion whose message teaches, never on a script error: the starter's stubs run and return wrong answers;
- it passes on the solution;
- it runs headless with one command, given in TUTORIAL.md;
- and one more check, of its own: the solution's `occupancy_map.gd` is the game's, byte for byte.

## teach/

- **`teach/starter/` and `teach/solution/`:** two standalone greybox Godot projects, each opened on its own. Each has:
  - a floor, boxes for tents, and a bush;
  - three guards with cones;
  - a target moved with the keys, which makes a noise with Space;
  - the F3 view.
  - It's all shapes: no camping pack, and no raccoon model.
- **A licence:** MIT, for teach/.
- **The documents:**
  - `teach/TUTORIAL.md`: my explanations, from the starter to the working map, with each check's command;
  - `teach/DEBUGGING.md`: from failures that really happen while it's built;
  - `teach/REPORT.md`: who it's for, what it should achieve, the measured cost, and the tryout.
- **SOURCES.md:** credits everything in teach/ and the paper the technique comes from. Any edit of Claude Code's that I adopt for the tutorial is recorded there too.

## Predicted learner challenges

`teach/REPORT.md` compares them with what the tryout shows.

**Mine:**
1. **Too long a search:** "It should not spend too much time in the search."

**Claude Code's drafts,** for me to keep, change or replace in my own words:

2. **Not normalising:** forgetting to normalise after clearing, so the chance shrinks away and every cell looks the same.
3. **Leaking:** spreading through walls, or letting chance slip diagonally between two walls that meet at a corner.
4. **The edge:** losing chance off the grid's edge, or making some there.
5. **Multiplying a noise in:** so a noise from a cleared spot is ignored.
6. **The nearest guard every time:** sending the nearest guard to every lead, so two go to one and none to another.
7. **Frames, not ticks:** updating once a rendered frame, so the spread's speed depends on the frame rate.

## Predicted failures in the implementation

1. **The map and the cone disagree:** it clears a cell the cone couldn't see, or leaves one it sees. Caught by the agreement check (M4).
2. **Chance leaks or is miscounted:** it gets through a wall, a corner or the stream, or is lost or made. Caught by the sum and wall checks (M1, M2).
3. **Dividing by zero:** everything's cleared and the map divides by zero. Caught by the all-cleared check (M5).
4. **One to a cell breaks:** two men are sent to one noise, or one man flips between two leads. Caught by S1, S3 and S4.
5. **The box's rustle sends two:** its own nearest, and the map's man. Caught by S1 on a rustle: one comes, and nobody else walks.
6. **It depends on the frame rate:** eyes read off the drawn head, or updates counted in frames. Caught by the same decisions at 30, 60 and 144 fps.
7. **It costs more than the budget:** caught by the cost check.
8. **An earlier test's behaviour changes:** caught by the whole list, run unchanged.

## The tests

**New: `tests/test_occupancy_map.gd`,** the map alone: M1, M2, M3, M5 and M6, and when a lead's done.

**New: `tests/test_camp_leads.gd`,** the real level through real input, at 30, 60 and 144 fps:
- **one laugh heard by all three men:** one walks, and the other two stay within 0.5 m (S1, S2);
- **two laughs:** two men, one to each (S3);
- **the keeper lured off the fire:** the pot tipped while he's away;
- **a laugh from the bush:** peered into, not seen, and back (S6);
- **a rustle in the box:** one comes, and nobody else walks;
- **footfalls:** leading one man on (S4);
- **lost round a tent:** after the head-scratch, two men look in two places, each within 4 m (S7);
- **seen while checking:** a fright, with the leads dropped (M7);
- **agreement with the cone** (M4);
- **the same decisions at every frame rate;**
- **F3;**
- **the cost.**

**Existing tests: all of them, unchanged.** The rules are made to keep them:
- everyone who hears a noise still wonders (INVESTIGATE), so every check that reads their state holds;
- after a lost chase, the head-scratch still comes first and still lasts 3 s;
- their cones still come back 5 s after they start back;
- a man wondering still turns to a second laugh (`tasks_test.gd`).

If one fails, the build stops and says which test and line.

## The film and the tryout

- **The film:** the hand-in's Godot walkthrough, at most 15 minutes, mine to record.
  - **Explain:** a map of where he might be, a noise as a lead, looking that clears it, and one man to a cell, with the citation.
  - **Show:** in the game with F3 on, the keeper lured off the fire and two men split apart.
  - **Try:** open teach/starter, run exercise 1's check, read its message, fix it, and see it pass.
- **The tryout:** at least one real person works an exercise, recorded in `teach/REPORT.md`. Without one, every claim about how well it teaches is labelled predicted.

## Order of work

1. **This brief:** my objectives and exercise designs written in, then committed, before the build's first prompt.
2. **CLAUDE.md:** brought up to this change: its lines that point at the animation's brief, the new tests, and the map's one authority. Done with my OK.
3. The map and its test.
4. The camp's map and the F3 view, for my eyes at the game camera.
5. Leads and one to a cell, with their scenarios.
6. After a lost chase: the one look each.
7. The cost, and the same decisions at every frame rate.
8. The whole existing list, unchanged.
9. teach/: first exercise 3's check and its wrong answer, mine, as a dated revision of this brief. Then the two projects, the checks, and TUTORIAL.md, DEBUGGING.md and REPORT.md.
10. The film, the tryout, TEST-REPORT.md (this assignment's alone) and the `a9` tag.

Once it's in, the GDD's search stage (§7.2) gets a minor version, with an entry in GDD-CHANGELOG.md.

## Decisions

These are Claude Code's picks in PLAN.md, kept at my word: "Yes, make the brief" (9 Dec 2026).

| Decision | Kept |
|---|---|
| After a lost chase | The head-scratch, then one short look each, divided, within 4 m |
| Who can be sent | The three men. The girl never is |
| A man at a routine job (stoking, pegging) | Can be sent, so he can be lured off his post |
| The bush and the box | Peered into up close. He's still never seen there |
| The debug key | F3 |
| teach/'s licence | MIT |
| A new decoy | Later, not in this build: tossing what's in his mouth while running, so it clatters where it lands, with no new key. If it's made, it starts as a revision of this brief |

## Short answers

1. **Is your technique built into Godot? If it is, what will your tutorial show of what it does underneath?**
   No. Godot gives two things it stands on:
   - the walkways (NavigationServer3D), which the men walk on and which give the length of each man's walk;
   - the rays (the physics space's ray queries), which are the cones' sight.

   Nothing in Godot keeps a belief of where something unseen might be. The map is written from scratch in GDScript, and the tutorial and teach/ show all of it.
2. **On which clock does your AI decide, and what does that cost at your agent count?**
   On the physics tick. The map updates every 6 ticks (0.1 s), and who's sent is decided on the tick a noise is heard.
   - **The animation's two clocks apply:** the campers' clips advance on the process tick. So the map never reads the drawn skeleton; their eyes follow the clip as it's keyed, on the physics tick.
   - **The cost** is measured per camper per frame at 60 fps, with all four campers and three leads open, against the budget: at most 0.2 ms per camper, 0.8 ms in all, and no tick over 2 ms. Asleep, it costs nothing. That's predicted, and it's to be measured.
3. **What makes your AI's behaviour deterministic enough to test?**
   - no random numbers in the map or in who's sent;
   - ties go by cell number and the men's fixed order;
   - the campers' own RandomNumberGenerators are seeded from their names;
   - the tests run at a pinned frame rate (`--fixed-fps` 30, 60 and 144) with fixed placements;
   - physics runs at 60 ticks a second at every rate;
   - their eyes follow the clip on the physics tick, not the drawn head.
4. **Which of your learning objectives can a headless check verify, and which can only a real learner show?**
   - **Objective 2, initiating a search:** a headless check can verify it. The search goes to the correct cell, the guard comes up to what's in it, and it doesn't take too long.
   - **Objectives 1 and 3 are about understanding.** A headless check verifies only the code: the chance goes on the noise's cell (1), and it's wiped where a guard can see and spreads to where he could have gone (3). Whether the learner understands where a noise comes from, or how to evade, draw attention and sneak, only a real learner can show, in the tryout.
   - **Only eyes** can show whether a lure reads in play.

## References

- Isla, D. (2013). "Third Eye Crime: Building a Stealth Game Around Occupancy Maps." *Proceedings of the AAAI Conference on Artificial Intelligence and Interactive Digital Entertainment (AIIDE 2013)*, 9(1). https://ojs.aaai.org/index.php/AIIDE/article/view/12663 (DOI 10.1609/aiide.v9i1.12663).

Whenever the film or the tutorial says how Third Eye Crime uses the technique, it cites this paper. Anything past what the paper says is labelled my own reading of the game.

(Drafted by Claude Code on 9 Dec 2026 from PLAN.md, which I reviewed the same day: "Yes, make the brief". The technique's description, the learner, the facts from the code, the rules, the numbers, the files, the tests, the predictions marked as its drafts, and the short answers are Claude Code's. The learning objectives, the exercise designs and the first predicted learner challenge are mine. I told them to Claude Code in chat on 9 and 10 Dec 2026, and it wrote them in. It fixed the spelling, added a few commas and small words, and showed me each change. Where an exercise's field is Claude Code's reading of what I said, it says so.)

---

### Revised 10 Dec 2026: cells of 0.75 m, and the spread over two ticks (the camp's cost)

The camp's map (`scripts/camp_leads.gd`), measured by `tests/test_camp_leads.gd` headless, went over the budget's 2 ms in a tick with the grid above. This revision takes both of the brief's own fallbacks, from "Keeping it down". The original text stays above, as this file's rule is.

- **Cells of 0.75 m, not 0.5 m.** The grid is 50 × 50, over the same walkways' area. With 0.5 m cells (74 × 74), the spread took 2.14 ms a tick on average, and up to 3.64 ms.
- **The spread over two ticks.** With 0.75 m cells, a spread in one tick took 0.9 to 1.0 ms on average, but up to 1.5 to 2.3 ms in a run. Now each update's spread is done in two halves, a band of the grid's rows on each tick. The two halves come to the same answer as one spread, to the last digit.
- **The update's six ticks,** in place of "the spread on one, each camper's clearing on its own, and the leads on another":
  - ticks 1 and 2: the spread, half on each, and on the second, where the hiding spots are;
  - ticks 3 to 6: each camper's clearing, one to a tick;
  - tick 6, after its clearing: the update's end. What they saw is wiped, the rest is made to sum to 1, and the leads are checked.
- **A noise heard between the halves** finishes the spread first, then goes onto the new grid. So its share isn't spread on the next tick, and nothing's lost or made.
- **Not done: the spread only over the box round the chance.** That box reaches the grid's edges a few seconds after a noise, at a cell an update, so it would only save those first seconds. The rays are as the brief has them, only for cells that hold some chance. They're also only for cells within a camper's reach and cone, with 2° to spare (`CONE_SLACK`).

**What it changes elsewhere:**
- **The front** moves a cell an update: 7.5 m/s along the grid's sides, and faster across its corners. That's still at least 5 m/s every way.
- **A lead's disc** (`LEAD_DISC`, 1 m) is one or two cells: those whose middles are within 0.5 m of the noise. Near the corner of four cells, where no middle is that near, the cell the noise came from takes it.
- **The walls** are coarser, but nothing's cut off: every open cell can still be reached from the camp's middle (1,926 of 1,926, a scratch check on 10 Dec 2026).
- **The budget is unchanged.** Measured so far, with one laugh's lead and all four campers clearing, at 30, 60 and 144 fps: 0.36 to 0.45 ms a tick on average, and the most in one tick 1.0 to 1.6 ms. The most is a noise heard right after the spread's first half, which the test makes on purpose. The cost with three leads open is measured in step 7 of the order of work.

**The tests:**
- `tests/test_occupancy_map.gd`: a spread in parts comes to the same answer as one spread, and till its last part the map is as it was (20 checks).
- `tests/test_camp_leads.gd`: a noise heard between the halves (37 checks). With the spread not finished first, it fails: the noise's share on its disc falls from 0.80 to 0.24 on the next tick.

(Drafted by Claude Code on 10 Dec 2026 from the camp map's measurements, at my word: "Yes, draft it". Kept by me the same day: "Keep it".)

---

### Revised 10 Dec 2026: when a lead's done, and the man sent

Step 5 of the order of work, one man to each lead, found one of the brief's rules can't work as written, and a few others needed reading more closely. This revision says how they're built. The original text stays above, as this file's rule is.

**When a lead's done,** in place of the three ways under "A lead is done when any of these happens":
- **its man has looked about at it,** as before;
- **a lead nobody's on** is done once every cell its noise put chance on has been seen since it was last heard, or once `LEAD_KEEP` (12 s) has passed since then. That's a lead no free man heard, or one whose man was taken off it, by a fright or a call to look somewhere else.
- **`DONE` is dropped.** A lead's chance spreads off its spot on its own. Measured, it falls to a quarter of what it had with nobody looking within 0.1 to 0.2 s on the camp's 0.75 m cells (0.4 s on the brief's 0.5 m). So every lead would be done before its man got there.
- I chose this on 10 Dec 2026, from Claude Code's three options: "His look, or spot seen".

**The man sent:**
- **How near he comes:** to `STOP_SHORT` (1.3 m) of the noise, as the men always have, and like them he stops within 0.2 m of that. So S6's "within 1.3 m" is measured as within 1.5 m.
- **A noise from hiding** is one whose disc (`LEAD_DISC`) reaches into a hiding spot: the bush or the keeper's box, as far as its shape reaches and 0.25 m more. He comes up to 1.0 m of the spot's middle (`PEEK_STOP`), so he stops within 1.2 m of it, inside `PEEK` (1.25 m).
- **How long his walk can take:** up to 15 s (`CHECK_WALK`), as long as the keeper's box gives the one who comes to it. The men had 8 s, which at their pace is 9.7 m. That was enough while everyone who heard a noise walked over, but the one man sent can have the long way round a tent.
- **Only a sharp noise moves him (S4, S5),** as a man already wondering has only ever turned to a sharp one: his laugh, his footfalls, the box's rustle.
  - A noise that isn't sharp near a lead, such as the fire doused, moves the lead, and its man keeps on to where he was going.
  - If nobody free heard a new lead's noise and it isn't sharp, nobody's sent. The lead waits, as one nobody's on.
  - A noise near a lead whose man didn't hear it moves the lead too. He keeps on, and nobody else is sent.

**The keeper's box:** its rustle keeps its own rule, as above: the nearest who heard it and isn't busy comes right up and bends over it. That can be the girl, as it could before. Whoever comes counts as the lead's man, so nobody else is sent. "The girl is never sent" is about who the map sends.

**The tests:** `tests/test_camp_leads.gd` has 70 checks now, with step 5's scenarios: one laugh all three men hear, two laughs, footfalls, the bush, the box, the keeper lured off the fire, and seen while checking. Two of them measure something the brief didn't spell out:
- **The keeper's lure checks the keeper.** He's the one sent, he sets off, and the pot's tipped while he's on his lead, more than 2 m from it, without his seeing it.
  - Pushing the pot, the raccoon can't sneak (`player.gd`), and the push is a noise of its own, 2 m round. A free man who hears it is sent to it, as to any noise.
  - In the 60 fps run that was the camper, whose roasting spot is beside the pot. He saw the raccoon just after it tipped. The test prints who sees him then, and doesn't check it.
  - So "the fire's unwatched while he's gone" holds for the keeper. Anyone else near the fire can still hear the pushing and come to look.
- **The 2 ms check is timed by the clock,** as the brief says, and now and then the computer's other work lands in a tick.
  - Three runs each had a tick timed at 3.0, 3.3 or 4.3 ms, in parts of an update that average under 0.45 ms.
  - So a tick timed over 2 ms is done again on that tick, five times on the same state without changing anything, and the quickest counted at three times that.
  - The game times the same work at 1.5 to 1.8 times its redone time as a rule, and at most 2.6 times but for one tick, 3.9 times (455 ticks timed both ways). So a tick is taken as interrupted only if its work, done again, is within a third of the budget. A tick whose work is really over 2 ms still fails.

**An earlier test, measured differently:** `tests/test_box_scare.gd` failed one check at 30, 60 and 144 fps: "once it's calm again, a man comes back for it and carries it to a tent in both hands".
- With one man sent to each noise, the men are elsewhere when the box is taken away, and now the camper comes back for it. Before, the low-poly man did.
- The camper has no `lift`, so he bends for the box and straightens up into `carry` as he sets off. Traced, the box rose from 0.74 m to its height in his first 0.38 s, then rode at 1.27 to 1.29 m. The check measured it from his first step.
- So the box's height in his hands is now measured from 0.5 s into his walk (`UP_AFTER`). Its limits are as they were: 0.85 to 1.4 m up, and less than 0.15 m to the side.
- I chose this on 10 Dec 2026, from Claude Code's two options: "Measure from when up". The other was to have him stand up before he walks.

**Still to measure, in step 7:** the cost with three leads open, and with alarmed campers clearing. Alarmed, they see 14 m, so there are far more cells to test than at their routine.

(Drafted by Claude Code on 10 Dec 2026 from step 5's build and its measurements. The rule for when a lead's done and how the box's test measures the carry are my choices, as above. Kept by me the same day: "Keep it".)

---

### Revised 11 Dec 2026: the one look after a lost chase

Step 6 of the order of work, one look each after a lost chase, needed one new number and a closer reading of a few rules. This revision says how they're built. The original text stays above, as this file's rule is.

**Which chases:** only a chase that loses him (`camp_person.gd` `_chase()`: nobody's seen him for `LOSE`, 2.5 s).
- A shoo that loses him (`_after_him()`) still scratches its head and goes back, as before. "What doesn't change" keeps the shoo, and with it the cake's chase and anger past the chase's range.

**Where the chance goes:** all of it onto where he was last seen, on the tick the chase loses him (`camp_leads.gd` `lost()`). The map's update starts again from there.
- **Tried and dropped:** taking it from the first tick they couldn't see him, 2.5 s sooner. The chasers are alarmed then and see 14 m. In the test they'd cleared all of it before they gave up, so nobody had anywhere to look.

**His look** (`after_look()`, `_after_look()`):
- **Where:** the map's likeliest cell within `AFTER_NEAR` (4 m) of where he scratched his head. It must hold some chance, not have been seen in this update, and be more than `CLAIM` (2.5 m) from the other men's looks. A tie goes to the lower cell number.
- **When it's chosen:** as each man finishes his head-scratch. Men who finish on the same tick choose in the camp's order.
- **His walk:** to `STOP_SHORT` (1.3 m) of it, as to a noise, and like the men at a noise he stops within 0.2 m of that. It can take up to `AFTER_WALK`, a new number: 8 s, as long as the men had to walk to a noise before step 5.
- **His look:** he looks about there facing it for `AFTER_LOOK` (2 s), then carries on back.
- **No new state:** it's all part of going back (RETURN), and their cones still come back 5 s after they start back.

**The map** stays awake till every man who was chasing has looked, or gone straight back. The F3 view shows each look as a ring with a line from its man.

| Name | Value | What it is |
|---|---|---|
| `AFTER_WALK` | 8 s | how long a man's walk to his one look after a lost chase can take |

**The test** (`tests/test_camp_leads.gd`, now 98 checks) loses him twice:
- **Round a tent:** he was last seen just behind it. The two men with the shortest walks to there are put on the tent's near side, 1.2 m out from it and 2 m apart, on the tick the chase gives up, as if they'd run there after him. Each scratches his head for 3 s, then takes one look within 4 m for 2 s, and their two looks are more than 2.5 m apart.
- **In the open:** the two men are 3 m either side of where he was last seen, so they see all round it. By the end of their head-scratch the map has nowhere left for him, and both go straight back with no look. That's the brief's "a man with no place that near goes straight back, as now".
- **Why they're put there:** at first the test had them run from wherever they were. The keeper got within 1.1 m of where he was last seen before the chase gave up. He and the camper then saw all round it, the map was empty within half a second, and neither looked. So that run tested the straight-back rule, not the look.

**For play:**
- **The look is rarer than the brief's table suggests.** In a real chase the men run at 3 m/s for the 2.5 s it takes them to give up, so they're usually where they last saw him by then. From there they can often see all round it, and they go straight back, as before. The look shows mainly when they give up short of that spot, round a tent say.
- **It's round the tent, not behind it.** From the tent's near side, behind it is more than 4 m away. So the looks go to where the chance came round the tent's ends, past the edges of their cones.
- **Not built, mine to decide:** two ways to show the look more often. The map could start from when they lose sight of him, which needs more than the try above. Or `AFTER_NEAR` could be larger.

(Drafted by Claude Code on 11 Dec 2026 from step 6's build and its measurements. Kept by me on 12 Dec 2026: "Keep it".)

---

### Revised 12 Dec 2026: the cost, and the same decisions at every frame rate

Step 7 of the order of work measured the cost with three leads open and with alarmed campers clearing, held the runs at 30, 60 and 144 fps to the same decisions, and put the campers' eyes on their clip while the map's awake. Two of the brief's rules couldn't be met as written, and one needed reading more closely. This revision says how they're built and measured. The original text stays above, as this file's rule is.

**Their eyes, while the map's awake** (as "How it's built" has it):
- **What they read:** the head as their clip has it on that physics tick, read off the clip's own keys (`camp_person.gd` `_head_turn()`, `_clip_head()`), not off the drawn skeleton. Asleep, as before.
- **How far into the clip:** from where `_play()` started it, on by each tick's length times its `speed_scale` (`_clip_t`). Their AnimationPlayer still poses the skeleton on the process tick and stays its one writer. The eyes only read.
- **Two edges:**
  - while a new clip blends in (0.25 s), the eyes follow the new clip, not the blend;
  - a clip `_play()` didn't start, such as a fall or getting up, is read as drawn, as before.
- **Checked:** the test poses a copy of each camper's rig, out of everyone's sight, with its own AnimationPlayer at the same point of the same clip, on every tick the map's awake. Their eyes agree with it within 0.05°. Over 4,311 to 4,350 ticks a run, the most apart was 0.00002°. The head turns up to 3.6° a tick in `look_about`, so a head a frame behind would be caught.
- **Its cost:** 3.4 to 4.6 µs a camper a tick.

**The budget with three leads open,** "at most 0.2 ms per camper per frame, 0.8 ms in all":
- **How it's read:** as an average over the ticks the three leads are open. Each camper's clearing comes on one tick in six, and their eyes on every tick. The most in any one tick is held by "no physics tick over 2 ms", as before. Read as the most in a tick, the 0.8 ms would leave the 2 ms nothing to do.
- **Measured** with three laughs more than `CLAIM` apart, a man on each, and all four campers clearing, over 402 ticks at each rate:
  - each camper's part: 0.019 to 0.028 ms a tick;
  - in all: 0.22 to 0.27 ms a tick;
  - the most in one tick: 0.64 to 0.88 ms.

**Alarmed campers clearing:**
- **Why it's dearer:** alarmed, a camper sees 14 m (`ALERT_SIGHT`). Their cone can hold some 290 cells with chance in them, and each cell they can't see takes both its rays.
- **Measured first,** with the map woken just after a fright by a laugh out of their sight: an alarmed camper's clearing took 1.2 ms on average, and up to 2.6 ms in one tick.
- **Made quicker, with the same answers:**
  - `camp_leads.gd` `in_view()` looks only through the box round their cone's slice. Before, it went through every cell within their reach: some 920 open cells at 14 m, which took 0.9 to 1.5 ms.
  - `sees_cells()` asks all of a clearing's rays on one ray query (`vision_cone.gd` `sees_points()`: the same test as `sees_point()`, for many points).
  - The cone's own sight is unchanged: `can_see()` still asks `sees_point()`.
  - Side by side in a scratch check, the old way and the new found the same cells, and saw the same ones. The agreement check (M4) still holds.
- **Measured after:**
  - in that scenario alone, 0.45 ms on average and at most 0.95 ms;
  - in the whole test, 98 clearings by alarmed campers at each rate, 0.52 to 0.58 ms on average;
  - but the most in one tick was 2.1 to 2.6 ms, and in an earlier run 3.5 ms. Done again on the same tick, it still took up to 2.5 ms. So it's the work, not the computer's other work landing in the tick. The dearest were the girl fleeing and a man on guard facing a tent, with much of their cone behind something.
- **The rule, my choice:** no physics tick of the map's over 2 ms, as before, but up to 4 ms on a tick where an alarmed camper clears (`ALARMED_TICK_BUDGET`). The averages are as above.
- I chose this on 12 Dec 2026, from Claude Code's three options: "4 ms while alarmed". The others were:
  - to cap the rays a tick, so an alarmed clearing runs on into the next ticks and the update waits for it;
  - to keep 2 ms and report the miss.

**Not counted in the 2 ms:** reading the walls, once, on the camp's first physics tick, before there's anything to track: 11 to 12 ms.

**The whole run,** step 7's test at 30, 60 and 144 fps:
- the map awake 4,841 to 4,877 ticks, at 0.22 to 0.25 ms a tick on average;
- the most in a tick no alarmed camper cleared on: 0.83 to 0.88 ms.

**The same decisions at every frame rate** (as "The evidence split" has it):
- **What's logged:** each man sent, and how many physics ticks after the noise that sent him, or after the chase lost him (`camp_leads.gd` `sent_log`). Not the tick itself: at 30 fps a key reaches the game a tick or two later now and then. A frame there runs two physics ticks, and a key pressed through `Input.parse_input_event()` arrives as a frame starts.
- **What's compared, my choice:**
  - who's sent, in order, and how many ticks after what sent him;
  - where, only for the looks after a lost chase: the one place the map chooses. A noise's spot is the test's own input, chosen from where everyone is at the time.
- **Why:** from the keeper's lure on, the 30 fps run is out of step with the others. Its men are sent 22 ticks sooner, then 46 ticks later. So the test chooses two of its 15 noises' spots elsewhere: one a cell over, one 7 m off. The same men are sent, as many ticks after. Where the 22 ticks come from isn't tracked down.
- I chose this on 12 Dec 2026, from Claude Code's two options: "Who and when". The other was who, when and where, as the brief has it, which fails at 30 fps until the 22 ticks are tracked down.
- **Measured:** all 15 decisions the same at 30, 60 and 144 fps.
  - Every man sent to a noise was sent on the tick it was heard (S1).
  - Each look after a lost chase came 181 ticks after the chase lost him: the 3 s head-scratch, and a tick (S7).
  - The 60 and 144 fps runs agree on everything, the ticks and spots included.

**The tests:** `tests/test_camp_leads.gd` has 106 checks now. Step 7's are:
- three leads open, and their budget;
- alarmed campers clearing;
- their eyes on the clip;
- the cost;
- the same decisions (`DECISIONS`, the 15 as logged).

(Drafted by Claude Code on 12 Dec 2026 from step 7's build and its measurements. The 4 ms where an alarmed camper clears, and comparing who and when, are my choices, as above. Kept by me the same day: "Keep it".)

---

### Revised 12 Dec 2026: exercise 3's check and its wrong answers

This is the part of the exercise plan that was still mine to write, before teach/ is built. The original text stays above, as this file's rule is.

**Exercise 3: the spread and the look** (objective 3)
- **The learner writes:** the wiping, the scaling back up to 1, and the spread, all in `occupancy_map.gd`, as Claude Code proposed. The starter gives which cells each guard can see.
- **The check asserts:**
  - "a cell a guard can see goes to zero, and the rest still adds up to 1", with the off-the-map share counted in, as M1 has it. That's Claude Code's line, to which I said "we can go ahead with this".
  - the chance never gets through a box, not even diagonally between two that touch. That's so the check catches the second wrong answer below. I chose this on 12 Dec 2026, from Claude Code's four options: "Wiping and spread".
- **Typical wrong answers:** Claude Code's three, which I kept: "yes i agree i would like to consider them".
  1. **Not scaling back up:** forgetting to scale the chance back up to 1 after wiping, so it shrinks away and every cell looks the same. The check catches it, and its message says what the chance adds up to instead.
  2. **Leaking:** letting the chance spread through boxes, or squeeze diagonally between two that touch. The check catches it, and its message names the cell behind the box that the chance reached.
  3. **Wiping behind a box:** wiping cells behind a box, which the guard can't really see. Exercise 3's check doesn't catch it, since the starter gives which cells each guard sees. It stays a prediction, for the tryout.
- The two messages are Claude Code's, from my answers.

**Predicted learner challenges:** I take these three as my predictions, alongside "too long a search", in Claude Code's words.
- Two were among its drafts: 2, not normalising, and 3, leaking. Wiping behind a box is new.
- Its other drafts, 4 to 7, stay its own.

(Drafted by Claude Code on 12 Dec 2026 from my answers in chat that day. The check's first line and the three wrong answers are its words, which I chose and kept, as above. Kept by me the same day: "Keep it".)

---

### Revised 12 Dec 2026: the camp's test without the camping pack

The final run, on a clean copy of the repo, has no camping pack. Its licence keeps it on disk only (CLAUDE.md, "Ownership"), so a copy cloned from GitHub has none. There the camp's test (`tests/test_camp_leads.gd`) found two things in itself. This revision says how it handles them. The original text stays above, as this file's rule is.

**The same decisions, without the pack:**
- **Logged with the pack:** `DECISIONS`, the 15 decisions every run is held to, came from runs with the pack's props in the camp.
- **Without it,** the campers stand and walk elsewhere when each noise comes. So each rate logs 14 decisions, not 15, with other men at some of them.
  - At 60 and 144 fps the 14 are the same, the looks' spots too.
  - At 30 fps two send another man, the 4th and the 14th. The two looks after a lost chase go to other spots, with the same men, as many ticks after.
- **My choice:** "Skip it, say why". Without the pack the test skips that one check and prints why, as `test_camp_food.gd` and `test_solid_props.gd` skip theirs. It has 105 checks then, and 106 with the pack. Each run still prints its own decisions.
- The other was to change those scenarios so the same men are sent with or without the pack, and to log a second `DECISIONS` for the camp without it.

**The agreement check (M4), corrected:**
- **What it did:** on each camper's clearing tick, it took every hiding-spot cell marked seen so far in that update as that camper's. At 60 and 144 fps without the pack, it blamed a camper too far off for a cell of a hiding spot that a camper within `PEEK` had seen on an earlier tick of the same update.
- **Now** each hiding-spot cell is checked once, on the tick it's first marked, against the camper clearing on that tick.
- **The map was right:** it clears the bush and the box only from `PEEK` or nearer, as M4 has it.

**Measured** on 12 Dec 2026: without the pack, the test passes 105 of 105 at 30, 60 and 144 fps. With it, all 15 decisions are `DECISIONS`' at all three rates.

(Drafted by Claude Code on 12 Dec 2026 from the final run's logs. Skipping the check without the pack is my choice, as above. Kept by me the same day: "Keep it".)

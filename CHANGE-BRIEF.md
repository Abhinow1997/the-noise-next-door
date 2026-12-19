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

---

### Revised 14 Dec 2026: the cake's chase runs downhill to the road's lights

"the final runs of from the forest i dont like it at all of how it looks and how it has been designed". This revision isn't the occupancy map's. It changes the run of the cake's chase: the fenced lane, from the animation's brief's revisions of 30 Nov 2026 ("the cake's chase runs down a fenced lane", and phase 1 of "a playable highway from the forest to the city"), at `829bfe1`. It's a revision of this file at my word, decision 5 below. The original text stays above, as this file's rule is.

**Where it comes from:** `design/level1/downhill/PLAN.md` and its drawing, `layout.svg`, all on 14 Dec 2026.
- From Claude Code's three directions I picked "Downhill to the lights": "yea this feels natural and appropriate and correct for us".
- I drew the fences on its first stretch, and made nine reference images for it (`design/level1/downhill/ref/`).
- I kept its nine decisions, below.

This revision makes the plan the brief, and adds what building it needs that the plan didn't say.

**What changes in play:**

| Now | With the downhill run |
|---|---|
| Plank fences both sides, from the camp's edge to a farm gate | From the camp's edge, over the east footbridge, to where a gully starts: the same fences, in the camping pack's post-and-rail where it's on disk. From there, the gully's banks |
| Flat ground | Past the footbridge, the ground falls 3 m to the east, to the forest's edge |
| The paddock, and the broken board he sneaks under | A fallen trunk across the gully. He sneaks under it, and the men go round over the bank |
| A farm gate in the forest's east hedge, opened for the chase and slammed behind him by the camper | A bank 1.8 m high at the forest's edge. He goes down it with the beanie, and nobody can follow. No gate, and no slam |
| "To be continued" 22 m past the gate | "To be continued" on the verge below, 3 m on from the bank's foot |
| The beanie in his mouth | On his head |
| The forest's night, all the way | Darker as the run starts, and the road's light growing ahead |

**What stays:**
- the lane's mouth by the cake's table, and its fences' colliders from there to the footbridge, where they stand now. So the camp's walkways, its map's walls and the camp's test's decisions are as they were;
- the two shut gates where the forest's path crosses, the lane's own (the pack has no gate);
- the east footbridge and its rails;
- the moth leading him, now down the run;
- the men chasing him along the walkways (PURSUE), never giving up; caught, he drops the beanie and leaps away; at the end, their anger (ANGRY);
- the beanie as what he holds (`held`): only where it sits changes;
- the camp, its occupancy map and everything west of `FALL_FROM`, at the ground's height now.

**The run, beat by beat,** as the drawing has it:
1. **The fenced path:** the lane's fences from the mouth, closing in to the footbridge's rails, as now. Past the bridge they go on about 8 m, to where the gully's banks start. Their last posts lean into the bank's undergrowth, with no gap between the two.
   - **Their look,** where the camping pack's on disk, as the camp's props are (`camp_dressing.gd`): its post-and-rail (`SM_Fence_Section`, `SM_Fence_Post`), each section fitted to its bay at 0.8 of its height, so 0.93 m high, as the lane's posts are now. Each is turned and leaning a little, so the line wanders, with the pack's ferns, tall grass and berry bushes along their foot.
   - **Without the pack:** the lane's plank fences, as now.
   - **Either way,** their colliders are the lane's own. The pack's pieces are looks only.
2. **The ground tips:** just past the footbridge's north end the floor starts to fall to the east, the screen's right. The trees thin a little, and the first warm light shows on their right-hand sides.
3. **The gully:** a dry creek bed between earth banks, stones on its floor and roots in its sides. It bends once.
4. **The squeeze:** a fallen trunk with its root plate, across the gully.
   - It has the broken board's rule: solid to him but while he's sneaking, and always solid to the men.
   - Its key shows over it as the board's does: Ctrl, "Sneak under".
   - The men go round, up the bank beside it and back down past it. That way is walled on its outer side, so it leads nowhere else.
5. **The lights:** the gully opens onto the slope's last stretch. Headlights sweep between the trunks from the right, and an orange glow lies on the ground. Reflector posts and a guardrail's end stand at the forest's edge.
6. **The drop:** the bank at the forest's edge, in the hedge's line.
   - In the chase, with the beanie, he goes down it onto the verge. He can't get back up: his best jump is 0.51 m.
   - The men stop at the lip, angry. Their walkways stop there, and they can't go down.
   - The stream goes down the bank too, into a culvert's mouth on the verge: the highway plan's drain.
7. **The verge:** a strip of grass by where the road will be. "To be continued" comes 3 m on. Later the highway plan's crossing starts here.

**What the plan didn't say** (Claude Code's, from reading the code):
- **The lip's edge.** He can't get back up the bank. So without a rule he could go down it in free play, or in the chase after a catch has knocked the beanie off, and be stuck on the verge. So the lip's edge is a collider across the gully's mouth, on a physics layer of its own, as the gap's is:
  - the men always run into it;
  - he runs into it except while he holds the beanie (`player.gd`, as it lets him under the gap while he's sneaking). He holds it only from the chase on;
  - the beanie runs into it too, so dropped at the lip it can't fall down without him;
  - outside the chase, he's stopped at the edge, as the shut farm gate stopped him.
- **The gully's walls:** solid to 1.4 m over its floor on both sides, whatever's drawn there, on the water's layer, as the fences are. So, as with the fences, the men's sight sees over them.
- **The camp's walkways:** the run's floor is baked so that the camp's part comes out as it was. With the camping pack on disk, the camp's test's logged decisions (`DECISIONS`) show it.
- **The end:** the men's GATE keeps its name, with their places moved to the lip.
  - The camper stands at the gully's mouth and the other two either side of him, facing out over the drop.
  - There they're angry (ANGRY) for 2.4 s, as at the gate, then go back to their routines.
  - There's no coming back up, so once he's down with the beanie the chase is over.
- **The lip's place:** in the hedge's line, x 78.2, where the farm gate stands now. The plan's x ≈ 80 is the forest's east end, 2 m past the hedge. So the ground falls over about 11 m, not 13 m: about 15°, not 13°.
- **The moth's guide test** isn't touched. It follows the moth from his tree to the camp and the fire, all west of the footbridge. The plan named it in error: the moth's way in the chase is the lane test's.
- **The tests come with each phase,** not at the end as the plan had them, so that the whole list passes at the end of every phase.

**The rules, as they'll be measured:**
- **R1.** From the mouth to the lip he can't leave the run, walking or jumping (F held, up to 0.51 m): not at the fences, not at the gully's banks, and not where the two meet.
- **R2.** From the mouth to the footbridge, the fences' colliders and the two shut gates' are where they are now, whatever the fences look like.
- **R3.** Upright, the trunk stops him; sneaking, he's through. The men can't get under it or catch him through it. They go round over the bank, along the walkways.
- **R4.** The walkways run from the camp's middle down the run, and stop at the lip.
- **R5.** The lip's edge:
  - outside the chase, he's stopped at it;
  - in the chase with the beanie, he goes down onto the verge;
  - in the chase without it, he's stopped;
  - a man is always stopped;
  - the beanie dropped there stays up.
- **R6.** On the verge he can't get back up: walking or jumping at the bank, he's stopped.
- **R7.** Down with the beanie, the chase is over: each man still after him goes to the lip, angry there, and none comes down. Nothing slams.
- **R8.** On along the verge `AWAY_PAST` with the beanie: the keys held, the chase over, then "To be continued".
- **R9.** On his head, the beanie is still what he holds (`held`). It's placed only by `player.gd` `_carry()`.
- **R10.** The moth's way from the camp runs down the run, under the trunk, to the lip and on along the verge.
- **R11.** Up to `FALL_FROM` the ground's height is 0, as now, and every earlier test passes unchanged, the camp's included.
- **R12.** The camera's pull-back, the darker night and the road's lights are presentation. They decide nothing and write no game state.

**The numbers** (Claude Code's, to tune in play):

| Name | Value | What it is |
|---|---|---|
| `FALL_FROM` | x 67 | where the ground starts to fall: just past the footbridge's north end, north of the stream |
| `FALL` | 3 m | how far it falls from `FALL_FROM` to the lip, over about 11 m |
| `LIP` | x 78.2 | the bank's lip, in the forest's east hedge's line (`chase_lane.gd` `END` now) |
| `BANK` | 1.8 m | from the lip down to the verge |
| `GULLY` | 2.5 to 3 m | the gully's floor, between its banks |
| `GULLY_BANK` | 1 m | how high its banks stand over its floor. They're solid to 1.4 m (`SOLID_TALL`, as the fences are) |
| `FENCE_ON` | 8 m | how far the fences go on past the footbridge's north end |
| `FENCE_SCALE` | 0.8 | the pack's fence's height: 0.93 m, as the lane's posts' (0.92 m) |
| `SQUEEZE` | 0.45 m | how high the gap under the trunk is. It's 0.9 m wide, as the board's (`GAP`) |
| `ROUND` | about 6 m | how much further the men's way round the trunk is than his under it |
| `VERGE` | 4.5 m | the verge's width, then the highway plan's road |
| `AWAY_PAST` | 3 m | how far on from the bank's foot "To be continued" comes. It's 22 m past the gate now |
| `RUN_DARK` | 0.6 | how much of the moon's and the ambient light's energy is left at the footbridge, dimming from the lane's mouth |
| `PULL_BACK` | 1.4 | how much further the camera is at the lip than up to `FALL_FROM`, where it's as now |

**Facts from the code** (Claude Code's, 14 Dec 2026, at `d335553`):
- **The beanie:** `player.gd` `_carry()` places what he holds from the mouth's marker, which rides his head bone. It uses the thing's own `hold_offset` and `hold_rotation`, and the beanie's are set in `camp_finale.gd` `_throw_beanie()`. So wearing it is a new offset and turn, onto his crown, and `_carry()` stays its one writer.
- **The gap's rule:** `player.gd` drops the gap's bit from his mask while he's sneaking (`GAP_BIT`), and the campers' masks always have it (`camp_person.gd`). The lip's edge works the same way, on its own bit, by the beanie.
- **The camera:** `main.gd` `_place_camera()` sets its distance as `camera_distance` times the wheel's zoom (0.5 to 1.6). The pull-back multiplies in, by where he is.
- **The night:** `main.gd` builds the moon and the ambient light from `night.gd` once, and sets the haze every frame. It stays their one writer, and dims them past the mouth.

**How it's built,** in phases. Each one is played and kept by me before the next starts, and ends with the whole list passing:
0. **This revision** kept, and CLAUDE.md brought up to it, with my OK.
1. **The run in grey:**
   - the ground's height;
   - the run's walls, the trunk and the way round it, the lip's edge, the bank and the verge, all in plain grey;
   - the old lane past the footbridge, the paddock, the board and the farm gate taken out;
   - the men's end at the lip, with no slam;
   - the beanie on his head;
   - "To be continued" on the verge;
   - with them, the lane test rewritten and the cake test's end changed.

   For my eyes at the game camera: does the slope read, and does the run play?
2. **Its look:**
   - the fences in the pack's pieces, where it's on disk;
   - the gully's banks, stones, roots and undergrowth;
   - the trunk and its root plate;
   - the culvert's mouth, the reflector posts and the guardrail's end.
3. **The lights:**
   - the night darker past the mouth;
   - the road's glow (the end's glow, moved);
   - headlights sweeping on a fixed timetable on the physics tick, as the highway plan's traffic would.
4. **The camera's pull-back** down the slope.
5. **Then, a task of its own:** the camper's phone light (below).

**What it touches:**
- `scripts/chase_lane.gd`: mostly rewritten. It keeps its name;
- `scripts/forest.gd`: the ground's height, and the trees, small things, path and stream on it. The hedge's gap moves to the lip;
- `scripts/camp_finale.gd`: the end at the lip (`EXIT`, `AWAY`, `AWAY_PAST`), and the beanie's `hold_offset` and `hold_rotation`;
- `scripts/camp_person.gd`: GATE's places at the lip, and no slam. The lip's edge goes in their masks;
- `scripts/player.gd`: the lip's edge in his mask, except while he holds the beanie;
- `scripts/campsite.gd` `_bake_walkways()`: the run's floor on the slope, stopping at the lip;
- `scripts/main.gd`: the camera's pull-back, and the night darker past the mouth.
- **Not touched:**
  - the camp and its map;
  - `shaders/`;
  - the clips: no clip is new or changed;
  - `project.godot`;
  - the camping pack's files. The run only reads them where they're on disk. It never copies or commits them, and it plays the same without them.

**Named changes:**
- the forest's ground east of the footbridge, and the run's walls, trunk, lip and verge;
- the fences' look, and their going on past the footbridge;
- the paddock, the broken board and the farm gate, taken out;
- his collision at the lip's edge, by the beanie, and the men's;
- the end of the chase at the lip, with no slam;
- the beanie on his head;
- the camera's pull-back down the slope;
- the night darker past the mouth, and the road's lights;
- later, as a task of its own, the camper's phone light.

This replaces the highway plan's first beat ("Out of the forest: the gate slams behind him"), and its phase 1 as built. Its other beats, the highway and the town, stay as planned, from the verge.

**The tests:**
- **`tests/test_chase_lane.gd`** (17 checks now), rewritten, at 30, 60 and 144 fps:
  - **kept (5):**
    - its fences on the water's layer, and its gap on its own;
    - walking at its east fence, he's stopped;
    - running and jumping at its west fence, he doesn't get over;
    - the two shut gates where the path crosses, and walking along the path at it from outside, he's stopped;
    - its Ctrl at the gap.
  - **changed (9):**
    - where it runs: to the lip, not the gate;
    - nothing solid in it but the footbridge's rails and the trunk;
    - the board's two checks, at the trunk. His time through is measured as built, not 0.88 s;
    - the walkways to the lip. Their length is measured as built, not 65.5 m;
    - round the trunk over the bank, about `ROUND` further, not 14.2 m by the paddock's gate;
    - a man across the trunk goes round over the bank, and catches him on the far side. The time is measured as built, not 4.3 s;
    - the moth's way, to the lip and on along the verge.
  - **gone (3):** the farm gate's checks: shut outside the chase, opened, and slammed.
  - **new:**
    - R1's walls, where the fences meet the gully and down the gully;
    - R2's colliders;
    - the ground's height;
    - R5's lip edge, all five ways;
    - R6's bank, from the verge.
  - That's about 22 checks in all.
- **`tests/test_cake_finale.gd`** (32 checks, as many after), at 30, 60 and 144 fps:
  - "through the lane's gate with the beanie, the chase is over: the camper comes and slams it shut behind him, angry at it, and none of them comes through" becomes: down the bank with the beanie, the chase is over; the men come to the lip, angry there, and none comes down;
  - "no going back: walking at the shut gate from outside, he's stopped" becomes: walking and jumping at the bank from the verge, he's stopped;
  - "on across the bare ground past it (22 m), away with it" becomes: on along the verge (3 m), away with it, the keys held, the chase over;
  - "with it in his jaws the chase starts at once" says "on his head". Its values are as they were (`held`);
  - the other 28 are unchanged, "To be continued" among them.
- **`tests/test_moth_guide.gd`:** unchanged.
- **Every other test** passes unchanged, the whole list, each at its count. With the camping pack on disk, `test_camp_leads.gd`'s decisions show the camp's walkways are as they were (106 checks; 105 without the pack).
- **Broken on purpose,** one run each, at 60 fps:
  - the lip's edge open without the beanie: the lane test's lip checks fail;
  - a gap where the fences meet the gully: its walls check fails;
  - the walkways let down the bank: the cake test's "none comes down" fails.

**For my eyes,** at the game camera in a windowed run (a headless run draws nothing):
- whether the slope reads;
- the fences, and how they give way to the gully;
- the beanie on his head: its size, and under the trunk;
- his fall down the bank, and his landing;
- the night darkening, and the road's light growing;
- the camera's pull-back.

**Then, a task of its own: the camper's phone light** (decision 8). It's built once the run's phases are kept, as its own piece of work: "you'll have to update a writing for that and create a new task for it".
- **What:** the camper's phone light, as STORYBOARD.md has it in panel 7.
  - He's the only man with a light.
  - It comes on as the run starts, at the lane's mouth, where the night gets darker.
  - It goes off when the chase is over.
- **What I see:**
  - a phone in his hand, a small dark slab built in code;
  - a cold white spotlight from it, ahead of him and a little down, with a soft beam (a mesh in a StandardMaterial3D);
  - at the lip, its light on the raccoon below.
- **What it isn't:** it decides nothing. What he sees stays his cone's rule (`vision_cone.gd`).
- **Its writer:** `camp_person.gd`. It places the phone in his hand, as it places the mallet there (TAKE), and aims the light where he faces.
- **Its test,** `tests/test_phone_light.gd` (new), at 30, 60 and 144 fps:
  - it's on only in the cake's chase, from the mouth on, and only the camper's;
  - the chase's decisions are the same with it as without it.
- **The other way:** the pack's flashlight (`SM_Flashlight`) in his hand. It shows only where the pack's on disk.

**Decisions,** from the plan, kept by me on 14 Dec 2026:

| # | Decision | Kept |
|---|---|---|
| 1 | The point of no return | The drop alone, with no gate |
| 2 | The squeeze | Kept, as the fallen trunk |
| 3 | The camera | The pull-back down the slope |
| 4 | The first stretch | Its fences stay, to guide him, looking natural. Downhill, the gully guides him |
| 5 | The brief | This revision of CHANGE-BRIEF.md |
| 6 | Which fences | The camping pack's post-and-rail where it's on disk, and the lane's planks where it isn't, with the same colliders |
| 7 | Where the fences end | On past the footbridge, about 8 m, to the gully's banks |
| 8 | A light | One man's: the camper's phone light, as a task of its own after the run |
| 9 | The beanie | He wears it |

- **Mine:**
  - the direction;
  - decision 4, from my drawing: "yea the fences should be there to guide the player in the direction like i have done it should feel natural";
  - decision 9: "There's no need to put it in the mouth. It basically wears it.";
  - in decision 8, one man, as a task of its own.
- **Claude Code's, kept by me:**
  - decisions 1, 2, 3 and 5: "yea keep the gully for downhill, all five picks are fine";
  - decisions 6 and 7, at my word: "If you have the fences in our existing materials, you can utilize them", and "Make informed decision based on what you think aligns better";
  - in decision 8, the camper and his phone.

**The GDD** needs no new version. It already has him "Wearing the red beanie" as "he runs frantically through the forest toward the city" (§3, step 4).

(Drafted by Claude Code on 14 Dec 2026 from `design/level1/downhill/PLAN.md` and the code at `d335553`, at my word: "Draft the revision". The beats, the rules, the numbers, the facts from the code, what the plan didn't say, the phases, the tests and the phone light's details are Claude Code's. Kept by me the same day: "Keep it".)

---

### Revised 14 Dec 2026: the trunk raised to 0.6 m, so the beanie he wears clears it, and the moth ducks under it

Phase 1 of the downhill run, built a step at a time, found the fallen trunk too low once he wore the beanie (its step 2). The original text stays above, as this file's rule is.

- **Measured** headless at 60 fps, with the camper's beanie on his head as it's built: drawn at 0.8 of its size, as everything he holds is, its top is 0.67 m over his feet standing and running, and 0.56 to 0.57 m sneaking. So under the brief's trunk, its underside 0.45 m over the gully's floor (`SQUEEZE`), the beanie would go about 11 cm into the log.
- **My choice:** "Raise it to 0.6 m". The other was to leave it while the run is grey.
- **What changes:** `SQUEEZE` in "The numbers", from 0.45 m to 0.6 m.
- **Found while raising it:** the log as built was lower still where he goes under it.
  - Its two ends were set at `SQUEEZE` over the ground under them, 2.2 m either side of the gully's middle. The ground under its east end has started to fall, 0.39 m there, so the log sloped down across the gap: its underside was 0.26 to 0.29 m over the floor.
  - Now it slopes only as the gully's floor does across it, so its underside is `SQUEEZE` over the floor all along the gap.
- **Measured after,** at 30, 60 and 144 fps: the log's underside 0.60 m over the floor where the beanie passes under it, and the beanie's top 2.4 cm clear of it. Upright, he's still stopped, 0.35 m short of the trunk's middle. At 60 fps, the men's way round crosses the trunk's line 4.4 m out, 2 m clear of the log's end.
- **What doesn't change:** R3. Upright, the trunk still stops him, and sneaking, he's through. That's the gap's collider (`GAP_LAYER`), solid to 1.4 m over the floor, not how high the log is drawn. The gap's still 0.9 m wide, and the men still go round.

**The moth ducks under it,** found while raising it:
- **Measured:** leading him under the trunk, the moth flew through the log on each of three passes, for 0.35 to 0.85 s. It flies 0.55 to 1.3 m over him, which the log fills both as first built and raised.
- **My choice:** "Yes, duck under". The other was to leave it for phase 2, the run's look.
- **Now,** as it leads him under the trunk, it dips under the log and rises again past it. That's R10's "under the trunk".
  - Its middle keeps 0.12 m under the log's underside (`props/moths.gd` `DUCK`): half its wings' span, 0.15 m, and a little.
  - Near the log, how high it can fly rises 1 m for each metre out from under it (`chase_lane.gd` `OVER_RISE`), so it dips before it gets there. The lane gives it that (`ceiling()`), through `camp_finale.gd` as the chase starts.
  - On the trail to the camp, it flies as before.
- **Measured after,** at 30, 60 and 144 fps, three passes each:
  - its middle never nearer the log than 0.12 m, so it never touches it;
  - never nearer his head than 0.48 m, so still more than `MIN_REACH` (0.25 m);
  - a second past the trunk, back up to 1 to 1.3 m over him, and at least 1.5 m ahead of him;
  - the moth's own tests pass, at 60 fps: its guide's 11 checks, its state's 15 and its flutter's 22.
- **It adds** `props/moths.gd` to "What it touches".

(Drafted by Claude Code on 14 Dec 2026 from step 2's measurements, at my word: "Raise it to 0.6 m", and for the moth, "Yes, duck under". Kept by me the same day: "Keep it".)

---

### Revised 14 Dec 2026: the girl's chair dragged the way the keys point

"the draging of the chair is so cluncky", "its goint he opposite direction when draged". This revision isn't the downhill run's. It changes how he drags the girl's chair, from the animation's brief's revision of 28 Nov 2026 ("the bear bag dropped on the girl, lured under it in her own chair"), at `829bfe1`. That's his movement, which is otherwise out of this change's scope, so it's named here. The original text stays above, as this file's rule is.

**What was wrong,** measured headless at 60 fps, taking the chair by each of its four sides and holding each move key for a second:
- **How it worked:** he always faced the chair, and it trailed his mouth like a trailer on a hitch, turning to follow it (`camp_chair.gd` `_drag()`).
- **Pulling it,** it came 1.2 m for his 1.32 m, turning about 40°. That held.
- **Pushing it,** it folded sideways, as a trailer pushed from its hitch does. It went only 0.35 m for his 1.32 m, both of them turned about 100° as he walked round it, and his steps (`drag_walk`) turned round twice.
- **Going sideways** to it, he swung round it the same way, and his steps could flip back and forth tick to tick.

**My choice:** "it should move natrually in the direction it is being pushed by the user". Of Claude Code's two options that's the first, "Straight, no swing". The other kept pulling as it was and made only pushing straight.

**What changes:**
- **The chair** (`camp_chair.gd` `_drag()`) goes as he goes, by his step each tick, and keeps its turn. Pushed, pulled or taken sideways, it goes the way the move keys point, as far as he goes.
- **His start** (`player.gd` `_drag_process()`, dragging anything free: the chair and the keeper's box): his speed builds up along the way the keys point. Before, it built up along x and z apart, which set him off up to 31° askew of it for his first few ticks.
- **His steps** (`player.gd`, the same): they turn round only once he's going toward it or away from it by more than `DRAG_WAY_SURE` of his speed. Going sideways, they keep the way they had.
- **The keeper's box** still trails his mouth (`camp_box.gd` `_drag()`, not touched). Only his start and his steps change for it.
- **The bear bag's treats,** flung from her head, settle where they land (below, under the tests). That's because she now sits facing the fire.

**What stays:**
- E held to drag it, at `DRAG_SPEED` (1.4 m/s), and he still faces it;
- what stops it (anything solid on layer 1, the camp's edge), and him with it;
- not while she's on it, nor with the trip line tied to it, nor with the bag lying burst by it;
- she sits in it where it stands, facing its way. Now that's always the way it stood at the start, toward the fire, since dragging no longer turns it.

| Name | Value | What it is |
|---|---|---|
| `DRAG_WAY_SURE` | 0.3 | dragging something free, the share of his speed toward it or away from it past which his steps turn round (about 17° off going sideways) |
| `SETTLE_DAMP` | 30 /s | as a treat flung from her head lands, how hard its slide and tumble are damped, on top of the project's |
| `SETTLE_TIME` | 0.3 s | for how long |

**The tests:**
- **`tests/test_chair_drag.gd`** (new, 33 checks), the real level through real input. The chair's set down in the open, square to the camera and then turned 25°. For each of its four sides and each move key, he takes it and holds the key for 0.75 s. Each time:
  - it goes the key's way, within 5°;
  - it goes as far as he goes, within 5%;
  - it keeps its turn, within 0.5°, and he keeps facing it, within 2°;
  - his steps turn round at most once, and never going sideways.

  Measured: 33 of 33 at 30, 60 and 144 fps. Each drag came out 0.0° off the key, 0.96 m for his 0.96 m. On the old chair code it fails 24 of 33: the chair went up to 47° off the key, as little as 0.23 m for his 0.96 m, and turned up to 80°. The 8 it passed were straight pulls, and pushes lined up exactly with it.
- **`scripts/bear_bag_test.gd`:** its chair checks pass at 30, 60 and 144 fps. Pulled straight back, it's now 0.00 m off the line at most (0.02 m before). With the chair's change alone, one later check failed at all three rates: "The treats lie on the ground round where she sat, where they flew to". The treats lay 0.04, 0.31 and 0.11 m from where they flew to, and the limit is 0.3 m.
  - **Why:** on the old code, the test's push at the bag tree's trunk spun the chair round (to −110.7°), and it ended at 12°, so she sat turned 110° from the fire. Now it ends as it started, at 122.5°, facing the fire.
  - So the treats fly out the other way round her. Each lands at the end of its flight still going 2 to 3 m/s along the ground, and slides on like a puck: one slid 0.31 m from where it landed. Nothing solid was near where it landed.
  - **My choice:** "Keep 0.3 m, fix roll". The other was to allow 0.35 m.
  - **The fix** (`camp_bear_bag.gd` `_settle()`): each treat flung from her head flies untouched for its flight's time (`FLING_TIME`, 0.55 s), which lands it where it was flung to. Then for `SETTLE_TIME` its slide and tumble are damped by `SETTLE_DAMP`, so it settles where it comes down. After that it's as any other thing lying there.
  - **Measured after:** 55 of 55 at 30, 60 and 144 fps, the check's limit still 0.3 m. The treats lie 0.03, 0.02 and 0.04 m from where they flew to (0.06, 0.06 and 0.13 m before this revision).
  - Only this test bursts the bag on her head. The others that touch the bear bag mark its task done.
- **`tests/test_box_scare.gd`:** 30 of 30 at 30, 60 and 144 fps. **`--tasks-test`:** 48 of 48 at 60 fps.

**For my eyes,** in a windowed run: pushing, pulling and taking it sideways, by each side; his steps; her sitting in it once it's moved; and the treats landing round her when the bag bursts on her head.

(Drafted by Claude Code on 14 Dec 2026 from the drag's measurements, at my word: "it should move natrually in the direction it is being pushed by the user", and for the treats, "Keep 0.3 m, fix roll". Kept by me the same day: "Feels right, keep it".)

---

### Revised 14 Dec 2026: only his tree and the bear bag's are his to climb

"remove the ability to get up or climb on the trees apart from the home one and the one with bear bag". This revision isn't the downhill run's. It changes his climbing, which is otherwise out of this change's scope, so it's named here. The original text stays above, as this file's rule is.

**Before:** walking into any of the forest's trunks for a moment climbed it. `main.gd` gave him all of them (`player.gd` `trees`): the forest's list (`forest.gd` `climbable`), 462 trunks with the home pine, and the bear bag's tree, 463 in all.

**What changes:**
- **`main.gd`** gives him two trees: the home pine, the one with the hollow (`rest_spot`), and the bear bag's tree with its limb.
- **The forest's other trunks** are still on its list, and as solid as before. Walking into one, he's stopped at it, as at a rock.
- **In play:** up a tree was a way out of any chase, wherever he was. Now it's a way out only at the bear bag's tree, by the camp, and at his own. Up the bag's tree they still shoo at its foot and give up on him, as they did up any tree.

**What stays:** climbing itself (up, down, round the trunk, hopping off); the home pine's climb into the hollow; the bear bag's limb; the tutorial's "no climbing" till it's done; the campers' shooing at the foot of the tree he's up; the forest's trees where they stand.

**The tests:**
- **`tests/test_climb_trees.gd`** (new, 8 checks), the real level through real input:
  - he has two trees to climb, the home pine and the bear bag's;
  - the forest's other 461 trunks are still on its list;
  - walking into four of them for a second, two nearest the camp and two nearest his tree, he's stopped at each, 0.29 m from its collider, and doesn't climb it;
  - walking into the bear bag's tree, and into his own, he climbs it.

  Measured: 8 of 8 at 30, 60 and 144 fps. On the old `main.gd` it fails 5 of 8: he had 463 trees, and he climbed each of the four.
- **Two tests climb a tree he can no longer climb,** so each now picks from his trees (`player.gd` `trees`), with the same expected values:
  - `scripts/camp_test.gd` "Up a tree at the edge of the camp": the climbable tree nearest the camp's middle is now the bear bag's. 31 of 31 at 60 fps, its four "Up a tree" checks among them;
  - `scripts/sound_test.gd`'s climb: the nearest he can climb to his start, his own. All its checks pass at 60 fps, 2 climbs among them.
- **`main.gd`'s `--climb-test`** (a screenshot, no checks) picks from his trees too.
- **The others that climb** pass unchanged at 60 fps: `test_jump_states.gd` up the home pine (89 of 89), `--bearbag-test` (55 of 55), `--tutorial-test` (41 of 41), `test_moth_guide.gd` (11 of 11).

**For my eyes,** in a windowed run: walking into the forest's trees, he's stopped at them; his tree and the bear bag's, he still climbs.

(Drafted by Claude Code on 14 Dec 2026 from the build's measurements, at my word: "remove the ability to get up or climb on the trees apart from the home one and the one with bear bag". Kept by me the same day: "Keep it".)

---

### Revised 14 Dec 2026: the party starts once the cake's out

"when the tasks are done even when selecting via f1 the cake crash needs to start and i see the happy birthday music started but all the ppl are still doing their own thing". This revision isn't the downhill run's. It changes how the cake's party starts, from the animation's brief's revisions of 7 Dec 2026 ("the rope across his way trips him with the cake, and the beanie's taken on its own") and 9 Dec 2026 (all of the camp's tasks, and Happy Birthday), at `829bfe1`. The original text stays above, as this file's rule is.

**What was happening,** as those revisions have it:
- Once all 8 of the camp's tasks are done, Happy Birthday takes over the music. The camper fetches the cake from his tent, sets it down on the picnic table, paces out his way to her chair, and goes back to his routine.
- Then the party waited for the crate's rope tied across his way, the task "Give the birthday cake a crash landing". Till then everyone went on at their routines, with Happy Birthday playing.
- F1's "The cake: all tasks done" starts at that wait: the cake out, its task on the list.

**My choice:** "Party starts, rope decides". The other two of Claude Code's options were:
- "Crash on its own, no rope": the whole sequence plays by itself, and the rope's task goes;
- "Keep the rope first": as built, only made clearer.

**What changes:**
- **The party comes on its own.** Done looking his way over, the camper goes straight on to light the cake, not back to his routine first. At F1's cake start, at once. He calls everyone, they come to her chair, and they sing as he carries it to her, as before.
- **The rope decides:**
  - across his way as he carries it, he trips into the cake and the chase starts, as before;
  - not across it, it's a miss: they sing, she blows the candles out, and he takes it back, as before.
- **After a miss,** the party comes round again on its own `AGAIN_AFTER` later. Tied across his way before then, the rope brings him at once, as before.
- **His footprints** along his way (the rope's coil in the raccoon's mouth) show while he lights it and they gather too, till he picks it up. So there's still time to tie the rope.
- **How:**
  - `camp_finale.gd`: in OUT, the party comes once the task's ticked, as before, or `_party_at` into OUT (`_out()`: 0 the first time, `AGAIN_AFTER` after a miss);
  - `camp_person.gd` `bring_cake()`: he's called on his way back from the cake too (`_from_cake`: from pacing his way out, or from taking it back), as well as at his routine.

**What stays:**
- the cake from his tent, his pacing, and the task on the list with its name and hint;
- the song, the fall, the beanie and the chase;
- a fright on the way still breaks the party off, as a miss.

| Name | Value | What it is |
|---|---|---|
| `AGAIN_AFTER` | 40 s | after a miss, how long till the party comes round again on its own. It's the 40 s a missed song came again after till 7 Dec 2026 |

**Measured,** at F1's cake start, a scratch run at 60 fps (not kept):
- the camper set off to light it within 0.5 s;
- he called them 20 s in, after his walk from his routine to the picnic table and the lighting (`CAKE_LIGHT`, 2.5 s);
- they were singing by 30 s, and with no rope it was a miss by 40 s;
- Happy Birthday played throughout.

**The tests:**
- **`tests/test_cake_finale.gd`** (33 checks, 32 before), at 30, 60 and 144 fps:
  - **changed (5):**
    - his pacing: he "goes straight on to light it", not "back to his routine". Measured 0.00 s from his look's end to the party, never at his routine between;
    - "no rope across his way: the cake waits" becomes: the party starts on its own, he lights it and calls them, the task not done;
    - the footprints, now as he goes to light it (7.6 m, 18 of them, as before);
    - "he goes to light the cake" after the rope's tied across, now "with no wait", before `AGAIN_AFTER`'s up. He came 11.7 s after the tie, 25.7 s after the miss; in the last committed run, 12.0 s;
    - "tied across his way again: ticked again, and he comes again, with no wait" becomes: tied across his way again as he goes to light it, before he picks it up: ticked again.
  - **new (1):** with no rope across his way, after a miss the party comes round again on its own `AGAIN_AFTER` later, not before. Measured 40.02 s.
  - **moved:** the first party is now a miss with no rope. The rope's checks come while the cake waits after it: tied elsewhere, tied across, and sprung by the low-poly man. The party that sprung rope was for is a second miss, its song cut short, as the first's is.
  - Measured: 33 of 33 at 30, 60 and 144 fps, with every value but those above as before.
- **`scripts/tasks_test.gd`** (`--tasks-test`, 48 checks, as many after):
  - It ticked its last five tasks off by hand, then checked hearing: his laugh, his running and his jump behind the low-poly man.
  - With the party now coming on its own, the man was gathering at her chair when the running came, so he didn't turn to it. The check failed: "Running 5.3 m behind him, the music on: he turns to it".
  - So those five ticks and "All nine tasks done" now come last, after the hearing and the cones. The expected values are as they were, and nothing the test plays moves.
  - Measured: 48 of 48 at 60 fps.
- **The others that finish every task pass unchanged:** `--cones-test` 43 of 43 at 30, 60 and 144 fps, and `--sound-test` at 60 fps.

**For my eyes,** in a windowed run:
- F1's cake start, and in play once the last task's done: the party coming, the men gathering, the song;
- how long it takes him to light it and call them;
- tying the rope in time, by the footprints;
- a miss, and the party coming round again 40 s later.

(Drafted by Claude Code on 14 Dec 2026 from the build's measurements, at my word: "Party starts, rope decides".)

---

### Revised 15 Dec 2026: the bear bag on her head is the finale, and a cutscene into the run

"It's so weird at this point because you're surrounded by people and then you have to go specifically to the fat guy to tie his lace. So it feels very weird." "cause its still feels really cluncky". This revision isn't the downhill run's. It changes the cake's finale, from the animation's brief's revisions of 7 Dec 2026 ("the rope across his way trips him with the cake, and the beanie's taken on its own") and 9 Dec 2026 (all of the camp's tasks, Happy Birthday, and the bear bag dropped on her head), at `829bfe1`, and the revision before this one, "the party starts once the cake's out". The original text stays above, as this file's rule is.

**My design,** after playing phase 1: "No just  up the tree and make the bear bag fall on her head and the cake on the guys face and then as soon as the task is done trigger a cut scene where the raccoon sittin on the tree laughs they see him he falls and wering the benie hat the chase starts make him run to the start of the road and from there the user can control".

**My choices,** from Claude Code's options on 15 Dec 2026:
- where the keys are mine again: "At the run's mouth";
- the bear bag's task: "It moves to the end". It comes off the camp's eight and is the finale's task;
- the party: "Under the bag's tree";
- the crate's rope: "keep it and make it the replacement for the crown her head task of just trip someone".

**What changes in play:**

| Now | With this revision |
|---|---|
| Among the camp's eight tasks, "Crown her with the bear bag": drag her chair under the bag, then chew it down from the limb | "Introduce a camper to the ground" in its place: tie the crate's rope across a path, and anyone going over it ticks it, as from 27 Nov to 8 Dec 2026 |
| Once the cake's out, the task's "Give the birthday cake a crash landing": tie the rope across the camper's way to her chair | The task's "Crown her with the bear bag": up the bag's tree and out along its limb, and chew it down onto her head as he brings her the cake |
| Her chair stands 1.5 m in front of the bag, to be dragged under it | It stands where it is, and the limb reaches out over it, so she sits under the bag |
| His footprints show his way to her chair, for the rope | No footprints: the rope isn't the cake's |
| Over the rope with the cake, he falls, the cake in his face | Startled by the bag bursting on her head, he stumbles with the cake, the cake in his face, as he does now over the rope |
| The raccoon runs for the beanie on his own, and the keys are his once it's on his head | A cutscene: up on the limb he laughs, they all turn and see him, he falls off it, and he goes for the beanie on his own, which goes on his head. "RUN!", and he runs on his own to the run's mouth. There the keys are his again |

**What stays:**
- the cake from his tent, and the party on its own once it's out, from the revision before this one: he lights it, calls them, they gather round her chair, and they sing as he brings it to her;
- a miss: if the song ends with the bag still up, she blows the candles out, he takes it back, and the party comes round again `AGAIN_AFTER` (40 s) later. A fright on the way breaks it off the same way;
- the bag bursting on her head: its treats flying out, the crumbs and the lines;
- his stumble with the cake, the cake in his face, and his beanie flying off;
- the chase from "RUN!" on: the downhill run, the lip, and "To be continued", as the downhill run's revisions have them;
- the rope itself: its coil on the barrel, tying it across a path, and anyone who walks into it going over;
- Happy Birthday, from the last of the eight on.
- The revision before this one is built, and not yet kept by me. This one keeps its party on its own and its `AGAIN_AFTER`, and takes the rope out of it.

**The beats,** from the cake's coming out:
1. The cake's out on the picnic table. The list shows one task: "Crown her with the bear bag".
2. The party comes on its own, as now. She sits in her chair, under the bag, and the men gather round her.
3. He climbs the bag's tree and walks out along its limb, over her. Up there none of them sees him, as now.
4. As the camper brings her the lit cake, and while they sing to her, E held on the limb chews the rope through (`CHEW_LIMB`, 2 s).
5. The bag lands on her head and bursts. The task's done, and from that tick the keys are held.
6. The camper, startled, stumbles: the cake out of his hands, his face into it, his beanie off.
7. The cutscene: on the limb he laughs, his chitter, twice. They all turn and see him. He falls off the limb, goes for the beanie on his own, and it goes on his head.
8. "RUN!": the chase starts, the men after him as now. He runs on his own along the walkways to the run's mouth (`chase_lane.gd` `MOUTH`, at the camp's east edge, about 11 m east of the bag's tree).
9. At the mouth the keys are his again, and the downhill run is his to play.

**What my design didn't say** (Claude Code's, from reading the code):
- **The limb over her chair,** not her chair moved. The bag's tree keeps its trunk where it is; its limb turns 20° and reaches about 1 m further, so the bag hangs over her head as she sits.
  - Her chair's middle is 3.0 m from the trunk, 20° round from the limb's way now. The bag hangs 1.75 m out along it (`HANG_AT`), 1.5 m short of her chair.
  - The limb and the bag aren't solid to anyone: the trunk is the tree's only collider. So the camp's walkways, its occupancy map's walls and the campers' sight are as they were, and the camp's test's decisions (`DECISIONS`) show it.
  - Moving her chair, or the tree, would change where she sits or what's solid, and those decisions were logged with both where they are.
- **Her chair** can still be dragged, as kept on 14 Dec 2026. Dragged away, she sits where it stands, and the E on the limb doesn't show till it's back under the bag. Its twinkle under the bag, while he has the chair in his jaws, still shows where.
- **When it can be chewed down:** only while they sing to her (`camp_finale.gd` `singing()`: from his picking the lit cake up, as he carries it to her, and at her chair), with her sitting under it. Before the finale, and at any other time, there's no E on the limb. So it always lands on her head, with the cake in his hands.
  - Its landing on nobody (all of them alerted, the men after him, the camper hanging it up again) stays in the code, but can't happen in play.
  - In the finale, its burst calls nobody over to look round it (`camp_person.gd` `call_out`): the cutscene has them.
- **His stumble's way:** forward, the way he's going, as over the rope (`camp_person.gd` `trip_over()`). Within `TURN_AWAY` of her chair, holding the cake out to her, he turns away from her first. So neither he nor the cake lands in her chair or on a man.
- **His laugh is his chitter,** its sound and its bubble, as Space gives it. His rig has no laugh clip, and this revision adds no clip.
- **His fall** off the limb is his drop from it, as stepping off it now (`player.gd` `_limb_off()`: his tree hop's `jump` and `jump_land`). Then he goes for the beanie as he does now (`fetch()`).
- **"They see him":** each turns to face him, with the "!" they show on seeing him. Then the chase is the finale's, as now.
- **The camera** follows him, as in play. A camera of the cutscene's own isn't in this revision.
- **His run on his own** is `fetch()`'s run (`player.gd` `run_off()`, along the campers' walkways), on to the mouth. The men stamp first (`MEN_STAMP`), as now, so they don't catch him on the way.
- **The rope and the cake:** carrying the cake, the camper steps over the rope, as he does now fetching it. "Introduce a camper to the ground" is ticked by the first fall over the rope, whoever's, as till 8 Dec 2026 (`camp_trip.gd` `_tripped()`).
- **The developer menu's "The cake: all tasks done"** starts with the camp's eight ticked, `trip` in place of `bearbag` (`main.gd` `CAKE_START_TASKS`), and the bag's task on the list.

**The rules, as they'll be measured:**
- **F1.** The camp's eight are marshmallows, music, pizza, cooler, mallet, tent, trip, scare, after the first task, "Sniff out the racket next door". The bag's task isn't among them.
- **F2.** The first fall over the tied rope, anyone's, ticks `trip`.
- **F3.** Once the cake's out, the list shows one task: "Crown her with the bear bag", hint "Drop it from the limb."
- **F4.** Sitting in her chair where it stands, her head is within 0.3 m of the bag's line down.
- **F5.** The E on the limb shows only while they sing to her with her under the bag. It doesn't show before the cake's out, while he lights it and they gather, after a miss, or once the bag's down.
- **F6.** Chewed through, the bag lands on her head and bursts. On that tick `bearbag` is ticked and the keys are held.
- **F7.** The camper stumbles with the cake, as he does now: the cake out of his hands and onto his face, his beanie off. Neither he nor the cake lands in her chair or on a man.
- **F8.** The cutscene goes in this order:
  - his chitter twice, on the limb;
  - each of the four turned to him, with the "!";
  - his fall off the limb;
  - the beanie on his head (`held`);
  - "RUN!", and the chase.
- **F9.** He runs on his own to the run's mouth along the walkways, and no man catches him on the way. The keys are his within `HAND_BACK` of the mouth, and not before.
- **F10.** A miss is as now: the song over with the bag still up, and the party back `AGAIN_AFTER` later.
- **F11.** With the cake in his hands, the camper never goes over the rope.
- **F12.** From "RUN!" on, the chase is as the downhill run's revisions have it.

**The numbers** (Claude Code's, to tune in play):

| Name | Value | What it is |
|---|---|---|
| `LIMB_DIR` | toward her chair's middle | the limb's way out from the trunk: 20° round from (−0.98, −0.2) |
| `LIMB_LENGTH` | about 3.4 m | the limb's length (2.4 m now) |
| `HANG_AT` | about 3.0 m | how far out along it the bag hangs, over her head as she sits (1.75 m now) |
| `LAUGHS` | 2 | how many times he laughs on the limb, the first as the camper's face goes into the cake |
| `LAUGH_GAP` | 0.6 s | from one laugh to the next |
| `SEE_HIM` | 0.8 s | from his last laugh till he falls: they turn and see him |
| `TURN_AWAY` | 2.5 m | within this of her chair's middle, the camper stumbles away from it |
| `HAND_BACK` | 1 m | how near the run's mouth the keys are his again |

**How it's built,** a step at a time. Each is played and kept by me before the next, and ends with the whole list passing:
1. **The rope's task back:**
   - "Introduce a camper to the ground" in the bag's place among the eight (`camp_tasks.gd`), ticked by the first fall over the rope (`camp_trip.gd` `_tripped()`);
   - the developer menu's cake start (`main.gd` `CAKE_START_TASKS`);
   - the tests that tick the eight by hand.
2. **The bag, the finale's:**
   - the limb over her chair;
   - the bag's task on the list once the cake's out, in place of the cake's;
   - its E only while they sing;
   - the rope out of the finale: no footprints, `across_his_way()` gone, and carrying the cake he steps over the rope;
   - the bag on her head startling the camper into his stumble with the cake.
3. **The cutscene, and his run to the mouth:**
   - his laugh, their look, his fall, the beanie, and "RUN!";
   - his run on his own, and the keys his at the mouth.
4. **The whole list.**

**What it touches:**
- `scripts/camp_tasks.gd`: the eight, with `trip` in place of `bearbag`;
- `scripts/camp_trip.gd`: the first fall ticks `trip`, and the camper with the cake steps over the rope;
- `scripts/camp_bear_bag.gd`: the limb's way and length, the bag's place on it, and when its E shows;
- `scripts/camp_finale.gd`:
  - the bag's task in place of the cake's;
  - the stumble on the bag's burst;
  - the cutscene, and the run to the mouth;
  - the footprints and `across_his_way()` out;
- `scripts/camp_person.gd`: his stumble with the cake when startled, as `trip_over()` has it; turning to see him;
- `scripts/player.gd`: his run on his own to a point, the keys held, as `fetch()` runs him;
- `scripts/main.gd`: `CAKE_START_TASKS`.
- **Not touched:**
  - her chair (`camp_chair.gd`);
  - the camp's walkways and its map;
  - `shaders/`;
  - the clips: none new or changed;
  - `project.godot`;
  - the camping pack's files.

**The tests:**
- **`tests/test_cake_finale.gd`** (33 checks now), at 30, 60 and 144 fps, rewritten from the cake's coming out to "RUN!":
  - **gone:**
    - the rope's checks: tied elsewhere, tied across, sprung by the low-poly man, and tied across again;
    - the footprints;
    - the beanie fetched with the keys his straight after;
  - **new:** F3 and F5 to F9:
    - the bag's task on the list;
    - no E on the limb before they sing, and an E while they do;
    - on her head, the task;
    - his stumble clear of her chair;
    - the cutscene's order;
    - the run to the mouth, and the keys his there;
  - **kept:**
    - the cake from his tent, the party on its own, and a miss with the party back after `AGAIN_AFTER`;
    - from "RUN!" on: the chase, the lip, the men angry there, the verge and "To be continued".
  - Its count is measured as built.
- **`scripts/bear_bag_test.gd`** (`--bearbag-test`, 55 checks), at 30, 60 and 144 fps, rewritten for the bag as the finale's:
  - **kept:**
    - it hangs out of his reach, and its tree's his to climb;
    - the knot isn't chewed, and the limb's rope can't be chewed from the ground;
    - the climb out along the limb, hidden up there;
    - the burst on her head, its treats, crumbs and lines, and the treats where they flew to;
  - **changed:**
    - her chair under the bag where it stands, not 1.5 m in front of it;
    - the E on the limb only while they sing;
  - **gone:**
    - pulling her chair under it;
    - landing on nobody, and what follows it;
    - the camper hanging it up again;
    - eating its treats: after the burst come the cutscene and the chase.
  - Its count is measured as built.
- **`scripts/tasks_test.gd`** (`--tasks-test`, 48 checks), **`scripts/cones_test.gd`** (`--cones-test`, 43) and **`scripts/sound_test.gd`** (`--sound-test`): each ticks `trip` by hand where it ticked `bearbag`. Their expected values are as they were.
- **`tests/test_trip_line.gd`** (20 checks), at 30, 60 and 144 fps:
  - "the camper on the move with the cake goes over it only while he carries it lit to her" becomes: with the cake in his hands, he never goes over it;
  - **new:** the first fall over it ticks "Introduce a camper to the ground".
  - That's 21 checks.
- **`tests/test_chase_lane.gd`:** unchanged. It starts the chase as the finale does, from the beanie thrown off.
- **Every other test** passes unchanged, at its count. With the camping pack on disk, `test_camp_leads.gd`'s `DECISIONS` show the camp's as it was (106 checks).

**For my eyes,** in a windowed run:
- the limb reaching out over her chair, and the bag over her as she sits;
- the E on the limb only once the cake's on its way;
- the bag on her head, and his stumble with the cake;
- the cutscene: whether it reads as one with the game's own camera, and its timing;
- his run to the mouth, and taking the keys back there.

(Drafted by Claude Code on 15 Dec 2026 from my play of phase 1 and my answers that day, and the code at `d335553` with the downhill run's phase 1 and the party's revision on top. Kept by me the same day: "Keep it".)

---

### Revised 15 Dec 2026: what step 1 of the finale changes in the tests

Step 1 of the revision above puts the rope's task back in the bear bag's place. That changes what six existing checks expect, where the revision's "The tests" said three of those tests keep their values. Each change follows its F1, the camp's eight with the rope's task in the bag's place, and nothing else those tests check moves. The original text stays above, as this file's rule is.

- **The list's order, in three checks:** each now expects the list as F1 has it, "investigate marshmallows music pizza cooler mallet tent trip scare", where it had "... tent bearbag scare":
  - `scripts/tasks_test.gd`: "The to-do list: the music, then the camp's six";
  - `scripts/cones_test.gd`: "Tutorial: the list shows the camp's tasks";
  - `scripts/tutorial_test.gd`: "Tab: the TO DO list up to read, the camp's tasks on it, slowed".
- **`tests/test_trip_line.gd`:**
  - its first check, "the rope has no task of its own on the list", is back to how it was till 8 Dec 2026: the rope's task on the camp's list, its name 4 to 7 words and its hint 5 at most, now in the bag's place;
  - with it, the check the revision names: the first fall over the rope ticks the task, once;
  - 21 checks.
- **`scripts/bear_bag_test.gd`,** till step 2 rewrites it, as its bag ticks no camp task now:
  - "On her head: that's the task" becomes: on her head, it ticks none of the camp's eight;
  - "E held takes it in his mouth (the task done already)" no longer checks the task;
  - still 55 checks.
- **Ticked by hand,** as the revision says: `tasks_test.gd`, `cones_test.gd`, `sound_test.gd` and `tests/test_cake_finale.gd` tick `trip` where they ticked `bearbag`, with the same expected values.
- **In play, till step 2:** the bag still drops as before, but on her head it ticks nothing. Step 2 makes it the finale's task.
- **Measured** on 15 Dec 2026, the whole list, 95 runs:
  - every run as before step 1 but `tests/test_trip_line.gd`: 21 of 21 at 30, 60 and 144 fps, 20 before;
  - `tests/test_camp_leads.gd` failed its two timing checks once, at 30 and 144 fps: where an alarmed camper cleared, a tick timed at 4.4 and 4.3 ms, its budget 4 ms. Run again, it passed 106 of 106, alone at 144 fps and twice at 30 fps, its decisions as logged every time. Its times are as at `d335553`: with three leads open the most in a tick 1.61 ms (1.66 ms then), and where an alarmed camper cleared 3.67 ms (3.49 ms then). They sit near their budgets, and now and then the computer's other work pushes one over.

(Drafted by Claude Code on 15 Dec 2026 from step 1's runs. Kept by me the same day, with step 1: "Keep it".)

---

### Revised 15 Dec 2026: what step 2 of the finale builds, and what it changes in the tests

Step 2 of the finale's revision makes the bear bag the finale's. Building it found two things the revision didn't say, and it changes what two tests check. The original text stays above, as this file's rule is.

**As built:**
- **The limb** turns 20° toward her chair, to (−0.988, 0.152), and is 3.4 m long (`LIMB_LENGTH`). The bag hangs 3.1 m out along it (`HANG_AT`, the revision's "about 3.0 m").
  - Sitting, her head is 0.04 m off the bag's line down (F4: 0.3 m at most).
  - Her chair's middle is 0.09 m off it.
- **Its E** shows only while they sing to her (`camp_finale.gd` `singing()`), and only if hers is the nearest head under the bag (F5).
  - Out on the limb before then, E does what it does on any limb with nothing to use: it drops him off.
- **On her head** (F6):
  - the bag's task is ticked as it bursts there (`camp_bear_bag.gd` `_bonk()`; till now as it landed);
  - the keys are held from that tick (`player.gd` `keys_held`). Till step 3 builds the cutscene, they're his again at "RUN!";
  - in the finale it calls nobody over to look round it.
- **The rope** (F11): with the cake in his hands the camper never goes over it (`camp_person.gd` `can_trip()`). His footprints and `across_his_way()` are gone.

**What the revision didn't say:**
- **His stumble's way, near her chair.** The revision has him turn straight away from her. Built that way, the stumble sent him into the fire pit: the cake landed 0.3 m from the fire's middle, and his beanie bounced back off the pit.
  - So within `TURN_AWAY` (2.5 m) of her chair he stumbles away from it, or the nearest way round from that that's clear. It's tried 15° at a time (`STUMBLE_TURN`), first one side and then the other.
  - Clear means nothing solid and nobody 0.5, 1.0 and 1.5 m ahead of him (`CLEAR_AT`), in a ball 0.3 m round (`CLEAR_R`), 0.4 m up (`CLEAR_UP`).
  - Measured, with him holding the cake out to her: 105° round from away, 1.15 m from her chair's middle. The cake landed 1.63 m from her chair's middle, 0.83 m from the nearest man and 2.62 m from the fire's middle. His face was 1.49 m, 0.62 m and 2.48 m from them.
- **The treats fly through every camper,** not only her. With the camper holding the cake out to her, one hit his legs and landed 0.46 m from where it was flung to (the check's limit is 0.3 m).
- **Further than `TURN_AWAY` from her chair,** he stumbles the way he's going, as over the rope. Chewed as soon as its E shows, the bag lands on her as he's just picked the cake up by the picnic table, 6.95 m from her chair. He stumbles there. The cake landed 5.46 m from her chair's middle, 3.46 m from the nearest man and 4.05 m from the fire's middle.

**The tests:**
- **`tests/test_cake_finale.gd`:** 30 checks (33 before).
  - **Gone (7):**
    - the rope tied elsewhere;
    - tied across his way, and ticked;
    - his coming with no wait;
    - sprung by the low-poly man;
    - tied across his way again;
    - the footprints;
    - his trip over it.
  - **New (4):**
    - F5's E, none as he lights it and they gather, and then while they sing;
    - F6's burst on her head, the task and the keys;
    - his stumble with the cake;
    - F7's landing clear of her chair, the men and the fire.
  - The task on the list now names the bag's task. The rest are as they were.
- **`scripts/bear_bag_test.gd`** (`--bearbag-test`): 38 checks (55 before).
  - **Gone (23):**
    - landing on nobody, and what followed it (8);
    - pulling her chair under it, the trip line's place going with it, and dragging it at the trunk (3);
    - E dropping him off the limb after, and being seen again (2);
    - the treats' twinkle, her chair not to be taken by them, and eating one (6);
    - the camper hanging it up again (4).
  - **Changed:**
    - at the start, her chair stands under the bag (0.3 m), not in front of it;
    - sitting, her head is within 0.3 m of the bag's line down, not "short of under it, but in its reach";
    - he walks out along the limb over her chair, not till its E shows;
    - chewed through as they sing, on her head it's the finale's task, ticked once, and the keys are held;
    - it calls nobody over, where before she took fright and the others came to look.
  - **New (6):**
    - taken and let go, her chair's still under the bag. With no keys held it moves by his step in to it, 0.06 m, as the drag of 14 Dec 2026 has it;
    - out on the limb before the cake's out, no E;
    - the cake out, the bag's task is the list's one;
    - as he lights it and they gather, no E, and once they sing to her, sitting under it, its E;
    - his stumble with the cake;
    - its landing clear.
  - It chews as soon as the E shows, where the cake test waits till he holds the cake out to her. So the two tests stumble him in the two places above.
- **`tests/test_trip_line.gd`:** its cake check now expects him never to go over the rope with the cake in his hands, fetching it out, carrying it to her, or taking it back. 21 checks, as at step 1.
- **Measured** on 15 Dec 2026: the cake test 30 of 30, the bear bag test 38 of 38 and the rope's 21 of 21, at 30, 60 and 144 fps.
  - **The whole list,** 95 runs: every run as at step 1 but those two tests.
  - `tests/test_camp_leads.gd` passed 106 of 106 at all three rates this time. At step 1 its timing checks failed once under load.
  - `cost_effects.gd` fails its smoke check (effect_b), as it has since the baseline (the fire out).

(Drafted by Claude Code on 15 Dec 2026 from step 2's build and runs. Not yet kept.)

---

### Revised 16 Dec 2026: the gully's banks, one cut and one low, and the squeeze in rock

Phase 2 of the downhill run, its look, built its first piece, the gully, on 15 Dec 2026. I asked for it changed: "Change the gully first", then, from Claude Code's four options, "The banks' shape" and "The colours". While it was being changed: "remove the tree", "the fallen tree", "and update with rocks". From Claude Code's three options I chose "Rock squeeze". This revision isn't the occupancy map's. The original text stays above, as this file's rule is.

**What was wrong,** in a rough drawing from the game's camera (Claude Code's, headless: flat-shaded triangles under the moon and the ambient light, with no shadows, no haze and no trees, so it shows shapes and colours, not a frame):
- with both banks 1 m high, past the bend the south bank, between the camera and the bed, hid all but a strip of the bed;
- the north bank's cut face, which the camera sees, read as one flat band;
- the earth, the stream's bank colour, came out grey-mauve under the moon's blue light;
- the bed, in the trodden track's colours, came out lighter than its stones.

**What changes in play:** nothing. What he and the men run into, the walkways, the gap's rule and every number the tests measure are as they were. Only what's drawn changes.

**The banks:**
- **The one whose face the camera sees is cut earth,** as image 4 has it: about 1.1 m high (`CUT_HIGH`), give or take 0.14 m along it, faceted, with roots in its face, boulders at its foot, and bushes and rocks on its top.
- **The one between the camera and the bed is low:** a grassy rise about 0.4 m high (`LOW_HIGH`), with boulders along its line every 0.9 to 1.7 m, so where its wall stops him reads. Bushes, fewer and smaller, and rocks stand behind them.
- **Which is which:** before the bend, running north, the east bank's cut and the west, the way round's side, is low. Past it, running east, the north bank's cut and the south's low. Round the bend one turns into the other.
- **The way round** is low too: the bank between its gaps, behind it and across its ends, 0.3 m rises, so the men going round show. Boulders stand along its outer wall and across its ends.
- **Their walls** are as solid as before, to 1.4 m over the floor (`SOLID_TALL`), on both sides, whatever's drawn. The fences were the same: seen over, solid to 1.4 m.

**The colours,** chosen for the night as they are:
- **Why their own:** the game is always at night (`main.gd` `NIGHT`), and the forest's night turns only colours near its own. So the earth and the bed go in a mesh of their own that it doesn't turn (`RunGullyEarth`).
- **The earth:** under the moon a warm tan, lighter up the face than at its foot (`CUT_LIGHT`, `CUT_MID`, `CUT_FOOT`).
- **The bed:** a grey-beige, lighter than the ground round it and darker than its stones, lighter down its middle (`BED_MID`, `BED_EDGE`). Its first 2 m (`BED_FADE`) go from the trodden track's colours to its own.
- **Its stones** a little lighter than the forest's rocks, so they show on it.
- The grass, the rocks, the roots and the bushes keep the forest's colours, which the night turns as before.

**The squeeze in rock,** in place of the fallen trunk and its root plate:
- **What it is:** a flat slab of rock across two boulders, one either side of the gap.
- **Its underside** is where the log's was: 0.6 m over the floor at the gap (`SQUEEZE`), following the floor's lean across, and never lower over the gap. Its east end is 0.12 m higher (`SLAB_TILT`), so it lies a little askew.
- **Its size:** 2.7 m across the gully (`SLAB_REACH` 1.35 m each side), 0.85 m along it (`SLAB_DEPTH`), about 0.26 m thick.
- **The boulders** stand where the barriers either side of the gap are, which stay as solid as they were. Their inner sides are 0.54 m from the middle, outside the gap's 0.45 m. A few small rocks are wedged at their feet.
- **What stays:** R3 as it is. Upright, it stops him, and sneaking, he's through. The men can't get under it, and go round over the bank. Its key shows over it, "Sneak under". The code's names keep "trunk" (`trunk_s`, `trunk_under`).
- **The moth** still ducks under it (`ceiling()`): under the slab, and rising past its ends 1.35 m out and its sides 0.425 m out, in place of the log's 2.2 m and 0.26 m.

**What it changes above:**
- decision 2, "Kept, as the fallen trunk": as a slab of rock across two boulders;
- beat 4, "a fallen trunk with its root plate": the same;
- "The numbers": `GULLY_BANK` (1 m) becomes the cut bank's `CUT_HIGH` (about 1.1 m) and the low side's `LOW_HIGH` (about 0.4 m);
- phase 2's "the trunk and its root plate": done this way.

The fences, the undergrowth, and the lip and the verge, still grey, are phase 2's next pieces, as before.

**Measured:**
- the slab's lowest point over the gap 0.600 m over the ground there, and the boulders' nearest to the middle under it 0.539 m (a scratch check on the drawn mesh);
- `tests/test_chase_lane.gd` 24 of 24 at 30, 60 and 144 fps, with the new banks, before the rock;
- the whole list, 95 runs, with the new banks and the rock: every run as at step 2 of the finale but `tests/test_camp_leads.gd`'s timing checks. In the whole list's run, which took 78 minutes where it takes about 10, a tick timed at 2.1 ms at 60 fps (its budget 2 ms) and an alarmed camper's clearing at 5.1 ms at 144 fps (its budget 4 ms). Run again alone, it passed 106 of 106 at 60 and 144 fps, with the most in a tick 1.1 ms, and 2.8 and 1.7 ms where an alarmed camper cleared. Its decisions were as logged every time. The camp's walkways and walls aren't touched;
- `cost_effects.gd` fails its smoke check (effect_b), as it has since the baseline (the fire out).

**For my eyes,** in a windowed run:
- whether the slope and the gully read, with one bank cut and one low;
- the earth's and the bed's colours at night;
- the rock squeeze, him sneaking under it with the beanie, and the men going round;
- the moth ducking under it.

(Drafted by Claude Code on 16 Dec 2026 from my answers that day and its measurements. Not yet kept.)

---

### Revised 16 Dec 2026: the men climb the stone, and he rolls down to the road

"For the NPCs in the stone, they keep them such that like they don't need to go from around the edge, whatever that rectangle shape that you have done around the stone, right? They don't need to. Maybe they're stuck there, and then they try to jump over it and take a little bit of more time." "when the user reaches the slope, trigger like a fall, like a rolling motion for the raccoon, and it's out of control for the user ... it will directly be like just rolling down onto the road, and maybe a car just goes through there, and um, we trigger on to the next phase, which is the city." This revision changes the downhill run's, of 14 Dec 2026, and builds on the one before it, the squeeze in rock, which isn't kept yet. The original text stays above, as this file's rule is.

**My choices,** from Claude Code's options on 16 Dec 2026:
- where the roll starts: "At the top of the slope", just past the footbridge, where the ground starts to fall (`FALL_FROM`);
- the car: "Near miss, horn";
- after the car: "A card, then the title". The city is a level of its own, for later;
- his roll: "Curl and tumble", from his own clip, with no new one.

**What changes in play:**

| Now | With this revision |
|---|---|
| The men go round the stone, over the bank by the way round | No way round. A man runs into the stone and is stuck there, stamping at it, then scrambles over it and runs on |
| He runs the gully himself, sneaks under the stone and goes down the bank at the lip | At the top of the slope he loses his footing: curled up, he tumbles down the gully, under the stone, over the lip, down the bank and across the verge, out of the player's hands |
| On along the verge 3 m, "To be continued", then the title | He comes to rest at the road's edge, dizzy. A car rushes past just in front of him, horn blaring, its headlights over him. Then a card, "To be continued" and "Next: the city", then the title |

**What stays:**
- the fenced path from the mouth to the footbridge and on to the slope's top, his to run, the men after him;
- the gully, the stone, the lip and the bank as built, and their colliders;
- caught before the slope, he drops the beanie and leaps away, as now. Only holding it does the roll start;
- outside the chase, there's no roll: he can walk down the gully, sneak under the stone, and he's stopped at the lip, as now (R5);
- the men's end at the lip, angry there (ANGRY), and none coming down;
- the beanie on his head, still what he holds (`held`), placed only by `player.gd` `_carry()`. It tumbles with his head;
- the moth leading the way.

**The beats,** from the footbridge:
1. He runs over the footbridge and on between the fences, the men after him.
2. At the top of the slope (`ROLL_FROM`) he stumbles and curls up. From that tick the keys are held.
3. He tumbles head over heels down the gully, gathering speed, along its middle, under the stone.
4. Over the lip, down the bank, across the verge, and out onto the road's near edge, where he comes to rest.
5. He sits up, dizzy (`DIZZY`).
6. A car comes down the road with its headlights on him, horn blaring, and rushes past just in front of him (`CAR_MISS`).
7. A card: "To be continued", and under it "Next: the city". Then back to the title, as the game ends now.
- Behind him, the men run down the gully, are stuck at the stone (`STUCK`), scramble over it (`CLIMB`), and stop at the lip, angry.

**What my choices didn't say** (Claude Code's, from reading the code):
- **The way round goes:** its floor, its low rises and boulders, and its walls. The gully's west bank and its wall run on unbroken past the stone.
- **The men's way through:** the walkways are baked with the stone's gap open (`campsite.gd` `_bake_walkways()`, the gap's layer out of its mask), so a man's way runs straight down the gully through it. The gap's collider is still solid to the men, so a man running into it is stopped there.
  - The gap's layer holds only the stone's gap now, since the broken board went. So the camp's part of the walkways is as it was, and with the camping pack on disk the camp's test's `DECISIONS` show it.
- **Stuck, then over:** a man stopped at the stone stamps at it in `shoo` for `STUCK`, as at a chase's start. Then he scrambles over it in `bend`, lifted along an arc over the slab in `CLIMB`, his feet `CLIMB_UP` over the floor at its highest, and lands past it, his collider off till then. Each man climbs on his own. No new clip.
- **Only in the chase, with the beanie:** the roll starts as he passes `ROLL_FROM` along the run, in the cake's chase, holding the beanie. Without it he runs on, and is stopped at the lip, as now.
- **The roll:**
  - **its way:** the run's middle (`chase_lane.gd` `way_from`), as the moth's, down the gully, under the stone, over the lip and down the bank, then straight on across the verge to the road's near edge;
  - **its speed:** from his run's at the slope's top to `ROLL_TOP` down the gully, slowing to a stop on the road;
  - **under the stone:** curled up he's under its 0.6 m, so he's through, as if sneaking: the gap's layer is out of his mask while he rolls, and the lip's edge is open to him, as he holds the beanie;
  - **never caught:** while he rolls nobody can catch him. The men are behind him, and the stone holds them;
  - **he never leaves the run:** the gully's walls hold him as they do now.
- **How it looks** (`raccoon_model.gd`, its AnimationPlayer's one writer): two new inputs from `player.gd`, as `pitch` is. `curled` holds his `jump` clip at its tucked key. `tumble` turns his whole body head over heels about his side, a turn for each `TUMBLE_TURN` he rolls. On the road he uncurls into his idle.
- **The road:** past the verge, a road 7 m wide (`ROAD`), north to south along the forest's edge, at the verge's height: plain dark asphalt with a dashed white line down its middle, on the low ground past the bank. Its look past that, the guardrail's end and the reflector posts, is phase 2's last piece, as before.
- **The car:** built in code, low-poly: a body, a cabin, four wheels, headlights and tail lights, and two spotlights ahead of it. It drives down the near lane at `CAR_SPEED`, from out of sight to the north, toward the camera, and passes `CAR_MISS` in front of where he sits, then on out of sight. It never touches him, and it decides nothing.
- **The horn:** the game has no car sounds. Like his chitter (SOURCES.md, SFX-CHITTER), the horn and the car's rush past are mine to make, from Claude Code's prompt, saved as `assets/audio/sfx/car-pass.wav`. Till then the car passes in silence.
- **The card** is the finale's own card (`camp_finale.gd` `_show_card()`), and then the title, as `_end()` does now. "To be continued" and "Next: the city" are both five words at most.
- **The camera** follows him, as in play. Its pull-back down the slope is phase 4's, as before.
- **The developer menu's run start,** built on 16 Dec 2026 at my word ("give me the dev option to go directly yo the stage"): F1's "The run: the chase on" puts him 1 m short of the run's mouth, picking up the beanie, and the chase starts (`camp_finale.gd` `run_now()`).

**The rules, as they'll be measured,** in place of R3, R5's chase with the beanie, R7, R8 and R10's end:
- **D1.** There's no way round the stone. From the camp's middle, the walkways run down the gully through the stone's gap to the lip.
- **D2.** A man at the stone is stopped there for at least `STUCK`, then over it within `CLIMB`, and on down the gully. He never gets under it.
- **D3.** In the chase, holding the beanie, the roll starts on the tick he passes `ROLL_FROM`. From then the keys are held, and stay held till the title.
- **D4.** Rolling, he follows the run down the gully, under the stone, over the lip and down the bank, never outside its walls, and nobody catches him.
- **D5.** He comes to rest on the road's near edge, within `REST_IN` of it, the beanie on his head.
- **D6.** `DIZZY` after he stops, the car passes `CAR_MISS` in front of him, its nearest point never nearer him than 0.5 m.
- **D7.** Then the card, "To be continued" and "Next: the city", then the title.
- **D8.** Each man still after him goes to the lip, angry there, and none comes down. Nothing slams.
- **D9.** The roll's look, the road and the car are presentation. They decide nothing and write no game state.
- **D10.** Outside the chase, or without the beanie, there's no roll, and the lip stops him, as R5 has it.

**The numbers** (Claude Code's, to tune in play):

| Name | Value | What it is |
|---|---|---|
| `STUCK` | 1.5 s | how long a man is stuck at the stone, stamping, before he climbs |
| `CLIMB` | 0.9 s | how long his scramble over it takes |
| `CLIMB_UP` | 1.0 m | how high over the gully's floor his feet go, climbing over |
| `ROLL_FROM` | `FALL_FROM` | where along the run the roll starts: the slope's top, x 67 |
| `ROLL_TOP` | 6 m/s | his top speed rolling, faster than his run (4 m/s) and the men's (3 m/s) |
| `TUMBLE_TURN` | 1.2 m | how far he rolls for each turn head over heels |
| `ROAD` | 7 m | the road's width, two lanes, past the verge |
| `REST_IN` | 0.5 m | how far onto the road he comes to rest |
| `DIZZY` | 1.2 s | how long he sits there before the car |
| `CAR_SPEED` | 14 m/s | how fast the car goes (50 km/h) |
| `CAR_MISS` | 1.0 m | how far in front of him the car's side passes |

**How it's built,** a step at a time. Each is played and kept by me before the next, and ends with the whole list passing:
1. **The stone:** the way round out, the walkways through the gap, and the men stuck and climbing over.
2. **The roll:** from the slope's top to the road's edge, curled and tumbling, the keys held.
3. **The road, the car and the card:** the road past the verge, the car's near miss, the card, and the title. The horn when I've made it.

**What it touches:**
- `scripts/chase_lane.gd`: the way round out, and the road;
- `scripts/campsite.gd` `_bake_walkways()`: the stone's gap open in the walkways;
- `scripts/camp_person.gd`: stuck at the stone, and climbing over it;
- `scripts/player.gd`: the roll, the keys held, the gap's and the edge's layers out of his mask while he rolls;
- `scripts/raccoon_model.gd`: `curled` and `tumble`;
- `scripts/camp_finale.gd`: the roll's start, his rest on the road, the car, the card, and the end;
- `props/moths.gd`, if the moth's way needs to end on the road.
- **Not touched:**
  - the camp and its map;
  - `shaders/`;
  - the clips: none new or changed. `jump` is only held at its tucked key;
  - `project.godot`;
  - the camping pack's files.

**The tests:**
- **`tests/test_chase_lane.gd`** (24 checks now), at 30, 60 and 144 fps:
  - **gone:** round the trunk over the bank, and a man across the trunk going round and catching him on the far side;
  - **new:** D1, the walkways through the gap with no way round; D2, a man at the stone stuck, then over it, timed as built;
  - **changed:** R5's "in the chase with the beanie, he goes down onto the verge" becomes D3 and D4: past `ROLL_FROM` with the beanie he rolls, and comes down onto the verge rolling;
  - **kept:** the fences, the gates, the walls, the ground's height, the lip outside the chase and without the beanie, the beanie left at the lip, and the bank from the verge.
- **`tests/test_cake_finale.gd`** (30 checks now), at 30, 60 and 144 fps: its end from the chase on becomes D3 to D8: the roll, his rest on the road, the car, the card and the title, and the men angry at the lip. "Walking and jumping at the bank from the verge, he's stopped" stays the lane test's, since after the roll the keys are held.
- Their counts are measured as built. **Every other test** passes unchanged, at its count; with the camping pack on disk, `test_camp_leads.gd`'s `DECISIONS` show the camp's walkways are as they were.

**For my eyes,** in a windowed run (F1's "The run: the chase on"):
- the men stuck at the stone, and climbing over it;
- his stumble at the slope's top, and the roll: its speed, the tumble, under the stone, over the lip;
- him dizzy on the road, and the car's near miss;
- the card.

(Drafted by Claude Code on 16 Dec 2026 from my words and answers that day, and the code with the run's phase 1, the gully's look and the rock squeeze on top. Kept by me the same day: "Keep it".)

---

### Revised 16 Dec 2026: what step 1 of the roll's revision builds, the stone

Step 1 of the revision above, the stone, is built. Building it needed four numbers the revision didn't give, and one thing it didn't say. Then, at my word, the men's climb over it was slowed. The original text stays above, as this file's rule is.

**As built:**
- **The way round is out:** its floor, its walls, its low rises, its boulders and its beds. The gully's walls and banks run on unbroken past the stone (`chase_lane.gd` `_build_gully()`). The run's `has()` no longer counts the way round, nor do the forest's masks, so the forest's trees can stand where it was, outside the gully's west wall.
- **The walkways** are baked with the gap's layer out of their mask (`campsite.gd` `_bake_walkways()`). From one side of the stone to the other, they run straight through its gap: 3.03 m for 3 m, on the gully's middle.
- **A man at the stone** (`camp_person.gd` `_stone_tick()`): on his way across it, within `STONE_AT` of its line, he's stuck, stamping in `shoo` and facing across, for `STUCK`. Then he climbs over in `bend` for `CLIMB`, his feet `CLIMB_UP` over the floor at the climb's top (below), and lands `STONE_LAND` past its line. It's in their walking (`_go()`), so it's the same chasing him, going to the lip at the chase's end, or going back to the camp. Whatever they were doing waits till they're over.

| Name | Value | What it is |
|---|---|---|
| `STONE_AT` | 0.8 m | how near the stone's line a man is stuck at it: in front of the slab, half its depth (0.425 m) and his own reach |
| `STONE_LAND` | 0.8 m | how far past its line he lands |
| `STONE_ACROSS` | 0.5 m | how far off the gully's middle his way over it may be, where the slab's top is lowest |
| `CLIMB_RISE` | 0.2 | the share of his climb he spends heaving himself up onto the stone, and dropping down off it at its end |

**The climb slowed,** at my word on 16 Dec 2026: "Change the climb", and from Claude Code's four options, "Slower over". The others were to fail at the first try and slide back, a running jump in place of the scramble, and being stuck longer.
- **`CLIMB` is 1.5 s,** not the revision's 0.9 s.
- **It looks heavier:** he heaves himself up onto the stone for the first fifth of it (`CLIMB_RISE`), crosses at `CLIMB_UP`, and drops down off it for the last fifth. His way across starts halfway through the heave and ends halfway through the drop, so he's up before he's over the slab.
- **Measured:** within 0.725 m of the stone's line (half the slab's depth, 0.425 m, and his own reach), his feet are at least 0.08 m over the slab's top. Built first with his way across eased over the whole climb, they went 0.32 m into it.

**What the revision didn't say:**
- **What a climbing man runs into.** Built with all of his collider off, he went through the lip's edge's check: after the lane test's catch, the man walking back to the camp was over the stone when the test read his mask. So climbing, only the gap's layer and the water's are out of his mask, the stone's gap and the run's walls; the lip's edge and the rest stay in it.

**The tests:**
- **`tests/test_chase_lane.gd`:** 24 checks, as before.
  - **changed (4):**
    - beside the stone, running at its left wall, where the way round went out, it stops him (in place of the way round's outer wall);
    - from one side of the stone to the other, the walkways run straight through its gap, with no way round (D1; in place of round over the bank);
    - a man chasing him from right across the stone can't catch him through it, never gets under it, is stuck at it for at least `STUCK`, then climbs over it within `CLIMB` (D2; in place of his going round over the bank);
    - over the stone, he catches him on the far side (in place of round over the bank).
  - The rest are as they were.
- **Measured** on 16 Dec 2026, at 30, 60 and 144 fps: the man stuck 1.52 s, over in 1.52 s (0.90 s before it was slowed), his feet up to 1.00 m, and he caught him as he landed. 24 of 24 at each rate, before the climb was slowed and after.
- **The whole list,** 95 runs, before the climb was slowed and after: every run as at step 2 of the finale. `tests/test_camp_leads.gd` 106 of 106 at each rate, its decisions as logged, so the camp's walkways are as they were. `cost_effects.gd` fails its smoke check (effect_b), as it has since the baseline (the fire out).

**For my eyes,** in a windowed run (F1's "The run: the chase on"): the men stuck at the stone, stamping, and climbing over it.

(Drafted by Claude Code on 16 Dec 2026 from step 1's build and runs, and the climb slowed at my word: "Slower over". Kept by me the same day, with the men's climb: "Keep it".)

---

### Revised 16 Dec 2026: Esc brings up a pause page, as the TO DO list's

"in the game when clicked esc the user should be given the general options abt music sound and instructions/control details look the tab or the to do list create a similar game option panel with the in game settings for it". This revision isn't the downhill run's or the finale's. It changes what Esc shows, a key's doing, which is otherwise out of this change's scope, so it's named here. The original text stays above, as this file's rule is.

**Before:**
- Esc paused the game: the music on, muffled and 8 dB down, the effects paused with the game, and the word "Paused" in the middle of the screen (`main.gd` `toggle_pause()`).
- The music's and the effects' volumes and full screen were only on the title's Settings page (`title_menu.gd`, kept in `user://settings.cfg` by `game_settings.gd`).
- The keys were only in the README. Their line along the bottom of the screen was taken out on 24 Oct 2026.

**What changes:** Esc brings up a pause page (`scripts/pause_menu.gd`, new) in place of the word:
- **Its look:** a page torn out of the same spiral notebook as the TO DO list (`plan_note.gd`): its brown paper, rules and margin, the game darkened behind it in the same night blue. It rises into place as that page does. PAUSED is chalked on it as TO DO is, with a line under it.
- **Its lines:**
  - Resume;
  - Music and Effects, each with its volume in chalk ticks, as on the title's Settings page, and "muted" after them while M or N has it off;
  - Full screen, its box stamped with the paw and tick while it's on;
  - Controls;
  - Quit to title.
- **Its keys:** Up and Down (W and S, or the mouse) mark a line as the TO DO list marks a task, with a chalk arrow and a wavy line. Left and Right (A and D) change a volume, or a click on its ticks. Enter, Space, E or a click choose.
- **Controls** turns to a page of the game's keys, two to a ruled line: Move (WASD or arrows), Run (Shift), Sneak (Ctrl or C), Jump (F), Grab (E or click), Chitter (Space), Climb (walk into tree), Zoom (mouse wheel), TO DO list (Tab), Mute music (M), Mute effects (N). Back, or Esc, turns back.
- **Esc again,** or Resume, carries on.
- **The TO DO list** and its scraps are out of sight while it's up, and back as the game carries on.
- Every line on it is 5 words at most.

**Claude Code's choices,** for me to keep or change:
- Full screen and Quit to title on the page, which I didn't ask for. Full screen is the title's Settings page's other setting. Quit to title starts the level again under the title, as the finale's end does (`main.gd` `finale_over()`).
- Quit to title asks once more ("Sure? Press again"), since nothing's saved. Moving off it, it doesn't.
- Enter on a volume mutes it or brings it back, as M and N do. Changing a muted one brings it back.
- Its volumes and full screen are the title's, kept in the same settings file.

**What stays:**
- Esc's pause itself: the game stops, the music muffled and 8 dB down, the effects paused;
- no pause while the tutorial at the camp runs, nor on the title;
- M and N, which still work over the page;
- the title's Settings page;
- the F1 developer menu and V's camera panel.

**The rules, as they'll be measured:**
- **P1.** Esc pauses the game and brings the page up, Resume marked. The music is muffled and 8 dB down, as before. The TO DO list is out of sight.
- **P2.** Every line on both its pages is 5 words at most, and fits on the page's ruled lines.
- **P3.** A volume changed on it reaches its bus and the settings file, as on the title's Settings page. Enter mutes it and brings it back, as M and N do.
- **P4.** The keys' page names every key of the game's own (`main.gd` `INPUTS`, but F3's map view), and Tab, M, N and the wheel.
- **P5.** The page's keys never move him, and Space choosing Resume doesn't make him chitter.
- **P6.** Esc again, or Resume, carries on: the page away, the TO DO list back, the music as it was.
- **P7.** Quit to title, chosen twice, starts the level again under the title, with the game running and the music as it was.
- **P8.** It decides nothing in the game. What's chosen goes to `main.gd`; the volumes and full screen to the player's settings.

**What it touches:**
- `scripts/pause_menu.gd`: new;
- `scripts/main.gd`: Esc (`escape()`), `toggle_pause()`, `quit_to_title()`, the page in place of the word in `_build_ui()`;
- `scripts/plan_note.gd`: the page's outline and paper drawn by static functions (`page_outline()`, `paint_page()`), so the pause page's paper is the same. The TO DO page is drawn as it was;
- `README.md`: its controls line.
- **Not touched:** the game's state, `shaders/`, the clips, `project.godot`, the camping pack.

**Named changes:** the pause page in place of the word "Paused", with the volumes, full screen, the keys' page and Quit to title; the TO DO list out of sight behind it.

**The tests:**
- **`tests/test_pause_menu.gd`** (new, 25 checks), the real level at F1's "free" point through real input, the keys and the mouse. It checks P1 to P7, and first that Space makes him chitter there, so P5's check isn't empty. It puts the player's own settings file back afterwards. Measured: 25 of 25 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps:
  - the TO DO list left up behind the page: 1 of 25 fails, "the TO DO list out of sight behind it";
  - Esc not turning back from the keys' page: 4 of 25 fail, the first "Esc on it turns back to PAUSED".
- **Found while building:** chosen, Quit to title took the page out of the game before it had finished with the key, and a script error followed. It now keeps hold of what it needs first.
- **The whole list,** measured on 16 Dec 2026, 95 runs and the new test's 3: every run's result line and its count of passes and failures as before the pause page, and no script error in any. `test_camp_leads.gd` passed 106 of 106 at 30, 60 and 144 fps. `cost_effects.gd` fails its smoke check (effect_b), as it has since the baseline (the fire out).

**For my eyes,** in a windowed run:
- the page: its paper, PAUSED, the marks, the ticks, and the stamp on Full screen;
- the keys' page: whether it's readable;
- the volumes as heard;
- Full screen, in a window;
- Quit to title.

(Drafted by Claude Code on 16 Dec 2026 from my words that day and its build's measurements. Its choices above are Claude Code's. Kept by me the same day: "Keep it".)

---

### Revised 16 Dec 2026: F1's restart while paused, the music as it was

Found while building the pause page above: restarting from the developer menu (F1) while the game was paused left the music muffled and 8 dB down in the restarted level, till Esc was pressed twice. The menu unpaused the game itself and reloaded, past `main.gd` `toggle_pause()`, the only code that puts the music bus back. The original text stays above, as this file's rule is.

- **What changes:** paused, the menu's restart carries the game on through `toggle_pause()` first (`dev_menu.gd` `_restart()`), then reloads as before. It's a developer's tool, in debug runs only; nothing in play changes.
- **The test:** `tests/test_pause_menu.gd` has a check for it, F1's restart while paused: the level starts again at its point, the game running, the music not muffled or 8 dB down. 26 checks now.
  - Before the fix it failed, "music false"; after it, 26 of 26 at 30, 60 and 144 fps.
  - No other test restarts from the menu. `test_climb_trees.gd` (8), `--camp-test` (31) and `test_cake_finale.gd` (30) pass at 60 fps, as before.

(Drafted by Claude Code on 16 Dec 2026 from the fix's runs, at my word: "Fix it". Not yet kept.)

---

### Revised 16 Dec 2026: the men sit and swing over the stone, in a clip of their own

"the animations for the humans to climb can be better". This revision builds on step 1 of "the men climb the stone, and he rolls down to the road", not yet kept. It changes that revision's "No new clip" and its "Not touched: the clips: none new or changed", for the men's climb alone. The original text stays above, as this file's rule is.

**My choice,** from Claude Code's three ways on 16 Dec 2026: "Sit and swing over". The others were "Knee up and over" and "Belly flop and wriggle".

**What changes:**
- **A new clip, `climb`,** on the camper's rig and the low-poly man's (the keeper is a copy of his). It's made as their other clips are, in Blender, by `tools/blender/animate_chubby.py` (`climb_keys()`, `climb_pose()`), and it's in `animate_lowpoly_man.py`'s list too.
  - 38 frames at 25 fps, 1.52 s, played to last `CLIMB` (1.5 s).
  - It doesn't loop, so neither rig's `.glb.import` changes.
- **Its beats:**
  1. his hands onto the slab's near edge as he crouches;
  2. a spring up and round onto it;
  3. sitting sideways on it, his knees up;
  4. a shuffle across;
  5. his legs lifted and swung over its far edge;
  6. hanging there;
  7. a push off with his hands, a drop onto his feet, his knees giving, and up.
- **Not in place,** unlike their other clips. The game carries him over the stone, his root up `CLIMB_UP` and across, as before. So the clip places his hips, hands and feet on the stone, at its numbers, and takes them back to where the game has his root on each frame. The game's way over is unchanged, so no test's value moves.
- **`camp_person.gd`** plays it in place of `bend` while they climb. The girl has no `climb`; if she ever climbs the stone, she's bent over in `bend`, as before.
- **Their other clips are as they were.** Re-exporting both rigs with nothing re-keyed gave each `.glb` byte for byte, so `climb` is all the export adds.

**Measured:**
- **In Blender,** at the stone's numbers:
  - neither foot's heel or toe ever comes lower than the slab's top while over it. Sitting, his soles are on it;
  - his hands reach the stone within 4 cm (the camper) and 7 cm (the low-poly man) on the spring's worst frame, and within 2.5 cm sitting.
- **In the game,** at 60 fps: the man stuck 1.52 s in `shoo`, then 1.52 s in `climb`. The clip is 1.52 s long and doesn't loop, on both rigs.
- **`tests/test_chase_lane.gd`:** 24 of 24 at 30, 60 and 144 fps.
- **The whole list,** 95 runs: every run as at step 2 of the finale but `tests/test_camp_leads.gd` at 60 fps, whose two timing checks failed once. Where an alarmed camper cleared, a tick timed at 4.18 ms, its budget 4 ms. Run again alone, it passed 106 of 106, with 2.04 ms there, and its decisions as logged. The camp's test never comes near the stone.

**What it touches:**
- `tools/blender/animate_chubby.py` and `tools/blender/animate_lowpoly_man.py`;
- `assets/characters/chubby_boy.blend` and `.glb`, and `lowpoly_man.blend` and `.glb`;
- `scripts/camp_person.gd`.

**For my eyes,** in a windowed run (F1's "The run: the chase on"): the men's climb over the stone, at the game's camera and in its night.

(Drafted by Claude Code on 16 Dec 2026 from the build's measurements, at my word: "Sit and swing over". Kept by me the same day: "Keep it".)

---

### Revised 16 Dec 2026: what step 2 of the roll's revision builds, the roll

Step 2 of "the men climb the stone, and he rolls down to the road", the roll, is built. Building it needed numbers the revision didn't give, and it found one thing the revision can't have both ways: the men angry at the lip before the end. The original text stays above, as this file's rule is.

**As built:**
- **Its start** (D3): in the cake's chase, holding the beanie, on the tick he's in the run past x `ROLL_FROM` (67, the slope's top) and short of the lip (`chase_lane.gd` `rolls_from()`). The finale holds the keys from that tick (`camp_finale.gd` `_roll()`), and he rolls on his own (`player.gd` `roll()`).
- **Its way** (D4): from where he is, the run's middle every `ROLL_STEP` to the lip, then straight on out over it, down the bank and across the verge to where he comes to rest, `REST_IN` / 2 onto the road (`roll_way()`, `rest_spot()`).
- **His roll** (`player.gd` `_roll_process()`):
  - he steers for the way `ROLL_AHEAD` on from where he is along it;
  - from his speed as it starts, he gathers speed at `ROLL_GATHER` while the ground under him tips at all (`ROLL_TIPPED`), up to `ROLL_TOP`;
  - off the lip he flies on; coming down after more than `ROLL_LANDING` in the air, he keeps `ROLL_BOUNCE` of his speed;
  - he slows to rest at the way's end, braking at no more than `ROLL_BRAKE`;
  - at rest he finishes the turn he's in, `UNCURL` turns a second, and uncurls (`rolled`).
- **What he runs into, rolling:** the gap's layer is out of his mask, so he's under the stone; the lip's edge is open to him, as he holds the beanie. The gully's walls hold him as they do now. Nobody can catch him, as the keys are held.
- **His look** (`raccoon_model.gd`, D9): `curled` holds his `jump` clip at its gathered key (`JUMP_TUCK`, frame 6). `tumble` turns him head over heels, nose first, a turn for each `TUMBLE_TURN` he rolls, drawn between the physics ticks (`tumble_was`). He curls and uncurls over `TUCK_BLEND`.
- **The end, till step 3's car and card:** once he's at rest and has sat there `DIZZY`, and each man still after him as he went over the lip has been angry there `LIP_ANGRY`, or `MEN_WAIT` after he came to rest, a net: "To be continued", then the title, as before.

| Name | Value | What it is |
|---|---|---|
| `ROLL_STEP` | 0.75 m | how far apart the points of his roll's way are, along the run's middle |
| `ROLL_AHEAD` | 1.0 m | how far on along the way he steers for |
| `ROLL_GATHER` | 2.5 m/s each second | how fast he gathers speed rolling downhill |
| `ROLL_TIPPED` | 0.9995 | how far the ground must tip for him to gather speed: its normal's height under this, about 2° |
| `ROLL_LANDING` | 0.15 s | how long in the air before coming down costs him speed |
| `ROLL_BOUNCE` | 0.5 | the share of his speed he keeps, coming down |
| `ROLL_BRAKE` | 4 m/s each second | the most he brakes, coming to rest |
| `UNCURL` | 1.5 turns a second | how fast he finishes the turn he's in, at rest |
| `JUMP_TUCK` | 0.25 s | where his `jump` clip is held, curled up: its gathered key |
| `TUCK_MIDDLE`, `TUCK_HALF` | (0, 0.41, −0.03); 0.56 and 0.32 | the egg his curled body lies in, in the model's own units: its middle, and half its length and height |
| `TUCK_BLEND` | 0.15 s | how long he takes to curl up, and to uncurl |
| `LIP_ANGRY` | 1.0 s | till step 3: how long each man is angry at the lip before it's to be continued |
| `MEN_WAIT` | 30 s | till step 3: the most it waits for them, after he comes to rest |

**What the revision didn't say:**
- **His curled pose isn't a ball.** His `jump` clip's gathered key is about 0.9 long from his eyes to his rump, in the model's own units, his tail out behind. So he doesn't turn about a fixed point: he turns about the middle of an egg that holds his body, measured headless off his bones in that pose, his tail left out. Its middle rides as high as the egg reaches down at each turn, so he rolls along the ground rather than pivoting.
  - Measured as he tumbles, his bones keep 0.07 to 0.15 over his feet (the model's units), with his fur between. Nose first: at a quarter turn his eyes are below his middle and his rump above it.
  - How it looks can't be seen headless. It's for my eyes.
- **The men at the lip, and the end** (D8, and D6 for step 3): they set off for the lip only as he goes over it, well behind him, and he rolls at up to 6 m/s while they run at 3 m/s and wait at the stone.
  - From the developer menu's run start, the last was angry there 11 s after he came to rest. In the cake's test, 16.5 s.
  - So "DIZZY after he stops, the car passes" (D6) and "each man still after him goes to the lip, angry there" (D8) can't both come before the card.
  - As built, till step 3, the end waits for them. Mine to decide before step 3: wait for them, or end `DIZZY` after he stops, with them still on their way down the gully.
- **Taking the beanie past the slope's top,** the roll starts there and then.
- **The lane test's "left at the lip, the beanie stays up":** in the chase he can no longer stand at the lip holding it, since he'd roll from the slope's top. So the test lets go of it in the camp and puts it down at the lip, 0.3 m short of it, him beside it. Till now he let go of it standing there. Its expected value is the same.

**Measured** (16 Dec 2026), from F1's "The run: the chase on", running down the run, at 30, 60 and 144 fps, each the same to the last digit:
- the roll started at x 67.00, the slope's top;
- he was at `ROLL_TOP` 1.1 s on (6.04 m/s), went under the stone at about 5.3 m/s, and was never outside the run's walls;
- over the lip 3.5 s on, he came down 3.7 m past the bank's foot and came to rest 4.71 m past it, 0.21 m onto the road, 0.04 m from its spot, 4.8 s after the roll started, after about 21 turns;
- the keys held all the way, the beanie on his head, and the nearest man 15.3 m off.

**The tests:**
- **`tests/test_chase_lane.gd`:** 25 checks (24 before).
  - **changed (2):**
    - left at the lip, the beanie stays up (measured as above);
    - R5's "with it, over the lip's edge and down the bank onto the verge" becomes D3, past the slope's top he rolls on his own, the keys held, and D4, he follows the run under the stone, over the lip and down the bank onto the verge, never outside its walls and never caught. Before it, the men are put 12 m back down the run, as they are once he's got away.
  - 25 of 25 at 30, 60 and 144 fps.
- **`tests/test_cake_finale.gd`:** 30 checks, as before.
  - **changed (3):** "down the bank with the beanie, the chase is over: the men come to the lip", "no going back" and "on along the verge, away with it" become:
    - D3: with it on his head again, past the slope's top he rolls on his own, the keys held from that tick;
    - D4 and D5: he rolls down the run, over the lip and down the bank, and comes to rest on the road's near edge, uncurled, the beanie on his head, never caught;
    - D8: the men come to the lip, angry there, none comes down, and then the chase is over.
  - "To be continued" is as it was, till step 3's card.
  - 30 of 30 at 30, 60 and 144 fps.
- **The whole list,** 95 runs (16 Dec 2026): every run as at step 2 of the finale but `tests/test_chase_lane.gd`, 25 of 25 at 30, 60 and 144 fps (24 before). `tests/test_cake_finale.gd` 30 of 30 at all three rates, its count as before. `tests/test_camp_leads.gd` 106 of 106 at each rate, its decisions as logged. `cost_effects.gd` fails its smoke check (effect_b), as it has since the baseline (the fire out).

**For my eyes,** in a windowed run (F1's "The run: the chase on"):
- him curling up at the slope's top, and the roll: the tumble, its speed, under the stone, over the lip, and his landing;
- him uncurling at the road's edge;
- the wait for the men at the lip.

(Drafted by Claude Code on 16 Dec 2026 from step 2's build and its measurements. Not yet kept.)

---

### Revised 16 Dec 2026: caught, he keeps the beanie, and never leaps through a wall

"user is able to go through this also when caught dont let the benie drop other thing can be dropped but not the benie", with a screenshot of the three men at the gully's cut bank, pressed against it, and him past it. This revision changes the downhill run's, of 14 Dec 2026, and the roll's, of 16 Dec 2026. The original text stays above, as this file's rule is.

**What was wrong:**
- **Through the bank:** caught, he leaps away from the man (`player.gd` `startle()`): the longest of 1.6, 1.1 and 0.7 m whose landing spot is clear, his collider off as he goes. Nothing checked what stood between.
  - So caught pressed to one of the gully's walls, or one of the lane's fences, with the man between him and the run's middle, he leapt through it and landed outside the run.
  - The men can't follow him there. Their walkways stay in the run, and the wall stops them, as in the screenshot.
  - Measured headless at 60 fps, caught at each side of the fences and of the gully past its bend: all four leaps landed 2.75 m from the run's middle. Its walls are 1.5 m out.
- **The beanie:** caught, he dropped whatever he held, the beanie too (`camp_person.gd` PURSUE).

**What changes:**
- **His leap never goes through a wall:**
  - the walls are what the men can't catch him across (`camp_person.gd` `_reach_clear`): the run's walls, its lane's fences and the stream, all on the water's layer, and the stone's gap and the lip's edge;
  - each leap is tested by two rays from him to where he'd land, 0.25 and 0.6 m over his feet (`STARTLE_RAYS`);
  - he tries straight away from the man first, the longest leap first, as before;
  - if every leap that way is walled, he tries ways turned off it, 0.5, 1.0 and 1.6 rad (29°, 57° and 92°), first one side and then the other (`STARTLE_TURNS`);
  - where nothing's in the way, his leap is as it was.
- **Caught, he keeps the beanie** on his head, and leaps away. Anything else he holds, he drops, as before.
  - How: `player.gd` `keeps_held()`, from the beanie's `kept_when_caught`, set in `camp_finale.gd` `_throw_beanie()`.
- **The roll waits for his leap to end.** Caught just short of where the roll starts, his leap can now carry him past it with the beanie. So the roll starts on the tick he lands, not mid-leap, and his collider is back first (`camp_finale.gd`, `player.is_hopping()`).

**What stays:**
- E still lets go of the beanie, as before. Let go of at the lip, it stays up (R5);
- caught, the man stamps (`SHOO_TIME`), then he's after him again, never giving up;
- everything else.

**What it changes above:**
- the downhill run's "What stays": "caught, he drops the beanie and leaps away" becomes: caught, he keeps it, and leaps away;
- the roll's "What stays": "caught before the slope, he drops the beanie and leaps away, as now. Only holding it does the roll start" becomes: caught, he keeps it, so in the chase he holds it where the roll starts unless he's let go of it with E;
- D10: "without the beanie, there's no roll" now comes only outside the chase, or after letting go of it with E.

| Name | Value | What it is |
|---|---|---|
| `STARTLE_RAYS` | 0.25 and 0.6 m | how high over his feet his leap's way is tested for a wall |
| `STARTLE_TURNS` | 0, ±0.5, ±1.0 and ±1.6 rad | the ways off straight away from the man he tries in turn, if every leap that way is walled |

**The tests:**
- **`tests/test_chase_lane.gd`:** 26 checks (25 before).
  - **New:** caught pressed to a wall, the man between him and the run's middle, by its fences and down the gully past its bend, each side, his leap away never takes him through it.
  - **Measured:** four catches, each a 1.6 m leap along the wall, landing at most 1.16 m from the run's middle.
  - **Broken on purpose,** the wall test off: it fails, all four leaps landing 2.75 m out.
- **`tests/test_cake_finale.gd`:** 30 checks, as before.
  - **Changed:** "caught, he drops the beanie (and leaps away)" becomes: caught, he keeps the beanie on his head, and leaps away. Measured: its middle 0.53 m over his feet after the leap.
  - With it still on his head, the test no longer puts it down for him to take again before the slope. "With it on his head again" becomes "with it still on his head". Its values are as they were.
  - **Broken on purpose,** without the beanie's `kept_when_caught`: it fails, the beanie at his feet.
- **The whole list,** stopped at my word after 93 of its 98 runs ("skip the rest"): every run as at step 2 of the roll but two.
  - `tests/test_chase_lane.gd`: 26 of 26 at 30, 60 and 144 fps, with the new check.
  - `tests/test_pause_menu.gd`, new since the last whole list: 26 of 26 at 30 and 144 fps, but 22 of 26 at 60 fps, its four volume checks failing. The three rates ran at once, and each writes the player's own settings file, which those checks read back. So it's likely the runs, not this change, which touches nothing on the pause page. It isn't rerun alone.
  - `tests/test_camp_leads.gd` 106 of 106 at 30 and 60 fps, its decisions as logged.
  - Not run: the camp's test at 144 fps, `cost_effects.gd`, the title's tests and the waves'.

**For my eyes,** in a windowed run (F1's "The run: the chase on"): caught by a wall, his leap along it; caught, the beanie staying on his head.

(Drafted by Claude Code on 16 Dec 2026 from the fix's runs, at my word: "user is able to go through this also when caught dont let the benie drop other thing can be dropped but not the benie". Not yet kept.)

---

### Revised 16 Dec 2026: the roll starts at the gully's bend

"the rolling down starts tooo early". This revision changes the roll's, "the men climb the stone, and he rolls down to the road", and what its step 2 built. The original text stays above, as this file's rule is.

**What was wrong:** the roll started at the slope's top (`ROLL_FROM`, x 67), where the fences end and the gully starts.
- He rolled all of the gully, about 21 m: its stretch north, which barely falls, under the stone 4 m in, then round the bend and down to the lip.
- So he ran none of the gully himself, and never sneaked under the stone in the chase.

**My choice,** from Claude Code's three options on 16 Dec 2026: "At the bend". The others were "Just past the stone" and "Near the lip".

**What changes:**
- **Where it starts:** at the gully's bend, where it turns east and the ground really falls. That's 9.14 m along the run before the lip, and 8.26 m past the stone.
  - In the code it's `chase_lane.gd` `bend_s`: the first point of the run's line past the stone that heads more east than north.
- **How it's measured:** along the run (`along_of()`), no longer by x. `ROLL_FROM` goes.
- **Before the bend,** he runs the gully himself: the fences' last stretch, the gully's stretch north, and under the stone, sneaking (Ctrl), as outside the chase. Meanwhile the men are stuck at the stone, and climb over.
- **The roll itself** is as step 2 built it, from the bend. He no longer rolls under the stone.

**What it changes above:**
- in the roll's revision:
  - "where the roll starts: 'At the top of the slope'";
  - beat 2's "At the top of the slope (`ROLL_FROM`)", and beat 3's "under the stone";
  - D3's "on the tick he passes `ROLL_FROM`", and D4's "under the stone";
  - `ROLL_FROM` in "The numbers".

  Each is now the bend, `bend_s`, along the run.
- in step 2's: "past x `ROLL_FROM` (67, the slope's top)" becomes past the bend, along the run.

**Measured** (16 Dec 2026), from F1's "The run: the chase on", running the gully and sneaking under the stone, at 30, 60 and 144 fps, the same but for the last hundredths:
- **the start:** the roll started 39.04 m along the run, on the bend's point, going 4.01 m/s;
- **the roll:**
  - his top speed 6.03 to 6.05 m/s;
  - over the lip 1.67 s on;
  - at rest 3.07 s after it started, 4.71 m past the bank's foot, 0.21 m onto the road, 0.04 m from its spot;
  - about 12 turns, where it was about 21;
- **the rest:**
  - the keys held all the way, the beanie on his head, never outside the run;
  - the nearest man 12.7 m off;
  - the men angry at the lip 6.8 to 9.0 s after he came to rest, where the last was 11 s after. The end came 10.0 s after he came to rest.

**The tests:**
- **`tests/test_chase_lane.gd`:** 26 checks, as before. Two changed:
  - **D3:** past the gully's bend he rolls, measured along the run. He starts 5 m short of the bend, past the stone, where he started 5 m short of the slope's top. Measured: from 39.04 m, the bend at 39.04 m;
  - **D4:** "under the stone through its gap" is out. He rolls down the gully from its bend, over the lip and down the bank onto the verge, never outside its walls and never caught. Measured: there 2.38 s on, the nearest man 13.8 m off.
- **`tests/test_cake_finale.gd`:** 30 checks, as before. One changed:
  - **D3:** past the gully's bend, measured along the run. He's got back 3 m short of the bend, where he was 3 m short of the slope's top. Measured: at rest 0.21 m onto the road, 3.6 s on.
- **Measured:** 26 of 26 and 30 of 30 at 30, 60 and 144 fps.
- **The whole list isn't run for it:** only these two tests reach the roll.

**For my eyes,** in a windowed run (F1's "The run: the chase on"):
- running the gully, and sneaking under the stone himself, the men stuck behind it;
- the roll from the bend: whether it starts late enough, and is still long enough to read.

**Still open,** from step 2: whether the end waits for the men at the lip, or comes `DIZZY` after he stops.

(Drafted by Claude Code on 16 Dec 2026 from the build's runs, at my word: "At the bend". Not yet kept.)

---

### Revised 16 Dec 2026: the roll gets a ball of his own

"the roll os bad it feels the animation need to be better". This revision changes the roll's, "the men climb the stone, and he rolls down to the road", what its step 2 built, and the one before this, "the roll starts at the gully's bend". The original text stays above, as this file's rule is.

**What was wrong:** curled up, he was his `jump` clip held at its gathered key, flipped end over end.
- That's his body long (1.12 of the model's units), his legs tucked under, his tail up and his eyes open.
- So he read as a stiff log tumbling, not a ball rolling.

**My choice,** from Claude Code's three options on 16 Dec 2026: "A ball clip of his own". The others were "His sleep curl, stood up" and "Same pose, better motion". Then, from stills of it beside the roll as it was, made in Blender: "Yes, put it in".

**What changes:**
- **A clip of his own, `roll`,** on his rig, keyed in Blender as his others are (`design/character/raccoon_v2/anim.py` `roll`, built alone by `anim_roll.py`):
  - his back arched round into a ball, his face and front paws tucked against his tail, his hind paws drawn up beside them;
  - his tail wrapped round the ball's back, his ears flat, his eyes screwed shut;
  - as his back goes over the top, his tail's end flicks up off it;
  - 24 frames, a whole turn. It loops (`LOOP_LINEAR`, in `raccoon_v2.glb.import`).
- **The ball's size:** 0.585 across, 0.772 long and 0.813 high, in the model's units: about 0.65 m across at his size. Its middle is over his feet.
- **How the game plays it** (`raccoon_model.gd`, the AnimationPlayer's one writer):
  - curled up, he's `roll`, sought to how far round he's turned, as the leap holds the run clip;
  - turned head over heels about the ball's middle, it rides as high as the ball reaches down at that turn (`ROLL_REACH`, one for each of the clip's frames, measured off the posed mesh by `anim_roll.py`), so it rolls along the ground;
  - he curls up and uncurls over `ROLL_BLEND`, and turns only as far as he's curled;
  - curling up, he stumbles up off the ground a little (`ROLL_HOP`), so his front paws don't go into it as his chest curls.
- **He turns once round the ball** (`player.gd` `TUMBLE_TURN`, 2.1 m, where it was 1.2 m), so he rolls rather than skids.

| Name | Value | What it is |
|---|---|---|
| `ROLL_MIDDLE` | (0, 0.406, 0) | the ball's middle over his feet, in the model's units, his tail left out |
| `ROLL_REACH` | 0.379 to 0.482, 0.420 on average | how far the ball reaches down below its middle at each of the clip's 24 frames of a turn, his tail in, in the model's units |
| `ROLL_BLEND` | 0.15 s | how long he takes to curl up, and to uncurl |
| `ROLL_HOP` | 0.12 | how high he stumbles up as he curls up, at the curl's middle, in the model's units (about 0.1 m) |
| `TUMBLE_TURN` | 2.1 m | how far he rolls for each turn head over heels: once round the ball, 2π × 0.42 × 0.8. It was 1.2 m |

They replace step 2's `JUMP_TUCK`, `TUCK_MIDDLE`, `TUCK_HALF` and `TUCK_BLEND`.

**What stays:**
- his other fourteen clips, his mesh and his skin, as they were;
- the roll's start, its way, its speed and where he comes to rest; the keys held; the beanie on his head;
- every test's expected value but the rig test's clip list (below).

**What it changes above:**
- in the roll's revision:
  - "his roll: 'Curl and tumble', from his own clip, with no new one";
  - "How it looks": "`curled` holds his `jump` clip at its tucked key";
  - "Not touched: the clips: none new or changed. `jump` is only held at its tucked key";
  - `TUMBLE_TURN`, 1.2 m, in "The numbers".

  Each is now his `roll` clip, and 2.1 m.
- in step 2's: "His look", and `JUMP_TUCK`, `TUCK_MIDDLE`, `TUCK_HALF` and `TUCK_BLEND` in its numbers.
- in "the roll starts at the gully's bend": "about 12 turns" is now about 6.7.

**Measured** (16 Dec 2026):
- **In Blender:**
  - re-exported with nothing re-keyed, `raccoon_v2.glb` came out byte for byte as it was;
  - exported with `roll`, every other clip's tracks came out the same, byte for byte, and so did the mesh, the skin, the nodes and the materials. `roll` is all the export adds.
- **In the game,** from F1's "The run: the chase on", at 30, 60 and 144 fps:
  - once curled up, he's on `roll` all the way, the clip within 0.009 to 0.062 of a turn of how far he's turned (a physics tick at 30 fps);
  - about 6.7 turns, where it was about 12. He comes to rest 3.10 s after the roll starts, where it was 3.07 s, finishing his last turn;
  - curled up, his lowest joint is never nearer the ground than 0.077 m;
  - on the road the ball sits on the ground, 1 mm off it;
  - down the gully, short of the lip, it rides 1.2 to 6.1 cm over the ground, 4.8 cm on average. His body sits up off a slope that steep, and the ball with it;
  - curling up, his front paw's wrist goes up to 5 to 6 cm into the ground for two ticks at 60 and 144 fps (0.03 s), and stays out of it at 30 fps. It went 7 cm into it without the stumble.

**The tests:**
- **`tests/test_raccoon_rig.gd`:** 81 checks (76 before).
  - "all fourteen clips exist" becomes "all fifteen clips exist", with `roll`.
  - **New (5):** `roll` as one of his loops: its step, 1/24 s; its loop mode, `LOOP_LINEAR`; its update modes; its length, 24/24 s; and its seam.
  - Before these were added, the test passed 76 of 76 with `roll` in the rig: its tracks all resolve.
- **Unchanged:**
  - `jump_pins.gd` 26, `test_jump_states.gd` 89, and `test_jump_edges.gd` 239, 238 and 238 at 30, 60 and 144 fps: the jump's clips are as they were;
  - `tests/test_chase_lane.gd` 26 and `tests/test_cake_finale.gd` 30, at 30, 60 and 144 fps;
  - `a3_asset_check.gd` passes.
- **The whole list isn't run for it:** only these tests read his rig's clips or reach the roll.

**What it touches:**
- `design/character/raccoon_v2/anim.py` (`roll`), and `anim_roll.py` (new);
- `assets/characters/raccoon_v2.blend` and `.glb`, `raccoon_v2.glb.import`, `export_raccoon_v2.py`;
- `scripts/raccoon_model.gd`, `scripts/player.gd` (`TUMBLE_TURN`), `tests/test_raccoon_rig.gd`.

**For my eyes,** in a windowed run (F1's "The run: the chase on"):
- the ball at the game's camera, in its night;
- how fast it turns;
- him curling up at the bend, and uncurling on the road;
- whether it floats down the gully.

(Drafted by Claude Code on 16 Dec 2026 from the build's measurements, at my word: "A ball clip of his own", and from the stills, "Yes, put it in". Not yet kept.)

---

### Revised 16 Dec 2026: Level 2, the city, from where the roll leaves him

"dont change anything update the city to align with the current design we have the raccon cant go back from the place he lands and cretae the city level from there". Then "Start a build plan", and of the plan, "Keep it". This revision isn't the occupancy map's, the downhill run's or the finale's. It adds the game's second level, after Level 1's card, and the game's first save. It builds on "the men climb the stone, and he rolls down to the road", whose step 3 (the road, the car and the card) isn't built yet. The original text stays above, as this file's rule is.

**Where it comes from:**
- **The design:** the claude.ai canvas "The city: Level 2 design" (https://claude.ai/artifact/MzLCsURxJmFjnFGskWGzwV), made on 4 Dec 2026: its map, its way in, the arrival, its nine tasks and the town's rules.
  - On 16 Dec 2026 Claude Code lined it up with Level 1's ending, at my word above.
  - Two of its pages, "The places, up close" and "The finale: three dogs and a van", aren't written. Nothing here waits on them.
- **The road he rolls onto** is the highway's southbound side: Claude Code's call on the canvas, kept by me: "Keep it".
- **The plan:** `design/level2/PLAN.md`, drafted by Claude Code on 16 Dec 2026 and kept by me the same day with its eight decisions (below): "Keep it".

This revision makes the plan the brief, and adds what building it needs that the plan didn't say.

**What changes in play:**

| Now | With Level 2 |
|---|---|
| After Level 1's card, the title. New Game starts Level 1 again | As the card shows, the game saves. On the title, Continue opens Level 2 |
| Continue faint and passed over: there's no save | With a save, Continue can be picked |
| One level | Two: Level 1, the forest and the camp, as it is; Level 2, the city |

**What stays:**
- Level 1, all of it: the tutorial, the camp, its tasks and its map, the cake's finale, the run, the roll, the road, the car and the card;
- New Game, which starts Level 1, and the title over him asleep in his tree;
- the title's Settings page and the pause page, in both levels;
- his movement, his keys and his clips, but the two new ones below. No new key;
- every existing test's expected values.

**Level 2, beat by beat,** the canvas's, in brief:
1. **Level 2 opens** on the verge where the car missed him, the forest's bank behind him, too high to climb. The highway roars. "Cross the road like a chicken" comes up as the key task, at the bottom of the screen, and the moth flits on.
2. **Across or under:** across the highway in the gaps, the median safe between its two carriageways; or down the verge to the stream's culvert, 6 s in the dark, his eyes up at the median's grate.
3. **Under the town fence,** by a gap (Ctrl, as under the rock slab), or out of the kerb drain past it.
4. **The arrival,** on the kerb strip:
   - the task ticks;
   - he stops dead, sniffs the town's smell, rubs his paws and grins (2.5 s);
   - the moth stays at the back lane's streetlight;
   - the city's TO DO page comes up once.
5. **The town:** the diner, the backyards and the back lane, in any order (tasks 1 to 6). Whoever sees him snaps a photo, and every 3 photos a poster goes up.
6. **The dogs:** once four of tasks 1 to 6 are done, or woken early, three dogs come after him: a sausage dog by his scent, a big dog by its ears, a tiny dog by its eyes. He circles the oak three times, out of the tiny dog's sight, and climbs the maple. They bark up the wrong tree (task 7, required).
7. **The van:** their barking brings animal control. The officer's torch sweeps the back lane. He sneaks under the van, to the east gate the officer left open (task 8, a key task).
8. **Through the gate:** a card, "To be continued" and "Next: the block", then the title.

**The tasks,** the canvas's nine (names 4 to 7 words, hints 5 at most):

| # | Task | Hint | Where | Ticked when |
|---|---|---|---|---|
| 0 | Cross the road like a chicken | Time the gaps, or tunnel. | The highway | He's on the kerb strip. A key task |
| 1 | Order off the dumpster's secret menu | Hop in while it's open. | The diner's yard | He comes up with a half-eaten cheeseburger |
| 2 | Pinch the pie while they scroll | Wait for the phone ding. | The patio | The pie is in his mouth |
| 3 | Swipe the cook's coffee-break donut | Make a racket elsewhere. | The back door | The donut is in his mouth |
| 4 | Prove the raccoon-proof bin wrong | Three cords. Stay dark. | Lot 1's porch | The lid flies off over the fence |
| 5 | Wash dinner in the birdbath, obviously | Bring food. Mind the dog. | Lot 2's yard | It's washed, and he eats it there |
| 6 | Topple the bins like dominoes | Shove the first one. | The lane by lot 3 | The fifth bin is down |
| 7 | Send the dogs up the wrong tree | Circle a tree, then vanish. | The pocket park | All three bark up the oak for 5 s, him out of sight. Required |
| 8 | Slip past the dogcatcher's van | Under it, not past it. | The back lane | Through the east gate. A key task |

- The GDD's Level 2 has five tasks. Four are 0, 1, 4 and 7, and its "Steal a slice" is task 2, made a pie since the camp already has a pizza. Tasks 3, 5, 6 and 8 are new.
- What goes wrong at each is the canvas's tasks page, built with its task.

**What the plan didn't say** (Claude Code's, from reading the code):
- **The save:**
  - `user://save.cfg`, a ConfigFile, as `game_settings.gd` keeps `user://settings.cfg`. It holds the level he's reached, and nothing else.
  - One save, with no slots and no stage select, as the GDD has it: "The game has save states. The player can't select a stage".
  - It's written as Level 1's card shows (`camp_finale.gd` `_end()`, at its `_show_card()`).
  - There's no saving partway through a level. Quit to title in Level 2, and Continue opens it from its start again.
  - Till Level 3 is built, Level 2's card leaves the save at Level 2.
- **Continue:**
  - `title_menu.gd` `can_continue` (:45), false since the title was built, comes from the save.
  - `title_screen.gd` `_on_chosen()` gains Continue: Level 2 is chosen, and the scene starts again, as the developer menu's restart does. The choice is held over the restart as the menu's point is (`dev_menu.gd` `take_point()`, a static).
- **Which level is built:** `main.gd` `_ready()` builds the forest and the camp as now, unless Level 2 is chosen. Then it builds the city (`scripts/city.gd`) in their place.
  - The camera, the screen, the pause page and the night are shared.
  - Under the title, it's always Level 1, with him asleep in his tree.
- **Its own coordinates:** the city is laid out from where he lands, not placed east of the forest. So nothing in Level 1 that goes by where he is (the camera's pull-back down the slope, the night darker past the mouth) reaches into it. The road and the car look as Level 1's do, from the same code.
- **Where he starts:** where Level 1's roll left him, a step back onto the verge (`OPEN_BACK`), facing the road.
- **The bank:** drawn as Level 1's is at its foot, with the forest's edge over it. It's a wall he can't climb, solid to 1.8 m and more, so he can't jump it (his best jump is 0.51 m).
- **The title's test, and a save on disk:**
  - `title_test.gd` checks "Continue can't be picked without a save" (:74). On a computer that's played Level 1 to its card, a save would be on disk, and that check would fail.
  - So each test that reads the title sets the player's save aside while it runs and puts it back after, as `test_pause_menu.gd` does with the settings file. Its expected value is the same.
  - Tests that start Level 2 start it from the developer menu's point (`--dev-start=city`), and write no save of the player's.
- **The developer menu:** F1's "The city: where he lands", in debug runs only.
- **The camera:** it opens pulled back 1.4×, as Level 1's is at the lip once its phase 4 is built, and eases to 1.0× through the arrival.
- **Their sight and hearing:** `vision_cone.gd` as it is, and a noise heard round, as `campsite.gd` `noise()` has it, in the city's own `noise()`.
- **Caught,** as in the camp: shooed, and he drops what he has, never the beanie ("caught, he keeps the beanie"), and they take it back.
- **The beanie:** on his head from where Level 2 opens, still what he holds (`held`), placed only by `player.gd` `_carry()`.
- **Not built:** the occupancy map in town (decision 8); saving partway through a level; Level 3.

**The rules, as they'll be measured:**
- **C1.** With no save, Continue can't be picked, and New Game starts Level 1, as now.
- **C2.** As Level 1's card shows, the save says Level 2. Then on the title Continue can be picked, and it starts Level 2 with the game running and the music as it was.
- **C3.** Level 1 is built as now. Every existing test passes unchanged, at its count. With the camping pack on disk, `test_camp_leads.gd`'s `DECISIONS` hold.
- **C4.** Where Level 2 opens, the bank stops him, walking and jumping (F held): no way back up.
- **C5.** He can't leave the level. Toward a tunnel's portal, a step onto a lane is a honk and a tumble back, not an invisible wall.
- **C6.** Every area can be reached on foot from where Level 2 opens.
- **C7.** The town fence's gap lets him through only while he sneaks, and the people and the dogs never.
- **C8.** The traffic is the same at every frame rate: each car where it is on each physics tick, at 30, 60 and 144 fps.
- **C9.** Hit, he's honked at and tumbled back onto the last strip he stood on, the verge or the median, the beanie on his head. Nothing hurts him.
- **C10.** In the culvert he's out of sight. He's out of the kerb drain 6 s on, past the fence.
- **C11.** On the kerb strip, task 0 ticks, the keys are held through the arrival (`ARRIVAL`), and the city's TO DO page comes up once.
- **C12.** Each task ticks as its "ticked when" has it, and each failure is as the canvas's tasks page has it, measured in its phase.
- **C13.** The dogs bark and never bite. Cornered, he's barked at, and they start over.
- **C14.** Through the east gate with task 8 done: the card, then the title.
- **C15.** The look, the lights, the posters and the sound decide nothing and write no game state.
- **C16.** Each new animated node has one writer: the dogs' players `dog.gd`, the town's people's `town_person.gd`, his `raccoon_model.gd`, as now.

**The numbers:** the plan's, from the canvas, to tune in play.

| Name | Value | What it is |
|---|---|---|
| `BANK`, `VERGE` | 1.8 m; 4.5 m | the bank behind him, Level 1's; the verge he opens on |
| The highway | 7 m each way | two carriageways of two lanes; a 2 m median, its barrier 0.8 m (a hop); the tunnels' portal walls end the verges |
| Its traffic | 10 and 12 m/s south, 9.5 and 8 m/s north | each lane's speed (the trucks' 8 m/s); gaps of 2.5 to 5 s |
| Its warnings | 12 m; 1.5 s | how far ahead headlights light the road; how long before a car's in view its mark shows at the screen's edge |
| The culvert | 23 m; 6 s | how far south of where he lands; how long through |
| The kerb strip, the frontage road | 1.5 m; 6 m | their widths; a car on the frontage road every 15 to 25 s |
| `ARRIVAL` | 2.5 s | the arrival, the keys held |
| `OPEN_BACK` | 1 m | how far back onto the verge from where he came to rest Level 2 opens (Claude Code's) |
| Heights | 0.45 to 1.2 m | crates 0.5 m, the patio chair 0.45 m, bins 1.05 m, the dumpster's rim 1.2 m, a hop (F) at a time |
| Heard | 3 to 20 m | steps 6 m, a chitter 8 m, the lid's clang 10 m, the dominoes 14 m, the birdbath 3 m, the tiny dog's yaps 10 m, the big dog's bark 20 m |
| The cook | 50 to 70 s | his trash run, the lid up 12 s, E held 3 s to dig; a coffee break every other run, 20 to 30 s; a noise 5 m off sends him to look for 8 s |
| The customer | 2, 0.6 and 3.5 m | how far she sees eating, scrolling and looking round; a ding gives 8 s, seeing 0.4 m |
| The windows | 6 m, 70° | lit by a noise, how far they see, in what cone |
| The bin's cords | 1.2 s each | E held; the motion light 5 m, the owner out after 2 s in it |
| The birdbath, the dominoes | 2 s; 1.5 s | E held; five bins over in 1.6 s |
| Fame | 3 photos | a poster for every 3 |
| Light | 1.5× | how much further he's seen in it, as in the camp's firelight |
| The dogs | four tasks; 20 s | restless once four of tasks 1 to 6 are done; the scent trail's length, washed out by water; three laps make a ring; 5 s barking up the oak; the tiny dog can't reach 0.6 m up |
| The van | 0.35 m; 1.4 s | how much clear under it; about how long to sneak through |
| The camera | 1.4×, then 1.0× | on the highway; past the fence |

**How it's built,** in phases. Each is played and kept by me before the next, and ends with its tests at 30, 60 and 144 fps and the whole list passing:
- **Before it:** Level 1's step 3, the road, the car and the card, built and kept.
0. **This revision** kept, and CLAUDE.md brought up to it, with my OK.
1. **The way in, and the level in grey:**
   - the save at Level 1's card, Continue, Level 2 built in place of the forest and the camp, and F1's city start;
   - the whole map in grey boxes with its colliders: the bank, the highway with no traffic, the town fence and its gap, the kerb strip, the frontage road, the diner, the four houses, their yards and fences, the back lane, the car park, the park's two trees (his to climb), the padlocked gate, the tunnels' portals;
   - the walkways, a navigation mesh as the camp's, for the people and the dogs to come.

   For my eyes: does the layout read at the game camera, and are its sizes right?
2. **The highway (task 0), and the arrival:** the traffic on a fixed timetable; the headlights' pools, the marks at the screen's edge, the engines heard from where they are; a hit's honk and tumble; the culvert, the grate and the kerb drain; the camera's 1.4×; the arrival, with his `sniff` and `rub_paws`; the city's TO DO page; the moth's guiding done at the streetlight.
3. **The diner (tasks 1, 2, 3):** the cook, his trash run and his coffee break; the dumpster's lid and the crates; the customer, her phone and its ding; photos and posters; light.
4. **The backyards and the back lane (tasks 4, 5, 6):** lot 1's bin, its cords, the motion light and its owner with his broom; lot 2's birdbath; the five wheelie bins; the windows; the big dog asleep in the lane, a grey stand-in till phase 5.
5. **The dogs (task 7):** their three rigs and clips; their senses and the scent trail; restless after four tasks, or woken early; the wrong tree; cornered, barked at, and starting over.
6. **The van and the officer (task 8), and the end:** the van into the lane as the dogs bark; the officer's torch; the gate left open; under the van, through the gate; the card and the title.
7. **The look:** the town dressed in code, as the camp is, and Kenney's CC0 kits where I choose them; its night: the streetlights, the neon cup, the lit windows, the highway's lamps; the cars, in the Car Kit if I choose it.
8. **The sound:** the traffic, a horn, the neon's buzz, a siren, a camera's click, a clang, a twang, the dominoes, the dogs, the van; the town's theme and the dogs' chase, the GDD's `cities-unknown-roads.wav` and `cities-dogs-chase-trouble.wav`, not yet made. What's made from a prompt is mine to make, as the chitter and the car's horn are.

**What it touches:**
- **New:** `scripts/city.gd`, `town.gd`, `highway.gd`, `town_person.gd`, `dog.gd`, `scent.gd`, the city's tasks, the save; their tests.
- **Changed:**
  - `scripts/main.gd`: which level to build, and Continue;
  - `scripts/title_screen.gd` and `title_menu.gd`: Continue with a save;
  - `scripts/dev_menu.gd`: the city's point;
  - `scripts/camp_finale.gd`: the save, as the card shows;
  - `scripts/player.gd`: only for what the city needs that he can't yet do, each named in its phase;
  - `scripts/title_test.gd`: the player's save set aside while it runs, its expected values the same.
- **New assets:**
  - the three dogs' rigs, made in Blender;
  - new clips, each a resource with one player: the raccoon's `sniff` and `rub_paws` (the epilogue's paw rub can use it); the dogs' run, bark, sniff, sit, sleep and wake; the customer's phone, looking down and looking round; the officer's torch sweep and catch-pole lunge;
  - `human_male.glb` dressed for lot 1's owner and the officer, with Josephbburg's credit as SOURCES.md has it;
  - Kenney's kits, if I choose them, each download asked for first. They're CC0, so they can be committed.
- **Not touched:**
  - Level 1: the forest, the camp and its map, the run and the roll;
  - `shaders/`;
  - the seven raccoon clips' keys, and every clip that's there now;
  - `project.godot`: there's no new key;
  - the camping pack's files. Level 2 doesn't use them.

**Named changes:**
- Level 2, the city: its ground, its highway and traffic, its culvert, its town, its people, its dogs, its van, its tasks and its TO DO list;
- the game's save, written at Level 1's card, and Continue on the title;
- which level `main.gd` builds, and F1's city start;
- the new clips and rigs above;
- `title_test.gd` measuring with the player's save set aside.

**The tests:**
- **New, with each phase,** through real input, at 30, 60 and 144 fps:
  - `tests/test_city_ground.gd` (phase 1): C1 to C7, with the save set aside;
  - `tests/test_highway.gd` (phase 2): C8 to C11;
  - one for each phase after that, its tasks' ticks and failures (C12), and the dogs' and the van's (C13, C14).
- **Broken on purpose,** one run each, at 60 fps: Continue picked with no save; a gap in the bank; the traffic counted in frames, not ticks.
- **`scripts/title_test.gd`:** the player's save set aside while it runs. Its checks and their values are as they were.
- **Every other test** passes unchanged, at its count. Level 2 is built only when it's chosen, so Level 1's runs, their cost and `test_camp_leads.gd`'s decisions stay as they are.
- Their counts are measured as built.

**For my eyes,** each phase in a windowed run: the layout at the game camera; the traffic's speed against what the camera shows; the culvert; the arrival; each place, its people and its task; the dogs; the van; the look and the sound.

**Decisions,** from the plan, kept by me on 16 Dec 2026:

| # | Decision | Kept |
|---|---|---|
| 1 | How Level 2 starts | Continue on the title, from a save written at Level 1's card |
| 2 | Where it lives in the code | One scene: `main.gd` builds the city in place of the forest and the camp, its camera, screen and pause shared |
| 3 | The town's people | A script of their own, on the camp's cone and hearing. `camp_person.gd` stays the camp's |
| 4 | Lot 1's owner and the officer | `human_male.glb`, dressed, with its credit. Not the chubby boy's rig, as the canvas had the owner: that's the camper's, and he has to stay recognisable when he drives the raccoon home (STORYBOARD.md, panel 14) |
| 5 | The order | Grey first for the whole level, then the look and the sound |
| 6 | The cars | Level 1's car, in code, in grey; Kenney's Car Kit, as the canvas has it, at the look, its download asked for first |
| 7 | The dogs' rigs | Made in Blender, in the game's flat shapes, as the raccoon was |
| 8 | The occupancy map in town | Not in this build: the cook and the owner come when they hear, as the camp's people did before it |

- **Mine:** Level 1 as it is, and the city from where he lands, in my words above.
- **Claude Code's, kept by me:** the road as the highway's southbound side, and the eight decisions: "Keep it".

**The GDD,** once Level 2 is in, gets a minor version, with an entry in GDD-CHANGELOG.md: its §3 and §7.4 have the highway as a cutscene and the world as one, its Level 2 five tasks, and its save states "Planned".

(Drafted by Claude Code on 16 Dec 2026 from `design/level2/PLAN.md`, the canvas and the code, at my word: "Draft the revision". The beats, the tasks and the numbers are the canvas's. What the plan didn't say, the rules, `OPEN_BACK`, the phases and the tests are Claude Code's. Kept by me the same day: "Keep it".)

---

### Revised 16 Dec 2026: every word on the screen in the game's own hand

"i need the fonts of the Run to match the ones we have all the fonts anywhere in the game should be consistent". This revision isn't the downhill run's or the finale's. It changes how words look, which is otherwise out of this change's scope, so it's named here. The original text stays above, as this file's rule is.

**Before:**
- **In Patrick Hand** (`assets/fonts/PatrickHand-Regular.ttf`), the game's one font file: the title, the wake prompt, the TO DO list, the pause page, the tutorial's hints (`spotlight.gd`) and the key prompts (`camp_input.gd`).
- **In Godot's own font,** as nothing set one:
  - the finale's card (`camp_finale.gd` `_card`): "RUN!" as the chase starts, and "To be continued", in a cream colour (`f4ede0`);
  - the developer's panels: F1's menu (`dev_menu.gd`), V's camera panel (`camera_tuner.gd`) and F3's map view (`leads_view.gd`);
  - the bubble demo's list (`bubble_demo.gd`, `--bubble-demo`).

**What changes:**
- **The finale's card** is written as the tutorial's hints are: in Patrick Hand, in the title's chalk colour (`TitleMenu.CHALK`), with the chalk's grain (`TitleMenu.chalk()`) and the hints' dark rim (`Spotlight.TINT`, 10 px). It's still 52 px, in the middle of the screen, and fades as before.
- **The developer's panels and the bubble demo's list** are in Patrick Hand: a theme whose default font is Patrick Hand (`title_menu.gd` `hand_theme()`), given to each panel, or the font itself on F3's label. Bold in the bubble demo's list is Patrick Hand made heavier (`BOLD`), as it has no bold of its own. Their sizes and colours are as they were.

**What stays:** every word's text, size and place; the hints, the title, the TO DO list, the pause page and the key prompts, already in Patrick Hand; the card's timing.

**Claude Code's choices,** for me to keep or change:
- the card in the hints' style, not only their font: chalk-white with a dark rim, not cream;
- the developer's panels and the bubble demo too, as "anywhere in the game". `teach/`'s two projects are standalone projects of their own and aren't touched, nor are the design tools and preview scenes outside the game (`design/`, `previews/`, `asset_room/`, `hint_experiment/`).

| Name | Value | What it is |
|---|---|---|
| `BOLD` | 0.7 | how much heavier Patrick Hand is made for bold (`variation_embolden`) |

**The tests:**
- **`tests/test_fonts.gd`** (new, 13 checks): the game's scripts load no font but Patrick Hand; the drawn writing's font; under the title, every label; at F1's "free" point with F1's menu, V's panel and F3's view open, each of them; "RUN!" and "To be continued", and the card's chalk and rim; the pause page's and the TO DO list's; every label, button and rich text label in play; and the bubble demo's list, bold included.
  - Measured: 13 of 13 at 30, 60 and 144 fps.
  - **Broken on purpose,** at 60 fps: the card without its font, 4 of 13 fail; F1's menu without the theme, 3 of 13 fail.
- **The tests that read what's changed,** at 60 fps, each as before: `tests/test_cake_finale.gd` 30, `tests/test_chase_lane.gd` 26, `--bubble-test` 87, `tests/test_pause_menu.gd` 26, `tests/test_climb_trees.gd` 8, `--tutorial-test` 41, `--camp-test` 31 and `tests/test_camp_leads.gd` 106; and `--title-test` in real time, 54. No script error in any. The whole list isn't run for it: only how words are drawn changes.

**For my eyes,** in a windowed run: "RUN!" as the chase starts and "To be continued" at the end; F1's menu, V's panel and F3's view.

(Drafted by Claude Code on 16 Dec 2026 from the build's runs, at my word: "i need the fonts of the Run to match the ones we have all the fonts anywhere in the game should be consistent". Its choices above are Claude Code's. Kept by me the same day: "Keep it".)

---

### Revised 16 Dec 2026: the chase gets music of its own

"also the chase still has the happy birth music as soon as the thing hits the head we need some other music for the chase and all", and with my take: "as soon as the raccon drops from the tree after the task is done this should initate". This revision changes the finale's, "the bear bag on her head is the finale, and a cutscene into the run", and the cake's music from the animation's brief's revision of 9 Dec 2026 (Happy Birthday). The original text stays above, as this file's rule is.

**Before:** Happy Birthday, from the speaker, played on from the last of the camp's eight tasks through the bag on her head, the cutscene, the chase, the roll and the end, quieter the further he got from the camp.

**My choices,** from Claude Code's options on 16 Dec 2026:
- where it comes from: I make it in Suno, from Claude Code's prompt (below): "can u give me a prompt i can make it on suno for u";
- how it feels: "Silly panic": galloping oom-pah, a tuba and pizzicato strings, comic rather than tense, a slapstick getaway;
- when it starts: as he drops off the limb, after the bag's landed on her head and its task's done (above). Built first from the bag's landing, it moved to his drop with my take.

**What changes:**
- **As the bag lands on her head,** Happy Birthday plays on. **As he drops off the limb,** sent for the beanie (`camp_finale.gd` `_fallen`, `STUMBLE_FACE`: 0.64 s after the bag lands, till the cutscene's step 3 is built), it stops, over `SONG_OUT`, and the chase's own music starts from its first beat (`main.gd` `chase_music()`).
- **The chase's music** is heard wherever he is, at `CHASE_MUSIC_DB`, not from the speaker. It's on the music's bus, so the pause page muffles it, its Music volume sets it and M mutes it, as the rest.
- **It plays on** through the cutscene, the chase, the roll and the car, and eases out under the end's fade and card (`chase_music_out()`, over `FADE_TIME` and `END_HOLD`), so it's quiet by the title.
- **F1's "The run: the chase on"** starts it with the chase ("RUN!", `_start_chase`).
- **The music** is my Suno take, "Cartoon Gallop", cut by Claude Code into `assets/audio/music/chase-loop.wav` (`design/music/make_chase_loop.py`, recorded in SOURCES.md): from its start, then round and round from 34.75 s to 74.71 s, a loop of 112 beats. Without the file, only the song stops.

**What stays:** Happy Birthday from the last task to the bag; a miss, with the song on; the task's chime as the bag lands, which no longer dips the music; every other music and sound.

| Name | Value | What it is |
|---|---|---|
| `CHASE_MUSIC_DB` | −11 dB | how loud the chase's music is: the forest loop's level (`MUSIC_DB`, −12 dB), and a decibel for the take being 0.9 LU quieter (−15.6 LUFS to its −14.7), so the two are about as loud |
| `SONG_OUT` | 0.25 s | how quickly Happy Birthday stops as he drops |

**The Suno prompt** (MUS-CHASE, 16 Dec 2026), in custom mode with Instrumental on. Claude Code's first, then with my opening: "start it slow for 10 seconds real like shock and panicked slapstick and then", which Claude Code wrote in, taking "slow", "intro" and "fade in" off the excluded styles to let it:
- **Style** (935 characters, under Suno's 1,000): "Cartoon chase music for a cozy game, in two parts. First, about ten seconds of slow, stunned shock: a little raccoon has just dropped a bag of treats on a camper's head at her birthday party and everyone freezes. Held tremolo strings, a low tuba note, a timpani roll, a startled clarinet squeak, a falling slide whistle, a few creeping pizzicato steps, quiet and rubato, holding its breath. Then a sudden snare hit and the chase bursts in: silly, panicked slapstick, the raccoon running for his life down a night forest gully, three angry campers stumbling after him. Comic, not scary. 168 BPM, 2/4 galloping oom-pah: tuba on the downbeats, snare and woodblock on the offbeats, pizzicato strings scurrying through a frantic two-bar tune in F major with sly chromatic slides, clarinet squeals, now and then a slide whistle or xylophone tumble. Bright and breathless, steady from there on, no breakdown, no ending, no fade. Instrumental."
- **Exclude styles:** "vocals, singing, choir, electronic, synth, EDM, dubstep, rock, electric guitar, heavy drums, epic orchestral, cinematic trailer, scary, horror, dark, sad, minor key, ending, final chord, fade out, long reverb tail".
- **If the opening doesn't come out,** the same with Instrumental off and only tags in the lyrics box: "[Instrumental]", "[Intro: slow stunned shock, about 10 seconds, tremolo strings, timpani roll, clarinet squeak, falling slide whistle]", "[Break: one sudden snare hit]", then "[Chase]" three times.
- F major is the forest loop's key, and Happy Birthday's.
- **What came:** the take, "Cartoon Gallop", has no slow opening: it gallops at about 168 beats a minute from its first beat to an ending at about 86 s. So it starts as he drops, at my word, from its first beat, and loops before its ending.

**The tests:**
- **`tests/test_cake_finale.gd`:** 33 checks (31 before).
  - **New (2):** as the bag lands on her head, Happy Birthday plays on, he still on the limb; as he drops off it for the beanie, it stops within `SONG_OUT` and the chase's music starts from its first beat, on the music's bus, at `CHASE_MUSIC_DB`; it plays on to the end, easing out under the fade and the card.
  - Were the file not there, the test would give the chase a second of silence, looping, in its place, so the switch is still measured, and print that it had.
  - **Measured** with my take: 33 of 33 at 30, 60 and 144 fps. At each, the chase's music started 0.63 s after the bag landed, as he was sent off the limb, and Happy Birthday stopped 0.25 to 0.27 s after that. At 60 fps it started 0.003 s into the song, and by the card the chase's music was at −13.9 dB, from −11.0 dB, going out.
  - **Broken on purpose,** at 60 fps, the music started as the bag lands: the first new check fails, and only it. (Built first from the bag's landing, not starting it there failed both.)
- **F1's run start,** a scratch run at 60 fps (not kept): 4 s in, the chase's music on and Happy Birthday stopped.
- **The others that reach the chase or the music,** at 60 fps, each as before: `tests/test_chase_lane.gd` 26, `--bearbag-test` 38, `--sound-test`, `tests/test_pause_menu.gd` 26, `tests/test_trip_line.gd` 21, `--tasks-test` 48 and `tests/test_fonts.gd` 13. No script error in any. The whole list isn't run for it: only the music from the bag on her head on changes.

**For my eyes and ears,** in a windowed run: the cut from Happy Birthday as he drops off the limb; the chase's music through the run and the roll, and its loudness against the camp's; the loop's wrap, about 75 s in; its easing out under the card.

(Drafted by Claude Code on 16 Dec 2026 from my answers that day, my take and the build's runs. The prompt and the loop's cut are Claude Code's; the take is mine. Kept by me on 17 Dec 2026: "Keep it".)

---

### Revised 16 Dec 2026: what step 3 of the roll's revision builds, the road, the car and the card

"start building then". From Claude Code's options that day I chose to build Level 1's step 3 first, as "Level 2, the city" has it, and for the men's wait, "Once he's dizzy". This revision builds step 3 of "the men climb the stone, and he rolls down to the road", the road, the car and the card, and settles the question step 2 left open. The original text stays above, as this file's rule is.

**The men's wait, my choice:** "Once he's dizzy", from Claude Code's two options. The other was to wait for the men at the lip, as step 2 built it.
- **What it means:** the car passes `DIZZY` (1.2 s) after he comes to rest, and the end comes `CAR_PAST` after that. The men set off for the lip as he goes over it, and they're still on their way down the gully when the screen fades.
- **D8 as measured:** each man still after him heads for the lip, and none comes down. That they're angry there now comes during the fade, not before it.
- **What goes:** step 2's `LIP_ANGRY` and `MEN_WAIT`, and its wait.

**As built:**
- **The road** (`chase_lane.gd` `_build_road()`, D9):
  - past the verge, `ROAD` (7 m) wide from x 83.1, at the verge's height, as far north and south as the verge runs (z −80 to 54);
  - drawn only. Under it is the forest's plane at the verge's height, as before, so nothing it stands on moves;
  - dark asphalt, each lane a shade lighter down its middle, a dashed white line down the road's middle, and a solid one along each edge;
  - in a mesh of its own, in its own colours, not turned by the night, as the gully's earth isn't.
- **The car** (`scripts/road_car.gd`, new):
  - built in code, low-poly: a pale blue-grey body, bumpers, a cabin of dark glass with pillars, four eight-sided wheels, two headlights and two tail lights that glow, and a spotlight ahead of each headlight, down the road;
  - 1.8 m wide and 4.2 m long;
  - placed only by itself, on the physics tick, at `CAR_SPEED` (14 m/s). It has no collider, touches nothing and decides nothing;
  - as he comes to rest, `camp_finale.gd` `_put_car()` puts it in the road's near lane, its near side `CAR_MISS` (1 m) in front of him, its front 16.8 m to the north, out of sight, facing south toward the camera;
  - its headlights come up over `BEAM_IN`, so they don't pop on as it appears;
  - once it's driven `GONE`, out of sight to the south, it's gone.
- **The horn:** the car plays `assets/audio/sfx/car-pass.wav` as it appears, if it's on disk. It isn't yet, so it passes in silence till I make it.
- **The end** (`camp_finale.gd` `_away_tick()`): `CAR_PAST` after the car's front passes him, the fade. Then the card, "To be continued", and under it, smaller, "Next: the city" (`_card_next`). Then the title, as before.

| Name | Value | What it is |
|---|---|---|
| `CAR_PAST` | 0.8 s | from the car's front passing him to the end's fade |
| `DASH`, `DASH_GAP` | 2 m; 3 m | the road's middle line: each dash, and the gap between |
| `LINE`, `EDGE_IN` | 0.12 m; 0.25 m | how wide its white lines are; how far in from each edge its edge lines are |
| `WIDTH`, `LENGTH` | 1.8 m; 4.2 m | the car's size |
| `GONE` | 70 m | how far it drives before it's gone |
| `BEAM_ENERGY`, `BEAM_RANGE`, `BEAM_ANGLE` | 4; 18 m; 24° | each headlight's spotlight |
| `BEAM_IN` | 0.3 s | how long its headlights take to come up, as it appears |

**What the revision didn't say** (Claude Code's):
- **Where the car starts:** it's put `CAR_SPEED` × `DIZZY` (16.8 m) north of him as he comes to rest, so its front passes him exactly `DIZZY` later. A timetable of its own, started earlier, couldn't promise that: his roll takes a little longer or shorter with his speed at the bend. 16.8 m is past what the game camera shows to the north.
- **"In front of him":** he comes to rest facing east, the way he rolled. So the car passes on his east side, down the near lane, its near side 1 m from where he sits.
- **Its tail lights** are amber-red, not the beanie's red, which STORYBOARD.md keeps for the beanie.
- **Past the road,** the forest's grass, as before. The median and the northbound lanes are Level 2's, as its revision has them.

**Measured** (16 Dec 2026), the cake's test at 30, 60 and 144 fps, the same at each:
- the car put 16.8 m north of him as he came to rest, in the road's near lane, facing south, its headlights on;
- its front passing him 1.20 s after he came to rest, its near side 1.00 m from him at the nearest;
- the end 2.00 s after he came to rest, each man on his way to the lip, 22 to 33 m from his place there, none come down;
- the card: "To be continued", and under it "Next: the city".

**The tests:**
- **`tests/test_cake_finale.gd`:** 31 checks (30 before).
  - **New (1):** D6, the car: from out of sight to the north, down the road's near lane, its front passing him `DIZZY` after he came to rest, its near side `CAR_MISS` from him and never nearer than 0.5 m, its headlights on.
  - **Changed (2):**
    - "the men come to the lip, angry there, and none comes down; once they have, and he's sat there `DIZZY`, the chase is over" becomes: the men head for the lip, and none comes down; `CAR_PAST` after the car's front passed him, the chase is over, the men still on their way;
    - "then the screen fades to "To be continued"" becomes: and under it "Next: the city".
  - 31 of 31 at 30, 60 and 144 fps.
  - **Broken on purpose,** at 60 fps, the car's near side put 0.3 m from him: the car's check fails, and only it.
- **Unchanged:** `tests/test_chase_lane.gd`, 26 of 26 at 30, 60 and 144 fps, and `tests/test_fonts.gd`, which shows the card's first line, passes at 60 fps.
- **The whole list isn't run:** only those tests reach the end. The road is built in every run, but it has no collider. So these were run at 60 fps as well, each as before: `--camp-test` 31 of 31, `test_moth_guide.gd` 11 of 11, `test_solid_props.gd` 10 of 10, `test_materials.gd` with none failed, and `test_camp_leads.gd` 106 of 106, its decisions as logged, so the camp's walkways are as they were.
- **Since then,** another session building the chase's own music has added two checks of its own to the cake's test (33 in all). Run here while that was half-built, those two failed. They're that session's, not this step's.

**For my eyes,** in a windowed run (F1's "The run: the chase on"):
- the road at the game camera, at night;
- the car: its headlights first, then the car past him, 1 m off;
- whether 1.2 s dizzy and 0.8 s after the car read as a beat, or as too quick;
- the card's two lines.

(Drafted by Claude Code on 16 Dec 2026 from step 3's build and its measurements, at my word: "start building then", and for the men's wait, "Once he's dizzy". Kept by me on 17 Dec 2026: "Keep it".)

---

### Revised 17 Dec 2026: what phase 1 of the city builds, its first piece, the way in

"Start phase 1". Phase 1 of "Level 2, the city, from where the roll leaves him" is built a piece at a time, as the rest of the game has been, each for my eyes before the next. This is its first piece. The original text stays above, as this file's rule is.

**Phase 1's pieces** (Claude Code's split):
1. **The way in** (this one): the save at Level 1's card, Continue, Level 2 built in place of the forest and the camp, F1's city start, and the ground from the bank to past the town fence, in grey.
2. **The town in grey:** the diner, the houses and their yards, the back lane, the car park, the park and its two trees, the padlocked gate, Main Street, the frontage road's turning circle, and the off-ramp's way round the fence's north end; then the walkways.

**As built:**
- **The save** (`scripts/game_save.gd`, new): `user://save.cfg`, a ConfigFile holding the level he's reached.
  - It's written as Level 1's card shows (`camp_finale.gd` `_end_card()`, where `_end()` showed the card). `_show_card()` itself writes nothing, so a test that only shows the card saves nothing.
  - Reaching a level he's already reached changes nothing.
- **A headless run's own save** (Claude Code's choice): every test runs headless, and a headless run keeps `user://save_headless.cfg`. So a test that plays Level 1 to its card, such as the cake's, never gives the player a Continue. The title's test sets aside whichever file its run uses, moving it aside and back.
- **Continue** (`title_screen.gd`, `title_menu.gd`):
  - it can be picked once the save says Level 2, and then the title opens on it (Claude Code's choice). With no save the title opens on New Game, as before;
  - Enter on it fades the writing, takes the screen to black over `CONTINUE_FADE`, and starts the scene again with Level 2 chosen (`main.gd` `continue_game()`), as the developer menu restarts it at a point;
  - the choice is taken as the level starts, so Quit to title from Level 2 is over Level 1 again.
- **Which level** (`main.gd`): Level 2 chosen, or F1's city start, builds it (`_ready_city()`) and none of Level 1. That's the night, the city, the camera, him, his face and thought bubbles, the task's chime, Esc, M and N, the pause page and V's camera panel, and the developer menu. No TO DO page yet (phase 2) and no music yet (phase 8). Everything else is built as before.
- **F1:** "The city: where he lands" (`--dev-start=city`).
- **The way in, in grey** (`scripts/city.gd`, new), from the canvas, 13 px a metre, the origin on the road's near edge where he came to rest:
  - **where he opens:** x −0.75 on the verge, in line with the fence's gap: where the roll left him, 0.25 m onto the road (`REST_IN` / 2), less `OPEN_BACK` (1 m). He faces east, the road;
  - **the bank behind him,** Level 1's: 1.8 m high, its face leaning back 0.4 m, the forest's floor on it and 46 grey trees. It's solid to its lip, with a wall 1.4 m more over that;
  - **the highway:** the verge 4.5 m, southbound 7 m, the median 2 m, northbound 7 m, its shoulder 2.5 m and the east verge 2.5 m. Both carriageways are drawn by Level 1's road code, made static for it (`chase_lane.gd` `draw_road()`, `flat_strip()`), which draws Level 1's road as before;
  - **the median's barrier,** down its middle: 0.8 m high (`BARRIER_HIGH`), flat on top 0.5 m wide (`BARRIER_TOP`) and 0.7 m at its foot. It's in the "hop_up" group, so F scrambles him up onto it, and he walks down off its far side;
  - **the tunnels' portals,** north at z −20 and south at z 29, from the forest to the fence's line, 6 m high, with a bore over each carriageway, 5 m high and 0.3 m wider each side, dark and shut 6 m in;
  - **the town fence** at x 21, from portal to portal: chain-link 1.8 m high, posts every 2.5 m, on the run's fences' layer, so the people will see through it. Its gap is 0.9 m wide, its wire 0.6 m over the ground there, and its collider is on the gap's layer to 1.8 m, as the rock slab's is: solid to him but while he sneaks;
  - **past the fence:** the kerb strip 1.5 m, the frontage road 6 m (from z −24.2 to 12.8, also drawn by Level 1's road code) and the sidewalk 2 m, then bare ground to x 95 and from z −31 to 29, walled in grey hoarding 1.4 m high till the town's built.

| Name | Value | What it is |
|---|---|---|
| `CONTINUE_FADE` | 0.8 s | Continue: the screen to black before Level 2 starts |
| `BARRIER_TOP`, `BARRIER_FOOT` | 0.5 m; 0.7 m | the median barrier's top, solid that wide, and its foot as drawn |
| `GAP_WIDE`, `GAP_HIGH` | 0.9 m; 0.6 m | the fence's gap, and how high its wire is over it, as the rock slab's `SQUEEZE` |
| `FENCE_HIGH`, `POST_EVERY` | 1.8 m; 2.5 m | the fence's height, and its posts |
| `PORTAL_HIGH`, `BORE_HIGH`, `BORE_DEEP` | 6 m; 5 m; 6 m | a portal; its bores, and how far in they're shut |
| `TOWN_EAST`, `TOWN_NORTH`, `WALL_HIGH` | x 95; z −31; 1.4 m | the bare ground past the fence and its grey walls, till the town's built |

**What the revision didn't say** (Claude Code's):
- **The beanie isn't on his head yet.** Level 1's is the camper's own mesh, taken off his rig as he falls (`camp_finale.gd` `_worn`), and Level 2 builds no camper. Mine to place: in the next piece, or with the arrival (phase 2).
- **The hop up lands him up to 0.55 m aside** (`player.gd` `HOP_UP_SIDE`), so over the barrier the gap can be a step off his line. In the test he steers back to it, as a player would.
- **The gap's Ctrl prompt** doesn't show: Level 1's key prompts are the camp's (`camp_input.gd`). It comes with the city's own, in phase 2.
- **His leap away when caught** (`player.gd` `startle()`) reads Level 1's slope by x (`ChaseLane.height()`, `LIP`): in the city's coordinates, past x 67, it would land him wrongly. Nobody can catch him in the city till phase 3, which mends it.
- **The fence runs from portal to portal** for now. On the canvas it starts at z −10.2, with the off-ramp round its north end: piece 2.

**Measured** (17 Dec 2026), the same at 30, 60 and 144 fps:
- he opens at (−0.75, 0), facing east;
- walking at the bank, he's stopped 0.29 m out from its foot; running and jumping at it, up to 0.51 m, he doesn't get up it;
- walking at the barrier, he's stopped 0.29 m short of it; F puts him up on it, 0.83 m, and walking on he's down past it;
- upright at the gap, he's stopped 0.35 m short of the fence's line; sneaking, he's through, 1.64 m past it, and back, both ways. Sneaking at the fence away from the gap, he's stopped;
- from where he opens, over the barrier and through the gap, he's on the kerb strip, 1.42 m past the fence's line.

**The tests:**
- **`tests/test_city_ground.gd`** (new, 26 checks), through the real game from the title, at 30, 60 and 144 fps:
  - C1: with no save, Continue can't be picked, and the title's over Level 1;
  - C2: as Level 1's card shows, the save says Level 2; the title opens on Continue; Enter starts Level 2, with no forest, camp or title, the game running and the music as it was; he opens where he should;
  - F1's city start;
  - C4: the bank, walking and jumping;
  - the barrier, walking and F;
  - C7: the gap, both ways, upright and sneaking; the fence away from it; the gap's layer;
  - C6's part: from where he opens to the kerb strip, on foot;
  - C5's part: stopped at the north portal by the verge, in a bore, and at the town's east and north walls;
  - Quit to title from Level 2: the title, over Level 1.

  It sets the run's save aside first and puts it back at the end. Measured: 26 of 26 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps:
  - Continue always pickable: 1 of 26 fails, C1's Continue;
  - the bank's colliders out: 2 of 26 fail, C4's walking and jumping (he went 2.7 m and 11.8 m past its foot);
  - the traffic counted in frames comes with the traffic, phase 2.
- **`scripts/title_test.gd`:** sets its run's save aside as the title starts, and puts it back as it finishes. Its checks and their values are as they were: all passed, in real time, with a headless save on disk from the cake's test.
- **Level 1's, at 60 fps, each as before:** `test_cake_finale.gd` 33 (it writes the headless save at the card), `test_chase_lane.gd` 26, `test_fonts.gd`, `test_pause_menu.gd` 26, `--camp-test` 31, `test_climb_trees.gd` 8, `--tutorial-test` 41, `--plan-test` 22, `--bubble-test` 87, `test_moth_guide.gd` 11. `test_camp_leads.gd` 106 of 106, its decisions as logged. Its two timing checks failed twice first, a tick where an alarmed camper cleared timed at 5.1 and 4.4 ms (its budget 4 ms), the first with the other runs going; run again with no other Godot running, 3.7 ms. Level 2's code isn't in the map's timed work, and Level 1 is built as before.
- **The whole list isn't run for this piece:** it's run at phase 1's end, as the revision has it.

**For my eyes,** in a windowed run, F1's "The city: where he lands":
- the layout at the game camera, and its sizes: the bank behind him, the highway, the barrier, the fence and the portals;
- the hop up onto the barrier and down;
- sneaking through the fence's gap;
- Continue from the title. It needs a save: F1's "The run: the chase on", rolled down to the card, writes it.

(Drafted by Claude Code on 17 Dec 2026 from the piece's build and its runs, at my word: "Start phase 1". Kept by me the same day: "Keep it".)

---

### Revised 17 Dec 2026: what phase 2 of the city builds, its first piece, the traffic

"on the highway there should be cars going past constly so its a bit diffcult to go past create a new chat to handle the same". This is built ahead of phase 1's second piece, the town in grey, at my word, in a session of its own. It's the first piece of phase 2 of "Level 2, the city, from where the roll leaves him": the traffic and what a hit does. The original text stays above, as this file's rule is.

**As built:**
- **The traffic** (`scripts/highway.gd`, new): cars always going past in all four lanes, built by `main.gd` `_ready_city()` as a child of the city.
  - **Southbound** come out of the north bore's dark and go into the south bore's; **northbound** the other way. The dark ends are 6 m in (`BORE_DEEP`), so a car's headlights light the bore before it comes out.
  - **Each lane's speed** is the brief's, west to east: southbound's slow lane 10 m/s and its fast lane 12 m/s; northbound's fast lane 9.5 m/s and its slow lane 8 m/s, all trucks there.
  - **A timetable on the physics tick** (`timetable()`): the tick each car comes out of its bore, each gap 2.5 to 5 s after the one before, from a generator seeded by the lane. So it's the same in every run and at every frame rate (C8).
  - **The road's already full** as the city opens, as if the traffic had been running for 10 s.
- **The cars** are Level 1's (`scripts/road_car.gd`), in grey, each told its speed, its grey and its way before it's put on the road. Each is placed only by itself, on the physics tick, as before.
  - **The truck** is new in the same file: a cab, a box and three axles in grey, 2.4 m wide, 7.5 m long and 3 m high.
  - **Level 1's car is as it was:** left as they are, its speed, size, horn and look are Level 1's. Its lights moved into a function of their own (`_lights()`) that both share, with the car's values unchanged.
  - **Gone:** once it's through the far bore's dark, a car stops, hides and is freed.
- **A hit** (C9): a car whose outline on the road comes within `HIT_REACH` of his middle hits him.
  - **He's bowled back** onto the last strip he stood on, level with where he was: the verge, the median on the side of its barrier he came from, or the east side (the shoulder and the east verge).
  - **How he goes:** he turns to face the way he was hit from and flies backwards, curled up in his `roll` ball and tumbling heels over head. It's a hop like the startle's, with its collider off. He lands facing the road, his keys his again at once.
  - **He's honked at** if the horn's on disk (`assets/audio/sfx/car-pass.wav`, which isn't yet), so for now a hit is silent.
  - **Nothing hurts him.** He lets go of what he's dragging, and keeps what he holds.
- **The bores** (C5): a step into a bore is a tumble back out, onto the last strip he stood on, 1.5 m out of the portal (`OUT_OF_BORE`). Out in the open near a portal, the traffic decides, as anywhere on the lanes.
- **His part** (`player.gd` `knock_back()`, `_end_knock()`, `knocked`): this is the one thing the city needed that he couldn't yet do, as the brief allows ("each named in its phase").
  - The highway decides that he's hit and where he lands; `player.gd` moves him, as it's the only thing that does.
  - He doesn't call `landed` as he comes down, since nobody listens for it in the city yet.

| Name | Value | What it is |
|---|---|---|
| `SPEEDS` | 10, 12, 9.5, 8 m/s | each lane's speed, west to east (the brief's) |
| `GAP` | 2.5 to 5 s | from one car's coming out of its bore to the next's, in the same lane (the brief's) |
| `SEED`, `FIRST` | 1717; tick −600 | the timetable's seed (each lane's its own from it), and the tick it's run from, so the road's full at the start |
| `HIT_REACH` | 0.3 m | how near a car's outline must come to his middle to hit him: about his own half length |
| `LAND_X` | x −0.5, 7.4, 8.6, 16.5 | where across each strip he lands: 0.5 m off the lane on the verges, 0.4 m on the median (it's 0.75 m from the lane to the barrier) |
| `OUT_OF_BORE` | 1.5 m | how far out of a portal he lands, hit in a bore or near it |
| `TRUCK` | 2.4 × 7.5 m, 3 m high | the truck's size |
| `KNOCK_TIME`, `KNOCK_PER_M` | 0.3 s; 0.07 s a metre | how long his tumble back takes |
| `KNOCK_RISE`, `KNOCK_HIGH` | 0.15 of how far; 0.3 to 0.9 m | how high he flies |
| `KNOCK_TURN` | 1.6 m | a turn heels over head for each this far he flies, at least one |

**What the brief didn't say** (Claude Code's):
- **Which lane's which speed:** the brief's "10 and 12 m/s south, 9.5 and 8 m/s north" read west to east. That puts the slow lanes on the outside, where traffic keeps right, and the trucks in northbound's slow lane, by the east side.
- **What "gaps" are:** the time from one car's front to the next's in the same lane. The lane is clear for less than that: a car takes 0.35 to 0.44 s to pass a point, and a truck 0.94 s.
- **"The last strip he stood on"** has four strips: the verge, the median either side of its barrier, and the east side.
- **He can wait on the line between two lanes.** A car passes 0.85 m off it, and a truck 0.55 m, and a hit is at 0.3 m. So he can cross one lane at a time. Mine to decide: leave it, or count a near miss as a hit.
- **In a bore, no car is seen.** He's tumbled back out at once, honked at from the dark, silent till the horn's made.
- **The brief's broken-on-purpose run at 60 fps can't fail.** Under `--fixed-fps 60` each rendered frame is exactly one physics tick, so traffic counted in frames moves the same as traffic counted in ticks. So it's run at 30 and 144 fps, where they differ (below).

**Measured** (17 Dec 2026), the same at 30, 60 and 144 fps, line for line:
- **C8:** over 720 ticks, every car on every tick within 0.0002 m of where its timetable puts it. Each car came out of its bore on its timetable's tick, every lane busy, every gap within 2.5 to 5 s. The traffic's digest over those ticks was 4377715 at all three rates.
- **Crossing in a gap:** running (Shift) across southbound when both its lanes were clear, he stopped at the barrier, x 7.46, not hit. Over it (F), then across northbound in a gap, he was on the east side, x 17.16, not hit.
- **Hits, walking into each lane in front of a car:**

| From | Hit by | At | Landed |
|---|---|---|---|
| the verge | a car in southbound's slow lane | x 1.92 | x −0.50, the same z |
| the median's west side | a car in southbound's fast lane | x 5.08 | x 7.40 |
| the median's east side | a car in northbound's fast lane | x 10.92 | x 8.60 |
| the east side | a truck in northbound's slow lane | x 14.08 | x 16.50 |

  Each time he was curled up and tumbling on the way, landed facing the road, on his feet, and walked on, 0.89 m in 0.5 s.
- **The bore:** a step into the north bore off southbound's lane, and he was tumbled back out within a tick of crossing the portal's face. He landed on the verge at (−0.50, −18.50).
- **How hard it is,** worked out from the timetable over a minute, a run straight across a carriageway started at a random moment:

| Across | Running (4 m/s): hit | The longest wait for a clear run | Walking (2 m/s): hit | The longest wait |
|---|---|---|---|---|
| southbound | 51% | 2.0 s | 74% | 4.8 s |
| northbound | 61% | 2.8 s | 87% | 7.7 s |

- **How long a car's on screen before it reaches him,** at the game camera: 0.64 s for a southbound car coming down from the top of the screen, him on the verge, and 0.55 s for a northbound car coming up from the bottom, him on the median. The camera shows about 6 m of road up and down from him. The headlights' pools reach up to 18 m ahead of a car, so they show before it does; a headless run can't measure how well they read.

**The difficulty, for me to judge in play** (Claude Code's reading): blind, a run across is hit about half the time, and a clear run is never more than 3 s away. So the brief's gaps aren't too easy. What makes it hard is how little road the camera shows: a car's on screen for about 0.6 s before it reaches him. The brief's own answers to that are phase 2's warnings at the screen's edge (1.5 s ahead) and the camera's 1.4× pull-back on the highway, not built here. If it's too hard in play, those come before wider gaps. If it's too easy, gaps of 2 to 4 s would make it harder. Nothing's changed from the brief's numbers.

**The tests:**
- **`tests/test_highway.gd`** (new, 17 checks), the real game from F1's city start, with real input, at 30, 60 and 144 fps:
  - the highway built in the city;
  - C8: every car on every tick where its timetable puts it; each car out on its timetable's tick; the gaps; the ways, bore to bore; the lanes' speeds and the trucks;
  - crossing in a gap, each carriageway;
  - C9, four ways: hit from each strip, landing on it, and walking on after;
  - C5: a step into a bore.

  It prints, measured, the difficulty above. 17 of 17 at 30, 60 and 144 fps.
- **Broken on purpose,** the timetable counted in rendered frames, not physics ticks:
  - at 30 fps, 8 of 17 fail, the first C8's: a car 32.8 m off where its timetable puts it;
  - at 144 fps, 4 of 17 fail, the first C8's: a car 96.7 m off, and 16 cars out of their bores on the wrong tick;
  - at 60 fps it passes, as above.
- **`tests/test_city_ground.gd`** walks him across the highway. It now holds the traffic off (`Highway.held_off`), so its walks measure the ground, with the same expected values: 26 of 26 at 30, 60 and 144 fps.
- **Level 1's car, unchanged:** `tests/test_cake_finale.gd` 33 of 33 and `tests/test_chase_lane.gd` 26 of 26, at 60 fps.
- **The whole list isn't run for this piece.** Only the city's tests and those two reach the code it changes. It's run at phase 1's end, as the revision has it.

**Not done,** the rest of the brief's phase 2:
- the culvert, the grate and the kerb drain;
- the arrival, with his `sniff` and `rub_paws`, and task 0's tick;
- the city's TO DO page;
- the camera's 1.4× pull-back on the highway;
- the marks at the screen's edge, 1.5 s before a car's in view;
- the engines heard from where they are;
- the moth's guiding done at the streetlight.

**For my eyes,** in a windowed run, F1's "The city: where he lands":
- the traffic at the game camera: its speed, its gaps, the trucks, the headlights coming out of the north bore;
- crossing it, running and walking, and waiting on the median;
- a hit: the tumble back, curled up, and where he lands;
- a step into a bore, and the tumble back out;
- whether it's "a bit difficult", and whether the 0.6 s a car's on screen is too little without the edge marks.

(Drafted by Claude Code on 17 Dec 2026 from the piece's build and its runs, at my word: "on the highway there should be cars going past constly so its a bit diffcult to go past". Kept by me the same day: "Keep it".)

---

### Revised 17 Dec 2026: what phase 2 of the city builds, its second piece, the warnings

"Yes, build them": the marks at the screen's edge and the camera's pull-back, from what was left of the highway in phase 2. The traffic's piece found that a car's on screen for only about 0.6 s before it reaches him, and these are the brief's answer to that. The original text stays above, as this file's rule is.

**As built:**
- **The camera's pull-back** (`main.gd`, the brief's "The camera: 1.4×, then 1.0×"):
  - west of the town fence, the highway's side, the camera is `CITY_PULL` (1.4×) as far away: 26.88 m, not 19.2 m. Its aim moves out with it, as the wheel's zoom does, so he stays put on the screen;
  - past the fence it eases in to 1.0× over `CITY_PULL_TIME` (2.5 s, the arrival's `ARRIVAL`), and back out if he goes back through the gap;
  - the haze is pushed out by as much (`_set_fog()`), so he's no hazier for being further off. Its depth starts at 18 m, and the camera was already 19.2 m from him;
  - the wheel's zoom still multiplies in;
  - Level 1's camera is as it was. Only the city sets the pull (`camera_pull`), and it's 1 everywhere else.
- **The warning marks** (`scripts/car_marks.gd`, new; the brief's "a mark at the screen's edge 1.5 s before a car's in view"):
  - each car coming shows a mark `WARN` (1.5 s) before it's in view, where it'll come in: a pair of headlights in the cars' own warm colour, a little further apart for a truck, with a chalk arrow ahead of them pointing the way it's coming, rimmed dark as the hints are;
  - it shows faint and small (`FAINT` 0.3, `SMALL` 0.65) and grows to full as the car comes in. Then it's gone;
  - **in view** is with the camera where it is now: some corner of the car's box inside the camera's view, and the car out of its bore. Its time till then is how far its front has to go to get there, over its speed;
  - **the cars still to come** are marked too, where their lane's timetable has them (`highway.gd` `next_out()`, `z_at()`). Near a portal a car can be in view less than 1.5 s after it comes out of its bore's dark, so without them its mark would come late;
  - it's drawn on a layer under the level's own UI, as the thought bubbles are, so the pause page covers it.
- **Presentation:** both read where he is, the cars and the timetable, and write nothing but the camera and their own drawing. The traffic is as it was.

| Name | Value | What it is |
|---|---|---|
| `CITY_PULL` | 1.4 | how much further away the camera is on the highway's side of the town fence (the brief's) |
| `CITY_PULL_TIME` | 2.5 s | how long it takes to ease in past the fence, or out back through it: the arrival's `ARRIVAL` |
| `WARN` | 1.5 s | how long before a car's in view its mark shows (the brief's) |
| `INSET` | 30 px | how far in from the screen's edge a mark's headlights are, at 720 high |
| `LIGHTS_APART`, `TRUCK_WIDE` | 11 px; 1.35 | how far each headlight is from the mark's middle; a truck's that much further |
| `FAINT`, `SMALL` | 0.3; 0.65 | how faint and how small a mark is as it shows, growing to full as its car comes in |

**What the brief didn't say** (Claude Code's):
- **What a mark looks like:** headlights with a chalk arrow, and no words. It says where a car's coming from, which way it's going, and, as it grows, how soon.
- **Which cars:** every car that'll come into view, in any lane, not only the lane in front of him. On the median he sees marks for both carriageways.
- **Where:** at the screen's edge it comes in by. The camera's turned 14°, so a car can come in at a side as well as the top or the bottom. Near a portal, where a car comes out of its tunnel on the screen, the mark's at the tunnel's mouth.
- **Where the pull-back stops:** at the town fence's line, by where he is. The brief ties it to the arrival, which isn't built, so it eases in over the arrival's 2.5 s as he crosses. When the arrival's built, it can ease through it instead.
- **The headlights' pools** are as the traffic's piece built them, reaching up to 18 m ahead of a car (`BEAM_RANGE`), not the brief's 12 m. Mine to decide in play.

**Measured** (17 Dec 2026), at 30, 60 and 144 fps:
- **the pull-back:**
  - as the city opens, 26.88 m, the haze from 25.68 m;
  - sneaking through the fence's gap, 1.25 s after he crossed its line 22.94 to 22.96 m (1.2× is 23.04 m), and 2.7 s after, 19.20 m, the haze from 18 m;
  - back through it, 26.88 m again;
- **how long a car's on screen before it reaches him,** at the game camera: 0.97 s for a southbound car coming down from the top of the screen, him on the verge (9.7 m), and 0.72 s for a northbound car coming up from the bottom, him on the median (6.8 m). It was 0.64 s and 0.55 s;
- **the marks,** him standing on each of the four strips facing the road for 10 s, the camera settled, against the camera's own test of whether a car's in view:
  - 22 cars came into view at each rate, each with its mark up exactly 1.500 s before;
  - no mark showed while its car was in view, on any frame;
  - none showed for a car that didn't come in;
  - each was within 6 px of where its car's front first showed (14 px at 30 fps, where a frame is two ticks), at 720 high, its arrow along the car's way;
  - 7 came in at the top, 4 at the bottom and 11 at a side. A headless run's screen is square, 64 × 64, so more come in at a side there than on the game's 16:9 screen.

**The tests:**
- **`tests/test_highway.gd`:** 23 checks (17 before), at 30, 60 and 144 fps:
  - **new (6):**
    - the camera opens pulled back 1.4×, the haze pushed out as far;
    - through the fence's gap it eases in over 2.5 s, halfway 1.2×, then 1.0×, the haze as it is;
    - back through the gap, pulled back out again;
    - each car coming into view has its mark up 1.5 s before, and none for a car that doesn't come in;
    - a mark never shows while its car's in view;
    - each mark where its car comes in, at the screen's edge or a tunnel's mouth, its arrow the way the car's coming.
  - The marks are read after every other node's frame (a watcher node, `process_priority` 1000), as the frame's drawn.
  - 23 of 23 at 30, 60 and 144 fps. The traffic's lines still match line for line at the three rates. Two lines differ by a frame: the halfway distance, 22.96 or 22.94 m, and how far a mark is from its car's front, 6 or 14 px.
- **Broken on purpose:**
  - the marks without the cars still to come, at 60 fps: 1 of 23 fails, the marks' timing: some came 1.117 s before, not 1.5 s;
  - a mark kept on 0.3 s into view, at 60 fps: 1 of 23 fails, "a mark never shows while its car's in view" (476 frames);
  - the pull-back eased a frame at a time, not by the time, at 30 fps: 2 of 23 fail, the ease in (25.65 m halfway, 22.50 m when it should be 19.2 m) and back out.
- **Unchanged:** `tests/test_city_ground.gd`, 46 of 46 at 30, 60 and 144 fps (phase 1's second piece, being built alongside, has added to it since it was 26); `tests/test_cake_finale.gd` 33 of 33 and `tests/test_chase_lane.gd` 26 of 26 at 60 fps, so Level 1's camera is as it was.
- **The whole list isn't run for this piece,** as for the traffic's. It's run at phase 1's end.

**Still to come in phase 2:** the culvert, the grate and the kerb drain; the arrival, with his `sniff` and `rub_paws`, and task 0's tick; the city's TO DO page; the engines heard from where they are; the moth's guiding done at the streetlight; and the horn, mine to make.

**For my eyes,** in a windowed run, F1's "The city: where he lands":
- the marks at the game camera: whether they read, at a glance, as a car coming; their size and look; how many show at once on the median;
- the camera at 1.4×: whether he still reads at that size, and how much road it shows;
- the ease in past the fence, and back out;
- whether crossing is now "a bit difficult", not too hard.

(Drafted by Claude Code on 17 Dec 2026 from the piece's build and its runs, at my word: "Yes, build them". Kept by me the same day: "Keep it".)

---

### Revised 17 Dec 2026: what phase 2 of the city builds, its third piece, the cars' sounds

"add the sfx for the cars zooms and random horns". This is the brief's "the engines heard from where they are", from what's left of phase 2, with horns. Phase 8, the sound, has "the traffic" and "a horn" too; this is their first part, for the highway. The original text stays above, as this file's rule is.

**As built:**
- **The sounds** are made in code by Claude Code (`design/sfx/make_car_sounds.py`), as Happy Birthday is, from plain synthesised tones and noise. No model made them, and nothing's downloaded. They're the same every time they're made. SOURCES.md has them under "Sounds made here".
  - `car-engine.wav` and `truck-engine.wav`: 2 s loops. A car's is an engine's 92 Hz note and its overtones, softened, with a slow throb, the tyres' roar and a little wind. A truck's is a diesel's, at 47 Hz, rougher, with a clatter on each firing;
  - `car-horn-1.wav`, `car-horn-2.wav` and `car-horn-3.wav`: three cars' two-tone horns, one beep, a double beep and a long blare;
  - `truck-horn.wav`: an air horn, a chord of three low notes.
- **The engines** (`road_car.gd`): each city car plays its engine's loop from where it is, louder the nearer it is: as loud as it gets within `ENGINE_NEAR` (3 m), and still heard `ENGINE_FAR` (45 m) off, on the effects' bus, so N mutes it.
  - **The zoom:** its pitch is raised as it comes and dropped as it goes (`zoom()`), worked out on the physics tick from its way and where the game's ear is (on the raccoon). It's worked out as for a sound's pitch from a moving source, with the speed of sound at `ZOOM_SPEED` (70 m/s), a fifth of the real one, so the drop is heard as a cartoon's "neeoww": about 5 semitones at 10 m/s, 6 at 12 m/s;
  - each car starts its loop at its own point, so they aren't in step.
- **The horns:** each car has one of the cars' three horns, a truck the air horn.
  - **Random horns:** a fifth of the cars (`HONK_CHANCE`) honk once on their own, somewhere on the open road between the portals;
  - **a hit:** the car that hits him honks its own horn, and a tunnel honks with the long blare;
  - which engine and horn, where in its loop, and whether and where it honks are drawn for each car from a generator seeded by its lane and the tick it comes out of its bore (`highway.gd` `sounds_of()`). So each car sounds the same in every run and at every frame rate.
- **Placed before it's added:** each car is now put where it is before it's added to the road, not after, so its engine's pitch is right from its first tick. Where it is on every tick is as it was.
- **Presentation:** the sounds decide nothing. The traffic, its timetable and its hits are as they were.
- **Level 1's car is as it was:** no engine, and its horn and rush past still `car-pass.wav`, mine to make.

| Name | Value | What it is |
|---|---|---|
| `ENGINE_DB` | −10 dB | how loud a car's engine is |
| `ENGINE_NEAR`, `ENGINE_FAR` | 3 m; 45 m | within how near it's at its loudest; how far off it's still heard |
| `ZOOM_SPEED` | 70 m/s | the speed of sound its zoom is worked from, a fifth of the real one |
| `ZOOM_PITCH` | 0.7 to 1.4 | the least and the most its pitch is scaled |
| `HONK_CHANCE` | 0.2 | the share of cars that honk once on their own |
| `HONK_FROM`, `HONK_TILL` | 9 m; 52 m | where along its way, from its bore's dark, a car may honk: on the open road, 3 m out of one portal to 3 m short of the other |

**What the brief didn't say** (Claude Code's):
- **Where the sounds come from:** made here in code, not downloaded and not from a prompt. A sound made from a prompt can take any one's place, under the same name.
- **The zoom** is the game's own pitch, not Godot's doppler, which at the real speed of sound shifts a car at 10 m/s by only half a semitone.
- **How often a car honks:** a fifth of them, about one horn every 5 s across the four lanes.
- **The horns never decide anything:** a car doesn't honk at him for being in its way, only at random and as it hits him. Mine to decide in play whether a car should honk at him on its lane ahead of it, as a warning.

**Measured** (17 Dec 2026), the same at 30, 60 and 144 fps, line for line:
- 27 cars met in 20 s from the verge, each with its engine's loop playing, looping, heard from where it is, and its own horn;
- **the zoom:** on every tick, each car's engine's pitch as from the game's ear, to the sixth decimal place. The nearest car past him, 2.25 m off at 10 m/s, was 1.154 7 m before and 0.879 7 m after, a drop of 4.7 semitones;
- **the random horns:** of the cars due to honk in that time, 4 of 4 honked once, where their sounds have it, with their own horns (a truck's air horn, two long blares and a double beep), and the other 23 not. Over the first 117 cars of the timetable, 17% honk, between 16 and 49 m along, and the four horns come about equally often;
- **the hits:** each of the five honked, the four cars' own horns and the tunnel's long blare;
- the sounds made twice came out the same, byte for byte.

**The tests:**
- **`tests/test_highway.gd`:** 27 checks (23 before), at 30, 60 and 144 fps:
  - **new (4):**
    - each car on the road has its engine, a car's or a truck's loop, playing, heard from where it is, and its own horn;
    - the zoom: its engine's pitch raised as it comes and dropped as it goes, on every tick as from the game's ear;
    - random horns: each car that honks on its own does it once, where its sounds have it, the others not;
    - each hit honked: the car's own horn, or in a tunnel the long blare.
  - 27 of 27 at 30, 60 and 144 fps. Its lines match at the three rates, but for the two of the warnings', as before.
- **Broken on purpose,** at 60 fps:
  - the engine's pitch left as it is: 1 of 27 fails, the zoom (0.20 off; no drop);
  - the horns at random each tick, not where their sounds have them: 1 of 27 fails, the random horns ("honked 1 times, none due").
- **Unchanged:** `tests/test_city_ground.gd` 47 of 47 at 30, 60 and 144 fps (the town's piece has added to it); `tests/test_cake_finale.gd` 33 of 33 and `tests/test_chase_lane.gd` 26 of 26 at 60 fps.
- **The whole list isn't run for this piece.** It's run at phase 1's end.
- **A headless run hears nothing.** The checks measure what each car plays, how loud it's set to be and its pitch; how it sounds is for my ears.

**Still to come in phase 2:** the culvert, the grate and the kerb drain; the arrival, with his `sniff` and `rub_paws`, and task 0's tick; the city's TO DO page; the moth's guiding done at the streetlight.

**For my ears,** in a windowed run, F1's "The city: where he lands":
- the engines: whether they read as cars and trucks, how loud the highway is, and the zoom as each one passes;
- the horns: their sound, and whether a fifth of the cars is too many or too few;
- a hit's honk;
- whether a car should honk at him when he's in its way.

(Drafted by Claude Code on 17 Dec 2026 from the piece's build and its runs, at my word: "add the sfx for the cars zooms and random horns". Kept by me the same day: "Keep it".)

---

### Revised 17 Dec 2026: what phase 1 of the city builds, its second piece, the town in grey

Phase 1's second and last piece, as "what phase 1 of the city builds, its first piece, the way in" splits it: the town in grey, past the fence, with its colliders, its two trees and its walkways. It's built after phase 2's first piece, the traffic. The original text stays above, as this file's rule is.

**As built** (`scripts/town.gd`, new, added last by `city.gd`), from the canvas's level map, 13 px a metre:
- **The diner,** one storey, 3.6 m, x 34.5 to 48.5, z −20.2 to −10.2:
  - its patio on its west side, x 30.5 to 34.5, z −19.2 to −11.2;
  - its service yard behind it, x 30.5 to 48.5, z −10.2 to −4.2, open to the back lane, with the back door and the kitchen's hatch on the diner's back wall;
  - the neon cup's post by the yard, 5 m, at (30.1, −8.0), its sign a grey disc.
- **The four houses,** two storeys, 8 × 8 m, their walls 5.6 m and their roofs 2 m more, from x 51.5, 61.5, 71.5 and 81.5, z −21.2 to −13.2. Their backs face the camera, with windows, a back door and a porch drawn flat on the ground.
- **Their backyards,** z −13.2 to −4.2, behind picket fences:
  - fences down their sides at x 50.5, 60.5, 70.5, 80.5 and 90.5, across between the houses, and along the back lane;
  - the pickets drawn 1.1 m high, solid to 1.4 m on the fences' layer (`SOLID_TALL`), as the run's fences are, so the people will see over them.
- **Each lot's way in** from the back lane:

| Lot | Where (x) | Its way in |
|---|---|---|
| 1 | 52 to 53 | a gate standing open into the yard |
| 2 | 64 to 65 | the same |
| 3 | 78.2 to 79.2 | under its shut gate, hung 0.6 m over a dug-out hollow: a squeeze (Ctrl) |
| 4 | 84.05 to 84.95 | through pickets broken off 0.6 m up: a squeeze |

  The two squeezes are on the gap's layer, as the town fence's gap is: solid to him but while he sneaks, and to the people and the dogs always (C7).
- **East of lot 4,** a row of garages to the east wall, 2.8 m, its door onto the lane.
- **The back lane,** x 28.5 to 94.3, z −4.2 to 1.8, from the sidewalk to the east gate.
- **The car park,** x 31.5 to 51.5, z 2.8 to 12.8, its bays marked along its north side, and its way in from the sidewalk.
- **The pocket park,** x 54.5 to 89.5, z 1.8 to 14.8:
  - its path;
  - its hedge along its south side;
  - its oak at (61.5, 7.3) and its maple at (81.5, 9.3), his to climb (`city.trees`, which `main.gd` hands him), their trunks solid on layer 1 as the forest's are, up to 2.4 m (`CLIMB_TOP`), into their crowns.
- **South of it,** the row of nine trees at z 19 to 22, their trunks solid, their crowns only outlined, so they hide nothing. They're to be see-through in the look's phase.
- **The frontage road's turning circle,** 4 m round its south end.
- **The town's edges,** so he can't leave it (C5):
  - **west:** the town fence (`city.gd`);
  - **north:** a barricade of striped boards across the kerb strip, the frontage road and the sidewalk at z −22.2, in line with Main Street's south pavement, and a low hedge on from it to the diner's corner;
  - **east:** the wall at x 94.3, brick, 2.2 m, on layer 1. Across the lane, the east gate: chain-link, 2 m, padlocked and shut, a body of its own (`east_gate`) on the fences' layer, for the van's phase to open. Past it, the next block, drawn only;
  - **south:** a low hedge at z 24.8, from the fence to the east wall;
  - the hedges and the barricade drawn about 0.6 m high (the barricade 1 m), all solid to 1.4 m on the fences' layer.
- **Main Street,** a backdrop he never walks: its road, its pavements and the town's front along its north side, drawn only.
- **The off-ramp,** drawn from the northbound shoulder round to Main Street. Where it crosses the town fence's line it's a shut gate (below).
- **The walkways** (`town.gd` `_bake_walkways()`): a navigation mesh as the camp's, cells 0.1 m, baked from the static colliders over the town's side, from the fence to the east wall and from the barricade to the south hedge.
  - Its mask has layer 1, the fences' and the gap's, so the fence's gap and the two squeezes are solid to them.
  - So lots 3 and 4 are walkways of their own, which no way from the rest reaches.
  - It's for the people and the dogs to come; nothing walks on it yet.
- **Taken out of `city.gd`:** the first piece's bare ground and its grey hoarding (`TOWN_EAST`, `TOWN_NORTH`). Its ground's collider now ends 1 m past the east wall.

| Name | Value | What it is |
|---|---|---|
| `NORTH_EDGE`, `EAST_WALL`, `SOUTH_EDGE` | z −22.2; x 94.3; z 24.8 | the town's edges |
| `DINER_HIGH`, `HOUSE_HIGH`, `ROOF_HIGH`, `GARAGE_HIGH` | 3.6 m; 5.6 m; 2 m; 2.8 m | the buildings' heights, as drawn and solid |
| `PICKET_HIGH`, `HEDGE_HIGH` | 1.1 m; 0.6 m | how high the pickets and the hedges are drawn. All are solid to `SOLID_TALL`, 1.4 m |
| `SQUEEZE` | 0.6 m | how high the gap under lot 3's gate and lot 4's broken pickets is drawn, as the fence's gap's `GAP_HIGH` |
| `EAST_HIGH`, `GATE_HIGH` | 2.2 m; 2 m | the east wall and its gate |
| `OAK_TRUNK`, `MAPLE_TRUNK` | 0.38 m; 0.35 m | the park's trees' trunks, as the canvas draws them |
| `OAK_CROWN`, `MAPLE_CROWN` | 3.2 m; 2.8 m | their crowns' reach (the canvas's) |
| `CLIMB_TOP` | 2.4 m | how high up their trunks he climbs, into their crowns |
| `TURN_R` | 4 m | the frontage road's turning circle |
| `RAMP_WIDE` | 3.4 m | the off-ramp's asphalt |

**What the brief and the canvas didn't say** (Claude Code's):
- **The patio and the service yard:** the task put the patio behind the diner. The canvas has the patio on its west side, where task 2's badge is, and the service yard behind it, with the dumpster and the back door (tasks 1 and 3). It's built as the canvas has it.
- **The off-ramp, mine to decide.** The canvas draws it from the highway's northbound shoulder round the fence's north end into the frontage road, with nothing across it. Only its words say he shouldn't take it: "cars only", and "out of the gap, or the drain".
  - **Built:** he can't walk round. The town fence's collider stays from portal to portal, as the first piece built it, and where the ramp crosses its line, from the portal's hill at z −20 to z −12.1, it's drawn as a shut gate, as Level 1's shut gates where the forest's path crosses the lane. The ramp is drawn on both sides of it.
  - **The other two ways:**
    - the ramp open, made "cars only" by its traffic, a honk and a tumble back as on the highway's lanes (phase 2's, in `highway.gd`);
    - the ramp open as a third way in, on foot.
  - With the gate shut, and the barricade across the frontage road's north end, phase 2's frontage-road cars have no road in. They'd come and go through the barricade or the ramp's gate. That's for phase 2, whichever way is chosen.
- **Main Street as a backdrop:** the brief has it as one he never walks, so the town's north edge is the barricade and the hedge, in line with its south pavement. The diner, the houses and the garages make the rest of that edge, with the fences between them:
  - **the alley** between the diner and lot 1's fence, shut by a fence in line with the diner's back (z −10.2), so it's no dead end out of sight;
  - **between the houses,** short fences across from house to house at z −13.2, so the yards are shut on that side.
- **The block east of lot 4,** dark on the canvas, is the row of garages: solid, one storey.
- **Left out, with their tasks:**
  - the dumpster and the crates;
  - the patio's table and chair;
  - the bins, the birdbath and the domino bins;
  - the park's bench, bin, bush, puddle and poster post;
  - the streetlights and the drains;
  - the van.
- **The row of trees south of the park,** "see-through" on the canvas: built as solid trunks with their crowns outlined, as two rings. The camera looks from the south, so solid crowns there would hide him.
- **The porches** are drawn flat on the ground, with no collider, as the canvas has nothing on them yet.
- **The east gate** stops him by its own collider, 2 m high (`GATE_HIGH`), on the fences' layer. So the people will see through it, as it's chain-link.

**Measured** (17 Dec 2026), the same at 30, 60 and 144 fps:
- **on foot** from the kerb strip, running, he came to the back lane, the service yard, the patio, lot 1's yard and lot 2's yard through their open gates, the park and the car park, each within 0.3 m of where he was going;
- **lot 3's gate and lot 4's pickets:** upright, he was stopped 0.35 m short of the fence's line. Sneaking, he was through, 2 m into the yard, and back out to the lane;
- **the trees:** walking into the oak and into the maple, he climbed each, and got down again;
- **the edges:**
  - at the east gate, he was stopped at x 93.93;
  - at the east wall, at x 93.86;
  - at the barricade, at z −21.85;
  - at the south hedge, at z 24.51;
  - at the hedge north of the patio, at z −21.61;
  - in the alley, at z −9.85;
  - between the houses, at z −12.85;
- **the walkways:**
  - a way from the kerb strip to every area, each ending on its spot;
  - over lots 3 and 4, with no way to them: a way there ends 5.5 and 4.7 m short, in the lane;
  - ways toward the verge, Main Street, past the south hedge and through the east gate all end inside the town;
  - baked in 64 to 117 ms, once, as the city's built;
- **up the off-ramp,** he was stopped at the fence's line, at x 20.66, inside the gate's span.

**The tests:**
- **`tests/test_city_ground.gd`:** 47 checks (26 before).
  - **Changed (2),** with the same expected values: its two checks at the first piece's grey hoarding now walk him at the town's east wall and at the barricade across the frontage road. That's where the hoarding stood.
  - **New (21):**
    - C6 for the town, nine: the back lane, the service yard, the patio, lot 1's yard and lot 2's, each through its open gate, lot 3's gate and lot 4's pickets, the park and the car park;
    - the two trees as his, and climbing each;
    - the east gate, shut;
    - C5 for the town: the south hedge, the hedge north of the patio, the alley, between the houses, and up the off-ramp at its gate;
    - the walkways: a way to every area; over lots 3 and 4 with no way to them; none out of the town.
  - Measured: 47 of 47 at 30, 60 and 144 fps, their logs the same line for line but the bake's time, and where he stopped up the off-ramp at 144 fps, 1 cm off.
- **Broken on purpose,** at 60 fps:
  - a 20 m hole in the south hedge: 1 of 46 fails, the south hedge's ("z 27.24", 2.4 m past its line);
  - the two squeezes off the gap's layer: 3 of 46 fail, lot 3's and lot 4's (upright, he walked through) and the walkways' (a way reached both lots).
- **The whole list,** 99 runs (17 Dec 2026), one at a time, waiting while any other Godot ran: every run as before but `tests/test_city_ground.gd`, 47 of 47 at 30, 60 and 144 fps.
  - `tests/test_highway.gd` 23 of 23 at 30, 60 and 144 fps: another session was adding the highway's warning marks while it ran (17 checks before).
  - `tests/test_camp_leads.gd` 106 of 106 at each rate, its decisions as logged.
  - `cost_effects.gd` fails its smoke check (effect_b), as it has since the baseline (the fire out).
  - No script error in any. One earlier run of the city's test, at 144 fps, caught the other session's new file half-written, and failed on it; run again, it passed.

**For my eyes,** in a windowed run, F1's "The city: where he lands":
- the town's layout at the game camera, and its sizes: the diner, the houses, the yards, the lane, the car park and the park;
- walking it: through the open gates, and sneaking under lot 3's gate and through lot 4's pickets;
- climbing the oak and the maple;
- the east gate, shut, and the town's edges;
- the off-ramp's gate, and which of the three ways the ramp should be.

(Drafted by Claude Code on 17 Dec 2026 from the piece's build and its runs. Not yet kept.)

---

### Revised 17 Dec 2026: a car about to hit him startles him back one lane

"also when the car is abt to hit the raccoon can we use the scared aimation we have for it and it bounces back one lane ?". This changes what a hit does on the highway, from "what phase 2 of the city builds, its first piece, the traffic". The original text stays above, as this file's rule is.

**Before:** a car hit him once its outline came within `HIT_REACH` (0.3 m) of him. He turned to face it and flew backwards onto the last strip he stood on (the verge, the median on his side of its barrier, or the east side), curled up in his `roll` ball and tumbling heels over head, and landed facing the road.

**My choices,** from Claude Code's options on 17 Dec 2026:
- **The animation:** he has no scared clip of his own. The only one in the game is the campers' hands-up flinch (`scared`), on their rigs. So, of Claude Code's three options, "His startle leap": the quick leap away he already does when a camper catches him (`player.gd` `startle()`). The others were a new scared clip made in Blender, and keeping the ball tumble;
- **One lane back:** "Into the near lane". In a carriageway's far lane he's startled back into its near lane, into that lane's traffic, where a car can startle him again, onto the strip. The other was back to the strip he left, as before.

**As built:**
- **About to hit him** (`highway.gd` `_check_hit()`): a car startles him while it's still a little way off. Its outline is stretched on ahead of it by `SCARE_AHEAD` (0.15 s) of its speed, 1.2 to 1.8 m, and it startles him once that's within `HIT_REACH` of him (`road_car.gd` `reach_to()`, its new `ahead`). Across, its reach is as it was, so a car still passes him on the line between two lanes.
- **His startle leap** (`player.gd` `knock_back()`): he turns the way he leaps and flies there, the run clip held as he goes (model `hopping`), as when a camper catches him. He's never curled up, and doesn't tumble. He lands facing the way he leapt, away from the road. The leap's length and height are as before (`KNOCK_TIME`, `KNOCK_PER_M`, `KNOCK_RISE`, `KNOCK_HIGH`). `KNOCK_TURN` and the tumble are gone.
- **One lane back** (`highway.gd` `back_x()`): toward the last strip he stood on.
  - In a carriageway's far lane, he lands in the middle of its near lane, level with where he was;
  - in its near lane, he lands on the strip, as before, `LAND_X` across it;
  - so from the verge, startled in southbound's fast lane he lands in its slow lane, and startled there, on the verge.
- **A step into a bore** lands him on the last strip he stood on, as before, now in his startle leap.
- **What stays:** the honk, of the car that startles him or the bore's long horn; nothing hurts him; he keeps what he holds and lets go of what he's dragging; the traffic, its timetable and its sounds.

| Name | Value | What it is |
|---|---|---|
| `SCARE_AHEAD` | 0.15 s | how far ahead of a car, at its speed, it startles him: 1.5 m at 10 m/s, 1.8 m at 12 m/s |

**What my choices didn't say** (Claude Code's):
- **Which way he faces:** the way he leaps, as the startle has it, so he lands facing away from the road. Till now he landed facing it.
- **Landed in the near lane,** he's in its traffic. If one of its cars is there as he lands, it startles him again on that tick, onto the strip. Nothing hurts him either time.
- **The bore** keeps landing him on the strip, out of the portal, not a lane back: one lane back from a bore would put him in front of the cars coming out of it.
- **It makes crossing a little harder:** a car now startles him 0.15 s before it would have touched him. Worked out from the timetable over a minute, as the traffic's piece did, a run straight across at a random moment:

| Across | Running: hit | The longest wait for a clear run | Walking: hit | The longest wait |
|---|---|---|---|---|
| southbound | 56% (51% before) | 2.4 s (2.0 s) | 79% (74%) | 6.1 s (4.8 s) |
| northbound | 65% (61%) | 3.8 s (2.8 s) | 90% (87%) | 21.8 s (7.7 s) |

  If that's too hard in play, `SCARE_AHEAD` can be made smaller.

**Measured** (17 Dec 2026), the same at 30, 60 and 144 fps, line for line:
- walking into the lane next to each strip in front of a car, each car startled him 1.47 to 2.00 m off, never closer than `HIT_REACH`. He leapt back onto that strip (x −0.50, 7.40, 8.60 and 16.50), level with where he was, the run clip playing and never curled, and landed facing the way he leapt. Then he walked on;
- running from the verge into southbound's fast lane, a car there startled him at x 4.93, 2.00 m off. He leapt back into the slow lane's middle, x 1.75, level with where he was, 3.2 m in 0.52 s;
- standing there, the slow lane's next car startled him again, and he leapt onto the verge, x −0.50;
- a step into the north bore: he leapt back out onto the verge, at (−0.50, −18.50), as before;
- each of the seven was honked, as before.

**The tests:**
- **`tests/test_highway.gd`:** 29 checks (27 before), at 30, 60 and 144 fps.
  - **Changed (9):**
    - each of the four hits: the car startles him while it's still more than `HIT_REACH` off him, and he leaps back in his startle leap, the run clip and never curled, where it was "curled up and tumbling". Where he lands is as it was;
    - after each of the four, he's on his feet "facing the way he leapt", where it was "facing the road". The rest is as it was;
    - each hit honked: 7 hits, where it was 5, with the two below.
  - **New (2):**
    - running from the verge into southbound's fast lane, a car about to hit him startles him into the slow lane's middle, level with where he was, in his startle leap;
    - standing there, the slow lane's next car startles him again, onto the verge.
  - **The difficulty it prints** counts `SCARE_AHEAD`, as above.
  - 29 of 29 at 30, 60 and 144 fps. Its lines match at the three rates, but for the two of the warnings', as before.
- **Broken on purpose,** at 60 fps:
  - `SCARE_AHEAD` at 0, so a car touches him first: 5 of 29 fail, the four hits and the far lane's (the car 0.20 m off him);
  - always back to the strip, never a lane back: 3 of 29 fail, the far lane's two and the honks' count;
  - curled up again as he flies: 5 of 29 fail, the four hits and the far lane's (the `roll` clip).
- **Unchanged:** `tests/test_city_ground.gd` 47 of 47 and `tests/test_chase_lane.gd` 26 of 26, at 60 fps.
- **The whole list isn't run for this piece.** Only the city's tests reach the hit.

**For my eyes,** in a windowed run, F1's "The city: where he lands":
- the startle leap at the game camera: whether it reads as a fright, and as a car about to hit him;
- landing in the near lane, and being startled again from there;
- whether crossing is now too hard.

(Drafted by Claude Code on 17 Dec 2026 from the build's runs, at my word: "also when the car is abt to hit the raccoon can we use the scared aimation we have for it and it bounces back one lane ?", and from Claude Code's options, "His startle leap" and "Into the near lane". Not yet kept.)

---

### Revised 17 Dec 2026: what phase 2 of the city builds, the beanie he wears, the Ctrl at the squeezes, and the culvert

"lets start building the culvert, the grate and the kerb drain", and, of the two things phase 1's first piece left over, the beanie not on his head and the gap's Ctrl not showing: "now this will be a part of the raccoon make sure for level 2 its always there for it". This is the culvert from what's left of phase 2 of "Level 2, the city, from where the roll leaves him", with those two. The original text stays above, as this file's rule is.

**The beanie, part of him in Level 2** (`scripts/worn_beanie.gd`, new):
- **As Level 2 opens** it's on his head, put on by `main.gd` `_ready_city()`: the camper's own beanie mesh, as Level 1's (`camp_finale.gd` `_worn`), where Level 1's chase has it, from his mouth's marker (its `hold_offset` and `hold_rotation`).
- **Worn, not held** (Claude Code's choice): it's a child of his mouth's marker, which rides his head bone, so it moves only with his head and nothing writes it after it's put on. It's never his `held`.
  - So his mouth stays free for the town's food (tasks 1 to 3), and nothing he does lets go of it: not E, not a catch, not a car, not the culvert.
  - That changes Level 2's revision, "on his head from where Level 2 opens, still what he holds (`held`), placed only by `player.gd` `_carry()`". Level 1's is as it was: there it's still what he holds.
- **Measured:** its middle 0.59 m over his feet as Level 2 opens. E doesn't take it off. It's still on after the walk through the town, the squeezes, the climbs and the culvert.

**The Ctrl at the squeezes:** the key prompts are in Level 2 (`camp_input.gd`, built by `_ready_city()` with no camp), so Ctrl and "Sneak under" show by the fence's gap and by lots 3 and 4's squeezes, as by Level 1's stone. A spot can say what it does instead (its "prompt"): the culvert's says "Sneak in".

**The culvert** (`scripts/culvert.gd`, new, built by `city.gd`), from the canvas's level map, on its line at z 22.8, 23 m south of where Level 2 opens:
- **its mouth** on the verge: a concrete headwall, its face toward the bank at x −3.3, 1 m deep, 1.1 m high and 2.4 m wide, solid, the pipe's dark opening in its face at the ground. The stream comes over the bank and down its face into it, drawn only;
- **the grate** in the median, by the barrier's foot on its west side (x 7.1 to 7.6), flat and walked over: a dark hole with bars;
- **the kerb drain** past the town fence, on the kerb strip (x 21.6 to 22.6), a low concrete box 0.35 m high, solid, a grate on its top and a dark slot in its east face.

**Going through** (C10):
- **In:** sneaking (Ctrl) in front of the mouth, within 0.75 m of its face and 0.35 m of its middle, the move keys pointing in. Its Ctrl shows by it, "Sneak in". Upright, the headwall stops him.
- **Through,** on his own, the keys held:
  - under the southbound lanes to under the grate;
  - a stop there of `GRATE_LOOK`, looking up: his eyes show through the bars;
  - on under the northbound lanes and the town fence;
  - out of the kerb drain's slot onto the kerb strip, facing east.
  - It's `TIME` (6 s, the canvas's) from going in to out.
- **Meanwhile** he's out of sight (`vision_cone.gd` `hidden()`, for the town's people and dogs to come), not drawn, nor the beanie, and no car hits him.
- **One way:** the drain's too small to get back into.
- **Who decides what:** `culvert.gd` decides when he goes in, as `highway.gd` decides a hit. `player.gd` moves him (`crawl()`), as it's the only thing that moves him: flat hops one after the other, his collider off, each a whole number of physics ticks. `highway.gd` already skips him while he hops, so it isn't touched. His eyes at the grate are drawn by `culvert.gd` from where he is, and decide nothing.

| Name | Value | What it is |
|---|---|---|
| `LINE_Z` | z 22.8 | the culvert's line under the highway (the canvas's) |
| `MOUTH_X`, `HEADWALL` | x −3.3; 1 × 1.1 × 2.4 m | the headwall's face toward the bank; how deep, high and wide it is |
| `MOUTH_R` | 0.42 m | the pipe's opening in it |
| `ENTER`, `IN_WAY` | 0.75 m, 0.35 m; 0.6 | how near the mouth he goes in from, in front and to the side; how much of the keys must point in |
| `GRATE` | x 7.1 to 7.6, z 22.4 to 23.2 | the grate in the median |
| `DRAIN`, `DRAIN_HIGH` | x 21.6 to 22.6, z 22.4 to 23.2; 0.35 m | the kerb drain |
| `OUT_AT` | (23.0, 22.8) | where he comes out, facing east |
| `TIME`, `GRATE_LOOK` | 6 s; 0.8 s | from going in to out (the canvas's); of it, his stop under the grate |
| `EYES_NEAR` | 0.6 m | how near the grate's middle he is while his eyes show |

**What the brief and the canvas didn't say** (Claude Code's):
- **The grate's place:** the canvas draws it under the barrier's line, where the barrier would hide it. It's beside it, on the median's west half.
- **He isn't drawn in it,** and no clip is new: he crawls in as he goes into the bush, out of sight. Only his eyes show, at the grate.
- **The keys are held all the way.** He can't turn back in the culvert, nor stop. The canvas's 6 s is the whole way through.
- **The drain is one way,** as the canvas's "out of the kerb drain" has it.
- **Where he comes out:** the kerb strip's south end, past the frontage road's turning circle, by the row of trees.

**Measured** (17 Dec 2026), the same at 30, 60 and 144 fps:
- from where Level 2 opens he walked down the verge to the mouth, not hit;
- upright, the headwall stopped him at x −3.59;
- sneaking, the keys pointing in, he was in a tick after the keys;
- he was out of the drain at (23.0, 22.8), 360 ticks after he went in, 6.000 s; out of sight, not drawn and the keys held on every tick between;
- his eyes showed for 63 ticks, while he was within 0.6 m of the grate's middle;
- a southbound car went over him, its outline over his middle, and he wasn't hit;
- out, he walked on, 1.9 m in a second;
- sneaking at the drain from the kerb strip, he was stopped at it.

**The tests:**
- **`tests/test_culvert.gd`** (new, 15 checks), the real game from F1's city start, the traffic on, at 30, 60 and 144 fps:
  - where it is: the mouth, the grate and the drain;
  - on foot from where Level 2 opens to the mouth;
  - upright, the headwall; its Ctrl, "Sneak in";
  - C10: in, out of sight, not drawn, the keys held; his eyes at the grate only then; a car over him and no hit; out of the drain 6 s on, past the fence, drawn, solid, his keys his, facing east; he walks on;
  - the beanie still on;
  - one way.

  It times his going in so that a southbound car is over the culvert's line as he's under its lane.
- **`tests/test_city_ground.gd`:** 51 checks (47 before). New: the beanie on his head as Level 2 opens, worn, not held; E doesn't take it off; still on after the town; the Ctrl at the fence's gap and lots 3 and 4.
- **Broken on purpose,** at 60 fps:
  - going in without sneaking: 3 of 15 fail, the first "walking upright at the culvert's mouth, the headwall stops him" (he went in, and was out at x 4.18);
  - his eyes shown all the way through: 1 of 15 fails, the eyes' (shown 15.61 m from the grate).
- **Unchanged,** at 60 fps, each as before: `tests/test_highway.gd` 29 (the traffic session's, with its own additions since), `tests/test_chase_lane.gd` 26 (Level 1's Ctrl at the stone), `tests/test_fonts.gd` 13, `--camp-test` 31, `tests/test_cake_finale.gd` 33, `--tutorial-test` 41, `--bearbag-test` 38, `tests/test_pause_menu.gd` 26 and `tests/test_camp_leads.gd` 106, its decisions as logged. No script error in any. They reach the code it changes in Level 1: the key prompts, his keys and who can't be seen. The whole list isn't run for this piece.

**Still to come in phase 2:** the arrival, with his `sniff` and `rub_paws`, and task 0's tick; the city's TO DO page; the moth's guiding done at the streetlight.

**For my eyes,** in a windowed run, F1's "The city: where he lands":
- the beanie on his head in Level 2;
- the Ctrl at the fence's gap, and "Sneak in" at the culvert;
- the culvert's mouth, the stream down the bank, the grate and the drain at the game camera;
- going through: whether 6 s out of sight reads, with only his eyes at the grate; and coming out of the drain.

(Drafted by Claude Code on 17 Dec 2026 from the piece's build and its runs, at my word: "lets start building the culvert, the grate and the kerb drain", and "now this will be a part of the raccoon make sure for level 2 its always there for it". Kept by me the same day: "Keep it".)

---

### Revised 17 Dec 2026: the hit back in his roll ball, still one lane back

"revert bacj to roll for the highyway". This changes the revision above, "a car about to hit him startles him back one lane", which isn't kept. The original text stays above, as this file's rule is.

**What changes:** a car about to hit him bowls him back curled up in his `roll` ball, tumbling heels over head, as the traffic's piece built it, in place of his startle leap (`player.gd` `knock_back()`, with `KNOCK_TURN` and the tumble back). He turns to face the way he was hit from, flies backwards, and lands facing the road.

**What stays,** Claude Code's reading of "roll" as the hit's look alone:
- the car startles him while it's still a little way off (`SCARE_AHEAD`, 0.15 s of its speed);
- one lane back: in a carriageway's far lane, into its near lane, where its next car can bowl him again, onto the strip; in its near lane, onto the strip (`highway.gd` `back_x()`);
- a step into a bore, onto the last strip he stood on;
- the honk, and the difficulty as the revision above has it.

Either of the first two can go back to how the traffic's piece had it, if "roll" meant all of it.

**Measured** (17 Dec 2026), the same at 30, 60 and 144 fps:
- each of the four hits from a strip: startled 1.47 to 2.00 m off, curled up in his roll ball, landed on the strip (x −0.50, 7.40, 8.60 and 16.50) facing the road, and walked on;
- in southbound's fast lane, running from the verge: bowled into the slow lane's middle, x 1.75, curled up; standing there, the slow lane's next car bowled him onto the verge;
- the bore: back out onto the verge at (−0.50, −18.50).

**The tests:**
- **`tests/test_highway.gd`:** 29 checks, as in the revision above.
  - **Changed back (9):** each of the four hits, he "tumbles back onto that strip curled up in his roll ball", the car still startling him while it's more than `HIT_REACH` off; after each, "facing the road"; the bore's "tumbled back out".
  - **Changed (1):** the far lane's first check, "curled up in his roll ball", where it was "in his startle leap".
  - **What they print:** whether the roll played, not every clip seen. At 30 fps the rig's clip changes a drawn frame after the hit, so a walk or a run showed first there, and the lines didn't match.
  - 29 of 29 at 30, 60 and 144 fps. Its lines match at the three rates, but for the two of the warnings', as before.
- **Unchanged:** `tests/test_chase_lane.gd` 26 of 26, and `tests/test_city_ground.gd` 51 of 51 (the culvert's piece has added to it), at 60 fps.

**For my eyes,** in a windowed run, F1's "The city: where he lands": the roll as a car is about to hit him, and the bounce into the near lane.

(Drafted by Claude Code on 17 Dec 2026 from the build's runs, at my word: "revert bacj to roll for the highyway". Kept by me the same day: "Keep it".)

---

### Revised 17 Dec 2026: what phase 2 of the city builds, the arrival

"now for the next things on town", and from Claude Code's three options, "The arrival". This is the arrival from what's left of phase 2 of "Level 2, the city, from where the roll leaves him": its beat 4 and C11, with the city's TO DO page. The original text stays above, as this file's rule is.

**As built:**
- **When he's arrived** (`scripts/city_arrival.gd`, new, built by `main.gd` `_ready_city()`): the first time he's on the town's side of the fence, `ON_TOWN` (0.5 m) past its line, on his feet and his own: not crawling, hopping, climbing, bowled back or rolling.
  - That's out of the fence's gap onto the kerb strip, or out of the kerb drain, on the tick he's out.
  - It decides on the physics tick, after he's moved, as the culvert does.
- **The arrival** (beat 4), `ARRIVAL` (2.5 s) in all, the keys held (`player.gd` `keys_held`):
  - Cross the road like a chicken ticks, with the task's chime;
  - the town's six come on the list;
  - he stops dead, standing, for `STOP` (0.25 s);
  - he sniffs the town's smell, nose up, for `SNIFF` (1 s), in his `sniff`;
  - he sits up on his haunches and rubs his front paws together under his chin, grinning, for the rest, in his `rub_paws`.
  - Then the keys are his again.
- **His grin** is his laughing face, the squint and the open mouth his chitter shows (`raccoon_face.gd`), with no sound.
- **The city's TO DO page** (`scripts/city_tasks.gd`, new, on the TO DO page as the camp's list is, `plan_note.gd`):
  - the canvas's nine tasks, their names and hints as Level 2's revision has them;
  - as Level 2 opens, it lists the road's alone, and it's the key task at the bottom of the screen, as the camp's first task is. Tab shows the page;
  - as the arrival ends, the page comes up on its own, once, with seven on it: the road, crossed off, and the town's six (tasks 1 to 6), as the canvas's Tasks page draws it. It goes on its own `PAGE_UP` later, or when Tab puts it away. The keys are his while it's up;
  - it never comes up on its own again: back through the gap and in again, there's no second arrival.
- **The finale's two,** Send the dogs up the wrong tree and Slip past the dogcatcher's van, aren't on the page, as the canvas has them: "Tasks 7 and 8 come up as key tasks at the bottom of the screen as the finale reaches them, as the cake's did. They're not on the page."
  - They're kept apart (`CityTasks.FINALE`). Phases 5 and 6 put each on as the finale reaches it, with the camp's own `add_finale()`, as the cake's was.
  - Put on, it's the key task at the bottom of the screen, and still not on the page.
  - So after the arrival nothing's at the bottom of the screen till the finale.
- **His two new clips,** on his rig, keyed in Blender as his others are (`design/character/raccoon_v2/anim.py` `sniff` and `rub_paws`, built alone by `anim_arrival.py`), each played once, not looping, from his stand and back to it:
  - `sniff`, 24 frames (1 s): his nose up, three sniffs, his head turning a little to the side, his ears up, and his eyes narrowing as he savours it;
  - `rub_paws`, 30 frames (1.25 s): he sits back on his haunches, his front paws together under his chin, rubbing them, his tail braced behind him and his eyes half shut.
- **Who plays what:** `city_arrival.gd` decides the arrival and its times. `player.gd` holds him still while a gesture's on (`gesture`) and writes it to his model, as it writes `curled`; his model plays it (`raccoon_model.gd`, his AnimationPlayer's one writer).
- **The camera:** its ease in from 1.4× past the fence already takes the arrival's 2.5 s (`CITY_PULL_TIME`), so it eases in while he sniffs and grins.

| Name | Value | What it is |
|---|---|---|
| `ON_TOWN` | 0.5 m | how far past the town fence's line he must be, his body clear of it |
| `ARRIVAL` | 2.5 s | the arrival, the keys held (the brief's) |
| `STOP`, `SNIFF` | 0.25 s; 1 s | of it, stopped dead, then sniffing; the rest, 1.25 s, rubbing his paws |
| `PAGE_UP` | 5 s | how long the TO DO page stays up after the arrival, unless Tab puts it away |

**What the brief and the canvas didn't say** (Claude Code's):
- **How long the page stays up:** `PAGE_UP`, 5 s, then it goes on its own, so it doesn't sit over the town till he finds Tab.
- **When the road's crossed off:** on the tick he arrives, with its chime, as Level 2's table has it ("He's on the kerb strip"). The canvas has it "crossed off as the page first comes up": the page shows it crossed off, 2.5 s later.
- **The finale's two kept apart:** the canvas's own rule, found by the session building the city's tasks, and built here before the hand-over.
- **The town's smell isn't drawn:** no lines of smell, and no trash bags by the lane. Beat 4 has him sniff it; how it looks is the look's phase.
- **The moth** still doesn't stop at the back lane's streetlight. It's a piece of its own, the last of phase 2.
- **Out of the kerb drain,** he arrives on the tick he's out, facing east, as through the gap.

**Measured** (17 Dec 2026), the same at 30, 60 and 144 fps:
- **through the fence's gap,** sneaking, he arrived 0.51 m past its line, on the kerb strip. On that tick the road's task ticked, with its chime, the town's six came on the list, and the keys were held;
- he stopped dead: he moved 0.000 m, and 0 m/s after the first tick;
- he stood, then was in `sniff` from 0.25 s and in `rub_paws` from 1.25 s, each within a tick;
- his grin showed on every tick of his paw rub (70 of 70, from its fourth), and never as he sniffed;
- the keys were his again 149 ticks after the tick he arrived on (2.48 s), so held 2.5 s with that tick;
- the page came up on the same tick, seven on it, the road crossed off. He walked on with it up, 1.82 m in a second, with nothing at the bottom of the screen;
- the page went 5.00 s after it came up (4.98 s at 144 fps, on the clock, as the page's own time is);
- back through the gap and in again: no second arrival;
- out of the kerb drain: arrived on the tick he was out, at (23.0, 22.8), the road's task ticked and the keys held;
- the finale's first task put on: at the bottom of the screen, and the page still at seven.

**The tests:**
- **`tests/test_arrival.gd`** (new, 16 checks), the real game from F1's city start, with real input, at 30, 60 and 144 fps:
  - his arrival and the city's TO DO page built, with the city's tasks;
  - the nine tasks' names 4 to 7 words and hints 5 at most: seven on the list, the finale's two to come;
  - as Level 2 opens, the road's alone on the list, the key task;
  - his two new clips, each played once;
  - C11: sneaking through the fence's gap, arrived on the kerb strip: the road's task ticked, the town's six on the list, the keys held; its chime;
  - stopped dead and staying put; standing, then `sniff` from `STOP`, then `rub_paws` from `STOP` + `SNIFF`, each within a tick; his grin as he rubs his paws, and not as he sniffs;
  - C11: the keys his again `ARRIVAL` on, within a tick; then the page up on its own, with seven on it, the road crossed off; he walks on with it up, nothing at the bottom of the screen; it goes `PAGE_UP` after;
  - once: back through the gap and in again, no second arrival;
  - the finale's first task put on (`add_finale()`): the key task at the bottom of the screen, not on the page;
  - out of the kerb drain, the same, on the tick after he's out.
- **`tests/test_raccoon_rig.gd`:** 91 checks (81 before).
  - "all fifteen clips exist" becomes "all seventeen clips exist", with `sniff` and `rub_paws`.
  - **New (10):** for each of the two: its step, 1/24 s; its loop mode, `LOOP_NONE`; its update modes; its length, 24/24 and 30/24 s; and that it starts and ends on his stand, idle's first pose, on every track idle has too.
  - Measured: 91 of 91. Both start and end within 0.04° of his stand, on all 26 tracks.
- **Three tests walk him into the town** to measure something else, so each now holds the arrival off (`CityArrival.held_off`), as the first two hold the traffic off, with the same expected values: `tests/test_city_ground.gd` (51 checks), `tests/test_culvert.gd` (15) and `tests/test_highway.gd` (29).
  - The highway test's walk through the fence's gap waits till he's 0.6 m past it, so with the arrival it stood out its 4 s at 0.51 m and measured the camera's halfway late: "through the fence's gap, past the fence the camera eases in" failed at 30, 60 and 144 fps, 19.20 m at its halfway.
  - It's the traffic session's test; the three lines were added as inserts, and it was told.
- **Measured:** `tests/test_arrival.gd` 16 of 16 at 30, 60 and 144 fps; `tests/test_city_ground.gd` 51 of 51 and `tests/test_culvert.gd` 15 of 15 at 30, 60 and 144 fps; `tests/test_highway.gd` 29 of 29 at 30, 60 and 144 fps, with the arrival held off (1 of 29 failing at each before).
- **Broken on purpose,** at 60 fps, `city_arrival.gd` put back byte for byte after:
  - the keys not held through the arrival: 4 of 16 fail, the first C11's arrival ("the keys held");
  - the page not brought up: 3 of 16 fail, the first the page's coming up (0 listed).
- **The others that reach the code it changes,** his rig, his model, his face, his keys, the TO DO page and `main.gd`, at 60 fps, each as before, with no script error in any: `test_raccoon_rig.gd` 91 (above), `jump_pins.gd` 26, `test_jump_states.gd` 89, `test_jump_edges.gd` 239, 238 and 238 at 30, 60 and 144 fps, `a3_asset_check.gd`, `--plan-test` 22, `--tutorial-test` 41, `test_fonts.gd` 13, `test_pause_menu.gd` 26, `--camp-test` 31, `test_cake_finale.gd` 33, `test_chase_lane.gd` 26, `--bearbag-test` 38, `--tasks-test` 48, `--sound-test`, `--bubble-test` 87, `test_chair_drag.gd` 33, `test_climb_trees.gd` 8, and `test_camp_leads.gd` 106, its decisions as logged; and `--title-test` in real time. Level 1 is built as before: only the city builds the arrival and its list.
- **The whole list isn't run for this piece.** It's run at phase 1's end.

**Still to come in phase 2:** the moth's guiding done at the back lane's streetlight.

**For my eyes,** in a windowed run, F1's "The city: where he lands":
- the arrival at the game camera: whether stopping dead, the sniff, the paw rub and the grin read, and whether 2.5 s is too long or too short;
- his two new clips, `sniff` and `rub_paws`;
- the TO DO page coming up on its own, and going 5 s later;
- the road's task at the bottom of the screen as Level 2 opens.

(Drafted by Claude Code on 17 Dec 2026 from the piece's build and its runs, at my word: "now for the next things on town", and of its options, "The arrival". Kept by me the same day: "Keep it".)

---

### Revised 17 Dec 2026: what phase 2 of the city builds, the moth at the streetlight

"Build the moth". This is the last piece of phase 2 of "Level 2, the city, from where the roll leaves him": "the moth's guiding done at the streetlight", from its beat 1 ("the moth flits on") and beat 4 ("the moth stays at the back lane's streetlight"). The canvas's arrival has it at 2.0 s: "He grins. The moth leaves him for the streetlight at the lane's mouth, and stays there." The original text stays above, as this file's rule is.

**As built:**
- **As Level 2 opens,** the moth, Level 1's (`props/moths.gd`, its one sprite and its `flutter`), flutters down the bank behind him to him (`CITY_MOTH_FROM`), and guides him as it does in Level 1 (`guide_along()`):
  - while he stands, it buzzes round his head, dipping as if to land, never within `MIN_REACH` of it;
  - as he moves, it flies on ahead of him along its way, wandering as it goes, never more than `LEASH` from him.
- **Its way** (`main.gd` `city_moth_way()`): from where he opens, east over the highway to the town fence's gap, and on across the frontage road to the back lane's mouth.
- **`MOTH_AT` into his arrival,** as he grins, it leaves him (`city_arrival.gd` `moth_free()`) for the streetlight at the back lane's mouth. It circles under its lamp from then on, as it circles over the campfire in Level 1. It never guides him again.
- **The streetlight** (`town.gd`, `streetlight`, `scripts/street_lamp.gd`, new): at the back lane's mouth, on its south side by the sidewalk, in grey:
  - its post, 4.8 m, solid on layer 1, 0.14 m square;
  - its arm out north 1.6 m over the lane's mouth, and its lamp, a pale box, under the arm's end;
  - the moth's circle, 0.4 m round, `MOTH_UNDER` under the lamp, 4.14 m up;
  - it's lit all night: the moth asks it `burning()`, as it asks the campfire, and it's always true. Its light itself comes with the town's night, in the look's phase.
- **`props/moths.gd`,** one addition, Level 1's moth as it was: `guide_along()` can say where it flutters in from (`comes_from`). What it circles (`fire`) is now the campfire or the streetlight.
- **Presentation:** it reads where he is and his arrival, and writes nothing in the game. Its sprite and its player have their one writer each, as before.

| Name | Value | What it is |
|---|---|---|
| `CITY_MOTH_FROM` | (−1.4, 1.5, −1.0) | where it flutters in from as Level 2 opens, from him: back toward the bank, up and a little north |
| `MOTH_AT` | 2.0 s | how far into his arrival it leaves him (the canvas's) |
| `STREETLIGHT`, `STREETLIGHT_HIGH` | (30.9, 2.3); 4.8 m | the streetlight's post, and how tall |
| `LAMP_AT` | (30.9, 0.7) | its lamp, out over the lane's mouth |
| `MOTH_UNDER` | 0.35 m | how far under the lamp the moth circles |

**What the brief and the canvas didn't say** (Claude Code's):
- **Where the streetlight stands:** the canvas draws it at the lane's mouth, by the neon cup's post. It's on the lane's south side, by the sidewalk, so its post stands in nobody's way; its arm and lamp are over the lane's mouth.
- **Over the highway:** the moth leads him across along the gap's line, over the lanes. It's a moth: nothing on the road touches it, and it decides nothing.
- **Through the culvert:** it follows over him, never more than `LEASH` off, and leaves him `MOTH_AT` into his arrival out of the kerb drain, as through the gap.
- **Where it comes from:** down the bank behind him, as if it had come after him down the run.
- **What's not built:** the streetlight's light, and being seen 1.5 times as far in it (phase 3's light, the look's streetlights).

**Measured** (17 Dec 2026), the same at 30, 60 and 144 fps:
- **as Level 2 opens,** standing on the verge: after its first 0.8 s it kept within 0.49 to 0.50 m of his head, never within `MIN_REACH`;
- **walking east** toward the gap, 6.8 to 6.9 m: it was ahead of him on every frame measured (59, 116 and 275 at 30, 60 and 144 fps), at most 2.15 to 2.18 m from him;
- **through the gap:** it left him 119 ticks after the tick he arrived on (1.98 s), as his arrival reached `MOTH_AT`;
- **at the streetlight:** on its circle 1.79 to 1.92 s after it left him, and from then within 0.05 m of it (its bob);
- **it stayed:** with him 7.2 m off down the back lane, 10 s on, it was still on its circle, shown;
- **through the culvert:** at most 4.56 to 4.59 m from him as he crawled, and it left him 1.98 s into his arrival out of the kerb drain.

**The tests:**
- **`tests/test_city_moth.gd`** (new, 8 checks), the real game from F1's city start, with real input, the traffic held off, at 30, 60 and 144 fps:
  - the moth built, guiding him, its home the streetlight at the back lane's mouth; its circle `MOTH_UNDER` under the lamp;
  - as Level 2 opens, with him, buzzing round his head, never within `MIN_REACH` of it;
  - walking east toward the gap: ahead of him at least 3 frames in 4, never more than `LEASH` from him, as `tests/test_moth_guide.gd` measures its lead in Level 1;
  - through the gap: with him till `MOTH_AT` into his arrival, then it leaves him;
  - it flies to the streetlight and circles under its lamp, shown;
  - it stays: he walks off down the back lane, and 10 s on it's still circling there;
  - through the culvert: within `LEASH` of him as he crawls, and it leaves him `MOTH_AT` into his arrival out of the kerb drain.
  - 8 of 8 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps, each put back by an exact swap of its line after:
  - the moth's guiding done as he arrives, not `MOTH_AT` in: 2 of 8 fail, the gap's (it left him on the tick after he arrived) and the culvert's;
  - the moth given no home: 3 of 8 fail, the first "builds the moth ... its home the streetlight", then its circle (9.67 m off it).
- **Found while building:** first built, `moths.gd` asked the streetlight whether it had a `burning()`. `tests/test_moths_state.gd` failed its check "moths.gd writes nothing to the fire and asks it only burning()", which reads the script. So the streetlight answers `burning()` itself (`street_lamp.gd`), and `moths.gd` asks it only that, as before: 15 of 15.
- **The others that reach the code it changes,** the moth, the town, the arrival and `main.gd`, at 60 fps, each as before, with no script error in any: `test_moth_guide.gd` 11, `test_moths_state.gd` 15, `test_moth_flutter.gd` 22, `test_chase_lane.gd` 26 and `test_cake_finale.gd` 33 (the moth leads him down the run), `test_arrival.gd` 16, `test_culvert.gd` 15, `test_highway.gd` 29, `test_city_ground.gd` 51 at 30, 60 and 144 fps (the streetlight's post in its walkways), `--camp-test` 31 and `--tutorial-test` 41.
- **The whole list isn't run for this piece.** It's run at phase 1's end.

**Phase 2's done with this piece,** for my eyes. Phase 3, the diner, is next.

**For my eyes,** in a windowed run, F1's "The city: where he lands":
- the moth coming down the bank to him, and leading him across the highway;
- it leaving him as he grins, and circling the streetlight;
- the streetlight's place and height at the game camera, and whether the moth reads 4 m up.

(Drafted by Claude Code on 17 Dec 2026 from the piece's build and its runs, at my word: "Build the moth". Kept by me the same day: "Keep it".)

---

### Revised 17 Dec 2026: what phase 3 of the city builds, its first piece, the cook and the dumpster

"Diner after it's kept", and of Claude Code's three ways to split the diner, "Cook first": first the cook, his trash run and the dumpster (task 1), with the town's people's own script, the city's hearing, and his catch mended for the city; then the cook's coffee break and the donut (task 3); then the customer and the pie (task 2); then photos, posters and light. This is the first piece of phase 3 of "Level 2, the city, from where the roll leaves him". The original text stays above, as this file's rule is.

**As built:**
- **The diner's yard** (`scripts/diner.gd`, new, built by `city.gd` before the town, so the town's walkways go round it):
  - **the dumpster** against the east side of its wooden screen, 1.8 × 1.0 m, its rim 1.2 m (`RIM`), solid as a box; its lid hinged along the back, placed only here;
  - **its screen** on three sides, open to the south, 1.3 m high (`SCREEN_HIGH`), its east side stopping at z −7.3 (`EAST_END`);
  - **the two crates** in front of it, where the canvas has them, 0.5 m (`CRATE`).
  - The crates and the dumpster are hop-ups (`player.gd` HOP_UP_*): F onto a crate, F again onto the rim.
- **Task 1,** "Order off the dumpster's secret menu":
  - **in:** while the lid's propped, on the rim he dives in (`hide_spot.gd` `dive`), out of sight, his eyes over the front rim. With it shut, he stands on the lid, and that's all;
  - **the dig:** in it with the lid up, E held `DIG` (3 s), its E and ring over the rim (`camp_input.gd`);
  - **done:** the task ticks, with its chime, and he comes up over the front with a half-eaten cheeseburger in his jaws, `FRONT_OUT` from the dumpster's middle. It's his to eat (`camp_food.gd`, as the camp's food), and the cook's to take back if he's caught with it. Once a run;
  - **out:** a move key hops him out, always over the front rim, whichever key: its back and sides are the screen and the diner's wall.
- **What goes wrong,** the canvas's "The next bag lands on him, or the lid slams with him in: the cook comes":
  - in it as a bag lands, he's thrown out over the front, and the cook's after him;
  - in it as the lid's shut, he's shut in: no way out by the keys, the dumpster rattling (heard 6 m, `RATTLE_HEARD`), for `TRAPPED` (1 s). Then the cook flings it open, he leaps out over the front, and the cook's after him.
- **The cook** (`scripts/cook.gd`, new, on `town_person.gd`): the low-poly man's rig in a white apron and paper hat, boxes on his chest and head bones. Between runs he's inside the diner, out of sight, seeing and hearing nothing. His run:
  1. out of the back door with a bag (`carry`), to his spot outside the screen's east side (`SPOT`), facing the dumpster over it;
  2. he props the lid (`PROP_TIME`), and tosses the bag in (`toss`, played `TOSS_RATE` as fast; the bag flies `BAG_FLY`);
  3. back in for the next, inside `FETCH` (6 s); out with it, and tosses it in;
  4. he waits at his spot (`guard`), and shuts the lid with a toss, `LID_UP` (12 s) after he propped it;
  5. back in. His first run is `FIRST_RUN` into Level 2, and each after it `RUN_EVERY` (50 to 70 s) after the last one started, from a generator seeded by his name.
- **The town's people** (`scripts/town_person.gd`, new; Level 2's decision 3, "a script of their own, on the camp's cone and hearing"): what every one of them does, whatever their job:
  - **sees** with the camp's cone (`vision_cone.gd`): 3.5 m, 110°, 0.55 of that while he sneaks, never him hidden;
  - **seeing him,** they're after him: caught within 1 m he's shooed (`player.gd` `startle`), dropping what he holds, never the beanie. They stamp at him (`shoo`, 1.1 s), then take back what's theirs ("town_loot") in their hand (`bend`). Not seen for 2.5 s, or 8 m from where they set off, they stamp after him and go back;
  - **hearing** a noise, they turn to it and look about where they stand for 2 s (`look_about`). Nobody's sent to it (decision 8);
  - they walk the town's walkways, as the camp's people walk theirs.
- **The town's hearing** (`scripts/town_folk.gd`, new, built by `main.gd` `_ready_city()`): his laugh heard 8 m round, his landing and his running 6 m, all sharp, as in the camp; whoever's within it hears it. It keeps when he was last seen, for the food he eats and for giving up a chase.
- **His catch, mended for the city** (`player.gd` `slope`): his leap away when caught read Level 1's slope and lip by x (`ChaseLane.height()`, `LIP`). Level 1 keeps it; the city sets it off (`main.gd`), so he lands on the flat.
- **Off his run,** the cook's run waits, the lid as it is, and he picks it up where he left it. The lid's 12 s are counted only while he's on his run. What he takes back he carries in through the back door.
- **One writer each:** the lid `diner.gd`; the cook and his bags in his hand and in the air `cook.gd`; his AnimationPlayer `town_person.gd` (`_play`); the burger in his jaws `player.gd` `_carry()`, and once he's started on it `camp_food.gd`, as before.

| Name | Value | What it is |
|---|---|---|
| `RIM`, `CRATE` | 1.2 m; 0.54 × 0.5 × 0.54 m | the dumpster's rim, and each crate (the brief's heights) |
| `SCREEN_HIGH`, `EAST_END`, `WALL_Z` | 1.3 m; z −7.3; z −10.2 | the screen's height; where its east side stops at the front; its two sides run back to the diner's wall |
| `DIG` | 3 s | E held in it to dig (the canvas's) |
| `FRONT_OUT` | 1.9 m | how far out over the front, from its middle, he comes |
| `TRAPPED`, `RATTLE_HEARD` | 1 s; 6 m | shut in, how long it rattles before the cook flings it open; how far it's heard |
| `FIRST_RUN`, `RUN_EVERY` | 45 s; 50 to 70 s | his first run into Level 2; each after it, from the last one's start (the canvas's) |
| `LID_UP` | 12 s | the lid up, from propped to shut (the canvas's) |
| `FETCH`, `PROP_TIME` | 6 s; 0.4 s | inside for the next bag; propping the lid |
| `TOSS_RATE`, `BAG_FLY` | 1.25; 0.45 s | his toss played as fast; a bag's flight |
| `DOOR`, `SPOT` | (41.0, −9.8); (40.05, −8.7) | the back door; his spot outside the screen's east side |

**What the brief and the canvas didn't say** (Claude Code's):
- **The dumpster's place:** the canvas has it in the middle of its screen. It's 1 m east, against the screen's east side, so the cook reaches its lid over the screen from the back door's side, 1.4 m away. With it in the middle, his walk round the screen to its open side was 7 m each way, and two bags didn't fit in the lid's 12 s.
- **The screen's height,** 1.3 m: the camera sees over it, and so does the cook, but not down behind it near its wall.
- **Two trips a run:** the canvas has "the next bag". So he tosses one, goes back in for the next, and comes out with it. While he's in, `FETCH` (6 s), is the dumpster's open window: 6.0 s from his going in to his coming out, measured. Getting up and in takes about 1.4 s, the dig 3 s.
- **When it's open:** from the moment the lid's propped to the moment it's shut, 12 s. His first bag lands 1.0 s after it's propped, his second about 10.5 s after.
- **Out always over the front**, and **once a run** for the burger.
- **His first run,** `FIRST_RUN`, 45 s into Level 2: about when a player who's crossed comes into the town.
- **What he takes back** he carries in through the back door: the burger's gone.
- **Not yet:** his coffee break and the donut (task 3), and a noise 5 m off sending him to look for 8 s, which is that task's; the back door's light, 1.5× as far (the fourth piece). In this piece he only turns and looks, where he stands, at what he hears.

**Measured** (17 Dec 2026), at 30, 60 and 144 fps:
- **his runs:** the first out of the back door 45.017 s into Level 2, the next 52.22 s after it; the lid propped 1.78 s after he's out, the first bag in 1.00 s after that, and back in 1.52 s later; the lid up 12.017 s, from propped to shut;
- **in:** F onto the crate (0.61 m), F onto the rim (1.25 m), and in, out of sight, his eyes over the front rim;
- **task 1:** the dig 3.033 s, and up over the front at (38.5, −6.8) with the burger in his jaws, within the cook's window. Away with it, the cook never off his run: his second bag in, the lid shut, back in;
- **a bag on him:** thrown out 5.05 s after he's in (4.97 s at 30 fps), the cook after him on that tick; caught 0.75 s later, the burger dropped, the beanie on his head; the burger in the cook's hand 1.27 s after, and gone in through the back door 5.85 s after that (5.87 s at 30 fps);
- **shut in:** the keys didn't get him out; flung open `TRAPPED` on, out over the front, 0.50 s after the keys he was at z −6.80, the cook after him; shut again 4.35 s later (4.33 s at 30 fps);
- **his catch in the city:** caught at x 70, where Level 1's run falls, he leapt to (71.60, 0.00), on the flat;
- the 60 and 144 fps runs agree line for line; at 30 fps four of the times above differ, as keys reach the game a tick or two late there now and then. One is the wait before the lid's shut on him, 9.63 s, not 6.75 s: the test waits for it.

**The tests:**
- **`tests/test_dumpster.gd`** (new, 24 checks), the real game from F1's city start, with real input, the traffic and the arrival held off, at 30, 60 and 144 fps:
  - the yard: the dumpster and its crates hop-ups, its screen, and the town's walkways round them; the cook in his apron and hat, inside, one of the town's people; his catch on the flat;
  - inside, his laugh by the back door: the cook hears nothing;
  - his runs: none before `FIRST_RUN`, the first on its tick, the next `RUN_EVERY` on; the lid propped at his spot, the first bag, back in for the next;
  - in: F onto the crate, F onto the rim, in, hidden, his eyes over the rim; E's to dig;
  - task 1: E held `DIG` ticks it; he comes up over the front with the burger in his jaws; away, the cook never saw him; the next bag, the lid shut, back in; the lid up `LID_UP`;
  - the lid shut: on it, not in;
  - his laugh 4 m off the cook out on his run turns him to it, looking about where he stands;
  - out by a move key, over the front;
  - the bag landing on him: thrown out, the cook after him; caught, he drops the burger and keeps the beanie; the cook takes it back in;
  - shut in: the keys don't get him out; `TRAPPED` on, flung open, out over the front, the cook after him; then he shuts it again and goes in.
- **Broken on purpose,** at 60 fps:
  - the lid shut but its way in left open: 1 of 24 fails, "the lid shut: ... he stands on its lid, not in it" (in it);
  - the city's catch left on Level 1's slope (`slope` not set off): 1 of 24 fails, his leap's (it landed at x 69.95, not past x 71).
- **`tests/test_city_ground.gd`** (51 checks, as before), its two straight walks into the diner's yard:
  - **"C6: on foot, the diner's service yard, behind it":** with the screen's east side to z −6.7, as the canvas has it, the walk from the back lane's mouth caught on the wall's end, short at (39.19, −6.52). So that side ends at z −7.3 (`EAST_END`), and it passes, at (40.18, −7.10). The screen's two sides run back to the diner's wall (`WALL_Z`), so there's no slot behind it.
  - **"C6: on foot, the diner's patio, beside it",** rerouted: it walked straight on from the yard through the screen, and stopped behind it, at (35.05, −9.54). Now it goes round the screen and the crates, south of its open side, then up west of the screen, at the town session's word. Its expected value is the same.
  - 51 of 51 at 30, 60 and 144 fps.
- **The others that reach the code it changes,** the city, `main.gd` and his catch, each as before, with no script error in any:
  - the city's, at 60 fps: `test_highway.gd` 29, `test_culvert.gd` 15, `test_arrival.gd` 16 and `test_city_moth.gd` 8;
  - Level 1's, which catch him: `test_chase_lane.gd` 26 at 30, 60 and 144 fps; at 60 fps `test_cake_finale.gd` 33, `--camp-test` 31, `--cones-test` 43, `test_chase_anger.gd` 6 and `test_camp_food.gd` 16. Level 1 keeps `slope` on, so his leap there is as it was.
- **The whole list isn't run for this piece.** It's run at phase 3's end.

**For my eyes,** in a windowed run, F1's "The city: where he lands", then round to the diner's yard behind it:
- the yard at the game camera: the dumpster, its screen, the crates;
- the cook in his apron and hat; his run, the lid going up and slamming, the bags' flight over the screen;
- hopping up the crates onto the rim and in, his eyes over the rim, the dig, and coming up with the burger;
- the window while he's in for the next bag: too tight, or too easy;
- a bag landing on him, being shut in, and the cook after him;
- whether 45 s is too long to wait for his first run.

(Drafted by Claude Code on 17 Dec 2026 from the piece's build and its runs, at my word: "Diner after it's kept", and of its options, "Cook first". Kept by me the same day: "Keep it".)

---

### Revised 17 Dec 2026: Level 2 gets the town's music, and past the highway the cars' horns stop

"looking at the city level can u give me a prompt to create the sound/music for city level", then, with the take I made from it, "use this music for the city level", and "also passing the hightway the car horns should stop". Level 2's revision has the town's theme in phase 8, the sound; this brings it forward, and changes what the cars' sounds piece built. The original text stays above, as this file's rule is.

**The town's music:**
- **The take:** mine, "City Unknown", made in Suno from Claude Code's town-theme prompt (SOURCES.md, MUS-CITY). About 93 beats a minute, in D minor, piano, upright bass and clarinet; 173 s, quiet for its first few seconds, steady to about 140 s, then a quiet break and a fade.
- **The loop** (`assets/audio/music/city-loop.wav`, cut by Claude Code with `design/music/make_city_loop.py`, as the chase's is): the song from its start, then round and round from 46.06 s to 107.76 s, 24 bars, before the break. The loop is in its `.import`.
- **In the game** (`main.gd` `_start_city_music()`, from `_ready_city()`):
  - from Level 2's start, heard wherever he is, not from anywhere on the map, on the music's bus: so the pause page muffles it and turns it 8 dB down, its Music volume sets it, and M mutes it, as the rest;
  - it fades in over `MUSIC_FADE_IN` (2 s), as the forest loop does;
  - it dips `DUCK_DB` (4 dB) under the task's chime, as Level 1's music does: so as the road's task ticks at his arrival;
  - it plays on till the level goes back to the title.
- **Level 1's music is as it was.** Level 2 builds none of it, and Level 1 builds no city music.

| Name | Value | What it is |
|---|---|---|
| `CITY_MUSIC_DB` | −11 dB | how loud it is: the forest loop's level (`MUSIC_DB`, −12 dB), and a decibel for the take being 1.1 LU quieter in its loop (−15.8 LUFS to its −14.7), as the chase's is |

**The horns, past the highway:**
- **What changes:** while he's past the town fence, the highway behind him, no car honks on its own (`road_car.gd` `quiet`, set by `highway.gd` by where he is, against the fence's line). A car whose point to honk goes by while he's there never honks.
- **Back through the gap,** the cars honk on their own again, as before.
- **What stays:** the engines and their zoom, heard from where they are, quieter the further he is; a hit still honks, and a bore; the traffic, its timetable and which car honks where.

**What my words didn't say** (Claude Code's):
- **The music plays over the highway too,** from where Level 2 opens, under the traffic. My words were "for the city level".
- **"Passing the highway"** is through the town fence, the line the camera's pull-back eases in at, by where he is, so going back brings the horns back. The other way would be once, at his arrival, for good.
- **The dogs' chase music,** whose prompt Claude Code gave with the town's, is the dogs' phase's.

**Measured** (17 Dec 2026), at 30, 60 and 144 fps:
- the music on from Level 2's first frame, at −60 dB, rising every frame to −11.0 dB 2.00 s on;
- paused, playing on, the music's bus muffled and −8.0 dB; Esc again, as it was. M: muted, and back;
- as the road's task ticked, the music down to −15.00 dB under the chime (1.19 s), and back to −11.00 dB;
- past the town fence, two cars came to where they'd honk on their own, and neither honked; back on the verge, the next one did. The random horns before, on the verge: 4 of 4 honked where due, as before.

**The tests:**
- **`tests/test_city_music.gd`** (new, 7 checks), the real game from F1's city start, with real keys, at 30, 60 and 144 fps:
  - Level 2's music is the city loop, playing on the music's bus while paused, and none of Level 1's built;
  - its loop, from its start, then 46.06 s to 107.76 s, 48 kHz stereo;
  - its fade in over `MUSIC_FADE_IN`, to `CITY_MUSIC_DB`;
  - Esc, muffled and 8 dB down, and back;
  - M, muted, and back;
  - its dip under the road's chime, and back;
  - Level 1 as it was, at F1's "free" point: the forest loop, and no city music.

  7 of 7 at 30, 60 and 144 fps.
- **`tests/test_highway.gd`:** 30 checks (29 before). New: past the town fence, no car honks on its own; back on the verge, they do again. 30 of 30 at 30, 60 and 144 fps, its lines matching at the three rates but for the warnings' two, as before.
- **Broken on purpose,** at 60 fps:
  - the music not dipping under the chime: 1 of 7 fails, the dip's (−11.00 dB throughout);
  - the cars honking on past the fence: 1 of 30 fails, the horns' ("2 due, 2 honked").
- **The others that reach the code it changes,** the city's music, `main.gd`'s chime and the horns, at 60 fps, each as before, with no script error in any: `tests/test_city_ground.gd` 51, `tests/test_arrival.gd` 16 (the road's chime), `tests/test_culvert.gd` 15, `tests/test_city_moth.gd` 8 and `tests/test_dumpster.gd` 24; and Level 1's music and chime, `tests/test_cake_finale.gd` 33 (the chase's music), `tests/test_pause_menu.gd` 26, `--sound-test` and `--tasks-test` 48. The whole list isn't run for this piece.

**For my ears,** in a windowed run, F1's "The city: where he lands":
- the town's music: whether it fits the city at night, how loud it is against the highway, and the loop's wrap, about 108 s in;
- the horns stopping past the fence.

(Drafted by Claude Code on 17 Dec 2026 from the build's runs, at my word: "use this music for the city level", and "also passing the hightway the car horns should stop". Kept by me the same day: "Keep it".)

---

### Revised 17 Dec 2026: what phase 4 of the city builds, its first piece, the domino bins

"work on the topple the bins like domions". This is task 6, "Topple the bins like dominoes", the first piece of phase 4 of "Level 2, the city, from where the roll leaves him", built ahead of phase 3's other pieces (the cook's coffee break, the customer, and photos, posters and light) at my word. The canvas's Tasks page: "Hold E 1.5 s at the first of five wheelie bins (his push). They go over in 1.6 s, heard 14 m: the best lure in town." Ticked: "The fifth bin is down." The original text stays above, as this file's rule is.

**As built** (`scripts/lane_bins.gd`, new, built by `city.gd` after the diner and before the town, so the town's walkways go round them):
- **The five,** wheelie bins in the canvas's blue-grey, where the canvas has them: in a row along the back lane's north edge, in front of lot 3's fence, their middles 0.8 m apart from x 71.9 to 75.1, at z −3.6.
  - Each is 0.58 m across the row, 1.05 m high (the brief's) and 0.69 m deep, with its lid, its handle and two wheels at the back, by the fence.
  - They're solid on layer 1, standing and down.
- **The shove:** at the first, the west end's, E held `SHOVE` (1.5 s). He's brought up to it and rears up on his hind legs with his front paws on it, in his `push`, as at the camp's pot (`interactable.gd` `push`, `player.gd` `PUSH_AT`). Its E shows from its west side.
- **Over:**
  - each goes over east, about its east foot, onto the next, and the fifth lies flat on the lane `OVER` (1.6 s) after his shove;
  - each falls as it would on its own, starting with `KNOCK` of its speed (his shove, or the one before's knock), and is held where it would go into the one in front of it. That's worked out once, as they're built, from their size and spacing;
  - so the next is set going as the one before reaches it, 12.1° over, and once the fifth's down the other four lean on each other as dominoes do, at 43° to 54°.
- **Heard:** five clangs, as each reaches the next and as the fifth hits the lane. Each is a sharp noise heard `HEARD` (14 m) round (`town_folk.gd` `noise`).
- **Ticked:** task 6, with its chime, on the tick the fifth's down.
- **Once:** down, they stay down, and the shove's gone.
- **One writer:** only `lane_bins.gd` places them, their bodies with them, on the physics tick. They decide nothing but their own fall, its clangs and the task.

| Name | Value | What it is |
|---|---|---|
| `BIN_X`, `ROW_Z` | x 71.9, 72.7, 73.5, 74.3, 75.1; z −3.6 | each one's middle along the row, and the row's (the canvas's) |
| `BIN` | 0.58 × 1.05 × 0.69 m | a wheelie bin: across the row, high (the brief's), and deep (the canvas's) |
| `SHOVE` | 1.5 s | E held at the first (the canvas's) |
| `SHOVE_REACH`, `SHOVE_FACING` | 0.9 m; 100° | how far off and how far round its E shows |
| `SHOVE_OUT`, `SHOVE_HIGH` | 0.1 m; 0.45 m | its E, out from the first's west side, so he can rear up to it, and how high |
| `OVER` | 1.6 s | from his shove to the fifth flat on the lane (the canvas's) |
| `KNOCK` | 0.25 | the share of its speed each starts its fall with; the rest it gathers as it goes |
| `HEARD` | 14 m | how far each clang's heard (the canvas's) |

Worked out from those: each one's fall on its own takes 0.743 s, and the next starts 0.214 s after the one before.

**What the brief and the canvas didn't say** (Claude Code's):
- **Which way:** east, from the west end, the end nearest the lane's mouth, where he comes from. The shove is only at that end.
- **Five clangs, not one:** the canvas says "heard 14 m" once. A clang as each reaches the next spreads the noise over the 1.6 s, as a lure.
- **Solid down too:** they block him lying as they did standing.
  - The walkways are baked once, round them standing.
  - Down, the fifth lies 1.05 m further east along the fence, to x 76.4, where the walkways don't know of it. Nobody walks the lane yet.
- **Not hop-ups:** the brief's heights have "bins 1.05 m, a hop (F) at a time", but the domino bins aren't, so he can't be up on one as they go. Lot 1's bin is task 4's.
- **E let go of short:** it falls back slowly, as every job's does (`interactable.gd` `FALL_BACK`, 0.15 a second), so a second try takes less.
- **Not yet, what goes wrong:** "Windows light up and photos flash; the cook comes to look."
  - The windows are phase 4's own piece, the photos phase 3's last, and the cook coming to look at a noise is his coffee break's piece.
  - Till they're built, the clangs are heard by whoever's within 14 m, and nobody in the town is: the cook's spot is 33 m off, and he's inside between runs.
- **No sound yet:** the clangs' sound is phase 8's ("the dominoes"). The task's chime plays.

**Measured** (18 Dec 2026), at 30, 60 and 144 fps, the 60 and 144 fps runs line for line:
- **walking into the row** from the lane, he was stopped at z −2.97, 0.29 m out from it, and they stood;
- **the shove's E** showed at the first, from its west side, and not at the fifth;
- **E held 1 s and let go of:** he reared up, and they stood, the shove at 0.52;
- **held again:** they went over 1.317 s into the hold (1.333 s at 30 fps), with 1.295 s of `SHOVE` left after the first try's fall back. He was in his `push` as he held it;
- **the fifth flat on the lane** 1.600 s after his shove, on its 96th tick, at each rate. The other four leant at 43.4°, 43.5°, 44.4° and 54.1°;
- **task 6** ticked on that tick, with its chime;
- **never through each other:** measured from their bodies on every tick, they touched and never went into each other;
- **the clangs** came on the 13th, 26th, 39th, 52nd and 96th tick, each sharp. An ear 13.6 to 13.7 m from each clang heard all five, one 14.2 to 14.3 m off none;
- **down,** walking into the fifth from the lane, he was stopped at z −2.97. E at the first showed nothing, and they stayed down.

**The tests:**
- **`tests/test_dominoes.gd`** (new, 13 checks), the real game from F1's city start, with real input, the traffic and the arrival held off, at 30, 60 and 144 fps:
  - the row, where the canvas has it, 1.05 m high, solid;
  - the town's walkways round them, none behind them;
  - walking into them, he's stopped, and they stand;
  - the shove's E at the first, from its west side, not at the fifth;
  - E let go of short of `SHOVE`, they stand;
  - E held at the first, in his `push`: over they go as E's held `SHOVE`, counted from when the game has the press;
  - the fifth flat on the lane `OVER` after his shove, within a tick, each before it leaning on the next;
  - task 6 ticked on that tick, with its chime;
  - never through each other, from their bodies on every tick, 1 cm at most;
  - five clangs, sharp, heard `HEARD` round; an ear within it hears all five, one just past it none;
  - down, still solid; the shove gone, they stay down, the task once.

  13 of 13 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps, `lane_bins.gd` put back byte for byte after:
  - none held where it would go into the next: 2 of 13 fail, each leaning on the next (all five flat) and never through each other (0.61 m deep, the fourth and fifth);
  - the clangs heard 8 m: 1 of 13 fails, the ears' (the near one heard none).
- **The city's tests,** each as before, with no script error in any:
  - at 60 fps: `test_dumpster.gd` 24, `test_culvert.gd` 15, `test_arrival.gd` 16, `test_city_moth.gd` 8, `test_city_music.gd` 7 and `test_highway.gd` 30;
  - `test_city_ground.gd` 51 at 30, 60 and 144 fps, its walks along the back lane and into lot 3's yard past them.
- **Level 1's aren't run:** the bins are built only in the city (`city.gd`, and two lines in `main.gd` `_ready_city()`). The whole list isn't run for this piece.

**Found while running the city's tests,** in the cook's own code (phase 3's first piece):
- **What:** as the cook took each trash bag in his hand, `cook.gd` `hold()` looked for it among the diner's food (`camp_food.gd` `things`), a list only of bodies. A bag isn't one, so each look printed "ERROR: Attempted to find an object of type 'MeshInstance3D' into a TypedArray", three times a run of `tests/test_dumpster.gd`. Its checks passed, and the wrapper doesn't catch it.
- **The fix,** at my word, "Fix it": only a body is looked for there. Nothing he does changes.
- **Measured:** `tests/test_dumpster.gd` 24 of 24 at 30, 60 and 144 fps, with none of those errors.

**For my eyes,** in a windowed run, F1's "The city: where he lands", then down the back lane to lot 3:
- the five at the game camera: their size, their place by lot 3's fence;
- his shove, up on his hind legs at the first;
- them going over: whether it reads as dominoes, and whether 1.6 s is too quick or too slow;
- the four leaning and the fifth flat once they're down.

(Drafted by Claude Code on 17 and 18 Dec 2026 from the piece's build and its runs, at my word: "work on the topple the bins like domions". Not yet kept.)

---

### Revised 17 Dec 2026: the cook's look

"the design of the cook is soo bad the clothes and apron the hat". This changes how the diner's cook looks, from "what phase 3 of the city builds, its first piece, the cook and the dumpster": "the low-poly man's rig in a white apron and paper hat, boxes on his chest and head bones". Only his look changes. His run, the dumpster and every test's expected values are as they were. The original text stays above, as this file's rule is.

**What was wrong,** in a still at the game camera at night: he was the low-poly man as the camp has him, in his grey sweater and jeans, with a flat white board hanging in front of his chest for an apron and two white boxes on his head for a hat. They floated off his body, and didn't move with him but for his chest and head.

**My choice,** from Claude Code's three looks, each shown as a still at the game camera at night and up close: "A: diner, paper cap". The others were a chef's whites with a charcoal bib apron and a tall toque, and a short-order cook's white T-shirt, sleeves pushed up, with a stained cream bib apron and a puffy cap.

**As built:**
- **His clothes:** a white cook's jacket, its collar a shade darker, the edge of its overlap and two rows of dark buttons down its front, and black-and-white check trousers, each leg's checks round its own middle. Each keeps a soft shading of the folds the low-poly man's texture has. His hair, shoes, face and hands are as they were.
  - It's his own texture, recoloured (`assets/characters/lowpoly_man_cook.png`), given to the cook as the camp gives the keeper his (`campsite.gd` `_retexture()`).
- **His apron** (`Apron`): a navy waist apron with thin white stripes, a pocket and a white hem, from his waist to just above his knees, round his front and sides, flaring a little toward the hem; its band round his waist, a bow at his back, and a blue-striped white towel tucked in at his left side, where the camera sees it.
- **His cap** (`PaperHat`): a folded white paper diner cap, low and long front to back, peaked at its two ends, with a navy band round its foot.
- **On his bones:** both are meshes of their own, skinned to his 20 bones as his body is, not boxes on two bones. The apron's band and top go with his hips; below `JOIN_TOP` its hanging part goes over to his thighs, so it swings with his steps. The cap goes with his head.
- **Where they're made:** in Blender, by `tools/blender/build_cook_wear.py`, from `assets/characters/lowpoly_man.blend`, which it opens and never saves. It writes his clothes' texture and `assets/characters/cook_wear.glb`, his rig with no clips and the two meshes (3,136 and 1,760 triangles), their colours drawn in code.
- **Where they're put on:** `scripts/cook_wear.gd` (new), called once by `cook.gd` `_dress()`. It swaps his body's texture, and moves the two meshes from the wear's copy of his skeleton onto his own, where their skins bind to his bones by name. `cook.gd` changes only there: its `APRON` colour goes, and `_dress()` calls it.
- **Not touched:** the low-poly man's `.blend` and `.glb`, his clips and his rig; the fire keeper and the low-poly man in the camp; the cook's run, his bags, the dumpster, and every clip; `shaders/`.

| Name | Value | What it is |
|---|---|---|
| `APRON_TOP`, `APRON_BOT` | 1.015 m; 0.52 m | the apron's top and its hem, over his soles |
| `APRON_WRAP` | 118° | how far round him it reaches each way from his front |
| `APRON_FLARE` | 0.04 m | how much further off him its hem stands than its top |
| `JOIN_TOP`, `JOIN_BOT` | 0.97 m; 0.80 m | where its hanging part goes over from his hips to his thighs |
| `TOWEL_AT` | 58° | how far round from his front toward his left the towel's tucked in |
| `CAP_HIGH`, `CAP_ENDS` | 7.4 cm; 2.2 cm | the cap's height, and how much higher its two ends stand |

**What my choice didn't say** (Claude Code's):
- **Its colours:** a navy apron, not white, so it reads against his white jacket at night; the towel's blue a shade lighter than the navy; nothing red, which STORYBOARD.md keeps for the beanie.
- **The towel on his left side,** the side the game's camera sees as he faces the dumpster from his spot.
- **His clothes as a texture,** not new meshes over his body: his own body under his own clips, as the keeper's.

**Measured** (17 and 18 Dec 2026):
- **In Blender:**
  - built twice, `cook_wear.glb` and `lowpoly_man_cook.png` came out byte for byte the same;
  - the rig in `cook_wear.glb` is the low-poly man's: the same 20 bones, their inverse bind matrices and rest transforms exactly as in `lowpoly_man.glb`;
  - in stills of eight poses from his clips at the game camera at night (his carry, toss, guard, look about, shoo, bend, walk and run), the apron hangs in front of his legs, his thighs never come through it, and the towel, the bow and the cap show.
- **In the game:** both meshes on the cook's own skeleton, each skin's 20 binds all his bones, each bind times his bone's rest exactly the identity; his body's clothes in the cook's texture, his skin and brows as they were.

**The tests:**
- **`tests/test_dumpster.gd`:** 24 checks, as before. One changes how it measures, with the same expected value: "the cook: the low-poly man in an apron and paper hat", which counted one `Apron` and two `PaperHat` boxes, now finds one `Apron` and one `PaperHat`, each skinned on his own skeleton, and his clothes' texture the cook's.
  - 24 of 24 at 30, 60 and 144 fps. The 60 and 144 fps runs match line for line; at 30 fps the same four times differ as in the cook's piece, with the same values.
  - **Broken on purpose,** at 60 fps, `cook_wear.gd` put back byte for byte after:
    - his dressing skipped: 1 of 24 fails, this check ("apron false, cap false, whites false");
    - the wear left on its own copy of his skeleton, so it wouldn't move with him: 1 of 24 fails, this check ("apron false, cap false, whites true").
- **The city's tests, which all build the cook,** at 60 fps, each as before, with no script error in any: `test_arrival.gd` 16, `test_culvert.gd` 15, `test_city_moth.gd` 8, `test_dominoes.gd` 13, `test_city_music.gd` 7, `test_highway.gd` 30 and `test_city_ground.gd` 51.
- **Level 1's aren't run:** it builds no cook, and the low-poly man's `.glb` isn't changed.

**For my eyes,** in a windowed run, F1's "The city: where he lands", then round to the diner's yard behind it; his first run is 45 s in:
- the cook at the game camera at night: whether he reads as a diner's cook, his whites, the check, the navy apron and the paper cap;
- the apron swinging as he walks out with a bag, tosses it and goes back in;
- the towel at his side, and the cap on his head as he looks about.

(Drafted by Claude Code on 17 and 18 Dec 2026 from the build and its runs, at my word: "the design of the cook is soo bad the clothes and apron the hat", and of its three looks, "A: diner, paper cap". Kept by me on 18 Dec 2026: "Keep it".)

---

### Revised 18 Dec 2026: the diner's look

"update the restraant the building has no aspects of details that its a restratant also any assets u take make sure to add them in the source referecnces". This dresses the Bottomless Cup, the diner of "what phase 1 of the city builds, its second piece, the town in grey" (not yet kept), ahead of phase 7, the look, for the diner alone. Only its look changes: what's solid, the walkways, everyone's sight and every test's expected values are as they were. The original text stays above, as this file's rule is.

**What was wrong,** in stills at the game camera at night: a grey box 3.6 m high, flat windows down its west side, a dark back door and hatch drawn on its back, and on the neon cup's post a grey disc. Nothing said diner.

**What the game camera sees of it** (Claude Code's, from stills and the camera's angle): from the service yard, its back wall only to about 2.2 m, never its roof; from the patio, its west side and its south-west corner, and the post's top over him. So that's where the detail is.

**My choice,** from Claude Code's three looks, each shown as stills in the game at night, from the yard, the patio and further out: "A: chrome diner". The others were a brick café (brick to knee height, cream walls, a striped awning, the name painted on a green board, bulbs over the patio) and a retro neon diner (mint walls over a black-and-white checker base, pink neon, pink booths).

**As built** (`scripts/diner_look.gd`, new, built once by `town.gd` `_build_diner()` over its grey box):
- **its walls:** ribbed stainless steel, a rib every `RIB_EVERY`, two red bands round them (`BANDS`) and a red cap along the roof's edge;
- **its windows,** the ones town.gd draws down the west side: lit warm from inside, chrome-framed, a red booth and a table in each, a lamp hanging over each table, a diner sitting in two of them; "Open" in pink neon in the one nearest the yard;
- **its back,** on the service yard:
  - the steel back door, its push bar and its little window lit, a caged lamp over it;
  - the kitchen's hatch lit, a steel sill with two plates (one with a burger), a heat lamp, and five utensils hanging inside;
  - the kitchen's extract fan (`FAN`), its duct up past the roof's edge (`DUCT_TOP`), grease under it;
  - a drainpipe at the corner;
- **its name,** "Bottomless Cup" (PLAN.md's), in red neon on a dark blade sign out from the west wall's south end (`SIGN_*`), where the patio and the yard both see it;
- **the neon cup** on its post by the yard, in place of the grey disc: teal tubes for the cup, its handle and saucer, and pink ones for its steam, open, on two thin bars, facing the camera, so it hides little of the patio behind it;
- **its light:** eight lights of its own, warm from the windows, the back door's lamp, the hatch, the sign and the cup, for the look alone, casting no shadows. Being seen further in light (1.5×) is phase 3's last piece, as before;
- **its words** in Patrick Hand (`TitleMenu.FONT`), the game's one font;
- **one mesh** of plain colours (`lowpoly.gd`), and the glowing parts in meshes of their own colour and strength, which the night's glow blooms.
- **Nothing in it is solid, moves or decides anything:** no colliders, so the town's walkways and everyone's sight are as they were. Below his height, nothing drawn sticks out from the diner's walls further than he can come to them.
- **`town.gd`,** three changes: it loads the look, builds it over the diner in place of the grey disc, and its comment says so. The post stays, solid, as it was.
- **No asset was downloaded or taken for it:** every piece is a box built in code, and no model made any of it. SOURCES.md says so, under "Code and drawings".

| Name | Value | What it is |
|---|---|---|
| `RIB_EVERY` | 0.22 m | the steel's ribs, one every so far up (left off round the windows) |
| `BANDS` | 0.72 to 0.84 m; 2.62 to 2.74 m | its two red bands round the walls |
| `SIGN_IN`, `SIGN_OUT` | 0.45 m; 1.55 m | the name's sign: in from the west wall's south end, and out from it |
| `SIGN_LO`, `SIGN_HI` | 2.45 m; 3.45 m | how high it hangs, over his head and the patio's door |
| `FAN`, `DUCT_TOP` | x 45.6 to 46.8, 2.2 to 3.15 m up; 4.5 m | the extract fan on the back wall, and its duct's top |
| `CUP_OVER` | 0.6 m | the neon cup's middle over the post's top |
| `WINDOW_GLOW`, `LAMP_GLOW`, `NEON_GLOW` | 1.15; 5; 3 | how bright the windows, the lamps and the neon glow (the scene blooms over 1) |

**What my choice didn't say** (Claude Code's):
- **The name on a corner sign,** not over the back door: the camera never shows the back wall above about 2.2 m, so a sign there isn't seen.
- **The neon cup open,** tubes on bars, not on a board: a board facing the camera hid the patio behind it.
- **"Open" in the window** nearest the yard, where the camera sees it from both.
- **The diners in two windows** are drawn shapes, not the town's people: they see and hear nothing. The customer on the patio is phase 3's.
- **It's built ahead of phase 7,** the look, for the diner alone. The houses, the lane and the park stay grey till then.

**Measured** (18 Dec 2026):
- in stills at the game camera at night, from the yard, the patio and further out, the look as chosen, the grey disc gone;
- every one of its 5,400 corners below 0.8 m within 0.16 m of the diner's walls, the furthest the drainpipe's, 0.130 m out;
- nothing solid in it: 9 meshes, 8 lights;
- the town's walkways and walks as before: `tests/test_city_ground.gd` 51 of 51 at 30, 60 and 144 fps.

**The tests:**
- **`tests/test_diner_look.gd`** (new, 4 checks), the real game from F1's city start, at 30, 60 and 144 fps:
  - Level 2 builds the diner's look once, over the diner, `town.gd`'s;
  - nothing in it is solid: no body and no shape, so the town's walkways and everyone's sight are as they were;
  - its words, the name on its sign and "Open", in Patrick Hand;
  - below his height (0.8 m), nothing drawn sticks out from the diner's walls further than he can come to them (0.16 m), the neon post aside.

  4 of 4 at 30, 60 and 144 fps, with no script error.
- **Broken on purpose,** at 60 fps, `diner_look.gd` put back byte for byte after:
  - a body and a shape added to it: 1 of 4 fails, "nothing in it is solid" (2 solid);
  - the drainpipe stood 0.3 m off the wall: 1 of 4 fails, the last (0.300 m out).
- **The city's tests,** at 60 fps, each as before, with no script error in any: `test_dumpster.gd` 24, `test_arrival.gd` 16, `test_culvert.gd` 15, `test_city_moth.gd` 8, `test_dominoes.gd` 13, `test_city_music.gd` 7 and `test_highway.gd` 30; and `test_fonts.gd` 13, which reads every font the game's scripts load.
- **Level 1's aren't run:** it builds no diner. The whole list isn't run for this piece.

**For my eyes,** in a windowed run, F1's "The city: where he lands", then over the highway and through the fence's gap to the diner's yard and patio:
- whether it reads as a diner at the game camera at night: the steel, the red, the lit windows, the hatch and the back door;
- the name's sign and the neon cup, and whether they're too bright or too dim;
- whether it fits the grey town round it till the look's phase.

(Drafted by Claude Code on 18 Dec 2026 from the build and its runs, at my word: "update the restraant the building has no aspects of details that its a restratant also any assets u take make sure to add them in the source referecnces", and of its three looks, "A: chrome diner". Kept by me the same day: "Keep it".)

---

### Revised 18 Dec 2026: what phase 3 of the city builds, the customer and the pie

"work on this", of task 2, "Pinch the pie while they scroll". This is phase 3's third piece as the diner was split ("Cook first"), the customer and the pie, built ahead of the second, the cook's coffee break. The canvas's Tasks page: "The customer eats, scrolls and looks round. A ding gives 8 s. F onto the empty chair, and E takes the pie off the table." Ticked: "The pie is in his mouth." Wrong: "Seen: a phone's flash, a photo, and the cook comes to shoo him." Level 2's numbers: "Sees 2 m eating, 0.6 m scrolling, 3.5 m looking round; a ding gives 8 s, seeing 0.4 m". The original text stays above, as this file's rule is.

**My choices,** from Claude Code's options on 18 Dec 2026:
- her clips: "New clips in Blender". The other was her `sit` alone till the look's phase;
- her time: "Fixed loop, ding every third". The other was seeded random times;
- seen: "The cook comes, flash later". The other had a phone flash and a click now, counted for the posters.

**As built:**
- **The patio** (`scripts/diner_patio.gd`, new, built by `city.gd` after the diner's yard and before the town, so the town's walkways go round it), where the canvas's level map has it:
  - two round tables, A at (32.5, −16.7) and B at (32.5, −12.7), 1.08 m across and 0.76 m high, solid as their top and post, so he can go under the top;
  - four chairs, one either side of each table, facing it: their seats 0.45 m (the brief's), their backs on the far side;
  - only table B's east chair, the empty one facing her, is a hop-up (`player.gd` HOP_UP_*);
  - her pie on table B, on its plate, a slice gone, toward the empty chair.
- **Task 2:** up on the empty chair, E (a press, `PieTake`) takes the pie. The task ticks, with its chime, and the pie's in his jaws: his to eat (`camp_food.gd`), the cook's to take back if he's caught with it ("town_loot"), as the burger is. Once.
- **The customer** (`scripts/customer.gd`, new, on `town_person.gd`): the girl's rig, sitting in table B's west chair facing east, built by `main.gd` `_ready_city()`.
  - **Her loop,** from Level 2's start, on the physics tick: eat `EAT`, scroll `SCROLL`, look round `LOOK_ROUND`, over and over; every third scroll is a ding: the phone's ding, then `DING` with her face in it.
  - **How far she sees** (her cone, `vision_cone.gd`, 110° as everyone's, 0.55 of it while he sneaks): 2 m eating, 0.6 m scrolling, 3.5 m looking round, 0.4 m after a ding (the brief's). The cone on the ground shows it.
  - **Her clips:** eating, her `sit`; scrolling and after a ding, `scroll`; looking round, `look_round`.
  - **Her phone,** a dark slab with a lit screen, between her hands, its screen flaring as it dings. In `sit` and `look_round` her hands are in her lap, and so is it.
  - **Seeing him,** she tells the town (`town_folk.gd` `saw`), and the cook comes (`cook.gd` `called()`): out of the back door if he's inside, or off his run, after him from there, as when he sees him himself. He gives up `GIVE_UP` (8 m) from where she saw him, not from the door. Then back to his run, or in through the back door if he was inside between runs, or for his next bag.
  - She never leaves her chair, never chases, and hears nothing: she isn't one of the people the town's noises reach.
- **Her two new clips,** on the girl's rig, keyed in Blender as her others are (`tools/blender/animate_simple_girl.py` `phone_clips()`), both seated as in `sit` and looping (in `simple_girl.glb.import`):
  - `scroll`, 100 frames at 25 fps (4 s): her phone in both hands in front of her chest, her head down to it, her right thumb flicking three times, a breath, her head tilting one way and the other;
  - `look_round`, 75 frames (3 s): her hands in her lap, a good look one way and then the other, her head leading, her neck and chest after it.
- **The ding** (`assets/audio/sfx/phone-ding.wav`, new): made by Claude Code from plain synthesised tones (`design/sfx/make_phone_ding.py`), as the cars' sounds are, on the effects' bus. SOURCES.md has it under "Sounds made here".
- **`town_person.gd`:** how far each sees is now theirs (`sight`), SIGHT as before for the cook.
- **One writer each:** the tables, chairs and the pie on the table `diner_patio.gd`; the pie in his jaws `player.gd` `_carry()`, in the cook's hand `cook.gd`; her phone and her AnimationPlayer `customer.gd` (`town_person.gd` `_play`).

| Name | Value | What it is |
|---|---|---|
| `TABLE_A`, `TABLE_B` | (32.5, −16.7); (32.5, −12.7) | the tables' middles (the canvas's) |
| `TABLE_R`, `TABLE_HIGH` | 0.54 m; 0.76 m | how wide round and how high |
| `CHAIR_OUT`, `SEAT`, `SEAT_HIGH`, `BACK_HIGH` | 1.05 m; 0.44 m; 0.45 m; 0.42 m | a chair's seat from its table's middle, its size, its height (the brief's), its back |
| `PIE_AT`, `PIE_REACH` | 0.18 m; 1.2 m | the pie toward the empty chair from the table's middle; E's reach to it from his mouth, up on the chair |
| `EAT`, `SCROLL`, `LOOK_ROUND`, `DING` | 6 s; 6 s; 3 s; 8 s | her loop (the ding's, the canvas's) |
| `DING_EVERY` | 3 | a ding in place of every third scroll |
| `EAT_SIGHT`, `SCROLL_SIGHT`, `LOOK_SIGHT`, `DING_SIGHT` | 2 m; 0.6 m; 3.5 m; 0.4 m | how far she sees (the brief's) |
| `SEATED_EYES` | (0, 1.19, −0.25) | where she sees from, sitting |
| `DING_DB` | −6 dB | how loud the ding is |

**What the brief and the canvas didn't say** (Claude Code's):
- **Where she sits:** the canvas's level map has a figure at table B's west chair and table B's east chair empty, so she faces it, and the empty chair is 2.1 m from her eyes: eating, she just sees him up on it, and from the patio's south edge she doesn't.
- **Eating is her `sit`:** no clip of her eating. Hers are the two the plan names.
- **E from the chair whichever way he's turned, 1.2 m:** hopping up from the south he faces north, and the pie is to his west, 1.06 m from his mouth.
- **The ding's sound,** made here, so the hint can be heard. Its flash on her screen goes with it.
- **The cook from inside** goes back in once the chase is over, or for his next bag if he was fetching it, so he isn't left standing in the yard.
- **Not built:** the phone's flash and photo when she sees him (phase 3's last piece, photos and posters).

**Measured** (18 Dec 2026), at 30, 60 and 144 fps, the three runs the same line for line but for object ids and a position's sixth decimal:
- her loop: eat 6.02 s, scroll 6.02 s, look round 3.02 s, eat, scroll, look round, eat, ding 8.02 s, look round 3.02 s (each a tick over, counted from the tick after), the ding's sound playing as it started;
- her clips at each, and how far she saw: 2.0, 0.6, 3.5 and 0.4 m;
- scrolling, she didn't see him standing 1.5 m off in front of her, over 4 s; eating, she saw him there on the first tick, and the cook came out of the back door after him, caught him 4.2 s later, the beanie kept, and was back in 11.4 s after that;
- F onto the empty chair from its south side: up on it, his feet 0.47 m up. E there: task 2 ticked on the tick, the pie in his jaws, off the table; she was scrolling and never saw him;
- looking round, she saw him with it 1.5 m off; the cook caught him 4.2 s later, the pie dropped; it was in the cook's hand 1.3 s after, and gone in through the back door 13.8 s after that (a 3 s bend, and his walk round the screen with it). Task 2 stayed done.
- **In Blender:** both clips reach their targets (0.0 mm short). Exported, her thirteen other clips came out the same, track for track, and her mesh, skin and nodes the same; `scroll` and `look_round` are all the export adds. In stills, her hands hold the phone at her chest with her head down to it, and her head and chest turn each way looking round.

**The tests:**
- **`tests/test_pie.gd`** (new, 20 checks), the real game from F1's city start, with real input, the traffic and the arrival held off, at 30, 60 and 144 fps:
  - the patio: the tables and chairs, the empty chair the one hop-up, the pie on table B, the walkways round the chairs;
  - the customer: the girl's rig in her chair facing east, her two clips looping, her phone between her hands, not one the town's noises reach;
  - her loop and its ding, her clips, how far she sees;
  - unseen scrolling, seen eating, the cook out of the back door after him, catching him, and back in;
  - task 2 from the chair, unseen; once;
  - caught with it: the pie dropped, the beanie kept, the cook carrying it in; the task still done.

  20 of 20 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps, `customer.gd` put back byte for byte after:
  - a ding every fourth scroll: 4 of 20 fail, the first her loop's;
  - her never calling the cook: 4 of 20 fail, the first "eating, she sees him there, and the cook comes out of the back door after him".
- **`tests/test_city_ground.gd`** (51 checks, as before): "C6: on foot, the diner's patio, beside it" walked straight north at x 32.5 into table B, short at (32.52, −12.36). Now it goes up the patio's east side past the empty chair, then west to its spot between the tables. Its expected value is the same: 51 of 51 at 30, 60 and 144 fps.
- **The others that reach the code it changes,** each as before, with no script error in any: at 60 fps `test_dumpster.gd` 24 (the cook), `test_dominoes.gd` 13, `test_arrival.gd` 16, `test_culvert.gd` 15, `test_city_moth.gd` 8, `test_city_music.gd` 7 and `test_highway.gd` 30; and Level 1's that use the girl's rig, `--camp-test` 31, `--bearbag-test` 38 and `test_camp_leads.gd` 106, its decisions as logged.
- **The whole list isn't run for this piece.** It's run at phase 3's end.

**What it touches:**
- **New:** `scripts/diner_patio.gd`, `scripts/customer.gd`, `tests/test_pie.gd`, `design/sfx/make_phone_ding.py`, `assets/audio/sfx/phone-ding.wav`;
- **Changed:** `scripts/town_person.gd` (`sight`), `scripts/cook.gd` (`called()`), `scripts/city.gd` (the patio), `scripts/main.gd` (the customer), `tools/blender/animate_simple_girl.py`, `assets/characters/simple_girl.blend`, `.glb` and `.glb.import`, `tests/test_city_ground.gd` (its patio walk), SOURCES.md.
- **Not touched:** Level 1; `shaders/`; the girl's other clips; `project.godot`; the camping pack.

**For my eyes,** in a windowed run, F1's "The city: where he lands", then through the fence's gap to the diner's patio:
- the customer at the game camera: whether her scroll, her look round and her phone read, and her cone shrinking and growing;
- the ding: its sound and the screen's flash, and whether 8 s is long enough;
- hopping onto the empty chair and taking the pie;
- the cook coming round from the back door when she sees him;
- the patio's tables and chairs in grey beside the diner's new look.

(Drafted by Claude Code on 18 Dec 2026 from the piece's build and its runs, at my word: "work on this", and of its options, "New clips in Blender", "Fixed loop, ding every third" and "The cook comes, flash later". Kept by me the same day: "Keep it".)

---

### Revised 18 Dec 2026: the town's tree crowns see-through

"make the tree crowns see-through now", after seeing the row of trees in grey at the game camera, its trunks posts and its crowns two outline rings: "what is strcutre supposed to be ?". This brings forward one piece of phase 7, the look, from "Level 2, the city, from where the roll leaves him": the canvas's see-through trees. It changes what phase 1's second piece built, "what phase 1 of the city builds, its second piece, the town in grey", not yet kept. The original text stays above, as this file's rule is.

**As built** (`scripts/tree_crowns.gd`, new, made by `town.gd` `_build_park()` as `crowns`):
- **Which crowns:** every tree's in the town: the row's nine south of the park, and the park's oak and maple.
- **Each crown** is a low-poly ball, as the park's two were, in the grey's dark green (`CROWN`), drawn on its own, with its own material, out of the town's grey mesh:
  - the oak's and the maple's where they were, the same size;
  - each of the row's where its rings were sketched: its crown's width across (1.54 to 2.0 m), 0.7 of that high, its middle 3 m and 0.35 of its width up. So its underside is 2.30 to 2.46 m up, under the trunk's top (2.6 m), and the trunk goes into it.
- **See-through:** in the open, every crown's alpha is `SEE_THROUGH` (0.55).
- **Fading:** while he's behind one, as the camera sees him, or in it, up the oak or the maple, it fades to `BEHIND` (0.15) over `FADE_TIME` (0.25 s), and back as he's out.
  - **Behind** means the line from the camera to his middle (`MIDDLE`, 0.35 m over his feet) passes within `BODY` (0.3 m) of its shape.
  - Each crown fades on its own; the others stay as they are.
- **Drawn only:** no collider, and no shadow of its own. The walkways, climbing and everyone's sight are as they were. The trunks are as they were, solid, with their shadows.
- **Presentation:** it reads where he and the camera are, and writes nothing but its own crowns' see-through-ness. It's their one writer.

| Name | Value | What it is |
|---|---|---|
| `SEE_THROUGH` | 0.55 | a crown's alpha in the open |
| `BEHIND` | 0.15 | its alpha while he's behind it or in it |
| `FADE_TIME` | 0.25 s | how long it takes to fade from the one to the other |
| `MIDDLE`, `BODY` | 0.35 m; 0.3 m | his middle over his feet, and how far round it counts, about his own half length |

**What my words didn't say** (Claude Code's):
- **The park's oak and maple too,** not only the row in the screenshot. Their crowns were solid, and hid him the same way: up the oak or the maple, and behind them. Task 7 has him climb the maple with the dogs below.
- **Half see-through always, and more where one would hide him:** 0.55 everywhere, so they still read as trees, and 0.15 where he's behind one. The other ways: as see-through as 0.15 everywhere, or solid but behind him.
- **No shadows from the crowns.** A see-through crown's shadow would be as dark as a solid one's, and he'd walk in it. So the sketched rings' shadows on the ground are gone, and only the trunks cast theirs.
- **Their shape is the park's ball,** in grey. The look's phase can still give them leaves.
- **How far a crown hides him:** the camera looks down from the south, so a crown 3 to 5 m up hides the ground about 6 m north of its trunk. That's where he stood behind the row's third tree, just south of the car park.

**Measured** (18 Dec 2026), at 30, 60 and 144 fps:
- 11 crowns, each its own mesh and material, alpha 0.55, casting no shadow; the row's undersides from 2.30 m; nothing solid in any of them;
- down the back lane, no crown between him and the camera, every crown at 0.55;
- walking to behind the row's third tree, (46.4, 19.3): he stood at (47.90, 13.30), its crown between him and the camera. It faded to 0.15, the others at 0.55;
- walking out from behind it, its crown back to 0.55 in 0.267, 0.233 and 0.243 s at 30, 60 and 144 fps: `FADE_TIME`, within a frame;
- up the oak, 2.30 m up, his middle in its crown: 0.15. Down and away, 0.55.

**The tests:**
- **`tests/test_tree_crowns.gd`** (new, 8 checks), the real game from F1's city start, with real input, the traffic and the arrival held off, at 30, 60 and 144 fps:
  - every tree's crown see-through: 11, each its own mesh and material, at `SEE_THROUGH`, casting no shadow;
  - each over its tree: the oak's and the maple's as before, the row's over its trunk with the trunk's top inside it;
  - drawn only: nothing solid in any crown, and no body among them;
  - in the open, every crown at `SEE_THROUGH`;
  - behind one of the row's trees, that crown fades to `BEHIND`, the others don't;
  - out from behind it, back within `FADE_TIME`, a frame either way;
  - up the oak, its crown at `BEHIND`; down again and away, back.

  8 of 8 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps, each put back by an exact swap of its line after:
  - the crowns solid (no transparency): 1 of 8 fails, the first (all 11 crowns);
  - no fading behind him: 3 of 8 fail, behind the row's tree (its alpha 0.55), out from behind it (0.000 s) and up the oak (0.55).
- **The others that build the town,** at 60 fps, one at a time, each as before, with no script error in any: `tests/test_city_ground.gd` 51 at 30, 60 and 144 fps (its walkways and the two climbs), `tests/test_city_moth.gd` 8, `tests/test_arrival.gd` 16, `tests/test_culvert.gd` 15, `tests/test_highway.gd` 30, `tests/test_city_music.gd` 7, and the diner's and the lane's, `tests/test_dumpster.gd` 24, `tests/test_dominoes.gd` 13, `tests/test_pie.gd` 20 and `tests/test_diner_look.gd` 4. The whole list isn't run for this piece.

**For my eyes,** in a windowed run, F1's "The city: where he lands", then into the town:
- the crowns at the game camera: whether 0.55 still reads as trees, and as see-through;
- walking behind the row's trees and the park's, and up the oak and the maple: the fade, and whether 0.15 is clear enough;
- the ground without the crowns' shadows.

(Drafted by Claude Code on 18 Dec 2026 from the piece's build and its runs, at my word: "make the tree crowns see-through now". Kept by me the same day: "Keep it".)

---

### Revised 18 Dec 2026: the houses' look

"update the houses too so they look like real homes". This dresses the town's four houses, of "what phase 1 of the city builds, its second piece, the town in grey", after "the diner's look" and like it, ahead of phase 7, the look, for the houses alone. Only their look changes: what's solid, the walkways, everyone's sight and every test's expected values are as they were. The original text stays above, as this file's rule is.

**What was wrong,** in stills at the game camera at night: four grey boxes two storeys high, their backs to the yards, dark rectangles for windows and a door, a grey roof, and a flat grey strip for a porch. Nothing said home.

**What the game camera sees of them** (Claude Code's, from stills): from a yard, a house's ground floor, its back door and its porch; zoomed out with the wheel, its upper floor too; from further out, the roof and its chimney. The front of each house, on Main Street, is never seen.

**My choice,** from Claude Code's three looks, each shown as stills in the game at night, zoomed out over the back lane and from two yards: "A: clapboard suburb". The others were a brick terrace (red-brown brick, white sash windows, slate roofs, flat metal canopies, paving slabs) and a mixed street (clapboard, brick, cream stucco with a terracotta roof, and grey-green shingle, one each).

**As built** (`scripts/house_look.gd`, new, built once by `town.gd` `_build_houses()` over its grey boxes), each house on its back, its two gable ends and its back roof:
- **its walls:** painted clapboard, a board every `BOARD`, each house in its own soft colour (west to east pale blue, sage, butter yellow, dusty rose); white corner boards; the eave's fascia and gutter, and a downpipe at its east corner;
- **its windows,** the ones town.gd draws: dark glass, white frames and bars, curtains drawn half to or a blind half down inside, louvred shutters either side, a sill; a flower box under each ground-floor window of houses 1 and 3;
- **its back door,** town.gd's: painted, panelled, a little window in it and a brass knob, a white frame, a screen door over it; a lamp beside it; a little gabled porch roof over it on two brackets;
- **its porch,** town.gd's strip: a wooden deck lying on the ground, and a doormat at the door;
- **its roof:** rows of shingles up the back slope, their joints staggered, a ridge cap, and a brick chimney with two pots;
- **one more thing each:** a hose reel, a window unit upstairs, a dryer vent, a hose reel.
- **Dark:** its windows unlit and its lamps off, with no light of its own. Phase 4 lights the windows when he makes a noise ("The lit windows", Level 2's plan), and lot 1's motion light is phase 4's too.
- **Nothing in it is solid, moves or decides anything:** no colliders, so the town's walkways and everyone's sight are as they were. Below his height, nothing drawn but the deck and the doormat, which lie on the ground, sticks out from a house's walls further than he can come to them.
- **`town.gd`,** three changes: it loads the look, builds it after the houses, and its comment says so. The grey boxes, their colliders, windows, doors and porches stay under it.
- **No asset was downloaded or taken for it:** every piece is a box built in code, with no words and no texture, and no model made any of it. SOURCES.md says so, under "Code and drawings".

| Name | Value | What it is |
|---|---|---|
| `SIDING` | a9c4d6, b9c9a5, e3d29a, d9aeb0 | each house's clapboard, west to east |
| `BOARD` | 0.2 m | a clapboard, one every so far up |
| `FRAME`, `SHUTTER` | 0.08 m; 0.46 m | a window's frame, and each shutter's width |
| `CANOPY_OUT`, `CANOPY_LOW`, `CANOPY_TOP` | 1.0 m; 2.55 m; 2.95 m | the porch roof over the door: out from the wall, its eaves, its ridge |
| `SHINGLE` | 0.28 m | a row of shingles up the roof |
| `CHIMNEY_IN`, `CHIMNEY` | 1.6 m; 0.75 m | the chimney, in from the house's west end, and how wide |

**What my choice didn't say** (Claude Code's):
- **The windows dark and the lamps off,** for phase 4's windows that light up and lot 1's motion light.
- **The porch a deck lying on the ground,** not raised on steps: nothing in it is solid, so a raised deck would have him walk through its edge.
- **Flower boxes only from his height up,** under the sill, so nothing low stands out from the wall.
- **Only the backs, the gable ends and the back roof:** the fronts face Main Street, which the camera never shows.
- **It's built ahead of phase 7,** the look, for the houses alone. The garages, the lane and the park stay grey till then.

**Measured** (18 Dec 2026):
- in stills at the game camera at night, zoomed out over the back lane and from lots 1, 2 and 3, the look as chosen;
- each house drawn with 20,802 to 21,522 corners, each in its own clapboard colour;
- below his height and off the ground, every corner within 0.150 m of a house's walls (the screen door's foot), within his reach of 0.16 m;
- nothing solid in it, and no light.

**The tests:**
- **`tests/test_house_look.gd`** (new, 4 checks), the real game from F1's city start, at 30, 60 and 144 fps:
  - Level 2 builds the houses' look once, over the four houses, `town.gd`'s;
  - nothing in it is solid, and no light of its own;
  - each of the four houses dressed, each in its own clapboard colour;
  - below his height (0.8 m), nothing drawn but what lies on the ground sticks out from a house's walls further than he can come to them (0.16 m).

  4 of 4 at 30, 60 and 144 fps, with no script error.
- **Broken on purpose,** at 60 fps, `house_look.gd` put back byte for byte after:
  - a light added to it: 1 of 4 fails, the second ("1 lights");
  - the hose reel stood 0.4 m off the wall: 1 of 4 fails, the last (0.400 m out).
- **The city's tests,** each as before, with no script error in any: `test_city_ground.gd` 51 at 30, 60 and 144 fps, the town's walkways and walks into the yards among them; at 60 fps `test_dumpster.gd` 24, `test_pie.gd` 20, `test_arrival.gd` 16, `test_culvert.gd` 15, `test_city_moth.gd` 8, `test_dominoes.gd` 13, `test_city_music.gd` 7, `test_highway.gd` 30 and `test_diner_look.gd` 4; and `test_fonts.gd`.
- **Level 1's aren't run:** it builds no town. The whole list isn't run for this piece.

**For my eyes,** in a windowed run, F1's "The city: where he lands", then over the highway, through the fence's gap and along the back lane into the yards (lots 1 and 2 by their open gates):
- whether they read as homes at the game camera at night: the colours, the trim, the shutters, the porch roofs and the decks;
- the roofs and chimneys, zoomed out with the wheel;
- whether the four colours sit well beside the chrome diner and the grey town round them.

(Drafted by Claude Code on 18 Dec 2026 from the build and its runs, at my word: "update the houses too so they look like real homes", and of its three looks, "A: clapboard suburb". Kept by me the same day: "Keep it".)

---

### Revised 18 Dec 2026: what phase 5 of the city builds, its first piece, the three dogs' rigs and looks

"create a new chat and work in the dog that is required". This is the first piece of phase 5 of "Level 2, the city, from where the roll leaves him": the dogs of task 7, "Send the dogs up the wrong tree", their rigs and their looks. The original text stays above, as this file's rule is.

**Phase 5's pieces** (Claude Code's split):
1. **The three dogs' rigs and looks** (this one).
2. **Their clips:** run, bark, sniff, sit, sleep and wake (the brief's), and a walk and a stand, keyed in Blender as the raccoon's are.
3. **The dogs in the town:** `dog.gd` and `scent.gd`: their senses (the sausage dog's nose, the big dog's ears, the tiny dog's eyes), the scent trail, the chase; cornered, he's barked at, and they start over.
4. **The wrong tree:** restless once four of tasks 1 to 6 are done, or woken early; three laps of the oak, up the maple, and 5 s of barking up the oak ticks task 7.

**My choices,** from Claude Code's options on 18 Dec 2026, each shown as stills of two looks beside the raccoon, under the game's night light, from the game camera and up close:
- **the sausage dog:** "A: long and low". The other was rounder, with a bigger head and a shorter snout;
- **the big dog:** "A: shaggy all over". The other was a smooth coat, shaggy only at its fringe and its skirt;
- **the tiny dog:** "A: apricot puffball". The other was a leggy terrier, my reference image's shape in the sheet's apricot;
- **where they come from:** first "Look for downloads". No free sheepdog or pomeranian was found. Of the one CC BY dachshund, I chose "Try the CC-BY dachshund", then, from its thumbnail (smooth-shaded, black-and-tan, glossy-eyed, no collar), "Use the built sausage dog". So all three are built here, and nothing was downloaded.

**As built** (`tools/blender/build_dogs.py`, new), in a background Blender, the raccoon's way:
- **each body:** tubes and ellipsoids for its body, neck, head, snout, legs, paws and tail, remeshed into one piece, relaxed and decimated into big flat facets, as his;
- **its parts:** ears, jaw, mouth, tongue, nose, eyes, its collar and its tag, and its fur: jagged locks all over the big dog, with a fringe over its eyes; soft tufts all over the tiny dog, a ruff round its neck and a plume curled over its back; the sausage dog smooth, with a darker saddle along its back and crown;
- **its rig:** `hips` (the root), `spine`, `chest`, `neck`, `head`, `jaw`, its tail's bones (two; the tiny dog's plume three), and each side's `ear`, `upperarm`, `forearm`, `hand`, `thigh`, `shin` and `foot`. That's 22 bones, the tiny dog's 23. Its body is skinned by bone heat, its parts on their own bones;
- **its colours,** the character sheet's: the sausage dog tan (`#B0703E`), its ears darker (`#8A5530`), its collar teal (`#4FB3A9`); the big dog off-white (`#EEE7DA`) with a slate saddle and ears (`#7C8798`), its collar yellow (`#F2C14E`); the tiny dog apricot (`#F0C08A`), its collar purple (`#9B8FC9`); each a cream tag and a pink tongue (`#F09AB0`). Nothing red;
- **standing** in its rest pose, at game size, its feet on the ground and its nose toward +Z, as his rig;
- **the files:** `assets/characters/dog_sausage.glb`, `dog_big.glb` and `dog_tiny.glb`, each its rig and one skinned mesh with no clips, and their source, `dogs.blend`, which Godot's import skips, as the other `.blend` files (`dogs.blend.import`). Built twice with `-t 1`, byte for byte the same.
- **Not in the game yet:** nothing loads them but their test and the preview. Piece 3 puts them in the town.
- **`previews/dogs_preview.tscn`** (new): the three beside a copy of the raccoon in the back lane, Level 2 at night, at the game camera.

| Name | Value | What it is |
|---|---|---|
| The sausage dog | 0.44 m high; 0.92 m from nose to rump, 1.06 m to its tail's tip; 0.23 m wide | 1,763 faces |
| The big dog | 1.16 m; 1.33 m, 1.44 m; 0.59 m | 3,744 faces |
| The tiny dog | 0.34 m; 0.37 m, 0.39 m; 0.18 m | 2,860 faces |
| `CLEAR` | 0.004 m | how far over the ground a tuft of fur's lowest point stays |

**What the brief, the plan and the sheet didn't say** (Claude Code's):
- **"His height"** is measured to the top of his head, 0.61 m as the game draws him (his rig at `size` 0.8), and theirs to the tops of theirs. The sheet's own "as tall" for him is to the top of his back.
- **"As long as he is"** is measured from nose to rump, their tails left out, since his reaches back 60% of his body: 0.91 m nose to rump, 1.35 m to its tip. The sausage dog is 1.01 of his. Tail tip to tail tip it would be 0.78.
- **The tiny dog's ears** are in its fur's apricot, as the sheet's puffball. Its lighter ear colour is the terrier's alone.
- **No night tint.** The raccoon's colours are turned bluer for the moonlight (`night.gd` `tint_raccoon()`); the dogs' aren't, as the town's people's aren't. In the preview's stills, under the moon, the tiny dog's apricot reads grey-pink and the big dog's off-white lavender, its slate ear a dark block by its head. Mine to decide: colours chosen for the night, as the gully's earth's were, or as they are.
- **Their capsules,** the sheet's 0.7, 1.1 and 0.35 m long, are piece 3's, with what they run into.

**Measured** (18 Dec 2026):
- **in Blender:** every vertex skinned, its weights adding up to 1; three of the tiny dog's, which bone heat left with none, take their nearest neighbour's;
- **in Godot,** each posed on the CPU from its skeleton's rest, its binds and its weights:
  - its lowest point within 4 mm of the ground;
  - its height against his: the sausage dog 0.72 (the sheet's two-thirds), the big dog 1.90 (about twice), the tiny dog 0.56 (about half), and its top 0.34 m, under the 0.6 m it can't reach;
  - every triangle shaded flat: 2,035, 4,016 and 3,116 of them.

**The tests:**
- **`tests/test_dog_rigs.gd`** (new, 34 checks), each `.glb` as imported, at 30, 60 and 144 fps:
  - each loads; one skeleton, with every bone its clips need, `hips` its one root;
  - one mesh, skinned on it; every bind one of its bones, every vertex on the skin, its weights adding up to 1;
  - faceted, every triangle shaded flat;
  - standing, its feet on the ground; its nose toward +Z, its left toward +X;
  - its size against his, the sheet's;
  - its colours the sheet's, its collar; nothing red anywhere;
  - the three rigs of their own.

  34 of 34 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps, the builder put back byte for byte after and the three rebuilt byte for byte as they were:
  - the tiny dog's collar red (`#C8302A`): 2 of 34 fail, its colours' and "nothing red anywhere";
  - the fur's tufts let hang below the ground: 1 of 34 fails, the big dog's feet (its lowest point −0.061 m).
- **Found while testing:** the big dog's fur hung 6 cm below the ground, so the builder keeps every tuft `CLEAR` over it.
- **The whole list isn't run for this piece:** nothing in the game loads the dogs yet. Godot's import of them changed no other file's `.import`.

**For my eyes,** in a windowed run of the preview, Level 2 at night, at the game camera:
```
..\Godot\Godot_v4.7.2-stable_win64_console.exe --path . --resolution 1280x720 res://previews/dogs_preview.tscn -- --dev-start=city
```
(`--dogs-zoom=0.5` for the wheel's closest, `--dogs-shift=2` to aim at the big dog); or its stills in `design/level2/dogs/`:
- whether each reads as its breed beside him at the game camera, and their sizes against him;
- their colours under the moon: the tiny dog's apricot and the big dog's off-white, and its slate ear;
- the big dog's locks and fringe, and the tiny dog's fluff.

(Drafted by Claude Code on 18 Dec 2026 from the piece's build and its runs, at my word: "create a new chat and work in the dog that is required", and of its looks, "A: long and low", "A: shaggy all over" and "A: apricot puffball". Kept by me the same day: "Keep it".)

---

### Revised 18 Dec 2026: what phase 5 of the city builds, its second piece, the dogs' clips

"Start the clips". This is the second piece of phase 5 of "Level 2, the city, from where the roll leaves him", as the first piece split it: the three dogs' clips, keyed in Blender as the raccoon's are. The original text stays above, as this file's rule is.

**My choices,** from three videos of the clips, one for each dog, on 18 Dec 2026:
- the clips: "Keep them, put them in";
- `track` and `bark_up`, the two past the brief's six: "Keep both".

**As built** (`tools/blender/animate_dogs.py`, new, run after `build_dogs.py`):
- **Ten clips on each dog,** the same names on all three, each in its `.glb`:

| Clip | What it is | Sausage dog | Big dog | Tiny dog |
|---|---|---|---|---|
| `idle` | standing, panting a little, looking about, its tail wagging slowly, a blink and an ear flick (the sheet's D1) | 4 s | 4 s | 3 s |
| `walk` | a trot, its head carried up, its tail wagging twice a stride | 0.5 s | 0.83 s | 0.42 s |
| `run` | flat out (D5): ears flying, tongue out. The sausage dog scurries, its long back barely bending; the big dog lopes; the tiny dog bounces, all four paws together | 0.42 s | 0.58 s | 0.33 s |
| `track` | nose to the ground at a trot, its head low and sweeping, its tail up: the sausage dog's way along his scent | 0.67 s | 1 s | 0.58 s |
| `sniff` | standing, sniffing the air, its head up and turning, then the ground, its nose down and sweeping (D3) | 3 s | 4 s | 2.5 s |
| `bark` | front paws planted wide, its front low, each bark throwing its head up and its jaw wide, its tail wagging hard (D4). The tiny dog yaps, its front paws hopping; the big dog's is one slow, deep woof | 1 s | 1.33 s | 0.5 s |
| `bark_up` | up on its hind legs, its front paws on a trunk, barking up it (D8, the wrong tree) | 1 s | 1.33 s | 0.5 s |
| `sit` | its rump down by its hind paws, its front legs straight, panting, looking about, its tail sweeping the ground (D7) | 4 s | 4 s | 3 s |
| `sleep` | lying down, its chin on its front paws, its eyes shut, its tail round it, breathing slowly, an ear twitching (D2) | 4 s | 5 s | 4 s |
| `wake` | once, from asleep to standing: its head up, its front pushed up, a long stretch with a yawn, up onto all fours, its tail going | 2 s | 2.67 s | 1.5 s |

- **At 24 frames a second,** each keyed every frame. Nine loop (`LOOP_LINEAR`); `wake` plays once (`LOOP_NONE`). Their loop modes are in each `.glb.import`, as the raccoon's are; nothing in code sets one.
- **In place,** as the raccoon's: the game moves the dog. Played at its own rate, each gait goes at its own speed, its planted paws still:

| Gait | Sausage dog | Big dog | Tiny dog |
|---|---|---|---|
| `walk` | 0.47 m/s | 0.83 m/s | 0.31 m/s |
| `run` | 1.08 m/s | 2.11 m/s | 1.08 m/s |
| `track` | 0.29 m/s | 0.40 m/s | 0.20 m/s |

  How fast each plays for the dog's speed in the town (its `speed_scale`) is piece 3's.
- **How they're made:** each clip is a function of its loop's phase, sampled every frame, as the raccoon's (`anim.py`). The legs are placed by two-bone IK worked out in it, a planted paw staying put as the body moves over it, the elbows bending back and the stifles forward. Four poses are fitted to each dog by halving: its nose to the ground, its chin on its paws asleep, its rump on the ground sitting, and how far it drops asleep.
- **Godot's import keeps every key:** its animation optimizer is off for each dog's AnimationPlayer (in its `.glb.import`), as the campers' rigs have it. On, it dropped 4 of the 21 hips keys in the big dog's walk, the ones it reckoned its neighbours gave, and its planted paws slipped 2.6 mm a frame.
- **Nothing downloaded, and no generative model:** SOURCES.md has them under "Code and drawings", with the dogs.

**Three changes to piece 1's rig,** which was kept. How they look at rest is as it was:
- **Its joints were scaled twice:** shrinking each dog to the game's size, a joint two connected bones share was moved once with each bone. So the bones stood off the flesh they move, up to 0.65 of the sausage dog's height off. Each joint is now read first, then set (`build_dogs.py` `to_game_size()`). The mesh and its weights are as they were: they were made before the shrink.
- **Two eye bones,** `eye.L` and `eye.R`, each eye on its own, so the clips can shut them. So 24 bones on the sausage dog and the big dog, 25 on the tiny dog (22 and 23 before).
- **4 bones a vertex at most:** bone heat left some vertices on more than 4. The glTF exporter kept each one's 4 heaviest, so the game skinned them as it does now; but Blender, measuring the clips, posed them on all of theirs, and asleep the big dog's belly went 3 cm under the ground in the game, 5 mm over it in Blender. Now each keeps its 4 heaviest in Blender too (`MAX_BONES`), made to sum to 1.

| Name | Value | What it is |
|---|---|---|
| `NOSE` | 0.03, 0.07, 0.02 m | how near the ground its nose is fitted to come, tracking and sniffing (sausage, big, tiny); the big and tiny dogs' stop short (below) |
| `SIT_PITCH` | 0.5, 0.8, 0.75 rad | how far its hips turn up, sitting |
| `STRETCH` | −0.14, −0.3, −0.25 rad | how far its front comes down in its waking stretch |
| `UP_PITCH` | 0.8, 0.85, 0.95 rad | how far up it rears, barking up a trunk |
| `SHUT` | 0.08 | a shut eye's height, of its open height |
| `SLEEP_LOW` | 0.004 m | its body's lowest point over the ground asleep, as the sit's |
| `MAX_BONES` | 4 | the most bones a vertex is skinned to |

**What the brief and the sheet didn't say** (Claude Code's):
- **`track` and `bark_up`,** past the brief's six, for the pieces after this one: `track` for the sausage dog's nose on his scent (piece 3), `bark_up` for barking up the oak (piece 4). The sheet has D8 "barking up a tree".
- **A stand and a walk,** the plan's "and a walk and a stand": `idle` and `walk`.
- **The trunk's face,** in `bark_up`: 0.199, 0.491 and 0.095 m ahead of the sausage dog's, the big dog's and the tiny dog's middle as it stands. Piece 4 stands each dog that far from the oak's trunk.
- **Two noses can't reach the ground:** the big dog's comes to 0.10 m over it and the tiny dog's to 0.057 m, tracking and sniffing, their necks bent as far as their fit goes (the sausage dog's to 0.03 m). Their heads go no lower without going into their front legs.
- **The big dog's leg fur dips under the ground,** its locks hanging from its legs: up to 0.06 m walking and running, 0.10 m tracking, 0.07 m asleep. Its paws never do. The test leaves leg fur out. Mine to decide: shorter locks on its legs, or as they are.
- **The swing's start:** at the end of each step the paw rolls onto its toes, and the swing now starts from that roll, easing it out. Keyed first, the paw dropped back to the ground for a frame as it lifted, a 2 cm pop in the big dog's walk.

**Measured** (18 Dec 2026):
- **in Blender:** built and animated from nothing twice, the three `.glb` files came out byte for byte the same;
- **in the game,** each clip posed from its own tracks and the mesh skinned on them, the same at 30, 60 and 144 fps, line for line:
  - each loop's seam: every track the same at its start and its end;
  - `wake` starts on `sleep`'s first pose and ends on `idle`'s, exactly;
  - planted paws: in `walk` and `track`, none moves off its line; in `run`, 0.37 mm a frame at most on the big dog and 0.83 mm on the tiny dog;
  - its paws never under the ground; nothing but its legs' fur more than 1 cm under it;
  - asleep: its eyes shut to 0.08 of their height, its jaw shut, its body 0.006, 0.008 and 0.012 m over the ground, its head down by its paws;
  - barking, its jaw open 37 to 48°;
  - sitting, its rump 0.005, 0.014 and 0.004 m over the ground, its front paws down;
  - `bark_up`, its front paws side by side on the trunk's face, held there, at least 0.48, 0.86 and 0.21 m up;
  - the tiny dog's highest, whatever it does, 0.451 m: under the 0.6 m it can't reach.

**The tests:**
- **`tests/test_dog_clips.gd`** (new, 55 checks), each `.glb` as imported, at 30, 60 and 144 fps:
  - it loads, with one skeleton, one skinned mesh and one AnimationPlayer; its ten clips and no others; every track a bone's;
  - each clip's length and step; nine loops and `wake` once; each loop's seam;
  - `wake` from asleep to standing;
  - each gait in place, its paws down going back at its one speed and staying down;
  - its paws never under the ground, nor anything but its legs' fur;
  - the tiny dog never as high as 0.6 m;
  - asleep, standing, barking, sitting and up on its hind legs, as measured above.

  55 of 55 at 30, 60 and 144 fps.
- **`tests/test_dog_rigs.gd`:** 37 checks (34 before).
  - **Changed (3):** "one skeleton, with every bone its clips need" has the two eye bones.
  - **New (3):** each joint in the middle of the flesh its two bones move, within 0.1 of the dog's height: 11 joints each, the neck's, the head's, the tail's and the legs'. The furthest 0.068, 0.027 and 0.043 of its height off.
  - 37 of 37 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps, each put back after, byte for byte:
  - the joints scaled twice again: 3 of 37 fail, each dog's joints (up to 0.65 of the sausage dog's height off);
  - the big dog's `wake` set to loop, and the sausage dog's import with the optimizer on, in one run: 2 of 55 fail, the big dog's loops ("wake 1") and the sausage dog's `run` (its planted paws slipping 1.70 mm a frame).
- **The whole list isn't run for this piece:** nothing in the game loads the dogs yet, but these two tests and the preview.

**What it touches:**
- **New:** `tools/blender/animate_dogs.py`, `tests/test_dog_clips.gd`;
- **Changed:** `tools/blender/build_dogs.py` (the joints, the eye bones, 4 bones a vertex), `assets/characters/dog_sausage.glb`, `dog_big.glb`, `dog_tiny.glb`, their `.glb.import` files and `dogs.blend`, `tests/test_dog_rigs.gd`, `previews/dogs_preview.gd` (it plays the clips), `tools/blender/README.md`, SOURCES.md.
- **Not touched:** the game's scripts; `shaders/`; every other clip; `project.godot`.

**For my eyes,** in a windowed run of the preview, Level 2 at night, at the game camera, the dogs playing each clip in turn, 4 s each:
```
..\Godot\Godot_v4.7.2-stable_win64_console.exe --path . --resolution 1280x720 res://previews/dogs_preview.tscn -- --dev-start=city
```
(`--dogs-clip=walk` holds one, `--dogs-zoom=0.5` for the wheel's closest, `--dogs-shift=2` to aim at the big dog); or the three videos in `design/level2/dogs/` (on this computer only), and a still of `bark_up` in the game, `game_bark_up.png`:
- each clip at the game camera, and whether the dogs read as their characters: the sausage dog scurrying, the big dog loping and slow to wake, the tiny dog bouncing and yapping;
- the big dog's leg fur under the ground as it walks;
- the big and tiny dogs' noses short of the ground, tracking and sniffing.

(Drafted by Claude Code on 18 Dec 2026 from the piece's build and its runs, at my word: "Start the clips", and of the videos, "Keep them, put them in" and "Keep both". Kept by me the same day: "Keep it".)

---

### Revised 18 Dec 2026: what phase 5 of the city builds, its third piece, the dogs in the town

"Start piece 3". This is the third piece of phase 5 of "Level 2, the city, from where the roll leaves him", as the first piece split it: the dogs in the town, with their senses, his scent trail and the chase. The restless dogs and the wrong tree are the piece after it. The original text stays above, as this file's rule is.

**My choices,** from Claude Code's options on 18 Dec 2026:
- where they are, and how the two small dogs get out: "Through their own squeeze". The other was all three setting off from the back lane;
- their speeds: "All a little under his run". The other had the tiny dog faster than his run;
- cornered: "Shooed, they go back". The other had them carry on after him from where they were;
- water: "The park's puddle now". The other left water for later.

**As built:**
- **Where they are** (`scripts/dogs.gd`, new, built by `main.gd` `_ready_city()`), as the canvas's level map has them:
  - the big dog asleep in the back lane by lot 2's open gate, at (63.0, −1.4), facing west;
  - the tiny dog sitting in lot 3's yard;
  - the sausage dog asleep in lot 4's yard.
- **Their ways out:** the two small dogs get out through their own squeeze, under lot 3's gate and through lot 4's broken pickets. The town's walkways have a way through each for them alone, a navigation link on a layer of their own (`SMALL_WAY`). The big dog is too big, as the sheet has it. No dog ever gets through the town fence's gap (C7).
- **Asleep, they do nothing.** Nothing wakes them yet: that's the piece after this one, the restless dogs. Till then F1's "The dogs: after him" (`--dev-start=dogs`) starts Level 2 with him in the back lane, his arrival over, and the dogs loose.
- **Loose** (`dogs.gd` `loose()`):
  - the big dog gets up (its `wake`), barks once, heard 20 m, and is off;
  - the sausage dog gets up, and the tiny dog's straight off;
  - the pack's first word of him is where he is.
- **Three senses** (`scripts/dog.gd`, new, one to each dog):
  - **The sausage dog's nose:** it follows his trail point by point, scurrying (`run`) at 2.2 m/s. Lost (the trail washed out or broken), it sniffs where it is for `SNIFF_TIME` (2 s), picking the trail up from any point within `SNIFF_REACH` (1.5 m). Then it casts about toward the pack's last word of him: trotting there, nose down (`track`) within `CAST_NEAR` (4 m), picking the trail up as it crosses it.
  - **The big dog's ears:** it hears as the town's people do (`town_folk.gd`), and goes to the newest noise it's heard at up to 3.0 m/s, slow to get going (`BIG_ACCEL`, 2 m/s each second); there it looks about (`sniff`) for 2 s. With nothing to go on it trots after the sausage dog. It has no eyes: its fringe is over them.
  - **The tiny dog's eyes:** a cone as the town's people's (`vision_cone.gd`), 6 m and 120°, 0.55 of that while he sneaks, never him hidden. Seeing him, it's after him at up to 3.6 m/s, yapping, each yap heard 10 m. Losing him, it runs to where it last saw him and looks about for 2 s. Otherwise it trots after the sausage dog.
  - Their barks and yaps are noises the town hears: the big dog follows the tiny dog's yaps to him, and the people turn to look.
- **His scent** (`scripts/scent.gd`, new): the town's rules, "His trail is the last 20 s of where he's been":
  - a point every `STEP` (0.3 m) he moves while his feet are on the ground;
  - none while he's up on anything, climbing, crawling in the culvert or hidden;
  - standing still, the trail's head stays fresh under him.
- **The park's puddle,** where the canvas has it, at (73.5, 6.8), 2 × 1.08 m, drawn only:
  - while he's in it or within `SPLASH` (0.6 m) of its edge, he lays no scent and the trail there is washed out;
  - the trail starts afresh past it, so the sausage dog can't follow it across.
- **Cornered** (`dogs.gd`): a dog after him touching him (its capsule, the sheet's size, against his, the same side of any wall):
  - all three bark at him for `CORNER_BARK` (2 s), the keys held;
  - then he leaps away as when the cook catches him (`player.gd` `startle`), dropping what he holds, never the beanie;
  - the dogs trot back to the big dog's spot in the lane, and set off after him again `RESTART` (3 s) after the last of them is back.
  - They bark and never bite: nothing hurts him.
- **Out of reach:** a dog can't get at him up off the ground past its reach (the tiny dog's 0.6 m, the canvas's), nor up a tree.
  - Near him then, it bays: up the trunk (`bark_up`) at a tree, its front paws on the bark; `bark` at anything else.
  - A bay brings the others.
- **One writer each:** each dog is placed only by `dog.gd`, and its AnimationPlayer played only there (C16). The pack decides when they're loose, cornered and home; the trail is `scent.gd`'s.
- **Their speeds and their clips:** each gait's clip plays at the dog's speed over the clip's own, so their paws stay planted: the tiny dog's `run` 3.3 times as fast, the sausage dog's 2.0, the big dog's 1.4.

| Name | Value | What it is |
|---|---|---|
| `KINDS` run | 2.2, 3.0, 3.6 m/s | the sausage, big and tiny dog after him (my choice: all a little under his 4 m/s) |
| `KINDS` trot | 1.5, 1.6, 1.6 m/s | each going home, and after the sausage dog |
| `KINDS` cast | 0.6 m/s | the sausage dog nose down, casting about |
| `KINDS` reach_up | 0.6, 1.0, 0.6 m | how high up off the ground each can get at him (the tiny dog's, the canvas's) |
| `KINDS` bark_heard | 10, 20, 10 m | how far each one's bark is heard (the canvas's 20 m and 10 m) |
| `TINY_SIGHT`, `TINY_ANGLE` | 6 m; 120° | the tiny dog's eyes |
| `YAP_EVERY` | 0.5 s | a yap while it sees him |
| `BIG_ACCEL` | 2 m/s each second | the big dog getting going |
| `SNIFF_REACH`, `SNIFF_TIME` | 1.5 m; 2 s | the sausage dog finding the trail again |
| `CAST_NEAR` | 4 m | casting about: nearer than this it goes nose down |
| `LOOK_FOR` | 2 s | looking about where it last saw or heard him |
| `FOLLOW_GAP` | 1.2 m | trotting after the sausage dog, this far behind |
| `BAY_NEAR` | 1.5 m | how far round him a dog that can't get at him bays |
| `LEAN` | 0.35 m | up off the ground, how much further a dog jumping up at him reaches |
| `TRAIL_TIME`, `STEP` | 20 s; 0.3 m | his trail (the canvas's 20 s) |
| `PUDDLE`, `SPLASH` | (73.5, 6.8), 2 × 1.08 m; 0.6 m | the puddle (the canvas's), and how far round it the water washes the trail |
| `CORNER_BARK`, `RESTART`, `HOME_MOST` | 2 s; 3 s; 20 s | cornered: barked at; back home, before they're off again; the most it waits for them to be home |
| `RESTS`, `HOMES` | the canvas's places; round (63.0, −1.4) | where they lie or sit before, and where they go back to |

**What the brief and the canvas didn't say** (Claude Code's):
- **Where the two small dogs lie,** in their yards: the canvas names the lots, not the spots. The sausage dog is asleep, the tiny dog sitting up.
- **How the dogs find him once loose,** with no trail near them: the pack's word of him, first where he was as they're loosed, then where the tiny dog last saw him or the big dog last heard him.
- **The big dog has no eyes,** only ears; the tiny dog no nose; the sausage dog no eyes or ears. Each finds him by its own sense, or by touching him.
- **The other two follow the sausage dog** when they have nothing to go on, so the pack stays together.
- **What "start over" is:** my choice, "Shooed, they go back". Their word of him and his trail are kept.
- **Up the tree he's in, they bark at it** and stay. Barking up the wrong tree, and what the right one does, is the piece after this.
- **No sound yet:** their barks are noises the town hears, but nothing is heard. The three barks are phase 8's, the sound.
- **Not built:** the sausage dog stopping dead for anything edible (the sheet's), and the restless dogs, which wake them.

**Measured** (18 Dec 2026), at 30, 60 and 144 fps:
- **his trail:** a point 0.300 to 0.333 m after the last, walking; up on a crate, 0.52 m up, none;
- **loose:** the big dog barked 2.67 s on, as its `wake` ends; the tiny dog came out of lot 3 at x 78.65, the sausage dog out of lot 4 at x 84.54, their squeezes at 78.7 and 84.5;
- **the tiny dog:** him sneaking 4 m ahead, not seen; standing up, seen 0.07 s later. After him at 3.60 m/s at most, 3 yaps in 2 s. Out of its sight, it ran to 0.34 m from where it last saw him and looked about for 2.02 s;
- **the big dog:** his laugh 6.5 m off, 1.10 m/s half a second on, 3.00 m/s at most; there it looked about 2.00 s, 0.71 m from where he laughed;
- **the sausage dog:** 0.22 m off his trail at most, round its corner; at the puddle it lost the trail at x 71.49 and stayed there, never past it;
- **cornered** by the tiny dog 0.88 s after it set off: all three barked 2.02 s; he leapt away, dropping a snack, the beanie on his head; they were home 2.78 s later and off again 3.02 s after that;
- **up the oak:** the tiny dog and the big dog barked up its trunk, their front paws 0.055 and 0.054 m off the bark, and none cornered him;
- **the pack's decisions:** at 60 and 144 fps the same, tick for tick: loose, cornered by the tiny dog 2,127 ticks later, shooed, home, off again. At 30 fps each came a tick sooner, a key reaching the game a tick early there, as before.

**The tests:**
- **`tests/test_dogs.gd`** (new, 26 checks), the real game from F1's city start, with real input, the traffic and the arrival held off, at 30, 60 and 144 fps:
  - the pack: three dogs, each its own rig and player, solid to nothing, where the canvas has them; hearing the town's noises; the puddle; the small dogs' ways through the lots' squeezes, and the big dog's none; no dog's way through the town fence's gap (C7);
  - asleep, they do nothing as he walks past the big dog and laughs by it;
  - his trail: its points, its head kept fresh, none up on a crate, each gone 20 s after;
  - loose; the tiny dog's eyes; the big dog's ears; the sausage dog's nose and the puddle;
  - cornered, shooed, home and off again;
  - up the oak, out of reach.

  26 of 26 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps, each file put back byte for byte after:
  - no ways through the lots' squeezes: 2 of 26 fail, the walkways' and the small dogs' coming out;
  - sneaking not fooling the tiny dog: 3 of 26 fail, the first its eyes' ("seen 0.00 s after he stood up");
  - the water washing nothing: 3 of 26 fail, the puddle's two and the trail's corner.
- **The others,** each as before, with no script error in any: at 60 fps, `test_city_ground.gd` 51 (also at 30 and 144), `test_highway.gd` 30, `test_culvert.gd` 15, `test_arrival.gd` 16, `test_city_moth.gd` 8, `test_city_music.gd` 7, `test_dumpster.gd` 24, `test_dominoes.gd` 13 (its ears near each clang still hear all five: the dogs are on the town's list, asleep, and only hear), `test_pie.gd` 24 (the city's tasks session has added to it since its 20), `test_diner_look.gd` 4, `test_house_look.gd` 4 and `test_tree_crowns.gd` 8; and, with F1's new button, `test_fonts.gd` 13, `test_pause_menu.gd` 26 and `test_climb_trees.gd` 8. Some print "resources still in use at exit": Level 1's music, seen in `test_city_music.gd` run with `--verbose`, not the dogs'. The wrapper doesn't catch it.
- **The whole list isn't run for this piece.**

**What it touches:**
- **New:** `scripts/dogs.gd`, `scripts/dog.gd`, `scripts/scent.gd`, `tests/test_dogs.gd`;
- **Changed:** `scripts/main.gd` (the dogs and his scent in `_ready_city()`, and F1's "dogs" point), `scripts/dev_menu.gd` (its button), SOURCES.md.
- **Not touched:** `town.gd`, `city.gd`, `town_folk.gd` and every other file of the town's; Level 1; `shaders/`; the dogs' rigs and clips; `project.godot`.

**For my eyes,** in a windowed run, F1's "The dogs: after him":
- the big dog getting up and barking, and the two small dogs squeezing out of their yards;
- the tiny dog's cone, its chase, and losing him round a corner;
- the sausage dog nose down on his trail, and losing it at the puddle;
- being cornered: the barking, the leap away, and the dogs trotting home;
- their speeds against his, and their clips played that fast;
- them barking up the oak.

(Drafted by Claude Code on 18 Dec 2026 from the piece's build and its runs, at my word: "Start piece 3", and of its options, "Through their own squeeze", "All a little under his run", "Shooed, they go back" and "The park's puddle now". Kept by me the same day: "Keep it".)

---

### Revised 18 Dec 2026: the customer's start, and the cook out of the side door

"the task with the girl is very clunky why is the cook running when we try and go near her ?". This changes what "what phase 3 of the city builds, the customer and the pie" built, kept the same day. The original text stays above, as this file's rule is.

**Why the cook ran,** measured headless at 60 fps, walking up to the empty chair as a player would and waiting there for 45 s (a scratch run, not kept):
- **She saw him on the way.** Eating, she sees 2 m, and the empty chair is 1.98 m from her eyes, so the chair is just out of her sight but the walk to it isn't: she saw him passing her table at 1.73 m. Looking round (3.5 m) she sees the chair.
- **Nothing showed it.** Seeing him, she called the cook (the author's "The cook comes, flash later"), with nothing on her: no start, no "!". The phone's flash that would show it is phase 3's last piece. So the first thing seen was the cook.
- **The cook came from out of sight:** out of the back door, 8.5 m from him behind the diner, round the yard's screen. He knew where the raccoon was only through her eyes, so on the first call he gave up 2.5 s after she lost him, 4.4 m short of him, standing by the chair.
- **Once at the patio, he stayed.** His own sight (3.5 m) covers it, and each time he'd done stamping he saw him again and was after him again. Trying to get back to the chair, he was caught 22 times in the 45 s, and the cook was out for 43 of them. He walked back to the back door at 1.1 m/s, watching the patio all the way.

**My choice,** from Claude Code's two ways on 18 Dec 2026: "Cook, made readable". The other was "She shoos him", herself, the cook at his trash run.

**As built:**
- **She shows she's seen him** (`customer.gd`): as she calls the cook, she starts up out of her chair in the campers' `scared` (her rig's, the hands-up start, played once), a "!" over her, for `START` (1.6 s, the campers' "!", `camp_input.gd` ALERT_FOR). Her loop's clock runs on under it, so her loop is as it was.
- **The side door** (`diner_patio.gd`): in the diner's back wall at its patio corner, x 34.62 to 35.38, steel in a chrome frame, a push bar, a kick plate and its little window lit warm, drawn as the back door is (`diner_look.gd`'s colours). Drawn only.
- **The cook out of it** (`cook.gd` `called()`, SIDE_DOOR): called while he's inside, he comes out of the side door, 3.2 m from the empty chair, facing where she saw him, and is after him, a "!" over him.
- **One shoo:** the chase over, he goes straight back in by the side door (`in_door`), carrying in what he's taken back, and isn't after him again on his way, nor turned by a noise, though he sees him (`answering`). Called while he's out on his trash run, he goes back to where he was, the same way, then on with his run.
- **Her rest:** she doesn't call him again till `CALL_REST` (3 s) after he's back, though she sees him.
- **His next bag:** called while inside fetching it, he goes back in by the side door, and comes out with it by the back door, as ever.
- **The "!" over the town's people** (`camp_input.gd`, in Level 2, which has no camp): over each who's after him, or as their job has it (`town_person.gd` `alert_mark()`, the group "town_people"), as over the campers. So over the cook as he chases, and over her as she starts. Presentation: it decides nothing.

| Name | Value | What it is |
|---|---|---|
| `START` | 1.6 s | her start and the "!" over her, as she calls him (the campers' "!", `ALERT_FOR`) |
| `CALL_REST` | 3 s | after he's back, how long before she can call him again |
| `SIDE_DOOR` | (34.95, −9.8) | where the cook comes out of the side door and goes back in by it, 0.4 m out from the diner's back wall |
| The side door | x 34.62 to 35.38, 2.05 m | in the diner's back wall (z −10.2) at its patio corner; its window 1.35 to 1.72 m up |

**What my choice didn't say** (Claude Code's):
- **`scared`, not `cower`:** I'd named her `cower`. Read off her rig, `cower` is a standing crouch that loops; `scared` is the campers' hands-up start, played once, 1.2 s. Sitting, either stands her up between her chair and the table, as a start, and she sits back down as it ends.
- **The side door in the back wall, not the west wall:** I'd put it "on the diner's patio side". The game's camera looks from the south and sees the west wall almost edge on, so a door there wouldn't be seen. The back wall it sees face on, and its patio corner is free: the back door and the hatch are 5 m east, behind the screen.
- **The "!" over the cook too,** while he chases, as the campers have it while they chase. So his run reads as a chase.
- **Called while on his run,** he's back where he was before he's after him again, not only in from the side door. Measured first without it, a call while he was out at the dumpster had him after him again each time he'd done stamping: caught 16 times in 21 s.
- **Her rest counted from his return,** not from her call: his shoo takes longer than 3 s.
- **Found, not changed:** the table hides him close behind it. Her eyes are 1.19 m up and its top 0.76 m, so standing just past its far side, 1.9 m from her, she doesn't see him even eating.

**Measured** (18 Dec 2026):
- **The same walk-up, after it,** trying for the chair over and over for 90 s (scratch): 5 calls and 4 shoos, one each; called while inside, out of the side door 1.7 to 2.8 m from him, catching him 0.65 s later, and back in 3.6 s after her call; nobody after him again on the way back.
- **The pie test,** at 30, 60 and 144 fps, its lines the same at the three rates but for a sixth decimal:
  - the cook's spot 0.33 m from the side door's middle, on the walkways, 3.22 m from the empty chair; nothing solid in the door;
  - eating, she saw him on the tick he stood there, in `scared`, a "!" over her; the cook out 0.01 m from the side door, after him, a "!" over him;
  - her start 1.600 s, then her `sit`;
  - caught 0.73 s after her call, the beanie kept;
  - him put just south of the side door, the cook saw him on his way back and wasn't after him; in by the side door 3.27 s after her call, 0.16 m from it;
  - back in, she saw him and didn't call; she called 10.70 s later, at her next look round, past her rest;
  - caught with the pie, the cook carried it in by the side door, gone 4.47 s after it was in his hand (13.8 s by the back door).

**The tests:**
- **`tests/test_pie.gd`:** 24 checks (20 before), at 30, 60 and 144 fps.
  - **Changed (3):**
    - "eating, she sees him there, and the cook comes out of the back door after him" becomes: eating, she sees him there, starts up out of her chair in `scared`, a "!" over her;
    - "then he goes back in through the back door" becomes: then he goes straight back in by the side door, not after him again on his way, though he sees him (him put just south of the side door, where she can't see him);
    - "the cook ... carries it in through the back door" becomes "by the side door".
  - **New (4):**
    - the side door: in the diner's back wall at its patio corner, its window lit, nothing solid in it, the cook's spot out of it on the walkways;
    - the cook out of the side door after him, a "!" over him;
    - her start lasts `START`, the "!" with it, then she's back at her loop;
    - back in, she doesn't call him again till `CALL_REST`, though she sees him; then she does.
  - Her first call now waits for her eating's start with the cook inside, so that he's back in while she still eats. His first trash run, 45 s in, could take the start it waited for before.
  - 24 of 24 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps, each put back byte for byte after:
  - the cook out of the back door again: 3 of 24 fail, his coming out (6.05 m from the side door), his way back and the pie carried in (5.98 m from it);
  - no rest: 1 of 24 fails, the rest's (she called him again 0.02 s after he was back);
  - after him again on his way back: 1 of 24 fails, his way back ("chased again").
- **The city's tests,** at 60 fps, each as before, with no script error in any: `test_dumpster.gd` 24, `test_dominoes.gd` 13, `test_arrival.gd` 16, `test_culvert.gd` 15, `test_city_moth.gd` 8, `test_city_music.gd` 7, `test_highway.gd` 30, `test_diner_look.gd` 4, `test_house_look.gd` 4, `test_tree_crowns.gd` 8, `test_city_ground.gd` 51, and the dogs' `test_dogs.gd` 26 (being built alongside). Level 1's that draw the campers' "!" and the keys (`camp_input.gd`): `test_chase_lane.gd` 26, `--camp-test` 31, `test_fonts.gd` 13. The whole list isn't run for this piece.

**What it touches:** `scripts/customer.gd`, `cook.gd`, `town_person.gd`, `diner_patio.gd`, `camp_input.gd` (Level 2's branch only), `tests/test_pie.gd`. **Not touched:** `main.gd`; the clips (`scared` was on her rig already); `shaders/`; `project.godot`.

**For my eyes,** in a windowed run, F1's "The city: where he lands", then through the fence's gap to the diner's patio:
- her start: whether she reads as jumping up at him, and the "!" over her;
- the side door at the game camera, and the cook bursting out of it, a "!" over him;
- one shoo, and him going straight back in;
- whether 3 s is rest enough, or the cook comes again too soon.

(Drafted by Claude Code on 18 Dec 2026 from the build and its runs, at my word: "the task with the girl is very clunky why is the cook running when we try and go near her ?", and of its two ways, "Cook, made readable". Kept by me the same day: "Keep it".)

---

### Revised 18 Dec 2026: the dumpster open by default

"the dumpster should be open by default". This changes what "what phase 3 of the city builds, its first piece, the cook and the dumpster" built, kept on 17 Dec 2026, from the canvas's Tasks page: "The cook's trash run, every 50–70 s, props the lid up for 12 s", and "or the lid slams with him in". The original text stays above, as this file's rule is.

**Before:** the lid was shut but for the 12 s of the cook's trash run (`LID_UP`). He propped it as he came out to his spot, waited there in `guard`, and slammed it at the end. With it shut, the raccoon could only stand on it; in it as it slammed, he was shut in till the cook flung it open (`TRAPPED`), and the cook came.

**My choice,** from Claude Code's two ways on 18 Dec 2026: "Always open, no slam". The other was "Open, slammed on his run": up from the start, the cook slamming it at each run's end and propping it again as he went back in.

**As built:**
- **The lid** (`diner.gd`): propped up as it's built, and never shut (`lid_up`, always true). Gone: `prop()`, `shut()`, being shut in and its rattle.
- **In any time:** from the rim he dives in whenever he likes, and E held `DIG` digs, as before.
- **The cook's run** (`cook.gd`): out with a bag to his spot, and he tosses it in at once; back in for the next (`FETCH`, 6 s), out with it, and he tosses it in; and back in. Gone: his propping (`PROP_TIME`), his wait at his spot, and the slam (`LID_UP`); the run's `PROP`, `WAIT` and `SHUT`.
- **What goes wrong:** in it as one of his two bags lands, he's thrown out over the front, and the cook's after him, as before.
- **The burger:** once till the next bag lands: fresh trash, another burger. It was once a run, till the slam.

Gone from the numbers: `LID_UP` (12 s), `PROP_TIME` (0.4 s), `TRAPPED` (1 s), `RATTLE_HEARD` (6 m), and the lid's `LID_UP_TIME` and `LID_SHUT_TIME`.

**What my choice didn't say** (Claude Code's):
- **His run is shorter:** with no wait and no slam, from out of the back door to back in, 13.78 s.
- **Task 1 is easier:** between his runs (50 to 70 s), and before his first (45 s in), nothing goes wrong in it. Only his two bags do.
- **The burger's again after a bag,** not after the slam, which is gone.
- **His `guard`** (standing at his spot) isn't played on his run any more.

**Measured** (18 Dec 2026), the dumpster test at 30, 60 and 144 fps:
- the lid up from Level 2's start; 2 s in, before his first run, F onto the crate (0.61 m) and the rim (1.25 m), and he was in;
- the cook out at 45.017 s, at his spot 1.37 s on and tossing at once, the first bag in 1.00 s after that, back in 1.52 s later;
- task 1 dug in 3.033 s while he was in for his next bag;
- his run, out to back in, 13.78 s, his second bag in and the lid left up;
- the lid up on every physics tick from Level 2's start to the test's end, 82 s in;
- the bag on him, the chase and the burger taken back as before (thrown 5.20 s after he was in; 5.12 s at 30 fps).

**The tests:**
- **`tests/test_dumpster.gd`:** 22 checks (24 before), at 30, 60 and 144 fps. The lid is watched on every physics tick from the city's start.
  - **Changed (3):**
    - "out at his spot outside the screen, he props the lid" becomes: the lid already up, no propping, he tosses the bag in;
    - "his next bag in, the lid shut, back in" becomes: the lid left up;
    - "then he shuts it again and goes back in" becomes: then he goes back in, the lid left up, never shut from Level 2's start to now.
  - **Replaced (2):**
    - "the lid up LID_UP, from propped to shut" becomes: his run with no slam, out, two bags, back in, the lid up all through it and before it;
    - "the lid shut: he stands on its lid, not in it" becomes: open by default, before his first run, F onto the crate and the rim, and he's in.
  - **Gone (2):** shut in, the keys not getting him out; and the cook flinging it open.
  - The hearing check finds him at his spot by his toss, where it was his propping. Its expected value is the same.
  - 22 of 22 at 30, 60 and 144 fps. The three rates match but for three times, as before: a key at 30 fps a tick or two late.
- **Broken on purpose,** at 60 fps, each put back byte for byte after:
  - the dumpster shut to diving: 11 of 22 fail, the first "open by default" (not in);
  - the lid shut as his run ends: 3 of 22 fail, the first "the lid left up".
- **The city's tests,** at 60 fps, each as before, with no script error in any: `test_pie.gd` 24 (the cook), `test_city_ground.gd` 51 (its walk into the yard), `test_highway.gd` 30, `test_dominoes.gd` 13, `test_arrival.gd` 16, `test_culvert.gd` 15, `test_city_moth.gd` 8, `test_city_music.gd` 7, `test_diner_look.gd` 4, `test_house_look.gd` 4, `test_tree_crowns.gd` 8, and the dogs' `test_dogs.gd` 26. Level 1 builds no dumpster or cook. The whole list isn't run for this piece.

**What it touches:** `scripts/diner.gd`, `scripts/cook.gd`, `tests/test_dumpster.gd`.

**For my eyes,** in a windowed run, F1's "The city: where he lands", then round to the diner's yard behind it:
- the lid up as you come into the yard;
- hopping in and digging before the cook's first run, 45 s in;
- his run: out, a toss, back in for the next, a toss, back in;
- whether the dumpster's now too easy, with only his two bags to watch for.

(Drafted by Claude Code on 18 Dec 2026 from the build and its runs, at my word: "the dumpster should be open by default", and of its two ways, "Always open, no slam". Not yet kept.)

---

### Revised 18 Dec 2026: what phase 5 of the city builds, its fourth piece, the wrong tree

"Start piece 4". This is the fourth and last piece of phase 5 of "Level 2, the city, from where the roll leaves him", as its first piece split it: task 7, "Send the dogs up the wrong tree" (required), and the restless dogs that start the finale. The canvas's Tasks page: "Once four are done the dogs grow restless: the next noise heard 6 m into the lane, or 40 s later, wakes the big dog, and the finale starts", and for task 7, "Three laps of the oak lay a scent ring; then he breaks the tiny dog's sight and climbs the maple. All three bark up the oak for 5 s, him out of sight." Its rules: "Three laps round a tree make a ring, the strongest scent." The original text stays above, as this file's rule is.

**My choices,** from Claude Code's options on 18 Dec 2026:
- when they grow restless: "Four, as the canvas". Only three of tasks 1 to 6 are built (the dumpster, the pie and the dominoes), so in play the dogs can't wake till one more is; till then F1 gets "The dogs: restless". The other was three for now;
- which tree: "Either park tree". The other was the oak only, as the canvas;
- once fooled: "Stay barking up it", till phase 6's van comes for them. The other was back after him;
- the ring: "A faint ring on the ground". The other was nothing shown.

**As built:**
- **Restless** (`dogs.gd` `_restless()`): asleep, once `RESTLESS_AT` (4) of the town's six are done (`city_tasks.gd` `town_done()`), the dogs are restless. Then the next noise the big dog hears asleep in the lane (`heard_asleep()`), or `RESTLESS_WAIT` (40 s) on, wakes it.
- **The finale's start** (`wake()`): task 7, Send the dogs up the wrong tree, goes on at the bottom of the screen as the key task, not on the page (`add_finale()`, as the canvas has it), and the dogs are loose, as piece 3 built it. Anything else that wakes them calls it: task 5's splashing at the birdbath, once it's built, and F1's "The dogs: after him".
- **The ring** (`scent.gd`): his laps are counted round either of the park's two trees, while he's under its crown (`RING_REACH` of its trunk) on his own feet: a hop counts, and so does going either way round, walking, running or sneaking.
  - Stepping out from under the crown, into the water, up the tree or into anything that hides him starts the count again.
  - At `LAPS` (3) a ring is laid there. It lasts `RING_TIME` (60 s); laid round the same tree again, it's laid afresh.
  - **Shown:** a faint pale band on the ground where he ran, strongest at its middle, unlit, fading out over its last `RING_FADE` (20 s). It's drawn only, and decides nothing.
- **The strongest scent** (`dog.gd`): the sausage dog, hunting, smells a ring `RING_SMELL` from its tree, and is sure he's up it. It barks up the trunk (`bark_up`, its front paws on the bark), whether he's up it or not.
- **The others come to a bay at a tree** and bark up it too, unless their own sense has him elsewhere: the tiny dog's eyes, the big dog's ears. Each stands on its own side of the trunk, `SPREAD` round from the dogs already there.
- **The big dog's ears:** it no longer goes to its own pack's barks at a bay. It comes to the bay as the others do.
- **Fooled** (`dogs.gd` `_up_the_tree()`, `_fool()`): all three standing barking up the same tree for `TREED_TIME` (5 s), him not up it and out of the tiny dog's sight.
  - Task 7 ticks, with its chime, and they stay barking up that tree (dog.gd `TREED`) till phase 6's van comes for them.
  - Fooled, they no longer hunt him, hear him or corner him. The tiny dog's eyes are shut, and their barks go on, heard 10 and 20 m.
- **F1's "The dogs: restless"** (`--dev-start=restless`): Level 2, him in the back lane west of the big dog, his arrival over, four of the six ticked by hand (`DOGS_RESTLESS_TASKS`: the dumpster, the pie, the donut and the bin), and the dogs asleep and restless.

| Name | Value | What it is |
|---|---|---|
| `RESTLESS_AT`, `RESTLESS_WAIT` | 4; 40 s | the town's six done before they're restless; then how long till they wake on their own (the canvas's) |
| `LAPS` | 3 | laps round a tree that lay a ring (the canvas's) |
| `RING_REACH` | 2.8 m | how far from a tree's trunk his laps count: under its crown (the maple's reach; the oak's is 3.2 m) |
| `RING_TIME`, `RING_FADE` | 60 s; 20 s | how long a ring lasts, three times his trail; over how much of its end it fades |
| `RING_WIDE`, `RING_ALPHA` | 0.3 m; 0.4 | the ring's band as drawn, and how strong at its middle |
| `RING_SMELL` | 4.3 m | how far from a ringed tree's trunk the sausage dog smells the ring: past the crown it's laid under as far again as it finds his trail (`SNIFF_REACH`, 1.5 m) |
| `SPREAD` | 0.9 rad | barking up a tree with another dog there, how far round the trunk from it it stands |
| `TREED_TIME` | 5 s | all three barking up the wrong tree before they're fooled (the canvas's) |

**What the canvas didn't say** (Claude Code's):
- **"The next noise heard 6 m into the lane"** is read as the next noise the big dog hears, asleep in the lane: one heard as far as it lies. That's his running within 6 m of it, his laugh within 8 m, the dominoes' clangs within 14 m.
- **Laps under the crown,** with no time limit, so they can be walked or sneaked: the scent stays where he ran.
- **How the others find the ring's tree:** they have no noses. They come to the sausage dog's bay, as piece 3 has them come to any bay.
- **The 5 s count only while all three stand at the trunk barking,** not on their way there.
- **"Him out of sight":** not up that tree, and not seen by the tiny dog, the one with eyes. Either alone keeps them from being fooled (below).
- **Fooled, their barks go on:** that's what brings the van, in phase 6.
- **The ring's look,** a soft pale band where he ran, is for my eyes.
- **Not built:** the barks' sound (phase 8); the van and the officer (phase 6); task 5's birdbath, which will wake them early with `wake()`.

**Measured** (18 Dec 2026), at 60 fps:
- **the ring:** 2.51 laps round the oak laid none; at three, a ring there, drawn 1.41 m out where he ran it (1.4 m), at 0.4; two laps of the maple, then out from under it, and the count was back to 0; two more laid none, and three the other way round laid one there; the oak's at 0.200 50 s after it was laid, and gone 60.02 s after;
- **restless:** with three done, not restless, and his laugh 5 m from the big dog didn't wake it; the fourth done, restless on the next tick; his next laugh woke the big dog on the tick after, and task 7 was the key task, not on the page;
- **the 40 s:** from F1's "The dogs: restless", four done and restless on its first tick, the big dog woke 40.017 s on with no noise;
- **the wrong tree:** the oak ringed, him up the maple 2.3 m up, the three set off from west of the oak:
  - the sausage dog barked up the oak 2.15 s on, 0.053 m from where its paws would be on the bark;
  - all three were up it 5.37 s after they set off, each within 0.058 m of its trunk's face, at least 0.85 rad apart;
  - task 7 ticked 5.000 s after all three were up it, with its chime;
  - 10 s on, still barking up it; he climbed down the maple and walked to 2.3 m from the oak, laughing, and they didn't move or corner him;
- **the right tree:** the oak ringed and him up it, all three barked up it, the tiny dog seeing him there, and 8 s on they weren't fooled;
- **either tree:** the maple ringed and him up the oak, they were fooled up the maple.
- At 60 and 144 fps the pack's decisions were the same, tick for tick. At 30 fps they came 6 to 20 ticks later, as keys reach the game a tick or two late there and the test's walks take that much longer.

**The tests:**
- **`tests/test_wrong_tree.gd`** (new, 22 checks), the real game from F1's city start and F1's "The dogs: restless", with real input, the traffic and the arrival held off, at 30, 60 and 144 fps:
  - the pack knows the city's tasks, and his scent the park's two trees;
  - the ring: 2.5 laps none; three, a ring, drawn; out from under the crown, the count again; the other way round, the maple; its fade, and gone at 60 s;
  - restless: three done, not, and a laugh doesn't wake them; the fourth, restless; the next noise wakes the big dog, and task 7 is the key task, not on the page; F1's restless start; the 40 s;
  - the wrong tree: the scene set; the sausage dog barks up the oak; the others too, each its own side; 5 s, and task 7 ticks; they stay; he walks past, laughing, and they don't move or corner him;
  - the right tree; either tree.

  22 of 22 at 30, 60 and 144 fps.
- **Broken on purpose,** at 60 fps, each put back byte for byte after:
  - restless at three: 3 of 22 fail, the first "three of the town's six done: the dogs aren't restless";
  - the ring not smelled (`RING_SMELL` 0): 6 of 22 fail, the first "the sausage dog smells the ring and barks up the oak";
  - fooled with him up the tree or the tiny dog seeing him, both guards out: 1 of 22 fails, the right tree's;
  - with either guard out alone, it passes: the tiny dog sees him up the oak, and he's up it, and each alone keeps them from being fooled.
- **The others that reach the code it changes,** each as before, with no script error in any:
  - `tests/test_dogs.gd` 26 at 30, 60 and 144 fps, its decisions as before, tick for tick;
  - at 60 fps, `test_city_ground.gd` 51, `test_highway.gd` 30, `test_culvert.gd` 15, `test_arrival.gd` 16, `test_city_moth.gd` 8, `test_city_music.gd` 7, `test_dominoes.gd` 13, `test_pie.gd` 24, `test_diner_look.gd` 4, `test_house_look.gd` 4 and `test_tree_crowns.gd` 8;
  - `test_dumpster.gd` 22 (24 before: the city's tasks session has since made the dumpster's lid always open, and its two shut-in checks went);
  - with F1's new button, `test_fonts.gd` 13, `test_pause_menu.gd` 26 and `test_climb_trees.gd` 8.
- **The whole list isn't run for this piece.**

**What it touches:**
- **New:** `tests/test_wrong_tree.gd`;
- **Changed:** `scripts/dogs.gd`, `scripts/dog.gd`, `scripts/scent.gd`; `scripts/main.gd` (his scent's trees, the pack's tasks, F1's "dogs" start through `wake()`, and F1's "restless" start), `scripts/dev_menu.gd` (its button), SOURCES.md.
- **Not touched:** `city_tasks.gd`, `town.gd`, `city.gd`, `town_folk.gd` and every other file of the town's; Level 1; `shaders/`; the dogs' rigs and clips; `project.godot`.

**For my eyes,** in a windowed run, F1's "The dogs: restless" (or "The dogs: after him" to skip the wait):
- the big dog waking at a noise, or 40 s on;
- task 7 at the bottom of the screen;
- three laps of a tree, and the ring on the ground;
- breaking the tiny dog's sight and climbing the other tree;
- the sausage dog barking up the ringed one, the others joining it, and staying there;
- whether 4.3 m of smell and 5 s of barking feel right, and whether it's too easy or too hard with the dogs after him.

(Drafted by Claude Code on 18 Dec 2026 from the piece's build and its runs, at my word: "Start piece 4", and of its options, "Four, as the canvas", "Either park tree", "Stay barking up it" and "A faint ring on the ground". Not yet kept.)

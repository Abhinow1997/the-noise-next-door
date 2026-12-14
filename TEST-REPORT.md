# Test report: The Noise Next Door

`the-noise-next-door` · CSYE 7270 · Assignment 9: teach one game-AI technique

What this assignment is tested for, how, and what actually happened: the occupancy map in the game, its tutorial in `teach/`, and the checks left to my eyes. Each run gives its source revision, the Godot version (4.7.2 stable) and the renderer (Forward+ in a window; headless runs use the dummy renderer, which draws nothing), on Windows 11 Home. As with CHANGE-BRIEF.md, this file holds only the latest work. The earlier reports are in history.

## The earlier reports

| Work | What was tested | Where it is |
|---|---|---|
| The asset slice | Startup and controls, the character against its sheet, the storyboard, sound, music, muted play, the playtest and the automated check | `TEST-REPORT.md` at `2da6991` (7 Oct 2026) |
| The three Blender assets | The s'more, the pizza slice and the cooler in Godot: the asset check and the look in the asset room | `TEST-REPORT.md` at `c729e53` (15 Oct 2026) |
| The shaders and materials | The vision cone's shader, the cooler's materials and the normal-map check, with their mutations | `TEST-REPORT.md` at `62ee5fb` (1 Nov 2026) |
| The particle effects, and the bigger camp | The leaf burst and the campfire smoke (settings, state, price, GPU time, mutations, strips and play), and the camp's game checks | `TEST-REPORT.md` at `1578035` (8 Nov 2026). The game work after it is at `dc8ff17`, the last commit before the animation |
| The animation | The jump (`jump`, `jump_land`) and the moth's flutter: the baseline, pins, read-backs, mutations, a fresh import cache, the state machine, edges, frame strips, the two clocks and my checks in play | `TEST-REPORT.md` at `e21bb3a` (22 Nov 2026) |
| The pitch film, and the game since the animation | The pitch film's gates, and the game's changes to 30 Nov, each as its commit records | `TEST-REPORT.md` at `1744fe9` (30 Nov 2026). The game's work after it, to 9 Dec, is in its commits' messages, up to `829bfe1` |

Their logs stay in `logs/` where those reports cite them: the animation's are in the `logs/a7-*/` folders.

**The counts before this assignment** (`829bfe1`, 9 Dec 2026, as its logs record them): every earlier test passes, except `cost_effects.gd`, which fails 1 of 4 (the fire out), as it has since before the animation. Each test's count there is beside the final run's in `logs/a9-final/SUMMARY.txt`, at tag `a9`.

---

## The occupancy map

The plan, its rules (M1 to M7 for the map, S1 to S8 for who's sent) and its evidence split are in CHANGE-BRIEF.md, with its dated revisions. This report runs from the brief's base, `829bfe1` (9 Dec 2026), to the commit that adds it (12 Dec 2026), which changes the camp's test and nothing in the game.

### The final run

- **Where:** a clean worktree of `d8277e2`, with no `.godot/` and no camping pack, imported first (`--import`, exit 0), on 12 Dec 2026 from 17:25 to 17:34. The game's source there is as at `d95f1c6`: no later commit changes it.
- **How:** every test through `scripts/run-test.sh`, three at a time, except the camp's map, `teach/`, the cost and the two on the real clock, which ran alone. The summary and every log are in [logs/a9-final/](https://github.com/Abhinow1997/the-noise-next-door/tree/a9/logs/a9-final), at tag `a9`; on main they're consolidated in [logs/CONSOLIDATED.md](logs/CONSOLIDATED.md).
- **The camp's test, run again:** the first run found two things in the test itself: its cone check blamed the wrong camper, and its decisions were logged with the camping pack (both below). Both were changed in the test alone. It ran again in the same worktree, one rate at a time, then with the pack in the checkout, on mains power, the six ending at 18:22. Its rows here are the worktree's. The checkout's logs are in [logs/a9-final/with-pack/](https://github.com/Abhinow1997/the-noise-next-door/tree/a9/logs/a9-final/with-pack).
- **The new tests,** all passing:

| Test | What it checks | Rates | Checks |
|---|---|---|---|
| `tests/test_occupancy_map.gd` | The map alone, on small made-up grids | 30, 60, 144 | 20 |
| `tests/test_camp_leads.gd` | The camp's map, its leads and F3, through the real level and real input | 30, 60, 144 | 105 without the camping pack; 106 with it |
| `tests/test_teach.gd` | `teach/`: its two projects, their checks, and four wrong answers | 60 | 14 |

- **The earlier tests,** 70 runs: every one at the count it had at `829bfe1`, but for two that skip the camping pack's checks without it, as they're written to: `test_camp_food.gd` 13 of its 16 and `test_solid_props.gd` 4 of its 10, at 30, 60 and 144 fps. `cost_effects.gd` fails 1 of 4 (`effect_b`, the fire out), as it did there. The two on the real clock, `--waves-test` and `--title-test`, pass in real time.
- **One measured differently, at the same count:** `test_box_scare.gd`, 30 checks at 30, 60 and 144 fps. With one man sent to each noise, the camper now carries the box away, so its height in his hands is measured from 0.5 s into his walk, once he's up out of his bend. The limits are as they were. CHANGE-BRIEF.md, "Revised 10 Dec 2026: when a lead's done, and the man sent"; my choice: "Measure from when up".
- **Lines the wrapper doesn't catch:** `ERROR: Invalid polygon data, triangulation failed`, 10, 51 and 127 times in the camp's test at 30, 60 and 144 fps. It's the "!" over an alarmed camper, on the headless 64 × 64 canvas, not the map (CLAUDE.md, "Headless facts").

### The rules, and the checks that hold them

| Rule | Checked by | Result |
|---|---|---|
| M1 the sum | The map's test, over 120 updates; the camp's test, after every update in the camp | Pass |
| M2 walls and corners | The map's test: a walled-off room, both ways, and a wall drawn corner to corner, 200 updates each | Pass |
| M3 the front | The map's test: n steps after n updates, and none further, n = 1 to 8 | Pass |
| M4 the map and the cone agree | The camp's test: every cell cleared exactly when a camper's cone would see him standing in it, and the bush only from `PEEK` | Pass |
| M5 all cleared | The map's test: all of it off the map, no NaN, nothing divided by zero | Pass |
| M6 a noise in a cleared cell | The map's test: `HEARD` on its disc all the same | Pass |
| M7 seen | The camp's test: all of the chance on his cell, and every lead dropped, on the tick he's seen | Pass |
| S1 one man, the shortest walk, on the tick | The camp's test: a laugh all three men hear, and a laugh by the bush | Pass |
| S2 the others look from where they stand | The same two: each stays within 0.5 m till he goes back | Pass |
| S3 two noises, two men | Two laughs more than `CLAIM` apart; three laughs, three men | Pass |
| S4 a noise near a lead moves it | Footfalls: each within `CLAIM` moves the lead, its man goes on, and nobody else is sent | Pass |
| S5 nobody free heard it | `--tasks-test`'s laugh checks, unchanged (48) | Pass |
| S6 the man sent | Within 1.5 m of the noise, or 1.25 m of the bush's middle; he looks about for `LOOK_TIME` facing the likeliest cell within `LEAD_NEAR`, then goes back | Pass |
| S7 after a lost chase | Round a tent: the head-scratch for `SEARCH_TIME`, then two looks, each within `AFTER_NEAR`, for `AFTER_LOOK`, more than `CLAIM` apart. In the open: nowhere left, so straight back | Pass |
| S8 no leads in the tutorial | The camp's test, and `--tutorial-test`, unchanged (41) | Pass |

The camp's test also checks the walls read on its first tick, the map asleep at the start and costing nothing, F3 shown and hidden through `Input.parse_input_event()`, the box's rustle bringing one man, and the keeper lured off the fire: the pot tipped while he's more than 2 m from it, without his seeing it.

### Broken on purpose

- **The map,** in `test_occupancy_map.gd` (10 Dec 2026): corners cut, the spread done in place, a noise multiplied in, and no guard against an empty map. It failed each time.
- **The camp's map,** in `test_camp_leads.gd`: a noise between the spread's two halves, without finishing the spread first. The noise's share on its disc fell from 0.80 to 0.24 on the next tick, and the check failed.
- **teach/,** in `test_teach.gd`, on every run: each exercise's check passes on the solution and fails on the starter, on its teaching message. Four wrong answers, made in copies of the solution, each fail on theirs: a noise multiplied in, too long a search, not scaled back up, and leaking past a corner.

### The cost

Headless, timed with `Time.get_ticks_usec()` round the map's work, in the camp's test without the pack, run again on mains power.

| What | Budget | At 30 / 60 / 144 fps |
|---|---|---|
| Three leads open, each camper's part, a tick on average | 0.2 ms | at most 0.030 / 0.037 / 0.039 ms |
| Three leads open, in all, a tick on average | 0.8 ms | 0.340 / 0.342 / 0.380 ms |
| The most in one tick, no alarmed camper clearing | 2 ms | 1.825 / 1.933 / 1.857 ms |
| The most in a tick an alarmed camper cleared on | 4 ms | 1.385 / 2.854 / 2.016 ms |
| Awake, a tick on average | | 0.314 / 0.324 / 0.342 ms, over 4,626 / 5,265 / 5,265 ticks |
| Reading the walls, once, before there's anything to track | not counted | 31.0 / 28.0 / 26.8 ms |
| Asleep | nothing | no work over 60 ticks |

- **The budget as an average,** and 4 ms where an alarmed camper clears: CHANGE-BRIEF.md, "Revised 12 Dec 2026: the cost, and the same decisions at every frame rate". The 4 ms is my choice ("4 ms while alarmed").
- **A tick timed over its budget** is done again on that tick and counted at three times its quickest: 0, 0 and 2 ticks at 30, 60 and 144 fps.
- **With the camping pack,** in the checkout, at 30 / 60 / 144 fps: three leads open, 0.358 / 0.226 / 0.187 ms a tick in all; the most in one tick 1.662 / 1.917 / 0.874 ms, and 3.485 / 1.995 / 1.947 ms where an alarmed camper cleared; awake, 0.336 / 0.271 / 0.182 ms a tick on average.
- **On battery, first:** the camp's test ran these six times earlier that evening with the laptop unplugged, about 1.5 times slower: awake, 0.35 to 0.37 ms a tick on average. With the pack at 60 fps, one tick where an alarmed camper cleared was timed at 4.083 ms, and 2.389 ms done again, so two checks failed on that one tick, the 4 ms and the tick budget. Everything else passed. Their logs are in [logs/a9-final/on-battery/](https://github.com/Abhinow1997/the-noise-next-door/tree/a9/logs/a9-final/on-battery). It ran again on mains power, and the figures above are those runs'.
- **How fast this computer was running:** reading the walls, the same work every run, took 31.0 / 28.0 / 26.8 ms without the pack and 22.5 / 21.8 / 11.1 ms with it, against 11 to 12 ms in step 7's runs earlier on 12 Dec 2026. So all but the last run, with the pack at 144 fps, ran slower than step 7's, though on mains power, and their figures are higher for it.

### The same decisions at every frame rate

- **With the camping pack,** in the checkout: all 15 decisions are the same at 30, 60 and 144 fps, as `DECISIONS` has them: who's sent, in order, and how many ticks after what sent him; and where each look after a lost chase is.
- **Without it,** in the final run, the check is skipped and says why: `DECISIONS` was logged with the pack. Without its props the campers decide otherwise. Each rate logs 14 decisions, the same at 60 and 144 fps, the looks' spots too. At 30 fps two send another man, and the two looks go to other spots. CHANGE-BRIEF.md, "Revised 12 Dec 2026: the camp's test without the camping pack"; my choice: "Skip it, say why".
- **Their eyes on the clip:** on every tick the map's awake, within 0.05° of a copy of each camper's rig posed at the same point of the same clip. Over 3,687, 4,683 and 4,683 ticks at 30, 60 and 144 fps, the most apart was 0.00002°, 0.00002° and 0.00002°.
- **With the pack, from the keeper's lure on, the 30 fps run is out of step with the others,** outside the map: its men are sent 22 ticks sooner, then 46 ticks later. So the test makes two of its 15 noises elsewhere, and compares spots only for the looks after a lost chase. CHANGE-BRIEF.md, "Revised 12 Dec 2026: the cost, and the same decisions at every frame rate"; my choice: "Who and when".

### What I predicted would go wrong, and what did

| Predicted failure (CHANGE-BRIEF.md) | What happened |
|---|---|
| 1. The map and the cone disagree | Twice, and both were the test's. In step 5 it skipped an update while he was hidden, and compared the wrong one. In the final run, without the camping pack, it blamed a camper too far off for a hiding spot's cell that one within `PEEK` had seen on an earlier tick of the same update. The map agreed both times |
| 2. Chance leaks or is miscounted | Not in the build. Made on purpose (corners cut, the spread done in place), the map's test caught it |
| 3. Dividing by zero | Not in the build. Made on purpose, the map's test caught it |
| 4. One to a cell breaks | Not seen: S1, S3 and S4 hold |
| 5. The box's rustle sends two | Not seen: one comes, and nobody else walks |
| 6. It depends on the frame rate | With the pack, the same decisions at all three rates. Without it, the same at 60 and 144 fps, and two of 14 differ at 30 fps. Where the 30 fps run falls out of step is outside the map, and not tracked down |
| 7. It costs more than the budget | Twice. On 0.5 m cells the spread took up to 3.64 ms a tick: the brief's fallbacks, 0.75 m cells and the spread over two ticks, fixed it. Alarmed campers' clearings took up to 2.6 ms even after a speed-up: my choice, 4 ms on those ticks. On battery power, in the final run, one such tick was timed at 4.083 ms; run again on mains power, it passed |
| 8. An earlier test's behaviour changes | Once: `test_box_scare.gd`, the box now carried by the camper. It's measured from when he's up, at the same count |

**Not predicted:** under the brief's `DONE` rule, a lead was done before its man got there (my choice: "His look, or spot seen"); and a noise heard between the spread's halves lost most of its share. Both are in `teach/DEBUGGING.md`.

### teach/

- **`test_teach.gd`,** 14 checks in the final run:
  - the solution's `occupancy_map.gd` is the game's, byte for byte, and `teach/.gdignore` keeps teach/ out of the game;
  - the two projects differ only in `occupancy_map.gd`, `search.gd` and the project's name;
  - each exercise's check passes on the solution (3, 9 and 8 checks) and fails on the starter, on its message;
  - the four wrong answers above fail on theirs.
- **The Try, in a fresh copy of the starter** (Claude Code, 12 Dec 2026): with `hear()` written as the film plan has it, exercise 1's check passes, 3 of 3.
- **The tryout:** not done. Nobody has worked an exercise (my answer on 12 Dec 2026: "No, label it predicted"), so `teach/REPORT.md` labels every claim about how well it teaches predicted. My own playtest of the game is under "Checked by me": it's about the game, not the teaching.

### Checked by me

| Check | What I looked at | My words, 12 Dec 2026 |
|---|---|---|
| The game's F3 view reads at the game camera | A windowed run: the camper in the red beanie sent to a laugh, the line to the lead's ring, the heat, the blue cells and the label ([the screenshot](https://github.com/Abhinow1997/the-noise-next-door/blob/a9/design/a9/notebooklm/images/01-the-camper-sent.png)) | "looks really good" |
| A lure reads as one in play | My gameplay recording (SOURCES.md, "The videos") | "Yes, it reads" |
| The greybox's F3 view | `teach/solution`, F5 then F3 | "i have confirmed it all" |
| Third Eye Crime draws the grid on the floor, as my tutorial says | Isla (2013) | "i have confirmed it all" |
| The AI explainer's narration | Against the facts table in `design/a9/notebooklm/00-READ-ME-FIRST.md` (at tag `a9`) | "i have confirmed it all" |
| The search stage in play, against the game before it | My own playtest of the game, sneaking and calling | "it definitely feels better as compared to what we originally had of the sort of static workflow. This is more dynamic and feels more natural. Also, the aspect of sneak or call is working better." "Also feels more enjoyable." |

### The videos

The AI explainer and my gameplay example are credited in SOURCES.md, "The videos", with their links and SHA-256s. They're the hand-in's films (SUBMISSION.md, at tag `a9`): my gameplay recording as my film, which shows the game with F3 on, and the AI explainer. Neither shows the Try, `teach/starter` with a check failing and then passing: I chose to hand them in as they are ("Hand in as they are", 12 Dec 2026).

### Limits

- **Headless runs draw nothing,** so whether the view and a lure read is only what I saw.
- **The times are this computer's,** headless, with the dummy renderer. A tick can take longer when the computer's other work lands in it, which is why a tick over budget is timed again.
- **Where the 30 fps run falls out of step** isn't tracked down. The decisions match, and the spots of its noises are the test's own input.
- **The same-decisions check runs only with the camping pack on disk,** which a copy cloned from GitHub doesn't have.
- **How well it teaches** isn't shown: no tryout was done, and no headless check can show it. Every claim about it is predicted.

(Drafted by Claude Code on 12 Dec 2026 from the final run's logs, the brief and its revisions, at my word: "Yes, start them". The checks of mine, and their words, are mine.)

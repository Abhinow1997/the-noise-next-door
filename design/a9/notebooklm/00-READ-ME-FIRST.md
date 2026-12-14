# The NotebookLM explainer for Assignment 9: what to upload, and what to ask for

Drafted by Claude Code on 12 Dec 2026 for the author's NotebookLM Video Overview of Assignment 9, as was done for Assignments 6, 7 and 8. It describes the repo at `d7e2dd1`.

> **Not the course's required film.** The assignment's film is a Godot walkthrough, Explain → Show → Try, which the author records from `design/a9/FILM.md`.
> - A NotebookLM video is an extra: NotebookLM's summary of these files. It may simplify or misstate details, and the repo is the record.
> - If any of it goes into the walkthrough, it's labelled on screen as NotebookLM's AI explainer.
> - The walkthrough's explanations stay in the author's own words, as the assignment asks.

## 1. Upload these sources, in this order

| # | File | Why |
|---|---|---|
| 1 | `design/a9/notebooklm/A9-source.md` | **Start here.** The assignment, the technique, where it does real work, the brief and its five revisions, the build and its evidence, teach/, who did what, and what isn't done |
| 2 | `teach/TUTORIAL.md` | The author's own explanations, and the three exercises as a learner meets them |
| 3 | `CHANGE-BRIEF.md` | The brief and its five dated revisions: the record of what was planned and decided. It's long. If the video drifts into its detail, leave it out and generate again |

**Leave out the rest:**
- **`CLAUDE.md`:** instructions for Claude Code, not a description.
- **`teach/REPORT.md`:** a draft until the tryout's in. Add it then.
- **`teach/DEBUGGING.md`:** source 1 has its main failures.
- **`GDD.md` and `design/a8/notebooklm/`:** the whole game and its pitch, which would pull the video away from this assignment.
- **The logs:** source 1 has their numbers.

**Pictures,** if NotebookLM accepts images: the PNGs in `design/a9/notebooklm/images/`, not its `raw/` folder.
- Each carries a caption bar saying what it is.
- Both are **REAL GAME:** the author's screenshots of the running game.

| # | Picture | Kind |
|---|---|---|
| 01 | F3 on: the camper in the red beanie, sent to a laugh's lead | Real game, 12 Dec 2026 |
| 02 | Moments later: the camper looks about the lead, and the raccoon slips away | Real game, 12 Dec 2026 |

**More can come from the walkthrough, once it's recorded.** Headless runs draw nothing, so pictures have to come from a windowed run:
- **GREYBOX:** the solution with F3 on, the heat round a tent and the blue wiped cells;
- **TERMINAL:** exercise 1's FAIL on the starter, then its PASS.

`make_images.py` makes the pictures. Its docstring has the command.

## 2. The Video Overview's settings

Choose **Video Overview**, then **Customize**: the Explainer format, English. Paste one of these into "What should the AI hosts focus on?".

### The full prompt

> Explain Assignment 9 of The Noise Next Door, a stealth-puzzle game made in Godot 4.7.2 by one student for CSYE 7270: "Teach One Game-AI Technique: Explain, Show, Try". The technique is an occupancy map. Treat A9-source.md as the guide. CHANGE-BRIEF.md is the record of what was planned and decided, and the explanations in TUTORIAL.md are the author's own words.
>
> Follow the assignment's own order:
> 1. Explain the technique. It's a grid of where the campers believe the raccoon might be, plus a share for "off the map", always adding up to 1. A noise adds chance where it came from. The chance spreads round walls to where he could have gone. What the campers see is wiped, and the rest is scaled back up. Cite Isla's 2013 AIIDE paper on Third Eye Crime, and say no more about that game than the source does.
> 2. Explain the brief, written before the build: the learner, the author's three learning objectives in the author's words, the predicted challenges and failures, the budget, and the five dated revisions the build forced, each the author's choice.
> 3. Show what it does in the game: one man sent to each noise while the others look from where they stand, the keeper lured off the fire, two calls splitting two men, and the F3 view. Then the evidence: the tests, the same decisions at 30, 60 and 144 fps, and the measured cost against the budget.
> 4. Try: the starter and solution projects, the three exercises, what each check prints when a learner gets it wrong, the tutorial and the debugging guide.
> 5. End with what a check can't show: nobody has tried the exercises yet, so every claim about how well the teaching works is predicted.
>
> Be strict about tense. Built things are described as built. The tryout, the walkthrough film, the test report and the a9 tag aren't done. Invent nothing: no learners, quotes, scores or numbers, and use the measured numbers as the sources give them. When you show a picture, keep to its caption: both are real screenshots of one lure in the game. Say who wrote what: the objectives, the exercise designs and the tutorial's explanations are the author's; the implementation, the tests, the checks and the two projects are Claude Code's, reviewed by the author. Speak of the author in the third person. Keep it clear and friendly, for a game-development class.

### The short prompt (if the box is small)

> Explain Assignment 9 as A9-source.md does, in the order Explain, Show, Try: the occupancy map and its source (Isla 2013); the brief written first, with the author's three objectives; the map at work in the game, with its tests and measured cost; then the starter, the solution and the three exercises. Built things as built. The tryout, the film and the a9 tag aren't done, so claims about the teaching are predicted. Invent nothing, and keep each picture to its caption.

## 3. Before generating

- **The paper:** the author's technique paragraph says Third Eye Crime projects the grid onto the floor, citing Isla (2013). The paper's abstract says only that the game's gameplay relies heavily on occupancy maps. Check the paper itself. Until then, the prompt keeps the video to what the source says.
- **The tryout:** if it's done first, its notes go into `teach/REPORT.md` and source 1, and the prompt's last point says what it showed.

## 4. Check the video against these facts

NotebookLM can get these wrong, so check each one:

| Fact | Correct |
|---|---|
| The technique | An occupancy map: a grid of where the campers believe the raccoon might be, plus a share off the map, adding up to 1 |
| Its real work | One man sent to each noise: of the free men who heard it, the one with the shortest walk. The others look from where they stand |
| The source | Isla (2013), AIIDE, on Third Eye Crime. Nothing more about that game, unless it's called the author's own reading |
| Built into Godot? | No. Godot gives the walkways and the rays; the map is from scratch |
| The clock | The physics tick: an update every 6 ticks (0.1 s) |
| The objectives | Three, in the author's words, as in source 1's table |
| The exercises | Three: the source (`hear()`); the search (`send_guard()`, `search_over()`); the spread and the look (`clear()`, `normalise()`, `spread()`). The solution passes 3, 9 and 8 checks |
| The tests | 20 for the map alone; 106 for the camp, at 30, 60 and 144 fps; 14 for teach/ |
| The same decisions | All 15 match at 30, 60 and 144 fps: who's sent, and when |
| The cost | With three leads open, 0.22 to 0.27 ms a tick in all, against 0.8 ms. The most in a tick 0.88 ms, against 2 ms; 2.6 ms where an alarmed camper clears, against 4 ms |
| The grids | In the game, 50 × 50 cells of 0.75 m; in the greybox, 36 × 24 cells of 0.5 m |
| The debug view | F3 (`ai_debug`), in the game and in the greybox |
| The pictures | Two real screenshots of one lure, 12 Dec 2026: the man sent, then the raccoon slipping away. The label's "last update" is a whole update, all six ticks. The figure for the 2 ms budget is "most in one tick": 0.57 and 0.45 ms |
| The revisions | Five, dated 10 to 12 Dec 2026, each the author's choice |
| teach/ | Two standalone greybox projects, under MIT. The solution's map is the game's, byte for byte |
| The tryout | Not done. Claims about how well it teaches are predicted |
| The film, the test report, the a9 tag | Not done yet |
| Who wrote what | The objectives, exercise designs and explanations are the author's. The implementation, tests, checks and projects are Claude Code's, reviewed by the author |
| The author's name | Not needed. If it's used, it's the author's, never anyone else's |

If a claim isn't in the sources, generate again, or note where the video is linked: "It may simplify or misstate details."

## 5. Once it's made

Send me the video's link, filename and SHA-256. I'll add them to `SOURCES.md` and the submission note, labelled as NotebookLM's.

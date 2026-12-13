# The film: Explain → Show → Try (Assignment 9)

**What it is:** this assignment's Godot walkthrough film, at most 15 minutes, mine to record. This plan comes to 14:30.

**Not recorded as planned** (12 Dec 2026): the hand-in's films are my gameplay recording and the AI explainer (SUBMISSION.md), handed in as they are, at my word ("Hand in as they are"). Neither shows the Try. This plan stays as the plan.
- **It's all about this assignment:** the occupancy map, the brief I wrote before building it, the build and its evidence, and `teach/`. The game's earlier layers appear only as the place the map works.
- **The last table** maps every part of the assignment to the segment that shows it.

**Who wrote what.**
- Claude Code made this plan on 12 Dec 2026, from the repo at `d7e2dd1`.
- **Lines in quotation marks are mine,** from `CHANGE-BRIEF.md` and `teach/TUTORIAL.md`.
- **Lines marked (suggested) are Claude Code's.** I say them in my own words.

## Before recording

- **The paper: checked by me on 12 Dec 2026** ("i have confirmed it all"), so my technique paragraph's floor clause stays as the paper's. Its abstract also confirms that Third Eye Crime's gameplay relies on occupancy maps.
- **Rehearse the lure in the game.** Who's sent depends on where everyone is at the moment I laugh. With F3 on, the line to the ring shows who was sent.
- **Copy the starter for the Try section,** so the repo's own starter stays unsolved. `tests/test_teach.gd` checks that its checks still fail.
  ```powershell
  Copy-Item -Recurse "C:\Users\Dotbix\Work\Gamedev\the-noise-next-door\teach\starter" "$env:USERPROFILE\Desktop\starter-film"
  ```
- **Have open:**
  - `CHANGE-BRIEF.md`, at its objectives table;
  - this assignment's commits, in a terminal:
    ```powershell
    git -C "C:\Users\Dotbix\Work\Gamedev\the-noise-next-door" log --oneline --reverse 829bfe1..HEAD
    ```
  - `teach/TUTORIAL.md`, `teach/DEBUGGING.md`, `teach/REPORT.md` and `SOURCES.md`;
  - the logs, at their RESULT lines: `logs/test_occupancy_map_60fps.log`, `logs/test_teach_60fps.log`, and `logs/test_camp_leads_60fps.log`, also at its "Cost:" and "Sent, in order" lines.
- **The three programs:**
  - the game, in free play with the fire burning:
    ```powershell
    & "C:\Users\Dotbix\Work\Gamedev\Godot\Godot_v4.7.2-stable_win64.exe" --path "C:\Users\Dotbix\Work\Gamedev\the-noise-next-door" -- --dev-start=fire
    ```
  - the greybox, the solution:
    ```powershell
    & "C:\Users\Dotbix\Work\Gamedev\Godot\Godot_v4.7.2-stable_win64.exe" --path "C:\Users\Dotbix\Work\Gamedev\the-noise-next-door\teach\solution"
    ```
  - the starter's copy, in the editor:
    ```powershell
    & "C:\Users\Dotbix\Work\Gamedev\Godot\Godot_v4.7.2-stable_win64.exe" --editor --path "$env:USERPROFILE\Desktop\starter-film"
    ```

---

## 0. Opening (0:00 to 0:40)

- **On screen:** the camp at night, then a title card: "Assignment 9: teach one game-AI technique. An occupancy map in The Noise Next Door. Explain → Show → Try."
- **Say (suggested):**
  - This is Assignment 9 of CSYE 7270: build one game-AI technique into my game, and teach it.
  - Mine is an occupancy map. In The Noise Next Door it decides which camper goes to look when they hear the raccoon.
  - First I explain it, and the brief I wrote before building it. Then I show it working in the game, then a learner's first exercise.
  - The objectives, the exercise designs and the tutorial's explanations are mine. Claude Code wrote the implementation, the tests, the checks and the two projects, and I reviewed them.
  - Everything here is in the repository at the tag `a9`.

## EXPLAIN (0:40 to 5:00)

### 1. The brief, written first (0:40 to 2:00)

- **On screen:**
  - the commits, with `38ea701` first, then `CHANGE-BRIEF.md`'s headings;
  - then its objectives table, and the predicted failures and their checks.
- **Say (suggested):**
  - **It came first:** the brief was committed as `38ea701` on 10 Dec 2026, before the build's first prompt.
  - **The technique:** every noise becomes a lead, and one man is sent to each. It replaces two things:
    - every man in earshot walking over;
    - the head-scratch on its own after a lost chase.
  - **The learner:** a Godot programmer who's finished this course's first seven assignments. They know nodes, signals, the physics tick, raycasts and state machines, but not AI that keeps track of what it can't see.
- **Say, mine:** my three objectives, read from the table:
  - "understand the source of the noise";
  - "initiate a search by triggering an action";
  - "understand the working of the system to evade, to attract attention, and the workflow of the gameplay to sneak around and avoid detection".
- **Say (suggested):** each objective has one exercise and one check. Then the rest of the brief:
  - **The rules:** seven for the map, M1 to M7, and eight for who's sent, S1 to S8. Each one is measurable.
  - **The boundaries:** his movement, collision and input, the game-state authority, the earlier effects and every earlier test stay as they were.
  - **The evidence split:** for each rule, a headless test or my eyes, and how.
  - **The budget:** at 60 fps, with all four campers and three leads open:
    - 0.2 ms per camper per frame;
    - 0.8 ms in all;
    - no physics tick over 2 ms.
  - **The predictions:**
    - four learner challenges, among them "too long a search", which is mine;
    - eight failures in the implementation, each with the check that would catch it.
  - **The revisions:** the build found five things the brief got wrong or left open. Each went in as a dated revision below the original, which stays as it was:
    - cells of 0.75 m, and the spread over two ticks, to keep within the budget;
    - when a lead's done: its chance spread away before its man could get there;
    - the one look after a lost chase;
    - the cost, and the same decisions at every frame rate: 4 ms on a tick where an alarmed camper clears, and comparing who's sent and when;
    - exercise 3's check.

### 2. The four short answers (2:00 to 2:40)

- **On screen:** the brief's "Short answers".
- **Say (suggested):**
  - **Built into Godot?** No. Godot gives two things it stands on:
    - the walkways the men walk on, from its NavigationServer;
    - the rays of their sight.

    The map itself is written from scratch, and the tutorial shows all of it.
  - **Its clock:** the physics tick. It updates every 6 ticks, a tenth of a second, and decides who's sent on the tick a noise is heard.
    - Assignment 7's two clocks apply: the campers' clips move on the process tick.
    - So while the map's awake, their eyes read the head off the clip's own keys on the physics tick, not the drawn skeleton.
  - **What makes it deterministic:**
    - no random numbers in the map or in who's sent;
    - ties go by cell number and the men's fixed order;
    - the campers' own random numbers are seeded from their names;
    - the tests run pinned at 30, 60 and 144 fps.
  - **What a check can verify:** a headless check can verify objective 2. Objectives 1 and 3 are about understanding. A check proves the code; only a real learner shows the understanding.

### 3. The technique (2:40 to 4:00), in the greybox

- **On screen:** the solution greybox, F3 on, and the citation as text:
  > Isla, D. (2013). "Third Eye Crime: Building a Stealth Game Around Occupancy Maps." AIIDE 2013.
- **Say, mine:** "An occupancy map is a grid of probabilities tracking where the guards currently believe the target might be, alongside an "off-map" value for total uncertainty. Instead of switching abruptly between knowing your exact location and forgetting you completely, guards use this grid to reason about where you could have gone after breaking line of sight. As Damián Isla (2013) describes, Third Eye Crime projects this probability grid directly onto the floor; in my own reading of the game, exposing the guards' mental model turns stealth into a puzzle of actively manipulating their beliefs—using noise and brief sightings to steer their suspicion away from your actual path."
- **On screen,** as each happens: walk the target into the bush and press Space.
  - **The noise:** the heat spikes there, with a white ring.
  - **The spread:** the heat bleeds out round the tents, never through them, not even between tents B and C, where they touch.
  - **The look:** where a guard's cone falls, the cells it wipes turn blue.
- **Say, mine,** with each:
  - "A noise provides fresh sensory evidence, concentrating `HEARD` (`0.8`) of the guards' suspicion onto the cells around the sound (`disc(at)`)."
  - "Each update, `spread()` diffuses probability into adjacent walkable tiles around obstacles, predicting where a moving target could have slipped away and creating predictable search waves you can sneak behind or lure away."
  - "Seeing empty tiles (`clear()`) rules out where the target can be, which is just as informative as hearing a sound. Because total probability across the map and off-map state must equal `1.0`, `normalise()` scales up the remaining unsearched cells—sharpening the guards' suspicion on hidden areas (or resetting via `forget()` if nothing remains)."
- **Point at the corner label:** what's off the map, the likeliest cell's chance, and what the last update cost.

### 4. One guard to a noise (4:00 to 5:00), in the greybox

- **On screen:**
  - the noise from the bush again. One guard sets off, with a yellow line to where it's going, while the others only turn;
  - it comes right up to the bush. The target's hidden in it, so it isn't seen;
  - the guard looks about for 3 s, and goes back.
- **Say, mine:** "Dispatching only the free guard with the shortest walk keeps the rest of the patrol distributed across the map, while the other guards simply turn to watch the area of suspicion from their posts. The search is kept short (`LOOK_TIME` = 3 s) because the target is constantly on the move; lingering at a single spot wastes time while the probability cloud spreads elsewhere."

## SHOW (5:00 to 9:30), in the game

### 5. The F3 view, asleep (5:00 to 5:20)

- **On screen:** at the camp, press F3. The corner reads "Occupancy map (F3)", then "asleep".
- **Say (suggested):**
  - F3 is a new input action, `ai_debug`, added in code beside the game's others, so `project.godot` is unchanged.
  - Asleep, the map costs nothing. It wakes when someone hears him.

### 6. The keeper lured off the fire (5:20 to 6:50)

- **On screen:**
  1. Sneak to where the keeper has the shortest walk, out of everyone's sight: behind the woodpile, as the brief has it. Laugh (Space).
  2. A ring appears where the laugh was, with a line to it from the keeper.
  3. The others turn, with a "?", and stay where they are. The corner reads "awake, 1 lead".
  4. While he's away, hold E at the pot and push it over.
- **If another man comes,** he had the shortest walk. Laugh again from nearer the keeper's side.
- **Say (suggested):**
  - Each noise is a lead, and one man goes: of the free men who heard it, the one with the shortest walk along the walkways.
  - Here that's the keeper, so the fire's left alone. Everyone else looks from where they stand.

### 7. Splitting them (6:50 to 7:50)

- **On screen:** laugh, then laugh again more than 2.5 m away, where a different free man hears it. Two rings, two lines and two men.
- **Say (suggested):**
  - A noise within 2.5 m of a lead someone's checking moves that lead.
  - Anywhere else, it's a new lead, and it draws a new man. Two calls, two men: divide and conquer.

### 8. From hiding, and footfalls (7:50 to 8:30)

- **On screen:**
  - **From hiding:** laugh from the bush. The man sent comes right up and peers in. Hidden, he isn't seen, and the man goes back.
  - **Footfalls:** run past, out of their sight. Footfalls close together are one lead, and its man follows them.

### 9. The evidence (8:30 to 9:30)

- **On screen:** the logs' RESULT lines, then the camp test's "Cost:" and "Sent, in order" lines.
- **Say (suggested):**
  - **The map alone** has its own test: 20 checks. Broken on purpose four ways, it fails each time.
  - **The camp's test** drives the real level through real input at 30, 60 and 144 fps: 106 checks, all passing. Its scenarios:
    - one laugh all three men hear;
    - two laughs;
    - footfalls;
    - the bush and the keeper's box;
    - the keeper's lure;
    - being seen while they're checking;
    - two lost chases;
    - three leads at once;
    - alarmed campers.
  - **The same decisions:** who's sent, and how many ticks after the noise, is the same at all three rates, all 15 decisions.
  - **The cost:**
    - asleep, nothing;
    - with three leads open and all four campers' eyes on the map, 0.22 to 0.27 ms a tick in all, against the budget's 0.8, and each camper 0.02 to 0.03 ms, against 0.2;
    - the most in one tick, 0.88 ms, against 2;
    - where an alarmed camper clears, up to 2.6 ms, against the 4 ms I chose in a revision.
  - **Their eyes** follow the clip within 0.05° of a posed copy of each rig.
  - **After a lost chase,** each man who was chasing takes one look on his way back. The test's two men round a tent each look within 4 m of where they lost him, more than 2.5 m apart.
  - **Every earlier test** still passes at its count. The one exception is one check of `cost_effects`, which already failed at the baseline.
  - **Three of my predicted failures showed up in the build, and the checks caught them:**
    - over the budget: the reason for the 0.75 m cells;
    - an earlier test's behaviour changed: the keeper's box was carried by a different man;
    - a difference between frame rates, outside the map: from the keeper's lure on, the 30 fps run fell out of step with the others, so the runs are compared on who's sent and when.

## TRY (9:30 to 13:45)

### 10. teach/ (9:30 to 10:15)

- **On screen:** `teach/` in the file tree: `starter/`, `solution/`, `TUTORIAL.md`, `DEBUGGING.md`, `REPORT.md` and `LICENSE`.
- **Say (suggested):**
  - Two standalone Godot projects that a learner opens without the game.
  - **The greybox:** a fenced floor, three tents (two of them touching at a corner), a bush, three guards and a target. It's all shapes, so it's free to share, under MIT.
  - **The solution's map** is the game's own file, byte for byte.
  - **The starter** has `hear()`, `spread()`, `clear()` and `normalise()` emptied, and the search unwritten.
  - **A test in the game's repo checks all of that,** and four wrong answers: 14 checks.

### 11. Exercise 1, live (10:15 to 12:15), in the copy

1. **Play it (F5), press F3, then Space.** The ring marks the noise, but no heat goes there, and nobody's sent.
2. **Run its check,** from the copy's folder:
   ```powershell
   Set-Location "$env:USERPROFILE\Desktop\starter-film"
   ```
   ```powershell
   & "C:\Users\Dotbix\Work\Gamedev\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --fixed-fps 60 --path . --script res://checks/exercise_1.gd
   ```
3. **Read the FAIL aloud:**
   ```
   FAIL  a noise from cell (27, 19), which the map had crossed off, puts HEARD (0.8) of the chance on it and the cells round it
         The noise came from cell (27, 19), but after hear() the chance on it and the cells round it adds up to 0.0000, not HEARD (0.8).
         The map had crossed cell (27, 19) off: it held 0 before the noise. hear() should add HEARD of the chance onto
         the cells disc() gives for where the noise came from, shared between them, whatever they held before:
         added, not multiplied, since anything times 0 is still 0.
         The map still has most of it, 1.0000, on cell (6, 14). That's where it believed the target was before the noise.
   RESULT: a check failed (0 passed before it)
   ```
4. **Write `hear()`** in `occupancy_map.gd`, in place of its `# Exercise 1: write this.` and `pass`:
   ```gdscript
   func hear(at: Vector2) -> void:
   	var spot := disc(at)
   	_scale(1.0 - HEARD)
   	if spot.is_empty():
   		off += HEARD
   		return
   	for i in spot:
   		chance[i] += HEARD / spot.size()
   ```
   - **Say, mine, as I type:** "We add this probability mass rather than multiplying it because multiplying against a previously cleared cell (`0.0`) would keep it stuck at zero forever—adding ensures guards can still investigate a sound coming from somewhere they just checked."
5. **Run it again:** three PASS lines, and "RESULT: all checks passed (3 checks)". (Checked on a fresh copy on 12 Dec 2026.)
6. **Play it again:** now the noise's heat shows.

### 12. Exercises 2 and 3 (12:15 to 13:15)

- **On screen:** in the copy, run exercises 2 and 3. Then all three in `teach/solution`: 3, 9 and 8 checks pass.
  - **Exercise 2's first FAIL:** "Nobody went to search: on the tick the noise was heard, every guard was still at its post."
  - **Exercise 3's first FAIL:** "Guard 1 can see cell (4, 3), but after clear() it still holds 0.0014."
- **Say (suggested):** each fails on an assertion whose message says what to fix, never on a script error. Then what they catch:
  - **Too long a search** prints my line: "It should not spend too much time in the search."
  - **Not scaling back up** says what the chance adds up to instead: 0.6614, not 1.
  - **Leaking** names the cell behind tent A that the chance reached too soon.
  - **Wiping cells behind a tent** is one no check here can catch, since the level gives which cells are seen. It's for the tryout.

### 13. The documents (13:15 to 13:45)

- **On screen:** `TUTORIAL.md`, `DEBUGGING.md`, `REPORT.md`, then `SOURCES.md`'s teach/ section.
- **Say (suggested):**
  - **`TUTORIAL.md`** goes from the starter to the working map, in my words, with each check's command.
  - **`DEBUGGING.md`** is failures that really happened:
    - the greybox's guards all standing in one corner;
    - an update that took 11.6 ms;
    - in the game, a lead finished before its man got there.
  - **`REPORT.md`** says who it's for, what it should achieve and what it costs.
  - **`SOURCES.md`** credits the paper, and every edit of Claude Code's I kept for the tutorial.

## CLOSE (13:45 to 14:30)

### 14. The tryout, and what a check can't show

- **On screen:** `REPORT.md`'s tryout section, then an end card: "The Noise Next Door · Assignment 9 · tag a9".
- **Say (suggested), if the tryout's done:**
  - who tried it, and which exercise;
  - where they got stuck, and whether the check's message helped;
  - what that says about my four predictions.
- **If it isn't:** nobody's tried it yet, so every claim about how well it teaches is predicted.
- **Then:** a passing check proves the learner's code meets it, not that they understood. Only a tryout shows that.

## After recording

- **Delete the copy** on the Desktop. `git status` should show nothing changed in `teach/`.
- **Check the length:** at most 15:00.
- **Put the film where the course asks,** as for Assignment 8. Send me its link for the submission note and `TEST-REPORT.md`.

---

## Coverage: every part of the assignment, and where the film shows it

| The assignment's part | What it asks | Segment |
|---|---|---|
| 1. Predict | The brief committed before the first prompt | 1 |
| | The technique: what it is, why, where it does real work | 1, 3, 6 |
| | The learner | 1 |
| | Three to five objectives, each mapped to an exercise and a check | 1, 11, 12 |
| | Observable rules, boundaries, the evidence split, a budget | 1, 9 |
| | The exercise plan | 1, 11, 12 |
| | At least three predicted learner challenges | 1, 12, 14 |
| | At least three predicted implementation failures, each with its check | 1, 9 |
| | The four short answers | 2 |
| Built-ins | Not built in: what Godot gives, and that the map is from scratch | 2 |
| The technique | Real work in the game, not a side demo | 6, 7, 8 |
| | Behaviour tests through the real loop, with seeded randomness | 2, 9 |
| | Its CPU cost measured | 9 |
| | A debug view toggled by an input action | 3, 5 |
| | More than one scenario | 6 to 9 |
| Starter and solution | Two standalone projects under teach/ | 10, 11 |
| Exercises | At least three, each failing on the starter on an assertion with a message that teaches, and passing on the solution | 11, 12 |
| Tutorial | `TUTORIAL.md`, with each check's command; `DEBUGGING.md` from real failures | 11, 13 |
| Film | Explain → Show → Try, at most 15 minutes | all of it |
| Report and tryout | `REPORT.md`, and a real person's attempt, or claims labelled predicted | 13, 14 |
| Rights and provenance | Greybox shapes, credits in `SOURCES.md`, a licence for teach/ | 10, 13 |
| | A commercial game's use of the technique cited, or called my own reading | 3 |
| Who writes what | My objectives, exercise designs and explanations; Claude Code's implementation and checks | 0, 3, 4, 11 |
| Hand-in | The repo tagged `a9`, a test report and the film | 0, 14 |

# SUBMISSION: the occupancy map

> The full SHA of the submitted commit, and the source ZIP's checksum, are in the note sent to Canvas with `submission.zip`. A commit can't contain its own SHA, and the ZIP is made from the commit tagged `a9`. The animation's version of this file is at `e21bb3a` (22 Nov 2026).

**Assignment:** Assignment 9, "Teach One Game-AI Technique: Explain, Show, Try" (CSYE 7270, Fall 2026), tagged `a9`

**Student:** Abhinav Gangurde (GitHub: Abhinow1997)

**Project name:** The Noise Next Door

**GitHub repository URL:** https://github.com/Abhinow1997/the-noise-next-door (branch `assignment-9`)

**Git tag and submitted commit SHA:** `a9`. Its full SHA is in the Canvas note.

**Game-source revision shown in the films:** the game source as at `d95f1c6`, for both videos. No later commit changes it: they add tests, `teach/`, docs and logs.
- **My film** was recorded on 12 Dec 2026 at 16:55, with the branch at `d8277e2`.
- **The AI explainer** was made the same day from the NotebookLM pack in `design/a9/notebooklm/`, as committed in `201042e` and unchanged since 16:30 that day, with `teach/TUTORIAL.md` and `CHANGE-BRIEF.md` as at `d8277e2`.

**Godot version, renderer, and operating system:** Godot 4.7.2 stable (official build `ed1daf0bf`), on Windows 11 Home (build 26300).
- **The game:** Forward+ (`project.godot`, `config/features`). Its checks run in Git Bash through `scripts/run-test.sh`.
- **`teach/`'s two projects:** the Compatibility renderer. Their checks run from each project's folder: `godot --headless --fixed-fps 60 --path . --script res://checks/exercise_1.gd` (and `_2`, `_3`).

**The technique:** an occupancy map, a grid holding the chance the raccoon is in each cell, as the campers believe it. It comes from Isla (2013), "Third Eye Crime: Building a Stealth Game Around Occupancy Maps" (AIIDE 2013), cited in CHANGE-BRIEF.md.
- **Where it does real work:** it decides which of the three men goes to look when they hear something.
  - One man is sent to each noise, the free one with the shortest walk, and the others look from where they stand. So a laugh is a lure.
  - After a lost chase, each chaser takes one look at a likely place on his way back.
- **The code:**
  - `scripts/occupancy_map.gd`: the map alone, plain arithmetic;
  - `scripts/camp_leads.gd`: the camp's map, its leads and who's sent, the map's one writer, on the physics tick;
  - `scripts/leads_view.gd`: the debug view.
- **The debug view:** F3 (`ai_debug`). It shows the chance as heat, the cleared cells in blue, each lead as a ring with a line from its man, and a label with the map's state and cost.
- **Deterministic tests,** at 30, 60 and 144 fps:
  - `tests/test_occupancy_map.gd`: 20 checks;
  - `tests/test_camp_leads.gd`: 106 checks with the camping pack, 105 without it. With the pack, the same 15 decisions at all three rates.
- **The measured cost,** headless, in step 7's runs (TEST-REPORT.md has the final run's, on a slower computer):
  - with three leads open, 0.22 to 0.27 ms a tick in all, against 0.8 ms;
  - the most in one tick, 0.83 to 0.88 ms, against 2 ms;
  - where an alarmed camper clears, 2.1 to 2.6 ms, against 4 ms (my choice);
  - asleep, nothing.

**The teaching, `teach/`** (MIT, `teach/LICENSE`):
- **`starter/` and `solution/`:** two standalone greybox projects. The solution's `occupancy_map.gd` is the game's, byte for byte.
- **Three exercises,** each with a headless check that fails on the starter, with a message saying what to fix, and passes on the solution (3, 9 and 8 checks):
  1. the source: `hear()`;
  2. the search: `send_guard()` and `search_over()`;
  3. the spread and the look: `clear()`, `normalise()` and `spread()`.
- **The documents:** `TUTORIAL.md` (its explanations are mine), `DEBUGGING.md` (from failures that really happened) and `REPORT.md`.
- **From the game's repo:** `tests/test_teach.gd` (14 checks) runs each check on both projects, and on four typical wrong answers.

**Final film URL and filename:**
- **My film:** https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQBchT3DyHTOQLHw4XYiyh1rATtEoZKhltbEKyIFG3Sv5WE?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=I0yjjX
  - Filename: `VideoRecording - Assignement -9.mp4` (1 min 9 s, 24,158,236 bytes)
  - The game with F3 on: the map asleep, a laugh's lead and the man sent to it, the heat spreading, two leads, the looks after a lost chase, and hiding in the keeper's box.
- **An AI explainer,** a NotebookLM Video Overview made from this repo's Assignment 9 docs (SOURCES.md, "The videos"): https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQARVDgJ7liCQbB_7bnL_1ZRAQ1Xzz3lzC789qmcrg3qHBk?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=SaQcFI
  - Filename: `Assign_9__Occupancy_Map.mp4` (8 min 39 s, 40,628,003 bytes)
  - The map, the brief and its evidence, and `teach/`'s exercises.

**Final film SHA-256:**
- My film: `d1644e564874aa3a1903c29ec820e38bb6a7ec925420c18e48cbda3b25843803`
- The AI explainer: `6f0e218e00075b574855f348a4045043dd870e2e514b39cde9339159ead1fde1`

**Summary of my work:**
- **My specification** (CHANGE-BRIEF.md), committed before the build (`38ea701`), with a dated revision for every change since, each kept by me (`dc3cb5f`, `1a62f86`, `04400c5`, `9e70e85`, `570e904`, `3f827c8`).
  - **Mine:** the technique, picked from Claude Code's ideas and turned toward distraction ("more focus should be on distraction tactics"); the three learning objectives and the exercise designs, in my own words; exercise 3's check and its wrong answers; and my pick at every choice since, among them when a lead's done, the 4 ms where an alarmed camper clears, and comparing who's sent and when.
  - **Claude Code's, kept at my word:** the rules and numbers, the tests, and the drafts of the brief, its revisions and the short answers. Each revision says which.
- **The build,** by Claude Code at my requests:
  - the map and its F3 view (`db809a7`);
  - one man to each noise, and one look each after a lost chase (`da0929c`);
  - their eyes on the clip, the cost, and the same decisions at every frame rate (`d95f1c6`);
  - `teach/` (`d7e2dd1`);
  - the camp's test without the camping pack (`de5d470`).
- **The tutorial's explanations** are mine, in `teach/TUTORIAL.md`, with four small edits of Claude Code's that I kept (SOURCES.md).
- **My checks** (TEST-REPORT.md, "Checked by me"): the F3 view in the game and in the greybox, a lure in play, the paper, the AI explainer's narration, and my playtest of the game.
- **The GDD:** 1.1, with §7.2's "The search stage", drafted by Claude Code from the brief at my word.
- **The films:** my gameplay recording, and an AI explainer that NotebookLM made from the pack Claude Code drafted.
- **Claude Code's other work:** the reviews, the final run and the write-ups. SOURCES.md says who did what.

**Checks run (command and result):** from the repo root in Git Bash, all through `bash scripts/run-test.sh`, with the mode stated:
- **The map:** `test_occupancy_map.gd` at 30, 60 and 144: 20 of 20.
- **The camp's map:** `test_camp_leads.gd` at 30, 60 and 144, with 300 s: 106 of 106 with the camping pack, and 105 of 105 without it, where the decisions check is skipped and says why.
- **`teach/`:** `test_teach.gd 60 300`, 14 of 14. Each exercise's check, run in its project, passes on the solution and fails on the starter on its first step, on its message.
- **The final run** (TEST-REPORT.md, `logs/a9-final/`): every test in a clean worktree of `d8277e2`, with no camping pack, from an empty cache.
  - Every earlier test gives the count it gave at `829bfe1`, but two that skip the pack's checks without it: `test_camp_food.gd` 13 of 16 and `test_solid_props.gd` 4 of 10.
  - `cost_effects.gd` fails 1 of 4, as it did there.
  - Waves and title pass in realtime.
- **Broken on purpose, each failing:** the map four ways (corners cut, the spread done in place, a noise multiplied in, no guard on an empty map); a noise between the spread's halves; and four wrong answers in copies of `teach/solution`.
- **No test log contains `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource`,** but `logs/mutation-semicolon_60fps.log` (29 Oct 2026): the cone shader broken on purpose, in the shaders' mutations.

**My fresh-clone check of `a9`:** in the Canvas note, since it can only be run once that commit exists.

**Known limitations:**
- **No tryout:** nobody has worked an exercise, so every claim about how well it teaches is predicted (`teach/REPORT.md`).
- **The Try isn't on film:** neither video shows `teach/starter`, a check failing and the fix passing. I chose to hand them in as they are ("Hand in as they are", 12 Dec 2026). `design/a9/FILM.md` has the plan for it.
- **`tests/cost_effects.gd` fails 1 of its 4 checks:** its smoke case finds the fire out. It failed the same way before this assignment, and it's still open.
- **The same-decisions check runs only with the camping pack on disk,** which a clone doesn't have.
- **At 30 fps the camp falls out of step** from the keeper's lure on, outside the map. The decisions match; where it comes from isn't tracked down.
- **The cost is this computer's,** headless. In the final run the computer ran slower than in step 7, and its figures are higher for it (TEST-REPORT.md).
- **The look after a lost chase is rarer in play** than the brief's table suggests: the chasers usually see all round where they lost him (the brief's revision of 11 Dec 2026).
- **No headless run shows the look.** Whether the view and a lure read is only what I saw.
- **The AI explainer is NotebookLM's summary of my docs.** It may simplify or misstate details; the repo is the record.
- **Two earlier checks fail under `--fixed-fps`,** as before this assignment: waves and title. Both pass in realtime.

**Changed games since the asset slice:** No. It's still The Noise Next Door.

---

**Source ZIP:** `submission.zip`
- Made with `git archive --format=zip --prefix=the-noise-next-door/ -o submission.zip a9`.
- The camping pack isn't in it: its licence keeps it on disk only, and git ignores it.
- Its size, number of files and SHA-256 are in the Canvas note.
- If the submitted commit changes, the ZIP is made again and the Canvas note is updated.

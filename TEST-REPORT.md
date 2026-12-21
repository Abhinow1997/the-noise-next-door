# Test report: The Noise Next Door

`the-noise-next-door` · CSYE 7270 · Assignment 10, Final Project: From Brief to Export

What this assignment was tested for, how, and what actually happened. The automated results are Claude Code's runs, with their logs in `logs/` and each run's hand-over in [HANDOFF.md](HANDOFF.md). Lines marked **HUMAN CHECK** are mine to do and write in; till I have, they say so.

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
| Assignment 9 | The occupancy map in the camp, its tests, teach/ and its checks | `TEST-REPORT.md` at `a9` (`bbe2d3b`) |

## Where and on what

- **Revisions:** the game source `d54d16a`; the export preset `c674b85`. Earlier: the baseline `e1f8713`, the brief `0debb23`.
- **Engine:** Godot 4.7.2 stable (`v4.7.2.stable.official.ed1daf0bf`), Forward Plus, on Windows 11, an NVIDIA RTX 4050 laptop.
- **Renderer changed for export:** no. Forward Plus throughout, so no earlier suite or look needed rechecking for a switch.
- **Date:** 20 Dec 2026.

## The whole list (run 2)

190 runs (now 192, with the save rules' and the front door's), one at a time, in a separate checkout of `0debb23` with no camping pack, as a clean clone has it: 176 exited 0. Every result is in `logs/whole-list.txt`; the table, with each test's line, in HANDOFF.md.

| Didn't exit 0 | Why |
|---|---|
| `cost_effects.gd` 60 | its smoke check, failing since the A7 baseline (22 Nov): expected |
| teach/starter's three checks | each fails on its teaching message, as it must; the solution's pass, 3, 9 and 8 checks |
| `test_pause_menu.gd` 30/60/144 | 9 or 10 of 26: the pause page gained "How to play" (kept 20 Dec) and the test still clicks and keys where the six lines were. Not fixed |
| `test_home.gd` 30/60/144 | 8 of 18: panel 15's new ending accounts for the fade-to-title check; the others aren't explained yet |
| `test_chair_drag.gd` 30/60/144 | 1 of 33, the same check at every rate (a drag by the chair's back). Not explained yet |
| `test_cake_finale.gd` 30 | 1 of 33, the camper's chase; it passes at 60 and 144 |

No test was weakened or deleted. The one test whose measurement changed (`test_cake_finale.gd`: it waits for Happy Birthday's crossfade, my own change) kept its expected values.

## The game-AI element

- **Its tests in the finished game,** each at 30, 60 and 144 fps: `test_occupancy_map.gd` 20 of 20; `test_camp_leads.gd` 105 of 105 (the 106th, the decisions, needs the camping pack: skipped, as the brief says).
- **My audit** (`audit/laugh_past_edge.gd`, the gap I chose: a laugh just past the map's edge): at 30, 60 and 144 fps alike, no free man at his routine is within earshot (8 m) of any spot 1 m past the edge. The nearest is 13.5 m (the lane, east), 16.1 m (the trail, west), 16.5 m (the forest, north) and 18.9 m (the forest, south). So in normal play the gap is out of reach: only a man already drawn out near the edge could hear such a laugh. Whether that's enough, or worth probing with a man lured out first, is mine to judge.
- **HUMAN CHECK, play against it** (mine, 20 Dec 2026): "The campers are the npcs variants for the sneek gameplay and work as intented with a schedule to study and triking them to by distractions and completing the required tasks".

## Persistence

- **Round trip, missing, corrupt, newer-version and unwritable,** for the save and the settings, and the version read first: `tests/test_save_rules.gd`, 26 of 26.
- **The real save folder untouched by tests,** on Windows: `%APPDATA%\Godot\app_userdata\The Noise Next Door` listed and hashed before and after the whole list. `settings.cfg` and `save_headless.cfg` unchanged; the tests' files went to `../scratch-home` (run-test.sh sets `APPDATA` to it, checked with `OS.get_user_data_dir()`). What changed there came from windowed play, not a test (HANDOFF.md, "The scratch user folder, checked").
- **HUMAN CHECK, quit, relaunch, confirm** (mine, 20 Dec 2026): I quit after Level 1's card, started the game again, and Continue opened Level 2: "did both and yes both are working as expected". The walkthrough film's Continue take shows the same, from scripted input, labelled as such.

## The menu

- **By keyboard alone:** `tests/test_front_door.gd`, 7 of 7: the title focused as it starts, New Game, Esc's pause page focused, back, Quit to title, and Quit, which quits.
- **Accessible names:** the title's and the pause page's controls carry `accessibility_name` ("Main menu: New Game", "Paused: Resume"). No screen reader was tried.

## Export

- **The pack listing:** 392 files; nothing from tests/, teach/, design/, previews/, logs/, tools/ or the camping pack; the scenes, scripts, font and all 27 sounds in it (`design/a10/export/pack-listing.txt`).
- **The release export:** exit 0; `the-noise-next-door.exe` and `.pck`, their SHA-256 in `design/a10/export/SHA256.txt`; run headless for 600 frames, exit 0, no errors.
- **HUMAN CHECK, playing the exported build** (mine, 20 Dec 2026): `the-noise-next-door.exe`, double-clicked on Windows 11 (no server: a desktop build), its sound, font and keys checked: "did both and yes both are working as expected".

## The frame budget

[PERFORMANCE.md](PERFORMANCE.md): the effects still cost nothing measurable headless; the map 0.224 ms a tick awake on a quiet machine, as at `a9`.

## Clean clone

A fresh `git clone` of `18907d2` (20 Dec 2026) into an empty folder, with no camping pack, as a stranger gets it:

- **Import:** `godot --headless --path . --import`, exit 0 in 10 s, no `ERROR` line. `git status --short` after it: nothing. A fresh import creates no file that isn't committed.
- **Launch:** `godot --headless --path . --quit-after 120`, exit 0, no `ERROR` line.
- **Godot's version string:** `4.7.2.stable.official.ed1daf0bf`.
- **A subset of the list,** chosen for the deadline (29 s in all):

| Command | Exit | Result |
|---|---|---|
| `bash scripts/run-test.sh test_save_rules.gd 60` | 0 | 26 checks passed |
| `bash scripts/run-test.sh test_front_door.gd 60` | 0 | 7 checks passed, then Enter on Quit quits |
| `bash scripts/run-test.sh test_occupancy_map.gd 60` | 0 | 20 checks passed |
| `GODOT_PROJECT=teach/solution bash scripts/run-test.sh checks/exercise_N.gd 60`, N = 1, 2, 3 | 0, 0, 0 | 3, 9 and 8 checks passed |
| `GODOT_PROJECT=teach/starter bash scripts/run-test.sh checks/exercise_N.gd 60`, N = 1, 2, 3 | 1, 1, 1 | each fails on its first teaching check, as it should |

**Not run in the clone:** the rest of the whole list. It ran in full on the baseline's own checkout, also without the camping pack (above); `bash scripts/run-all.sh` runs it here too, in about 30 minutes.

## The whole game, and my playtest

- **HUMAN CHECK, one full session from launch to the end** (mine, 20 Dec 2026): "Played the full session the transition and the story element still feel really clunky and the transitions could have been better the working and the tasks work decently and for most of the cases decently". Each earlier assignment's piece, and each removal's reason: `CHANGE-BRIEF.md` sections 8 and 9.
- **Inspect and revise, from an observation:** playing the downhill run's phase 1, I found the rope across the camper's way in the crowd "really cluncky" (15 Dec). The revision that day moved the rope back among the eight tasks and made the bear bag on her head the finale, with a cutscene into the run; it was built in steps and kept (`CHANGE-BRIEF.md` at `e1f8713`, "Revised 15 Dec 2026: the bear bag on her head is the finale, and a cutscene into the run"; `tests/test_cake_finale.gd`, `tests/test_trip_line.gd`).
- **Other players:** only in their own words. *None yet.*

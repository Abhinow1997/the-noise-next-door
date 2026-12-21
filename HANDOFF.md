# HANDOFF.md: the last run's hand-over

Assignment 10's runs each end by writing this file (CLAUDE.md, "Current change"). The next run reads it first and reruns every test it lists.

## Run 2: the test wrapper, and the whole list on the baseline (20 Dec 2026)

By Claude Code in the A10 session, at the author's word: "Start run 2", and its plan, "Approve, checkout". Base: `0debb23` (the A10 brief, on the game baseline `e1f8713`). Nothing here is committed.

### Files changed

- `scripts/run-test.sh`:
  - `GODOT_PROJECT` runs another project; a test given with a folder is that project's file. A project inside the repo names its logs after its path: `logs/teach-solution_exercise_1_60fps.log`.
  - Every run gets a scratch user folder: `APPDATA` and `HOME` are set to `../scratch-home` (`TEST_APPDATA` to choose another).
- `scripts/test-list.txt` (new): the whole list, 190 runs, one a line. It's CLAUDE.md's documented list, plus `test_hunt`, `test_caught`, `test_trap`, `test_fight` and `test_home`, which it didn't list, and the six teach/ checks.
- `scripts/run-all.sh` (new): runs the list, or the lines matching a pattern, one at a time. It writes `logs/whole-list.txt`: each run's exit, seconds, result line and other `ERROR:` lines.
- `CLAUDE.md`'s test section: the scratch folder, `GODOT_PROJECT`, `run-all.sh`, the five tests, and the teach/ commands.
- At the author's word, alongside the run:
  - `LICENSE` (new): MIT for the author's own work, the same holder as `teach/LICENSE` ("MIT license is fine").
  - The eight made-in-code WAVs' headers ("fix the eight sound files' headers too"): `car-alarm`, `cart-crash`, `car-door`, `crickets-loop`, `carrier-slam`, `sad-trombone`, `net-whoosh`, `net-thwack`.
    - Their RIFF size counted "WAVE" twice, 4 bytes too many, and Godot warned on import.
    - The fix is in their four makers, `design/sfx/make_{cart,home,trap,fight}_sounds.py`.
    - Remade, each file differs from before in that one header byte alone: the sound is byte for byte the same.
    - The import's eight size warnings are gone, and every WAV in `assets/audio` has a correct header.
- `logs/`: every run's latest log, from this list, `logs/whole-list.txt` (the 190 runs) and `logs/whole-list-reruns.txt` (the six reruns below).

### The scratch user folder, checked

- **The probe** (Windows 11, Godot 4.7.2, 20 Dec 2026): a script printing `OS.get_user_data_dir()`, run twice.
  - As is: `C:/Users/Dotbix/AppData/Roaming/Godot/app_userdata/The Noise Next Door`.
  - With `APPDATA` set to a scratch folder: `<scratch>/Godot/app_userdata/The Noise Next Door`, and Godot's own log went there.
- **The player's real folder** (`%APPDATA%\Godot\app_userdata\The Noise Next Door`), hashed before the list (20:07) and after it (20:41):
  - `settings.cfg` (SHA-256 `d19264e8…`) and `save_headless.cfg` (`39f1599b…`) are unchanged;
  - the tests' headless save and logs are in `../scratch-home` instead.
- **What did change there wasn't a test:**
  - a `save.cfg` (level 2) written at 20:09:56, and three new logs, 20:16 to 20:18;
  - those logs are windowed Vulkan runs, the author's own play: every test is headless;
  - `game_save.gd` writes `save.cfg` only in a run with a display. A headless run writes `save_headless.cfg`.

### How the list ran

- **Where:** a separate checkout of `0debb23`, `git worktree add --detach ../tnnd-baseline 0debb23`, with the three new scripts copied in. The author's uncommitted edits weren't measured.
- **Its import:** `--headless --path . --import` took 15 s and exited 0, with no `ERROR`. It created no file that isn't ignored: `git status` showed only the copied scripts.
- **No camping pack there,** as on a clean clone. The camp's map test skips its decisions check: 105 of 106.
- **The commands:**
  ```
  bash scripts/run-all.sh                                  # in ../tnnd-baseline, 20:10 to 20:40
  bash scripts/run-all.sh "^test_(cart|home|trap|caught|fight)\.gd 60|^test_cake_finale\.gd 30"   # after the WAV fix
  ```

### Results

190 runs, 1,762 s in all; 176 exited 0, 14 didn't.

| Test | Rates (failed where marked) | Result line |
|---|---|---|
| `a3_asset_check.gd` | 60 | PASS: 0 check(s) failed |
| `normal_map_calibration.gd` | 60 | DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `test_materials.gd` | 60 | PASS: 0 check(s) failed |
| `test_raccoon_rig.gd` | 60 | 111 passed, 0 failed |
| `test_leaf_burst_config.gd` | 60 | PASS: 0 check(s) failed |
| `test_campfire_smoke_config.gd` | 60 | PASS: 0 check(s) failed |
| `jump_pins.gd` | 60 | RESULT: all checks passed (26 checks) |
| `test_jump_states.gd` | 60 | RESULT: all checks passed (89 checks, 0 failed) |
| `test_moth_flutter.gd` | 60 | 22 passed, 0 failed |
| `test_moths_state.gd` | 60 | RESULT: all checks passed (15 checks, 0 failed) |
| `test_moth_guide.gd` | 60 | RESULT: all checks passed (11 checks, 0 failed) |
| `--sound-test` | 60 | RESULT: all checks passed |
| `--bubble-test` | 60 | RESULT: all checks passed (87 checks) |
| `--camp-test` | 60 | RESULT: all checks passed (31 checks) |
| `--tasks-test` | 60 | RESULT: all checks passed (48 checks) |
| `--plan-test` | 60 | RESULT: all checks passed (22 checks) |
| `--tutorial-test` | 60 | RESULT: all checks passed (41 checks) |
| `--fire-test` | 60 | RESULT: all checks passed (25 checks) |
| `--leaf-burst-test` | 60 | RESULT: all checks passed (37 checks) |
| `--smoke-test` | 60 | RESULT: all checks passed (20 checks) |
| `--smoke-load-test` | 60 | RESULT: all checks passed (8 checks) |
| `test_pizza_task.gd` | 60 | RESULT: all checks passed (21 checks, 0 failed) |
| `test_camper_huh.gd` | 60 | RESULT: all checks passed (6 checks, 0 failed) |
| `test_cake_finale.gd` | 30 **failed**, 60, 144 | RESULT: FAILED (33 checks, 1 failed); RESULT: all checks passed (33 checks, 0 failed) |
| `test_cooler_table.gd` | 30, 60, 144 | RESULT: all checks passed (18 checks, 0 failed) |
| `test_trip_line.gd` | 30, 60, 144 | RESULT: all checks passed (21 checks) |
| `test_mallet_stream.gd` | 30, 60, 144 | RESULT: all checks passed (21 checks) |
| `test_keeper_logs.gd` | 30, 60, 144 | RESULT: all checks passed (11 checks) |
| `test_solid_props.gd` | 30, 60, 144 | RESULT: all checks passed (4 checks) |
| `test_chase_anger.gd` | 30, 60, 144 | RESULT: all checks passed (6 checks) |
| `test_speaker_stump.gd` | 30, 60, 144 | RESULT: all checks passed (13 checks, 0 failed) |
| `test_chase_lane.gd` | 30, 60, 144 | RESULT: all checks passed (26 checks, 0 failed) |
| `test_camp_food.gd` | 30, 60, 144 | RESULT: all checks passed (13 checks) |
| `cost_effects.gd` | 60 **failed** | Done: FAILED |
| `--tent-test` | 60 | RESULT: all checks passed (23 checks) |
| `--bearbag-test` | 30, 60, 144 | RESULT: all checks passed (38 checks) |
| `test_box_scare.gd` | 30, 60, 144 | RESULT: all checks passed (30 checks, 0 failed) |
| `--cones-test` | 30, 60, 144 | RESULT: all checks passed (43 checks) |
| `--cone-shader-test` | 30, 60, 144 | RESULT: all checks passed (93 of 93 checks passed) |
| `test_jump_edges.gd` | 30, 60, 144 | RESULT: all checks passed (238 checks, 0 failed); RESULT: all checks passed (239 checks, 0 failed) |
| `--waves-test` | realtime | RESULT: all checks passed (15 checks) |
| `--title-test` | realtime | RESULT: all checks passed |
| `test_occupancy_map.gd` | 30, 60, 144 | RESULT: all checks passed (20 checks, 0 failed) |
| `test_camp_leads.gd` | 30, 60, 144 | RESULT: all checks passed (105 checks, 0 failed) |
| `test_teach.gd` | 60 | RESULT: all checks passed (14 checks, 0 failed) |
| `test_chair_drag.gd` | 30 **failed**, 60 **failed**, 144 **failed** | RESULT: 1 of 33 checks FAILED (33 checks) |
| `test_climb_trees.gd` | 30, 60, 144 | RESULT: all checks passed (8 checks) |
| `test_pause_menu.gd` | 30 **failed**, 60 **failed**, 144 **failed** | RESULT: 10 of 26 checks FAILED (26 checks); RESULT: 9 of 26 checks FAILED (26 checks) |
| `test_fonts.gd` | 30, 60, 144 | RESULT: PASS |
| `test_highway.gd` | 30, 60, 144 | RESULT: all checks passed (30 checks) |
| `test_city_ground.gd` | 30, 60, 144 | RESULT: all checks passed (51 checks) |
| `test_culvert.gd` | 30, 60, 144 | RESULT: all checks passed (15 checks) |
| `test_arrival.gd` | 30, 60, 144 | RESULT: all checks passed (16 checks) |
| `test_city_moth.gd` | 30, 60, 144 | RESULT: all checks passed (8 checks) |
| `test_city_music.gd` | 30, 60, 144 | RESULT: all checks passed (7 checks) |
| `test_dumpster.gd` | 30, 60, 144 | Level 2's diner yard: 22 checks, 0 failed |
| `test_pie.gd` | 30, 60, 144 | Level 2's diner patio: 27 checks, 0 failed |
| `test_donut.gd` | 30, 60, 144 | Level 2's cook's coffee break: 19 checks, 0 failed |
| `test_dominoes.gd` | 30, 60, 144 | RESULT: all checks passed (13 checks) |
| `test_diner_look.gd` | 30, 60, 144 | Level 2's diner, its look: 4 checks, 0 failed |
| `test_house_look.gd` | 30, 60, 144 | Level 2's houses, their look: 4 checks, 0 failed |
| `test_tree_crowns.gd` | 30, 60, 144 | 8 of 8 checks passed |
| `test_windows.gd` | 30, 60, 144 | windows: 16 of 16 checks passed |
| `test_fame.gd` | 30, 60, 144 | fame: 11 of 11 checks passed |
| `test_light.gd` | 30, 60, 144 | 11 of 11 checks passed |
| `test_dogs.gd` | 30, 60, 144 | 29 checks, 0 failed |
| `test_dog_trap.gd` | 30, 60, 144 | 12 checks, 0 failed |
| `test_dog_rigs.gd` | 30, 60, 144 | 37 of 37 checks passed |
| `test_dog_clips.gd` | 30, 60, 144 | 55 of 55 checks passed |
| `test_van.gd` | 30, 60, 144 | 25 checks, 0 failed |
| `test_net_swing.gd` | 30, 60, 144 | 10 checks, 0 failed |
| `test_take_back.gd` | 30, 60, 144 | 9/9 checks passed |
| `test_lot_bin.gd` | 30, 60, 144 | 4 checks, 0 failed |
| `test_human_officer.gd` | 30, 60, 144 | 15 checks, 0 failed |
| `test_cart.gd` | 30, 60, 144 | Level 2's car park: 20 checks, 0 failed |
| `test_hunt.gd` | 30, 60, 144 | 9 checks, 0 failed |
| `test_caught.gd` | 30, 60, 144 | 10 checks, 0 failed |
| `test_trap.gd` | 30, 60, 144 | 13 checks, 0 failed |
| `test_fight.gd` | 30, 60, 144 | 17 checks, 0 failed |
| `test_home.gd` | 30 **failed**, 60 **failed**, 144 **failed** | 18 checks, 8 failed |
| `teach/solution checks/exercise_1.gd` | 60 | RESULT: all checks passed (3 checks) |
| `teach/solution checks/exercise_2.gd` | 60 | RESULT: all checks passed (9 checks) |
| `teach/solution checks/exercise_3.gd` | 60 | RESULT: all checks passed (8 checks) |
| `teach/starter checks/exercise_1.gd` | 60 **failed** | RESULT: a check failed (0 passed before it) |
| `teach/starter checks/exercise_2.gd` | 60 **failed** | RESULT: a check failed (1 passed before it) |
| `teach/starter checks/exercise_3.gd` | 60 **failed** | RESULT: a check failed (0 passed before it) |
### The 14 that didn't exit 0

- **Expected:**
  - `cost_effects.gd` 60: its smoke check (effect_b), failing since the A7 baseline (22 Nov, the fire out).
  - The teach/ starter's three checks: each fails on its teaching message, as it must. The solution's three pass, 3, 9 and 8 checks.
- **`test_pause_menu.gd`,** 9 or 10 of 26 at every rate:
  - the pause page gained "How to play" as a seventh line, kept in the baseline;
  - the test still clicks and keys where the six lines were: "Controls: Enter turns to CONTROLS" got the PAUSED page with "How to play" listed;
  - the test needs bringing up to the page, measuring where the lines are now, with the same expected values (run 5).
- **`test_home.gd`,** 8 of 18 at every rate, before and after the WAV fix:
  - among them: his kneel's door "solid false"; the phone "in his right hand" got `mano_L`; the beanie given back; up to his hollow ("inf m from the hollow"); the van away; "the screen fades to black, then the title" ("fade -990 ticks after, black false");
  - panel 15 (kept with the game) changed the ending's close to the title's framing and "The End?", which accounts for the last;
  - the others aren't explained yet.
- **`test_chair_drag.gd`,** 1 of 33 at every rate: "turned 25 deg, by its back, move_back held 0.75 s ... his steps turn round 1 times (got gripped true, 1 at most)". The same check at every rate. Not explained yet.
- **`test_cake_finale.gd` 30,** 1 of 33, twice: "they chase him out of the camp and on, not giving up (got camper 18, 21.6 m off, then 17.9)". It passed at 60 and 144. Whether it's the checkout having no camping pack isn't checked.

### Found and left

- **`scripts/camp_finale.gd` line 620,** in the author's working tree (uncommitted, not in the baseline): `var first_time := not tasks.list.any(...)` doesn't parse. Godot reports "Cannot infer the type of "first_time" variable", and the windowed runs at 20:16 and 20:18 failed on it. `var first_time: bool = ...` would parse. It's the author's edit, so it's left as it is.
- `scripts/main.gd` and `scripts/camera_tuner.gd` have the author's uncommitted edits too.

### What the next run may rely on

- `bash scripts/run-test.sh <test> <fps|realtime> [timeout]` never touches the player's real `user://`: checked as above.
- `GODOT_PROJECT=teach/solution bash scripts/run-test.sh checks/exercise_N.gd 60` runs Assignment 9's checks.
- `bash scripts/run-all.sh [pattern]` runs the whole list or part of it.
- The baseline's results above, to compare against.

### Unverified

- That `HOME` moves `user://` on macOS or Linux: neither was run.
- Why `test_home.gd` and `test_chair_drag.gd` fail, and why the cake test fails at 30 fps.
- The list with the camping pack on disk. The camp test's decisions check (106th) only runs with it.

## Runs 4 and 5: the save rules, and the front door (20 Dec 2026)

At the author's word, "Start them". Built in this folder, tested in `../tnnd-baseline` with these files copied in: the author's working tree had a parse error in `scripts/camp_finale.gd` line 620 (their edit), so the game wouldn't load here.

**Files:**
- `scripts/safe_config.gd` (new): the save rules once, for both files. Read the version first; nothing live changes till the caller has checked the whole file; a newer file is never written over; a corrupt one is renamed `.bad` at the next write; written to `.tmp`, then renamed over.
- `scripts/game_save.gd`: `[meta] version=1`; level 1 to 2 checked; `path_override`; a headless run with none set reads and writes nothing (`save_headless.cfg` goes); `warning` ("Save couldn't be read.", "Save from a newer version.", "Couldn't save your progress.").
- `scripts/game_settings.gd`: the same; out-of-range values are corrupt, no longer clamped; warnings once a run.
- `scripts/title_menu.gd`: the warnings under the menu; focus grabbed as it starts; `accessibility_name` ("Main menu: New Game", "Settings menu: Music 10 of 10") and `accessibility_description` (the warnings).
- `scripts/pause_menu.gd`: the settings' warning on the line under the last; focus grabbed as it opens and given back as it closes; `accessibility_name` ("Paused: Resume").
- `scripts/title_screen.gd`, `scripts/title_test.gd`, `tests/test_city_ground.gd`, `tests/test_pause_menu.gd`: files of their own through `path_override`, where they set the player's aside and put them back. Their expected values are the same.
- `tests/test_save_rules.gd` (new, 26 checks) and `tests/test_front_door.gd` (new, 7 checks); both in `scripts/test-list.txt` and CLAUDE.md.

**Results** (60 fps unless said; in `../tnnd-baseline`):

| Test | Result |
|---|---|
| `test_save_rules.gd` | 26 of 26 |
| `test_front_door.gd` | 7 of 7, then Enter on Quit quit the game (exit 0) |
| `--title-test` (realtime) | all passed |
| `test_city_ground.gd` | 51 of 51 |
| `test_trap.gd`, `test_caught.gd` | 13 of 13, 10 of 10 |
| `test_cake_finale.gd` | 33 of 33 |
| `test_fonts.gd`, `--tutorial-test` | passed, 41 of 41 |
| `test_pause_menu.gd` | 9 of 26 failed, as at the baseline: the How to play page, not fixed (below) |

**One difference from the brief:** "Couldn't save your progress." shows under the title's menu, which comes straight after Level 1's card, not under the card itself: `camp_finale.gd` was mid-edit by the author.

**Not done:** `test_pause_menu.gd` brought up to the How to play page. The page now has seven lines, How to play and Quit sharing the last, and the test's clicks and keys land elsewhere from its first mouse check on.

## Run 6: the export (20 Dec 2026)

Windows Desktop on Forward Plus, the brief's target. From `d54d16a` with `export_presets.cfg` (new, uncommitted).

- **Templates:** the official `Godot_v4.7.2-stable_export_templates.tpz` (1,281,349,702 bytes, its SHA-512 matching the release's `SHA512-SUMS.txt`), unpacked into `%APPDATA%\Godot\export_templates\4.7.2.stable\` (35 files). Exports run with the real `APPDATA`, not run-test.sh's scratch, or the templates aren't found.
- **The preset:** "Windows Desktop", x86_64, `all_resources`; it excludes `tests/`, `previews/`, `asset_room/`, `hint_experiment/`, `logs/`, `tools/`, `youtube/`, `audit/`, `design/`, `teach/`, `pitch/`, `captures/` and `assets/props/camping_pack/`. No credentials (`.godot/export_credentials.cfg` is ignored and was never written). `application/modify_resources=false`, so no rcedit is needed.
- **`--export-pack "Windows Desktop"`:** exit 0 in 12 s, 36,120,372 bytes, 392 files (`design/a10/export/pack-listing.txt`, from the export's own "Storing File" lines). Nothing from the excluded folders or the camping pack; the main scene, every script, the font and all 27 sounds are in it.
- **`--export-release "Windows Desktop"`:** exit 0 in 4 s. `the-noise-next-door.exe` 109,268,480 bytes and `the-noise-next-door.pck` 36,120,372 bytes in `../tnnd-export/`, outside git. SHA-256s in `design/a10/export/SHA256.txt`.
- **Run:** the exported exe, `--headless --quit-after 600`, with a scratch `APPDATA`: exit 0, no error or warning (`design/a10/export/run-headless.log`).
- **State claimed:** export-ready, by that evidence. **Not done:** a windowed play of the exported build: the author's.

## Run 3 (the audit) and run 7 (the records), 20 Dec 2026

- **`audit/laugh_past_edge.gd`** (new), the author's gap: `bash scripts/run-test.sh audit/laugh_past_edge.gd 60 600`, and at 30 and 144. It measures, it doesn't judge. At all three rates: no free man at his routine is within earshot (7.5 m, 8 less a margin) of any spot 1 m past the map's edge; the nearest is 13.5 m (the lane, east, the camper), 16.1 m (the trail, west), 16.5 m (the forest, north) and 18.9 m (the forest, south). So no laugh past the edge was measured: in normal play only a man already drawn out near the edge could hear one. The run is in `../tnnd-baseline` (the game as at `d54d16a`).
- **The records:** `PERFORMANCE.md` (new; both cost scripts against `a6` and `a9`, a quiet run and a busy one), `README.md` (an Assignment 10 section at the top, two stale lines fixed), `TEST-REPORT.md` (this assignment's, HUMAN CHECK lines left to the author), `FRICTIONAL.md` (this assignment's, drafted from the record, the author's words quoted, the five capacities left to the author), `SOURCES.md` (this assignment's tools and the labour-separation disclosure).
- **`GDD.md` 2.0:** its labels, by a helper agent; see its own report.
- **Unverified:** the author's playtest, the exported build in play, quit-relaunch-Continue, the five capacities' moments.

## The clean clone (20 Dec 2026)

- **A fresh clone of `18907d2`** in `../a10-check`, no camping pack: import exit 0 in 10 s, no errors, `git status --short` empty; `--quit-after 120` exit 0.
- **The subset run there:** `test_save_rules.gd` 26, `test_front_door.gd` 7, `test_occupancy_map.gd` 20, teach/solution 3, 9 and 8 all passing; teach/starter each failing on its teaching check, as expected. Commands and exits in TEST-REPORT.md, "Clean clone".
- **Not run there:** the rest of the whole list (`bash scripts/run-all.sh`, about 30 minutes): the author's choice, for the deadline.
- **The author's checks, since:** the full play-through, the exported build played in its window (sound, font, keys), and quit, relaunch, Continue: each done and working, in the author's words in TEST-REPORT.md.

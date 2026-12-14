# Logs, consolidated

What stays in `logs/` on main:
- `<test>_<fps>fps.log` and `<test>_realtime.log`: the latest run of each test, rewritten by `scripts/run-test.sh`;
- `*_preview_frames.log`: the preview tools' frame logs (`previews/`), one of them read by `tools/crop_loop_strips.gd`;
- this file.

The runs kept as evidence for the assignments, 42 folders and 15 one-off logs (831 files), left main on 14 Dec 2026, when Assignment 9 was merged in. They're consolidated here: each log reduced to its result line, or to its last line where it has none. Every one is still at the tag named, in full: for example `git show a7:logs/a7-baseline-final/SUMMARY.txt`, or on GitHub under `https://github.com/Abhinow1997/the-noise-next-door/tree/<tag>/logs/`.

(Consolidated by Claude Code from the logs themselves, at my word: "consolidated version of the logs".)

**Reading the counts:** Passed and Failed are what each log's result line says. Some failures were expected: the waves and title tests under `--fixed-fps`, which need the real clock; the mutations, broken on purpose; and `cost_effects.gd`'s smoke case, which has found the fire out since before the animation. Other is a log with no pass or fail, such as an import, a timing or a cache state.

## The folders

| Folder | Added | At tag | Files | Passed | Failed | Other |
|---|---|---|---|---|---|---|
| [a9-final/](#a9-final-2026-12-12-201042e-at-tag-a9) | 2026-12-12, `201042e` | `a9` | 88 | 83 | 2 | 2 |
| [a7-fresh-cache/](#a7-fresh-cache-2026-11-21-a99493d-at-tag-a7) | 2026-11-21, `a99493d` | `a7` | 6 | 3 | 0 | 3 |
| [a7-mutations/](#a7-mutations-2026-11-21-6161ecf-at-tag-a7) | 2026-11-21, `6161ecf` | `a7` | 17 | 3 | 12 | 1 |
| [a7-pins/](#a7-pins-2026-11-21-1232706-at-tag-a7) | 2026-11-21, `1232706` | `a7` | 1 | 1 | 0 | 0 |
| [a7-baseline-after/](#a7-baseline-after-2026-11-22-82c9fc1-at-tag-a7) | 2026-11-22, `82c9fc1` | `a7` | 38 | 34 | 1 | 2 |
| [a7-baseline-before/](#a7-baseline-before-2026-11-22-82c9fc1-at-tag-a7) | 2026-11-22, `82c9fc1` | `a7` | 28 | 24 | 1 | 2 |
| [a7-baseline-final/](#a7-baseline-final-2026-11-22-0c6b93c-at-tag-a7) | 2026-11-22, `0c6b93c` | `a7` | 39 | 35 | 1 | 2 |
| [a7-mutations-bone/](#a7-mutations-bone-2026-11-22-0c6b93c-at-tag-a7) | 2026-11-22, `0c6b93c` | `a7` | 6 | 1 | 1 | 3 |
| [a7-mutations-moth/](#a7-mutations-moth-2026-11-22-b1736e3-at-tag-a7) | 2026-11-22, `b1736e3` | `a7` | 5 | 1 | 3 | 0 |
| [a6-after-camp/](#a6-after-camp-2026-11-07-16f36e3-at-tag-a6) | 2026-11-07, `16f36e3` | `a6` | 17 | 13 | 2 | 1 |
| [a6-after-eat-anim/](#a6-after-eat-anim-2026-11-07-1667891-at-tag-a6) | 2026-11-07, `1667891` | `a6` | 21 | 17 | 2 | 1 |
| [a6-after-roast/](#a6-after-roast-2026-11-07-27753cc-at-tag-a6) | 2026-11-07, `27753cc` | `a6` | 18 | 14 | 2 | 1 |
| [a6-after-steal/](#a6-after-steal-2026-11-07-b241fc7-at-tag-a6) | 2026-11-07, `b241fc7` | `a6` | 21 | 17 | 2 | 1 |
| [a6-after-tutorial/](#a6-after-tutorial-2026-11-07-e3ec96e-at-tag-a6) | 2026-11-07, `e3ec96e` | `a6` | 18 | 14 | 2 | 1 |
| [a6-baseline/](#a6-baseline-2026-11-07-5928130-at-tag-a6) | 2026-11-07, `5928130` | `a6` | 17 | 13 | 2 | 1 |
| [a6-step0/](#a6-step0-2026-11-07-d641932-at-tag-a6) | 2026-11-07, `d641932` | `a6` | 20 | 16 | 2 | 1 |
| [a6-step2/](#a6-step2-2026-11-07-10c6e2c-at-tag-a6) | 2026-11-07, `10c6e2c` | `a6` | 4 | 1 | 2 | 1 |
| [a6-step3-after/](#a6-step3-after-2026-11-07-271687d-at-tag-a6) | 2026-11-07, `271687d` | `a6` | 25 | 19 | 5 | 1 |
| [a6-step3-before/](#a6-step3-before-2026-11-07-271687d-at-tag-a6) | 2026-11-07, `271687d` | `a6` | 18 | 17 | 0 | 1 |
| [a6-arrival/](#a6-arrival-2026-11-08-766f07e-at-tag-a6) | 2026-11-08, `766f07e` | `a6` | 22 | 18 | 2 | 1 |
| [a6-campfire/](#a6-campfire-2026-11-08-766f07e-at-tag-a6) | 2026-11-08, `766f07e` | `a6` | 23 | 19 | 2 | 1 |
| [a6-caught-sync/](#a6-caught-sync-2026-11-08-502dc4e-at-tag-a6) | 2026-11-08, `502dc4e` | `a6` | 27 | 23 | 2 | 1 |
| [a6-chase-drop/](#a6-chase-drop-2026-11-08-a2328b6-at-tag-a6) | 2026-11-08, `a2328b6` | `a6` | 27 | 23 | 2 | 1 |
| [a6-cost/](#a6-cost-2026-11-08-da498a2-at-tag-a6) | 2026-11-08, `da498a2` | `a6` | 2 | 0 | 0 | 2 |
| [a6-fire-circle/](#a6-fire-circle-2026-11-08-a12f234-at-tag-a6) | 2026-11-08, `a12f234` | `a6` | 27 | 23 | 2 | 1 |
| [a6-fire-off-caught/](#a6-fire-off-caught-2026-11-08-665180c-at-tag-a6) | 2026-11-08, `665180c` | `a6` | 27 | 23 | 2 | 1 |
| [a6-firelight/](#a6-firelight-2026-11-08-766f07e-at-tag-a6) | 2026-11-08, `766f07e` | `a6` | 24 | 20 | 2 | 1 |
| [a6-gpu/](#a6-gpu-2026-11-08-cf9b7c3-at-tag-a6) | 2026-11-08, `cf9b7c3` | `a6` | 4 | 0 | 0 | 4 |
| [a6-hiding/](#a6-hiding-2026-11-08-766f07e-at-tag-a6) | 2026-11-08, `766f07e` | `a6` | 23 | 19 | 2 | 1 |
| [a6-props-todo/](#a6-props-todo-2026-11-08-a2328b6-at-tag-a6) | 2026-11-08, `a2328b6` | `a6` | 27 | 23 | 2 | 1 |
| [a6-slow-pan/](#a6-slow-pan-2026-11-08-665180c-at-tag-a6) | 2026-11-08, `665180c` | `a6` | 27 | 23 | 2 | 1 |
| [a6-smoke-r1/](#a6-smoke-r1-2026-11-08-9cd79df-at-tag-a6) | 2026-11-08, `9cd79df` | `a6` | 1 | 1 | 0 | 0 |
| [a6-step4/](#a6-step4-2026-11-08-872ed53-at-tag-a6) | 2026-11-08, `872ed53` | `a6` | 1 | 1 | 0 | 0 |
| [a6-step5/](#a6-step5-2026-11-08-970744c-at-tag-a6) | 2026-11-08, `970744c` | `a6` | 2 | 1 | 0 | 1 |
| [a6-step6-build/](#a6-step6-build-2026-11-08-0419416-at-tag-a6) | 2026-11-08, `0419416` | `a6` | 17 | 15 | 0 | 2 |
| [a6-tent/](#a6-tent-2026-11-08-766f07e-at-tag-a6) | 2026-11-08, `766f07e` | `a6` | 24 | 20 | 2 | 1 |
| [a6-bearbag/](#a6-bearbag-2026-11-19-dc8ff17-at-tag-a7) | 2026-11-19, `dc8ff17` | `a7` | 26 | 24 | 0 | 1 |
| [a6-confused/](#a6-confused-2026-11-19-dc8ff17-at-tag-a7) | 2026-11-19, `dc8ff17` | `a7` | 25 | 23 | 0 | 1 |
| [a6-handover-waves/](#a6-handover-waves-2026-11-19-dc8ff17-at-tag-a7) | 2026-11-19, `dc8ff17` | `a7` | 9 | 9 | 0 | 0 |
| [a6-music-speaker/](#a6-music-speaker-2026-11-19-dc8ff17-at-tag-a7) | 2026-11-19, `dc8ff17` | `a7` | 14 | 14 | 0 | 0 |
| [a6-run-scribe-cones/](#a6-run-scribe-cones-2026-11-19-dc8ff17-at-tag-a7) | 2026-11-19, `dc8ff17` | `a7` | 20 | 18 | 2 | 0 |
| [a6-title-music/](#a6-title-music-2026-11-19-dc8ff17-at-tag-a7) | 2026-11-19, `dc8ff17` | `a7` | 10 | 10 | 0 | 0 |

## Assignment 9

### a9-final/ (2026-12-12, `201042e`, at tag `a9`)

From its summary: The occupancy map's final run, for TEST-REPORT.md

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a9/logs/a9-final

| Log | Result |
|---|---|
| `00_import.log` | import: 0 ERROR lines |
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bearbag-test_60fps.log` | RESULT: all checks passed (55 checks) |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `cost_effects_60fps.log` | Done: FAILED |
| `fire-test_60fps.log` | RESULT: all checks passed (25 checks) |
| `jump_pins_60fps.log` | RESULT: all checks passed (26 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `on-battery/no-pack/test_camp_leads_144fps.log` | RESULT: all checks passed (105 checks, 0 failed) |
| `on-battery/no-pack/test_camp_leads_30fps.log` | RESULT: all checks passed (105 checks, 0 failed) |
| `on-battery/no-pack/test_camp_leads_60fps.log` | RESULT: all checks passed (105 checks, 0 failed) |
| `on-battery/with-pack/test_camp_leads_144fps.log` | RESULT: all checks passed (106 checks, 0 failed) |
| `on-battery/with-pack/test_camp_leads_30fps.log` | RESULT: all checks passed (106 checks, 0 failed) |
| `on-battery/with-pack/test_camp_leads_60fps.log` | RESULT: 2 of 106 checks failed |
| `plan-test_60fps.log` | RESULT: all checks passed (22 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (48 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (23 checks) |
| `test_box_scare_144fps.log` | RESULT: all checks passed (30 checks, 0 failed) |
| `test_box_scare_30fps.log` | RESULT: all checks passed (30 checks, 0 failed) |
| `test_box_scare_60fps.log` | RESULT: all checks passed (30 checks, 0 failed) |
| `test_cake_finale_144fps.log` | RESULT: all checks passed (32 checks, 0 failed) |
| `test_cake_finale_30fps.log` | RESULT: all checks passed (32 checks, 0 failed) |
| `test_cake_finale_60fps.log` | RESULT: all checks passed (32 checks, 0 failed) |
| `test_camp_food_144fps.log` | RESULT: all checks passed (13 checks) |
| `test_camp_food_30fps.log` | RESULT: all checks passed (13 checks) |
| `test_camp_food_60fps.log` | RESULT: all checks passed (13 checks) |
| `test_camp_leads_144fps.log` | RESULT: all checks passed (105 checks, 0 failed) |
| `test_camp_leads_30fps.log` | RESULT: all checks passed (105 checks, 0 failed) |
| `test_camp_leads_60fps.log` | RESULT: all checks passed (105 checks, 0 failed) |
| `test_camper_huh_60fps.log` | RESULT: all checks passed (6 checks, 0 failed) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_chase_anger_144fps.log` | RESULT: all checks passed (6 checks) |
| `test_chase_anger_30fps.log` | RESULT: all checks passed (6 checks) |
| `test_chase_anger_60fps.log` | RESULT: all checks passed (6 checks) |
| `test_chase_lane_144fps.log` | RESULT: all checks passed (17 checks, 0 failed) |
| `test_chase_lane_30fps.log` | RESULT: all checks passed (17 checks, 0 failed) |
| `test_chase_lane_60fps.log` | RESULT: all checks passed (17 checks, 0 failed) |
| `test_cooler_table_144fps.log` | RESULT: all checks passed (18 checks, 0 failed) |
| `test_cooler_table_30fps.log` | RESULT: all checks passed (18 checks, 0 failed) |
| `test_cooler_table_60fps.log` | RESULT: all checks passed (18 checks, 0 failed) |
| `test_jump_edges_144fps.log` | RESULT: all checks passed (238 checks, 0 failed) |
| `test_jump_edges_30fps.log` | RESULT: all checks passed (239 checks, 0 failed) |
| `test_jump_edges_60fps.log` | RESULT: all checks passed (238 checks, 0 failed) |
| `test_jump_states_60fps.log` | RESULT: all checks passed (89 checks, 0 failed) |
| `test_keeper_logs_144fps.log` | RESULT: all checks passed (11 checks) |
| `test_keeper_logs_30fps.log` | RESULT: all checks passed (11 checks) |
| `test_keeper_logs_60fps.log` | RESULT: all checks passed (11 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_mallet_stream_144fps.log` | RESULT: all checks passed (21 checks) |
| `test_mallet_stream_30fps.log` | RESULT: all checks passed (21 checks) |
| `test_mallet_stream_60fps.log` | RESULT: all checks passed (21 checks) |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `test_moth_flutter_60fps.log` | 22 passed, 0 failed |
| `test_moth_guide_60fps.log` | RESULT: all checks passed (11 checks, 0 failed) |
| `test_moths_state_60fps.log` | RESULT: all checks passed (15 checks, 0 failed) |
| `test_occupancy_map_144fps.log` | RESULT: all checks passed (20 checks, 0 failed) |
| `test_occupancy_map_30fps.log` | RESULT: all checks passed (20 checks, 0 failed) |
| `test_occupancy_map_60fps.log` | RESULT: all checks passed (20 checks, 0 failed) |
| `test_pizza_task_60fps.log` | RESULT: all checks passed (21 checks, 0 failed) |
| `test_raccoon_rig_60fps.log` | 76 passed, 0 failed |
| `test_solid_props_144fps.log` | RESULT: all checks passed (4 checks) |
| `test_solid_props_30fps.log` | RESULT: all checks passed (4 checks) |
| `test_solid_props_60fps.log` | RESULT: all checks passed (4 checks) |
| `test_speaker_stump_144fps.log` | RESULT: all checks passed (13 checks, 0 failed) |
| `test_speaker_stump_30fps.log` | RESULT: all checks passed (13 checks, 0 failed) |
| `test_speaker_stump_60fps.log` | RESULT: all checks passed (13 checks, 0 failed) |
| `test_teach_60fps.log` | RESULT: all checks passed (14 checks, 0 failed) |
| `test_trip_line_144fps.log` | RESULT: all checks passed (20 checks) |
| `test_trip_line_30fps.log` | RESULT: all checks passed (20 checks) |
| `test_trip_line_60fps.log` | RESULT: all checks passed (20 checks) |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (41 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (15 checks) |
| `with-pack/test_camp_leads_144fps.log` | RESULT: all checks passed (106 checks, 0 failed) |
| `with-pack/test_camp_leads_30fps.log` | RESULT: all checks passed (106 checks, 0 failed) |
| `with-pack/test_camp_leads_60fps.log` | RESULT: all checks passed (106 checks, 0 failed) |

## Assignment 7

### a7-fresh-cache/ (2026-11-21, `a99493d`, at tag `a7`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a7-fresh-cache

| Log | Result |
|---|---|
| `00_cache_state.txt` | no result line; its last: no .godot: an empty import cache |
| `01_import.log` | import: 0 ERROR lines |
| `02_test_balloon_float_60fps.log` | 23 passed, 0 failed |
| `02_test_jump_states_60fps.log` | RESULT: all checks passed (82 checks, 0 failed) |
| `02_test_raccoon_rig_60fps.log` | 37 passed, 0 failed |
| `03_revision.txt` | no result line; its last: 16ee0fe |

### a7-mutations/ (2026-11-21, `6161ecf`, at tag `a7`)

From its summary: Step 6 mutations, 21 Nov 2026 21:04, each in a git worktree from d2a306b; Godot 4.7.2 headless

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a7-mutations

| Log | Result |
|---|---|
| `m1_subname_bob.log` | 34 passed, 1 failed |
| `m1_subname_moth.log` | 35 passed, 5 failed |
| `m2_loop_bored.log` | 50 passed, 1 failed |
| `m2_loop_climb.log` | 50 passed, 1 failed |
| `m2_loop_idle.log` | 50 passed, 1 failed |
| `m2_loop_moth.log` | 39 passed, 1 failed |
| `m2_loop_run.log` | 50 passed, 1 failed |
| `m2_loop_sleep.log` | 50 passed, 1 failed |
| `m2_loop_sneak.log` | 50 passed, 1 failed |
| `m2_loop_walk.log` | 50 passed, 1 failed |
| `m3_cell.log` | 38 passed, 2 failed |
| `m4_contrast.log` | 44 passed, 7 failed |
| `m4_import.log` | import: 0 ERROR lines |
| `m4_test_balloon_3d.log` | 35 passed, 0 failed |
| `m4_test_moth_flutter.log` | 40 passed, 0 failed |
| `m4_test_raccoon_rig.log` | 51 passed, 0 failed |

### a7-pins/ (2026-11-21, `1232706`, at tag `a7`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a7-pins

| Log | Result |
|---|---|
| `jump_pins_60fps.log` | RESULT: all checks passed (26 checks) |

### a7-baseline-after/ (2026-11-22, `82c9fc1`, at tag `a7`)

From its summary: Assignment 7 baseline, after: c14faf9 CLAUDE.md brought up to date with the kept brief; the wrapper's latest logs

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a7-baseline-after

| Log | Result |
|---|---|
| `00_import.log` | import: 0 ERROR lines |
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bearbag-test_60fps.log` | RESULT: all checks passed (41 checks) |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `cost_effects_60fps.log` | Done: FAILED |
| `fire-test_60fps.log` | RESULT: all checks passed (25 checks) |
| `jump_pins_60fps.log` | RESULT: all checks passed (26 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (22 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (48 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_balloon_3d_60fps.log` | 35 passed, 0 failed |
| `test_balloon_task_60fps.log` | RESULT: all checks passed (69 checks, 0 failed) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_jump_edges_144fps.log` | RESULT: all checks passed (238 checks, 0 failed) |
| `test_jump_edges_30fps.log` | RESULT: all checks passed (239 checks, 0 failed) |
| `test_jump_edges_60fps.log` | RESULT: all checks passed (238 checks, 0 failed) |
| `test_jump_states_60fps.log` | RESULT: all checks passed (89 checks, 0 failed) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `test_moth_flutter_60fps.log` | 40 passed, 0 failed |
| `test_moths_state_60fps.log` | RESULT: all checks passed (15 checks, 0 failed) |
| `test_raccoon_rig_60fps.log` | 51 passed, 0 failed |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (34 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (14 checks) |

### a7-baseline-before/ (2026-11-22, `82c9fc1`, at tag `a7`)

From its summary: Assignment 7 baseline, before: 3e0266c Assignment 7's test wrapper: a run also fails on "Failed loading resource" (Claude Code)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a7-baseline-before

| Log | Result |
|---|---|
| `00_import.log` | import: 0 ERROR lines |
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bearbag-test_60fps.log` | RESULT: all checks passed (41 checks) |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `cost_effects_60fps.log` | Done: FAILED |
| `fire-test_60fps.log` | RESULT: all checks passed (25 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (22 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (48 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (34 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (14 checks) |

### a7-baseline-final/ (2026-11-22, `0c6b93c`, at tag `a7`)

From its summary: Assignment 7 baseline, after (final): 160c0eb NotebookLM pack for Assignment 7's explainer video, as of 8bf28c9

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a7-baseline-final

| Log | Result |
|---|---|
| `00_import.log` | import: 0 ERROR lines |
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bearbag-test_60fps.log` | RESULT: all checks passed (41 checks) |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `cost_effects_60fps.log` | Done: FAILED |
| `fire-test_60fps.log` | RESULT: all checks passed (25 checks) |
| `jump_pins_60fps.log` | RESULT: all checks passed (26 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (22 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (48 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_balloon_3d_60fps.log` | 35 passed, 0 failed |
| `test_balloon_task_60fps.log` | RESULT: all checks passed (71 checks, 0 failed) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_jump_edges_144fps.log` | RESULT: all checks passed (238 checks, 0 failed) |
| `test_jump_edges_30fps.log` | RESULT: all checks passed (239 checks, 0 failed) |
| `test_jump_edges_60fps.log` | RESULT: all checks passed (238 checks, 0 failed) |
| `test_jump_states_60fps.log` | RESULT: all checks passed (89 checks, 0 failed) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `test_moth_flutter_60fps.log` | 22 passed, 0 failed |
| `test_moth_guide_60fps.log` | RESULT: all checks passed (9 checks, 0 failed) |
| `test_moths_state_60fps.log` | RESULT: all checks passed (15 checks, 0 failed) |
| `test_raccoon_rig_60fps.log` | 51 passed, 0 failed |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (34 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (15 checks) |

### a7-mutations-bone/ (2026-11-22, `0c6b93c`, at tag `a7`)

From its summary: The bone-track mutation, 22 Nov 2026 19:10, in a git worktree (git worktree add --detach, then removed) at 160c0eb (NotebookLM pack for Assignment 7's explainer video, as of 8bf28c9); Godot 4.7.2 headless

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a7-mutations-bone

| Log | Result |
|---|---|
| `m0_control.log` | 51 passed, 0 failed |
| `m0_import.log` | import: 0 ERROR lines |
| `m1_import.log` | import: 0 ERROR lines |
| `m1_subname_bone.log` | 50 passed, 1 failed |
| `zz_mutate_bone.gd.txt` | no result line; its last: return scene |

### a7-mutations-moth/ (2026-11-22, `b1736e3`, at tag `a7`)

From its summary: The new moth's mutations, 22 Nov 2026 15:31, each in a git worktree from c14faf9 plus the working tree's uncommitted moth; Godot 4.7.2 headless

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a7-mutations-moth

| Log | Result |
|---|---|
| `m0_control.log` | 22 passed, 0 failed |
| `m1_subname.log` | 20 passed, 2 failed |
| `m2_loop.log` | 21 passed, 1 failed |
| `m3_cell.log` | 20 passed, 2 failed |

## Assignment 6

### a6-after-camp/ (2026-11-07, `16f36e3`, at tag `a6`)

From its summary: Run at 62ee5fb on assignment-6 (working tree: 11 changed), Sat Nov  7 14:02:08 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-after-camp

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |

### a6-after-eat-anim/ (2026-11-07, `1667891`, at tag `a6`)

From its summary: Run at b241fc7 on assignment-6 (working tree: 9 changed), Sat Nov  7 19:54:06 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-after-eat-anim

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-after-roast/ (2026-11-07, `27753cc`, at tag `a6`)

From its summary: Run at e3ec96e on assignment-6 (working tree: 8 changed), Sat Nov  7 16:56:52 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-after-roast

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `tutorial-test_60fps.log` | RESULT: all checks passed (21 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |

### a6-after-steal/ (2026-11-07, `b241fc7`, at tag `a6`)

From its summary: Run at 4880462 on assignment-6 (working tree: 8 changed), Sat Nov  7 19:38:41 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-after-steal

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-after-tutorial/ (2026-11-07, `e3ec96e`, at tag `a6`)

From its summary: Run at 16f36e3 on assignment-6 (working tree: 20 changed), Sat Nov  7 16:03:33 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-after-tutorial

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `tutorial-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |

### a6-baseline/ (2026-11-07, `5928130`, at tag `a6`)

From its summary: Baseline at 62ee5fb on assignment-6, Sat Nov  7 13:40:57 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-baseline

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |

### a6-step0/ (2026-11-07, `d641932`, at tag `a6`)

From its summary: Run at ed05ada on assignment-6 (working tree: 1 changed), Sat Nov  7 18:36:05 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-step0

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (21 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-step2/ (2026-11-07, `10c6e2c`, at tag `a6`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-step2

| Log | Result |
|---|---|
| `clean_60fps.log` | PASS: 0 check(s) failed |
| `mutation-1-godot3-name_60fps.log` | FAIL: 1 check(s) failed |
| `mutation-2-value_60fps.log` | FAIL: 1 check(s) failed |
| `preview_headless_30fps.log` | no result line; its last: at: clear (core/io/resource.cpp:822) |

### a6-step3-after/ (2026-11-07, `271687d`, at tag `a6`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-step3-after

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `leaf-burst-mutation-1-reuse_60fps.log` | RESULT: SOME CHECKS FAILED (34 checks) |
| `leaf-burst-mutation-2-on-load_60fps.log` | RESULT: SOME CHECKS FAILED (37 checks) |
| `leaf-burst-mutation-3-no-ratio_60fps.log` | RESULT: SOME CHECKS FAILED (37 checks) |
| `leaf-burst-mutation-4-never-freed_60fps.log` | RESULT: SOME CHECKS FAILED (37 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `mutation-godot3-name_config_60fps.log` | FAIL: 1 check(s) failed |
| `mutation-godot3-name_state_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-step3-before/ (2026-11-07, `271687d`, at tag `a6`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-step3-before

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-arrival/ (2026-11-08, `766f07e`, at tag `a6`)

From its summary: Run at 1667891 on assignment-6 (working tree: 22 changed), Sun Nov  8 12:48:23 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-arrival

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-campfire/ (2026-11-08, `766f07e`, at tag `a6`)

From its summary: Run at 1667891 on assignment-6 (working tree: 32 changed), Sun Nov  8 13:34:57 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-campfire

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (15 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-caught-sync/ (2026-11-08, `502dc4e`, at tag `a6`)

From its summary: Run at 665180c on assignment-6 (working tree: 36 changed), Sun Nov  8 20:10:45 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-caught-sync

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (23 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (29 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-chase-drop/ (2026-11-08, `a2328b6`, at tag `a6`)

From its summary: Run at a12f234 on assignment-6 (working tree: 48 changed), Sun Nov  8 19:13:54 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-chase-drop

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (23 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-cost/ (2026-11-08, `da498a2`, at tag `a6`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-cost

| Log | Result |
|---|---|
| `claude_code_rerun_60fps.log` | Done: all cases measured in their stated states |
| `session_run_60fps.log` | Done: all cases measured in their stated states |

### a6-fire-circle/ (2026-11-08, `a12f234`, at tag `a6`)

From its summary: Run at cf9b7c3 on assignment-6 (working tree: 36 changed), Sun Nov  8 17:38:26 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-fire-circle

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (23 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-fire-off-caught/ (2026-11-08, `665180c`, at tag `a6`)

From its summary: Run at a2328b6 on assignment-6 (working tree: 41 changed), Sun Nov  8 19:57:49 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-fire-off-caught

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (23 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-firelight/ (2026-11-08, `766f07e`, at tag `a6`)

From its summary: Run at 1667891 on assignment-6 (working tree: 46 changed), Sun Nov  8 15:04:36 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-firelight

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (17 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-gpu/ (2026-11-08, `cf9b7c3`, at tag `a6`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-gpu

| Log | Result |
|---|---|
| `gpu_time_first_try_rtx4050_windowed.log` | no result line; its last: b    mean 3.119  median 3.042  min 3.001  p95 3.461  max 3.864 |
| `gpu_time_rtx4050_windowed.log` | no result line; its last: b    blocks 3  mean 3.525  median 3.332  p95 5.628  block means 3.532, 3.505, 3.539 |
| `visual_profiler_frame_22184_rtx4050.webp` | no result line; its last: J�{L�pܚwb�O4v���Q��s���-Y��eA��y[�L'𒫫��$�B#�Yu�n �)����ΜR �2�Kl�����sb�>�9P~�Ȋr��y��ǸewI%� |
| `visual_profiler_frame_22184_rtx4050.webp.import` | import: 0 ERROR lines |

### a6-hiding/ (2026-11-08, `766f07e`, at tag `a6`)

From its summary: Run at 1667891 on assignment-6 (working tree: 36 changed), Sun Nov  8 14:23:58 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-hiding

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (15 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-props-todo/ (2026-11-08, `a2328b6`, at tag `a6`)

From its summary: Run at a12f234 on assignment-6 (working tree: 37 changed), Sun Nov  8 19:02:33 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-props-todo

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (23 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-slow-pan/ (2026-11-08, `665180c`, at tag `a6`)

From its summary: Run at a2328b6 on assignment-6 (working tree: 36 changed), Sun Nov  8 19:49:19 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-slow-pan

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (23 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-smoke-r1/ (2026-11-08, `9cd79df`, at tag `a6`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-smoke-r1

| Log | Result |
|---|---|
| `r1_config_60fps.log` | PASS: 0 check(s) failed |

### a6-step4/ (2026-11-08, `872ed53`, at tag `a6`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-step4

| Log | Result |
|---|---|
| `r1_config_60fps.log` | PASS: 0 check(s) failed |

### a6-step5/ (2026-11-08, `970744c`, at tag `a6`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-step5

| Log | Result |
|---|---|
| `config_60fps.log` | PASS: 0 check(s) failed |
| `preview_headless_30fps.log` | no result line; its last: at: clear (core/io/resource.cpp:822) |

### a6-step6-build/ (2026-11-08, `0419416`, at tag `a6`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-step6-build

| Log | Result |
|---|---|
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `preview_headless_30fps.log` | no result line; its last: at: clear (core/io/resource.cpp:822) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |

### a6-tent/ (2026-11-08, `766f07e`, at tag `a6`)

From its summary: Run at 1667891 on assignment-6 (working tree: 41 changed), Sun Nov  8 14:46:01 PST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a6/logs/a6-tent

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (15 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (28 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (13 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-bearbag/ (2026-11-19, `dc8ff17`, at tag `a7`)

From its summary: Run at 1578035 on assignment-6 (working tree: the confused animation and the bear bag), Tue Nov 10 21:28:50 EST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a6-bearbag

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bearbag-test_60fps.log` | RESULT: all checks passed (41 checks) |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (23 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (29 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-confused/ (2026-11-19, `dc8ff17`, at tag `a7`)

From its summary: Run at 1578035 on assignment-6 (working tree: the confused clip, with the elbow forward), Tue Nov 10 18:57:40 EST 2026

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a6-confused

| Log | Result |
|---|---|
| `a3_asset_check_60fps.log` | PASS: 0 check(s) failed |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_144fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_30fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (23 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `normal_map_calibration_60fps.log` | no result line; its last: DX (blue_metal_plate_nor_dx_1k.png, 1024 x 1024): directx = false 1.573, directx = true 0.427 |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `test_campfire_smoke_config_60fps.log` | PASS: 0 check(s) failed |
| `test_leaf_burst_config_60fps.log` | PASS: 0 check(s) failed |
| `test_materials_60fps.log` | PASS: 0 check(s) failed |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (29 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-handover-waves/ (2026-11-19, `dc8ff17`, at tag `a7`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a6-handover-waves

| Log | Result |
|---|---|
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (29 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (14 checks) |

### a6-music-speaker/ (2026-11-19, `dc8ff17`, at tag `a7`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a6-music-speaker

| Log | Result |
|---|---|
| `bearbag-test_60fps.log` | RESULT: all checks passed (41 checks) |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (23 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (29 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

### a6-run-scribe-cones/ (2026-11-19, `dc8ff17`, at tag `a7`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a6-run-scribe-cones

| Log | Result |
|---|---|
| `bearbag-test_60fps.log` | RESULT: all checks passed (41 checks) |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cone-shader-test_60fps.log` | RESULT: all checks passed (93 of 93 checks passed) |
| `cones-test_144fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_30fps.log` | RESULT: all checks passed (43 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `fire-test_60fps.log` | RESULT: all checks passed (25 checks) |
| `leaf-burst-test_60fps.log` | RESULT: all checks passed (37 checks) |
| `plan-test_60fps.log` | RESULT: all checks passed (22 checks) |
| `smoke-load-test_60fps.log` | RESULT: all checks passed (8 checks) |
| `smoke-test_60fps.log` | RESULT: all checks passed (20 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (48 checks) |
| `tent-test_60fps.log` | RESULT: all checks passed (16 checks) |
| `title-test_60fps.log` | RESULT: SOME CHECKS FAILED |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (34 checks) |
| `waves-test_60fps.log` | RESULT: SOME CHECKS FAILED (14 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (14 checks) |

### a6-title-music/ (2026-11-19, `dc8ff17`, at tag `a7`)

Raw logs: https://github.com/Abhinow1997/the-noise-next-door/tree/a7/logs/a6-title-music

| Log | Result |
|---|---|
| `bearbag-test_60fps.log` | RESULT: all checks passed (41 checks) |
| `bubble-test_60fps.log` | RESULT: all checks passed (87 checks) |
| `camp-test_60fps.log` | RESULT: all checks passed (31 checks) |
| `cones-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `plan-test_60fps.log` | RESULT: all checks passed (19 checks) |
| `sound-test_60fps.log` | RESULT: all checks passed |
| `tasks-test_60fps.log` | RESULT: all checks passed (43 checks) |
| `title-test_realtime.log` | RESULT: all checks passed |
| `tutorial-test_60fps.log` | RESULT: all checks passed (29 checks) |
| `waves-test_realtime.log` | RESULT: all checks passed (13 checks) |

## One-off logs

Runs outside the test list: windowed captures, reimports, the shaders' mutations and the old realtime runs.

| Log | Added | At tag | Result |
|---|---|---|---|
| `bubble-demo-check-window.stderr.log` | 2026-11-01, `febce30` | `a5` | empty |
| `bubble-demo-check-window.stdout.log` | 2026-10-29, `2d05a57` | `a5` | RESULT: all checks passed (87 checks) |
| `bubble-demo-check.log` | 2026-10-29, `2d05a57` | `a5` | RESULT: all checks passed (87 checks) |
| `capture-window.stderr.log` | 2026-11-01, `febce30` | `a5` | empty |
| `capture-window.stdout.log` | 2026-10-29, `2d05a57` | `a5` | no result line; its last: HOLDING the alarm 1.0 frame: take your OS screenshot now, then press F9 in the game window to finish. |
| `fresh-import.log` | 2026-10-29, `82365df` | `a5` | import: 0 ERROR lines |
| `mutation-rename_60fps.log` | 2026-10-29, `f7a8503` | `a5` | RESULT: SOME CHECKS FAILED (87 of 93 checks passed) |
| `mutation-semicolon_60fps.log` | 2026-10-29, `f7a8503` | `a5` | RESULT: SOME CHECKS FAILED (85 of 93 checks passed) (1 line with SCRIPT ERROR, SHADER ERROR or Failed loading resource) |
| `mutation-source-color_60fps.log` | 2026-11-01, `f66d385` | `a5` | FAIL: 1 check(s) failed |
| `reimport-after-editor-2.log` | 2026-11-01, `febce30` | `a5` | import: 0 ERROR lines |
| `reimport-after-editor.log` | 2026-11-01, `245f766` | `a5` | import: 0 ERROR lines |
| `reimport-cooler-uid.log` | 2026-11-01, `a0e7049` | `a5` | import: 0 ERROR lines |
| `smoke-mutation-1-amount_60fps.log` | 2026-11-08, `0286ea2` | `a6` | RESULT: SOME CHECKS FAILED (20 checks) |
| `title-test_nofixedfps.log` | 2026-10-28, `4e92a5f` | `a5` | RESULT: all checks passed |
| `waves-test_nofixedfps.log` | 2026-10-28, `4e92a5f` | `a5` | RESULT: all checks passed (13 checks) |

## Project context

- **Engine:** Godot 4.7.2 stable, GDScript; `config/features` `"4.7"`, `"Forward Plus"`; 1280 × 720, physics interpolation
  on (`project.godot`). The wrapper looks for `Godot_v4.7.2-stable_win64_console.exe` (`scripts/run-test.sh:18`). The
  project is the repo root, so the course's `godot/shaders/`, `animations/`, `tests/` are `shaders/`, `animations/`
  (the moth's clip; the raccoon's are in his `.glb`, the campers' in theirs), `tests/`.
- **Scene:** `res://main.tscn` (`run/main_scene`), one `Node3D` running `scripts/main.gd`, which adds `Campsite.new()`.

### The jump: imported 3D rig (the animation's brief, at `829bfe1`: "The two clips"; its phases from "the jump plays as it did before")
- **Rig:** `assets/characters/raccoon_v2.glb` (from `raccoon_v2.blend` by `assets/characters/export_raccoon_v2.py`;
  actions in `design/character/raccoon_v2/anim.py`; `anim_jump.py` rebuilds `jump` alone). Import: `animation/fps=24`
  (`raccoon_v2.glb.import:34`); each clip's loop mode in `_subresources` (:42) → `"animations"` → its name →
  `settings/loop_mode`; nothing in code sets one. Loaded by `_build_rigged()` (`scripts/raccoon_model.gd:385`); scene
  `raccoon_model.tscn`; its `AnimationPlayer` found in the instanced rig (:395), held in `_anim`.
- **Nine clips** (`CLIPS`, `ONE_SHOTS`, `raccoon_model.gd:44-47`): the seven loops `LOOP_LINEAR`; `jump` (10 frames, keys
  0, 3, 6, 10) and `jump_land` (4 frames) `LOOP_NONE`, blended in over `JUMP_BLEND` 0.08 s (:40).
- **State machine:** in `scripts/player.gd` (`jump()` :436, `_jump_pose()` :445, `_end_jump()` :476, `jumping` :158,
  `signal landed` :13, `JUMP_*`/`AIR_CONTROL`/`LAND_TIME` :96-103; `_physics_process()` :253 sets `model.jumping` and
  `model.landing` :277-278; each takeoff adds one to `model.jump_id`; a tree hop shows as a jump, `_show_tree_hop()` :847).
  Clips picked in `raccoon_model.gd`: `_process_rigged()` :469 → `_rigged_state()` :558 → `_change_animation()` :543,
  against `assigned_animation` (:485). No `AnimationTree`. Read by `cone_driver.gd:96`, `_on_landed()` (`campsite.gd:581`,
  `HEAR_STEPS` 6 m) and `scripts/tasks_test.gd:268-285`.

### The moth's flutter (the graded sprite clip): `Sprite3D` + `AnimationPlayer` frame track
- **Sheet:** `assets/sprites/moth_lowpoly/moth_lowpoly.png` (the author's generated image beside it, made the sheet by
  `tools/make_moth_sheet.gd`; `ATTRIBUTION.md` there), 512 × 512 cells, `hframes` 2 × `vframes` 2, cells 0–3;
  `animations/moth_flutter.tres` (0, 1, 2, 3, 2, 1); one moth, `props/moths.tscn`, driver `props/moths.gd`.
- **Its job** ("he helps user navigate to the main area"): on a New Game it guides him from his tree to the camp
  (`guide()`, from `main.gd`, until "Investigate the music"), then it's over the fire while it's `burning()`.
- **Balloons:** gone since 27 Nov 2026 (still at `e21bb3a`, 22 Nov). In their place the trip line, `scripts/camp_trip.gd`
  (task `trip` till 8 Dec; since then the rope is the cake's task's): the coil on the gear corner's barrel, tie spots
  (E held), the line, `camp_person.gd` `trip_over()` and each figure's `stumble`/`stumble_up`. The girl's chair and
  her `sit` stay, `scripts/camp_chair.gd`.
- **The chase's lane** (30 Nov 2026): `scripts/chase_lane.gd`, built by `forest.gd` (trees in it left out, as in the
  camp's clearings, so nothing else moves): plank fences on the water's layer, the broken board's gap on layer 13
  (`player.gd` GAP_LAYER: solid to him but while he's sneaking), its floor in the campers' walkways (PURSUE follows them).
  Its end is a farm gate in the forest's east hedge, shut but in the cake's chase; through it with the beanie the chase is
  over (`camp_finale.gd` AWAY), the camper slams it behind him (`camp_person.gd` GATE), and "To be continued" comes 22 m past.
- **The cake's song** (7 Dec 2026, `camp_finale.gd`): once all 8 of the camp's tasks are done (since 9 Dec; Happy
  Birthday then takes over the music, `main.gd` `birthday_music`) the camper sets the cake, unlit, on the picnic table's
  north end, paces out his way to the girl's chair (`his_way()`, footprints while the coil's in his mouth), and task
  `cake` goes on the list, the only one it shows from then (`camp_tasks.gd` `shown()`). The crate's rope tied across that way ticks it and brings the cake out: lit, everyone at her
  chair singing, he carries it to her and trips (`stumble`), the cake on his face. His beanie flies off, the raccoon
  fetches it on his own (`player.gd` `fetch()`, the keys held), and the chase starts. Untied first, it's a miss: they
  sing, he takes it back, and the task's undone. Its test starts from the developer menu's "fire" point.

### The occupancy map (this change, from 10 Dec 2026; `CHANGE-BRIEF.md`, "How the map works")
- **`scripts/occupancy_map.gd`:** the map alone: plain arithmetic on packed arrays, no nodes, no random numbers, and
  no `class_name` (load it with `preload()`, so nothing depends on the editor's class list in a headless run). A
  position is a `Vector2` of x and z. `hear()`, `place()`, `forget()`, `spread()` (or `spread_part()`: the same sums,
  a band of rows at a time), `clear()`, `normalise()`, `update()`; `SPREAD` 0.8 is its own, added to the brief's
  numbers before the commit.
- **Its spread** gathers each cell's chance from the old grid into a new one, the quick way where all eight neighbours
  are open (`_plain`). Timed headless (10 Dec 2026, every cell holding chance): alone, 0.9 ms a spread of 74 × 74 and
  0.42 ms of 50 × 50, the same through local names as through members; in the game, about 1.0 ms of 50 × 50, so its
  budget is measured in the camp.
- **Its test:** `tests/test_occupancy_map.gd`, 20 checks (M1, M2, M3, M5, M6, M7's part, the spread in parts). Broken on
  purpose four ways (corners cut, the spread done in place, a noise multiplied in, no guard on an empty map), it fails
  each time.
- **The camp's map, `scripts/camp_leads.gd`,** made by `campsite.gd` after its walkways:
  - walls read on its first physics tick by shape queries, a cell-sized box 0.1 to 1.0 m up against static bodies on
    layer 1 and the water's (about 12 ms, once); the walkways' navmesh, asked on that tick, answered all solid;
  - asleep till a noise someone hears (`campsite.gd` `noise()` → `heard()`; not the music cutting out, nor while the
    tutorial runs); seen (`saw()` → `seen()`), all of it goes on him and it sleeps;
  - an update every 6 ticks: the spread in two halves (a noise between them finishes it first), each camper's clearing
    on its own tick (`in_view()`: the cells with chance in the box round their cone; `sees_cells()`: `vision_cone.gd`
    `sees_points()`, `sees_point()`'s test for them all on one ray query, at `camp_person.gd` `standing_sight()`; the
    bush and the box only from `PEEK`), the end with the last clearing;
  - their eyes while it's awake: `camp_person.gd` `_head_turn()` reads the head off their clip's keys (`_clip_head()`,
    `_clip_t` kept on the physics tick from where `_play()` started it), not the drawn skeleton; a clip blending in,
    the new one's; one `_play()` didn't start (a fall, getting up), as drawn;
  - `CELL` 0.75 m, not the brief's 0.5 m, which cost up to 3.6 ms in one tick, and the spread over two ticks: the
    brief's own fallbacks, in its revision of 10 Dec 2026 ("cells of 0.75 m, and the spread over two ticks");
  - one man to each lead (`heard()`, its order to each who heard it a `camp_person.gd` `Heard`): of the free men who
    heard it (`free_for()`), the shortest walk on the walkways; the others look from where they stand. He walks up to
    it, or into `PEEK` of a hiding spot it came from (`peek_at()`), looks about facing `look_spot()`, and it's done
    (`looked()`). One nobody's on is done once its spot's been seen, or after `LEAD_KEEP`; `DONE` is dropped. The
    keeper's box sends its own (`camp_box.gd` → `claim()`). The brief's revision of 10 Dec 2026 ("when a lead's done,
    and the man sent").
  - after a lost chase (`camp_person.gd` `_chase()` → `lost()`; a shoo's, `_after_him()`, is as before): all of the
    chance where he was last seen, and each man who was after him, once he's scratched his head, takes one look on
    his way back (`after_look()`, `_after_look()`): the likeliest cell within `AFTER_NEAR` of him, more than `CLAIM`
    from the others', walked to within `AFTER_WALK` and looked at for `AFTER_LOOK`, all in RETURN; with none that
    near, straight back. The brief's revision of 11 Dec 2026 ("the one look after a lost chase").
- **The F3 view, `scripts/leads_view.gd`** (`ai_debug`, in `main.gd` `INPUTS`): the chance as heat, cleared cells blue,
  each lead a ring with a line from its man, so too each look after a lost chase, a label in the corner.
- **Their test:** `tests/test_camp_leads.gd`, 106 checks: walls, asleep, F3, M1, M4 against the cones, leads kept and
  moved, a noise between the spread's halves, step 5's scenarios (one laugh all three men hear, two laughs,
  footfalls, the bush, the box, the keeper lured off the fire, seen while checking, M7), step 6's two lost chases
  (round a tent, its two men put on its near side as it gives up: one look each; in the open, a man either side of
  where he was last seen: straight back), and step 7's: three leads open (a camper's part 0.2 ms a tick on average,
  0.8 ms in all), alarmed campers clearing, their eyes against a posed copy of each rig (within 0.05°), the cost, and
  the same decisions at 30, 60 and 144 (`DECISIONS`: who's sent, in order, and how many ticks after what sent him;
  where, only for the looks after a lost chase). A tick timed over its budget, 2 ms, or 4 ms where an alarmed camper
  clears (`ALARMED_TICK_BUDGET`), is done again on that tick and counted at three times that (`_retime`): three runs
  had one interrupted. The brief's revision of 12 Dec 2026 ("the cost, and the same decisions at every frame rate").
  `DECISIONS` was logged with the camping pack on disk: without it the campers walk round none of its props and decide
  otherwise, so that one check is skipped, saying why (105 checks). Its revision of 12 Dec 2026 ("the camp's test
  without the camping pack").
  Measured headless (12 Dec 2026): awake, 0.22 to 0.25 ms a tick on average; the most in one tick 0.83 to 0.88 ms,
  and 2.1 to 2.6 ms where an alarmed camper cleared; three leads open, 0.22 to 0.27 ms a tick in all.
- **teach/** (step 9, from 12 Dec 2026; its `.gdignore` keeps it out of this project): `teach/starter/` and
  `teach/solution/`, two standalone Godot 4.7 greybox projects (gl_compatibility; a fenced 18 x 12 m floor, three
  tents, B and C touching at a corner, a bush, three guards, a target moved with the keys, Space a noise, F3 the
  map), the same but for `occupancy_map.gd`, `search.gd` and `project.godot`'s name. The solution's map is the
  game's, byte for byte; the starter's has `hear()`, `spread()`, `clear()` and `normalise()` emptied. Each has
  `checks/exercise_1.gd` to `exercise_3.gd` (3, 9 and 8 checks on the solution; on the starter each fails at its
  first, on its message), run from the project's folder:
  `godot --headless --fixed-fps 60 --path . --script res://checks/exercise_1.gd`. Its documents: `TUTORIAL.md` (an
  outline: its explanations are the author's to write), `DEBUGGING.md`, `REPORT.md` (drafts), `LICENSE` (MIT).
  `tests/test_teach.gd` (14 checks) runs each check on both projects, and on four wrong answers made in copies of
  the solution under `user://teach_mutants`, cleared after.

### Tests: always `bash scripts/run-test.sh <test> <fps|realtime> [timeout-s]`, from the repo root
- `--name` runs `main.tscn` with that flag (parsed in `scripts/main.gd:410-483`): `--x-test` runs `scripts/x_test.gd`
  (`--bearbag-test` `bear_bag_test.gd`; `--leaf-burst-test`, `--smoke-test`, `--smoke-load-test` and `--cone-shader-test`
  `tests/leaf_burst_state_test.gd`, `campfire_smoke_state_test.gd`, `cone_shader_test.gd`). Anything else runs
  `res://tests/<file>` with `--script`. Headless; `<fps>` adds `--fixed-fps <fps>`, `realtime` omits it (audio, the
  clock); timeout 120 s; log `logs/<name>_<fps>fps.log` or `_realtime.log`; exit 1 on `SHADER ERROR`, `SCRIPT ERROR`
  or `Failed loading resource`, 124 on timeout. `tests/track_check.gd` is a shared helper, not run on its own.
- `logs/` keeps each test's latest run and the preview tools' frame logs. Earlier runs kept as evidence are consolidated
  in `logs/CONSOLIDATED.md` (14 Dec 2026), each log's result line; the raw logs are at the tag it names.
```
bash scripts/run-test.sh <test> 60  # each: a3_asset_check.gd normal_map_calibration.gd test_materials.gd test_raccoon_rig.gd
  # test_leaf_burst_config.gd test_campfire_smoke_config.gd jump_pins.gd test_jump_states.gd test_moth_flutter.gd
  # test_moths_state.gd test_moth_guide.gd --sound-test --bubble-test --camp-test
  # --tasks-test --plan-test --tutorial-test --fire-test --leaf-burst-test --smoke-test --smoke-load-test
  # test_pizza_task.gd test_camper_huh.gd (after `e21bb3a`); test_cake_finale.gd,
  # test_cooler_table.gd, test_trip_line.gd, test_mallet_stream.gd, test_keeper_logs.gd, test_solid_props.gd and
  # test_chase_anger.gd, test_speaker_stump.gd, test_chase_lane.gd and test_camp_food.gd also at 30 and 144
bash scripts/run-test.sh cost_effects.gd 60 300   # also --tent-test, --bearbag-test and test_box_scare.gd (also at
  # 30 and 144), with 300
bash scripts/run-test.sh --cones-test 30          # and 60, 144; so too --cone-shader-test and test_jump_edges.gd
bash scripts/run-test.sh --waves-test realtime    # and --title-test; under --fixed-fps each fails one check: expected
bash scripts/run-test.sh test_occupancy_map.gd 60 # this change's: the map alone, 20 checks; also at 30 and 144
bash scripts/run-test.sh test_camp_leads.gd 60 300  # the camp's map, its leads and F3, 106 checks (105 without the
  # camping pack: the decisions skipped); also at 30, 144
bash scripts/run-test.sh test_teach.gd 60 300     # teach/: its two projects and their checks, 14 checks
```
- **Baseline** (22 Nov, `logs/a7-baseline-final/` at tag `a7`, `160c0eb`): earlier tests at 11 Nov counts but waves 15, `cost_effects`
  3/4 (fire out; open). The animation's: rig 51, pins 26, states 89, edges 239/238/238, moth 22, moths 15, guide 9, balloons 35, 71.
## Headless facts
- Headless is a dummy renderer: no GPU particle process (a GPU effect's CPU price is near zero), and on 4.7.2 a one-shot
  `GPUParticles3D` never emits `finished` (7 Nov 2026): free a burst on a timer.
- A headless run advances clips and reads their structure. It draws nothing, so whether the motion reads is not
  observable here (seen 21 Nov 2026: a clip and the rig's `walk` moved their property and bone).
- Key times are 32-bit floats; compare them with a tolerance (21 Nov: 5/24 s reads back 0.2083333284 after a save).
- `value_track_get_update_mode` applies only to value tracks (21 Nov: on a bone track it prints an `ERROR`, which
  the wrapper doesn't catch, and answers `UPDATE_CONTINUOUS`).
- A `MultiMesh`'s instance transforms read back as zero headless (7 Dec 2026, the cake's footprints): keep what was set
  where a test can read it (`camp_finale.gd` `_marks`).
- Frame strips come from a windowed Movie Maker run, which I start.
- Under `--fixed-fps`, game time follows frames, not the clock; physics runs at 60 ticks a second at every rate.
- A one-shot that has run out reads `current_animation` as `""`; `assigned_animation` keeps its name (21 Nov 2026).
- The glb importer keeps each clip's `settings/loop_mode` from `_subresources` after an empty-cache `--import`; without
  it the loops import as `LOOP_NONE` (21 Nov, `logs/a7-mutations/` at tag `a7`, M4 and its contrast). It drops a key its neighbours
  already give (a shin within 0.04° of straight lost its frame-3 key), so the rig's read-back allows 0.1° for a hold.
- The two clocks, measured (21 Nov): the rig's clip changes one physics tick (0.017 s) after the game, for the jump at
  60 and 144 fps and a gait change at 60; for the jump at 30 fps, one or two ticks (up to 0.033 s).
- A `frame` track on continuous updates (22 Nov, a scratch copy of the moth's clip): with nearest interpolation it shows
  the same as discrete; with linear, cells change halfway between keys. Only the update-mode check catches it.
- GDScript's `%` has no `%g` or `%e` (10 Dec 2026): a format string with one prints `ERROR: String formatting error`,
  even when its check passes, and the wrapper doesn't catch it. Use `%s` for a float that may be tiny.
- On the headless 64 × 64 canvas, the "!" over an alarmed camper (`camp_input.gd` :168 → `scribbles.gd` :230) now and
  then prints `ERROR: Invalid polygon data, triangulation failed`: its marks are a few pixels across. The wrapper
  doesn't catch it. Seen 12 Dec 2026 in the camp test's alarmed scenario (17, 45 and 96 times at 30, 60 and 144 fps),
  and once before, in `bearbag-test` at 144. Not the map's.
- At `--fixed-fps 30` a key pressed through `Input.parse_input_event()` reaches the game a tick or two later now and
  then (12 Dec 2026): a frame runs two physics ticks, and the key arrives as a frame starts. Compare decisions by the
  ticks after what caused them, not by the physics frame.
## Current change
@CHANGE-BRIEF.md

## Ownership
- Every file in `shaders/` is hand-written by the human and is never edited by an agent: not created, rewritten,
  reformatted or "fixed". If a shader looks wrong, report it and stop.
- Clips live as resources: in `animations/` (`.tres`/`.res`), in the scene that owns them, or, for the rig, as actions
  in `raccoon_v2.glb` with import settings in its `.import`. Never built in code at runtime: no `Animation.new()`,
  `add_track()`, `track_insert_key()` or `loop_mode =` in game scripts.
- The camping pack's models (`assets/props/camping_pack/`, GGiedrius, since 26 Nov 2026) are on disk only: its
  licence forbids redistributing the raw files and the repo is public. Never commit them, copy them to a tracked
  path or add them to a zip. The game (`scripts/camp_dressing.gd`) and every test must work without them.
- The particle effects' settings stay in `effects/` scenes. The brief's tables are the source of every timing; a change
  starts as a dated revision of `CHANGE-BRIEF.md`, made by the human.

## One authority
Exactly one node writes to each animated node. Never add a second writer to one that already has one.
- **The rig's `AnimationPlayer`:** `scripts/raccoon_model.gd` only (`play()` :438, :595; `seek()` :542, :599;
  `speed_scale` :537). `player.gd` writes the model's inputs (`jumping`, `landing`, `jump_id`, `leap`, `squash`,
  `pitch`, `reach`, `dragging`, `pushing`, `rummaging` and `drag_way` since 27 Nov, `working` since 7 Dec),
  never the player. In `jump` and `jump_land` the
  leap `seek()` (:540-542, `not jumping`) doesn't run. `raccoon_flex.gd`, `raccoon_eat.gd`, `raccoon_grab.gd` (his
  reach for what he grabs, since 26 Nov), the `TwoBoneIK3D` and `raccoon_grab.gd`'s `PawsFlat` write bones after it
  as `SkeletonModifier3D`s, in that order, by design. A held thing is placed only by `player.gd` `_carry()`; a snack
  (`snack`: the tutorial's marshmallow, the cooler's fish, a bear bag treat, since 8 Dec the camp's food once he's
  started on it) by what gave it (`roast_plate.gd`, `camp_puzzles.gd`, `camp_bear_bag.gd`, `camp_food.gd`).
  The girl's chair is placed only by `camp_chair.gd` (dragged, since 28 Nov).
  The keeper's box is placed only by `camp_box.gd`: dragged, and since 29 Nov in a camper's hands as he takes it away.
  The speaker is moved only by `camp_puzzles.gd` (since 30 Nov: rocked, toppled off its stump, set back up).
- **The moth's:** `props/moths.gd`: plays `flutter`, seeks it half a frame in, writes no game state.
- **The stream's flow** (since 27 Nov 2026): `props/stream_flow.tscn`'s player, its clip `animations/stream_flow.tres`, played
  once by `scripts/forest.gd`. The camper's mallet is placed by `scripts/camp_mallet.gd`, except in his mouth (`_carry()`)
  or in a camper's hand (`camp_person.gd` TAKE). The keeper's log is placed only by `camp_person.gd` (`_process`).
- **The low-poly man's `lift`, `carry`, `toss`** (since 28 Nov 2026, the keeper's logs): played by `camp_person.gd`, as his others.
- **Each camper's:** `scripts/camp_person.gd` (`_play()`; `trip_over()` and `get_up()` play `stumble`, `stumble_up`).
  The rope's coil, when it isn't in his mouth, is placed only by `scripts/camp_trip.gd`.
- **The occupancy map** (this change, from 10 Dec 2026): written only by `scripts/camp_leads.gd`, on the physics tick.
  `scripts/occupancy_map.gd` is its arithmetic alone, with no nodes, and `teach/solution/`'s copy is that file byte for
  byte. The F3 view (`scripts/leads_view.gd`) reads it and writes nothing. While the map's awake, the campers' eyes read
  their clip's head on the physics tick and write nothing; their players stay `camp_person.gd`'s.
- **Not this change's, already two writers:** the dancers' players, played by `scripts/camp_person.gd` (`_play()`
  :1080) and sought and sped by `scripts/campsite.gd` (:361-362, :665) for the beat. Leave as is; don't copy.

## Godot 4 names
Godot 4 only. Never Godot 3's: `Animation.loop` (a bool), `playback_speed`, `playback_process_mode`, `AnimatedSprite`,
`Spatial`, `Particles`, `SpatialMaterial`, `flags_unshaded`, `params_billboard_mode`, `flags_transparent`.
- **Seen working in this repo:** `AnimationPlayer` `play(name, blend)`, `seek(t, true)`, `speed_scale`,
  `current_animation`, `assigned_animation`, `current_animation_position`, `current_animation_length`,
  `get_animation_list()`, `get_animation()`; `Animation.loop_mode`, `LOOP_LINEAR` (`raccoon_model.gd`); `Sprite3D`
  `pixel_size`, `billboard`, `alpha_cut` (`SpriteBase3D.ALPHA_CUT_*`), `texture_filter` (`main.gd:1297-1306`).
- **Read back on 4.7.2** (ClassDB, scratch checks, 21 Nov 2026): the rig's `callback_mode_process` 1 (`..._PROCESS_IDLE`)
  and `step` 1/24; `LOOP_NONE`/`LOOP_LINEAR`/`LOOP_PINGPONG`, `length`, `TYPE_VALUE`, `TYPE_POSITION_3D`,
  `value_track_set_update_mode()`/`get`, `UPDATE_DISCRETE`, `track_get_path()`, `track_get_key_time()`,
  `AnimationLibrary`; `Sprite3D.hframes`/`vframes`/`frame`; `TEXTURE_FILTER_NEAREST`.

## Out of scope
- Movement, collision, input and keys. This change's one addition: the `ai_debug` action on F3 for the map's view,
  added in `main.gd` `INPUTS` beside the others (F1 and F9 are the developer menu's). The jump moves as the game's own
  (`dc8ff17`): takeoff on the tick F is seen, a 12-tick landing (`LAND_TIME` 0.2 s). F wakes him in the hollow into the
  leap out. The other leaps and hops keep the run clip; only a hop off a tree shows `jump` and `jump_land`.
- The campers, except this change's named ones (the brief's "Named changes"): one man sent to each noise and the
  others looking from where they stand; one look each after a lost chase; their eyes on the clip's head while the map's
  awake; and `vision_cone.gd`'s point test for the map, the cone's own sight unchanged. Everything else they do stays,
  with their clips (`walk`, `run`, `carry`, `dance`, `look_about`, `confused`, `bend`, `stumble`, `sit`) and the loops
  in each `.glb.import`. The tutorial, the tasks, the fire's life; `shaders/`, the particle effects, every look but the
  F3 view; the renderer, `project.godot`; the seven raccoon clips' keys (only their loop mode moved, into the `.import`).
- What any existing test expects, unless a revision of the brief names the change. A test may change how it measures
  only with the same expected value.
- Presentation reads game state and never writes it; the knot, the release, the girl's call and the task are game code.
  The F3 view reads the map and writes nothing.

## Unconfirmed
- The new moth's seam over five wraps on its own (its look in play was the guide's, "Feels right"); the rest done.
- `--jump-test` (`scripts/main.gd:423,797-800`) only presses jump for a screenshot; it checks nothing.
- `run-test.sh`'s third argument is only the timeout, so `--*-shots=<folder>` options can't go through it.

# Change brief: The Noise Next Door

`the-noise-next-door` · CSYE 7270 · Assignment 10, Final Project: From Brief to Export · v1, 20 Dec 2026 · branch `main`

This is the plan for this assignment, written before its build runs. As the course asks, this file now holds only this assignment.

The brief before it, Assignment 9's, is in history: as handed in at `a9` (`bbe2d3b`, 12 Dec 2026), and with every later revision, and my keep of 20 Dec 2026, at `e1f8713`. Later changes go below as dated revisions, and the original text stays.

**Status (20 Dec 2026).**
- **Drafted by Claude Code** from the code and the assignment's text, in `design/a10/BRIEF-DRAFT.md`, where its drafts stay. Sections 1 to 7 at my word, "Yes, start those"; sections 8 to 11 after "The game overall has been completed".
- **Kept by me** on 20 Dec 2026: "Keep it".
- **My choices** are quoted where they're made. Everything else is Claude Code's, kept as it stands.
- **The gap audit and the proposed order of runs** are in `design/a10/AUDIT.md`.
- **When it's committed:** before run 2, the first build run.

**Marked "Mine":** a choice the assignment or my own rules leave to me, still open.

---

## 1. The element: the occupancy map, in the finished game

**No change of technique.** It's Assignment 9's occupancy map, `scripts/occupancy_map.gd`, as the campers' shared belief of where the raccoon might be.

**Where it works:** Level 1's camp, in `main.tscn`, from the end of the tutorial to Level 1's card.
- `campsite.gd` builds it (`camp_leads.gd`, its one writer), with its F3 view (`leads_view.gd`).
- **It does:** one man sent to each noise someone hears, the others looking from where they stand; and after a lost chase, one look each.

**Where it doesn't work:**
- the tutorial: no leads while it runs (`camp_leads.gd` `heard()`, `lost()`);
- Level 2, the city: none, by Level 2's decision 8, kept 16 Dec 2026;
- the ending at his tree: no campers.

**What "finishing it" means here:** it's already in real play. Finishing it is showing it does its job beside the systems built since A9, and probing one case its tests don't cover (my audit, section 6). If the audit finds a fault, the fix is a dated revision first.

**What changes when other systems are live** (Claude Code's reading of the code, 20 Dec 2026):

| System | What it does to the map |
|---|---|
| **The party's music** | Heard 0.6 times as far while it plays (`campsite.gd` `PARTY_MASK`), unless the noise is sharp (his laugh, his footfalls). So fewer men hear a dull noise, and fewer leads start |
| **The cake party** | Men gathering at her chair (`GATHER`) can't be sent (`camp_person.gd` `can_be_sent()`). A noise then makes a lead that nobody's on. It waits till its spot is seen, or `LEAD_KEEP` |
| **The bear bag's finale** | From the bag on her head to the run's mouth, nobody can be sent (`camp.let_be()`, `finale_hold`) |
| **The cake's chase** | Pursuit (`PURSUE`) never gives up, so it never loses him, and there's no lost-chase look. The run past the camp's edge is off the map's grid (18.5 m round the camp's middle) |
| **Climbing** | Up a tree once they've given up on him there, nobody can be sent (`let_be()`). Up the bag's limb he's hidden (`vision_cone.gd` `hidden()`, `on_limb`), so his laugh from it puts chance on the ground under him |
| **The bush and the keeper's box** | Seen into only from `PEEK`. The box's rustle sends its own man (`claim()`) |
| **The tasks** | A man carrying a log or the speaker, or at the plug, isn't sent. At a routine job (stoking, pegging) he can be: that's the lure |

## 2. The test contract

**What tests read:**
- **The map's own rules** (M1 to M7, `tests/test_occupancy_map.gd`): the map, a plain object with no nodes, through its public functions and arrays. It's the thing under test.
- **The game-level checks** (who's sent, the looks, and any new A10 check): only what play shows or the game logs:
  - each camper's `state` and position, and which way they face;
  - who's sent where and when (`camp_leads.gd` `sent_log`);
  - whether the map is awake, and how many leads are open.
- **The raccoon:** moved only by real input (`Input.parse_input_event()`), or placed as a printed fixture (the test prints where it puts him and why).
- **Time:** physics ticks, at `--fixed-fps` 30, 60 and 144, the same decisions at each.

**What they never read:**
- a camper's private fields (`_sent`, `_clip_t` and the like);
- a node's internals that play doesn't show;
- the frame a path arrives on.

**Today's `test_camp_leads.gd`** also reads the map's cells for M4 (the map against the cone) and for the cost. That stays: it's the map's agreement rule, read as a rule, not a behaviour. Moving those checks into a test of their own is optional, and mine.

## 3. The save rules (before any code)

**What persists: the save and the settings.** My choice, on 20 Dec 2026: "Save and settings".
- **The save:** the level he's reached.
- **The settings:** the music and effects volumes, and full screen.

Each is its own file, under the same rules. The rules below are the save's. The settings' differences follow them.

Claude Code's suggestion: the rules written once, in one small helper both files use, so they can't drift apart.

**The path:**
- `user://save.cfg`. On Windows that's `%APPDATA%\Godot\app_userdata\The Noise Next Door\save.cfg`.
- The path is injectable: `game_save.gd` keeps it in a static that a test can set.

**The format:** a Godot ConfigFile (text):

```
[meta]
version=1
[game]
level=2
```

**Reading,** in this order, into a local copy. Nothing live changes (the title's Continue, the level chosen) till the whole file has passed:
1. The file's missing: no save. Level 1, Continue faint, no warning. It's a first run.
2. It doesn't parse: corrupt.
3. `[meta] version`:
   - missing, with a valid `[game] level`: version 0, the save as written from 16 to 20 Dec 2026, read as it is;
   - missing otherwise, or not a whole number: corrupt;
   - over 1: newer.
4. `[game] level` missing, not a whole number, or outside 1 to 2: corrupt.
5. All passed: the level is live.

**Corrupt:**
- warn, in the log (`push_warning`) and on the title, under the menu: "Save couldn't be read." (4 words);
- play on as with no save;
- the file isn't touched while it's read. At the next save it's renamed `save.cfg.bad` first, so nothing's lost, then the new save's written.

**Newer:**
- warn: "Save from a newer version." (5 words);
- play on as with no save;
- **never written over,** whatever happens. Reaching Level 2 then saves nothing, and warns again.

**Writing,** at Level 1's card:
- the whole file to `save.cfg.tmp` beside it, then renamed over `save.cfg`;
- if either step fails (unwritable): warn, leave the old file as it was, remove the temp, and play on;
- the card still shows. Under it, "Couldn't save your progress." (4 words)

**The settings, under the same rules:**
- **The path:** `user://settings.cfg`, injectable as the save's is.
- **The format:**

  ```
  [meta]
  version=1
  [audio]
  music=10
  effects=10
  [display]
  fullscreen=false
  ```

- **Reading:** the version first, as for the save. A file with no version, but the three values valid, is version 0, as written since the title's Settings page. Then the whole file is checked before anything is applied (the buses' volumes, the window):
  - `music` and `effects` whole numbers from 0 to 10;
  - `fullscreen` true or false.

  Anything else is corrupt. Today they're clamped silently (`game_settings.gd` `load_settings()`), which goes.
- **Missing:** the defaults (full volume, windowed), with no warning.
- **Corrupt:** the defaults; a warning on the title, "Settings couldn't be read." (4 words); the file renamed `settings.cfg.bad` at the next save.
- **Newer:** the defaults, and never written over. Changes on the Settings page or the pause page still work for this run. Each one that can't be saved warns once a run: "Settings from a newer version." (5 words).
- **Writing,** each time a setting changes (the title's Settings page, the pause page): temp file, then rename. If either fails: a warning once a run, "Couldn't save your settings." (4 words), and the change stays for this run.

**Tests:**
- **The primary rule:** a headless run with no path set saves nothing and reads nothing, for both files. `save_headless.cfg` goes.
- **Five tests for each file,** each on a file a test makes in a scratch folder: round trip, missing, corrupt, newer-version and unwritable (a path in a folder that doesn't exist).
- **One more for each:** the version is read first. So a newer file with nonsense in it is still "newer", not "corrupt".
- **The backstop for older suites:** `run-test.sh` points `APPDATA` at `../scratch-home` for every run. Before relying on it, a run prints `OS.get_user_data_dir()` with and without the override, to verify it on Windows, and the result is recorded.
- **The real folder:** listed and hashed from the shell (with the real `APPDATA`) before and after the whole test list. It must be the same.
- **Tests that wrote it till now,** each moved to an injected path or the scratch:
  - `title_test.gd` and `test_pause_menu.gd` (the settings);
  - `test_city_ground.gd` and `title_test.gd` (the save, set aside and put back);
  - `test_teach.gd` (`user://teach_mutants`).

## 4. The export target and its renderer

**The target: Windows Desktop, Forward Plus.** My choice, on 20 Dec 2026: "Windows Desktop". Of Claude Code's two options it was the one recommended: the renderer the game was built on, so there's no switch and nothing is put at risk. The other was Web. The table says why not Web.

| | Windows Desktop (chosen) | Web (not chosen) |
|---|---|---|
| Renderer | Forward Plus, as now | Compatibility, which the Web target requires |
| A switch | None | Early, with every suite rerun and every look check redone, since a headless run draws nothing |
| At risk | Nothing | SSAO (`main.gd`), glow and the night's fog; the leaf burst and the smoke (`GPUParticles3D`); the town's many lights (Compatibility limits lights per mesh); the vision-cone and cooler shaders, mine. No decals, compute shaders, particle trails or particle SDF collision were found in the game |
| Size | Measured from the pack | The same, as one download in a browser |
| Run by | Double-clicking the .exe | A server over HTTP |

**macOS,** in the pitch, can't be run on this machine. A preset could be made, but not tried.

**The preset excludes:**
- `tests/*`, `teach/*`, `design/*`, `previews/*`, `pitch/*`, `captures/*`, `logs/*`, `asset_room/*`, `hint_experiment/*` and `tools/*`;
- **`assets/props/camping_pack/*`.** The game loads the pack by path, so on this machine it would ship otherwise, and its licence forbids that. The exported game looks as a fresh clone does, without the pack's props.

`.godot/export_credentials.cfg` is never committed.

**The state expected:**
- **source-ready,** unless I install the 4.7.2 templates (about 1.3 GB, my decision);
- with them, **export-ready:** a Windows build launched, played, and its SHA-256 recorded.

## 5. Predictions, in writing

- **A gap the A9 tests don't cover:** a laugh just past the map's edge (section 6, my choice).
  - No A9 test makes a noise off the grid.
  - The code puts its chance "off the map", but still sends a man.
  - Predicted: he walks toward it as far as the walkways go, and looks about with nothing to face.
  - What he should do there was never written down.
- **Where the tests' runs will save once persistence exists:**
  - nowhere, unless a test sets a path; those tests save in the run's scratch folder;
  - with the backstop, any older suite that still saves goes into `../scratch-home`, not the real folder;
  - the logs stay in `logs/`.
- **What an import of a fresh clone creates that isn't committed:**
  - `.godot/`, which is ignored;
  - at `cf1daf7`, three `.uid` files: `scripts/home_ending.gd.uid`, `tests/test_caught.gd.uid` and `tests/test_home.gd.uid`, which exist on disk but aren't committed;
  - at the baseline, none, once those and the new work's `.uid` and `.import` files are committed.
- **`--export-pack` without templates:** it writes the pack, because packing needs no templates.
- **`--export-release` without templates:** it stops with an error that no export template was found for 4.7.2, and writes no game. The error's text is unverified: it's kept as evidence.

## 6. My audit: a laugh just past the map's edge

**My choice,** on 20 Dec 2026: "(a) Past the grid's edge". Of Claude Code's three candidates, the others were a laugh from up the bear bag's limb, and a noise during the cake party.

**The gap,** from the code (Claude Code's reading, 20 Dec 2026; unverified in play):
- **The grid:** 50 × 50 cells of 0.75 m, centred on the camp's middle at (44, 4) (`camp_leads.gd` :159). So it runs from x 25.25 to 62.75 and z −14.75 to 22.75.
- **Inside it:** the lane's mouth (x 57.6).
- **Outside it:** the lane east past x 62.75, the trail west toward his tree past x 25.25, and the forest beyond its other two sides.
- **What happens to a laugh out there that a man hears:**
  - `heard()` makes a lead, and the map puts its share "off the map", since its disc is empty (`occupancy_map.gd` `hear()`).
  - Then `heard()` sends a man anyway, as for any new lead.
  - He walks to `STOP_SHORT` of it along the walkways, for up to `CHECK_WALK` (15 s). The walkways reach the lane, but not the forest or the trail.
  - He looks about for `LOOK_TIME`, facing the likeliest cell within `LEAD_NEAR`. There's none: what he faces then isn't known.
- **Nobody specified** what he should do for a noise the map can't hold. That's the Module 14 kind of gap.

**What the audit measures,** in `audit/` (Claude Code's draft, for me to edit). It reads only what the test contract allows: each camper's state, position and facing, `sent_log`, whether the map is awake, and its leads. It measures; it doesn't decide whether the result is right. It runs at 60 fps, and again at 30 and 144 to see whether the results agree.

1. **Three laughs past the edge,** one at a time, each a metre or two past it and within 8 m of a man at his routine:
   - in the lane, east;
   - on the trail, west;
   - in the forest, north.
2. **Against each, one just inside the edge** as a control.
3. **For each, it prints:**
   - who's sent;
   - how close he gets to the laugh, and where he stops;
   - whether he reached his stop or his walk ran out;
   - which way he faces as he looks about;
   - how long until he's back at his routine;
   - when the lead ends, and how;
   - whether the map goes back to sleep.

**What should happen there is mine to judge,** once I've read its output. It's a plausibility call no test can make. Whatever I decide, a fix is a dated revision first, then a run.

Possible answers to weigh then:
- as it is;
- no man sent for a noise off the map, the others looking from where they stand;
- the grid made larger.

## 7. Predicted failures, and how each will be checked

1. **A test writes the player's real save or settings,** as Module 15's did. *Check:* the real folder hashed before and after the whole list, plus the in-game check that a headless run with no path saves nothing.
2. **A newer save gets overwritten** because the level was read before the version. *Check:* a version-99 file with a nonsense level stays byte for byte after reaching Level 2, and is warned of as "newer".
3. **Live state changes before the whole file is checked,** say Continue lit by a file whose level is fine but whose version is garbage. *Check:* the corrupt test reads `can_continue` after loading each bad file.
4. **The export ships what it mustn't** (the camping pack, the tests, teach/, design/), or misses what it needs (the music loops, the font). *Check:* the pack's listing, read file by file.
5. **Focus is lost** after closing the pause page or coming back from Settings, so the keys stop working. *Check:* a keyboard-only test, start to quit, with no mouse event.

## 8. What the finished game holds

(Claude Code's list, from CLAUDE.md and the brief's revisions to 20 Dec 2026. The whole list's counts are measured at the baseline run, run 2.)

**The way in:**
- the title over his tree at night: Continue, New Game, Settings, Quit;
- Continue opens Level 2 once a save says Level 2;
- the pause page (Esc): Resume, the two volumes, full screen, the keys, Quit to title;
- every word in Patrick Hand.

**Level 1, the forest and the camp** (`main.tscn`, built by `main.gd`):
- the tutorial, from his hollow to "Sniff out the racket next door", the moth guiding him;
- the camp's eight tasks: marshmallows, music, pizza, cooler, mallet, tent, trip, scare;
- the occupancy map: one man to each noise, and one look each after a lost chase (section 1);
- the cake's party under the bear bag; the bag on her head as the finale's task; the cutscene; "RUN!";
- the chase's own music, the downhill gully, the rock squeeze, the men's climb, and the roll from the gully's bend;
- the road, the car's near miss, and the card ("To be continued", "Next: the city"). The save is written as it shows.

**Level 2, the city** (`city.gd`, built in place of Level 1):
- the highway and its traffic, its warnings and its sounds; the culvert; the fence's gap;
- the arrival, with his `sniff` and `rub_paws`, and the city's TO DO page; the moth to the streetlight;
- the town's six tasks: the dumpster, the pie, the donut, the dominoes, the dogs' time-out and the shopping cart;
- the town's people: the cook and the customer; the windows' photos, the posters and the light; the two dogs;
- the finale:
  - the catcher's arrival;
  - his fight, four rounds of the slam, the low swing and the lunge;
  - lost, the carrier and the round again; won, task 8;
  - he drives off, the gate's left open, and he's netted round the corner.

**The ending** (`home_ending.gd`, a scene of its own):
- the van at his tree, the carrier opened;
- the beanie given back, the camper's wave, the van away;
- "The End?", then the title. The save stays at Level 2.

**Built and taken out along the way,** with what's left of each:
- task 4, the raccoon-proof bin, and lot 1's owner: the bin stands as a prop;
- task 5, the birdbath: it stands as a prop;
- the big dog and the wrong tree: the big dog's rig stays, unused;
- the officer on the male human: `human_officer.glb` stays, unused, with its own test;
- the marshmallow trail: the carrier stays, at the gate;
- Level 3, the block: never built.

**Revisions built and not yet kept by me then,** still live in the game (from `CHANGE-BRIEF.md`'s "Not yet kept" marks):
1. 15 Dec: step 2 of the finale (the bag on her head).
2. 16 Dec:
   - the gully's banks and the rock squeeze;
   - F1's restart while paused;
   - the roll (step 2);
   - caught, he keeps the beanie;
   - the roll from the gully's bend;
   - the roll's ball clip.
3. 17 Dec: the town in grey; the domino bins.
4. 19 Dec:
   - the donut on a crate;
   - the pie turned to and grabbed;
   - the town's people picking up what he drops.
5. 20 Dec:
   - home at his tree (step 4);
   - the fight made losable;
   - the plan "read his swings" (its four pieces were each kept);
   - panel 15, "The End?".

Four others marked "Not yet kept" were replaced by later revisions that were kept: the startle leap, the birdbath, the van's first level end, and the marshmallow trap.

**Kept, 20 Dec 2026:** "Keep it all", the game as it stands with every revision above. It's recorded at the end of `CHANGE-BRIEF.md` ("Kept 20 Dec 2026: the game as it stands"), so the baseline holds it.

## 9. Every earlier assignment's piece, in one build

(Claude Code's inventory, from the tags. "Seen in play" is mine, in my full session from launch to end.)

| Assignment (tag) | What it put in the game | Where it is now | Its tests |
|---|---|---|---|
| A2, art, sound and music (`a2`, 7 Oct) | the storyboard, the character sheet, the generated reference art; the music and sounds (Suno, ElevenLabs; SOURCES.md has each prompt) | the forest's piano loop, the title's lullaby, his chitter, his running and climbing sounds; the storyboard's 15 panels, the last two now the ending | `--sound-test` |
| A3, Blender assets (`a3`, 15 Oct) | the s'more, the pizza slice and the cooler, built in Blender | the marshmallows, the pizza and the cooler tasks | `a3_asset_check.gd`, `test_pizza_task.gd`, `test_cooler_table.gd` |
| A4, the GDD (no tag) | `GDD.md` 1.0, 19 Oct | the GDD, to be rewritten with status labels (run 7) | none |
| A5, shaders and materials (`a5`, 1 Nov) | the vision cones' shader; the cooler's paint and materials | every cone in both levels, the dogs' and the catcher's torch among them; the cooler | `--cone-shader-test`, `--cones-test`, `test_materials.gd`, `normal_map_calibration.gd` |
| A6, particle effects (`a6`, 8 Nov) | the leaf bursts and the campfire smoke | Level 1: the leaves from the trees, the fire's smoke | `test_leaf_burst_config.gd`, `test_campfire_smoke_config.gd`, `--leaf-burst-test`, `--smoke-test`, `--smoke-load-test`, `cost_effects.gd` (one check failing since the A7 baseline: the fire out) |
| A7, animation (`a7`, 22 Nov) | the raccoon's rig and its jump; the moth's flutter, a sprite clip | his rig (21 clips now) in all three scenes; the moth in both levels | `test_raccoon_rig.gd`, `jump_pins.gd`, `test_jump_states.gd`, `test_jump_edges.gd`, `test_moth_flutter.gd`, `test_moths_state.gd`, `test_moth_guide.gd`, `test_city_moth.gd` |
| A8, the pitch (`a8`, 24 Nov) | the pitch film and `pitch/PROJECT-BRIEF.md` | the pitch ledger (section 10) | none |
| A9, the occupancy map (`a9`, 12 Dec) | the map, one man to each noise, the F3 view; `teach/` | Level 1's camp (section 1); `teach/` unchanged | `test_occupancy_map.gd`, `test_camp_leads.gd`, `test_teach.gd` |

**What must not change,** as the assignment has it: these pieces and their tests. The runs below change none of them, unless a dated revision says why first. One known exception, before any run: `cost_effects.gd`'s smoke check has failed since the A7 baseline (22 Nov). It stays failing and is reported as it is, not weakened.

## 10. The pitch ledger

The "will exist" list from `git show a8:pitch/PROJECT-BRIEF.md`, item by item, with Claude Code's prediction for each. Each "changed" needs its FRICTIONAL.md entry, which is mine to write. Each "dropped" needs its reason, in my words.

| # | Will exist (A8, 23 Nov) | Predicted | What happened, and the evidence |
|---|---|---|---|
| 1 | Where the chase leads: the run past the highway into the city | changed | The run became a downhill gully, a roll to the road and a car's near miss (revisions of 14 and 16 Dec). The highway is crossed in Level 2. `test_chase_lane.gd`, `test_cake_finale.gd` |
| 2 | Level 2: Cross the road | delivered | Task 0, "Cross the road like a chicken", by the gaps or the culvert. `test_highway.gd`, `test_culvert.gd`, `test_arrival.gd` |
| 3 | Level 2: the diner's dumpster | delivered | Task 1. `test_dumpster.gd` |
| 4 | Level 2: the raccoon-proof bin | dropped | Built 19 Dec, taken out 20 Dec at my word: "no remove this task". The bin stands as a prop. `test_lot_bin.gd`. Reason: mine to write |
| 5 | Level 2: Steal a slice | changed | A pie, "Pinch the pie while they scroll", since the camp already has the pizza (the city's design canvas, in the Level 2 revision of 16 Dec). `test_pie.gd` |
| 6 | Level 2: Shake off the dogs | changed | "Give the dogs a time-out": each dog shut in a yard (19 Dec, "trap the dog in one lot each"). `test_dog_trap.gd`, `test_dogs.gd` |
| 7 | Level 2: the three dogs | changed | Two dogs: "remove the big dog and we work with 2 dogs" (19 Dec). `test_dogs.gd`, `test_dog_rigs.gd`, `test_dog_clips.gd` |
| 8 | Level 2: the neighbours' photos | delivered | The lit windows snap him; every three photos put up a poster. `test_windows.gd`, `test_fame.gd` |
| 9 | Level 3: the barbecue heist | dropped | Level 3 was never built: the game ends in Level 2's finale. Reason: mine to write |
| 10 | Level 3: the animal-control officer | changed | The camper himself, as the catcher, in Level 2's finale (19 Dec, "the same fat guy with a unifrom"), with a four-round fight (20 Dec). `test_van.gd`, `test_fight.gd`, `test_hunt.gd`, `test_caught.gd` |
| 11 | Level 3: the marshmallow trap | changed | Built 20 Dec and turned down for a surprise: netted round the corner at the open gate and put in the carrier ("i want a element of supirse"). `test_trap.gd` |
| 12 | The ride home | changed | Not shown: the ending fades in on the van parked at his tree (20 Dec, "Fade in, the van parked"). `test_home.gd` |
| 13 | The epilogue | delivered | At his tree, the beanie given back, the wave (20 Dec). `test_home.gd` |
| 14 | An end screen | delivered | "The End?", then the title. `test_home.gd` |
| 15 | The exports' presets | predicted delivered | A committed `export_presets.cfg` for Windows Desktop (run 6) |
| 16 | The export templates | mine | About 1.3 GB to download, my call. Without them the state claimed is source-ready |
| 17 | A Windows build | predicted: delivered with the templates, else dropped | The release export's output, and my notes from playing it (run 6) |
| 18 | A macOS build | predicted dropped | The target is Windows Desktop alone (my choice, 20 Dec), and there's no Mac here to run one. Reason: mine to confirm |
| 19 | A play-through test | predicted changed | No single test plays from New Game to the end. Each part's test starts at its F1 point, and the whole list runs on a clean clone (run 8). **Mine:** that, or a play-through test built in its own run |
| 20 | A whole-game test report a stranger can rerun | predicted delivered | TEST-REPORT.md from the clean clone, with every command (run 8) |

**Counts, as predicted:** 7 delivered, 8 changed, 3 dropped, and 2 depending on me (the templates, and with them the Windows build). They're settled as the runs finish.

**Not on the list, against the pitch:** the pitch kept save states "deliberately out" (23 Nov). The game now saves the level reached (16 Dec), and A10 asks for persistence. That's a change against the pitch's own "out" list, worth a line in the ledger's film.

## 11. The baseline, and my bug fixes after it

(Claude Code's proposal, kept by me with the rest.)

- **The baseline commit:** the game as it stands, once I'd kept it (section 8). Committed at my word ("Done, commit it") as `e1f8713`, 20 Dec 2026. It has the work that's on disk and not committed, the three `.uid` files, and the new ones. It leaves out:
  - other sessions' scratch, `tests/_scratch_trees.gd`;
  - `design/a10/`, which goes in with the brief.
- **Then the brief's commit:** this brief in `CHANGE-BRIEF.md`, and CLAUDE.md pointed at it. It's committed before run 2, as the assignment has it.
- **My bug fixes after it:**
  - each is its own commit, with the tests it touches run, as now;
  - none changes what an earlier test expects, unless a dated revision says why first.
- **Which files the runs touch.** Persistence (run 4) and the front door (run 5) change `game_save.gd`, `game_settings.gd`, `title_menu.gd`, `title_screen.gd`, `pause_menu.gd` and some of `main.gd`. **Mine:**
  - keep my bug fixes off those files while those runs go;
  - or say which files my fixes touch, and the runs go round them.
- **The films** show the last game-source commit before I record them. A later commit adds only the films' documents, and must not change the game source (the assignment's rule).

---

(Drafted by Claude Code on 20 Dec 2026 from the code at `cf1daf7` and the working tree, the assignment's text and my answers that day. My choices are quoted where they're made; everything else is Claude Code's. Kept by me the same day: "Keep it".)

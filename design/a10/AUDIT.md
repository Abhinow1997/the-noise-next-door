# Assignment 10: gap audit (draft)

`the-noise-next-door`, working tree on `main` at `cf1daf7` plus uncommitted work, read on 20 Dec 2026 by Claude Code. No other file in the repo was changed for it. Drafted in the sessions' shared notes folder, and moved here at your word: "Yes, move it". Not committed.

**How to read the "Yours" column:** the spec, the rubric or your own rules make these yours alone: playing, filming, choosing, Canvas, and Frictional entries in your own words. Claude Code can draft a beat sheet, an evidence list or wording for you to edit. It can't do the thing itself.

## The state you're starting from

- **Git:** `cf1daf7` = `origin/main`. Tags a2, a3, a5 to a9; no a10. 85 uncommitted paths:
  - pieces 2 to 4 of the catcher's fight;
  - the home ending;
  - the beanie-given-back revision. Kept "Keep both, build it", but it has no "what it builds" note, and `design/character/raccoon_v2/anim_give.py` is untracked, so it looks half-built.
- **Another session is working in this folder now:** city-dogs.
- **Not to commit:** `tests/_scratch_trees.gd` and its `.uid` and log are a session's scratch.
- **Generated files missing from git:**
  - **At `cf1daf7`:** `scripts/home_ending.gd`, `tests/test_caught.gd` and `tests/test_home.gd` are tracked, but their `.uid` files aren't. So a fresh-clone import will make three untracked files. They're on disk now.
  - **New with the uncommitted work:** the `.uid` of `tests/test_fight.gd`, and the `.import` files of the two net sounds.
- **Large files:** nothing tracked is over 25 MB. The biggest is `assets/audio/music/city-loop.wav`, 20.7 MB. `*.mp3`, `*.mp4` and the camping pack are git-ignored. The a9 source ZIP was 230 MB.
- **Godot:** `..\Godot\Godot_v4.7.2-stable_win64_console.exe`, Forward Plus (`project.godot:15`).
- **Export templates:** `%APPDATA%\Godot\export_templates\` is empty: no templates. 280 GB free on C:.
- **Missing files:** `export_presets.cfg`, `HANDOFF.md`, `PERFORMANCE.md`, a root `LICENSE` (`teach/LICENSE` is MIT, for teach/ only), and an `audit/` folder.
- **Out of date:**
  - **Records:** root `FRICTIONAL.md` and `TUNING.md` are still the pitch film's (to 30 Nov). A9 never had a Frictional log. `TEST-REPORT.md` is A9's.
  - **README:** it has no A9 or Level 2 section, and still says "Continue stays faint until there are save states" (`README.md:29`) and "There's no ending yet" (`:41`).
- **The film skills:** `godot-gdd` and `godot-waikthrough` (that spelling; `godot-walkthrough` is its alias) are in `..\brutalist.art\skills\make\`, at `3a6d397`, 7 Nov 2026.
  - Both have the `walker` modifier, and both write into `<game>/youtube/claude-liam-<game>-…/`.
  - They aren't installed as Claude Code skills.
  - Whether 7 Nov is the course's current version is for you to check.
- **The GDD prompt:** found on 20 Dec 2026, so no URL is needed from you: https://github.com/nikbearbrown/walker/blob/main/prompts/zelda-gdd.md (MIT).
  - Pinned at commit `a596b23` (21 Nov 2026, the file's last change), 60 lines, SHA-256 `d597d686…`.
  - Its first line says it was superseded on 18 Sep 2026 by the repo's installable `gdd/` skill, and is kept as the earlier prose version. The assignment names this file, so this file is the one used; the `gdd/` skill is a note in SOURCES.md.
  - Its own labels (proposed, approved, implemented, verified) are mapped to the assignment's four: proposed / implemented / tested / human decision pending.

## Requirement by requirement

### The game-AI element (20 pts)

| Line | What exists | What's missing | Yours |
|---|---|---|---|
| Technique in real play (6) | The occupancy map runs in Level 1's camp in play: `campsite.gd:565` builds `camp_leads.gd`. It sends one man to each noise and gives one look each after a lost chase. It's off in the tutorial (`camp_leads.gd:226`). F3 shows it (`main.gd:323`). Level 2 and the ending have none, by Level 2's decision 8 | The A10 brief has to name its scenes (Level 1's camp in `main.tscn`, not the city or the ending) and say what changes with other systems live: the party music's `PARTY_MASK`, the cake party (men at the cake are busy), the bag finale's cutscene, climbing, the bush and the box (`PEEK`, `claim()`), and the downhill chase, which never loses him, so it never gives a lost-chase look | Whether keeping Level 2 out stays your decision |
| Test contract, right time mode (6) | `test_occupancy_map.gd`: 20 checks, the map alone. `test_camp_leads.gd`: 106 checks, or 105 without the pack, at 30, 60 and 144 fps, with `DECISIONS` (`sent_log`) the same at every rate | A written contract: what the game-level tests read and what they never read. Today they read the campers' state, positions, `sent_log` and the map's arrays. Its timing checks fail now and then under load: run it alone | Agreeing the contract |
| Your own audit (5) | None. No `audit/` folder | One audit script, Module 14 style, for a case no test covers in the finished game. **Chosen, 20 Dec 2026: "(a) Past the grid's edge":** a laugh just past the grid's edge (x 25.25 to 62.75, z −14.75 to 22.75; the lane's mouth at x 57.6 is inside it). `heard()` sends a man though the map has nowhere to put the chance. Its measures are drafted in `BRIEF-DRAFT.md`, section 6. The other candidates were a laugh from up the bear bag's limb, and a noise during the cake party | Picking the gap is problem formulation: yours (done) |
| Human play against it (3) | Your A9 playtest of the lure, 12 Dec 2026 (memory: "A9 eyes checks") | A10 needs a fresh session in the finished game: the edge of sight, cover, reappearing while they search | All of it |

### Persistence (18 pts)

| Line | What exists | What's missing | Yours |
|---|---|---|---|
| Save rules first and enforced (8) | `game_save.gd`: `user://save.cfg`, a ConfigFile holding `[game] level` (1 or 2), written at Level 1's card (`camp_finale.gd:993`). `game_settings.gd`: `user://settings.cfg` for the volumes and full screen | All five rules. **No version field.** `level()` reads the level with a default and clamps it (`game_save.gd:26-30`). **No whole-file validation.** A corrupt file reads as Level 1 silently, and the next write overwrites it. **No warning.** **No temp-then-rename:** `cfg.save(path())` writes in place (`:39`). **No newer-version guard.** The rules have to be in the brief before any code | Signing off the rules: what "corrupt" means, and what the player sees |
| Five tests (6) | None. `test_city_ground.gd` checks the save at the card and "reaching Level 1 again leaves Level 2" | Round trip, missing, corrupt, newer-version and unwritable. Settings too, if they're in scope | — |
| Tests isolated, verified on Windows (4) | Headless runs use a second file name, `save_headless.cfg`, **in the player's real folder**, `%APPDATA%\Godot\app_userdata\The Noise Next Door\`. It's there now, dated 17 Dec. `title_test.gd` and `test_city_ground.gd` move the save aside and back. `test_pause_menu.gd:39-41` and `title_test.gd` write the **player's real `settings.cfg`** and restore it: Module 15's failure mode. `test_teach.gd:19` writes `user://teach_mutants` | An injectable path, with a test-mode session saving nothing unless a test sets one; a test that the real folder is unchanged; the `APPDATA` override, verified on Windows and recorded. It's untested here. Note that templates also live under `%APPDATA%\Godot`, so don't override it for export runs | — |

### The front door (8 pts)

| Line | What exists | What's missing | Yours |
|---|---|---|---|
| Keyboard alone, focus on start (5) | **Title:** Continue, New Game, Settings and Quit (`title_menu.gd:25`), driven by Up/Down/Enter in `_unhandled_input` (`:264`). Quit calls `get_tree().quit()` (`title_screen.gd:150`). **Pause:** Esc opens the page, with Resume … Quit to title (`pause_menu.gd:346`). `test_pause_menu.gd` has 26 checks; `title_test.gd` passes in realtime | **No focus is grabbed:** no `grab_focus` anywhere in the menus. Both menus are a single `Control` drawing its lines | The keyboard-only run, start to quit |
| Accessible names (3) | None. Every line is `draw_string` (`title_menu.gd:144,156`; `pause_menu.gd:248-258`) | An accessible name on each control. `Control.accessibility_name` is in Godot since 4.5; to confirm on 4.7.2 with ClassDB before relying on it. Either per-line child controls, or the menu's name updated as the mark moves | Trying a screen reader is optional |

### Reproduction (14 pts)

| Line | What exists | What's missing | Yours |
|---|---|---|---|
| Clean clone imports, generated files committed (5) | The a9 clone check is in `..\a9-submission\canvas-note.txt` | The `.uid` files above. A clone of the new baseline to see what else import creates, including under `teach/` when its checks run | — |
| Every documented check passes in the clone, teach/ included (6) | About 100 runs, listed in `CLAUDE.md`. `test_teach.gd` runs both teach/ projects through `OS.execute` (14 checks) | **`run-test.sh` has no `GODOT_PROJECT`:** it always runs `--path .` and `res://tests/` (`scripts/run-test.sh:31-35`), and it never did. The spec's `GODOT_PROJECT=teach/solution` / `teach/starter` runs need it added. **Known failures:** `cost_effects.gd` fails 1 of 4 (the fire out, since the A7 baseline). Fix it, or document it with its reason. Waves and title pass only in realtime | — |
| README runs the game in its steps (3) | Run steps and the `.bat` launchers | A rewrite for the finished game: every test with its time mode, the controls (`README.md:54` is close), the state claimed, the pitch ledger, the licence, both film links | — |

### Export (20 pts)

| Line | What exists | What's missing | Yours |
|---|---|---|---|
| Target and renderer in the brief, features rechecked (6) | Forward Plus. The pitch said Windows and macOS (a8 `pitch/PROJECT-BRIEF.md`, "What's in, what's out") | The decision. **Windows Desktop** keeps Forward Plus: nothing to switch, nothing at risk. **Web** forces Compatibility. I found no decals, compute shaders, particle trails or SDF collision. At risk would be SSAO (on in `main.gd`), glow, fog and the night's look, both `GPUParticles3D` effects, the town's many lights (Compatibility caps lights per mesh), the vision-cone and cooler shaders (yours, hand-written), and a ~230 MB download. Every look check would need redoing. **macOS** can't be run here | Choosing the target |
| Committed preset, tests excluded, no credentials (4) | None | One preset. Exclude `tests/*`, `teach/*`, `design/*`, `previews/*`, `pitch/*`, `captures/*`, `logs/*`, `asset_room/*`, `hint_experiment/*`, `tools/*` and **`assets/props/camping_pack/*`**. The game loads the pack by path string (`camp_dressing.gd:23`, `camp_puzzles.gd:150`, `camp_trip.gd:42`), so an export from this machine would ship it unless it's excluded. Never commit `.godot/export_credentials.cfg` | — |
| Inspected pack listing (4) | None | `--export-pack` into `build/pack/` (it needs no templates), its listing read: what shouldn't ship, what must | — |
| Honest export result (6) | None | `--export-release` without templates: keep its error ("source-ready"). With templates (about 1.3 GB, a download you'd decide on): export, launch, play, SHA-256 ("export-ready"). The exported build runs **without** the camping pack, so it looks like a fresh clone, not your desk | The templates download; playing the exported build |

### The finished game (32 pts)

| Line | What exists | What's missing | Yours |
|---|---|---|---|
| Layers together, each seen or its removal explained (14) | A2 slice, A3 props, A5 cones and cooler shader, A6 leaf burst and smoke, A7 jump and moth, A9 map, all in one `main.tscn` | An inventory: where each layer shows in one session, and what's gone (the balloons, 27 Nov; the sprite poses are fallback only; Effect B's own known limits) | The full session |
| Pitch ledger (6) | A8 "Will exist" (`git show a8:pitch/PROJECT-BRIEF.md`, lines 122-131) | Each item marked. My first reading, for you to correct: **delivered:** the run to the city; Cross the road; the dumpster; the neighbours' photos; the ride home and epilogue (once step 5 is built); a whole-game test report. **Changed:** Steal a slice became the pie; Shake off the dogs became trapping two dogs; the officer is the camper as catcher, in Level 2; the marshmallow trap became the open gate; save states went from "deliberately out" to built. **Dropped:** the raccoon-proof bin (a prop since 20 Dec); Level 3's barbecue heist; probably the macOS build. **Depends on export:** the Windows build. **Open:** "a play-through test from New Game to the end" | Every verdict, and each Frictional entry for a change |
| GDD with status labels (6) | GDD v1.1, 12 Dec. Its labels are Made / In progress / Planned (`GDD.md:58`…), and most rows date from Oct to Nov: it says the city, the officer and save states are planned | A rewrite with proposed / implemented / tested / human decision pending, from `zelda-gdd.md` | Each "human decision pending" (the prompt's found: `nikbearbrown/walker` at `a596b23`) |
| Professionalism (6) | Consistent names, SOURCES.md | A root `LICENSE` for your contributions; the third-party CC BY 3.0 credits stay as they are | Choosing the licence |

### Verification (12 pts)

| Line | What exists | What's missing | Yours |
|---|---|---|---|
| Your full playtest (5) | — | A full session on the finished build, launch to "The End?" | All of it |
| An evidence-based revision (4) | Many, each with your quote and a commit: the rope "feels really cluncky" (15 Dec), the cook running at the girl (18 Dec), the net (20 Dec) | Picking one and writing it up with before and after | Picking it |
| Honest limitations (3) | Each brief revision's "not yet kept" and "for my eyes" | A gathered list in README, TEST-REPORT and SUBMISSION | — |

### The films (26 pts), Frictional (25), GitHub and Canvas (25)

| Line | What exists | What's missing | Yours |
|---|---|---|---|
| Film 1, walkthrough (10) | The skill, above | The beat sheet and evidence list: launch, core loop, the layers in context, the map in play (F3), failure and recovery (caught; the round again), completion, Continue after a restart. Scripted captures labelled | Recording or approving the capture; watching the export |
| Film 2, GDD (8) and five capacities (5) | The skill, above | The beat sheet: the GDD's labels, the ledger, the map, the save rules, the export evidence, a Verdict with one cited moment per capacity | Choosing the five moments |
| Films readable, required workflows, submitted revision (3) | — | Both render from one game-source commit. `youtube/` output: MP4s are ignored, but check its other large files before any commit | Watching both |
| Frictional (25) | No A9 or A10 entries; no capacity tags anywhere in history | Entries for A10, plus retrospective entries labelled as such. The brief's dated revisions quote you with commits, so they're traceable raw material | Your words, your learning. AI may organise, not invent |
| GitHub matches Canvas (25) | The a9 pattern: annotated tag, `git archive` ZIP, SHA-256s, a canvas note in `..\a9-submission\` | Tag a10, the push, `..\a10-submission\`, SUBMISSION.md, a clone check of a10 | Uploading the films and testing reviewer access; Canvas |

## Things I couldn't verify from here

- That `APPDATA=<scratch>` moves `user://` for a headless 4.7.2 run on this machine.
- That `Control.accessibility_name` exists on 4.7.2.
- What a fresh-clone import of the next baseline creates, and whether running the teach/ checks leaves files under `teach/`.
- What `--export-pack` puts in the pack.
- The beanie-given-back build's state.

## Proposed order of runs

Each run ends by writing `HANDOFF.md`: the files changed, the exact test commands with their real results, what the next run may rely on, and what's unverified. Each starts by reading it and rerunning every test it lists. Between runs, the gate is yours:
- read the session's result and the diff;
- import once;
- rerun the listed tests;
- then commit, if you say so.

**How to run them.** The course's `claude -p` form, scoped, worked in earlier assignments: prompts and transcripts in `design/a6/` and `design/a7/`. Here they'd go in `design/a10/`. On this machine the allowed commands would be `Bash(bash scripts/run-test.sh:*)` and the console Godot with `--path .`.

### 0. Before any run: your decisions

1. **Feature freeze, and the game-source baseline:**
   - which uncommitted work is finished and kept;
   - whether city-dogs's beanie-given-back and step 5 (panel 15) land first.

   Then one commit with the `.uid` files, without the scratch test.
2. **The export target:** my recommendation is Windows Desktop, Forward Plus, with no renderer switch. The other choice is Web.
3. **What persists:** the save, the settings, or both.
4. **Which gap** your audit probes.
5. **The public Walker URL,** for `zelda-gdd.md`: found on 20 Dec 2026, `nikbearbrown/walker`, pinned at `a596b23`. Nothing needed from you.
6. **Where earlier briefs stay readable:** `git show a9:CHANGE-BRIEF.md` for A9 as handed in, and `git show <baseline>:CHANGE-BRIEF.md` for A9 with every revision to 20 Dec. An annotated tag on the baseline is optional, and yours to make.

### The runs

**1. The A10 brief.** Docs only, drafted with you:
- `CHANGE-BRIEF.md` replaced: the element and its scenes, the test contract, the save rules, the target and renderer, the pitch ledger, the predictions, three failure cases;
- `CLAUDE.md`'s lines that point into the old brief, re-pointed with your OK;
- the first `HANDOFF.md`.

You keep it, and it's committed before run 2.

**2. Baseline and the wrapper.**
- `run-test.sh` takes `GODOT_PROJECT`, so the teach/ checks run through it.
- The `APPDATA` scratch override, verified.
- The whole list run once, one test at a time, into HANDOFF.md.
- No game change.

**3. The map in the finished game.** Tests to the contract for the camp with other systems live, then your audit script in `audit/`. Its output goes in the HANDOFF. This is two runs if it grows.

**4. Persistence.** `game_save.gd`, and `game_settings.gd` if in scope, to the brief's rules:
- the version read first;
- the whole file validated;
- a newer file never overwritten;
- a warning, and still playable;
- temp then rename;
- an injectable path.

Five tests; the existing tests moved off the real folder; a check that it's unchanged.

**5. The front door.** Focus grabbed on the title and the pause page, accessible names, and a keyboard-only start, pause and quit test.

**6. Export.**
- `export_presets.cfg` with the exclusions;
- `--export-pack` and its listing read;
- `--export-release` without templates, its error kept;
- with templates, if you choose: the build, launched, its SHA-256.

**7. Records.**
- `PERFORMANCE.md`: `cost_effects.gd` and the map's cost against their a6 and a9 numbers;
- the README;
- the GDD from `zelda-gdd.md`;
- SOURCES.md's labour-separation disclosure;
- `LICENSE`;
- TEST-REPORT and FRICTIONAL skeletons for your words. Entries only after you confirm.

**8. The clean clone** of the release candidate: import, `git status --short`, the whole list, teach/ both ways, `--quit-after 120`.

**After the runs:** the films, from one game-source commit (yours, with the two skills); the final docs commit; tag a10, the push, a clone of a10 checked; the ZIP; SUBMISSION.md; the Canvas note. Each of those only on your word.

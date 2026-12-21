# SUBMISSION: The Noise Next Door, the finished game

> The full SHA of the submitted commit, and the source ZIP's checksum, are in the note sent to Canvas with `submission.zip`. A commit can't contain its own SHA, and the ZIP is made from the commit tagged `a10`. Assignment 9's version of this file is at `a9` (`bbe2d3b`).

**Assignment:** Assignment 10 - Final Project: From Brief to Export (CSYE 7270, Fall 2026)

**Student:** Abhinav Gangurde (GitHub: Abhinow1997)

**Project name:** The Noise Next Door

**GitHub repository URL:** https://github.com/Abhinow1997/the-noise-next-door (branch `main`)

**Tag a10 commit SHA:** `a10`. Its full SHA is in the Canvas note.

**Game-source revision shown in both films:** `d54d16a` (20 Dec 2026). The commits after it add only the export preset, the audit, the GDD, the records and the films' documents. None changes the game's scripts, scenes or assets. `git diff --stat d54d16a a10 -- scripts/ scenes/ assets/ props/ effects/ shaders/ animations/ main.tscn project.godot` shows nothing.

**Godot version, renderer, and operating system:** Godot 4.7.2 stable (official build `ed1daf0bf`), Forward+, on Windows 11 Home (build 26300). The tests run in Git Bash through `scripts/run-test.sh`.

**Renderer changed for export:** no. Forward+ throughout.

**Game-AI or systems element:** Assignment 9's occupancy map, unchanged in technique: the campers' shared belief of where the raccoon might be, which sends one man to each noise someone hears while the others look from where they stand, and gives each chaser one look after a lost chase.

**Persisted data and save rules:** the level reached (`user://save.cfg`) and the settings (`user://settings.cfg`), each a versioned ConfigFile read version-first into a local copy, a newer file never written over, a corrupt one renamed `.bad` at the next save, each write to a temp file then renamed, and nothing read or written by a headless run unless a test sets the path (CHANGE-BRIEF.md section 3; `tests/test_save_rules.gd`, 26 checks).

**State claimed:** export-ready. A committed `export_presets.cfg`, the pack's listing read file by file (392 files, none from the tests, `teach/`, `design/` or the camping pack), a release export that exits 0, and the exported game started headless for 600 frames with no error (`design/a10/export/`). I played the exported build in its window, double-clicked: its sound, font and keys work (TEST-REPORT.md).

**Export target; templates installed:** Windows Desktop (x86_64); yes, the official 4.7.2 templates, their SHA-512 matched against the release's `SHA512-SUMS.txt`.

**Export package filename and SHA-256:**
- `the-noise-next-door.exe`, 109,268,480 bytes: `d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562`
- `the-noise-next-door.pck`, 36,120,372 bytes: `638253fa8d962bc7b1ba6390d50458f4b9fd27824bf66b035d15581f2593c066`
- In the course media storage, the `.exe` and `.pck` together, with the export's logs and pack listing (both files are needed to run it): https://northeastern-my.sharepoint.com/:f:/g/personal/gangurde_a_northeastern_edu/IgBP0tP32Q9IQ4WW2ZIL7oBxAUuQK3vCbJYE7IFOzbrw9l4?e=Ou61ny

**Pitch ledger:** 9 delivered, 8 changed, 3 dropped, of the 20 items (CHANGE-BRIEF.md section 10). With the templates installed, items 16 and 17 are delivered. Item 19, a single play-through test, is counted as changed: each part's test starts at its own point instead.

**License for my contributions:** MIT (`LICENSE`). Others' assets keep their own licences (SOURCES.md). The camping pack is not in the repository or the ZIP.

**Walkthrough film URL, filename, SHA-256:** https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQCliKU7T9LeSoNOiFW2T7BiAcwINUfriQ1qD6SoOLtlEKw?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=gUpeH5
-  `claude-liam-the-noise-next-door-walkthrough.mp4` (3840×2160, 4 min 5.5 s): `66893f6ec7f4620ba4a82e9922bb5f46e8ed3f7b00d81ca0bfe3ab4617580a94`. Made with the course's `godot-waikthrough` skill and the `walker` modifier; the car hit is my own recording, labelled as human input.

**GDD film URL, filename, SHA-256:** https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQBBGwhADGTKQp5qNV2z06mPARHXsYcbZ7ricz-YSJ9d4_s?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=a9yHhk
- `As-Built_Code_Audit.mp4` (1280×720, 8 min 7 s, 34,890,603 bytes): `a404b9fe7cf2b1bd1f139a698315b1627f3315dca32cf280d099a0292103468f`
- A NotebookLM Video Overview I made from the brief and sources in `design/a10/films/FILM2-NOTEBOOKLM.md`, not with the course's `godot-gdd` skill. It walks GDD.md 2.0, the pitch ledger, the map, the save rules, the export's evidence and the failing tests, and its Verdict names the five capacities (`design/a10/films/CAPACITIES.md`).

**An AI explainer of the whole game** (extra, not required): https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQAndpdpEpXbR4CZgOY2iF5oAS8D7yYygLvAJGWcc1kpfCQ?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=96JHOa
- `The_Noise_Next_Door_Final.mp4` (1280×720, 8 min 5 s, 40,496,015 bytes): `cf3616ba5361084e16b281c088450a20ec1f2abe0aa17470afc926244f0c1712`. A NotebookLM Video Overview, from `design/a10/films/GAME-NOTEBOOKLM.md`.

**Summary of my work:**
- **Mine:** the game, its design and every choice in the brief, quoted where made: Windows Desktop, the save and the settings, the audit's gap past the map's edge, the game kept whole ("Keep it all"), the brief kept ("Keep it").
- **Claude Code's, at my word:** the brief's draft and the gap audit (`design/a10/`); the test wrapper's scratch user folder and `GODOT_PROJECT`; the save rules' code and tests; keyboard focus and accessible names on the title and pause page; the export preset and its evidence; the audit script; GDD 2.0's status labels; and the drafts of the records. SOURCES.md says who did what.
- **The films:** Film 1 by Claude Code with the course's walkthrough skill, from the game at `d54d16a`, with my own recording of the car hit; Film 2 and the explainer made by me in NotebookLM, from sources and prompts Claude Code drafted.

**Known limitations:**
- **Tests failing, reported as they are** (TEST-REPORT.md): `test_pause_menu.gd` 9 of 26, `test_home.gd` 8 of 18, `test_chair_drag.gd` 1 of 33, `test_cake_finale.gd` at 30 fps 1 of 33, and `cost_effects.gd`'s smoke check (since 22 Nov).
- **The clean clone ran a subset,** for the deadline: the import, a launch, the save rules, the front door, the map, and `teach/` both ways. The whole list ran on the baseline's own checkout, with no camping pack.
- **The audit measured no laugh past the edge:** no man at his routine is within earshot of anywhere past it.
- **My playtest:** "the transition and the story element still feel really clunky" (TEST-REPORT.md). Not revised before the deadline.
- **Film 2 isn't made with the required `godot-gdd` workflow:** I made it in NotebookLM for the deadline. NotebookLM's summary may simplify or misstate details; the repo is the record.
- **No single test plays from New Game to the end.**
- **Only Windows was built.** No Mac to try a macOS build.

---

**Source ZIP:** `submission.zip`
- Made with `git archive --format=zip --prefix=the-noise-next-door/ -o submission.zip a10`.
- No caches, credentials, films or export packages: `.godot/`, `*.mp3`, `*.mp4` and the camping pack are ignored by git.
- Its size, number of files and SHA-256 are in the Canvas note.

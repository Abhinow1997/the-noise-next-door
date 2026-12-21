# Film 2 (the GDD against the build): sources and brief for NotebookLM

## Sources to upload (all in the repo, as committed at aadc5f9 unless noted)
1. `GDD.md`: version 2.0, every feature labelled tested, implemented, proposed or human decision pending. SHA-256
   cadd30d74f330e9351e2ada41d503c8d67a0961ae494f1eba9a6f3653d5f271a.
2. `GDD-CHANGELOG.md`: what changed from 1.1 to 2.0.
3. `CHANGE-BRIEF.md`:
   - §1: the occupancy map;
   - §3: the save rules;
   - §4: the export target;
   - §10: the pitch ledger, 20 items.
4. `HANDOFF.md`: the test results at d54d16a, failures included.
5. `TEST-REPORT.md` and `PERFORMANCE.md`, if you want numbers.
6. `design/a10/export/SHA256.txt` and `design/a10/export/pack-listing.txt`: the Windows export's evidence.
7. `design/a10/films/CAPACITIES.md`: your five Supervisory Capacities picks.
8. Optional, for pictures: frames from Film 1's takes, in `C:\Users\Dotbix\Work\Gamedev\film-takes\final-d54d16a\`.

Upload only these. Nothing from `assets/props/camping_pack/`.

## What Film 2 must cover (the assignment)
1. **The GDD walked against the build.** Keep the four labels apart, and say which version is shown (GDD 2.0,
   20 Dec 2026):
   - tested: a test checks it;
   - implemented: built, with no test;
   - proposed: not built;
   - human decision pending: yours to decide.
2. **The pitch ledger** (CHANGE-BRIEF §10). Its predicted counts are 7 delivered, 8 changed, 3 dropped and 2 yours.
   - Read out the final counts, and say how they differ from the prediction.
   - The two that were yours are now settled: the templates were installed, and the Windows build was made.
   - Each dropped item needs your reason, in your words: the raccoon-proof bin, Level 3, the macOS build.
3. **The occupancy map as it works now** (§1):
   - one man is sent to each noise, and the others look from where they stand;
   - after a lost chase, each man takes one look;
   - not in the tutorial, not in Level 2, not in the ending.
   - Film 1's camp clip shows it in play.
4. **The save rules** (§3):
   - `user://save.cfg` holds `[meta] version=1` and `[game] level=2`; `settings.cfg` follows the same rules;
   - the file is read version first, then checked whole before anything changes;
   - corrupt or newer files get a warning, and the game plays on as if there were no save;
   - writing goes to a temp file, which is then renamed;
   - a headless run saves nothing.
   - Film 1 shows the save written at Level 1's card, and Continue working after a relaunch.
5. **The export, with evidence** (claimed state: export-ready).
   - Windows Desktop, Forward Plus; the preset excludes tests, teach, design and the camping pack.
   - The `.exe` is 109,268,480 bytes, SHA-256 d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562.
   - The `.pck` is 36,120,372 bytes (392 files), SHA-256 638253fa8d962bc7b1ba6390d50458f4b9fd27824bf66b035d15581f2593c066.
   - Run check: the exported build ran headless, exit 0. A windowed play of the export is yours: claim it only if
     you've done it.
6. **Known test failures at d54d16a.** Say them; don't hide them:
   - test_pause_menu 9/26;
   - test_home 8/18;
   - test_chair_drag 1/33;
   - test_cake_finale 1/33, at 30 fps only;
   - cost_effects' smoke check (failing since 22 Nov).
7. **The Verdict: five Supervisory Capacities,** each tied to a commit (from CAPACITIES.md):
   - PA: 437e482 (the jump strip), 3f827c8 (the camping pack), 9e214ec (the jump edges);
   - PF: 38ea701 (distraction, not hunting), 0debb23 (the A10 brief's choices);
   - TO: cf1daf7 (the city split across side sessions);
   - IJ: 16ed4ab (no tryout, so teach/ is labelled predicted), cf1daf7 (the trap turned down for surprise);
   - EI: e1f8713 ("Keep it all", the baseline).

## Answer the professor's A8 feedback (Nicholas Brown, 4 Dec 2026)
His questions: what is the raccoon trying to achieve? Can campers catch you, and what changes if they do? What
counts as success, and what does getting caught cost? He asked to see one full encounter, from objective to outcome,
including what the player does next if caught.

Answers, from the code and GDD 2.0. Label each as "from the code" unless a clip shows it.
- **The goal is the TO DO list.** Each level gives him a notebook page of pranks to do, each task 4 to 7 words:
  - Level 1, the camp, has eight, e.g. "Introduce a camper to the ground". With all eight done, the cake party starts.
    Its one task, the bear bag on her head, is the finale. Then the chase, the roll to the road, and the card.
  - Level 2, the city, has the road, six town tasks, then the dogcatcher.
  - Success is every task ticked, then the level's end. There's no score and no game-over screen.
- **Getting caught costs time and loot, never the level:**
  - In the camp, a camper who sees him chases. If caught, he's shooed off: he drops what he holds, and the campers'
    belief of where he is (the occupancy map) carries on. A missed cake trip is undone; he can try it again.
  - In the city, a town person who catches him shoos him and takes back what's theirs. A dog snaps, and he bolts.
  - A car knocks him back one lane. Film 1 shows this, from the author's own play.
  - In the finale, netted three times by the catcher means into the carrier, then the fight again from the van's
    arrival.
- **One full encounter, objective to outcome:**
  - Film 1 shows a car hit and recovery (human input), and the camp's map sending one man to a laugh.
  - It doesn't show a camper catching him and shooing him. Say so plainly, as a limitation.
  - Point to the tests that check it: test_chase_anger.gd for the camp's chase, test_take_back.gd for the town,
    test_caught.gd for the catcher.

## Honesty rules for the narration
- Narrate only what the sources show. Keep "a test checks it" apart from "built, untested" and from "planned".
- A NotebookLM audio overview is generated speech: say so in the film's description.

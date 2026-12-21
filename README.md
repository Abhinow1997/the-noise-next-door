# The Noise Next Door

A raccoon just wants a quiet night in his tree. Then a party starts right underneath it.

He sneaks down to prank the partiers, gets chased into town wearing a camper's red beanie, becomes the neighbourhood's masked bandit, and is finally driven home by that same camper, just in time for the next party. It's slapstick with no dialogue: the story is told through what the player does and how people react.

Made for CSYE 7270 (Fall 2026): one game, built up one part at a time.

## Assignment 10: the finished game

**What it is now:** two levels and an ending. Level 1, the forest and the camp: the tutorial, eight tasks, the campers' occupancy map (Assignment 9), the birthday cake and the bear bag on her head, the chase down the gully and the roll onto the road. Level 2, the city: the highway and the culvert, the town's six tasks, two dogs, the neighbours' photos, and the catcher's four-round net fight. The ending at his tree, where the beanie's given back. Then "The End?".

**Starting point and credits:** begun in this repository for Assignment 2 (tag `a2`, 7 Oct 2026), built up assignment by assignment with Claude Code at my direction. Every asset, model, tool and AI contribution is credited in [SOURCES.md](SOURCES.md).

**Engine and renderer:** Godot 4.7.2 stable, GDScript, Forward Plus, 1280 × 720. Built and tested on Windows 11. Export target: Windows Desktop, Forward Plus (the brief, `CHANGE-BRIEF.md` section 4).

**Run it:**
- **From source:** `godot --headless --path . --import` once on a fresh clone, then `godot --path .`. On Windows, `Play The Noise Next Door.bat` does the same.
- **The Windows build:** `export_presets.cfg`, "Windows Desktop": `godot --headless --path . --export-release "Windows Desktop" ../tnnd-export/the-noise-next-door.exe` (needs the 4.7.2 export templates). The build isn't committed.
- **Saves:** the level reached, at `%APPDATA%\Godot\app_userdata\The Noise Next Door\save.cfg`, and the settings beside it (`settings.cfg`). Their rules are in `CHANGE-BRIEF.md` section 3.

**Controls:**

| Key | Does |
|---|---|
| WASD or the arrows | move |
| Shift | run |
| Ctrl or C | sneak |
| F | jump; wakes him in his hollow |
| E or a click | grab, use, hold to work at something |
| Space | chitter (his laugh) |
| walk into his tree | climb |
| mouse wheel | zoom |
| Tab | the TO DO list |
| M, N | mute the music, the effects |
| Esc | the pause page: volumes, full screen, the keys, How to play, Quit to title |
| Up, Down, Enter | the title's and the pause page's menus, by keyboard alone |

**Tests:** every documented run, with its time mode, is in [scripts/test-list.txt](scripts/test-list.txt) (192 runs). Each runs headless through `bash scripts/run-test.sh <test> <fps|realtime> [timeout]`, with a scratch user folder, so none touches the player's own save.
- **All of them, one at a time:** `bash scripts/run-all.sh` (a summary in `logs/whole-list.txt`).
- **The save rules:** `bash scripts/run-test.sh test_save_rules.gd 60`.
- **The front door:** `bash scripts/run-test.sh test_front_door.gd 60`.
- **The occupancy map:** `bash scripts/run-test.sh test_occupancy_map.gd 60`, and `bash scripts/run-test.sh test_camp_leads.gd 60 300`.
- **Assignment 9's teach/ checks:** `GODOT_PROJECT=teach/solution bash scripts/run-test.sh checks/exercise_1.gd 60` (and 2, 3; on `teach/starter` each fails on its teaching message).
- **The audit:** `bash scripts/run-test.sh audit/laugh_past_edge.gd 60 600`.
- **Known failures, reported as they are:** `test_pause_menu.gd` (9 of 26: its layout predates the How to play page), `test_home.gd` (8 of 18), `test_chair_drag.gd` (1 of 33), `test_cake_finale.gd` at 30 fps (1 of 33), and `cost_effects.gd`'s smoke check (since 22 Nov). See [HANDOFF.md](HANDOFF.md) and [TEST-REPORT.md](TEST-REPORT.md).

**State claimed: export-ready.** A committed preset, an inspected pack listing (392 files, nothing from the tests, teach/, design/ or the camping pack) and a release build that starts. The evidence is in [design/a10/export/](design/a10/export/), hashes included.

**The pitch ledger:** all 20 of Assignment 8's "will exist" items, each delivered, changed or dropped, in `CHANGE-BRIEF.md` section 10.

**Licence:** MIT for my own work ([LICENSE](LICENSE)). Others' work keeps its own licence, as [SOURCES.md](SOURCES.md) says. The camping pack isn't in this repository.

**The films** (filenames and SHA-256s in [SUBMISSION.md](SUBMISSION.md)):
- [Film 1, the walkthrough](https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQCliKU7T9LeSoNOiFW2T7BiAcwINUfriQ1qD6SoOLtlEKw?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=gUpeH5): real play from launch, with the course's walkthrough skill, showing the game at `d54d16a`.
- [Film 2, the GDD defence](https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQBBGwhADGTKQp5qNV2z06mPARHXsYcbZ7ricz-YSJ9d4_s?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=a9yHhk): GDD 2.0, the pitch ledger, the save rules and the export's evidence, a NotebookLM Video Overview (`As-Built_Code_Audit.mp4`).
- [An AI explainer of the whole game](https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQAndpdpEpXbR4CZgOY2iF5oAS8D7yYygLvAJGWcc1kpfCQ?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=96JHOa), also NotebookLM's.
- [The Windows build](https://northeastern-my.sharepoint.com/:f:/g/personal/gangurde_a_northeastern_edu/IgBP0tP32Q9IQ4WW2ZIL7oBxAUuQK3vCbJYE7IFOzbrw9l4?e=Ou61ny) (`the-noise-next-door.exe` and `the-noise-next-door.pck`, kept side by side; its SHA-256 in [design/a10/export/SHA256.txt](design/a10/export/SHA256.txt)).

**The records:** [CHANGE-BRIEF.md](CHANGE-BRIEF.md) (this assignment's brief), [HANDOFF.md](HANDOFF.md) (each run's hand-over), [TEST-REPORT.md](TEST-REPORT.md), [PERFORMANCE.md](PERFORMANCE.md), [FRICTIONAL.md](FRICTIONAL.md), [GDD.md](GDD.md).

## The earlier parts

| Part | What it added | Submitted as |
|---|---|---|
| [The pitch film](pitch/README.md) | A short film pitching the whole game, made with Brutalist's godot-gdd route, in [pitch/](pitch/) | `pitch/`, commit `f7f52f3`, 24 Nov 2026 |
| [The animation](#the-animation) | The raccoon's jump on his rig and the moth's sprite flutter, the moth guiding him to the camp, his seven loops brought up to the same standard, and the balloon task | commit `e21bb3a`, 22 Nov 2026 |
| [The particle effects](#the-particle-effects) | Two particle effects, the leaves bursting out of the bush and the campfire's smoke, and the campfire's life that drives the smoke | commit `1578035`, 8 Nov 2026 |
| [The shaders and materials](#the-shaders-and-materials) | Hand-written shaders and materials, for the campers' vision cones and a textured 3D object | commit `62ee5fb`, 1 Nov 2026 |
| [The three Blender assets](#the-three-blender-assets) | Three props built in Blender through the Blender MCP, a Godot asset room and a headless check | commit `c729e53`, 15 Oct 2026 |
| [The asset slice](#the-asset-slice) | The asset slice: the forest clearing with the generated poses, sounds and music | commit `2da6991`, 7 Oct 2026 |

After the three Blender assets, the game also got its title screen, the night, the humans, level 1's camp, THE PLAN and the party's sound waves. [Run it](#run-it) covers them.

![The storyboard](design/storyboard/storyboard-sheet.svg)

## Run it

You need Godot 4.7.2. The project uses the Forward+ renderer.

- **Windows:** double-click `Play The Noise Next Door.bat`, or `Edit in Godot.bat` to open the editor. They look for Godot in the `GODOT` environment variable, then in `%LOCALAPPDATA%\Programs\Godot`, then in your Downloads folder. The first run takes a few seconds longer while Godot imports the raccoon model.
- **Anywhere:** run `godot --path .` from this folder. On a fresh clone, first run `godot --headless --path . --import` once (or open the project in the editor), so the raccoon model is imported.

**The title screen:** Up and Down (or W and S, or the mouse) pick a line, and Enter, Space, E or a click chooses it. Continue stays faint till Level 1's card has saved the game; then it opens Level 2 (since 16 Dec 2026). Settings has the music and effects volumes (Left and Right) and full screen, and Esc goes back. The title is the game's own world at night, seen from where your title picture was taken, so New Game changes nothing but the camera: it glides in to the close-up of the raccoon asleep in his hollow, the lullaby playing on, and W, A, S or D wakes him to start. Any `--` argument other than the title's own skips the title, so the checks below still work as before.

**Level 1's campsite** (23 Oct 2026, `scripts/campsite.gd`): the party is set up about 20 seconds' walk east of his tree, at the end of a trodden trail along the edge of the trees: a fire pit, two tents, logs, the cooler, a table with the laptop, pizza and a donut, a speaker and string lights. The camper is pegging out his tent with a mallet, and the low-poly man and the simple girl dance by the fire on the music's beat. The speaker plays a party beat; since 25 Oct 2026 you don't hear it, you see it, as its sound waves (below). The people react to him: seen (sneak to get closer), all three take fright; the girl hides behind the low-poly man and cowers, the men stand guard, and if he hangs about they chase him off, shooing him away when they catch him. Pictures are in [design/level1/campsite/](design/level1/campsite/).

**The bigger camp** (7 Nov 2026): the camp's clearing is now 11 m round instead of 7.5, with the trees along the trail a metre further back. The fire's circle is as it was, and everything else stands further apart: the party's corner (table, speaker, string lights and the dancers) to the north, the tents to the east and south-east, and the cooler by the table. A fourth person, the fire keeper, a second low-poly man in a mustard shirt, eats behind the table and then stokes the fire, and while he's at it he faces the camper's backpack. He's a guy, so he chases too.

**Level 1's tasks** (24 Oct 2026, `scripts/camp_puzzles.gd`): the to-do list is now the camp's three tasks; the bin, lid, cans and gnome by his tree are still there to play with, and he still naps in his hollow, but they aren't tasks any more. The people keep to looping routines, which tell you when each one is busy: the camper pegs out his tent, then sits roasting marshmallows by the fire with his back to his backpack, then goes to the table for pizza; the low-poly man dances, then fetches a drink from the cooler; the girl dances, then warms her hands at the fire. Next to something he can use, a chalk E shows; hold E for slow jobs, and a ring fills as he works. Jobs make noise, and the people hear it and come to look ("?" over their heads), but the music drowns a lot of it out, and while they dance they're lost in the music and see less. The tasks:
- **Steal the marshmallows:** while the camper roasts with his back to it, hold E at his backpack to unzip it; the bag tumbles out. Carry it home to his stash under his tree. Running with it, it crinkles.
- **Turn the music off:** hold E at the plug under the table to tug it out with his teeth. The music stops, which ticks it off, and the dancers stop dead for two seconds: get away then. Then everyone wonders where the music went, and the low-poly man finds the plug wherever he left it and plugs it back in. Without the music, every noise carries further.
- **Raid the cooler:** hold E to nose its lid open (a clunk; since the cooler moved by the table on 7 Nov 2026, the camper by the fire is too far off to hear it, but with the music off the low-poly man hears it where he dances), or wait for the low-poly man, who sometimes leaves it open after his drink. Take the sausages home.
- **Caught carrying their things,** a man snatches them back and the puzzle resets: the bag zipped back in, the sausages back in the shut cooler.

There was no ending yet then (24 Oct 2026); the game's ending came later (see the top). Pictures are in [design/level1/tasks/](design/level1/tasks/).

**The tutorial at the camp and the campers' cones** (26 Oct 2026, `scripts/camp_tutorial.gd`, `scripts/camp_person.gd`, `scripts/vision_cone.gd`): on the way there, the only task is to investigate the music. When he reaches the camp, the game pauses and a note at the bottom says to press Tab. THE PLAN opens with the camp's three tasks on it, under one main task, Rock the party (since 8 Nov 2026 not shown, and since 22 Nov 2026 gone: the tasks are a plain list), and the note says to sneak past them; Tab again, and the game carries on. Only then can the campers see him, and their cones show on the ground: pale yellow while they watch, shorter while he sneaks. The moment one spots him, that one's cone turns red for 2 seconds, and then all the cones go while they guard, chase and shoo as before. Once he's got away, they look about, confused, with "??" over their heads, then walk back; each one's cone comes back 5 seconds after they start back. The fades on the cones are still to come, with the cone shader.

**The tutorial, remade** (7 Nov 2026, `scripts/camp_tutorial.gd`, `scripts/spotlight.gd`): THE PLAN is now called **TO DO**, and the tutorial plays as a short scene with as few words as possible.
- **The pan:** once he can see the party (its speaker on the screen, or him well into the clearing), the game slows right down behind a dark layer and the camera pans over the campers, the marshmallows and the cooler, a word or two on each.
- **The laugh:** back on him, he chitters on his own, the cones come on, and the nearest camper hears it and comes to look.
- **Hide:** the campers freeze where they are and the bush at the camp's west side is lit ("Hide!"), and it waits until he's in it. Walk into it and he dives in with a hop: the bush rustles, he's gone, and his eyes peek out of it, blinking. In it, nobody can see him or catch him. Nobody comes for him either: whoever saw him or took fright stands where they are, confused ("??"), and looks about, and the camera shows the one who saw him ("He lost you"); then they all go back to work. A move key hops him out that way; hold Ctrl and he comes out sneaking.
- **Roasted marshmallows** (remade later on 7 Nov 2026): once they're all back at work, the camper roasts one at the fire, turns round to set it on a plate on the log behind him, and goes back for more. The first one on the plate stops the camp as the hide did: the campers freeze, the plate is lit under the dark layer, and the raccoon thinks of food. There are no words. Take it with E, and they come to: the camper, turned to the plate, spots him, the others take fright, and the men chase him. Caught, he's shooed but keeps it, and E doesn't drop it. Once they've lost him and are all back at work, the E shows over him (not while he's in the bush): hold it, and he sits up straight, ears up, holding it in both front paws and looking down at it. He eats it in three bites: each time he lifts it to his mouth as his head dips to meet it, chomps, and chews with quick little nods, eyes squeezed shut and head tilting, while his paws lower it again, smaller each time ("Yum!"). Let go, and he stands with what's left in his mouth. The eating is laid over his bored animation's sit in code (`scripts/raccoon_eat.gd`, with Godot's two-bone IK for his paws), since there's no Blender here to add an animation to his rig.
- **The list:** then Tab brings up the TO DO list to read (hover over a task to see how it's done); Tab again, and the camp plays as before.

**The party next door** (25 Oct 2026, `scripts/sound_waves.gd`): under the title the night is quiet; New Game starts the party up. You don't hear it (his lullaby plays on); you see it, as its sound waves. They are drawn like the thought icons, three hand-scribbled wavy white lines. While the speaker's off the screen, they pulse on the edge of the screen the music's coming from, so you can always tell which way to go: since 22 Nov 2026 in bursts, three on the beat every 8 beats (about 5 s), then quiet; once the speaker's on the screen, the sets come out of the speaker itself. Asleep in his hollow, he sleeps on through it, untroubled. Pictures are in [design/level1/waves/](design/level1/waves/).

**Controls:** WASD or the arrow keys to move, Shift to run, Ctrl or C to sneak, F to jump (tap it for a small hop, hold it for a full jump), E or a click to grab or drop, Space to chitter, and the mouse wheel to zoom. Walk into a tree to climb it. Then W and S climb up and down, A and D go round the trunk, and E or F lets go. Climb to the top of the home pine to get into the hollow. Esc pauses, and brings up a page torn from the same notebook as the TO DO list (since 16 Dec 2026): Resume, the music and effects volumes (Left and Right, as on the title's Settings page; Enter mutes one), Full screen, Controls (a page of these keys) and Quit to title. M turns the music on and off (since 7 Nov 2026 it starts off), and N does the same for the sound effects. Tab brings up the TO DO list (THE PLAN until 7 Nov 2026), the level's tasks on a torn notebook page, crossed off as they're done (the camp's tasks appear on it with the tutorial at the camp); the task to follow now waits at the bottom of the screen, and a task just done comes up there crossed off. V opens a panel for trying out camera views live; its "Copy numbers" button copies the settings.

**Developer keys** (debug runs only, which include runs from the editor; added 8 Nov 2026): **F1** opens the developer menu (`scripts/dev_menu.gd`). It restarts the level at a point: from the den, arriving at the camp, the tutorial's roasting, or free play with the campfire out or burning. It shows the fire's strength and what the fire keeper is doing, and it can put the fire out or set it burning. The same points start a run from the command line with `-- --dev-start=<den|camp|roast|free|fire>`; add `--dev-unseen` with `free` or `fire` and the campers can't see him (22 Nov 2026). **F9** turns vsync off and on, for the particle effects' frame-rate comparison; the window's title says which. Neither key is used by the game.

**The automated sound check:** run `godot --headless --path . -- --sound-test`. It plays a scripted input sequence, counts how often each sound effect starts, and checks the music's pause, mute, loop and end behaviour. It prints a table, and its exit code is 0 only if every check passes (`scripts/sound_test.gd`).

**The campsite check:** run `godot --headless --path . --audio-driver Dummy -- --camp-test`. It puts the raccoon near the camp sneaking, in plain sight, lingering, up a tree, gone and chittering out of sight, and checks how each of the three takes it (`scripts/camp_test.gd`). Add `--camp-shots=<folder>` in a window for pictures.

**The tasks check:** run `godot --headless --path . --audio-driver Dummy -- --tasks-test`. It walks the three through their routines, then plays each task with E as you would: the marshmallows caught and snatched back, then stolen cleanly and taken home; the music off, the dancers frozen, and the plug found and put back; a noise drowned by the music but heard without it; and the cooler raided. It checks the to-do list ticks each one off (`scripts/tasks_test.gd`). Add `--tasks-shots=<folder>` in a window for pictures.

**The sound waves check:** run `godot --headless --path . --audio-driver Dummy -- --waves-test`. It checks a set of waves goes out on the party's beat and fades after its time; that by his tree and along the trail they're on the edge of the screen the music comes from, and at the camp they come out of the speaker; and that with the music stopped no more come (`scripts/waves_test.gd`). Add `--waves-shots=<folder>` in a window for pictures.

**THE PLAN check:** run `godot --headless --path . --audio-driver Dummy -- --plan-test`. It brings the plan up with Tab and puts it away, checks V has the camera panel, then ticks tasks off and checks what comes up at the bottom of the screen: a task just done, crossed off, and gone again; the key task waiting there until he reaches the camp; and the page crossing off what's been done (`scripts/plan_test.gd`). Add `--plan-shots=<folder>` in a window for pictures.

**The tutorial and cones check:** run `godot --headless --path . -- --cones-test`. It puts the raccoon in plain sight at the camp and checks that nobody sees him before the tutorial; that the tutorial pauses the game, ignores Esc, shows Rock the party and its tasks on Tab and carries on after a second Tab; that the spotter's cone is red, every cone shows through the red, and every cone goes 2.5 s after the spotting; that after the chase each of them is confused for 3 s and their cone comes back 5 s after they start back; and that every task is ticked off with the last of them (`scripts/cones_test.gd`). It measures the times on the game's clock, so it passes the same at `--fixed-fps 30`, `60` and `144`. Add `--cones-shots=<folder>` in a window for pictures. The other checks skip the tutorial. Since 7 Nov 2026 it goes through the remade tutorial (slowed behind the dark layer, Tab, Enter on the marshmallows), with its intro and guided steps turned off.

**The tutorial check:** run `bash scripts/run-test.sh --tutorial-test 60`. It plays the remade tutorial through, all of it on, as a player would with Tab and E: the pan, the laugh and being seen, the campers frozen till he hides, and in the bush the ones who saw him confused where they stand, nobody coming for him. Then a chase to the bush (set going by the check) that can't catch him, hopping out sneaking, the plate stopping the camp with no words, taking one with E, the campers alerted and the men chasing, eating it sitting up once they've calmed, unnoticed, and the TO DO list (`scripts/tutorial_test.gd`, 29 checks). Add `--tutorial-shots=<folder>` in a window for pictures.

**The title screen check:** run `godot --headless --path . -- --title-test`. It moves through the menu with the keys and the mouse, changes the volumes and checks they reach the buses and the settings file, checks the menu's keys leave him asleep, then chooses New Game and checks the way in: the same scene throughout with nothing laid over it, the camera ending in the nap close-up, the lullaby carrying on, the party next door quiet under the title and starting with New Game, silent, with the lullaby playing on and his nap going on untroubled by it, that first nap not counting as one of his naps, and a move key waking him and bringing in the forest music and the key task at the bottom of the screen. It puts your settings file back afterwards (`scripts/title_test.gd`). Run in a window with `--title-shots=<folder>` as well, it saves pictures of the way in. `godot --path . -- --title-shot=out.png` saves a picture of the title screen.

To redraw the storyboard after editing it, run `python design/storyboard/make_thumbnails.py`. To remake the character-sheet images and the raccoon's cut-outs, run `godot --path . --script res://design/character/make_character_sheet.gd`, then copy the five cut-outs the slice uses into `assets/characters/raccoon/`. For the stump, run `godot --headless --path . --script res://design/environment/make_props.gd`. For the sound loops, run `python design/sfx/make_sfx_loops.py`. To update the game's raccoon after editing `raccoon.blend`, run `blender -b assets/characters/raccoon.blend --python assets/characters/export_raccoon.py`.

## What's here

| Path | What it is |
|---|---|
| [CONCEPT.md](CONCEPT.md) | The one-page concept: story, core loop, pillars, art and audio direction |
| [STORYBOARD.md](STORYBOARD.md) | The whole story in 15 panels, with each panel's shot, sounds and assets |
| [CHARACTER-SHEET.md](CHARACTER-SHEET.md) | The cast: the raccoon and the camper (the two main characters) and the town's dogs, with looks, palettes, poses and the Gemini prompts |
| [CHANGE-BRIEF.md](CHANGE-BRIEF.md) | The plan for each change, written before the work, one section per change |
| [SOURCES.md](SOURCES.md) | The generative models, every generation, other people's assets and the tools, one section per topic |
| [TEST-REPORT.md](TEST-REPORT.md) | How the current work is tested (the pitch film, and the game since `e21bb3a`, 22 Nov 2026) and what happened; each earlier report is at the commit its work was submitted at |
| [TUNING.md](TUNING.md) | The current tuning (none yet); the animation's (the jump's r1, the loops' strips) is at `e21bb3a` (22 Nov 2026), the particle effects' at `1578035` (8 Nov 2026) |
| [FRICTIONAL.md](FRICTIONAL.md) | The current dated log (the game since `e21bb3a`, 22 Nov 2026; the pitch film's own log is [pitch/FRICTIONAL.md](pitch/FRICTIONAL.md)); each earlier log is at the commit its work was submitted at |
| [design/storyboard/](design/storyboard/) | The storyboard thumbnails, and `make_thumbnails.py`, which draws them |
| [design/test-report/](design/test-report/) | The test report's screenshots and comparison sheets |
| [design/character/](design/character/) | The character sheet's images: the silhouette test, the labelled pose sheet, the collision overlay and the cut-out poses, made from the generated poses by `make_character_sheet.gd` |
| [design/reference/](design/reference/) | The generated reference images: the raccoon's style target and poses, the camper, the dogs, the forest, the den, the rejected ground texture and the stump |
| [assets/characters/](assets/characters/) | The raccoon model: `raccoon.blend`, the `raccoon.glb` the game loads, and `export_raccoon.py`, which makes the .glb from the .blend. With the Blender assets, also the camper (`camper.blend` and `camper.glb`) |
| [assets/props/](assets/props/) | The Blender props: the s'more, the pizza slice and the cooler, and the camper's dropped beanie. Each has its `.blend` source and the `.glb` Godot loads. |
| [asset_room/](asset_room/), `Look at the A3 assets.bat`, `look_at_a3_assets.sh` | The asset room, with every asset at game size and its measured size, and the launchers for Windows and for macOS or Linux. See [For the grader](#for-the-grader-the-assets-in-godot-with-their-sizes). |
| [tests/a3_asset_check.gd](tests/a3_asset_check.gd) | The headless check of the three Blender assets against the brief |
| [effects/](effects/), [previews/](previews/), `captures/` | The two particle effects as scene files; the preview scenes (the particle effects' and the animation's: the jump, the raccoon's loops, the moth) and the frame strips from them |
| [animations/](animations/), [props/](props/) | The animation's clips as resources (the moth's flutter; the balloons' bob, inflate and float away until 27 Nov 2026, at `e21bb3a`, 22 Nov 2026), the moth's scene and script |
| [assets/sprites/moth_lowpoly/](assets/sprites/moth_lowpoly/), [tools/](tools/) | The moth's sheet (my Gemini image as pasted, the sheet made from it, its credits) and the tool scripts that make sheets and cut strips |
| [design/a7/](design/a7/) | The animation's `claude -p` prompts and transcripts (excerpts where a transcript is over 1 MB), and the prompts for the generated images |
| [design/a6/](design/a6/) | The particle effects' `claude -p` prompts and transcripts (excerpts where a transcript is over 1 MB) |
| `project.godot`, `main.tscn`, `raccoon_model.tscn`, `scripts/` | The Godot project. It opens on the title screen, shown over the level itself (`main.tscn`), and New Game starts play in the same scene. |

## The animation

Submitted at `e21bb3a` (22 Nov 2026); the work since then is on `main`. Godot 4.7.2, Forward+.

### What it added

**The two clips:**

| | What it is | Route | Its job, in my words | Loops or commits |
|---|---|---|---|---|
| **The jump** | The raccoon pushes off, stretches up snout first, gathers at the top, reaches down and lands: `jump` and `jump_land` | Imported 3D rig: new actions in [assets/characters/raccoon_v2.glb](assets/characters/raccoon_v2.glb) | "The jump tells the player the raccoon is airborne, to reach things not generally reachable." | Commits |
| **The moth's flutter** | One moth flapping out and back through four poses | `Sprite3D` with an `AnimationPlayer` frame track ([animations/moth_flutter.tres](animations/moth_flutter.tres)) | "he helps user navigate to the main area" | Loops |

- **The jump** is keyed in Blender from the brief's phase table, at 24 fps (`design/character/raccoon_v2/anim.py`, re-exported):
  - **`jump`:** 10 frames, keys at 0, 3, 6 and 10;
  - **`jump_land`:** 4 frames.
  - **Its phases,** for a held jump, in physics ticks from takeoff:
    - startup, the push and rise: 0–14;
    - active, the top and the fall: 15–24;
    - recovery: a 12-tick landing.
  - **The movement is the game's own:** F takes off on the tick it's seen. Hold it for a full jump, or tap it for a hop.
  - **Who plays it:** `scripts/raccoon_model.gd` is the only writer to the rig's `AnimationPlayer`. It plays the clips from what `scripts/player.gd` says he's doing. There's no `AnimationTree`.
  - **Also new:** F now wakes him in his hollow, and a hop off a tree is shown with the jump's clips.
- **The moth** is on a sheet I generated with Google Gemini, made into the game's sheet by [tools/make_moth_sheet.gd](tools/make_moth_sheet.gd) ([assets/sprites/moth_lowpoly/](assets/sprites/moth_lowpoly/), with its `ATTRIBUTION.md`).
  - **On a New Game,** once he's out of his hollow, it flutters in and annoys him: it buzzes round his head and dips as if to land, but it never comes within reach.
  - **As soon as he moves,** it flies ahead of him along the trail to the camp.
  - **At the camp** it goes to the fire, and is over the flames while they burn.
  - **Its driver,** [props/moths.gd](props/moths.gd), is presentation only, and the only writer to the moth's player.
- **The raccoon's seven looping clips** (idle, walk, run, sneak, bored, sleep, climb) now meet the same requirements:
  - written cycle specs, and a checked seam;
  - their loop modes moved out of code into the importer's settings ([assets/characters/raccoon_v2.glb.import](assets/characters/raccoon_v2.glb.import)), proved from an empty import cache;
  - a frame strip of each, with my verdict: all seven kept.
- **The other game work** that came with it:
  - **Let the balloons go,** a new task on the camp's list: by the table in the party's corner, the girl blows up three 3D balloons and ties them to a camp chair, then sits on it for a while between her dances (a new `sit` clip on her rig). E at the knot, behind her chair, lets them go, and the bunch floats away. When she sees them gone, she calls the others to search there.
  - **The party's sound waves** now come in bursts: three on the beat every 8 beats (about 5 s), then quiet.
  - **`-- --dev-unseen`,** a developer flag that keeps the campers from seeing him.
  - **A task done** now plays a coin chime, and its words are written out to a pencil scribble: two Pixabay sounds the author picked, in place of the laugh and the chalk scribble.
- **The previews and their frame strips** (fixture captures, Movie Maker, 1280 × 720):
  - [previews/jump_preview.tscn](previews/jump_preview.tscn), 30 fps, with its strips `captures/jump/r0/` and `r1/`;
  - [previews/raccoon_loops_preview.tscn](previews/raccoon_loops_preview.tscn), 24 fps, cut by [tools/crop_loop_strips.gd](tools/crop_loop_strips.gd) into `captures/loops/r0/`;
  - [previews/moth_preview.tscn](previews/moth_preview.tscn), the moth close up.
- **Tuning:** one revision, kept after play ([TUNING.md](https://github.com/Abhinow1997/the-noise-next-door/blob/e21bb3a95f398fd0b6207ed77c7beddab7224ac0/TUNING.md)). From my play, "the hind legs don't particularly move", so the jump's push-off key now starts with the hind legs bunched under his hips.
- **The checks:**
  - **Read-backs:** [tests/test_raccoon_rig.gd](tests/test_raccoon_rig.gd) (every bone track, step, loop mode, the jump's keys, the loops' seams) and [tests/test_moth_flutter.gd](tests/test_moth_flutter.gd) (the frame track: discrete, every key a cell of the sheet, its seam).
  - **Pins:** [tests/jump_pins.gd](tests/jump_pins.gd), committed before the change and re-pinned in its own commit.
  - **State and edges:** [tests/test_jump_states.gd](tests/test_jump_states.gd) and [tests/test_jump_edges.gd](tests/test_jump_edges.gd), driven by real input. The edges run at 30, 60 and 144 fps.
  - **The moth and the balloons:** [tests/test_moths_state.gd](tests/test_moths_state.gd), [tests/test_moth_guide.gd](tests/test_moth_guide.gd), [tests/test_balloon_3d.gd](https://github.com/Abhinow1997/the-noise-next-door/blob/e21bb3a95f398fd0b6207ed77c7beddab7224ac0/tests/test_balloon_3d.gd) and [tests/test_balloon_task.gd](https://github.com/Abhinow1997/the-noise-next-door/blob/e21bb3a95f398fd0b6207ed77c7beddab7224ac0/tests/test_balloon_task.gd) (at `e21bb3a`, 22 Nov 2026).
  - **Mutations and baseline:** the course's four mutations, each in its own git worktree; every one makes its test fail. The baseline was rerun before and after the change, from empty import caches. All of it is in [TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/e21bb3a95f398fd0b6207ed77c7beddab7224ac0/TEST-REPORT.md).

### For the grader: seeing it

- **The jump and the moth's guide:** run `godot --path .` and choose New Game. W, A, S or D wakes him, and the moth comes in as he lands. Follow it to the camp, and press F to jump, tapped or held. To skip the title, run `godot --path . -- --dev-start=den`.
- **The moth over the fire:** run `godot --path . -- --dev-start=fire`. Add `--dev-unseen` after it, so the campers don't get in the way.
- **The balloons** (at `e21bb3a`, 22 Nov 2026; on `main` they gave way to a trip line on 27 Nov 2026): in free play (`-- --dev-start=free`), wait for the girl's balloon step after she warms her hands, by the table. Once she's blown them up and is sitting, creep to the back of her chair and press E at the knot. Add `--dev-unseen` to keep her from seeing you.
- **The previews,** windowed. Make each folder first.
  - `godot --path . --resolution 1280x720 res://previews/jump_preview.tscn --write-movie captures/jump/new/frame.png --fixed-fps 30 --quit-after 60 -- --dev-start=free`
  - `godot --path . --resolution 1280x720 res://previews/raccoon_loops_preview.tscn --write-movie captures/loops/full/frame.png --fixed-fps 24 --quit-after 240 -- --raccoon-loops-preview`, then `godot --headless --path . --script res://tools/crop_loop_strips.gd -- --frames=captures/loops/full`
  - `godot --path . --resolution 1280x720 res://previews/moth_preview.tscn --write-movie captures/moth/new/frame.png --fixed-fps 24 --quit-after 12`
- **The checks,** from this folder in Git Bash, after `godot --headless --path . --import` once:
  - `bash scripts/run-test.sh test_raccoon_rig.gd 60`
  - `bash scripts/run-test.sh test_moth_flutter.gd 60`
  - `bash scripts/run-test.sh jump_pins.gd 60`
  - `bash scripts/run-test.sh test_jump_states.gd 60`
  - `bash scripts/run-test.sh test_jump_edges.gd 30`, then the same at 60 and 144
  - `bash scripts/run-test.sh test_moths_state.gd 60`
  - `bash scripts/run-test.sh test_moth_guide.gd 60`
  - `bash scripts/run-test.sh test_balloon_task.gd 60` (at `e21bb3a`, 22 Nov 2026)

  Every test, with its count, is in [CLAUDE.md](https://github.com/Abhinow1997/the-noise-next-door/blob/e21bb3a95f398fd0b6207ed77c7beddab7224ac0/CLAUDE.md) and [TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/e21bb3a95f398fd0b6207ed77c7beddab7224ac0/TEST-REPORT.md).

### Known limitations (the animation)

- **`tests/cost_effects.gd` fails 1 of its 4 checks:** its smoke case finds the fire out. It failed the same way before the animation's first change, so it isn't this change's, and it's still open.
- **Climb needs more work, in my view:** "Maybe we'll need to work on climb in the future". In the loops preview it plays on flat ground, so it's best judged up a tree.
- **The jump's distance:** "Maybe we can increase the distance for the jump, like, a little bit ... Or maybe keep it." It's noted, not changed: the jump's movement is outside this change.
- **The sleep clip holds one pose,** with no breathing. I kept it.
- **At an exact wrap Godot shows the moth's last cell,** an engine quirk. The moth starts half a frame in to avoid it at 24, 30 and 60 fps. At 144 fps it still drops one frame of the wings-raised pose in 48.
- **No headless run can show the look.** How the clips read is checked by the strips and my eyes in play, including both clips over the darkest and lightest ground and the new moth's registration (22 Nov).
- **Two earlier checks fail under `--fixed-fps`,** as before: waves and title. Both pass in realtime.

The docs, each with its animation work:
- the plan and its dated revisions, [CHANGE-BRIEF.md](CHANGE-BRIEF.md);
- the tuning and the strips' readings, [TUNING.md](https://github.com/Abhinow1997/the-noise-next-door/blob/e21bb3a95f398fd0b6207ed77c7beddab7224ac0/TUNING.md);
- the checks and my checks in play, [TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/e21bb3a95f398fd0b6207ed77c7beddab7224ac0/TEST-REPORT.md);
- the log, [FRICTIONAL.md](https://github.com/Abhinow1997/the-noise-next-door/blob/e21bb3a95f398fd0b6207ed77c7beddab7224ac0/FRICTIONAL.md);
- the provenance, [SOURCES.md](SOURCES.md#the-animation).

The `claude -p` prompts and transcripts are in [design/a7/](design/a7/).

- **The films,** both showing the game at `8bf28c9` (filenames and SHA-256s in [SUBMISSION.md at tag a7](https://github.com/Abhinow1997/the-noise-next-door/blob/a7/SUBMISSION.md)):
  - [my film](https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQDh3g9v5CjdSoc_wf69fjn1AfPQL-eozaA0xLDam-3FWho?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=5xesxV), 2 min 56 s;
  - [an AI explainer](https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQC4lwa9p-i1QrWaftKZpkMzAeOxTeK8lDKBQIsIRVsB0tc?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=7TudRp), 8 min 15 s, a NotebookLM Video Overview made from this repo's docs for the animation. It may simplify or misstate details; the repo is the record.

## The particle effects

Submitted at `1578035` (8 Nov 2026). Godot 4.7.2, Forward+.

### What it added

- **Effect A, the leaf burst** ([effects/leaf_burst.tscn](effects/leaf_burst.tscn)): leaves and a puff of flecks burst out of the camp's bush when he dives in, and a burst half the size when he hops out. Its job is to tell you you're hidden, out of sight of whoever's after you, and then that you're out and can be seen again.
  - Two `GPUParticles3D`, **Leaves** and **Puff**, under one `Node3D`, each with a `ParticleProcessMaterial` and a `StandardMaterial3D`.
  - **Its event:** the bush's `dived()` ends by emitting `hiding_changed(inside)` ([scripts/hide_spot.gd](scripts/hide_spot.gd)). [scripts/leaf_bursts.gd](scripts/leaf_bursts.gd) listens, puts a fresh copy at the bush each time and frees it on a timer.
  - **Its retrigger rule is overlap:** diving in and hopping straight out gives two bursts alive at once.
- **Effect B, the campfire smoke** ([effects/campfire_smoke.tscn](effects/campfire_smoke.tscn)): a soft grey column over the fire pit while the fire burns, thicker the stronger it burns. It warns you the fire is up, so near the camp you should crouch.
  - One `GPUParticles3D`, **Smoke**.
  - **A feedback loop:** every frame, [scripts/campfire_smoke.gd](scripts/campfire_smoke.gd) sets its `amount_ratio` to the fire's `strength`, and `emitting` to whether the fire is burning. `amount` never changes.
  - **What Effect A doesn't use:** the value-driven `amount_ratio`, turbulence, a scale curve (the puffs grow as they rise), a box emission shape, `preprocess` (a burning fire has its column on the first frame) and a soft round texture.
- **The campfire's life, which drives the smoke** ([scripts/camp_fire.gd](scripts/camp_fire.gd)):
  - The fire is out at the start. The fire keeper builds it a log at a time from the woodpile, and it burns down by itself.
  - E at the bucket douses it.
  - While it burns, he's spotted walking or running upright near it, and standing in its light he's seen half as far again. Crouch.
  - The other game work that came with the particle effects (the tent, the tutorial's pan and its "You've been caught!", dropping what he's caught with) is in [TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/15780350fccfb80e6c182cc46c78290c16abd688/TEST-REPORT.md#assignment-6-particle-effects-and-the-bigger-camp).
- **The previews and their frame strips** (fixture captures, Movie Maker at 30 fps, 1280 × 720):
  - [previews/leaf_burst_preview.tscn](previews/leaf_burst_preview.tscn), with its strips in `captures/leaf_burst/`;
  - [previews/campfire_smoke_preview.tscn](previews/campfire_smoke_preview.tscn), with its strips in `captures/campfire_smoke/`.
- **Tuning:** one revision for each effect, both kept ([TUNING.md](https://github.com/Abhinow1997/the-noise-next-door/blob/15780350fccfb80e6c182cc46c78290c16abd688/TUNING.md)):
  - the leaves' gravity went from −3.5 to −6.0, so they flutter down after the burst;
  - the smoke's peak alpha went from 0.45 to 0.25, so it reads as haze, not a glowing cloud.
- **The checks:**
  - **Configuration:** [tests/test_leaf_burst_config.gd](tests/test_leaf_burst_config.gd) and [tests/test_campfire_smoke_config.gd](tests/test_campfire_smoke_config.gd) read every setting in the brief back from the scene files. Two mutations of Effect A's scene, a Godot 3 property name and a changed `amount`, each make it exit 1.
  - **State:** `--leaf-burst-test` ([tests/leaf_burst_state_test.gd](tests/leaf_burst_state_test.gd)) runs the game through real input. `--smoke-test` and `--smoke-load-test` ([tests/campfire_smoke_state_test.gd](tests/campfire_smoke_state_test.gd)) do the same, with the fire cold and burning at load.
  - **Price:** [tests/cost_effects.gd](tests/cost_effects.gd), the headless CPU price against an empty-scene control.
- **The price:**
  - **Headless CPU:** 0.005 ms a frame for the empty scene, 1.016 for the game with both effects off, 1.018 with Effect A at its peak and 1.008 with Effect B at its heaviest. The two effects can't be told apart from "off", as predicted: a headless run draws nothing and runs no GPU particle process.
  - **GPU, on an NVIDIA GeForce RTX 4050 Laptop GPU at 1280 × 720:** Effect A added +0.05 ms (budget 0.2 ms) and Effect B +0.03 ms (budget 0.3 ms), both within the noise. These were read with [tools/gpu_time_effects.gd](tools/gpu_time_effects.gd), a windowed script that reads the GPU timer the Visual Profiler shows. In the Visual Profiler itself, one frame I read shows 2.96 ms of GPU time in all, with 0.01 ms for "Update GPUParticles", the particles' process step ([TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/15780350fccfb80e6c182cc46c78290c16abd688/TEST-REPORT.md#the-gpu-price-8-nov-2026)).
- **The shader Godot generates for a `ParticleProcessMaterial`:** [shaders/particles_generated.gdshader](shaders/particles_generated.gdshader), converted in the editor from a copy of the smoke's process material. Nothing in the game uses it.

### For the grader: seeing it

- **Effect A:** run `godot --path . -- --dev-start=free` (free play at the camp), walk into the bush 3.5 m west and 3 m south of the fire, then press a move key to hop out. Hop out straight away for two bursts at once.
- **Effect B:** run `godot --path . -- --dev-start=fire` to start with the fire burning. In a debug run, **F1** opens the developer menu, where the fire's buttons put it out or set it burning. In free play the keeper builds the fire, and E at the bucket by the pit douses it.
- **F9** turns vsync off and on, for the frame-rate comparison. The game uses neither F1 nor F9.
- **The previews,** windowed, with a strip written by Movie Maker:
  - `godot --path . --resolution 1280x720 --fixed-fps 30 --quit-after 60 --write-movie captures/leaf_burst/new/frame.png res://previews/leaf_burst_preview.tscn -- --leaf-burst-preview`
  - `godot --path . --resolution 1280x720 --fixed-fps 30 --quit-after 180 --write-movie captures/campfire_smoke/new/frame.png res://previews/campfire_smoke_preview.tscn -- --campfire-smoke-preview`

  Make the folder first.
- **The checks,** from this folder in Git Bash, after `godot --headless --path . --import` once:
  - `bash scripts/run-test.sh test_leaf_burst_config.gd 60`
  - `bash scripts/run-test.sh --leaf-burst-test 60`
  - `bash scripts/run-test.sh test_campfire_smoke_config.gd 60`
  - `bash scripts/run-test.sh --smoke-test 60`
  - `bash scripts/run-test.sh --smoke-load-test 60`
  - `bash scripts/run-test.sh cost_effects.gd 60 300`

  The rest, with their counts, are in [CLAUDE.md](CLAUDE.md) and [TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/15780350fccfb80e6c182cc46c78290c16abd688/TEST-REPORT.md#assignment-6-particle-effects-and-the-bigger-camp).

### Known limitations (the particle effects)

- **Effect B needs more work, in my view:** "I don't think the second effects has been created or designed well. I will need to rework on the same for some time." Since its tuning, the top half of the column is too faint to see, so it reads about half as tall as the brief's 2 m.
- **The GPU price, effect by effect, came from a script** that reads the Visual Profiler's GPU timer. From the Visual Profiler itself I read one frame, whose effect state wasn't recorded. The AMD Radeon 740M and FPS with vsync off weren't measured.
- **No headless run can show the look.** What the burst and the smoke look like is checked only by the strips and my eyes. These remain unconfirmed on this build:
  - how many particles `amount_ratio` 0.5 gives a one-shot burst;
  - whether a hidden `GPUParticles3D` keeps simulating.
- **Two earlier checks fail under `--fixed-fps`,** as recorded before: waves (12 of 13) and title (51 of 52). Both pass in realtime.

The docs, each with a section on the particle effects:
- the plan and its dated revisions, [CHANGE-BRIEF.md](CHANGE-BRIEF.md);
- the tuning, [TUNING.md](https://github.com/Abhinow1997/the-noise-next-door/blob/15780350fccfb80e6c182cc46c78290c16abd688/TUNING.md);
- the checks and my checks in play, [TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/15780350fccfb80e6c182cc46c78290c16abd688/TEST-REPORT.md#assignment-6-particle-effects-and-the-bigger-camp);
- the log, [FRICTIONAL.md](https://github.com/Abhinow1997/the-noise-next-door/blob/15780350fccfb80e6c182cc46c78290c16abd688/FRICTIONAL.md#assignment-6-particle-effects-and-the-bigger-camp);
- the provenance, [SOURCES.md](SOURCES.md#the-bigger-camp-and-particle-effects).

The `claude -p` prompts and transcripts are in [design/a6/](design/a6/). The films, mine and a NotebookLM explainer, are linked in [SUBMISSION.md at tag a6](https://github.com/Abhinow1997/the-noise-next-door/blob/a6/SUBMISSION.md). Neither effect uses a sourced or generated texture: the smoke's soft disc is a `GradientTexture2D` written in its scene file.

## The shaders and materials

Submitted at `62ee5fb` (1 Nov 2026).

### What it added

- **The campers' vision cones, coloured by my shader** ([shaders/vision_cone.gdshader](shaders/vision_cone.gdshader)):
  - pale yellow while a camper watches;
  - red for 2 seconds on the cone of whoever spots him, starting over if he's spotted again;
  - then every cone fades out over 0.5 s, and each comes back, yellow, about 5 s after its camper calms down.

  Each cone has its own `ShaderMaterial` (`scripts/vision_cone.gd`). [scripts/cone_driver.gd](scripts/cone_driver.gd) sets each one's `alarm` and `shown` every frame from the camp's `spotted_at` and `spotters` (`scripts/campsite.gd`), and writes nothing else.
- **The cooler, with my textured shader** ([shaders/cooler_paint.gdshader](shaders/cooler_paint.gdshader)):
  - two materials from it, [materials/cooler_body.tres](materials/cooler_body.tres) (scuffed red metal, changed from blue on 1 Nov) and [materials/cooler_lid.tres](materials/cooler_lid.tres) (smoother white);
  - both behind the glb's per-material Use External, so every cooler gets them;
  - the textures are Poly Haven's Blue Metal Plate, by Rob Tuytel, CC0 ([credits](assets/textures/blue_metal_plate/ATTRIBUTION.md)): a colour texture read with `source_color`, and a roughness map and a GL normal map read as data.
- **The hint experiment** ([hint_experiment/hint_experiment.tscn](hint_experiment/hint_experiment.tscn)): a 3×1 PNG of greys 64, 128 and 192, sampled with and without `source_color` on one quad split in two.
- **The checks:**
  - `--cone-shader-test`, which drives the cones through real spottings at 30, 60 and 144 fps;
  - [tests/test_materials.gd](tests/test_materials.gd), the material audit's test, with the audit itself in [MATERIALS.md](MATERIALS.md);
  - [tests/normal_map_check.gd](tests/normal_map_check.gd), calibrated on the texture set's own GL and DX pair.
- **The shader Godot generates for a StandardMaterial3D:** [shaders/standard_generated.gdshader](shaders/standard_generated.gdshader), with my annotations; the editor's unedited output is [shaders/new_shader.gdshader](shaders/new_shader.gdshader). Nothing in the game uses either.
- **My language notes:** [LANGUAGE-NOTES.md](LANGUAGE-NOTES.md), the generated shader read line by line and the course's eight questions, each with line references to my shaders.
- **The films,** both showing the game at fab87d0:
  - [my film](https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQCnzYL7ey7LT7zVEVrO0jFmAbKyXsnhUe-laTWk6OFZZLM?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=K6LDBs);
  - [an AI explainer](https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQBgIvE33j6oSbSy8me5VXouATxUTQ1MJgl4lw_25iPwa88?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=JOdeRB), a NotebookLM Video Overview made from this repo's docs for the shaders and materials.

  Their filenames and SHA-256 are in [SUBMISSION.md at tag a5](https://github.com/Abhinow1997/the-noise-next-door/blob/a5/SUBMISSION.md).

### For the grader: seeing it

- **The cones:** start a New Game and follow the music east to the camp; the tutorial there has a camper spot him straight away (the list was THE PLAN until 7 Nov 2026).
- **The cooler:** by the camp's fire, or in the asset room (`Look at the A3 assets.bat`, then key 2).
- **The hint experiment:** `godot --path . res://hint_experiment/hint_experiment.tscn`.
- **The checks,** from this folder in Git Bash, after `godot --headless --path . --import` once: `bash scripts/run-test.sh --cone-shader-test 60` (also at 30 and 144) and `bash scripts/run-test.sh test_materials.gd 60`. The earlier checks and their counts are in [TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/62ee5fb5be6ac312871a1953abf9ed9116799c9b/TEST-REPORT.md#assignment-5-shaders-and-materials).

### Known limitations (the shaders and materials)

- **The hint experiment** is one quad split in two, not the course's bool uniform with two materials on two quads. That was my decision ([CHANGE-BRIEF.md](CHANGE-BRIEF.md), "Revised 29 Oct 2026: the hint experiment, on one quad split in two").
- **No headless run can show the look.** The colours, the fades and the cooler's surface are checked only by my eyes.
- **The cooler's colour line can take `ALBEDO` above 1** at the diffuse's brightest texels, and its `DIFFUSE_MEAN_LUMINANCE` fits only this diffuse ([MATERIALS.md](MATERIALS.md), findings).
- **Two earlier checks fail under `--fixed-fps`,** as recorded before the shaders and materials: waves (12 of 13) and title (51 of 52).

The docs, each with a section on the shaders and materials: the plan, [CHANGE-BRIEF.md](https://github.com/Abhinow1997/the-noise-next-door/blob/62ee5fb5be6ac312871a1953abf9ed9116799c9b/CHANGE-BRIEF.md#assignment-5-shaders-and-materials); the log, [FRICTIONAL.md](https://github.com/Abhinow1997/the-noise-next-door/blob/62ee5fb5be6ac312871a1953abf9ed9116799c9b/FRICTIONAL.md#assignment-5-shaders-and-materials); the checks, [TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/62ee5fb5be6ac312871a1953abf9ed9116799c9b/TEST-REPORT.md#assignment-5-shaders-and-materials); the tools and provenance, [SOURCES.md](SOURCES.md#the-shaders-and-materials-tools-and-provenance).

## The three Blender assets

Submitted at `c729e53` (15 Oct 2026). The asset slice was submitted at `2da6991` (7 Oct 2026).

**To see the assets and their sizes in Godot,** go to [For the grader](#for-the-grader-the-assets-in-godot-with-their-sizes) below.

- **The three assets:** a s'more, a pizza slice and a cooler, for the raccoon to steal and raid at the campsite. Each is built in Blender through the Blender MCP, exported as a `.glb`, and shown in a small Godot 3D scene beside the raccoon.
- **Versions:** Godot 4.7.2 stable, Blender 5.2.2 LTS, the mcp-for-blender server 2.1.9 with the MCP for Blender add-on 1.8, on Windows 11.
- **The docs:** each of these has a section on the Blender assets:
  - the plan: [CHANGE-BRIEF.md](CHANGE-BRIEF.md);
  - the log: [FRICTIONAL.md](https://github.com/Abhinow1997/the-noise-next-door/blob/c729e539c0b07f771da495921ea3eacd575c4c0f/FRICTIONAL.md#assignment-3-the-three-blender-assets);
  - the checks: [TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/c729e539c0b07f771da495921ea3eacd575c4c0f/TEST-REPORT.md#assignment-3-the-three-blender-assets);
  - the tools: [SOURCES.md](SOURCES.md).

  [BLENDER-NOTES.md](BLENDER-NOTES.md) is new, and the Blender build scripts go in [tools/blender/](tools/blender/).

### What it added

**Three props for the campsite,** in [assets/props/](assets/props/). Each has its `.blend` source, the `.glb` Godot loads, and their `.import` files:

| Asset | In the game | Size, W × D × H | Parts | Triangles (budget) |
|---|---|---|---|---|
| S'more | A snack the raccoon tries to steal, by the campfire | 0.130 × 0.082 × 0.033 m | 6 | 402 (420) |
| Pizza slice | Another snack to steal, on the picnic bench | 0.150 × 0.200 × 0.020 m | 5 | 144 (200) |
| Cooler | A campsite cooler to raid, beside a tent | 0.580 × 0.360 × 0.360 m | 5 | 76 (150) |

**How they were made:**
- **Claude Code's part:** it built each one through the Blender MCP (mcp-for-blender 2.1.9), sending Python to my Blender with `execute_blender_code`. Each asset is basic shapes with flat colours.
  - The MCP's model libraries and 3D generators stayed off.
  - Every piece of code it ran is kept, in order, in [tools/blender/](tools/blender/) (`build_<asset>.py`). A headless rebuild from each script matched the asset as Claude built it. My hand edit on the pizza isn't code, so it isn't in its script.
- **My part:** I chose the assets, their sizes and the cooler's colour.
  - After my look, the s'more was rebuilt twice: v2, because v1 didn't read as a s'more, and v3, with the crackers' groove and dots.
  - My hand edit in Blender is on the pizza slice: golden cheese and two pepperoni moved ([BLENDER-NOTES.md](BLENDER-NOTES.md)).

**A Godot scene to show them:** [asset_room/asset_room.tscn](asset_room/asset_room.tscn).
- It has a floor, the forest level's light and haze, and an orbit camera.
- The three props stand at game size beside the raccoon, each labelled with its size as Godot measures it. Key **G** shows them from the game's own camera.
- It opens with `Look at the A3 assets.bat` on Windows or `look_at_a3_assets.sh` on macOS and Linux. Later work, such as the shaders and materials, reuses it.

**A headless check:** [tests/a3_asset_check.gd](tests/a3_asset_check.gd).
- It compares each prop with the brief: its size, height axis, floor contact, scale, triangles, resting parts and facing.
- `-- --mutate` breaks the props in memory to prove the check can fail: 7 of 7 breaks are caught.

**Extras I asked for,** in the same room. They're outside the three props' limits:
- a round pizza, made of 5 copies of the slice;
- my practice donut at life size;
- the camper, [assets/characters/camper.glb](assets/characters/camper.glb): 22 parts, 4,472 triangles, matched to my reference image;
- his dropped beanie, [assets/props/beanie_dropped.glb](assets/props/beanie_dropped.glb): 368 triangles.

**The plan and the pictures:**
- [ASSET-PLAN.md](ASSET-PLAN.md) has the plan for each asset, with the points where Claude stopped for my look.
- [design/a3/build/](design/a3/build/) has the build pictures, the comparisons and the asset room's screenshots.

### For the grader: the assets in Godot, with their sizes

The asset room, `asset_room/asset_room.tscn`, shows every asset at game size on a floor under the forest level's light, beside the raccoon for scale. Each has a label with its size as Godot measures it: W × D × H in metres, where H is the height (Godot's Y is up).

**You need Godot 4.7.2 stable**, the standard build (not .NET), from the [Godot download archive](https://godotengine.org/download/archive/). You don't need Blender: Godot loads the exported `.glb` files, and the `.blend` sources are marked for Godot to skip.

**Open it:**
- **Windows:** double-click `Look at the A3 assets.bat`. It looks for Godot in this order:
  - the `GODOT` variable;
  - a `Godot` folder beside this repo (`..\Godot\`);
  - `%LOCALAPPDATA%\Programs\Godot\`;
  - the Downloads folder (the unzipped `Godot_v4.7.2-stable_win64.exe` folder).

  If yours is somewhere else, set `GODOT` to the path of its `.exe`.
- **macOS or Linux:** run `sh look_at_a3_assets.sh`. It looks for Godot in the `GODOT` variable, then `godot` or `godot4` on the PATH, then `/Applications/Godot.app`.
- **By hand, on any system,** from this folder:

  ```
  godot --headless --path . --import
  godot --path . res://asset_room/asset_room.tscn
  ```

  `godot --path .` on its own starts the game, not the asset room.
- **In the editor:** open `project.godot` in Godot 4.7.2, then open `asset_room/asset_room.tscn` and press F6 (Run Current Scene).

**Importing:** both launchers import the models first, because a scene started from the command line doesn't import anything itself. On a fresh copy of this folder, with no `.godot` cache, the import took 8 s here; after that it takes about 4 s.

**Controls:**
- Drag to orbit and use the wheel to zoom.
- **1** raccoon, **2** cooler, **3** s'more, **4** pizza slice, **5** donut, **6** round pizza, **7** camper, **8** his dropped beanie, **9** the tent, **T** the table with a laptop, and **M** and **F** the male and female humans (downloads made game-ready on 21 Oct 2026, after the Blender assets; see SOURCES.md), **C** the male human dressed as the camper and rigged, **K** the game's camper, the chubby man, walking (TiZeta's download, made game-ready and chosen as the main NPC on 22 Oct 2026), **P** the low-poly man and **W** the simple girl (TiZeta's too, made game-ready the same way on 23 Oct 2026), **0** all of them.
- **G** shows the game's own camera, **B** looks from below, **L** turns the labels on and off, and **Esc** quits.

**What the labels should read:**

| Key | Asset | Label: W × D × H (m) | Against |
|---|---|---|---|
| 3 | S'more | 0.130 × 0.082 × 0.033 | the brief: 0.13 × 0.085 × 0.035, 420 triangles. It has 402. |
| 4 | Pizza slice | 0.150 × 0.200 × 0.020 | the brief: 0.15 × 0.20 × 0.02, 200 triangles. It has 144. |
| 2 | Cooler | 0.580 × 0.360 × 0.360 | the brief: 0.58 × 0.36 × 0.36, 150 triangles. It has 76. |
| 1 | Raccoon (game size 0.8) | 1.350 × 0.519 × 0.613 | Scale only: the game's own raccoon at the game's own size |
| 6 | Pizza: 5 of 8 slices left | 0.275 × 0.400 × 0.020 | 5 copies of the one pizza-slice asset, 45° apart |
| 5 | Donut | 0.100 × 0.100 × 0.033 | My practice from the Blender tutorial, life-size |
| 7 | Camper | 0.631 × 0.342 × 1.824 | To the top of his pompom |
| 8 | Beanie (dropped) | 0.278 × 0.291 × 0.108 | It's turned in the room, so W and D are its turned footprint. |

- The labels measure each model's vertices where it stands in the room, to the millimetre.
- The s'more, the pizza slice and the cooler are the three assets the brief asks for. The rest are extras.
- If Godot won't run, Claude's pictures of the room are in [design/a3/build/godot/](design/a3/build/godot/). [01_all_by-claude.png](design/a3/build/godot/01_all_by-claude.png) shows every label.

**Check the sizes without looking:** run these headless, from this folder.

```
godot --headless --path . --import
timeout 120 godot --headless --path . --script res://tests/a3_asset_check.gd --fixed-fps 60
timeout 120 godot --headless --path . --script res://tests/a3_asset_check.gd --fixed-fps 60 -- --mutate
```

- **On Windows:**
  - `godot` here means the console build, `Godot_v4.7.2-stable_win64_console.exe`, so the results print in the terminal.
  - `timeout` comes with Git Bash. In PowerShell or cmd, leave out `timeout 120`.
- **What each command does:**
  - The first imports.
  - The second checks the three assets against the brief: the size, the height axis, the floor, the scale, the triangles, the resting parts and the facing. It should end `PASS: 0 check(s) failed`.
  - The third breaks each asset in memory to prove the check can fail. It should end `PASS: 7 of 7 breaks caught`.
- What the check doesn't show is in [TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/c729e539c0b07f771da495921ea3eacd575c4c0f/TEST-REPORT.md#assignment-3-the-three-blender-assets).

**Rebuilding an asset in Blender:** `tools/blender/build_<asset>.py` holds every piece of code Claude ran, in order. **Don't run one directly:** each saves over its own `assets/props/<asset>.blend`. To test that one rebuilds the asset, run a copy that saves somewhere else.

### Known limitations (the Blender assets)

- **Not in the game yet.** The props are only in the asset room. The forest level has no campfire, picnic bench or tent for them yet, and the raccoon can't pick them up.
- **The s'more is tiny from the game's camera:** about 15 px from 19.2 m ([picture 02](design/a3/build/godot/02_game_by-claude.png)). I judged it fine size-wise, but whether it reads in play isn't tested.
- **What the check can't see:**
  - a part sunk into another part (a pepperoni sunk 1.7 mm into the cheese passes);
  - whether an asset looks right, reads as what it is, or suits the game.

  It also only covers the three props, not the extras.
- **Flat colours only,** as the brief asks. The crackers' texture is modelled as a groove and dots, and the round pizza's rim is a polygon of straight crusts.
- **Evidence still incomplete** (14 Oct):
  - the interface notes in BLENDER-NOTES.md are partly Claude's text;
  - my human check doesn't yet say what I saw from behind and below;
  - Blender's Scene Statistics is in my screenshots for the cooler only.
- **The camper:**
  - It's an extra, far over the props' 500-triangle limit, at 4,472.
  - It's static, with no rig or animation.
  - It's symmetric apart from the turned head, while the reference stands with its weight on one leg.
  - It has three tiny non-manifold spots, inside the head, the beanie's cuff and the pompom. They don't show.
  - In my words, I "still dont exact love how it has came out".
- **The donut** keeps its smoothing, so it has 35,144 triangles.
- **The macOS and Linux launcher** hasn't been tried on a Mac or on Linux.
- **Large files, taken out of the repo** The asset slice's four music WAVs over 25 MB and its two laugh MP3s.
  - See [Known limitations (the asset slice)](#known-limitations-the-asset-slice).
  [Game Music has been saved here](https://northeastern-my.sharepoint.com/:f:/g/personal/gangurde_a_northeastern_edu/IgAs1hom_6aoRJwhvn-RBtXfAehRAI8b3WRlDmVkZf0z6dw?e=Cqbvz0)

### The Blender assets' film
[Watch the Blender assets' explainer](https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQC3xt_YqEIIRKm1kHmIXIVgAUVl3dB4lVUKLrHAG-6cByo?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=uhHctc)

## The asset slice

Submitted at `2da6991` (7 Oct 2026).

### What the slice demonstrates

The slice is the prototype's forest clearing, with its five-task to-do list, dressed with the generated assets:
- **The raccoon, drawn with his generated poses:** idle, running, sneaking, bored (after 5 s of standing still), asleep in the hollow, and climbing. He's mirrored when he faces left.
- **A generated tree stump** (ENV-STUMP), placed in the clearing, with collision.
- **Four generated sound effects, each tied to an event:** running (a loop while Shift-running), climbing (a loop while moving on a trunk), his chitter (Space) and a laugh when a task is ticked off.
- **A seamless generated music loop:** it's muffled and quieter while paused, dips under the task laugh, and fades out when every task is done. M and N mute the music and the effects.

[TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/2da6991bb13dff8c692009967d1ea5a10738a84a/TEST-REPORT.md) shows each of these in the game, and [SOURCES.md](SOURCES.md) logs how each asset was made.

### Known limitations (the asset slice)

- **Static images:** each state is one picture, so his changes of state snap. The author found the animation "a bit blovcky".
- **No back views:** walking away from the camera still shows his front.
- **Climbing** reuses the sneak pose, turned upright.
- **No humans, so no failure state:** the slice doesn't cover being caught, and only 4 of the storyboard's 15 panels are partly covered.
- **The chitter and the task laugh** are two takes of the same laugh.
- **Contrast:** his grey fur is close to the grass in brightness (1.3 to 2.0:1), so his charcoal markings carry his shape.
- **Muted play** was only partly readable, and which moments were lost wasn't noted. The sound levels raised after the playtest haven't been re-checked by ear.
- **Large files, kept out of GitHub:** four of the original music tracks in `design/music/` are over 25 MB, and two laugh originals there are MP3s.
  - They were in the repo until 15 Oct 2026. They're no longer tracked, and `.gitignore` keeps them out, but Git's older commits still hold them.
  - They're in the course media storage: **link to add**.
  - The game doesn't load any of them: it plays the cut loops in `assets/audio/`. The source ZIP leaves them out.

[TEST-REPORT.md](https://github.com/Abhinow1997/the-noise-next-door/blob/2da6991bb13dff8c692009967d1ea5a10738a84a/TEST-REPORT.md) has the details and the next steps.

### The asset slice's film

[Watch the explainer film](https://northeastern-my.sharepoint.com/:v:/g/personal/gangurde_a_northeastern_edu/IQDAxd9bCxK_S6b1LqkoG0c7AeyrrSNWzPpb9ba5uei4V4Q?e=itjuN3&nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJTdHJlYW1XZWJBcHAiLCJyZWZlcnJhbFZpZXciOiJTaGFyZURpYWxvZy1MaW5rIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXcifX0%3D).

## Started from

This project started from **Raccoon Mischief**, the first prototype of this game, and it keeps building on it.

The prototype is a raccoon in a fenced garden with a five-task to-do list. Everything in it is built in GDScript when the game runs: the raccoon is a procedural low-poly model, and there are no image or sound files. It doesn't play the storyboard's story yet.

Two changes were made with Claude Code on 4 Oct 2026, before this repo existed:
- The launchers find Godot on any machine.
- The raccoon can be smoothed, using `smooth_loft()` in `scripts/lowpoly.gd` and the `smooth` setting in `scripts/raccoon_model.gd`. Turning `smooth` off brings back the original faceted look.

## Who made what

- **The author:** the prototype, the story, and the design decisions. The provenance notes at the end of CONCEPT.md and STORYBOARD.md list them.
- **Claude Code:** drafts and wording for the docs, the storyboard thumbnails (drawn in code), the two prototype changes above, the raccoon model in `assets/characters/` (built in Blender with Python) and the code that puts it in the game, tree climbing, the camera code and its camera panel (the camera view itself is the author's pick), the character-sheet images and pose cut-outs (`design/character/make_character_sheet.gd`), the music and sound-effect loop cuts (`design/sfx/make_sfx_loops.py`), drawing the raccoon with the generated images (`scripts/raccoon_sprite.gd`), placing the stump, wiring up the sounds, mute and pause, the automated sound check (`scripts/sound_test.gd`), level 1's campsite (`scripts/campsite.gd`) with the people's dance and hammer animations, THE PLAN, the task list on Tab, built from the author's picture (`scripts/plan_note.gd`), and this README.
- **Generative models, run by the author:**
  - Google Gemini for every image: the raccoon's style target (made before any design doc was committed), his pose images, the other character and scene references, and the ground texture;
  - Suno for the five music tracks, and ElevenLabs for all the sound effects.

  [SOURCES.md](SOURCES.md) logs every generation. Claude Code generated none of them: it cut out the poses and cut the loops.
- **Other people's work, downloaded by the author** (logged under "Third-party assets" in SOURCES.md, with the changes Claude Code made to each):
  - "Human Basic Shapes: male and female basemesh" by **Josephbburg** ([Blend Swap 72307](http://www.blendswap.com/blends/view/72307)), under [Creative Commons Attribution 3.0](https://creativecommons.org/licenses/by/3.0/). This credit is required.
  - "chubby boy" by **TiZeta** ([Blend Swap 66415](http://www.blendswap.com/blends/view/66415)), under [Creative Commons Attribution 3.0](https://creativecommons.org/licenses/by/3.0/). This credit is required.
  - "Lowpoly man" by **TiZeta** ([Blend Swap 66412](http://www.blendswap.com/blends/view/66412)), under [Creative Commons Attribution 3.0](https://creativecommons.org/licenses/by/3.0/). This credit is required. The fire keeper (added 7 Nov 2026) is a second copy of it, wearing a recoloured copy of its texture (changed by Claude Code; see SOURCES.md, the particle effects).
  - "Simple girl" by **TiZeta** ([Blend Swap 66413](http://www.blendswap.com/blends/view/66413)), under [Creative Commons Attribution 3.0](https://creativecommons.org/licenses/by/3.0/). This credit is required.
  - The Patrick Hand font by Patrick Wagesreiter, under the SIL Open Font License 1.1 (`assets/fonts/PatrickHand-OFL.txt`).
  - "Tent" by SSimpossible ([Blend Swap 5010](http://www.blendswap.com/blends/view/5010)), CC0.
  - "Table with laptop, radio and documents" ([Blend Swap 92671](http://www.blendswap.com/blends/view/92671)), CC0 but marked fan art: not for commercial use.

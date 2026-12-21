# NotebookLM video: The Noise Next Door, the game in general

## Sources to upload (from the repo)
1. `README.md`: what the game is, how to run it, the controls.
2. `GDD.md`: version 2.0, the whole design, labelled.
3. `git show a8:pitch/PROJECT-BRIEF.md > pitch-brief.md`: the A8 pitch's will-exist list and its "out" list.
4. `CHANGE-BRIEF.md`: §8 is the finished game's contents, §9 every assignment's piece, §10 the pitch ledger.
5. `SOURCES.md`: where the music, sounds and art came from.
6. Optional pictures: frames from `C:\Users\Dotbix\Work\Gamedev\film-takes\final-d54d16a\`. Film 1's MP4, once
   built, is the best clip.

Upload nothing from `assets/props/camping_pack/` (licensed for local use only).

## The main details to cover
- **What it is:** a 3D stealth-comedy game in Godot 4.7.2 with a funky low-poly look. You play the pest: a raccoon
  woken by a noisy camp party next door, who sets out to wreck it.
- **The goal:** each level's TO DO list, a notebook page of pranks.
  - **Level 1, the forest and the camp.** The tutorial runs from his hollow in the tree, the moth guiding him. Then
    come eight camp tasks: marshmallows, the music, pizza, the cooler, the mallet, the tent, the trip line and the
    scare. The cake party follows, with the bear bag dropped on the birthday girl's head as the finale. "RUN!", a
    chase down a gully, a roll to the road, a car's near miss, and "To be continued: next, the city".
  - **Level 2, the city.** Cross the highway, by its gaps or the culvert. The town's six tasks: the diner's
    dumpster, the pie, the cook's donut, the dominoes, the two dogs shut in their yards, the shopping cart. Then the
    dogcatcher's four-round fight.
  - **The ending.** The van at his tree, the beanie given back, a wave, "The End?".
- **Success and getting caught** (the professor's A8 question):
  - Success is every task ticked; the last one ends the level. There's no score and no game-over screen.
  - Caught by a camper or a town person, he's shooed off and drops what he holds, and keeps playing.
  - A car knocks him back a lane. Dogs snap, and he bolts.
  - Netted three times by the catcher, he goes into the carrier, and the fight starts again.
- **How the campers think:** the occupancy map (A9). The campers share one belief of where he might be. A noise
  sends one man to check while the others only look from where they stand; F3 shows the map as heat.
- **Every assignment, in one build:**
  - A2: music and sounds;
  - A3: Blender props (the s'more, the pizza, the cooler);
  - A5: the vision-cone shader;
  - A6: the leaf and smoke particles;
  - A7: the raccoon's rig and jump, and the moth's sprite flutter;
  - A8: the pitch;
  - A9: the occupancy map;
  - A10: the save and settings, keyboard focus, the Windows export.
- **It saves:** the level reached, written at Level 1's card. Continue opens the city after a restart.
- **Where it went against the pitch:**
  - the third level, the block, was never built;
  - three dogs became two;
  - the dogcatcher became the camper in a uniform.
- **Exported:** a Windows Desktop build (export-ready, hashes in `design/a10/export/SHA256.txt`).

## Honesty
- Built and tested is not the same as fun. Whether it's fun is the author's call.
- A NotebookLM overview is generated speech: say so where it's posted.
- Assignment 10 still asks for Film 2 (the GDD walked against the build). This general video doesn't replace it
  unless the course accepts it; that's your call. `FILM2-NOTEBOOKLM.md` has Film 2's brief.

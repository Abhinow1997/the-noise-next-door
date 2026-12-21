# Game Design Document: The Noise Next Door

`the-noise-next-door` · CSYE 7270 · Version 2.0, 20 Dec 2026 · [Change log](GDD-CHANGELOG.md)

## How to read this version: the status labels

Every feature, mechanic, task, character and system below carries a label in square brackets:

| Label | What it means |
|---|---|
| **proposed** | Designed, not built. |
| **implemented** | In the game's code now, with no passing automated test that checks it. Where its only test fails, that test is named. |
| **tested** | A passing automated test checks it. The test is named. |
| **human decision pending** | Open for me: a choice still to make, or a judgment only a person can give (fun, feel, whether something reads in play). |

- **Where the labels come from:** they follow the evidence rules of Walker's reusable prompt `prompts/zelda-gdd.md` (pinned at `a596b23`). What I designed, what's built and what's been checked are kept apart.
  - My text from 1.0 and 1.1 stays as I wrote it: it's the design.
  - Where the game turned out differently, an **As built (2.0)** line under my text says what the game does now.
- **What "tested" rests on:** the whole test list, run headless with `bash scripts/run-test.sh` on 20 Dec 2026:
  - on the game's baseline, `e1f8713` (`HANDOFF.md`, run 2; each result in `logs/whole-list.txt`);
  - with the save and front-door tests from runs 4 and 5 (`d54d16a`).
- **What "tested" doesn't mean:** a passing test checks the code, not the play. It says nothing about whether the game is fun, fair or readable. No playtest result is recorded in this document.
- **Tests failing at that run,** named where they come up:
  - `test_pause_menu.gd`: 9 of 26 checks failed;
  - `test_home.gd`: 8 of 18;
  - `test_chair_drag.gd`: 1 of 33;
  - `test_cake_finale.gd`: 1 of 33 at 30 fps only (it passes at 60 and 144 fps);
  - `cost_effects.gd`: its smoke check, failing since 22 Nov 2026.

## 1. Name of the game

**The Noise Next Door**

*A raccoon just wants a quiet night in his tree. Then a party starts right underneath it.*

## 2. Concept

### What the game is

The Noise Next Door is a story-driven slapstick comedy puzzle game. You play a raccoon who is forced to deal with the humans around him and complete specific tasks in a human world that is alien to him.

The world is semi-open. It isn't a completely open world, but the player can move freely across it and interact with the things around him. The game isn't too serious: it mixes realism with slapstick comedy.

**As built (2.0):** two levels, each free to roam within its own edges, each with its own task list. **[tested]** `test_city_ground.gd` (every area of the town reached on foot, and its edges hold him), `--camp-test`. Whether the mix of realism and slapstick lands is **[human decision pending]**.

### Theme

The story is about the disturbance humans cause in a raccoon's life. It is centred on him, and on how the humans around him affect him. They don't mean any harm, but just by being there they change life for the wildlife around them. That is the essence of the story.

### At a glance

| | | Status (2.0) |
|---|---|---|
| **Genre** | Slapstick comedy puzzle game, story-driven | Whether it plays as one: **[human decision pending]** |
| **World** | Semi-open: free movement and interaction. The areas are connected into one world, but not all of it is open to the player at once | **[implemented]** as two levels, not one connected world. Level 2 is built in place of Level 1, in its own coordinates (`main.gd`), and the way between them is the card and Continue |
| **Tone** | A mix of realism and slapstick comedy | **[human decision pending]** |
| **Inspirations** | Overcooked, Stray, Cuphead, Untitled Goose Game | What I'm taking from each: **[human decision pending]** |
| **Target player** | Casual PC gamers | Not checked with any player: **[human decision pending]** |
| **Platform** | PC. Keyboard for now; controller support on PC is proposed | Keyboard and mouse: **[tested]** `test_front_door.gd` (the menus by the keyboard alone). The Windows Desktop export: **[implemented]** (run 6, exported and run headless; a windowed play of the exported build is mine). Controller: **[proposed]** |

## 3. Game flow

1. **Title screen and main menu.**
   - **As built (2.0):** the title over his tree at night, with Continue, New Game, Settings and Quit. It works by the keyboard alone, with focus and accessible names. **[tested]** `--title-test`, `test_front_door.gd`.
2. **Intro.** The party's bass shakes the raccoon awake in his tree, and he peeks out at the party below.
   - **As built (2.0):** New Game glides the camera to his hollow, and F wakes him into the leap out. The tutorial's first task, "Sniff out the racket next door" (hint "Follow the music's waves."), leads him to the camp, the moth guiding him. **[tested]** `--tutorial-test`, `--waves-test`, `test_moth_guide.gd`.
   - The bass shaking him awake and the peek out: not checked for 2.0, **[implemented]** at most.
3. **Level 1, the campsite.** He works through the campsite's tasks.
   - **As built (2.0):** the tutorial, then the camp's eight tasks (7.4). The cake's party comes once they're done, and the bear bag dropped on her head is the finale's task. Then a cutscene, and "RUN!". **[tested]** `--tutorial-test`, `--tasks-test`, `--bearbag-test`, `test_cake_finale.gd` (60 and 144 fps; one chase check fails at 30 fps).
4. **The chase to the city.** Finishing the tasks gets the partiers fed up, and they go after him. Wearing the red beanie, he runs frantically through the forest toward the city, past a busy highway. Once he's past it there's no going back: the campsite closes behind him, and the only way to go is straight ahead into the city. The chase and the highway play as a cutscene.
   - **As built (2.0):** not a cutscene. He runs on his own to the run's mouth, and from there the chase is his to play:
     - the fenced lane, then a gully falling downhill, and a rock squeeze he sneaks under while the men climb over it;
     - at the gully's bend he rolls, out of the player's hands, down the bank to a road, where a car just misses him;
     - the card, "To be continued" and "Next: the city", and the game saves.
   - **[tested]** `test_chase_lane.gd`, `test_cake_finale.gd` (60 and 144 fps).
   - The busy highway is crossed in Level 2, by the player. No going back: on the verge, the bank stops him. **[tested]** `test_city_ground.gd`.
5. **Level 2, the city.** Control comes back when he arrives lost in the suburbs, at the start of the city, and a new set of tasks begins. When the dogs' barking brings the animal-control van, he moves on into the block. The city stays open from here on.
   - **As built (2.0):**
     - he opens on the verge where the roll left him, crosses the highway in its gaps or under it by the culvert, and arrives in the town (7.4);
     - the van comes once all the town's tasks are done, in any order, not at the dogs' barking;
     - the camper himself, as the catcher, fights him in four rounds;
     - won, the catcher drives off and leaves the east gate open, and walking out of it, he's netted round the corner. There's no block to move on to.
   - **[tested]** `test_city_ground.gd`, `test_highway.gd`, `test_culvert.gd`, `test_arrival.gd`, `test_van.gd`, `test_fight.gd`, `test_trap.gd`.
6. **Level 3, the block.** The last set of tasks, in the second part of the city.
   - **As built (2.0):** never built. The game ends in Level 2's finale. **[proposed]**
   - Whether it's dropped for good, and why: mine to write (CHANGE-BRIEF.md, the pitch ledger). **[human decision pending]**
7. **Ending.** He's caught, the camper drives him home, and the epilogue starts the next party.
   - **As built (2.0):**
     - caught at the open gate, he's shut in a carrier, and the screen fades to his tree: the van parked there, the ride home not shown;
     - the camper opens the carrier and looks at the beanie photo on his phone;
     - the raccoon gives him his beanie back, and the camper puts it on and waves as he goes up into his hollow;
     - the camper carries the carrier off and drives away, then "The End?", then the title.
   - **[implemented]** Its test, `test_home.gd`, fails 8 of 18. Among the failures: the carrier's door, the phone's hand, the beanie given back, his way up to the hollow, the van away and the fade to the title. Caught at the gate: **[tested]** `test_trap.gd`.
   - The epilogue's next party: not built. **[proposed]**

**Saving.** The game has save states. The player can't select a stage: the levels are played in order.

- **As built (2.0):** one save, the level he's reached, written as Level 1's card shows. Continue on the title opens Level 2. The music and effects volumes and full screen are saved too, in their own file. Both are under Assignment 10's save rules (CHANGE-BRIEF.md, section 3):
  - the version read first;
  - a corrupt or newer file warned about and never lost;
  - every write made whole through a temp file.
- **[tested]** `test_save_rules.gd` (26 checks), `test_city_ground.gd` (Continue with and without a save), `--title-test`.
- No stage select: **[implemented]**. After the ending the save stays at Level 2.

## 4. Game elements and assets

*Drafted by Claude Code at my request, from what's already in the repo; brought up to the game as it stands, with the status labels, in 2.0.*

Each element carries a status label (see the top of this document). [STORYBOARD.md](STORYBOARD.md) lists the asset IDs each scene needs (CHAR-, NPC-, PROP-, ENV-, UI-, SFX- and MUS-).

<img src="design/a3/build/godot/01_all_by-claude.png" width="640" alt="The 3D assets made for Assignment 3 at game size: the raccoon, the camper, a cooler, a dropped red beanie, a s'more, pizza slices and a donut, each labelled with its size">

*In-engine capture (the asset room, Assignment 3, Oct 2026): the 3D assets made then, at game size. Several have moved on since.*

### Characters

| Element | Status | Where it comes from |
|---|---|---|
| **The raccoon:** a rigged 3D model, with 21 clips now: the seven from 1.0 (idle, walk, run, sneak, bored, sleep, climb), the jump and its landing, and others such as his roll, `sniff`, `rub_paws`, `straighten`, `give`, `cart_push` and `ride` | **[tested]** `test_raccoon_rig.gd` (111 checks), `jump_pins.gd`, `test_jump_states.gd`, `test_jump_edges.gd` | [assets/characters/raccoon_v2.glb](assets/characters/raccoon_v2.glb), built in Blender |
| The raccoon's generated poses (idle, running, sneak, bored, asleep) | **[implemented]** as a fallback (`raccoon_sprite.gd`); the rig is what plays | [assets/characters/raccoon/](assets/characters/raccoon/), cut out of my Gemini images (generated) |
| **The camper:** the chubby boy's rig, with his own clips. Since 19 Dec he's also the catcher in Level 2, in a khaki uniform and cap, with a net | **[tested]** `--camp-test`, `test_cake_finale.gd` (60, 144 fps), `test_van.gd`, `test_fight.gd`. Whether his look is final: **[human decision pending]** (1.1 had it still in progress) | `assets/characters/chubby_boy.glb`, built in Blender. The static `camper.glb` of 1.0 isn't the one that plays |
| The camp's other three: the low-poly man, the fire keeper and the girl | **[tested]** `--camp-test`, `test_camp_leads.gd`, `test_keeper_logs.gd` | Blender rigs, `assets/characters/` |
| The town dogs: two now, the sausage dog and the tiny dog | **[tested]** `test_dog_rigs.gd`, `test_dog_clips.gd`, `test_dogs.gd` | Built in Blender by `tools/blender/build_dogs.py`. Nothing downloaded |
| The big shaggy dog | Taken out on 19 Dec ("remove the big dog"). Its rig is still built and checked (`test_dog_rigs.gd`) but nothing in the game uses it | `dog_big.glb` |
| The animal-control officer | Became the camper as the catcher (above). The male human's officer rig is unused, still checked by `test_human_officer.gd` | `human_officer.glb` |
| The diner's cook (the low-poly man in cook's whites) and the patio's customer (the girl's rig, with her phone) | **[tested]** `test_dumpster.gd`, `test_donut.gd`, `test_pie.gd` | Blender rigs, dressed by `cook_wear.gd` |
| The neighbours: figures at the lit windows | **[tested]** `test_windows.gd` | Drawn in code |
| The moth that guides him | **[tested]** `test_moth_flutter.gd`, `test_moths_state.gd`, `test_moth_guide.gd`, `test_city_moth.gd` | A sprite sheet from my generated image (`tools/make_moth_sheet.gd`) |

### Props

| Level | Prop | Status |
|---|---|---|
| **1, the campsite** | The cooler and its fish | **[tested]** `test_cooler_table.gd`, `--tasks-test`, `a3_asset_check.gd` |
| | The backpack and the marshmallows | **[tested]** `--tasks-test`, `--tutorial-test` |
| | The speaker on its stump | **[tested]** `test_speaker_stump.gd`, `--tasks-test` |
| | The tents | **[tested]** `--tent-test` |
| | The campfire and its smoke | **[tested]** `--fire-test`, `--smoke-test`. One smoke check in `cost_effects.gd` fails |
| | The pizza table (the A3 pizza slice) | **[tested]** `test_pizza_task.gd` |
| | The mallet, the crate's rope, the keeper's box and logs | **[tested]** `test_mallet_stream.gd`, `test_trip_line.gd`, `test_box_scare.gd`, `test_keeper_logs.gd` |
| | The bear bag and the girl's chair | **[tested]** `--bearbag-test`. The chair's drag test, `test_chair_drag.gd`, fails 1 of 33 |
| | The cake and the red beanie | **[tested]** `test_cake_finale.gd` (60, 144 fps) |
| | The string lights | **[implemented]** (`campsite.gd`) |
| | The thermos, the sock, the grill and the teal station wagon | **[proposed]**: not in the game |
| | The camping pack's models (GGiedrius) | **[implemented]**, on disk only; the game and its tests work without them |
| **2, the city** | The diner's dumpster and its trash bags | **[tested]** `test_dumpster.gd` |
| | The patio's tables and chairs, and the pie | **[tested]** `test_pie.gd` |
| | The cook's bucket, the crate and the donut | **[tested]** `test_donut.gd` |
| | The five wheelie bins | **[tested]** `test_dominoes.gd` |
| | Lots 1 and 2's gates | **[tested]** `test_dog_trap.gd` |
| | The shopping cart, the parked cars and the trolley bay | **[tested]** `test_cart.gd` |
| | Traffic: cars and trucks | **[tested]** `test_highway.gd` |
| | The culvert, its grate and the kerb drain (1.0's "storm drain") | **[tested]** `test_culvert.gd` |
| | The lampposts and the posters | **[tested]** `test_fame.gd`, `test_light.gd` |
| | The animal-control van and the carrier | **[tested]** `test_van.gd`, `test_trap.gd` |
| | The raccoon-proof bin and the birdbath, as props | **[tested]** `test_lot_bin.gd`. Their tasks were taken out (7.4) |
| | The porch's motion-sensor light | Taken out with the bin's task |
| **3, the block** | The block-party grill, sausages and burgers, the snack table, bunting | **[proposed]**: Level 3 isn't built |
| | The carrier and the marshmallow trap | The carrier is Level 2's (above). The marshmallow trail was built and turned down for the open gate's surprise |

1.0 noted a trash bin, its lid, cans and a garden gnome built for the prototype's own forest to-do list. That list is gone: the tutorial and the camp's tasks replaced it. The gnome still stands in the forest. **[implemented]** Whether the trash bin and cans still stand wasn't checked for 2.0.

### Environments

| Environment | Status |
|---|---|
| **The forest and campsite:** pines, round broadleaf trees and birches, bushes, rocks, mushrooms, fallen leaves, a dirt path, a stream with a plank bridge, a log cabin, a bench, and the home pine with its hollow | **[implemented]**, built in code ([scripts/forest.gd](scripts/forest.gd)) to match my reference image the-forest.jpg. The party set-up is built and **[tested]** (`--camp-test`). Only his tree and the bear bag's are his to climb: **[tested]** `test_climb_trees.gd` |
| **The downhill run:** the fenced lane, the gully, the rock squeeze, the bank and the road | **[tested]** `test_chase_lane.gd` |
| **The city:** the suburbs, the diner and its back alley, streets and backyards | **[tested]** `test_city_ground.gd`: the highway, the town fence, the diner, four houses and their yards, the back lane, the car park and the pocket park. The diner, the houses and the tree crowns have their look (**[tested]** `test_diner_look.gd`, `test_house_look.gd`, `test_tree_crowns.gd`). The rest is in grey: its look is **[proposed]** |
| **The block:** the block-party street, with its houses and bunting | **[proposed]** |
| **The ending at his tree** | **[implemented]**: `test_home.gd` fails 8 of 18 |

### UI

| Element | Status |
|---|---|
| Title screen and main menu | **[tested]** `--title-test`, `test_front_door.gd` |
| To-do list | **[tested]** `--plan-test`, `--tutorial-test`, `test_arrival.gd` (the city's page). The TO DO page is on Tab |
| Controls hint along the bottom of the screen | Taken out on 24 Oct 2026. Key prompts by the things that need them show instead: **[tested]** `test_city_ground.gd` (the squeezes' Ctrl), `test_fight.gd` (the fight's keys) |
| Pause (Esc), and music and effects mutes (M, N) | Esc's pause page, opened and closed by the keyboard, and Quit to title: **[tested]** `test_front_door.gd`. M and N: **[tested]** `--sound-test`, `test_city_music.gd`. The page's volumes, full screen and keys' page: **[implemented]**, as `test_pause_menu.gd` fails 9 of 26 |
| Save states | **[tested]** `test_save_rules.gd` |
| Camera panel | Now on V (Tab is the TO DO page). A development tool for setting the camera, not part of the game. **[implemented]** |
| Every word in Patrick Hand, the game's one font | **[tested]** `test_fonts.gd` |
| The cards: "To be continued" / "Next: the city", and "The End?" | Level 1's card: **[tested]** `test_cake_finale.gd` (60, 144 fps). "The End?": **[implemented]**, as `test_home.gd` fails |

**Audio:** see section 9.

## 5. Main character

The raccoon is the only main character. Everyone else is an NPC, and the camper is one of the main NPCs.

### The raccoon (the player character)

- **Name:** none. He's just a raccoon.
- **Personality:**
  - He lives alone in a hole in an old tree by the campsite, and he loves three things: quiet, naps and snacks.
  - He's curious, sneaky and greedy, but never mean.
  - Around humans he's scared and curious at the same time. When he's caught he's more embarrassed than scared, and a minute later he's back at it.
  - Whether this personality comes across in play: **[human decision pending]**.
- **Look:** a low-poly, blue-grey raccoon with a dark mask, a cream face and a ringed tail, following [design/reference/the-raccon.jpg](design/reference/the-raccon.jpg). **[tested]** `test_raccoon_rig.gd` (his rig and clips; how he looks is for my eyes).
- **Home:** a hollow high in a big pine at the edge of the campsite, where he sleeps curled on a nest of leaves. **[tested]** `--sound-test` (his nap), `test_jump_states.gd`.
- **The red beanie:** he swipes it from the camper at the end of level 1 and wears it for the rest of the game.
  - **As built (2.0):** it flies off the camper's head as he stumbles with the cake, and the raccoon fetches it and wears it. Caught, he keeps it. He wears it all through Level 2. **[tested]** `test_cake_finale.gd` (60, 144 fps), `test_city_ground.gd`.
  - At the end he gives it back to the camper: **[implemented]**, as `test_home.gd` fails.

### The NPCs

| NPC | Where | What they do in the story | Status (2.0) |
|---|---|---|---|
| **The camper** (main NPC) | Level 1, Level 2's finale and the ending | Wears the red beanie and catches the raccoon at the party. At the end he's the one who drives him home. His look is still being worked out in Blender; the red beanie is fixed. | In Level 1 he's one of the four campers, and the cake falls on his face as the bear bag lands on the girl's head: **[tested]** `--camp-test`, `--bearbag-test`. In Level 2 he comes back as the catcher (below). At the end the beanie's given back to him: **[implemented]** (`test_home.gd` fails) |
| **The partiers** | Level 1 | Dance, roast marshmallows and react to the pranks, then chase him out of the forest. | The camp's four: the camper, the low-poly man, the fire keeper and the girl. They see by cones, hear noises and search by the occupancy map (7.2), and chase him down the run. **[tested]** `--camp-test`, `--cones-test`, `test_camp_leads.gd`, `test_chase_lane.gd` |
| **The neighbours** | Levels 2 and 3 | Snap photos of the masked bandit in the beanie from their windows. | In Level 2, from windows that a loud noise lights up; every three photos put up a poster. **[tested]** `test_windows.gd`, `test_fame.gd` |
| **The three town dogs** | Level 2 | A sausage dog, a big shaggy dog and a tiny apricot dog. They chase him, never bite, and get fooled by his false trail. | Two dogs, the sausage dog by his scent and the tiny dog by its eyes. A catch is a snap, and he bolts. The false trail became shutting each dog in a yard (7.4). **[tested]** `test_dogs.gd`, `test_dog_trap.gd` |
| **The animal-control officer** | Levels 2 and 3 | Turns up because of the dogs' barking, watches him, and springs the marshmallow trap at the block party. | The camper himself, as the catcher, once the town's tasks are done. Four rounds with his net, then the open gate. **[tested]** `test_van.gd`, `test_hunt.gd`, `test_fight.gd`, `test_caught.gd`, `test_trap.gd` |
| **The cook and the customer** (new in 2.0's list) | Level 2, the diner | The cook's trash runs and coffee break; the customer eats and scrolls her phone on the patio. | **[tested]** `test_dumpster.gd`, `test_donut.gd`, `test_pie.gd`, `test_take_back.gd` |

## 6. Story

The story follows the storyboard ([STORYBOARD.md](STORYBOARD.md), draft v6). There's no dialogue: every beat comes across through what the player does and how people react.

- **Opening: woken up.** Bass from a party shakes the raccoon awake in his tree hole. He peeks out: the party is in full swing right under his tree, and the grill smells amazing.
  - **As built (2.0):** the tutorial from his hollow to the camp. **[tested]** `--tutorial-test`. The grill isn't in the game.
- **Level 1: the campsite party.** He slides down into the campsite and a to-do list of optional pranks appears. Cutting the music works, but in the quiet the party hears him, and the camper catches him with the marshmallows. He bolts, the partiers chase him out of the forest, and he swipes the camper's red beanie on the way.
  - **As built (2.0):**
    - the tutorial has him take a marshmallow, caught with it, and "Runnn!": **[tested]** `--tutorial-test`;
    - with the music off, the camp hears him: **[tested]** `--tasks-test`;
    - the camp's eight tasks, then the bear bag on the girl's head, the camper's face in the cake, the beanie, and "RUN!": **[tested]** `--bearbag-test`, `test_cake_finale.gd` (60, 144 fps).
- **Level 2: the city (the back alley).** He comes out lost in the suburbs at the edge of town. It's even louder than the party, but there's trash everywhere. He raids the diner's dumpster and its raccoon-proof bins while the neighbours start snapping photos of the masked bandit in the beanie. Three dogs chase him; he leaves them barking up the wrong tree, but the barking brings animal control.
  - **As built (2.0):**
    - he arrives on the kerb strip, sniffs the town's smell and rubs his paws: **[tested]** `test_arrival.gd`;
    - the dumpster: **[tested]** `test_dumpster.gd`. The raccoon-proof bin isn't a task (7.4);
    - the photos and posters: **[tested]** `test_windows.gd`, `test_fame.gd`;
    - two dogs, each shut in a yard: **[tested]** `test_dog_trap.gd`;
    - animal control comes once all the town's tasks are done, not at the barking: **[tested]** `test_van.gd`.
- **Level 3: the block (the block party).** His biggest heist is the block party barbecue. Animal control has been watching, and a trail of marshmallows finally catches him.
  - **As built (2.0):** no block and no barbecue: **[proposed]**. The catch is at Level 2's open gate, in the carrier, with no marshmallows: **[tested]** `test_trap.gd`.
- **Ending: the ride home.** The camper recognises his own beanie in the photos going round. He's the only one who knows where the raccoon lives, so he drives him home and lets him keep the beanie. The forest is quiet at last.
  - **As built (2.0):** the ride isn't shown: it fades in on the van at his tree, the beanie photo on the camper's phone. The raccoon gives the beanie back. **[implemented]**, as `test_home.gd` fails.
  - Whether the camper recognising his beanie reads without words: **[human decision pending]**.
- **Epilogue: here we go again.** A new party starts up below his tree. He pulls on the beanie and rubs his paws together. The End?
  - **As built (2.0):** no new party. The camera settles on him asleep, and "The End?", then the title. **[implemented]** (`test_home.gd` fails, the fade to the title among its failures). The new party and the paw rub: **[proposed]**.

## 7. Gameplay

### 7.1 Goal

The player moves forward through the game by completing a set of tasks in each stage of the world. Each stage has its own defined tasks, and they update in the game depending on how the raccoon interacts with the world. (For now, tasks that update are a rough idea to implement, without a worked example yet.)

In the city he's lost, and all he wants is: first survival,food second,curiosity third and underneath it all, to get home.

- **As built (2.0):** each level has its own TO DO list, and its tasks are done in any order. **[tested]** `--tasks-test`, `test_arrival.gd`, `test_van.gd`.
- **Tasks that update:** a task can come back to the list once it's undone, as the tent pitched again (`camp_tasks.gd`), and a task caught mid-job is still to do. **[implemented]** Whether that's the idea I meant, or there should be more: **[human decision pending]**.
- Whether the city's goals (survival, food, curiosity, home) come across in play: **[human decision pending]**.

### 7.2 Game mechanics

**What the player does**

| Action | Keyboard | What it does | Status (2.0) |
|---|---|---|---|
| Move | WASD or the arrow keys | Walks him around the world. | **[tested]** `test_city_ground.gd`, `test_climb_trees.gd` (walked through real input) |
| Run | Shift | Faster than walking. | **[tested]** `--sound-test` |
| Sneak | Ctrl or C | Slower and lower. | **[tested]** `--camp-test` (sneaking, unseen), `test_city_ground.gd` (through the squeezes) |
| Jump (added in 2.0's table) | F | Jumps, and hops up onto low things. | **[tested]** `test_jump_states.gd`, `jump_pins.gd`, `test_jump_edges.gd` |
| Climb | Walk into a tree | Climbs any tree. W and S go up and down, A and D go round the trunk, and E lets go. | **[tested]** `test_climb_trees.gd`. As built: only his own tree and the bear bag's in Level 1, and the park's oak and maple in Level 2 |
| Grab, carry, drop | E or a click | Picks things up in his mouth, carries them and drops them. | **[tested]** `--tasks-test` |
| Hold to interact | Hold E | Slow jobs that take a held press, like unzipping a backpack tooth by tooth. | **[tested]** `--tasks-test` |
| Drag | Hold E on something heavy, then walk | Pulls things along behind him, like the speaker's cord. | **[tested]** `test_box_scare.gd` (the keeper's box). As built: no speaker's cord (the speaker's shoved off its stump); the girl's chair's drag test, `test_chair_drag.gd`, fails 1 of 33 |
| Chitter | Space | His laugh. | **[tested]** `--sound-test`, `test_camp_leads.gd` (a laugh as a lure) |
| Nap | Sneak into the den and stay still | He curls up and sleeps in his tree. | **[tested]** `--sound-test` |
| TO DO list (added in 2.0's table) | Tab | Shows the TO DO page. | **[tested]** `--tutorial-test`, `--plan-test` |
| Zoom | Mouse wheel | Zooms the camera in and out. | **[implemented]** |

E is the one action key, to keep the game from getting complicated with too many actions: it grabs, drops, interacts, drags and lets go of a tree. Freezing in place when someone looks his way is not part of the game.

- **As built (2.0):** E is still the one action key. **[implemented]** F jumps and hops in and out of the shopping cart, and the catcher's fight asks for Shift, F and Ctrl (7.4).

**How the NPCs notice him**

It's a combination of coming into an NPC's sight and making noise, which triggers a search stage. If they find him, the people try to shoo him away and the dogs chase him away (see 7.5).

- **As built (2.0):**
  - at the camp, each camper's sight is a cone on the ground, and their hearing reaches the map below: **[tested]** `--cones-test`, `--cone-shader-test`, `--camp-test`;
  - in the town, its people see by the same cones and hear, but share no map: **[tested]** `test_dumpster.gd`, `test_pie.gd`;
  - the dogs each find him by their own sense, and a catch is a snap and a bolt: **[tested]** `test_dogs.gd`.

**The search stage** (since 12 Dec 2026, at the campsite; CHANGE-BRIEF.md has the detail)

All of it is checked by `test_occupancy_map.gd` (the map alone, 20 checks), `test_camp_leads.gd` (the camp's map, its leads and F3; 105 checks without the camping pack, 106 with it).

- **What they believe:** the campers share a map of where he might be, a grid over the camp. What they can see is wiped off it, the rest spreads to where he could have gone, and a noise they hear puts the chance back where it came from. It's an occupancy map, the technique Damián Isla built the stealth game Third Eye Crime around (Isla 2013). **[tested]**
- **One man to each noise:** every noise they hear is a lead, and one man is sent to each: the free man with the shortest walk. The others turn and look from where they stand. The girl is never sent. **[tested]**
- **The man sent** walks up to the noise, or peers into the bush or the box it came from, looks about for 3 s toward where he could have slipped to, and goes back. **[tested]**
- **So a noise is a lure:** one laugh pulls one man to one spot, and a second laugh somewhere else pulls a second man. He can split them up and draw the keeper off the fire. Laughing from hiding brings a man only to peer in, and his footfalls lead one on. **[tested]** (the keeper lured off the fire, two laughs splitting two men). Whether a lure reads as one in play: **[human decision pending]**.
- **After a lost chase,** each chaser scratches his head, then takes one look at a different place he might be, within 4 m, on his way back, if there's one that near. **[tested]**
- **Seen,** it's a fright as before, and the chase takes over. **[tested]**
- **F3** shows the map in play, for debugging. **[tested]**

In the city, whenever a neighbour sees him, they snap a photo. It's a consequence of being seen, not a task, and it builds his fame as the masked bandit in the beanie. That fame is how the camper finds him at the end.

- **As built (2.0):** the lit windows and the patio's customer snap him; every three photos put a poster of the beanie photo on a lamppost. **[tested]** `test_windows.gd`, `test_fame.gd`.
- The same photo on the camper's phone at the end: **[implemented]** (`test_home.gd` fails).

### 7.3 Abilities and power-ups

There are no power-ups. He has the same abilities from start to finish (see 7.2), and the red beanie is part of the story, not a power-up.

- **As built (2.0):** no power-ups. **[implemented]**
- In Level 1's chase the beanie does one thing: holding it, he can go over the gully's lip, and without it he's stopped there. **[tested]** `test_chase_lane.gd`.

### 7.4 Levels and challenges

The game has three levels. The world is interconnected: it isn't all open at once, but the game connects the areas for the player. The city is divided into two parts, the city and the block.

**As built (2.0):** two levels and an ending. The block isn't built (**[proposed]**). The levels are separate scenes: the card and the save connect them.

Completing a level's defined tasks unlocks the world to the next stage, and the change in how the NPCs behave in that stage triggers it:
- **Campsite to city:** finishing the tasks gets the partiers fed up, and their chase is what opens the way to the city. It plays as a cutscene: he runs through the forest and past a busy highway. Once he's past it, the campsite is closed and the only way is straight ahead.
  - **As built (2.0):** the tasks bring the cake's party; the bear bag on her head starts the chase; the chase and the roll end at the card, and Continue opens the city. Only the cutscene into the chase and the roll are out of the player's hands. **[tested]** `test_chase_lane.gd`, `test_cake_finale.gd` (60, 144 fps), `test_city_ground.gd`.
- **City to block:** the dogs' barking brings the animal-control van, and that sends him on into the block. The city stays open.
  - **As built (2.0):** the van comes once the town's tasks are all done, and the level ends in the catcher's fight and the open gate. **[tested]** `test_van.gd`, `test_fight.gd`, `test_trap.gd`.

| Level | Area | What it's for | Status (2.0) |
|---|---|---|---|
| **1** | The campsite | The intro level. Here the player learns the game and its mechanics, and meets its theme. The raccoon drives everything: we get into the head of a curious little raccoon and give him specific tasks. He has to deal with the humans, scared but curious. The campsite offers him easy food, and he's disturbed by, and curious about, the other things he sees around it, like a cooler and a music system. | **[tested]** (its tests in the table below). Whether it teaches the game well: **[human decision pending]** |
| **2** | The city | It starts in the suburbs, at the start of the city, where he arrives lost. It builds on the first level, with more complicated puzzles and tasks in a new environment. There are more NPCs who get in the player's way, a new level of puzzle complexity, and new characters who live in the city. It also moves the story on. | **[tested]** (below). Whether its puzzles feel more complex: **[human decision pending]** |
| **3** | The block | The second part of the city. | **[proposed]** |

**Level 1 tasks: the campsite**

| Task (1.0's design) | What the player does | In the game (2.0) | Status |
|---|---|---|---|
| Steal the marshmallows | Unzips the backpack tooth by tooth (hold E) while the camper roasts marshmallows with his back turned. | "Free the marshmallows from backpack jail" | **[tested]** `--tasks-test`, `--tutorial-test` |
| Spill the cocoa | Loosens the thermos lid so the camper spills his cocoa at cocoa time. | Not built | **[proposed]** |
| A sock for a marshmallow | Swaps a marshmallow for a sock before it's roasted. | Not built | **[proposed]** |
| Music off | Pulls the speaker's plug out in his teeth and drags the cord away (hold E). | "Cancel the party's terrible playlist": he shoves the speaker off its stump | **[tested]** `--tasks-test`, `test_speaker_stump.gd` |
| Collapse the tent | Brings the tent down at bedtime. | "Turn a tent into a pancake": either tent | **[tested]** `--tent-test` |
| Raid the cooler | Gets into the cooler and takes what's inside. | "Go ice fishing in the cooler" | **[tested]** `test_cooler_table.gd`, `--tasks-test` |
| Added since 1.0 | — | "Sniff out the racket next door" (the tutorial's first) | **[tested]** `--tutorial-test`, `--waves-test` |
| | | "Snatch a pizza slice, act natural" | **[tested]** `test_pizza_task.gd` |
| | | "Send the hammer for a swim" | **[tested]** `test_mallet_stream.gd` |
| | | "Introduce a camper to the ground" (the crate's rope) | **[tested]** `test_trip_line.gd` |
| | | "A box full of scares" (the keeper's box) | **[tested]** `test_box_scare.gd` |
| | | "Crown her with the bear bag" (the finale's) | **[tested]** `--bearbag-test`, `test_cake_finale.gd` (60, 144 fps) |

**As built (2.0):** the cake's party comes once all eight are done, in any order. **[tested]** `test_cake_finale.gd` (60, 144 fps).

**Level 2 tasks: the city**

Some of these are required to unlock the block, and the rest are optional. **Shake off the dogs** is required, because the dogs' barking is what brings the van.

**As built (2.0):** every town task is required for the van, in any order. **[tested]** `test_van.gd`.

| Task (1.0's design) | What the player does | In the game (2.0) | Status |
|---|---|---|---|
| Cross the road | Times the gaps in traffic, or finds the storm drain that runs under the street. | "Cross the road like a chicken": the highway's gaps, or the culvert | **[tested]** `test_highway.gd`, `test_culvert.gd`, `test_arrival.gd` |
| Dinner from the diner dumpster | The cook takes the trash out on a routine. He climbs in while the lid is up, digs through it (hold E), and gets out before the next bag lands. If the lid bangs, the cook comes to look. | "Order off the dumpster's secret menu". As built, the lid's always open, and a bag landing on him brings the cook | **[tested]** `test_dumpster.gd` |
| Beat the raccoon-proof bin | Unhooks the bungee cords one by one (hold E) while staying out of the porch's motion-sensor light. | Built on 19 Dec, taken out on 20 Dec at my word ("no remove this task"). The bin stands as a prop | Prop: **[tested]** `test_lot_bin.gd`. Why it was dropped: mine to write, **[human decision pending]** |
| Steal a slice | Takes a pizza slice off the diner's outdoor table while a customer is looking at their phone. | "Pinch the pie while they scroll": a pie, since the camp has the pizza | **[tested]** `test_pie.gd` |
| Shake off the dogs | Three dogs chase him. He lays a false trail round one tree, climbs another, and leaves them barking up the wrong one. | "Give the dogs a time-out": he leads each of the two dogs into a yard and kicks the gate shut | **[tested]** `test_dog_trap.gd`, `test_dogs.gd` |
| Added since 1.0 | — | "Swipe the cook's coffee-break donut" | **[tested]** `test_donut.gd` |
| | | "Topple the bins like dominoes" | **[tested]** `test_dominoes.gd` |
| | | "Take a shopping cart for a joyride" | **[tested]** `test_cart.gd` |
| | | "Tire out the huffing dogcatcher" (the finale's: four rounds of his net, read and answered) | **[tested]** `test_fight.gd`, `test_hunt.gd`, `test_caught.gd` |
| | | The birdbath's task, "Wash dinner in the birdbath, obviously": built on 19 Dec, taken out on 20 Dec. The birdbath stands as a prop | Prop: **[tested]** `test_lot_bin.gd` |

Whether the catcher's fight is fair, too long, too hard or too easy: **[human decision pending]**.

### 7.5 Losing or restarting

There's no losing, and there's no energy, health or lives. When the NPCs catch him, they just try to shoo him away, and the dogs chase him away.

What getting caught costs him:
- **What he's carrying:** the humans take it back. **[tested]** `--tasks-test` (the marshmallows snatched back), `test_take_back.gd` (in the town).
- **The job he was on:** the puzzle resets, and the task has to be done again. **[tested]** `--tasks-test` (the backpack zipped up again, the task still to do). Every task's own reset: **[implemented]**.

Nothing reloads. Only the puzzle or task the player failed on is reset.

- **As built (2.0):**
  - caught by a person, he's shooed and leaps away, never losing the beanie: **[tested]** `--camp-test`, `test_cake_finale.gd` (60, 144 fps);
  - a dog's catch is a snap, and he bolts: **[tested]** `test_dogs.gd`.
- **One exception, against my "no losing":** the catcher's fight can be lost. Netted three times in a round, he's shut in the carrier, and the scene starts again at that round. That's a reload. **[tested]** `test_caught.gd`, `test_fight.gd`.
  - Whether it should stay, against 7.5 as I wrote it: **[human decision pending]**.

### 7.6 Player skills

A good player is good at:
- **solving puzzles;**
- **understanding the environment:** the things around them, and how to interact with them.

Whether the game asks these of the player: **[human decision pending]**, for a playtest.

## 8. Graphics and styling

The look comes from the reference images and the prototype game below.

- **Low-poly and flat-shaded:** chunky faceted shapes with flat colours, no textures or outlines. The raccoon switched to this look on 6 Oct 2026, in my words: "the switch was a decision based on the astetics of the game and how the prototype looked". **[implemented]** Whether it holds together across both levels: **[human decision pending]**.
- **The camera:** a high, fixed three-quarter view that follows the raccoon and reads like a tabletop diorama. My chosen numbers, set in the prototype's camera panel: it looks down 27°, turned 14°, through a narrow 15° lens from 19.2 m away. The player can zoom but not turn it. **[implemented]**. Its pull-back on the city's highway: **[tested]** `test_highway.gd`.
- **The red beanie** is the story's thread, from the camper's head to the raccoon's. **[tested]** (5, the raccoon's beanie). Back on the camper's head at the end: **[implemented]**.

*Images in this section: "reference" means one of my reference images, generated with Gemini (SOURCES.md); "in-engine capture" means a still from the game itself; "mock-up" means a drawing for planning.*

### The raccoon

| The look | With the red beanie |
|---|---|
| <img src="design/reference/the-raccon.jpg" width="420" alt="Low-poly blue-grey raccoon with a dark mask and ringed tail, holding a trowel"> | <img src="design/reference/raccoon-with-beanie.jpg" width="420" alt="The raccoon standing on his hind legs, wearing a red knitted beanie with a pompom"> |
| Reference, generated. Blue-grey faceted fur, a dark mask, a cream face and ear rims, and a black-ringed tail. | Reference, generated. From the end of level 1 on, he wears the camper's red beanie. |

### The world

| The forest and the campsite | His home |
|---|---|
| <img src="design/reference/the-forest.jpg" width="420" alt="A low-poly forest of pines, round broadleaf trees and birches, with a stream, a path, a log cabin and a bench"> | <img src="design/reference/resting-place.jpg" width="420" alt="The raccoon asleep on a leaf nest in a hexagonal hollow in a big pine"> |
| Reference, generated. Pines, round broadleaf trees in greens, olives and golds, and birches, with a stream, a dirt path and a log cabin. | Reference, generated. A big pine with a hollow, where he sleeps curled on a nest of leaves. |

There are still no reference images for the city: its look so far was chosen from stills of the game. **[human decision pending]**: whether to make some for its look's phase.

### The NPCs

| The camper | The town dogs |
|---|---|
| <img src="design/reference/red-beanie-man.jpg" width="420" alt="A faceless low-poly man in a red beanie, brown jacket, grey hoodie, dark jeans and tan boots"> | <img src="design/reference/sausage-dog.jpg" width="200" alt="The sausage dog"> <img src="design/reference/big-shaggy-dog.jpg" width="200" alt="The big shaggy dog"> <img src="design/reference/tiny-yappy-dog.jpg" width="200" alt="The tiny dog"> |
| Reference, generated. In the game he's the chubby boy's rig. | Reference, generated. The sausage dog, the big shaggy dog and the tiny dog. The big dog was taken out of the game. |

### The prototype game

| The game camera | His den in the home pine |
|---|---|
| <img src="design/gdd/game-start.png" width="420" alt="The prototype: the raccoon on grass beside a stump, with a to-do list at the top left and the controls along the bottom"> | <img src="design/gdd/game-den.png" width="420" alt="The prototype: the raccoon napping in the hollow of the home pine, with the forest and stream behind"> |
| In-engine capture, 19 Oct 2026: the prototype's forest level, with its own to-do list and the controls along the bottom. Both have since gone. | In-engine capture, 19 Oct 2026: napping in the hollow, with the forest, the path and the stream behind. |

### The game in Level 2 (added in 2.0)

| The open gate | The shopping cart | The ending at his tree |
|---|---|---|
| <img src="design/level2/finale/gate_5_the_open_gate.png" width="280" alt="Level 2: the east gate standing open, the van gone"> | <img src="design/level2/cart/clips_wide.png" width="280" alt="Level 2's car park: the raccoon riding one shopping cart and pushing another"> | <img src="design/level2/finale/give_sheet.png" width="280" alt="A sheet of stills: the raccoon giving the camper his beanie back, the camper putting it on and waving"> |
| In-engine capture by Claude Code, windowed run, 20 Dec 2026. | In-engine capture by Claude Code, windowed run, 20 Dec 2026. | In-engine captures by Claude Code, windowed run, 20 Dec 2026. |

### The storyboard

<img src="design/storyboard/storyboard-sheet.svg" width="860" alt="All 15 storyboard panels, from the party waking the raccoon to the next party starting">

Mock-up: the whole story in 15 panels, from [STORYBOARD.md](STORYBOARD.md). These are planning thumbnails, drawn in code by Claude for an earlier camera angle. From the chase on, the game differs from them, as 3 and 6 say.

## 9. Music and sound effects

More music and sound effects will be added as development goes on and the stages progress. All the music so far is solo piano.

**As built (2.0):** not all piano any more. The chase's gallop has a tuba and pizzicato strings, and the city's theme has piano, bass and clarinet.

**Music** (made with Suno: generated, from prompts Claude wrote; SOURCES.md has each prompt and its terms)

| Track | Where it plays | File | Status (2.0) |
|---|---|---|---|
| Lullaby | The title screen, his naps in the den, and the quiet ending | [assets/audio/music/lullaby-loop.wav](assets/audio/music/lullaby-loop.wav), a loop cut from `design/music/raccoon-sleeping.wav` | **[tested]** `--sound-test` (the nap). At the ending: **[implemented]** (`test_home.gd` fails) |
| Forest loop | Level 1, the campsite | [assets/audio/music/forest-loop.wav](assets/audio/music/forest-loop.wav), a 16-bar loop cut from `start-quest-forest-campsite.wav` | **[tested]** `--sound-test`, `test_city_music.gd` |
| Happy Birthday (added since 1.0) | The cake's party, from the last of the camp's tasks | Made in code by Claude Code (SOURCES.md) | **[tested]** `test_cake_finale.gd` (60, 144 fps) |
| "Cartoon Gallop", the chase's music (added since 1.0) | From his drop off the limb to the card | [assets/audio/music/chase-loop.wav](assets/audio/music/chase-loop.wav) | **[tested]** `test_cake_finale.gd` (60, 144 fps) |
| Town theme, "a bit scary and curious" | Level 2, the city | Designed as `design/music/cities-unknown-roads.wav`. As built, a later take, "City Unknown", [assets/audio/music/city-loop.wav](assets/audio/music/city-loop.wav) | **[tested]** `test_city_music.gd` |
| Dogs' chase | Shake off the dogs | `design/music/cities-dogs-chase-trouble.wav` | **[proposed]**: not in the game |

**Sound effects** (made with ElevenLabs: generated)

| Sound | When it plays | File | Status (2.0) |
|---|---|---|---|
| Running | Loops while he runs | [assets/audio/sfx/run-loop.wav](assets/audio/sfx/run-loop.wav) | **[tested]** `--sound-test` |
| Climbing | Loops while he moves on a tree trunk | [assets/audio/sfx/climb-loop.wav](assets/audio/sfx/climb-loop.wav) | **[tested]** `--sound-test` |
| His chitter | Space | [assets/audio/sfx/chitter.wav](assets/audio/sfx/chitter.wav) | **[tested]** `--sound-test` |
| Task laugh | A task is ticked off | [assets/audio/sfx/task-laugh.wav](https://github.com/Abhinow1997/the-noise-next-door/blob/e21bb3a95f398fd0b6207ed77c7beddab7224ac0/assets/audio/sfx/task-laugh.wav) | **[tested]** `--sound-test` |

**Sound effects made in code** (added in 2.0's list: synthesised by Claude Code's scripts in `design/sfx/`, no model and nothing downloaded; SOURCES.md)

| Sound | When it plays | Status (2.0) |
|---|---|---|
| The cars' engines and horns | The highway | **[tested]** `test_highway.gd` |
| The phone's ding | The customer's phone | **[tested]** `test_pie.gd` |
| The car alarm and the cart's crash | The car park | **[tested]** `test_cart.gd` |
| The net's whoosh and thwack | The catcher's fight | **[tested]** `test_fight.gd` |
| The carrier's slam and the sad trombone | Caught | **[tested]** `test_trap.gd`, `test_caught.gd` |
| The van's door and the crickets | The ending | **[implemented]** (`test_home.gd` fails) |
| Level 1's car passing, with its horn | The car's near miss | **[proposed]**: mine to make; the car passes in silence |

**In the prototype:** music and effects have separate volume buses. Esc pauses and muffles the music, M turns the music on and off, and N does the same for the effects. The music dips under the task laugh and fades out when the list is done. **[tested]** `--sound-test`, `test_city_music.gd`.

The storyboard lists the other sounds each scene will need, such as the zipper, the plug popping out and the dogs barking. The full prompts and processing for every track are in [SOURCES.md](SOURCES.md). The dogs' barks and the zipper aren't in the game: **[proposed]**.

## 10. Technical description

*Drafted by Claude Code at my request, from what's already in the repo; brought up to the game as it stands in 2.0.*

### Platform and engine

| | | Status (2.0) |
|---|---|---|
| **Engine** | Godot 4.7.2 stable, with the Forward+ renderer (Vulkan) | **[implemented]** |
| **Code** | GDScript, about 46,600 lines in 106 scripts in [scripts/](scripts/) and `props/`, plus my hand-written shaders in `shaders/` (the vision cones' and the cooler's paint among them) | The cones' shader: **[tested]** `--cone-shader-test`. The cooler's paint: **[tested]** `test_materials.gd` |
| **Platform** | A Windows PC. The window is 1280 × 720. A Windows Desktop export preset, exported and run headless on 20 Dec 2026 (run 6) | **[implemented]**. Playing the exported build in a window: mine, **[human decision pending]** |
| **Input** | Keyboard and mouse. The game sets up its input actions in code when it starts. Controller support: Godot's input map can take gamepad buttons alongside the keys | Keyboard: **[tested]** `test_front_door.gd`. Controller: **[proposed]** |
| **Development machine** | A Windows 11 laptop with an RTX 4050 Laptop GPU (6 GB) and 16 GB of RAM | — |

### How it's built

- **3D models:** low-poly, flat-coloured models made in Blender 5.2 and exported to Godot as `.glb` files. The raccoon is rigged, and his model blends between his clips by what he's doing and how fast he's moving. **[tested]** `test_raccoon_rig.gd`, `test_jump_states.gd`.
- **The forest:** generated in code at start-up ([scripts/forest.gd](scripts/forest.gd), with the mesh tools in [scripts/lowpoly.gd](scripts/lowpoly.gd)). Repeated scenery like trees and rocks is batched into MultiMeshes so it draws quickly. **[implemented]**
- **The city:** built in code in place of the forest (`scripts/city.gd`, `town.gd`), its walkways baked once. **[tested]** `test_city_ground.gd`.
- **The camera:** a fixed three-quarter follow camera (27° down, turned 14°, a 15° lens, 19.2 m away). The mouse wheel zooms it between 0.5× and 1.6×. **[implemented]**
- **Audio:** separate Music and SFX buses. The music and the loops are WAV files compressed with Godot's QOA, and the music loops were cut on the beat so they repeat seamlessly. **[tested]** `--sound-test`.
- **The save and the settings:** one helper for both files' rules (`safe_config.gd`). **[tested]** `test_save_rules.gd`.
- **Checks:** every test runs headless through `bash scripts/run-test.sh`, which keeps them out of the player's own user folder. The whole list is `scripts/test-list.txt` (190 runs). Its results are in `logs/whole-list.txt`.

### Systems still to build

1.1's list, with where each stands in 2.0:
- the task system for each stage, with tasks that reset when he's caught: **[tested]** `--tasks-test`, `test_arrival.gd`;
- NPCs that notice him by sight and noise and start a search: **[tested]** `--camp-test`, `test_camp_leads.gd`;
- stages that unlock in order, with the campsite closing behind him: **[tested]** `test_city_ground.gd` (Continue only with a save; the bank behind him);
- cutscenes (the intro, the chase to the city, the ending): the intro's camera glide and the cutscene into the chase, **[tested]** `--tutorial-test`, `test_cake_finale.gd` (60, 144 fps); the catcher's arrival and drive-off, **[tested]** `test_van.gd`, `test_trap.gd`; the ending, **[implemented]** (`test_home.gd` fails);
- the title screen, main menu and save states: **[tested]** `--title-test`, `test_front_door.gd`, `test_save_rules.gd`;
- controller support: **[proposed]**.

Still to build after 2.0:
- Level 3, the block: **[proposed]**, if I keep it (3);
- the city's look past the diner, the houses and the crowns: **[proposed]**;
- the dogs' chase music, the dogs' barks and the other sounds the storyboard lists: **[proposed]**.

### Tools

| Tool | Used for |
|---|---|
| Godot 4.7.2 | The game |
| Blender 5.2, with the Blender MCP | The 3D models |
| Gemini | Reference images and the raccoon's poses |
| Suno | Music |
| ElevenLabs | Sound effects |
| Claude Code | Code, the Blender builds, the sounds made in code, and drafting docs, at my direction |
| Git and GitHub | Version control |

---

## Provenance

- **My words** (spelling and grammar tidied by Claude Code, meaning unchanged): the concept, the theme, the tone and the platform, from my answers on 18 Oct 2026.
- **My choices on 18 Oct 2026:** the story follows storyboard v6; the town is two levels (back alley, block party), from options Claude offered; the raccoon is the only main character and everyone else is an NPC, with the camper as one of the main NPCs (my words); the camper's look is still in progress in Blender.
- **My answers on 19 Oct 2026:**
  - My words, tidied: the raccoon having no name, the inspirations, the target player, and the three levels in 7.4.
  - The connected world is my idea, and the World row now says so.
  - At my request, his personality is borrowed from CHARACTER-SHEET.md and the tagline from the README. Claude wrote their wording in those docs, and I approved it for the GDD. The line "scared and curious at the same time" comes from my level 1 answer.
- **My answers on 19 Oct 2026, round 2:**
  - My words, tidied: the goal (7.1), how a level ends and unlocks the next (3 and 7.4), how the NPCs notice him (7.2), and which areas stay open.
  - My choices from Claude's options: every prototype action stays; travel between areas is on foot.
  - Holding to interact and dragging are added, and freezing in place is out. Those three came from the storyboard.
  - The controls in 7.2 are the ones the prototype already has.
  - Claude assembled 3 Game flow from these answers and the story in 6.
- **My answers on 19 Oct 2026, round 3:** the title screen, menu and save states, with no stage select; E as the one action key; my yes to "the partiers' chase opens the way to the city"; and that tasks which update are a rough idea for now. Holding E for slow jobs and for dragging was Claude's suggestion, and I chose to keep E as the only action key.
- **My idea on 19 Oct 2026, the move to the city:** the frantic run through the forest with the beanie, past a busy highway as the point of no return, and arriving lost in the suburbs at the start of the city. These are my words, tidied, in 3, 6 and 7.4.
- **My choices on 19 Oct 2026, the task lists (from Claude's options):**
  - **Level 1:** the storyboard's five pranks plus raiding the cooler.
  - **Level 2:** five of Claude's six task ideas, for now; I removed "find a bed for the night". Some city tasks are required and the rest optional.
  - **The rest:** in the city he wants both food and home; the chase and the highway are a cutscene.
  - I later rewrote 7.1's city line myself (at 18:17): survival first, food second, curiosity third, and home underneath it all.
  - **Claude's ideas I accepted:** the dogs' barking as the trigger for the block, and the neighbours' photos.
  - The task descriptions are Claude's wording, drawn from the storyboard and CONCEPT.md.
- **My answer on 19 Oct 2026, losing:** 7.5 and the end of 7.2's search stage are my words, tidied.
- **7.2's "The search stage", in 1.1 (12 Dec 2026):** drafted by Claude Code from CHANGE-BRIEF.md, at my word ("Yes, start them"). The occupancy map is the technique I picked from Claude Code's ideas ("Yea i like that idea"), turned toward distraction at my word ("more focus should be on distraction tactics"). My words above it are unchanged.
- **My answers on 19 Oct 2026, what getting caught costs:**
  - I confirmed both costs Claude asked about: the humans take back what he's carrying, and the puzzle resets.
  - There are no power-ups (7.3).
  - I agreed with Claude's suggestion that "Shake off the dogs" is the required city task.
- **My answers on 19 Oct 2026, the rest of gameplay, graphics and sound:**
  - My words, tidied: nothing reloads, only the failed task resets (7.5); the player skills (7.6); that the look comes from the reference images and the prototype (8); and that music and sound will grow with development (9).
- **The material in 8 and 9:**
  - **Reference images:** made by me with Gemini (logged in SOURCES.md).
  - **Low-poly look:** my decision of 6 Oct. The finish is described as in CHARACTER-SHEET.md.
  - **Camera:** my spec and numbers from 6 Oct.
  - **Music and sound effects:** made by me with Suno and ElevenLabs, from prompts Claude wrote (SOURCES.md). Claude cut the loops.
  - **Prototype screenshots:** taken by Claude Code from the current prototype on 19 Oct (design/gdd/).
  - **Storyboard thumbnails:** drawn in code by Claude.
  - **Captions and tables:** Claude's.
- **Sections 4 and 10, drafted by Claude Code at my request on 19 Oct 2026 ("do that for me"):** they list what's already in the repo and the systems this GDD plans. I didn't write their wording or answer questions for them.
- **Earlier work this draws on:** the story's shape is mine (see STORYBOARD.md and CONCEPT.md for who suggested what). The dogs' looks are Claude's suggestions that I accepted in CHARACTER-SHEET.md.
- **Claude Code's part:** the layout, the headings and the at-a-glance table, built from my answers; the story summary and the NPC table, condensed from STORYBOARD.md v6 and CHARACTER-SHEET.md.
- **Version 2.0 (20 Dec 2026), for Assignment 10:** Claude Code added the status labels, the "As built (2.0)" lines, the status columns, the image labels and the new rows and tables named in GDD-CHANGELOG.md, at the assignment's word ("every feature labelled proposed, implemented, tested or human decision pending"), following Walker's `prompts/zelda-gdd.md`. The design decisions they report are mine, as CHANGE-BRIEF.md records each one. The labels come from the code and the test runs named at the top. They record no approval, playtest or judgment of mine: those are marked **[human decision pending]**.

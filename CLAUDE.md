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
  (task `trip` till 8 Dec, then the cake's task's; from 15 Dec its own again, the finale's revision below): the coil on
  the gear corner's barrel, tie spots
  (E held), the line, `camp_person.gd` `trip_over()` and each figure's `stumble`/`stumble_up`. The girl's chair and
  her `sit` stay, `scripts/camp_chair.gd`.
- **The chase's lane** (30 Nov 2026): `scripts/chase_lane.gd`, built by `forest.gd` (trees in it left out, as in the
  camp's clearings, so nothing else moves): plank fences on the water's layer, the broken board's gap on layer 13
  (`player.gd` GAP_LAYER: solid to him but while he's sneaking), its floor in the campers' walkways (PURSUE follows them).
  Its end is a farm gate in the forest's east hedge, shut but in the cake's chase; through it with the beanie the chase is
  over (`camp_finale.gd` AWAY), the camper slams it behind him (`camp_person.gd` GATE), and "To be continued" comes 22 m past.
- **The downhill run** (being built, from 14 Dec 2026: `CHANGE-BRIEF.md`'s revision "the cake's chase runs downhill
  to the road's lights", and the trunk's after it; its plan and images in `design/level1/downhill/`): the lane past
  the east footbridge becomes a gully falling east to a 1.8 m bank at the forest's edge, in the hedge's line. The
  paddock, the broken board and the farm gate go, a fallen trunk on the gap's layer in their place. The lip's edge lets
  him down only while he holds the beanie, which he wears; the men stop at the lip, angry, with no slam. In phases,
  each kept by the author: first the run in grey.
  - Since 16 Dec 2026 (its revisions "the gully's banks, one cut and one low, and the squeeze in rock", not yet kept,
    and "the men climb the stone, and he rolls down to the road", kept): the trunk is a rock slab on two boulders (the
    code keeps "trunk"), with no way round it: a man is stuck at it (`STUCK`), then climbs over (`CLIMB`, 1.5 s, in the
    men's own `climb`: hands on, a hop up to sit on it, legs swung over, a drop; keyed in Blender by
    `tools/blender/animate_chubby.py` `climb_keys()` on the stone along the game's arc). In the chase
    with the beanie, from the slope's top (`ROLL_FROM`) he rolls, out of the player's hands, down the gully to a road
    past the verge: a car's near miss, a card ("To be continued", "Next: the city"), the title. In steps, each kept
    by the author: first the stone (kept, with the men's climb); step 3, the road, the car and the card, kept 17 Dec
    2026 (`chase_lane.gd` `_build_road()`, drawn only; the car `scripts/road_car.gd`, put on the road by `camp_finale.gd`
    `_put_car()` as he comes to rest, its front past him `DIZZY` later, 1 m off; the end `CAR_PAST` after that, the men
    still on their way to the lip). F1's "The run: the chase on" starts the chase at the run's mouth
    (`camp_finale.gd` `run_now()`).
- **Two play fixes** (14 Dec 2026, both kept; `CHANGE-BRIEF.md`'s last two revisions):
  - "the girl's chair dragged the way the keys point": `camp_chair.gd` `_drag()` moves it by his step each tick and
    keeps its turn (till then it trailed his mouth and folded sideways when pushed); dragging anything free (the chair,
    the keeper's box), `player.gd` builds his speed along the keys' way and turns his steps round only past
    `DRAG_WAY_SURE` (0.3). With her chair now facing the fire, the bear bag's treats flung from her head settle where they
    land (`camp_bear_bag.gd` `_settle()`, `SETTLE_DAMP`, `SETTLE_TIME`).
  - "only his tree and the bear bag's are his to climb": `main.gd` gives him (`player.gd` `trees`) the home pine (the one
    with `rest_spot`) and the bear bag's tree. The forest's other trunks stay on `forest.gd` `climbable`, solid; a test
    that climbs picks from `player.trees`.
- **The pause page** (16 Dec 2026, kept; `CHANGE-BRIEF.md`'s revision "Esc brings up a pause page, as the TO DO
  list's"): `scripts/pause_menu.gd`, a page torn from the TO DO list's notebook (`plan_note.gd` `page_outline()`,
  `paint_page()`, static so both draw the same paper), in place of the word "Paused". Esc goes through `main.gd`
  `escape()` (on its keys' page, back; else `toggle_pause()`, not in the tutorial); `toggle_pause()` opens it and hides
  the TO DO list. Lines: Resume, Music and Effects (the title's `game_settings.gd` volumes; Enter mutes, as M and N),
  Full screen, Controls (the keys, two to a line), Quit to title (asks once more; `quit_to_title()` → `finale_over()`).
  It decides nothing: what's chosen goes to `main.gd` (`chosen`, `_on_pause_chosen()`).
- **One font** (16 Dec 2026, kept; `CHANGE-BRIEF.md`'s revision "every word on the screen in the game's own hand"):
  every word the game shows is in Patrick Hand (`assets/fonts/PatrickHand-Regular.ttf`, `title_menu.gd` `FONT`), the
  game's one font file. The finale's card (`camp_finale.gd` `_card`: "RUN!", "To be continued") is written as the hints
  are (`spotlight.gd`: `TitleMenu.CHALK`, `TitleMenu.chalk()`, a 10 px rim in `Spotlight.TINT`); the developer's panels
  (F1, V, F3) and the bubble demo's list take `title_menu.gd` `hand_theme()` (bold made heavier, `BOLD`). New text
  sets the font, or sits under a control with that theme; Godot's own font is never shown. `teach/` is its own.
- **The chase's music** (16 Dec 2026, kept 17 Dec; `CHANGE-BRIEF.md`'s revision "the chase gets music of its own"):
  Happy Birthday plays on as the bag lands on her head; as he drops off the limb for the beanie (`camp_finale.gd`
  `_fallen`), and at F1's run start (`_start_chase()`), `main.gd` `chase_music()` stops it over `SONG_OUT` and starts
  the chase's own from its first beat, heard alike everywhere, on the music's bus, at `CHASE_MUSIC_DB` (−11 dB). It
  eases out under the end's fade and card (`chase_music_out()`). The music is the author's Suno take "Cartoon Gallop"
  (`design/music/cartoon-gallop.mp3`, untracked as every `.mp3`), cut into `assets/audio/music/chase-loop.wav` by
  `design/music/make_chase_loop.py` (Blender's Python, for numpy): from its start, then 34.75 s to 74.71 s round and
  round, the loop in its `.import`. SOURCES.md, MUS-CHASE. Without the file, only the song stops.
- **The cake's song** (7 Dec 2026, `camp_finale.gd`): once all 8 of the camp's tasks are done (since 9 Dec; Happy
  Birthday then takes over the music, `main.gd` `birthday_music`) the camper sets the cake, unlit, on the picnic table's
  north end, paces out his way to the girl's chair (`his_way()`, footprints while the coil's in his mouth), and task
  `cake` goes on the list, the only one it shows from then (`camp_tasks.gd` `shown()`). The crate's rope tied across that way ticks it and brings the cake out: lit, everyone at her
  chair singing, he carries it to her and trips (`stumble`), the cake on his face. His beanie flies off, the raccoon
  fetches it on his own (`player.gd` `fetch()`, the keys held), and the chase starts. Untied first, it's a miss: they
  sing, he takes it back, and the task's undone. Its test starts from the developer menu's "fire" point.
- **The finale** (being built, from 15 Dec 2026: `CHANGE-BRIEF.md`'s revision "the bear bag on her head is the finale,
  and a cutscene into the run"; the author, playing the downhill run's phase 1: the rope across his way in the crowd
  "feels really cluncky"): the rope's task `trip` ("Introduce a camper to the ground") back among the eight in
  `bearbag`'s place, ticked by the first fall over it; the bag's task the finale's once the cake's out, the limb turned
  and lengthened over her chair (her chair and the trunk stay), its E only while they sing (`camp_finale.gd`
  `singing()`); on her head the camper stumbles with the cake, then a cutscene (his chitter twice, all four turn to him,
  he falls off the limb and fetches the beanie onto his head, "RUN!"), and he runs on his own to the run's mouth
  (`chase_lane.gd` `MOUTH`), where the keys are his again. The rope's no longer the cake's: no footprints. In steps,
  each kept by the author: first the rope's task.
- **Level 2, the city** (from 16 Dec 2026, kept, not yet built: `CHANGE-BRIEF.md`'s revision "Level 2, the city, from
  where the roll leaves him"; its plan `design/level2/PLAN.md`; its design the claude.ai canvas "The city: Level 2
  design", https://claude.ai/artifact/MzLCsURxJmFjnFGskWGzwV): the game's second level, opening on the highway's verge
  below the forest's bank, where Level 1's roll leaves him; Level 1's road is the highway's southbound side. A save
  written as Level 1's card shows makes the title's Continue open it; `main.gd` builds the city (`scripts/city.gd`) in
  place of the forest and the camp, in its own coordinates. The roll's step 3 (the road, the car and the card), which it
  waited on, is kept (17 Dec 2026); its build goes in phases, each kept by the author: first the way in and the whole
  level in grey.
  - Its traffic (17 Dec 2026, kept; `CHANGE-BRIEF.md`'s revision "what phase 2 of the city builds, its first piece, the
    traffic", built ahead of phase 1's second piece): `scripts/highway.gd`, built by `main.gd` `_ready_city()` as the
    city's child, runs four lanes on a timetable on the physics tick (`timetable()`, seeded by lane; the brief's speeds
    and 2.5 to 5 s gaps; northbound's slow lane trucks) with Level 1's car (`road_car.gd`, told its `speed`, `truck`, grey
    and way; left as they are, it's Level 1's), each car placed only by itself. A car within `HIT_REACH` (0.3 m), or a
    step into a bore, hits him: `highway.gd` decides it and where, and `player.gd` `knock_back()` tumbles him back,
    curled up, onto the last strip he stood on. A test that walks the road sets `Highway.held_off` first, as
    `tests/test_city_ground.gd` does.
  - Its warnings (17 Dec 2026, kept; `CHANGE-BRIEF.md`'s revision "what phase 2 of the city builds, its second piece, the
    warnings"): west of the town fence the camera is `CITY_PULL` (1.4x) as far away, easing to 1.0x past it over
    `CITY_PULL_TIME` (2.5 s), and back out back through the gap (`main.gd` `camera_pull`, `_pull_to()` by his x against
    `City.fence_x()`; city only, Level 1's camera as it was), the haze pushed out with it. `scripts/car_marks.gd`, built by
    `_ready_city()` on a layer under the UI, shows a mark (headlights and a chalk arrow) where each car will come in,
    `WARN` (1.5 s) before it's in view with the camera where it is (`entry()`), the cars still to come too, from the
    timetable (`highway.gd` `next_out()`, `z_at()`). Presentation: it writes nothing but its drawing.
  - Its cars' sounds (17 Dec 2026, kept): each city car plays its engine's loop from where it is, its pitch zoomed by
    its way past the ear (`road_car.gd` `zoom()`), a fifth honking once at random, each hit honking; made in code
    (`design/sfx/make_car_sounds.py`). Past the town fence none honks on its own (`quiet`). Level 2's music is the
    author's "City Unknown" (`assets/audio/music/city-loop.wav`, `main.gd` `_start_city_music()`, `CITY_MUSIC_DB`).
  - The town in grey (17 Dec 2026, built, not yet kept): `scripts/town.gd`, added last by `city.gd`: the diner, its
    patio and service yard, four houses and their fenced yards (lots 3 and 4 by squeezes on the gap's layer), the back
    lane, the car park, the pocket park and its oak and maple (`city.trees`, his to climb), the town's edges and the
    padlocked east gate, Main Street drawn only, the off-ramp shut by a gate; its walkways baked once. What stands in a
    yard, the lane or the car park is built by `city.gd` before the town, so the walkways go round it.
  - His way in (17 Dec 2026, kept): the beanie on his head as Level 2 opens (`worn_beanie.gd`, a child of his mouth's
    marker: worn, not held, nothing lets go of it); the key prompts (`camp_input.gd`) at the fence's gap and the
    squeezes; the culvert (`culvert.gd`, `player.gd` `crawl()`: 6 s out of sight, one way); a car about to hit him
    (`SCARE_AHEAD`) bowls him back curled in his `roll`, one lane back (`highway.gd` `back_x()`). The arrival on the
    kerb strip (`city_arrival.gd`: the road's task, the keys held `ARRIVAL`, his `sniff` and `rub_paws`) and the city's
    TO DO page (`city_tasks.gd`); the moth leaves him `MOTH_AT` into it for the lane's streetlight (`street_lamp.gd`).
  - The town's tasks (since 20 Dec 2026 six, in any order; the van comes once all are done): the dumpster (`diner.gd`,
    the lid open; the cook `cook.gd`, the low-poly man in his own look, `cook_wear.gd`), the pie (`diner_patio.gd`; the
    customer `customer.gd`, the girl's rig with her `scroll` and `look_round`), the donut (the cook's coffee break on
    his bucket, his `coffee`), the dominoes (`lane_bins.gd`, not yet kept), the dogs (below) and the car park's cart
    (`car_park.gd`, `shopping_cart.gd`, being built). Not yet kept: the donut set on a crate at his side and the pie
    lying on its plate, each taken with his own grab, E on the chair turning him to it (`player.gd`
    `turn_and_take()`). Tasks 4 (the raccoon-proof bin) and 5 (the birdbath) and lot 1's owner were taken out on
    20 Dec 2026; the bin (`lot_bin.gd`) and the birdbath (`birdbath.gd`) stand as props.
  - The town's people (`town_person.gd`, on the camp's cone and the town's hearing, `town_folk.gd`; no occupancy map,
    decision 8): seeing him, they're after him; caught, he's shooed, dropping what he holds but the beanie, and what's
    theirs ("town_loot") they go straight to and pick up (each rig's `pick_up`, `pick_reach`, `pick_grip`; not yet
    kept). The houses' windows light up at a loud noise, watch, snap him and shout (`house_windows.gd`); every three
    photos put a poster of the beanie photo on a lamppost (`town_fame.gd`, `assets/textures/beanie_photo.png`); in the
    town's light (`town_light.gd`), standing, he's seen 1.5 times as far.
  - The dogs (18 to 19 Dec 2026, kept): two, the tiny dog (its eyes) and the sausage dog (its nose on his trail,
    `scent.gd`), rigged and keyed in Blender (`tools/blender/build_dogs.py`, `animate_dogs.py`); each placed and played
    only by `dog.gd`, the pack `dogs.gd`. Woken by any noise, they keep to the houses' lane, its yards and the park
    (`PATCH`); a catch is a snap, and he bolts. Task 7: each shut in lot 1's or lot 2's yard, his E kicking the gate
    shut behind him (`dog_trap.gd`). A test that measures something else near the yards sets `Dogs.held_off`.
  - The van and the end (19 Dec 2026, built, not yet kept): with the town's tasks done the van pulls up across the east
    gate (`dog_van.gd`) and the catcher guards the lane with his torch (`officer.gd`; the code keeps "officer"): since
    19 Dec 2026 the camper in a uniform (`catcher_wear.gd`) with a butterfly net, kept. Within 1.8 m he swings it (his
    `swing`), a ring where it'll land `WIND` (0.6 s) on: in it, netted; out of it, it sticks and he tugs it free for
    `STUCK` (2.5 s), blind (his `tug`; 20 Dec 2026, kept). Under the van and through the gate: task 8, the card, the
    title. `human_officer.glb` and its builders stay, unused.
  - Its look so far, ahead of phase 7: the diner (chrome, `diner_look.gd`), the houses (clapboard, `house_look.gd`)
    and the tree crowns (see-through, `tree_crowns.gd`), all kept; the rest in grey. F1's city points: "The city: where
    he lands" (`city`), "The dogs: after him" (`dogs`), "The van: at the gate" (`van`).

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
- Since 20 Dec 2026 (Assignment 10) every run gets a scratch user folder: `APPDATA` (and `HOME`) set to `../scratch-home`
  (`TEST_APPDATA` to choose another), so `user://` and Godot's own logs never reach the player's real folder. Checked on
  Windows 11: `OS.get_user_data_dir()` moves with `APPDATA`. `GODOT_PROJECT` runs another project (`teach/solution`).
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
bash scripts/run-test.sh test_chair_drag.gd 60    # the chair dragged the way the keys point, 33 checks; and
  # test_climb_trees.gd, only his tree and the bear bag's to climb, 8 checks; each also at 30 and 144 (14 Dec 2026)
bash scripts/run-test.sh test_pause_menu.gd 60    # Esc's pause page, 26 checks; also at 30 and 144 (16 Dec 2026)
bash scripts/run-test.sh test_fonts.gd 60         # every word in Patrick Hand, 13 checks; also at 30 and 144
bash scripts/run-test.sh test_highway.gd 60       # the city's traffic, a hit, the pull-back, the marks and the cars'
  # sounds, 30 checks; also at 30 and 144 (17 Dec 2026); its lines match at the three rates, two (the ease, a mark's
  # place) by a frame
bash scripts/run-test.sh test_city_ground.gd 60   # Level 2, each also at 30 and 144: its ground and town, 51 checks;
  # test_culvert.gd 15, test_arrival.gd 16, test_city_moth.gd 8, test_city_music.gd 7, test_dumpster.gd 22,
  # test_pie.gd 27, test_donut.gd 19, test_dominoes.gd 13, test_diner_look.gd 4, test_house_look.gd 4,
  # test_tree_crowns.gd 8, test_windows.gd 16, test_fame.gd 11, test_light.gd 11, test_dogs.gd 29,
  # test_dog_trap.gd 12, test_dog_rigs.gd 37, test_dog_clips.gd 55, test_van.gd 28, test_net_swing.gd 10,
  # test_take_back.gd 9, test_lot_bin.gd 4 (the two props), test_human_officer.gd 15 (a rig the game no longer
  # plays), test_cart.gd 20; the city's finale and the ending, each also at 30 and 144 with 300: test_hunt.gd,
  # test_caught.gd, test_trap.gd, test_fight.gd, test_home.gd (their counts: HANDOFF.md)
bash scripts/run-test.sh test_save_rules.gd 60   # Assignment 10's save rules, the save and the settings, 26 checks;
  # test_front_door.gd 7: start, play, pause and quit by the keyboard alone, focus and accessible names
bash scripts/run-all.sh                          # the whole list (scripts/test-list.txt), one at a time; each run's
  # exit, time and result line in logs/whole-list.txt; with a pattern, only the lines that match it
GODOT_PROJECT=teach/solution bash scripts/run-test.sh checks/exercise_1.gd 60  # and 2, 3: Assignment 9's checks,
  # each passing; with GODOT_PROJECT=teach/starter each fails on its teaching message (logs/teach-<project>_...)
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
Assignment 10's brief, "From Brief to Export", kept 20 Dec 2026 ("Keep it"). The game it starts from is kept whole as
it stood that day ("Keep it all"), committed as the baseline `e1f8713`. Assignment 9's brief, and every revision this
file quotes ("`CHANGE-BRIEF.md`'s revision ...", "the brief's ..."), are at that baseline: read them with
`git show e1f8713:CHANGE-BRIEF.md` (as handed in, `git show a9:CHANGE-BRIEF.md`).
- **The runs** go in the order of `design/a10/AUDIT.md`, "Proposed order of runs", one at a time, each kept before the
  next. None starts before this brief is committed.
- **HANDOFF.md,** once run 2 writes it, holds the last run's hand-over: files changed, the exact test commands and their
  real results, what the next run may rely on, and what's unverified. Each run reads it first and reruns every test it
  lists.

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
  started on it) by what gave it (`roast_plate.gd`, `camp_puzzles.gd`, `camp_bear_bag.gd`, `camp_food.gd`). A bear bag
  treat flung from her head is set flying, and damped as it lands, only by `camp_bear_bag.gd` (`_burst()`, `_settle()`,
  since 14 Dec); then it lies as anything else does.
  The girl's chair is placed only by `camp_chair.gd` (dragged, since 28 Nov; since 14 Dec by his step, keeping its turn).
  The keeper's box is placed only by `camp_box.gd`: dragged, and since 29 Nov in a camper's hands as he takes it away.
  The speaker is moved only by `camp_puzzles.gd` (since 30 Nov: rocked, toppled off its stump, set back up).
- **The moth's:** `props/moths.gd`: plays `flutter`, seeks it half a frame in, writes no game state.
- **The stream's flow** (since 27 Nov 2026): `props/stream_flow.tscn`'s player, its clip `animations/stream_flow.tres`, played
  once by `scripts/forest.gd`. The camper's mallet is placed by `scripts/camp_mallet.gd`, except in his mouth (`_carry()`)
  or in a camper's hand (`camp_person.gd` TAKE). The keeper's log is placed only by `camp_person.gd` (`_process`).
- **The low-poly man's `lift`, `carry`, `toss`** (since 28 Nov 2026, the keeper's logs): played by `camp_person.gd`, as his others.
- **Each camper's:** `scripts/camp_person.gd` (`_play()`; `trip_over()` and `get_up()` play `stumble`, `stumble_up`;
  since 16 Dec 2026 `_stone_tick()` plays the men's `climb` over the chase's stone, the game moving them along its arc).
  The rope's coil, when it isn't in his mouth, is placed only by `scripts/camp_trip.gd`.
- **Level 2's** (since 17 Dec 2026): each car places itself (`road_car.gd`). The town's people are placed and played
  only by `town_person.gd` and their own scripts (`cook.gd`, `customer.gd`, `officer.gd`); what's in their hand is
  placed by them, and the catcher's net is turned only by `officer.gd`, its place following his hand. Each dog is
  placed and played only by `dog.gd`. The van and the east gate: `dog_van.gd`; lots 1 and 2's gates: `dog_trap.gd`;
  the dumpster's lid, the cook's bags and the donut on its crate: `diner.gd`; the pie on its plate: `diner_patio.gd`;
  the domino bins: `lane_bins.gd`; the posters: `town_fame.gd`; the crowns' see-through: `tree_crowns.gd`; the beanie
  he wears there: `worn_beanie.gd`, once, as it's put on.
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
- **Assignment 10's named changes** (`CHANGE-BRIEF.md`, 20 Dec 2026) are in scope, on top of those below: the save
  and the settings under its save rules (`game_save.gd`, `game_settings.gd`, their callers and their tests, the tests
  kept off the player's real `user://`); the test wrapper's `GODOT_PROJECT` and a scratch `APPDATA`; keyboard focus and
  accessible names on the title and the pause page; `export_presets.cfg` for Windows Desktop; the audit in `audit/`;
  and the records (README, GDD, HANDOFF, TEST-REPORT, PERFORMANCE, FRICTIONAL, SOURCES, LICENSE).
- **The downhill run's named changes** (`CHANGE-BRIEF.md`, 14 Dec 2026, its "Named changes") are in scope, on top of the
  occupancy map's below: the forest's ground east of the footbridge and the run's walls, trunk, lip and verge; the fences'
  look and their going on past the footbridge; the paddock, the board and the farm gate out; his collision at the lip's
  edge, by the beanie, and the men's; the chase's end at the lip, with no slam; the beanie on his head; the camera's
  pull-back down the slope; the night darker past the mouth, and the road's lights; later, the camper's phone light.
- **The two play fixes' named changes** (`CHANGE-BRIEF.md`, 14 Dec 2026) are in scope too: the chair dragged the way the
  keys point, his start and steps dragging anything free, and the flung treats settling where they land; only his tree
  and the bear bag's his to climb, the camp and sound tests' climbs picking from his trees.
- **The pause page's named changes** (`CHANGE-BRIEF.md`, 16 Dec 2026) are in scope too: the pause page in place of the
  word "Paused", with the volumes, full screen, the keys' page and Quit to title; the TO DO list out of sight behind it.
- **One font's named changes** (`CHANGE-BRIEF.md`, 16 Dec 2026) are in scope too: the finale's card in Patrick Hand, as
  the hints are written; the developer's panels and the bubble demo's list in Patrick Hand.
- **The chase's music's named changes** (`CHANGE-BRIEF.md`, 16 Dec 2026) are in scope too: Happy Birthday stopped as he
  drops off the limb, and the chase's own music from then to the end's card.
- **The finale's named changes** (`CHANGE-BRIEF.md`, 15 Dec 2026) are in scope too: the rope's task back among the eight
  in the bag's place; the bag's task the finale's, its limb over her chair and its E only while they sing; the camper's
  stumble with the cake when the bag bursts on her head; the cutscene (his laugh, their look, his fall, the beanie) and
  his run on his own to the run's mouth, the keys held till there.
- **The roll's named changes** (`CHANGE-BRIEF.md`, 16 Dec 2026) are in scope too: the way round the stone out, the
  walkways through its gap, the men stuck at it and climbing over, in a clip of their own (`climb`, on the camper's and
  the low-poly man's rigs); his roll from the slope's top, out of the player's
  hands; the road past the verge, the car's near miss and the card; F1's run start.
- **The city's named changes** (`CHANGE-BRIEF.md`, 16 Dec 2026) are in scope too, from its phase 1 on: Level 2, its
  ground, highway and traffic, culvert, town, people, dogs, van, tasks and TO DO list; the game's save, written at
  Level 1's card, and Continue on the title; which level `main.gd` builds, and F1's city start; its new clips and rigs
  (the raccoon's `sniff` and `rub_paws`, the dogs', the customer's phone, the officer's), each a resource with one
  player; `scripts/title_test.gd` measuring with the player's save set aside, its expected values the same. Since then,
  as their revisions name them: the girl's `scroll` and `look_round`, the low-poly man's `coffee` and `pick_up`, the
  camper's `pick_up`, `swing` and `tug` (Level 1's campers have them and never play them), the raccoon's ride in the
  cart (being built); and his movement where they name it: `crawl()`, `knock_back()`, `turn_and_take()`, and the
  cart's `fling()` (being built).
- Movement, collision, input and keys. This change's one addition: the `ai_debug` action on F3 for the map's view,
  added in `main.gd` `INPUTS` beside the others (F1 and F9 are the developer menu's). The jump moves as the game's own
  (`dc8ff17`): takeoff on the tick F is seen, a 12-tick landing (`LAND_TIME` 0.2 s). F wakes him in the hollow into the
  leap out. The other leaps and hops keep the run clip; only a hop off a tree shows `jump` and `jump_land`.
- The campers, except this change's named ones (the brief's "Named changes"): one man sent to each noise and the
  others looking from where they stand; one look each after a lost chase; their eyes on the clip's head while the map's
  awake; and `vision_cone.gd`'s point test for the map, the cone's own sight unchanged. Everything else they do stays,
  with their clips (`walk`, `run`, `carry`, `dance`, `look_about`, `confused`, `bend`, `stumble`, `sit`, and since
  16 Dec 2026 the men's `climb`, the roll's named change) and the loops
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

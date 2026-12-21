extends Node3D
## Builds the forest, the props, the raccoon and the to-do list. The game opens on the
## title screen (title_screen.gd), shown over this level: him curled up asleep in his
## hollow at night with the lullaby playing. New Game glides the camera in to the nap
## close-up, and play starts from there when a move key wakes him. Any `--` argument
## other than the title's own (`--title-...`) skips the title, for the debug flags below.
## Debug: `-- --screenshot=out.png [--closeup] [--pose=<state> [--left]]` saves a
## frame and quits; --pose shows the raccoon in one state: an animation of the rigged
## model (idle, walk, run, sneak, bored, sleep, climb), or with USE_SPRITES a
## cut-out (see raccoon_sprite.gd). `-- --sprites` uses the cut-outs for one run.
## `-- --sound-test` runs the automated sound check (scripts/sound_test.gd).
## Screenshot helpers: --grab-test, --climb-test, --rest-test (he naps in the hollow),
## --tick-test (the bin is knocked over), --jump-test (he jumps on frame 1, F held; he's
## at the top around frame 14), --shot-frame=N (default 45), and
## --see-collision (the raccoon half see-through, for use with --debug-collisions).
## `-- --bubble-demo` adds a yard of stand-ins for trying the thought bubbles
## (scripts/bubble_demo.gd); `-- --bubble-test` runs their automated check in it
## (scripts/bubble_test.gd), with `--bubble-shots=<folder>` for a picture of each.
## `-- --camp-test` runs the automated check of the campers' reactions to the raccoon
## at the campsite (scripts/camp_test.gd), with `--camp-shots=<folder>` for pictures.
## `-- --tasks-test` plays level 1's camp tasks and routines through and checks them
## (scripts/tasks_test.gd), with `--tasks-shots=<folder>` for pictures.
## `-- --waves-test` checks the party's sound waves (scripts/waves_test.gd), with
## `--waves-shots=<folder>` for pictures.
## `-- --plan-test` checks THE PLAN, the to-do list on Tab, and the scraps at the bottom
## (scripts/plan_test.gd), with `--plan-shots=<folder>` for pictures.
## `-- --tutorial-test` plays the tutorial at the camp through with its guide on
## (scripts/tutorial_test.gd), with `--tutorial-shots=<folder>` for pictures.
## `-- --cones-test` checks the tutorial at the camp and the campers' cones and search
## (scripts/cones_test.gd), with `--cones-shots=<folder>` for pictures. The other tests
## skip the tutorial: for them the camp's tasks are on the list and the cones on from
## the start. `-- --cone-shader-test` checks the cones' shader and what drives it
## (tests/cone_shader_test.gd, cone_driver.gd), through the tutorial as --cones-test.
## `-- --leaf-burst-test` checks when and where Effect A, the leaf burst, fires as he dives
## into the bush and out (tests/leaf_burst_state_test.gd), with the tutorial skipped.
## `-- --smoke-test` checks Effect B, the campfire smoke, following the fire from cold
## (tests/campfire_smoke_state_test.gd); `-- --smoke-load-test` with it burning at load.
## `-- --fire-test` checks the campfire's life in the open world: the keeper building it,
## the bucket tipped with E, the fire lit again, and being seen further standing in its
## light (scripts/fire_test.gd, camp_fire.gd).
## `-- --tent-test` checks Dismantle the tent: its four pegs pulled with E, the tent
## falling, and the camper pitching it again (scripts/tent_test.gd, camp_tent.gd).
## `-- --bearbag-test` checks Raid the bear bag: the knot chewed through and the limb
## walked out along, the bag's drop and its thump, opening it, a treat home to the stash,
## and the camper hanging it up again (scripts/bear_bag_test.gd, camp_bear_bag.gd).
## `-- --dev-start=<point>` starts at a point of the developer menu (F1, dev_menu.gd):
## den, camp, roast, free (the fire out) or fire (burning); F9 turns vsync off and on. Since 23 Nov
## 2026, also cake: free play with the fire burning and the camp's tasks done (all eight since 9 Dec
## 2026, five till then), the cake out on the picnic table and Happy Birthday playing (camp_finale.gd).
## `-- --dev-unseen`, with `--dev-start=free`, `fire` or `cake`, in a debug run: the campers can't see
## him (campsite.gd `cones_on` off, as the tests and previews have it), so their reactions
## don't break off a check (the author, 22 Nov 2026). It changes nothing in normal play.

const LowPoly := preload("res://scripts/lowpoly.gd")
const Player := preload("res://scripts/player.gd")
const Forest := preload("res://scripts/forest.gd")
## Since 17 Dec 2026, Level 2 (CHANGE-BRIEF.md, "Level 2, the city, from where the roll leaves him").
const City := preload("res://scripts/city.gd")
const Town := preload("res://scripts/town.gd")
## Since 17 Dec 2026, its highway's traffic (CHANGE-BRIEF.md, "what phase 2 of the city builds, its first piece, the traffic").
const Highway := preload("res://scripts/highway.gd")
const CarMarks := preload("res://scripts/car_marks.gd")
## Since 17 Dec 2026, his beanie, part of him in Level 2, and the squeezes' Ctrl there (CHANGE-BRIEF.md, "the beanie he
## wears in Level 2, and the Ctrl at the squeezes").
const WornBeanie := preload("res://scripts/worn_beanie.gd")
## Since 20 Dec 2026, the game's ending at his tree (home_ending.gd; CHANGE-BRIEF.md, "the city's finale", step 4).
const HomeEnding := preload("res://scripts/home_ending.gd")
const CampInput := preload("res://scripts/camp_input.gd")
## Since 17 Dec 2026, the city's nine tasks and his arrival on the kerb strip (CHANGE-BRIEF.md, "what phase 2 of the city
## builds, the arrival").
const CityTasks := preload("res://scripts/city_tasks.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const TownFolk := preload("res://scripts/town_folk.gd")
const Cook := preload("res://scripts/cook.gd")
const Customer := preload("res://scripts/customer.gd")
const Dogs := preload("res://scripts/dogs.gd")
const DogTrap := preload("res://scripts/dog_trap.gd")
const Scent := preload("res://scripts/scent.gd")
const DogVan := preload("res://scripts/dog_van.gd")
const Officer := preload("res://scripts/officer.gd")
const HouseWindows := preload("res://scripts/house_windows.gd")
const TownLight := preload("res://scripts/town_light.gd")
const CameraTuner := preload("res://scripts/camera_tuner.gd")
const RaccoonSprite := preload("res://scripts/raccoon_sprite.gd")
## Draw the raccoon with the author's generated cut-outs (the asset slice, 6 Oct)
## instead of the rigged 3D model.
const USE_SPRITES := false
## --pose names from the cut-outs, as the rigged model's animations.
const POSE_ANIMATIONS := {"asleep": "sleep"}
const SoundTest := preload("res://scripts/sound_test.gd")
## Pictures over his head that show what he notices, wants or feels.
const ThoughtBubbles := preload("res://scripts/thought_bubbles.gd")
const BubbleDemo := preload("res://scripts/bubble_demo.gd")
const BubbleTest := preload("res://scripts/bubble_test.gd")
const CampTest := preload("res://scripts/camp_test.gd")
const TasksTest := preload("res://scripts/tasks_test.gd")
const FireTest := preload("res://scripts/fire_test.gd")
const TentTest := preload("res://scripts/tent_test.gd")
const BearBagTest := preload("res://scripts/bear_bag_test.gd")
const WavesTest := preload("res://scripts/waves_test.gd")
const PlanTest := preload("res://scripts/plan_test.gd")
const ConesTest := preload("res://scripts/cones_test.gd")
## His laughing face while he chitters.
const RaccoonFace := preload("res://scripts/raccoon_face.gd")
## The moonlight (night.gd), and the title screen's chalk writing (title_menu.gd) for the
## prompt to wake him.
const Night := preload("res://scripts/night.gd")
const TitleMenu := preload("res://scripts/title_menu.gd")
const TitleScreen := preload("res://scripts/title_screen.gd")
## Fireflies and falling leaves in the moonlight (night_life.gd).
const NightLife := preload("res://scripts/night_life.gd")
## Level 1's campsite under his tree: the fire, the tents and the party (23 Oct 2026).
const Campsite := preload("res://scripts/campsite.gd")
## Level 1's to-do list: the campsite's tasks (23 Oct 2026), shown as THE PLAN, a torn
## notebook page on Tab, with scraps at the bottom of the screen (24 Oct 2026).
const CampTasks := preload("res://scripts/camp_tasks.gd")
const PlanNote := preload("res://scripts/plan_note.gd")
## Esc's pause page, torn from the same notebook (pause_menu.gd, 16 Dec 2026).
const PauseMenu := preload("res://scripts/pause_menu.gd")
const CampTutorial := preload("res://scripts/camp_tutorial.gd")
## The cake, and how level 1 ends at the camp (camp_finale.gd, 23 Nov 2026).
const CampFinale := preload("res://scripts/camp_finale.gd")
## The developer menu's cake start (23 Nov 2026): these of the camp's tasks done. Since 9 Dec 2026 all eight, as the
## cake now waits for every one (camp_finale.gd); till then the first five here. Since 15 Dec 2026 the rope's (`trip`)
## in the bear bag's place (CHANGE-BRIEF.md's revision of that day).
const CAKE_START_TASKS := ["marshmallows", "music", "cooler", "tent", "trip", "pizza", "scare", "mallet"]
## Effect A, the leaves bursting out of the bush as he dives in or out (leaf_bursts.gd).
const LeafBursts := preload("res://scripts/leaf_bursts.gd")
## Effect B, the smoke over the campfire, following its strength (campfire_smoke.gd).
const CampfireSmokeDriver := preload("res://scripts/campfire_smoke.gd")
## The moths round the campfire, shown while it burns (props/moths.gd; not graded).
const MothsScene := preload("res://props/moths.tscn")
## The developer menu (F1) and its start points (dev_menu.gd), and where each puts him.
const DevMenu := preload("res://scripts/dev_menu.gd")
const DEV_STARTS := {"camp": Vector3(26.0, 0.02, 6.0), "roast": Vector3(35.0, 0.02, 5.0),
	"free": Vector3(33.5, 0.02, 4.8), "fire": Vector3(33.5, 0.02, 4.8), "cake": Vector3(33.5, 0.02, 4.8)}
## The level is at night, as the title screen is: the author asked for the game to be at
## night too on 21 Oct 2026. Off, it's the daylight it had before.
const NIGHT := true

## The author's generated grass texture (ENV-GROUND in SOURCES.md), repeated every
## GROUND_TILE metres, with GROUND_TINT to darken it. Off: on 6 Oct the author saw
## it in the game and chose the plain grass instead ("i dont like the ground").
const GROUND_TEXTURE := false
const GROUND_PATH := "res://assets/environment/env-ground.jpg"
const GROUND_TILE := 2.5
const GROUND_TINT := Color(1, 1, 1)

## The author's generated stump (ENV-STUMP), cut out by design/environment/make_props.gd.
## STUMP_HEIGHT is its height from the bottom of its roots to its rim, in metres; it
## stands STUMP_LEFT metres left of where he starts and STUMP_NEAR toward the camera.
const STUMP_PATH := "res://assets/environment/stump.png"
const STUMP_METRICS := "res://assets/environment/props.json"
const STUMP_HEIGHT := 0.6
const STUMP_LEFT := 2.2
## Since 20 Dec 2026, the ending at his tree (home_ending.gd): how much further back the camera is, so the van, the
## carrier, the camper and his tree are all in view.
const HOME_PULL := 1.35
const STUMP_NEAR := 0.6

## A to-do item ticked off: a coin's chime (SFX-TASK-DONE), "Get Coin" by KoiRoylers (Pixabay),
## made by tools/make_task_sounds.gd. Since 22 Nov 2026 (the author: "use the sound effect when u
## complete a task replace it with the current vesrion"); before, take B of the author's laugh
## (task-laugh.wav). About as loud as the laugh was.
const TASK_DONE_PATH := "res://assets/audio/sfx/task-done-coin.wav"
const TASK_DONE_DB := 0.0
## How far the music dips under the task's chime, and how the music is muffled while paused
## (CHANGE-BRIEF.md, music behaviour). (Its fade at the end went with the prototype's
## to-do list on 23 Oct 2026: level 1 has no ending yet.)
const DUCK_DB := 4.0
const PAUSE_DB := 8.0
const PAUSE_CUTOFF_HZ := 900.0

const METAL := Color("8f9ba4")
const METAL_DARK := Color("6c7780")
const BIN_INSIDE := Color("454b50")
const CAN := Color("5f7387")
const SILVER := Color("c3c6c8")
const LID := Color("cfc8b8")
## The sky is never seen; this is the haze the far trees fade into by day (night.gd has
## the night's).
const HAZE := Color("8fa58c")

## The camera view the author picked with the camera panel (camera_tuner.gd): it looks
## down 27 degrees from 19.2 m away through a very narrow lens (15 degrees tall),
## turned 14 degrees and aimed just past the raccoon, so the scene reads like a
## tabletop diorama. The player can zoom it but not turn it.
const CAMERA_PITCH := 27.0
const CAMERA_YAW := -14.0
const CAMERA_FOV := 15.0
const CAMERA_DISTANCE := 19.2
## How far past the raccoon the camera aims, which moves him down the screen.
const CAMERA_AHEAD := 0.5
const ZOOM_MIN := 0.5
const ZOOM_MAX := 1.6
## The point on the raccoon that the camera follows and zooms around.
const PIVOT := Vector3(0, 0.27, 0)
## Since 17 Dec 2026, the city's highway (CHANGE-BRIEF.md, "what phase 2 of the city builds, its second piece, the
## warnings"; Level 2's revision, "The camera: 1.4x, then 1.0x"): west of the town fence the camera is CITY_PULL as far
## away, so more of the road shows, and past the fence it eases in to as it is over CITY_PULL_TIME (the arrival's
## ARRIVAL, 2.5 s), and back out if he goes back through. The haze is pushed out by as much, so he's no hazier for it.
const CITY_PULL := 1.4
const CITY_PULL_TIME := 2.5
## Since 17 Dec 2026, where the moth flutters in from as Level 2 opens, from him: down the forest's bank behind him.
const CITY_MOTH_FROM := Vector3(-1.4, 1.5, -1.0)
## Since 18 Dec 2026, F1's "The dogs: after him": where he starts, in the back lane in front of lot 1.
const DOGS_START := Vector3(56.0, 0.02, -1.0)
## Since 19 Dec 2026, F1's "The van: at the gate": where he starts, in the back lane by the domino bins, the town's
## tasks ticked and the dogs shut in at once (dog_trap.gd `trap_now`), so the van comes (dog_van.gd). F1's "The dogs:
## restless" went with the restless dogs (CHANGE-BRIEF.md, "task 7, two dogs shut in the yards").
const VAN_START := Vector3(76.0, 0.02, -1.0)
## When he's near a camper (a node in the "camper" group), the camera leans this
## share of the way toward the camper, so you can keep watching his routine...
const LEAN := 0.3
## The tutorial's pan (camera_focus): how long the camera takes to swing over to it or
## back (real seconds), and how quickly it follows from one thing to the next.
const FOCUS_TIME := 0.6
const FOCUS_GLIDE := 4.0
## ...starting this far away and fully leaning at half of it.
const LEAN_RANGE := 9.0
## The close-up the author picked with the Tab panel for watching him sleep in the
## hollow: low, nearly straight on, 9 m away. The camera eases into it as he curls
## up and back out as he wakes. Its distance and aim already include the wheel's
## zoom, so zooming doesn't change it.
const SLEEP_CAMERA_PITCH := 10.0
const SLEEP_CAMERA_YAW := -1.0
const SLEEP_CAMERA_FOV := 14.0
const SLEEP_CAMERA_DISTANCE := 9.0
const SLEEP_CAMERA_AHEAD := 0.5
## Seconds to ease into the close-up, and back out once he wakes.
const SLEEP_CAMERA_IN := 3.0
const SLEEP_CAMERA_OUT := 1.5

## The level's music: a 16-bar loop cut from the generated forest track in
## design/music/ (see SOURCES.md). The WAV's own loop marker makes it repeat seamlessly.
const MUSIC_PATH := "res://assets/audio/music/forest-loop.wav"
## Whether the music (the Music bus: the forest loop and the lullaby) is on when the game
## starts. Off from 7 Nov 2026, as the author asked ("by default have the music off"),
## with M to turn it on; on again since 11 Nov 2026, when the author asked for the
## lullaby on the title ("the title music is the sleepy music that will always be on as
## soon as you start the game"). M still mutes it. The checks, run with their own flags,
## start with it on either way.
const MUSIC_ON_AT_START := true
## How loud the music sits under the sound effects, and its fade-in time in seconds.
## Lowered 3 dB on 6 Oct, with the effects raised 4 dB, after the author's playtest
## found the effects too quiet against it.
const MUSIC_DB := -12.0
const MUSIC_FADE_IN := 2.0
## Since 11 Nov 2026 the forest loop plays from the party's speaker (campsite.gd), as a
## sound in the world, at the author's request ("the background music we have lets update
## the same to be coming from the music system we have so we grow closer to the camp it
## increses"). MUSIC_DB is how loud it is MUSIC_NEAR metres from the speaker, a few metres
## out along the trail from the camp; it falls off 6 dB each time the distance doubles,
## so at his tree, about 41 m away, it's about 8 dB quieter. Right by the speaker it's
## never more than MUSIC_CLOSE_DB over its level, which still dips under the task's chime and
## fades for a nap as before. It stops while the speaker's off (camp_puzzles.gd; since 30 Nov 2026, shoved off its stump).
## The bubble demo has no camp: there it plays as it always did, the same everywhere.
## MUSIC_NEAR was 10 m at first; the same day it went to 16 m, when the author asked for
## the music at New Game to be "mild, but it should be audible" at his tree (it was about
## 12 dB down there).
const MUSIC_NEAR := 16.0
const MUSIC_CLOSE_DB := 3.0
## The nap music: the generated lullaby in design/music/ (MUS-THEME-SLOW), from its
## start, then round a 34 s section cut to loop seamlessly (see SOURCES.md). It fades
## in over the forest loop as he curls up in the hollow, and out as he wakes. It's
## as loud as the forest loop (both measure about -15 LUFS), so it plays at the same level.
const SLEEP_MUSIC_PATH := "res://assets/audio/music/lullaby-loop.wav"
## Since 9 Dec 2026, from when the cake's coming out (camp_finale.gd; the author: "also when it intiates the happy
## birthday music starts"): Happy Birthday, made by design/music/make_happy_birthday.py on the forest loop's beat
## (91.94 a minute, its first beat MUSIC_DOWNBEAT in, campsite.gd), in place of the forest loop from the speaker
## (`birthday_music`).
const BIRTHDAY_MUSIC_PATH := "res://assets/audio/music/happy-birthday.wav"
## Since 16 Dec 2026 (CHANGE-BRIEF.md's revision "the chase gets music of its own"; the author: "the chase still has the
## happy birth music as soon as the thing hits the head we need some other music for the chase and all", and "as soon
## as the raccon drops from the tree after the task is done this should initate"): from his drop off the bear bag's
## limb to the end's card, the chase's own music, heard wherever he is, not from the speaker (`chase_music`). It's the
## author's Suno take, "Cartoon Gallop", cut by design/music/make_chase_loop.py: from its first beat, then looping.
## CHASE_MUSIC_DB is the forest loop's level, MUSIC_DB, and a decibel for the take being 0.9 LU quieter (-15.6 LUFS to
## its -14.7), so the two are about as loud.
const CHASE_MUSIC_PATH := "res://assets/audio/music/chase-loop.wav"
const CHASE_MUSIC_DB := MUSIC_DB + 1.0
## Since 17 Dec 2026 (the author: "use this music for the city level"): Level 2's own music, the town's theme, heard
## wherever he is from its start (`_start_city_music`), fading in over MUSIC_FADE_IN, on the music's bus. It's the
## author's Suno take, "City Unknown", cut by design/music/make_city_loop.py: from its start, then round and round
## from 46.06 s to 107.76 s, 24 bars, the loop in its .import. CITY_MUSIC_DB is the forest loop's level, MUSIC_DB, and
## a decibel for the take being 1.1 LU quieter in its loop (-15.8 LUFS to its -14.7), as the chase's is.
const CITY_MUSIC_PATH := "res://assets/audio/music/city-loop.wav"
const CITY_MUSIC_DB := MUSIC_DB + 1.0
## How quickly the song from the speaker stops as the chase's music starts, on its first beat.
const SONG_OUT := 0.25
## Happy Birthday eases over the forest loop once the camp's last task is done.
const BIRTHDAY_CROSSFADE := 2.5
const SLEEP_MUSIC_DB := MUSIC_DB
const SLEEP_FADE := 3.0
const WAKE_FADE := 1.5
## Starting under the title screen, asleep: how long the lullaby takes to fade in; once
## New Game has brought the camera in, how long the prompt to wake him waits to come
## up; how long it takes to fade in or out; and how long after he's woken the key task
## comes up (THE PLAN).
const LULLABY_FADE_IN := 2.5
const WAKE_PROMPT_AFTER := 2.5
const UI_FADE := 0.8
## New Game's hand-over from the lullaby to the forest loop (start_party), in seconds: the
## lullaby eases out over NEW_GAME_LULLABY_OUT; NEW_GAME_MUSIC_AFTER in, the forest loop
## eases in over NEW_GAME_MUSIC_IN. So they overlap for 2 s, and
## it's all in by 5.5 s, as the prompt to wake him comes up (the glide takes 2.6 s, the
## prompt waits WAKE_PROMPT_AFTER more). It was one 1.5 s crossfade at first, which the
## author found "very sudden" (11 Nov 2026).
const NEW_GAME_LULLABY_OUT := 3.5
const NEW_GAME_MUSIC_AFTER := 1.5
const NEW_GAME_MUSIC_IN := 4.0
const WAKE_PROMPT := "Move to wake up"

const INPUTS := {
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"run": [KEY_SHIFT],
	"sneak": [KEY_CTRL, KEY_C],
	"grab": [KEY_E],
	"chitter": [KEY_SPACE],
	"jump": [KEY_F],
	# The occupancy map's debug view (leads_view.gd, since 10 Dec 2026). F1 and F9 are the developer menu's.
	"ai_debug": [KEY_F3],
}

var player: Player
var camera: Camera3D
var forest: Forest
var campsite: Campsite
## Level 2, built in place of the forest and the camp when it's chosen (`_ready_city`); else null.
var city: City
## Since 17 Dec 2026, the city's highway traffic (highway.gd), a child of the city; else null.
var highway: Highway
## Since 17 Dec 2026, the highway's warning marks at the screen's edge (car_marks.gd), in the city.
var car_marks: CarMarks
## Since 17 Dec 2026, his arrival on the kerb strip (city_arrival.gd), in the city.
var arrival: CityArrival
## Since 17 Dec 2026, the town's people (town_folk.gd: who hears what, who saw him), and the diner's cook (cook.gd).
var town_folk: TownFolk
var cook: Cook
## Since 18 Dec 2026, the diner's customer on its patio (customer.gd).
var customer: Customer
## Since 18 Dec 2026, the dogs (dogs.gd, dog.gd) and his scent for their noses (scent.gd), in the city; since 19 Dec
## 2026 two, and lots 1 and 2's gates to shut them in (dog_trap.gd).
var dogs: Dogs
var dog_trap: DogTrap
var scent: Scent
## Since 19 Dec 2026, the van and the officer, task 8 and the level's end (dog_van.gd, officer.gd).
var van: DogVan
## Since 20 Dec 2026, the ending at his tree, when it's the scene built (`_ready_home`).
var home: HomeEnding
var officer: Officer
## Since 19 Dec 2026, the houses' windows (house_windows.gd): lit by a loud noise, they watch the yards.
var house_windows: HouseWindows
## Since 19 Dec 2026, the town's light (town_light.gd): its streetlights lit, and in its pools he's seen half as
## far again.
var town_light: TownLight
## F1's point Level 2 starts at ("city", "dogs", "van", and since 20 Dec 2026 "gate"), for `_ready_city`.
var _city_point := ""
## Since 17 Dec 2026: how much further away the camera is just now than camera_distance and the zoom put it (1 but in the
## city, CITY_PULL on the highway), and how far it's eased out (0 to 1). Presentation: read by the camera alone.
var camera_pull := 1.0
var _pull_w := 0.0
## The level the scene starts again with: Continue's (`continue_game`), kept across the reload, as the developer
## menu's point is. Taken as the level starts, so the title after it is over Level 1 again.
static var _chosen_level := 1
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the catcher's fight can be lost"): caught in the catcher's fight, the scene starts
## again at the fight, as F1's "The van: at the gate" starts it (`finale_retry`). Since "the catcher's fight, read his
## swings", at the round he lost in (`_retry_round`, from 0), with no arrival (dog_van.gd `fight_now`).
static var _retry_fight := false
static var _retry_round := 0
var _fight_round := -1
## Effect B's driver (campfire_smoke.gd), or null without the campsite.
var campfire_smoke: CampfireSmokeDriver
## The moths round the campfire (props/moths.tscn), or null without the campsite.
var moths: Node3D
## What the game hears through: on the raccoon, turned as the camera is, so sounds in
## the world (the forest loop from the speaker, MUSIC_NEAR) are as loud as they are
## where he is, and what's on the right of the screen is heard on the right.
var _ear: AudioListener3D
var bin: RigidBody3D
var lid: RigidBody3D
var gnome: RigidBody3D
var cans: Array[RigidBody3D] = []
## The game opens at the widest camera view; the mouse wheel can zoom in from there.
var zoom := ZOOM_MAX
## The camera's settings, starting from the constants above. V in the game opens a
## panel (camera_tuner.gd) that changes them live (it was Tab until THE PLAN took Tab).
var camera_pitch := CAMERA_PITCH
var camera_yaw := CAMERA_YAW
var camera_fov := CAMERA_FOV
var camera_distance := CAMERA_DISTANCE
var camera_ahead := CAMERA_AHEAD

## Level 1's to-do list (camp_tasks.gd), ticked off by the puzzles at the campsite.
## The prototype's gnome is still about to play with, and he can still nap in his den, but
## neither is a task any more. Its bin, lid and cans by the home pine went on 8 Nov 2026 (the
## author: "remove all the bins and the small boxes near the house tree"); only the bubble
## demo's yard still has them, for its check (bubble_test.gd faces the bin).
var tasks := CampTasks.new()
## How many naps he's had in the hollow (not counting the one under the title).
var naps := 0

var _plan: PlanNote
## The tutorial at the camp (camp_tutorial.gd), or null in the tests that skip it.
var _tutorial: CampTutorial
## The cake and the end of level 1 at the camp (camp_finale.gd).
var finale: CampFinale
## The layer the UI is drawn on (THE PLAN, now TO DO, and its scraps): the tutorial's
## dark layer goes in it, under them.
var _ui_layer: CanvasLayer
## Set by the tutorial at the camp to pan the camera round it (7 Nov 2026): a point in
## the world the camera aims at instead of him, or null to go back to him. It glides
## there and back on real time (FOCUS_TIME), whatever speed the game runs at.
var camera_focus = null
## Since 20 Dec 2026, the city's catcher's arrival (dog_van.gd), which eases the focus over itself: the camera aims at it
## exactly, with no glide of its own. Over tens of metres the glide trailed the eased point by metres.
var camera_focus_exact := false
var _focus_w := 0.0
var _focus_at := Vector3.ZERO
var _tuner: CameraTuner
var _nap_time := 0.0
var _sleep_time := 0.0
## Tasks ticked off since the last frame: one chime for them all.
var _ticked := 0
var _rng := RandomNumberGenerator.new()
var _closeup := false
var _grab_test := false
var _climb_test := false
var _rest_test := false
var _tick_test := false
var _jump_test := false
var _shot_frame := 45
var _see_collision := false
var _shot_path := ""
var _frames := 0
var _zoom_now := ZOOM_MAX
## Where the camera thinks the raccoon is; it trails him slightly for smoothness.
var _anchor := Vector3.ZERO
var _music: AudioStreamPlayer3D
var _music_tween: Tween
## The forest loop underneath Happy Birthday while it crossfades in from the speaker.
var _birthday_fade_source: AudioStreamPlayer3D
var _birthday_tween: Tween
var _sleep_music: AudioStreamPlayer
## The chase's music (CHASE_MUSIC_PATH, null till it's in), and its player once the chase has started (`chase_music`).
var chase_stream: AudioStream
var _chase_music: AudioStreamPlayer
## Level 2's music (CITY_MUSIC_PATH), null in Level 1 and till it's imported (`_start_city_music`).
var _city_music: AudioStreamPlayer
var _sleep_tween: Tween
## Whether he's napping in the hollow, and how far (0..1) the camera has eased
## toward the sleeping close-up.
var _napping := false
var _sleep_view := 0.0
var _task_sound: AudioStreamPlayer
var _pause: PauseMenu
## How many times each sound effect has started, by asset ID.
var sound_counts := {}
var sprite: RaccoonSprite
var bubbles: ThoughtBubbles
## The title screen while it's up, or null. Meanwhile, how much (1..0) the camera is
## its view rather than the game's own, and that view; the game's keys wait for it.
var title: TitleScreen
var title_view := 0.0
var title_camera: Transform3D
var title_fov := 40.0
## And the title's haze (where it begins and ends, in metres, and how thick), eased
## into the level's own as the camera glides in.
var title_fog := Vector3.ZERO
var _env: Environment
var _fog := Vector3.ZERO
## True from the start under the title until he's out of the hollow. That nap isn't the
## nap task, and the key task stays hidden until he wakes.
var _first_nap := false
var _wake_prompt: Label
var _wake_tween: Tween


## Turns the keys that work while paused (Esc, M, N) into calls on the level.
class Keys extends Node:
	var level: Node

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _unhandled_input(event: InputEvent) -> void:
		if not (event is InputEventKey and event.pressed and not event.echo) or level.title:
			return
		match event.physical_keycode:
			KEY_ESCAPE:
				level.escape()
			KEY_M:
				level.toggle_mute("Music")
			KEY_N:
				level.toggle_mute("SFX")


func _enter_tree() -> void:
	setup_buses()
	for action: String in INPUTS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in INPUTS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("grab", click)


func _ready() -> void:
	var pose := ""
	var pose_left := false
	var sound_test := false
	var use_sprites := USE_SPRITES
	var bubble_demo := false
	var bubble_test := false
	var bubble_shots := ""
	var camp_test := false
	var camp_shots := ""
	var tasks_test := false
	var tasks_shots := ""
	var waves_test := false
	var waves_shots := ""
	var plan_test := false
	var plan_shots := ""
	var cones_test := false
	var cones_shots := ""
	var cone_shader_test := false
	var tutorial_test := false
	var tutorial_shots := ""
	var leaf_burst_test := false
	var fire_test := false
	var tent_test := false
	var bearbag_test := false
	var smoke_test := false
	var smoke_load_test := false
	var dev_unseen := false
	var title_mode := Array(OS.get_cmdline_user_args()).all(func(arg: String) -> bool: return arg.begins_with("--title"))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screenshot="):
			_shot_path = arg.get_slice("=", 1)
		elif arg == "--closeup":
			_closeup = true
		elif arg == "--grab-test":
			_grab_test = true
		elif arg == "--climb-test":
			_climb_test = true
		elif arg == "--rest-test":
			_rest_test = true
		elif arg == "--tick-test":
			_tick_test = true
		elif arg == "--jump-test":
			_jump_test = true
		elif arg == "--dev-unseen":
			dev_unseen = true
		elif arg == "--see-collision":
			_see_collision = true
		elif arg.begins_with("--shot-frame="):
			_shot_frame = int(arg.get_slice("=", 1))
		elif arg.begins_with("--pose="):
			pose = arg.get_slice("=", 1)
		elif arg == "--left":
			pose_left = true
		elif arg == "--sound-test":
			sound_test = true
		elif arg == "--sprites":
			use_sprites = true
		elif arg == "--bubble-demo":
			bubble_demo = true
		elif arg == "--bubble-test":
			bubble_demo = true
			bubble_test = true
		elif arg.begins_with("--bubble-shots="):
			bubble_shots = arg.get_slice("=", 1)
		elif arg == "--camp-test":
			camp_test = true
		elif arg.begins_with("--camp-shots="):
			camp_shots = arg.get_slice("=", 1)
		elif arg == "--tasks-test":
			tasks_test = true
		elif arg.begins_with("--tasks-shots="):
			tasks_shots = arg.get_slice("=", 1)
		elif arg == "--waves-test":
			waves_test = true
		elif arg.begins_with("--waves-shots="):
			waves_shots = arg.get_slice("=", 1)
		elif arg == "--plan-test":
			plan_test = true
		elif arg.begins_with("--plan-shots="):
			plan_shots = arg.get_slice("=", 1)
		elif arg == "--cones-test":
			cones_test = true
		elif arg.begins_with("--cones-shots="):
			cones_shots = arg.get_slice("=", 1)
		elif arg == "--cone-shader-test":
			cone_shader_test = true
		elif arg == "--tutorial-test":
			tutorial_test = true
		elif arg.begins_with("--tutorial-shots="):
			tutorial_shots = arg.get_slice("=", 1)
		elif arg == "--leaf-burst-test":
			leaf_burst_test = true
		elif arg == "--fire-test":
			fire_test = true
		elif arg == "--tent-test":
			tent_test = true
		elif arg == "--bearbag-test":
			bearbag_test = true
		elif arg == "--smoke-test":
			smoke_test = true
		elif arg == "--smoke-load-test":
			smoke_load_test = true
	# A start point from the developer menu or `--dev-start=` (dev_menu.gd): no title.
	var dev_point := DevMenu.take_point()
	# Since 20 Dec 2026: caught in the catcher's fight, it starts again from his arrival, the town's tasks done and the
	# dogs shut in, as F1's "The van: at the gate" has it.
	if _retry_fight:
		_retry_fight = false
		dev_point = "van"
		_fight_round = _retry_round
	# The fire's check starts as the open world does, the fire cold.
	if fire_test:
		dev_point = "free"
	# The smoke's checks: from cold, as the fire's, or burning at load.
	if smoke_test:
		dev_point = "free"
	elif smoke_load_test:
		dev_point = "fire"
	if dev_point != "":
		title_mode = false
	_rng.seed = 7
	# Since 17 Dec 2026 (CHANGE-BRIEF.md, "Level 2, the city"): Continue's level, or F1's city start, builds the city in
	# place of the forest and the camp. Under the title, and every other start, it's Level 1, as before.
	var level_n := _chosen_level
	_chosen_level = 1
	if dev_point in ["city", "dogs", "van", "gate"]:
		level_n = 2
		_city_point = dev_point
	if level_n == 2:
		_ready_city()
		return
	# Since 20 Dec 2026, the ending at his tree (CHANGE-BRIEF.md, "the city's finale", step 4): from the carrier's slam at
	# the city's open gate (`home_ending`), or F1's "Home: at his tree".
	if dev_point == "home":
		level_n = 3
	if level_n == 3:
		_ready_home()
		return
	if title_mode and not MUSIC_ON_AT_START and not Array(OS.get_cmdline_user_args()).any(
			func(arg: String) -> bool: return arg.ends_with("-test")):
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), true)

	_build_environment()
	forest = Forest.new()
	forest.night = NIGHT
	forest.clearings.assign(Campsite.CLEARINGS)
	add_child(forest)
	if NIGHT:
		add_child(NightLife.new())
	_texture_ground()
	_build_props(bubble_demo)
	# The bubble demo's yard of stand-ins stands where the campsite does.
	if not bubble_demo:
		campsite = Campsite.new()
		campsite.forest = forest
		campsite.tasks = tasks
		# Under the title the night's quiet; the party starts with New Game (start_party).
		campsite.party_from_start = not title_mode
		add_child(campsite)
		# No leads for the occupancy map while the tutorial runs (camp_leads.gd, since 10 Dec 2026).
		campsite.leads.tutorial_running = tutorial_running
		# The leaf burst listens to the bush; it writes no game state (CHANGE-BRIEF.md,
		# revised 7 Nov 2026: the wiring Step 3 needs).
		var leaf_bursts := LeafBursts.new()
		leaf_bursts.bush = campsite.bush
		# And the camp's second bush (24 Nov 2026, campsite.gd BACK_BUSH), the same listener: the same
		# effect, its settings as they are (effects/leaf_burst.tscn).
		leaf_bursts.more_bushes.append(campsite.back_bush)
		add_child(leaf_bursts)
		if sound_test or camp_test or tasks_test or waves_test or plan_test or leaf_burst_test or tent_test or bearbag_test \
				or dev_point in ["free", "fire", "cake", "run"]:
			# These skip the tutorial at the camp: everything's as it is after it.
			tasks.reveal()
			campsite.cones_on = true
	tasks.ticked.connect(_on_task_ticked)
	if campsite and dev_point in ["roast", "free", "fire", "cake", "run"]:
		tasks.done("investigate")
	if campsite and dev_point in ["free", "fire", "cake", "run"]:
		# The open world: the fire cold, as after the tutorial, or burning (camp_fire.gd).
		campsite.campfire.start_cycle(dev_point == "free")
	# Since 16 Dec 2026 the run's start too (dev_menu.gd): the chase comes once every one of the camp's tasks is done.
	if campsite and dev_point in ["cake", "run"]:
		for id: String in CAKE_START_TASKS:
			tasks.done(id)
	if campsite:
		# The smoke reads the fire; it writes no game state. After the start points, so a
		# cold start preprocesses no column (CHANGE-BRIEF.md, revised 8 Nov 2026: Effect B's
		# wiring, for Step 3).
		campfire_smoke = CampfireSmokeDriver.new()
		campfire_smoke.fire = campsite.campfire
		add_child(campfire_smoke)
		# The moths round the fire (props/moths.gd, 21 Nov 2026): like the smoke, they read the
		# fire and write no game state.
		moths = MothsScene.instantiate()
		moths.set("fire", campsite.campfire)
		add_child(moths)

	camera = Camera3D.new()
	camera.fov = CAMERA_FOV
	# Placed every frame in _process, so it isn't interpolated; it follows where
	# the raccoon is drawn instead (see _drawn).
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(camera)
	_ear = AudioListener3D.new()
	_ear.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_ear)
	_ear.make_current()
	player = Player.new()
	player.position = Forest.START
	# Side-on to the camera and turned a little toward it, so his pose reads at once.
	player.rotation.y = deg_to_rad(-122.0)
	if DEV_STARTS.has(dev_point):
		# Facing east, toward the camp.
		player.position = DEV_STARTS[dev_point]
		player.rotation.y = deg_to_rad(-90.0)
	player.camera = camera
	# The forest's trunks, and (since 10 Nov 2026) the bear bag's tree with its limb
	# (camp_bear_bag.gd), which isn't on the forest's list: the checks pick their trees
	# from that. Since 14 Dec 2026 (CHANGE-BRIEF.md, "only his tree and the bear bag's are
	# his to climb"; the author: "remove the ability to get up or climb on the trees apart
	# from the home one and the one with bear bag") only the home pine of the forest's (the
	# one with the hollow, `rest_spot`): the rest are still on its list, and solid, but not
	# his to climb.
	for tree: Dictionary in forest.climbable:
		if tree.has("rest_spot"):
			player.trees.append(tree)
	if campsite:
		player.trees.append(campsite.bear_bag.tree)
	add_child(player)
	player.sound_started.connect(_count_sound)
	if campsite:
		# The campers' "huh?" (camp_person.gd `_say_huh`).
		for person in campsite.people:
			person.sound_started.connect(_count_sound)
	if title_mode:
		# Under the title he's asleep in the hollow, and stays so until it has gone.
		_first_nap = true
		player.start_asleep(forest.rest_spot, forest.rest_exit)
		player.keep_asleep = true
		_napping = true
		_sleep_view = 1.0
	# The moth guides him to the camp, before he's first been there (props/moths.gd guide(),
	# the author's request of 22 Nov 2026): on a New Game, from when he's out of the hollow. It
	# reads him and the task, and writes nothing in the game.
	if moths and campsite and not tasks.is_done("investigate") and not campsite.in_camp(player.position):
		moths.call("guide", player, tasks)
	if use_sprites:
		# Drawn with the author's generated images; the 3D model underneath only
		# casts his shadow and carries things.
		sprite = RaccoonSprite.new()
		sprite.player = player
		sprite.camera = camera
		sprite.forced_state = pose
		sprite.forced_left = pose_left
		player.add_child(sprite)
	else:
		player.model.forced_animation = POSE_ANIMATIONS.get(pose, pose)
		if NIGHT:
			Night.tint_raccoon(player.model)
		# Before the model's first frame, while it's still at rest (see raccoon_face.gd).
		var face := RaccoonFace.new()
		face.player = player
		add_child(face)
	if sprite and _see_collision:
		# Half see-through, so `--debug-collisions` shows his capsule inside him.
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		sprite.modulate = Color(1, 1, 1, 0.45)
	bubbles = ThoughtBubbles.new()
	bubbles.player = player
	bubbles.camera = camera
	# No food thought from facing food, anywhere in the game (24 Nov 2026, the author: "remove the food
	# notation for the raccon"); only the bubble demo's yard, which checks it, still has it.
	bubbles.food_thoughts = bubble_demo
	add_child(bubbles)
	_anchor = _drawn() + PIVOT
	_place_camera()

	_task_sound = AudioStreamPlayer.new()
	_task_sound.bus = "SFX"
	_task_sound.volume_db = TASK_DONE_DB
	if ResourceLoader.exists(TASK_DONE_PATH):
		_task_sound.stream = load(TASK_DONE_PATH)
	add_child(_task_sound)
	var keys := Keys.new()
	keys.level = self
	add_child(keys)

	_build_ui()
	if campsite and not campsite.cones_on:
		_tutorial = CampTutorial.new()
		_tutorial.plan = _plan
		_tutorial.tasks = tasks
		_tutorial.campsite = campsite
		_tutorial.player = player
		_tutorial.camera = camera
		_tutorial.ui_layer = _ui_layer
		_tutorial.level = self
		add_child(_tutorial)
		# With the tutorial to come, the fire's out from the start (camp_fire.gd).
		campsite.campfire.start_out()
		if dev_point == "roast":
			_tutorial.dev_roast()
	# The cake, and how level 1 ends at the camp (camp_finale.gd, 23 Nov 2026): after the campers, the
	# raccoon and the moth, which it uses.
	if campsite:
		finale = CampFinale.new()
		finale.level = self
		finale.camp = campsite
		finale.tasks = tasks
		finale.player = player
		finale.plan = _plan
		finale.moths = moths
		add_child(finale)
		if dev_point == "cake":
			finale.fetch_now()
		# Since 16 Dec 2026: the chase from the run's mouth, the beanie on his head (camp_finale.gd `run_now`).
		elif dev_point == "run":
			finale.run_now()
	# `--dev-unseen`: after the tutorial's check just above, which reads cones_on to decide
	# whether the tutorial is still to come.
	if dev_unseen:
		if OS.is_debug_build() and campsite and dev_point in ["free", "fire", "cake"]:
			campsite.cones_on = false
			print("Dev: the campers can't see him (--dev-unseen)")
		else:
			push_warning("--dev-unseen works only in a debug run started with --dev-start=free, fire or cake")
	if OS.is_debug_build():
		var dev := DevMenu.new()
		dev.level = self
		add_child(dev)
	_start_music()
	if campsite:
		campsite.music = _music
	# Since 10 Dec 2026: at the developer menu's cake start the camp's tasks were all done before there was any music to
	# change (camp_finale.gd `_check_unlock`), so Happy Birthday takes over from the forest loop here, as it would have.
	if finale and finale.phase != CampFinale.Phase.WAIT:
		birthday_music()
	if title_mode:
		title = TitleScreen.new()
		title.level = self
		add_child(title)
	if sound_test:
		var test := SoundTest.new()
		test.level = self
		add_child(test)
	if camp_test and campsite:
		var camp_check := CampTest.new()
		camp_check.level = self
		camp_check.shots = camp_shots
		add_child(camp_check)
	if tent_test and campsite:
		var tent_check := TentTest.new()
		tent_check.level = self
		add_child(tent_check)
	if bearbag_test and campsite:
		var bag_check := BearBagTest.new()
		bag_check.level = self
		add_child(bag_check)
	if fire_test and campsite:
		var fire_check := FireTest.new()
		fire_check.level = self
		add_child(fire_check)
	if tasks_test and campsite:
		var tasks_check := TasksTest.new()
		tasks_check.level = self
		tasks_check.shots = tasks_shots
		add_child(tasks_check)
	if waves_test and campsite:
		var waves_check := WavesTest.new()
		waves_check.level = self
		waves_check.shots = waves_shots
		add_child(waves_check)
	if plan_test and campsite:
		var plan_check := PlanTest.new()
		plan_check.level = self
		plan_check.shots = plan_shots
		add_child(plan_check)
	if cones_test and campsite:
		var cones_check := ConesTest.new()
		cones_check.level = self
		cones_check.shots = cones_shots
		add_child(cones_check)
	if cone_shader_test and campsite:
		# Loaded only under its flag, so normal play doesn't load a file from tests/.
		var shader_check = load("res://tests/cone_shader_test.gd").new()
		shader_check.level = self
		add_child(shader_check)
	if tutorial_test and campsite:
		var tutorial_check = load("res://scripts/tutorial_test.gd").new()
		tutorial_check.level = self
		tutorial_check.shots = tutorial_shots
		add_child(tutorial_check)
	if leaf_burst_test and campsite:
		# Loaded only under its flag, as the cone shader's check.
		var burst_check = load("res://tests/leaf_burst_state_test.gd").new()
		burst_check.level = self
		add_child(burst_check)
	if (smoke_test or smoke_load_test) and campsite:
		# Loaded only under its flag, as the leaf burst's check.
		var smoke_check = load("res://tests/campfire_smoke_state_test.gd").new()
		smoke_check.level = self
		smoke_check.mode = "load" if smoke_load_test else "cold"
		add_child(smoke_check)
	if bubble_demo:
		var demo := BubbleDemo.new()
		demo.level = self
		add_child(demo)
		if bubble_test:
			var check := BubbleTest.new()
			check.level = self
			check.demo = demo
			check.shots = bubble_shots
			add_child(check)


func _process(delta: float) -> void:
	# Curling up in the hollow, the camera eases in close and the lullaby takes over.
	var napping := player.is_napping()
	if napping != _napping:
		_napping = napping
		if not napping and _first_nap:
			# Woken from the title's nap: New Game has handed the music over already
			# (start_party), and may still be easing it in, so it's left to finish.
			_show_ui()
		elif home == null:
			# In the ending (since 20 Dec 2026) the lullaby's played from its start already: it carries on.
			_nap_music(napping)
	# In the ending the camera stays on his tree, the van and the camper, till the van's gone (home_ending.gd lets go of
	# its focus); then it eases in on him asleep.
	var sleep_to := 1.0 if napping and not (home and camera_focus != null) else 0.0
	_sleep_view = move_toward(_sleep_view, sleep_to, delta / (SLEEP_CAMERA_IN if sleep_to > 0.0 else SLEEP_CAMERA_OUT))
	if _closeup:
		var focus := _drawn() + Vector3(0, 0.35, 0)
		camera.global_position = focus + Vector3(1.5, 0.45, -0.8)
		camera.look_at(focus)
	else:
		# Zoomed in, the camera follows more tightly, so he doesn't drift across the screen.
		var aim := _drawn() + PIVOT + _camper_lean()
		# Through a jump it stays at the height he took off from, so the view doesn't bob.
		if player.jumping:
			aim.y = player.jump_from_y + PIVOT.y
		_anchor = _anchor.lerp(aim, 1.0 - exp(-6.0 / _zoom_now * delta))
		_zoom_now = lerpf(_zoom_now, zoom, 1.0 - exp(-10.0 * delta))
		# The tutorial's pan (camera_focus), on real time.
		var real := delta / Engine.time_scale if Engine.time_scale > 0.0 else delta
		if camera_focus != null:
			if _focus_w <= 0.0:
				_focus_at = _anchor
			if camera_focus_exact:
				_focus_at = camera_focus + PIVOT
			else:
				_focus_at = _focus_at.lerp(camera_focus + PIVOT, 1.0 - exp(-FOCUS_GLIDE * real))
		_focus_w = move_toward(_focus_w, 1.0 if camera_focus != null else 0.0, real / FOCUS_TIME)
		if city:
			_pull_w = move_toward(_pull_w, _pull_to(), delta / CITY_PULL_TIME)
			camera_pull = lerpf(1.0, CITY_PULL, smoothstep(0.0, 1.0, _pull_w))
		_place_camera()
	_ear.global_transform = Transform3D(camera.global_basis, _drawn() + Vector3(0, 0.35, 0))
	if _music and campsite:
		# Right by the speaker, no more than MUSIC_CLOSE_DB over the music's level, whatever
		# that is just now (faded for a nap, dipped under the task's chime).
		_music.max_db = _music.volume_db + MUSIC_CLOSE_DB
		if _birthday_fade_source:
			_birthday_fade_source.max_db = _birthday_fade_source.volume_db + MUSIC_CLOSE_DB
	_update_see_through()
	_check_tasks(delta)

	if _shot_path != "":
		_frames += 1
		if _grab_test and _frames == 1:
			player.place(forest.bin_spot + Vector3(0, 0.02, 0.75))
		elif _grab_test and _frames == 10:
			player._grab()
		elif _grab_test and _frames == 20:
			player.place(forest.bin_spot + Vector3(-1.5, 0.02, 2.4))
		elif _climb_test and _frames == 1:
			# Onto the nearest trunk he can climb, then up it for a moment.
			var nearest: Dictionary = player.trees[0]
			for tree: Dictionary in player.trees:
				if tree.base.distance_to(player.global_position) < nearest.base.distance_to(player.global_position):
					nearest = tree
			player._start_climb(nearest)
		elif _climb_test and _frames == 20:
			Input.action_press("move_forward")
		elif _climb_test and _frames == 38:
			Input.action_release("move_forward")
		elif _rest_test and _frames == 1:
			player.rest(forest.rest_spot, forest.rest_exit)
		elif _tick_test and _frames == 1 and bin:
			bin.rotation = Vector3(PI / 2, 0, 0)
			bin.reset_physics_interpolation()
		elif _jump_test and _frames == 1:
			Input.action_press("jump")
			player.jump()
		elif _jump_test and _frames == 30:
			Input.action_release("jump")
		if _frames == _shot_frame - 15:
			# Stopped well before the quit, so the audio thread has let go of them.
			for music in [_music, _birthday_fade_source, _sleep_music, _city_music]:
				if music:
					music.stop()
			if campsite and campsite.party:
				campsite.party.stop()
		if _frames == _shot_frame:
			get_viewport().get_texture().get_image().save_png(_shot_path)
			get_tree().quit()


## Since 9 Dec 2026: Happy Birthday eases in from the speaker over the forest loop once the camp's last task is done.
## The outgoing track keeps its place and the handover waits for the last task's chime; if the speaker's down, both
## tracks stay paused together (camp_puzzles.gd `_music_off`).
func birthday_music() -> void:
	if _music == null or _chase_music or not ResourceLoader.exists(BIRTHDAY_MUSIC_PATH):
		return
	var song: AudioStream = load(BIRTHDAY_MUSIC_PATH)
	if _music.stream == song or _birthday_fade_source:
		return
	var paused := _music.stream_paused
	_birthday_fade_source = _music.duplicate() as AudioStreamPlayer3D
	_birthday_fade_source.name = "ForestMusicFade"
	_birthday_fade_source.volume_db = _music.volume_db
	add_child(_birthday_fade_source)
	_birthday_fade_source.play(_music.get_playback_position())
	_birthday_fade_source.stream_paused = paused
	_music.stream = song
	_music.volume_db = -60.0
	_music.stream_paused = paused
	_restart_music_tween()
	_restart_birthday_tween()
	# The last task's chime gets a moment to finish before the two tracks start their crossfade.
	if _ticked > 0 and not player.resting and _task_sound.stream:
		_birthday_tween.tween_interval(_task_sound.stream.get_length() + 0.5)
		_birthday_tween.tween_callback(_start_birthday_track)
	else:
		_start_birthday_track()
	var level_db := -60.0 if _napping else MUSIC_DB
	_crossfade(_birthday_tween, _birthday_fade_source, -60.0, BIRTHDAY_CROSSFADE)
	_crossfade(_birthday_tween, _music, level_db, BIRTHDAY_CROSSFADE)
	_birthday_tween.tween_callback(_finish_birthday_crossfade.bind(_birthday_fade_source))


func _start_birthday_track() -> void:
	if _music == null or _music.playing:
		return
	var paused := _music.stream_paused
	_music.play(0.0)
	_music.stream_paused = paused


func _restart_birthday_tween() -> void:
	if _birthday_tween:
		_birthday_tween.kill()
	_birthday_tween = create_tween()
	_birthday_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)


func _finish_birthday_crossfade(source: AudioStreamPlayer3D) -> void:
	if source == null:
		return
	source.stop()
	source.queue_free()
	if _birthday_fade_source == source:
		_birthday_fade_source = null


## Since 16 Dec 2026, from his drop off the bear bag's limb after it's landed on her head (camp_finale.gd `_fallen`, as
## he's sent for the beanie), or from the chase's start (`_start_chase`, for F1's run start): the song from the speaker
## stops, over SONG_OUT, and the chase's own music starts from its first beat, everywhere alike, on the music's bus (so
## muffled while paused, at the Music volume, muted by M), playing on till the level goes back to the title. Once only.
## Without its file, only the song stops.
func chase_music() -> void:
	if _chase_music:
		return
	_chase_music = AudioStreamPlayer.new()
	_chase_music.stream = chase_stream
	_chase_music.volume_db = -60.0
	_chase_music.bus = "Music"
	_chase_music.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_chase_music)
	if _birthday_tween:
		_birthday_tween.kill()
	if _music:
		_restart_music_tween()
		_music_tween.tween_property(_music, "volume_db", -60.0, SONG_OUT)
		_music_tween.tween_callback(_music.stop)
		if _birthday_fade_source:
			var fading := _birthday_fade_source
			_music_tween.parallel().tween_property(fading, "volume_db", -60.0, SONG_OUT)
			_music_tween.tween_callback(_finish_birthday_crossfade.bind(fading))
	if chase_stream:
		_chase_music.volume_db = CHASE_MUSIC_DB
		_chase_music.play()


## True once the chase's music has taken over from the song (`chase_music`), whether or not it's in yet.
func chase_music_on() -> bool:
	return _chase_music != null


## The end's fade and card (camp_finale.gd `_end`): the chase's music eases out over `time`, so it's quiet by the title.
func chase_music_out(time: float) -> void:
	if _chase_music == null or not _chase_music.playing:
		return
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_ease_music(tween, _chase_music, -60.0, time)


## Since 19 Dec 2026, Level 2's end (dog_van.gd): its music eased out under the fade and the card, as the chase's is
## under Level 1's (`chase_music_out`), so it's quiet by the title.
func city_music_out(time: float) -> void:
	if _city_music == null or not _city_music.playing:
		return
	if _music_tween:
		_music_tween.kill()
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_ease_music(tween, _city_music, -60.0, time)


## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale's step 3 again, the open gate"): the van gone, the town's
## music up `db` over `time`, as if he's safe (dog_van.gd), and staying up till it stops dead.
func city_music_swell(db: float, time: float) -> void:
	if _city_music == null or not _city_music.playing:
		return
	_restart_music_tween()
	_music_tween.tween_property(_city_music, "volume_db", CITY_MUSIC_DB + db, time)


## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale", step 3): the carrier's door slams on him, and the town's
## music stops dead (van_trap.gd).
func city_music_stop() -> void:
	if _music_tween:
		_music_tween.kill()
	if _city_music:
		_city_music.stop()


## Level 2's music (CITY_MUSIC_PATH): from its start, everywhere alike, on the music's bus (so muffled while paused, at
## the Music volume, muted by M), fading in over MUSIC_FADE_IN and looping till the level goes back to the title.
## Without its file, Level 2 runs without music.
func _start_city_music() -> void:
	if not ResourceLoader.exists(CITY_MUSIC_PATH):
		push_warning("The city's music isn't imported yet: %s" % CITY_MUSIC_PATH)
		return
	_city_music = AudioStreamPlayer.new()
	_city_music.stream = load(CITY_MUSIC_PATH)
	_city_music.volume_db = -60.0
	_city_music.bus = "Music"
	_city_music.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_city_music)
	_city_music.play()
	_restart_music_tween()
	_music_tween.tween_property(_city_music, "volume_db", CITY_MUSIC_DB, MUSIC_FADE_IN)


## Starts the forest loop with a soft fade-in, from the party's speaker (MUSIC_NEAR). If
## the WAV hasn't been imported yet (the editor or the Play launcher does that), the game
## runs without music.
func _start_music() -> void:
	if ResourceLoader.exists(CHASE_MUSIC_PATH):
		chase_stream = load(CHASE_MUSIC_PATH)
	if not ResourceLoader.exists(MUSIC_PATH):
		push_warning("The music isn't imported yet: %s" % MUSIC_PATH)
		return
	_music = AudioStreamPlayer3D.new()
	_music.stream = load(MUSIC_PATH)
	_music.volume_db = -60.0
	_music.bus = "Music"
	# It keeps playing, muffled, while the game is paused.
	_music.process_mode = Node.PROCESS_MODE_ALWAYS
	if campsite:
		_music.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		_music.unit_size = MUSIC_NEAR
		# The player's distance filter goes by its level as well as the distance, so at
		# MUSIC_DB it would dull the music even at the camp: off, so it sounds as it did.
		_music.attenuation_filter_db = 0.0
	else:
		_music.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		_music.panning_strength = 0.0
	add_child(_music)
	if campsite:
		# Halfway up the speaker.
		_music.global_position = campsite.puzzles.speaker.global_position + Vector3(0, 0.3, 0)
	_music.play()
	# Starting asleep, it stays right down under the lullaby until he wakes (_nap_music).
	if not _first_nap:
		_music_tween = create_tween()
		_music_tween.tween_property(_music, "volume_db", MUSIC_DB, MUSIC_FADE_IN)
	if not ResourceLoader.exists(SLEEP_MUSIC_PATH):
		push_warning("The nap music isn't imported yet: %s" % SLEEP_MUSIC_PATH)
		return
	_sleep_music = AudioStreamPlayer.new()
	_sleep_music.stream = load(SLEEP_MUSIC_PATH)
	_sleep_music.volume_db = -60.0
	_sleep_music.bus = "Music"
	_sleep_music.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_sleep_music)
	if _first_nap:
		# Asleep under the title: the lullaby is the title's music.
		_sleep_music.play()
		_restart_sleep_tween()
		_sleep_tween.tween_property(_sleep_music, "volume_db", SLEEP_MUSIC_DB, LULLABY_FADE_IN)


## As he curls up, the lullaby starts from its beginning and fades in while the
## forest loop fades right down (it keeps playing, so it comes back where it was);
## as he wakes, it's the other way round.
func _nap_music(napping: bool) -> void:
	var time := SLEEP_FADE if napping else WAKE_FADE
	if _birthday_fade_source and _birthday_tween:
		_start_birthday_track()
		_restart_birthday_tween()
		_crossfade(_birthday_tween, _birthday_fade_source, -60.0, time)
		_crossfade(_birthday_tween, _music, -60.0 if napping else MUSIC_DB, time)
		_birthday_tween.tween_callback(_finish_birthday_crossfade.bind(_birthday_fade_source))
	elif _music:
		_restart_music_tween()
		_crossfade(_music_tween, _music, -60.0 if napping else MUSIC_DB, time)
	if _sleep_music == null:
		return
	_restart_sleep_tween()
	if napping:
		_sleep_music.volume_db = -60.0
		_sleep_music.play()
		_crossfade(_sleep_tween, _sleep_music, SLEEP_MUSIC_DB, time)
	else:
		_crossfade(_sleep_tween, _sleep_music, -60.0, time)
		_sleep_tween.tween_callback(_sleep_music.stop)


## The ending's last card returns to the title's music: the same looping lullaby used under the title, restarted at its
## proper level so an ending scene that began outside title mode cannot leave it playing silently at -60 dB.
func start_title_music() -> void:
	if _sleep_music == null:
		if not ResourceLoader.exists(SLEEP_MUSIC_PATH):
			push_warning("The title music isn't imported yet: %s" % SLEEP_MUSIC_PATH)
			return
		_sleep_music = AudioStreamPlayer.new()
		_sleep_music.stream = load(SLEEP_MUSIC_PATH)
		_sleep_music.bus = "Music"
		_sleep_music.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_sleep_music)
	_restart_sleep_tween()
	_sleep_music.volume_db = -60.0
	_sleep_music.play(0.0)
	_sleep_tween.tween_property(_sleep_music, "volume_db", SLEEP_MUSIC_DB, LULLABY_FADE_IN)


## Fades `music` to `to_db` evenly in power rather than in decibels, so while one
## track fades out and the other in they stay as loud together, with no dip between.
## `music` is either player: the forest loop (3D) or the lullaby.
func _crossfade(tween: Tween, music, to_db: float, time: float) -> void:
	var from := pow(db_to_linear(music.volume_db), 2.0)
	var to := pow(db_to_linear(to_db), 2.0)
	tween.tween_method(func(t: float) -> void:
		music.volume_db = maxf(linear_to_db(sqrt(lerpf(from, to, t))), -60.0), 0.0, 1.0, time)


## Fades `music` (either player) to `to_db` gently: its loudness eases out of where it is
## and into where it's going (a sine ease on the amplitude), so nothing jumps in or drops
## away. For New Game's hand-over (start_party); the nap's crossfades are above.
func _ease_music(tween: Tween, music, to_db: float, time: float) -> void:
	var from := db_to_linear(music.volume_db)
	var to := db_to_linear(to_db)
	var fade := tween.tween_method(func(amp: float) -> void:
		music.volume_db = maxf(linear_to_db(amp), -60.0), from, to, time)
	fade.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _restart_sleep_tween() -> void:
	if _sleep_tween:
		_sleep_tween.kill()
	_sleep_tween = create_tween()
	_sleep_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)


# --- Sound -------------------------------------------------------------------

## Music and effects get buses of their own, so each can be muted on its own.
## The music bus has a low-pass filter, switched on only while paused. The title screen
## (title_screen.gd) sets them up the same way first.
static func setup_buses() -> void:
	for bus_name: String in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) != -1:
			continue
		AudioServer.add_bus()
		var index := AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, "Master")
		if bus_name == "Music":
			var muffle := AudioEffectLowPassFilter.new()
			muffle.cutoff_hz = PAUSE_CUTOFF_HZ
			AudioServer.add_bus_effect(index, muffle)
			AudioServer.set_bus_effect_enabled(index, 0, false)


func _count_sound(id: String) -> void:
	sound_counts[id] = sound_counts.get(id, 0) + 1


## The chime for a ticked-off task, with the forest loop dipping under it. It never
## plays while he's in the hollow (_check_tasks), so the lullaby never dips.
func _play_task_sound() -> void:
	if _task_sound.stream == null:
		return
	_task_sound.play()
	_count_sound("SFX-TASK-DONE")
	# In Level 2, its music dips under the chime as Level 1's does.
	if _city_music:
		_restart_music_tween()
		_music_tween.tween_property(_city_music, "volume_db", CITY_MUSIC_DB - DUCK_DB, 0.1)
		_music_tween.tween_interval(_task_sound.stream.get_length())
		_music_tween.tween_property(_city_music, "volume_db", CITY_MUSIC_DB, 0.4)
		return
	# Not once the chase's music has taken over (the bear bag's task, ticked as it lands on her head): the song's
	# stopping, and the chase's music doesn't dip.
	if _music == null or _chase_music:
		return
	_restart_music_tween()
	var music := _birthday_fade_source if _birthday_fade_source else _music
	_music_tween.tween_property(music, "volume_db", MUSIC_DB - DUCK_DB, 0.1)
	_music_tween.tween_interval(_task_sound.stream.get_length())
	_music_tween.tween_property(music, "volume_db", MUSIC_DB, 0.4)


func _restart_music_tween() -> void:
	if _music_tween:
		_music_tween.kill()
	_music_tween = create_tween()
	# The fades carry on while paused, like the music itself.
	_music_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)


## Esc: pauses the game, or carries on. Not while the tutorial at the camp runs: it holds
## the game already, until Tab. On the pause page's keys, Esc turns back to its first page
## instead (pause_menu.gd).
func escape() -> void:
	if _pause.on_keys():
		_pause.back()
	elif not tutorial_running():
		toggle_pause()


## Pauses the game, or carries on. The music keeps playing, muffled and quieter; the
## effects pause with the game. Since 16 Dec 2026 the pause page (pause_menu.gd) comes up
## in place of the word "Paused", and the TO DO list (with its scraps) is out of sight
## behind it till the game carries on.
func toggle_pause() -> void:
	var tree := get_tree()
	tree.paused = not tree.paused
	var music := AudioServer.get_bus_index("Music")
	AudioServer.set_bus_effect_enabled(music, 0, tree.paused)
	AudioServer.set_bus_volume_db(music, -PAUSE_DB if tree.paused else 0.0)
	_pause.set_open(tree.paused)
	if _plan:
		_plan.visible = not tree.paused


## What's chosen on the pause page: carry on, mute the music or the effects or bring them
## back (as M and N), or back to the title.
func _on_pause_chosen(item: String) -> void:
	match item:
		"resume":
			toggle_pause()
		"music":
			toggle_mute("Music")
		"effects":
			toggle_mute("SFX")
		"title":
			quit_to_title()


## The pause page's Quit to title: the game carries on, its music as it was, and the level
## starts again under the title, as at the finale's end.
func quit_to_title() -> void:
	if get_tree().paused:
		toggle_pause()
	finale_over()


## True while the tutorial at the camp holds the game (slowed, behind its dark layer).
func tutorial_running() -> bool:
	return _tutorial != null and _tutorial.running()


## True once he can see the party (7 Nov 2026: the author, "he sees the music system, he
## can see like okay, this is the main area"): its speaker well on the screen, or him
## well into the camp's clearing whichever way the camera looks.
func _sees_party() -> bool:
	var at := player.global_position
	if Vector2(at.x, at.z).distance_to(Forest.CAMP) < Forest.CAMP_RADIUS - 3.0:
		return true
	if campsite.puzzles == null or campsite.puzzles.speaker == null:
		return false
	var speaker: Vector3 = campsite.puzzles.speaker.global_position
	if camera.is_position_behind(speaker):
		return false
	var view := get_viewport().get_visible_rect().size
	return Rect2(view * 0.12, view * 0.76).has_point(camera.unproject_position(speaker))


## M or N: mutes or unmutes the music or the effects. Only the buses change, so
## nothing in the game depends on it.
func toggle_mute(bus_name: String) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_mute(index, not AudioServer.is_bus_mute(index))


# --- Ground ------------------------------------------------------------------

## Puts the generated grass texture on the forest floor, mapped in world space.
func _texture_ground() -> void:
	if not GROUND_TEXTURE:
		return
	if forest.ground == null or not ResourceLoader.exists(GROUND_PATH):
		push_warning("The ground texture isn't imported yet: %s" % GROUND_PATH)
		return
	var img := (load(GROUND_PATH) as Texture2D).get_image()
	if img.is_compressed():
		img.decompress()
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.albedo_color = GROUND_TINT
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE / GROUND_TILE
	mat.roughness = 1.0
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	forest.ground.material_override = mat


## The aim point and the distance both scale with the zoom, so zooming slides the
## camera along its line to the raccoon and he stays put on screen. While he naps
## it blends, eased, into the sleeping close-up, swinging round him rather than
## cutting across.
func _place_camera() -> void:
	var w := smoothstep(0.0, 1.0, _sleep_view)
	var pitch := deg_to_rad(lerpf(camera_pitch, SLEEP_CAMERA_PITCH, w))
	var distance := lerpf(camera_distance * _zoom_now * camera_pull, SLEEP_CAMERA_DISTANCE, w)
	var ahead := lerpf(camera_ahead * _zoom_now * camera_pull, SLEEP_CAMERA_AHEAD, w)
	# From the raccoon toward the camera, along the ground; yaw 0 looks north (-Z).
	var back := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(lerpf(camera_yaw, SLEEP_CAMERA_YAW, w)))
	var focus := _anchor.lerp(_focus_at, smoothstep(0.0, 1.0, _focus_w)) - back * ahead
	camera.fov = lerpf(camera_fov, SLEEP_CAMERA_FOV, w)
	camera.global_position = focus + (back * cos(pitch) + Vector3.UP * sin(pitch)) * distance
	camera.look_at(focus)
	# Under the title, its view; as New Game glides in, between the two.
	if title_view > 0.0:
		camera.global_transform = camera.global_transform.interpolate_with(title_camera, title_view)
		camera.fov = lerpf(camera.fov, title_fov, title_view)
		_set_fog(_fog.lerp(title_fog, title_view))
	elif city:
		var extra := camera_distance * _zoom_now * (camera_pull - 1.0)
		_set_fog(_fog + Vector3(extra, extra, 0.0))


## Since 17 Dec 2026, the moth's way in Level 2 (props/moths.gd guide_along()): from where he opens, east over the
## highway to the town fence's gap, and on across the frontage road to the back lane's mouth, by its streetlight.
func city_moth_way() -> PackedVector2Array:
	return PackedVector2Array([Vector2(city.start.x, city.start.z), Vector2(City.fence_x() + 1.5, City.GAP_Z),
		Vector2(Town.LANE.position.x + 0.5, Town.LANE.get_center().y)])


## Since 17 Dec 2026, the city: 1 (pulled back) while he's west of the town fence, the highway's side, 0 past it.
func _pull_to() -> float:
	return 1.0 if player.global_position.x < City.fence_x() else 0.0


func _set_fog(fog: Vector3) -> void:
	_env.fog_depth_begin = fog.x
	_env.fog_depth_end = fog.y
	_env.fog_density = fog.z


## Where the raccoon is drawn this frame. He moves in physics ticks (60 a second)
## and is drawn between them (physics interpolation), so anything placed every frame
## follows this rather than his position, or he shakes on a faster screen.
func _drawn() -> Vector3:
	return player.get_global_transform_interpolated().origin


## How far to shift the camera's aim toward the nearest camper.
func _camper_lean() -> Vector3:
	var lean := Vector3.ZERO
	var nearest := LEAN_RANGE
	for camper: Node3D in get_tree().get_nodes_in_group("camper"):
		var to_camper := camper.global_position - _drawn()
		to_camper.y = 0.0
		if to_camper.length() < nearest:
			nearest = to_camper.length()
			lean = to_camper * LEAN * smoothstep(LEAN_RANGE, LEAN_RANGE * 0.5, nearest)
	return lean


func _input(event: InputEvent) -> void:
	if title:
		return
	# Before the UI sees it, which would use Tab to move focus. Tab brings THE PLAN up
	# or puts it away; V shows or hides the camera panel.
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_TAB:
		if _plan:
			_plan.toggle()
		get_viewport().set_input_as_handled()
	elif event.physical_keycode == KEY_V:
		_tuner.visible = not _tuner.visible
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if title:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom = clampf(zoom / 1.15, ZOOM_MIN, ZOOM_MAX)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = clampf(zoom * 1.15, ZOOM_MIN, ZOOM_MAX)


# --- Tasks -----------------------------------------------------------------

func _check_tasks(delta: float) -> void:
	# Sneaking into the den and keeping still sends him up into the hollow to sleep;
	# two seconds asleep there counts as a nap (the one under the title doesn't).
	if player.resting:
		if player.model.sleep >= 1.0 and not _first_nap:
			if _sleep_time <= 2.0 and _sleep_time + delta > 2.0:
				naps += 1
			_sleep_time += delta
	else:
		_first_nap = false
		_sleep_time = 0.0
		var still := Vector2(player.velocity.x, player.velocity.z).length() < 0.1
		var napping := forest != null and player.sneaking and still and not player.climbing and _in_den(player)
		_nap_time = _nap_time + delta if napping else 0.0
		if _nap_time > 1.0:
			_nap_time = 0.0
			player.rest(forest.rest_spot, forest.rest_exit)

	# The first task, following the party's music, is done once he's at the camp; and
	# the tutorial there starts once he can see the party (camp_tutorial.gd).
	if campsite and not tasks.is_done("investigate") and campsite.in_camp(player.global_position):
		tasks.done("investigate")
	if _tutorial and tasks.is_done("investigate") and _tutorial.step == CampTutorial.Step.WAITING and _sees_party():
		_tutorial.begin()

	# The camp's puzzles tick tasks off (camp_tasks.gd). The sound follows the change in
	# state, never the other way round. One chime a frame, however many tasks finish
	# together; and none in his sleep (the author asked): a task done while he's in the
	# hollow ticks off silently. THE PLAN (plan_note.gd) crosses them off itself.
	if _ticked > 0:
		if not player.resting:
			_play_task_sound()
		_ticked = 0


## A task ticked off: its chime (above), but not for following the music to the camp,
## so there's no chime as he gets there (the author, 8 Nov 2026: "remove the laugh as
## well when he reaches the camp").
func _on_task_ticked(id: String) -> void:
	if id != "investigate":
		_ticked += 1


## Away with the camper's beanie, past "To be continued" (camp_finale.gd): back to the title, as the
## developer menu restarts the level.
func finale_over() -> void:
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()


## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the catcher's fight can be lost: netted three times, caught, and the fight
## again"): caught in the fight (van_trap.gd), the scene starts again at the fight, from the catcher's arrival.
func finale_retry(round := 0) -> void:
	_retry_fight = true
	_retry_round = round
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()


## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale", step 4): shut in the carrier at the city's open gate
## (van_trap.gd), the scene starts again as the ending at his tree (`_ready_home`). The save's left at Level 2.
func home_ending() -> void:
	_chosen_level = 3
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()


## Since 17 Dec 2026, the title's Continue (title_screen.gd): the scene starts again with level `n` chosen, from its
## start, as the developer menu restarts it at a point (CHANGE-BRIEF.md, "Level 2, the city", C2).
func continue_game(n: int) -> void:
	_chosen_level = n
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()


## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale", step 4, home at his tree; STORYBOARD.md panel 14): the
## ending, out of the player's hands (home_ending.gd). Level 1's forest, its night life and its props round his tree, his
## home pine his one tree, no camp; him with the beanie on (worn_beanie.gd), in the carrier; the camera pulled back
## (HOME_PULL) and held on his tree, the van and the camper (HOME_AT) till the van's gone; the lullaby from its start,
## the theme slow and gentle (the storyboard's MUS-THEME-SLOW for panel 14). The pause page and M and N as ever; no TO DO
## list.
func _ready_home() -> void:
	_build_environment()
	forest = Forest.new()
	forest.night = NIGHT
	forest.clearings.assign(Campsite.CLEARINGS)
	add_child(forest)
	if NIGHT:
		add_child(NightLife.new())
	_texture_ground()
	_build_props(false)
	camera = Camera3D.new()
	camera.fov = CAMERA_FOV
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(camera)
	_ear = AudioListener3D.new()
	_ear.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_ear)
	_ear.make_current()
	player = Player.new()
	player.position = HomeEnding.CARRIER_AT
	player.camera = camera
	for tree: Dictionary in forest.climbable:
		if tree.has("rest_spot"):
			player.trees.append(tree)
	add_child(player)
	WornBeanie.new().put_on(player)
	player.sound_started.connect(_count_sound)
	if NIGHT:
		Night.tint_raccoon(player.model)
	var face := RaccoonFace.new()
	face.player = player
	add_child(face)
	bubbles = ThoughtBubbles.new()
	bubbles.player = player
	bubbles.camera = camera
	bubbles.food_thoughts = false
	add_child(bubbles)
	home = HomeEnding.new()
	home.level = self
	home.player = player
	add_child(home)
	_anchor = _drawn() + PIVOT
	camera_pull = HOME_PULL
	camera_focus = HomeEnding.CAMERA_AT
	camera_focus_exact = true
	_focus_at = HomeEnding.CAMERA_AT + PIVOT
	_focus_w = 1.0
	_place_camera()
	if ResourceLoader.exists(SLEEP_MUSIC_PATH):
		_sleep_music = AudioStreamPlayer.new()
		_sleep_music.stream = load(SLEEP_MUSIC_PATH)
		_sleep_music.volume_db = -60.0
		_sleep_music.bus = "Music"
		_sleep_music.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_sleep_music)
		_sleep_music.play()
		_restart_sleep_tween()
		_sleep_tween.tween_property(_sleep_music, "volume_db", SLEEP_MUSIC_DB, LULLABY_FADE_IN)
	var keys := Keys.new()
	keys.level = self
	add_child(keys)
	_build_ui()
	# No TO DO list in the ending.
	_plan.queue_free()
	_plan = null
	if OS.is_debug_build():
		var dev := DevMenu.new()
		dev.level = self
		add_child(dev)


## Since 17 Dec 2026 (CHANGE-BRIEF.md, "Level 2, the city", phase 1): Level 2 in place of the forest and the camp, in its
## own coordinates (city.gd). The camera, the screen, the pause page and the night are as Level 1's; no title, no TO DO
## page yet (phase 2), and no music yet (the town's theme is phase 8). He opens where Level 1's roll left him, a step
## back onto the verge, facing the road. Since 17 Dec 2026 it has its music, ahead of phase 8 (`_start_city_music`).
func _ready_city() -> void:
	_build_environment()
	city = City.new()
	add_child(city)
	camera = Camera3D.new()
	camera.fov = CAMERA_FOV
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(camera)
	_ear = AudioListener3D.new()
	_ear.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_ear)
	_ear.make_current()
	player = Player.new()
	player.position = city.start
	# Facing east, the road and the town.
	player.rotation.y = deg_to_rad(-90.0)
	player.camera = camera
	player.trees.assign(city.trees)
	add_child(player)
	# Since 17 Dec 2026, the beanie he took in Level 1's chase, part of him in Level 2: on his head, never let go of
	# (worn_beanie.gd); and the key prompts, as the camp's (camp_input.gd, with no camp): the squeezes' Ctrl.
	WornBeanie.new().put_on(player)
	var prompts := CampInput.new()
	prompts.player = player
	add_child(prompts)
	# Since 17 Dec 2026, the highway's traffic, which can hit him (CHANGE-BRIEF.md, "what phase 2 of the city builds, its
	# first piece, the traffic").
	highway = Highway.new()
	highway.name = "Highway"
	highway.player = player
	city.add_child(highway)
	# Since 17 Dec 2026, the culvert under it, which he can sneak through (culvert.gd).
	city.culvert.player = player
	player.sound_started.connect(_count_sound)
	if NIGHT:
		Night.tint_raccoon(player.model)
	var face := RaccoonFace.new()
	face.player = player
	add_child(face)
	bubbles = ThoughtBubbles.new()
	bubbles.player = player
	bubbles.camera = camera
	bubbles.food_thoughts = false
	add_child(bubbles)
	_anchor = _drawn() + PIVOT
	# He opens on the verge, so the camera opens pulled back (CITY_PULL).
	_pull_w = _pull_to()
	camera_pull = lerpf(1.0, CITY_PULL, _pull_w)
	_place_camera()
	# Since 17 Dec 2026, a mark at the screen's edge where a car's coming, WARN before it's in view (car_marks.gd), under the
	# level's own UI, as the thought bubbles are.
	var marks_layer := CanvasLayer.new()
	marks_layer.layer = 0
	add_child(marks_layer)
	car_marks = CarMarks.new()
	car_marks.camera = camera
	car_marks.highway = highway
	marks_layer.add_child(car_marks)
	_task_sound = AudioStreamPlayer.new()
	_task_sound.bus = "SFX"
	_task_sound.volume_db = TASK_DONE_DB
	if ResourceLoader.exists(TASK_DONE_PATH):
		_task_sound.stream = load(TASK_DONE_PATH)
	add_child(_task_sound)
	_start_city_music()
	var keys := Keys.new()
	keys.level = self
	add_child(keys)
	# Since 17 Dec 2026, the city's tasks, on the TO DO page as Level 1's (city_tasks.gd), the road's at the bottom.
	tasks = CityTasks.new()
	tasks.ticked.connect(_on_task_ticked)
	# F1's starts past the arrival tick their tasks before the TO DO list is built, as Level 1's do (since 20 Dec 2026, at
	# the author's word, "it should be similar to what we have in the forest level"): the list comes up with them crossed
	# off, with no scrap for each at the bottom of the screen.
	if _city_point in ["dogs", "van", "gate"]:
		tasks.done("road")
		tasks.reveal()
		if _city_point != "dogs":
			for task: Dictionary in tasks.list:
				if task.get("town", false):
					tasks.done(task.id)
	_build_ui()
	arrival = CityArrival.new()
	arrival.player = player
	arrival.tasks = tasks
	arrival.plan = _plan
	add_child(arrival)
	# Since 17 Dec 2026, the moth (props/moths.gd): it flutters down the bank to him as Level 2 opens and leads him on
	# toward the town fence's gap, till MOTH_AT into his arrival; then it leaves him for the streetlight at the back
	# lane's mouth (town.gd `streetlight`), its home from then on (CHANGE-BRIEF.md, "what phase 2 of the city builds, the
	# moth at the streetlight").
	moths = MothsScene.instantiate()
	moths.set("fire", city.town.streetlight)
	add_child(moths)
	moths.call("guide_along", player, city_moth_way(), arrival.moth_free, Callable(), CITY_MOTH_FROM)
	# Since 17 Dec 2026, the town's people: who hears what and who saw him (town_folk.gd), the diner's cook (cook.gd) and
	# its yard (diner.gd, city.gd's); and his leap when caught, on the flat (player.gd `slope`). CHANGE-BRIEF.md, "what
	# phase 3 of the city builds, its first piece, the cook and the dumpster".
	player.slope = false
	town_folk = TownFolk.new()
	town_folk.player = player
	town_folk.tasks = tasks
	add_child(town_folk)
	cook = Cook.new()
	cook.folk = town_folk
	cook.player = player
	cook.diner = city.diner
	city.add_child(cook)
	town_folk.people.append(cook)
	city.diner.folk = town_folk
	city.diner.tasks = tasks
	city.diner.player = player
	city.diner.cook = cook
	city.diner.food.camp = town_folk
	# Since 17 Dec 2026, the domino bins in the back lane, task 6 (lane_bins.gd, city.gd's): heard by the town, ticked on
	# its list.
	city.lane_bins.folk = town_folk
	city.lane_bins.tasks = tasks
	# Since 18 Dec 2026, the diner's patio and its customer, task 2 (diner_patio.gd, city.gd's; customer.gd): she calls the
	# cook out. CHANGE-BRIEF.md, "what phase 3 of the city builds, the customer and the pie".
	city.patio.tasks = tasks
	city.patio.player = player
	city.patio.food = city.diner.food
	# Since 19 Dec 2026, the houses' windows (house_windows.gd): lit by a loud noise, they watch the yards, snap him and
	# call out.
	house_windows = HouseWindows.new()
	house_windows.folk = town_folk
	house_windows.player = player
	city.add_child(house_windows)
	# Since 19 Dec 2026, the town's light (town_light.gd): the streetlights lit, and the pools he's seen half as far
	# again in, standing, by the town's people and the tiny dog.
	town_light = TownLight.new()
	town_light.name = "TownLight"
	town_light.player = player
	city.add_child(town_light)
	town_light.watch(city, house_windows)
	# Since 20 Dec 2026, the car park's shopping cart (car_park.gd, city.gd's): its alarms and its crash heard by the town,
	# its task on the list, and him to push it. CHANGE-BRIEF.md, "what the city builds, the car park's shopping cart".
	city.car_park.folk = town_folk
	city.car_park.tasks = tasks
	city.car_park.player = player
	customer = Customer.new()
	customer.folk = town_folk
	customer.player = player
	customer.patio = city.patio
	customer.cook = cook
	city.add_child(customer)
	# Since 19 Dec 2026, the town's photos and posters (town_fame.gd, built by city.gd before the town): the windows'
	# photos and the customer's, and a poster of him in the beanie on the nearest lamppost for every 3.
	var fame: Node = city.get("town_fame")
	if fame:
		fame.folk = town_folk
		fame.watch_windows(house_windows)
		fame.watch_phone("the customer", customer.eyes, customer.phone)
	# Since 18 Dec 2026, his scent and the three dogs (scent.gd, dogs.gd, dog.gd), who hear the town's noises as its people
	# do. CHANGE-BRIEF.md, "what phase 5 of the city builds, its third piece, the dogs in the town".
	scent = Scent.new()
	scent.name = "Scent"
	scent.player = player
	city.add_child(scent)
	dogs = Dogs.new()
	dogs.name = "Dogs"
	dogs.player = player
	dogs.folk = town_folk
	dogs.scent = scent
	dogs.tasks = tasks
	dogs.trees.assign(city.trees)
	city.add_child(dogs)
	town_folk.people.append_array(dogs.dogs)
	# Since 19 Dec 2026, task 7: lots 1 and 2's gates shut on the dogs with E (dog_trap.gd). CHANGE-BRIEF.md, "task 7,
	# two dogs shut in the yards".
	dog_trap = DogTrap.new()
	dog_trap.name = "DogTrap"
	dog_trap.town = city.town
	dog_trap.dogs = dogs
	dog_trap.player = player
	dog_trap.folk = town_folk
	city.add_child(dog_trap)
	# Since 19 Dec 2026, the van and the officer, task 8 and the level's end (dog_van.gd, officer.gd): the town's
	# tasks done (since "task 7, two dogs shut in the yards", the dogs shut in among them), the van comes across the
	# east gate, outside it; the officer comes in and stands guard, and under the van is the way on. CHANGE-BRIEF.md,
	# "what phase 6 of the city builds, the van, the officer and the level's end".
	officer = Officer.new()
	officer.folk = town_folk
	officer.player = player
	city.add_child(officer)
	town_folk.people.append(officer)
	van = DogVan.new()
	van.name = "DogVan"
	van.tasks = tasks
	van.player = player
	van.dogs = dogs
	van.officer = officer
	van.gate = city.town.east_gate
	van.level = self
	city.add_child(van)
	officer.van = van
	# F1's "The dogs: after him": in the back lane, his arrival over, the dogs loose (dogs.gd `wake`). Since 19 Dec 2026,
	# F1's "The van: at the gate": the same, all of the town's tasks ticked and the dogs shut in at once, one in each
	# yard (dog_trap.gd `trap_now`), so the van comes (CHANGE-BRIEF.md, "task 7, two dogs shut in the yards").
	if _city_point in ["dogs", "van", "gate"]:
		player.place(DOGS_START if _city_point == "dogs" else VAN_START)
		player.rotation.y = deg_to_rad(-90.0)
		arrival.arrived = true
		if _city_point == "dogs":
			dogs.wake()
		else:
			dog_trap.trap_now()
		# Since 20 Dec 2026 ("the catcher's fight, read his swings"): caught for real, the round he lost in again, the van
		# parked, no arrival (dog_van.gd `fight_now`).
		if _fight_round >= 0:
			van.fight_now(_fight_round)
		# Since 20 Dec 2026, F1's "The gate: open" (CHANGE-BRIEF.md, "the city's finale's step 3 again, the open gate"):
		# the same, with the catcher given up and round the corner, the van gone and the gate open, at once (dog_van.gd
		# `gate_now`). Till then F1's "The trap: laid", the marshmallow trap's.
		if _city_point == "gate":
			van.gate_now()
	if OS.is_debug_build():
		var dev := DevMenu.new()
		dev.level = self
		add_child(dev)


## The den is the ground round the roots of the home pine.
func _in_den(node: Node3D) -> bool:
	if node == player.held:
		return false
	var p := node.global_position - Forest.HOME
	return Vector2(p.x, p.z).length() < Forest.DEN_RADIUS


## Points the trees' see-through window at the raccoon.
func _update_see_through() -> void:
	if forest == null:
		return
	var target := _drawn() + Vector3(0, 0.25, 0)
	var mat := forest.see_through
	mat.set_shader_parameter("focus_uv", camera.unproject_position(target) / get_viewport().get_visible_rect().size)
	mat.set_shader_parameter("focus_depth", (target - camera.global_position).dot(-camera.global_basis.z))
	# Wide enough to show all of him: his size over the height of the view at his distance.
	var view_height := 2.0 * camera.global_position.distance_to(target) * tan(deg_to_rad(camera.fov) * 0.5)
	# Not while he's dived into a bush (player.gd `hiding_in`): it stays whole, his eyes
	# peeking out of it.
	mat.set_shader_parameter("radius", 0.0 if player.resting or _closeup or player.hiding_in != null
		else 1.4 * player.size / view_height)


# --- Level -------------------------------------------------------------------

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	# At night the sky shows, from the title's view over the trees.
	env.background_color = Night.SKY.linear_to_srgb() if NIGHT else HAZE
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e8eef0")
	env.ambient_light_energy = 0.8
	# Soft contact shading under the trees and round their roots.
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 1.6
	env.ssao_power = 1.2
	# A light haze, so the far trees fade a little, as in the reference.
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = HAZE
	env.fog_density = 0.35
	env.fog_depth_begin = 18.0
	env.fog_depth_end = 60.0
	env.fog_sun_scatter = 0.0
	env.fog_aerial_perspective = 0.0
	_env = env
	_fog = Vector3(env.fog_depth_begin, env.fog_depth_end, env.fog_density)
	if NIGHT:
		Night.light(env)
		env.fog_sky_affect = 0.0
		# Only the fireflies are bright enough to glow.
		env.glow_enabled = true
		env.glow_intensity = 0.8
		env.glow_bloom = 0.0
		env.glow_hdr_threshold = 1.0
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	if NIGHT:
		add_child(Night.moon(40.0))
		return

	# The reference is lit from the upper right.
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, 35, 0)
	sun.light_color = Color("fffaf0")
	sun.light_energy = 0.8
	sun.shadow_enabled = true
	sun.shadow_blur = 2.0
	sun.shadow_opacity = 0.6
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)


# --- Props -------------------------------------------------------------------

## The bin, its lid and the cans only in the bubble demo's yard (above); the gnome and the
## stump always.
func _build_props(with_bin := false) -> void:
	if with_bin:
		_build_bin_and_cans()
	gnome = _prop(forest.gnome_spot + Vector3(0, 0.01, 0), 0.6, _cylinder(0.1, 0.44), Vector3(0, 0.22, 0),
		["grabbable", "gnome"], 0.1, Vector3(0, -0.36, -0.07), Vector3(0.15, 0, 0))
	_build_gnome(gnome)
	_build_stump()


func _build_bin_and_cans() -> void:
	var spot := forest.bin_spot
	# Facing it up close, he thinks of food (thought_bubbles.gd).
	bin = _prop(spot, 3.0, _cylinder(0.28, 0.76), Vector3(0, 0.38, 0), ["bin", "food"])
	_mesh(LowPoly.loft(
		[Vector3(0, 0, 0), Vector3(0, 0.03, 0), Vector3(0, 0.34, 0), Vector3(0, 0.37, 0),
			Vector3(0, 0.69, 0), Vector3(0, 0.72, 0), Vector3(0, 0.76, 0)],
		[Vector2(0.24, 0.24), Vector2(0.25, 0.25), Vector2(0.265, 0.265), Vector2(0.28, 0.28),
			Vector2(0.285, 0.285), Vector2(0.3, 0.3), Vector2(0.3, 0.3)],
		10, _bin_color), Vector3.ZERO, bin)
	for side: float in [-1.0, 1.0]:
		_mesh(LowPoly.box(Vector3(0.04, 0.05, 0.14), METAL_DARK), Vector3(0.3 * side, 0.6, 0), bin)

	lid = _prop(spot + Vector3(0, 0.785, 0), 0.5, _cylinder(0.3, 0.045), Vector3.ZERO,
		["grabbable", "lid"], 0.3, Vector3(0, -0.19, -0.2), Vector3(-0.8, 0, 0))
	_mesh(LowPoly.loft([Vector3(0, -0.022, 0), Vector3(0, 0.012, 0), Vector3(0, 0.026, 0)],
		[Vector2(0.3, 0.3), Vector2(0.3, 0.3), Vector2(0.2, 0.2)], 10, LowPoly.solid(LID)),
		Vector3.ZERO, lid)
	_mesh(LowPoly.box(Vector3(0.17, 0.02, 0.035), LID.darkened(0.1)), Vector3(0, 0.07, 0), lid)
	for side: float in [-1.0, 1.0]:
		_mesh(LowPoly.box(Vector3(0.02, 0.05, 0.03), LID.darkened(0.1)), Vector3(0.07 * side, 0.045, 0), lid)

	var can_spots := forest.can_spots
	for i in can_spots.size():
		var lying := i % 2 == 0
		var pos: Vector3 = can_spots[i] + Vector3(0, 0.061 if lying else 0.081, 0)
		# Shiny loot to a raccoon: they glint as he comes near one he hasn't picked up yet.
		var can := _prop(pos, 0.2, _cylinder(0.06, 0.16), Vector3.ZERO, ["grabbable", "can", "shiny"],
			0.06, Vector3(0, -0.02, -0.04), Vector3(0, 0, PI / 2))
		if lying:
			can.rotation = Vector3(PI / 2, _rng.randf() * TAU, 0)
		can.continuous_cd = true
		_mesh(LowPoly.loft([Vector3(0, -0.08, 0), Vector3(0, -0.068, 0), Vector3(0, 0.068, 0), Vector3(0, 0.08, 0)],
			[Vector2(0.055, 0.055), Vector2(0.06, 0.06), Vector2(0.06, 0.06), Vector2(0.055, 0.055)],
			8, _can_color), Vector3.ZERO, can)
		cans.append(can)


## The stump: a flat image that always faces the camera, a collider he walks round,
## and an invisible cylinder about its size that casts its shadow.
func _build_stump() -> void:
	if not ResourceLoader.exists(STUMP_PATH):
		push_warning("The stump isn't imported yet: %s" % STUMP_PATH)
		return
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(STUMP_METRICS)).stump
	var right := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(CAMERA_YAW))
	var back := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(CAMERA_YAW))
	var stump := StaticBody3D.new()
	stump.position = Forest.START - right * STUMP_LEFT + back * STUMP_NEAR
	add_child(stump)

	var col := CollisionShape3D.new()
	col.shape = _cylinder(0.3, 0.5)
	col.position = Vector3(0, 0.25, 0)
	stump.add_child(col)
	var caster := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.26
	cylinder.bottom_radius = 0.34
	cylinder.height = 0.5
	caster.mesh = cylinder
	caster.position = Vector3(0, 0.25, 0)
	caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	stump.add_child(caster)

	var img := (load(STUMP_PATH) as Texture2D).get_image()
	if img.is_compressed():
		img.decompress()
	img.generate_mipmaps()
	var picture := Sprite3D.new()
	picture.texture = ImageTexture.create_from_image(img)
	picture.pixel_size = STUMP_HEIGHT / float(m.height_px)
	# Its anchor (the middle of its roots, on its lowest row) on the ground.
	picture.centered = false
	picture.offset = Vector2(-float(m.anchor_x), -(img.get_height() - 1.0 - float(m.feet_row)))
	picture.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	picture.shaded = false
	if NIGHT:
		picture.modulate = Night.PICTURE_TINT.linear_to_srgb()
	picture.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	picture.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	stump.add_child(picture)


func _build_gnome(root: Node3D) -> void:
	var skin := Color("e9c6a5")
	_mesh(LowPoly.box(Vector3(0.17, 0.04, 0.11), Color("4a3b33")), Vector3(0, 0.02, -0.01), root)
	_mesh(LowPoly.loft([Vector3(0, 0.04, 0), Vector3(0, 0.22, 0)], [Vector2(0.09, 0.08), Vector2(0.07, 0.065)],
		7, LowPoly.solid(Color("5c7a9c"))), Vector3.ZERO, root)
	_mesh(LowPoly.loft([Vector3(0, 0.21, 0), Vector3(0, 0.31, 0)], [Vector2(0.065, 0.06), Vector2(0.06, 0.055)],
		7, LowPoly.solid(skin)), Vector3.ZERO, root)
	_mesh(LowPoly.loft([Vector3(0, 0.27, -0.035), Vector3(0, 0.12, -0.055)], [Vector2(0.065, 0.04), Vector2(0.01, 0.01)],
		6, LowPoly.solid(Color("f2eee4"))), Vector3.ZERO, root)
	_mesh(LowPoly.loft([Vector3(0, 0.29, 0), Vector3(0, 0.38, 0.01), Vector3(0, 0.46, 0.035)],
		[Vector2(0.078, 0.075), Vector2(0.05, 0.05), Vector2(0.005, 0.005)], 7, LowPoly.solid(Color("b8574a"))),
		Vector3.ZERO, root)
	_mesh(LowPoly.box(Vector3(0.03, 0.03, 0.03), Color("d99a8a")), Vector3(0, 0.275, -0.065), root)


func _bin_color(segment: int, _side: int, _n: Vector3) -> Color:
	match segment:
		-1, 1, 3, 5:
			return METAL_DARK
		6:
			return BIN_INSIDE
	return METAL


func _can_color(segment: int, _side: int, _n: Vector3) -> Color:
	return CAN if segment == 1 else SILVER


func _prop(pos: Vector3, mass: float, shape: Shape3D, shape_offset: Vector3, groups: Array,
		grab_radius := 0.0, hold_offset := Vector3.ZERO, hold_rotation := Vector3.ZERO) -> RigidBody3D:
	var body := RigidBody3D.new()
	body.position = pos
	body.mass = mass
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = shape_offset
	body.add_child(col)
	for g: String in groups:
		body.add_to_group(g)
	body.set_meta("grab_radius", grab_radius)
	body.set_meta("hold_offset", hold_offset)
	body.set_meta("hold_rotation", hold_rotation)
	add_child(body)
	return body


# --- Helpers -----------------------------------------------------------------

func _mesh(mesh: Mesh, pos: Vector3, parent: Node = self, rot_y := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation.y = rot_y
	parent.add_child(mi)
	return mi


func _cylinder(radius: float, height: float) -> CylinderShape3D:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	return shape


# --- UI ----------------------------------------------------------------------

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_ui_layer = layer
	if _closeup:
		layer.visible = false

	# THE PLAN: put away until Tab, with the key task at the bottom once he's up. Only
	# to read: the mouse goes through it (to the title's menu while that's up). The line
	# of controls that ran along the bottom was taken out on 24 Oct 2026, when the author
	# asked to "remove the bottom suggestions"; the controls are in the README.
	# Since 17 Dec 2026 the city's too, with its tasks (city_tasks.gd; CHANGE-BRIEF.md, "what phase 2 of the city builds,
	# the arrival").
	_plan = PlanNote.new()
	_plan.tasks = tasks
	layer.add_child(_plan)
	if not _first_nap:
		_plan.show_key()

	# Esc's pause page (pause_menu.gd), over THE PLAN: since 16 Dec 2026, in place of the
	# word "Paused".
	_pause = PauseMenu.new()
	_pause.chosen.connect(_on_pause_chosen)
	layer.add_child(_pause)

	_tuner = CameraTuner.new()
	_tuner.main = self
	_tuner.visible = false
	layer.add_child(_tuner)
	_tuner.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 24)

	if _first_nap:
		# Asleep under the title: just him until he's woken, then a chalk prompt, as on
		# the title, saying how (begin_play).
		_wake_prompt = Label.new()
		_wake_prompt.text = WAKE_PROMPT
		_wake_prompt.add_theme_font_override("font", TitleMenu.FONT)
		_wake_prompt.add_theme_font_size_override("font_size", 34)
		_wake_prompt.add_theme_color_override("font_color", TitleMenu.CHALK)
		_wake_prompt.material = TitleMenu.chalk()
		_wake_prompt.modulate.a = 0.0
		layer.add_child(_wake_prompt)
		_wake_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 48)


## New Game, as the camera starts to glide in: the party next door starts up, and its
## sound waves (sound_waves.gd) pulse at the edge of the screen. Asked for on 25 Oct
## 2026: "when user selects new game start a loud music from the party". At first the
## party was heard and the lullaby dropped under it; later that day the author asked
## for just the waves ("remove the party sound just let the sound waves be there"), so
## the party is silent (campsite.gd PARTY_HEARD) and the lullaby played on as it was.
## Since 11 Nov 2026 the lullaby is the title's alone (the author: "as soon as the user
## clicks on the new game, it stops"): it eases out and the forest loop eases in from the
## speaker as he sleeps on, mild this far off (MUSIC_NEAR), slowly (NEW_GAME_MUSIC_IN).
## When he wakes from this nap, the music's already handed over (_process).
func start_party() -> void:
	if campsite:
		campsite.start_party()
	if _sleep_music:
		_restart_sleep_tween()
		_ease_music(_sleep_tween, _sleep_music, -60.0, NEW_GAME_LULLABY_OUT)
		_sleep_tween.tween_callback(_sleep_music.stop)
	if _music:
		_restart_music_tween()
		_music_tween.tween_interval(NEW_GAME_MUSIC_AFTER)
		# Where it is: it's been playing right down all along, and the party's beat (its
		# dancers, its woofer and its waves) goes by it, so it isn't sent back to its top.
		_ease_music(_music_tween, _music, MUSIC_DB, NEW_GAME_MUSIC_IN)


## New Game has brought the camera in: the title is gone, he can be woken now, and the
## prompt saying how comes up after a moment.
func begin_play() -> void:
	title = null
	title_view = 0.0
	_set_fog(_fog)
	player.keep_asleep = false
	if _wake_prompt:
		_wake_tween = create_tween()
		_wake_tween.tween_interval(WAKE_PROMPT_AFTER)
		_wake_tween.tween_property(_wake_prompt, "modulate:a", 1.0, UI_FADE)


## He's woken from the nap the game started with: the prompt goes, and once he's down,
## the key task comes up at the bottom (THE PLAN).
func _show_ui() -> void:
	if _wake_tween:
		_wake_tween.kill()
	if _plan:
		_plan.show_key(UI_FADE)
	if _wake_prompt:
		create_tween().tween_property(_wake_prompt, "modulate:a", 0.0, UI_FADE * 0.5)

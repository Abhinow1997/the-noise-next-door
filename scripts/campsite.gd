extends Node3D
## Level 1's campsite, right under the raccoon's tree: the party of the GDD's level 1
## and the storyboard's panels 2-8, put together on 23 Oct 2026 from the assets made
## so far, at the author's request: "lets work on creating the 1st level initial
## campsite from the assests we have humans a place for fire pit they are setting
## tents and partying". It's laid out as the storyboard has the party: the fire in the
## middle with people dancing by it, the tents on the right, the logs and the cooler
## near the fire, and string lights at the back. At first it stood right by his tree;
## the same day the author moved it about 20 seconds' walk east (forest.gd CAMP: the
## clearing, the trail to it and the forest round it).
##   - The camper (TiZeta's chubby man, in his red beanie) is pegging out his tent:
##     squatting at a guy rope, knocking its peg in with a mallet (his `hammer` loop,
##     tools/blender/animate_chubby.py).
##   - The low-poly man and the simple girl (TiZeta's too) dance between the fire and
##     the table with the laptop and the speaker (their `dance` loops), on the beat of
##     the level's music while it plays.
##   - The speaker plays the party's music as a sound in the world: loud by the camp,
##     a far-off thump at his tree (added the same day: "make the speaker play the
##     party's music as a sound in the world, loud near the camp and faint at his
##     tree"). main.gd hears the world from the raccoon. Since 25 Oct 2026 it's louder,
##     starts with New Game when there's a title (start_party), and its sound waves
##     roll out from the speaker on the beat (sound_waves.gd). Later that day it went
##     silent (PARTY_HEARD): the waves show the party, nothing plays it.
##   - The people react to the raccoon (camp_person.gd: they take fright, the girl
##     cowers behind the low-poly man, the men guard and then chase him off); the camp
##     keeps what they know between them (saw, seen_within, in_camp, frighten, noise).
##   - Each of them has a routine (_routines): the camper pegs out his tent, roasts
##     marshmallows by the fire with his back to his backpack, then has some pizza at
##     the table; the low-poly man dances and gets a drink from the cooler; the girl
##     dances and warms her hands at the fire.
##   - Level 1's first puzzles (camp_puzzles.gd): the backpack, the speaker's plug (since 30 Nov 2026, the
##     speaker on its stump, shoved off) and the cooler; E at them goes through camp_input.gd. Since 10 Nov 2026, the bear bag
##     hung in a tree east of the fire (camp_bear_bag.gd).
##   - Built here: the fire pit (a ring of stones, burning logs, flickering flames,
##     sparks and the fire's light), the logs to sit on, the speaker and its stump (its cable till 30 Nov 2026), the
##     string lights, the mallet and the tent pegs. The tents, the table with the
##     laptop, the cooler, the s'mores, the pizza and the donut are the assets in
##     assets/props and assets/practice.
## main.gd adds it after the forest, which keeps CLEARINGS free of small things.

const LowPoly := preload("res://scripts/lowpoly.gd")
const Forest := preload("res://scripts/forest.gd")
const FireShader := preload("res://scripts/fire.gdshader")
const CampPerson := preload("res://scripts/camp_person.gd")
const VisionCone := preload("res://scripts/vision_cone.gd")
const Player := preload("res://scripts/player.gd")
const CampTasks := preload("res://scripts/camp_tasks.gd")
const CampPuzzles := preload("res://scripts/camp_puzzles.gd")
const CampFire := preload("res://scripts/camp_fire.gd")
const CampTent := preload("res://scripts/camp_tent.gd")
const CampBearBag := preload("res://scripts/camp_bear_bag.gd")
const CampChair := preload("res://scripts/camp_chair.gd")
const CampTrip := preload("res://scripts/camp_trip.gd")
const CampMallet := preload("res://scripts/camp_mallet.gd")
const CampPizza := preload("res://scripts/camp_pizza.gd")
const KeeperBox := preload("res://scripts/keeper_box.gd")
const CampBox := preload("res://scripts/camp_box.gd")
const CampInput := preload("res://scripts/camp_input.gd")
const SoundWaves := preload("res://scripts/sound_waves.gd")
const ConeDriver := preload("res://scripts/cone_driver.gd")
const HideSpot := preload("res://scripts/hide_spot.gd")
const CampDressing := preload("res://scripts/camp_dressing.gd")
const CampFood := preload("res://scripts/camp_food.gd")
const CampLeads := preload("res://scripts/camp_leads.gd")
const LeadsView := preload("res://scripts/leads_view.gd")

const TENT := "res://assets/props/tent.glb"
const TABLE_WITH_LAPTOP := "res://assets/props/table_with_laptop.glb"
const COOLER := "res://assets/props/cooler.glb"
const SMORE := "res://assets/props/smore.glb"
const PIZZA_SLICE := "res://assets/props/pizza_slice.glb"
const DONUT := "res://assets/practice/donut.glb"
## Since 8 Dec 2026 the donut stands on the second log seat (LOGS), this far (m) along it from its middle, away from
## the kettle and the mug.
const DONUT_ON := 0.3
const CAMPER := "res://assets/characters/chubby_boy.glb"
const LOWPOLY_MAN := "res://assets/characters/lowpoly_man.glb"
const SIMPLE_GIRL := "res://assets/characters/simple_girl.glb"

## Where things stand on the ground (x, z), from the fire, which is a little west of the
## middle of the camp's clearing; and which way their fronts face in degrees (0 faces
## the camera's side, +Z; -90 faces west, back toward his tree).
## Spread out on 7 Nov 2026, when the camp grew (forest.gd CAMP_RADIUS) and the author
## approved Claude Code's layout: the fire's circle (its logs, where the camper roasts,
## his backpack and where the girl warms her hands) stays as it was, and the rest stands
## about 1.6 times as far from the fire: the party's corner to the north (the table, its
## speaker and socket, the string lights, the dancers), the tents to the east and south-
## east, and the cooler by the table (it was by the logs). Before: the fire at CAMP +
## (-1.6, -0.5), the tents at (5.0, -0.4) and (2.2, 3.6), the table at (-1.2, -2.6), the
## speaker at (0.0, -2.7), the cooler at (-1.3, 1.4) facing 35 degrees.
const FIRE := Forest.CAMP + Vector2(-2.5, -0.8)
const CAMPER_TENT := [FIRE + Vector2(8.2, -0.6), -90.0]
const OTHER_TENT := [FIRE + Vector2(3.6, 5.8), -148.0]
const TABLE := [FIRE + Vector2(-1.95, -4.2), 0.0]
## Since 24 Nov 2026 out on the dance floor's north side, between the table and the girl, facing the
## fire (the author marked the place on a screenshot: "update the postion of the music syatem where i
## have inidcated along with the same the wire"). Its cord runs to the power strip under the table
## (camp_puzzles.gd), and since 24 Nov 2026 the plug he pulls is in its side. Before: beside the table, (-0.75, -4.3), turned 10 degrees.
## Since 30 Nov 2026 (the author: "the mechinc for the unpluging the wire needs update think of something else for stoping
## the music rather than unpluging it"; its place kept: "let the postion be") it stands on a tree stump there (SPEAKER_STUMP:
## its radius at the top, how much wider at its foot, its height), with no cord: he shoves it off (camp_puzzles.gd).
const SPEAKER := [FIRE + Vector2(1.0, -3.45), -15.0]
const SPEAKER_SIZE := Vector3(0.36, 0.6, 0.3)
const SPEAKER_STUMP := Vector3(0.2, 0.04, 0.28)
## Since 24 Nov 2026 the cooler stands on a picnic table of its own (the author: "check out the zip i have
## added it has another table in it use it and put the coller over it"): saarta's MIT picnic table from
## the YALFA pack (assets/props/picnic_table/, ATTRIBUTION.md there), at PICNIC_SCALE of its size, at the
## camp's west side, a metre west and south of where the cooler stood and 2.5 m clear of the party's table
## (after play: "have the tables part too close they are"), its length running north and south (PICNIC_AT). Its benches
## (PICNIC_BENCH high) and its top (PICNIC_TOP) are each a jump up for him: he gets to the cooler by
## jumping onto a bench, then onto the top. The cooler stands on the top's south end (COOLER_ON, along the
## table from its middle), facing south, toward the camera, so the low-poly man drinks from the open end.
## Before: on the ground by the table, FIRE + (-4.5, -2.2), facing 64 degrees.
const PICNIC := "res://assets/props/picnic_table/picnic_table.glb"
const PICNIC_AT := [FIRE + Vector2(-5.6, -1.2), 90.0]
const PICNIC_SCALE := 0.7
## In the table's own space at PICNIC_SCALE (m): the top's height, half its length and half its width;
## the benches' height, how far out their middles are and half their width; and the legs' frames, how far
## along from the middle.
const PICNIC_TOP := 0.638
const PICNIC_HALF := Vector2(1.61, 0.73)
const PICNIC_BENCH := 0.315
const PICNIC_BENCH_OUT := 1.115
const PICNIC_BENCH_HALF := 0.155
const PICNIC_LEGS := 1.26
const COOLER_ON := -1.25
const COOLER_AT := [PICNIC_AT[0] + Vector2(0.0, -COOLER_ON), 0.0]
## The logs round the fire: middle, which way they lie (degrees), length.
const LOGS := [[FIRE + Vector2(-1.5, 0.2), 80.0, 1.5], [FIRE + Vector2(0.7, 1.4), -35.0, 1.4]]
## The dancers: who and where; they face the fire. The second is two beats behind the
## first, so they step out to opposite sides. (Before 7 Nov 2026: (-0.7, -1.5) and
## (0.9, -1.25).)
const DANCERS := [[LOWPOLY_MAN, FIRE + Vector2(-1.15, -2.45)], [SIMPLE_GIRL, FIRE + Vector2(1.45, -2.0)]]
const DANCE_OFFSETS := [0.0, 2.0]
## Each one's walk and run at 1x (m/s, from their animate_*.py) and how fast they chase:
## the camper, the low-poly man, the girl (who never chases).
const CAMPER_SPEEDS := [1.02, 3.28, 2.7]
const MAN_SPEEDS := [1.10, 3.56, 3.1]
const GIRL_SPEEDS := [1.04, 3.33, 0.0]
## The camp, as the people see it: within CAMP_ZONE metres of its middle (9 before the
## camp grew on 7 Nov 2026: the clearing's radius and 1.5 m more, then and now). A
## chitter this near any of them is heard, and since 11 Nov 2026 the party's music
## doesn't drown it (the author: "if the raccoon is close in the vicinity of the npcs and
## laughs that should draw their attendtion to the location of the laugh"): his laugh is
## sharp and meant to be heard.
const CAMP_ZONE := 12.5
const HEAR_CHITTER := 8.0
## And since the same day his running (a footfall noise every RUN_NOISE_EVERY seconds
## while he runs) and his landing from a jump are heard this far, the same way (the
## author: "running/jumping should make them react similar to the laughin"). His running
## was heard 4 m off before (camp_person.gd HEAR_RUN), and only by those at their routine.
const HEAR_STEPS := 6.0
const RUN_NOISE_EVERY := 0.4
## While the party's music plays, other noises carry only this much as far.
const PARTY_MASK := 0.6
## The walkways' cells, across and up (m): see _bake_walkways.
const WALK_CELL := Vector2(0.1, 0.05)
## Where in the right hand each one holds what they carry (mano_L's space, measured on
## each rig for take_away): the camper, the low-poly man, the girl.
const CAMPER_GRIP := Vector3(-0.0046, 0.0928, 0.0502)
const MAN_GRIP := Vector3(0.0204, 0.1065, 0.0347)
const GIRL_GRIP := Vector3(-0.0056, 0.0901, 0.0363)
## Their routines' other places, from the fire (x, z): where the camper roasts (facing
## the fire, his back to the backpack), where he has his pizza at the table, and where
## the girl warms her hands. The low-poly man's drink is in front of the cooler, DRINK_AT from its middle.
## (PIZZA was (-1.5, -1.85): it's the same place by the table, which moved.)
## Since 24 Nov 2026, with the cooler up on the picnic table (the author: "also when humans are interacting with the
## cooler handel the same"), he stands at the table's open end, 0.34 m from it, where the walkways reach, and plays
## his `drink` clip (tools/blender/animate_lowpoly_man.py, keyed for this spot): leaning over the table's end, a hand
## on the rim and the other down into it, then a swig. Before: 0.8 m out, playing `take_away`, which stooped to the ground.
const DRINK_AT := 0.7
const ROAST := Vector2(-0.95, 0.3)
const PIZZA := Vector2(-2.25, -3.45)
const WARM := Vector2(0.95, 0.75)
## How long each activity lasts (seconds, from, to).
const PEG_TIME := Vector2(25, 35)
const ROAST_TIME := Vector2(50, 70)
const PIZZA_TIME := Vector2(12, 18)
const DANCE_TIME := Vector2(35, 55)
const DRINK_TIME := Vector2(3.0, 3.4)
const GIRL_DANCE_TIME := Vector2(30, 45)
## How long the girl sits on her chair (camp_chair.gd; 22 Nov 2026: "make the girl dance and come and sit on
## the chair for some time").
const GIRL_SIT_TIME := Vector2(20, 30)
const WARM_TIME := Vector2(12, 18)
## The camper's mallet, put down by the peg while he's away from it (in his own space). Since 27 Nov 2026 it's one he
## can take (camp_mallet.gd: Lose the camper's hammer in the stream).
const MALLET_DOWN := Vector3(0.25, 0.04, 0.45)
## The string lights' poles, in the order the string runs (1.6 times as far from the
## fire as before 7 Nov 2026).
const POLES := [FIRE + Vector2(-3.85, -5.3), FIRE + Vector2(2.1, -5.9), FIRE + Vector2(6.55, -3.35)]
## The table's top (m) and where its legs stand, either side of its middle (x, z).
const TABLE_TOP := 0.74
const TABLE_LEGS := Vector2(0.59, 0.36)
## Ground the forest keeps clear of rocks and tufts (x, z, radius): the fire and the
## party's corner, each tent, the camper's peg, the cooler's picnic table (the cooler alone till 24 Nov 2026) and (since 10 Nov 2026) the foot
## of the bear bag's tree (camp_bear_bag.gd TREE), and (since 24 Nov 2026) under the girl's chair
## (camp_chair.gd PLACE: its middle 1.3 m west and 4.3 m south of the fire; the balloons' chair till 27 Nov 2026). Since
## 29 Nov 2026 the chair stands north of the fire, and since 9 Dec 2026 in front of the bear bag, east of it, both inside
## the first clearing; this last one is kept as it was, so the forest's small things are where they were.
const CLEARINGS: Array[Vector3] = [Vector3(FIRE.x - 0.5, FIRE.y - 1.5, 4.8), Vector3(FIRE.x + 8.2, FIRE.y - 0.6, 1.6),
	Vector3(FIRE.x + 3.6, FIRE.y + 5.8, 1.6), Vector3(FIRE.x + 8.6, FIRE.y + 1.5, 0.7),
	Vector3(FIRE.x - 5.6, FIRE.y - 1.2, 2.2), Vector3(FIRE.x + 5.4, FIRE.y - 2.0, 0.8),
	Vector3(FIRE.x - 1.3, FIRE.y + 4.3, 0.9)]
## The fire keeper, the camp's fourth person (added 7 Nov 2026: "Maybe you can add in one
## more guy or girl in"; the author picked a guy, "update the colours of clothes of the
## new guy"): a second low-poly man in a mustard shirt and brown trousers
## (tools/recolor_keeper.gd makes his texture). He eats at the table, then stokes the
## fire, bending over it from its north-east side. He eats behind the table, facing the
## camera, so he doesn't stand behind the low-poly man dancing in front of it. When the
## camp gets its woodpile and grill (held until the author has tried this layout), he'll
## fetch wood and cook.
const KEEPER_TEXTURE := "res://assets/characters/lowpoly_man_keeper.png"
const KEEPER_MATERIAL := "LowpolyMan"
const KEEPER_EAT := Vector2(-2.1, -4.95)
const STOKE := Vector2(0.85, -0.75)
const KEEPER_EAT_TIME := Vector2(20, 30)
const STOKE_TIME := Vector2(10, 15)
## The bush to hide in (7 Nov 2026), for the tutorial (camp_tutorial.gd: "you can quickly
## hide in a bush ... to avoid detection"): at the camp's west side, where the trail comes
## in, a few metres behind the camper's backpack (from the fire, x, z). How far round it
## hides him, and how tall it is.
const BUSH := Vector2(-3.5, 3.0)
const BUSH_HIDE := 0.8
const BUSH_HEIGHT := 1.2
## A second bush to hide in (24 Nov 2026, the author marked the place on a screenshot: "update a hiding
## bush here"): at the camp's north edge, past the string lights behind the table, by the trail, 1.3 m
## west of a tree. It's like the first, without the tutorial's part in it.
const BACK_BUSH := Vector2(-2.45, -9.9)

## The tent's guy ropes reach the ground here, in its own space (measured in
## assets/props/tent.blend); each gets a peg. The camper pegs out the one on its +X
## side, facing CAMPER_FACING: toward the fire, side-on to the camera, so his swing
## shows.
const TENT_ROPE_ENDS := [Vector3(-2.15, 0, 0), Vector3(2.16, 0, 0)]
const CAMPER_FACING := -70.0
## The second tent isn't the camper's: its ochre walls are this green instead.
const OTHER_TENT_COLOR := Color("6f8f62")
const TENT_WALLS := "Tent_Ochre"
## In the camper's own space: the top of the peg his hammer loop strikes
## (animate_chubby.py HAMMER_PEG, in Godot's axes), and the mallet in his right hand
## (mallet_grip there prints these): its bone, the middle of his palm, the head's axis
## in the bone's space, then the handle's length and how much sticks out behind his
## hand, and the head's length and radius (MALLET).
const HAMMER_PEG := Vector3(-0.28, 0.08, 0.52)
const MALLET_BONE := "mano_L"
const MALLET_GRIP := Vector3(-0.0065, 0.0683, 0.0383)
const MALLET_ACROSS := Vector3(0, 0, -1)
const MALLET := {"handle": 0.32, "grip": 0.05, "head": 0.11, "head_r": 0.04}

## The dance loop is four beats in 64 frames at 25 fps (93.75 a minute); the level's
## music (forest-loop.wav, 16 bars in 41.768 s) runs at 91.94, with its first downbeat
## 50 ms in. The dancers are played at the music's speed and kept on its beat.
const DANCE_BPM := 93.75
const MUSIC_BPM := 91.94
const MUSIC_DOWNBEAT := 0.05
const SYNC_SLACK := 0.05
## The party's music (design/music/make_party_beat.py makes it, a stand-in until the
## author's own party track): a loop half as long as the level music's, on the same
## beat, kept there. PARTY_DB is how loud it is PARTY_NEAR metres from the speaker;
## it falls off with distance (6 dB each time the distance doubles), never louder
## than PARTY_MAX_DB, and far off loses its top above PARTY_CUTOFF Hz. Since 25 Oct
## 2026 it's a loud party ("start a loud music from the party"): flat out anywhere in
## the camp, and at his tree, 40 m away, about as loud as the level's music, mostly
## the kick and the bass (it was 22 dB quieter there before). Later that day the author
## heard it over the lullaby at the start and asked for it to go ("remove the party
## sound just let the sound waves be there"): with PARTY_HEARD off it plays on at
## SILENT_DB, so it still keeps the party's time for the dancers, the speaker's thump,
## its waves and its plug, but nobody hears it.
const PARTY_MUSIC := "res://assets/audio/music/party-beat.wav"
const PARTY_HEARD := false
const SILENT_DB := -80.0
const PARTY_DB := -4.0
const PARTY_NEAR := 16.0
const PARTY_MAX_DB := 0.0
const PARTY_CUTOFF := 2500.0
const PARTY_SLACK := 0.03

const ASH := Color("3b3735")
const CHAR := Color("2a2522")
const EMBER := Color("ff6a2a")
const FLAMES := [Color("fff0a0"), Color("ffc24a"), Color("ff8a24"), Color("e4501c")]
const FIRE_LIGHT := Color("ff9b4a")
const FIRE_ENERGY := 3.2
const FIRE_RANGE := 8.0
## How much of the light's reach counts as being in the firelight (in_firelight).
const FIRELIGHT := 0.8
## Since 11 Nov 2026 (the author: "remove the vision cones for npcs when they are closer to
## the fire pit with the fire fully up"): in the open world, with the fire burning at
## FIRE_UP or more, a camper within FIRE_NEAR of its middle (roasting, warming their hands,
## stoking; not the dancers) has no cone drawn: cone_driver.gd fades it out, and back as
## they leave or the fire burns lower. The fire's own circle of sight (camp_fire.gd) showed
## the danger there until it came out on 24 Nov 2026. They see as ever, and a spotting still
## shows red.
const FIRE_NEAR := 2.2
const FIRE_UP := 0.75
const WIRE := Color("2a2a2c")
const BULBS := [Color("ffd27a"), Color("ffb066"), Color("fff0c4"), Color("ff8c5c")]
const BULB_GLOW := 3.0
const STRING_LIGHT := Color("ffcf8a")
const SPEAKER_BODY := Color("2d2f34")
const SPEAKER_CONE := Color("1c1d20")
const SPEAKER_RIM := Color("4c5058")
const LED := Color("62e0ff")
const STUMP_BARK := Color("5a4632")
const STUMP_WOOD := Color("b8915f")
const STUMP_RING := Color("8f6b43")
const HANDLE := Color("c9a26b")
const MALLET_HEAD := Color("2c2d31")
const PEG := Color("b9bcc0")

## Set before it's added: the forest (for its night colours), the level's to-do list
## (camp_tasks.gd, which the camp's puzzles tick off) and, later, the level's music (since
## 11 Nov 2026 it plays from the speaker, main.gd MUSIC_NEAR).
var forest: Forest
var tasks: CampTasks
var music: AudioStreamPlayer3D
## False under the title, where the party only starts with New Game (start_party).
var party_from_start := true
## The people, for the level: the camper (in the "camper" group, so the camera leans
## toward him) and the two dancers.
var camper: CampPerson
var dancers: Array[CampPerson] = []
## The fire keeper (KEEPER_TEXTURE), the fourth of them.
var keeper: CampPerson
## The bush he can hide in (BUSH): a hiding spot (hide_spot.gd).
var bush: Area3D
## The second bush (BACK_BUSH, 24 Nov 2026), the same kind of hiding spot.
var back_bush: Area3D
## The table's pizza, its five slices (_set_table). Since 23 Nov 2026 the tutorial has the girl bring
## it in, in its boxes, as the others come back (camp_tutorial.gd, pizza_boxes.gd).
var table_pizza: Node3D
## Eat the pizza (camp_pizza.gd, 23 Nov 2026): the cloth on the table, the pizza's boxes on it.
var pizza: CampPizza
## The fire keeper's box (keeper_box.gd, 23 Nov 2026), that the pot and its stand come out of: near the
## camp's edge.
var keeper_box: KeeperBox
## The box as a hiding place he drags about, and Scare a camper (camp_box.gd, 23 Nov 2026).
var box_task: CampBox
## Since 26 Nov 2026: the camp's props and plants from the camping pack (camp_dressing.gd), when it's on disk.
var dressing: CampDressing
## Since 8 Dec 2026: the camp's food lying about, his to take and eat (camp_food.gd): the s'mores, and with the pack
## the loaf and the apple.
var food: CampFood
## The occupancy map (camp_leads.gd, since 10 Dec 2026), written only by it; and its F3 view (leads_view.gd), which
## reads it.
var leads: CampLeads
var leads_view: LeadsView
var people: Array[CampPerson] = []
## What the people know between them: the clock (s), when and where he was last seen,
## and when someone last took fright.
var clock := 0.0
var last_seen := -INF
var last_seen_at := Vector3.ZERO
var frightened := -INF
## When any of them last said "huh?" (camp_person.gd `_say_huh`): only one says it for several
## wondering at once (24 Nov 2026).
var huh_at := -INF
## Set when the men have given up shooing him down from a tree: they let him be while
## he stays up it.
var gave_up_on_tree := false
## Since 7 Dec 2026 (camp_finale.gd): set from the camper's fall with the cake till the chase starts, while the raccoon
## runs for the beanie on his own. They let him be meanwhile: round the camper, they don't take fright at him.
var finale_hold := false
## Whether the people's cones are on: they see nothing, and show no cones, until the
## tutorial is done (main.gd, camp_tutorial.gd). And when one of them last spotted him
## while watching for him: every cone shows until that one's red and its fade are over
## (vision_cone.gd), then goes until its own person is calm again (camp_person.gd).
var cones_on := false
var spotted_at := -INF
## Who has spotted him since the cones last went (CHANGE-BRIEF.md, "the script and
## variables that hold the state"): cone_driver.gd turns their cones red.
var spotters: Array[CampPerson] = []
## The party's music, playing from the speaker, and how many beats into it the party
## is (it counts on, and goes back when the music loops).
var party: AudioStreamPlayer3D
var beat := 0.0
## Level 1's puzzles (camp_puzzles.gd).
var puzzles: CampPuzzles
## The fire's life in the open world: its strength, the woodpile and the bucket
## (camp_fire.gd, 8 Nov 2026). The flames, light and sparks follow its strength.
var campfire: CampFire
## Dismantle the tent: the camper's tent's four pegs (camp_tent.gd, 8 Nov 2026).
var tent_pegs: CampTent
## Since 29 Nov 2026: the green tent's four pegs, the same task (camp_tent.gd).
var other_tent_pegs: CampTent
## Raid the bear bag: the food bag hung in the tree east of the fire (camp_bear_bag.gd,
## 10 Nov 2026).
var bear_bag: CampBearBag
## The girl's chair by the fire (camp_chair.gd; the balloons' till 27 Nov 2026), where she sits.
var chair: CampChair
## Trip a camper with the crate's rope (camp_trip.gd, 27 Nov 2026): the coil, its tie spots and the line.
var trip: CampTrip
## Lose the camper's hammer in the stream (camp_mallet.gd, 27 Nov 2026): his mallet, down by his peg when he's done.
var mallet: CampMallet
## The stump the speaker stands on (since 30 Nov 2026, `_build_stump`).
var speaker_stump: StaticBody3D
## True while the speaker's playing (the party's music can play): since 30 Nov 2026, while it's up on its stump.
var music_on: bool:
	get:
		return puzzles == null or puzzles.music_on

var _t := 0.0
## Until his next footfall noise while he runs (RUN_NOISE_EVERY).
var _run_noise_t := 0.0
var _fire_light: OmniLight3D
var _sparks: CPUParticles3D
var _flames: Array[Dictionary] = []
var _dance_players: Array[AnimationPlayer] = []
var _woofer: MeshInstance3D
var _mallet_hand: MeshInstance3D
var _player: Player
var _input: CampInput
var _waves: SoundWaves


func _ready() -> void:
	_build_fire()
	for seat: Array in LOGS:
		_build_log(seat[0], seat[1], seat[2])
	var tent := _prop(TENT, CAMPER_TENT, Vector3(2.3, 1.2, 2.1))
	_add_pegs(tent)
	var other := _prop(TENT, OTHER_TENT, Vector3(2.3, 1.2, 2.1))
	_add_pegs(other)
	_recolor(other, TENT_WALLS, OTHER_TENT_COLOR)
	var table := _prop(TABLE_WITH_LAPTOP, TABLE, Vector3.ZERO)
	_table_legs(table)
	_set_table(table)
	var speaker := _build_speaker()
	_build_picnic_table()
	var cooler := _prop(COOLER, COOLER_AT, Vector3(0.58, 0.36, 0.36))
	# On the picnic table's top (since 24 Nov 2026).
	cooler.position.y = PICNIC_TOP
	cooler.add_to_group("food")
	# Since 8 Dec 2026 the s'mores are his to pick up and eat (camp_food.gd; the author: "all the food items should be
	# eatable apart from the cake"), each a light body standing on the log, its foot on the log's top (0.34 m, as the
	# kettle's on the other log, camp_dressing.gd). Till then each stood there as a model alone, its middle 0.33 m up.
	food = CampFood.new()
	food.camp = self
	add_child(food)
	for i in 3:
		var smore := (load(SMORE) as PackedScene).instantiate() as Node3D
		var on_log: Array = LOGS[0]
		var along := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(on_log[1]))
		food.add(smore, _v3(on_log[0], 0.34) + along * (-0.25 + 0.16 * i), 0.7 * i, "Smore")
	# The donut, since 8 Dec 2026 on the other log seat, by the fire's south side, DONUT_ON along it from its middle: the
	# kettle and the mug's end is the other (camp_dressing.gd). It stood on the party table, by the laptop, out of his
	# reach (its top 0.742 m up); the author, for it to be eaten too: "Yes, both".
	var seat: Array = LOGS[1]
	var seat_along := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(seat[1]))
	food.add((load(DONUT) as PackedScene).instantiate() as Node3D, _v3(seat[0], 0.34) + seat_along * DONUT_ON, 0.4,
		"Donut")
	_build_string_lights()
	_build_bushes()

	var rope_end: Vector3 = tent.transform * TENT_ROPE_ENDS[1]
	var facing := Basis(Vector3.UP, deg_to_rad(CAMPER_FACING))
	var routines := _routines(rope_end - facing * Vector3(HAMMER_PEG.x, 0, HAMMER_PEG.z), cooler)
	camper = _person(CAMPER, routines[0], "guy", CAMPER_SPEEDS, CAMPER_GRIP)
	camper.add_to_group("camper")
	_give_mallet(camper)
	for i in DANCERS.size():
		var dancer := _person(DANCERS[i][0], routines[i + 1], "guy" if i == 0 else "girl",
			MAN_SPEEDS if i == 0 else GIRL_SPEEDS, MAN_GRIP if i == 0 else GIRL_GRIP)
		dancers.append(dancer)
		var anim := dancer.anim
		anim.speed_scale = MUSIC_BPM / DANCE_BPM
		anim.seek(fposmod(DANCE_OFFSETS[i], 4.0) * 60.0 / DANCE_BPM, true)
		_dance_players.append(anim)
	# The low-poly man looks after the girl, and comes at the raccoon from the other side.
	dancers[1].protector = dancers[0]
	dancers[0].protects = dancers[1]
	dancers[0].flank_side = -1.0
	keeper = _person(LOWPOLY_MAN, routines[3], "guy", MAN_SPEEDS, MAN_GRIP, "fire_keeper")
	_retexture(keeper, KEEPER_MATERIAL, load(KEEPER_TEXTURE))

	puzzles = CampPuzzles.new()
	puzzles.camp = self
	puzzles.tasks = tasks
	puzzles.fire = FIRE
	puzzles.cooler = cooler
	puzzles.speaker = speaker
	puzzles.stump = speaker_stump
	puzzles.table = table
	add_child(puzzles)
	# Since 8 Dec 2026 the bag of marshmallows is his to eat too (camp_food.gd): once he starts on it, it's gone.
	food.adopt(puzzles.bag, "Marshmallows", puzzles.bag_eaten)
	# Before the walkways are baked, so the people go round the woodpile and the bucket.
	campfire = CampFire.new()
	campfire.camp = self
	campfire.position = _v3(FIRE)
	campfire.stoke_at = _v3(FIRE + STOKE)
	add_child(campfire)
	tent_pegs = CampTent.new()
	tent_pegs.camp = self
	tent_pegs.tent = tent
	tent_pegs.peg_mesh = _peg_mesh()
	add_child(tent_pegs)
	# Since 29 Nov 2026 the green tent comes down the same way (the author: "for tent task it should be any of the two
	# tents u have built"): its own four pegs; the first of the two to fall ticks the task.
	other_tent_pegs = CampTent.new()
	other_tent_pegs.camp = self
	other_tent_pegs.tent = other
	other_tent_pegs.peg_mesh = tent_pegs.peg_mesh
	add_child(other_tent_pegs)
	# Before the walkways are baked, so the people go round its trunk.
	bear_bag = CampBearBag.new()
	bear_bag.camp = self
	bear_bag.forest = forest
	bear_bag.position = _v3(FIRE + CampBearBag.TREE)
	add_child(bear_bag)
	# The girl's chair (camp_chair.gd): Let the balloons go's chair, standing there from the start since
	# 27 Nov 2026, when the balloons went. She sits on it for a while. It faces the fire.
	chair = CampChair.new()
	chair.camp = self
	chair.position = _v3(Forest.CAMP + CampChair.PLACE)
	chair.rotation.y = _chair_yaw()
	add_child(chair)
	# Trip a camper with the crate's rope (27 Nov 2026, camp_trip.gd), after the fire, the bear bag's tree and the
	# chair, whose places it ties to; before the walkways are baked, so the people go round its crate and barrel.
	trip = CampTrip.new()
	trip.camp = self
	add_child(trip)
	# Lose the camper's hammer in the stream (27 Nov 2026, camp_mallet.gd): the mallet he puts down by his peg once
	# he's done hammering, and what he does when it's gone.
	mallet = CampMallet.new()
	mallet.camp = self
	add_child(mallet)
	# Eat the pizza (23 Nov 2026): a cloth over the table's pizza end, the boxes on it, to pull off.
	pizza = CampPizza.new()
	pizza.camp = self
	pizza.table = table
	pizza.slices = table_pizza
	add_child(pizza)
	# The fire keeper's box (23 Nov 2026), standing near the camp's edge (keeper_box.gd AT), before the
	# walkways are baked so they go round it. In the tutorial he takes the pot and its stand out of it
	# (camp_tutorial.gd).
	keeper_box = KeeperBox.new()
	add_child(keeper_box)
	keeper_box.put_down(KeeperBox.spot(FIRE), deg_to_rad(KeeperBox.TURN))
	# Scare a camper, and dragging the box about (23 Nov 2026).
	box_task = CampBox.new()
	box_task.camp = self
	box_task.box = keeper_box
	add_child(box_task)
	# The camp dressed with props and plants from the camping pack (26 Nov 2026: "it feels really empty"),
	# those whose files are on disk; before the walkways are baked, so they go round the solid ones.
	dressing = CampDressing.new()
	dressing.fire = FIRE
	dressing.food = food
	add_child(dressing)
	# Its small loose things (since 29 Nov 2026) are solid to him alone: the people pass through them too, and through
	# the food (since 8 Dec 2026).
	dressing.pass_through(people)
	food.pass_through(people)
	# Sets the people's cones' shader from the above (cone_driver.gd).
	var driver := ConeDriver.new()
	driver.camp = self
	add_child(driver)
	_bake_walkways()
	# The walkways go round the keeper's box; from now he can dive into it (keeper_box.gd).
	keeper_box.unsolid()
	# The occupancy map, after the walkways, whose colliders it reads its walls from on its first physics tick, and
	# after the people, so on each tick it runs after them (camp_leads.gd); and its F3 view (since 10 Dec 2026).
	leads = CampLeads.new()
	leads.camp = self
	add_child(leads)
	leads_view = LeadsView.new()
	leads_view.leads = leads
	add_child(leads_view)
	# After the raccoon in the level, so an E next to something he can use goes to it first.
	_input = CampInput.new()
	_input.camp = self
	get_parent().add_child.call_deferred(_input)
	_waves = SoundWaves.new()
	_waves.camp = self
	get_parent().add_child.call_deferred(_waves)
	_process(0.0)


## Each one's routine, as camp_person.gd runs it: the camper, the low-poly man, the girl,
## the fire keeper. `peg` is where the camper stands to peg out his tent.
func _routines(peg: Vector3, cooler: Node3D) -> Array:
	var toward_fire := func(at: Vector2) -> float:
		var d := FIRE - at
		return atan2(d.x, d.y)
	var dance := MUSIC_BPM / DANCE_BPM
	var front := cooler.global_basis.z
	var drink := cooler.global_position + front * DRINK_AT
	var man_at: Vector2 = DANCERS[0][1]
	var girl_at: Vector2 = DANCERS[1][1]
	# Since 21 Nov 2026 (CHANGE-BRIEF.md, "out of the camp with the girl", and "the girl's new
	# step comes after warming her hands") she minded the balloons after warming her hands
	# (camp_balloons.gd); since 22 Nov 2026 she sat on their chair after that (her `sit` clip). Since
	# 27 Nov 2026, with the balloons gone (the revision "a trip line takes the balloons' place"), she
	# goes from warming her hands straight to her chair (camp_chair.gd), then dances again.
	var seat := _chair_spot(CampChair.SIT)
	# She faces the chair's way (its -Z); a person faces their +Z, so half a turn on from its yaw.
	var facing := _chair_yaw() + PI
	# Since 28 Nov 2026 the camper thinks of his pizza as he walks over to it (camp_person.gd `thought`; the author:
	# "You can add the pizza one to the fat guy as well ... when he walks to the pizza").
	var pizza_step := _activity("pizza", _v3(FIRE + PIZZA), PI, "idle", 1.0, PIZZA_TIME, "dance", 0.4)
	pizza_step["thought"] = "pizza"
	return [
		[_activity("peg", peg, deg_to_rad(CAMPER_FACING), "hammer", 1.0, PEG_TIME),
			_activity("roast", _v3(FIRE + ROAST), toward_fire.call(FIRE + ROAST), "roast", 1.0, ROAST_TIME, "bend"),
			pizza_step],
		[_activity("dance", _v3(man_at), toward_fire.call(man_at), "dance", dance, DANCE_TIME),
			_activity("drink", Vector3(drink.x, 0, drink.z), atan2(-front.x, -front.z), "drink", 1.0, DRINK_TIME)],
		[_activity("dance", _v3(girl_at), toward_fire.call(girl_at), "dance", dance, GIRL_DANCE_TIME),
			_activity("warm", _v3(FIRE + WARM), toward_fire.call(FIRE + WARM), "idle", 1.0, WARM_TIME, "dance", 0.4),
			_activity("sit", _v3(seat), facing, "sit", 1.0, GIRL_SIT_TIME, "idle")],
		[_activity("eat", _v3(FIRE + KEEPER_EAT), 0.0, "idle", 1.0, KEEPER_EAT_TIME, "dance", 0.4),
			_activity("stoke", _v3(FIRE + STOKE), toward_fire.call(FIRE + STOKE), "bend", 1.0, STOKE_TIME)],
	]


## The way the girl's chair faces (its -Z, camp_chair.gd), as a yaw: toward the fire.
func _chair_yaw() -> float:
	var to_fire: Vector2 = FIRE - (Forest.CAMP + CampChair.PLACE)
	return atan2(-to_fire.x, -to_fire.y)


## Since 28 Nov 2026 (CHANGE-BRIEF.md, "the bear bag dropped on the girl, lured under it in her own chair"): the girl's
## chair has been dragged (camp_chair.gd). Her sit step's place and the way she faces there follow it, from where it
## stands now, and so does the trip line's tie place at it (camp_trip.gd `move_spot`).
func chair_moved() -> void:
	for person in people:
		if person.role != "girl":
			continue
		for step: Dictionary in person.routine:
			if step.name == "sit":
				step.at = chair.sit_spot()
				step.yaw = chair.sit_yaw()
	if trip:
		trip.move_spot("chair", chair.middle())


## A place given from the chair's PLACE in its own (turned) space, in the camp (x, z).
func _chair_spot(local: Vector2) -> Vector2:
	var turned := Basis(Vector3.UP, _chair_yaw()) * Vector3(local.x, 0.0, local.y)
	return Forest.CAMP + CampChair.PLACE + Vector2(turned.x, turned.z)


func _activity(name: String, at: Vector3, yaw: float, clip: String, speed: float, time: Vector2,
		fallback := "", fallback_speed := 1.0) -> Dictionary:
	return {"name": name, "at": at, "yaw": yaw, "clip": clip, "speed": speed, "time": time,
		"fallback": fallback, "fallback_speed": fallback_speed}


func _physics_process(delta: float) -> void:
	clock += delta
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
		if _player:
			_player.chittered.connect(_on_chitter)
			_player.landed.connect(_on_landed)
			_input.player = _player
			_waves.player = _player
	if _player and not _player.climbing:
		gave_up_on_tree = false
	# His running: a footfall noise every so often while he runs.
	if _player and _player.running:
		_run_noise_t -= delta
		if _run_noise_t <= 0.0:
			_run_noise_t = RUN_NOISE_EVERY
			noise(_player.global_position, HEAR_STEPS, 0.0, true)
	else:
		_run_noise_t = 0.0


## New Game (main.gd): the party starts up, if the speaker's plugged in.
func start_party() -> void:
	if party and music_on and not party.playing:
		party.play()


## True while the men are letting him be up a tree (gave_up_on_tree), or (since 7 Dec 2026) while the finale holds
## them (finale_hold).
func let_be() -> bool:
	return finale_hold or gave_up_on_tree and _player != null and _player.climbing


## Someone has just seen him at `at`.
func saw(at: Vector3) -> void:
	last_seen = clock
	last_seen_at = at
	# The occupancy map: all of its chance on him, and its leads dropped (camp_leads.gd, since 10 Dec 2026).
	if leads:
		leads.seen(at)


## True if someone has seen him within the last `seconds`.
func seen_within(seconds: float) -> bool:
	return clock - last_seen <= seconds


## True if `at` is in the fire's light while it burns in the open world (camp_fire.gd
## `cycle`), where the people see him further unless he crouches (camp_person.gd
## FIRELIT_SIGHT): within FIRELIGHT of its light's reach, which shrinks as it burns down.
func in_firelight(at: Vector3) -> bool:
	if campfire == null or not campfire.open_world or not campfire.burning():
		return false
	var d := Vector2(at.x - FIRE.x, at.z - FIRE.y).length()
	return d < _fire_light.omni_range * FIRELIGHT


## True if a camper at `at` is by the fire while it burns high in the open world: their
## cone isn't drawn (FIRE_NEAR, FIRE_UP).
func by_fire_up(at: Vector3) -> bool:
	if campfire == null or not campfire.open_world or campfire.strength < FIRE_UP:
		return false
	return Vector2(at.x - FIRE.x, at.z - FIRE.y).length() < FIRE_NEAR


## True if `at` is in the camp, give or take `margin` metres.
func in_camp(at: Vector3, margin := 0.0) -> bool:
	return Vector2(at.x, at.z).distance_to(Forest.CAMP) < CAMP_ZONE + margin


## Someone has just taken fright: the others catch it (camp_person.gd).
func frighten() -> void:
	frightened = clock


## Someone watching for him (`by`) has just spotted him: every cone goes once the red's
## over. Once the cones have gone, the next spotting starts a new list of who did.
func spot(by: CampPerson = null) -> void:
	if clock >= cones_shown_until():
		spotters.clear()
	if by and not by in spotters:
		spotters.append(by)
	spotted_at = clock
	for person in people:
		person.hide_cone()


## Until when every cone shows after the last spotting: its red, then its fade.
func cones_shown_until() -> float:
	return spotted_at + VisionCone.RED_TIME + VisionCone.FADE_OUT


## A noise at `at` that carries `radius` metres (less while the party's music plays,
## unless it's `sharp`, as his laugh is): whoever's within it hears it and wonders.
## `freeze` catches dancers mid-move first (camp_person.gd `hear`).
## Since 10 Dec 2026 a noise anyone hears is a lead for the occupancy map (camp_leads.gd), before they hear it; but
## not with `lead` false, as the music cutting out (camp_puzzles.gd), which tells them nothing of where he is. The map
## sends one man to it, and the others who hear it look from where they stand (camp_leads.gd `heard`); with `send`
## false (the keeper's box, which sends its own: camp_box.gd `_rustle`), it sends nobody.
func noise(at: Vector3, radius: float, freeze := 0.0, sharp := false, lead := true, send := true) -> void:
	var r := radius * (PARTY_MASK if music_on and not sharp else 1.0)
	var heard_by: Array[CampPerson] = []
	for person in people:
		var d := person.global_position - at
		if Vector2(d.x, d.z).length() <= r:
			heard_by.append(person)
	var orders := {}
	if lead and leads and not heard_by.is_empty():
		orders = leads.heard(at, heard_by, sharp, send)
	for person in heard_by:
		person.hear(at, freeze, sharp, orders.get(person, CampPerson.Heard.AS_NOW))


## His laugh: heard HEAR_CHITTER round, the music or not.
func _on_chitter() -> void:
	noise(_player.global_position, HEAR_CHITTER, 0.0, true)


## Down from a jump: heard HEAR_STEPS round, as his running is.
func _on_landed() -> void:
	noise(_player.global_position, HEAR_STEPS, 0.0, true)


## What the people do with the camp's things (camp_puzzles.gd does the work).
func lift(item: RigidBody3D) -> void:
	puzzles.lift(item)


func put_down(item: RigidBody3D, at: Vector3) -> void:
	puzzles.put_down(item, at)


func take_back(item: RigidBody3D) -> void:
	puzzles.take_back(item)


func home_of(item: Node3D) -> Vector3:
	if bear_bag and item in bear_bag.treats:
		return bear_bag.bag_at()
	# Since 27 Nov 2026: the camper's mallet goes back by his peg (camp_mallet.gd).
	if mallet and item == mallet.body:
		return mallet.home()
	return puzzles.home_of(item)




func _process(delta: float) -> void:
	_t += delta
	var n := sin(_t * 7.3) * 0.5 + sin(_t * 13.1 + 1.7) * 0.3 + sin(_t * 23.7 + 0.4) * 0.2
	# By the fire's strength (camp_fire.gd): at full, as it always was; lower, smaller
	# flames, a dimmer light that reaches less far; out, none; lit from cold, a flare.
	var s: float = campfire.strength if campfire else 1.0
	var flare: float = campfire.flare if campfire else 0.0
	var tall := (0.35 + 0.65 * s) * (1.0 + 0.9 * flare)
	var wide := (0.6 + 0.4 * s) * (1.0 + 0.5 * flare)
	_fire_light.light_energy = FIRE_ENERGY * (1.0 + 0.12 * n) * (pow(s, 0.8) + 1.2 * flare)
	_fire_light.omni_range = FIRE_RANGE * (0.45 + 0.55 * s)
	_sparks.emitting = s > 0.25
	for flame: Dictionary in _flames:
		var ph: float = flame.phase
		var node: MeshInstance3D = flame.node
		node.visible = s > 0.0
		var lick := 1.0 + 0.22 * sin(_t * flame.rate + ph) + 0.1 * sin(_t * 17.0 + ph * 2.0)
		var width := 1.0 + 0.08 * sin(_t * 9.0 + ph)
		node.scale = Vector3(flame.size * width * wide, flame.height * lick * tall, flame.size * width * wide)
		node.rotation = Vector3(0.14 * sin(_t * 3.1 + ph), flame.yaw, 0.14 * sin(_t * 2.7 + ph * 1.3))
	_keep_the_beat()
	if _mallet_hand:
		# In his hand while he's hammering. Down by the peg while he's not: since 27 Nov 2026 that's the mallet he can
		# take (camp_mallet.gd), not a picture of it.
		_mallet_hand.visible = camper.anim.current_animation == "hammer"


## Keeps the party's music on the level music's beat, the dancers on that beat, and
## the speaker thumping. With the level music stopped, the party keeps its own time.
func _keep_the_beat() -> void:
	var beats := _t * MUSIC_BPM / 60.0
	var heard := -1.0
	if music and music.playing:
		heard = music.get_playback_position()
		if party and party.playing:
			var length := party.stream.get_length()
			if absf(_wrapped(fposmod(heard, length) - party.get_playback_position(), length)) > PARTY_SLACK:
				party.seek(fposmod(heard, length))
	elif party and party.playing:
		heard = party.get_playback_position()
	if heard >= 0.0:
		heard += AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
		beats = (heard - MUSIC_DOWNBEAT) * MUSIC_BPM / 60.0
		for i in _dance_players.size():
			var anim := _dance_players[i]
			if anim.current_animation != "dance":
				continue
			var want := fposmod(beats + DANCE_OFFSETS[i], 4.0) * 60.0 / DANCE_BPM
			if absf(_wrapped(want - anim.current_animation_position, anim.current_animation_length)) > SYNC_SLACK:
				anim.seek(want, true)
	beat = beats
	var thump := pow(1.0 - fposmod(beats, 1.0), 6.0)
	_woofer.scale = Vector3(1.0 + 0.06 * thump, 1.0 + 0.06 * thump, 1.0 + 0.5 * thump)


# --- The fire ----------------------------------------------------------------

func _build_fire() -> void:
	var pit := StaticBody3D.new()
	pit.position = _v3(FIRE)
	add_child(pit)
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.62
	shape.height = 0.6
	col.shape = shape
	col.position = Vector3(0, 0.3, 0)
	pit.add_child(col)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Scorched ground, the ash bed, and a ring of stones, sooty and darker than the
	# forest's rocks.
	var ground := LowPoly.loft([Vector3(0, 0.0, 0), Vector3(0, 0.008, 0)], [Vector2(0.95, 0.95), Vector2(0.95, 0.95)],
		12, LowPoly.solid(CHAR.lerp(Forest.GRASS, 0.45)))
	st.append_from(ground, 0, Transform3D.IDENTITY)
	var ash := LowPoly.loft([Vector3(0, 0.0, 0), Vector3(0, 0.03, 0)], [Vector2(0.44, 0.44), Vector2(0.4, 0.4)],
		10, LowPoly.solid(ASH))
	st.append_from(ash, 0, Transform3D.IDENTITY)
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var stones := 11
	for i in stones:
		var a := TAU * (i + rng.randf_range(-0.15, 0.15)) / stones
		var r := rng.randf_range(0.11, 0.15)
		var shade := rng.randf_range(0.25, 0.4)
		LowPoly.add_icosphere(st, Vector3(cos(a) * 0.55, r * 0.55, sin(a) * 0.55), Vector3(r * 1.25, r, r), 1, 0.18,
			i, func(_n: Vector3) -> Color: return Forest.ROCK.darkened(shade), -0.3)
	# Burning logs, leaning in to the middle like a tent, charred, glowing at the ends.
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		var from := Vector3(cos(a) * 0.4, 0.05, sin(a) * 0.4)
		var to := Vector3(cos(a) * 0.06, 0.34, sin(a) * 0.06)
		var burnt := LowPoly.loft([from, from.lerp(to, 0.7), to], [Vector2(0.055, 0.055), Vector2(0.05, 0.05),
			Vector2(0.035, 0.035)], 6,
			func(segment: int, _side: int, _n: Vector3) -> Color: return EMBER if segment >= 1 else CHAR)
		st.append_from(burnt, 0, Transform3D.IDENTITY)
	_mesh(LowPoly.commit(st), pit, true)

	# The flames: a tall one in the middle and smaller ones round it, flickering.
	var flame_mesh := _flame_mesh()
	var material := ShaderMaterial.new()
	material.shader = FireShader
	for f: Array in [[Vector3(0, 0.06, 0), 0.62, 1.0], [Vector3(0.1, 0.06, 0.05), 0.42, 0.75],
			[Vector3(-0.09, 0.06, 0.07), 0.38, 0.7], [Vector3(0.02, 0.06, -0.11), 0.45, 0.8],
			[Vector3(-0.08, 0.06, -0.06), 0.33, 0.65]]:
		var flame := MeshInstance3D.new()
		flame.mesh = flame_mesh
		flame.material_override = material
		flame.position = f[0]
		flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flame.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		pit.add_child(flame)
		_flames.append({"node": flame, "height": f[1], "size": f[2] * 0.11, "phase": rng.randf() * TAU,
			"rate": rng.randf_range(6.0, 9.0), "yaw": rng.randf() * TAU})

	_fire_light = OmniLight3D.new()
	_fire_light.light_color = FIRE_LIGHT
	_fire_light.light_energy = FIRE_ENERGY
	_fire_light.omni_range = FIRE_RANGE
	_fire_light.omni_attenuation = 1.4
	_fire_light.shadow_enabled = true
	_fire_light.position = Vector3(0, 0.7, 0)
	_fire_light.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	pit.add_child(_fire_light)

	var sparks := CPUParticles3D.new()
	sparks.amount = 14
	sparks.lifetime = 1.6
	sparks.position = Vector3(0, 0.35, 0)
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = 0.12
	sparks.direction = Vector3.UP
	sparks.spread = 20.0
	sparks.gravity = Vector3(0, 0.25, 0)
	sparks.initial_velocity_min = 0.45
	sparks.initial_velocity_max = 0.9
	sparks.scale_amount_min = 0.6
	sparks.scale_amount_max = 1.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.75, 0.35, 1.0))
	ramp.set_color(1, Color(1.0, 0.3, 0.1, 0.0))
	sparks.color_ramp = ramp
	var dot := QuadMesh.new()
	dot.size = Vector2(0.025, 0.025)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.vertex_color_use_as_albedo = true
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	dot.material = glow
	sparks.mesh = dot
	pit.add_child(sparks)
	_sparks = sparks


## One flame, 1 m tall and 1 m round, scaled by each: a bulb that licks up to a point,
## pale at the root and red at the tip.
func _flame_mesh() -> ArrayMesh:
	return LowPoly.loft([Vector3(0, 0, 0), Vector3(0, 0.22, 0), Vector3(0, 0.55, 0), Vector3(0, 1.0, 0)],
		[Vector2(0.7, 0.7), Vector2(1.0, 1.0), Vector2(0.55, 0.55), Vector2(0.02, 0.02)], 6,
		func(segment: int, _side: int, _n: Vector3) -> Color: return FLAMES[clampi(segment, 0, FLAMES.size() - 1)])


# --- Logs, props and pegs ------------------------------------------------------

## A log to sit on: its bark the forest's LOG, its cut ends WOOD, with a collider.
func _build_log(at: Vector2, deg: float, length: float) -> void:
	var body := StaticBody3D.new()
	body.position = _v3(at)
	body.rotation.y = deg_to_rad(deg)
	add_child(body)
	var r := 0.17
	var mesh := LowPoly.loft([Vector3(-length * 0.5, r, 0), Vector3(-length * 0.15, r * 1.04, 0),
		Vector3(length * 0.2, r * 0.98, 0), Vector3(length * 0.5, r, 0)],
		[Vector2(r, r), Vector2(r * 1.04, r * 1.04), Vector2(r * 0.98, r * 0.98), Vector2(r * 0.95, r * 0.95)], 8,
		func(segment: int, _side: int, _n: Vector3) -> Color: return Forest.WOOD if segment < 0 or segment > 2 else Forest.LOG)
	_mesh(mesh, body, true)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(length, r * 2.0, r * 2.0)
	col.shape = shape
	col.position = Vector3(0, r, 0)
	body.add_child(col)


## One of the assets, standing at `place` ([x, z], degrees), with a box collider of
## `size` on the ground under it (none if `size` is zero).
func _prop(path: String, place: Array, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = _v3(place[0])
	body.rotation.y = deg_to_rad(place[1])
	add_child(body)
	_model(path, body)
	if size != Vector3.ZERO:
		_box(body, size, Vector3(0, size.y * 0.5, 0))
	return body


## The picnic table the cooler stands on (PICNIC, 24 Nov 2026): the model at PICNIC_SCALE, and colliders
## for what he stands on and bumps into: its top, its two benches, and the frames of its legs. The body
## isn't scaled; the model under it is. Solid, so the campers' walkways are baked round it.
func _build_picnic_table() -> void:
	var body := StaticBody3D.new()
	body.position = _v3(PICNIC_AT[0])
	body.rotation.y = deg_to_rad(PICNIC_AT[1])
	# Since 27 Nov 2026: F by it hops him up onto its top from any side (player.gd HOP_UP_*).
	body.add_to_group("hop_up")
	add_child(body)
	var model := _model(PICNIC, body)
	model.scale = Vector3.ONE * PICNIC_SCALE
	var length := PICNIC_HALF.x * 2.0
	# The top as a solid block down to the ground: from a bench he meets a plain step up, 0.32 m. (A thin top
	# with room under it caught the front of him under its edge as he jumped, and threw him back.)
	_box(body, Vector3(length, PICNIC_TOP, PICNIC_HALF.y * 2.0), Vector3(0, PICNIC_TOP * 0.5, 0))
	for side: float in [-1.0, 1.0]:
		_box(body, Vector3(length, 0.04, PICNIC_BENCH_HALF * 2.0),
			Vector3(0, PICNIC_BENCH - 0.02, side * PICNIC_BENCH_OUT))
		_box(body, Vector3(0.1, PICNIC_TOP - 0.05, (PICNIC_BENCH_OUT + PICNIC_BENCH_HALF) * 2.0),
			Vector3(side * PICNIC_LEGS, (PICNIC_TOP - 0.05) * 0.5, 0))


## The table is open underneath, so the raccoon can walk under it: its collider is its
## top and its four legs (TABLE_TOP high, TABLE_LEGS apart), not a block to the ground.
func _table_legs(table: Node3D) -> void:
	_box(table, Vector3(1.28, 0.06, 0.83), Vector3(0, TABLE_TOP - 0.03, 0))
	for x: float in [-TABLE_LEGS.x, TABLE_LEGS.x]:
		for z: float in [-TABLE_LEGS.y, TABLE_LEGS.y]:
			_box(table, Vector3(0.06, TABLE_TOP, 0.06), Vector3(x, TABLE_TOP * 0.5, z))


func _box(body: Node3D, size: Vector3, at: Vector3) -> void:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = at
	body.add_child(col)


func _model(path: String, parent: Node) -> Node3D:
	var model: Node3D = (load(path) as PackedScene).instantiate()
	parent.add_child(model)
	return model


## Gives every surface of `node` whose material is called `material` the colour `c`
## instead, in a copy of that material.
func _recolor(node: Node, material: String, c: Color) -> void:
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if mat and mat.resource_name == material:
				var copy := mat.duplicate() as BaseMaterial3D
				copy.albedo_color = c
				mi.set_surface_override_material(s, copy)


## The bushes to hide in (BUSH, and since 24 Nov 2026 BACK_BUSH).
func _build_bushes() -> void:
	bush = _build_bush(BUSH, 401, 0.7)
	back_bush = _build_bush(BACK_BUSH, 402, 2.3)


## A bush to hide in at `place` (from the fire): one of the forest's bushes (its seed `kind`, turned `turn`
## radians), see-through round him like theirs, with a hiding spot (hide_spot.gd) its size. Nothing
## solid: he walks into it.
func _build_bush(place: Vector2, kind: int, turn: float) -> HideSpot:
	var at := _v3(FIRE + place)
	var spot := HideSpot.new()
	spot.position = at
	spot.height = BUSH_HEIGHT
	# He dives right into it, and it rustles; his eyes peek out (since 7 Nov 2026, when
	# the author found hiding "clunky").
	spot.dive = true
	if forest:
		var leaves := MeshInstance3D.new()
		leaves.mesh = forest.night_mesh(forest._bush_mesh(kind))
		leaves.material_override = forest.see_through
		leaves.position = at
		leaves.rotation.y = turn
		leaves.scale = Vector3.ONE * 1.2
		add_child(leaves)
		spot.leaves = leaves
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = BUSH_HIDE
	shape.height = BUSH_HEIGHT
	col.shape = shape
	col.position.y = BUSH_HEIGHT * 0.5
	spot.add_child(col)
	add_child(spot)
	return spot


## Gives every surface of `node` whose material is called `material` the texture
## `texture` instead, in a copy of that material.
func _retexture(node: Node, material: String, texture: Texture2D) -> void:
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if mat and mat.resource_name == material:
				var copy := mat.duplicate() as BaseMaterial3D
				copy.albedo_texture = texture
				mi.set_surface_override_material(s, copy)


## Pegs where the tent's guy ropes reach the ground.
func _add_pegs(tent: Node3D) -> void:
	for end: Vector3 in TENT_ROPE_ENDS:
		_mesh(_peg_mesh(), tent).position = end


func _peg_mesh() -> ArrayMesh:
	return LowPoly.loft([Vector3(0, 0, 0), Vector3(0, HAMMER_PEG.y, 0)], [Vector2(0.012, 0.012),
		Vector2(0.016, 0.016)], 5, LowPoly.solid(PEG))


## The table's food: five slices of the pizza left (the pizza-slice asset five times,
## as in the asset room). The donut beside the laptop moved to a log seat on 8 Dec 2026 (DONUT_ON).
func _set_table(table: Node3D) -> void:
	var pizza := Node3D.new()
	pizza.position = Vector3(-0.38, 0.742, 0.12)
	table.add_child(pizza)
	table_pizza = pizza
	for k in 5:
		var slice := _model(PIZZA_SLICE, pizza)
		slice.rotation.y = k * PI / 4.0
		slice.position = -(Basis(Vector3.UP, k * PI / 4.0) * Vector3(0, 0, 0.1))


# --- The people ----------------------------------------------------------------

## Where the people can walk round the camp, so they go round the tents, the fire and
## the trees rather than into them: a navigation mesh baked over the camp and a little
## beyond it from the level's static colliders (the forest's trunks and walls, the
## campsite's props), on a flat floor. Its cells (WALK_CELL) are fine enough that a
## log (0.34 m) is something to go round, not a step up, and that there's a way into
## the gap between the log and the fire, where the camper roasts.
func _bake_walkways() -> void:
	var map := get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(map, WALK_CELL.x)
	NavigationServer3D.map_set_cell_height(map, WALK_CELL.y)
	var nav := NavigationMesh.new()
	nav.cell_size = WALK_CELL.x
	nav.cell_height = WALK_CELL.y
	# Whole cells, as the bake rounds them up anyway.
	nav.agent_radius = WALK_CELL.x * 3.0
	nav.agent_height = WALK_CELL.y * 35.0
	nav.agent_max_climb = WALK_CELL.y * 2.0
	nav.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	# Since 27 Nov 2026 the stream's water too (forest.gd WATER_LAYER), where it runs past the camp's north edge; since
	# 30 Nov 2026 the chase's lane's fences, on the water's layer, and its broken board's gap (chase_lane.gd GAP_LAYER);
	# since 14 Dec 2026 the chase's run's walls on the water's layer, its fallen trunk's gap on the gap's, and the lip's
	# edge on its own (chase_lane.gd EDGE_LAYER), so the walkways stop at the lip. Since 16 Dec 2026 (CHANGE-BRIEF.md,
	# "the men climb the stone, and he rolls down to the road") not the gap's layer, which holds only the stone's gap
	# now: their way runs through it, it stops them, and they climb over (camp_person.gd `_stone_tick`).
	nav.geometry_collision_mask = 1 | Forest.WATER_LAYER | Player.EDGE_LAYER
	var reach := CAMP_ZONE + 6.0
	var box := Rect2(Forest.CAMP.x - reach, Forest.CAMP.y - reach, reach * 2.0, reach * 2.0)
	# Since 30 Nov 2026 on along the chase's lane (chase_lane.gd), from the camp's east edge to the forest's north-east,
	# so chasing him they follow it, round its fences (camp_person.gd PURSUE); since 14 Dec 2026 down its gully, round
	# its fallen trunk over the bank (since 16 Dec 2026 through the stone), to the lip. Its box is the fenced lane's (chase_lane.gd BAKE_BOX), and from 3 m
	# lower down (the lip's at -3), a whole number of cells, so the camp's part is baked on the same cells as before.
	var lane = forest.lane if forest else null
	if lane:
		box = box.merge(lane.bounds())
	nav.filter_baking_aabb = AABB(Vector3(box.position.x, -4.0, box.position.y), Vector3(box.size.x, 7.0, box.size.y))
	var source := NavigationMeshSourceGeometryData3D.new()
	# Since 14 Dec 2026 the ground's solid (forest.gd `ground_body`: tiles over the flat ground and down the slope),
	# where it was a plane the bake never saw: left out of it, as the plane was, so the walkways are only the floors
	# added below.
	var ground: StaticBody3D = forest.ground_body if forest else null
	var ground_layer := ground.collision_layer if ground else 0
	if ground:
		ground.collision_layer = 0
	NavigationServer3D.parse_source_geometry_data(nav, source, get_parent())
	if ground:
		ground.collision_layer = ground_layer
	var a := Vector3(Forest.CAMP.x - reach, 0.0, Forest.CAMP.y - reach)
	var b := Vector3(Forest.CAMP.x + reach, 0.0, Forest.CAMP.y + reach)
	source.add_faces(PackedVector3Array([a, Vector3(b.x, 0, a.z), b, a, b, Vector3(a.x, 0, b.z)]),
		Transform3D.IDENTITY)
	if lane:
		source.add_faces(lane.floor_faces(), Transform3D.IDENTITY)
	NavigationServer3D.bake_from_source_geometry_data(nav, source)
	var region := NavigationRegion3D.new()
	region.navigation_mesh = nav
	add_child(region)


## One of the humans, starting at the first place in their `routine`, a "guy" or the
## "girl" (camp_person.gd), with their `speeds` (walk, run, chase) and where they hold
## things (`grip`), and a capsule to stop the raccoon. Their node is named after their
## model, or `called`: named before it's added, as camp_person.gd seeds their routine's
## timings from it.
func _person(path: String, routine: Array, role: String, speeds: Array, grip: Vector3, called := "") -> CampPerson:
	var body := CampPerson.new()
	body.name = called if called != "" else path.get_file().get_basename()
	body.position = routine[0].at
	body.rotation.y = routine[0].yaw
	body.routine.assign(routine)
	body.role = role
	body.hand_grip = grip
	body.walk_natural = speeds[0]
	body.run_natural = speeds[1]
	body.chase_speed = speeds[2]
	body.camp = self
	body.model = _model(path, body)
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = 1.6
	col.shape = shape
	col.position = Vector3(0, 0.8, 0)
	body.add_child(col)
	add_child(body)
	people.append(body)
	return body


## The camper's mallet, in his right hand: its handle runs from his palm toward his
## fingers, its rubber head across the end of it.
func _give_mallet(person: Node3D) -> void:
	var skeletons := person.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	var hand := BoneAttachment3D.new()
	hand.bone_name = MALLET_BONE
	skeletons[0].add_child(hand)
	var up := Vector3.UP
	var tip: Vector3 = MALLET_GRIP + up * (MALLET.handle - MALLET.grip)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(LowPoly.loft([MALLET_GRIP - up * MALLET.grip, tip], [Vector2(0.014, 0.014), Vector2(0.014, 0.014)],
		6, LowPoly.solid(HANDLE)), 0, Transform3D.IDENTITY)
	var half: Vector3 = MALLET_ACROSS * MALLET.head * 0.5
	st.append_from(LowPoly.loft([tip - half, tip + half], [Vector2(MALLET.head_r, MALLET.head_r),
		Vector2(MALLET.head_r, MALLET.head_r)], 8, LowPoly.solid(MALLET_HEAD)), 0, Transform3D.IDENTITY)
	_mallet_hand = _mesh(LowPoly.commit(st), hand)
	# Lying by the peg while he's away from it: since 27 Nov 2026 that's camp_mallet.gd's, which he can take.


# --- The music corner and the lights --------------------------------------------

## The speaker (SPEAKER), its woofer thumping on the beat. Since 30 Nov 2026 it stands on a tree stump
## (`_build_stump`), and shoving it off that is camp_puzzles.gd's; till then its cord ran to a power strip
## under the table, and he pulled the plug in its side.
func _build_speaker() -> StaticBody3D:
	speaker_stump = _build_stump()
	var body := StaticBody3D.new()
	body.position = _v3(SPEAKER[0], SPEAKER_STUMP.z)
	body.rotation.y = deg_to_rad(SPEAKER[1])
	add_child(body)
	var size := SPEAKER_SIZE
	_mesh(LowPoly.box(size, SPEAKER_BODY), body).position = Vector3(0, size.y * 0.5, 0)
	for ring: Array in [[0.21, 0.12], [0.47, 0.055]]:
		_mesh(LowPoly.loft([Vector3(0, 0, 0), Vector3(0, 0, 0.012)], [Vector2(ring[1], ring[1]),
			Vector2(ring[1], ring[1])], 10, LowPoly.solid(SPEAKER_RIM)), body).position = Vector3(0, ring[0], size.z * 0.5)
	_woofer = _mesh(LowPoly.loft([Vector3(0, 0, 0), Vector3(0, 0, 0.025)], [Vector2(0.095, 0.095), Vector2(0.03, 0.03)],
		10, LowPoly.solid(SPEAKER_CONE)), body)
	_woofer.position = Vector3(0, 0.21, size.z * 0.5 + 0.01)
	_woofer.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var led := MeshInstance3D.new()
	var dot := SphereMesh.new()
	dot.radius = 0.012
	dot.height = 0.024
	dot.radial_segments = 6
	dot.rings = 3
	dot.material = _glow_material(LED, 2.5)
	led.mesh = dot
	led.position = Vector3(0.13, 0.56, size.z * 0.5)
	body.add_child(led)
	# Since 30 Nov 2026 it goes out while the music's off (camp_puzzles.gd).
	body.set_meta("led", led)
	if ResourceLoader.exists(PARTY_MUSIC):
		party = AudioStreamPlayer3D.new()
		party.stream = load(PARTY_MUSIC)
		party.bus = "SFX"
		party.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		party.unit_size = PARTY_NEAR
		party.volume_db = PARTY_DB if PARTY_HEARD else SILENT_DB
		party.max_db = PARTY_MAX_DB
		party.attenuation_filter_cutoff_hz = PARTY_CUTOFF
		party.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		party.position = Vector3(0, 0.3, size.z * 0.5)
		body.add_child(party)
		if party_from_start:
			party.play()
	else:
		push_warning("The party's music isn't imported yet: %s" % PARTY_MUSIC)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = Vector3(0, size.y * 0.5, 0)
	body.add_child(col)
	return body


## Since 30 Nov 2026: the tree stump the speaker stands on, at SPEAKER (SPEAKER_STUMP): bark round its sides, a
## little wider at its foot, its sawn top pale with a ring. Solid, before the walkways are baked, so the people
## go round it, and he's stopped at it (but not while he shoves at the speaker: camp_puzzles.gd).
func _build_stump() -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = _v3(SPEAKER[0])
	body.rotation.y = deg_to_rad(SPEAKER[1]) + 0.4
	add_child(body)
	var r := SPEAKER_STUMP.x
	var foot := r + SPEAKER_STUMP.y
	var tall := SPEAKER_STUMP.z
	_mesh(LowPoly.loft([Vector3(0, 0, 0), Vector3(0, 0.07, 0), Vector3(0, tall, 0)],
		[Vector2(foot, foot), Vector2(r + 0.01, r + 0.01), Vector2(r, r)], 9, LowPoly.solid(STUMP_BARK)), body)
	_mesh(LowPoly.loft([Vector3(0, tall - 0.004, 0), Vector3(0, tall + 0.004, 0)], [Vector2(r - 0.008, r - 0.008),
		Vector2(r - 0.008, r - 0.008)], 9, LowPoly.solid(STUMP_WOOD)), body)
	_mesh(LowPoly.loft([Vector3(0, tall + 0.004, 0), Vector3(0, tall + 0.006, 0)], [Vector2(r * 0.55, r * 0.55),
		Vector2(r * 0.55, r * 0.55)], 9, LowPoly.solid(STUMP_RING)), body)
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = r
	shape.height = tall
	col.shape = shape
	col.position = Vector3(0, tall * 0.5, 0)
	body.add_child(col)
	return body


## String lights at the back: a wire sagging between wooden poles, with warm bulbs
## hanging from it that glow, and a soft light under each span.
func _build_string_lights() -> void:
	var top := 2.15
	var meshes := []
	for c: Color in BULBS:
		var bulb := SphereMesh.new()
		bulb.radius = 0.03
		bulb.height = 0.07
		bulb.radial_segments = 6
		bulb.rings = 3
		bulb.material = _glow_material(c, BULB_GLOW)
		meshes.append(bulb)
	var count := 0
	for i in POLES.size():
		var p := _v3(POLES[i])
		_mesh(LowPoly.loft([p, p + Vector3(0, top + 0.08, 0)], [Vector2(0.04, 0.04), Vector2(0.035, 0.035)], 6,
			LowPoly.solid(Forest.LOG)), self, true)
		# Since 29 Nov 2026 solid to him alone (player.gd PROP_LAYER; the author: "also many objects there are like
		# that make all solid"), so the people, their sight and their walkways are as they were.
		var pole := StaticBody3D.new()
		pole.collision_layer = Player.PROP_LAYER
		pole.collision_mask = 0
		var col := CollisionShape3D.new()
		var cylinder := CylinderShape3D.new()
		cylinder.radius = 0.05
		cylinder.height = top + 0.08
		col.shape = cylinder
		col.position = Vector3(0, cylinder.height * 0.5, 0)
		pole.add_child(col)
		pole.position = p
		add_child(pole)
		if i == POLES.size() - 1:
			break
		var a := p + Vector3(0, top, 0)
		var b := _v3(POLES[i + 1]) + Vector3(0, top, 0)
		var span := a.distance_to(b)
		var sag := 0.12 * span
		var points := []
		var radii := []
		for k in 13:
			var s := k / 12.0
			points.append(a.lerp(b, s) - Vector3(0, sag * 4.0 * s * (1.0 - s), 0))
			radii.append(Vector2(0.006, 0.006))
		_mesh(LowPoly.loft(points, radii, 4, LowPoly.solid(WIRE)), self)
		var bulbs := int(span / 0.32)
		for k in range(1, bulbs):
			var s := float(k) / bulbs
			var bulb := MeshInstance3D.new()
			bulb.mesh = meshes[count % meshes.size()]
			bulb.position = a.lerp(b, s) - Vector3(0, sag * 4.0 * s * (1.0 - s) + 0.05, 0)
			bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(bulb)
			count += 1
		var glow := OmniLight3D.new()
		glow.light_color = STRING_LIGHT
		glow.light_energy = 0.7
		glow.omni_range = 3.2
		glow.position = a.lerp(b, 0.5) - Vector3(0, sag + 0.3, 0)
		add_child(glow)


# --- Helpers -------------------------------------------------------------------

func _mesh(mesh: Mesh, parent: Node, at_night := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = forest.night_mesh(mesh) if at_night and forest else mesh
	parent.add_child(mi)
	return mi


func _glow_material(c: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	return m


## `x` moved by whole `length`s to within half a length of 0: how far apart two
## places in a loop are, the short way round.
func _wrapped(x: float, length: float) -> float:
	return fposmod(x + length * 0.5, length) - length * 0.5


func _v3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x, y, p.y)

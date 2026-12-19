extends CharacterBody3D
## One of the people at level 1's campsite (campsite.gd): their routine, and how they
## take to the raccoon. Asked for on 23 Oct 2026: "when the raccoon comes close and is
## visible to them they should be scraed initially but then if it lingers around the camp
## the guys start to chasing it away and girl is always scared guys trying to protect
## them"; then "plan a smother working and rotuines and tasks ... puzzle like".
##   - Their routine (WORK): a loop of activities (campsite.gd gives each one theirs:
##     where, which way they face, what they do there, for how long), walking from one
##     to the next, so the raccoon can learn when someone's busy or has his back turned.
##   - Calm, each sees him in a cone in front of them (vision_cone.gd, drawn on the
##     ground) out to SIGHT metres, nearer while he sneaks, and nearer still while
##     they're dancing, lost in the music (DANCE_SIGHT).
##   - A noise (campsite.gd `noise`: a chitter, his running near, a job done with E)
##     makes them wonder (INVESTIGATE): "huh?", the men go and look where it came from,
##     everyone looks about, then back to the routine. Seeing him is a fright. His laugh,
##     his running and his landing from a jump draw them even while they're wondering or
##     confused (11 Nov 2026).
##   - Spotting him, they flinch (`scared`), and the others catch the fright.
##   - The girl is always scared: she hurries behind her protector (the low-poly man)
##     and cowers there (`cower`), runs further off if he comes near her, and only goes
##     back to her routine once he's been gone a while.
##   - The men stand guard (`guard`), facing him; the protector puts himself between the
##     raccoon and the girl. If he lingers in the camp for LINGER seconds, they chase him
##     (`run`), slower than he runs but faster than he walks. One who gets to him stamps
##     and shoos (`shoo`): he leaps away (player.gd startle); if he's carrying one of the
##     camp's things, it's snatched back (`take_away`, TAKE) and its puzzle reset (the
##     GDD). Since 8 Nov 2026 (the author: "when caught if he has anything in the mouth he
##     drops it and the humans pick it back and get it back to the camp reseting the
##     thing"), caught, he drops whatever he has; if it's theirs, the one who caught him
##     walks to it, picks it up, carries it home and puts it back, and only then does its
##     puzzle reset. Should he grab it again first, they're after him. Up a tree, they
##     shoo at the foot of it a while, then give up.
##   - When the music's plug is pulled, the low-poly man goes to find the plug and puts
##     it back (FIX). Since 30 Nov 2026 there's no plug: the speaker's been shoved off its stump
##     (camp_puzzles.gd), and he goes and sets it back up on it.
##   - In the open world, since 8 Nov 2026, the fire keeper tends the fire (TEND,
##     camp_fire.gd): when it burns low or is out he fetches a log from the woodpile and
##     puts it on, and if the bucket's been tipped over he sets it back up first.
##   - The camper, since 8 Nov 2026, pitches his tent again (PITCH, camp_tent.gd): with
##     it down, or with them having seen the raccoon at its pegs, he goes round with his
##     mallet and hammers each one back in.
##   - The camper, since 10 Nov 2026, hangs the bear bag up again (HANG,
##     camp_bear_bag.gd): with it down and them having seen the raccoon since it fell, or
##     a treat taken back, he goes to it, puts the treats lying by it back in, then ties it
##     off at the trunk and hoists it up.
##   - Once he's out of the camp or out of sight a while, they walk back (`walk`) to
##     where their routine had got to, and carry on.
##   - Since 26 Oct 2026, before they walk back they're confused (SEARCH): "??" over
##     their heads (camp_input.gd), they look about where he was last seen for
##     SEARCH_TIME. The author: "make the npc confused with the '??' around his head
##     looking around and then walk back", "afetr he has shooed him away and after the
##     raccoon has evaded the sight". Up a tree, they still just give up and go back.
##     Since 10 Nov 2026 they stand still scratching their heads, and only the head looks
##     about (the `confused` clip, tools/blender/animate_chubby.py), with "?" over it. The
##     author: "the confusion where they have lost the sight animation for the npcs should
##     be head scratching and only the head should look around with the '?' sign over the
##     head". Their eyes (the cone) go where the head looks.
##   - Since 11 Dec 2026 (CHANGE-BRIEF.md, "Who's sent: one to a cell", after a lost chase): when a chase loses him,
##     each man who was after him, once he's scratched his head, takes one look on his way back: at the occupancy
##     map's likeliest place within 4 m of him, a different one each (camp_leads.gd `after_look`), for AFTER_LOOK.
##   - Their cones (vision_cone.gd), since the same day: none, and no seeing him, until
##     the tutorial at the camp is done (campsite.gd `cones_on`). When one of them spots
##     him while watching for him, every cone shows until that one's red is over and has
##     faded (campsite.gd `spot`); then each goes, and comes back BACK_AFTER seconds after
##     its own person is calm again: when they start walking back, for the ones who took
##     fright.
##   - Since 21 Nov 2026 (CHANGE-BRIEF.md, "the balloon task is 'Let the balloons go'"), one
##     new trigger for reactions they already have: the girl, seeing the balloons float away or
##     coming back to find the chair empty (camp_balloons.gd), takes fright as she does on
##     seeing him, facing where they were, and calls the others (`call_out`). Each of them
##     who's calm or wondering comes to look (`called`): confused ("?", SEARCH), they walk to
##     a spot round where the balloons were tied and search there as after a fright, then go
##     back. She does the same once she's calmed down. How they search and what they do on
##     seeing him are unchanged. The balloons went on 27 Nov 2026 (the revision "a trip line takes the
##     balloons' place"); `call_out` and `called` stay, for whatever calls them to look somewhere.
##   - In the tutorial (camp_tutorial.gd), since 7 Nov 2026: as he dives into the bush,
##     `lose_him` leaves whoever was after him or frightened confused where they stand;
##     as he steals a roasted marshmallow, `alert` has the camper spot him, and
##     `chase_next` sends the men straight after him once their flinch is over.
## The camp (campsite.gd) keeps what they know between them: where and when he was last
## seen, the camp's bounds, when someone last took fright, and whether the music's on.

signal state_changed(state: int)

const VisionCone := preload("res://scripts/vision_cone.gd")
const Player := preload("res://scripts/player.gd")
## Since 14 Dec 2026, for the ground's height down the chase's run (chase_lane.gd `height`).
const ChaseLane := preload("res://scripts/chase_lane.gd")

## Since 23 Nov 2026 (the cake, camp_finale.gd), the camper's: CAKE (fetching it from his tent and
## putting it on its table), FALLEN (his laces tied, he's gone over backwards and lies there), RISE
## (getting up) and PURSUE (after him wherever he goes: the chase out of the camp; since 30 Nov 2026 along the
## walkways, which run down the chase's fenced lane too, chase_lane.gd: `_pursue`). Since 23 Nov 2026,
## everyone's GATHER: round the cake while the camper's at it, watching it.
## Since 27 Nov 2026 (camp_mallet.gd), LOOK: at an activity whose tool is gone, looking for it (`_look`).
## Since 29 Nov 2026 (camp_box.gd), STOW: taking the keeper's box away into a tent after it's been used to scare them
## (`stow`, `_stow`).
## Since 30 Nov 2026 (the highway's phase 1, chase_lane.gd's gate), GATE: the cake's chase over at the lane's gate,
## they go to it; the camper slams it behind him (`to_gate`, `_at_gate`), and they're angry there. Since 14 Dec 2026
## (CHANGE-BRIEF.md's revision of that day, "the cake's chase runs downhill to the road's lights") at the run's lip,
## where he's gone down the bank: no gate and no slam, and the state keeps its name.
enum State { WORK, STARTLED, GUARD, CHASE, SHOO, RETURN, FLEE, COWER, INVESTIGATE, TAKE, FIX, SEARCH, TEND, PITCH,
	HANG, CAKE, FALLEN, RISE, PURSUE, GATHER, LOOK, ANGRY, STOW, GATE }
## Since 10 Dec 2026, what they're to do about a noise they hear (`hear`), from the occupancy map's leads (camp_leads.gd
## `heard`; CHANGE-BRIEF.md, "Who's sent: one to a cell"): AS_NOW, a noise that's no lead (the music cutting out, a
## noise in the tutorial), and the men walk over to it as they always have; SENT, they're the one man sent to look at
## it; LOOK, they turn to it and look from where they stand; KEEP, they're on another lead, and keep to it.
enum Heard { AS_NOW, SENT, LOOK, KEEP }

## The camper's started to fall with the lit cake in his hands (camp_finale.gd): since 7 Dec 2026, over the rope across
## his way (`trip_over`); till then, his laces tied together.
signal fell
## Since 27 Nov 2026: their step caught on his trip line, they've started to fall (camp_trip.gd, `trip_over`).
signal tripped
## A sound effect started (their "huh?": `_say_huh`); `id` is its asset ID (SOURCES.md). Counted by the level.
signal sound_started(id: String)

## How far they see while calm (times SNEAK_SIGHT while he sneaks), while wondering
## about a noise, and once alarmed, and how wide; where their eyes are.
## Since 26 Nov 2026 the calm and the wondering sight are half what they were (7 and 9 m; the author: "the
## vision cones range too large reduce it to half to what it is currently"). Their cones are drawn as far as
## these. ALERT_SIGHT isn't drawn (an alarmed one's cone stays as long as it was), so it's as it was.
const SIGHT := 3.5
const SNEAK_SIGHT := 0.55
const CURIOUS_SIGHT := 4.5
const ALERT_SIGHT := 14.0
const SIGHT_ANGLE := 110.0
const EYES := Vector3(0, 1.55, 0.12)
## Dancing, they're lost in the music and see only this much as far.
const DANCE_SIGHT := 0.6
## Singing to the girl round the lit cake (camp_finale.gd; since 7 Dec 2026, CHANGE-BRIEF.md, "the cake waits on the
## picnic table, and his laces are tied while they sing to her", then "the rope across his way trips him with the
## cake"), their eyes on its candles, they see only this much as far, the camper carrying it to her and holding it out
## to her too. (Till then CAKE_SIGHT, 0.35, round his little table.)
const SONG_SIGHT := 0.3
## The clip they look at the cake in, gathered, unless they're given one (`gather`).
const ADMIRE := "bend"
## Standing in the lit fire's light in the open world (campsite.gd `in_firelight`), he's
## seen this much further; crouching, he isn't. The author, 8 Nov 2026: "when the fire is
## lit, the ... raccoon has to always ... crouch, or else he'll be detected more quickly
## if the fire is up and he goes in the camp or like near the camp".
const FIRELIT_SIGHT := 1.5
## Wondering about a noise: how long the "huh?" lasts, how short of where it came from
## the men stop, how long they look about there, and how far (degrees) the whole of them
## turned to each side, a figure without LOOK_ABOUT.
const HUH := 0.6
const STOP_SHORT := 1.3
const LOOK_TIME := 3.0
const LOOK_SWING := 50.0
## What they're doing when a noise sets them wondering (`hear`, `can_be_sent`).
const HEARS: Array[State] = [State.WORK, State.RETURN, State.FIX, State.TEND, State.PITCH, State.HANG, State.GATHER,
	State.LOOK]
## Since 10 Dec 2026, sent to a noise from a hiding spot (the bush, the keeper's box: camp_leads.gd `peek_at`), how
## near its middle they stop, to see into it: within the occupancy map's PEEK (as near as CHECK_NEAR, 1.25 m), with
## the 0.2 m they stop within.
const PEEK_STOP := CHECK_NEAR - 0.25
## Since 8 Dec 2026 they look about in their own clip, 3 s (LOOK_TIME) a loop (`_investigate`);
## turning to the noise while it's more than HUH_STEP (radians) round, they step round as they turn.
const LOOK_ABOUT := "look_about"
const HUH_STEP := 0.6
## Since 23 Nov 2026, a rustle in the keeper's box (`check`, camp_box.gd): how far from its middle
## they stand to look at it, how long they bend over it, and how long they may take to get there.
const CHECK_NEAR := 1.25
const CHECK_TIME := 3.5
const CHECK_WALK := 15.0
## Confused once he's got away: how long they look about before they go back, and the
## clip they do it in (it loops; 3 s, one look each way).
const SEARCH_TIME := 3.0
const CONFUSED := "confused"
## Since 11 Dec 2026 (CHANGE-BRIEF.md, "Who's sent: one to a cell", S7), after a lost chase: how long each man who was
## after him looks about at his one look (`_after_look`), and how long he may take to get there, as long as the men
## always had to walk to a noise (`_investigate`).
const AFTER_LOOK := 2.0
const AFTER_WALK := 8.0
## Since 24 Nov 2026 the "?" over their heads (camp_input.gd) comes with a "huh?" (SFX-HUH): "Huh SFX"
## by mrstokes302 (Pixabay 418238), made by tools/make_task_sounds.gd. The author: "whenever the NPCs
## are confused, human NPCs specifically ... we can use that". It plays as the "?" comes up, wondering
## (INVESTIGATE) or confused (SEARCH), not again while it stays up, nor within HUH_AGAIN of their last.
## It's heard from their head through his ear (main.gd): full within HUH_NEAR, fainter further off,
## not at all past HUH_FAR. Each says it a moment after the cause (HUH_DELAY), in a voice a little
## their own (HUH_PITCH, the girl's HUH_GIRL higher), so several at once don't land as one.
const HUH_SOUND := "res://assets/audio/sfx/camper-huh.wav"
const HUH_DB := 0.0
const HUH_NEAR := 4.0
const HUH_FAR := 22.0
const HUH_AGAIN := 4.0
## Since 24 Nov 2026: after one of them says it, nobody else does for this long (s), so several
## wondering at once make one "huh?".
const HUH_TOGETHER := 2.0
const HUH_DELAY := Vector2(0.05, 0.3)
const HUH_PITCH := Vector2(0.92, 1.04)
const HUH_GIRL := 1.12
## The states with the "?" over them (camp_input.gd).
const PUZZLED := [State.INVESTIGATE, State.SEARCH]
## Called to look somewhere (call_out): how far from it they stand to search.
const CALL_NEAR := 1.3
## How long the flinch lasts, and how long the others take to catch the fright.
const FLINCH := 1.1
const CATCH_FRIGHT := Vector2(0.25, 0.6)
## Lingering in the camp this long, in sight, sets the men chasing.
const LINGER := 4.0
## How close a chaser has to get to shoo him, and how long a shoo lasts, or the shooing
## at the foot of a tree before they give up.
const REACH := 1.0
const SHOO_TIME := 1.1
const TREED_TIME := 4.0
## Snatching something back takes as long as `take_away`.
const TAKE_TIME := 2.9
## Setting the speaker back up (since 30 Nov 2026; putting the plug back till then): bending down for it.
const FIX_BEND := 1.6
## Out of sight this long, they stop chasing. Out of sight this long, or out of the camp
## for AWAY, they calm down and go back; the girl takes longer.
const LOSE := 2.5
const CALM := 4.0
const GIRL_CALM := 6.0
const AWAY := 1.5
## Since 29 Nov 2026 (the author: "when caught and chasing if not out of sight the shoing shoulnt stop ... if shoed out
## a range from the camp it should be anger rather than huh"): the men chase him as far as CHASE_OUT past the camp's
## edge (campsite.gd CAMP_ZONE), as before, and keep at it while they've seen him within LOSE, a shoo too. Got away
## past that while they can still see him, they're angry (ANGRY): stamping and shooing after him where they stopped,
## a red anger mark over them (camp_input.gd), no "?" or "huh?", for ANGRY_TIME; then back to their routines. Lost
## from sight in the camp, they're confused as before (SEARCH).
const CHASE_OUT := 3.0
const ANGRY_TIME := 2.4
## At the chase's end (GATE: since 30 Nov 2026 the lane's gate, since 14 Dec 2026 the run's lip): how long they may
## take to get to their place there before they stop where they are (a net), and how near it they count as there (m).
## The camper's slam (GATE_SLAM_AT 0.35 s into his shoo, GATE_SLAM_TIME 0.9 s) went with the gate.
const GATE_STUCK := 60.0
const GATE_THERE := 0.3
## Since 14 Dec 2026: how far over the ground they move where it falls (chase_lane.gd `height`), more than it rises in a
## tick at their fastest, so it's never a wall to them (m).
const SLOPE_LIFT := 0.06
## Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone, and he rolls down to the road"): at the chase's run's
## stone, how long they're stuck at it, stamping (s), how long their scramble over it takes (s), and how high over the
## gully's floor their feet go at its top (m) (`_stone_tick`). CLIMB since 16 Dec 2026 (the author, of the climb: "Slower
## over"); 0.9 s, the revision's, till then.
const STUCK := 1.5
const CLIMB := 1.5
const CLIMB_UP := 1.0
## Since 16 Dec 2026 ("Slower over"): the share of the climb they spend heaving up onto the stone, and dropping down
## off it at its end; in between their feet stay CLIMB_UP over the floor, clear of the slab's top. Their way across
## starts halfway through the heave and ends halfway through the drop, so they're up before they're over it.
const CLIMB_RISE := 0.2
## How near he may come to the girl while she cowers before she runs off again, how far
## behind her protector she hides, and how far from her toward him the protector stands.
const TOO_NEAR := 2.5
const HIDE_BEHIND := 1.1
const SHIELD := 1.2
## Chasing, each man heads this far to one side of him until he's near, so the two
## come at him from either side rather than in a line.
const FLANK := 0.8
## Turning (rad/s), walking and fleeing (m/s).
const TURN := 6.0
const WALK := 1.1
const FLEE_SPEED := 2.4
## Walking to a place, this near is there (m): near enough not to be seen settling in.
const ARRIVE := 0.08
## How they get going, stop and turn as they go (`_go`; 8 Dec 2026, the author: "Smooth how they start, stop and
## turn too? - Yes, smooth them"). Till then they went at full speed from their first step and stopped dead, and
## turned at TURN while already going the new way, so at a corner of their way they slid sideways, or backwards, for
## a moment. Now they speed up from standing over GO_UP (s) and slow over GO_DOWN, coming into where they're going
## at GO_SETTLE of their speed; they turn as they go at GO_TURN (rad/s), stepping no more than GO_CRAB (rad) off the
## way they face, slower the further round they have to turn, and from GO_PIVOT round they turn where they stand
## first. Their clip slows with them, to GO_CLIP of its rate turning where they stand. TURN still turns them where
## they stand at a job.
const GO_UP := 0.15
const GO_DOWN := 0.2
const GO_SETTLE := 0.4
const GO_TURN := 10.0
const GO_CRAB := 0.35
const GO_PIVOT := 1.75
const GO_CLIP := 0.45
## The fire keeper turns for his next trip this long before the end of each job at the fire (`_tend_next`).
const TEND_TURN := 0.4
## The cake (camp_finale.gd, 23 Nov 2026): how long he's bent in at his tent's door fetching it, and
## bent over its table setting it down; the clips he carries it in, falls in and gets up in
## (tools/blender/animate_chubby.py).
const CAKE_FETCH := 1.8
const CAKE_SET := 1.2
const CARRY := "carry"
## Since 7 Dec 2026, the song (camp_finale.gd): how long he's bent over the cake on the picnic table lighting its
## candles, and the clip he holds it out to her in (animate_chubby.py `present`).
const CAKE_LIGHT := 2.5
const PRESENT := "present"
## Since 7 Dec 2026 (the rope across his way): the cake set down, he walks over to her chair and looks it over this long
## (s, `bend`), pacing out his surprise, and goes back to his routine from there.
const PACE_LOOK := 1.5
const TRIP := "trip"
const GET_UP := "get_up"
## Since 27 Nov 2026, his trip line (camp_trip.gd; the author, "Anyone who walks into it"): the clips anyone falls
## forward over it in and gets up from (each figure's own, tools/blender/animate_chubby.py `stumble_clip` and
## `stumble_up_clip`), and how long they lie there between (s). One who hasn't the clips falls in the camper's
## `trip` and `get_up` if they have those.
const STUMBLE := "stumble"
const STUMBLE_UP := "stumble_up"
const STUMBLE_LIE := 1.0
## Since 29 Nov 2026, the keeper's box (camp_box.gd; the author: "when the scare happens tht one person who is scared
## needs to fall and then he should pick the box up and get it away somewhere else out of access"): the one he bursts
## out at falls (`fall_from_fright`). The camper goes over backwards in his `trip`; the others, who have no fall
## backwards, whirl round to run (SCARE_WHIRL, in their `scared` flinch) and go flat on their faces (`stumble`). They
## lie there STUMBLE_LIE and get up (`get_up`, `stumble_up`). Then a man takes the box away (STOW): to it; lifts it (the
## low-poly man's `lift`, in his hands from LIFT_GRIP and up in them by LIFT_STAND; the others bend for it, FIX_BEND);
## carries it in both hands (CARRY) to the nearest standing tent's door; bends in there (CAKE_FETCH), and it's put away
## in the tent STOW_IN into that. He minds nothing else meanwhile: his eyes are on the box (blind, as on the ground).
## The girl, fallen, gets up and flees as she does; the box waits for a man.
const SCARE_WHIRL := 0.3
const LIFT_STAND := 42.0 / 25.0
const STOW_IN := 0.6
## Since 27 Nov 2026, the camper's mallet (camp_mallet.gd; the author: "he starts looking for the hammer around and
## then gives up and then goes to eat pizza", with a thought of the hammer over his head as he scratches it, from a
## picture they shared). An activity in a routine may have, besides its place and clip:
##   needs    a Callable: false if what it's done with is gone (the mallet, for his pegging). Getting there and
##            finding it so, they look for it (LOOK): scratching their head over it (CONFUSED) LOOK_SCRATCH, with a
##            thought of it over them (camp_input.gd, its icon `missing`) and a "huh?"; then to LOOK_SPOTS places round
##            `look_at` (LOOK_FAR out), bent over each LOOK_BEND, looking at the ground; then scratching their head
##            again LOOK_GIVE_UP, and they give up (`give_up`, a Callable) and go on to the activity called `then` (his
##            pizza). Seeing him meanwhile is a fright, as at their routine.
##   found    a Callable: where it lies, if it's lying loose within LOOK_FIND of `look_at` (Vector3.INF if not). Then
##            they go to it, bend for it (FIX_BEND) and `put_back` (a Callable) puts it back; and they're at it again.
##   skip     a Callable: true while the activity is left out of their routine (his pegging, once he's given up on a
##            mallet that's gone for good).
## Since 28 Nov 2026 (the author: "the animation for logs is a little bad. Can you update that to getting and fetching
## the logs and how he's carrying it? It feels completely off"; till then he bent with his hands on his knees and walked
## off with a shrunk copy of the whole woodpile in one hand): the fire keeper's log (camp_fire.gd `log_mesh`). At the
## woodpile it lies on top (`log_on_pile`); he lifts it (LIFT), in both hands from LIFT_GRIP s in; carries it across his
## belly (CARRY); and at the fire lobs it on (TOSS), letting go TOSS_LET_GO s in. It flies LOG_FLY s onto the burning
## logs and goes on the fire as it lands (`add_log`, game code, on the physics tick); then it burns down into it over
## LOG_BURN s. Held, it sits on his palms: where each palm's middle is in its hand bone and which way it faces
## (LOG_PALMS: mano_L is his right hand, mano_R his left; animate_lowpoly_man.py `log_points` prints them). His three
## clips are tools/blender/animate_lowpoly_man.py's; the fire keeper is a copy of the low-poly man.
const LIFT := "lift"
const TOSS := "toss"
const LIFT_GRIP := 17.0 / 25.0
const TOSS_LET_GO := 17.0 / 25.0
const LOG_FLY := 0.45
const LOG_BURN := 1.2
const LOG_PALMS := {"mano_L": [Vector3(0.0174, 0.0869, 0.021), Vector3(-1, 0, 0)],
	"mano_R": [Vector3(-0.0185, 0.086, 0.0213), Vector3(1, 0, 0)]}
## Since 28 Nov 2026 a thought of what they're going for, over them as they go (camp_input.gd, as the mallet's while he
## looks for it): the keeper's log as he heads for the woodpile, and an activity's `thought` while they walk to it (the
## camper's pizza: the author, "You can add the pizza one to the fat guy as well ... when he walks to the pizza").
const LOOK_SCRATCH := 2.2
const LOOK_SPOTS := 3
const LOOK_FAR := [1.3, 1.8, 1.0]
const LOOK_BEND := 1.4
const LOOK_GIVE_UP := 1.6
const LOOK_FIND := 2.5

## Set before it's added (campsite.gd).
var role := "guy"
## Their routine: activities, each {name, at (where), yaw (which way they face),
## clip, speed (the clip's), time (Vector2: how long, from, to)}, done in turn, looping.
var routine: Array[Dictionary] = []
## Their walk's and run's own speeds at 1x (m/s), and how fast they chase.
var walk_natural := 1.0
var run_natural := 3.3
var chase_speed := 3.0
## Which side of him they come at him from while chasing (+1 or -1).
var flank_side := 1.0
## Where something they hold sits in their right hand (mano_L's space).
var hand_grip := Vector3.ZERO
var camp
var model: Node3D
## The girl's protector, and whom a protector protects.
var protector
var protects

var state := State.WORK
## The next fright sends a man straight to chasing him after the flinch, instead of
## standing guard (the tutorial sets it as he steals a roasted marshmallow:
## camp_tutorial.gd). Used up by that flinch.
var chase_next := false
## Down over his trip line (`trip_over`): they get up by themselves, and then they're after him again if they were
## (`_rope_chasing`), or confused where they fell. (Till 7 Dec 2026 the camper's laces could be tied too.)
var _rope_fall := false
var _rope_chasing := false
## Since 7 Dec 2026: the camper, down over the rope with the lit cake (camp_finale.gd): he stays down till he's told to
## get up (`get_up`), the cake his face's, and gets up on guard.
var _cake_fall := false
## Down from a fright at the keeper's box (`fall_from_fright`, since 29 Nov 2026): where the box was, and whether
## they've whirled round to run yet (stumbling, not the camper's trip). Taking the box away (STOW): the box's task
## (camp_box.gd), and how far they've got (0 to it, 1 lifting it, 2 carrying it to the tent, 3 putting it in there).
var _scare_fall := false
var _scare_from := Vector3.ZERO
var _whirled := false
var _stow_box
var _stow_stage := 0
## Setting the music's speaker back up (FIX, since 30 Nov 2026): the music task (camp_puzzles.gd).
var _music_task
## Since 27 Nov 2026 (camp_mallet.gd): a Callable, true while the camper has his mallet to hammer with (it's in his
## hand or where he left it); while it's false he doesn't go to pitch his tent again (`pitch`). And while they look
## for something (LOOK), its icon (camp_input.gd draws the thought of it): "" otherwise.
var can_hammer := Callable()
var missing := ""
var _look_for := {}
var _look_stage := 0
var _look_spots: Array[Vector3] = []
var _look_found := Vector3.INF
var player: Player
var anim: AnimationPlayer
var eyes: VisionCone
## Set with their eyes' reach each tick (`_physics_process`): how far they'd see him standing up, not sneaking, out of
## the firelight; and whether the firelight would make it further (it does only at their calm). Since 10 Dec 2026, for
## the occupancy map (`standing_sight`).
var _standing_sight := SIGHT
var _firelit_sight := true
## What they have in their hand (something snatched back, or the plug), or null.
var carrying: Node3D
## The way to where they're going, round things (campsite.gd bakes where they can
## walk): its points, the next one, where it goes, and how old it is.
var _path := PackedVector3Array()
var _path_i := 0
var _path_to := Vector3.INF
var _path_age := 0.0

var _t := 0.0
var _step := 0
var _step_left := 0.0
var _arrived := false
var _linger := 0.0
var _away := 0.0
## When their cone may show again (campsite.gd clock): INF from the moment someone spots
## him until they're calm again.
var _cone_back_at := -INF
## How far they saw while last watching for him: their cone stays that long while it
## shows after they've taken fright, rather than as far as they see then (ALERT_SIGHT).
var _watch_length := SIGHT
var _alarmed_at := -INF
var _fright_seen := -INF
var _fright_at := INF
var _goal := Vector3.ZERO
var _noise_at := Vector3.ZERO
## Going to look at the keeper's box close up (`check`), not just wondering about a noise.
var _checking := false
## Since 10 Dec 2026, wondering about a noise (`hear`): whether they walk to it; whether they're the man on its lead
## (sent, or come to the keeper's box: camp_leads.gd); the middle of the hiding spot it came from, if they're sent into
## one, or INF; and where they face as they look about there, once they've got there, or INF for the noise itself.
var _walks := true
var _sent := false
var _peek := Vector3.INF
var _look_at := Vector3.INF
var _look_t := -1.0
## Since 11 Dec 2026, after a lost chase: whether they were after him when it lost him (camp_leads.gd `lost`), and so
## take one look once they've scratched their heads; where it is, on their way back, or INF; and how long they've
## looked about there, or -1 while they're on their way.
var _lost_chase := false
var _after_at := Vector3.INF
var _after_t := -1.0
var _huh := HUH
var _frozen := false
var _treed := false
var _fix_stage := 0
var _fix_t := 0.0
## Tending the fire: the fire (camp_fire.gd), where he's got to, and the log in his hand.
var _fire
var _tend_stage := 0
## The keeper's log (since 28 Nov 2026): where it is (LOG_*), how long since that began, where it flew from and lands,
## its flight as drawn (on the process tick), and how many he's put on (which way each lands).
enum Log { NONE, PILE, HELD, FLYING, BURNING }
var log_at := Log.NONE
var _log_t := 0.0
var _log_from := Transform3D()
var _log_to := Transform3D()
var _log_drawn := 0.0
var _logs_on := 0
var _palms := {}
## Taking something of theirs home: the thing, and where they've got to.
var _take_item: Node3D
var _take_stage := 0
var _log: Node3D
## Pitching his tent again: the tent (camp_tent.gd), and the peg he's going to.
var _tent
var _peg := -1
## Hanging the bear bag up again: the bag (camp_bear_bag.gd), and where he's got to.
var _bear_bag
var _hang_stage := 0
## The cake (camp_finale.gd): who has it, how far he's got fetching it, and in the chase, how long
## he stamps before he runs (on catching him, too).
var _finale
var _cake_stage := 0
var _pursue_pause := 0.0
## Since 14 Dec 2026: on his way back to his routine from the cake (from pacing out his way, or from taking it back),
## so the party can call him straight on to light it (`bring_cake`). Any other change of state ends it.
var _from_cake := false
## At the chase's end (GATE): their place there, a point out past it, and whether they're there yet; and, angry, what
## they face (INF: where he was last seen).
var _gate_at := Vector3.INF
var _gate_out := Vector3.INF
var _gate_there := false
var _angry_face := Vector3.INF
## Round the cake (GATHER): where they stand, what they face, and whether they're there yet.
var _gather_at := Vector3.ZERO
var _gather_face := Vector3.ZERO
var _gathered := false
## And, since 7 Dec 2026, the clip they play there and its rate: the girl sits in her chair, the men sway.
var _gather_clip := ADMIRE
var _gather_rate := 1.0
## How long they've been held up short of their place (`_gather`), and how near counts then (m), after how long (s).
var _gather_stuck := 0.0
const GATHER_NEAR := 0.45
const GATHER_STUCK := 0.5
var _hand: BoneAttachment3D
## Their skeleton and its head bone, for where the head looks while confused.
var _skeleton: Skeleton3D
var _head := -1
## Since 12 Dec 2026, for their eyes while the occupancy map's awake (`_head_turn`; CHANGE-BRIEF.md, "How it's built"):
## the clip `_play` last started, and how far into it they are as of this physics tick: from where the player started
## it, on at its speed_scale a tick. Their AnimationPlayer poses the skeleton on the process tick, so what's drawn hangs
## on the frame rate; this doesn't.
var _clip := ""
var _clip_t := 0.0
## The head's bones, the head first and the skeleton's root last; and by clip, each one's rotation and scale track in
## it, two to a bone, -1 for none (`_clip_head`).
var _head_chain := PackedInt32Array()
var _head_tracks := {}
## Called to look somewhere (`call_out`, `called`): where (INF when not), the spot round it
## they search from (INF until worked out), and whether they've got there.
var _called_to := Vector3.INF
var _call_spot := Vector3.INF
var _at_call := false
var _stuck := 0.0
var _side := 0.0
var _side_left := 0.0
## How fast they're going along their way (m/s, `_go`), and whether they went this tick: a tick they don't, they've
## stopped, and set off again from standing.
var _speed_now := 0.0
var _went := false
var _floor_y := 0.0
## Since 16 Dec 2026 at the chase's run's stone (`_stone_tick`): how long they've been stuck at it (s, -1 when they
## aren't), how far into their climb over it (s, -1 till it starts), from where to where (x, z), their collision mask
## as it was before the climb, and how high over the ground the climb has them this tick (m).
var _stone_t := -1.0
var _climb_t := -1.0
var _climb_from := Vector2.ZERO
var _climb_to := Vector2.ZERO
var _climb_mask := 0
var _climb_lift := 0.0
var _rng := RandomNumberGenerator.new()
## Their "huh?" (HUH_SOUND): its player, when they last said it (camp.clock), and its own random
## numbers, so saying it never moves on `_rng`, which times their routine.
var _huh_sfx: AudioStreamPlayer3D
var _huh_at := -INF
var _huh_rng := RandomNumberGenerator.new()


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	# Since 27 Nov 2026 the stream's water is solid to them too (forest.gd WATER_LAYER): chasing him, they can't wade it.
	collision_mask |= Player.WATER_LAYER
	# Since 30 Nov 2026 the broken board in the chase's lane too (chase_lane.gd GAP_LAYER): he squeezes under it, they
	# go round. (Its fences are on the water's layer.) Since 14 Dec 2026 the fallen trunk in the chase's run instead.
	collision_mask |= Player.GAP_LAYER
	# Since 14 Dec 2026 the lip's edge at the run's end (chase_lane.gd EDGE_LAYER): they never go down the bank.
	collision_mask |= Player.EDGE_LAYER
	_floor_y = global_position.y
	_rng.seed = hash(name)
	var players := find_children("*", "AnimationPlayer", true, false)
	anim = null if players.is_empty() else players[0]
	# Every loop is set to loop in its .glb's import settings: confused too since 8 Dec 2026 (till then this set it
	# here, which CLAUDE.md's ownership rule doesn't allow), and look_about.
	eyes = VisionCone.new()
	eyes.reach = SIGHT
	eyes.angle = SIGHT_ANGLE
	eyes.position = EYES
	# The cone looks along its -Z; they face +Z.
	eyes.rotation.y = PI
	eyes.ignore.append(get_rid())
	add_child(eyes)
	_huh_rng.seed = hash(name + "huh")
	if ResourceLoader.exists(HUH_SOUND):
		_huh_sfx = AudioStreamPlayer3D.new()
		_huh_sfx.stream = load(HUH_SOUND)
		_huh_sfx.bus = "SFX"
		_huh_sfx.volume_db = HUH_DB
		_huh_sfx.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		_huh_sfx.unit_size = HUH_NEAR
		_huh_sfx.max_distance = HUH_FAR
		_huh_sfx.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		_huh_sfx.pitch_scale = _huh_rng.randf_range(HUH_PITCH.x, HUH_PITCH.y) * (HUH_GIRL if role == "girl" else 1.0)
		_huh_sfx.position = Vector3(0, EYES.y, 0)
		add_child(_huh_sfx)
	if not routine.is_empty():
		_step_left = _rng.randf_range(routine[0].time.x, routine[0].time.y)
		_arrived = true
		_play(routine[0].clip, routine[0].speed, 0.0)


## What they're doing in their routine, and whether they're at it (not walking there).
func activity() -> String:
	return "" if routine.is_empty() else routine[_step].name


func at_activity() -> bool:
	return state == State.WORK and _arrived


## Where the activity they're on is done, and which way they face there.
func activity_spot() -> Vector3:
	return global_position if routine.is_empty() else routine[_step].at


func activity_facing() -> float:
	return rotation.y if routine.is_empty() else routine[_step].yaw


## Seconds since they last took fright.
func alarmed_for() -> float:
	return camp.clock - _alarmed_at


## Someone's spotted him (campsite.gd `spot`): their cone goes once the red's over, until
## they're calm again.
func hide_cone() -> void:
	_cone_back_at = INF


## How far their eyes, as they are this tick, would see him standing at `at`: their reach as `_physics_process` sets it,
## but for him there and not sneaking. The occupancy map asks it of a cell's middle (camp_leads.gd), so a sneaking
## raccoon fools it as he fools them. Since 10 Dec 2026 (CHANGE-BRIEF.md, "How the map works").
func standing_sight(at: Vector3) -> float:
	return _standing_sight * (FIRELIT_SIGHT if _firelit_sight and camp.in_firelight(at) else 1.0)


## The furthest standing_sight() gives this tick, anywhere.
func most_sight() -> float:
	return _standing_sight * (FIRELIT_SIGHT if _firelit_sight else 1.0)


func _physics_process(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Player
		if player == null:
			return
	_t += delta
	if anim:
		_clip_t += delta * anim.speed_scale
	_log_tick(delta)
	# Flat on his back, or getting up, he sees nothing (the cake, 23 Nov 2026).
	# Since 29 Nov 2026 taking the keeper's box away too: his eyes on it (STOW).
	eyes.blind = not camp.cones_on or state in [State.FALLEN, State.RISE, State.STOW]
	var calm := state in [State.WORK, State.RETURN, State.FIX, State.TEND, State.PITCH, State.HANG, State.CAKE,
		State.GATHER, State.LOOK]
	# What they'd see him at standing, kept beside it for the occupancy map (`standing_sight`).
	if calm:
		eyes.reach = SIGHT * (SNEAK_SIGHT if player.sneaking else 1.0)
		_standing_sight = SIGHT
		if state == State.GATHER and _gathered or state == State.CAKE and _cake_stage in [14, 15]:
			eyes.reach *= SONG_SIGHT
			_standing_sight *= SONG_SIGHT
		elif anim and anim.current_animation == "dance":
			eyes.reach *= DANCE_SIGHT
			_standing_sight *= DANCE_SIGHT
		if not player.sneaking and camp.in_firelight(player.global_position):
			eyes.reach *= FIRELIT_SIGHT
	elif state in [State.INVESTIGATE, State.SEARCH]:
		eyes.reach = CURIOUS_SIGHT * (SNEAK_SIGHT if player.sneaking else 1.0)
		_standing_sight = CURIOUS_SIGHT
	else:
		eyes.reach = ALERT_SIGHT
		_standing_sight = ALERT_SIGHT
	_firelit_sight = calm
	var watching := calm or state == State.INVESTIGATE
	if watching:
		_watch_length = eyes.reach
	eyes.held_length = -1.0 if watching else _watch_length
	if _cone_back_at == INF and watching and camp.clock >= camp.cones_shown_until():
		_cone_back_at = camp.clock + VisionCone.BACK_AFTER
	eyes.show_on_ground(camp.cones_on and (camp.clock < camp.cones_shown_until()
		or watching and camp.clock >= _cone_back_at))
	if eyes.seeing:
		# Where their eyes saw him (vision_cone.gd `seen_at`, since 29 Nov 2026), not where he is by now.
		camp.saw(eyes.seen_at)
	_away = _away + delta if not camp.in_camp(camp.last_seen_at, 3.0) else 0.0
	velocity = Vector3.ZERO
	_went = false
	# Since 16 Dec 2026, stuck at the chase's run's stone, or climbing over it: whatever they're doing waits.
	var at_stone := _stone_tick(delta)
	match -1 if at_stone else state:
		State.WORK:
			_work(delta)
		State.STARTLED:
			_play("scared", 1.0, 0.15)
			_face(_threat(), delta)
			if _t >= FLINCH:
				var chase := chase_next and role != "girl"
				chase_next = false
				_to_state(State.FLEE if role == "girl" else (State.CHASE if chase else State.GUARD))
		State.GUARD:
			_guard(delta)
		State.CHASE:
			_chase(delta)
		State.SHOO:
			_play("shoo")
			_face(player.global_position, delta)
			if _t >= (TREED_TIME if _treed else SHOO_TIME):
				if _treed:
					# They give up on him up there, and let him be while he stays.
					camp.gave_up_on_tree = true
					_to_state(State.RETURN)
				else:
					# Since 29 Nov 2026: still in sight, after him again while he's within the chase's range; seen
					# past it, angry; out of sight, confused (till then: after him only if seen within 0.5 s and
					# inside the camp itself, and confused otherwise).
					_after_him()
		State.ANGRY:
			_angry(delta)
		State.TAKE:
			_take(delta)
		State.RETURN:
			_return(delta)
		State.FLEE:
			_go(_goal, FLEE_SPEED, delta, "run", FLEE_SPEED / run_natural, 0.3)
			if _flat(_goal - global_position).length() < 0.3 or _t > 4.0:
				_to_state(State.COWER)
		State.COWER:
			_play("cower")
			_face(_threat(), delta)
			if camp.seen_within(0.5) and _flat(player.global_position - global_position).length() < TOO_NEAR \
					and _flat(_hiding_place() - global_position).length() > 0.3:
				# Somewhere further off to go: she runs (cornered, she stays cowering).
				_to_state(State.FLEE)
			elif _gone(GIRL_CALM):
				_to_state(State.SEARCH)
		State.INVESTIGATE:
			_investigate(delta)
		State.FIX:
			_fix(delta)
		State.TEND:
			_tend(delta)
		State.PITCH:
			_pitch(delta)
		State.HANG:
			_hang(delta)
		State.SEARCH:
			_search(delta)
		State.CAKE:
			_cake(delta)
		State.FALLEN:
			# Down, as trip ends (a one-shot, held at its last frame), till he's told to get up; over the trip line,
			# they get up by themselves once they've lain there a moment.
			velocity = Vector3.ZERO
			if _scare_fall:
				_scared_down(delta)
			elif _rope_fall and not _cake_fall and _t >= anim_length(_fall_clip()) + STUMBLE_LIE:
				get_up()
		State.RISE:
			velocity = Vector3.ZERO
			if _t >= anim_length(_rise_clip()):
				if _cake_fall:
					# Up from his fall with the cake (since 7 Dec 2026): on guard, for the chase (camp_finale.gd).
					_cake_fall = false
					_rope_fall = false
					_to_state(State.GUARD)
				elif _scare_fall:
					# Up from the box's fright (since 29 Nov 2026): a man takes it away; the girl flees, as she does.
					if role != "girl" and _stow_box and _stow_box.carrier == self and not _stow_box.stowed:
						_stow_stage = 0
						_fix_t = 0.0
						_to_state(State.STOW)
					else:
						_to_state(State.FLEE if role == "girl" else State.GUARD)
					_scare_fall = false
				elif not _rope_fall:
					_to_state(State.GUARD)
				elif _rope_chasing:
					_rope_fall = false
					pursue()
				else:
					_to_state(State.SEARCH)
					_rope_fall = false
		State.PURSUE:
			_pursue(delta)
		State.GATE:
			_at_gate(delta)
		State.GATHER:
			_gather(delta)
		State.LOOK:
			_look(delta)
		State.STOW:
			_stow(delta)
	if not _went:
		_speed_now = 0.0
	var meant := velocity.length()
	# Since 14 Dec 2026 the ground falls east of the camp, down the chase's run (chase_lane.gd `height`): there they
	# move a little over it, so its rise ahead isn't a wall to them, and stand on it. In the camp, as before.
	var sloped := global_position.x > ChaseLane.FALL_FROM - 1.0
	if sloped:
		global_position.y = _floor_y + ChaseLane.height(Vector2(global_position.x, global_position.z)) + SLOPE_LIFT
	move_and_slide()
	# Sliding along something's slanted side shouldn't lift them off the ground.
	global_position.y = _floor_y
	if sloped or global_position.x > ChaseLane.FALL_FROM - 1.0:
		global_position.y += ChaseLane.height(Vector2(global_position.x, global_position.z))
	# Climbing over the run's stone (since 16 Dec 2026): up over it along the climb's arc.
	global_position.y += _climb_lift
	# Walking into something, step round it for a moment.
	_side_left -= delta
	if _side_left <= 0.0:
		_side = 0.0
	if meant > 0.3 and get_real_velocity().length() < meant * 0.3:
		_stuck += delta
		if _stuck > 0.4:
			_side = 1.0 if _rng.randf() < 0.5 else -1.0
			_side_left = 0.8
			_stuck = 0.0
	else:
		_stuck = maxf(_stuck - delta, 0.0)


## Hears a noise at `at` (campsite.gd): going about their routine, they wonder about it.
## Dancing, a `freeze` (the music cutting out) catches them mid-move that many seconds
## before they turn to look. Since 11 Nov 2026 a `sharp` one (his laugh, his running, his
## landing from a jump: campsite.gd) also draws those confused after losing him, and turns
## those already wondering to where it came from: past their "huh?", they go on toward
## the new place with no second one, so his footfalls lead them on rather than stopping
## them (the author: "that should draw their attendtion to the location of the laugh").
## Other noises don't: some come again and again (a job held with E, the bag crinkling as
## he runs), and would keep pulling the one going to look back to the same place.
## Since 10 Dec 2026 the occupancy map says who walks (`order`, camp_leads.gd `heard`): the one man sent, to the noise
## or, from a hiding spot, right up to it (PEEK_STOP); everyone else who hears it looks from where they stand, and a man
## on another lead keeps to his. A noise that's no lead (AS_NOW) is as before: the men walk over to it.
func hear(at: Vector3, freeze := 0.0, sharp := false, order := Heard.AS_NOW) -> void:
	if camp.let_be() or order == Heard.KEEP:
		return
	if sharp and state == State.INVESTIGATE:
		_noise_at = at
		_heard_as(order)
		if _t > _huh:
			# Looking again from now: the men set off toward it, for a fresh while.
			_t = _huh
			_look_t = -1.0
		return
	if state in HEARS or sharp and state == State.SEARCH:
		_frozen = freeze > 0.0 and anim != null and anim.current_animation == "dance"
		_huh = freeze if _frozen else HUH
		_noise_at = at
		_to_state(State.INVESTIGATE)
		_heard_as(order)


## Who walks to the noise they've just heard at _noise_at, and how near, by the map's `order` (`hear`).
func _heard_as(order: Heard) -> void:
	_sent = order == Heard.SENT
	_walks = _sent or order == Heard.AS_NOW and role == "guy"
	_peek = camp.leads.peek_at(_noise_at) if _sent else Vector3.INF
	_look_at = Vector3.INF


## Since 10 Dec 2026: true if a noise now would set them wondering (`hear`; turn them to it, if it's `sharp`), and they
## could be sent to look at it (camp_leads.gd `free_for`): not carrying a log or the speaker, and not round the cake.
## Carrying anything else, they don't hear.
func can_be_sent(sharp: bool) -> bool:
	if camp.let_be() or state == State.GATHER:
		return false
	if state == State.TEND and log_at == Log.HELD or state == State.FIX and _music_task and _music_task.held_by(self):
		return false
	return state in HEARS or sharp and state in [State.INVESTIGATE, State.SEARCH]


## Since 10 Dec 2026: true while they're the man on one of the occupancy map's leads (camp_leads.gd), on their way to it
## or looking about there.
func on_lead() -> bool:
	return state == State.INVESTIGATE and _sent


## Since 11 Dec 2026: true while they're one of the men a chase lost him from who's still to take his one look, or is
## taking it (camp_leads.gd `lost`, `after_look`): scratching their heads, then on their way to it or looking about.
func after_chase() -> bool:
	return state == State.SEARCH and _lost_chase or state == State.RETURN and _after_at != Vector3.INF


## Since 23 Nov 2026: a rustle in the keeper's box at `at` (camp_box.gd; the author: "If anybody
## whoever is around that box ... when they come to check the box, we can jump out to scare them").
## Going about their routine or wondering, whoever they are, they come right up to it (CHECK_NEAR)
## and bend over it a while (CHECK_TIME), then go back. True if they're coming.
func check(at: Vector3) -> bool:
	if camp.let_be():
		return false
	if state not in [State.WORK, State.RETURN, State.FIX, State.TEND, State.PITCH, State.HANG,
			State.INVESTIGATE, State.SEARCH, State.LOOK]:
		return false
	_frozen = false
	_huh = HUH
	_noise_at = at
	_to_state(State.INVESTIGATE)
	_checking = true
	# Since 10 Dec 2026 the one who comes is the man on the occupancy map's lead there (camp_leads.gd `claim`).
	var map_leads = camp.get("leads")
	_sent = map_leads != null and map_leads.claim(self, at)
	return true


## Since 23 Nov 2026: he bursts out of the keeper's box right by them (camp_box.gd). Unless they're
## alarmed already, it's a fright, as on seeing him (`alert`). True if it frightened them.
func scare() -> bool:
	if not scareable():
		return false
	alert()
	return true


## True if bursting out at them now would frighten them (`scare`): they aren't alarmed already.
func scareable() -> bool:
	if player == null or camp.let_be():
		return false
	return state not in [State.STARTLED, State.GUARD, State.CHASE, State.SHOO, State.FLEE, State.COWER, State.TAKE,
		State.CAKE, State.FALLEN, State.RISE, State.PURSUE, State.STOW]


## True while they've come up to the keeper's box to look at it (`check`), and are on their way or bent over it.
func checking() -> bool:
	return state == State.INVESTIGATE and _checking


## Since 29 Nov 2026: he bursts out of the keeper's box at them (camp_box.gd), and they're the one it gets: a fright,
## as `scare`, and over they go (SCARE_WHIRL, the camper's `trip` or their `stumble`), away from the box at `from`. A
## man then takes it away once he's up (`_stow_box`, if `box_task` keeps it for him: camp_box.gd `carrier`). True if
## they fell.
func fall_from_fright(from: Vector3, box_task) -> bool:
	if not scareable():
		return false
	camp.saw(player.global_position)
	_fright_at = INF
	_fright_seen = camp.clock
	_alarmed_at = camp.clock
	camp.frighten()
	camp.spot(self)
	_to_state(State.FALLEN)
	if state != State.FALLEN:
		return false
	_scare_fall = true
	_scare_from = from
	_whirled = false
	_stow_box = box_task
	velocity = Vector3.ZERO
	var clip := _fall_clip()
	if anim and anim.has_animation(clip):
		# Over backwards at once (his trip), or the flinch as they whirl round to run (`_scared_down`).
		anim.play(clip if clip == TRIP else "scared", 0.08)
		anim.speed_scale = 1.0
	return true


## Down from the box's fright: the camper, facing it, goes over backwards (`trip`); the others whirl round, away from
## it, then go flat on their faces (`stumble`). They lie there STUMBLE_LIE, then get up.
func _scared_down(delta: float) -> void:
	var clip := _fall_clip()
	var from := 0.0
	if clip == TRIP:
		if _t < 0.2:
			_face(_scare_from, delta)
	else:
		from = SCARE_WHIRL
		var away := _flat(global_position - _scare_from)
		if away.length() > 0.05:
			rotation.y = rotate_toward(rotation.y, atan2(away.x, away.z), PI / SCARE_WHIRL * 1.15 * delta)
		if _t >= SCARE_WHIRL and not _whirled:
			_whirled = true
			if anim and anim.has_animation(clip):
				anim.play(clip, 0.08)
				anim.speed_scale = 1.0
	if _t >= from + anim_length(clip) + STUMBLE_LIE:
		get_up()


## The tutorial (camp_tutorial.gd): they see him take a roasted marshmallow off the
## plate. A flinch, as on spotting him, which the others catch; with `chase_next` set,
## the men then go straight for him (the author's pick on 7 Nov 2026, "Alert and chase").
func alert() -> void:
	if player == null:
		return
	camp.saw(player.global_position)
	_startle(true)


## The tutorial (camp_tutorial.gd), as he's caught stealing the roasted marshmallow: the
## chase is forced. A man goes straight after him, with no flinch first, having spotted him;
## the girl takes fright as she does on spotting him.
func chase_now() -> void:
	if player == null:
		return
	camp.saw(player.global_position)
	if role == "girl":
		_startle(true)
		return
	chase_next = false
	_fright_at = INF
	_fright_seen = camp.clock
	_alarmed_at = camp.clock
	camp.frighten()
	camp.spot(self)
	_to_state(State.CHASE)


## The tutorial (camp_tutorial.gd), as he dives into the bush: whoever's after him or
## frightened is confused where they stand ("?", SEARCH), looks about, and goes back to
## work, without coming to look. The author, 7 Nov 2026: "when the player jumps in the
## tutorial dont let the npcs run to him just let them be confused look around and go
## back to their working".
func lose_him() -> void:
	chase_next = false
	# A fright still going round doesn't reach the calm ones now.
	_fright_seen = camp.frightened
	_fright_at = INF
	# Frozen, their eyes stopped looking (camp_tutorial.gd), and still say they see him
	# from before; looking again on the next tick, they won't.
	eyes.seeing = false
	if state in [State.STARTLED, State.GUARD, State.CHASE, State.SHOO, State.FLEE, State.COWER,
			State.INVESTIGATE]:
		_to_state(State.SEARCH)


## Ends the activity they're at now: they go on to the next one (the girl, once she'd blown
## the balloons up, till 27 Nov 2026: camp_balloons.gd). Only while they're at it.
func finish_activity() -> void:
	if at_activity():
		_step_left = 0.0


## Something of theirs gone from `at` (the balloons, till 27 Nov 2026: camp_balloons.gd). They take fright as on
## seeing him, facing it (_threat), and call the others, who come to look (`called`).
func call_out(at: Vector3) -> void:
	_called_to = at
	_call_spot = Vector3.INF
	_at_call = false
	_startle()
	for person in camp.people:
		if person != self:
			person.called(at)


## Called to look round `at`: if they're calm or wondering, they're confused at once (SEARCH),
## walk there and search (`_search`), then go back.
func called(at: Vector3) -> void:
	if state in [State.WORK, State.RETURN, State.INVESTIGATE, State.SEARCH, State.LOOK]:
		_called_to = at
		_call_spot = Vector3.INF
		_at_call = false
		_to_state(State.SEARCH)


## What a fright faces and flees from: where he was last seen, unless they've been called to
## look somewhere (call_out) and he hasn't been seen lately.
func _threat() -> Vector3:
	if _called_to != Vector3.INF and not camp.seen_within(LOSE):
		return _called_to
	return camp.last_seen_at


## Goes to set the music's speaker back up on its stump (camp_puzzles.gd, `task`; since 30 Nov 2026, in place of
## putting its plug back in), if they're calm.
func fix(task = null) -> void:
	if state in [State.WORK, State.RETURN]:
		_music_task = task
		_fix_stage = 0
		_fix_t = 0.0
		_to_state(State.FIX)


## Taking it home: to where he dropped it, down for it, home with it in hand, and down to
## put it back, when its puzzle resets (camp_puzzles.gd `take_back`). If he's got it again
## before they reach it, they're after him.
func _take(delta: float) -> void:
	var item := _take_item
	if item == null or not is_instance_valid(item):
		_to_state(State.SEARCH)
		return
	match _take_stage:
		0:
			if item == player.held:
				camp.saw(player.global_position)
				_to_state(State.CHASE)
				return
			if _flat(item.global_position - global_position).length() > 0.6:
				_go(item.global_position, WALK * 1.4, delta, "walk", WALK * 1.4 / walk_natural, 0.6)
			else:
				_take_stage = 1
				_fix_t = 0.0
		1:
			_play("bend", 1.0, 0.15)
			_face(item.global_position, delta)
			_fix_t += delta
			if _fix_t >= FIX_BEND:
				_hold(item)
				_take_stage = 2
		2:
			var home: Vector3 = camp.home_of(item)
			if _flat(home - global_position).length() > 0.9:
				_go(home, WALK * 1.2, delta, "walk", WALK * 1.2 / walk_natural, 0.9)
			else:
				_take_stage = 3
				_fix_t = 0.0
		3:
			_play("bend", 1.0, 0.15)
			_face(camp.home_of(item), delta)
			_fix_t += delta
			if _fix_t >= FIX_BEND:
				_let_go()
				_take_item = null
				camp.take_back(item)
				_to_state(State.RETURN)


## Goes to tend the fire (camp_fire.gd), if they're at their routine: the bucket first,
## if it's over, then a log.
func tend(fire) -> void:
	if state == State.WORK:
		_fire = fire
		_tend_stage = 0 if fire.bucket_tipped else 2
		_fix_t = 0.0
		_to_state(State.TEND)


## Tending the fire: to the bucket and down to set it up, if it's over; to the woodpile
## and down for a log; to the pit, and down to put it on. Since 28 Nov 2026 the log is
## lifted off the pile's top (LIFT), carried across his belly (CARRY) and lobbed on
## (TOSS); without those clips he bends for it as before.
func _tend(delta: float) -> void:
	if eyes.seeing and not camp.let_be():
		_startle(true)
		return
	var to: Vector3 = [_fire.bucket_spot(), _fire.bucket_spot(), _fire.woodpile_spot(),
		_fire.woodpile_spot(), _fire.stoke_at, _fire.stoke_at][_tend_stage]
	var look: Vector3 = [_fire.bucket.global_position, _fire.bucket.global_position,
		_fire.woodpile.global_position, _fire.woodpile.global_position, _fire.global_position,
		_fire.global_position][_tend_stage]
	if _tend_stage % 2 == 0:
		if _flat(to - global_position).length() > 0.3:
			var clip := CARRY if _tend_stage == 4 and log_at == Log.HELD and _has(CARRY) else "walk"
			_go(to, WALK * 1.2, delta, clip, WALK * 1.2 / walk_natural, 0.3)
		else:
			_tend_stage += 1
			_fix_t = 0.0
		return
	# Since 8 Dec 2026 (GO_UP and the rest), as each job's done (the bucket up, the log up in his hands, or lobbed on
	# and landed) he turns for where he goes next, so he sets off facing it.
	var next := _tend_next()
	if next != Vector3.INF:
		_turn_to(next, delta)
	else:
		_face(look, delta)
	match _tend_stage:
		1:
			_play("bend", 1.0, 0.15)
			_fix_t += delta
			if _fix_t >= FIX_BEND:
				_fire.set_bucket_upright()
				_tend_stage = 2
		3:
			# Lifting a log off the pile: it's there on top as he gets there, in his hands from LIFT_GRIP. He steps the
			# last of the way to his place by it as he starts, so his hands meet it.
			var off := _flat(to - global_position)
			if off.length() > 0.02 and _fix_t < LIFT_GRIP:
				velocity = off.normalized() * minf(0.8, off.length() / delta)
			var lifts := _has(LIFT)
			if _fix_t == 0.0:
				_log_onto_pile()
				if lifts:
					_play(LIFT, 1.0, 0.2)
			if not lifts:
				_play("bend", 1.0, 0.15)
			_fix_t += delta
			if log_at == Log.PILE and _fix_t >= (LIFT_GRIP if lifts else FIX_BEND):
				log_at = Log.HELD
			if _fix_t >= (anim_length(LIFT) if lifts else FIX_BEND):
				_tend_stage = 4
				_fix_t = 0.0
		5:
			# Lobbing it on: it leaves his hands at TOSS_LET_GO, and goes on the fire as it lands (`_log_tick`).
			var tosses := _has(TOSS)
			if _fix_t == 0.0 and tosses:
				_play(TOSS, 1.0, 0.2)
			if not tosses:
				_play("bend", 1.0, 0.15)
			_fix_t += delta
			if log_at == Log.HELD and _fix_t >= (TOSS_LET_GO if tosses else FIX_BEND):
				_let_go_of_log(tosses)
			if _fix_t >= (anim_length(TOSS) if tosses else FIX_BEND):
				# Not built up yet: straight back for another; otherwise back to his routine.
				if _fire.wants_more():
					_tend_stage = 0 if _fire.bucket_tipped else 2
					_fix_t = 0.0
				else:
					_to_state(State.RETURN)


## Where the keeper goes next, once the job he's at is all but done (TEND_TURN before its end; INF till then).
func _tend_next() -> Vector3:
	match _tend_stage:
		1:
			if _fix_t >= FIX_BEND - TEND_TURN:
				return _fire.woodpile_spot()
		3:
			if log_at == Log.HELD and _fix_t >= (anim_length(LIFT) if _has(LIFT) else FIX_BEND) - TEND_TURN:
				return _fire.stoke_at
		5:
			if log_at != Log.HELD and _fix_t >= (anim_length(TOSS) if _has(TOSS) else FIX_BEND) - TEND_TURN \
					and _fire.wants_more():
				return _fire.bucket_spot() if _fire.bucket_tipped else _fire.woodpile_spot()
	return Vector3.INF


## Turns where they stand towards `point`, as they turn setting off for it (GO_TURN).
func _turn_to(point: Vector3, delta: float) -> void:
	var d := _flat(point - global_position)
	if d.length() > 0.05:
		rotation.y = rotate_toward(rotation.y, atan2(d.x, d.z), GO_TURN * delta)


## Goes to pitch his tent again (camp_tent.gd), if he's at his routine, and (since 27 Nov 2026) has his mallet to
## hammer with (`can_hammer`).
func pitch(tent) -> void:
	if state == State.WORK and (not can_hammer.is_valid() or can_hammer.call()):
		_tent = tent
		_peg = tent.next_out()
		_fix_t = 0.0
		_to_state(State.PITCH)


## Pitching it: to each peg that's out, and the mallet on it till it's in; then back.
func _pitch(delta: float) -> void:
	if eyes.seeing and not camp.let_be():
		_startle(true)
		return
	# His mallet gone meanwhile (camp_mallet.gd, 27 Nov 2026): he can't, and goes back to his routine.
	if _peg < 0 or can_hammer.is_valid() and not can_hammer.call():
		_to_state(State.RETURN)
		return
	var to: Vector3 = _tent.stand_spot(_peg)
	if _fix_t == 0.0 and _flat(to - global_position).length() > 0.3:
		_go(to, WALK * 1.2, delta, "walk", WALK * 1.2 / walk_natural, 0.3)
		return
	_play("hammer", 1.0, 0.15)
	_face(_tent.pegs[_peg].at, delta)
	_fix_t += delta
	if _fix_t >= FIX_BEND:
		_tent.peg_back(_peg)
		_peg = _tent.next_out()
		_fix_t = 0.0


## Goes to hang the bear bag up again (camp_bear_bag.gd), if he's at his routine.
func hang(bag) -> void:
	if state == State.WORK:
		_bear_bag = bag
		_hang_stage = 0
		_fix_t = 0.0
		_to_state(State.HANG)


## Hanging it up again: to the bag, and down to put the treats back in it and tie it shut;
## to the trunk, and down to tie the rope off and hoist it; then back.
func _hang(delta: float) -> void:
	if eyes.seeing and not camp.let_be():
		_startle(true)
		return
	var at_bag := _hang_stage < 2
	if _hang_stage % 2 == 0:
		var to: Vector3 = _bear_bag.bag_spot() if at_bag else _bear_bag.knot_spot()
		if _flat(to - global_position).length() > 0.3:
			_go(to, WALK * 1.2, delta, "walk", WALK * 1.2 / walk_natural, 0.3)
		else:
			_hang_stage += 1
			_fix_t = 0.0
		return
	_play("bend", 1.0, 0.15)
	_face(_bear_bag.bag_at() if at_bag else _bear_bag.knot_at(), delta)
	_fix_t += delta
	if _fix_t < FIX_BEND:
		return
	if at_bag:
		_bear_bag.gather()
		_hang_stage = 2
	else:
		_bear_bag.hoist()
		_to_state(State.RETURN)


## The camper goes for the cake (camp_finale.gd, 23 Nov 2026), if he's at his routine: into his tent
## for it, then out to its table (since 7 Dec 2026 the picnic table's north end). True if he's going.
func fetch_cake(finale) -> bool:
	if state != State.WORK:
		return false
	_finale = finale
	_cake_stage = 0
	_fix_t = 0.0
	_to_state(State.CAKE)
	return true


## Since 7 Dec 2026 (camp_finale.gd, the song): he goes to the cake on the picnic table and lights its candles. Lit,
## he waits there (`lit_waiting`) till he's told to go on (`go_on`): then he picks it up and carries it to the girl's
## chair (`carrying_to_her`; the rope across his way trips him), where he holds it out to her (`presenting`) till he's
## told to take it back (`take_back`). True if he's going. Since 14 Dec 2026 (CHANGE-BRIEF.md's revision of that day,
## "the party starts once the cake's out") also on his way back from the cake, so he goes straight on to light it.
func bring_cake(finale) -> bool:
	if state != State.WORK and not (state == State.RETURN and _from_cake):
		return false
	_finale = finale
	_cake_stage = 10
	_fix_t = 0.0
	_to_state(State.CAKE)
	return true


## True while the cake's lit on the picnic table and he waits by it for them.
func lit_waiting() -> bool:
	return state == State.CAKE and _cake_stage == 12


## They're all at her chair (camp_finale.gd): he picks the lit cake up and carries it to her.
func go_on() -> void:
	if lit_waiting():
		_cake_stage = 13
		_fix_t = 0.0


## True while he carries the lit cake to her: the stretch the rope across his way trips him on.
func carrying_to_her() -> bool:
	return state == State.CAKE and _cake_stage == 14


## True while he's at the girl's chair holding the lit cake out to her.
func presenting() -> bool:
	return state == State.CAKE and _cake_stage == 15


## The song over, or broken off: he takes the cake back to the picnic table, or leaves it there if it's there still.
func take_back() -> void:
	if state != State.CAKE:
		return
	if _cake_stage in [12, 13]:
		_finale.cake_on_table()
		_cake_stage = 4
		_to_state(State.RETURN)
	elif _cake_stage in [14, 15]:
		_cake_stage = 16


## Fetching it: to his tent's door and bent in at it (CAKE_FETCH), the cake in his hands
## (camp_finale.gd puts it there); to the table with it, carrying it (`carry`); bent over the
## table to set it down (CAKE_SET). Then (since 7 Dec 2026, stages 5 and 6) over to her chair, pacing out his way, and
## back to his routine from there. (Till 7 Dec 2026 his routine then had a step by the cake, at a folding table of its
## own; since then it waits on the picnic table for the song.)
func _cake(delta: float) -> void:
	if eyes.seeing and not camp.let_be():
		_startle(true)
		return
	if _cake_stage >= 10:
		_cake_song(delta)
		return
	if _cake_stage in [5, 6]:
		_pace(delta)
		return
	if _cake_stage == 0 or _cake_stage == 2:
		var to: Vector3 = _finale.door_spot() if _cake_stage == 0 else _finale.stand_spot()
		if _flat(to - global_position).length() > 0.3:
			if _cake_stage == 0:
				_go(to, WALK * 1.2, delta, "walk", WALK * 1.2 / walk_natural, 0.3)
			else:
				_go(to, WALK, delta, CARRY, WALK / walk_natural, 0.3)
			return
		_cake_stage += 1
		_fix_t = 0.0
		return
	velocity = Vector3.ZERO
	_play("bend", 1.0, 0.15)
	_face(_finale.door_at() if _cake_stage == 1 else _finale.table_at(), delta)
	_fix_t += delta
	if _cake_stage == 1 and _fix_t >= CAKE_FETCH:
		_finale.cake_in_hands(self)
		_cake_stage = 2
	elif _cake_stage == 3 and _fix_t >= CAKE_SET:
		_finale.cake_on_table()
		_cake_stage = 5
		_fix_t = 0.0


## Since 7 Dec 2026: the cake set down, he paces out his surprise: 5 over to his place in front of her chair, wherever it
## stands; 6 looking it over (PACE_LOOK, `bend`). Then back to his routine from there; since 14 Dec 2026 the party's
## due then (camp_finale.gd), so he's called straight on to light it (`bring_cake`).
func _pace(delta: float) -> void:
	if _cake_stage == 5:
		var to: Vector3 = _finale.present_spot()
		if _flat(to - global_position).length() > ARRIVE * 2.0:
			_go(to, WALK, delta, "walk", WALK / walk_natural, ARRIVE * 2.0)
			return
		_cake_stage = 6
		_fix_t = 0.0
	velocity = Vector3.ZERO
	_play("bend", 1.0, 0.15)
	_face(_finale.present_face(), delta)
	_fix_t += delta
	if _fix_t >= PACE_LOOK:
		_cake_stage = 4
		_to_state(State.RETURN)
		_from_cake = true


## The song's stages (since 7 Dec 2026, the rope across his way): 10 to the picnic table's end; 11 bent over the cake
## lighting its candles (CAKE_LIGHT); 12 lit, waiting by it for them (`go_on`); 13 picking it up (CAKE_SET); 14 carrying
## it to the girl's chair (the rope across his way trips him: `trip_over`); 15 holding it out to her (PRESENT); 16
## carrying it back to the table; 17 setting it down. (Till then, without the wait, his laces tied at her chair.)
func _cake_song(delta: float) -> void:
	match _cake_stage:
		10, 14, 16:
			var to: Vector3 = _finale.present_spot() if _cake_stage == 14 else _finale.stand_spot()
			if _flat(to - global_position).length() > ARRIVE * 2.0:
				if _cake_stage == 10:
					_go(to, WALK, delta, "walk", WALK / walk_natural, ARRIVE * 2.0)
				else:
					_go(to, WALK, delta, CARRY, WALK / walk_natural, ARRIVE * 2.0)
				return
			_cake_stage += 1
			_fix_t = 0.0
		11, 12, 13, 17:
			velocity = Vector3.ZERO
			_play("bend", 1.0, 0.15)
			_face(_finale.table_at(), delta)
			_fix_t += delta
			if _cake_stage == 11:
				_finale.light_candles(_fix_t / CAKE_LIGHT)
				if _fix_t >= CAKE_LIGHT:
					_cake_stage = 12
					_fix_t = 0.0
			elif _cake_stage == 13 and _fix_t >= CAKE_SET:
				_finale.cake_in_hands(self)
				_cake_stage = 14
			elif _cake_stage == 17 and _fix_t >= CAKE_SET:
				_finale.cake_on_table()
				_cake_stage = 4
				_to_state(State.RETURN)
				_from_cake = true
		15:
			velocity = Vector3.ZERO
			if anim and anim.has_animation(PRESENT):
				_play(PRESENT, 1.0, 0.3)
			else:
				_play(CARRY, 0.0, 0.3)
			_face(_finale.present_face(), delta)


## Down after his fall (camp_finale.gd): up he gets (`get_up`); then, from his fall with the cake, stands guard,
## facing the raccoon.
func get_up() -> void:
	if state != State.FALLEN:
		return
	_to_state(State.RISE)
	var clip := _rise_clip()
	if anim and anim.has_animation(clip):
		anim.play(clip, 0.1)
		anim.speed_scale = 1.0


## Since 27 Nov 2026: true if a step over his trip line (camp_trip.gd) would trip them now: on their feet and on the
## move, not round the cake (GATHER). From 7 to 15 Dec 2026 the camper carrying the lit cake to her tripped
## (`carrying_to_her`: the rope across his way, camp_finale.gd). Since 15 Dec 2026 (CHANGE-BRIEF.md, "the bear bag on her
## head is the finale", F11) the rope isn't the cake's: with the cake, fetching it, pacing out his way, carrying it to
## her or taking it back, he steps over it.
func can_trip() -> bool:
	if state == State.CAKE:
		return false
	return state not in [State.FALLEN, State.RISE, State.GATHER] and _flat(velocity).length() > 0.2


## Since 27 Nov 2026 (camp_trip.gd): their step, going `heading`, caught on his trip line. If it trips them
## (`can_trip`), over they go, forward that way (`stumble`), and lie there STUMBLE_LIE; then up (`stumble_up`), and
## after him again if they were (PURSUE), or else confused where they fell (SEARCH: "?", a "huh?"), and back to
## their routine. Anything in their hands is put down, as for any fright. True if they fell.
func trip_over(heading: Vector3) -> bool:
	if not can_trip():
		return false
	return _fall_over(heading)


## Since 15 Dec 2026 (CHANGE-BRIEF.md, "the bear bag on her head is the finale"): the camper, startled by the bag bursting
## on her head as they sing, stumbles with the lit cake, going `heading` (camp_finale.gd chooses it), as over the rope
## till then: the cake out of his hands, his face into it (`fell`). Picking it up from the picnic table, carrying it to
## her or holding it out to her; picking it up, it's in his hands first. True if he fell.
func stumble_with_cake(heading: Vector3) -> bool:
	if state != State.CAKE or _cake_stage not in [13, 14, 15]:
		return false
	if _cake_stage == 13:
		_finale.cake_in_hands(self)
	return _fall_over(heading, true)


## Over they go, going `heading` (`trip_over`; and since 15 Dec 2026 `stumble_with_cake`, `with_cake`).
func _fall_over(heading: Vector3, cake_in_hands := false) -> bool:
	_rope_chasing = state == State.PURSUE
	# Since 7 Dec 2026: the camper with the lit cake (camp_finale.gd). It stays in his hands as he goes (`_to_state`).
	var with_cake := cake_in_hands or carrying_to_her()
	_cake_fall = with_cake
	_to_state(State.FALLEN)
	if state != State.FALLEN:
		_cake_fall = false
		return false
	_rope_fall = true
	velocity = Vector3.ZERO
	var way := _flat(heading)
	if way.length() > 1e-4:
		rotation.y = atan2(way.x, way.z)
	var clip := _fall_clip()
	if anim and anim.has_animation(clip):
		anim.play(clip, 0.08)
		anim.speed_scale = 1.0
	# Over the rope (since 15 Dec 2026 not startled with the cake, which isn't the rope's).
	if not cake_in_hands:
		tripped.emit()
	if with_cake:
		fell.emit()
	return true


## The clips their fall and their getting up play: over the trip line, their own stumble's (or the camper's trip's,
## if they've no stumble). (Till 7 Dec 2026 the camper's laces too: the trip's.)
## Since 29 Nov 2026, from the box's fright: the camper's trip and get_up, or the others' stumble and stumble_up.
func _fall_clip() -> String:
	if _rope_fall and anim and anim.has_animation(STUMBLE):
		return STUMBLE
	if _scare_fall and not _has(TRIP) and _has(STUMBLE):
		return STUMBLE
	return TRIP


func _rise_clip() -> String:
	if _rope_fall and anim and anim.has_animation(STUMBLE_UP):
		return STUMBLE_UP
	if _scare_fall and not _has(TRIP) and _has(STUMBLE_UP):
		return STUMBLE_UP
	return GET_UP


## The length of clip `clip` (s), or 0 if they haven't got it.
func anim_length(clip: String) -> float:
	return anim.get_animation(clip).length if anim and anim.has_animation(clip) else 0.0


## After him, wherever he goes (camp_finale.gd's chase out of the camp, 23 Nov 2026): first a stamp
## at him for `stamp` seconds, then running straight at him at their chase speed. Catching him,
## they shoo him, he drops what he has and leaps away (as in the camp), and they're after him again.
## Only `stand_down` ends it.
func pursue(stamp := 0.0) -> void:
	if player == null:
		return
	chase_next = false
	_fright_at = INF
	_fright_seen = camp.clock
	_alarmed_at = camp.clock
	_to_state(State.PURSUE)
	_pursue_pause = stamp


## The cake's out (camp_finale.gd, 23 Nov 2026): if they're at their routine, they come and stand at
## `at`, facing `face`, till `end_gather`. Since 7 Dec 2026 it's the song at the girl's chair: there they play `clip`
## at `rate` (she sits; the men sway). Already gathered, they move to the new place (round him, fallen with the cake).
## True if they're coming.
func gather(at: Vector3, face: Vector3, clip := ADMIRE, rate := 1.0) -> bool:
	if state not in [State.WORK, State.RETURN, State.GATHER]:
		return false
	_gather_at = at
	_gather_face = face
	_gather_clip = clip
	_gather_rate = rate
	_gather_stuck = 0.0
	_gathered = false
	_to_state(State.GATHER)
	return true


## The camper's left the cake (camp_finale.gd): back to their routine.
func end_gather() -> void:
	if state == State.GATHER:
		_to_state(State.RETURN)


## True while they're round the cake, there.
func gathered() -> bool:
	return state == State.GATHER and _gathered


## Round the cake: to their place, then leaning in to look at it (`bend`, again and again). Seeing him is a
## fright, as ever.
func _gather(delta: float) -> void:
	if eyes.seeing and not camp.let_be():
		_startle(true)
		return
	var left := _flat(_gather_at - global_position).length()
	if not _gathered and left > ARRIVE:
		# Since 7 Dec 2026: held off their place by something in the way (the speaker's stump by her chair, say), near
		# enough is there.
		_gather_stuck = _gather_stuck + delta if left < GATHER_NEAR and get_real_velocity().length() < 0.15 else 0.0
		if _gather_stuck < GATHER_STUCK:
			_go(_gather_at, WALK, delta, "walk", WALK / walk_natural)
			return
	_gathered = true
	velocity = Vector3.ZERO
	_play(_gather_clip, _gather_rate, 0.3)
	_face(_gather_face, delta)
	if eyes.seeing:
		return
	if camp.frightened > _fright_seen and camp.clock - camp.frightened < 1.0:
		# Someone else has just taken fright: so do they, a moment later.
		_fright_seen = camp.frightened
		_fright_at = camp.clock + _rng.randf_range(CATCH_FRIGHT.x, CATCH_FRIGHT.y)
	elif camp.clock >= _fright_at:
		_startle()


## The chase is over (camp_finale.gd): back to their routine.
func stand_down() -> void:
	if state == State.PURSUE:
		_to_state(State.RETURN)


func _pursue(delta: float) -> void:
	var him := player.global_position
	if _pursue_pause > 0.0:
		_pursue_pause -= delta
		_play("shoo")
		_face(him, delta)
		return
	var to := _flat(him - global_position)
	# While the cutscene holds him (camp_finale.gd), he can't be caught; nor, since 30 Nov 2026, across a fence of the
	# chase's lane, or while he's under its broken board (`_reach_clear`); since 14 Dec 2026, across a wall of the
	# chase's run, under its fallen trunk, or over its lip's edge.
	if to.length() < REACH and not player.is_hopping() and not player.resting and not VisionCone.hidden(player) 			and not player.input_locked and _reach_clear(him):
		# Since 16 Dec 2026 (CHANGE-BRIEF.md, "caught, he keeps the beanie, and never leaps through a wall"): he keeps the
		# beanie (player.gd `keeps_held`). Anything else he drops, as before.
		if player.held and not player.keeps_held():
			player._drop()
		player.startle(global_position)
		_pursue_pause = SHOO_TIME
		return
	# Since 30 Nov 2026 along the walkways (campsite.gd), which run down the chase's lane too: round its fences, and
	# (since 14 Dec 2026) round over the bank when he's squeezed under the fallen trunk. Off them (out in the trees),
	# straight at him, as all the chase was before.
	_go(him, chase_speed, delta, "run", chase_speed / run_natural, -1.0)


## True if nothing of the chase's lane stands between them and him (chase_lane.gd): no fence (on the water's layer, as
## the water, which is never within reach across), and not the broken board's gap, while he's in it. Since 14 Dec 2026
## the chase's run's: no wall, not the fallen trunk's gap, and not the lip's edge (EDGE_LAYER), so he's never caught
## over it, where the beanie he'd drop could be left up top without him.
func _reach_clear(him: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.6, him + Vector3.UP * 0.25,
		Player.WATER_LAYER | Player.GAP_LAYER | Player.EDGE_LAYER)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## The cake's chase over at its end (camp_finale.gd): since 30 Nov 2026 the lane's gate, where the camper slammed it;
## since 14 Dec 2026 (CHANGE-BRIEF.md's revision of that day, R7) the run's lip, where he's gone down the bank with the
## beanie: to their place `at` by it, facing `out` over the drop. No slam.
func to_gate(at: Vector3, out: Vector3) -> void:
	_gate_at = at
	_gate_out = out
	_gate_there = false
	_to_state(State.GATE)


## At the chase's end (GATE): they run to their place at the lip (by the walkways, which end at it), or stop where they
## are if it takes them GATE_STUCK; there they're angry, facing out over the drop (ANGRY), then back to their routines.
func _at_gate(delta: float) -> void:
	if not _gate_there:
		_go(_gate_at, chase_speed, delta, "run", chase_speed / run_natural, GATE_THERE)
		if _flat(_gate_at - global_position).length() < GATE_THERE or _t > GATE_STUCK:
			_gate_there = true
			_t = 0.0
		return
	velocity = Vector3.ZERO
	_angry_face = _gate_out
	_to_state(State.ANGRY)


## The log on the pile's top, for him to lift (since 28 Nov 2026; camp_fire.gd `log_on_pile`).
func _log_onto_pile() -> void:
	if _log == null:
		var mi := MeshInstance3D.new()
		mi.mesh = _fire.log_mesh()
		mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		camp.add_child(mi)
		_log = mi
	_log.global_transform = _fire.log_on_pile()
	_log.visible = true
	log_at = Log.PILE


## Out of his hands at the fire: lobbed (`tosses`), it flies on and goes on the fire as it lands; without the clip it
## goes straight on.
func _let_go_of_log(tosses: bool) -> void:
	_logs_on += 1
	if not tosses:
		_fire.add_log()
		_log.visible = false
		log_at = Log.NONE
		return
	_log_from = _log.global_transform
	_log_to = _fire.log_landing(1.1 + 2.3 * _logs_on)
	_log_t = 0.0
	_log_drawn = 0.0
	log_at = Log.FLYING


## Interrupted with a log on the pile or in his hands: it's back on the pile (gone). On its way to the fire, it carries
## on.
func _drop_log() -> void:
	if _log and log_at in [Log.PILE, Log.HELD]:
		_log.visible = false
		log_at = Log.NONE


## The log's flight and burning down, on the physics tick, whatever they're doing: it goes on the fire as it lands.
func _log_tick(delta: float) -> void:
	if log_at == Log.FLYING:
		_log_t += delta
		if _log_t >= LOG_FLY:
			log_at = Log.BURNING
			_log_t = 0.0
			_fire.add_log()
	elif log_at == Log.BURNING:
		_log_t += delta
		if _log_t >= LOG_BURN:
			_log.visible = false
			log_at = Log.NONE


## Drawing the log (presentation, on the process tick): held, across his two palms, on them; flying, in an arc onto
## the fire, turning end over end a little; burning, sinking into it as it shrinks.
func _process(delta: float) -> void:
	if _log == null or not _log.visible:
		return
	# Held, it's his skeleton's, placed in its space, so it's drawn where his hands are drawn whatever the frame rate
	# (he's drawn between physics ticks); otherwise the camp's.
	var holder: Node = _skeleton if log_at == Log.HELD and _skeleton else camp
	if _log.get_parent() != holder:
		_log.reparent(holder, true)
		_log.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT if holder == _skeleton \
			else Node.PHYSICS_INTERPOLATION_MODE_OFF
		_log.reset_physics_interpolation()
	match log_at:
		Log.HELD:
			var ends := _palm_points()
			if ends.size() == 2:
				var a: Vector3 = ends[0]
				var b: Vector3 = ends[1]
				var x := (b - a).normalized()
				var z := x.cross(Vector3.UP).normalized()
				_log.transform = Transform3D(Basis(x, z.cross(x), z), (a + b) * 0.5)
		Log.FLYING:
			_log_drawn = minf(_log_drawn + delta, LOG_FLY)
			var k := _log_drawn / LOG_FLY
			var at := _log_from.origin.lerp(_log_to.origin, k) + Vector3.UP * 0.35 * sin(PI * k)
			var turn := _log_from.basis.get_rotation_quaternion().slerp(_log_to.basis.get_rotation_quaternion(), k)
			_log.global_transform = Transform3D(Basis(turn) * Basis(Vector3.RIGHT, -0.9 * sin(PI * k)), at)
		Log.BURNING:
			var k := clampf(_log_t / LOG_BURN, 0.0, 1.0)
			var s := 1.0 - k * k
			_log.global_transform = Transform3D(_log_to.basis.scaled(Vector3(s, maxf(s, 0.01), maxf(s, 0.01))),
				_log_to.origin - Vector3.UP * 0.08 * k)


## Each palm's middle, lifted off it by the log's radius the way the palm faces (LOG_PALMS): where the log's two ends
## rest, in his skeleton's own space. Empty without the bones.
func _palm_points() -> Array:
	if _skeleton == null:
		_head_turn()
	if _skeleton == null:
		return []
	var out := []
	for bone: String in ["mano_R", "mano_L"]:
		if not _palms.has(bone):
			_palms[bone] = _skeleton.find_bone(bone)
		var i: int = _palms[bone]
		if i < 0:
			return []
		var pose := _skeleton.get_bone_global_pose(i)
		var palm: Vector3 = LOG_PALMS[bone][0]
		var facing: Vector3 = LOG_PALMS[bone][1]
		out.append(pose * palm + (pose.basis * facing).normalized() * (_fire.LOG_R + 0.012))
	return out


## True if they have clip `clip`.
func _has(clip: String) -> bool:
	return anim != null and anim.has_animation(clip)


## What they're thinking of going for (since 28 Nov 2026; camp_input.gd draws it as a thought over them): what they've
## lost while they look for it (LOOK); the keeper's log as he heads for the woodpile; an activity's `thought` while
## they walk to it. "" for nothing.
func thought() -> String:
	if state == State.LOOK:
		return missing
	if state == State.TEND and _tend_stage == 2:
		return "log"
	# Since 7 Dec 2026: the camper's cake, as he heads for his tent to fetch it, and for the picnic table to light it.
	if state == State.CAKE and _cake_stage in [0, 10]:
		return "cake"
	if state == State.WORK and not _arrived and not routine.is_empty():
		return routine[_step].get("thought", "")
	return ""


## Since 29 Nov 2026: goes to take the keeper's box away into a tent (camp_box.gd, once it's been used to scare one of
## them), if they're at their routine. True if they're going.
func stow(box_task) -> bool:
	if state != State.WORK:
		return false
	_stow_box = box_task
	box_task.carrier = self
	_stow_stage = 0
	_fix_t = 0.0
	_to_state(State.STOW)
	return true


## Taking it away: to it, on one of its long sides; lifting it (`lift`, or bent for it); carrying it to the tent's door
## (CARRY); bent in at the door, where it's put away. Then back to their routine.
func _stow(delta: float) -> void:
	var box_task = _stow_box
	match _stow_stage:
		0:
			var to: Vector3 = box_task.lift_spot(global_position)
			if _flat(to - global_position).length() > 0.12:
				_go(to, WALK * 1.2, delta, "walk", WALK * 1.2 / walk_natural, 0.12)
				return
			_stow_stage = 1
			_fix_t = 0.0
		1:
			# He steps the last of the way to his place by it as he starts, so his hands meet it, as at the woodpile.
			var to: Vector3 = box_task.lift_spot(global_position)
			var off := _flat(to - global_position)
			var lifts := _has(LIFT)
			if off.length() > 0.02 and _fix_t < LIFT_GRIP:
				velocity = off.normalized() * minf(0.8, off.length() / delta)
			_face(box_task.middle(), delta)
			if _fix_t == 0.0 and lifts:
				_play(LIFT, 1.0, 0.2)
			if not lifts:
				_play("bend", 1.0, 0.15)
			_fix_t += delta
			if not box_task.held_by(self) and _fix_t >= (LIFT_GRIP if lifts else FIX_BEND):
				box_task.take_up(self, LIFT_STAND - LIFT_GRIP if lifts else 0.0)
			if _fix_t >= (anim_length(LIFT) if lifts else FIX_BEND):
				_stow_stage = 2
				_fix_t = 0.0
		2:
			var to: Vector3 = box_task.door_stand()
			if _flat(to - global_position).length() > 0.3:
				_go(to, WALK, delta, CARRY if _has(CARRY) else "walk", WALK / walk_natural, 0.3)
				return
			_stow_stage = 3
			_fix_t = 0.0
		3:
			_face(box_task.door_in(), delta)
			_play("bend", 1.0, 0.15)
			_fix_t += delta
			if not box_task.stowed and _fix_t >= STOW_IN:
				box_task.stow_away(self)
			if _fix_t >= CAKE_FETCH:
				_to_state(State.RETURN)


## How far they've got taking the keeper's box away (STOW; for the tests): 0 to it, 1 lifting it, 2 carrying it, 3
## putting it in the tent; -1 when they aren't.
func stow_stage() -> int:
	return _stow_stage if state == State.STOW else -1


## Their routine: to the current activity's place, then at it until its time's up,
## then on to the next. Noticing him meanwhile.
func _work(delta: float) -> void:
	if not routine.is_empty():
		var a: Dictionary = routine[_step]
		if not _arrived and _flat(a.at - global_position).length() > ARRIVE:
			_go(a.at, WALK, delta, "walk", WALK / walk_natural)
		else:
			if not _arrived:
				_arrived = true
				global_position = Vector3(a.at.x, global_position.y, a.at.z)
				# What it's done with gone (since 27 Nov 2026, the camper's mallet): they look for it.
				var needs: Callable = a.get("needs", Callable())
				if needs.is_valid() and not needs.call():
					_look_start(a)
					return
			rotation.y = rotate_toward(rotation.y, a.yaw, TURN * delta)
			# A clip they don't have yet (`roast`, `idle`): its stand-in. And no dancing
			# without the music: they stand about instead.
			var clip: String = a.clip
			var speed: float = a.speed
			if anim and not anim.has_animation(clip):
				clip = a.fallback if a.fallback != "" else _stand()
				speed = a.fallback_speed if a.fallback != "" else 1.0
			if clip == "dance" and not camp.music_on:
				clip = _stand()
				speed = 1.0
			_play(clip, speed)
			_step_left -= delta
			if _step_left <= 0.0:
				_step = _next_step(_step)
				_step_left = _rng.randf_range(routine[_step].time.x, routine[_step].time.y)
				_arrived = false
	if eyes.seeing and not camp.let_be():
		_startle(true)
	elif camp.frightened > _fright_seen and camp.clock - camp.frightened < 1.0:
		# Someone else has just taken fright: so do they, a moment later.
		_fright_seen = camp.frightened
		_fright_at = camp.clock + _rng.randf_range(CATCH_FRIGHT.x, CATCH_FRIGHT.y)
	elif camp.clock >= _fright_at:
		_startle()


## The step after `from` in their routine, past any it leaves out now (its `skip`, since 27 Nov 2026).
func _next_step(from: int) -> int:
	var to := (from + 1) % routine.size()
	for k in routine.size():
		var skip: Callable = routine[to].get("skip", Callable())
		if not skip.is_valid() or not skip.call():
			return to
		to = (to + 1) % routine.size()
	return to


## The index of their routine's activity called `called`, or -1.
func _step_named(called: String) -> int:
	for i in routine.size():
		if routine[i].name == called:
			return i
	return -1


## Since 27 Nov 2026 (camp_mallet.gd): at activity `a`, what it's done with is gone. They look for it (LOOK), round
## its `look_at`: LOOK_SPOTS places about it, the first on the far side from where they stand, each where there's room.
func _look_start(a: Dictionary) -> void:
	_look_for = a
	_look_stage = 0
	_look_found = Vector3.INF
	_look_spots.clear()
	var at: Vector3 = a.get("look_at", a.at)
	var from := _flat(at - global_position)
	var dir := from.normalized() if from.length() > 0.1 else global_basis.z
	for k in LOOK_SPOTS:
		var way := dir.rotated(Vector3.UP, deg_to_rad(125.0 * k))
		_look_spots.append(_clear_near(at, way, [LOOK_FAR[k], LOOK_FAR[k] * 0.7], at + way * 0.6))
	_to_state(State.LOOK)
	missing = a.get("missing", "")


## Looking for it: scratching their head over it, to each place round it and bent over it there, then scratching their
## head again, and giving up: on to their activity `then`. If it turns up meanwhile (`needs` true again: put back where
## it goes), they're back at it; lying loose near (`found`), they go and pick it up and put it back first.
func _look(delta: float) -> void:
	if eyes.seeing and not camp.let_be():
		_startle(true)
		return
	var a := _look_for
	var needs: Callable = a.get("needs", Callable())
	if needs.is_valid() and needs.call():
		_to_state(State.WORK)
		return
	var at: Vector3 = a.get("look_at", a.at)
	if _look_stage >= 0:
		var found: Callable = a.get("found", Callable())
		var lying: Vector3 = found.call() if found.is_valid() else Vector3.INF
		if lying != Vector3.INF and _flat(lying - at).length() < LOOK_FIND:
			_look_found = lying
			_look_stage = -1
			_t = 0.0
	if _look_stage == -1:
		# There it is: to it, and down for it.
		if _flat(_look_found - global_position).length() > 0.6:
			_go(_look_found, WALK, delta, "walk", WALK / walk_natural, 0.6)
			_t = 0.0
			return
		_play("bend", 1.0, 0.15)
		_face(_look_found, delta)
		if _t >= FIX_BEND:
			var put_back: Callable = a.get("put_back", Callable())
			if put_back.is_valid():
				put_back.call()
			_to_state(State.WORK)
		return
	var spots := _look_spots.size()
	eyes.rotation.y = PI
	if _look_stage == 0 or _look_stage == spots * 2 + 1:
		# Scratching their head over it, the head looking about (their eyes with it), facing where it was.
		_play(CONFUSED if anim and anim.has_animation(CONFUSED) else _stand(), 1.0, 0.3)
		_face(at, delta)
		eyes.rotation.y = PI + _head_turn()
		if _t < (LOOK_SCRATCH if _look_stage == 0 else LOOK_GIVE_UP):
			return
		if _look_stage == 0:
			_look_stage = 1
			_t = 0.0
			return
		# They give up: on to the next thing.
		var give_up: Callable = a.get("give_up", Callable())
		if give_up.is_valid():
			give_up.call()
		var then := _step_named(a.get("then", ""))
		if then >= 0:
			_step = then
			_step_left = _rng.randf_range(routine[_step].time.x, routine[_step].time.y)
		_to_state(State.WORK)
		return
	var k := (_look_stage - 1) / 2
	var spot := _look_spots[k]
	if _look_stage % 2 == 1:
		if _flat(spot - global_position).length() > 0.25:
			_go(spot, WALK, delta, "walk", WALK / walk_natural, 0.25)
			return
		_look_stage += 1
		_t = 0.0
		return
	# Bent over, looking at the ground there, away from where it was.
	_play("bend", 1.0, 0.2)
	_face(spot + (spot - at), delta)
	if _t >= LOOK_BEND:
		_look_stage += 1
		_t = 0.0


## A fright: from seeing him themselves (`spotted`), or caught from someone else's.
func _startle(spotted := false) -> void:
	if state in [State.FALLEN, State.RISE]:
		return
	_fright_at = INF
	_fright_seen = camp.clock
	_alarmed_at = camp.clock
	camp.frighten()
	if spotted:
		camp.spot(self)
	_to_state(State.STARTLED)


## "Huh?": they stop and turn to the noise; the men go and look where it came from;
## then everyone looks about a while, and goes back to their routine. Seeing him there
## is a fright. Since 8 Dec 2026 (the author: "now when they are looking areound as well that
## animation") they do it in LOOK_ABOUT: they turn to it at ease, in its first frame (stepping
## round in their walk, at GO_CLIP of its rate, while it's more than HUH_STEP round), and look
## about facing it, the head leading and the body following it a little, their eyes where the
## head looks, as when they're confused (`_search`). Till then they stood in guard (the girl
## in cower) and the whole of them turned LOOK_SWING each way.
func _investigate(delta: float) -> void:
	if eyes.seeing and not camp.let_be():
		_startle(true)
		return
	var to := _flat(_noise_at - global_position)
	var toward := atan2(to.x, to.z) if to.length() > 0.1 else rotation.y
	eyes.rotation.y = PI
	if _t < _huh:
		if _frozen:
			# Stopped dead, mid-move, where the music left them.
			anim.speed_scale = 0.0
		elif _has(LOOK_ABOUT):
			if absf(angle_difference(rotation.y, toward)) > HUH_STEP:
				_play("walk", GO_CLIP, 0.15)
			else:
				_play(LOOK_ABOUT, 0.0, 0.25)
			_face(_noise_at, delta)
		else:
			_play(_stand())
			_face(_noise_at, delta)
		return
	if _checking:
		# The keeper's box (`check`): right up to it, whoever they are, then bent over it.
		if _look_t < 0.0 and to.length() > CHECK_NEAR + 0.15 and _t < _huh + CHECK_WALK:
			_go(_noise_at - to.normalized() * CHECK_NEAR, WALK * 1.1, delta, "walk", WALK * 1.1 / walk_natural, 0.15)
			return
		if _look_t < 0.0:
			_look_t = 0.0
		_look_t += delta
		_play("bend")
		_face(_noise_at, delta)
		if _look_t > CHECK_TIME:
			_done_looking()
		return
	# Since 10 Dec 2026 only the man sent walks (`hear`), to STOP_SHORT of it, or into PEEK_STOP of a hiding spot it
	# came from; he may take as long as the keeper's box gives (CHECK_WALK) to get there.
	var goal := _noise_at if _peek == Vector3.INF else _peek
	var stop := STOP_SHORT if _peek == Vector3.INF else PEEK_STOP
	var to_goal := _flat(goal - global_position)
	if _look_t < 0.0 and _walks and to_goal.length() > stop + 0.2 and _t < _huh + (CHECK_WALK if _sent else 8.0):
		_go(goal - to_goal.normalized() * stop, WALK * 1.1, delta, "walk", WALK * 1.1 / walk_natural, 0.2)
		return
	if _look_t < 0.0:
		_look_t = 0.0
		if _sent:
			# Facing where he's likeliest to have slipped to, round it (camp_leads.gd `look_spot`).
			_look_at = camp.leads.look_spot(self)
	if _look_at != Vector3.INF:
		var to_look := _flat(_look_at - global_position)
		if to_look.length() > 0.1:
			toward = atan2(to_look.x, to_look.z)
	_look_t += delta
	if _has(LOOK_ABOUT):
		_play(LOOK_ABOUT, 1.0, 0.2)
		rotation.y = rotate_toward(rotation.y, toward, TURN * 0.5 * delta)
		eyes.rotation.y = PI + _head_turn()
	else:
		_play(_stand())
		rotation.y = rotate_toward(rotation.y, toward + deg_to_rad(LOOK_SWING) * sin(_look_t * 2.1), TURN * 0.5 * delta)
	if _look_t > LOOK_TIME:
		_done_looking()


## Done looking about at a noise, or bent over the keeper's box: the lead they were on is done (camp_leads.gd
## `looked`), and back they go.
func _done_looking() -> void:
	if _sent:
		camp.leads.looked(self)
	_to_state(State.RETURN)


func _guard(delta: float) -> void:
	var spot := global_position
	if protects and protects.state in [State.FLEE, State.COWER]:
		var girl: Vector3 = protects.global_position
		var toward := _flat(camp.last_seen_at - girl)
		if toward.length() > 0.1:
			spot = _clear_near(girl, toward.normalized(), [SHIELD, SHIELD * 0.75, SHIELD * 1.3], spot)
	if _flat(spot - global_position).length() > 0.35:
		_go(spot, WALK * 1.4, delta, "walk", WALK * 1.4 / walk_natural, 0.35)
	else:
		_play("guard")
		_face(camp.last_seen_at, delta)
	if camp.seen_within(1.5) and camp.in_camp(camp.last_seen_at):
		_linger += delta
	if _linger >= LINGER:
		_to_state(State.CHASE)
	elif camp.let_be():
		_to_state(State.RETURN)
	elif _away > AWAY and camp.seen_within(LOSE):
		# Since 29 Nov 2026: seen getting away past the chase's range, angry rather than confused.
		_to_state(State.ANGRY)
	elif _gone(CALM):
		_to_state(State.SEARCH)


func _chase(delta: float) -> void:
	var him := player.global_position
	var target: Vector3 = him if camp.seen_within(0.5) else camp.last_seen_at
	if camp.let_be():
		_to_state(State.RETURN)
		return
	if player.climbing:
		# Up a tree: they go to the foot of it and shoo up at him, then give up.
		if _flat(him - global_position).length() < 1.3:
			_treed = true
			_to_state(State.SHOO)
			return
	# Hidden (in a hiding spot, the camp's bush), he can't be caught: they've come to where
	# they last saw him, and can only look about (7 Nov 2026: the author found them
	# shooing him out of the bush, "if you hide in the bushes, people should not be able
	# to see you. That should be the whole point").
	elif _flat(him - global_position).length() < REACH and not player.is_hopping() and not player.resting \
			and not VisionCone.hidden(player):
		_treed = false
		var item: Node3D = player.held
		# Caught, he drops whatever's in his mouth (the author, 8 Nov 2026).
		if item:
			player._drop()
		if item and item.has_meta("camp_loot"):
			# Something of theirs: they pick it up and take it home (_take).
			_take_item = item
			_take_stage = 0
			player.startle(global_position)
			_to_state(State.TAKE)
		else:
			player.startle(global_position)
			_to_state(State.SHOO)
		return
	if not camp.in_camp(him, CHASE_OUT) and camp.seen_within(LOSE) and not camp.in_camp(camp.last_seen_at, CHASE_OUT):
		# Out past the chase's range, and seen out there: they stop. Since 29 Nov 2026 they're angry (ANGRY) where they
		# stopped, stamping and shooing after him, rather than shooing then confused. Slipped out unseen, they keep on
		# to where they saw him last, and lose him there (below).
		_treed = false
		_to_state(State.ANGRY)
		return
	if not camp.seen_within(LOSE):
		_to_state(State.SEARCH)
		# Since 11 Dec 2026 the occupancy map takes him from where he was last seen, and has each of them take one look
		# once he's scratched his head (`_search`, `_after_look`).
		_lost_chase = camp.leads.lost(camp.last_seen_at, self)
		return
	var toward := _flat(target - global_position)
	if toward.length() > 2.0:
		target += toward.normalized().cross(Vector3.UP) * FLANK * flank_side
	_go(target, chase_speed, delta, "run", chase_speed / run_natural, -1.0)


## Since 29 Nov 2026, after a shoo: seen lately (LOSE), last seen within the chase's range, after him again; last seen
## past it, he's got away in their sight, and they're angry; not seen lately, confused. Where he was last seen, not
## where he is: slipped out of range unseen, they're after him to where they saw him, and lose him there.
func _after_him() -> void:
	if not camp.seen_within(LOSE):
		_to_state(State.SEARCH)
	elif camp.in_camp(camp.last_seen_at, CHASE_OUT):
		_to_state(State.CHASE)
	else:
		_to_state(State.ANGRY)


## Angry (since 29 Nov 2026): he's got away past the chase's range, and they saw him go. Where they stopped, they
## stamp and shoo after him, facing where he was last seen, for ANGRY_TIME, a red anger mark over them (camp_input.gd);
## then back to their routines. Back within the range and in sight meanwhile, they're after him again.
func _angry(delta: float) -> void:
	if camp.let_be():
		_to_state(State.RETURN)
		return
	# The shoo again each time it's played through (`_play` restarts a one-shot that's run out), so they keep at it.
	_play("shoo")
	# Since 30 Nov 2026, at the chase's gate, out through it (`_angry_face`); since 14 Dec 2026 at its lip, out over the
	# drop.
	_face(_angry_face if _angry_face != Vector3.INF else camp.last_seen_at, delta)
	if camp.seen_within(0.5) and camp.in_camp(player.global_position, CHASE_OUT) and _t > SHOO_TIME:
		_to_state(State.CHASE)
	elif _t >= ANGRY_TIME:
		_to_state(State.RETURN)


## Setting the speaker back up (since 30 Nov 2026; after the author's "make the animation for it better", he lifts it):
## to it where it lies off its stump, beside it, so it lies across his front; lifts it (his `lift`: in his hands at
## LIFT_GRIP, up in them by LIFT_STAND); carries it to the stump (CARRY); and sets it down on it, playing his `lift` back:
## it leaves his hands at the lift's grip, on the stump where it stood, and the music's on. Then he stands up and goes
## back to his routine. Without the clips he bends for it, and to set it down. Till then he found the plug wherever it
## had got to, took it back to the speaker and pushed it in.
func _fix(delta: float) -> void:
	if eyes.seeing and not camp.let_be():
		_startle(true)
		return
	var task = _music_task
	if task == null or (not task.lying() and _fix_stage < 3):
		# Up already (or never down): back to his routine.
		_to_state(State.RETURN)
		return
	var lifts := _has(LIFT)
	match _fix_stage:
		0:
			var to: Vector3 = task.lift_spot(global_position)
			if _flat(to - global_position).length() > 0.12:
				_go(to, WALK * 1.2, delta, "walk", WALK * 1.2 / walk_natural, 0.12)
			else:
				_fix_stage = 1
				_fix_t = 0.0
		1:
			# He steps the last of the way to his place by it as he starts, so his hands meet it, as at the woodpile.
			if _fix_t < LIFT_GRIP:
				var off := _flat(task.lift_spot(global_position) - global_position)
				if off.length() > 0.02:
					velocity = off.normalized() * minf(0.8, off.length() / delta)
				_face(task.speaker_middle(), delta)
			if _fix_t == 0.0 and lifts:
				_play(LIFT, 1.0, 0.2)
			if not lifts:
				_play("bend", 1.0, 0.15)
			_fix_t += delta
			if not task.held_by(self) and _fix_t >= (LIFT_GRIP if lifts else FIX_BEND):
				task.take_up(self)
			if _fix_t >= (anim_length(LIFT) if lifts else FIX_BEND):
				_fix_stage = 2
				_fix_t = 0.0
		2:
			var to: Vector3 = task.set_spot(global_position)
			if _flat(to - global_position).length() > 0.12:
				_go(to, WALK, delta, CARRY if _has(CARRY) else "walk", WALK / walk_natural, 0.12)
			else:
				_fix_stage = 3
				_fix_t = 0.0
		3:
			_face(task.stump_at(), delta)
			if _fix_t == 0.0:
				if lifts and anim:
					anim.speed_scale = 1.0
					anim.play_backwards(LIFT, 0.2)
				task.setting_down(self)
			if not lifts:
				_play("bend", 1.0, 0.15)
			_fix_t += delta
			var length := anim_length(LIFT) if lifts else FIX_BEND
			if task.held_by(self) and _fix_t >= (length - LIFT_GRIP if lifts else FIX_BEND):
				task.put_back(self)
			if _fix_t >= length:
				_to_state(State.RETURN)


## Confused: he's got away, and they don't know where to. Standing where they are, they
## scratch their heads and look about (CONFUSED: the head turns, and since 8 Dec 2026 the
## shoulders a touch after it), with "?" over
## them (camp_input.gd), then go back. Their eyes look where the head does. Still wary:
## seeing him there sets them guarding (or her hiding) again, with no flinch.
## Called to look somewhere (call_out, `called`), they first walk to a spot round it, from
## the side they come from, and search there.
func _search(delta: float) -> void:
	if eyes.seeing and camp.in_camp(camp.last_seen_at) and not camp.let_be():
		camp.spot(self)
		_to_state(State.FLEE if role == "girl" else State.GUARD)
		return
	if _called_to != Vector3.INF and not _at_call:
		if _call_spot == Vector3.INF:
			var from := _flat(global_position - _called_to)
			var dir := from.normalized() if from.length() > 0.1 else -global_basis.z
			_call_spot = _clear_near(_called_to, dir, [CALL_NEAR, CALL_NEAR * 1.4], _called_to + dir * CALL_NEAR)
		if _flat(_call_spot - global_position).length() > 0.25:
			_go(_call_spot, WALK * 1.4, delta, "walk", WALK * 1.4 / walk_natural, 0.25)
			return
		_at_call = true
		# The search's time from getting there.
		_t = 0.0
	if _at_call:
		_face(_called_to, delta)
	_play(CONFUSED if anim and anim.has_animation(CONFUSED) else _stand(), 1.0, 0.3)
	eyes.rotation.y = PI + _head_turn()
	if _t > SEARCH_TIME:
		# Since 11 Dec 2026, after a lost chase: one look on the way back first (`_return`), where the map has it.
		var look: Vector3 = camp.leads.after_look(self) if _lost_chase else Vector3.INF
		_to_state(State.RETURN)
		_after_at = look


## Since 27 Nov 2026: where their head is now (its bone, in the world), `up` over it; standing height without a
## skeleton. For the thought of something lost over them (camp_input.gd), which follows the head as they bend.
func head_at(up := 0.0) -> Vector3:
	if _skeleton == null:
		_head_turn()
	if _skeleton == null or _head < 0:
		return global_position + Vector3.UP * (EYES.y + 0.25 + up)
	return (_skeleton.global_transform * _skeleton.get_bone_global_pose(_head)).origin + Vector3.UP * up


## How far their head's turned from straight ahead, about the vertical (radians, as
## rotation.y turns), from their skeleton's head bone; 0 without one.
## Since 12 Dec 2026, while the occupancy map's awake, the head as their clip has it on this physics tick
## (`_clip_head`), not as it was last drawn, so that what they see, and so what the map clears, doesn't hang on the
## frame rate (CHANGE-BRIEF.md, "How it's built"). Asleep, as before.
func _head_turn() -> float:
	if _skeleton == null:
		var skeletons := find_children("*", "Skeleton3D", true, false)
		if skeletons.is_empty():
			return 0.0
		_skeleton = skeletons[0]
		_head = _skeleton.find_bone("testa")
	if _head < 0:
		return 0.0
	var leads = camp.get("leads") if camp else null
	var pose := _clip_head() if leads and leads.awake else _skeleton.get_bone_global_pose(_head).basis
	var turned := (pose * _skeleton.get_bone_global_rest(_head).basis.inverse()).orthonormalized()
	var to_self := (global_transform.affine_inverse() * _skeleton.global_transform).basis.orthonormalized()
	# They face +Z.
	var ahead := to_self * (turned * (to_self.inverse() * Vector3.BACK))
	return atan2(ahead.x, ahead.z)


## Since 12 Dec 2026: their head bone's pose in the skeleton (its basis), as their clip has it `_clip_t` into it, read
## from the clip's own keys (`_head_turn`, while the occupancy map's awake): each bone from the skeleton's root to the
## head as the clip has it then, or as it rests where the clip has no track for it. The drawn head, as before, if the
## clip playing isn't the one `_play` started (their falls and getting up play their own).
func _clip_head() -> Basis:
	if anim == null or _clip == "" or anim.current_animation != _clip:
		return _skeleton.get_bone_global_pose(_head).basis
	var clip := anim.get_animation(_clip)
	if not _head_tracks.has(_clip):
		_head_tracks[_clip] = _tracks_of(clip)
	var tracks: PackedInt32Array = _head_tracks[_clip]
	var t := _clip_t
	if clip.length > 0.0:
		match clip.loop_mode:
			Animation.LOOP_LINEAR:
				t = fposmod(t, clip.length)
			Animation.LOOP_PINGPONG:
				t = pingpong(t, clip.length)
			_:
				t = minf(t, clip.length)
	var pose := Basis()
	for k in range(_head_chain.size() - 1, -1, -1):
		var rest := _skeleton.get_bone_rest(_head_chain[k]).basis
		var turn := rest.get_rotation_quaternion() if tracks[k * 2] < 0 \
			else clip.rotation_track_interpolate(tracks[k * 2], t)
		var size := rest.get_scale() if tracks[k * 2 + 1] < 0 else clip.scale_track_interpolate(tracks[k * 2 + 1], t)
		pose = pose * Basis(turn) * Basis.from_scale(size)
	return pose


## The head's bones, the head first (`_head_chain`, found once), and each one's rotation and scale track in `clip`, two
## to a bone, -1 for none.
func _tracks_of(clip: Animation) -> PackedInt32Array:
	if _head_chain.is_empty():
		var bone := _head
		while bone >= 0:
			_head_chain.append(bone)
			bone = _skeleton.get_bone_parent(bone)
	var to_skeleton := String(anim.get_node(anim.root_node).get_path_to(_skeleton))
	var tracks := PackedInt32Array()
	for bone in _head_chain:
		var path := NodePath("%s:%s" % [to_skeleton, _skeleton.get_bone_name(bone)])
		tracks.append(clip.find_track(path, Animation.TYPE_ROTATION_3D))
		tracks.append(clip.find_track(path, Animation.TYPE_SCALE_3D))
	return tracks


func _return(delta: float) -> void:
	if _t > 0.5 and camp.seen_within(0.3) and camp.in_camp(camp.last_seen_at) and not camp.let_be():
		# He's back while they're still wary: no flinch this time.
		if eyes.seeing:
			camp.spot(self)
		_to_state(State.FLEE if role == "girl" else State.GUARD)
		return
	if _after_at != Vector3.INF and _after_look(delta):
		return
	var spot := activity_spot()
	if _flat(spot - global_position).length() > ARRIVE:
		_go(spot, WALK, delta, "walk", WALK / walk_natural)
		return
	_to_state(State.WORK)


## Since 11 Dec 2026 (CHANGE-BRIEF.md, "Who's sent: one to a cell", S7): a man's one look on his way back after a lost
## chase, at `_after_at` (camp_leads.gd `after_look`). He walks to STOP_SHORT of it, as to a noise, taking AFTER_WALK at
## most, then looks about there facing it for AFTER_LOOK, as at a noise, and the map's told he's done (`looked_after`).
## True while it's under way; false once it's over, and he carries on back.
func _after_look(delta: float) -> bool:
	var to := _flat(_after_at - global_position)
	if _after_t < 0.0 and to.length() > STOP_SHORT + 0.2 and _t < AFTER_WALK:
		_go(_after_at - to.normalized() * STOP_SHORT, WALK * 1.1, delta, "walk", WALK * 1.1 / walk_natural, 0.2)
		return true
	if _after_t < 0.0:
		_after_t = 0.0
	_after_t += delta
	var toward := atan2(to.x, to.z) if to.length() > 0.1 else rotation.y
	if _has(LOOK_ABOUT):
		_play(LOOK_ABOUT, 1.0, 0.2)
		rotation.y = rotate_toward(rotation.y, toward, TURN * 0.5 * delta)
		eyes.rotation.y = PI + _head_turn()
	else:
		_play(_stand())
		rotation.y = rotate_toward(rotation.y, toward + deg_to_rad(LOOK_SWING) * sin(_after_t * 2.1), TURN * 0.5 * delta)
	if _after_t <= AFTER_LOOK:
		return true
	_after_at = Vector3.INF
	_after_t = -1.0
	eyes.rotation.y = PI
	camp.leads.looked_after(self)
	return false


func _to_state(to: State) -> void:
	# Down after his fall, he only gets up (`get_up`); getting up, he ends on his feet, on guard, or
	# goes after him (camp_finale.gd). Nothing else moves him on meanwhile.
	# Since 27 Nov 2026, up from his trip line (`trip_over`), they may be confused where they fell (SEARCH) too.
	var after_rise := [State.GUARD, State.PURSUE, State.SEARCH] if _rope_fall else [State.GUARD, State.PURSUE]
	# Since 29 Nov 2026, up from the keeper's box's fright, a man takes it away (STOW) and the girl flees.
	if _scare_fall:
		after_rise.append_array([State.STOW, State.FLEE])
	if state == State.FALLEN and to != State.RISE or state == State.RISE and to not in after_rise:
		return
	if state == State.FIX and to != State.FIX and _music_task:
		# Interrupted with the speaker in his hands (a fright): it's put down in front of him (camp_puzzles.gd).
		_music_task.let_go_of(self)
	if state == State.STOW and to != State.STOW and _stow_box:
		# Interrupted taking the keeper's box away (a fall over the trip line, the cake's chase): it's put down where
		# they are, and left for a man to come back for (camp_box.gd).
		_stow_box.let_go_of(self)
	_checking = false
	_sent = false
	_from_cake = false
	_walks = role == "guy"
	_peek = Vector3.INF
	_look_at = Vector3.INF
	_lost_chase = false
	_after_at = Vector3.INF
	_after_t = -1.0
	if state == State.CAKE and to != State.CAKE and _finale and _finale.carrying() and not _cake_fall:
		# Frightened with the cake in his hands: he puts it down on its table (camp_finale.gd). Over the rope with it, it
		# stays in his hands for his fall (since 7 Dec 2026).
		_finale.cake_on_table()
	if to == State.GUARD and state == State.STARTLED:
		_linger = 0.0
	if to == State.FLEE:
		_goal = _hiding_place()
	if to == State.WORK:
		# Calm: frights from before don't count.
		_fright_seen = camp.frightened
		_fright_at = INF
		_arrived = false
	if to == State.INVESTIGATE:
		_look_t = -1.0
	if to not in [State.STARTLED, State.FLEE, State.COWER, State.SEARCH] or (to == State.SEARCH and _at_call):
		# A call to look somewhere lasts through her fright and their search there, and no further.
		_called_to = Vector3.INF
		_call_spot = Vector3.INF
		_at_call = false
	if to != State.TEND:
		# Interrupted with a log: it's dropped back on the pile.
		_drop_log()
	if carrying and to != State.TAKE and to != State.FIX:
		# Interrupted with something in hand (a fright while putting the plug back): put it down.
		var item := carrying
		_let_go()
		camp.put_down(item, global_position + global_basis.z * 0.4)
	# Their eyes look straight ahead again (confused, they follow the head: `_search`).
	eyes.rotation.y = PI
	# Since 27 Nov 2026 looking for something (LOOK) comes with a "huh?" too, as its thought comes up (camp_input.gd).
	if (to in PUZZLED or to == State.LOOK) and state not in PUZZLED and state != State.LOOK:
		_say_huh()
	if to != State.LOOK:
		missing = ""
	if to != State.ANGRY:
		_angry_face = Vector3.INF
	state = to
	_t = 0.0
	state_changed.emit(to)


## "Huh?" (HUH_SOUND), a moment after the "?" comes up, if it's still up then; not within HUH_AGAIN
## of the last. Since 24 Nov 2026 only one of them says it when several wonder at once (the author:
## "one hhuh sound is fine ven if multiple npcs see u"): whoever's comes first, and nobody else within
## HUH_TOGETHER of it (campsite.gd `huh_at`). Presentation only: it changes nothing they do.
func _say_huh() -> void:
	if _huh_sfx == null or camp.clock - _huh_at < HUH_AGAIN:
		return
	_huh_at = camp.clock
	get_tree().create_timer(_huh_rng.randf_range(HUH_DELAY.x, HUH_DELAY.y), false).timeout.connect(func() -> void:
		if is_inside_tree() and (state in PUZZLED or state == State.LOOK) and camp.clock - camp.huh_at >= HUH_TOGETHER:
			camp.huh_at = camp.clock
			_huh_sfx.play()
			sound_started.emit("SFX-HUH"))


## Takes `item` in their right hand.
func _hold(item: Node3D) -> void:
	if _hand == null:
		var skeletons := find_children("*", "Skeleton3D", true, false)
		if skeletons.is_empty():
			return
		_hand = BoneAttachment3D.new()
		_hand.bone_name = "mano_L"
		skeletons[0].add_child(_hand)
	camp.lift(item)
	item.reparent(_hand, false)
	item.transform = Transform3D(Basis(), hand_grip)
	carrying = item


## Lets go of what they hold (the camp puts it where it belongs).
func _let_go() -> void:
	carrying = null


## Behind her protector, away from the raccoon, if he's near and standing his ground;
## otherwise a few steps away from the raccoon. Wherever there's room to stand.
func _hiding_place() -> Vector3:
	var threat: Vector3 = _threat()
	if protector and protector.state in [State.STARTLED, State.GUARD] \
			and _flat(protector.global_position - global_position).length() < 6.0:
		var p: Vector3 = protector.global_position
		var away := _flat(p - threat)
		if away.length() > 0.1:
			return _clear_near(p, away.normalized(), [HIDE_BEHIND, HIDE_BEHIND * 1.5], global_position)
	var off := _flat(global_position - threat)
	if off.length() < 0.1:
		off = -global_basis.z
	return _clear_near(global_position, off.normalized(), [2.5, 1.5], global_position)


## The first spot with room to stand `far` metres from `from` along `dir`, or turned a
## little either side of it; `otherwise` if there's none.
func _clear_near(from: Vector3, dir: Vector3, far: Array, otherwise: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	var probe := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.32
	probe.shape = ball
	probe.exclude = [get_rid(), player.get_rid()]
	for turn: float in [0.0, 30.0, -30.0, 60.0, -60.0, 90.0, -90.0, 120.0, -120.0]:
		for d: float in far:
			var at := from + dir.rotated(Vector3.UP, deg_to_rad(turn)) * d
			probe.transform = Transform3D(Basis(), at + Vector3.UP * 0.7)
			if space.intersect_shape(probe, 1).is_empty():
				return at
	return otherwise


## True once he's been out of sight `calm` seconds, or out of the camp a while.
func _gone(calm: float) -> bool:
	return not camp.seen_within(calm) or _away > AWAY


## What they do standing about: `idle` once they have it; till then the men stand
## guard and the girl, always scared, hugs herself.
func _stand() -> String:
	if anim and anim.has_animation("idle"):
		return "idle"
	return "cower" if role == "girl" else "guard"


## Heads for `to` at `speed`, round whatever's in the way, playing `clip` at `rate`,
## facing the way they go. Since 8 Dec 2026 (GO_UP and the rest) they speed up from standing,
## turn before they step, and come into `arrive` from `to` (where the caller has them there) at
## GO_SETTLE of their speed; with `arrive` below 0 (chasing him) they don't slow for it.
func _go(to: Vector3, speed: float, delta: float, clip: String, rate: float, arrive := ARRIVE) -> void:
	var left := _flat(to - global_position).length()
	if left < 0.05:
		return
	# The way there, worked out again when where they're going moves, or now and then.
	_path_age += delta
	if _flat(to - _path_to).length() > 0.3 or _path_age > 0.5:
		_path = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, to, true)
		_path_to = to
		_path_i = 0
		_path_age = 0.0
	# Its points are on the walkways, a little above the ground: they're reached on the ground.
	while _path_i < _path.size() and _flat(_path[_path_i] - global_position).length() < 0.35:
		_path_i += 1
	var next: Vector3 = to if _path_i >= _path.size() else _path[_path_i]
	# Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone"): at the chase's run's stone, on their way across it,
	# they're stuck there, then climb over it (`_stone_tick`).
	var lane = camp.forest.lane if camp and camp.get("forest") else null
	var here := Vector2(global_position.x, global_position.z)
	if lane and here.distance_squared_to(lane.gap_at) < 9.0 and lane.at_stone(here, Vector2(to.x, to.z)):
		_stone_t = 0.0
		_climb_t = -1.0
		_climb_to = lane.over_stone(here)
		velocity = Vector3.ZERO
		_speed_now = 0.0
		_play("shoo")
		return
	var d := _flat(next - global_position)
	if d.length() < 0.01:
		return
	var dir := d.normalized()
	if _side != 0.0:
		dir = (dir + dir.cross(Vector3.UP) * _side).normalized()
	var want := atan2(dir.x, dir.z)
	rotation.y = rotate_toward(rotation.y, want, GO_TURN * delta)
	var off := angle_difference(rotation.y, want)
	var step := rotation.y + clampf(off, -GO_CRAB, GO_CRAB)
	var top := speed * clampf((GO_PIVOT - absf(off)) / (GO_PIVOT - GO_CRAB), 0.0, 1.0)
	if arrive >= 0.0:
		var settle := GO_SETTLE * speed
		top = minf(top, sqrt(settle * settle + 2.0 * speed / GO_DOWN * maxf(left - arrive, 0.0)))
	_speed_now = move_toward(_speed_now, top, speed / (GO_UP if top > _speed_now else GO_DOWN) * delta)
	_went = true
	velocity = Vector3(sin(step), 0.0, cos(step)) * minf(_speed_now, left / delta)
	_play(clip, rate * maxf(_speed_now / speed, GO_CLIP))


## Since 16 Dec 2026 (CHANGE-BRIEF.md, "the men climb the stone, and he rolls down to the road"; the author: "Maybe
## they're stuck there, and then they try to jump over it and take a little bit of more time"): at the chase's run's
## stone, on their way across it (`_go`, chase_lane.gd `at_stone`), they're stuck, stamping at it in `shoo` for STUCK,
## facing where they're going. Then they climb over it, along an arc over the slab for CLIMB, their root CLIMB_UP
## over the floor at its top: heavily, since 16 Dec 2026 ("Slower over"), heaving up onto it (CLIMB_RISE of the
## climb), over it, and dropping down past it, their way along it eased in and out. The men's own `climb` (since
## 16 Dec 2026, "Sit and swing over": tools/blender/animate_chubby.py climb_keys) has them put their hands on it, hop
## up to sit on it, swing their legs over and drop down, placed on the stone for that arc, played to last CLIMB; one
## without it (the girl) is bent over in `bend`. The stone's gap and the run's walls (the gap's layer and the water's) out of
## their mask till they land past it (chase_lane.gd `over_stone`); the lip's edge and the rest stay in it. True while it
## has them: whatever they were doing waits till they're over.
func _stone_tick(delta: float) -> bool:
	_climb_lift = 0.0
	if _stone_t < 0.0:
		return false
	velocity = Vector3.ZERO
	_speed_now = 0.0
	var across := _climb_to - (_climb_from if _climb_t >= 0.0 else Vector2(global_position.x, global_position.z))
	if _climb_t < 0.0:
		_stone_t += delta
		_play("shoo")
		_face(Vector3(_climb_to.x, global_position.y, _climb_to.y), delta)
		if _stone_t >= STUCK:
			_climb_t = 0.0
			_climb_from = Vector2(global_position.x, global_position.z)
			_climb_mask = collision_mask
			collision_mask &= ~(Player.GAP_LAYER | Player.WATER_LAYER)
		return true
	_climb_t += delta
	var u := minf(_climb_t / CLIMB, 1.0)
	var at := _climb_from.lerp(_climb_to, smoothstep(CLIMB_RISE * 0.5, 1.0 - CLIMB_RISE * 0.5, u))
	global_position.x = at.x
	global_position.z = at.y
	_climb_lift = CLIMB_UP * smoothstep(0.0, CLIMB_RISE, u) * (1.0 - smoothstep(1.0 - CLIMB_RISE, 1.0, u))
	if across.length() > 0.01:
		rotation.y = atan2(across.x, across.y)
	if anim and anim.has_animation("climb"):
		_play("climb", anim.get_animation("climb").length / CLIMB)
	else:
		_play("bend")
	if u >= 1.0:
		_stone_t = -1.0
		_climb_t = -1.0
		_climb_lift = 0.0
		collision_mask = _climb_mask
		# Their way on, worked out again from where they've landed.
		_path_age = INF
	return true


## True while they're stuck at the chase's run's stone or climbing over it (`_stone_tick`), for the tests.
func at_the_stone() -> bool:
	return _stone_t >= 0.0


## True while they're climbing over the stone, past being stuck at it.
func climbing_stone() -> bool:
	return _climb_t >= 0.0


func _face(point: Vector3, delta: float) -> void:
	var d := _flat(point - global_position)
	if d.length() > 0.05:
		rotation.y = rotate_toward(rotation.y, atan2(d.x, d.z), TURN * delta)


func _play(clip: String, rate := 1.0, blend := 0.25) -> void:
	if anim == null or not anim.has_animation(clip):
		return
	# Falling and getting up play their own one-shots (`_fall`, `get_up`), held to the end.
	if state in [State.FALLEN, State.RISE]:
		return
	if anim.current_animation != clip:
		anim.play(clip, blend)
		_clip = clip
		_clip_t = anim.current_animation_position
	anim.speed_scale = rate


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)

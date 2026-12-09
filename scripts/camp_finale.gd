extends Node3D
## The cake, and how level 1 ends at the camp. Asked for on 23 Nov 2026, the author: "after some time
## maybe the fat guy can like go in the tent, maybe bring out a cake ... put it on the table, and he's
## like standing alongside the cake, and then we come up and tie his lace, something of that sort of a
## task, and then eventually when he walks away, he falls, and the cake falls on him, and the beanie sort
## of slips out, and we will grab it. As soon as we grab the [red] beanie ... we'll start a cutscene ...
## a quick like 10 seconds or 20 seconds cutscene, and then eventually we'll start a chase that will lead
## on to a new location". The beats are the author's; where things stand, how long each beat takes and
## the words are Claude Code's (CHANGE-BRIEF.md, the revision of that day).
## Since 7 Dec 2026 it's the girl's birthday, and you set the trap (CHANGE-BRIEF.md, "the rope across his way trips him
## with the cake, and the beanie's taken on its own"; the author: "something we do beforehand that will eventually have
## an impact rather than tying his lace", then "The rope across his way", and for the beanie, "it needs to happen
## naturally ... us grabbing it on its own and starting the sequence of running away"):
##   1. The cake out: once every one of the camp's tasks is done (since 9 Dec 2026, camp_tasks.gd `camp_count`; the
##      author: "make sure all these tasks are finished for the final task ie. birthday cake to initiate"; till then
##      CAKE_OUT_AFTER, three; the tutorial's marshmallows count), and Happy Birthday takes over the camp's music
##      (main.gd `birthday_music`; the author: "also when it intiates the happy birthday music starts"); then
##      FETCH_AFTER seconds later, the next time he's at his routine, the camper goes into his tent for it under a
##      thought of it (camp_person.gd CAKE): bent in at its door, then out with it in both hands (his `carry` clip) to
##      the picnic table's north end (campsite.gd PICNIC_AT, CAKE_ON), where he sets it down, unlit. Then he paces out
##      his surprise: over to the girl's chair, wherever it stands (camp_chair.gd), and looks it over, then back to his
##      routine. The cake waits there, and its task goes on the list (CAKE_TASK, a key task: its hint shows at the
##      bottom of the screen).
##   2. The rope across his way: his way is the campers' walkways' path from his place off the picnic table's end to
##      his place in front of her chair (`his_way`). The crate's rope (camp_trip.gd) tied across it (`across_his_way`)
##      ticks the task; while its coil's in the raccoon's mouth, his way shows on the ground as a line of footprints
##      (`_steps`). Sprung by someone else first, or untied, the task's back on the list, quietly (camp_tasks.gd `undo`).
##   3. The rope brings out the cake: the next time he's at his routine, he lights its candles at the picnic table and
##      calls them. They come to her chair (`_gather_others`): she sits, the men either side of where he'll stand.
##      Once they're all there (or after GATHER_WAIT), he picks it up and carries it to her (camp_person.gd
##      `carrying_to_her`), and they sing as he comes, their eyes on the candles (camp_person.gd SONG_SIGHT).
##   4. The fall: crossing the rope, he goes over forward (camp_trip.gd, camp_person.gd `trip_over`, his `stumble`). The
##      cake flies out of his hands as he lurches (STUMBLE_LETS_GO), lands on the ground ahead of him (STUMBLE_CAKE_DOWN)
##      and he goes down face first into it (STUMBLE_FACE): it's on his face, its candles out. His red beanie flies off
##      ahead of him, tumbling. The men come round him; the girl stays in her chair.
##   5. The beanie: the raccoon goes for it on his own (player.gd `fetch`), the keys held, the camp holding still round
##      the camper (campsite.gd `finale_hold`), and takes it in his jaws. With it in his mouth the chase starts:
##      "RUN!", and the keys are his. The camper gets up (his `stumble_up`), bare-headed, the cake sliding off his face,
##      and goes after him; the other two men stamp at him (MEN_STAMP), then go after him; the girl takes fright.
##      (Till 7 Dec 2026 E took it, as he lay there: 24 Nov 2026, the author: "for the cake sequence just start the
##      chase sequence u do the benie swap and start the run"; before that a 10 s cutscene came first.)
##   6. A miss: the rope gone before he gets to it, he holds the cake out to her (his `present` clip), they sing for
##      SONG_TIME, and she blows the candles out; he takes it back to the picnic table, and they go back to their
##      routines. Tied across his way again, the rope brings him back for it.
##   7. Get away with it: the camper and the two men chase him
##      out of the camp and on through the forest (camp_person.gd PURSUE), never giving up; caught, he's
##      shooed, drops the beanie and leaps away, as in the camp. The moth flies ahead of him, leading the
##      way (props/moths.gd `guide_along`) toward a warm glow at the forest's north-east edge (EXIT), the
##      way to the new location; since 30 Nov 2026 down a fenced lane (chase_lane.gd) from the camp's east edge,
##      over the east footbridge, and under a broken board the men can't get under, round by a gate.
##      Since 30 Nov 2026 (the highway's phase 1) the lane ends at a farm gate in the forest's east hedge, open
##      for the chase (chase_lane.gd `open_gate`). Through it with the beanie, the chase is over (AWAY): the men
##      stop at the gate, angry, and the camper slams it behind him (camp_person.gd GATE), so there's no going
##      back. Back through before it's slammed, the chase is on again. On across the bare ground past it
##      (AWAY_PAST), the screen fades to "To be continued", and the game goes back to the title. Till then
##      that came at the lane's end. The new location isn't built yet.
## Earlier on 7 Dec 2026 (CHANGE-BRIEF.md, "the cake waits on the picnic table, and his laces are tied while they sing to
## her"), the fifth task brought the song (UNLOCK_AFTER), his laces were tied at her heels as they sang (LACE_TIME), and
## at the song's end he went over backwards (his `trip`); a song missed came again 40 s later (AGAIN_AFTER).
## It's game code: the task, the trap, the fall, the beanie and the chase. It writes no animation: the
## camper's clips are camp_person.gd's to play; the cake and the beanie are moved here, in code, as props.

const CampPerson := preload("res://scripts/camp_person.gd")
const Campsite := preload("res://scripts/campsite.gd")
const CampTrip := preload("res://scripts/camp_trip.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")
const S := CampPerson.State

enum Phase { WAIT, READY, FETCHING, OUT, LIGHTING, SONG, DOWN, CHASE, AWAY, DONE }

## The camp's tasks done before the cake comes out onto the picnic table (since 7 Dec 2026: the author, "after a
## couple of tasks"), and how long after (s) the camper goes for it. Since 9 Dec 2026 it's all of them
## (`_check_unlock`); CAKE_OUT_AFTER is kept, unused.
const CAKE_OUT_AFTER := 3
const FETCH_AFTER := 6.0
## Where things are, from the fire (x, z): in front of his tent's door (campsite.gd CAMPER_TENT, its front facing
## west). Since 7 Dec 2026 the cake waits on the picnic table (campsite.gd PICNIC_AT, its length running north and
## south, the cooler on its south end): CAKE_ON along it from its middle, north, and the camper stands STAND_OUT
## from its middle, off its north end, facing south to the cake. (Till then a folding table of his own stood at
## (11.62, -0.6), out behind his tent: the author, "so far away ... It needs to be in the camp only".)
const DOOR_AT := Vector2(6.7, -0.6)
const CAKE_ON := 1.35
const STAND_OUT := 2.0
## The song, at the girl's chair (camp_chair.gd): the camper stands PRESENT_OUT in front of its middle, facing it,
## and the men either side of him (MEN_SIDE) and a step back (MEN_BACK), facing it. How long they wait for everyone
## before he carries it to her anyway, and how long they sing at her chair on a miss (s).
const PRESENT_OUT := 1.0
const MEN_SIDE := 0.75
const MEN_BACK := 0.55
const GATHER_WAIT := 20.0
const SONG_TIME := 25.0
## The rope across his way (since 7 Dec 2026): it counts where it crosses his way no nearer than WAY_CLEAR (m) to the
## way's either end (he stops short of his places by a little), and no nearer than camp_trip.gd END_CLEAR to a knot
## (it trips nobody there). His way's worked out again this often (s), and whenever her chair's moved.
const WAY_CLEAR := 0.6
const WAY_AGAIN := 1.0
## His footprints along it: one every STEP_EVERY (m), either side of it by STEP_SIDE (m), and their size (m).
const STEP_EVERY := 0.42
const STEP_SIDE := 0.1
const STEP_SIZE := Vector2(0.09, 0.2)
const STEP_COLOR := Color(0.95, 0.9, 0.78, 0.4)
## His stumble clip (tools/blender/animate_chubby.py `stumble_clip`), at its 25 fps: the cake leaves his hands as he
## lurches, lands on the ground ahead of him, and his face goes down into it (read back in Godot on 7 Dec 2026: his
## face at its lowest, 4 mm off the ground, on frames 16 and 17). (Till 7 Dec 2026, his laces tied, he went over
## backwards in his trip, TRIP_LETS_GO 5/25 and TRIP_LANDS 26/25.)
const STUMBLE_LETS_GO := 5.0 / 25.0
const STUMBLE_CAKE_DOWN := 14.0 / 25.0
const STUMBLE_FACE := 16.0 / 25.0
## Where the cake goes, from animate_chubby.py `cake_points`: held, in his chest bone's (schiena's) space;
## on his face, in his head bone's (testa's) space. Since 7 Dec 2026 where it lands on the ground ahead of him, in his
## own space: where its board is, on his face, as his face is lowest in his stumble (read back in Godot that day).
const CAKE_HELD := Vector3(0.0003, -0.0143, 0.3398)
const CAKE_ON_FACE := Vector3(0.0043, 0.0915, 0.1703)
const CAKE_ON_GROUND := Vector3(0.0, 0.0, 1.49)
## The cake on his face, squashed (x, its height, z), and how far it tips over in the air (rad).
const SPLAT := Vector3(1.1, 0.75, 1.1)
const CAKE_TUMBLE := 0.6
## The loose beanie: how it flies off his head as his face hits the ground (since 7 Dec 2026, m/s, ahead and up), and
## how fast it tumbles (rad/s). It lands about 2 m on.
const BEANIE_AHEAD := 2.6
const BEANIE_UP := 2.4
const BEANIE_SPIN := 7.0
## Round him, fallen: the men stand either side of him (ROUND_SIDE, m) by his middle (ROUND_ALONG ahead of his feet).
const ROUND_SIDE := 0.95
const ROUND_ALONG := 0.8
## The chase's start, from the grab (s): the cake slides off the camper's face as he pushes himself up; once he's up,
## he stamps for CAMPER_STAMP, then runs; the other men stamp for MEN_STAMP (each his own), then run, so
## the raccoon gets a head start.
const CAKE_OFF_AFTER := 0.6
const CAMPER_STAMP := 0.3
const MEN_STAMP := Vector2(1.0, 1.3)
## The chase: the forest's north-east edge it ends at (EXIT), and how near it counts as there (m). Since 30 Nov 2026
## it's the end of the chase's fenced lane (chase_lane.gd END, its gateway), and the moth leads him down the lane's
## middle (`way_from`), through the broken board's gap; it led along five points through open forest
## (54, 2), (60, -4), (64, -14), (68, -24) and EXIT before.
const EXIT := ChaseLane.END
const EXIT_REACH := 3.0
## Since 30 Nov 2026 (the highway's phase 1, for now, till the highway's built there): how far past the lane's gate,
## out across the bare ground beyond the forest's hedge, "To be continued" comes (m).
const AWAY_PAST := 22.0
## The fade to the end, and how long "To be continued" holds (s).
const FADE_TIME := 1.2
const END_HOLD := 3.0
## The cake's task (since 7 Dec 2026), a key task on the list (camp_tasks.gd `add_finale`) once the cake's out: its name
## 4 to 7 words, its hint 5 at most.
const CAKE_TASK := {"id": "cake", "text": "Give the birthday cake a crash landing", "hint": "Rope across his path."}
## The tasks the cake had before, each a key task in turn; since 30 Nov 2026 they aren't put on the list (the author:
## "no need to specifically mention" them), and since 7 Dec 2026 there are no laces and no E for the beanie: what they
## were is kept here. (Their names since 27 Nov 2026, 4 to 7 words, as camp_tasks.gd's: they were Tie his laces, Swipe
## his red beanie and Get away with it.)
const LACES_TASK := {"id": "laces", "text": "Tie the camper's laces together", "hint": "Sneak behind him, hold E."}
const BEANIE_TASK := {"id": "beanie", "text": "Swipe the camper's red beanie", "hint": "Grab it, quick!"}
const GETAWAY_TASK := {"id": "getaway", "text": "Get away with the red beanie", "hint": "Follow the moth, run!"}

const WOOD := Color("8a6a48")
const WOOD_DARK := Color("5e4630")
const BOARD := Color("e8e2d6")
const SPONGE := Color("c98a52")
const FROSTING := Color("f4e9df")
const CHERRY := Color("b0222e")
const CANDLE := Color("6fa6d6")
const FLAME := Color("ffc56a")
const GLOW := Color(1.0, 0.72, 0.42)
const GRAVITY := Vector3(0.0, -9.8, 0.0)

var level: Node
var camp
var tasks
var player
var moths: Node

var phase := Phase.WAIT
var cake: Node3D
var beanie: RigidBody3D

var _camper: CampPerson
var _worn: MeshInstance3D
var _head: BoneAttachment3D
var _chest: BoneAttachment3D
var _t := 0.0
var _fell_at := -1.0
var _tossed := false
var _cake_down := false
var _toss_from := Vector3.ZERO
var _toss_to := Vector3.ZERO
var _toss_v := Vector3.ZERO
var _toss_t := 0.0
var _toss_flight := 0.0
var _toss_turn := Quaternion.IDENTITY
var _toss_scale := Vector3.ONE
var _landed := false
var _cake_off := false
var _carrying := false
## The song: whether he's called them (the candles lit), how long since, and since they started singing at her chair on
## a miss (s); whether they're singing; and who came for it.
var _called := false
var _gather_t := 0.0
var _song_t := 0.0
var _singing := false
var _came: Array = []
## His way (since 7 Dec 2026): the path, the place in front of her chair it was worked out for, and how old it is (s).
var _way := PackedVector3Array()
var _way_for := Vector3.INF
var _way_age := INF
var _steps: MultiMeshInstance3D
var _steps_for := PackedVector3Array()
## Where each footprint is (headless, a MultiMesh's instances read back as nothing: 7 Dec 2026).
var _marks: Array[Transform3D] = []
var _flames: Array[Node3D] = []
var _fade: ColorRect
var _card: Label


func _ready() -> void:
	_camper = camp.camper
	_camper.fell.connect(_on_fell)
	for node in _camper.find_children("*", "MeshInstance3D", true, false):
		if "Beanie" in String(node.name):
			_worn = node
	var skeletons := _camper.find_children("*", "Skeleton3D", true, false)
	if not skeletons.is_empty():
		_head = BoneAttachment3D.new()
		_head.bone_name = "testa"
		skeletons[0].add_child(_head)
		_chest = BoneAttachment3D.new()
		_chest.bone_name = "schiena"
		skeletons[0].add_child(_chest)
	_build_cake()
	cake.visible = false
	light_candles(0.0)
	_build_steps()
	_build_overlay()
	# The way out, toward the new location: a warm glow through the trees past the forest's edge.
	var glow := OmniLight3D.new()
	glow.light_color = GLOW
	glow.light_energy = 2.2
	glow.omni_range = 10.0
	glow.position = Vector3(EXIT.x + 4.5, 2.0, EXIT.y - 1.5)
	add_child(glow)
	tasks.ticked.connect(func(_id: String) -> void: _check_unlock())
	_check_unlock()


## The world point `at` (from the fire) on the ground.
static func spot(at: Vector2) -> Vector3:
	return Vector3(Campsite.FIRE.x + at.x, 0.0, Campsite.FIRE.y + at.y)


# --- For the camper (camp_person.gd CAKE) ------------------------------------------------------------

## Where he stands at his tent's door, and the door he faces.
func door_spot() -> Vector3:
	return spot(DOOR_AT)


func door_at() -> Vector3:
	return spot(DOOR_AT + Vector2(1.0, 0.0))


## Where he stands at the picnic table's north end, and where the cake stands on it, which he faces.
func stand_spot() -> Vector3:
	return _on_picnic(STAND_OUT, 0.0)


func table_at() -> Vector3:
	return _on_picnic(CAKE_ON, 0.0)


## A point `along` the picnic table's length from its middle, north (its local +X), `up` high.
func _on_picnic(along: float, up: float) -> Vector3:
	var middle: Vector2 = Campsite.PICNIC_AT[0]
	var length := Basis(Vector3.UP, deg_to_rad(Campsite.PICNIC_AT[1])) * Vector3.RIGHT
	return Vector3(middle.x, up, middle.y) + Vector3(length.x, 0.0, length.z) * along


## Where he stands at the girl's chair holding the cake out to her (PRESENT_OUT in front of it), and the chair's middle,
## which he faces.
func present_spot() -> Vector3:
	return _chair_middle() + _chair_way() * PRESENT_OUT


func present_face() -> Vector3:
	return _chair_middle()


## Where the `i`th man stands for the song: either side of the camper and a step back, facing her chair.
func man_spot(i: int) -> Vector3:
	var way := _chair_way()
	var side := Vector3(-way.z, 0.0, way.x) * (MEN_SIDE if i % 2 == 0 else -MEN_SIDE)
	return present_spot() + way * MEN_BACK + side


func _chair_middle() -> Vector3:
	var chair = camp.chair
	var at: Vector3 = chair.middle() if chair and chair.has_method("middle") else spot(Vector2(0.3, -4.7))
	return Vector3(at.x, 0.0, at.z)


## The way her chair faces (she sits facing it): a person faces their +Z, at its sit_yaw.
func _chair_way() -> Vector3:
	var chair = camp.chair
	var yaw: float = chair.sit_yaw() if chair and chair.has_method("sit_yaw") else 0.0
	return Vector3(sin(yaw), 0.0, cos(yaw))


## Out of the tent, the cake in both his hands (on his chest bone, at CAKE_HELD).
func cake_in_hands(_who) -> void:
	if _chest == null:
		return
	cake.reparent(_chest, false)
	cake.transform = Transform3D(Basis(), CAKE_HELD)
	cake.visible = true
	_carrying = true


## Set down on the picnic table (or put down there in a hurry, frightened on the way), its candles out.
func cake_on_table() -> void:
	if cake.get_parent() != self:
		cake.reparent(self, false)
	cake.global_transform = Transform3D(Basis(), table_at() + Vector3.UP * Campsite.PICNIC_TOP)
	cake.visible = true
	_carrying = false
	light_candles(0.0)
	if phase == Phase.FETCHING:
		_out()


## True while the cake's in his hands.
func carrying() -> bool:
	return _carrying


## Lights its candles one by one as he bends over it (camp_person.gd CAKE, `share` of the way through), or puts them
## out (0); its little light with the last.
func light_candles(share: float) -> void:
	var candles := _flames.size() - 1
	for i in _flames.size():
		var lit := share >= (float(i) + 1.0) / float(candles) - 0.001 if i < candles else share >= 1.0
		_flames[i].visible = lit and share > 0.0


# --- His way, and the rope across it (since 7 Dec 2026) ------------------------------------------------

## His way to her with the cake: the campers' walkways' path from his place off the picnic table's end to his place
## in front of her chair, worked out again every WAY_AGAIN, and at once when her chair's been moved.
func his_way() -> PackedVector3Array:
	var to := present_spot()
	if _way_age >= WAY_AGAIN or to.distance_to(_way_for) > 0.05 or _way.size() < 2:
		_way = NavigationServer3D.map_get_path(get_world_3d().navigation_map, stand_spot(), to, true)
		_way_for = to
		_way_age = 0.0
	return _way


## True while the crate's rope is tied across his way (camp_trip.gd `line`): it crosses the path no nearer than
## WAY_CLEAR to either end of it, and no nearer than END_CLEAR to a knot.
func across_his_way() -> bool:
	var trip = camp.get("trip")
	var rope: PackedVector2Array = trip.line() if trip else PackedVector2Array()
	if rope.size() < 2:
		return false
	var way := his_way()
	var total := 0.0
	for i in way.size() - 1:
		total += _flat2(way[i]).distance_to(_flat2(way[i + 1]))
	var along := 0.0
	for i in way.size() - 1:
		var a := _flat2(way[i])
		var b := _flat2(way[i + 1])
		var hit = Geometry2D.segment_intersects_segment(a, b, rope[0], rope[1])
		if hit != null:
			var h: Vector2 = hit
			var at := along + a.distance_to(h)
			if h.distance_to(rope[0]) >= CampTrip.END_CLEAR and h.distance_to(rope[1]) >= CampTrip.END_CLEAR \
					and at >= WAY_CLEAR and total - at >= WAY_CLEAR:
				return true
		along += a.distance_to(b)
	return false


func _flat2(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


## The task follows the rope: ticked while it's across his way (with its coin and its scrap), and back on the list,
## quietly, if it isn't (sprung by someone else, or untied).
func _follow_rope() -> void:
	if across_his_way():
		tasks.done(CAKE_TASK.id)
	elif tasks.is_done(CAKE_TASK.id):
		tasks.undo(CAKE_TASK.id)


## His footprints along his way, while the rope's coil is in the raccoon's mouth and the cake waits (presentation).
func _show_steps() -> void:
	var trip = camp.get("trip")
	var want: bool = phase == Phase.OUT and trip != null and player != null and trip.coil != null \
		and player.held == trip.coil
	_steps.visible = want
	if not want:
		return
	var way := his_way()
	if way == _steps_for:
		return
	_steps_for = way
	var marks: Array[Transform3D] = []
	_marks = marks
	var left := true
	var walked := STEP_EVERY * 0.5
	for i in way.size() - 1:
		var a := Vector3(way[i].x, 0.0, way[i].z)
		var b := Vector3(way[i + 1].x, 0.0, way[i + 1].z)
		var gap := a.distance_to(b)
		if gap < 1e-3:
			continue
		var dir := (b - a) / gap
		var side := Vector3(-dir.z, 0.0, dir.x)
		while walked <= gap:
			var at := a + dir * walked + side * (STEP_SIDE if left else -STEP_SIDE) + Vector3.UP * 0.012
			marks.append(Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.z)), at))
			left = not left
			walked += STEP_EVERY
		walked -= gap
	_steps.multimesh.instance_count = marks.size()
	for i in marks.size():
		_steps.multimesh.set_instance_transform(i, marks[i])


# --- Each tick ---------------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		if player == null:
			return
	_t += delta
	_way_age += delta
	match phase:
		Phase.READY:
			if _t >= FETCH_AFTER and _camper.fetch_cake(self):
				phase = Phase.FETCHING
		Phase.FETCHING:
			# Frightened before he had it in his hands: he goes for it again, once he's back at his routine.
			if _camper.state != S.CAKE:
				phase = Phase.READY
				_t = 0.0
		Phase.OUT:
			_follow_rope()
			# Across his way: he goes to light the cake, the next time he's at his routine.
			if tasks.is_done(CAKE_TASK.id) and _camper.bring_cake(self):
				phase = Phase.LIGHTING
				_called = false
				_singing = false
		Phase.LIGHTING:
			_follow_rope()
			_lighting(delta)
		Phase.SONG:
			_song(delta)
		Phase.DOWN:
			_fallen(delta)
		Phase.CHASE:
			_chase()
		Phase.AWAY:
			_away_tick()
	_show_steps()
	_gather_others()


## The cake lit, he calls them, and once they're all at her chair (or after GATHER_WAIT) he carries it to her as they
## sing. Across his way, the rope trips him (`_on_fell`); at her chair, it's a miss (`_song`). Frightened on the way, or
## one who came taking fright, it's off (`_missed`).
func _lighting(delta: float) -> void:
	if _camper.state != S.CAKE:
		# Frightened on his way: the cake's back on the picnic table, unlit (camp_person.gd `_to_state`).
		_missed()
		return
	if _camper.presenting():
		# At her chair with it: the rope wasn't across his way. They sing to her anyway.
		phase = Phase.SONG
		_song_t = 0.0
		return
	if _camper.lit_waiting():
		if not _called:
			_called = true
			_gather_t = 0.0
		_gather_t += delta
		var all_there := true
		for person: CampPerson in camp.people:
			if person != _camper and not person.gathered():
				all_there = false
		if all_there or _gather_t >= GATHER_WAIT:
			_singing = true
			_came.clear()
			for person: CampPerson in camp.people:
				if person != _camper and person.gathered():
					_came.append(person)
			_camper.go_on()
	elif _singing:
		for person: CampPerson in _came:
			if person.state != S.GATHER:
				_missed()
				return


## A miss (since 7 Dec 2026): he's at her chair holding the cake out, and they sing to her for SONG_TIME; then she blows
## the candles out and he takes it back. A fright breaks it off the same way.
func _song(delta: float) -> void:
	if _camper.state != S.CAKE:
		_missed()
		return
	for person: CampPerson in _came:
		if person.state != S.GATHER:
			_missed()
			return
	_song_t += delta
	if _song_t >= SONG_TIME:
		_missed()


## True while they're singing to her: from his picking the lit cake up, as he carries it to her, and at her chair.
func singing() -> bool:
	return _singing and phase in [Phase.LIGHTING, Phase.SONG]


## The song missed, or broken off: the candles out (she blows them out), the cake back to the picnic table (carried
## back if it's in his hands and he's calm), and everyone back to their routines. The cake waits again; the rope
## across his way brings him back for it (`_follow_rope`).
func _missed() -> void:
	light_candles(0.0)
	_singing = false
	_called = false
	_out()
	if _camper.state == S.CAKE:
		_camper.take_back()
	elif _carrying:
		cake_on_table()


## Where the `i`th of the others stands for the song, what they face and the clip they play there: the girl in her
## chair, sitting; the men either side of the camper, swaying. Down after his fall, the men round him, leaning in.
func _gather_place(person: CampPerson, i: int) -> Array:
	if person.role == "girl" and camp.chair:
		var at: Vector3 = camp.chair.sit_spot()
		var yaw: float = camp.chair.sit_yaw()
		return [at, at + Vector3(sin(yaw), 0.0, cos(yaw)), "sit", 1.0]
	if phase == Phase.DOWN:
		return _round_him(i)
	return [man_spot(i), present_face(), "dance", 0.4]


## The `i`th man's place round the camper, fallen: either side of his middle, on the walkways, facing him.
func _round_him(i: int) -> Array:
	var ahead := _camper.global_basis.z
	ahead = Vector3(ahead.x, 0.0, ahead.z).normalized()
	var middle := Vector3(_camper.global_position.x, 0.0, _camper.global_position.z) + ahead * ROUND_ALONG
	var side := Vector3(-ahead.z, 0.0, ahead.x) * (ROUND_SIDE if i % 2 == 0 else -ROUND_SIDE)
	var at := NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, middle + side)
	return [Vector3(at.x, 0.0, at.z), middle, CampPerson.ADMIRE, 1.0]


## Everyone's there for it (the author, 23 Nov 2026: "when the cake comes he is doing it all alone
## everyone should be there when it is happening"): since 7 Dec 2026, from his calling them with the cake lit, through
## the song and his fall, the others come, each as soon as they're at their routine (`_gather_place`), and go back to it
## once the song's over. Down after his fall, he has the men all round him; the chase takes them from there.
func _gather_others() -> void:
	if phase in [Phase.WAIT, Phase.CHASE, Phase.AWAY, Phase.DONE]:
		return
	var want := phase == Phase.LIGHTING and _called or phase in [Phase.SONG, Phase.DOWN]
	var i := 0
	for person: CampPerson in camp.people:
		if person == _camper:
			continue
		if want and person.state != S.GATHER:
			var place := _gather_place(person, i)
			person.gather(place[0], place[1], place[2], place[3])
		elif not want and person.state == S.GATHER:
			person.end_gather()
		if person.role != "girl":
			i += 1


## Every one of the camp's tasks done (since 9 Dec 2026; till then CAKE_OUT_AFTER of them): the camper's cake comes
## out next, and Happy Birthday takes over the camp's music.
func _check_unlock() -> void:
	if phase == Phase.WAIT and tasks.camp_done() >= tasks.camp_count():
		phase = Phase.READY
		_t = 0.0
		if level and level.has_method("birthday_music"):
			level.birthday_music()


## The developer menu's cake start (main.gd), with the camp's tasks done (five till 9 Dec 2026, all since): since
## 7 Dec 2026 the cake's on the picnic table already, its task on the list, the rope's coil on its barrel.
func fetch_now() -> void:
	_check_unlock()
	if phase == Phase.READY:
		cake_on_table()
		_out()


## The cake's out on the picnic table: it waits there, and its task's on the list.
func _out() -> void:
	phase = Phase.OUT
	_t = 0.0
	tasks.add_finale(CAKE_TASK)


## Over the rope he goes with the cake (camp_person.gd `trip_over`, his `stumble`): the task's done if it wasn't, the
## camp holds still round him (campsite.gd `finale_hold`), and the men come round him.
func _on_fell() -> void:
	if phase not in [Phase.LIGHTING, Phase.SONG]:
		return
	tasks.done(CAKE_TASK.id)
	phase = Phase.DOWN
	_singing = false
	_fell_at = _t
	_tossed = false
	_cake_down = false
	_landed = false
	camp.finale_hold = true
	var i := 0
	for person: CampPerson in camp.people:
		if person == _camper:
			continue
		if person.role != "girl":
			var place := _round_him(i)
			person.gather(place[0], place[1], place[2], place[3])
			i += 1


## Down: the cake out of his hands as he lurches, onto the ground ahead of him, and his face into it; his beanie off
## his head, flying on ahead; the raccoon sent for it. With it in his jaws, the chase.
func _fallen(delta: float) -> void:
	var since := _t - _fell_at
	if not _tossed and since >= STUMBLE_LETS_GO:
		_tossed = true
		cake.reparent(self, true)
		_toss_from = cake.global_position
		_toss_scale = cake.global_basis.get_scale()
		_toss_turn = cake.global_basis.orthonormalized().get_rotation_quaternion()
		_toss_to = _camper.model.global_transform * CAKE_ON_GROUND
		_toss_to.y = 0.0
		_toss_flight = maxf(STUMBLE_CAKE_DOWN - since, 0.05)
		_toss_v = (_toss_to - _toss_from) / _toss_flight - 0.5 * GRAVITY * _toss_flight
		_toss_t = 0.0
	if _tossed and not _cake_down:
		_toss_t += delta
		var u := clampf(_toss_t / _toss_flight, 0.0, 1.0)
		var ahead := _camper.global_basis.z
		var upright := Basis(Vector3.UP, atan2(ahead.x, ahead.z))
		var turn := _toss_turn.slerp(upright.get_rotation_quaternion(), u)
		var tumble := Basis(upright * Vector3.RIGHT, CAKE_TUMBLE * sin(PI * u))
		var at := _toss_from + _toss_v * _toss_t + 0.5 * GRAVITY * _toss_t * _toss_t
		if u >= 1.0:
			_cake_down = true
			at = _toss_to
			tumble = Basis()
		cake.global_transform = Transform3D(tumble * Basis(turn) * Basis.from_scale(_toss_scale), at)
	if not _landed and since >= STUMBLE_FACE:
		_landed = true
		# Face first into it: on his face (his head bone), its top to his face, squashed a little.
		if _head:
			cake.reparent(_head, false)
			cake.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2) * Basis.from_scale(SPLAT), CAKE_ON_FACE
				+ Vector3(0, 0, 0.1))
		for flame: Node3D in _flames:
			flame.visible = false
		_throw_beanie()
		# The raccoon goes for it on his own, the keys held (player.gd `fetch`).
		player.fetch(beanie)
	if _landed and beanie and player.held == beanie:
		_start_chase()
	elif _landed and beanie and player.fetching == null and player.held != beanie:
		player.fetch(beanie)


## His beanie flies off his head as his face hits the ground: the worn one hidden, a loose one flying on ahead of him,
## tumbling.
func _throw_beanie() -> void:
	beanie = RigidBody3D.new()
	beanie.mass = 0.1
	beanie.linear_damp = 0.6
	beanie.angular_damp = 1.5
	var rough := PhysicsMaterial.new()
	rough.friction = 1.0
	rough.bounce = 0.2
	beanie.physics_material_override = rough
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.11
	shape.height = 0.16
	col.shape = shape
	beanie.add_child(col)
	var at := _head.global_position + Vector3.UP * 0.12 if _head else _camper.global_position + Vector3.UP * 0.4
	if _worn:
		var mi := MeshInstance3D.new()
		mi.mesh = _worn.mesh
		var box := _worn.mesh.get_aabb()
		# The mesh is in his rig's space, at his head's height: its middle brought to the beanie's own.
		mi.position = -box.get_center()
		beanie.add_child(mi)
		_worn.visible = false
	beanie.set_meta("grab_radius", 0.13)
	beanie.set_meta("hold_offset", Vector3(0, -0.05, -0.09))
	beanie.set_meta("hold_rotation", Vector3(0.5, 0, 0))
	beanie.continuous_cd = true
	beanie.add_to_group("grabbable")
	camp.add_child(beanie)
	beanie.global_position = at
	var ahead := _camper.global_basis.z
	ahead = Vector3(ahead.x, 0.0, ahead.z).normalized()
	beanie.linear_velocity = ahead * BEANIE_AHEAD + Vector3.UP * BEANIE_UP
	beanie.angular_velocity = Vector3(-ahead.z, 0.0, ahead.x) * BEANIE_SPIN + Vector3.UP * 1.0
	beanie.reset_physics_interpolation()


# --- The chase -----------------------------------------------------------------------------------------

## The beanie's his: the chase starts at once. "RUN!", the keys are his again, and the moth leads the way. The
## camper gets up; the other men stamp at him, then go after him; the girl takes fright.
func _start_chase() -> void:
	phase = Phase.CHASE
	_t = 0.0
	_cake_off = false
	camp.finale_hold = false
	_flash("RUN!")
	_camper.get_up()
	for person: CampPerson in camp.people:
		if person == _camper:
			continue
		if person.role == "girl":
			person.alert()
		else:
			person.pursue(randf_range(MEN_STAMP.x, MEN_STAMP.y))
	if moths and moths.has_method("guide_along"):
		var from: Vector3 = player.global_position
		var lane = _lane()
		var way := PackedVector2Array([Vector2(from.x, from.z), EXIT])
		if lane:
			way = lane.way_from(Vector2(from.x, from.z))
			# And on through its gate, out across the bare ground to where "To be continued" comes.
			way.append(EXIT + lane.end_dir() * AWAY_PAST)
		moths.guide_along(player, way, func() -> bool: return phase == Phase.DONE)
	# The lane's gate stands open for the chase (since 30 Nov 2026).
	if _lane():
		_lane().open_gate()


func _chase() -> void:
	if not _cake_off and _t >= CAKE_OFF_AFTER:
		# Pushing himself up, the cake drops off his face to the ground under it, the right way up, squashed.
		var off := cake.global_position
		var ahead := _camper.global_basis.z
		cake.reparent(self, true)
		cake.global_transform = Transform3D(Basis(Vector3.UP, atan2(ahead.x, ahead.z))
			* Basis.from_scale(Vector3(1.15, 0.6, 1.15)), Vector3(off.x, 0.0, off.z))
		_cake_off = true
	# Up, bare-headed, he stamps at the raccoon, then he's after him (camp_person.gd PURSUE).
	if _camper.state not in [S.PURSUE, S.FALLEN, S.RISE]:
		_camper.pursue(CAMPER_STAMP)
	var at: Vector3 = player.global_position
	var lane = _lane()
	if lane == null:
		if beanie and player.held == beanie and Vector2(at.x, at.z).distance_to(EXIT) < EXIT_REACH:
			_end()
	elif beanie and player.held == beanie and lane.past_gate(Vector2(at.x, at.z)):
		_away()


## Through the lane's gate with the beanie (since 30 Nov 2026): the chase is over. The men go to the gate, angry,
## and the camper slams it behind him (camp_person.gd GATE).
func _away() -> void:
	phase = Phase.AWAY
	_to_the_gate()


## Each man still after him goes to the gate: the camper to its middle, to slam it, the others either side. The
## camper, getting up still, goes once he's up.
func _to_the_gate() -> void:
	var lane = _lane()
	var i := 1
	for person: CampPerson in camp.people:
		if person.role == "girl":
			continue
		if person == _camper:
			if person.state not in [S.GATE, S.ANGRY, S.RETURN, S.FALLEN, S.RISE]:
				person.to_gate(lane, lane.gate_spot(0), lane.gate_out(), true)
		else:
			if person.state == S.PURSUE:
				person.to_gate(lane, lane.gate_spot(i), lane.gate_out(), false)
			i += 1


## Past the gate (AWAY): back through it before it's slammed, the chase is on again; on across the bare ground past
## it, with the beanie, to be continued.
func _away_tick() -> void:
	var lane = _lane()
	var at: Vector3 = player.global_position
	var here := Vector2(at.x, at.z)
	if not lane.gate_slammed:
		if not lane.past_gate(here):
			phase = Phase.CHASE
			for person: CampPerson in camp.people:
				if person.role != "girl" and person.state in [S.GATE, S.ANGRY]:
					person.pursue()
			return
		_to_the_gate()
	if beanie and player.held == beanie and (here - EXIT).dot(lane.end_dir()) > AWAY_PAST:
		_end()


## The chase's lane (chase_lane.gd), the forest's.
func _lane() -> Object:
	var forest = level.get("forest") if level else null
	return forest.lane if forest else null


## Away with it: to be continued, and back to the title.
func _end() -> void:
	phase = Phase.DONE
	player.input_locked = true
	for person: CampPerson in camp.people:
		person.stand_down()
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, FADE_TIME)
	tween.tween_callback(_show_card.bind("To be continued"))
	tween.tween_interval(END_HOLD)
	tween.tween_callback(_back_to_title)


func _back_to_title() -> void:
	if level and level.has_method("finale_over"):
		level.finale_over()
	else:
		get_tree().reload_current_scene()


## True once he's away with it (the end's fade has started).
func over() -> bool:
	return phase == Phase.DONE


# --- Building ------------------------------------------------------------------------------------------

## Since 7 Dec 2026: his footprints along his way (`_show_steps`), faint pale soles on the ground, one mesh drawn many
## times. Hidden till the raccoon has the rope's coil.
func _build_steps() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim := 10
	for i in rim:
		var a := TAU * i / rim
		var b := TAU * (i + 1) / rim
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3(sin(b) * STEP_SIZE.x * 0.5, 0.0, cos(b) * STEP_SIZE.y * 0.5))
		st.add_vertex(Vector3(sin(a) * STEP_SIZE.x * 0.5, 0.0, cos(a) * STEP_SIZE.y * 0.5))
	var sole := st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = STEP_COLOR
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	sole.surface_set_material(0, mat)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = sole
	mm.instance_count = 0
	_steps = MultiMeshInstance3D.new()
	_steps.multimesh = mm
	_steps.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_steps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_steps.visible = false
	add_child(_steps)

## The cake: two round tiers of sponge under white frosting on a board, cherries round the top, and three
## lit candles. Its origin is the board's underside.
func _build_cake() -> void:
	cake = Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.append_from(LowPoly.loft([Vector3(0, 0, 0), Vector3(0, 0.015, 0)], [Vector2(0.21, 0.21), Vector2(0.21, 0.21)],
		12, LowPoly.solid(BOARD)), 0, Transform3D.IDENTITY)
	st.append_from(LowPoly.loft([Vector3(0, 0.015, 0), Vector3(0, 0.1, 0)], [Vector2(0.15, 0.15), Vector2(0.15, 0.15)],
		12, LowPoly.solid(SPONGE)), 0, Transform3D.IDENTITY)
	st.append_from(LowPoly.loft([Vector3(0, 0.1, 0), Vector3(0, 0.115, 0)], [Vector2(0.155, 0.155),
		Vector2(0.15, 0.15)], 12, LowPoly.solid(FROSTING)), 0, Transform3D.IDENTITY)
	st.append_from(LowPoly.loft([Vector3(0, 0.115, 0), Vector3(0, 0.18, 0)], [Vector2(0.1, 0.1), Vector2(0.1, 0.1)],
		10, LowPoly.solid(SPONGE)), 0, Transform3D.IDENTITY)
	st.append_from(LowPoly.loft([Vector3(0, 0.18, 0), Vector3(0, 0.192, 0)], [Vector2(0.104, 0.104),
		Vector2(0.098, 0.098)], 10, LowPoly.solid(FROSTING)), 0, Transform3D.IDENTITY)
	for i in 8:
		var a := TAU * i / 8.0
		var p := Vector3(cos(a) * 0.125, 0.125, sin(a) * 0.125)
		st.append_from(LowPoly.loft([p, p + Vector3(0, 0.022, 0)], [Vector2(0.012, 0.012), Vector2(0.008, 0.008)], 5,
			LowPoly.solid(CHERRY)), 0, Transform3D.IDENTITY)
	var flames := []
	for i in 3:
		var a := TAU * i / 3.0 + 0.3
		var p := Vector3(cos(a) * 0.05, 0.192, sin(a) * 0.05)
		st.append_from(LowPoly.loft([p, p + Vector3(0, 0.06, 0)], [Vector2(0.006, 0.006), Vector2(0.006, 0.006)], 5,
			LowPoly.solid(CANDLE)), 0, Transform3D.IDENTITY)
		flames.append(p + Vector3(0, 0.075, 0))
	var body := MeshInstance3D.new()
	body.mesh = LowPoly.commit(st)
	cake.add_child(body)
	var glow_mat := StandardMaterial3D.new()
	glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow_mat.albedo_color = FLAME
	glow_mat.emission_enabled = true
	glow_mat.emission = FLAME
	glow_mat.emission_energy_multiplier = 2.0
	for p: Vector3 in flames:
		var flame := MeshInstance3D.new()
		var drop := SphereMesh.new()
		drop.radius = 0.008
		drop.height = 0.024
		drop.radial_segments = 5
		drop.rings = 2
		drop.material = glow_mat
		flame.mesh = drop
		flame.position = p
		flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cake.add_child(flame)
		_flames.append(flame)
	var light := OmniLight3D.new()
	light.light_color = FLAME
	light.light_energy = 0.5
	light.omni_range = 1.2
	light.position = Vector3(0, 0.32, 0)
	cake.add_child(light)
	_flames.append(light)
	add_child(cake)


## The end's fade and its card, and the "RUN!" flash, over the game.
func _build_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)
	_card = Label.new()
	_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_card.add_theme_font_size_override("font_size", 52)
	_card.add_theme_color_override("font_color", Color("f4ede0"))
	_card.visible = false
	layer.add_child(_card)


## A word in the middle of the screen for a moment.
func _flash(text: String) -> void:
	_card.text = text
	_card.visible = true
	_card.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(0.6)
	tween.tween_property(_card, "modulate:a", 0.0, 0.5)
	tween.tween_callback(_hide_card)


func _show_card(text: String) -> void:
	_card.text = text
	_card.modulate.a = 1.0
	_card.visible = true


func _hide_card() -> void:
	_card.visible = false
	_card.modulate.a = 1.0

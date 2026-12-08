extends Node3D
## The cake, and how level 1 ends at the camp. Asked for on 23 Nov 2026, the author: "after some time
## maybe the fat guy can like go in the tent, maybe bring out a cake ... put it on the table, and he's
## like standing alongside the cake, and then we come up and tie his lace, something of that sort of a
## task, and then eventually when he walks away, he falls, and the cake falls on him, and the beanie sort
## of slips out, and we will grab it. As soon as we grab the [red] beanie ... we'll start a cutscene ...
## a quick like 10 seconds or 20 seconds cutscene, and then eventually we'll start a chase that will lead
## on to a new location". The beats are the author's; where things stand, how long each beat takes and
## the words are Claude Code's (CHANGE-BRIEF.md, the revision of that day).
## Since 7 Dec 2026 it's the girl's birthday (CHANGE-BRIEF.md, "the cake waits on the picnic table, and his laces are
## tied while they sing to her"; the author: "the final tasks feels sooo cluncky ... suddenly something happens they
## go to the cake soo werid", then "bring the cake out after a couple of tasks. Put it on the big table"):
##   1. The cake out: once CAKE_OUT_AFTER of the camp's tasks are done (the tutorial's marshmallows count),
##      FETCH_AFTER seconds later, the next time he's at his routine, the camper goes into his tent for it under a
##      thought of it (camp_person.gd CAKE): bent in at its door, then out with it in both hands (his `carry` clip) to
##      the picnic table's north end (campsite.gd PICNIC_AT, CAKE_ON), where he sets it down, unlit, and goes back to
##      his routine. It waits there. (Till then, once UNLOCK_AFTER were done, he took it to a little folding table of
##      his own at the camp's east edge, and everyone came round it.)
##   2. The song: once UNLOCK_AFTER are done, FETCH_AFTER later (AGAIN_AFTER after a song missed), the next time he's
##      at his routine, he goes to the cake, lights its candles, picks it up and carries it to the girl's chair, wherever
##      it stands (camp_chair.gd), and holds it out to her (his `present` clip). As he lifts it, the others come
##      (`_gather_others`): she sits in her chair, the men stand either side of him, a step back. With them all there
##      (or after GATHER_WAIT), they sing for SONG_TIME, the men swaying; their eyes on the candles, they see only
##      camp_person.gd SONG_SIGHT as far. The laces' hint shows at the bottom of the screen meanwhile (plan_note.gd
##      `note`), not on the list.
##   3. The laces: while they sing, holding E at his heels for LACE_TIME (interactable.gd `tie`: the raccoon brought to
##      them, playing his `tie` clip) ties them together. Tied, the song ends SONG_LAST later. At its end he steps
##      forward to hand her the cake, and his first step trips him (camp_person.gd `_fall`, his `trip` clip): back
##      over his heels, the cake flying up out of his hands (TRIP_LETS_GO) to land on his face (TRIP_LANDS), and his
##      red beanie slipping off his head to land behind him: the one on his head is hidden, and a loose one, its own
##      mesh, lies on the ground. Frightened with them tied, he goes over at once. Untied at the song's end, she
##      blows the candles out, he takes the cake back to the picnic table, and they go back to their routines; a
##      fright breaks the song off the same way.
##   4. Swipe his red beanie (the next key task): E takes it in the raccoon's mouth, and the chase starts
##      at once (24 Nov 2026, the author: "for the cake sequence just start the chase sequence u do the
##      benie swap and start the run"; till then a 10 s cutscene came first). "RUN!", and the keys stay
##      his. The camper gets up (`get_up`), bare-headed, the cake sliding off his face, and goes after him;
##      the other two men stamp at him (MEN_STAMP), then go after him; the girl takes fright.
##   5. Get away with it: the camper and the two men chase him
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
## It's game code: the task, the laces, the fall, the beanie and the chase. It writes no animation: the
## camper's clips are camp_person.gd's to play; the cake and the beanie are moved here, in code, as props.

const Interactable := preload("res://scripts/interactable.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const Campsite := preload("res://scripts/campsite.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")
const ChaseLane := preload("res://scripts/chase_lane.gd")
const S := CampPerson.State

enum Phase { WAIT, READY, FETCHING, OUT, LIGHTING, SONG, DOWN, CHASE, AWAY, DONE }

## The camp's tasks done before the cake comes out onto the picnic table (since 7 Dec 2026: the author, "after a
## couple of tasks"), and before the song (UNLOCK_AFTER, as the cake was till then); how long after each (s) the
## camper goes, and how long after a song missed he goes again.
const CAKE_OUT_AFTER := 3
const UNLOCK_AFTER := 5
const FETCH_AFTER := 6.0
const AGAIN_AFTER := 40.0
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
## before they sing anyway, how long they sing (s), and how soon it ends once his laces are tied.
const PRESENT_OUT := 1.0
const MEN_SIDE := 0.75
const MEN_BACK := 0.55
const GATHER_WAIT := 20.0
const SONG_TIME := 25.0
const SONG_LAST := 4.0
## Tying his laces: how long E is held (s), and how far from his heels the raccoon's mouth may be (m). (Till 7 Dec
## 2026, tied, he moved on within LEAVE_AFTER, 2.5 s, and fell.)
const LACE_TIME := 2.5
const LACE_REACH := 0.75
## The laces' hint at the bottom of the screen while they sing (plan_note.gd `note`), 5 words at most.
const LACES_HINT := "Sneak behind him, hold E."
## His trip clip (tools/blender/animate_chubby.py): when the cake leaves his hands (since 7 Dec 2026 as he goes over,
## held out to her; till then frame 21, his grab at its table), and the frame he hits the ground, at its 25 fps.
const TRIP_LETS_GO := 5.0 / 25.0
const TRIP_LANDS := 26.0 / 25.0
## Where the cake goes, from animate_chubby.py `cake_points`: held, in his chest bone's (schiena's) space;
## on his face, in his head bone's (testa's) space, and in his own space as he lands (Godot's axes).
const CAKE_HELD := Vector3(0.0003, -0.0143, 0.3398)
const CAKE_ON_FACE := Vector3(0.0043, 0.0915, 0.1703)
const CAKE_FACE_LANDED := Vector3(0.0, 0.4468, -1.1885)
## The cake on his face, squashed (x, its height, z).
const SPLAT := Vector3(1.1, 0.75, 1.1)
## The loose beanie: how it's thrown off his head as he lands (m/s, out toward the camera's side and back
## along his fall, and up).
const BEANIE_BACK := 0.9
const BEANIE_UP := 1.4
## The chase's start, from the grab (s): the cake slides off the camper's face as he sits up; once he's up,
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
## The tasks, each a key task in turn (camp_tasks.gd `add_finale`), their hints 5 words at most. Since 30 Nov 2026 they
## aren't put on the list (the author: "no need to specifically mention" them): what they were is kept here.
## (Their names since 27 Nov 2026, 4 to 7 words, as camp_tasks.gd's: they were Tie his laces, Swipe his red beanie
## and Get away with it.)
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

var level: Node
var camp
var tasks
var player
var moths: Node

var phase := Phase.WAIT
var cake: Node3D
var laces: Interactable
var beanie: RigidBody3D

var _camper: CampPerson
var _worn: MeshInstance3D
var _head: BoneAttachment3D
var _chest: BoneAttachment3D
var _t := 0.0
var _fell_at := -1.0
var _tossed := false
var _toss_from := Vector3.ZERO
var _toss_v := Vector3.ZERO
var _toss_t := 0.0
var _landed := false
var _cake_off := false
var _carrying := false
## The song: how long since the fifth task, since they started gathering, and since they started singing (s); whether
## they're singing; when (in the song) his laces were tied, or -1; whether the next go is after a song missed; and
## who came for it.
var _since_unlock := 0.0
var _gather_t := 0.0
var _song_t := 0.0
var _singing := false
var _tied_at := -1.0
var _again := false
var _came: Array = []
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
	laces = Interactable.new()
	laces.hold_time = LACE_TIME
	laces.reach = LACE_REACH
	laces.facing = 80.0
	laces.prompt_height = 0.35
	laces.camp = camp
	laces.enabled = _can_tie
	# Since 7 Dec 2026 a job he ties at: brought to the heels, his `tie` clip, the camper's body no bar meanwhile.
	laces.tie = true
	laces.through = _camper
	laces.finished.connect(_on_tied)
	add_child(laces)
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


# --- Each tick ---------------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		if player == null:
			return
	_t += delta
	if tasks.camp_done() >= UNLOCK_AFTER:
		_since_unlock += delta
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
			# The song, once the fifth task's done: he goes to light the cake, the next time he's at his routine.
			if _since_unlock >= FETCH_AFTER and _t >= (AGAIN_AFTER if _again else 0.0) and _camper.bring_cake(self):
				phase = Phase.LIGHTING
		Phase.LIGHTING:
			if _camper.state != S.CAKE:
				# Frightened on his way: the cake's back on the picnic table, unlit (camp_person.gd `_to_state`).
				_missed()
			elif _camper.presenting():
				phase = Phase.SONG
				_gather_t = 0.0
				_song_t = 0.0
				_singing = false
				_tied_at = -1.0
		Phase.SONG:
			_place_laces()
			_song(delta)
		Phase.DOWN:
			_fallen(delta)
		Phase.CHASE:
			_chase()
		Phase.AWAY:
			_away_tick()
	_gather_others()


## The song (since 7 Dec 2026): he's at her chair holding the cake out. They gather; once they're all there (or after
## GATHER_WAIT) they sing, the laces' hint at the bottom of the screen. Tied, the song ends SONG_LAST later and he steps
## forward and falls; untied at its end, she blows the candles out and he takes the cake back. A fright breaks it off:
## him frightened with his laces tied, he goes over at once.
func _song(delta: float) -> void:
	if _camper.state != S.CAKE:
		if _camper.laces_tied:
			_camper.trip_now()
		else:
			_missed()
		return
	_gather_t += delta
	if not _singing:
		var all_there := true
		for person: CampPerson in camp.people:
			if person != _camper and not person.gathered():
				all_there = false
		if not all_there and _gather_t < GATHER_WAIT:
			return
		_singing = true
		_came.clear()
		for person: CampPerson in camp.people:
			if person != _camper and person.gathered():
				_came.append(person)
		_hint(LACES_HINT)
	# One who came taking fright breaks the song off.
	for person: CampPerson in _came:
		if person.state != S.GATHER:
			if _camper.laces_tied:
				_camper.hand_over()
			else:
				_missed()
			return
	_song_t += delta
	if _camper.laces_tied and _tied_at < 0.0:
		_tied_at = _song_t
		_hint("")
	var ends := SONG_TIME if _tied_at < 0.0 else minf(SONG_TIME, _tied_at + SONG_LAST)
	if _song_t < ends:
		return
	if _camper.laces_tied:
		# The song's end: he steps forward to hand her the cake, and his first step trips him.
		_camper.hand_over()
	else:
		_missed()


## True while they're singing to her (the laces can be tied).
func singing() -> bool:
	return phase == Phase.SONG and _singing


## The song missed, or broken off, untied: the candles out (she blows them out), the cake back to the picnic table
## (carried back if it's in his hands and he's calm), and everyone back to their routines; he goes again AGAIN_AFTER
## later, the next time he's at his routine.
func _missed() -> void:
	light_candles(0.0)
	_hint("")
	_singing = false
	_again = true
	_t = 0.0
	phase = Phase.OUT
	if _camper.state == S.CAKE:
		_camper.take_back()
	elif _carrying:
		cake_on_table()


## The laces' hint at the bottom of the screen (plan_note.gd `note`), or "" to take it away if it's ours.
func _hint(text: String) -> void:
	var plan = level.get("_plan") if level else null
	if plan == null or not plan.has_method("note"):
		return
	if text != "":
		plan.note(text)
	elif plan.has_method("note_showing") and plan.note_showing() == LACES_HINT:
		plan.note("")


## Where the `i`th of the others stands for the song, what they face and the clip they play there: the girl in her
## chair, sitting; the men either side of the camper, swaying.
func _gather_place(person: CampPerson, i: int) -> Array:
	if person.role == "girl" and camp.chair:
		var at: Vector3 = camp.chair.sit_spot()
		var yaw: float = camp.chair.sit_yaw()
		return [at, at + Vector3(sin(yaw), 0.0, cos(yaw)), "sit", 1.0]
	return [man_spot(i), present_face(), "dance", 0.4]


## Everyone's there for it (the author, 23 Nov 2026: "when the cake comes he is doing it all alone
## everyone should be there when it is happening"): since 7 Dec 2026, from his lifting the lit cake, through the song
## and his fall, the others come to the girl's chair, each as soon as they're at their routine (`_gather_place`), and
## go back to it once the song's over. Down after his fall, he has them all round him; the chase takes them from there.
func _gather_others() -> void:
	if phase in [Phase.WAIT, Phase.CHASE, Phase.AWAY, Phase.DONE]:
		return
	var want := phase == Phase.LIGHTING and _carrying or phase in [Phase.SONG, Phase.DOWN]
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


## Enough of the camp's tasks done: the camper's cake comes out next.
func _check_unlock() -> void:
	if phase == Phase.WAIT and tasks.camp_done() >= CAKE_OUT_AFTER:
		phase = Phase.READY
		_t = 0.0


## The developer menu's cake start (main.gd), with five tasks done: since 7 Dec 2026 the cake's on the picnic table
## already, and the song starts at once, the next time he's at his routine.
func fetch_now() -> void:
	_check_unlock()
	if phase == Phase.READY:
		cake_on_table()
		_out()
		_since_unlock = FETCH_AFTER


## The cake's out on the picnic table: it waits there for the song.
func _out() -> void:
	phase = Phase.OUT
	_t = 0.0


## The laces can be tied while they're singing to her, untied.
func _can_tie() -> bool:
	return singing() and not _camper.laces_tied and _camper.presenting()


func _on_tied() -> void:
	_camper.laces_tied = true


## The laces' spot, at his heels behind him (he faces his +Z), turned so the raccoon ties at it facing the way the
## camper does (interactable.gd `tie` faces him along its -Z).
func _place_laces() -> void:
	var ahead := _camper.global_basis.z
	ahead = Vector3(ahead.x, 0.0, ahead.z).normalized()
	laces.global_transform = Transform3D(Basis.looking_at(ahead, Vector3.UP),
		_camper.global_position - ahead * 0.2 + Vector3.UP * 0.05)


## Over he goes (camp_person.gd `_fall`).
func _on_fell() -> void:
	if phase != Phase.SONG:
		return
	_hint("")
	phase = Phase.DOWN
	_fell_at = _t
	_tossed = false
	_landed = false


## Down: the cake off the table at his grab and onto his face as he lands; his beanie off his head.
func _fallen(delta: float) -> void:
	var since := _t - _fell_at
	if not _tossed and since >= TRIP_LETS_GO:
		_tossed = true
		_toss_from = cake.global_position
		var land := _camper.model.global_transform * CAKE_FACE_LANDED
		var flight := maxf(TRIP_LANDS - since, 0.05)
		_toss_v = (land - _toss_from) / flight - 0.5 * Vector3(0, -9.8, 0) * flight
		_toss_t = 0.0
		cake.reparent(self, true)
	if _tossed and not _landed:
		_toss_t += delta
		cake.global_position = _toss_from + _toss_v * _toss_t + 0.5 * Vector3(0, -9.8, 0) * _toss_t * _toss_t
		cake.rotate_object_local(Vector3.RIGHT, -9.0 * delta)
	if not _landed and since >= TRIP_LANDS:
		_landed = true
		# Splat: on his face (his head bone), squashed a little.
		if _head:
			cake.reparent(_head, false)
			# Upside down, its top on his face (his head bone's +Z is out of his face), squashed.
			cake.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2) * Basis.from_scale(SPLAT), CAKE_ON_FACE
				+ Vector3(0, 0, 0.1))
		for flame: Node3D in _flames:
			flame.visible = false
		_drop_beanie()
	if _landed and beanie and player.held == beanie:
		_start_chase()


## His beanie slips off his head: the worn one hidden, a loose one thrown off behind him.
func _drop_beanie() -> void:
	beanie = RigidBody3D.new()
	beanie.mass = 0.1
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
	var back := -_camper.global_basis.z
	var away := (Vector3(back.x, 0, back.z).normalized() * 0.5 + Vector3.BACK).normalized()
	beanie.linear_velocity = away * BEANIE_BACK + Vector3.UP * BEANIE_UP
	beanie.angular_velocity = Vector3(3.0, 1.0, 0.5)
	beanie.reset_physics_interpolation()


# --- The chase -----------------------------------------------------------------------------------------

## The beanie's his: the chase starts at once. "RUN!", the keys stay his, and the moth leads the way. The
## camper gets up; the other men stamp at him, then go after him; the girl takes fright.
func _start_chase() -> void:
	phase = Phase.CHASE
	_t = 0.0
	_cake_off = false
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
		# Sitting up, the cake slides off his face to the ground beside him.
		var off := cake.global_position - _camper.global_basis.x * 0.35
		cake.reparent(self, true)
		cake.global_transform = Transform3D(Basis(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, PI)
			* Basis.from_scale(Vector3(1.15, 0.6, 1.15)), Vector3(off.x, 0.12, off.z))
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

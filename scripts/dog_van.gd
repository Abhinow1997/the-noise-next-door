extends Node3D
## Level 2's finale, task 8, "Slip past the dogcatcher's van" (CHANGE-BRIEF.md, "what phase 6 of the city builds, the
## van, the officer and the level's end"; the canvas's Tasks page: "The officer's torch sweeps the lane. He sneaks under
## the van ... to the gate the officer left open." Ticked: "Through the east gate, on to Level 3, the block.").
##
## The dogs fooled (task 7 ticked, dogs.gd `_fool`), their barking brings animal control: VAN_AFTER later the van comes
## down the strip outside the town's east wall from the north and pulls up across the east gate, outside it, so the
## dogs can't run out through it. Task 8 goes on, the key task. The officer (officer.gd) unlocks the gate and swings it
## open into the lane, where it's left lying open along the lane's north side; he comes in through the gateway and stands
## guard in the lane, sweeping his torch toward the barking. The van plugs the gateway: the only way on is under it,
## sneaking (its underside on the gap's layer, as the chase's stone, solid to him but while he sneaks, CLEAR over the
## ground). Out from under its far side he's through: task 8 ticks, the keys are held, he runs on into the block on his
## own, the screen fades to a card, "To be continued" and "Next: the block", and it's back to the title. The save stays
## at Level 2 till Level 3 is built (CHANGE-BRIEF.md, "Level 2, the city": "Till Level 3 is built, Level 2's card leaves
## the save at Level 2"). Till 20 Dec 2026: since then the way under it is gone (below).
##
## Since 19 Dec 2026 (CHANGE-BRIEF.md, "the camper comes as the catcher, with a net"; the author, "when all the city
## tasks are done the catcher should come using his van", and "All six and the dogs"), it waits for the town's six
## tasks done as well as the dogs fooled, whichever comes last, and the catcher who comes is the camper (officer.gd).
## Since 19 Dec 2026 ("task 7, two dogs shut in the yards"), the dogs' is one of the town's, shut in lots 1 and 2: the
## van comes once all of the town's are done, in any order (six since 20 Dec 2026: "task 4 taken out, the bin left as a
## prop").
##
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale, the catcher's arrival, the marshmallow trap, and home to his
## tree", step 1; the author, "when all the city tasks are finished then make the cathcher come stopping the gameplay
## and makinh sure we see the guy coming", and of Claude Code's options, "Camera to the van and back"): the arrival. On
## the tick the town's last task is done, with nobody after him, the keys are held and nobody in the town comes after
## him (town_person.gd `on_hold`); the camera eases over to the van (main.gd `camera_focus`) over ARRIVE_EASE, holds
## there while it pulls up, the gate opens and the catcher's out, ARRIVE_HOLD more, then eases back to him over
## ARRIVE_EASE, and the keys are his again. The way under the van and through the gate is gone: its underside is solid
## to him, sneaking or not, and with it the run on into the block and the card.
##
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale's step 3 again, the open gate, a surprise in place of the
## trap"; the author, "i want a element of supirse where the user thinks he is safe and completes in ivading the
## catcher", and of Claude Code's ways, "The open gate" and "A short cutscene"): given up, the catcher gets back in the
## van (officer.gd `in_van`), and with nobody after him the van drives off, a short cutscene as the arrival was: the
## keys held, the town on hold, the camera eased over to the van, the van pulling away down the strip over DRIVE_OFF,
## gathering speed, its engine heard from it and fading, its light bar dark, out of sight round the block; the gate left
## open; the camera eased back to him. Then the keys are his, the music swells (main.gd `city_music_swell`) and the TO DO
## page comes up once, everything on it crossed off, for CityArrival.PAGE_UP. Walking out through the open gate, his
## middle OUT_PAST past the wall's line, he's caught (van_trap.gd `caught`): the catcher out from round the corner with
## his net (officer.gd `pounce`), and into the carrier.
##
## One writer each: the van and its lights, the gate once the van's come (town.gd builds it, shut, and never moves it),
## this script; through the arrival, the camera's focus (main.gd places the camera). The officer is placed by officer.gd
## (town_person.gd). It decides when the van comes, that it's parked, and the arrival; it reads the dogs and the tasks
## and writes only task 8: its putting on, and since 20 Dec 2026 (step 2) its tick, as the catcher gives up after his
## third net's stuck (officer.gd `gave_up`). The arrival over, it sets him hunting (`hunt()`).
##
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the city's finale", step 4, home at his tree; STORYBOARD.md panel 14), the van
## again in the ending's scene (home_ending.gd), `home` set before it's added: no carrier of its own, no tasks, no
## catcher. `park_home` puts it by his tree, its headlights on, its light bar dark, its engine idling (IDLE_DB,
## IDLE_PITCH), drawn only; `drive_home_off` pulls it away nose first over DRIVE_OFF, its engine fading, and it's gone.

const CityArrival := preload("res://scripts/city_arrival.gd")
const CityTasks := preload("res://scripts/city_tasks.gd")
const LowPoly := preload("res://scripts/lowpoly.gd")
const TitleMenu := preload("res://scripts/title_menu.gd")
const Town := preload("res://scripts/town.gd")
const TownPerson := preload("res://scripts/town_person.gd")
const VanTrap := preload("res://scripts/van_trap.gd")

## The physics layer only the officer's torch is blocked by (officer.gd): the van's whole bulk, so his torch can't see
## under it from any side. Nothing collides with it.
const SKIRT_LAYER := 1 << 19

## From the town's tasks done to the van coming; its drive down the strip outside the east wall, and how far north of its
## spot it comes from (out of sight round the block). Since 20 Dec 2026 (the arrival) VAN_AFTER is 1 s, not 3 s: it sets
## off as the camera's on its way over.
const VAN_AFTER := 1.0
const DRIVE := 4.0
const DRIVE_FROM := 26.0
## Its middle, parked: across the east gate, outside it, its west side a little off the wall's line (x), its length along
## the wall (z), nose south. Its size: wide (x), high to its roof, long (z); its underside over the ground.
const SPOT := Vector3(95.55, 0.0, -1.2)
const SIZE := Vector3(2.0, 2.45, 6.0)
const CLEAR := 0.62
## Its underside's collider, up to this over the ground. On layer 1 since 20 Dec 2026, solid to him sneaking or not; it
## was on the gap's layer, solid to him but while he sneaked (the way through the gate, gone with the arrival).
const UNDER_TALL := 1.4
## Its wheels: their radius, how far out from its middle (x) and where along it (z, from its middle, nose +).
const WHEEL := 0.36
const WHEEL_X := 0.85
const WHEEL_Z := [2.1, -2.0]
## The gate: once the van's parked, OPEN_AFTER later it's swung open into the lane over GATE_SWING, about its north post,
## to GATE_ANGLE (radians: lying along the lane's north side).
const OPEN_AFTER := 0.6
const GATE_SWING := 1.5
const GATE_ANGLE := -PI / 2.0
## Where the officer comes in through the gateway, as the gate's open.
const OFFICER_IN := Vector3(93.9, 0.0, -1.2)
## The arrival (since 20 Dec 2026): the camera's easing over to the van and back, each way; how long it holds on him
## once he's out of the van; and where it looks, in the gateway, a little north of the van's middle so its drive in
## shows.
const ARRIVE_EASE := 1.5
const ARRIVE_HOLD := 1.2
const VIEW_AT := Vector3(94.0, 0.0, -1.8)
## Since 20 Dec 2026 (the open gate): its drive off, from a standstill, down the strip out of sight (DRIVE_FROM on); its
## engine's loop (the city's cars', road_car.gd), how loud, and how much quieter it's faded by the drive's end; the
## music's swell as the keys are his again, and over how long; how far past the wall's line his middle is when he's
## caught.
const DRIVE_OFF := 4.0
const ENGINE_SOUND := "res://assets/audio/sfx/car-engine.wav"
const ENGINE_DB := -8.0
const ENGINE_FADE := 30.0
const ENGINE_NEAR := 3.0
const ENGINE_FAR := 45.0
const SWELL_DB := 4.0
const SWELL_IN := 1.5
const OUT_PAST := 0.4
## Since 20 Dec 2026 (CHANGE-BRIEF.md, "the catcher's fight, read his swings"): caught for real, the round again: the van
## parked and the catcher at his post, him FACE_OFF west of the catcher, the keys his READY later.
const FACE_OFF := 6.0
const READY := 1.0
## Since 20 Dec 2026, home at his tree: its engine idling, and how much it rises in pitch as it pulls away.
const IDLE_DB := -14.0
const IDLE_PITCH := 0.8
const OFF_PITCH := 0.45
## Its colours.
const WHITE := Color("e9e7e1")
const TRIM := Color("3c4149")
const GLASS := Color("1b2027")
const PAW := Color("2f5d7c")
const AMBER := Color(1.0, 0.62, 0.16)
const HEAD := Color(1.0, 0.95, 0.82)
const TAIL := Color(0.85, 0.16, 0.1)
## The light bar's blink: each half lit for this long in turn.
const BLINK := 0.4

## Since 20 Dec 2026 (the open gate): driving off, gone, and him caught at the gate.
enum Phase { WAIT, COMING, DRIVING, PARKED, OPENING, OPEN, LEAVING, GONE, CAUGHT, HOME, HOME_OFF, HOME_GONE }
## The arrival's camera: not yet, easing over to the van, holding there, easing back, and done.
enum View { NONE, THERE, HOLD, BACK, DONE }

var tasks: CityTasks
var player: CharacterBody3D
var dogs: Node3D
var officer: CharacterBody3D
## The town's east gate (town.gd `east_gate`), shut till the van comes.
var gate: StaticBody3D
## The level (main.gd): through the arrival, its camera's focus.
var level: Node

var phase := Phase.WAIT
## The van's own clock, on the physics tick, and when its phase began.
var clock := 0.0
var phase_at := 0.0
## The van: its body and lights, and its colliders (`under`, `skirt`, `wheels`), all moving with it.
var van: Node3D
## Since 20 Dec 2026 (step 3, the open gate): the carrier (van_trap.gd), he's tipped into as he's caught at the gate.
var trap: VanTrap
var under: StaticBody3D
var skirt: StaticBody3D
var wheels: StaticBody3D
## The arrival's camera, and when its part began (`clock`); where it eased from; when the catcher came out.
var view := View.NONE
var view_at := 0.0
var _view_from := Vector3.ZERO
var _out_at := -1.0
## The log the tests read: [tick, what].
var events: Array = []
var tick := 0

var _bar: Array[MeshInstance3D] = []
var _glow: OmniLight3D
## Since 20 Dec 2026 (the open gate): the cutscene's camera is for its drive off (`_leaving`); when the drive began; its
## engine; its light bar dark; the TO DO page's time up after it.
var _leaving := false
var _drive_at := -1.0
var _engine: AudioStreamPlayer3D
var _dark := false
var _page_left := -1.0
## Since 20 Dec 2026: the ending's van (home_ending.gd), set before it's added; where it's parked by his tree.
var home := false
var _home_at := Transform3D()
var _ready_left := -1.0


func _ready() -> void:
	van = Node3D.new()
	van.name = "Van"
	add_child(van)
	_build_van()
	_build_bodies()
	if home:
		van.visible = false
		_solid(false)
		return
	trap = VanTrap.new()
	trap.player = player
	trap.officer = officer
	trap.level = level
	add_child(trap)
	if officer:
		officer.set("trap", trap)
	van.visible = false
	van.position = SPOT + Vector3(0.0, 0.0, -DRIVE_FROM)
	_solid(false)


func _physics_process(delta: float) -> void:
	tick += 1
	clock += delta
	var t := clock - phase_at
	match phase:
		Phase.WAIT:
			if all_done() and _clear():
				_to(Phase.COMING, "the town's tasks done")
				_arrive()
		Phase.COMING:
			if t >= VAN_AFTER:
				van.visible = true
				_to(Phase.DRIVING, "the van comes")
		Phase.DRIVING:
			var k := clampf(t / DRIVE, 0.0, 1.0)
			# Easing in to its stop: fast as it comes, slowing to rest.
			van.position = SPOT + Vector3(0.0, 0.0, -DRIVE_FROM * pow(1.0 - k, 2.0))
			if k >= 1.0:
				park()
		Phase.PARKED:
			if t >= OPEN_AFTER:
				_to(Phase.OPENING, "the gate unlocked")
		Phase.OPENING:
			var k := clampf(t / GATE_SWING, 0.0, 1.0)
			_swing_gate(GATE_ANGLE * (1.0 - pow(1.0 - k, 2.0)))
			if k >= 1.0:
				_to(Phase.OPEN, "the gate open")
				_out_at = clock
				if officer and officer.has_method("come_out"):
					officer.come_out(OFFICER_IN, _barking_at())
		Phase.OPEN:
			# Since 20 Dec 2026 (the open gate): given up, he's back in the van, and with nobody after him it drives off.
			if officer and officer.get("in_van") and _clear():
				_leave()
		Phase.LEAVING:
			if _drive_at >= 0.0:
				var k := clampf((clock - _drive_at) / DRIVE_OFF, 0.0, 1.0)
				# Pulling away from a standstill, gathering speed, nose first down the strip.
				van.position = SPOT + Vector3(0.0, 0.0, DRIVE_FROM * k * k)
				if _engine:
					_engine.volume_db = ENGINE_DB - ENGINE_FADE * k
				if k >= 1.0 and van.visible:
					van.visible = false
					if _engine:
						_engine.stop()
					events.append([tick, "the van gone"])
		Phase.HOME_OFF:
			var k := clampf(t / DRIVE_OFF, 0.0, 1.0)
			# Pulling away from a standstill, gathering speed, nose first (its +Z), as down the strip.
			van.transform = Transform3D(_home_at.basis, _home_at.origin + _home_at.basis.z * DRIVE_FROM * k * k)
			if _engine:
				_engine.volume_db = ENGINE_DB - ENGINE_FADE * k
				_engine.pitch_scale = IDLE_PITCH + OFF_PITCH * sqrt(k)
			if k >= 1.0:
				van.visible = false
				if _engine:
					_engine.stop()
				_to(Phase.HOME_GONE, "the van gone")
		Phase.GONE:
			if player and _out_past(player.global_position):
				_to(Phase.CAUGHT, "caught at the gate")
				if trap:
					trap.caught(player.global_position)
	# Since 20 Dec 2026 (the city's finale, step 2): his third net stuck, he's given up (officer.gd `gave_up`), and task 8
	# ticks on that tick, "Dodge the dogcatcher's net three times".
	if phase >= Phase.OPEN and officer and officer.get("gave_up") and tasks \
			and not tasks.is_done(CityTasks.FINALE[0].id):
		tasks.done(CityTasks.FINALE[0].id)
		events.append([tick, "dodged three"])
	if _ready_left >= 0.0:
		_ready_left -= delta
		if _ready_left < 0.0:
			if player:
				player.set("keys_held", false)
			if officer and officer.has_method("hunt"):
				officer.hunt()
			events.append([tick, "the round again"])
	_view_tick()
	_blink()


## The town's tasks all done, the dogs' among them since 19 Dec 2026 ("task 7, two dogs shut in the yards"): what
## brings the van.
func all_done() -> bool:
	if tasks == null:
		return false
	var town := tasks.list.filter(func(t: Dictionary) -> bool: return t.get("town", false))
	return not town.is_empty() and town.all(func(t: Dictionary) -> bool: return t.done)


## The van parked across the gate at once, the gate open and the officer at his post (the tests, the developer menu).
func park_now() -> void:
	van.visible = true
	park()
	_swing_gate(GATE_ANGLE)
	_to(Phase.OPEN, "the gate open")
	if officer and officer.has_method("come_out"):
		officer.come_out(OFFICER_IN, _barking_at(), true)


## Since 20 Dec 2026 (F1's "The gate: open", main.gd): the catcher given up and round the corner, the van gone and the
## gate open, at once, with no cutscene, no swell and no page. Task 8 ticks on the next tick, as he's given up.
func gate_now() -> void:
	park_now()
	if officer and officer.has_method("gate_now"):
		officer.gate_now()
	van.visible = false
	_solid(false)
	_go_dark()
	_to(Phase.GONE, "the van gone")


## Since 20 Dec 2026, home at his tree (home_ending.gd): parked at `at` (its nose its +Z), its headlights on, its light
## bar dark, its engine idling, drawn only.
func park_home(at: Transform3D) -> void:
	_home_at = at
	van.transform = at
	van.visible = true
	_solid(false)
	_go_dark()
	if _engine:
		_engine.volume_db = IDLE_DB
		_engine.pitch_scale = IDLE_PITCH
		_engine.play()
	_to(Phase.HOME, "parked by his tree")


## Since 20 Dec 2026: away from his tree, nose first, over DRIVE_OFF, its engine fading, and gone.
func drive_home_off() -> void:
	if phase != Phase.HOME:
		return
	if _engine:
		_engine.volume_db = ENGINE_DB
	_to(Phase.HOME_OFF, "the van drives off")


## Since 20 Dec 2026: caught for real in the fight, the round he lost in again (main.gd): no arrival; the van parked across
## the gate, open, the catcher at his post facing him, him FACE_OFF west of him; the keys held READY, then his, and the
## catcher hunting.
func fight_now(round: int) -> void:
	park_now()
	view = View.DONE
	var at := OFFICER_IN
	if officer:
		# His post (officer.gd POST; officer.gd preloads this script, so it's read off his).
		at = (officer.get_script() as Script).get_script_constant_map().get("POST", OFFICER_IN)
		officer.global_position = at
	var him := at - Vector3(FACE_OFF, 0.0, 0.0)
	if player:
		player.place(Vector3(him.x, 0.02, him.z))
		player.rotation.y = deg_to_rad(-90.0)
		player.set("keys_held", true)
	if officer and officer.has_method("fight_now"):
		officer.fight_now(round, him)
	_ready_left = READY
	events.append([tick, "the round %d again" % (round + 1)])


## His middle out past the wall's line by OUT_PAST, in the gateway.
static func _out_past(p: Vector3) -> bool:
	return p.x >= Town.EAST_WALL + OUT_PAST and p.z > Town.GATE_Z.x and p.z < Town.GATE_Z.y


## Pulled up: solid, task 8 on.
func park() -> void:
	van.position = SPOT
	_solid(true)
	if tasks:
		tasks.add_finale(CityTasks.FINALE[0])
	_to(Phase.PARKED, "parked")


## The hold is static (town_person.gd `on_hold`): gone with the level mid-arrival, it's let go of, so the next level's
## people aren't held.
func _exit_tree() -> void:
	if arriving():
		TownPerson.on_hold = false


## True while the arrival holds the game: the keys held, the camera on its way to the van, there, or on its way back.
func arriving() -> bool:
	return view in [View.THERE, View.HOLD, View.BACK]


## The gate: town.gd builds it on its own body, shut, its mesh a child of it; here it swings about its north post.
func _swing_gate(angle: float) -> void:
	if gate == null:
		return
	var post := Vector3(Town.EAST_WALL, 0.0, Town.GATE_Z.x)
	var turn := Basis(Vector3.UP, angle)
	gate.transform = Transform3D(turn, post - turn * post)
	# Swinging and open, it's solid to nothing: open, it lies along the lane's north side, by the fences.
	gate.collision_layer = 0


## Where the barking is: since 19 Dec 2026 the dogs shut in the yards (dogs.gd `barking_at`), or the lane's west.
func _barking_at() -> Vector3:
	if dogs and dogs.has_method("barking_at"):
		var at: Vector3 = dogs.barking_at()
		if at != Vector3.INF:
			return Vector3(at.x, 0.0, at.z)
	return Vector3(SPOT.x - 30.0, 0.0, SPOT.z)


# --- The arrival ------------------------------------------------------------------------------------------------------

## Nothing in the way of the arrival: nobody after him, and him on his own feet, not hopping, crawling or held. Till
## then the van waits, the town's tasks done.
func _clear() -> bool:
	if player == null:
		return true
	if player.is_hopping() or player.input_locked:
		return false
	for person: Node in get_tree().get_nodes_in_group("town_people"):
		if person.get("state") == TownPerson.State.CHASE:
			return false
	return true


## The keys held, the town on hold, and the camera on its way over to the van from where he is.
func _arrive() -> void:
	view = View.THERE
	view_at = clock
	_view_from = player.global_position if player else VIEW_AT
	if player:
		player.set("keys_held", true)
	TownPerson.on_hold = true
	if level:
		level.set("camera_focus_exact", true)
	_focus(_view_from)
	events.append([tick, "the camera to the van"])


## The arrival's camera, each tick: eased over, held on the van till the catcher's been out ARRIVE_HOLD, eased back to
## him; then the keys his again.
func _view_tick() -> void:
	if not arriving():
		return
	var t := clock - view_at
	match view:
		View.THERE:
			_focus(_view_from.lerp(VIEW_AT, smoothstep(0.0, 1.0, t / ARRIVE_EASE)))
			if t >= ARRIVE_EASE:
				view = View.HOLD
				view_at = clock
				if _leaving:
					_drive_off()
		View.HOLD:
			_focus(VIEW_AT)
			if _leaving and _drive_at >= 0.0 and clock - _drive_at >= DRIVE_OFF:
				view = View.BACK
				view_at = clock
				events.append([tick, "the camera back to him"])
			elif not _leaving and _out_at >= 0.0 and clock - _out_at >= ARRIVE_HOLD:
				view = View.BACK
				view_at = clock
				events.append([tick, "the camera back to him"])
		View.BACK:
			var him := player.global_position if player else VIEW_AT
			_focus(VIEW_AT.lerp(him, smoothstep(0.0, 1.0, t / ARRIVE_EASE)))
			if t >= ARRIVE_EASE:
				_arrived()


## The camera his again, the keys his, the town off hold.
func _arrived() -> void:
	view = View.DONE
	if level:
		level.set("camera_focus", null)
		level.set("camera_focus_exact", false)
	if player:
		player.set("keys_held", false)
	TownPerson.on_hold = false
	events.append([tick, "the keys his again"])
	if _leaving:
		_left()
		return
	# Since 20 Dec 2026 (step 2), the catcher after him from here (officer.gd `hunt`).
	if officer and officer.has_method("hunt"):
		officer.hunt()


## Since 20 Dec 2026 (the open gate): the catcher back in the van, the drive off's cutscene: the keys held, the town on
## hold, and the camera on its way over to the van from where he is.
func _leave() -> void:
	_leaving = true
	_to(Phase.LEAVING, "the van leaving")
	view = View.THERE
	view_at = clock
	_view_from = player.global_position if player else VIEW_AT
	if player:
		player.set("keys_held", true)
	TownPerson.on_hold = true
	if level:
		level.set("camera_focus_exact", true)
	_focus(_view_from)
	events.append([tick, "the camera to the van"])


## The camera there: it pulls away, its engine on, its light bar dark, drawn only.
func _drive_off() -> void:
	_drive_at = clock
	_solid(false)
	_go_dark()
	if _engine:
		_engine.volume_db = ENGINE_DB
		_engine.play()
	events.append([tick, "the van drives off"])


func _go_dark() -> void:
	_dark = true
	for lamp: MeshInstance3D in _bar:
		lamp.visible = false
	if _glow:
		_glow.visible = false


## Gone, the camera back on him and the keys his: safe, the music up, the TO DO page up once, all crossed off.
func _left() -> void:
	_to(Phase.GONE, "safe")
	if level and level.has_method("city_music_swell"):
		level.city_music_swell(SWELL_DB, SWELL_IN)
	var plan: Control = level.get("_plan") if level else null
	if plan and not plan.open:
		plan.toggle()
		_page_left = CityArrival.PAGE_UP
		events.append([tick, "the page up"])


## The page's time up is on the clock, as the page's own is (plan_note.gd runs on real time, as city_arrival.gd's).
func _process(delta: float) -> void:
	if _page_left < 0.0:
		return
	var plan: Control = level.get("_plan") if level else null
	if plan == null or not plan.open:
		_page_left = -1.0
		return
	_page_left -= delta
	if _page_left <= 0.0:
		_page_left = -1.0
		plan.toggle()


func _focus(at: Vector3) -> void:
	if level:
		level.set("camera_focus", Vector3(at.x, 0.0, at.z))


func _to(to: Phase, what: String) -> void:
	phase = to
	phase_at = clock
	events.append([tick, what])


# --- The van ---------------------------------------------------------------------------------------------------------

## Its colliders, moving with it: under it on layer 1 (since 20 Dec 2026; till then on the gap's layer, solid to him but
## while he sneaked, and always to everyone else), its wheels on layer 1, and its whole bulk on SKIRT_LAYER for the
## torch.
func _build_bodies() -> void:
	under = _body("VanUnder", 1)
	_shape(under, Vector3(0.0, (UNDER_TALL - 0.3) * 0.5, 0.0), Vector3(SIZE.x, UNDER_TALL + 0.3, SIZE.z))
	skirt = _body("VanSkirt", SKIRT_LAYER)
	_shape(skirt, Vector3(0.0, SIZE.y * 0.5, 0.0), SIZE)
	wheels = _body("VanWheels", 1)
	for z: float in WHEEL_Z:
		for side: float in [1.0, -1.0]:
			_shape(wheels, Vector3(side * (WHEEL_X + 0.0), WHEEL, z), Vector3(0.3, WHEEL * 2.0, WHEEL * 2.0))


func _body(called: String, layer: int) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = called
	body.collision_layer = layer
	body.collision_mask = 0
	body.set_meta("layer", layer)
	van.add_child(body)
	return body


func _shape(body: StaticBody3D, at: Vector3, size: Vector3) -> void:
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	col.position = at
	body.add_child(col)


## Solid once it's parked; while it drives, it's drawn only.
func _solid(on: bool) -> void:
	for body: StaticBody3D in [under, skirt, wheels]:
		body.collision_layer = int(body.get_meta("layer")) if on else 0


## A white van, low-poly: its box, a lower cab at its nose with a dark windscreen and side windows, a dark rocker along
## its sides, bumpers, four wheels, a paw on each side (the canvas's "white with a paw on its side") with "Animal Control"
## under it, an amber light bar on its roof, headlights and tail lights. Its nose is its +Z.
func _build_van() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := SIZE.x
	var half := SIZE.z * 0.5
	var cab := 0.95
	var box_l := SIZE.z - cab
	# Its box, from its back to its cab.
	_add(st, Vector3(0.0, (CLEAR + SIZE.y) * 0.5, -half + box_l * 0.5), Vector3(w, SIZE.y - CLEAR, box_l), WHITE)
	# Its cab: lower, with its windscreen and side windows.
	var cab_top := 1.95
	var cab_z := half - cab * 0.5
	_add(st, Vector3(0.0, (CLEAR + cab_top) * 0.5, cab_z), Vector3(w, cab_top - CLEAR, cab), WHITE)
	_add(st, Vector3(0.0, 1.62, half - 0.3), Vector3(w * 0.86, 0.5, 0.62), GLASS)
	for side: float in [1.0, -1.0]:
		_add(st, Vector3(side * (w * 0.5 + 0.005), 1.6, cab_z - 0.02), Vector3(0.02, 0.42, cab * 0.7), GLASS)
	# A dark rocker along its sides and bumpers at each end.
	for side: float in [1.0, -1.0]:
		_add(st, Vector3(side * (w * 0.5 + 0.006), CLEAR + 0.1, 0.0), Vector3(0.02, 0.2, SIZE.z * 0.98), TRIM)
	for end: float in [1.0, -1.0]:
		_add(st, Vector3(0.0, CLEAR + 0.12, end * (half + 0.04)), Vector3(w * 0.98, 0.22, 0.1), TRIM)
	# Its back doors' seam.
	_add(st, Vector3(0.0, (CLEAR + SIZE.y) * 0.5, -half - 0.006), Vector3(0.03, SIZE.y - CLEAR - 0.2, 0.02), TRIM)
	# Its wheels, eight-sided, capped on their outer side.
	for z: float in WHEEL_Z:
		for side: float in [1.0, -1.0]:
			var x := side * WHEEL_X
			LowPoly.add_tube(st, [Vector3(x - side * 0.14, WHEEL, z), Vector3(x + side * 0.16, WHEEL, z)],
				[WHEEL, WHEEL], 8, LowPoly.solid(TRIM))
	# A paw on each side: its pad and four toes, discs standing just off the side.
	for side: float in [1.0, -1.0]:
		var x := side * (w * 0.5 + 0.012)
		var out := Vector3(side * 0.01, 0.0, 0.0)
		var pad := Vector3(x, 1.35, -0.6)
		LowPoly.add_tube(st, [pad, pad + out], [0.3, 0.3], 12, LowPoly.solid(PAW))
		for toe: Vector2 in [Vector2(-0.33, 0.27), Vector2(-0.12, 0.42), Vector2(0.12, 0.42), Vector2(0.33, 0.27)]:
			var at := Vector3(x, pad.y + toe.y, pad.z + toe.x)
			LowPoly.add_tube(st, [at, at + out], [0.1, 0.1], 10, LowPoly.solid(PAW))
	# The light bar on its roof, over its cab's back.
	_add(st, Vector3(0.0, SIZE.y + 0.04, half - cab - 0.3), Vector3(w * 0.7, 0.08, 0.3), TRIM)
	var shell := MeshInstance3D.new()
	shell.name = "VanBody"
	shell.mesh = LowPoly.commit(st)
	van.add_child(shell)
	for side: float in [1.0, -1.0]:
		var lamp := _lamp(Vector3(side * w * 0.2, SIZE.y + 0.15, half - cab - 0.3), Vector3(w * 0.3, 0.14, 0.26), AMBER)
		_bar.append(lamp)
		_lamp(Vector3(side * w * 0.33, 1.0, half + 0.095), Vector3(0.32, 0.14, 0.02), HEAD)
		_lamp(Vector3(side * w * 0.42, 1.0, -half - 0.02), Vector3(0.16, 0.3, 0.02), TAIL)
		var words := Label3D.new()
		words.name = "AnimalControl"
		words.text = "Animal Control"
		words.font = TitleMenu.FONT
		words.font_size = 96
		words.pixel_size = 0.0045
		words.modulate = PAW
		words.outline_size = 0
		words.double_sided = false
		words.shaded = true
		words.position = Vector3(side * (w * 0.5 + 0.02), 0.95, -0.6)
		words.rotation.y = side * PI * 0.5
		van.add_child(words)
	for side: float in [1.0, -1.0]:
		var beam := SpotLight3D.new()
		beam.light_color = HEAD
		beam.light_energy = 2.0
		beam.spot_range = 12.0
		beam.spot_angle = 24.0
		beam.shadow_enabled = false
		beam.position = Vector3(side * w * 0.33, 1.0, half + 0.2)
		beam.rotation = Vector3(-0.12, PI, 0.0)
		van.add_child(beam)
	if ResourceLoader.exists(ENGINE_SOUND):
		_engine = AudioStreamPlayer3D.new()
		_engine.name = "Engine"
		_engine.stream = load(ENGINE_SOUND)
		_engine.bus = "SFX"
		_engine.volume_db = ENGINE_DB
		_engine.unit_size = ENGINE_NEAR
		_engine.max_distance = ENGINE_FAR
		_engine.position = Vector3(0.0, 1.0, 0.0)
		van.add_child(_engine)
	var glow := OmniLight3D.new()
	glow.name = "BarGlow"
	glow.light_color = AMBER
	glow.light_energy = 0.8
	glow.omni_range = 5.0
	glow.shadow_enabled = false
	glow.position = Vector3(0.0, SIZE.y + 0.4, half - cab - 0.3)
	van.add_child(glow)
	_glow = glow


func _add(st: SurfaceTool, at: Vector3, size: Vector3, color: Color) -> void:
	LowPoly.add_box(st, Transform3D(Basis(), at), size, color)


func _lamp(at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var lamp := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = color
	box.material = glow
	lamp.mesh = box
	lamp.position = at
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	van.add_child(lamp)
	return lamp


## The light bar's two halves lit in turn while it's out.
func _blink() -> void:
	if _bar.size() < 2 or not van.visible or _dark:
		return
	var first := int(clock / BLINK) % 2 == 0
	_bar[0].visible = first
	_bar[1].visible = not first

extends Node3D
## The city's highway traffic (CHANGE-BRIEF.md, revised 17 Dec 2026: "what phase 2 of the city builds, its first piece, the
## traffic"; Level 2's revision of 16 Dec 2026, "Level 2, the city, from where the roll leaves him", its C5, C8 and C9 and
## "The numbers"). The author: "on the highway there should be cars going past constly so its a bit diffcult to go past".
##
## Cars always going past in all four lanes, both carriageways: southbound out of the north bore and into the south one,
## northbound the other way, each lane at its own speed, the slow northbound lane trucks. Each lane keeps a timetable on
## the physics tick (`timetable`): the tick each car comes out of its bore's dark, a gap of GAP after the one before, drawn
## from a generator seeded by the lane, so it's the same at every frame rate (C8) and every run. As the city opens the
## road's already full, as if the traffic had run since FIRST.
##
## The cars are Level 1's (road_car.gd), told their speed, their grey and their way; each is placed only by itself, on the
## physics tick, once it's put on the road here. This decides only what the traffic does: when a car comes, and when one
## hits him. A car within HIT_REACH of him on a lane hits him (C9), and so does a step into a bore (C5: a honk and a
## tumble back, not an invisible wall). He's bowled back onto the last strip he stood on, the verge, the median (its side
## of the barrier) or the east side (player.gd `knock_back`, he's moved only by player.gd), and honked at, if the horn's on
## disk (road_car.gd HORN_SOUND). Nothing hurts him.
##
## Since 17 Dec 2026 (CHANGE-BRIEF.md, "a car about to hit him startles him back one lane"; the author: "when the car is
## abt to hit the raccoon can we use the scared aimation we have for it and it bounces back one lane"): a car startles him
## as it's about to hit him, its outline SCARE_AHEAD of its speed on ahead of it within HIT_REACH of him, and he leaps one
## lane back toward the last strip he stood on (`back_x`): in a carriageway's far lane, into its near lane, where a car can
## startle him again, onto the strip; in its near lane, onto the strip, as before. He's bowled back curled up in his
## roll ball, as before (player.gd `knock_back`; his startle leap for a while that day, and back to the roll at the
## author's word: "revert bacj to roll for the highyway"). A step into a bore still lands him on the last strip he stood
## on.
##
## Since 17 Dec 2026 the cars are heard (CHANGE-BRIEF.md, "what phase 2 of the city builds, its third piece, the cars'
## sounds"): each gets its engine (a car's or a truck's), where in the loop it starts, its own horn (one of three cars',
## or the trucks' air horn), and, for HONK_CHANCE of them, a point on the open road where it honks on its own: all drawn
## from a generator seeded by the car's lane and the tick it comes out (`sounds_of`), so each car sounds the same in every
## run and at every frame rate. The sounds decide nothing.
##
## Built by main.gd `_ready_city()`, as a child of the city (city.gd), in its coordinates: x east, z south, the road's near
## edge x 0.

signal hit(car: Node3D)

const RoadCar := preload("res://scripts/road_car.gd")
const City := preload("res://scripts/city.gd")
const Player := preload("res://scripts/player.gd")

const ROAD := City.ROAD
const MEDIAN := City.MEDIAN
## The four lanes, west to east: southbound's slow and fast lanes, northbound's fast and slow; each one's middle (x, m), its
## speed (m/s, the brief's), its way (1 south, −1 north), and whether it's trucks (the 8 m/s lane, "the trucks'").
const LANE_X := [ROAD * 0.25, ROAD * 0.75, ROAD + MEDIAN + ROAD * 0.25, ROAD + MEDIAN + ROAD * 0.75]
const SPEEDS := [10.0, 12.0, 9.5, 8.0]
const WAYS := [1, 1, -1, -1]
const TRUCKS := [false, false, false, true]
## From one car's coming out of its bore to the next's, in the same lane (s): the brief's 2.5 to 5 s.
const GAP := Vector2(2.5, 5.0)
## The timetable's seed (a lane's is SEED + its number times SEED_STEP), and the tick it's run from, so the road is full
## by tick 0: longer ago than the slowest takes from bore to bore (the trucks', 8.6 s).
const SEED := 1717
const SEED_STEP := 7919
const FIRST := -600
## How thick each bore's dark end is (city.gd's portal), which a car drives through to be gone.
const DARK := 0.5
## A car hits him once its outline on the road comes within this of his middle (m): about his own half length.
const HIT_REACH := 0.3
## Since 17 Dec 2026, a car about to hit him startles him: its outline stretched on ahead of it by this much of its speed
## (s), as well as within HIT_REACH. Its side's reach is as it was, so a car still passes him on the line between two lanes.
const SCARE_AHEAD := 0.15
## The strips he can stand on, west to east: the verge, the median either side of its barrier, and the east side (the
## shoulder and the east verge). Hit, he lands on the last he stood on, LAND_X across it (m): the verge's and the east
## side's 0.5 m off the lane, the median's 0.4 m (it's 0.75 m from the lane to the barrier).
enum Strip { VERGE, MEDIAN_WEST, MEDIAN_EAST, EAST }
const LAND_X := [-0.5, ROAD + 0.4, ROAD + MEDIAN - 0.4, ROAD * 2.0 + MEDIAN + 0.5]
## Hit in a bore, or on a lane near a portal, he lands this far out of it (m).
const OUT_OF_BORE := 1.5
## Since 17 Dec 2026, the cars' sounds (design/sfx/make_car_sounds.py): the engines' loops (each LOOP long), the cars'
## three horns and the trucks', the horn a bore honks with, the share of cars that honk on their own as they go, and how
## far they drive from their bore's dark before and till they might (m: out on the open road, past its portal).
const CAR_ENGINE := "res://assets/audio/sfx/car-engine.wav"
const TRUCK_ENGINE := "res://assets/audio/sfx/truck-engine.wav"
const ENGINE_LOOP := 2.0
const CAR_HORNS := ["res://assets/audio/sfx/car-horn-1.wav", "res://assets/audio/sfx/car-horn-2.wav",
	"res://assets/audio/sfx/car-horn-3.wav"]
const TRUCK_HORN := "res://assets/audio/sfx/truck-horn.wav"
const BORE_HORN := "res://assets/audio/sfx/car-horn-3.wav"
const HONK_CHANCE := 0.2
const HONK_FROM := City.BORE_DEEP + 3.0
const HONK_TILL := City.BORE_DEEP + (City.SOUTH - City.NORTH) - 3.0
const SOUND_SEED := 2929
## Their greys, Level 1's blue-grey first, taken in turn down each lane's timetable.
const GREYS := [Color("8796a2"), Color("9b9b96"), Color("70757a"), Color("b3b2ab"), Color("5f6468")]

## Set by a test that measures the city with no traffic (tests/test_city_ground.gd): no cars, and nothing hits him.
static var held_off := false

## Who it can hit (player.gd), set by main.gd.
var player: Player
## The physics ticks since it was built, the timetable's clock.
var tick := 0
## The cars on the road now (road_car.gd), each with its lane ("lane") and the tick it came out of its bore ("out").
var traffic: Array[RoadCar] = []
## How many times he's been hit, the last strip he stood on (Strip), and the last hit: its tick, the car's name ("" in a
## bore), where he was and where he's bowled back to, and from which strip.
var hits := 0
var last_strip := Strip.VERGE
var last_hit := {}

var _rngs: Array[RandomNumberGenerator] = []
var _next := PackedInt32Array()
var _count := PackedInt32Array()
var _horn: AudioStreamPlayer3D
## Since 17 Dec 2026 (the author: "also passing the hightway the car horns should stop"): whether he's past the town
## fence, the highway behind him, so no car honks on its own (road_car.gd `quiet`). Back through it, they do again.
var _quiet := false


## A lane's timetable's generator.
static func _rng(lane: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED + lane * SEED_STEP
	return rng


## The first car's tick, from FIRST.
static func _first(rng: RandomNumberGenerator) -> int:
	return FIRST + roundi(rng.randf_range(0.0, GAP.y) * Engine.physics_ticks_per_second)


## The next gap (ticks).
static func _gap(rng: RandomNumberGenerator) -> int:
	return roundi(rng.randf_range(GAP.x, GAP.y) * Engine.physics_ticks_per_second)


## Lane `lane`'s timetable: the tick each of its cars comes out of its bore's dark, from FIRST up to `upto`.
static func timetable(lane: int, upto: int) -> PackedInt32Array:
	var rng := _rng(lane)
	var out := PackedInt32Array()
	var s := _first(rng)
	while s <= upto:
		out.append(s)
		s += _gap(rng)
	return out


## Since 17 Dec 2026: how the car of lane `lane` out on tick `out` sounds: {engine, from, horn, honk_at}, its engine's loop
## and how far into it it starts (s), its horn, and how far it drives from its bore's dark before it honks on its own (m,
## −1 if it doesn't). Drawn from a generator seeded by the two, in that order, so it's the same every time.
static func sounds_of(lane: int, out: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = SOUND_SEED + lane * SEED_STEP + out * 31
	var from := rng.randf() * ENGINE_LOOP
	var horn: String = TRUCK_HORN if TRUCKS[lane] else CAR_HORNS[rng.randi() % CAR_HORNS.size()]
	var honks := rng.randf() < HONK_CHANCE
	var at := rng.randf_range(HONK_FROM, HONK_TILL)
	return {"engine": TRUCK_ENGINE if TRUCKS[lane] else CAR_ENGINE, "from": from, "horn": horn,
		"honk_at": at if honks else -1.0}


## How long a car of lane `lane` is (m).
static func length_of(lane: int) -> float:
	return RoadCar.TRUCK.y if TRUCKS[lane] else RoadCar.LENGTH


## How wide (m).
static func width_of(lane: int) -> float:
	return RoadCar.TRUCK.x if TRUCKS[lane] else RoadCar.WIDTH


## Where a car of lane `lane` comes out: its bore's dark end (z), its front there.
static func entry(lane: int) -> float:
	return City.NORTH - City.BORE_DEEP if WAYS[lane] > 0 else City.SOUTH + City.BORE_DEEP


## How far it drives, from its front at one dark end till it's through the other (m).
static func drive(lane: int) -> float:
	return (City.SOUTH + City.BORE_DEEP) - (City.NORTH - City.BORE_DEEP) + DARK + length_of(lane)


## Where the middle of a car of lane `lane`, out of its bore on tick `out`, is (z) after tick `tick`.
static func z_at(lane: int, out: int, tick_now: int) -> float:
	var way: int = WAYS[lane]
	var speed: float = SPEEDS[lane]
	return entry(lane) - way * length_of(lane) * 0.5 + way * speed * (tick_now - out) / float(Engine.physics_ticks_per_second)


## The strip at `x` (Strip), or −1 on a lane.
static func strip_at(x: float) -> int:
	if x < 0.0:
		return Strip.VERGE
	if x >= ROAD and x < ROAD + MEDIAN * 0.5:
		return Strip.MEDIAN_WEST
	if x >= ROAD + MEDIAN * 0.5 and x <= ROAD + MEDIAN:
		return Strip.MEDIAN_EAST
	if x > ROAD * 2.0 + MEDIAN:
		return Strip.EAST
	return -1


## The lane at `x`, or −1 off the lanes.
static func lane_at(x: float) -> int:
	if strip_at(x) >= 0:
		return -1
	if x < ROAD:
		return 0 if x < ROAD * 0.5 else 1
	return 2 if x < ROAD + MEDIAN + ROAD * 0.5 else 3


## Since 17 Dec 2026, for the warning marks (car_marks.gd): the tick lane `lane`'s next car comes out of its bore's dark, or
## −1 with no traffic. Its gaps are longer than a mark's time (WARN), so it's the only car still to come that can have one.
func next_out(lane: int) -> int:
	return _next[lane] if lane < _next.size() else -1


## True if `p` is past a portal's face on the highway's side of the fence: in a bore.
static func in_bore(p: Vector3) -> bool:
	return (p.z < City.NORTH or p.z > City.SOUTH) and p.x < City.fence_x()


func _ready() -> void:
	# After the cars and him, each tick: a car put on the road on a tick first moves on the next, and a hit is judged on
	# where both are after it.
	process_physics_priority = 10
	if held_off:
		set_physics_process(false)
		return
	if ResourceLoader.exists(BORE_HORN):
		_horn = AudioStreamPlayer3D.new()
		_horn.stream = load(BORE_HORN)
		_horn.bus = "SFX"
		_horn.volume_db = RoadCar.HORN_DB
		add_child(_horn)
	for lane in LANE_X.size():
		var rng := _rng(lane)
		var s := _first(rng)
		_count.append(0)
		# The cars out before tick 0 still on the road: on it now, where the timetable has them.
		while s <= tick:
			if SPEEDS[lane] * (tick - s) / float(Engine.physics_ticks_per_second) < drive(lane):
				_spawn(lane, s)
			_count[lane] += 1
			s += _gap(rng)
		_rngs.append(rng)
		_next.append(s)


func _physics_process(_delta: float) -> void:
	tick += 1
	for lane in LANE_X.size():
		while tick >= _next[lane]:
			_spawn(lane, _next[lane])
			_count[lane] += 1
			_next[lane] += _gap(_rngs[lane])
	# A car gone this tick (it's freed at the frame's end) is off the road now.
	var still: Array[RoadCar] = []
	for car: RoadCar in traffic:
		if not car.is_queued_for_deletion():
			still.append(car)
	traffic = still
	var quiet := player != null and player.global_position.x > City.fence_x()
	if quiet != _quiet:
		_quiet = quiet
		for car: RoadCar in traffic:
			car.quiet = quiet
	_check_hit()


## A car of lane `lane`, out of its bore on tick `out`, put on the road where the timetable has it now.
func _spawn(lane: int, out: int) -> void:
	var car := RoadCar.new()
	car.name = "Car%d_%d" % [lane, _count[lane]]
	car.speed = SPEEDS[lane]
	car.truck = TRUCKS[lane]
	car.paint = GREYS[_count[lane] % GREYS.size()]
	car.horn_at_start = false
	var driven: float = SPEEDS[lane] * (tick - out) / float(Engine.physics_ticks_per_second)
	car.gone = drive(lane) - driven
	# Its sounds; on the road already as the city opens, it's driven `driven` of the way to where it honks.
	var sounds := sounds_of(lane, out)
	car.engine_sound = sounds.engine
	car.engine_from = sounds.from
	car.horn_sound = sounds.horn
	car.honk_at = sounds.honk_at - driven if sounds.honk_at > driven else -1.0
	car.set_meta("lane", lane)
	car.set_meta("out", out)
	# Southbound it drives along +z as built; northbound turned round, exactly. Placed before it's added, so it's where it
	# is as it starts (its engine's pitch is worked out from there).
	var turn := Basis() if WAYS[lane] > 0 else Basis(Vector3.LEFT, Vector3.UP, Vector3.FORWARD)
	car.transform = global_transform.affine_inverse() * Transform3D(turn, Vector3(LANE_X[lane], 0.0, z_at(lane, out, tick)))
	car.quiet = _quiet
	add_child(car)
	car.reset_physics_interpolation()
	traffic.append(car)


## On a strip, it's the last he stood on. On a lane, a car within HIT_REACH hits him; in a bore, the bore does.
func _check_hit() -> void:
	if player == null or player.is_hopping() or player.resting or player.climbing or player.rolling:
		return
	var p := player.global_position
	var strip := strip_at(p.x)
	if strip >= 0 and not in_bore(p):
		last_strip = strip
		return
	if in_bore(p):
		_hit(null, p)
		return
	for car: RoadCar in traffic:
		if car.reach_to(p, car.speed * SCARE_AHEAD) < HIT_REACH and p.y < car.height:
			_hit(car, p)
			return


## Since 17 Dec 2026: where across the road (x) he leaps to, startled at `x` with `strip` the last strip he stood on: the
## middle of the lane beside his, on its way to the strip, in the same carriageway; else, in the lane next to the strip or
## off the lanes, the strip, LAND_X across it.
static func back_x(x: float, strip: int) -> float:
	var home: float = LAND_X[strip]
	var lane := lane_at(x)
	if lane < 0:
		return home
	var next := lane + (-1 if home < x else 1)
	if next < 0 or next >= LANE_X.size() or (next < 2) != (lane < 2):
		return home
	var next_x: float = LANE_X[next]
	if (next_x - x) * (home - next_x) <= 0.0:
		return home
	return next_x


## Hit at `p`, by `car` (null: in a bore): honked at and bowled back one lane toward the last strip he stood on
## (`back_x`), level with where he was, out of the bores; in a bore, onto that strip.
func _hit(car: RoadCar, p: Vector3) -> void:
	var across: float = back_x(p.x, last_strip) if car else float(LAND_X[last_strip])
	var to := Vector3(across, 0.02, clampf(p.z, City.NORTH + OUT_OF_BORE, City.SOUTH - OUT_OF_BORE))
	hits += 1
	last_hit = {"tick": tick, "car": String(car.name) if car else "", "at": p, "to": to, "strip": last_strip,
		"gap": car.reach_to(p) if car else 0.0}
	player.knock_back(to)
	if car:
		car.honk()
	elif _horn:
		_horn.global_position = p
		_horn.play()
	hit.emit(car)

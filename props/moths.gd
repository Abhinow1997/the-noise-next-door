extends Node3D
## The moth over the campfire (CHANGE-BRIEF.md, revision of 22 Nov 2026, "one moth, on my own
## low-poly sheet, over the fire"; first built as four pixel-art moths on 21 Nov): one Sprite3D on
## the author's low-poly sheet (assets/sprites/moth_lowpoly/moth_lowpoly.png, 2 x 2 cells), 0.15 m
## across its spread wings, billboarded with smooth filtering, fluttering to `flutter`
## (animations/moth_flutter.tres) on its own AnimationPlayer. Its job, in the author's words (22 Nov
## 2026): "he helps user navigate to the main area" (guide(), below). Over the fire afterwards it
## still shows the fire's on, a side effect (its first job, 21 Nov: "an indicator of the fire being
## on, and like surveillance being on").
## This is its driver, presentation only. It reads the fire (camp_fire.gd burning()) and writes
## nothing in the game. One writer to each animated node:
##   - the moth's Sprite3D `frame`: its own AnimationPlayer only;
##   - the AnimationPlayer: this script only, which plays `flutter` on it once, from half a frame
##     in, so at 24 and 60 fps its wrap doesn't land exactly on the clip's length (where the
##     engine shows the last cell: TEST-REPORT.md, the cycle seam);
##   - the pivot above the moth (its circle over the fire), the root's place while it's on its
##     own, and the root's `visible`: this script only.
## Since 22 Nov 2026, at the author's request, it's also his guide on a New Game: "let the moth be
## the one who guides the raccoon to the particular campsite, and it can be like an annoying, like
## a fly ... it can come to the raccoon, but it should be always like away from it. Raccoon should
## not be able to catch it, if just trying to sit on his head or something. But as soon as the
## raccoon moves, we can take it away and guide it towards the campsite." main.gd calls guide()
## until he first reaches the camp ("Investigate the music"). Still presentation only: it reads
## where he is, the trail and the task, and writes nothing in the game.
##   - Once he's out of the hollow, it flutters in from the trees.
##   - While he's still, it buzzes round his head and every so often dips as if to land on it,
##     then darts off. It never comes within MIN_REACH of his head.
##   - As soon as he moves, it flies ahead of him along the trail (forest.gd TRAIL_POINTS) toward
##     the camp, never more than LEASH from him; since 26 Nov 2026 wandering as it goes, and now and
##     then coming back round him (LEAD_* and the rest, below).
##   - Once he's reached the camp, it flies to the fire and is the fire's moth from then on: over
##     the flames while it burns, gone while it's out.
## Since 23 Nov 2026 (scripts/camp_finale.gd, the chase out of the camp with the camper's beanie),
## guide_along() leads him the same way along another path, till it's told he's there; then it goes
## back to the fire. Since 14 Dec 2026 (the chase's run downhill, CHANGE-BRIEF.md, "the trunk raised
## to 0.6 m"), it can be given how high the open air goes over the way: under the run's fallen trunk
## it ducks under the log, DUCK under its underside, and rises again past it.
## Built on 21 Nov 2026 by Claude Code; one moth on the new sheet, and the guide, since 22 Nov 2026.

const Forest := preload("res://scripts/forest.gd")

## The moth's circle: how far out from the fire's middle (m), how high its middle (m, with its
## bob), how fast it goes round (rad/s; the sign is which way), where round it starts (rad), and
## where in the flutter it starts (s; the clip is 6/24 s): half a frame, 1/48 s.
const CIRCLES := [
	[0.4, 1.2, 1.4, 0.0, 1.0 / 48.0],
]
## How far it bobs up and down as it circles (m), and how fast (rad/s).
const BOB := 0.05
const BOB_SPEED := 5.0

## The guide: where the way starts (by his tree, x and z; then the trail), how far from him it lets
## itself get (m), how close to his head it ever comes (m), where his head is (m above his feet), and
## how fast it can fly (m/s; he runs at 4).
const WAY_START := Vector2(0.0, 3.4)
const LEASH := 4.5
const MIN_REACH := 0.25
const HEAD := 0.42
const MAX_SPEED := 6.5
## Under something low over the way (guide_along()'s `ceiling`): how far under it its middle keeps (m):
## half its spread wings and a little.
const DUCK := 0.12
## Buzzing round his head: how far out (m), how high over it (m), how fast round (rad/s), how often
## it dips as if to land (s) and for how long, and how far out it darts after (m).
const BUZZ_RADIUS := 0.42
const BUZZ_HIGH := 0.18
const BUZZ_SPIN := 3.2
const DIP_EVERY := 2.4
const DIP_TIME := 0.45
const DART_RADIUS := 0.8
## He counts as moving above MOVING m/s.
const MOVING := 0.4
## Leading him, since 26 Nov 2026 (the author: "the moth that shows us the line to the campsite is very
## straight line. It needs to do a little bit more, like feel a bit natural, like a moth in terms of
## going randomly here or there, but eventually, sort of going coming to or guiding the user. It feels
## all very much on the right hand side, always on the screen"). Before, it sat 3 m on along the trail
## and 0.95 m up, give or take 5 cm, so with the trail running east it stayed 2.6 m right of him on the
## screen. Now it wanders, and the way to the camp is only where it drifts on the whole:
##   - how far ahead of him on the way it is drifts, slowly, between LEAD_NEAR and LEAD_FAR (m);
##   - it strays off the way to either side, up to STRAY (m), and drifts between LEAD_LOW and
##     LEAD_HIGH over the ground (m);
##   - each of those three drifts on two slow waves of its own (WAVES, rad/s), so they never line up;
##   - it flits: every FLIT_EVERY seconds (a range) it darts to a new spot up to FLIT (m) off;
##   - every VISIT_EVERY seconds (a range) it comes back to him and goes once round his head
##     (VISIT_TIME, VISIT_RADIUS out, VISIT_HIGH over it), and flies on ahead again;
##   - it swings after all that on a softer spring than it buzzes him on (LEAD_STIFF, LEAD_DAMP), so it
##     swoops and overshoots a little, as a moth does; it aims on ahead by as much as that spring would
##     lag behind him, so running he's still led, not caught up with.
## Its own random numbers (SEED), so nothing else in the game draws different ones.
const LEAD_NEAR := 0.5
const LEAD_FAR := 2.2
const STRAY := 1.2
const LEAD_LOW := 0.55
const LEAD_HIGH := 1.3
const WAVES := [Vector2(0.57, 1.43), Vector2(0.47, 1.13), Vector2(0.59, 1.37)]
const FLIT := 0.35
const FLIT_EVERY := Vector2(0.25, 0.7)
const VISIT_EVERY := Vector2(3.0, 5.5)
const VISIT_TIME := 1.6
const VISIT_RADIUS := 0.55
const VISIT_HIGH := 0.2
const LEAD_STIFF := 7.0
const LEAD_DAMP := 0.6
const SEED := 2611
## Where it flutters in from, off to the side in the trees (m from him).
const COMES_FROM := Vector3(2.5, 1.6, -3.0)

## Set before it's added (main.gd): the campfire it reads.
var fire: Node3D
## Since 17 Dec 2026 (CHANGE-BRIEF.md, "what phase 2 of the city builds, the moth at the streetlight"), `fire` is whatever
## it circles: the campfire in Level 1, the back lane's streetlight in Level 2 (town.gd `streetlight`, street_lamp.gd,
## whose burning() is always true).

enum Mode { FIRE, GUIDE, TO_FIRE }

var _pivots: Array[Node3D] = []
var _t := 0.0
var _mode := Mode.FIRE
var _player: Node3D
var _tasks: Object
var _way := PackedVector2Array()
## True once he's where it's leading him (guide: the camp reached; guide_along: what it's given).
var _done := Callable()
## How high the open air goes over a point on the ground (x and z), from guide_along(): none on the
## trail.
var _ceiling := Callable()
var _out := false
## Where it flutters in from, from him, as it starts guiding (COMES_FROM, or guide_along()'s `comes_from`).
var _comes_from := COMES_FROM
var _pos := Vector3.ZERO
var _vel := Vector3.ZERO
var _last_at := Vector3.ZERO
var _speed := 0.0
var _moving := false
var _since := 0.0
var _orbit := 0.0
var _dip_clock := 0.0
## Leading him (LEAD_* and the rest above): its random numbers, its waves' phases, its flit (where to
## and how long till the next), and its visits back to him (how long till the next, how far through
## one, where round his head it started and which way it goes).
var _rng := RandomNumberGenerator.new()
var _phases := PackedFloat32Array()
var _flit := Vector3.ZERO
var _flit_left := 0.0
var _visit_left := 0.0
var _visit_t := -1.0
var _visit_from := 0.0
var _visit_way := 1.0
## How fast and which way he's going over the ground (m/s), smoothed.
var _going := Vector3.ZERO


func _ready() -> void:
	# Placed every frame in _process, so not interpolated between physics ticks.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in CIRCLES.size():
		var pivot := get_node("Pivot%d" % i) as Node3D
		_pivots.append(pivot)
		var anim := pivot.get_node("Moth/AnimationPlayer") as AnimationPlayer
		anim.play("flutter")
		anim.seek(CIRCLES[i][4], true)
	_follow(0.0)


func _process(delta: float) -> void:
	match _mode:
		Mode.FIRE:
			_follow(delta)
		Mode.GUIDE:
			_guide(delta)
		Mode.TO_FIRE:
			_to_fire(delta)


## Over the fire, shown while it burns, the moth on its circle.
func _follow(delta: float) -> void:
	if fire == null:
		visible = false
		return
	global_position = fire.global_position
	visible = fire.call("burning")
	_t += delta
	for i in _pivots.size():
		var c: Array = CIRCLES[i]
		var a: float = c[3] + c[2] * _t
		_pivots[i].position = Vector3(cos(a) * c[0], c[1] + BOB * sin(BOB_SPEED * _t + c[3]), sin(a) * c[0])


## From main.gd on a New Game, before he's first reached the camp: guide him there. It waits
## while he's in the hollow, and starts once he's out.
func guide(player: Node3D, tasks: Object) -> void:
	_player = player
	_tasks = tasks
	_way = PackedVector2Array([WAY_START])
	for p: Vector2 in Forest.TRAIL_POINTS:
		_way.append(p)
	_done = func() -> bool: return bool(tasks.call("is_done", "investigate"))
	_ceiling = Callable()
	_comes_from = COMES_FROM
	_mode = Mode.GUIDE
	_out = false
	visible = false
	_start_wander()


## Since 23 Nov 2026 (camp_finale.gd): guides him as guide() does, along `way` (points on the ground,
## x and z) instead of the trail, till `done` says he's there. Since 14 Dec 2026, `ceiling` (a point
## on the ground, x and z, to a height) says how high the open air goes over the way: it ducks under
## anything lower (chase_lane.gd ceiling(), the run's fallen trunk). Since 17 Dec 2026, `comes_from` (from him) says where
## it flutters in from if it isn't out with him yet (Level 2's opening: down the bank behind him).
func guide_along(player: Node3D, way: PackedVector2Array, done: Callable, ceiling := Callable(),
		comes_from := COMES_FROM) -> void:
	_player = player
	_way = way
	_done = done
	_ceiling = ceiling
	_comes_from = comes_from
	_mode = Mode.GUIDE
	_out = false
	_moving = false
	_speed = 0.0
	_start_wander()


## Its wandering as it leads him, from the start: its own random numbers, its waves' phases, and the
## first flit and visit to come.
func _start_wander() -> void:
	_rng.seed = SEED
	_phases = PackedFloat32Array()
	for i in WAVES.size() * 2:
		_phases.append(_rng.randf() * TAU)
	_flit = Vector3.ZERO
	_flit_left = 0.0
	_visit_left = _rng.randf_range(VISIT_EVERY.x, VISIT_EVERY.y)
	_visit_t = -1.0


## True while it's guiding him (waiting for him to leave the hollow, or out with him).
func guiding() -> bool:
	return _mode == Mode.GUIDE


func _guide(delta: float) -> void:
	_t += delta
	if _done.call():
		_mode = Mode.TO_FIRE
		return
	var at := _player.global_position
	if bool(_player.get("resting")):
		visible = false
		_last_at = at
		return
	if not _out:
		# Out of the hollow: it flutters in from the trees.
		_out = true
		_pos = at + _comes_from
		_vel = Vector3.ZERO
		_last_at = at
	# How fast he's going, from where he's been (so a raccoon put somewhere counts as moving).
	var step := Vector2(at.x - _last_at.x, at.z - _last_at.z).length() / maxf(delta, 0.0001)
	var went := Vector3(at.x - _last_at.x, 0.0, at.z - _last_at.z) / maxf(delta, 0.0001)
	_going = _going.lerp(went, 1.0 - exp(-8.0 * delta))
	_last_at = at
	_speed = lerpf(_speed, step, 1.0 - exp(-8.0 * delta))
	var now_moving := _speed > (MOVING * 0.5 if _moving else MOVING)
	_since = _since + delta if now_moving != _moving else 0.0
	if _since > (0.15 if now_moving else 0.6):
		_moving = now_moving
		_since = 0.0
	var head := at + Vector3.UP * HEAD
	var target: Vector3
	var stiff := 14.0
	var damp := 1.0
	if _moving:
		target = _lead(at, head, delta)
		stiff = LEAD_STIFF
		damp = LEAD_DAMP
	else:
		_orbit += BUZZ_SPIN * delta
		_dip_clock += delta
		var radius := BUZZ_RADIUS
		var high := BUZZ_HIGH + 0.06 * sin(_t * 5.0)
		var cycle := fmod(_dip_clock, DIP_EVERY)
		if cycle > DIP_EVERY - DIP_TIME:
			# Down as if to land on his head; MIN_REACH keeps it just off.
			radius = 0.08
			high = 0.1
		elif cycle < 0.4:
			# Then darting off.
			radius = lerpf(DART_RADIUS, BUZZ_RADIUS, cycle / 0.4)
		target = head + Vector3(cos(_orbit) * radius, high, sin(_orbit) * radius)
	# A moth's wobble.
	target += Vector3(sin(_t * 7.3) * 0.05, sin(_t * 9.1) * 0.04, cos(_t * 6.7) * 0.05)
	# Something low over the way (the run's fallen trunk): it heads under it.
	if _ceiling.is_valid():
		target.y = minf(target.y, _top(target))
	_steer(target, stiff, delta, damp)
	# Never within reach of his head.
	var off := _pos - head
	if off.length() < MIN_REACH:
		_pos = head + (off.normalized() if off.length() > 0.001 else Vector3.UP) * MIN_REACH
	_duck(head)
	_place_alone()


## The highest its middle goes over `p` (x and z), DUCK under the open air there.
func _top(p: Vector3) -> float:
	return float(_ceiling.call(Vector2(p.x, p.z))) - DUCK


## Under something low over the way, never up into it: down under it, and if that's by his head, out
## to the side, still MIN_REACH from it.
func _duck(head: Vector3) -> void:
	if not _ceiling.is_valid() or _pos.y <= _top(_pos):
		return
	_pos.y = _top(_pos)
	_vel.y = minf(_vel.y, 0.0)
	var flat := Vector2(_pos.x - head.x, _pos.z - head.z)
	var reach := sqrt(maxf(MIN_REACH * MIN_REACH - (_pos.y - head.y) * (_pos.y - head.y), 0.0))
	if flat.length() < reach:
		var side := flat.normalized() if flat.length() > 0.001 else Vector2(_going.x, _going.z).normalized()
		if side == Vector2.ZERO:
			side = Vector2.RIGHT
		_pos.x = head.x + side.x * reach
		_pos.z = head.z + side.y * reach
		_pos.y = minf(_pos.y, _top(_pos))


## Where it heads for as it leads him (LEAD_* and the rest, above): somewhere on ahead of him on the
## way, strayed to a side of it and up or down, with its flit; or, on a visit back to him, round his
## head. Never more than LEASH from him.
func _lead(at: Vector3, head: Vector3, delta: float) -> Vector3:
	var here := Vector2(at.x, at.z)
	var s := _along(here)
	var lead := lerpf(LEAD_NEAR, LEAD_FAR, 0.5 + 0.5 * _wave(0))
	var goal := _at_length(s + lead)
	var on := _at_length(s + lead + 0.5) - _at_length(maxf(s + lead - 0.5, 0.0))
	var side := Vector2(-on.y, on.x).normalized() if on.length() > 0.001 else Vector2.ZERO
	goal += side * STRAY * _wave(1)
	var to := goal - here
	if to.length() > LEASH:
		goal = here + to.normalized() * LEASH
	var high := lerpf(LEAD_LOW, LEAD_HIGH, 0.5 + 0.5 * _wave(2))
	# On by as much as its spring lags behind something going his speed.
	var target := Vector3(goal.x, at.y + high, goal.y) + _going * (2.0 * LEAD_DAMP / LEAD_STIFF)
	# Flitting: a dart to somewhere new near there, every so often.
	_flit_left -= delta
	if _flit_left <= 0.0:
		_flit_left = _rng.randf_range(FLIT_EVERY.x, FLIT_EVERY.y)
		var dir := Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.6, 0.6), _rng.randf_range(-1.0, 1.0))
		_flit = dir.normalized() * FLIT * _rng.randf_range(0.4, 1.0) if dir.length() > 0.01 else Vector3.ZERO
	target += _flit
	# A visit: back to him, once round his head, and on again.
	_visit_left -= delta
	if _visit_t < 0.0 and _visit_left <= 0.0:
		_visit_t = 0.0
		_visit_from = atan2(_pos.z - head.z, _pos.x - head.x)
		_visit_way = 1.0 if _rng.randf() < 0.5 else -1.0
	if _visit_t >= 0.0:
		var a := _visit_from + _visit_way * TAU * smoothstep(0.0, 1.0, _visit_t / VISIT_TIME)
		var round_him := head + Vector3(cos(a) * VISIT_RADIUS, VISIT_HIGH, sin(a) * VISIT_RADIUS) \
			+ _going * (2.0 * LEAD_DAMP / LEAD_STIFF)
		var w := smoothstep(0.0, 0.35, _visit_t) * (1.0 - smoothstep(VISIT_TIME - 0.35, VISIT_TIME, _visit_t))
		target = target.lerp(round_him, w)
		_visit_t += delta
		if _visit_t >= VISIT_TIME:
			_visit_t = -1.0
			_visit_left = _rng.randf_range(VISIT_EVERY.x, VISIT_EVERY.y)
	return target


## One of its slow drifts (WAVES), -1 to 1: two waves of its own, out of step with the others'.
func _wave(i: int) -> float:
	var w: Vector2 = WAVES[i]
	return 0.6 * sin(_t * w.x + _phases[i * 2]) + 0.4 * sin(_t * w.y + _phases[i * 2 + 1])


## How far along the way (m) the nearest point on it to `here` is.
func _along(here: Vector2) -> float:
	var best := INF
	var best_s := 0.0
	var run := 0.0
	for i in _way.size() - 1:
		var a := _way[i]
		var ab := _way[i + 1] - a
		var f := clampf((here - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var d := here.distance_to(a + ab * f)
		if d < best:
			best = d
			best_s = run + ab.length() * f
		run += ab.length()
	return best_s


## The point s metres along the way (its end, beyond its length).
func _at_length(s: float) -> Vector2:
	var run := 0.0
	for i in _way.size() - 1:
		var seg := _way[i].distance_to(_way[i + 1])
		if run + seg >= s:
			return _way[i].lerp(_way[i + 1], (s - run) / seg)
		run += seg
	return _way[-1]


## A damped spring toward `target` (`damp` 1 for none past it, less to swing past and back), no
## faster than MAX_SPEED.
func _steer(target: Vector3, stiff: float, delta: float, damp := 1.0) -> void:
	_vel += ((target - _pos) * stiff * stiff - _vel * 2.0 * damp * stiff) * delta
	if _vel.length() > MAX_SPEED:
		_vel = _vel.normalized() * MAX_SPEED
	_pos += _vel * delta


## The moth on its own at _pos, out of its circle over the fire.
func _place_alone() -> void:
	visible = true
	global_position = _pos
	for p in _pivots:
		p.position = Vector3.ZERO


## He's reached the camp: off to the fire, then the fire's moth (over it while it burns).
func _to_fire(delta: float) -> void:
	_t += delta
	if fire == null:
		visible = false
		return
	var c: Array = CIRCLES[0]
	var centre := fire.global_position + Vector3(0, c[1], 0)
	var dir := Vector3(_pos.x - centre.x, 0, _pos.z - centre.z)
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.RIGHT
	var target: Vector3 = centre + dir * float(c[0])
	_steer(target, 6.0, delta)
	_place_alone()
	if _pos.distance_to(target) < 0.15:
		# On the circle where it arrives, the circle's clock set so it carries on from there.
		_t = (atan2(dir.z, dir.x) - c[3]) / c[2]
		_mode = Mode.FIRE
		_follow(0.0)

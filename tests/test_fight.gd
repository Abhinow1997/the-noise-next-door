extends SceneTree
## The catcher's fight in rounds, piece 1 (CHANGE-BRIEF.md, revised 20 Dec 2026: "the catcher's fight, read his swings";
## the author, "Start piece 1"), through the real game from F1's "The van: at the gate", with real input (the keys as
## input events), the traffic and the city's arrival held off. It checks:
##   - the rounds: two slams, two low swings, two lunges, then one of each; till pieces 2 and 3, a kind not yet built is
##     swung as a slam;
##   - netted in round 1: one net landed in the round;
##   - a right answer (running out of the ring as it shows, Shift held): one to the round, off balance OFF_BALANCE,
##     tugging his net, blind; then after him again at once, with no rest;
##   - the round's second: round 1 won; off balance, then huffing HUFF, hands on knees, after nobody though he's in his
##     torch; then round 2, its nets back at 0;
##   - caught for real in round 2 (three nets landed in it): round 2 again, not round 1, no arrival;
##   - (piece 2) round 2's low swing: its band; a whiff out of it; netted standing in it; jumped, spun round and his
##     head-scratch;
##   - (piece 3) round 3's lunge: his `lunge`, its lane; a whiff out of it; netted standing in it; ducked (Ctrl), flat on
##     his face and up again, blind, OFF_BALANCE in all;
##   - rounds 2 and 3 won; round 4's wind-ups QUICK as long, the slam's, the low swing's and the lunge's;
##   - (piece 4) the key prompts: the first swing of each kind shows its key over him, 5 words at most, and no other;
##     after a retry, the lost round's kind again; the sounds: a whoosh as each swing strikes, a thwack as each net lands;
##   - round 4 won: task 8 ticks on that tick, once, and he's given up.
## Run it from the project folder:
##   bash scripts/run-test.sh test_fight.gd 60 300
## (also at 30 and 144). It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 20 Dec 2026.

const Highway := preload("res://scripts/highway.gd")
const DevMenu := preload("res://scripts/dev_menu.gd")
const CityArrival := preload("res://scripts/city_arrival.gd")
const DogVan := preload("res://scripts/dog_van.gd")
const VanTrap := preload("res://scripts/van_trap.gd")
const Officer := preload("res://scripts/officer.gd")
const TownPerson := preload("res://scripts/town_person.gd")

const S := TownPerson.State
const K := Officer.Kind
const MOVES := ["move_left", "move_right", "move_forward", "move_back", "sneak", "jump"]
const LANE_Z := -1.0
const OFFER := 4.0
## How long before the low swing's net comes round to him the test presses F.
const JUMP_LEAD := 0.2

var level: Node
var player: CharacterBody3D
var tasks: RefCounted
var van: DogVan
var off: Officer
var trap: VanTrap
var ticked: Array = []
## Piece 4: each swing offered, as [scene, round, kind, its prompt]; each scene's catcher's logs, as they're left.
var asked: Array = []
var scene := 0
var logs: Array = []
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Level 2's catcher, the fight in rounds: the real game, %d physics ticks a second"
		% Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame


func _secs(s: float) -> int:
	return int(round(s * Engine.physics_ticks_per_second))


func _until(cond: Callable, most: float) -> bool:
	for i in _secs(most):
		if cond.call():
			return true
		await physics_frame
	return cond.call()


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _key(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	ev.strength = 1.0 if down else 0.0
	Input.parse_input_event(ev)


func _logged(what: String, after: int) -> int:
	for i in range(after, off.swing_log.size()):
		if String(off.swing_log[i][1]) == what:
			return i
	return -1


func _free() -> bool:
	return off.hunting and off.state == S.JOB and not off.returning and off.rest_left <= 0.0 \
		and off.huff_left <= 0.0 and off.swing == Officer.Swing.NONE


func _stand(at: Vector3) -> void:
	await _until(func(): return not player.is_hopping(), 2.0)
	player.place(at)
	player.velocity = Vector3.ZERO
	await _wait(3)


func _offer() -> int:
	await _until(_free, 10.0)
	await _stand(Vector3(off.global_position.x - OFFER, 0.02, LANE_Z))
	var before: int = off.swing_log.size()
	await _until(func(): return _logged("swing", before) >= 0, 10.0)
	if _logged("swing", before) >= 0:
		asked.append([scene, off.fight_round, off.swing_kind, off.fight_prompt()])
	return _logged("swing", before)


func _netted() -> int:
	var i := await _offer()
	if i < 0:
		return -1
	await _until(func(): return _logged("netted", i) >= 0 or _logged("missed", i) >= 0, Officer.WIND + 0.5)
	return _logged("netted", i)


## As a player answers: the slam, running across the lane as the ring shows, Shift held; the low swing (since piece 2),
## a jump (F, held) timed so he's up as the net comes round to him, straight ahead of the catcher. The swing's index,
## or -1 if not answered.
func _answer() -> int:
	var i := await _offer()
	if i < 0:
		return -1
	if off.swing_kind == Officer.Kind.LOW:
		await _jump_it(i)
		return i if _logged("missed", i) >= 0 else -1
	if off.swing_kind == Officer.Kind.LUNGE:
		await _duck_it(i)
		return i if _logged("missed", i) >= 0 else -1
	_key("run", true)
	_key("move_back", true)
	await _until(func(): return _logged("missed", i) >= 0 or _logged("netted", i) >= 0, Officer.WIND + 0.5)
	_key("move_back", false)
	_key("run", false)
	await _wait(2)
	return i if _logged("missed", i) >= 0 else -1


## The jump for the low swing at `i`: pressed JUMP_LEAD before the net comes round to straight ahead of him, held till
## it's decided. (His jump, F held, has his feet over 0.3 m from 0.10 s to 0.37 s after it's pressed, measured.)
func _jump_it(i: int) -> void:
	var quick: float = off._wind / Officer.LOW_WIND
	var at: float = off._wind + Officer.LOW_PASS * quick * 0.5 - JUMP_LEAD
	await _until(func(): return off.swing == Officer.Swing.PASS or (off.swing == Officer.Swing.WIND and off.swing_t >= at), off._wind + 0.5)
	_key("jump", true)
	await _until(func(): return _logged("missed", i) >= 0 or _logged("netted", i) >= 0 or _logged("whiff", i) >= 0,
		Officer.LOW_PASS + 0.5)
	_key("jump", false)
	await _until(func(): return player.is_on_floor(), 1.0)
	await _wait(2)


## The duck for the lunge at `i` (since piece 3): Ctrl pressed as its lane freezes, held till the jab's decided.
func _duck_it(i: int) -> void:
	await _until(func(): return off.swing == Officer.Swing.PASS or off.swing_t >= Officer.LANE_FOLLOW * off._wind / Officer.LUNGE_WIND, off._wind + 0.5)
	_key("sneak", true)
	await _until(func(): return _logged("missed", i) >= 0 or _logged("netted", i) >= 0 or _logged("whiff", i) >= 0, off._wind + Officer.JAB + 0.5)
	_key("sneak", false)
	await _wait(2)


func _pick_up(the_level: Node) -> void:
	level = the_level
	player = level.get("player")
	tasks = level.get("tasks")
	van = level.get("van")
	off = level.get("officer")
	trap = van.trap
	tasks.ticked.connect(func(id: String) -> void: ticked.append([id, van.tick]))


func _run() -> void:
	Highway.held_off = true
	CityArrival.held_off = true
	DevMenu._next = "van"
	var first := (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(first)
	current_scene = first
	await _wait(10)
	_pick_up(first)
	await _until(func(): return not van.arriving() and van.view == DogVan.View.DONE, 20.0)
	await _wait(1)

	# --- The rounds ---
	var sizes: Array = Officer.ROUNDS.map(func(r: Array) -> int: return r.size())
	_check("four rounds: two slams, two low swings, two lunges, then a slam, a low swing and a lunge; all three kinds built", Officer.ROUNDS == [[K.SLAM, K.SLAM], [K.LOW, K.LOW],
		[K.LUNGE, K.LUNGE], [K.SLAM, K.LOW, K.LUNGE]] and Officer.BUILT == [K.SLAM, K.LOW, K.LUNGE] and off.fight_round == 0
		and off.next_kind() == K.SLAM, "sizes %s, built %s" % [sizes, Officer.BUILT])

	# --- Netted in round 1 ---
	var n := await _netted()
	_check("netted in round 1: one net landed in the round", n >= 0 and off.nettings == 1 and off.fight_round == 0,
		"netted %s, nettings %d" % [n >= 0, off.nettings])

	# --- A right answer: off balance, then after him again with no rest ---
	var a := await _answer()
	var miss_tick: int = off.swing_log[_logged("missed", maxi(a, 0))][0] if a >= 0 else -1
	await _wait(_secs(0.3))
	var tugging: bool = off.swing == Officer.Swing.STUCK and off.anim.assigned_animation == "tug" and off.eyes.blind
	await _until(func(): return _logged("free", maxi(a, 0)) >= 0, Officer.OFF_BALANCE + 1.0)
	var free_tick: int = off.swing_log[_logged("free", maxi(a, 0))][0] if _logged("free", maxi(a, 0)) >= 0 else -1
	await _wait(2)
	_check("a right answer: one to the round, off balance %.1f s tugging his net, blind; then after him again with no rest"
		% Officer.OFF_BALANCE, a >= 0 and off.round_answers == 1 and tugging
		and absi(free_tick - miss_tick - _secs(Officer.OFF_BALANCE)) <= 1 and off.rest_left <= 0.0 and off.hunting
		and not off.returning, "answers %d, tugging %s, free %d ticks after, rest %.2f" % [off.round_answers, tugging,
		free_tick - miss_tick, off.rest_left])

	# --- The second: round 1 won, the huff, round 2 ---
	var b := await _answer()
	var won := b >= 0 and _logged("round won", b) >= 0
	await _until(func(): return _logged("huff", maxi(b, 0)) >= 0, Officer.OFF_BALANCE + 1.0)
	var huff_i := _logged("huff", maxi(b, 0))
	var huff_tick: int = off.swing_log[huff_i][0] if huff_i >= 0 else -1
	await _wait(3)
	# In his torch, right in front of him, while he huffs.
	var ahead := off.global_basis.z
	await _stand(off.global_position + Vector3(ahead.x, 0.0, ahead.z).normalized() * 2.0 + Vector3(0, 0.02, 0))
	var bent: bool = off.anim.assigned_animation == "bend"
	var swings: int = off.swing_log.size()
	var chased := false
	var huff_end := -1
	for k in _secs(Officer.HUFF + 0.1):
		await physics_frame
		chased = chased or off.state == S.CHASE and off.huff_left > 0.0
		if huff_end < 0 and off.huff_left <= 0.0:
			huff_end = van.tick
	_check("the round's second: round 1 won; then he huffs %.1f s, hands on knees, after nobody though he's in front of "
		% Officer.HUFF + "him; then round 2, its nets back at 0", won and huff_i >= 0 and bent and not chased
		and absi(huff_end - huff_tick - _secs(Officer.HUFF)) <= 2 and off.fight_round == 1 and off.nettings == 0
		and off.round_answers == 0, "won %s, bent %s, chased %s, huffed %d ticks, round %d, nettings %d"
		% [won, bent, chased, huff_end - huff_tick, off.fight_round, off.nettings])

	# --- Round 2: the low swing (piece 2) ---
	# Out of his reach first, so his next swing is the one the test offers him.
	player.place(Vector3(off.global_position.x - 12.0, 0.02, LANE_Z))
	player.velocity = Vector3.ZERO
	var w := await _offer()
	var low_clip: bool = off.anim.assigned_animation == "low_swing"
	await _until(func(): return off.swing_t >= Officer.LOW_FOLLOW + 0.05 or off.swing != Officer.Swing.WIND, 1.0)
	var band_ok: bool = off.band.visible and not off.ring.visible and off.swing_kind == Officer.Kind.LOW
	# Out of the band, straight ahead of him past its reach, as the net goes round: a whiff.
	var out := off.band_at.origin + off.band_at.basis * Vector3(0.0, 0.0, Officer.LOW_REACH + 0.8)
	player.place(Vector3(out.x, 0.02, out.z))
	player.velocity = Vector3.ZERO
	await _until(func(): return _logged("whiff", maxi(w, 0)) >= 0 or _logged("netted", maxi(w, 0)) >= 0 or _logged("missed", maxi(w, 0)) >= 0, Officer.LOW_WIND + Officer.LOW_PASS + 0.5)
	_check("round 2's swing the low swing: crouched (low_swing), a band round his front, no ring; out of the band as the "
		+ "net goes round, a whiff, counted nothing", w >= 0 and low_clip and band_ok and _logged("whiff", maxi(w, 0)) >= 0
		and off.round_answers == 0 and off.nettings == 0 and not off.band.visible, "clip %s, band %s, whiff %s, answers %d,"
		% [low_clip, band_ok, _logged("whiff", maxi(w, 0)) >= 0, off.round_answers] + " nettings %d" % off.nettings)
	var nl := await _offer()
	var stood_at := player.global_position
	await _until(func(): return _logged("netted", maxi(nl, 0)) >= 0 or _logged("missed", maxi(nl, 0)) >= 0,
		Officer.LOW_WIND + Officer.LOW_PASS + 0.5)
	await _until(func(): return not player.is_hopping(), 2.0)
	_check("standing in the band as the net comes round: netted, one net in round 2", nl >= 0
		and _logged("netted", maxi(nl, 0)) >= 0 and off.nettings == 1 and player.global_position.x < stood_at.x - 0.5,
		"netted %s, nettings %d" % [_logged("netted", maxi(nl, 0)) >= 0, off.nettings])
	var j := await _offer()
	var jumped_at := -1
	var spun_from: float = 0.0
	var spinning := false
	var scratching := false
	if j >= 0:
		var quick: float = off._wind / Officer.LOW_WIND
		var at: float = off._wind + Officer.LOW_PASS * quick * 0.5 - JUMP_LEAD
		await _until(func(): return off.swing == Officer.Swing.PASS or (off.swing == Officer.Swing.WIND and off.swing_t >= at), off._wind + 0.5)
		_key("jump", true)
		await _until(func(): return _logged("missed", j) >= 0 or _logged("netted", j) >= 0 or _logged("whiff", j) >= 0,
			Officer.LOW_PASS + 0.5)
		jumped_at = _logged("jumped", j)
		spun_from = off.rotation.y
		await _wait(_secs(Officer.SPIN * 0.5))
		_key("jump", false)
		spinning = absf(angle_difference(off.rotation.y, spun_from)) > 0.5 and off.eyes.blind
		await _wait(_secs(Officer.SPIN * 0.5) + 6)
		scratching = off.anim.assigned_animation == "confused" and off.eyes.blind
	await _until(func(): return _logged("free", maxi(j, 0)) >= 0, Officer.OFF_BALANCE + 1.0)
	var free_i := _logged("free", maxi(j, 0))
	var j_miss: int = off.swing_log[_logged("missed", maxi(j, 0))][0] if _logged("missed", maxi(j, 0)) >= 0 else -1
	var j_free: int = off.swing_log[free_i][0] if free_i >= 0 else -1
	_check("jumping it as the net comes round (his feet over %.1f m): one to the round, spun round by his swing, then his "
		% Officer.LOW_HIGH + "head-scratch, blind, %.1f s in all" % Officer.OFF_BALANCE, jumped_at >= 0
		and off.round_answers == 1 and spinning and scratching and absi(j_free - j_miss - _secs(Officer.OFF_BALANCE)) <= 1,
		"jumped %s, answers %d, spinning %s, scratching %s, off balance %d ticks" % [jumped_at >= 0, off.round_answers,
		spinning, scratching, j_free - j_miss])

	# --- Caught for real in round 2: round 2 again ---
	for k in Officer.CAUGHT_AFTER:
		if off.caught_him:
			break
		await _netted()
	await _until(func(): return off.caught_him, 1.0)
	logs.append([off.swing_log.duplicate(), off.sound_log.duplicate(), off._whoosh.stream != null and off._whoosh.bus == "SFX"
		and off._thwack.stream != null and off._thwack.bus == "SFX", off.prompted.duplicate()])
	var old := level
	await _until(func(): return current_scene != old and current_scene != null and current_scene.get("van") != null,
		VanTrap.NET_HOLD + VanTrap.CAUGHT_HOLD + VanTrap.CAUGHT_FADE + VanTrap.BLACK_HOLD + 3.0)
	await _wait(3)
	var again := current_scene != old and current_scene.get("van") != null
	if again:
		scene += 1
		_pick_up(current_scene)
	_check("caught for real in round 2 (three nets in it): round 2 again, not round 1, no arrival", again
		and off.fight_round == 1 and off.nettings == 0 and not van.arriving() and player.keys_held,
		"again %s, round %d, arriving %s" % [again, off.fight_round if again else -1, van.arriving() if again else true])
	await _until(func(): return off.hunting and not player.keys_held, DogVan.READY + 2.0)

	# --- Round 2 won; round 3: the lunge (piece 3) ---
	var answered := 0
	for k in 2:
		if await _answer() >= 0:
			answered += 1
	await _until(_free, Officer.HUFF + Officer.OFF_BALANCE + 2.0)
	player.place(Vector3(off.global_position.x - 12.0, 0.02, LANE_Z))
	player.velocity = Vector3.ZERO
	var u := await _offer()
	var lunge_clip: bool = off.anim.assigned_animation == "lunge"
	await _until(func(): return off.swing_t >= Officer.LANE_FOLLOW + 0.05 or off.swing != Officer.Swing.WIND, 1.0)
	var lane_ok: bool = off.lane.visible and not off.ring.visible and not off.band.visible \
		and off.swing_kind == Officer.Kind.LUNGE
	# Out of the lane, to its side, as the jab goes down it: a whiff.
	var side := off.lane_at.origin + off.lane_at.basis * Vector3(Officer.LANE_WIDE + 0.6, 0.0, 1.2)
	player.place(Vector3(side.x, 0.02, side.z))
	player.velocity = Vector3.ZERO
	await _until(func(): return _logged("whiff", maxi(u, 0)) >= 0 or _logged("netted", maxi(u, 0)) >= 0 or _logged("missed", maxi(u, 0)) >= 0, Officer.LUNGE_WIND + Officer.JAB + 0.5)
	_check("round 3's swing the lunge: drawn back (lunge), a lane out ahead of him, no ring or band; out of the lane as "
		+ "the jab goes down it, a whiff, counted nothing", u >= 0 and lunge_clip and lane_ok
		and _logged("whiff", maxi(u, 0)) >= 0 and off.round_answers == 0 and off.nettings == 0 and not off.lane.visible,
		"clip %s, lane %s, whiff %s, answers %d, nettings %d" % [lunge_clip, lane_ok, _logged("whiff", maxi(u, 0)) >= 0,
		off.round_answers, off.nettings])
	var nu := await _offer()
	var stood_u := player.global_position
	await _until(func(): return _logged("netted", maxi(nu, 0)) >= 0 or _logged("missed", maxi(nu, 0)) >= 0, Officer.LUNGE_WIND + Officer.JAB + 0.5)
	await _until(func(): return not player.is_hopping(), 2.0)
	_check("standing in the lane as the jab reaches him: netted, one net in round 3", nu >= 0
		and _logged("netted", maxi(nu, 0)) >= 0 and off.nettings == 1 and player.global_position.x < stood_u.x - 0.5,
		"netted %s, nettings %d" % [_logged("netted", maxi(nu, 0)) >= 0, off.nettings])
	var d := await _offer()
	var ducked := false
	var flat := false
	var getting_up := false
	var stepped := 0.0
	if d >= 0:
		var from_at: Vector3 = off.global_position
		await _duck_it(d)
		ducked = _logged("ducked", d) >= 0
		stepped = _v2(off.global_position - from_at).length()
		await _wait(_secs(Officer.STUMBLE_DOWN * 0.5))
		flat = off.anim.assigned_animation == "stumble" and off.eyes.blind
		await _wait(_secs(Officer.STUMBLE_DOWN * 0.5) + 6)
		getting_up = off.anim.assigned_animation == "stumble_up" and off.eyes.blind
	await _until(func(): return _logged("free", maxi(d, 0)) >= 0, Officer.OFF_BALANCE + 1.0)
	var d_miss: int = off.swing_log[_logged("missed", maxi(d, 0))][0] if _logged("missed", maxi(d, 0)) >= 0 else -1
	var d_free: int = off.swing_log[_logged("free", maxi(d, 0))][0] if _logged("free", maxi(d, 0)) >= 0 else -1
	_check("ducking it (Ctrl) as the jab reaches him: one to the round; he's lunged %.1f m on, overreached, flat on his "
		% Officer.LUNGE_STEP + "face (stumble) and up again (stumble_up), blind, %.1f s in all" % Officer.OFF_BALANCE,
		ducked and off.round_answers == 1 and flat and getting_up and absf(stepped - Officer.LUNGE_STEP) < 0.25
		and absi(d_free - d_miss - _secs(Officer.OFF_BALANCE)) <= 1, "ducked %s, answers %d, lunged %.2f m, flat %s, up %s,"
		% [ducked, off.round_answers, stepped, flat, getting_up] + " off balance %d ticks" % (d_free - d_miss))
	await _wait(2)
	if await _answer() >= 0:
		answered += 1
	answered += 1 if ducked else 0
	# The round's won with its last answer; the next starts once he's off balance and has huffed.
	var won3: bool = off.fight_round == 2 and off._round_won
	_check("rounds 2 and 3 won, each answer as its kind asks", answered == 4 and won3, "answered %d, round %d, won %s" % [answered, off.fight_round,
		won3])
	await _until(_free, Officer.HUFF + Officer.OFF_BALANCE + 2.0)
	var q := await _answer()
	var q_land: int = off.swing_log[_logged("missed", maxi(q, 0))][0] if q >= 0 else -1
	var q_start: int = off.swing_log[q][0] if q >= 0 else -1
	_check("round 4's wind-ups %.1f as long: the net down %.2f s after the swing" % [Officer.QUICK, Officer.WIND
		* Officer.QUICK], q >= 0 and off.fight_round == 3
		and absi(q_land - q_start - _secs(Officer.WIND * Officer.QUICK)) <= 1, "round %d, down %d ticks after"
		% [off.fight_round, q_land - q_start])

	# --- Round 4 won: task 8 ---
	var r1 := await _answer()
	var r2 := await _answer()
	var last_miss := -1
	for k in range(off.swing_log.size() - 1, -1, -1):
		if String(off.swing_log[k][1]) == "missed":
			last_miss = int(off.swing_log[k][0])
			break
	await _wait(3)
	var task_tick := -1
	for e: Array in van.events:
		if String(e[1]) == "dodged three":
			task_tick = int(e[0])
	_check("round 4 won: task 8 ticks on that tick, once, and he's given up", r1 >= 0 and r2 >= 0 and off.gave_up
		and not off.hunting and tasks.is_done("van") and ticked.filter(func(t: Array) -> bool: return t[0] == "van")
		.size() == 1 and absi(task_tick - last_miss) <= 1, "gave up %s, task 8 %s, ticked at %d, last answer at %d"
		% [off.gave_up, tasks.is_done("van"), task_tick, last_miss])
	# Round 4's low swing and lunge, QUICK their wind-ups too.
	var q_low := -1
	var q_lunge := -1
	for k in off.swing_log.size():
		var e: Array = off.swing_log[k]
		if int(e[0]) > q_start and String(e[1]) == "low":
			for m in range(k, off.swing_log.size()):
				if String(off.swing_log[m][1]) == "sweep":
					q_low = int(off.swing_log[m][0]) - int(e[0])
					break
		if int(e[0]) > q_start and String(e[1]) == "lunge":
			for m in range(k, off.swing_log.size()):
				if String(off.swing_log[m][1]) == "jab":
					q_lunge = int(off.swing_log[m][0]) - int(e[0])
					break
	_check("round 4's low swing and lunge: their wind-ups %.1f as long too, %.2f and %.2f s" % [Officer.QUICK,
		Officer.LOW_WIND * Officer.QUICK, Officer.LUNGE_WIND * Officer.QUICK],
		absi(q_low - _secs(Officer.LOW_WIND * Officer.QUICK)) <= 1 and absi(q_lunge - _secs(Officer.LUNGE_WIND * Officer.QUICK)) <= 1,
		"low %d ticks, lunge %d ticks" % [q_low, q_lunge])

	# --- Piece 4: the key prompts ---
	logs.append([off.swing_log.duplicate(), off.sound_log.duplicate(), off._whoosh.stream != null and off._whoosh.bus == "SFX"
		and off._thwack.stream != null and off._thwack.bus == "SFX", off.prompted.duplicate()])
	var shown: Array = []
	for l_i in logs.size():
		for e: Array in logs[l_i][3]:
			shown.append([l_i, int(e[1]), Officer.PROMPTS[int(e[2])][0]])
	var short := true
	for kind_words: Array in Officer.PROMPTS.values():
		short = short and String(kind_words[1]).split(" ").size() <= 5
	# And what it gives while that swing winds up: the first swing the test offered was round 1's first slam.
	var first_ask: Array = asked[0][3] if not asked.is_empty() else []
	var others := asked.slice(1).filter(func(one: Array) -> bool: return not (one[3] as Array).is_empty() and String(one[3][0]) != "Ctrl")
	_check("the key prompts: the first swing of each kind shows its key over him (Shift, F, Ctrl), 5 words at most, and no "
		+ "other; after the retry in round 2, its low swing's again, not the slam's", shown == [[0, 0, "Shift"], [0, 1, "F"],
		[1, 1, "F"], [1, 2, "Ctrl"]] and short and first_ask == Officer.PROMPTS[K.SLAM] and others.is_empty(),
		"shown %s; the first offered %s" % [shown, first_ask])

	# --- Piece 4: the sounds ---
	var whooshed := true
	var thwacked := true
	var loaded := true
	var counts := [0, 0]
	for l: Array in logs:
		var sw: Array = l[0]
		var so: Array = l[1]
		loaded = loaded and l[2]
		var ticks_of := func(what: String) -> Array: return so.filter(func(e: Array) -> bool: return e[1] == what).map(func(e: Array) -> int: return e[0])
		var wh: Array = ticks_of.call("whoosh")
		var th: Array = ticks_of.call("thwack")
		counts[0] += wh.size()
		counts[1] += th.size()
		for k in sw.size():
			var e: Array = sw[k]
			if String(e[1]) == "swing":
				var end := 1 << 30
				for m in range(k + 1, sw.size()):
					if String(sw[m][1]) in ["netted", "missed", "whiff", "caught"]:
						end = int(sw[m][0])
						break
				whooshed = whooshed and wh.any(func(t: int) -> bool: return t >= int(e[0]) and t <= end)
			if String(e[1]) == "netted":
				thwacked = thwacked and th.has(int(e[0]))
	_check("the sounds, on the effects' bus: a whoosh as each swing strikes, a thwack as each net lands", whooshed
		and thwacked and loaded, "whooshes %d, thwacks %d, every swing %s, every net %s, loaded %s" % [counts[0], counts[1],
		whooshed, thwacked, loaded])
	print("  swings offered: %s" % [asked])
	print("  his log: %s" % [off.swing_log])
	_finish()


func _finish() -> void:
	for action: String in MOVES + ["run"]:
		_key(action, false)
	print("%d checks, %d failed" % [_checks, _failed])
	quit(1 if _failed > 0 else 0)

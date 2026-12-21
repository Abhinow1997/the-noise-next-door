extends CanvasLayer
## The campsite's E and the marks over heads, added on 23 Oct 2026 with level 1's
## first tasks. campsite.gd adds it to the level after the raccoon, so it hears an E
## press before he does: next to something he can use (interactable.gd), the press goes
## to that instead of grabbing or dropping.
## It also draws, in the thought bubbles' ink (scribbles.gd):
##   - a chalk E over the nearest thing he can use, and a ring round it filling while he
##     holds E at it (and running back while he doesn't);
##   - since 23 Nov 2026, while he's in the keeper's box, its two keys over it, each a chalk key in a
##     ring with what it does beside it (camp_box.gd `prompts`): F to make a noise, E to jump out;
##   - since 30 Nov 2026, near the broken board in the chase's lane (chase_lane.gd, its "squeeze" marker), its key
##     the same way: Ctrl, "Sneak under" (SQUEEZE_*);
##   - over the campers' heads (camp_person.gd): a "?" while one is wondering about a
##     noise or confused after he's got away (it was "??" for that till 10 Nov 2026: the
##     author, "with the '?' sign over the head"), and the "!" when one has just spotted
##     him or is chasing him; since 27 Nov 2026, a thought of what they've lost while they
##     look for it (the camper's mallet: camp_person.gd LOOK, scribbles.gd "mallet"), and since
##     28 Nov 2026 of what they're going for (the keeper's log, the camper's pizza: `thought`).

const Scribbles := preload("res://scripts/scribbles.gd")
const Interactable := preload("res://scripts/interactable.gd")
const CampPerson := preload("res://scripts/camp_person.gd")
const KeeperBox := preload("res://scripts/keeper_box.gd")
const Player := preload("res://scripts/player.gd")
const FONT := preload("res://assets/fonts/PatrickHand-Regular.ttf")

## Sizes, as parts of the screen's height: the E's ring, and the marks.
const RING := 0.022
const MARK := 0.03
## The anger mark over an angry camper (camp_person.gd ANGRY), times MARK: since 29 Nov 2026 a little over half the
## "!"'s 1.6 (the author: "the anger mark should be smaller").
const ANGRY_MARK := 0.9
## How high over their feet the marks float (m), and how long the "!" stays after a fright.
const OVER_HEAD := 2.05
const ALERT_FOR := 1.6
## A thought of something lost (scribbles.gd "mallet", 27 Nov 2026): where its tail ends, over their head bone (m), so
## it follows the head as they bend; and how many metres a unit of its drawing is.
const THOUGHT_UP := 0.2
const THOUGHT_SIZE := 0.62
## The keeper's box's keys: how high over its top they show (m), how far apart their rows are (in
## rings), how big their words are against the key, and how faint a key is till it can be used again.
const BOX_KEYS_UP := 0.35
const BOX_KEY_ROWS := 2.7
const BOX_KEY_WORDS := 1.05
const BOX_KEY_DIM := 0.4
## The broken board's key (since 30 Nov 2026): how near it he has to be (m, chase_lane.gd PROMPT_NEAR), how high over
## it it shows (m), and what it says (5 words at most, as every hint).
const SQUEEZE_NEAR := 2.2
const SQUEEZE_UP := 0.75
const SQUEEZE_KEY := "Ctrl"
const SQUEEZE_TEXT := "Sneak under"
## Since 20 Dec 2026 (the catcher's fight, piece 4): the key his swing asks for, this far over the raccoon.
const FIGHT_UP := 1.75

## Set before it's added.
var camp: Node
var player: Player

var _overlay: Control
var _t := 0.0


class Overlay extends Control:
	var owner_layer: Node

	func _draw() -> void:
		owner_layer._draw_on(self)


func _ready() -> void:
	layer = 0
	_overlay = Overlay.new()
	_overlay.owner_layer = self
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)


func _unhandled_input(event: InputEvent) -> void:
	if player == null or not event.is_action_pressed("grab") or event.is_echo():
		return
	var spot := _nearest()
	if spot:
		spot.press(player)
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_t += delta
	_overlay.queue_redraw()


## The nearest thing he can use right now, or null.
func _nearest() -> Interactable:
	var best: Interactable = null
	var best_d := INF
	if player == null:
		return null
	for node in get_tree().get_nodes_in_group("interactable"):
		var spot := node as Interactable
		if spot == null or not spot.usable_by(player):
			continue
		var d := spot.global_position.distance_to(player.model.mouth.global_position)
		if d < best_d:
			best_d = d
			best = spot
	return best


func _draw_on(canvas: Control) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or player == null:
		return
	var unit := canvas.size.y
	var near := _nearest()
	for node in get_tree().get_nodes_in_group("interactable"):
		var spot := node as Interactable
		if spot == null:
			continue
		var showing := spot == near or (spot.progress > 0.0 and spot.progress < 1.0)
		var at := spot.global_position + Vector3.UP * spot.prompt_height
		if not showing or camera.is_position_behind(at):
			continue
		var p := camera.unproject_position(at)
		var r := unit * RING
		canvas.draw_circle(p, r * 1.15, Scribbles.SHADOW)
		canvas.draw_circle(p, r, Color(Scribbles.DARK, 0.75))
		if spot.hold_time > 0.0 and spot.progress > 0.0:
			canvas.draw_arc(p, r * 1.05, -PI / 2, -PI / 2 + TAU * spot.progress, 32, Scribbles.SPARKLE, r * 0.28)
		if spot == near:
			var size := int(r * 1.4)
			var line := FONT.get_string_size("E", HORIZONTAL_ALIGNMENT_CENTER, -1, size)
			canvas.draw_string(FONT, p + Vector2(-line.x * 0.5, size * 0.33), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, size,
				Scribbles.WHITE)
	# Since 17 Dec 2026 the squeezes' Ctrl in Level 2 too, which has no camp (main.gd `_ready_city`): the town fence's gap
	# and the two backyards' squeezes (city.gd, town.gd).
	_draw_squeeze(canvas, camera, unit)
	if camp == null:
		# Since 20 Dec 2026, the catcher's fight (piece 4): the first swing of each kind shows its key over him
		# (officer.gd `fight_prompt`).
		for person in get_tree().get_nodes_in_group("town_people"):
			if not person.has_method("fight_prompt"):
				continue
			var ask: Array = person.fight_prompt()
			var over: Vector3 = player.global_position + Vector3.UP * FIGHT_UP
			if not ask.is_empty() and not camera.is_position_behind(over):
				_draw_key(canvas, camera.unproject_position(over), ask[0], ask[1], unit)
		# Since 18 Dec 2026, Level 2's: a "!" over each of the town's people who's after him, or who's just seen him and
		# called the cook (town_person.gd `alert_mark()`), as over the campers. CHANGE-BRIEF.md, "the customer's start,
		# and the cook out of the side door".
		for person in get_tree().get_nodes_in_group("town_people"):
			if not person.alert_mark():
				continue
			var top: Vector3 = person.global_position + Vector3.UP * OVER_HEAD
			if not camera.is_position_behind(top):
				Scribbles.draw(canvas, Scribbles.strokes("alert", int(_t * 8.0) % 3, 0), camera.unproject_position(top),
					unit * MARK * 1.6)
		return
	_draw_box_keys(canvas, camera, unit)
	for person: CampPerson in camp.people:
		var head := person.global_position + Vector3.UP * OVER_HEAD
		if camera.is_position_behind(head):
			continue
		var p := camera.unproject_position(head)
		var thought: String = person.thought()
		if thought != "":
			# Since 27 Nov 2026 (camp_mallet.gd, camp_person.gd `thought`): looking for something of theirs, or going
			# for something, a thought of it over their head, in place of the "?", sized to them in the world
			# (THOUGHT_SIZE): the mallet he's lost, the keeper's log, the camper's pizza.
			var top: Vector3 = person.head_at(THOUGHT_UP)
			if not camera.is_position_behind(top):
				var at := camera.unproject_position(top)
				var metre := at.distance_to(camera.unproject_position(top + camera.global_basis.x))
				var bob := sin(_t * 3.0 + person.get_instance_id()) * metre * 0.02
				Scribbles.draw(canvas, Scribbles.strokes(thought, int(_t * 6.0) % 3, 0), at + Vector2(0, bob),
					metre * THOUGHT_SIZE)
		elif person.state in [CampPerson.State.INVESTIGATE, CampPerson.State.SEARCH]:
			var mark := "?"
			var size := int(unit * MARK * 1.6)
			var bob := sin(_t * 4.0 + person.get_instance_id()) * unit * 0.004
			var line := FONT.get_string_size(mark, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
			var at := p + Vector2(-line.x * 0.5, bob)
			canvas.draw_string_outline(FONT, at, mark, HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(size * 0.18),
				Scribbles.DARK)
			canvas.draw_string(FONT, at, mark, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Scribbles.WHITE)
		elif person.state == CampPerson.State.ANGRY:
			# Since 29 Nov 2026: seen getting away past the chase's range, angry (camp_person.gd ANGRY): the red
			# anger mark, throbbing (scribbles.gd "scribble", as over him when he's frustrated), not a "?".
			Scribbles.draw(canvas, Scribbles.strokes("scribble", 0, int(_t * 10.0)), p, unit * MARK * ANGRY_MARK)
		elif person.alarmed_for() < ALERT_FOR or person.state == CampPerson.State.CHASE:
			Scribbles.draw(canvas, Scribbles.strokes("alert", int(_t * 8.0) % 3, 0), p, unit * MARK * 1.6)


## While he's in the keeper's box (camp_box.gd `prompts`): its keys over it, a row each, centred on
## it: the key in its ring as the E's, and what it does beside it.
func _draw_box_keys(canvas: Control, camera: Camera3D, unit: float) -> void:
	var task = camp.get("box_task")
	if task == null:
		return
	var rows: Array = task.prompts()
	if rows.is_empty():
		return
	var at: Vector3 = task.box.global_position + Vector3.UP * (KeeperBox.SIZE.y + BOX_KEYS_UP)
	if camera.is_position_behind(at):
		return
	var r := unit * RING
	var key_size := int(r * 1.4)
	var word_size := int(key_size * BOX_KEY_WORDS)
	var top := camera.unproject_position(at) - Vector2(0.0, r * BOX_KEY_ROWS * (rows.size() - 1))
	for i in rows.size():
		var row: Dictionary = rows[i]
		var fade: float = 1.0 if row.ready else BOX_KEY_DIM
		var words := FONT.get_string_size(row.text, HORIZONTAL_ALIGNMENT_LEFT, -1, word_size)
		var width := r * 2.0 + r * 0.6 + words.x
		var p := top + Vector2(-width * 0.5 + r, r * BOX_KEY_ROWS * i)
		canvas.draw_circle(p, r * 1.15, Color(Scribbles.SHADOW, Scribbles.SHADOW.a * fade))
		canvas.draw_circle(p, r, Color(Scribbles.DARK, 0.75 * fade))
		var key := FONT.get_string_size(row.key, HORIZONTAL_ALIGNMENT_CENTER, -1, key_size)
		canvas.draw_string(FONT, p + Vector2(-key.x * 0.5, key_size * 0.33), row.key, HORIZONTAL_ALIGNMENT_LEFT, -1,
			key_size, Color(Scribbles.WHITE, fade))
		var word_at := p + Vector2(r * 1.6, word_size * 0.33)
		canvas.draw_string_outline(FONT, word_at, row.text, HORIZONTAL_ALIGNMENT_LEFT, -1, word_size,
			int(word_size * 0.18), Color(Scribbles.DARK, fade))
		canvas.draw_string(FONT, word_at, row.text, HORIZONTAL_ALIGNMENT_LEFT, -1, word_size, Color(Scribbles.WHITE, fade))


## Since 30 Nov 2026: near the broken board in the chase's lane (chase_lane.gd; since 14 Dec 2026 the fallen trunk in the
## chase's run), and not sneaking yet, its key over it, as the box's are: Ctrl in a ring, its letters sized to fit, and
## "Sneak under" beside it. Since 17 Dec 2026 a spot can say what it does instead (its "prompt" meta: the city's culvert,
## "Sneak in").
func _draw_squeeze(canvas: Control, camera: Camera3D, unit: float) -> void:
	if player.sneaking or player.input_locked:
		return
	for node in get_tree().get_nodes_in_group("squeeze"):
		var spot := node as Node3D
		var off := spot.global_position - player.global_position
		if Vector2(off.x, off.z).length() > SQUEEZE_NEAR:
			continue
		var at := spot.global_position + Vector3.UP * SQUEEZE_UP
		if camera.is_position_behind(at):
			continue
		_draw_key(canvas, camera.unproject_position(at), SQUEEZE_KEY, spot.get_meta("prompt", SQUEEZE_TEXT), unit)


## A key in its ring, its letters sized to fit, and what it does beside it, the two centred on `centre` (since 20 Dec 2026
## shared by the squeezes and the catcher's fight).
func _draw_key(canvas: Control, centre: Vector2, key_text: String, text: String, unit: float) -> void:
	var r := unit * RING
	var word_size := int(r * 1.4 * BOX_KEY_WORDS)
	var key_size := int(r * 1.4)
	var key := FONT.get_string_size(key_text, HORIZONTAL_ALIGNMENT_CENTER, -1, key_size)
	if key.x > r * 1.6:
		key_size = int(key_size * r * 1.6 / key.x)
		key = FONT.get_string_size(key_text, HORIZONTAL_ALIGNMENT_CENTER, -1, key_size)
	var words := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, word_size)
	var p := centre + Vector2(-(r * 2.6 + words.x) * 0.5 + r, 0.0)
	canvas.draw_circle(p, r * 1.15, Scribbles.SHADOW)
	canvas.draw_circle(p, r, Color(Scribbles.DARK, 0.75))
	canvas.draw_string(FONT, p + Vector2(-key.x * 0.5, key_size * 0.33), key_text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		key_size, Scribbles.WHITE)
	var word_at := p + Vector2(r * 1.6, word_size * 0.33)
	canvas.draw_string_outline(FONT, word_at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, word_size,
		int(word_size * 0.18), Scribbles.DARK)
	canvas.draw_string(FONT, word_at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, word_size, Scribbles.WHITE)

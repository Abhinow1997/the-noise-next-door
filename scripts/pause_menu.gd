extends Control
## The pause page (16 Dec 2026). The author: "in the game when clicked esc the user should be given the general
## options abt music sound and instructions/control details look the tab or the to do list create a similar game
## option panel with the in game settings for it".
##   - Esc pauses the game (main.gd `toggle_pause()`) and brings this up over it: a page torn out of the same spiral
##     notebook as the TO DO list (plan_note.gd), its brown paper, rules and margin, with PAUSED chalked on it as TO DO
##     is, rising into place as that page does and darkening the game behind it. The TO DO list is out of sight
##     meanwhile (main.gd).
##   - On its lines: Resume; Music and Effects, each with its volume in chalk ticks, as on the title's Settings page
##     (game_settings.gd, kept in user://settings.cfg), and "muted" after them while M or N has it off (main.gd); Full
##     screen, its box stamped while it's on; Controls; Quit to title.
##   - Up and Down (W and S, or the mouse) mark a line as the TO DO list marks a task, with a chalk arrow in front and
##     a wavy line under it. Left and Right (A and D, or a click on the ticks) change a volume. Enter, Space, E or a
##     click choose: on a volume, it mutes it or brings it back, as M and N do; changing a muted one brings it back.
##   - Controls and How to play each open their own page. The field guide pairs three sketches with their tips. Back
##     or Esc returns to the pause menu (main.gd `escape()`).
##   - Quit to title asks once more ("Sure? Press again"), as nothing's saved. Moving off it, it doesn't.
##   - It runs while the game's paused, on real time. It decides nothing in the game: what's chosen goes to main.gd
##     (`chosen`), and the volumes and full screen to the player's settings, as the title's Settings page does.
## Every line on it is 5 words at most, the author's rule for whatever the player reads.

## A line chosen that main.gd acts on: "resume", "music" or "effects" (mute it or bring it back), "title".
signal chosen(item: String)

const PlanNote := preload("res://scripts/plan_note.gd")
const TitleMenu := preload("res://scripts/title_menu.gd")
const GameSettings := preload("res://scripts/game_settings.gd")

const TITLE := "PAUSED"
const KEYS_TITLE := "CONTROLS"
const GUIDE_TITLE := "HOW TO PLAY"
const GUIDE_PAGE := "guide"
const ITEMS := ["Resume", "Music", "Effects", "Full screen", "Controls", "How to play", "Quit to title"]
const MUSIC := 1
const EFFECTS := 2
const FULL_SCREEN := 3
const CONTROLS := 4
const HOW_TO_PLAY := 5
const QUIT := 6
const CONFIRM := "Sure? Press again"
const MUTED := "muted"
const BACK := "Back"
const BACK_TO_MENU := "Back to menu"
## The game's keys (main.gd INPUTS, and its own Tab, M and N) in two columns, a ruled line each: what it does, and its
## keys. Back takes its last line.
const KEYS_LEFT := [["Move", "WASD or arrows"], ["Run", "Shift"], ["Sneak", "Ctrl or C"], ["Jump", "F"],
	["Grab", "E or click"], ["Chitter", "Space"]]
const KEYS_RIGHT := [["Climb", "walk into tree"], ["Zoom", "mouse wheel"], ["TO DO list", "Tab"],
	["Mute music", "M"], ["Mute effects", "N"]]

## In the picture's pixels (plan_note.gd's): the lines' writing size; where a volume's ticks start, right of its line's
## left; the ticks' size and gap, and how faint those above the volume (or all, muted) are; the gap before "muted".
const ITEM_SIZE := 34
const TICKS_AT := 170.0
const TICK := Vector2(4.0, 24.0)
const TICK_GAP := 15.0
const TICK_FAINT := 0.25
const MUTED_GAP := 16.0
## The keys' page: their writing size, where its second column starts, and the gap between what a key does and its
## keys, which line up down each column.
const KEY_SIZE := 25
const RIGHT_COLUMN := 548.0
const KEY_GAP := 16.0
const KEY_FIRST_RULE := 185.0
const KEY_RULE_GAP := 43.0
const MENU_FIRST_RULE := 194.0
const MENU_RULE_GAP := 56.8
## Its own paper (the TO DO page's facets fall by 11), and the raccoon's dirty paw prints on it.
const PAPER_SEED := 23
const SMUDGES := [Vector3(772, 120, 24), Vector3(215, 318, 30)]

## True while it's up (or coming up).
var open := false
## Which page: "main" (PAUSED) or "keys" (CONTROLS).
var page := "main"
## The line marked on the first page (ITEMS). On the keys' page Back's always marked, and this stays where it was.
var pick := 0
## True once Quit to title has been chosen once: chosen again, it's back to the title.
var confirming := false

var _clock := 0.0
## How far (0..1) it's up.
var _up := 0.0
## When full screen was last turned on, on _clock, for its stamp's pop.
var _stamped := -10.0
var _page: Control
var _chalk: Control
var _hand: FontVariation
var _title_font: FontVariation


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title_font = FontVariation.new()
	_title_font.base_font = PlanNote.FONT
	_title_font.spacing_glyph = PlanNote.TITLE_SPACING
	_title_font.variation_embolden = PlanNote.THIN
	_hand = FontVariation.new()
	_hand.base_font = PlanNote.FONT
	_hand.variation_embolden = PlanNote.THIN
	var paper := PlanNote.facets(PlanNote.page_outline(), PAPER_SEED, PlanNote.FACET)
	_page = PlanNote.Layer.new(func(item: CanvasItem) -> void: PlanNote.paint_page(item, paper))
	_page.size = PlanNote.PICTURE
	_page.pivot_offset = PlanNote.PICTURE * 0.5
	_page.visible = false
	add_child(_page)
	_chalk = PlanNote.Layer.new(_paint_chalk)
	_chalk.size = PlanNote.PICTURE
	_chalk.material = TitleMenu.chalk()
	_page.add_child(_chalk)
	get_viewport().size_changed.connect(_place_page)


## Esc (main.gd `toggle_pause()`): up, on its first page with Resume marked, the settings read afresh; or away.
func set_open(on: bool) -> void:
	open = on
	if on:
		page = "main"
		pick = 0
		confirming = false
		GameSettings.load_settings()
		# Since 20 Dec 2026 (Assignment 10's front door): it takes the keyboard's focus as it opens, and gives it back as
		# it closes. Its keys are read in `_unhandled_input()`, focused or not.
		focus_mode = Control.FOCUS_ALL
		grab_focus.call_deferred()
	elif has_focus():
		release_focus()
	_name_for_readers()


## True while it's on the keys' page (main.gd: Esc turns back from there rather than carrying on).
func on_keys() -> bool:
	return open and page != "main"


## Back one page: the guide returns to Controls, and Controls to the pause menu.
func back() -> void:
	var came_from := page
	page = "main"
	pick = HOW_TO_PLAY if came_from == GUIDE_PAGE else CONTROLS


## How far (0..1) it's up (for the tests).
func up() -> float:
	return _up


## Since 20 Dec 2026 (Assignment 10's front door): what a screen reader announces for the page, as its words are drawn
## in code (draw_string carries no name): the page, the line marked, and any warning about the settings.
func _name_for_readers() -> void:
	var title := TITLE if page == "main" else (GUIDE_TITLE if page == GUIDE_PAGE else KEYS_TITLE)
	var line := ""
	for piece in layout():
		if piece.line == marked() and piece.line != -1:
			line = piece.text
			break
	accessibility_name = "%s: %s" % [title.capitalize(), line] if line != "" else title.capitalize()
	accessibility_description = GameSettings.warning


func _process(delta: float) -> void:
	if open:
		_name_for_readers()
	# On real time, whatever speed the game runs at.
	if Engine.time_scale > 0.0:
		delta /= Engine.time_scale
	_clock += delta
	_up = move_toward(_up, 1.0 if open else 0.0, delta / PlanNote.OPEN_TIME)
	_page.visible = _up > 0.0
	if _page.visible:
		_place_page()
		_chalk.queue_redraw()
	queue_redraw()


## The page in the middle of the window, rising into place from below as it comes up, as the TO DO page does.
func _place_page() -> void:
	var view := get_viewport_rect().size
	var s := minf(view.x / PlanNote.PICTURE.x, view.y / PlanNote.PICTURE.y)
	var e := _up * _up * (3.0 - 2.0 * _up)
	_page.scale = Vector2(s, s)
	_page.position = view * 0.5 - _page.pivot_offset + Vector2(0.0, (1.0 - e) * view.y * 0.9)
	_page.rotation = deg_to_rad(PlanNote.TURN - (1.0 - e) * 6.0)


## The darkening behind the page: the TO DO page's night blue.
func _draw() -> void:
	if _up <= 0.0:
		return
	var view := get_viewport_rect().size
	var colors := []
	for c: Color in PlanNote.BACKDROP:
		colors.append(Color(c, PlanNote.BACKDROP_ALPHA * _up))
	var mid := view.y * 0.35
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(view.x, 0), Vector2(view.x, mid), Vector2(0, mid)]),
		PackedColorArray([colors[0], colors[0], colors[1], colors[1]]))
	draw_polygon(PackedVector2Array([Vector2(0, mid), Vector2(view.x, mid), view, Vector2(0, view.y)]),
		PackedColorArray([colors[1], colors[1], colors[2], colors[2]]))


# --- What's on it ------------------------------------------------------------------

## The height of ruled line `i`, and where writing on it starts, right of the margin (as the TO DO page's tasks).
static func _rule(i: int) -> float:
	return MENU_FIRST_RULE + mini(i, 5) * MENU_RULE_GAP


static func _left(rule: float) -> float:
	var margin: Array = PlanNote.MARGIN
	return lerpf(margin[0].x, margin[1].x, inverse_lerp(margin[0].y, margin[1].y, rule)) + PlanNote.INDENT


func _width(text: String, font_size: int) -> float:
	return _hand.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


func _piece(text: String, at: Vector2, font_size: int, line: int) -> Dictionary:
	return {"text": text, "at": at, "font_size": font_size, "right": at.x + _width(text, font_size), "line": line}


## What's written on the page now, below its title, as the drawing and the tests see it: each piece's words, where
## its baseline starts and where it ends on the right (in the picture's pixels), its size, and the line it marks with
## (-1: none). On the first page each line's name is a piece, and "muted" another; on the keys' page what each key
## does and its keys are two, and Back marks with 0.
func layout() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if page == "main":
		for i in ITEMS.size():
			var rule := _rule(i)
			var x := 260.0 if i == HOW_TO_PLAY else (RIGHT_COLUMN if i == QUIT else _left(rule))
			var base := Vector2(x, rule - PlanNote.ABOVE_RULE)
			out.append(_piece(CONFIRM if i == QUIT and confirming else ITEMS[i], base, ITEM_SIZE, i))
			if (i == MUSIC or i == EFFECTS) and _muted(i):
				var after := base.x + TICKS_AT + GameSettings.STEPS * TICK_GAP + MUTED_GAP
				out.append(_piece(MUTED, Vector2(after, base.y), ITEM_SIZE, -1))
		# Since 20 Dec 2026 (Assignment 10's save rules): a setting that couldn't be read or saved, on the line under
		# the last (game_settings.gd `warning`).
		if GameSettings.warning != "":
			var under := MENU_FIRST_RULE + 6 * MENU_RULE_GAP
			out.append(_piece(GameSettings.warning, Vector2(_left(under), under - PlanNote.ABOVE_RULE), KEY_SIZE, -1))
		return out
	if page == GUIDE_PAGE:
		out.append(_piece("Walk into a bush to hide.", Vector2(440, 247), KEY_SIZE, -1))
		out.append(_piece("Wait out their search.", Vector2(440, 304), KEY_SIZE, -1))
		out.append(_piece("Chitter draws one camper.", Vector2(440, 361), KEY_SIZE, -1))
		out.append(_piece("Call elsewhere to split them.", Vector2(440, 418), KEY_SIZE, -1))
		out.append(_piece("Ctrl sneaks; Shift runs.", Vector2(440, 475), KEY_SIZE, -1))
		var nav_y := 500.0
		out.append(_piece(BACK_TO_MENU, Vector2(715, nav_y), KEY_SIZE, 0))
		return out
	for column: Array in [KEYS_LEFT, KEYS_RIGHT]:
		var widest := 0.0
		for key: Array in column:
			widest = maxf(widest, _width(key[0], KEY_SIZE))
		for r in column.size():
			var rule := KEY_FIRST_RULE + r * KEY_RULE_GAP
			var x := _left(rule) if column == KEYS_LEFT else RIGHT_COLUMN
			out.append(_piece(column[r][0], Vector2(x, rule - PlanNote.ABOVE_RULE), KEY_SIZE, -1))
			out.append(_piece(column[r][1], Vector2(x + widest + KEY_GAP, rule - PlanNote.ABOVE_RULE), KEY_SIZE, -1))
	var nav_y := 500.0
	out.append(_piece(BACK, Vector2(244, nav_y), ITEM_SIZE, 0))
	return out


## The words of each piece on the page now, its title first (for the tests).
func words() -> Array[String]:
	var title := TITLE if page == "main" else (GUIDE_TITLE if page == GUIDE_PAGE else KEYS_TITLE)
	var out: Array[String] = [title]
	for piece in layout():
		out.append(piece.text)
	return out


## The line marked now: on the pause page `pick`, or on either guide page its bottom link.
func marked() -> int:
	return pick if page == "main" or page == "keys" or page == GUIDE_PAGE else 0


## True while volume line `i`'s bus is muted (M or N, main.gd).
static func _muted(i: int) -> bool:
	var bus := AudioServer.get_bus_index("Music" if i == MUSIC else "SFX")
	return bus != -1 and AudioServer.is_bus_mute(bus)


## Where a volume line's ticks start.
static func _ticks_left(i: int) -> float:
	return _left(_rule(i)) + TICKS_AT


func _paint_chalk(item: CanvasItem) -> void:
	for print: Vector3 in SMUDGES:
		PlanNote.smudge(item, Vector2(print.x, print.y), print.z, 0.3 - print.x * 0.001)
	var title := TITLE if page == "main" else (GUIDE_TITLE if page == GUIDE_PAGE else KEYS_TITLE)
	var title_width := _title_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, PlanNote.TITLE_SIZE).x
	var title_at := Vector2(PlanNote.TITLE_X - title_width * 0.5,
		PlanNote.TITLE_CAP + PlanNote.TITLE_SIZE * PlanNote.CAP_HEIGHT)
	item.draw_string(_title_font, title_at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, PlanNote.TITLE_SIZE,
		Color(PlanNote.CHALK, PlanNote.TITLE_FILL))
	item.draw_string_outline(_title_font, title_at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, PlanNote.TITLE_SIZE,
		PlanNote.TITLE_RIM, PlanNote.CHALK)
	var half := title_width * 0.5 + 12.0
	PlanNote.stroke(item, [Vector2(PlanNote.TITLE_X - half, 134.0), Vector2(PlanNote.TITLE_X, 131.5),
		Vector2(PlanNote.TITLE_X + half, 129.0)], PlanNote.STROKE, PlanNote.CHALK, 1.0, 3)

	var mark := marked()
	if page == GUIDE_PAGE:
		_paint_guide(item)
	for piece in layout():
		item.draw_string(_hand, piece.at, piece.text, HORIZONTAL_ALIGNMENT_LEFT, -1, piece.font_size, PlanNote.CHALK)
		if piece.line == mark and piece.line != -1:
			_mark(item, piece)
	if page != "main":
		return
	for i: int in [MUSIC, EFFECTS]:
		_paint_ticks(item, i)
	var box := Vector2(PlanNote.BOX_X, _rule(FULL_SCREEN) - PlanNote.BOX_RISE)
	if GameSettings.fullscreen:
		PlanNote.stamp(item, box, PlanNote.STAMP, _clock - _stamped)
	else:
		PlanNote.empty_box(item, box, FULL_SCREEN, hash(ITEMS[FULL_SCREEN]))


## Three little field sketches, chalked on the same notebook page as its words.
func _paint_guide(item: CanvasItem) -> void:
	var chalk := PlanNote.CHALK
	# Hide: one compact bush, with eyes peeking between its leaves.
	for leaf: Vector2 in [Vector2(257, 281), Vector2(287, 262), Vector2(317, 277), Vector2(347, 261), Vector2(378, 279)]:
		item.draw_arc(leaf, 31.0, PI, TAU, 14, chalk, 2.8, true)
		PlanNote.stroke(item, [leaf + Vector2(-21, 14), leaf + Vector2(0, 1), leaf + Vector2(21, 14)],
			2.2, chalk, 1.0, int(leaf.x))
	item.draw_arc(Vector2(319, 286), 20.0, PI, TAU, 16, chalk, 2.8, true)
	item.draw_circle(Vector2(312, 278), 2.6, chalk)
	item.draw_circle(Vector2(326, 278), 2.6, chalk)
	PlanNote.stroke(item, [Vector2(236, 310), Vector2(301, 313), Vector2(365, 310), Vector2(407, 312)], 2.1, chalk, 1.0, 21)

	# Distract: the raccoon's chitter reaches a camper, who turns to look.
	var raccoon := Vector2(244, 391)
	item.draw_arc(raccoon, 16.0, 0.0, TAU, 18, chalk, 2.8, true)
	item.draw_circle(raccoon + Vector2(-5, -2), 2.2, chalk)
	item.draw_circle(raccoon + Vector2(5, -2), 2.2, chalk)
	PlanNote.stroke(item, [Vector2(234, 408), Vector2(244, 420), Vector2(256, 408)], 2.8, chalk, 1.0, 24)
	for radius: float in [22.0, 34.0, 46.0]:
		item.draw_arc(raccoon + Vector2(12, -4), radius, -0.72, 0.72, 12, chalk, 2.3, true)
	PlanNote.stroke(item, [Vector2(288, 420), Vector2(328, 423), Vector2(365, 419)], 2.2, chalk, 1.0, 28)
	PlanNote.stroke(item, [Vector2(352, 411), Vector2(366, 419), Vector2(352, 427)], 2.2, chalk, 1.0, 29)
	item.draw_arc(Vector2(385, 384), 14.0, 0.0, TAU, 18, chalk, 2.8, true)
	item.draw_line(Vector2(385, 399), Vector2(385, 424), chalk, 2.8, true)
	PlanNote.stroke(item, [Vector2(371, 407), Vector2(385, 412), Vector2(400, 406)], 2.2, chalk, 1.0, 30)

	# Sneak or run: three light paw marks, the raccoon crouched beside a bush.
	for foot: Vector2 in [Vector2(219, 479), Vector2(245, 469), Vector2(271, 479)]:
		item.draw_arc(foot + Vector2(4, 0), 4.0, 0.0, TAU, 12, chalk, 2.0, true)
		item.draw_circle(foot + Vector2(1, -5), 1.8, chalk)
		item.draw_circle(foot + Vector2(6, -5), 1.8, chalk)
	var crouch := Vector2(311, 468)
	item.draw_arc(crouch + Vector2(21, -8), 14.0, 0.0, TAU, 18, chalk, 2.8, true)
	item.draw_circle(crouch + Vector2(17, -10), 2.0, chalk)
	PlanNote.stroke(item, [crouch + Vector2(-27, 19), crouch + Vector2(-8, 4), crouch + Vector2(10, 12),
		crouch + Vector2(29, 17)], 3.2, chalk, 1.0, 31)
	for leaf: Vector2 in [Vector2(359, 474), Vector2(380, 460), Vector2(400, 476)]:
		item.draw_arc(leaf, 24.0, PI, TAU, 12, chalk, 2.4, true)


## A volume's chalk ticks on its line: as many bright as the volume, the rest faint; all faint while it's muted.
func _paint_ticks(item: CanvasItem, i: int) -> void:
	var volume := GameSettings.music if i == MUSIC else GameSettings.effects
	var muted := _muted(i)
	var left := _ticks_left(i)
	var bottom := _rule(i) - PlanNote.ABOVE_RULE
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(ITEMS[i])
	for k in GameSettings.STEPS:
		var color := PlanNote.CHALK
		if muted or k >= volume:
			color.a = TICK_FAINT
		var x := left + k * TICK_GAP + TICK_GAP * 0.5
		var lean := rng.randf_range(-1.5, 1.5)
		item.draw_line(Vector2(x - lean, bottom), Vector2(x + lean, bottom - TICK.y), color, TICK.x, true)


## The TO DO page's mark (plan_note.gd): a chalk arrow in front of `piece` and a wavy line under it.
func _mark(item: CanvasItem, piece: Dictionary) -> void:
	var left: float = piece.at.x
	var right: float = piece.right
	var mid: float = piece.at.y - piece.font_size * PlanNote.CAP_HEIGHT * 0.5
	var stroke := PlanNote.STROKE
	PlanNote.stroke(item, [Vector2(left - 38, mid), Vector2(left - 12, mid)], stroke, PlanNote.CHALK, 1.0, 7)
	PlanNote.stroke(item, [Vector2(left - 22, mid - 9), Vector2(left - 11, mid), Vector2(left - 22, mid + 9)], stroke,
		PlanNote.CHALK, 1.0, 8)
	var under: float = piece.at.y + 10.0
	PlanNote.stroke(item, [Vector2(left, under), Vector2(lerpf(left, right, 0.33), under + 2.5),
		Vector2(lerpf(left, right, 0.66), under - 1.5), Vector2(right, under + 1.0)], stroke * 0.8, PlanNote.CHALK,
		1.0, 9)


# --- Choosing ------------------------------------------------------------------

## A point on the page (in the picture's pixels) on the screen, and back.
func screen_point(local: Vector2) -> Vector2:
	return _page.get_global_transform() * local


func page_point(screen: Vector2) -> Vector2:
	return _page.get_global_transform().affine_inverse() * screen


## The middle of the words of the piece that marks with `line` (on the screen), for the tests' mouse.
func line_point(line: int) -> Vector2:
	for piece in layout():
		if piece.line == line:
			return screen_point(Vector2((piece.at.x + piece.right) * 0.5, piece.at.y - piece.font_size * 0.3))
	return Vector2.INF


## The middle of volume line `i`'s tick `k` (0..STEPS-1) on the screen, for the tests' mouse.
func tick_point(i: int, k: int) -> Vector2:
	return screen_point(Vector2(_ticks_left(i) + k * TICK_GAP + TICK_GAP * 0.5, _rule(i) - PlanNote.ABOVE_RULE - 10.0))


## The line that can be marked under `screen`, or -1: on the first page any of its lines; on either guide page, a
## bottom link.
func line_at(screen: Vector2) -> int:
	var local := page_point(screen)
	if page == "main":
		for i in ITEMS.size():
			var rule := _rule(i)
			if local.y > rule - PlanNote.HOVER_ABOVE and local.y < rule + PlanNote.HOVER_BELOW \
					and local.x > PlanNote.MARGIN[0].x - 20.0 and local.x < PlanNote.BOX_X + PlanNote.SQUARE:
				if i < HOW_TO_PLAY:
					return i
				for piece: Dictionary in layout():
					if piece.line == i and local.x >= piece.at.x - 40.0 and local.x <= piece.right + 60.0:
						return i
		return -1
	for piece in layout():
		if piece.line >= 0 and Rect2(piece.at.x - 40.0, piece.at.y - PlanNote.HOVER_ABOVE + PlanNote.ABOVE_RULE,
				piece.right - piece.at.x + 60.0, PlanNote.HOVER_ABOVE + PlanNote.HOVER_BELOW).has_point(local):
			return piece.line
	return -1


func _unhandled_input(event: InputEvent) -> void:
	if not open:
		return
	# Taken now: Quit to title takes the page out of the tree as it's chosen.
	var viewport := get_viewport()
	if event is InputEventKey and event.pressed:
		var used := true
		match event.physical_keycode:
			KEY_UP, KEY_W:
				_move(-1)
			KEY_DOWN, KEY_S:
				_move(1)
			KEY_LEFT, KEY_A:
				_adjust(-1)
			KEY_RIGHT, KEY_D:
				_adjust(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E:
				if not event.echo:
					_choose()
			_:
				used = false
		if used:
			viewport.set_input_as_handled()
	elif (event is InputEventMouseMotion or event is InputEventMouseButton) and _up >= 0.9:
		var line := line_at(event.position)
		if line == -1:
			return
		if page != "main":
			_set_pick(line)
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_click(page_point(event.position))
			viewport.set_input_as_handled()


func _set_pick(i: int) -> void:
	if i != pick:
		confirming = false
	pick = i


func _move(by: int) -> void:
	if page == "main":
		_set_pick(posmod(pick + by, ITEMS.size()))


## Left or Right: a volume a step down or up, or full screen on or off.
func _adjust(by: int) -> void:
	if page != "main":
		return
	match pick:
		MUSIC:
			_set_volume(MUSIC, GameSettings.music + by)
		EFFECTS:
			_set_volume(EFFECTS, GameSettings.effects + by)
		FULL_SCREEN:
			_toggle_full_screen()


## A click on the marked line: on a volume's ticks, the volume up to the tick clicked (just left of them, none);
## anywhere else, as Enter.
func _click(local: Vector2) -> void:
	if page == "main" and (pick == MUSIC or pick == EFFECTS) and local.x >= _ticks_left(pick) - TICK_GAP:
		_set_volume(pick, floori((local.x - _ticks_left(pick)) / TICK_GAP) + 1)
	else:
		_choose()


func _choose() -> void:
	if page == GUIDE_PAGE:
		page = "main"
		pick = HOW_TO_PLAY
		return
	if page == "keys":
		page = "main"
		pick = CONTROLS
		return
	match pick:
		0:
			chosen.emit("resume")
		MUSIC:
			chosen.emit("music")
		EFFECTS:
			chosen.emit("effects")
		FULL_SCREEN:
			_toggle_full_screen()
		4:
			page = "keys"
			pick = 0
		HOW_TO_PLAY:
			page = GUIDE_PAGE
			pick = 0
		QUIT:
			if confirming:
				chosen.emit("title")
			else:
				confirming = true


## Volume line `i` to `step` (0..STEPS), kept in the player's settings, as the title's Settings page does; muted, it's
## brought back first (main.gd).
func _set_volume(i: int, step: int) -> void:
	if _muted(i):
		chosen.emit("music" if i == MUSIC else "effects")
	if i == MUSIC:
		GameSettings.music = clampi(step, 0, GameSettings.STEPS)
	else:
		GameSettings.effects = clampi(step, 0, GameSettings.STEPS)
	GameSettings.apply()
	GameSettings.save_settings()


func _toggle_full_screen() -> void:
	GameSettings.fullscreen = not GameSettings.fullscreen
	if GameSettings.fullscreen:
		_stamped = _clock
	GameSettings.apply()
	GameSettings.save_settings()

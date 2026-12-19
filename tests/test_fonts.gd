extends SceneTree
## Every word the game puts on the screen in its one hand, Patrick Hand (16 Dec 2026; the author: "i need the fonts
## of the Run to match the ones we have all the fonts anywhere in the game should be consistent"). Till then the
## finale's "RUN!" and "To be continued" (camp_finale.gd `_card`), and the developer's panels, were in Godot's own
## font. It walks the real level's tree and checks every label, button and rich text label in it (bold included),
## and any Label3D, resolves to assets/fonts/PatrickHand-Regular.ttf, itself or a FontVariation of it:
##   - under the title: the wake prompt, and the title's own writing (title_menu.gd FONT);
##   - in play at the developer menu's "free" point, with F1's menu, V's camera panel and F3's map view open: those
##     three, the pause page's and the TO DO list's hands, and the finale's card, shown with "RUN!" as the chase
##     starts it (`_flash()`), written as the hints are (spotlight.gd: in chalk, with a dark rim);
##   - the bubble demo's list (bubble_demo.gd, `--bubble-demo`), added to that level.
## And that no script of the game's loads any other font. Drawn with draw_string(), the title, the TO DO list, the
## pause page and the key prompts are checked by the font they draw with. Run it from the project folder:
##   bash scripts/run-test.sh test_fonts.gd 60
## It prints PASS or FAIL per check and quits with exit code 1 if any check fails.
## Written by Claude Code on 16 Dec 2026.

const DevMenu := preload("res://scripts/dev_menu.gd")
const TitleMenu := preload("res://scripts/title_menu.gd")
const PlanNote := preload("res://scripts/plan_note.gd")
const PauseMenu := preload("res://scripts/pause_menu.gd")
const CampInput := preload("res://scripts/camp_input.gd")
const Spotlight := preload("res://scripts/spotlight.gd")
const BubbleDemo := preload("res://scripts/bubble_demo.gd")
const HAND := "res://assets/fonts/PatrickHand-Regular.ttf"
## The game's own scripts, where a font could be loaded.
const SCRIPT_DIRS := ["res://scripts", "res://props", "res://effects"]

var level: Node
var _checks := 0
var _failed := 0


func _initialize() -> void:
	print("Fonts: every word on the screen in Patrick Hand, %d physics ticks a second" % Engine.physics_ticks_per_second)
	_run()


func _check(what: String, ok: bool, got: Variant = "") -> void:
	_checks += 1
	if not ok:
		_failed += 1
	print("%s  %s  (got %s)" % ["PASS" if ok else "FAIL", what, str(got)])


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _key(key: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = key
		ev.physical_keycode = key
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await _frames(2)


func _start(point: String) -> void:
	if level:
		level.queue_free()
		await _frames(2)
	DevMenu._next = point
	level = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await _frames(30)


## True for Patrick Hand itself, or a FontVariation of it (however many deep).
static func _is_hand(font: Font) -> bool:
	while font is FontVariation:
		font = (font as FontVariation).base_font
	return font != null and font.resource_path == HAND


## Every node under `node` that writes text, each with the fonts it writes in: {path, fonts: [Font]}.
func _writers(node: Node, out: Array = []) -> Array:
	if node is RichTextLabel:
		var rich := node as RichTextLabel
		out.append({"node": node, "fonts": [rich.get_theme_font(&"normal_font"), rich.get_theme_font(&"bold_font")]})
	elif node is Label or node is Button or node is LineEdit or node is TextEdit:
		out.append({"node": node, "fonts": [(node as Control).get_theme_font(&"font")]})
	elif node is Label3D:
		out.append({"node": node, "fonts": [(node as Label3D).font]})
	for child in node.get_children(true):
		_writers(child, out)
	return out


## The writers not in Patrick Hand, as "name: font" strings; and how many there were in all.
func _odd_ones(writers: Array) -> Array:
	var odd: Array = []
	for w: Dictionary in writers:
		for font in w.fonts:
			if not _is_hand(font):
				odd.append("%s: %s" % [(w.node as Node).name, font.resource_path if font else "none"])
				break
	return odd


func _all_hand(nodes: Array) -> bool:
	for w: Dictionary in _writers(root):
		if nodes.has(w.node):
			for font in w.fonts:
				if not _is_hand(font):
					return false
	return true


func _under(node: Node) -> Array:
	return _writers(node).map(func(w: Dictionary) -> Node: return w.node)


func _run() -> void:
	# The game's scripts load no font but Patrick Hand, and none from the system.
	var loaded: Array = []
	for dir: String in SCRIPT_DIRS:
		for file in DirAccess.get_files_at(dir):
			if not file.ends_with(".gd"):
				continue
			var source := FileAccess.get_file_as_string(dir.path_join(file))
			var found := RegEx.create_from_string("res://[^\"']+\\.(ttf|otf|woff2?|fnt)").search_all(source)
			for m in found:
				if m.get_string() != HAND:
					loaded.append("%s: %s" % [file, m.get_string()])
			if source.contains("SystemFont"):
				loaded.append("%s: SystemFont" % file)
	_check("the game's scripts load no font but Patrick Hand", loaded.is_empty(), loaded if loaded else "none other")
	_check("drawn writing (the title, the TO DO list, the pause page, the key prompts) in Patrick Hand",
		_is_hand(TitleMenu.FONT) and _is_hand(PlanNote.FONT) and _is_hand(CampInput.FONT),
		"title %s, TO DO %s, prompts %s" % [_is_hand(TitleMenu.FONT), _is_hand(PlanNote.FONT), _is_hand(CampInput.FONT)])

	# Under the title.
	await _start("")
	var wake: Label = level.get("_wake_prompt")
	var title_writers := _writers(root)
	_check("under the title: every label in Patrick Hand, the wake prompt among them",
		wake != null and _under(root).has(wake) and _odd_ones(title_writers).is_empty(),
		"%d writers, odd ones %s" % [title_writers.size(), _odd_ones(title_writers)])

	# In play, at the developer menu's "free" point, F1's menu, V's camera panel and F3's map view open.
	await _start("free")
	await _key(KEY_F1)
	await _key(KEY_V)
	await _key(KEY_F3)
	var dev: Node = null
	for child in level.get_children():
		if child is DevMenu:
			dev = child
	var tuner: Control = level.get("_tuner")
	var leads_label: Label = null
	for node in root.find_children("*", "Label", true, false):
		if (node as Label).text.begins_with("Occupancy map (F3)"):
			leads_label = node
	var dev_panel: Control = dev.get("_panel") if dev else null
	_check("F1, V and F3: the developer's three panels up",
		dev_panel != null and dev_panel.visible and tuner != null and tuner.visible and leads_label != null
		and leads_label.is_visible_in_tree(),
		"F1 %s, V %s, F3 %s" % [dev_panel != null and dev_panel.visible, tuner != null and tuner.visible,
		leads_label != null and leads_label.is_visible_in_tree()])
	var dev_writers := _under(dev_panel) if dev_panel else []
	_check("F1's developer menu: its title, its buttons and its status in Patrick Hand",
		dev_writers.size() >= 5 and _all_hand(dev_writers), "%d writers" % dev_writers.size())
	var tuner_writers := _under(tuner) if tuner else []
	_check("V's camera panel: its labels and buttons in Patrick Hand",
		tuner_writers.size() >= 5 and _all_hand(tuner_writers), "%d writers" % tuner_writers.size())
	_check("F3's map view: its label in Patrick Hand", leads_label != null and _all_hand([leads_label]),
		leads_label.get_theme_font(&"font").resource_path if leads_label else "none")

	var finale: Node = level.finale
	var card: Label = finale.get("_card")
	finale.call("_flash", "RUN!")
	await _frames(2)
	_check("\"RUN!\": up, in Patrick Hand", card.visible and card.text == "RUN!" and _all_hand([card]),
		"\"%s\", %s" % [card.text, card.get_theme_font(&"font").resource_path])
	_check("\"RUN!\" written as the hints are: in chalk, with the hints' dark rim",
		card.get_theme_color(&"font_color") == TitleMenu.CHALK and card.material is ShaderMaterial
		and (card.material as ShaderMaterial).shader == TitleMenu.chalk().shader
		and card.get_theme_color(&"font_outline_color") == Color(Spotlight.TINT, 0.9)
		and card.get_theme_constant(&"outline_size") == 10,
		"colour %s, rim %s %d" % [card.get_theme_color(&"font_color").to_html(), card.get_theme_color(
		&"font_outline_color").to_html(), card.get_theme_constant(&"outline_size")])
	finale.call("_show_card", "To be continued")
	await _frames(2)
	_check("\"To be continued\": the same card, in Patrick Hand",
		card.visible and card.text == "To be continued" and _all_hand([card]), card.text)
	finale.call("_hide_card")

	var pause: PauseMenu = level.get("_pause")
	_check("the pause page and the TO DO list write in Patrick Hand",
		_is_hand(pause.get("_hand")) and _is_hand(pause.get("_title_font")) and _is_hand(level.get("_plan").get("_hand"))
		and _is_hand(level.get("_plan").get("_title_font")), "")

	var play_writers := _writers(root)
	_check("in play: every label, button and rich text label in Patrick Hand",
		play_writers.size() >= 12 and _odd_ones(play_writers).is_empty(),
		"%d writers, odd ones %s" % [play_writers.size(), _odd_ones(play_writers)])

	# The bubble demo's list, added to the level.
	var demo := BubbleDemo.new()
	demo.level = level
	level.add_child(demo)
	await _frames(2)
	var lists := root.find_children("*", "RichTextLabel", true, false)
	_check("the bubble demo's list, bold included, in Patrick Hand",
		lists.size() >= 1 and _all_hand(lists) and (lists[0] as RichTextLabel).text.contains("[b]"),
		"%d lists" % lists.size())

	print("%d checks, %d failed" % [_checks, _failed])
	print("RESULT: %s" % ("PASS" if _failed == 0 else "FAIL"))
	quit(1 if _failed else 0)

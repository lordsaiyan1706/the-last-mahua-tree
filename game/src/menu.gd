class_name Menu
extends VBoxContainer
## A column of words to choose from, by mouse, keys or gamepad. Pages stack: Esc or B goes back one. A page may also be a control of its own (chapter_list.gd).

signal closed                            # back was pressed on the first page
signal shown                             # another page, or the same one with a new value
const CREAM := Color(0.98, 0.90, 0.74)
const LIT := Color(1.0, 0.72, 0.30)
const INK := Color(0.028, 0.016, 0.006)
const LIGHT := Color(0.931, 0.855, 0.703)          # CREAM, a little quieter: a word that is not chosen, where there is a stroke
const STATES: Array[StringName] = [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color", &"font_hover_pressed_color"]
const Brush := preload("res://src/menu_brush.gd")
var size_of_text := 46
var room := 980.0                        # how high a page may be: a longer one is written smaller
var align := HORIZONTAL_ALIGNMENT_CENTER
var stroke: Texture2D                     # a brush stroke behind the chosen word, which then is dark (the title screen)
var stroke_from := Vector2.ZERO          # where the stroke begins, seen from the word, at the size the text has on the first page
var stroke_scale := 1.0
var first_size := 0                      # the first page may have its own size, and
var tight := 14                          # its own room between the lines
var plain := true                        # an outline round the letters
var _pages: Array[Callable] = []
var _font: Font = load("res://assets/fonts/Alegreya.ttf")


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_theme_constant_override(&"separation", 14)


## build returns the page's entries: [text or Callable giving text, what to do]. An entry with no action is a heading. A third part, true: it is a setting,
## shown again with its new value. A fourth: what left does.
func open(build: Callable) -> void:
	_pages.append(build)
	_show()


func back() -> void:
	_pages.pop_back()
	Sound.play(&"rustle_0", 0.4)
	if _pages.is_empty(): closed.emit()
	else: _show()


func clear() -> void:
	_pages.clear()
	for c in get_children(): remove_child(c); c.queue_free()


func depth() -> int: return _pages.size()


func _show(keep := 0) -> void:
	for c in get_children(): remove_child(c); c.queue_free()
	var first: Button = null
	var i := 0
	var big := first_size if first_size > 0 and depth() == 1 else size_of_text
	add_theme_constant_override(&"separation", tight if first_size > 0 and depth() == 1 else 14)
	var page: Variant = _pages[-1].call()
	own = page as Control if page is Control else null
	if own != null:                                                           # it draws itself, and knows its own way about
		add_child(own)
		if not get_parent() is Container: reset_size()
		_page_of = _pages.size()
		_quiet = true
		own.call(&"choose")
		_quiet = false
		shown.emit()
		return
	for entry: Array in page:
		if entry.size() == 1:
			var l := Label.new()
			l.text = entry[0]
			l.horizontal_alignment = align
			_dress(l, big - 12, CREAM * Color(0.85, 0.85, 0.85, 0.85))
			add_child(l)
			continue
		var b := Button.new()
		b.text = entry[0]
		b.flat = true
		b.alignment = align
		_dress(b, big, CREAM * (Color(0.82, 0.82, 0.82) if stroke == null else Color(0.95, 0.95, 0.95)))
		for state: StringName in [&"font_hover_color", &"font_focus_color", &"font_pressed_color", &"font_hover_pressed_color"]: b.add_theme_color_override(state, LIT)
		b.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
		if stroke != null:
			for state: StringName in STATES: b.add_theme_color_override(state, LIGHT)          # the brush darkens them (menu_brush.gd)
			for quiet: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]: b.add_theme_stylebox_override(quiet, _nothing)
		var number := i
		b.focus_entered.connect(_moved)
		b.mouse_entered.connect(b.grab_focus)
		var act := func(which: int) -> void:
			took()
			if _brush != null: _brush.taken()
			(entry[which] as Callable).call()
			if entry.size() > 2 and not _pages.is_empty(): _again = true; _show(number)         # a setting: show its new value
		b.pressed.connect(func() -> void: act.call(3 if entry.size() > 3 and _on_left_arrow(b) else 1))
		if entry.size() > 3:                                                  # left and right: the one before, the next
			b.gui_input.connect(func(e: InputEvent) -> void:
				if e.is_action_pressed(&"ui_left"): b.accept_event(); act.call(3)
				elif e.is_action_pressed(&"ui_right"): b.accept_event(); act.call(1))
		add_child(b)
		if first == null or i == keep: first = b
		i += 1
	var high := get_combined_minimum_size().y
	if high > room:
		for c: Control in get_children(): c.add_theme_font_size_override(&"font_size", int(c.get_theme_font_size(&"font_size") * room / high))
	if not get_parent() is Container: reset_size()
	_quiet = true                                                             # the page chooses this word, not the player
	if first != null: first.grab_focus()
	_quiet = false
	if stroke != null:
		if _brush == null:
			_brush = Brush.new()
			_brush.menu = self
			add_child(_brush, false, Node.INTERNAL_MODE_FRONT)                # behind the words, and no word itself
		if _page_of != _pages.size() or keep == 0 and not _again: _brush.new_page()
		_page_of = _pages.size()
	_again = false
	shown.emit()


var own: Control                         # the page that is showing, if it is a control of its own
var _brush: Brush                        # what shows the chosen word, where there is a stroke
var _page_of := 0
var _again := false                      # the same page once more, with a new value
var _quiet := false
var _last_moved := -1000


## A word is taken.
func took() -> void: Sound.play(&"menu_choose", 0.55, randf_range(0.97, 1.03), 3)


## Another word is chosen: a fingertip on hollow wood. Running over many words it does not rattle.
func _moved() -> void:
	if _quiet: return
	var now := Time.get_ticks_msec()
	if now - _last_moved > 55: Sound.play(&"menu_move", 0.42 if now - _last_moved > 220 else 0.26, randf_range(0.94, 1.08), 3)
	_last_moved = now


## Was it the arrow before the value that the mouse or the finger touched? Keys and gamepad have left and right for that.
func _on_left_arrow(b: Button) -> bool:
	if not _pointer or not b.text.contains("‹"): return false
	var size := b.get_theme_font_size(&"font_size")
	var wide := func(s: String) -> float: return _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var from: float = (b.size.x - wide.call(b.text)) * (0.5 if b.alignment == HORIZONTAL_ALIGNMENT_CENTER else 0.0)
	var x := _touched.x - b.global_position.x - from
	return x > wide.call(b.text.get_slice("‹", 0)) - 24.0 and x < wide.call(b.text.get_slice("‹", 0) + "‹") + 24.0


var _nothing := StyleBoxEmpty.new()


var _touched := Vector2.ZERO
var _pointer := false                    # was the last press made with the mouse or a finger?


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		_pointer = true
		_touched = event.position
	elif event is InputEventKey or event is InputEventJoypadButton or event is InputEventAction: _pointer = false
	# nothing is chosen, because a finger or the mouse was elsewhere: the first press of a key or a stick chooses again
	if _pages.is_empty() or not is_visible_in_tree() or get_viewport().gui_get_focus_owner() != null: return
	for a: StringName in [&"ui_up", &"ui_down", &"ui_accept"]:
		if not event.is_action_pressed(a): continue
		if own != null: own.call(&"choose"); get_viewport().set_input_as_handled(); return
		for c in get_children(): if c is Button: (c as Button).grab_focus(); get_viewport().set_input_as_handled(); return


func _dress(c: Control, size: int, colour: Color) -> void:
	c.add_theme_font_override(&"font", _font)
	c.add_theme_font_size_override(&"font_size", size)
	c.add_theme_color_override(&"font_color", colour)
	c.add_theme_color_override(&"font_shadow_color", Color(0, 0, 0, 0.7))
	c.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.35))
	c.add_theme_constant_override(&"outline_size", 6 if plain else 0)


# ------------------------------------------------------------------ pages every menu shares

func settings() -> Array: return [["Settings"], ["Music:  " + ("on" if Sound.music_on else "off"), Sound.turn_music, true], ["Sound", open.bind(sound)], ["Graphics", open.bind(graphics)], ["Vibration", open.bind(vibration)], ["Help", open.bind(help)], ["Controls", open.bind(controls)], ["Credits", open.bind(credits)], ["Back", back]]


## The recordings of animals may be used if these names are where players can find them (docs/CREDITS.md).
func credits() -> Array:
	return [["The birds, frogs and squirrels were recorded in India by"], ["Arbor Chetia,  Ashwin,  Ashwin A,  Ben Costamagna"], ["Firos AK,  Jagdish Singh Negi,  JN Prasad,  Jono"], ["Malaika Mathew Chawla,  Nandan Sreejith,  P Jeganathan"], ["Ram Dayal Vaishnav,  renjus box,  Seema Merchant"], ["Siya ul haque,  Smruthi KP,  Stuart Fisher,  Sunny Joseph"], ["shared on iNaturalist under CC BY 4.0"], ["shortened and cleaned for this game"], ["creativecommons.org/licenses/by/4.0"], ["Back", back]]


func sound() -> Array:
	return [["Sound"], ["All sound:  " + Sound.NAMES[Sound.level], Sound.next_level, true]] + ([_louder("Music", &"Music")] if Sound.music_on else []) + [_louder("The forest", &"Forest"), _louder("Effects", &"Effects"), _louder("The storyteller", &"Voice"), ["Back", back]]


## Pressed or right: louder. Left: softer.
func _louder(name: String, group: StringName) -> Array:
	return ["%s:  ‹  %d  ›" % [name, Sound.volumes[group]], func() -> void: Sound.turn(group, 1 if Sound.volumes[group] < 10 else -10), true, func() -> void: Sound.turn(group, -1)]


## What is felt in the hands (haptics.gd). Each step is felt at once.
func vibration() -> Array:
	var page: Array = [["Vibration"], ["Strength:  ‹  %s  ›" % ("off" if Haptics.level == 0 else str(Haptics.level)), func() -> void: Haptics.turn(1 if Haptics.level < 10 else -10), true, func() -> void: Haptics.turn(-1)]]
	if not OS.has_feature("mobile"): page += [["Ground, water and wind:  " + ("on" if Haptics.land else "off"), Haptics.toggle_land, true, Haptics.toggle_land], ["off: only what happens is felt, nothing that goes on"]]
	return page + [[Haptics.said()], ["Back", back]]


## One thing to choose about the picture (graphics.gd): pressed it goes on to the next, left and right go both ways.
func _pick(name: String, what: String) -> Array: return ["%s:  ‹  %s  ›" % [name, Graphics.say(what)], Graphics.turn.bind(what, 1), true, Graphics.turn.bind(what, -1)]


func graphics() -> Array:
	var page: Array = [["Graphics"], _pick("Quality", "quality"), _pick("Resolution", "lines")]
	if Graphics.has_window():
		page.append(_pick("Screen", "window"))
		if Graphics.now.window == "window": page.append(_pick("Window size", "size"))
	elif Graphics.in_godot(): page.append(["inside Godot, the window belongs to Godot"])
	return page + [_pick("Brightness", "bright"), ["Light and effects", open.bind(effects)], ["Frames", open.bind(frames)], ["As it suits this device", Graphics.reset, true], ["Back", back]]


func effects() -> Array:
	return [["Light and effects"], _pick("Glow", "glow"), _pick("Mist and rays of light", "air"), _pick("Leaves and dust in the air", "specks"), _pick("Shaking of the picture", "shake"),
		["Lightning flashes:  " + ("off" if Journey.soft_light else "on"), Journey.toggle_flashes, true, Journey.toggle_flashes], ["Back", back]]


func frames() -> Array:
	return [["Frames"], _pick("In step with the screen", "vsync"), _pick("At most", "limit"), _pick("Show how many", "counter"), ["fewer frames spare a phone's battery"], ["Back", back]]


## For who wants it easier, and for whoever is trying the game on people.
func help() -> Array:
	return [["Help"], ["Gentle journey:  " + ("on" if Journey.easy else "off"), Journey.toggle_easy, true], ["the grey is slower; memory and breath last longer"], ["Words of help:  " + ("soon" if Journey.early_help else "only when I am stuck"), Journey.toggle_help, true], ["How long it took", open.bind(times)], ["Back", back]]


## Minutes and falls in each chapter, kept on this device only.
func times() -> Array:
	var page: Array = [["Kept on this device only"]]
	var t: Dictionary = Journey.times()
	var all := 0.0
	for c: Array in Journey.CHAPTERS:
		if not t.has(c[0]): continue
		var s: float = t[c[0]].get("seconds", 0.0)
		all += s
		page.append(["%s     %d min %02d s     falls %d" % [c[1], int(s / 60.0), int(s) % 60, int(t[c[0]].get("falls", 0))]])
	page.append(["All     %d min" % int(all / 60.0)])
	return page + [["Start counting again", Journey.forget_times, true], ["Back", back]]


func controls() -> Array:
	if Controls.touch: return [["Left thumb     lean to walk and run, up to climb"], ["A     jump. Hold it in the air to glide"], ["X     touch, when there is something to touch"], ["B     strike. Hold and let go: Bloom"], ["RB     rush through danger"], ["Y     send your light, or remember"], ["Back", back]]
	return [["Move     A  D   or arrows"], ["Jump, glide     Space   (hold in the air to glide)"], ["Climb, swim     W  S"], ["Touch     E"], ["Bamboo     hold W, let it bow, Space"], ["Strike     J   or left mouse   (hold and let go: Bloom)"], ["River's Way     K   or right mouse"], ["Send your light, remember     B"], ["Walk slowly     Shift"], ["Pause     Esc"], ["A gamepad works too"], ["Back", back]]


## Asks once before something that cannot be undone.
func sure(question: String, yes: String, act: Callable) -> Array:
	return [[question], ["No, go back", back], [yes, act]]

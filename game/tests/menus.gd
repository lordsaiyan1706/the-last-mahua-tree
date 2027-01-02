extends SceneTree
## Walks through the title screen, the opening, the pause menu and moving between chapters, with real key presses.
##   godot --headless --fixed-fps 60 --path game -s res://tests/menus.gd        (puts any real save back afterwards)

const SAVE := "user://journey.cfg"
var _kept := PackedByteArray()
var _bad := 0


func _init() -> void: _go.call_deferred()


func check(ok: bool, what: String) -> void:
	print("ok   " if ok else "FAIL ", what)
	if not ok: _bad += 1


func frames(n: int) -> void: for i in roundi(n / Engine.time_scale): await process_frame


func press(action: StringName) -> void:
	for down: bool in [true, false]:
		var e := InputEventAction.new()
		e.action = action
		e.pressed = down
		Input.parse_input_event(e)
		await frames(3)


## A gamepad's button, as the game gets it: not the first gamepad, for a phone does not always count from 0.
func button(which: JoyButton) -> void:
	for down: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = which
		e.device = 2
		e.pressed = down
		e.pressure = 1.0 if down else 0.0
		Input.parse_input_event(e)
		await frames(4)


func hold(e: InputEvent, n: int) -> void:
	for down: bool in [true, false]:
		var q := e.duplicate() as InputEvent
		q.set(&"pressed", down)
		Input.parse_input_event(q)
		await frames(n if down else 3)


func chosen() -> String:
	var b := root.gui_get_focus_owner() as Button
	return b.text if b != null else "nothing"


## The whole way with a gamepad only: choosing, going back, the pause menu, and scenes.
func _gamepad() -> void:
	Journey_title()
	await opened(40)
	check(chosen() == "Continue", "gamepad: the title screen has chosen \"%s\"" % chosen())
	await button(JOY_BUTTON_DPAD_DOWN)
	await button(JOY_BUTTON_DPAD_DOWN)
	check(chosen() == "Chapters", "the cross goes down to \"%s\"" % chosen())
	await button(JOY_BUTTON_A)
	check(words() == "The Fading Bloom | The Lamp Road | The Hornbill Tree | The River's Memory | The Bamboo Realm | The Spirit Woods | The Lost Patterns | The Heart of the Mahua | Back", "A opens the chapters, the first with what belongs to it: " + words())
	await button(JOY_BUTTON_B)
	check(words().begins_with("Continue"), "B goes back")
	root.gui_release_focus()
	await button(JOY_BUTTON_DPAD_DOWN)
	check(chosen() == "Continue", "with nothing chosen, the first press chooses again")
	await button(JOY_BUTTON_A)
	await opened(90)
	check(current_scene.name.to_lower() == root.get_node(^"Journey").current(), "A on Continue goes on with the journey: " + current_scene.name)
	await button(JOY_BUTTON_START)
	check(paused, "Start opens the pause menu")
	await button(JOY_BUTTON_B)
	check(not paused, "B closes it")
	await button(JOY_BUTTON_START)
	await button(JOY_BUTTON_A)
	check(not paused, "and so does A on its first word")
	Journey_title()
	await opened(40)
	await button(JOY_BUTTON_DPAD_DOWN)
	await button(JOY_BUTTON_A)
	await button(JOY_BUTTON_DPAD_DOWN)
	check(chosen() == "Begin anew", "New Journey asks first")
	await button(JOY_BUTTON_A)
	await opened(90)
	check(current_scene.name == "Chapter1" and current_scene.director != null, "A begins a new journey, with its opening")
	await headphones()
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.device = 2
	await hold(a, 6)
	await frames(90)
	check(current_scene.director != null and not current_scene.director._over, "a short press of A does not skip it")
	check(current_scene.page._skip.text == "Hold A to skip", "but says how: " + current_scene.page._skip.text)
	await hold(a, 80)
	await frames(60)
	check(current_scene.director == null and not current_scene.busy, "A held does")
	check(current_scene.page._skip.modulate.a < 0.01, "and its sign is gone")


## Finds a word in whatever menu is showing and presses it.
func choose(word: String) -> void:
	for b: Button in root.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text.begins_with(word): b.pressed.emit(); await frames(6); return
	check(false, "found \"%s\" in the menu" % word)


## Waits for whatever is being opened, then a little longer.
func opened(n: int) -> void:
	var end := Time.get_ticks_msec() + 30000
	for i in 120: if root.get_node(^"Journey").get("_loading") == "": await process_frame
	while root.get_node(^"Journey").get("_loading") != "" and Time.get_ticks_msec() < end: await process_frame
	await frames(n)


func words() -> String: return " | ".join(root.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.is_visible_in_tree()).map(func(b: Button) -> String: return b.text))


## The page of the chapters (chapter_list.gd): keys, stick, mouse and finger.
func _chapters() -> void:
	Journey_title()
	await opened(60)
	await choose("Chapters")
	await frames(30)
	var m: Node = current_scene._menu
	var list: Control = m.own
	var j: Node = root.get_node(^"Journey")
	var told: Array = j.told()
	check(told.size() == 6 and told[1] == [["chapter2", "The River's Memory"], [["stairs", "The Water Stairs"]]] and told[5][1].is_empty(), "six chapters, and what belongs to each")
	var names: Array = j.CHAPTERS.map(func(c: Array) -> String: return c[1])
	check(list._all.map(func(it: Dictionary) -> String: return it.name) == names + ["Back"], "every name as it is, in the order of the journey")
	check(chosen() == "The Fading Bloom" and list.open == 0, "the first is chosen and open")
	var went: Array = [chosen()]
	for i in names.size():
		await press(&"ui_down")
		went.append(chosen())
		await frames(6)
	check(went == names + ["Back"], "down goes through all of them %s" % [went])
	await press(&"ui_down")
	check(chosen() == "Back", "and stays at the end")
	went = [chosen()]
	for i in names.size(): await press(&"ui_up"); went.append(chosen())
	var back := names + ["Back"]
	back.reverse()
	check(went == back, "up goes back the same way, also quickly")
	await press(&"ui_down")
	await frames(30)
	check(chosen() == "The Lamp Road" and list.chosen().kind == &"level" and absf(m._brush._y + m.global_position.y - list.chosen().button.global_position.y - list.small * 0.5) < 1.0 and m._brush._x > 0.0, "the same stroke lies under a level, further in")
	await press(&"ui_left")
	check(chosen() == "The Fading Bloom", "left goes to its chapter")
	await press(&"ui_left")
	await frames(30)
	check(list.open == -1 and not words().contains("The Lamp Road"), "left again closes it")
	await press(&"ui_down")
	check(chosen() == "The River's Memory" and list.open == 1, "past what is closed")
	await press(&"ui_up")
	await press(&"ui_left")
	await press(&"ui_right")
	await frames(30)
	check(list.open == 0 and words().contains("The Lamp Road"), "right opens it again")
	# a stick that is held goes one step
	var e := InputEventJoypadMotion.new()
	e.device = 2
	e.axis = JOY_AXIS_LEFT_Y
	for v: float in [0.9, 1.0, 0.95, 0.0]:
		e = e.duplicate()
		e.axis_value = v
		Input.parse_input_event(e)
		await frames(3)
	check(chosen() == "The Lamp Road", "a stick held down goes one step: " + chosen())
	# nothing overlaps, and all of it is in the picture
	await frames(30)
	var low := 0.0
	var good := true
	for it: Dictionary in list._all:
		if not it.button.visible: continue
		good = good and it.button.position.y >= low - 6.0
		low = it.button.position.y + it.button.size.y
	check(good and low < 1000.0, "the rows lie under one another and fit (%.0f)" % low)
	# mouse and finger
	await click(list, "The Spirit Woods")
	await frames(40)
	check(list.open == 3 and current_scene.name == "Title" and words().contains("The Night Garden"), "a press on a closed chapter opens it")
	await click(list, "The Spirit Woods", true)
	await frames(40)
	check(list.open == -1, "its hook closes it")
	await click(list, "The Spirit Woods", true)
	await frames(40)
	check(list.open == 3, "and opens it")
	await click(list, "The Night Garden")
	await opened(90)
	check(current_scene.name.to_lower().contains("garden"), "a press on a level begins it: " + current_scene.name)
	Journey_title()
	await opened(40)
	await choose("Chapters")
	await frames(20)
	for i in 20: if chosen() != "The Heart of the Mahua": await press(&"ui_down")
	check(chosen() == "The Heart of the Mahua", "the last chapter")
	await press(&"ui_accept")
	await opened(90)
	check(current_scene.name == "Chapter6", "begins with a key: " + current_scene.name)
	Journey_title()
	await opened(40)
	await choose("Chapters")
	await frames(20)
	await press(&"ui_cancel")
	await frames(20)
	check(words().begins_with("Continue") and current_scene._menu.position.x > 200.0, "Esc goes back, and the first page stands where it stood")


## Every page of every menu is made of the same things (menu.gd).
func _one_look() -> void:
	Journey_title()
	await opened(60)
	var m: Node = current_scene._menu
	var pages := {"Settings": m.settings, "Sound": m.sound, "Graphics": m.graphics, "Light and effects": m.effects, "Frames": m.frames, "Vibration": m.vibration, "Help": m.help, "How long it took": m.times, "Controls": m.controls, "Credits": m.credits, "Chapters": current_scene._chapters}
	for name_of: String in pages:
		m.open(pages[name_of])
		await frames(20)
		var head: Node = (m.own if m.own != null else m).get_child(0)
		var title := head.get_child(0) as Label
		var words_: Array = (m.own if m.own != null else m).get_children().filter(func(c: Node) -> bool: return c is Button)
		check(title != null and title.text == name_of and head.get_child(1) is TextureRect and title.get_theme_font_size(&"font_size") == m.HEAD, "%s: its name, and the ornament under it" % name_of)
		check(m.position == Vector2(m.COLUMN, m.TOP) and words_.back().text == "Back" and words_.back().get_theme_font_size(&"font_size") == m.SIZE and absf(words_.back().global_position.x - m.COLUMN) < 1.0, "%s: in the same column, in the same letters" % name_of)
		check(m._brush._there == 1.0 and m.global_position.y + m.size.y < 1060.0, "%s: the same stroke, and all of it in the picture (%d)" % [name_of, m.global_position.y + m.size.y])
		m.back()
	await frames(20)


func click(list: Control, what: String, on_hook := false) -> void:
	for it: Dictionary in list._all:
		if it.name != what: continue
		var b: Button = it.button
		var at: Vector2 = b.global_position + Vector2(list._chapters[it.of].hook if on_hook else 60.0, b.size.y * 0.5)
		var to_window := root.get_final_transform() if root.get_final_transform() != Transform2D() else Transform2D()
		for down: bool in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = down
			e.position = to_window * at
			e.global_position = e.position
			Input.parse_input_event(e)
			await frames(3)
		return


## The stroke of paint, and the two sounds.
func _brush() -> void:
	Journey_title()
	await opened(60)
	var m: Node = current_scene._menu
	var b: Node2D = m._brush
	var sound: Node = root.get_node(^"Sound")
	var heard: Array[String] = []
	var ear := func(what: StringName, _v: float, _p: float) -> void: heard.append(String(what).left(String(what).rfind("_")))
	sound.began.connect(ear)
	var under := func() -> float:
		var c := root.gui_get_focus_owner() as Button
		return absf(c.global_position.y - m.global_position.y + c.size.y * 0.5 - b._y)
	check(b._there == 1.0 and under.call() < 1.0 and b._laid == 1.0, "the paint lies under \"%s\"" % chosen())
	check(not m.get_children().has(b), "and is no word itself")
	var was: float = b._y
	await press(&"ui_down")
	check(chosen() == "New Journey", "the choice is made at once")
	check(b._y > was + 1.0 and under.call() > 0.5, "and the paint is on its way (%.0f px to go)" % under.call())
	check(heard == ["menu_move"], "one fingertip on wood %s" % [heard])
	for i in 40: await process_frame
	check(under.call() < 0.6, "it arrives")
	var dark := m.get_children().filter(func(c: Node) -> bool: return c is Button and c.get_theme_color(&"font_color").get_luminance() < 0.2)
	check(dark.size() == 1 and dark[0].text == chosen(), "only the chosen word is dark")
	# quickly over everything, and round the end
	for i in 9:
		await press(&"ui_down")
	check(under.call() < 400.0, "nine quick presses: it keeps up")
	await frames(40)
	check(under.call() < 0.6, "and rests under \"%s\"" % chosen())
	# the mouse: hovering chooses
	for c: Node in m.get_children(): if c is Button and c.text == "Chapters": c.mouse_entered.emit()
	await frames(40)
	check(chosen() == "Chapters" and under.call() < 0.6, "the mouse, too")
	await press(&"ui_down")
	heard.clear()
	await press(&"ui_accept")
	check(heard == ["menu_choose"], "taken: one touch of a drum, nothing else %s" % [heard])
	await frames(40)
	check(under.call() < 0.6 and b._there == 1.0, "on the next page it is there: \"%s\"" % chosen())
	await press(&"ui_cancel")
	await choose("Settings")
	await frames(30)
	await choose("Vibration")
	await frames(30)
	was = b._y
	await press(&"ui_right")
	await frames(3)
	check(absf(b._y - was) < 1.0 and b._there == 1.0, "a new value: the paint stays where it is")
	await press(&"ui_left")
	root.gui_release_focus()
	await frames(40)
	check(b._there == 0.0, "nothing is chosen: no paint")
	sound.began.disconnect(ear)
	await press(&"ui_down")


func _go() -> void:
	if FileAccess.file_exists(SAVE): _kept = FileAccess.get_file_as_bytes(SAVE); DirAccess.remove_absolute(SAVE)
	change_scene_to_file("res://scenes/title.tscn")
	await frames(20)
	check(words() == "New Journey | Chapters | Settings | Leave", "a new player sees: " + words())
	await choose("Settings")
	await choose("Help")
	var easy: bool = root.get_node(^"Journey").easy
	await choose("Gentle journey")
	check(root.get_node(^"Journey").easy != easy, "Gentle journey can be chosen")
	await choose("Gentle journey")
	await choose("How long it took")
	check(words().contains("Start counting again"), "the times page opens: " + words())
	await press(&"pause")
	await press(&"pause")
	await choose("Controls")
	await press(&"pause")
	await press(&"pause")
	check(words().begins_with("New Journey"), "Esc steps back to the first page")
	await choose("New Journey")
	await opened(90)
	check(current_scene.name == "Chapter1" and current_scene.director != null, "New Journey plays the opening")
	var she: Node2D = current_scene.get_node(^"Traveller")
	var from := she.position.x
	await headphones()
	await frames(60 * 116)
	check(current_scene.director == null and not current_scene.busy, "the opening ends by itself and hands over")
	await frames(40)
	check(current_scene.page._skip.modulate.a < 0.01, "and the words about skipping are gone")
	Input.action_press(&"move_right")
	await frames(60)
	Input.action_release(&"move_right")
	check(she.position.x > from + 150.0, "she can walk")
	await press(&"pause")
	check(paused and words().begins_with("Continue | Return to the last checkpoint | What the forest taught | Restart chapter | Settings | Main menu"), "Esc pauses: " + words())
	from = she.position.x
	Input.action_press(&"move_right")
	await frames(30)
	Input.action_release(&"move_right")
	check(absf(she.position.x - from) < 1.0, "nothing moves while paused")
	await press(&"pause")
	check(not paused, "Esc continues")
	current_scene.light_index = 2
	current_scene._save()
	await press(&"pause")
	await choose("Restart chapter")
	await choose("No, go back")
	check(paused and words().begins_with("Continue"), "changing her mind keeps the journey")
	await choose("Restart chapter")
	await choose("Yes, start over")
	await opened(30)
	check(not paused and current_scene.light_index == -1 and current_scene.director == null, "Restart chapter starts it over, without the opening")
	await press(&"pause")
	await choose("Main menu")
	await opened(30)
	check(current_scene.name == "Title" and words().begins_with("Continue"), "Main menu offers Continue")
	await choose("Chapters")
	await choose("The River's Memory")
	await opened(90)
	check(current_scene.name == "Chapter2", "Chapters opens the second chapter")
	current_scene.light_index = 3
	current_scene._save()
	Journey_title()
	await opened(30)
	await choose("Continue")
	await opened(90)
	check(current_scene.name == "Chapter2" and current_scene.light_index == 3, "Continue returns to the same light")
	Journey_title()
	await opened(30)
	await choose("New Journey")
	await choose("Begin anew")
	await opened(90)
	await headphones()
	var space := InputEventKey.new()
	space.physical_keycode = KEY_SPACE
	space.keycode = KEY_SPACE
	await hold(space, 6)
	await frames(90)
	check(current_scene.director != null and not current_scene.director._over, "a short press of Space does not skip the opening")
	await hold(space, 80)
	await frames(60)
	check(current_scene.name == "Chapter1" and current_scene.director == null and not current_scene.busy, "Space held skips it")
	check(current_scene.page._skip.modulate.a < 0.01, "and nothing about skipping stays while she plays")
	await _gamepad()
	await _brush()
	await _chapters()
	await _one_look()
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(SAVE)
	if not _kept.is_empty(): FileAccess.open(SAVE, FileAccess.WRITE).store_buffer(_kept)
	print("menus ok" if _bad == 0 else "MENUS FAILED %d" % _bad)
	quit(_bad)


## The word about headphones comes first; the scene's own clock starts after it.
func headphones() -> void:
	for i in 900:
		if current_scene.director == null or not current_scene.director._waiting: break
		await process_frame
	await frames(50)


func Journey_title() -> void: root.get_node(^"Journey").title()

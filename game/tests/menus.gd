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
	check(words().contains("The Ridge of Winds"), "A opens the chapters")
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


## The stroke of paint, its flower and the two sounds.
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
		return absf(c.position.y + c.size.y * 0.5 + m.stroke_from.y - b._y)
	check(b._there == 1.0 and under.call() < 1.0 and b._laid == 1.0, "the paint lies under \"%s\"" % chosen())
	check(not m.get_children().has(b) and b._flower.texture != null, "with a flower on it, and is no word itself")
	var was: float = b._y
	await press(&"ui_down")
	check(chosen() == "New Journey", "the choice is made at once")
	check(b._y > was + 1.0 and under.call() > 0.5, "and the paint is on its way (%.0f px to go)" % under.call())
	check(heard == ["menu_move"], "one fingertip on wood %s" % [heard])
	var swung := 0.0
	for i in 40: await process_frame; swung = maxf(swung, absf(b._swing))
	check(under.call() < 0.6 and swung > 0.03 and swung < 0.5, "it arrives, and the flower has swung (%.2f)" % swung)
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
	check(paused and words().begins_with("Continue | Return to the last light | What the forest taught | Restart chapter | Settings | Main menu"), "Esc pauses: " + words())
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

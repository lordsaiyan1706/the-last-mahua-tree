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

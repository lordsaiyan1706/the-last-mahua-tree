extends SceneTree
## Every choice about the picture. godot --headless --fixed-fps 60 --path game --script res://tests/graphics.gd
## With a real window (xvfb-run, no --headless) it also checks pixels, window and mouse. -- --shots=folder for pictures of the pages

const SETTINGS := "user://settings.cfg"
var _bad := 0
var _kept := PackedByteArray()
var _had := false
var g: Node
var _shots := ""


func check(ok: bool, what: String) -> void: print(("ok    " if ok else "FAIL  ") + what); _bad += 0 if ok else 1
func frames(n: int) -> void: for i in n: await process_frame
func buttons() -> Array: return root.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.is_visible_in_tree())
func words() -> String: return " | ".join(buttons().map(func(b: Button) -> String: return b.text))
func find(word: String) -> Button:
	for b: Button in buttons(): if b.text.begins_with(word): return b
	return null


func choose(word: String) -> void:
	var b := find(word)
	if b == null: return check(false, "found \"%s\" in: %s" % [word, words()])
	b.pressed.emit()
	await frames(5)


func shot(name: String) -> void:
	if _shots == "": return
	await RenderingServer.frame_post_draw
	OS.execute("ffmpeg", ["-v", "error", "-y", "-f", "x11grab", "-video_size", "%dx%d" % [DisplayServer.screen_get_size().x, DisplayServer.screen_get_size().y], "-i", OS.get_environment("DISPLAY"), "-frames:v", "1", _shots + "/g_" + name + ".png"])


func _initialize() -> void: _go()


func _go() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--shots="): _shots = a.trim_prefix("--shots=")
	_had = FileAccess.file_exists(SETTINGS)
	if _had: _kept = FileAccess.get_file_as_bytes(SETTINGS)
	g = root.get_node(^"Graphics")
	var seen := DisplayServer.get_name() != "headless"
	change_scene_to_file("res://scenes/title.tscn")
	await frames(20)
	g.reset()
	check(g.quality() == "high", "a computer begins with high quality")
	await choose("Chapters")
	fits("Chapters")
	await shot("chapters")
	await choose("Back")
	await choose("Settings")
	await choose("Graphics")
	print("      ", words())
	await frames(20)
	await shot("page")
	fits("Graphics")
	for q: String in ["best", "low", "medium", "high"]:
		await choose("Quality")
		check(g.quality() == q and find("Quality").text.contains(g.NAMES[q]), "quality: " + find("Quality").text + ", " + find("Resolution").text)
	var first: int = g.now.lines
	var steps := {}
	for i in g.CHOICES.lines.size(): await choose("Resolution"); steps[find("Resolution").text] = true
	check(steps.size() == g.CHOICES.lines.size() and g.now.lines == first, "every resolution can be reached: " + ", ".join(steps.keys()))
	await choose("Resolution")
	check(g.quality() == "own", "a changed resolution makes the quality my own")
	var left := InputEventAction.new()
	left.action = &"ui_left"
	left.pressed = true
	find("Resolution").grab_focus()
	Input.parse_input_event(left)
	await frames(6)
	check(g.now.lines == first, "left goes back to the one before")
	await choose("Brightness")
	check(is_equal_approx(g.now.bright, 1.1), "brightness: " + find("Brightness").text)
	await choose("Light and effects")
	print("      ", words())
	await shot("effects")
	fits("Light and effects")
	for e in [["Glow", "glow"], ["Mist", "air"], ["Leaves", "specks"], ["Shaking", "shake"]]:
		var was: Variant = g.now[e[1]]
		await choose(e[0])
		check(g.now[e[1]] != was, find(e[0]).text)
	await choose("Back")
	await choose("Frames")
	print("      ", words())
	await shot("frames")
	fits("Frames")
	for e in [["In step", "vsync"], ["At most", "limit"], ["Show how", "counter"]]:
		var was: Variant = g.now[e[1]]
		await choose(e[0])
		check(g.now[e[1]] != was, find(e[0]).text)
	check(Engine.max_fps == g.now.limit, "the limit is in force: %d" % Engine.max_fps)
	await choose("Back")
	# kept, and read again
	var f := ConfigFile.new()
	f.load(SETTINGS)
	check(g.now.keys().all(func(k: String) -> bool: return f.get_value("graphics", k) == g.now[k]), "everything is kept")
	# settings of an older version
	f = ConfigFile.new()
	f.set_value("picture", "light", true)
	f.set_value("picture", "soft_light", true)
	f.save(SETTINGS)
	var again: Node = (load("res://src/graphics.gd") as GDScript).new()
	root.add_child(again)
	check(again.quality() == "medium", "\"light, for phones\" of older versions becomes medium")
	again.queue_free()
	await frames(2)
	g._glass.apply(g.now.lines, g.now.bright)
	await choose("As it suits")
	check(g.quality() == "high" and is_equal_approx(g.now.bright, 1.0) and not g.now.counter, "back to what suits the device")
	if seen: await _with_a_window()
	# a place dressed for each quality
	change_scene_to_file("res://scenes/chapter1.tscn")
	await frames(20)
	var counts := []
	for a in 3: g.now.air = a; g.dress(current_scene); counts.append(_veils())
	check(counts[0] < counts[1] and counts[1] < counts[2], "veils of mist and light: %s" % [counts])
	var pollen: CPUParticles2D = current_scene.get_node(^"Pollen")
	var all: int = pollen.amount
	g.now.specks = 1; g.dress(current_scene)
	var some: int = pollen.amount
	g.now.specks = 0; g.dress(current_scene)
	var none := not pollen.visible
	g.now.specks = 2; g.dress(current_scene)
	check(some < all and none and pollen.visible and pollen.amount == all, "dust: all %d, some %d, none, all again %d" % [all, some, pollen.amount])
	g.now.shake = 0.0
	current_scene.shake(20.0, 0.5)
	check(is_zero_approx(current_scene._shake), "no shaking when it is off")
	if _had: FileAccess.open(SETTINGS, FileAccess.WRITE).store_buffer(_kept)
	else: DirAccess.remove_absolute(SETTINGS)
	print("graphics: ", "all well" if _bad == 0 else "%d FAILED" % _bad)
	quit(_bad)


func click(at: Vector2) -> void:
	at = root.get_final_transform() * at                  # where a finger or the mouse would be
	for down: bool in [true, false]:
		var m := InputEventMouseMotion.new()
		m.position = at
		m.global_position = at
		Input.parse_input_event(m)
		await frames(2)
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		Input.parse_input_event(e)
		await frames(3)


## Is any page longer than the screen?
func fits(what: String) -> void:
	var low := 0.0
	for b: Button in buttons(): low = maxf(low, b.get_global_rect().end.y)
	check(low < root.get_visible_rect().size.y - 20.0, "%s: the last word ends at %d of %d" % [what, low, root.get_visible_rect().size.y])


func _with_a_window() -> void:
	for lines: int in [540, 1440, 0]:
		g.now.lines = lines
		g._do("lines")
		await frames(4)
		var b := find("Quality")
		var was: String = g.quality()
		await click(b.get_global_rect().get_center())
		check(g.quality() != was, "the mouse meets the words with %d lines (%s to %s), drawn %s" % [lines, was, g.quality(), g._glass.picture()])
	g.now.lines = 540; g._do("lines"); await frames(4)
	await shot("low")
	g.now.bright = 1.0
	await choose("Brightness")
	var r := find("Brightness")
	var before: float = root.get_node(^"Graphics").now.bright
	await click(r.global_position + Vector2(load("res://assets/fonts/Alegreya.ttf").get_string_size("Brightness:  ", HORIZONTAL_ALIGNMENT_LEFT, -1, r.get_theme_font_size(&"font_size")).x + 8.0, r.size.y * 0.5))
	check(g.now.bright < before, "the left arrow goes back: %.1f to %.1f" % [before, g.now.bright])
	for mode: String in ["borderless", "full", "window"]:
		while g.now.window != mode: g.turn("window")
		await frames(12)
		check(g.fullscreen() == (mode != "window"), "%s: window is %s of a screen %s" % [mode, root.size, DisplayServer.screen_get_size()])
	var had := {}
	for i in g.sizes().size(): g.turn("size"); await frames(5); had[root.size] = true
	check(had.size() == g.sizes().size(), "window sizes on this screen: %s" % [had.keys()])
	g.reset()
	await frames(5)


func _veils() -> int:
	var n := 0
	for l in ["Distance", "Far", "Near"]: for c in current_scene.get_node(l).get_children(): n += 1 if c is ColorRect and c.visible else 0
	return n

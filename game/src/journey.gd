extends Node
## Where the player is in the whole story: which chapter comes next, saves, settings, and moving between scenes.

const SETTINGS := "user://settings.cfg"
const CHAPTERS := [["chapter1", "The Fading Bloom"], ["chapter2", "The River's Memory"], ["stairs", "The Water Stairs"], ["chapter3", "The Bamboo Realm"], ["chapter4", "The Spirit Woods"], ["garden", "The Night Garden"], ["chapter5", "The Lost Patterns"], ["well", "The Stepped Well"], ["chapter6", "The Heart of the Mahua"]]
var play_opening := false
var demo := OS.has_feature("demo") or OS.get_environment("MAHUA_DEMO") == "1"      ## the public demo: the opening and Chapter 1, nothing else
var SAVE := "user://demo.cfg" if demo else "user://journey.cfg"                   # the demo never touches a real journey
var thanks := {}                         # what she found, when the demo has just ended: the title screen says goodbye
var light_picture := false               # settings: fewer pixels and less light, for phones and old computers
var early_help := false                  # settings: words of help come soon instead of late
var easy := false                        # settings: the grey is slower, memories and breath are longer
var soft_light := false                  # settings: no lightning flashes


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var f := ConfigFile.new()
	if f.load(SETTINGS) == OK: soft_light = f.get_value("picture", "soft_light", false); easy = f.get_value("help", "easy", false); early_help = f.get_value("help", "early", false)
	light_picture = f.get_value("picture", "light", Controls.touch) if f.has_section("picture") else Controls.touch
	_picture()
	if f.get_value("picture", "fullscreen", OS.has_feature("windows")) and OS.get_cmdline_user_args().is_empty(): _screen(true)
	elif OS.get_cmdline_user_args().is_empty(): _fit_window.call_deferred()


	# run from Godot after an update: new or changed pictures and sounds are prepared before anything else
	if OS.has_feature("editor") and DisplayServer.get_name() != "headless" and _out_of_date("res://assets"):
		_loading = "res://scenes/title.tscn"
		_curtain()
		_prepare()


## Is there anything in this folder that Godot has not copied yet, or whose copy is of an older version?
func _out_of_date(folder: String) -> bool:
	for sub in DirAccess.get_directories_at(folder): if _out_of_date(folder + "/" + sub): return true
	for file in DirAccess.get_files_at(folder):
		if not file.ends_with(".import"): continue
		var f := ConfigFile.new()
		if f.load(folder + "/" + file) != OK or not f.has_section_key("remap", "path"): continue
		var copy: String = f.get_value("remap", "path")
		if not FileAccess.file_exists(copy): return true
		var kept := FileAccess.get_file_as_string(copy.get_basename() + ".md5")
		if kept != "" and not kept.contains(FileAccess.get_md5(folder + "/" + file.trim_suffix(".import"))): return true
	return false


func read(section: String) -> Dictionary:
	var f := ConfigFile.new()
	var out := {}
	if f.load(SAVE) == OK and f.has_section(section):
		for k in f.get_section_keys(section): out[k] = f.get_value(section, k)
	return out


func write(section: String, values: Dictionary) -> void:
	var f := ConfigFile.new()
	f.load(SAVE)
	if f.has_section(section): f.erase_section(section)
	for k: String in values: f.set_value(section, k, values[k])
	f.save(SAVE)


func started() -> bool: return FileAccess.file_exists(SAVE)
func current() -> String: return read("journey").get("chapter", "chapter1")


func new_journey() -> void:
	if started(): DirAccess.remove_absolute(SAVE)
	go("chapter1")


## Opens a chapter where it was left. fresh: from its beginning.
func go(chapter: String, fresh := false) -> void:
	if demo and chapter != "chapter1": return title()
	if fresh: write(chapter, {})
	if fresh and chapter == "chapter2": write("stairs", {})
	if fresh and chapter == "chapter4": write("garden", {})          # it lies in the middle of that chapter
	play_opening = read(chapter).is_empty()                # a chapter that has not been begun opens with its cinematic
	write("journey", {chapter = chapter})
	_change("res://scenes/%s.tscn" % chapter)


func title() -> void: _change("res://scenes/title.tscn")


var _loading := ""
var _cover: CanvasLayer
var _dots: Label
var _bud: Sprite2D
var _full: Array = [0.0]


## Loads while a flower opens on the screen. If a chapter cannot be opened, it says so and says what to do.
func _change(scene: String) -> void:
	get_tree().paused = false
	Sound.silence()
	if _loading != "": return
	_loading = scene
	_curtain()
	var needs: Array = Array(ResourceLoader.get_dependencies(scene)).map(func(d: String) -> String: return d.get_slice("::", 2) if d.contains("::") else d)
	needs.append_array(["res://assets/environment/bloom/sprouts.webp", TravellerPuppet.PICTURE])
	for d: String in needs:
		if _prepared(d): continue
		if _tried and _there(d): continue                  # an older copy, but it opens: better than a closed door
		if _tried or not OS.has_feature("editor"): return _sorry(d)
		return _prepare()
	if ResourceLoader.load_threaded_request(scene, "PackedScene", false, ResourceLoader.CACHE_MODE_REPLACE_DEEP if _fresh else ResourceLoader.CACHE_MODE_REUSE) != OK: _sorry("could not start")


func _process(delta: float) -> void:
	if _loading == "": return
	if _worker >= 0:
		_since += delta
		if _bud != null: _bud.scale = Vector2.ONE * (0.5 + 0.06 * sin(_since * 2.0)); _bud.rotation = 0.06 * sin(_since * 1.3)
		if OS.is_process_running(_worker) and _since < 240.0: return
		_worker = -1
		_fresh = true
		Sound.reload()
		var scene_again := _loading
		_loading = ""
		_change(scene_again)
		return
	var how := ResourceLoader.load_threaded_get_status(_loading, _full)
	if _bud != null: _bud.scale = Vector2.ONE * (0.35 + 0.65 * float(_full[0])); _bud.rotation = 0.06 * sin(Time.get_ticks_msec() * 0.002)
	if how == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
	var scene := _loading
	_loading = ""
	var ready := ResourceLoader.load_threaded_get(scene) as PackedScene if how == ResourceLoader.THREAD_LOAD_LOADED else null
	if ready == null or not ready.can_instantiate(): return _sorry(scene.get_file())
	var place := ready.instantiate()
	var mind := place.get_script() as Script
	if mind == null or not mind.can_instantiate(): place.free(); return _sorry(scene.get_file())      # its script is broken: a black screen, otherwise
	place.free()
	_tried = false
	get_tree().change_scene_to_packed(ready)
	var old := _cover
	_cover = null
	await get_tree().process_frame
	await get_tree().process_frame
	var t := create_tween()
	t.tween_property(old.get_child(0), ^"modulate:a", 0.0, 0.5)
	t.tween_callback(old.queue_free)


var _fresh := false                      # things were just prepared: read them anew, not from memory
var _tried := false                      # once is enough: if it did not help, say so
var _worker := -1                        # Godot, preparing pictures in the background
var _since := 0.0


## New pictures after an update: Godot has not made its copies yet. The game asks it to, waits, and goes on.
func _prepare() -> void:
	_tried = true
	_since = 0.0
	_worker = OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--import"])
	if _worker < 0: return _sorry("import")
	_note = Label.new()
	_note.text = "Preparing the forest. This happens once after an update."
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_note.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_note.offset_bottom = -150.0
	_note.add_theme_font_size_override(&"font_size", 32)
	_note.add_theme_color_override(&"font_color", Color(0.94, 0.86, 0.68))
	_cover.get_child(0).add_child(_note)


var _note: Label


## Has Godot made its own copy of this picture yet? It does that when the project is opened after an update.
## Is there any copy of it to show at all?
func _there(path: String) -> bool:
	var f := ConfigFile.new()
	return f.load(path + ".import") != OK or FileAccess.file_exists(f.get_value("remap", "path", path))


func _prepared(path: String) -> bool:
	if not ResourceLoader.exists(path): return false
	var f := ConfigFile.new()
	if f.load(path + ".import") != OK: return true
	var copy: String = f.get_value("remap", "path", "")
	if copy == "": return true
	if not FileAccess.file_exists(copy): return false
	if not OS.has_feature("editor"): return true
	# Godot notes which picture its copy was made from: an older one means the update has not reached the copy yet
	var note := ConfigFile.new()
	if note.load(copy.get_basename() + ".md5") != OK: return true
	return note.get_value("", "source_md5", "") == FileAccess.get_md5(path)


func _curtain() -> void:
	if _cover != null: _cover.queue_free()
	_cover = CanvasLayer.new()
	_cover.layer = 90
	add_child(_cover)
	var all := Control.new()
	all.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.add_child(all)
	var dark := ColorRect.new()
	dark.color = Color(0.012, 0.018, 0.016)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	all.add_child(dark)
	_bud = null
	var art := load("res://assets/environment/bloom/sprouts.webp") as Texture2D
	if art != null:
		_bud = Sprite2D.new()
		_bud.texture = art
		_bud.hframes = 8
		_bud.frame = 7
		_bud.centered = false
		_bud.offset = Vector2(-90, -234)
		_bud.scale = Vector2.ONE * 0.35
		_bud.position = get_viewport().get_visible_rect().size * Vector2(0.5, 0.62)
		all.add_child(_bud)


func _sorry(what: String) -> void:
	_loading = ""
	_tried = false
	push_error("Could not open %s" % what)
	if _bud != null: _bud.hide()
	var l := Label.new()
	l.text = "This chapter has new pictures that Godot has not prepared yet.\n\nClose the game and wait in Godot until the progress bar is done.\nThen choose  Project  >  Reload Current Project,  and play again.\n\nPress any key to go back"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.add_theme_font_size_override(&"font_size", 34)
	l.add_theme_color_override(&"font_color", Color(0.94, 0.86, 0.68))
	_cover.get_child(0).add_child(l)
	failed = true


var failed := false                      # a chapter could not be opened, and the player is being told


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo() and (event.physical_keycode == KEY_F11 or event.physical_keycode == KEY_ENTER and event.alt_pressed):
		get_viewport().set_input_as_handled()
		return toggle_fullscreen()
	if not failed: return
	if not (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton) or not event.is_pressed(): return
	failed = false
	get_viewport().set_input_as_handled()
	_cover.queue_free()
	_cover = null
	get_tree().change_scene_to_file("res://scenes/title.tscn")


## A phone's back button does what Esc does.
func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_GO_BACK_REQUEST: return
	for down: bool in [true, false]:
		var e := InputEventAction.new()
		e.action = &"pause"
		e.pressed = down
		Input.parse_input_event(e)


func fullscreen() -> bool: return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN


func toggle_easy() -> void: easy = not easy; _keep("help", "easy", easy)
func toggle_help() -> void: early_help = not early_help; _keep("help", "early", early_help)


func _keep(section: String, what: String, value: Variant) -> void:
	var f := ConfigFile.new()
	f.load(SETTINGS)
	f.set_value(section, what, value)
	f.save(SETTINGS)


# ------------------------------------------------------------------ how long it takes: for trying the game on people. Kept on this device only

const TIMES := "user://times.cfg"
var _times := {}


## Called every frame of play. what: seconds, falls or restarts.
func count(chapter: String, what: String, much := 1.0) -> void:
	if _times.is_empty(): _times = _read_times()
	var c: Dictionary = _times.get_or_add(chapter, {})
	c[what] = float(c.get(what, 0.0)) + much


func keep_times() -> void:
	var f := ConfigFile.new()
	for c: String in _times: for k: String in _times[c]: f.set_value(c, k, _times[c][k])
	f.save(TIMES)


func _read_times() -> Dictionary:
	var f := ConfigFile.new()
	var out := {"-": {}}
	if f.load(TIMES) == OK: for c in f.get_sections(): out[c] = {}; for k in f.get_section_keys(c): out[c][k] = f.get_value(c, k)
	return out


func times() -> Dictionary:
	if _times.is_empty(): _times = _read_times()
	return _times


func forget_times() -> void: _times = {"-": {}}; keep_times()


func toggle_flashes() -> void:
	soft_light = not soft_light
	var f := ConfigFile.new()
	f.load(SETTINGS)
	f.set_value("picture", "soft_light", soft_light)
	f.save(SETTINGS)


func toggle_picture() -> void:
	light_picture = not light_picture
	_picture()
	var f := ConfigFile.new()
	f.load(SETTINGS)
	f.set_value("picture", "light", light_picture)
	f.save(SETTINGS)


## Light: never more than 1080 lines, however fine the glass; and there are fewer veils of mist (chapter.gd).
func _picture() -> void:
	var w := get_tree().root
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT if light_picture else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	var place := get_tree().current_scene
	if place is Chapter: (place as Chapter).veils()


func toggle_fullscreen() -> void:
	_screen(not fullscreen())
	var f := ConfigFile.new()
	f.load(SETTINGS)
	f.set_value("picture", "fullscreen", fullscreen())
	f.save(SETTINGS)


func _screen(full: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
	if not full: _fit_window()


## A window larger than the screen has room for would hide its lower edge, and the words of help with it (a laptop, a dock, a title bar).
func _fit_window() -> void:
	if DisplayServer.get_name() == "headless" or OS.has_feature("mobile") or get_window().is_embedded() or fullscreen(): return
	var room := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var frame := DisplayServer.window_get_size_with_decorations() - DisplayServer.window_get_size()
	var fit := fitted(DisplayServer.window_get_size(), room.size - frame)
	if fit == DisplayServer.window_get_size(): return
	get_window().size = fit
	get_window().position = (room.position + (room.size - fit - frame) / 2 + Vector2i(frame.x / 2, frame.y))


static func fitted(size: Vector2i, room: Vector2i) -> Vector2i:
	var by := minf(1.0, minf(float(room.x) / size.x, float(room.y) / size.y))
	return Vector2i(Vector2(size) * by) if by < 1.0 and room.x > 200 and room.y > 200 else size

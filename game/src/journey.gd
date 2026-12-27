extends Node
## Where the player is in the whole story: which chapter comes next, saves, settings, and moving between scenes.

const SAVE := "user://journey.cfg"
const SETTINGS := "user://settings.cfg"
const CHAPTERS := [["chapter1", "The Fading Bloom"], ["chapter2", "The River's Memory"], ["chapter3", "The Bamboo Realm"]]
var play_opening := false
var soft_light := false                  # settings: no lightning flashes


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var f := ConfigFile.new()
	if f.load(SETTINGS) == OK: soft_light = f.get_value("picture", "soft_light", false)
	if f.has_section("picture") and f.get_value("picture", "fullscreen", false) and OS.get_cmdline_user_args().is_empty(): _screen(true)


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
	play_opening = true
	go("chapter1")


## Opens a chapter where it was left. fresh: from its beginning.
func go(chapter: String, fresh := false) -> void:
	if fresh: write(chapter, {})
	write("journey", {chapter = chapter})
	_change("res://scenes/%s.tscn" % chapter)


func title() -> void: _change("res://scenes/title.tscn")


func _change(scene: String) -> void:
	get_tree().paused = false
	Sound.silence()
	get_tree().change_scene_to_file.call_deferred(scene)


func fullscreen() -> bool: return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN


func toggle_flashes() -> void:
	soft_light = not soft_light
	var f := ConfigFile.new()
	f.load(SETTINGS)
	f.set_value("picture", "soft_light", soft_light)
	f.save(SETTINGS)


func toggle_fullscreen() -> void:
	_screen(not fullscreen())
	var f := ConfigFile.new()
	f.load(SETTINGS)
	f.set_value("picture", "fullscreen", fullscreen())
	f.save(SETTINGS)


func _screen(full: bool) -> void: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)

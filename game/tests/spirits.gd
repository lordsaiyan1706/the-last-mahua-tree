extends SceneTree
## The only music in play comes with a being of light, and goes; X is heard. Real saves are put back.
##   godot --headless --fixed-fps 60 --path game -s res://tests/spirits.gd

const SAVE := "user://journey.cfg"
var _kept := PackedByteArray()
var _bad := 0


func _init() -> void: _go.call_deferred()


func _say(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok: _bad += 1


func _go() -> void:
	if FileAccess.file_exists(SAVE): _kept = FileAccess.get_file_as_bytes(SAVE); DirAccess.remove_absolute(SAVE)
	var sound := root.get_node(^"Sound")
	var a: Node = await _open("chapter1")
	await _frames(300)
	_say(_music(sound) < 0.01, "no music while nothing of light is near")
	var before: int = sound._next
	a.traveller.reach()
	await _frames(2)
	_say(sound._next > before and String(sound._voices[before].stream.resource_path).contains("reach_"), "X is heard at once")
	await _frames(60)
	var heard: Array = sound._voices.filter(func(v: AudioStreamPlayer) -> bool: return v.stream != null and v.stream.resource_path.ends_with("pat.ogg"))
	_say(heard.size() == 1, "her hand on nothing: moss")
	a._creature("bird")
	await _frames(330)
	_say(_music(sound) > 0.4, "a being of light brings the music (%.2f)" % _music(sound))
	await _frames(400)
	_say(_music(sound) > 0.4, "it stays for a phrase after")
	await _frames(1500)
	_say(_music(sound) < 0.01, "then the forest is alone again")
	sound.company = 1.0
	sound._want[&"battle"] = 0.9
	sound._company(0.016)
	_say(sound._with == 0.0, "never in a fight")
	sound._want[&"battle"] = 0.0
	var c: Node = await _open("chapter3")
	c.traveller.place(Vector2(9700.0, c.on_land(9700.0)))
	await _frames(400)
	_say(_music(sound) > 0.4, "Chapter 3, the deer that waits (%.2f)" % _music(sound))
	var d: Node = await _open("chapter4")
	d._creature("bird")
	await _frames(240)
	_say(_music(sound) > 0.3, "Chapter 4 can have it (%.2f)" % _music(sound))
	d.silent = true
	await _frames(2)
	_say(sound._with == 0.0, "near Baghdev it is sent away at once")
	before = sound._next
	d.traveller.peaceful = true
	d.traveller.reach()
	_say(sound._next == before, "and X is silent there")
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(SAVE)
	if not _kept.is_empty(): FileAccess.open(SAVE, FileAccess.WRITE).store_buffer(_kept)
	print("spirits ok" if _bad == 0 else "SPIRITS FAILED %d" % _bad)
	quit(_bad)


func _music(sound: Node) -> float:
	var p: AudioStreamPlayer = sound._beds[&"spirit"]
	return db_to_linear(p.volume_db) if p.playing else 0.0


func _frames(n: int) -> void: for i in n: await process_frame


func _open(which: String) -> Node:
	change_scene_to_file("res://scenes/%s.tscn" % which)
	await _frames(40)
	return current_scene

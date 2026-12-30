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
	var before: int = _heard(sound)
	a.traveller.reach()
	await _frames(2)
	_say(_heard(sound) > before and sound._voices.any(func(v: AudioStreamPlayer) -> bool: return v.playing and v.stream.resource_path.contains("sleeve_")), "X is heard at once: her sleeve")
	await _frames(60)
	var heard: Array = sound._voices.filter(func(v: AudioStreamPlayer) -> bool: return v.stream != null and v.stream.resource_path.contains("hand_"))
	_say(heard.size() == 1 and heard[0].stream.resource_path.contains("hand_moss_") and not _said(sound, "answers_"), "her hand on nothing: moss, and nobody answers")
	a._hand_on(&"mahua")
	await _frames(30)
	_say(_said(sound, "hand_bark_") and _said(sound, "answers_"), "on the Mahua: bark, and one note of wood")
	_say(a._palm(&"pool3") == &"water" and a._palm(&"bed_west") == &"leaf" and a._palm(&"memory") == &"stone", "water, leaves and stone each have their own")
	_say(["reach_0", "touched", "pat", "pick"].all(func(n: String) -> bool: return not ResourceLoader.exists("res://assets/sound/%s.ogg" % n)), "the bells are gone")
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
	before = _heard(sound)
	d.traveller.peaceful = true
	d.traveller.reach()
	_say(_heard(sound) == before, "and X is silent there")
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(SAVE)
	if not _kept.is_empty(): FileAccess.open(SAVE, FileAccess.WRITE).store_buffer(_kept)
	print("spirits ok" if _bad == 0 else "SPIRITS FAILED %d" % _bad)
	quit(_bad)


func _said(sound: Node, what: String) -> bool: return sound._voices.any(func(v: AudioStreamPlayer) -> bool: return v.stream != null and v.stream.resource_path.contains(what))


## How many voices have been given something to say.
func _heard(sound: Node) -> int: return sound._begun


func _music(sound: Node) -> float:
	var p: AudioStreamPlayer = sound._beds[&"spirit"]
	return sound._loud[&"spirit"] if p.playing else 0.0


func _frames(n: int) -> void: for i in n: await process_frame


func _open(which: String) -> Node:
	change_scene_to_file("res://scenes/%s.tscn" % which)
	await _frames(40)
	return current_scene

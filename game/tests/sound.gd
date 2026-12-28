extends SceneTree
## The mixer: what is loud, what fades, and that no playing sound is ever turned up or down itself. godot --headless --fixed-fps 60 --path game --script res://tests/sound.gd

var _bad := 0
func check(ok: bool, what: String) -> void: print(("ok    " if ok else "FAIL  ") + what); _bad += 0 if ok else 1
func wait(s: float) -> void: for i in int(s * 60.0): await process_frame
func _initialize() -> void: _go()


func _go() -> void:
	await process_frame
	var s := root.get_node(^"Sound")
	s.silence()
	await wait(6)
	s.bed(&"deep", 0.6)
	await wait(8)
	check(s._beds[&"deep"].playing and absf(s._loud[&"deep"] - 0.6) < 0.01 and absf(s._tap[&"deep"].volume_db - linear_to_db(0.6)) < 0.2, "a bed rises to what is asked: %.2f" % s._loud[&"deep"])
	s.bed(&"deep", 0.2)
	await wait(6)
	check(absf(s._loud[&"deep"] - 0.2) < 0.01, "and falls: %.2f" % s._loud[&"deep"])
	s.silence()
	await wait(8)
	check(not s._beds[&"deep"].playing, "silence ends it")
	s.play(&"story_2", 0.5)
	await wait(0.5)
	check(s._music == s._song and s._song.playing and s._tap[&"Song"].volume_db == 0.0, "the music of a scene plays in its own channel")
	s.music_away(1.0)
	await wait(0.5)
	check(s._song.playing and s._tap[&"Song"].volume_db < -5.0 and s._music == null, "it goes away slowly: %.0f dB" % s._tap[&"Song"].volume_db)
	s.play(&"story_3", 0.5)
	await wait(1.5)
	check(s._song.playing and s._tap[&"Song"].volume_db == 0.0, "the next music is not faded by the last one's leaving")
	s._song.stop()
	await wait(0.2)
	check(s._music == null, "music that has ended no longer keeps the forest quiet")
	var still := true
	for b: StringName in s._beds: still = still and s._beds[b].volume_db == 0.0
	check(still, "no player of a bed is ever turned itself (that can bring Godot down)")
	var code := FileAccess.get_file_as_string("res://src/sound.gd")
	check(code.count(".volume_db = linear_to_db(volume)") == 1 and not code.contains("p.volume_db") and not code.contains("_teller.volume_db"), "nor in the code")
	print("sound: ", "all well" if _bad == 0 else "%d FAILED" % _bad)
	quit(_bad)

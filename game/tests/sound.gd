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
	# a fast screen: the steps are small, and a soft bed must still begin
	Engine.time_scale = 0.4
	await wait(0.2)                                              # the first step after the change is still a long one
	s.bed(&"air_dawn", 0.3)
	await wait(14)
	check(s._beds[&"air_dawn"].playing and s._loud[&"air_dawn"] > 0.2, "a soft bed begins on a fast screen too: %.2f" % s._loud[&"air_dawn"])
	Engine.time_scale = 1.0
	s.silence()
	await wait(8)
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
	var turned := RegEx.create_from_string("\\b(p|v|player|_teller|_song)\\.volume_db")
	check(turned.search_all(code).size() == 2 and code.contains("_teller.stream = _stream(line)\n\t_teller.volume_db") and code.contains("v.volume_db = linear_to_db(volume)\n\tv.pitch_scale"), "nor in the code, but for the two places where the player has just been stopped")
	# the four that the player can turn
	var before: float = AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Music"))
	s.turn(&"Music", -5)
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Music")) < before - 6.0 and AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Voice")) == 0.0, "music can be turned down alone")
	s.turn(&"Music", 5)
	# he speaks and nothing stops for him (0.74)
	var bus := func(b: StringName) -> float: return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(b))
	s.play(&"story_3", 0.62)
	for k in 10: await process_frame
	var was := {}
	for b: StringName in s.ASIDE: was[b] = bus.call(b)
	s.make_way(2.0)
	for k in 110: await process_frame
	check(absf(bus.call(&"Music") - was[&"Music"]) < 0.1 and absf(bus.call(&"World")) < 0.1 and s._even.mix > 0.98, "while he speaks the music of a scene goes on, held even")
	check(bus.call(&"Forest") < was[&"Forest"] - 6.0 and bus.call(&"Effects") < was[&"Effects"] - 6.0, "the forest and what happens step back a little")
	s.make_way(0.0)
	for k in 30: await process_frame
	check(s._even.mix > 0.98, "half a second between two lines: nothing jumps up")
	for k in 220: await process_frame
	var back := true
	for b: StringName in s.ASIDE: back = back and absf(bus.call(b) - was[b]) < 0.05
	check(back and s._even.mix < 0.01, "after his last word all of it is as it was")
	s.hush()
	check(AudioServer.get_bus_send(AudioServer.get_bus_index(&"Voice")) == &"Master" and AudioServer.get_bus_send(AudioServer.get_bus_index(&"Music")) == &"World", "the storyteller stands apart from the world")
	# sounds with a place
	s.ear = Vector2(1000, 500)
	s.ear_wide = 900.0
	var it: Dictionary = s.thing(&"river", Vector2(2000, 500), 1.0, 1200.0)
	await wait(2)
	var p: Dictionary = s._places.filter(func(q: Dictionary) -> bool: return is_same(q.thing, it))[0]
	check(p.player.playing and p.pan.pan > 0.4 and p.loud > 0.12, "a fall on the right is heard on the right (%.2f), %.2f loud" % [p.pan.pan, p.loud])
	s.ear.x = 2900.0
	await wait(1)
	check(p.pan.pan < -0.4, "when she has passed it, on the left (%.2f)" % p.pan.pan)
	s.ear.x = 9000.0
	await wait(3)
	check(not p.player.playing and p.thing.is_empty(), "and far away it is gone, and its channel is free")
	for i in 12: s.thing(&"river", Vector2(8000 + 200 * i, 500), 1.0)
	await wait(2)
	check(s._places.all(func(q: Dictionary) -> bool: return q.player.playing), "twelve at once: the eight nearest are heard")
	s.silence()
	await wait(3)
	check(s._places.all(func(q: Dictionary) -> bool: return not q.player.playing), "silence ends them all")
	for i in 40: s.play(&"step", 0.2, 1.0, 5)
	check(s._voices.filter(func(v: AudioStreamPlayer) -> bool: return v.playing).size() <= 3, "never more than three steps at once")
	var seen: Array = []
	for i in 30: seen.append(s._take(&"step", 5))
	var twice := false
	for i in 29: twice = twice or seen[i] == seen[i + 1]
	check(not twice, "never the same take twice running")
	s.room(0.4, 0.8)
	await wait(3)
	check(absf(s._room.wet - 0.4) < 0.01, "walls can be heard")
	s.room(0.0)
	print("sound: ", "all well" if _bad == 0 else "%d FAILED" % _bad)
	quit(_bad)

extends SceneTree
## What comes before the first picture: the word about headphones, in black and in silence; and the player who wants no music.
##   godot --headless --fixed-fps 60 --path game --script res://tests/opening.gd

var bad := 0
func _initialize() -> void: _go()


func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: bad += 1


func _open() -> Node:
	root.get_node(^"Journey").play_opening = true
	change_scene_to_file("res://scenes/chapter1.tscn")
	for i in 6: await process_frame
	return current_scene


func _word(d: Node) -> Node:
	for c in d.get_children(): if c is CanvasLayer and c.has_method(&"show_it"): return c
	return null


func _go() -> void:
	await process_frame
	var s := root.get_node(^"Sound")
	var kept: bool = s.music_on
	s.music_on = true
	var g: Node = await _open()
	var d: Node = g.director
	var word := _word(d)
	check(word != null and word._sheet.modulate.a == 0.0, "it begins in black")
	var held := 0
	var sounded := false
	var all := 0
	while is_instance_valid(word) and all < 1200:
		if word._sheet.modulate.a > 0.999: held += 1
		sounded = sounded or s._song.playing or s._voices.any(func(v: AudioStreamPlayer) -> bool: return v.playing) or s._loud.values().any(func(v: float) -> bool: return v > 0.0)
		all += 1
		await process_frame
	check(absf(held / 60.0 - 3.0) < 0.15, "it stands for three seconds (%.2f)" % (held / 60.0))
	check(not sounded, "nothing sounds under it")
	check(d._time < 0.1, "the scene waited (%.2f)" % d._time)
	for i in 30: await process_frame
	check(d._time > 0.3 and s._song.playing and g.page.dark.color.a > 0.3, "then the scene opens out of the same black, with its music")
	# early
	g = await _open()
	word = _word(g.director)
	for i in 160: await process_frame
	var e := InputEventKey.new()
	e.keycode = KEY_SPACE
	e.physical_keycode = KEY_SPACE
	e.pressed = true
	Input.parse_input_event(e)
	await process_frame
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	all = 0
	while is_instance_valid(word) and all < 600: all += 1; await process_frame
	check(all < 140, "a press ends it early (%.1f s more)" % (all / 60.0))
	check(not g.director._over, "and does not skip the scene")
	# no music at all
	s.turn_music()
	check(not s.music_on and not s._song.playing, "without music, what plays stops")
	g = await _open()
	word = _word(g.director)
	while is_instance_valid(word): await process_frame
	for i in 240: await process_frame
	check(not s._song.playing and s._loud[&"air_dawn"] > 0.2, "the scene plays with the forest alone (%.2f)" % s._loud[&"air_dawn"])
	s.bed(&"theme", 1.0)
	for i in 120: await process_frame
	check(s._loud[&"theme"] == 0.0 and not s._beds[&"theme"].playing, "no song anywhere")
	var f := ConfigFile.new()
	f.load("user://settings.cfg")
	check(f.get_value("sound", "music_on", true) == false, "and it is remembered")
	s.turn_music()
	for i in 120: await process_frame
	check(s._loud[&"theme"] > 0.1, "on again, it comes back")
	if s.music_on != kept: s.turn_music()
	print("opening: ", "all well" if bad == 0 else "%d FAILED" % bad)
	quit(bad)

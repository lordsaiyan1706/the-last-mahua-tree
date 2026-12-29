extends SceneTree
## Tries to bring the sound system down: everything begins, ends, fades and changes places at once, as fast as the machine can.
##   godot --headless --fixed-fps 60 --path game --script res://tests/sound_storm.gd -- --minutes=20 --luck=1        (minutes of the game, not of the clock)

func _initialize() -> void: _go()


func _go() -> void:
	await process_frame
	var s := root.get_node(^"Sound")
	var minutes := 20.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--minutes="): minutes = a.get_slice("=", 1).to_float()
		if a.begins_with("--luck="): seed(a.get_slice("=", 1).to_int())
	var short: Array[StringName] = [&"wake", &"grow", &"lamp", &"flower", &"feather", &"land", &"hop", &"openair", &"wings", &"hooves", &"creak", &"roar", &"splash", &"rustle_0", &"step_1", &"ting_3"]
	var many := 0
	for i in int(minutes * 3600.0):
		for b in randi() % 3: s.play(short.pick_random(), randf(), randf_range(0.6, 1.5), 0, randi() % 3); many += 1
		if randf() < 0.20: s.bed(s.BEDS.pick_random(), [0.0, 0.0, randf(), 1.0].pick_random())
		if randf() < 0.02: s.play(s.MUSIC.pick_random(), randf())
		if randf() < 0.02: s.music_away(randf_range(0.1, 2.0))
		if randf() < 0.01: s.speak(StringName("voice_%d" % (randi() % 10)))
		if randf() < 0.004: s.hush()
		if randf() < 0.002: s.silence()
		if s.has_method(&"play_at"):
			s.ear += Vector2(randf_range(-60, 60), 0)
			if randf() < 0.2: s.play_at(short.pick_random(), s.ear + Vector2(randf_range(-1500, 1500), 0), randf(), randf_range(0.7, 1.3))
			if randf() < 0.03: s.thing(&"river", s.ear + Vector2(randf_range(-1500, 1500), 0), randf())
			if s._things.size() > 14: s._things.pop_front()
			if randf() < 0.01: s.room(randf() * 0.6, randf())
			if randf() < 0.05: s.turn(s.GROUPS.pick_random(), [-1, 1].pick_random())
		await process_frame
	print("storm ok: %d short sounds, %d buses" % [many, AudioServer.bus_count])
	quit()

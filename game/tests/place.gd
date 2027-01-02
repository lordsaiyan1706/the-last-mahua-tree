extends SceneTree
## What a place does (place.gd), tried in Chapter 1: ground, wind, silence, framing, and the moments that must not take the controls.
##   godot --headless --fixed-fps 60 --path game --script res://tests/place.gd

var bad := 0


func _initialize() -> void: _go()


func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: bad += 1


func wait(n: int) -> void: for i in n: await process_frame


func _go() -> void:
	await process_frame
	change_scene_to_file("res://scenes/chapter1.tscn")
	await wait(20)
	var g: Node = current_scene
	var she: Node2D = g.traveller
	var sound := root.get_node(^"Sound")
	g._silenced = true                       # its turn comes later
	for want: Array in [[600.0, 0.0, &"moss"], [8000.0, 0.0, &"leaf"], [23668.0, 0.0, &"earth"], [28168.0, 0.0, &"leaf"], [5850.0, 556.0, &"wood"], [25468.0, 722.0, &"wood"]]:
		she.place(Vector2(want[0], (g.on_land(want[0]) if want[1] == 0.0 else want[1]) - 4.0))
		await wait(30)
		check(g.place.surface() == want[2], "at %d she walks on %s (%s)" % [want[0], want[2], g.place.surface()])
	# rooms and air
	she.place(Vector2(23668.0, g.on_land(23668.0) - 4.0))
	await wait(260)
	check(sound._room.wet > 0.25 and sound._loud[&"air_cave"] > 0.3, "under the old roots there are walls to hear (%.2f) and other air (%.2f)" % [sound._room.wet, sound._loud[&"air_cave"]])
	she.place(Vector2(1000.0, g.on_land(1000.0) - 4.0))
	await wait(400)
	check(sound._room.wet < 0.02 and sound._loud[&"air_cave"] < 0.05 and sound._loud[&"wood_air"] > 0.2, "in the golden wood there are none")
	g.place.gust(1.0)
	var most := 0.0
	for i in 200: await process_frame; most = maxf(most, g.place.breeze)
	check(most > 0.8, "a gust passes over her (%.2f)" % most)
	await wait(300)
	# few sounds, and rests
	var sounding: Array = sound.BEDS.filter(func(b: StringName) -> bool: return sound._loud[b] > 0.02)
	check(sounding.size() <= 2, "no more than two layers of air sound at once: %s" % [sounding])
	g.place._tide = 0.1
	await wait(420)
	check(g.place.rest > 0.95 and sound._loud[&"air_dawn"] < 0.3 and not g.place.may_speak(0.0), "the forest rests by itself (%.2f), and nothing speaks into it" % sound._loud[&"air_dawn"])
	g.place._tide = 40.0
	await wait(60 * 9)
	check(g.place.zoom < 0.96 and g.place.rest > 0.4, "she stands still: it grows quiet and the picture opens (%.2f)" % g.place.zoom)
	Input.action_press(&"move_right")
	await wait(200)
	Input.action_release(&"move_right")
	check(g.place.rest < 0.3 and g.place.zoom > 0.97, "she walks: it comes back (%.2f, %.2f)" % [g.place.rest, g.place.zoom])
	# the scarf over the gully
	g._restore_scarf()
	she.place(Vector2(3130.0, g.on_land(3130.0) - 4.0))
	await wait(60)
	Input.action_press(&"move_right"); Input.action_press(&"jump")
	await wait(70)
	check(g._flew and not she.held, "the scarf fills over the gully, and she stays free")
	check(g.place.zoom < 0.93, "the picture opens (%.2f)" % g.place.zoom)
	Input.action_release(&"jump"); Input.action_release(&"move_right")
	await wait(260)
	# the first silence
	g.light_index = 2
	g._silenced = false
	she.place(Vector2(7960.0, g.on_land(7960.0) - 4.0))
	await wait(480)
	check(g._silenced and g.place.life < 0.03 and not she.held, "the grove falls silent (%.2f), and she stays free" % g.place.life)
	check(sound._loud[&"mist"] < 0.01 and sound._loud[&"air_pale"] < 0.1, "nothing sounds: %.2f %.2f" % [sound._loud[&"mist"], sound._loud[&"air_pale"]])
	check(g.pall > 0.7 and g._pool(7560.0).power < 0.05, "and the light goes out of it")
	await wait(900)
	check(g.place.life > 0.9 and g.pall < 0.4, "then it breathes again")
	# the Fade
	g._restore_bridge()
	g.light_index = 3
	she.place(Vector2(9300.0, g.on_land(9300.0) - 4.0))
	Input.action_press(&"move_right")
	for i in 120:
		await process_frame
		if g.fade.running: break
	check(g._fled and g.fade.running and not she.held, "the birds go, then the Fade comes, and she can run")
	await wait(30)
	check(sound._places.any(func(p: Dictionary) -> bool: return is_same(p.thing, g._dread)) , "it is heard from where it is")
	Input.action_release(&"move_right")
	for i in 900:
		await process_frame
		if not is_instance_valid(g) and current_scene != null: g = current_scene; await wait(40)          # caught: the level has opened again as it was saved (0.92)
		if is_instance_valid(g) and not g.fade.running and not g.busy: break
	check(not g.fade.running and g.place.life_wish == 1.0, "caught, she stands at the light again, and the forest sounds")
	print("place: ", "all well" if bad == 0 else "%d FAILED" % bad)
	quit(bad)

extends SceneTree
## The two levels between the chapters: does each chapter lead to them, and they to the next? Can their scenes be skipped? Do they come back from a save?
##   godot --headless --fixed-fps 60 --path game --script res://tests/joined.gd        (puts any real save back afterwards)

const SAVE := "user://journey.cfg"
var _kept := PackedByteArray()
var _bad := 0
var j: Node


func check(ok: bool, what: String) -> void: print(("ok    " if ok else "FAIL  ") + what); _bad += 0 if ok else 1
func frames(n: int) -> void: for i in n: await process_frame
func _initialize() -> void: _go()


func arrive(at: String, seconds := 60.0) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end and (current_scene == null or current_scene.name != at or j._loading != ""): await process_frame
	await frames(60)
	return current_scene != null and current_scene.name == at


func skip() -> void:
	await frames(400)
	var e := InputEventAction.new()
	e.action = &"jump"
	e.pressed = true
	Input.parse_input_event(e)
	await frames(90)
	e = InputEventAction.new()
	e.action = &"jump"
	Input.parse_input_event(e)
	await frames(120)


func ghosts() -> int: return current_scene.get_children().filter(func(n: Node) -> bool: return n is Line2D and not n.is_queued_for_deletion()).size()


func _go() -> void:
	j = root.get_node(^"Journey")
	if FileAccess.file_exists(SAVE): _kept = FileAccess.get_file_as_bytes(SAVE); DirAccess.remove_absolute(SAVE)
	change_scene_to_file("res://scenes/title.tscn")
	await frames(20)
	j.write("chapter1", {version = 1, light = 5, scarf = true, bridge = true, first = true, second = true, wisdom = ["wind"]})
	j.go("chapter1")
	check(await arrive("Chapter1"), "Chapter 1")
	current_scene._the_mahua()
	check(await arrive("Lamps"), "its end leads to The Lamp Road")
	var a := current_scene
	check(a.director != null, "which begins with its scene")
	await frames(900)
	check(a.director._flames.size() == 6 and a.director._flames[0].on > 0.9, "the lamps of the painted road are lit")
	await skip()
	check(a.page._skip.modulate.a < 0.01, "no sign of skipping is left on the page")
	check(a.director == null and not a.busy and ghosts() == 0, "skipped: nothing of it is left")
	check(a._road.all(func(p: Dictionary) -> bool: return not p.get("on", false)), "and every lamp is out again")
	a.light_index = 3
	a.taught = true
	a.lamp.open = true
	for i in 3: a.burning[i] = true
	a.lamp.put(Vector2(5500, a.on_land(5500.0)))
	a._home = a.lamp.position
	a._save()
	change_scene_to_file("res://scenes/lamps.tscn")
	await frames(50)
	a = current_scene
	check(a.lamp.open and absf(a.lamp.position.x - 5500.0) < 12.0 and a.burning == ([true, true, true, false, false] as Array[bool]) and absf(a.traveller.position.x - 5430.0) < 60.0, "saved half-way, and all as she left it")
	a._the_end_of_the_road()
	check(await arrive("Chapter2", 90.0), "its end leads to Chapter 2")
	check(current_scene.director != null, "which still begins with its own scene")
	check(j.current() == "chapter2", "Continue would go on from there")
	j.write("journey", {chapter = "nest"}); check(j.current() == "chapter2", "a journey of 0.90 that stopped at The Hornbill Tree goes on at the river")
	j.write("chapter3", {version = 1, light = 6, wisdom = ["wind", "root", "river", "light", "bamboo"], ridden = true})
	j.go("chapter3")
	check(await arrive("Chapter3"), "Chapter 3")
	current_scene.freed_the_moth()
	check(await arrive("Nest", 90.0), "its end leads to The Hornbill Tree")
	check(current_scene.director == null and not current_scene.busy, "which begins at once")
	current_scene._take_up(true); current_scene._save()
	change_scene_to_file("res://scenes/nest.tscn"); await frames(50)
	check(current_scene.carried_up and current_scene.traveller.puppet.rider != null, "saved with the chick in her basket, and so she comes back")
	current_scene._through()
	check(await arrive("Ridge", 90.0), "its end leads to The Ridge of Winds")
	var r := current_scene
	check(r.director != null, "which begins with its scene")
	await frames(1000)
	check(is_instance_valid(r.director._dancer) and r.director._cloth != null, "the dancer and her cloth are there")
	await skip()
	check(r.director == null and not r.busy and ghosts() == 0, "skipped: both are gone")
	r.light_index = 4
	r.screen("ScreenD").set_now(true)
	r.screen("ScreenB").set_now(false)
	r._save()
	change_scene_to_file("res://scenes/ridge.tscn")
	await frames(50)
	r = current_scene
	check(r.screen("ScreenD").up and not r.screen("ScreenB").up and r.traveller.position.y < -1200.0, "saved on the tower, and the wind blows as she left it")
	r._open_hands()
	check(await arrive("Deep", 90.0), "its end leads to The Hidden Sky")
	current_scene.carries = ""; current_scene.left_in = {"B2": "W1"}; current_scene._save()
	change_scene_to_file("res://scenes/deep.tscn"); await frames(50)
	check(current_scene.left_in.has("B2") and current_scene._bells["B2"].lit > 0.9, "a light that was left somewhere is still there")
	current_scene._out()
	check(await arrive("Chapter4", 90.0), "its end leads to Chapter 4")
	check(current_scene.director != null, "which still begins with its own scene")
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(SAVE)
	if not _kept.is_empty(): FileAccess.open(SAVE, FileAccess.WRITE).store_buffer(_kept)
	print("joined: ", "all well" if _bad == 0 else "%d FAILED" % _bad)
	quit(_bad)

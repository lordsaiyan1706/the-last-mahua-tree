extends SceneTree
## The picture that is painted while a place loads. godot --headless --fixed-fps 60 --path game --script res://tests/loading.gd

var _bad := 0
func check(ok: bool, what: String) -> void: print(("ok    " if ok else "FAIL  ") + what); _bad += 0 if ok else 1
func _initialize() -> void: _go()


func _go() -> void:
	var j := root.get_node(^"Journey")
	change_scene_to_file("res://scenes/title.tscn")
	for i in 10: await process_frame
	var places: Array = j.CHAPTERS.map(func(c: Array) -> Array: return c)
	places.append(["title", ""])
	for p: Array in places:
		j._change("res://scenes/%s.tscn" % p[0])
		var wall: Node = j._wall
		var steps := 0
		var before := 0.0
		var back := false
		var began := Time.get_ticks_msec()
		while j._loading != "" and Time.get_ticks_msec() - began < 40000:
			if wall.shown < before: back = true
			if wall.shown > before: steps += 1
			before = wall.shown
			await process_frame
		var words: String = wall.name_of_place.text if wall.name_of_place != null else ""
		check(wall.material != null and words == p[1] and steps > 20 and not back and is_equal_approx(before, 1.0), "%s: \"%s\", painted in %d steps, whole before the place opens" % [p[0], words, steps])
		for i in 70: await process_frame
		check(current_scene.scene_file_path.get_file() == p[0] + ".tscn" and not is_instance_valid(wall), "%s is open and the wall is gone" % p[0])
	# no pictures yet, just after an update: still a quiet dark, and nothing waits for a picture that is not there
	var bare: Node = (load("res://src/wall_picture.gd") as GDScript).new()
	bare.set_up("chapter1", "The Fading Bloom", func(_f: String) -> bool: return false)
	root.add_child(bare)
	await process_frame
	check(bare.material == null and bare.finished(), "without its pictures it is a plain dark, and holds nobody up")
	bare.free()
	# a place that cannot be opened: the words must be readable
	j._loading = "res://scenes/chapter1.tscn"
	j._curtain()
	j._sorry("a test")
	check(j._wall.material == null and not j._wall.name_of_place.visible and j.failed, "if something cannot be opened, the words stand on plain dark")
	print("loading: ", "all well" if _bad == 0 else "%d FAILED" % _bad)
	quit(_bad)

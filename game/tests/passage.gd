extends SceneTree
## From level to level behind the trees, and the storm that always comes (0.86).
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok: bad += 1
func frames(n: int) -> void: for i in n: await physics_frame
func let_go() -> void: for a: StringName in [&"move_left", &"move_right", &"jump"]: Input.action_release(a)


func open(level: String) -> Node:
	change_scene_to_file("res://scenes/%s.tscn" % level)
	for i in 10: await process_frame
	return ready_(current_scene)


func ready_(g: Node) -> Node:
	if g.director != null: g.director.queue_free(); g.director = null
	g.busy = false; g.traveller.held = false; g._title_up = false
	return g


## Goes there, and watches the way.
func way(to: String) -> Dictionary:
	var j := root.get_node(^"Journey")
	var old := current_scene
	if to == "title": j.title()
	else: j.go(to)
	var seen := {bare = false, petal = false, frozen = false}
	var began := Time.get_ticks_msec()
	while j._loading != "" and Time.get_ticks_msec() - began < 40000:
		await process_frame
		if j._cover == null: continue
		if is_instance_valid(old) and old.process_mode == Node.PROCESS_MODE_DISABLED and not j._cover.covered(): seen.frozen = true          # one would see it stand still
		if j._cover._petal.modulate.a > 0.3: seen.petal = true
	var cover: Node = null
	for c: Node in j.get_children(): if c.get_script() != null and c.get_script().resource_path.ends_with("passage.gd"): cover = c
	seen.covered = cover != null and cover.covered() and cover._slab.position.x <= 0.0 and cover._slab.size.x >= root.get_visible_rect().size.x
	for i in 400:
		await process_frame
		if not is_instance_valid(cover): break
	seen.gone = not is_instance_valid(cover)
	return seen


func _go() -> void:
	var j := root.get_node(^"Journey")
	var kept := FileAccess.get_file_as_bytes(j.SAVE) if FileAccess.file_exists(j.SAVE) else PackedByteArray()
	# ---- the storm comes even if the light before it was leapt over
	var g := await open("chapter1")
	g._restore_scarf(); g._restore_bridge()
	g.light_index = 2
	var she: Node2D = g.traveller
	she.place(Vector2(9256, g.on_land(9256) - 4.0)); await frames(10)
	Input.action_press(&"move_right"); await frames(6); Input.action_press(&"jump"); await frames(30); Input.action_release(&"jump")
	check(g.light_index == 3, "a light she leaps over has seen her: %d" % g.light_index)
	g.light_index = 1                                                      # and even if it had not
	for i in 90:
		await physics_frame
		if g.fade.running: break
	let_go()
	check(g.fade.running and g.light_index == 3, "the storm comes")
	g = await open("chapter5")
	g.light_index = 7; she = g.traveller
	she.place(Vector2(22740, g.on_land(22740) - 4.0)); await frames(10)
	Input.action_press(&"move_right")
	for i in 60:
		await physics_frame
		if g.fade.running: break
	let_go()
	check(g.fade.running, "and in Chapter 5")
	# ---- from level to level
	j.write("chapter2", {version = 3, light = 1}); j.write("garden", {version = 99})
	var w := await way("chapter2")
	check(w.covered and not w.frozen and w.gone, "behind the trees, and out again: %s" % w)
	g = current_scene
	check(g.name == "Chapter2" and g.page.dark.color.a < 0.05 and not g.traveller.held and not g.busy, "she is there, she is seen, and she is free")
	await create_timer(4.0).timeout
	check(g.enters < 0.01 and absf(g.page._bars[0].offset_bottom) < 0.5, "the picture has come to her, and the bars are gone")
	g.depart()
	await create_timer(1.3).timeout
	check(g.busy and g.focus != Vector2.INF, "leaving, the picture goes ahead of her")
	w = await way("garden")
	check(current_scene.name == "Garden" and w.covered and w.gone, "and on to the next")
	paused = true
	w = await way("title")
	check(current_scene.scene_file_path.ends_with("title.tscn") and w.gone and not paused, "out of the pause to the main menu")
	if kept.is_empty(): DirAccess.remove_absolute(j.SAVE)
	else: FileAccess.open(j.SAVE, FileAccess.WRITE).store_buffer(kept)
	print("passage: " + ("all well" if bad == 0 else "%d FAILED" % bad)); quit(bad)

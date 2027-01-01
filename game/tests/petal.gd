extends SceneTree
## From level to level: dark, and the golden petal that grows (0.88: as before 0.86). And the storm that always comes (0.86).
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
	if to == "title": j.title()
	else: j.go(to)
	var seen := {petal = false, dark = false, grew = 0.0}
	var began := Time.get_ticks_msec()
	while j._loading != "" and Time.get_ticks_msec() - began < 40000:
		await process_frame
		if j._cover == null: continue
		var all: Control = j._cover.get_child(0)
		if (all.get_child(0) as ColorRect).color.a > 0.99 and all.modulate.a > 0.99: seen.dark = true
		if is_instance_valid(j._bud): seen.petal = j._bud.texture != null and j._bud.is_visible_in_tree(); seen.grew = maxf(seen.grew, j._bud.scale.x)
	for i in 400:
		await process_frame
		if j.get_children().filter(func(c: Node) -> bool: return c is CanvasLayer and (c as CanvasLayer).layer == 90).is_empty(): seen.gone = true; break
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
	check(w.petal and w.dark and w.get("gone", false), "a dark picture and the golden petal, then the level: %s" % w)
	g = current_scene
	check(g.name == "Chapter2" and not g.traveller.held and not g.busy and g.focus == Vector2.INF, "she is there and she is free; no camera ride")
	await create_timer(3.0).timeout
	check(g.page.dark.color.a < 0.05 and (g.page._bars.is_empty() or absf(g.page._bars[0].offset_bottom) < 0.5), "she is seen, and there are no bars")
	w = await way("garden")
	check(current_scene.name == "Garden" and w.petal and w.get("gone", false), "and on to the next")
	paused = true
	w = await way("title")
	check(current_scene.scene_file_path.ends_with("title.tscn") and w.get("gone", false) and not paused, "out of the pause to the main menu")
	if kept.is_empty(): DirAccess.remove_absolute(j.SAVE)
	else: FileAccess.open(j.SAVE, FileAccess.WRITE).store_buffer(kept)
	print("petal: " + ("all well" if bad == 0 else "%d FAILED" % bad)); quit(bad)

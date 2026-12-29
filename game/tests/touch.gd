extends SceneTree
## Plays with fingers only: MAHUA_TOUCH=1 godot --headless --fixed-fps 60 --path game --script res://tests/touch.gd      (-- --shot=file for a picture)

var failed := 0


func frames(n: int) -> void: for i in n: await process_frame


func finger(i: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = root.get_final_transform() * at          # as the glass reports it
	e.pressed = down
	Input.parse_input_event(e)


func slide(i: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = root.get_final_transform() * at          # as the glass reports it
	Input.parse_input_event(e)


func check(ok: bool, what: String) -> void:
	print("ok   " if ok else "FAIL ", what)
	if not ok: failed += 1


func _initialize() -> void:
	change_scene_to_file("res://scenes/chapter5.tscn")
	await frames(60)
	var w = current_scene
	var she = w.traveller
	var size: Vector2 = root.get_visible_rect().size
	var glass = w.page.get_children().filter(func(n): return n.has_method("_lean"))[0]
	w._learn_quietly()
	await frames(40)
	var x: float = she.position.x
	finger(0, Vector2(300, 800), true)
	slide(0, Vector2(400, 805))
	await frames(60)
	check(she.position.x > x + 200.0, "the left thumb runs (%d px)" % (she.position.x - x))
	var y: float = she.position.y
	finger(1, size + Vector2(-190, -170), true)
	await frames(16)
	check(she.position.y < y - 80.0, "the right thumb jumps while she runs")
	finger(1, size + Vector2(-190, -170), false)
	await frames(60)
	finger(0, Vector2(400, 805), false)
	await frames(30)
	check(absf(she.velocity.x) < 5.0, "lifting the thumb stops her")
	finger(2, size + Vector2(-170, -385), true)
	await frames(3)
	finger(2, size + Vector2(-170, -385), false)
	await frames(30)
	check(w.remembering, "Y remembers")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			finger(0, Vector2(300, 800), true)
			slide(0, Vector2(350, 790))
			await frames(20)
			await RenderingServer.frame_post_draw
			load("res://src/snapshot.gd").save(root, arg.get_slice("=", 1))
			finger(0, Vector2(350, 790), false)
	she.place(Vector2(960, w.on_land(960) - 4.0))
	she.wisdom.erase(&"memory")
	await frames(60)
	check(glass._buttons[4].there > 0.9, "X appears where there is something to touch")
	finger(3, Vector2(size.x - 60.0, 50.0), true)
	finger(3, Vector2(size.x - 60.0, 50.0), false)
	await frames(20)
	check(paused, "the corner pauses")
	paused = false
	root.get_node(^"Journey").play_opening = true
	change_scene_to_file("res://scenes/chapter2.tscn")
	await frames(120)
	w = current_scene
	check(w.director != null, "a scene plays")
	finger(0, Vector2(700, 500), true)
	await frames(8)
	finger(0, Vector2(700, 500), false)
	await frames(90)
	check(w.director != null and not w.director._over, "a touch does not skip it")
	check(w.page._skip.text == "Hold the screen to skip", "but says how: " + w.page._skip.text)
	finger(0, Vector2(700, 500), true)
	await frames(84)
	finger(0, Vector2(700, 500), false)
	await frames(60)
	check(w.director == null and not w.busy, "a finger held on the screen does")
	check(w.page._skip.modulate.a < 0.01, "and its sign is gone")
	check(not Input.is_action_pressed(&"jump"), "and nothing stays pressed")
	# the last bud: the thumb holds the petal, and lifting the thumb lets it go
	change_scene_to_file("res://scenes/chapter6.tscn")
	await frames(60)
	w = current_scene
	w._argument("--open")
	w.light_index = 6
	w.traveller.place(Vector2(14250, -3440))
	await frames(90)
	var x_at := size + Vector2(-560, -210)
	finger(1, x_at, true)
	await frames(150)
	check(w.holding and Input.is_action_pressed(&"interact") and w.ask == &"", "the thumb closes her hand on the petal")
	finger(1, x_at, false)
	for i in 900:
		await frames(1)
		if w.ask == &"hold_it": break
	check(w.ask == &"hold_it", "lifted: it flew, and came back, and asks once more")
	finger(1, x_at, true)
	await frames(110)
	finger(1, x_at, false)
	await frames(30)
	check(w.finished and not w.holding, "lifted again: it is gone")
	quit(failed)

extends SceneTree
## What the picture does by itself: it leans to what she is coming to, and comes nearer where she is what we are to see (world.gd, chapter.gd).

var failed := 0


func _init() -> void: _go.call_deferred()


func check(good: bool, what: String) -> void:
	print("ok  " if good else "FAIL  ", what)
	if not good: failed += 1


func frames(n: int) -> void: for i in n: await process_frame


func at(level: String, x: float) -> Node2D:
	if current_scene == null or current_scene.scene_file_path != "res://scenes/%s.tscn" % level:
		change_scene_to_file("res://scenes/%s.tscn" % level)
		await frames(14)
	var g: Node2D = current_scene
	g._title_up = false
	g.page.dark.color.a = 0.0
	g.traveller.place(Vector2(x, g.on_land(x) - 4.0))
	g.settle_camera()
	await frames(90)
	return g


func run_to(g: Node2D, n: int) -> Dictionary:
	var out := {coming = [], lean = Vector2.ZERO, zoom = 1.0, jerk = 0.0}
	var was: Vector2 = g._fore
	Input.action_press(&"move_right")
	for i in n:
		await process_frame
		if g._coming_for > 0.0 and (out.coming.is_empty() or out.coming[-1] != g._coming): out.coming.append(g._coming)
		if g._fore.length() > out.lean.length(): out.lean = g._fore
		out.zoom = minf(out.zoom, g._fore_zoom)
		out.jerk = maxf(out.jerk, g._fore.distance_to(was))
		was = g._fore
	Input.action_release(&"move_right")
	return out


func _go() -> void:
	var g := await at("chapter3", 1330.0)
	for f in get_nodes_in_group(&"foe"): f.set(&"gone", true)
	check(g._fore.length() < 1.0, "standing, the picture leans nowhere")
	var o := await run_to(g, 50)
	check(o.coming == [&"wall"] and o.lean.y < -8.0 and o.lean.x > 4.0, "a wall ahead: it looks up and on a little %s %s" % [o.coming, o.lean])
	check(o.jerk < 4.0 and o.zoom > 0.95, "softly: at most %.1f px a frame, opened to %.3f" % [o.jerk, o.zoom])
	await frames(200)
	check(g._fore.length() < 6.0 and absf(g._fore_zoom - 1.0) < 0.01, "and it comes back (%.1f)" % g._fore.length())
	g = await at("chapter3", 2060.0)
	o = await run_to(g, 48)
	check(o.coming.has(&"gap") and o.lean.y > 6.0, "a gap ahead: it looks down and across %s %s" % [o.coming, o.lean])
	g = await at("chapter3", 1000.0)
	var her: Vector2 = g.traveller.position
	g._moment(her + Vector2(20, -150), 1.15)
	check(g.focus_zoom > 1.30 and g.focus_zoom <= 1.46, "a moment that is hers: nearer (%.2f)" % g.focus_zoom)
	await frames(240)
	var tall: float = 233.0 * g.camera.zoom.y / 1080.0          # without a screen the picture is square: measured from its middle
	var top: Vector2 = g.get_viewport().get_canvas_transform() * (g.traveller.position + Vector2(0, -225)) - Vector2(0, root.get_visible_rect().size.y * 0.5 - 540.0)
	check(tall > 0.28 and top.y > 300.0, "she fills %d %% of its height, and the words above have their room (%d)" % [tall * 100.0, top.y])
	g._moment_over()
	g._moment(her + Vector2(20, -150) + Vector2(900, 0), 0.62)
	check(is_equal_approx(g.focus_zoom, 0.62), "a wide look stays as wide as it was")
	g._moment_over()
	g.calm_eye = true
	g._moment(her + Vector2(20, -150), 1.10)
	check(is_equal_approx(g.focus_zoom, 1.10), "and near Baghdev nothing is changed")
	g._moment_over()
	print("EYE ", "OK" if failed == 0 else "FAILED %d" % failed)
	quit(1 if failed > 0 else 0)

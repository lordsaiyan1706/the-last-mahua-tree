extends SceneTree
## The forest as her grandmother's wall (0.76): the earth knows how deep it lies, what is heavy is dark, paint follows her through the air, and Baghdev's scene is left alone.
##   godot --headless --fixed-fps 60 --path game --script res://tests/wall.gd

var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: bad += 1


func _go() -> void:
	for level: String in ["chapter1", "lamps", "chapter2", "stairs", "chapter3", "ridge", "chapter4", "garden", "chapter5", "well", "chapter6"]:
		change_scene_to_file("res://scenes/%s.tscn" % level)
		for i in 10: await process_frame
		var g := current_scene
		if g.director != null: g.director.queue_free(); g.director = null
		g.busy = false
		g.traveller.held = false
		var map: Image = g._land.get_image()
		var from: float = g.land[0][0][0]
		var to: float = g.land[-1][-1][0]
		var worst := 0.0
		for line: Array in g.land: for k in line.size() - 1:
			if line[k + 1][0] - line[k][0] < 90.0: continue
			var x: float = (line[k][0] + line[k + 1][0]) * 0.5
			worst = maxf(worst, absf(map.get_pixel(clampi(int((x - from) / (to - from) * 4096.0), 0, 4095), 0).r - g.on_land(x)))
		var heavy := 0
		for s: Node in g.find_children("*", "Sprite2D", true, false): if s.get_instance_shader_parameter(&"mass") != null: heavy += 1
		check(worst < 14.0 and heavy > 20 and g.RECIPES.has(StringName(g.key)), "%s: the earth knows its surface (%.1f px off at most), %d heavy things, an air of its own" % [level, worst, heavy])
		if level == "chapter1":
			var line_: Node = g.get_children().filter(func(n: Node) -> bool: return n.get_script() != null and n.get_script().resource_path.ends_with("brush_line.gd"))[0]
			g.traveller.place(Vector2(400.0, g.on_land(400.0) - 2.0))
			for i in 90: await process_frame
			var still: int = line_._dots.size()
			Input.action_press(&"move_right"); Input.action_press(&"jump")
			var most := 0
			for i in 50: await process_frame; most = maxi(most, line_._dots.size())
			Input.action_release(&"move_right"); Input.action_release(&"jump")
			for i in 200: await process_frame
			check(still == 0 and most > 8 and most <= 90 and line_._dots.is_empty(), "a leap is painted and fades: %d dots, none when she stands" % most)
		if level == "chapter4":
			check(g.light._wall > 0.9, "the forest is the wall")
			for i in 260: g.silent = true; await process_frame
			check(g.light._wall < 0.01 and g._own_air < 0.01, "near Baghdev all of it is as it was")
	quit(bad)

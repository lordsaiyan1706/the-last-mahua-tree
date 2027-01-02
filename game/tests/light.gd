extends SceneTree
## What shines falls on things (src/light.gd): lamps, sun, the eye of the Watcher and what stands in its way; the shadows of each place; and nothing left behind.
##   godot --headless --fixed-fps 60 --path game -s res://tests/light.gd

var _bad := 0


func _init() -> void: _go.call_deferred()


func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: _bad += 1


func frames(n: int) -> void: for i in n: await process_frame


func open(level: String, x: float) -> Node:
	change_scene_to_file("res://scenes/%s.tscn" % level)
	await frames(8)
	var g := current_scene
	g._title_up = false
	g.traveller.place(Vector2(x, g.on_land(x) - 2.0))
	g.settle_camera()
	await frames(10)
	return g


func _go() -> void:
	var known: Dictionary = (load("res://src/light.gd") as GDScript).get_script_constant_map().PLACES
	for l: String in ["chapter1", "stairs", "chapter2", "ridge", "deep", "chapter3", "lamps", "nest", "garden", "chapter4", "chapter5", "well", "chapter6"]:
		var g := await open(l, 420.0)
		check(known.has(StringName(g.key)) and g.light._lens != null, "%s has its own shadows" % l)
		check(g.light._used >= 0 and g.light._spots.size() < 40, "%s: %d lights in sight" % [l, g.light._used])
		var at: float = g.light._floor
		check(at > 0.4 and at < 1.2, "%s: the earth begins under her feet (%.2f)" % [l, at])
	var c := await open("chapter5", 12240.0)
	c.light_index = 5
	c.met = true
	var w: Node2D = c.watcher
	w.awake = true
	w.woken = 1.0
	for i in 30:
		w._head.x = 12700.0
		w._mind = 12700.0
		w.beam_x = 12600.0
		w.alarm = 0.0
		await process_frame
	check(c.light._cone.visible and c.light._cone.polygon.size() == 6, "the eye of the Watcher lights what it looks at")
	check(c.light._behind.any(func(p: Polygon2D) -> bool: return p.visible), "a pillar throws a shadow in it")
	check(w._beam.visible and w._veil.visible, "and its light is plain to see, in front of the huts too")
	for i in 20:
		w._head.x = 12700.0
		w._mind = 12700.0
		w.beam_x = 12240.0
		c.past = 1.0
		await process_frame
	check(not c.light._cone.visible or c.light._cone.vertex_colors[0].r < 0.05, "in a memory it gives no light")
	check(w._shade.visible and not w._veil.visible, "it takes it away")
	c.focus = Vector2(12000, 0)
	await frames(200)
	check(c.light._deep < 0.05, "in a look at something else the earth is not darkened")
	var before := root.get_child_count()
	change_scene_to_file("res://scenes/title.tscn")
	await frames(10)
	check(root.get_child_count() <= before + 1, "it goes with its level")
	print("light ok" if _bad == 0 else "LIGHT FAILED %d" % _bad)
	quit(_bad)

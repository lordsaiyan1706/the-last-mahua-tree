extends SceneTree
## She has one face (0.78): at rest, in play and in the scenes, it is the painting from the side. And before its own chapter the Watcher is a shape without a light.
##   godot --headless --fixed-fps 30 --path game --script res://tests/face.gd

var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: bad += 1


func _go() -> void:
	for level: String in ["lamps", "chapter2", "chapter4", "ridge"]:
		root.get_node(^"Journey").play_opening = true
		change_scene_to_file("res://scenes/%s.tscn" % level)
		for i in 5: await process_frame
		var seen := {}
		var n := 0
		for i in 30 * 40:
			await process_frame
			var g := current_scene
			if g == null or g.get("director") == null or not is_instance_valid(g.director): break
			var who: Variant = g.director.get("_girl")
			if who == null or not is_instance_valid(who): continue
			if absf(who._yaw[0].y) < 30.0: seen[who._seen[&"head"]] = true; n += 1
		check(n > 60 and seen.keys() == [0], "%s: one face through its scene (%d frames, %s)" % [level, n, seen.keys()])
	change_scene_to_file("res://scenes/chapter1.tscn")
	for i in 5: await process_frame
	var g := current_scene
	if g.director != null: g.director.queue_free(); g.director = null
	g.busy = false
	g.traveller.held = false
	g.traveller.place(Vector2(400.0, g.on_land(400.0) - 2.0))
	var p: Node = g.traveller.puppet
	var seen := {}
	for feeling: StringName in [&"", &"wonder", &"tired", &"afraid", &"joyful"]:
		g._forced = feeling
		for i in 30 * 22: await process_frame; seen[p._seen[&"head"]] = true
	check(seen.keys() == [0], "standing for two minutes in every mood she keeps it %s" % [seen.keys()])
	var w: Node = g.get_children().filter(func(n_: Node) -> bool: return n_.get("distant") == true)[0]
	g.traveller.place(Vector2(8000.0, g.on_land(8000.0) - 2.0))
	g.settle_camera()
	var lit := 0
	var shown := false
	for i in 30 * 60:
		await process_frame
		shown = shown or w.visible
		for n_: CanvasItem in [w._ball, w._shine, w._pool, w._beam, w._veil]: if n_.visible: lit += 1
	check(shown and lit <= 5 and float(w._stuff[0].get_shader_parameter(&"shape")) == 1.0, "far off the Watcher is a shape: no eye, no light")
	quit(bad)

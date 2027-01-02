extends SceneTree
## Is there water wherever there should be? Every pool and stream of every level has to have its body, from bank to bank (0.94: the stream of The Lamp Road had lost it).
##   godot --headless --fixed-fps 60 --path game --script res://tests/waters.gd
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void: print(("ok    " if ok else "FAIL  ") + what); bad += 0 if ok else 1


func _go() -> void:
	var all := 0
	for c: Array in root.get_node(^"Journey").CHAPTERS:
		change_scene_to_file("res://scenes/%s.tscn" % c[0])
		for i in 6: await process_frame
		for w: Node in current_scene.find_children("*", "Node2D", true, false):
			if not w is Water: continue
			all += 1
			var box := Rect2(); var area := 0.0
			for s: Node in w._sheets.get_children():
				var p: PackedVector2Array = s.polygon
				for i in p.size():
					box = Rect2(p[i], Vector2.ZERO) if area == 0.0 and i == 0 else box.expand(p[i])
				var a := 0.0
				for i in p.size(): a += p[i].cross(p[(i + 1) % p.size()])
				area += absf(a) * 0.5
			check(box.size.x > w.size.x * 0.9 and area > w.size.x * 40.0 and box.size.y > 90.0, "%s, %s: %d of %d wide, %d deep when it is full" % [c[1], w.name, box.size.x, w.size.x, box.size.y])
	check(all > 10, "%d waters" % all)
	print("waters: ", "all well" if bad == 0 else "%d FAILED" % bad); quit(bad)

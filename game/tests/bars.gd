extends SceneTree
## The dark bars of a scene are there on every screen, and the storyteller's words stand inside the lower one (0.97: a phone had almost none).
##   godot --headless --fixed-fps 60 --path game --script res://tests/bars.gd
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void: print(("ok    " if ok else "FAIL  ") + what); bad += 0 if ok else 1
func frames(n: int) -> void: for i in n: await process_frame


func _go() -> void:
	change_scene_to_file("res://scenes/lamps.tscn"); await frames(5)
	var g: Node = current_scene
	for i in 3000: if g.busy or g.director != null: await process_frame
	var p: CanvasLayer = g.page
	for s: Array in [["a computer, 16:9", 1920, 1080], ["18:9", 2160, 1080], ["the lead's phone, 19.5:9", 2340, 1080], ["20:9", 2400, 1080], ["21:9", 2520, 1080], ["a tablet, 4:3", 1440, 1080]]:
		root.size = Vector2i(s[1], s[2]); await frames(3)
		var high: float = root.get_visible_rect().size.y
		var free: float = g.closer()
		p.bars(true, 0.01); p.say("And one old woman painted the best of them.", 2.0); await frames(8)
		var thick: float = p._bars[0].offset_bottom
		check(thick > high * 0.08 and thick < high * 0.112 and is_equal_approx(-p._bars[1].offset_top, thick), "%s: each bar is %.1f %% of the height" % [s[0], 100.0 * thick / high])
		var words: Rect2 = p._line.get_global_rect()
		check(words.position.y > high - thick - 6.0 and words.end.y < high - 4.0, "   the words stand in the lower one (%d to %d of %d)" % [words.position.y, words.end.y, high])
		check(g.closer() <= free and g.closer() > free * 0.92, "   and the picture steps back a little, not much: %.2f, %.2f" % [free, g.closer()])
		if s[1] == 1920: check(is_equal_approx(thick, 118.0) and is_equal_approx(free, g.closer()), "   on 16:9 as it always was")
		p.bars(false, 0.01); await frames(8)
		check(absf(p._bars[0].offset_bottom) < 0.5 and is_equal_approx(g.closer(), free), "   and they go")
	p.bars(true, 0.01); await frames(8)
	root.size = Vector2i(2400, 1080); await frames(4)
	check(absf(p._bars[0].offset_bottom - p.bar()) < 0.5, "the screen changes its shape in the middle of a scene: they fit again")
	print("bars: ", "all well" if bad == 0 else "%d FAILED" % bad); quit(bad)

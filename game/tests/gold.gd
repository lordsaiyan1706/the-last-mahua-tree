extends SceneTree
## What can be used has a golden edge, what is hidden has none, and the keys are written so that nobody can miss them (src/gold.gd, src/hint_line.gd).
## The levels' own players prove the rest: gold.gd asserts that whatever can be touched has its edge.

const LEVELS := ["chapter1", "lamps", "chapter2", "stairs", "chapter3", "nest", "ridge", "deep", "chapter4", "garden", "chapter5", "well", "chapter6"]
const KEYS := ["Space", "Shift", "A", "D", "W", "S", "E", "J", "K", "L", "B", "X", "Y", "RB", "RT", "Stick", "Up", "Down", "left mouse", "right mouse"]
var failed := 0


func _init() -> void: _go.call_deferred()


func check(good: bool, what: String) -> void:
	print("ok  " if good else "FAIL  ", what)
	if not good: failed += 1


func frames(n: int) -> void: for i in n: await process_frame


func _go() -> void:
	_words()
	for l: String in LEVELS: await _level(l)
	check(not FileAccess.get_file_as_string("res://shaders/gold_edge.gdshader").contains("sampler2D"), "the shader hands no texture on to a function: Godot refuses that for its own")
	print("GOLD ", "OK" if failed == 0 else "FAILED %d" % failed)
	quit(1 if failed > 0 else 0)


func _words() -> void:
	var page: Dictionary = (load("res://src/page.gd") as GDScript).get_script_constant_map().WORDS
	var wisdom: Dictionary = (load("res://src/chapter.gd") as GDScript).get_script_constant_map().WISDOM
	var all: Array = []
	for k: StringName in page: all.append_array(page[k])
	for k: StringName in wisdom: all.append_array(wisdom[k].slice(2))
	var line: Control = (load("res://src/hint_line.gd") as GDScript).new()
	var good := true
	var wide := 0.0
	var with_keys := 0
	var bare := RegEx.create_from_string("(?<!\\[)\\b(Space|Shift|RB|[JKEXY])\\b(?!\\])")
	for t: String in all:
		line.widest = 900.0
		line.text = t
		wide = maxf(wide, line.size.x)
		with_keys += int(not line.keys.is_empty())
		for k: String in line.keys: if not KEYS.has(k): good = false; print("   no such key: ", k)
		if bare.search(t) != null: good = false; print("   a key without a cap: ", t)
	check(good and with_keys > 50, "every key in %d texts has its cap (%d name one)" % [all.size(), with_keys])
	check(wide < 1100.0, "on a narrow screen too the longest text fits: %d px" % wide)
	line.text = "Hold [Space] in the air"
	check(line.keys == PackedStringArray(["Space"]) and line._lines.size() == 1 and line.size_of >= 24 and line.size_of <= 34, "small, and not in the way")
	line.free()


func _level(l: String) -> void:
	change_scene_to_file("res://scenes/%s.tscn" % l)
	await frames(14)
	var g: Node2D = current_scene
	var gold: Node2D = g.gold
	var she: Node2D = g.traveller
	g._title_up = false
	g.page.dark.color.a = 0.0
	var things: Dictionary = g._things()
	var first := &""
	var bad: Array = []
	for k: StringName in things:
		var q: Array = things[k]
		if q[0] == null and q.size() < 2 or q[0] != null and not q[0] is Sprite2D: bad.append(k)
		if first == &"" and q[0] != null: first = k
	check(bad.is_empty(), "%s: %d things have their picture or their place %s" % [l, things.size(), bad])
	if first == &"": return
	var at: Vector2 = gold._middle(things[first])
	she.position = Vector2(at.x, g.on_land(at.x) - 3.0)
	if absf(she.position.y - at.y) > 420.0: she.position.y = at.y + 60.0
	await frames(50)
	check(gold.marks.has(first) and gold.marks[first].on > 0.3, "%s: %s has its edge" % [l, first])
	if g._touchable() == first and not g.busy:
		check(gold.marks[first].on > 0.95 and g.page.over != Vector2.INF and g.page._bubble.modulate.a > 0.9 and g.page._hint.modulate.a < 0.1, "%s: in reach it is clear, and the key stands over it" % l)
		var b: Rect2 = g.page._bubble.get_rect()
		var face: Vector2 = g.get_viewport().get_canvas_transform() * (she.position + Vector2(0, -150))
		check(not b.has_point(face), "%s: and not over her face" % l)
		check(g.page.named().has("E") or g.page.named().has("X"), "%s: the button is named" % l)
	g.busy = true
	await frames(40)
	check(gold.marks.is_empty(), "%s: nothing is gold while a scene plays" % l)
	g.busy = false
	if l == "chapter1":
		she.position = Vector2(g.MURAL.x, g.MURAL.y + 0.0)
		await frames(40)
		check(not g._things().has(&"wall"), "the hidden wall is not given away")
	if l == "chapter4":
		g.baghdev.here = true
		for q: Vector2 in [Vector2(g.FLOWERS[0][0]), Vector2(g.FLOWERS[1][0]), g.get_node(^"NightStone").position]:
			g.baghdev.position = q + Vector2(300, 0)
			var near: Array = g._things().keys().filter(func(k: StringName) -> bool: return absf(gold._middle(g._things()[k]).x - g.baghdev.position.x) < 1500.0)
			check(near.is_empty(), "nothing is gold round Baghdev %s" % [near])

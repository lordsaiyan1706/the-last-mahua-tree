extends SceneTree
## Small lives: they are there, near her, where they belong; and gone where nothing may move. And the music of 0.32: only in its four places.
##   godot --headless --fixed-fps 60 --path game --script res://tests/life.gd -- [animals still music rays]

var bad := 0
var s: Node


func _initialize() -> void: _go()
func wait(n: int) -> void: for i in n: await process_frame


func check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: bad += 1


func open(level: String) -> Node:
	change_scene_to_file("res://scenes/%s.tscn" % level)
	await wait(12)
	return current_scene


func put(g: Node, x: float) -> void: g.traveller.place(Vector2(x, g.on_land(x) - 4.0)); await wait(40)
func seen(g: Node, kind: StringName) -> int: return g.small._small.filter(func(o: Dictionary) -> bool: return o.kind == kind and o.s.visible and o.s.position.distance_to(g.camera.position) < 2600.0).size()


func _go() -> void:
	await process_frame
	s = root.get_node(^"Sound")
	var want: Array = Array(OS.get_cmdline_user_args())
	for part: String in ["animals", "still", "music", "rays"]: if want.is_empty() or part in want: await call(part)
	print("life: ", "all well" if bad == 0 else "%d FAILED" % bad)
	quit(bad)


func animals() -> void:
	var g := await open("chapter1")
	await put(g, 2600.0)
	await wait(200)
	check(seen(g, &"butterfly") == 4, "butterflies near her in chapter 1 (%d)" % seen(g, &"butterfly"))
	var one: Dictionary = g.small._small[0]
	one.at = g.traveller.position + Vector2(60, -90)
	var off := 0.0
	for i in 90: await process_frame; off = maxf(off, (one.at as Vector2).distance_to(g.traveller.position + Vector2(0, -90)))
	check(off > 110.0, "a butterfly leaves when she is close")
	g = await open("chapter2")
	g._argument("--woken")
	var w: Array = g.small.waters.call()
	check(not w.is_empty(), "chapter 2 knows its living water %s" % str(w))
	var still: Array = w[w.size() - 1]
	for e: Array in w: if e[1] - e[0] > still[1] - still[0]: still = e
	await put(g, still[0] + 60.0)
	g.busy = false
	var dived := 0
	var wet := true
	for i in 6000:                                                  # it chooses its place by chance, and now and then needs many tries
		if dived == 1 and g.small._dive < 0.0: break
		await process_frame
		if g.small._dive >= 0.0: dived = 1; wet = wet and g.small._dive_at.x > still[0] - 9000.0 and w.any(func(e: Array) -> bool: return g.small._dive_at.x > e[0] and g.small._dive_at.x < e[1] and is_equal_approx(e[2], g.small._dive_at.y))
	check(dived == 1 and wet, "the kingfisher dives, and into water")
	check(g.small._pads.size() == 8, "eight lily leaves float")
	var p: Dictionary = g.small._pads[0]
	g.camera.position = p.home
	var low := 0.0
	g.small.ring(p.home + Vector2(120, 0))
	for i in 60: g.small._float(p, 1.0 / 60.0); low = maxf(low, p.low); for k in g.small._rings.size(): g.small._rings[k].z += 1.0 / 60.0
	check(low > 1.5, "a ring rocks the leaf (%.1f px)" % low)
	g = await open("chapter3")
	await put(g, 21000.0)
	await wait(60)
	g.storm = 1.0
	var n := 0
	for i in 60: g.small._raining(g.camera.position, Vector2(960, 540), 1.0 / 60.0); n = maxi(n, g.small._drops.size())
	check(n > 5, "rain arrives on the ground (%d drops)" % n)
	g = await open("lamps")
	await put(g, 900.0)
	g.lamp.set(&"open", true)
	await wait(5)
	check(not (g.small.lights.call() as Array).is_empty(), "moths know the open lamp")


func still() -> void:
	var g := await open("chapter4")
	await put(g, 3000.0)
	await wait(60)
	check(g.small.visible, "chapter 4 has its small lives")
	g.silent = true
	await wait(3)
	check(not g.small.visible, "and none where the forest holds its breath")
	g.silent = false
	root.get_node(^"Graphics").now.specks = 0
	await wait(3)
	check(not g.small.visible, "and none if the player wants no small particles")
	root.get_node(^"Graphics").now.specks = 2


func music() -> void:
	check(&"returns" in s.MUSIC and &"wall" in s.MUSIC, "the new pieces are music, so 'Music: off' silences them")
	for level: String in ["chapter3", "stairs", "chapter5", "well"]:
		var g := await open(level)
		await wait(60)
		check(not s._song.playing, level + ": no music while walking")
		match level:
			"chapter3": g.freed_the_moth()
			"stairs": g._let_it_go()
			_: g._patterns()
		var on := false
		for i in 300: await process_frame; on = on or s._song.playing
		check(on, level + ": what comes back has its music")
		s.hush()
	var c := await open("chapter6")
	c.climbing_out = true
	c._beds()
	check(s._want[&"chase"] > 0.3, "the climb out of the grey has its drums")
	c.climbing_out = false
	c._beds()
	check(s._want[&"chase"] == 0.0, "and nothing after it")


## The sun over the ridge: its rays lie behind the land and go out where the land hides it.
func rays() -> void:
	root.size = Vector2i(2000, 900)                    # a phone; without a screen the window is square, and the sun stands over the cliff
	var g := await open("ridge")
	var how := func() -> float: return (g.get_node(^"Beams").material as ShaderMaterial).get_shader_parameter(&"strength")
	check(g.get_node(^"Beams").get_index() < g.get_node(^"Path").get_index(), "the rays are behind the land")
	await put(g, 1200.0)
	await wait(240)
	check(how.call() < 0.03, "under the cliff no rays (%.2f)" % how.call())
	g.light_index = 2
	await put(g, 7200.0)
	await wait(300)
	check(how.call() > 0.14, "in the open they shine (%.2f)" % how.call())

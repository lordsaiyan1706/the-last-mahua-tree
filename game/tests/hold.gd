extends SceneTree
## Hold of a stone, landing, running and reaching for nothing (0.84).
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok: bad += 1
func frames(n: int) -> void: for i in n: await physics_frame
func let_go() -> void: for a: StringName in [&"grip", &"interact", &"move_left", &"move_right", &"jump"]: Input.action_release(a)


func open(level: String) -> Node:
	change_scene_to_file("res://scenes/%s.tscn" % level)
	for i in 10: await process_frame
	var g := current_scene
	if g.director != null: g.director.queue_free(); g.director = null
	g.busy = false; g.traveller.held = false; g._title_up = false
	return g


func _go() -> void:
	var g := await open("chapter1")
	var she: Node2D = g.traveller
	var s: Node2D = g.get_node(^"StoneLow")
	# without the trigger a stone stays where it is
	she.place(Vector2(s.position.x - 130.0, s.foot() - 4.0)); await frames(20)
	var x := s.position.x
	Input.action_press(&"move_right"); await frames(60); let_go()
	check(absf(s.position.x - x) < 0.5 and not she.pushing, "walking against it moves nothing")
	# push and pull, from both sides: they go together, at one pace, as long as she holds and leans
	for side: float in [-1.0, 1.0]:
		she.place(Vector2(s.position.x + side * 130.0, s.foot() - 4.0)); she.facing = -side
		await frames(30)
		for what: float in [1.0, -1.0]:                                   # away from her, and towards her
			var way := -side * what
			Input.action_press(&"grip"); await frames(20)
			check(she.gripped == s, "she has hold of it")
			Input.action_press(&"move_right" if way > 0.0 else &"move_left"); await frames(4)
			var least := 1e9
			var most := 0.0
			var apart := 0.0
			for i in 6:
				var at := s.position.x
				await frames(10)
				var pace: float = (s.position.x - at) * way * 6.0
				least = minf(least, pace); most = maxf(most, pace); apart = maxf(apart, absf(absf(s.position.x - she.position.x) - s.body().x - 46.0))
			check(least > 88.0 and most < 111.0 and most - least < 4.0, "%s: one pace all the way, %d to %d px/s" % ["push" if what > 0.0 else "pull", least, most])
			check(apart < 7.0 and she.facing == -side, "at arm's length, and facing it (%.1f px)" % apart)
			let_go(); await frames(3)
			x = s.position.x; await frames(12)
			check(she.gripped == null and absf(s.position.x - x) < 0.5, "she lets go, and it stands at once")
	x = she.position.x
	Input.action_press(&"move_right"); await frames(40); let_go()
	check(absf(she.position.x - x) > 60.0, "then she is free")
	# who holds the trigger already takes hold on getting there
	she.place(Vector2(s.position.x - 220.0, s.foot() - 4.0)); await frames(20); x = s.position.x
	Input.action_press(&"grip"); Input.action_press(&"move_right"); await frames(70); let_go(); await frames(6)
	check(s.position.x - x > 20.0, "held before she is there: it goes as she comes (%d px)" % (s.position.x - x))
	# between two stones she takes the one she looks at
	var other: Node2D = g.get_node(^"StoneHigh")
	var home := other.position
	other.position = s.position + Vector2(-230.0, 0.0); she.place(Vector2(s.position.x - 125.0, s.foot() - 4.0)); she.facing = 1.0; await frames(20)
	Input.action_press(&"grip"); await frames(6)
	check(she.gripped == s, "between two stones she takes the one before her")
	let_go(); other.position = home; await frames(10)
	s.stuck = true
	she.place(Vector2(s.position.x - 130.0, s.foot() - 4.0)); she.facing = 1.0; await frames(20)
	x = s.position.x
	Input.action_press(&"grip"); await frames(20); Input.action_press(&"move_right"); await frames(60); let_go(); await frames(20)
	check(absf(s.position.x - x) < 1.0, "what is grown fast stays")
	s.stuck = false
	# a thumb that leans only a little, a stick that never comes to its end
	she.place(Vector2(1500, g.on_land(1500) - 4.0)); await frames(20)
	Input.action_press(&"move_right", 0.6); await frames(50)
	check(she.velocity.x > 400.0, "half a stick is enough to run: %d" % she.velocity.x)
	let_go(); await frames(40)
	# the edge: she comes down with only her toes over it
	var edge := 9240.0
	var landed := 0
	for off: float in [-28.0, -20.0, -12.0, -2.0]:
		she.place(Vector2(edge + off, 560.0)); she.velocity = Vector2(60.0, 300.0); she.safe = 9.0
		Input.action_press(&"move_right")
		for i in 40:
			await physics_frame
			if she.is_on_floor() and absf(she.position.y - 646.0) < 30.0: landed += 1; break
		let_go(); await frames(2)
	check(landed == 4, "her toes are enough: %d of 4" % landed)
	# nothing there
	she.place(Vector2(1000, g.on_land(1000) - 4.0)); await frames(30)
	var none := [0]
	she.empty_handed.connect(func() -> void: none[0] += 1)
	Input.action_press(&"interact"); await frames(4)
	check(none[0] == 1 and she.puppet.empty > 0.0 and she.interacting <= 0.0 and g.gold._shows > 0.0, "reaching for nothing she looks at her hand, and what can be used shows itself")
	let_go(); await frames(70)
	# the langur: who comes quietly may stand near it, who runs sends it away, and when she has been gone it is back
	var ape: Node2D = g.get_node(^"Folk/Langur")
	var side := 1.0 if absf(g.on_land(ape.position.x + 300.0) - g.on_land(ape.position.x)) < absf(g.on_land(ape.position.x - 300.0) - g.on_land(ape.position.x)) else -1.0
	she.place(Vector2(ape.position.x + side * 190.0, g.on_land(ape.position.x + side * 190.0) - 4.0)); await frames(90)
	check(not ape._away, "standing still beside it, it stays")
	she.place(Vector2(ape.position.x + side * 420.0, g.on_land(ape.position.x + side * 420.0) - 4.0)); await frames(30)
	Input.action_press(&"move_left" if side > 0.0 else &"move_right"); await frames(55); let_go()
	check(ape._away, "she runs at it, and it goes")
	await frames(240)
	check(not ape.visible, "up into the leaves")
	she.place(Vector2(1000, g.on_land(1000) - 4.0)); await frames(460)
	check(ape.visible and not ape._away and ape.position == ape._at, "and is back when she is far away")
	# a checkpoint says so, and goes again
	g.page.saved(); await frames(90)
	check(g.page._kept.modulate.a > 0.7, "\"Game saved\" can be read")
	await frames(240)
	check(g.page._kept.modulate.a < 0.05, "and is gone")
	# the water shows what is painted before it. What reads the screen earlier than that would freeze the picture without her (0.84)
	for l: String in ["chapter2", "stairs", "chapter5", "well", "chapter6", "chapter1"]:
		g = await open(l)
		var early := []
		var late := 0                                                    # water that is painted after her and shows her
		for c: Node in g.find_children("*", "CanvasItem", true, false):
			var m := (c as CanvasItem).material as ShaderMaterial
			if m == null or m.shader == null or not m.shader.code.contains("hint_screen_texture"): continue
			var top := c
			while top.get_parent() != g and top.get_parent() != null and not top is CanvasLayer: top = top.get_parent()
			if not top is CanvasLayer and top.get_index() < g.traveller.get_index() and (c as CanvasItem).z_index <= 0: early.append(c.name)
			elif m.shader.resource_path.ends_with("water.gdshader"): late += 1
		check(early.is_empty() or late == 0, "%s: nothing reads the picture before she is in it %s" % [l, early])
	# leaving a level: nothing of it goes on sounding
	g = await open("stairs")
	she = g.traveller
	g.traveller.place(Vector2(3000, g.on_land(3000) - 4.0))
	await frames(200)
	var snd: Node = root.get_node(^"Sound")
	snd.score(&"score_stairs", 0.5, 0.2); await frames(60)
	check(snd.scoring() == &"score_stairs", "on the Water Stairs there is music")
	root.get_node(^"Journey").title()
	for i in 60 * 20:
		await process_frame
		if current_scene != null and current_scene.scene_file_path.ends_with("title.tscn"): break
	for i in 60 * 4: await process_frame
	var left: Array = snd._places.filter(func(p: Dictionary) -> bool: return p.loud > 0.01).map(func(p: Dictionary) -> StringName: return p.thing.sound)
	check(current_scene.scene_file_path.ends_with("title.tscn") and snd.scoring() == &"" and left.is_empty() and snd._want[&"under"] < 0.01 and not snd.shut, "in the main menu nothing of them is left: %s %s" % [snd.scoring(), left])
	print("hold: " + ("all well" if bad == 0 else "%d FAILED" % bad)); quit(bad)

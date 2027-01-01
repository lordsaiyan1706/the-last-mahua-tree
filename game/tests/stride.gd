extends SceneTree
## Her run in the real game (0.89): idle, walk, run, sprint and back, in Chapter 1 on real ground. Feet that stand do not slide; nothing jumps; a leap goes as far as it always did.
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok: bad += 1
func frames(n: int) -> void: for i in n: await physics_frame
func let_go() -> void: for a: StringName in [&"move_left", &"move_right", &"jump", &"walk"]: Input.action_release(a)


func _go() -> void:
	change_scene_to_file("res://scenes/chapter1.tscn")
	for i in 10: await process_frame
	var g := current_scene
	if g.director != null: g.director.queue_free(); g.director = null
	g.busy = false; g.traveller.held = false; g._title_up = false
	var she: CharacterBody2D = g.traveller
	var p: Node2D = she.puppet
	# a long level way of our own, high above the level
	var road := StaticBody2D.new()
	var box := CollisionShape2D.new()
	var r := RectangleShape2D.new(); r.size = Vector2(14000, 60); box.shape = r
	road.add_child(box); road.position = Vector2(9000, -2970); road.collision_layer = 1; g.add_child(road)
	g.fade.reset()
	p.ground_height = func(_x: float) -> float: return -3000.0
	var start := func(x: float) -> void: let_go(); she.place(Vector2(x, -3004)); she.facing = 1.0; she._stride = 0.0; await frames(40)
	# ---- feet and poses, in every pace
	for pace: Array in [["walk", 130.0, 60, 90], ["run", 430.0, 34, 30], ["sprint", 490.0, 150, 60]]:
		await start.call(3000.0)
		if pace[0] == "walk": Input.action_press(&"walk")
		Input.action_press(&"move_right"); await frames(pace[2])
		var slip := 0.0
		var stood := 0
		var was := [Vector2.INF, Vector2.INF]
		var turn := 0
		var half := [0.0, 0.0]
		var last: float = p.phase
		var seen := {}
		for i in pace[3]:
			await physics_frame
			for k in 2:
				var at: Vector2 = p.foot_world[k]
				var ph := fposmod(p.phase + 0.5 * k, 1.0)
				var duty: float = p._duty(absf(she.velocity.x))
				var stands: bool = (ph > duty * 0.08 and ph < duty * 0.50) or (ph > duty * 0.56 and ph < duty * 0.85)          # in between she rolls from the heel to the ball of her foot
				if stands and was[k] != Vector2.INF and (ph < duty * 0.52) == (half[k] < duty * 0.52): slip = maxf(slip, absf(at.x - was[k].x)); stood += 1
				half[k] = ph
				was[k] = at if stands else Vector2.INF
			if p.phase < last: turn += 1
			last = p.phase
			seen[snappedf(she.velocity.x, 1.0)] = true
		check(absf(she.velocity.x - pace[1]) < 6.0, "%s: %d px/s" % [pace[0], she.velocity.x])
		check(stood > 3 and slip < 3.2, "   a foot that stands stays: %.1f px at most" % slip)
		var cycle: float = p._cycle_length(she.velocity.x) / she.velocity.x
		if pace[0] != "walk": check(cycle > 0.48 and cycle < 0.67, "   eight pictures in %.2f s, as in the sheet" % cycle)
	# ---- from standing to her fastest and back: no part of her jumps
	await start.call(3000.0)
	var most := 0.0
	var who := ""
	var parts := ["leg_near_fill", "leg_far_fill", "arm_near_fill", "arm_far_fill", "torso_fill", "head_fill"]
	var old := {}
	var lean := [INF, -INF]
	for i in 330:
		if i == 5: Input.action_press(&"walk"); Input.action_press(&"move_right")
		if i == 60: Input.action_release(&"walk")
		if i == 230: let_go()
		await physics_frame
		for n: String in parts:
			var piece: Node2D = p.get_node(NodePath(n))
			for k: int in [piece.pts.size() / 2, piece.pts.size() - 2]:
				var at: Vector2 = (piece.transform * piece.pts[k]) / 6.0
				var key := "%s%d" % [n, k]
				if old.has(key) and at.distance_to(old[key]) > most: most = at.distance_to(old[key]); who = "%s in picture %d" % [n, i]
				old[key] = at
		lean = [minf(lean[0], p._pose[p.SPINE]), maxf(lean[1], p._pose[p.SPINE])]
	check(most < 30.0, "idle, walk, run, sprint, stop: nothing jumps (%.0f px: %s)" % [most, who])
	check(lean[1] > 0.55 and absf(she.velocity.x) < 1.0, "she leans into it: %.2f" % lean[1])
	# ---- both arms work, against the legs
	await start.call(3000.0)
	Input.action_press(&"move_right"); await frames(50)
	var arms := [[], [], []]
	for i in 40: await physics_frame; arms[0].append(p._pose[p.ARM_N]); arms[1].append(p._pose[p.ARM_F]); arms[2].append(p._pose[p.FOOT_NX])
	var with := 0.0
	for i in 40: with += (arms[0][i] - 0.06) * arms[2][i]
	check(arms[0].max() - arms[0].min() > 0.7 and arms[1].max() - arms[1].min() > 1.2, "her arms swing: %.2f and %.2f" % [arms[0].max() - arms[0].min(), arms[1].max() - arms[1].min()])
	check(with > 0.0, "the arm goes back as the leg of its side comes forward")
	# ---- a leap out of the sprint is no longer than one out of the run
	var far := []
	for wait: int in [45, 150]:
		await start.call(3000.0)
		Input.action_press(&"move_right"); await frames(wait)
		Input.action_press(&"jump"); await frames(3)
		while she.is_on_floor(): await physics_frame
		var from := she.position.x
		while not she.is_on_floor(): await physics_frame
		far.append(she.position.x - from)
	check(absf(far[1] - far[0]) < 0.05 * far[0], "a leap goes as far as before: %d px from the run, %d from the sprint" % far)
	let_go()
	print("stride: " + ("all well" if bad == 0 else "%d FAILED" % bad)); quit(bad)

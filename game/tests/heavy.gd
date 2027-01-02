extends SceneTree
## Water with weight (0.89), in the pool of Chapter 2.
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok: bad += 1
func frames(n: int) -> void: for i in n: await physics_frame
func sum(w: Node) -> float:
	var s := 0.0
	for v: float in w._high: s += v
	return s


func _go() -> void:
	change_scene_to_file("res://scenes/chapter2.tscn")
	for i in 10: await process_frame
	var g := current_scene
	if g.director != null: g.director.queue_free(); g.director = null
	g.busy = false; g.traveller.held = false; g._title_up = false
	g.small.process_mode = Node.PROCESS_MODE_DISABLED          # fish that leap and a kingfisher that dives make waves of their own
	var she: CharacterBody2D = g.traveller
	var pool: Node2D = null
	she.place(Vector2(1330.0, g.on_land(1330.0) - 4)); g.settle_camera(); await frames(20)
	for w: Node2D in get_nodes_in_group(&"water"): if w.holds(Vector2(1900, w.global_position.y + 120)) and (pool == null or w.global_position.y < pool.global_position.y): pool = w
	check(pool != null, "a pool")
	if pool == null: quit(1); return
	var x := 1900.0
	var of := func(at: float) -> float: return pool._high[int(at / 20.0) - pool._from]
	pool.splash(x, 1.0)
	await frames(7)
	check(of.call(x) < -12.0 and maxf(of.call(x - 90.0), of.call(x + 90.0)) > 4.0, "where something falls it goes down %d px, and beside it it comes up %d" % [-of.call(x), maxf(of.call(x - 90.0), of.call(x + 90.0))])
	check(absf(sum(pool)) < 60.0, "and no water is lost: %d" % sum(pool))
	var reach := 0.0
	var back := 0.0
	for i in 90:
		await physics_frame
		reach = maxf(reach, absf(of.call(x + 380.0))); back = maxf(back, of.call(x))
	check(reach > 2.0, "a wave arrives 380 px away: %.1f px" % reach)
	check(back > 4.0, "the hollow closes and rises: %.1f px" % back)
	var most := 0.0
	for i in 60 * 14: await physics_frame
	for v: float in pool._high: most = maxf(most, absf(v))
	check(most < 1.5, "after a while it lies still again: %.2f px" % most)
	# ---- she falls in
	she.place(Vector2(1900.0, pool.surface() - 420.0)); she.velocity = Vector2.ZERO
	var deepest := 0.0
	var up := -1
	var high := 0.0
	for i in 300:
		await physics_frame
		var d: float = she.position.y - pool.surface()
		deepest = maxf(deepest, d)
		for v: float in pool._high: high = maxf(high, absf(v))
		if up < 0 and deepest > 180.0 and d < 145.0: up = i
	if deepest < 100.0: print("   she is at ", she.position, " surface ", pool.surface(), " floor ", she.is_on_floor(), " held ", she.held, " busy ", g.busy)
	check(deepest > 190.0 and deepest < 420.0, "she goes down %d px" % deepest)
	check(up > 0 and up < 190, "and the water bears her up again in %.1f s" % (up / 60.0))
	check(high > 20.0, "it feels her: %d px" % high)
	# ---- and answers her at once
	Input.action_press(&"move_right"); await frames(14)
	check(she.velocity.x > 150.0, "swimming she is under way in a quarter of a second: %d px/s" % she.velocity.x)
	await frames(40)
	check(she.velocity.x > 310.0, "and as fast as ever: %d" % she.velocity.x)
	Input.action_release(&"move_right"); await frames(18)
	check(she.velocity.x > 90.0, "she glides on: %d" % she.velocity.x)
	# ---- the cost
	var t := Time.get_ticks_usec()
	for i in 300: pool._step(1.0 / 60.0)
	var ms := (Time.get_ticks_usec() - t) / 300000.0
	check(ms < 0.6, "one step of it takes %.3f ms here" % ms)
	print("heavy: " + ("all well" if bad == 0 else "%d FAILED" % bad)); quit(bad)

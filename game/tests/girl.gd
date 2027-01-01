extends SceneTree
## How she is made and how she moves (0.87): skins that do not tear, cloth that opens and closes without a jump, three weathers, and what it costs.
const STEP := 1.0 / 60.0
var bad := 0
func _init() -> void: _go.call_deferred()
func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if not ok: bad += 1


func girl() -> Node2D:
	var p: Node2D = load("res://src/puppet.gd").new()
	root.add_child(p)
	p.reset_cloth()
	return p


func run(p: Node2D, v: Vector2, seconds: float, ground := true, action := &"", facing := 1.0, each := Callable()) -> void:
	for i in roundi(seconds / STEP):
		p.position += v * STEP
		p.advance(STEP, v, ground, facing, signf(v.x), action)
		if each.is_valid(): each.call()


## The longest edge of a net against what it was painted as: above 2 it is torn, far below it is crushed.
func stretch(piece: Node, off := 1) -> float:
	var most := 0.0
	var n: int = piece.cols + 1
	for i in piece.pts.size() - n:
		var was: float = piece.rest[i].distance_to(piece.rest[i + n])
		most = maxf(most, piece.pts[i].distance_to(piece.pts[i + n]) / maxf(1.0, was))
	return most


func _go() -> void:
	var p := girl()
	var worst := {}
	var gap := [0.0]
	var look := func() -> void:
		for n: String in ["arm_near_fill", "arm_far_fill", "leg_near_fill", "leg_far_fill", "torso_fill", "skirt_fill"]: worst[n] = maxf(worst.get(n, 0.0), stretch(p.get_node(NodePath(n))))
		# hands stay at the end of her arms, feet at the end of her legs
		for t: String in ["near", "far"]:
			for k: Array in [["arm_", "hand_", 120.0, 424.0, Vector2(120, 60)], ["leg_", "foot_", 120.0, 628.0, Vector2(642, 1424) if t == "near" else Vector2(688, 1424)]]:
				var limb: Node = p.get_node(NodePath(k[0] + t + "_fill"))
				var end: Node2D = p.get_node(NodePath(k[1] + t + "_fill"))
				var best := INF
				var joint: Vector2 = end.transform * (k[4] as Vector2)
				for i in limb.pts.size(): best = minf(best, limb.pts[i].distance_to(joint))
				gap[0] = maxf(gap[0], best / 6.0)
	run(p, Vector2.ZERO, 0.6, true, &"", 1.0, look)
	run(p, Vector2(430, 0), 1.6, true, &"", 1.0, look)
	p.strike(0); run(p, Vector2.ZERO, 0.5, true, &"", 1.0, look)
	p.strike(2); run(p, Vector2.ZERO, 0.6, true, &"", 1.0, look)
	for i in 50: run(p, Vector2(330, -1100.0 + 60.0 * i), STEP, false, &"", 1.0, look)
	p.land(900.0); run(p, Vector2.ZERO, 0.7, true, &"", 1.0, look)
	run(p, Vector2(0, -140), 0.8, false, &"climb", 1.0, look)
	for k: String in worst: check(worst[k] < 2.0, "%s never tears: stretched %.2f at most" % [k, worst[k]])
	check(gap[0] < 5.0, "no gap at wrist or ankle: %.1f px" % gap[0])
	# ---- the scarf opens, step by step, and closes again
	p.free(); p = girl()
	run(p, Vector2(300, -500), 0.3, false)
	var sail: Node = p._sail_skins[1]
	var was := [PackedVector2Array()]
	var jump := [0.0]
	var open := []
	var fists := [PackedVector2Array()]
	var hop := [0.0]
	var far := func() -> void:
		var at := PackedVector2Array([p._fists[0] / 6.0, p._fists[1] / 6.0])
		if not fists[0].is_empty(): for i in 2: hop[0] = maxf(hop[0], at[i].distance_to(fists[0][i]))
		fists[0] = at
		var now: PackedVector2Array = p.global_transform * sail.pts
		if not was[0].is_empty(): for i in now.size(): jump[0] = maxf(jump[0], now[i].distance_to(was[0][i]))
		was[0] = now if sail.visible else PackedVector2Array()
		open.append(p._unfurl)
	run(p, Vector2(430, 130), 1.5, false, &"glide", 1.0, far)
	var wide: Vector2 = Vector2(INF, -INF)
	for q: Vector2 in was[0]: wide = Vector2(minf(wide.x, q.x), maxf(wide.y, q.x))
	check(open[2] < 0.2 and open[12] > 0.3 and open[12] < 0.8 and open[40] == 1.0, "it unfolds: %.2f, %.2f, %.2f" % [open[2], open[12], open[40]])
	check(wide.y - wide.x > 190.0, "and stands wide above her: %d px" % (wide.y - wide.x))
	var hands: bool = true
	for h in 2:
		var near := INF
		for q: Vector2 in sail.pts: near = minf(near, q.distance_to(p._fists[h] - p.FOOT))
		hands = hands and near < 90.0
	check(hands and p._fists[0].y < p._joints[&"head"].y - 120.0, "both hands hold it, high above her head")
	var breathes := 0.0
	var tail := PackedFloat32Array()
	for i in 90: run(p, Vector2(430, 130), STEP, false, &"glide"); tail.append(sail.pts[18 + 19 * 2].y)
	for y in tail: breathes = maxf(breathes, absf(y - tail[0]))
	check(breathes > 40.0, "its tail never stands still: %d px of the drawing" % breathes)
	was[0] = PackedVector2Array()
	p.land(500.0)
	run(p, Vector2(200, 0), 0.5, true, &"", 1.0, far)
	check(not sail.visible and p._ribbons.scarf[1].visible, "on the ground it is her scarf again")
	check(jump[0] < 62.0, "and it never jumps: %.0f px in a picture at most" % jump[0])
	check(hop[0] < 40.0, "nor do her hands: %.0f px" % hop[0])
	# ---- three weathers
	var puts := {}
	for w: Array in [["calm", 0.05], ["breeze", 0.25], ["strong", 1.0]]:
		p.free(); p = girl()
		p.wind = w[1]; p.breeze = w[1]
		run(p, Vector2.ZERO, 2.5)
		var scarf: PackedVector2Array = p._scarf_chain.pts
		puts[w[0]] = scarf[-1].x - scarf[0].x
	check(puts.strong - puts.calm > 90.0 and puts.breeze > puts.calm + 10.0, "a wind from behind takes her scarf along, more and more: %d, %d, %d px" % [puts.calm, puts.breeze, puts.strong])
	# ---- her bun nods, and comes to rest
	p.free(); p = girl()
	run(p, Vector2(430, 0), 0.6)
	var nods := [0.0]
	p.land(800.0)
	run(p, Vector2.ZERO, 0.4, true, &"", 1.0, func() -> void: nods[0] = maxf(nods[0], absf(p._bun.x)))
	run(p, Vector2.ZERO, 3.0)
	check(nods[0] > 0.02 and nods[0] < 0.6 and absf(p._bun.x) < 0.06 and p.has_node(^"bun_fill"), "her bun nods after a stop and comes to rest: %.2f, %.2f" % [nods[0], absf(p._bun.x)])
	p.free()
	var air: RefCounted = load("res://src/air_of.gd").new()
	var mean := {}
	for w: StringName in [&"calm", &"breeze", &"strong"]:
		air.becomes(w)
		var sum := 0.0
		var step := 0.0
		var last: float = air.level
		for i in 60 * 120: air.frame(STEP, Vector2.ZERO, 1.0, []); sum += air.level; step = maxf(step, absf(air.level - last)); last = air.level
		mean[w] = sum / 7200.0
		check(step < 0.02, "%s: %.2f, and it comes slowly" % [w, mean[w]])
	check(mean[&"calm"] < 0.35 and mean[&"strong"] > mean[&"breeze"] + 0.2 and mean[&"breeze"] > mean[&"calm"] + 0.15, "three weathers that differ")
	# ---- what it costs
	p = girl()
	for a: Array in [["running", Vector2(430, 0), true, &""], ["gliding", Vector2(430, 130), false, &"glide"]]:
		run(p, a[1], 0.5, a[2], a[3])
		var t := Time.get_ticks_usec()
		run(p, a[1], 4.0, a[2], a[3])
		var ms := (Time.get_ticks_usec() - t) / 240.0 / 1000.0
		check(ms < 3.0, "%s, her whole body takes %.2f ms of a picture here" % [a[0], ms])
	print("girl: " + ("all well" if bad == 0 else "%d FAILED" % bad)); quit(bad)

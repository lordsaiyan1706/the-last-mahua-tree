extends SceneTree
## Hanging from a root and from a bamboo: is it a body with weight? Gravity does the work, speed is greatest at the bottom and nothing at the top, letting go keeps it,
## her hands never leave the root, and nothing can press her into rock.
##   godot --headless --fixed-fps 60 --path game --script res://tests/swing.gd

var failed := 0
var g
var she


func _init() -> void: _go.call_deferred()


func check(ok: bool, what: String) -> void:
	if not ok: failed += 1
	print("ok   " if ok else "FAIL ", what)


func still() -> void: for k: StringName in [&"move_left", &"move_right", &"move_up", &"jump"]: Input.action_release(k)


func hand(near: bool) -> Vector2:
	for s: Dictionary in she.puppet._sprites:
		if s.layer == "fill" and not s.stowed and s.name == (&"forearm_near" if near else &"forearm_far"):
			return (s.node as Sprite2D).global_transform * (((Vector2(836, 848) if near else Vector2(738, 966)) - s.at) / s.scale)
	return Vector2.INF


func beside(rope, p: Vector2) -> float:
	var best := INF
	var l: PackedVector2Array = rope._line.points
	for i in l.size() - 1: best = minf(best, (rope.global_position + Geometry2D.get_closest_point_to_segment(p - rope.global_position, l[i], l[i + 1])).distance_to(p))
	return best


func hang(rope, angle: float, turn := 0.0) -> void:
	still()
	she.place(rope.global_position + Vector2(0, 620))
	rope.angle = angle
	rope.turn = 0.0
	she.position = rope.at(rope.length * 0.9) + Vector2(0, 180)
	she.velocity = Vector2.ZERO
	she._regrab = 0.0
	she.take_rope(rope)
	rope.turn = turn


func _go() -> void:
	seed(3)
	change_scene_to_file("res://scenes/chapter3.tscn")
	for i in 20: await physics_frame
	g = current_scene
	she = g.traveller
	g.light_index = 1
	g._title_up = false
	var ropes: Array = g.get_node(^"Swings").get_children().filter(func(n: Node) -> bool: return n.has_method(&"drive"))
	var rope = ropes[1]
	# ---- left alone: gravity, and a little air
	hang(rope, -0.9)
	var fastest := 0.0
	var where := 9.0
	var tops: Array[float] = []
	var ends: Array[float] = []
	var before: float = rope.turn
	var worst := 0.0
	var speeds := {}
	for i in 60 * 9:
		await physics_frame
		if absf(rope.turn) > fastest: fastest = absf(rope.turn); where = rope.angle
		if before * rope.turn < 0.0: tops.append(absf(rope.angle)); ends.append(absf(rope.speed().length()))
		before = rope.turn
		speeds[roundi(absf(rope.angle) * 10.0)] = maxf(speeds.get(roundi(absf(rope.angle) * 10.0), 0.0), rope.speed().length())
		if i > 20: worst = maxf(worst, maxf(beside(rope, hand(true)), beside(rope, hand(false))))
	check(absf(where) < 0.06, "fastest at the lowest point: %.0f px/s at %.2f" % [fastest * rope.reach(), where])
	check(ends.max() < 30.0, "at the top she stands still for a moment: %.0f px/s at most" % ends.max())
	check(tops.size() > 4 and tops[0] > tops[2] and tops[2] > tops[4] and tops[4] > tops[0] * 0.45, "it dies away slowly: %s" % [tops.slice(0, 6).map(func(t: float) -> float: return snappedf(t, 0.01))])
	check(speeds[0] > speeds[4] and speeds[4] > speeds[7], "faster going down, slower going up: %d, %d, %d px/s at 0, 0.4 and 0.7" % [speeds[0], speeds[4], speeds[7]])
	check(worst < 4.0, "both fists on the root all the time: never further than %.1f px" % worst)
	# ---- longer roots swing slower
	var took: Array = []
	for long_: float in [330.0, 450.0, 620.0]:
		rope.length = long_
		hang(rope, -0.5)
		var t := 0
		var crossed := 0
		var was: float = rope.angle
		var from := 0
		while crossed < 3 and t < 900:
			await physics_frame
			t += 1
			if was * rope.angle < 0.0: crossed += 1; from = t if crossed == 1 else from
			was = rope.angle
		took.append(snappedf((t - from) / 60.0, 0.01))
	check(took[0] < took[1] and took[1] < took[2], "a longer root takes longer: %s s there and back" % [took])
	rope.length = 450.0
	# ---- from hanging still she can work herself up, but gravity has the last word
	hang(rope, 0.0)
	Input.action_press(&"move_right")
	for i in 240: await physics_frame
	var leaning: float = 0.0
	for i in 150: await physics_frame; leaning = maxf(leaning, absf(rope.angle))
	check(leaning < 0.80, "holding one way does not hold her up: %.2f at most" % leaning)
	still()
	hang(rope, 0.0)
	var high := 0.0
	var reached := 0
	for i in 60 * 14:
		Input.action_release(&"move_left" if rope.turn >= 0.0 else &"move_right")
		Input.action_press(&"move_right" if rope.turn >= 0.0 else &"move_left")
		await physics_frame
		high = maxf(high, absf(rope.angle))
		if reached == 0 and high > 0.7: reached = i
	check(reached > 60 and reached < 60 * 6 and high < 1.22, "leaning with the swing she comes to 0.7 in %.1f s and never over %.2f" % [reached / 60.0, high])
	# ---- letting go
	for way: float in [1.0, -1.0]:
		hang(rope, -0.8 * way, 0.0)
		while rope.angle * way < 0.45: await physics_frame
		var had: Vector2 = rope.speed()
		Input.action_press(&"jump")
		await physics_frame
		await physics_frame
		Input.action_release(&"jump")
		var got: Vector2 = she.velocity
		check(she.rope == null and absf(got.x - had.x) < 60.0 and got.y < had.y, "let go to the %s: along the arc %s, then %s" % ["right" if way > 0.0 else "left", had.round(), got.round()])
		check(got.x * had.x > 0.0 and signf(she.facing) == signf(had.x), "and she looks where she flies")
		for i in 40: await physics_frame
		check(absf(she.puppet.rotation) < 0.12, "and has righted herself: %.2f" % she.puppet.rotation)
	# ---- into rock, on purpose
	var first = ropes[0]
	var deep := 0
	for round_ in 3:
		hang(first, -0.7, -2.6)
		first.global_position.x = 2790.0                                     # nearer to the wall than any root in the game
		for i in 200:
			Input.action_press(&"move_left")
			await physics_frame
			if she._in_rock(she.position): deep += 1
		Input.action_press(&"jump"); await physics_frame; await physics_frame; Input.action_release(&"jump")
		for i in 60: await physics_frame; deep += 1 if she._in_rock(she.position) else 0
	first.global_position.x = 2960.0
	check(deep == 0, "swinging against a cliff never puts her into it (%d frames)" % deep)
	still()
	var cane = g.get_node(^"Swings").get_children().filter(func(n: Node) -> bool: return n.has_method(&"bow"))[0]
	deep = 0
	for wait_: int in [26, 40, 70, 160]:
		she.place(Vector2(cane.global_position.x, cane.global_position.y - 12.0))
		for i in 10: await physics_frame
		she.facing = -1.0
		she.take_bend(cane)
		for i in wait_:
			Input.action_press(&"move_left")
			await physics_frame
			if she._in_rock(she.position): deep += 1
		Input.action_press(&"jump"); await physics_frame; await physics_frame; Input.action_release(&"jump")
		for i in 90: await physics_frame; deep += 1 if she._in_rock(she.position) else 0
	check(deep == 0, "the bamboo bowed against the cliff never puts her into it (%d frames)" % deep)
	still()
	she.place(Vector2(2230, 800))                                            # deep in the rock under the second light: as in the lead's picture
	var out := 0
	while she._in_rock(she.position) and out < 60: await physics_frame; out += 1
	check(out < 20 and not she._in_rock(she.position), "whatever puts her into rock, she is out again after %d frames" % out)
	# ---- the bamboo
	she.place(Vector2(cane.global_position.x, cane.global_position.y - 12.0))
	for i in 60: await physics_frame
	she.facing = 1.0
	she.take_bend(cane)
	var bows: Array = []
	worst = 0.0
	for i in 150:
		await physics_frame
		bows.append(-cane.lean())
		if i > 40: worst = maxf(worst, maxf(beside(cane, hand(true)), beside(cane, hand(false))))
	check(bows[22] < 0.25 and bows[52] > 0.80, "it bows under her, not at once: %.2f after 0.4 s, %.2f after 0.9 s" % [bows[22], bows[52]])
	check(bows.max() > bows[-1] + 0.03 and absf(bows[-1] - 0.92) < 0.05, "a little too far, and back: %.2f, then %.2f" % [bows.max(), bows[-1]])
	check(worst < 9.0, "her fists stay on it: %.1f px" % worst)
	Input.action_press(&"jump"); await physics_frame; await physics_frame; Input.action_release(&"jump")
	for i in 8: await physics_frame
	Input.action_press(&"jump"); await physics_frame; await physics_frame; Input.action_release(&"jump")          # a hasty second press takes nothing from it
	check(she.bend == null and she.velocity.y < -1300.0 and she.velocity.x > 600.0, "it throws her: %s" % she.velocity.round())
	var swings := 0
	var was_: float = cane.lean()
	var most := 0.0
	for i in 200:
		await physics_frame
		if was_ * cane.lean() < 0.0: swings += 1
		was_ = cane.lean()
		most = maxf(most, cane.lean())
	check(swings >= 4 and most > 0.3, "and goes on swaying: through the middle %d times" % swings)
	print("SWING FAILED %d" % failed if failed > 0 else "swing ok")
	quit(1 if failed > 0 else 0)

extends Node2D
## Lays out every movement as a strip of frames, and measures it.
##   xvfb-run -a godot --path game --resolution 1920x1560 res://tests/motion.tscn -- --sheet=/tmp/motion.png
##   godot --headless --path game res://tests/motion.tscn          (numbers only)

const STEP := 1.0 / 60.0
const COLUMNS := 8
var failed := 0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("17302e"))
	_measure()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sheet="):
			await _sheet(arg.get_slice("=", 1))
	print("FAILED %d" % failed if failed > 0 else "motion ok")
	get_tree().quit(1 if failed > 0 else 0)


func _check(what: String, value: float, limit: float) -> void:
	var good := value <= limit
	if not good: failed += 1
	print("%s  %-46s %.2f  (limit %.2f)" % ["ok  " if good else "FAIL", what, value, limit])


func _puppet(at: Vector2) -> TravellerPuppet:
	var p := TravellerPuppet.new()
	p.position = at
	add_child(p)
	return p


func _run(p: TravellerPuppet, v: Vector2, seconds: float, grounded := true, action := &"", facing := 1.0, wish := 0.0) -> void:
	for i in roundi(seconds / STEP):
		p.position += v * STEP
		p.advance(STEP, v, grounded, facing, wish, action)


func _measure() -> void:
	for speed: float in [60.0, 130.0, 260.0, 430.0]:
		for facing: float in [1.0, -1.0]:
			var p := _puppet(Vector2.ZERO)
			_run(p, Vector2(speed * facing, 0.0), 1.0, true, &"", facing)
			var worst := 0.0
			var float_up := 0.0
			var planted := [Vector2.INF, Vector2.INF]
			for i in 240:
				_run(p, Vector2(speed * facing, 0.0), STEP, true, &"", facing)
				for f in 2:
					var here := p.foot_world[f]
					# the contact point moves from heel to ball when the foot rolls: compare only while it is the same point
					if p.foot_contact[f]:
						if planted[f] != Vector2.INF and absf(here.x - planted[f].x) < 10.0: worst = maxf(worst, absf(here.x - planted[f].x))
						float_up = maxf(float_up, absf(here.y))
						planted[f] = here
					else: planted[f] = Vector2.INF
			_check("foot slip per frame, %d px/s %s" % [speed, "right" if facing > 0 else "left"], worst, 0.6)
			_check("planted foot above or below ground, %d px/s" % speed, float_up, 2.0)
			p.free()
	_turning()
	# nothing may jump between two frames when states change
	var q := _puppet(Vector2.ZERO)
	var last := {}
	var worst_jump := 0.0
	var where := ""
	var run_x := 0.0
	var plan := [[0.6, 0.0, 0.0, true, &""], [0.6, 430.0, 0.0, true, &""], [0.80, 430.0, -1190.0, false, &""], [0.4, 430.0, 0.0, true, &""], [0.5, 0.0, 0.0, true, &""], [0.6, 0.0, 0.0, true, &"interact"], [0.4, 0.0, 0.0, true, &""], [0.6, 0.0, -110.0, false, &"climb"], [0.4, 0.0, 0.0, true, &""]]
	for s: Array in plan:
		var flying: bool = not s[3] and s[4] == &""
		for i in roundi(s[0] / STEP):
			# a real jump: gravity turns the speed round; and she needs time to reach running speed
			var vy: float = s[2] + (2834.0 * i * STEP if flying else 0.0)
			run_x = move_toward(run_x, s[1], 2300.0 * STEP)
			_run(q, Vector2(run_x, vy), STEP, s[3], s[4])
			if flying and i == roundi(s[0] / STEP) - 1: q.land(vy)
			for child in q.get_children():
				if child.visible and not ["staff", "sail", "scarf", "braid", "belt"].any(func(k: String) -> bool: return String(child.name).begins_with(k)):          # what is cloth, hair or wood goes its own way
					var c := _middle(child)
					if last.has(child.name) and last[child.name].distance_to(c) > worst_jump:
						worst_jump = last[child.name].distance_to(c)
						where = "%s in %s %s" % [child.name, s[4], s[1]]
					last[child.name] = c
	_check("largest part movement in one frame, px (%s)" % where, worst_jump, 42.0)          # her hand, as she throws it up to leap
	q.free()


## She turns through all her sides, her size does not change, the staff stays in her right hand, and nothing jumps (docs/characters/TURNING.md).
func _turning() -> void:
	for what: Array in [["standing", 0.0, true], ["running", 430.0, true], ["in the air", 260.0, false]]:
		for from: float in [1.0, -1.0]:
			var p := _puppet(Vector2.ZERO)
			var to := -from
			_run(p, Vector2(what[1] * from, 0.0), 0.8, true, &"", from)
			var last := {}
			var jump := 0.0
			var heads: Array[int] = []
			var led := 0.0
			var trailed := 0.0
			var past := 0.0
			var high := Vector2(INF, 0.0)
			var frames := 0
			for i in 60:
				var v: float = move_toward(what[1] * from, what[1] * to, i * 60.0)
				_run(p, Vector2(v, -200.0 if not what[2] else 0.0), STEP, what[2], &"", to, to)
				if heads.is_empty() or heads[-1] != p._seen[&"head"]: heads.append(p._seen[&"head"])
				led = maxf(led, absf(p._yaw[0].x - p._yaw[2].x))
				trailed = maxf(trailed, absf(p._yaw[1].x - p._trail.x))
				past = maxf(past, (p._trail.x - p._yaw[1].x) * (1.0 if to < 0.0 else -1.0))
				if absf(p._yaw[1].x - (0.0 if to > 0.0 else 180.0)) > 32.0: frames = i + 1
				var top := (p.get_node(^"head_fill") as Node2D).get_transform()
				high = Vector2(minf(high.x, top.y.length()), maxf(high.y, top.y.length()))
				for n: String in ["arm_near_fill", "arm_far_fill", "leg_near_fill", "leg_far_fill", "head_fill", "torso_fill", "skirt_fill", "staff_fill"]:
					var c := _middle(p.get_node(NodePath(n)))
					if last.has(n): jump = maxf(jump, last[n].distance_to(c))
					last[n] = c
			var name_of := "%s, to the %s" % [what[0], "right" if to > 0.0 else "left"]
			_check("turn %s: through her face, %s" % [name_of, heads], _in_order(heads), 0.0)
			_check("turn %s: frames until her chest is there" % name_of, frames, 34.0)
			_check("turn %s: the most a part moves in a frame, px" % name_of, jump, 34.0)
			_check("turn %s: her head stays as large, %%" % name_of, (high.y / high.x - 1.0) * 100.0, 0.1)
			_check("turn %s: her head goes before her hips, but not far: %d degrees (25 to 70)" % [name_of, led], maxf(25.0 - led, led - 70.0), 0.0)
			_check("turn %s: her shawl comes round after her, by degrees %d (at least 35)" % [name_of, trailed], 35.0 - trailed, 0.0)
			_check("turn %s: and swings past, by degrees %d (3 to 60)" % [name_of, past], maxf(3.0 - past, past - 60.0), 0.0)
			var at := {&"hand": (p._fists[0] - TravellerPuppet.FOOT) * TravellerPuppet.UNIT}
			for s: Dictionary in p._sprites: if s.layer == "fill" and not s.stowed and s.name == &"staff": at[s.name] = (s.node as Node2D).transform * TravellerPuppet.GRIP * TravellerPuppet.UNIT
			_check("turn %s: the staff is in her right hand, px" % name_of, at[&"staff"].distance_to(at[&"hand"]), 2.5)          # it slides a little through her fist
			p.free()
	# standing, her feet step round one after the other: never both in the air, neither slides
	for from: float in [1.0, -1.0]:
		var p := _puppet(Vector2.ZERO)
		_run(p, Vector2.ZERO, 0.6, true, &"", from)
		var both := 0
		var steps := [0, 0]
		var slid := 0.0
		var was := [p.foot_world[0], p.foot_world[1]]
		var stood := [true, true]
		for i in 60:
			_run(p, Vector2.ZERO, STEP, true, &"", -from)
			var up := [p._foot_step[0] < 1.0, p._foot_step[1] < 1.0]
			if up[0] and up[1] and minf(sin(PI * p._foot_step[0]), sin(PI * p._foot_step[1])) > 0.75: both += 1
			for f in 2:
				if up[f] and stood[f]: steps[f] += 1
				if not up[f] and stood[f]: slid = maxf(slid, absf(p.foot_world[f].x - was[f].x))
				was[f] = p.foot_world[f]
				stood[f] = not up[f]
		_check("turning on the spot: steps %s (each foot once or twice)" % [steps], 0.0 if steps.min() >= 1 and steps.max() <= 3 else 1.0, 0.0)
		_check("and never both feet high", both, 0.0)
		_check("and a standing foot does not slide, px in a frame", slid, 0.7)
		p.free()
	# a fall: she sees the ground, gives way, and is up again; her shawl feels it
	for speed: float in [0.0, 430.0]:
		var p := _puppet(Vector2(0, -420))
		p.ground_height = func(_x: float) -> float: return 0.0
		p.reset_cloth()
		var v := 0.0
		var ready_ := 0.0
		var head := 0.0
		var low := 0.0
		var tail := 0.0
		for i in 200:
			if p.position.y < 0.0:
				v += 4390.0 * STEP
				p.position.y = minf(0.0, p.position.y + v * STEP)
				ready_ = maxf(ready_, p._brace)
				if p.position.y >= 0.0: p.land(v); v = 0.0; head = 1.0
			elif head > 0.0:
				low = maxf(low, p._pose[TravellerPuppet.DROP] + p._knees.x)
				tail = maxf(tail, p._whip)
			p.position.x += speed * STEP
			p.advance(STEP, Vector2(speed, v), p.position.y >= 0.0, 1.0, 1.0 if speed > 0.0 else 0.0)
		_check("a fall at %d px/s: she is ready for the ground (%.2f of 1)" % [speed, ready_], 0.6 - ready_, 0.0)
		_check("a fall at %d px/s: she gives way (%d px of the drawing), and it runs through her shawl (%.1f)" % [speed, low, tail], maxf(110.0 - low, 0.5 - tail), 0.0)
		_check("a fall at %d px/s: and she is up again" % speed, absf(p._knees.x), 4.0)
		p.free()
	for glance: float in [-90.0, -45.0, 45.0, 90.0]:
		for way: float in [1.0, -1.0]:
			var p := _puppet(Vector2.ZERO)
			p.glance = glance
			_run(p, Vector2.ZERO, 2.0, true, &"", way)
			_check("looking %d, facing %d: the painting for it (%d, %d)" % [glance, way, p._seen[&"head"], p._seen[&"torso"]], absf(p._seen[&"torso"] - glance), 1.0)
			p.glance = NAN
			_run(p, Vector2(430.0 * way, 0.0), 0.6, true, &"", way, way)
			_check("and running she is seen from the side again", absf(p._seen[&"torso"]) + absf(p._seen[&"head"]), 0.0)
			p.free()

	# in a scene her face is seen, whatever she feels or does, and the staff does not stand before it
	for feel: StringName in [&"", &"wonder", &"tired", &"afraid", &"joyful", &"cold"]:
		for action: StringName in [&"", &"interact"]:
			for way: float in [1.0, -1.0]:
				var p := _puppet(Vector2.ZERO)
				p.on_stage = true
				p.feeling = feel
				var away := 0.0
				var out := 0.0
				var clear := INF
				for i in int(14.0 / STEP):
					p.advance(STEP, Vector2.ZERO, true, way, 0.0, action)
					if i * STEP < 1.2: continue                              # she has arrived in it
					away = minf(away, float(p._seen[&"head"]))
					out = maxf(out, float(p._seen[&"head"]))
					clear = minf(clear, _staff_clear(p, way))
				_check("scene, %s%s, %d: from the side to half towards us (%d to %d)" % [feel if feel != &"" else &"calm", " reaching" if action != &"" else "", way, away, out], maxf(-away, out - 60.0), 0.0)
				_check("and the staff is clear of the middle of her face, %d px of the drawing" % clear, 190.0 - clear, 0.0)
				p.free()


## The middle of a piece of her, where it is drawn now.
func _middle(piece: Node) -> Vector2:
	var sum := Vector2.ZERO
	for q: Vector2 in piece.pts: sum += q
	return (piece as Node2D).transform * (sum / piece.pts.size()) * TravellerPuppet.UNIT


## How far before the middle of her head the staff passes, at that height.
func _staff_clear(p: TravellerPuppet, way: float) -> float:
	var staff := Transform2D()
	var head := Vector2.ZERO
	for s: Dictionary in p._sprites:
		if s.layer != "fill" or s.stowed: continue
		var n := s.node as Node2D
		if s.name == &"staff": staff = n.transform
		elif s.name == &"head": head = _middle(n) / TravellerPuppet.UNIT
	var a := staff * TravellerPuppet.TIP
	var b := staff * TravellerPuppet.GRIP
	return (a.lerp(b, (head.y - a.y) / (b.y - a.y)).x - head.x) * way


## The paintings of her head follow one another round, none far from the last, through the front.
func _in_order(heads: Array[int]) -> float:
	var worst := 0
	for i in range(1, heads.size()): worst = maxi(worst, absi(heads[i] - heads[i - 1]))
	return 0.0 if heads.has(90) or heads.has(75) and worst <= 30 else 1.0


func _label(text: String, y: float) -> void:
	var l := Label.new()
	l.text = text
	l.position = Vector2(12, y)
	l.add_theme_font_size_override(&"font_size", 22)
	add_child(l)


func _sheet(path: String) -> void:
	var rows := [["walk", 130.0], ["run", 430.0], ["jump", 430.0], ["climb", 0.0], ["idle, interact", 0.0]]
	for r in rows.size():
		var ground := 290.0 + r * 305.0
		_label(rows[r][0], ground - 270.0)
		var line := Line2D.new()
		line.points = [Vector2(0, ground), Vector2(1920, ground)]
		line.width = 2.0
		line.default_color = Color("8a6a34")
		if r != 3: add_child(line)
		for c in COLUMNS:
			var at := Vector2(130.0 + c * 236.0, ground)
			var speed: float = rows[r][1]
			var p: TravellerPuppet
			match r:
				0, 1:
					var cycle := p_cycle(speed)
					var seconds := roundf(((ceilf(speed * 1.5 / cycle) + float(c) / COLUMNS) * cycle / speed) / STEP) * STEP
					p = _puppet(at - Vector2(speed * seconds, 0.0))
					p.reset_cloth()
					_run(p, Vector2(speed, 0.0), seconds)
				2:
					var gravity := 2.0 * 250.0 / (0.42 * 0.42)
					var t := roundf(c * 0.115 / STEP) * STEP
					var path_x := speed * (1.0 + t)
					p = _puppet(at - Vector2(path_x, 0.0))
					p.reset_cloth()
					_run(p, Vector2(speed, 0.0), 1.0)
					var vy := -2.0 * 250.0 / 0.42
					var y := 0.0
					var up := true
					for i in roundi(t / STEP):
						if y >= 0.0 and i > 0 and up: up = false; p.land(vy); vy = 0.0; y = 0.0
						if up: y += vy * STEP
						p.position = Vector2(p.position.x + speed * STEP, at.y + minf(0.0, y) * 0.28)
						p.advance(STEP, Vector2(speed, vy if up else 0.0), not up, 1.0)
						if up: vy += gravity * (1.55 if vy > 0.0 else 1.0) * STEP
				3:
					p = _puppet(at + Vector2(0.0, 110.0 * (1.0 + c * 0.077)))
					p.reset_cloth()
					_run(p, Vector2(0.0, -110.0), 1.0 + c * 0.077, false, &"climb")
					var vine := Line2D.new()
					vine.points = [at + Vector2(TravellerPuppet.VINE_AHEAD * TravellerPuppet.UNIT, -280.0), at + Vector2(TravellerPuppet.VINE_AHEAD * TravellerPuppet.UNIT, 6.0)]
					vine.width = 5.0
					vine.default_color = Color("5e7e35")
					add_child(vine)
					move_child(vine, 0)
				_:
					p = _puppet(at)
					p.reset_cloth()
					_run(p, Vector2.ZERO, 1.5 + c)
					if c > 2: _run(p, Vector2.ZERO, (c - 2) * 0.14, true, &"interact")
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("sheet ", error_string(Snapshot.save(get_viewport(), path)))


func p_cycle(speed: float) -> float:
	var p := TravellerPuppet.new()
	var l := p._cycle_length(speed)
	p.free()
	return l

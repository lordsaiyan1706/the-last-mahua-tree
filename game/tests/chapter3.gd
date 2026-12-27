extends Node
## Plays Chapter 3 from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/chapter3.tscn

var game: Node2D
var she: Traveller
var log_: Array[String] = []
var time := 0.0


func _physics_process(delta: float) -> void: time += delta


func _ready() -> void:
	# the same luck every time, so a failure can be looked at again; -- --luck=5 tries another
	var luck := 1
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--luck="): luck = arg.get_slice("=", 1).to_int()
	seed(luck)
	game = (load("res://scenes/chapter3.tscn") as PackedScene).instantiate()
	add_child(game)
	she = game.get_node(^"Traveller")
	if "--shoot" in OS.get_cmdline_user_args(): return
	_play()


func frames(n: int) -> void: for i in roundi(n / Engine.time_scale): await get_tree().physics_frame


func check(ok: bool, what: String) -> void:
	log_.append(what)
	print("ok   " if ok else "FAIL ", what, "   (%d, %d) at %.0f s" % [she.position.x, she.position.y, time])
	if ok: return
	print("CHAPTER FAILED")
	get_tree().quit(1)
	set_process(false)
	await get_tree().create_timer(100.0).timeout


## Runs to x, jumping (full height) as she passes each x in jumps. Hops when a step stops her.
func run(to: float, jumps: Array = [], seconds := 14.0) -> void:
	var way := signf(to - she.position.x)
	var act := &"move_right" if way > 0.0 else &"move_left"
	var left := jumps.duplicate()
	var end := time + seconds
	Input.action_press(act)
	while (to - she.position.x) * way > 0.0 and time < end:
		if not left.is_empty() and (she.position.x - float(left[0])) * way >= 0.0 and she.is_on_floor():
			left.pop_front()
			Input.action_press(&"jump")
			await frames(27)
			Input.action_release(&"jump")
		await frames(1)
	Input.action_release(act)
	await frames(12)


## Jumps at from and keeps the scarf open until to.
func glide(from: float, to: float, seconds := 9.0) -> void:
	var end := time + seconds
	Input.action_press(&"move_right")
	while she.position.x < from and time < end: await frames(1)
	Input.action_press(&"jump")
	while she.position.x < to and time < end and not game.busy: await frames(1)
	Input.action_release(&"jump")
	Input.action_release(&"move_right")
	await frames(20)


func climb() -> void:
	Input.action_press(&"move_up")
	var end := time + 9.0
	while not she.climbing and time < end: await frames(1)
	while she.climbing and time < end: await frames(1)
	Input.action_release(&"move_up")
	Input.action_press(&"move_right")
	await frames(24)
	Input.action_release(&"move_right")
	await frames(30)


func touch() -> void:
	Input.action_press(&"interact")
	await frames(3)
	Input.action_release(&"interact")
	await frames(40)
	var end := time + 14.0
	while game.busy and time < end: await frames(1)


## Swims to a point, kicking now and then, until within 40 px (or time runs out).
func swim(to: Vector2, seconds := 12.0, near := 46.0) -> void:
	var end := time + seconds
	while time < end and not game.busy:
		var d := to - (she.position + Vector2(0, -98))
		if d.length() < near: break
		for a: Array in [[&"move_left", d.x < -14.0], [&"move_right", d.x > 14.0], [&"move_up", d.y < -14.0], [&"move_down", d.y > 14.0]]:
			if a[1]: Input.action_press(a[0])
			else: Input.action_release(a[0])
		await frames(1)
	still()


## Fights whatever is near until nothing within reach is left. Turns to face, keeps its distance, strikes, rushes past bark.
func fight(reach := 620.0, seconds := 30.0) -> void:
	var end := time + seconds
	while time < end:
		while game.busy and time < end: await frames(1)
		var foe: Foe = null
		for f in get_tree().get_nodes_in_group(&"foe"):
			if f is Foe and not f.gone and f.heart().distance_to(she.position + Vector2(0, -90)) < reach and (f.kind != &"pike" or she.swimming):
				if foe == null or absf(f.position.x - she.position.x) < absf(foe.position.x - she.position.x): foe = f
		if foe == null: break
		var d := foe.heart() - (she.position + Vector2(0, -98))
		var way := &"move_right" if d.x > 0.0 else &"move_left"
		if she.swimming: await swim(foe.heart(), 0.15, 120.0)
		elif absf(d.x) > 135.0 and (foe.kind == &"husk" or absf(d.x) > 420.0): Input.action_press(way); await frames(3); Input.action_release(way)
		else: Input.action_press(way); await frames(1); Input.action_release(way)
		if d.length() < 190.0 or foe._state == &"leap":
			if foe.guard and foe._state == &"wander" and she.wisdom.has(&"river") and signf(she.position.x - foe.position.x) == foe.facing: await tap(&"dash", 14); continue
			await tap(&"strike", 9)
		await frames(1)
	still()
	await frames(8)


func tap(key: StringName, wait_for: int) -> void:
	Input.action_press(key)
	await frames(2)
	Input.action_release(key)
	await frames(wait_for)


func foes_left(from: float, to: float) -> int: return get_tree().get_nodes_in_group(&"foe").filter(func(f: Node) -> bool: return f is Foe and not f.gone and f.position.x > from and f.position.x < to).size()


func still() -> void: for a: StringName in [&"move_left", &"move_right", &"move_up", &"move_down", &"jump", &"strike"]: Input.action_release(a)


func _steer(x: float) -> void:
	if x > she.position.x + 16.0: Input.action_release(&"move_left"); Input.action_press(&"move_right")
	elif x < she.position.x - 16.0: Input.action_release(&"move_right"); Input.action_press(&"move_left")
	else: Input.action_release(&"move_right"); Input.action_release(&"move_left")


## Takes hold of the bamboo at x, lets it bow, and is thrown right (1) or left (-1). Steers in the air toward to.
func fling(x: float, way: float, to: float, twice := false) -> void:
	await run(x - 24.0 * signf(x - she.position.x))
	var end := time + 6.0
	Input.action_press(&"move_up")
	while she.bend == null and time < end: _steer(x); await frames(1)
	still()
	Input.action_press(&"move_right" if way > 0.0 else &"move_left")
	await frames(52)
	await tap(&"jump", 2)
	flights += 1
	while not she.is_on_floor() and time < end and she.rope == null:
		_steer(to)
		if she._air_jump and she.velocity.y > -60.0 and twice: await tap(&"jump", 1); Input.action_press(&"jump")
		await frames(1)
	still()
	await frames(10)


var flights := 0


## From vine to vine: leans with the swing and lets go near the top of it.
func swing(from: float, land: float) -> void:
	var end := time + 60.0
	Input.action_press(&"move_right")
	while she.position.x < from and time < end: await frames(1)
	Input.action_press(&"jump")
	await frames(26)
	Input.action_release(&"jump")
	var on: Rope = null
	while time < end and not game.busy:
		if she.is_on_floor() and she.position.x > land: break
		if she.rope != null:
			if she.rope != on: on = she.rope; ropes += 1
			if she.rope.turn >= 0.0: Input.action_release(&"move_left"); Input.action_press(&"move_right")
			else: Input.action_release(&"move_right"); Input.action_press(&"move_left")
			if she.rope.angle > 0.62 and she.rope.turn > 0.55: await tap(&"jump", 2); Input.action_release(&"move_left"); Input.action_press(&"move_right")
		elif she.position.x > land + 60.0: Input.action_release(&"jump")
		elif she.velocity.y > 260.0 and she._air_jump: await tap(&"jump", 1); Input.action_press(&"jump")
		await frames(1)
	still()
	await frames(12)


var ropes := 0


## The ride: leaps what lies in the way, strikes what stands.
func ride() -> void:
	var end := time + 40.0
	var edges := [12500.0, 14900.0, 17300.0]
	while time < end and not game.busy and she.mounted and she.position.x < 21300.0:
		var x := she.position.x
		var leap := false
		for e: float in edges: leap = leap or (e - x > 0.0 and e - x < 95.0)
		for h in get_tree().get_nodes_in_group(&"foe"):
			if h.get(&"gone") or h is PaleMoth: continue
			var d: float = (h.call(&"heart") as Vector2).x - x
			if h is Hurdle: leap = leap or (d > 90.0 and d < 270.0)
			elif d > 40.0 and d < 260.0 and she._strike <= 0.0 and she.is_on_floor(): await tap(&"strike", 1)
		if leap and she.is_on_floor(): Input.action_press(&"jump"); await frames(18); Input.action_release(&"jump")
		if game.fade.running: nearest = minf(nearest, x - game.fade.x)
		await frames(1)
	still()
	while (game.busy or she.mounted) and time < end: await frames(1)


var nearest := 1e6


## The Pale Moth. how: "well" strikes as it dives and leaps up at it; "simple" only jumps the dives and hits it when it is down;
## "poor" does not even dodge, it just walks up and hits.
func hunt(how := "well") -> void:
	var m: PaleMoth = game.moth
	var end := time + 170.0
	while not m.gone and time < end:
		if game.busy: deaths += 1; still(); while game.busy and time < end and not m.gone: await frames(1)
		if m.gone: break
		var d := m.position.x - she.position.x
		if she.position.x < 22300.0: _steer(22600.0)
		elif m.open > 0.1 or (how == "poor" and m._state != &"dive"):
			if absf(d) > 130.0: _steer(m.position.x)
			else: Input.action_release(&"move_left"); Input.action_release(&"move_right"); Input.action_press(&"move_right" if d > 0.0 else &"move_left"); await frames(1); still(); await tap(&"strike", 12)
		elif m._state == &"dive" and signf(-d) == m._way and she.is_on_floor():
			if how == "well" and absf(d) < 330.0: Input.action_press(&"move_right" if d > 0.0 else &"move_left"); await frames(1); still(); await tap(&"strike", 6)
			elif how == "simple" and absf(d) < 380.0: still(); Input.action_press(&"jump"); await frames(22); Input.action_release(&"jump"); await frames(2); await tap(&"jump", 8)
			else: still()
		elif how == "well" and m._state in [&"hover", &"ash"] and absf(d) < 160.0 and she.is_on_floor():
			Input.action_press(&"jump"); await frames(20); Input.action_release(&"jump"); await frames(1)
			for i in 2: await tap(&"strike", 10)
		else:
			_steer(m.position.x if how == "well" else 23160.0)
			for s in get_tree().get_nodes_in_group(&"foe"): if (s is Shard or (s is Foe and not s.gone)) and (s.call(&"heart") as Vector2).distance_to(she.position + Vector2(0, -98)) < 190.0: await tap(&"strike", 4); break
		await frames(1)
	still()
	won_at = time
	while game.busy and time < end + 60.0: await frames(1)


var won_at := 0.0
var deaths := 0


func _play() -> void:
	await frames(50)
	if "--gorge" in OS.get_cmdline_user_args():             # reach the gorge in every way a person might
		game._learn_quietly()
		game.light_index = 4
		var bad := 0
		for way: Array in [["does nothing", &"", 0.0], ["jumps far too early", &"jump", 19050.0], ["jumps early", &"jump", 19250.0], ["jumps", &"jump", 19400.0], ["jumps at the edge", &"jump", 19560.0], ["taps wildly", &"tap", 19000.0], ["rushes", &"dash", 19380.0], ["rushes at the edge", &"dash", 19540.0], ["is hurt there", &"hurt", 19430.0], ["is hurt in the air", &"hurt", 19700.0], ["keeps striking", &"strike", 19200.0]]:
			while game.busy or she.mounted: await frames(1)
			game.ridden = false
			game._leaping = false
			game.fade.reset()
			game.get_node(^"Steed").show()
			game.get_node(^"Steed").modulate = Color.WHITE
			game._mount()
			game.fade.reset()
			she.position = Vector2(18800, game.on_land(18800) - 2.0)
			she.velocity.x = 760.0
			var end := time + 12.0
			var done := false
			while she.mounted and time < end:
				if way[1] != &"" and she.position.x > float(way[2]) and (not done or way[1] in [&"tap", &"strike"]):
					done = true
					if way[1] == &"hurt": she.safe = 0.0; she.petals = 4.0; she.hurt(she.position)
					elif way[1] == &"tap": await tap(&"jump", 4)
					else: Input.action_press(way[1]); await frames(20 if way[1] == &"jump" else 2); Input.action_release(way[1])
				await frames(1)
			still()
			while game.busy and time < end + 6.0: await frames(1)
			var over: bool = game.ridden and she.position.x > 21000.0
			if not over: bad += 1
			print("ok   " if over else "FAIL ", "over the gorge when she ", way[0], "   (%d, %d)" % [she.position.x, she.position.y])
			await frames(200)
		print("gorge ok" if bad == 0 else "GORGE FAILED %d" % bad)
		get_tree().quit(bad)
		return
	if "--swing" in OS.get_cmdline_user_args():
		game._learn_quietly()
		game.light_index = 1
		she.place(Vector2(2300, 460))
		game.settle_camera()
		await swing(2585.0, 4480.0)
		await frames(30)
		await check(she.position.x > 4300.0 and not game.busy, "swung across on the vines")
		get_tree().quit()
		return
	if "--hunt" in OS.get_cmdline_user_args() or "--gallop" in OS.get_cmdline_user_args():           # one part only, for filming and tuning
		game._learn_quietly()
		if "--hunt" in OS.get_cmdline_user_args():
			game.ridden = true
			game.light_index = 5
			game.storm = 0.55
			she.place(Vector2(22200, 636))
			game.settle_camera()
			await run(22420)
			var from := time
			var how := "well"
			for arg in OS.get_cmdline_user_args(): if arg.begins_with("--how="): how = arg.get_slice("=", 1)
			await hunt(how)
			print("the fight, played %s: %.0f s, falls %d, petals %.1f, won %s" % [how, won_at - from, deaths, she.petals, game.moth.gone])
		else:
			game.light_index = 4
			game._mount()
			game.settle_camera()
			await ride()
			await frames(150)
		print("part ok   %.0f s, falls %d, petals %.1f, nearest %d" % [time, deaths, she.petals, nearest])
		get_tree().quit()
		return
	await run(520)
	await fight(700.0)
	await run(1220)
	await touch()
	await check(she.wisdom.has(&"bamboo"), "the bamboo taught her to leap twice")
	await run(1330)
	Input.action_press(&"jump")
	await frames(24)
	Input.action_release(&"jump")
	await frames(2)
	Input.action_press(&"jump")
	await frames(14)
	Input.action_release(&"jump")
	await check(she.position.y < 690.0 and she.velocity.y < 0.0, "leapt a second time in the air")
	await frames(60)
	await fling(1560.0, 1.0, 1960.0)
	await check(she.position.y < 480 and she.position.x > 1750, "the bamboo threw her over the wall")
	await run(2230)
	await fight(420.0, 12.0)
	await swing(2585.0, 4480.0)
	await check(she.position.x > 4470 and she.position.y < 490, "swung over the chasm on %d vines" % ropes)
	await run(4760)
	await check(game.light_index == 2, "third light woke")
	await fight(620.0)
	await run(5450)
	await fight(620.0)
	await check(foes_left(4800, 5900) == 0, "cleared the bamboo shelf, %.1f petals left" % she.petals)
	var tries := 0
	while she.position.x < 7590.0 and tries < 5:
		tries += 1
		while game.busy: await frames(1)
		if she.position.x < 6300.0:
			await run(5850)
			await glide(5975, 6780)
			await frames(50)
		if she.position.x > 6500.0 and she.is_on_floor(): await glide(6990, 7680); await frames(50)
	await check(she.position.x > 7590.0 and she.position.y < 540.0, "glided the storm wind, deck to deck (%d tries)" % tries)
	await run(7760)
	await check(game.light_index == 3, "fourth light woke")
	await fight(420.0, 10.0)
	# the tower: first lift, a deck, the high bamboo
	await run(8118)
	await tap(&"jump", 1)
	var end := time + 60.0
	while she.position.y > 90.0 and time < end:
		var lift := game.get_node(^"Lifts/Lift") as Node2D
		if she.is_on_floor() and she.position.y > 480.0: _steer(8118.0); if absf(she.position.x - 8118.0) < 40.0 and lift.position.y > 330.0: Input.action_press(&"jump"); await frames(24); Input.action_release(&"jump"); await tap(&"jump", 20)
		elif she.is_on_floor() and lift.position.y < 190.0: Input.action_press(&"jump"); Input.action_press(&"move_right"); await frames(26); Input.action_release(&"jump"); await frames(2); Input.action_press(&"jump"); await frames(20); still(); _steer(8380.0); await frames(20)
		else: _steer(8118.0 if she.position.y > 100.0 and she.is_on_floor() else 8380.0)
		await frames(1)
	still()
	await frames(20)
	await check(she.position.y < 90, "rode the lift to the high deck")
	end = time + 60.0
	while she.position.y > -540.0 and time < end:
		if she.is_on_floor(): await fling(8390.0, 1.0 if she.position.y < 90.0 else 1.0, 8640.0, true)
		else: await frames(1)
		if she.position.y > 100.0: break
	await check(she.position.y < -540, "was thrown to the top of the tower (%d throws)" % flights)
	await run(8640, [], 3.0)
	await fight(520.0)
	await run(9260)
	await check(game.light_index == 4, "fifth light woke, in the storm")
	await fight(640.0)
	await run(9900)
	await fight(420.0)
	await run(10060)
	await touch()
	await frames(20)
	await check(she.mounted and game.fade.running, "the deer took her on its back, and the Fade came")
	await ride()
	await check(game.ridden and not she.mounted and she.position.x > 21300.0, "outran the Fade and leapt the gorge; it came within %d px, %.1f petals left" % [nearest, she.petals])
	await run(21700)
	await run(22420)
	await hunt()
	await check(game.moth.gone, "gave the Pale Moth its colours back, falling %d times" % deaths)
	while not game.finished and time < 900.0: await frames(1)
	while game.busy and time < 900.0: await frames(1)
	await run(25000)
	await check(game.light_index == 6 and game.dawn > 0.95, "last light woke, at dawn")
	print("chapter ok   %.0f s, flowers %d of %d, feathers %d of 3" % [time, game.count("Flowers"), game.get_node(^"Flowers").get_child_count(), game.count("Feathers")])
	get_tree().quit()

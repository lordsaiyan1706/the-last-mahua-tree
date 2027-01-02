extends Node
## Plays The Hornbill Tree from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/nest.tscn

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
	game = (load("res://scenes/nest.tscn") as PackedScene).instantiate()
	add_child(game)
	she = game.get_node(^"Traveller")
	if "--shoot" in OS.get_cmdline_user_args(): return
	_play()


func frames(n: int) -> void:
	var end := time + (n - 0.5) / 60.0          # by the clock of the game: it stands almost still for a blink when his bill meets wood
	while time < end: await get_tree().physics_frame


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
		_hands(way, left.is_empty())
		await frames(1)
	Input.action_release(act)
	Input.action_release(&"grip")
	await frames(12)

## As a player would: the trigger is held while a stone is in her way.
func _hands(way: float, may := true) -> void:
	for s: Node2D in get_tree().get_nodes_in_group(&"stone"):
		var d: float = (s.position.x - she.position.x) * way
		if may and d > 0.0 and d < float(s.call(&"body").x) + 110.0 and absf(float(s.call(&"foot")) - she.position.y - 12.0) < 62.0: Input.action_press(&"grip"); return
	Input.action_release(&"grip")


func fight(reach := 620.0, seconds := 20.0) -> void:
	var end := time + seconds
	while time < end and not game.busy:
		var near: Node2D = null
		for f in get_tree().get_nodes_in_group(&"foe"):
			if not (f is Foe) or f.gone or absf(f.position.x - she.position.x) > reach or absf(f.position.y - she.position.y) > 330.0: continue
			if near == null or absf(f.position.x - she.position.x) < absf(near.position.x - she.position.x): near = f
		if near == null: break
		var d := near.position.x - she.position.x
		if absf(d) > 105.0 and game.on_land(she.position.x + signf(d) * 70.0) != 1000.0: _go_to(near.position.x)
		else:
			_go_to(she.position.x + 0.0)
			if signf(d) != she.facing: _go_to(she.position.x + signf(d) * 40.0); await frames(3)
			await tap(&"strike", 12)
		await frames(1)
	still()
	await frames(8)


func touch() -> void:
	Input.action_press(&"interact")
	await frames(3)
	Input.action_release(&"interact")
	await frames(40)
	var end := time + 14.0
	while game.busy and time < end: await frames(1)


func tap(key: StringName, wait_for: int) -> void:
	Input.action_press(key)
	await frames(2)
	Input.action_release(key)
	await frames(wait_for)


func still() -> void: for a: StringName in [&"grip", &"move_left", &"move_right", &"move_up", &"move_down", &"jump"]: Input.action_release(a)


func _steer(x: float) -> void:
	if x > she.position.x + 16.0: Input.action_release(&"move_left"); Input.action_press(&"move_right")
	elif x < she.position.x - 16.0: Input.action_release(&"move_right"); Input.action_press(&"move_left")
	else: Input.action_release(&"move_right"); Input.action_release(&"move_left")


## Leaps from the edge at x to land around to.
func leap(x: float, to: float, twice := false) -> void:
	var end := time + 8.0
	Input.action_press(&"move_right")
	while she.position.x < x and she.is_on_floor() and time < end: await frames(1)
	Input.action_press(&"jump")
	await frames(24)
	Input.action_release(&"jump")
	var again := twice
	while not she.is_on_floor() and time < end and not game.busy:
		_go_to(to)
		if again and she.velocity.y > 60.0: again = false; await tap(&"jump", 14)
		await frames(1)
	for a: StringName in [&"move_left", &"move_right"]: Input.action_release(a)


func _go_to(x: float) -> void:
	var off := x - she.position.x
	if off > 26.0: Input.action_release(&"move_left"); Input.action_press(&"move_right")
	elif off < -26.0: Input.action_release(&"move_right"); Input.action_press(&"move_left")
	else: Input.action_release(&"move_left"); Input.action_release(&"move_right")


func until(what: Callable, seconds: float) -> bool:
	var end := time + seconds
	while not what.call() and time < end: await frames(1)
	return what.call()


func settle() -> void:
	while game.busy: await frames(1)
	await frames(20)


## Presses B until the world is what it was (or what it is).
func remember(on := true) -> void:
	var end := time + 6.0
	while game.remembering != on and time < end:
		await tap(&"bloom", 6)
	await frames(18)


func rested() -> void: await until(func() -> bool: return game.held_breath > 0.98, 6.0)


var _top := 0.0


## Stands at x on this height, leaps to (x, y) and lands there. twice: with the chick's wings, when she begins to fall or is still too low.
func up_to(from_x: float, to: Vector2, twice := false, seconds := 9.0) -> bool:
	var end := time + seconds
	while time < end:
		await settle()
		if absf(she.position.y - to.y) < 14.0 and absf(she.position.x - to.x) < 230.0 and she.is_on_floor(): still(); await frames(6); return true
		while she.is_on_floor() and absf(she.position.x - from_x) > 30.0 and time < end and not game.busy: _go_to(from_x); await frames(1)
		still(); await frames(4)
		if not she.is_on_floor(): await until(she.is_on_floor, 4.0)
		# he is coming over: stand, let him come, leap over him, then go on
		if game._mode == &"comes" and not game.at_home and game.bird.get_parent() == game and not game._inside() > 0.1:
			while game._mode == &"comes" and time < end + 6.0:
				var d: Vector2 = game.bird.tip() - she.position
				if absf(d.x) < 760.0 and absf(d.y) < 600.0 and she.is_on_floor() and game.bird.scale.y > 0.4: Input.action_press(&"jump"); await frames(22); Input.action_release(&"jump")
				elif not she.is_on_floor(): _go_to(from_x)
				await frames(1)
			still(); await frames(20); end += 4.0; continue
		var y := she.position.y
		Input.action_press(&"jump")
		var n := 0
		var again := twice
		_top = 1e9
		while time < end and not game.busy and not (n > 12 and she.is_on_floor()):
			_top = minf(_top, she.position.y)
			n += 1
			if n == 26: Input.action_release(&"jump")
			if again and n > 26 and she.velocity.y > -60.0: again = false; Input.action_press(&"jump"); await frames(24); n += 24; Input.action_release(&"jump")
			if she.position.y < to.y + 60.0 or absf(to.x - she.position.x) > 330.0: _go_to(to.x)
			elif absf(to.x - she.position.x) < 190.0: _go_to(she.position.x)
			else: _go_to(to.x)
			await frames(1)
		still(); await frames(5)
	return false


func climb(way: Array) -> void:
	for w: Array in way:
		var ok: bool = await up_to(w[0], w[1], w[2], 16.0)
		await check(ok, "reached (%d, %d)" % [w[1].x, w[1].y])


func _play() -> void:
	game._rest = 0.0
	var from := ""
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--from="): from = arg.get_slice("=", 1)
	await frames(30)
	if from == "flight":
		game.at_home = true; game.carried_up = true; game._lay_down(true); game._seen = {&"tree": true, &"out": true, &"meets": true}; game.light_index = 9; game.freed = 3
		for i in 3: game.bird.clean(i); game.bird.grey[i] = 0.0
		game.late = 0.5; game.bird.show(); game.bird.position = Vector2(1630, -6518); game.bird.folded = 1.0; she.place(Vector2(3400, -6404)); game.settle_camera(); await frames(20); game._breaks()
		await _flight_of()
		return
	if from == "sky":
		game._take_up(true); game._lay_down(true); game._seen = {&"tree": true, &"out": true, &"meets": true}; game.light_index = 9; game.freed = 2; for i in 2: game.bird.clean(i); game.bird.grey[i] = 0.0
		she.place(Vector2(3400, -6404)); await frames(20)
		await _above()
		return
	if from == "":
		await run(1020)
		await settle()
		await check(game._seen.has(&"tree"), "she has seen the whole tree")
		while absf(she.position.x - game.chick.position.x) > 60.0: _go_to(game.chick.position.x); await frames(1)
		still(); await frames(10)
		await check(game._touchable() == &"chick", "the chick is there")
		await touch(); await settle()
		await check(game.carried_up and she.puppet.rider == game.chick and she.wisdom.has(&"bamboo"), "it sits in her basket, and she can leap twice")
		await climb([[1480, Vector2(1600, 560), true], [1740, Vector2(2010, 330), false], [2130, Vector2(2420, 70), true], [2520, Vector2(2890, -180), false], [3040, Vector2(3330, -480), true], [3230, Vector2(2960, -780), true], [2880, Vector2(2520, -1000), true], [2400, Vector2(2110, -1160), false], [2000, Vector2(1690, -1340), false], [1590, Vector2(1500, -1640), true]])
		await check(game.light_index >= 2, "third light")
		await check(game._passed > 0, "he came across the bark")
		await run(1480)
		await check(await until(func() -> bool: return game.opened.has("Door"), 12.0), "he broke the door open for her")
		await until(func() -> bool: return game._mode == &"away", 6.0)
		await run(2100)
		await check(she.position.y > -1660 and she.position.x > 1900, "she is inside")
		await climb([[3020, Vector2(3180, -1880), false], [3060, Vector2(2720, -2100), false], [2600, Vector2(2150, -2290), false]])
	else:
		game._take_up(true); game._seen = {&"tree": true, &"out": true}; game.light_index = 6 if from == "crown" else 4; game.fluttered = true
		she.place(Vector2(3800, -4294) if from == "crown" else Vector2(2150, -2300)); await frames(20)
	if from != "crown":
		await over_bill("C1", 2040, Vector2(2420, -2900))
		await climb([[2560, Vector2(2980, -3090), false]])
		await over_bill("C2", 3080, Vector2(2860, -3640))
		await climb([[2760, Vector2(2400, -3800), false], [2540, Vector2(2860, -4030), false], [2960, Vector2(3180, -4220), false]])
		await check(await until(func() -> bool: return game.opened.has("Out"), 12.0), "he broke the way out open")
		await until(func() -> bool: return game._mode == &"away", 6.0)
		await up_to(3300, Vector2(3480, -4290), false); await run(3700); await settle()
		await check(game._seen.has(&"out"), "she has seen the forest from above")
	await climb([[4050, Vector2(4330, -4520), false]])
	await run(4450); Input.action_press(&"move_up")
	await check(await until(func() -> bool: return she.position.y < -4960.0 and she.is_on_floor(), 9.0), "up the vine")
	still()
	await climb([[4540, Vector2(4180, -5210), false], [4000, Vector2(3600, -5420), false]])
	await run(3560); await frames(60); await settle()
	await check(game._seen.has(&"meets"), "he sat before her, and for a moment knew something")
	await climb([[3480, Vector2(3110, -5620), true], [3000, Vector2(2620, -5890), true], [2500, Vector2(2080, -6060), true], [2080, Vector2(2200, -6400), true]])
	await run(2480); await settle()
	await check(game._touchable() == &"nest", "the nest")
	await touch(); await settle()
	await check(game.at_home and not she.wisdom.has(&"bamboo"), "the chick is home, and its wings with it")
	await _above()


func _above() -> void:
	var end := time + 150.0
	while game.freed < 3 and time < end and not game.busy:
		# stands so that old wood is behind her, seen from where he comes; steps aside at the last moment; pulls
		if game._mode == &"stuck":
			var b: Vector2 = game.bird.burr(game.freed)
			_go_to(b.x)
			if game._touchable() == &"burr": still(); Input.action_press(&"interact"); await frames(3); Input.action_release(&"interact"); await frames(45)
		elif game._mode == &"comes":
			if game.bird.position.y > game.TOP - 420.0 and absf(game.bird.tip().x - she.position.x) < 560.0 and she.is_on_floor(): Input.action_press(&"jump"); await frames(20); Input.action_release(&"jump")
		else: _go_to(3520.0 if game.freed % 2 == 0 else 3500.0)
		await frames(1)
	still()
	await check(game.freed >= 3, "the grey is out of him, %.1f petals left" % she.petals)
	await _flight_of()


func _flight_of() -> void:
	var end := time + 60.0
	await check(await until(func() -> bool: return game._flying, 30.0), "the limb breaks")
	await check(await until(func() -> bool: return game._mode == &"flies", 8.0), "and he catches her (%d)" % she.position.y)
	await frames(60 * 7)
	await check(she.position.y < -6400.0, "up into the light")
	var got: int = game.count("Flowers")
	Input.action_press(&"move_up"); await frames(120); var high := she.position.y; still(); Input.action_press(&"move_down"); await frames(200)
	await check(she.position.y > high + 250.0, "she says where he flies"); still()
	while not game.finished and time < end + 160.0:
		var best := Vector2.INF
		for f: Node2D in game.get_node(^"Flowers").get_children(): if f.position.x > she.position.x + 60.0 and f.position.x < best.x and not game.gathered.has("Flowers/" + f.name): best = f.position
		for a: StringName in [&"move_up", &"move_down"]: Input.action_release(a)
		if best != Vector2.INF: Input.action_press(&"move_down" if best.y > she.position.y - 60.0 else &"move_up")
		await frames(4)
	still()
	await check(game.finished, "through the falling water, %d flowers in the sky" % (game.count("Flowers") - got))
	print("CHAPTER COMPLETE in %.0f s" % time)
	get_tree().quit(0)


func over_bill(k: String, stand: float, to: Vector2) -> void:
	var end := time + 60.0
	while time < end:
		await settle()
		if absf(she.position.y - to.y) < 14.0 and she.is_on_floor(): break
		if she.position.y > game.CRACKS[k].zone.y + 40.0: break
		while she.is_on_floor() and absf(she.position.x - stand) > 34.0 and time < end: _go_to(stand); await frames(1)
		still()
		if not await until(func() -> bool: return game._mode == &"stuck", 9.0): continue
		var bill: Vector2 = game._perch.position
		if "--tell" in OS.get_cmdline_user_args(): print("     bill ", bill, " she ", she.position, " off ", game._perch_shape.disabled, " bird ", game.bird.position)
		if await up_to(stand, bill + Vector2(0, -12), true, 2.6):
			if "--tell" in OS.get_cmdline_user_args(): print("     on it ", she.position)
			await up_to(she.position.x, to, true, 3.0)
		elif "--tell" in OS.get_cmdline_user_args(): print("     not on it ", she.position, " top ", _top)
		await frames(20)
	await check(absf(she.position.y - to.y) < 14.0, "over his bill (%s) to (%d, %d)" % [k, to.x, to.y])

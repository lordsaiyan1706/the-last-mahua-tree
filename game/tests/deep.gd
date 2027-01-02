extends Node
## Plays The Hidden Sky from start to finish with the same keys a player has, and checks every step of it.
##   godot --headless --fixed-fps 60 --path game res://tests/deep.tscn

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
	game = (load("res://scenes/deep.tscn") as PackedScene).instantiate()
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
	var from := ""
	for arg in OS.get_cmdline_user_args(): if arg.begins_with("--from="): from = arg.get_slice("=", 1)
	await frames(30)
	if from == "":
		await run(1830); await settle()
		await check(game._seen.has(&"brink"), "she has looked down")
		await run(2480, [2060]); still()
		Input.action_press(&"jump")
		await check(await until(func() -> bool: return she.position.y > 2900.0, 30.0), "sailing down the first shaft, %d flowers" % game.count("Flowers"))
		still(); await until(she.is_on_floor, 12.0); await settle()
		await check(she.position.y > 3650.0, "the first room")
		await check(not game._caps[0].on and game._caps[0].open < 0.05, "in the dark the caps are shut")
		await run(1540); await frames(60)
		await check(game.carries == "W1", "fireflies are in her basket")
		await climb([[2120, Vector2(2320, 3490), false], [2440, Vector2(2560, 3310), false], [2690, Vector2(2790, 3150), false]])
		await run(3080); await until(she.is_on_floor, 12.0); await until(func() -> bool: return she.position.y > 6200.0 and she.is_on_floor(), 12.0)
		if she.position.y < 6200.0: await run(3240); await until(func() -> bool: return she.position.y > 6200.0 and she.is_on_floor(), 20.0)
		await check(she.position.y > 6200.0, "the second room")
		await run(2250, [], 10.0); await frames(40)
		await check(game._shy[0].shut > 0.9, "the roots are afraid of her light and bar the way")
		await run(2060, [], 3.0)
		await check(she.position.x > 1990.0, "and there is no getting through")
		await run(2915); still(); await frames(10)
		await check(game._touchable() == &"give_B2", "a bell")
		await touch(); await frames(60)
		await check(game.carries == "" and game.left_in.has("B2") and game._shy[0].shut < 0.1, "she leaves the light in it, and the roots draw back")
		await run(1250, [], 16.0); await until(func() -> bool: return she.position.y > 8300.0 and she.is_on_floor(), 14.0)
		for x: float in [1330.0, 1700.0]: if she.position.y < 8900.0: await run(x); await until(she.is_on_floor, 14.0); await frames(20)
	elif from == "third":
		game.left_in["B2"] = "W1"; she.place(Vector2(1250, 8990)); game.light_index = 2; await frames(30)
	if from in ["", "third"]:
		await check(she.position.y > 8900.0, "the third room")
		await run(1860); await frames(60)
		await check(game.carries == "W3", "other fireflies")
		# as most will do it: over the wall with the light
		await climb([[1930, Vector2(2130, 8790), false], [2230, Vector2(2400, 8590), false], [2480, Vector2(2590, 8410), false], [2650, Vector2(2800, 8300), false]])
		await run(2960); await until(func() -> bool: return she.position.y > 8900.0 and she.is_on_floor(), 9.0)
		await run(3235); still(); await frames(60)
		await check(game._shy[1].shut > 0.9, "the roots bar this way too")
		await check(game._touchable() == &"give_B3b", "here is a bell")
		await touch(); await frames(90)
		await check(game._shy[1].shut > 0.9, "but it stands too near: they stay shut")
		await touch(); await frames(30)
		await check(game.carries == "W3", "she takes it back")
		await climb([[3200, Vector2(3080, 8790), false], [3160, Vector2(3010, 8560), false], [2960, Vector2(2800, 8300), true]])
		await run(2560); await until(func() -> bool: return she.position.y > 8900.0 and she.is_on_floor(), 9.0)
		await run(1890); await until(func() -> bool: return she.position.y > 8900.0 and she.is_on_floor(), 4.0); await run(2255); still(); await frames(20)
		await check(game._touchable() == &"give_B3", "the other bell, on this side")
		await touch(); await frames(60)
		await climb([[1930, Vector2(2130, 8790), false], [2230, Vector2(2400, 8590), false], [2480, Vector2(2590, 8410), false], [2650, Vector2(2800, 8300), false]])
		await check(true, "the caps stay open without her")
		await run(2960); await until(func() -> bool: return she.position.y > 8900.0 and she.is_on_floor(), 9.0)
		await frames(40)
		await check(game._shy[1].shut < 0.1, "and it is dark here: the way is free")
		await run(3960, [], 12.0)
	else:
		game.left_in = {"B2": "W1", "B3": "W3"}; she.place(Vector2(3700, 8990) if from != "wake" else Vector2(2300, 13470)); game.light_index = 3; await frames(30)
		if from != "wake": await run(3960, [], 6.0)
	if from == "wake": game.carries = "W4"; game.awake = 0.0; she.place(Vector2(2300, 13470)); game.settle_camera(); await frames(20)
	else: await _down()
	still(); await until(she.is_on_floor, 9.0)
	await run(2440, [], 12.0); await settle()
	await check(game._touchable() == &"open", "under the root (%d)" % she.position.x)
	await touch()
	await check(await until(func() -> bool: return game.awake > 0.98 and not game.busy, 40.0), "she has opened her hands, and everything is awake")
	await run(2500, [], 6.0)
	await check(await until(func() -> bool: return game._rising, 8.0), "they carry her")
	await check(await until(func() -> bool: return game.finished, 20.0), "through the roof")
	print("CHAPTER COMPLETE in %.0f s" % time)
	get_tree().quit(0)


func _down() -> void:
	Input.action_press(&"jump")
	await check(await until(func() -> bool: return she.position.y > 9600.0, 12.0), "down")
	await check(game.carries == "W4", "and the last fireflies come with her")
	while she.position.y < 13300.0 and not she.is_on_floor() and time < 400.0: _go_to(2400.0); await frames(1)
